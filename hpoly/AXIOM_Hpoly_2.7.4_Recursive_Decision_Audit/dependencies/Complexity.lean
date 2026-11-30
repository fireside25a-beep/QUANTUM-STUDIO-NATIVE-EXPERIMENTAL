import ThreeCNF
namespace AXIOM.Hpoly
abbrev BitString := List Bool
abbrev Language := BitString → Prop

/-- Explicit polynomial majorant, not merely an unbounded cost annotation. -/
structure Polynomial where
  coefficient : Nat
  exponent : Nat
  positive : 0 < coefficient
def Polynomial.at (p : Polynomial) (l : Nat) : Nat :=
  p.coefficient * (l+1)^p.exponent
theorem polynomial_positive (p : Polynomial) (l : Nat) : 0 < p.at l :=
  Nat.mul_pos p.positive (Nat.pow_pos (by omega))
def Polynomial.mul (p q : Polynomial) : Polynomial :=
  ⟨p.coefficient*q.coefficient,p.exponent+q.exponent,
    Nat.mul_pos p.positive q.positive⟩
theorem polynomial_mul (p q : Polynomial) (l : Nat) :
    (p.mul q).at l = p.at l * q.at l := by
  simp [Polynomial.mul,Polynomial.at,Nat.pow_add,Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
def Polynomial.twice (p : Polynomial) : Polynomial :=
  ⟨2*p.coefficient,p.exponent,by have := p.positive; omega⟩
theorem polynomial_twice (p : Polynomial) (l : Nat) :
    p.twice.at l = 2*p.at l := by simp [Polynomial.twice,Polynomial.at,Nat.mul_assoc]

/-- Finite-table deterministic transducer. One tape, move left/right/stay,
    append-only output, and halt. Cost counts actual transitions. -/
inductive Symbol | blank | zero | one
  deriving DecidableEq, Repr
inductive Direction | left | right | stay
  deriving DecidableEq, Repr
structure Rule where
  sourceState : Nat
  read : Symbol
  write : Symbol
  move : Direction
  next : Option Nat
  emit : Option Bool
structure Machine where
  start : Nat
  rules : List Rule
structure Config where
  state : Option Nat
  left : List Symbol
  current : Symbol
  right : List Symbol
  outputRev : BitString
def inputSymbol (b : Bool) : Symbol := if b then .one else .zero
def initial (m : Machine) (x : BitString) : Config :=
  let tape := x.map inputSymbol
  ⟨some m.start,[],tape.headD .blank,tape.drop 1,[]⟩
def moveTape (c : Config) (w : Symbol) (d : Direction) :
    List Symbol × Symbol × List Symbol :=
  match d with
  | .stay => (c.left,w,c.right)
  | .left => (c.left.drop 1,c.left.headD .blank,w :: c.right)
  | .right => (w :: c.left,c.right.headD .blank,c.right.drop 1)
def step (m : Machine) (c : Config) : Config :=
  match c.state with
  | none => c
  | some s =>
    match m.rules.find? (fun r => r.sourceState == s && r.read == c.current) with
    | none => {c with state := none}
    | some r =>
      let (l,a,t) := moveTape c r.write r.move
      ⟨r.next,l,a,t,match r.emit with | none => c.outputRev | some b => b::c.outputRev⟩
def run (m : Machine) : Nat → Config → Config
  | 0,c => c
  | t+1,c => run m t (step m c)
def ComputesWithin (m : Machine) (b : Polynomial)
    (f : BitString → BitString) : Prop :=
  ∀ x, let c := run m (b.at x.length) (initial m x)
       c.state = none ∧ c.outputRev.reverse = f x
def PolyComputed (f : BitString → BitString) : Prop :=
  ∃ m b, ComputesWithin m b f
def pairInput (x y : BitString) : BitString := unary x.length ++ x ++ y
def NP (L : Language) : Prop :=
  ∃ (v : BitString → BitString) (p : Polynomial),
    PolyComputed v ∧
    ∀ x, L x ↔ ∃ w : BitString, w.length ≤ p.at x.length ∧ v (pairInput x w) = [true]
def complement (L : Language) : Language := fun x => ¬ L x
def coNP (L : Language) : Prop := NP (complement L)

/-- Real quantum gate set H and Toffoli plus reversible X and CNOT.
    All indices are explicit; invalid controls/targets are excluded. -/
inductive Gate
  | x (target : Nat)
  | h (target : Nat)
  | cx (control target : Nat)
  | ccx (a b target : Nat)
  deriving DecidableEq, Repr
def Gate.valid (w : Nat) : Gate → Bool
  | .x t | .h t => t < w
  | .cx a t => a < w && t < w && a != t
  | .ccx a b t => a < w && b < w && t < w && a != b && a != t && b != t
def Gate.encode : Gate → BitString
  | .x t => [false,false] ++ unary t
  | .h t => [false,true] ++ unary t
  | .cx a t => [true,false] ++ unary a ++ unary t
  | .ccx a b t => [true,true] ++ unary a ++ unary b ++ unary t
structure Circuit where
  width : Nat
  gates : List Gate
  readout : List Nat
def Circuit.valid (c : Circuit) : Bool :=
  c.gates.all (Gate.valid c.width) && c.readout.all (· < c.width)
def Circuit.size (c : Circuit) : Nat :=
  c.width+c.gates.length+c.readout.length
def Circuit.encode (c : Circuit) : BitString :=
  unary c.width ++ unary c.gates.length ++ c.gates.flatMap Gate.encode ++
  unary c.readout.length ++ c.readout.flatMap unary

/-- Exact unnormalized signed amplitudes over integers.
    Each H introduces a single common denominator sqrt(2).
    No floating point, oracle, postselection, or arbitrary probability field. -/
abbrev Amplitude := Nat → Int
def toggle (z t : Nat) : Nat := z ^^^ (1 <<< t)
def Gate.apply (g : Gate) (a : Amplitude) : Amplitude :=
  fun z => match g with
  | .x t => a (toggle z t)
  | .h t => if z.testBit t then a (toggle z t) - a z else a z + a (toggle z t)
  | .cx i t => if z.testBit i then a (toggle z t) else a z
  | .ccx i j t => if z.testBit i && z.testBit j then a (toggle z t) else a z
def initialAmplitude : Amplitude := fun z => if z=0 then 1 else 0
def Circuit.amplitude (c : Circuit) : Amplitude :=
  c.gates.foldl (fun a g => g.apply a) initialAmplitude
def Circuit.hCount (c : Circuit) : Nat :=
  count (fun g => match g with | .h _ => true | _ => false) c.gates
def Circuit.weight (c : Circuit) (z : Nat) : Nat :=
  (c.amplitude z).natAbs ^ 2
def Circuit.outcome (c : Circuit) (z : Nat) : BitString :=
  c.readout.map z.testBit
/-- Finite probability-space denotation only: repeated tickets represent
    Born probabilities exactly; never a required implementation strategy. -/
def Circuit.tickets (c : Circuit) : List BitString :=
  (List.range (2^c.width)).flatMap (fun z => List.replicate (c.weight z) (c.outcome z))
def Circuit.normalized (c : Circuit) : Prop :=
  c.tickets.length = 2^c.hCount
theorem normalized_nonempty (c : Circuit) (h : c.normalized) :
    0 < c.tickets.length := by
  rw [Circuit.normalized] at h
  rw [h]
  exact Nat.pow_pos (by decide)
structure UniformGenerator where
  generate : BitString → Circuit
  generationTime : Polynomial
  circuitSize : Polynomial
  machine : Machine
  computed : ComputesWithin machine generationTime (fun x => (generate x).encode)
  valid : ∀ x, (generate x).valid = true
  normalized : ∀ x, (generate x).normalized
  size_bound : ∀ x, (generate x).size ≤ circuitSize.at x.length

def acceptBit (b : Bool) (xs : BitString) : Bool := xs.headD false == b
theorem acceptBit_complement (b : Bool) (xs : BitString) :
    acceptBit (!b) xs = !(acceptBit b xs) := by
  unfold acceptBit
  cases b <;> cases xs.headD false <;> decide

/-- Uniform real-gate BQP decision model. The final classical acceptance
    bit may be complemented. One readout bit is required. -/
def BQP (L : Language) : Prop :=
  ∃ (g : UniformGenerator) (b : Bool),
    (∀ x, (g.generate x).readout.length = 1) ∧
    ∀ x,
      let xs := (g.generate x).tickets
      (L x → 2*xs.length ≤ 3*count (acceptBit b) xs) ∧
      (¬ L x → 3*count (acceptBit b) xs ≤ xs.length)
theorem BQP_complement {L : Language} (h : BQP L) : BQP (complement L) := by
  rcases h with ⟨g,b,hw,hb⟩
  refine ⟨g,!b,hw,?_⟩
  intro x
  dsimp
  have he : acceptBit (!b) = fun xs => !acceptBit b xs := by
    funext xs
    exact acceptBit_complement b xs
  rw [he]
  have hp := complementary_counts (acceptBit b) (g.generate x).tickets
  have hq := hb x
  dsimp at hq
  constructor
  · intro hn
    have hr := hq.2 hn
    omega
  · intro hn
    have hy : L x := Classical.byContradiction hn
    have hr := hq.1 hy
    omega

/-- H_poly quantifies over *every* explicit encoded 3-CNF. No restriction
    on separator width, and no access to a SAT oracle. -/
def Hpoly : Prop :=
  ∃ (g : UniformGenerator) (q : Polynomial),
    (∀ f : Formula, (g.generate (encodeFormula f)).readout.length = f.width) ∧
    ∀ f : Formula, Satisfiable f →
      let xs := (g.generate (encodeFormula f)).tickets
      q.at (encodeFormula f).length * count (verifyBits f) xs ≥ xs.length

/-- A measured protocol uses the generator's real encoded circuits, repeats
    independently, and validates every measured assignment against the input. -/
def VerifiedDecisionProtocol (g : UniformGenerator) (q : Polynomial) : Prop :=
  ∀ f : Formula,
    let xs := (g.generate (encodeFormula f)).tickets
    let runs := trials xs (2*q.at (encodeFormula f).length)
    0 < runs.length ∧
    (Satisfiable f → 3*runs.length ≤ 4*count (acceptAny (verifyBits f)) runs) ∧
    (¬ Satisfiable f → count (acceptAny (verifyBits f)) runs = 0)
theorem Hpoly_implies_verified_decision (h : Hpoly) :
    ∃ (g : UniformGenerator) (q : Polynomial), VerifiedDecisionProtocol g q := by
  rcases h with ⟨g,q,_,hs⟩
  refine ⟨g,q,?_⟩
  intro f
  dsimp
  have hq := polynomial_positive q (encodeFormula f).length
  have hn := normalized_nonempty _ (g.normalized (encodeFormula f))
  refine ⟨?_,?_,?_⟩
  · rw [trials_length]
    exact Nat.pow_pos hn
  · intro hf
    exact amplified_cnf f _ _ hq (hs f hf)
  · intro hf
    exact cnf_unsat_amplification f _ _ hf

theorem repeated_circuit_resource_bound (g : UniformGenerator) (q : Polynomial)
    (x : BitString) :
    (2*q.at x.length)*(g.generate x).size ≤
      (q.twice.mul g.circuitSize).at x.length := by
  rw [polynomial_mul,polynomial_twice]
  exact Nat.mul_le_mul_left _ (g.size_bound x)
theorem Hpoly_protocol_with_resource_bound (h : Hpoly) :
    ∃ (g : UniformGenerator) (q p : Polynomial),
      VerifiedDecisionProtocol g q ∧
      ∀ x, (2*q.at x.length)*(g.generate x).size ≤ p.at x.length := by
  rcases Hpoly_implies_verified_decision h with ⟨g,q,hp⟩
  exact ⟨g,q,q.twice.mul g.circuitSize,hp,repeated_circuit_resource_bound g q⟩

/-- If NP is contained in BQP then coNP follows by a proved complement rule. -/
theorem NP_implies_coNP_containment
    (h : ∀ L : Language, NP L → BQP L) :
    ∀ L : Language, NP L ∨ coNP L → BQP L := by
  intro L hl
  cases hl with
  | inl hp => exact h L hp
  | inr hn =>
    have hc := BQP_complement (h (complement L) hn)
    have he : complement (complement L) = L := by
      funext x
      apply propext
      exact Classical.not_not
    rw [he] at hc
    exact hc

#print axioms repeated_circuit_resource_bound
#print axioms Hpoly_implies_verified_decision
#print axioms Hpoly_protocol_with_resource_bound
#print axioms BQP_complement
#print axioms NP_implies_coNP_containment
end AXIOM.Hpoly
