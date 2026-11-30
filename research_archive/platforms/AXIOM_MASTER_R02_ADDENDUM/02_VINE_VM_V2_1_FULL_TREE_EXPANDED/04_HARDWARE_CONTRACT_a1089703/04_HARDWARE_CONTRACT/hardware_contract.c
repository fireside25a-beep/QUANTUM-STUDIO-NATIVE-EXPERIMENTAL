#include "hardware_contract.h"

static const vine_port_contract ports[VINE_PORT_COUNT] = {
    {VINE_PORT_DISPLAY,"display",VINE_CAP_DISPLAY,262144u,16667u,1},
    {VINE_PORT_INPUT,"input",VINE_CAP_INPUT,64u,1000u,0},
    {VINE_PORT_STORAGE,"storage",VINE_CAP_STORAGE,4096u,50000u,2},
    {VINE_PORT_AUDIO,"audio",VINE_CAP_AUDIO,4096u,10000u,1},
    {VINE_PORT_TIMER,"timer",VINE_CAP_TIMER,16u,1000u,0},
    {VINE_PORT_CONFIG,"config",VINE_CAP_CONFIG,4096u,100000u,0},
    {VINE_PORT_TRACE,"trace",VINE_CAP_TRACE,4096u,100000u,1}
};
const vine_port_contract *vine_hardware_contract(vine_port_id id) {
    if ((unsigned)id >= VINE_PORT_COUNT) return 0;
    return &ports[id];
}
int vine_hardware_contract_validate(void) {
    unsigned i,j;
    for(i=0;i<VINE_PORT_COUNT;i++) {
        if(!ports[i].name || ports[i].capability==0 || ports[i].max_payload==0) return VINE_ERR_BAD;
        for(j=i+1;j<VINE_PORT_COUNT;j++) if(ports[i].id==ports[j].id) return VINE_ERR_BAD;
    }
    return VINE_OK;
}
