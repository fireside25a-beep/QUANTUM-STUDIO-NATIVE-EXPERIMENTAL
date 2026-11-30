"""Qualification of the optimized native path using independent residual
sweeps, original baseline packet replay, CaDiCaL/LRAT and original Studio."""
import argparse,json,itertools,sys,time,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_recursive as g
import qualify as q
def expected(i,n,cs):
    k=q.reference_backdoor(cs);forced={c[0]-1 for c in cs if len(c)==1 and c[0]>0}
    free=[x for x in k if x not in forced];total=0
    for step,b in enumerate(itertools.product((0,1),repeat=len(free)),1):
        fixed=dict(zip(free,b));choices=[1 if x in forced else fixed[x] for x in k]
        rows=q.reference_rules(n,cs,k,choices)
        st,x,sw=q.reference_sweep(n,rows);total+=sw
        if st:return dict(status='SAT',backdoor=k,free_backdoor=len(free),witness=hex(sum(b<<j for j,b in enumerate(x))),leaves=step,sweeps=total)
    return dict(status='UNSAT',backdoor=k,free_backdoor=len(free),witness=None,leaves=step,sweeps=total)
def nonunit(k):return k+1,[(1,j+2) for j in range(k)]+[(-1,j+2) for j in range(k)]
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--native',type=Path,default=R/'bin/recursive_generator.x86_64');p.add_argument('--baseline',type=Path,required=True);a=p.parse_args()
    i=g.bind(a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);res=[];lean=[]
    for name,n,cs in q.cases():
        sub=d/'cases'/name;sub.mkdir(parents=True)
        base,raw0,out0,ns0=g.native_generate(n,cs,a.native)
        assert out0==(a.baseline/'cases'/name/'output.u64le').read_bytes()
        result,raw,out,ns=g.native_generate(n,cs,a.native,True)
        assert g.native_generate(n,cs,a.native,True)[2]==out
        exp=expected(i,n,cs);assert all(result[k]==v for k,v in exp.items()),(name,result,exp)
        assert result['status']==base['status'] and result['leaves']<=2**result['free_backdoor']
        if result['witness'] is not None:assert s.sat(cs,int(result['witness'],16))
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        s.write(sub/'result.json',dict(result=result,expected=exp))
        res.append(dict(name=name,n=n,status=result['status'],baseline_leaves=base['leaves'],pruned_leaves=result['leaves'],free=result['free_backdoor'],native_ns=ns,baseline_ns=ns0))
        lean.append(dict(name=name,n=n,clauses=cs,backdoor=result['backdoor'],free=result['free_backdoor'],leaves=result['leaves'],witness=result['witness']))
    large=[]
    for k in (8,12,16,18,32,128,2047):
        n,cs=q.forced(k);sub=d/'forced'/str(k);sub.mkdir(parents=True)
        pr,raw,out,ns=g.native_generate(n,cs,a.native,True);assert pr['status']=='SAT' and pr['leaves']==1 and pr['free_backdoor']==0
        assert g.native_generate(n,cs,a.native,True)[2]==out
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        status,dt,_=q.cadical(i,n,cs,sub/'independent_sat');assert status=='SAT'
        assert s.sat(cs,int(pr['witness'],16))
        if k==2047:
            receipt=s.studio(i.root,n,cs,pr,sub/'studio');assert receipt['tableau_readouts']==2048
        large.append(dict(k=k,n=n,pruned_leaves=1,native_ns=ns,cadical_ns=dt))
    hard=[]
    for k in (4,8,12,16,18):
        n,cs=nonunit(k);sub=d/'nonunit'/str(k);sub.mkdir(parents=True)
        pr,raw,out,ns=g.native_generate(n,cs,a.native,True)
        assert pr['status']=='SAT' and pr['leaves']==2**k and pr['free_backdoor']==k
        assert g.native_generate(n,cs,a.native,True)[2]==out
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(out)
        status,dt,_=q.cadical(i,n,cs,sub/'independent_sat');assert status=='SAT' and s.sat(cs,int(pr['witness'],16))
        hard.append(dict(k=k,leaves=pr['leaves'],native_ns=ns,cadical_ns=dt))
    # Test actual default recursive-fallback dispatch (direct flag skips old
    # mathematical routes only for explicit native qualification).
    n,cs=q.forced(8);r=g.execute(a.base,n,cs,d/'direct_dispatch',direct=True)
    assert r['status']=='SAT' and r['leaves']==1 and r['pruned']
    s.write(d/'lean_cases.json',lean)
    s.write(d/'summary.json',dict(cases=len(res),original_abi_byte_identical=len(res),pruned_replay_cases=len(res)+len(large)+len(hard),reduced_cases=sum(x['pruned_leaves']<x['baseline_leaves'] for x in res),large=large,nonunit=hard,cases_detail=res))
    print('PASS pruned',len(res),'original ABI exact; forced and nonunit families',len(large),len(hard))
if __name__=='__main__':main()
