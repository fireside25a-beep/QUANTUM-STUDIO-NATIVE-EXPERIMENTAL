# The Hpoly Research Framework — Reproduce and verify

## 1. Consolidation integrity

Extract the four release ZIPs into a common parent. In the resulting
`Quantum_AXIOM/` directory:

```sh
python3 tools/verify_release.py
# Historical manifests, each against its correct version:
python3 tools/verify_historical.py
# or verify the new consolidated manifest (GNU coreutils)
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_2.7.4
```

The two root manifests cover every payload file in the four volumes (except the manifests themselves). The verifier also
checks the preserved source mapping. It does not invoke or substitute a SAT
solver, Studio engine or mathematical kernel. See `provenance/INTEGRITY.md`
for the historical manifest audit and intake provenance. Python 3.10+ is
sufficient for this integrity utility.

## 2. Rebuild the unconditional formal supplement from source

Prerequisites: Linux x86-64 or a compatible environment, Bash, GNU utilities,
Lean **4.19.0** with its matching standard library. Install Lean separately if
needed. Use a trusted Lean executable, not merely the supplied compiled objects.

```sh
cd hpoly/AXIOM_Hpoly_2.7.3_Class_Inclusion
sha256sum -c SHA256SUMS
LEAN=/absolute/path/to/lean bash verifiers/recheck.sh
```

The script recompiles the 47 mathematical modules in dependency order with
`--trust=0`, compares every regenerated object to the archived object, and
compares the machine-fixture audit output to the archived record. It builds in
a temporary directory and does not overwrite the original evidence.

Inspect `formal/ClassInclusion.lean` and the axiom report. The final proof
uses the inherited definitions; the new theorem is not an extra axiom. The
consolidation-time fresh run is archived in `provenance/FINAL_REPLAY.log`.

## 3. Independent circuit certificates

Still within the final proof package:

```sh
bash verifiers/circuit_sat.sh /tmp/axiom-decision-check
```

This independently encodes the two native gate truth tables, obtains SAT
models and proves the corresponding wrong-output formulas UNSAT. It uses the
supplied Linux x86-64 CaDiCaL and CakeLPR executables. To use independently
obtained trusted binaries, set `CADICAL` and `CAKELPR`. Review upstream
licenses and implementation provenance before redistribution. These are
concrete independent checks, not substitutes for the Lean class theorem.

## 4. Prior research and Studio

Use the README and reproduction instructions in each original version.
The 2.6.3 Studio runtime, affine/non-affine supplements, native engines and
archived experiment records are supplied in their original versioned trees.
Preserve the relative paths within each original folder. Where an older
instruction expects a sibling release, point it explicitly to the
corresponding folder under `hpoly/` or `research_archive/` as required.
The recovered Unified Native Machine is under `research_archive/unified_machine/`.
The recovered original 2.2 Studio is under `research_archive/history/2.2/canonical_studio/`;
Studio 2.3 stays at `research_archive/canonical_studio/`. The 2.2-era manifest
is validated against its appropriate historical Studio snapshot, not against
2.3.
2.6.9 is retained under 2.7.0's `recovered/` directory; 2.7.2 is a separate
restored original proof volume. No new blanket assertion of compatibility or
fresh end-to-end execution of all historical systems is made.

Run unfamiliar archived executables only after reviewing their source and
provenance, preferably in an isolated reproducibility environment.

## 5. Rebuild the latest 2.7.4 recursive decision audit

```sh
cd hpoly/AXIOM_Hpoly_2.7.4_Recursive_Decision_Audit
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_RECURSIVE
LEAN=/absolute/path/to/lean bash reverse_inclusion/recheck.sh
```

See ADDENDUM_2.7.4.md and the verification companion notebook.
