import NativeOracle
namespace AXIOM.Hpoly.NativeOracle
open Tseitin Reversible

inductive Expr (n : Nat) where
  | var (i : Fin n)
  | inv (x : Expr n)
  | conj (x y : Expr n)

def Expr.eval {n : Nat} (a : Assignment n) : Expr n → Bool
  | .var i => a i
  | .inv x => !(x.eval a)
  | .conj x y => x.eval a && y.eval a

def Expr.cost {n : Nat} : Expr n → Nat
  | .var _ => 0
  | .inv x => x.cost+1
  | .conj x y => x.cost+y.cost+1

/-- An actual persistent network extension, preserving every old wire. -/
structure Build {n w : Nat} (c : Network n w) (e : Expr n) (indices : Fin n → Fin w) where
  width : Nat
  net : Network n width
  old : Fin w → Fin width
  out : Fin width
  preserve : ∀ a i, trace net a (old i) = trace c a i
  correct : ∀ a, trace net a out = e.eval (fun i => trace c a (indices i))
  budget : gateCount net ≤ gateCount c + e.cost

def compileExpr {n : Nat} (e : Expr n) {w : Nat} (c : Network n w)
    (indices : Fin n → Fin w) : Build c e indices :=
  match e with
  | .var i => ⟨w,c,id,indices i,fun _ _ => rfl,fun _ => rfl,by simp [Expr.cost]⟩
  | .inv e => by
    let b := compileExpr e c indices
    refine ⟨b.width+1,.inv b.net b.out,fun i => (b.old i).castSucc,
      Fin.last b.width,?_,?_,?_⟩
    · intro a i
      simp [trace,b.preserve]
    · intro a
      simp [trace,Expr.eval,b.correct]
    · have h := b.budget
      simp [gateCount,Expr.cost]
      omega
  | .conj e f => by
    let b := compileExpr e c indices
    let d := compileExpr f b.net (b.old ∘ indices)
    refine ⟨d.width+1,.conj d.net (d.old b.out) d.out,
      fun i => (d.old (b.old i)).castSucc,Fin.last d.width,?_,?_,?_⟩
    · intro a i
      simp [trace,d.preserve,b.preserve]
    · intro a
      simp only [trace,extend_new,extend_old,d.preserve,b.correct,d.correct,Expr.eval,Function.comp_def]
      congr 1
      congr 1
      funext i
      exact b.preserve a (indices i)
    · have hb := b.budget
      have hd := d.budget
      simp [gateCount,Expr.cost]
      omega

def Expr.or {n : Nat} (x y : Expr n) : Expr n := .inv (.conj (.inv x) (.inv y))

theorem Expr.or_eval {n : Nat} (x y : Expr n) (a : Assignment n) :
    (x.or y).eval a = (x.eval a || y.eval a) := by
  simp [Expr.or,Expr.eval]

def falseExpr (n : Nat) : Expr (n+1) := .var (Fin.last n)
def trueExpr (n : Nat) : Expr (n+1) := .inv (falseExpr n)
def literalExpr {n : Nat} (l : Literal n) : Expr (n+1) :=
  if l.positive then .var l.idx.castSucc else .inv (.var l.idx.castSucc)

def clauseExpr {n : Nat} (ls : List (Literal n)) : Expr (n+1) :=
  ls.foldr (fun l r => (literalExpr l).or r) (falseExpr n)

def formulaExpr (f : Formula) : Expr (f.width+1) :=
  f.clauses.foldr (fun c r => .conj (clauseExpr c.val) r) (trueExpr f.width)

theorem literalExpr_correct {n : Nat} (l : Literal n) (a : Assignment n) :
    (literalExpr l).eval (extend a false) = evalLiteral a l := by
  cases l with
  | mk i p => cases p <;> simp [literalExpr,Expr.eval,evalLiteral]

theorem clauseExpr_correct {n : Nat} (ls : List (Literal n)) (a : Assignment n) :
    (clauseExpr ls).eval (extend a false) = ls.any (evalLiteral a) := by
  induction ls with
  | nil => simp [clauseExpr,falseExpr,Expr.eval]
  | cons l ls ih =>
    simp only [clauseExpr,List.foldr_cons,Expr.or_eval,List.any_cons]
    rw [literalExpr_correct]
    exact congrArg (fun b => evalLiteral a l || b) ih

theorem formulaExpr_correct (f : Formula) (a : Assignment f.width) :
    (formulaExpr f).eval (extend a false) = evalFormula f a := by
  unfold formulaExpr evalFormula
  induction f.clauses with
  | nil => simp [trueExpr,falseExpr,Expr.eval]
  | cons c cs ih =>
    simp only [List.foldr_cons,Expr.eval,List.all_cons,clauseExpr_correct,evalClause]
    rw [ih]

theorem literalExpr_cost {n : Nat} (l : Literal n) : (literalExpr l).cost ≤ 1 := by
  cases l with
  | mk i p => cases p <;> simp [literalExpr,Expr.cost]

theorem clauseExpr_cost {n : Nat} (ls : List (Literal n)) : (clauseExpr ls).cost ≤ 5*ls.length := by
  induction ls with
  | nil => simp [clauseExpr,falseExpr,Expr.cost]
  | cons l ls ih =>
    have h := literalExpr_cost l
    simp [clauseExpr,Expr.or,Expr.cost] at *
    omega

theorem formulaExpr_cost (f : Formula) : (formulaExpr f).cost ≤ 16*f.clauses.length+1 := by
  unfold formulaExpr
  induction f.clauses with
  | nil => simp [trueExpr,falseExpr,Expr.cost]
  | cons c cs ih =>
    have h := clauseExpr_cost c.val
    have hlen := c.property
    simp only [List.foldr_cons,Expr.cost,List.length_cons]
    omega

def compiledFormula (f : Formula) :=
  compileExpr (formulaExpr f) (Network.inputs : Network (f.width+1) (f.width+1)) id

def formulaGates (f : Formula) : List Gate :=
  nativeGates (compiledFormula f).net (compiledFormula f).out

theorem compiledFormula_correct (f : Formula) (a : Assignment f.width) :
    trace (compiledFormula f).net (extend a false) (compiledFormula f).out =
      evalFormula f a := by
  have h := (compiledFormula f).correct (extend a false)
  simpa [compiledFormula,trace,formulaExpr_correct] using h

theorem formulaOracle_correct (f : Formula) (a : Assignment f.width) (b : Bool) :
    let c := compiledFormula f
    run (cleanOracle c.net c.out) (extend (blank c.net (extend a false)) b) =
      extend (blank c.net (extend a false)) (xor b (evalFormula f a)) := by
  dsimp
  rw [cleanOracle_correct,compiledFormula_correct]

theorem formulaGates_valid (f : Formula) :
    (formulaGates f).all (Gate.valid ((compiledFormula f).width+1)) = true :=
  nativeGates_valid _ _

theorem formulaGates_bound (f : Formula) :
    (formulaGates f).length ≤ 64*f.clauses.length+5 := by
  have h := nativeGates_bound (compiledFormula f).net (compiledFormula f).out
  have b := (compiledFormula f).budget
  have he := formulaExpr_cost f
  change gateCount (compiledFormula f).net ≤ 0 + (formulaExpr f).cost at b
  exact Nat.le_trans h (by omega)

theorem formulaWidth_bound (f : Formula) :
    (compiledFormula f).width+1 ≤ f.width + 16*f.clauses.length+3 := by
  have h := wire_count (compiledFormula f).net
  have b := (compiledFormula f).budget
  have he := formulaExpr_cost f
  change gateCount (compiledFormula f).net ≤ 0 + (formulaExpr f).cost at b
  omega

#print axioms compileExpr
#print axioms formulaOracle_correct
#print axioms formulaGates_valid
#print axioms formulaGates_bound
#print axioms formulaWidth_bound
end AXIOM.Hpoly.NativeOracle
