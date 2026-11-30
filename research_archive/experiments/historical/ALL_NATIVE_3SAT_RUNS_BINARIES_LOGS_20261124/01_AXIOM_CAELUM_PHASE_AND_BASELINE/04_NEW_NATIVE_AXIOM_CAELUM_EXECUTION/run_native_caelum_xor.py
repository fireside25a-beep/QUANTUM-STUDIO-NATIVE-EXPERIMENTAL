#!/usr/bin/env python3
"""Native CAELUM ABI 1.3, bounded 3-variable polynomial discover/replay/export.
A small-degree scientific regression, NOT a general 3SAT solver or extrapolation to 500 variables.
"""
import pathlib,subprocess,itertools,json,math,hashlib,time,os
P=pathlib.Path(__file__).resolve().parent/'caelum_3var'
P.mkdir(exist_ok=True)
C=pathlib.Path(os.environ.get('CAELUM_PORT_BIN','/mnt/data/NP_3SAT_RECOVERED_20261121/03_NATIVE_REGRESSIONS/CAELUM-0.4.1-linux-x86_64/native/bin/caelum-port'))

def energy(a,b,c):return 3-2*(a+b+c)+2*(a*b+a*c+b*c)

def call(label,argv):
 t=time.perf_counter_ns()
 r=subprocess.run([str(C),*map(str,argv)],capture_output=True,timeout=25)
 t=(time.perf_counter_ns()-t)/1e6
 (P/(label+'.stdout')).write_bytes(r.stdout)
 (P/(label+'.stderr')).write_bytes(r.stderr)
 return {'label':label,'argv':[str(x) for x in argv], 'exit':r.returncode,'wall_ms':round(t,3),'stdout':r.stdout.decode(errors='replace')[:2000],'stderr':r.stderr.decode(errors='replace')[:1500]}

vals=[0,.25,.5,.75,1]
rows=[(a,b,c,energy(a,b,c)) for a,b,c in itertools.product(vals,repeat=3)]
data=P/'frustrated_xor_125.csv';data.write_text(''.join(','.join(format(v,'.17g') for v in row)+'\n' for row in rows))
rec=P/'law.cpr'; model=P/'law.cpm'; basis=P/'law.basis'
results=[call('discover',['lab-discover',data,2,'12345',rec])]
if results[0]['exit']==0:
 results += [call('replay',['lab-replay',data,rec]),call('export',['lab-export',data,rec,model,basis])]
if results[-1]['exit']==0 and model.exists() and basis.exists():
 for a,b,c in itertools.product((0,1),repeat=3):
  results.append(call(f'predict_{a}{b}{c}',['lab-predict-export',model,basis,a,b,c]))
report={'engine':'CAELUM 0.4.1 native C ABI 1.3', 'task':'3-variable polynomial frustration energy discovery, bounded model', 'not_sat_solver':True,'inputs':3, 'train_rows':len(rows),'cases':results,'source_dataset_sha256':hashlib.sha256(data.read_bytes()).hexdigest()}
(P/'results.json').write_text(json.dumps(report,indent=2)+'\n')
for r in results:print(json.dumps(r),flush=True)
