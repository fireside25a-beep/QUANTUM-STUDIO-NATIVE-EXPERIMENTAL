#ifndef VINE_EVENT_STREAMS_H
#define VINE_EVENT_STREAMS_H
#include "../01_VINE_IR/vine_ir.h"
#include <stdint.h>
#define VINE_EVENTS 256u
#define VINE_EVENT_INPUTS 4u

typedef enum { VINE_EVENT_INPUT=1, VINE_EVENT_GRAPH_LOAD=2, VINE_EVENT_SWAP=3, VINE_EVENT_SNAPSHOT=4, VINE_EVENT_DEVICE=5 } vine_event_type;
typedef struct {
    uint64_t id;
    uint64_t logical_time;
    uint64_t causal_parent;
    vine_event_type type;
    uint32_t source_capability;
    uint32_t target;
    int32_t payload[VINE_EVENT_INPUTS];
    uint32_t payload_count;
    int32_t result;
} vine_event;
typedef struct { vine_event events[VINE_EVENTS]; uint32_t count; uint64_t next_id; } vine_event_log;
void vine_event_log_init(vine_event_log *l);
int vine_event_append(vine_event_log *l, uint64_t logical_time, uint64_t causal_parent,
                      vine_event_type type, uint32_t source_capability, uint32_t target,
                      const int32_t *payload, uint32_t payload_count, int32_t result, uint64_t *out_id);
int vine_event_validate(const vine_event_log *l);
#endif
