"""Translate the actual independent test results to kernel-reducible Lean statements."""
from pathlib import Path
import json
R=Path(__file__).resolve().parents[1]
e=R/'evidence/formal_integration/qualification';rec=json.loads((e/'receipt.json').read_text())
lines=['import AdditionalBounds','namespace AXIOM.Hpoly.Audit','open AXIOM.Hpoly','set_option maxRecDepth 100000','set_option maxHeartbeats 0',
'''def truthFormula (m : Nat) : Formula :=
  ⟨3,((List.range 8).filter (fun v => !m.testBit v)).map
    (fun v => ⟨(List.finRange 3).map (fun i => ⟨i,!v.testBit i.val⟩),by simp⟩)⟩''',
'''def hornCode {n : Nat} (rs : List (Horn.Rule3 n)) : Nat :=
  match Horn.solve (rs.map Subtype.val) with
  | .sat _ => 1 | .unsat => 0 | .exhausted => 2''']
names=[]
def theorem(name,goal):
 names.append(name);lines.append(f'theorem {name} : {goal} := by decide')
def fin(x):return f'⟨{x},by decide⟩'
def readcnf(p):
 lines=p.read_text().splitlines();_,_,n,m=lines[0].split();return int(n),[tuple(map(int,l.split()[:-1])) for l in lines[1:]]
def formula(n,cs):
 clauses=[]
 for cl in cs:
  ls=','.join(f'⟨{fin(abs(l)-1)},{str(l>0).lower()}⟩' for l in cl)
  clauses.append(f'⟨[{ls}],by decide⟩')
 return f'(⟨{n},[{",".join(clauses)}]⟩ : Formula)'
def horn_rules(n,cs):
 rs=[]
 for c in sorted({tuple(sorted(set(c),key=lambda l:(abs(l),l))) for c in cs if not any(-l in c for l in c)}):
  pos=[l-1 for l in c if l>0];neg=[-l-1 for l in c if l<0]
  assert len(pos)<=1
  rs.append('⟨⟨['+','.join(fin(v) for v in neg)+'],'+('none' if not pos else 'some '+fin(pos[0]))+'⟩,by decide⟩')
 return f'([{",".join(rs)}] : List (Horn.Rule3 {n}))'
for r in rec['results']:
 name=r['name']
 if name.startswith('truth_'):
  m=int(name.split('_')[1]);theorem(name+'_count',f'count (evalMask (truthFormula {m})) (List.range 8) = {r["model_count"]}')
 if r['horn'] is not None and r['model_count'] is not None:
  n,cs=readcnf(e/'cases'/name/'formula.cnf')
  theorem(name+'_horn',f'hornCode {horn_rules(n,cs)} = {int(r["status"]=="SAT")}')
# Circuit proofs for the same gate sequence that ran through original AXQIR/QVU.
for name,n,cs in [('or3',3,[(1,2,3)]),('unique3',3,[(1,),(-2,),(3,)]),('unsat2',2,[(1,),(-1,)]),('mixed',3,[(-1,2,3),(1,-2,-3)])]:
 import sys
 sys.path.insert(0,str(R/'source'))
 import studio_integration as I
 w,marker,ops=I.r.predicate_program(n,cs)
 gs=[f'Gate.h {j}' for j in range(n)]+[f'Gate.x {t}' if op==1 else f'Gate.cx {a} {t}' if op==2 else f'Gate.ccx {a} {b} {t}' for op,a,b,t in ops]
 bits=list(range(n))+[marker]
 lines.append(f'def {name}_circuit : Circuit := ⟨{w},[{",".join(gs)}],[{",".join(map(str,bits))}]⟩')
 lines.append(f'def {name}_formula : Formula := {formula(n,cs)}')
 theorem(name+'_normalized',f'{name}_circuit.tickets.length = 2^{name}_circuit.hCount')
 theorem(name+'_checked_mask',f'count (fun bs => (bs[{n}]?.getD false) == verifyBits {name}_formula (bs.take {n})) {name}_circuit.tickets = 2^{n}')
 models=sum(I.s.sat(cs,x) for x in range(1<<n))
 theorem(name+'_marked_mass',f'count (fun bs => bs[{n}]?.getD false) {name}_circuit.tickets = {models}')
lines.extend([f'#print axioms {n}' for n in names]);lines.append('end AXIOM.Hpoly.Audit')
(R/'formal/NativeAudit.lean').write_text('\n'.join(lines)+'\n')
print('Generated',len(names),'kernel-checkable finite statements')
