/* Small independent exact verifier for the ideal clause layer. Not a SAT solver.
 * z=exp(i*pi/8), coefficients in Z[z]/(z^8+1), common denominator 2^d.
 * This implementation uses direct dense mixer product, not the gate simulator's
 * in-place H/P/H routines. Domain: a single clause on 3 distinct variables. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <assert.h>
typedef struct { int64_t a[8]; } R;
static R plus(R x,R y){for(int i=0;i<8;i++)x.a[i]+=y.a[i];return x;}
static R times(R x,R y){R r={{0}};for(int i=0;i<8;i++)for(int j=0;j<8;j++){int k=i+j;r.a[k%8]+=(k<8?1:-1)*x.a[i]*y.a[j];}return r;}
static R power(int k){R r={{0}};k=(k%16+16)%16;r.a[k%8]=k<8?1:-1;return r;}
static R sub(R x,R y){for(int j=0;j<8;j++)x.a[j]-=y.a[j];return x;}
static R conjR(R x){R y={{0}};for(int i=0;i<8;i++)y=plus(y,times((R){{x.a[i]}},power(-i)));return y;}
static int equal(R x,R y){for(int i=0;i<8;i++)if(x.a[i]!=y.a[i])return 0;return 1;}
static int pc(unsigned x){int n=0;for(;x;x>>=1)n+=(int)(x&1);return n;}
static R mixer(int b,int flip){return flip?sub(power(0),power(2*b)):plus(power(0),power(2*b));}
int main(int argc,char **argv){
 if(argc!=2){fprintf(stderr,"usage: exact_independent OUTPUT.tsv\n");return 2;} FILE *fp=fopen(argv[1],"w");if(!fp)return 2;
 fprintf(fp,"forbidden\tgamma\tbeta\tdenominator\tcoefficient0\tcoefficient1\tcoefficient2\tcoefficient3\tcoefficient4\tcoefficient5\tcoefficient6\tcoefficient7\n");
 R sqrt2=sub(power(2),power(6)); R initial=times(times(sqrt2,sqrt2),sqrt2);
 int count=0;
 for(unsigned forb=0;forb<8;forb++)for(int g=0;g<16;g++)for(int b=0;b<16;b++){
  R total={{0}},badmass={{0}};
  R same=mixer(b,0),flip=mixer(b,1);
  for(unsigned y=0;y<8;y++){
   R amplitude={{0}};
   for(unsigned x=0;x<8;x++){
    int d=pc(x^y);R u=initial;if(x==forb)u=times(u,power(-g));
    for(int i=0;i<d;i++)u=times(u,flip);
    for(int i=d;i<3;i++)u=times(u,same);
    amplitude=plus(amplitude,u);
   }
   R p=times(amplitude,conjR(amplitude));total=plus(total,p);if(y==forb)badmass=p;
  }
  assert(equal(total,(R){{4096}})); /* denominator 2^(2*(3+3)) */
  R sat=sub(total,badmass);
  fprintf(fp,"%u\t%d\t%d\t4096",forb,g,b);
  for(int i=0;i<8;i++)fprintf(fp,"\t%lld",(long long)sat.a[i]);
  fputc('\n',fp);count++;
 }
 for(int t=0;t<2;t++){
  R p0=t?power(12):power(0),p1=t?power(0):power(12);
  /* forced phase g=12 means phase power(-12)=i; correct sign below */
  p0=t?power(-12):power(0);p1=t?power(0):power(-12);
  R a0=times(sqrt2,plus(times(p0,mixer(2,0)),times(p1,mixer(2,1))));
  R a1=times(sqrt2,plus(times(p0,mixer(2,1)),times(p1,mixer(2,0))));
  R prob=times(t?a1:a0,conjR(t?a1:a0));
  assert(equal(prob,(R){{16}}));
 }
 fclose(fp);printf("C11_INDEPENDENT_EXACT_PASS %d clause-angle combinations plus two forced-literal basis cases\n",count);
 return 0;
}
