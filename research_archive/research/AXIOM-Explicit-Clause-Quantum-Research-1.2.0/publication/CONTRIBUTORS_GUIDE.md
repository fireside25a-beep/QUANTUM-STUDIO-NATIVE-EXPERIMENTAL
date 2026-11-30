# Independent research contribution guide

The research target is a conjecture and can be approached or falsified without any access to private hardware or unrecovered project files. Use the precise specification in `conjecture/OQ2_SPECIFICATION.md`.

## Manuscript or theorem contribution
1. State the exact construction and computational model, including the uniform input encoding.
2. Identify the proposed schedule generator or new explicit-structure circuit family.
3. Give a quantitative probability bound on all SAT inputs; account for one-witness cases.
4. Prove soundness, uniform circuit size, all preprocessing, workspace, precision and readout bounds.
5. Record assumptions and limitations. Do not promote a restricted or conditional result into an unconditional complexity separation or inclusion.

## Counterexample contribution
Provide the formula or compact generator, the precise candidate it attacks, a rigorous failure argument and reproducible evidence if available. Distinguish failure of one schedule from failure of every polynomial-time schedule.

## Artifact contribution
Keep original archived sources unchanged. Add new code, proof terms, data and logs in a new versioned directory. Identify toolchain, inputs and exact command/output; do not replace historical measurements. Archive a minimal reproducible counterexample when appropriate.

## Scope
The included Lean files and native logs contain both the preserved checkpoint and fresh separately archived reproduction artifacts. The new finite-angle circuit theorem and conditional implication are ordinary mathematical proofs, not a new mechanized proof of quantum complexity theory. The schedule conjecture is explicitly unsolved.
