# Quantum AXIOM — The Hpoly Research Framework | Recursive Decision Audit 2.7.4

**Alexandru Moraru | 30 November 2026**

This fourth volume is an **addition** to the three verified 2.7.3 research
volumes. Extract all four ordinary ZIPs into the same parent folder.
No existing release path is replaced or removed. The inherited version-specific manifests and documents remain valid as snapshots. The editorial release-level navigation is updated without changing the original mathematical artifacts.

## Relation to the Hpoly research framework

The central research direction is the conditional Hpoly implication, with the
explicit uniform-generator and model-translation premises described in the root
README.

## Unconditional formal supplement and new audit

The established unconditional result in the inherited finite-table model is

$$\boxed{\mathrm P\subseteq\mathrm{BQP}}.$$

The retained 2.7.4 source proves correctness of a deterministic exact
recursive amplitude decision procedure for all inherited BQP generators.
It also proves the literal unshared recursion has exactly 2^h leaves for h
Hadamard gates, including a valid family for which its leaf count is not
polynomial in encoded circuit length. This is an evaluator-specific
resource obstruction, not a BQP class lower bound. No polynomial
finite-transducer implementation of that evaluator is established.

Neither BQP ⊆ P, P = BQP, P ≠ BQP, nor unconditional NP/coNP ⊆ BQP
is asserted. The earlier Hpoly implication remains conditional.

## Start here

- [Original 2.7.4 recursive audit README](hpoly/AXIOM_Hpoly_2.7.4_Recursive_Decision_Audit/reverse_inclusion/README.md)
- [New Lean theorem source](hpoly/AXIOM_Hpoly_2.7.4_Recursive_Decision_Audit/reverse_inclusion/ReverseInclusionAudit.lean)
- [Updated collected research book](publications/updated/Quantum_AXIOM_Canonical_Collected_Research_Book_2.7.4.pdf)
- [New verification notebook](notebooks/Quantum_AXIOM_2.7.4_Verification_Companion.ipynb)
- [Notebook inventory](docs/NOTEBOOK_INDEX_2.7.4.md)
- [Book edition and source index](docs/BOOK_INDEX_2.7.4.md)
- [2.7.4 release scope supplement](docs/Recursive_Decision_Audit_Supplement_2.7.4.pdf)

## Verify

From the merged root:

```sh
python3 tools/verify_release.py
sha256sum -c SHA256SUMS_2.7.4
cd hpoly/AXIOM_Hpoly_2.7.4_Recursive_Decision_Audit
sha256sum -c SHA256SUMS
sha256sum -c SHA256SUMS_RECURSIVE
LEAN=/absolute/path/to/lean bash reverse_inclusion/recheck.sh
bash verifiers/circuit_sat.sh /tmp/axiom-274-circuit-check
```

Lean 4.19.0 and its matching standard library are required. The original
module's source, compiled objects, manifests, scripts, logs, and evidence
are preserved. The inherited 2.7.3 package comprises 119 byte-identical
files, and the uploaded 2.7.4 package adds 10 files including its second
manifest. The new documentation and notebook are outside that original
package. The new checksum manifest covers only these additive paths.

The historical handbook has 609 original pages; the collected edition adds
separate original papers and the modern supplements with a new front index.
The original handbook and all 11 original notebooks remain untouched.
