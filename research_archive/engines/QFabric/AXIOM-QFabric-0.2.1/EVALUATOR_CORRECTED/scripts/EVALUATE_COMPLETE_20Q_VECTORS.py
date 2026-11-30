#!/usr/bin/env python3
"""Dump every one of 2^20 amplitudes from three fully separate classical reference implementations.
 None calls any AXIOM binary or library; the inputs are native AXIOM wire-format packets.
"""
import os,sys,subprocess,hashlib,json,time
from pathlib import Path
import numpy as np
E=Path(__file__).resolve().parents[1]
R=E.parent/'Quantum-AXIOM-0.4/evidence/head_to_head_20261113'
V=E/'FULL_COMPLEX_VECTOR_WITNESSES';V.mkdir(exist_ok=True)
source=(R/'baselines/dense_reference.c').read_text()
needle=' double tr=psi[target].r,ti=psi[target].i;'
assert source.count(needle)==1
new=needle+'''
 const char* raw=getenv("AXIOM_EVAL_DUMP");
 if(raw){FILE*d=fopen(raw,"wb"); if(!d||fwrite(psi,sizeof(z),dim,d)!=dim){if(d)fclose(d);return 74;}if(fclose(d)!=0)return 74;}
'''
(V/'dense_reference_dump.c').write_text(source.replace(needle,new))
p=subprocess.run(['gcc','-O3','-march=native','-std=c11','-Wall','-Wextra','-o',str(V/'dense_dump_o3'),str(V/'dense_reference_dump.c'),'-lm'],capture_output=True)
if p.returncode:raise RuntimeError(p.stderr.decode())
arrsrc=(R/'baselines/array_reference.py').read_text()
needle="print(json.dumps(dict(backend=a.backend,qubits=n,gates=head[3],target=tar,compute_ms=round(dt,6),state_bytes=dim*16,amp_re=v.real,amp_im=v.imag,prob=abs(v)**2,norm=norm)))"
assert arrsrc.count(needle)==1
prefix='''import os
if os.environ.get('AXIOM_EVAL_DUMP'):
 if a.backend=='numpy':state.tofile(os.environ['AXIOM_EVAL_DUMP'])
 else:state.detach().cpu().numpy().tofile(os.environ['AXIOM_EVAL_DUMP'])
'''
(V/'array_reference_dump.py').write_text(arrsrc.replace(needle,prefix+needle))
rows=[]
for id,path in [('analytic_H20_T_CCZ',E/'analytical_cases/20q_H_T0_CCZ012_target_7.axqp'),('actual_142_gate_AXQP03_20q',R/'inputs/packet_20q.axqp'),('general_nonclifford_20q_interference',E/'analytical_cases/general_nonclifford_20q_interference.axqp')]:
 data={};arrays={}
 for backend in ('C_O3','NumPy','PyTorch_CPU'):
  dest=V/f'{id}__{backend}.complex128';env={**os.environ,'AXIOM_EVAL_DUMP':str(dest),'OPENBLAS_NUM_THREADS':'1','OMP_NUM_THREADS':'1','MKL_NUM_THREADS':'1'}
  cmd=([V/'dense_dump_o3',path] if backend=='C_O3' else [sys.executable,V/'array_reference_dump.py',path,'--backend','numpy' if backend=='NumPy' else 'torch'])
  t=time.perf_counter_ns();p=subprocess.run(list(map(str,cmd)),env=env,capture_output=True,timeout=75)
  if p.returncode:raise RuntimeError(f'{backend} returned {p.returncode} stdout {p.stdout[-300:]} err {p.stderr[-300:]}')
  if dest.stat().st_size!=1<<20 and dest.stat().st_size!=16*(1<<20):raise AssertionError('wrong vector length')
  arr=np.memmap(dest,dtype=np.complex128,mode='r');assert len(arr)==1<<20
  data[backend]={'process_ms':(time.perf_counter_ns()-t)/1e6,'raw_vector_bytes':dest.stat().st_size,'raw_vector_sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'nonzero_amplitudes_above_1e-10':int(np.count_nonzero(np.abs(arr)>1e-10)),'norm_squared':float(np.vdot(arr,arr).real),'program_output':json.loads(p.stdout)}
  arrays[backend]=arr
  (V/f'{id}__{backend}.json').write_text(json.dumps(data[backend],indent=2)+'\n')
 max_c_np=float(np.max(np.abs(arrays['C_O3']-arrays['NumPy'])))
 max_c_torch=float(np.max(np.abs(arrays['C_O3']-arrays['PyTorch_CPU'])))
 max_np_torch=float(np.max(np.abs(arrays['NumPy']-arrays['PyTorch_CPU'])))
 if max(max_c_np,max_c_torch,max_np_torch)>1e-8:raise AssertionError('full vector mismatch')
 row={'circuit':id,'width':20,'complex_amplitudes_compared':1<<20,'backends':data,'max_amplitude_disagreement':{'C_vs_NumPy':max_c_np,'C_vs_PyTorch':max_c_torch,'NumPy_vs_PyTorch':max_np_torch}}
 rows.append(row)
 print('PASS full complex state check',id, 'max diff',max(max_c_np,max_c_torch,max_np_torch),'nonzero', data['C_O3']['nonzero_amplitudes_above_1e-10'],flush=True)
(V/'FULL_VECTOR_COMPARISON.json').write_text(json.dumps({'status':'PASS','rows':rows,'scope':'All 1,048,576 complex amplitudes compared for each circuit, not only one reported probability'},indent=2)+'\n')
