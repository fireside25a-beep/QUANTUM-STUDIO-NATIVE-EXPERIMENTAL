phase 11 DATS-EXECUTION-TRACE

purpose
  make every native machine transition observable without introducing a host
  instruction stream, numeric opcode, address register, or binary field.

trace-node DATS-TRACE-NODE
  field predecessor history
  field wave wave-number
  field action action-crystal
  field input input-crystal
  field output output-crystal
  field result result-class
  field explanation witness
  field integrity witness

result-class
  committed
  boundary
  conflicting
  unresolved
  rolled-back
  retried

trace-rule
  every action creates one trace-node before mutation
  every trace-node has exactly one result-class
  every committed node has an integrity witness
  every rejected node retains its input and explanation
  trace order follows wave order and local incidence order
  trace identity is structural and does not depend on wall-clock time

finite-validation
  domain DATS-SIGNAL has negative neutral positive
  domain witness has confirmed incomplete conflicting unresolved
  domain relation has compatible opposed absent
  enumerate every pair in the declared finite domains
  evaluate each operator against its totality rule
  record every result and every named failure
  missing result is a validation failure

validation-invariants
  one-of-three signal law preserved
  conflict never becomes neutral
  omission never becomes confirmation
  unresolved never commits
  rollback restores predecessor history exactly
  retry creates a new trace node and never overwrites history

trace-program
  begin trace-run
    CREATE < · | · | + > N0 empty-target
    LOOK   < · | · | + > N0 declared-observation
    CHECK  < · | · | + > N0 conservation-and-history
    SEAL   < · | · | + > N0 confirmed-transition
  end

expected-trace
  wave 0 result committed
  wave 1 result committed
  wave 2 result committed
  wave 3 result committed
  no missing explanation
  no hidden transition
