# CAELUM × Quantum AXIOM — EXACT 3-SAT mathematics and HIL native research

**21 Nov 2026 · Read `proof/RESEARCH_REPORT.md` first.**

The principal scientific goal remains an unconditional P-versus-NP proof for *all*
3-CNF instances. **This release does not claim that goal is reached.**
It provides an actual complete polynomial-time SAT/UNSAT solver with proof
receipts for **recognized 3-XOR encoded 3-CNF**, original native CAELUM ABI 1.3
energy/phase-law calculations, exact local QUBO and symmetry mathematics,
and the original AXIOM G11/R3 HIL/QVM executable chain with reversibility receipts.

## Primary entrypoint (no Python solver in execution)

On supported Linux x86-64 with RDSEED, from the extracted directory:

```
sh RUN_HIL_CAELUM_AXIOM_SAT.sh cases/tseitin_v1364.cnf MY_NEW_RUN
sh RUN_HIL_CAELUM_AXIOM_SAT.sh cases/tseitin_sat_v1364.cnf MY_NEW_SAT_RUN
sh RUN_HIL_CAELUM_AXIOM_SAT.sh cases/symmetric_n20.cnf MY_NEW_GENERAL_RUN --exact
```

Outputs include `qvm_program.seed`, actual QVM hardware `QENTROPY` journal,
reversed and double-reversed journals, eligibility route, and either native
CAELUM GF2 proof/witness or fallback native AXIOM SAT3 logs. The script
refuses to overwrite a preexisting output folder.

A recognized XOR3 formula has a proven polynomial-time complete SAT/UNSAT
branch (`bin/caelum_xor3_solver`); arbitrary non-XOR 3-CNF falls back to
bounded `bin/axiom_sat3.x86_64` and can correctly return UNKNOWN.
Returned EXIT status recorded in `status.txt` is 10 SAT / 20 UNSAT / 0 UNKNOWN.

## What is present

- `src/`: native C11 proof adapter, GF2 eliminator with provenance, full
  first-party DIMACS generator and independent verifier, 200 random structural tests.
- `bin/`: new ELF binaries + original unchanged ANF64 and QVM binaries +
  original CAELUM 0.4.1 compiled scientific library.
- `include/`: original CAELUM public C headers.
- `proof/`: mathematical propositions, exact symbolic identities checker.
- `cases/`: explicit 3-CNF SAT/UNSAT and adversarial files for n up to 2046,
  plus all 200 independently checkable randomized tests.
- `results/`: saved actual SAT models, UNSAT proof rows, native QVM HIL journals.
- `logs/`: fresh native timings, independent results, original AXIOM fallback,
  negative tests, and the original failed build warning.
- `original_archives/`: full available AXIOM G11/R3 source archives,
  previous SAT3 native HIL release, CAELUM 0.4.0 source distribution,
  staged 0.4.1 hotfix patch and published 0.4.1 Linux application.
- `MANIFEST.json` and `SHA256SUMS.txt`: full independent integrity inventory.

## Recompile research native C components (scratch-only)

```
cc -std=c11 -O2 -Wall -Wextra -Werror -Iinclude \
    src/caelum_3sat_math.c bin/libcaelum_port.so.0.4.1 \
    -Wl,-rpath,'$ORIGIN' -lm -o bin/caelum_3sat_math_REBUILT
cc -std=c11 -O2 -Wall -Wextra -Werror -Iinclude \
    src/caelum_xor3_solver.c bin/libcaelum_port.so.0.4.1 \
    -Wl,-rpath,'$ORIGIN' -lm -o bin/caelum_xor3_solver_REBUILT
```

Do not modify archived originals. The new solver is C11 x86-64 native and
uses the actual CAELUM library, **not an ANF64 self-hosted solver**. The QVM,
seed and general SAT fallback retain the real native AXIOM ANF64 binaries.
The more recent full PolyCell/HyperTP 2048-qubit native source volume was
not accessible in this session and is NOT claimed to be embedded here.
