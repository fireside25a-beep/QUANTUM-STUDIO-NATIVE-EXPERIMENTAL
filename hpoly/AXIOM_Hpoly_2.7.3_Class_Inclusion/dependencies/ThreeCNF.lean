import Amplification
namespace AXIOM.Hpoly
structure Literal (n : Nat) where
  idx : Fin n
  positive : Bool
  deriving DecidableEq, Repr
abbrev Clause (n : Nat) := { ls : List (Literal n) // ls.length ≤ 3 }
abbrev Assignment (n : Nat) := Fin n → Bool
structure Formula where
  width : Nat
  clauses : List (Clause width)
def evalLiteral {n : Nat} (a : Assignment n) (l : Literal n) : Bool :=
  a l.idx == l.positive
def evalClause {n : Nat} (a : Assignment n) (c : Clause n) : Bool :=
  c.val.any (evalLiteral a)
def evalFormula (f : Formula) (a : Assignment f.width) : Bool :=
  f.clauses.all (evalClause a)
def Satisfiable (f : Formula) : Prop := ∃ a, evalFormula f a = true
def maskAssignment (n mask : Nat) : Assignment n := fun i => mask.testBit i.val
def evalMask (f : Formula) (mask : Nat) : Bool :=
  evalFormula f (maskAssignment f.width mask)
def bitsAssignment (n : Nat) (bs : List Bool) : Assignment n :=
  fun i => bs[i.val]?.getD false
def verifyBits (f : Formula) (bs : List Bool) : Bool :=
  (bs.length == f.width) && evalFormula f (bitsAssignment f.width bs)

theorem literal_semantics {n : Nat} (a : Assignment n) (l : Literal n) :
    evalLiteral a l = true ↔ a l.idx = l.positive := by
  simp [evalLiteral]
theorem clause_semantics {n : Nat} (a : Assignment n) (c : Clause n) :
    evalClause a c = true ↔ ∃ l ∈ c.val, a l.idx = l.positive := by
  simp [evalClause, List.any_eq_true, literal_semantics]
theorem formula_semantics (f : Formula) (a : Assignment f.width) :
    evalFormula f a = true ↔
      ∀ c ∈ f.clauses, ∃ l ∈ c.val, a l.idx = l.positive := by
  simp [evalFormula, List.all_eq_true, clause_semantics]
theorem verifyBits_sound (f : Formula) (bs : List Bool)
    (h : verifyBits f bs = true) : Satisfiable f := by
  simp only [verifyBits, Bool.and_eq_true, beq_iff_eq] at h
  exact ⟨bitsAssignment f.width bs,h.2⟩
theorem reject_unsat (f : Formula) (h : ¬ Satisfiable f) (bs : List Bool) :
    verifyBits f bs = false := by
  cases hb : verifyBits f bs
  · rfl
  · exact False.elim (h (verifyBits_sound f bs hb))
theorem length_refusal (f : Formula) (bs : List Bool)
    (h : bs.length ≠ f.width) : verifyBits f bs = false := by
  simp [verifyBits,h]
theorem amplified_cnf (f : Formula) (xs : List (List Bool)) (q : Nat)
    (hq : 0<q) (hs : q * count (verifyBits f) xs ≥ xs.length) :
    3*(trials xs (2*q)).length ≤
      4*count (acceptAny (verifyBits f)) (trials xs (2*q)) :=
  amplified_success (verifyBits f) xs q hq hs
theorem cnf_unsat_amplification (f : Formula) (xs : List (List Bool)) (t : Nat)
    (h : ¬ Satisfiable f) :
    count (acceptAny (verifyBits f)) (trials xs t) = 0 :=
  all_reject_no_false_positive (verifyBits f) xs t (reject_unsat f h)

def literalCount {n : Nat} (cs : List (Clause n)) : Nat :=
  cs.foldr (fun c z => c.val.length + z) 0
theorem literal_count_bound {n : Nat} (cs : List (Clause n)) :
    literalCount cs ≤ 3*cs.length := by
  induction cs with
  | nil => simp [literalCount]
  | cons c cs ih =>
    have hc := c.property
    simp only [literalCount,List.foldr_cons,List.length_cons]
    change literalCount cs ≤ 3*cs.length at ih
    change c.val.length + literalCount cs ≤ 3 * (cs.length + 1)
    omega
theorem list_lookup_work_bound (f : Formula) :
    literalCount f.clauses * (f.width+1) ≤ 3*f.clauses.length*(f.width+1) :=
  Nat.mul_le_mul_right _ (literal_count_bound f.clauses)

-- Explicit self-delimiting encoding: unary length/index, followed by a sign.
def unary (n : Nat) : List Bool := List.replicate n true ++ [false]
def encodeLiteral {n : Nat} (l : Literal n) : List Bool :=
  unary l.idx.val ++ [l.positive]
def encodeClause {n : Nat} (c : Clause n) : List Bool :=
  unary c.val.length ++ c.val.flatMap encodeLiteral
def encodeFormula (f : Formula) : List Bool :=
  unary f.width ++ unary f.clauses.length ++ f.clauses.flatMap encodeClause
theorem unary_length (n : Nat) : (unary n).length = n+1 := by simp [unary]
theorem encoding_width_bound (f : Formula) : f.width ≤ (encodeFormula f).length := by
  simp [encodeFormula, unary_length]
  omega
#print axioms formula_semantics
#print axioms amplified_cnf
#print axioms cnf_unsat_amplification
#print axioms list_lookup_work_bound
end AXIOM.Hpoly
