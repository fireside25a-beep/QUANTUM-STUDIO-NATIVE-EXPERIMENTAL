import TseitinEncoding
namespace AXIOM.Hpoly.Horn
open AXIOM.Hpoly

/-- Instrument exactly the sweep transitions of the proved Horn solver.
The counter is not derived from an observed successful trace. -/
def costedSolveFrom {n : Nat} (rs : List (Rule n)) :
    Nat → Assignment n → Result n × Nat
  | 0,_ => (.exhausted,0)
  | fuel+1,a =>
    match sweep rs a with
    | none => (.unsat,1)
    | some b =>
      if equalAssignment a b then (.sat b,1)
      else let (res,sweeps) := costedSolveFrom rs fuel b
           (res,sweeps+1)

theorem costed_equivalence {n : Nat} (rs : List (Rule n)) (fuel : Nat)
    (a : Assignment n) :
    (costedSolveFrom rs fuel a).1 = solveFrom rs fuel a ∧
      (costedSolveFrom rs fuel a).2 ≤ fuel := by
  induction fuel generalizing a with
  | zero => simp [costedSolveFrom,solveFrom]
  | succ t ih =>
    cases hs : sweep rs a with
    | none => simp [costedSolveFrom,solveFrom,hs]
    | some b =>
      cases he : equalAssignment a b with
      | true => simp [costedSolveFrom,solveFrom,hs,he]
      | false =>
        have h := ih b
        cases hr : costedSolveFrom rs t b with
        | mk r k =>
          rw [hr] at h
          simp [costedSolveFrom,solveFrom,hs,he,hr,h.1]
          exact h.2

def costedSolve {n : Nat} (rs : List (Rule n)) : Result n × Nat :=
  costedSolveFrom rs (n+1) (fun _ => false)

theorem measured_sweep_budget {n : Nat} (rs : List (Rule n)) :
    (costedSolve rs).1 = solve rs ∧ (costedSolve rs).2 ≤ n+1 ∧
      (costedSolve rs).2 * rs.length ≤ (n+1)*rs.length := by
  have h := costed_equivalence rs (n+1) (fun _ => false)
  exact ⟨h.1,h.2,Nat.mul_le_mul_right _ h.2⟩

theorem directly_counted_generation_bound {n : Nat} (rs : List (Rule3 n)) :
    let f := toFormula rs
    let L := (encodeFormula f).length
    let k := (costedSolve (rs.map Subtype.val)).2
    L + 8*(k*rs.length) + 4*(n+1) + 8*(rs.length+1)
      ≤ 24*(L+1)^2 := by
  dsimp
  have h := (measured_sweep_budget (rs.map Subtype.val)).2.2
  simp only [List.length_map] at h
  have h' := horn_generation_bound rs
  dsimp [hornGenerationWork] at h'
  omega

#print axioms costed_equivalence
#print axioms measured_sweep_budget
#print axioms directly_counted_generation_bound
end AXIOM.Hpoly.Horn
