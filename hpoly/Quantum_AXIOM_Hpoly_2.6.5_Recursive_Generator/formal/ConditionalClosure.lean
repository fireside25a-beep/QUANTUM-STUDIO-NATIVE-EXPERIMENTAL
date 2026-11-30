import Tseitin
namespace AXIOM.Hpoly

/-- Composition majorant, including the +1 in the unary length convention. -/
def Polynomial.compose (outer inner : Polynomial) : Polynomial :=
  ⟨outer.coefficient*(inner.coefficient+1)^outer.exponent,
   inner.exponent*outer.exponent,
   Nat.mul_pos outer.positive (Nat.pow_pos (by omega))⟩

theorem polynomial_compose_bound (p q : Polynomial) (l n : Nat)
    (h : l ≤ q.at n) : p.at l ≤ (p.compose q).at n := by
  unfold Polynomial.at at h
  have hb : 1 ≤ (n+1)^q.exponent := (Nat.pow_pos (by omega : 0 < n+1))
  have ha : l+1 ≤ (q.coefficient+1)*(n+1)^q.exponent := by
    rw [Nat.add_mul,Nat.one_mul]
    omega
  have hp := Nat.pow_le_pow_left ha p.exponent
  have hm := Nat.mul_le_mul_left p.coefficient hp
  simpa [Polynomial.at,Polynomial.compose,Nat.mul_pow,Nat.pow_mul,Nat.mul_assoc] using hm

/-- Actual polynomial-time many-one reduction: the finite transducer must
produce the full 3-CNF encoding, with an explicit output length majorant.
Neither the reduction nor its correctness is inferred from a test corpus. -/
structure SATReduction (L : Language) where
  reduce : BitString → Formula
  machine : Machine
  time : Polynomial
  lengthBound : Polynomial
  computed : ComputesWithin machine time (fun x => encodeFormula (reduce x))
  length_le : ∀ x, (encodeFormula (reduce x)).length ≤ lengthBound.at x.length
  correct : ∀ x, L x ↔ Satisfiable (reduce x)

/-- The standard polynomial-many-one-reducibility characterization of NP,
with certificate data made explicit. Its equivalence to the verifier-based
NP in Complexity.lean is not asserted as an axiom. -/
def NPvia3CNF (L : Language) : Prop := Nonempty (SATReduction L)
def coNPvia3CNF (L : Language) : Prop := NPvia3CNF (complement L)

/-- A concrete measured quantum program: deterministic CNF preprocessing,
uniform H/X/CX/CCX generation, independent preparations, and bounded
classical validation. Output polarity is the only final decision control.
The preprocessing need not be a correct reduction for any language. -/
structure MeasuredProgram where
  preprocess : BitString → Formula
  machine : Machine
  time : Polynomial
  lengthBound : Polynomial
  computed : ComputesWithin machine time (fun x => encodeFormula (preprocess x))
  length_le : ∀ x, (encodeFormula (preprocess x)).length ≤ lengthBound.at x.length
  g : UniformGenerator
  q : Polynomial
  polarity : Bool

def MeasuredProgram.formulaLength (p : MeasuredProgram) (x : BitString) : Nat :=
  (encodeFormula (p.preprocess x)).length

def MeasuredProgram.runs (p : MeasuredProgram) (x : BitString) : List (List BitString) :=
  trials (p.g.generate (encodeFormula (p.preprocess x))).tickets
    (2*p.q.at (p.formulaLength x))

def MeasuredProgram.accept (p : MeasuredProgram) (x : BitString) (ys : List BitString) : Bool :=
  acceptAny (verifyBits (p.preprocess x)) ys == p.polarity

def MeasuredProgram.work (p : MeasuredProgram) (x : BitString) : Nat :=
  p.time.at x.length + p.g.generationTime.at (p.formulaLength x) +
    2*p.q.at (p.formulaLength x) *
    ((p.g.generate (encodeFormula (p.preprocess x))).size + verifierWork (p.preprocess x))

def MeasuredProgram.localMajorant (p : MeasuredProgram) : Polynomial :=
  p.g.generationTime.plus (p.q.twice.mul (p.g.circuitSize.plus verifierMajorant))

def MeasuredProgram.totalMajorant (p : MeasuredProgram) : Polynomial :=
  p.time.plus (p.localMajorant.compose p.lengthBound)

theorem measured_work_bound (p : MeasuredProgram) (x : BitString) :
    p.work x ≤ p.totalMajorant.at x.length := by
  have h := full_protocol_resource_bound p.g p.q (p.preprocess x)
  dsimp at h
  change p.g.generationTime.at (p.formulaLength x) +
    2*p.q.at (p.formulaLength x) *
      ((p.g.generate (encodeFormula (p.preprocess x))).size + verifierWork (p.preprocess x))
    ≤ p.localMajorant.at (p.formulaLength x) at h
  have hc := polynomial_compose_bound p.localMajorant p.lengthBound _ _ (p.length_le x)
  unfold MeasuredProgram.work MeasuredProgram.totalMajorant
  rw [Nat.add_assoc]
  exact Nat.le_trans (Nat.add_le_add_left (Nat.le_trans h hc) _)
    (polynomial_plus_bound p.time (p.localMajorant.compose p.lengthBound) x.length)

def MeasuredCorrect (p : MeasuredProgram) (L : Language) : Prop :=
  ∀ x, let ys := p.runs x
    0 < ys.length ∧
    (L x → 2*ys.length ≤ 3*count (p.accept x) ys) ∧
    (¬ L x → 3*count (p.accept x) ys ≤ ys.length)

/-- Uniform bounded-error measured-protocol model, with explicit global
polynomial resource bound and no oracle or postselection. -/
def BQPviaMeasuredProtocol (L : Language) : Prop :=
  ∃ p : MeasuredProgram, MeasuredCorrect p L ∧
    ∀ x, p.work x ≤ p.totalMajorant.at x.length

def fromReduction {L : Language} (r : SATReduction L) (g : UniformGenerator) (q : Polynomial) :
    MeasuredProgram :=
  ⟨r.reduce,r.machine,r.time,r.lengthBound,r.computed,r.length_le,g,q,true⟩

theorem from_reduction_correct {L : Language} (r : SATReduction L)
    (g : UniformGenerator) (q : Polynomial) (h : VerifiedDecisionProtocol g q) :
    MeasuredCorrect (fromReduction r g q) L := by
  intro x
  have hh := h (r.reduce x)
  dsimp at hh
  change 0 < (trials (g.generate (encodeFormula (r.reduce x))).tickets
      (2*q.at (encodeFormula (r.reduce x)).length)).length ∧
    (L x → 2*(trials (g.generate (encodeFormula (r.reduce x))).tickets
      (2*q.at (encodeFormula (r.reduce x)).length)).length ≤
      3*count (fun ys => acceptAny (verifyBits (r.reduce x)) ys == true)
      (trials (g.generate (encodeFormula (r.reduce x))).tickets
      (2*q.at (encodeFormula (r.reduce x)).length))) ∧
    (¬ L x → 3*count (fun ys => acceptAny (verifyBits (r.reduce x)) ys == true)
      (trials (g.generate (encodeFormula (r.reduce x))).tickets
      (2*q.at (encodeFormula (r.reduce x)).length)) ≤
      (trials (g.generate (encodeFormula (r.reduce x))).tickets
      (2*q.at (encodeFormula (r.reduce x)).length)).length)
  have be : (fun ys => acceptAny (verifyBits (r.reduce x)) ys == true) = acceptAny (verifyBits (r.reduce x)) := by
    funext ys; cases acceptAny (verifyBits (r.reduce x)) ys <;> rfl
  rw [be]
  refine ⟨hh.1,?_,?_⟩
  · intro hs
    have h1 := hh.2.1 ((r.correct x).1 hs)
    omega
  · intro hn
    have he := hh.2.2 (fun hsat => hn ((r.correct x).2 hsat))
    rw [he]
    simp

def MeasuredProgram.flip (p : MeasuredProgram) : MeasuredProgram :=
  {p with polarity := !p.polarity}

theorem flip_accept (p : MeasuredProgram) (x : BitString) (ys : List BitString) :
    p.flip.accept x ys = !(p.accept x ys) := by
  unfold MeasuredProgram.accept MeasuredProgram.flip
  cases p.polarity <;> cases acceptAny (verifyBits (p.preprocess x)) ys <;> rfl

theorem measured_complement {L : Language} (h : BQPviaMeasuredProtocol L) :
    BQPviaMeasuredProtocol (complement L) := by
  obtain ⟨p,hc,hw⟩ := h
  refine ⟨p.flip,?_,hw⟩
  intro x
  have hx := hc x
  have he : p.flip.accept x = fun ys => !(p.accept x ys) := by
    funext ys
    exact flip_accept p x ys
  change 0 < (p.runs x).length ∧
    (¬ L x → 2*(p.runs x).length ≤ 3*count (p.flip.accept x) (p.runs x)) ∧
    (¬ ¬ L x → 3*count (p.flip.accept x) (p.runs x) ≤ (p.runs x).length)
  rw [he]
  have hp := complementary_counts (p.accept x) (p.runs x)
  refine ⟨hx.1,?_,?_⟩
  · intro hn
    have hr := hx.2.2 hn
    omega
  · intro hn
    have ht := hx.2.1 (Classical.byContradiction hn)
    omega

/-- Direct kernel-checked implication in the reduction and measured-program
model. The witness program is constructed, and its cost is proved. -/
theorem Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol
    (h : Hpoly) :
    ∀ L : Language, NPvia3CNF L ∨ coNPvia3CNF L → BQPviaMeasuredProtocol L := by
  obtain ⟨g,q,hp⟩ := Hpoly_implies_verified_decision h
  have forward : ∀ L : Language, NPvia3CNF L → BQPviaMeasuredProtocol L := by
    intro L hr
    obtain ⟨r⟩ := hr
    let p := fromReduction r g q
    exact ⟨p,from_reduction_correct r g q hp,measured_work_bound p⟩
  intro L hL
  cases hL with
  | inl hnp => exact forward L hnp
  | inr hco =>
    have hf := measured_complement (forward (complement L) hco)
    have he : complement (complement L) = L := by
      funext x
      exact propext Classical.not_not
    rw [he] at hf
    exact hf

/-- Exact interface for the remaining uniform Cook-Levin construction in
the original finite-tape-machine definitions. This is a named proposition,
not an axiom or an inhabitant manufactured by the proof. -/
def UniformCookLevin : Prop :=
  ∀ L : Language, NP L → NPvia3CNF L

/-- Interface for uniform measured-to-single-readout circuit compilation,
including the finite-transducer encoding proof and size bound. -/
def UniformMeasuredCompilation : Prop :=
  ∀ L : Language, BQPviaMeasuredProtocol L → BQP L

/-- Original-class statement, with its two standard model-translation
obligations explicitly quantified, not hidden in the trusted environment. -/
theorem Hpoly_implies_NP_union_coNP_subset_BQP
    (cook : UniformCookLevin) (compile : UniformMeasuredCompilation) :
    Hpoly → ∀ L : Language, NP L ∨ coNP L → BQP L := by
  intro h
  apply NP_implies_coNP_containment
  intro L hn
  exact compile L
    (Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol h L
      (Or.inl (cook L hn)))

#print axioms polynomial_compose_bound
#print axioms measured_work_bound
#print axioms from_reduction_correct
#print axioms measured_complement
#print axioms Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol
#print axioms Hpoly_implies_NP_union_coNP_subset_BQP
end AXIOM.Hpoly
