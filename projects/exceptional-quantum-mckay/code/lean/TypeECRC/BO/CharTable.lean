module

public import TypeECRC.QSqrt2
public import TypeECRC.BO.Classes
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.Algebra.BigOperators.Fin

/-!
# The certified character table of 2O (paper's table, paper's order)

The table printed in main_E_backup.tex, Section 17 ("The group", after the class list), entered
literally: rows (irreducibles) `1, 1', 2, 2', 2'', 3, 3', 4`, columns (classes)
`{1}, {-1}, [4], [3], [6], [8], [8'], [4']`, entries in `ℤ[√2]` (`r2E = √2`).

What is certified here (as for 2T):
* each `χ_b` is a class function (`chi_classFn`);
* first orthogonality (`firstOrth`), generalised orthogonality `Conv` for every `k ∈ 2O`
  (`conv_mul`, multiplied form, certified in eight blocks `convE0 … convE7`, one per row `a`;
  `conv`, divided form);
* `χ_b(g⁻¹) = χ_b(g)` (`inv_self`): every class is self-inverse and the characters are real. In the
  general layer's hypothesis `χ(g⁻¹) = σ χ(g)` the involution `σ` is therefore `RingHom.id KO`
  (the involution of `KO` corresponding to complex conjugation via `embCO`: `conj (embCO z) = embCO z`,
  since `embCO` factors through the real embedding `embR`, `embCO_conj`). The `star`
  of `KO` is the Galois conjugation `√2 ↦ -√2`, and `χ(g⁻¹) = star χ(g)` is FALSE
  (`BO.Controls.inv_star_bad`);
* the table and its inverse: `X * Y = 1`, `Y * X = 1`, and the conjugate table `X̄ = X.map σ = X`:
  `X.map σ * Ybar = 1`, `Ybar * X.map σ = 1`, `(X.map σ)⁻¹ = Ybar`, with
  `Ybar c b = |c|/|G| · χ_b(γ_c) = χ_b(γ_c)/|C(γ_c)|` (`Ybar_eq_div_centralizer`), the form of eq:hgDX;
  for 2O `Ybar = Y` (`Ybar_eq_Y`);
* 8 rows = 8 classes (`card_fin8_eq_card_conjClasses`), `χ_b(1) = 1,1,2,2,2,3,3,4`.

That these `χ_b` are the irreducible characters of 2O is the classical theorem; NOT formalised here.
The labels are pinned by the relations of `BO.Relations` and by `χ_2 = trace` of the defining
representation (`BO.Rep`) under `embR : √2 ↦ +√2` (decision D2).

All kernel certificates are over `EO = ℤ[√2]` and transported to `KO` by the injective `iO`.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BO

/-- the paper's table over `EO = ℤ[√2]`: rows `1,1',2,2',2'',3,3',4`;
columns `{1},{-1},[4],[3],[6],[8],[8'],[4']` -/
def XE : Matrix (Fin 8) (Fin 8) EO :=
  !![1, 1, 1, 1, 1, 1, 1, 1;
     1, 1, 1, 1, 1, -1, -1, -1;
     2, -2, 0, -1, 1, r2E, -r2E, 0;
     2, -2, 0, -1, 1, -r2E, r2E, 0;
     2, 2, 2, -1, -1, 0, 0, 0;
     3, 3, -1, 0, 0, 1, 1, -1;
     3, 3, -1, 0, 0, -1, -1, 1;
     4, -4, 0, 1, -1, 0, 0, 0]

/-- the dimensions `1,1,2,2,2,3,3,4` -/
def dimL : Fin 8 → ℕ := ![1, 1, 2, 2, 2, 3, 3, 4]

/-- the characters over `EO` -/
def chiE (b : Fin 8) (g : BO) : EO := XE b (cls g)

/-- the characters over `KO = ℚ(√2)` -/
def chi (b : Fin 8) (g : BO) : KO := iO (chiE b g)

/-! ## Kernel certificates over `EO` -/

/-- first orthogonality, scaled by `|G| = 48` -/
theorem firstOrthE : ∀ a b : Fin 8,
    ∑ h : BO, chiE a h * chiE b h⁻¹ = if a = b then (48 : EO) else 0 := by decide +kernel

/-- Conv in multiplied form, row `a`, for all 48 elements `k` (one block per row) -/
theorem convE0 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 0 h⁻¹ * chiE b (k⁻¹ * h)
    = if (0 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE1 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 1 h⁻¹ * chiE b (k⁻¹ * h)
    = if (1 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE2 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 2 h⁻¹ * chiE b (k⁻¹ * h)
    = if (2 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE3 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 3 h⁻¹ * chiE b (k⁻¹ * h)
    = if (3 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE4 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 4 h⁻¹ * chiE b (k⁻¹ * h)
    = if (4 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE5 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 5 h⁻¹ * chiE b (k⁻¹ * h)
    = if (5 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE6 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 6 h⁻¹ * chiE b (k⁻¹ * h)
    = if (6 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel
theorem convE7 : ∀ (b : Fin 8) (k : BO), chiE b 1 * ∑ h : BO, chiE 7 h⁻¹ * chiE b (k⁻¹ * h)
    = if (7 : Fin 8) = b then (48 : EO) * chiE b k⁻¹ else 0 := by decide +kernel

/-- generalised orthogonality (Conv) in multiplied form, for all `a, b` and all 48 elements `k` -/
theorem convE : ∀ (a b : Fin 8) (k : BO),
    chiE b 1 * ∑ h : BO, chiE a h⁻¹ * chiE b (k⁻¹ * h)
      = if a = b then (48 : EO) * chiE b k⁻¹ else 0 := by
  intro a
  fin_cases a
  · exact convE0
  · exact convE1
  · exact convE2
  · exact convE3
  · exact convE4
  · exact convE5
  · exact convE6
  · exact convE7

/-- `χ_b(g⁻¹) = χ_b(g)` for all `8 × 48` pairs (real characters, self-inverse classes) -/
theorem inv_selfE : ∀ (b : Fin 8) (g : BO), chiE b g⁻¹ = chiE b g := by decide +kernel

/-- the ordinary inverse, scaled: `∑_c X_ac · |c| · X_b(c⁻¹) = 48 δ_ab` (`c⁻¹ = c`) -/
theorem XYE : ∀ a b : Fin 8,
    ∑ c : Fin 8, XE a c * ((csz c : EO) * XE b c) = if a = b then (48 : EO) else 0 := by
  decide +kernel

/-- the conjugate table (`σ = id`), other order: `∑_b |c| · X_bc · X_bd = 48 δ_cd` -/
theorem conjYXE : ∀ c d : Fin 8,
    ∑ b : Fin 8, ((csz c : EO) * XE b c) * XE b d = if c = d then (48 : EO) else 0 := by
  decide +kernel

theorem dimsE : ∀ b : Fin 8, chiE b 1 = (dimL b : EO) := by decide +kernel

theorem dimL_pos : ∀ b : Fin 8, 0 < dimL b := by decide

theorem chiE_rep (b c : Fin 8) : chiE b (rep c) = XE b c := by rw [chiE, cls_rep]

theorem chiE_rep_inv (b c : Fin 8) : chiE b (rep c)⁻¹ = XE b c := by
  rw [chiE, rep_inv]

/-! ## Over `KO` -/

/-- the involution `σ` of the general layer for 2O: the identity of `KO`, which corresponds to complex
conjugation via `embCO` (`embCO_conj`: `embCO` lands in `ℝ`) -/
abbrev sigma : KO →+* KO := RingHom.id KO

theorem chi_rep (b c : Fin 8) : chi b (rep c) = iO (XE b c) := by rw [chi, chiE_rep]

theorem chi_rep_inv (b c : Fin 8) : chi b (rep c)⁻¹ = iO (XE b c) := by
  rw [chi, chiE_rep_inv]

/-- each `χ_b` is a class function -/
theorem chi_classFn (b : Fin 8) (g h : BO) : chi b (h * g * h⁻¹) = chi b g := by
  have hc : cls (h * g * h⁻¹) = cls g := cls_conj g h
  simp only [chi, chiE, hc]

theorem iO_48 : iO (48 : EO) = 48 := map_ofNat iO 48

theorem card_BO_K : (Fintype.card BO : KO) = 48 := by rw [card_BO]; norm_num

/-- `χ_b(1) = dim b`, a positive integer -/
theorem chi_one (b : Fin 8) : chi b 1 = (dimL b : KO) := by
  rw [chi, dimsE, map_natCast]

theorem dims_ne (b : Fin 8) : chi b 1 ≠ 0 := by
  rw [chi_one]; exact_mod_cast (dimL_pos b).ne'

/-- first orthogonality, multiplied form -/
theorem firstOrth_mul (a b : Fin 8) :
    ∑ g : BO, chi a g * chi b g⁻¹ = if a = b then (Fintype.card BO : KO) else 0 := by
  have h := congrArg iO (firstOrthE a b)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BO_K]; split_ifs <;> simp [iO_48]

/-- first orthogonality: `|G|⁻¹ ∑_g χ_a(g) χ_b(g⁻¹) = δ_ab` -/
theorem firstOrth (a b : Fin 8) :
    (Fintype.card BO : KO)⁻¹ * ∑ g : BO, chi a g * chi b g⁻¹ = if a = b then 1 else 0 := by
  rw [firstOrth_mul]; split_ifs
  · rw [card_BO_K]; norm_num
  · simp

/-- Conv, multiplied form, every `k` -/
theorem conv_mul (a b : Fin 8) (k : BO) :
    chi b 1 * ∑ h : BO, chi a h⁻¹ * chi b (k⁻¹ * h)
      = if a = b then (Fintype.card BO : KO) * chi b k⁻¹ else 0 := by
  have h := congrArg iO (convE a b k)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BO_K]; split_ifs <;> simp [iO_48]

/-- Conv, divided form: `∑_h χ_a(h⁻¹) χ_b(k⁻¹h) = δ_ab (|G|/χ_b(1)) χ_b(k⁻¹)` -/
theorem conv (a b : Fin 8) (k : BO) :
    ∑ h : BO, chi a h⁻¹ * chi b (k⁻¹ * h)
      = if a = b then (Fintype.card BO : KO) / chi b 1 * chi b k⁻¹ else 0 := by
  have h := conv_mul a b k
  have hne := dims_ne b
  split_ifs at h ⊢ with hab
  · rw [div_mul_eq_mul_div, eq_div_iff hne, ← h, mul_comm]
  · exact (mul_eq_zero.mp h).resolve_left hne

/-- `χ_b(g⁻¹) = χ_b(g) = σ (χ_b(g))`, `σ = id` (the hypothesis `hσ` of the general layer) -/
theorem inv_self (b : Fin 8) (g : BO) : chi b g⁻¹ = chi b g := by
  rw [chi, chi, inv_selfE]

/-! ## The table and its inverses as matrices over `KO` -/

/-- the class size `#{g | g ~ γ_c}` -/
def classSize (c : Fin 8) : ℕ := (Finset.univ.filter fun g : BO => IsConj g (rep c)).card

/-- the character table `X b c = χ_b(γ_c)` -/
def X : Matrix (Fin 8) (Fin 8) KO := fun b c => chi b (rep c)

/-- its inverse `Y c b = |c|/|G| · χ_b(γ_c⁻¹)` -/
def Y : Matrix (Fin 8) (Fin 8) KO :=
  fun c b => (classSize c : KO) / (Fintype.card BO : KO) * chi b (rep c)⁻¹

/-- the conjugate-table inverse `Ybar c b = |c|/|G| · χ_b(γ_c)` (eq:hgDX) -/
def Ybar : Matrix (Fin 8) (Fin 8) KO :=
  fun c b => (classSize c : KO) / (Fintype.card BO : KO) * chi b (rep c)

theorem classSize_eq_csz (c : Fin 8) : classSize c = csz c := classSize_eq c

/-- for 2O (self-inverse classes) the two inverses coincide -/
theorem Ybar_eq_Y : Ybar = Y :=
  Matrix.ext fun c b => by rw [Ybar, Y, inv_self]

/-- the conjugate table is the table itself (`σ = id`) -/
theorem X_map_sigma : X.map sigma = X :=
  Matrix.ext fun _ _ => rfl

theorem X_mul_Y : X * Y = 1 := by
  refine Matrix.ext fun a b => ?_
  have h := congrArg iO (XYE a b)
  simp only [map_sum, map_mul, map_natCast] at h
  simp only [Matrix.mul_apply, X, Y, chi_rep, chi_rep_inv, classSize_eq_csz, card_BO_K,
    Matrix.one_apply]
  calc ∑ c, iO (XE a c) * ((csz c : KO) / 48 * iO (XE b c))
      = (48 : KO)⁻¹ * ∑ c, iO (XE a c) * ((csz c : KO) * iO (XE b c)) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun c _ => by ring
    _ = if a = b then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iO_48]

theorem Y_mul_X : Y * X = 1 := mul_eq_one_comm.mp X_mul_Y

theorem X_inv : X⁻¹ = Y := Matrix.inv_eq_right_inv X_mul_Y

/-- the conjugate table times `Ybar` -/
theorem Xsigma_mul_Ybar : X.map sigma * Ybar = 1 := by
  rw [X_map_sigma, Ybar_eq_Y, X_mul_Y]

/-- `Ybar` times the conjugate table (certified directly by `conjYXE`, not only by `mul_eq_one_comm`) -/
theorem Ybar_mul_Xsigma : Ybar * X.map sigma = 1 := by
  refine Matrix.ext fun c d => ?_
  have h := congrArg iO (conjYXE c d)
  simp only [map_sum, map_mul, map_natCast] at h
  simp only [Matrix.mul_apply, Matrix.map_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BO_K,
    Matrix.one_apply, sigma, RingHom.id_apply]
  calc ∑ b, (csz c : KO) / 48 * iO (XE b c) * iO (XE b d)
      = (48 : KO)⁻¹ * ∑ b, (csz c : KO) * iO (XE b c) * iO (XE b d) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun b _ => by ring
    _ = if c = d then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iO_48]

/-- the conjugate table's inverse: `(X̄)⁻¹ = Ybar` -/
theorem Xsigma_inv : (X.map sigma)⁻¹ = Ybar := Matrix.inv_eq_right_inv Xsigma_mul_Ybar

/-- `Ybar c b = χ_b(γ_c) / |C(γ_c)|`, the paper's form -/
theorem Ybar_eq_div_centralizer (c b : Fin 8) :
    Ybar c b = chi b (rep c) / (Nat.card (Subgroup.centralizer {rep c}) : KO) := by
  have h := csz_mul_cent c
  have hc : (cent c : KO) ≠ 0 := by
    have : 0 < cent c := by revert c; decide
    exact_mod_cast this.ne'
  rw [Ybar, classSize_eq_csz, card_BO_K, card_centralizer_rep, div_mul_eq_mul_div,
    div_eq_div_iff (by norm_num) hc]
  have h' : (csz c : KO) * (cent c : KO) = 48 := by exact_mod_cast h
  rw [mul_assoc, mul_comm (chi b (rep c)), ← mul_assoc, h', mul_comm]

/-- `Ybar` in terms of `X`: `Ybar c b = |c|/|G| · X b c` -/
theorem Ybar_apply (c b : Fin 8) :
    Ybar c b = (classSize c : KO) / (Fintype.card BO : KO) * X b c := rfl

end BO

end TypeECRC
