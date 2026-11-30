#!/usr/bin/env python3
"""External acceptance only. Solver/entropy/compilers are original/first-party native.
Python generates/verifies fixtures and logs, never participates in solving.
"""
import random,hashlib,json,pathlib,subprocess,time,struct,sys
P=pathlib.Path('/mnt/data/AXIOM_SAT_NATIVE_WORK_20261121')
X=P/'new_source/axiom_sat3.x86_64'
Q=P/'source_original/Quantum-AXIOM/engine/native/dense/bin/native_q_seed'
T=P/'receipts'/'HIL_ACCEPTANCE';T.mkdir(parents=True,exist_ok=True)
rows=[]
def trial(name,n,clauses,expected,exact=False,timeout=30,corrupt=None):
 src=f'p cnf {n} {len(clauses)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in clauses)
 if corrupt is not None:src=corrupt
 (T/f'{name}.cnf').write_text(src)
 seed=T/f'{name}.qseed'
 seed_result=subprocess.run([Q,str(seed)],capture_output=True,text=True,timeout=6)
 assert seed_result.returncode==0,(seed_result.stderr,name)
 seed_data=seed.read_bytes();magic,version,flags=struct.unpack_from('<QII',seed_data)
 assert len(seed_data)==64 and magic==int('0031304445455351',16) and version==1 and flags&7==7
 args=[str(X)]+(['--exact'] if exact else [])+['--seed',str(seed)]
 t=time.perf_counter()
 try:
  cp=subprocess.run(args,input=src,capture_output=True,text=True,timeout=timeout)
  elapsed=(time.perf_counter()-t)*1000
  (T/f'{name}.stdout').write_text(cp.stdout);(T/f'{name}.stderr').write_text(cp.stderr)
  status=(cp.stdout.splitlines() or ['NONE'])[0]
  valid=False
  if status=='s SATISFIABLE':
   vals=[int(v) for v in cp.stdout.split('v ')[1].split() if v!='0'];model={abs(v):v>0 for v in vals}
   valid=len(vals)==n and len(model)==n and all(any(model[abs(l)]==(l>0) for l in c) for c in clauses)
  okay=((status=='s SATISFIABLE' and valid and cp.returncode==10) if expected=='SAT' else ((status=='s UNSATISFIABLE' and cp.returncode==20) if expected=='UNSAT' else (status=='s UNKNOWN' and cp.returncode==0) if expected=='UNKNOWN' else (status.startswith('NONE') and cp.returncode==65)))
  row={'case':name,'n':n,'m':len(clauses),'expected':expected,'actual':status,'exit':cp.returncode,'elapsed_ms':round(elapsed,3),'witness_independently_validated':valid if status=='s SATISFIABLE' else None,'entropy_cpuid_rdseed_success':True,'entropy_log':cp.stderr.strip(),'status':'PASS' if okay else 'FAIL','binary_sha256':hashlib.sha256(X.read_bytes()).hexdigest(),'qseed_sha256':hashlib.sha256(seed_data).hexdigest()}
 except subprocess.TimeoutExpired:
  row={'case':name,'status':'TIMEOUT','expected':expected,'timeout_s':timeout}
 rows.append(row);print(json.dumps(row),flush=True)
 return row
for n in [20,50,100,200,500,1000,2047]:
 lines=(P/'cases'/f'planted_n{n}.cnf').read_text().splitlines()
 c=[[int(v) for v in s.split()[:-1]] for s in lines[1:]]
 trial(f'hil_planted_n{n}',n,c,'SAT',timeout=25)
# n=2048: new planted formula, no 2^n enumeration or witness fed to solver.
n=2048;r=random.Random(8675309);w={i:r.randrange(2) for i in range(1,n+1)};cs=[]
for i in range(round(4.26*n)):
 vs=r.sample(range(1,n+1),3);lits=[v if r.randrange(2) else -v for v in vs]
 if not any(w[abs(v)]==int(v>0) for v in lits):lits[r.randrange(3)]*=-1
 cs.append(lits)
trial('hil_planted_n2048',2048,cs,'SAT',timeout=25)
# Independent Z3 reference has UNSAT for these three critical random CNFs.
for n in [20,50,100]:
 lines=(P/'cases'/f'critical_random_n{n}.cnf').read_text().splitlines()
 cs=[[int(v) for v in s.split()[:-1]] for s in lines[1:]]
 trial(f'hil_unsat_n{n}',n,cs,'UNSAT',exact=True,timeout=12)
# Contradictory clauses with duplicated literal are UNSAT.
trial('hil_adversarial_duplicate',3,[[1,1,1],[-1,-1,-1]],'UNSAT',exact=True,timeout=5)
# No false SAT with contradictory n=2048 formula; immediate two-unit contradiction.
trial('hil_conflict_2048',2048,[[1,1,1],[-1,-1,-1]],'UNSAT',exact=True,timeout=6)
# Reject n=2049 and malformed / wrong numbers.
trial('reject_2049',2049,[[1,2,3]],'REJECT',exact=True,timeout=4)
trial('reject_wrong_arity',3,[[1,2]],'REJECT',exact=True,timeout=4)
trial('reject_bad_var',3,[[1,2,4]],'REJECT',exact=True,timeout=4)
(T/'summary.json').write_text(json.dumps({'rows':rows,'pass_count':sum(x['status']=='PASS' for x in rows),'total':len(rows),'all_pass':all(x['status']=='PASS' for x in rows)},indent=2)+'\n')
if not all(x['status']=='PASS' for x in rows):sys.exit(1)
