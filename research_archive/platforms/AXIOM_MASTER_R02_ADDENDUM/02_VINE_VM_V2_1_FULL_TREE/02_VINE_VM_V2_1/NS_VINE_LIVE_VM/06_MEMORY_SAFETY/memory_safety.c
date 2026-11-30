#include "memory_safety.h"
#include <string.h>

void vine_memory_init(vine_memory *m) {
    uint32_t i;
    if (!m) return;
    memset(m, 0, sizeof(*m));
    m->epoch = 1;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) m->regions[i].generation = 1;
}

int vine_memory_allocate(vine_memory *m, uint16_t size, uint32_t owner_capability, uint16_t *out_region) {
    uint16_t i;
    if (!m || !out_region || size == 0 || size > VINE_MEM_BYTES || owner_capability == 0) return VINE_ERR_BAD;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        vine_region *r = &m->regions[i];
        if (r->state == VINE_REGION_FREE) {
            memset(r->data, 0, sizeof(r->data));
            r->state = VINE_REGION_LIVE;
            r->owner_capability = owner_capability;
            r->released_epoch = 0;
            r->size = size;
            *out_region = i;
            return VINE_OK;
        }
    }
    return VINE_ERR_LIMIT;
}

vine_mem_handle vine_memory_handle(const vine_memory *m, uint16_t region, uint16_t offset) {
    vine_mem_handle h = {region, offset, 0};
    if (m && region < VINE_MEM_REGIONS) h.generation = m->regions[region].generation;
    return h;
}

static int check(const vine_memory *m, vine_mem_handle h, uint32_t capability) {
    const vine_region *r;
    if (!m || h.region >= VINE_MEM_REGIONS) return VINE_ERR_BOUNDS;
    r = &m->regions[h.region];
    if (r->state != VINE_REGION_LIVE || h.generation != r->generation) return VINE_ERR_STALE;
    if ((capability & r->owner_capability) != r->owner_capability) return VINE_ERR_CAPABILITY;
    if (h.offset >= r->size) return VINE_ERR_BOUNDS;
    return VINE_OK;
}

int vine_memory_read(const vine_memory *m, vine_mem_handle h, uint32_t capability, uint8_t *out) {
    int rc;
    if (!out) return VINE_ERR_BAD;
    rc = check(m, h, capability);
    if (rc != VINE_OK) return rc;
    *out = m->regions[h.region].data[h.offset];
    return VINE_OK;
}

int vine_memory_write(vine_memory *m, vine_mem_handle h, uint32_t capability, uint8_t value) {
    int rc = check(m, h, capability);
    if (rc != VINE_OK) return rc;
    m->regions[h.region].data[h.offset] = value;
    return VINE_OK;
}

int vine_memory_release(vine_memory *m, uint16_t region, uint32_t capability) {
    vine_region *r;
    if (!m || region >= VINE_MEM_REGIONS) return VINE_ERR_BOUNDS;
    r = &m->regions[region];
    if (r->state != VINE_REGION_LIVE) return VINE_ERR_STALE;
    if ((capability & r->owner_capability) != r->owner_capability) return VINE_ERR_CAPABILITY;
    memset(r->data, 0, sizeof(r->data));
    r->state = VINE_REGION_QUARANTINED;
    r->released_epoch = m->epoch;
    r->owner_capability = 0;
    r->size = 0;
    r->generation++;
    if (r->generation == 0) r->generation = 1;
    return VINE_OK;
}

void vine_memory_advance_epoch(vine_memory *m) { if (m) m->epoch++; }

int vine_memory_reap(vine_memory *m, uint32_t quarantine_epochs) {
    uint32_t i;
    int count = 0;
    if (!m) return VINE_ERR_BAD;
    for (i = 0; i < VINE_MEM_REGIONS; ++i) {
        vine_region *r = &m->regions[i];
        if (r->state == VINE_REGION_QUARANTINED && m->epoch - r->released_epoch >= quarantine_epochs) {
            memset(r->data, 0, sizeof(r->data));
            r->state = VINE_REGION_FREE;
            count++;
        }
    }
    return count;
}

int vine_memory_all_zero(const vine_memory *m, uint16_t region) {
    uint32_t i;
    if (!m || region >= VINE_MEM_REGIONS) return 0;
    for (i = 0; i < VINE_MEM_BYTES; ++i) if (m->regions[region].data[i] != 0) return 0;
    return 1;
}
