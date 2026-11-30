"""Offline exact reference for the ideal circuit, not a native SAT solver.
Integer cyclotomic coordinates in Z[z]/(z^8+1), z=exp(i*pi/8).
H multiplies the numerator by sqrt(2)=z^2-z^6 and increases
a common denominator by 2. No floating point is used for exact identities.
"""
import itertools, json, sys
from pathlib import Path
Z=(0,)*8
ONE=(1,0,0,0,0,0,0,0)
def add(a,b):return tuple(x+y for x,y in zip(a,b))
def neg(a):return tuple(-x for x in a)
def phase(a,k):
    out=[0]*8
    for j,x in enumerate(a):
        q,r=divmod(j+k,8);out[r]+=(-1 if q%2 else 1)*x
    return tuple(out)
def sq2(a):return add(phase(a,2),neg(phase(a,6)))
def hgate(s,q):
    for i in range(len(s)):
        if not (i>>q)&1:
            j=i|(1<<q); a,b=s[i],s[j]
            s[i]=sq2(add(a,b));s[j]=sq2(add(a,neg(b)))
def xgate(s,q,ctrl=()):
    for i in range(len(s)):
        if not (i>>q)&1 and all((i>>c)&1 for c in ctrl):
            j=i|(1<<q);s[i],s[j]=s[j],s[i]
def pgate(s,q,k):
    for i in range(len(s)):
        if (i>>q)&1:s[i]=phase(s[i],k)
def canon(cs):
    out=set()
    for c in cs:
        t=set(c)
        if any(-x in t for x in t):continue
        out.add(tuple(sorted(t,key=lambda v:(abs(v),v))))
    return sorted(out)
def bad(c,x):return not any(bool((x>>(abs(v)-1))&1)==(v>0) for v in c)
def exact(n,cs,layers,local=True):
    cs=canon(cs) if local else cs
    f,t=n,n+1;s=[Z]*(1<<(n+2));s[0]=ONE;den=0;gates=[]
    def H(q):
        nonlocal den
        hgate(s,q);den+=1;gates.append(('H',q))
    def X(q,ctr=()):
        xgate(s,q,ctr);gates.append(('X',q,*ctr))
    def P(q,k):
        pgate(s,q,k%16);gates.append(('P',q,k%16))
    for q in range(n):H(q)
    for gs,bs in layers:
        assert len(gs)==len(cs) and len(bs)==n
        for c,g in zip(cs,gs):
            c=tuple(dict.fromkeys(c))
            if any(-v in c for v in c):continue
            pos=[abs(v)-1 for v in c if v>0];ctrl=[abs(v)-1 for v in c]
            for q in pos:X(q)
            comp=[(f,tuple(ctrl))] if len(ctrl)<3 else [(t,tuple(ctrl[:2])),(f,(t,ctrl[2])),(t,tuple(ctrl[:2]))]
            for q,ctr in comp:X(q,ctr)
            P(f,-g)
            for q,ctr in reversed(comp):X(q,ctr)
            for q in reversed(pos):X(q)
            assert all(v==Z for v in s[1<<n:]),'unclean work'
        for q,b in enumerate(bs):H(q);P(q,2*b);H(q)
    assert all(v==Z for v in s[1<<n:])
    return s[:1<<n],den,gates
def mass(n,cs,s,den):
    # exact squared amplitude in the same ring, complex conjugation z->z^-1.
    a=Z
    for x,v in enumerate(s):
        if any(bad(c,x) for c in cs):continue
        for i,p in enumerate(v):
            for j,q in enumerate(v):
                b=[0]*8; power,r=divmod(i-j,8);b[r]=p*q*(-1 if power%2 else 1)
                a=add(a,b)
    return {'coefficients':list(a),'denominator':1<<(2*den)}
def check_prob(m,num,den=1):
    assert m['coefficients'][0]*den==m['denominator']*num and all(v==0 for v in m['coefficients'][1:]),m
def main(dest):
    dest.mkdir(parents=True,exist_ok=False);rows=[]
    for n in range(1,9):
        cs=[(j,j,j) for j in range(1,n+1)]
        repeated=[c for c in cs for _ in range(16)]
        # fixed-angle global original: every phase vanishes, mixer leaves |+> up to phase.
        for g,b in [(0,0),(1,3),(7,11),(15,15)]:
            s,d,gates=exact(n,repeated,[([g]*len(repeated),[b]*n)],local=False)
            m=mass(n,cs,s,d);check_prob(m,1,1<<n)
            rows.append({'family':'original_16_duplicate','n':n,'gamma':g,'beta':b,'mass':m,'gates':len(gates)})
        # repaired clause and variable schedule exactly prepares forced assignment.
        for target in [0,(1<<n)-1,((1<<n)-1)//3]:
            cs=[((j if target>>(j-1)&1 else -j),)*3 for j in range(1,n+1)]
            s,d,gates=exact(n,cs,[([12]*n,[2]*n)])
            m=mass(n,cs,s,d);check_prob(m,1)
            rows.append({'family':'repaired_forced_assignment','n':n,'target':target,'mass':m,'gates':len(gates)})
    # Arbitrary-clause test: exact ancilla cleanup; compare an independent
    # direct diagonal implementation for all angle pairs and signed literal rows.
    n=3
    comparisons=0
    for signs in itertools.product([1,-1],repeat=3):
      cs=[tuple((j+1)*signs[j] for j in range(3))]
      for g in range(16):
        for b in range(16):
          s,d,_=exact(n,cs,[([g],[b]*n)])
          ref=[ONE]*(1<<n);rd=0
          # uniform state numerator (sqrt2)^n and denominator 2^n
          for k in range(n):ref=[sq2(a) for a in ref];rd+=1
          ref=[phase(a,-g) if bad(cs[0],x) else a for x,a in enumerate(ref)]
          for q in range(n):
            hgate(ref,q);rd+=1;pgate(ref,q,2*b);hgate(ref,q);rd+=1
          assert d==rd and s==ref
          comparisons+=1
    (dest/'exact_results.json').write_text(json.dumps({'cases':rows,'duplicate_cases':32,'forced_cases':24,'exact_three_clause_comparisons':comparisons,'status':'PASS'},indent=2)+'\n')
    print(f'EXACT_REFERENCE_PASS duplicate=32 forced=24 clause_angle_comparisons={comparisons}')
if __name__=='__main__':main(Path(sys.argv[1]))
