import KeiperLi.Certificate
import KeiperLi.Sound
/-!
# From the kernel-checked certificate to signs of c_n

`Encl` is the single named hypothesis linking the interval data to the true
second differences (the Euler-Maclaurin / Cauchy remainder bounds of Appendix A).
It is a hypothesis of the theorems, never an `axiom`.
-/
namespace KeiperLi

/-- Hypothesis: the sequence `c` lies in the certified intervals for `1 <= n <= 118`. -/
def Encl (c : Nat → Rat) : Prop := ∀ n, 1 ≤ n → n ≤ 118 → Mem (c n) (cert.getD n Iv.zero)

theorem mem_pos {x : Rat} {I : Iv} (h : Mem x I) (hl : 0 < I.lo) : 0 < x := by
  obtain ⟨a, _⟩ := h
  refine Rat.not_le.mp (fun hx => ?_)
  have h0 := SR_pos
  generalize SR = s at *
  have h1 : x * s ≤ 0 := by
    have := Rat.mul_nonneg (Rat.le_of_lt h0) (show 0 ≤ -x by grind)
    grind
  have h2 : (0 : Rat) < (I.lo : Rat) := by exact_mod_cast hl
  grind

theorem mem_neg_of {x : Rat} {I : Iv} (h : Mem x I) (hh : I.hi < 0) : x < 0 := by
  obtain ⟨_, b⟩ := h
  refine Rat.not_le.mp (fun hx => ?_)
  have h0 := SR_pos
  generalize SR = s at *
  have h1 : 0 ≤ x * s := Rat.mul_nonneg hx (Rat.le_of_lt h0)
  have h2 : (I.hi : Rat) < 0 := by exact_mod_cast hh
  grind

/-- Positivity of `c_1 .. c_117` from the kernel certificate. -/
theorem c_pos_of_encl (hc : certOk) (c : Nat → Rat) (h : Encl c) (n : Nat) (h1 : 1 ≤ n) (h2 : n ≤ 117) : 0 < c n := by
  apply mem_pos (h n h1 (by omega))
  have := hc.1 (n - 1) (by omega)
  have e : n - 1 + 1 = n := by omega
  rw [e] at this
  exact this

/-- `c_118 < 0` from the kernel certificate. -/
theorem c118_neg_of_encl (hc : certOk) (c : Nat → Rat) (h : Encl c) : c 118 < 0 := by
  apply mem_neg_of (h 118 (by omega) (by omega))
  exact hc.2.1

/-- Theorem 2 (sign pattern): `c_1..c_117 > 0` and `c_118 < 0`. -/
theorem theorem2 (hc : certOk) (c : Nat → Rat) (h : Encl c) :
    (∀ n, 1 ≤ n → n ≤ 117 → 0 < c n) ∧ c 118 < 0 :=
  ⟨c_pos_of_encl hc c h, c118_neg_of_encl hc c h⟩

end KeiperLi
