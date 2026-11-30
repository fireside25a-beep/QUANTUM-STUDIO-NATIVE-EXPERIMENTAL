#ifndef VINE_DEVICE_ACCESS_H
#define VINE_DEVICE_ACCESS_H
#include "../05_DEVICE_BOUNDARY_RING/device_ring.h"
#include "../17_GRAPHICS_PRESENTATION/graphics.h"
#include <stdint.h>
int vine_device_present_frame(vine_device_ring *ring, uint32_t capability, const vine_frame *frame, const char *path);
int vine_device_input_event(vine_device_ring *ring, uint32_t capability, int32_t code, int32_t value, int32_t out_pair[2]);
#endif
