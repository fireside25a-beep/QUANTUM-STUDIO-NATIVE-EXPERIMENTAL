"""Build a native ANF64-Q hybrid experiment from authenticated upstream code.
Python performs source assembly only. All gate, measurement, ring and tableau
operations execute as native x86-64 machine instructions in the resulting ELF."""
from pathlib import Path
import argparse,re,subprocess,hashlib,json
ap=argparse.ArgumentParser()
ap.add_argument('baseline',type=Path)
ap.add_argument('--width',type=int,default=2048)
ap.add_argument('--out',type=Path,required=True)
ap.add_argument('--variant',choices=['full','spin','spinchain','bad_opcode','bad_switch'],default='full')
a=ap.parse_args();assert 80<=a.width<=2048
R=a.baseline.resolve();O=a.out.resolve();O.mkdir(parents=True,exist_ok=True)
Q=R/'engines/QFabric/AXIOM-QFabric-0.2.1/qfabric'
B=Q.parent/'Quantum-AXIOM-0.4'
def load(p):return p.read_text()
def patch(s,x,y):
    assert s.count(x)==1, x
    return s.replace(x,y)
runtime=load(Q/'native/qfabric_runtime.anf')
# Increase only total acknowledged command limit; ring physical capacity and
# sequence checks are unchanged, and only one command is outstanding at a time.
runtime=patch(runtime,'imm 3 1024\ncmp 12 3\nja reject','imm 3 65536\ncmp 12 3\nja reject')
# Fail closed also when the producer rejects a malformed packet: terminate
# and reap the forked worker, preventing an inherited stdout pipe from hanging.
runtime=patch(runtime,'test 0 0\njz exit_failed\naddr 6 shared_ptr','test 0 0\njz unified_parent_reject\naddr 6 shared_ptr')
runtime=patch(runtime,'label exit_failed\nimm 0 60','''jmp exit_failed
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
runtime=patch(runtime,'jz worker_halt\naddr 6 qfabric_profile','jz worker_halt\nimm 3 26\ncmp 8 3\njz unified_transition\naddr 6 qfabric_profile')
# One explicit, irreversible (measurement and preparation) boundary, never
# claim to convert arbitrary non-Clifford pure state into a stabilizer.
transition='''label unified_transition
# only exact -> tableau, only after a measured 5-qubit exact stage, no operands
addr 6 qfabric_profile
load 0 6
test 0 0
jnz reject
test 9 9
jnz reject
test 10 10
jnz reject
test 11 11
jnz reject
addr 6 nqubits
load 0 6
imm 3 5
cmp 0 3
jnz reject
addr 6 event_count
load 0 6
imm 3 1
cmp 0 3
jnz reject
# Save exact coefficients in shared snapshot area, separate from ring/events.
addr 6 shared_ptr
load 6 6
imm 3 4096
add 6 3
addr 7 state
imm 15 1024
label unified_snapshot_copy
load8 0 7
store8 6 0
inc 7
inc 6
dec 15
jnz unified_snapshot_copy
# Retain common classical register and exact event; initialize disjoint new
# packed tableau at fixed logical width. No quantum state migration.
addr 6 unified_transition_seq
store 6 12
addr 6 unified_transition_active
imm 0 1
store 6 0
addr 6 qfabric_profile
store 6 0
addr 6 tb_nqubits
imm 0 WIDTH
store 6 0
jmp qtb_init
'''.replace('WIDTH',str(a.width))
runtime=patch(runtime,'label worker_loop\n',transition+'\nlabel worker_loop\n')
tb=load(Q/'native/tableau_adapted.anf')
tb=patch(tb,'label tb_initialize_done\njmp worker_loop','''label tb_initialize_done
addr 6 unified_transition_active
load 0 6
test 0 0
jz worker_loop
addr 6 unified_transition_seq
load 12 6
jmp gate_done''')
# New result schema: header v4 (width=tableau, nstates=exact snapshot),
# actual exact coefficients, final tableau FNV digest, combined events.
runtime=patch(runtime,'label finish_tableau_output\naddr 6 shared_ptr','''label finish_tableau_output
addr 6 configured_profile
load 0 6
imm 3 2
cmp 0 3
jnz unified_digest_only
addr 6 shared_ptr
load 6 6
imm 3 4096
add 6 3
imm 15 1024
label unified_write_snapshot
imm 0 1
imm 7 1
mov 2 15
syscall
test 0 0
jle reject
add 6 0
sub 15 0
jnz unified_write_snapshot
label unified_digest_only
addr 6 shared_ptr''')
# Source of the published witness is recovered unchanged. Its canonical clause
# order is implication then unit, not the manuscript's presentation order.
case=R/'experiments/current/native_clause_schedules/chain_grid/chain_12_02_06_02/circuit.anf'
seed=load(case).split('jmp finish_cpu')[0]
seed=seed.replace('label cpu_program\nqfabric\n','''label cpu_program
rdtsc
imm 3 4294967295
and 0 3
shl 2 32
or 0 2
addr 6 cpu_tsc_start
store 6 0
qfabric
''')
prog=seed+'qh Q4\nqmeas C0 Q4\n'
# Explicit opcode emitted in first-party ANF, not an external interpreter.
switch='imm 8 26\nimm 9 0\nimm 10 0\nimm 11 0\ncall qsubmit\n'
if a.variant=='bad_switch':prog=seed+switch
else:prog+=switch
prog+='addr 6 unified_parent_profile\nimm 0 2\nstore 6 0\naddr 6 qubits_requested\nimm 0 '+str(a.width)+'\nstore 6 0\n'
if a.variant=='bad_opcode':prog+='qt Q0\n'
elif a.variant!='bad_switch':
    # Prepare computational eigenstate from actual RDSEED C0, propagate
    # through all logical qubits, observe, then uncompute the full fanout.
    prog+='qif1 C0 qx Q0\n'
    prog+=''.join(f'qcx Q{i} Q{i+1}\n' for i in range(a.width-1))
    prog+=f'qmeas C1 Q{a.width-1}\n'
    prog+=''.join(f'qcx Q{i} Q{i+1}\n' for i in reversed(range(a.width-1)))
    prog+='qif1 C0 qx Q0\nqmeas0 C5 Q0\n'+f'qmeas0 C6 Q{a.width-1}\n'
    # Full-width stabilizer GHZ, then measured correlations on widely
    # separated addresses including the 80th and last logical registers.
    prog+='qh Q0\n'+''.join(f'qcx Q{i} Q{i+1}\n' for i in range(a.width-1))
    prog+='qmeas C2 Q0\n'+f'qmeas C3 Q{a.width-1}\nqmeas C4 Q79\n'
    # Ensure each boundary event is actually fed into the CPU classical
    # state; a fresh branch controls quantum action in a common ring.
    prog+='qif1 C2 qx Q0\nqmeas0 C7 Q0\n'
if a.variant in ('spin','spinchain'):
    assert a.width==2048
    bridge=load(Path(__file__).with_name('spin_packet_bridge.anf'))
    if a.variant=='spinchain':
        bridge=bridge.replace('jae spin_read_begin','jae chain_begin')
        bridge+='\n'+load(Path(__file__).with_name('chain_stage.anf'))
        runtime=patch(runtime,'imm 6 131072','imm 6 1048576')
        runtime=patch(runtime,'imm 3 1024\ncmp 0 3\njae reject','imm 3 8192\ncmp 0 3\njae reject')
    prog+='jmp unified_spin\n'+bridge+'\n'
prog+='jmp finish_cpu\nlabel configured_width\ndq 5\nlabel configured_profile\ndq 0\n'
# The executable's configured_profile constant lives in RX text. The
# parent publishes a new result profile only in its RW BSS.
head,tail=runtime.split('label finish_cpu',1)
tail=tail.replace('addr 2 configured_profile','addr 2 unified_parent_profile').replace('addr 6 configured_profile','addr 6 unified_parent_profile')
runtime=head+'label finish_cpu'+tail
state_storage=load(B/'native/apps/state/storage.anf')
if a.variant=='spinchain':state_storage=patch(state_storage,'label events\nspace 65536','label events\nspace 524288')
parts=[runtime,prog,load(Q/'native/exact_gates_qfabric.anf'),load(Q/'native/exact_measurement_qfabric.anf'),state_storage,tb,load(Q/'native/qfabric_storage.anf'),'bss\nlabel unified_transition_seq\nspace 8\nlabel unified_transition_active\nspace 8\nlabel unified_parent_profile\nspace 8\nlabel spin_index\nspace 8\nlabel spin_read_count\nspace 8\nlabel spin_input\nspace 796737\nlabel chain_index\nspace 8\nlabel chain_phase\nspace 8\n']
full='\n'.join(parts)
(O/'hybrid_runtime.anf').write_text(runtime)
(O/'hybrid_tableau.anf').write_text(tb)
(O/'hybrid_program.anf').write_text(prog)
(O/'hybrid_machine.full.anf').write_text(full)
compiler=Q/'bin/anf-qfabric.x86_64'
p=subprocess.run([str(compiler)],input=full.encode(),stdout=subprocess.PIPE,stderr=subprocess.PIPE)
(O/'compile.log').write_bytes(p.stderr)
assert p.returncode==0 and p.stdout.startswith(b'\x7fELF'),(p.returncode,p.stderr[:1000],p.stdout[:100])
elf=O/'quantum_axiom_hybrid.x86_64';stage=O/'quantum_axiom_hybrid.new';stage.write_bytes(p.stdout);stage.chmod(0o755);stage.replace(elf)
print('Native ANF64-Q assembled',a.width,a.variant,len(p.stdout),'bytes',hashlib.sha256(p.stdout).hexdigest())
