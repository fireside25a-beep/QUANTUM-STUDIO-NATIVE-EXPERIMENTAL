#ifndef VINE_MICRO_BLUEPRINTS_H
#define VINE_MICRO_BLUEPRINTS_H
#include "../01_VINE_IR/vine_ir.h"
#include <stdint.h>
#define VINE_BLUEPRINTS 32u

typedef struct {
    uint8_t used;
    uint8_t hash[32];
    uint32_t version;
    uint32_t compatibility_class;
    uint32_t capability_mask;
    uint16_t state_bytes;
    uint16_t max_cells;
    vine_graph graph;
} vine_blueprint;
typedef struct { vine_blueprint items[VINE_BLUEPRINTS]; uint32_t count; } vine_blueprint_registry;
void vine_blueprints_init(vine_blueprint_registry *r);
int vine_blueprint_register(vine_blueprint_registry *r, const vine_graph *g, uint32_t version,
                            uint32_t compatibility_class, uint32_t capability_mask,
                            uint16_t state_bytes, uint16_t max_cells, uint16_t *out_index);
const vine_blueprint *vine_blueprint_get(const vine_blueprint_registry *r, uint16_t index);
int vine_blueprint_hash(const vine_graph *g, uint8_t out[32]);
#endif
