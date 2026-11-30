operator state-opp
  input negative  output positive
  input neutral   output neutral
  input positive  output negative

operator state-join
  negative negative -> negative
  negative neutral   -> neutral
  negative positive  -> positive
  neutral neutral   -> neutral
  neutral positive   -> positive
  positive positive  -> positive
  symmetric

operator state-meet
  negative negative -> negative
  negative neutral   -> negative
  negative positive  -> negative
  neutral neutral   -> neutral
  neutral positive   -> neutral
  positive positive  -> positive
  symmetric

operator state-balance
  negative positive -> neutral
  positive negative -> neutral
  negative neutral  -> negative
  neutral negative  -> negative
  positive neutral  -> positive
  neutral positive  -> positive
  same-state        -> same-state

operator relation-compose
  compatible -> compatible
  opposed    -> conflict
  absent     -> omission

operator witness-compose
  confirmed confirmed -> confirmed
  confirmed incomplete -> incomplete
  incomplete confirmed -> incomplete
  conflicting any -> conflicting
  unresolved any -> unresolved

law
  every operator is total or emits named failure
  no operator may call an unlisted operation
