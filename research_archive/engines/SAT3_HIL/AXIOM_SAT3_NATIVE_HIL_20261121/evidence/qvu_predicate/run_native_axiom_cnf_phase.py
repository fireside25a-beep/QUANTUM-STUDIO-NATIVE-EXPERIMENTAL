#!/usr/bin/env python3
"""Genuine Quantum AXIOM R3 native QVU1 circuit tests for sampled 3-CNF assignments.

No exhaustive enumeration in the scale study. This tests native clause violation
PHASE PARITY (not a SAT solver). It deliberately preserves multi-violation
cancellation as an adversarial negative control. The R3 ANF compiler and Q30
assembly executable are invoked unchanged; tests and generator are external.
"""
import argparse, hashlib, json, pathlib, random, re, subprocess, sys, time, os
from statistics import median

ROOT=pathlib.Path(os.environ.get('AXIOM_R3_ROOT','/mnt/data/NP_3SAT_RECOVERED_20261121/03_NATIVE_REGRESSIONS/Quantum-AXIOM'))
C=ROOT/'build/r3/axqirc.x86_64'
E=ROOT/'engine/native/dense/bin/native_q_execute'
HERE=pathlib.Path(__file__).resolve().parent
SQ=1<<30


def clause_satisfied(c,bits):
    return any(bool(bits[abs(lit)-1])==(lit>0) for lit in c)


def generate(n,seed):
    rng=random.Random(seed); assignment=[rng.getrandbits(1) for _ in range(n)]
    clauses=[]
    for _ in range(round(4.26*n)):
        inds=rng.sample(range(1,n+1),3)
        lits=[k if rng.getrandbits(1) else -k for k in inds]
        if not clause_satisfied(lits,assignment):
            j=rng.randrange(3);lits[j]=-lits[j]
        clauses.append(lits)
    assert all(clause_satisfied(c,assignment) for c in clauses)
    return clauses,assignment


def ccz(q):
    a,b,c=q
    # 4abc = a+b+c - (a xor b) -(a xor c) -(b xor c) +(a xor b xor c).
    # Basis-state T/TDG and CNOT phase polynomial, no ancilla.
    seq=[('T',a,0,0),('T',b,0,0),('T',c,0,0)]
    for j,k in [(a,b),(a,c),(b,c)]:
        seq += [('CX',j,k,0),('TDG',k,0,0),('CX',j,k,0)]
    seq += [('CX',a,c,0),('CX',b,c,0),('T',c,0,0),('CX',b,c,0),('CX',a,c,0)]
    return seq


def make_circuit(n,clauses,bits):
    # For each positive literal, flip its variable so a violated clause maps to all-ones.
    seq=[('X',i,0,0) for i,v in enumerate(bits) if v]
    for cl in clauses:
        positives=[abs(l)-1 for l in cl if l>0]
        seq += [('X',i,0,0) for i in positives]
        seq += ccz([abs(l)-1 for l in cl])
        seq += [('X',i,0,0) for i in positives]
    return seq


def write_run(tag,n,clauses,bits,max_seconds=20):
    seq=make_circuit(n,clauses,bits)
    if len(seq)>4096: return {'case':tag,'n':n,'m':len(clauses),'status':'compiler_ops_limit','ops':len(seq)}
    expected_violations=sum(not clause_satisfied(c,bits) for c in clauses)
    expected_sign=-1 if expected_violations%2 else +1
    src=f'AXQIR 1 DENSE {n} 1 0\n'+''.join(f'{op} {a} {b} {c}\n' for op,a,b,c in seq)+'END\n'
    f=HERE/'circuits'/f'{tag}.axqir'; f.write_text(src)
    t0=time.perf_counter_ns()
    cp=subprocess.run([str(C)],input=src.encode(),capture_output=True,timeout=10)
    compile_ms=(time.perf_counter_ns()-t0)/1e6
    (HERE/'logs'/f'{tag}.compile.stderr').write_bytes(cp.stderr)
    if cp.returncode:
        return {'case':tag,'n':n,'m':len(clauses),'status':'compile_failed','returncode':cp.returncode,'ops':len(seq),'compile_ms':compile_ms}
    packet=HERE/'packets'/f'{tag}.qvb'; packet.write_bytes(cp.stdout)
    t0=time.perf_counter_ns()
    try: run=subprocess.run([str(E),str(packet)],capture_output=True,timeout=max_seconds)
    except subprocess.TimeoutExpired:
        return {'case':tag,'n':n,'m':len(clauses),'ops':len(seq),'status':'timeout','limit_s':max_seconds,'compile_ms':compile_ms}
    run_ms=(time.perf_counter_ns()-t0)/1e6
    (HERE/'logs'/f'{tag}.execute.stdout').write_bytes(run.stdout)
    (HERE/'logs'/f'{tag}.execute.stderr').write_bytes(run.stderr)
    match=re.search(rb'^QVU_FINAL qubits=(\d+) cbits=(\d+) operations=(\d+) classical=(\d+) norm=(\d+)',run.stdout,re.M)
    amps=re.findall(rb'^QVU_AMP index=(\d+) re=(-?\d+) im=(-?\d+)',run.stdout,re.M)
    index=sum(v<<i for i,v in enumerate(bits)); nonzero=[]
    for ai,ar,im in amps:
        if int(ar) or int(im):nonzero.append((int(ai),int(ar),int(im)))
    one=(len(nonzero)==1 and nonzero[0][0]==index)
    real=(nonzero[0][1] if one else None)
    sign=(1 if real>0 else (-1 if real<0 else 0)) if real is not None else None
    status='PASS' if run.returncode==0 and one and sign==expected_sign and match else 'FAIL'
    return {'case':tag,'n':n,'m':len(clauses),'ops':len(seq),'status':status,'compile_ms':round(compile_ms,3),'execute_ms':round(run_ms,3),'violated_clauses':expected_violations,'expected_phase_sign':expected_sign,'actual_phase_sign':sign,'amplitude_re':real,'basis_index':index,'nonzero_amplitudes':len(nonzero),'packet_sha256':hashlib.sha256(cp.stdout).hexdigest(),'packet_bytes':len(cp.stdout),'returncode':run.returncode}


def main():
    ap=argparse.ArgumentParser();ap.add_argument('--max-seconds',type=int,default=20);args=ap.parse_args()
    d=[]
    # An intentional adversarial control: double violation cancels the phase
    d.append(write_run('duplicate_false_negative_n3',3,[[1,2,3],[1,2,3]],[0,0,0],args.max_seconds))
    # Typical fixed clause hard-density planted instances with exactly ONE supplied satisfying witness.
    # This checks a sampled assignment, NOT searches for that witness.
    for n in [3,6,9,12,16,20]:
        clauses,bits=generate(n,20261121+n)
        d.append(write_run(f'planted_assignment_n{n}',n,clauses,bits,args.max_seconds))
    # A few altered unsatisfied assignments, not enumerated state space.
    for n in [3,12,20]:
        clauses,bits=generate(n,20261121+n);bits=bits.copy()
        bits[0]^=1;bits[n//2]^=1
        d.append(write_run(f'perturbed_assignment_n{n}',n,clauses,bits,args.max_seconds))
    out={'engine':'Quantum AXIOM R3 ANF64 QVU1 native compiler + x86-64 Q30 executor','not_sat_solver':True,'scoped_width_limit':20,'generator':'planted 3-CNF with m=round(4.26n), control double violation','results':d}
    (HERE/'results.json').write_text(json.dumps(out,indent=2)+'\n')
    for r in d: print(json.dumps(r),flush=True)
    print('Counts',len(d),'PASS',sum(r['status']=='PASS' for r in d),'timeouts',sum(r['status']=='timeout' for r in d))

if __name__=='__main__':main()
