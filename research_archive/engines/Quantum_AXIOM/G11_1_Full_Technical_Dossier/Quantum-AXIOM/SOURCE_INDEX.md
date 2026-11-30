# Quantum AXIOM G11 full source index

This is the complete *current G11* software engine volume. The folder names below
are functional parts of the same project, not separate example-only downloads.
The signed engine has been moved as a whole into `engine/`; no byte inside it
was edited. The separate older BF13 project archive is not bundled. Six
unchanged closed-routine reference source/header files, their license, notice
and provenance remain inside `engine/tests/reference/closed_routine/` because
the G11 compatibility tests use them.

| Path | What is actually present |
|---|---|
| `engine/native/selfhost/` | ANF64 compiler source, independent bootstrap constructor, encoded compiler seed, native stage 0–3 executables, build script |
| `engine/native/seed/` | Assembly emitter, bit-seed encoding, compiler seed image, native genesis and closed-routine images |
| `engine/native/machine/` | Quantum core, machine and history reverser ANF64 sources, native x86-64 outputs, machine ABI header |
| `engine/native/dense/` | Dense Q30 non-Clifford profile, compiler/executor/inspector/seed tools, SDK and compiled packets |
| `engine/native/clifford/` | Clifford compiler, native images and machine source |
| `engine/examples/` | Clifford32, dense, machine and state source programs |
| `engine/tests/` | Native, oracle, regression, fault, platform, lineage and algorithm checks; minimal licensed reference subset |
| `engine/evidence/` | Raw suite logs, machine traces, retained forward/reversed journals, seed generations, rebuild receipts and acceptance JSON |
| `engine/docs/` | Language, machine/state ABI, generated source diagrams, disassembly and scientific scope |
| `engine/security/` | Signed source inventory, public key, Ed25519 signature and verification scripts |
| `tooling/` | Outer package builder, extraction tests, portable inventory and publishing preflight |
| `visuals/` | GitHub README SVG source and rendered panels |
| `docs/` | Operating and distribution guides and release notes |
| `docs/technical/` | Source linked figures, 3D glTF architecture model, LaTeX manuscript, printable PDF, command reference and qualification evidence map |
| `downloads/` | Generated runnable app ZIP, complete project ZIP, checksums and delivery report; ignored by Git |

Use the complete source ZIP in `downloads/` for editable sources and the whole
project; the Linux app ZIP intentionally contains a smaller runnable selection.
The top-level source tree is independently available and includes every file
in the complete ZIP before its three package-verification additions.

The source compiles and tests on Linux x86-64. The machine implements digital
quantum-state representations; physical coherent qubits are not established.
The full prior BF13 trained/live checkpoint is not present or claimed.
