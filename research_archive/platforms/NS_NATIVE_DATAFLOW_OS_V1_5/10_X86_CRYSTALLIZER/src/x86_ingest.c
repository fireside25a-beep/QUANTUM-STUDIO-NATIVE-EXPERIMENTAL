#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

/* Bounded, proof-oriented seed: NOP, MOV r32,imm32, ADD EAX,EBX, RET,
   short JMP/JZ. Unsupported instructions are rejected, never guessed. */
int main(int argc,char**argv){ FILE*f; long n; uint8_t*b; size_t i=0; if(argc!=2){fprintf(stderr,"usage: x86_ingest FILE\n");return 2;} f=fopen(argv[1],"rb"); if(!f)return 2; fseek(f,0,SEEK_END);n=ftell(f);fseek(f,0,SEEK_SET); if(n<0||n>1048576){fclose(f);return 2;} b=malloc((size_t)n); if(!b||fread(b,1,(size_t)n,f)!=(size_t)n){fclose(f);free(b);return 2;} fclose(f); puts("NSDF-CRYSTAL-1"); while(i<(size_t)n){size_t at=i; uint8_t op=b[i++]; if(op==0x90){printf("cell %zu NOP\n",at);} else if(op>=0xB8&&op<=0xBF){uint32_t imm; if(i+4>(size_t)n)goto reject; imm=(uint32_t)b[i]|((uint32_t)b[i+1]<<8)|((uint32_t)b[i+2]<<16)|((uint32_t)b[i+3]<<24); printf("cell %zu MOV_R32_IMM reg=%u imm=%u\n",at,(unsigned)(op-0xB8),(unsigned)imm);i+=4;} else if(op==0x01&&i<(size_t)n&&b[i++]==0xD8){puts("cell ADD EAX,EBX");} else if(op==0xC3){printf("cell %zu RET\n",at);break;} else if(op==0xEB||op==0x74){if(i>=(size_t)n)goto reject;printf("edge %zu rel8=%d\n",at,(int8_t)b[i++]);} else goto reject;} free(b);puts("CRYSTALLIZE_ACCEPTED_SUBSET");return 0; reject: {uint8_t bad=b[i?i-1:0];size_t at=i?i-1:0;free(b);fprintf(stderr,"CRYSTALLIZE_REJECTED offset=%zu opcode=0x%02x\n",at,bad);return 1;} }
