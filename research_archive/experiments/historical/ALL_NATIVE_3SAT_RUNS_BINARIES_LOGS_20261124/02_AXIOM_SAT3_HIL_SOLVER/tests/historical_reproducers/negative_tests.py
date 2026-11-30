#!/usr/bin/env python3
from pathlib import Path
import subprocess,json,hashlib,struct,time,random
R=Path('/mnt/data/AXIOM_SAT_NATIVE_WORK_20261121');T=R/'receipts'/'negative';T.mkdir(exist_ok=True)
X=R/'new_source'/'axiom_sat3.x86_64'; V=R/'source_original/Quantum-AXIOM/engine/native/machine/quantum_machine.x86_64';Q=R/'source_original/Quantum-AXIOM/engine/native/dense/bin/native_q_seed'
J=(R/'receipts/QVM_QENTROPY_CIRCUIT.history').read_bytes();S=(R/'receipts/hardware_qseed_1.bin').read_bytes();F=(R/'cases/planted_n20.cnf').read_text()
rows=[]
def run(label,mode,raw,expected=65):
 p=T/(label+('.history' if mode=='--journal' else '.qseed'));p.write_bytes(raw)
 proc=subprocess.run([X,mode,str(p)],input=F,text=True,capture_output=True,timeout=4)
 (T/(label+'.stdout')).write_text(proc.stdout);(T/(label+'.stderr')).write_text(proc.stderr)
 rows.append({'case':label,'expected_exit':expected,'actual_exit':proc.returncode,'no_answer':not proc.stdout,'pass':proc.returncode==expected and ((proc.stdout.startswith('s SATISFIABLE') if label=='qseed_corrupt_16' else not proc.stdout)),'contract':'QSEED entropy payload is unprotected' if label=='qseed_corrupt_16' else 'integrity refusal'})
for i in [0,64,2000,len(J)-4000]:
 d=bytearray(J);d[i]^=1;run(f'history_bitflip_{i}','--journal',bytes(d))
run('history_truncated','--journal',J[:-2]);run('history_appended','--journal',J+b'EXTRA')
for i in [0,8,12,16]:
 d=bytearray(S);d[i]^=2;run(f'qseed_corrupt_{i}','--seed',bytes(d),expected=10 if i==16 else 65)
# Direct original VM must reject corrupted quantum seed before computation.
q=(R/'receipts/QVM_QENTROPY_CIRCUIT.seed').read_bytes();d=bytearray(q);d[40]^=1
p=subprocess.run([V],input=d,capture_output=True,timeout=4)
rows.append({'case':'original_qvm_seed_integrity','expected_exit':74,'actual_exit':p.returncode,'no_answer':not p.stdout,'pass':p.returncode==74 and not p.stdout})
(T/'negative_results.json').write_text(json.dumps(rows,indent=2)+'\n')
print(json.dumps({'negative_total':len(rows),'expected_observations':sum(r['pass'] for r in rows),'rejected_mutations':sum(x['pass'] and x['expected_exit']==65 for x in rows),'raw_qseed_payload_mutation_accepted':True,'results':rows},indent=2))
assert all(r['pass'] for r in rows)
