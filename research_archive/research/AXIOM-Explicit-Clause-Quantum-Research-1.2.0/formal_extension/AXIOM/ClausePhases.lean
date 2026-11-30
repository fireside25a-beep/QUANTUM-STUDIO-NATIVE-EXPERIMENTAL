import Std
import Std.Tactic.BVDecide
namespace AXIOM
-- Phase index modulo 16; multiplication of roots corresponds to addition.
abbrev Phase := BitVec 4
def phaseIndex (g : Phase) (violation : Bool) : Phase :=
  if violation then 0 - g else 0

-- A clause flag is computed, used to select a phase, then uncomputed.
def flagCompute (flag violation : Bool) := flag ^^ violation
theorem flagCleanup (flag violation : Bool) :
    flagCompute (flagCompute flag violation) violation = flag := by
  cases flag <;> cases violation <;> decide

theorem cleanFlagSelectsViolation (violation : Bool) :
    flagCompute false violation = violation := by
  cases violation <;> decide

theorem phaseIndexSat (g : Phase) : phaseIndex g false = 0 := by rfl
theorem phaseIndexViolation (g : Phase) : phaseIndex g true = 0 - g := by rfl

-- 16 copies of any clause vanish for every allowed fixed phase index.
theorem sixteenCopiesVanish (g : Phase) (v : Bool) :
    (16 : Phase) * phaseIndex g v = 0 := by bv_decide

-- Even for arbitrary global angles in the finite alphabet, copying all
-- clauses 16 times makes the total phase index zero.
theorem sixteenEnergyVanish (g e : Phase) :
    g * ((16 : Phase) * e) = 0 := by bv_decide

theorem sixteenNaturalMultiple (e : Nat) : (16 * e) % 16 = 0 := by omega

-- The three-control gate decomposition: t holds a∧b, then flag is XORed
-- with (a∧b)∧c, and t is restored. This proves the Boolean basis action.
def ccx (a b t : Bool) : Bool := t ^^ (a && b)
theorem threeControlDecomposition (a b c f : Bool) :
    let t := ccx a b false
    (ccx t c f, ccx a b t) = (f ^^ (a && b && c), false) := by
  cases a <;> cases b <;> cases c <;> cases f <;> decide

theorem threeControlUncompute (a b c f : Bool) :
    (f ^^ (a && b && c)) ^^ (a && b && c) = f := by
  cases a <;> cases b <;> cases c <;> cases f <;> decide

-- A forced variable constraint has exactly zero or one violation flag.
theorem forcedTrueViolation (x : Bool) :
    (if !x then (1 : Nat) else 0) = 0 ↔ x = true := by
  cases x <;> decide

-- An exact finite alphabet is not an arbitrary real-valued advice channel.
theorem doubleMixerIndex (b : Phase) : b + b = 2 * b := by bv_decide
end AXIOM
