.section .text
# R8 gate, R9 first site, R10 second site. Clobbers general registers.
apply_gate:
 mov rcx,r9
 and ecx,63
 mov rax,1
 shl rax,cl
 mov [rip+mask_a],rax
 shr r9,6
 shl r9,3
 mov [rip+offset_a],r9
 mov rcx,r10
 and ecx,63
 mov rax,1
 shl rax,cl
 mov [rip+mask_b],rax
 shr r10,6
 shl r10,3
 mov [rip+offset_b],r10
 mov r14,[rip+table]
 mov r15,[rip+scratch]
.gate_row:
 mov rdi,[rip+offset_a]
 mov rsi,[rip+plane_bytes]
 add rsi,rdi
 mov rax,[r14+rdi]
 mov rdx,[r14+rsi]
 and rax,[rip+mask_a]
 and rdx,[rip+mask_a]
 mov r11,[rip+phase_offset]
 cmp r8,1
 je .h
 cmp r8,2
 je .s
 cmp r8,3
 je .sdg
 cmp r8,4
 je .cx
 cmp r8,5
 je .x
 cmp r8,6
 je .y
 # Z conjugation changes sign iff the row has X at the site.
 test rax,rax
 jnz .negate
 jmp .gate_next
.x:
 test rdx,rdx
 jnz .negate
 jmp .gate_next
.y:
 xor rax,rdx
 jnz .negate
 jmp .gate_next
.h:
 test rax,rax
 jz .h_swap
 test rdx,rdx
 jz .h_swap
 add qword ptr [r14+r11],2
.h_swap:
 xor rax,rdx
 jz .gate_next
 mov rax,[rip+mask_a]
 xor [r14+rdi],rax
 xor [r14+rsi],rax
 jmp .gate_next
.s:
 test rax,rax
 jz .gate_next
 inc qword ptr [r14+r11]
 xor [r14+rsi],rax
 jmp .gate_next
.sdg:
 test rax,rax
 jz .gate_next
 add qword ptr [r14+r11],3
 xor [r14+rsi],rax
 jmp .gate_next
.cx:
 mov rdi,[rip+offset_b]
 test rax,rax
 jz .cx_z
 mov rcx,[rip+mask_b]
 xor [r14+rdi],rcx
.cx_z:
 add rdi,[rip+plane_bytes]
 mov rax,[r14+rdi]
 and rax,[rip+mask_b]
 jz .gate_next
 mov rcx,[rip+mask_a]
 xor [r14+rsi],rcx
 jmp .gate_next
.negate:
 add qword ptr [r14+r11],2
.gate_next:
 and qword ptr [r14+r11],3
 add r14,[rip+stride]
 cmp r14,r15
 jb .gate_row
 ret
# Row multiplication: dst <- dst * src in ordered i^phase X^x Z^z form.
# RDI dst, RSI src. Phase includes 2 parity(dst.Z & src.X).
row_multiply:
 mov rdx,[rip+phase_offset]
 mov r11,[rdi+rdx]
 add r11,[rsi+rdx]
 xor ecx,ecx
 mov r8,[rip+plane_bytes]
.row_word:
 lea r9,[rdi+r8]
 lea r10,[rsi+r8]
 mov rax,[r9+rcx*8]
 and rax,[rsi+rcx*8]
 mov rdx,rax
 shr rdx,32
 xor rax,rdx
 mov rdx,rax
 shr rdx,16
 xor rax,rdx
 mov rdx,rax
 shr rdx,8
 xor rax,rdx
 mov rdx,rax
 shr rdx,4
 xor rax,rdx
 mov rdx,rax
 shr rdx,2
 xor rax,rdx
 mov rdx,rax
 shr rdx,1
 xor rax,rdx
 and eax,1
 shl eax,1
 add r11,rax
 mov rax,[rsi+rcx*8]
 xor [rdi+rcx*8],rax
 mov rax,[r10+rcx*8]
 xor [r9+rcx*8],rax
 inc rcx
 cmp rcx,[rip+words]
 jb .row_word
 mov rdx,[rip+phase_offset]
 and r11d,3
 mov [rdi+rdx],r11
 ret
