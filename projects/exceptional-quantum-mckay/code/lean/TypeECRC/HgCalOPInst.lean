module

public import TypeECRC.HgCalOPControls
public import TypeECRC.BT.HgDXBern
public import TypeECRC.BO.HgDXBern
public import TypeECRC.BI.HgDXBern
public import Mathlib.FieldTheory.RatFunc.Degree

/-!
# Stage 7 at 2T, 2O, 2I: `hgcalOP` with every group hypothesis discharged

Moved from the compiled sketch `work/lean-s7/design/final/sketch/HypFinal.lean` with statements and
proofs unchanged (namespace `TypeECRC`); `hyps_satisfiable_2O`, `hyps_satisfiable_2I` are new (the same
one-line proof as at 2T). New in the fix round of 14 Nov 2026: the field `chiV_row` in the three
instances, `not_groupHyps_cooked` (with `swp12`, `fSw`, `chiVSw`, `chiVSw_not_row`, ported from the
stage-7 attack) and `groupHyps_2T_f_unique`.

* `groupHyps_2T`, `groupHyps_2O`, `groupHyps_2I`: `GroupHyps` from the certified tables
  (`chi_isClassFn`, `card_ne`, `chi_firstOrth`, `chi_conv`, `dims_ne`, `classOf_one`, `fQ_mem`,
  `invClass_eq`), with `ages` from `two_cos_age` (`ages_2T`, `ages_2O`, `ages_2I`), `χ_V = χ₂`
  (`chi 3` for 2T, `chi 2` for 2O, `chi 1` for 2I; `chiV_row`: the defining row) and the embeddings
  `embC`, `embCO`, `emb5C`.
* **`hgcalOP_2T`**, `hgcalOP_2O`, `hgcalOP_2I`: only `h : Hyps ...` remains, that is (H1)-(H3) and
  (H5)-(H10). Conclusions: `R_X|_OP = R(D_X)` with `D_X` the Bernoulli series of stage 5 (`BT.dX`,
  `BO.dX`, `BI.dX`, all degrees); eq:hgDX entrywise; and the installed matrix identity
  `Ψ_X R = (eu V^(0))^{-1/2} D_X χ̄_G⁻¹` (from `hgDX_2T_bern_matrix` and its 2O, 2I analogues).
  `hgcalOP_2T_ratFunc`: the case `F = K(ν)`, `ν = X`, all three conclusions.
* `hyps_satisfiable_2T`, `hyps_satisfiable_2O`, `hyps_satisfiable_2I`: the hypotheses hold together
  for the group data (the regular model of `HgCalOPControls.lean`).
* `ob3_side_2T`, `nuX_side`: the side conditions of `ob3_needed` at 2T (`k₀ = [3]`, the trivial
  representation) and of `s0_needed`, `dil_needed` at `F = K(ν)`, `ν = X`.
* `not_groupHyps_fBad`: the wrong age table `fBad` (`1/7` on every twisted class of 2T) fails
  `GroupHyps` at `ages` (class `[4]`: `χ₂ = 0 ≠ 2cos(2π/7)`).
* `not_groupHyps_cooked`: the wrong table `fSw` (the ages of `{-1}` and `[4]` exchanged) with the
  cooked `χ_V = chiVSw`, which satisfies `ages`, fails `GroupHyps` at `chiV_row` (`chiVSw_not_row`).
* `groupHyps_2T_f_unique`: at 2T, `GroupHyps` with `embC` forces `χ_V = χ₂` and `f = fQ`.
-/

@[expose] public noncomputable section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open Matrix PowerSeries

namespace TypeECRC

universe u

/-! ## The group instances: every group hypothesis discharged, the (H) remain -/

section Instances

variable {F : Type*} [Field F]

/-- the age fractions are nonzero off the identity class, class by class -/
theorem fQ_ne_2T : ∀ c : Fin 7, c ≠ BT.classData.classOf 1 → BT.fQ c ≠ 0 ∧ BT.fQ c ≠ 1 := by
  intro c hc
  rw [BT.classOf_one] at hc
  fin_cases c
  · exact absurd rfl hc
  all_goals norm_num [BT.fQ]

theorem fQ_ne_2O : ∀ c : Fin 8, c ≠ BO.classData.classOf 1 → BO.fQ c ≠ 0 ∧ BO.fQ c ≠ 1 := by
  intro c hc
  rw [BO.classOf_one] at hc
  fin_cases c
  · exact absurd rfl hc
  all_goals norm_num [BO.fQ]

theorem fQ_ne_2I : ∀ c : Fin 9, c ≠ BI.classData.classOf 1 → BI.fQ c ≠ 0 ∧ BI.fQ c ≠ 1 := by
  intro c hc
  rw [BI.classOf_one] at hc
  fin_cases c
  · exact absurd rfl hc
  all_goals norm_num [BI.fQ]

/-- the ages of 2T are those of `V`: `embC(χ₂(γ_c)) = 2 cos(2π f_c)` -/
theorem ages_2T (c : Fin 7) :
    (embC : K →+* ℂ) (BT.chi 3 (BT.classData.rep c)) =
      ((2 * Real.cos (2 * Real.pi * (BT.fQ c : ℝ)) : ℝ) : ℂ) := by
  rw [BT.classData_rep, BT.chi_rep, BT.XE_row2, iE_intCast, map_intCast, BT.two_cos_age,
    Complex.ofReal_intCast]

theorem ages_2O (c : Fin 8) :
    embCO (BO.chi 2 (BO.classData.rep c)) =
      ((2 * Real.cos (2 * Real.pi * (BO.fQ c : ℝ)) : ℝ) : ℂ) := by
  rw [BO.classData_rep, embCO_apply, BO.two_cos_age]

theorem ages_2I (c : Fin 9) :
    emb5C (BI.chi 1 (BI.classData.rep c)) =
      ((2 * Real.cos (2 * Real.pi * (BI.fQ c : ℝ)) : ℝ) : ℂ) := by
  show ((emb5R (BI.chi 1 (BI.classData.rep c)) : ℝ) : ℂ) = _
  rw [BI.classData_rep, BI.two_cos_age_chi]

theorem groupHyps_2T : GroupHyps BT.classData BT.chi BT.fQ (embC : K →+* ℂ) (BT.chi 3) where
  classFn := BT.chi_isClassFn
  card_ne := BT.card_ne
  firstOrth := BT.chi_firstOrth
  conv := BT.chi_conv
  dims_ne := BT.dims_ne
  card_eq := rfl
  age_one := by rw [BT.classOf_one]; rfl
  age_pos := fun c hc => (fQ_ne_2T c hc).1
  age_range := BT.fQ_mem
  age_inv := fun c => by rw [BT.invClass_eq, BT.fQ_invc]
  chiV_row := ⟨3, rfl⟩
  ages := ages_2T

theorem groupHyps_2O : GroupHyps BO.classData BO.chi BO.fQ embCO (BO.chi 2) where
  classFn := BO.chi_isClassFn
  card_ne := BO.card_ne
  firstOrth := BO.chi_firstOrth
  conv := BO.chi_conv
  dims_ne := BO.dims_ne
  card_eq := rfl
  age_one := by rw [BO.classOf_one]; rfl
  age_pos := fun c hc => (fQ_ne_2O c hc).1
  age_range := BO.fQ_mem
  age_inv := fun c => by rw [BO.invClass_eq]
  chiV_row := ⟨2, rfl⟩
  ages := ages_2O

theorem groupHyps_2I : GroupHyps BI.classData BI.chi BI.fQ emb5C (BI.chi 1) where
  classFn := BI.chi_isClassFn
  card_ne := BI.card_ne
  firstOrth := BI.chi_firstOrth
  conv := BI.chi_conv
  dims_ne := BI.dims_ne
  card_eq := rfl
  age_one := by rw [BI.classOf_one]; rfl
  age_pos := fun c hc => (fQ_ne_2I c hc).1
  age_range := BI.fQ_mem
  age_inv := fun c => by rw [BI.invClass_eq]
  chiV_row := ⟨1, rfl⟩
  ages := ages_2I

/-- the critic's wrong table for 2T: `1/7` on every twisted class -/
def fBad : Fin 7 → ℚ := fun c => if c = BT.classData.classOf 1 then 0 else 1 / 7

/-- **(control, finding 2)** the wrong table fails `GroupHyps` at `ages` (class `[4]`:
`χ₂ = 0 ≠ 2cos(2π/7)`) -/
theorem not_groupHyps_fBad : ¬ GroupHyps BT.classData BT.chi fBad (embC : K →+* ℂ) (BT.chi 3) := by
  intro h
  have h2 := h.ages 2
  have h20 : (2 : Fin 7) ≠ BT.classData.classOf 1 := by rw [BT.classOf_one]; decide
  have hf : fBad 2 = 1 / 7 := by simp only [fBad, ite_eq_right h20]
  have hv : BT.vL 2 = 0 := rfl
  rw [hf, BT.classData_rep, BT.chi_rep, BT.XE_row2, iE_intCast, map_intCast, hv, Int.cast_zero,
    eq_comm, Complex.ofReal_eq_zero] at h2
  have hcos : 0 < Real.cos (2 * Real.pi * ((1 / 7 : ℚ) : ℝ)) := by
    apply Real.cos_pos_of_mem_Ioo
    rw [Set.mem_Ioo]
    push_cast
    constructor <;> linarith [Real.pi_pos]
  linarith

/-- the class permutation `{-1} ↔ [4]` (classes `1`, `2`) of 2T (ported from the stage-7 attack) -/
def swp12 (c : Fin 7) : Fin 7 := ([0, 2, 1, 3, 4, 5, 6] : List (Fin 7)).getD c.val 0

/-- a wrong age table for 2T: the ages of `{-1}` (`1/2`) and `[4]` (`1/4`) exchanged -/
def fSw : Fin 7 → ℚ := ![0, 1/4, 1/2, 1/3, 1/3, 1/6, 1/6]

/-- a cooked `χ_V`: `χ₂` read on the permuted classes (a class function with `χ_V(1) = 2`, but not a row
of the character table: `chiVSw_not_row`) -/
def chiVSw (g : BT) : K := BT.chi 3 (BT.rep (swp12 (BT.cls g)))

/-- the cooked `χ_V` is not a row of the character table (on `{-1}` it is `0`) -/
theorem chiVSw_not_row (b : Fin 7) : chiVSw ≠ BT.chi b := by
  intro h
  have h1 := congrFun h (BT.rep 1)
  simp only [chiVSw, BT.cls_rep] at h1
  rw [BT.chi_rep, BT.chi_rep] at h1
  have h2 := iE_injective h1
  have hrow : ∀ b : Fin 7, BT.XE 3 (swp12 1) ≠ BT.XE b 1 := by decide +kernel
  exact hrow b h2

/-- **(control, `chiV_row`)** the wrong table `fSw` with the cooked `χ_V = chiVSw` fails `GroupHyps`:
`chiVSw` is not a row (`chiVSw_not_row`). Before the field `chiV_row`, this `GroupHyps` held (the record
`groupHyps_2T_cooked` of the stage-7 attack), so the field is load-bearing -/
theorem not_groupHyps_cooked : ¬ GroupHyps BT.classData BT.chi fSw (embC : K →+* ℂ) chiVSw := by
  intro h
  obtain ⟨b₀, hb₀⟩ := h.chiV_row
  exact chiVSw_not_row b₀ hb₀

/-- (at 2T) `GroupHyps` for the 2T table and `embC` forces the row and the ages: `χ_V = χ₂`, the only
real row of dimension `2`, and then `f = fQ` (`GroupHyps.ages_unique`). At 2O and 2I the field
`chiV_row` also admits the Galois or outer conjugate row (`2'` in both groups), the character of another
embedding of the group in `SU(2)`; that is not an error, and it is not excluded there -/
theorem groupHyps_2T_f_unique {f : Fin 7 → ℚ} {χV : BT → K}
    (h : GroupHyps BT.classData BT.chi f (embC : K →+* ℂ) χV) : χV = BT.chi 3 ∧ f = BT.fQ := by
  obtain ⟨b₀, rfl⟩ := h.chiV_row
  have hinj : Function.Injective (embC : K →+* ℂ) := (embC : K →+* ℂ).injective
  have hstar : ∀ z : K, (embC : K →+* ℂ) (star z) = (starRingEnd ℂ) ((embC : K →+* ℂ) z) := embC_star
  have hval : ∀ c, (embC : K →+* ℂ) (iE (BT.XE b₀ c)) =
      ((2 * Real.cos (2 * Real.pi * (f c : ℝ)) : ℝ) : ℂ) := fun c => by
    have h1 := h.ages c
    rwa [BT.classData_rep, BT.chi_rep] at h1
  have hreal : star (BT.XE b₀ 3) = BT.XE b₀ 3 := by
    refine iE_injective (hinj ?_)
    rw [iE_star, hstar, hval 3, Complex.conj_ofReal]
  have hdim : BT.XE b₀ 0 = 2 := by
    have hf : f 0 = 0 := by
      have h0 := h.age_one
      rwa [BT.classOf_one] at h0
    have h0 := hval 0
    rw [hf, Rat.cast_zero, mul_zero, Real.cos_zero, mul_one] at h0
    refine iE_injective (hinj ?_)
    rw [h0, map_ofNat, map_ofNat, Complex.ofReal_ofNat]
  -- the rows of dimension `2` real on the class `[3]`: only `χ₂` (`χ_{2'}`, `χ_{2''}` are `-ω`, `-ω²`)
  have hb : b₀ = 3 := (by decide +kernel : ∀ b : Fin 7, star (BT.XE b 3) = BT.XE b 3 →
    BT.XE b 0 = 2 → b = 3) b₀ hreal hdim
  subst hb
  exact ⟨rfl, (h.ages_unique BT.fQ_mem ages_2T).symm⟩

theorem hgcalOP_2T [Algebra K F] (ν : Fˣ) (M : Model.{u} (Fin 7) (Fin 7) F⟦X⟧)
    (c3X : Fin 7 → Fin 7 → Fin 7 → F) (T : Matrix (Fin 7) (Fin 7) F⟦X⟧)
    (h : Hyps BT.classData BT.chi (BT.qF F) ν BT.fQ M c3X T) :
    calR BT.classData BT.chi ν T = Rop BT.classData BT.chi (BT.dX ν) ∧
      (∀ c b, (PsiG BT.classData BT.chi ν (gramOf BT.classData c3X) *
          calR BT.classData BT.chi ν T) c b =
        (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BT.dX ν c *
          algebraMap K F⟦X⟧ (BT.chi b (BT.rep c) / (BT.cent c : K))) ∧
      PsiG BT.classData BT.chi ν (gramOf BT.classData c3X) * calR BT.classData BT.chi ν T =
        diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BT.dX ν c) *
          (((BT.X).map star)⁻¹).map (algebraMap K F⟦X⟧) := by
  have H := hgcalOP_of_hyps BT.classData BT.chi (BT.qF F) ν BT.fQ (embC : K →+* ℂ) (BT.chi 3)
    groupHyps_2T M c3X T h
  have e : dXg (BT.qF F) ν BT.fQ = BT.dX ν := rfl
  rw [e] at H
  refine ⟨H.1, fun c b => ?_, ?_⟩
  · rw [H.2 c b, BT.classOf_one, BT.classData_rep, BT.card_centralizer_rep]
  · have hob : c3X = c3Class BT.classData ν := h.ob
    rw [hob, gramOf_c3Class (K := K), PsiG_gramBar, H.1]
    exact BT.hgDX_2T_bern_matrix ν

theorem hgcalOP_2O [Algebra KO F] (ν : Fˣ) (M : Model.{u} (Fin 8) (Fin 8) F⟦X⟧)
    (c3X : Fin 8 → Fin 8 → Fin 8 → F) (T : Matrix (Fin 8) (Fin 8) F⟦X⟧)
    (h : Hyps BO.classData BO.chi (BO.qF F) ν BO.fQ M c3X T) :
    calR BO.classData BO.chi ν T = Rop BO.classData BO.chi (BO.dX ν) ∧
      (∀ c b, (PsiG BO.classData BO.chi ν (gramOf BO.classData c3X) *
          calR BO.classData BO.chi ν T) c b =
        (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BO.dX ν c *
          algebraMap KO F⟦X⟧ (BO.chi b (BO.rep c) / (BO.cent c : KO))) ∧
      PsiG BO.classData BO.chi ν (gramOf BO.classData c3X) * calR BO.classData BO.chi ν T =
        diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BO.dX ν c) *
          (((BO.X).map BO.sigma)⁻¹).map (algebraMap KO F⟦X⟧) := by
  have H := hgcalOP_of_hyps BO.classData BO.chi (BO.qF F) ν BO.fQ embCO (BO.chi 2)
    groupHyps_2O M c3X T h
  have e : dXg (BO.qF F) ν BO.fQ = BO.dX ν := rfl
  rw [e] at H
  refine ⟨H.1, fun c b => ?_, ?_⟩
  · rw [H.2 c b, BO.classOf_one, BO.classData_rep, BO.card_centralizer_rep]
  · have hob : c3X = c3Class BO.classData ν := h.ob
    rw [hob, gramOf_c3Class (K := KO), PsiG_gramBar, H.1]
    exact BO.hgDX_2O_bern_matrix ν

theorem hgcalOP_2I [Algebra K5 F] (ν : Fˣ) (M : Model.{u} (Fin 9) (Fin 9) F⟦X⟧)
    (c3X : Fin 9 → Fin 9 → Fin 9 → F) (T : Matrix (Fin 9) (Fin 9) F⟦X⟧)
    (h : Hyps BI.classData BI.chi (BI.qF F) ν BI.fQ M c3X T) :
    calR BI.classData BI.chi ν T = Rop BI.classData BI.chi (BI.dX ν) ∧
      (∀ c b, (PsiG BI.classData BI.chi ν (gramOf BI.classData c3X) *
          calR BI.classData BI.chi ν T) c b =
        (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BI.dX ν c *
          algebraMap K5 F⟦X⟧ (BI.chi b (BI.rep c) / (BI.cent c : K5))) ∧
      PsiG BI.classData BI.chi ν (gramOf BI.classData c3X) * calR BI.classData BI.chi ν T =
        diagonal (fun c => (if c = 0 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * BI.dX ν c) *
          (((BI.X).map BI.sigma)⁻¹).map (algebraMap K5 F⟦X⟧) := by
  have H := hgcalOP_of_hyps BI.classData BI.chi (BI.qF F) ν BI.fQ emb5C (BI.chi 1)
    groupHyps_2I M c3X T h
  have e : dXg (BI.qF F) ν BI.fQ = BI.dX ν := rfl
  rw [e] at H
  refine ⟨H.1, fun c b => ?_, ?_⟩
  · rw [H.2 c b, BI.classOf_one, BI.classData_rep, BI.card_centralizer_rep]
  · have hob : c3X = c3Class BI.classData ν := h.ob
    rw [hob, gramOf_c3Class (K := K5), PsiG_gramBar, H.1]
    exact BI.hgDX_2I_bern_matrix ν

/-- the `K(ν)` instance, `ν = X`: all three conclusions -/
theorem hgcalOP_2T_ratFunc (M : Model.{u} (Fin 7) (Fin 7) (RatFunc K)⟦X⟧)
    (c3X : Fin 7 → Fin 7 → Fin 7 → RatFunc K) (T : Matrix (Fin 7) (Fin 7) (RatFunc K)⟦X⟧)
    (h : Hyps BT.classData BT.chi (BT.qF (RatFunc K)) BT.nuX BT.fQ M c3X T) :
    calR BT.classData BT.chi BT.nuX T = Rop BT.classData BT.chi (BT.dX BT.nuX) ∧
      (∀ c b, (PsiG BT.classData BT.chi BT.nuX (gramOf BT.classData c3X) *
          calR BT.classData BT.chi BT.nuX T) c b =
        (if c = 0 then PowerSeries.C ((BT.nuX⁻¹ : (RatFunc K)ˣ) : RatFunc K) else 1) *
          BT.dX BT.nuX c * algebraMap K (RatFunc K)⟦X⟧ (BT.chi b (BT.rep c) / (BT.cent c : K))) ∧
      PsiG BT.classData BT.chi BT.nuX (gramOf BT.classData c3X) * calR BT.classData BT.chi BT.nuX T =
        diagonal (fun c => (if c = 0 then PowerSeries.C ((BT.nuX⁻¹ : (RatFunc K)ˣ) : RatFunc K)
          else 1) * BT.dX BT.nuX c) * (((BT.X).map star)⁻¹).map (algebraMap K (RatFunc K)⟦X⟧) :=
  hgcalOP_2T BT.nuX M c3X T h

/-- (D4 at 2T) all the hypotheses hold together for the 2T data (the regular model) -/
theorem hyps_satisfiable_2T [Algebra K F] (ν : Fˣ) :
    Hyps BT.classData BT.chi (BT.qF F) ν BT.fQ (regModel BT.classData BT.chi (BT.qF F) ν BT.fQ sEuInv)
      (c3Class BT.classData ν) (diagonal (dXg (BT.qF F) ν BT.fQ)) :=
  hyps_satisfiable BT.classData BT.chi (BT.qF F) ν BT.fQ (embC : K →+* ℂ) (BT.chi 3) groupHyps_2T

/-- (D4 at 2O) all the hypotheses hold together for the 2O data (the regular model) -/
theorem hyps_satisfiable_2O [Algebra KO F] (ν : Fˣ) :
    Hyps BO.classData BO.chi (BO.qF F) ν BO.fQ (regModel BO.classData BO.chi (BO.qF F) ν BO.fQ sEuInv)
      (c3Class BO.classData ν) (diagonal (dXg (BO.qF F) ν BO.fQ)) :=
  hyps_satisfiable BO.classData BO.chi (BO.qF F) ν BO.fQ embCO (BO.chi 2) groupHyps_2O

/-- (D4 at 2I) all the hypotheses hold together for the 2I data (the regular model) -/
theorem hyps_satisfiable_2I [Algebra K5 F] (ν : Fˣ) :
    Hyps BI.classData BI.chi (BI.qF F) ν BI.fQ (regModel BI.classData BI.chi (BI.qF F) ν BI.fQ sEuInv)
      (c3Class BI.classData ν) (diagonal (dXg (BI.qF F) ν BI.fQ)) :=
  hyps_satisfiable BI.classData BI.chi (BI.qF F) ν BI.fQ emb5C (BI.chi 1) groupHyps_2I

/-- (D4 at 2T) the side conditions of `ob3_needed` hold for 2T: the class `[3]` (`k₀ = 3`, twisted,
with `N_{k₀k₀k₀} ≠ 0` since `γ³ = 1`) and the trivial representation (`b₀ = 0`) -/
theorem ob3_side_2T : (3 : Fin 7) ≠ BT.classData.classOf 1 ∧ BT.chi 0 (BT.classData.rep 3)⁻¹ ≠ 0 := by
  refine ⟨by rw [BT.classOf_one]; decide, ?_⟩
  rw [BT.classData_rep, BT.chi_rep_inv]
  have h : BT.XE 0 (BT.invc 3) = 1 := by decide
  rw [h, map_one]
  exact one_ne_zero

/-- (D4 at `F = K(ν)`) the side conditions of `s0_needed` and `dil_needed` hold for `ν = X` -/
theorem nuX_side : (BT.nuX : RatFunc K) ≠ 1 ∧ (BT.nuX : RatFunc K) ^ 2 ≠ 1 := by
  have hX : (BT.nuX : RatFunc K) = RatFunc.X := rfl
  rw [hX]
  constructor
  · intro h
    have h' := congrArg RatFunc.intDegree h
    rw [RatFunc.intDegree_X, RatFunc.intDegree_one] at h'
    exact one_ne_zero h'
  · intro h
    have h' := congrArg RatFunc.intDegree h
    rw [sq, RatFunc.intDegree_mul RatFunc.X_ne_zero RatFunc.X_ne_zero, RatFunc.intDegree_X,
      RatFunc.intDegree_one] at h'
    norm_num at h'

end Instances

end TypeECRC
