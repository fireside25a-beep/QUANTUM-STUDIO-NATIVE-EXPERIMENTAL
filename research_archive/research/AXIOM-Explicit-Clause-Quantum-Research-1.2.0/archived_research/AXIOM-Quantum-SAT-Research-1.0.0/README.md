# AXIOM Quantum SAT Research 1.0.0

**Open research release — 28 November 2026**  
Prepared for Alexandru Moraru · Quantum AXIOM / QFabric / CAELUM × AXIOM.

## Scope

Can the native AXIOM research architecture suggest a provably uniform
quantum polynomial-time decision procedure for classical 3-CNF formulas?
This package is a reproducible open checkpoint, **not a proof of
NP ⊆ BQP, coNP ⊆ BQP, P=NP, or a separation of these classes**.

We establish an exact reversible phase-oracle construction, a complete
polynomial algorithm for a restricted affine/XOR family, a rigorous affine
projection obstruction, and an exact probability law for a specific phase
readout. The general explicit-structure quantum decision problem is open.

## Read first
1. [Mathematical monograph](mathematics/RESEARCH_MONOGRAPH.md): statements,
   proofs, input model, resource bounds, and precise limitations.
2. [Open obligations](mathematics/OPEN_OBLIGATIONS.md): falsifiable research
   goals and independent review checklist.
3. [Evidence and provenance](docs/EVIDENCE_AND_PROVENANCE.md): verification
   architecture, measurements, original source boundaries, and reproducibility.

## What is included

| Directory | Content |
|---|---|
| mathematics | Proofs, partial results, open obligations |
| formal | Four Lean modules, source, compiled .olean, axiom audit, check script |
| src | New reversible counter oracle circuit generator (offline Python development only) |
| engines/R3-original | Original complete recovered R3 checkpoint tree, byte-preserved |
| engines/AXIOM-SAT3-HIL | First-party ANF64 SAT3 modules, native binaries, tests and evidence |
| engines/CAELUM-AXIOM-XOR | Original hybrid C11 GF(2) adapter, sources, real CAELUM library, native AXIOM HIL binaries, proofs, all historical cases |
| engines/QFabric-0.2.1-source-profile | Recovered source and native binaries for the 2,048-site tableau and exact-state profiles; not the full raw-vector release |
| research | Recovered complete R01/R03–R13 QFabric evidence corpus, including raw logs and compiled packets |
| verification | Native rebuild checks, independent C and Python Walsh verifiers, RUP-only LRAT checker, GF(2) proof checker, HIL replay, residual rank inspection |
| evidence | New actual execution logs, 12 DIMACS/AXQIR/QVB circuits, native output, independent SAT proofs, negative tests, 202 parity receipts, original HIL reruns, formal audit |
| docs | Provenance, results, environment, release caveats |

The original component archives are not re-embedded as nested ZIPs. The
source-tree provenance is retained with original archive SHA-256 values
and a new complete release manifest. Some legacy manifests inside recovered
branches refer to omitted original wrapper archives; use the top-level
SHA256SUMS.txt to verify *this* release. Original sources and binaries have
not been changed; new work is in separate directories.

## Reproduce (Linux x86-64, offline)

Prerequisites: Lean **4.19.0**, CaDiCaL **2.1.2** (or a compatible version
producing supported LRAT/RUP steps), Python 3, GCC/compatible C11 compiler,
standard POSIX tools and a Linux x86-64 environment. The externally supplied
Lean and SAT-solver distributions are not bundled to avoid a very large
release. They are used only for verification, not for native AXIOM execution.

```sh
sha256sum -c SHA256SUMS.txt
LEAN=/path/to/lean CADICAL=/path/to/cadical ./REPRODUCE.sh /tmp/axiom-research-run
```

Optional CPU-entropy journal replay (requires CPUID/RDSEED support):
```sh
python3 verification/replay_hil.py /tmp/axiom-new-hil
```

Use a fresh output path, preferably outside this tree. The reproducibility
script copies formal sources to a writable destination, never rebuilds over
the original engine, verifies its manifest both before and after, and
executes the new QVB packets through the preserved native compiler/executor.
Fresh local measurements will vary. For a native packet alone, execute
`engines/AXIOM-SAT3-HIL/bin/native_q_execute evidence/native_phase/n3_unique_sat.qvb`.

## Current verification
- Lean 4.19: **4/4 modules; 26 theorem declarations audited**, no placeholders
  or project-defined proof axioms.
- Native phase circuit suite: **12/12**, independently verified by two
  different exact Walsh calculations and CaDiCaL witness/LRAT checks.
- 100 SAT + 100 UNSAT randomized XOR cases, plus two 2,046-variable cases:
  **202/202 independent certificate/model checks**.
- Native SAT3, R3 compiler and QFabric tableau compiler/executable byte
  identity; 2,048-site tableau replay matches historical binary output
  except the elapsed-cycle field.
- The full 2,048-variable planted SAT witness was checked against all 8,724
  clauses. The 200-variable critical instance returned UNKNOWN in the
  original native bounded solver. These are not polynomial-time general proofs.

## Publication
A reviewer should cite the exact release hash and the relevant proof
identifier. Public contribution is welcome, particularly a uniform
explicit-structure quantum algorithm or a falsifying counterexample.
Keep all existing engine licenses and notices. New research material is
provided to Alexandru Moraru for review; he should choose its public
licensing terms before publication. No repository has been pushed.
