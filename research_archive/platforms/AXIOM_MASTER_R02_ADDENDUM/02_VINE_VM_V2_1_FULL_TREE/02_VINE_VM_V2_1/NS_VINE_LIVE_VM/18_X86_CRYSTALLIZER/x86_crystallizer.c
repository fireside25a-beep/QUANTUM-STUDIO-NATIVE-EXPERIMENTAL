#include "x86_crystallizer.h"
#include <stdio.h>
#include <string.h>

#define X86_FILE_MAX (1024u*1024u)
static uint8_t file_buffer[X86_FILE_MAX];

static uint16_t rd16(const uint8_t*p){return (uint16_t)p[0]|((uint16_t)p[1]<<8);}
static uint32_t rd32(const uint8_t*p){return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static uint64_t rd64(const uint8_t*p){return (uint64_t)rd32(p)|((uint64_t)rd32(p+4)<<32);}
static void reject(vine_x86_crystal*out,const char*why){size_t n;if(!out)return;n=strlen(why);if(n>=sizeof(out->rejection))n=sizeof(out->rejection)-1;memcpy(out->rejection,why,n);out->rejection[n]='\0';}

static int extract_code(const uint8_t*file,size_t n,const uint8_t**code,size_t*code_n,uint8_t*container,uint8_t*machine){
    if(!file||!code||!code_n||!container||!machine||n==0)return VINE_ERR_BAD;
    *container=0;*machine=1;*code=file;*code_n=n;
    if(n<4||memcmp(file,"\x7f""ELF",4)!=0)return VINE_OK;
    if(n<52||file[5]!=1)return VINE_ERR_UNSUPPORTED;
    if(file[4]==1){
        uint32_t entry=rd32(file+24),phoff=rd32(file+28);uint16_t phents=rd16(file+42),phnum=rd16(file+44),em=rd16(file+18);uint16_t i;
        if(em!=3||phents<32||phoff>n)return VINE_ERR_UNSUPPORTED;
        for(i=0;i<phnum;i++){size_t o=(size_t)phoff+(size_t)i*phents;uint32_t type,off,vaddr,filesz,flags;if(o+32>n)return VINE_ERR_BAD;type=rd32(file+o);off=rd32(file+o+4);vaddr=rd32(file+o+8);filesz=rd32(file+o+16);flags=rd32(file+o+24);if(type==1&&(flags&1u)&&entry>=vaddr&&entry-vaddr<filesz){size_t pos=(size_t)off+(size_t)(entry-vaddr);size_t len=(size_t)filesz-(size_t)(entry-vaddr);if(pos>n||len>n-pos)return VINE_ERR_BAD;*code=file+pos;*code_n=len;*container=1;*machine=1;return VINE_OK;}}
        return VINE_ERR_UNSUPPORTED;
    }
    if(file[4]==2){
        uint64_t entry,phoff;uint16_t phents,phnum,em,i;if(n<64)return VINE_ERR_BAD;entry=rd64(file+24);phoff=rd64(file+32);phents=rd16(file+54);phnum=rd16(file+56);em=rd16(file+18);if(em!=62||phents<56||phoff>n)return VINE_ERR_UNSUPPORTED;
        for(i=0;i<phnum;i++){size_t o=(size_t)phoff+(size_t)i*phents;uint32_t type,flags;uint64_t off,vaddr,filesz;if(o+56>n)return VINE_ERR_BAD;type=rd32(file+o);flags=rd32(file+o+4);off=rd64(file+o+8);vaddr=rd64(file+o+16);filesz=rd64(file+o+32);if(type==1&&(flags&1u)&&entry>=vaddr&&entry-vaddr<filesz){uint64_t pos64=off+(entry-vaddr),len64=filesz-(entry-vaddr);if(pos64>n||len64>n-pos64)return VINE_ERR_BAD;*code=file+(size_t)pos64;*code_n=(size_t)len64;*container=2;*machine=2;return VINE_OK;}}
        return VINE_ERR_UNSUPPORTED;
    }
    return VINE_ERR_UNSUPPORTED;
}

static int ensure_reg(vine_graph*g,int32_t reg_node[8],unsigned reg){uint32_t id;if(reg>=8)return VINE_ERR_UNSUPPORTED;if(reg_node[reg]>=0)return VINE_OK;if(vine_graph_add(g,VINE_OP_INPUT,-1,-1,-1,0,(uint16_t)reg,0,&id)!=VINE_OK)return VINE_ERR_LIMIT;reg_node[reg]=(int32_t)id;return VINE_OK;}

static int lower_linear(const uint8_t*code,size_t n,uint8_t machine,vine_x86_crystal*out){size_t i=0;int32_t reg[8];unsigned r;uint32_t id;for(r=0;r<8;r++)reg[r]=-1;vine_graph_init(&out->graph,2);while(i<n){uint8_t op=code[i++];out->decoded_instructions++;if(op==0x90){continue;}if(op>=0xB8&&op<=0xBF){uint32_t imm;if(i+4>n){reject(out,"TRUNCATED_MOV");return VINE_ERR_BAD;}imm=rd32(code+i);i+=4;if(vine_graph_add(&out->graph,VINE_OP_CONST,-1,-1,-1,(int32_t)imm,0,0,&id)!=VINE_OK)return VINE_ERR_LIMIT;reg[op-0xB8]=(int32_t)id;continue;}if(op==0x01||op==0x29||op==0x31){uint8_t m;unsigned mod,src,dst;vine_op vop;if(i>=n){reject(out,"TRUNCATED_MODRM");return VINE_ERR_BAD;}m=code[i++];mod=m>>6;src=(m>>3)&7u;dst=m&7u;if(mod!=3){reject(out,"MEMORY_OPERAND_REQUIRES_MEMORY_EFFECT_GRAPH");return VINE_ERR_UNSUPPORTED;}if(ensure_reg(&out->graph,reg,src)!=VINE_OK||ensure_reg(&out->graph,reg,dst)!=VINE_OK)return VINE_ERR_LIMIT;if(op==0x31&&src==dst){if(vine_graph_add(&out->graph,VINE_OP_CONST,-1,-1,-1,0,0,0,&id)!=VINE_OK)return VINE_ERR_LIMIT;}else{vop=op==0x01?VINE_OP_ADD:(op==0x29?VINE_OP_SUB:VINE_OP_XOR);if(vine_graph_add(&out->graph,vop,reg[dst],reg[src],-1,0,0,0,&id)!=VINE_OK)return VINE_ERR_LIMIT;}reg[dst]=(int32_t)id;continue;}if(op==0x05){uint32_t imm,imm_id;if(i+4>n){reject(out,"TRUNCATED_ADD_IMM");return VINE_ERR_BAD;}if(ensure_reg(&out->graph,reg,0)!=VINE_OK)return VINE_ERR_LIMIT;imm=rd32(code+i);i+=4;if(vine_graph_add(&out->graph,VINE_OP_CONST,-1,-1,-1,(int32_t)imm,0,0,&imm_id)!=VINE_OK||vine_graph_add(&out->graph,VINE_OP_ADD,reg[0],(int32_t)imm_id,-1,0,0,0,&id)!=VINE_OK)return VINE_ERR_LIMIT;reg[0]=(int32_t)id;continue;}if(op==0xC3){uint32_t out_id;if(reg[0]<0){if(ensure_reg(&out->graph,reg,0)!=VINE_OK)return VINE_ERR_LIMIT;}out_id=(uint32_t)reg[0];if(vine_graph_set_outputs(&out->graph,&out_id,1)!=VINE_OK)return VINE_ERR_BAD;out->code_bytes=(uint32_t)i;return VINE_OK;}if(op==0xE8||op==0xE9||op==0xEB||op==0x74||op==0x75){reject(out,"CONTROL_FLOW_REQUIRES_CFG_CRYSTALLIZATION");return VINE_ERR_UNSUPPORTED;}if(machine==2&&op>=0x40&&op<=0x4f){reject(out,"REX_PREFIX_SUBSET_NOT_YET_DECLARED");return VINE_ERR_UNSUPPORTED;}reject(out,"UNSUPPORTED_OPCODE");return VINE_ERR_UNSUPPORTED;}reject(out,"NO_RET_TERMINATOR");return VINE_ERR_UNSUPPORTED;}

int vine_x86_crystallize_bytes(const uint8_t*file,size_t n,vine_x86_crystal*out){const uint8_t*code;size_t code_n;int rc;if(!file||!out||n==0||n>X86_FILE_MAX)return VINE_ERR_BAD;memset(out,0,sizeof(*out));rc=extract_code(file,n,&code,&code_n,&out->container_kind,&out->machine_kind);if(rc!=VINE_OK){reject(out,"UNSUPPORTED_OR_INVALID_EXECUTABLE_CONTAINER");return rc;}return lower_linear(code,code_n,out->machine_kind,out);}
int vine_x86_crystallize_file(const char*path,vine_x86_crystal*out){FILE*f;long n;if(!path||!out)return VINE_ERR_BAD;f=fopen(path,"rb");if(!f)return VINE_ERR_IO;if(fseek(f,0,SEEK_END)!=0){fclose(f);return VINE_ERR_IO;}n=ftell(f);if(n<=0||(unsigned long)n>X86_FILE_MAX){fclose(f);return VINE_ERR_LIMIT;}rewind(f);if(fread(file_buffer,1,(size_t)n,f)!=(size_t)n){fclose(f);return VINE_ERR_IO;}if(fclose(f)!=0)return VINE_ERR_IO;return vine_x86_crystallize_bytes(file_buffer,(size_t)n,out);}
