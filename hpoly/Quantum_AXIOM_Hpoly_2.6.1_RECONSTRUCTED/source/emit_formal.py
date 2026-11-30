"""Finite local-relation certificates, using Lean's own triple closure and parity."""
from studio_hpoly import *
s=['import Lean','namespace AXIOM.Hpoly.Local','set_option maxRecDepth 4096','set_option maxHeartbeats 0', '''def members (t mask : Nat) : List Nat :=
  (List.range (2^t)).filter (fun x => mask.testBit x)
def closed (t mask : Nat) : Bool :=
  let xs := members t mask
  xs.all (fun x => xs.all (fun y => xs.all (fun z => mask.testBit ((x ^^^ y) ^^^ z))))
def cls (t mask : Nat) : Nat :=
  if mask = 0 then 0 else if closed t mask then 1 else 2
def parity (t h x : Nat) : Bool :=
  (List.range t).foldl (fun acc i => xor acc (h.testBit i && x.testBit i)) false
def equivalent (t mask : Nat) (rows : List (Nat × Bool)) : Bool :=
  (List.range (2^t)).all (fun x =>
    mask.testBit x == rows.all (fun r => parity t r.1 x == r.2))''']
audit=[]
for t in range(4):
 for mask in range(1<<(1<<t)):
  allowed={x for x in range(1<<t) if mask>>x&1};typ,rows=relation(t,allowed);c={'empty':0,'affine':1,'nonaffine':2}[typ];name=f'classification_{t}_{mask}'
  s+=[f'theorem {name} : cls {t} {mask} = {c} := by decide'];audit.append(name)
  if typ in ('affine','empty'):
   if typ=='empty':rows=[(0,1)]
   entries=', '.join(f'({h}, {str(bool(b)).lower()})' for h,b in rows)
   name=f'encoding_{t}_{mask}';s+=[f'theorem {name} : equivalent {t} {mask} [{entries}] = true := by decide'];audit.append(name)
s+=['end AXIOM.Hpoly.Local'];(HERE/'formal/LocalRelations.lean').write_text('\n'.join(s)+'\n');(HERE/'formal/LocalAudit.lean').write_text('import LocalRelations\n'+''.join(f'#print axioms AXIOM.Hpoly.Local.{n}\n' for n in audit))
print('Finite kernel-checked declarations:',len(audit))
