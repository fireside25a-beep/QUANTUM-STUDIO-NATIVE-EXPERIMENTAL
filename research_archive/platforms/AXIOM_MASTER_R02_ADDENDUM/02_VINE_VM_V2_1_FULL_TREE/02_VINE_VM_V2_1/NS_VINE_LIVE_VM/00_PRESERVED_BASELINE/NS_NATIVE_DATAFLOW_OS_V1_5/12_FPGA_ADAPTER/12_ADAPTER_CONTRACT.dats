phase 12 DATS-PHYSICAL-ADAPTER

boundary
  input native DATS signal rails
  input native coupled crystal relations
  output preserved DATS observation

carrier
  adapter may use three distinguishable physical levels
  adapter may use synchronous wave evaluation
  adapter may expose trace probes

prohibited
  adapter cannot define DATS semantics
  adapter cannot collapse three rails into two
  adapter cannot replace crystal incidence with addresses
  adapter cannot introduce imported instruction semantics

round-trip
  encode one finite crystal
  carry through physical boundary
  observe returned crystal
  compare all semantic rails and witness state
  result preserved or adapter-failure

testbench-obligation
  positive join
  opposed relation conflict
  invalid one-of-three input
  incomplete witness propagation
  wave ordering
  rollback visibility
  retry trace visibility
