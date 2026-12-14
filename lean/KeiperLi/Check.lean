import KeiperLi.Certificate
/-! Interpreter check of all three parts of `certOk` (not kernel-trusted).

Part 1: the lower endpoints of c_1, ..., c_117 are positive.
Part 2: the upper endpoint of c_118 is negative.
Part 3: the enclosure -0.000271044467117 <= c_118 <= -0.000271044467115 (endpoints stored scaled by S = 2^800).

Each part is evaluated and printed, then `decide certOk` is evaluated as a whole.  If any of them
is false the command throws, so `lake env lean KeiperLi/Check.lean` exits non-zero. -/
open KeiperLi

#eval show IO Unit from do
  let c := cert
  let c118 := c.getD 118 Iv.zero
  let p1 := (List.range 117).all fun i => decide (0 < (c.getD (i + 1) Iv.zero).lo)
  let p2 := decide (c118.hi < 0)
  let p3 := decide (-271044467117 * S ≤ c118.lo * 1000000000000000) &&
    decide (c118.hi * 1000000000000000 ≤ -271044467115 * S)
  let all := decide certOk
  let show_ (b : Bool) : String := if b then "PASS" else "FAIL"
  IO.println s!"certOk part 1 (c_1..c_117 lower endpoints > 0): {show_ p1}"
  IO.println s!"certOk part 2 (c_118 upper endpoint < 0): {show_ p2}"
  IO.println s!"certOk part 3 (c_118 in [-0.000271044467117, -0.000271044467115]): {show_ p3}"
  IO.println s!"certOk (all three parts, decide certOk): {show_ all}"
  unless p1 && p2 && p3 && all do
    throw (IO.userError "certOk FAILED: at least one part is false")
  IO.println "certOk: all 3 parts pass"
