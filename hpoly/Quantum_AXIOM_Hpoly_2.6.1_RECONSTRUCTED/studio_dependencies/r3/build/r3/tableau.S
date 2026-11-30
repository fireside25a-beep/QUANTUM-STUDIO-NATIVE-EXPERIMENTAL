.intel_syntax noprefix
.global _start
.section .text
_start:
 xor r12,r12
.read:
 xor eax,eax
 xor edi,edi
 lea rsi,[rip+input]
 add rsi,r12
 mov edx,131137
 sub rdx,r12
 syscall
 cmp rax,-4
 je .read
 test rax,rax
 js refuse
 jz .read_done
 add r12,rax
 cmp r12,131136
 ja refuse
 jmp .read
.read_done:
 cmp r12,96
 jb refuse
 lea rbx,[rip+input]
 movabs rax,0x0031304254515841
 cmp [rbx],rax
 jne refuse
 cmp qword ptr [rbx+8],1
 jne refuse
 cmp qword ptr [rbx+48],0
 jne refuse
 mov rax,[rbx+16]
 test rax,rax
 jz refuse
 cmp rax,16384
 ja refuse
 mov [rip+nqubits],rax
 mov rax,[rbx+24]
 test rax,rax
 jz refuse
 cmp rax,16384
 ja refuse
 mov [rip+ncbits],rax
 add rax,63
 shr rax,6
 shl rax,3
 mov [rip+class_bytes],rax
 mov rax,[rbx+32]
 test rax,rax
 jz refuse
 cmp rax,4096
 ja refuse
 mov [rip+nops],rax
 shl rax,5
 add rax,64
 cmp rax,r12
 jne refuse
 lea rsi,[rbx+64]
 mov rcx,r12
 sub rcx,64
 movabs rax,0xcbf29ce484222325
 movabs r8,0x100000001b3
.hash:
 movzx edx,byte ptr [rsi]
 xor rax,rdx
 imul rax,r8
 inc rsi
 dec rcx
 jnz .hash
 cmp rax,[rbx+56]
 jne refuse
 lea r15,[rbx+64]
 xor r14,r14
.validate:
 mov r8,[r15]
 mov r9,[r15+8]
 mov r10,[r15+16]
 mov r11,[r15+24]
 cmp r8,12
 je .barrier
 cmp r9,[rip+nqubits]
 jae refuse
 cmp r8,4
 je .pair
 cmp r8,10
 je .measure
 cmp r8,11
 je .reset
 cmp r8,13
 je .conditional
 cmp r8,14
 je .conditional
 cmp r8,1
 jb refuse
 cmp r8,7
 ja refuse
 or r10,r11
 jnz refuse
 jmp .valid
.pair:
 cmp r10,[rip+nqubits]
 jae refuse
 cmp r9,r10
 je refuse
 test r11,r11
 jnz refuse
 jmp .valid
.measure:
 cmp r10,[rip+ncbits]
 jae refuse
 jmp .draw
.reset:
 test r10,r10
 jnz refuse
.draw:
 cmp r11,2
 ja refuse
 jmp .valid
.conditional:
 cmp r10,[rip+ncbits]
 jae refuse
 cmp r11,1
 jb refuse
 cmp r11,7
 ja refuse
 cmp r11,4
 je refuse
 jmp .valid
.barrier:
 or r9,r10
 or r9,r11
 jnz refuse
.valid:
 add r15,32
 inc r14
 cmp r14,[rip+nops]
 jb .validate
 # Allocate (2N + 1) rows, including a scratch row. Each holds X,Z,phase.
 mov rax,[rip+nqubits]
 add rax,63
 shr rax,6
 mov [rip+words],rax
 shl rax,3
 mov [rip+plane_bytes],rax
 shl rax,1
 mov [rip+phase_offset],rax
 add rax,8
 mov [rip+stride],rax
 mov rsi,[rip+nqubits]
 shl rsi,1
 inc rsi
 imul rsi,rax
 mov [rip+allocated_bytes],rsi
 xor edi,edi
 mov edx,3
 mov r10d,0x22
 mov r8,-1
 xor r9d,r9d
 mov eax,9
 syscall
 cmp rax,-4095
 jae refuse
 mov [rip+table],rax
 mov rdx,[rip+nqubits]
 imul rdx,[rip+stride]
 lea rdi,[rax+rdx]
 add rdx,rdx
 add rdx,rax
 mov [rip+scratch],rdx
 xor r8,r8
 mov rsi,rax
.initial:
 mov rcx,r8
 and ecx,63
 mov rax,1
 shl rax,cl
 mov rdx,r8
 shr rdx,6
 shl rdx,3
 mov [rsi+rdx],rax
 add rdx,[rip+plane_bytes]
 mov [rdi+rdx],rax
 add rsi,[rip+stride]
 add rdi,[rip+stride]
 inc r8
 cmp r8,[rip+nqubits]
 jb .initial
 lea r15,[rip+input+64]
 xor r14,r14
.execute:
 mov [rip+pc],r14
 mov [rip+instruction],r15
 mov r8,[r15]
 mov r9,[r15+8]
 mov r10,[r15+16]
 cmp r8,12
 je .next
 cmp r8,10
 je .observe
 cmp r8,11
 je .observe
 cmp r8,13
 jae .branch
 call apply_gate
 jmp .next
.branch:
 mov rax,r10
 shr rax,6
 lea rsi,[rip+classical]
 mov rdx,[rsi+rax*8]
 mov rcx,r10
 and ecx,63
 shr rdx,cl
 and edx,1
 cmp r8,13
 je .if_one
 xor edx,1
.if_one:
 test edx,edx
 jz .next
 mov r8,[r15+24]
 call apply_gate
 jmp .next
.observe:
 mov [rip+measured_q],r9
 mov rax,[r15+24]
 mov [rip+draw_mode],rax
 cmp rax,2
 jne .draw_ready
 # getrandom is a genuine local entropy request; no external service.
.entropy:
 mov eax,318
 lea rdi,[rip+entropy_byte]
 mov esi,1
 xor edx,edx
 syscall
 cmp rax,-4
 je .entropy
 cmp rax,1
 jne entropy_failed
 movzx eax,byte ptr [rip+entropy_byte]
 and eax,1
.draw_ready:
 mov [rip+draw_bit],rax
 call measure_z
 mov [rip+outcome],rax
 mov r15,[rip+instruction]
 cmp qword ptr [r15],11
 je .reset_after
 mov rcx,[r15+16]
 mov rdx,rcx
 shr rdx,6
 and ecx,63
 mov r8,1
 shl r8,cl
 lea rdi,[rip+classical]
 mov r9,r8
 not r9
 and [rdi+rdx*8],r9
 test eax,eax
 jz .record
 or [rdi+rdx*8],r8
 jmp .record
.reset_after:
 test eax,eax
 jz .record
 mov r8,5
 mov r9,[rip+measured_q]
 call apply_gate
.record:
 mov rax,[rip+observations]
 imul rax,48
 lea rdi,[rip+events]
 add rdi,rax
 mov rax,[rip+pc]
 mov [rdi],rax
 mov rax,[rip+measured_q]
 mov [rdi+8],rax
 mov rax,[rip+outcome]
 mov [rdi+16],rax
 mov rax,[rip+draw_bit]
 mov [rdi+24],rax
 mov rax,[rip+draw_mode]
 mov [rdi+32],rax
 mov rax,[rip+random_branch]
 mov [rdi+40],rax
 inc qword ptr [rip+observations]
.next:
 mov r14,[rip+pc]
 mov r15,[rip+instruction]
 inc r14
 add r15,32
 cmp r14,[rip+nops]
 jb .execute
 lea rdi,[rip+header]
 movabs rax,0x0031305354515841
 mov [rdi],rax
 mov qword ptr [rdi+8],1
 mov rax,[rip+nqubits]
 mov [rdi+16],rax
 shl rax,1
 mov [rdi+32],rax
 imul rax,[rip+stride]
 mov [rdi+56],rax
 mov rax,[rip+ncbits]
 mov [rdi+24],rax
 mov rax,[rip+words]
 mov [rdi+40],rax
 mov rax,[rip+observations]
 mov [rdi+48],rax
 lea rsi,[rip+header]
 mov edx,64
 call write_all
 lea rsi,[rip+classical]
 mov rdx,[rip+class_bytes]
 call write_all
 mov rsi,[rip+table]
 mov rdx,[rip+header+56]
 call write_all
 lea rsi,[rip+events]
 mov rdx,[rip+observations]
 imul rdx,48
 call write_all
 xor edi,edi
 mov eax,60
 syscall
write_all:
 test rdx,rdx
 jz .written
 mov r12,rsi
 mov r13,rdx
.writing:
 mov eax,1
 mov edi,1
 mov rsi,r12
 mov rdx,r13
 syscall
 cmp rax,-4
 je .writing
 test rax,rax
 jle refuse
 add r12,rax
 sub r13,rax
 jnz .writing
.written:
 ret
entropy_failed:
 mov edi,66
 jmp exit_error
refuse:
 mov edi,65
exit_error:
 mov eax,60
 syscall
.section .bss
.balign 8
input: .skip 131137
.balign 8
nqubits: .skip 8
ncbits: .skip 8
class_bytes: .skip 8
nops: .skip 8
words: .skip 8
plane_bytes: .skip 8
phase_offset: .skip 8
stride: .skip 8
allocated_bytes: .skip 8
table: .skip 8
scratch: .skip 8
instruction: .skip 8
pc: .skip 8
measured_q: .skip 8
draw_bit: .skip 8
draw_mode: .skip 8
random_branch: .skip 8
outcome: .skip 8
observations: .skip 8
pivot: .skip 8
pivot_index: .skip 8
row_index: .skip 8
row_pointer: .skip 8
mask_a: .skip 8
offset_a: .skip 8
mask_b: .skip 8
offset_b: .skip 8
entropy_byte: .skip 8
header: .skip 64
classical: .skip 2048
events: .skip 196608
.section .note.GNU-stack,"",@progbits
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
.section .text
# Projective Z measurement. Incoming replay/fresh draw is separate from state.
measure_z:
 mov r9,[rip+measured_q]
 mov rcx,r9
 and ecx,63
 mov rax,1
 shl rax,cl
 mov [rip+mask_a],rax
 shr r9,6
 shl r9,3
 mov [rip+offset_a],r9
 mov r8,[rip+nqubits]
 mov rsi,r8
 imul rsi,[rip+stride]
 add rsi,[rip+table]
 mov rdx,[rip+scratch]
.find_pivot:
 mov rax,[rsi+r9]
 test rax,[rip+mask_a]
 jnz .random
 add rsi,[rip+stride]
 inc r8
 cmp rsi,rdx
 jb .find_pivot
 # Deterministic branch: construct the stabilizer product for Z_q.
 mov qword ptr [rip+random_branch],0
 mov rdi,[rip+scratch]
 mov rcx,[rip+stride]
 shr rcx,3
 xor eax,eax
 rep stosq
 mov qword ptr [rip+row_index],0
 mov rax,[rip+table]
 mov [rip+row_pointer],rax
.deterministic_row:
 mov rsi,[rip+row_pointer]
 mov r9,[rip+offset_a]
 mov rax,[rsi+r9]
 test rax,[rip+mask_a]
 jz .det_next
 mov rax,[rip+nqubits]
 imul rax,[rip+stride]
 add rsi,rax
 mov rdi,[rip+scratch]
 call row_multiply
.det_next:
 inc qword ptr [rip+row_index]
 mov rax,[rip+stride]
 add [rip+row_pointer],rax
 mov rax,[rip+row_index]
 cmp rax,[rip+nqubits]
 jb .deterministic_row
 mov rdi,[rip+scratch]
 mov rcx,[rip+phase_offset]
 mov rax,[rdi+rcx]
 shr rax,1
 and eax,1
 ret
.random:
 mov qword ptr [rip+random_branch],1
 mov [rip+pivot],rsi
 mov [rip+pivot_index],r8
 mov qword ptr [rip+row_index],0
 mov rax,[rip+table]
 mov [rip+row_pointer],rax
.eliminate:
 mov rdi,[rip+row_pointer]
 mov rsi,[rip+pivot]
 cmp rdi,rsi
 je .eliminate_next
 mov rax,[rip+row_index]
 add rax,[rip+nqubits]
 cmp rax,[rip+pivot_index]
 je .eliminate_next
 mov r9,[rip+offset_a]
 mov rax,[rdi+r9]
 test rax,[rip+mask_a]
 jz .eliminate_next
 call row_multiply
.eliminate_next:
 inc qword ptr [rip+row_index]
 mov rax,[rip+stride]
 add [rip+row_pointer],rax
 mov rax,[rip+row_pointer]
 cmp rax,[rip+scratch]
 jb .eliminate
 # Paired destabilizer receives the old stabilizer; replace pivot by ±Z_q.
 mov rsi,[rip+pivot]
 mov rax,[rip+nqubits]
 imul rax,[rip+stride]
 mov rdi,rsi
 sub rdi,rax
 mov rcx,[rip+stride]
 shr rcx,3
 rep movsq
 mov rdi,[rip+pivot]
 mov rcx,[rip+stride]
 shr rcx,3
 xor eax,eax
 rep stosq
 mov rdi,[rip+pivot]
 mov r9,[rip+offset_a]
 add r9,[rip+plane_bytes]
 mov rax,[rip+mask_a]
 mov [rdi+r9],rax
 mov rax,[rip+draw_bit]
 mov rcx,[rip+phase_offset]
 lea rdx,[rax+rax]
 mov [rdi+rcx],rdx
 ret
