"""Additive tensor composition with the preserved 2.4 affine machine.
No original source or artifact is modified or duplicated in the supplement."""
from reversible import *
from coherent_program import build_program, simulate
from independent import solver_verify
import argparse
def fnv(data):
 h=14695981039346656037
 for x in data:h=((h^x)*1099511628211)&MASK
 return h
def main(base):
 E=ROOT/'evidence/hybrid';E.mkdir(exist_ok=True,parents=True)
 prev=base/'evidence/module2/benchmark_2047'
 raw=(prev/'input.axaf').read_bytes();magic,n,m,res=struct.unpack_from('<4Q',raw)
 assert n==2047 and m==84 and len(raw)==32+264*m
 A=[];b=[]
 for i in range(m):
  z=struct.unpack_from('<33Q',raw,32+264*i)
  A.append(sum(x<<(64*j) for j,x in enumerate(z[:32])));b.append(z[-1])
 used=0
 for a in A:used|=a
 chosen=[i for i in range(n) if not (used>>i)&1][:9];assert len(chosen)==9
 # Independent rank and consistency, from original descriptor.
 piv={}
 for a,y in zip(A,b):
  v=a|(y<<n)
  while v&((1<<n)-1):
   j=(v&-v).bit_length()-1
   if j in piv:v^=piv[j]
   else:piv[j]=v;break
  else:assert v==0
 r=len(piv);assert r==84
 # Rerun original native affine compiler, not just its metadata.
 p,gt=run([base/'bin/affine_optimized.x86_64'],raw);assert p.returncode==0 and p.stdout==(prev/'generated.axqs').read_bytes()
 h=list(struct.unpack_from('<8Q',p.stdout));ops=[struct.unpack_from('<4Q',p.stdout,64+32*j) for j in range(h[3])]
 removed=[];keep=[]
 for gate in ops:
  op,u,v,c=gate
  if op==1 and u in chosen:removed.append(u)
  else:
   assert u not in chosen and (op!=4 or v not in chosen)
   keep.append(gate)
 assert sorted(removed)==chosen
 body=b''.join(pack(q) for q in keep);h[3]=len(keep);h[4]=64+len(body);h[6]=fnv(body)
 core=pack(h)+body;(E/'affine_tensor_core.axqs').write_bytes(core)
 q,tt=run([base/'bin/quantum-tableau-optin'],core);assert q.returncode==0
 t=struct.unpack_from('<8Q',q.stdout);assert t[2]==n+1 and t[3]==len(keep) and t[4]==m
 for i in range(m):
  step,anc,y,flag=struct.unpack_from('<4Q',q.stdout,64+32*i);assert anc==n and y==b[i] and flag==1
 (E/'affine_tensor_core.axqo').write_bytes(q.stdout)
 # New standalone local formula and exact native count / independent gate execution.
 local=[(1,2,3),(4,5,6),(7,8,9)];g=compile_frontier(9,local);independent_graph(g,local)
 vals,arr,ct,x,trace=count_and_witness(g);assert vals[g['root']]==343
 plan,qualification=transition_plan(g,vals,arr);small=coherent_small(g,vals,local)
 program=build_program(9,343,plan);register=simulate(9,local,343,plan,program);assert register["all_history_and_scratch_zero"]
 save(E/"nonaffine_local_program.json",program)
 save(E/"nonaffine_local_register_receipt.json",register)
 nw,mark,gates_=predicate_program(9,local);predicate_check(9,local,nw,mark,gates_,list(range(512)))
 save(E/'nonaffine_local_plan.json',dict(coordinate_map_one_based=[i+1 for i in chosen],layers=plan,solution_count=343))
 save(E/'nonaffine_local_predicate.json',dict(wires=nw,target=mark,gates=gates_))
 # Use the original verified particular affine assignment only as an independent witness;
 # the new generation algorithm is not given that assignment.
 prior=json.loads((prev/'verified_result.json').read_bytes())
 w=sum(1<<j for j in prior['rank_evidence']['particular_one_coordinates'])
 for k,j in enumerate(chosen):w=(w&~(1<<j))|(((x>>k)&1)<<j)
 assert all((a&w).bit_count()%2==y for a,y in zip(A,b))
 _,orig=read_dimacs((prev/'encoding.cnf').read_bytes())
 extra=[tuple(chosen[abs(l)-1]+1 for l in c) for c in local]
 allc=orig+extra;assert sat(allc,w)
 cnf=E/'hybrid.cnf';cnf.write_bytes(dimacs(n,allc))
 sol,stdout,proof,st,pt=solver_verify(cnf,E/'proof.lrat',n,allc,True,base/'bin/cadical-2.1.2',base/'bin/cake_lpr')
 (E/'cadical.stdout').write_bytes(stdout)
 count=343*(1<<(n-r-9))
 result=dict(n=n,m_affine=m,rank=r,removed_hadamards=chosen,original_packet_sha256=sha(p.stdout),tensor_core_sha256=sha(core),tableau_sha256=sha(q.stdout),nonaffine_count=343,affine_remaining_nullity=n-r-9,exact_combined_count=str(count),factorized_count='343 * 2^1954',witness_hex=hex(w),all_original_and_new_clauses_hold=True,solver=sol,local_coherent_check=small,local_reversible_transition_pairs=qualification['transition_pairs'])
 save(E/'result.json',result)
 save(E/'timing.json',dict(affine_generation_ns=gt,affine_tableau_ns=tt,local_count_ns=ct,solver_ns=st))
 print('HYBRID PASS',result['factorized_count'],len(keep),'native affine gates',flush=True)
if __name__=='__main__':
 ap=argparse.ArgumentParser();ap.add_argument('--affine-release',required=True,type=Path);a=ap.parse_args();main(a.affine_release.resolve())
