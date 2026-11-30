#!/usr/bin/env python3
"""Independent small-n exhaustive oracle only for regression; not the algorithm under test."""
from pathlib import Path
import random,subprocess,json,time,hashlib
r=random.Random(20261121)
base=Path('/mnt/data/AXIOM_SAT_NATIVE_WORK_20261121')
exe=base/'new_source/axiom_sat3.x86_64'
rows=[]
start=time.perf_counter()
def source(n,cls):return f'p cnf {n} {len(cls)}\n'+''.join(' '.join(map(str,cl))+' 0\n' for cl in cls)
def sat_oracle(n,cls):
 for k in range(1<<n):
  if all(any(((k>>(abs(l)-1))&1)==int(l>0) for l in c) for c in cls):return True
 return False
for t in range(350):
 n=r.randrange(1,13)
 m=r.randrange(1,60)
 cls=[]
 for _ in range(m):
  vs=[r.randint(1,n) for _ in range(3)]
  cl=[v if r.getrandbits(1) else -v for v in vs]
  cls.append(cl)
 data=source(n,cls)
 expected=sat_oracle(n,cls)
 p=subprocess.run([exe,'--exact'],input=data,encoding='ascii',capture_output=True,timeout=8)
 out=p.stdout.strip().splitlines()
 got='SAT' if out and out[0]=='s SATISFIABLE' else ('UNSAT' if out and out[0]=='s UNSATISFIABLE' else 'OTHER')
 valid=False
 if got=='SAT' and len(out)>1:
  lits=[int(v) for v in out[1].split()[1:] if v!='0'];assign={abs(v):int(v)>0 for v in lits}
  valid=(len(assign)==n and all(any(assign[abs(l)]==(l>0) for l in c) for c in cls))
 elif got=='UNSAT':valid=True
 ok=(got==('SAT' if expected else 'UNSAT') and valid and p.returncode==(10 if expected else 20))
 rows.append({'id':t,'n':n,'m':m,'expected_sat':expected,'actual':got,'valid':valid,'pass':ok,'exit':p.returncode})
 if not ok:
  print('FAIL',t,'n',n,'m',m,'expected',expected,'stdout',repr(p.stdout),'rc',p.returncode,flush=True)
  (base/'receipts'/'FUZ_FAIL.cnf').write_text(data)
  break
else: print('FUZ_ALL_PASS',len(rows), 'secs',round(time.perf_counter()-start,3),flush=True)
(base/'receipts'/'fuzz_results.json').write_text(json.dumps({'total':len(rows),'passed':sum(x['pass'] for x in rows),'all_pass':all(x['pass'] for x in rows),'rows':rows},indent=2)+'\n')
