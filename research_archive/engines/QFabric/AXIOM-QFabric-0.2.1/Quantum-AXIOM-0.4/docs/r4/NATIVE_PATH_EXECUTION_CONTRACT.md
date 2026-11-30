# Quantum AXIOM R4 — verified bounded exact non-Clifford path

**Runtime/compiler are entirely AXIOM ANF64 native ELF for Linux x86-64.** New native source lives in `native/path_compiler/parse.anf` and `data.anf` (with existing `native/axqir/support.anf`) and `native/nonclifford_paths/core.anf` + `storage.anf`. The existing self-hosted G11 ANF64 compiler builds both; no C11, C or Rust toolchain is used. The split exact-path source produces the same native ELF as the preserved monolithic `exact_paths.anf` (same SHA-256).

## Native build and execution

```
sh scripts/r4/build_native_path.sh
build/r4/axqir_path.x86_64 < build/r4/sample.axqir > build/r4/sample.axqp
build/r4/exact_paths.x86_64 < build/r4/sample.axqp > build/r4/sample.axqr
```

Input source: `AXQIR 2 PATH nqubits target_ones_count`, then exactly that many lines `TARGET bit_index`, then zero or more three-operand instructions `H/S/SDG/CX/X/Y/Z/T/TDG/CZ/SWAP a b 0`, then `END`. Qubit indices are zero-based. Each `TARGET` marks a set bit in the requested basis state's 2048-bit bitset; duplicates and out-of-range values are refused. A zero target count means |0..0>. The compiler checks signed/unsigned decimal lexemes, operand rules, checksum capacity, resource budgets and trailing content. Exit 65 indicates invalid source and no output packet.

Exact ABI `AXQP03` input is 64-byte header (magic, v3, qubits, operation count, total length, exact-query policy=1, FNV-1a64 checksum, zero reserved), 32-byte instruction records, then ceil(qubits/64) 64-bit target words. The native executor independently validates all bounds and the entire checksum; invalid packets exit 65 without result. Hash is an integrity checksum, not an authentication signature. `AXQR03` returns a 96-byte record with four signed integer coefficients `(c0,c1,c2,c3)` for the requested amplitude:

`<target|U|0..0> = (c0 + c1*w + c2*w^2 + c3*w^3) / sqrt(2)^H`, `w=exp(i*pi/4)`.

Clifford+T, CX, CZ and SWAP are real transformations under this exact ring, not fixed answer tables. The current algorithm enumerates Hadamard branches, using only the requested amplitude and a packed basis register. **Bounded support:** n=1..2048, 0..4096 instructions, at most 20 Hadamards, and `(operations+1)*2^H <= 35,000,000`. The output is one exact computational-basis amplitude, **not** a full wavefunction, measurement distribution, mid-circuit feedback, universal efficient quantum simulation, measured physical device or unlimited entanglement. The algorithm is exponential in Hadamard count. The compiler refuses unsupported work rather than approximating or silently routing to Clifford.

The separate tableau source is in `native/optin_tableau_v2/`. It must be explicitly built with `sh scripts/r4/build_optin_tableau.sh` and selected intentionally for eligible stabilizer workloads. It is never used automatically by the path compiler, despite theorem eligibility.

## Evidence and boundaries

Run `sh scripts/r4/VERIFY_R4.sh` to rebuild native sources and run independent qualification tests. Tests use Python as an isolated oracle only; the normal compiler and executor do not use Python. The original signed G11.1 engine remains unchanged. See `evidence/r4/FINAL_QUALIFICATION_RUN.log`, `NATIVE_PATH_COMPILER_ORACLE.json`, `EXACT_PATHS_NATIVE_ORACLE.json`, `SEMANTIC_REJECTION_CORRECT_HASH.json`, `OPTIONAL_TABLEAU_ORACLE.json`, `HADAMARD_BOUND_LOCAL_TIMING.json` and `roadmap/MILESTONES.json` for audited claims. No present evidence upgrades full R2/R3 product requirements to completed status.
