#include "wave_scheduler.h"
#include <string.h>

static int dep_ready(const vine_wave_result *r, int32_t dep) {
    return dep >= 0 && (uint32_t)dep < VINE_MAX_CELLS && r->ready[(uint32_t)dep];
}

int vine_wave_execute(const vine_graph *g, const int32_t *inputs, size_t input_count,
                      uint32_t capabilities, vine_wave_result *result) {
    uint32_t completed = 0;
    if (!g || !result || (input_count && !inputs)) return VINE_ERR_BAD;
    if (vine_graph_validate(g) != VINE_OK) return VINE_ERR_BAD;
    if (input_count < g->input_count) return VINE_ERR_BOUNDS;
    memset(result, 0, sizeof(*result));
    while (completed < g->cell_count) {
        uint32_t i;
        uint32_t progress = 0;
        result->waves++;
        if (result->waves > g->cell_count + 1u) return VINE_ERR_DEPENDENCY;
        for (i = 0; i < g->cell_count; ++i) {
            const vine_cell *c = &g->cells[i];
            int32_t a=0,b=0,d=0;
            if (result->ready[i]) continue;
            if ((capabilities & c->capability_mask) != c->capability_mask) return VINE_ERR_CAPABILITY;
            if (c->op == VINE_OP_CONST) {
                result->value[i] = c->literal;
            } else if (c->op == VINE_OP_INPUT) {
                if (c->input_slot >= input_count) return VINE_ERR_BOUNDS;
                result->value[i] = inputs[c->input_slot];
            } else {
                if (!dep_ready(result,c->dep_a) || !dep_ready(result,c->dep_b)) continue;
                a=result->value[c->dep_a]; b=result->value[c->dep_b];
                if (c->op == VINE_OP_SELECT) {
                    if (!dep_ready(result,c->dep_c)) continue;
                    d=result->value[c->dep_c];
                }
                switch(c->op) {
                    case VINE_OP_ADD: result->value[i]=(int32_t)((uint32_t)a+(uint32_t)b); break;
                    case VINE_OP_SUB: result->value[i]=(int32_t)((uint32_t)a-(uint32_t)b); break;
                    case VINE_OP_MUL: result->value[i]=(int32_t)((uint32_t)a*(uint32_t)b); break;
                    case VINE_OP_XOR: result->value[i]=a^b; break;
                    case VINE_OP_EQ: result->value[i]=(a==b)?1:0; break;
                    case VINE_OP_SELECT: result->value[i]=a?b:d; break;
                    default: return VINE_ERR_BAD;
                }
            }
            result->ready[i]=1;
            result->fired++;
            completed++;
            progress++;
        }
        if (!progress) return VINE_ERR_DEPENDENCY;
    }
    return VINE_OK;
}
