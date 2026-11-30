#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
build=${1:-"$root/build/r3"}
mkdir -p "$build"
source_tmp="$build/axqir.anf.tmp.$$"
binary_tmp="$build/axqirc.x86_64.tmp.$$"
trap 'rm -f "$source_tmp" "$binary_tmp"' EXIT HUP INT TERM
cat "$root/native/axqir/parse.anf" "$root/native/axqir/support.anf" "$root/native/axqir/machine.anf" "$root/native/axqir/dense.anf" "$root/native/axqir/data.anf" > "$source_tmp"
"$root/engine/native/selfhost/anf_stage3.x86_64" < "$source_tmp" > "$binary_tmp"
chmod +x "$binary_tmp"
mv "$source_tmp" "$build/axqir.anf"
mv "$binary_tmp" "$build/axqirc.x86_64"
printf 'Native ANF64 build: %s\n' "$build/axqirc.x86_64"
