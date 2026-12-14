import KeiperLi.Compute
/-!
# Soundness of the interval primitives over `Rat`

`Mem x I` says the rational `x` lies in the interval `I` (endpoints scaled by `2^800`).
Core Lean only (`Rat`, `grind`); no Mathlib.
-/
namespace KeiperLi

def SR : Rat := ((SN : Nat) : Rat)

theorem SR_pos : (0 : Rat) < SR := by
  unfold SR SN
  have : (0:Nat) < 2 ^ 800 := Nat.two_pow_pos 800
  exact_mod_cast this

/-- `x` lies in the interval `I`. -/
def Mem (x : Rat) (I : Iv) : Prop := (I.lo : Rat) ≤ x * SR ∧ x * SR ≤ (I.hi : Rat)

theorem mem_add {x y : Rat} {I J : Iv} (hx : Mem x I) (hy : Mem y J) : Mem (x + y) (Iv.add I J) := by
  obtain ⟨a, b⟩ := hx; obtain ⟨c, d⟩ := hy
  unfold Mem Iv.add
  have e : (x + y) * SR = x * SR + y * SR := by rw [Rat.add_mul]
  rw [e]; push_cast; constructor <;> grind

theorem mem_neg {x : Rat} {I : Iv} (hx : Mem x I) : Mem (-x) (Iv.neg I) := by
  obtain ⟨a, b⟩ := hx
  unfold Mem Iv.neg
  have e : (-x) * SR = -(x * SR) := by rw [Rat.neg_mul]
  rw [e]; push_cast; constructor <;> grind

theorem mem_sub {x y : Rat} {I J : Iv} (hx : Mem x I) (hy : Mem y J) : Mem (x - y) (Iv.sub I J) := by
  have := mem_add hx (mem_neg hy)
  rw [← Rat.sub_eq_add_neg] at this
  exact this

theorem le_of_mul_le' {b u v : Rat} (hb : 0 < b) (h : b * u ≤ b * v) : u ≤ v := by
  refine Rat.not_lt.mp (fun hc => ?_)
  have h1 : 0 < b * (u - v) := Rat.mul_pos hb (by grind)
  have : b * (u - v) = b * u - b * v := by grind
  grind

/-- floor division, multiplicative form: `b * (a / b : Int) <= a`. -/
theorem fdiv_mul_le (a : Int) (b : Nat) (hb : 0 < b) : (b : Rat) * ((a / (b : Int) : Int) : Rat) ≤ (a : Rat) := by
  have h1 := Int.mul_ediv_self_le (x := a) (k := (b : Int)) (by omega)
  have : (((b : Int) * (a / (b : Int)) : Int) : Rat) ≤ (a : Rat) := by
    exact_mod_cast h1
  push_cast at this
  exact this

/-- ceiling division, multiplicative form: `a <= b * cdiv a b`. -/
theorem cdiv_mul_ge (a : Int) (b : Nat) (hb : 0 < b) : (a : Rat) ≤ (b : Rat) * ((cdiv a b : Int) : Rat) := by
  unfold cdiv
  have := fdiv_mul_le (-a) b hb
  push_cast at this ⊢
  have e : (b : Rat) * -(((-a) / (b : Int) : Int) : Rat) = -((b : Rat) * (((-a) / (b : Int) : Int) : Rat)) := by
    rw [Rat.mul_neg]
  rw [e]
  grind

theorem SR_cast : ((S : Int) : Rat) = SR := by unfold S SR; push_cast; rfl

/-- `a / b` (given as `x` with `b * x = a`) is enclosed by `Iv.q a b`. -/
theorem mem_q (a : Int) (b : Nat) (hb : 0 < b) {x : Rat} (hx : (b : Rat) * x = (a : Rat)) :
    Mem x (Iv.q a b) := by
  have hb' : (0 : Rat) < (b : Rat) := by exact_mod_cast hb
  have h1 := fdiv_mul_le (a * S) b hb
  have h2 := cdiv_mul_ge (a * S) b hb
  push_cast at h1 h2
  rw [SR_cast] at h1 h2
  have e : (b : Rat) * (x * SR) = (a : Rat) * SR := by rw [← hx, Rat.mul_assoc]
  unfold Mem Iv.q
  constructor
  · apply le_of_mul_le' hb'; rw [e]; exact h1
  · apply le_of_mul_le' hb'; rw [e]; exact h2

/-- division by a positive natural number. -/
theorem mem_divNat {x y : Rat} {I : Iv} (j : Nat) (hj : 0 < j) (hy : (j : Rat) * y = x) (hx : Mem x I) :
    Mem y (Iv.divNat I j) := by
  have hj' : (0 : Rat) < (j : Rat) := by exact_mod_cast hj
  obtain ⟨a, b⟩ := hx
  have h1 := fdiv_mul_le I.lo j hj
  have h2 := cdiv_mul_ge I.hi j hj
  have e : (j : Rat) * (y * SR) = x * SR := by rw [← hy, Rat.mul_assoc]
  unfold Mem Iv.divNat
  constructor
  · apply le_of_mul_le' hj'; rw [e]; exact Rat.le_trans h1 a
  · apply le_of_mul_le' hj'; rw [e]; exact Rat.le_trans b h2

/-- widening by `rn / rd`: if `|d| * rd <= rn` the shifted value is still enclosed. -/
theorem mem_inflate {x d : Rat} {I : Iv} (rn rd : Nat) (hd : 0 < rd) (hx : Mem x I)
    (hlo : -(rn : Rat) ≤ (rd : Rat) * d) (hhi : (rd : Rat) * d ≤ (rn : Rat)) :
    Mem (x + d) (Iv.inflate I rn rd) := by
  have hd' : (0 : Rat) < (rd : Rat) := by exact_mod_cast hd
  obtain ⟨a, b⟩ := hx
  have h2 := cdiv_mul_ge ((rn : Int) * S) rd hd
  push_cast at h2
  rw [SR_cast] at h2
  have e : (rd : Rat) * (d * SR) = ((rd : Rat) * d) * SR := by rw [Rat.mul_assoc]
  have k1 : ((rd : Rat) * d) * SR ≤ (rn : Rat) * SR := by
    have := Rat.mul_nonneg (show (0:Rat) ≤ (rn : Rat) - (rd : Rat) * d by grind) (Rat.le_of_lt SR_pos)
    have e2 : ((rn : Rat) - (rd : Rat) * d) * SR = (rn : Rat) * SR - ((rd : Rat) * d) * SR := by grind
    grind
  have k2 : -(rn : Rat) * SR ≤ ((rd : Rat) * d) * SR := by
    have := Rat.mul_nonneg (show (0:Rat) ≤ (rd : Rat) * d + (rn : Rat) by grind) (Rat.le_of_lt SR_pos)
    have e2 : ((rd : Rat) * d + (rn : Rat)) * SR = ((rd : Rat) * d) * SR + (rn : Rat) * SR := by rw [Rat.add_mul]
    have e3 : -(rn : Rat) * SR = -((rn : Rat) * SR) := by rw [Rat.neg_mul]
    grind
  have hE : (x + d) * SR = x * SR + d * SR := by rw [Rat.add_mul]
  have u1 : d * SR ≤ ((cdiv ((rn : Int) * S) rd : Int) : Rat) := by
    apply le_of_mul_le' hd'
    rw [e]; exact Rat.le_trans k1 h2
  have u2 : -((cdiv ((rn : Int) * S) rd : Int) : Rat) ≤ d * SR := by
    apply le_of_mul_le' hd'
    have : (rd : Rat) * -((cdiv ((rn : Int) * S) rd : Int) : Rat) = -((rd : Rat) * ((cdiv ((rn : Int) * S) rd : Int) : Rat)) := by rw [Rat.mul_neg]
    rw [this, e]; grind
  unfold Mem Iv.inflate
  rw [hE]; push_cast
  constructor <;> grind

end KeiperLi
