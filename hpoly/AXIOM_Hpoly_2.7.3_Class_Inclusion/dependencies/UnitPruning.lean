import UniversalResourceAudit
namespace AXIOM.Hpoly
namespace RecursiveGenerator

/-- Syntactically certified forced bits. No guessed SAT information. -/
def forcedUnit (f : Formula) (i : Fin f.width) : Bool :=
  f.clauses.any (fun c => decide (c.val = [⟨i,true⟩]))

theorem forcedUnit_sound (f : Formula) (a : Assignment f.width)
    (ha : evalFormula f a=true) (i : Fin f.width) (hi : forcedUnit f i=true) :
    a i=true := by
  obtain ⟨c,hc,he⟩ := List.any_eq_true.mp hi
  have hcl : c.val = [⟨i,true⟩] := of_decide_eq_true he
  have hv := List.all_eq_true.mp ha c hc
  simpa [evalClause,hcl,evalLiteral] using hv

def freeBackdoor (f : Formula) : List (Fin f.width) :=
  (backdoor f).filter (fun i => !forcedUnit f i)

def generatePruned (f : Formula) : SearchResult f.width :=
  search f (freeBackdoor f) (forcedUnit f)

theorem pruned_compatible (f : Formula) (a : Assignment f.width)
    (ha : evalFormula f a=true) :
    compatible f a (forcedUnit f) (freeBackdoor f) := by
  intro i hi hn
  cases hf : forcedUnit f i with
  | false =>
    have hm : i∈freeBackdoor f := by simp [freeBackdoor,hi,hf]
    exact False.elim (hn hm)
  | true => exact forcedUnit_sound f a ha i hf

theorem pruned_correct (f : Formula) :
    match (generatePruned f).witness with
    | some a => evalFormula f a=true
    | none => ¬ Satisfiable f := by
  cases h : (generatePruned f).witness with
  | some a => exact search_sound f _ _ a h
  | none =>
    intro hs
    obtain ⟨a,ha⟩ := hs
    have hp := search_complete f _ _ a ha (pruned_compatible f a ha)
    change (generatePruned f).witness.isSome=true at hp
    simp [h] at hp

theorem pruned_leaf_bound (f : Formula) :
    0 < (generatePruned f).leaves ∧ (generatePruned f).leaves ≤ 2^(freeBackdoor f).length :=
  search_leaf_bound f _ _

theorem free_le_backdoor (f : Formula) : (freeBackdoor f).length ≤ (backdoor f).length :=
  List.length_filter_le _ _

def prunedCircuit (f : Formula) : Circuit :=
  basisCircuit f ((generatePruned f).witness.getD (fun _ => false))

theorem prunedCircuit_satisfies (f : Formula) (h : Satisfiable f) :
    let c := prunedCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
      c.readout.length=f.width ∧ c.tickets.length=1 ∧ count (verifyBits f) c.tickets=1 := by
  have hc := pruned_correct f
  cases hs : (generatePruned f).witness with
  | none => rw [hs] at hc; exact False.elim (hc h)
  | some a =>
    rw [hs] at hc
    have hb := basis_prepare_witness f a hc
    simp only [prunedCircuit,hs,Option.getD_some]
    exact ⟨basis_circuit_valid f a,basis_circuit_normalized f a hc,basis_gate_bound f a,
      basis_readout_width f a,hb.1,hb.2⟩

/-- Extra unit scan is charged within the quadratic setup allowance. -/
def prunedGenerationWork (f : Formula) : Nat :=
    16*L2 f + (generatePruned f).leaves*(128*L2 f) + 8*(f.width+1)

def prunedCompleteWork (f : Formula) : Nat :=
    prunedGenerationWork f + 2*((prunedCircuit f).size+verifierWork f)

theorem pruned_generation_bound (f : Formula) :
    prunedGenerationWork f ≤ 160*2^(freeBackdoor f).length*L2 f := by
  exact arithmetic_generation_bound _ _ _ _ (encoding_width_bound f)
    (pruned_leaf_bound f).2 (Nat.pow_pos (by decide))

theorem pruned_complete_bound (f : Formula) :
    prunedCompleteWork f ≤ 192*2^(freeBackdoor f).length*L2 f := by
  have hc := basis_circuit_size f ((generatePruned f).witness.getD (fun _ => false))
  exact arithmetic_complete_bound _ _ _ _ _ (Nat.le_trans hc (Nat.mul_le_mul_left 3 (encoding_width_bound f)))
    (verifier_total_work f) (pruned_generation_bound f) (Nat.pow_pos (by decide))

theorem pruned_log_polynomial (f : Formula) (d : Nat)
    (hb : 2^(freeBackdoor f).length ≤ ((encodeFormula f).length+1)^d) :
    prunedCompleteWork f ≤ 192*((encodeFormula f).length+1)^(d+2) := by
  have h := pruned_complete_bound f
  have hm := Nat.mul_le_mul_left 192 (Nat.mul_le_mul_right (L2 f) hb)
  unfold L2 at hm h
  rw [Nat.mul_assoc] at h
  rw [← Nat.pow_add] at hm
  exact Nat.le_trans h hm

theorem forced_family_pruned_free (k : Nat) : freeBackdoor (forcedFamily k)=[] := by
  unfold freeBackdoor
  apply List.filter_eq_nil.mpr
  intro i hi
  rw [forced_family_backdoor] at hi
  obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hi
  have hc : forceClause k j ∈ (forcedFamily k).clauses := by
    unfold forcedFamily
    exact List.mem_append_right _ (List.mem_map.mpr ⟨j,hj,rfl⟩)
  have hunit : forcedUnit (forcedFamily k) j.succ=true := by
    apply List.any_eq_true.mpr
    exact ⟨forceClause k j,hc,by simp [forceClause]⟩
  simp [hunit]

theorem forced_family_pruned_one_leaf (k : Nat) :
    (generatePruned (forcedFamily k)).leaves=1 := by
  unfold generatePruned
  rw [forced_family_pruned_free]
  rfl

theorem forced_family_pruned_polynomial (k : Nat) :
    prunedCompleteWork (forcedFamily k) ≤ 192*((encodeFormula (forcedFamily k)).length+1)^2 := by
  have h := pruned_complete_bound (forcedFamily k)
  rw [forced_family_pruned_free] at h
  simpa [L2] using h

#print axioms pruned_correct
#print axioms prunedCircuit_satisfies
#print axioms pruned_log_polynomial
#print axioms forced_family_pruned_one_leaf
#print axioms forced_family_pruned_polynomial
end RecursiveGenerator
end AXIOM.Hpoly
