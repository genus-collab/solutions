module

public import TypeECRC.BO.Relations
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
public import Mathlib.LinearAlgebra.Matrix.Trace

/-!
# The defining 2-dimensional representation of 2O and the row `χ_2`

The paper's convention (main_E_backup.tex, rmk:E7Ilabelling(a), as rmk:E6Ilabelling(a)):
`a + b i + c j + d k ↦ [[a + i b, c + i d], [-c + i d, a - i b]] ∈ SU(2)`.

* `Msu a b c d` : that matrix for real `a,b,c,d`; `Msu_mul` : it is multiplicative for the quaternion
  product; `trace = 2a`, `det = a² + b² + c² + d²`.
* `rhoC q` for `q ∈ ℍ[ℚ(√2)]`, with the coordinates sent to `ℝ` by `embR` (`√2 ↦ +√2`, decision D2);
  `rhoC_mul`; `rhoBO g := rhoC (toQ g)`, a group homomorphism on 2O (`rhoBO_mul`, `rhoBO_one`) with
  values in `SU(2)` (`det_rhoBO = 1`).
* `chiV_eq_two_re : χ_2(g) = 2 Re g` (in `KO`), `chiV_eq_trace : embCO (χ_2(g)) = trace ρ(g)`:
  the row `2` of the certified table is the character of the defining representation, so it is the
  paper's `V = 2` (this, with D2, is what fixes `2` against its Galois conjugate `2'`).
* `charpoly_rhoBO : charpoly ρ(g) = X² - embCO(χ_2(g)) X + 1`.
-/

@[expose] public section

open Quaternion Matrix Polynomial

namespace TypeECRC

namespace BO

/-- the paper's SU(2) matrix of `a + b i + c j + d k` -/
def Msu (a b c d : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![⟨a, b⟩, ⟨c, d⟩; ⟨-c, d⟩, ⟨a, -b⟩]

theorem Msu_mul (a₁ b₁ c₁ d₁ a₂ b₂ c₂ d₂ : ℝ) :
    Msu (a₁ * a₂ - b₁ * b₂ - c₁ * c₂ - d₁ * d₂) (a₁ * b₂ + b₁ * a₂ + c₁ * d₂ - d₁ * c₂)
      (a₁ * c₂ - b₁ * d₂ + c₁ * a₂ + d₁ * b₂) (a₁ * d₂ + b₁ * c₂ - c₁ * b₂ + d₁ * a₂) =
    Msu a₁ b₁ c₁ d₁ * Msu a₂ b₂ c₂ d₂ := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Msu, Matrix.mul_apply, Fin.sum_univ_two, Complex.ext_iff] <;> constructor <;> ring

theorem trace_Msu (a b c d : ℝ) : (Msu a b c d).trace = 2 * (a : ℂ) := by
  rw [Msu, trace_fin_two_of]
  apply Complex.ext <;> simp [two_mul]

theorem det_Msu (a b c d : ℝ) : (Msu a b c d).det = ((a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 : ℝ) : ℂ) := by
  rw [Msu, det_fin_two_of]
  apply Complex.ext <;> simp [sq] <;> ring

/-- the defining representation on `ℍ[ℚ(√2)]`, through `embR : √2 ↦ +√2` -/
noncomputable def rhoC (q : ℍ[KO]) : Matrix (Fin 2) (Fin 2) ℂ :=
  Msu (embR q.re) (embR q.imI) (embR q.imJ) (embR q.imK)

theorem rhoC_mul (p q : ℍ[KO]) : rhoC (p * q) = rhoC p * rhoC q := by
  rw [rhoC, rhoC, rhoC, ← Msu_mul]
  simp only [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul, Quaternion.imK_mul,
    map_sub, map_add, map_mul]

theorem rhoC_one : rhoC 1 = 1 := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [rhoC, Msu, Complex.ext_iff]

theorem trace_rhoC (q : ℍ[KO]) : (rhoC q).trace = embCO (2 * q.re) := by
  rw [rhoC, trace_Msu, embCO_apply, map_mul, map_ofNat]; push_cast; ring

theorem det_rhoC (q : ℍ[KO]) : (rhoC q).det = embCO (Quaternion.normSq q) := by
  rw [rhoC, det_Msu, Quaternion.normSq_def', embCO_apply]
  simp only [map_add, map_pow]

/-- the defining representation of 2O -/
noncomputable def rhoBO (g : BO) : Matrix (Fin 2) (Fin 2) ℂ := rhoC (toQ g)

theorem rhoBO_mul (g h : BO) : rhoBO (g * h) = rhoBO g * rhoBO h := by
  rw [rhoBO, toQ_mul, rhoC_mul]; rfl

theorem rhoBO_one : rhoBO 1 = 1 := by rw [rhoBO, toQ_one, rhoC_one]

/-- `ρ(g) ∈ SU(2)`: determinant `1` -/
theorem det_rhoBO (g : BO) : (rhoBO g).det = 1 := by
  rw [rhoBO, det_rhoC, toQ_normSq, map_one]

/-- the real part of `toQ g` is half the doubled one -/
theorem toQ_re (g : BO) : (toQ g).re = 2⁻¹ * iO (x48 g).re := by
  simp [toQ, qmap_re]

/-- `χ_2(g) = 2 Re g` in `KO` -/
theorem chiV_eq_two_re (g : BO) : chi 2 g = 2 * (toQ g).re := by
  rw [toQ_re, chi, two_re_cert, ← mul_assoc, mul_inv_cancel₀ two_ne_zero, one_mul]

/-- `χ_2(g) = trace ρ(g)` (under `embCO`): the row `2` is the character of the defining representation -/
theorem chiV_eq_trace (g : BO) : embCO (chi 2 g) = (rhoBO g).trace := by
  rw [rhoBO, trace_rhoC, chiV_eq_two_re]

/-- the characteristic polynomial of `ρ(g)` is `X² - χ_2(g) X + 1` -/
theorem charpoly_rhoBO (g : BO) : (rhoBO g).charpoly =
    Polynomial.X ^ 2 - C (embCO (chi 2 g)) * Polynomial.X + 1 := by
  rw [charpoly_fin_two, chiV_eq_trace, det_rhoBO, map_one]

end BO

end TypeECRC
