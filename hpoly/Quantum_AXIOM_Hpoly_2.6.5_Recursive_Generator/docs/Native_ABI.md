# Native recursive-generator ABI

The module is a freestanding ELF compiled by the existing ANF64 compiler. Input is u64 little endian [magic,n,m], followed by m triples of signed 64-bit DIMACS literals with zero padding. Width and clause count fit u32. Magic 1364346673 selects baseline; 1364346674 selects positive-unit-pruned mode. All literals must be in range, zero padding must be trailing, and the exact input length is checked. Malformed packets return exit 65 with no stdout.

The result begins [status,n,k,attempts,total_sweeps], then n marked-bit flags and n assignment bits. k is the total backdoor cardinality. Status 1 is verified SAT; status 0 is complete UNSAT traversal. Optimized mode appends one qword for free cardinality. UNSAT assignment words are zero. Arithmetic overflow, resource failure and I/O errors are failures rather than UNSAT decisions. The baseline ABI is unchanged.

The generator uses a single mapping for clauses, marks, choices, values, forced-bit flags and residual records. Fix rules precede residual rules in input order. The sweep is bounded by n+1. Every original clause is independently checked by the native stage before successful emission. Binary carry enumerates free marked bits only, with the largest index varying fastest.

Studio calls the original reversible basis and inverse replay, original tableau readouts and original AXQIR compiler/QVU executor. LLVM remains optional for the inherited affine path; the recursive generator is always ANF64. The host transports ABI data; it is not the solver.
