# Source-to-binary map (audited 21 Nov 2026)

## Existing first-party (preserved original R3/G11)

- `engine/native/selfhost/compiler.anf` + `anf_stage3.x86_64`: compiler supporting ELF code/BSS, CPUID, RDSEED, syscalls, registers and jumps.
- `engine/native/machine/quantum_machine.anf` + `quantum_machine.x86_64`: 32-site stabilizer machine with `QENTROPY` feature checking, direct RDSEED carry-flag retries, actual entropy-conditioned `QEPHASE` and canonical forward journal.
- `engine/native/machine/reverse_history.anf` + `reverse_history.x86_64`: native inverse-history, seed/state restoration and semantic state checks.
- `engine/native/dense/source/native_entropy_seed.S` + `native_q_seed`: CPUID hardware capability + getrandom + RDSEED actual carry confirmation; original 64-byte QSEED.
- `native/axqir/{parse,support,machine,dense,data}.anf` + `axqirc.x86_64`: native AXQIR compatibility compiler; DENSE register limit 20 and MACHINE32 profile.
- `engine/native/dense/source/native_q_execute.S` + `native_q_execute`: exact bounded Q30 dense quantum executor, used for independent native reversible OR predicate qualification.

## New first-party ANF64 SAT code

- `01_input.anf`: bounded DIMACS intake, 3-CNF literal and incidence records.
- `02_walksat.anf`: sparse clause-graph local search, unsatisfied bag, make/break variable flips, bounded restart algorithm.
- `03_dpll.anf`: exact unit propagation, branch stack and rollback; explicit UNKNOWN budget.
- `04_seed.anf`: optional original QSEED format flags and randomness input (not an authenticated binary format).
- `04_journal.anf`: original AXHST11 forward history reader, header bounds, exact length, payload FNV1a64, retained hardware entropy extraction.
- `04_utils.anf`: native CPUID+RDSEED carry-confirmed direct mode, PRNG and independent full-witness checks.
- `05_data.anf`: explicit state/array bounds, error codes and algorithmic counters.

Full original member-by-member SHA-256 and ANF function labels are recorded in `SOURCE_INVENTORY.json`. This module is additive; original upstream ZIPs were not rewritten.
