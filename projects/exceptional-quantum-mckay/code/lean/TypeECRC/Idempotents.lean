module

public import TypeECRC.CharTable
public import TypeECRC.ClassAlgebra
public import Mathlib.RingTheory.Idempotents

/-!
# Central idempotents from a character table (stage 2, S2.8)

* `Conv χ` : generalised orthogonality in the multiplied form of the certificates,
  `χ_b(1) ∑_h χ_a(h⁻¹) χ_b(k⁻¹h) = δ_ab |G| χ_b(k⁻¹)` for all `k`;
  `ConvAt D χ` : the same for `k` a class representative only (what a certificate checks);
  `ConvDiv χ` : the divided form `∑_h χ_a(h⁻¹) χ_b(k⁻¹h) = δ_ab (|G|/χ_b(1)) χ_b(k⁻¹)`.
  Bridges (critic finding 4): `convAt_iff_conv` (class functions), `conv_iff_convDiv`
  (`χ_b(1) ≠ 0`); transport `Conv.map`, `ConvAt.map`, `Conv.of_map`.
* `idem χ b = e_b = (χ_b(1)/|G|) ∑_g χ_b(g⁻¹) g`;
  `idem_mul_idem` (Conv), `sum_idem` (= 1; FirstOrth and as many rows as classes),
  `idem_completeOrthogonalIdempotents`, `idem_eq_sum_classSum` / `idem_mem_span_classSum`,
  `classSum_eq_sum_idem : K_c = ∑_b (|c| χ_b(rep c)/χ_b(1)) e_b` (eq:sectortoidem),
  `classSum_mul_idem : K_c e_b = (|c| χ_b(rep c)/χ_b(1)) e_b`,
  `theta_idem : θ(e_b) = (χ_b(1)/|G|)²` (no Conv), `idem_ne_zero`,
  `theta_classSum_mul_idem : θ(K_c e_b) = (χ_b(1)/|G|²) |c| χ_b(rep c)` (critic finding 3;
  `χ_b(γ_c)`, not of the inverse) and `theta_classSum_mul_idem_eq_Ybar`, its form
  `(χ_b(1)/|G|) · Ybar c b`: the link to `Ψ` of lem:hgcalOP.
-/

@[expose] public section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open MonoidAlgebra

namespace TypeECRC

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {I C : Type*} [Fintype I] [DecidableEq I] [Fintype C] [DecidableEq C]

/-! ## Generalised orthogonality -/

section CommRing

variable {R S : Type*} [CommRing R] [CommRing S]

/-- generalised orthogonality (convolution), multiplied form, for every `k` -/
def Conv (χ : I → G → R) : Prop :=
  ∀ a b k, χ b 1 * ∑ h, χ a h⁻¹ * χ b (k⁻¹ * h) =
    if a = b then (Fintype.card G : R) * χ b k⁻¹ else 0

/-- generalised orthogonality at the class representatives only -/
def ConvAt (D : ClassData G C) (χ : I → G → R) : Prop :=
  ∀ a b c, χ b 1 * ∑ h, χ a h⁻¹ * χ b ((D.rep c)⁻¹ * h) =
    if a = b then (Fintype.card G : R) * χ b (D.rep c)⁻¹ else 0

/-- the convolution sum is a class function of `k` -/
lemma isClassFn_convSum {f₁ f₂ : G → R} (h₁ : IsClassFn f₁) (h₂ : IsClassFn f₂) :
    IsClassFn (fun k => ∑ h, f₁ h⁻¹ * f₂ (k⁻¹ * h)) := by
  intro k u
  simp only
  refine Fintype.sum_equiv (MulAut.conj u⁻¹).toEquiv _ _ fun h => ?_
  simp only [MulEquiv.toEquiv_eq_coe, MulEquiv.coe_toEquiv, MulAut.conj_apply, inv_inv]
  have e1 : (u⁻¹ * h * u)⁻¹ = u⁻¹ * h⁻¹ * u⁻¹⁻¹ := by group
  have e2 : k⁻¹ * (u⁻¹ * h * u) = u⁻¹ * ((u * k * u⁻¹)⁻¹ * h) * u⁻¹⁻¹ := by group
  rw [e1, e2, h₁ h⁻¹ u⁻¹, h₂ _ u⁻¹]

/-- Conv at the representatives gives Conv for every `k` (both sides are class functions) -/
theorem convAt_iff_conv (D : ClassData G C) {χ : I → G → R} (hχ : ∀ b, IsClassFn (χ b)) :
    ConvAt D χ ↔ Conv χ := by
  constructor
  · intro h a b k
    rw [(isClassFn_convSum (hχ a) (hχ b)).eq_rep D k, (hχ b).inv.eq_rep D k]
    exact h a b (D.classOf k)
  · intro h a b c
    exact h a b (D.rep c)

/-- **S2.9** transport of `Conv` along a ring hom -/
lemma Conv.map {χ : I → G → R} (h : Conv χ) (ι : R →+* S) : Conv (fun b g => ι (χ b g)) := by
  intro a b k
  have := congrArg ι (h a b k)
  simpa [map_sum, map_mul, apply_ite ι] using this

/-- **S2.9** transport of `ConvAt` along a ring hom -/
lemma ConvAt.map {D : ClassData G C} {χ : I → G → R} (h : ConvAt D χ) (ι : R →+* S) :
    ConvAt D (fun b g => ι (χ b g)) := by
  intro a b c
  have := congrArg ι (h a b c)
  simpa [map_sum, map_mul, apply_ite ι] using this

/-- **S2.9** `Conv` descends along an injective ring hom -/
lemma Conv.of_map {χ : I → G → R} (ι : R →+* S) (hι : Function.Injective ι)
    (h : Conv (fun b g => ι (χ b g))) : Conv χ := by
  intro a b k
  apply hι
  have := h a b k
  simpa [map_sum, map_mul, apply_ite ι] using this

end CommRing

section Field

variable {K : Type*} [Field K]

/-- generalised orthogonality, divided form (as in the stage-1 file chars/GrpAlg.lean) -/
def ConvDiv (χ : I → G → K) : Prop :=
  ∀ a b k, ∑ h, χ a h⁻¹ * χ b (k⁻¹ * h) =
    if a = b then (Fintype.card G : K) / χ b 1 * χ b k⁻¹ else 0

/-- the multiplied and divided forms agree when the degrees `χ_b(1)` are nonzero -/
theorem conv_iff_convDiv {χ : I → G → K} (hd : ∀ b, χ b 1 ≠ 0) : Conv χ ↔ ConvDiv χ := by
  constructor
  · intro h a b k
    have e := h a b k
    split_ifs with hab
    · rw [ite_eq_left hab] at e
      rw [div_mul_eq_mul_div, eq_div_iff (hd b)]
      linear_combination e
    · rw [ite_eq_right hab] at e
      exact (mul_eq_zero.mp e).resolve_left (hd b)
  · intro h a b k
    rw [h a b k]
    split_ifs
    · field_simp [hd b]
    · simp

/-! ## The idempotents -/

/-- `e_b = (χ_b(1)/|G|) ∑_g χ_b(g⁻¹) g` -/
noncomputable def idem (χ : I → G → K) (b : I) : MonoidAlgebra K G :=
  ofFun fun g => χ b 1 / (Fintype.card G : K) * χ b g⁻¹

lemma coeff_idem (χ : I → G → K) (b : I) (g : G) :
    (idem χ b).coeff g = χ b 1 / (Fintype.card G : K) * χ b g⁻¹ := by
  simp [idem]

variable {χ : I → G → K}

lemma idem_comm (hχ : ∀ b, IsClassFn (χ b)) (b : I) (x : MonoidAlgebra K G) :
    idem χ b * x = x * idem χ b :=
  ofFun_comm (((hχ b).inv).comp (fun t => χ b 1 / (Fintype.card G : K) * t)) x

/-- **S2.8** `e_a e_b = δ_ab e_b` from Conv (multiplied form) -/
theorem idem_mul_idem (hconv : Conv χ) (hG : (Fintype.card G : K) ≠ 0) (a b : I) :
    idem χ a * idem χ b = if a = b then idem χ b else 0 := by
  ext k
  simp only [idem]
  rw [coeff_ofFun_mul]
  simp only [coeff_ofFun, mul_inv_rev, inv_inv]
  have hs : ∑ h, χ a 1 / (Fintype.card G : K) * χ a h⁻¹ *
      (χ b 1 / (Fintype.card G : K) * χ b (k⁻¹ * h)) =
      χ a 1 / (Fintype.card G : K) / (Fintype.card G : K) *
        (χ b 1 * ∑ h, χ a h⁻¹ * χ b (k⁻¹ * h)) := by
    rw [Finset.mul_sum, Finset.mul_sum]; refine Finset.sum_congr rfl fun h _ => ?_; ring
  rw [hs, hconv a b k]
  split_ifs with hab
  · subst hab
    simp only [coeff_ofFun]
    field_simp
  · simp

/-- `∑_b χ_b(1) χ_b(g⁻¹) = δ_{g,1} |G|` (column orthogonality against the identity class) -/
lemma sum_dim_mul (D : ClassData G C) (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C)
    (g : G) : ∑ b, χ b 1 * χ b g⁻¹ = if g = 1 then (Fintype.card G : K) else 0 := by
  have h := second_orth (D := D) hχ hG h1 hn (D.classOf 1) (D.classOf g⁻¹)
  have e1 : ∀ b, χ b (D.rep (D.classOf 1))⁻¹ = χ b 1 := by
    intro b
    have := (hχ b).inv.eq_rep D 1
    simpa using this.symm
  have e2 : ∀ b, χ b (D.rep (D.classOf g⁻¹)) = χ b g⁻¹ := fun b => ((hχ b).eq_rep D g⁻¹).symm
  simp only [e1, e2] at h
  rw [h]
  have hsz : D.classSize (D.classOf 1) = 1 := by
    rw [ClassData.classSize, Finset.card_eq_one]
    refine ⟨1, ?_⟩
    ext x
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
    rw [← D.classOf_eq_iff, D.classOf_eq_classOf_iff, isConj_one_left]
  have hiff : D.classOf 1 = D.classOf g⁻¹ ↔ g = 1 := by
    rw [D.classOf_eq_classOf_iff, isConj_one_right, inv_eq_one]
  by_cases hg : g = 1
  · rw [ite_eq_left (hiff.mpr hg), ite_eq_left hg, hsz]; simp
  · rw [ite_eq_right (fun h' => hg (hiff.mp h')), ite_eq_right hg]

/-- **S2.8** `∑_b e_b = 1` -/
theorem sum_idem (D : ClassData G C) (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) :
    ∑ b, idem χ b = 1 := by
  ext g
  rw [coeff_sum, Finsupp.coe_finsetSum, Finset.sum_apply]
  simp only [coeff_idem]
  have e : ∑ b, χ b 1 / (Fintype.card G : K) * χ b g⁻¹ =
      (Fintype.card G : K)⁻¹ * ∑ b, χ b 1 * χ b g⁻¹ := by
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun b _ => ?_; ring
  rw [e, sum_dim_mul D hχ hG h1 hn g, one_def, coeff_single, Finsupp.single_apply]
  by_cases hg : g = 1
  · simp [hg, hG]
  · simp [hg, Ne.symm hg]

/-- **S2.8** the `e_b` are complete orthogonal idempotents -/
theorem idem_completeOrthogonalIdempotents (D : ClassData G C) (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hconv : Conv χ)
    (hn : Fintype.card I = Fintype.card C) :
    CompleteOrthogonalIdempotents (idem χ) :=
  ⟨OrthogonalIdempotents.iff_mul_eq.mpr fun i j => by
      rw [idem_mul_idem hconv hG]
      split_ifs with hij
      · rw [hij]
      · rfl,
    sum_idem D hχ hG h1 hn⟩

variable (D : ClassData G C)

/-- **S2.8** `e_b = ∑_c (χ_b(1)/|G|) χ_b((rep c)⁻¹) K_c` -/
theorem idem_eq_sum_classSum (hχ : ∀ b, IsClassFn (χ b)) (b : I) :
    idem χ b = ∑ c, (χ b 1 / (Fintype.card G : K) * χ b (D.rep c)⁻¹) • classSum (K := K) D c :=
  ofFun_eq_sum_classSum D (((hχ b).inv).comp (fun t => χ b 1 / (Fintype.card G : K) * t))

/-- **S2.8** `e_b` lies in the span of the class sums -/
theorem idem_mem_span_classSum (hχ : ∀ b, IsClassFn (χ b)) (b : I) :
    idem χ b ∈ Submodule.span K (Set.range (classSum (K := K) D)) := by
  rw [idem_eq_sum_classSum D hχ b]
  exact Submodule.sum_mem _ fun c _ =>
    Submodule.smul_mem _ _ (Submodule.subset_span ⟨c, rfl⟩)

/-- **S2.8** the inverse change of basis (eq:sectortoidem):
`K_c = ∑_b (|c| χ_b(rep c)/χ_b(1)) e_b` -/
theorem classSum_eq_sum_idem (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (hd : ∀ b, χ b 1 ≠ 0) (c : C) :
    classSum (K := K) D c =
      ∑ b, ((D.classSize c : K) * χ b (D.rep c) / χ b 1) • idem χ b := by
  ext g
  rw [coeff_classSum, coeff_sum, Finsupp.coe_finsetSum, Finset.sum_apply]
  simp only [coeff_smul, Finsupp.smul_apply, smul_eq_mul, coeff_idem]
  have e : ∑ b, (D.classSize c : K) * χ b (D.rep c) / χ b 1 *
      (χ b 1 / (Fintype.card G : K) * χ b g⁻¹) =
      (D.classSize c : K) / (Fintype.card G : K) *
        ∑ b, χ b (D.rep (D.classOf g))⁻¹ * χ b (D.rep c) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ => ?_
    have hg : χ b g⁻¹ = χ b (D.rep (D.classOf g))⁻¹ := (hχ b).inv.eq_rep D g
    rw [hg]
    field_simp [hd b]
  rw [e, second_orth hχ hG h1 hn]
  have hs := classSize_ne_zero_of_card (D := D) hG c
  by_cases hgc : D.classOf g = c
  · rw [ite_eq_left hgc, ite_eq_left hgc, hgc]; field_simp
  · rw [ite_eq_right hgc, ite_eq_right hgc, mul_zero]

/-- **S2.8** `K_c e_b = (|c| χ_b(rep c)/χ_b(1)) e_b` (the central character) -/
theorem classSum_mul_idem (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hconv : Conv χ) (hn : Fintype.card I = Fintype.card C)
    (hd : ∀ b, χ b 1 ≠ 0) (c : C) (b : I) :
    classSum (K := K) D c * idem χ b =
      ((D.classSize c : K) * χ b (D.rep c) / χ b 1) • idem χ b := by
  rw [classSum_eq_sum_idem D hχ hG h1 hn hd c, Finset.sum_mul]
  simp only [smul_mul_assoc, idem_mul_idem hconv hG, smul_ite, smul_zero]
  rw [Finset.sum_ite_eq']
  simp

/-- **S2.8** `θ(e_b) = (χ_b(1)/|G|)²` (coefficient extraction; no Conv) -/
theorem theta_idem (b : I) : theta (idem χ b) = (χ b 1 / (Fintype.card G : K)) ^ 2 := by
  rw [theta, coeff_idem, inv_one]
  ring

/-- `e_b ≠ 0` when `χ_b(1) ≠ 0` and `|G| ≠ 0` -/
theorem idem_ne_zero (hG : (Fintype.card G : K) ≠ 0) {b : I} (hd : χ b 1 ≠ 0) :
    idem χ b ≠ 0 := by
  intro h
  have := theta_idem (χ := χ) b
  rw [h, theta] at this
  simp only [coeff_zero, Finsupp.coe_zero, Pi.zero_apply, zero_div] at this
  exact (pow_ne_zero 2 (div_ne_zero hd hG)) this.symm

/-- **S2.8**, critic finding 3: `θ(K_c e_b) = (χ_b(1)/|G|²) |c| χ_b(rep c)`
(the value at `rep c`, not at its inverse) -/
theorem theta_classSum_mul_idem (hχ : ∀ b, IsClassFn (χ b)) (c : C) (b : I) :
    theta (classSum (K := K) D c * idem χ b) =
      χ b 1 / (Fintype.card G : K) ^ 2 * (D.classSize c : K) * χ b (D.rep c) := by
  rw [theta, classSum, coeff_ofFun_mul]
  simp only [coeff_idem, mul_one, inv_inv]
  have step : ∀ h : G, (if D.classOf h = c then (1 : K) else 0) *
      (χ b 1 / (Fintype.card G : K) * χ b h) =
      if D.classOf h = c then χ b 1 / (Fintype.card G : K) * χ b (D.rep c) else 0 := by
    intro h
    by_cases hc : D.classOf h = c
    · rw [ite_eq_left hc, ite_eq_left hc, one_mul, (hχ b).eq_rep D h, hc]
    · rw [ite_eq_right hc, ite_eq_right hc, zero_mul]
  rw [Finset.sum_congr rfl fun h _ => step h, ← Finset.sum_filter, Finset.sum_const,
    ← D.classSize_eq_card_classOf, nsmul_eq_mul]
  ring

/-- the same in terms of the conjugate-table inverse: `θ(K_c e_b) = (χ_b(1)/|G|) · Ybar c b` -/
theorem theta_classSum_mul_idem_eq_Ybar (hχ : ∀ b, IsClassFn (χ b)) (c : C) (b : I) :
    theta (classSum (K := K) D c * idem χ b) = χ b 1 / (Fintype.card G : K) * Ybar D χ c b := by
  rw [theta_classSum_mul_idem D hχ, Ybar_apply]
  ring

end Field

end TypeECRC
