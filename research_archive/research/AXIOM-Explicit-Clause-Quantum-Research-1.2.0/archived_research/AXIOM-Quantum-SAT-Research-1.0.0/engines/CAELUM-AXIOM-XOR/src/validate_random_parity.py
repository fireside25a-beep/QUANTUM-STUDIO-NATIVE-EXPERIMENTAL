#!/usr/bin/env python3
"""Reproducible differential tests with independently checked SAT witnesses and UNSAT certs."""
from pathlib import Path
import random,subprocess,json,time
from independent_proof_checker import check
R=random.Random(20261121)
W=Path(__file__).resolve().parents[1]
exe=W/'bin/caelum_xor3_solver'
summary={'SAT':0,'UNSAT':0,'failures':[],'runs':[]}
for n in (6,10,16,32,64):
    for trial in range(20):
        witness=[0]+[R.randrange(2) for _ in range(n)]
        rows=[]
        for j in range(n*2):
            ids=sorted(R.sample(range(1,n+1),3));b=witness[ids[0]]^witness[ids[1]]^witness[ids[2]]
            rows.append((ids,b))
        for unsat in (0,1):
            rowlist=rows.copy()
            if unsat:
                ids,b=rowlist[0];rowlist.append((ids,1-b))
            file=W/'cases'/f'xor_random_n{n}_t{trial}_u{unsat}.cnf'
            lines=[f'p cnf {n} {len(rowlist)*4}']
            for ids,b in rowlist:
                block=[]
                for mask in range(8):
                    if mask.bit_count()%2!=b:
                        block.append(' '.join(map(str,(-v if mask>>i&1 else v for i,v in enumerate(ids))))+' 0')
                R.shuffle(block)
                lines.extend(block)
            file.write_text('\n'.join(lines)+'\n')
            proof=W/'results'/f'xor_random_n{n}_t{trial}_u{unsat}.proof'
            p=subprocess.run([exe,file,proof],capture_output=True,text=True,timeout=8)
            expected=20 if unsat else 10
            if p.returncode!=expected:
                summary['failures'].append({'n':n,'trial':trial,'unsat':unsat,'returncode':p.returncode,'stderr':p.stderr});continue
            try:
                a=check(file,proof)
            except Exception as exc:
                summary['failures'].append({'n':n,'trial':trial,'unsat':unsat,'verification_error':str(exc)});continue
            summary['UNSAT' if unsat else 'SAT']+=1
            summary['runs'].append({'n':n,'trial':trial,'expected':'UNSAT' if unsat else 'SAT','certified':a['verdict']})
(W/'logs/random_parity_validation.json').write_text(json.dumps(summary,indent=2)+'\n')
print(json.dumps({k:v for k,v in summary.items() if k!='runs'}))
assert not summary['failures'] and summary['SAT']==100 and summary['UNSAT']==100
