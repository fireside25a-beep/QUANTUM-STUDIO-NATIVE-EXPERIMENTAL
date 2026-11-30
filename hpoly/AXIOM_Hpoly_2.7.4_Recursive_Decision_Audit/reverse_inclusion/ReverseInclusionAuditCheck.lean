import ReverseInclusionAudit
open AXIOM.Hpoly AXIOM.Hpoly.ReverseInclusionAudit
set_option maxRecDepth 100000
set_option maxHeartbeats 0

def gateSet : List Gate :=
  (List.range 3).map Gate.x ++ (List.range 3).map Gate.h ++
  (List.range 3).flatMap (fun i => ((List.range 3).filter (· != i)).map (Gate.cx i)) ++
  (List.range 3).flatMap (fun i => (List.range 3).flatMap (fun j =>
    ((List.range 3).filter (fun t => i != j && i != t && j != t)).map (Gate.ccx i j)))

def words : Nat → List (List Gate)
  | 0 => [[]]
  | n+1 => gateSet.flatMap (fun g => (words n).map (g :: ·))

#eval do
  let mut circuits := 0
  let mut amplitudes := 0
  let mut masses := 0
  for n in List.range 4 do
    for gs in words n do
      let c : Circuit := ⟨3,gs,[0]⟩
      if !c.valid then throw (IO.userError "invalid generated circuit")
      for z in List.range 8 do
        if evalBack gs.reverse z != c.amplitude z then
          throw (IO.userError "amplitude mismatch")
        amplitudes := amplitudes+1
      for b in [false,true] do
        if acceptedMass c b != count (acceptBit b) c.tickets then
          throw (IO.userError "mass mismatch")
        masses := masses+1
      if c.tickets.length != 2^c.hCount then
        throw (IO.userError "normalization mismatch")
      circuits := circuits+1
  IO.println s!"PASS circuits={circuits} exact signed amplitudes={amplitudes} acceptance masses={masses}"
  for n in [0,4,8,12,16,20,24,32,64,128,256] do
    let c := uniformCircuit n
    if leaves c.gates.reverse != 2^n then
      throw (IO.userError "recursion leaf-count mismatch")
    IO.println s!"H={n}|literal-recursion-leaves={leaves c.gates.reverse}"
