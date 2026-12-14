import KeiperLi.Bridge
import KeiperLi.Analytic
namespace KeiperLi
/-- Final statement: under the interval-enclosure hypothesis, Xiao's conjecture fails at 118,
and under the analytic inputs the sign changes recur forever. -/
theorem main {Reg c} (hc : certOk) (henc : Encl c) (hin : Inputs Reg c) :
    ((∀ n, 1 ≤ n → n ≤ 117 → 0 < c n) ∧ c 118 < 0 ∧ ¬ (∀ n, 2 ≤ n → 0 < c n)) ∧
    ((∀ N, ∃ n, N < n ∧ 0 < c n) ∧ (∀ N, ∃ n, N < n ∧ c n < 0)) :=
  have t2 := theorem2 hc c henc
  ⟨⟨t2.1, t2.2, xiao_false c t2.2⟩, theorem1 hin⟩
end KeiperLi
