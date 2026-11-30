.intel_syntax noprefix
.section .text
.global _start
.extern qax_misa_route,qax_crc16
_start:
 and rsp,-16
 lea rdi,[rip+str0]
 mov esi,448
 mov eax,83
 syscall
 test rax,rax
 jne fail
 lea rsi,[rip+str1]
 mov edx,38
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,5
 mov edx,0
 mov ecx,1
 call qax_misa_route
 cmp rax,1
 jne fail
 mov edi,1
 mov esi,2048
 mov edx,1
 mov ecx,0
 call qax_misa_route
 cmp rax,2
 jne fail
 lea rdi,[rip+argv0]
 lea rsi,[rip+str3]
 lea rdx,[rip+str4]
 call run
 lea rdi,[rip+argv1]
 lea rsi,[rip+str4]
 lea rdx,[rip+str6]
 call run
 lea rdi,[rip+argv2]
 lea rsi,[rip+str4]
 lea rdx,[rip+str8]
 call run
 lea rdi,[rip+argv3]
 lea rsi,[rip+str8]
 lea rdx,[rip+str10]
 call run
 lea rdi,[rip+str6]
 mov esi,0
 mov edx,24
 call get
 movzx eax,BYTE PTR [rip+small+16]
 cmp eax,1
 ja fail
 cmp al,BYTE PTR [rip+small+17]
 jne fail
 cmp al,BYTE PTR [rip+small+18]
 jne fail
 mov [rip+tap],rax
 lea rdi,[rip+small]
 mov esi,20
 call qax_crc16
 cmp ax,WORD PTR [rip+small+20]
 jne fail
 lea rsi,[rip+str11]
 mov edx,65
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,7
 mov edx,1
 mov ecx,0
 call qax_misa_route
 cmp rax,2
 jne fail
 cmp QWORD PTR [rip+tap],0
 jne cycle_one
 lea rdi,[rip+argv4]
 lea rsi,[rip+str13]
 lea rdx,[rip+str14]
 call run
 jmp cycle_done
cycle_one:
 lea rdi,[rip+argv4]
 lea rsi,[rip+str15]
 lea rdx,[rip+str14]
 call run
cycle_done:
 lea rdi,[rip+argv5]
 lea rsi,[rip+str14]
 lea rdx,[rip+str17]
 call run
 lea rdi,[rip+str17]
 mov esi,64
 mov edx,32
 call get
 cmp QWORD PTR [rip+small+8],6
 jne fail
 cmp QWORD PTR [rip+small+24],1
 jne fail
 mov rax,[rip+small+16]
 cmp rax,[rip+tap]
 jne fail
 mov [rip+cycle_bit],rax
 lea rsi,[rip+str18]
 mov edx,40
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,5
 mov edx,0
 mov ecx,0
 call qax_misa_route
 cmp rax,1
 jne fail
 cmp QWORD PTR [rip+cycle_bit],0
 jne parity_one
 lea rdi,[rip+argv6]
 xor rsi,rsi
 lea rdx,[rip+str20]
 call run
 jmp parity_done
parity_one:
 lea rdi,[rip+argv7]
 xor rsi,rsi
 lea rdx,[rip+str20]
 call run
parity_done:
 lea rdi,[rip+str20]
 mov esi,112
 mov edx,32
 call get
 mov rax,[rip+small]
 or rax,[rip+small+8]
 or rax,[rip+small+16]
 or rax,[rip+small+24]
 setne al
 movzx eax,al
 mov [rip+parity],rax
 cmp rax,[rip+tap]
 jne fail
 lea rdi,[rip+argv8]
 lea rsi,[rip+str20]
 lea rdx,[rip+str23]
 call run
 cmp QWORD PTR [rip+parity],0
 jne parity_replay_one
 lea rdi,[rip+argv6]
 xor rsi,rsi
 lea rdx,[rip+str24]
 call run
 jmp parity_replay_done
parity_replay_one:
 lea rdi,[rip+argv7]
 xor rsi,rsi
 lea rdx,[rip+str24]
 call run
parity_replay_done:
 lea rdi,[rip+str23]
 lea rsi,[rip+str24]
 lea rdx,[rip+str25]
 call join
 lea rdi,[rip+argv9]
 lea rsi,[rip+str25]
 lea rdx,[rip+str27]
 call run
 lea rsi,[rip+str28]
 mov edx,44
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,3
 mov edx,0
 mov ecx,1
 call qax_misa_route
 cmp rax,1
 jne fail
 cmp QWORD PTR [rip+parity],0
 jne teleport_one
 lea rdi,[rip+argv10]
 xor rsi,rsi
 lea rdx,[rip+str30]
 call run
 jmp teleport_done
teleport_one:
 lea rdi,[rip+argv11]
 xor rsi,rsi
 lea rdx,[rip+str30]
 call run
teleport_done:
 lea rdi,[rip+argv8]
 lea rsi,[rip+str30]
 lea rdx,[rip+str32]
 call run
 lea rdi,[rip+argv12]
 lea rsi,[rip+str32]
 lea rdx,[rip+str34]
 call run
 lea rdi,[rip+str30]
 mov esi,48
 mov edx,8
 call get
 mov rax,[rip+small]
 cmp rax,3
 ja fail
 mov [rip+bell],rax
 mov edi,3
 mov esi,56
 mov edx,3
 mov ecx,2
 call qax_misa_route
 cmp rax,5
 jne fail
 cmp QWORD PTR [rip+bell],0
 jne hidden_next0
 lea rdi,[rip+argv13]
 lea rsi,[rip+str36]
 lea rdx,[rip+str37]
 call run
 jmp hidden_done
hidden_next0:
 cmp QWORD PTR [rip+bell],1
 jne hidden_next1
 lea rdi,[rip+argv13]
 lea rsi,[rip+str38]
 lea rdx,[rip+str37]
 call run
 jmp hidden_done
hidden_next1:
 cmp QWORD PTR [rip+bell],2
 jne hidden_next2
 lea rdi,[rip+argv13]
 lea rsi,[rip+str39]
 lea rdx,[rip+str37]
 call run
 jmp hidden_done
hidden_next2:
 cmp QWORD PTR [rip+bell],3
 jne hidden_next3
 lea rdi,[rip+argv13]
 lea rsi,[rip+str40]
 lea rdx,[rip+str37]
 call run
 jmp hidden_done
hidden_next3:
 jmp fail
hidden_done:
 lea rdi,[rip+argv14]
 lea rsi,[rip+str37]
 lea rdx,[rip+str42]
 call run
 lea rdi,[rip+str42]
 mov esi,104
 mov edx,8
 call get
 mov rax,[rip+small]
 mov [rip+hidden],rax
 mov rdx,[rip+bell]
 add rdx,123456788
 cmp rax,rdx
 jne fail
 lea rsi,[rip+str43]
 mov edx,35
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,2
 mov edx,2
 mov ecx,0
 call qax_misa_route
 cmp rax,3
 jne fail
 cmp QWORD PTR [rip+tap],0
 jne phase_one
 lea rdi,[rip+argv15]
 lea rsi,[rip+str45]
 lea rdx,[rip+str46]
 call run
 jmp phase_done
phase_one:
 lea rdi,[rip+argv15]
 lea rsi,[rip+str47]
 lea rdx,[rip+str46]
 call run
phase_done:
 lea rdi,[rip+argv16]
 xor rsi,rsi
 lea rdx,[rip+str50]
 call run
 lea rdi,[rip+str51]
 lea rsi,[rip+str50]
 lea rdx,[rip+str52]
 call join
 lea rdi,[rip+argv17]
 lea rsi,[rip+str52]
 lea rdx,[rip+str54]
 call run
 lea rdi,[rip+str54]
 mov esi,24
 mov edx,8
 call get
 mov rax,[rip+small]
 cmp rax,[rip+tap]
 jne fail
 mov [rip+phase],rax
 mov edi,2
 mov esi,20
 mov edx,2
 mov ecx,0
 call qax_misa_route
 cmp rax,4
 jne fail
 cmp QWORD PTR [rip+phase],0
 jne iqft_one
 lea rdi,[rip+argv18]
 lea rsi,[rip+str56]
 lea rdx,[rip+str57]
 call run
 jmp iqft_done
iqft_one:
 lea rdi,[rip+argv18]
 lea rsi,[rip+str58]
 lea rdx,[rip+str57]
 call run
iqft_done:
 lea rdi,[rip+argv19]
 lea rsi,[rip+str57]
 lea rdx,[rip+str60]
 call run
 lea rdi,[rip+str60]
 mov esi,72
 mov edx,8
 call get
 mov rax,[rip+small]
 mov rdx,[rip+phase]
 shl rdx,18
 cmp rax,rdx
 jne fail
 mov [rip+peak],rax
 lea rsi,[rip+str61]
 mov edx,40
 mov edi,2
 mov eax,1
 syscall
 mov edi,4
 mov esi,3072
 mov edx,1
 mov ecx,0
 call qax_misa_route
 cmp rax,6
 jne fail
 cmp QWORD PTR [rip+phase],0
 jne plaquette_one
 lea rdi,[rip+argv20]
 lea rsi,[rip+str63]
 lea rdx,[rip+str64]
 call run
 jmp plaquette_done
plaquette_one:
 lea rdi,[rip+argv20]
 lea rsi,[rip+str65]
 lea rdx,[rip+str64]
 call run
plaquette_done:
 lea rdi,[rip+argv21]
 lea rsi,[rip+str64]
 lea rdx,[rip+str67]
 call run
 lea rdi,[rip+argv22]
 lea rsi,[rip+str67]
 lea rdx,[rip+str69]
 call run
 lea rdi,[rip+str64]
 lea rsi,[rip+str67]
 lea rdx,[rip+str70]
 call join
 lea rdi,[rip+argv23]
 lea rsi,[rip+str70]
 lea rdx,[rip+str72]
 call run
 lea rdi,[rip+argv21]
 lea rsi,[rip+str72]
 lea rdx,[rip+str73]
 call run
 lea rdi,[rip+str72]
 mov esi,1245288
 mov edx,8
 call get
 mov rax,[rip+small]
 cmp rax,2047
 ja fail
 mov [rip+site],rax
 lea rdi,[rip+str73]
 mov esi,65600
 mov edx,32768
 call get
 xor ecx,ecx
 xor edx,edx
 lea rsi,[rip+small]
count_residual:
 mov rax,[rsi+8]
 lea rdi,[rcx+2048]
 cmp rax,rdi
 jne fail
 mov rax,[rsi+16]
 cmp rax,1
 ja fail
 add rdx,rax
 cmp QWORD PTR [rsi+24],1
 jne fail
 add rsi,32
 inc ecx
 cmp ecx,1024
 jb count_residual
 mov [rip+residual],rdx
 lea rsi,[rip+str74]
 mov edx,64
 mov edi,2
 mov eax,1
 syscall
 mov edi,1
 mov esi,2048
 mov edx,1
 mov ecx,0
 call qax_misa_route
 cmp rax,2
 jne fail
 xor eax,eax
 cmp QWORD PTR [rip+site],0
 setne al
 mov [rip+site_class],rax
 cmp QWORD PTR [rip+site_class],0
 jne wide_one
 lea rdi,[rip+argv4]
 lea rsi,[rip+str75]
 lea rdx,[rip+str76]
 call run
 jmp wide_done
wide_one:
 lea rdi,[rip+argv4]
 lea rsi,[rip+str77]
 lea rdx,[rip+str76]
 call run
wide_done:
 lea rdi,[rip+argv5]
 lea rsi,[rip+str76]
 lea rdx,[rip+str78]
 call run
 lea rdi,[rip+str78]
 mov esi,2592
 mov edx,32
 call get
 cmp QWORD PTR [rip+small+8],2047
 jne fail
 cmp QWORD PTR [rip+small+24],1
 jne fail
 mov rax,[rip+small+16]
 cmp rax,[rip+site_class]
 jne fail
 mov [rip+wide_bit],rax
 lea rsi,[rip+str79]
 mov edx,53
 mov edi,2
 mov eax,1
 syscall
 mov rax,[rip+bell]
 mov rdx,rax
 shr rdx,1
 xor rax,rdx
 xor rax,[rip+hidden]
 xor rax,[rip+wide_bit]
 and eax,1
 mov [rip+next_mode],rax
 cmp QWORD PTR [rip+next_mode],0
 jne final_spin_one
 lea rdi,[rip+argv24]
 lea rsi,[rip+str81]
 lea rdx,[rip+str82]
 call run
 jmp final_spin_done
final_spin_one:
 lea rdi,[rip+argv24]
 lea rsi,[rip+str83]
 lea rdx,[rip+str82]
 call run
final_spin_done:
 lea rdi,[rip+argv25]
 lea rsi,[rip+str82]
 lea rdx,[rip+str85]
 call run
 lea rdi,[rip+argv26]
 lea rsi,[rip+str85]
 lea rdx,[rip+str87]
 call run
 lea rsi,[rip+str88]
 mov edx,68
 mov edi,2
 mov eax,1
 syscall
 mov eax,DWORD PTR [rip+wide_bit]
 mov [rip+vine_input],eax
 mov rax,[rip+bell]
 mov rdx,rax
 shr rdx,1
 xor rax,rdx
 xor rax,[rip+hidden]
 and eax,1
 mov [rip+vine_input+4],eax
 mov eax,DWORD PTR [rip+site]
 mov [rip+vine_input+8],eax
 mov eax,DWORD PTR [rip+residual]
 mov [rip+vine_input+12],eax
 lea rdi,[rip+str89]
 lea rsi,[rip+vine_input]
 mov edx,16
 call write_file
 lea rdi,[rip+argv27]
 lea rsi,[rip+str89]
 lea rdx,[rip+str91]
 call run
 lea rdi,[rip+argv28]
 xor rsi,rsi
 lea rdx,[rip+str95]
 call run
 lea rdi,[rip+str91]
 mov esi,0
 mov edx,12
 call get
 mov eax,DWORD PTR [rip+small]
 cmp rax,[rip+next_mode]
 jne fail
 cmp DWORD PTR [rip+small+4],1
 jne fail
 mov eax,DWORD PTR [rip+small+8]
 cmp rax,[rip+site]
 jne fail
 lea rsi,[rip+str96]
 mov edx,48
 mov edi,2
 mov eax,1
 syscall
 lea rdi,[rip+str97]
 xor rsi,rsi
 lea rdx,[rip+str98]
 call join
 lea rdi,[rip+str6]
 mov esi,0
 mov edx,24
 call get
 lea rdi,[rip+str98]
 mov eax,2
 mov esi,2
 xor edx,edx
 syscall
 test rax,rax
 js fail
 mov rdi,rax
 mov r12,rax
 mov eax,18
 lea rsi,[rip+small]
 mov edx,24
 mov r10d,4608
 syscall
 cmp rax,24
 jne fail
 mov rdi,r12
 mov eax,3
 syscall
 test rax,rax
 jne fail
 lea rdi,[rip+str99]
 lea rsi,[rip+tap]
 mov edx,72
 call write_file
 lea rsi,[rip+str100]
 mov edx,64
 mov edi,2
 mov eax,1
 syscall
 xor edi,edi
 mov eax,60
 syscall
fail:
 mov edi,65
 mov eax,60
 syscall

# rdi argv, rsi input pathname or zero, rdx output pathname
run:
 push r12
 push r13
 push r14
 push r15
 mov r12,rdi
 mov r13,rsi
 mov r14,rdx
 mov eax,57
 syscall
 test rax,rax
 js fail
 jz run_child
 mov r15,rax
wait_child:
 mov eax,61
 mov rdi,r15
 lea rsi,[rip+status]
 xor edx,edx
 xor r10d,r10d
 syscall
 cmp rax,-4
 je wait_child
 cmp rax,r15
 jne fail
 cmp DWORD PTR [rip+status],0
 jne fail
 pop r15
 pop r14
 pop r13
 pop r12
 ret
run_child:
 mov rdi,r13
 test rdi,rdi
 jnz child_in
 lea rdi,[rip+devnull]
child_in:
 xor esi,esi
 xor edx,edx
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov rdi,rax
 xor esi,esi
 mov eax,33
 syscall
 test rax,rax
 js fail
 # Open exclusive output; no overwrite.
 mov rdi,r14
 mov esi,193
 mov edx,384
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov rdi,rax
 mov esi,1
 mov eax,33
 syscall
 test rax,rax
 js fail
 mov rdi,[r12]
 mov rsi,r12
 lea rdx,[rip+envp]
 mov eax,59
 syscall
 jmp fail
# get(path,offset,count), bounded native pread with exact-length check.
get:
 push r12
 push r13
 push r14
 mov r12,rsi
 mov r13,rdx
 cmp r13,32768
 ja fail
 xor esi,esi
 xor edx,edx
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov r14,rax
 mov rdi,r14
 lea rsi,[rip+small]
 mov rdx,r13
 mov r10,r12
 mov eax,17
 syscall
 cmp rax,r13
 jne fail
 mov rdi,r14
 mov eax,3
 syscall
 test rax,rax
 jne fail
 pop r14
 pop r13
 pop r12
 ret
# join(first,second or null,out) ; full exact native copy.
join:
 push r12
 push r13
 push r14
 push r15
 mov r12,rdi
 mov r13,rsi
 mov rdi,rdx
 mov esi,193
 mov edx,384
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov r14,rax
 mov rdi,r12
 call copy_one
 test r13,r13
 jz joined
 mov rdi,r13
 call copy_one
joined:
 mov rdi,r14
 mov eax,3
 syscall
 test rax,rax
 jne fail
 pop r15
 pop r14
 pop r13
 pop r12
 ret
copy_one:
 xor esi,esi
 xor edx,edx
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov r15,rax
copy_next:
 mov eax,0
 mov rdi,r15
 lea rsi,[rip+small]
 mov edx,32768
 syscall
 cmp rax,-4
 je copy_next
 test rax,rax
 js fail
 jz copied
 mov rdx,rax
 lea rsi,[rip+small]
 mov rdi,r14
 call write_all
 jmp copy_next
copied:
 mov rdi,r15
 mov eax,3
 syscall
 test rax,rax
 jne fail
 ret
# write_file(path, buffer, count)
write_file:
 push r12
 push r13
 push r14
 mov r12,rsi
 mov r13,rdx
 mov esi,193
 mov edx,384
 mov eax,2
 syscall
 test rax,rax
 js fail
 mov r14,rax
 mov rdi,r14
 mov rsi,r12
 mov rdx,r13
 call write_all
 mov rdi,r14
 mov eax,3
 syscall
 test rax,rax
 jne fail
 pop r14
 pop r13
 pop r12
 ret
write_all:
 test rdx,rdx
 jz wrote
 mov eax,1
 syscall
 cmp rax,-4
 je write_all
 test rax,rax
 jle fail
 add rsi,rax
 sub rdx,rax
 jmp write_all
wrote:
 ret
.section .rodata
devnull: .asciz "/dev/null"
.align 8
envp: .quad 0

str0: .asciz "canonical_studio/session_live"
str1: .asciz "AXIOM native session: measured hybrid\n"
str2: .asciz "canonical_studio/bin/hybrid_hardened.x86_64"
.align 8
argv0: .quad str2,0
str3: .asciz "unified_machine/machine/inputs/spin_2048.axqs"
str4: .asciz "canonical_studio/session_live/source.qfm"
str5: .asciz "unified_machine/machine/bridges/qfm_to_qfcp.x86_64"
.align 8
argv1: .quad str5,0
str6: .asciz "canonical_studio/session_live/taps.qfcp"
str7: .asciz "unified_machine/machine/bridges/qfm_to_spin.x86_64"
.align 8
argv2: .quad str7,0
str8: .asciz "canonical_studio/session_live/direct_spin.axqo"
str9: .asciz "unified_machine/studio/ring_renderer.x86_64"
.align 8
argv3: .quad str9,0
str10: .asciz "canonical_studio/session_live/native_ring.ppm"
str11: .asciz "MISA affine cycle synthesis and actual native state construction\n"
str12: .asciz "canonical_studio/affine/bin/affine_bridge.x86_64"
.align 8
argv4: .quad str12,0
str13: .asciz "canonical_studio/affine/inputs/live_cyclic_0.axaf"
str14: .asciz "canonical_studio/session_live/cycle.axqs"
str15: .asciz "canonical_studio/affine/inputs/live_cyclic_1.axaf"
str16: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/quantum-tableau-optin"
.align 8
argv5: .quad str16,0
str17: .asciz "canonical_studio/session_live/cycle.axqo"
str18: .asciz "AXIOM exact nonlocal parity and journal\n"
str19: .asciz "canonical_studio/bin/parity_0.x86_64"
.align 8
argv6: .quad str19,0
str20: .asciz "canonical_studio/session_live/parity.qfr"
str21: .asciz "canonical_studio/bin/parity_1.x86_64"
.align 8
argv7: .quad str21,0
str22: .asciz "platforms/AXIOM_RECOVERY_SUPPLEMENT/QWATCH_RECOVERED_INPUTS_FROM_QFABRIC_033/qfabric/qjournal/qualification/qjournal_seal.x86_64"
.align 8
argv8: .quad str22,0
str23: .asciz "canonical_studio/session_live/parity.qj"
str24: .asciz "canonical_studio/session_live/parity_replay.qfr"
str25: .asciz "canonical_studio/session_live/parity_replay.stream"
str26: .asciz "platforms/AXIOM_RECOVERY_SUPPLEMENT/QWATCH_RECOVERED_INPUTS_FROM_QFABRIC_033/qfabric/qjournal/qualification/qjournal_replay.x86_64"
.align 8
argv9: .quad str26,0
str27: .asciz "canonical_studio/session_live/parity_replay.receipt"
str28: .asciz "AXIOM native teleportation and hidden shift\n"
str29: .asciz "canonical_studio/bin/teleport_phase_0.x86_64"
.align 8
argv10: .quad str29,0
str30: .asciz "canonical_studio/session_live/teleport.qfr"
str31: .asciz "canonical_studio/bin/teleport_phase_1.x86_64"
.align 8
argv11: .quad str31,0
str32: .asciz "canonical_studio/session_live/teleport.qj"
str33: .asciz "platforms/AXIOM_RECOVERY_SUPPLEMENT/QWATCH_RECOVERED_INPUTS_FROM_QFABRIC_033/qfabric/qjournal/qualification/qstudio_trace_inspector.x86_64"
.align 8
argv12: .quad str33,0
str34: .asciz "canonical_studio/session_live/teleport.trace"
str35: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/hidden-shift-emitter"
.align 8
argv13: .quad str35,0
str36: .asciz "canonical_studio/inputs/hidden_0.txt"
str37: .asciz "canonical_studio/session_live/hidden.axqp"
str38: .asciz "canonical_studio/inputs/hidden_1.txt"
str39: .asciz "canonical_studio/inputs/hidden_2.txt"
str40: .asciz "canonical_studio/inputs/hidden_3.txt"
str41: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/hidden-shift-executor"
.align 8
argv14: .quad str41,0
str42: .asciz "canonical_studio/session_live/hidden.result"
str43: .asciz "QVU native phase and 20-qubit IQFT\n"
str44: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/build/r3/axqirc.x86_64"
.align 8
argv15: .quad str44,0
str45: .asciz "canonical_studio/inputs/phase_0.axqir"
str46: .asciz "canonical_studio/session_live/phase.qvb"
str47: .asciz "canonical_studio/inputs/phase_1.axqir"
str48: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/engine/native/dense/bin/native_q_execute"
str49: .asciz "--trace"
.align 8
argv16: .quad str48,str46,str49,0
str50: .asciz "canonical_studio/session_live/qvu_trace.log"
str51: .asciz "canonical_studio/inputs/phase_prefix.txt"
str52: .asciz "canonical_studio/session_live/phase.stream"
str53: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/resonance-trace"
.align 8
argv17: .quad str53,0
str54: .asciz "canonical_studio/session_live/native_period.axrs"
str55: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/resonance-iqft-emitter"
.align 8
argv18: .quad str55,0
str56: .asciz "canonical_studio/inputs/iqft_0.txt"
str57: .asciz "canonical_studio/session_live/iqft.axiqft"
str58: .asciz "canonical_studio/inputs/iqft_1.txt"
str59: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/resonance-iqft-fft"
.align 8
argv19: .quad str59,0
str60: .asciz "canonical_studio/session_live/iqft.result"
str61: .asciz "QFabric native cellular syndrome repair\n"
str62: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-plaquette-emitter"
.align 8
argv20: .quad str62,0
str63: .asciz "canonical_studio/inputs/plaquette_0.txt"
str64: .asciz "canonical_studio/session_live/plaquette.axqs"
str65: .asciz "canonical_studio/inputs/plaquette_1.txt"
str66: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-plaquette-tableau"
.align 8
argv21: .quad str66,0
str67: .asciz "canonical_studio/session_live/plaquette.axqo"
str68: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-plaquette-render"
.align 8
argv22: .quad str68,0
str69: .asciz "canonical_studio/session_live/plaquette.ppm"
str70: .asciz "canonical_studio/session_live/cellular.stream"
str71: .asciz "canonical_studio/bin/cellular_repair.x86_64"
.align 8
argv23: .quad str71,0
str72: .asciz "canonical_studio/session_live/repair.axqs"
str73: .asciz "canonical_studio/session_live/repair.axqo"
str74: .asciz "MISA wide affine coherent synthesis driven by the repaired site\n"
str75: .asciz "canonical_studio/affine/inputs/live_wide_0.axaf"
str76: .asciz "canonical_studio/session_live/wide.axqs"
str77: .asciz "canonical_studio/affine/inputs/live_wide_1.axaf"
str78: .asciz "canonical_studio/session_live/wide.axqo"
str79: .asciz "Quantum AXIOM native controller: next spin selection\n"
str80: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-emitter"
.align 8
argv24: .quad str80,0
str81: .asciz "canonical_studio/inputs/spin_0.txt"
str82: .asciz "canonical_studio/session_live/next_spin.axqs"
str83: .asciz "canonical_studio/inputs/spin_1.txt"
str84: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-tableau"
.align 8
argv25: .quad str84,0
str85: .asciz "canonical_studio/session_live/next_spin.axqo"
str86: .asciz "engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/spin-render"
.align 8
argv26: .quad str86,0
str87: .asciz "canonical_studio/session_live/next_spin.ppm"
str88: .asciz "Vine hardware event transport: signed graph and persistent snapshot\n"
str89: .asciz "canonical_studio/session_live/vine_input.bin"
str90: .asciz "canonical_studio/bin/vine_studio.x86_64"
.align 8
argv27: .quad str90,0
str91: .asciz "canonical_studio/session_live/vine_output.bin"
str92: .asciz "platforms/AXIOM_MASTER_R02_ADDENDUM/02_VINE_VM_V2_1_FULL_TREE/02_VINE_VM_V2_1/NS_VINE_LIVE_VM/BIN/vinevm"
str93: .asciz "inspect"
str94: .asciz "canonical_studio/session_live/vine_state.bin"
.align 8
argv28: .quad str92,str93,str94,0
str95: .asciz "canonical_studio/session_live/vine_inspect.log"
str96: .asciz "HyperTP original read-only BIOS capsule carrier\n"
str97: .asciz "platforms/AXIOM_MASTER_R02_ADDENDUM/01_ORIGINAL_R02_SOURCE_AND_BOOT/QUANTUM_AXIOM_HYPERTP_NATIVE_CONTROL_R02_20261116/VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img"
str98: .asciz "canonical_studio/session_live/HyperTP_readonly.img"
str99: .asciz "canonical_studio/session_live/session.receipt"
str100: .asciz "AXIOM STUDIO completed: measured, repaired, persisted, rendered\n"
.section .bss
.align 16
small: .skip 32768
status: .skip 8
vine_input: .skip 16
.align 8
tap: .skip 8
parity: .skip 8
bell: .skip 8
hidden: .skip 8
phase: .skip 8
peak: .skip 8
site: .skip 8
residual: .skip 8
next_mode: .skip 8
cycle_bit: .skip 8
site_class: .skip 8
wide_bit: .skip 8
.section .note.GNU-stack,"",@progbits
