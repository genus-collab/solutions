module

public import TypeECRC.QOmega
public import TypeECRC.BT.Classes
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.Algebra.BigOperators.Fin

/-!
# The certified character table of 2T (paper's table, paper's order)

The table of main_E_backup.tex, ssec:E6defs, entered literally: rows (irreducibles)
`1, 1', 1'', 2, 2', 2'', 3`, columns (classes) `{1}, {-1}, [4], [3], [3'], [6], [6']`.

What is certified here (decision of 11 Nov 2026, "certified character table"):
* each `χ_b` is a class function (`chi_classFn`);
* first orthogonality (`firstOrth`), generalised orthogonality `Conv` for every `k ∈ 2T`
  (`conv_mul`, multiplied form; `conv`, divided form);
* `χ_b(g⁻¹) = star χ_b(g)` (`inv_star`), `star` the Galois conjugation of `K = ℚ(ω)`;
* the table and its inverse: `X * Y = 1`, `Y * X = 1`, and the conjugate table:
  `X.map star * Ybar = 1`, `Ybar * X.map star = 1`, `(X.map star)⁻¹ = Ybar`, with
  `Ybar c b = |c|/|G| · χ_b(γ_c) = χ_b(γ_c)/|C(γ_c)|` (`Ybar_eq_div_centralizer`), the form of eq:hgDX;
* 7 rows = 7 classes (`card_fin7_eq_card_conjClasses` in `BT.Classes`), `χ_b(1) ≠ 0`, and
  `χ_b(1) = 1,1,1,2,2,2,3` (positive integers);
* `χ_2` (row 3) is the trace of the defining representation (`BT.Rep`).

That these `χ_b` are the irreducible characters of 2T is the classical theorem (a finite group has
as many irreducible characters as classes, and functions satisfying first orthogonality with
`χ(1) > 0` that are characters are the irreducible ones); it is NOT formalised here.

The labelling `1'` versus `1''` is a convention: it is fixed by the literal entries
`χ_{1'}(c₃) = ω`, `c₃ = (-1+i+j+k)/2` (`BT.rep_q`) and by `embC : ω ↦ exp(2πi/3)`.
No certificate can distinguish the table from its Galois conjugate (`star` fixes every integer
right-hand side; see `BT.Controls.starTable_conv_still`).

All kernel certificates are over `E = ℤ[ω]` and transported to `K` by the injective `iE`.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BT

/-- the paper's table over `E = ℤ[ω]`: rows `1,1',1'',2,2',2'',3`; columns `{1},{-1},[4],[3],[3'],[6],[6']` -/
def XE : Matrix (Fin 7) (Fin 7) E :=
  !![1, 1, 1, 1, 1, 1, 1;
     1, 1, 1, wE, w2E, w2E, wE;
     1, 1, 1, w2E, wE, wE, w2E;
     2, -2, 0, -1, -1, 1, 1;
     2, -2, 0, -wE, -w2E, w2E, wE;
     2, -2, 0, -w2E, -wE, wE, w2E;
     3, 3, -1, 0, 0, 0, 0]

/-- the dimensions `1,1,1,2,2,2,3` -/
def dimL : Fin 7 → ℕ := ![1, 1, 1, 2, 2, 2, 3]

/-- the characters over `E` -/
def chiE (b : Fin 7) (g : BT) : E := XE b (cls g)

/-- the characters over `K = ℚ(ω)` -/
def chi (b : Fin 7) (g : BT) : K := iE (chiE b g)

/-! ## Kernel certificates over `E` -/

/-- first orthogonality, scaled by `|G| = 24` -/
theorem firstOrthE : ∀ a b : Fin 7,
    ∑ h : BT, chiE a h * chiE b h⁻¹ = if a = b then (24 : E) else 0 := by decide +kernel

/-- generalised orthogonality (Conv) in multiplied form, for all 24 elements `k` -/
theorem convE : ∀ (a b : Fin 7) (k : BT),
    chiE b 1 * ∑ h : BT, chiE a h⁻¹ * chiE b (k⁻¹ * h)
      = if a = b then (24 : E) * chiE b k⁻¹ else 0 := by decide +kernel

/-- `χ_b(g⁻¹) = star χ_b(g)` for all `7 × 24` pairs -/
theorem inv_starE : ∀ (b : Fin 7) (g : BT), chiE b g⁻¹ = star (chiE b g) := by decide +kernel

/-- the ordinary inverse, scaled: `∑_c X_ac · |c| · X_b(c⁻¹) = 24 δ_ab` -/
theorem XYE : ∀ a b : Fin 7,
    ∑ c : Fin 7, XE a c * ((csz c : E) * XE b (invc c)) = if a = b then (24 : E) else 0 := by
  decide +kernel

/-- the conjugate table, scaled: `∑_c star(X_ac) · |c| · X_bc = 24 δ_ab` -/
theorem conjXYE : ∀ a b : Fin 7,
    ∑ c : Fin 7, star (XE a c) * ((csz c : E) * XE b c) = if a = b then (24 : E) else 0 := by
  decide +kernel

/-- the conjugate table, other order: `∑_b |c| · X_bc · star(X_bd) = 24 δ_cd` -/
theorem conjYXE : ∀ c d : Fin 7,
    ∑ b : Fin 7, ((csz c : E) * XE b c) * star (XE b d) = if c = d then (24 : E) else 0 := by
  decide +kernel

theorem dimsE : ∀ b : Fin 7, chiE b 1 = (dimL b : E) := by decide +kernel

theorem dimL_pos : ∀ b : Fin 7, 0 < dimL b := by decide

theorem chiE_rep (b c : Fin 7) : chiE b (rep c) = XE b c := by rw [chiE, cls_rep]

theorem chiE_rep_inv (b c : Fin 7) : chiE b (rep c)⁻¹ = XE b (invc c) := by
  rw [chiE, rep_inv]

/-! ## Over `K` -/

theorem chi_rep (b c : Fin 7) : chi b (rep c) = iE (XE b c) := by rw [chi, chiE_rep]

theorem chi_rep_inv (b c : Fin 7) : chi b (rep c)⁻¹ = iE (XE b (invc c)) := by
  rw [chi, chiE_rep_inv]

/-- each `χ_b` is a class function -/
theorem chi_classFn (b : Fin 7) (g h : BT) : chi b (h * g * h⁻¹) = chi b g := by
  have hc : cls (h * g * h⁻¹) = cls g := by
    rw [← isConj_iff_cls, isConj_comm, isConj_iff]; exact ⟨h, rfl⟩
  simp only [chi, chiE, hc]

theorem iE_24 : iE (24 : E) = 24 := by decide +kernel

theorem card_BT_K : (Fintype.card BT : K) = 24 := by rw [card_BT]; norm_num

/-- `χ_b(1) = dim b`, a positive integer -/
theorem chi_one (b : Fin 7) : chi b 1 = (dimL b : K) := by
  rw [chi, dimsE, map_natCast]

theorem dims_ne (b : Fin 7) : chi b 1 ≠ 0 := by
  rw [chi_one]; exact_mod_cast (dimL_pos b).ne'

/-- first orthogonality, multiplied form -/
theorem firstOrth_mul (a b : Fin 7) :
    ∑ g : BT, chi a g * chi b g⁻¹ = if a = b then (Fintype.card BT : K) else 0 := by
  have h := congrArg iE (firstOrthE a b)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BT_K]; split_ifs <;> simp [iE_24]

/-- first orthogonality: `|G|⁻¹ ∑_g χ_a(g) χ_b(g⁻¹) = δ_ab` -/
theorem firstOrth (a b : Fin 7) :
    (Fintype.card BT : K)⁻¹ * ∑ g : BT, chi a g * chi b g⁻¹ = if a = b then 1 else 0 := by
  rw [firstOrth_mul]; split_ifs
  · rw [card_BT_K]; norm_num
  · simp

/-- Conv, multiplied form, every `k` -/
theorem conv_mul (a b : Fin 7) (k : BT) :
    chi b 1 * ∑ h : BT, chi a h⁻¹ * chi b (k⁻¹ * h)
      = if a = b then (Fintype.card BT : K) * chi b k⁻¹ else 0 := by
  have h := congrArg iE (convE a b k)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BT_K]; split_ifs <;> simp [iE_24]

/-- Conv, divided form: `∑_h χ_a(h⁻¹) χ_b(k⁻¹h) = δ_ab (|G|/χ_b(1)) χ_b(k⁻¹)` -/
theorem conv (a b : Fin 7) (k : BT) :
    ∑ h : BT, chi a h⁻¹ * chi b (k⁻¹ * h)
      = if a = b then (Fintype.card BT : K) / chi b 1 * chi b k⁻¹ else 0 := by
  have h := conv_mul a b k
  have hne := dims_ne b
  split_ifs at h ⊢ with hab
  · rw [div_mul_eq_mul_div, eq_div_iff hne, ← h, mul_comm]
  · exact (mul_eq_zero.mp h).resolve_left hne

/-- `χ_b(g⁻¹) = star (χ_b(g))` (the hypothesis `hσ` with `σ = star`) -/
theorem inv_star (b : Fin 7) (g : BT) : chi b g⁻¹ = star (chi b g) := by
  rw [chi, chi, inv_starE, iE_star]

/-! ## The table and its inverses as matrices over `K` -/

/-- the class size `#{g | g ~ γ_c}` -/
def classSize (c : Fin 7) : ℕ := (Finset.univ.filter fun g : BT => IsConj g (rep c)).card

/-- the character table `X b c = χ_b(γ_c)` -/
def X : Matrix (Fin 7) (Fin 7) K := fun b c => chi b (rep c)

/-- its inverse `Y c b = |c|/|G| · χ_b(γ_c⁻¹)` -/
def Y : Matrix (Fin 7) (Fin 7) K :=
  fun c b => (classSize c : K) / (Fintype.card BT : K) * chi b (rep c)⁻¹

/-- the conjugate-table inverse `Ybar c b = |c|/|G| · χ_b(γ_c)` (eq:hgDX) -/
def Ybar : Matrix (Fin 7) (Fin 7) K :=
  fun c b => (classSize c : K) / (Fintype.card BT : K) * chi b (rep c)

theorem classSize_eq_csz (c : Fin 7) : classSize c = csz c := classSize_eq c

theorem X_mul_Y : X * Y = 1 := by
  refine Matrix.ext fun a b => ?_
  have h := congrArg iE (XYE a b)
  simp only [map_sum, map_mul, map_natCast] at h
  simp only [Matrix.mul_apply, X, Y, chi_rep, chi_rep_inv, classSize_eq_csz, card_BT_K,
    Matrix.one_apply]
  calc ∑ c, iE (XE a c) * ((csz c : K) / 24 * iE (XE b (invc c)))
      = (24 : K)⁻¹ * ∑ c, iE (XE a c) * ((csz c : K) * iE (XE b (invc c))) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun c _ => by ring
    _ = if a = b then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iE_24]

theorem Y_mul_X : Y * X = 1 := mul_eq_one_comm.mp X_mul_Y

theorem X_inv : X⁻¹ = Y := Matrix.inv_eq_right_inv X_mul_Y

/-- the conjugate table times `Ybar` -/
theorem Xstar_mul_Ybar : X.map star * Ybar = 1 := by
  refine Matrix.ext fun a b => ?_
  have h := congrArg iE (conjXYE a b)
  simp only [map_sum, map_mul, map_natCast, iE_star] at h
  simp only [Matrix.mul_apply, Matrix.map_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BT_K,
    Matrix.one_apply]
  calc ∑ c, star (iE (XE a c)) * ((csz c : K) / 24 * iE (XE b c))
      = (24 : K)⁻¹ * ∑ c, star (iE (XE a c)) * ((csz c : K) * iE (XE b c)) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun c _ => by ring
    _ = if a = b then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iE_24]

/-- `Ybar` times the conjugate table (certified directly, not only by `mul_eq_one_comm`) -/
theorem Ybar_mul_Xstar : Ybar * X.map star = 1 := by
  refine Matrix.ext fun c d => ?_
  have h := congrArg iE (conjYXE c d)
  simp only [map_sum, map_mul, map_natCast, iE_star] at h
  simp only [Matrix.mul_apply, Matrix.map_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BT_K,
    Matrix.one_apply]
  calc ∑ b, (csz c : K) / 24 * iE (XE b c) * star (iE (XE b d))
      = (24 : K)⁻¹ * ∑ b, (csz c : K) * iE (XE b c) * star (iE (XE b d)) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun b _ => by ring
    _ = if c = d then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iE_24]

/-- the conjugate table's inverse: `(X̄)⁻¹ = Ybar` -/
theorem Xstar_inv : (X.map star)⁻¹ = Ybar := Matrix.inv_eq_right_inv Xstar_mul_Ybar

/-- `Ybar c b = χ_b(γ_c) / |C(γ_c)|`, the paper's form -/
theorem Ybar_eq_div_centralizer (c b : Fin 7) :
    Ybar c b = chi b (rep c) / (Nat.card (Subgroup.centralizer {rep c}) : K) := by
  have h := csz_mul_cent c
  have hc : (cent c : K) ≠ 0 := by
    have : 0 < cent c := by revert c; decide
    exact_mod_cast this.ne'
  rw [Ybar, classSize_eq_csz, card_BT_K, card_centralizer_rep, div_mul_eq_mul_div,
    div_eq_div_iff (by norm_num) hc]
  have h' : (csz c : K) * (cent c : K) = 24 := by exact_mod_cast h
  rw [mul_assoc, mul_comm (chi b (rep c)), ← mul_assoc, h', mul_comm]

/-- `Ybar` in terms of `X`: `Ybar c b = |c|/|G| · X b c` -/
theorem Ybar_apply (c b : Fin 7) :
    Ybar c b = (classSize c : K) / (Fintype.card BT : K) * X b c := rfl

end BT

end TypeECRC
