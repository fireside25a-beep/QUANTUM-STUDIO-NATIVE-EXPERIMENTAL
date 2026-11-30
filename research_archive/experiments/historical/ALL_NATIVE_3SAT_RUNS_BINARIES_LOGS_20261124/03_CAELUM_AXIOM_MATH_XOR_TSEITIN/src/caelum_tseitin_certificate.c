// Sound UNSAT certificate for the Tseitin 3-XOR -> 3-CNF subclass.
// Each set of 4 consecutive 3-CNF clauses MUST pass a complete parity
// truth-table structural validation before any UNSAT output.
// CAELUM native polynomial evaluator independently verifies parity laws.
// This does NOT decide arbitrary 3-SAT; unrecognized inputs reject/UNKNOWN.
#define _POSIX_C_SOURCE 200809L
#include "caelum_science.h"
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
static double ms(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (double)t.tv_sec*1000+(double)t.tv_nsec/1e6;}
static cp_law parity_law(int b){
 cp_law L={0};L.inputs=3;L.degree=3;L.term_count=8;L.selection_steps=8;L.attempted_candidates=7;
 L.coefficients[0]=b;
 int s=1-2*b;
 for(int i=0;i<3;i++){L.powers[1+i][i]=1;L.coefficients[1+i]=s;}
 L.powers[4][0]=1;L.powers[4][1]=1;
 L.powers[5][0]=1;L.powers[5][2]=1;
 L.powers[6][1]=1;L.powers[6][2]=1;
 for(int i=4;i<=6;i++)L.coefficients[i]=-2*s;
 for(int i=0;i<3;i++)L.powers[7][i]=1;
 L.coefficients[7]=4*s;
 return L;
}
static int parity_native_validate(void){
 for(int b=0;b<2;b++){
  cp_law law=parity_law(b);
  for(int mask=0;mask<8;mask++){
   double x[3]={mask&1,(mask>>1)&1,(mask>>2)&1},out=-99;
   if(cp_law_predict(&law,x,&out)!=CP_OK)return 0;
   int e=((__builtin_popcount((unsigned)mask)&1)!=b);
   if(out!=(double)e)return 0;
  }
 }
 return 1;
}
static int absint(int x){return x<0?-x:x;}
static int sort3(int *a){
 for(int i=0;i<3;i++)for(int j=i+1;j<3;j++)if(a[j]<a[i]){int tmp=a[j];a[j]=a[i];a[i]=tmp;}
 return a[0]>0&&a[0]!=a[1]&&a[1]!=a[2];
}
static int reject(const char *reason){fprintf(stderr,"REJECT %s\n",reason);return 65;}
int main(int argc,char **argv){
 if(argc!=2)return reject("usage: caelum_tseitin_certificate path.cnf");
 if(!parity_native_validate())return reject("native_CAELUM_parity_law_failed");
 FILE*f=fopen(argv[1],"r");if(!f){perror("fopen");return 66;}
 int n=0,m=0,header=0,seen=0;uint8_t *degrees=NULL;int charge=0,groups=0;
 double start=ms();char line[1024];int block[4][3]={{0}};
 while(fgets(line,sizeof(line),f)){
  if(line[0]=='c'||line[0]=='\n'||line[0]=='\r')continue;
  if(line[0]=='p'){
   if(header||sscanf(line,"p cnf %d %d",&n,&m)!=2||n<3||n>100000||m<4||m%4){fclose(f);return reject("bad_header");}
   degrees=calloc((size_t)n+1,1);if(!degrees){fclose(f);return 70;}
   header=1;continue;
  }
  if(!header||seen>=m){free(degrees);fclose(f);return reject("clause_without_header_or_extra");}
  int a,b,c,d,offset=0;
  if(sscanf(line,"%d %d %d %d %n",&a,&b,&c,&d,&offset)!=4||d!=0||offset==0){free(degrees);fclose(f);return reject("not_strict_three_literal_clause");}
  block[seen%4][0]=a;block[seen%4][1]=b;block[seen%4][2]=c;
  seen++;
  if(seen%4)continue;
  int ids[3]={absint(block[0][0]),absint(block[0][1]),absint(block[0][2])};
  if(!sort3(ids)||ids[2]>n){free(degrees);fclose(f);return reject("duplicate_or_invalid_variable");}
  unsigned seen_masks=0;int banpar=-1;
  for(int row=0;row<4;row++){
   int signs=0,matches=0;
   for(int col=0;col<3;col++){
    int lit=block[row][col],id=absint(lit),position=-1;
    for(int j=0;j<3;j++)if(id==ids[j]){position=j;break;}
    if(position<0){free(degrees);fclose(f);return reject("wrong_block_variables");}
    matches|=1<<position;
    if(lit<0)signs|=1<<position;
   }
   if(matches!=7||(seen_masks&(1u<<signs))){free(degrees);fclose(f);return reject("duplicate_or_missing_falsifying_assignment");}
   seen_masks|=1u<<signs;
   int p=__builtin_popcount((unsigned)signs)&1;
   if(banpar!=-1&&p!=banpar){free(degrees);fclose(f);return reject("not_an_xor_constraint");}
   banpar=p;
  }
  // Exactly four forbidden assignments of one parity must appear.
  unsigned mask_expected=0;
  for(int z=0;z<8;z++)if((__builtin_popcount((unsigned)z)&1)==banpar)mask_expected|=1u<<z;
  if(seen_masks!=mask_expected){free(degrees);fclose(f);return reject("incomplete_xor_block");}
  charge^=(1-banpar);for(int j=0;j<3;j++)degrees[ids[j]]^=1;
  groups++;
 }
 fclose(f);
 if(!header||seen!=m){free(degrees);return reject("truncated_clause_list");}
 int odd_degree=0;for(int i=1;i<=n;i++)odd_degree+=degrees[i];free(degrees);
 int certified=(charge&&odd_degree==0);
 printf("{\"engine\":\"CAELUM_native_0.4.1_parity\",\"n\":%d,\"m\":%d,\"xor_equations\":%d,\"native_clause_law_truth_table\":\"16/16\",\"rhs_xor\":%d,\"odd_degree_variables\":%d,\"certificate\":\"%s\",\"wall_ms\":%.3f}\n",n,m,groups,charge,odd_degree,certified?"UNSAT_XOR_OF_ALL_ROWS_0_EQ_1":"NONE",ms()-start);
 return certified?20:0;
}
