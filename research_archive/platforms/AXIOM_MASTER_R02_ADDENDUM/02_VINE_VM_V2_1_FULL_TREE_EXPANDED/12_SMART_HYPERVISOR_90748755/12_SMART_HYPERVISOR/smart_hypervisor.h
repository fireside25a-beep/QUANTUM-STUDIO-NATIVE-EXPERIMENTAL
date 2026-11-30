#ifndef VINE_SMART_HYPERVISOR_H
#define VINE_SMART_HYPERVISOR_H
#include "../01_VINE_IR/vine_ir.h"
#include "../10_SPATIAL_PAGING/spatial_paging.h"
#include <stdint.h>
#define VINE_MAX_RECURSION 16u

typedef struct {
    uint32_t parent_id;
    uint32_t child_id;
    uint16_t depth;
    uint16_t reserved;
    uint32_t parent_capabilities;
    uint32_t child_capabilities;
    uint32_t memory_budget;
    uint32_t event_budget;
    uint32_t cost_budget;
} vine_activation;

typedef struct {
    uint32_t memory_remaining;
    uint32_t event_remaining;
    uint32_t cost_remaining;
} vine_resource_budget;

typedef struct { uint64_t last_nonce[VINE_ZONES]; uint32_t denied; uint32_t accepted; } vine_hypervisor;
void vine_hypervisor_init(vine_hypervisor *h);
int vine_activation_validate(const vine_activation *a);
int vine_resource_budget_init(const vine_activation *a, vine_resource_budget *out);
int vine_resource_consume(vine_resource_budget *budget, uint32_t memory, uint32_t events, uint32_t cost);
int vine_hypervisor_validate_swap(vine_hypervisor *h, const vine_spatial_pager *p,
                                  const vine_blueprint_registry *r, const vine_swap_token *t);
typedef struct { int32_t output[VINE_MAX_RECURSION]; uint16_t visited; } vine_recursive_result;
int vine_recursive_run(const vine_graph *graphs, uint16_t graph_count,
                       const vine_activation *links, uint16_t link_count,
                       uint16_t root_graph, int32_t root_input,
                       uint32_t root_capabilities, vine_recursive_result *out);
#endif
