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
