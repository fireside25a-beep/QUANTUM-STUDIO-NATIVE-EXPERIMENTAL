"""One Quantum AXIOM Studio controller: ANF64 Horn, original affine and frontier routes.
The Python layer is an input/ABI orchestrator. The native ANF executable decides Horn.
LLVM remains an optional *affine reducer*, not the Horn backend.
"""
import argparse,sys,subprocess,struct,hashlib,json,time
from pathlib import Path
R=Path(__file__).resolve().parents[1]
def bind(base):
 global s,r,root
 base=Path(base).resolve();root=base/'studio_dependencies'
 for name in ('studio_hpoly','reversible','frontier','native','independent'):sys.modules.pop(name,None)
 sys.path.insert(0,str(base/'source'))
 import studio_hpoly as s
 sys.path.insert(0,str(root/'non_affine/modules'))
 import reversible as r
 return root
bind(R/'runtime')
MAGIC=1314013521
def normalize(cs):
 return sorted({tuple(sorted(set(c),key=lambda l:(abs(l),l))) for c in cs if not any(-x in c for x in c)})
def horn_rows(n,cs):
 rows=[]
 for cl in normalize(cs):
  pos=[l-1 for l in cl if l>0];neg=[-l-1 for l in cl if l<0]
  if len(pos)>1:return None
  rows.append((pos[0] if pos else n,*neg,*([n]*(3-len(neg)))))
 return rows
def solve_horn(n,cs,out):
 rows=horn_rows(n,cs)
 if rows is None:return None
 out.mkdir(parents=True,exist_ok=True)
 raw=s.pack([MAGIC,n,len(rows),*[v for row in rows for v in row]])
 (out/'horn_input.u64le').write_bytes(raw)
 data,ns=s.require([R/'bin/horn_solver.x86_64'],raw)
 assert data==s.require([R/'bin/horn_solver.x86_64'],raw)[0]
 (out/'horn_output.u64le').write_bytes(data)
 status,sweeps,*a=s.unpack(data)
 assert status in (0,1) and len(a)==n and all(b in (0,1) for b in a) and 1<=sweeps<=n+1
 x=sum(b<<i for i,b in enumerate(a))
 if status:assert s.sat(cs,x)
 res=dict(route='native_anf64_horn',n=n,clauses=len(cs),normalized_clauses=len(rows),status='SAT' if status else 'UNSAT',witness=hex(x) if status else None,exact_count=None,complete=True,branches=[],sweeps=sweeps,packet_sha256=s.sha(raw),result_sha256=s.sha(data),native_runtime_ns=ns)
 s.write(out/'horn_result.json',res)
 return res
def reversible_mark(n,cs,assignments,out):
 out.mkdir(parents=True,exist_ok=True)
 width,target,ops=r.predicate_program(n,cs)
 s.write(out/'reversible_ir.json',dict(abi='ANF64 X/CX/CCX',width=width,target=target,gates=ops))
 total=0;records=[]
 for i in range(0,len(assignments),64):
  xs=assignments[i:i+64];w=r.bitwords(n,xs)+[0]*(width-n)
  w[target]=sum((j%2)<<j for j in range(len(xs)))
  p=out/f'batch_{i//64:04d}';p.mkdir()
  v=r.gate_anf(w,ops);ind=r.gate_native(w,ops)
  assert v==ind==r.gate_ref(w,ops)
  z=r.gate_anf(v,ops[::-1]);assert z==w==r.gate_native(v,ops,True)
  expected=list(w);expected[target]^=sum(int(s.sat(cs,x))<<j for j,x in enumerate(xs))
  # Unused lanes encode all-zero assignment and are checked too.
  if s.sat(cs,0):expected[target]^=((1<<64)-1)^((1<<len(xs))-1)
  assert expected==v
  for name,val in [('input',w),('anf_forward',v),('independent_forward',ind),('anf_inverse',z)]:
   (p/(name+'.u64le')).write_bytes(s.pack(val))
  s.write(p/'assignments.json',[hex(x) for x in xs])
  total+=len(xs);records.append(s.sha(s.pack(v)))
 res=dict(width=width,gates=len(ops),assignments=total,computed_and_uncomputed=True,independent_match=True,sha256=records)
 s.write(out/'receipt.json',res);return res
def toffoli(a,b,t):
 return [('H',t,0),('CX',b,t),('TDG',t,0),('CX',a,t),('T',t,0),('CX',b,t),('TDG',t,0),('CX',a,t),('T',b,0),('T',t,0),('H',t,0),('CX',a,b),('T',a,0),('TDG',b,0),('CX',a,b)]
def lower(ops):
 result=[]
 for op,a,b,t in ops:
  result+= [('X',t,0)] if op==1 else [('CX',a,t)] if op==2 else toffoli(a,b,t)
 return result
def dense_coherent(n,cs,out):
 """Actual original AXQIR compiler + QVU; coherent verifier on all basis amplitudes."""
 out.mkdir(parents=True,exist_ok=True)
 width,target,ops=r.predicate_program(n,cs)
 assert 0<width<=12
 fwd=[('H',i,0) for i in range(n)]+lower(ops)
 inverse=lower(ops[::-1])+[('H',i,0) for i in reversed(range(n))]
 rawseed=out/'replay.u32le';rawseed.write_bytes(b'')
 results=[]
 for label,gates in [('coherent',fwd),('echo',fwd+inverse)]:
  ir=(f'AXQIR 1 DENSE {width} 1 0\n'+''.join(f'{op} {a} {b} 0\n' for op,a,b in gates)+'END\n').encode()
  comp=root/'r3/build/r3/axqirc.x86_64';pck,t=s.require([comp],ir);assert pck==s.require([comp],ir)[0]
  irf=out/(label+'.axqir');irf.write_bytes(ir);pf=out/(label+'.qvb');pf.write_bytes(pck)
  exe=root/'r3/engine/native/dense/bin/native_q_execute'
  trace,dt=s.require([exe,pf,rawseed,'--trace']);assert trace==s.require([exe,pf,rawseed,'--trace'])[0]
  (out/(label+'.trace')).write_bytes(trace)
  amps={}
  for l in trace.decode().splitlines():
   if l.startswith('QVU_AMP '):
    v=dict(x.split('=') for x in l.split()[1:]);amps[int(v['index'])]=complex(int(v['re']),int(v['im']))/(1<<30)
  expected={x|(int(s.sat(cs,x))<<target):2**(-n/2) for x in range(1<<n)} if label=='coherent' else {0:1}
  error=max(abs(amps.get(x,0)-expected.get(x,0)) for x in set(expected)|set(amps))
  assert error<2e-6,(label,error)
  results.append(dict(mode=label,width=width,gates=len(gates),max_amplitude_error=error,trace_sha256=s.sha(trace),compile_ns=t,execute_ns=dt))
 s.write(out/'receipt.json',results)
 return results
def controller(n,cs,out,selectors=None,backend='anf64',allow_frontier=False):
 out.mkdir(parents=True,exist_ok=True);(out/'formula.cnf').write_bytes(s.cnf(n,cs))
 result=solve_horn(n,cs,out/'horn')
 if result is None:
  B=selectors if selectors is not None else s.discover(n,cs,1) if n<=16 else []
  if B is not None:result,t=s.analyze(n,cs,B,backend=backend,dual=True,out=out/'affine')
  else:result=dict(status='UNRECOGNIZED',witness=None,complete=False)
  if not result['complete'] and allow_frontier:result=s.frontier_route(root,n,cs,out/'frontier')
  if result.get('route') is None:result['route']='original_scope_affine'
 s.write(out/'result.json',result)
 if result.get('witness') is not None:s.studio(root,n,cs,result,out/'studio')
 return result
def main():
 p=argparse.ArgumentParser();p.add_argument('--cnf',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--base',type=Path,default=R/'runtime');p.add_argument('--selectors',type=int,nargs='*');p.add_argument('--backend',choices=['anf64','llvm'],default='anf64');p.add_argument('--frontier-fallback',action='store_true');a=p.parse_args()
 bind(a.base);n,cs=s.parse_cnf(a.cnf.read_bytes());res=controller(n,cs,a.output,a.selectors,a.backend,a.frontier_fallback);print(res['status'],res['route'],res.get('witness'))
if __name__=='__main__':main()
