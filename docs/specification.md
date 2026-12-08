# Mathematical specification

## Domain and coordinate convention

The state is a rational-valued function on a periodic grid of N cells, with N ≥ 3. The domain has length 1 and spacing 1/N. The velocity is a positive constant and the Courant number ν lies in [0, 1]. Positive displacement points toward increasing indices. The implementation computes a periodic source index using integer remainder, and the specification expresses the same index with arithmetic in ZMod N. Physical mass equals the sum of all cell values divided by N. [Grid representation](../Transport/Grid.lean) · [Executable update](../Transport/Update.lean)

For fixed N and ν, the transport requirement calls for a single stencil with rational coefficients c₋, c₀, c₊. At index j it maps a state u to c₋u(j+1) + c₀u(j) + c₊u(j−1), with periodic indexing. The coefficients apply to every state and index. The stencil moments are M₀ = c₋ + c₀ + c₊ and M₁ = c₊ − c₋. M₁ uses local unwrapped coordinates at the pulse, so the same convention applies across the periodic seam. [Stencil and moment definitions](../Transport/Specification.lean)

| Property | Requirement |
|---|---|
| Mass conservation | The grid sum is invariant in one step for every state. |
| Constant preservation | A spatially constant state retains its value. |
| Transport speed | A single three-point stencil represents the update and M₁ = ν. |
| Nonnegativity | A nonnegative state remains nonnegative. |
| Discrete maximum principle | Every interval containing the input also contains the output. |
| Periodic TVD | The sum of absolute nearest-neighbor differences, including the seam, is nonincreasing. |

The first three requirements apply to all holdout implementations. Nonnegativity, the maximum principle, and TVD apply according to the implementation's prior declaration. H03, H04, and H10 leave these three shape properties outside their scope. [Machine-readable applicability](../experiments/holdout/reference/applicability.json)

## Theorem chain

1. A periodic shift permutes the grid. For a represented stencil, the output sum equals the input sum multiplied by M₀. Thus M₀ = 1 gives both mass conservation and constant preservation.
2. The executable development updates equal their independently written three-point templates at every input and index. The Lean development also proves that a rearranged upwind expression equals the original upwind expression.
3. Since N ≥ 3, the offsets −1, 0, and +1 are distinct. A unit pulse recovers its three coefficients and has zero response elsewhere. M₁ then gives the signed local displacement for the represented stencil.
4. For a represented stencil on this grid, preservation of nonnegativity is equivalent to nonnegativity of all three coefficients. Nonnegative coefficients summing to one also imply the maximum principle and periodic TVD. Within [0, 1], Lax–Wendroff preserves nonnegativity for all states at ν = 0 and ν = 1. [Generic theorems](../Transport/Specification.lean) · [Implementation proofs](../Transport/Verification.lean)

## Development examples

At N = 3 and ν = 1/2, a unit pulse at the last cell crosses the periodic seam. The first four development implementations have displacement 1/2. The stationary and squared-Courant variants have displacement 0 and 1/4, even though they conserve mass.

| Implementation | Output in indices 0, 1, 2 | Grid sum | Local displacement |
|---|---|---:|---:|
| Upwind | (1/2, 0, 1/2) | 1 | 1/2 |
| Lax–Friedrichs | (3/4, 1/4, 0) | 1 | 1/2 |
| Lax–Wendroff | (3/8, −1/8, 3/4) | 1 | 1/2 |
| Rearranged upwind | (1/2, 0, 1/2) | 1 | 1/2 |
| Stationary variant | (0, 0, 1) | 1 | 0 |
| Squared-Courant upwind | (1/4, 0, 3/4) | 1 | 1/4 |

For Lax–Wendroff with N = 4, ν = 1/2, and initial state (1, 1, 0, 0), the output reaches 9/8 and −1/8 and increases periodic total variation from 2 to 5/2. These development examples use exact rational arithmetic. [Lean examples](../experiments/development/Examples.lean) · [Executable output](../experiments/development/evidence/examples.log)
