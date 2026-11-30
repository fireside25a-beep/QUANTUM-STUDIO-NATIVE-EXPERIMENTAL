#ifndef VINE_HARDWARE_CONTRACT_H
#define VINE_HARDWARE_CONTRACT_H
#include "../01_VINE_IR/vine_ir.h"
#include <stdint.h>

typedef enum {
    VINE_PORT_DISPLAY=0,
    VINE_PORT_INPUT=1,
    VINE_PORT_STORAGE=2,
    VINE_PORT_AUDIO=3,
    VINE_PORT_TIMER=4,
    VINE_PORT_CONFIG=5,
    VINE_PORT_TRACE=6,
    VINE_PORT_COUNT=7
} vine_port_id;

typedef struct {
    vine_port_id id;
    const char *name;
    uint32_t capability;
    uint32_t max_payload;
    uint32_t timing_budget_us;
    uint8_t direction;
} vine_port_contract;

const vine_port_contract *vine_hardware_contract(vine_port_id id);
int vine_hardware_contract_validate(void);
#endif
