# Quantum AXIOM R4.3 — native three-qubit exact gate slice

Controlling scope: latest user directives, R2, R3, R3.1 and R4.2 preserved. General non-Clifford execution is primary. Clifford/tableau is a separate user-opt-in executor, not an automatic fallback. The new code is AXIOM ANF64, not a C/Rust/Python production implementation.

## Added to existing AXQIR2 PATH and AXQP03

No packet magic, ABI width, output layout or gate-number reassignment. The existing **32-byte record** (`opcode`, `a`, `b`, `third`) now admits two additional operations:

- `CCZ a b c` → opcode **12**, distinct qubits `a,b,c` each within the register, exact conditional phase `(-1)^(x_a x_b x_c)`.
- `CCX a b c` (Toffoli) → opcode **13**, controls `a,b`, distinct target `c`, exact reversible basis transformation `x_c := x_c XOR (x_a AND x_b)`.

All one- and two-qubit operations still require the unused third record field to be **zero**; all one-qubit operations still require `b=0`. CCZ and CCX require all three indices distinct. The source compiler checks qubit bounds and three-way uniqueness, emits the explicit third word, and preserves canonical packet checksums. The native executor independently checks the same conditions on packets, even when their checksums are correct. Invalid requests must exit with code 65 and produce no result packet.

CCZ/CCX are applied within the **same ANF64 path-sum quantum-state evolution**, preserving T/TDG, H-interference, and other gate semantics. They do not invoke tableau. The result remains **one exact requested basis amplitude** in Z[exp(iπ/4)] over sqrt(2)^H, using the unchanged 96-byte AXQR03 output and 2048-qubit / 4096-operation / 20-H / 35-million-path-work budgets. No general full state, measurement distribution, mid-program measurement, error correction, hardware quantum operation or unrestricted speedup is claimed.

## Reproduction

From `Quantum-AXIOM/` on Linux x86-64:

```sh
sh scripts/r4_3/VERIFY_R4_3.sh
```

That command verifies the signed original G11 inventory, rebuilds R3/R4 native paths from ANF64, tests them against independent oracles, recompiles both modified compiler and kernel with original G0/G1/G2/G3 ANF64 compilers, and tests CCZ/CCX through native source → packet → executor → independent full-state oracle. Test-only Python is used for independent verification, not the production compiler or runtime.

Do not claim the full original G11 *extended* script has passed unless `engine/scripts/RUN_VERIFICATION.sh` itself completes. Rebuilding G11 changes historically signed evidence files and invalidates the distributed G11 signature until the original is restored; run full rebuilding in an isolated copy. Original G11 signed engine is preserved here.
