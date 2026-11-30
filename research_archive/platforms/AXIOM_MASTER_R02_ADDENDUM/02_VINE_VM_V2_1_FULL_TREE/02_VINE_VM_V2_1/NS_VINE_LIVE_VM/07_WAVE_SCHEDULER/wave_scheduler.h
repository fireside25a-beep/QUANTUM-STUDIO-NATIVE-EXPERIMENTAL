#ifndef VINE_WAVE_SCHEDULER_H
#define VINE_WAVE_SCHEDULER_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>

typedef struct {
    int32_t value[VINE_MAX_CELLS];
    uint8_t ready[VINE_MAX_CELLS];
    uint32_t fired;
    uint32_t waves;
} vine_wave_result;

int vine_wave_execute(const vine_graph *g, const int32_t *inputs, size_t input_count,
                      uint32_t capabilities, vine_wave_result *result);
#endif
