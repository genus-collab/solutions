module

public import TypeECRC.BI.Classes
public import Mathlib.LinearAlgebra.Matrix.Notation
public import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
public import Mathlib.Algebra.BigOperators.Fin

/-!
# The certified character table of 2I (paper's table, paper's order)

The table of main_E_backup.tex, ssec:E8defs, entered literally (`XE`, with `φ = phiZ`,
`φ⁻¹ = phiInvZ = φ - 1`): rows (irreducibles) `1, 2, 2', 3, 3', 4, 4', 5, 6`, columns (classes)
`{1}, {-1}, [4], [3], [6], [5], [5'], [10], [10']`.

What is certified (kernel, over `ℤ[φ]`, through the Boolean loops of `BI.Cert`; `XE_eq` ties the
literal table to the packed data `XPN` that the loops read):
* each `χ_b` is a class function (`chi_classFn`);
* first orthogonality (`firstOrthE`, `firstOrth`);
* generalised orthogonality `Conv` at the nine class representatives `k = γ_c` (`convAtE`,
  `convAt_mul`; 729 sums over the group). `Conv` for every `k ∈ 2I` then follows from the
  general layer (`convAt_iff_conv`, in `BI.Link`): a deviation from 2T, where all 24 `k` were
  certified directly (here all 120 `k` would cost about 13 times the kernel time);
* `χ_b(g⁻¹) = χ_b(g)` (`inv_eq`): every class is self-inverse, the table is real. The conjugation `σ`
  of eq:hgDX (`χ_b(g⁻¹) = σ χ_b(g)`) is therefore the identity of `K5`; it is complex conjugation
  under `emb5C` (`emb5C_chi_inv`). `star` on `K5` is the GALOIS conjugation `√5 ↦ -√5`, which is
  NOT `σ` (`BI.Controls.inv_star_bad`);
* the table and its inverse: `X * Y = 1`, `Y * X = 1`, and the conjugate table (`= X` here):
  `X.map σ * Ybar = 1`, `Ybar * X.map σ = 1` (both certified), `(X.map σ)⁻¹ = Ybar` with
  `Ybar c b = χ_b(γ_c)/|C(γ_c)|` (`Ybar_eq_div_centralizer`);
* 9 rows = 9 classes (`card_fin9_eq_card_conjClasses`), `χ_b(1) = 1,2,2,3,3,4,4,5,6`;
* `χ_2` (row 1) is the trace of the defining representation (`BI.Rep`).

That these `χ_b` are the irreducible characters of 2I is the classical theorem; it is NOT formalised.
-/

@[expose] public section

open Matrix

namespace TypeECRC

open BICert BIData

namespace BI

/-- the paper's table over `ℤ[φ]`: rows `1,2,2',3,3',4,4',5,6`;
columns `{1},{-1},[4],[3],[6],[5],[5'],[10],[10']` -/
def XE : Matrix (Fin 9) (Fin 9) Z5 :=
  !![1, 1, 1, 1, 1, 1, 1, 1, 1;
     2, -2, 0, -1, 1, phiInvZ, -phiZ, phiZ, -phiInvZ;
     2, -2, 0, -1, 1, -phiZ, phiInvZ, -phiInvZ, phiZ;
     3, 3, -1, 0, 0, -phiInvZ, phiZ, phiZ, -phiInvZ;
     3, 3, -1, 0, 0, phiZ, -phiInvZ, -phiInvZ, phiZ;
     4, -4, 0, 1, -1, -1, -1, 1, 1;
     4, 4, 0, 1, 1, -1, -1, -1, -1;
     5, 5, 1, -1, -1, 0, 0, 0, 0;
     6, -6, 0, 0, 0, 1, 1, -1, -1]

/-- the literal table is the packed table read by the certificates -/
theorem cert_XE : allF 9 (fun b => allF 9 (fun c => XE b c == toZ5 (XPN b.val c.val))) = true := by
  decide +kernel

theorem XE_eq (b c : Fin 9) : XE b c = toZ5 (XPN b.val c.val) :=
  (beq_iff_eq (α := Z5)).mp (allF_true (allF_true cert_XE b) c)

/-- the dimensions `1,2,2,3,3,4,4,5,6` -/
def dimL : Fin 9 → ℕ := ![1, 2, 2, 3, 3, 4, 4, 5, 6]

/-- the characters over `ℤ[φ]` -/
def chiE (b : Fin 9) (g : BI) : Z5 := XE b (cls g)

/-- the characters over `K5 = ℚ(√5)` -/
def chi (b : Fin 9) (g : BI) : K5 := iZ5 (chiE b g)

/-- the value as a pair, read by the certificates -/
def chiP (b : Fin 9) (g : Fin 120) : ℤ × ℤ := XPN b.val (clsN g).val

theorem chiE_eq (b : Fin 9) (g : BI) : chiE b g = toZ5 (chiP b g) := XE_eq b (cls g)

theorem toZ5_120 : toZ5 (120, 0) = (120 : Z5) := by decide +kernel

theorem toZ5_ite {p : Prop} [Decidable p] (x : ℤ × ℤ) (z : Z5) (hx : toZ5 x = z) :
    toZ5 (if p then x else (0, 0)) = if p then z else 0 := by
  split_ifs
  · exact hx
  · rfl

/-! ## Kernel certificates over `ℤ[φ]` (pairs) -/

/-- first orthogonality: `∑_h χ_a(h) χ_b(h⁻¹) = 120 δ_ab` (81 sums over the group) -/
theorem cert_firstOrth : allF 9 (fun a => allF 9 (fun b =>
    sumF 120 (fun h => zmulP (chiP a h) (chiP b (invTab h))) ==
      if a = b then ((120 : ℤ), (0 : ℤ)) else (0, 0))) = true := by decide +kernel

/-- Conv at the representatives `k = γ_c`: `χ_b(1) ∑_h χ_a(h⁻¹) χ_b(k⁻¹h) = δ_ab 120 χ_b(k⁻¹)`
(729 sums over the group) -/
theorem cert_convAt : allF 9 (fun a => allF 9 (fun b => allF 9 (fun c =>
    zmulP (chiP b 0) (sumF 120 (fun h => zmulP (chiP a (invTab h)) (chiP b (tab (invTab (repN c)) h)))) ==
      if a = b then zmulP (120, 0) (chiP b (invTab (repN c))) else (0, 0)))) = true := by
  decide +kernel

/-- the inverse table, scaled: `∑_c X_ac |c| X_bc = 120 δ_ab` -/
theorem cert_XY : allF 9 (fun a => allF 9 (fun b =>
    sumF 9 (fun c => zmulP (XPN a.val c.val) (zmulP ((csz c : ℤ), 0) (XPN b.val c.val))) ==
      if a = b then ((120 : ℤ), (0 : ℤ)) else (0, 0))) = true := by decide +kernel

/-- the other order: `∑_b |c| X_bc X_bd = 120 δ_cd` -/
theorem cert_YX : allF 9 (fun c => allF 9 (fun d =>
    sumF 9 (fun b => zmulP (zmulP ((csz c : ℤ), 0) (XPN b.val c.val)) (XPN b.val d.val)) ==
      if c = d then ((120 : ℤ), (0 : ℤ)) else (0, 0))) = true := by decide +kernel

/-! ## The certificates over `ℤ[φ]` -/

/-- first orthogonality, scaled by `|G| = 120` -/
theorem firstOrthE (a b : Fin 9) :
    ∑ h : BI, chiE a h * chiE b h⁻¹ = if a = b then (120 : Z5) else 0 := by
  have h := (beq_iff_eq (α := ℤ × ℤ)).mp (allF_true (allF_true cert_firstOrth a) b)
  have e : ∑ h : BI, chiE a h * chiE b h⁻¹ =
      toZ5 (sumF 120 (fun h => zmulP (chiP a h) (chiP b (invTab h)))) := by
    rw [toZ5_sumF]
    refine Finset.sum_congr rfl fun h _ => ?_
    rw [toZ5_zmulP, chiE_eq, chiE_eq]
    rfl
  rw [e, h]
  exact toZ5_ite _ _ toZ5_120

/-- Conv at the representatives, multiplied form -/
theorem convAtE (a b c : Fin 9) :
    chiE b 1 * ∑ h : BI, chiE a h⁻¹ * chiE b ((rep c)⁻¹ * h)
      = if a = b then (120 : Z5) * chiE b (rep c)⁻¹ else 0 := by
  have h := (beq_iff_eq (α := ℤ × ℤ)).mp (allF_true (allF_true (allF_true cert_convAt a) b) c)
  have e : chiE b 1 * ∑ h : BI, chiE a h⁻¹ * chiE b ((rep c)⁻¹ * h) =
      toZ5 (zmulP (chiP b 0) (sumF 120 (fun h =>
        zmulP (chiP a (invTab h)) (chiP b (tab (invTab (repN c)) h))))) := by
    rw [toZ5_zmulP, toZ5_sumF, chiE_eq]
    congr 1
    refine Finset.sum_congr rfl fun h _ => ?_
    rw [toZ5_zmulP, chiE_eq, chiE_eq]
    rfl
  rw [e, h]
  apply toZ5_ite
  rw [toZ5_zmulP, toZ5_120, chiE_eq]
  rfl

theorem XYE (a b : Fin 9) :
    ∑ c : Fin 9, XE a c * ((csz c : Z5) * XE b c) = if a = b then (120 : Z5) else 0 := by
  have h := (beq_iff_eq (α := ℤ × ℤ)).mp (allF_true (allF_true cert_XY a) b)
  have e : ∑ c : Fin 9, XE a c * ((csz c : Z5) * XE b c) =
      toZ5 (sumF 9 (fun c => zmulP (XPN a.val c.val) (zmulP ((csz c : ℤ), 0) (XPN b.val c.val)))) := by
    rw [toZ5_sumF]
    refine Finset.sum_congr rfl fun c _ => ?_
    rw [toZ5_zmulP, toZ5_zmulP, XE_eq, XE_eq, toZ5_natPair]
  rw [e, h]
  exact toZ5_ite _ _ toZ5_120

theorem YXE (c d : Fin 9) :
    ∑ b : Fin 9, ((csz c : Z5) * XE b c) * XE b d = if c = d then (120 : Z5) else 0 := by
  have h := (beq_iff_eq (α := ℤ × ℤ)).mp (allF_true (allF_true cert_YX c) d)
  have e : ∑ b : Fin 9, ((csz c : Z5) * XE b c) * XE b d =
      toZ5 (sumF 9 (fun b => zmulP (zmulP ((csz c : ℤ), 0) (XPN b.val c.val)) (XPN b.val d.val))) := by
    rw [toZ5_sumF]
    refine Finset.sum_congr rfl fun b _ => ?_
    rw [toZ5_zmulP, toZ5_zmulP, XE_eq, XE_eq, toZ5_natPair]
  rw [e, h]
  exact toZ5_ite _ _ toZ5_120

theorem dimsE : ∀ b : Fin 9, chiE b 1 = (dimL b : Z5) := by decide +kernel

theorem dimL_pos : ∀ b : Fin 9, 0 < dimL b := by decide

/-- the table is real: `χ_b(g⁻¹) = χ_b(g)` (every class is self-inverse) -/
theorem chiE_inv (b : Fin 9) (g : BI) : chiE b g⁻¹ = chiE b g := by
  rw [chiE, chiE, cls_inv]; rfl

theorem chiE_rep (b c : Fin 9) : chiE b (rep c) = XE b c := by rw [chiE, cls_rep]

/-! ## Over `K5` -/

theorem chi_rep (b c : Fin 9) : chi b (rep c) = iZ5 (XE b c) := by rw [chi, chiE_rep]

theorem chi_inv (b : Fin 9) (g : BI) : chi b g⁻¹ = chi b g := by rw [chi, chi, chiE_inv]

theorem chi_rep_inv (b c : Fin 9) : chi b (rep c)⁻¹ = iZ5 (XE b c) := by rw [chi_inv, chi_rep]

/-- each `χ_b` is a class function -/
theorem chi_classFn (b : Fin 9) (g h : BI) : chi b (h * g * h⁻¹) = chi b g := by
  have hc : cls (h * g * h⁻¹) = cls g := cls_conj h g
  simp only [chi, chiE, hc]

theorem iZ5_120 : iZ5 (120 : Z5) = 120 := by decide +kernel

theorem card_BI_K : (Fintype.card BI : K5) = 120 := by rw [card_BI]; norm_num

/-- `χ_b(1) = dim b`, a positive integer -/
theorem chi_one (b : Fin 9) : chi b 1 = (dimL b : K5) := by
  rw [chi, dimsE, map_natCast]

theorem dims_ne (b : Fin 9) : chi b 1 ≠ 0 := by
  rw [chi_one]; exact_mod_cast (dimL_pos b).ne'

/-- first orthogonality, multiplied form -/
theorem firstOrth_mul (a b : Fin 9) :
    ∑ g : BI, chi a g * chi b g⁻¹ = if a = b then (Fintype.card BI : K5) else 0 := by
  have h := congrArg iZ5 (firstOrthE a b)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BI_K]; split_ifs <;> simp [iZ5_120]

/-- first orthogonality: `|G|⁻¹ ∑_g χ_a(g) χ_b(g⁻¹) = δ_ab` -/
theorem firstOrth (a b : Fin 9) :
    (Fintype.card BI : K5)⁻¹ * ∑ g : BI, chi a g * chi b g⁻¹ = if a = b then 1 else 0 := by
  rw [firstOrth_mul]; split_ifs
  · rw [card_BI_K]; norm_num
  · simp

/-- Conv at the representatives, multiplied form, over `K5` -/
theorem convAt_mul (a b c : Fin 9) :
    chi b 1 * ∑ h : BI, chi a h⁻¹ * chi b ((rep c)⁻¹ * h)
      = if a = b then (Fintype.card BI : K5) * chi b (rep c)⁻¹ else 0 := by
  have h := congrArg iZ5 (convAtE a b c)
  simp only [map_sum, map_mul] at h
  simp only [chi]; rw [h, card_BI_K]; split_ifs <;> simp [iZ5_120]

/-- `σ = id`: complex conjugation under `emb5C` is trivial on the values -/
theorem emb5C_chi_inv (b : Fin 9) (g : BI) :
    emb5C (chi b g⁻¹) = (starRingEnd ℂ) (emb5C (chi b g)) := by
  rw [chi_inv, emb5C_conj]

/-! ## The table and its inverses as matrices over `K5` -/

/-- the class size `#{g | g ~ γ_c}` -/
def classSize (c : Fin 9) : ℕ := (Finset.univ.filter fun g : BI => IsConj g (rep c)).card

/-- the character table `X b c = χ_b(γ_c)` -/
def X : Matrix (Fin 9) (Fin 9) K5 := fun b c => chi b (rep c)

/-- its inverse `Y c b = |c|/|G| · χ_b(γ_c⁻¹)` -/
def Y : Matrix (Fin 9) (Fin 9) K5 :=
  fun c b => (classSize c : K5) / (Fintype.card BI : K5) * chi b (rep c)⁻¹

/-- the conjugate-table inverse `Ybar c b = |c|/|G| · χ_b(γ_c)` (eq:hgDX) -/
def Ybar : Matrix (Fin 9) (Fin 9) K5 :=
  fun c b => (classSize c : K5) / (Fintype.card BI : K5) * chi b (rep c)

/-- the conjugation `σ` of eq:hgDX (`χ_b(g⁻¹) = σ χ_b(g)`): the identity of `K5` -/
def sigma : K5 →+* K5 := RingHom.id K5

theorem chi_inv_sigma (b : Fin 9) (g : BI) : chi b g⁻¹ = sigma (chi b g) := chi_inv b g

theorem classSize_eq_csz (c : Fin 9) : classSize c = csz c := classSize_eq c

/-- for 2I `Ybar = Y` and the conjugate table is the table -/
theorem Ybar_eq_Y : Ybar = Y := by
  funext c b; simp only [Ybar, Y, chi_inv]

theorem X_map_sigma : X.map sigma = X := Matrix.ext fun _ _ => rfl

theorem X_mul_Ybar : X * Ybar = 1 := by
  refine Matrix.ext fun a b => ?_
  have h := congrArg iZ5 (XYE a b)
  simp only [map_sum, map_mul, map_natCast] at h
  simp only [Matrix.mul_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BI_K, Matrix.one_apply]
  calc ∑ c, iZ5 (XE a c) * ((csz c : K5) / 120 * iZ5 (XE b c))
      = (120 : K5)⁻¹ * ∑ c, iZ5 (XE a c) * ((csz c : K5) * iZ5 (XE b c)) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun c _ => by ring
    _ = if a = b then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iZ5_120]

theorem X_mul_Y : X * Y = 1 := by rw [← Ybar_eq_Y, X_mul_Ybar]

theorem Y_mul_X : Y * X = 1 := mul_eq_one_comm.mp X_mul_Y

theorem X_inv : X⁻¹ = Y := Matrix.inv_eq_right_inv X_mul_Y

/-- the conjugate table times `Ybar` -/
theorem Xsigma_mul_Ybar : X.map sigma * Ybar = 1 := by rw [X_map_sigma, X_mul_Ybar]

/-- `Ybar` times the conjugate table (certified directly by `cert_YX`) -/
theorem Ybar_mul_Xsigma : Ybar * X.map sigma = 1 := by
  rw [X_map_sigma]
  refine Matrix.ext fun c d => ?_
  have h := congrArg iZ5 (YXE c d)
  simp only [map_sum, map_mul, map_natCast] at h
  simp only [Matrix.mul_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BI_K, Matrix.one_apply]
  calc ∑ b, (csz c : K5) / 120 * iZ5 (XE b c) * iZ5 (XE b d)
      = (120 : K5)⁻¹ * ∑ b, (csz c : K5) * iZ5 (XE b c) * iZ5 (XE b d) := by
        rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun b _ => by ring
    _ = if c = d then 1 else 0 := by rw [h]; split_ifs <;> norm_num [iZ5_120]

/-- the conjugate table's inverse: `(X.map σ)⁻¹ = Ybar` -/
theorem Xsigma_inv : (X.map sigma)⁻¹ = Ybar := Matrix.inv_eq_right_inv Xsigma_mul_Ybar

/-- `Ybar c b = χ_b(γ_c) / |C(γ_c)|`, the paper's form -/
theorem Ybar_eq_div_centralizer (c b : Fin 9) :
    Ybar c b = chi b (rep c) / (Nat.card (Subgroup.centralizer {rep c}) : K5) := by
  have h := csz_mul_cent c
  have hc : (cent c : K5) ≠ 0 := by
    have : 0 < cent c := by revert c; decide
    exact_mod_cast this.ne'
  rw [Ybar, classSize_eq_csz, card_BI_K, card_centralizer_rep, div_mul_eq_mul_div,
    div_eq_div_iff (by norm_num) hc]
  have h' : (csz c : K5) * (cent c : K5) = 120 := by exact_mod_cast h
  rw [mul_assoc, mul_comm (chi b (rep c)), ← mul_assoc, h', mul_comm]

theorem Ybar_apply (c b : Fin 9) :
    Ybar c b = (classSize c : K5) / (Fintype.card BI : K5) * X b c := rfl

end BI

end TypeECRC
