import Transport

namespace Transport.Development

/-- The smallest admissible ring; the source is the last cell, so the response wraps. -/
def row (s : Scheme) : List ℚ :=
  let u := update s (1/2) (pulse (2 : ZMod 3))
  [u 0, u 1, u 2]

def cases : List Scheme :=
  [.upwind, .laxFriedrichs, .laxWendroff, .upwindReordered, .stalled, .squared]

/-- Independent hand values, in raw cell order j = 0,1,2. -/
theorem half_cell_rows :
    cases.map row = [[1/2, 0, 1/2], [3/4, 1/4, 0], [3/8, -1/8, 3/4],
      [1/2, 0, 1/2], [0, 0, 1], [1/4, 0, 3/4]] := by decide +kernel

theorem half_cell_displacements :
    cases.map (fun s => displacement (update s (1/2)) (2 : ZMod 3)) =
      [1/2, 1/2, 1/2, 1/2, 0, 1/4] := by decide +kernel

/-- Two occupied cells and two empty cells; the rising edge crosses the periodic seam. -/
def block (j : ZMod 4) : ℚ := if j.val < 2 then 1 else 0

theorem lw_block_overshoots :
    update .laxWendroff (1/2) block 1 = 9/8 ∧
    update .laxWendroff (1/2) block 3 = -1/8 ∧
    variation block = 2 ∧ variation (update .laxWendroff (1/2) block) = 5/2 := by decide +kernel

#eval cases.map fun s => (s, row s, mass (update s (1/2) (pulse (2 : ZMod 3))),
  displacement (update s (1/2)) (2 : ZMod 3))
#eval (variation block, variation (update .laxWendroff (1/2) block))

#print axioms half_cell_rows
#print axioms half_cell_displacements
#print axioms lw_block_overshoots

end Transport.Development
