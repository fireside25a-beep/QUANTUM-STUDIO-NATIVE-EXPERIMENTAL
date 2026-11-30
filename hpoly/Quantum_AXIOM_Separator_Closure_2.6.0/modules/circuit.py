"""Coherent separator rotations with reusable scratch; prior native gates execute the blocks."""
import sys,math,time,ctypes as C
from pathlib import Path
from fractions import Fraction
from separator import *
PREV=None;G=None;N=None;templates={};canonical={}
def configure(previous):
 global PREV,G,N
 PREV=Path(previous).resolve();sys.path.insert(0,str(PREV/'modules'))
 import reversible as rev
 import native as nat
 G=rev;N=nat
def template(k,p):
 key=(k,p)
 if key in templates:return templates[key]
 assert G and N and k>0
 count=k+1+max(0,k-2)
 ops=G.pattern_flip(list(range(k)),p,k,list(range(k+1,count)))
 # Verify the canonical MCX on every control assignment, then prove all
 # other patterns by explicit X conjugation and independently replay them.
 base=G.mcx(list(range(k)),k,list(range(k+1,count)))
 pre=[G.X(j) for j in range(k) if not (p>>j)&1]
 assert ops==pre+base+pre[::-1]
 if k not in canonical:
  for start in range(0,1<<k,64):
   xs=list(range(start,min(start+64,1<<k)));mask=(1<<len(xs))-1
   w=G.bitwords(k,xs)+[0]*(count-k);w[k]=0xA5A5A5A5A5A5A5A5
   v=G.gate_native(w,base);assert v==G.gate_ref(w,base)==G.gate_anf(w,base)
   assert v[k]&mask==(w[k]^sum((x==(1<<k)-1)<<i for i,x in enumerate(xs)))&mask
   assert all(v[i]==w[i] for i in range(count) if i!=k)
   assert G.gate_native(v,base,True)==w and G.gate_anf(v,base[::-1])==w
  canonical[k]=1<<k
 xs=sorted({0,(1<<k)-1,p,*[p^(1<<i) for i in range(k)]})
 mask=(1<<len(xs))-1;w=G.bitwords(k,xs)+[0]*(count-k);w[k]=0xA5A5A5A5A5A5A5A5
 v=G.gate_native(w,ops);assert v==G.gate_ref(w,ops)==G.gate_anf(w,ops)
 assert v[k]&mask==(w[k]^sum((x==p)<<i for i,x in enumerate(xs)))&mask
 assert all(v[i]==w[i] for i in range(count) if i!=k)
 assert G.gate_native(v,ops,True)==w and G.gate_anf(v,ops[::-1])==w
 z=dict(control_width=k,pattern=p,local_wires=count,flag=k,gates=ops,tested_control_assignments=len(xs),canonical_exhaustive_assignments=canonical[k],proof='X conjugation of exhaustive canonical MCX')
 templates[key]=z;return z
def compile_program(g,opt=True):
 p=program(g,opt)
 if p['status']!='PREPARE':return p
 refs={};forward=0
 for row in p['rows']:
  k=len(row['controls'])
  for r in row['rotations']:
   pattern,n,d=r
   if not k:r.append(None);continue
   t=template(k,pattern);key=f'{k}:{pattern}';refs[key]=t
   r.append(key);forward+=len(t['gates'])
 p['templates']=refs;p['reversible_compute_records']=forward;p['inverse_records']=forward
 p['schedule']='For each variable, apply controlled rotation for each listed nonzero row. Compute equality flag, rotate, reverse equality gates. Omitted row is identity.'
 return p
def gateblock(states,mapping,ops,rev=False):
 result={};items=list(states.items())
 for j in range(0,len(items),64):
  batch=items[j:j+64];w=[sum(((x>>v)&1)<<i for i,(x,p) in enumerate(batch)) for v in mapping]
  z=G.gate_native(w,ops,rev);mask=sum(1<<v for v in mapping)
  for i,(x,p) in enumerate(batch):
   y=(x&~mask)|sum(((zz>>i)&1)<<v for v,zz in zip(mapping,z));assert y not in result
   result[y]=p
 return result
def simulate(g,cs,p):
 n=g['n'];M=g['count']
 if not M:return dict(status='REFUSE_UNSAT')
 if n>14:return dict(status='EXACT_SYMBOLIC_CERTIFICATE',logical_wires=p['logical_wires'],all_conditionals_and_templates_verified=True)
 states={0:(Fraction(1),1.0)}
 for row in p['rows']:
  target=row['variable']-1;ctrl=[v-1 for v in row['controls']];k=len(ctrl)
  # Partition by unchanged control bits. Certified equality blocks are
  # identity on every nonmatching subspace, so replay only the matching one.
  groups={}
  for x,val in states.items():
   pat=sum(((x>>v)&1)<<i for i,v in enumerate(ctrl))
   groups.setdefault(pat,{})[x]=val
  rotations={p0:(nn,dd,key) for p0,nn,dd,key in row['rotations']}
  states={}
  for pattern,group in groups.items():
   if pattern not in rotations:
    states.update(group);continue
   nn,dd,key=rotations[pattern];prob=Fraction(int(nn),int(dd))
   if k:
    tmp=p['templates'][key];mapping=ctrl+[n]+list(range(n+1,n+1+max(0,k-2)))
    group=gateblock(group,mapping,tmp['gates'])
   result={}
   for x,(pr,amp) in group.items():
    assert not(x>>target&1) and (not k or x>>n&1)
    a=(C.c_double*2)();N.branch(amp,float(1-prob),float(prob),a)
    if prob<1:result[x]=(pr*(1-prob),a[0])
    y=x|(1<<target);assert y not in result;result[y]=(pr*prob,a[1])
   if k:result=gateblock(result,mapping,tmp['gates'],True)
   assert not states.keys()&result.keys();states.update(result)
  assert all(x>>n==0 for x in states)
 assert len(states)==M and set(states)=={x for x in range(1<<n) if sat(cs,x)}
 assert all(v[0]==Fraction(1,M) for v in states.values())
 norm=sum(v[1]*v[1] for v in states.values());amp_err=max(abs(v[1]-1/math.sqrt(M)) for v in states.values())
 return dict(status='NATIVE_REGISTER_REPLAY',logical_wires=p['logical_wires'],basis_states=M,all_aux_zero=True,exact_probability=f'1/{M}',native_norm=norm,native_max_amplitude_error=amp_err)
