module

public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
public import Mathlib.RingTheory.RootsOfUnity.Complex
public import Mathlib.Analysis.Complex.Basic
public import Mathlib.Tactic.Linarith

/-!
# The coefficient rings `E = ℤ[ω]` and `K = ℚ(ω)`

* `E := QuadraticAlgebra ℤ (-1) (-1)`: the integral model, `ω² = -1 - ω`. All kernel certificates
  (`decide +kernel`) of the 2T layer are computed in `E` (ring operations only, no division).
* `K := QuadraticAlgebra ℚ (-1) (-1)`: a field (Mathlib's `Field` instance under a `Fact`).
  The statements are Galois-generic: they hold in `K` without choosing a complex embedding.
* `iE : E →+* K`, the injective map induced by `ℤ → ℚ`; it commutes with `star`.
* `star` on `K` is the Galois conjugation `x + y ω ↦ x + y ω²`.
* `embC : K →ₐ[ℚ] ℂ` sends `ω` to `exp(2πi/3)` (the paper's convention), and
  `embC (star z) = conj (embC z)` (`embC_star`).

Origin: survey files `cyclo/T4.lean` and `cyclo/T7.lean` (stage 1).
-/

@[expose] public section

namespace TypeECRC

/-- `ℤ[ω]`, `ω² = -1 - ω`. -/
abbrev E := QuadraticAlgebra ℤ (-1) (-1)

/-- `ℚ(ω)`, `ω² = -1 - ω`. -/
abbrev K := QuadraticAlgebra ℚ (-1) (-1)

/-- the hypothesis of Mathlib's `Field` instance on `K`: `X² + X + 1` has no rational root. -/
instance factK : Fact (∀ r : ℚ, r ^ 2 ≠ -1 + -1 * r) :=
  ⟨fun r h => by nlinarith [sq_nonneg (2 * r + 1)]⟩

example : Field K := inferInstance

/-- the generator `ω` of `E` -/
def wE : E := ⟨0, 1⟩
/-- `ω² = -1 - ω` in `E` -/
def w2E : E := ⟨-1, -1⟩

/-- the generator `ω` of `K` -/
def wK : K := ⟨0, 1⟩

theorem wE_sq : wE * wE = w2E := by decide
theorem w2E_eq_star : w2E = star wE := by decide
theorem wK_rel : wK ^ 2 + wK + 1 = 0 := by decide +kernel

/-- `ℤ[ω] → ℚ(ω)` -/
def iE : E →+* K := QuadraticAlgebra.mapRingHom (Int.castRingHom ℚ) (-1) (-1)

theorem iE_injective : Function.Injective iE :=
  QuadraticAlgebra.mapRingHom_injective _ _ _ Int.cast_injective

theorem iE_star (z : E) : iE (star z) = star (iE z) :=
  QuadraticAlgebra.mapRingHom_star _ _ _ z

theorem iE_wE : iE wE = wK := by decide +kernel

theorem iE_intCast (n : ℤ) : iE (n : E) = (n : K) := map_intCast iE n

theorem iE_ne_zero {z : E} (h : z ≠ 0) : iE z ≠ 0 := by
  intro h0; exact h (iE_injective (by rw [h0, map_zero]))

/-- `ω * ω = -1 • 1 + -1 • ω` for a primitive cube root of unity, the relation of `lift`. -/
lemma sq_rel {L : Type*} [Field L] [Algebra ℚ L] {ζ : L} (hζ : IsPrimitiveRoot ζ 3) :
    ζ * ζ = (-1 : ℚ) • (1 : L) + (-1 : ℚ) • ζ := by
  have h := hζ.geom_sum_eq_zero (by norm_num)
  simp [Finset.sum_range_succ] at h
  rw [neg_smul, one_smul, neg_smul, one_smul]
  linear_combination h

/-- the embedding `K → L` sending `ω` to a primitive cube root `ζ` -/
noncomputable def emb {L : Type*} [Field L] [Algebra ℚ L] {ζ : L} (hζ : IsPrimitiveRoot ζ 3) :
    K →ₐ[ℚ] L :=
  QuadraticAlgebra.lift ⟨ζ, sq_rel hζ⟩

lemma emb_omega {L : Type*} [Field L] [Algebra ℚ L] {ζ : L} (hζ : IsPrimitiveRoot ζ 3) :
    emb hζ wK = ζ := by
  simp [emb, wK]

/-- the primitive cube root of unity `exp(2πi/3)` -/
noncomputable def zeta3 : ℂ := Complex.exp (2 * Real.pi * Complex.I / (3 : ℕ))

theorem zeta3_prim : IsPrimitiveRoot zeta3 3 := Complex.isPrimitiveRoot_exp 3 (by norm_num)

/-- `K → ℂ`, `ω ↦ exp(2πi/3)` (the paper's convention for `ω`) -/
noncomputable def embC : K →ₐ[ℚ] ℂ := emb zeta3_prim

theorem embC_omega : embC wK = Complex.exp (2 * Real.pi * Complex.I / 3) := by
  rw [embC, emb_omega, zeta3]; norm_num

theorem embC_injective : Function.Injective embC := embC.toRingHom.injective

/-- `star` is complex conjugation under `embC` -/
theorem embC_star (z : K) : embC (star z) = (starRingEnd ℂ) (embC z) := by
  set ζ := zeta3
  have hζ : IsPrimitiveRoot ζ 3 := zeta3_prim
  have hn : ‖ζ‖ = 1 := hζ.norm'_eq_one (by norm_num)
  have hc : (starRingEnd ℂ) ζ = ζ * ζ := by
    rw [← Complex.inv_eq_conj hn]
    have h3 : ζ ^ 3 = 1 := hζ.pow_eq_one
    have hne : ζ ≠ 0 := hζ.ne_zero (by norm_num)
    field_simp
    linear_combination -h3
  have hr := sq_rel hζ
  simp only [embC, emb, QuadraticAlgebra.lift_apply_apply, QuadraticAlgebra.re_star,
    QuadraticAlgebra.im_star, map_add]
  simp only [Algebra.smul_def, map_mul, mul_one] at hr ⊢
  rw [hc]
  simp only [eq_ratCast, map_ratCast, Rat.cast_add, Rat.cast_mul, Rat.cast_neg,
    Rat.cast_one] at hr ⊢
  linear_combination (-(z.im : ℂ)) * hr

end TypeECRC
