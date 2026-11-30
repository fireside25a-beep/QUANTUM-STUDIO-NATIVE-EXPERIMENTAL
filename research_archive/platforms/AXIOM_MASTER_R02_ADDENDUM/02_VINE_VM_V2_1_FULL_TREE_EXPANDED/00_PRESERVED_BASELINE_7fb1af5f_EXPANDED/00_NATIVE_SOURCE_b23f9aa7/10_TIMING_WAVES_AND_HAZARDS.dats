phase 10 DATS-TIMING-WAVE

clock
  time is ordered wave-index
  wave-index is semantic observation
  no wall-clock value is a machine operand

wave-scheduler
  collect eligible action-crystals
  reject undeclared reads
  reject undeclared writes
  partition by disjoint write-region
  require commutation-proof for shared reads
  order equal candidates by incidence relation
  publish complete wave or named conflict

hazard
  read-after-write requires successor wave
  write-after-read requires successor wave
  write-after-write requires disjointness or proof
  boundary crossing emits boundary-event
  unresolved dependency remains unresolved

forward-propagation
  seed declared frontier
  inspect local dependency closure
  advance only complete closure
  emit one frontier witness per advance
  stop at boundary, conflict, or unresolved dependency

timing-invariant
  identical predecessor and action crystals produce identical wave order
  no action observes a partial wave
  no conflict is hidden by scheduling

failure
  result boundary or conflicting or unresolved
  never invent a neutral timing value
