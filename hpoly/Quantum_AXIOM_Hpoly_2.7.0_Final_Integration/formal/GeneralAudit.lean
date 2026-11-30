import OneRoundFinal
import FinalAudit
import RecursiveFinalAudit
import ResolutionAudit

namespace AXIOM.Hpoly

/-- The exact one-round quantum probability is characterized by support:
    every outcome of nonzero weight satisfies the original verifier.
    No assumption about the circuit's preparation cost is needed here. -/
theorem circuit_one_round_support (f : Formula) (c : Circuit)
    (hn : c.normalized) :
    0 < c.tickets.length ∧
    (count (verifyBits f) c.tickets = c.tickets.length ↔
      ∀ z ∈ c.tickets, verifyBits f z = true) :=
  ⟨normalized_nonempty c hn, all_accept_iff _ _⟩

/-- Exact Quantum Studio coherent readout, and its full input-dependent
    success probability expressed as an integer numerator and denominator.
    This is a single preparation, not a classical enumeration algorithm. -/
theorem studio_coherent_one_round (f : Formula) :
    let c := uniformCircuit f.width
    c.valid = true ∧ c.normalized ∧ c.size = 3*f.width ∧
    c.readout.length = f.width ∧
    c.tickets.length = 2^f.width ∧
    count (verifyBits f) c.tickets = count (evalMask f) (List.range (2^f.width)) ∧
    coherentEmitWork f ≤ 64*((encodeFormula f).length+1)^2 := by
  dsimp
  have hc := uniform_circuit_contract f.width
  have hp := exact_uniform_probability f
  exact ⟨hc.1,hc.2.1,hc.2.2.1,hc.2.2.2,hp.1,hp.2,coherent_emit_polynomial f⟩

/-- Final joint theorem. It retains the original finite-transducer
    definition, and separates exact probability from uniform generation.
    The two translation premises remain explicit. -/
theorem quantum_axiom_final
    (cook : UniformCookLevin) (compile : UniformMeasuredCompilation) :
    (Hpoly → ∀ L : Language, NP L ∨ coNP L → BQP L) ∧
    (ExactHpoly → ∃ g : UniformGenerator,
      (∀ f : Formula,
        let xs := (g.generate (encodeFormula f)).tickets
        0 < xs.length ∧ ∀ z ∈ xs, (verifyBits f z = true ↔ Satisfiable f)) ∧
      (∀ f : Formula,
        let l := (encodeFormula f).length
        g.generationTime.at l + (g.generate (encodeFormula f)).size + verifierWork f
          ≤ (oneRoundMajorant g).at l) ∧
      (∀ L : Language, NP L ∨ coNP L → BQP L)) := by
  refine ⟨Hpoly_implies_NP_union_coNP_subset_BQP cook compile,?_⟩
  intro h
  obtain ⟨g,hw,hs⟩ := h
  refine ⟨g,?_,one_round_cost g,exact_verified_inclusion cook compile ⟨g,hw,hs⟩⟩
  intro f
  have hc := exact_one_round g hs f
  dsimp at hc ⊢
  refine ⟨hc.1,?_⟩
  intro z hz
  exact ⟨verifyBits_sound f z,fun hf => hc.2.1 hf z hz⟩

/-- The inherited measured-program result requires no model translation
    premises. It is a formally constructed polynomial measured protocol. -/
theorem quantum_axiom_measured_final (h : Hpoly) :
    ∀ L : Language, NPvia3CNF L ∨ coNPvia3CNF L → BQPviaMeasuredProtocol L :=
  Hpoly_implies_NPvia3CNF_union_coNPvia3CNF_subset_BQPviaMeasuredProtocol h

#print axioms circuit_one_round_support
#print axioms studio_coherent_one_round
#print axioms quantum_axiom_final
#print axioms quantum_axiom_measured_final
#check exact_reduced_one_round
#check one_round_reduction_cost
#check measured_work_bound
#check Reversible.mark_involutive
#check Reversible.mark_sound
#check recursive_one_round_final
end AXIOM.Hpoly
