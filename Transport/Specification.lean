import Transport.Grid
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum

namespace Transport

structure Stencil where
  minus : ℚ  -- displacement -1, reads the right neighbour
  centre : ℚ
  plus : ℚ   -- displacement +1, reads the left neighbour
  deriving Repr

def Stencil.m₀ (c : Stencil) := c.minus + c.centre + c.plus
def Stencil.m₁ (c : Stencil) := c.plus - c.minus
def Stencil.Nonnegative (c : Stencil) : Prop := 0 ≤ c.minus ∧ 0 ≤ c.centre ∧ 0 ≤ c.plus

variable {N : ℕ}

/-- Reference operator uses addition in the cyclic group, independently of sourceIndex. -/
def Stencil.apply (c : Stencil) (u : State N) (j : ZMod N) : ℚ :=
  c.minus * u (j + 1) + c.centre * u j + c.plus * u (j - 1)

/-- One input-independent triple must represent every input and cell. -/
def Represents (T : State N → State N) (c : Stencil) : Prop :=
  ∀ u j, T u j = c.apply u j

def mass [NeZero N] (u : State N) : ℚ := ∑ j, u j
def variation [NeZero N] (u : State N) : ℚ := ∑ j, |u (j + 1) - u j|

def PreservesNonnegative (T : State N → State N) : Prop :=
  ∀ u, (∀ j, 0 ≤ u j) → ∀ j, 0 ≤ T u j

def MaximumPrinciple (T : State N → State N) : Prop :=
  ∀ (u : State N) (lo hi : ℚ), (∀ j, lo ≤ u j ∧ u j ≤ hi) → ∀ j, lo ≤ T u j ∧ T u j ≤ hi

def TVD [NeZero N] (T : State N → State N) : Prop :=
  ∀ u, variation (T u) ≤ variation u

/-- The signed contributions at displacement +1 and -1 from an impulse at k.
These labels stay local when the impulse straddles the seam. -/
def displacement (T : State N → State N) (k : ZMod N) : ℚ :=
  T (pulse k) (k + 1) - T (pulse k) (k - 1)

def shiftPerm (d : ZMod N) : Equiv.Perm (ZMod N) := Equiv.addRight d

theorem sum_shift [NeZero N] (u : State N) (d : ZMod N) :
    (∑ j, u (j + d)) = ∑ j, u j :=
  Equiv.sum_comp (shiftPerm d) u

variable {T : State N → State N} {c : Stencil}

theorem mass_formula [NeZero N] (h : Represents T c) (u : State N) :
    mass (T u) = c.m₀ * mass u := by
  simp only [mass, h u, Stencil.apply, Finset.sum_add_distrib, ← Finset.mul_sum,
    sub_eq_add_neg, sum_shift, Stencil.m₀]
  ring

theorem constant_formula (h : Represents T c) (a : ℚ) (j : ZMod N) :
    T (fun _ => a) j = c.m₀ * a := by
  rw [h]
  unfold Stencil.apply Stencil.m₀
  ring

/-- Full impulse response, including zero at all other cells. -/
theorem impulse_formula (h : Represents T c) (k j : ZMod N) :
    T (pulse k) j =
      c.minus * pulse (k - 1) j + c.centre * pulse k j + c.plus * pulse (k + 1) j := by
  rw [h]
  simp only [Stencil.apply, pulse, ← eq_sub_iff_add_eq, sub_eq_iff_eq_add]

private theorem small_cast_ne_zero {a : ℕ} (ha : 0 < a) (hlt : a < N) :
    (a : ZMod N) ≠ 0 := by
  intro hz
  exact (not_le_of_gt hlt) (Nat.le_of_dvd ha ((ZMod.natCast_zmod_eq_zero_iff_dvd a N).mp hz))

theorem distinct_neighbours (hN : 3 ≤ N) (k : ZMod N) :
    k - 1 ≠ k ∧ k + 1 ≠ k ∧ k - 1 ≠ k + 1 := by
  have h1 : (1 : ZMod N) ≠ 0 := by
    simpa using (small_cast_ne_zero (N := N) (a := 1) (by decide) (by omega))
  have h2 : (2 : ZMod N) ≠ 0 := by
    simpa using (small_cast_ne_zero (N := N) (a := 2) (by decide) (by omega))
  refine ⟨fun e => h1 ?_, fun e => h1 ?_, fun e => h2 ?_⟩
  · linear_combination -e
  · linear_combination e
  · linear_combination -e

theorem impulse_coefficients (h : Represents T c) (hN : 3 ≤ N) (k : ZMod N) :
    T (pulse k) (k - 1) = c.minus ∧ T (pulse k) k = c.centre ∧
      T (pulse k) (k + 1) = c.plus := by
  obtain ⟨hl, hr, hlr⟩ := distinct_neighbours hN k
  simp [impulse_formula h, pulse, hl, hr, hlr, Ne.symm hl, Ne.symm hr, Ne.symm hlr]

theorem displacement_eq_m₁ (h : Represents T c) (hN : 3 ≤ N) (k : ZMod N) :
    displacement T k = c.m₁ := by
  obtain ⟨hl, _, hr⟩ := impulse_coefficients h hN k
  simp [displacement, Stencil.m₁, hl, hr]

theorem preservesNonnegative_iff (h : Represents T c) (hN : 3 ≤ N) :
    PreservesNonnegative T ↔ c.Nonnegative := by
  constructor
  · intro hp
    have hpulse (j : ZMod N) : 0 ≤ pulse (0 : ZMod N) j := by
      simp only [pulse]; split <;> norm_num
    have H := hp _ hpulse
    obtain ⟨hl, hc, hr⟩ := impulse_coefficients h hN (0 : ZMod N)
    exact ⟨hl ▸ H _, hc ▸ H _, hr ▸ H _⟩
  · rintro ⟨hm, hc, hp⟩ u hu j
    rw [h]
    exact add_nonneg (add_nonneg (mul_nonneg hm (hu _)) (mul_nonneg hc (hu _)))
      (mul_nonneg hp (hu _))

/-- Convex weights give interval preservation. -/
theorem maximum_of_convex (h : Represents T c) (h₀ : c.m₀ = 1) (hn : c.Nonnegative) :
    MaximumPrinciple T := by
  intro u lo hi hu j
  obtain ⟨hm, hc, hp⟩ := hn
  have bound (a b : State N) (hab : ∀ i, a i ≤ b i) : T a j ≤ T b j := by
    rw [h, h]
    exact add_le_add (add_le_add (mul_le_mul_of_nonneg_left (hab _) hm)
      (mul_le_mul_of_nonneg_left (hab _) hc)) (mul_le_mul_of_nonneg_left (hab _) hp)
  constructor
  · simpa only [constant_formula h, h₀, one_mul] using
      bound (fun _ => lo) u (fun i => (hu i).1)
  · simpa only [constant_formula h, h₀, one_mul] using
      bound u (fun _ => hi) (fun i => (hu i).2)

/-- Apply the same stencil to forward differences and use the triangle inequality;
summing over the whole circle includes the seam. -/
theorem tvd_of_convex [NeZero N] (h : Represents T c) (h₀ : c.m₀ = 1) (hn : c.Nonnegative) :
    TVD T := by
  intro u
  let Δ : State N := fun j => u (j + 1) - u j
  let v : State N := fun j => |Δ j|
  have diff (j : ZMod N) : T u (j + 1) - T u j = c.apply Δ j := by
    simp only [h u, Stencil.apply, Δ, add_sub_cancel_right, sub_add_cancel]
    ring
  have bound (j : ZMod N) : |T u (j + 1) - T u j| ≤ T v j := by
    rw [diff, h]
    unfold Stencil.apply
    calc
      _ ≤ |c.minus * Δ (j + 1) + c.centre * Δ j| + |c.plus * Δ (j - 1)| := abs_add_le _ _
      _ ≤ (|c.minus * Δ (j + 1)| + |c.centre * Δ j|) + |c.plus * Δ (j - 1)| :=
        add_le_add_right (abs_add_le _ _) _
      _ = _ := by simp only [v, abs_mul, abs_of_nonneg hn.1,
        abs_of_nonneg hn.2.1, abs_of_nonneg hn.2.2]
  calc
    variation (T u) ≤ mass (T v) := Finset.sum_le_sum fun j _ => bound j
    _ = variation u := by rw [mass_formula h, h₀, one_mul]; rfl

end Transport
