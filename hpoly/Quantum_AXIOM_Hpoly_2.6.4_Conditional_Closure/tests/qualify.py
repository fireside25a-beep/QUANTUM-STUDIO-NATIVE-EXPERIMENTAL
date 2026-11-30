"""Native compiler + independent Boolean execution + CaDiCaL/CakeLPR
+ existing reversible and tableau/AXQIR/QVU paths. Fixed seed, no oracle
in the native generator. Exponential exhaustive checks are small-case tests."""
import argparse, hashlib, json, random, struct, subprocess, sys, time
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_tseitin as t
def trace(n,gs,x):
    for j,(op,a,b) in enumerate(gs):
        va=(x>>a)&1;vb=(x>>b)&1
        bit=1-va if op==1 else va&vb
        x|=bit<<(n+j)
    return x
def reference(n,gs,out):
    # Independently generate a forbidden-row truth-table encoding. This
    # is semantically equivalent, not structurally copied from ANF64.
    rows=[]
    for j,(op,a,b) in enumerate(gs):
        ids=sorted(set([a,n+j] if op==1 else [a,b,n+j]))
        for k in range(1<<len(ids)):
            vals={v:(k>>i)&1 for i,v in enumerate(ids)}
            if vals[n+j]!=(1-vals[a] if op==1 else vals[a]&vals[b]):
                rows.append(tuple(-(v+1) if vals[v] else v+1 for v in ids))
    return rows+[(out+1,)]
def cases():
    yield 'input_only',1,[],0
    yield 'not',1,[(1,0,0)],1
    yield 'and',2,[(2,0,1)],2
    yield 'same_controls',1,[(2,0,0)],1
    yield 'contradiction',1,[(1,0,0),(2,0,1)],2
    yield 'tautology',1,[(1,0,0),(2,0,1),(1,2,0)],3
    rng=random.Random(261904)
    for j in range(96):
        n=rng.randrange(1,5);num=rng.randrange(1,9-n);g=[]
        for k in range(num):
            op=rng.randrange(1,3);a=rng.randrange(n+k)
            g.append((op,a,rng.randrange(n+k) if op==2 else 0))
        yield f'network_{j:03d}',n,g,rng.randrange(n+num)
def cadical(i,n,cs,d):
    s=i.s;b=i.root/'affine/bin'
    d.mkdir(parents=True,exist_ok=True);f=d/'formula.cnf';f.write_bytes(s.cnf(n,cs));proof=d/'proof.lrat'
    p,ns=s.run([b/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',f,proof])
    (d/'cadical.stdout').write_bytes(p.stdout);(d/'cadical.stderr').write_bytes(p.stderr)
    if p.returncode==10:
        model={abs(v):v>0 for l in p.stdout.decode().splitlines() if l.startswith('v ') for v in map(int,l.split()[1:]) if v}
        assert len(model)==n
        x=sum(int(b)<<(j-1) for j,b in model.items());assert s.sat(cs,x)
        return True,x,ns,0
    assert p.returncode==20,(p.returncode,p.stderr)
    p,u=s.run([b/'cake_lpr',f,proof]);assert p.returncode==0 and b'VERIFIED UNSAT' in p.stdout+p.stderr
    (d/'cakelpr.stdout').write_bytes(p.stdout);(d/'cakelpr.stderr').write_bytes(p.stderr)
    return False,None,ns,u
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--native',type=Path,default=R/'bin/tseitin.x86_64');a=p.parse_args()
    i=t.bind(a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);res=[]
    for name,n,gs,out in cases():
        xdir=d/'cases'/name;xdir.mkdir(parents=True)
        start=time.perf_counter_ns();(w,cs),raw,cbytes=t.native_lower(n,gs,out,a.native);ns=time.perf_counter_ns()-start
        assert t.native_lower(n,gs,out,a.native)[2]==cbytes
        assert w==n+len(gs) and len(cs)<=3*len(gs)+1
        (xdir/'network.u64le').write_bytes(raw);(xdir/'native_clauses.u64le').write_bytes(cbytes)
        rc=reference(n,gs,out)
        good={trace(n,gs,x) for x in range(1<<n) if (trace(n,gs,x)>>out)&1}
        # Every possible extended assignment checked in both independent encodings.
        assert good=={x for x in range(1<<w) if s.sat(cs,x)}=={x for x in range(1<<w) if s.sat(rc,x)}
        (xdir/'truth.json').write_text(json.dumps(sorted(good))+'\n')
        ok,x,solv,proof=cadical(i,w,cs,xdir/'independent_sat');assert ok==bool(good)
        if ok:assert x in good
        rev=i.reversible_mark(w,cs,list(range(1<<w)),xdir/'reversible')
        # Native production controller, not a synthetic interface.
        if name in {'input_only','not','and','contradiction','tautology'}:
            result=i.controller(w,cs,xdir/'controller',allow_frontier=True)
            assert result['complete'] and (result['status']=='SAT')==ok
            if ok:assert int(result['witness'],16) in good
        res.append(dict(case=name,inputs=n,gates=len(gs),width=w,clauses=len(cs),models=len(good),checks=1<<w,
            sat=ok,lower_ns=ns,cadical_ns=solv,cakelpr_ns=proof,reverse=rev,sha256=s.sha(cbytes)))
    # Scale test: 2,047 inputs and one AND, final width 2,048.
    wdir=d/'wide_2048';wdir.mkdir()
    n=2047;gs=[(2,0,2046)];out=2047
    (w,cs),raw,cb=t.native_lower(n,gs,out,a.native)
    assert w==2048 and t.native_lower(n,gs,out,a.native)[2]==cb
    (wdir/'network.u64le').write_bytes(raw);(wdir/'native_clauses.u64le').write_bytes(cb)
    ok,x,t1,p1=cadical(i,w,cs,wdir/'independent_sat');assert ok and trace(n,gs,x&((1<<n)-1))==x
    rng=random.Random(6482);xs=[0,(1<<w)-1,x]+[rng.getrandbits(w) for _ in range(61)]
    rev=i.reversible_mark(w,cs,xs,wdir/'reversible')
    witness=i.s.studio(i.root,w,cs,{'witness':hex(x)},wdir/'studio')
    assert witness['tableau_readouts']==2048
    malformed=[b'',t.packet(1,[(3,0,0)],1),t.packet(1,[(1,1,0)],1),t.packet(1,[(1,0,1)],1),
               t.packet(1,[(2,0,1)],1),t.packet(1,[],1),t.packet(0,[],0),t.packet(1,[],0)+b'\x00',t.packet(2,[(2,0,1)],2)[:-1]]
    for j,bad in enumerate(malformed):
        f=d/'refusals'/str(j);f.mkdir(parents=True)
        proc=subprocess.run([str(a.native)],input=bad,capture_output=True)
        assert proc.returncode==65 and not proc.stdout
        (f/'input.bin').write_bytes(bad);s.write(f/'result.json',dict(exit=65,stdout_length=0))
    summary=dict(networks=len(res),sat=sum(x['sat'] for x in res),unsat=sum(not x['sat'] for x in res),
        exhaustive_assignments=sum(x['checks'] for x in res),native_repeated_identical=len(res)+1,
        independently_checked_unsat=sum(not x['sat'] for x in res),
        reversible_assignments=sum(x['reverse']['assignments'] for x in res)+len(xs),
        refusal_packets=len(malformed),wide=dict(width=w,inputs=n,clauses=len(cs),cadical_ns=t1,reversible=rev,studio=witness),
        cases=res)
    s.write(d/'summary.json',summary)
    print({k:v for k,v in summary.items() if k not in ('cases','wide')},flush=True)
if __name__=='__main__':main()
