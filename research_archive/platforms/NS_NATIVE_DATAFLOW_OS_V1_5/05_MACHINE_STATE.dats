state DATS-M1-STATE
  region active-crystal
  region forward-frontier
  region committed-history
  region observation-surface
  event boundary-events
  event conflict-events

step eligibility
  action neighborhood-available
  action declaration-valid
  action witness-budget-available
  action write-neighbourhood-nonconflicting

step execute
  select maximal compatible wave
  apply all local action transitions
  verify conservation
  emit explanation
  emit integrity
  commit wave-or-emit-conflict

wave rule
  disjoint write regions may proceed together
  overlapping writes require commutation-proof
  absent proof means conflict

failure rule
  invalid transition is never converted to neutral
  unresolved transition is never promoted to confirmed
  conflict is never hidden by scheduling
