module

public import TypeECRC.HgCalOP

/-!
# Stage 7: non-vacuity and controls of `hgcalOP` (any finite group)

The models and controls of the proposal `work/lean-s7/design/final/PROPOSAL-FINAL.txt`, section 5 (D4),
moved from the compiled sketch `work/lean-s7/design/final/sketch/HypFinal.lean` with their statements and
proofs unchanged (namespace `TypeECRC`); the fidelity controls at the end are new (fix round of 14 Nov
2026).

* Models of `Model`: `matModel` (`Pot = End(H[[z]])` as matrices, `T̂ Z = T Z`, `chg L Z = L Z`,
  `triv ψ n = Φ_ψ Φ⁻¹`, the four potentials given), `regModel` (the regular model: `Z_BG = E_BG Φ⁻¹`,
  `Z_BG^tw = Z_X = Δ_pre Δ_T Z_BG`), `natModel` (`chg ≡ 1`), `unitModel` (`Pot = Unit`), `h4Model` (the
  `e^{s₀}` control), `normModel` (the (H7) controls), `z0Model` and `rModel` (fidelity controls).
* Joint satisfiability, `hyps_satisfiable` (any `G` with `GroupHyps`): the regular model satisfies
  `Hyps` with `c3X = ν⁻² N/|G|` and `T = diag(D_X)`, so the hypotheses are consistent and `hgcalOP` is
  not vacuous.
* Drop one hypothesis: a model of all the others (and of (G)) in which the conclusion fails; all use
  `T = 1` (`calR 1 = 1 ≠ R(D_X)`: `calR_one_ne`). Seven of them are the conjunction of exactly the named
  `Prop`s `H1_loc` ... `H10_uniq` minus one: `loc_needed` (H1), `tseng_needed` (H3), `nat_needed` (H5),
  `jk_needed` (H6), `da_needed` (H8), `gt_needed` (H9), `uniq_needed` (H10). `dil_needed` drops (H7) and
  also replaces its norm: it carries (H7) with the norm `normBG` (see the perturbations). (H2) is covered
  by `ob3_needed`.
* Perturb one hypothesis (the perturbed hypothesis and all the others hold, the conclusion fails):
  `ob3_needed` ((H2) changed at ONE triple of twisted classes, the pairing slice unchanged; the changed
  table has no frame `(f̃, ν|G|/dim b)`: `not_frameX_c3Bad1`), `sign_needed` (Tseng's `s_k` with the
  draft's sign, i.e. `Δ` for `Δ⁻¹`; C2/C3), `s0_needed` (`e^{s₀} = ν`; C15), `dil_needed` (the norm
  `|G|/dim b` in (H7), the `ν` of the dilaton step dropped).
* Definition-level controls: `DeltaPre_eBG_wrong_sign`, `eBG_ne_ftil`, `DeltaSer_ne_dXg`,
  `one_ne_Rop_dXg`.
* Fidelity controls, one for every premise inside a named hypothesis: in an explicit model the named
  hypothesis holds, and its form without that premise, written out in the statement, is false:
  `fid_H3_isZ0Exp` ((H3), `IsZ0Exp`), `fid_H5_isometry` and `fid_H5_isZ0Exp` ((H5), the isometry and
  `IsZ0Exp`), `fid_H9_frameX` ((H9), `FrameX`), `fid_H10_frameX`, `fid_H10_isRMat1`, `fid_H10_isRMat2`
  ((H10), `FrameX`, `IsRMat T₁`, `IsRMat T₂`); helpers `not_isRMat_zero`, `diagonal_dXg_ne_one`,
  `DeltaPre_ne_one`, `tsengOp_one_ne_zero`. Deleting the premise from its definition turns the statement
  into `P ∧ ¬ P`, so the build fails at the control.

What "needed" means (proposal 5.5): the equations between potentials are uninterpreted (all of them
hold in `Pot = Unit`). The drop-one controls show that each named LINK of the chain is needed; the
perturbation controls show that the explicit data inside the links (the three-point function, the frame
and its norms, Tseng's operator with the sign of `s_k` and its `z⁰` exponent, `Δ_pre` and `e^{s₀}`)
carry weight; the fidelity controls show that no premise inside a link can be deleted (which would make
the link stronger than its citation) without the build failing. The truth of each link is the cited
theorem; Lean does not check it.
-/

@[expose] public noncomputable section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open Matrix PowerSeries

namespace TypeECRC

section General

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {I C : Type*} [Fintype I] [DecidableEq I] [Fintype C] [DecidableEq C]
variable {K : Type*} [Field K] {F : Type*} [Field F] [Algebra K F]

/-! ## D4 Non-vacuity: models, satisfiability, controls -/

/-- the identity is not the lemma's `R` (the untwisted sector of `D_X` has `z¹` coefficient `-ν⁻¹/6`) -/
theorem one_ne_Rop_dXg (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ)
    (hn : Fintype.card I = Fintype.card C) (hf0 : f (D.classOf 1) = 0) :
    (1 : Matrix I I F⟦X⟧) ≠ Rop D χ (dXg φ ν f) := by
  intro h
  have h2 := diag_mul_frameMat (D := D) hχ hG h1 hn ν (dXg φ ν f)
  rw [← h, Matrix.mul_one] at h2
  have h3 := congrArg (fun N => N * frameInv D χ ν) h2
  simp only [Matrix.mul_assoc, frameMat_mul_frameInv hχ hG h1 hn ν, Matrix.mul_one] at h3
  have h4 := congrFun (congrFun h3 (D.classOf 1)) (D.classOf 1)
  rw [diagonal_apply_eq, Matrix.one_apply_eq] at h4
  have h5 := congrArg (coeff 1) h4
  rw [dXg, coeff_zSer, hf0, coeff_one, ite_eq_right one_ne_zero] at h5
  have hc1 : coeff 1 (Dser 0) = -(1 / 6 : ℚ) := by
    have hD := congrArg (fun l => l[1]?) (Dser_coeffs6_l 0)
    simp only [coeffList_six, List.getElem?_cons_succ, List.getElem?_cons_zero] at hD
    rw [Option.some.inj hD, coeff_closedLog_one]; norm_num
  rw [hc1, pow_one] at h5
  have hφ : φ (-(1 / 6 : ℚ)) ≠ 0 := by
    intro h0
    exact absurd (φ.injective (h0.trans (map_zero φ).symm)) (by norm_num)
  exact hφ ((mul_eq_zero.mp h5).resolve_left (Units.ne_zero _))

theorem calR_one_ne (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  rw [calR_one hgrp.classFn hgrp.card_ne hgrp.firstOrth ν]
  exact one_ne_Rop_dXg D χ φ ν f hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq hgrp.age_one

/-- matrix models: `Pot = Matrix C C F⟦X⟧` (`End(H[[z]])`), `T̂ Z = T Z`, `chg L Z = L Z`,
`triv ψ n = Φ_ψ Φ⁻¹`; the four potentials given -/
def matModel (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (zd za ztw zbg : Matrix C C F⟦X⟧) :
    Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => T * Z
  chg := fun L Z => L * Z
  triv := fun ψ _ => (Matrix.of fun c b => ψ b c) * frameInv D χ ν
  ZXd := zd
  ZXa := za
  ZBGtw := ztw
  ZBG := zbg

/-- `Z_BG = E_BG Φ⁻¹` -/
def zBG (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) : Matrix C C F⟦X⟧ :=
  (Matrix.of fun c b => eBG D χ ν b c) * frameInv D χ ν

/-- `Z_BG^tw = Δ_pre Δ_T Z_BG` for the class with coefficients `s` -/
def zTw (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (s : ℕ → ℚ) :
    Matrix C C F⟦X⟧ :=
  DeltaPre D ν⁻¹ * (tsengOp D φ ν f s ν⁻¹ 0 * zBG D χ ν)

/-- the regular model -/
def regModel (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (s : ℕ → ℚ) : Model C I F⟦X⟧ :=
  matModel D χ ν (zTw D χ φ ν f s) (zTw D χ φ ν f s) (zTw D χ φ ν f s) (zBG D χ ν)

section Mat

variable (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (zd za ztw zbg : Matrix C C F⟦X⟧)

theorem mat_H3 (φ : ℚ →+* F) (f : C → ℚ) (hf01 : ∀ c, c ≠ D.classOf 1 → f c ≠ 0 ∧ f c ≠ 1)
    (s : ℕ → ℚ) (es0 : Fˣ) (h : ztw = DeltaPre D es0 * (tsengOp D φ ν f s es0 0 * zbg)) :
    H3_tseng D φ ν f (matModel D χ ν zd za ztw zbg) s es0 := by
  intro q hq
  rw [(isZ0Exp_iff D f hf01 q).mp hq]
  exact h

theorem mat_H5 (φ : ℚ →+* F) (f : C → ℚ) (c3X : C → C → C → F) (s : ℕ → ℚ) (es0 : Fˣ) :
    H5_nat D φ ν f (matModel D χ ν zd za ztw zbg) c3X s es0 := by
  intro _ q _
  show DeltaPre D es0 * (tsengOp D φ ν f s es0 q * zbg) =
    DeltaPre D es0 * tsengOp D φ ν f s es0 q * DeltaPreInv D es0 * (DeltaPre D es0 * zbg)
  rw [Matrix.mul_assoc (DeltaPre D es0 * tsengOp D φ ν f s es0 q), ← Matrix.mul_assoc (DeltaPreInv D es0),
    DeltaPreInv_mul_DeltaPre, Matrix.one_mul, Matrix.mul_assoc]

theorem mat_H7 (n : I → F⟦X⟧) : H7_dil D χ ν (matModel D χ ν zd za ztw zbg) ν⁻¹ n := by
  show DeltaPre D ν⁻¹ * ((Matrix.of fun c b => eBG D χ ν b c) * frameInv D χ ν) =
    (Matrix.of fun c b => (DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b) c) * frameInv D χ ν
  rw [ofDeltaPreEBG, DeltaPre_mul_EBG_assoc]

theorem mat_H9 (c3X : C → C → C → F) (T : Matrix C C F⟦X⟧) (hza : za = T)
    (hR : IsRMat (gramOf D c3X) T) (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) :
    H9_gt D χ ν (matModel D χ ν zd za ztw zbg) c3X T := by
  intro _
  refine ⟨?_, hR⟩
  show za = T * (frameMat D χ ν * frameInv D χ ν)
  rw [frameMat_mul_frameInv hχ hG h1 hn ν, Matrix.mul_one, hza]

theorem mat_H10 (c3X : C → C → C → F) (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) :
    H10_uniq D χ ν (matModel D χ ν zd za ztw zbg) c3X := by
  intro _ T₁ T₂ _ _ h
  have h' : T₁ * (frameMat D χ ν * frameInv D χ ν) = T₂ * (frameMat D χ ν * frameInv D χ ν) := h
  rwa [frameMat_mul_frameInv hχ hG h1 hn ν, Matrix.mul_one, Matrix.mul_one] at h'

end Mat

/-- `Z_BG^tw` of the regular model is the diagonal operator `Δ_T` itself (times `Φ Φ⁻¹ = 1`) -/
theorem zTw_eq (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ)
    (hn : Fintype.card I = Fintype.card C) (s : ℕ → ℚ) (d : C → F⟦X⟧)
    (hΔ : tsengOp D φ ν f s ν⁻¹ 0 = diagonal d) : zTw D χ φ ν f s = diagonal d := by
  rw [zTw, hΔ, zBG, DeltaPre_mul_diagonal_assoc, DeltaPre_mul_EBG_assoc,
    frameMat_mul_frameInv hχ hG h1 hn ν, Matrix.mul_one]

/-- **(D4) the hypotheses are jointly satisfiable**: the regular model satisfies all of them, with
`c3X = ν⁻² N/|G|`, `T = diag(D_X)` -/
theorem hyps_satisfiable (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    Hyps D χ φ ν f (regModel D χ φ ν f sEuInv) (c3Class D ν) (diagonal (dXg φ ν f)) where
  loc := rfl
  ob := rfl
  tseng := mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sEuInv ν⁻¹ rfl
  natural := mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹
  jk := rfl
  dil := mat_H7 D χ ν _ _ _ _ _
  descAnc := rfl
  gt := mat_H9 D χ ν _ _ _ _ _ _
    (zTw_eq D χ φ ν f hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq sEuInv _
      (tsengOp_zero D φ ν f hgrp.age_one ν⁻¹))
    (by rw [gramOf_c3Class (K := K) D ν]; exact isRMat_diag_dXg D φ ν f hgrp.age_inv)
    hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq
  uniq := mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq

/-- **(D4, drop (H1))** `Z_X := 1` (`= Z_I`), everything else regular, `T = 1`: every other hypothesis
holds and the conclusion fails -/
theorem loc_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := matModel D χ ν 1 1 (zTw D χ φ ν f sEuInv) (zBG D χ ν)
    H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  exact ⟨rfl, mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sEuInv ν⁻¹ rfl, mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹,
    rfl, mat_H7 D χ ν _ _ _ _ _, rfl,
    mat_H9 D χ ν _ _ _ _ _ _ rfl (isRMat_one _) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    calR_one_ne D χ φ ν f ι χV hgrp⟩

/-- **(D4, drop (H3))** `Z_X = Z_BG^tw := 1`, `T = 1` -/
theorem tseng_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := matModel D χ ν 1 1 1 (zBG D χ ν)
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  exact ⟨rfl, rfl, mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹, rfl, mat_H7 D χ ν _ _ _ _ _, rfl,
    mat_H9 D χ ν _ _ _ _ _ _ rfl (isRMat_one _) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    calR_one_ne D χ φ ν f ι χV hgrp⟩

/-- the model of the (H5) control: `chg L Z := 1` -/
def natModel (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) : Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => T * Z
  chg := fun _ _ => 1
  triv := fun ψ _ => (Matrix.of fun c b => ψ b c) * frameInv D χ ν
  ZXd := 1
  ZXa := 1
  ZBGtw := 1
  ZBG := zBG D χ ν

/-- **(D4, drop (H5))** the change of variables is not natural (`chg ≡ 1`), `T = 1` -/
theorem nat_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := natModel D χ ν
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  have hΦ := frameMat_mul_frameInv (D := D) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν
  refine ⟨rfl, rfl, fun _ _ => rfl, rfl, ?_, rfl, fun _ => ⟨?_, isRMat_one _⟩, ?_,
    calR_one_ne D χ φ ν f ι χV hgrp⟩
  · show (1 : Matrix C C F⟦X⟧) =
      (Matrix.of fun c b => (DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b) c) * frameInv D χ ν
    rw [ofDeltaPreEBG, hΦ]
  · show (1 : Matrix C C F⟦X⟧) = 1 * (frameMat D χ ν * frameInv D χ ν)
    rw [hΦ, Matrix.one_mul]
  · intro _ T₁ T₂ _ _ h
    have h' : T₁ * (frameMat D χ ν * frameInv D χ ν) = T₂ * (frameMat D χ ν * frameInv D χ ν) := h
    rwa [hΦ, Matrix.mul_one, Matrix.mul_one] at h'

/-- **(D4, drop (H6))** `Z_BG := Δ_pre⁻¹ Δ_T⁻¹`, so that `Z_BG^tw = Z_X = 1`, `T = 1` -/
theorem jk_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := matModel D χ ν 1 1 1
      (DeltaPreInv D ν⁻¹ * diagonal fun c => zSer φ ν (DeltaSer (f c)))
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  have hPinv : diagonal (dXg φ ν f) * (diagonal fun c => zSer φ ν (DeltaSer (f c))) = 1 := by
    rw [diagonal_mul_diagonal, ← diagonal_one]
    congr 1; funext c
    rw [dXg, ← map_mul, Dser_mul_DeltaSer, map_one]
  refine ⟨rfl, rfl, mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sEuInv ν⁻¹ ?_,
    mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹, mat_H7 D χ ν _ _ _ _ _, rfl,
    mat_H9 D χ ν _ _ _ _ _ _ rfl (isRMat_one _) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    calR_one_ne D χ φ ν f ι χV hgrp⟩
  rw [tsengOp_zero D φ ν f hgrp.age_one ν⁻¹, ← Matrix.mul_assoc, ← Matrix.mul_assoc,
    DeltaPre_comm, hPinv]

/-- **(D4, drop (H8))** `Z_X^anc := 1`, `Z_X^desc` regular, `T = 1` -/
theorem da_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := matModel D χ ν (zTw D χ φ ν f sEuInv) 1 (zTw D χ φ ν f sEuInv) (zBG D χ ν)
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  exact ⟨rfl, rfl, mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sEuInv ν⁻¹ rfl,
    mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹, rfl, mat_H7 D χ ν _ _ _ _ _,
    mat_H9 D χ ν _ _ _ _ _ _ rfl (isRMat_one _) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    calR_one_ne D χ φ ν f ι χV hgrp⟩

/-- **(D4, drop (H9))** the regular model with `T = 1` -/
theorem gt_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := regModel D χ φ ν f sEuInv
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  exact ⟨rfl, rfl, mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sEuInv ν⁻¹ rfl,
    mat_H5 D χ ν _ _ _ _ φ f _ sEuInv ν⁻¹, rfl, mat_H7 D χ ν _ _ _ _ _, rfl,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    calR_one_ne D χ φ ν f ι χV hgrp⟩

/-- the one-point model (every equation between potentials holds) -/
def unitModel : Model.{0} C I F⟦X⟧ where
  Pot := Unit
  act := fun _ _ => ()
  chg := fun _ _ => ()
  triv := fun _ _ => ()
  ZXd := ()
  ZXa := ()
  ZBGtw := ()
  ZBG := ()

/-- **(D4, drop (H10))** in the one-point model, with `T = 1`, every other hypothesis holds -/
theorem uniq_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M : Model C I F⟦X⟧ := unitModel
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  exact ⟨rfl, rfl, fun _ _ => rfl, fun _ _ _ => rfl, rfl, rfl, rfl, fun _ => ⟨rfl, isRMat_one _⟩,
    calR_one_ne D χ φ ν f ι χV hgrp⟩

/-! ### Perturbation controls -/

/-- a three-point function that differs from `ν⁻² N/|G|` at ONE triple `(k₀, k₀, k₀)` of twisted
classes (rank-one obstruction bundle) and agrees with it on the pairing slice -/
def c3Bad1 (D : ClassData G C) (ν : Fˣ) (k₀ : C) (i j k : C) : F :=
  c3Class D ν i j k + if i = k₀ ∧ j = k₀ ∧ k = k₀ then 1 else 0

theorem C_ite (P : Prop) [Decidable P] (a b : F) :
    PowerSeries.C (if P then a else b) = if P then PowerSeries.C a else PowerSeries.C b := by
  split_ifs <;> rfl

theorem tri_c3Bad1 (D : ClassData G C) (ν : Fˣ) (k₀ : C) (x y : C → F⟦X⟧) (k : C) :
    tri (c3Bad1 D ν k₀) x y k = tri (c3Class D ν) x y k + if k = k₀ then x k₀ * y k₀ else 0 := by
  have hsplit : tri (c3Bad1 D ν k₀) x y k = tri (c3Class D ν) x y k +
      ∑ i, ∑ j, x i * y j * PowerSeries.C (if i = k₀ ∧ j = k₀ ∧ k = k₀ then (1 : F) else 0) := by
    simp only [tri, c3Bad1, map_add, mul_add, Finset.sum_add_distrib]
  rw [hsplit]
  congr 1
  simp only [C_ite, map_one, map_zero, ite_and, mul_ite, mul_one, mul_zero, Finset.sum_ite_irrel,
    Finset.sum_const_zero, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

/-- the changed three-point function has no normalised idempotent frame `(f̃, ν|G|/dim b)` -/
theorem not_frameX_c3Bad1 (D : ClassData G C) {χ : I → G → K} (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hconv : Conv χ) (hd : ∀ b, χ b 1 ≠ 0)
    (ν : Fˣ) (k₀ : C) (hk₀ : k₀ ≠ D.classOf 1) (b₀ : I) (hb₀ : χ b₀ (D.rep k₀)⁻¹ ≠ 0) :
    ¬ FrameX D χ ν (c3Bad1 D ν k₀) := by
  intro h
  have h2 := h.2 b₀ b₀ k₀
  have hgood := (ftil_isNormIdemFrame D hχ hG h1 hconv hd ν).2 b₀ b₀ k₀
  rw [tri_c3Bad1, tri_c3Bad1, ite_eq_left rfl, ite_eq_left rfl, ite_eq_right (Ne.symm hk₀), add_zero] at h2
  rw [ite_eq_left rfl] at hgood
  have hsq : ftil D χ (nuA ν) b₀ k₀ * ftil D χ (nuA ν) b₀ k₀ = 0 := by
    linear_combination h2 - hgood
  have hne : ftil D χ (nuA ν) b₀ k₀ ≠ 0 := by
    intro h0
    have h0' := congrArg PowerSeries.constantCoeff h0
    simp only [ftil, nuA_coe, PowerSeries.algebraMap_apply, map_mul, constantCoeff_C,
      map_zero] at h0'
    exact mul_ne_zero (Units.ne_zero ν) ((map_ne_zero (algebraMap K F)).mpr hb₀) h0'
  exact hne (mul_self_eq_zero.mp hsq)

/-- **(D4, perturb (H2) at ONE twisted triple)** the three-point content of the obstruction count
carries weight: with `c3X := c3Bad1` (the pairing unchanged) every other hypothesis holds in the
one-point model with `T = 1`, and the conclusion fails -/
theorem ob3_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (k₀ : C) (hk₀ : k₀ ≠ D.classOf 1)
    (b₀ : I) (hb₀ : χ b₀ (D.rep k₀)⁻¹ ≠ 0) :
    let M : Model C I F⟦X⟧ := unitModel
    c3Bad1 D ν k₀ ≠ c3Class D ν ∧
    (∀ a e, c3Bad1 D ν k₀ a e (D.classOf 1) = c3Class D ν a e (D.classOf 1)) ∧
    H1_loc M ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧ H5_nat D φ ν f M (c3Bad1 D ν k₀) sEuInv ν⁻¹ ∧
    H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧ H8_da M ∧
    H9_gt D χ ν M (c3Bad1 D ν k₀) 1 ∧ H10_uniq D χ ν M (c3Bad1 D ν k₀) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  refine ⟨fun h => ?_, fun a e => ?_, rfl, fun _ _ => rfl, fun _ _ _ => rfl, rfl, rfl, rfl,
    fun _ => ⟨rfl, isRMat_one _⟩,
    fun hF => absurd hF (not_frameX_c3Bad1 D hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.conv
      hgrp.dims_ne ν k₀ hk₀ b₀ hb₀),
    calR_one_ne D χ φ ν f ι χV hgrp⟩
  · have h' := congrFun (congrFun (congrFun h k₀) k₀) k₀
    simp [c3Bad1] at h'
  · simp [c3Bad1, Ne.symm hk₀]

theorem eBG_ne_ftil (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (hν : (ν : F) ≠ 1)
    (b₀ : I) (hb₀ : χ b₀ 1 ≠ 0) : eBG D χ ν ≠ ftil D χ (nuA ν) := by
  intro h
  have hr : D.rep (D.classOf 1) = 1 := isConj_one_left.mp (D.isConj_rep_classOf 1)
  have h1 := congrFun (congrFun h b₀) (D.classOf 1)
  simp only [eBG, ftil, paperAge, ↓reduceIte, zpow_zero, Units.val_one, one_mul, nuA_coe, hr,
    inv_one, PowerSeries.algebraMap_apply] at h1
  rw [← map_mul] at h1
  have h2 := congrArg PowerSeries.constantCoeff h1
  rw [constantCoeff_C, constantCoeff_C] at h2
  have hχ0 : algebraMap K F (χ b₀ 1) ≠ 0 := (map_ne_zero (algebraMap K F)).mpr hb₀
  exact hν (mul_right_cancel₀ hχ0 (by rw [one_mul]; exact h2.symm))

/-- with `e^{s₀} = ν` (the sign `s₀ = +log ν`) the frame of `BG` is NOT carried to `(f̃_b)` -/
theorem DeltaPre_eBG_wrong_sign (D : ClassData G C) (χ : I → G → K) (ν : Fˣ)
    (hν : (ν : F) ^ 2 ≠ 1) (b : I) (hd : χ b 1 ≠ 0) :
    DeltaPre D ν *ᵥ eBG D χ ν b ≠ ftil D χ (nuA ν) b := by
  intro h
  have hr : D.rep (D.classOf 1) = 1 := isConj_one_left.mp (D.isConj_rep_classOf 1)
  have h1 := congrFun h (D.classOf 1)
  rw [DeltaPre, mulVec_diagonal] at h1
  simp only [eBG, ftil, paperAge, ↓reduceIte, zpow_zero, Units.val_one, one_mul, nuA_coe, hr,
    inv_one, PowerSeries.algebraMap_apply] at h1
  rw [← map_mul, ← map_mul] at h1
  have h2 := congrArg PowerSeries.constantCoeff h1
  rw [constantCoeff_C, constantCoeff_C] at h2
  have hχ0 : algebraMap K F (χ b 1) ≠ 0 := (map_ne_zero (algebraMap K F)).mpr hd
  have h3 : ((ν⁻¹ : Fˣ) : F) = ν := mul_right_cancel₀ hχ0 h2
  apply hν
  calc (ν : F) ^ 2 = ν * ν := sq _
    _ = ν * ((ν⁻¹ : Fˣ) : F) := by rw [h3]
    _ = 1 := Units.mul_inv ν

open Classical in
/-- the model of the `e^{s₀}` control (the critic's `h4Model`): `chg` the identity, `act` left
multiplication, `triv ψ n = 1` if `ψ = f̃` and `P⁻¹ = diag(Δ_c)` otherwise -/
def h4Model (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) :
    Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => T * Z
  chg := fun _ Z => Z
  triv := fun ψ _ => if ψ = ftil D χ (nuA ν) then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c))
  ZXd := 1
  ZXa := 1
  ZBGtw := 1
  ZBG := diagonal fun c => zSer φ ν (DeltaSer (f c))

open Classical in
/-- **(D4, perturb `e^{s₀}`)** with `e^{s₀} = ν` (`s₀ = +log ν`) in (H3), (H5), (H7), every hypothesis
holds in `h4Model` with `T = 1`, and the conclusion fails (the critic's `s0_needed_linear`) -/
theorem s0_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (hν1 : (ν : F) ≠ 1)
    (hν2 : (ν : F) ^ 2 ≠ 1) (b₀ : I) :
    let M := h4Model D χ φ ν f
    ν ≠ ν⁻¹ ∧ H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  have hf01 := hgrp.hf01
  have hne : eBG D χ ν ≠ ftil D χ (nuA ν) := eBG_ne_ftil D χ ν hν1 b₀ (hgrp.dims_ne b₀)
  have hne' : (fun b => DeltaPre D ν *ᵥ eBG D χ ν b) ≠ ftil D χ (nuA ν) := fun h =>
    DeltaPre_eBG_wrong_sign D χ ν hν2 b₀ (hgrp.dims_ne b₀) (congrFun h b₀)
  have hPinv : diagonal (dXg φ ν f) * (diagonal fun c => zSer φ ν (DeltaSer (f c))) = 1 := by
    rw [diagonal_mul_diagonal, ← diagonal_one]
    congr 1; funext c
    rw [dXg, ← map_mul, Dser_mul_DeltaSer, map_one]
  refine ⟨fun h => hν2 ?_, rfl, rfl, ?_, ?_, ?_, ?_, rfl, ?_, ?_, calR_one_ne D χ φ ν f ι χV hgrp⟩
  · calc (ν : F) ^ 2 = ν * ν := sq _
      _ = ν * ((ν⁻¹ : Fˣ) : F) := by rw [← h]
      _ = 1 := Units.mul_inv ν
  · intro q hq
    rw [(isZ0Exp_iff D f hf01 q).mp hq]
    show (1 : Matrix C C F⟦X⟧) =
      tsengOp D φ ν f sEuInv ν 0 * diagonal fun c => zSer φ ν (DeltaSer (f c))
    rw [tsengOp_zero D φ ν f hgrp.age_one ν, hPinv]
  · intro _ q hq
    rw [(isZ0Exp_iff D f hf01 q).mp hq]
    show tsengOp D φ ν f sEuInv ν 0 * (diagonal fun c => zSer φ ν (DeltaSer (f c))) =
      DeltaPre D ν * tsengOp D φ ν f sEuInv ν 0 * DeltaPreInv D ν *
        (diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [tsengOp_zero D φ ν f hgrp.age_one ν, DeltaPre_comm]
  · show (diagonal fun c => zSer φ ν (DeltaSer (f c))) =
      (if eBG D χ ν = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
        else diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [ite_eq_right hne]
  · show (if eBG D χ ν = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
        else diagonal fun c => zSer φ ν (DeltaSer (f c))) =
      (if (fun b => DeltaPre D ν *ᵥ eBG D χ ν b) = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
        else diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [ite_eq_right hne, ite_eq_right hne']
  · intro _
    refine ⟨?_, isRMat_one _⟩
    show (1 : Matrix C C F⟦X⟧) = 1 * (if ftil D χ (nuA ν) = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
      else diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [ite_eq_left rfl, Matrix.one_mul]
  · intro _ T₁ T₂ _ _ h
    have h' : T₁ * (if ftil D χ (nuA ν) = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
          else diagonal fun c => zSer φ ν (DeltaSer (f c))) =
        T₂ * (if ftil D χ (nuA ν) = ftil D χ (nuA ν) then (1 : Matrix C C F⟦X⟧)
          else diagonal fun c => zSer φ ν (DeltaSer (f c))) := h
    rwa [ite_eq_left rfl, Matrix.mul_one, Matrix.mul_one] at h'

/-- `Δ_c(z/ν) ≠ D_X|_c(z/ν)` on the untwisted sector (`z¹`: `+ν⁻¹/6` against `-ν⁻¹/6`) -/
theorem DeltaSer_ne_dXg (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (hf0 : f (D.classOf 1) = 0) : (fun c => zSer φ ν (DeltaSer (f c))) ≠ dXg φ ν f := by
  intro h
  have h1 := congrArg (coeff 1) (congrFun h (D.classOf 1))
  simp only [dXg, coeff_zSer, hf0, pow_one] at h1
  have hD : coeff 1 (Dser 0) = -(1 / 6 : ℚ) := by
    have hD := congrArg (fun l => l[1]?) (Dser_coeffs6_l 0)
    simp only [coeffList_six, List.getElem?_cons_succ, List.getElem?_cons_zero] at hD
    rw [Option.some.inj hD, coeff_closedLog_one]; norm_num
  have hDe : coeff 1 (DeltaSer 0) = (1 / 6 : ℚ) := by
    rw [DeltaSer, coeff_one_expS _ (constantCoeff_closedLog 0), coeff_closedLog_one]; norm_num
  rw [hD, hDe] at h1
  have h2 := mul_left_cancel₀ (Units.ne_zero ν⁻¹) h1
  have h3 := φ.injective h2
  norm_num at h3

/-- **(D4, perturb the sign of `s_k`: `Δ` for `Δ⁻¹`, C2/C3)** with the draft's `s_k = (k-1)!/ν^k` in
(H3), (H5), every hypothesis holds in the regular model with `T = diag(Δ_c)` (an R-matrix), and the
conclusion fails: the chain then gives `R(Δ)`, not `R(D_X)` -/
theorem sign_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := regModel D χ φ ν f sDraft
    let T : Matrix C C F⟦X⟧ := diagonal fun c => zSer φ ν (DeltaSer (f c))
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sDraft ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sDraft ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normX χ ν) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) T ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν T ≠ Rop D χ (dXg φ ν f) := by
  intro M T
  have hR : IsRMat (gramOf D (c3Class D ν)) T := by
    rw [gramOf_c3Class (K := K) D ν]
    refine isRMat_diagonal D ν _ (fun c => ?_) (fun c => ?_) (fun c => by simp only [hgrp.age_inv])
    · simp only [constantCoeff_zSer, constantCoeff_DeltaSer, map_one]
    · simp only [evalNeg_zSer, evalNeg_DeltaSer]
      rw [← map_mul, Dser_mul_DeltaSer, map_one]
  refine ⟨rfl, rfl, mat_H3 D χ ν _ _ _ _ φ f hgrp.hf01 sDraft ν⁻¹ rfl,
    mat_H5 D χ ν _ _ _ _ φ f _ sDraft ν⁻¹, rfl, mat_H7 D χ ν _ _ _ _ _, rfl,
    mat_H9 D χ ν _ _ _ _ _ _
      (zTw_eq D χ φ ν f hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq sDraft _
        (tsengOp_sDraft_zero D φ ν f hgrp.age_one ν⁻¹))
      hR hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq,
    mat_H10 D χ ν _ _ _ _ _ hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq, ?_⟩
  rw [calR_diagonal hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν]
  intro h
  exact DeltaSer_ne_dXg D φ ν f hgrp.age_one
    (Rop_injective hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν h)

/-- `|G|/dim b ≠ ν|G|/dim b` when `ν ≠ 1` -/
theorem normBG_ne_normX (χ : I → G → K) (ν : Fˣ) (hν1 : (ν : F) ≠ 1)
    (hG : (Fintype.card G : K) ≠ 0) (b₀ : I) (hd : χ b₀ 1 ≠ 0) : normBG (F := F) χ ≠ normX χ ν := by
  intro h
  have h0 := congrArg PowerSeries.constantCoeff (congrFun h b₀)
  simp only [normX, normBG, PowerSeries.algebraMap_apply, map_mul, constantCoeff_C] at h0
  have hne : algebraMap K F ((Fintype.card G : K) / χ b₀ 1) ≠ 0 :=
    (map_ne_zero _).mpr (div_ne_zero hG hd)
  apply hν1
  have h2 : (1 - (ν : F)) * algebraMap K F ((Fintype.card G : K) / χ b₀ 1) = 0 := by
    linear_combination h0
  have h3 := (mul_eq_zero.mp h2).resolve_right hne
  linear_combination -h3

open Classical in
/-- the model of the (H7) controls: `triv ψ n = Φ_ψ Φ⁻¹ W(n)`, `W(n) = 1` for `n = ν|G|/dim b`, and
`P⁻¹` otherwise -/
def normModel (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) :
    Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => T * Z
  chg := fun L Z => L * Z
  triv := fun ψ n => (Matrix.of fun c b => ψ b c) * frameInv D χ ν *
    (if n = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))
  ZXd := 1
  ZXa := 1
  ZBGtw := 1
  ZBG := zBG D χ ν * diagonal fun c => zSer φ ν (DeltaSer (f c))

open Classical in
/-- **(D4, drop (H7), and perturb its norm)** in `normModel` with `T = 1`, every hypothesis other than
(H7) holds, (H7) holds with the norm `|G|/dim b` of `BG` (the `ν` of the dilaton step dropped), and
the conclusion fails: the norms of the trivial theories carry weight -/
theorem dil_needed (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (hν1 : (ν : F) ≠ 1) (b₀ : I) :
    let M := normModel D χ φ ν f
    H1_loc M ∧ H2_ob D ν (c3Class D ν) ∧ H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧ H6_jk D χ ν M ∧ H7_dil D χ ν M ν⁻¹ (normBG χ) ∧
    H8_da M ∧ H9_gt D χ ν M (c3Class D ν) 1 ∧ H10_uniq D χ ν M (c3Class D ν) ∧
    calR D χ ν 1 ≠ Rop D χ (dXg φ ν f) := by
  intro M
  have hΦ := frameMat_mul_frameInv (D := D) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν
  have hnorm : normBG (F := F) χ ≠ normX χ ν :=
    normBG_ne_normX χ ν hν1 hgrp.card_ne b₀ (hgrp.dims_ne b₀)
  have hPinv : diagonal (dXg φ ν f) * (diagonal fun c => zSer φ ν (DeltaSer (f c))) = 1 := by
    rw [diagonal_mul_diagonal, ← diagonal_one]
    congr 1; funext c
    rw [dXg, ← map_mul, Dser_mul_DeltaSer, map_one]
  refine ⟨rfl, rfl, ?_, ?_, ?_, ?_, rfl, fun _ => ⟨?_, isRMat_one _⟩, ?_,
    calR_one_ne D χ φ ν f ι χV hgrp⟩
  · intro q hq
    rw [(isZ0Exp_iff D f hgrp.hf01 q).mp hq]
    show (1 : Matrix C C F⟦X⟧) = DeltaPre D ν⁻¹ * (tsengOp D φ ν f sEuInv ν⁻¹ 0 *
      (zBG D χ ν * diagonal fun c => zSer φ ν (DeltaSer (f c))))
    rw [tsengOp_zero D φ ν f hgrp.age_one ν⁻¹, zBG, DeltaPre_mul_diagonal_assoc, Matrix.mul_assoc,
      DeltaPre_mul_EBG_assoc, frameMat_mul_frameInv_assoc hgrp.classFn hgrp.card_ne hgrp.firstOrth
      hgrp.card_eq, hPinv]
  · intro _ q _
    show DeltaPre D ν⁻¹ * (tsengOp D φ ν f sEuInv ν⁻¹ q *
        (zBG D χ ν * diagonal fun c => zSer φ ν (DeltaSer (f c)))) =
      DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ q * DeltaPreInv D ν⁻¹ *
        (DeltaPre D ν⁻¹ * (zBG D χ ν * diagonal fun c => zSer φ ν (DeltaSer (f c))))
    rw [Matrix.mul_assoc (DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ q),
      ← Matrix.mul_assoc (DeltaPreInv D ν⁻¹), DeltaPreInv_mul_DeltaPre, Matrix.one_mul,
      Matrix.mul_assoc]
  · show zBG D χ ν * (diagonal fun c => zSer φ ν (DeltaSer (f c))) =
      (Matrix.of fun c b => eBG D χ ν b c) * frameInv D χ ν *
        (if normBG χ = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [ite_eq_right hnorm]
    rfl
  · show DeltaPre D ν⁻¹ * ((Matrix.of fun c b => eBG D χ ν b c) * frameInv D χ ν *
        (if normBG χ = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))) =
      (Matrix.of fun c b => (DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b) c) * frameInv D χ ν *
        (if normBG χ = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))
    rw [ofDeltaPreEBG, Matrix.mul_assoc, DeltaPre_mul_EBG_assoc, Matrix.mul_assoc]
  · show (1 : Matrix C C F⟦X⟧) = 1 * (frameMat D χ ν * frameInv D χ ν *
      (if normX χ ν = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c))))
    rw [ite_eq_left rfl, hΦ, Matrix.mul_one, Matrix.one_mul]
  · intro _ T₁ T₂ _ _ h
    have h' : T₁ * (frameMat D χ ν * frameInv D χ ν *
          (if normX χ ν = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))) =
        T₂ * (frameMat D χ ν * frameInv D χ ν *
          (if normX χ ν = normX χ ν then 1 else diagonal fun c => zSer φ ν (DeltaSer (f c)))) := h
    rwa [ite_eq_left rfl, hΦ, Matrix.mul_one, Matrix.mul_one, Matrix.mul_one] at h'

/-! ### Fidelity controls: no premise inside a named hypothesis can be deleted

One control for every premise inside a named hypothesis: (H3) `IsZ0Exp`; (H5) the isometry and
`IsZ0Exp`; (H9) `FrameX`; (H10) `FrameX`, `IsRMat T₁`, `IsRMat T₂`. In an explicit model the named
hypothesis holds, and its form without that one premise (the definition with the premise deleted, written
out in the statement, not through the definition) is false. Deleting the premise from the definition,
which would make the hypothesis stronger than its citation, turns the control into `P ∧ ¬ P`, so the
build fails at the control's proof. Each proof proves the named hypothesis directly from its premises (not
through `mat_H3` ... `mat_H10`). The forms of (H10) without `IsRMat T₁` and without `IsRMat T₂` are
equivalent (exchange `T₁` and `T₂`), so each of these two deletions breaks both `fid_H10_isRMat1` and
`fid_H10_isRMat2`. The premise `IsZ0Exp` carries weight only when `e^{s₀} ≠ 1`, hence the side condition
`ν ≠ 1` of `fid_H3_isZ0Exp` and `fid_H5_isZ0Exp` (it holds at `F = K(ν)`, `ν = X`: `nuX_side`). -/

/-- the zero matrix is not an R-matrix (`T(0) = 1` fails at the identity class; ported from the stage-7
attack) -/
theorem not_isRMat_zero (D : ClassData G C) (gr : Matrix C C F⟦X⟧) : ¬ IsRMat gr 0 := by
  intro h
  have h1 := congrFun (congrFun h.1 (D.classOf 1)) (D.classOf 1)
  simp at h1

/-- `diag(D_X) ≠ 1` (through `calR`: `one_ne_Rop_dXg`) -/
theorem diagonal_dXg_ne_one (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    diagonal (dXg φ ν f) ≠ (1 : Matrix C C F⟦X⟧) := by
  intro h
  apply one_ne_Rop_dXg D χ φ ν f hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq hgrp.age_one
  rw [← calR_diagonal hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν, h,
    calR_one hgrp.classFn hgrp.card_ne hgrp.firstOrth ν]

/-- `Δ_pre ≠ 1` at `e^{s₀} = ν⁻¹` when `ν ≠ 1` (its entry on the identity sector is `ν`) -/
theorem DeltaPre_ne_one (D : ClassData G C) (ν : Fˣ) (hν1 : (ν : F) ≠ 1) :
    DeltaPre D ν⁻¹ ≠ (1 : Matrix C C F⟦X⟧) := by
  intro h
  have h1 := congrArg PowerSeries.constantCoeff (congrFun (congrFun h (D.classOf 1)) (D.classOf 1))
  simp only [DeltaPre, diagonal_apply_eq, ↓reduceIte, inv_inv, Matrix.one_apply_eq, constantCoeff_C,
    map_one] at h1
  exact hν1 h1

/-- Tseng's operator at `e^{s₀} = ν⁻¹` sees the `z⁰` exponent when `ν ≠ 1`: the exponent `1` on every
sector gives another operator than the exponent `0` -/
theorem tsengOp_one_ne_zero (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (hf0 : f (D.classOf 1) = 0) (hν1 : (ν : F) ≠ 1) :
    tsengOp D φ ν f sEuInv ν⁻¹ (fun _ => 1) ≠ tsengOp D φ ν f sEuInv ν⁻¹ 0 := by
  intro h
  have h1 := congrArg PowerSeries.constantCoeff (congrFun (congrFun h (D.classOf 1)) (D.classOf 1))
  simp only [tsengOp, diagonal_apply_eq, tsengDelta_linesOf D φ ν f hf0, map_mul, constantCoeff_C,
    constantCoeff_dXg, mul_one, Pi.zero_apply, zpow_one, zpow_zero, Units.val_one] at h1
  apply hν1
  rw [Units.val_inv_eq_inv_val] at h1
  exact inv_eq_one.mp h1

/-- **(fidelity, (H3), the premise `IsZ0Exp`)** in the regular model, (H3) holds at `s = sEuInv`,
`e^{s₀} = ν⁻¹`, and its form without the premise `IsZ0Exp D f q` is false when `ν ≠ 1` (the `z⁰`
exponent `1` on every sector) -/
theorem fid_H3_isZ0Exp (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (hν1 : (ν : F) ≠ 1) :
    let M := regModel D χ φ ν f sEuInv
    H3_tseng D φ ν f M sEuInv ν⁻¹ ∧
      ¬ ∀ q : C → ℤ,
        M.ZBGtw = M.chg (DeltaPre D ν⁻¹) (M.act (tsengOp D φ ν f sEuInv ν⁻¹ q) M.ZBG) := by
  intro M
  have hΦ := frameMat_mul_frameInv (D := D) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν
  have hop : ∀ q : C → ℤ,
      M.chg (DeltaPre D ν⁻¹) (M.act (tsengOp D φ ν f sEuInv ν⁻¹ q) M.ZBG) =
        tsengOp D φ ν f sEuInv ν⁻¹ q := fun q => by
    show DeltaPre D ν⁻¹ * (tsengOp D φ ν f sEuInv ν⁻¹ q * zBG D χ ν) = tsengOp D φ ν f sEuInv ν⁻¹ q
    rw [tsengOp, zBG, DeltaPre_mul_diagonal_assoc, DeltaPre_mul_EBG_assoc, hΦ, Matrix.mul_one]
  refine ⟨fun q hq => ?_, fun h => ?_⟩
  · rw [(isZ0Exp_iff D f hgrp.hf01 q).mp hq]
    rfl
  · have h1 := h (fun _ => 1)
    have h0 : M.ZBGtw = tsengOp D φ ν f sEuInv ν⁻¹ 0 := hop 0
    rw [hop, h0] at h1
    exact tsengOp_one_ne_zero D φ ν f hgrp.age_one hν1 h1.symm

/-- **(fidelity, (H5), the isometry premise)** in `natModel` (where `chg` is not natural), with the
three-point function `0`, so that `Δ_pre` is not an isometry onto `η_X`: (H5) holds, and its form without
the isometry premise is false (at the exponent `q = 0` it would give `diag(D_X) = 1`) -/
theorem fid_H5_isometry (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) :
    let M := natModel D χ ν
    let c3X : C → C → C → F := fun _ _ _ => 0
    H5_nat D φ ν f M c3X sEuInv ν⁻¹ ∧
      ¬ ∀ q : C → ℤ, IsZ0Exp D f q →
        M.chg (DeltaPre D ν⁻¹) (M.act (tsengOp D φ ν f sEuInv ν⁻¹ q) M.ZBG) =
          M.act (DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ q * DeltaPreInv D ν⁻¹)
            (M.chg (DeltaPre D ν⁻¹) M.ZBG) := by
  intro M c3X
  have hiso : ¬ ((DeltaPre D ν⁻¹)ᵀ * gramOf D c3X * DeltaPre D ν⁻¹ = gramBG D ν) := by
    intro h
    have hg : gramOf D c3X = 0 := by
      ext a e
      simp [gramOf, c3X]
    rw [hg, Matrix.mul_zero, Matrix.zero_mul] at h
    have hr1 : D.rep (D.classOf 1) = 1 := isConj_one_left.mp (D.isConj_rep_classOf 1)
    have hc : IsConj (D.rep (D.classOf 1)) (D.rep (D.classOf 1))⁻¹ := by rw [hr1, inv_one]
    have hN : tripleCount D (D.classOf 1) (D.classOf 1) (D.classOf 1) = D.classSize (D.classOf 1) := by
      rw [tripleCount_one, ite_eq_left hc]
    have hx : ((tripleCount D (D.classOf 1) (D.classOf 1) (D.classOf 1) : F) /
        (Fintype.card G : F)) ≠ 0 := by
      rw [hN, ← map_natCast (algebraMap K F), ← map_natCast (algebraMap K F), ← map_div₀]
      exact (map_ne_zero _).mpr (div_ne_zero (classSize_ne_zero_of_card hgrp.card_ne _) hgrp.card_ne)
    have h11 := congrArg PowerSeries.constantCoeff (congrFun (congrFun h (D.classOf 1)) (D.classOf 1))
    simp only [Matrix.zero_apply, gramBG, Matrix.of_apply, ↓reduceIte, one_mul, map_zero,
      constantCoeff_C] at h11
    exact hx h11.symm
  refine ⟨fun h => absurd h hiso, fun h => ?_⟩
  have h0 := h 0 ((isZ0Exp_iff D f hgrp.hf01 0).mpr rfl)
  change (1 : Matrix C C F⟦X⟧) =
    DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ 0 * DeltaPreInv D ν⁻¹ * 1 at h0
  rw [tsengOp_zero D φ ν f hgrp.age_one ν⁻¹, DeltaPre_comm, Matrix.mul_one] at h0
  exact diagonal_dXg_ne_one D χ φ ν f ι χV hgrp h0.symm

open Classical in
/-- the model of the fidelity control of the premise `IsZ0Exp` of (H5): `chg L Z = L Z`, and
`act T Z = T Z` if `T` is Tseng's operator at `e^{s₀} = ν⁻¹` with the `z⁰` exponent `0`, `1` otherwise -/
def z0Model (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) : Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => if T = tsengOp D φ ν f sEuInv ν⁻¹ 0 then T * Z else 1
  chg := fun L Z => L * Z
  triv := fun _ _ => 1
  ZXd := 1
  ZXa := 1
  ZBGtw := 1
  ZBG := 1

open Classical in
/-- **(fidelity, (H5), the premise `IsZ0Exp`)** in `z0Model`, (H5) holds at `c3X = ν⁻² N/|G|`,
`s = sEuInv`, `e^{s₀} = ν⁻¹` (where `Δ_pre` is an isometry, `DeltaPre_isometry`), and its form without the
premise `IsZ0Exp D f q` is false when `ν ≠ 1` (the `z⁰` exponent `1` on every sector) -/
theorem fid_H5_isZ0Exp (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (hν1 : (ν : F) ≠ 1) :
    let M : Model C I F⟦X⟧ := z0Model D φ ν f
    H5_nat D φ ν f M (c3Class D ν) sEuInv ν⁻¹ ∧
      ¬ ((DeltaPre D ν⁻¹)ᵀ * gramOf D (c3Class D ν) * DeltaPre D ν⁻¹ = gramBG D ν →
        ∀ q : C → ℤ,
          M.chg (DeltaPre D ν⁻¹) (M.act (tsengOp D φ ν f sEuInv ν⁻¹ q) M.ZBG) =
            M.act (DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ q * DeltaPreInv D ν⁻¹)
              (M.chg (DeltaPre D ν⁻¹) M.ZBG)) := by
  intro M
  have hc : ∀ q : C → ℤ, DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ q * DeltaPreInv D ν⁻¹ =
      tsengOp D φ ν f sEuInv ν⁻¹ q := fun q => by
    rw [tsengOp, DeltaPre_comm]
  refine ⟨fun _ q hq => ?_, fun h => ?_⟩
  · rw [(isZ0Exp_iff D f hgrp.hf01 q).mp hq]
    show DeltaPre D ν⁻¹ * (if tsengOp D φ ν f sEuInv ν⁻¹ 0 = tsengOp D φ ν f sEuInv ν⁻¹ 0 then
        tsengOp D φ ν f sEuInv ν⁻¹ 0 * 1 else 1) =
      (if DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ 0 * DeltaPreInv D ν⁻¹ =
          tsengOp D φ ν f sEuInv ν⁻¹ 0 then
        DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ 0 * DeltaPreInv D ν⁻¹ * (DeltaPre D ν⁻¹ * 1)
        else 1)
    rw [ite_eq_left rfl, hc, ite_eq_left rfl, tsengOp_zero D φ ν f hgrp.age_one ν⁻¹]
    exact DeltaPre_mul_diagonal_assoc D ν⁻¹ _ 1
  · have h1 := h (DeltaPre_isometry D ν) (fun _ => 1)
    have hne := tsengOp_one_ne_zero D φ ν f hgrp.age_one hν1
    change DeltaPre D ν⁻¹ * (if tsengOp D φ ν f sEuInv ν⁻¹ (fun _ => 1) =
        tsengOp D φ ν f sEuInv ν⁻¹ 0 then tsengOp D φ ν f sEuInv ν⁻¹ (fun _ => 1) * 1 else 1) =
      (if DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ (fun _ => 1) * DeltaPreInv D ν⁻¹ =
          tsengOp D φ ν f sEuInv ν⁻¹ 0 then
        DeltaPre D ν⁻¹ * tsengOp D φ ν f sEuInv ν⁻¹ (fun _ => 1) * DeltaPreInv D ν⁻¹ *
          (DeltaPre D ν⁻¹ * 1) else 1) at h1
    rw [ite_eq_right hne, hc, ite_eq_right hne, Matrix.mul_one] at h1
    exact DeltaPre_ne_one D ν hν1 h1

/-- **(fidelity, (H9), the premise `FrameX`)** with `c3X = c3Bad1` (`FrameX` false: `not_frameX_c3Bad1`)
and `T = 0`, (H9) holds in the one-point model, while its form without `FrameX` (`Z_X^anc = T̂ Z_I` and
`T` an R-matrix) is false (ported from `fid_H9_premise` of the stage-7 attack) -/
theorem fid_H9_frameX (D : ClassData G C) {χ : I → G → K} (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hconv : Conv χ) (hd : ∀ b, χ b 1 ≠ 0)
    (ν : Fˣ) (k₀ : C) (hk₀ : k₀ ≠ D.classOf 1) (b₀ : I) (hb₀ : χ b₀ (D.rep k₀)⁻¹ ≠ 0) :
    let M : Model C I F⟦X⟧ := unitModel
    H9_gt D χ ν M (c3Bad1 D ν k₀) 0 ∧
      ¬ (M.ZXa = M.act 0 (ZI M D χ ν) ∧ IsRMat (gramOf D (c3Bad1 D ν k₀)) 0) := by
  intro M
  exact ⟨fun hF => absurd hF (not_frameX_c3Bad1 D hχ hG h1 hconv hd ν k₀ hk₀ b₀ hb₀),
    fun h => not_isRMat_zero D _ h.2⟩

/-- **(fidelity, (H10), the premise `FrameX`)** with `c3X = c3Bad1` (`FrameX` false), (H10) holds in the
one-point model, while its form without `FrameX` is false: `1` and `diag(D_X)` are two different
R-matrices for the pairing of `c3Bad1` (the pairing slice of `c3Class`) -/
theorem fid_H10_frameX (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (k₀ : C) (hk₀ : k₀ ≠ D.classOf 1)
    (b₀ : I) (hb₀ : χ b₀ (D.rep k₀)⁻¹ ≠ 0) :
    let M : Model C I F⟦X⟧ := unitModel
    H10_uniq D χ ν M (c3Bad1 D ν k₀) ∧
      ¬ ∀ T₁ T₂ : Matrix C C F⟦X⟧, IsRMat (gramOf D (c3Bad1 D ν k₀)) T₁ →
        IsRMat (gramOf D (c3Bad1 D ν k₀)) T₂ → M.act T₁ (ZI M D χ ν) = M.act T₂ (ZI M D χ ν) →
          T₁ = T₂ := by
  intro M
  have hgr : gramOf D (c3Bad1 D ν k₀) = gramBar K D ν := by
    rw [← gramOf_c3Class (K := K) D ν]
    ext a e
    simp [gramOf, c3Bad1, Ne.symm hk₀]
  refine ⟨fun hF => absurd hF (not_frameX_c3Bad1 D hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.conv
      hgrp.dims_ne ν k₀ hk₀ b₀ hb₀), fun h => ?_⟩
  have hP : IsRMat (gramOf D (c3Bad1 D ν k₀)) (diagonal (dXg φ ν f)) := by
    rw [hgr]
    exact isRMat_diag_dXg D φ ν f hgrp.age_inv
  exact diagonal_dXg_ne_one D χ φ ν f ι χV hgrp (h _ _ hP (isRMat_one _) rfl)

open Classical in
/-- a matrix model whose `act` sees only the R-matrices for `gr` (ported from the stage-7 attack) -/
def rModel (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (gr : Matrix C C F⟦X⟧) : Model C I F⟦X⟧ where
  Pot := Matrix C C F⟦X⟧
  act := fun T Z => if IsRMat gr T then T * Z else Z
  chg := fun L Z => L * Z
  triv := fun ψ _ => (Matrix.of fun c b => ψ b c) * frameInv D χ ν
  ZXd := 1
  ZXa := 1
  ZBGtw := 1
  ZBG := 1

open Classical in
/-- **(fidelity, (H10), the premise `IsRMat T₁`)** in `rModel` (with `c3X = ν⁻² N/|G|`, so `FrameX` holds),
(H10) holds, while its form without the premise `IsRMat T₁` is false (`T₁ = 0`, `T₂ = 1`; ported from
`fid_H10_premise` of the stage-7 attack, with `FrameX` kept in the form) -/
theorem fid_H10_isRMat1 (D : ClassData G C) (χ : I → G → K) (f : C → ℚ) (ι : K →+* ℂ)
    (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (ν : Fˣ) :
    let M := rModel D χ ν (gramOf D (c3Class D ν))
    H10_uniq D χ ν M (c3Class D ν) ∧
      ¬ (FrameX D χ ν (c3Class D ν) → ∀ T₁ T₂ : Matrix C C F⟦X⟧, IsRMat (gramOf D (c3Class D ν)) T₂ →
          M.act T₁ (ZI M D χ ν) = M.act T₂ (ZI M D χ ν) → T₁ = T₂) := by
  intro M
  have hΦ := frameMat_mul_frameInv (D := D) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν
  have hZI : ZI M D χ ν = (1 : Matrix C C F⟦X⟧) := hΦ
  have hne : (0 : Matrix C C F⟦X⟧) ≠ 1 := fun h0 => by
    have := congrFun (congrFun h0 (D.classOf 1)) (D.classOf 1)
    simp at this
  refine ⟨fun _ T₁ T₂ hT₁ hT₂ h => ?_, fun h => ?_⟩
  · rw [hZI] at h
    change (if IsRMat (gramOf D (c3Class D ν)) T₁ then T₁ * (1 : Matrix C C F⟦X⟧) else 1) =
      (if IsRMat (gramOf D (c3Class D ν)) T₂ then T₂ * (1 : Matrix C C F⟦X⟧) else 1) at h
    rwa [ite_eq_left hT₁, ite_eq_left hT₂, Matrix.mul_one, Matrix.mul_one] at h
  · have hact : M.act 0 (ZI M D χ ν) = M.act 1 (ZI M D χ ν) := by
      rw [hZI]
      show (if IsRMat (gramOf D (c3Class D ν)) 0 then (0 : Matrix C C F⟦X⟧) * (1 : Matrix C C F⟦X⟧)
          else (1 : Matrix C C F⟦X⟧)) =
        (if IsRMat (gramOf D (c3Class D ν)) 1 then (1 : Matrix C C F⟦X⟧) * (1 : Matrix C C F⟦X⟧)
          else (1 : Matrix C C F⟦X⟧))
      rw [ite_eq_right (not_isRMat_zero D _), ite_eq_left (isRMat_one _), Matrix.mul_one]
    exact hne (h (ftil_isNormIdemFrame D hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.conv
      hgrp.dims_ne ν) 0 1 (isRMat_one _) hact)

open Classical in
/-- **(fidelity, (H10), the premise `IsRMat T₂`)** in `rModel` (with `c3X = ν⁻² N/|G|`, so `FrameX` holds),
(H10) holds, while its form without the premise `IsRMat T₂` is false (`T₁ = 1`, `T₂ = 0`) -/
theorem fid_H10_isRMat2 (D : ClassData G C) (χ : I → G → K) (f : C → ℚ) (ι : K →+* ℂ)
    (χV : G → K) (hgrp : GroupHyps D χ f ι χV) (ν : Fˣ) :
    let M := rModel D χ ν (gramOf D (c3Class D ν))
    H10_uniq D χ ν M (c3Class D ν) ∧
      ¬ (FrameX D χ ν (c3Class D ν) → ∀ T₁ T₂ : Matrix C C F⟦X⟧, IsRMat (gramOf D (c3Class D ν)) T₁ →
          M.act T₁ (ZI M D χ ν) = M.act T₂ (ZI M D χ ν) → T₁ = T₂) := by
  intro M
  have hΦ := frameMat_mul_frameInv (D := D) hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.card_eq ν
  have hZI : ZI M D χ ν = (1 : Matrix C C F⟦X⟧) := hΦ
  have hne : (0 : Matrix C C F⟦X⟧) ≠ 1 := fun h0 => by
    have := congrFun (congrFun h0 (D.classOf 1)) (D.classOf 1)
    simp at this
  refine ⟨fun _ T₁ T₂ hT₁ hT₂ h => ?_, fun h => ?_⟩
  · rw [hZI] at h
    change (if IsRMat (gramOf D (c3Class D ν)) T₁ then T₁ * (1 : Matrix C C F⟦X⟧) else 1) =
      (if IsRMat (gramOf D (c3Class D ν)) T₂ then T₂ * (1 : Matrix C C F⟦X⟧) else 1) at h
    rwa [ite_eq_left hT₁, ite_eq_left hT₂, Matrix.mul_one, Matrix.mul_one] at h
  · have hact : M.act 1 (ZI M D χ ν) = M.act 0 (ZI M D χ ν) := by
      rw [hZI]
      show (if IsRMat (gramOf D (c3Class D ν)) 1 then (1 : Matrix C C F⟦X⟧) * (1 : Matrix C C F⟦X⟧)
          else (1 : Matrix C C F⟦X⟧)) =
        (if IsRMat (gramOf D (c3Class D ν)) 0 then (0 : Matrix C C F⟦X⟧) * (1 : Matrix C C F⟦X⟧)
          else (1 : Matrix C C F⟦X⟧))
      rw [ite_eq_right (not_isRMat_zero D _), ite_eq_left (isRMat_one _), Matrix.mul_one]
    exact hne (h (ftil_isNormIdemFrame D hgrp.classFn hgrp.card_ne hgrp.firstOrth hgrp.conv
      hgrp.dims_ne ν) 1 0 (isRMat_one _) hact).symm

end General

end TypeECRC
