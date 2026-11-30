.intel_syntax noprefix
.section .text
.global _start
.extern qax_affine_rref,qax_affine_packet
_start:
 and rsp,-16
 lea r12,[rip+input]
 xor r13d,r13d
read_loop:
 xor eax,eax
 xor edi,edi
 lea rsi,[r12+r13]
 mov edx,33825
 sub rdx,r13
 syscall
 cmp rax,-4
 je read_loop
 test rax,rax
 js refuse
 jz parse
 add r13,rax
 cmp r13,33824
 ja refuse
 jmp read_loop
parse:
 cmp r13,32
 jb refuse
 movabs rax,0x0030333246415841
 cmp [r12],rax
 jne refuse
 mov r14,[r12+8]
 mov r15,[r12+16]
 cmp r14,1
 jb refuse
 cmp r14,2047
 ja refuse
 cmp r15,128
 ja refuse
 cmp QWORD PTR [r12+24],0
 jne refuse
 imul rax,r15,264
 lea rdx,[rax+32]
 cmp r13,rdx
 jne refuse
 lea rsi,[r12+32]
 lea rdi,[rip+reduced]
 mov rcx,rax
 shr rcx,3
 cld
 rep movsq
 lea rdi,[rip+reduced]
 mov rsi,r14
 mov rdx,r15
 lea rcx,[rip+pivots]
 lea r8,[rip+comb]
 lea r9,[rip+certificate+8]
 call qax_affine_rref
 cmp rax,-1
 je contradiction
 test rax,rax
 js refuse
 mov r8,rax
 # SysV seven args; seventh at rsp immediately before call.
 sub rsp,16
 lea rax,[rip+packet]
 mov [rsp],rax
 lea rdi,[r12+32]
 lea rsi,[rip+reduced]
 mov rdx,r14
 mov rcx,r15
 lea r9,[rip+pivots]
 call qax_affine_packet
 add rsp,16
 test rax,rax
 jz refuse
 mov rdx,rax
 lea rsi,[rip+packet]
 call write_all
 xor edi,edi
 jmp exit
contradiction:
 lea rsi,[rip+certificate]
 movabs rax,0x005441534e555841
 mov [rsi],rax
 mov edx,24
 call write_all
 mov edi,20
 jmp exit
refuse:
 mov edi,65
exit:
 mov eax,60
 syscall
write_all:
 test rdx,rdx
 jz done
 mov eax,1
 mov edi,1
 syscall
 cmp rax,-4
 je write_all
 test rax,rax
 jle refuse
 add rsi,rax
 sub rdx,rax
 jmp write_all
done:
 ret
.section .bss
.align 16
input: .skip 33825
.align 8
reduced: .skip 33792
pivots: .skip 1024
comb: .skip 2048
certificate: .skip 24
packet: .skip 524352
.section .note.GNU-stack,"",@progbits
