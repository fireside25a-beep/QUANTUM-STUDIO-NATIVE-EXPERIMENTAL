# VineComputing hard rules

1. Native execution is dataflow-first and carries no guest-visible PC/register/thread abstraction.
2. Native memory is fixed-capacity, capability-bound, generation-checked, bounded, scrubbed on release, and quarantined before reuse.
3. Every recursive activation may only narrow authority and budgets; recursion is bounded and cycles fail closed.
4. Graphs, packages, snapshots, placements, events, and persistent VM state are canonical or integrity-checked before acceptance.
5. Signing identity and placement diversification are separate domains. Signing keys are never placement entropy.
6. Micro-Blueprint replacement requires quiescence, version/epoch agreement, capability agreement, compatible state schema, staged preparation, and an atomic commit/abort decision.
7. Unsupported or ambiguous x86 behavior is rejected instead of approximated.
8. Host operating-system, cryptographic, display, or GPU facilities are adapters outside native guest semantics.
9. No proprietary microcode, kernels, emulator cores, driver source, FPGA IP source, or restricted assets are copied into this release.
10. No claim of universality, unhackability, zero overhead, hardware energy advantage, or physical timing is made without corresponding evidence.
