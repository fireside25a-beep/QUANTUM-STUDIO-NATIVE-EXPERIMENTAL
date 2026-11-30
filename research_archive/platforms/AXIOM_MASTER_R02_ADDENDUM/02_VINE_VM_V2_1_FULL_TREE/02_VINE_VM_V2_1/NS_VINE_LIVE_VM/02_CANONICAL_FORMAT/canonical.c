#include "canonical.h"
#include <stdio.h>
#include <string.h>

#define UNMAPPED UINT32_MAX

typedef struct {
    uint32_t op;
    int32_t a;
    int32_t b;
    int32_t c;
    int32_t literal;
    uint32_t input_slot;
    uint32_t capability_mask;
} canonical_key;

static int op_commutative(vine_op op) {
    return op == VINE_OP_ADD || op == VINE_OP_MUL || op == VINE_OP_XOR || op == VINE_OP_EQ;
}

static int cell_ready(const vine_graph *g, uint32_t index, const uint32_t map[VINE_MAX_CELLS]) {
    const vine_cell *c = &g->cells[index];
    if (c->op == VINE_OP_CONST || c->op == VINE_OP_INPUT) return 1;
    if (c->dep_a < 0 || c->dep_b < 0 || map[(uint32_t)c->dep_a] == UNMAPPED || map[(uint32_t)c->dep_b] == UNMAPPED) return 0;
    if (c->op == VINE_OP_SELECT && (c->dep_c < 0 || map[(uint32_t)c->dep_c] == UNMAPPED)) return 0;
    return 1;
}

static canonical_key make_key(const vine_graph *g, uint32_t index, const uint32_t map[VINE_MAX_CELLS]) {
    const vine_cell *c = &g->cells[index];
    canonical_key k;
    memset(&k, 0, sizeof(k));
    k.op = (uint32_t)c->op;
    k.a = -1;
    k.b = -1;
    k.c = -1;
    k.capability_mask = c->capability_mask;
    if (c->op == VINE_OP_CONST) {
        k.literal = c->literal;
    } else if (c->op == VINE_OP_INPUT) {
        k.input_slot = c->input_slot;
    } else {
        k.a = (int32_t)map[(uint32_t)c->dep_a];
        k.b = (int32_t)map[(uint32_t)c->dep_b];
        if (op_commutative(c->op) && k.a > k.b) {
            int32_t t = k.a;
            k.a = k.b;
            k.b = t;
        }
        if (c->op == VINE_OP_SELECT) k.c = (int32_t)map[(uint32_t)c->dep_c];
    }
    return k;
}

static int key_compare(const canonical_key *a, const canonical_key *b) {
#define CMP(field) do { if (a->field < b->field) return -1; if (a->field > b->field) return 1; } while (0)
    CMP(op);
    CMP(a);
    CMP(b);
    CMP(c);
    CMP(literal);
    CMP(input_slot);
    CMP(capability_mask);
#undef CMP
    return 0;
}

static void write_normalized_cell(vine_cell *dst, uint32_t id, const canonical_key *k) {
    memset(dst, 0, sizeof(*dst));
    dst->id = id;
    dst->op = (vine_op)k->op;
    dst->dep_a = k->a;
    dst->dep_b = k->b;
    dst->dep_c = k->c;
    dst->literal = k->literal;
    dst->input_slot = (uint16_t)k->input_slot;
    dst->capability_mask = k->capability_mask;
}

int vine_graph_normalize(const vine_graph *g, vine_graph *out) {
    uint32_t map[VINE_MAX_CELLS];
    uint8_t assigned[VINE_MAX_CELLS];
    uint32_t done = 0;
    uint32_t i;
    if (!g || !out || vine_graph_validate(g) != VINE_OK) return VINE_ERR_BAD;
    memset(out, 0, sizeof(*out));
    memset(assigned, 0, sizeof(assigned));
    for (i = 0; i < VINE_MAX_CELLS; ++i) map[i] = UNMAPPED;
    out->version = g->version;
    out->input_count = g->input_count;

    while (done < g->cell_count) {
        canonical_key best;
        int have_best = 0;
        uint32_t group_count = 0;
        uint32_t base;

        for (i = 0; i < g->cell_count; ++i) {
            canonical_key k;
            if (assigned[i] || !cell_ready(g, i, map)) continue;
            k = make_key(g, i, map);
            if (!have_best || key_compare(&k, &best) < 0) {
                best = k;
                have_best = 1;
            }
        }
        if (!have_best) return VINE_ERR_DEPENDENCY;

        for (i = 0; i < g->cell_count; ++i) {
            canonical_key k;
            if (assigned[i] || !cell_ready(g, i, map)) continue;
            k = make_key(g, i, map);
            if (key_compare(&k, &best) == 0) group_count++;
        }
        if (group_count == 0 || out->cell_count > VINE_MAX_CELLS - group_count) return VINE_ERR_LIMIT;
        base = out->cell_count;

        /* Equivalent cells intentionally share the representative for all
         * downstream references. Their multiplicity is retained as duplicate
         * canonical cells, so capacity/resource accounting is unchanged. */
        for (i = 0; i < g->cell_count; ++i) {
            canonical_key k;
            if (assigned[i] || !cell_ready(g, i, map)) continue;
            k = make_key(g, i, map);
            if (key_compare(&k, &best) == 0) {
                map[i] = base;
                assigned[i] = 1;
            }
        }
        for (i = 0; i < group_count; ++i) {
            write_normalized_cell(&out->cells[out->cell_count], out->cell_count, &best);
            out->cell_count++;
            done++;
        }
    }

    out->output_count = g->output_count;
    for (i = 0; i < g->output_count; ++i) {
        uint32_t old = g->output_cell[i];
        if (old >= g->cell_count || map[old] == UNMAPPED) return VINE_ERR_BAD;
        out->output_cell[i] = map[old];
    }
    return vine_graph_validate(out);
}

static int appendf(char *out, size_t cap, size_t *used, const char *fmt,
                   unsigned a, unsigned b, int c, int d, int e, int f, unsigned g, unsigned h) {
    int n;
    if (*used >= cap) return VINE_ERR_LIMIT;
    n = snprintf(out + *used, cap - *used, fmt, a, b, c, d, e, f, g, h);
    if (n < 0 || (size_t)n >= cap - *used) return VINE_ERR_LIMIT;
    *used += (size_t)n;
    return VINE_OK;
}

int vine_graph_canonical(const vine_graph *g, char *out, size_t cap, size_t *out_len) {
    vine_graph ng;
    size_t used = 0;
    uint32_t i;
    int n;
    if (!g || !out || !out_len || cap == 0) return VINE_ERR_BAD;
    if (vine_graph_normalize(g, &ng) != VINE_OK) return VINE_ERR_BAD;
    n = snprintf(out, cap, "VINE-IR\nversion=%u\ncells=%u\ninputs=%u\noutputs=%u\n",
                 ng.version, ng.cell_count, ng.input_count, ng.output_count);
    if (n < 0 || (size_t)n >= cap) return VINE_ERR_LIMIT;
    used = (size_t)n;
    for (i = 0; i < ng.cell_count; ++i) {
        const vine_cell *c = &ng.cells[i];
        int rc = appendf(out, cap, &used,
                         "cell=%u op=%u a=%d b=%d c=%d lit=%d input=%u cap=%u\n",
                         c->id, (unsigned)c->op, c->dep_a, c->dep_b, c->dep_c,
                         c->literal, (unsigned)c->input_slot, c->capability_mask);
        if (rc != VINE_OK) return rc;
    }
    for (i = 0; i < ng.output_count; ++i) {
        n = snprintf(out + used, cap - used, "out=%u cell=%u\n", i, ng.output_cell[i]);
        if (n < 0 || (size_t)n >= cap - used) return VINE_ERR_LIMIT;
        used += (size_t)n;
    }
    *out_len = used;
    return VINE_OK;
}
