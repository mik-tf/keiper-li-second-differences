import KeiperLi.Compute
/-!
# The certificate statement

`certOk` is evaluated by the Lean interpreter in `Check.lean` (`#eval`, not kernel trusted) and
is a hypothesis downstream.  Kernel evaluation (`decide +kernel`) was only feasible for single
low-index coefficients.  Parameters: `N = 36`, `M = 64`, order `119`, `root = 6`
(`6 * 6 = 36`, the square-root check done in Python by `isqrt`).
-/
namespace KeiperLi

/-- The certificate data: interval enclosures of `c_0 .. c_118`. -/
@[irreducible] def cert : List Iv := coeffs 119 36 64 6

/-- N is the square of the integer `root = 6` used by the computation. -/
theorem root_sq : 6 * 6 = 36 := by decide

/-- All certificate claims in one decidable proposition (so the kernel computes `cert` once). -/
def certOk : Prop :=
  (∀ i, i < 117 → 0 < (cert.getD (i + 1) Iv.zero).lo) ∧
  (cert.getD 118 Iv.zero).hi < 0 ∧
  (-271044467117 * S ≤ (cert.getD 118 Iv.zero).lo * 1000000000000000 ∧
   (cert.getD 118 Iv.zero).hi * 1000000000000000 ≤ -271044467115 * S)

instance : Decidable certOk := by unfold certOk; infer_instance

/-- One coefficient kernel-checked (`decide +kernel`, about 30 s): `c_1 > 0`.  Checking all of
`c_1 .. c_118` in the kernel was measured infeasible (c_60 alone: 139 s, c_118: over 250 s,
the cost grows steeply with the index, and a single run for all coefficients exceeded 20 minutes
CPU without finishing). -/
theorem cert_c1_pos : 0 < (cert.getD 1 Iv.zero).lo := by decide +kernel

-- The whole of `certOk` is a hypothesis `hc : certOk` of the downstream theorems (verified by
-- the interpreter in `KeiperLi/Check.lean`), never an `axiom`.
end KeiperLi
