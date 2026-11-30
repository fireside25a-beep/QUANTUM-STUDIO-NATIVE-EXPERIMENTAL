/* BENCHMARK-ONLY float64 C state reference. Reads the identical AXQM05 packet.
 * Does NOT participate in AXIOM's native engine. Measurement is replay-coin
 * conditioned; branch state deliberately stays UNnormalized, as AXQM05 does.
 */
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>
#include <inttypes.h>
typedef struct{double r,i;}z;
static uint64_t read64(const unsigned char*p){uint64_t v=0;for(int j=0;j<8;j++)v|=(uint64_t)p[j]<<(j*8);return v;}
static uint64_t fnv(const unsigned char*b,size_t n){uint64_t h=14695981039346656037ULL;for(size_t j=0;j<n;j++)h=(h^b[j])*1099511628211ULL;return h;}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
int main(int argc,char **argv){if(argc!=2)return 64;FILE*f=fopen(argv[1],"rb");if(!f)return 66;
 if(fseek(f,0,SEEK_END))return 65;
 long sl=ftell(f);if(sl<64||sl>100000)return 65;rewind(f);
 size_t len=(size_t)sl;unsigned char*p=malloc(len);if(!p||fread(p,1,len,f)!=len)return 65;fclose(f);
 uint64_t n=read64(p+16),bits=read64(p+24),count=read64(p+32);
 if(read64(p)!=58481571878977ULL||read64(p+8)!=1||n>8||bits>8||count>1000||len!=64+count*32||read64(p+40)!=len||read64(p+48)!=1||fnv(p+64,len-64)!=read64(p+56))return 65;
 size_t dim=1ULL<<n;z*state=calloc(dim,sizeof(z));if(!state)return 70;state[0].r=1.0;
 unsigned cbits[8]={0};double branch_p=1.0,first_p=-1.0;int events=0;
 const double inv=0.707106781186547524400844362104849039;
 double start=now();
 for(uint64_t step=0;step<count;step++){
  unsigned char*g=p+64+32*step;uint64_t op=read64(g),q=read64(g+8),b=read64(g+16),c=read64(g+24);
  if(q>=n)return 65;
  size_t m=1ULL<<q;
  if(op==1){for(size_t base=0;base<dim;base+=2*m)for(size_t j=0;j<m;j++){
    z x=state[base+j],y=state[base+j+m];state[base+j]=(z){(x.r+y.r)*inv,(x.i+y.i)*inv};state[base+j+m]=(z){(x.r-y.r)*inv,(x.i-y.i)*inv};
   }}
  else if(op==8||op==9){double sign=op==8?1:-1;for(size_t i=0;i<dim;i++)if(i&m){z x=state[i];state[i]=(z){(x.r-sign*x.i)*inv,(sign*x.r+x.i)*inv};}}
  else if(op==12){if(b>=n||c>=n||q==b||b==c||q==c)return 65;
   for(size_t i=0;i<dim;i++)if((i&m)&&(i&(1ULL<<b))&&(i&(1ULL<<c))){state[i].r=-state[i].r;state[i].i=-state[i].i;}}
  else if(op==14){if(b>=bits||c>1)return 65;double chosen=0,total=0;
   for(size_t i=0;i<dim;i++){double v=state[i].r*state[i].r+state[i].i*state[i].i;total+=v;if(((i&m)!=0)==c)chosen+=v;}
   if(chosen<1e-16||total<=0)return 65;
   branch_p=chosen/total;if(first_p<0)first_p=branch_p;cbits[b]=(unsigned)c;events++;
   for(size_t i=0;i<dim;i++)if(((i&m)!=0)!=c){state[i].r=0;state[i].i=0;}
  }
  else if(op==16){if(b>=bits||c!=0)return 65;if(cbits[b]){
   for(size_t base=0;base<dim;base+=2*m)for(size_t j=0;j<m;j++){z t=state[base+j];state[base+j]=state[base+j+m];state[base+j+m]=t;}
  }}
  else return 65;
 }
 double ms=(now()-start)*1000,post_norm=0;
 for(size_t i=0;i<dim;i++)post_norm+=state[i].r*state[i].r+state[i].i*state[i].i;
 printf("{\"backend\":\"c_float64\",\"n\":%" PRIu64 ",\"gates\":%" PRIu64 ",\"events\":%d,\"compute_ms\":%.9f,\"selected_branch_probability\":%.15g,\"first_branch_probability\":%.15g,\"post_branch_norm\":%.15g}\n",n,count,events,ms,branch_p,first_p,post_norm);
 free(state);free(p);return 0;
}
