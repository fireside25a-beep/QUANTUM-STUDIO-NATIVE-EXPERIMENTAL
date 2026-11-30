/* Native x86-64 System V kernel. No C runtime, no solver or random calls.
 * uint64_t qax_counts(nodes, limbs, uint64_t edges[][2], uint64_t out[][limbs])
 * nodes 0 and 1 are false and true terminals. All other children precede parent.
 * Fixed-width little-endian integer arithmetic with explicit overflow refusal.
 */
.intel_syntax noprefix
.text
.global qax_counts
.type qax_counts,@function
qax_counts:
 push rbx
 push r12
 push r13
 push r14
 push r15
 cmp rdi,2
 jb .bad
 test rsi,rsi
 jz .bad
 mov r12,rdi
 mov r13,rsi
 mov r14,rdx
 mov r15,rcx
 mov rbx,rsi
 shl rbx,3
 jc .bad
 mov r8,rcx
 mov r9,rsi
 shl r9,1
 xor eax,eax
.zero:
 mov [r8],rax
 add r8,8
 dec r9
 jnz .zero
 mov qword ptr [r15+rbx],1
 mov r10,2
 lea r14,[r14+32]
 lea r15,[r15+rbx*2]
.loop:
 cmp r10,r12
 jae .ok
 mov rax,[r14]
 mov rdx,[r14+8]
 cmp rax,r10
 jae .bad
 cmp rdx,r10
 jae .bad
 /* Node output base = current output - index*stride. */
 mov r8,r10
 imul r8,rbx
 neg r8
 add r8,r15
 imul rax,rbx
 imul rdx,rbx
 add rax,r8
 add rdx,r8
 mov r9,r15
 mov r11,r13
 clc
.limb:
 mov rcx,[rax]
 adc rcx,[rdx]
 mov [r9],rcx
 lea rax,[rax+8]
 lea rdx,[rdx+8]
 lea r9,[r9+8]
 dec r11
 jnz .limb
 jc .overflow
 add r14,16
 add r15,rbx
 inc r10
 jmp .loop
.ok:
 xor eax,eax
 jmp .return
.bad:
 mov eax,65
 jmp .return
.overflow:
 mov eax,66
.return:
 pop r15
 pop r14
 pop r13
 pop r12
 pop rbx
 ret
.size qax_counts,.-qax_counts

/* uint64_t qax_xor_transition(nodes, edges, parent, bit, uint64_t *dst)
 * XOR the indexed child into dst; the same operation is its exact inverse.
 */
.global qax_xor_transition
.type qax_xor_transition,@function
qax_xor_transition:
 cmp rdx,2
 jb .transition_bad
 cmp rdx,rdi
 jae .transition_bad
 cmp rcx,1
 ja .transition_bad
 lea rax,[rdx*2]
 add rax,rcx
 mov rax,[rsi+rax*8]
 cmp rax,rdx
 jae .transition_bad
 xor [r8],rax
 xor eax,eax
 ret
.transition_bad:
 mov eax,65
 ret
.size qax_xor_transition,.-qax_xor_transition

/* uint64_t qax_gates(wires, nwires, ops, nops, reverse)
 * Array of 64-lane wire words; each record is (opcode, c1, c2, target).
 * 1 X, 2 CNOT, 3 CCNOT; unused controls must be zero.
 * Validate full packet before modifying any state. Every gate is involutive.
 */
.global qax_gates
.type qax_gates,@function
qax_gates:
 push rbx
 push r12
 push r13
 push r14
 push r15
 mov r12,rdi
 mov r13,rsi
 mov r14,rdx
 mov r15,rcx
 mov rbx,r8
 cmp rbx,1
 ja .gate_bad
 test r13,r13
 jz .gate_bad
 xor r10d,r10d
.validate:
 cmp r10,r15
 jae .execute
 mov r11,r10
 shl r11,5
 add r11,r14
 mov rax,[r11]
 mov rcx,[r11+8]
 mov rdx,[r11+16]
 mov r8,[r11+24]
 cmp r8,r13
 jae .gate_bad
 cmp rax,1
 je .valx
 cmp rax,2
 je .valc
 cmp rax,3
 jne .gate_bad
 cmp rdx,r13
 jae .gate_bad
 cmp rdx,r8
 je .gate_bad
 cmp rdx,rcx
 je .gate_bad
 jmp .valcontrol
.valx:
 test rcx,rcx
 jnz .gate_bad
 test rdx,rdx
 jnz .gate_bad
 jmp .nextval
.valc:
 test rdx,rdx
 jnz .gate_bad
.valcontrol:
 cmp rcx,r13
 jae .gate_bad
 cmp rcx,r8
 je .gate_bad
.nextval:
 inc r10
 jmp .validate
.execute:
 xor r10d,r10d
.exec_loop:
 cmp r10,r15
 jae .gate_ok
 mov r11,r10
 test rbx,rbx
 jz .address
 mov r11,r15
 dec r11
 sub r11,r10
.address:
 shl r11,5
 add r11,r14
 mov rax,[r11]
 mov rcx,[r11+8]
 mov rdx,[r11+16]
 mov r8,[r11+24]
 cmp rax,1
 je .x
 mov r9,[r12+rcx*8]
 cmp rax,2
 je .apply
 and r9,[r12+rdx*8]
 jmp .apply
.x:
 mov r9,-1
.apply:
 xor [r12+r8*8],r9
 inc r10
 jmp .exec_loop
.gate_bad:
 mov eax,65
 jmp .gate_return
.gate_ok:
 xor eax,eax
.gate_return:
 pop r15
 pop r14
 pop r13
 pop r12
 pop rbx
 ret
.size qax_gates,.-qax_gates
.section .note.GNU-stack,"",@progbits
.text
/* void qax_branch(double amplitude, double p0, double p1, double *out)
 * Native positive rotation of a fresh |0> branch. IEEE-754 binary64 replay,
 * independent exact rational certificate is generated separately. */
.global qax_branch
.type qax_branch,@function
qax_branch:
 sqrtsd xmm1,xmm1
 sqrtsd xmm2,xmm2
 mulsd xmm1,xmm0
 mulsd xmm2,xmm0
 movsd [rdi],xmm1
 movsd [rdi+8],xmm2
 ret
.size qax_branch,.-qax_branch
.text
/* uint64_t qax_frontier_step(limbs, state, hit, closing, after, result)
 * Active clause masks are multiword; state OR hit then test all closing
 * obligations and project to next active mask. No SAT calls.
 * 0=accepted, 1=dead branch. Output undefined on rejection.
 */
.global qax_frontier_step
.type qax_frontier_step,@function
qax_frontier_step:
 xor r10d,r10d
.Lfstep:
 cmp r10,rdi
 jae .Lfpass
 mov r11,[rsi+r10*8]
 or r11,[rdx+r10*8]
 mov rax,r11
 not rax
 test rax,[rcx+r10*8]
 jnz .Lfreject
 and r11,[r8+r10*8]
 mov [r9+r10*8],r11
 inc r10
 jmp .Lfstep
.Lfpass:
 xor eax,eax
 ret
.Lfreject:
 mov eax,1
 ret
.size qax_frontier_step,.-qax_frontier_step
