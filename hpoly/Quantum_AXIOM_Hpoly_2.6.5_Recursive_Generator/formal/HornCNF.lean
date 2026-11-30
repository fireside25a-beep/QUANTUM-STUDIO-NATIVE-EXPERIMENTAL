import HornClosure
namespace AXIOM.Hpoly.Horn
open AXIOM.Hpoly
def Rule.literals {n : Nat} (r : Rule n) : List (Literal n) :=
  r.body.map (fun i => ⟨i,false⟩) ++
    (match r.head with | none => [] | some h => [⟨h,true⟩])
abbrev Rule3 (n : Nat) := { r : Rule n // r.literals.length ≤ 3 }
def Rule3.toClause {n : Nat} (r : Rule3 n) : Clause n := ⟨r.val.literals,r.property⟩
def toFormula {n : Nat} (rs : List (Rule3 n)) : Formula :=
  ⟨n,rs.map Rule3.toClause⟩
theorem negative_literals {n : Nat} (a : Assignment n) (bs : List (Fin n)) :
    (bs.map (fun i => (⟨i,false⟩ : Literal n))).any (evalLiteral a) =
    !(bs.all a) := by
  induction bs with
  | nil => rfl
  | cons i bs ih =>
    simp only [List.map_cons,List.any_cons,List.all_cons,ih,evalLiteral]
    cases a i <;> cases bs.all a <;> rfl
theorem horn_clause_equivalence {n : Nat} (r : Rule3 n) (a : Assignment n) :
    evalClause a r.toClause = true ↔ satisfied a r.val := by
  unfold evalClause Rule3.toClause Rule.literals satisfied fires
  rw [List.any_append, negative_literals]
  cases hh : r.val.head with
  | none =>
    cases ha : r.val.body.all a <;> simp [ha,hh]
  | some i =>
    cases ha : r.val.body.all a <;> cases hi : a i <;> simp [ha,hi,hh,evalLiteral]
theorem horn_formula_equivalence {n : Nat} (rs : List (Rule3 n)) (a : Assignment n) :
    evalFormula (toFormula rs) a = true ↔ model a (rs.map Subtype.val) := by
  simp only [evalFormula,toFormula,List.all_map,List.all_eq_true,Function.comp_def,
    model,List.mem_map]
  constructor
  · intro h r hr
    obtain ⟨s,hs,rfl⟩ := hr
    exact (horn_clause_equivalence s a).1 (h s hs)
  · intro h r hr
    exact (horn_clause_equivalence r a).2 (h r.val ⟨r,hr,rfl⟩)
theorem horn_3cnf_closed {n : Nat} (rs : List (Rule3 n)) :
    match solve (rs.map Subtype.val) with
    | .sat a => evalFormula (toFormula rs) a = true
    | .unsat => ¬ Satisfiable (toFormula rs)
    | .exhausted => False := by
  have h := horn_closure (rs.map Subtype.val)
  cases hs : solve (rs.map Subtype.val) with
  | sat a =>
    rw [hs] at h
    exact (horn_formula_equivalence rs a).2 h
  | unsat =>
    rw [hs] at h
    intro ⟨a,ha⟩
    exact h ⟨a,(horn_formula_equivalence rs a).1 ha⟩
  | exhausted => rw [hs] at h; exact h
#print axioms horn_clause_equivalence
#print axioms horn_formula_equivalence
#print axioms horn_3cnf_closed
end AXIOM.Hpoly.Horn
