import Transport.Grid

namespace Transport.Holdout

/-- Identifiers for the twelve held-out implementations. -/
inductive HoldoutCase
  | H01 | H02 | H03 | H04 | H05 | H06
  | H07 | H08 | H09 | H10 | H11 | H12
  deriving Repr, DecidableEq

def allCases : List HoldoutCase :=
  [.H01, .H02, .H03, .H04, .H05, .H06, .H07, .H08, .H09, .H10, .H11, .H12]

/-- Executable one-step map for the holdout study.
    Parameter domain: N ≥ 3, 0 ≤ ν ≤ 1. -/
def holdoutUpdate {N : ℕ} (h : HoldoutCase) (ν : ℚ) (u : State N) (j : ZMod N) : ℚ :=
  let left := u (sourceIndex j 1)
  let centre := u j
  let right := u (sourceIndex j (-1))
  let left2 := u (sourceIndex j 2)
  match h with
  | .H01 =>
      let fR := (ν * (centre + right) - ν * (right - centre)) / 2
      let fL := (ν * (left + centre) - ν * (centre - left)) / 2
      centre - (fR - fL)
  | .H02 =>
      (left + right) / 2 + ν * (right - left) / 2
  | .H03 =>
      let uR := (centre + right) / 2 - ν * (right - centre) / 2
      let uL := (left + centre) / 2 - ν * (centre - left) / 2
      centre - ν * (uR - uL)
  | .H04 =>
      centre - ν * (right - left) / 2 + ν ^ 2 * (right - centre + left) / 2
  | .H05 =>
      let l := if j.val = 0 then centre else left
      centre - ν * (centre - l)
  | .H06 =>
      centre - ν * (right - left) / 2 + (1 + ν) * (right - 2 * centre + left) / 4
  | .H07 =>
      (left + right) / 2 - ν * (right - left) / 4
  | .H08 =>
      centre - ν * (centre - left) - ν * (1 - ν) * (right - 2 * centre + left) / 3
  | .H09 =>
      (1 - ν) * centre + ν * left + ν * (1 - ν) * (left2 - centre) / 2
  | .H10 =>
      centre - ν * (right - left) / 2 + (ν + ν ^ 2) * (right - 2 * centre + left) / 4
  | .H11 =>
      let l := if j.val = 0 then right else left
      centre - ν * (centre - l)
  | .H12 =>
      if centre < 0 ∧ left < 0 then centre
      else centre - ν * (centre - left)

end Transport.Holdout
