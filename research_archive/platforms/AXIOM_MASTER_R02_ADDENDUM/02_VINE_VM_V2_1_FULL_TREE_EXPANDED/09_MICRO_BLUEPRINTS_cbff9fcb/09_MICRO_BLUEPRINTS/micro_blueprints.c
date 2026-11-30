#include "micro_blueprints.h"
#include "../02_CANONICAL_FORMAT/canonical.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <string.h>
int vine_blueprint_hash(const vine_graph*g,uint8_t out[32]){char buf[VINE_CANONICAL_MAX];size_t n;if(!g||!out)return VINE_ERR_BAD;if(vine_graph_canonical(g,buf,sizeof(buf),&n)!=VINE_OK)return VINE_ERR_BAD;return vine_sha256(buf,n,out)==0?VINE_OK:VINE_ERR_BAD;}
void vine_blueprints_init(vine_blueprint_registry*r){if(r)memset(r,0,sizeof(*r));}
int vine_blueprint_register(vine_blueprint_registry*r,const vine_graph*g,uint32_t version,uint32_t cls,uint32_t cap,uint16_t state_bytes,uint16_t max_cells,uint16_t*out_index){vine_graph ng;uint32_t i;uint8_t h[32];if(!r||!g||!out_index||version==0||cls==0||max_cells==0||g->cell_count>max_cells)return VINE_ERR_BAD;if(state_bytes>256u)return VINE_ERR_LIMIT;if(vine_graph_normalize(g,&ng)!=VINE_OK||vine_blueprint_hash(&ng,h)!=VINE_OK)return VINE_ERR_BAD;for(i=0;i<VINE_BLUEPRINTS;i++)if(r->items[i].used&&memcmp(r->items[i].hash,h,32)==0){*out_index=(uint16_t)i;return VINE_OK;}for(i=0;i<VINE_BLUEPRINTS;i++)if(!r->items[i].used){vine_blueprint*b=&r->items[i];memset(b,0,sizeof(*b));b->used=1;memcpy(b->hash,h,32);b->version=version;b->compatibility_class=cls;b->capability_mask=cap;b->state_bytes=state_bytes;b->max_cells=max_cells;b->graph=ng;r->count++;*out_index=(uint16_t)i;return VINE_OK;}return VINE_ERR_LIMIT;}
const vine_blueprint*vine_blueprint_get(const vine_blueprint_registry*r,uint16_t index){if(!r||index>=VINE_BLUEPRINTS||!r->items[index].used)return 0;return &r->items[index];}
