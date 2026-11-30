crystal DATS-CRYSTAL
  lattice state-lattice
  lattice relation-lattice
  lattice witness-lattice
  incidence triad-coupling
  boundary explicit-shell
  orientation right-handed-x-y-z

neighbourhood N0
  self

neighbourhood N6
  x-negative x-positive
  y-negative y-positive
  z-negative z-positive

neighbourhood N18
  N6
  xy-edge xz-edge yz-edge

neighbourhood N26
  N18
  all-corner-incidences

irreducible-test
  preserve state-lattice relation-lattice
  remove witness-lattice
  require two distinct valid histories
  require equal visible state and relation projection
  result non-reconstructible

boundary
  outward-transition emits boundary-event
  wraparound forbidden
  silent-zero forbidden
  mirror-forbidden-unless-declared
