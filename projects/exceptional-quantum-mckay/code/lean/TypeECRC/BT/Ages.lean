module

public import TypeECRC.BT.Rep
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic

/-!
# The ages of the classes of 2T

`fQ = (0, 1/2, 1/4, 1/3, 1/3, 1/6, 1/6)` in the class order `{1},{-1},[4],[3],[3'],[6],[6']`.

Under `embC : K → ℂ` (`ω ↦ exp(2πi/3)`), the eigenvalues of the defining representation at the
representative `γ_c` are `exp(± 2πi f_c)`:
`charpoly (ρ(γ_c) mapped to ℂ) = (X - exp(2πi f_c)) (X - exp(-2πi f_c))` (`charpoly_rep_eq`).
This comes from `charpoly ρ(g) = X² - χ₂(g) X + 1` (`BT.Rep`), the identity
`(X - e^{2πif})(X - e^{-2πif}) = X² - 2cos(2πf) X + 1` (`roots_age`) and `2 cos(2π f_c) = χ₂(γ_c)`
(`two_cos_age`).
-/

@[expose] public section

open Polynomial

namespace TypeECRC

/-- `e^{±2πif}` are the roots of `X² - 2cos(2πf) X + 1` -/
theorem roots_age (f : ℝ) :
    (X - C (Complex.exp (2 * Real.pi * f * Complex.I))) *
      (X - C (Complex.exp (-(2 * Real.pi * f) * Complex.I))) =
    X ^ 2 - C (2 * Complex.cos (2 * Real.pi * f)) * X + 1 := by
  rw [Complex.two_cos, C_add]
  have h : Complex.exp (2 * Real.pi * f * Complex.I) * Complex.exp (-(2 * Real.pi * f) * Complex.I) = 1 := by
    rw [← Complex.exp_add]; ring_nf; simp
  have hC : C (Complex.exp (2 * Real.pi * f * Complex.I)) * C (Complex.exp (-(2 * Real.pi * f) * Complex.I)) = 1 := by
    rw [← C_mul, h, C_1]
  linear_combination hC

namespace BT

/-- the ages `f_c` -/
def fQ : Fin 7 → ℚ := ![0, 1/2, 1/4, 1/3, 1/3, 1/6, 1/6]

/-- `0 ≤ f_c ≤ 1/2` for every class: the paper's convention that the sector `c` is written with the
smaller member `f_c` of its pair `(f_c, 1 - f_c)` (lem:hgages).

This lemma ALONE pins `f_c` against `1 - f_c`. The cosine `2 cos(2π f)`, the eigenvalues `exp(± 2πi f)`,
the lines `(f_c, 1 - f_c)` and the Bernoulli data (`B_{2j}(f) = B_{2j}(1 - f)`) depend only on the pair,
so the statements `two_cos_age`, `charpoly_rep_eq`, `charpoly_linesBT`, `sectorLog_linesBT` and the
value tables `logTable`, `DTable` (`BT.HgDXBern`) would remain true with an age `f_c` replaced by
`1 - f_c`. `fQ_invc` (`BT.HgDX`) ties `[3]` to `[3']` and `[6]` to `[6']`, so it sees a complement of
one member of such a pair, but not a complement of `[4]` or of both members of a pair.

Proved class by class with `norm_num`, so that a wrong age reduces its case to `False` (control in
`checks/MustFailAges.lean`: the age of `[4]` set to `3/4`). -/
theorem fQ_mem : ∀ c : Fin 7, 0 ≤ fQ c ∧ fQ c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQ]

private theorem tc0 : 2 * Real.cos (2 * Real.pi * ((0 : ℚ) : ℝ)) = ((2 : ℤ) : ℝ) := by
  norm_num
private theorem tc1 : 2 * Real.cos (2 * Real.pi * ((1/2 : ℚ) : ℝ)) = ((-2 : ℤ) : ℝ) := by
  push_cast
  rw [show 2 * Real.pi * (1 / 2) = Real.pi by ring, Real.cos_pi]; norm_num
private theorem tc2 : 2 * Real.cos (2 * Real.pi * ((1/4 : ℚ) : ℝ)) = ((0 : ℤ) : ℝ) := by
  push_cast
  rw [show 2 * Real.pi * (1 / 4) = Real.pi / 2 by ring, Real.cos_pi_div_two]; norm_num
private theorem tc3 : 2 * Real.cos (2 * Real.pi * ((1/3 : ℚ) : ℝ)) = ((-1 : ℤ) : ℝ) := by
  push_cast
  rw [show 2 * Real.pi * (1 / 3) = Real.pi - Real.pi / 3 by ring, Real.cos_pi_sub,
    Real.cos_pi_div_three]; norm_num
private theorem tc5 : 2 * Real.cos (2 * Real.pi * ((1/6 : ℚ) : ℝ)) = ((1 : ℤ) : ℝ) := by
  push_cast
  rw [show 2 * Real.pi * (1 / 6) = Real.pi / 3 by ring, Real.cos_pi_div_three]; norm_num

/-- `2 cos(2π f_c) = χ₂(γ_c)` -/
theorem two_cos_age (c : Fin 7) : 2 * Real.cos (2 * Real.pi * (fQ c : ℝ)) = (vL c : ℝ) := by
  fin_cases c
  · exact tc0
  · exact tc1
  · exact tc2
  · exact tc3
  · exact tc3
  · exact tc5
  · exact tc5

/-- the eigenvalues of `ρ(γ_c)` under `embC` are `exp(± 2πi f_c)` -/
theorem charpoly_rep_eq (c : Fin 7) :
    ((rhoK (toQ (rep c))).map (embC : K →+* ℂ)).charpoly =
      (Polynomial.X - C (Complex.exp (2 * Real.pi * (fQ c : ℝ) * Complex.I))) *
        (Polynomial.X - C (Complex.exp (-(2 * Real.pi * (fQ c : ℝ)) * Complex.I))) := by
  have hv : (embC : K →+* ℂ) (chi 3 (rep c)) = (vL c : ℂ) := by
    rw [chi_rep, XE_row2, iE_intCast, map_intCast]
  have hc : 2 * Complex.cos (2 * Real.pi * (fQ c : ℝ)) = (vL c : ℂ) := by
    have h := congrArg (fun r : ℝ => (r : ℂ)) (two_cos_age c)
    simp only [Complex.ofReal_mul, Complex.ofReal_ofNat, Complex.ofReal_cos,
      Complex.ofReal_intCast] at h
    exact h
  rw [Matrix.charpoly_map, charpoly_rhoK, roots_age, hc]
  simp only [Polynomial.map_add, Polynomial.map_sub, Polynomial.map_mul, Polynomial.map_pow,
    Polynomial.map_X, Polynomial.map_C, Polynomial.map_one, hv]

end BT

end TypeECRC
