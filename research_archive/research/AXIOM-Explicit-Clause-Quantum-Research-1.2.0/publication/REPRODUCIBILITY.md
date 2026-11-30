# Reproduce independently
Use Linux x86-64 with Lean 4.19.0, CaDiCaL 2.1.2 or 2.1.3, C11 compiler, Python 3 and POSIX tools. Obtain compatible external tools yourself. The preserved HIL experiment requires CPU RDSEED. No installer or verifier distribution is included.

From the extracted release root:
1. Inspect the current manuscript and the superseded-note warning. Do not work from the old conjecture.
2. Compare SHA256 checksums with RELEASE_SHA256SUMS.txt.
3. For the historical native and formal pipeline, set LEAN and CADICAL to the full paths and invoke archived_research/AXIOM-Quantum-SAT-Research-1.0.0/REPRODUCE.sh with a new external output directory. This compiles original proof sources and native binaries and tests them, without overwriting the archival tree.
4. For the extension, from formal_extension run Lean 4.19.0 with LEAN_PATH set to that directory, compile AXIOM/ClausePhases.lean to AXIOM/ClausePhases.olean and run Audit.lean in a disposable copy. Inspect each declaration and axiom receipt.
5. Run reference_circuit/source/exact_gate_reference.py with a new directory argument. It runs exact cyclotomic tests and writes the exact numerator vectors and denominators.
6. Repeat the native HIL replay if supported, using verification/replay_hil.py in the archived checkpoint and a new output directory. Use the actual original witness-checking logic, and retain UNKNOWN as a distinct outcome.
7. For each independently generated UNSAT LRAT, run compatible CakeLPR against its original DIMACS; require the explicit VERIFIED UNSAT verdict. Do not rely solely on process exit status.
8. To investigate OQ-2, add proposed uniform schedules under a new versioned extension. The refutation and theorem scope are not runtime conditions.

No script is required to extract the release. The existing reproduction scripts are scientific source artifacts, not archive-joining scripts.
