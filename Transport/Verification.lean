import Transport.Update
import Transport.Specification

namespace Transport

/-- Reference coefficients in displacement order (-1, 0, +1).
The executable branches are written independently in Update.lean. -/
def coefficients (s : Scheme) (ν : ℚ) : Stencil :=
  match s with
  | .upwind | .upwindReordered => ⟨0, 1 - ν, ν⟩
  | .laxFriedrichs => ⟨(1 - ν) / 2, 0, (1 + ν) / 2⟩
  | .laxWendroff => ⟨(ν ^ 2 - ν) / 2, 1 - ν ^ 2, (ν ^ 2 + ν) / 2⟩
  | .stalled => ⟨0, 1, 0⟩
  | .squared => ⟨0, 1 - ν ^ 2, ν ^ 2⟩

variable {N : ℕ} [NeZero N]

theorem sourceIndex_eq (j : ZMod N) (m : ℤ) :
    sourceIndex j m = j - (m : ZMod N) := by
  simp [sourceIndex, ZMod.natCast_zmod_val]

/-- Applies to every state, even signed inputs, and to both sides of the seam. -/
theorem update_represents (s : Scheme) (ν : ℚ) :
    Represents (update (N := N) s ν) (coefficients s ν) := by
  intro u j
  cases s <;> simp [update, sourceIndex_eq, coefficients, Stencil.apply] <;> ring

theorem reordered_eq (ν : ℚ) (u : State N) (j : ZMod N) :
    update .upwindReordered ν u j = update .upwind ν u j := by
  rw [update_represents, update_represents]; rfl

theorem zeroth_moment (s : Scheme) (ν : ℚ) : (coefficients s ν).m₀ = 1 := by
  cases s <;> simp [coefficients, Stencil.m₀] <;> ring

theorem update_mass (s : Scheme) (ν : ℚ) (u : State N) :
    mass (update s ν u) = mass u := by
  rw [mass_formula (update_represents s ν), zeroth_moment, one_mul]

theorem update_constant (s : Scheme) (ν a : ℚ) (j : ZMod N) :
    update s ν (fun _ => a) j = a := by
  rw [constant_formula (update_represents s ν), zeroth_moment, one_mul]

/-- Physical speed is correct for the four valid implementations.
The two remaining branches report their actual (possibly incorrect) first moments. -/
def measuredShift (s : Scheme) (ν : ℚ) : ℚ :=
  match s with
  | .stalled => 0
  | .squared => ν ^ 2
  | _ => ν

theorem first_moment (s : Scheme) (ν : ℚ) :
    (coefficients s ν).m₁ = measuredShift s ν := by
  cases s <;> simp [coefficients, Stencil.m₁, measuredShift] <;> ring

theorem update_displacement (s : Scheme) (ν : ℚ) (hN : 3 ≤ N) (k : ZMod N) :
    displacement (update s ν) k = measuredShift s ν := by
  rw [displacement_eq_m₁ (update_represents s ν) hN, first_moment]

theorem update_nonnegative_iff (s : Scheme) (ν : ℚ) (hN : 3 ≤ N) :
    PreservesNonnegative (update (N := N) s ν) ↔ (coefficients s ν).Nonnegative :=
  preservesNonnegative_iff (update_represents s ν) hN

/-- Precisely the cases with nonnegative coefficients on the closed CFL interval. -/
theorem coefficients_nonnegative_iff (s : Scheme) {ν : ℚ} (h0 : 0 ≤ ν) (h1 : ν ≤ 1) :
    (coefficients s ν).Nonnegative ↔ s ≠ .laxWendroff ∨ ν = 0 ∨ ν = 1 := by
  have hsquare : ν ^ 2 ≤ ν := by nlinarith [mul_nonneg h0 (sub_nonneg.mpr h1)]
  have hs0 : 0 ≤ ν ^ 2 := sq_nonneg _
  cases s with
  | upwind | upwindReordered =>
    simp [coefficients, Stencil.Nonnegative, sub_nonneg.mpr h1, h0]
  | laxFriedrichs =>
    have hm : 0 ≤ (1 - ν) / 2 := by linarith
    have hp : 0 ≤ (1 + ν) / 2 := by linarith
    simp [coefficients, Stencil.Nonnegative, hm, hp]
  | stalled => simp [coefficients, Stencil.Nonnegative]
  | squared =>
    have hc : 0 ≤ 1 - ν ^ 2 := by linarith
    simp [coefficients, Stencil.Nonnegative, hc, hs0]
  | laxWendroff =>
    simp only [coefficients, Stencil.Nonnegative, ne_self_iff_false, false_or]
    constructor
    · intro hn
      by_cases hz : ν = 0
      · exact Or.inl hz
      · right
        by_contra hne
        have ht := lt_of_le_of_ne h0 (Ne.symm hz)
        have hlt := lt_of_le_of_ne h1 hne
        nlinarith [mul_pos ht (sub_pos.mpr hlt), hn.1]
    · rintro (rfl | rfl) <;> norm_num

theorem update_maximum (s : Scheme) (ν : ℚ) (hn : (coefficients s ν).Nonnegative) :
    MaximumPrinciple (update (N := N) s ν) :=
  maximum_of_convex (update_represents s ν) (zeroth_moment s ν) hn

theorem update_tvd (s : Scheme) (ν : ℚ) (hn : (coefficients s ν).Nonnegative) :
    TVD (update (N := N) s ν) :=
  tvd_of_convex (update_represents s ν) (zeroth_moment s ν) hn

end Transport
