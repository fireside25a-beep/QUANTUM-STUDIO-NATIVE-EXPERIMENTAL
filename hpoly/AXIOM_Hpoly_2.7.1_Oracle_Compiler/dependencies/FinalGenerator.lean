import PrunedAudit
namespace AXIOM.Hpoly
namespace RecursiveGenerator

theorem basis_single_ticket_any (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).tickets.length=1 := by
  let ts := (List.range f.width).filter (chosenBit f a)
  let k := foldX ts 0
  let c := basisCircuit f a
  have ht : ∀ t∈ts, t<f.width := by
    intro t hm
    exact List.mem_range.mp (List.mem_filter.mp hm).1
  have hk : k<2^c.width := foldX_width ts 0 f.width (Nat.pow_pos (by decide)) ht
  have ham : c.amplitude=delta k := by
    unfold c basisCircuit Circuit.amplitude
    exact x_program_delta ts 0
  have h := delta_circuit_tickets c k ham hk
  change c.tickets.length=1
  rw [h]
  rfl

theorem basis_normalized_any (f : Formula) (a : Assignment f.width) :
    (basisCircuit f a).normalized := by
  unfold Circuit.normalized
  rw [basis_single_ticket_any]
  have hz : (basisCircuit f a).hCount=0 := x_h_count_zero _
  rw [hz]

/-- Full circuit and exact probability contract for every formula,
including UNSAT. This does not assume the universal time bound. -/
theorem pruned_total_circuit_contract (f : Formula) :
    let c := prunedCircuit f
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
    c.readout.length=f.width ∧ c.tickets.length=1 ∧
    (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (¬ Satisfiable f → count (verifyBits f) c.tickets=0) := by
  dsimp
  let a := (generatePruned f).witness.getD (fun _ => false)
  have hp := basis_single_ticket_any f a
  refine ⟨basis_circuit_valid f a,basis_normalized_any f a,basis_gate_bound f a,
    basis_readout_width f a,hp,?_,?_⟩
  · intro hs
    exact (prunedCircuit_satisfies f hs).2.2.2.2.2
  · intro hn
    apply validation_sound
    exact reject_unsat f hn

/-- All original three mathematical links, with the explicit new
construction and its complete resource majorant where the free
backdoor is logarithmic. There is no assumption of oracle answers,
success probability, or a precomputed witness. -/
theorem recursive_generator_final (f : Formula) (d : Nat)
    (hb : 2^(freeBackdoor f).length ≤ ((encodeFormula f).length+1)^d) :
    let c := prunedCircuit f
    let ys := trials c.tickets 2
    c.valid=true ∧ c.normalized ∧ c.gates.length≤f.width ∧
    c.readout.length=f.width ∧ c.tickets.length=1 ∧
    (Satisfiable f → count (verifyBits f) c.tickets=1) ∧
    (Satisfiable f → 3*ys.length ≤ 4*count (acceptAny (verifyBits f)) ys) ∧
    (¬ Satisfiable f → count (acceptAny (verifyBits f)) ys=0) ∧
    prunedCompleteWork f ≤ 192*((encodeFormula f).length+1)^(d+2) := by
  dsimp
  have hc := pruned_total_circuit_contract f
  dsimp at hc
  rcases hc with ⟨hv,hn,hg,hr,ht,hs,hu⟩
  refine ⟨hv,hn,hg,hr,ht,hs,?_,?_,pruned_log_polynomial f d hb⟩
  · intro hf
    have hgood := hs hf
    have hq : 1 * count (verifyBits f) (prunedCircuit f).tickets ≥ (prunedCircuit f).tickets.length := by
      rw [hgood,ht]; decide
    exact amplified_cnf f _ 1 (by decide) hq
  · intro hf
    exact cnf_unsat_amplification f _ 2 hf

#print axioms basis_single_ticket_any
#print axioms basis_normalized_any
#print axioms pruned_total_circuit_contract
#print axioms recursive_generator_final
end RecursiveGenerator
end AXIOM.Hpoly
