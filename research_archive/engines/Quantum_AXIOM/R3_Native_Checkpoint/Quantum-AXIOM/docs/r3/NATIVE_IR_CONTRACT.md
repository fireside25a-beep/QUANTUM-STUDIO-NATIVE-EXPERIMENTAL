# Native semantic IR compatibility contract

Revision 1, 13 November 2026. This is an implemented compatibility slice of P01/Q02. It is not the completed high-level language, effect system, theorem selector or new self-hosted compiler. The source is `native/axqir/*.anf`; `scripts/r3/build_native.sh` compiles it with the sealed native ANF64 compiler. Neither Python nor a C compiler participates in this build or normal compilation. Python supplies independent tests and an optional development source emitter, which the build never invokes.

## Interface

Run `sh scripts/r3/build_native.sh`, then `build/r3/axqirc.x86_64 < program.axqir > program.packet` on Linux x86-64. A successful compilation exits zero and writes one complete existing G11 packet. Invalid input exits 65, writes a diagnostic to stderr and emits no packet bytes. Callers must check exit status; shell redirection can create an empty file on refusal. The build publishes the compiler only after a successful native compile.

The entire input is admitted before packet output. The parser enforces bounds, exact keyword matching, target eligibility, operand types, zero reserved operands, distinct pair endpoints and machine call intervals. Runtime guest ownership, call depth, fuel and execution remain checked by the existing machine; static admission does not assert a program will terminate successfully.

## Grammar

```
AXQIR 1 MACHINE 32 fuel 0
operation A B C
...
END
```

or

```
AXQIR 1 DENSE qubits cbits seedtag
operation A B C
...
END
```

Keywords are uppercase. Fields are separated by ASCII space, tab, LF or CR. A `#` beginning a token introduces a comment to end of line. The input must end after `END`, whitespace and optional comments. Integer fields are decimal; no hexadecimal, plus sign or implicit wrapping. A and B are unsigned 64-bit integers. C is signed decimal, with negative magnitude bounded to 65535; target checks impose narrower ranges. The dense seedtag accepts the full unsigned 64-bit range. It is a supplied provenance identifier, not newly generated entropy or cryptographic proof of seed origin.

Input is bounded to 131072 bytes and tokens to 63 bytes. The machine profile admits 1–1024 operations, 32 sites and fuel 1–1024. The dense profile admits 1–4096 operations, 1–20 qubits and 1–32 classical bits. The 20-qubit profile deliberately matches the existing executable; the old packet ABI's wider encodable width is not relabeled as executable support. A later scalable representation gets a distinct version and contract.

## Operations

Each record has exactly three operands. Unused operands must be zero. Qubit indices are zero-based and checked against the target width.

| Profile | Operation | A | B | C |
|---|---|---|---|---|
| Both | H, S, SDG, X, Y, Z | Qubit | 0 | 0 |
| Both | CX | Control | Distinct target | 0 |
| Machine | HALT, ENTROPY, RETURN | 0 | 0 | 0 |
| Machine | EPHASE | Qubit | 0 | 0 |
| Machine | CALL | Guest ID 1–255 | First record | Positive record count |
| Dense | T, TDG, RESET | Qubit | 0 | 0 |
| Dense | CZ | Control | Distinct target | 0 |
| Dense | MEASURE | Qubit | Classical bit | 0 |
| Dense | IF1, IF0 | Qubit | Classical bit | Single-gate opcode 1–8 |
| Dense | RZ8 | Qubit | 0 | Signed multiple of π/4, −65535…65535 |
| Dense | BARRIER | 0 | 0 | 0 |

The conditional single-gate encoding is the existing QVU1 enumeration: H=1, X=2, Y=3, Z=4, S=5, SDG=6, T=7, TDG=8. Conditions observe the existing classical bit; they are not coherent quantum controls. RZ8 preserves the existing phase convention, including global phase behavior, rather than silently substituting a differently normalized rotation.

Machine CALL denotes the exact G11 view interval and guest ID, not a new operating-system or hardware hypervisor. All call intervals must lie inside the admitted record array without overflow. The canonical initial machine state is the existing 4096-byte zero-state tableau with X destabilizers and Z stabilizers.

## Serialization and numerical meaning

The output formats remain `AXQVM11` and `QVU1`; they are never renamed AXQ-ISA. Their field order, flags, zero fields, checksum and numerical meanings are unchanged. Whitespace, comments and equivalent decimal spellings produce identical packets. FNV checksums preserve the existing format and detect incidental changes; they do not authenticate content. This slice does not yet add an independent serialized AXQIR-S/P/R object format.

The machine runs exact stabilizer algebra and its retained software history. Dense execution preserves G11 Q30 arithmetic, measurement replay and conditional behavior. A compatibility check requires byte identity with an independently produced old packet and actual execution. Python's separate Q30 oracle checks complete per-step state hashes, output amplitudes, norm, classical bits and measurement outcomes for the bounded randomized corpus.

## Reproduction and evidence

```
sh scripts/r3/build_native.sh
python3 -B -W error tests/r3/test_native_ir.py
```

The test receipt is `evidence/r3/native_ir.json`. The tests cover every bundled dense release packet and machine seed, native history restoration, three existing ANF64 self-compilation generations, compiling the new IR compiler through each generation, a source mutation that changes compiled behavior, independently generated randomized programs, malformed inputs and capacity boundaries.

This demonstrates genuine existing ANF64 self-hosting plus a new compiler authored in that language. It does not demonstrate that the new high-level AXIOM compiler compiles itself: that is P16/Q12. Large-width native tableau execution is Q03. Neither status is promoted by this compatibility result.
