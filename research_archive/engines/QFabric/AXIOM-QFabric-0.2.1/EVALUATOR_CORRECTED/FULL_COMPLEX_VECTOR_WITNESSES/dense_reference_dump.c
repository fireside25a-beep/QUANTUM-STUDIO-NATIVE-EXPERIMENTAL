/* BENCHMARK-ONLY C REFERENCE, NEVER PART OF THE AXIOM IMPLEMENTATION.
 * Reads the actual ANF64-emitted AXQP03 packet. Exact opcode and operand order.
 * This deliberately allocates a 2^n dense double-complex vector.
 */
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <math.h>
#include <inttypes.h>

typedef struct {double r,i;} z;
static uint64_t u64(const unsigned char *p) {uint64_t x=0;for(int j=0;j<8;j++)x|=(uint64_t)p[j]<<(8*j);return x;}
static uint64_t fnv(const unsigned char *p,size_t n){uint64_t h=14695981039346656037ULL;for(size_t i=0;i<n;i++)h=(h^p[i])*1099511628211ULL;return h;}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1.e-9;}
int main(int argc,char **argv){
 if(argc!=2){fprintf(stderr,"Usage: dense_reference packet.axqp\n");return 64;}
 FILE *f=fopen(argv[1],"rb");if(!f)return 66;
 if(fseek(f,0,SEEK_END)||ftell(f)<72)return 65;
 size_t len=(size_t)ftell(f);rewind(f);
 unsigned char *buf=malloc(len);if(!buf||fread(buf,1,len,f)!=len)return 65;fclose(f);
 uint64_t n=u64(buf+16),g=u64(buf+24),size=u64(buf+32);
 if(g>100000 || len!=64+32*g+8)return 65;
 uint64_t target=u64(buf+64+g*32);
 if(u64(buf)!=56282598955073ULL||u64(buf+8)!=3||n<1||n>24||g>100000||size!=len||len!=64+32*g+8||u64(buf+40)!=1||u64(buf+56)!=0||target>=(1ULL<<n)||fnv(buf+64,len-64)!=u64(buf+48)){fprintf(stderr,"Invalid packet / bounded n<=24\n");return 65;}
 size_t dim=(size_t)1ULL<<n,bytes=dim*sizeof(z);z*psi=calloc(dim,sizeof(z));if(!psi)return 70;
 psi[0].r=1.;const double inv=0.707106781186547524400844362104849039;
 double t0=now();
 for(uint64_t k=0;k<g;k++){
  const unsigned char *p=buf+64+k*32;uint64_t op=u64(p),a=u64(p+8),b=u64(p+16),c=u64(p+24);
  if(a>=n || ((op==10)&&(b>=n||a==b)) || (op==12&&(b>=n||c>=n||a==b||b==c||a==c))){fprintf(stderr,"bad gate index\n");return 65;}
  const size_t ma=(size_t)1ULL<<a,mb=(b<n)?(size_t)1ULL<<b:0,mc=(c<n)?(size_t)1ULL<<c:0;
  if(op==1){ // H
   for(size_t base=0;base<dim;base+=2*ma)for(size_t j=0;j<ma;j++){
     z x=psi[base+j],y=psi[base+j+ma];
     psi[base+j]=(z){(x.r+y.r)*inv,(x.i+y.i)*inv};
     psi[base+j+ma]=(z){(x.r-y.r)*inv,(x.i-y.i)*inv};
   }
  }else if(op==5){ // X
   for(size_t base=0;base<dim;base+=2*ma)for(size_t j=0;j<ma;j++){
     z t=psi[base+j];psi[base+j]=psi[base+j+ma];psi[base+j+ma]=t;
   }
  }else if(op==8||op==9){ // T, Tdg
   const double s=op==8?inv:-inv;
   for(size_t i=0;i<dim;i++)if(i&ma){z v=psi[i];psi[i]=(z){(v.r-v.i*(s>0?1:-1))*inv,(v.i+v.r*(s>0?1:-1))*inv};}
  }else if(op==10){ // CZ
   for(size_t i=0;i<dim;i++)if((i&ma)&&(i&mb)){psi[i].r=-psi[i].r;psi[i].i=-psi[i].i;}
  }else if(op==12){ // CCZ
   for(size_t i=0;i<dim;i++)if((i&ma)&&(i&mb)&&(i&mc)){psi[i].r=-psi[i].r;psi[i].i=-psi[i].i;}
  }else{fprintf(stderr,"unrecognized opcode=%" PRIu64 "\n",op);return 65;}
 }
 double sec=now()-t0, norm=0.0;for(size_t i=0;i<dim;i++)norm+=psi[i].r*psi[i].r+psi[i].i*psi[i].i;
 double tr=psi[target].r,ti=psi[target].i;
 const char* raw=getenv("AXIOM_EVAL_DUMP");
 if(raw){FILE*d=fopen(raw,"wb"); if(!d||fwrite(psi,sizeof(z),dim,d)!=dim){if(d)fclose(d);return 74;}if(fclose(d)!=0)return 74;}

 printf("{\"n\":%" PRIu64 ",\"gates\":%" PRIu64 ",\"target\":%" PRIu64 ",\"compute_ms\":%.9f,\"state_bytes\":%zu,\"amp_re\":%.15g,\"amp_im\":%.15g,\"prob\":%.15g,\"norm\":%.15g}\n",n,g,target,sec*1000,bytes,tr,ti,tr*tr+ti*ti,norm);
 free(psi);free(buf);return 0;
}
