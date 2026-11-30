"""Extract every complete parity gadget from same-variable triple sets, in any clause order.
No claim about arbitrary implied linear consequences or the full CNF decision."""
import json,sys
from collections import defaultdict
from pathlib import Path
root=Path(__file__).resolve().parents[1]
results=[]
for f in sorted((root/'engines'/'AXIOM-SAT3-HIL'/'examples').glob('*.cnf')):
    cs=[]
    for l in f.read_text().splitlines():
        if l.startswith('p '):_,_,n,m=l.split();n,m=int(n),int(m)
        elif l.strip() and not l.startswith('c'):cs.append(list(map(int,l.split()))[:-1])
    sets=defaultdict(set)
    for c in cs:
        if len(set(map(abs,c)))==3:
            k=tuple(sorted(map(abs,c)));sets[k].add(sum(1<<k.index(abs(v)) for v in c if v<0))
    rows=[]
    for k,patterns in sets.items():
        for p in (0,1):
            if all(t in patterns for t in range(8) if t.bit_count()%2==p):
                rows.append((sum(1<<(i-1) for i in k),1-p))
    basis={};conflict=False
    for row,rhs in rows:
        while row:
            i=row.bit_length()-1
            if i not in basis:basis[i]=(row,rhs);break
            q,t=basis[i];row^=q;rhs^=t
        else:
            if rhs:conflict=True
    results.append({'input':f.name,'n':n,'clauses':m,'gadget_equations':len(rows),'rank':len(basis),'residual_d':n-len(basis),'inconsistent':conflict})
Path(sys.argv[1]).write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps(results,indent=2))
