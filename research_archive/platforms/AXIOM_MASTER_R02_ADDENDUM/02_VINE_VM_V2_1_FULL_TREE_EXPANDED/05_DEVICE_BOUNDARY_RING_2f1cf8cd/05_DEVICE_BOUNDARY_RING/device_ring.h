#ifndef VINE_DEVICE_RING_H
#define VINE_DEVICE_RING_H
#include "../04_HARDWARE_CONTRACT/hardware_contract.h"
#include <stddef.h>
#include <stdint.h>

typedef struct {
    uint32_t contract_version;
    uint32_t enabled_mask;
    uint64_t tx_count[VINE_PORT_COUNT];
    uint64_t rx_count[VINE_PORT_COUNT];
} vine_device_ring;

void vine_device_ring_init(vine_device_ring *ring, uint32_t contract_version, uint32_t enabled_mask);
int vine_device_authorize(const vine_device_ring *ring, vine_port_id port, uint32_t capability, size_t payload_size);
void vine_device_record(vine_device_ring *ring, vine_port_id port, int outbound);
#endif
