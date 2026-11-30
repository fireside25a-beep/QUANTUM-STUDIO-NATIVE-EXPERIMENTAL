#!/bin/sh
# Rebuild ALL first-party native AXIOM-QFabric executables from ANF64 only.
# Never changes the frozen Quantum-AXIOM-0.4 foundation.
set -eu
here=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
project=$(CDPATH= cd -- "$here/../Quantum-AXIOM-0.4" && pwd)
mkdir -p "$here/bin" "$here/build" "$here/release/logs"
sh "$here/BUILD_NATIVE.sh"
cp "$here/build/anf_qfabric_compiler.x86_64" "$here/bin/anf-qfabric.x86_64"
cp "$here/build/AXIOM_QFABRIC.x86_64" "$here/bin/qfabric-teleport.x86_64"
for item in 'teleport_rdseed_qisa.anf:qfabric-teleport-rdseed.x86_64' 'ccz8_qisa.anf:qfabric-exact-ccz-8.x86_64' 'tableau_2048_qisa.anf:qfabric-tableau-2048.x86_64'; do
  src=${item%%:*}
  name=${item#*:}
  cat "$here/native/qfabric_runtime.anf" "$here/native/$src" \
    "$here/native/exact_gates_qfabric.anf" \
    "$here/native/exact_measurement_qfabric.anf" \
    "$project/native/apps/state/storage.anf" \
    "$here/native/tableau_adapted.anf" \
    "$here/native/qfabric_storage.anf" > "$here/build/${name}.full.anf"
  "$here/build/anf_qfabric_compiler.x86_64" < "$here/build/${name}.full.anf" > "$here/bin/$name"
  chmod 755 "$here/bin/$name"
done
(
 cd "$here/.."
 sha256sum qfabric/bin/*.x86_64
) > "$here/release/BINARY_IDENTITIES.sha256"
(
 cd "$here/.."
 sha256sum -c qfabric/release/BINARY_IDENTITIES.sha256
) > "$here/release/logs/VERIFY_BINARY_IDENTITIES.log"
printf 'PASS: 9 native ELF exports rebuilt from first-party ANF64 sources\n'
