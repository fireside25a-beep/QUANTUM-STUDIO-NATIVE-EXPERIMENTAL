#include "smart_hypervisor.h"
#include <string.h>
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"

void vine_hypervisor_init(vine_hypervisor*h){if(h)memset(h,0,sizeof(*h));}
int vine_activation_validate(const vine_activation*a){if(!a||a->child_id==a->parent_id||a->depth==0||a->depth>VINE_MAX_RECURSION)return VINE_ERR_BAD;if((a->child_capabilities&a->parent_capabilities)!=a->child_capabilities)return VINE_ERR_CAPABILITY;if(a->memory_budget==0||a->event_budget==0||a->cost_budget==0)return VINE_ERR_LIMIT;return VINE_OK;}

int vine_resource_budget_init(const vine_activation *a, vine_resource_budget *out) {
    if (!a || !out) return VINE_ERR_BAD;
    if (vine_activation_validate(a) != VINE_OK) return VINE_ERR_BAD;
    out->memory_remaining = a->memory_budget;
    out->event_remaining = a->event_budget;
    out->cost_remaining = a->cost_budget;
    return VINE_OK;
}

int vine_resource_consume(vine_resource_budget *budget, uint32_t memory, uint32_t events, uint32_t cost) {
    if (!budget) return VINE_ERR_BAD;
    /* Compare before subtracting. This is the fail-closed rule that prevents
     * unsigned wrap from turning an exhausted budget into a huge budget. */
    if (memory > budget->memory_remaining || events > budget->event_remaining || cost > budget->cost_remaining) return VINE_ERR_LIMIT;
    budget->memory_remaining -= memory;
    budget->event_remaining -= events;
    budget->cost_remaining -= cost;
    return VINE_OK;
}

int vine_hypervisor_validate_swap(vine_hypervisor*h,const vine_spatial_pager*p,const vine_blueprint_registry*r,const vine_swap_token*t){const vine_zone*z;const vine_blueprint*to;if(!h||!p||!r||!t||t->zone>=VINE_ZONES)return VINE_ERR_BAD;z=&p->zones[t->zone];to=vine_blueprint_get(r,t->to_blueprint);if(!to){h->denied++;return VINE_ERR_BAD;}if(t->nonce==0||t->nonce<=h->last_nonce[t->zone]){h->denied++;return VINE_ERR_REPLAY;}if(z->active_blueprint!=t->from_blueprint||z->epoch!=t->source_epoch||t->target_epoch!=t->source_epoch+1u){h->denied++;return VINE_ERR_STALE;}if((t->capability_mask&to->capability_mask)!=to->capability_mask){h->denied++;return VINE_ERR_CAPABILITY;}h->last_nonce[t->zone]=t->nonce;h->accepted++;return VINE_OK;}

static int recursive_visit(const vine_graph *graphs, uint16_t graph_count,
                           const vine_activation *links, uint16_t link_count,
                           uint16_t current, int32_t input, uint32_t caps,
                           uint16_t depth, uint16_t *seen, vine_resource_budget *budget,
                           vine_recursive_result *out) {
    vine_wave_result wr;
    int32_t in[1] = {input};
    uint16_t i;
    int32_t value;
    if (current >= graph_count || depth == 0 || depth > VINE_MAX_RECURSION || current >= 16u) return VINE_ERR_LIMIT;
    if ((*seen & (uint16_t)(1u << current)) != 0) return VINE_ERR_REPLAY;
    *seen |= (uint16_t)(1u << current);
    if (vine_wave_execute(&graphs[current], in, 1, caps, &wr) != VINE_OK || graphs[current].output_count == 0) return VINE_ERR_STATE;
    if (budget && vine_resource_consume(budget, 0, 1, wr.fired) != VINE_OK) return VINE_ERR_LIMIT;
    value = wr.value[graphs[current].output_cell[0]];
    out->output[current] = value;
    out->visited++;
    for (i = 0; i < link_count; ++i) {
        const vine_activation *a = &links[i];
        if (a->parent_id == current) {
            vine_resource_budget child_budget;
            int rc;
            if (a->child_id >= graph_count || a->depth != depth + 1u || vine_activation_validate(a) != VINE_OK) return VINE_ERR_BAD;
            if ((a->parent_capabilities & caps) != a->parent_capabilities) return VINE_ERR_CAPABILITY;
            if (vine_resource_budget_init(a, &child_budget) != VINE_OK) return VINE_ERR_LIMIT;
            rc = recursive_visit(graphs, graph_count, links, link_count, (uint16_t)a->child_id, value,
                                 a->child_capabilities, (uint16_t)(depth + 1u), seen, &child_budget, out);
            if (rc != VINE_OK) return rc;
        }
    }
    return VINE_OK;
}

int vine_recursive_run(const vine_graph *graphs, uint16_t graph_count,
                       const vine_activation *links, uint16_t link_count,
                       uint16_t root_graph, int32_t root_input,
                       uint32_t root_capabilities, vine_recursive_result *out) {
    uint16_t seen = 0;
    if (!graphs || !out || graph_count == 0 || graph_count > VINE_MAX_RECURSION || root_graph >= graph_count) return VINE_ERR_BAD;
    if (link_count && !links) return VINE_ERR_BAD;
    memset(out, 0, sizeof(*out));
    return recursive_visit(graphs, graph_count, links, link_count, root_graph, root_input, root_capabilities, 1, &seen, 0, out);
}
