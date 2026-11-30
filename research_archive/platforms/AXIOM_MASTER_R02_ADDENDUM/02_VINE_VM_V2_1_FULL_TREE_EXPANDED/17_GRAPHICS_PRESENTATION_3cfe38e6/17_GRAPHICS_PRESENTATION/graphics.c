#include "graphics.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

static int edge(int ax,int ay,int bx,int by,int px,int py){return (px-ax)*(by-ay)-(py-ay)*(bx-ax);}
void vine_scene_init(vine_scene*s,uint8_t r,uint8_t g,uint8_t b){if(!s)return;memset(s,0,sizeof(*s));s->background[0]=r;s->background[1]=g;s->background[2]=b;}
int vine_scene_add_triangle(vine_scene*s,const vine_triangle*t){if(!s||!t)return VINE_ERR_BAD;if(s->count>=VINE_MAX_TRIANGLES)return VINE_ERR_LIMIT;s->tri[s->count++]=*t;return VINE_OK;}
int vine_forward_render(const vine_scene*s,uint64_t frame_id,vine_frame*out){int x,y;uint32_t i;if(!s||!out)return VINE_ERR_BAD;out->frame_id=frame_id;for(y=0;y<VINE_FRAME_H;y++)for(x=0;x<VINE_FRAME_W;x++){size_t p=((size_t)y*VINE_FRAME_W+(size_t)x)*3u;out->rgb[p]=s->background[0];out->rgb[p+1]=s->background[1];out->rgb[p+2]=s->background[2];for(i=0;i<s->count;i++){const vine_triangle*t=&s->tri[i];int a=edge(t->x0,t->y0,t->x1,t->y1,x,y),b=edge(t->x1,t->y1,t->x2,t->y2,x,y),c=edge(t->x2,t->y2,t->x0,t->y0,x,y);if((a>=0&&b>=0&&c>=0)||(a<=0&&b<=0&&c<=0)){out->rgb[p]=t->r;out->rgb[p+1]=t->g;out->rgb[p+2]=t->b;}}}return VINE_OK;}
int vine_frame_write_ppm(const vine_frame*f,const char*path){FILE*fp;if(!f||!path)return VINE_ERR_BAD;fp=fopen(path,"wb");if(!fp)return VINE_ERR_IO;if(fprintf(fp,"P6\n%d %d\n255\n",VINE_FRAME_W,VINE_FRAME_H)<0||fwrite(f->rgb,1,sizeof(f->rgb),fp)!=sizeof(f->rgb)){fclose(fp);return VINE_ERR_IO;}return fclose(fp)==0?VINE_OK:VINE_ERR_IO;}
int vine_frame_hash(const vine_frame*f,uint8_t d[32]){if(!f||!d)return VINE_ERR_BAD;return vine_sha256(f->rgb,sizeof(f->rgb),d)==0?VINE_OK:VINE_ERR_BAD;}
int vine_host_graphics_probe(int*sdl2,int*vulkan){void*a,*b;if(!sdl2||!vulkan)return VINE_ERR_BAD;a=dlopen("libSDL2-2.0.so.0",RTLD_LAZY|RTLD_LOCAL);b=dlopen("libvulkan.so.1",RTLD_LAZY|RTLD_LOCAL);*sdl2=a!=0;*vulkan=b!=0;if(a)dlclose(a);if(b)dlclose(b);return VINE_OK;}
