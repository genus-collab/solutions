module

public import TypeECRC.BO.CharTable

/-!
# Negative controls for the 2O certificates

Each control is a theorem `¬ (...)` (or `≠`) proved by `decide +kernel` or from it: the corresponding
certificate statement is FALSE for the perturbed data, so the certificates are not vacuous.

* `inv_star_bad`: `χ(g⁻¹) = star χ(g)` is false for 2O: `star` on `ℚ(√2)` is the Galois conjugation,
  not the involution corresponding to complex conjugation via `embCO` (that one is `σ = id`,
  `embCO_conj`; the correct statement is `BO.CharTable.inv_self`).
* `starTable_bad` (over `EO`) and `Xstar_mul_Ybar_ne_one` (over `KO`): the Galois-conjugated table
  `X.map star` with the weights of `Ybar` is not the identity, i.e. using `star` in place of `σ` in
  the conjugate-table product fails. (For 2O the "unconjugated" table IS the conjugate table,
  `X_map_sigma`, so the 2T control `noconj_bad` has no 2O analogue; this is its replacement.)
* `swap_firstOrth_still` / `swap_conv_bad`: swapping the columns `[3] ↔ [6]` (equal sizes 8) keeps first
  orthogonality but breaks Conv: Conv (which uses the multiplication of 2O) pins the class order.
* `starTable_conv_still`: the Galois-conjugate table (columns `[8] ↔ [8']`, i.e. rows `2 ↔ 2'`) passes
  Conv and first orthogonality as well: no certificate with integral right-hand side separates the
  two; the label `2` is pinned by `χ_2 = trace` of the defining representation (`BO.Rep`) under D2.
* `conv_wrongWeight_bad`: Conv with `|G|` replaced by `24` fails.
* `firstOrth_wrongEntry_bad`: changing the single entry `χ_2([8]) = √2` to `-√2` breaks first
  orthogonality.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BO

/-- control: `χ(g⁻¹) = star χ(g)` fails (`star` = Galois conjugation `√2 ↦ -√2`) -/
theorem inv_star_bad : ¬ ∀ (b : Fin 8) (g : BO), chiE b g⁻¹ = star (chiE b g) := by decide +kernel

/-- control: the Galois-conjugated table with the weights of `Ybar` is not the identity (scaled) -/
theorem starTable_bad : ¬ ∀ a b : Fin 8,
    ∑ c : Fin 8, star (XE a c) * ((csz c : EO) * XE b c) = if a = b then (48 : EO) else 0 := by
  decide +kernel

/-- over `KO`: `X.map star * Ybar ≠ 1` -/
theorem Xstar_mul_Ybar_ne_one : X.map star * Ybar ≠ 1 := by
  intro h
  apply starTable_bad
  intro a b
  have hab := congrFun (congrFun h a) b
  simp only [Matrix.mul_apply, Matrix.map_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BO_K,
    Matrix.one_apply] at hab
  apply iO_injective
  have h' : ∑ c, star (iO (XE a c)) * ((csz c : KO) * iO (XE b c)) =
      48 * (if a = b then 1 else 0) := by
    rw [← hab, Finset.mul_sum]
    exact Finset.sum_congr rfl fun c _ => by ring
  simp only [map_sum, map_mul, map_natCast, iO_star, h']
  split_ifs <;> simp [iO_48]

/-- over `KO`: `(X.map star)⁻¹ ≠ Ybar` (the conjugate table is `X.map σ`, `σ = id`, not `X.map star`) -/
theorem Xstar_inv_ne_Ybar : (X.map star)⁻¹ ≠ Ybar := by
  intro h
  by_cases hu : IsUnit (X.map star).det
  · apply Xstar_mul_Ybar_ne_one
    rw [← h]
    exact Matrix.mul_nonsing_inv _ hu
  · rw [Matrix.nonsing_inv_apply_not_isUnit _ hu] at h
    have h00 := congrArg (fun M => M 0 0) h
    simp only [Matrix.zero_apply] at h00
    rw [Ybar, chi_rep, classSize_eq_csz, card_BO_K] at h00
    have hX : XE 0 0 = 1 := rfl
    have hc : csz 0 = 1 := rfl
    rw [hX, map_one, hc] at h00
    norm_num at h00

/-- columns `[3]` and `[6]` swapped (both of size 8) -/
def swp (c : Fin 8) : Fin 8 := ([0, 1, 2, 4, 3, 5, 6, 7] : List (Fin 8)).getD c.val 0
def chs (b : Fin 8) (g : BO) : EO := XE b (swp (cls g))

theorem swap_firstOrth_still : ∀ a b : Fin 8,
    ∑ h : BO, chs a h * chs b h⁻¹ = if a = b then (48 : EO) else 0 := by decide +kernel

theorem swap_conv_bad : ¬ ∀ a b k : Fin 8,
    chs b 1 * ∑ h : BO, chs a h⁻¹ * chs b ((rep k)⁻¹ * h)
      = if a = b then (48 : EO) * chs b (rep k)⁻¹ else 0 := by decide +kernel

/-- the Galois-conjugate table: `[8] ↔ [8']` -/
def swp2 (c : Fin 8) : Fin 8 := ([0, 1, 2, 3, 4, 6, 5, 7] : List (Fin 8)).getD c.val 0
def chs2 (b : Fin 8) (g : BO) : EO := XE b (swp2 (cls g))

theorem starTable_eq : ∀ (b : Fin 8) (g : BO), chs2 b g = star (chiE b g) := by decide +kernel

theorem starTable_firstOrth_still : ∀ a b : Fin 8,
    ∑ h : BO, chs2 a h * chs2 b h⁻¹ = if a = b then (48 : EO) else 0 := by decide +kernel

theorem starTable_conv_still : ∀ a b k : Fin 8,
    chs2 b 1 * ∑ h : BO, chs2 a h⁻¹ * chs2 b ((rep k)⁻¹ * h)
      = if a = b then (48 : EO) * chs2 b (rep k)⁻¹ else 0 := by decide +kernel

/-- control: Conv with the wrong weight `24` in place of `|G| = 48` -/
theorem conv_wrongWeight_bad : ¬ ∀ a b k : Fin 8,
    chiE b 1 * ∑ h : BO, chiE a h⁻¹ * chiE b ((rep k)⁻¹ * h)
      = if a = b then (24 : EO) * chiE b (rep k)⁻¹ else 0 := by decide +kernel

/-- the table with the single entry `χ_2([8])` changed from `√2` to `-√2` -/
def XEbad : Matrix (Fin 8) (Fin 8) EO := fun b c => if b = 2 ∧ c = 5 then -r2E else XE b c
def chiBad (b : Fin 8) (g : BO) : EO := XEbad b (cls g)

theorem firstOrth_wrongEntry_bad : ¬ ∀ a b : Fin 8,
    ∑ h : BO, chiBad a h * chiBad b h⁻¹ = if a = b then (48 : EO) else 0 := by decide +kernel

end BO

end TypeECRC
