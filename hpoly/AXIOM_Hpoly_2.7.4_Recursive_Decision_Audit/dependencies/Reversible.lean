import HornCNF
namespace AXIOM.Hpoly.Reversible
open AXIOM.Hpoly
/-- Controlled X, including X, CNOT, Toffoli. Distinct target/control
    is enforced in the type. -/
structure Flip (n : Nat) where
  controls : List (Fin n)
  target : Fin n
  target_fresh : target ∉ controls
def enabled {n : Nat} (g : Flip n) (s : Assignment n) : Bool :=
  g.controls.all s
def act {n : Nat} (g : Flip n) (s : Assignment n) : Assignment n :=
  fun i => if i=g.target then xor (s i) (enabled g s) else s i
theorem other_wire_unchanged {n : Nat} (g : Flip n) (s : Assignment n)
    (i : Fin n) (h : i≠g.target) : act g s i = s i := by
  simp [act,h]
theorem enabled_invariant {n : Nat} (g : Flip n) (s : Assignment n) :
    enabled g (act g s) = enabled g s := by
  unfold enabled
  apply Bool.eq_iff_iff.mpr
  simp only [List.all_eq_true]
  constructor <;> intro h i hi
  · have hne : i≠g.target := by intro he;subst i;exact g.target_fresh hi
    simpa [act,hne] using h i hi
  · have hne : i≠g.target := by intro he;subst i;exact g.target_fresh hi
    simpa [act,hne] using h i hi
theorem act_involutive {n : Nat} (g : Flip n) (s : Assignment n) :
    act g (act g s) = s := by
  funext i
  by_cases hi : i=g.target
  · simp only [act,hi,if_true]
    have hh := enabled_invariant g s
    rw [hh]
    cases s g.target <;> cases enabled g s <;> rfl
  · simp [act,hi]
def exec {n : Nat} : List (Flip n) → Assignment n → Assignment n
  | [],s => s
  | g::gs,s => exec gs (act g s)
theorem exec_append {n : Nat} (gs hs : List (Flip n)) (s : Assignment n) :
    exec (gs++hs) s = exec hs (exec gs s) := by
  induction gs generalizing s with
  | nil => rfl
  | cons g gs ih => simp [exec,ih]
theorem exact_inverse {n : Nat} (gs : List (Flip n)) (s : Assignment n) :
    exec gs.reverse (exec gs s) = s := by
  induction gs generalizing s with
  | nil => rfl
  | cons g gs ih =>
    simp only [List.reverse_cons,exec_append,exec]
    rw [ih,act_involutive]
/-- Clean XOR oracle contract for the actual formula predicate. -/
def mark (f : Formula) (s : BitString × Bool) : BitString × Bool :=
  (s.1,xor s.2 (verifyBits f s.1))
theorem mark_involutive (f : Formula) (s : BitString × Bool) : mark f (mark f s)=s := by
  obtain ⟨bs,b⟩ := s
  cases b <;> cases h : verifyBits f bs <;> simp [mark,h]
theorem mark_sound (f : Formula) (bs : BitString)
    (h : (mark f (bs,false)).2 = true) : Satisfiable f := by
  apply verifyBits_sound f bs
  simpa [mark] using h
theorem mark_unsat (f : Formula) (bs : BitString) (b : Bool)
    (h : ¬ Satisfiable f) : mark f (bs,b)=(bs,b) := by
  simp [mark,reject_unsat f h]
#print axioms act_involutive
#print axioms exact_inverse
#print axioms mark_involutive
#print axioms mark_sound
end AXIOM.Hpoly.Reversible
