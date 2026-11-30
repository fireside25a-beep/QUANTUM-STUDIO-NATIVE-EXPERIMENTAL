#ifndef VINE_IR_H
#define VINE_IR_H
#include <stddef.h>
#include <stdint.h>

#define VINE_MAX_CELLS 128u
#define VINE_MAX_INPUTS 16u
#define VINE_MAX_OUTPUTS 16u
#define VINE_CANONICAL_MAX 32768u
#define VINE_CAP_DISPLAY (1u<<0)
#define VINE_CAP_INPUT   (1u<<1)
#define VINE_CAP_STORAGE (1u<<2)
#define VINE_CAP_AUDIO   (1u<<3)
#define VINE_CAP_TIMER   (1u<<4)
#define VINE_CAP_CONFIG  (1u<<5)
#define VINE_CAP_TRACE   (1u<<6)

typedef enum {
    VINE_OK=0,
    VINE_ERR_LIMIT=-1,
    VINE_ERR_BAD=-2,
    VINE_ERR_DEPENDENCY=-3,
    VINE_ERR_BOUNDS=-4,
    VINE_ERR_STALE=-5,
    VINE_ERR_CAPABILITY=-6,
    VINE_ERR_REPLAY=-7,
    VINE_ERR_SIGNATURE=-8,
    VINE_ERR_UNSUPPORTED=-9,
    VINE_ERR_STATE=-10,
    VINE_ERR_IO=-11
} vine_status;

typedef enum {
    VINE_OP_CONST=0,
    VINE_OP_INPUT=1,
    VINE_OP_ADD=2,
    VINE_OP_SUB=3,
    VINE_OP_MUL=4,
    VINE_OP_XOR=5,
    VINE_OP_EQ=6,
    VINE_OP_SELECT=7
} vine_op;

typedef struct {
    uint32_t id;
    vine_op op;
    int32_t dep_a;
    int32_t dep_b;
    int32_t dep_c;
    int32_t literal;
    uint16_t input_slot;
    uint16_t reserved;
    uint32_t capability_mask;
} vine_cell;

typedef struct {
    uint32_t version;
    uint32_t cell_count;
    uint32_t input_count;
    uint32_t output_count;
    uint32_t output_cell[VINE_MAX_OUTPUTS];
    vine_cell cells[VINE_MAX_CELLS];
} vine_graph;

void vine_graph_init(vine_graph *g, uint32_t version);
int vine_graph_add(vine_graph *g, vine_op op, int32_t a, int32_t b, int32_t c,
                   int32_t literal, uint16_t input_slot, uint32_t cap_mask,
                   uint32_t *out_id);
int vine_graph_set_outputs(vine_graph *g, const uint32_t *ids, size_t count);
int vine_graph_validate(const vine_graph *g);
const char *vine_op_name(vine_op op);

#endif
