#!/usr/bin/env python3
"""Benchmark-only independent SymPy mathematical interpretation of AXQM05.
   It evaluates exactly the gate stream, the selected measurement branch,
   the unnormalized post-branch state, and its cyclotomic coefficients.
   No SymPy dependency is added to AXIOM itself.
"""
import sys, struct, time, json
from pathlib import Path
import sympy as sp
src=Path(sys.argv[1]).read_bytes()
h=struct.unpack_from('<8Q',src)
assert h[0]==58481571878977 and h[1]==1 and h[2]<=3 and len(src)==h[5]==64+h[4]*32
zeta=(1+sp.I)/sp.sqrt(2)
N=h[2];size=1<<N
state=[sp.S.One]+[sp.S.Zero]*(size-1)
cbits={};prob=None;prob_event=[]
start=time.perf_counter_ns()
for op,q,b,c in struct.iter_unpack('<4Q',src[64:]):
 m=1<<q
 if op==1:
  for base in range(0,size,2*m):
   for j in range(m):
    a=state[base+j];v=state[base+j+m]
    state[base+j]=(a+v)/sp.sqrt(2);state[base+j+m]=(a-v)/sp.sqrt(2)
 elif op==8:
  for j in range(size):
   if j&m:state[j]*=zeta
 elif op==9:
  for j in range(size):
   if j&m:state[j]/=zeta
 elif op==12:
  for j in range(size):
   if j&m and j&(1<<b) and j&(1<<c):state[j]=-state[j]
 elif op==14:
  before=sp.simplify(sum(t*sp.conjugate(t) for t in state))
  chosen=sp.simplify(sum(t*sp.conjugate(t) for j,t in enumerate(state) if bool(j&m)==bool(c)))
  if before==0 or chosen==0:raise ValueError('impossible branch')
  prob=sp.simplify(chosen/before);prob_event.append(str(prob));cbits[b]=c
  for j in range(size):
   if bool(j&m)!=bool(c):state[j]=sp.S.Zero
 elif op==16:
  if cbits.get(b,0):
   for base in range(0,size,2*m):
    for j in range(m):state[base+j],state[base+j+m]=state[base+j+m],state[base+j]
 else:raise ValueError(f'Unsupported test opcode {op}')
post=sp.simplify(sum(t*sp.conjugate(t) for t in state))
elapsed=(time.perf_counter_ns()-start)/1e6
# Decode the native cyclotomic representation as (a+b*zeta+c*zeta^2+d*zeta^3)/sqrt(2)^H.
if len(sys.argv)>2:
 native=Path(sys.argv[2]).read_bytes();head=struct.unpack_from('<8Q',native)
 assert head[0]==58481605433409 and head[5]==size
 for j in range(size):
  a,b,c,d=struct.unpack_from('<4q',native,64+32*j)
  v=(a+b*zeta+c*zeta**2+d*zeta**3)/sp.sqrt(2)**head[4]
  assert sp.simplify(v-state[j])==0,(j,v,state[j])
print(json.dumps(dict(backend='sympy_exact',qubits=N,gates=h[4],events=len(prob_event),compute_ms=round(elapsed,6),branch_probabilities=prob_event,selected_probability=float(sp.N(prob,17)) if prob is not None else None,post_branch_norm_exact=str(post),post_branch_norm=float(sp.N(post,17)),native_full_state_agreement='PASS' if len(sys.argv)>2 else 'not_checked')))
