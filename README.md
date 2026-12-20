# Sign changes of Keiper-Li second differences

Author: Michaël Perreault (Independent researcher, ORCID https://orcid.org/0009-0003-0017-7658)

Version 1.2, 2026-12-20.

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24447746.svg)](https://doi.org/10.5281/zenodo.24447746)

DOI: [10.5281/zenodo.24447746](https://doi.org/10.5281/zenodo.24447746) (all versions; v1.0 is [10.5281/zenodo.24447747](https://doi.org/10.5281/zenodo.24447747))

Let lambda_n be the Keiper-Li coefficients and c_n = lambda_(n+1) - 2 lambda_n + lambda_(n-1) their second differences, a sequence studied by Keiper in 1992, who showed that the Riemann hypothesis implies |c_n| <= 2 lambda_1. We prove unconditionally via the classical Landau-Pringsheim oscillation argument that c_n is positive for infinitely many n and negative for infinitely many n (Theorem 1). We also give a computer-assisted certificate in exact interval arithmetic, independently cross-checked with Arb, that c_1, ..., c_117 > 0 and c_118 < 0 (Theorem 2), certifying the first sign change (already readable from Johansson's public table) and showing that Conjecture 3.4 of Xiao's preprint (arXiv:2006.13103) first fails at n = 118 (Xiao's n = 119).

Paper: [sign-changes-of-keiper-li-second-differences.pdf](sign-changes-of-keiper-li-second-differences.pdf) (source: [note.md](note.md)). Appendix A of the note derives the error bounds.

## Licences

- Text (`note.md`, `sign-changes-of-keiper-li-second-differences.pdf`) and the archived certificates: CC BY 4.0, see [LICENSE-paper.md](LICENSE-paper.md).
- Code in `code/` and `data/` scripts: MIT, see [LICENSE](LICENSE).

## Rebuild the PDF

The paper was built from `note.md` with mdtexpdf, a Markdown-to-LaTeX converter (pdfLaTeX); run `mdtexpdf convert note.md sign-changes-of-keiper-li-second-differences.pdf --read-metadata`; rebuilding the PDF is optional, and the certificate code in `code/` runs on its own.

## Re-run the certificate

Python 3.10 or later, standard library only. Run from the repository root. The runs write to a folder `out` that you create next to `code/` (it is not part of this repository) and never touch the archived certificates in `code/`; the `diff` lines ignore the `seconds` timing field (no output means identical; they need bash or zsh).

```
mkdir -p out
python3 code/certify_li_second_difference.py --json out/certificate_N64.json
python3 code/certify_li_second_difference.py --N 81 --M 160 --json out/certificate_N81.json
diff <(grep -v '"seconds"' out/certificate_N64.json) <(grep -v '"seconds"' code/certificate_N64.json)
diff <(grep -v '"seconds"' out/certificate_N81.json) <(grep -v '"seconds"' code/certificate_N81.json)
```

Each run takes about a second (N=64 about half a second) and prints the enclosure of c_118 and the indices certified negative. Expected output: both `diff` commands print nothing. The two JSON files in `code/` are the archived outputs; endpoints are integers divided by 2^800.

## Independent cross-check with Arb

A different route (Stieltjes constants, log series, substitution u = z/(1-z)); it certifies c_118 < 0 and c_2, ..., c_117 > 0 (not c_1), in 39 s in the archived run (`code/arb_crosscheck_c118.json`); an earlier published run (`code/arb_crosscheck_c118.out`) took 10 s.

```
pip install python-flint   # version 0.9.0 used
python3 code/arb_crosscheck_c118.py
```

Expected output: as archived in `code/arb_crosscheck_c118.out`.

## Floating-point check and figure data (optional)

These need `pip install mpmath` and Johansson's public table of Keiper-Li coefficients (about 2 MB, not included; source https://fredrikj.net/math/hurwitz_zeta.html, see arXiv:1309.2877):

```
mkdir -p out
curl -o out/keiperli100k20d.txt https://fredrikj.net/math/keiperli100k20d.txt
python3 code/compute_c.py out/keiperli100k20d.txt   # first negative c_n is 118; c_116..c_120
python3 code/c_signs.py out/keiperli100k20d.txt     # sign runs and 66 sign changes below n = 3000
python3 code/make_figure_data.py out/keiperli100k20d.txt   # rewrites data/*.dat used by the figures
```

## Lean 4 check of the logical structure

The folder [`lean/`](lean/) holds a Lean 4 development (Lean v4.36.0, core library only, no Mathlib) of the logical structure of Theorems 1 and 2: 0 `sorry`, 0 `native_decide`, no new axioms, and the independent kernel checker `leanchecker` accepts every module. The theorems use only the standard axioms `propext`, `Classical.choice` and `Quot.sound`.

- `KeiperLi.theorem2 (hc : certOk) (c) (h : Encl c)`: c_n > 0 for 1 <= n <= 117 and c_118 < 0.
- `KeiperLi.xiao_false`: Xiao's conjecture fails once c_118 < 0.
- `KeiperLi.theorem1 (hin : Inputs Reg c)`: c_n > 0 infinitely often and c_n < 0 infinitely often.
- `KeiperLi.main`: the three together.

What is assumed, honestly: the interval certificate `certOk` is checked by running it in Lean (the interpreter `#eval` in `lean/KeiperLi/Check.lean`, which evaluates all three parts of `certOk`, prints PASS for each, and fails with a non-zero exit if any part is false), not by kernel definitional reduction; only c_1 > 0 is kernel-checked (`cert_c1_pos`). The analytic bound (the true c_n lie in the certified intervals, Appendix A) is assumed as the explicit named hypothesis `Encl c`, and the Pringsheim and Landau steps are the fields of the named hypothesis `Inputs`. Details and the commands to re-run are in [lean/README.md](lean/README.md).

## Cite as

Perreault, M. Sign changes of Keiper-Li second differences, version 1.2. https://doi.org/10.5281/zenodo.24447746. See [CITATION.cff](CITATION.cff).
