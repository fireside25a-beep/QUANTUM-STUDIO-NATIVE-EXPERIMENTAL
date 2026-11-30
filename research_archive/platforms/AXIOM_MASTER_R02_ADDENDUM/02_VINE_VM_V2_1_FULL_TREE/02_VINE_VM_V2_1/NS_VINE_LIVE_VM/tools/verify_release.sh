#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
[ -f SHA256SUMS.txt ] || { echo 'VERIFY_FAIL missing SHA256SUMS.txt' >&2; exit 1; }
sha256sum -c SHA256SUMS.txt
BASE=$(sha256sum 00_PRESERVED_BASELINE/NS_NATIVE_DATAFLOW_OS_V1_5_FINAL.zip | awk '{print $1}')
[ "$BASE" = '46e9d65f12a21e5e6e9b486655ddabcc06d4569cd2d3c57ab9a00f2d6ea7ba17' ] || { echo 'VERIFY_FAIL baseline hash' >&2; exit 1; }
for z in COMPONENT_ZIPS/*.zip; do
    unzip -t "$z" >/dev/null
    if unzip -Z1 "$z" | grep -E '(^/|(^|/)\.\.(/|$))' >/dev/null; then
        echo "VERIFY_FAIL unsafe archive path $z" >&2
        exit 1
    fi
done
./tools/audit_source.sh
printf 'VERIFY_RELEASE_PASS\n'
