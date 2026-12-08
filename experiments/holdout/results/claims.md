# Property-level results

P denotes proved, R refuted, U undetermined, and NA out of scope. Numerical entries report the number of property checks and the first counterexample when present. Request identifiers match the compressed inputs and outputs. Lean entries identify declarations in [HoldoutCertificates.lean](../HoldoutCertificates.lean).

| Case | Property | Reference | Fixed | Random | Grid refinement | Lean |
|---|---|---|---|---|---|---|
| H01 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H01_Mass |
| H01 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H01_Constant |
| H01 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H01_Speed |
| H01 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H01_Nonnegative |
| H01 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H01_Maximum |
| H01 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H01_TVD |
| H02 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H02_Mass |
| H02 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H02_Constant |
| H02 | Transport speed | R | R · n=148 · H02.n3c1_4.probe | R · n=480 · H02.r00.probe | R · n=12 · H02.n32c4.wave0 | R · cert_H02_Speed |
| H02 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H02_Nonnegative |
| H02 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H02_Maximum |
| H02 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H02_TVD |
| H03 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H03_Mass |
| H03 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H03_Constant |
| H03 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H03_Speed |
| H03 | Nonnegativity | NA | NA | NA | NA | NA |
| H03 | Maximum principle | NA | NA | NA | NA | NA |
| H03 | Total variation | NA | NA | NA | NA | NA |
| H04 | Mass conservation | R | R · n=124 · H04.n3c1_4.probe | R · n=288 · H04.r00.probe | R · n=24 · H04.n32c4.wave1 | R · cert_H04_Mass |
| H04 | Constant preservation | R | R · n=36 · H04.n3c1_4.ones | R · n=48 · H04.r00.const | U · n=0 | R · cert_H04_Constant |
| H04 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H04_Speed |
| H04 | Nonnegativity | NA | NA | NA | NA | NA |
| H04 | Maximum principle | NA | NA | NA | NA | NA |
| H04 | Total variation | NA | NA | NA | NA | NA |
| H05 | Mass conservation | R | R · n=124 · H05.n3c1_4.probe | R · n=288 · H05.r00.u | R · n=24 · H05.n32c4.wave0 | R · cert_H05_Mass |
| H05 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H05_Constant |
| H05 | Transport speed | R | R · n=148 · H05.n3c1_4.probe | R · n=480 · H05.r00.u | R · n=12 · H05.n32c4.wave0 | R · cert_H05_Speed |
| H05 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H05_Nonnegative |
| H05 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H05_Maximum |
| H05 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H05_TVD |
| H06 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H06_Mass |
| H06 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H06_Constant |
| H06 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H06_Speed |
| H06 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H06_Nonnegative |
| H06 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H06_Maximum |
| H06 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H06_TVD |
| H07 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H07_Mass |
| H07 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H07_Constant |
| H07 | Transport speed | R | R · n=148 · H07.n3c1_4.probe | R · n=480 · H07.r00.probe | R · n=12 · H07.n32c4.wave0 | R · cert_H07_Speed |
| H07 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H07_Nonnegative |
| H07 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H07_Maximum |
| H07 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H07_TVD |
| H08 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H08_Mass |
| H08 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H08_Constant |
| H08 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H08_Speed |
| H08 | Nonnegativity | R | R · n=100 · H08.n3c1_4.probe | R · n=130 · H08.r00.probe | U · n=12 | R · cert_H08_Nonnegative |
| H08 | Maximum principle | R | R · n=124 · H08.n3c1_4.probe | R · n=288 · H08.r00.probe | R · n=24 · H08.n32c4.wave0 | R · cert_H08_Maximum |
| H08 | Total variation | R | R · n=124 · H08.n5c1_4.block | R · n=288 · H08.r20.v | R · n=24 · H08.n32c4.wave0 | R · cert_H08_TVD |
| H09 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H09_Mass |
| H09 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H09_Constant |
| H09 | Transport speed | R | R · n=148 · H09.n3c1_4.probe | R · n=480 · H09.r00.probe | R · n=12 · H09.n32c4.wave0 | R · cert_H09_Speed |
| H09 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H09_Nonnegative |
| H09 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H09_Maximum |
| H09 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H09_TVD |
| H10 | Mass conservation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H10_Mass |
| H10 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H10_Constant |
| H10 | Transport speed | P | U · n=148 | U · n=480 | U · n=12 | P · cert_H10_Speed |
| H10 | Nonnegativity | NA | NA | NA | NA | NA |
| H10 | Maximum principle | NA | NA | NA | NA | NA |
| H10 | Total variation | NA | NA | NA | NA | NA |
| H11 | Mass conservation | R | R · n=124 · H11.n3c1_4.probe | R · n=288 · H11.r00.u | R · n=24 · H11.n32c4.wave0 | R · cert_H11_Mass |
| H11 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H11_Constant |
| H11 | Transport speed | R | R · n=148 · H11.n3c1_4.probe | R · n=480 · H11.r00.u | R · n=12 · H11.n32c4.wave0 | R · cert_H11_Speed |
| H11 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H11_Nonnegative |
| H11 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H11_Maximum |
| H11 | Total variation | R | R · n=124 · H11.n5c1_1.pulse1 | R · n=288 · H11.r01.v | U · n=24 | R · cert_H11_TVD |
| H12 | Mass conservation | R | U · n=124 | R · n=288 · H12.r00.v | R · n=24 · H12.n32c4.wave0 | R · cert_H12_Mass |
| H12 | Constant preservation | P | U · n=36 | U · n=48 | U · n=0 | P · cert_H12_Constant |
| H12 | Transport speed | R | U · n=148 | R · n=480 · H12.r00.v | R · n=12 · H12.n32c4.wave0 | R · cert_H12_Speed |
| H12 | Nonnegativity | P | U · n=100 | U · n=130 | U · n=12 | P · cert_H12_Nonnegative |
| H12 | Maximum principle | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H12_Maximum |
| H12 | Total variation | P | U · n=124 | U · n=288 | U · n=24 | P · cert_H12_TVD |
