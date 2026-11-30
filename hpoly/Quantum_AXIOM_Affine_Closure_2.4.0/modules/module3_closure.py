"""Module 3: derive only instance-specific closure from verified Module 2.
The general conditional implication is stated separately and never inferred
from finite experiments. This module emits deterministic data and Lean proofs."""
from common import *
import struct
def mask(indices):
 assert len(indices)==len(set(indices))
 return sum(1<<i for i in indices)
def read_case(item):
 d=E/'module2'/item['case'];raw=(d/'verified_result.json').read_bytes();assert sha(raw)==item['result_sha256']
 x=json.loads(raw);q=x['rank_evidence'];n=q['data_variables'];m=q['rows'];r=q['rank'];aug=q['augmented_rank']
 assert q['right_kernel_dimension']==n-r and q['left_kernel_dimension']==m-r
 desc=(d/'input.axaf').read_bytes();assert sha(desc)==x['input_sha256']
 A=[];rhs=[]
 for i in range(m):
  row=struct.unpack_from('<33Q',desc,32+264*i);A.append(sum(v<<(64*j) for j,v in enumerate(row[:32])));rhs.append(row[-1])
 R=[mask(z['coordinates']) for z in q['reduced_rows']]
 rb=[z['rhs'] for z in q['reduced_rows']]
 U=[z['original_row_indices'] for z in q['reduced_rows']]
 piv=q['pivot_coordinates'];assert len(piv)==r
 # Certificate-only direct algebra, not another Gaussian elimination implementation.
 for i,provenance in enumerate(U):
  a=b=0
  for j in provenance:a^=A[j];b^=rhs[j]
  assert a==R[i] and b==rb[i]
 for i,p in enumerate(piv):
  assert all((v>>p&1)==int(j==i) for j,v in enumerate(R))
 assert not any(R[r:])
 # Every original row is in the span of the first r reduced rows, by pivot coordinates.
 for a in A:
  v=0
  for i,p in enumerate(piv):
   if a>>p&1:v^=R[i]
  assert v==a
 assert aug==r+int(any(rb[r:]))
 # Verified rank certificate implies the exact affine solution count.
 consistent=aug==r;assert consistent==q['consistent']
 if consistent:
  c=x['circuit_evidence'];assert c['affine_map_rank']==n-r and c['coherent_support_power_of_two']==n-r and c['all_original_rows_hold_symbolically'] and c['readout_suffix_exact'] and not c['postselection_required']
  assert x['solver_evidence']['status']=='SAT'
  result=dict(exact_support=f'2^{n-r}',uniform_probability=f'2^(-{n-r})',valid_witness_probability='1',deterministic_check_count=m)
 else:
  assert x['native_evidence']['coefficient_xor_zero'] and x['native_evidence']['rhs_xor']==1 and x['solver_evidence']['status']=='UNSAT' and x['solver_evidence']['checker_output']=='s VERIFIED UNSAT'
  result=dict(exact_support='0',valid_witness_probability='0',contradiction_row_indices=x['native_evidence']['contradiction_row_indices'])
 return dict(case=item['case'],module2_sha256=item['result_sha256'],n=n,m=m,rank=r,augmented_rank=aug,kernel_dimension=n-r,left_kernel_dimension=m-r,closed_result=result,left_dependencies=q['left_dependencies']),dict(A=A,b=rhs,R=R,rb=rb,U=U,piv=piv,n=n,r=r,aug=aug)
def lean_list(xs):return '['+', '.join(str(x) for x in xs)+']'
def emit_lean(cases):
 # The check uses original and reduced row literals, provenance and pivot columns.
 # Its proof checks finite certificates by kernel reduction, not native_decide.
 text="""import Lean
namespace AXIOMClosure
set_option maxRecDepth 100000
set_option maxHeartbeats 0

def xorSelected (rows : List Nat) (ids : List Nat) : Nat :=
  ids.foldl (fun v i => Nat.xor v (rows[i]!)) 0

def provenanceOK (a ar : List Nat) (u : List (List Nat)) : Bool :=
  (List.range ar.length).all fun i =>
    (u[i]!).all (fun j => j < a.length) && xorSelected a u[i]! == ar[i]!

def pivotsOK (r p : List Nat) : Bool :=
  (List.range p.length).all fun i =>
    (List.range r.length).all fun j => Nat.testBit r[j]! p[i]! == (i == j)

def spanOK (a r p : List Nat) : Bool :=
  a.all fun row => xorSelected r ((List.range p.length).filter fun j => Nat.testBit row p[j]!) == row

def tailOK (r : List Nat) (k : Nat) : Bool :=
  (r.drop k).all fun x => x == 0

def inconsistentTail (b : List Nat) (k : Nat) : Bool :=
  (b.drop k).any fun x => x == 1
"""
 for name,data in cases:
  ns=name.replace('-','_')
  A=data['A'];R=data['R'];b=data['b'];rb=data['rb'];U=data['U'];p=data['piv'];n=data['n'];rank=data['r'];aug=data['aug']
  # Use hexadecimal literals (exact bitsets); Nat bitwise operations are kernel checked.
  nlist=lambda x:'['+', '.join(hex(v) for v in x)+']'
  defs={f'{ns}_a':nlist(A),f'{ns}_ar':nlist(R),f'{ns}_augA':nlist([v|(b[i]<<n) for i,v in enumerate(A)]),f'{ns}_augR':nlist([v|(rb[i]<<n) for i,v in enumerate(R)]),f'{ns}_p':lean_list(p),f'{ns}_rhs':lean_list(rb)}
  for d,v in defs.items():text+=f'\ndef {d} : List Nat := {v}\n'
  text+=f'\ndef {ns}_u : List (List Nat) := ['+', '.join(lean_list(z) for z in U)+']\n'
  for label,prop in [('provenance',f'provenanceOK {ns}_augA {ns}_augR {ns}_u = true'),('pivot_identity',f'pivotsOK {ns}_ar {ns}_p = true'),('span',f'spanOK {ns}_a {ns}_ar {ns}_p = true'),('zero_tail',f'tailOK {ns}_ar {rank} = true'),('augmented_tail',f'inconsistentTail {ns}_rhs {rank} = '+('true' if aug>rank else 'false'))]:
   text+=f'\ntheorem {ns}_{label} : {prop} := by decide\n'
 text+='\nend AXIOMClosure\n'
 (ROOT/'formal/VerifiedRankCertificates.lean').write_text(text)
def main():
 summ=(E/'module2/deterministic_summary.json').read_bytes();obj=json.loads(summ);assert obj['all_pass']
 closed=[];data=[]
 for item in obj['cases']:
  z,c=read_case(item);closed.append(z);data.append((z['case'],c))
 result=dict(module2_summary_sha256=sha(summ),instance_results=closed,closed_general_affine_theorem='Every consistent affine system of rank r over GF(2) has a uniform Clifford preparation over exactly 2^(n-r) solutions; an inconsistent system has a verifiable combination uA=0, ub=1.',conditional_general_consequence='If a uniform polynomial-time circuit generator yields witnesses for every satisfiable arbitrary 3-CNF with inverse-polynomial success probability, then SAT is in BQP by independent repetition and deterministic verification; NP and coNP are contained in BQP. The hypothesis is not established.',open_scope=['unrestricted 3-SAT witness generation','P versus NP','general NP or QMA versus BQP'],experimental_closure_scope='Six specified affine instances, all proof and circuit checks repeated; this does not prove a general asymptotic witness generator.')
 d=E/'module3';d.mkdir(exist_ok=True);write_json(d/'closure_result.json',result)
 emit_lean(data)
 print(json.dumps(result,indent=2))
if __name__=='__main__':main()
