#include "spatial_paging.h"
#include <string.h>
void vine_spatial_init(vine_spatial_pager*p){uint32_t i;if(!p)return;memset(p,0,sizeof(*p));for(i=0;i<VINE_ZONES;i++){p->zones[i].active_blueprint=UINT16_MAX;p->zones[i].staged_blueprint=UINT16_MAX;p->zones[i].state_region=UINT16_MAX;p->zones[i].epoch=1;}}
int vine_zone_activate(vine_spatial_pager*p,vine_memory*m,const vine_blueprint_registry*r,uint16_t zone,uint16_t blueprint,uint32_t caps){const vine_blueprint*b;uint16_t region=UINT16_MAX;if(!p||!m||!r||zone>=VINE_ZONES)return VINE_ERR_BAD;
 if(p->zones[zone].state!=VINE_ZONE_EMPTY)return VINE_ERR_STATE;
 b=vine_blueprint_get(r,blueprint);if(!b)return VINE_ERR_BAD;if((caps&b->capability_mask)!=b->capability_mask)return VINE_ERR_CAPABILITY;if(b->state_bytes){int rc=vine_memory_allocate(m,b->state_bytes,b->capability_mask?b->capability_mask:VINE_CAP_CONFIG,&region);if(rc!=VINE_OK)return rc;}p->zones[zone].state=VINE_ZONE_ACTIVE;p->zones[zone].active_blueprint=blueprint;p->zones[zone].staged_blueprint=UINT16_MAX;p->zones[zone].state_region=region;p->zones[zone].capability_mask=caps;return VINE_OK;}
int vine_zone_begin_wave(vine_spatial_pager*p,uint16_t zone){if(!p||zone>=VINE_ZONES||p->zones[zone].state!=VINE_ZONE_ACTIVE)return VINE_ERR_STATE;p->zones[zone].inflight++;return VINE_OK;}
int vine_zone_end_wave(vine_spatial_pager*p,uint16_t zone){if(!p||zone>=VINE_ZONES||p->zones[zone].state!=VINE_ZONE_ACTIVE||p->zones[zone].inflight==0)return VINE_ERR_STATE;p->zones[zone].inflight--;return VINE_OK;}
int vine_zone_prepare_swap(vine_spatial_pager*p,const vine_blueprint_registry*r,const vine_swap_token*t){vine_zone*z;const vine_blueprint*from,*to;if(!p||!r||!t||t->zone>=VINE_ZONES)return VINE_ERR_BAD;z=&p->zones[t->zone];if(z->state!=VINE_ZONE_ACTIVE||z->inflight!=0)return VINE_ERR_STATE;if(z->active_blueprint!=t->from_blueprint||z->epoch!=t->source_epoch||t->target_epoch!=t->source_epoch+1u)return VINE_ERR_STALE;from=vine_blueprint_get(r,t->from_blueprint);to=vine_blueprint_get(r,t->to_blueprint);if(!from||!to)return VINE_ERR_BAD;if(from->compatibility_class!=to->compatibility_class)return VINE_ERR_STATE;if((t->capability_mask&to->capability_mask)!=to->capability_mask)return VINE_ERR_CAPABILITY;z->staged_blueprint=t->to_blueprint;z->state=VINE_ZONE_STAGED;return VINE_OK;}
int vine_zone_commit_swap(vine_spatial_pager*p,vine_memory*m,const vine_blueprint_registry*r,const vine_swap_token*t){vine_zone*z;const vine_blueprint*from,*to;uint16_t new_region=UINT16_MAX,old_region;if(!p||!m||!r||!t||t->zone>=VINE_ZONES)return VINE_ERR_BAD;z=&p->zones[t->zone];if(z->state!=VINE_ZONE_STAGED||z->staged_blueprint!=t->to_blueprint)return VINE_ERR_STATE;from=vine_blueprint_get(r,z->active_blueprint);to=vine_blueprint_get(r,z->staged_blueprint);if(!from||!to)return VINE_ERR_BAD;old_region=z->state_region;if(to->state_bytes){
  int rc=vine_memory_allocate(m,to->state_bytes,to->capability_mask?to->capability_mask:VINE_CAP_CONFIG,&new_region);
  if(rc!=VINE_OK)return rc;
  if(old_region!=UINT16_MAX&&from->state_bytes==to->state_bytes){
   uint16_t i;
   for(i=0;i<to->state_bytes;i++){
    uint8_t v=0;
    vine_mem_handle oh=vine_memory_handle(m,old_region,i),nh=vine_memory_handle(m,new_region,i);
    if(vine_memory_read(m,oh,from->capability_mask?from->capability_mask:VINE_CAP_CONFIG,&v)!=VINE_OK||
       vine_memory_write(m,nh,to->capability_mask?to->capability_mask:VINE_CAP_CONFIG,v)!=VINE_OK){
      (void)vine_memory_release(m,new_region,to->capability_mask?to->capability_mask:VINE_CAP_CONFIG);
      return VINE_ERR_STATE;
    }
   }
  }
 }
 if(old_region!=UINT16_MAX){
  int rc=vine_memory_release(m,old_region,from->capability_mask?from->capability_mask:VINE_CAP_CONFIG);
  if(rc!=VINE_OK){
   if(new_region!=UINT16_MAX)(void)vine_memory_release(m,new_region,to->capability_mask?to->capability_mask:VINE_CAP_CONFIG);
   return rc;
  }
 }
 z->active_blueprint=z->staged_blueprint;z->staged_blueprint=UINT16_MAX;z->state_region=new_region;z->epoch=t->target_epoch;z->state=VINE_ZONE_ACTIVE;return VINE_OK;}
int vine_zone_abort_swap(vine_spatial_pager*p,uint16_t zone){vine_zone*z;if(!p||zone>=VINE_ZONES)return VINE_ERR_BAD;z=&p->zones[zone];if(z->state!=VINE_ZONE_STAGED)return VINE_ERR_STATE;z->staged_blueprint=UINT16_MAX;z->state=VINE_ZONE_ACTIVE;return VINE_OK;}
