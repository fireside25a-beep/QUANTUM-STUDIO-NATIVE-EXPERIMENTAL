# AXIOM R3 — Theorems, primary research, and permitted engineering conclusions

Reviewed 13 November 2026. This is a research ledger for a native compiler and its proof-oriented selector. Authors' hardware and affiliations do not make any external vendor stack a runtime dependency. All citations below are original research or source-project documentation. Findings are **not AXIOM performance measurements**. Validate experimental software versions during implementation.

## A. The theorem asked for: efficient quantum circuit execution without a supercomputer

**Gottesman–Knill theorem / efficient stabilizer simulation.** Clifford gates (e.g. H, S, CNOT), suitable stabilizer inputs and Pauli measurements admit classical simulation with polynomial resources. The usual quantum-state-vector representation is exponential in number of qubits; a stabilizer tableau is compact. This is a rigorous reason to make an AXIOM tableau execution lane central. It does not automatically cover arbitrary non-Clifford gates; this is why multiple independent execution lanes are planned.

- Scott Aaronson and Daniel Gottesman, *Improved Simulation of Stabilizer Circuits*, Physical Review A 70, 052328 (2004): https://doi.org/10.1103/PhysRevA.70.052328 . The paper explicitly describes efficient simulations of thousands of stabilizer qubits, improves tableau algorithms and defines important measurement cases.
- Simon Anders and Hans J. Briegel, *Fast simulation of stabilizer circuits using a graph-state representation*, Physical Review A 73, 022334 (2006): https://doi.org/10.1103/PhysRevA.73.022334 . Graph-state methods can be better on some stabilizer workloads; not every circuit automatically benefits.
- Craig Gidney, *Stim: a fast stabilizer circuit simulator*, Quantum 5, 497 (2021): https://quantum-journal.org/papers/q-2021-07-06-497/ . Reports a distance-100 surface-code case with ~20,000 qubits, 8 million gates and 1 million measurements analyzed in 15 s on the specified benchmark; results are specific to its model, hardware and measurement task. Motivates inverse tableau and high-throughput Pauli/measurement specialization, with an independently pinned comparison.

**The directly relevant 'no HPC' non-Clifford result.** Bravyi, Browne, Calpin, Campbell, Gosset and Howard, *Simulation of quantum circuits by low-rank stabilizer decompositions*, Quantum 3, 181 (2019): https://quantum-journal.org/papers/q-2019-09-02-181/ ; preprint https://arxiv.org/abs/1808.00128 . The authors report 40–50-qubit circuits with over 60 non-Clifford gates **without high-performance computers**. Their efficiency comes from decomposing certain states/circuits as sums of stabilizer states, not from a universal fast arbitrary-state representation. This is the priority independent near-Clifford engine after the scalable tableau.

**Earlier theory and complexity.** Sergey Bravyi and David Gosset, *Improved Classical Simulation of Quantum Circuits Dominated by Clifford Gates*, Physical Review Letters 116, 250501 (2016): https://doi.org/10.1103/PhysRevLett.116.250501 ; detailed preprint https://arxiv.org/abs/1601.07601 . Runtime is polynomial in width/Clifford gates but exponential in T-gate count, with refined bounds for specific probability/sampling tasks. A non-Clifford budget and estimated decomposition rank belong in AXQIR eligibility, not just total gate count. These papers provide *research motivation* and comparison targets; AXIOM must implement its own independent, licensed code and benchmark it.

## B. Other compression theorems and algorithms

**Entanglement rather than total width.** Guifré Vidal, *Efficient Classical Simulation of Slightly Entangled Quantum Computations*, Physical Review Letters 91, 147902 (2003): https://doi.org/10.1103/PhysRevLett.91.147902 . Complexity can scale linearly in qubit count and exponentially in the relevant amount of entanglement. For an AXIOM MPS lane, track bond dimension/cut entropy and reject a mistaken claim that a large qubit width alone proves hardness or ease. Vidal, *Efficient Simulation of One-Dimensional Quantum Many-Body Systems*, PRL 93, 040502 (2004): https://doi.org/10.1103/PhysRevLett.93.040502 , provides a practical related formulation.

**Tree topology, treewidth and contraction order.** Shi, Duan and Vidal, *Classical simulation of quantum many-body systems with a tree tensor network*, PRA 74, 022320 (2006): https://doi.org/10.1103/PhysRevA.74.022320 . For low Schmidt rank across the relevant edges, efficient simulation can follow. Markov and Shi, *Simulating Quantum Computation by Contracting Tensor Networks*, SIAM J. Computing 38 (2008): https://doi.org/10.1137/050644756 . Complexity is polynomial in circuit size times exponential in graph treewidth: selected low-treewidth circuits are efficient. The compiler must assess actual contraction width and memory and quantify conversion cost.

**Special gate families.** E. Knill, *Fermionic Linear Optics and Matchgates* (2001): https://arxiv.org/abs/quant-ph/0108033 . Restricted free-fermionic/matchgate operations have efficient classical representations. Eligibility must include topology, allowed gates and measurements; a generic CX/T circuit must not be routed here by a syntactic resemblance.

**ZX calculus and certified circuit rewrites.** Aleks Kissinger and John van de Wetering, *PyZX: Large Scale Automated Diagrammatic Reasoning*, Electronic Proceedings in Theoretical Computer Science 318 (2020): https://doi.org/10.4204/EPTCS.318.14 and https://arxiv.org/abs/1904.04735 . ZX rewriting can reduce circuits and support equality validation. AXIOM should independently implement/prove a declared subset rather than call a ZX backend implicitly; controlled and measurement-dependent rewriting need separate semantics.

**2026 noisy/local expectation propagation.** *Simulating Quantum Circuits with Arbitrary Local Noise Using Pauli Propagation*, PRX Quantum (2026): https://doi.org/10.1103/fb28-wlv2 . Proves efficient expectation estimation for *typical circuits under stated ensembles/noise conditions*, not worst-case every circuit. Separate the target observable and noise assumptions from full-state or arbitrary-distribution execution. Record truncation and approximation explicitly.

**2026 restricted noisy Clifford/magic results.** Jon Nelson, Joel Rajakumar, Dominik Hangleiter and Michael Gullans, *Polynomial-Time Classical Simulation of Noisy Quantum Circuits with Naturally Fault-Tolerant Gates*, NIST publication page dated 11 Jan 2026: https://www.nist.gov/publications/polynomial-time-classical-simulation-noisy-quantum-circuits-naturally-fault-tolerant . Applies to low-depth noisy Clifford circuits with magic inputs and defined measurement families; not a general arbitrary-unitary shortcut. It justifies a later research branch only after eligibility/evidence gates.

## C. Rules for turning papers into compiler features

Each theorem-aware backend must publish all six fields:

1. **Input class and restrictions:** source-state family, gate family, geometry, noise/measurement assumptions, dynamic feedback and permitted parameters.
2. **Output task:** samples, a specified output probability, expectation values, a reconstructed state, marginal probabilities, syndrome measurements, or journal restoration. These are not interchangeable.
3. **Numerical mode:** exact symbolic, exact finite-field, fixed-point bounded error, finite-precision floating, Monte Carlo approximation, or empirical estimator.
4. **Complexity descriptor:** qubit width N, gates G, T/magic count t, decomposition rank chi, entanglement bond D, treewidth w, Pauli support and measurement count. Give measured memory and time, not just asymptotic notation.
5. **Independent acceptance:** bounded known circuit, separate oracle code, uncertainty/error method, negative classification case and actual native-run receipt.
6. **License/provenance/novelty:** no verbatim or unreviewed adoption of external source; comparison code is pinned, separate and referenced; proposed AXIOM innovations clearly distinguished from published ideas.

A 'quantum-native' AXIOM instruction describes quantum semantics executed by specialized native mathematical kernels. This roadmap prioritizes the engineering and proof of those kernels on ordinary machines rather than building a cloud/QPU integration first.

## D. Comparative benchmark design anchored in papers

- A tableau run of 1,024+ eligible Clifford qubits **does not** demonstrate 1,024 arbitrary non-Clifford qubits. Report gateset/measurement scope.
- A small number of T gates in a large circuit is an ideal *initial* benchmark for the stabilizer decomposition lane, not a license to make all universal circuits cheap.
- A low-entanglement chain with small bond dimension is a meaningful tensor benchmark; contrast high-entanglement adversarial instances of the same width.
- An observable propagation experiment need not generate a full measurement distribution; compare matching outputs, not different computational tasks.
- Some exact algorithms may be slower on small widths than the dense reference. Include crossover sizes rather than hiding these outcomes.
- For algorithm comparisons, disclose whether pre-processing, compilation, disk I/O, repeated shots, precomputed tables, or device resources are included in the timed segment.

## E. Further primary engineering sources retained from R2

LLVM codegen: https://llvm.org/docs/CodeGenerator.html ; MLIR passes: https://mlir.llvm.org/docs/PassManagement/ ; Flang FIR and descriptors: https://flang.llvm.org/docs/HighLevelFIR.html and https://flang.llvm.org/docs/RuntimeDescriptor.html ; OpenQASM: https://openqasm.com/ ; QIR: https://github.com/qir-alliance/qir-spec ; Silq ownership/uncomputation: https://silq.ethz.ch/documentation ; CompCert: https://compcert.org/doc/ ; Alive2: https://alive2.llvm.org/ . These inform selected language/verification/interop tasks but do not impose their implementation stacks on AXIOM.

The entire R2 `RESEARCH_REFERENCES.md` is retained verbatim under `preserved/`. Its platform/Fortran/Ada/SDK/studio ambitions remain part of the project.
