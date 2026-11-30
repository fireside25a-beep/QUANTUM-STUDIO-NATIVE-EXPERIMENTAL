import Std
import Std.Tactic.BVDecide

namespace AXIOM.LocalSchedules

abbrev Lit := Nat × Bool
abbrev Clause := List Lit
abbrev Formula := List Clause

def evalLit (x : Nat → Bool) (l : Lit) : Bool := x l.1 == l.2
def evalClause (x : Nat → Bool) (c : Clause) : Bool := c.any (evalLit x)
def evalFormula (x : Nat → Bool) (f : Formula) : Bool := f.all (evalClause x)

theorem evalClauseRepeated (x : Nat → Bool) (l : Lit) (c : Clause) :
    evalClause x (l :: l :: c) = evalClause x (l :: c) := by
  simp [evalClause, List.any_cons, Bool.or_assoc]

theorem evalClauseTautology (x : Nat → Bool) (v : Nat) (c : Clause) :
    evalClause x ((v, true) :: (v, false) :: c) = true := by
  cases h : x v <;> simp [evalClause, evalLit, h]

theorem evalFormulaAppend (x : Nat → Bool) (f g : Formula) :
    evalFormula x (f ++ g) = (evalFormula x f && evalFormula x g) := by
  simp [evalFormula, List.all_append]

theorem clauseSatisfiedOfMember (x : Nat → Bool) (f : Formula) (c : Clause)
    (h : c ∈ f) (hs : evalFormula x f = true) :
    evalClause x c = true := by
  exact (List.all_eq_true.mp hs) c h

def insertClause (c : Clause) (f : Formula) : Formula :=
  if c ∈ f then f else c :: f

theorem dedupInsertionPreservesFormula (x : Nat → Bool) (f : Formula) (c : Clause) :
    evalFormula x (insertClause c f) = evalFormula x (c :: f) := by
  unfold insertClause
  split
  · rename_i hm
    change evalFormula x f = (evalClause x c && evalFormula x f)
    cases hf : evalFormula x f with
    | false => simp
    | true =>
      have hc := clauseSatisfiedOfMember x f c hm hf
      simp [hc]
  · rfl

def uniqueClauses : Formula → Formula
  | [] => []
  | c :: cs => insertClause c (uniqueClauses cs)

theorem dedupPreservesFormula (x : Nat → Bool) (f : Formula) :
    evalFormula x (uniqueClauses f) = evalFormula x f := by
  induction f with
  | nil => rfl
  | cons c cs ih =>
    simp only [uniqueClauses, dedupInsertionPreservesFormula]
    simp [evalFormula] at ih ⊢
    rw [ih]

-- The exact native cyclotomic profile uses w^8=1 and phases modulo 8.
abbrev Phase8 := BitVec 3
def bit (b : Bool) : Phase8 := if b then 1 else 0

theorem twoControlPhasePolynomial (s : Phase8) (a b : Bool) :
    s * (bit a + bit b - bit (a ^^ b)) = 2 * s * bit (a && b) := by
  cases a <;> cases b <;> simp [bit] <;> bv_decide

theorem threeControlPhasePolynomial (a b c : Bool) :
    bit a + bit b + bit c - bit (a ^^ b) - bit (a ^^ c) - bit (b ^^ c)
      + bit (a ^^ b ^^ c) = 4 * bit (a && b && c) := by
  cases a <;> cases b <;> cases c <;> decide

def flipFlag (flag a b : Bool) : Bool := flag ^^ (a && b)

theorem bothWorkBitsClean (a b c : Bool) :
    let t := flipFlag false a b
    let f := flipFlag false t c
    (f, flipFlag f t c, flipFlag t a b) = (a && b && c, false, false) := by
  cases a <;> cases b <;> cases c <;> decide

def chainClauseBits (x y : Bool) : Bool × Bool := (!x, x && !y)
def chainSAT (x y : Bool) : Bool := x && (!x || y)

theorem chainUnique (x y : Bool) : chainSAT x y = (x && y) := by
  cases x <;> cases y <;> decide

theorem inactiveAntecedentPhaseBlind :
    chainClauseBits false false = chainClauseBits false true := by decide

theorem chainSATIffNoViolation (x y : Bool) :
    chainSAT x y = true ↔ chainClauseBits x y = (false, false) := by
  cases x <;> cases y <;> decide

-- Exact Gaussian-integer numerator calculation of the forced-bit construction.
abbrev GInt := Int × Int
def gAdd (a b : GInt) : GInt := (a.1 + b.1, a.2 + b.2)
def gSub (a b : GInt) : GInt := (a.1 - b.1, a.2 - b.2)
def mulI (a : GInt) : GInt := (-a.2, a.1)
def mixI (a b : GInt) : GInt × GInt :=
  (gAdd (gAdd a b) (mulI (gSub a b)),
   gSub (gAdd a b) (mulI (gSub a b)))

theorem forcedTrueNumerators :
    mixI (0,1) (1,0) = ((0,0),(2,2)) := by decide

theorem forcedFalseNumerators :
    mixI (1,0) (0,1) = ((2,2),(0,0)) := by decide

theorem forcedNumeratorNorm :
    (2 : Int) * 2 + 2 * 2 = 8 := by decide

-- Integer sum-of-squares version of the scalar Cauchy inequality.
theorem cauchyThreeIdentity (a b c : Int) :
    3 * (a*a + b*b + c*c) - (a+b+c)*(a+b+c) =
      (a-b)*(a-b) + (a-c)*(a-c) + (b-c)*(b-c) := by
  simp only [Int.mul_add, Int.add_mul, Int.mul_sub, Int.sub_mul]
  rw [Int.mul_comm b a, Int.mul_comm c a, Int.mul_comm c b]
  omega

theorem squareNonnegative (a : Int) : 0 ≤ a*a := by
  rcases Int.le_total 0 a with h | h
  · exact Int.mul_nonneg h h
  · exact Int.mul_nonneg_of_nonpos_of_nonpos h h

theorem cauchyThree (a b c : Int) :
    (a+b+c)*(a+b+c) ≤ 3 * (a*a + b*b + c*c) := by
  have h1 : 0 ≤ (a-b)*(a-b) := squareNonnegative _
  have h2 : 0 ≤ (a-c)*(a-c) := squareNonnegative _
  have h3 : 0 ≤ (b-c)*(b-c) := squareNonnegative _
  have h := cauchyThreeIdentity a b c
  omega

end AXIOM.LocalSchedules
