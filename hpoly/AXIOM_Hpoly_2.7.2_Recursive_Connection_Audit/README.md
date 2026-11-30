# Quantum AXIOM Hpoly 2.7.2
## Recursive connection — exact probability qualification

Additive mathematical volume, maintaining the original 2.7.1 quantum
gate and class definitions. Includes all 45 prior mathematical modules,
source and compiled kernel objects, one new mathematical module with
nine proved theorems, and executable verification.

### Central result

The original coherent state and the compiled native marked circuit
have the same accepted Born mass. For every pair of proposed positive
polynomials R(L) and Q(L), the new theorem recursive_marked_gap constructs
a satisfiable input F for which **every** number k of independent
repetitions bounded by R(L) fails the required lower bound:

    Q(L) * accepted_tickets(F,k) < total_tickets(F,k).

The theorem also handles a formula-dependent choice of k, and
validated postprocessing (including early stopping) of those independent
readouts. No enumeration of the ticket denotation is required by the
quantum circuit. The proof uses integer finite-distribution semantics
and the original exact gate representation.

For a unique-model formula of positive width n, the exact probability
after k independent measurements is

    1 - (1 - 2^(-n))^k.

For every finite k this is strictly less than one. The circuit remains
polynomial in size, and the repeated circuit/verifier work is bounded
by a polynomial when the number of repetitions is polynomial; this
does not establish sufficient probability.

### Formal files

- RecursiveConnection.lean: complete connection to the actual native
  marked circuit and original class theorem, exact quantified bounds,
  and explicit scope.
- RecursiveAudit.lean: independent interpretation of emitted gates
  for 12 sparse CNFs, all 8,190 initial computational support states,
  exact forward/inverse uncomputation, and 84 trial configurations.
- verifiers/verify_unique.sh: independent CaDiCaL check of SAT and a
  blocking-clause UNSAT check, with 12 CakeLPR-verified LRAT certificates.

The new mathematical module is compiled with Lean 4.19.0, trust=0,
no admitted proofs or project-specific axioms. The complete prior chain
is included and rechecked from clean sources.

### Reproduction

```bash
sha256sum -c SHA256SUMS
LEAN=/absolute/path/to/lean ./verifiers/recheck.sh
./verifiers/verify_unique.sh /tmp/axiom-unique-check
```

The recovered standalone CaDiCaL and CakeLPR binaries are separate
independent verifiers, not generators. The original Studio runtime is
not executed; this is an exact gate-level digital audit on the original
gate representation, not physical quantum hardware.

### Scope of the final result

The proof is about the actual inherited coherent preparation plus
native verifier, with arbitrary polynomially many independent
preparations and verified readouts. It does not rule out a new
formula-dependent coherent preparation/interference algorithm,
and does not decide Hpoly generally. The original implication in
the inherited finite-transducer formalization remains

    UniformCookLevin -> UniformMeasuredCompilation ->
      Hpoly -> (forall L, NP L or coNP L -> BQP L).

Universal Hpoly and the two full model-translation constructions
remain unproved. This release would be mathematically incorrect
if represented as an unconditional NP/coNP inclusion or P vs NP
resolution. It establishes the exact consequence of recursive
connection of the existing independent-measurement route.
