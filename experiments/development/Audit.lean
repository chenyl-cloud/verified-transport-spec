import Transport
import Lean.Util.FoldConsts

open Lean Elab Command in
run_cmd
  let env ← getEnv
  let mut rows : Array String := #[]
  for (name, info) in env.constants.toList do
    if (`Transport).isPrefixOf name && !name.isInternal && info.isTheorem then
      let deps := info.getUsedConstantsAsSet.toList.filter fun n => (`Transport).isPrefixOf n
      let names := (deps.map toString).mergeSort
      rows := rows.push (toString name ++ " <- " ++ String.intercalate ", " names)
  for row in rows.qsort (· < ·) do
    logInfo m!"{row}"

-- Include both generic proofs and the conclusions instantiated at the public operator.
#print axioms Transport.sourceIndex_eq
#print axioms Transport.shiftPerm
#print axioms Transport.sum_shift
#print axioms Transport.update_represents
#print axioms Transport.reordered_eq
#print axioms Transport.mass_formula
#print axioms Transport.constant_formula
#print axioms Transport.zeroth_moment
#print axioms Transport.update_mass
#print axioms Transport.update_constant
#print axioms Transport.distinct_neighbours
#print axioms Transport.impulse_formula
#print axioms Transport.impulse_coefficients
#print axioms Transport.displacement_eq_m₁
#print axioms Transport.first_moment
#print axioms Transport.update_displacement
#print axioms Transport.preservesNonnegative_iff
#print axioms Transport.coefficients_nonnegative_iff
#print axioms Transport.update_nonnegative_iff
#print axioms Transport.maximum_of_convex
#print axioms Transport.update_maximum
#print axioms Transport.tvd_of_convex
#print axioms Transport.update_tvd
