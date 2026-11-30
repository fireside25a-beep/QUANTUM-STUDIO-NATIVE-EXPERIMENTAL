"""Export every distinct arithmetic recurrence from the certified factor data."""
import argparse,re
from separator import *
def main():
 ap=argparse.ArgumentParser();ap.add_argument('--study',required=True,type=Path);ap.add_argument('--formal',required=True,type=Path);ap.add_argument('--inventory',required=True,type=Path);a=ap.parse_args()
 add=set();mul=set();na=nm=0
 for d in sorted(a.study.glob('*/factor_certificate.json')):
  g=json.loads(d.read_text());fs=g['factors']
  for st in g['steps']:
   vals=list(map(int,st['product']));v=list(map(int,fs[st['message']]['values']));h=len(v)
   for x,y,z in zip(vals[:h],vals[h:],v):
    assert x+y==z;add.add((x,y,z));na+=1
   for x,z in enumerate(vals):
    r=1;di={q:(x>>i)&1 for i,q in enumerate(st['scope'])}
    for j in st['incoming']:
     f=fs[j];b=int(f['values'][sum(di[q]<<i for i,q in enumerate(f['scope']))]);mul.add((r,b,r*b));r*=b;nm+=1
    assert r==z
  r=1
  for j in g['constants']:
   b=int(fs[j]['values'][0]);mul.add((r,b,r*b));r*=b;nm+=1
  assert r==int(g['count'])
 f=a.formal;names=[];s=['import Lean','set_option maxRecDepth 15000','set_option maxHeartbeats 0','namespace QuantumAXIOM.SeparatorEvidence','def addOK (t : Nat × Nat × Nat) : Bool := t.1 + t.2.1 == t.2.2','def mulOK (t : Nat × Nat × Nat) : Bool := t.1 * t.2.1 == t.2.2']
 for kind,rows in [('add',add),('mul',mul)]:
  rows=sorted(rows)
  for start in range(0,len(rows),48):
   name=f'{kind}_{start//48:04}';names.append(name)
   table=',\n'.join(f'({x},{y},{z})' for x,y,z in rows[start:start+48])
   s.append(f'theorem {name} : ([{table}] : List (Nat × Nat × Nat)).all {kind}OK = true := by decide')
 s.append('end QuantumAXIOM.SeparatorEvidence')
 (f/'FactorArithmetic.lean').write_text('\n'.join(s)+'\n')
 (f/'ArithmeticAudit.lean').write_text('import FactorArithmetic\n'+'\n'.join('#print axioms QuantumAXIOM.SeparatorEvidence.'+x for x in names)+'\n')
 generic=re.findall(r'^theorem (\w+)',(f/'SeparatorSemantics.lean').read_text(),re.M)
 (f/'SemanticAudit.lean').write_text('import SeparatorSemantics\n'+'\n'.join('#print axioms QuantumAXIOM.Separator.'+x for x in generic)+'\n')
 save(a.inventory,dict(add_relations=na,multiply_relations=nm,distinct_add=len(add),distinct_multiply=len(mul),arithmetic_theorems=len(names),generic_theorems=len(generic),proof_method='Lean kernel reduction by decide; no native_decide',arithmetic_statement_sha256=sha((f/'FactorArithmetic.lean').read_bytes())))
 print('EXPORTED',len(names),len(generic),flush=True)
if __name__=='__main__':main()
