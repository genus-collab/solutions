module

public import TypeECRC.ClassFun
public import Mathlib.Data.Matrix.Mul
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.Algebra.Algebra.Basic
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.LinearCombination

/-!
# Abstract character tables (stage 2, S2.3-S2.6, S2.9)

A "character table" here is any family `χ : I → G → R` of class functions; the hypotheses
`FirstOrth χ` (first orthogonality) and `Fintype.card I = Fintype.card C` (as many rows as
classes) are arguments of the theorems. For genuine irreducible characters over an algebraically
closed field of characteristic 0 these are the classical theorems of character theory, which are
not formalised here (user decision 2, 11 Nov 2026); for 2T they are discharged by kernel
certificates (stage 3).

* `FirstOrth χ` : `∑ g, χ a g * χ b g⁻¹ = δ_ab |G|` (multiplied form, as the certificates).
* `X D χ : Matrix I C R`, `X b c = χ b (rep c)` (the character table, columns = classes).
* `Xbar D χ`, `Xbar b c = χ b (rep c)⁻¹` (the conjugate table χ̄; `= X.map σ` under `hσ`).
* `Y D χ : Matrix C I K`, `Y c b = |c|/|G| · χ b (rep c)⁻¹`;
  `Ybar D χ`, `Ybar c b = |c|/|G| · χ b (rep c) = χ_b(γ_c)/|C(γ_c)|` (eq:hgDX).
* S2.3 `X_mul_Y`, `Y_mul_X`; S2.4 `second_orth`; S2.5 `Xbar_mul_Ybar`, `conj_table`,
  `conj_table_inv` (for `I = C`, with `Matrix.inv`), `Ybar_eq_div_centralizer`;
  S2.6 `change_of_basis` over a commutative `K`-algebra `A`; S2.9 `FirstOrth.map`, `X_map`.
-/

@[expose] public section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open Matrix

namespace TypeECRC

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {I C : Type*} [Fintype I] [DecidableEq I] [Fintype C] [DecidableEq C]

/-! ## Over a commutative ring -/

section CommRing

variable {R S : Type*} [CommRing R] [CommRing S]

/-- First orthogonality, in the multiplied form of the certificates:
`∑_g χ_a(g) χ_b(g⁻¹) = δ_ab |G|`. -/
def FirstOrth (χ : I → G → R) : Prop :=
  ∀ a b, ∑ g, χ a g * χ b g⁻¹ = if a = b then (Fintype.card G : R) else 0

/-- the same sum with the inverse on the other factor -/
lemma FirstOrth.inv_left {χ : I → G → R} (h1 : FirstOrth χ) (a b : I) :
    ∑ g, χ a g⁻¹ * χ b g = if a = b then (Fintype.card G : R) else 0 := by
  rw [← h1 a b]
  exact Fintype.sum_equiv (Equiv.inv G) _ _ fun g => by simp

/-- the character table `X b c = χ b (rep c)` -/
def X (D : ClassData G C) (χ : I → G → R) : Matrix I C R := Matrix.of fun b c => χ b (D.rep c)

/-- the conjugate table `χ̄`: `Xbar b c = χ b (rep c)⁻¹` -/
def Xbar (D : ClassData G C) (χ : I → G → R) : Matrix I C R :=
  Matrix.of fun b c => χ b (D.rep c)⁻¹

@[simp] lemma X_apply (D : ClassData G C) (χ : I → G → R) (b : I) (c : C) :
    X D χ b c = χ b (D.rep c) := rfl

@[simp] lemma Xbar_apply (D : ClassData G C) (χ : I → G → R) (b : I) (c : C) :
    Xbar D χ b c = χ b (D.rep c)⁻¹ := rfl

/-- If `χ_b(g⁻¹) = σ(χ_b(g))` for a ring hom `σ` (complex conjugation, or `star` on `ℚ(ω)`),
the conjugate table is the table with `σ` applied entrywise. -/
lemma X_map_eq_Xbar (D : ClassData G C) {χ : I → G → R} (σ : R →+* R)
    (hσ : ∀ b g, χ b g⁻¹ = σ (χ b g)) : (X D χ).map σ = Xbar D χ := by
  ext b c; simp [hσ]

/-- **S2.9** transport of class functions along a map -/
lemma IsClassFn.map {f : G → R} (hf : IsClassFn f) (ι : R → S) : IsClassFn (fun g => ι (f g)) :=
  hf.comp ι

/-- **S2.9** transport of first orthogonality along a ring hom -/
lemma FirstOrth.map {χ : I → G → R} (h1 : FirstOrth χ) (ι : R →+* S) :
    FirstOrth (fun b g => ι (χ b g)) := by
  intro a b
  have := congrArg ι (h1 a b)
  simpa [map_sum, map_mul, apply_ite ι] using this

/-- **S2.9** first orthogonality descends along an injective ring hom -/
lemma FirstOrth.of_map {χ : I → G → R} (ι : R →+* S) (hι : Function.Injective ι)
    (h1 : FirstOrth (fun b g => ι (χ b g))) : FirstOrth χ := by
  intro a b
  apply hι
  have := h1 a b
  simpa [map_sum, map_mul, apply_ite ι] using this

/-- **S2.9** the table of `ι ∘ χ` is the table of `χ` mapped by `ι` -/
lemma X_map (D : ClassData G C) (χ : I → G → R) (ι : R →+* S) :
    X D (fun b g => ι (χ b g)) = (X D χ).map ι := rfl

lemma Xbar_map (D : ClassData G C) (χ : I → G → R) (ι : R →+* S) :
    Xbar D (fun b g => ι (χ b g)) = (Xbar D χ).map ι := rfl

end CommRing

/-! ## Over a field -/

section Field

variable {K : Type*} [Field K]

/-- the inverse table `Y c b = |c|/|G| · χ_b(rep c)⁻¹` -/
def Y (D : ClassData G C) (χ : I → G → K) : Matrix C I K :=
  Matrix.of fun c b => (D.classSize c : K) / (Fintype.card G : K) * χ b (D.rep c)⁻¹

/-- the conjugate-table inverse of eq:hgDX, `Ybar c b = |c|/|G| · χ_b(rep c)` -/
def Ybar (D : ClassData G C) (χ : I → G → K) : Matrix C I K :=
  Matrix.of fun c b => (D.classSize c : K) / (Fintype.card G : K) * χ b (D.rep c)

@[simp] lemma Y_apply (D : ClassData G C) (χ : I → G → K) (c : C) (b : I) :
    Y D χ c b = (D.classSize c : K) / (Fintype.card G : K) * χ b (D.rep c)⁻¹ := rfl

@[simp] lemma Ybar_apply (D : ClassData G C) (χ : I → G → K) (c : C) (b : I) :
    Ybar D χ c b = (D.classSize c : K) / (Fintype.card G : K) * χ b (D.rep c) := rfl

variable (D : ClassData G C)

/-- S2.1 in a commutative semiring, with the weight as a cast -/
lemma sum_classFn_mul {A : Type*} [CommSemiring A] {F : G → A} (hF : IsClassFn F) :
    ∑ g, F g = ∑ c, (D.classSize c : A) * F (D.rep c) := by
  rw [D.sum_classFn hF]
  simp [nsmul_eq_mul]

/-- the weighted sum `|G|⁻¹ ∑_g P(g)` of a class function with values in a `K`-algebra -/
lemma inv_card_mul_sum {A : Type*} [CommRing A] [Algebra K A] {P : G → A} (hP : IsClassFn P) :
    algebraMap K A (Fintype.card G : K)⁻¹ * ∑ g, P g =
      ∑ c, algebraMap K A ((D.classSize c : K) / (Fintype.card G : K)) * P (D.rep c) := by
  rw [sum_classFn_mul D hP, Finset.mul_sum]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [div_eq_mul_inv, map_mul, map_natCast]
  ring

variable {D}
variable {χ : I → G → K}

/-- the class sizes are nonzero in `K` when `|G|` is -/
lemma classSize_ne_zero_of_card (hG : (Fintype.card G : K) ≠ 0) (c : C) :
    (D.classSize c : K) ≠ 0 := by
  intro h0
  apply hG
  rw [← D.classSize_mul_card_centralizer c, Nat.cast_mul, h0, zero_mul]

/-- **S2.3** `X Y = 1` -/
theorem X_mul_Y (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) : X D χ * Y D χ = 1 := by
  ext a b
  have h := inv_card_mul_sum (K := K) (A := K) D ((hχ a).mul (hχ b).inv)
  simp only [Algebra.algebraMap_self, RingHom.id_apply] at h
  rw [h1 a b] at h
  rw [mul_apply, one_apply]
  calc ∑ c, X D χ a c * Y D χ c b
      = ∑ c, (D.classSize c : K) / (Fintype.card G : K) * (χ a (D.rep c) * χ b (D.rep c)⁻¹) := by
        refine Finset.sum_congr rfl fun c _ => ?_
        simp only [X_apply, Y_apply]; ring
    _ = if a = b then 1 else 0 := by
        rw [← h]; split_ifs <;> simp [hG]

/-- **S2.3** `Y X = 1`, for a square table (as many rows as classes) -/
theorem Y_mul_X (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) : Y D χ * X D χ = 1 :=
  (mul_eq_one_comm_of_card_eq _ _ _ hn).mp (X_mul_Y hχ hG h1)

/-- **S2.4** second (column) orthogonality -/
theorem second_orth (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (c d : C) :
    ∑ b, χ b (D.rep c)⁻¹ * χ b (D.rep d) =
      if c = d then (Fintype.card G : K) / (D.classSize c : K) else 0 := by
  have h := congrFun (congrFun (Y_mul_X (D := D) hχ hG h1 hn) c) d
  rw [mul_apply, one_apply] at h
  have hs := classSize_ne_zero_of_card (D := D) hG c
  have e : ∑ b, Y D χ c b * X D χ b d =
      (D.classSize c : K) / (Fintype.card G : K) * ∑ b, χ b (D.rep c)⁻¹ * χ b (D.rep d) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => ?_
    simp only [X_apply, Y_apply]; ring
  rw [e] at h
  split_ifs with hcd
  · rw [ite_eq_left hcd] at h
    field_simp at h ⊢
    linear_combination h
  · rw [ite_eq_right hcd] at h
    have hc : (D.classSize c : K) / (Fintype.card G : K) ≠ 0 := div_ne_zero hs hG
    exact (mul_eq_zero.mp h).resolve_left hc

/-- **S2.5** the conjugate table times its inverse: `χ̄ Ybar = 1` (no `σ` needed) -/
theorem Xbar_mul_Ybar (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) : Xbar D χ * Ybar D χ = 1 := by
  ext a b
  have h := inv_card_mul_sum (K := K) (A := K) D ((hχ a).inv.mul (hχ b))
  simp only [Algebra.algebraMap_self, RingHom.id_apply] at h
  rw [h1.inv_left a b] at h
  rw [mul_apply, one_apply]
  calc ∑ c, Xbar D χ a c * Ybar D χ c b
      = ∑ c, (D.classSize c : K) / (Fintype.card G : K) * (χ a (D.rep c)⁻¹ * χ b (D.rep c)) := by
        refine Finset.sum_congr rfl fun c _ => ?_
        simp only [Xbar_apply, Ybar_apply]; ring
    _ = if a = b then 1 else 0 := by
        rw [← h]; split_ifs <;> simp [hG]

/-- **S2.5** `Ybar χ̄ = 1` for a square table -/
theorem Ybar_mul_Xbar (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) : Ybar D χ * Xbar D χ = 1 :=
  (mul_eq_one_comm_of_card_eq _ _ _ hn).mp (Xbar_mul_Ybar hχ hG h1)

/-- **S2.5** the conjugate table, with an automorphism `σ` such that `χ_b(g⁻¹) = σ(χ_b(g))`:
`σ(X) · Ybar = 1` and `Ybar · σ(X) = 1`. -/
theorem conj_table (σ : K →+* K) (hσ : ∀ b g, χ b g⁻¹ = σ (χ b g))
    (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ)
    (hn : Fintype.card I = Fintype.card C) :
    (X D χ).map σ * Ybar D χ = 1 ∧ Ybar D χ * (X D χ).map σ = 1 := by
  rw [X_map_eq_Xbar D σ hσ]
  exact ⟨Xbar_mul_Ybar hχ hG h1, Ybar_mul_Xbar hχ hG h1 hn⟩

/-- **S2.5**, inverse form (square table indexed by the classes, `I = C`):
`(σ X)⁻¹ = Ybar`, i.e. `(χ̄⁻¹)_{c b} = |c|/|G| · χ_b(γ_c)`. -/
theorem conj_table_inv {χ : C → G → K} (σ : K →+* K) (hσ : ∀ b g, χ b g⁻¹ = σ (χ b g))
    (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) :
    ((X D χ).map σ)⁻¹ = Ybar D χ := by
  rw [X_map_eq_Xbar D σ hσ]
  exact inv_eq_right_inv (Xbar_mul_Ybar hχ hG h1)

/-- **S2.3**, inverse form (`I = C`): `X⁻¹ = Y`. -/
theorem X_inv {χ : C → G → K} (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) : (X D χ)⁻¹ = Y D χ :=
  inv_eq_right_inv (X_mul_Y hχ hG h1)

/-- the entries of `Ybar` in the paper's form `χ_b(γ_c)/|C(γ_c)|` (S2.2) -/
theorem Ybar_eq_div_centralizer (hG : (Fintype.card G : K) ≠ 0) (c : C) (b : I) :
    Ybar D χ c b = χ b (D.rep c) / (Nat.card (Subgroup.centralizer {D.rep c}) : K) := by
  have e := D.classSize_mul_card_centralizer c
  have hs := classSize_ne_zero_of_card (D := D) hG c
  have hz : (Nat.card (Subgroup.centralizer {D.rep c}) : K) ≠ 0 := by
    intro h0; apply hG; rw [← e, Nat.cast_mul, h0, mul_zero]
  rw [Ybar_apply, ← e, Nat.cast_mul]
  field_simp

/-- **S2.6** change of basis, over a commutative `K`-algebra `A` (for stage 4, where the
diagonal `F` takes values in power series): for a class function `F : G → A`,
`|G|⁻¹ ∑_g χ_a(g) χ_b(g⁻¹) F(g) = (X · diag(F(rep c)) · Y)_{a b}`. -/
theorem change_of_basis {A : Type*} [CommRing A] [Algebra K A] (hχ : ∀ b, IsClassFn (χ b))
    {F : G → A} (hF : IsClassFn F) (a b : I) :
    algebraMap K A (Fintype.card G : K)⁻¹ * ∑ g, algebraMap K A (χ a g * χ b g⁻¹) * F g =
      ((X D χ).map (algebraMap K A) * diagonal (fun c => F (D.rep c)) *
        (Y D χ).map (algebraMap K A)) a b := by
  rw [inv_card_mul_sum D (((hχ a).mul (hχ b).inv).map (algebraMap K A) |>.mul hF), mul_apply]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [mul_diagonal]
  simp only [map_apply, X_apply, Y_apply, map_mul]
  ring

/-- **S2.6**, conjugate form: `|G|⁻¹ ∑_g χ_a(g⁻¹) χ_b(g) F(g) = (χ̄ · diag(F(rep c)) · Ybar)_{a b}`. -/
theorem change_of_basis_conj {A : Type*} [CommRing A] [Algebra K A] (hχ : ∀ b, IsClassFn (χ b))
    {F : G → A} (hF : IsClassFn F) (a b : I) :
    algebraMap K A (Fintype.card G : K)⁻¹ * ∑ g, algebraMap K A (χ a g⁻¹ * χ b g) * F g =
      ((Xbar D χ).map (algebraMap K A) * diagonal (fun c => F (D.rep c)) *
        (Ybar D χ).map (algebraMap K A)) a b := by
  rw [inv_card_mul_sum D (((hχ a).inv.mul (hχ b)).map (algebraMap K A) |>.mul hF), mul_apply]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [mul_diagonal]
  simp only [map_apply, Xbar_apply, Ybar_apply, map_mul]
  ring

end Field

end TypeECRC
