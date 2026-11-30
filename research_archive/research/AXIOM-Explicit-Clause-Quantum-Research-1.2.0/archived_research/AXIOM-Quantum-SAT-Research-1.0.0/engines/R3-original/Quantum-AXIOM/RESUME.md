# Quantum AXIOM R3 development checkpoint

Read `roadmap/MASTER_PLAN.md` first. It is the single controlling roadmap integrating all R2 requirements and the user's R3 architecture. The complete R2 text is retained in that document and byte-for-byte under `roadmap/preserved/R2/`. Implementation was explicitly resumed. C11 is not the canonical compiler substrate.

Implemented here: an ANF64-authored semantic IR compatibility compiler, its actual Linux x86-64 executable, both G11 packet lowerers, independent numerical and native regression tests, source contracts and evidence. Build with `sh scripts/r3/build_native.sh`; test with `python3 -B -W error tests/r3/test_native_ir.py`.

The sealed G11 `engine/` remains unchanged. The earlier root README, workflows, tooling and technical dossier describe that G11 release. They are retained as baseline material, not rewritten to imply a completed R3 release. This development snapshot is not a new signed production release and has not been pushed to GitHub.

P01/Q02 have a verified compatibility slice; the full milestones remain incomplete. Next implement the Q01 semantic/effect contract and Q02 source spans, typed resource/effect records and independently verified versioned IR. Then advance the native variable-width exact tableau in Q03, with measurement and feedback, followed by the remaining merged milestones. Preserve all existing tests and baseline bytes.

The source mutation test proves that changed ANF source produces changed native behavior. The three-generation test applies to the existing ANF compiler. Do not relabel it completion of the future high-level language self-hosting milestone P16/Q12.

The former C11 experiment remains outside this canonical tree, unmodified. It is not a dependency. BF13, HX89 and DEXr source are not imported. The private 200-second watchdog records progress only while a work session is running; it cannot restart an inactive assistant.

Exact executed checks, source hashes and the continuation status are in `evidence/r3/` and `roadmap/MILESTONES.json`. This checkpoint retains failures found and fixed during development in `evidence/r3/DEVELOPMENT_NOTES.md`.
