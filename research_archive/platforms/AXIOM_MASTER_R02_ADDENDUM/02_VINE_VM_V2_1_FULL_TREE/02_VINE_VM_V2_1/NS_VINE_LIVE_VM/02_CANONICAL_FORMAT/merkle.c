#include "merkle.h"
#include "../03_CRYPTOGRAPHIC_IDENTITY/crypto_identity.h"
#include <string.h>
int vine_merkle_root(const uint8_t*data,size_t size,size_t chunk,uint8_t out[32]){uint8_t level[VINE_MERKLE_MAX_LEAVES][32];uint8_t pair[64];size_t leaves,i,n;if(!data||!out||size==0||chunk==0)return -1;leaves=(size+chunk-1u)/chunk;if(leaves==0||leaves>VINE_MERKLE_MAX_LEAVES)return -1;for(i=0;i<leaves;i++){size_t off=i*chunk,len=size-off;if(len>chunk)len=chunk;if(vine_sha256(data+off,len,level[i])!=0)return -1;}n=leaves;while(n>1){size_t next=0;for(i=0;i<n;i+=2){size_t j=(i+1<n)?i+1:i;memcpy(pair,level[i],32);memcpy(pair+32,level[j],32);if(vine_sha256(pair,sizeof(pair),level[next])!=0)return -1;next++;}n=next;}memcpy(out,level[0],32);return 0;}
