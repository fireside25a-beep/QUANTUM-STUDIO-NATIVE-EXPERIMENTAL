#ifndef VINE_PLACER_ROUTER_H
#define VINE_PLACER_ROUTER_H
#include "../01_VINE_IR/vine_ir.h"
#include <stdint.h>
#define VINE_PHYSICAL_SLOTS 256u

typedef struct {
    uint32_t logical_to_physical[VINE_MAX_CELLS];
    uint32_t cell_count;
    uint64_t seed_commitment;
    uint32_t routing_cost;
} vine_placement;
int vine_place_graph(const vine_graph *g, uint64_t diversification_seed, vine_placement *out);
int vine_placement_validate(const vine_graph *g, const vine_placement *p);
int vine_placements_differ(const vine_placement *a, const vine_placement *b);
#endif
