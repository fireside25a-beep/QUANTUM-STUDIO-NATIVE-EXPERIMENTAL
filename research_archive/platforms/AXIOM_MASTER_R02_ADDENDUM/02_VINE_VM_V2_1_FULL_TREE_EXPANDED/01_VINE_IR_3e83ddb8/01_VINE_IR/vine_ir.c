#include "vine_ir.h"
#include <string.h>

void vine_graph_init(vine_graph *g, uint32_t version) {
    if (!g) return;
    memset(g, 0, sizeof(*g));
    g->version = version;
}

static int deps_valid_for_append(const vine_graph *g, vine_op op, int32_t a, int32_t b, int32_t c) {
    uint32_t n = g->cell_count;
    if (op == VINE_OP_CONST || op == VINE_OP_INPUT) return 1;
    if (a < 0 || (uint32_t)a >= n) return 0;
    if (op == VINE_OP_ADD || op == VINE_OP_SUB || op == VINE_OP_MUL || op == VINE_OP_XOR || op == VINE_OP_EQ) {
        return b >= 0 && (uint32_t)b < n;
    }
    if (op == VINE_OP_SELECT) {
        return b >= 0 && c >= 0 && (uint32_t)b < n && (uint32_t)c < n;
    }
    return 0;
}

int vine_graph_add(vine_graph *g, vine_op op, int32_t a, int32_t b, int32_t c,
                   int32_t literal, uint16_t input_slot, uint32_t cap_mask,
                   uint32_t *out_id) {
    vine_cell *cell;
    if (!g || !out_id) return VINE_ERR_BAD;
    if (g->cell_count >= VINE_MAX_CELLS) return VINE_ERR_LIMIT;
    if (op < VINE_OP_CONST || op > VINE_OP_SELECT) return VINE_ERR_BAD;
    if (op == VINE_OP_INPUT) {
        if (input_slot >= VINE_MAX_INPUTS) return VINE_ERR_BOUNDS;
        if ((uint32_t)input_slot + 1u > g->input_count) g->input_count = (uint32_t)input_slot + 1u;
    }
    if (!deps_valid_for_append(g, op, a, b, c)) return VINE_ERR_DEPENDENCY;
    cell = &g->cells[g->cell_count];
    cell->id = g->cell_count;
    cell->op = op;
    cell->dep_a = a;
    cell->dep_b = b;
    cell->dep_c = c;
    cell->literal = literal;
    cell->input_slot = input_slot;
    cell->reserved = 0;
    cell->capability_mask = cap_mask;
    *out_id = g->cell_count;
    g->cell_count++;
    return VINE_OK;
}

int vine_graph_set_outputs(vine_graph *g, const uint32_t *ids, size_t count) {
    size_t i;
    if (!g || (!ids && count)) return VINE_ERR_BAD;
    if (count == 0 || count > VINE_MAX_OUTPUTS) return VINE_ERR_LIMIT;
    for (i = 0; i < count; ++i) if (ids[i] >= g->cell_count) return VINE_ERR_BOUNDS;
    g->output_count = (uint32_t)count;
    for (i = 0; i < count; ++i) g->output_cell[i] = ids[i];
    return VINE_OK;
}

int vine_graph_validate(const vine_graph *g) {
    uint32_t i;
    if (!g || g->version == 0 || g->cell_count == 0 || g->cell_count > VINE_MAX_CELLS) return VINE_ERR_BAD;
    if (g->input_count > VINE_MAX_INPUTS || g->output_count == 0 || g->output_count > VINE_MAX_OUTPUTS) return VINE_ERR_BAD;
    for (i = 0; i < g->cell_count; ++i) {
        const vine_cell *c = &g->cells[i];
        if (c->id != i) return VINE_ERR_BAD;
        if (c->op == VINE_OP_INPUT && c->input_slot >= g->input_count) return VINE_ERR_BOUNDS;
        if (c->op != VINE_OP_CONST && c->op != VINE_OP_INPUT) {
            if (c->dep_a < 0 || (uint32_t)c->dep_a >= i) return VINE_ERR_DEPENDENCY;
            if (c->dep_b < 0 || (uint32_t)c->dep_b >= i) return VINE_ERR_DEPENDENCY;
            if (c->op == VINE_OP_SELECT && (c->dep_c < 0 || (uint32_t)c->dep_c >= i)) return VINE_ERR_DEPENDENCY;
        }
    }
    for (i = 0; i < g->output_count; ++i) if (g->output_cell[i] >= g->cell_count) return VINE_ERR_BOUNDS;
    return VINE_OK;
}

const char *vine_op_name(vine_op op) {
    switch (op) {
        case VINE_OP_CONST: return "CONST";
        case VINE_OP_INPUT: return "INPUT";
        case VINE_OP_ADD: return "ADD";
        case VINE_OP_SUB: return "SUB";
        case VINE_OP_MUL: return "MUL";
        case VINE_OP_XOR: return "XOR";
        case VINE_OP_EQ: return "EQ";
        case VINE_OP_SELECT: return "SELECT";
        default: return "INVALID";
    }
}
