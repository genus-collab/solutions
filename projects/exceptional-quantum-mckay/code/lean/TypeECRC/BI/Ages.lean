module

public import TypeECRC.BI.Rep
public import TypeECRC.BT.Ages
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# The ages of the classes of 2I

`fQ = (0, 1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10)` in the class order
`{1},{-1},[4],[3],[6],[5],[5'],[10],[10']` (lem:hgages).

Under `emb5R : K5 → ℝ` (`φ ↦ (1+√5)/2`, decision D2), `2 cos(2π f_c) = χ₂(γ_c)` (`two_cos_age`;
`cos(π/5) = (1+√5)/4` from Mathlib, then the double-angle and `π - x` formulas; stated against the
typed vector `vR`, which `emb5R_chiV` ties to the table; `two_cos_age_chi` is the combined form
`2 cos(2π f_c) = emb5R (χ₂(γ_c))`). With
`charpoly ρ(g) = X² - χ₂(g) X + 1` (`BI.Rep`) and `TypeECRC.roots_age` (from `BT.Ages`), the
eigenvalues of the defining representation at `γ_c` are `exp(± 2πi f_c)` (`charpoly_rep_eq`).
D2 is what separates `[5]` (`f = 1/5`, `χ₂ = φ⁻¹`) from `[5']` (`f = 2/5`, `χ₂ = -φ`) and
`[10]` from `[10']`; the Galois-conjugate embedding would exchange them.
-/

@[expose] public section

open Polynomial

namespace TypeECRC

namespace BI

/-- the ages `f_c` -/
def fQ : Fin 9 → ℚ := ![0, 1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10]

/-- `0 ≤ f_c ≤ 1/2` for every class: the paper's convention that the sector `c` is written with the
smaller member `f_c` of its pair `(f_c, 1 - f_c)` (lem:hgages).

This lemma ALONE pins `f_c` against `1 - f_c`. The cosine `2 cos(2π f)`, the eigenvalues `exp(± 2πi f)`,
the lines `(f_c, 1 - f_c)` and the Bernoulli data (`B_{2j}(f) = B_{2j}(1 - f)`) depend only on the pair,
so the statements `two_cos_age`, `two_cos_age_chi`, `charpoly_rep_eq`, `charpoly_linesBI`,
`sectorLog_linesBI` and the value tables `logTable`, `DTable` (`BI.HgDXBern`) would remain true with
an age `f_c` replaced by `1 - f_c`; `fQ_invc` holds for any table (`invc = id`).

Proved class by class with `norm_num`, so that a wrong age reduces its case to `False` (control in
`checks/MustFailAges.lean`: the age of `[10']` set to `7/10`). -/
theorem fQ_mem : ∀ c : Fin 9, 0 ≤ fQ c ∧ fQ c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQ]

/-- `χ₂(γ_c)` under `emb5R`: `(2, -2, 0, -1, 1, φ - 1, -φ, φ, 1 - φ)`, `φ = (1+√5)/2` -/
noncomputable def vR : Fin 9 → ℝ := ![2, -2, 0, -1, 1, phiR - 1, -phiR, phiR, 1 - phiR]

theorem iZ5_phiInv : iZ5 phiInvZ = phiK - 1 := by decide +kernel

theorem emb5R_phiR : emb5R phiK = phiR := by rw [emb5R_apply]; simp [phiK]

theorem emb5R_chiV (c : Fin 9) : emb5R (chi 1 (rep c)) = vR c := by
  rw [chi_rep]
  fin_cases c <;> simp [XE, vR, iZ5_phi, iZ5_phiInv, emb5R_phiR, map_ofNat]

theorem sqrt5_sq : Real.sqrt 5 * Real.sqrt 5 = 5 := Real.mul_self_sqrt (by norm_num)

theorem cos_two_pi_div_five : Real.cos (2 * Real.pi / 5) = (Real.sqrt 5 - 1) / 4 := by
  rw [show 2 * Real.pi / 5 = 2 * (Real.pi / 5) by ring, Real.cos_two_mul, Real.cos_pi_div_five]
  linear_combination sqrt5_sq / 8

/-- `2 cos(2π f_c) = χ₂(γ_c)` under `emb5R` -/
theorem two_cos_age (c : Fin 9) : 2 * Real.cos (2 * Real.pi * (fQ c : ℝ)) = vR c := by
  fin_cases c
  · norm_num [fQ, vR]
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 2) = Real.pi by ring, Real.cos_pi]; norm_num
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 4) = Real.pi / 2 by ring, Real.cos_pi_div_two]; norm_num
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 3) = Real.pi - Real.pi / 3 by ring, Real.cos_pi_sub,
      Real.cos_pi_div_three]; norm_num
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 6) = Real.pi / 3 by ring, Real.cos_pi_div_three]; norm_num
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 5) = 2 * Real.pi / 5 by ring, cos_two_pi_div_five]
    simp [phiR]; ring
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (2 / 5) = Real.pi - Real.pi / 5 by ring, Real.cos_pi_sub,
      Real.cos_pi_div_five]
    simp [phiR]; ring
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (1 / 10) = Real.pi / 5 by ring, Real.cos_pi_div_five]
    simp [phiR]; ring
  · simp only [fQ, vR]; push_cast
    rw [show 2 * Real.pi * (3 / 10) = Real.pi - 2 * Real.pi / 5 by ring, Real.cos_pi_sub,
      cos_two_pi_div_five]
    simp [phiR]; ring

/-- `2 cos(2π f_c) = emb5R (χ₂(γ_c))`, stated directly against the character (`two_cos_age` with
`emb5R_chiV`) -/
theorem two_cos_age_chi (c : Fin 9) :
    2 * Real.cos (2 * Real.pi * (fQ c : ℝ)) = emb5R (chi 1 (rep c)) := by
  rw [two_cos_age, emb5R_chiV]

/-- the eigenvalues of `ρ(γ_c)` (over `ℂ`, `φ ↦ (1+√5)/2`) are `exp(± 2πi f_c)` -/
theorem charpoly_rep_eq (c : Fin 9) :
    (rhoC (toQ (rep c))).charpoly =
      (Polynomial.X - C (Complex.exp (2 * Real.pi * (fQ c : ℝ) * Complex.I))) *
        (Polynomial.X - C (Complex.exp (-(2 * Real.pi * (fQ c : ℝ)) * Complex.I))) := by
  have hv : emb5C (chi 1 (rep c)) = (vR c : ℂ) := by
    rw [emb5C_apply, emb5R_chiV]
  have hc : 2 * Complex.cos (2 * Real.pi * (fQ c : ℝ)) = (vR c : ℂ) := by
    have h := congrArg (fun r : ℝ => (r : ℂ)) (two_cos_age c)
    simp only [Complex.ofReal_mul, Complex.ofReal_ofNat, Complex.ofReal_cos] at h
    exact h
  rw [charpoly_rhoC, roots_age, hc, hv]

/-- the ages are invariant under inversion (trivially: `invc = id`) -/
theorem fQ_invc : ∀ c : Fin 9, fQ (invc c) = fQ c := fun _ => rfl

end BI

end TypeECRC
