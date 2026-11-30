import HornGenerator
namespace AXIOM.Hpoly
def Polynomial.plus (p q : Polynomial) : Polynomial :=
  ⟨p.coefficient+q.coefficient,max p.exponent q.exponent,by have := p.positive; omega⟩
theorem polynomial_plus_bound (p q : Polynomial) (l : Nat) :
    p.at l+q.at l ≤ (p.plus q).at l := by
  unfold Polynomial.at Polynomial.plus
  have hp := Nat.pow_le_pow_right (by omega : 0<l+1) (Nat.le_max_left p.exponent q.exponent)
  have hq := Nat.pow_le_pow_right (by omega : 0<l+1) (Nat.le_max_right p.exponent q.exponent)
  rw [Nat.add_mul]
  exact Nat.add_le_add (Nat.mul_le_mul_left _ hp) (Nat.mul_le_mul_left _ hq)
def verifierMajorant : Polynomial := ⟨6,2,by decide⟩
/-- Budget in literal lookups, linear input/readout traversal and clause tests.
    This explicit bound includes the cost of naïve list access. -/
def verifierWork (f : Formula) : Nat :=
  literalCount f.clauses * (f.width+1) + f.width + f.clauses.length + (encodeFormula f).length + 1
theorem verifier_total_work (f : Formula) :
    verifierWork f ≤ verifierMajorant.at (encodeFormula f).length := by
  have hn := encoding_width_bound f
  have hm := encoding_clause_bound f
  have hl := verifier_work_bound f
  let L := (encodeFormula f).length
  have hb : L+1 ≤ (L+1)^2 := by
    rw [Nat.pow_succ,Nat.pow_one]
    have h : 1 ≤ L+1 := by omega
    have hh := Nat.mul_le_mul_right (L+1) h
    simpa using hh
  unfold verifierWork verifierMajorant Polynomial.at
  change literalCount f.clauses*(f.width+1)+f.width+f.clauses.length+L+1 ≤ 6*(L+1)^2
  change f.width ≤ L at hn
  change f.clauses.length ≤ L at hm
  change literalCount f.clauses*(f.width+1) ≤ 3*(L+1)^2 at hl
  omega

/-- Resource majorant for generating one circuit, executing 2q fresh copies,
    and checking all measured candidates. No enumeration of ticket space. -/
theorem full_protocol_resource_bound (g : UniformGenerator) (q : Polynomial) (f : Formula) :
    let L := (encodeFormula f).length
    let work := g.generationTime.at L +
      2*q.at L * ((g.generate (encodeFormula f)).size + verifierWork f)
    work ≤ (g.generationTime.plus (q.twice.mul
      (g.circuitSize.plus verifierMajorant))).at L := by
  dsimp
  let L := (encodeFormula f).length
  have hs := g.size_bound (encodeFormula f)
  have hv := verifier_total_work f
  have hj := Nat.le_trans (Nat.add_le_add hs hv)
    (polynomial_plus_bound g.circuitSize verifierMajorant L)
  have hk := Nat.mul_le_mul_left (2*q.at L) hj
  have hprod := polynomial_mul q.twice (g.circuitSize.plus verifierMajorant) L
  rw [polynomial_twice] at hprod
  have he := Nat.add_le_add_left hk (g.generationTime.at L)
  rw [← hprod] at he
  exact Nat.le_trans he (polynomial_plus_bound g.generationTime _ L)

#print axioms polynomial_plus_bound
#print axioms verifier_total_work
#print axioms full_protocol_resource_bound
end AXIOM.Hpoly
