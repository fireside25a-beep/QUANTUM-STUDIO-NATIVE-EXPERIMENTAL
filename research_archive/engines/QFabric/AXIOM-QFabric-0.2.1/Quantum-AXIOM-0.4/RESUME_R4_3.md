# PAUSE/RESUME checkpoint: R4.3 native CCZ/CCX vertical enhancement

Latest controlling scope remains R2+R3+R3.1+R4.2 plus newer user directives; the primary PATH non-Clifford engine is in ANF64. Its source compiler and native executor now support CCZ (12) and CCX (13), exercised from real AXQIR source to packet to native output. Full exact oracle: 1787 accepted +31 semantic refusals. Original R4 gate corpus still passes. 4 original ANF64 compiler generations produce identical changed binary images. Signed G11 source preserved and verified before/after R4.3 tests. The stale `axqp03` test reference is fixed; only `exact_paths.x86_64` is canonical for this newest executor.

**Unresolved:** broad G11 independent randomized Clifford campaign exceeded execution timeout in an isolated unsigned rebuild; do not say it passed in R4.3. Full higher-level typed language, non-Clifford measurement/feedback, scalable alternate representations, history bridge, source maps, native interop, formal proofs, hardware evidence and Studio remain pending. All 38 milestones remain incomplete even if they have partial verified slices.

Resume using `scripts/r4_3/VERIFY_R4_3.sh`, `docs/r4_3/VERTICAL_CONNECTIVITY_AND_SCOPE_AUDIT.md`, and `roadmap/MILESTONES.json`. The user must explicitly opt into tableau. Never substitute arbitrary new implementation languages. No background task or watchdog exists.
