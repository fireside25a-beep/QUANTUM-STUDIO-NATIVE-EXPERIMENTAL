"""Original ANF64 HIL journal -> native SAT3 reruns; independent SAT witness checks.
The critical budget-limited case may remain UNKNOWN or finish; neither outcome
alone establishes a complexity bound."""
import json,subprocess,time,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
r=root/'engines'/'AXIOM-SAT3-HIL'
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
rows=[]
for name,exact,expected in [('planted_n20',False,10),('planted_2048',False,10),('contradictory_2048',True,20),('critical_random_n200',True,None)]:
    f=r/'examples'/(name+'.cnf'); work=out/name
    start=time.monotonic()
    args=['sh',str(r/'RUN_HIL_SAT.sh'),str(f),str(work)]+(['--exact'] if exact else [])
    a=subprocess.run(args,capture_output=True,text=True,timeout=90)
    (out/(name+'.console')).write_text(a.stdout+a.stderr)
    assert a.returncode==0,(name,a.returncode,a.stdout,a.stderr)
    code=int((work/'status.txt').read_text().strip().split('=')[1])
    assert code in (0,10,20) and (expected is None or code==expected)
    clauses=[];n=m=0
    for line in f.read_text().splitlines():
        if line.startswith('p '):n,m=map(int,line.split()[2:])
        elif line.strip() and not line.startswith('c'):clauses.append(list(map(int,line.split()))[:-1])
    assert len(clauses)==m
    checked=None
    if code==10:
        vals={int(v) for l in a.stdout.splitlines() if l.startswith('v ') for v in l.split()[1:] if v!='0'}
        assert len(vals)==n and len({abs(v) for v in vals})==n and all(0<abs(v)<=n for v in vals)
        assert all(any(v in vals for v in c) for c in clauses)
        checked=m
    if name=='contradictory_2048':
        assert clauses==[[1,1,1],[-1,-1,-1]]
        checked=2
    assert (work/'qvm_cpu_rdseed.history').read_bytes()==(work/'qvm_double_reversed.history').read_bytes()
    rows.append({'case':name,'n':n,'m':m,'exit':code,'independently_checked_clauses':checked,'journal_reversal':'PASS','total_ms':round((time.monotonic()-start)*1000,3)})
    print(rows[-1],flush=True)
(out/'results.json').write_text(json.dumps(rows,indent=2)+'\n')
