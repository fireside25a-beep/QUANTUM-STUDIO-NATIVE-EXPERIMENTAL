from separator import *
from itertools import product
def star(k):
 n=2*k+1;cs=[(1,i+2,i+k+2) for i in range(k)]
 return n,cs
def parity_clauses(vs,parity):
 return [tuple(-v if b else v for v,b in zip(vs,a)) for a in product((0,1),repeat=len(vs)) if sum(a)%2!=parity]
def hybrid(k):
 n,cs=star(k)
 for i in range(k):cs+=parity_clauses((1,i+2,i+k+2),0)
 return n,cs
def tree(h):
 n=(1<<(h+1))-1;cs=[(v,2*v,2*v+1) for v in range(1,1<<h)]
 a=b=1
 for _ in range(h):a,b=(a+b)**2-a*a,(a+b)**2
 return n,cs,a+b
def random_fixed(n,m,tag):
 cs=[]
 for i in range(m):
  b=int.from_bytes(hashlib.sha256(f'{tag}:{i}'.encode()).digest(),'little');vs=[]
  for _ in range(3):
   remaining=[x for x in range(1,n+1) if x not in vs];vs.append(remaining[b%len(remaining)]);b//=len(remaining)
  cs.append(tuple(v if b>>j&1 else -v for j,v in enumerate(vs)))
 return cs
def cases():
 out=[]
 for k in (2,4,6,8,10,39,255,1023):
  n,cs=star(k);out.append((f'connected_star_{n}',n,cs,list(range(1,n+1)),4**k+3**k,'connected star'))
 for k in (3,39,255,1023):
  n,cs=hybrid(k);out.append((f'overlapping_xor_or_{n}',n,cs,list(range(1,n+1)),1+2**k,'overlapping affine and nonaffine'))
 for h in (2,3,6,8,10):
  n,cs,M=tree(h);out.append((f'connected_tree_{n}',n,cs,list(range(1,n+1)),M,'connected ternary tree'))
 for k in (3,4,6):
  n,cs=star(k)
  out.append((f'bad_elimination_order_{n}',n,cs,list(range(2,n+1))+[1],4**k+3**k,'order obstruction'))
  out.append((f'auto_degree_order_{n}',n,cs,min_degree(n,cs),4**k+3**k,'automatic degree order'))
 for n in (8,13,31,80,255,512):
  cs=[(i+1,(i+1)%n+1,(i+2)%n+1) for i in range(n)]
  out.append((f'cyclic_windows_{n}',n,cs,min_degree(n,cs),None,'cyclic connected'))
 for i in range(20):
  n=5+i%6;cs=random_fixed(n,7+i,f'separator26:{i}')
  if i%5==0:cs+=parity_clauses((1,2,3),0)+parity_clauses((1,2,3),1)
  out.append((f'mixed_{i:02}',n,cs,min_degree(n,cs),None,'mixed signs'))
 for n in (3,13,2047):
  k=(n-1)//2;n,cs=star(k);cs=cs+[(1,),(-1,)]
  out.append((f'star_unsat_{n}',n,cs,list(range(1,n+1)),0,'connected contradiction'))
 for n in (3,13,2047):
  k=(n-1)//2;n,cs=star(k);cs=cs+[(1,)]
  out.append((f'star_forced_{n}',n,cs,list(range(1,n+1)),4**k,'forced hub'))
 out += [('context_reduction',5,[(1,),(-2,3),(2,-3),(4,5)],min_degree(5,[(1,),(-2,3),(2,-3),(4,5)]),6,'context-specific reduction'),('constant_empty',5,[],list(range(1,6)),32,'empty'),('constant_false',5,[()],list(range(1,6)),0,'empty contradiction')]
 return out
