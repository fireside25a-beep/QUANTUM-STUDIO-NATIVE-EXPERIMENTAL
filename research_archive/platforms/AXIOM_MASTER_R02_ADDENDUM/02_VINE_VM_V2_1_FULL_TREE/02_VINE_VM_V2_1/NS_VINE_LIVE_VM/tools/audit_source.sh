#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
SCOPE="01_VINE_IR 02_CANONICAL_FORMAT 03_CRYPTOGRAPHIC_IDENTITY 04_HARDWARE_CONTRACT 05_DEVICE_BOUNDARY_RING 06_MEMORY_SAFETY 07_WAVE_SCHEDULER 08_NATIVE_STORAGE 09_MICRO_BLUEPRINTS 10_SPATIAL_PAGING 11_PLACER_ROUTER 12_SMART_HYPERVISOR 13_LIVE_NATIVE_VM 14_EVENT_STREAMS 15_SNAPSHOTS_REPLAY 16_DEVICE_ACCESS 17_GRAPHICS_PRESENTATION 18_X86_CRYSTALLIZER 22_PERFORMANCE_TESTS 23_ENERGY_TESTS tests tools"
HITS=".vine_audit_hits.$$"
trap 'rm -f "$HITS"' EXIT HUP INT TERM
fail() { printf 'AUDIT_FAIL %s\n' "$1" >&2; exit 1; }

if grep -R -n -I -E 'TODO|FIXME|(^|[^A-Za-z])(mock|stub|template|placeholder)([^A-Za-z]|$)' $SCOPE --include='*.c' --include='*.h' >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "unfinished marker in v2 implementation"
fi
if grep -R -n -I -E '(^|[^A-Za-z0-9_])(malloc|calloc|realloc|free)[[:space:]]*\(' $SCOPE --include='*.c' --include='*.h' >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "guest implementation uses dynamic allocation"
fi
if grep -R -n -I -E '\b(system|popen|fork|execv|execve|execl|socket|connect|accept)[[:space:]]*\(' $SCOPE --include='*.c' --include='*.h' >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "unexpected process/network primitive"
fi
if grep -R -n -I -E '\bdlopen[[:space:]]*\(' $SCOPE --include='*.c' --include='*.h' | grep -v '^17_GRAPHICS_PRESENTATION/graphics.c:' >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "dlopen outside graphics host boundary"
fi
FORBIDDEN='/mnt''/data|/work''space|/home''/oai|BEGIN [A-Z ]*PRIVATE KEY|sk-[A-Za-z0-9]'
if grep -R -n -I -E "$FORBIDDEN" . \
    --exclude='*.zip' --exclude='*.bin' --exclude='*.vpkg' --exclude='*.ppm' --exclude='SHA256SUMS.txt' >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "internal path or secret-like material in release"
fi
if find . -type l | grep . >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "symlink in release"
fi
if find . \( -name '__MACOSX' -o -name '._*' -o -name '.DS_Store' \) | grep . >"$HITS" 2>/dev/null; then
    cat "$HITS" >&2
    fail "platform metadata in release"
fi
BASE=$(sha256sum 00_PRESERVED_BASELINE/NS_NATIVE_DATAFLOW_OS_V1_5_FINAL.zip | awk '{print $1}')
[ "$BASE" = '46e9d65f12a21e5e6e9b486655ddabcc06d4569cd2d3c57ab9a00f2d6ea7ba17' ] || fail "preserved baseline hash mismatch"
COUNT=$(find $SCOPE -type f \( -name '*.c' -o -name '*.h' -o -name '*.sh' \) | wc -l | tr -d ' ')
printf 'SOURCE_AUDIT_PASS files=%s baseline_sha256=%s\n' "$COUNT" "$BASE"
