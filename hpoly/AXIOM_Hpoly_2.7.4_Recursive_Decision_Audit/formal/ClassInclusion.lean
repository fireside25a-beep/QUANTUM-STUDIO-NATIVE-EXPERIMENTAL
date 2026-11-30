import RecursiveConnection
namespace AXIOM.Hpoly
set_option maxRecDepth 4000
set_option maxHeartbeats 1000000
namespace ClassicalInQuantum

/-- P in the existing deterministic finite-table transducer model:
    the machine halts and emits exactly the decision bit, in polynomial
    transition count. No quantum-language assumption is present. -/
def P (L : Language) : Prop :=
  ∃ b : BitString → Bool, PolyComputed (fun x=>[b x]) ∧
    ∀ x, L x ↔ b x=true

/-- Two fixed real-gate circuits, differing only in the direction
    of a CNOT. Both have the same 18-bit native encoding. -/
def decisionCircuit (b : Bool) : Circuit :=
  ⟨2,[Gate.x 0,if b then Gate.cx 0 1 else Gate.cx 1 0],[1]⟩

theorem decision_tickets (b : Bool) :
    (decisionCircuit b).tickets=[[b]] := by cases b <;> decide
theorem decision_valid (b : Bool) :
    (decisionCircuit b).valid=true := by cases b <;> decide
theorem decision_normalized (b : Bool) :
    (decisionCircuit b).normalized := by
  unfold Circuit.normalized
  cases b <;> decide
theorem decision_size (b : Bool) :
    (decisionCircuit b).size=5 := by cases b <;> decide
theorem decision_encoding_length (b : Bool) :
    (decisionCircuit b).encode.length=18 := by cases b <;> decide

/-- A literal, finite-state compiler. States 0..35 emit one of the two
    fixed circuit packets; original machine states are shifted by 36.
    On the first decision bit, the compiler can stop the simulation:
    a valid P decider emits exactly one bit over its whole run. -/
def base (b : Bool) : Nat := if b then 18 else 0
def stageRule (b : Bool) (i : Nat) (a : Symbol) : Rule :=
  ⟨base b+i,a,a,.stay,if i+1<18 then some (base b+i+1) else none,
    (decisionCircuit b).encode[i]?⟩
def stages : List Rule :=
  [false,true].flatMap (fun b=>(List.range 18).flatMap (fun i=>
    [Symbol.blank,Symbol.zero,Symbol.one].map (stageRule b i)))
def convert (r : Rule) : Rule :=
  ⟨r.sourceState+36,r.read,r.write,r.move,
    match r.emit with
    | none => r.next.map (·+36)
    | some b => some (base b),none⟩
def compiler (m : Machine) : Machine :=
  ⟨m.start+36,stages++m.rules.map convert⟩
def embed (c : Config) : Config :=
  {c with state:=c.state.map (·+36),outputRev:=[]}

theorem stage_range (r : Rule) (h : r∈stages) : r.sourceState<36 := by
  unfold stages at h
  obtain ⟨b,_,h⟩ := List.mem_flatMap.mp h
  obtain ⟨i,hi,h⟩ := List.mem_flatMap.mp h
  obtain ⟨a,_,rfl⟩ := List.mem_map.mp h
  have hi' := List.mem_range.mp hi
  cases b <;> simp [stageRule,base] <;> omega

theorem stage_find_none (s : Nat) (a : Symbol) :
    stages.find? (fun r=>r.sourceState==s+36 && r.read==a)=none := by
  apply List.find?_eq_none.mpr
  intro r hr
  have hl := stage_range r hr
  simp only [Bool.and_eq_true,beq_iff_eq]
  omega

theorem compiler_lookup (m : Machine) (s : Nat) (a : Symbol) :
    (compiler m).rules.find? (fun r=>r.sourceState==s+36 && r.read==a) =
      (m.rules.find? (fun r=>r.sourceState==s && r.read==a)).map convert := by
  unfold compiler
  rw [List.find?_append,stage_find_none,List.find?_map]
  simp [Function.comp_def,convert]

theorem embed_initial (m : Machine) (x : BitString) :
    initial (compiler m) x=embed (initial m x) := rfl

theorem halted_step (m : Machine) (c : Config) (h : c.state=none) :
    step m c=c := by simp [step,h]

theorem halted_run (m : Machine) (c : Config) (h : c.state=none) (t : Nat) :
    run m t c=c := by
  induction t with
  | zero => rfl
  | succ t ih => simp [run,halted_step m c h,ih]

theorem run_add (m : Machine) (a b : Nat) (c : Config) :
    run m (a+b) c=run m b (run m a c) := by
  induction a generalizing c with
  | zero => simp [run]
  | succ a ih => rw [Nat.succ_add,run,run,ih]

theorem find_unique {α : Type} (xs : List α) (p : α→Bool) (r : α)
    (hm : r∈xs) (ho : p r=true)
    (hu : ∀ x∈xs, p x=true → x=r) : xs.find? p=some r := by
  induction xs with
  | nil => simp at hm
  | cons x xs ih =>
    cases hx : p x with
    | false =>
      have hne : r≠x := by intro he; subst x; rw [ho] at hx; contradiction
      have hx' : r∈xs := by simpa [hne] using hm
      simpa [List.find?_cons,hx] using ih hx' (fun y hy h => hu y (by simp [hy]) h)
    | true =>
      have h := hu x (by simp) hx
      simp [List.find?_cons,h,ho]

theorem stage_index_unique (b c : Bool) (i j : Nat) (hi : i<18) (hj : j<18)
    (h : base b+i=base c+j) : b=c ∧ i=j := by
  cases b <;> cases c <;> simp [base] at * <;> omega

theorem stage_lookup (m : Machine) (b : Bool) (i : Nat) (hi : i<18) (a : Symbol) :
    (compiler m).rules.find? (fun r=>r.sourceState==base b+i && r.read==a) =
      some (stageRule b i a) := by
  have h : stages.find? (fun r=>r.sourceState==base b+i && r.read==a) = some (stageRule b i a) := by
    apply find_unique
    · unfold stages
      apply List.mem_flatMap.mpr
      refine ⟨b,by cases b <;> simp,?_⟩
      apply List.mem_flatMap.mpr
      refine ⟨i,List.mem_range.mpr hi,?_⟩
      apply List.mem_map.mpr
      exact ⟨a,by cases a <;> simp,rfl⟩
    · simp [stageRule]
    · intro u hu he
      unfold stages at hu
      obtain ⟨c,_,hu⟩ := List.mem_flatMap.mp hu
      obtain ⟨j,hj,hu⟩ := List.mem_flatMap.mp hu
      obtain ⟨d,_,rfl⟩ := List.mem_map.mp hu
      simp only [stageRule,Bool.and_eq_true,beq_iff_eq] at he
      obtain ⟨he1,he2⟩ := he
      obtain ⟨rfl,rfl⟩ := stage_index_unique c b j i (List.mem_range.mp hj) hi he1
      subst d
      rfl
  unfold compiler
  rw [List.find?_append,h]
  rfl

theorem stage_prefix (m : Machine) (b : Bool) (l r : List Symbol) (a : Symbol)
    (i : Nat) (hi : i≤18) :
    run (compiler m) i ⟨some (base b),l,a,r,[]⟩ =
      ⟨if i<18 then some (base b+i) else none,
        l,a,r,((decisionCircuit b).encode.take i).reverse⟩ := by
  induction i with
  | zero => simp [run]
  | succ i ih =>
    have hlt : i<18 := by omega
    have hget : i<(decisionCircuit b).encode.length := by
      rw [decision_encoding_length]; exact hlt
    rw [run_add,ih (by omega)]
    simp only [hlt,if_true,run]
    simp only [step,stage_lookup m b i hlt a,stageRule,moveTape]
    rw [List.getElem?_eq_getElem hget,List.take_succ_eq_append_getElem hget,List.reverse_append]
    rfl

/-- The bit emitter executes exactly 18 real finite-machine steps. -/
theorem emit_packet (m : Machine) (b : Bool) (l r : List Symbol) (a : Symbol) :
    run (compiler m) 18 ⟨some (base b),l,a,r,[]⟩ =
      ⟨none,l,a,r,(decisionCircuit b).encode.reverse⟩ := by
  rw [stage_prefix m b l r a 18 (by decide)]
  simp [← decision_encoding_length b]

theorem output_step_mem (m : Machine) (c : Config) (b : Bool)
    (h : b∈c.outputRev) : b∈(step m c).outputRev := by
  unfold step
  split
  · exact h
  · split
    · exact h
    · rename_i s r he
      cases r.emit <;> simp_all

theorem output_run_mem (m : Machine) (c : Config) (b : Bool)
    (h : b∈c.outputRev) (t : Nat) : b∈(run m t c).outputRev := by
  induction t generalizing c with
  | zero => exact h
  | succ t ih => exact ih _ (output_step_mem m c b h)

/-- Simulate until the first emitted bit; since the final original
    output is the singleton [b], it must be that decision bit.
    The actual appended packet has a constant 18-transition cost. -/
theorem compile_run (m : Machine) (c : Config) (b : Bool) (t : Nat)
    (he : c.outputRev=[]) (hout : (run m t c).outputRev=[b]) :
    let d := run (compiler m) (t+18) (embed c)
    d.state=none ∧ d.outputRev=(decisionCircuit b).encode.reverse := by
  induction t generalizing c with
  | zero => simp [run,he] at hout
  | succ t ih =>
    have hnext : (run m t (step m c)).outputRev=[b] := hout
    cases hs : c.state with
    | none =>
      have hc := halted_run m c hs (t+1)
      rw [hc,he] at hout
      contradiction
    | some s =>
      cases hr : m.rules.find? (fun r=>r.sourceState==s && r.read==c.current) with
      | none =>
        have hstep : (step m c).state=none := by simp [step,hs,hr]
        have h := halted_run m (step m c) hstep t
        rw [h] at hnext
        simp [step,hs,hr,he] at hnext
      | some r =>
        cases hb : r.emit with
        | none =>
          have hstep : (step m c).outputRev=[] := by simp [step,hs,hr,hb,he]
          have hcomp : step (compiler m) (embed c)=embed (step m c) := by
            simp [step,embed,hs,compiler_lookup,hr,convert,hb,moveTape]
          have h := ih (step m c) hstep hnext
          change (run (compiler m) (t+1+18) (embed c)).state=none ∧
            (run (compiler m) (t+1+18) (embed c)).outputRev=_
          rw [show t+1+18=t+18+1 by omega,run,hcomp]
          exact h
        | some v =>
          have hmem : v∈(step m c).outputRev := by simp [step,hs,hr,hb]
          have hfinal := output_run_mem m (step m c) v hmem t
          rw [hnext] at hfinal
          have hv : v=b := by simpa using hfinal
          subst v
          let p := moveTape c r.write r.move
          have hcomp : step (compiler m) (embed c)=
              ⟨some (base b),p.1,p.2.1,p.2.2,[]⟩ := by
            simp [step,embed,hs,compiler_lookup,hr,convert,hb,p,moveTape]
          have hpacket := emit_packet m b p.1 p.2.2 p.2.1
          change (run (compiler m) (t+1+18) (embed c)).state=none ∧
            (run (compiler m) (t+1+18) (embed c)).outputRev=_
          rw [show t+1+18=18+t+1 by omega,run,hcomp,run_add,hpacket,
            halted_run _ _ rfl]
          exact ⟨rfl,rfl⟩

/-- Construct a uniform BQP generator from any P decider in the exact
    inherited finite-transducer model, including transition accounting. -/
theorem P_subset_BQP (L : Language) (hp : P L) : BQP L := by
  obtain ⟨b,⟨m,p,hm⟩,hL⟩ := hp
  let budget := p.plus ⟨18,0,by decide⟩
  have hb (x : BitString) : p.at x.length+18 ≤ budget.at x.length := by
    have h := polynomial_plus_bound p ⟨18,0,by decide⟩ x.length
    simpa [budget,Polynomial.at] using h
  let g : UniformGenerator := {
    generate := fun x=>decisionCircuit (b x)
    generationTime := budget
    circuitSize := ⟨5,0,by decide⟩
    machine := compiler m
    computed := by
      intro x
      have h := hm x
      dsimp at h
      have hout : (run m (p.at x.length) (initial m x)).outputRev=[b x] := by
        have he := congrArg List.reverse h.2
        simpa using he
      have hcompile := compile_run m (initial m x) (b x) (p.at x.length) rfl hout
      dsimp at hcompile
      rw [embed_initial] 
      let t := p.at x.length+18
      have ht : t≤budget.at x.length := hb x
      have he : budget.at x.length=t+(budget.at x.length-t) := by omega
      rw [he,run_add,halted_run _ _ hcompile.1]
      exact ⟨hcompile.1,by rw [hcompile.2,List.reverse_reverse]⟩
    valid := fun x=>decision_valid (b x)
    normalized := fun x=>decision_normalized (b x)
    size_bound := by intro x; simp [decision_size,Polynomial.at]
  }
  refine ⟨g,true,fun x=>rfl,?_⟩
  intro x
  change (L x → 2*(decisionCircuit (b x)).tickets.length ≤
      3*count (acceptBit true) (decisionCircuit (b x)).tickets) ∧
    (¬ L x → 3*count (acceptBit true) (decisionCircuit (b x)).tickets ≤
      (decisionCircuit (b x)).tickets.length)
  rw [decision_tickets]
  constructor
  · intro hx
    have he := (hL x).mp hx
    simp [he,acceptBit,count]
  · intro hx
    cases he : b x
    · simp [he,acceptBit,count]
    · exact False.elim (hx ((hL x).mpr he))

/-- In the original class model equality is exactly the reverse-inclusion
    obligation. A failure of a particular search circuit is not that obligation. -/
theorem equality_iff_reverse_inclusion :
    P=BQP ↔ ∀ L : Language, BQP L → P L := by
  constructor
  · intro h L hb
    rw [h]
    exact hb
  · intro hr
    funext L
    exact propext ⟨P_subset_BQP L,hr L⟩

theorem strict_inclusion_iff_witness :
    P≠BQP ↔ ∃ L : Language, BQP L ∧ ¬ P L := by
  classical
  constructor
  · intro hn
    apply Classical.byContradiction
    intro h
    apply hn
    apply equality_iff_reverse_inclusion.mpr
    intro L hb
    apply Classical.byContradiction
    intro hp
    exact h ⟨L,hb,hp⟩
  · rintro ⟨L,hb,hp⟩ he
    exact hp (equality_iff_reverse_inclusion.mp he L hb)

theorem unconditional_inclusion_and_route_gap :
    (∀ L : Language, P L → BQP L) ∧
    (∀ runs q : Polynomial, ∃ f : Formula, Satisfiable f ∧
      ∀ k ≤ runs.at (encodeFormula f).length,
        q.at (encodeFormula f).length *
          count (acceptAny (acceptBit true))
            (trials (NativeOracle.markedCircuit f).tickets k) <
          (trials (NativeOracle.markedCircuit f).tickets k).length) :=
  ⟨P_subset_BQP,recursive_marked_gap⟩

#print axioms equality_iff_reverse_inclusion
#print axioms strict_inclusion_iff_witness
#print axioms unconditional_inclusion_and_route_gap
#print axioms decision_tickets
#print axioms emit_packet
#print axioms compile_run
#print axioms P_subset_BQP
end ClassicalInQuantum
end AXIOM.Hpoly
