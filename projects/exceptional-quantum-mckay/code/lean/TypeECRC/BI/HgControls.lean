module

public import TypeECRC.BI.HgDX
public import TypeECRC.BI.Controls

/-!
# Negative controls for eq:hgDX at 2I

Each is a theorem stating that a wrong variant of eq:hgDX is FALSE:

* `hgDX_galois_bad` : with the inverse of the GALOIS-conjugate table `(X.map star)⁻¹` in place of
  the complex-conjugate table `(σ X)⁻¹ = X⁻¹` (`σ = id`), the identity fails (`ν = 1`, `D_X = 1`).
  The 2T control "ordinary table `X⁻¹` in place of `(χ̄)⁻¹`" does not apply to 2I: the table is real,
  `(σ X)⁻¹ = X⁻¹` (`Xsigma_inv`, `X_inv`, `Ybar_eq_Y`), and that equality is itself the content here.
* `hgDX_vector_form_bad` : with `ν^{+δ_{c0}}` in place of `ν^{-δ_{c0}}` it fails (`ν = 2`, entry `({1}, 1)`).
* the 2T control `hgDX_needs_inv_symm` (dropping `d_{c̄} = d_c`) has no 2I analogue: every class is
  self-inverse, the hypothesis holds for every `d` (`invClass_eq`), and `hgDX_2I` has none.
* `zong_weight_bad` : Zong's display (10) read over classes with weight `1/|G|` is not the matrix `R`
  (`D_X = 1`: `9/120` against `1` at `(1,1)`; rmk:hgZong).
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BI

theorem chi_zero (g : BI) : chi 0 g = 1 := by
  have h : ∀ c : Fin 9, XE 0 c = 1 := by intro c; fin_cases c <;> rfl
  rw [chi, chiE, h, map_one]

theorem cent_zero : cent 0 = 120 := rfl

/-- the inverse of the Galois-conjugate table does not give eq:hgDX -/
theorem hgDX_galois_bad :
    Psi classData chi (1 : K5ˣ) (paperAge classData) * Rop classData chi (fun _ => (1 : K5)) ≠
      diagonal (fun c => (if c = 0 then ((1⁻¹ : K5ˣ) : K5) else 1) * 1) *
        ((BI.X.map star)⁻¹).map (algebraMap K5 K5) := by
  intro h
  rw [hgDX_2I_matrix 1 _] at h
  apply Xstar_inv_ne_Ybar
  rw [← Xsigma_inv]
  refine Matrix.ext fun c b => ?_
  have := congrFun (congrFun h c) b
  simp only [diagonal_mul, map_apply, inv_one, Units.val_one, ite_self, mul_one, one_mul,
    Algebra.algebraMap_self, RingHom.id_apply] at this
  exact this.symm

/-- the vector-component form `ν^{+δ_{c0}}` does not give eq:hgDX -/
theorem hgDX_vector_form_bad : ¬ ∀ (ν : K5ˣ) (c b : Fin 9),
    (Psi classData chi ν (paperAge classData) * Rop classData chi (fun _ => (1 : K5))) c b =
      (if c = 0 then (ν : K5) else 1) * 1 * algebraMap K5 K5 (chi b (rep c) / (cent c : K5)) := by
  intro h
  have h2 := h (Units.mk0 2 two_ne_zero) 0 0
  rw [hgDX_2I, chi_zero, cent_zero] at h2
  simp only [ite_true, mul_one, Algebra.algebraMap_self, RingHom.id_apply, Units.val_inv_eq_inv_val,
    Units.val_mk0] at h2
  norm_num at h2

/-- Zong's display (10) over classes, weight `1/|G|` -/
noncomputable def RZong (d : Fin 9 → K5) : Matrix (Fin 9) (Fin 9) K5 :=
  fun a b => (120 : K5)⁻¹ * ∑ c, chi a (rep c) * chi b (rep c)⁻¹ * d c

/-- the weight `1/|G|` per class is not the matrix `R` (rmk:hgZong) -/
theorem zong_weight_bad : RZong (fun _ => 1) ≠ Rop classData chi (fun _ => (1 : K5)) := by
  intro h
  have h00 := congrFun (congrFun h 0) 0
  have hR : Rop classData chi (fun _ => (1 : K5)) = 1 := by
    rw [Rop_eq chi_isClassFn]
    simp only [diagonal_one, mul_one, Algebra.algebraMap_self, RingHom.coe_id, map_id]
    rw [X_eq, Y_eq, X_mul_Y]
  rw [hR, RZong] at h00
  simp only [chi_zero, mul_one, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    one_apply_eq] at h00
  norm_num at h00

end BI

end TypeECRC
