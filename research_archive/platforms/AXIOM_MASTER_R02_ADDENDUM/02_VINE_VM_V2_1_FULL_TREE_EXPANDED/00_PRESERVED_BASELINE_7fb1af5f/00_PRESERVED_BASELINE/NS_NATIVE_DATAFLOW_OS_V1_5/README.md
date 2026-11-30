# NS Native Dataflow OS v1.5

This release preserves the DATS-M1 source and adds a working C11 reference
implementation of the native dataflow core, deterministic crystal runner, and
bounded x86 executable ingester. It is a real research foundation, not a
claim of a finished bootable kernel or universal x86 compatibility layer.

Build the executable components with `make test` from this directory. The
Makerchip benchmark remains under `MAKERCHIP/`; its previous verified result
is recorded in `MAKERCHIP/MAKERCHIP_VERIFICATION.md`.

The x86 ingester intentionally accepts a small, explicit instruction subset
and rejects unsupported instructions. Expanding that subset requires new
decoder, graph, equivalence, and negative tests; it is never silently guessed.
