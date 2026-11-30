#!/usr/bin/env python3
"""External input and independent witness oracle ONLY: no SAT solving in Python."""
from pathlib import Path
import subprocess,random,time,json,re,hashlib,sys
out=Path('/mnt/data/AXIOM_SAT_NATIVE_WORK_20261121')
bin=out/'new_source/axiom_sat3.x86_64'
(out/'cases').mkdir(exist_ok=True)
(out/'receipts').mkdir(exist_ok=True)
rows=[]
def run(n,tag,seed,planted,timeout=12):
 r=random.Random(seed); witness=[0]+[r.randrange(2) for _ in range(n)]; clauses=[]
 for _ in range(round(4.26*n)):
  vs=r.sample(range(1,n+1),3); lits=[v if r.randrange(2) else -v for v in vs]
  if planted and not any((witness[abs(l)]==int(l>0)) for l in lits):
   k=r.randrange(3);lits[k]=-lits[k]
  clauses.append(lits)
 src='p cnf %d %d\n'%(n,len(clauses))+''.join(' '.join(map(str,c))+' 0\n' for c in clauses)
 case=out/'cases'/f'{tag}.cnf';case.write_text(src)
 a=time.monotonic()
 try:
  p=subprocess.run([bin],input=src,text=True,capture_output=True,timeout=timeout)
  ms=(time.monotonic()-a)*1000
  status=p.stdout.splitlines()[0] if p.stdout else 'NO_OUTPUT'
  model={}
  if status=='s SATISFIABLE':
   model={abs(int(v)):int(v)>0 for v in p.stdout.split('v ')[1].split() if v!='0'}
  verify_model=len(model)==n and all(any(model[abs(l)]==(l>0) for l in c) for c in clauses)
  row={'name':tag,'n':n,'m':len(clauses),'planted':planted,'status':status,'returncode':p.returncode,'elapsed_ms':round(ms,3),'model_valid':verify_model,'stdout_sha256':hashlib.sha256(p.stdout.encode()).hexdigest(),'stderr':p.stderr[:500]}
  (out/'receipts'/f'{tag}.stdout').write_text(p.stdout);(out/'receipts'/f'{tag}.stderr').write_text(p.stderr)
 except subprocess.TimeoutExpired as e:
  row={'name':tag,'n':n,'m':len(clauses),'planted':planted,'status':'EXTERNAL_TIMEOUT','limit_s':timeout,'elapsed_ms':round((time.monotonic()-a)*1000,3)}
 rows.append(row);print(json.dumps(row),flush=True)
for n in [20,50,100,200,500,1000,2047]:
 run(n,f'planted_n{n}',20261121+n,True,timeout=12 if n<500 else 20)
for n in [20,50,100,200,500]:
 run(n,f'critical_random_n{n}',20261201+n,False,timeout=15)
(out/'receipts'/'benchmark.json').write_text(json.dumps(rows,indent=2)+'\n')
