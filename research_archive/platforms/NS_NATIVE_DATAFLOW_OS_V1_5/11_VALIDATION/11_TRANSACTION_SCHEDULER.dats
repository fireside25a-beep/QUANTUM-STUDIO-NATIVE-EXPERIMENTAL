phase 11 DATS-TRANSACTION-SCHEDULER

transaction DATS-TRANSACTION
  predecessor committed-history
  read-region declared-neighbourhood
  write-region declared-neighbourhood
  action action-crystal
  trace trace-node
  result result-class

wave
  choose maximal set of actions
  require pairwise disjoint writes
  or require declared commutation-proof
  order by crystal incidence
  evaluate all reads from predecessor wave
  publish one successor wave

commit
  require confirmed witness
  require conservation proof
  require no conflict
  append successor history

rollback
  require committed predecessor
  discard uncommitted writes
  preserve rejected trace-node
  preserve predecessor identity

retry
  require unresolved result
  require bounded frontier budget
  create new attempt trace-node
  never mutate prior trace-node
  exhaustion result unresolved

observation
  every transaction emits explanation
  every transaction emits integrity
  observation is not execution permission
