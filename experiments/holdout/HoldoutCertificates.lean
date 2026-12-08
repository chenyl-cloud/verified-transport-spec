import HoldoutCounterexamples

namespace Transport.Blind
open Holdout

theorem cert_H01_Mass : Claim .H01 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H01_Constant : Claim .H01 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H01_Speed : Claim .H01 .Speed :=
  speedThree (by decide) (by decide) (by decide)
theorem cert_H01_Nonnegative : Claim .H01 .Nonnegative :=
  nonnegThree (by decide) (by decide)
theorem cert_H01_Maximum : Claim .H01 .Maximum :=
  maxThree (by decide) (by decide) (by decide)
theorem cert_H01_TVD : Claim .H01 .TVD :=
  tvdThree (by decide) (by decide) (by decide)

theorem cert_H02_Mass : Claim .H02 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H02_Constant : Claim .H02 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H02_Speed : ¬ Claim .H02 .Speed :=
  badMoment _ (by decide +kernel)
theorem cert_H02_Nonnegative : Claim .H02 .Nonnegative :=
  nonnegThree (by decide) (by decide)
theorem cert_H02_Maximum : Claim .H02 .Maximum :=
  maxThree (by decide) (by decide) (by decide)
theorem cert_H02_TVD : Claim .H02 .TVD :=
  tvdThree (by decide) (by decide) (by decide)

theorem cert_H03_Mass : Claim .H03 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H03_Constant : Claim .H03 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H03_Speed : Claim .H03 .Speed :=
  speedThree (by decide) (by decide) (by decide)

theorem cert_H04_Mass : ¬ Claim .H04 .Mass :=
  badMass _ (fun _ => 1) (by decide +kernel)
theorem cert_H04_Constant : ¬ Claim .H04 .Constant :=
  badConst _ (by decide +kernel)
theorem cert_H04_Speed : Claim .H04 .Speed :=
  speedThree (by decide) (by decide) (by decide)

theorem cert_H05_Mass : ¬ Claim .H05 .Mass :=
  badMass _ (pulse 3) (by decide +kernel)
theorem cert_H05_Constant : Claim .H05 .Constant :=
  constMix (by decide)
theorem cert_H05_Speed : ¬ Claim .H05 .Speed :=
  badMoment _ (by decide +kernel)
theorem cert_H05_Nonnegative : Claim .H05 .Nonnegative :=
  nonnegMix (by decide)
theorem cert_H05_Maximum : Claim .H05 .Maximum :=
  maxMix (by decide)
theorem cert_H05_TVD : Claim .H05 .TVD :=
  tvdMix (by decide) (by decide)

theorem cert_H06_Mass : Claim .H06 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H06_Constant : Claim .H06 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H06_Speed : Claim .H06 .Speed :=
  speedThree (by decide) (by decide) (by decide)
theorem cert_H06_Nonnegative : Claim .H06 .Nonnegative :=
  nonnegThree (by decide) (by decide)
theorem cert_H06_Maximum : Claim .H06 .Maximum :=
  maxThree (by decide) (by decide) (by decide)
theorem cert_H06_TVD : Claim .H06 .TVD :=
  tvdThree (by decide) (by decide) (by decide)

theorem cert_H07_Mass : Claim .H07 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H07_Constant : Claim .H07 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H07_Speed : ¬ Claim .H07 .Speed :=
  badMoment _ (by decide +kernel)
theorem cert_H07_Nonnegative : Claim .H07 .Nonnegative :=
  nonnegThree (by decide) (by decide)
theorem cert_H07_Maximum : Claim .H07 .Maximum :=
  maxThree (by decide) (by decide) (by decide)
theorem cert_H07_TVD : Claim .H07 .TVD :=
  tvdThree (by decide) (by decide) (by decide)

theorem cert_H08_Mass : Claim .H08 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H08_Constant : Claim .H08 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H08_Speed : Claim .H08 .Speed :=
  speedThree (by decide) (by decide) (by decide)
theorem cert_H08_Nonnegative : ¬ Claim .H08 .Nonnegative :=
  down8
theorem cert_H08_Maximum : ¬ Claim .H08 .Maximum :=
  out8
theorem cert_H08_TVD : ¬ Claim .H08 .TVD :=
  badTV _ (1/2) (by norm_num) (by norm_num) block4 (by decide +kernel)

theorem cert_H09_Mass : Claim .H09 .Mass :=
  mass9
theorem cert_H09_Constant : Claim .H09 .Constant :=
  const9
theorem cert_H09_Speed : ¬ Claim .H09 .Speed :=
  far9
theorem cert_H09_Nonnegative : Claim .H09 .Nonnegative :=
  nonneg9
theorem cert_H09_Maximum : Claim .H09 .Maximum :=
  max9
theorem cert_H09_TVD : Claim .H09 .TVD :=
  tvd9

theorem cert_H10_Mass : Claim .H10 .Mass :=
  massThree (by decide) (by decide)
theorem cert_H10_Constant : Claim .H10 .Constant :=
  constThree (by decide) (by decide)
theorem cert_H10_Speed : Claim .H10 .Speed :=
  speedThree (by decide) (by decide) (by decide)

theorem cert_H11_Mass : ¬ Claim .H11 .Mass :=
  badMass _ (pulse 3) (by decide +kernel)
theorem cert_H11_Constant : Claim .H11 .Constant :=
  constMix (by decide)
theorem cert_H11_Speed : ¬ Claim .H11 .Speed :=
  badMoment _ (by decide +kernel)
theorem cert_H11_Nonnegative : Claim .H11 .Nonnegative :=
  nonnegMix (by decide)
theorem cert_H11_Maximum : Claim .H11 .Maximum :=
  maxMix (by decide)
theorem cert_H11_TVD : ¬ Claim .H11 .TVD :=
  badTV _ 1 (by norm_num) (by norm_num) peak4 (by decide +kernel)

theorem cert_H12_Mass : ¬ Claim .H12 .Mass :=
  badMass _ (fun j => -pair4 j) (by decide +kernel)
theorem cert_H12_Constant : Claim .H12 .Constant :=
  constMix (by decide)
theorem cert_H12_Speed : ¬ Claim .H12 .Speed :=
  odd12
theorem cert_H12_Nonnegative : Claim .H12 .Nonnegative :=
  nonnegMix (by decide)
theorem cert_H12_Maximum : Claim .H12 .Maximum :=
  maxMix (by decide)
theorem cert_H12_TVD : Claim .H12 .TVD :=
  tvdMix (by decide) (by decide)


#print axioms cert_H01_Mass
#print axioms cert_H01_Constant
#print axioms cert_H01_Speed
#print axioms cert_H01_Nonnegative
#print axioms cert_H01_Maximum
#print axioms cert_H01_TVD
#print axioms cert_H02_Mass
#print axioms cert_H02_Constant
#print axioms cert_H02_Speed
#print axioms cert_H02_Nonnegative
#print axioms cert_H02_Maximum
#print axioms cert_H02_TVD
#print axioms cert_H03_Mass
#print axioms cert_H03_Constant
#print axioms cert_H03_Speed
#print axioms cert_H04_Mass
#print axioms cert_H04_Constant
#print axioms cert_H04_Speed
#print axioms cert_H05_Mass
#print axioms cert_H05_Constant
#print axioms cert_H05_Speed
#print axioms cert_H05_Nonnegative
#print axioms cert_H05_Maximum
#print axioms cert_H05_TVD
#print axioms cert_H06_Mass
#print axioms cert_H06_Constant
#print axioms cert_H06_Speed
#print axioms cert_H06_Nonnegative
#print axioms cert_H06_Maximum
#print axioms cert_H06_TVD
#print axioms cert_H07_Mass
#print axioms cert_H07_Constant
#print axioms cert_H07_Speed
#print axioms cert_H07_Nonnegative
#print axioms cert_H07_Maximum
#print axioms cert_H07_TVD
#print axioms cert_H08_Mass
#print axioms cert_H08_Constant
#print axioms cert_H08_Speed
#print axioms cert_H08_Nonnegative
#print axioms cert_H08_Maximum
#print axioms cert_H08_TVD
#print axioms cert_H09_Mass
#print axioms cert_H09_Constant
#print axioms cert_H09_Speed
#print axioms cert_H09_Nonnegative
#print axioms cert_H09_Maximum
#print axioms cert_H09_TVD
#print axioms cert_H10_Mass
#print axioms cert_H10_Constant
#print axioms cert_H10_Speed
#print axioms cert_H11_Mass
#print axioms cert_H11_Constant
#print axioms cert_H11_Speed
#print axioms cert_H11_Nonnegative
#print axioms cert_H11_Maximum
#print axioms cert_H11_TVD
#print axioms cert_H12_Mass
#print axioms cert_H12_Constant
#print axioms cert_H12_Speed
#print axioms cert_H12_Nonnegative
#print axioms cert_H12_Maximum
#print axioms cert_H12_TVD
end Transport.Blind
