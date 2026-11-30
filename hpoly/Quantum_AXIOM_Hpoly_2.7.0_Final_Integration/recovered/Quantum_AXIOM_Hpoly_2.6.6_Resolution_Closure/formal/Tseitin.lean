import ProtocolResource
namespace AXIOM.Hpoly
namespace Tseitin

/-- A topologically ordered, fan-out-permitting Boolean network. Every gate
introduces one fresh wire. The types exclude cycles and invalid operands. -/
inductive Network (n : Nat) : Nat → Type
  | inputs : Network n n
  | inv {w : Nat} : Network n w → Fin w → Network n (w+1)
  | conj {w : Nat} : Network n w → Fin w → Fin w → Network n (w+1)

def extend {w : Nat} (a : Assignment w) (b : Bool) : Assignment (w+1) :=
  Fin.lastCases b a
def restrict {w : Nat} (a : Assignment (w+1)) : Assignment w :=
  fun i => a i.castSucc
@[simp] theorem extend_old {w : Nat} (a : Assignment w) (b : Bool) (i : Fin w) :
    extend a b i.castSucc = a i := by simp [extend]
@[simp] theorem extend_new {w : Nat} (a : Assignment w) (b : Bool) :
    extend a b (Fin.last w) = b := by simp [extend]
theorem extend_restrict {w : Nat} (a : Assignment (w+1)) :
    extend (restrict a) (a (Fin.last w)) = a := by
  funext i
  refine Fin.lastCases ?_ (fun j => ?_) i
  · simp
  · simp [restrict]

def trace {n : Nat} : {w : Nat} → Network n w → Assignment n → Assignment w
  | _, .inputs, x => x
  | _, .inv c i, x => let a := trace c x; extend a (!a i)
  | _, .conj c i j, x => let a := trace c x; extend a (a i && a j)

def lit {w : Nat} (i : Fin w) (b : Bool) : Literal w := ⟨i,b⟩
def unit {w : Nat} (i : Fin w) (b : Bool) : Clause w := ⟨[lit i b],by simp⟩
def binary {w : Nat} (i j : Fin w) (b c : Bool) : Clause w :=
  ⟨[lit i b,lit j c],by simp⟩
def ternary {w : Nat} (i j k : Fin w) (b c d : Bool) : Clause w :=
  ⟨[lit i b,lit j c,lit k d],by simp⟩
def liftClause {w : Nat} (c : Clause w) : Clause (w+1) :=
  ⟨c.val.map (fun l => lit l.idx.castSucc l.positive),by simpa using c.property⟩
def invClauses {w : Nat} (i : Fin w) : List (Clause (w+1)) :=
  [binary i.castSucc (Fin.last w) true true,
   binary i.castSucc (Fin.last w) false false]
def conjClauses {w : Nat} (i j : Fin w) : List (Clause (w+1)) :=
  [binary i.castSucc (Fin.last w) true false,
   binary j.castSucc (Fin.last w) true false,
   ternary i.castSucc j.castSucc (Fin.last w) false false true]

def clauses {n : Nat} : {w : Nat} → Network n w → List (Clause w)
  | _, .inputs => []
  | _, .inv c i => (clauses c).map liftClause ++ invClauses i
  | _, .conj c i j => (clauses c).map liftClause ++ conjClauses i j

@[simp] theorem eval_lift {w : Nat} (a : Assignment (w+1)) (c : Clause w) :
    evalClause a (liftClause c) = evalClause (restrict a) c := by
  simp [evalClause, liftClause, List.any_map, Function.comp_def, lit]
  rfl

theorem inv_semantics {w : Nat} (a : Assignment (w+1)) (i : Fin w) :
    (invClauses i).all (evalClause a) = true ↔
    a (Fin.last w) = !(a i.castSucc) := by
  simp [invClauses,binary,evalClause,evalLiteral,lit]
  cases a i.castSucc <;> cases a (Fin.last w) <;> decide

theorem conj_semantics {w : Nat} (a : Assignment (w+1)) (i j : Fin w) :
    (conjClauses i j).all (evalClause a) = true ↔
    a (Fin.last w) = (a i.castSucc && a j.castSucc) := by
  simp [conjClauses,binary,ternary,evalClause,evalLiteral,lit]
  cases a i.castSucc <;> cases a j.castSucc <;> cases a (Fin.last w) <;> decide

theorem restrict_extend {w : Nat} (a : Assignment w) (b : Bool) :
    restrict (extend a b) = a := by funext i; simp [restrict]

theorem lift_all {w : Nat} (a : Assignment (w+1)) (cs : List (Clause w)) :
    (cs.map liftClause).all (evalClause a) = cs.all (evalClause (restrict a)) := by
  simp [List.all_map,Function.comp_def]

/-- All satisfying wire valuations are exactly the computed network traces.
No existential extension may bypass the computation. -/
theorem trace_characterization {n w : Nat} (c : Network n w) (a : Assignment w) :
    (clauses c).all (evalClause a) = true ↔ ∃ x : Assignment n, trace c x = a := by
  induction c with
  | inputs => simp [clauses,trace]
  | inv c i ih =>
    simp only [clauses,List.all_append,Bool.and_eq_true,lift_all,inv_semantics]
    constructor
    · rintro ⟨hc,hi⟩
      obtain ⟨x,hx⟩ := (ih (restrict a)).1 hc
      refine ⟨x,?_⟩
      change extend (trace c x) (!(trace c x i)) = a
      rw [hx]
      change extend (restrict a) (!(a i.castSucc)) = a
      rw [← hi]
      exact extend_restrict a
    · rintro ⟨x,rfl⟩
      simp only [trace,restrict_extend,extend_old,extend_new]
      exact ⟨(ih (trace c x)).2 ⟨x,rfl⟩,True.intro⟩
  | conj c i j ih =>
    simp only [clauses,List.all_append,Bool.and_eq_true,lift_all,conj_semantics]
    constructor
    · rintro ⟨hc,hi⟩
      obtain ⟨x,hx⟩ := (ih (restrict a)).1 hc
      refine ⟨x,?_⟩
      change extend (trace c x) (trace c x i && trace c x j) = a
      rw [hx]
      change extend (restrict a) (a i.castSucc && a j.castSucc) = a
      rw [← hi]
      exact extend_restrict a
    · rintro ⟨x,rfl⟩
      simp only [trace,restrict_extend,extend_old,extend_new]
      exact ⟨(ih (trace c x)).2 ⟨x,rfl⟩,True.intro⟩

def reduce {n w : Nat} (c : Network n w) (out : Fin w) : Formula :=
  ⟨w,clauses c ++ [unit out true]⟩

theorem reduction_correct {n w : Nat} (c : Network n w) (out : Fin w) :
    Satisfiable (reduce c out) ↔ ∃ x : Assignment n, trace c x out = true := by
  constructor
  · rintro ⟨a,ha⟩
    change ((clauses c ++ [unit out true]).all (evalClause a)) = true at ha
    simp only [List.all_append,Bool.and_eq_true] at ha
    obtain ⟨x,hx⟩ := (trace_characterization c a).1 ha.1
    refine ⟨x,?_⟩
    rw [hx]
    simpa [unit,evalClause,evalLiteral,lit] using ha.2
  · rintro ⟨x,hx⟩
    refine ⟨trace c x,?_⟩
    change ((clauses c ++ [unit out true]).all (evalClause (trace c x))) = true
    simp only [List.all_append,Bool.and_eq_true]
    exact ⟨(trace_characterization c _).2 ⟨x,rfl⟩,by simpa [unit,evalClause,evalLiteral,lit] using hx⟩

def gateCount {n : Nat} : {w : Nat} → Network n w → Nat
  | _, .inputs => 0
  | _, .inv c _ => gateCount c + 1
  | _, .conj c _ _ => gateCount c + 1

theorem wire_count {n w : Nat} (c : Network n w) : w = n+gateCount c := by
  induction c <;> simp [gateCount, *] <;> omega
theorem clause_count {n w : Nat} (c : Network n w) :
    (clauses c).length ≤ 3*gateCount c := by
  induction c with
  | inputs => simp [clauses,gateCount]
  | inv c i ih => simp [clauses,invClauses,gateCount]; omega
  | conj c i j ih => simp [clauses,conjClauses,gateCount]; omega
theorem reduction_size {n w : Nat} (c : Network n w) (out : Fin w) :
    (reduce c out).clauses.length ≤ 3*gateCount c+1 := by
  have h := clause_count c
  simp [reduce]; omega

#print axioms trace_characterization
#print axioms reduction_correct
#print axioms reduction_size
end Tseitin
end AXIOM.Hpoly
