#include "../01_FRAMEWORK_CORE/src/nsdf.h"
#include <stdio.h>
#include <string.h>

/* Deterministic native-crystal runner. Input is a verified text crystal:
   const VALUE | add INDEX INDEX | mul INDEX INDEX. */
int main(void){ nsdf_graph g; int32_t out[128],a,b,id; char op[8]; nsdf_graph_init(&g);
 while(scanf("%7s",op)==1){ if(!strcmp(op,"const")){int v;if(scanf("%d",&v)!=1||nsdf_add(&g,NSDF_CONST,0,0,v,&id))return 2;}
  else if(!strcmp(op,"add")||!strcmp(op,"mul")){if(scanf("%d%d",&a,&b)!=2)return 2;if(nsdf_add(&g,!strcmp(op,"add")?NSDF_ADD:NSDF_MUL,a,b,0,&id))return 2;}
  else return 2; }
 if(nsdf_eval(&g,out,128)!=NSDF_OK)return 3;
 for(size_t i=0;i<g.count;i++)printf("%zu=%d\n",i,out[i]);
 return 0;
}
