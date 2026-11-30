import FormulaNetwork
namespace AXIOM.Hpoly.NativeOracle
open Tseitin Reversible

/-- Exact permutation on computational basis indices, using the same
    bit convention and toggle operation as the original gate semantics. -/
def maskStep {n : Nat} (p : Primitive n) (z : Nat) : Nat :=
  if enabled p.flip (maskAssignment n z) then toggle z p.flip.target.val else z

theorem maskStep_action {n : Nat} (p : Primitive n) (z : Nat) :
    maskAssignment n (maskStep p z) = act p.flip (maskAssignment n z) := by
  funext i
  by_cases hi : i=p.flip.target
  · subst i
    cases h : enabled p.flip (maskAssignment n z) <;>
      simp [maskStep,act,h,maskAssignment,toggle_bit]
  · have hne : p.flip.target.val ≠ i.val := by
      intro hv; exact hi (Fin.ext hv.symm)
    cases h : enabled p.flip (maskAssignment n z) <;>
      simp [maskStep,act,h,hi,maskAssignment,toggle_bit,hne]

theorem maskStep_involution {n : Nat} (p : Primitive n) (z : Nat) :
    maskStep p (maskStep p z)=z := by
  have hb : enabled p.flip (maskAssignment n (maskStep p z)) =
      enabled p.flip (maskAssignment n z) := by
    rw [maskStep_action,enabled_invariant]
  change (if enabled p.flip (maskAssignment n (maskStep p z)) then
    toggle (maskStep p z) p.flip.target.val else maskStep p z) = z
  rw [hb]
  cases h : enabled p.flip (maskAssignment n z) <;>
    simp [maskStep,h,toggle_twice]

theorem maskStep_width {n : Nat} (p : Primitive n) (z : Nat) (hz : z<2^n) :
    maskStep p z<2^n := by
  unfold maskStep
  split
  · unfold toggle
    rw [Nat.shiftLeft_eq,Nat.one_mul]
    exact Nat.xor_lt_two_pow hz (Nat.pow_lt_pow_of_lt (by decide) p.flip.target.isLt)
  · exact hz

/-- Actual amplitude semantics, not only an abstract reversible action. -/
theorem gate_action {n : Nat} (p : Primitive n) (a : Amplitude) (z : Nat) :
    p.gate.apply a z = a (maskStep p z) := by
  cases p <;> simp [Primitive.gate,Gate.apply,maskStep,Primitive.flip,enabled,maskAssignment] <;> split <;> rfl

theorem gate_delta {n : Nat} (p : Primitive n) (z : Nat) :
    p.gate.apply (delta z) = delta (maskStep p z) := by
  funext x
  rw [gate_action]
  have he : maskStep p x=z ↔ x=maskStep p z := by
    constructor
    · intro h; rw [← h,maskStep_involution]
    · intro h; rw [h,maskStep_involution]
  simp [delta,he]

def runMask {n : Nat} : List (Primitive n) → Nat → Nat
  | [], z => z
  | p::ps,z => runMask ps (maskStep p z)

theorem runMask_action {n : Nat} (ps : List (Primitive n)) (z : Nat) :
    maskAssignment n (runMask ps z) = run ps (maskAssignment n z) := by
  induction ps generalizing z with
  | nil => rfl
  | cons p ps ih =>
    change maskAssignment n (runMask ps (maskStep p z)) =
      run ps (act p.flip (maskAssignment n z))
    rw [ih,maskStep_action]

theorem runMask_width {n : Nat} (ps : List (Primitive n)) (z : Nat) (hz : z<2^n) :
    runMask ps z<2^n := by
  induction ps generalizing z with
  | nil => exact hz
  | cons p ps ih => exact ih _ (maskStep_width p z hz)

theorem gate_sequence_delta {n : Nat} (ps : List (Primitive n)) (z : Nat) :
    (ps.map Primitive.gate).foldl (fun a g => g.apply a) (delta z) =
      delta (runMask ps z) := by
  induction ps generalizing z with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.map_cons,List.foldl_cons,gate_delta,runMask]
    exact ih _

theorem runMask_append {n : Nat} (ps qs : List (Primitive n)) (z : Nat) :
    runMask (ps++qs) z = runMask qs (runMask ps z) := by
  induction ps generalizing z with
  | nil => rfl
  | cons p ps ih => simp [runMask,ih]

theorem runMask_inverse {n : Nat} (ps : List (Primitive n)) (z : Nat) :
    runMask ps.reverse (runMask ps z)=z := by
  induction ps generalizing z with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.reverse_cons,runMask_append,runMask]
    rw [ih,maskStep_involution]

/-- The whole gate list acts by an exact reversible permutation on an
    arbitrary amplitude function, hence also on coherent superpositions. -/
theorem gate_sequence_amplitude {n : Nat} (ps : List (Primitive n)) (a : Amplitude) (z : Nat) :
    (ps.map Primitive.gate).foldl (fun a g => g.apply a) a z =
      a (runMask ps.reverse z) := by
  induction ps generalizing a z with
  | nil => rfl
  | cons p ps ih =>
    simp only [List.map_cons,List.foldl_cons,List.reverse_cons]
    rw [ih,gate_action,runMask_append]
    rfl

/-- Formula compiler's basis-state output is the verified XOR marker.
    This theorem covers empty formulas and empty clauses as well. -/
theorem quantum_formula_mark (f : Formula) (a : Assignment f.width) (b : Bool)
    (z : Nat)
    (h : maskAssignment ((compiledFormula f).width+1) z =
      extend (blank (compiledFormula f).net (extend a false)) b) :
    let c := compiledFormula f
    let ps := cleanOracle c.net c.out
    let z' := runMask ps z
    (formulaGates f).foldl (fun a g => g.apply a) (delta z) = delta z' ∧
      maskAssignment (c.width+1) z' =
        extend (blank c.net (extend a false)) (xor b (evalFormula f a)) := by
  dsimp
  constructor
  · exact gate_sequence_delta _ _
  · rw [runMask_action,h]
    exact formulaOracle_correct f a b

theorem quantum_oracle_final (f : Formula) :
    (formulaGates f).all (Gate.valid ((compiledFormula f).width+1)) = true ∧
    (formulaGates f).length ≤ 64*f.clauses.length+5 ∧
    (compiledFormula f).width+1 ≤ f.width+16*f.clauses.length+3 ∧
    (∀ a b z, maskAssignment ((compiledFormula f).width+1) z =
      extend (blank (compiledFormula f).net (extend a false)) b →
      let c := compiledFormula f
      let z' := runMask (cleanOracle c.net c.out) z
      (formulaGates f).foldl (fun a g => g.apply a) (delta z) = delta z' ∧
        maskAssignment (c.width+1) z' =
          extend (blank c.net (extend a false)) (xor b (evalFormula f a))) :=
  ⟨formulaGates_valid f,formulaGates_bound f,formulaWidth_bound f,quantum_formula_mark f⟩

#print axioms gate_action
#print axioms gate_sequence_amplitude
#print axioms quantum_formula_mark
#print axioms quantum_oracle_final
end AXIOM.Hpoly.NativeOracle
