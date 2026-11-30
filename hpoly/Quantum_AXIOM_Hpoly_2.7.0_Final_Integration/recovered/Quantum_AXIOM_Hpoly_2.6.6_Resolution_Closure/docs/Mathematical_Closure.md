# Exact binary projection and the conditioned uniform-generation result

## 1. Definitions and target

Let \(F\) be an explicit CNF with clauses of length at most three, on \(n\) Boolean variables, and \(V(F,a)\) its exact Boolean verifier. The input length \(L\) is the length of the explicit encoding defined in the inherited Lean development. In particular \(n,m\le L\). This study introduces deterministic elimination, not a relaxation, sampler, oracle or postselection rule.

The inherited target \(\mathcal H_{\mathrm{poly}}\) asserts the existence of a uniform polynomial-time circuit generator for all explicit 3-CNF inputs, whose polynomial-size circuit produces a satisfying assignment on satisfiable inputs with inverse-polynomial probability. The conditional implication to NP and coNP is retained with the explicit machine-model translation premises of the inherited formalization. This study supplies a new constructive class of generators and removes the adverse binary family of the preceding Horn recursion; it does not assert universal polynomial generation.

## 2. Exact elimination and reconstruction

For any Boolean variable \(x\), write a binary CNF as

\[
F=U\land\bigwedge_{p\in P}(x\lor p)
  \land\bigwedge_{q\in Q}(\neg x\lor q),
\]

where each remainder is a literal or the constant false, and \(U\) contains clauses independent of \(x\). Tautologies are harmless and repeated literals normalize to singletons. Define the exact projection

\[
D_x(F)=U\land\bigwedge_{(p,q)\in P\times Q}(p\lor q).
\]

For every assignment \(a\) to the remaining variables,

\[
a\models D_x(F)\iff\exists b\in\{0,1\}:a[x\mapsto b]\models F .
\]

The forward implication from a model of \(F\) uses the fact that both a positive and a negative clause cannot simultaneously have false remainders. Conversely, set \(x=1\) if any positive remainder is false; set \(x=0\) otherwise. If the first case occurs, every negative remainder is true by the corresponding projected clause. The converse is constructive, with a deterministic recovered bit.

The kernel proofs are raw_project_forward and raw_project_backward. The subsequent canonicalization and witness-recovery proofs establish solve_correct. The proof covers empty clauses, empty formulas, repeated literals and tautologies without assuming satisfiability.

There are \(2n+1\) possible literal slots (including false). The ordered-pair representation has at most \((2n+1)^2\) clauses after canonicalization. The remaining width never exceeds two. A recursive elimination of all variables therefore has polynomial logical work in the explicit input length. The executable packs the symmetric relation into a byte matrix and stores the removed positive row for reverse reconstruction. The proof of the list-based construction's bounded work is binary_polynomial_work.

## 3. Subsumption

If \(p\) is a common remainder of a positive and a negative clause, the resolvent \(p\lor p\) is the unit \(p\). Once that unit has been inserted, any other resolvent containing \(p\) is subsumed. This equality is kernel-checked:

\[
(p\lor p)\land(p\lor q)\equiv p.
\]

The native optimized resolver makes the common-remainder pass first, then omits newly generated pairs already implied by a unit. Existing clauses are not destructively removed by this optimization. The formal local transformations are unit_skip and common_remainder_subsumes. The native machine implementation is independently qualified; local Lean theorems are mathematical statements, not an asserted machine-code refinement proof.

For the former adverse family with \(k\ge0\),

\[
F_k=\bigwedge_{i=1}^{k}(x_0\lor x_i)\land(\neg x_0\lor x_i),
\]

elimination of \(x_0\) yields units \(x_i\). There is no ternary backdoor, no branching on the \(k\) forced bits and no requirement to enumerate assignments. old_adversary_one_leaf and old_adversary_cubic prove the one-leaf count and polynomial packed-work majorant for arbitrary \(k\).

## 4. General mixed-width construction

Select the first variable of every length-three clause, deduplicate and sort. Let \(B\) be this set. Positive unit clauses certify selected bits forced true, leaving \(k\) free selected variables. For each assignment to the free selected variables, remove satisfied clauses and fixed literal occurrences; add unit clauses fixing all selected variables. The residual consists exclusively of binary or shorter clauses. binary_residual_equivalence proves the equality of original models and residual models respecting the selected assignment.

Recursive false-first enumeration and binary projection together compute a valid witness or certify that no witness exists. Theorems generateT_correct and searchT_bound formalize exact correctness and the bound on visited leaves. The selected variables and residuals are derived solely from the explicit input; the process takes no witness as an auxiliary input.

## 5. Preparation, success and total budget

The recovered assignment is emitted as a basis circuit of at most \(n\) X gates, with \(n\) readout bits and a normalized singleton Born ticket. For UNSAT the zero assignment is emitted, and the verifier rejects it. The kernel-checked contract is

\[
\Pr[V(F,Z)=1]=
\begin{cases}1,&F\text{ satisfiable},\\0,&F\text{ unsatisfiable}.\end{cases}
\]

Here the probability applies to the circuit which is constructed after deterministic generation; it does not measure the efficiency of search. The packed-index operation-accounting majorant charges residual construction, matrix scans, pair materialization, recovery, two circuit preparations and validation.

\[
T(F)\le 512\,2^k (L+1)^3 .
\]

For fixed \(d\), if \(2^k\le(L+1)^d\), resolution_generator_final establishes the complete contract and

\[
T(F)\le512(L+1)^{d+3}.
\]

For every binary CNF, \(k=0\), hence the cubic majorant in this logical packed model holds unconditionally. The constants are logical work charges, not CPU-clock measurements. The more conservative explicit list-based bound and the packed arithmetic bound are kept separate in the Lean sources. Rebuilding and scanning finite arrays on a standard machine preserves polynomial implementability for the certified class, but the original transducer formalization has not been bridged by a kernel-checked refinement theorem.

## 6. Universal assertion

The absence of universal branching in the binary class is not a proof of its absence for unrestricted ternary CNF. As an explicit diagnostic for this exact fallback, take

\[
G_k=\bigwedge_{i=1}^{k}\bigwedge_{s,t\in\{0,1\}}
\left(x_i\lor a^{(s)}\lor b^{(t)}\right),
\]

where \(a^{(0)}=a\), \(a^{(1)}=\neg a\), and similarly for \(b\). Each block forces \(x_i=1\): if it is false then the four possible binary sign combinations cover all anchor assignments with a falsified clause. The selected bits are precisely \(x_i\), and no positive singleton is explicitly present. The false-first enumeration in this particular implementation must therefore visit \(2^k\) leaves; only the final all-ones branch is satisfiable. This elementary argument applies to the specified fallback, not to every preprocessing or quantum algorithm. The diagnostic runs are included for k=2,4,8,10.

Consequently the universal hypothesis remains open. Neither the exact correctness of arbitrary-width-three generation, the quadratic clause universe for binary projections, a small prepared output circuit, nor experiments at 2,048 variables imply a uniform polynomial bound for all ternary inputs. The inherited conditional inclusion proof is not invalidated or replaced by this result. No universal theorem has been admitted into Lean.

## 7. Qualification scope

The production computation is ANF64, with an independently rebuilt freestanding x86-64 ELF and no LLVM dependency in the projection route. Existing Studio algorithms and the original optional LLVM backend are unchanged. The adapter marshals the input and executes the native binary or already-qualified original route. It then hands a verified basis witness to the original reversible, tableau, and applicable AXQIR/QVU execution paths. Logical tableau positions do not represent physical quantum devices or arbitrary dense state-vector simulations.

Evidence includes real input/output packets, CNFs, CaDiCaL output, independently checked LRAT for unsatisfiability, reversible forward/inverse traces, native tableau and dense execution artifacts, Lean evaluations and clean rebuild logs. Timing samples are not deterministic artifacts; repeated packets and readouts are.
