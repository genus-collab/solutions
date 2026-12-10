module

public import TypeECRC.BO.Rep
public import TypeECRC.BT.Ages
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Basic

/-!
# The ages of the classes of 2O

lem:hgages (main_E_backup.tex): `fQ = (0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4)` in the class order
`{1},{-1},[4],[3],[6],[8],[8'],[4']` (the second `1/4` is the sector `[4']`), `f_0 = 0`.

* `two_cos_age : 2 cos(2π f_c) = embR (χ_2(γ_c))`, with `embR : √2 ↦ +√2` (decision D2); the values
  are `2, -2, 0, -1, 1, √2, -√2, 0` (`cos(π/4) = √2/2`, Mathlib's `Real.cos_pi_div_four`). D2 is what
  makes `[8]` the class of age `1/8` and `[8']` that of age `3/8` (`age_swap_bad`).
* `charpoly_rep_eq : charpoly ρ(γ_c) = (X - exp(2πi f_c))(X - exp(-2πi f_c))` over `ℂ`, from
  `charpoly ρ(g) = X² - χ_2(g) X + 1` (`BO.Rep`) and the generic `TypeECRC.roots_age` (`BT.Ages`).
-/

@[expose] public section

open Polynomial

namespace TypeECRC

namespace BO

/-- the ages `f_c` -/
def fQ : Fin 8 → ℚ := ![0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4]

/-- `0 ≤ f_c ≤ 1/2` for every class: the paper's convention that the sector `c` is written with the
smaller member `f_c` of its pair `(f_c, 1 - f_c)` (lem:hgages).

This lemma ALONE pins `f_c` against `1 - f_c`. The cosine `2 cos(2π f)`, the eigenvalues `exp(± 2πi f)`,
the lines `(f_c, 1 - f_c)` and the Bernoulli data (`B_{2j}(f) = B_{2j}(1 - f)`) depend only on the pair,
so `two_cos_age`, `charpoly_rep_eq`, `charpoly_linesBO`, `sectorLog_linesBO` and the value tables
`logTable`, `DTable` would still be proved with an age `f_c` replaced by `1 - f_c` (stage-6 review,
fault B: the age of `[8']` set to `5/8`).

Proved class by class with `norm_num`, so that a wrong age reduces its case to `False` (control in
`checks/MustFailBO.lean`). -/
theorem fQ_mem : ∀ c : Fin 8, 0 ≤ fQ c ∧ fQ c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQ]

/-- the values of `χ_2` on the classes, in `ℝ` under `embR` -/
noncomputable def vR : Fin 8 → ℝ := ![2, -2, 0, -1, 1, Real.sqrt 2, -Real.sqrt 2, 0]

theorem embR_chiV (c : Fin 8) : embR (chi 2 (rep c)) = vR c := by
  rw [chi_rep]
  fin_cases c
  · show embR (iO 2) = 2; rw [map_ofNat, map_ofNat]
  · show embR (iO (-2)) = -2; rw [map_neg, map_neg, map_ofNat, map_ofNat]
  · show embR (iO 0) = 0; rw [map_zero, map_zero]
  · show embR (iO (-1)) = -1; rw [map_neg, map_neg, map_one, map_one]
  · show embR (iO 1) = 1; rw [map_one, map_one]
  · show embR (iO r2E) = Real.sqrt 2; rw [iO_r2E, embR_r2K]
  · show embR (iO (-r2E)) = -Real.sqrt 2; rw [map_neg, map_neg, iO_r2E, embR_r2K]
  · show embR (iO 0) = 0; rw [map_zero, map_zero]

private theorem tc0 : 2 * Real.cos (2 * Real.pi * ((0 : ℚ) : ℝ)) = 2 := by norm_num
private theorem tc1 : 2 * Real.cos (2 * Real.pi * ((1/2 : ℚ) : ℝ)) = -2 := by
  push_cast
  rw [show 2 * Real.pi * (1 / 2) = Real.pi by ring, Real.cos_pi]; norm_num
private theorem tc2 : 2 * Real.cos (2 * Real.pi * ((1/4 : ℚ) : ℝ)) = 0 := by
  push_cast
  rw [show 2 * Real.pi * (1 / 4) = Real.pi / 2 by ring, Real.cos_pi_div_two]; norm_num
private theorem tc3 : 2 * Real.cos (2 * Real.pi * ((1/3 : ℚ) : ℝ)) = -1 := by
  push_cast
  rw [show 2 * Real.pi * (1 / 3) = Real.pi - Real.pi / 3 by ring, Real.cos_pi_sub,
    Real.cos_pi_div_three]; norm_num
private theorem tc4 : 2 * Real.cos (2 * Real.pi * ((1/6 : ℚ) : ℝ)) = 1 := by
  push_cast
  rw [show 2 * Real.pi * (1 / 6) = Real.pi / 3 by ring, Real.cos_pi_div_three]; norm_num
private theorem tc5 : 2 * Real.cos (2 * Real.pi * ((1/8 : ℚ) : ℝ)) = Real.sqrt 2 := by
  push_cast
  rw [show 2 * Real.pi * (1 / 8) = Real.pi / 4 by ring, Real.cos_pi_div_four]; ring
private theorem tc6 : 2 * Real.cos (2 * Real.pi * ((3/8 : ℚ) : ℝ)) = -Real.sqrt 2 := by
  push_cast
  rw [show 2 * Real.pi * (3 / 8) = Real.pi - Real.pi / 4 by ring, Real.cos_pi_sub,
    Real.cos_pi_div_four]; ring

/-- `2 cos(2π f_c) = χ_2(γ_c)` under `embR` -/
theorem two_cos_age (c : Fin 8) : 2 * Real.cos (2 * Real.pi * (fQ c : ℝ)) = embR (chi 2 (rep c)) := by
  rw [embR_chiV]
  fin_cases c
  · exact tc0
  · exact tc1
  · exact tc2
  · exact tc3
  · exact tc4
  · exact tc5
  · exact tc6
  · exact tc2

/-- the eigenvalues of `ρ(γ_c)` are `exp(± 2πi f_c)` -/
theorem charpoly_rep_eq (c : Fin 8) :
    (rhoBO (rep c)).charpoly =
      (Polynomial.X - C (Complex.exp (2 * Real.pi * (fQ c : ℝ) * Complex.I))) *
        (Polynomial.X - C (Complex.exp (-(2 * Real.pi * (fQ c : ℝ)) * Complex.I))) := by
  have hc : 2 * Complex.cos (2 * Real.pi * (fQ c : ℝ)) = embCO (chi 2 (rep c)) := by
    have h := congrArg (fun r : ℝ => (r : ℂ)) (two_cos_age c)
    simp only [Complex.ofReal_mul, Complex.ofReal_ofNat, Complex.ofReal_cos] at h
    rw [embCO_apply]; exact h
  rw [charpoly_rhoBO, roots_age, hc]

/-- control (D2): with the ages of `[8]` and `[8']` exchanged, `2 cos(2π f) = χ_2` fails at `[8]` -/
theorem age_swap_bad : 2 * Real.cos (2 * Real.pi * (fQ 6 : ℝ)) ≠ embR (chi 2 (rep 5)) := by
  rw [embR_chiV]
  show 2 * Real.cos (2 * Real.pi * ((3/8 : ℚ) : ℝ)) ≠ Real.sqrt 2
  rw [tc6]
  have : 0 < Real.sqrt 2 := by positivity
  intro h
  linarith

end BO

end TypeECRC
