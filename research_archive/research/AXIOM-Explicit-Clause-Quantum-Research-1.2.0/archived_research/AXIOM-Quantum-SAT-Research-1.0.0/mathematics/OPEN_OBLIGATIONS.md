# Open obligations and reviewer checklist

**Status: OPEN — no final complexity-class result claimed.**

| ID | Statement | Status | Falsifiers / evaluation |
|---|---|---|---|
| L1 | Exact nonnegative clause energy iff formula holds | Proved; Lean components checked | Enumerate eight local truth rows and formulas including duplicates/tautologies |
| T1 | Uniform reversible zero-energy phase oracle has polynomial gate and ancilla size | Constructive paper proof; native finite tests; component Lean proofs | Oracle output differs on any basis assignment; uncleared ancilla; counter wrap |
| T2 | Recognized full XOR-block subclass admits polynomial complete decision and receipts | Paper proof; Lean encoding and inference; original native hybrid replay | Incorrect parity block recognition, invalid witness or 0=1 combination |
| T3 | Existential affine projection cannot encode 3-bit OR relation | Proved; kernel checked abstract projection and counterexample | Exhibit affine system realizing all seven nonzero rows and not 000 |
| T4 | Exact phase readout p=4s(N-s)/N²; repetition obstruction | Proved mathematically; arithmetic Lean; original native measurements | Different normalized ideal probability; global phase false positives |
| T5 | Oracle-only unique-mark bounded-error decision needs Ω(√N) queries | Paper proof (standard hybrid argument); NOT a lower bound for explicit 3-CNF | Algorithm violates assumptions or falsifies hybrid inequality |
| T6 | NP inclusion in BQP equivalent to coNP inclusion | Standard proof; complement acceptance arithmetic Lean checked | Not a claim either inclusion holds |
| O1 | Uniform polynomial explicit-structure quantum decider for general 3-CNF | **OPEN** | Candidate must meet all five obligations in monograph §9 |

### Review protocol

- Treat a compiled predicate differently from a search/decision algorithm.
- Count all work and preserve the full input, including residual formulas.
- Check complete truth-table encoding, not only existence of a test witness.
- Require a rigorous error bound on single-solution SAT and every UNSAT case.
- Do not extrapolate from 2,048 stabilizer sites or finite 3-SAT samples.
- Report UNKNOWN explicitly; it is neither SAT nor UNSAT.
- A numerical exact-state comparison is not a physical QPU experiment.
- Counterexamples apply only to the precise construction they falsify.
- Any proposed new theorem should specify model, quantifiers, uniformity, complete proof and independent acceptance tests.

Suggested contribution: provide a new explicit-structure transformation or a counterexample to a proposed transformation; keep the repository addition separate from the original engine and include a proof receipt or minimal falsification case.
