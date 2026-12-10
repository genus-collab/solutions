module

public import TypeECRC.Bernoulli
public import TypeECRC.BO.HgDX
public import Mathlib.FieldTheory.RatFunc.AsPolynomial

/-!
# eq:hgDX at 2O with `D_X` the Bernoulli series (as `BT.HgDXBern` for 2T)

* `linesBO c`: the line fractions of the sector `c` (`[0, 0]` on `{1}`, `[f_c, 1 - f_c]` elsewhere);
  `charpoly_linesBO`: `charpoly ρ(γ_c) = ∏_{θ ∈ linesBO c} (X - exp(2πiθ))` (from `BO.charpoly_rep_eq`),
  `linesBO_range` (`θ ∈ [0,1)`), `linesBO_length` (rank 2).
* `sectorLog_linesBO`: `log Δ_c = closedLog f_c` (eq:Deltafinal reduced by lem:hgages), `preExp_linesBO`.
* `A = F⟦z⟧` for a commutative ring `F` with `[Algebra KO F]`, `ν : Fˣ`, `nuA ν = C ν`;
  `qF F : ℚ →+* F` through `KO`; `dX ν c = zSer (qF F) ν (Dser f_c)`, i.e. `D_X|_c(z) = exp(-log Δ_c)(z/ν)`.
* **`hgDX_2O_bern`**, `hgDX_2O_bern_matrix`: eq:hgDX at 2O with this `D_X`, no hypothesis left.
* `DeltaFull ν c = ν^{preExp (linesBO c)} · Δ_c(z/ν)`; `prefactor_dX_mul_DeltaFull`;
  **`hgDX_2O_bern_full`**: `Ψ R = diag((DeltaFull ν c)⁻¹) (χ̄)⁻¹`.
* Values: `sectorLog_linesBO_coeffs`, `Dser_linesBO_coeffs` (through `w^5`, literal rationals, checked
  against `ref/bern-ref-2o.wls`), `coeff_dX`.
* `hgDX_2O_bern_ratFunc`: the instance `F = KO(X)`, `ν = X`.
* Negative controls: `prefactor_omitted_bad` (dropping `Δ_pre = ν` on the untwisted sector),
  `DTable_age_swap_bad` (the series of `[8]` and `[8']` differ, so exchanging the ages is detected).
-/

@[expose] public section

open Matrix PowerSeries

namespace TypeECRC

namespace BO

/-- the line fractions of the sector `c`: `θ` with eigenvalue `exp(2πiθ)`, `θ ∈ [0,1)` -/
def linesBO (c : Fin 8) : List ℚ := if c = 0 then [0, 0] else [fQ c, 1 - fQ c]

/-- the lines are the eigenlines: `charpoly ρ(γ_c) = ∏_{θ ∈ linesBO c} (X - exp(2πiθ))` -/
theorem charpoly_linesBO (c : Fin 8) :
    (rhoBO (rep c)).charpoly =
      ((linesBO c).map fun θ : ℚ =>
        (Polynomial.X - Polynomial.C (Complex.exp (2 * Real.pi * (θ : ℝ) * Complex.I)))).prod := by
  rw [charpoly_rep_eq]
  by_cases hc : c = 0
  · subst hc
    simp [linesBO, fQ]
  · rw [linesBO, ite_eq_right hc]
    simp only [List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, mul_one]
    congr 3
    have h : (2 * Real.pi * (((1 - fQ c : ℚ)) : ℝ) * Complex.I : ℂ) =
        -(2 * Real.pi * (fQ c : ℝ)) * Complex.I + 2 * Real.pi * Complex.I := by
      push_cast; ring
    rw [h, Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one]

/-- the line fractions lie in `[0, 1)` -/
theorem linesBO_range : ∀ c : Fin 8, ∀ θ ∈ linesBO c, 0 ≤ θ ∧ θ < 1 := by
  intro c; fin_cases c <;> simp [linesBO, fQ] <;> norm_num

/-- two lines of rank one on every sector (total rank 2) -/
theorem linesBO_length : ∀ c : Fin 8, (linesBO c).length = 2 := by
  intro c; fin_cases c <;> simp [linesBO]

/-- eq:Deltafinal on the sector `c` reduces to the closed form of lem:hgages -/
theorem sectorLog_linesBO (c : Fin 8) : sectorLog (linesBO c) = closedLog (fQ c) := by
  by_cases hc : c = 0
  · subst hc
    rw [linesBO, ite_eq_left rfl, sectorLog_zero_zero]
    rfl
  · rw [linesBO, ite_eq_right hc, sectorLog_pair]

theorem preExp_linesBO (c : Fin 8) : preExp (linesBO c) = if c = 0 then 1 else 0 := by
  by_cases hc : c = 0
  · rw [linesBO, ite_eq_left hc, ite_eq_left hc, preExp_zero_zero]
  · rw [linesBO, ite_eq_right hc, ite_eq_right hc, preExp_pair]

theorem preExp_linesBO_num (c : Fin 8) : (preExp (linesBO c)).num = if c = 0 then 1 else 0 := by
  rw [preExp_linesBO]; split_ifs <;> rfl

/-! ### Values through `w^5` -/

/-- `log Δ_c` through `w^5` (coefficients of `w^0, …, w^5`) -/
def logTable : Fin 8 → List ℚ :=
  ![[0, 1/6, 0, -1/180, 0, 1/630],
    [0, -1/12, 0, 7/1440, 0, -31/20160],
    [0, -1/48, 0, 7/23040, 0, -31/1290240],
    [0, -1/18, 0, 13/4860, 0, -121/153090],
    [0, 1/36, 0, -91/38880, 0, 3751/4898880],
    [0, 11/192, 0, -1313/368640, 0, 90941/82575360],
    [0, -13/192, 0, 1327/368640, 0, -91003/82575360],
    [0, -1/48, 0, 7/23040, 0, -31/1290240]]

/-- `D_X|_c = exp(-log Δ_c)` through `w^5` -/
def DTable : Fin 8 → List ℚ :=
  ![[1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840],
    [1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880],
    [1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120],
    [1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120],
    [1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840],
    [1, -11/192, 121/73728, 749633/212336640, -33203467/163074539520, -240096305213/219172181114880],
    [1, 13/192, 169/73728, -753367/212336640, -39603499/163074539520, 239735032843/219172181114880],
    [1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120]]

theorem sectorLog_linesBO_coeffs (c : Fin 8) : coeffList 6 (sectorLog (linesBO c)) = logTable c := by
  rw [sectorLog_linesBO, closedLog_coeffs6]
  fin_cases c <;> norm_num [fQ, logTable]

theorem Dser_linesBO_coeffs (c : Fin 8) : coeffList 6 (Dser (fQ c)) = DTable c := by
  rw [Dser_coeffs6_l, coeff_closedLog_one, coeff_closedLog_three, coeff_closedLog_five]
  fin_cases c <;> norm_num [fQ, DTable]

/-- control: the series of `[8]` (age `1/8`) and `[8']` (age `3/8`) differ (already at `w^1`), so an
exchange of the two ages changes `D_X` -/
theorem DTable_age_swap_bad : Dser (fQ 5) ≠ Dser (fQ 6) := by
  intro h
  have h5 := Dser_linesBO_coeffs 5
  have h6 := Dser_linesBO_coeffs 6
  rw [h] at h5
  rw [h5] at h6
  norm_num [DTable] at h6

/-! ### eq:hgDX at 2O with `D_X` the Bernoulli series -/

variable {F : Type*} [CommRing F]

/-- the unit `ν` of `A = F⟦z⟧` (the constant series) -/
noncomputable def nuA (ν : Fˣ) : (F⟦X⟧)ˣ := Units.map (PowerSeries.C : F →+* F⟦X⟧).toMonoidHom ν

theorem nuA_coe (ν : Fˣ) : ((nuA ν : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C (ν : F) := rfl

theorem nuA_inv_coe (ν : Fˣ) :
    (((nuA ν)⁻¹ : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C ((ν⁻¹ : Fˣ) : F) := by
  rw [nuA, Units.coe_map_inv]; rfl

variable (F) [Algebra KO F]

/-- `ℚ → F` through `KO` -/
noncomputable def qF : ℚ →+* F := (algebraMap KO F).comp (algebraMap ℚ KO)

variable {F}

/-- `D_X|_c(z) = exp(-log Δ_c)(z/ν)`, the Bernoulli series of the sector `c` -/
noncomputable def dX (ν : Fˣ) (c : Fin 8) : F⟦X⟧ := zSer (qF F) ν (Dser (fQ c))

theorem coeff_dX (ν : Fˣ) (c : Fin 8) (n : ℕ) (hn : n < 6) :
    coeff n (dX ν c) = ((ν⁻¹ : Fˣ) : F) ^ n * qF F ((DTable c).getD n 0) := by
  rw [dX, coeff_zSer, ← Dser_linesBO_coeffs, coeffList_getD hn]

theorem constantCoeff_dX (ν : Fˣ) (c : Fin 8) : constantCoeff (dX ν c) = 1 := by
  rw [← coeff_zero_eq_constantCoeff_apply, dX, coeff_zSer, coeff_zero_eq_constantCoeff_apply,
    constantCoeff_Dser, pow_zero, one_mul, map_one]

/-- **eq:hgDX for 2O with `D_X` the Bernoulli series**:
`(Ψ R)_{cb} = ν^{-δ_{c0}} D_X|_c(z) χ_b(γ_c)/|C(γ_c)|`, no hypothesis left -/
theorem hgDX_2O_bern (ν : Fˣ) (c b : Fin 8) :
    (Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν)) c b =
      (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c *
        algebraMap KO F⟦X⟧ (chi b (rep c) / (cent c : KO)) := by
  have h := hgDX_2O_ages (A := F⟦X⟧) (nuA ν) (fun f => zSer (qF F) ν (Dser f)) c b
  rw [nuA_inv_coe] at h
  exact h

/-- **eq:hgDX for 2O with `D_X` the Bernoulli series, matrix form**: `Ψ R = Δ_pre⁻¹ D_X (χ̄)⁻¹` -/
theorem hgDX_2O_bern_matrix (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c) *
        (((BO.X).map sigma)⁻¹).map (algebraMap KO F⟦X⟧) := by
  have h := hgDX_2O_matrix (A := F⟦X⟧) (nuA ν) (dX ν)
  rw [nuA_inv_coe] at h
  exact h

/-! ### The full eq:Deltafinal -/

/-- the full eq:Deltafinal at `λ = ν`: `ν^{preExp (linesBO c)} · exp(sectorLog (linesBO c))(z/ν)` -/
noncomputable def DeltaFull (ν : Fˣ) (c : Fin 8) : F⟦X⟧ :=
  (((nuA ν) ^ (preExp (linesBO c)).num : (F⟦X⟧)ˣ) : F⟦X⟧) * zSer (qF F) ν (expS (sectorLog (linesBO c)))

/-- `ν^{-δ_{c0}} D_X|_c · Δ_c^{full} = 1` -/
theorem prefactor_dX_mul_DeltaFull (ν : Fˣ) (c : Fin 8) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c * DeltaFull ν c = 1 := by
  have hD : zSer (qF F) ν (Dser (fQ c)) * zSer (qF F) ν (DeltaSer (fQ c)) = 1 := by
    rw [← map_mul, Dser_mul_DeltaSer, map_one]
  rw [DeltaFull, preExp_linesBO_num, sectorLog_linesBO, dX]
  change _ * _ * (_ * zSer (qF F) ν (DeltaSer (fQ c))) = 1
  by_cases hc : c = 0
  · simp only [hc, ↓reduceIte, zpow_one, nuA_coe]
    rw [hc] at hD
    calc PowerSeries.C ((ν⁻¹ : Fˣ) : F) * zSer (qF F) ν (Dser (fQ 0)) *
          (PowerSeries.C (ν : F) * zSer (qF F) ν (DeltaSer (fQ 0)))
        = PowerSeries.C (((ν⁻¹ : Fˣ) : F) * ν) *
            (zSer (qF F) ν (Dser (fQ 0)) * zSer (qF F) ν (DeltaSer (fQ 0))) := by
          rw [map_mul]; ring
      _ = 1 := by rw [Units.inv_mul, map_one, hD, one_mul]
  · simp only [hc, ↓reduceIte, zpow_zero, Units.val_one]
    rw [one_mul, one_mul, hD]

theorem prefactor_dX_eq_inverse (ν : Fˣ) (c : Fin 8) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c = Ring.inverse (DeltaFull ν c) := by
  have h := prefactor_dX_mul_DeltaFull ν c
  have hu : IsUnit (DeltaFull ν c) := IsUnit.of_mul_eq_one _ (by rw [mul_comm]; exact h)
  have h' := (Ring.inverse_mul_eq_iff_eq_mul (DeltaFull ν c) 1 _ hu).mpr (by rw [mul_comm]; exact h.symm)
  rw [← h', mul_one]

/-- **eq:hgDX for 2O with the full eq:Deltafinal**: `Ψ R = diag((Δ_c^{full})⁻¹) (χ̄)⁻¹` -/
theorem hgDX_2O_bern_full (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => Ring.inverse (DeltaFull ν c)) *
        (((BO.X).map sigma)⁻¹).map (algebraMap KO F⟦X⟧) := by
  rw [hgDX_2O_bern_matrix]
  simp_rw [prefactor_dX_eq_inverse]

/-! ### The instance `F = KO(X)`, `ν = X` -/

/-- `ν = X`, a unit of the field `KO(X)` -/
noncomputable def nuX : (RatFunc KO)ˣ := Units.mk0 RatFunc.X RatFunc.X_ne_zero

theorem hgDX_2O_bern_ratFunc (c b : Fin 8) :
    (Psi classData chi (nuA nuX) (paperAge classData) * Rop classData chi (dX nuX)) c b =
      (if c = 0 then PowerSeries.C (((nuX⁻¹ : (RatFunc KO)ˣ)) : RatFunc KO) else 1) * dX nuX c *
        algebraMap KO (RatFunc KO)⟦X⟧ (chi b (rep c) / (cent c : KO)) :=
  hgDX_2O_bern nuX c b

/-! ### Negative control -/

/-- dropping the prefactor `Δ_pre = ν` of the untwisted sector (`F = ℚ`, `ν = 2`): the product is not `1` -/
theorem prefactor_omitted_bad :
    PowerSeries.C (((Units.mk0 (2 : ℚ) two_ne_zero)⁻¹ : ℚˣ) : ℚ) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (Dser (fQ 0)) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (expS (sectorLog (linesBO 0))) ≠ 1 := by
  intro h
  rw [mul_assoc, ← map_mul, sectorLog_linesBO] at h
  change _ * zSer _ _ (Dser (fQ 0) * DeltaSer (fQ 0)) = 1 at h
  rw [Dser_mul_DeltaSer, map_one, mul_one] at h
  have h0 := congrArg PowerSeries.constantCoeff h
  rw [constantCoeff_C, map_one] at h0
  norm_num at h0

end BO

end TypeECRC
