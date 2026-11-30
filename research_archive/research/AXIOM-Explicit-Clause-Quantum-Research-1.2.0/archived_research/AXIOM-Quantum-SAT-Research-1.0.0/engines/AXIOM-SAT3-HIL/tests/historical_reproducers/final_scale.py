#!/usr/bin/env python3
"""Measure the true ANF64+QVM native SAT path; independent witness validation only."""
from pathlib import Path
import time,subprocess,hashlib,json,re,struct
P=Path('/mnt/data/AXIOM_SAT_NATIVE_WORK_20261121');O=P/'receipts'/'FINAL_SCALE';O.mkdir(parents=True,exist_ok=True)
B=P/'new_source/axiom_sat3.x86_64';J=P/'receipts/QVM_QENTROPY_CIRCUIT.history'
rows=[]
for category,n in [( 'planted',n) for n in [20,50,100,200,500,1000,2047,2048]] + [('critical_random',n) for n in [20,50,100,200,500]]:
 if n==2048:input_path=P/'receipts/HIL_ACCEPTANCE_FINAL/hil_planted_n2048.cnf'
 else:input_path=P/'cases'/f'{category}_n{n}.cnf'
 text=input_path.read_text();lines=text.splitlines();clauses=[[int(x) for x in line.split()[:-1]] for line in lines[1:]]
 t=time.perf_counter_ns()
 try:p=subprocess.run([B,'--journal',J],input=text,text=True,capture_output=True,timeout=30)
 except subprocess.TimeoutExpired:
  rows.append({'type':category,'n':n,'result':'EXTERNAL_TIMEOUT','ms':30000});continue
 elapsed=(time.perf_counter_ns()-t)/1e6
 (O/f'{category}_n{n}.stdout').write_text(p.stdout)
 (O/f'{category}_n{n}.stderr').write_text(p.stderr)
 model_valid=None
 if p.stdout.startswith('s SATISFIABLE'):
  literals=[int(v) for v in p.stdout.split('v ')[1].split() if v!='0']
  model={abs(v):v>0 for v in literals}
  model_valid=len(model)==n and all(any(model[abs(l)]==(l>0) for l in c) for c in clauses)
 counts={}
 for k in ('flips','uphill','restarts','sweeps','decisions','conflicts'):
  q=re.search(r'\b'+k+r'= (\d+)',p.stderr)
  if q:counts[k]=int(q.group(1))
 row={'type':category,'n':n,'m':len(clauses),'result':p.stdout.splitlines()[0] if p.stdout else 'NONE','exit':p.returncode,'time_ms':round(elapsed,3),'model_valid':model_valid,'work':counts,'hw_qvm_journal_sha256':hashlib.sha256(J.read_bytes()).hexdigest(),'elf_sha256':hashlib.sha256(B.read_bytes()).hexdigest()}
 if model_valid is False: raise AssertionError('false SAT! '+repr(row))
 rows.append(row);print(json.dumps(row),flush=True)
(O/'FINAL_SCALING.json').write_text(json.dumps(rows,indent=2)+'\n')
