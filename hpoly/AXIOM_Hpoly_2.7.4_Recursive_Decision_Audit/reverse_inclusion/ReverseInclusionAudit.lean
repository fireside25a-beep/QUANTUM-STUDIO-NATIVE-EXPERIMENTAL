import ClassInclusion

namespace AXIOM.Hpoly.ReverseInclusionAudit
set_option maxRecDepth 4000
set_option maxHeartbeats 1000000

/-- Evaluate one integer amplitude by following the original gates
    backwards. Every Hadamard branches into two recursive calls. -/
def evalBack : List Gate → Nat → Int
  | [], z => initialAmplitude z
  | .x t :: gs, z => evalBack gs (toggle z t)
  | .cx i t :: gs, z =>
      evalBack gs (if z.testBit i then toggle z t else z)
  | .ccx i j t :: gs, z =>
      evalBack gs (if z.testBit i && z.testBit j then toggle z t else z)
  | .h t :: gs, z =>
      if z.testBit t then evalBack gs (toggle z t) - evalBack gs z
      else evalBack gs z + evalBack gs (toggle z t)

/-- The recursively evaluated amplitude is exactly the inherited
    quantum semantics, including signs and interference. -/
theorem evalBack_correct (gs : List Gate) (z : Nat) :
    evalBack gs z =
      (gs.reverse.foldl (fun a g => g.apply a) initialAmplitude) z := by
  induction gs generalizing z with
  | nil => rfl
  | cons g gs ih =>
    rw [List.reverse_cons, List.foldl_append]
    cases g <;> simp [evalBack, Gate.apply, ih] <;> split <;> rfl

/-- Count leaves of this literal recursion, without memoization,
    a symbolic shortcut, or data-dependent pruning. -/
def leaves : List Gate → Nat
  | [] => 1
  | .h _ :: gs => 2 * leaves gs
  | _ :: gs => leaves gs

theorem leaves_exact (gs : List Gate) :
    leaves gs = 2 ^ count (fun g => match g with | .h _ => true | _ => false) gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih =>
    cases g <;> simp [leaves, count, ih, Nat.pow_succ, Nat.mul_comm, Nat.add_comm 1]

theorem count_reverse_local {α : Type} (p : α → Bool) (xs : List α) :
    count p xs.reverse = count p xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.reverse_cons, count_append, ih]
    simp [count, Nat.add_comm]

theorem eval_circuit_correct (c : Circuit) (z : Nat) :
    evalBack c.gates.reverse z = c.amplitude z := by
  rw [evalBack_correct, List.reverse_reverse]
  rfl

theorem circuit_leaves (c : Circuit) :
    leaves c.gates.reverse = 2 ^ c.hCount := by
  rw [leaves_exact, count_reverse_local]
  rfl

def recursiveWeight (c : Circuit) (z : Nat) : Nat :=
  (evalBack c.gates.reverse z).natAbs ^ 2

def sumAccepted (c : Circuit) (b : Bool) : List Nat → Nat
  | [] => 0
  | z :: zs =>
    (if acceptBit b (c.outcome z) then recursiveWeight c z else 0) +
      sumAccepted c b zs

/-- Sum weights, rather than allocating the list of Born tickets. -/
def acceptedMass (c : Circuit) (b : Bool) : Nat :=
  sumAccepted c b (List.range (2^c.width))

theorem count_replicate_local {α : Type} (p : α → Bool) (x : α) (n : Nat) :
    count p (List.replicate n x) = if p x then n else 0 := by
  induction n with
  | zero => simp [count]
  | succ n ih =>
    rw [List.replicate_succ]
    simp [count, ih]
    split <;> omega

theorem sumAccepted_correct (c : Circuit) (b : Bool) (zs : List Nat) :
    sumAccepted c b zs =
      count (acceptBit b) (zs.flatMap (fun z => List.replicate (c.weight z) (c.outcome z))) := by
  induction zs with
  | nil => rfl
  | cons z zs ih =>
    simp only [sumAccepted, List.flatMap_cons, count_append, count_replicate_local, ih]
    rw [show recursiveWeight c z = c.weight z by simp [recursiveWeight, Circuit.weight, eval_circuit_correct]]

theorem acceptedMass_correct (c : Circuit) (b : Bool) :
    acceptedMass c b = count (acceptBit b) c.tickets := by
  exact sumAccepted_correct c b _

/-- Exact classical decision from an existing circuit with a promised
    BQP gap. This is a total recursion, NOT a polynomial-time claim. -/
def recursiveDecision (c : Circuit) (b : Bool) : Bool :=
  decide (2 * acceptedMass c b > 2^c.hCount)

theorem recursiveDecision_correct (L : Language) (g : UniformGenerator) (b : Bool)
    (h : ∀ x, let xs := (g.generate x).tickets
      (L x → 2*xs.length ≤ 3*count (acceptBit b) xs) ∧
      (¬L x → 3*count (acceptBit b) xs ≤ xs.length)) (x : BitString) :
    recursiveDecision (g.generate x) b = true ↔ L x := by
  have hg := h x
  dsimp at hg
  have hn := g.normalized x
  have hp := normalized_nonempty _ hn
  rw [Circuit.normalized] at hn
  unfold recursiveDecision
  rw [acceptedMass_correct, ← hn, decide_eq_true_eq]
  constructor
  · intro hd
    apply Classical.byContradiction
    intro hnot
    have hbad := hg.2 hnot
    omega
  · intro hyes
    have hgood := hg.1 hyes
    omega

/-- Connect the evaluator directly to every language in the inherited
    BQP model. This establishes exact decision, not PolyComputed. -/
theorem BQP_has_exact_recursive_decision (L : Language) (h : BQP L) :
    ∃ (g : UniformGenerator) (b : Bool),
      ∀ x, recursiveDecision (g.generate x) b = true ↔ L x := by
  obtain ⟨g,b,_,hg⟩ := h
  exact ⟨g,b,fun x => recursiveDecision_correct L g b hg x⟩

/-- The exact original marked-circuit family has a single readout and
    polynomial encoding, but the literal recursive evaluation of even
    one amplitude has exponentially many leaves. -/
theorem marked_recursion_cost (f : Formula) :
    (NativeOracle.markedCircuit f).valid = true ∧
    (NativeOracle.markedCircuit f).normalized ∧
    (NativeOracle.markedCircuit f).readout.length = 1 ∧
    (NativeOracle.markedCircuit f).encode.length ≤
      74529 * ((encodeFormula f).length+1)^2 ∧
    leaves (NativeOracle.markedCircuit f).gates.reverse = 2^f.width := by
  refine ⟨NativeOracle.markedCircuit_valid f, NativeOracle.marked_normalized f, ?_,
    NativeOracle.marked_encoding_polynomial f, ?_⟩
  · rfl
  · rw [circuit_leaves, NativeOracle.marked_hcount]

/-- For every proposed polynomial in the original formula encoding
    length, a valid single-readout marked circuit exceeds that budget
    under the literal recursive evaluator. This is NOT a lower bound
    on alternative compressed evaluators or on the class BQP. -/
theorem no_polynomial_for_literal_recursion (q : Polynomial) :
    ∃ f : Formula, Satisfiable f ∧
      q.at (encodeFormula f).length < leaves (NativeOracle.markedCircuit f).gates.reverse := by
  let d := q.exponent+q.coefficient
  let n := 2^(4*d+10)
  let f := zeroFormula n
  let L := (encodeFormula f).length
  have hk : (L+1)^d<2^n := zero_formula_power_gap d
  have hL : 1≤L := by
    have h := encoding_width_bound f
    change n≤L at h
    have hn : 0<n := Nat.pow_pos (by decide)
    omega
  have hc : q.coefficient≤(L+1)^q.coefficient := by
    have ht : ∀ a : Nat, a≤2^a := by
      intro a
      induction a with
      | zero => decide
      | succ a ih =>
        rw [Nat.pow_succ]
        have hp : 0<2^a := Nat.pow_pos (by decide)
        omega
    exact Nat.le_trans (ht _) (Nat.pow_le_pow_left (by omega : 2≤L+1) _)
  have hm := Nat.mul_le_mul_right ((L+1)^q.exponent) hc
  rw [←Nat.pow_add,Nat.add_comm q.coefficient q.exponent] at hm
  refine ⟨f,zero_formula_sat n,?_⟩
  rw [(marked_recursion_cost f).2.2.2.2]
  change q.at L < 2^n
  exact Nat.lt_of_le_of_lt hm hk

/-- The obstruction persists even when the polynomial budget is measured
    directly in the encoded quantum circuit (rather than the formula). -/
theorem no_polynomial_in_circuit_encoding (q : Polynomial) :
    ∃ c : Circuit, c.valid = true ∧ c.normalized ∧ c.readout.length = 1 ∧
      q.at c.encode.length < leaves c.gates.reverse := by
  let p : Polynomial := ⟨74529,2,by decide⟩
  obtain ⟨f,_,hf⟩ := no_polynomial_for_literal_recursion (q.compose p)
  have hc := marked_recursion_cost f
  have he : (NativeOracle.markedCircuit f).encode.length ≤ p.at (encodeFormula f).length := by
    exact hc.2.2.2.1
  have hq := polynomial_compose_bound q p _ _ he
  exact ⟨NativeOracle.markedCircuit f,hc.1,hc.2.1,hc.2.2.1,Nat.lt_of_le_of_lt hq hf⟩

#print axioms evalBack_correct
#print axioms leaves_exact
#print axioms acceptedMass_correct
#print axioms recursiveDecision_correct
#print axioms BQP_has_exact_recursive_decision
#print axioms marked_recursion_cost
#print axioms no_polynomial_for_literal_recursion
#print axioms no_polynomial_in_circuit_encoding
end AXIOM.Hpoly.ReverseInclusionAudit
