#ifndef NSDF_H
#define NSDF_H
#include <stddef.h>
#include <stdint.h>

enum nsdf_op { NSDF_CONST, NSDF_ADD, NSDF_MUL };
enum nsdf_status { NSDF_OK=0, NSDF_LIMIT=-1, NSDF_BAD=-2, NSDF_CYCLE=-3, NSDF_STALE=-4, NSDF_BOUNDS=-5 };
typedef struct { uint32_t index, generation; } nsdf_handle;
typedef struct { enum nsdf_op op; int32_t a, b, value; } nsdf_cell;
typedef struct { nsdf_cell cell[128]; size_t count; } nsdf_graph;
typedef struct { uint32_t generation; size_t size; uint8_t *data; } nsdf_region;
void nsdf_graph_init(nsdf_graph *g);
int nsdf_add(nsdf_graph *g, enum nsdf_op op, int32_t a, int32_t b, int32_t value, int32_t *out);
int nsdf_eval(const nsdf_graph *g, int32_t *out, size_t out_count);
int nsdf_region_create(nsdf_region *r, size_t size);
void nsdf_region_destroy(nsdf_region *r);
nsdf_handle nsdf_region_handle(const nsdf_region *r, size_t index);
int nsdf_region_read(const nsdf_region *r, nsdf_handle h, uint8_t *out);
int nsdf_region_write(nsdf_region *r, nsdf_handle h, uint8_t value);
#endif
