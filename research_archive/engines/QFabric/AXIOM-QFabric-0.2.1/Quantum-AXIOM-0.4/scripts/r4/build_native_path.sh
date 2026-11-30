#!/bin/sh
# Build AXIOM-owned PATH compiler and exact amplitude executor using ANF64.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
build="$root/build/r4"
mkdir -p "$build"
source_tmp="$build/path_compiler.anf.tmp.$$"
compiler_tmp="$build/axqir_path.x86_64.tmp.$$"
kernel_tmp="$build/exact_paths.x86_64.tmp.$$"
trap 'rm -f "$source_tmp" "$compiler_tmp" "$kernel_tmp"' EXIT HUP INT TERM
cat "$root/native/path_compiler/parse.anf" "$root/native/axqir/support.anf" "$root/native/path_compiler/data.anf" > "$source_tmp"
"$root/engine/native/selfhost/anf_stage3.x86_64" < "$source_tmp" > "$compiler_tmp"
cat "$root/native/nonclifford_paths/core.anf" "$root/native/nonclifford_paths/storage.anf" > "$build/exact_paths.anf"
"$root/engine/native/selfhost/anf_stage3.x86_64" < "$build/exact_paths.anf" > "$kernel_tmp"
chmod +x "$compiler_tmp" "$kernel_tmp"
mv "$source_tmp" "$build/path_compiler.anf"
mv "$compiler_tmp" "$build/axqir_path.x86_64"
mv "$kernel_tmp" "$build/exact_paths.x86_64"
printf 'AXIOM ANF64 native PATH compiler: %s\nAXIOM ANF64 exact engine: %s\n' "$build/axqir_path.x86_64" "$build/exact_paths.x86_64"
