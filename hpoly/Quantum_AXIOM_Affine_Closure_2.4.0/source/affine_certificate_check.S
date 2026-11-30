/* Independent native checker. Input: original AXAF descriptor concatenated
 * with either AXUNSAT certificate or original AXQO deterministic readout.
 * Does not link or call the affine solver or packet compiler. */
.intel_syntax noprefix
.section .text
.global _start
_start:
 lea r12,[rip+data]
 xor r13d,r13d
read:
 xor eax,eax
 xor edi,edi
 lea rsi,[r12+r13]
 mov edx,37985
 sub rdx,r13
 syscall
 cmp rax,-4
 je read
 test rax,rax
 js fail
 jz parse
 add r13,rax
 cmp r13,37984
 ja fail
 jmp read
parse:
 cmp r13,56
 jb fail
 movabs rax,0x0030333246415841
 cmp [r12],rax
 jne fail
 mov r14,[r12+8]
 mov r15,[r12+16]
 cmp r14,1
 jb fail
 cmp r14,2047
 ja fail
 cmp r15,128
 ja fail
 cmp QWORD PTR [r12+24],0
 jne fail
 imul rbx,r15,264
 add rbx,32
 cmp r13,rbx
 jbe fail
 # Validate every row in the original descriptor, independent of certificate.
 xor r8d,r8d
rows:
 cmp r8,r15
 jae suffix
 imul r9,r8,264
 lea r10,[r12+r9+32]
 cmp QWORD PTR [r10+256],1
 ja fail
 mov rcx,r14
 mov rax,-1
 shl rax,cl
 shr rcx,6
 mov rdx,[r10+rcx*8]
 test rdx,rax
 jnz fail
 inc rcx
padding:
 cmp rcx,32
 jae nextrow
 cmp QWORD PTR [r10+rcx*8],0
 jne fail
 inc rcx
 jmp padding
nextrow:
 inc r8
 jmp rows
suffix:
 lea r11,[r12+rbx]
 sub r13,rbx
 movabs rax,0x005441534e555841
 cmp [r11],rax
 je unsat
 mov rax,55183070550081
 cmp [r11],rax
 jne fail
 # AXQO deterministic parity record checking
 cmp r13,64
 jb fail
 cmp QWORD PTR [r11+8],2
 jne fail
 lea rax,[r14+1]
 cmp [r11+16],rax
 jne fail
 cmp [r11+32],r15
 jne fail
 mov rax,r15
 shl rax,5
 add rax,64
 cmp rax,r13
 jne fail
 xor r8d,r8d
events:
 cmp r8,r15
 jae pass
 mov r9,r8
 shl r9,5
 lea r10,[r11+r9+64]
 cmp QWORD PTR [r10+24],1
 jne fail
 cmp [r10+8],r14
 jne fail
 imul rax,r8,264
 mov rdx,[r12+rax+288]
 cmp [r10+16],rdx
 jne fail
 inc r8
 jmp events
unsat:
 cmp r13,24
 jne fail
 mov rax,[r11+8]
 or rax,[r11+16]
 jz fail
 xor r8d,r8d
combloop:
 cmp r8,128
 jae checkzero
 mov rax,r8
 shr rax,6
 mov rcx,r8
 and rcx,63
 mov rdx,[r11+rax*8+8]
 bt rdx,rcx
 jnc combnext
 cmp r8,r15
 jae fail
 imul rax,r8,264
 lea r10,[r12+rax+32]
 lea r9,[rip+accum]
 xor ecx,ecx
xloop:
 mov rax,[r10+rcx*8]
 xor [r9+rcx*8],rax
 inc rcx
 cmp rcx,33
 jb xloop
combnext:
 inc r8
 jmp combloop
checkzero:
 lea r9,[rip+accum]
 xor ecx,ecx
zero:
 cmp QWORD PTR [r9+rcx*8],0
 jne fail
 inc rcx
 cmp rcx,32
 jb zero
 cmp QWORD PTR [r9+256],1
 jne fail
pass:
 mov eax,1
 mov edi,1
 lea rsi,[rip+message]
 mov edx,11
 syscall
 xor edi,edi
 jmp exit
fail:
 mov edi,65
exit:
 mov eax,60
 syscall
.section .rodata
message: .ascii "AXCHECK OK\n"
.bss
.align 16
data: .skip 37985
.align 8
accum: .skip 264
.section .note.GNU-stack,"",@progbits
