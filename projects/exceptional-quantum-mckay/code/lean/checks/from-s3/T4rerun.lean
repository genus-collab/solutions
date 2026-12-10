import Mathlib.Algebra.QuadraticAlgebra.Basic
import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith

abbrev K := QuadraticAlgebra ℚ (-1) (-1)

instance factK : Fact (∀ r : ℚ, r ^ 2 ≠ -1 + -1 * r) :=
  ⟨fun r h => by nlinarith [sq_nonneg (2 * r + 1)]⟩

example : Field K := inferInstance

section transport
variable {L : Type*} [Field L] [Algebra ℚ L] {ζ : L}

lemma sq_rel (hζ : IsPrimitiveRoot ζ 3) : ζ * ζ = (-1 : ℚ) • (1 : L) + (-1 : ℚ) • ζ := by
  have h := hζ.geom_sum_eq_zero (by norm_num)
  simp [Finset.sum_range_succ] at h
  rw [neg_smul, one_smul, neg_smul, one_smul]
  linear_combination h

/-- The embedding K -> L sending omega to a primitive cube root zeta. -/
noncomputable def emb (hζ : IsPrimitiveRoot ζ 3) : K →ₐ[ℚ] L :=
  QuadraticAlgebra.lift ⟨ζ, sq_rel hζ⟩

lemma emb_omega (hζ : IsPrimitiveRoot ζ 3) : emb hζ ⟨0, 1⟩ = ζ := by
  simp [emb]

lemma emb_injective (hζ : IsPrimitiveRoot ζ 3) : Function.Injective (emb hζ) :=
  (emb hζ).toRingHom.injective

/-- Transport: an equality of matrices over K gives one over L. -/
lemma transport {n : Type*} {A B : Matrix n n K} (hζ : IsPrimitiveRoot ζ 3) (h : A = B) :
    A.map (emb hζ) = B.map (emb hζ) := by rw [h]

lemma transport_iff {n : Type*} {A B : Matrix n n K} (hζ : IsPrimitiveRoot ζ 3) :
    A.map (emb hζ) = B.map (emb hζ) ↔ A = B :=
  ⟨fun h => Matrix.map_injective (emb_injective hζ) h, fun h => by rw [h]⟩

end transport

/-- instance search does not find this one in v4.35.0 (see T5); supply it by name -/
instance cyc3 : IsCyclotomicExtension {3} ℚ (CyclotomicField 3 ℚ) :=
  CyclotomicField.isCyclotomicExtension 3 ℚ

/-- into CyclotomicField 3 Q -/
noncomputable def embCyc : K →ₐ[ℚ] CyclotomicField 3 ℚ :=
  emb (IsCyclotomicExtension.zeta_spec 3 ℚ (CyclotomicField 3 ℚ))

/-- into C, omega -> exp(2 pi i/3) -/
noncomputable def embC : K →ₐ[ℚ] ℂ :=
  emb (Complex.isPrimitiveRoot_exp 3 (by norm_num))

/-- star is complex conjugation under embC -/
lemma embC_star (z : K) : embC (star z) = (starRingEnd ℂ) (embC z) := by
  set ζ := Complex.exp (2 * Real.pi * Complex.I / (3 : ℕ))
  have hζ : IsPrimitiveRoot ζ 3 := Complex.isPrimitiveRoot_exp 3 (by norm_num)
  have hn : ‖ζ‖ = 1 := hζ.norm'_eq_one (by norm_num)
  have hc : (starRingEnd ℂ) ζ = ζ * ζ := by
    rw [← Complex.inv_eq_conj hn]
    have h3 : ζ ^ 3 = 1 := hζ.pow_eq_one
    have hne : ζ ≠ 0 := hζ.ne_zero (by norm_num)
    field_simp
    linear_combination -h3
  have hr := sq_rel hζ
  simp only [embC, emb, QuadraticAlgebra.lift_apply_apply, QuadraticAlgebra.re_star,
    QuadraticAlgebra.im_star, map_add, Complex.conj_ofReal]
  simp only [Algebra.smul_def, map_mul, map_one, mul_one] at hr ⊢
  rw [hc]
  simp only [eq_ratCast, Complex.conj_ofReal, map_ratCast, Rat.cast_add, Rat.cast_mul, Rat.cast_neg, Rat.cast_one] at hr ⊢
  linear_combination (-(z.im : ℂ)) * hr

#print axioms embC_star
#print axioms emb_injective
