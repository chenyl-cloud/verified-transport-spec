import HoldoutCases

open Transport Transport.Holdout

/-- One request uses a common denominator for its cell-centred rational inputs.
Only this adapter advances states; it calls the signed public holdout function. -/
def solve (line : String) : Except String String := do
  let key :: tag :: n :: p :: q :: steps :: den :: cells := line.trim.splitOn " "
    | throw "invalid request"
  let some (i+1) := tag.toNat? | throw "invalid case"
  let some h := allCases[i]? | throw "invalid case"
  let some n := n.toNat? | throw "invalid N"
  let some p := p.toNat? | throw "invalid Courant numerator"
  let some q := q.toNat? | throw "invalid Courant denominator"
  let some steps := steps.toNat? | throw "invalid step count"
  let some den := den.toNat? | throw "invalid state denominator"
  if n < 3 || q == 0 || p > q || steps < 1 || den == 0 || cells.length != n then
    throw "out-of-domain request"
  let xs ← cells.mapM fun word => do
    let some x := word.toInt? | throw "invalid cell"
    pure ((x : ℚ) / den)
  let indices := (List.range n).toArray.map fun (j : ℕ) => (j : ZMod n)
  let ν := (p : ℚ) / q
  let advance (a : Array ℚ) := indices.map (holdoutUpdate h ν (fun j => a[j.val]!))
  let first := advance xs.toArray
  let mut last := first
  for _ in [1:steps] do last := advance last
  let row (a : Array ℚ) := String.intercalate "," (a.toList.map toString)
  return key ++ "\t" ++ row first ++ "\t" ++ (if steps = 1 then "=" else row last)

def main : IO Unit := do
  let input ← IO.getStdin
  let output ← IO.getStdout
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    match solve line with
    | .ok result => output.putStrLn result
    | .error err => throw (IO.userError err)
