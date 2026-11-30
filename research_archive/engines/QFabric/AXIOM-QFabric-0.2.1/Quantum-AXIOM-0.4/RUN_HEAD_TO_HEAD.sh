#!/bin/sh
# Quantum AXIOM 0.4 performance qualification, benchmark tools ONLY.
# Native implementation under engine/, native/, bin/ remains untouched.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
exec python3 "$ROOT/evidence/head_to_head_20261113/RUN_HEAD_TO_HEAD.py"
