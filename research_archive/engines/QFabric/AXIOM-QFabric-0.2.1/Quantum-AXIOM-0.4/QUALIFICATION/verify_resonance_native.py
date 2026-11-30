#!/usr/bin/env python3
"""Verify the native ANF64 arithmetic runtime against integer-number-theory identities.
This is an independent arithmetic oracle, not a quantum-code simulation engine.
"""
import pathlib,subprocess,struct,random,math,json
R=pathlib.Path(__file__).resolve().parents[1]/'.'
BIN=R/'build/r4_5/resonance.x86_64'

def fnv(data):
 h=14695981039346656037
 for b in data: h=((h^b)*1099511628211)&((1<<64)-1)
 return h

def run(mode,n,x,max_den):
 p=subprocess.run([str(BIN)],input=f'RESONANCE {mode} {n} {x} {max_den}\n'.encode(),capture_output=True,timeout=5)
 assert p.returncode==0, (mode,n,x,max_den,p.returncode,p.stderr)
 assert len(p.stdout)==64
 t=struct.unpack('<8Q',p.stdout)
 assert t[0]==58481672607809 and t[1]==((n<<16)|(mode<<8)|1) and t[7]==fnv(p.stdout[:56])
 assert t[2]==(x if mode==2 else 0) and t[3]==(x if mode==1 else 0)
 return t

def ref_cf(y,Q,maxden):
 a,b=y,Q
 pm2,pm1=0,1
 qm2,qm1=1,0
 while b:
  c,rem=divmod(a,b)
  p,q=c*pm1+pm2,c*qm1+qm2
  if q>maxden:break
  pm2,pm1=pm1,p
  qm2,qm1=qm1,q
  a,b=b,rem
 assert qm1
 return pm1,qm1

rng=random.Random(0x4441)
res={'shift_exact':0,'cf_candidates_exact':0,'rejected_bad_input':0, 'edge_cases':0}
for n in [1,2,3,7,12,20,32,52]:
 for k in [0,1,2,3,(1<<n)-1,1<<n,(1<<64)-1]:
  t=run(2,n,k,0);assert t[4]==(1<<n)//math.gcd(k%(1<<n),1<<n) and t[5]==0 and t[6]==0
  res['shift_exact']+=1
for _ in range(256):
 n=rng.randint(1,52);k=rng.getrandbits(64);t=run(2,n,k,0)
 assert t[4]==(1<<n)//math.gcd(k%(1<<n),1<<n)
 res['shift_exact']+=1
for n in [1,2,8,20,32,52]:
 for y in sorted(set([0,1,(1<<n)//2,(1<<n)-1])):
  for maxden in [1,2,100,1000]:
   t=run(1,n,y,maxden);p,q=ref_cf(y,1<<n,maxden);assert (t[4],t[5],t[6])==(q,p,q),(n,y,maxden,t,p,q)
   res['cf_candidates_exact']+=1;res['edge_cases']+=1
for _ in range(256):
 n=rng.randint(1,52);y=rng.randrange(1<<n);maxden=rng.randint(1,1000000)
 t=run(1,n,y,maxden);p,q=ref_cf(y,1<<n,maxden)
 assert (t[4],t[5],t[6])==(q,p,q),(n,y,maxden,t,p,q)
 res['cf_candidates_exact']+=1
for txt in [b'RESONANCE 1 0 0 1\n',b'RESONANCE 1 20 1048576 20\n',b'RESONANCE 1 20 2 0\n',b'RESONANCE 2 53 1 0\n',b'RESONANCE 9 1 1 0\n',b'RESONANCE 2 8 13 1\n',b'RESONANCE 1 8 -1 20\n',b'RESONANCE 2 20 13 0 EXTRA\n']:
 p=subprocess.run([str(BIN)],input=txt,capture_output=True,timeout=5)
 assert p.returncode!=0 and not p.stdout,(txt,p.returncode)
 res['rejected_bad_input']+=1
print(json.dumps(res,indent=2))
(Path if False else pathlib.Path(__file__).parent/'RESONANCE_ARITHMETIC_RESULTS.json').write_text(json.dumps(res,indent=2)+'\n')
