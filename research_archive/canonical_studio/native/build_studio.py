"""Build native Studio controller. This generator only assembles code/data.
The generated ELF performs every route, launch, file transfer and decision."""
from pathlib import Path
import struct,sys,subprocess,json
N=Path(sys.argv[1]).resolve()
B='engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/'
QW='platforms/AXIOM_RECOVERY_SUPPLEMENT/QWATCH_RECOVERED_INPUTS_FROM_QFABRIC_033/qfabric/qjournal/qualification/'
V='platforms/AXIOM_MASTER_R02_ADDENDUM/02_VINE_VM_V2_1_FULL_TREE/02_VINE_VM_V2_1/NS_VINE_LIVE_VM/'
H='platforms/AXIOM_MASTER_R02_ADDENDUM/01_ORIGINAL_R02_SOURCE_AND_BOOT/QUANTUM_AXIOM_HYPERTP_NATIVE_CONTROL_R02_20261116/'
U='unified_machine/'
C='canonical_studio/';O=C+'session_live/'
D=C+'inputs/'
for b in (0,1):
 prefix='AXQIR 1 DENSE 2 2 0\n'+('X 1 0 0\n' if b else '')
 prefix+='H 0 0 0\nCZ 0 1 0\nH 0 0 0\nMEASURE 0 0 0\nIF1 1 0 2\nMEASURE 1 1 0\nEND\n'
 (N/'inputs'/f'phase_{b}.axqir').write_text(prefix)
 (N/'inputs'/f'plaquette_{b}.txt').write_text(f'SPINPLA {2047 if b else 0} 1 1024\n')
 (N/'inputs'/f'iqft_{b}.txt').write_text(f'IQFT 20 3 {b*262144} 0\n')
 (N/'inputs'/f'spin_{b}.txt').write_text(f'SPIN {b+1} 0\n')
for b in range(4):(N/'inputs'/f'hidden_{b}.txt').write_text(f'AXHS 1 56 {123456788+b} 268435455 67108863\n')
(N/'inputs/phase_prefix.txt').write_text('PHASE 2 32\n')
asm=['.intel_syntax noprefix','.section .text','.global _start','.extern qax_misa_route,qax_crc16','_start:',' and rsp,-16']
data=[];strings={};av={}
def st(s):
 if s not in strings:
  k=f'str{len(strings)}';strings[s]=k;data.append(f'{k}: .asciz {json.dumps(s)}')
 return strings[s]
def ptr(reg,s):
 if s is None:asm.append(f' xor {reg},{reg}')
 else:asm.append(f' lea {reg},[rip+{st(s)}]')
def emit(*x):asm.extend(x)
def argv(a):
 a=tuple(a)
 if a not in av:
  k=f'argv{len(av)}';av[a]=k;labs=[st(x) for x in a];data.append('.align 8\n'+k+': .quad '+','.join(labs+['0']))
 return av[a]
def run(a,i,o):
 emit(f' lea rdi,[rip+{argv(a)}]');ptr('rsi',i);ptr('rdx',o);emit(' call run')
def source(bin,inp,out):run([bin],inp,O+out)
def route(k,w,p,f,expected):
 emit(f' mov edi,{k}',f' mov esi,{w}',f' mov edx,{p}',f' mov ecx,{f}',' call qax_misa_route',f' cmp rax,{expected}',' jne fail')
def get(path,off,n):
 ptr('rdi',path);emit(f' mov esi,{off}',f' mov edx,{n}',' call get')
def join(a,b,o):
 ptr('rdi',a);ptr('rsi',b);ptr('rdx',o);emit(' call join')
def branch2(name,var,func):
 emit(f' cmp QWORD PTR [rip+{var}],0',f' jne {name}_one')
 func(0);emit(f' jmp {name}_done',f'{name}_one:');func(1);emit(f'{name}_done:')
def progress(s):
 ptr('rsi',s+'\n');emit(f' mov edx,{len(s)+1}',' mov edi,2',' mov eax,1',' syscall')
# Never overwrite output or follow a pre-existing session directory.
ptr('rdi',O.rstrip('/'));emit(' mov esi,448',' mov eax,83',' syscall',' test rax,rax',' jne fail')
progress('AXIOM native session: measured hybrid')
route(1,5,0,1,1);route(1,2048,1,0,2)
source(C+'bin/hybrid_hardened.x86_64',U+'machine/inputs/spin_2048.axqs','source.qfm')
source(U+'machine/bridges/qfm_to_qfcp.x86_64',O+'source.qfm','taps.qfcp')
source(U+'machine/bridges/qfm_to_spin.x86_64',O+'source.qfm','direct_spin.axqo')
source(U+'studio/ring_renderer.x86_64',O+'direct_spin.axqo','native_ring.ppm')
get(O+'taps.qfcp',0,24)
emit(' movzx eax,BYTE PTR [rip+small+16]',' cmp eax,1',' ja fail',' cmp al,BYTE PTR [rip+small+17]',' jne fail',' cmp al,BYTE PTR [rip+small+18]',' jne fail',' mov [rip+tap],rax',' lea rdi,[rip+small]',' mov esi,20',' call qax_crc16',' cmp ax,WORD PTR [rip+small+20]',' jne fail')
progress('MISA affine cycle synthesis and actual native state construction')
route(1,7,1,0,2)
branch2('cycle','tap',lambda b:source(C+'affine/bin/affine_bridge.x86_64',C+f'affine/inputs/live_cyclic_{b}.axaf','cycle.axqs'))
source(B+'bin/quantum-tableau-optin',O+'cycle.axqs','cycle.axqo')
get(O+'cycle.axqo',64,32)
emit(' cmp QWORD PTR [rip+small+8],6',' jne fail',' cmp QWORD PTR [rip+small+24],1',' jne fail',' mov rax,[rip+small+16]',' cmp rax,[rip+tap]',' jne fail',' mov [rip+cycle_bit],rax')
progress('AXIOM exact nonlocal parity and journal')
route(1,5,0,0,1)
branch2('parity','cycle_bit',lambda b:source(C+f'bin/parity_{b}.x86_64',None,'parity.qfr'))
# Data-dependent parity supports: basis 1 is nonzero exactly in odd first parity.
get(O+'parity.qfr',112,32)
emit(' mov rax,[rip+small]',' or rax,[rip+small+8]',' or rax,[rip+small+16]',' or rax,[rip+small+24]',' setne al',' movzx eax,al',' mov [rip+parity],rax',' cmp rax,[rip+tap]',' jne fail')
source(QW+'qjournal_seal.x86_64',O+'parity.qfr','parity.qj')
branch2('parity_replay','parity',lambda b:source(C+f'bin/parity_{b}.x86_64',None,'parity_replay.qfr'))
join(O+'parity.qj',O+'parity_replay.qfr',O+'parity_replay.stream')
source(QW+'qjournal_replay.x86_64',O+'parity_replay.stream','parity_replay.receipt')
progress('AXIOM native teleportation and hidden shift')
route(1,3,0,1,1)
branch2('teleport','parity',lambda b:source(C+f'bin/teleport_phase_{b}.x86_64',None,'teleport.qfr'))
source(QW+'qjournal_seal.x86_64',O+'teleport.qfr','teleport.qj')
source(QW+'qstudio_trace_inspector.x86_64',O+'teleport.qj','teleport.trace')
get(O+'teleport.qfr',48,8)
emit(' mov rax,[rip+small]',' cmp rax,3',' ja fail',' mov [rip+bell],rax')
route(3,56,3,2,5)
for b in range(4):
 emit(f' cmp QWORD PTR [rip+bell],{b}',f' jne hidden_next{b}')
 source(B+'bin/hidden-shift-emitter',D+f'hidden_{b}.txt','hidden.axqp');emit(' jmp hidden_done',f'hidden_next{b}:')
emit(' jmp fail','hidden_done:')
source(B+'bin/hidden-shift-executor',O+'hidden.axqp','hidden.result')
get(O+'hidden.result',104,8)
emit(' mov rax,[rip+small]',' mov [rip+hidden],rax',' mov rdx,[rip+bell]',' add rdx,123456788',' cmp rax,rdx',' jne fail')
progress('QVU native phase and 20-qubit IQFT')
route(1,2,2,0,3)
branch2('phase','tap',lambda b:source(B+'build/r3/axqirc.x86_64',D+f'phase_{b}.axqir','phase.qvb'))
run([B+'engine/native/dense/bin/native_q_execute',O+'phase.qvb','--trace'],None,O+'qvu_trace.log')
join(D+'phase_prefix.txt',O+'qvu_trace.log',O+'phase.stream')
source(B+'bin/resonance-trace',O+'phase.stream','native_period.axrs')
get(O+'native_period.axrs',24,8);emit(' mov rax,[rip+small]',' cmp rax,[rip+tap]',' jne fail',' mov [rip+phase],rax')
route(2,20,2,0,4)
branch2('iqft','phase',lambda b:source(B+'bin/resonance-iqft-emitter',D+f'iqft_{b}.txt','iqft.axiqft'))
source(B+'bin/resonance-iqft-fft',O+'iqft.axiqft','iqft.result')
get(O+'iqft.result',72,8)
emit(' mov rax,[rip+small]',' mov rdx,[rip+phase]',' shl rdx,18',' cmp rax,rdx',' jne fail',' mov [rip+peak],rax')
progress('QFabric native cellular syndrome repair')
route(4,3072,1,0,6)
branch2('plaquette','phase',lambda b:source(B+'bin/spin-plaquette-emitter',D+f'plaquette_{b}.txt','plaquette.axqs'))
source(B+'bin/spin-plaquette-tableau',O+'plaquette.axqs','plaquette.axqo')
source(B+'bin/spin-plaquette-render',O+'plaquette.axqo','plaquette.ppm')
join(O+'plaquette.axqs',O+'plaquette.axqo',O+'cellular.stream')
source(C+'bin/cellular_repair.x86_64',O+'cellular.stream','repair.axqs')
source(B+'bin/spin-plaquette-tableau',O+'repair.axqs','repair.axqo')
get(O+'repair.axqs',1245288,8)
emit(' mov rax,[rip+small]',' cmp rax,2047',' ja fail',' mov [rip+site],rax')
get(O+'repair.axqo',64+2048*32,1024*32)
emit(' xor ecx,ecx',' xor edx,edx',' lea rsi,[rip+small]','count_residual:',' mov rax,[rsi+8]',' lea rdi,[rcx+2048]',' cmp rax,rdi',' jne fail',' mov rax,[rsi+16]',' cmp rax,1',' ja fail',' add rdx,rax',' cmp QWORD PTR [rsi+24],1',' jne fail',' add rsi,32',' inc ecx',' cmp ecx,1024',' jb count_residual',' mov [rip+residual],rdx')
progress('MISA wide affine coherent synthesis driven by the repaired site')
route(1,2048,1,0,2)
emit(' xor eax,eax',' cmp QWORD PTR [rip+site],0',' setne al',' mov [rip+site_class],rax')
branch2('wide','site_class',lambda b:source(C+'affine/bin/affine_bridge.x86_64',C+f'affine/inputs/live_wide_{b}.axaf','wide.axqs'))
source(B+'bin/quantum-tableau-optin',O+'wide.axqs','wide.axqo')
get(O+'wide.axqo',64+79*32,32)
emit(' cmp QWORD PTR [rip+small+8],2047',' jne fail',' cmp QWORD PTR [rip+small+24],1',' jne fail',' mov rax,[rip+small+16]',' cmp rax,[rip+site_class]',' jne fail',' mov [rip+wide_bit],rax')
progress('Quantum AXIOM native controller: next spin selection')
# Native machine decides from measured bits. Vine only receives hardware telemetry.
emit(' mov rax,[rip+bell]',' mov rdx,rax',' shr rdx,1',' xor rax,rdx',' xor rax,[rip+hidden]',' xor rax,[rip+wide_bit]',' and eax,1',' mov [rip+next_mode],rax')
branch2('final_spin','next_mode',lambda b:source(B+'bin/spin-emitter',D+f'spin_{b}.txt','next_spin.axqs'))
source(B+'bin/spin-tableau',O+'next_spin.axqs','next_spin.axqo')
source(B+'bin/spin-render',O+'next_spin.axqo','next_spin.ppm')
progress('Vine hardware event transport: signed graph and persistent snapshot')
emit(' mov eax,DWORD PTR [rip+wide_bit]',' mov [rip+vine_input],eax',' mov rax,[rip+bell]',' mov rdx,rax',' shr rdx,1',' xor rax,rdx',' xor rax,[rip+hidden]',' and eax,1',' mov [rip+vine_input+4],eax',' mov eax,DWORD PTR [rip+site]',' mov [rip+vine_input+8],eax',' mov eax,DWORD PTR [rip+residual]',' mov [rip+vine_input+12],eax')
ptr('rdi',O+'vine_input.bin');emit(' lea rsi,[rip+vine_input]',' mov edx,16',' call write_file')
source(C+'bin/vine_studio.x86_64',O+'vine_input.bin','vine_output.bin')
run([V+'BIN/vinevm','inspect',O+'vine_state.bin'],None,O+'vine_inspect.log')
get(O+'vine_output.bin',0,12)
# Verify transport coherence, never use the VM output to select a quantum operation.
emit(' mov eax,DWORD PTR [rip+small]',' cmp rax,[rip+next_mode]',' jne fail',' cmp DWORD PTR [rip+small+4],1',' jne fail',' mov eax,DWORD PTR [rip+small+8]',' cmp rax,[rip+site]',' jne fail')
progress('HyperTP original read-only BIOS capsule carrier')
join(H+'VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img',None,O+'HyperTP_readonly.img')
get(O+'taps.qfcp',0,24)
ptr('rdi',O+'HyperTP_readonly.img');emit(' mov eax,2',' mov esi,2',' xor edx,edx',' syscall',' test rax,rax',' js fail',' mov rdi,rax',' mov r12,rax',' mov eax,18',' lea rsi,[rip+small]',' mov edx,24',' mov r10d,4608',' syscall',' cmp rax,24',' jne fail',' mov rdi,r12',' mov eax,3',' syscall',' test rax,rax',' jne fail')
# All session fields stored in contiguous BSS. Only published after full success.
ptr('rdi',O+'session.receipt');emit(' lea rsi,[rip+tap]',' mov edx,72',' call write_file')
progress('AXIOM STUDIO completed: measured, repaired, persisted, rendered')
emit(' xor edi,edi',' mov eax,60',' syscall')
asm+=['fail:',' mov edi,65',' mov eax,60',' syscall']
# Native Linux process and bounded I/O services, not shell calls.
asm.append(r'''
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
''')
asm+=data+['.section .bss','.align 16','small: .skip 32768','status: .skip 8','vine_input: .skip 16','.align 8',
'tap: .skip 8','parity: .skip 8','bell: .skip 8','hidden: .skip 8','phase: .skip 8','peak: .skip 8','site: .skip 8','residual: .skip 8','next_mode: .skip 8',
'cycle_bit: .skip 8','site_class: .skip 8','wide_bit: .skip 8',
'.section .note.GNU-stack,"",@progbits']
f=N/'native/studio_session.S';f.write_text('\n'.join(asm)+'\n')
subprocess.run(['as','--64',str(f),'-o',str(N/'native/studio_session.o')],check=True)
subprocess.run(['ld','-static','-e','_start','-o',str(N/'bin/studio_session.x86_64'),str(N/'native/studio_session.o'),str(N/'ports/misa-x86_64.o')],check=True)
