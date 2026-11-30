surreal-node S
  left finite-option-set
  right finite-option-set
  birth finite-rank
  witness DATS-SIGNAL

valid S
  every left-option < every right-option
  options refer only to earlier canonical nodes
  option graph finite within declared rank

operation surreal-origin
  left empty
  right empty
  result canonical-zero-node

operation surreal-negate
  swap-left-right
  apply state-opp to option order
  preserve witness

operation surreal-compare
  canonicalize both option graphs
  compare by left-right separation
  result negative neutral positive or unresolved

operation surreal-add
  construct finite option graph
  canonicalize
  reject nonfinite result
  preserve predecessor witnesses

operation surreal-multiply
  construct only when finite closure proof exists
  otherwise unresolved

proper-class-boundary
  full mathematical surreal universe remains external mathematics
  DATS-M1 executes finite canonical surreal crystals only
