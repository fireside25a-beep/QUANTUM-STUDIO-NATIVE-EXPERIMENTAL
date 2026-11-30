#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
cmp -s MAKERCHIP/top.tlv MAKERCHIP/COPY_PASTE_ALL_OF_THIS.txt
grep -Fq 'm5_makerchip_module' MAKERCHIP/top.tlv
grep -Fq '*passed = *cyc_cnt > 32' MAKERCHIP/top.tlv
grep -Fq '*failed = $regression_failed || !$architecture_ok;' MAKERCHIP/top.tlv
grep -Fq 'DATS-M1-FRAMEWORK-1.5' 13_V1_5_DATA_TIDIES.dats
test -x 01_FRAMEWORK_CORE/nsdf_test
test -x 10_X86_CRYSTALLIZER/x86_ingest
test -x 13_NATIVE_VM/nsvm
test -x 15_NATIVE_GRAPHICS/ns_render
test -f COMPONENT_ZIPS/00_NATIVE_SOURCE.zip
test -f COMPONENT_ZIPS/01_FRAMEWORK_CORE.zip
test -f COMPONENT_ZIPS/02_MAKERCHIP.zip
test -f COMPONENT_ZIPS/03_X86_CRYSTALLIZER.zip
test -f COMPONENT_ZIPS/04_NATIVE_VM.zip
test -f COMPONENT_ZIPS/05_NATIVE_GRAPHICS.zip
if find . \( -type d -name '__MACOSX' -o -type f -name '._*' \) | grep -q .; then exit 1; fi
sha256sum -c SHA256SUMS.txt
echo 'DATS-M1 v1.5 release verification passed'
