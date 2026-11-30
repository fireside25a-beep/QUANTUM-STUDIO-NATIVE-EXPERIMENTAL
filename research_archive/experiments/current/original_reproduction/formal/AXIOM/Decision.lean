import Std
namespace AXIOM
-- Exact rational acceptance interface: denominator N and numerator a.
-- A bounded-error decider has yes acceptance >=2/3 and no acceptance <=1/3.
def BoundedError (yes : Prop) (a N : Nat) : Prop :=
  0 < N ∧ a ≤ N ∧ (yes → 2*N ≤ 3*a) ∧ (¬yes → 3*a ≤ N)
theorem complementAcceptance {yes : Prop} {a N : Nat}
    (h : BoundedError yes a N) : BoundedError (¬yes) (N-a) N := by
  classical
  rcases h with ⟨hn,ha,hyes,hno⟩
  refine ⟨hn,by omega,?_,?_⟩
  · intro hy; have hh := hno hy; omega
  · intro hy
    have hh := hyes (Classical.byContradiction hy)
    omega
-- The nonzero-readout fraction numerator is 4*s*(N-s) over N².
-- For one marked assignment, this exact integer bound is <=4*N.
theorem uniqueSignalNumerator (N : Nat) : 4*(N-1) ≤ 4*N := by omega
-- If a T-shot union bound reaches probability >=2/3, then (in the one-mark
-- phase-readout scheme) 3*T*4*(N-1) >= 2*N², forcing T >= N/6.
-- Work with the stronger upper bound 4*N on the signal numerator.
theorem necessaryRepetitionBound (N T : Nat) (hN : 0 < N)
    (h : 2*N*N ≤ 12*T*N) : N ≤ 6*T := by
  have h' : 2*N ≤ 12*T := Nat.le_of_mul_le_mul_right h hN
  omega
-- Integer algebra behind the exact squared-amplitude identity.
theorem phaseGapIdentity (N s : Int) :
    (N - (s+s))*(N - (s+s)) + 4*s*(N-s) = N*N := by
  simp only [Int.mul_sub, Int.sub_mul, Int.mul_add, Int.add_mul]
  simp only [Int.mul_assoc, Int.mul_comm (a := s) (b := N)]
  omega
end AXIOM
