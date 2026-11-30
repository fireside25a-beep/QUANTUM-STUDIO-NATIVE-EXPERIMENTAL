/* Independent C11 verifier only. Never called by native AXIOM execution.
   Exhaustively computes exact integer Walsh coefficients from each tiny DIMACS
   benchmark, then checks every reported Q30 amplitude including auxiliary leakage. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <math.h>
#define MAX_N 12
#define MAX_M 256
static int clauses[MAX_M][3];
static int signs[1<<MAX_N];
static long double re[1<<MAX_N], im[1<<MAX_N];
static unsigned char seen[1<<MAX_N];
static int fail(const char *s){fprintf(stderr,"VERIFY FAIL: %s\n",s);return 1;}
int main(int ac,char **av){
 if(ac!=3)return fail("usage: verifier FORMULA.cnf NATIVE.log");
 FILE *f=fopen(av[1],"r");if(!f)return fail("CNF open");
 char l[512];int n=0,m=0,lines=0;
 while(fgets(l,sizeof l,f)){
  if(l[0]=='c'||l[0]=='\n')continue;
  if(l[0]=='p'){if(sscanf(l,"p cnf %d %d",&n,&m)!=2||n<1||n>MAX_N||m<1||m>MAX_M)return fail("CNF header");continue;}
  int a,b,c,z;if(!n||lines>=m||sscanf(l,"%d %d %d %d",&a,&b,&c,&z)!=4||z)return fail("CNF row");
  int r[3]={a,b,c};for(int j=0;j<3;j++){if(!r[j]||r[j] < -n||r[j]>n)return fail("literal");clauses[lines][j]=r[j];}lines++;
 }
 fclose(f);if(lines!=m)return fail("CNF count");
 unsigned N=1u<<n, sat=0;
 for(unsigned x=0;x<N;x++){
  int ok=1;for(int j=0;j<m;j++){int row=0;for(int k=0;k<3;k++){int lit=clauses[j][k];row|=(((x>>(abs(lit)-1))&1u)==(unsigned)(lit>0));}ok&=row;}
  signs[x]=ok?-1:1;sat+=ok;
 }
 f=fopen(av[2],"r");if(!f)return fail("native output open");
 unsigned width=0;long double leak=0,mass=0;unsigned long long index, rows=0;long long a,b;
 while(fgets(l,sizeof l,f)){
  if(sscanf(l,"QVU_FINAL qubits=%u",&width)==1)continue;
  if(sscanf(l,"QVU_AMP index=%llu re=%lld im=%lld",&index,&a,&b)==3){
   if(!width||width>=63||index>=(UINT64_C(1)<<width))return fail("amplitude index");
   long double ra=ldexpl((long double)a,-30),ia=ldexpl((long double)b,-30),w=ra*ra+ia*ia;
   mass+=w;rows++;
   if(index>=N){leak+=w;continue;}
   if(seen[index]++)return fail("duplicate index");
   re[index]=ra;im[index]=ia;
  }
 }
 fclose(f);if(rows==0||mass<=0||width<(unsigned)n)return fail("missing native state");
 long double err=0;
 for(unsigned y=0;y<N;y++){
  int coef=0;for(unsigned x=0;x<N;x++)coef+=((__builtin_popcount(x&y)&1)?-1:1)*signs[x];
  long double target=(long double)coef/N;
  long double e=hypotl(re[y]-target,im[y]);if(e>err)err=e;
 }
 if(err>0.0002L||leak/mass>0.000001L)return fail("coefficient or ancilla bound");
 printf("{\"n\":%d,\"clauses\":%d,\"satisfying\":%u,\"exact_coefficients_checked\":%u,\"reported_rows\":%llu,\"max_complex_error\":%.12Lg,\"ancilla_leak\":%.12Lg,\"verdict\":\"PASS\"}\n",n,m,sat,N,rows,err,leak/mass);
 return 0;
}
