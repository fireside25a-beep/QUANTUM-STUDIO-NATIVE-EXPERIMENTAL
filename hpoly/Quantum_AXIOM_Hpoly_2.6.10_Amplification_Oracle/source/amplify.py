"""Native ANF64 composition of a clean 3-CNF phase oracle with diffusion.

The existing Studio formula front end supplies reversible gates, ANF64 emits
the schedule, and original AXQIR/QVU executes it. No SAT solver participates
in construction. Exact reference simulation is in the independent tests.
"""
import argparse,importlib.util,struct,subprocess,time,json,hashlib
from pathlib import Path
HERE=Path(__file__).resolve().parents[1]
DEFAULT=HERE.parent/'Quantum_AXIOM_Hpoly_Publication_2.6.3'
MAGIC=1364346676
def bind(base=DEFAULT):
    base=Path(base).resolve()
    spec=importlib.util.spec_from_file_location('studio_integration',base/'source/studio_integration.py')
    mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod);mod.bind(base)
    return mod
def pack(v):return struct.pack('<'+'Q'*len(v),*v)
def records(data):return list(struct.iter_unpack('<QQQQ',data))
def run(args,data=b''):
    st=time.perf_counter_ns();p=subprocess.run([str(a) for a in args],input=data,capture_output=True,check=True)
    return p.stdout,time.perf_counter_ns()-st
def H(t):return (4,0,0,t)
def Z(t):return (5,0,0,t)
def X(t):return (1,0,0,t)
def compile_blocks(st,n,cs):
    if n<0:raise ValueError('Negative width')
    if any(len(c)>3 or any(not 1<=abs(x)<=n for x in c) for c in cs):raise ValueError('Invalid 3-CNF')
    base,target,oracle=st.r.predicate_program(n,cs)
    width=base+max(0,n-3)
    if n==0:return width,target,[tuple(x) for x in oracle],[]
    d=[H(j) for j in range(n)]+[X(j) for j in range(n)]
    if n==1:d+=[Z(0)]
    else:d+=[H(n-1)]+st.r.mcx(list(range(n-1)),n-1,list(range(base,width)))+[H(n-1)]
    d += [X(j) for j in range(n)]+[H(j) for j in range(n)]
    # H X phase-on-all-ones X H is negative of reflection about |s>.
    # Add an exact global -1 (XZXZ) so amplitudes match the recurrence.
    d += [X(0),Z(0),X(0),Z(0)]
    return width,target,[tuple(x) for x in oracle],[tuple(x) for x in d]
def plan(st,n,cs,t):
    if not 0<=t<2**32:raise ValueError('rounds outside u32 ABI')
    width,target,o,d=compile_blocks(st,n,cs)
    inp=pack([MAGIC,n,width,target,len(o),len(d),t]+[v for row in o+d for v in row])
    raw,ns=run([HERE/'bin/amplification_plan.x86_64'],inp)
    ops=records(raw)
    return width,target,o,d,inp,raw,ops,ns
def lower(st,ops):
    gates=[]
    for op,a,b,t in ops:
        if op in (4,5):gates.append(('H' if op==4 else 'Z',t,0))
        else:gates+=st.lower([(op,a,b,t)])
    return gates
def invoke(st,n,cs,t,out,echo=False):
    out=Path(out);out.mkdir(parents=True,exist_ok=True)
    width,target,o,d,inp,raw,ops,ns=plan(st,n,cs,t)
    expected=[H(i) for i in range(n)]+(o+[Z(target)]+o[::-1]+d)*t
    assert ops==expected
    assert run([HERE/'bin/amplification_plan.x86_64'],inp)[0]==raw
    gates=lower(st,ops+ops[::-1] if echo else ops)
    if not gates:gates=[("X",target,0),("X",target,0)] # exact no-op for empty circuit ABI
    ir=(f'AXQIR 1 DENSE {width} 1 0\n'+''.join(f'{op} {a} {b} 0\n' for op,a,b in gates)+'END\n').encode()
    (out/'formula.cnf').write_bytes(st.s.cnf(n,cs))
    (out/'planner_input.u64le').write_bytes(inp);(out/'planner_output.u64le').write_bytes(raw)
    (out/'circuit.axqir').write_bytes(ir)
    compiler=st.root/'r3/build/r3/axqirc.x86_64'
    compiled,cns=run([compiler],ir)
    assert run([compiler],ir)[0]==compiled
    (out/'circuit.qvb').write_bytes(compiled);(out/'replay.u32le').write_bytes(b'')
    runner=st.root/'r3/engine/native/dense/bin/native_q_execute'
    args=[runner,out/'circuit.qvb',out/'replay.u32le','--trace']
    trace,ens=run(args)
    assert run(args)[0]==trace
    (out/'qvu.trace').write_bytes(trace)
    amps={}
    for line in trace.decode().splitlines():
        if line.startswith('QVU_AMP '):
            v=dict(x.split('=') for x in line.split()[1:])
            amps[int(v['index'])]=complex(int(v['re']),int(v['im']))/2**30
    if not amps:raise RuntimeError('No QVU amplitudes')
    return amps,dict(n=n,clauses=len(cs),width=width,rounds=t,oracle_gates=len(o),diffusion_gates=len(d),primitive_gates=len(ops),lowered_gates=len(gates),plan_ns=ns,compile_ns=cns,execution_ns=ens,trace_sha256=hashlib.sha256(trace).hexdigest())
def main():
    p=argparse.ArgumentParser();p.add_argument('cnf',type=Path);p.add_argument('--rounds',type=int,required=True);p.add_argument('--out',type=Path,required=True);p.add_argument('--base',type=Path,default=DEFAULT);a=p.parse_args()
    st=bind(a.base);n,cs=st.s.parse_cnf(a.cnf.read_bytes());amps,r=invoke(st,n,cs,a.rounds,a.out)
    print(json.dumps(r,indent=2))
if __name__=='__main__':main()
