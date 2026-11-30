import ResolutionFinal
import DimacsAudit
namespace AXIOM.Hpoly.BinaryProjection
def resolutionAudit (name : String) (n : Nat) (cs : List (List Int)) : IO Unit := do
  match RecursiveGenerator.parseFormula n cs with
  | none => throw (IO.userError "malformed formula")
  | some f =>
    let g := generateT f
    IO.println s!"AUDIT|{name}|{(ternaryBackdoor f).length}|{(freeTernary f).length}|{g.leaves}|{RecursiveGenerator.witnessString g.witness}"
end AXIOM.Hpoly.BinaryProjection
