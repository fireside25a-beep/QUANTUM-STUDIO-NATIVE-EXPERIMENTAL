"""Exact ordered frontier compilation. Python control plane; native integer kernel."""
from native import *
from collections import defaultdict
def read_dimacs(raw):
 n=m=None;clauses=[];cur=[]
 for line in raw.decode('ascii').splitlines():
  s=line.strip()
  if not s or s.startswith('c'):continue
  if s.startswith('p'):
   assert n is None;_,fmt,x,y=s.split();assert fmt=='cnf';n,m=int(x),int(y);assert n>=0 and m>=0;continue
  assert n is not None
  for tok in s.split():
   k=int(tok)
   if k:
    assert 1<=abs(k)<=n;cur.append(k)
   else:
    assert len(cur)<=3;clauses.append(tuple(cur));cur=[]
 assert n is not None and not cur and len(clauses)==m
 return n,clauses
def dimacs(n,clauses):
 return (f'p cnf {n} {len(clauses)}\n'+''.join(' '.join(map(str,c))+' 0\n' if c else '0\n' for c in clauses)).encode()
def normalize(clauses):
 v=set()
 for c in clauses:
  s=set(c)
  if any(-l in s for l in s):continue
  v.add(tuple(sorted(s,key=lambda x:(abs(x),x))))
 return sorted(v)
def bit_indices(s):
 while s:
  b=s&-s;yield b.bit_length()-1;s^=b
def sat(clauses,x):
 return all(any(bool((x>>(abs(l)-1))&1)==(l>0) for l in c) for c in clauses)
def compile_frontier(n,clauses,order=None):
 clauses=normalize(clauses);order=list(range(1,n+1)) if order is None else list(order)
 assert sorted(order)==list(range(1,n+1))
 if () in clauses:return dict(n=n,order=order,clauses=clauses,layers=[],edges=[(0,0),(0,0)],root=0,width=0,empty_clause=True)
 pos={x:i for i,x in enumerate(order)}
 enter=[0]*n;end=[0]*n;hit=[[0,0] for _ in range(n)]
 for j,c in enumerate(clauses):
  b=1<<j;ps=[pos[abs(x)] for x in c];enter[min(ps)]|=b;end[max(ps)]|=b
  for x in c:hit[pos[abs(x)]][int(x>0)]|=b
 active=0;states=[0];layers=[];width=0;limbs=max(1,(len(clauses)+63)//64)
 for i in range(n):
  after=(active|enter[i])&~end[i];width=max(width,active.bit_count(),after.bit_count())
  entries={}
  hw=[mask_words(v,limbs) for v in hit[i]];cw=mask_words(end[i],limbs);aw=mask_words(after,limbs)
  for s in states:
   entries[s]=tuple(step_native(limbs,s,hw[b],cw,aw) for b in (0,1))
  layers.append(dict(active_before=active,active_after=after,states=entries))
  states=sorted({k for pair in entries.values() for k in pair if k is not None})
  active=after
 edges=[(0,0),(0,0)];node_layers=[];next_ids={0:1}
 for i in range(n-1,-1,-1):
  ids={};recs=[]
  for s,kids in sorted(layers[i]['states'].items()):
   ch=tuple(0 if k is None else next_ids[k] for k in kids)
   ix=len(edges);ids[s]=ix;edges.append(ch);recs.append((s,ix,ch))
  node_layers.append(recs);next_ids=ids
 root=next_ids[0] if n else 1
 return dict(n=n,order=order,clauses=clauses,layers=layers,nodes=list(reversed(node_layers)),edges=edges,root=root,width=width,empty_clause=False)
def independent_graph(g,original):
 # Validate explicit transitions using a set-of-clauses model, not the compiler's bitwise update.
 n=g['n'];cs=g['clauses'];o=g['order'];pos={v:i for i,v in enumerate(o)}
 assert set(cs)==set(normalize(original))
 if g['empty_clause']:assert () in cs and g['root']==0;return
 touches=[[] for _ in o];first=[];last=[]
 for j,c in enumerate(cs):
  p=[pos[abs(l)] for l in c];first.append(min(p));last.append(max(p))
  for l in c:touches[pos[abs(l)]].append((j,l>0))
 expected={frozenset()};active=set();maxw=0
 for i,(layer,recs) in enumerate(zip(g['layers'],g['nodes'])):
  before=set(active);joining={j for j,l in touches[i] if first[j]==i};closing={j for j,l in touches[i] if last[j]==i}
  active=(active|joining)-closing;maxw=max(maxw,len(before),len(active))
  decode=lambda s:frozenset(bit_indices(s))
  states={decode(s):ch for s,ch in layer['states'].items()}
  assert states.keys()==expected and decode(layer['active_before'])==before and decode(layer['active_after'])==active
  explicit_next=set()
  for s,kids in states.items():
   assert s<=before
   for b,k in enumerate(kids):
    new=set(s)
    for j,sign in touches[i]:
     if b==sign:new.add(j)
    if not closing<=new:assert k is None
    else:
     want=frozenset(new&active);assert k is not None and decode(k)==want;explicit_next.add(want)
  next_map={s:idx for s,idx,ch in g['nodes'][i+1]} if i+1<n else {0:1}
  assert len(recs)==len(states)
  for s,idx,ch in recs:
   assert g['edges'][idx]==ch and tuple(0 if k is None else next_map[k] for k in layer['states'][s])==ch
  expected=explicit_next
 assert maxw==g['width'] and g['root']==(g['nodes'][0][0][1] if n else 1)
def count_and_witness(g):
 vals,edges,ns=native_counts(g['edges'],g['n'])
 # Independent arbitrary precision recurrence; all node counts compared.
 ref=[0,1]
 for a,b in g['edges'][2:]:ref.append(ref[a]+ref[b])
 assert vals==ref
 x=0;node=g['root'];trace=[]
 if vals[node]:
  for v in g['order']:
   assert node>=2;children=g['edges'][node];choice=0 if vals[children[0]] else 1
   ch=children[choice];assert vals[ch]>0
   trace.append((node,choice,ch));x|=choice<<(v-1);node=ch
  assert node==1 and sat(g['clauses'],x)
  return vals,edges,ns,x,trace
 return vals,edges,ns,None,trace
