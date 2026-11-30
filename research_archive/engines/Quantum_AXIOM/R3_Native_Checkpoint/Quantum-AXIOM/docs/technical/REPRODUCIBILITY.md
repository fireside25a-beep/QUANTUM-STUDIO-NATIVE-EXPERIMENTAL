# Reproducibility and provenance

The signed `engine/` is a release snapshot. Work on a fresh copy if rebuilding: the verification suite regenerates outputs. The release repository and its downloads have different contents by design; [distribution policy](../DISTRIBUTION.md) defines each.

## Rebuild and check

On a compatible Linux x86-64 host with the [declared build dependencies](../../engine/docs/DEPENDENCIES.md):

```sh
cp -a Quantum-AXIOM Quantum-AXIOM-check
cd Quantum-AXIOM-check
bash engine/security/VERIFY_RELEASE.sh
make test
python3 -B tooling/build_technical_figures.py
make check
```

`make test` executes `engine/scripts/RUN_VERIFICATION.sh`, which exercises native self-compilation, machine admissions and refusals, seed histories, dense and legacy paths. `make check` packages both distributions and validates extracted layouts. The builder checks figure source anchors and twelve linked seed identities before redrawing. `docs/technical/FIGURE_PROVENANCE.json` records input hashes; regenerated SVGs can be compared byte for byte with the included ones. Do not infer a successful remote CI run from local execution.

## Independent acceptance trail

| Question | Primary evidence | What it proves within its recorded environment |
|---|---|---|
| Did native source self-compile? | `engine/evidence/native_self_hosting.json`, compiler generations in `engine/native/selfhost/` | Three native generations, changed source and independent encodings |
| Was the machine run? | `engine/evidence/native_machine_acceptance.json`, `engine/evidence/*.history` | Executed machine programs, canonical comparisons, nested ownership and inverse runs |
| Was the seed chain fully reversible? | `engine/evidence/native_machine_acceptance.json`, `engine/evidence/seed_generations/` | Twelve linked generations with complete recorded restorations |
| Was the release rebuilt separately? | `engine/evidence/standalone_extraction.json` | The recorded fresh extraction rebuilt 61 outputs exactly |
| Which platform and checks? | `engine/evidence/VERIFICATION_SUMMARY.json`, raw logs in `engine/evidence/` | Recorded checks and environment, including explicit limitations |

The figure builder hashes selected sources and evidence; the signed engine inventory covers the full engine. FNV in machine packets detects accidental corruption and is not a cryptographic authenticator. The package verification docs distinguish file hashes, a detached signature if present, and independent publisher trust. The exact latest previously saved live SNN checkpoint is not established by the included controlled source execution.
