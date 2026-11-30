from pathlib import Path
import subprocess,time,statistics,json,sys,struct
a=Path(__file__).resolve().parents[1];d=Path(sys.argv[1]);b=a/'bin/affine_bridge.x86_64';old=Path(sys.argv[2])
rows=[]
for f in sorted((a/'inputs').glob('live*.axaf'))+sorted((a/'evidence/affine_suite').glob('wide*.axaf')):
 inp=f.read_bytes();p=subprocess.run([old],input=inp,capture_output=True);q=subprocess.run([b],input=inp,capture_output=True)
 assert p.returncode==q.returncode==0 and p.stdout==q.stdout,f
 timings=[[],[]]
 for j in range(30):
  for i in (j%2,1-j%2):
   t=time.monotonic_ns();r=subprocess.run([[old,b][i]],input=inp,capture_output=True);timings[i].append((time.monotonic_ns()-t)/1e6)
   assert r.stdout==q.stdout
 rows.append(dict(case=f.stem,old_ms=statistics.median(timings[0]),new_ms=statistics.median(timings[1]),runs_per_variant=30,identical_bytes=len(q.stdout)))
for session in (d/'canonical_studio/evidence').glob('session_0*'):
 receipt=struct.unpack('<9Q',(session/'session.receipt').read_bytes())
 for name,bit in [('cycle',receipt[0]),('wide',int(receipt[6]!=0))]:
  stem='cyclic' if name=='cycle' else 'wide'
  p=subprocess.run([b],input=(a/'inputs'/f'live_{stem}_{bit}.axaf').read_bytes(),capture_output=True)
  assert p.returncode==0 and p.stdout==(session/(name+'.axqs')).read_bytes()
(a/'evidence/affine_optimization.json').write_text(json.dumps(rows,indent=2)+'\n')
print(rows)
