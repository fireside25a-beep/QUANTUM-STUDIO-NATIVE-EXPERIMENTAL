#include "device_ring.h"
#include <string.h>

void vine_device_ring_init(vine_device_ring *ring, uint32_t contract_version, uint32_t enabled_mask) {
    if (!ring) return;
    memset(ring, 0, sizeof(*ring));
    ring->contract_version = contract_version;
    ring->enabled_mask = enabled_mask;
}

int vine_device_authorize(const vine_device_ring *ring, vine_port_id port, uint32_t capability, size_t payload_size) {
    const vine_port_contract *c;
    if (!ring || (unsigned)port >= VINE_PORT_COUNT) return VINE_ERR_BAD;
    if ((ring->enabled_mask & (1u << (unsigned)port)) == 0) return VINE_ERR_CAPABILITY;
    c = vine_hardware_contract(port);
    if (!c) return VINE_ERR_BAD;
    if ((capability & c->capability) != c->capability) return VINE_ERR_CAPABILITY;
    if (payload_size > c->max_payload) return VINE_ERR_LIMIT;
    return VINE_OK;
}

void vine_device_record(vine_device_ring *ring, vine_port_id port, int outbound) {
    if (!ring || (unsigned)port >= VINE_PORT_COUNT) return;
    if (outbound) ring->tx_count[port]++;
    else ring->rx_count[port]++;
}
