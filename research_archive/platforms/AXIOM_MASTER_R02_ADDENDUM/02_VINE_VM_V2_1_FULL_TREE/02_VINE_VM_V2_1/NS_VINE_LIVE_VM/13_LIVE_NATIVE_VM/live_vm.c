#include "live_vm.h"
#include "../02_CANONICAL_FORMAT/canonical.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <stdio.h>
#include <string.h>

#define VINE_VM_FILE_MAX (1024u * 1024u)
static uint8_t vm_file_buffer[VINE_VM_FILE_MAX + 32u];

static void put32(FILE *f, uint32_t v) {
    uint8_t b[4] = {(uint8_t)v, (uint8_t)(v >> 8), (uint8_t)(v >> 16), (uint8_t)(v >> 24)};
    (void)fwrite(b, 1, sizeof(b), f);
}

static void put64(FILE *f, uint64_t v) {
    put32(f, (uint32_t)v);
    put32(f, (uint32_t)(v >> 32));
}

static int get32(FILE *f, uint32_t *v) {
    uint8_t b[4];
    if (!f || !v || fread(b, 1, sizeof(b), f) != sizeof(b)) return -1;
    *v = (uint32_t)b[0] | ((uint32_t)b[1] << 8) | ((uint32_t)b[2] << 16) | ((uint32_t)b[3] << 24);
    return 0;
}

static int get64(FILE *f, uint64_t *v) {
    uint32_t lo, hi;
    if (get32(f, &lo) || get32(f, &hi)) return -1;
    *v = (uint64_t)lo | ((uint64_t)hi << 32);
    return 0;
}

static int graph_digest(const vine_graph *g, uint8_t out[32]) {
    char canonical[VINE_CANONICAL_MAX];
    size_t n;
    if (!g || !out || vine_graph_canonical(g, canonical, sizeof(canonical), &n) != VINE_OK) return VINE_ERR_BAD;
    return vine_sha256(canonical, n, out) == 0 ? VINE_OK : VINE_ERR_BAD;
}

static int save_graph(FILE *f, const vine_graph *g) {
    uint32_t i;
    if (!f || !g || vine_graph_validate(g) != VINE_OK) return -1;
    put32(f, g->version);
    put32(f, g->cell_count);
    put32(f, g->input_count);
    put32(f, g->output_count);
    for (i = 0; i < VINE_MAX_OUTPUTS; ++i) put32(f, g->output_cell[i]);
    for (i = 0; i < g->cell_count; ++i) {
        const vine_cell *c = &g->cells[i];
        put32(f, c->id);
        put32(f, (uint32_t)c->op);
        put32(f, (uint32_t)c->dep_a);
        put32(f, (uint32_t)c->dep_b);
        put32(f, (uint32_t)c->dep_c);
        put32(f, (uint32_t)c->literal);
        put32(f, c->input_slot);
        put32(f, c->capability_mask);
    }
    return ferror(f) ? -1 : 0;
}

static int load_graph(FILE *f, vine_graph *g) {
    uint32_t i, v;
    if (!f || !g) return -1;
    memset(g, 0, sizeof(*g));
    if (get32(f, &g->version) || get32(f, &g->cell_count) || get32(f, &g->input_count) ||
        get32(f, &g->output_count) || g->cell_count > VINE_MAX_CELLS ||
        g->output_count > VINE_MAX_OUTPUTS) return -1;
    for (i = 0; i < VINE_MAX_OUTPUTS; ++i) if (get32(f, &g->output_cell[i])) return -1;
    for (i = 0; i < g->cell_count; ++i) {
        vine_cell *c = &g->cells[i];
        if (get32(f, &c->id) || get32(f, &v)) return -1;
        c->op = (vine_op)v;
        if (get32(f, &v)) return -1;
        c->dep_a = (int32_t)v;
        if (get32(f, &v)) return -1;
        c->dep_b = (int32_t)v;
        if (get32(f, &v)) return -1;
        c->dep_c = (int32_t)v;
        if (get32(f, &v)) return -1;
        c->literal = (int32_t)v;
        if (get32(f, &v)) return -1;
        c->input_slot = (uint16_t)v;
        if (get32(f, &c->capability_mask)) return -1;
    }
    return vine_graph_validate(g) == VINE_OK ? 0 : -1;
}

static int save_memory(FILE *f, const vine_memory *m) {
    uint32_t i;
    if (!f || !m) return -1;
    put32(f, m->epoch);
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        const vine_region *r = &m->regions[i];
        put32(f, (uint32_t)r->state);
        put32(f, r->generation);
        put32(f, r->owner_capability);
        put32(f, r->released_epoch);
        put32(f, r->size);
        if (fwrite(r->data, 1, VINE_MEM_BYTES, f) != VINE_MEM_BYTES) return -1;
    }
    return ferror(f) ? -1 : 0;
}

static int memory_valid(const vine_memory *m) {
    uint32_t i, j;
    if (!m || m->epoch == 0) return 0;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        const vine_region *r = &m->regions[i];
        if ((unsigned)r->state > VINE_REGION_QUARANTINED || r->generation == 0 || r->size > VINE_MEM_BYTES) return 0;
        if (r->state == VINE_REGION_LIVE) {
            if (r->size == 0 || r->owner_capability == 0) return 0;
        } else {
            if (r->size != 0 || r->owner_capability != 0) return 0;
            for (j = 0; j < VINE_MEM_BYTES; ++j) if (r->data[j] != 0) return 0;
        }
        if (r->state == VINE_REGION_QUARANTINED && r->released_epoch > m->epoch) return 0;
    }
    return 1;
}

static int load_memory(FILE *f, vine_memory *m) {
    uint32_t i, v;
    if (!f || !m) return -1;
    memset(m, 0, sizeof(*m));
    if (get32(f, &m->epoch)) return -1;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        vine_region *r = &m->regions[i];
        if (get32(f, &v)) return -1;
        r->state = (vine_region_state)v;
        if (get32(f, &r->generation) || get32(f, &r->owner_capability) ||
            get32(f, &r->released_epoch) || get32(f, &v)) return -1;
        r->size = (uint16_t)v;
        if (v > VINE_MEM_BYTES || fread(r->data, 1, VINE_MEM_BYTES, f) != VINE_MEM_BYTES) return -1;
    }
    return memory_valid(m) ? 0 : -1;
}

static int store_valid(const vine_store *s) {
    uint32_t i, count = 0;
    uint8_t d[32];
    if (!s || s->count > VINE_STORE_OBJECTS) return 0;
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        const vine_store_object *o = &s->objects[i];
        if (!o->used) continue;
        count++;
        if (o->version == 0 || o->size == 0 || o->size > VINE_STORE_BYTES || o->capability == 0) return 0;
        if (vine_sha256(o->data, o->size, d) != 0 || memcmp(d, o->digest, 32) != 0) return 0;
    }
    return count == s->count;
}

static int save_store(FILE *f, const vine_store *s) {
    uint32_t i;
    if (!f || !s || !store_valid(s)) return -1;
    put32(f, s->count);
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        const vine_store_object *o = &s->objects[i];
        put32(f, o->used ? 1u : 0u);
        if (!o->used) continue;
        if (fwrite(o->digest, 1, 32, f) != 32) return -1;
        put32(f, o->version);
        put32(f, o->size);
        put32(f, o->capability);
        if (fwrite(o->data, 1, VINE_STORE_BYTES, f) != VINE_STORE_BYTES) return -1;
    }
    return ferror(f) ? -1 : 0;
}

static int load_store(FILE *f, vine_store *s) {
    uint32_t i, used, expected;
    if (!f || !s || get32(f, &expected) || expected > VINE_STORE_OBJECTS) return -1;
    vine_store_init(s);
    for (i = 0; i < VINE_STORE_OBJECTS; ++i) {
        vine_store_object *o = &s->objects[i];
        if (get32(f, &used) || used > 1u) return -1;
        if (!used) continue;
        o->used = 1;
        if (fread(o->digest, 1, 32, f) != 32 || get32(f, &o->version) || get32(f, &o->size) ||
            get32(f, &o->capability) || o->size > VINE_STORE_BYTES ||
            fread(o->data, 1, VINE_STORE_BYTES, f) != VINE_STORE_BYTES) return -1;
        s->count++;
    }
    return s->count == expected && store_valid(s) ? 0 : -1;
}

static int blueprints_valid(const vine_blueprint_registry *r) {
    uint32_t i, count = 0;
    uint8_t h[32];
    if (!r || r->count > VINE_BLUEPRINTS) return 0;
    for (i = 0; i < VINE_BLUEPRINTS; ++i) {
        const vine_blueprint *b = &r->items[i];
        if (!b->used) continue;
        count++;
        if (b->version == 0 || b->compatibility_class == 0 || b->max_cells == 0 ||
            b->state_bytes > VINE_MEM_BYTES || b->graph.cell_count > b->max_cells ||
            vine_graph_validate(&b->graph) != VINE_OK || vine_blueprint_hash(&b->graph, h) != VINE_OK ||
            memcmp(h, b->hash, 32) != 0) return 0;
    }
    return count == r->count;
}

static int save_blueprints(FILE *f, const vine_blueprint_registry *r) {
    uint32_t i;
    if (!f || !r || !blueprints_valid(r)) return -1;
    put32(f, r->count);
    for (i = 0; i < VINE_BLUEPRINTS; ++i) {
        const vine_blueprint *b = &r->items[i];
        put32(f, b->used ? 1u : 0u);
        if (!b->used) continue;
        if (fwrite(b->hash, 1, 32, f) != 32) return -1;
        put32(f, b->version);
        put32(f, b->compatibility_class);
        put32(f, b->capability_mask);
        put32(f, b->state_bytes);
        put32(f, b->max_cells);
        if (save_graph(f, &b->graph)) return -1;
    }
    return ferror(f) ? -1 : 0;
}

static int load_blueprints(FILE *f, vine_blueprint_registry *r) {
    uint32_t i, used, expected, v;
    if (!f || !r || get32(f, &expected) || expected > VINE_BLUEPRINTS) return -1;
    vine_blueprints_init(r);
    for (i = 0; i < VINE_BLUEPRINTS; ++i) {
        vine_blueprint *b = &r->items[i];
        if (get32(f, &used) || used > 1u) return -1;
        if (!used) continue;
        b->used = 1;
        if (fread(b->hash, 1, 32, f) != 32 || get32(f, &b->version) ||
            get32(f, &b->compatibility_class) || get32(f, &b->capability_mask) || get32(f, &v)) return -1;
        b->state_bytes = (uint16_t)v;
        if (get32(f, &v)) return -1;
        b->max_cells = (uint16_t)v;
        if (load_graph(f, &b->graph)) return -1;
        r->count++;
    }
    return r->count == expected && blueprints_valid(r) ? 0 : -1;
}

static int save_pager(FILE *f, const vine_spatial_pager *p) {
    uint32_t i;
    if (!f || !p) return -1;
    for (i = 0; i < VINE_ZONES; ++i) {
        const vine_zone *z = &p->zones[i];
        put32(f, (uint32_t)z->state);
        put32(f, z->active_blueprint);
        put32(f, z->staged_blueprint);
        put32(f, z->state_region);
        put32(f, z->epoch);
        put32(f, z->inflight);
        put32(f, z->capability_mask);
    }
    return ferror(f) ? -1 : 0;
}

static int load_pager(FILE *f, vine_spatial_pager *p) {
    uint32_t i, v;
    if (!f || !p) return -1;
    memset(p, 0, sizeof(*p));
    for (i = 0; i < VINE_ZONES; ++i) {
        vine_zone *z = &p->zones[i];
        if (get32(f, &v) || v > VINE_ZONE_QUARANTINE) return -1;
        z->state = (vine_zone_state)v;
        if (get32(f, &v) || v > UINT16_MAX) return -1;
        z->active_blueprint = (uint16_t)v;
        if (get32(f, &v) || v > UINT16_MAX) return -1;
        z->staged_blueprint = (uint16_t)v;
        if (get32(f, &v) || v > UINT16_MAX) return -1;
        z->state_region = (uint16_t)v;
        if (get32(f, &z->epoch) || z->epoch == 0 || get32(f, &z->inflight) || get32(f, &z->capability_mask)) return -1;
    }
    return 0;
}

static int pager_valid(const vine_spatial_pager *p, const vine_blueprint_registry *r) {
    uint32_t i;
    if (!p || !r) return 0;
    for (i = 0; i < VINE_ZONES; ++i) {
        const vine_zone *z = &p->zones[i];
        if ((unsigned)z->state > VINE_ZONE_QUARANTINE || z->epoch == 0) return 0;
        if (z->state == VINE_ZONE_EMPTY) {
            if (z->active_blueprint != UINT16_MAX || z->staged_blueprint != UINT16_MAX) return 0;
            continue;
        }
        if (z->active_blueprint >= VINE_BLUEPRINTS || !r->items[z->active_blueprint].used) return 0;
        if ((z->capability_mask & r->items[z->active_blueprint].capability_mask) != r->items[z->active_blueprint].capability_mask) return 0;
        if (z->state == VINE_ZONE_STAGED) {
            if (z->staged_blueprint >= VINE_BLUEPRINTS || !r->items[z->staged_blueprint].used) return 0;
        } else if (z->staged_blueprint != UINT16_MAX) return 0;
        if (z->state_region != UINT16_MAX && z->state_region >= VINE_MEM_REGIONS) return 0;
    }
    return 1;
}

static int save_hypervisor(FILE *f, const vine_hypervisor *h) {
    uint32_t i;
    if (!f || !h) return -1;
    for (i = 0; i < VINE_ZONES; ++i) put64(f, h->last_nonce[i]);
    put32(f, h->denied);
    put32(f, h->accepted);
    return ferror(f) ? -1 : 0;
}

static int load_hypervisor(FILE *f, vine_hypervisor *h) {
    uint32_t i;
    if (!f || !h) return -1;
    vine_hypervisor_init(h);
    for (i = 0; i < VINE_ZONES; ++i) if (get64(f, &h->last_nonce[i])) return -1;
    return get32(f, &h->denied) || get32(f, &h->accepted) ? -1 : 0;
}

static int save_events(FILE *f, const vine_event_log *events) {
    uint32_t i, j;
    if (!f || !events || vine_event_validate(events) != VINE_OK) return -1;
    put32(f, events->count);
    for (i = 0; i < events->count; ++i) {
        const vine_event *e = &events->events[i];
        put64(f, e->id);
        put64(f, e->logical_time);
        put64(f, e->causal_parent);
        put32(f, (uint32_t)e->type);
        put32(f, e->source_capability);
        put32(f, e->target);
        put32(f, e->payload_count);
        for (j = 0; j < VINE_EVENT_INPUTS; ++j) put32(f, (uint32_t)e->payload[j]);
        put32(f, (uint32_t)e->result);
    }
    return ferror(f) ? -1 : 0;
}

static int load_events(FILE *f, vine_event_log *events) {
    uint32_t i, j, count, v;
    if (!f || !events || get32(f, &count) || count > VINE_EVENTS) return -1;
    vine_event_log_init(events);
    for (i = 0; i < count; ++i) {
        vine_event *e = &events->events[i];
        if (get64(f, &e->id) || get64(f, &e->logical_time) || get64(f, &e->causal_parent) || get32(f, &v)) return -1;
        e->type = (vine_event_type)v;
        if (get32(f, &e->source_capability) || get32(f, &e->target) || get32(f, &e->payload_count) ||
            e->payload_count > VINE_EVENT_INPUTS) return -1;
        for (j = 0; j < VINE_EVENT_INPUTS; ++j) {
            if (get32(f, &v)) return -1;
            e->payload[j] = (int32_t)v;
        }
        if (get32(f, &v)) return -1;
        e->result = (int32_t)v;
        events->count++;
        events->next_id = e->id + 1u;
    }
    return vine_event_validate(events) == VINE_OK ? 0 : -1;
}

static int save_snapshots(FILE *f, const vine_snapshot_store *s) {
    uint32_t i, j;
    if (!f || !s || s->count > VINE_SNAPSHOTS) return -1;
    put32(f, s->count);
    for (i = 0; i < VINE_SNAPSHOTS; ++i) {
        const vine_snapshot *x = &s->items[i];
        put32(f, x->used ? 1u : 0u);
        if (!x->used) continue;
        if (vine_snapshot_verify(x) != VINE_OK || fwrite(x->digest, 1, 32, f) != 32) return -1;
        put32(f, x->version);
        put64(f, x->logical_time);
        put32(f, x->event_count);
        put32(f, x->graph_history_index);
        if (fwrite(x->graph_hash, 1, 32, f) != 32) return -1;
        put32(f, x->last_output_count);
        for (j = 0; j < VINE_MAX_OUTPUTS; ++j) put32(f, (uint32_t)x->last_outputs[j]);
        if (save_memory(f, &x->memory) || save_pager(f, &x->pager)) return -1;
    }
    return ferror(f) ? -1 : 0;
}

static int load_snapshots(FILE *f, vine_snapshot_store *s) {
    uint32_t i, j, expected, used, v;
    if (!f || !s || get32(f, &expected) || expected > VINE_SNAPSHOTS) return -1;
    vine_snapshots_init(s);
    for (i = 0; i < VINE_SNAPSHOTS; ++i) {
        vine_snapshot *x = &s->items[i];
        if (get32(f, &used) || used > 1u) return -1;
        if (!used) continue;
        x->used = 1;
        if (fread(x->digest, 1, 32, f) != 32 || get32(f, &x->version) || get64(f, &x->logical_time) ||
            get32(f, &x->event_count) || get32(f, &x->graph_history_index) ||
            fread(x->graph_hash, 1, 32, f) != 32 || get32(f, &x->last_output_count) ||
            x->last_output_count > VINE_MAX_OUTPUTS) return -1;
        for (j = 0; j < VINE_MAX_OUTPUTS; ++j) {
            if (get32(f, &v)) return -1;
            x->last_outputs[j] = (int32_t)v;
        }
        if (load_memory(f, &x->memory) || load_pager(f, &x->pager) || vine_snapshot_verify(x) != VINE_OK) return -1;
        s->count++;
    }
    return s->count == expected ? 0 : -1;
}

static int save_devices(FILE *f, const vine_device_ring *d) {
    uint32_t i;
    if (!f || !d) return -1;
    put32(f, d->contract_version);
    put32(f, d->enabled_mask);
    for (i = 0; i < VINE_PORT_COUNT; ++i) put64(f, d->tx_count[i]);
    for (i = 0; i < VINE_PORT_COUNT; ++i) put64(f, d->rx_count[i]);
    return ferror(f) ? -1 : 0;
}

static int load_devices(FILE *f, vine_device_ring *d) {
    uint32_t i;
    if (!f || !d) return -1;
    memset(d, 0, sizeof(*d));
    if (get32(f, &d->contract_version) || d->contract_version == 0 || get32(f, &d->enabled_mask) ||
        (d->enabled_mask & ~((1u << VINE_PORT_COUNT) - 1u)) != 0) return -1;
    for (i = 0; i < VINE_PORT_COUNT; ++i) if (get64(f, &d->tx_count[i])) return -1;
    for (i = 0; i < VINE_PORT_COUNT; ++i) if (get64(f, &d->rx_count[i])) return -1;
    return 0;
}

static int vm_validate(const vine_vm *vm) {
    uint8_t d[32];
    uint32_t i;
    if (!vm || !vm->graph_loaded || vm->version != 2 || vm->graph_history_count == 0 ||
        vm->graph_history_count > VINE_GRAPH_HISTORY || vm->last_output_count > VINE_MAX_OUTPUTS ||
        graph_digest(&vm->graph, d) != VINE_OK || memcmp(d, vm->graph_hash, 32) != 0 ||
        !memory_valid(&vm->memory) || !store_valid(&vm->store) || !blueprints_valid(&vm->blueprints) ||
        !pager_valid(&vm->pager, &vm->blueprints) || vine_event_validate(&vm->events) != VINE_OK ||
        vm->snapshots.count > VINE_SNAPSHOTS || vine_hardware_contract_validate() != VINE_OK ||
        vm->devices.contract_version == 0) return 0;
    for (i = 0; i < vm->graph_history_count; ++i) {
        if (graph_digest(&vm->graph_history[i], d) != VINE_OK || memcmp(d, vm->graph_history_hash[i], 32) != 0) return 0;
    }
    for (i = 0; i < VINE_SNAPSHOTS; ++i) {
        const vine_snapshot *s = &vm->snapshots.items[i];
        if (!s->used) continue;
        if (s->graph_history_index >= vm->graph_history_count ||
            memcmp(s->graph_hash, vm->graph_history_hash[s->graph_history_index], 32) != 0 ||
            vine_snapshot_verify(s) != VINE_OK) return 0;
    }
    return 1;
}

void vine_vm_init(vine_vm *vm, uint32_t caps) {
    if (!vm) return;
    memset(vm, 0, sizeof(*vm));
    vm->version = 2;
    vm->capabilities = caps;
    vine_memory_init(&vm->memory);
    vine_store_init(&vm->store);
    vine_blueprints_init(&vm->blueprints);
    vine_spatial_init(&vm->pager);
    vine_hypervisor_init(&vm->hypervisor);
    vine_event_log_init(&vm->events);
    vine_snapshots_init(&vm->snapshots);
    vine_device_ring_init(&vm->devices, 1, (1u << VINE_PORT_COUNT) - 1u);
}

int vine_vm_load_graph(vine_vm *vm, const vine_graph *g) {
    vine_graph normalized;
    char canonical[VINE_CANONICAL_MAX];
    size_t n;
    uint64_t id;
    uint32_t index, i;
    uint8_t hash[32];
    if (!vm || !g) return VINE_ERR_BAD;
    if (vine_graph_normalize(g, &normalized) != VINE_OK ||
        vine_graph_canonical(&normalized, canonical, sizeof(canonical), &n) != VINE_OK) return VINE_ERR_BAD;
    if (vine_sha256(canonical, n, hash) != 0) return VINE_ERR_BAD;
    index = UINT32_MAX;
    for (i = 0; i < vm->graph_history_count; ++i) {
        if (memcmp(vm->graph_history_hash[i], hash, 32) == 0) { index = i; break; }
    }
    if (index == UINT32_MAX) {
        if (vm->graph_history_count >= VINE_GRAPH_HISTORY) return VINE_ERR_LIMIT;
        index = vm->graph_history_count++;
        vm->graph_history[index] = normalized;
        memcpy(vm->graph_history_hash[index], hash, 32);
    }
    vm->graph = normalized;
    memcpy(vm->graph_hash, hash, 32);
    vm->graph_loaded = 1;
    vm->last_output_count = 0;
    id = vm->events.count ? vm->events.events[vm->events.count - 1].id : 0;
    return vine_event_append(&vm->events, vm->logical_time, id, VINE_EVENT_GRAPH_LOAD,
                             VINE_CAP_CONFIG, index, 0, 0, VINE_OK, 0);
}

int vine_vm_load_trusted_package(vine_vm *vm, const vine_trust_store *trust,
                                 const vine_signed_package *pkg, uint32_t minimum_verifier_version) {
    int rc;
    if (!vm || !trust || !pkg) return VINE_ERR_BAD;
    rc = vine_trust_verify_package(trust, pkg, vm->capabilities, minimum_verifier_version);
    if (rc != VINE_OK) return rc;
    return vine_vm_load_graph(vm, &pkg->graph);
}

int vine_vm_swap_blueprint(vine_vm *vm, const vine_swap_token *token) {
    int32_t payload[4];
    uint64_t parent;
    int rc;
    if (!vm || !token) return VINE_ERR_BAD;
    if (vm->events.count >= VINE_EVENTS) return VINE_ERR_LIMIT;
    rc = vine_hypervisor_validate_swap(&vm->hypervisor, &vm->pager, &vm->blueprints, token);
    if (rc != VINE_OK) return rc;
    rc = vine_zone_prepare_swap(&vm->pager, &vm->blueprints, token);
    if (rc != VINE_OK) return rc;
    rc = vine_zone_commit_swap(&vm->pager, &vm->memory, &vm->blueprints, token);
    if (rc != VINE_OK) {
        (void)vine_zone_abort_swap(&vm->pager, token->zone);
        return rc;
    }
    payload[0] = (int32_t)token->from_blueprint;
    payload[1] = (int32_t)token->to_blueprint;
    payload[2] = (int32_t)token->source_epoch;
    payload[3] = (int32_t)token->target_epoch;
    parent = vm->events.count ? vm->events.events[vm->events.count - 1].id : 0;
    return vine_event_append(&vm->events, vm->logical_time, parent, VINE_EVENT_SWAP,
                             token->capability_mask, token->zone, payload, 4,
                             (int32_t)token->target_epoch, 0);
}

int vine_vm_step(vine_vm *vm, const int32_t *inputs, uint32_t n) {
    vine_wave_result r;
    uint32_t i;
    uint64_t parent;
    int rc;
    if (!vm || !vm->graph_loaded) return VINE_ERR_STATE;
    if (n < vm->graph.input_count || n > VINE_EVENT_INPUTS) return VINE_ERR_BOUNDS;
    rc = vine_wave_execute(&vm->graph, inputs, n, vm->capabilities, &r);
    if (rc != VINE_OK) return rc;
    vm->last_output_count = vm->graph.output_count;
    for (i = 0; i < vm->graph.output_count; ++i) vm->last_outputs[i] = r.value[vm->graph.output_cell[i]];
    vm->logical_time++;
    vine_memory_advance_epoch(&vm->memory);
    (void)vine_memory_reap(&vm->memory, 2);
    parent = vm->events.count ? vm->events.events[vm->events.count - 1].id : 0;
    return vine_event_append(&vm->events, vm->logical_time, parent, VINE_EVENT_INPUT,
                             vm->capabilities, 0, inputs, n,
                             vm->last_output_count ? vm->last_outputs[0] : 0, 0);
}

int vine_vm_snapshot(vine_vm *vm, uint16_t *out) {
    uint64_t parent;
    uint32_t i, graph_index = UINT32_MAX;
    int rc;
    if (!vm || !out || !vm->graph_loaded) return VINE_ERR_BAD;
    for (i = 0; i < vm->graph_history_count; ++i) {
        if (memcmp(vm->graph_history_hash[i], vm->graph_hash, 32) == 0) { graph_index = i; break; }
    }
    if (graph_index == UINT32_MAX) return VINE_ERR_STATE;
    rc = vine_snapshot_capture(&vm->snapshots, vm->version, vm->logical_time, &vm->events,
                               graph_index, vm->graph_hash, vm->last_outputs,
                               vm->last_output_count, &vm->memory, &vm->pager, out);
    if (rc != VINE_OK) return rc;
    parent = vm->events.count ? vm->events.events[vm->events.count - 1].id : 0;
    return vine_event_append(&vm->events, vm->logical_time, parent, VINE_EVENT_SNAPSHOT,
                             VINE_CAP_CONFIG, *out, 0, 0, VINE_OK, 0);
}

int vine_vm_restore(vine_vm *vm, uint16_t index) {
    const vine_snapshot *s;
    if (!vm || index >= VINE_SNAPSHOTS) return VINE_ERR_BAD;
    s = &vm->snapshots.items[index];
    if (vine_snapshot_verify(s) != VINE_OK || s->graph_history_index >= vm->graph_history_count ||
        memcmp(s->graph_hash, vm->graph_history_hash[s->graph_history_index], 32) != 0) return VINE_ERR_REPLAY;
    vm->logical_time = s->logical_time;
    vm->memory = s->memory;
    vm->pager = s->pager;
    vm->graph = vm->graph_history[s->graph_history_index];
    memcpy(vm->graph_hash, s->graph_hash, 32);
    vm->graph_loaded = 1;
    vm->last_output_count = s->last_output_count;
    memcpy(vm->last_outputs, s->last_outputs, sizeof(vm->last_outputs));
    if (s->event_count > vm->events.count) return VINE_ERR_REPLAY;
    vm->events.count = s->event_count;
    vm->events.next_id = vm->events.count ? vm->events.events[vm->events.count - 1].id + 1u : 1u;
    return VINE_OK;
}

int vine_vm_replay_verify(const vine_vm *vm) {
    vine_wave_result r;
    const vine_graph *active = 0;
    uint32_t i;
    if (!vm || !vm->graph_loaded || vine_event_validate(&vm->events) != VINE_OK) return VINE_ERR_REPLAY;
    for (i = 0; i < vm->events.count; ++i) {
        const vine_event *e = &vm->events.events[i];
        if (e->type == VINE_EVENT_GRAPH_LOAD) {
            if (e->target >= vm->graph_history_count) return VINE_ERR_REPLAY;
            active = &vm->graph_history[e->target];
        } else if (e->type == VINE_EVENT_INPUT) {
            int rc;
            if (!active) return VINE_ERR_REPLAY;
            rc = vine_wave_execute(active, e->payload, e->payload_count, vm->capabilities, &r);
            if (rc != VINE_OK || active->output_count == 0 ||
                r.value[active->output_cell[0]] != e->result) return VINE_ERR_REPLAY;
        }
    }
    return VINE_OK;
}

int vine_vm_save(const vine_vm *vm, const char *path) {
    FILE *f;
    uint32_t i;
    long payload_len;
    uint8_t digest[32];
    if (!vm || !path || !vm_validate(vm)) return VINE_ERR_BAD;
    f = fopen(path, "w+b");
    if (!f) return VINE_ERR_IO;
    if (fwrite("VINEVM3\0", 1, 8, f) != 8) { fclose(f); return VINE_ERR_IO; }
    put32(f, vm->version);
    put32(f, vm->capabilities);
    put64(f, vm->logical_time);
    if (fwrite(vm->graph_hash, 1, 32, f) != 32 || save_graph(f, &vm->graph)) { fclose(f); return VINE_ERR_IO; }
    put32(f, vm->graph_history_count);
    for (i = 0; i < vm->graph_history_count; ++i) {
        if (fwrite(vm->graph_history_hash[i], 1, 32, f) != 32 || save_graph(f, &vm->graph_history[i])) { fclose(f); return VINE_ERR_IO; }
    }
    put32(f, vm->last_output_count);
    for (i = 0; i < VINE_MAX_OUTPUTS; ++i) put32(f, (uint32_t)vm->last_outputs[i]);
    if (save_memory(f, &vm->memory) || save_store(f, &vm->store) ||
        save_blueprints(f, &vm->blueprints) || save_pager(f, &vm->pager) ||
        save_hypervisor(f, &vm->hypervisor) || save_events(f, &vm->events) ||
        save_snapshots(f, &vm->snapshots) || save_devices(f, &vm->devices) || ferror(f)) {
        fclose(f); return VINE_ERR_IO;
    }
    if (fflush(f) != 0 || (payload_len = ftell(f)) < 0 || (unsigned long)payload_len > VINE_VM_FILE_MAX ||
        fseek(f, 0, SEEK_SET) != 0 || fread(vm_file_buffer, 1, (size_t)payload_len, f) != (size_t)payload_len ||
        vine_sha256(vm_file_buffer, (size_t)payload_len, digest) != 0 || fseek(f, 0, SEEK_END) != 0 ||
        fwrite(digest, 1, 32, f) != 32 || fclose(f) != 0) return VINE_ERR_IO;
    return VINE_OK;
}

int vine_vm_load(vine_vm *vm, const char *path) {
    FILE *f;
    char magic[8];
    long total_len, parsed_len;
    uint32_t i, v;
    uint8_t digest[32], actual[32], h[32];
    if (!vm || !path) return VINE_ERR_BAD;
    f = fopen(path, "rb");
    if (!f) return VINE_ERR_IO;
    if (fseek(f, 0, SEEK_END) != 0 || (total_len = ftell(f)) < 40 ||
        (unsigned long)total_len > VINE_VM_FILE_MAX + 32u || fseek(f, 0, SEEK_SET) != 0 ||
        fread(vm_file_buffer, 1, (size_t)total_len, f) != (size_t)total_len) { fclose(f); return VINE_ERR_BAD; }
    memcpy(digest, vm_file_buffer + (size_t)total_len - 32u, 32);
    if (vine_sha256(vm_file_buffer, (size_t)total_len - 32u, actual) != 0 || memcmp(digest, actual, 32) != 0 ||
        fseek(f, 0, SEEK_SET) != 0) { fclose(f); return VINE_ERR_REPLAY; }
    if (fread(magic, 1, 8, f) != 8 || memcmp(magic, "VINEVM3\0", 8) != 0) { fclose(f); return VINE_ERR_BAD; }
    vine_vm_init(vm, 0);
    if (get32(f, &vm->version) || get32(f, &vm->capabilities) || get64(f, &vm->logical_time) ||
        fread(vm->graph_hash, 1, 32, f) != 32 || load_graph(f, &vm->graph)) { fclose(f); return VINE_ERR_BAD; }
    vm->graph_loaded = 1;
    if (get32(f, &vm->graph_history_count) || vm->graph_history_count == 0 || vm->graph_history_count > VINE_GRAPH_HISTORY) { fclose(f); return VINE_ERR_BAD; }
    for (i = 0; i < vm->graph_history_count; ++i) {
        if (fread(vm->graph_history_hash[i], 1, 32, f) != 32 || load_graph(f, &vm->graph_history[i])) { fclose(f); return VINE_ERR_BAD; }
    }
    if (get32(f, &vm->last_output_count) || vm->last_output_count > VINE_MAX_OUTPUTS) { fclose(f); return VINE_ERR_BAD; }
    for (i = 0; i < VINE_MAX_OUTPUTS; ++i) {
        if (get32(f, &v)) { fclose(f); return VINE_ERR_BAD; }
        vm->last_outputs[i] = (int32_t)v;
    }
    if (load_memory(f, &vm->memory) || load_store(f, &vm->store) || load_blueprints(f, &vm->blueprints) ||
        load_pager(f, &vm->pager) || load_hypervisor(f, &vm->hypervisor) || load_events(f, &vm->events) ||
        load_snapshots(f, &vm->snapshots) || load_devices(f, &vm->devices)) { fclose(f); return VINE_ERR_BAD; }
    parsed_len = ftell(f);
    if (parsed_len < 0 || parsed_len != total_len - 32 || fclose(f) != 0) return VINE_ERR_BAD;
    if (graph_digest(&vm->graph, h) != VINE_OK || memcmp(h, vm->graph_hash, 32) != 0 || !vm_validate(vm)) return VINE_ERR_REPLAY;
    return VINE_OK;
}
