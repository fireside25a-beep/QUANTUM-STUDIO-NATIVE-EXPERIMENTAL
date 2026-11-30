#include "../01_VINE_IR/vine_ir.h"
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"
#include <stdio.h>
int main(void){vine_graph g;vine_wave_result r;uint32_t a,b,c,o;int32_t in[1]={5};vine_graph_init(&g,2);if(vine_graph_add(&g,VINE_OP_INPUT,-1,-1,-1,0,0,0,&a)!=VINE_OK||vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,4,0,0,&b)!=VINE_OK||vine_graph_add(&g,VINE_OP_MUL,a,b,-1,0,0,0,&c)!=VINE_OK||vine_graph_add(&g,VINE_OP_ADD,c,b,-1,0,0,0,&o)!=VINE_OK||vine_graph_set_outputs(&g,&o,1)!=VINE_OK||vine_wave_execute(&g,in,1,0,&r)!=VINE_OK)return 1;printf("result=%d activated_cells=%u scheduler_waves=%u deterministic_work_units=%u\n",r.value[o],r.fired,r.waves,r.fired+r.waves);printf("joules=UNAVAILABLE reason=no_host_energy_counter\n");return 0;}
