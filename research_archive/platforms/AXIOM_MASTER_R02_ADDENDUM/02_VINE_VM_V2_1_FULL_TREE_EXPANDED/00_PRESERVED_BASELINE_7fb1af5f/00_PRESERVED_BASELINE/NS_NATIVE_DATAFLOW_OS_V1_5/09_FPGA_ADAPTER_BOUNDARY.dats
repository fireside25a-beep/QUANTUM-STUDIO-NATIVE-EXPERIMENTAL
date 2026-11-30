adapter DATS-TO-FPGA-BOUNDARY
  purpose physical simulation and later synthesis boundary

input
  DATS native circuit crystals

required-preservation
  negative neutral positive remain distinguishable
  one-of-three state remains observable
  conflict and omission remain distinguishable from neutral
  lattice orientation remains preserved
  wave ordering remains deterministic

permitted-later-carriers
  three-level voltage
  three-level current
  three optical intensity bands
  three magnetic states

forbidden-adapter-shortcuts
  rename-two-state-encoding-as-ternary
  drop-witness-lattice
  flatten-three-lattice-identity
  use-existing-isa-as-DATS-semantics

verification
  adapter must prove a round-trip for every finite test crystal
  any lost distinction is adapter-failure
  adapter-failure cannot alter DATS result
