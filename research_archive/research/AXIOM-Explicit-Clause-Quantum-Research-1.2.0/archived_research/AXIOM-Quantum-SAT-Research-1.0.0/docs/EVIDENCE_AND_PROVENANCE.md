# Evidence, verification and provenance

## Independent layers
1. Lean kernel-checks actual theorem terms in formal/AXIOM/*.lean. The
   complete #print axioms output is evidence/lean.log. Standard Lean
   axioms reported by Lean are propext, Quot.sound, Classical.choice
   and the trusted Lean.ofReduceBool mechanism used by bitvector
   reflection. There are no project-defined axioms, sorry, or admit.
   The 26 checked mathematical statements are *components*, not a
   full mechanization of quantum complexity theory or of the ANF compiler.
2. Original ANF64 compiler emits QVB, and original native Q30 executor
   returns actual integer real/imaginary coefficients. The phase suite
   exercises single-solution SAT, UNSAT, ordinary overlapping clauses,
   repeated literals and an all-satisfying control (global phase).
3. Independent C11 direct integer Walsh sums and Python integer Walsh
   butterfly independently calculate the entire ideal data-register
   vector from the original DIMACS. Both compare each coefficient and
   auxiliary-register leakage; no circuit generator result is trusted.
   They enumerate only these tiny verification fixtures (n≤9), not a
   native search algorithm. They use Q30 tolerances rather than claim
   bit-identical real-number unitarity.
4. CaDiCaL 2.1.2 solves the tiny fixtures independently. SAT models are
   checked against every input clause. UNSAT proof files are textual
   LRAT, and the separate small checker validates positive RUP hints
   through explicit unit propagation until the empty clause. Unsupported
   RAT/negative hints are refused. This is a scoped proof checker, not a
   replacement for a general LRAT implementation.
5. Deliberately corrupt a coefficient and a final proof hint; both
   must be rejected. These are negative verification controls.
6. Original GF(2) adapter generates certificates and SAT witnesses on
   200 archived randomized XOR instances and two large Tseitin cases.
   The independent checker reconstructs each XOR block from the actual
   3-CNF clauses and checks selected rows or every witness clause.
7. Native compilation byte identity: compile original SAT3 from seven
   ANF units, compile R3 AXQIR five native units, separately rebuild
   QFabric ANF64-Q compiler and tableau executable. Re-execute the
   2,048-site tableau program, comparing all output except RDTSC.
8. Original HIL journal evidence independently checks full native state
   reversal and 2,048-bit SAT witness, and correctly records UNKNOWN on
   a critical bounded-search input. The HIL path is CPU RDSEED entropy
   and ANF64 machine history, not external physical qubit hardware.

## Original source provenance
- R3-original: extracted from Quantum-AXIOM-R3-NATIVE-CHECKPOINT-20261113.zip.
- AXIOM-SAT3-HIL and CAELUM-AXIOM-XOR: complete retained working source,
  binaries, inputs and results of respective folders 02 and 03 from
  ALL_NATIVE_3SAT_RUNS_BINARIES_LOGS_20261124.zip. Omitted original nested
  archival wrappers and Python bytecode caches; original manifests retained.
- QFabric 0.2.1 source-profile: exact relevant source-tree files of the
  0.2.1 split SOURCE-RUNS-EVIDENCE archive, including native compiler,
  runtime, exact gates, measurement, tableau, storage, native binaries,
  build scripts, and the source dependencies needed for the 2,048-site
  native replay. Does not claim the full raw-vector archive, current 0.3.4,
  HyperTP R0.2, or PolyCell R1.0/R1.1 are included.
- historical_qfabric_R01-R13: complete recovered R01 and R03–R13 evidence corpus from the stated
  original evidence archive, including raw logs, compiled packets,
  notes and results. R02 remains missing from that collection.
- prior_rerun: preserved actual earlier execution output from this
  workspace, not a new benchmark inferred from metadata.
- ORIGINAL_ARCHIVE_IDENTITIES.json records SHA-256 of each exact
  source container accessed. SHA256SUMS.txt hashes the complete new tree.
  Legacy historical reports may refer to other original archives and
  previous environments; they are not evidence of fresh reruns here.

## Reproduction limitations
Prebuilt binaries require Linux x86-64, compatible glibc and, for HIL,
CPU RDSEED support. Ideal gate resource results are mathematical, not
physical hardware throughput/chip power claims. Q30 simulation is dense
and finite-precision. The QFabric 2,048 logical-site tableau qualification
is a separate Clifford-profile experiment. No current physical quantum
hardware has been measured. No external network source was used in this
round; standard known mathematical techniques are not claimed as new
discoveries.
