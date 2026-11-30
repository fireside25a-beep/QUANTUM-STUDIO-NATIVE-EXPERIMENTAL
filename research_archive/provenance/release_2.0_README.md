# Quantum AXIOM Research 2.0
## Explicit-clause quantum decision — native qualification and a one-layer obstruction

**Alexandru Moraru · 30 November 2026 · Open research release**

This research studies the uniform construction of quantum circuits for explicitly represented Boolean 3-CNF. The mathematical contribution is a rigorous boundary on local clause–mixer schedules, together with native execution evidence and independent checks. It is not a claim to have solved SAT or UNSAT in quantum polynomial time.

### Read the research

- [Research article](research/current/Explicit_Clause_Quantum_Decision.pdf) — theorem statements, proofs, complexity implications, open question and evidence.
- [Technical companion](research/current/Technical_Companion.pdf) — native compiler contracts, arithmetic, experimental methods and limitations.
- [Executed research notebooks](notebooks/) — exact alphabet, native qualification and independent evidence.
- [Architecture and evidence figures](figures/) — publication-quality figures, editable vector originals and rendering source.
- [Reproduction guide](REPRODUCE.md) — controlled reruns and checking procedure.
- [Open research agenda](workbench/RESEARCH_AGENDA.md) — active mathematical and engineering obligations.
- [Claim register](research/current/claim_registry.csv) — scope and status of each claim.

### The mathematical result

For the implication component \(F(x,y)=x\land(\neg x\lor y)\), one addressed phase layer followed by independent local X-axis rotations cannot assign satisfying mass greater than 3/4 for arbitrary real angles. In the specified sixteen-angle alphabet the sharp maximum is (3 + 2√2)/8 ≈ 0.728553390593. For t disconnected copies the mass is at most ((3 + 2√2)/8)^t. Thus depth one does not satisfy a universal inverse-polynomial success guarantee. The earlier global-angle conjecture is also refuted. The addressed **uniform polynomial-depth generator remains open**.

### Qualification

| Lane | Fresh evidence |
|---|---|
| QFabric exact native | 4,249 executions; 280,256 integer-coordinate comparisons |
| Quantum AXIOM R3 Q30 | 4,343 executions; 22,588 data-amplitude comparisons |
| Ideal finite alphabet | 65,536 combinations; 16,384 distinct modulo mixer symmetry |
| Formal components | 55 Lean declarations checked at trust level zero; 18 new declarations |
| SAT certificates | 36 distinct formulas, 31 checked satisfying models, 5 independently checked UNSAT proof traces |
| RTL companion | 1,048,576 original cell input patterns plus 128 clause-flag patterns, exhaustive two-state source evaluation |
| Historical native/platform qualification | Additional archived and fresh first-party regression evidence, compiled binaries and sources |

LeanChecker Paranoid and independent export kernels were **not** qualified; incompatible incomplete libraries prevented the export chain. No conventional HDL simulator, guest-OS boot, physical quantum hardware or complete formalization of the analytic theorem is claimed.

Original supplied content is preserved byte-for-byte and indexed by SHA-256; fresh evidence is distinct from historic evidence. Research version 2.0 is not represented as an exact historical 1.3 recovery. Review existing component-specific redistribution notices before public distribution. No new Studio interface is included.
