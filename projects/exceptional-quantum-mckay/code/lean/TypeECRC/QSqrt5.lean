module

public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Data.Rat.Sqrt
public import Mathlib.Data.Rat.Lemmas
public import Mathlib.Analysis.SpecialFunctions.Pow.Real
public import Mathlib.Analysis.Complex.Basic
public import Mathlib.Tactic.Linarith

/-!
# The coefficient rings `Z5 = ℤ[φ]` and `K5 = ℚ(√5) = ℚ(φ)` (for 2I)

* `Z5 := QuadraticAlgebra ℤ 1 1`: the integral model, `φ² = 1 + φ` (`φ = (1+√5)/2`, `φ⁻¹ = φ - 1`).
  All kernel certificates (`decide +kernel`) of the 2I layer are computed in `Z5` (ring operations only).
* `K5 := QuadraticAlgebra ℚ 1 1`: a field (Mathlib's `Field` instance under the `Fact` that
  `X² - X - 1` has no rational root, i.e. `5` is not a rational square).
* `iZ5 : Z5 →+* K5`, injective, commutes with `star`.
* `star` on `K5` is the Galois conjugation `x + y φ ↦ (x + y) - y φ`, i.e. `φ ↦ 1 - φ = -φ⁻¹`,
  `√5 ↦ -√5` (`star_phiK`, `emb5R_star_phi`). It is NOT complex conjugation: `K5` is real.
* `emb5R : K5 →ₐ[ℚ] ℝ` sends `φ` to `(1 + √5)/2 > 0` (decision D2); `emb5C := ofReal ∘ emb5R`.
  Under `emb5C`, complex conjugation acts trivially on `K5` (`emb5C_conj`): the conjugation `σ`
  of eq:hgDX is the identity of `K5`.
-/

@[expose] public section

namespace TypeECRC

/-- `ℤ[φ]`, `φ² = 1 + φ`. -/
abbrev Z5 := QuadraticAlgebra ℤ 1 1

/-- `ℚ(φ) = ℚ(√5)`, `φ² = 1 + φ`. -/
abbrev K5 := QuadraticAlgebra ℚ 1 1

/-- `5` is not a rational square -/
theorem not_isSquare_five : ¬ IsSquare (5 : ℚ) := by
  rw [show (5 : ℚ) = ((5 : ℕ) : ℚ) by norm_num, Rat.isSquare_natCast_iff]
  decide +kernel

/-- the hypothesis of Mathlib's `Field` instance on `K5`: `X² - X - 1` has no rational root -/
instance factK5 : Fact (∀ r : ℚ, r ^ 2 ≠ 1 + 1 * r) :=
  ⟨fun r h => not_isSquare_five ⟨2 * r - 1, by linear_combination -4 * h⟩⟩

example : Field K5 := inferInstance

/-- `φ ∈ ℤ[φ]` -/
def phiZ : Z5 := ⟨0, 1⟩
/-- `φ⁻¹ = φ - 1 ∈ ℤ[φ]` -/
def phiInvZ : Z5 := ⟨-1, 1⟩

/-- `φ ∈ K5` -/
def phiK : K5 := ⟨0, 1⟩

theorem phiZ_sq : phiZ * phiZ = 1 + phiZ := by decide
theorem phiZ_mul_inv : phiZ * phiInvZ = 1 := by decide
theorem phiK_rel : phiK ^ 2 = phiK + 1 := by decide +kernel

/-- `star φ = 1 - φ = -φ⁻¹` (the Galois conjugation) -/
theorem star_phiZ : star phiZ = -phiInvZ := by decide
theorem star_phiK : star phiK = 1 - phiK := by decide +kernel
theorem star_ne_id : star phiK ≠ phiK := by decide +kernel

/-- `ℤ[φ] → ℚ(φ)` -/
def iZ5 : Z5 →+* K5 := QuadraticAlgebra.mapRingHom (Int.castRingHom ℚ) 1 1

theorem iZ5_injective : Function.Injective iZ5 :=
  QuadraticAlgebra.mapRingHom_injective _ _ _ Int.cast_injective

theorem iZ5_star (z : Z5) : iZ5 (star z) = star (iZ5 z) :=
  QuadraticAlgebra.mapRingHom_star _ _ _ z

theorem iZ5_phi : iZ5 phiZ = phiK := by decide +kernel

theorem iZ5_intCast (n : ℤ) : iZ5 (n : Z5) = (n : K5) := map_intCast iZ5 n

theorem iZ5_ne_zero {z : Z5} (h : z ≠ 0) : iZ5 z ≠ 0 := by
  intro h0; exact h (iZ5_injective (by rw [h0, map_zero]))

/-! ## The real embedding `φ ↦ (1 + √5)/2` -/

/-- the golden ratio in `ℝ` -/
noncomputable def phiR : ℝ := (1 + Real.sqrt 5) / 2

theorem phiR_sq : phiR * phiR = 1 + phiR := by
  have h5 : Real.sqrt 5 * Real.sqrt 5 = 5 := Real.mul_self_sqrt (by norm_num)
  unfold phiR; linear_combination h5 / 4

theorem phiR_pos : 0 < phiR := by
  unfold phiR; positivity

theorem phiR_rel : phiR * phiR = (1 : ℚ) • (1 : ℝ) + (1 : ℚ) • phiR := by
  rw [one_smul, one_smul, phiR_sq]

/-- `K5 → ℝ`, `φ ↦ (1 + √5)/2` (decision D2) -/
noncomputable def emb5R : K5 →ₐ[ℚ] ℝ := QuadraticAlgebra.lift ⟨phiR, phiR_rel⟩

theorem emb5R_apply (z : K5) : emb5R z = (z.re : ℝ) + (z.im : ℝ) * phiR := by
  simp [emb5R, Algebra.smul_def, mul_comm]

theorem emb5R_phi : emb5R phiK = (1 + Real.sqrt 5) / 2 := by
  rw [emb5R_apply]; simp [phiK, phiR]

theorem emb5R_injective : Function.Injective emb5R := emb5R.toRingHom.injective

/-- `star` is the Galois conjugation `√5 ↦ -√5`: `emb5R (star φ) = (1 - √5)/2` -/
theorem emb5R_star_phi : emb5R (star phiK) = (1 - Real.sqrt 5) / 2 := by
  rw [star_phiK, map_sub, map_one, emb5R_phi]; ring

/-- `K5 → ℂ` through `ℝ` -/
noncomputable def emb5C : K5 →+* ℂ := (Complex.ofRealHom).comp emb5R.toRingHom

theorem emb5C_apply (z : K5) : emb5C z = ((emb5R z : ℝ) : ℂ) := rfl

/-- complex conjugation is trivial on `K5` under `emb5C` (`K5` is real) -/
theorem emb5C_conj (z : K5) : (starRingEnd ℂ) (emb5C z) = emb5C z := by
  rw [emb5C_apply, Complex.conj_ofReal]

end TypeECRC
