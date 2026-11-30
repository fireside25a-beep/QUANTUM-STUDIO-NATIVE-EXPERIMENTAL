#!/usr/bin/env python3
"""Independent witness / negative-case checker for the FIRST-PARTY native ANF64 solver.
Python tests only: the executable performs all decisions and gets entropy from QVM.
"""
from pathlib import Path
import subprocess,hashlib,json,random,sys,struct
ROOT=Path(__file__).resolve().parents[1]
B=ROOT/'bin/axiom_sat3.x86_64'
Q=ROOT/'bin/native_q_seed'
VM=ROOT/'bin/quantum_machine.x86_64'
C=ROOT/'bin/anf_stage3.x86_64'
U=ROOT/'bin/reverse_history.x86_64'
def run(b,src,args=()):return subprocess.run([str(b),*map(str,args)],input=src,capture_output=True,timeout=15)
def ok_sat(n,clauses,p):
 if p.returncode!=10 or not p.stdout.startswith(b's SATISFIABLE\n'):return False
 model={abs(int(v)):int(v)>0 for v in p.stdout.decode().split('v ')[1].split() if v!='0'}
 return len(model)==n and all(any(model[abs(l)]==(l>0) for l in cl) for cl in clauses)
def encode(n,clauses):return (f'p cnf {n} {len(clauses)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in clauses)).encode()
def exhaustive(n,cs):
 for a in range(1<<n):
  if all(any(((a>>(abs(l)-1))&1)==int(l>0) for l in c) for c in cs):return True
 return False
# Generate original QVM program and verify two native reversals, nonzero entropy.
seed=run(C,(ROOT/'programs/QVM_QENTROPY_CIRCUIT.anf').read_bytes())
assert seed.returncode==0
history=run(VM,seed.stdout);assert history.returncode==0
rev=run(U,history.stdout);assert rev.returncode==0
rr=run(U,rev.stdout);assert rr.returncode==0 and rr.stdout==history.stdout
header=struct.unpack_from('<8s7Q',history.stdout)
assert header[0]==b'AXHST11\x00' and header[1]==1
word=struct.unpack_from('<Q',history.stdout,64+header[4]+(header[2]-1)*4096+32)[0]
assert word!=0
# Need a path to transfer the actual native history to ANF solver.
# Caller owns a new scratch output folder and chooses whether to retain it.
import tempfile
from tempfile import TemporaryDirectory
with TemporaryDirectory(prefix='axiom-sat3-verification-') as d:
 file=Path(d)/'qvm.history';file.write_bytes(history.stdout)
 rows=[];rng=random.Random(316022)
 for i in range(100):
  n=rng.randrange(1,11);m=rng.randrange(1,40)
  cs=[[s*rng.randrange(1,n+1) for s in (1 if rng.getrandbits(1) else -1 for _ in range(3))] for _ in range(m)]
  sat=exhaustive(n,cs)
  p=run(B,encode(n,cs),['--exact','--journal',file])
  valid=ok_sat(n,cs,p) if sat else p.returncode==20 and p.stdout==b's UNSATISFIABLE\n'
  rows.append(valid)
 assert all(rows),(len(rows),sum(rows))
 print(json.dumps({'native_qvm_double_history_reversal':'PASS','native_qentropy_word_nonzero':True,'native_sat_exact_small_cases':len(rows),'pass':sum(rows),'python_is_reference_only':True},indent=2))
