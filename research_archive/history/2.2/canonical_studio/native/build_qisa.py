"""Assemble original ANF64-Q native sources; Python is build-time only."""
from pathlib import Path
import argparse,subprocess,hashlib
p=argparse.ArgumentParser();p.add_argument('base',type=Path);p.add_argument('new',type=Path);a=p.parse_args()
R=a.base.resolve();N=a.new.resolve()
Q=R/'engines/QFabric/AXIOM-QFabric-0.2.1/qfabric';B=Q.parent/'Quantum-AXIOM-0.4';U=R/'unified_machine'
def load(p):return p.read_text()
def once(s,a,b):
 assert s.count(a)==1,(a,s.count(a));return s.replace(a,b)
def harden(s):
 # Record parent identity before fork. Worker dies if its exact parent dies,
 # including the race where death precedes prctl.
 s=once(s,'# Fork worker with shared mmap inherited across processes.\nimm 0 57',"""# Record process identity before spawning sole owner.
imm 0 39
syscall
addr 6 canonical_parent
store 6 0
imm 0 57""")
 s=once(s,'label worker_start\nimm 0 1',"""label worker_start
# Linux PR_SET_PDEATHSIG(SIGKILL), then race-safe getppid check.
imm 0 157
imm 7 1
imm 6 9
imm 2 0
imm 10 0
imm 8 0
syscall
test 0 0
jnz exit_failed
imm 0 110
syscall
addr 6 canonical_parent
load 3 6
cmp 0 3
jnz exit_failed
imm 0 1""")
 s=once(s,'inc 14\nimm 3 20000000','''inc 14
# Reap a crashed worker without waiting for the retry horizon.
mov 0 14
imm 3 1023
and 0 3
test 0 0
jnz canonical_poll_done
imm 0 61
addr 6 worker_pid
load 7 6
imm 6 0
imm 2 1
imm 10 0
syscall
test 0 0
jz canonical_poll_done
imm 3 -4
cmp 0 3
jz canonical_poll_done
addr 6 worker_pid
imm 0 0
store 6 0
jmp exit_failed
label canonical_poll_done
imm 3 20000000''')
 # Explicit bound and all failure paths terminate/reap.
 if 'label unified_parent_reject' not in s:
  s=once(s,'jz exit_failed\naddr 6 shared_ptr','jz unified_parent_reject\naddr 6 shared_ptr')
  s=once(s,'label exit_failed\nimm 0 60','''jmp exit_failed
label unified_parent_reject
addr 6 worker_pid
load 7 6
test 7 7
jle exit_failed
imm 0 62
imm 6 9
syscall
imm 0 61
addr 6 worker_pid
load 7 6
imm 6 0
imm 2 0
imm 10 0
syscall
label exit_failed
imm 0 60''')
 # Successful halt must reap successfully and check status, not stale pid.
 old='imm 0 61\naddr 6 worker_pid\nload 7 6\nimm 6 0\nimm 2 0\nimm 10 0\nsyscall\naddr 6 shared_ptr'
 new='''label canonical_wait_halt
imm 0 61
addr 6 worker_pid
load 7 6
addr 6 canonical_status
imm 2 0
imm 10 0
syscall
imm 3 -4
cmp 0 3
jz canonical_wait_halt
test 0 0
jle exit_failed
addr 6 worker_pid
imm 0 0
store 6 0
addr 6 canonical_status
load 0 6
test 0 0
jnz exit_failed
addr 6 shared_ptr'''
 s=once(s,old,new)
 return s
def compile(name,full):
 (N/'native'/f'{name}.full.anf').write_text(full)
 z=subprocess.run([str(Q/'bin/anf-qfabric.x86_64')],input=full.encode(),capture_output=True)
 assert z.returncode==0 and z.stdout.startswith(b'\x7fELF'),(name,z.returncode,z.stderr[:100])
 f=N/'bin'/f'{name}.x86_64';f.write_bytes(z.stdout);f.chmod(0o755)
 print(name,len(z.stdout),hashlib.sha256(z.stdout).hexdigest(),flush=True)
 return f
storage='\nbss\nlabel canonical_parent\nspace 8\nlabel canonical_status\nspace 8\n'
d=U/'machine/bin/unified_complete_2048'
full=load(d/'hybrid_machine.full.anf');rt=load(d/'hybrid_runtime.anf')
assert full.startswith(rt);aug=harden(rt)+full[len(rt):]+storage
compile('hybrid_hardened',aug)
# Different injected hardware error paths; no fallback to fabricated randomness.
compile('fault_entropy_unavailable',once(aug,'store 6 3\nret\nlabel tableau_worker_start','imm 3 0\nstore 6 3\nret\nlabel tableau_worker_start'))
compile('fault_worker_early_exit',once(aug,'label worker_have\nmov 12 1','label worker_have\nimm 0 60\nimm 7 17\nsyscall\nmov 12 1'))
# Original state runtime and unchanged exact operations.
base_rt=harden(load(Q/'native/qfabric_runtime.anf'))
parts=[load(Q/'native/exact_gates_qfabric.anf'),load(Q/'native/exact_measurement_qfabric.anf'),load(B/'native/apps/state/storage.anf'),load(Q/'native/tableau_adapted.anf'),load(Q/'native/qfabric_storage.anf'),storage]
def exact(name,program):
 (N/'native'/f'{name}.anf').write_text(program)
 compile(name,'\n'.join([base_rt,program,*parts]))
prefix='''label cpu_program
rdtsc
imm 3 4294967295
and 0 3
shl 2 32
or 0 2
addr 6 cpu_tsc_start
store 6 0
qfabric
'''
# Real nonlocal overlapping parity projector schedule. No witness encoded.
for parity in (0,1):
 prog=prefix+''.join(f'qh Q{i}\n' for i in range(5))
 for x,y,z,b in ((0,1,2,parity),(0,2,3,1),(1,3,4,0)):
  prog+=f'qcx Q{x} Q{z}\nqcx Q{y} Q{z}\n'+('qt' if b else 'qtdg')+f' Q{z}\n'+('qt' if b else 'qtdg')+f' Q{z}\nqcx Q{y} Q{z}\nqcx Q{x} Q{z}\nqh Q{z}\nqtdg Q{z}\nqtdg Q{z}\nqh Q{z}\n'
 prog+='jmp finish_cpu\nlabel configured_width\ndq 5\nlabel configured_profile\ndq 0\n'
 exact(f'parity_{parity}',prog)
# The selected actual parity branch generates teleport input phase, then
# a genuinely measured Bell feed-forward. Preserve actual journal state.
for b in (0,1):
 prog=load(Q/'native/programs/teleport_phase_cpu_feedforward_qisa.anf')
 if b:prog=once(prog,'qh Q0\nqt Q0','qh Q0\nqtdg Q0')
 exact(f'teleport_phase_{b}',prog)
for b in (0,1):
 orig=(N/'native'/f'teleport_phase_{b}.anf').read_text()
 for x in (0,1):
  for y in (0,1):
   prog=orig.replace('qmeas C0 Q0',f'qmeas{x} C0 Q0').replace('qmeas C1 Q1',f'qmeas{y} C1 Q1')
   exact(f'teleport_replay_{b}{x}{y}',prog)
