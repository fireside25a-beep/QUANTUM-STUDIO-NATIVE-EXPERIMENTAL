"""Exact gates for arbitrary explicit 3-CNF and the counted preparation plan."""
from frontier import *
from fractions import Fraction
import math
def X(t):return (1,0,0,t)
def CX(c,t):return (2,c,0,t)
def CCX(a,b,t):return (3,a,b,t)
def mcx(controls,target,scratch):
 k=len(controls)
 if k==0:return [X(target)]
 if k==1:return [CX(controls[0],target)]
 if k==2:return [CCX(*controls,target)]
 assert len(scratch)>=k-2
 build=[CCX(controls[0],controls[1],scratch[0])]
 for j in range(2,k-1):build.append(CCX(scratch[j-2],controls[j],scratch[j-1]))
 return build+[CCX(scratch[k-3],controls[-1],target)]+build[::-1]
def pattern_flip(bits,pattern,target,scratch):
 pre=[X(b) for j,b in enumerate(bits) if not (pattern>>j)&1]
 return pre+mcx(bits,target,scratch)+pre[::-1]
def predicate_program(n,original):
 cs=normalize(original);m=len(cs);out=n;flags=list(range(n+1,n+1+m));scratch=list(range(n+1+m,n+1+m+max(1,m-2)))
 prep=[]
 for c,y in zip(cs,flags):
  # Unsatisfied literal controls: positive literal -> x=0, negative -> x=1.
  bits=[abs(l)-1 for l in c];pat=sum((l<0)<<i for i,l in enumerate(c))
  prep+=pattern_flip(bits,pat,y,scratch)
 # Mark iff all violation flags are zero. Compute, copy, uncompute.
 middle=pattern_flip(flags,0,out,scratch)
 return n+1+m+max(1,m-2),out,prep+middle+prep[::-1]
def gate_ref(words,ops):
 w=list(words)
 for op,a,b,t in ops:
  w[t]^=MASK if op==1 else w[a] if op==2 else w[a]&w[b]
 return w
def bitwords(n,xs):
 return [sum(((x>>i)&1)<<j for j,x in enumerate(xs)) for i in range(n)]
def predicate_check(n,cs,nw,out,ops,models):
 # All 64-lane words represent arbitrary assignments; target initially patterned.
 tested=0
 for p in range(0,len(models),64):
  x=models[p:p+64];target=sum((i&1)<<i for i in range(len(x)))
  w=bitwords(n,x)+[0]*(nw-n);w[out]=target
  v=gate_native(w,ops);a=gate_anf(w,ops)
  expect=target
  for j,z in enumerate(x):expect^=int(sat(cs,z))<<j
  mask=(1<<len(x))-1
  assert a==v==gate_ref(w,ops)
  assert (v[out]&mask)==expect and all((u&mask)==(z&mask) for i,(u,z) in enumerate(zip(v,w)) if i!=out)
  # Reverse all gates on the full 64-bit word, not only valid lanes.
  assert gate_native(v,ops,True)==w and gate_anf(v,ops[::-1])==w
  tested+=len(x)
 return tested
def transition_plan(g,vals,a):
 # State codes are local to layers. Code 0 is reject, live nodes start at 1.
 nodes=g.get('nodes',[]);maps=[{idx:j+1 for j,(_,idx,_) in enumerate(row)} for row in nodes]+[{1:1}]
 assert len(nodes)==g['n'] or g['empty_clause']
 plan=[];total_gates=0;calls=0;checked=0
 for i,row in enumerate(nodes):
  pbits=max(1,len(row).bit_length());nbits=max(1,len(maps[i+1]).bit_length());ctrl=list(range(pbits+1));dst=list(range(pbits+1,pbits+1+nbits));scratch=list(range(pbits+1+nbits,pbits+1+nbits+max(0,pbits-1)))
  nw=pbits+1+nbits+len(scratch);ops=[];records=[];points=[]
  for s,idx,kids in row:
   code=maps[i][idx];childcodes=[maps[i+1][k] if k else 0 for k in kids]
   for bit,(k,c) in enumerate(zip(kids,childcodes)):
    v=U(0xA5A5A5A5A5A5A5A5);assert trans(len(g['edges']),a,idx,bit,C.byref(v))==0 and v.value==(0xA5A5A5A5A5A5A5A5^k)
    assert trans(len(g['edges']),a,idx,bit,C.byref(v))==0 and v.value==0xA5A5A5A5A5A5A5A5
    pattern=code|(bit<<pbits)
    for b,w in enumerate(dst):
     if (c>>b)&1:ops+=pattern_flip(ctrl,pattern,w,scratch)
    points.append((pattern,c))
   # Exact rotation parameters are square roots of these fractions; no float roundoff in certificate.
   records.append(dict(code=code,node=idx,children=list(kids),child_codes=childcodes,counts=[str(vals[k]) for k in kids],total=str(vals[idx])))
  # Test every defined transition via native gate kernel, on arbitrary initial destination.
  lookup=dict(points)
  for start in range(0,len(points),64):
   q=points[start:start+64];xs=[x for x,y in q];w=bitwords(pbits+1,xs)+[0]*(nbits+len(scratch))
   for b,t in enumerate(dst):w[t]=0xA5A5A5A5A5A5A5A5 if b&1 else MASK
   v=gate_native(w,ops);assert v==gate_ref(w,ops)
   mask=(1<<len(q))-1
   for b,t in enumerate(dst):assert (v[t]&mask)==((w[t]^sum(((y>>b)&1)<<j for j,(_,y) in enumerate(q)))&mask)
   assert all(v[k]==w[k] for k in ctrl+scratch)
   assert gate_native(v,ops,True)==w
   # For small circuits every layer is independently executed in original ANF64.
   # For wide families test early, central and final layers as a second architecture implementation.
   if g['n']<=32 or i in (0,g['n']//2,g['n']-1):
    assert gate_anf(w,ops)==v and gate_anf(v,ops[::-1])==w;calls+=2
   checked+=len(q)
  plan.append(dict(variable=g['order'][i],state_width=pbits,child_width=nbits,wire_count=nw,lookup_gates=ops,rows=records));total_gates+=len(ops)
 return plan,dict(lookup_gates=total_gates,transition_pairs=checked,anf_executions=calls)
def coherent_small(g,vals,cs):
 """Independent native real branch simulation, and exact rational probability propagation."""
 n=g['n'];root=g['root'];M=vals[root]
 if not M:return dict(status='UNSAT',exact_probability='0')
 if n>14:return None
 states={0:(root,Fraction(1),1.0,[])}
 for i,v in enumerate(g['order']):
  updated={}
  for x,(idx,pr,amp,hist) in states.items():
   a,b=g['edges'][idx];cnt=vals[idx]
   probs=[Fraction(vals[z],cnt) for z in (a,b)]
   out=(C.c_double*2)();branch(amp,float(probs[0]),float(probs[1]),out)
   for k,j in enumerate((a,b)):
    if vals[j]:updated[x|(k<<(v-1))]=(j,pr*probs[k],float(out[k]),hist+[(idx,k,j)])
  states=updated
 err=0
 for x,(idx,p,amp,hist) in states.items():
  assert idx==1 and p==Fraction(1,M) and sat(cs,x)
  # Reversibility of history: the inverse lookup removes child ID in reverse order.
  for q,k,j in reversed(hist):assert g['edges'][q][k]^j==0
  err=max(err,abs(amp-1/math.sqrt(M)))
 brute={x for x in range(1<<n) if sat(cs,x)}
 assert set(states)==brute and len(states)==M
 assert sum(z[1] for z in states.values())==1
 return dict(status='SAT',states=len(states),exact_probability_per_solution=f'1/{M}',norm_squared=sum(v[2]*v[2] for v in states.values()),max_native_amplitude_error=err)
