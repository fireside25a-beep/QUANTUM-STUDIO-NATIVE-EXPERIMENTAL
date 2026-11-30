// Sound SAT/UNSAT solver for 3-XOR -> 3-CNF subclass, GF(2) Gaussian elimination.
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
#include <ctype.h>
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
 if(argc!=3)return reject("usage: caelum_xor3_solver input.cnf output_certificate_or_witness.txt");
 if(!parity_native_validate())return reject("native_CAELUM_parity_law_failed");
 FILE*f=fopen(argv[1],"r");if(!f){perror("fopen");return 66;}
 int n=0,m=0,header=0,seen=0;uint8_t *degrees=NULL;int charge=0,groups=0;
 int *eqvar=NULL; uint8_t *eqrhs=NULL;
 double start=ms();char line[1024];int block[4][3]={{0}};
 while(fgets(line,sizeof(line),f)){
  if(line[0]=='c'||line[0]=='\n'||line[0]=='\r')continue;
  if(line[0]=='p'){
   if(header||sscanf(line,"p cnf %d %d",&n,&m)!=2||n<3||n>100000||m<4||m%4){fclose(f);return reject("bad_header");}
   degrees=calloc((size_t)n+1,1);eqvar=calloc((size_t)m/4*3,sizeof(int));eqrhs=calloc((size_t)m/4,1);
   if(!degrees||!eqvar||!eqrhs){fclose(f);return 70;}
   header=1;continue;
  }
  if(!header||seen>=m){free(degrees);fclose(f);return reject("clause_without_header_or_extra");}
  int a,b,c,d,offset=0;
  if(sscanf(line,"%d %d %d %d %n",&a,&b,&c,&d,&offset)!=4||d!=0||offset==0){free(degrees);fclose(f);return reject("not_strict_three_literal_clause");}
  for(char *extra=line+offset;*extra;extra++)if(!isspace((unsigned char)*extra)){free(degrees);fclose(f);return reject("extra_clause_tokens");}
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
  charge^=(1-banpar);eqrhs[groups]=(uint8_t)(1-banpar);
  for(int j=0;j<3;j++){degrees[ids[j]]^=1;eqvar[groups*3+j]=ids[j];}
  groups++;
 }
 fclose(f);
 if(!header||seen!=m){free(degrees);return reject("truncated_clause_list");}
 int odd_degree=0;for(int i=1;i<=n;i++)odd_degree+=degrees[i];free(degrees);
 // Incremental exact GF(2) elimination, with provenance vectors.
 size_t vw=((size_t)n+64)/64, pw=((size_t)groups+63)/64;
 uint64_t *basis=calloc(((size_t)n+1)*vw,sizeof(uint64_t));
 uint64_t *bp=calloc(((size_t)n+1)*pw,sizeof(uint64_t));
 uint64_t *row=calloc(vw,sizeof(uint64_t)),*prov=calloc(pw,sizeof(uint64_t));
 uint8_t *used=calloc((size_t)n+1,1),*brhs=calloc((size_t)n+1,1);
 if(!basis||!bp||!row||!prov||!used||!brhs)return 70;
 int rank=0, conflict=0, certificate_n=0;
 for(int eq=0;eq<groups;eq++){
  memset(row,0,vw*sizeof(uint64_t));memset(prov,0,pw*sizeof(uint64_t));
  for(int j=0;j<3;j++){
   unsigned id=(unsigned)eqvar[eq*3+j];row[id/64]^=UINT64_C(1)<<(id%64);
  }
  prov[eq/64]^=UINT64_C(1)<<(eq%64);
  int rhs=eqrhs[eq];
  for(;;){
   int pivot=0;
   for(size_t j=vw;j>0;j--)if(row[j-1]){
    pivot=(int)((j-1)*64+63-__builtin_clzll(row[j-1]));break;
   }
   if(!pivot){if(rhs)conflict=1;break;}
   if(!used[pivot]){
    used[pivot]=1;brhs[pivot]=(uint8_t)rhs;
    memcpy(basis+(size_t)pivot*vw,row,vw*sizeof(uint64_t));
    memcpy(bp+(size_t)pivot*pw,prov,pw*sizeof(uint64_t));
    rank++;break;
   }
   for(size_t j=0;j<vw;j++)row[j]^=basis[(size_t)pivot*vw+j];
   for(size_t j=0;j<pw;j++)prov[j]^=bp[(size_t)pivot*pw+j];
   rhs^=brhs[pivot];
  }
  if(conflict)break;
 }
 FILE *out=fopen(argv[2],"w");if(!out)return 71;
 int verdict=0;
 if(conflict){
  int checkrhs=0;uint8_t *checkvars=calloc((size_t)n+1,1);
  if(!checkvars)return 72;
  fprintf(out,"# Independent check: XOR selected equation rows; every variable cancels, RHS is 1.\n");
  fprintf(out,"# Zero-based block indices from the input, each block is four 3-CNF clauses.\n");
  fprintf(out,"UNSAT_ROWS ");
  for(int i=0;i<groups;i++)if((prov[i/64]>>(i%64))&1){
   fprintf(out,"%d ",i);certificate_n++;checkrhs^=eqrhs[i];
   for(int j=0;j<3;j++)checkvars[eqvar[i*3+j]]^=1;
  }
  fprintf(out,"0\n");
  for(int i=1;i<=n;i++)if(checkvars[i]){fclose(out);return 73;}
  if(checkrhs!=1){fclose(out);return 74;}
  free(checkvars);verdict=20;
 }else{
  uint8_t *assignment=calloc((size_t)n+1,1);if(!assignment)return 75;
  // Pivot rows contain only lower-index variables; evaluate from low to high.
  for(int v=1;v<=n;v++)if(used[v]){
   int val=brhs[v];
   for(int u=1;u<v;u++)if((basis[(size_t)v*vw+(size_t)u/64]>>(u%64))&1)val^=assignment[u];
   assignment[v]=(uint8_t)val;
  }
  for(int i=0;i<groups;i++){
   int p=0;for(int j=0;j<3;j++)p^=assignment[eqvar[i*3+j]];
   if(p!=eqrhs[i]){fclose(out);return 76;}
  }
  fprintf(out,"SAT_MODEL ");for(int i=1;i<=n;i++)fprintf(out,"%d ",assignment[i]?i:-i);
  fprintf(out,"0\n");free(assignment);verdict=10;
 }
 fclose(out);
 printf("{\"engine\":\"CAELUM_native_0.4.1_parity_plus_GF2\",\"n\":%d,\"m\":%d,\"xor_equations\":%d,\"native_clause_law_truth_table\":\"16/16\",\"rank\":%d,\"all_rows_rhs_xor\":%d,\"all_rows_odd_degree_variables\":%d,\"cert_rows\":%d,\"verdict\":\"%s\",\"wall_ms\":%.3f}\n",n,m,groups,rank,charge,odd_degree,certificate_n,verdict==20?"UNSAT_CERTIFIED":"SAT_MODEL_VERIFIED",ms()-start);
 free(eqvar);free(eqrhs);free(basis);free(bp);free(row);free(prov);free(used);free(brhs);
 return verdict;
}
