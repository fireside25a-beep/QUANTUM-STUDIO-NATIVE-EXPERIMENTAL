#include "nsdf.h"
#include <stdlib.h>
#include <string.h>

void nsdf_graph_init(nsdf_graph *g){ memset(g,0,sizeof(*g)); }
int nsdf_add(nsdf_graph *g, enum nsdf_op op, int32_t a, int32_t b, int32_t value, int32_t *out){
 if(!g||!out||g->count>=128)return NSDF_LIMIT;
 if((op!=NSDF_CONST)&&((a<0||b<0)||(size_t)a>=g->count||(size_t)b>=g->count))return NSDF_BAD;
 g->cell[g->count]=(nsdf_cell){op,a,b,value}; *out=(int32_t)g->count++; return NSDF_OK;
}
int nsdf_eval(const nsdf_graph *g,int32_t *out,size_t n){
 size_t i; if(!g||!out||n<g->count)return NSDF_BAD;
 for(i=0;i<g->count;i++){ const nsdf_cell*c=&g->cell[i];
  if(c->op==NSDF_CONST)out[i]=c->value;
  else if(c->a<0||c->b<0||(size_t)c->a>=i||(size_t)c->b>=i)return NSDF_CYCLE;
  else if(c->op==NSDF_ADD)out[i]=out[c->a]+out[c->b];
  else if(c->op==NSDF_MUL)out[i]=out[c->a]*out[c->b];
  else return NSDF_BAD;
 } return NSDF_OK;
}
int nsdf_region_create(nsdf_region*r,size_t n){ if(!r||!n)return NSDF_BAD; r->data=calloc(n,1); if(!r->data)return NSDF_LIMIT; r->size=n;r->generation=1;return NSDF_OK; }
void nsdf_region_destroy(nsdf_region*r){ if(!r)return; if(r->data){memset(r->data,0,r->size);free(r->data);} r->data=NULL;r->size=0;r->generation++; }
nsdf_handle nsdf_region_handle(const nsdf_region*r,size_t i){ return (nsdf_handle){(uint32_t)i,r?r->generation:0}; }
int nsdf_region_read(const nsdf_region*r,nsdf_handle h,uint8_t*out){ if(!r||!out||!r->data||h.generation!=r->generation)return NSDF_STALE; if(h.index>=r->size)return NSDF_BOUNDS;*out=r->data[h.index];return NSDF_OK; }
int nsdf_region_write(nsdf_region*r,nsdf_handle h,uint8_t v){ if(!r||!r->data||h.generation!=r->generation)return NSDF_STALE; if(h.index>=r->size)return NSDF_BOUNDS;r->data[h.index]=v;return NSDF_OK; }
