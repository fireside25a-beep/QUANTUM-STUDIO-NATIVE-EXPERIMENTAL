import PrunedAudit
namespace AXIOM.Hpoly
namespace RecursiveGenerator
def parseLiteral (n : Nat) (x : Int) : Option (Literal n) :=
  if h : 0<x.natAbs ∧ x.natAbs≤n then
    some ⟨⟨x.natAbs-1,by omega⟩,decide (0<x)⟩
  else none
def parseClause (n : Nat) (cs : List Int) : Option (Clause n) := do
  let ls ← cs.mapM (parseLiteral n)
  if h : ls.length≤3 then some ⟨ls,h⟩ else none
def parseFormula (n : Nat) (cs : List (List Int)) : Option Formula := do
  let clauses ← cs.mapM (parseClause n)
  return ⟨n,clauses⟩
def witnessString {n : Nat} (a : Option (Assignment n)) : String :=
  match a with
  | none => "U"
  | some a => toString ((List.finRange n).foldl (fun z i => z+(if a i then 2^i.val else 0)) 0)
def audit (name : String) (n : Nat) (cs : List (List Int)) : IO Unit := do
  match parseFormula n cs with
  | none => throw (IO.userError "parse failure")
  | some f =>
    let g := generate f
    let p := generatePruned f
    IO.println s!"AUDIT|{name}|{(backdoor f).length}|{g.leaves}|{witnessString g.witness}|{(freeBackdoor f).length}|{p.leaves}|{witnessString p.witness}"
end RecursiveGenerator
end AXIOM.Hpoly
