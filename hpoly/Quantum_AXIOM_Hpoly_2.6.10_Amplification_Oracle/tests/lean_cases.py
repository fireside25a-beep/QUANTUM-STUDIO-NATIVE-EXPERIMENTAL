"""Generate kernel-computed closed case theorems from recorded DIMACS/QVU runs."""
import json
from pathlib import Path
R=Path(__file__).resolve().parents[1]
E=R/'evidence'
v=json.loads((E/'verification.json').read_text())
lines=['import AmplificationOracle','open AXIOM.Hpoly AXIOM.Hpoly.OracleAmplification','set_option maxRecDepth 10000','set_option maxHeartbeats 4000000','namespace AXIOM.OracleCases']
def lit(l):
    return f'⟨⟨{abs(l)-1},by decide⟩,{str(l>0).lower()}⟩'
def clause(c):
    return '⟨['+','.join(map(lit,c))+'],by decide⟩'
for row in v['oracle']:
    j=row['case'];n=row['n'];m=row['models'];k=2**n-m
    cs=[list(map(int,l.split()))[:-1] for l in (E/f'case_{j:02d}/input.cnf').read_text().splitlines() if not l.startswith(('p','c')) and l.strip()]
    name=f'f{j}'
    lines+=[f'def {name} : Formula := ⟨{n},['+','.join(map(clause,cs))+']⟩',
        f'theorem count_{j} : countModels {name} = {m} ∧ countUnmarked {name} = {k} := by decide']
    for t in range(4):
        x=json.loads((E/f'case_{j:02d}/round_{t}/exact_reference.json').read_text())
        num=sum(a*a for a in x['numerators']) # norm, separately check success numerator
        assert num==x['denominator_squared']
        p=x['success'].split('/')
        success_num=(int(p[0])*num)//(int(p[1]) if len(p)>1 else 1)
        lines += [f'theorem probability_{j}_{t} : numerator (countModels {name}) (countUnmarked {name}) {t} = {success_num} ∧ denominator (countModels {name}) (countUnmarked {name}) {t} = {num} := by decide']
lines+=['end AXIOM.OracleCases','']
(E/'NativeCases.lean').write_text('\n'.join(lines))
