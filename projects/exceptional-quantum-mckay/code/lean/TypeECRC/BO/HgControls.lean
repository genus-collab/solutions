module

public import TypeECRC.BO.HgDX
public import TypeECRC.BO.Controls

/-!
# Negative controls for eq:hgDX at 2O

Each is a theorem stating that a wrong variant of eq:hgDX is FALSE:

* `hgDX_galois_bad` : with the Galois-conjugated table `(X.map star)⁻¹` in place of the conjugate table
  `(X.map σ)⁻¹`, `σ = id`, the identity fails (already for `ν = 1`, `D_X = 1`). This replaces the 2T
  control `hgDX_unconj_bad`: for 2O the unconjugated table is the conjugate table (`X_map_sigma`).
* `hgDX_vector_form_bad` : with `ν^{+δ_{c0}}` in place of `ν^{-δ_{c0}}` it fails (`ν = 2`, entry `({1}, 1)`).
* `zong_weight_bad` : Zong's display (10) read over classes with weight `1/|G|` is not the matrix `R`
  (`D_X = 1`: `8/48` against `1` at `(1,1)`; rmk:hgZong).
* The 2T control `hgDX_needs_inv_symm` has no 2O analogue: every class of 2O is self-inverse
  (`invClass_eq`), so `d_{c̄} = d_c` holds for every `d` (`hgDX_2O` has no such hypothesis).
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BO

theorem chi_zero (g : BO) : chi 0 g = 1 := by
  have h : ∀ c : Fin 8, XE 0 c = 1 := by decide
  rw [chi, chiE, h, map_one]

theorem cent_zero : cent 0 = 48 := rfl

/-- the Galois-conjugated table does not give eq:hgDX -/
theorem hgDX_galois_bad :
    Psi classData chi (1 : KOˣ) (paperAge classData) * Rop classData chi (fun _ => (1 : KO)) ≠
      diagonal (fun c => (if c = 0 then ((1⁻¹ : KOˣ) : KO) else 1) * 1) *
        ((BO.X.map star)⁻¹).map (algebraMap KO KO) := by
  intro h
  rw [hgDX_2O_matrix 1 _] at h
  apply Xstar_inv_ne_Ybar
  rw [← Xsigma_inv]
  refine Matrix.ext fun c b => ?_
  have := congrFun (congrFun h c) b
  simp only [diagonal_mul, map_apply, inv_one, Units.val_one, ite_self, mul_one, one_mul,
    Algebra.algebraMap_self, RingHom.id_apply] at this
  exact this.symm

/-- the vector-component form `ν^{+δ_{c0}}` does not give eq:hgDX -/
theorem hgDX_vector_form_bad : ¬ ∀ (ν : KOˣ) (c b : Fin 8),
    (Psi classData chi ν (paperAge classData) * Rop classData chi (fun _ => (1 : KO))) c b =
      (if c = 0 then (ν : KO) else 1) * 1 * algebraMap KO KO (chi b (rep c) / (cent c : KO)) := by
  intro h
  have h2 := h (Units.mk0 2 two_ne_zero) 0 0
  rw [hgDX_2O, chi_zero, cent_zero] at h2
  simp only [ite_true, mul_one, Algebra.algebraMap_self, RingHom.id_apply, Units.val_inv_eq_inv_val,
    Units.val_mk0] at h2
  norm_num at h2

/-- Zong's display (10) over classes, weight `1/|G|` -/
noncomputable def RZong (d : Fin 8 → KO) : Matrix (Fin 8) (Fin 8) KO :=
  fun a b => (48 : KO)⁻¹ * ∑ c, chi a (rep c) * chi b (rep c)⁻¹ * d c

/-- the weight `1/|G|` per class is not the matrix `R` (rmk:hgZong) -/
theorem zong_weight_bad : RZong (fun _ => 1) ≠ Rop classData chi (fun _ => (1 : KO)) := by
  intro h
  have h00 := congrFun (congrFun h 0) 0
  have hR : Rop classData chi (fun _ => (1 : KO)) = 1 := by
    rw [Rop_eq chi_isClassFn]
    simp only [diagonal_one, mul_one, Algebra.algebraMap_self, RingHom.coe_id, map_id]
    rw [X_eq, Y_eq, X_mul_Y]
  rw [hR, RZong] at h00
  simp only [chi_zero, mul_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    one_apply_eq] at h00
  norm_num at h00

end BO

end TypeECRC
