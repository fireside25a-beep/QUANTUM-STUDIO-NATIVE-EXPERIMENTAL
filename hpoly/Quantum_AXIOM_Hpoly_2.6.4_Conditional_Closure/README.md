# Quantum AXIOM | Conditional Witness-Generator Closure

**Research addendum 2.6.4 · 30 November 2026**

This addendum provides the formal reduction, independently qualified native clause compiler and end-to-end polynomial resource theorem for the uniform polynomial witness-generator implication. It extends the existing Quantum AXIOM Studio release 2.6.3 without replacing its native ANF64, optional LLVM affine engine, or quantum execution paths.

## Mathematical result

Let $N=|x|$, let $F$ be an explicitly encoded 3-CNF, and let $L=|\operatorname{enc}(F)|$. The hypothesis is the existence of one polynomial-time uniform quantum-circuit generator $G$ and a positive polynomial $q$, such that

$$
\mathcal H_{\mathrm{poly}}:\quad
\forall F\text{ satisfiable},\quad
\Pr_{z\sim G(\operatorname{enc}F)}[V(F,z)=1]\ge \frac1{q(L)}.
$$

Here the size of each generated circuit is polynomial in $L$; $V$ is the exact, deterministic 3-CNF verifier. The generator uses a uniform deterministic finite transducer and valid H/X/CX/CCX circuits with the stated readout width. It has no SAT oracle or postselection.

The standard mathematical conditional theorem is

$$
\boxed{\mathcal H_{\mathrm{poly}}\implies
\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}}.
$$

The complete proof in the polynomial-reduction and measured-protocol definitions is kernel-checked. The original finite-tape NP and single-readout BQP definitions are retained; the exact Lean statement using them has two explicitly quantified model-translation premises. Those premises are the uniform Cook–Levin reduction and uniform measured-to-single-readout circuit compilation. They are standard mathematical model transformations, but **their complete finite-transducer implementations are not proved by this addendum**. The unrestricted existence assertion $\mathcal H_{\mathrm{poly}}$ is not proved.

See [mathematical statement and scope](docs/Conditional_Theorem.md), including the original Lean theorem signatures, complete cost, and the independently closed Horn result.

## Qualification

| Check | Observed outcome |
|---|---:|
| New named Lean theorems | **30** |
| Lean modules rebuilt from source | **16 / 16** |
| Clean kernel recheck, trust level 0 | **PASS** |
| Compiled Lean artifacts reproduced byte-for-byte | **16 / 16** |
| Native network cases | **102** |
| SAT / UNSAT | **99 / 3** |
| Exhaustive valuations, small networks | **10,702** |
| Forward/reverse native predicate valuations | **10,766** |
| Repeated native lowering packets identical | **103** |
| Independently checked UNSAT certificates | **3 / 3** |
| Malformed packets refused before emitting output | **9 / 9** |
| Large tableau qualification | **2,048** logical positions and readouts |
| Replay artifacts identical byte-for-byte | **2,033 / 2,043** |
| Remaining replay artifacts | **10**, timing fields only |

The test suite uses the original Studio controller, ANF64 compiler, native bit-lane reversible engine, tableau simulator, AXQIR compiler and QVU execution path. CaDiCaL 2.1.2 and CakeLPR are independent checks. The 2,048-position run is a basis/stabilizer execution, not dense arbitrary quantum-state simulation or a physical quantum device.

## Reproduction

Lean requires the complete **Lean 4.19.0** distribution. The formal development can be rebuilt independently of the Studio or SAT solvers.

```bash
LEAN=/path/to/lean ./tests/recheck_lean.sh
```

For native replay specify the already released Quantum AXIOM 2.6.3 directory:

```bash
BASE=/absolute/path/to/Quantum_AXIOM_Hpoly_Publication_2.6.3
./tests/rebuild_native.sh "$BASE" /tmp/tseitin-rebuilt
python3 tests/qualify.py --base "$BASE" --native /tmp/tseitin-rebuilt --output /tmp/axiom-closure-run
python3 tests/compare_replays.py evidence/native_run /tmp/axiom-closure-run /tmp/replay-report.json
```

The native adapter admits topologically ordered networks, lowers to CNF in the existing ANF64 execution path, and submits the result to the original Studio controller. Example:

```bash
python3 source/studio_tseitin.py --base "$BASE" \
  --network examples/and.json --output /tmp/axiom-and --frontier-fallback
```

The original controller retains its mathematical domain/refusal contracts. Finite tests and native reversible execution do not constitute a universal polynomial SAT generator.

## Contents

- **formal/**: all imports needed by the final development, source and compiled Lean objects.
- **native/** and **bin/**: actual ANF64 Tseitin lowering and compiled x86-64 ELF.
- **source/**: single Studio adapter; no replacement solver or alternative compiler.
- **tests/**: native/Lean compilation, independent qualification and replay comparison.
- **evidence/**: actual native packets, CNFs, proof certificates, assignments, reversible execution records, tableau/QVU traces, build and audit logs.
- **docs/**: theorem, exact numerical resource model, ABI, and qualification methods.
- **provenance/**: dependency/canonical artifact fingerprints.

For licensing, see LICENSING.md. Third-party components in the base distribution retain their original licenses.
