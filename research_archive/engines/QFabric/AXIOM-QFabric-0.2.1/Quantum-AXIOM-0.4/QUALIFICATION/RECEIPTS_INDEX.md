# R4.6.2 qualification — source to native output

New tests:
- `VERIFY_IQFT_BINARY_NATIVE.log` + `IQFT_BINARY_NATIVE_RESULTS.json`: first complete accepted 77-case suite (62 random/basis small-state independent Fourier-oracle cases, 3 genuine 20q full-state source tests, 12 malformed-state/input rejections).
- `R4_6_2_BINARY_VERIFICATION.log`: later **interrupted re-run** while run in a consolidated timeout; do not use as PASS. The completed first run above remains an actual recorded pass.
- `VERIFY_IQFT_BINARY_WIDTHS.log` + `IQFT_BINARY_WIDTHS_RESULTS.json`: 11 additional independent actual native binary runs for widths 9 through 19.
- `R4_6_2_DUAL_NATIVE_IQFT.log` + `R4_6_2_DUAL_NATIVE_IQFT_RESULT.json`: 13 full-vector ANF64 native gate-to-FFT comparisons, 7 source-emitter/FFT executions, 4 malformed FFT packet refusals.
- `R4_6_2_20Q_GENERAL_INPUT.axib`: actual 20q two-basis entangled complex input state for binary gate IQFT, not synthetic result.
- `R4_6_2_20Q_GATE_IQFT_OUTPUT.axio`: actual native full state from gate-wise implementation.
- `R4_6_2_20Q_FFT_IQFT_OUTPUT.axiqo`: actual native full state from recovered independent FFT implementation.
- `R4_6_2_ALL_GENERATIONS.log`: four ANF64 compiler generations output the same identical binary SHA-256.
- `R4_6_2_EXISTING_IQFT_REGRESSION.log`: inherited 169 native IQFT calculations, 7 period candidate bridge tests, 27 malformed rejects.
- `R4_6_2_PLAQUETTE_REGRESSION.log`: inherited 8 actual 3,072-site tableau circuits / 16,384 ancilla measurement records / 8 invalid cases, independent syndrome/incidence comparison.
- `R4_6_2_INHERITED_FULL_REGRESSION.log`: full prior R4.5.1/G11/R4.3/R4.4 suite PASS.
- `R4_6_2_FRESH_THREE_NATIVE_BUILDS.log`: fresh original native IQFT, period bridge, and new arbitrary-state native IQFT builds.

Inherited evidence remains in `QUALIFICATION/`, `QUALIFICATION_R4_5_1_PRESERVED/`, and `WORK/Quantum-AXIOM/evidence/`. For controlling mathematical limitations see `WORK/Quantum-AXIOM/docs/r4_6_2/NATIVE_IQFT_VERTICAL_CONTRACT.md`. Source code and test scripts are all retained; Python is solely the **independent verification harness** and not the AXIOM engine.
