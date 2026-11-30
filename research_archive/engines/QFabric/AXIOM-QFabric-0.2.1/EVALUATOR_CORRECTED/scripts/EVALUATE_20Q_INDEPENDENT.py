#!/usr/bin/env python3
"""Independent evaluator: output-only; no imports of AXIOM source or execution API.
 C/NumPy/PyTorch are EXTERNAL reference paths, never AXIOM runtime.
"""
import os,sys,json,struct,subprocess,time,math,hashlib,platform,statistics
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
H=ROOT.parent/'Quantum-AXIOM-0.4/evidence/head_to_head_20261113'
INPUT=ROOT/'analytical_cases';INPUT.mkdir(exist_ok=True)
OUT=ROOT/'20Q_EXTERNAL_WITNESS';OUT.mkdir(exist_ok=True)
C=H/'bin/dense_o3'
PY=H/'baselines/array_reference.py'
ENV={**os.environ,'OPENBLAS_NUM_THREADS':'1','OMP_NUM_THREADS':'1','MKL_NUM_THREADS':'1'}
def fnv(data):
 h=14695981039346656037
 for b in data:h=(h^b)*1099511628211 & 0xffffffffffffffff
 return h

def mkpacket(n,gates,target):
 data=b''.join(struct.pack('<4Q',*i) for i in gates)+struct.pack('<Q',target)
 return struct.pack('<8Q',56282598955073,3,n,len(gates),64+len(data),1,fnv(data),0)+data

def run(label,cmd,outpath):
 t=time.perf_counter_ns();p=subprocess.run(list(map(str,cmd)),capture_output=True,timeout=70,env=ENV)
 dt=(time.perf_counter_ns()-t)/1e6
 (OUT/f'{label}.stdout').write_bytes(p.stdout);(OUT/f'{label}.stderr').write_bytes(p.stderr)
 if p.returncode:raise Exception(f'{label} exit={p.returncode}: {p.stderr[-500:]}')
 d=json.loads(p.stdout)
 return d,dt

gates=[(1,q,0,0) for q in range(20)]+[(8,0,0,0),(12,0,1,2)]
results=[]
for target in (0,1,7,0xFFFFF):
 packet=mkpacket(20,gates,target);f=INPUT/f'20q_H_T0_CCZ012_target_{target}.axqp';f.write_bytes(packet)
 phase=(complex(1,1)/math.sqrt(2) if target&1 else complex(1,0)) * (-1 if (target&7)==7 else 1)
 expected=phase/1024
 row={'target':target,'n':20,'gates':len(gates),'expected_amp_re':expected.real,'expected_amp_im':expected.imag,'expected_prob':1/(1<<20),'results':{}}
 for backend,cmd in [('C_O3',[C,f]),('NumPy',[sys.executable,PY,f,'--backend','numpy']),('PyTorch_CPU',[sys.executable,PY,f,'--backend','torch'])]:
  d,ms=run(f'{target}_{backend}',cmd,OUT)
  real=float(d['amp_re']);imag=float(d['amp_im']);prob=float(d['prob']);norm=float(d['norm'])
  err=abs(complex(real,imag)-expected)
  if err>1e-10 or abs(prob-1/(1<<20))>1e-12 or abs(norm-1)>1e-8:
   raise AssertionError(f'{backend}, target {target}: err {err}, prob {prob}, norm {norm}')
  row['results'][backend]={'exit':0,'wall_ms':ms,'claimed_vector_bytes':d['state_bytes'],'independently_calculated_amplitude_error':err,'amp_re':real,'amp_im':imag,'prob':prob,'norm':norm,'compute_ms_from_backend':d['compute_ms'],'stdout_sha256':hashlib.sha256((OUT/f'{target}_{backend}.stdout').read_bytes()).hexdigest()}
 results.append(row)
 print('PASS analytically checked 20q target',target, 'C, NumPy and PyTorch CPU',flush=True)
# A stronger 20q check of the ACTUAL shipped packet, including its full non-Clifford sequence.
orig=H/'inputs/packet_20q.axqp'
r={'case':'original_native_emitted_20q_142_gate_program','outputs':{}}
for backend,cmd in [('C_O3',[C,orig]),('NumPy',[sys.executable,PY,orig,'--backend','numpy']),('PyTorch_CPU',[sys.executable,PY,orig,'--backend','torch'])]:
 d,ms=run(f'original_{backend}',cmd,OUT)
 amp=complex(d['amp_re'],d['amp_im']);prob=float(d['prob']);norm=float(d['norm'])
 if abs(amp-1)>5e-9 or abs(norm-1)>5e-8:raise AssertionError(f'actual native packet baseline {backend} amplitude {amp}, norm {norm}')
 r['outputs'][backend]={'wall_ms':ms,'amp_re':amp.real,'amp_im':amp.imag,'prob':prob,'norm':norm,'memory_bytes':d['state_bytes'],'gate_count':d['gates']}
 print('PASS original native packet 20q',backend,flush=True)
# Memory measured by OS separately for C process rather than trusting program output.
p=subprocess.run(['/usr/bin/time','-f','PEAK_RSS_KIB=%M WALL_S=%e',str(C),str(orig)],capture_output=True,timeout=35)
if p.returncode:raise AssertionError('C RSS rerun error')
r['os_memory_observation']=p.stderr.decode().strip()
print('PASS C OS memory tracking',r['os_memory_observation'],flush=True)
Path(ROOT/'ANALYTICAL_20Q_WITNESS_RESULTS.json').write_text(json.dumps({'experimental_programs':results,'actual_20q_packet':r,'method':'independent analytical amplitude checks; separate process outputs captured; no AXIOM calls within references'},indent=2)+'\n')
print('PASS all independent 20-qubit analytical witnesses',flush=True)
