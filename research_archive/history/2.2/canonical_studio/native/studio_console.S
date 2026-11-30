.intel_syntax noprefix
.section .text
.global main
.extern puts, printf, getchar, fopen, fread, fclose, memcmp, system, fwrite, stdout
main:
 push rbp
 mov rbp,rsp
 push r12
 push r13
 push r14
 push r15
menu:
 lea rdi,[rip+prompt]
 call puts
 call getchar
 cmp eax,-1
 je finish
 cmp al,'q'
 je finish
 cmp al,'r'
 je run
 cmp al,'i'
 je info
 cmp al,'v'
 je ring
 cmp al,'p'
 je plaquette
 cmp al,'n'
 je next
 jmp menu
run:
 lea rdi,[rip+command]
 call system
 jmp menu
info:
 lea rdi,[rip+inspect]
 lea rsi,[rip+mode]
 call fopen
 test rax,rax
 jz missing
 mov r12,rax
 lea rdi,[rip+pixels]
 mov esi,1
 mov edx,4096
 mov rcx,r12
 call fread
 mov rdx,rax
 mov esi,1
 lea rdi,[rip+pixels]
 mov rcx,[rip+stdout]
 call fwrite
 mov rdi,r12
 call fclose
 jmp menu
ring:
 lea rdi,[rip+ringpath]
 jmp render
plaquette:
 lea rdi,[rip+plaqpath]
 jmp render
next:
 lea rdi,[rip+nextpath]
render:
 lea rsi,[rip+mode]
 call fopen
 test rax,rax
 jz missing
 mov r12,rax
 lea rdi,[rip+pixels]
 mov esi,1
 mov edx,6220817
 mov rcx,r12
 call fread
 mov r13,rax
 mov rdi,r12
 call fclose
 cmp r13,6220817
 jne missing
 lea rdi,[rip+pixels]
 lea rsi,[rip+header]
 mov edx,17
 call memcmp
 test eax,eax
 jne missing
 xor r14d,r14d
row:
 xor r15d,r15d
col:
 imul rax,r14,172800
 imul rcx,r15,90
 add rax,rcx
 lea rcx,[rip+pixels+17]
 add rcx,rax
 movzx esi,BYTE PTR [rcx]
 movzx edx,BYTE PTR [rcx+1]
 movzx ecx,BYTE PTR [rcx+2]
 lea rdi,[rip+color]
 xor eax,eax
 call printf
 inc r15
 cmp r15,64
 jb col
 lea rdi,[rip+reset]
 call puts
 inc r14
 cmp r14,36
 jb row
 jmp menu
missing:
 lea rdi,[rip+error]
 call puts
 jmp menu
finish:
 xor eax,eax
 pop r15
 pop r14
 pop r13
 pop r12
 pop rbp
 ret
.section .rodata
prompt: .asciz "Quantum AXIOM Studio | r: run fresh session | i: graph state | v: ring | p: plaquette | n: next spin | q: quit"
error: .asciz "Session artifact unavailable or invalid. No data modified."
command: .asciz "./canonical_studio/bin/studio_session.x86_64"
inspect: .asciz "canonical_studio/session_live/vine_inspect.log"
ringpath: .asciz "canonical_studio/session_live/native_ring.ppm"
plaqpath: .asciz "canonical_studio/session_live/plaquette.ppm"
nextpath: .asciz "canonical_studio/session_live/next_spin.ppm"
mode: .asciz "rb"
header: .ascii "P6\n1920 1080\n255\n"
color: .asciz "\033[48;2;%u;%u;%um "
reset: .asciz "\033[0m"
.bss
.align 16
pixels: .space 6220817
.section .note.GNU-stack,"",@progbits
