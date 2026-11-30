#ifndef VINE_MEMORY_SAFETY_H
#define VINE_MEMORY_SAFETY_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

#define VINE_MEM_REGIONS 32u
#define VINE_MEM_BYTES 256u

typedef enum { VINE_REGION_FREE=0, VINE_REGION_LIVE=1, VINE_REGION_QUARANTINED=2 } vine_region_state;
typedef struct { uint16_t region; uint16_t offset; uint32_t generation; } vine_mem_handle;
typedef struct {
    vine_region_state state;
    uint32_t generation;
    uint32_t owner_capability;
    uint32_t released_epoch;
    uint16_t size;
    uint8_t data[VINE_MEM_BYTES];
} vine_region;
typedef struct { vine_region regions[VINE_MEM_REGIONS]; uint32_t epoch; } vine_memory;

void vine_memory_init(vine_memory *m);
int vine_memory_allocate(vine_memory *m, uint16_t size, uint32_t owner_capability, uint16_t *out_region);
vine_mem_handle vine_memory_handle(const vine_memory *m, uint16_t region, uint16_t offset);
int vine_memory_read(const vine_memory *m, vine_mem_handle h, uint32_t capability, uint8_t *out);
int vine_memory_write(vine_memory *m, vine_mem_handle h, uint32_t capability, uint8_t value);
int vine_memory_release(vine_memory *m, uint16_t region, uint32_t capability);
void vine_memory_advance_epoch(vine_memory *m);
int vine_memory_reap(vine_memory *m, uint32_t quarantine_epochs);
int vine_memory_all_zero(const vine_memory *m, uint16_t region);
#endif
