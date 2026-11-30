# Affine completion and executable scientific direction

The native affine compiler transforms a consistent packed binary linear system into a Clifford state-preparation circuit, with one reusable check ancilla. Row-operation provenance yields an explicit independent contradiction certificate when the system is inconsistent. This is a completed theorem and experiment for affine systems, not a solution of general 3-SAT.

The production Studio controller invokes the new kernel twice: a measured cyclic affine state selects the subsequent exact phase circuit; a measured 2,048-position state derived from the repaired site controls the next spin computation. Vine remains hardware event transport only.

## Native ABI

The AXAF descriptor has four little-endian 64-bit header words: magic 0x0030333246415841, width, row count, reserved zero. Each row contains 32 coefficient words followed by a Boolean RHS word. Width 1–2,047, row count 0–128. Unused coefficient bits must be zero.

- status 0: canonical AXQS02 Clifford packet with deterministic parity readouts.
- status 20: 24-byte AXUNSAT certificate containing the selected original-row mask.
- status 65: invalid input or insufficient emission capacity; no success bytes.

The independent checker accepts the original descriptor followed by a contradiction certificate or deterministic AXQO measurement record. It returns status zero only on acceptance. It does not link the solver. A successful parity check does not alone prove a full coherent-state refinement; the scientific theorem and small-state support checks address that property separately.

## Reproduce

From the assembled research root:

```sh
./canonical_studio/bin/studio_session.x86_64
./canonical_studio/bin/studio_console.x86_64
python canonical_studio/affine/verification/verify_affine.py .
python canonical_studio/affine/verification/verify_integrated.py .
python canonical_studio/verification/qualify.py .
```

The archived evidence includes both branches and both spin modes, 295 independent tested systems, six malformed inputs and 288 targeted checker refusals. The final session uses the optimized compiler. The old binary and IR are kept only as the performance-comparison baseline, not a second runtime.

To reproduce the 609-page handbook, compile Scientific_Foundations.tex twice using LaTeX in the book directory, then run build_reference.py from the assembled root with its path argument. The source-derived appendix reflects 181 distinct canonical source units, and records their original SHA-256 values and page locations. The mathematical and empirical claims are explained in the scientific chapters, separate from the line-level references.
