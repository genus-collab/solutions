module

public import TypeECRC.BI.CharTable

/-!
# Negative controls for the 2I certificates

Each control proves that a perturbed certificate or statement is FALSE (the certificates are not
vacuous). The certificate checks are written once as functions of the table `T` (pairs `(x, y)` for
`x + yφ`, indexed by row and column numbers) and the weight `W`: `foCheck T` (first orthogonality),
`convCheck T W` (Conv at the nine representatives); `foCheck XPN`, `convCheck XPN 120` are the
certificates of `BI.CharTable` (`foCheck_paper`, `convCheck_paper`).

* `inv_star_bad`: `χ(g⁻¹) = star χ(g)` is FALSE (`star` is the Galois conjugation of `K5`, not the
  complex conjugation `σ = id` of the real table).
* `starTable_bad`, `Xstar_mul_Ybar_ne_one`, `Xstar_inv_ne_Ybar`: the Galois-conjugate table
  `X.map star` in place of the complex-conjugate table `X.map σ = X` is not inverted by `Ybar`.
* `swap_firstOrth_still` / `swap_conv_bad`: exchanging only the columns `[5] ↔ [5']` keeps first
  orthogonality (equal class sizes, self-inverse classes) but breaks Conv: Conv (which uses the
  multiplication of 2I) pins the class order.
* `galTable_conv_still`: the Galois-conjugate table (columns `[5] ↔ [5']`, `[10] ↔ [10']`, i.e.
  `star` of every entry, `galTable_eq`) passes Conv as well (the outer automorphism of 2I): no
  certificate with integral right-hand side separates the two; the convention is fixed by
  `χ₂ = trace` of the defining representation and `φ ↦ +(1+√5)/2` (`BI.Rep`, `BI.Ages`).
* `conv_wrongWeight_bad`: Conv with `|G|` replaced by `60` fails.
* `firstOrth_wrongEntry_bad`: changing the single entry `χ₂([5]) = φ⁻¹` to `-φ` breaks first
  orthogonality.

`swap_conv_bad`, `conv_wrongWeight_bad`, `firstOrth_wrongEntry_bad` are stated at the checker level
(`convCheck … = false`, `foCheck … = false`). Their mathematical forms over `ℤ[φ]`, in the form of the
2T controls (`¬ ∀ …` with sums over the group), are `swap_conv_bad_Z5`, `conv_wrongWeight_bad_Z5`,
`firstOrth_wrongEntry_bad_Z5`, derived through the completeness of the checks
(`foCheck_of_forall`, `convCheck_of_forall`).
-/

@[expose] public section

open Matrix

namespace TypeECRC

open BICert BIData

namespace BI

/-- the first-orthogonality check for a table `T` -/
def foCheck (T : ℕ → ℕ → ℤ × ℤ) : Bool := allF 9 (fun a => allF 9 (fun b =>
    sumF 120 (fun h : Fin 120 => zmulP (T a.val (clsN h).val) (T b.val (clsN (invTab h)).val)) ==
      if a = b then ((120 : ℤ), (0 : ℤ)) else (0, 0)))

/-- the Conv check (at the representatives) for a table `T` and a weight `W` -/
def convCheck (T : ℕ → ℕ → ℤ × ℤ) (W : ℤ) : Bool := allF 9 (fun a => allF 9 (fun b => allF 9 (fun c =>
    zmulP (T b.val 0) (sumF 120 (fun h : Fin 120 =>
      zmulP (T a.val (clsN (invTab h)).val) (T b.val (clsN (tab (invTab (repN c)) h)).val))) ==
      if a = b then zmulP (W, 0) (T b.val (clsN (invTab (repN c))).val) else (0, 0))))

theorem foCheck_paper : foCheck XPN = true := cert_firstOrth
theorem convCheck_paper : convCheck XPN 120 = true := cert_convAt

/-- control: `χ(g⁻¹) = star χ(g)` is false (`b = 2`, `g = g₁₀`: `φ` against `1 - φ`) -/
theorem inv_star_bad : ¬ ∀ (b : Fin 9) (g : BI), chiE b g⁻¹ = star (chiE b g) := by
  intro h
  have h1 := h 1 g10
  rw [chiE_inv] at h1
  have e : chiE 1 g10 = phiZ := by decide +kernel
  rw [e] at h1
  exact absurd h1 (by decide +kernel)

/-- control: the Galois-conjugate (star) table with the weights of `Ybar` is not `120 · 1` -/
theorem starTable_bad : ¬ ∀ a b : Fin 9,
    ∑ c : Fin 9, star (XE a c) * ((csz c : Z5) * XE b c) = if a = b then (120 : Z5) else 0 := by
  intro h
  have h1 := h 1 1
  revert h1
  decide +kernel

/-- over `K5`: `X.map star * Ybar ≠ 1` -/
theorem Xstar_mul_Ybar_ne_one : X.map star * Ybar ≠ 1 := by
  intro h
  apply starTable_bad
  intro a b
  have hab := congrFun (congrFun h a) b
  simp only [Matrix.mul_apply, Matrix.map_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BI_K,
    Matrix.one_apply] at hab
  apply iZ5_injective
  have h' : ∑ c, star (iZ5 (XE a c)) * ((csz c : K5) * iZ5 (XE b c)) = 120 * (if a = b then 1 else 0) := by
    rw [← hab, Finset.mul_sum]
    exact Finset.sum_congr rfl fun c _ => by ring
  simp only [map_sum, map_mul, map_natCast, iZ5_star, h']
  split_ifs <;> simp [iZ5_120]

/-- over `K5`: the inverse of the Galois-conjugate table is not `Ybar` -/
theorem Xstar_inv_ne_Ybar : (X.map star)⁻¹ ≠ Ybar := by
  intro h
  by_cases hd : IsUnit (X.map star).det
  · exact Xstar_mul_Ybar_ne_one (by rw [← h, Matrix.mul_nonsing_inv _ hd])
  · rw [Matrix.nonsing_inv_apply_not_isUnit _ hd] at h
    have h1 := Ybar_mul_Xsigma
    rw [← h, zero_mul] at h1
    exact zero_ne_one h1

/-- columns `[5]` and `[5']` exchanged -/
def swp (c : ℕ) : ℕ := if c = 5 then 6 else if c = 6 then 5 else c
def Tswap (b c : ℕ) : ℤ × ℤ := XPN b (swp c)

/-- the Galois-conjugate table: `[5] ↔ [5']`, `[10] ↔ [10']` -/
def gal (c : ℕ) : ℕ := if c = 5 then 6 else if c = 6 then 5 else if c = 7 then 8 else if c = 8 then 7 else c
def Tgal (b c : ℕ) : ℤ × ℤ := XPN b (gal c)

theorem swap_firstOrth_still : foCheck Tswap = true := by decide +kernel

theorem swap_conv_bad : convCheck Tswap 120 = false := by decide +kernel

theorem galTable_eq : allF 9 (fun b => allF 9 (fun c =>
    toZ5 (Tgal b.val c.val) == star (XE b c))) = true := by decide +kernel

theorem galTable_conv_still : convCheck Tgal 120 = true := by decide +kernel

theorem conv_wrongWeight_bad : convCheck XPN 60 = false := by decide +kernel

/-- the table with the single entry `χ₂([5])` changed from `φ⁻¹` to `-φ` -/
def Tbad (b c : ℕ) : ℤ × ℤ := if b = 1 ∧ c = 5 then (0, -1) else XPN b c

theorem firstOrth_wrongEntry_bad : foCheck Tbad = false := by decide +kernel

/-! ### The mathematical negations over `ℤ[φ]`

The completeness direction of the Boolean checks (`foCheck_of_forall`, `convCheck_of_forall`: the
loops are exact, so a table whose characters satisfy the statements over `ℤ[φ]` passes the check)
turns the checker-level controls above into negations of the statements themselves, in the form of
the 2T controls (`BT.Controls`): `swap_conv_bad_Z5`, `conv_wrongWeight_bad_Z5`,
`firstOrth_wrongEntry_bad_Z5`. The positive controls `foCheck_of_firstOrthE`,
`convCheck_of_convAtE` apply the two lemmas to the certified table (their hypotheses can hold). -/

theorem allN_of_forall {n : ℕ} {f : ℕ → Bool} (h : ∀ i < n, f i = true) : allN n f = true := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [allN, Bool.and_eq_true]
    exact ⟨h n (Nat.lt_succ_self n), ih fun i hi => h i (Nat.lt_succ_of_lt hi)⟩

theorem allF_of_forall {n : ℕ} {P : Fin n → Bool} (h : ∀ i, P i = true) : allF n P = true :=
  allN_of_forall fun i hi => by simp [hi, h]

theorem toZ5_inj {x y : ℤ × ℤ} (h : toZ5 x = toZ5 y) : x = y := by
  rw [toZ5_apply, toZ5_apply] at h
  exact Prod.ext (congrArg QuadraticAlgebra.re h) (congrArg QuadraticAlgebra.im h)

/-- completeness of `foCheck`: characters `ch` read from `T` that satisfy first orthogonality over
`ℤ[φ]` pass the check -/
theorem foCheck_of_forall (T : ℕ → ℕ → ℤ × ℤ) (ch : Fin 9 → BI → Z5)
    (hch : ∀ (b : Fin 9) (g : BI), ch b g = toZ5 (T b.val (clsN g).val))
    (h : ∀ a b : Fin 9, ∑ g : BI, ch a g * ch b g⁻¹ = if a = b then (120 : Z5) else 0) :
    foCheck T = true := by
  refine allF_of_forall fun a => allF_of_forall fun b => ?_
  rw [beq_iff_eq]
  apply toZ5_inj
  have e : toZ5 (sumF 120 (fun g : Fin 120 =>
      zmulP (T a.val (clsN g).val) (T b.val (clsN (invTab g)).val))) =
      ∑ g : BI, ch a g * ch b g⁻¹ := by
    rw [toZ5_sumF]
    refine Finset.sum_congr rfl fun g _ => ?_
    rw [toZ5_zmulP]
    exact congrArg₂ (· * ·) (hch a (g : BI)).symm (hch b (g : BI)⁻¹).symm
  rw [e, h a b]
  exact (toZ5_ite _ _ toZ5_120).symm

/-- completeness of `convCheck`: characters `ch` read from `T` that satisfy Conv at the
representatives over `ℤ[φ]`, with the weight `z = W`, pass the check -/
theorem convCheck_of_forall (T : ℕ → ℕ → ℤ × ℤ) (W : ℤ) (z : Z5) (hW : toZ5 (W, 0) = z)
    (ch : Fin 9 → BI → Z5)
    (hch : ∀ (b : Fin 9) (g : BI), ch b g = toZ5 (T b.val (clsN g).val))
    (h1 : ∀ b : Fin 9, ch b 1 = toZ5 (T b.val 0))
    (h : ∀ a b c : Fin 9, ch b 1 * ∑ g : BI, ch a g⁻¹ * ch b ((rep c)⁻¹ * g)
      = if a = b then z * ch b (rep c)⁻¹ else 0) :
    convCheck T W = true := by
  refine allF_of_forall fun a => allF_of_forall fun b => allF_of_forall fun c => ?_
  rw [beq_iff_eq]
  apply toZ5_inj
  have e : toZ5 (zmulP (T b.val 0) (sumF 120 (fun g : Fin 120 =>
      zmulP (T a.val (clsN (invTab g)).val) (T b.val (clsN (tab (invTab (repN c)) g)).val)))) =
      ch b 1 * ∑ g : BI, ch a g⁻¹ * ch b ((rep c)⁻¹ * g) := by
    rw [toZ5_zmulP, toZ5_sumF, h1 b]
    congr 1
    refine Finset.sum_congr rfl fun g _ => ?_
    rw [toZ5_zmulP]
    exact congrArg₂ (· * ·) (hch a (g : BI)⁻¹).symm (hch b ((rep c)⁻¹ * (show BI from g))).symm
  rw [e, h a b c]
  symm
  apply toZ5_ite
  rw [toZ5_zmulP, hW, hch]
  rfl

/-- positive control: `foCheck_of_forall` applies to the certified characters -/
theorem foCheck_of_firstOrthE : foCheck XPN = true :=
  foCheck_of_forall XPN chiE (fun b g => chiE_eq b g) firstOrthE

theorem chiE_one_eq (b : Fin 9) : chiE b 1 = toZ5 (XPN b.val 0) := chiE_eq b 1

/-- positive control: `convCheck_of_forall` applies to the certified characters -/
theorem convCheck_of_convAtE : convCheck XPN 120 = true :=
  convCheck_of_forall XPN 120 120 toZ5_120 chiE (fun b g => chiE_eq b g) chiE_one_eq convAtE

/-- the columns `[5] ↔ [5']` exchanged, on `Fin 9` -/
def swpF (c : Fin 9) : Fin 9 := if c = 5 then 6 else if c = 6 then 5 else c

/-- the characters of the table with the columns `[5] ↔ [5']` exchanged, over `ℤ[φ]` -/
def chs (b : Fin 9) (g : BI) : Z5 := XE b (swpF (cls g))

theorem chs_table : ∀ b c : Fin 9, XE b (swpF c) = toZ5 (Tswap b.val c.val) := by decide +kernel

theorem chs_eq (b : Fin 9) (g : BI) : chs b g = toZ5 (Tswap b.val (clsN g).val) :=
  chs_table b (cls g)

theorem chs_one (b : Fin 9) : chs b 1 = toZ5 (Tswap b.val 0) := chs_eq b 1

/-- control: the table with the columns `[5] ↔ [5']` exchanged does NOT satisfy Conv at the
representatives (`chs` keeps first orthogonality, `swap_firstOrth_still`) -/
theorem swap_conv_bad_Z5 : ¬ ∀ a b c : Fin 9,
    chs b 1 * ∑ h : BI, chs a h⁻¹ * chs b ((rep c)⁻¹ * h)
      = if a = b then (120 : Z5) * chs b (rep c)⁻¹ else 0 := by
  intro h
  have hc := convCheck_of_forall Tswap 120 120 toZ5_120 chs chs_eq chs_one h
  rw [swap_conv_bad] at hc
  exact Bool.false_ne_true hc

theorem toZ5_60 : toZ5 (60, 0) = (60 : Z5) := by decide +kernel

/-- control: Conv with `|G| = 120` replaced by `60` is FALSE for the certified characters -/
theorem conv_wrongWeight_bad_Z5 : ¬ ∀ a b c : Fin 9,
    chiE b 1 * ∑ h : BI, chiE a h⁻¹ * chiE b ((rep c)⁻¹ * h)
      = if a = b then (60 : Z5) * chiE b (rep c)⁻¹ else 0 := by
  intro h
  have hc := convCheck_of_forall XPN 60 60 toZ5_60 chiE (fun b g => chiE_eq b g) chiE_one_eq h
  rw [conv_wrongWeight_bad] at hc
  exact Bool.false_ne_true hc

/-- the table with the single entry `χ₂([5])` changed from `φ⁻¹` to `-φ`, over `ℤ[φ]` -/
def XEbad (b c : Fin 9) : Z5 := if b = 1 ∧ c = 5 then -phiZ else XE b c

def chiBad (b : Fin 9) (g : BI) : Z5 := XEbad b (cls g)

theorem XEbad_table : ∀ b c : Fin 9, XEbad b c = toZ5 (Tbad b.val c.val) := by decide +kernel

/-- the changed entry is a genuine change: `χ₂([5]) = φ⁻¹ ≠ -φ` -/
theorem XEbad_ne : XEbad 1 5 ≠ XE 1 5 := by decide +kernel

/-- control: the table with `χ₂([5]) = -φ` does NOT satisfy first orthogonality -/
theorem firstOrth_wrongEntry_bad_Z5 : ¬ ∀ a b : Fin 9,
    ∑ h : BI, chiBad a h * chiBad b h⁻¹ = if a = b then (120 : Z5) else 0 := by
  intro h
  have hc := foCheck_of_forall Tbad chiBad (fun b g => XEbad_table b (cls g)) h
  rw [firstOrth_wrongEntry_bad] at hc
  exact Bool.false_ne_true hc

end BI

end TypeECRC
