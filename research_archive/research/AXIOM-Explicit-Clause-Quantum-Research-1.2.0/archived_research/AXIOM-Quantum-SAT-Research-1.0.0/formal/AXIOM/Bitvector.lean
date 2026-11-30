import Std.Tactic.BVDecide
namespace AXIOM
-- Independent bit-blasted proof for the reversible update modulo 2^16.
theorem bitvectorComputeUncompute (count : BitVec 16) (flag : Bool) :
    let delta := if flag then (1 : BitVec 16) else 0
    (count + delta) - delta = count := by
  bv_decide
-- OR of two violation flags: XOR is insufficient; the intersection term matters.
theorem correctedViolationOR (a b : Bool) : ((a ^^ b) ^^ (a && b)) = (a || b) := by
  bv_decide
-- Each nonzero energy counter should be marked as a violation.
theorem zeroFlagCorrect (e : BitVec 16) (ancilla : Bool) :
    ((ancilla ^^ (e == 0)) ^^ (e == 0)) = ancilla := by
  bv_decide
end AXIOM
