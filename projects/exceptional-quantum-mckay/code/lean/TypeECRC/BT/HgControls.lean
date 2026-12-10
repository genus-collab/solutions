module

public import TypeECRC.BT.HgDX
public import TypeECRC.BT.Controls

/-!
# Negative controls for stage 4 (eq:hgDX at 2T)

Each is a theorem stating that a wrong variant of eq:hgDX is FALSE (`¬ ...` or `≠`), proved from the
positive results and the certified table:

* `hgDX_unconj_bad` : with the ordinary table `X⁻¹` in place of the conjugate table `(χ̄)⁻¹`, the
  identity fails (already for `ν = 1`, `D_X = 1`): the M1 point.
* `hgDX_vector_form_bad` : with `ν^{+δ_{c0}}` (the vector-component form, dictionary section 5) in
  place of `ν^{-δ_{c0}}`, it fails (`ν = 2`, entry `(c,b) = ({1}, 1)`).
* `hgDX_needs_inv_symm` : the hypothesis `d_{c̄} = d_c` cannot be dropped (`d = δ_{c,[3]}`, entry
  `([3], 1)`: the left side is `0`, the right side `1/6`).
* `zong_weight_bad` : Zong's display (10) read over classes with weight `1/|G|` is not the matrix
  `R` (`D_X = 1`: `7/24` against `1` at `(1,1)`; rmk:hgZong).
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BT

theorem chi_zero (g : BT) : chi 0 g = 1 := by
  have h : ∀ c : Fin 7, XE 0 c = 1 := by decide
  rw [chi, chiE, h, map_one]

theorem cent_zero : cent 0 = 24 := rfl

theorem cent_three : cent 3 = 6 := rfl

/-- the ordinary (unconjugated) inverse table does not give eq:hgDX -/
theorem hgDX_unconj_bad :
    Psi classData chi (1 : Kˣ) (paperAge classData) * Rop classData chi (fun _ => (1 : K)) ≠
      diagonal (fun c => (if c = 0 then ((1⁻¹ : Kˣ) : K) else 1) * 1) *
        ((BT.X)⁻¹).map (algebraMap K K) := by
  intro h
  rw [hgDX_2T_matrix 1 _ (fun _ => rfl)] at h
  apply X_inv_ne_Ybar
  rw [← Xstar_inv]
  refine Matrix.ext fun c b => ?_
  have := congrFun (congrFun h c) b
  simp only [diagonal_mul, map_apply, inv_one, Units.val_one, ite_self, mul_one, one_mul,
    Algebra.algebraMap_self, RingHom.id_apply] at this
  exact this.symm

/-- the vector-component form `ν^{+δ_{c0}}` does not give eq:hgDX -/
theorem hgDX_vector_form_bad : ¬ ∀ (ν : Kˣ) (c b : Fin 7),
    (Psi classData chi ν (paperAge classData) * Rop classData chi (fun _ => (1 : K))) c b =
      (if c = 0 then (ν : K) else 1) * 1 * algebraMap K K (chi b (rep c) / (cent c : K)) := by
  intro h
  have h2 := h (Units.mk0 2 two_ne_zero) 0 0
  rw [hgDX_2T _ _ (fun _ => rfl), chi_zero, cent_zero] at h2
  simp only [ite_true, mul_one, Algebra.algebraMap_self, RingHom.id_apply, Units.val_inv_eq_inv_val,
    Units.val_mk0] at h2
  norm_num at h2

/-- the symmetry `d_{c̄} = d_c` is needed -/
theorem hgDX_needs_inv_symm : ¬ ∀ (d : Fin 7 → K) (c b : Fin 7),
    (Psi classData chi (1 : Kˣ) (paperAge classData) * Rop classData chi d) c b =
      (if c = 0 then ((1⁻¹ : Kˣ) : K) else 1) * d c *
        algebraMap K K (chi b (rep c) / (cent c : K)) := by
  intro h
  have h2 := h (Pi.single 3 1) 3 0
  rw [Psi_mul_Rop_apply chi_isClassFn card_ne chi_firstOrth rfl, invClass_eq, chi_zero,
    cent_three] at h2
  have h43 : invc 3 = 4 := rfl
  simp only [h43, Pi.single_apply, Fin.reduceEq, ite_false, Fin.isValue, ite_true, mul_zero,
    zero_mul, mul_one, one_mul, Algebra.algebraMap_self, RingHom.id_apply] at h2
  norm_num at h2

/-- Zong's display (10) over classes, weight `1/|G|` -/
noncomputable def RZong (d : Fin 7 → K) : Matrix (Fin 7) (Fin 7) K :=
  fun a b => (24 : K)⁻¹ * ∑ c, chi a (rep c) * chi b (rep c)⁻¹ * d c

/-- the weight `1/|G|` per class is not the matrix `R` (rmk:hgZong) -/
theorem zong_weight_bad : RZong (fun _ => 1) ≠ Rop classData chi (fun _ => (1 : K)) := by
  intro h
  have h00 := congrFun (congrFun h 0) 0
  have hR : Rop classData chi (fun _ => (1 : K)) = 1 := by
    rw [Rop_eq chi_isClassFn]
    simp only [diagonal_one, mul_one, Algebra.algebraMap_self, RingHom.coe_id, map_id]
    rw [X_eq, Y_eq, X_mul_Y]
  rw [hR, RZong] at h00
  simp only [chi_zero, mul_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    one_apply_eq] at h00
  norm_num at h00

end BT

end TypeECRC
