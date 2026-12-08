import Transport.Grid

namespace Transport

inductive Scheme
  | upwind | laxFriedrichs | laxWendroff | upwindReordered | stalled | squared
  deriving Repr, DecidableEq

/-- Public executable one-step operator. All proofs and examples target this function. -/
def update {N : ℕ} (s : Scheme) (ν : ℚ) (u : State N) (j : ZMod N) : ℚ :=
  let left := u (sourceIndex j 1)
  let centre := u j
  let right := u (sourceIndex j (-1))
  match s with
  | .upwind => centre - ν * (centre - left)
  | .laxFriedrichs => (left + right) / 2 - ν * (right - left) / 2
  | .laxWendroff =>
      centre - ν * (right - left) / 2 + ν ^ 2 * (right - 2 * centre + left) / 2
  | .upwindReordered => ν * left + (1 - ν) * centre
  | .stalled => centre
  | .squared => centre - ν ^ 2 * (centre - left)

end Transport
