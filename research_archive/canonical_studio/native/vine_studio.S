/* Native SysV x86-64 adapter to the unmodified Vine v2.1 API. Four actual
 * int32 dataflow inputs enter a signed graph; its outputs route computation.
 * This is a native assembly frontend, not a replacement Vine runtime. */
.intel_syntax noprefix
.section .text
.global main
.extern vine_vm_init, vine_graph_init, vine_graph_add, vine_graph_set_outputs
.extern vine_ed25519_generate, vine_package_sign, vine_trust_init, vine_trust_add
.extern vine_vm_load_trusted_package, vine_vm_step, vine_vm_snapshot
.extern vine_vm_replay_verify, vine_vm_save, vine_package_save
.macro check
 test eax,eax
 jne fail
.endm
.macro cell node,op,a,b,c,literal,slot
 lea rdi,[rip+graph]
 mov esi,\op
 mov edx,\a
 mov ecx,\b
 mov r8d,\c
 mov r9d,\literal
 sub rsp,32
 mov QWORD PTR [rsp],\slot
 mov QWORD PTR [rsp+8],0
 lea rax,[rip+id]
 mov QWORD PTR [rsp+16],rax
 call vine_graph_add
 add rsp,32
 check
 cmp DWORD PTR [rip+id],\node
 jne fail
.endm
main:
 push rbp
 mov rbp,rsp
 push r12
 sub rsp,8
 # Input fixed 16 byte packet (tap, Bell xor hidden, correction site, residual).
 xor r12d,r12d
read_packet:
 xor eax,eax
 xor edi,edi
 lea rsi,[rip+inputs]
 add rsi,r12
 mov edx,17
 sub edx,r12d
 syscall
 test rax,rax
 js fail
 jz check_packet
 add r12,rax
 cmp r12,17
 jae fail
 jmp read_packet
check_packet:
 cmp r12,16
 jne fail
 cmp DWORD PTR [rip+inputs],1
 ja fail
 cmp DWORD PTR [rip+inputs+4],1
 ja fail
 cmp DWORD PTR [rip+inputs+8],2047
 ja fail
 cmp DWORD PTR [rip+inputs+12],1024
 ja fail
 lea rdi,[rip+vm]
 mov esi,0x67
 call vine_vm_init
 lea rdi,[rip+graph]
 mov esi,2
 call vine_graph_init
 cell 0,1,-1,-1,-1,0,0
 cell 1,1,-1,-1,-1,0,1
 cell 2,1,-1,-1,-1,0,2
 cell 3,1,-1,-1,-1,0,3
 cell 4,5,0,1,-1,0,0
 cell 5,0,-1,-1,-1,0,0
 cell 6,6,3,5,-1,0,0
 lea rdi,[rip+graph]
 lea rsi,[rip+outputs]
 mov edx,3
 call vine_graph_set_outputs
 check
 lea rdi,[rip+pub]
 lea rsi,[rip+priv]
 call vine_ed25519_generate
 check
 lea rdi,[rip+pkg]
 lea rsi,[rip+graph]
 mov edx,1
 mov ecx,2
 mov r8d,1
 lea r9,[rip+pub]
 sub rsp,16
 lea rax,[rip+priv]
 mov [rsp],rax
 call vine_package_sign
 add rsp,16
 check
 # Wipe session-only private seed.
 lea rdi,[rip+priv]
 xor eax,eax
 mov ecx,4
 rep stosq
 lea rdi,[rip+trust]
 call vine_trust_init
 lea rdi,[rip+trust]
 lea rsi,[rip+pub]
 mov edx,1
 lea rcx,[rip+trust_index]
 call vine_trust_add
 check
 lea rdi,[rip+vm]
 lea rsi,[rip+trust]
 lea rdx,[rip+pkg]
 mov ecx,1
 call vine_vm_load_trusted_package
 check
 lea rdi,[rip+vm]
 lea rsi,[rip+inputs]
 mov edx,4
 call vine_vm_step
 check
 lea rdi,[rip+vm]
 lea rsi,[rip+snap]
 call vine_vm_snapshot
 check
 lea rdi,[rip+vm]
 call vine_vm_replay_verify
 check
 lea rdi,[rip+pkg]
 lea rsi,[rip+pkgpath]
 call vine_package_save
 check
 lea rdi,[rip+vm]
 lea rsi,[rip+statepath]
 call vine_vm_save
 check
 cmp DWORD PTR [rip+vm+VINE_OUTPUT_COUNT],3
 jne fail
 # Native output used by Studio to select subsequent quantum service.
 mov eax,1
 mov edi,1
 lea rsi,[rip+vm+VINE_OUTPUT_OFFSET]
 mov edx,12
 syscall
 cmp rax,12
 jne fail
 xor eax,eax
 mov r12,[rbp-8]
 leave
 ret
fail:
 mov eax,65
 mov r12,[rbp-8]
 leave
 ret
.section .rodata
outputs: .long 4,6,2
pkgpath: .asciz "canonical_studio/session_live/vine_graph.vpkg"
statepath: .asciz "canonical_studio/session_live/vine_state.bin"
.section .bss
.align 16
vm: .skip VINE_VM_SIZE
graph: .skip VINE_GRAPH_SIZE
pkg: .skip VINE_PKG_SIZE
trust: .skip VINE_TRUST_SIZE
pub: .skip 32
priv: .skip 32
inputs: .skip 24
id: .skip 4
trust_index: .skip 2
snap: .skip 2
.section .note.GNU-stack,"",@progbits
