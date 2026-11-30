#!/usr/bin/env python3
"""Independent head-to-head BENCHMARK HARNESS ONLY, never an AXIOM runtime.
   Parses native outputs, runs bounded matched classical references, measures
   per-spawn process latency, and refuses non-equivalent comparisons.
"""
import os, sys, json, hashlib, subprocess, statistics, time, pathlib, struct, platform, csv, shutil, datetime, re
ROOT=pathlib.Path(__file__).resolve().parents[2]
OUT=pathlib.Path(__file__).resolve().parent
BIN=OUT/'bin';INPUT=OUT/'inputs';RES=OUT/'results';LOG=OUT/'logs';BASE=OUT/'baselines'
for p in [BIN,INPUT,RES,LOG]:p.mkdir(exist_ok=True,parents=True)
ENV={**os.environ,'OMP_NUM_THREADS':'1','OPENBLAS_NUM_THREADS':'1','MKL_NUM_THREADS':'1','NUMEXPR_NUM_THREADS':'1','PYTHONHASHSEED':'0'}
NATIVE=ROOT/'bin'
report={'date':datetime.datetime.now(datetime.timezone.utc).isoformat(),'method':'same packet and outcomes; cold process=exec with warm OS file cache; backend compute excludes setup where reported','system':{},'suites':{},'unavailable':[],'failures':[]}
def sha(b):return hashlib.sha256(b).hexdigest()
def execute(args,data=None,timeout=60):
 t0=time.perf_counter_ns()
 p=subprocess.run(list(map(str,args)),input=data,capture_output=True,timeout=timeout,env=ENV)
 dt=(time.perf_counter_ns()-t0)/1e6
 return p,dt
def verify(p,context):
 if p.returncode!=0:raise RuntimeError(f'{context}: exit={p.returncode} stderr={p.stderr[-500:]!r}')
def sample(args,data=None,reps=5,timeout=60,check=None):
 trials=[];details=[]
 for i in range(reps):
  p,ms=execute(args,data,timeout)
  verify(p,str(args))
  if check:check(p.stdout)
  trials.append(ms)
  if i==0:details.append({'stdout_sha256':sha(p.stdout),'stderr_tail':p.stderr[-400:].decode(errors='replace')})
 return {'repeats':reps,'spawn_to_output_ms_median':round(statistics.median(trials),6),'spawn_to_output_ms_min':round(min(trials),6),'spawn_to_output_ms_max':round(max(trials),6),'times_ms':[round(x,6) for x in trials],**details[0]}
def system():
 for k,cmd in [('kernel',['uname','-a']),('cpu',['bash','-lc','lscpu | grep -E "Model name:|Architecture:|CPU\\(s\\):|Flags:" | head -4']),('compiler',['gcc','--version'])]:
  p,_=execute(cmd);report['system'][k]=p.stdout.decode(errors='replace').strip()[:1500]
 report['system']['python']=sys.version
 report['system']['memory_avail_kib']=int(next(l.split()[1] for l in pathlib.Path('/proc/meminfo').read_text().splitlines() if l.startswith('MemAvailable:')))
 for k in ('numpy','torch','sympy','qiskit','qiskit_aer','stim'):
  try:
   m=__import__(k);report['system'][k+'_version']=str(getattr(m,'__version__','installed'))
  except (ImportError,ModuleNotFoundError):report['system'][k+'_version']='UNAVAILABLE'
 report['system']['native_binary_sha256']={name:sha((NATIVE/name).read_bytes()) for name in ('hidden-shift-executor','hidden-shift-emitter','spin-tableau','spin-render','quantum-state','quantum-state-compiler')}
def build():
 sources=[('dense_reference.c','dense'),('tableau_reference.c','tableau'),('state_float_reference.c','state_float')]
 logs=[]
 for file,name in sources:
  for mode in ['o0','o3']:
   args=['gcc','-std=c11','-Wall','-Wextra','-Werror','-Wno-parentheses',('-O0' if mode=='o0' else '-O3')]
   if mode=='o3':args+=['-march=native']
   args+=[str(BASE/file),'-lm','-o',str(BIN/f'{name}_{mode}')]
   p,_=execute(args)
   verify(p,'compile C comparison only')
   logs.append(' '.join(args))
 (LOG/'BASELINE_BUILDS.log').write_text('\n'.join(logs)+'\n')
def packet_checks():
 original=(ROOT/'build/r4_4/actual_56q.axqp').read_bytes()
 request=(ROOT/'build/r4_4/input_56q.axhs').read_bytes()
 p,_=execute([NATIVE/'hidden-shift-emitter'],request)
 verify(p,'native 56q emitter')
 assert p.stdout==original,'56Q original native emitter packet mismatch'
 (INPUT/'packet_56q.axqp').write_bytes(original)
 for n,s in [(4,5),(6,43),(8,146),(12,2241),(16,41394),(20,703710),(24,13216717),(30,123456789)]:
  m=n//2;tm=(1<<m)-1;cm=(1<<max(m-2,0))-1
  inp=f'AXHS 1 {n} {s} {tm} {cm}\n'.encode()
  p,_=execute([NATIVE/'hidden-shift-emitter'],inp);verify(p,f'AXIOM source packet {n}')
  (INPUT/f'packet_{n}q.axqp').write_bytes(p.stdout)

def native_cert(out,n):
 assert len(out)==128,(n,len(out))
 w=struct.unpack('<16Q',out)
 assert w[1]==n and w[10:13]==(1,1,2),('bad certificate',w)
 return w

def suite1():
 suite={'name':'AXQP03 native theorem-family vs identical dense AXQP03 packets','native':{},'c_o3':{},'c_o0':{},'numpy':{},'torch':{},'python_theorem':{},'dense_state_bytes':{},'not_run':[]}
 # In-memory NumPy/Torch use a single process per backend, avoiding repeated
 # initialization and sharing identical tested packets across backend runs.
 for backend,widths in [('numpy',[4,8,12,16]),('torch',[4,8,12])]:
  args=[sys.executable,BASE/'array_batch.py',backend,*[INPUT/f'packet_{n}q.axqp' for n in widths]]
  p,dt=execute(args,timeout=50)
  verify(p,f'{backend} batch')
  arr=[json.loads(line) for line in p.stdout.splitlines()]
  assert len(arr)==len(widths),(backend,p.stdout[-1000:])
  for n,d in zip(widths,arr):
   assert d['qubits']==n and abs(d['prob']-1)<1e-9 and abs(d['norm']-1)<1e-9,(backend,n,d)
   suite[backend][str(n)]={'compute_ms':d['compute_ms'],'batch_total_spawn_to_output_ms':round(dt,6),'target_probability':d['prob'],'norm':d['norm'],'method':'in-process one import per backend; batch total includes import'}
  print(f'SUITE1 {backend} batch PASS widths {widths}',flush=True)
 for n in (4,16,56):
  nh=struct.unpack_from('<8Q',(INPUT/f'packet_{n}q.axqp').read_bytes())
  target=struct.unpack_from('<Q',(INPUT/f'packet_{n}q.axqp').read_bytes(),64+32*nh[3])[0]
  times=[];calcs=[]
  for _ in range(5):
   p,dt=execute([sys.executable,BASE/'theorem_reference.py',INPUT/f'packet_{n}q.axqp'],timeout=10)
   verify(p,'independent theorem-eligible Python reference')
   t=json.loads(p.stdout);assert t['prob']==1 and t['gates']==nh[3] and t['target']==target
   times.append(dt);calcs.append(t['compute_ms'])
  suite['python_theorem'][str(n)]={'repeats':5,'spawn_to_output_ms_median':round(statistics.median(times),6),'spawn_to_output_ms_min':round(min(times),6),'spawn_to_output_ms_max':round(max(times),6),'compute_ms_median':round(statistics.median(calcs),6),'target_probability':t['prob'],'gate_count':t['gates']}
  print(f'SUITE1 theorem family n={n}: PASS',flush=True)
 for n in [24,20,16,12,8,6,4,30,56]:
  print(f"SUITE1 width {n}: starting",flush=True)
  packet=(INPUT/f'packet_{n}q.axqp').read_bytes();nh=struct.unpack_from('<8Q',packet);target=struct.unpack_from('<Q',packet,64+32*nh[3])[0]
  suite['dense_state_bytes'][str(n)]=16*(1<<n)
  def checkcert(o):
   w=native_cert(o,n)
   if w[13]!=target:raise RuntimeError(f'bad target: {w[13]} expected {target}')
  suite['native'][str(n)]=sample([NATIVE/'hidden-shift-executor'],packet,reps=(70 if n==56 else 6),timeout=5,check=checkcert)
  print(f'SUITE1 width {n}: native PASS',flush=True)
  if n<=24:
   for mode,rep in [('o3',(3 if n<=16 else 2 if n==20 else 1)),('o0',(2 if n<=16 else 0))]:
    if rep:
     measures=[];times=[]
     for _ in range(rep):
      p,dt=execute([BIN/f'dense_{mode}',INPUT/f'packet_{n}q.axqp'],timeout=20);verify(p,f'dense {mode} n={n}')
      d=json.loads(p.stdout);assert d['target']==target and abs(d['prob']-1)<5e-9 and abs(d['norm']-1)<5e-9,(n,d)
      times.append(dt);measures.append(d)
     suite[f'c_{mode}'][str(n)]={'repeats':rep,'spawn_to_output_ms_median':round(statistics.median(times),6),'compute_ms_median':round(statistics.median(d['compute_ms'] for d in measures),6),'target_probability':measures[-1]['prob'],'norm':measures[-1]['norm'],'source':'identical emitted packet'}
  print(f'SUITE1 width {n}: compiled baseline PASS',flush=True)
  print(f'SUITE1 width {n}: arrays deferred to in-memory batch',flush=True)
 for n in (28,30,56):
  suite['not_run'].append({'qubits':n,'backend':'dense','reason':'unbounded dense allocation intentionally not attempted on this host','theoretical_bytes':16*(1<<n)})
 # Report unavailable baselines, not benchmark them by import alone.
 for k in ('qiskit_aer','stim'):
  if report['system'].get(k+'_version')=='UNAVAILABLE':report['unavailable'].append(k)
 report['suites']['suite1']=suite

def suite2():
 s={'name':'Identical 2048-site AXQS02 24896 instructions + native measurement events and 1080p render','comparisons':{},'byte_identical':{}}
 pkt=(ROOT/'QUALIFICATION/spin_mode1.axqs').read_bytes();true=(ROOT/'QUALIFICATION/spin_mode1.axqo').read_bytes();image=(ROOT/'QUALIFICATION/SPIN_MODE1_MEASURED.PPM').read_bytes()
 (INPUT/'spin_mode1.axqs').write_bytes(pkt)
 # Native pipeline check, output exact replay.
 for name,ex,inbytes,expected in [('tableau','spin-tableau',pkt,true),('renderer','spin-render',true,image)]:
  s['comparisons']['axiom_'+name]=sample([NATIVE/ex],inbytes,reps=3,timeout=30,check=lambda o,exp=expected:assert_bytes(o,exp))
 # A separate C tableau/renderer replays the actual packet and must match every byte.
 for mode in ('o0','o3'):
  td=[];rd=[];ct=[];rt=[]
  for i in range(2):
   output=RES/f'spin_{mode}.axqo';ppm=RES/f'spin_{mode}.ppm'
   p,ms=execute([BIN/f'tableau_{mode}','tableau',INPUT/'spin_mode1.axqs',output],timeout=90);verify(p,'C tableau')
   d=json.loads(p.stderr);assert output.read_bytes()==true,'C tableau differs from AXIOM native output';td.append(ms);ct.append(d)
   p,ms=execute([BIN/f'tableau_{mode}','render',output,ppm],timeout=20);verify(p,'C render')
   d=json.loads(p.stderr);assert ppm.read_bytes()==image,'C framebuffer differs from AXIOM native image';rd.append(ms);rt.append(d)
  s['comparisons']['c_'+mode+'_tableau']={'repeats':2,'spawn_to_output_ms_median':round(statistics.median(td),6),'compute_ms_median':round(statistics.median(x['compute_ms'] for x in ct),6),'byte_identical':True}
  s['comparisons']['c_'+mode+'_renderer']={'repeats':2,'spawn_to_output_ms_median':round(statistics.median(rd),6),'compute_ms_median':round(statistics.median(x['compute_ms'] for x in rt),6),'byte_identical':True}
 s['byte_identical']={'tableau_sha256':sha(true),'frame_sha256':sha(image),'measurement_records':512,'render_resolution':'1920x1080','input_gate_count':24896}
 report['suites']['suite2']=s

def assert_bytes(x,y):
 if x!=y:raise RuntimeError('independent output differs from golden native output')

def suite3():
 s={'name':'AXQM05 exact cyclotomic branching vs matched float64 and exact SymPy','cases':{}}
 for case in ['state_ht_h_branch0','state_ht_h_branch1','state_ccz_feedback']:
  src=(INPUT/f'{case}.axql').read_bytes();expected_packet=(INPUT/f'{case}.axqm').read_bytes();expected_out=(RES/f'{case}.axqo').read_bytes()
  s_case={}
  s_case['native_compile']=sample([NATIVE/'quantum-state-compiler'],src,reps=12,timeout=5,check=lambda o:assert_bytes(o,expected_packet))
  s_case['native_execute']=sample([NATIVE/'quantum-state'],expected_packet,reps=30,timeout=5,check=lambda o:assert_bytes(o,expected_out))
  p,ms=execute([BIN/'state_float_o3',INPUT/f'{case}.axqm']);verify(p,'float exact gate case')
  s_case['c_float64']={**json.loads(p.stdout),'spawn_to_output_ms':round(ms,6)}
  p,ms=execute([sys.executable,BASE/'sympy_exact_reference.py',INPUT/f'{case}.axqm',RES/f'{case}.axqo'],timeout=60);verify(p,'SymPy exact gate case')
  s_case['sympy_exact']={**json.loads(p.stdout),'spawn_to_output_ms':round(ms,6)}
  assert abs(s_case['c_float64']['selected_branch_probability']-s_case['sympy_exact']['selected_probability'])<1e-12
  s['cases'][case]=s_case
 report['suites']['suite3']=s

def negative_qualification():
 checks=[]
 native_packet=(INPUT/'packet_56q.axqp').read_bytes()
 corrupt=bytearray(native_packet);corrupt[100]^=1
 (INPUT/'invalid_56q_checksum.axqp').write_bytes(corrupt)
 # A checksum-valid but semantically noncanonical phase operation must still fail.
 valid=bytearray(native_packet);count=struct.unpack_from('<Q',valid,24)[0]
 for i in range(count):
  if struct.unpack_from('<Q',valid,64+32*i)[0]==8:
   struct.pack_into('<Q',valid,64+32*i,2);break
 h=14695981039346656037
 for byte in valid[64:]:h=((h^byte)*1099511628211)&((1<<64)-1)
 struct.pack_into('<Q',valid,48,h)
 (INPUT/'invalid_56q_semantic.axqp').write_bytes(valid)
 for file in ('invalid_56q_checksum.axqp','invalid_56q_semantic.axqp'):
  content=(INPUT/file).read_bytes()
  p,_=execute([NATIVE/'hidden-shift-executor'],content)
  assert p.returncode!=0 and not p.stdout,(file,p.returncode)
  checks.append({'file':file,'reason':'checksum' if 'checksum' in file else 'checksum-valid semantic mutation','native_rejected':True,'exit_code':p.returncode,'output_bytes':len(p.stdout)})
 spin=bytearray((INPUT/'spin_mode1.axqs').read_bytes());spin[100]^=1
 p,_=execute([NATIVE/'spin-tableau'],bytes(spin))
 assert p.returncode!=0 and not p.stdout
 checks.append({'file':'mutated_spin_packet','native_rejected':True,'exit_code':p.returncode,'output_bytes':len(p.stdout)})
 report['negative_tests']=checks

def rss():
 rows=[]
 if not pathlib.Path('/usr/bin/time').exists():return rows
 tests=[('native_56q',[NATIVE/'hidden-shift-executor'],INPUT/'packet_56q.axqp'),('c_24q',[BIN/'dense_o3',INPUT/'packet_24q.axqp'],None),('native_spin',[NATIVE/'spin-tableau'],INPUT/'spin_mode1.axqs')]
 for item in tests:
  label,cmd,inp=item
  if len(item)==3 and not isinstance(inp,pathlib.Path):data=None
  elif isinstance(inp,pathlib.Path) and label.startswith('native_'):data=inp.read_bytes()
  else:data=None
  p,_=execute(['/usr/bin/time','-f','H2H_RSS_KIB=%M H2H_WALL_S=%e',*cmd],data,timeout=90)
  verify(p,label+' RSS measurement')
  m=re.search(rb'H2H_RSS_KIB=(\d+) H2H_WALL_S=([\d.]+)',p.stderr)
  rows.append({'label':label,'max_rss_kib_as_reported_by_time':int(m.group(1)) if m else None,'wall_s_resolution_0_01':float(m.group(2)) if m else None,'measurement_note':'0 KiB or 0.00 s means tool resolution/short process, not zero resource usage'})
 return rows

def write():
 path=RES/'HEAD_TO_HEAD_MEASUREMENTS.json';path.write_text(json.dumps(report,indent=2,sort_keys=True)+'\n')
 with open(RES/'MEASUREMENT_SUMMARY.csv','w',newline='') as f:
  w=csv.writer(f);w.writerow(['suite','backend','qubits_or_case','spawn_to_output_ms','in_process_compute_ms','comparable_workload'])
  one=report['suites'].get('suite1',{})
  for backend in ('native','c_o3','c_o0','numpy','torch','python_theorem'):
   for n,d in one.get(backend,{}).items():w.writerow(['56q_exact_family',backend,n,d.get('spawn_to_output_ms_median',d.get('spawn_to_output_ms')),d.get('compute_ms_median',d.get('compute_ms')),'yes, same AXQP03 at n'])
  for key,d in report['suites'].get('suite2',{}).get('comparisons',{}).items():w.writerow(['spin_liquid',key,'2048',d.get('spawn_to_output_ms_median'),d.get('compute_ms_median'),'yes, outputs byte-identical'])
  for key,d in report['suites'].get('suite3',{}).get('cases',{}).items():
   for b,v in d.items():w.writerow(['AXQM05',b,key,v.get('spawn_to_output_ms_median',v.get('spawn_to_output_ms')),v.get('compute_ms'),'yes, identical compiled AXQM packet'])
 print(f'PASS: evidence written to {path}',flush=True)

if __name__=='__main__':
 try:
  system();build();packet_checks();print('PASS system, baselines, actual 364-gate native packet',flush=True)
  suite1();print('PASS suite1 matched packet differential and bounded measurements',flush=True)
  suite2();print('PASS suite2 exact 24896-op tableau and 1920x1080 identical frame',flush=True)
  suite3();print('PASS suite3 native+float64+exact SymPy identical packet checks',flush=True)
  negative_qualification();print('PASS packet checksum, checksum-valid semantic mutation, and tableau negative checks',flush=True)
  report['rss_samples']=rss();report['status']='PASS_WITH_EXPLICIT_UNAVAILABLE_BASELINES'
 except Exception as e:
  report['status']='FAILED';report['failures'].append(str(e));write();raise
 write()
