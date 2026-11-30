# Release qualification

This table distinguishes implementation, executed evidence and open limits. A recorded PASS applies to the declared source and test environment. The machine is a digital quantum-state implementation on classical CPUs.

| Area | Recorded result | Evidence and limit |
|---|---|---|
| Compiler provenance | Three native self-compilation generations; 100 independent instruction encoding cases | `engine/evidence/native_self_hosting.json`; `native_machine_acceptance.json`; see `engine/docs/ANF64.md` |
| Machine contract | 32 virtual stabilizer qubits, 4,096-byte canonical state, bounded 32-byte records | `engine/docs/MACHINE_ABI.md`; `engine/native/machine/axiom_machine.h` |
| Nested guests | Maximum tested depth 16, one transferred bank and checked return | `engine/evidence/native_machine_acceptance.json`; no OS guest or KVM claim |
| Seed history | Twelve recorded next-seed generations and twelve complete restorations | `engine/evidence/native_machine_acceptance.json`; requires retained journals |
| Acceptance | 51 native machine programs, 728 full state comparisons, 51 inverse round trips | `engine/evidence/native_machine_acceptance.json`; counts are not speed or physical qubit metrics |
| Separate dense profile | Up to 20 virtual qubits using Q30 digital amplitudes and non-Clifford operations | `engine/docs/DENSE_PACKET_ABI.md`; not the 32-qubit stabilizer history ABI |
| Extraction | 61 byte-identical rebuilt outputs in recorded fresh extraction | `engine/evidence/standalone_extraction.json`; rerun to qualify another host |
| Host requirements | Linux x86-64; dense shipped binaries require glibc 2.41 or later; entropy examples require RDSEED | `engine/docs/DEPENDENCIES.md`; Windows and ARM64 execution untested |
| Security boundary | Checked guest instructions, views, fuel and frame ownership | `engine/security/SECURITY_MODEL.md`; arbitrary native ANF64 programs are not sandboxed |
| Science boundary | Classical representations of quantum states; no measured physical coherence or quantum speedup | `engine/docs/RELEASE_COMPLETENESS_AUDIT.md` |
| Historical lineage | Preserved minimal reference source and controlled derived state | `engine/evidence/closed_routine_lineage.json`; exact latest prior live checkpoint unestablished |
| Sanitizers | Reference sanitizer evidence preserves a host tracing blocker | `engine/evidence/closed_routine_lineage.json`; not a complete sanitizer pass |

Before a public tag, verify a clean local build and extracted packages, observe the remote verification job, and confirm that release assets correspond to that tag. This table does not certify an unobserved remote publication.
