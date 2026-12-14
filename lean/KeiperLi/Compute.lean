/-
  KeiperLi.Compute : exact integer interval arithmetic and the Keiper-Li second-difference
  certificate algorithm (a faithful port of `code/certify_li_second_difference.py`).

  Everything is structural recursion on `Nat` / `List`, so the Lean kernel can evaluate it
  directly (`decide +kernel`, no native compilation, no extra assumptions).  Core Lean only: no Mathlib.
-/
namespace KeiperLi

/-! ### Fixed-point scale and intervals -/

/-- The fixed-point scale `2^800` (as a natural number). -/
def SN : Nat := 2 ^ 800
/-- The scale as an integer. -/
def S : Int := (SN : Int)

/-- Ceiling division by a positive natural number. -/
def cdiv (a : Int) (b : Nat) : Int := -((-a) / (b : Int))

/-- Closed interval `[lo / S, hi / S]` with exact integer endpoints. -/
structure Iv where
  lo : Int
  hi : Int

namespace Iv
def zero : Iv := ⟨0, 0⟩
def one : Iv := ⟨S, S⟩
def ofInt (a : Int) : Iv := ⟨a * S, a * S⟩
/-- Enclosure of the rational `a / b` (`b > 0`). -/
def q (a : Int) (b : Nat) : Iv := ⟨(a * S) / (b : Int), cdiv (a * S) b⟩
def add (x y : Iv) : Iv := ⟨x.lo + y.lo, x.hi + y.hi⟩
def neg (x : Iv) : Iv := ⟨-x.hi, -x.lo⟩
def sub (x y : Iv) : Iv := add x (neg y)
def mul (x y : Iv) : Iv :=
  ⟨(min (min (x.lo * y.lo) (x.lo * y.hi)) (min (x.hi * y.lo) (x.hi * y.hi))) / S,
   cdiv (max (max (x.lo * y.lo) (x.lo * y.hi)) (max (x.hi * y.lo) (x.hi * y.hi))) SN⟩
/-- Division by a positive natural number. -/
def divNat (x : Iv) (j : Nat) : Iv := ⟨x.lo / (j : Int), cdiv x.hi j⟩
/-- Widen by the nonnegative rational `rn / rd`. -/
def inflate (x : Iv) (rn rd : Nat) : Iv :=
  ⟨x.lo - cdiv ((rn : Int) * S) rd, x.hi + cdiv ((rn : Int) * S) rd⟩
end Iv

def sumIv (l : List Iv) : Iv := l.foldl Iv.add Iv.zero

/-! ### Exact rationals (for Bernoulli numbers) -/

structure Fr where
  n : Int
  d : Nat

def Fr.norm (n : Int) (d : Nat) : Fr :=
  let g := Nat.gcd n.natAbs d
  ⟨n / (g : Int), d / g⟩

def Fr.add (a b : Fr) : Fr := Fr.norm (a.n * (b.d : Int) + b.n * (a.d : Int)) (a.d * b.d)

/-- Row `n` of Pascal's triangle. -/
def binomRow (n : Nat) : List Nat :=
  (((List.range n).foldl
    (fun (p : Nat × List Nat) k =>
      let c := p.1 * (n - k) / (k + 1)
      (c, c :: p.2)) (1, [1])).2).reverse

/-- `bs = [B_0, ..., B_{m-1}]` extended by `B_m`, via `sum_{k<=m} C(m+1,k) B_k = 0`. -/
def bernStep (bs : List Fr) : List Fr :=
  let m := bs.length
  let row := binomRow (m + 1)
  let s := (List.zipWith (fun (c : Nat) (f : Fr) => (⟨(c : Int) * f.n, f.d⟩ : Fr)) row bs).foldl
            Fr.add ⟨0, 1⟩
  bs ++ [Fr.norm (-s.n) (s.d * (m + 1))]

/-- `[B_0, ..., B_n]` (with `B_1 = -1/2`). -/
def bernoulli (n : Nat) : List Fr :=
  (List.range n).foldl (fun bs _ => bernStep bs) [⟨1, 1⟩]

def fact : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fact n

/-! ### Logarithms and exponential coefficients -/

/-- Enclosure of `log(x)` for `x = (rd+rn)/(rd-rn)`-type argument: here the atanh argument is
`r = rn / rd` (`0 <= rn < rd`), series with `terms` terms and explicit tail. -/
def logSeries (rn rd : Nat) (terms : Nat) : Iv :=
  if rn = 0 then Iv.zero else
  let a := Iv.q (rn : Int) rd
  let a2 := Iv.mul a a
  let st := (List.range terms).foldl
    (fun (p : Iv × Iv) k => (Iv.add p.1 (Iv.divNat p.2 (2 * k + 1)), Iv.mul p.2 a2))
    (Iv.zero, a)
  let total := Iv.mul (Iv.ofInt 2) st.1
  let tn : Nat := 2 * rn ^ (2 * terms + 1) * rd ^ 2
  let td : Nat := (2 * terms + 1) * rd ^ (2 * terms + 1) * (rd ^ 2 - rn ^ 2)
  ⟨total.lo, total.hi + cdiv ((tn : Int) * S) td⟩

/-- `log 2`. -/
def LOG2 : Iv := logSeries 1 3 300

/-- `log n` for a positive integer `n`. -/
def logInt (n : Nat) : Iv :=
  let sh := Nat.log2 n
  let p := 2 ^ sh
  Iv.add (Iv.mul (Iv.ofInt (sh : Int)) LOG2) (logSeries (n - p) (n + p) 300)

/-- Coefficients of `exp(-L u)` through `u^order`. -/
def expLinear (lv : Iv) (order : Nat) : List Iv :=
  let nl := Iv.neg lv
  (((List.range order).foldl
    (fun (p : Iv × List Iv) j =>
      let v := Iv.divNat (Iv.mul p.1 nl) (j + 1)
      (v, v :: p.2)) (Iv.one, [Iv.one])).2).reverse

/-! ### Euler-Maclaurin / Cauchy enclosure of `u * zeta(1+u)` -/

def mulLinear (p : List Int) (c : Int) (order : Nat) : List Int :=
  (List.range (min (p.length + 1) (order + 1))).map
    (fun i => c * p.getD i 0 + (if i = 0 then 0 else p.getD (i - 1) 0))

def addLists : List Iv → List Iv → List Iv
  | a :: as, b :: bs => Iv.add a b :: addLists as bs
  | as, [] => as
  | [], bs => bs

def pow2 (n : Nat) : Nat := 2 ^ n

/-- product of the odd numbers `3, 5, ..., 2*(2M)+1` -/
def oddProd : Nat → Nat
  | 0 => 1
  | j + 1 => (2 * j + 3) * oddProd j

def sgnInt (n : Nat) : Int := if n % 2 = 0 then 1 else -1

def uZeta (order N M : Nat) (b : List Fr) (root : Nat) : List Iv × (Nat × Nat) :=
  let e := expLinear (logInt N) order
  let br0 : List Iv := (e.take order).map (fun v => Iv.divNat v (2 * N))
  let br1 := (List.range (N - 1)).foldl
    (fun br k' =>
      let k : Nat := k' + 1
      let ek := expLinear (logInt k) (order - 1)
      (List.zipWith (fun x y => Iv.add x (Iv.divNat y k)) br ek)) br0
  let st := (List.range M).foldl
    (fun (st : List Iv × List Int) m' =>
      let m : Nat := m' + 1
      let bf := b.getD (2 * m) ⟨0, 1⟩
      let dd := bf.d * fact (2 * m) * N ^ (2 * m)
      let incs := (st.2.take order).map (fun v => Iv.q (bf.n * v) dd)
      (addLists st.1 incs, mulLinear (mulLinear st.2 (2 * m) (order - 1)) (2 * m + 1) (order - 1)))
    ((List.replicate order Iv.zero), [1, 1])
  let Sl := st.1
  let br2 := (List.range order).map (fun j =>
    Iv.add (br1.getD j Iv.zero)
      ((List.range (j + 1)).foldl
        (fun acc k => Iv.add acc (Iv.mul (Sl.getD k Iv.zero) (e.getD (j - k) Iv.zero))) Iv.zero))
  let bM := b.getD (2 * M) ⟨0, 1⟩
  let Rn : Nat := bM.n.natAbs * oddProd (2 * M) * root * 2
  let Rd : Nat := bM.d * pow2 (2 * M) * fact (2 * M) * (4 * M - 1) * N ^ (2 * M)
  let res := (List.range order).map (fun j' =>
    Iv.inflate (Iv.add (e.getD (j' + 1) Iv.zero) (br2.getD j' Iv.zero)) (Rn * pow2 j') Rd)
  (Iv.one :: res, (Rn, Rd))

/-- Euler-Maclaurin enclosure of `zeta(k)` for integer `k >= 2`. -/
def zetaInt (k N M : Nat) (b : List Fr) : Iv :=
  let t0 := sumIv ((List.range (N - 1)).map (fun j' => Iv.q 1 ((j' + 1) ^ k)))
  let t1 := Iv.add (Iv.add t0 (Iv.q 1 ((k - 1) * N ^ (k - 1)))) (Iv.q 1 (2 * N ^ k))
  -- state: (total, rising, last term numerator, last term denominator)
  let st := (List.range M).foldl
    (fun (st : Iv × Nat × Nat × Nat) m' =>
      let m : Nat := m' + 1
      let bf := b.getD (2 * m) ⟨0, 1⟩
      let tn : Int := bf.n * (st.2.1 : Int)
      let td : Nat := bf.d * fact (2 * m) * N ^ (k + 2 * m - 1)
      (Iv.add st.1 (Iv.q tn td),
       st.2.1 * ((k + 2 * m - 1) * (k + 2 * m)),
       tn.natAbs, td))
    (t1, k, 0, 1)
  Iv.inflate st.1 st.2.2.1 st.2.2.2

/-- `[c_0, ..., c_{order-1}]` enclosures (index 0 unused) with parameters `N`, `M`. -/
def coeffs (order N M root : Nat) : List Iv :=
  let b := bernoulli (2 * M)
  let a := (uZeta order N M b root).1
  -- loga[n] = a[n] - (sum_{k<n} k*loga[k]*a[n-k]) / n
  let loga := (List.range order).foldl
    (fun (la : List Iv) n' =>
      let n : Nat := n' + 1
      let s := (List.range (n - 1)).foldl
        (fun acc k' =>
          let k : Nat := k' + 1
          Iv.add acc (Iv.mul (Iv.mul (Iv.ofInt (k : Int)) (la.getD k Iv.zero)) (a.getD (n - k) Iv.zero)))
        Iv.zero
      la ++ [Iv.sub (a.getD n Iv.zero) (Iv.divNat s n)]) [Iv.zero]
  let d := (List.range (order + 1)).map (fun n =>
    if n < 2 then Iv.zero else
    let zz := zetaInt n N M b
    Iv.add (Iv.add (Iv.q (sgnInt (n + 1)) n) (loga.getD n Iv.zero))
      (Iv.mul (Iv.q (sgnInt n * ((2 ^ n : Nat) - 1 : Int)) (n * 2 ^ n)) zz))
  Iv.zero :: (List.range (order - 1)).map (fun n' =>
    let n : Nat := n' + 1
    let row := binomRow (n - 1)
    sumIv ((List.range n).map (fun k' =>
      let k : Nat := k' + 1
      Iv.mul (Iv.ofInt (((k + 1) * row.getD (k - 1) 0 : Nat) : Int)) (d.getD (k + 1) Iv.zero))))

end KeiperLi
