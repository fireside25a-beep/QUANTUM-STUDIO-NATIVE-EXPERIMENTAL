# Quantum AXIOM 2.6.10 | Reversible phase oracle and coherent amplification

## Scope

This additive research release integrates a formula-dependent clean phase oracle with the existing Studio native execution route. The new ANF64 program composes the gate stream; the original reversible predicate compiler supplies the oracle and the original AXQIR compiler and QVU executor process the output. The host adapter provides serialization and deterministic circuit construction, not a SAT-solving core. The original LLVM option is unmodified.

### Exact mathematical result

Let \(F\) be a three-CNF formula on \(n\) Boolean variables, \(N=2^n\), \(M=\#\operatorname{SAT}(F)\), and \(K=N-M\). The reversible predicate computes

\[
U_F|x,b,0\rangle=|x,b\oplus F(x),0\rangle.
\]

Computing the predicate, applying a phase flip to its marker, and reversing the computation produces \(U_F^{-1}Z_bU_F\), which marks satisfying basis states with a minus sign and restores every auxiliary register. The diffusion circuit is reflection about the uniform state. A global sign correction is included in the emitted circuit so signed amplitudes agree with the reference.

Set \((a_0,b_0)=(1,1)\). For each complete oracle-reflection round,

\[
\begin{pmatrix}a_{t+1}\\b_{t+1}\end{pmatrix} =
\begin{pmatrix}K-M & 2K\\-2M & K-M\end{pmatrix}
\begin{pmatrix}a_t\\b_t\end{pmatrix}.
\]

The basis amplitude at round \(t\) is \(a_t/N^{t+1/2}\) on the marked sector and \(b_t/N^{t+1/2}\) elsewhere. The exact norm identity and success probability are

\[
Ma_t^2+Kb_t^2=N^{2t+1},\qquad
p_t(F)=\frac{Ma_t^2}{N^{2t+1}}.
\]

These equations are established by Lean using integer arithmetic, finite sums over the actual three-CNF evaluation predicate, and induction over rounds. They do not require floating-point arithmetic or an oracle for the model count. The model count occurs in the mathematical analysis, not in the native scheduling input. In particular, if \(K=3M\), the single-round success probability is exactly one. Two instances of this class are present in the executed corpus.

For one marked state, Lean proves the exact inequality

\[
Np_t(F)\le (4t+1)^2.
\]

For any two polynomial majorants \(p,q\), the existing explicit-encoding diagonal constructs a satisfiable unique-solution formula for which every \(t\le p(L)\) satisfies \(q(L)p_t(F)<1\). Thus uniform initialization followed by this specific oracle-reflection iteration, even with formula-dependent choices of polynomially many rounds, cannot guarantee inverse-polynomial success on all satisfiable formulas. This is a result about this construction, not a general lower bound for arbitrary formula-dependent quantum generators. The phase oracle evaluates a supplied assignment; it does not decide whether a witness exists.

### Complexity consequence

The original witness-generator hypothesis and complexity-class definitions are unchanged. The aggregate theorem imports the earlier conditional result:

\[
\mathcal H_{\mathrm{poly}}\Rightarrow
\mathrm{NP}\cup\mathrm{coNP}\subseteq\mathrm{BQP}.
\]

Within the repository's explicit finite-machine definitions, the Lean statement quantifies the uniform Cook–Levin and measured-to-circuit compilation interfaces. The new theorem does not instantiate these interfaces or prove the universal witness-generator hypothesis. No equality or separation of P, NP, coNP and BQP follows from the executed experiments.

## Native execution contract

The AQAMP1 binary input contains seven unsigned 64-bit words identifying the data width, total width, output marker, oracle block length, diffusion block length, and round count. Primitive records encode X, CX, CCX, H and Z. The native emitter validates the packet and produces the initial Hadamard layer followed by the requested number of complete oracle-diffusion rounds. For \(o\) oracle records and \(d\) diffusion records the exact emitted count is \(n+t(2o+1+d)\). No solution or SAT result is passed into its ABI. An explicitly empty circuit is lowered to two cancelling X gates for the inherited AXQIR ABI. H, CX and CCX decomposition and phase lowering are performed by the retained Studio path; QVU is a fixed-point classical simulator. The formula-level Lean denotation and the native executable are cross-checked independently; this is not a machine-code refinement proof.

## Executed verification

| Test | Result |
|---|---:|
| General Lean theorems, recompiled with trust zero | 22 |
| Concrete Lean case theorems, kernel computed | 135 |
| Formulas, including empty, contradictory, non-affine and unique-solution cases | 27 |
| Native QVU forward runs, each replayed byte-identically | 108 |
| Native full-circuit inverse echoes, each replayed byte-identically | 27 |
| Exhaustive small-formula oracle assignments | 190 |
| Additional wide bit-sliced oracle assignments | 192 |
| CaDiCaL 2.1.2 outcomes | 27 |
| Independent CakeLPR UNSAT certificates | 3 |
| Exact integer sector checks at widths up to 2,048 | 78 |
| Malformed native packets rejected without output | 6 |
| Maximum QVU amplitude error | 5.626190512521913e-7 |
| Maximum QVU inverse echo error | 9.67970824695648e-7 |
| Maximum residual auxiliary probability | 2.7159177684588087e-12 |

The wide native planner emitted 75,731 primitive gate records for 2,047 data positions and 75,768 for 2,048 data positions, including reversible compute, marker phase, uncompute and diffusion. The total allocated logical wire counts in those schedules are 8,184 and 8,188 respectively. The original bit-sliced reversible engine checked 64 assignments per wide case in both directions. These are explicit gate schedules and classical reversible executions, not dense state-vector simulations at those widths or measurements from physical quantum hardware.

The full-state integer reference, independent SAT decisions, LRAT proof checks, native planner outputs, native QVU traces, oracle forward/inverse arrays, compiled Lean objects, and exact-rebuild logs are included.

## Reproduction

Keep the existing original Studio publication and the 2.6.6 through 2.6.9 formal modules alongside this addition. Lean 4.19.0 is required. Run the following from this release directory:

~~~sh
BASE=../Quantum_AXIOM_Hpoly_Publication_2.6.3
RES=../Quantum_AXIOM_Hpoly_2.6.6_Resolution_Closure
DIA=../Quantum_AXIOM_Hpoly_2.6.7_Diagonal_Final
BLO=../Quantum_AXIOM_Hpoly_2.6.8_Block_Contraction
COH=../Quantum_AXIOM_Hpoly_2.6.9_Coherent_Uniformity
LEAN=/path/to/lean ./tests/recheck.sh "$RES" "$DIA" "$BLO" "$COH" "$BASE"
python3 tests/verify_amplification.py "$BASE" /tmp/axiom-amplification-replay
~~~

The recheck compares the compiled Lean objects and native planner byte-for-byte with the distributed artifacts. All generated laboratory evidence is separated from the source implementation.

**Research status:** the reversible oracle, exact amplitude recurrence, conditional density result and algorithm-specific probability bound are closed. The unrestricted uniform polynomial witness-generator hypothesis is not established.
