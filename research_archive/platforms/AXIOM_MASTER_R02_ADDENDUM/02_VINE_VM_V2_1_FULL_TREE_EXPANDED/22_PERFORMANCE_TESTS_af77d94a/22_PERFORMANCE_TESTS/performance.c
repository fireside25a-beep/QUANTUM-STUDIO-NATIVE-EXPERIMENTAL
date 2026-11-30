#define _POSIX_C_SOURCE 200809L
#include "../01_VINE_IR/vine_ir.h"
#include "../07_WAVE_SCHEDULER/wave_scheduler.h"
#include <stdio.h>
#include <time.h>
static vine_graph graph(void){vine_graph g;uint32_t a,b,c,d,e,o;vine_graph_init(&g,2);vine_graph_add(&g,VINE_OP_INPUT,-1,-1,-1,0,0,0,&a);vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,3,0,0,&b);vine_graph_add(&g,VINE_OP_ADD,a,b,-1,0,0,0,&c);vine_graph_add(&g,VINE_OP_CONST,-1,-1,-1,7,0,0,&d);vine_graph_add(&g,VINE_OP_MUL,c,d,-1,0,0,0,&e);vine_graph_add(&g,VINE_OP_XOR,e,b,-1,0,0,0,&o);vine_graph_set_outputs(&g,&o,1);return g;}
static uint64_t ns(struct timespec a,struct timespec b){return (uint64_t)(b.tv_sec-a.tv_sec)*1000000000ull+(uint64_t)(b.tv_nsec-a.tv_nsec);}
int main(void){vine_graph g=graph();vine_wave_result r;int32_t in[1]={9};struct timespec a,b;const uint32_t loops=200000;uint32_t i;volatile int32_t sink=0;if(clock_gettime(CLOCK_MONOTONIC,&a)!=0)return 2;for(i=0;i<loops;i++){in[0]=(int32_t)(i&1023u);if(vine_wave_execute(&g,in,1,0,&r)!=VINE_OK)return 3;sink^=r.value[g.output_cell[0]];}if(clock_gettime(CLOCK_MONOTONIC,&b)!=0)return 2;printf("iterations=%u elapsed_ns=%llu ns_per_wave=%.2f sink=%d\n",loops,(unsigned long long)ns(a,b),(double)ns(a,b)/(double)loops,(int)sink);return 0;}
