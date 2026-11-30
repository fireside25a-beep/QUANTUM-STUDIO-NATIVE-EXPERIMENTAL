#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root/Quantum-AXIOM-0.4"
python3 evidence/head_to_head_20261113/RUN_HEAD_TO_HEAD.py
cd "$root/EVALUATOR_CORRECTED"
python3 scripts/EVALUATE_20Q_INDEPENDENT.py
python3 scripts/EVALUATE_COMPLETE_20Q_VECTORS.py
python3 BUILD_CORRECTED_REPORT.py
printf '%s\n' 'PASS: all three suites, independent analytic checks, all 9 complete vectors and corrected report'
