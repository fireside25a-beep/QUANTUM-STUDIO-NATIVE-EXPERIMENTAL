alphabet DATS-TRI
  symbol negative  rail −
  symbol neutral   rail ·
  symbol positive  rail +

signal DATS-SIGNAL
  exactly-one-of negative neutral positive
  invalid-state conflict
  absent-state omission

triad DATS-CELL
  field state      DATS-SIGNAL
  field relation   DATS-SIGNAL
  field witness    DATS-SIGNAL
  field orientation axis-x axis-y axis-z
  field history    predecessor successor

cell-rule
  state relation witness are simultaneous
  state is not address
  relation is not value
  witness is not confidence
  neutral has local meaning declared by the operation

rail-rule
  rails are semantic three-way states
  a later device may realize rails with voltage, current, light, magnetic state,
  or another physical medium
  physical realization must preserve one-of-three observation and conflict detection
