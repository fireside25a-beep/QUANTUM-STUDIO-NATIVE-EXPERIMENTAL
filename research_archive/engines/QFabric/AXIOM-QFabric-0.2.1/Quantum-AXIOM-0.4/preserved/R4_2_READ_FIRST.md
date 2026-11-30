# Quantum AXIOM R4.2 — fully preserved bounded engineering checkpoint

Date: 2026-11-13. This volume includes the original G11.1 complete archive, user-supplied R2/R3/R3.1 planning archives and milestones, the signed original engine, all recovered R3.1/R4 working source, seeds, compilers, native executables, evidence and the independently validated R4.2 extension.

**This is NOT a claim of completing the entire R2/R3 roadmap or having physical qubit hardware.** The work is a verified native software compiler and quantum-state execution slice with precise mathematical restrictions. All P00–P19 and Q00–Q17 milestones remain tracked, not automatically completed.

Start here:
1. `CONTROLLING_PLANS/00_LATEST_USER_OVERRIDES.md` — newest user architecture directives, overriding conflicts in older plans.
2. `Quantum-AXIOM/roadmap/MASTER_PLAN.md` — unified R2/R3 plan with R4 override at top; earlier master preserved exactly under `CONTROLLING_PLANS/LATEST/`.
3. `Quantum-AXIOM/roadmap/MILESTONES.json` — full 38-item R4.2 milestone ledger with genuinely verified partial slices and pending gates.
4. `Quantum-AXIOM/docs/r4/NATIVE_PATH_EXECUTION_CONTRACT.md` — real ANF64 source, packet, output algebra, size and work-budget contracts.
5. `Quantum-AXIOM/evidence/r4/VERIFIED_ENGINEERING_MATRIX.json` and `FINAL_QUALIFICATION_RUN.log` — independent qualification results and exact scope.

**Native build, no C/Rust/Python implementation dependency:**

```
cd Quantum-AXIOM
sh scripts/r4/build_native_path.sh
build/r4/axqir_path.x86_64 < build/r4/sample.axqir > build/r4/sample.axqp
build/r4/exact_paths.x86_64 < build/r4/sample.axqp > build/r4/sample.axqr
```

Compile the separate optional stabilizer path only if explicitly selected: `sh scripts/r4/build_optin_tableau.sh`. This does NOT select it as a default runtime backend. `sh scripts/r4/VERIFY_R4.sh` reruns qualification; its test-only Python oracles are separate from the native production compiler and native executor.

Original signed engine: all 308 engine file bytes match the G11.1 input archive, and its 306-payload signed inventory verified. Native exact PATH is measured for targeted amplitudes on registers up to 2048 qubits, but the current algorithm is exponential in the number of Hadamard branches. The optional tableau engine was independently qualified to 256-qubit GHZ families. General high-level language, dynamic general non-Clifford measurement/feedback, comprehensive compilers/SDK/Studio, proof/benchmarks across all workloads and physical hardware remain pending.

This archive is a full working-source handoff, not the public signed P19/Q17 release. Its own SHA256 manifest is an integrity record, not a publisher signature. Preserve originals and receipts when continuing. No background monitoring agent is running.
