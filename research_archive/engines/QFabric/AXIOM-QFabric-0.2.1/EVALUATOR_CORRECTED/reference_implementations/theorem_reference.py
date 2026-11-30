#!/usr/bin/env python3
"""Independent theorem-qualified REFERENCE for AXQP03 hidden-shift family.
   Validates all gate records, both phase oracles, masks, and the query.
   It is a BENCHMARK baseline, not an AXIOM-native substitute or generic simulator.
"""
import sys,struct,time,json
from pathlib import Path
packet=Path(sys.argv[1]).read_bytes()
head=struct.unpack_from('<8Q',packet)
assert head[0]==56282598955073 and head[1]==3 and 4<=head[2]<=56 and head[2]%2==0
n=head[2];m=n//2;count=head[3]
assert len(packet)==head[4]==64+32*count+8 and head[5]==1 and head[7]==0
h=14695981039346656037
for v in packet[64:]:h=((h^v)*1099511628211)&((1<<64)-1)
assert h==head[6],'invalid packet checksum'
records=list(struct.iter_unpack('<4Q',packet[64:64+count*32]))
query=struct.unpack_from('<Q',packet,64+count*32)[0]
assert query<(1<<n)
start=time.perf_counter_ns();i=0
def match(op,a,b=0,c=0):
 global i
 assert i<len(records) and records[i]==(op,a,b,c),(i,records[i] if i<len(records) else None,(op,a,b,c))
 i+=1
def mask_segment(op,base,width,triplet=False):
 global i
 mask=0;seen=-1
 while i<len(records) and records[i][0]==op:
  o,a,b,c=records[i]
  j=a-base;assert 0<=j<width and j>seen
  if triplet:assert b==a+1 and c==a+2
  else:assert b==0 and c==0
  mask|=1<<j;seen=j;i+=1
 return mask
for q in range(n):match(1,q)
shift=mask_segment(5,0,n)
for j in range(m):match(10,j,j+m)
t=mask_segment(8,m,m)
c=mask_segment(12,m,m-2,triplet=True)
for j in range(n):
 if shift&(1<<j):match(5,j)
for j in range(n):match(1,j)
for j in range(m):match(10,j,j+m)
t_dual=mask_segment(9,0,m)
c_dual=mask_segment(12,0,m-2,triplet=True)
assert (t,c)==(t_dual,c_dual),'incompatible dual phase'
for j in range(n):match(1,j)
assert i==count,'extra instructions'
# Exact Walsh-dual phase cancellation for this verified family.
prob=1 if query==shift else 0
compute=(time.perf_counter_ns()-start)/1e6
print(json.dumps(dict(backend='python_theorem_reference',n=n,gates=count,shift=shift,target=query,prob=prob,compute_ms=round(compute,6),certificate='exact qualified Walsh-dual family; not generic quantum simulation')))
