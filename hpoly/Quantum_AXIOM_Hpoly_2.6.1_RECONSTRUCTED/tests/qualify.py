#!/usr/bin/env python3
import argparse,random,sys,statistics,platform
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'source'))
from studio_hpoly import *
def stats(t):
 return dict(samples=len(t),median_ns=statistics.median(t),mean_ns=statistics.fmean(t),min_ns=min(t),max_ns=max(t),p05_ns=sorted(t)[int((len(t)-1)*.05)],p95_ns=sorted(t)[int((len(t)-1)*.95)])
def allowed_cnf(scope,allowed):
 return [tuple(-(i+1) if z>>j&1 else i+1 for j,i in enumerate(scope)) for z in range(1<<len(scope)) if z not in allowed]
def equality(n,dense):
 edges=list(itertools.combinations(range(2,n+1),2)) if dense else [(i,i+1) for i in range(2,n)]
 return [(1,-i,j) for i,j in edges]+[(1,i,-j) for i,j in edges]
def satcheck(root,folder,n,cs):
 b=root/'affine/bin';f=folder/'formula.cnf';f.write_bytes(cnf(n,cs));pf=folder/'proof.lrat'
 p,t=run([b/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',f,pf]);(folder/'cadical.stdout').write_bytes(p.stdout);(folder/'cadical.stderr').write_bytes(p.stderr)
 if p.returncode==10:
  model={}
  for l in p.stdout.decode().splitlines():
   if l.startswith('v '):
    for v in map(int,l.split()[1:]):
     if v:model[abs(v)]=v>0
  assert len(model)==n and sat(cs,sum(int(v)<<(i-1) for i,v in model.items()))
  return 'SAT',t
 assert p.returncode==20,(p.returncode,p.stdout,p.stderr)
 q,u=run([b/'cake_lpr',f,pf]);(folder/'cakelpr.stdout').write_bytes(q.stdout);(folder/'cakelpr.stderr').write_bytes(q.stderr)
 assert q.returncode==0 and b'VERIFIED UNSAT' in q.stdout+q.stderr,(q.stdout,q.stderr)
 write(folder/'proof_verification_timing.json',dict(cakelpr_ns=u));return 'UNSAT',t
def main():
 p=argparse.ArgumentParser();p.add_argument('--root',required=True,type=Path);p.add_argument('--output',type=Path,required=True);a=p.parse_args();root=a.root.resolve();out=a.output.resolve();out.mkdir(parents=True,exist_ok=False);rng=random.Random(1261)
 records=[]
 for t in range(4):
  space=range(1<<t);cosets=set()
  for mask in range(1,1<<(1<<t)):
   s=frozenset(x for x in space if mask>>x&1)
   if 0 in s and all(x^y in s for x in s for y in s):cosets.update(frozenset(x^p for x in s) for p in space)
  for mask in range(1<<(1<<t)):
   s={x for x in space if mask>>x&1};typ,eq=relation(t,s);expected='empty' if not s else 'affine' if frozenset(s) in cosets else 'nonaffine';assert typ==expected;records.append([t,mask,typ])
 write(out/'all_local_relations.json',records);print('All',len(records),'local relations classified independently',flush=True)
 samples=[]
 for j in range(84):
  n=[0,1,2,3,7,63,64,65,127,128,129,2047][j%12];m=rng.randrange(0,28);rows=[(rng.getrandbits(n),rng.randrange(2)) for _ in range(m)]
  raw,t=reduce_anf(n,rows);alt,u=reduce_llvm(n,rows);assert raw==alt==reduce_anf(n,rows)[0];info=verify(n,rows,raw)
  f=out/'matrices'/f'{j:03d}';f.mkdir(parents=True);(f/'input.qafr').write_bytes(packet(n,rows));(f/'reduced.qafr').write_bytes(raw);write(f/'certificate.json',info);samples.append(dict(n=n,m=m,rank=info['rank'],consistent=info['consistent'],anf_ns=t,llvm_ns=u))
 write(out/'matrix_samples.json',samples)
 bad=[b'',pack([0,3,0,2]),pack([MAGIC,3,1,2,0,2]),pack([MAGIC,3,1,2,8,0]),pack([MAGIC,3,1,2,1]),pack([MAGIC,3,0,2,1]),pack([MAGIC,3,0,3])]
 neg=[]
 for k,raw in enumerate(bad):
  v,t=run([HERE/'bin/backdoor-anf64.x86_64'],raw);assert v.returncode==65 and not v.stdout
  d=out/'negative'/str(k);d.mkdir(parents=True);(d/'invalid.qafr').write_bytes(raw);(d/'stderr.txt').write_bytes(v.stderr);neg.append(v.returncode)
 assert reduce_llvm(3,[(0,0)],raw=[0,2])[0]==65 and reduce_llvm(3,[(0,0)],raw=[8,0])[0]==65
 write(out/'negative_receipt.json',dict(anf_rejections=neg,llvm_rejected_invalid_rhs_and_padding=True))
 cases=[('affine',4,[(1,2),(-1,-2),(3,4),(-3,-4)],[],4),('nonaffine_selector',3,[(1,2,3),(1,-2,-3)],[0],6),('contradiction',3,[(1,),(-1,),(2,3,-1)],[0],0),('empty_clause',3,[()],[0],0),('unrestricted_or_refusal',3,[(1,2,3)],[],None),('tautology',5,[(1,-1,2)],[],32),('empty_formula',3,[],[],8),('rank_inconsistent',2,[(1,2),(-1,-2),(1,), (2,)],[],0),('two_selectors',4,[(1,2,3)],[0,1],14)]
 for n in [15,63,127,255,2047]:cases.append((f'equality_{n}',n,equality(n,n<2047),[0],2+(1<<(n-1))))
 for i in range(24):
  n=rng.randrange(3,9);cs=[]
  for j in range(rng.randrange(1,10)):
   s=rng.randrange(2);scope=sorted(rng.sample(range(1,n),rng.randrange(1,3)));b=rng.randrange(2);allowed={x for x in range(1<<len(scope)) if x.bit_count()%2==b}
   for c in allowed_cnf(scope,allowed):cs.append(((1 if s==0 else -1),*c))
  cases.append((f'generated_{i:02d}',n,cs,[0],sum(sat(cs,x) for x in range(1<<n))))
 summary=[]
 for name,n,cs,B,expected in cases:
  d=out/'cases'/name;d.mkdir(parents=True);(d/'formula.cnf').write_bytes(cnf(n,cs));r,ts=analyze(n,cs,B,dual=True,out=d);write(d/'result.json',r);write(d/'timings.json',ts)
  if expected is None:assert not r['complete'] and r['status']=='UNRECOGNIZED'
  else:assert r['complete'] and int(r['exact_count'])==expected,(name,r['exact_count'],expected)
  if n<=15 and r['complete']:
   brute={x for x in range(1<<n) if sat(cs,x)};union=set()
   for b in r['branches']:
    if not b.get('consistent'):continue
    models={int(b['particular'],16)}
    for k in map(lambda x:int(x,16),b['kernel']):models|={x^k for x in models}
    assert not union&models;union|=models
   assert union==brute
  s,t=satcheck(root,d,n,cs);assert r['status']==s or r['status']=='UNRECOGNIZED'
  st=studio(root,n,cs,r,d/'studio');summary.append(dict(name=name,n=n,clauses=len(cs),selectors=B,count=r['exact_count'],status=r['status'],cadical=s,cadical_ns=t,studio=st,timings=ts));print(name,n,len(cs),r['status'],str(r['exact_count'])[:32],flush=True)
 perf=[]
 for name,n in [('equality_255',255),('equality_2047',2047)]:
  d=out/'cases'/name/'branch_0000';raw=(d/'input.qafr').read_bytes();expected=(d/'reduced.qafr').read_bytes();v=unpack(raw);stride=v[3];rows=[(sum(v[j+k]<<(64*k) for k in range(stride-1)),v[j+stride-1]) for j in range(4,len(v),stride)];a=[];b=[]
  for j in range(15):
   o,t=reduce_anf(n,rows);q,u=reduce_llvm(n,rows);assert o==q==expected;a.append(t);b.append(u)
  perf.append(dict(name=name,input_sha256=sha(raw),output_sha256=sha(expected),anf64=stats(a),llvm=stats(b),anf64_raw_ns=a,llvm_raw_ns=b))
 write(out/'benchmarks.json',perf);assert discover(15,equality(15,True),1)==[0];assert discover(3,[(1,2,3)],1) is None
 write(out/'receipt.json',dict(local_relations=len(records),matrices=len(samples),cases=summary,negative_packets=len(bad),discovery_checks=2,backend='ANF64 primary, LLVM optional cross-check',hardware=platform.machine(),universal_hypothesis='OPEN'));print('PASS all cases',len(summary),flush=True)
if __name__=='__main__':main()
