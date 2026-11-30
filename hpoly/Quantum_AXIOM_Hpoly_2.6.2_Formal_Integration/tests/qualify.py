"""Deterministic independent qualification: native Horn, native reversible, CaDiCaL/LRAT."""
import sys,random,collections,time,argparse,platform,itertools
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'source'))
import studio_integration as i
s=i.s;R=i.R;root=i.root
def cadical(n,cs,d):
 f=d/'formula.cnf';f.write_bytes(s.cnf(n,cs));proof=d/'proof.lrat';b=root/'affine/bin'
 p,t=s.run([b/'cadical-2.1.2','--quiet','--seed=0','--no-binary','--lrat',f,proof])
 (d/'cadical.stdout').write_bytes(p.stdout);(d/'cadical.stderr').write_bytes(p.stderr)
 if p.returncode==10:
  model={}
  for l in p.stdout.decode().splitlines():
   if l.startswith('v '):
    for v in map(int,l.split()[1:]):
     if v:model[abs(v)]=v>0
  assert len(model)==n and s.sat(cs,sum(int(v)<<(j-1) for j,v in model.items()))
  return 'SAT',t
 assert p.returncode==20,(p.returncode,p.stdout,p.stderr)
 c,u=s.run([b/'cake_lpr',f,proof]);(d/'cakelpr.stdout').write_bytes(c.stdout);(d/'cakelpr.stderr').write_bytes(c.stderr)
 assert c.returncode==0 and b'VERIFIED UNSAT' in c.stdout+c.stderr
 s.write(d/'proof_timing.json',dict(cakelpr_ns=u))
 return 'UNSAT',t
def independent_horn(n,cs):
 # Different algorithm: worklist of satisfied antecedent sets.
 rows=i.horn_rows(n,cs)
 if rows is None:return None
 waiting=[set(x for x in row[1:] if x<n) for row in rows]
 users=[[] for _ in range(n)]
 for j,row in enumerate(waiting):
  for x in row:users[x].append(j)
 work=collections.deque(j for j,row in enumerate(waiting) if not row)
 model=set();trail=[]
 while work:
  j=work.popleft();head=rows[j][0]
  if head==n:return 'UNSAT',None,[*trail,dict(rule=j,contradiction=True)]
  if head not in model:
   model.add(head);trail.append(dict(rule=j,head=head))
   for k in users[head]:
    waiting[k].remove(head)
    if not waiting[k]:work.append(k)
 return 'SAT',sum(1<<x for x in model),trail
def case_specs():
 for mask in range(256):
  yield f'truth_{mask:03d}',3,[tuple(-(j+1) if v>>j&1 else j+1 for j in range(3)) for v in range(8) if not(mask>>v&1)],True
 rng=random.Random(27026)
 for j in range(64):
  n=rng.randrange(1,12);cs=[]
  for _ in range(rng.randrange(0,30)):
   vs=rng.sample(range(1,n+1),rng.randrange(0,min(3,n)+1));c=[-x for x in vs]
   if c and rng.randrange(2):c[rng.randrange(len(c))]*=-1
   cs.append(tuple(c))
  yield 'horn_rand_%02d'%j,n,cs,True
 # Worst-direction Horn chain. Rule normalization sorts negative antecedents before facts.
 for n in [127,2047,8192]:
  chain=[(n,)]+[(-j,j-1) for j in reversed(range(2,n+1))]
  yield f'chain_{n}',n,chain,False
  yield f'chain_{n}_unsat',n,chain+[(-1,)],False
 # Complete primal graph: every pair of the first n-1 variables shares a clause.
 for n in [64,192]:
  cs=[(-a,-b,n) for a,b in itertools.combinations(range(1,n),2)]+[(1,),(2,)]
  yield f'clique_{n}',n,cs,False
  yield f'clique_{n}_unsat',n,cs+[(-n,)],False
 yield 'empty_zero',0,[],True
 yield 'contradiction_zero',0,[()],True
 yield 'non_horn_duplicated',3,[(1,1,2),(1,-1,3),(-1,-2,-2)],True
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--output',type=Path,required=True);a=ap.parse_args();out=a.output.resolve();out.mkdir(parents=True,exist_ok=False);rng=random.Random(118)
 results=[];literal_checks=0;gate_count=0
 for name,n,cs,small in case_specs():
  d=out/'cases'/name;d.mkdir(parents=True);h=i.solve_horn(n,cs,d/'horn');ref=independent_horn(n,cs)
  sat,t=cadical(n,cs,d)
  if h is None:assert ref is None
  else:
   st,x,tr=ref;assert h['status']==st==sat
   if st=='SAT':assert int(h['witness'],16)==x
   s.write(d/'independent_horn_trace.json',tr)
  if small:
   models=[x for x in range(1<<n) if s.sat(cs,x)];count=len(models);assert (count>0)==(sat=='SAT')
   # Exhaustive predicate input for truth families; for larger random cases test all.
   xs=list(range(1<<n))
  else:
   count=None;xs=[0,(1<<n)-1]+[rng.getrandbits(n) for k in range(61)]
   if h is not None and h['witness'] is not None:xs.append(int(h['witness'],16))
  rev=i.reversible_mark(n,cs,xs,d/'reversible');gate_count+=rev['gates'];literal_checks+=len(xs)*sum(len(cl) for cl in cs)
  if name in {'clique_192','chain_2047','truth_255','horn_rand_00'} and h is not None and h['witness'] is not None:
   i.s.studio(root,n,cs,h,d/'studio')
  results.append(dict(name=name,n=n,clauses=len(cs),status=sat,cadical_ns=t,horn=h,model_count=count,reverse=rev))
  if len(results)%32==0 or not small:print(name,len(results),sat,'assignments',len(xs),flush=True)
 # Refusal packets exercise actual ABI admission.
 bad=[b'',s.pack([0,0,0]),s.pack([i.MAGIC,1,1,2,1,1,1]),s.pack([i.MAGIC,1,1,0,0,0,0]),s.pack([i.MAGIC,1,1,0,1,1]),s.pack([i.MAGIC,1,0,0])]
 for j,x in enumerate(bad):
  d=out/'refusals'/str(j);d.mkdir(parents=True);p,t=s.run([R/'bin/horn_solver.x86_64'],x);assert p.returncode==65 and not p.stdout
  (d/'invalid.u64le').write_bytes(x);s.write(d/'result.json',dict(returncode=p.returncode,stdout_length=len(p.stdout)))
 dense=[]
 for name,n,cs in [('or3',3,[(1,2,3)]),('unique3',3,[(1,),(-2,),(3,)]),('unsat2',2,[(1,),(-1,)]),('mixed',3,[(-1,2,3),(1,-2,-3)])]:
  dense.append(dict(name=name,runs=i.dense_coherent(n,cs,out/'dense'/name)))
 # Actual unified controller: both native routes and optional LLVM must agree.
 for name,n,cs,opts in [('native_horn',3,[(1,),(-1,2),(-2,3)],{}),('scope_anf',3,[(1,2,3),(1,-2,-3)],dict(selectors=[0],backend='anf64')),('scope_llvm',3,[(1,2,3),(1,-2,-3)],dict(selectors=[0],backend='llvm')),('frontier',3,[(1,2,3)],dict(allow_frontier=True))]:
  r=i.controller(n,cs,out/'controller'/name,**opts);assert r['status']=='SAT' and s.sat(cs,int(r['witness'],16))
 summary=dict(cases=len(results),horn_cases=sum(x['horn'] is not None for x in results),sat=sum(x['status']=='SAT' for x in results),unsat=sum(x['status']=='UNSAT' for x in results),reverse_assignments=sum(x['reverse']['assignments'] for x in results),gate_programs=len(results),compiled_gates=gate_count,literal_checks=literal_checks,dense=dense,invalid_packets=len(bad),hardware=platform.machine(),results=results)
 s.write(out/'receipt.json',summary)
 print({k:v for k,v in summary.items() if k not in {'results','dense'}},flush=True)
if __name__=='__main__':main()
