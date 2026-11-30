"""Independent native/SAT/LRAT/reversible qualification.
The only recursive production generator is the ANF64 binary."""
import argparse,hashlib,itertools,json,random,struct,subprocess,sys,time
from pathlib import Path
R=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(R/'source'))
import studio_recursive as g

def reference_backdoor(cs):
    return sorted({l-1 for c in cs for l in [x for x in c if x>0][1:]})
def reference_rules(n,cs,k,choice):
    # Separate representation in signed literals, semantics checked by Horn.
    fixed=dict(zip(k,choice))
    clauses=[((j+1,) if b else (-j-1,)) for j,b in fixed.items()]
    for c in cs:
        if any(l>0 and fixed.get(l-1)==1 for l in c):continue
        clauses.append(tuple(l for l in c if l<0 or l-1 not in fixed))
    rows=[]
    for c in clauses:
        pos=[l-1 for l in c if l>0]; neg=[-l-1 for l in c if l<0]
        assert len(pos)<=1
        rows.append((pos[0] if pos else n,*neg,*([n]*(3-len(neg)))))
    return rows
def reference_sweep(n,rows):
    x=[0]*n+[1];sweeps=0
    while True:
        sweeps+=1;changed=False
        for h,a,b,c in rows:
            if x[a] and x[b] and x[c]:
                if h==n:return False,x[:n],sweeps
                if not x[h]:x[h]=1;changed=True
        if not changed:return True,x[:n],sweeps
        assert sweeps<=n+1
def original_horn(i,n,rows,expected):
    s=i.s;raw=s.pack([i.MAGIC,n,len(rows),*[l for r in rows for l in r]])
    out,_=s.require([i.R/'bin/horn_solver.x86_64'],raw)
    st,sw,*bits=s.unpack(out);ok,x,ss=expected
    assert st==int(ok) and sw==ss and (not ok or bits==x)
def independent(i,n,cs,check_original=False):
    k=reference_backdoor(cs);leaves=0;sweeps=0
    for choice in itertools.product((0,1),repeat=len(k)):
        leaves+=1;rows=reference_rules(n,cs,k,choice)
        leaf=reference_sweep(n,rows);ok,x,sw=leaf;sweeps+=sw
        if check_original:original_horn(i,n,rows,leaf)
        if ok:return dict(status='SAT',backdoor=k,leaves=leaves,sweeps=sweeps,witness=hex(sum(b<<j for j,b in enumerate(x))))
    return dict(status='UNSAT',backdoor=k,leaves=leaves,sweeps=sweeps,witness=None)
def cadical(i,n,cs,path):
    s=i.s;b=i.root/'affine/bin';path.mkdir(parents=True);f=path/'formula.cnf'
    f.write_bytes(s.cnf(n,cs));proof=path/'proof.lrat'
    p,t=s.run([b/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',f,proof])
    (path/'cadical.stdout').write_bytes(p.stdout);(path/'cadical.stderr').write_bytes(p.stderr)
    if p.returncode==10:
        model={abs(v):v>0 for l in p.stdout.decode().splitlines() if l.startswith('v ') for v in map(int,l.split()[1:]) if v}
        assert len(model)==n
        assert s.sat(cs,sum(int(b)<<(j-1) for j,b in model.items()))
        return 'SAT',t,0
    assert p.returncode==20,(p.returncode,p.stderr)
    p,pt=s.run([b/'cake_lpr',f,proof])
    (path/'cakelpr.stdout').write_bytes(p.stdout);(path/'cakelpr.stderr').write_bytes(p.stderr)
    assert p.returncode==0 and b'VERIFIED UNSAT' in p.stdout+p.stderr
    return 'UNSAT',t,pt
def forced(k):
    return k+1,[(1,j+2) for j in range(k)]+[(j+2,) for j in range(k)]
def cases():
    yield 'empty',0,[]
    yield 'empty_clause',0,[()]
    yield 'duplicate',2,[(1,1,2),(-1,2,2)]
    yield 'tautological',2,[(1,-1,2),(-2,2)]
    yield 'unit_clash',1,[(1,),(-1,)]
    pool=[(1,2,3),(1,-2,3),(-1,2,3),(-1,-2,3),(-1,),(-2,-3)]
    for k in range(64):
        yield f'family_{k:02d}',3,[c for j,c in enumerate(pool) if k>>j&1]
    rng=random.Random(265401)
    for k in range(96):
        n=rng.randrange(1,10);cs=[]
        for j in range(rng.randrange(1,25)):
            c=tuple(rng.choice((-1,1))*rng.randrange(1,n+1) for _ in range(rng.randrange(1,4)))
            cs.append(c)
        yield f'random_{k:03d}',n,cs
    for k in (1,2,4,6,8):yield f'forced_{k:02d}',*forced(k)
def main():
    p=argparse.ArgumentParser();p.add_argument('--base',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--native',type=Path,default=R/'bin/recursive_generator.x86_64');a=p.parse_args()
    i=g.bind(a.base);s=i.s;d=a.output.resolve();d.mkdir(parents=True,exist_ok=False);res=[];lean_cases=[]
    for idx,(name,n,cs) in enumerate(cases()):
        sub=d/'cases'/name;sub.mkdir(parents=True)
        result,raw,ob,ns=g.native_generate(n,cs,a.native)
        assert g.native_generate(n,cs,a.native)[2]==ob
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(ob)
        expected=independent(i,n,cs,idx<18)
        assert all(result[k]==v for k,v in expected.items()),(name,result,expected)
        status,t,pt=cadical(i,n,cs,sub/'independent_sat');assert status==result['status']
        good=[x for x in range(1<<n) if s.sat(cs,x)]
        assert bool(good)==(status=='SAT')
        if good:assert int(result['witness'],16) in good
        if n>0:rev=i.reversible_mark(n,cs,list(range(1<<n)),sub/'reversible')
        else:rev=dict(assignments=0)
        if name in ('duplicate','tautological','forced_04') and good:
            i.s.studio(i.root,n,cs,result,sub/'studio')
        s.write(sub/'result.json',dict(result=result,expected=expected,models=len(good)))
        res.append(dict(name=name,n=n,m=len(cs),status=status,backdoor=len(result['backdoor']),leaves=result['leaves'],sweeps=result['sweeps'],native_ns=ns,cadical_ns=t,cakelpr_ns=pt,reversible=rev))
        lean_cases.append(dict(name=name,n=n,clauses=cs,backdoor=result['backdoor'],leaves=result['leaves'],witness=result['witness']))
    # Large exact leaf-count family: no exponential Python oracle. The
    # kernel-checked family theorem fixes the expected counts, independent SAT checks witness.
    scales=[]
    for k in (10,12,14,16,18):
        n,cs=forced(k);sub=d/'scaling'/str(k);sub.mkdir(parents=True)
        result,raw,ob,ns=g.native_generate(n,cs,a.native)
        assert g.native_generate(n,cs,a.native)[2]==ob
        assert result['status']=='SAT' and result['leaves']==2**k and s.sat(cs,int(result['witness'],16))
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(ob)
        st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
        scales.append(dict(k=k,n=n,leaves=result['leaves'],sweeps=result['sweeps'],native_ns=ns,cadical_ns=t))
    # Two actual wide cases; no state-vector or ticket enumeration.
    wide=[]
    for n in (2047,2048):
        cs=[(1,n),(-1,), (n,)]+[(-j,j-1) for j in range(n,2,-1)]
        sub=d/'wide'/str(n);sub.mkdir(parents=True)
        result,raw,ob,ns=g.native_generate(n,cs,a.native)
        assert result['status']=='SAT' and result['leaves']==2 and result['backdoor']==[n-1]
        assert g.native_generate(n,cs,a.native)[2]==ob
        (sub/'input.u64le').write_bytes(raw);(sub/'output.u64le').write_bytes(ob)
        st,t,pt=cadical(i,n,cs,sub/'independent_sat');assert st=='SAT'
        x=int(result['witness'],16);assert s.sat(cs,x)
        rec=s.studio(i.root,n,cs,result,sub/'studio')
        assert rec['tableau_readouts']==n and rec['anf64_forward_inverse_exact']
        wide.append(dict(n=n,leaves=result['leaves'],sweeps=result['sweeps'],native_ns=ns,cadical_ns=t,studio=rec))
    invalid=[b'',g.packet(1,[])+b'\x00',struct.pack('<QQQqqq',g.MAGIC,1,1,2,0,0),
             struct.pack('<QQQqqq',g.MAGIC,1,1,-2,0,0),
             struct.pack('<QQQqqq',g.MAGIC,1,1,0,1,0),g.packet(1,[(1,)])[:-1],
             struct.pack('<QQQqqq',g.MAGIC,1,1,-2**63,0,0)]
    for j,bad in enumerate(invalid):
        sub=d/'refusals'/str(j);sub.mkdir(parents=True)
        p=subprocess.run([str(a.native)],input=bad,capture_output=True);assert p.returncode==65 and not p.stdout
        (sub/'input.bin').write_bytes(bad);s.write(sub/'result.json',{'exit':65,'stdout_length':0})
    # Actual original controller + recursive handoff, and direct recursive
    # method dispatched into the original AXQIR/QVU path.
    n,cs=forced(3)
    assert g.execute(a.base,n,cs,d/'studio_dispatch',direct=True)['status']=='SAT'
    s.write(d/'lean_cases.json',lean_cases)
    summary=dict(cases=len(res),sat=sum(r['status']=='SAT' for r in res),unsat=sum(r['status']=='UNSAT' for r in res),
        exhaustive_assignments=sum(1<<r['n'] for r in res),
        reversible_assignments=sum(r['reversible']['assignments'] for r in res),checked_native_replays=len(res)+len(scales)+len(wide),
        total_visited_leaves=sum(r['leaves'] for r in res)+sum(r['leaves'] for r in scales)+sum(r['leaves'] for r in wide),invalid=len(invalid),results=res,scaling=scales,wide=wide)
    s.write(d/'summary.json',summary)
    print({k:v for k,v in summary.items() if k not in ('results','scaling','wide')},flush=True)
if __name__=='__main__':main()
