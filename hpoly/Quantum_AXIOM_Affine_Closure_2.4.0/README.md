# Quantum AXIOM Affine Closure Study 2.4.0

This is a standalone executable supplement to Quantum AXIOM Research 2.3.
The primary publication is **Coherent Preparation of Affine Systems and a
Conditioned Consequence**, with its mathematical proofs and precise experimental scope.

## Scientific position

For a consistent binary affine system of rank r on n variables, the uniform
Clifford preparation has exactly 2^(n-r) satisfying strings in its support.
Inconsistency is certified by a row combination with zero coefficients and odd RHS.
The six prescribed experimental cases are closed. The conditional complexity
theorem is proved; its premise concerning general 3-CNF remains open.

## Full replay

Use Linux x86-64, Python 3.10+, Lean 4.19.0 with its matching standard library,
and Matplotlib for plots. The native generators, checker, ANF compiler,
tableau, CaDiCaL 2.1.2, CakeLPR and their required non-system C++ libraries are
supplied. The Lean installation is an external prerequisite, not duplicated
in this supplement. CaDiCaL and CakeLPR are precompiled third-party verifier
artifacts; the original AXIOM generator and tableau source are included.

From the extracted project directory:

    sha256sum -c SHA256SUMS.txt
    python3 run_pipeline.py --workdir ../affine-replay --lean /absolute/path/to/lean

To exercise the optional source build of both original generators and the
native affine checker, add --lld /absolute/path/to/ld.lld (LLVM 19.1 shared
library and GNU as/ld required). The ANF tableau rebuild is always run.
The runner copies the pristine release to a new workspace, executes in
sequence, checks the Lean certificates and compares canonical outputs against
the archived data. Wall-clock samples are allowed to vary. Run with Python
assertions enabled (never python -O). --skip-figures skips only the optional
plot regeneration. The replay receipt identifies exactly which checks were run.

## Native source rebuild

modules/rebuild_native.py recompiles the original baseline and optimized LLVM
IR and assembles the original checker. In this study, each rebuilt executable
produced the same relevant output on all six inputs. The rebuilt ELF files
were not byte-identical to the preserved files; the preserved measured executables
remain unchanged. The ANF tableau rebuild is byte-identical to its preserved executable.
The source rebuild is isolated in temporary directories so no release artifacts
are overwritten.

The MISA and affine target-specific assembly, objects and linked ELF kernels
are included. AArch64 and RISC-V compilation is not physical hardware qualification.
No physical quantum device or exhaustive historical-function qualification is claimed.

## Data and proof conventions

- evidence/module1: raw 101-pair timing samples and exact packet identity.
- evidence/module2: six exact input systems, no-auxiliary DIMACS CNFs,
  complete rank/kernel/provenance certificates, emitted records, verified
  models or LRAT proofs, and all 90 replay measurements.
- evidence/module3: derived exact counts, conditional statement and replay receipt.
- formal: finite Lean certificate sources and compiled objects, original
  semantic lemmas, axiom audits, no sorry or native_decide in these proofs.
- source: original implementation sources, target objects and third-party notices.
- bin: actual native executables used during the study.
- docs: final typeset article, source and data-derived tables.
- figures: reproducible measured-data visualizations.

Row indices and coordinate arrays in certificates are zero-based; DIMACS literals
are one-based. The deterministic JSON is serialized with sorted keys and compact
separators. The timings are separate from canonical identity. For SAT cases
the native readout is a deterministic parity record; the ideal coherent support
is proved symbolically and is not a claim of exhaustive quantum sampling.

The work intentionally does not assert a general 3-SAT algorithm, P=NP,
NP contained in BQP without the stated premise, or a QMA result.
