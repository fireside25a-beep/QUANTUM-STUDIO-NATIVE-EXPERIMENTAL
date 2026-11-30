# Explicit source-reading and engineering scope

Actual available source inspected before implementation:

- CAELUM source ZIP `src/science.c` validation, `cp_law_discover`,
  `cp_law_predict`, `cp_random_init`, polynomial monomials and basis;
  public `include/caelum_science.h`, `include/caelum_port.h`, `src/engine.c`;
  original `docs/SCIENCE.md` and original 0.4.1 hotfix README.
- AXIOM G11 `engine/native/machine/quantum_machine.anf` including the
  `cpuid`/`rdseed`-gated `qentropy` routine, original ANF64 selfhosting
  compiler binaries and the reversible-history executable.
- Last session AXIOM SAT3 `new_source/02_walksat.anf`, `03_dpll.anf`,
  CPU-seeded QVM HIL runner, source README and native execution receipts.
- Native QVU1 previously verified 16/16 reversible two-clause OR predicate.

The FULL available source distributions are archived without modification.
This audit is scoped to functions related to the mathematics, entropy,
compilation and execution under test; unrelated hundreds of assets or
renderers were NOT independently reviewed line-by-line. No GitHub push.
