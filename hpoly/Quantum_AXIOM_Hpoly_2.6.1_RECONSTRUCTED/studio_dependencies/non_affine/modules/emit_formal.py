"""Emit independently checkable finite Lean propositions from saved count evidence."""
from native import *
import argparse
def main():
 E=ROOT/'evidence/study';summ=json.loads((E/'summary.json').read_bytes())
 output=ROOT/'formal/FiniteCertificates.lean'
 s=['''import Lean
namespace QuantumAXIOM.NonAffine.Finite
set_option maxRecDepth 100000
set_option maxHeartbeats 0

def recurrenceOK (edges : Array (Nat × Nat)) (counts : Array Nat) : Bool :=
  counts.size == edges.size && counts.size >= 2 &&
  counts[0]! == 0 && counts[1]! == 1 &&
  ((List.range counts.size).drop 2).all (fun i =>
    let (a,b) := edges[i]!
    a < i && b < i && counts[i]! == counts[a]! + counts[b]!)

def localOK (xs : List (Nat × Nat × Nat)) : Bool :=
  xs.all (fun (s,a,b) => s == a+b)

def lit (x : Nat) (l : Int) : Bool :=
  Nat.testBit x (l.natAbs-1) == (l > 0)

def formula (x : Nat) (cs : List (List Int)) : Bool :=
  cs.all (fun c => c.any (lit x))

def exactCount (n : Nat) (cs : List (List Int)) : Nat :=
  ((List.range (2^n)).filter (fun x => formula x cs)).length
''']
 names=[];stat=dict(linked_graph_checks=0,wide_local_arithmetic_chunks=0,independent_truth_table_checks=0)
 for r in summ['results']:
  name=r['case'];d=E/name;c=json.loads((d/'count_certificate.json').read_bytes());edges=c['edges'];vals=list(map(int,c['counts']))
  assert vals[c['root']]==int(r['solutions']) and len(vals)==len(edges) and vals[:2]==[0,1]
  for i,(a,b) in enumerate(edges[2:],2):assert a<i and b<i and vals[i]==vals[a]+vals[b]
  def proof(n,p):
   names.append(n);s.append(f'theorem {n} : {p} := by decide\n')
  if len(vals)<=400:
   edge='#[ '+', '.join(f'({a},{b})' for a,b in edges)+' ]'
   count='#[ '+', '.join(hex(v) for v in vals)+' ]'
   proof(name+'_graph',f'recurrenceOK {edge} {count} = true')
   stat['linked_graph_checks']+=1
  else:
   # Exact local arithmetic, with linkage separately checked above and by native/independent graph verification.
   # Small chunks avoid large kernel evaluation depth; no native_decide.
   for k in range(2,len(vals),80):
    triples='['+', '.join(f'({hex(vals[i])},{hex(vals[edges[i][0]])},{hex(vals[edges[i][1]])})' for i in range(k,min(k+80,len(vals))))+']'
    proof(f'{name}_recurrence_{k}',f'localOK {triples} = true')
    stat['wide_local_arithmetic_chunks']+=1
  if r['n']<=10:
   n,cs=__import__('frontier').read_dimacs((d/'formula.cnf').read_bytes())
   fmt='['+', '.join('['+', '.join(str(l) for l in q)+']' for q in cs)+']'
   proof(name+'_truth',f'exactCount {n} {fmt} = {r["solutions"]}')
   stat['independent_truth_table_checks']+=1
 s.append('end QuantumAXIOM.NonAffine.Finite\n')
 output.write_text('\n'.join(s))
 (ROOT/'formal/FiniteAudit.lean').write_text('import FiniteCertificates\n'+'\n'.join('#print axioms QuantumAXIOM.NonAffine.Finite.'+n for n in names)+'\n')
 save(ROOT/'evidence/formal_certificate_inventory.json',dict(**stat,total=len(names),source_sha256=sha(output.read_bytes())))
 print(stat,len(names),output.stat().st_size)
if __name__=='__main__':main()
