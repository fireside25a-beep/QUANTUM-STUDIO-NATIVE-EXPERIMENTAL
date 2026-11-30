import Lean
namespace QuantumAXIOM.Separator

def sum : List Nat → Nat
  | [] => 0
  | a :: as => a + sum as

def prod : List Nat → Nat
  | [] => 1
  | a :: as => a * prod as

theorem factor_binary (outside u v : Nat) :
    outside * u + outside * v = outside * (u + v) := by
  exact (Nat.mul_add outside u v).symm

theorem factor_finite (outside : Nat) (rows : List Nat) :
    sum (rows.map (outside * ·)) = outside * sum rows := by
  induction rows with
  | nil => simp [sum]
  | cons a as ih => simp [sum, ih, Nat.mul_add]

theorem product_append (as bs : List Nat) :
    prod (as ++ bs) = prod as * prod bs := by
  induction as with
  | nil => simp [prod]
  | cons a as ih => simp [prod, ih, Nat.mul_assoc]

theorem positive_branch (a b : Nat) (h : a > 0) : a+b > 0 := by omega

theorem marginal_zero (a b : Nat) (h : a+b=0) : a=0 ∧ b=0 := by omega

theorem cancellation (outside a b : Nat) :
    (outside*b)*(a+b) = b*(outside*(a+b)) := by
  simp [Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]

/-- A positive conditional can be represented without the outside factor. -/
theorem conditional_fraction (outside a b : Nat)
    (h : outside > 0) (hm : a+b > 0) :
    outside*a + outside*b > 0 ∧
    (outside*b)*(a+b) = b*(outside*a+outside*b) := by
  constructor
  · rw [factor_binary]; exact Nat.mul_pos h hm
  · rw [factor_binary]; exact cancellation outside a b

/-- Equal conditional ratios have the same complementary branch ratio. -/
theorem complement_ratio (a b c d : Nat)
    (h : b*(c+d)=d*(a+b)) : a*(c+d)=c*(a+b) := by
  have e : (a+b)*(c+d) = (c+d)*(a+b) := Nat.mul_comm _ _
  rw [Nat.add_mul, Nat.add_mul, h] at e
  omega

def pathNum : List Nat → Nat
  | [] => 1
  | a :: as => a * pathNum as

/-- For the entire sequence of positive completion counts, the numerator
    product of child counts times the root equals the denominator product
    times the final count. This is not a floating-point assertion. -/
theorem telescope (root final : Nat) (middle : List Nat) :
    root * pathNum (middle ++ [final]) =
    final * pathNum (root :: middle) := by
  induction middle generalizing root with
  | nil => simp [pathNum, Nat.mul_comm]
  | cons x xs ih =>
    simp only [List.cons_append, pathNum]
    calc
      root * (x * pathNum (xs ++ [final])) =
          root * (final * pathNum (x :: xs)) := by rw [ih]
      _ = final * (root * (x * pathNum xs)) := by
        simp [pathNum, Nat.mul_assoc, Nat.mul_comm, Nat.mul_left_comm]

/-- X-conjugation computes an exact equality bit from nonmatching controls. -/
def eqFlag (x p : Bool) : Bool := !(x ^^ p)
theorem conjugation_match (x p : Bool) : eqFlag x p = (x == p) := by
  cases x <;> cases p <;> decide

theorem clean_flag (flag matchBit : Bool) :
    (flag ^^ matchBit) ^^ matchBit = flag := by
  cases flag <;> cases matchBit <;> decide

def starWays : Nat → Nat → Nat
  | _, 0 => 1
  | a, k+1 => a * starWays a k

theorem star_product (a k : Nat) : starWays a k = a^k := by
  induction k with
  | zero => rfl
  | succ k ih => simp [starWays, ih, Nat.pow_succ, Nat.mul_comm]

theorem star_count (k : Nat) :
    starWays 4 k + starWays 3 k = 4^k + 3^k := by simp [star_product]

theorem hybrid_count (k : Nat) :
    starWays 1 k + starWays 2 k = 1 + 2^k := by simp [star_product]

end QuantumAXIOM.Separator
