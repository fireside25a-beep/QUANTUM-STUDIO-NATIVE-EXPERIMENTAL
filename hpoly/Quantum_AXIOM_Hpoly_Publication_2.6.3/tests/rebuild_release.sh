#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="${1:-$(mktemp -d)}"
LLD="${LLD:-ld.lld}"
mkdir -p "$WORK"; WORK="$(cd "$WORK" && pwd)"
A="$ROOT/studio_dependencies/affine"
N="$ROOT/studio_dependencies/non_affine"
Q="$ROOT/studio_dependencies/r3"
C="$A/bin/anf-compiler"
build_anf() {
 local source="$1" original="$2" name="$3"
 "$C" < "$source" > "$WORK/$name"
 chmod +x "$WORK/$name"
 cmp "$original" "$WORK/$name"
 echo "PASS byte-identical ANF64 $name"
}
build_anf "$A/source/tableau/compiler.anf" "$C" anf-compiler
build_anf "$ROOT/native/backdoor.anf" "$ROOT/bin/backdoor-anf64.x86_64" backdoor-anf64.x86_64
build_anf "$ROOT/native/horn_solver.anf" "$ROOT/bin/horn_solver.x86_64" horn_solver.x86_64
build_anf "$N/native/reversible64.anf" "$N/bin/reversible64.x86_64" reversible64.x86_64
cat "$A/source/tableau/"0[123]_*.anf > "$WORK/tableau.anf"
build_anf "$WORK/tableau.anf" "$A/bin/quantum-tableau-optin" quantum-tableau-optin
build_anf "$Q/build/r3/axqir.anf" "$Q/build/r3/axqirc.x86_64" axqirc.x86_64
mkdir -p "$WORK/llvm"
python3 -B "$ROOT/source/build_native.py" --lld "$LLD" --destination "$WORK/llvm"
for f in "$WORK"/llvm/*; do
 if cmp -s "$f" "$ROOT/bin/$(basename "$f")"; then echo "PASS byte-identical optional LLVM $(basename "$f")"; else echo "BUILT optional LLVM $(basename "$f") (serialization differs)"; fi
done
# Build independently from the original native assembly sources in a separate directory.
mkdir -p "$WORK/dense"
cp -a "$Q/engine/native/dense/source" "$Q/engine/native/dense/Makefile" "$WORK/dense/"
make -C "$WORK/dense" all
gcc -fPIC -c "$N/native/frontier.S" -o "$WORK/frontier.o"
gcc -shared -o "$WORK/libqax_frontier.so" "$WORK/frontier.o"
gcc -c "$A/source/affine_certificate_check.S" -o "$WORK/affine_certificate_check.o"
ld -o "$WORK/affine_certificate_check.x86_64" "$WORK/affine_certificate_check.o"
echo "PASS native assembly build QVU, frontier and affine certificate checker"
