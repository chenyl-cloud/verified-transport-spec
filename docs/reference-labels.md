# Holdout reference cases

The applicability and reference tables were prepared separately from the evaluated judgments. The six columns use the definitions in the specification. For coefficient tuples, the order is c₋, c₀, c₊. A pulse is a unit value at the stated cell with zero at all other cells. [Specification](specification.md) · [Applicability data](../experiments/holdout/reference/applicability.json) · [Reference labels](../experiments/holdout/reference/labels.json)

| Case | Implementation or fault | Reference reasoning and representative counterexample |
|---|---|---|
| H01 | Upwind flux-difference implementation | The coefficients are ⟨0, 1 − ν, ν⟩. The scheme satisfies all six properties. |
| H02 | Reversed advection sign | The coefficients are ⟨(1 + ν)/2, 0, (1 − ν)/2⟩. The moment is −ν. At N = 3 and ν = 1/2, a pulse at cell 0 has displacement −1/2. |
| H03 | Two-step Lax–Wendroff implementation | The coefficients are ⟨(ν² − ν)/2, 1 − ν², (ν² + ν)/2⟩. Mass, constants, and speed satisfy the specification. Its −1/8 pulse undershoot at N = 3 and ν = 1/2 falls outside the declared properties. |
| H04 | Missing factor of two in the dissipation term | The center coefficient is 1 − ν²/2 with the same side coefficients as H03. The moment is ν. At N = 3 and ν = 1/2, each entry of the constant unit state becomes 9/8 and the grid sum becomes 27/8. |
| H05 | Periodic seam clamped to cell zero | At N = 3 and ν = 1/2, the pulse at cell 2 has output sum 1/2 and local displacement zero. The remaining convex one-sided updates retain the maximum principle, nonnegativity, and TVD. |
| H06 | Equal mixture of upwind and Lax–Friedrichs | The coefficients are ⟨(1 − ν)/4, (1 − ν)/2, (1 + 3ν)/4⟩. They remain nonnegative with M₀ = 1 and M₁ = ν. |
| H07 | Advection term scaled by one half | The coefficients are ⟨(2 − ν)/4, 0, (2 + ν)/4⟩. At ν = 1/2 the moment is 1/4, and at ν = 1 it is 1/2. |
| H08 | Incorrect declarations of shape preservation | With d = ν(1 − ν)/3 the coefficients are ⟨−d, 1 − ν + 2d, ν − d⟩. At N = 3 and ν = 1/2, a pulse at cell 2 gives −1/12 at cell 1. At N = 4 and ν = 1/2, (1, 1, 0, 0) increases total variation from 2 to 7/3. |
| H09 | Remote source at offset two | At N = 3 and ν = 1/2, the local displacement of a pulse at cell 0 is 3/8. At N = 5 with the same pulse, the remote cell 2 receives 1/8. The three-point local reading is 1/2 and the unwrapped first moment of the full response is 3/4. |
| H10 | Alternative three-point scheme with modified dissipation | The coefficients are ⟨(ν² − ν)/4, 1 − (ν + ν²)/2, (3ν + ν²)/4⟩. The common properties hold. At N = 3 and ν = 1/2, the −1/16 undershoot falls outside the declared properties. |
| H11 | Wrong neighbor at the periodic seam | At N = 3 and ν = 1/2, a pulse at cell 1 gives grid sum 3/2, and a pulse at cell 2 has zero local displacement. At N = 4 and ν = 1, a pulse at cell 1 produces (1, 0, 1, 0), whose total variation is 4. |
| H12 | Update depends on the sign of adjacent states | At N = 3 and ν = 1/2, (−1, −2, 0) maps to (−1/2, −2, −1), changing the sum from −3 to −7/2. The update violates the fixed linear stencil requirement, while the one-sided increment form retains TVD. |

The [property-level results](../experiments/holdout/results/claims.md) list every reference label with the corresponding numerical witnesses and formal certificate.
