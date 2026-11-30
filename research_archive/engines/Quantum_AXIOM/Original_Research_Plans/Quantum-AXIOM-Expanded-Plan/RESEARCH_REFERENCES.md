# Primary research and documentation

Consulted 13 November 2026. These sources informed requirements. They do not certify AXIOM, establish its novelty, or automatically become project dependencies. Pin exact specification and compiler versions during implementation. Sources below are official project documentation or original research publications.

| Source | Engineering question | Applied work |
|---|---|---|
| [LLVM code generator](https://llvm.org/docs/CodeGenerator.html) | How target lowering, machine operations and native emission connect | P06 |
| [MLIR pass infrastructure](https://mlir.llvm.org/docs/PassManagement/) | How analysis state and transformation invariants are managed | P01, P04 |
| [Flang high-level Fortran IR](https://flang.llvm.org/docs/HighLevelFIR.html) | Which array/expression semantics must survive early lowering | P07 |
| [Flang runtime descriptors](https://flang.llvm.org/docs/RuntimeDescriptor.html) | Array rank, shape and interoperability representations | P06, P07 |
| [LFortran design](https://docs.lfortran.org/en/design/) | Distinction between syntax, semantic representation and code generation | P02, P07 |
| [GNU Fortran interoperability](https://gcc.gnu.org/onlinedocs/gfortran/Interoperability-with-C.html) | Actual native call and data layout rules | P07 |
| [GNU Fortran descriptors](https://gcc.gnu.org/onlinedocs/gfortran/Further-Interoperability-of-Fortran-with-C.html) | Native descriptor interfaces for advanced arrays | P07 |
| [GNAT language interfaces](https://docs.adacore.com/gnat_rm-docs/html/gnat_rm/gnat_rm/interfacing_to_other_languages.html) | Ada and Fortran/C interoperability contracts | P08 |
| [IBM transpiler stages](https://docs.quantum.ibm.com/guides/transpiler-stages) | Translation, layout, routing and scheduling responsibilities | P05 |
| [TKET compilation passes](https://docs.quantinuum.com/tket/user-guide/examples/circuit_compilation/compilation_example.html) | Pass preconditions, postconditions and target predicates | P04, P05 |
| [Guppy ownership](https://docs.quantinuum.com/guppy/language_guide/ownership.html) | Resource ownership and linear quantum values | P03 |
| [CUDA-Q compiler IRs](https://nvidia.github.io/cuda-quantum/latest/using/extending/compiler/cudaq_ir.html) | Representation of classical and quantum kernels before lowering | P01, P10 |
| [Catalyst architecture](https://docs.pennylane.ai/projects/catalyst/en/latest/dev/architecture.html) | Hybrid program compilation and differentiation | P10, P11 |
| [OpenQASM specification](https://openqasm.com/) | Interchange, dynamic control and timing semantics | P11 |
| [QIR specification](https://github.com/qir-alliance/qir-spec/blob/main/specification/README.md) | Profile-specific interoperability between compilers and targets | P11 |
| [Silq language documentation](https://silq.ethz.ch/documentation) | High-level quantum expressions and safe cleanup conditions | P03, P12 |
| [Reqomp research paper](https://quantum-journal.org/papers/q-2024-02-19-1258/) | Space-constrained uncomputation | P12 |
| [Large-scale surface-code compiler paper](https://quantum-journal.org/papers/q-2024-05-22-1354/) | Logical operation IR and fault-tolerant resource compilation | P13 |
| [IBM qubit reuse research](https://research.ibm.com/publications/caqr-a-compiler-assisted-approach-for-qubit-reuse-through-dynamic-circuit) | Dynamic measurement and resource reuse | P10, P12 |
| [IBM deterministic recurrent-pattern compilation](https://research.ibm.com/publications/deterministic-algorithms-for-compiling-quantum-circuits-with-recurrent-patterns) | Deterministic optimization of repeated circuit structure | P04, P09 |
| [CompCert development](https://compcert.org/doc/) | Semantic preservation and the scope of compiler proof | P15 |
| [Alive2 translation validator](https://alive2.llvm.org/ce/z/fAcqUv) | Per-transformation refinement checks | P15 |

## DEXr source review

Read the recovered floating and surreal fork READMEs and Unified 3.2 architecture documents, matcher declarations/implementation, scheduler declarations/implementation and vertical-plan contract. The roadmap cites exact archive-relative locations. PROVENANCE.json records the actual archive identities and selected inspected file hashes. This is a targeted source review. No fresh DEXr benchmark, all-language conformance claim, or whole-repository correctness certification is made.

The adopted principles are an original AXIOM design proposal: explicit typed boundaries, complete dependency identities, verified result reuse and a common native interface. DEXr source and binaries are not included in this planning bundle.
