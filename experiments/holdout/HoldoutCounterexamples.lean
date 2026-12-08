import HoldoutTheory

namespace Transport.Blind
open Holdout

-- Four-cell counterexamples all target the public function, with three distinct neighbours.
def block4 (j : ZMod 4) : ℚ := if j.val < 2 then 1 else 0
def peak4 (j : ZMod 4) : ℚ := if j.val = 1 then 0 else 1
def pair4 (j : ZMod 4) : ℚ := if j.val = 0 then 1 else if j.val = 1 then 2 else 0

theorem badMass (h : HoldoutCase) (u : State 4)
    (bad : mass (holdoutUpdate h (1/2) u) ≠ mass u) : ¬ Claim h .Mass := by
  intro claim
  exact bad (claim 4 (by decide) (1/2) (by norm_num) (by norm_num) u)

theorem badConst (h : HoldoutCase)
    (bad : holdoutUpdate h (1/2) (fun _ : ZMod 4 => 1) 0 ≠ 1) : ¬ Claim h .Constant := by
  intro claim
  exact bad (claim 4 (by decide) (1/2) (by norm_num) (by norm_num) 1 0)

theorem badMoment (h : HoldoutCase)
    (bad : displacement (holdoutUpdate h (1/2)) (3 : ZMod 4) ≠ 1/2) : ¬ Claim h .Speed := by
  intro claim
  obtain ⟨c, rep, hm⟩ := claim 4 (by decide) (1/2) (by norm_num) (by norm_num)
  exact bad ((displacement_eq_m₁ rep (by decide) 3).trans hm)

theorem far9 : ¬ Claim .H09 .Speed := by
  intro claim
  obtain ⟨c, rep, _⟩ := claim 4 (by decide) (1/2) (by norm_num) (by norm_num)
  have ha : pulse (0 : ZMod 4) (2+1) = 0 := by decide +kernel
  have hb : pulse (0 : ZMod 4) 2 = 0 := by decide +kernel
  have hc : pulse (0 : ZMod 4) (2-1) = 0 := by decide +kernel
  have hz : holdoutUpdate .H09 (1/2) (pulse (0 : ZMod 4)) 2 = 0 := by
    rw [rep]; simp only [Stencil.apply, ha, hb, hc, mul_zero, add_zero]
  have violation : holdoutUpdate .H09 (1/2) (pulse (0 : ZMod 4)) 2 ≠ 0 := by decide +kernel
  exact violation hz

theorem odd12 : ¬ Claim .H12 .Speed := by
  intro claim
  obtain ⟨c, rep, _⟩ := claim 4 (by decide) (1/2) (by norm_num) (by norm_num)
  have heq : holdoutUpdate .H12 (1/2) (fun j => -pair4 j) 1 =
      -holdoutUpdate .H12 (1/2) pair4 1 := by
    rw [rep, rep]; simp only [Stencil.apply]; ring
  have violation : holdoutUpdate .H12 (1/2) (fun j => -pair4 j) 1 ≠
      -holdoutUpdate .H12 (1/2) pair4 1 := by decide +kernel
  exact violation heq

theorem down8 : ¬ Claim .H08 .Nonnegative := by
  intro claim
  have hi (j : ZMod 4) : 0 ≤ pulse 0 j := by unfold pulse; split <;> norm_num
  have hb : ¬ 0 ≤ holdoutUpdate .H08 (1/2) (pulse (0 : ZMod 4)) 3 := by decide +kernel
  exact hb (claim 4 (by decide) (1/2) (by norm_num) (by norm_num) _ hi 3)

theorem out8 : ¬ Claim .H08 .Maximum := by
  intro claim
  have hi (j : ZMod 4) : 0 ≤ pulse 0 j ∧ pulse 0 j ≤ 1 := by unfold pulse; split <;> norm_num
  have hb : ¬ 0 ≤ holdoutUpdate .H08 (1/2) (pulse (0 : ZMod 4)) 3 := by decide +kernel
  exact hb (claim 4 (by decide) (1/2) (by norm_num) (by norm_num) _ 0 1 hi 3).1

theorem badTV (h : HoldoutCase) (v : ℚ) (hv : 0 ≤ v) (hv' : v ≤ 1) (u : State 4)
    (bad : ¬ variation (holdoutUpdate h v u) ≤ variation u) : ¬ Claim h .TVD := by
  intro claim
  exact bad (claim 4 (by decide) v hv hv' u)

end Transport.Blind
