#!/bin/sh
# R4.4.2 ANF64 native packet execution matrix, not a simulator.
# This shell script only supplies input text and checks native binary results.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
b="$root/build/r4_4"
out="$b/packet_matrix"
mkdir -p "$out"
emitter="$b/axhs_emitter.rebuilt.x86_64"
runner="$b/packet_executor.rebuilt.x86_64"
generic="$root/build/r4/exact_paths.x86_64"
for executable in "$emitter" "$runner" "$generic"; do
  [ -x "$executable" ] || { echo "Missing source-built native binary: $executable" >&2; exit 1; }
done
cases=0
oracle=0
n=4
while [ "$n" -le 56 ]; do
  m=$((n / 2))
  maxsecret=$(((1 << n) - 1))
  maxt=$(((1 << m) - 1))
  maxcc=$(((1 << (m - 2)) - 1))
  i=0
  while [ "$i" -lt 7 ]; do
    case "$i" in
      0) secret=0; t=1; c=1 ;;
      1) secret=1; t=$maxt; c=$maxcc ;;
      2) secret=$((1 << (n-1))); t=1; c=1 ;;
      3) secret=$maxsecret; t=$maxt; c=$maxcc ;;
      4) secret=$(((n * 81791 + 1234567) & maxsecret)); t=$((maxt & 0x55555555)); c=$((maxcc & 0x55555555)) ;;
      5) secret=$(((n * 114007 + 981) & maxsecret)); t=$((maxt & 0x2aaaaaaa)); c=$((maxcc & 0x2aaaaaaa)) ;;
      6) secret=$(((1 << (n/2)) | (1 << (n-1)))); t=$((1 << (m-1))); c=$((1 << (m-3 < 0 ? 0 : m-3))) ;;
    esac
    [ "$t" -gt 0 ] || t=1
    # n=4 cannot place a CCZ on the two-bit y-half; other widths can.
    if [ "$n" -eq 4 ]; then c=0; else [ "$c" -gt 0 ] || c=1; fi
    c=$((c & maxcc))
    for mode in wanted wrong; do
      if [ "$mode" = wanted ]; then target=$secret; expected=1;
      else target=$((secret ^ (1 << (n - 1)))); expected=0; fi
      printf 'AXHS 3 %s %s %s %s %s\n' "$n" "$secret" "$t" "$c" "$target" | \
         "$emitter" > "$out/current.axqp"
      "$runner" < "$out/current.axqp" > "$out/current.axhc"
      set -- $(od -An -tu8 -w8 -v "$out/current.axhc")
      [ "$2" = "$n" ] && [ "$3" = "$secret" ] && [ "$4" = "$t" ] && [ "$5" = "$c" ] && \
      [ "${10}" = 0 ] && [ "${11}" = "$expected" ] && [ "${12}" = 1 ] && [ "${13}" = 2 ] && [ "${14}" = "$target" ] || {
        echo "FAIL width=$n case=$i mode=$mode returned $*" >&2; exit 1;
      }
      cases=$((cases+1))
      # n<=6 remains within the old general-purpose native PATH H=20 budget.
      if [ "$n" -le 6 ]; then
        "$generic" < "$out/current.axqp" > "$out/current.axqr"
        set -- $(dd if="$out/current.axqr" bs=1 skip=64 count=32 2>/dev/null | od -An -td8 -w8 -v)
        denominator=$((1 << (3*n/2)))
        want=$((expected * denominator))
        [ "$1" = "$want" ] && [ "$2" = 0 ] && [ "$3" = 0 ] && [ "$4" = 0 ] || {
          echo "FAIL general exact native oracle n=$n i=$i mode=$mode: $* expected=$want" >&2; exit 1;
        }
        oracle=$((oracle+1))
      fi
    done
    i=$((i+1))
  done
  n=$((n+2))
done
[ "$cases" -eq 378 ] && [ "$oracle" -eq 28 ] || { echo "Bad counts $cases/$oracle" >&2; exit 1; }
printf 'PASS native symbolic packet matrix: %s independent packet executions, %s generic exact native crosschecks\n' "$cases" "$oracle"
