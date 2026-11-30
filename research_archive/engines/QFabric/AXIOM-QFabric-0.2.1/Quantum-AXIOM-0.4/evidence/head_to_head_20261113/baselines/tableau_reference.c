/* BENCHMARK-ONLY C11 REFERENCE: executes AXIOM's ORIGINAL AXQS02 instructions.
 * C is not used by AXIOM. Separate process implements same symplectic tableau.
 * Modes: tableau <file.axqs> <out.axqo> | render <file.axqo> <out.ppm>
 */
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <inttypes.h>
#define N 2048
#define W 32
#define ROWS (2*N+1)
typedef struct {uint64_t x[W], z[W], r;} Row;
_Static_assert(sizeof(Row)==520,"row stride mismatch");
static uint64_t le(const unsigned char *p){uint64_t v=0;for(int i=0;i<8;i++)v|=((uint64_t)p[i])<<(8*i);return v;}
static void put(unsigned char *p,uint64_t v){for(int i=0;i<8;i++)p[i]=(unsigned char)(v>>(8*i));}
static uint64_t fnv(const unsigned char *b,size_t n){uint64_t h=14695981039346656037ULL;for(size_t i=0;i<n;i++)h=(h^b[i])*1099511628211ULL;return h;}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
static unsigned char *load(const char *f,size_t *n){FILE *in=fopen(f,"rb");if(!in)return NULL;if(fseek(in,0,SEEK_END)){fclose(in);return NULL;}long sz=ftell(in);if(sz<0){fclose(in);return NULL;}rewind(in);unsigned char *p=malloc((size_t)sz);if(!p||fread(p,1,(size_t)sz,in)!=(size_t)sz){fclose(in);free(p);return NULL;}fclose(in);*n=(size_t)sz;return p;}
static int save(const char *f,const void *p,size_t n){FILE*out=fopen(f,"wb");if(!out)return 0;size_t w=fwrite(p,1,n,out);int e=fclose(out);return w==n&&e==0;}
static void mul(Row *d,const Row *s,int dest){
 int delta=0;for(int w=0;w<W;w++){
  uint64_t dx=d->x[w],dz=d->z[w],sx=s->x[w],sz=s->z[w];
  delta+=__builtin_popcountll(dx&dz)+__builtin_popcountll(sx&sz)-__builtin_popcountll((dx^sx)&(dz^sz))+2*__builtin_popcountll(dz&sx);
  d->x[w]=dx^sx;d->z[w]=dz^sz;
 }
 if((delta&1)&&dest>=N){fprintf(stderr,"unexpected anti-Hermitian stabilizer\n");exit(70);}
 d->r^=(s->r^((unsigned)(delta>>1)&1U));
}
static void gate(Row *t,uint64_t op,unsigned a,unsigned b){unsigned wa=a>>6,wb=b>>6;uint64_t ma=1ULL<<(a&63),mb=1ULL<<(b&63);
 for(int r=0;r<2*N;r++){
  Row *p=&t[r];unsigned xa=(p->x[wa]&ma)!=0,za=(p->z[wa]&ma)!=0;
  unsigned xb=(p->x[wb]&mb)!=0,zb=(p->z[wb]&mb)!=0;
  if(op==1){p->r^=xa&za;if(xa!=za){p->x[wa]^=ma;p->z[wa]^=ma;}}
  else if(op==2){p->r^=xa&za;if(xa)p->z[wa]^=ma;}
  else if(op==3){p->r^=xa&(!za);if(xa)p->z[wa]^=ma;}
  else if(op==4){p->r^=xa&zb&(xb^za^1);if(xa)p->x[wb]^=mb;if(zb)p->z[wa]^=ma;}
  else if(op==5){p->r^=za;}
  else if(op==6){p->r^=xa^za;}
  else if(op==7){p->r^=xa;}
  else {fprintf(stderr,"unknown gate\n");exit(65);}
 }
}
static void measure(Row*t,unsigned a,unsigned coin,uint64_t *result,uint64_t *denom){unsigned wa=a>>6;uint64_t mask=1ULL<<(a&63);int pivot=-1;
 for(int r=N;r<2*N;r++)if(t[r].x[wa]&mask){pivot=r;break;}
 if(pivot>=0){for(int r=0;r<2*N;r++)if(r!=pivot&&(t[r].x[wa]&mask))mul(&t[r],&t[pivot],r);
  t[pivot-N]=t[pivot];memset(&t[pivot],0,sizeof(Row));t[pivot].z[wa]=mask;t[pivot].r=coin;
  *result=coin;*denom=2;
 }else{
  memset(&t[2*N],0,sizeof(Row));
  for(int r=0;r<N;r++)if(t[r].x[wa]&mask)mul(&t[2*N],&t[r+N],2*N); // auxiliary row
  *result=t[2*N].r;*denom=1;
 }
}
static int exec_tableau(const char *inpath,const char *outpath){size_t size;unsigned char*p=load(inpath,&size);if(!p||size<64)return 65;
 uint64_t count=le(p+24),n=le(p+16);if(le(p)!=55183137658945ULL||le(p+8)!=2||n!=N||count>60000||size!=64+count*32||le(p+32)!=size||le(p+40)!=1||le(p+56)!=0||fnv(p+64,size-64)!=le(p+48))return 65;
 Row*t=calloc(ROWS,sizeof(Row));if(!t)return 70;
 for(int i=0;i<N;i++){t[i].x[i>>6]|=1ULL<<(i&63);t[i+N].z[i>>6]|=1ULL<<(i&63);}
 unsigned char*events=calloc((size_t)count,32);if(!events)return 70;
 double start=now();uint64_t event_count=0;
 for(uint64_t i=0;i<count;i++){
  const unsigned char *g=p+64+32*i;uint64_t op=le(g),a=le(g+8),b=le(g+16),c=le(g+24);
  if(op<1||op>8||a>=N||((op==4)&&(b>=N||a==b||c!=0))||((op!=4&&op!=8)&&(b!=0||c!=0))||(op==8&&(b!=0||c>1)))return 65;
  if(op==8){uint64_t outcome,denom;measure(t,(unsigned)a,(unsigned)c,&outcome,&denom);
    unsigned char*e=events+event_count*32;put(e,i);put(e+8,a);put(e+16,outcome);put(e+24,denom);event_count++;
  }else gate(t,op,(unsigned)a,(unsigned)b);
 }
 double dt=(now()-start)*1000;
 uint64_t digest=fnv((unsigned char*)t,2*N*sizeof(Row));
 unsigned char*out=calloc(1,(size_t)64+event_count*32);if(!out)return 70;
 put(out,55183070550081ULL);put(out+8,2);put(out+16,N);put(out+24,count);put(out+32,event_count);put(out+40,digest);put(out+48,1);put(out+56,2*N*sizeof(Row));memcpy(out+64,events,(size_t)event_count*32);
 int ok=save(outpath,out,(size_t)64+event_count*32);
 fprintf(stderr,"{\"mode\":\"tableau\",\"n\":2048,\"gates\":%" PRIu64 ",\"events\":%" PRIu64 ",\"compute_ms\":%.6f,\"digest\":\"%016" PRIx64 "\"}\n",count,event_count,dt,digest);
 free(out);free(events);free(t);free(p);return ok?0:74;
}
static int render(const char*inpath,const char*outpath){size_t size;unsigned char*events=load(inpath,&size);if(!events||size<64)return 65;
 uint64_t count=le(events+32),opcount=le(events+24);
 if(le(events)!=55183070550081ULL||le(events+8)!=2||le(events+16)!=N||count!=512&&count!=2048||size!=64+32*count||le(events+48)!=1||le(events+56)!=2*N*sizeof(Row)||opcount!=24384+count)return 65;
 unsigned char states[N]={0};for(uint64_t i=0;i<count;i++){
  const unsigned char*e=events+64+32*i;uint64_t step=le(e),q=le(e+8),out=le(e+16),den=le(e+24);
  if(step!=24384+i||q!=(count==512?4*i:i)||out>1||(den!=1&&den!=2)||states[q])return 65;
  states[q]=out?3:den==2?2:1;
 }
 const size_t framesz=1920*1080*3;unsigned char*frame=calloc(framesz,1);if(!frame)return 70;
 double start=now();for(int q=0;q<N;q++){
  int row=q>>6,col=q&63,rr=13,gg=59,bb=76;
  if(states[q]==2){rr=0;gg=229;bb=255;}else if(states[q]==3){rr=255;gg=59;bb=48;}
  if(row<7&&col<8&&(row==0||row==6||col==0||col==7)){rr=255;gg=214;bb=10;}
  for(int dy=0;dy<16;dy++)for(int dx=0;dx<16;dx++){
   size_t pos=((size_t)(row*24+64+dy)*1920+(col*24+64+dx))*3;
   frame[pos]=(unsigned char)rr;frame[pos+1]=(unsigned char)gg;frame[pos+2]=(unsigned char)bb;
  }
 }
 double dt=(now()-start)*1000;
 FILE*f=fopen(outpath,"wb");if(!f)return 74;
 int ok=fwrite("P6\n1920 1080\n255\n",1,17,f)==17&&fwrite(frame,1,framesz,f)==framesz&&fclose(f)==0;
 fprintf(stderr,"{\"mode\":\"render\",\"compute_ms\":%.6f,\"bytes\":%zu}\n",dt,framesz+17);
 free(frame);free(events);return ok?0:74;
}
int main(int argc,char**argv){if(argc!=4)return 64;if(!strcmp(argv[1],"tableau"))return exec_tableau(argv[2],argv[3]);if(!strcmp(argv[1],"render"))return render(argv[2],argv[3]);return 64;}
