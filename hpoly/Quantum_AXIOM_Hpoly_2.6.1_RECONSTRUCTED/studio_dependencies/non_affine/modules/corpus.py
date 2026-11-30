"""Fixed deterministic corpus; no entropy, no solver-generated cases."""
from frontier import *
import itertools,hashlib
def signs(vs):
 return [tuple(v*s for v,s in zip(vs,pat)) for pat in itertools.product((1,-1),repeat=len(vs))]
def word(tag,i):
 return int.from_bytes(hashlib.sha256(f'{tag}:{i}'.encode()).digest()[:8],'little')
def mixed(n,m,tag):
 out=[]
 for i in range(m):
  w=word(tag,i);choose=[]
  for v in range(3):
   candidates=[j for j in range(1,n+1) if j not in choose]
   choose.append(candidates[w%len(candidates)]);w//=len(candidates)
  out.append(tuple(x if (w>>k)&1 else -x for k,x in enumerate(choose)))
 return out
def window(n):
 return [(i,i+1,i+2) for i in range(1,n-1)]
def unique_chain(n):
 # All assignments to first triple except 111 forbidden. Later clauses force next true.
 return [c for c in signs((1,2,3)) if c!=(-1,-2,-3)] + [(-(i-2),-(i-1),i) for i in range(4,n+1)]
def pigeon(p,h):
 assert h==3
 a=lambda i,j:i*h+j+1
 cs=[tuple(a(i,j) for j in range(h)) for i in range(p)]
 cs += [(-a(i,j),-a(k,j)) for j in range(h) for i in range(p) for k in range(i+1,p)]
 return p*h,cs
def main_cases():
 a=[]
 for n in (32,80,512,2047):
  a.append((f'connected_window_{n}',n,window(n),None,'connected strict 3-CNF'))
  a.append((f'connected_unique_{n}',n,unique_chain(n),None,'unique strict 3-CNF'))
  a.append((f'connected_unsat_{n}',n,window(n)+signs((1,2,3)),None,'contradictory strict 3-CNF'))
 a.extend([('pigeonhole_3_3',*pigeon(3,3),None,'pigeonhole'),('pigeonhole_4_3',*pigeon(4,3),None,'pigeonhole')])
 a += [('empty_formula',6,[],None,'edge case'),('empty_clause',4,[()],None,'edge case'),('tautologies_duplicates',5,[(1,-1,2),(2,2,3),(-3,4,5),(2,2,3)],None,'normalization')]
 for i in range(16):
  n=6+i%5;cs=mixed(n,8+2*i,f'nonaffine-{i}')
  if i%4==0:cs+=signs((1,2,3))
  a.append((f'mixed_{i:02}',n,cs,None,'mixed signs'))
 # Exact formula with bad order and equivalent good order; no claim about all orders.
 for k in (4,6):
  cs=[z for i in range(1,k+1) for z in [(i,-(i+k)),(-i,i+k)]]
  a.append((f'order_gap_bad_{k}',2*k,cs,None,'order sensitivity'))
  a.append((f'order_gap_good_{k}',2*k,cs,[v for i in range(1,k+1) for v in (i,i+k)],'order sensitivity'))
 # A non-affine exact order-separation family. Each clause is a distinct OR relation.
 for k in (4,6,8):
  cs=[(i,i+k,i+2*k) for i in range(1,k+1)]
  a.append((f'nonaffine_order_bad_{k}',3*k,cs,None,'non-affine order sensitivity'))
  good=[v for i in range(1,k+1) for v in (i,i+k,i+2*k)]
  a.append((f'nonaffine_order_good_{k}',3*k,cs,good,'non-affine order sensitivity'))
 return a
def tiny_cases():
 # Every subset of the eight possible strict three-variable clauses.
 cs=signs((1,2,3))
 for mask in range(256):yield f'truth_family_{mask:03}',3,[c for j,c in enumerate(cs) if (mask>>j)&1]
