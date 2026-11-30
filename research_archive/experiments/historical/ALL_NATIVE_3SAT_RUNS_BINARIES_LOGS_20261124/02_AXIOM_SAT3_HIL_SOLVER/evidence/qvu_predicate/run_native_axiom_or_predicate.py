#!/usr/bin/env python3
"""Native AXIOM R3 reversible OR-of-two-3SAT-clause-violations, with uncomputation.
Not a solver. All 8 three-bit inputs are *correctness validation*, not a scaling benchmark.
"""
import hashlib, json, pathlib, re, subprocess, time
from run_native_axiom_cnf_phase import ROOT,HERE,C,E,ccz,clause_satisfied,SQ

def ccx(a,b,t):return [('H',t,0,0)] + ccz([a,b,t]) + [('H',t,0,0)]

def make(c1,c2,bits):
    sequence=[('X',i,0,0) for i,b in enumerate(bits) if b]
    for cl,flag in [(c1,4),(c2,5)]:
        ins=[abs(l)-1 for l in cl]
        positive=[abs(l)-1 for l in cl if l>0]
        seq=[('X',i,0,0) for i in positive]
        seq+=ccx(ins[0],ins[1],3)+ccx(3,ins[2],flag)+ccx(ins[0],ins[1],3)
        seq += [('X',i,0,0) for i in positive]
        sequence+=seq
    else:
        # Two logical violation flags: OR = XOR XOR AND, including overlap.
        sequence += [('CX',4,6,0),('CX',5,6,0)] + ccx(4,5,6)
        # Uncompute flags (reverse each clause cleanly after OR output retained).
        for cl,flag in [(c2,5),(c1,4)]:
            ins=[abs(l)-1 for l in cl]
            positive=[abs(l)-1 for l in cl if l>0]
            seq=[('X',i,0,0) for i in positive]
            seq+=ccx(ins[0],ins[1],3)+ccx(3,ins[2],flag)+ccx(ins[0],ins[1],3)
            seq += [('X',i,0,0) for i in positive]
            sequence+=seq
    return sequence

def run():
    formulae={'disjoint':[ [1,2,3],[-1,-2,-3]],'overlap':[ [1,2,3],[1,2,3]]}
    rows=[]
    for name,(c1,c2) in formulae.items():
        for v in range(8):
            bits=[(v>>i)&1 for i in range(3)]
            seq=make(c1,c2,bits)
            src='AXQIR 1 DENSE 7 1 0\n'+''.join(f'{op} {q} {r} {arg}\n' for op,q,r,arg in seq)+'END\n'
            tag=f'boolean_or_{name}_input{v}'
            (HERE/'circuits'/f'{tag}.axqir').write_text(src)
            cp=subprocess.run([str(C)],input=src.encode(),capture_output=True,timeout=5)
            (HERE/'logs'/f'{tag}.compile.stderr').write_bytes(cp.stderr)
            if cp.returncode: raise AssertionError((tag,cp.returncode,cp.stderr))
            pkt=HERE/'packets'/f'{tag}.qvb';pkt.write_bytes(cp.stdout)
            t0=time.perf_counter_ns()
            ex=subprocess.run([str(E),str(pkt)],capture_output=True,timeout=10)
            ms=(time.perf_counter_ns()-t0)/1e6
            (HERE/'logs'/f'{tag}.execute.stdout').write_bytes(ex.stdout)
            (HERE/'logs'/f'{tag}.execute.stderr').write_bytes(ex.stderr)
            mm=re.findall(rb'^QVU_AMP index=(\d+) re=(-?\d+) im=(-?\d+)',ex.stdout,re.M)
            target_bit=0 if clause_satisfied(c1,bits) and clause_satisfied(c2,bits) else 1
            expected=v+(target_bit<<6)
            got=[(int(a),int(b),int(c)) for a,b,c in mm if int(b) or int(c)]
            main=next(((a,b,c) for a,b,c in got if a==expected),None)
            stray=sum(b*b+c*c for a,b,c in got if a!=expected)
            total=sum(b*b+c*c for a,b,c in got)
            leakage_probability=stray/total if total else 1.0
            main_error_q30=abs(abs(main[1])-SQ) if main else None
            valid=ex.returncode==0 and main is not None and main_error_q30<1000 and abs(main[2])<1000 and leakage_probability<1e-11
            row={'case':tag,'expected_satisfied':not bool(target_bit),'status':'PASS' if valid else 'FAIL','expected_basis':expected,'dominant_basis':list(main) if main else None,'residual_amplitudes':len(got)-(1 if main else 0),'leakage_probability':leakage_probability,'main_error_q30':main_error_q30,'gate_count':len(seq),'native_execute_ms':round(ms,3),'qvb_sha256':hashlib.sha256(cp.stdout).hexdigest()}
            rows.append(row)
            print(json.dumps(row),flush=True)
    (HERE/'native_or_results.json').write_text(json.dumps({'scope':'Correct reversible 2-clause 3-CNF predicate on original native AXIOM R3; not search/decision algorithm for arbitrary CNF','rows':rows},indent=2)+'\n')
    assert all(r['status']=='PASS' for r in rows)
    print('Native reversible OR predicate',len(rows),'/',len(rows),'PASS')

if __name__=='__main__':run()
