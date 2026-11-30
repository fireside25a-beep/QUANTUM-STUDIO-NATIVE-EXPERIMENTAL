#include "placer_router.h"
#include "../02_CANONICAL_FORMAT/canonical.h"
#include <string.h>

static uint64_t mix64(uint64_t x){x^=x>>30;x*=UINT64_C(0xbf58476d1ce4e5b9);x^=x>>27;x*=UINT64_C(0x94d049bb133111eb);x^=x>>31;return x;}

int vine_place_graph(const vine_graph*g,uint64_t seed,vine_placement*out){
    vine_graph ng;
    uint32_t slots[VINE_PHYSICAL_SLOTS],i,j;
    if(!g||!out||vine_graph_normalize(g,&ng)!=VINE_OK||ng.cell_count>VINE_PHYSICAL_SLOTS)return VINE_ERR_BAD;
    for(i=0;i<VINE_PHYSICAL_SLOTS;i++)slots[i]=i;
    for(i=VINE_PHYSICAL_SLOTS-1;i>0;i--){
        uint64_t r=mix64(seed^(uint64_t)i);
        j=(uint32_t)(r%(i+1u));
        {uint32_t t=slots[i];slots[i]=slots[j];slots[j]=t;}
    }
    memset(out,0,sizeof(*out));
    out->cell_count=ng.cell_count;
    out->seed_commitment=mix64(seed^UINT64_C(0x56494e45504c4143));
    for(i=0;i<ng.cell_count;i++)out->logical_to_physical[i]=slots[i];
    for(i=0;i<ng.cell_count;i++){
        const vine_cell*c=&ng.cells[i];
        if(c->dep_a>=0)out->routing_cost+=(uint32_t)(out->logical_to_physical[i]>out->logical_to_physical[(uint32_t)c->dep_a]?out->logical_to_physical[i]-out->logical_to_physical[(uint32_t)c->dep_a]:out->logical_to_physical[(uint32_t)c->dep_a]-out->logical_to_physical[i]);
        if(c->dep_b>=0)out->routing_cost+=(uint32_t)(out->logical_to_physical[i]>out->logical_to_physical[(uint32_t)c->dep_b]?out->logical_to_physical[i]-out->logical_to_physical[(uint32_t)c->dep_b]:out->logical_to_physical[(uint32_t)c->dep_b]-out->logical_to_physical[i]);
    }
    return vine_placement_validate(&ng,out);
}

int vine_placement_validate(const vine_graph*g,const vine_placement*p){
    vine_graph ng;
    uint8_t seen[VINE_PHYSICAL_SLOTS]={0};
    uint32_t i;
    if(!g||!p||vine_graph_normalize(g,&ng)!=VINE_OK||p->cell_count!=ng.cell_count)return VINE_ERR_BAD;
    for(i=0;i<p->cell_count;i++){
        uint32_t s=p->logical_to_physical[i];
        if(s>=VINE_PHYSICAL_SLOTS||seen[s])return VINE_ERR_BAD;
        seen[s]=1;
    }
    return VINE_OK;
}

int vine_placements_differ(const vine_placement*a,const vine_placement*b){uint32_t i;if(!a||!b||a->cell_count!=b->cell_count)return 0;for(i=0;i<a->cell_count;i++)if(a->logical_to_physical[i]!=b->logical_to_physical[i])return 1;return 0;}
