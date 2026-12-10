module

public import TypeECRC.Bernoulli
public import TypeECRC.BI.HgDX
public import Mathlib.FieldTheory.RatFunc.AsPolynomial

/-!
# eq:hgDX at 2I with `D_X` the Bernoulli series

* `linesBI c`: the line fractions of the sector `c` (`[0, 0]` on `{1}`, `[f_c, 1 - f_c]` elsewhere);
  `charpoly_linesBI`: `charpoly (ρ(γ_c) mapped to ℂ) = ∏_{θ ∈ linesBI c} (X - exp(2πiθ))` (from
  `BI.charpoly_rep_eq`), so the lines are the eigenlines of `γ_c` on `ℂ²`.
* `sectorLog_linesBI`: `log Δ_c = closedLog f_c` (eq:Deltafinal reduced by lem:hgages), `preExp_linesBI`.
* `A = F⟦z⟧` for a commutative ring `F` with `[Algebra K5 F]` (e.g. a field), `ν : Fˣ`, the unit
  `nuA ν = C ν` of `A`; `qF F : ℚ →+* F` through `K`; `dX ν c = zSer (qF F) ν (Dser f_c)`, i.e.
  `D_X|_c(z) = exp(-log Δ_c)(z/ν)`.
* **`hgDX_2I_bern`**, `hgDX_2I_bern_matrix`: eq:hgDX at 2I with this `D_X`, no hypothesis left.
* `DeltaFull ν c = ν^{preExp (linesBI c)} · Δ_c(z/ν)` (the full eq:Deltafinal at `λ = ν`);
  `prefactor_dX_mul_DeltaFull`: `ν^{-δ_{c0}} d_c · DeltaFull ν c = 1`; **`hgDX_2I_bern_full`**:
  `Ψ R = diag((DeltaFull ν c)⁻¹) (σ X)⁻¹`.
* Values: `sectorLog_linesBI_coeffs`, `Dser_fQ_coeffs` (former name `Dser_linesBI_coeffs`;
  through `w^5`, literal rationals),
  `coeff_dX` (the coefficients in `z`).
* `hgDX_2I_bern_ratFunc`: the instance `F = K5(X)`, `ν = X`.
* Negative control: `prefactor_omitted_bad` (dropping `Δ_pre = ν` on the untwisted sector).
-/

@[expose] public section

open Matrix PowerSeries

namespace TypeECRC

namespace BI

/-- the line fractions of the sector `c`: `θ` with eigenvalue `exp(2πiθ)`, `θ ∈ [0,1)` -/
def linesBI (c : Fin 9) : List ℚ := if c = 0 then [0, 0] else [fQ c, 1 - fQ c]

/-- the lines are the eigenlines: `charpoly (ρ(γ_c)) = ∏_{θ ∈ linesBI c} (X - exp(2πiθ))` -/
theorem charpoly_linesBI (c : Fin 9) :
    (rhoC (toQ (rep c))).charpoly =
      ((linesBI c).map fun θ : ℚ =>
        (Polynomial.X - Polynomial.C (Complex.exp (2 * Real.pi * (θ : ℝ) * Complex.I)))).prod := by
  rw [charpoly_rep_eq]
  by_cases hc : c = 0
  · subst hc
    simp [linesBI, fQ]
  · rw [linesBI, ite_eq_right hc]
    simp only [List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, mul_one]
    congr 3
    have h : (2 * Real.pi * (((1 - fQ c : ℚ)) : ℝ) * Complex.I : ℂ) =
        -(2 * Real.pi * (fQ c : ℝ)) * Complex.I + 2 * Real.pi * Complex.I := by
      push_cast; ring
    rw [h, Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one]


/-- the line fractions lie in `[0, 1)`, as eq:Deltafinal requires (`θ = ℓ/r`); with `charpoly_linesBI`
this determines the lines from the eigenvalues (review stage 5, MINOR) -/
theorem linesBI_range : ∀ c : Fin 9, ∀ θ ∈ linesBI c, 0 ≤ θ ∧ θ < 1 := by
  intro c; fin_cases c <;> simp [linesBI, fQ] <;> norm_num

/-- two lines of rank one on every sector (total rank 2) -/
theorem linesBI_length : ∀ c : Fin 9, (linesBI c).length = 2 := by
  intro c; fin_cases c <;> simp [linesBI]

/-- eq:Deltafinal on the sector `c` reduces to the closed form of lem:hgages -/
theorem sectorLog_linesBI (c : Fin 9) : sectorLog (linesBI c) = closedLog (fQ c) := by
  by_cases hc : c = 0
  · subst hc
    rw [linesBI, ite_eq_left rfl, sectorLog_zero_zero]
    rfl
  · rw [linesBI, ite_eq_right hc, sectorLog_pair]

theorem preExp_linesBI (c : Fin 9) : preExp (linesBI c) = if c = 0 then 1 else 0 := by
  by_cases hc : c = 0
  · rw [linesBI, ite_eq_left hc, ite_eq_left hc, preExp_zero_zero]
  · rw [linesBI, ite_eq_right hc, ite_eq_right hc, preExp_pair]

/-- the prefactor exponent is an integer -/
theorem preExp_linesBI_num (c : Fin 9) : (preExp (linesBI c)).num = if c = 0 then 1 else 0 := by
  rw [preExp_linesBI]; split_ifs <;> rfl

theorem preExp_linesBI_eq_num (c : Fin 9) :
    preExp (linesBI c) = ((preExp (linesBI c)).num : ℚ) := by
  rw [preExp_linesBI_num, preExp_linesBI]; split_ifs <;> norm_num

/-! ### Values through `w^5` -/

/-- `log Δ_c` through `w^5` (coefficients of `w^0, …, w^5`) -/
def logTable : Fin 9 → List ℚ :=
  ![[0, 1/6, 0, -1/180, 0, 1/630],
    [0, -1/12, 0, 7/1440, 0, -31/20160],
    [0, -1/48, 0, 7/23040, 0, -31/1290240],
    [0, -1/18, 0, 13/4860, 0, -121/153090],
    [0, 1/36, 0, -91/38880, 0, 3751/4898880],
    [0, 1/150, 0, -29/22500, 0, 4537/9843750],
    [0, -11/150, 0, 91/22500, 0, -12347/9843750],
    [0, 23/300, 0, -757/180000, 0, 399641/315000000],
    [0, -13/300, 0, 323/180000, 0, -157531/315000000]]

/-- `D_X|_c = exp(-log Δ_c)` through `w^5` -/
def DTable : Fin 9 → List ℚ :=
  ![[1, -1/6, 1/72, 31/6480, -139/155520, -9871/6531840],
    [1, 1/12, 1/288, -247/51840, -1003/2488320, 317887/209018880],
    [1, 1/48, 1/4608, -1003/3317760, -4027/637009920, 5128423/214035333120],
    [1, 1/18, 1/648, -463/174960, -1867/12597120, 1247983/1587237120],
    [1, -1/36, 1/2592, 3271/1399680, -13099/201553920, -38844511/50791587840],
    [1, -1/150, 1/45000, 26099/20250000, -104399/12150000000, -29397933007/63787500000000],
    [1, 11/150, 121/45000, -80569/20250000, -3588959/12150000000, 79315994357/63787500000000],
    [1, -23/300, 529/180000, 669133/162000000, -62399759/194400000000, -2564490195401/2041200000000000],
    [1, 13/300, 169/180000, -288503/162000000, -15087839/194400000000, 1017364498051/2041200000000000]]

theorem sectorLog_linesBI_coeffs (c : Fin 9) : coeffList 6 (sectorLog (linesBI c)) = logTable c := by
  rw [sectorLog_linesBI, closedLog_coeffs6]
  fin_cases c <;> norm_num [fQ, logTable]

/-- the coefficients of `Dser f_c` through `w^5` (stated for the age `f_c`; the lines `linesBI c`
enter only through `sectorLog_linesBI` and `prefactor_dX_mul_DeltaFull`) -/
theorem Dser_fQ_coeffs (c : Fin 9) : coeffList 6 (Dser (fQ c)) = DTable c := by
  rw [Dser_coeffs6_l, coeff_closedLog_one, coeff_closedLog_three, coeff_closedLog_five]
  fin_cases c <;> norm_num [fQ, DTable]

/-- the former name of `Dser_fQ_coeffs` (kept; the statement is about `Dser (fQ c)`, not about the
lines `linesBI c`) -/
theorem Dser_linesBI_coeffs (c : Fin 9) : coeffList 6 (Dser (fQ c)) = DTable c := Dser_fQ_coeffs c

/-! ### eq:hgDX at 2I with `D_X` the Bernoulli series -/

variable {F : Type*} [CommRing F]

/-- the unit `ν` of `A = F⟦z⟧` (the constant series) -/
noncomputable def nuA (ν : Fˣ) : (F⟦X⟧)ˣ := Units.map (PowerSeries.C : F →+* F⟦X⟧).toMonoidHom ν

theorem nuA_coe (ν : Fˣ) : ((nuA ν : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C (ν : F) := rfl

theorem nuA_inv_coe (ν : Fˣ) :
    (((nuA ν)⁻¹ : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C ((ν⁻¹ : Fˣ) : F) := by
  rw [nuA, Units.coe_map_inv]; rfl

variable (F) [Algebra K5 F]

/-- `ℚ → F` through `K` (the only ring map `ℚ → F`) -/
noncomputable def qF : ℚ →+* F := (algebraMap K5 F).comp (algebraMap ℚ K5)

variable {F}

/-- `D_X|_c(z) = exp(-log Δ_c)(z/ν)`, the Bernoulli series of the sector `c` -/
noncomputable def dX (ν : Fˣ) (c : Fin 9) : F⟦X⟧ := zSer (qF F) ν (Dser (fQ c))

theorem coeff_dX (ν : Fˣ) (c : Fin 9) (n : ℕ) (hn : n < 6) :
    coeff n (dX ν c) = ((ν⁻¹ : Fˣ) : F) ^ n * qF F ((DTable c).getD n 0) := by
  rw [dX, coeff_zSer, ← Dser_fQ_coeffs, coeffList_getD hn]

theorem constantCoeff_dX (ν : Fˣ) (c : Fin 9) : constantCoeff (dX ν c) = 1 := by
  rw [← coeff_zero_eq_constantCoeff_apply, dX, coeff_zSer, coeff_zero_eq_constantCoeff_apply,
    constantCoeff_Dser, pow_zero, one_mul, map_one]

/-- **eq:hgDX for 2I with `D_X` the Bernoulli series**:
`(Ψ R)_{cb} = ν^{-δ_{c0}} D_X|_c(z) χ_b(γ_c)/|C(γ_c)|`, no hypothesis left -/
theorem hgDX_2I_bern (ν : Fˣ) (c b : Fin 9) :
    (Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν)) c b =
      (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c *
        algebraMap K5 F⟦X⟧ (chi b (rep c) / (cent c : K5)) := by
  have h := hgDX_2I_ages (A := F⟦X⟧) (nuA ν) (fun f => zSer (qF F) ν (Dser f)) c b
  rw [nuA_inv_coe] at h
  exact h

/-- **eq:hgDX for 2I with `D_X` the Bernoulli series, matrix form**: `Ψ R = Δ_pre⁻¹ D_X (σ X)⁻¹` -/
theorem hgDX_2I_bern_matrix (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c) *
        (((BI.X).map sigma)⁻¹).map (algebraMap K5 F⟦X⟧) := by
  have h := hgDX_2I_matrix (A := F⟦X⟧) (nuA ν) (dX ν)
  rw [nuA_inv_coe] at h
  exact h

/-! ### The full eq:Deltafinal -/

/-- the full eq:Deltafinal at `λ = ν`: `ν^{preExp (linesBI c)} · exp(sectorLog (linesBI c))(z/ν)` -/
noncomputable def DeltaFull (ν : Fˣ) (c : Fin 9) : F⟦X⟧ :=
  (((nuA ν) ^ (preExp (linesBI c)).num : (F⟦X⟧)ˣ) : F⟦X⟧) * zSer (qF F) ν (expS (sectorLog (linesBI c)))

/-- `ν^{-δ_{c0}} D_X|_c · Δ_c^{full} = 1` -/
theorem prefactor_dX_mul_DeltaFull (ν : Fˣ) (c : Fin 9) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c * DeltaFull ν c = 1 := by
  have hD : zSer (qF F) ν (Dser (fQ c)) * zSer (qF F) ν (DeltaSer (fQ c)) = 1 := by
    rw [← map_mul, Dser_mul_DeltaSer, map_one]
  rw [DeltaFull, preExp_linesBI_num, sectorLog_linesBI, dX]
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

theorem prefactor_dX_eq_inverse (ν : Fˣ) (c : Fin 9) :
    (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dX ν c = Ring.inverse (DeltaFull ν c) := by
  have h := prefactor_dX_mul_DeltaFull ν c
  have hu : IsUnit (DeltaFull ν c) := IsUnit.of_mul_eq_one _ (by rw [mul_comm]; exact h)
  have h' := (Ring.inverse_mul_eq_iff_eq_mul (DeltaFull ν c) 1 _ hu).mpr (by rw [mul_comm]; exact h.symm)
  rw [← h', mul_one]

/-- **eq:hgDX for 2I with the full eq:Deltafinal**: `Ψ R = diag((Δ_c^{full})⁻¹) (σ X)⁻¹` -/
theorem hgDX_2I_bern_full (ν : Fˣ) :
    Psi classData chi (nuA ν) (paperAge classData) * Rop classData chi (dX ν) =
      diagonal (fun c => Ring.inverse (DeltaFull ν c)) *
        (((BI.X).map sigma)⁻¹).map (algebraMap K5 F⟦X⟧) := by
  rw [hgDX_2I_bern_matrix]
  simp_rw [prefactor_dX_eq_inverse]

/-! ### The instance `F = K5(X)`, `ν = X` -/

/-- `ν = X`, a unit of the field `K(X)` -/
noncomputable def nuX : (RatFunc K5)ˣ := Units.mk0 RatFunc.X RatFunc.X_ne_zero

theorem hgDX_2I_bern_ratFunc (c b : Fin 9) :
    (Psi classData chi (nuA nuX) (paperAge classData) * Rop classData chi (dX nuX)) c b =
      (if c = 0 then PowerSeries.C (((nuX⁻¹ : (RatFunc K5)ˣ)) : RatFunc K5) else 1) * dX nuX c *
        algebraMap K5 (RatFunc K5)⟦X⟧ (chi b (rep c) / (cent c : K5)) :=
  hgDX_2I_bern nuX c b

/-! ### Negative control -/

/-- dropping the prefactor `Δ_pre = ν` of the untwisted sector (`F = ℚ`, `ν = 2`): the product is not `1`
(its constant term is `1/2`) -/
theorem prefactor_omitted_bad :
    PowerSeries.C (((Units.mk0 (2 : ℚ) two_ne_zero)⁻¹ : ℚˣ) : ℚ) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (Dser (fQ 0)) *
        zSer (RingHom.id ℚ) (Units.mk0 (2 : ℚ) two_ne_zero) (expS (sectorLog (linesBI 0))) ≠ 1 := by
  intro h
  rw [mul_assoc, ← map_mul, sectorLog_linesBI] at h
  change _ * zSer _ _ (Dser (fQ 0) * DeltaSer (fQ 0)) = 1 at h
  rw [Dser_mul_DeltaSer, map_one, mul_one] at h
  have h0 := congrArg PowerSeries.constantCoeff h
  rw [constantCoeff_C, map_one] at h0
  norm_num at h0

/-! ### 2I-specific age controls -/

/-- control: exchanging the ages of `[5]` and `[5']` contradicts the eigenvalues: `2cos(2π·2/5) = -φ`
is not `χ₂([5]) = φ - 1` -/
theorem swapped_age_bad : 2 * Real.cos (2 * Real.pi * ((2 / 5 : ℚ) : ℝ)) ≠ vR 5 := by
  rw [show ((2 / 5 : ℚ) : ℝ) = (fQ 6 : ℝ) by norm_num [fQ], two_cos_age]
  simp only [vR]
  have h := phiR_pos
  norm_num
  intro h'
  have : phiR = 1 / 2 := by linarith
  have h5 : Real.sqrt 5 = 0 := by unfold phiR at this; linarith
  have : (0 : ℝ) < Real.sqrt 5 := Real.sqrt_pos.mpr (by norm_num)
  linarith

/-- control: the series of `[5']` is not that of `[5]` (`w¹`: `-11/150` against `1/150`) -/
theorem swapped_age_D_bad : coeffList 6 (Dser (fQ 6)) ≠ DTable 5 := by
  rw [Dser_fQ_coeffs]
  simp [DTable]

end BI

end TypeECRC
