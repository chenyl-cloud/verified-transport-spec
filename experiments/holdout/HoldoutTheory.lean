import HoldoutCases
import Transport

namespace Transport.Blind

open Holdout

inductive Property | Mass | Constant | Speed | Nonnegative | Maximum | TVD

def AtGrid {N : ℕ} [NeZero N] (p : Property) (ν : ℚ) (T : State N → State N) : Prop :=
  match p with
  | .Mass => ∀ u, mass (T u) = mass u
  | .Constant => ∀ a j, T (fun _ => a) j = a
  | .Speed => ∃ c : Stencil, Represents T c ∧ c.m₁ = ν
  | .Nonnegative => PreservesNonnegative T
  | .Maximum => MaximumPrinciple T
  | .TVD => Transport.TVD T

def Claim (h : HoldoutCase) (p : Property) : Prop :=
  ∀ (N : ℕ) [NeZero N], 3 ≤ N → ∀ ν : ℚ, 0 ≤ ν → ν ≤ 1 →
    AtGrid p ν (holdoutUpdate (N := N) h ν)

/-- Independently expanded coefficients, ordered by *output* displacement. -/
def weights (h : HoldoutCase) (v : ℚ) : Stencil :=
  match h with
  | .H01 => ⟨0, 1-v, v⟩
  | .H02 => ⟨(1+v)/2, 0, (1-v)/2⟩
  | .H03 => ⟨(v^2-v)/2, 1-v^2, (v^2+v)/2⟩
  | .H04 => ⟨(v^2-v)/2, 1-v^2/2, (v^2+v)/2⟩
  | .H06 => ⟨(1-v)/4, (1-v)/2, (1+3*v)/4⟩
  | .H07 => ⟨(2-v)/4, 0, (2+v)/4⟩
  | .H08 => let d := v*(1-v)/3; ⟨-d, 1-v+2*d, v-d⟩
  | .H10 => let d := (v+v^2)/4; ⟨d-v/2, 1-2*d, d+v/2⟩
  | _ => ⟨0,0,0⟩

def stationary : HoldoutCase → Bool
  | .H05 | .H09 | .H11 | .H12 => false
  | _ => true

variable {h : HoldoutCase} {N : ℕ} [NeZero N]

theorem three (hs : stationary h = true) (v : ℚ) :
    Represents (holdoutUpdate (N := N) h v) (weights h v) := by
  intro u j
  cases h <;> simp_all [stationary, holdoutUpdate, weights, Stencil.apply, sourceIndex_eq] <;> ring

theorem normalized (hs : stationary h = true) (hh : h ≠ .H04) (v : ℚ) :
    (weights h v).m₀ = 1 := by
  cases h <;> simp_all [stationary, weights, Stencil.m₀] <;> ring

theorem moment (hs : stationary h = true) (ha : h ≠ .H02) (hb : h ≠ .H07) (v : ℚ) :
    (weights h v).m₁ = v := by
  cases h <;> simp_all [stationary, weights, Stencil.m₁] <;> ring

theorem convexWeights (hh : h ∈ [.H01,.H02,.H06,.H07]) {v : ℚ} (hl : 0 ≤ v) (hu : v ≤ 1) :
    (weights h v).Nonnegative := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hh
  rcases hh with rfl | rfl | rfl | rfl <;>
    simp only [weights, Stencil.Nonnegative] <;> exact ⟨by linarith, by linarith, by linarith⟩

theorem massThree (hs : stationary h = true) (hh : h ≠ .H04) : Claim h .Mass := by
  intro N _ _ ν _ _ u
  rw [mass_formula (three hs ν), normalized hs hh, one_mul]

theorem constThree (hs : stationary h = true) (hh : h ≠ .H04) : Claim h .Constant := by
  intro N _ _ ν _ _ a j
  rw [constant_formula (three hs ν), normalized hs hh, one_mul]

theorem speedThree (hs : stationary h = true) (ha : h ≠ .H02) (hb : h ≠ .H07) : Claim h .Speed := by
  intro N _ _ ν _ _
  exact ⟨_, three hs ν, moment hs ha hb ν⟩

theorem nonnegThree (hs : stationary h = true) (hh : h ∈ [.H01,.H02,.H06,.H07]) :
    Claim h .Nonnegative := by
  intro N _ hN ν hl hu
  exact (preservesNonnegative_iff (three hs ν) hN).2 (convexWeights hh hl hu)

theorem maxThree (hs : stationary h = true) (hc : h ≠ .H04) (hh : h ∈ [.H01,.H02,.H06,.H07]) :
    Claim h .Maximum := by
  intro N _ _ ν hl hu
  exact maximum_of_convex (three hs ν) (normalized hs hc ν) (convexWeights hh hl hu)

theorem tvdThree (hs : stationary h = true) (hc : h ≠ .H04) (hh : h ∈ [.H01,.H02,.H06,.H07]) :
    Claim h .TVD := by
  intro N _ _ ν hl hu
  exact tvd_of_convex (three hs ν) (normalized hs hc ν) (convexWeights hh hl hu)

/-- H09 has a convex three-term row centred one cell further left. -/
def w9 (v : ℚ) : Stencil :=
  let d := v*(1-v)/2
  ⟨1-v-d, v, d⟩

theorem row9 (v : ℚ) (u : State N) :
    holdoutUpdate .H09 v u = fun j => (w9 v).apply u (j-1) := by
  funext j
  have h2 : j - 1 - 1 = j - 2 := by ring
  simp [holdoutUpdate, w9, Stencil.apply, sourceIndex_eq, h2]
  ring

theorem norm9 (v : ℚ) : (w9 v).m₀ = 1 := by simp [w9, Stencil.m₀]; ring

theorem convex9 {v : ℚ} (hl : 0 ≤ v) (hu : v ≤ 1) : (w9 v).Nonnegative := by
  have hp := mul_nonneg (sub_nonneg.mpr hu) (show 0 ≤ 1-v/2 by linarith)
  exact ⟨by dsimp [w9]; nlinarith, hl, by dsimp [w9]; nlinarith [mul_nonneg hl (sub_nonneg.mpr hu)]⟩

theorem trMass (u : State N) (d : ZMod N) : mass (fun j => u (j+d)) = mass u := sum_shift u d

theorem trTV (u : State N) (d : ZMod N) : variation (fun j => u (j+d)) = variation u := by
  unfold variation
  have r (j : ZMod N) : j + 1 + d = j + d + 1 := add_right_comm _ _ _
  simp only [r]
  exact sum_shift (fun j => |u (j+1)-u j|) d

omit [NeZero N] in
theorem repSelf (c : Stencil) : Represents (N := N) c.apply c := fun _ _ => rfl

theorem mass9 : Claim .H09 .Mass := by
  intro N _ _ v _ _ u
  simp only [row9, sub_eq_add_neg]
  exact (trMass ((w9 v).apply u) (-1)).trans (by rw [mass_formula (repSelf _), norm9, one_mul])

theorem const9 : Claim .H09 .Constant := by
  intro N _ _ v _ _ a j
  simp only [row9]
  simpa only [norm9, one_mul] using constant_formula (repSelf (w9 v)) a (j-1)

theorem nonneg9 : Claim .H09 .Nonnegative := by
  intro N _ hN v hl hu u hp j
  rw [row9]
  exact (preservesNonnegative_iff (repSelf _) hN).2 (convex9 hl hu) u hp _

theorem max9 : Claim .H09 .Maximum := by
  intro N _ _ v hl hu u lo hi hb j
  rw [row9]
  exact maximum_of_convex (repSelf _) (norm9 v) (convex9 hl hu) u lo hi hb _

theorem tvd9 : Claim .H09 .TVD := by
  intro N _ _ v hl hu u
  simp only [row9, sub_eq_add_neg]
  rw [trTV ((w9 v).apply u) (-1)]
  exact tvd_of_convex (repSelf _) (norm9 v) (convex9 hl hu) u

/-- H05 and H12 have potentially data-dependent one-sided mixing weights.
H11 also has convex rows, but its seam selects the right neighbour. -/
def mixWeight (h : HoldoutCase) (v : ℚ) (u : State N) (j : ZMod N) : ℚ :=
  if (h = .H05 ∧ j.val = 0) ∨ (h = .H12 ∧ u j < 0 ∧ u (j-1) < 0) then 0 else v

def pick (h : HoldoutCase) (j : ZMod N) : ZMod N :=
  if h = .H11 ∧ j.val = 0 then j+1 else j-1

theorem rowMix (hh : h ∈ [.H05,.H11,.H12]) (v : ℚ) (u : State N) (j : ZMod N) :
    holdoutUpdate h v u j = (1-mixWeight h v u j)*u j + mixWeight h v u j*u (pick h j) := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hh
  rcases hh with rfl | rfl | rfl <;>
    simp [holdoutUpdate, mixWeight, pick, sourceIndex_eq] <;> split_ifs <;> ring

omit [NeZero N] in
theorem mixBounds {v : ℚ} (hl : 0 ≤ v) (hu : v ≤ 1) (u : State N) (j : ZMod N) :
    0 ≤ mixWeight h v u j ∧ mixWeight h v u j ≤ 1 := by
  unfold mixWeight
  split <;> simp_all

theorem maxMix (hh : h ∈ [.H05,.H11,.H12]) : Claim h .Maximum := by
  intro N _ _ v hv hv' u lo hi hb j
  let w := mixWeight h v u j
  obtain ⟨w0,w1⟩ := mixBounds (h := h) hv hv' u j
  rw [rowMix hh]
  change lo ≤ (1-w)*u j+w*u (pick h j) ∧ (1-w)*u j+w*u (pick h j) ≤ hi
  have hw : 0 ≤ 1-w := sub_nonneg.mpr w1
  have hl := add_le_add (mul_le_mul_of_nonneg_left (hb j).1 hw)
    (mul_le_mul_of_nonneg_left (hb (pick h j)).1 w0)
  have hu := add_le_add (mul_le_mul_of_nonneg_left (hb j).2 hw)
    (mul_le_mul_of_nonneg_left (hb (pick h j)).2 w0)
  change (1-w)*lo+w*lo ≤ _ at hl
  change _ ≤ (1-w)*hi+w*hi at hu
  constructor <;> linarith only [hl, hu]

theorem constMix (hh : h ∈ [.H05,.H11,.H12]) : Claim h .Constant := by
  intro N _ _ v _ _ a j
  rw [rowMix hh]; ring

theorem nonnegMix (hh : h ∈ [.H05,.H11,.H12]) : Claim h .Nonnegative := by
  intro N _ _ v hv hv' u hu j
  rw [rowMix hh]
  obtain ⟨h0,h1⟩ := mixBounds (h := h) hv hv' u j
  exact add_nonneg (mul_nonneg (sub_nonneg.mpr h1) (hu _)) (mul_nonneg h0 (hu _))

theorem tvdMix (hh : h ∈ [.H05,.H11,.H12]) (hx : h ≠ .H11) : Claim h .TVD := by
  intro N _ _ v hv hv' u
  let w := mixWeight h v u
  let d : State N := fun j => u (j+1)-u j
  have edge (j : ZMod N) : holdoutUpdate h v u (j+1) - holdoutUpdate h v u j =
      (1-w (j+1))*d j + w j*d (j-1) := by
    simp only [rowMix hh, pick, hx, false_and, if_false, w, d, add_sub_cancel_right, sub_add_cancel]
    ring
  have bound (j : ZMod N) : |holdoutUpdate h v u (j+1) - holdoutUpdate h v u j| ≤
      (1-w (j+1))*|d j| + w j*|d (j-1)| := by
    rw [edge]
    have hw := mixBounds (h := h) hv hv' u j
    have hw' := mixBounds (h := h) hv hv' u (j+1)
    simpa only [abs_mul, abs_of_nonneg (sub_nonneg.mpr hw'.2), abs_of_nonneg hw.1, w]
      using abs_add_le ((1-w (j+1))*d j) (w j*d (j-1))
  have reloc : (∑ j, w j*|d (j-1)|) = ∑ j, w (j+1)*|d j| := by
    simpa only [add_sub_cancel_right] using (sum_shift (fun j => w j*|d (j-1)|) 1).symm
  calc
    variation (holdoutUpdate h v u) ≤ ∑ j, ((1-w (j+1))*|d j| + w j*|d (j-1)|) :=
      Finset.sum_le_sum fun j _ => bound j
    _ = ∑ j, |d j| := by rw [Finset.sum_add_distrib, reloc, ← Finset.sum_add_distrib]; apply Finset.sum_congr rfl; intro j _; ring
    _ = variation u := rfl

end Transport.Blind
