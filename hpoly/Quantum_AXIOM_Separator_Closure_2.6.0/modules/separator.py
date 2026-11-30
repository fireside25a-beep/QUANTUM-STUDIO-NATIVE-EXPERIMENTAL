"""Certified bucket elimination, exact conditional amplitudes, no global frontier history."""
from native_contract import *
import heapq,collections,math
from fractions import Fraction
def normalize(cs):
 ans=set()
 for c in cs:
  s=set(c)
  if any(-x in s for x in s):continue
  ans.add(tuple(sorted(s,key=lambda x:(abs(x),x))))
 return sorted(ans)
def read_dimacs(raw):
 p=None;cs=[];curr=[]
 for ln in raw.decode().splitlines():
  ln=ln.strip()
  if not ln or ln.startswith('c'):continue
  if ln.startswith('p'):
   assert p is None;_,fmt,n,m=ln.split();assert fmt=='cnf';p=(int(n),int(m));assert p[0]>=0 and p[1]>=0;continue
  assert p is not None
  for a in map(int,ln.split()):
   if a:assert 1<=abs(a)<=p[0];curr.append(a)
   else:assert len(curr)<=3;cs.append(tuple(curr));curr=[]
 assert p and not curr and len(cs)==p[1]
 return p[0],cs
def dimacs(n,cs):return (f'p cnf {n} {len(cs)}\n'+''.join(' '.join(map(str,c))+(' ' if c else '')+'0\n' for c in cs)).encode()
def sat(cs,x):return all(any(bool(x>>(abs(v)-1)&1)==(v>0) for v in c) for c in cs)
def min_degree(n,cs):
 adj={i:set() for i in range(1,n+1)}
 for c in cs:
  v={abs(x) for x in c}
  for a in v:adj[a].update(v-{a})
 h=[(len(v),i) for i,v in adj.items()];heapq.heapify(h);out=[]
 while adj:
  d,v=heapq.heappop(h)
  if v not in adj or d!=len(adj[v]):continue
  near=adj.pop(v);out.append(v)
  for q in sorted(near):
   adj[q].discard(v);adj[q].update(near-{q});heapq.heappush(h,(len(adj[q]),q))
 return list(reversed(out))
def compile(n,cs,order):
 assert sorted(order)==list(range(1,n+1))
 cs=normalize(cs);rank={v:i for i,v in enumerate(order)};limbs=max(1,(n+64)//64)
 buckets=[[] for _ in order];constants=[];factors=[];steps=[];native_ns=0;table_rows=0
 def add_factor(scope,values,origin):
  ix=len(factors);factors.append(dict(scope=list(scope),values=values,origin=origin))
  if scope:buckets[rank[scope[-1]]].append(ix)
  else:constants.append(ix)
  return ix
 for i,c in enumerate(cs):
  scope=sorted({abs(x) for x in c},key=rank.get);pos={v:j for j,v in enumerate(scope)}
  values=[int(any(bool(a>>pos[abs(v)]&1)==(v>0) for v in c)) for a in range(1<<len(scope))]
  add_factor(scope,values,('clause',i))
 for i in range(n-1,-1,-1):
  v=order[i];ids=buckets[i];incoming=[factors[j] for j in ids]
  scope=sorted({v}|{x for f in incoming for x in f['scope']},key=rank.get);assert scope[-1]==v
  prod,msg,ns=native_bucket(scope,incoming,limbs);native_ns+=ns;table_rows+=len(prod)
  idx=add_factor(scope[:-1],msg,('eliminate',v))
  steps.append(dict(variable=v,scope=scope,incoming=ids,product=prod,message=idx))
 total=1
 for j in constants:total=op(total,factors[j]['values'][0],limbs)
 return dict(n=n,order=order,normalized_clauses=cs,factors=factors,steps=steps,constants=constants,count=total,width=max([len(s['scope'])-1 for s in steps]+[0]),product_table_rows=table_rows),native_ns
def independent_certificate(g,original):
 # Verify input truth tables and entire factor routing, using direct assignment
 # dictionaries instead of masks and native arithmetic. Unique consumption
 # is the structural certificate for disjoint elimination lineage.
 n=g['n'];cs=g['normalized_clauses'];o=g['order'];rank={v:i for i,v in enumerate(o)}
 assert cs==normalize(original)
 fs=g['factors'];used=set();available=set();terminal=set()
 for j,c in enumerate(cs):
  f=fs[j];scope=f['scope'];assert f['origin']==('clause',j) or f['origin']==['clause',j]
  assert scope==sorted({abs(v) for v in c},key=rank.get)
  for idx,z in enumerate(f['values']):
   x={v:bool(idx>>k&1) for k,v in enumerate(scope)}
   assert z==int(any(x[abs(v)]==(v>0) for v in c))
  assert len(f['values'])==1<<len(scope)
  (available if scope else terminal).add(j)
 assert [s['variable'] for s in g['steps']]==list(reversed(o))
 # Routing index is maintained independently from generator routing lists.
 routes=collections.defaultdict(set)
 for j in available:routes[fs[j]['scope'][-1]].add(j)
 for s in g['steps']:
  v=s['variable'];scope=s['scope'];ids=s['incoming'];expected=routes.pop(v,set())
  assert set(ids)==expected and len(ids)==len(expected) and not used.intersection(ids)
  assert scope==sorted({v}|{x for j in ids for x in fs[j]['scope']},key=rank.get)
  assert scope[-1]==v
  prod=s['product'];assert len(prod)==1<<len(scope)
  for x,w in enumerate(prod):
   assignment={q:(x>>k)&1 for k,q in enumerate(scope)};ref=1
   for j in ids:
    f=fs[j];ix=sum(assignment[q]<<k for k,q in enumerate(f['scope']));ref*=f['values'][ix]
   assert ref==w
  half=len(prod)//2;msg=fs[s['message']]
  assert msg['scope']==scope[:-1] and msg['values']==[prod[k]+prod[half+k] for k in range(half)]
  assert msg['origin']==('eliminate',v) or msg['origin']==['eliminate',v]
  assert s['message']>=len(cs) and s['message'] not in available and s['message'] not in terminal
  used.update(ids);available.difference_update(ids)
  if msg['scope']:
   available.add(s['message']);routes[msg['scope'][-1]].add(s['message'])
  else:terminal.add(s['message'])
 assert not available and not routes and terminal==set(g['constants'])
 assert len(g['factors'])==len(cs)+n and [s['message'] for s in g['steps']]==list(range(len(cs),len(cs)+n))
 assert used.isdisjoint(terminal) and used|terminal==set(range(len(fs)))
 assert math.prod(fs[j]['values'][0] for j in terminal)==g['count']
 return True
def reduce_controls(scope,weights):
 # Rows with zero denominator are unreachable and can be don't-cares.
 values=[Fraction(b,a+b) if a+b else None for a,b in weights];original=list(values)
 scope=list(scope);removed=[];k=len(scope)-1
 while k>=0:
  new=[];ok=True
  for j in range(1<<(len(scope)-1)):
   lo=(j&((1<<k)-1))|((j>>k)<<(k+1));hi=lo|(1<<k);a,b=values[lo],values[hi]
   if a is not None and b is not None and a!=b:ok=False;break
   new.append(a if a is not None else b)
  if ok:removed.append(scope.pop(k));values=new
  k-=1
 return scope,[v if v is not None else Fraction(0) for v in values],removed
def program(g,opt=True):
 if g['count']==0:return dict(status='REFUSE_UNSAT',data_wires=g['n'],rows=[])
 by={s['variable']:s for s in g['steps']};rows=[];w=0;original_rot=0;optimized_rot=0;template_records=0
 for v in g['order']:
  s=by[v];ctrl=s['scope'][:-1];p=s['product'];half=len(p)//2;weights=list(zip(p[:half],p[half:]))
  original_rot+=sum(b>0 for a,b in weights)
  if opt:cc,ps,drop=reduce_controls(ctrl,weights)
  else:cc=ctrl;ps=[Fraction(b,a+b) if a+b else Fraction(0) for a,b in weights];drop=[]
  pos={x:j for j,x in enumerate(ctrl)}
  for idx,(a,b) in enumerate(weights):
   if a+b:
    rid=sum(((idx>>pos[q])&1)<<k for k,q in enumerate(cc));assert ps[rid]==Fraction(b,a+b)
  row={'variable':v,'separator':ctrl,'controls':cc,'removed_controls':drop,'weights':[[str(a),str(b)] for a,b in weights],'rotations':[[i,str(q.numerator),str(q.denominator)] for i,q in enumerate(ps) if q]}
  optimized_rot+=len(row['rotations']);w=max(w,len(cc));rows.append(row)
 aux=0 if w==0 else 1+max(0,w-2)
 return dict(status='PREPARE',data_wires=g['n'],logical_wires=g['n']+aux,workspace_wires=aux,max_control_width=w,unoptimized_rotations=original_rot,rotations=optimized_rot,rows=rows)
def witness(g,p,cs):
 if not g['count']:return None
 x=0
 for r in p['rows']:
  ix=sum(((x>>(v-1))&1)<<j for j,v in enumerate(r['separator']));a,b=map(int,r['weights'][ix])
  assert a+b>0
  if not a:x|=1<<(r['variable']-1)
 assert sat(cs,x)
 return x
