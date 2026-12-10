module

public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Algebra.Quaternion
public import Mathlib.Analysis.Complex.Basic
public import Mathlib.Analysis.SpecialFunctions.Pow.Real
public import Mathlib.NumberTheory.Real.Irrational
public import Mathlib.Tactic.Linarith

/-!
# The coefficient rings `EO = ℤ[√2]` and `KO = ℚ(√2)` (stage 6, 2O)

* `EO := QuadraticAlgebra ℤ 2 0`: the integral model, `r² = 2` (`r = ⟨0, 1⟩`). All kernel
  certificates (`decide +kernel`) of the 2O layer are computed in `EO` (ring operations only).
* `KO := QuadraticAlgebra ℚ 2 0`: a field (Mathlib's `Field` instance under the `Fact` that `2` is
  not a rational square, from the irrationality of `√2`).
* `iO : EO →+* KO`, injective, commutes with `star`.
* `star` on `KO` is the GALOIS conjugation `x + y√2 ↦ x - y√2` (`star_r2K`). It is NOT the involution
  of `KO` that corresponds to complex conjugation via `embCO`: that one is the identity, since `embCO`
  factors through the real embedding `embR` (`embCO_conj`).
* `embR : KO →ₐ[ℚ] ℝ`, `√2 ↦ +Real.sqrt 2` (decision D2 of the stage-6 brief); `embCO : KO →+* ℂ`
  its composite with `ℝ → ℂ`; `embCO_conj`: complex conjugation fixes `embCO z`, so the involution
  `σ` of the general layer (`χ(g⁻¹) = σ χ(g)`) is `RingHom.id KO` for 2O.
* `qmap f : ℍ[R] →+* ℍ[S]`, the coordinatewise map of quaternions along a ring map `f`.
-/

@[expose] public section

namespace TypeECRC

/-- `ℤ[√2]`, `r² = 2 + 0·r` -/
abbrev EO := QuadraticAlgebra ℤ 2 0

/-- `ℚ(√2)`, `r² = 2 + 0·r` -/
abbrev KO := QuadraticAlgebra ℚ 2 0

/-- the hypothesis of Mathlib's `Field` instance on `KO`: `2` has no rational square root -/
instance factKO : Fact (∀ r : ℚ, r ^ 2 ≠ 2 + 0 * r) := by
  refine ⟨fun r h => ?_⟩
  have h2 : ((r : ℝ)) ^ 2 = 2 := by
    have := congrArg (fun q : ℚ => (q : ℝ)) h
    simpa using this
  have habs : Real.sqrt 2 = |(r : ℝ)| := by rw [← h2, Real.sqrt_sq_eq_abs]
  have : Real.sqrt 2 = ((|r| : ℚ) : ℝ) := by rw [habs]; push_cast; rfl
  exact irrational_sqrt_two.ne_rat |r| this

example : Field KO := inferInstance

/-- the generator `√2` of `EO` -/
def r2E : EO := ⟨0, 1⟩

/-- the generator `√2` of `KO` -/
def r2K : KO := ⟨0, 1⟩

theorem r2E_sq : r2E * r2E = 2 := by decide +kernel
theorem r2K_sq : r2K * r2K = 2 := by
  ext <;> simp [r2K]

/-- `star` is the Galois conjugation `√2 ↦ -√2` -/
theorem star_r2E : star r2E = -r2E := by decide +kernel
theorem star_r2K : star r2K = -r2K := by
  ext <;> simp [r2K]

/-- `ℤ[√2] → ℚ(√2)` -/
def iO : EO →+* KO := QuadraticAlgebra.mapRingHom (Int.castRingHom ℚ) 2 0

theorem iO_apply (z : EO) : iO z = ⟨(z.re : ℚ), (z.im : ℚ)⟩ := rfl

theorem iO_injective : Function.Injective iO :=
  QuadraticAlgebra.mapRingHom_injective _ _ _ Int.cast_injective

theorem iO_star (z : EO) : iO (star z) = star (iO z) :=
  QuadraticAlgebra.mapRingHom_star _ _ _ z

theorem iO_r2E : iO r2E = r2K := by
  ext <;> simp [iO_apply, r2E, r2K]

theorem iO_intCast (n : ℤ) : iO (n : EO) = (n : KO) := map_intCast iO n

theorem iO_ne_zero {z : EO} (h : z ≠ 0) : iO z ≠ 0 := by
  intro h0; exact h (iO_injective (by rw [h0, map_zero]))

/-- `√2 · √2 = 2 • 1 + 0 • √2` in `ℝ`, the relation of `lift` -/
lemma sqrt2_rel : Real.sqrt 2 * Real.sqrt 2 = (2 : ℚ) • (1 : ℝ) + (0 : ℚ) • Real.sqrt 2 := by
  rw [Real.mul_self_sqrt (by norm_num)]; simp

/-- the real embedding `KO → ℝ`, `√2 ↦ +√2` (decision D2) -/
noncomputable def embR : KO →ₐ[ℚ] ℝ := QuadraticAlgebra.lift ⟨Real.sqrt 2, sqrt2_rel⟩

theorem embR_apply (z : KO) : embR z = (z.re : ℝ) + (z.im : ℝ) * Real.sqrt 2 := by
  simp [embR, Rat.smul_def]

theorem embR_r2K : embR r2K = Real.sqrt 2 := by
  rw [embR_apply]; simp [r2K]

theorem embR_injective : Function.Injective embR := embR.toRingHom.injective

/-- the Galois conjugation is NOT the identity under `embR`: `embR (star √2) = -√2` -/
theorem embR_star_r2K : embR (star r2K) = -Real.sqrt 2 := by
  rw [star_r2K, map_neg, embR_r2K]

/-- `KO → ℂ` through `ℝ` -/
noncomputable def embCO : KO →+* ℂ := Complex.ofRealHom.comp (embR : KO →+* ℝ)

theorem embCO_apply (z : KO) : embCO z = ((embR z : ℝ) : ℂ) := rfl

theorem embCO_injective : Function.Injective embCO :=
  embCO.injective

/-- complex conjugation fixes the image of `KO` under `embCO`: `conj (embCO z) = embCO (id z)`. So the
`σ` of the general layer (the involution of `KO` corresponding to complex conjugation via `embCO`) is
the identity of `KO`; it is not the complex conjugation itself, which acts on `ℂ` -/
theorem embCO_conj (z : KO) : (starRingEnd ℂ) (embCO z) = embCO (RingHom.id KO z) := by
  rw [embCO_apply, Complex.conj_ofReal]; rfl

/-! ### Quaternions: the coordinatewise map -/

section qmap

variable {R S : Type*} [CommRing R] [CommRing S]

open Quaternion

/-- the coordinatewise map `ℍ[R] → ℍ[S]` along `f` -/
def qmap (f : R →+* S) : ℍ[R] →+* ℍ[S] where
  toFun q := ⟨f q.re, f q.imI, f q.imJ, f q.imK⟩
  map_one' := by ext <;> simp
  map_mul' p q := by
    ext <;> simp only [Quaternion.re_mul, Quaternion.imI_mul, Quaternion.imJ_mul,
      Quaternion.imK_mul, map_sub, map_add, map_mul]
  map_zero' := by ext <;> simp
  map_add' p q := by ext <;> simp

theorem qmap_re (f : R →+* S) (q : ℍ[R]) : (qmap f q).re = f q.re := rfl
theorem qmap_imI (f : R →+* S) (q : ℍ[R]) : (qmap f q).imI = f q.imI := rfl
theorem qmap_imJ (f : R →+* S) (q : ℍ[R]) : (qmap f q).imJ = f q.imJ := rfl
theorem qmap_imK (f : R →+* S) (q : ℍ[R]) : (qmap f q).imK = f q.imK := rfl

theorem qmap_injective (f : R →+* S) (hf : Function.Injective f) : Function.Injective (qmap f) := by
  intro p q h
  have h1 := congrArg QuaternionAlgebra.re h
  have h2 := congrArg QuaternionAlgebra.imI h
  have h3 := congrArg QuaternionAlgebra.imJ h
  have h4 := congrArg QuaternionAlgebra.imK h
  simp only [qmap_re, qmap_imI, qmap_imJ, qmap_imK] at h1 h2 h3 h4
  exact QuaternionAlgebra.ext (hf h1) (hf h2) (hf h3) (hf h4)

theorem qmap_star (f : R →+* S) (q : ℍ[R]) : qmap f (star q) = star (qmap f q) := by
  ext <;> simp [qmap_re, qmap_imI, qmap_imJ, qmap_imK]

theorem qmap_normSq (f : R →+* S) (q : ℍ[R]) :
    Quaternion.normSq (qmap f q) = f (Quaternion.normSq q) := by
  simp only [Quaternion.normSq_def', qmap_re, qmap_imI, qmap_imJ, qmap_imK, map_add, map_pow]

end qmap

end TypeECRC
