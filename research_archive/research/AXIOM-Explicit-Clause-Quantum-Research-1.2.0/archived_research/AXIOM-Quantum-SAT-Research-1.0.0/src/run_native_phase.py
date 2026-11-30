# Generates native AXQIR circuits and checks output. No external solver.
from pathlib import Path
import subprocess, math, json,time, itertools
import argparse
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--output",type=Path,required=True)
args=parser.parse_args()
R=args.output.resolve()
R.mkdir(parents=True,exist_ok=False)
B=ROOT/"engines"/"AXIOM-SAT3-HIL"/"bin"
def g(a,b,c=0):return (a,b,c,0)
def op(a,b,c=0):return [g(a,b,c)]
def ccz(a,b,c):
 s=op('T',a)+op('T',b)+op('T',c)
 for j,k in [(a,b),(a,c),(b,c)]:s+=op('CX',j,k)+op('TDG',k)+op('CX',j,k)
 return s+op('CX',a,c)+op('CX',b,c)+op('T',c)+op('CX',b,c)+op('CX',a,c)
def ccx(a,b,t):
 return op('H',t)+op('CX',b,t)+op('TDG',t)+op('CX',a,t)+op('T',t)+op('CX',b,t)+op('TDG',t)+op('CX',a,t)+op('T',b)+op('T',t)+op('H',t)+op('CX',a,b)+op('T',a)+op('TDG',b)+op('CX',a,b)
def inv(s):return [('TDG' if a=='T' else 'T' if a=='TDG' else a,b,c,d) for a,b,c,d in reversed(s)]
def mcx(cs,t,work):
 if not cs:return op('X',t)
 if len(cs)==1:return op('CX',cs[0],t)
 if len(cs)==2:return ccx(*cs,t)
 a=ccx(cs[0],cs[1],work[0])
 for i in range(2,len(cs)-1):a+=ccx(work[i-2],cs[i],work[i-1])
 return a+ccx(work[len(cs)-3],cs[-1],t)+inv(a)
def core(n,clauses,max_violations):
 k=max(1,max_violations.bit_length()); count=list(range(n,n+k)); flag=n+k; work=list(range(flag+1,flag+1+max(1,k-2+1)))
 add=[]
 for j in reversed(range(k)):add+=mcx([flag]+count[:j],count[j],work)
 body=[]
 for cl in clauses:
  # Reduce duplicates and omit tautologies, preserving false predicate exactly.
  cl=list(dict.fromkeys(cl))
  if any(-x in cl for x in cl):continue
  flip=sum((op('X',v-1) for v in cl if v>0),[])
  compute=flip+mcx([abs(v)-1 for v in cl],flag,work)+flip
  body+=compute+add+inv(compute)
 # Counter never wraps if the supplied maximum violation bound is valid.
 x=sum((op('X',q) for q in count),[])
 z=op('H',count[-1])+mcx(count[:-1],count[-1],work)+op('H',count[-1])
 return body+x+z+x+inv(body),work[-1]+1
def paired(n,soluble):
 # Seven distinct-variable clauses make 111 the sole solution for first 3.
 # Remaining variables forced to 1 by valid repeated-literal 3-CNF clauses.
 clauses=[tuple(-(j+1) if mask>>j&1 else j+1 for j in range(3)) for mask in range(7 + int(not soluble))]
 clauses += [(i,i,i) for i in range(4,n+1)]
 return run(n,clauses,n-2,f"n{n}_"+("unique_sat" if soluble else "unsat"))
def run(n,clauses,bound,tag):
 # The generator specializes only with a mathematically justified bound; generic
 # callers use len(clauses). The independent check derives counts from DIMACS.
 oracle,width=core(n,clauses,bound)
 h=sum((op('H',i) for i in range(n)),[])
 seq=h+oracle+h
 src=f'AXQIR 1 DENSE {width} 1 0\n'+''.join(f'{a} {b} {c} {d}\n' for a,b,c,d in seq)+'END\n'
 (R/(tag+'.axqir')).write_text(src)
 (R/(tag+'.cnf')).write_text(f'p cnf {n} {len(clauses)}\n'+''.join(' '.join(map(str,c))+' 0\n' for c in clauses))
 t=time.perf_counter()
 cp=subprocess.run([str(B/'axqirc.x86_64')],input=src.encode(),capture_output=True,timeout=10)
 if cp.returncode:raise RuntimeError((tag,cp.returncode,cp.stderr,len(seq),width))
 pkt=R/(tag+'.qvb');pkt.write_bytes(cp.stdout)
 ex=subprocess.run([str(B/'native_q_execute'),str(pkt)],capture_output=True,timeout=30)
 (R/(tag+'.log')).write_bytes(ex.stdout)
 if ex.returncode:raise RuntimeError((tag,ex.returncode,ex.stderr))
 weights={}
 for l in ex.stdout.decode().splitlines():
  if l.startswith('QVU_AMP'):
   i,re,im=(int(x.split('=')[1]) for x in l.split()[1:]);weights[i]=re*re+im*im
 tot=sum(weights.values());p=1-weights.get(0,0)/tot
 leak=sum(w for i,w in weights.items() if i>>n)/tot
 N=1<<n
 # Finite benchmark oracle only (not part of AXIOM execution).
 count=sum(all(any(bool((i>>(abs(v)-1))&1)==(v>0) for v in cl) for cl in clauses) for i in range(N))
 ideal=4*count*(N-count)/(N*N)
 row={'n':n,'m':len(clauses),'satisfying_assignments':count,'native_width':width,'gates':len(seq),'P_nonzero':p,'ideal':ideal,'ancilla_leak':leak,'wall_ms':round((time.perf_counter()-t)*1000,2)}
 print(json.dumps(row),flush=True)
 assert abs(p-ideal)<2e-4 and leak<1e-6
 return row
rows=[]
for n in [3,5,7,9]:
 for sat in [True,False]:rows.append(paired(n,sat))
# General counter bound m: overlap, repeated literals, tautologies, global-phase control.
for n,clauses,tag in [
 (3,[(1,2,3),(-1,-2,3),(1,-2,-3)],"generic_overlap"),
 (4,[(1,1,1),(-1,-1,-1),(2,3,4)],"generic_unsat"),
 (3,[(1,-1,2)],"generic_tautology"),
 (4,[(1,1,2),(-2,3,4),(-1,2,-3),(1,-3,4)],"generic_mixed")]:
 rows.append(run(n,clauses,len(clauses),tag))
(R/'results.json').write_text(json.dumps(rows,indent=2))
