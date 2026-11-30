#ifndef VINE_CANONICAL_H
#define VINE_CANONICAL_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

/*
 * Build a deterministic executable graph whose cell order depends on graph
 * semantics rather than source insertion order. Equivalent ready cells are
 * grouped; references target the group's canonical representative.
 */
int vine_graph_normalize(const vine_graph *g, vine_graph *out);
int vine_graph_canonical(const vine_graph *g, char *out, size_t cap, size_t *out_len);
#endif
