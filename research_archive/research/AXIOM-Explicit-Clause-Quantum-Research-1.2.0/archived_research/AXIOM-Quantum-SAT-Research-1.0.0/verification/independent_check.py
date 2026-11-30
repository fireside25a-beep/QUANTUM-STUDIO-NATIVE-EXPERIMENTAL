"""Second independent verifier: exact integer Walsh butterfly, DIMACS witnesses,
RUP-only LRAT checker. No solver or checker is used by the AXIOM runtime."""
import argparse, json, math, subprocess
from pathlib import Path

def cnf(path):
    n=m=None; cs=[]
    for line in path.read_text().splitlines():
        t=line.split()
        if not t or t[0]=='c':continue
        if t[0]=='p':
            assert t[1]=='cnf'; n,m=map(int,t[2:]);continue
        c=list(map(int,t));assert c[-1]==0 and len(c)==4;cs.append(c[:-1])
    assert n and len(cs)==m and all(0<abs(l)<=n for c in cs for l in c)
    return n,cs

def truth(n,cs):
    return [all(any(bool(x>>(abs(l)-1)&1)==(l>0) for l in c) for c in cs) for x in range(1<<n)]

def check_amplitudes(path,n,cs):
    a=[-1 if ok else 1 for ok in truth(n,cs)]
    count=a.count(-1); N=len(a); step=1
    while step<N:
        for i in range(0,N,step*2):
            for j in range(i,i+step):
                a[j],a[j+step]=a[j]+a[j+step],a[j]-a[j+step]
        step*=2
    actual={};width=None
    for line in path.read_text().splitlines():
        if line.startswith('QVU_FINAL'):
            width=int(line.split()[1].split('=')[1])
        if line.startswith('QVU_AMP'):
            i,r,b=[int(s.split('=')[1]) for s in line.split()[1:]]
            assert i not in actual and width is not None and 0<=i<1<<width
            actual[i]=(r,b)
    assert actual
    maxerr=max(math.hypot(actual.get(i,(0,0))[0]/2**30-v/N,actual.get(i,(0,0))[1]/2**30) for i,v in enumerate(a))
    mass=sum(r*r+b*b for r,b in actual.values())
    leak=sum(r*r+b*b for i,(r,b) in actual.items() if i>=N)/mass
    assert maxerr<2e-4 and leak<1e-6
    return {'satisfying':count,'coefficients':N,'max_complex_error':maxerr,'ancilla_leak':leak}

def check_model(cs, text, n):
    vals={int(l) for line in text.splitlines() if line.startswith('v ') for l in line.split()[1:] if l!='0'}
    assert len(vals)==n and len({abs(l) for l in vals})==n and all(0<abs(l)<=n for l in vals)
    assert all(any(l in vals for l in c) for c in cs)
    return len(vals)

def rup_lrat(cs,proof):
    active={i+1:set(c) for i,c in enumerate(cs)}; derived=0; empty=False
    for line in proof.read_text().splitlines():
        t=line.split()
        if not t or t[0]=='c':continue
        ident=int(t[0])
        if t[1]=='d':
            assert t[-1]=='0'
            for h in map(int,t[2:-1]):
                assert h in active; del active[h]
            continue
        a=list(map(int,t[1:]));z=a.index(0);c=set(a[:z]); hints=a[z+1:]
        assert hints and hints[-1]==0 and ident not in active and all(h>0 for h in hints[:-1])
        assigned={-l for l in c}
        conflict=any(-l in assigned for l in assigned)
        for h in hints[:-1]:
            assert h in active
            if conflict:break
            clause=active[h]
            assert not any(l in assigned for l in clause), "hint already satisfied"
            pending=[l for l in clause if -l not in assigned]
            if not pending: conflict=True
            elif len(pending)==1:assigned.add(pending[0])
            else:raise AssertionError("non-unit RUP hint")
        assert conflict,"no RUP contradiction"
        active[ident]=c;derived+=1
        if not c:empty=True
    assert empty,"no empty clause derived"
    return derived

def main():
    p=argparse.ArgumentParser();p.add_argument('--inputs',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--cadical',required=True);p.add_argument('--c-checker',required=True);a=p.parse_args()
    a.output.mkdir(parents=True,exist_ok=False); rows=[]
    for f in sorted(a.inputs.glob('*.cnf')):
        n,cs=cnf(f); stats=check_amplitudes(f.with_suffix('.log'),n,cs)
        c=subprocess.run([a.c_checker,str(f),str(f.with_suffix('.log'))],capture_output=True,check=True,text=True)
        cdata=json.loads(c.stdout);assert cdata['satisfying']==stats['satisfying']
        proof=a.output/(f.stem+'.lrat')
        r=subprocess.run([a.cadical,'--lrat=true','--binary=false',str(f),str(proof)],capture_output=True,text=True)
        (a.output/(f.stem+'.cadical.log')).write_text(r.stdout+r.stderr)
        assert r.returncode==(10 if stats['satisfying'] else 20)
        if r.returncode==10:
            independent=check_model(cs,r.stdout,n)
            method='model_variables_verified'
        else:
            independent=rup_lrat(cs,proof);method='LRAT_RUP_inference_count'
        row={'case':f.stem,**stats,'c11':cdata,'cadical_exit':r.returncode,method:independent}
        rows.append(row);print(json.dumps(row),flush=True)
    # Negative controls: mutate complete phase output and certificate. Fail closed.
    f=a.inputs/'n3_unique_sat.cnf'; n,cs=cnf(f)
    raw=f.with_suffix('.log').read_text()
    bad=a.output/'tampered_phase.log'
    bad.write_text(raw.replace(next(x for x in raw.splitlines() if x.startswith('QVU_AMP index=0 ')), 'QVU_AMP index=0 re=0 im=0'))
    try:check_amplitudes(bad,n,cs)
    except AssertionError:pass
    else:raise AssertionError("corrupt amplitude accepted")
    u=a.inputs/'n3_unsat.cnf'; _,cs=cnf(u); p=a.output/'n3_unsat.lrat'
    bad=a.output/'tampered.lrat';bad.write_text(p.read_text().replace(p.read_text().splitlines()[-1],'9999 0 1 0'))
    try:rup_lrat(cs,bad)
    except AssertionError:pass
    else:raise AssertionError("corrupt LRAT accepted")
    (a.output/'results.json').write_text(json.dumps({'cases':rows,'count':len(rows),'negative_controls':'2/2 PASS'},indent=2)+'\n')
    print('INDEPENDENT_CHECK_PASS',len(rows),'negative_controls=2/2')
if __name__=='__main__':main()
