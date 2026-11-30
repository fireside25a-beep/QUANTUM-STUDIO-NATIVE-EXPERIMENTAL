#!/usr/bin/env bash
# Explicit opt-in only. No host device passthrough; NO guest writes; NO networking.
# Run only inside an additional isolated Linux user/container environment.
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
IMG="$ROOT/VINE_HYPERTP_QFABRIC_NATIVE_CONTROL_READONLY.img"
if ! command -v qemu-system-i386 >/dev/null; then
  echo 'NOT RUN: qemu-system-i386 unavailable. Do not substitute direct host execution.' >&2
  exit 3
fi
if ! command -v timeout >/dev/null; then
  echo 'NOT RUN: required time watchdog timeout unavailable' >&2
  exit 3
fi
if [[ $(wc -c < "$IMG") -ne 1474560 ]]; then
  echo 'NOT RUN: invalid disk image size' >&2
  exit 3
fi
# Sandbox seccomp may not be supported on every QEMU binary: fail rather than disable it.
# TCG only; floppy read-only; no other drives; no bridged/tap/user network;
# no QMP/HMP monitor, no guest-agent, no semihosting, no host directory shares.
timeout --signal=TERM --kill-after=2s 15s \
  qemu-system-i386 -machine pc,accel=tcg -m 16M \
  -no-user-config -nodefaults -nic none \
  -drive "file=$IMG,if=floppy,format=raw,readonly=on" \
  -boot order=a -vga std -display default \
  -monitor none -serial none -parallel none \
  -sandbox on,obsolete=deny,elevateprivileges=deny,spawn=deny,resourcecontrol=deny \
  -no-reboot -no-shutdown
