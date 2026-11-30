#ifndef VINE_SPATIAL_PAGING_H
#define VINE_SPATIAL_PAGING_H
#include "../01_VINE_IR/vine_ir.h"
#include "../06_MEMORY_SAFETY/memory_safety.h"
#include "../09_MICRO_BLUEPRINTS/micro_blueprints.h"
#include <stdint.h>
#define VINE_ZONES 16u

typedef enum { VINE_ZONE_EMPTY=0, VINE_ZONE_ACTIVE=1, VINE_ZONE_STAGED=2, VINE_ZONE_QUARANTINE=3 } vine_zone_state;
typedef struct {
    vine_zone_state state;
    uint16_t active_blueprint;
    uint16_t staged_blueprint;
    uint16_t state_region;
    uint16_t reserved;
    uint32_t epoch;
    uint32_t inflight;
    uint32_t capability_mask;
} vine_zone;
typedef struct { vine_zone zones[VINE_ZONES]; } vine_spatial_pager;

typedef struct {
    uint16_t zone;
    uint16_t from_blueprint;
    uint16_t to_blueprint;
    uint16_t reserved;
    uint32_t source_epoch;
    uint32_t target_epoch;
    uint32_t capability_mask;
    uint64_t nonce;
} vine_swap_token;

void vine_spatial_init(vine_spatial_pager *p);
int vine_zone_activate(vine_spatial_pager *p, vine_memory *m, const vine_blueprint_registry *r,
                       uint16_t zone, uint16_t blueprint, uint32_t capability_mask);
int vine_zone_begin_wave(vine_spatial_pager *p, uint16_t zone);
int vine_zone_end_wave(vine_spatial_pager *p, uint16_t zone);
int vine_zone_prepare_swap(vine_spatial_pager *p, const vine_blueprint_registry *r, const vine_swap_token *t);
int vine_zone_commit_swap(vine_spatial_pager *p, vine_memory *m, const vine_blueprint_registry *r, const vine_swap_token *t);
int vine_zone_abort_swap(vine_spatial_pager *p, uint16_t zone);
#endif
