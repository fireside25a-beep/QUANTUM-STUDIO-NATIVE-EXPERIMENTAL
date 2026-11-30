import ConditionalClosure
namespace AXIOM.Hpoly

/-- Scalar logical-operation budget for the packed Horn rule ABI:
one input pass, bounded rule sweeps, basis readout generation. The rule
touch budget is conservatively charged per antecedent/head and loop control.
Not a wall-clock bound or a machine-code instruction count. -/
def hornGenerationWork (n m L : Nat) : Nat :=
  L + 8*((n+1)*m) + 4*(n+1) + 8*(m+1)

def hornTotalMajorant : Polynomial := ⟨48,2,by decide⟩

theorem horn_generation_bound {n : Nat} (rs : List (Horn.Rule3 n)) :
    let f := Horn.toFormula rs
    hornGenerationWork n rs.length (encodeFormula f).length ≤
      24*((encodeFormula f).length+1)^2 := by
  dsimp
  let L := (encodeFormula (Horn.toFormula rs)).length
  have hn : n ≤ L := encoding_width_bound (Horn.toFormula rs)
  have hm : rs.length ≤ L := by
    have h := encoding_clause_bound (Horn.toFormula rs)
    simpa [Horn.toFormula] using h
  have hprod : (n+1)*rs.length ≤ (L+1)^2 := by
    rw [Nat.pow_two]
    exact Nat.mul_le_mul (by omega) (by omega)
  have hsq : L+1 ≤ (L+1)^2 := by
    rw [Nat.pow_two]
    simpa using Nat.mul_le_mul_right (L+1) (show 1 ≤ L+1 by omega)
  unfold hornGenerationWork
  change L + 8*((n+1)*rs.length) + 4*(n+1) + 8*(rs.length+1) ≤ 24*(L+1)^2
  omega

/-- The unconditional Horn generator, followed by two independent
preparations and validation. For SAT the probability is exactly one;
for UNSAT the constructive solver refuses with a sound contradiction.
The full successful preparation budget is quadratic in the input encoding. -/
theorem horn_unconditional_end_to_end {n : Nat} (rs : List (Horn.Rule3 n)) :
    let f := Horn.toFormula rs
    let L := (encodeFormula f).length
    match Horn.solve (rs.map Subtype.val) with
    | .sat a =>
      let c := basisCircuit f a
      let ys := trials c.tickets 2
      c.valid = true ∧ c.normalized ∧
      0 < ys.length ∧ count (acceptAny (verifyBits f)) ys = ys.length ∧
      hornGenerationWork n rs.length L + 2*(c.size+verifierWork f)
        ≤ hornTotalMajorant.at L
    | .unsat =>
      ¬ Satisfiable f ∧ hornGenerationWork n rs.length L ≤ hornTotalMajorant.at L
    | .exhausted => False := by
  dsimp
  let f := Horn.toFormula rs
  let L := (encodeFormula f).length
  have h := horn_generator_closure rs
  have hg := horn_generation_bound rs
  dsimp at h hg
  have hv := verifier_total_work f
  have hn : n ≤ L := encoding_width_bound f
  have hL : L+1 ≤ (L+1)^2 := by
    rw [Nat.pow_two]
    simpa using Nat.mul_le_mul_right (L+1) (show 1 ≤ L+1 by omega)
  cases hs : Horn.solve (rs.map Subtype.val) with
  | exhausted => rw [hs] at h; exact h
  | unsat =>
    rw [hs] at h
    refine ⟨h,?_⟩
    change hornGenerationWork n rs.length L ≤ 48*(L+1)^2
    change hornGenerationWork n rs.length L ≤ 24*(L+1)^2 at hg
    omega
  | sat a =>
    rw [hs] at h
    rcases h with ⟨hc,hnorm,_,_,hcount⟩
    let c := basisCircuit f a
    have he : c.tickets.length=1 := by
      change (basisCircuit f a).normalized at hnorm
      unfold Circuit.normalized at hnorm
      change c.tickets.length = 2^c.hCount at hnorm
      have hz : c.hCount=0 := x_h_count_zero _
      rw [hz] at hnorm
      exact hnorm
    have hcount' : count (verifyBits f) c.tickets = 1 := hcount
    have hp := complementary_counts (verifyBits f) c.tickets
    have hz : count (fun xs => !(verifyBits f xs)) c.tickets=0 := by omega
    have hpart := acceptance_partition (verifyBits f) c.tickets 2
    rw [failure_product,hz] at hpart
    have hb : 0 < (trials c.tickets 2).length := by rw [trials_length,he]; decide
    have hsize := basis_circuit_size f a
    change c.size ≤ 3*n at hsize
    refine ⟨hc,hnorm,hb,?_,?_⟩
    · change count (acceptAny (verifyBits f)) (trials c.tickets 2) = (trials c.tickets 2).length
      rw [trials_length]
      simpa using hpart
    · change hornGenerationWork n rs.length L + 2*(c.size+verifierWork f) ≤ 48*(L+1)^2
      change hornGenerationWork n rs.length L ≤ 24*(L+1)^2 at hg
      change verifierWork f ≤ 6*(L+1)^2 at hv
      omega

#print axioms horn_generation_bound
#print axioms horn_unconditional_end_to_end
end AXIOM.Hpoly
