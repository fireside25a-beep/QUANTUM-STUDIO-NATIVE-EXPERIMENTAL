import ClassInclusion
open AXIOM.Hpoly AXIOM.Hpoly.ClassicalInQuantum
set_option maxRecDepth 100000
set_option maxHeartbeats 0

def symbols : List Symbol := [.blank,.zero,.one]
def bitSymbol : Symbol → Bool
  | .one => true
  | _ => false

def constMachine (b : Bool) : Machine :=
  ⟨0,symbols.map (fun a=>⟨0,a,a,.stay,none,some b⟩)⟩

def firstMachine : Machine :=
  ⟨0,symbols.map (fun a=>⟨0,a,a,.stay,none,some (bitSymbol a)⟩)⟩

def lastMachine : Machine :=
  ⟨0,[0,1].flatMap (fun s=>symbols.map (fun a=>
    match a with
    | .blank => ⟨s,a,a,.stay,none,some (s==1)⟩
    | .zero => ⟨s,a,a,.right,some 0,none⟩
    | .one => ⟨s,a,a,.right,some 1,none⟩))⟩

def earlyMachine : Machine :=
  ⟨5,(symbols.map (fun a=>⟨5,a,a,.right,some 100,some (bitSymbol a)⟩)) ++
    (symbols.map (fun a=>⟨100,a,.blank,.left,some 999,none⟩))⟩

def priorityMachine : Machine :=
  ⟨0,firstMachine.rules ++ (symbols.map (fun a=>⟨0,a,a,.stay,none,some (!(bitSymbol a))⟩))⟩

def turnaround : Machine :=
  ⟨1,(symbols.map (fun a=>⟨1,a,a,.left,some 2,none⟩)) ++
    (symbols.map (fun a=>⟨2,a,a,.right,some 3,none⟩)) ++
    (symbols.map (fun a=>⟨3,a,a,.stay,none,some (bitSymbol a)⟩))⟩

def auditMachine (name : String) (m : Machine) : IO Unit := do
  let mut tested := 0
  for n in List.range 8 do
    for x in parameters n do
      let t := x.length+6
      let c := run m t (initial m x)
      if c.state.isSome then throw (IO.userError s!"test decider failed to halt: {name}")
      match c.outputRev with
      | [b] =>
        let d := run (compiler m) (t+18) (initial (compiler m) x)
        if d.state.isSome || d.outputRev.reverse != (decisionCircuit b).encode then
          throw (IO.userError s!"compiled machine failed: {name}/{x}")
        let qc := decisionCircuit b
        if !qc.valid || qc.tickets != [[b]] || qc.encode.length != 18 then
          throw (IO.userError "quantum output mismatch")
        tested := tested+1
      | _ => throw (IO.userError s!"malformed fixture {name}")
  IO.println s!"PASS|{name}|{tested}|18-step budget overhead"

#eval do
  for (name,m) in [("constant-false",constMachine false),("constant-true",constMachine true),
                   ("first",firstMachine),("last",lastMachine),("early-output",earlyMachine),
                   ("priority",priorityMachine),("turnaround",turnaround)] do
    auditMachine name m
