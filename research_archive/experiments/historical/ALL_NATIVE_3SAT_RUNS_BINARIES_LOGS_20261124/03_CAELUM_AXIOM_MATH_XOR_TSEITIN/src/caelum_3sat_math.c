// Research adapter. Uses ACTUAL CAELUM 0.4.1 native cp_law_predict/discover.
// No modification of original engine. No SAT solver or P=NP claim.
#define _POSIX_C_SOURCE 200809L
#include "caelum_science.h"
#include <stdint.h>
#include <inttypes.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>

static double ms(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (double)t.tv_sec*1000+(double)t.tv_nsec/1000000;}
static cp_law cubic(void){cp_law L={0};L.inputs=3;L.degree=3;L.term_count=2;L.selection_steps=2;L.attempted_candidates=1;L.powers[1][0]=1;L.powers[1][1]=1;L.powers[1][2]=1;L.coefficients[0]=0;L.coefficients[1]=1;return L;}
static int clause_check(void){
 cp_law L=cubic(); int checks=0;double maxerror=0;
 for(int u=0;u<2;u++)for(int v=0;v<2;v++)for(int w=0;w<2;w++){
  double x[3]={u,v,w},out=-100;
  if(cp_law_predict(&L,x,&out)!=CP_OK)return 2;
  int E0=2*u*v;
  int E1=w+2*(u*v-2*u-2*v+3);
  int exact=u*v*w;
  int e=(E0<E1?E0:E1);
  if(e!=exact||fabs(out-exact)>1e-14)return 3;
  checks+=2; if(fabs(out-exact)>maxerror)maxerror=fabs(out-exact);
 }
 printf("{\"test\":\"local_quadratization\",\"native_caelum_predict_calls\":8,\"boolean_y_cases\":%d,\"max_error\":%.17g,\"pass\":true}\n",checks,maxerror);
 return 0;
}
static int symmetric(int n){
 if(n<4||n>100000)return 65;
 enum{rows=257}; double x[rows],y[rows];
 for(int i=0;i<rows;i++){
  double t=(double)i/(rows-1);
  x[i]=t; y[i]=(1+1.5/n)*t-1.5*t*t;
 }
 cp_law L={0};cp_matrix_view mv={x,rows,1,1};
 cp_status st=cp_law_discover(mv,y,2,0xCA31EULL,&L);
 if(st!=CP_OK){printf("{\"n\":%d,\"discover_status\":%d,\"pass\":false}\n",n,st);return 5;}
 double maxerr=0;int nfail=0;
 for(int k=0;k<=n;k++){
  double t=(double)k/n, p=0;
  if(cp_law_predict(&L,&t,&p)!=CP_OK)return 6;
  double actual=((double)n*k-1.5*k*(k-1))/(double)n/n;
  double d=fabs(p-actual);if(d>maxerr)maxerr=d;
  if(d>1e-9)nfail++;
 }
 int minK=n>3?n:0;
 double e0=0,en=(double)n*(3-n)/2;
 int barrierK=(int)floor((double)n/3+1.0); // vertex k*=n/3+0.5; inspect nearby
 double best=-INFINITY;int kstar=0;
 for(int k=(int)floor((double)n/3)-2;k<=(int)floor((double)n/3)+3;k++){
  if(k<0||k>n)continue;
  double e=(double)n*k-1.5*k*(k-1);
  if(e>best){best=e;kstar=k;}
 }
 (void)barrierK;
 printf("{\"test\":\"symmetric_frustration\",\"n\":%d,\"caelum_terms\":%u,\"degree\":%u,\"max_normalized_predict_error\":%.17g,\"mismatches\":%d,\"exact_argmin_k\":%d,\"energy_at_k0\":%.17g,\"energy_at_kn\":%.17g,\"barrier_k\":%d,\"barrier_energy\":%.17g,\"pass\":%s}\n",n,L.term_count,L.degree,maxerr,nfail,minK,e0,en,kstar,best,nfail==0?"true":"false");
 return nfail==0?0:7;
}
// A nontrivial full-S3-symmetric 3-CNF family: EVERY positive triple AND EVERY negative triple.
// For k true variables, #violations = C(k,3)+C(n-k,3), independent of identities.
// A polynomial-size description of the family is implicit; explicitly listing all clauses costs Theta(n^3).
static long long choose3(long long a){return a<3?0:a*(a-1)*(a-2)/6;}
static int symmetric_3cnf(int n){
 if(n<3||n>2048)return 65;
 enum{rows=257};double x[rows],y[rows];
 double m=(double)(2*choose3(n));
 for(int i=0;i<rows;i++){
  double t=(double)i/(rows-1);
  x[i]=t;
  y[i]=0.5-(1.5*n/(n-1.0))*t*(1.0-t);
 }
 cp_law L={0};cp_matrix_view view={x,rows,1,1};
 cp_status st=cp_law_discover(view,y,2,0xA4E0CULL,&L);
 if(st!=CP_OK){printf("{\"test\":\"symmetric_3cnf\",\"n\":%d,\"status\":%d,\"pass\":false}\n",n,st);return 7;}
 double maxerr=0;int fail=0;long long minEnergy=9223372036854775807LL;int mink=-1;
 for(int k=0;k<=n;k++){
  double t=(double)k/n, val=0;
  if(cp_law_predict(&L,&t,&val)!=CP_OK)return 8;
  long long truth=choose3(k)+choose3(n-k);
  if(truth<minEnergy){minEnergy=truth;mink=k;}
  double err=fabs(val-(double)truth/m);if(err>maxerr)maxerr=err;
  if(err>1e-9)fail++;
 }
 int verdict=(minEnergy==0);
 printf("{\"test\":\"symmetric_3cnf\",\"n\":%d,\"implicit_clauses\":%.0f,\"caelum_terms\":%u,\"tested_count_classes\":%d,\"min_unsat_clauses\":%lld,\"min_at_true_count\":%d,\"sat\":%s,\"max_normalized_error\":%.17g,\"mismatches\":%d,\"pass\":%s}\n",n,m,L.term_count,n+1,minEnergy,mink,verdict?"true":"false",maxerr,fail,fail==0?"true":"false");
 return fail?9:0;
}
struct clause{int a,b,c;};
static int cnf(const char *path,int trials){
 FILE *f=fopen(path,"r");if(!f){perror(path);return 11;}
 int n=0,m=0,count=0;struct clause *cs=NULL;char line[2048];int temp[3],slot=0;
 while(fgets(line,sizeof(line),f)){
  if(line[0]=='c'||line[0]=='\n'||line[0]=='\r')continue;
  if(line[0]=='p'){if(sscanf(line,"p cnf %d %d",&n,&m)!=2||n<1||n>100000||m<0||m>1000000){fclose(f);return 12;}cs=calloc((size_t)(m?m:1),sizeof(*cs));if(!cs){fclose(f);return 13;}continue;}
  if(!cs){fclose(f);return 14;}
  char *p=line;while(*p){char *q;long lit=strtol(p,&q,10);if(q==p){if(*p==' '||*p=='\t'||*p=='\r'||*p=='\n'){p++;continue;}free(cs);fclose(f);return 15;}
   p=q;if(lit==0){if(slot!=3||count>=m){free(cs);fclose(f);return 16;}cs[count++]=(struct clause){temp[0],temp[1],temp[2]};slot=0;continue;}
   if(slot>=3||labs(lit)>n){free(cs);fclose(f);return 17;}temp[slot++]=(int)lit;
  }
 }
 fclose(f);if(count!=m||slot){free(cs);return 18;}
 cp_law L=cubic();cp_random_stream r={0};
 cp_status rs=cp_random_init(&r,"rdseed",0,0xCA33ULL);
 int hw=(rs==CP_OK);if(!hw && cp_random_init(&r,"deterministic",0x11122334455ULL,0xCA33ULL)!=CP_OK){free(cs);return 19;}
 uint8_t *bits=malloc((size_t)(n+1));if(!bits){free(cs);return 20;}
 int mism=0;double maxerr=0;double started=ms();
 for(int t=0;t<trials;t++){
  for(int i=1;i<=n;i++)bits[i]=(uint8_t)(cp_random_at(&r,(uint64_t)t*(uint64_t)n+(uint64_t)i)&1);
  int native_sum=0,qubo_sum=0,reference_sum=0;
  for(int j=0;j<m;j++){
   int lit[3]={cs[j].a,cs[j].b,cs[j].c},falsebit[3];
   for(int h=0;h<3;h++){int id=lit[h]<0?-lit[h]:lit[h];int truth=lit[h]>0?bits[id]:!bits[id];falsebit[h]=!truth;}
   int u=falsebit[0],v=falsebit[1],w=falsebit[2];
   double inputs[3]={u,v,w},energy=-100;
   if(cp_law_predict(&L,inputs,&energy)!=CP_OK){free(bits);free(cs);return 21;}
   int e0=2*u*v,e1=w+2*(u*v-2*u-2*v+3),eq=e0<e1?e0:e1;
   int e=u*v*w;reference_sum+=e;qubo_sum+=eq;native_sum+=(int)llround(energy);
   double err=fabs(energy-e);if(err>maxerr)maxerr=err;
  }
  if(native_sum!=reference_sum||qubo_sum!=reference_sum)mism++;
 }
 printf("{\"test\":\"cnf_composition\",\"file\":\"%s\",\"n\":%d,\"m\":%d,\"assignments_sampled\":%d,\"native_evaluations\":%lld,\"rdseed_success\":%s,\"hardware_attempts\":%u,\"q_quadratization_mismatches\":%d,\"max_local_float_error\":%.17g,\"wall_ms\":%.3f,\"pass\":%s}\n",path,n,m,trials,(long long)trials*m,hw?"true":"false",r.hardware_attempts,mism,maxerr,ms()-started,mism==0?"true":"false");
 free(bits);free(cs);return mism==0?0:22;
}
int main(int argc,char**argv){
 if(argc<2){fprintf(stderr,"usage: %s clause | symmetric n | cnf path trials\n",argv[0]);return 64;}
 if(!strcmp(argv[1],"clause"))return clause_check();
 if(!strcmp(argv[1],"symmetric")&&argc==3)return symmetric(atoi(argv[2]));
 if(!strcmp(argv[1],"symcnf")&&argc==3)return symmetric_3cnf(atoi(argv[2]));
 if(!strcmp(argv[1],"cnf")&&argc==4)return cnf(argv[2],atoi(argv[3]));
 return 64;
}
