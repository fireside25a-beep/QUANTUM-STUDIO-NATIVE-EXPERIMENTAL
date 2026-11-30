#ifndef VINE_SNAPSHOTS_H
#define VINE_SNAPSHOTS_H
#include "../01_VINE_IR/vine_ir.h"
#include "../06_MEMORY_SAFETY/memory_safety.h"
#include "../10_SPATIAL_PAGING/spatial_paging.h"
#include "../14_EVENT_STREAMS/event_streams.h"
#include <stdint.h>
#define VINE_SNAPSHOTS 16u

typedef struct {
    uint8_t used;
    uint8_t digest[32];
    uint32_t version;
    uint64_t logical_time;
    uint32_t event_count;
    uint32_t graph_history_index;
    uint8_t graph_hash[32];
    uint32_t last_output_count;
    int32_t last_outputs[VINE_MAX_OUTPUTS];
    vine_memory memory;
    vine_spatial_pager pager;
} vine_snapshot;

typedef struct { vine_snapshot items[VINE_SNAPSHOTS]; uint32_t count; } vine_snapshot_store;

void vine_snapshots_init(vine_snapshot_store *s);
int vine_snapshot_capture(vine_snapshot_store *s, uint32_t version, uint64_t logical_time,
                          const vine_event_log *events, uint32_t graph_history_index,
                          const uint8_t graph_hash[32],
                          const int32_t *outputs, uint32_t output_count,
                          const vine_memory *memory, const vine_spatial_pager *pager,
                          uint16_t *out_index);
int vine_snapshot_verify(const vine_snapshot *s);
#endif
