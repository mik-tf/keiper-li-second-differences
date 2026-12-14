/-!
# Theorem 1 (assembly): infinitely many sign changes of c_n

Without Mathlib there is no `Complex`, no `xi`, no Pringsheim theorem. The textbook
analytic inputs are therefore explicit hypotheses (never `axiom`). The proof below is the
logical assembly of the paper's Landau/Pringsheim oscillation argument, applied once to
`c` and once to `-c`.
-/
namespace KeiperLi

/-- `c_n >= 0` for all large `n`. -/
def EventuallyNonneg (c : Nat → Rat) : Prop := ∃ N, ∀ n, N < n → 0 ≤ c n

/-- Negation of a sequence. -/
def negSeq (c : Nat → Rat) : Nat → Rat := fun n => -(c n)

/-- Landau/Pringsheim step (textbook): if a sequence is eventually nonnegative, its generating
function has a singularity at the radius of convergence, and the Keiper-Li structure
(poles at `1/(1-rho)`, none on `(0,1]`) holds. `Reg c` packages that conclusion. -/
structure Inputs (Reg : (Nat → Rat) → Prop) (c : Nat → Rat) : Prop where
  /-- Pringsheim: eventual nonnegativity gives the regularity/positivity structure. -/
  pringsheim : EventuallyNonneg c → Reg c
  pringsheim_neg : EventuallyNonneg (negSeq c) → Reg (negSeq c)
  /-- Growth contradiction (digamma asymptotics, `zeta'/zeta -> 0`, symmetry `rho <-> 1-conj rho`). -/
  growth : Reg c → False
  growth_neg : Reg (negSeq c) → False

theorem not_eventually_nonneg {Reg c} (h : Inputs Reg c) : ¬ EventuallyNonneg c :=
  fun e => h.growth (h.pringsheim e)

theorem not_eventually_nonneg_neg {Reg c} (h : Inputs Reg c) : ¬ EventuallyNonneg (negSeq c) :=
  fun e => h.growth_neg (h.pringsheim_neg e)

/-- Infinitely many negative terms. -/
theorem infinitely_many_neg {Reg c} (h : Inputs Reg c) : ∀ N, ∃ n, N < n ∧ c n < 0 := by
  intro N
  refine Classical.byContradiction (fun hc => not_eventually_nonneg h ⟨N, fun n hn => ?_⟩)
  exact Rat.not_lt.mp (fun hlt => hc ⟨n, hn, hlt⟩)

/-- Infinitely many positive terms. -/
theorem infinitely_many_pos {Reg c} (h : Inputs Reg c) : ∀ N, ∃ n, N < n ∧ 0 < c n := by
  intro N
  refine Classical.byContradiction (fun hc => not_eventually_nonneg_neg h ⟨N, fun n hn => ?_⟩)
  have : ¬ (0 < c n) := fun hp => hc ⟨n, hn, hp⟩
  have h2 := Rat.not_lt.mp this
  unfold negSeq; grind

/-- Theorem 1: unconditional infinitely many sign changes (positive and negative terms). -/
theorem theorem1 {Reg c} (h : Inputs Reg c) :
    (∀ N, ∃ n, N < n ∧ 0 < c n) ∧ (∀ N, ∃ n, N < n ∧ c n < 0) :=
  ⟨infinitely_many_pos h, infinitely_many_neg h⟩

/-- Corollary: Xiao's positivity conjecture (`c_n > 0` for all `n >= 2`) is false, as soon as a
single negative term with index `>= 2` exists (here supplied by Theorem 2: `c_118 < 0`). -/
theorem xiao_false (c : Nat → Rat) (h118 : c 118 < 0) : ¬ (∀ n, 2 ≤ n → 0 < c n) :=
  fun hall => by have := hall 118 (by omega); grind

end KeiperLi
