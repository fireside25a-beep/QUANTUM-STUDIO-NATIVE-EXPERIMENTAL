import Std
namespace AXIOM.UnifiedMachine

abbrev Gaussian := Int × Int
abbrev State := Gaussian × Gaussian
def gadd (a b : Gaussian) : Gaussian := (a.1+b.1,a.2+b.2)
def gsub (a b : Gaussian) : Gaussian := (a.1-b.1,a.2-b.2)
def gi (a : Gaussian) : Gaussian := (-a.2,a.1)
def gmi (a : Gaussian) : Gaussian := (a.2,-a.1)
def H (s : State) : State := (gadd s.1 s.2,gsub s.1 s.2)
def S (s : State) : State := (s.1,gi s.2)
def Sdg (s : State) : State := (s.1,gmi s.2)
def U (s : State) : State := H (Sdg (H (S (H s))))
def scale8 (s : State) : State :=
  ((8*s.1.1,8*s.1.2),(8*s.2.1,8*s.2.2))
def normSq (z : Gaussian) : Int := z.1*z.1+z.2*z.2

theorem forcedOne : U ((1,0),(0,0)) = ((0,0),(2,2)) := by decide
theorem inverseOnOne : U ((0,0),(1,0)) = ((2,-2),(0,0)) := by decide
theorem forcedNorm : normSq (U ((1,0),(0,0))).2 = 8 := by decide

-- Symbolic reversible identity over arbitrary integer complex coordinates,
-- not a finite assertion about just the two basis vectors.
theorem reversibleEcho (s : State) : U (U s) = scale8 s := by
  rcases s with ⟨⟨a,b⟩,⟨c,d⟩⟩
  apply Prod.ext
  · apply Prod.ext <;> simp [U,H,S,Sdg,gadd,gsub,gi,gmi,scale8] <;> omega
  · apply Prod.ext <;> simp [U,H,S,Sdg,gadd,gsub,gi,gmi,scale8] <;> omega

theorem implicationOnFixedAntecedent (a b : Bool) (ha : a = true) :
    (!a || b) = b := by simp [ha]

def chainFrom (a : Bool) : List Bool → Bool
  | [] => true
  | b :: bs => (!a || b) && chainFrom b bs

theorem chainFromTrue (xs : List Bool) :
    chainFrom true xs = xs.all id := by
  induction xs with
  | nil => rfl
  | cons b bs ih =>
    cases b <;> simp [chainFrom, ih]

theorem chainSatisfiedIffAllTrue (a : Bool) (xs : List Bool) :
    (a && chainFrom a xs) = (a :: xs).all id := by
  cases a <;> simp [chainFromTrue]

def xorBit (a b : Bool) : Bool := xor a b

theorem xorEcho (a b : Bool) : xorBit a (xorBit a b) = b := by
  cases a <;> cases b <;> decide

def fanout (a : Bool) (xs : List Bool) : List Bool := xs.map (xorBit a)

theorem fanoutEcho (a : Bool) (xs : List Bool) :
    fanout a (fanout a xs) = xs := by
  induction xs with
  | nil => rfl
  | cons b bs ih =>
    simp [fanout, xorEcho]
    simpa [fanout] using ih

theorem localUnitFromFalsePrefix (xs : List Bool) (b : Bool)
    (h : xs.any id = false) : (xs ++ [b]).any id = b := by
  simp [List.any_append,h]

end AXIOM.UnifiedMachine
