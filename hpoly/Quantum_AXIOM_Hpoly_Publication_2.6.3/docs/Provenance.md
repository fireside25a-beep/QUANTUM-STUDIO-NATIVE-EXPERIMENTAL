# Provenance and reconstruction

The original archive named Quantum_AXIOM_Hpoly_2.6.1.zip was not retrievable; the historical digest recorded in the conversation was d8627b9e573712395fc03318e7f7750d5915fbf53b97866a44fda6584ec7239a. This volume is a reconstruction, not that archive's original bytes.

The ANF64 program and native executable were regenerated using the original compiler. Their digests match the historical values:

- Native ANF source: 68344d0881b1bbf27f301eabe1c58d0465be7725e579d60e6412182ceb778173
- Native ANF executable: 3312534eef72ded8ef743b42aabe8f2e829ea6b2714f8091b2fac36742b484e5

The dependencies were recovered from the affine 2.4.0 and nonaffine 2.5.0 release volumes and the R3 native tree. The original separator-specific 2.6 extension was not recoverable. The reconstructed general small-case qualification uses the actual 2.5 frontier algorithm and three newly regenerated deterministic random cases (seed 40261). Runtime measurements, outputs, and formal proofs of the supplement are generated in this session. There is no assertion of identical historical test datasets beyond the restored cases and matching hashes. Optional LLVM kernels were rebuilt with LLVM 19; they are not the native ANF64 primary path.

Raw measurement values are in evidence. Formal proof objects for predecessor developments are included together with their original sources. Historical proof objects and source provenance are distinct from the supplement's new verification. No independent physical hardware boot, emulator qualification, or quantum device measurement is asserted here.

ANF64 and LLVM report different timing boundaries: ANF64 includes subprocess creation and pipe transfer; LLVM measures the in-process callable reducer. Do not interpret these timings as an isolated comparison of ISA throughput. CaDiCaL timings concern a SAT decision rather than exact counting. Distinguish finite-instance count, logical width and actual physical memory usage.
