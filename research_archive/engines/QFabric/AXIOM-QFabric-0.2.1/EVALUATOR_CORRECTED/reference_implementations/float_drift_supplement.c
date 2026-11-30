/* SUPPLEMENTAL BENCHMARK ONLY, NOT AXIOM OR AN AXIOM SPEED COMPARISON.
 * U=H*T*H, U^10000 = H*T^10000*H = I exactly (T^8=I).
 * C double reference exercises sequential rounded operations, checking drift.
 */
#define _POSIX_C_SOURCE 200809L
#include <math.h>
#include <stdio.h>
#include <time.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
int main(void){
 const double inv=0.7071067811865475244008443621;
 double a=1.0,b=0.0,c=0.0,d=0.0,t0=now();
 for(int j=0;j<10000;j++){
  double u=(a+c)*inv,v=(b+d)*inv,x=(a-c)*inv,y=(b-d)*inv;
  double tx=(x-y)*inv,ty=(x+y)*inv;
  a=(u+tx)*inv;b=(v+ty)*inv;c=(u-tx)*inv;d=(v-ty)*inv;
 }
 double sec=now()-t0,norm=(a*a+b*b+c*c+d*d),err=hypot(a-1,b)+hypot(c,d);
 printf("{\"iterations\":10000,\"identity_exact\":true,\"compute_ms\":%.9f,\"norm_error\":%.17g,\"final_state_distance_L1\":%.17g,\"final_re\":%.17g,\"final_im\":%.17g}\n",sec*1000,fabs(norm-1),err,a,b);
 return 0;
}
