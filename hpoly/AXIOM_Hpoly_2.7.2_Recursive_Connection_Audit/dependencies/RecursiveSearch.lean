import RecursiveGenerator
namespace AXIOM.Hpoly
namespace RecursiveGenerator

def writeBit {n : Nat} (a : Assignment n) (i : Fin n) (v : Bool) : Assignment n :=
  fun j => if j=i then v else a j

def solveLeaf (f : Formula) (b : Assignment f.width) : Option (Assignment f.width) :=
  match Horn.solve (residual f b) with
  | .sat a => some a
  | _ => none

theorem solveLeaf_correct (f : Formula) (b : Assignment f.width) :
    match solveLeaf f b with
    | some a => agrees f a b ∧ evalFormula f a=true
    | none => ¬ ∃ a, agrees f a b ∧ evalFormula f a=true := by
  have h := Horn.horn_closure (residual f b)
  unfold solveLeaf
  cases hs : Horn.solve (residual f b) with
  | sat a =>
    rw [hs] at h
    exact (residual_equivalence f b a).1 h
  | unsat =>
    rw [hs] at h
    intro hex
    obtain ⟨a,ha⟩ := hex
    exact h ⟨a,(residual_equivalence f b a).2 ha⟩
  | exhausted =>
    rw [hs] at h
    exact False.elim h

structure SearchResult (n : Nat) where
  witness : Option (Assignment n)
  leaves : Nat

/-- Deterministic depth-first recursion. A successful left branch bypasses
the right branch. Only polynomially bounded Horn work is performed at a leaf. -/
def search (f : Formula) : List (Fin f.width) → Assignment f.width → SearchResult f.width
  | [], b => ⟨solveLeaf f b,1⟩
  | i::xs,b =>
    let l := search f xs (writeBit b i false)
    match l.witness with
    | some a => l
    | none =>
      let r := search f xs (writeBit b i true)
      ⟨r.witness,l.leaves+r.leaves⟩

def compatible (f : Formula) (a b : Assignment f.width) (xs : List (Fin f.width)) : Prop :=
  ∀ i ∈ backdoor f, i ∉ xs → a i=b i

theorem compatible_step (f : Formula) (a b : Assignment f.width)
    (i : Fin f.width) (xs : List (Fin f.width))
    (h : compatible f a b (i::xs)) :
    compatible f a (writeBit b i (a i)) xs := by
  intro j hj hnot
  by_cases he : j=i
  · subst j; simp [writeBit]
  · have hn : j ∉ i::xs := by simp [he,hnot]
    simp [writeBit,he,h j hj hn]

theorem search_sound (f : Formula) (xs : List (Fin f.width)) (b : Assignment f.width)
    (a : Assignment f.width) (h : (search f xs b).witness=some a) :
    evalFormula f a=true := by
  induction xs generalizing b with
  | nil =>
    have hleaf : solveLeaf f b=some a := h
    have hl := solveLeaf_correct f b
    rw [hleaf] at hl
    exact hl.2
  | cons i xs ih =>
    simp only [search] at h
    cases hl : (search f xs (writeBit b i false)).witness with
    | some z =>
      simp only [hl] at h
      exact ih (writeBit b i false) (by simpa [hl] using h)
    | none =>
      simp only [hl] at h
      exact ih (writeBit b i true) h

theorem search_complete (f : Formula) (xs : List (Fin f.width)) (b : Assignment f.width)
    (a : Assignment f.width) (ha : evalFormula f a=true) (hc : compatible f a b xs) :
    (search f xs b).witness.isSome=true := by
  induction xs generalizing b with
  | nil =>
    have hleaf := solveLeaf_correct f b
    cases hs : solveLeaf f b with
    | some z => simp [search,hs]
    | none =>
      rw [hs] at hleaf
      have he : agrees f a b := fun i hi => hc i hi (by simp)
      exact False.elim (hleaf ⟨a,he,ha⟩)
  | cons i xs ih =>
    have hh := compatible_step f a b i xs hc
    cases hb : a i
    · rw [hb] at hh
      have hleft := ih (writeBit b i false) hh
      cases hl : (search f xs (writeBit b i false)).witness with
      | none => simp [hl] at hleft
      | some z => simp [search,hl]
    · rw [hb] at hh
      have hright := ih (writeBit b i true) hh
      cases hl : (search f xs (writeBit b i false)).witness with
      | none => simpa [search,hl] using hright
      | some z => simp [search,hl]

theorem search_leaf_bound (f : Formula) (xs : List (Fin f.width)) (b : Assignment f.width) :
    0 < (search f xs b).leaves ∧ (search f xs b).leaves ≤ 2^xs.length := by
  induction xs generalizing b with
  | nil => simp [search]
  | cons i xs ih =>
    have hl := ih (writeBit b i false)
    have hr := ih (writeBit b i true)
    cases he : (search f xs (writeBit b i false)).witness
    · simp only [search,he,List.length_cons,Nat.pow_succ]
      omega
    · simp only [search,he,List.length_cons,Nat.pow_succ]
      omega

def generate (f : Formula) : SearchResult f.width :=
  search f (backdoor f) (fun _ => false)

theorem generate_correct (f : Formula) :
    match (generate f).witness with
    | some a => evalFormula f a=true
    | none => ¬ Satisfiable f := by
  cases h : (generate f).witness with
  | some a => exact search_sound f _ _ a h
  | none =>
    intro hs
    obtain ⟨a,ha⟩ := hs
    have hc : compatible f a (fun _ => false) (backdoor f) := by
      intro i hi hn
      exact False.elim (hn hi)
    have hp := search_complete f _ _ a ha hc
    change (generate f).witness.isSome=true at hp
    simp [h] at hp

theorem generate_iff (f : Formula) :
    (generate f).witness.isSome=true ↔ Satisfiable f := by
  have hc := generate_correct f
  cases h : (generate f).witness with
  | none => rw [h] at hc; simp [hc]
  | some a => rw [h] at hc; simp [show Satisfiable f from ⟨a,hc⟩]

/-- On UNSAT, this exact false-first recursion visits every leaf. This is
a cost theorem about this generator only, not about general SAT algorithms. -/
theorem unsat_visits_all (f : Formula) (h : ¬ Satisfiable f)
    (xs : List (Fin f.width)) (b : Assignment f.width) :
    (search f xs b).leaves = 2^xs.length := by
  induction xs generalizing b with
  | nil => rfl
  | cons i xs ih =>
    have hl : (search f xs (writeBit b i false)).witness=none := by
      cases he : (search f xs (writeBit b i false)).witness with
      | none => rfl
      | some a =>
        exact False.elim (h ⟨a,search_sound f _ _ a he⟩)
    simp [search,hl,ih,Nat.pow_succ,Nat.mul_two]

/-- Actual witness preparation uses the existing H/X/CX/CCX circuit model.
Correctness is unconditional on all 3-CNF, but the generation cost is
handled separately and is not assumed polynomial. -/
def generatedCircuit (f : Formula) : Circuit :=
  basisCircuit f ((generate f).witness.getD (fun _ => false))

theorem generatedCircuit_satisfies (f : Formula) (h : Satisfiable f) :
    let c := generatedCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
      c.readout.length=f.width ∧ c.tickets.length=1 ∧ count (verifyBits f) c.tickets=1 := by
  have hc := generate_correct f
  cases hs : (generate f).witness with
  | none => rw [hs] at hc; exact False.elim (hc h)
  | some a =>
    rw [hs] at hc
    have hb := basis_prepare_witness f a hc
    simp only [generatedCircuit,hs,Option.getD_some]
    exact ⟨basis_circuit_valid f a,basis_circuit_normalized f a hc,basis_gate_bound f a,
      basis_readout_width f a,hb.1,hb.2⟩

#print axioms solveLeaf_correct
#print axioms search_sound
#print axioms search_complete
#print axioms search_leaf_bound
#print axioms generate_iff
#print axioms unsat_visits_all
#print axioms generatedCircuit_satisfies
end RecursiveGenerator
end AXIOM.Hpoly
