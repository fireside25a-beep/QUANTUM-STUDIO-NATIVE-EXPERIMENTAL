import Lean
namespace AXIOM
def bdot : List (Bool × Bool) → Bool
  | [] => false
  | (a,x)::xs => xor (a && x) (bdot xs)
def dotA : List (Bool × Bool × Bool) → Bool
  | [] => false
  | (a,_,x)::xs => xor (a && x) (dotA xs)
def dotB : List (Bool × Bool × Bool) → Bool
  | [] => false
  | (_,b,x)::xs => xor (b && x) (dotB xs)
def dotAdded : List (Bool × Bool × Bool) → Bool
  | [] => false
  | (a,b,x)::xs => xor ((xor a b) && x) (dotAdded xs)
theorem xor_cancel (a b : Bool) : xor (xor a b) b = a := by
  cases a <;> cases b <;> decide
theorem xor_distributes (a b x p q : Bool) :
    xor ((xor a b) && x) (xor p q) = xor (xor (a && x) p) (xor (b && x) q) := by
  cases a <;> cases b <;> cases x <;> cases p <;> cases q <;> decide
theorem row_dot_addition (xs : List (Bool × Bool × Bool)) :
    dotAdded xs = xor (dotA xs) (dotB xs) := by
  induction xs with
  | nil => rfl
  | cons v xs ih =>
    obtain ⟨a,b,x⟩ := v
    simp only [dotAdded,dotA,dotB,ih]
    exact xor_distributes a b x (dotA xs) (dotB xs)
theorem row_replacement_equiv (a b u v : Bool) :
    (a = u ∧ b = v) ↔ (xor a b = xor u v ∧ b = v) := by
  cases a <;> cases b <;> cases u <;> cases v <;> decide
theorem row_addition_preserves_solution (xs : List (Bool × Bool × Bool)) (u v : Bool) :
    (dotA xs = u ∧ dotB xs = v) ↔ (dotAdded xs = xor u v ∧ dotB xs = v) := by
  rw [row_dot_addition]
  exact row_replacement_equiv _ _ _ _
theorem impossible_row : ¬ (false = true) := by decide
-- A parity column with coefficient 1 has a unique pivot for every free input.
theorem unique_affine_pivot (free rhs value : Bool) :
    xor value free = rhs ↔ value = xor rhs free := by
  cases free <;> cases rhs <;> cases value <;> decide
-- CNOT as an actual Boolean permutation at basis level.
def cnot (a b : Bool) : Bool × Bool := (a,xor a b)
theorem cnot_involution (a b : Bool) : cnot (cnot a b).1 (cnot a b).2 = (a,b) := by
  cases a <;> cases b <;> decide
theorem cnot_injective (a b c d : Bool) :
    cnot a b = cnot c d → a = c ∧ b = d := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide
-- The ancilla accumulates XOR then resets by the measured deterministic bit.
theorem readout_reset (acc rhs : Bool) (h : acc = rhs) : xor acc rhs = false := by
  rw [h]; cases rhs <;> decide
theorem contradiction_provenance (left right : Bool) :
    (left = right) → ¬ (xor left right = true) := by
  cases left <;> cases right <;> decide
end AXIOM
