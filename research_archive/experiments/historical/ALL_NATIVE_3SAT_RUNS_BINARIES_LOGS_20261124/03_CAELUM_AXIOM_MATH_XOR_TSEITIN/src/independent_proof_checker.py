#!/usr/bin/env python3
"""Independent certificate checker for 3-CNF parity-block SAT/UNSAT, not a search algorithm.
Checks the original CNF, independently reconstructs each complete truth table,
checks each UNSAT combination 0=1, and each SAT witness against EVERY clause.
"""
import sys,json,hashlib,pathlib

def parse(path):
    txt=pathlib.Path(path).read_text().splitlines();n=m=None;clauses=[]
    for l in txt:
        l=l.strip()
        if not l or l.startswith('c'):continue
        if l.startswith('p'):
            a=l.split(); assert len(a)==4 and a[0]=='p' and a[1]=='cnf'
            n,m=int(a[2]),int(a[3]);continue
        li=[int(t) for t in l.split()];assert len(li)==4 and li[-1]==0
        assert all(0<abs(v)<=n for v in li[:3]);clauses.append(li[:3])
    assert len(clauses)==m
    return n,clauses

def get_equations(clauses):
    assert len(clauses)%4==0
    equations=[]
    for j in range(0,len(clauses),4):
        block=clauses[j:j+4]; ids=sorted({abs(v) for row in block for v in row});assert len(ids)==3
        banned=set()
        for row in block:
            assert sorted(map(abs,row))==ids
            values=tuple(1 if next(l for l in row if abs(l)==k)<0 else 0 for k in ids)
            banned.add(values)
        assert len(banned)==4
        b=None
        for rhs in (0,1):
            expected={((v>>0)&1,(v>>1)&1,(v>>2)&1) for v in range(8) if ((v.bit_count()&1)!=rhs)}
            if expected==banned:b=rhs
        assert b is not None
        equations.append((ids,b))
    return equations

def check(cnf_path, proof_path):
    n,clauses=parse(cnf_path);eq=get_equations(clauses)
    s=pathlib.Path(proof_path).read_text(); rows=[l for l in s.splitlines() if l and not l.startswith('#')]
    assert len(rows)==1
    r=rows[0].split();assert r[-1]=='0'
    if r[0]=='UNSAT_ROWS':
        indices=[int(x) for x in r[1:-1]]
        assert len(indices)==len(set(indices))
        lhs=[0]*(n+1);rhs=0
        for i in indices:
            assert 0<=i<len(eq)
            ids,b=eq[i]
            for v in ids:lhs[v]^=1
            rhs^=b
        assert rhs==1 and not any(lhs), (rhs,lhs)
        verdict='UNSAT';size=len(indices)
    elif r[0]=='SAT_MODEL':
        lits=[int(x) for x in r[1:-1]]
        assert len(lits)==n
        model={abs(v):int(v>0) for v in lits}
        assert len(model)==n and set(model)==set(range(1,n+1))
        for clause in clauses:
            assert any((model[abs(v)]==int(v>0)) for v in clause)
        verdict='SAT';size=len(lits)
    else:raise AssertionError(r[0])
    return {'n':n,'m':len(clauses),'verdict':verdict,'proof_items':size,'independent_verification':'PASS','cnf_sha256':hashlib.sha256(pathlib.Path(cnf_path).read_bytes()).hexdigest()}
if __name__=='__main__':
    print(json.dumps(check(sys.argv[1],sys.argv[2])))
