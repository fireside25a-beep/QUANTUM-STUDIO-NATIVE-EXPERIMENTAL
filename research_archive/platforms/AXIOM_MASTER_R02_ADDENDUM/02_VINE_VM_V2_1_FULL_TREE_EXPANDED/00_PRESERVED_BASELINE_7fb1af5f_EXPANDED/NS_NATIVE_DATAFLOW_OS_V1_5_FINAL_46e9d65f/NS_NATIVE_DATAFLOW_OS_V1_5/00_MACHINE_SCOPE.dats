machine DATS-M1
substrate abstract-ternary-crystal

purpose
  construct a physical-machine specification whose semantic signals are
  negative neutral positive and whose data unit is a coupled crystal triad.

forbid
  bit
  byte
  binary-word
  register-file
  program-counter
  existing-isa
  host-language
  bootstrap

carrier-boundary
  external-fpga-adapter-only
  adapter-does-not-define-dats

commit-rule
  every transition emits result explanation integrity
  every conflict remains visible
  no undefined state is coerced into neutral
