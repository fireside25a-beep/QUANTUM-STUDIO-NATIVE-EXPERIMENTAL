"""Rerun original hybrid GF(2) adapter, verify 200 archived independent cases.
The verification is Python; the solver itself is the original compiled C11/CAELUM adapter."""
import json, os, subprocess, sys, time
from pathlib import Path
root=Path(__file__).resolve().parents[1]
r=root/'engines'/'CAELUM-AXIOM-XOR'
sys.path.insert(0,str(r/'src'))
from independent_proof_checker import check
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
env={**os.environ,'LD_LIBRARY_PATH':str(r/'bin')}
counts={'SAT':0,'UNSAT':0}
start=time.monotonic()
rows=[]
for f in sorted((r/'cases').glob('xor_random*.cnf')):
    p=out/(f.stem+'.proof')
    rc=subprocess.run([str(r/'bin/caelum_xor3_solver'),str(f),str(p)],capture_output=True,env=env,text=True)
    assert rc.returncode in (10,20)
    v=check(f,p)
    assert v['verdict']==('SAT' if rc.returncode==10 else 'UNSAT')
    assert v['verdict']==('UNSAT' if f.stem.endswith('_u1') else 'SAT')
    counts[v['verdict']]+=1
    rows.append({'case':f.stem,**v})
assert counts=={'SAT':100,'UNSAT':100}
for case,code in [('tseitin_v1364',20),('tseitin_sat_v1364',10)]:
    f=r/'cases'/(case+'.cnf')
    p=out/(case+'.proof')
    rc=subprocess.run([str(r/'bin/caelum_xor3_solver'),str(f),str(p)],capture_output=True,env=env,text=True)
    assert rc.returncode==code
    v=check(f,p)
    rows.append({'case':case,**v,'measurement':json.loads(rc.stdout)})
    print(case,rc.stdout.strip(),v['independent_verification'])
(out/'results.json').write_text(json.dumps({'random':counts,'large':2,'rows':rows},indent=2)+'\n')
print('PARITY_202_CASES_PASS',counts,'large=2',round(time.monotonic()-start,3),'seconds')
