#!/usr/bin/env python3
"""Benchmark ONLY: exact AXQP03 gate replay with NumPy or PyTorch complex128.
    Does not participate in the AXIOM compiler, core, or runtime.
"""
import argparse, json, struct, time
from pathlib import Path
P=argparse.ArgumentParser();P.add_argument('packet');P.add_argument('--backend',choices=('numpy','torch'),required=True);a=P.parse_args()
import numpy as np
if a.backend=='torch':
 import torch
 torch.set_num_threads(1)

data=Path(a.packet).read_bytes();head=struct.unpack_from('<8Q',data)
assert head[0]==56282598955073 and head[1]==3 and 1<=head[2]<=20 and len(data)==head[4] and head[4]==64+32*head[3]+8
h=14695981039346656037
for v in data[64:]:h=((h^v)*1099511628211)&((1<<64)-1)
assert h==head[6]
n=head[2];dim=1<<n;tar=struct.unpack_from('<Q',data,64+32*head[3])[0];assert tar<dim
if a.backend=='numpy':
 state=np.zeros(dim,dtype=np.complex128);state[0]=1.0
else:
 state=torch.zeros(dim,dtype=torch.complex128);state[0]=1.0
start=time.perf_counter_ns()
for op,x,y,z in struct.iter_unpack('<4Q',data[64:64+32*head[3]]):
 if op==1:
  m=1<<x
  sub=state.reshape(-1,2,m)
  left=sub[:,0,:].copy() if a.backend=='numpy' else sub[:,0,:].clone()
  right=sub[:,1,:].copy() if a.backend=='numpy' else sub[:,1,:].clone()
  sub[:,0,:]=(left+right)*2**-0.5;sub[:,1,:]=(left-right)*2**-0.5
 elif op==5:
  m=1<<x;sub=state.reshape(-1,2,m)
  left=sub[:,0,:].copy() if a.backend=='numpy' else sub[:,0,:].clone()
  sub[:,0,:]=sub[:,1,:];sub[:,1,:]=left
 elif op==8 or op==9:
  # Phase: exp(±i*pi/4), standard non-Clifford single-qubit T/Tdg.
  phase=complex(2**-0.5,(2**-0.5 if op==8 else -2**-0.5))
  sub=state.reshape(-1,2,1<<x)
  sub[:,1,:]*=phase
 elif op in (10,12):
  if a.backend=='numpy':
   ids=np.arange(dim,dtype=np.int64)
   mask=(ids&(1<<x)!=0)&(ids&(1<<y)!=0)
   if op==12:mask &= ids&(1<<z)!=0
  else:
   ids=torch.arange(dim,dtype=torch.int64)
   mask=((ids&(1<<x))!=0)&((ids&(1<<y))!=0)
   if op==12:mask &= ((ids&(1<<z))!=0)
  state[mask]*=-1
 else:raise ValueError(f'unsupported op {op}')
dt=(time.perf_counter_ns()-start)/1e6
if a.backend=='numpy':
 v=complex(state[tar]);norm=float(np.vdot(state,state).real)
else:
 v=complex(state[tar].item());norm=float((state.conj()*state).sum().real.item())
import os
if os.environ.get('AXIOM_EVAL_DUMP'):
 if a.backend=='numpy':state.tofile(os.environ['AXIOM_EVAL_DUMP'])
 else:state.detach().cpu().numpy().tofile(os.environ['AXIOM_EVAL_DUMP'])
print(json.dumps(dict(backend=a.backend,qubits=n,gates=head[3],target=tar,compute_ms=round(dt,6),state_bytes=dim*16,amp_re=v.real,amp_im=v.imag,prob=abs(v)**2,norm=norm)))
