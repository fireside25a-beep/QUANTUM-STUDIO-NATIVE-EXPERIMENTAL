# AXIOM R3 — Verified original source anchors

All entries below were read directly from the user-attached **G11.1 ZIP** while preparing this R3 plan. File hashes certify the bytes of these *source-archive members* only; no commands or tests were run in this planning turn. The signed release remains original and unchanged.

Full G11.1 ZIP SHA-256: `fdbac816eb306ce8e3b5b16822d963120ee3afc664911a1fcc558246227c560d`.
Original R2 plan ZIP SHA-256: `2425ef1c0533640a2a007e818297605ef3e1b1bc5e2d407362bf00c33097e52c`.

| Source-archive path | Byte count | SHA-256 |
|---|---:|---|
| `Quantum-AXIOM/README.md` | 7485 | `c9fa3ef04fbbc9379021a7a95e9fae3ee690290253c0ca6b19c6263851f632ce` |
| `Quantum-AXIOM/engine/README.md` | 6689 | `ad3befa71e99cac9ad4fcfc8708f908b032a00671596a0dfdb0247b43967762f` |
| `Quantum-AXIOM/engine/docs/ANF64.md` | 3486 | `0edadac7a7483bfe6dd096535acd11bb14375dcc823cb9cace594cb8a4ef21ab` |
| `Quantum-AXIOM/engine/docs/MACHINE_ABI.md` | 4855 | `dffb89cde0d3ab50cb358e95315dcf683e87fc07a3d7c890af4da146b617f573` |
| `Quantum-AXIOM/engine/docs/DENSE_PACKET_ABI.md` | 2706 | `850b716e370b7e41e689c191f5e8d6ca0d174f63a8ce8ad2f7a98af58e8d3b78` |
| `Quantum-AXIOM/engine/docs/ABI_QVU1_AND_CLIFFORD32.md` | 4101 | `2791ee6e3b9167c247ccae3a7831f1a10d6619ca683fdc658fe6ebc3029a10a1` |
| `Quantum-AXIOM/engine/native/selfhost/compiler.anf` | 22718 | `e455318210aea078e980e685fb9860455e5372be300b65733dd4adcce7046729` |
| `Quantum-AXIOM/engine/native/selfhost/bootstrap_anf.py` | 5922 | `e0538078d999c6703195f09428cd74074874fd4b75f14b86b9fd351fc5371f6c` |
| `Quantum-AXIOM/engine/native/selfhost/build_selfhost.py` | 3679 | `db3cfd93fff9b2bb95ba7255838d0cabd59df9cc4e1d58acd504f26dac31cdba` |
| `Quantum-AXIOM/engine/native/selfhost/anf_stage3.x86_64` | 13998 | `a7abb2690dc7d1216443a89cbbe46696566ed68629959e4facb9db0d41fb7c9f` |
| `Quantum-AXIOM/engine/native/machine/quantum_machine.anf` | 9422 | `21afba23581becef6a1ee6a1bb6ade23dd4e92e92c6094d2ad49ceeb77d44ba8` |
| `Quantum-AXIOM/engine/native/machine/quantum_core.anf` | 1437 | `c77ba256cc18c8573107312f0926b2da1c4b51adc066268aa0366b72882f703d` |
| `Quantum-AXIOM/engine/native/machine/reverse_history.anf` | 7940 | `1cdd5d848d06eb868a7ad0a84f94624b0da296c3c170e39a3a05c283df3c0f80` |
| `Quantum-AXIOM/engine/native/seed/native_seed_emitter.S` | 2572 | `453c5be63312dda9f3c8cb42063c7a14bdef8751c39aeb4a3bfcca91c04da0c7` |
| `Quantum-AXIOM/engine/native/dense/source/native_q_execute.S` | 18803 | `04fa2cd0d22c46c2bf1c9bd27a2fba0e4c5e7aaa822e06d4a157072eafbd585e` |
| `Quantum-AXIOM/engine/native/dense/source/native_q_compile.S` | 13838 | `8139fcdf17c3660e3979fdced0fc51b36b7857bb5b7c899cb37e0bc08beaa26d` |
| `Quantum-AXIOM/engine/native/dense/source/native_packet_abi.S` | 3308 | `7eb4e7bd00eacbd32a566024cdb5e8c91f86320a6ee34d9b77cd99e236ffb6c1` |
| `Quantum-AXIOM/engine/tests/native_machine_acceptance.py` | 16315 | `87c001d8d97e2baf5029064532f4f22aba3abed3f2e651ac00526fef7d8511d4` |
| `Quantum-AXIOM/engine/tests/native_dense_regression.py` | 12880 | `3f9ef206cbafffb431be0b8bf71c3d1193becb6f2c2b59c92a43ce3d97d3fead` |
| `Quantum-AXIOM/engine/tests/native_clifford_independent.py` | 9850 | `21c7f6b1b1106ff042f3cc36f45f168225d05b94344e263ae59784c28fe9e51e` |
| `Quantum-AXIOM/engine/tests/quantum_algorithms_acceptance.py` | 4480 | `a164337d4bc59673a55a04f1075f03d488edc9bb6ddf9c55f76399819cceffc1` |
| `Quantum-AXIOM/engine/tests/closed_routine_lineage.py` | 6964 | `39112c8b11307b9b2e7ec7197d746d65151f2e0642b0a0eccc713838162f1041` |

## Source-bound observations

1. `compiler.anf` is a 1,902-line editable self-hosted ANF64 program, not an imported C11 implementation. G11 release documents native compiler generations; that evidence is historical, not rerun here.
2. `quantum_machine.anf` describes actual guest admission, state and bounded execution. `quantum_core.anf` implements Pauli gate updates across rows; do not assume its fixed 32-site loops are already parameterized.
3. `reverse_history.anf` is a separate actual native source with a full retained-history contract. Heterogeneous state compression must extend it without invalidating G11 journal reversal.
4. `native_q_execute.S` contains the separate assembly-native fixed-point dense engine; avoid replacing it with a C11 computation path. Its numeric and width contract differs from the tableau.
5. `native_machine_acceptance.py`, `native_dense_regression.py` and `native_clifford_independent.py` are independent regression targets. They are not proof of a new AXQIR executor that has not been implemented.
6. `bootstrap_anf.py` remains identified in G11 as an independent stage-zero constructor, not an execution dependency for a normal issued native compiler. Full dependency removal is a future source-backed test.
7. The new R3 planner does **not** alter these files or any pre-existing worktree. The separate historical C11 experiment is excluded from the canonical proposed architecture, not silently deleted.

## Required source mapping in resumed implementation

| Planned module | First integration anchor | Test proof |
|---|---|---|
| AXQIR-S / parser | `compiler.anf` | compile/run unseen source through both G11 profiles |
| Scalable tableau | `quantum_core.anf`, `quantum_machine.anf` | exact symplectic independent oracle and width sweep |
| Entropy + branch | G11 guest runtime and QVU1 executor | replay/fresh trace and branch distribution |
| Near-Clifford | new source, independent of G11 dense | Clifford+T dense cross-check |
| MPS/tensor | new source, independent of G11 dense | bounded exact amplitudes and high-bond negative tests |
| Region dispatcher | AXQIR-P / AXQIR-R new versioned source | state transition/conversion tests |
| Self-hosting chain | `compiler.anf`, stage binaries, `native_seed_emitter.S` | full three-generation changed-source bootstrapping |
| Compressed journal | `reverse_history.anf` | byte-exact retained history and corruption refusal |
| ABI/source languages | G11 docs and future native object/linker | Fortran/Ada actual RUN receipts |
| Developer Studio | executed native trace emitter | trace-based interface; no fake visual data |

The full prior planner—including its original DEXr research/provenance identities—is preserved in `preserved/`.
