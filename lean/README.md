# Lean 4 development

A Lean 4 development of the logical structure of Theorems 1 and 2 of the note. Lean v4.36.0 (see `lean-toolchain`), core library only, no Mathlib. No `sorry`, no `native_decide`, no new `axiom`.

## Build and check

```
lake build KeiperLi KeiperLi.Axioms KeiperLi.Check
lake env leanchecker KeiperLi.Main KeiperLi.Certificate
lake env lean KeiperLi/Axioms.lean
```

`lake build` compiles everything (under a minute on a build host). `leanchecker` replays the compiled proofs in an independent kernel; to check all modules in one call, raise the stack limit first (`ulimit -s unlimited`), since the certificate terms are deep. The last command prints the axioms of `theorem2` and `theorem1`: only `propext`, `Classical.choice` and `Quot.sound`.

## Files

- `KeiperLi/Compute.lean`: exact integer interval arithmetic (endpoints are integers divided by 2^800) and the certificate algorithm, a port of `code/certify_li_second_difference.py`.
- `KeiperLi/Certificate.lean`: the certificate `cert` for c_0, ..., c_118 with parameters N = 36, M = 64, and the proposition `certOk` (c_1, ..., c_117 have positive lower endpoints, c_118 has a negative upper endpoint and the stated enclosure). `cert_c1_pos` checks c_1 > 0 in the kernel (`decide +kernel`).
- `KeiperLi/Check.lean`: evaluates all three parts of `certOk` with the interpreter (`#eval`): the c_1, ..., c_117 lower endpoints, the c_118 upper endpoint, and the c_118 enclosure. It prints PASS for each part and `certOk: all 3 parts pass`, and throws (non-zero exit) if any part is false.
- `KeiperLi/Sound.lean`: proved interval rules for addition, negation, subtraction, rational rounding, division by an integer and inflation.
- `KeiperLi/Bridge.lean`: the hypothesis `Encl c` and `theorem2`.
- `KeiperLi/Analytic.lean`: the hypothesis structure `Inputs`, `theorem1` and `xiao_false`.
- `KeiperLi/Main.lean`: `main`, all statements together.
- `KeiperLi/Axioms.lean`: `#print axioms`.

## What is assumed

- `hc : certOk`. The full certificate is checked by running it in Lean (the interpreter `#eval` in `Check.lean`, which evaluates all three parts and exits non-zero if any fails), not by kernel definitional reduction. Kernel reduction of all 118 coefficients was measured infeasible; only c_1 > 0 is kernel-checked.
- `Encl c`. The analytic bound, that the true c_n lie in the certified intervals (the Euler-Maclaurin and Cauchy circle bounds of Appendix A), is an explicit named hypothesis. The interval multiplication rule is not proved.
- `Inputs Reg c`. The analytic inputs of Theorem 1 (the Pringsheim and Landau steps) are the fields of this named hypothesis. Lean core has no complex numbers and no xi function; c is modelled as a function from the natural numbers to the rationals.
