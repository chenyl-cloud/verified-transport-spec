# Evaluation methods

The benchmark uses twelve held-out implementations under the same parameter domain and property definitions. The implementations and their property applicability were specified separately from the development examples. The study recorded the four methods' judgments and evidence before consulting the independent reference labels. Both the original judgments and the reference labels form part of this artifact. [Specification](specification.md) · [Verification record](verification.md) · [Holdout source](../experiments/holdout/reference/HoldoutCases.lean)

Each numerical run calls the same public rational update used in the Lean theorems, Transport.Holdout.holdoutUpdate. The driver parses an input state, executes the requested number of steps, and writes the first and final states. All grid updates use rational arithmetic. [Driver](../experiments/holdout/Driver.lean) · [Numerical tests](../experiments/holdout/numerical.py)

## Fixed examples

The fixed suite uses N = 3, 5, and 8 and ν ∈ {0, 1/4, 1/2, 1}. It covers constant states of both signs, zero plateaus, signed states, unit pulses at every position, and transport across the periodic seam. Pulse responses test the remote coefficients and the local first moment. The same coefficients also predict each tested state's pointwise output. There are 1,488 one-step requests across all implementations. [Fixed-suite evidence](../experiments/holdout/evidence/fixed/)

## Randomized property tests

The randomized suite uses Python's standard generator with seed 20261206. Each implementation receives the same 48 groups. Grid sizes are drawn from {3, 4, 5, 7, 9} and ν from {0/8, …, 8/8}. Groups include nonnegative and signed inputs, their combinations, signed constants, and pulses at sampled positions. The checks include additivity and oddness alongside the other applicable numerical properties. The suite produces 3,456 one-step requests and records the first counterexample for each refuted claim. [Randomized evidence](../experiments/holdout/evidence/random/)

## Grid refinement and smooth-wave diagnostics

We compare cell-center values with the analytic translation at velocity 1 and final time T = 1/4. The grids have N = 32, 64, and 128 cells. The Courant numbers 1/4 and 1/2 require N and N/2 steps, respectively. The input profiles are sin(2πx) and 1 + sin(2πx). Initial cell values are rounded to the rational lattice with spacing 2⁻⁴⁰. Subsequent updates use exact rationals. The 144 trajectories account for 8,064 whole-grid updates.

The exact checks cover applicable bounds, mass, and total variation at the first and final steps. The speed check uses rational elimination on the first-step cell values to test the feasibility of a three-point stencil with M₁ = ν. No pure constant states occur in this suite. Separately, the analytic comparison uses binary64 arithmetic to measure L1, L2, and L∞ errors, orders between adjacent grids, and fundamental-mode phase error. A grid group passes the empirical diagnostic if both L2 orders are at least 0.5 and the absolute phase error on the finest grid is at most π/8. The diagnostic also requires a defined phase. [Trajectory metrics](../experiments/holdout/evidence/wave/waves.json) · [Convergence table](../experiments/holdout/results/wave-convergence.md)

## Lean kernel evaluation

The formal evaluation uses the fixed Lean 4.19.0 toolchain and mathlib revision. Its theorem statement quantifies over all legal N, rational ν in [0, 1], and states in the property's declared domain. Each applicable pair has a theorem proving the claim or proving its negation. The replay audits the transitive axioms of each certificate. [Formal statements](../experiments/holdout/HoldoutTheory.lean) · [Counterexamples](../experiments/holdout/HoldoutCounterexamples.lean) · [Certificates](../experiments/holdout/HoldoutCertificates.lean)

## Scoring

P means proved, R means refuted, U means undetermined, and NA means outside scope. A numerical result without a counterexample is U. A case is refuted when at least one applicable property is refuted and is proved when all applicable properties are proved. Other applicable cases remain undetermined. The combined numerical judgment is a refutation if any of the three numerical suites supplies a counterexample.

Strict false admission counts a proved result among faulty cases. False rejection counts a refuted result among valid cases. Coverage counts P or R in each reference class. Under the separate screening rule, a case passes if the method produces no counterexample, so a faulty case that remains U contributes to the screening miss rate. Property-level scores use the corresponding label classes. The nine NA pairs are excluded from those denominators. Empirical convergence flags are reported separately from exact refutations. [Reference labels](reference-labels.md) · [Scoring implementation](../experiments/holdout/score.py)
