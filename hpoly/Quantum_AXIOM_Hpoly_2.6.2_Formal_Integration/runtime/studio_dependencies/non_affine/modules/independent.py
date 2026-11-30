"""Independent factor elimination and exact SAT/LRAT verification."""
from native import *
from frontier import sat,read_dimacs
from itertools import product
def eliminate_count(n,cs,order):
 # Independent sum-product elimination on clause tables. No frontier states or graph.
 order=list(reversed(order));rank={v:j for j,v in enumerate(order)}
 buckets=[[] for _ in order];scale=1;maxscope=0
 def put(scope,values):
  nonlocal scale
  if not scope:scale*=values[0]
  else:buckets[min(rank[x] for x in scope)].append((scope,values))
 for c in cs:
  scope=tuple(sorted({abs(l) for l in c}));vx={v:i for i,v in enumerate(scope)}
  vals=[int(any(bool((x>>vx[abs(l)])&1)==(l>0) for l in c)) for x in range(1<<len(scope))]
  put(scope,vals)
 for i,v in enumerate(order):
  fs=buckets[i]
  if not fs:scale*=2;continue
  scope=tuple(sorted(set().union(*(set(k) for k,t in fs))))
  assert v in scope;maxscope=max(maxscope,len(scope));remain=tuple(w for w in scope if w!=v)
  pos={w:k for k,w in enumerate(remain)}
  mapping=[([None if w==v else pos[w] for w in sc],t) for sc,t in fs]
  out=[]
  for x in range(1<<len(remain)):
   pairs=[]
   for b in (0,1):
    p=1
    for idx,tab in mapping:
     key=sum((b if j is None else (x>>j)&1)<<k for k,j in enumerate(idx))
     p*=tab[key]
     if not p:break
    pairs.append(p)
   out.append(sum(pairs))
  put(remain,out)
 return scale,maxscope
def solver_verify(cnf,proof,n,cs,expect,cadical,cake):
 p,ns=run([cadical,'--quiet','--seed=0','--no-binary','--lrat',cnf,proof])
 if expect:
  assert p.returncode==10 and b's SATISFIABLE' in p.stdout
  model={}
  for ln in p.stdout.decode().splitlines():
   if ln.startswith('v '):
    for v in map(int,ln.split()[1:]):
     if v:
      assert abs(v)<=n
      assert abs(v) not in model or model[abs(v)]==(v>0)
      model[abs(v)]=v>0
  assert len(model)==n
  x=sum(v<<(k-1) for k,v in model.items());assert sat(cs,x)
  if proof.exists():proof.unlink()
  return dict(status='SAT',model_hex=hex(x),checker='all original clauses'),p.stdout,b'',ns,0
 assert p.returncode==20 and b's UNSATISFIABLE' in p.stdout
 pr=proof.read_bytes();assert pr or () in cs
 r,ct=run([cake,cnf,proof]);assert (r.stdout+r.stderr).strip()==b's VERIFIED UNSAT',(r.stdout,r.stderr)
 return dict(status='UNSAT',lrat_sha256=sha(pr),checker='s VERIFIED UNSAT'),p.stdout,pr,ns,ct
