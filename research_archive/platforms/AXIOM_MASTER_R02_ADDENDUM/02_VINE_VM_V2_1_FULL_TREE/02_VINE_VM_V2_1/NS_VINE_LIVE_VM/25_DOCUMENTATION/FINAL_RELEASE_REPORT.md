# NS Vine Live VM v2.0 — final release report

## Promotion result

- 42 architecture areas addressed.
- 36 areas are software/reference PASS.
- 6 areas remain deliberately BOUNDED where physical FPGA timing/routing, arbitrary future migration, hardware Vulkan rendering, universal x86/Linux compatibility, physical energy measurement, or physical final-target evidence cannot be established in this software environment.
- 78/78 executable software acceptance gates pass.
- Strict GCC C11 build passes.
- Strict Clang C11 build/test passes.
- GCC `-fanalyzer` build passes.
- AddressSanitizer + UndefinedBehaviorSanitizer pass all 78 gates.
- Optimized repeat-build binaries and static library are byte-identical.
- Source/privacy audit passes.

## Repaired promotion blockers

1. Canonical-equivalent graphs are normalized before placement and live graph persistence, preventing source-array order from changing placement/snapshot/persistent state. Gate 77 proves byte-identical persisted VM state for a topologically permuted equivalent graph.
2. Recursive resource consumption checks limits before subtraction, preventing unsigned underflow from converting exhaustion into a large budget. Gate 78 exercises `UINT32_MAX`, exact exhaustion, and rejected over-consumption without state mutation.
3. Native storage now closes its file handle even when `ferror()` is already set; GCC analyzer validates the corrected cleanup path.

## Evidence boundary

This release is a live native dataflow software/reference VM with persistence, events, graph loading, Micro-Blueprint swapping, snapshots/replay, storage, capability devices, deterministic forward rendering, signed packages, placement diversification and a bounded x86 arithmetic crystallizer. It does not claim synthesized FPGA timing closure, measured hardware reconfiguration latency, physical Joules, a complete Vulkan rendering backend, or universal x86/Linux game compatibility.
