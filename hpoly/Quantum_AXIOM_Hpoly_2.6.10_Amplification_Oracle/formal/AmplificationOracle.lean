import CoherentUniformity
namespace AXIOM.Hpoly
namespace OracleAmplification
set_option maxHeartbeats 4000000

/-- Integer numerators of two symmetric amplitude sectors; the common
denominator after t rounds is (M+K)^t sqrt(M+K). -/
def step (M K : Int) (p : Int × Int) : Int × Int :=
  ((K-M)*p.1+2*K*p.2, (K-M)*p.2-2*M*p.1)

def amplitudes (M K : Int) : Nat → Int × Int
  | 0 => (1,1)
  | t+1 => step M K (amplitudes M K t)

def norm (M K : Int) (p : Int × Int) : Int :=
  M*p.1*p.1+K*p.2*p.2

/-- Phase flip followed by reflection about the uniform state,
with the division by M+K accounted for in the denominator. -/
theorem phase_reflection (M K a b : Int) :
    step M K (a,b) =
      (2*(K*b-M*a)+(M+K)*a,2*(K*b-M*a)-(M+K)*b) := by
  unfold step
  simp only [Prod.mk.injEq]
  constructor <;>
    (simp only [Int.sub_eq_add_neg,Int.add_mul,Int.mul_add,Int.neg_mul,Int.mul_neg,Int.neg_neg]; ac_nf; simp only [←Int.mul_assoc]; omega)

theorem step_norm (M K : Int) (p : Int × Int) :
    norm M K (step M K p) = (M+K)*(M+K)*norm M K p := by
  rcases p with ⟨a,b⟩
  unfold norm step
  dsimp only
  simp only [Int.sub_eq_add_neg,Int.add_mul,Int.mul_add,Int.neg_mul,Int.mul_neg,Int.neg_neg]
  ac_nf
  simp only [show (2:Int)*2=4 by decide, ← Int.mul_assoc]
  omega

theorem exact_norm (M K : Int) (t : Nat) :
    norm M K (amplitudes M K t) = (M+K)^(2*t+1) := by
  induction t with
  | zero => simp [amplitudes,norm,Int.pow_succ]
  | succ t ih =>
    rw [amplitudes,step_norm,ih]
    rw [show 2*(t+1)+1=(2*t+1)+1+1 by omega,Int.pow_succ (M+K) ((2*t+1)+1),Int.pow_succ (M+K) (2*t+1)]
    ac_rfl

/-- A uniform initial state gives each assignment the same numerator.
The exact success fraction after t rounds is M*a^2/(M+K)^(2t+1). -/
def numerator (M K t : Nat) : Nat :=
  M*(amplitudes (Int.ofNat M) (Int.ofNat K) t).1.natAbs^2
def denominator (M K t : Nat) : Nat := (M+K)^(2*t+1)

theorem norm_natural (M K t : Nat) :
    M*(amplitudes M K t).1.natAbs^2+K*(amplitudes M K t).2.natAbs^2 =
      denominator M K t := by
  apply Int.ofNat.inj
  simp only [Int.ofNat_eq_coe, Int.ofNat_add, Int.ofNat_mul, Nat.pow_two, Int.natAbs_mul_self, Int.natCast_pow]
  -- Cast squares to integers without choosing a sign.
  rw [←Int.ofNat_mul,Int.natAbs_mul_self,←Int.ofNat_mul,Int.natAbs_mul_self]
  change (M:Int)*((amplitudes M K t).1*(amplitudes M K t).1)+
    (K:Int)*((amplitudes M K t).2*(amplitudes M K t).2) = (denominator M K t : Int)
  rw [denominator,Int.natCast_pow,Int.ofNat_add]
  simpa only [norm,Int.mul_assoc] using exact_norm (Int.ofNat M) (Int.ofNat K) t

theorem success_at_most_one (M K t : Nat) :
    numerator M K t ≤ denominator M K t := by
  have h := norm_natural M K t
  unfold numerator
  exact Nat.le_trans (Nat.le_add_right _ _) (Nat.le_of_eq h)


/-- With one marked state, the unmarked sector's scaled magnitude is
bounded by twice the common scaling factor. -/
theorem unmarked_bound (K t : Nat) (hk : 0<K) :
    (amplitudes 1 K t).2.natAbs ≤ 2*(1+K)^t := by
  have h := norm_natural 1 K t
  let P := (1+K)^t
  let B := (amplitudes 1 K t).2.natAbs
  have hp : 0<P := Nat.pow_pos (by omega)
  have hden : denominator 1 K t = (1+K)*P^2 := by
    unfold denominator P
    rw [show 2*t+1=t+t+1 by omega,Nat.pow_succ,Nat.pow_add,Nat.pow_two]
    ac_rfl
  rw [hden] at h
  have h1 : K*B^2≤(1+K)*P^2 := by
    change K*(amplitudes 1 K t).2.natAbs^2≤ _
    exact Nat.le_trans (Nat.le_add_left _ _) (Nat.le_of_eq h)
  have h2 : (1+K)*P^2 ≤ K*(2*P^2) := by
    have h := Nat.mul_le_mul_right (P^2) (show 1+K≤2*K by omega)
    simpa only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm] using h
  have h3 : B^2 ≤ 2*P^2 := Nat.le_of_mul_le_mul_left (Nat.le_trans h1 h2) hk
  apply Nat.le_of_not_gt
  intro hl
  change 2*P<B at hl
  have h4 := Nat.pow_lt_pow_left hl (by decide : 2≠0)
  have h5 : (2*P)^2=4*P^2 := by
    simp only [Nat.pow_two,Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
  rw [h5] at h4
  omega

/-- For this exact construction the unique marked amplitude cannot grow
faster than linearly in the number of oracle applications. -/
theorem marked_bound (K t : Nat) (hk : 0<K) :
    (amplitudes 1 K t).1.natAbs ≤ (4*t+1)*(1+K)^t := by
  induction t with
  | zero => simp [amplitudes]
  | succ t ih =>
    let x := (amplitudes 1 K t).1
    let y := (amplitudes 1 K t).2
    let P := (1+K)^t
    have hK : (K: Int)-1 = ((K-1 : Nat):Int) := by
      rw [Int.ofNat_sub (show 1≤K by omega)]; rfl
    have h₁ : (((K:Int)-1)*x+2*(K:Int)*y).natAbs ≤ (K-1)*x.natAbs+2*K*y.natAbs := by
      have h := Int.natAbs_add_le (((K:Int)-1)*x) (2*(K:Int)*y)
      simpa only [hK,Int.natAbs_mul,Int.natAbs_ofNat,show (2:Int).natAbs=2 by decide] using h
    have h₂ : (K-1)*x.natAbs+2*K*y.natAbs ≤ (1+K)*((4*t+1)*P)+2*(1+K)*(2*P) := by
      apply Nat.add_le_add
      · exact Nat.mul_le_mul (by omega) ih
      · exact Nat.mul_le_mul (by omega) (unmarked_bound K t hk)
    have h₃ : (1+K)*((4*t+1)*P)+2*(1+K)*(2*P) = (4*(t+1)+1)*(1+K)^(t+1) := by
      rw [Nat.pow_succ]
      change (1+K)*((4*t+1)*P)+2*(1+K)*(2*P) = (4*(t+1)+1)*(P*(1+K))
      calc
        _ = (1+K)*((4*t+1)*P+4*P) := by
          rw [Nat.mul_add (1+K) ((4*t+1)*P) (4*P)]
          have h : 2*(1+K)*(2*P)=(1+K)*(4*P) := by
            simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
          rw [h]
        _ = (1+K)*((4*t+1+4)*P) := by rw [Nat.add_mul (4*t+1) 4 P]
        _ = (4*(t+1)+1)*(P*(1+K)) := by
          rw [show 4*t+1+4=4*(t+1)+1 by omega]
          ac_rfl
    change (((K:Int)-1)*x+2*(K:Int)*y).natAbs≤_
    exact Nat.le_trans h₁ (Nat.le_trans h₂ (Nat.le_of_eq h₃))

/-- Integer form of Pr[success] ≤ (4t+1)^2 / (K+1), with
no floating-point quantities and no asymptotic approximation. -/
theorem unique_success_bound (K t : Nat) (hk : 0<K) :
    (1+K)*numerator 1 K t ≤ (4*t+1)^2*denominator 1 K t := by
  have h := Nat.pow_le_pow_left (marked_bound K t hk) 2
  have hden : denominator 1 K t=(1+K)*((1+K)^t)^2 := by
    unfold denominator
    rw [show 2*t+1=t+t+1 by omega,Nat.pow_succ,Nat.pow_add,Nat.pow_two]
    ac_rfl
  rw [hden]
  unfold numerator
  rw [Nat.one_mul]
  have h' := Nat.mul_le_mul_left (1+K) h
  simpa only [Nat.pow_two,Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm] using h'


/-- The clean target undergoes Z after marking, and marking is undone.
The sign depends on the actual three-CNF verifier, not on a supplied
witness or a chosen solution index. -/
def zSign (b : Bool) : Int := if b then -1 else 1
theorem clean_phase (f : Formula) (bs : BitString) :
    Reversible.mark f (Reversible.mark f (bs,false))=(bs,false) ∧
    zSign (Reversible.mark f (bs,false)).2 = zSign (verifyBits f bs) := by
  refine ⟨Reversible.mark_involutive f _,?_⟩
  cases h : verifyBits f bs <;> simp [Reversible.mark,h,zSign]

/-- A concrete constructive instance of coherent amplification:
one round produces a satisfying assignment with probability one
whenever exactly one quarter of the basis assignments satisfy. -/
theorem quarter_density_full_success (M : Nat) :
    numerator M (3*M) 1 = denominator M (3*M) 1 := by
  have hb : (amplitudes (Int.ofNat M) (Int.ofNat (3*M)) 1).2 = 0 := by
    simp only [amplitudes,step,Int.ofNat_eq_coe,Int.ofNat_mul]
    omega
  have h := norm_natural M (3*M) 1
  unfold numerator
  simp only [Int.ofNat_eq_coe,Int.ofNat_mul] at h hb ⊢
  rw [hb] at h
  simpa using h

def countModels (f : Formula) : Nat :=
  count (evalMask f) (List.range (2^f.width))
def countUnmarked (f : Formula) : Nat := 2^f.width-countModels f

theorem unique_formula_counts (n : Nat) :
    countModels (zeroFormula n)=1 ∧ countUnmarked (zeroFormula n)=2^n-1 := by
  unfold countModels countUnmarked
  change count (evalMask (zeroFormula n)) (List.range (2^n))=1 ∧ 2^n-count (evalMask (zeroFormula n)) (List.range (2^n))=2^n-1
  rw [zero_formula_count]
  exact ⟨rfl,rfl⟩


/-- Exact phase-and-diffusion semantics on the finite assignment domain.
The unnormalized reflection scales each output by the domain size. -/
def phaseVector (f : Formula) (a b : Int) (z : Nat) : Int :=
  if evalMask f z then -a else b

theorem sector_sum {α : Type} (p : α→Bool) (xs : List α) (a b : Int) :
    ((xs.map fun z=>if p z then -a else b).sum) =
      (Int.ofNat (count (fun z=> !p z) xs))*b-(Int.ofNat (count p xs))*a := by
  induction xs with
  | nil => simp [count]
  | cons z zs ih =>
    cases hp : p z <;>
      simp [hp,count,ih,Int.ofNat_eq_coe,Int.ofNat_add,Int.add_mul,Int.mul_add] <;> omega

theorem phase_total (f : Formula) (a b : Int) :
    ((List.range (2^f.width)).map (phaseVector f a b)).sum =
      (Int.ofNat (countUnmarked f))*b-(Int.ofNat (countModels f))*a := by
  let xs := List.range (2^f.width)
  have h := complementary_counts (evalMask f) xs
  have hc : count (fun z=> !evalMask f z) xs=countUnmarked f := by
    unfold countUnmarked countModels
    simp only [xs,List.length_range] at h
    change count (fun z=> !evalMask f z) xs=2^f.width-count (evalMask f) xs
    simp only [xs]
    omega
  unfold phaseVector countModels
  rw [sector_sum]
  change (Int.ofNat (count (fun z=> !evalMask f z) xs))*b-_ = _
  rw [hc]

theorem formula_sectors (f : Formula) (a b : Int) (z : Nat) :
    let M := Int.ofNat (countModels f)
    let K := Int.ofNat (countUnmarked f)
    let p := step M K (a,b)
    2*((List.range (2^f.width)).map (phaseVector f a b)).sum -
      (Int.ofNat (2^f.width))*phaseVector f a b z =
      if evalMask f z then p.1 else p.2 := by
  dsimp only
  rw [phase_total,phase_reflection]
  have hc := complementary_counts (evalMask f) (List.range (2^f.width))
  have hn : countModels f+countUnmarked f=2^f.width := by
    unfold countUnmarked countModels
    simp only [List.length_range] at hc
    omega
  have hi := congrArg Int.ofNat hn
  simp only [Int.ofNat_eq_coe,Int.ofNat_add] at hi
  simp only [Int.ofNat_eq_coe,←hi]
  cases h : evalMask f z <;> simp [phaseVector,h,Int.mul_neg,Int.sub_eq_add_neg]

def iteration (f : Formula) (v : Nat→Int) (z : Nat) : Int :=
  let phased := fun y=>if evalMask f y then -v y else v y
  2*((List.range (2^f.width)).map phased).sum -
    (Int.ofNat (2^f.width))*phased z

def fullState (f : Formula) : Nat → Nat → Int
  | 0 => fun _=>1
  | t+1 => iteration f (fullState f t)

theorem iteration_on_sectors (f : Formula) (a b : Int) (z : Nat) :
    iteration f (fun y=>if evalMask f y then a else b) z =
      let p := step (Int.ofNat (countModels f)) (Int.ofNat (countUnmarked f)) (a,b)
      if evalMask f z then p.1 else p.2 := by
  have he : (fun y=>if evalMask f y then -(if evalMask f y then a else b)
      else (if evalMask f y then a else b))=phaseVector f a b := by
    funext y
    cases h : evalMask f y <;> simp [phaseVector,h]
  unfold iteration
  dsimp only
  rw [he]
  have h := formula_sectors f a b z
  dsimp only at h
  cases hz : evalMask f z <;> simpa [phaseVector,hz] using h

/-- The sector recurrence equals the full, formula-dependent iteration
on every basis state at every round. -/
theorem all_rounds (f : Formula) (t : Nat) :
    fullState f t = fun z =>
      let p := amplitudes (Int.ofNat (countModels f)) (Int.ofNat (countUnmarked f)) t
      if evalMask f z then p.1 else p.2 := by
  induction t with
  | zero =>
    funext z
    simp [fullState,amplitudes]
  | succ t ih =>
    funext z
    rw [fullState,ih]
    exact iteration_on_sectors f _ _ z

theorem marked_weight (f : Formula) (t : Nat) :
    ((List.range (2^f.width)).map fun z=>
      if evalMask f z then (fullState f t z)*(fullState f t z) else 0).sum =
      Int.ofNat (numerator (countModels f) (countUnmarked f) t) := by
  rw [all_rounds]
  let p := amplitudes (Int.ofNat (countModels f)) (Int.ofNat (countUnmarked f)) t
  have he : (fun z=>if evalMask f z then (if evalMask f z then p.1 else p.2)*
      (if evalMask f z then p.1 else p.2) else 0) =
      (fun z=>if evalMask f z then -(-(p.1*p.1)) else 0) := by
    funext z
    cases h : evalMask f z <;> simp [h]
  change ((List.range (2^f.width)).map _).sum = _
  rw [he,sector_sum]
  unfold numerator
  change _=Int.ofNat (countModels f*p.1.natAbs^2)
  simp only [Int.ofNat_eq_coe,Int.mul_zero,Int.zero_sub,Int.mul_neg,Int.neg_neg,
    Int.ofNat_mul,Nat.pow_two,Int.mul_assoc]
  rw [←Int.ofNat_mul,Int.natAbs_mul_self]
  rfl

#print axioms iteration_on_sectors
#print axioms all_rounds
#print axioms marked_weight
#print axioms sector_sum
#print axioms phase_total
#print axioms formula_sectors

/-- Explicit finite bound for any polynomial q, using the already proved
encoding-size diagonal for the unique-solution CNF family. -/
theorem polynomial_unique_gap (p : Polynomial) :
    ∃ n : Nat, 0<n ∧ p.at (encodeFormula (zeroFormula n)).length < 2^n := by
  let d := p.exponent+p.coefficient
  let n := 2^(4*d+10)
  let L := (encodeFormula (zeroFormula n)).length
  have hk : (L+1)^d<2^n := zero_formula_power_gap d
  have hn : 0<n := Nat.pow_pos (by decide)
  have hL : 1≤L := Nat.le_trans hn (encoding_width_bound (zeroFormula n))
  have hnat : ∀ a : Nat,a≤2^a := by
    intro a
    induction a with
    | zero => decide
    | succ a ih =>
      rw [Nat.pow_succ]
      have hpos : 0<2^a := Nat.pow_pos (by decide)
      omega
  have hcoef : p.coefficient≤(L+1)^p.coefficient :=
    Nat.le_trans (hnat _) (Nat.pow_le_pow_left (by omega : 2≤L+1) _)
  have hmajor := Nat.mul_le_mul_right ((L+1)^p.exponent) hcoef
  rw [←Nat.pow_add,Nat.add_comm p.coefficient p.exponent] at hmajor
  exact ⟨n,hn,Nat.lt_of_le_of_lt hmajor hk⟩

/-- No polynomial number of rounds of *this* uniform-state iterate
guarantees inverse-polynomial mass on every satisfiable formula.
This statement does not quantify over other quantum algorithms. -/
theorem polynomial_round_gap (q p : Polynomial) :
    ∃ n : Nat, 0<n ∧ Satisfiable (zeroFormula n) ∧
      ∀ t : Nat, t≤p.at (encodeFormula (zeroFormula n)).length →
        q.at (encodeFormula (zeroFormula n)).length *
          numerator 1 (2^n-1) t < denominator 1 (2^n-1) t := by
  let c : Polynomial := ⟨25,0,by decide⟩
  let maj := (q.mul (p.mul p)).mul c
  obtain ⟨n,hn,hgap⟩ := polynomial_unique_gap maj
  let L := (encodeFormula (zeroFormula n)).length
  let K := 2^n-1
  have hN : 1+K=2^n := by
    have hp : 0<2^n := Nat.pow_pos (by decide)
    omega
  have hK : 0<K := by
    have hh : 2^1≤2^n := Nat.pow_le_pow_right (by decide) hn
    change 2≤2^n at hh
    omega
  refine ⟨n,hn,zero_formula_sat n,?_⟩
  intro t ht
  change q.at L*numerator 1 K t < denominator 1 K t
  have hp : 0<p.at L := polynomial_positive p L
  change t≤p.at L at ht
  have ht5 : 4*t+1≤5*p.at L := by omega
  have hb := Nat.mul_le_mul_left (q.at L) (Nat.pow_le_pow_left ht5 2)
  have hmaj : maj.at L=q.at L*(5*p.at L)^2 := by
    unfold maj
    rw [polynomial_mul,polynomial_mul,polynomial_mul]
    have hc : c.at L=25 := by simp [c,Polynomial.at]
    rw [hc,Nat.pow_two]
    simp only [Nat.mul_assoc,Nat.mul_comm,Nat.mul_left_comm]
    simp only [←Nat.mul_assoc]
  rw [←hmaj] at hb
  have hlt : q.at L*(4*t+1)^2 < 1+K := by
    rw [hN]; exact Nat.lt_of_le_of_lt hb hgap
  have hd : 0<denominator 1 K t := Nat.pow_pos (by omega)
  have hu := Nat.mul_le_mul_left (q.at L) (unique_success_bound K t hK)
  have hstrict := Nat.mul_lt_mul_of_pos_right hlt hd
  have htrans := Nat.lt_of_le_of_lt hu (by
    simpa only [Nat.mul_assoc] using hstrict)
  have hprod : q.at L*((1+K)*numerator 1 K t) = (q.at L*numerator 1 K t)*(1+K) := by ac_rfl
  rw [hprod,Nat.mul_comm (1+K) (denominator 1 K t)] at htrans
  exact Nat.lt_of_not_ge (fun hn => Nat.not_lt_of_ge (Nat.mul_le_mul_right (1+K) hn) htrans)

theorem formula_round_gap (q p : Polynomial) :
    ∃ f : Formula, Satisfiable f ∧ ∀ t : Nat,
      t≤p.at (encodeFormula f).length →
        q.at (encodeFormula f).length * numerator (countModels f) (countUnmarked f) t <
          denominator (countModels f) (countUnmarked f) t := by
  obtain ⟨n,_,hs,h⟩ := polynomial_round_gap q p
  refine ⟨zeroFormula n,hs,?_⟩
  intro t ht
  rw [(unique_formula_counts n).1,(unique_formula_counts n).2]
  exact h t ht

theorem quarter_formula_full_success (f : Formula)
    (h : countUnmarked f=3*countModels f) :
    numerator (countModels f) (countUnmarked f) 1 =
      denominator (countModels f) (countUnmarked f) 1 := by
  rw [h]
  exact quarter_density_full_success _

theorem final_conditioned_consequence :
    (∀ f : Formula, ∀ bs : BitString,
      Reversible.mark f (Reversible.mark f (bs,false))=(bs,false) ∧
      zSign (Reversible.mark f (bs,false)).2=zSign (verifyBits f bs)) ∧
    (∀ f : Formula, ∀ t : Nat,
      ((List.range (2^f.width)).map fun z=>
        if evalMask f z then (fullState f t z)*(fullState f t z) else 0).sum =
          Int.ofNat (numerator (countModels f) (countUnmarked f) t)) ∧
    (∀ f : Formula, countUnmarked f=3*countModels f →
      numerator (countModels f) (countUnmarked f) 1 =
        denominator (countModels f) (countUnmarked f) 1) ∧
    (UniformCookLevin → UniformMeasuredCompilation → Hpoly →
      ∀ L : Language, NP L ∨ coNP L → BQP L) :=
  ⟨clean_phase,marked_weight,quarter_formula_full_success,Hpoly_implies_NP_union_coNP_subset_BQP⟩

#print axioms clean_phase
#print axioms quarter_density_full_success
#print axioms unique_formula_counts
#print axioms polynomial_unique_gap
#print axioms polynomial_round_gap
#print axioms formula_round_gap
#print axioms quarter_formula_full_success
#print axioms final_conditioned_consequence
#print axioms unmarked_bound
#print axioms marked_bound
#print axioms unique_success_bound

#print axioms phase_reflection
#print axioms step_norm
#print axioms exact_norm
#print axioms norm_natural
#print axioms success_at_most_one
end OracleAmplification
end AXIOM.Hpoly
