#include "../src/nsdf.h"
#include <assert.h>
#include <stdio.h>
int main(void){
 nsdf_graph g; int a,b,c; int32_t v[8]; nsdf_region r; uint8_t x;
 nsdf_graph_init(&g); assert(!nsdf_add(&g,NSDF_CONST,0,0,2,&a)); assert(!nsdf_add(&g,NSDF_CONST,0,0,3,&b)); assert(!nsdf_add(&g,NSDF_ADD,a,b,0,&c)); assert(!nsdf_add(&g,NSDF_MUL,c,b,0,&a)); assert(!nsdf_eval(&g,v,8)&&v[a]==15);
 assert(!nsdf_region_create(&r,4)); nsdf_handle h=nsdf_region_handle(&r,2); assert(!nsdf_region_write(&r,h,9)); assert(!nsdf_region_read(&r,h,&x)&&x==9); nsdf_region_destroy(&r); assert(nsdf_region_read(&r,h,&x)==NSDF_STALE);
 nsdf_graph_init(&g); g.count=2; g.cell[0]=(nsdf_cell){NSDF_ADD,1,1,0}; g.cell[1]=(nsdf_cell){NSDF_CONST,0,0,1}; assert(nsdf_eval(&g,v,8)==NSDF_CYCLE);
 puts("NSDF core tests passed"); return 0;
}
