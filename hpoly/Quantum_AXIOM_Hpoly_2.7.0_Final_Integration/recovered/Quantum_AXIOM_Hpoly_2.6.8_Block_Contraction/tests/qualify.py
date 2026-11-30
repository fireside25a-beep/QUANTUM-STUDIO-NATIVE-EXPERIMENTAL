"""Independent exhaustive oracle for small CNFs, exact branch index,
CaDiCaL and CakeLPR, native replay, wide original Studio qualification."""
import argparse,itertools,json,struct,sys,statistics,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_block as b

def block_marks(cs):
    allcs=set(map(tuple,cs))
    marks=sorted({abs(c[0])-1 for c in cs if len(c)==3})
    forced={c[0]-1 for c in cs if len(c)==1 and c[0]>0}
    for c in cs:
        if len(c)==3 and c[0]>0 and all(v<0 for v in c[1:]):
            i,u,v=c
            if all((i,s*abs(u),t*abs(v)) in allcs for s,t in itertools.product((-1,1),repeat=2)):
                forced.add(i-1)
    return marks,[i for i in marks if i not in forced]
def read_packet(p):
    a=struct.unpack('<'+'q'*(len(p)//8),p);_,n,m,*v=a
    assert len(v)==3*m
    return n,[tuple(x for x in v[i:i+3] if x) for i in range(0,len(v),3)]
def family(k):
    return k+2,[(i+3,s,t*2) for s in (-1,1) for t in (-1,1) for i in range(k)]
def main():
    p=argparse.ArgumentParser();p.add_argument('--resolution',type=Path,required=True);p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);a=p.parse_args()
    g,i=b.bind(a.resolution,a.base);s=i.s
    sys.path.insert(0,str(a.resolution.resolve()/'tests'))
    from qualify_resolution import cadical
    d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);exe=R/'bin/resolution_block.x86_64';rows=[];lean=[]
    old=a.resolution/'evidence/qualification/cases'
    cases=[(p.name,*read_packet((p/'input.u64le').read_bytes())) for p in sorted(old.iterdir())]
    for signs in (-1,1):
        pool=[(signs*3,s,t*2) for s,t in itertools.product((-1,1),repeat=2)]
        for bits in range(16):
            cases.append((f'block_{signs}_{bits:02d}',3,[c for j,c in enumerate(pool) if bits>>j&1]))
    cases.extend([('contradict_block',3,family(1)[1]+[(-3,)]),('repeat_anchor',2,[(2,-1,-1),(2,-1,1),(2,1,-1),(2,1,1)]),('mixed_order',3,[(3,-1,-2),(3,-1,2),(3,1,-2),(3,2,1)])])
    for name,n,cs in cases:
        sub=d/'cases'/name;sub.mkdir(parents=True)
        r,raw,out,ns=g.native_generate(n,cs,exe);assert g.native_generate(n,cs,exe)[2]==out
        marks,free=block_marks(cs)
        assert r['backdoor']==marks and r['free_backdoor']==len(free)
        models=[w for w in range(1<<n) if s.sat(cs,w)]
        assert bool(models)==(r['status']=='SAT')
        if models:
            assert int(r['witness'],16) in models
            expected=1+min(sum(((w>>j)&1)<<(len(free)-1-k) for k,j in enumerate(free)) for w in models)
        else:expected=1<<len(free)
        assert r['leaves']==expected,(name,r,expected)
        st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert st==r['status']
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        rev=i.reversible_mark(n,cs,list(range(1<<n)),sub/'reversible') if n else {'assignments':0}
        z=dict(name=name,n=n,m=len(cs),models=len(models),free=len(free),native_ns=ns,cadical_ns=t,cakelpr_ns=pt,reversible=rev['assignments'],**r)
        (sub/'result.json').write_text(json.dumps(z,indent=2)+'\n');rows.append(z)
        lean.append(dict(name=name,n=n,clauses=cs,marks=len(marks),free=len(free),leaves=r['leaves'],witness=r['witness']))
    scales=[]
    for k in (1,2,4,8,10,32,128,1024,2045,2046):
        n,cs=family(k);sub=d/'family'/str(k);sub.mkdir(parents=True)
        r,raw,out,ns=g.native_generate(n,cs,exe);times=[ns]
        for _ in range(4):
            rr,_,oo,tt=g.native_generate(n,cs,exe);assert oo==out;times.append(tt)
        assert r['status']=='SAT' and r['leaves']==1 and r['free_backdoor']==0
        assert s.sat(cs,int(r['witness'],16))
        st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        z=dict(k=k,n=n,clauses=len(cs),times_ns=times,median_ns=statistics.median(times),cadical_ns=t,**r)
        if n in (2047,2048):
            z['studio']=s.studio(i.root,n,cs,r,sub/'studio')
            assert z['studio']['tableau_readouts']==n and z['studio']['anf64_forward_inverse_exact']
        (sub/'result.json').write_text(json.dumps(z,indent=2)+'\n');scales.append(z)
        print('family',k,'width',n,'leaves',r['leaves'],'median ns',z['median_ns'],flush=True)
    for p0 in sorted((a.resolution/'evidence/qualification/refusals').iterdir()):
        sub=d/'refusals'/p0.name;sub.mkdir(parents=True)
        packet=(p0/'input.bin').read_bytes();r=subprocess.run([exe],input=packet,capture_output=True)
        assert r.returncode==65 and not r.stdout
        (sub/'input.bin').write_bytes(packet);(sub/'result.json').write_text('{"exit":65,"output_bytes":0}\n')
    n,cs=family(4);assert b.execute(a.resolution,a.base,n,cs,d/'studio_dispatch')['leaves']==1
    (d/'lean_cases.json').write_text(json.dumps(lean,indent=2)+'\n')
    summary=dict(cases=len(rows),sat=sum(r['status']=='SAT' for r in rows),unsat=sum(r['status']=='UNSAT' for r in rows),exhaustive=sum(1<<r['n'] for r in rows),reversible=sum(r['reversible'] for r in rows),refusals=7,scales=scales,results=rows)
    (d/'summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    print({k:v for k,v in summary.items() if k not in ('scales','results')},flush=True)
if __name__=='__main__':main()
