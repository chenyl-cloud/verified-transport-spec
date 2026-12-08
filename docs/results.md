# Evaluation results

## Holdout decisions

Four of the twelve held-out implementations satisfy all their applicable requirements. The other eight have at least one violation. Across the 72 case–property pairs, the reference labels identify 48 satisfied requirements, 15 violations, and 9 pairs outside scope. [Case table](../experiments/holdout/results/cases.md) · [Property results with witness identifiers](../experiments/holdout/results/claims.md) · [Machine-readable scores](../experiments/holdout/results/scores.json)

| Method | Strict false admission | False rejection | Valid case coverage | Faulty case coverage | Faulty cases missed when screening |
|---|---:|---:|---:|---:|---:|
| Fixed examples | 0/8 | 0/4 | 0/4 | 7/8 | 1/8 |
| Seeded randomized tests | 0/8 | 0/4 | 0/4 | 8/8 | 0/8 |
| Exact checks on smooth-wave inputs | 0/8 | 0/4 | 0/4 | 8/8 | 0/8 |
| Combined numerical tests | 0/8 | 0/4 | 0/4 | 8/8 | 0/8 |
| Lean kernel | 0/8 | 0/4 | 4/4 | 8/8 | — |

The fixed, randomized, and grid-refinement suites refuted 13/15, 15/15, and 12/15 violated properties, respectively. The exact grid-refinement checks left H04 constant preservation, H08 nonnegativity, and H11 TVD undetermined. The numerical methods left all 48 satisfied properties undetermined. Lean proved all 48 satisfied properties and refuted all 15 violations. [Scoring definitions](methods.md#scoring)

## Representative cases

- **H06, a valid alternative.** The equal mixture of upwind and Lax–Friedrichs has stencil coefficients (1/8, 1/4, 5/8) at ν = 1/2. The full-domain proof shows the coefficients remain nonnegative, sum to one, and have the required first moment. This certifies all six requirements. [Holdout theory](../experiments/holdout/HoldoutTheory.lean)
- **H09, a remote response.** At N = 5 and ν = 1/2, a pulse at cell 0 returns (3/8, 1/2, 1/8, 0, 0). The difference between the immediate neighbors is 1/2, while the remote coefficient contributes another 1/4 to the unwrapped moment. The far response falsifies the three-point transport requirement. [Fixed witnesses](../experiments/holdout/evidence/fixed/cells.json) · [Formal counterexample](../experiments/holdout/HoldoutCounterexamples.lean)
- **H12, a state-dependent branch.** The fixed suite missed this fault. The first randomized counterexample H12.r00.v used N = 9 and ν = 1/8. The sum changed from −3/4 to −1, and at cell 3 the tested stencil predicts −5/2 while the implementation returned −11/4. The Lean counterexample uses failure of oddness, while a separate theorem establishes TVD for this update. [Randomized witnesses](../experiments/holdout/evidence/random/cells.json) · [Formal counterexamples](../experiments/holdout/HoldoutCounterexamples.lean)
- **H03 and H08, different declarations.** Both undershoot on the last-cell unit pulse at N = 3 and ν = 1/2. H03 returns −1/8 at cell 1, where nonnegativity lies outside its scope. H08 returns −1/12 and violates its nonnegativity and maximum-principle declarations. An additional input refutes H08's TVD declaration. H08 still satisfies the common speed requirement. [Reference cases](reference-labels.md) · [Property table](../experiments/holdout/results/claims.md)

## Smooth-wave observations

The empirical test flagged 26 of 48 grid groups. It flagged seven of eight faulty implementations and none of the four valid implementations. H08 passed all four empirical groups, while exact bounds and variation checks detected its violations. At ν = 1/2 with the signed wave, the H03 L2 orders were 1.9974 and 1.9994. H12 gave orders −0.1120 and −0.0422 and a finest-grid L2 error of 0.57466. The nonnegative offset wave gave H12 orders 0.9741 and 0.9866. [Convergence table](../experiments/holdout/results/wave-convergence.md) · [Full trajectory metrics](../experiments/holdout/evidence/wave/waves.json)

## Recorded computation costs

The reference replay used Ubuntu 22.04 x86-64, Lean 4.19.0, Python 3.10.12, and four Lean threads. CPU seconds add user and system time. These figures describe the reference replay. [Timing records](../experiments/holdout/evidence/)

| Component | Requests or outputs | CPU seconds | Wall seconds |
|---|---|---:|---:|
| Shared preparation, development replay | 5 modules and 26 audited declarations | 19.75 | 21.52 |
| Shared preparation, holdout module | 12 implementations | 1.42 | 1.32 |
| Fixed examples | 1,488 one-step requests | 1.96 | 1.95 |
| Randomized tests | 3,456 one-step requests | 2.80 | 2.75 |
| Grid refinement | 144 trajectories, 8,064 grid updates | 24.81 | 24.71 |
| Holdout kernel evaluation | 3 modules and 63 audited certificates | 19.05 | 13.30 |

The numerical suites totaled 29.57 CPU seconds. The 19.05 CPU seconds for formal evaluation cover three proof modules and their certificate audit. The three proof sources contain 484 lines, including declarations and audit commands. Human time spent developing specifications and proofs was unmeasured. [Proof timings](../experiments/holdout/evidence/formal/)

## Interpretation and scope

On this benchmark the randomized suite alone and the combined numerical suites detected every labeled fault. Lean supplied proofs over all allowed rational states and parameter values for the properties that held. Cases such as H12 and H08 illustrate the separate roles of signed inputs, exact property checks, and empirical wave diagnostics. The observed detection rates apply to these twelve implementations. The theorems concern exact rational updates on periodic grids at constant velocity. [Mathematical domain](specification.md) · [Test design](methods.md)
