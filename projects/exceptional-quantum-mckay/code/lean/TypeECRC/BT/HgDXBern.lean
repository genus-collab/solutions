module

public import TypeECRC.Bernoulli
public import TypeECRC.BT.HgDX
public import Mathlib.FieldTheory.RatFunc.AsPolynomial

/-!
# Stage 5 at 2T: eq:hgDX with `D_X` the Bernoulli series

* `linesBT c`: the line fractions of the sector `c` (`[0, 0]` on `{1}`, `[f_c, 1 - f_c]` elsewhere);
  `charpoly_linesBT`: `charpoly (ρ(γ_c) mapped to ℂ) = ∏_{θ ∈ linesBT c} (X - exp(2πiθ))` (from
  `BT.charpoly_rep_eq`), so the lines are the eigenlines of `γ_c` on `ℂ²`.
* `sectorLog_linesBT`: `log Δ_c = closedLog f_c` (eq:Deltafinal reduced by lem:hgages), `preExp_linesBT`.
* `A = F⟦z⟧` for a commutative ring `F` with `[Algebra K F]` (e.g. a field), `ν : Fˣ`, the unit
  `nuA ν = C ν` of `A`; `qF F : ℚ →+* F` through `K`; `dX ν c = zSer (qF F) ν (Dser f_c)`, i.e.
  `D_X|_c(z) = exp(-log Δ_c)(z/ν)`.
* **`hgDX_2T_bern`**, `hgDX_2T_bern_matrix`: eq:hgDX at 2T with this `D_X`, no hypothesis left.
* `DeltaFull ν c = ν^{preExp (linesBT c)} · Δ_c(z/ν)` (the full eq:Deltafinal at `λ = ν`);
  `prefactor_dX_mul_DeltaFull`: `ν^{-δ_{c0}} d_c · DeltaFull ν c = 1`; **`hgDX_2T_bern_full`**:
  `Ψ R = diag((DeltaFull ν c)⁻¹) (χ̄)⁻¹`.
* Values: `sectorLog_linesBT_coeffs`, `Dser_linesBT_coeffs` (through `w^5`, literal rationals),
  `coeff_dX` (the coefficients in `z`).
* `hgDX_2T_bern_ratFunc`: the instance `F = K(X)`, `ν = X`.
* Negative control: `prefactor_omitted_bad` (dropping `Δ_pre = ν` on the untwisted sector).
-/

@[expose] public section

open Matrix PowerSeries

namespace TypeECRC

namespace BT

/-- the line fractions of the sector `c`: `θ` with eigenvalue `exp(2πiθ)`, `θ ∈ [0,1)` -/
def linesBT (c : Fin 7) : List ℚ := if c = 0 then [0, 0] else [fQ c, 1 - fQ c]

/-- the lines are the eigenlines: `charpoly (ρ(γ_c)) = ∏_{θ ∈ linesBT c} (X - exp(2πiθ))` -/
theorem charpoly_linesBT (c : Fin 7) :
    ((rhoK (toQ (rep c))).map (embC : K →+* ℂ)).charpoly =
      ((linesBT c).map fun θ : ℚ =>
        (Polynomial.X - Polynomial.C (Complex.exp (2 * Real.pi * (θ : ℝ) * Complex.I)))).prod := by
  rw [charpoly_rep_eq]
  by_cases hc : c = 0
  · subst hc
    simp [linesBT, fQ]
  · rw [linesBT, ite_eq_right hc]
    simp only [List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, mul_one]
    congr 3
    have h : (2 * Real.pi * (((1 - fQ c : ℚ)) : ℝ) * Complex.I : ℂ) =
        -(2 * Real.pi * (fQ c : ℝ)) * Complex.I + 2 * Real.pi * Complex.I := by
      push_cast; ring
    rw [h, Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one]


/-- the line fractions lie in `[0, 1)`, as eq:Deltafinal requires (`θ = ℓ/r`); with `charpoly_linesBT`
this determines the lines from the eigenvalues (review stage 5, MINOR) -/
theorem linesBT_range : ∀ c : Fin 7, ∀ θ ∈ linesBT c, 0 ≤ θ ∧ θ < 1 := by
  intro c; fin_cases c <;> simp [linesBT, fQ] <;> norm_num

/-- two lines of rank one on every sector (total rank 2) -/
theorem linesBT_length : ∀ c : Fin 7, (linesBT c).length = 2 := by
  intro c; fin_cases c <;> simp [linesBT]

/-- eq:Deltafinal on the sector `c` reduces to the closed form of lem:hgages -/
theorem sectorLog_linesBT (c : Fin 7) : sectorLog (linesBT c) = closedLog (fQ c) := by
  by_cases hc : c = 0
  · subst hc
    rw [linesBT, ite_eq_left rfl, sectorLog_zero_zero]
    rfl
  · rw [linesBT, ite_eq_right hc, sectorLog_pair]

theorem preExp_linesBT (c : Fin 7) : preExp (linesBT c) = if c = 0 then 1 else 0 := by
  by_cases hc : c = 0
  · rw [linesBT, ite_eq_left hc, ite_eq_left hc, preExp_zero_zero]
  · rw [linesBT, ite_eq_right hc, ite_eq_right hc, preExp_pair]

/-- the prefactor exponent is an integer -/
theorem preExp_linesBT_num (c : Fin 7) : (preExp (linesBT c)).num = if c = 0 then 1 else 0 := by
  rw [preExp_linesBT]; split_ifs <;> rfl

theorem preExp_linesBT_eq_num (c : Fin 7) :
    preExp (linesBT c) = ((preExp (linesBT c)).num : ℚ) := by
  rw [preExp_linesBT_num, preExp_linesBT]; split_ifs <;> norm_num

/-! ### Values through `w^5` -/

/-- `log Δ_c` through `w^5` (coefficients of `w^0, …, w^5`) -/
def logTable : Fin 7 → List ℚ :=
  ![[0, 1/6, 0, -1/180, 0, 1/630],
    [0, -1/12, 0, 7/1440, 0, -31/20160],
    [0, -1/48, 0, 7/23040, 0, -31/1290240],
    [0, -1/18, 0, 13/4860, 0, -121/153090],
    [0, -1/18, 0, 13/4860, 0, -121/153090],
    [0, 1/36, 0, -91/38880, 0, 3751/4898880],
    [0, 1/36, 0, -91/38880, 0, 3751/4898880]]

/-- `D_X|_c = exp(-log Δ_c)` through `w^5` -/
def DTable : Fin 7 → List ℚ :=
  ![[1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840],
    [1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880],
    [1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120],
    [1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120],
    [1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120],
    [1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840],
    [1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840]]

theorem sectorLog_linesBT_coeffs (c : Fin 7) : coeffList 6 (sectorLog (linesBT c)) = logTable c := by
  rw [sectorLog_linesBT, closedLog_coeffs6]
  fin_cases c <;> norm_num [fQ, logTable]

theorem Dser_linesBT_coeffs (c : Fin 7) : coeffList 6 (Dser (fQ c)) = DTable c := by
  rw [Dser_coeffs6_l, coeff_closedLog_one, coeff_closedLog_three, coeff_closedLog_five]
  fin_cases c <;> norm_num [fQ, DTable]

/-! ### eq:hgDX at 2T with `D_X` the Bernoulli series -/

variable {F : Type*} [CommRing F]

/-- the unit `ν` of `A = F⟦z⟧` (the constant series) -/
noncomputable def nuA (ν : Fˣ) : (F⟦X⟧)ˣ := Units.map (PowerSeries.C : F →+* F⟦X⟧).toMonoidHom ν

theorem nuA_coe (ν : Fˣ) : ((nuA ν : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C (ν : F) := rfl

theorem nuA_inv_coe (ν : Fˣ) :
    (((nuA ν)⁻¹ : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C ((ν⁻¹ : Fˣ) : F) := by
  rw [nuA, Units.coe_map_inv]; rfl

variable (F) [Algebra K F]

/-- `ℚ → F` through `K` (the only ring map `ℚ → F`) -/
noncomputable def qF : ℚ →+* F := (algebraMap K F).comp (algebraMap ℚ K)

variable {F}

/-- `D_X|_c(z) = exp(-log Δ_c)(z/ν)`, the Bernoulli series of the sector `c` -/
noncomputable def dX (ν : Fˣ) (c : Fin 7) : F⟦X⟧ := zSer (qF F) ν (Dser (fQ c))

theorem coeff_dX (ν : Fˣ) (c : Fin 7) (n : ℕ) (hn : n < 6) :
    coeff n (dX ν c) = ((ν⁻¹ : Fˣ) : F) ^ n * qF F ((DTable c).getD n 0) := by
  rw [dX, coeff_zSer, ← Dser_linesBT_coeffs, coeffList_getD hn]

theorem constantCoeff_dX (ν : Fˣ) (c : Fin 7) : constantCoeff (dX ν c) = 1 := by
  rw [← coeff_zero_eq_constantCoeff_apply, dX, coeff_zSer, coeff_zero_eq_constantCoeff_apply,
    constantCoeff_Dser, pow_zero, one_mul, map_one]

/-- **eq:hgDX for 2T with `D_X` the Bernoulli series**:
`(Ψ R)_{cb} = ν^{-δ_{c0}} D_X|_c(z) χ_b(γ_c)/|C(γ_c)|`, no hypothesis left -/
theorem hgDX_2T_bern (ν : Fˣ) (c b : Fin 7) :
    (Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν)) c b =
      (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c *
        algebraMap K F⟦X⟧ (chi b (rep c) / (cent c : K)) := by
  have h := hgDX_2T_ages (A := F⟦X⟧) (nuA ν) (fun f => zSer (qF F) ν (Dser f)) c b
  rw [nuA_inv_coe] at h
  exact h

/-- **eq:hgDX for 2T with `D_X` the Bernoulli series, matrix form**: `Ψ R = Δ_pre⁻¹ D_X (χ̄)⁻¹` -/
theorem hgDX_2T_bern_matrix (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c) *
        (((BT.X).map star)⁻¹).map (algebraMap K F⟦X⟧) := by
  have h := hgDX_2T_matrix (A := F⟦X⟧) (nuA ν) (dX ν) (fun c => by rw [dX, dX, fQ_invc])
  rw [nuA_inv_coe] at h
  exact h

/-! ### The full eq:Deltafinal -/

/-- the full eq:Deltafinal at `λ = ν`: `ν^{preExp (linesBT c)} · exp(sectorLog (linesBT c))(z/ν)` -/
noncomputable def DeltaFull (ν : Fˣ) (c : Fin 7) : F⟦X⟧ :=
  (((nuA ν) ^ (preExp (linesBT c)).num : (F⟦X⟧)ˣ) : F⟦X⟧) * zSer (qF F) ν (expS (sectorLog (linesBT c)))

/-- `ν^{-δ_{c0}} D_X|_c · Δ_c^{full} = 1` -/
theorem prefactor_dX_mul_DeltaFull (ν : Fˣ) (c : Fin 7) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c * DeltaFull ν c = 1 := by
  have hD : zSer (qF F) ν (Dser (fQ c)) * zSer (qF F) ν (DeltaSer (fQ c)) = 1 := by
    rw [← map_mul, Dser_mul_DeltaSer, map_one]
  rw [DeltaFull, preExp_linesBT_num, sectorLog_linesBT, dX]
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

theorem prefactor_dX_eq_inverse (ν : Fˣ) (c : Fin 7) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c = Ring.inverse (DeltaFull ν c) := by
  have h := prefactor_dX_mul_DeltaFull ν c
  have hu : IsUnit (DeltaFull ν c) := IsUnit.of_mul_eq_one _ (by rw [mul_comm]; exact h)
  have h' := (Ring.inverse_mul_eq_iff_eq_mul (DeltaFull ν c) 1 _ hu).mpr (by rw [mul_comm]; exact h.symm)
  rw [← h', mul_one]

/-- **eq:hgDX for 2T with the full eq:Deltafinal**: `Ψ R = diag((Δ_c^{full})⁻¹) (χ̄)⁻¹` -/
theorem hgDX_2T_bern_full (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => Ring.inverse (DeltaFull ν c)) *
        (((BT.X).map star)⁻¹).map (algebraMap K F⟦X⟧) := by
  rw [hgDX_2T_bern_matrix]
  simp_rw [prefactor_dX_eq_inverse]

/-! ### The instance `F = K(X)`, `ν = X` -/

/-- `ν = X`, a unit of the field `K(X)` -/
noncomputable def nuX : (RatFunc K)ˣ := Units.mk0 RatFunc.X RatFunc.X_ne_zero

theorem hgDX_2T_bern_ratFunc (c b : Fin 7) :
    (Psi classData chi (nuA nuX) (paperAge classData) * Rop classData chi (dX nuX)) c b =
      (if c = 0 then PowerSeries.C (((nuX⁻¹ : (RatFunc K)ˣ)) : RatFunc K) else 1) * dX nuX c *
        algebraMap K (RatFunc K)⟦X⟧ (chi b (rep c) / (cent c : K)) :=
  hgDX_2T_bern nuX c b

/-! ### Negative control -/

/-- dropping the prefactor `Δ_pre = ν` of the untwisted sector (`F = ℚ`, `ν = 2`): the product is not `1`
(its constant term is `1/2`) -/
theorem prefactor_omitted_bad :
    PowerSeries.C (((Units.mk0 (2 : ℚ) two_ne_zero)⁻¹ : ℚˣ) : ℚ) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (Dser (fQ 0)) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (expS (sectorLog (linesBT 0))) ≠ 1 := by
  intro h
  rw [mul_assoc, ← map_mul, sectorLog_linesBT] at h
  change _ * zSer _ _ (Dser (fQ 0) * DeltaSer (fQ 0)) = 1 at h
  rw [Dser_mul_DeltaSer, map_one, mul_one] at h
  have h0 := congrArg PowerSeries.constantCoeff h
  rw [constantCoeff_C, map_one] at h0
  norm_num at h0

end BT

end TypeECRC
