# Quantum AXIOM Non-Affine Closure 2.5.0

Additive research supplement to the existing Quantum AXIOM 2.3 and Affine Closure 2.4 releases. Extract the ordinary ZIP into the project workspace alongside the previously extracted affine supplement. No previous archive, source, executable or result is replaced or duplicated.

The accompanying publication is **Counted Coherent Preparation Beyond Affine Systems**. The mathematical result is exact finite coherent preparation of arbitrary explicit 3-CNF, plus polynomial resource bounds under the specified reachable-frontier criterion. It is not a proof of the unrestricted polynomial-generator hypothesis or a complexity-class collapse.

## Reproduce the full study

Requirements: Linux x86-64, Python 3.10 or later with assertions enabled, GNU as/ld, Lean 4.19.0 with its matching standard library, and Matplotlib for the optional visualization. The previous 2.4 release supplies the original ANF64 compiler, affine generator, native tableau, CaDiCaL 2.1.2, CakeLPR and their dependency libraries. It also supplies the prior benchmark used in the additive hybrid experiment. No duplicate of those binaries is included in this supplement.

From the extracted supplement:

    sha256sum -c SHA256SUMS.txt
    python3 run_pipeline.py --affine-release /absolute/path/Quantum_AXIOM_Affine_Closure_2.4.0 --lean /absolute/path/to/lean --workdir /absolute/path/to/new-replay

The runner creates a new replay directory, rebuilds the native sources, executes the 299-case corpus and full coherent register program, executes the mixed 2,047-variable compatibility test, runs refusal controls, recompiles and audits the Lean propositions, and compares all canonical bytes with the delivered evidence. Timing data are intentionally not required to be identical. Matplotlib figures may be omitted with --skip-figures. Do not run Python with -O.

Native x86-64 source builds were verified byte-identical under the original ANF64 compiler and GNU binutils, when the object basename is preserved. Differences in compiler/linker versions are not evidence of semantic failure; use the provided measured binaries or reproduce with the same toolchain.

## Evidence boundary

- Universal predicate: all finite clauses of length zero through three, reversible X/CNOT/Toffoli, arbitrary output target bit, clean-work oracle contract.
- Exact graph and count: two native multiword kernels; separately validated frontier semantics, independent arbitrary precision recurrence and independent factor elimination of the original CNF.
- Coherent program: exact rational branch weights, complete logical-register layout, controlled-rotation schedule, actual reversible gate streams and inverse order. 275 small SAT register simulations return every work wire to zero. The 12 larger SAT cases use an exact symbolic support proof and native transition tests, rather than full dense-state enumeration.
- 12 UNSAT cases: independent checked LRAT proofs. Nine negative controls check invalid input and semantic corruption.
- 16 generic and 745 finite Lean checks, using ordinary kernel reduction; wide arithmetic chunks verify linked values extracted from the complete graph under an independent graph certificate check. The ideal-circuit and complexity arguments are mathematically proved in the paper, not represented as a fully formalized quantum circuit library.
- Hybrid: original affine generator/tableau re-executed, independent nine-coordinate OR preparation, exact count 343 * 2^1954, complete combined CNF and verified witness.

These are native classical computations and ideal-circuit descriptions. The new portable MISA LLVM IR is compiled into native AArch64, RISC-V and x86-64 assembly, objects and linked freestanding ELFs. These ELFs are kernel artifacts, not boot images. Only x86-64 is executed in this experiment; no ARM/RISC-V physical qualification or physical quantum device claim is made. Python is the deterministic host control plane and independent reference checking code, while the delivered frontier step, exact count, gate interpreter, transition XOR and real amplitude kernels execute as native instructions. The independent ANF64 interpreter preserves the original bounded packet ABI, while the host streams larger programs through compact per-block wire maps. A 70,000-wire, 130,003-gate test executed and reversed exactly under both native interpreters. The primary shared-library gate and count interfaces use dynamic host arrays.

## Data conventions and contents

All files in evidence/study are actual original CNFs, exact count certificates, emitted gate records, controlled-rotation plans, complete register layouts and execution results. They include the original solver stdout, actual LRAT proof files where required, and measured stage timings. Counts are decimal integer strings. Formula indices are DIMACS one-based and circuit wire positions are zero-based. A reverse circuit is represented by its exact gate list and an explicit reverse-order instruction, without storing a redundant second copy.

evidence/hybrid includes the modified native affine packet, actual native tableau output, combined original CNF, local non-affine gate program, register replay and verified result. The formal directory contains both source and compiled Lean objects plus audit inputs. The source and binary directories contain only the newly added kernels. Plots are derived from measured evidence and publication source is provided. The SHA-256 manifest covers every delivered file other than the manifest itself.

## Research scope

The finite construction terminates and is exact for any explicit 3-CNF; it does not guarantee polynomial time on unrestricted inputs. The proven bound concerns a supplied order with polynomially many reachable states (logarithmic frontier width suffices). This distinction is mathematical, not a hardware cap. No claim of P=NP, P!=NP, or NP subset BQP without the explicit uniform-generator premise is made.

## Test a new formula

Use an ordinary DIMACS 3-CNF, allowing clauses of length zero to three.

    python3 verify_formula.py input.cnf --affine-release /path/to/Quantum_AXIOM_Affine_Closure_2.4.0 --out /path/to/new-results

Optionally provide --order with a JSON permutation of the one-based declared variables.
The compiler computes exact counts and produces actual reversible gate streams and
a coherent program or an UNSAT refusal. The supplied external demonstration
has five variables, four clauses and exactly seventeen verified satisfying strings.

## Rebuild MISA ports

With the LLVM 19 shared library and the matching linker available:

    python3 modules/build_misa.py --lld /path/to/ld.lld --destination /path/to/new-port-build

The x86-64 MISA library is a second full implementation of the same kernel ABI.
The primary and alternative implementation use the same fixed study data and are
checked by an independent recurrence, factor elimination, CaDiCaL/CakeLPR and
the original ANF64 gate interpreter.
