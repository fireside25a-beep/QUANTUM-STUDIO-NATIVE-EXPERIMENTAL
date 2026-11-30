import Std
namespace AXIOM
abbrev Assignment := Nat → Bool
structure Literal where
  var : Nat
  positive : Bool
  deriving DecidableEq, Repr
abbrev Clause := Literal × Literal × Literal
def evalLit (x : Assignment) (l : Literal) : Bool :=
  if l.positive then x l.var else !(x l.var)
def boolClause (a b c : Bool) : Bool := a || b || c
def bitEnergy (a : Bool) : Nat := if a then 0 else 1
def clauseEnergy (a b c : Bool) : Nat :=
  bitEnergy a * bitEnergy b * bitEnergy c
theorem clauseEnergy_zero (a b c : Bool) :
  clauseEnergy a b c = 0 ↔ boolClause a b c = true := by
  cases a <;> cases b <;> cases c <;> decide
theorem clauseEnergy_le_one (a b c : Bool) : clauseEnergy a b c ≤ 1 := by
  cases a <;> cases b <;> cases c <;> decide
def clauseTrue (x : Assignment) (c : Clause) : Bool :=
  boolClause (evalLit x c.1) (evalLit x c.2.1) (evalLit x c.2.2)
def violation (x : Assignment) (c : Clause) : Nat :=
  clauseEnergy (evalLit x c.1) (evalLit x c.2.1) (evalLit x c.2.2)
def energy (x : Assignment) : List Clause → Nat
  | [] => 0
  | c :: cs => violation x c + energy x cs
def satisfied (x : Assignment) : List Clause → Prop
  | [] => True
  | c :: cs => clauseTrue x c = true ∧ satisfied x cs
theorem energy_zero_iff (x : Assignment) (f : List Clause) :
    energy x f = 0 ↔ satisfied x f := by
  induction f with
  | nil => simp [energy, satisfied]
  | cons c cs ih =>
    simp only [energy, satisfied]
    have hc : violation x c = 0 ↔ clauseTrue x c = true := by
      unfold violation clauseTrue
      exact clauseEnergy_zero _ _ _
    constructor
    · intro h
      exact ⟨hc.mp (by omega), ih.mp (by omega)⟩
    · intro h
      have h1 := hc.mpr h.1
      have h2 := ih.mpr h.2
      omega
theorem energy_le_length (x : Assignment) (f : List Clause) :
    energy x f ≤ f.length := by
  induction f with
  | nil => simp [energy]
  | cons c cs ih =>
    have h := clauseEnergy_le_one (evalLit x c.1) (evalLit x c.2.1) (evalLit x c.2.2)
    change violation x c ≤ 1 at h
    simp only [energy, List.length_cons]
    omega
theorem exactSatEquivalence (f : List Clause) :
    (∃ x, energy x f = 0) ↔ (∃ x, satisfied x f) := by
  constructor
  · rintro ⟨x,h⟩
    exact ⟨x,(energy_zero_iff x f).1 h⟩
  · rintro ⟨x,h⟩
    exact ⟨x,(energy_zero_iff x f).2 h⟩
-- With modulus greater than the number of clauses, the accumulator cannot wrap.
theorem noCounterWrap (x : Assignment) (f : List Clause) (M : Nat)
    (h : f.length < M) : energy x f % M = energy x f := by
  exact Nat.mod_eq_of_lt (Nat.lt_of_le_of_lt (energy_le_length x f) h)
-- A nonwrapping addition can be undone, a mathematical compute/uncompute primitive.
theorem countUncompute (c d M : Nat) (h : c+d < M) :
    (c+d) % M - d = c := by rw [Nat.mod_eq_of_lt h]; omega
end AXIOM
