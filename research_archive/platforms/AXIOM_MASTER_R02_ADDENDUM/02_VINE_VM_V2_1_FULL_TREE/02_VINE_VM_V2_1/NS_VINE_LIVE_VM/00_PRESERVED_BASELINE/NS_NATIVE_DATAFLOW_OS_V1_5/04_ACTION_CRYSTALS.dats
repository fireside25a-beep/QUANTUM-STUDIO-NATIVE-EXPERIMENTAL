action FORM
  reads N0
  writes one DATS-CELL
  proof require empty-target
  result constructed

action LINK
  reads N6
  writes relation-lattice edge
  proof require orientation and boundary legality
  result linked or conflict

action OBSERVE
  reads declared neighbourhood
  writes witness-lattice only
  result explanation-and-integrity

action JOIN
  reads two state cells
  writes one state cell
  proof state-join
  result joined-or-conflict

action PROPAGATE
  reads N6
  writes forward-frontier
  proof local-dependency-complete
  result advanced-or-boundary-event

action SPLIT
  reads one crystal
  writes two crystals
  proof witness-conservation
  result split-or-conflict

action MERGE
  reads two crystals
  writes one crystal
  proof incidence-compatible
  result merged-or-conflict

action SURR-COMPARE
  reads finite-option-graph
  writes witness-lattice
  proof canonical-order
  result less equal greater or unresolved

action VERIFY
  reads state relation witness history
  writes witness-lattice
  proof conservation-and-history
  result confirmed conflicting or unresolved

action SNAPSHOT
  reads complete-declared-region
  writes immutable-history-node
  proof region-complete
  result committed-or-unresolved

action RENDER
  reads declared-projection
  writes observation-surface
  proof projection-witness-preserving
  result visible-projection

action REJECT
  reads invalid-transition
  writes witness-lattice
  result conflicting-or-unresolved

action RECURSE
  reads unresolved-transition
  writes bounded-frontier
  proof budget-available
  result new-attempt-or-unresolved

action COMMIT
  reads confirmed-transition
  writes history-successor
  result durable-frontier
