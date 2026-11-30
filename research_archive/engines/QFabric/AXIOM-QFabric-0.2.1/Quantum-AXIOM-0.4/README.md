# Quantum AXIOM 0.4

**One native-source release · Linux x86-64 · ANF64 self-hosted execution**

Quantum AXIOM is a self-hosted native language/compiler and a collection of independently tested quantum-program execution families, scientific experiments, and developer tooling. This package unifies the prior development checkpoints into a **single product tree**, retaining their tested source and compatibility contracts without shipping duplicate full-version worktrees.

The canonical execution programs are written in **AXIOM ANF64**. C and Rust are not the new compiler/runtime substrate. Shell is used for builds, and independent Python scripts are used in qualification only. Clifford execution is **opt-in**, never silently selected by the general non-Clifford paths.

## Five native capabilities

| Capability | What actually executes | Starting point |
|---|---|---|
| **Exact Paths** | Native AXQIR2 compiler → exact Clifford+T/CCZ/CCX *requested basis amplitude*, registers up to tested 2,048 bits with bounded Hadamard expansion | `bin/quantum-path-compiler`, `bin/quantum-exact-paths` |
| **Quantum State** | Native compiler → full complex algebraic state for 1–8 qubits, measurements, resets and conditional feedback (exact explicit branch selection) | `bin/quantum-state-compiler`, `bin/quantum-state` |
| **56-qubit Hidden Shift** | ANF64 gate-packet emitter → checksummed non-Clifford packet → exact **family-qualified** hidden-shift executor, 4–56 qubits | `bin/hidden-shift-emitter`, `bin/hidden-shift-executor` |
| **SpinLiquid** | Real native 2,048-site spin-bond circuits, explicit tableau mode, two-round 1,024-plaquette ancilla measurements, record-driven renderers | `bin/spin-plaquette-emitter`, `bin/spin-plaquette-tableau` |
| **Resonance** | Native continued fractions, QVU1 measurement trace bridge, independent ANF64 gate and radix-2 inverse QFT on supplied states through 20 qubits | `bin/resonance-period`, `bin/resonance-iqft-binary`, `bin/resonance-iqft-fft` |

### Run and independently qualify

```sh
# From the extracted Quantum-AXIOM-0.4 root:
sh scripts/release/VERIFY_RELEASE.sh

# Versioned packet input/output examples already included in build/ and tests/:
bin/quantum-path-compiler < build/r4/sample.axqir > /tmp/axiom-path.axqp
bin/quantum-exact-paths < /tmp/axiom-path.axqp > /tmp/axiom-path.axqr
```

The wrapper rebuilds tested native sources, reruns all inherited suites (including the earlier 56q suite), checks the unchanged signed original engine, refreshes distributable native binaries and creates a separated results/logs inventory. Test oracles may use Python, but none of the shipped quantum executables invokes Python.

## Folder organization

- `engine/` — **unchanged, Ed25519-verified G11 machine, ANF64 bootstrap, original seeds, signed evidence and history**.
- `native/` — the single active AXIOM source tree; `hidden_shift_bent/`, `nonclifford_paths/`, `axqir/`, `optin_tableau_v2/`, and `apps/{state,spinliquid,resonance}/`.
- `bin/` — canonical named Linux-native executables, each byte-compared with its rebuilt output.
- `build/` — reproducible ANF64 combined source units, native build outputs, circuit packets and original test data; internal folder labels are historical compatibility IDs, **not separate releases**.
- `scripts/` and `tests/` — reproducible build scripts, rejection/oracle tests and full release qualification.
- `QUALIFICATION/` — reproducible raw input/output packets, measured frames and test fixtures, retained at the paths used by the original suites.
- `release/logs/` — separated execution/build/regression logs; `release/results/` — machine-readable outcomes; `release/manifests/` — file/entry checksums and native binary map.
- `docs/` — source-linked technical contracts and the one-release architectural guide.
- `CONTROLLING_PLANS/` and `roadmap/` — historical R2/R3 requirements retained as project specification and milestone ledger, not alternate program versions.
- `provenance/` — historical source pins, consolidation decisions and independent verification receipts.

See [Release tree](docs/RELEASE_TREE.md), [Execution and test evidence](docs/RELEASE_VERIFICATION.md), and [Scope and remaining work](docs/RELEASE_SCOPE.md).

## Correctness and coverage boundaries

The 56-qubit executable is an exact specialized hidden-shift *family*, not an arbitrary 56-qubit full-state engine; the exact path engine returns one amplitude under explicit cost bounds. The full-state engine is bounded to 8 qubits. The 20-qubit IQFT uses Q30 approximate arithmetic, independently compared with an FFT implementation. The SpinLiquid result includes real plaquette ancilla measurements but does not prove full Kitaev ground-state physics or non-Abelian braiding. The 38 P/Q research and product milestones are retained; this 0.4 deliverable is a verified multi-module engineering release, **not the completion of every milestone**.

The complete original G11 historical verification also passed from a disposable source copy; regenerated evidence and 49 detailed logs are under `release/results/g11_extended/` and `release/logs/g11_extended/`. Original source and signed release receipts remain unchanged. No historical archive upload, remote Git push or device execution is implied.
