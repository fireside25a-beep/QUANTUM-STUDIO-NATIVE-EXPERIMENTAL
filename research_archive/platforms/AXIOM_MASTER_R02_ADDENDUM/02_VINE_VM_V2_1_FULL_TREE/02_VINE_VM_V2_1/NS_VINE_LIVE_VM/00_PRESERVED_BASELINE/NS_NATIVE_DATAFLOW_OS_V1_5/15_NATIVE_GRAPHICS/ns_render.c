#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

static int edge(int ax,int ay,int bx,int by,int px,int py){return (px-ax)*(by-ay)-(py-ay)*(bx-ax);}
int main(int argc,char**argv){const int w=64,h=64;const char*out=argc>1?argv[1]:"frame.ppm";FILE*f=fopen(out,"wb");if(!f)return 2;fprintf(f,"P6\n%d %d\n255\n",w,h);for(int y=0;y<h;y++)for(int x=0;x<w;x++){int a=edge(8,8,56,16,x,y),b=edge(56,16,28,56,x,y),c=edge(28,56,8,8,x,y);uint8_t p[3];if(a>=0&&b>=0&&c>=0){p[0]=(uint8_t)(x*4);p[1]=(uint8_t)(y*4);p[2]=220;}else{p[0]=7;p[1]=17;p[2]=31;}fwrite(p,1,3,f);}fclose(f);return 0;}
