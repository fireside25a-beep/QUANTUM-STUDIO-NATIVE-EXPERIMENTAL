"""Independent set-based resolution, exhaustive checking, CaDiCaL/LRAT,
and native Studio qualification. No Python production solver."""
import argparse, hashlib, itertools, json, random, struct, subprocess, sys, time
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_resolution as g

def normalize(cs):
    return {frozenset(c) for c in cs if not any(-l in c for l in c)}
def reference(n,cs):
    marks=sorted({abs(c[0]) for c in cs if len(c)==3})
    forced={c[0] for c in cs if len(c)==1 and c[0]>0}&set(marks)
    free=[v for v in marks if v not in forced]
    stages=pairs=0
    for leaf,bits in enumerate(itertools.product((0,1),repeat=len(free)),1):
        fixed={**dict.fromkeys(forced,1),**dict(zip(free,bits))}
        residual=[(v if bit else -v,) for v,bit in fixed.items()]
        residual += [tuple(l for l in c if abs(l) not in fixed) for c in cs if not any(fixed.get(abs(l),-1)==int(l>0) for l in c)]
        rows=normalize(residual);hist=[]
        for x in range(1,n+1):
            if not all(rows):break
            p=[c-{x} for c in rows if x in c];q=[c-{-x} for c in rows if -x in c];hist.append(p)
            stages+=1;pairs+=len(p)*len(q)
            rows=normalize([c for c in rows if x not in c and -x not in c]+[u|v for u in p for v in q])
        if not all(rows):continue
        a={}
        for x,p in reversed(list(enumerate(hist,1))):
            a[x]=int(any(not any(a[abs(l)]==int(l>0) for l in c) for c in p))
        return dict(status='SAT',backdoor=[v-1 for v in marks],free_backdoor=len(free),leaves=leaf,
                    projection_stages=stages,resolution_pairs=pairs,witness=hex(sum(v<<(j-1) for j,v in a.items())))
    return dict(status='UNSAT',backdoor=[v-1 for v in marks],free_backdoor=len(free),leaves=leaf,projection_stages=stages,resolution_pairs=pairs,witness=None)

def cadical(i,n,cs,path):
    s=i.s;b=i.root/'affine/bin';path.mkdir(parents=True);f=path/'formula.cnf'
    f.write_bytes(s.cnf(n,cs));proof=path/'proof.lrat'
    p,t=s.run([b/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',f,proof])
    (path/'cadical.stdout').write_bytes(p.stdout);(path/'cadical.stderr').write_bytes(p.stderr)
    if p.returncode==10:
        model={abs(v):v>0 for l in p.stdout.decode().splitlines() if l.startswith('v ') for v in map(int,l.split()[1:]) if v}
        assert len(model)==n and s.sat(cs,sum(int(b)<<(j-1) for j,b in model.items()))
        return 'SAT',t,0
    assert p.returncode==20,(p.returncode,p.stderr)
    p,pt=s.run([b/'cake_lpr',f,proof])
    (path/'cakelpr.stdout').write_bytes(p.stdout);(path/'cakelpr.stderr').write_bytes(p.stderr)
    assert p.returncode==0 and b'VERIFIED UNSAT' in p.stdout+p.stderr
    return 'UNSAT',t,pt

def cases():
    yield 'empty',0,[]
    yield 'empty_clause',0,[()]
    yield 'duplicate',2,[(1,1,2),(-1,2,2)]
    yield 'tautological',2,[(1,-1,2),(-2,2)]
    yield 'unit_clash',1,[(1,),(-1,)]
    pool=[(1,2,3),(1,-2,3),(-1,2,3),(-1,-2,3),(-1,),(-2,-3)]
    for k in range(64):yield f'mixed_{k:02d}',3,[c for j,c in enumerate(pool) if k>>j&1]
    rng=random.Random(265401)
    for k in range(128):
        n=rng.randrange(1,10);cs=[]
        for j in range(rng.randrange(1,25)):
            cs.append(tuple(rng.choice((-1,1))*rng.randrange(1,n+1) for _ in range(rng.randrange(1,4 if k<96 else 3))))
        yield f'random_{k:03d}',n,cs
    for k in (1,2,4,6,8):
        yield f'paired_{k:02d}',*paired(k)

def paired(k):return k+1,[(1,j+2) for j in range(k)]+[(-1,j+2) for j in range(k)]
def ternary(k):
    a,b=k+1,k+2
    return k+2,[(j,sa*a,sb*b) for j in range(1,k+1) for sa,sb in itertools.product((1,-1),repeat=2)]

def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    i=g.bind(a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);results=[];lean=[]
    for name,n,cs in cases():
        sub=d/'cases'/name;sub.mkdir(parents=True)
        r,raw,out,ns=g.native_generate(n,cs,R/'bin/resolution_generator.x86_64');assert g.native_generate(n,cs,R/'bin/resolution_generator.x86_64')[2]==out
        ref=reference(n,cs)
        assert all(r[k]==v for k,v in ref.items()),(name,r,ref)
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        status,t,pt=cadical(i,n,cs,sub/'independent_sat');assert status==r['status']
        good=[w for w in range(1<<n) if s.sat(cs,w)]
        assert bool(good)==(status=='SAT')
        if good:assert int(r['witness'],16) in good
        rev=i.reversible_mark(n,cs,list(range(1<<n)),sub/'reversible') if n else {'assignments':0}
        if name in ('duplicate','tautological','paired_04') and good:s.studio(i.root,n,cs,r,sub/'studio')
        s.write(sub/'result.json',dict(result=r,reference=ref,models=len(good)))
        results.append(dict(name=name,n=n,m=len(cs),native_ns=ns,cadical_ns=t,cakelpr_ns=pt,reversible=rev['assignments'],**r))
        lean.append(dict(name=name,n=n,clauses=cs,backdoor=len(r['backdoor']),free=r['free_backdoor'],leaves=r['leaves'],witness=r['witness']))
    scales=[];adversary=[]
    for family,ks in ((paired,(16,18,32,128,1024,2046,2047)),(ternary,(2,4,8,10))):
        for k in ks:
            n,cs=family(k);sub=d/family.__name__/str(k);sub.mkdir(parents=True)
            times=[];r,raw,out,ns=g.native_generate(n,cs,R/'bin/resolution_generator.x86_64');times.append(ns)
            for _ in range(4):
                rr,_,oo,tt=g.native_generate(n,cs,R/'bin/resolution_generator.x86_64');assert oo==out;times.append(tt)
            assert r['status']=='SAT' and r['leaves']==(1 if family==paired else 2**k)
            (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
            assert s.sat(cs,int(r['witness'],16))
            st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
            z=dict(k=k,n=n,m=len(cs),times_ns=times,median_ns=sorted(times)[2],cadical_ns=t,**r)
            if n in (2047,2048):
                z['studio']=s.studio(i.root,n,cs,r,sub/'studio');assert z['studio']['tableau_readouts']==n
            s.write(sub/'result.json',z)
            (scales if family==paired else adversary).append(z)
            print(family.__name__,k,'leaves',r['leaves'],'median ns',z['median_ns'],flush=True)
    invalid=[b'',g.packet(1,[])+b'\x00',struct.pack('<QQQqqq',g.MAGIC,1,1,2,0,0),struct.pack('<QQQqqq',g.MAGIC,1,1,-2,0,0),struct.pack('<QQQqqq',g.MAGIC,1,1,0,1,0),g.packet(1,[(1,)])[:-1],struct.pack('<QQQqqq',g.MAGIC,1,1,-2**63,0,0)]
    for j,bad in enumerate(invalid):
        sub=d/'refusals'/str(j);sub.mkdir(parents=True)
        p=subprocess.run([str(R/'bin/resolution_generator.x86_64')],input=bad,capture_output=True)
        assert p.returncode==65 and not p.stdout
        (sub/'input.bin').write_bytes(bad);s.write(sub/'result.json',{'exit':65,'stdout_length':0})
    n,cs=paired(6);assert g.execute(a.base,n,cs,d/'dispatch')['status']=='SAT'
    s.write(d/'lean_cases.json',lean)
    summary=dict(cases=len(results),sat=sum(r['status']=='SAT' for r in results),unsat=sum(r['status']=='UNSAT' for r in results),
        exhaustive_assignments=sum(1<<r['n'] for r in results),reversible_assignments=sum(r['reversible'] for r in results),
        native_repeated_cases=len(results)+len(scales)+len(adversary),refusals=len(invalid),cases_detail=results,paired=scales,ternary_adversary=adversary)
    s.write(d/'summary.json',summary);print({k:v for k,v in summary.items() if k not in ('cases_detail','paired','ternary_adversary')},flush=True)
if __name__=='__main__':main()
