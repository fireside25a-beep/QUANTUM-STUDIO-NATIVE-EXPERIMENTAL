"""Independent exact integer full-state reference, SAT verification and native replay."""
import sys, json, random, hashlib, subprocess, math
from pathlib import Path
from fractions import Fraction
H=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(H/'source'));import amplify as a
def sat(cs,x):
    return all(any(bool(x & (1<<(abs(l)-1)))==(l>0) for l in c) for c in cs)
def rec(m,k,t):
    x,y=1,1
    for _ in range(t):x,y=(k-m)*x+2*k*y,(k-m)*y-2*m*x
    return x,y
def explicit(n,cs,t):
    N=2**n; xs=[1]*N
    for _ in range(t):
        ys=[-v if sat(cs,x) else v for x,v in enumerate(xs)]
        tot=sum(ys)
        xs=[2*tot-N*y for y in ys]
    return xs,N**(2*t+1)
def verify(base=a.DEFAULT,output=None):
    st=a.bind(base);E=Path(output) if output else H/'reproduction';E.mkdir(parents=True,exist_ok=False)
    # Reproducible corpus: unsat, all-sat, unique, non-affine, signs, empty clauses,
    # repeated clauses and tautologies, an n=4 case using multi-control diffusion.
    cases=[(0,[]),(0,[[]]),(1,[]),(1,[[1]]),(1,[[-1]]),(1,[[1],[-1]]),(2,[[1,2]]),
        (2,[[1],[-2]]),(2,[[]]),(2,[[1,-1]]),(3,[[1,2,3]]),
        (3,[[1,2],[-1,-3]]),(3,[[-1],[-2],[-3]]),(3,[[1,1,2],[-1,2,-3]]),
        (4,[[1,2,3],[-1,-2,4]]),(4,[[1,2,3]]),(4,[[-1],[-2],[-3],[-4]])]
    rng=random.Random(613)
    for _ in range(10):
        n=rng.choice([2,3,4]);cs=[]
        for j in range(rng.randrange(1,4)):
            cs.append([x*rng.choice([-1,1]) for x in rng.sample(range(1,n+1),rng.randrange(1,min(n,3)+1))])
        cases.append((n,cs))
    rows=[];oracle_rows=[];echo_rows=[]
    for j,(n,cs) in enumerate(cases):
        N=2**n;m=sum(sat(cs,x) for x in range(N));k=N-m
        case=E/f'case_{j:02d}'
        proof=st.reversible_mark(n,cs,list(range(N)),case/'oracle')
        assert proof['computed_and_uncomputed'] and proof['independent_match']
        # Native CaDiCaL cross-checks existence, independent of QVU composition.
        cnf=case/'input.cnf';cnf.write_bytes(st.s.cnf(n,cs))
        satbin=st.root/'affine/bin/cadical-2.1.2'
        proofpath=case/'proof.lrat'
        p=subprocess.run([str(satbin),'--quiet','--seed=0','--no-binary','--lrat',str(cnf),str(proofpath)],capture_output=True)
        assert p.returncode==(10 if m else 20),(j,p.returncode,p.stdout,p.stderr)
        if not m:
            check=subprocess.run([str(st.root/'affine/bin/cake_lpr'),str(cnf),str(proofpath)],capture_output=True)
            assert check.returncode==0 and b'VERIFIED UNSAT' in check.stdout+check.stderr
            (case/'cake_lpr.log').write_bytes(check.stdout+check.stderr)
        else:
            model={abs(v):v>0 for l in p.stdout.decode().splitlines() if l.startswith('v ') for v in map(int,l.split()[1:]) if v}
            assert len(model)==n and sat(cs,sum(int(b)<<(i-1) for i,b in model.items()))
        (case/'cadical.log').write_bytes(p.stdout+p.stderr)
        oracle_rows.append(dict(case=j,n=n,models=m,assignments=N,oracle_gates=proof['gates']))
        for t in (0,1,2,3):
            exact,den=explicit(n,cs,t);x,y=rec(m,k,t)
            assert exact==[x if sat(cs,z) else y for z in range(N)]
            assert sum(v*v for v in exact)==den
            logical=Fraction(sum(v*v for z,v in enumerate(exact) if sat(cs,z)),den)
            amps,row=a.invoke(st,n,cs,t,case/f'round_{t}')
            errors=[abs(amps.get(z,0)-exact[z]/math.sqrt(den)) for z in range(N)]
            errors.extend(abs(v) for z,v in amps.items() if z>=N)
            aux=sum(abs(v)**2 for z,v in amps.items() if z>=N)
            success=sum(abs(amps.get(z,0))**2 for z in range(N) if sat(cs,z))
            assert max(errors)<2e-5,(j,t,max(errors),amps)
            assert aux<1e-10,(j,t,aux)
            assert abs(success-float(logical))<5e-5
            row.update(case=j,models=m,exact_success=str(logical),qvu_success=success,max_amplitude_error=max(errors),auxiliary_probability=aux)
            rows.append(row)
            (case/f'round_{t}'/'exact_reference.json').write_text(json.dumps(dict(n=n,m=m,t=t,numerators=exact,denominator_squared=den,success=str(logical)),indent=2)+'\n')
        # Inverse of the actual complete circuit (all macro gates involutive),
        # lowered and executed by the same native QVU route.
        echo,er=a.invoke(st,n,cs,2,case/'inverse_echo',echo=True)
        ee=max([abs(echo.get(0,0)-1)]+[abs(v) for z,v in echo.items() if z])
        assert ee<2e-5,(j,ee)
        er.update(case=j,max_echo_error=ee)
        echo_rows.append(er)
    # Native high-width plan and bit-sliced oracle/inverse, not a dense execution.
    wide=[]
    for n in (80,2047,2048):
        cs=[[-j] for j in range(1,n+1)]
        sub=E/f'wide_{n}';sub.mkdir()
        width,target,o,d,inp,raw,ops,ns=a.plan(st,n,cs,2)
        assert ops==[a.H(j) for j in range(n)]+(o+[a.Z(target)]+o[::-1]+d)*2
        assert a.run([H/'bin/amplification_plan.x86_64'],inp)[0]==raw
        (sub/'planner_input.u64le').write_bytes(inp)
        (sub/'planner_output.u64le').write_bytes(raw)
        (sub/'formula.cnf').write_bytes(st.s.cnf(n,cs))
        assignments=[0,(1<<n)-1]+[1<<j for j in (0,1,n//2,n-1)]+[rng.getrandbits(n) for _ in range(58)]
        proof=st.reversible_mark(n,cs,assignments,sub/'oracle')
        wide.append(dict(n=n,width=width,rounds=2,primitive_gates=len(ops),plan_ns=ns,oracle_assignments=proof['assignments'],oracle_gates=proof['gates']))
    # The two-sector arithmetic is checked beyond dense QVU widths, without
    # classifying the result as physical execution or a full state vector.
    large=[]
    for n in (1,2,8,16,32,64,80,128,256,512,1024,2047,2048):
        N=2**n
        for t in (0,1,2,4,16,64):
            x,y=rec(1,N-1,t);den=N**(2*t+1)
            assert x*x+(N-1)*y*y==den
            assert x*x*N <= (4*t+1)**2*den
            large.append(dict(n=n,rounds=t,numerator_bits=(x*x).bit_length(),denominator_bits=den.bit_length(),upper_bound=f'{(4*t+1)**2}/2^{n}'))
    # Reject malformed native opcodes, aliasing, out-of-range indices and trailing bytes.
    width,target,o,d,packet,raw,ops,_=a.plan(st,2,[[1,2]],1)
    bad=[packet[:-1],packet+b'x',b'\x00'*56,
        packet[:56]+a.pack([6,0,0,0])+packet[88:],
        packet[:56]+a.pack([2,1,0,1])+packet[88:],
        packet[:56]+a.pack([1,0,0,width])+packet[88:]]
    for idx,data in enumerate(bad):
        p=subprocess.run([H/'bin/amplification_plan.x86_64'],input=data,capture_output=True)
        assert p.returncode==65 and not p.stdout
        (E/f'refusal_{idx}.u64le').write_bytes(data)
    summary=dict(formulas=len(cases),qvu_runs=len(rows),native_and_independent_oracle_assignments=sum(r['assignments'] for r in oracle_rows),large_exact_cases=len(large),refusals=len(bad),qvu_echo_runs=len(echo_rows),max_echo_error=max(r["max_echo_error"] for r in echo_rows),wide=wide,max_amplitude_error=max(r['max_amplitude_error'] for r in rows),max_auxiliary_probability=max(r['auxiliary_probability'] for r in rows),oracle=oracle_rows,rows=rows,echo=echo_rows,large=large)
    (E/'verification.json').write_text(json.dumps(summary,indent=2)+'\n')
    print(json.dumps({k:v for k,v in summary.items() if k not in ('oracle','rows','large','echo')},indent=2))
if __name__=='__main__':verify(Path(sys.argv[1]) if len(sys.argv)>1 else a.DEFAULT,Path(sys.argv[2]) if len(sys.argv)>2 else None)
