"""Independent validator. Executes the public native packet compiler and original
tableau engine; enumerates small supports without trusting either executable."""
from pathlib import Path
import sys,struct,subprocess,random,json,time,itertools
T=Path(__file__).resolve().parents[1];R=Path(sys.argv[1]).resolve()
B=T/'bin/affine_bridge.x86_64';Q=R/'engines/QFabric/AXIOM-QFabric-0.2.1/Quantum-AXIOM-0.4/bin/quantum-tableau-optin'
D=T/'evidence/affine_suite';D.mkdir(exist_ok=True)
def pack(n,rows):
 return struct.pack('<4Q',0x0030333246415841,n,len(rows),0)+b''.join(struct.pack('<33Q',*[(a>>(64*i))&((1<<64)-1) for i in range(32)],b) for a,b in rows)
def check(n,rows,name,save=False):
 inp=pack(n,rows);start=time.monotonic_ns();r=subprocess.run([B],input=inp,capture_output=True);gen=(time.monotonic_ns()-start)/1e9
 # Small truth table or independently row-reduced binary Python integers.
 possible=[x for x in range(1<<n) if all((a&x).bit_count()%2==b for a,b in rows)] if n<=9 else None
 echelon={}
 inconsistent=False
 for a,b in rows:
  while a:
   p=a.bit_length()-1
   if p not in echelon:echelon[p]=(a,b);break
   v,w=echelon[p];a^=v;b^=w
  else:
   if b:inconsistent=True
 if possible is not None:assert inconsistent==(not possible)
 if r.returncode==20:
  assert inconsistent and len(r.stdout)==24 and r.stdout[:8]==b'AXUNSAT\0'
  mask=int.from_bytes(r.stdout[8:],'little');assert mask and mask>>len(rows)==0
  a=b=0
  for i,(x,y) in enumerate(rows):
   if mask>>i&1:a^=x;b^=y
  assert (a,b)==(0,1)
  native=subprocess.run([T/'bin/affine_certificate_check.x86_64'],input=inp+r.stdout,capture_output=True)
  assert native.returncode==0 and native.stdout==b'AXCHECK OK\n'
  if save:(D/(name+'.cert')).write_bytes(r.stdout)
  return dict(name=name,width=n,rows=len(rows),outcome='UNSAT_CERTIFIED',generation_seconds=gen)
 assert not inconsistent and r.returncode==0,(name,n,r.returncode)
 h=struct.unpack_from('<8Q',r.stdout);assert h[0]==55183137658945 and h[2]==n+1 and h[4]==len(r.stdout)
 ops=[struct.unpack_from('<4Q',r.stdout,64+i*32) for i in range(h[3])]
 # H operations are first and create independent free bits. Count and execute
 # their linear support exhaustively for small instances; no gate simulation oracle.
 hbits=[a for op,a,b,c in ops if op==1]
 assert len(hbits)==n-len(echelon) and len(set(hbits))==len(hbits)
 if possible is not None:
  support={0}
  for op,a,b,c in ops:
   if op==8:break
   if op==1:support|={x^(1<<a) for x in support}
   elif op==5:support={x^(1<<a) for x in support}
   elif op==4:support={x^((1<<b) if x>>a&1 else 0) for x in support}
   else:raise AssertionError(op)
  # Prior to first ancilla measurement its value is a function of data.
  assert {x&((1<<n)-1) for x in support}==set(possible)
 start=time.monotonic_ns();z=subprocess.run([Q],input=r.stdout,capture_output=True);execution=(time.monotonic_ns()-start)/1e9
 assert z.returncode==0,(name,z.returncode)
 oh=struct.unpack_from('<8Q',z.stdout);assert oh[2]==n+1 and oh[4]==len(rows)
 events=[struct.unpack_from('<4Q',z.stdout,64+32*i) for i in range(oh[4])]
 assert all(q==n and bit==rows[i][1] and flag==1 for i,(step,q,bit,flag) in enumerate(events)),(name,events)
 native=subprocess.run([T/'bin/affine_certificate_check.x86_64'],input=inp+z.stdout,capture_output=True)
 assert native.returncode==0 and native.stdout==b'AXCHECK OK\n'
 if save:
  (D/(name+'.axaf')).write_bytes(inp);(D/(name+'.axqs')).write_bytes(r.stdout);(D/(name+'.axqo')).write_bytes(z.stdout)
 return dict(name=name,width=n,rows=len(rows),rank=len(echelon),free=len(hbits),gates=h[3],deterministic_checks=len(events),tableau_bytes=oh[7],outcome='SAT_STATE_CHECKED',generation_seconds=gen,execution_seconds=execution)
rng=random.Random(2301);results=[]
for n in range(1,10):
 for k in range(32):
  m=rng.randrange(0,16);rows=[(rng.randrange(1<<n),rng.randrange(2)) for _ in range(m)]
  results.append(check(n,rows,f'small_{n}_{k:02}'))
for n in (80,128,256,512,1024,2047):
 # fully cyclic 4x4 matrix plus long-distance constraints.
 rows=[(a^0,b) for a,b in zip([7,11,13,14],[1,1,0,1])]
 rows += [(sum(1<<i for i in (j,j+1,n-1)),j&1) for j in range(4,min(n-2,84))]
 results.append(check(n,rows,f'wide_{n}',True))
# Contradictory witness and bad packet tests
results.append(check(4,[(7,0),(7,1)],'contradiction',True))
bad=[]
good=pack(4,[(7,1)])
for name,data in [('truncated',good[:-1]),('trailing',good+b'\0'),('magic',b'X'+good[1:]),('reserved',good[:24]+struct.pack('<Q',1)+good[32:]),('padding',pack(4,[(16,0)])),('rhs',pack(4,[(7,2)]))]:
 p=subprocess.run([B],input=data,capture_output=True);assert p.returncode==65 and not p.stdout
 bad.append(name)
out=dict(native_independent_checker=len(results),cases=len(results),sat=sum(r['outcome']=='SAT_STATE_CHECKED' for r in results),unsat=sum(r['outcome']=='UNSAT_CERTIFIED' for r in results),malformed_refused=bad,results=results)
(T/'evidence/affine_qualification.json').write_text(json.dumps(out,indent=2)+'\n')
print({k:v for k,v in out.items() if k!='results'})
