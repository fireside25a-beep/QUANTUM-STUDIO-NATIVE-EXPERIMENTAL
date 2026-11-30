#include "snapshots.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <string.h>

#define VINE_SNAPSHOT_DIGEST_BYTES 12288u

static int append32(uint8_t *buf, size_t cap, size_t *n, uint32_t v) {
    if (!buf || !n || *n > cap || cap - *n < 4u) return VINE_ERR_LIMIT;
    buf[(*n)++] = (uint8_t)v;
    buf[(*n)++] = (uint8_t)(v >> 8);
    buf[(*n)++] = (uint8_t)(v >> 16);
    buf[(*n)++] = (uint8_t)(v >> 24);
    return VINE_OK;
}

static int append64(uint8_t *buf, size_t cap, size_t *n, uint64_t v) {
    int rc = append32(buf, cap, n, (uint32_t)v);
    if (rc != VINE_OK) return rc;
    return append32(buf, cap, n, (uint32_t)(v >> 32));
}

static int append_memory(uint8_t *buf, size_t cap, size_t *n, const vine_memory *m) {
    uint32_t i;
    if (!m) return VINE_ERR_BAD;
    if (append32(buf, cap, n, m->epoch) != VINE_OK) return VINE_ERR_LIMIT;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        const vine_region *r = &m->regions[i];
        if (append32(buf, cap, n, (uint32_t)r->state) != VINE_OK ||
            append32(buf, cap, n, r->generation) != VINE_OK ||
            append32(buf, cap, n, r->owner_capability) != VINE_OK ||
            append32(buf, cap, n, r->released_epoch) != VINE_OK ||
            append32(buf, cap, n, r->size) != VINE_OK) return VINE_ERR_LIMIT;
        if (*n > cap || cap - *n < VINE_MEM_BYTES) return VINE_ERR_LIMIT;
        memcpy(buf + *n, r->data, VINE_MEM_BYTES);
        *n += VINE_MEM_BYTES;
    }
    return VINE_OK;
}

static int append_pager(uint8_t *buf, size_t cap, size_t *n, const vine_spatial_pager *p) {
    uint32_t i;
    if (!p) return VINE_ERR_BAD;
    for (i = 0; i < VINE_ZONES; ++i) {
        const vine_zone *z = &p->zones[i];
        if (append32(buf, cap, n, (uint32_t)z->state) != VINE_OK ||
            append32(buf, cap, n, z->active_blueprint) != VINE_OK ||
            append32(buf, cap, n, z->staged_blueprint) != VINE_OK ||
            append32(buf, cap, n, z->state_region) != VINE_OK ||
            append32(buf, cap, n, z->epoch) != VINE_OK ||
            append32(buf, cap, n, z->inflight) != VINE_OK ||
            append32(buf, cap, n, z->capability_mask) != VINE_OK) return VINE_ERR_LIMIT;
    }
    return VINE_OK;
}

static int snapshot_digest(const vine_snapshot *s, uint8_t out[32]) {
    uint8_t buf[VINE_SNAPSHOT_DIGEST_BYTES];
    size_t n = 0;
    uint32_t i;
    if (!s || !out || s->last_output_count > VINE_MAX_OUTPUTS) return VINE_ERR_BAD;
    if (append32(buf, sizeof(buf), &n, s->version) != VINE_OK ||
        append64(buf, sizeof(buf), &n, s->logical_time) != VINE_OK ||
        append32(buf, sizeof(buf), &n, s->event_count) != VINE_OK ||
        append32(buf, sizeof(buf), &n, s->graph_history_index) != VINE_OK) return VINE_ERR_LIMIT;
    if (n > sizeof(buf) || sizeof(buf) - n < 32u) return VINE_ERR_LIMIT;
    memcpy(buf + n, s->graph_hash, 32u);
    n += 32u;
    if (append32(buf, sizeof(buf), &n, s->last_output_count) != VINE_OK) return VINE_ERR_LIMIT;
    for (i = 0; i < s->last_output_count; ++i) {
        if (append32(buf, sizeof(buf), &n, (uint32_t)s->last_outputs[i]) != VINE_OK) return VINE_ERR_LIMIT;
    }
    if (append_memory(buf, sizeof(buf), &n, &s->memory) != VINE_OK ||
        append_pager(buf, sizeof(buf), &n, &s->pager) != VINE_OK) return VINE_ERR_LIMIT;
    return vine_sha256(buf, n, out) == 0 ? VINE_OK : VINE_ERR_BAD;
}

void vine_snapshots_init(vine_snapshot_store *s) {
    if (s) memset(s, 0, sizeof(*s));
}

int vine_snapshot_capture(vine_snapshot_store *s, uint32_t version, uint64_t t,
                          const vine_event_log *events, uint32_t graph_history_index,
                          const uint8_t graph_hash[32], const int32_t *out, uint32_t n,
                          const vine_memory *m, const vine_spatial_pager *p,
                          uint16_t *out_index) {
    uint32_t i;
    if (!s || !events || !graph_hash || !m || !p || !out_index || version == 0 ||
        n > VINE_MAX_OUTPUTS || (n && !out)) return VINE_ERR_BAD;
    if (vine_event_validate(events) != VINE_OK) return VINE_ERR_REPLAY;
    for (i = 0; i < VINE_SNAPSHOTS; ++i) {
        if (!s->items[i].used) {
            vine_snapshot *x = &s->items[i];
            memset(x, 0, sizeof(*x));
            x->used = 1;
            x->version = version;
            x->logical_time = t;
            x->event_count = events->count;
            x->graph_history_index = graph_history_index;
            memcpy(x->graph_hash, graph_hash, 32);
            x->last_output_count = n;
            if (n) memcpy(x->last_outputs, out, n * sizeof(int32_t));
            x->memory = *m;
            x->pager = *p;
            if (snapshot_digest(x, x->digest) != VINE_OK) {
                memset(x, 0, sizeof(*x));
                return VINE_ERR_BAD;
            }
            s->count++;
            *out_index = (uint16_t)i;
            return VINE_OK;
        }
    }
    return VINE_ERR_LIMIT;
}

int vine_snapshot_verify(const vine_snapshot *s) {
    uint8_t d[32];
    if (!s || !s->used) return VINE_ERR_BAD;
    if (snapshot_digest(s, d) != VINE_OK) return VINE_ERR_BAD;
    return memcmp(d, s->digest, 32) == 0 ? VINE_OK : VINE_ERR_REPLAY;
}
