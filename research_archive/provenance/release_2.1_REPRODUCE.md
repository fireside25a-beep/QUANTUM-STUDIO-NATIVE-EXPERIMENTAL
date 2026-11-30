# Reproduction guide

Run on a compatible x86-64 Linux research host. Keep preserved sources and receipts read-only and direct new outputs to a separate work area. Commands below are for researchers, not extraction or installation helpers. The quantum computation uses the existing ANF64-Q and AXQIR native binaries; Python is used only for experiment generation, independent checking and analysis.

From the release root:
```sh
ROOT="$(pwd)"
OUT="$(mktemp -d)"
sha256sum -c SHA256SUMS.txt
python3 experiments/current/native_clause_schedules/run_qualification.py --root "$ROOT" --out "$OUT/standard" --family standard
python3 experiments/current/native_clause_schedules/run_qualification.py --root "$ROOT" --out "$OUT/chain_grid" --family chain_grid
python3 experiments/current/chain_analysis/full_alphabet.py "$OUT/ideal_alphabet"
```

Expected pass counts are 153/247 and 4,096/4,096 for the exact native and Q30 lanes. Check the emitted numerical summaries and all individual receipts. The ideal calculation has 16,384 distinct cases; its maximum interval encloses the sharp analytic bound.

## Formal components

Use Lean 4.19.0, with its complete standard library. Compile the local modules in a separate work copy. From each respective formal directory use the corresponding module path:

```sh
export LEAN_PATH=.
lean --trust=0 -o AXIOM/LocalSchedules.olean AXIOM/LocalSchedules.lean
lean --trust=0 Audit.lean
# In formal_extension:
lean --trust=0 -o AXIOM/ClausePhases.olean AXIOM/ClausePhases.lean
lean --trust=0 Audit.lean
```

The archived original formal suite provides its own CHECK procedure; the fresh trust-zero audit logs enumerate declarations and standard axioms. The published analytic proof is not asserted fully formalized.

## Certificate checking

With CaDiCaL 2.1.2 and CakeLPR available:
```sh
python3 verification/current/native_certificates/check_formulas.py --root "$ROOT" --native "$OUT/standard" --out "$OUT/certificates" --cadical "$(command -v cadical)" --cake "$(command -v cake_lpr)"
```
 SAT models are checked against literal truth; UNSAT uses independent RUP processing and CakeLPR. Negative controls must be rejected. The solver is a verifier of experiments and does not provide advice to the proposed quantum generator.

## RTL

```sh
python3 verification/current/rtl/verify_combinational.py --dats platforms/NS_NATIVE_DATAFLOW_OS_V1_5/12_FPGA_ADAPTER/dats_m1_cell.sv --axiom verification/current/rtl/axiom_clause_flag.sv --out "$OUT/rtl"
```
This is an exhaustive two-state parsed source check (1,048,576 and 128 inputs), not HDL event simulation. Testbenches and original RTL remain available for independent HDL qualification.

## Papers and notebooks

Compile both LaTeX sources from research/current with a standard complete pdfLaTeX installation, running twice for references. The executed notebooks contain deterministic readouts and selected native replay. To rerun, start Jupyter in the release tree with Python 3 and an x86-64 host for native replay. The external verifier executables are identified by hashes and actual receipts; they are not silently substituted.

The original source-specific build and verification instructions remain preserved alongside each engine. Fresh qualification logs and binary artifacts are available in the current experiment and verification areas. Historical documentation may refer to its original environment; do not interpret that as a requirement for the current research release.
