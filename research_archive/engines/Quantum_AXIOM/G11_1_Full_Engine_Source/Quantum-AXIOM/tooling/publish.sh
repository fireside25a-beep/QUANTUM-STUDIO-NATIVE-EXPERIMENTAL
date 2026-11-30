#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[[ ${1:-} == --check ]] || { echo 'usage: bash tooling/publish.sh --check' >&2; exit 64; }
expected='https://github.com/fireside25a-beep/Quantum-AXIOM.git'
[[ $(git rev-parse --show-toplevel) == "$PWD" ]]
[[ $(git branch --show-current) == main ]]
[[ -z $(git status --porcelain) ]]
[[ $(git remote get-url origin) == "$expected" ]]
[[ $(gh api user --jq .login) == fireside25a-beep ]]
python3 -B tooling/validate_snapshot.py
remote_main=$(git ls-remote origin refs/heads/main | awk '{print $1}')
if [[ -n $remote_main ]]; then
  git cat-file -e "$remote_main^{commit}" || { echo 'STOP: fetch the remote main commit before review.' >&2; exit 1; }
  git merge-base --is-ancestor "$remote_main" HEAD || { echo 'STOP: divergent history; no push performed.' >&2; exit 1; }
fi
printf 'PASS: clean local main and existing HTTPS remote ancestry. No push performed.\n'
