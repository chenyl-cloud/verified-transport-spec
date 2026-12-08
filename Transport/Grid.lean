import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Order.Field.Rat

namespace Transport

/-- Values at cell centres on the unit periodic grid with spacing 1/N. -/
abbrev State (N : ℕ) := ZMod N → ℚ

/-- The application reads input j-m. Signed remainder handles both seams. -/
def sourceIndex {N : ℕ} (j : ZMod N) (m : ℤ) : ZMod N :=
  (((j.val : ℤ) - m) % (N : ℤ) : ℤ)

def pulse {N : ℕ} (k : ZMod N) : State N :=
  fun j => if j = k then 1 else 0

end Transport
