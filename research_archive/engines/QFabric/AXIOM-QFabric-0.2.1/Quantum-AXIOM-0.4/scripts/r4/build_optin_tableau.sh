#!/bin/sh
# Explicitly optional ANF64 stabilizer executor; not the default AXIOM target.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
build="$root/build/r4/tableau"
mkdir -p "$build"
source_tmp="$build/tableau.anf.tmp.$$"
bin_tmp="$build/tableau.x86_64.tmp.$$"
trap 'rm -f "$source_tmp" "$bin_tmp"' EXIT HUP INT TERM
cat "$root/native/optin_tableau_v2/01_entry.anf" "$root/native/optin_tableau_v2/02_tableau.anf" "$root/native/optin_tableau_v2/03_storage.anf" > "$source_tmp"
"$root/engine/native/selfhost/anf_stage3.x86_64" < "$source_tmp" > "$bin_tmp"
chmod +x "$bin_tmp"
mv "$source_tmp" "$build/tableau.anf"
mv "$bin_tmp" "$build/tableau.x86_64"
printf 'AXIOM optional tableau: %s\n' "$build/tableau.x86_64"
