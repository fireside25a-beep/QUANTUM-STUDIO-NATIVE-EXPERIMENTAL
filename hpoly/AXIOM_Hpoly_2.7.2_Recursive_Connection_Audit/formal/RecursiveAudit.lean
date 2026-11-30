import RecursiveConnection
open AXIOM.Hpoly AXIOM.Hpoly.NativeOracle
set_option maxRecDepth 100000
set_option maxHeartbeats 0

-- Independent interpreter of the original emitted native gate representation.
def stepAudit (g : Gate) (z : Nat) : Nat :=
  match g with
  | .x t => z ^^^ (1 <<< t)
  | .cx a t => if z.testBit a then z ^^^ (1 <<< t) else z
  | .ccx a b t => if z.testBit a && z.testBit b then z ^^^ (1 <<< t) else z
  | .h _ => z

def sparseAudit (n : Nat) : IO Unit := do
  let f := zeroFormula n
  let c := markedCircuit f
  let gs := c.gates.drop n
  let total := 2^n
  if !c.valid || gs.any (fun g=>match g with | .h _ => true | _ => false) then
    throw (IO.userError "invalid circuit")
  let mut good := 0
  for z in List.range total do
    let out := gs.foldl (fun s g=>stepAudit g s) z
    let expected := if z==0 then z ^^^ (1 <<< (c.width-1)) else z
    if out != expected || gs.reverse.foldl (fun s g=>stepAudit g s) out != z then
      throw (IO.userError s!"bad marked circuit {n}/{z}")
    if out.testBit (c.width-1) then good := good+1
  if good != 1 then throw (IO.userError "unique mass failed")
  for k in [0,1,2,4,8,16,32] do
    let den := total^k
    let num := den-(total-1)^k
    if !(num<den && num*total≤k*den) then
      throw (IO.userError s!"bad exact recursive bound {n}/{k}")
    if n≤3 && k≤4 then
      let xs : List (List Bool) := [ [true] ] ++ List.replicate (total-1) [false]
      if count (acceptAny (acceptBit true)) (trials xs k) != num ||
         (trials xs k).length != den then
        throw (IO.userError "explicit trial cross-check failed")
    IO.println s!"RUN|{n}|{k}|{num}|{den}|PASS"
  IO.println s!"GATE|{n}|{c.width}|{gs.length}|{total}|{good}|PASS"

#eval do
  for n in List.range' 1 12 do sparseAudit n
