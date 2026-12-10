module

public import TypeECRC.BT.CharTable

/-!
# Negative controls for the 2T certificates

Each control is a theorem `¬ (...)` proved by `decide +kernel`: the corresponding certificate
statement is FALSE for the perturbed data, so the certificates are not vacuous.

* `noconj_bad`: the unconjugated table times the same weights is not `24 · 1`
  (`χ⁻¹ ≠ (χ̄)⁻¹`, the point of M1); over `K`: `X_mul_Ybar_ne_one`, `X_inv_ne_Ybar`.
* `swap_firstOrth_still` / `swap_conv_bad`: swapping only the columns `[3] ↔ [3']` keeps first
  orthogonality (equal class sizes, stable under inversion) but breaks Conv. Hence Conv (which
  uses the multiplication of 2T) is needed to pin the class order (critic finding 2).
* `starTable_conv_still`: the Galois-conjugate table (simultaneous swap `[3] ↔ [3']`, `[6] ↔ [6']`,
  i.e. rows `1' ↔ 1''`, `2' ↔ 2''`) satisfies Conv as well: no certificate with integral
  right-hand side separates the two; the labelling is the convention `χ_{1'}(c₃) = ω`.
* `conv_wrongWeight_bad`: Conv with `|G|` replaced by `12` fails.
* `firstOrth_wrongEntry_bad`: changing the single entry `χ_{1'}(c₃) = ω` to `ω²` breaks first
  orthogonality.
-/

@[expose] public section

namespace TypeECRC

namespace BT

/-- control: the UNconjugated table with the weights of `Ybar` is not the identity (scaled) -/
theorem noconj_bad : ¬ ∀ a b : Fin 7,
    ∑ c : Fin 7, XE a c * ((csz c : E) * XE b c) = if a = b then (24 : E) else 0 := by
  decide +kernel

/-- over `K`: `X * Ybar ≠ 1` -/
theorem X_mul_Ybar_ne_one : X * Ybar ≠ 1 := by
  intro h
  apply noconj_bad
  intro a b
  have hab := congrFun (congrFun h a) b
  simp only [Matrix.mul_apply, X, Ybar, chi_rep, classSize_eq_csz, card_BT_K,
    Matrix.one_apply] at hab
  apply iE_injective
  have h' : ∑ c, iE (XE a c) * ((csz c : K) * iE (XE b c)) = 24 * (if a = b then 1 else 0) := by
    rw [← hab, Finset.mul_sum]
    exact Finset.sum_congr rfl fun c _ => by ring
  simp only [map_sum, map_mul, map_natCast, h']
  split_ifs <;> simp [iE_24]

/-- over `K`: the inverse of the character table is not `Ybar` (it is `Y`, `X_inv`) -/
theorem X_inv_ne_Ybar : X⁻¹ ≠ Ybar := by
  intro h
  apply X_mul_Ybar_ne_one
  rw [← h, X_inv, X_mul_Y]

/-- columns `[3]` and `[3']` swapped -/
def swp (c : Fin 7) : Fin 7 := ([0, 1, 2, 4, 3, 5, 6] : List (Fin 7)).getD c.val 0
def chs (b : Fin 7) (g : BT) : E := XE b (swp (cls g))

theorem swap_firstOrth_still : ∀ a b : Fin 7,
    ∑ h : BT, chs a h * chs b h⁻¹ = if a = b then (24 : E) else 0 := by decide +kernel

theorem swap_conv_bad : ¬ ∀ a b k : Fin 7,
    chs b 1 * ∑ h : BT, chs a h⁻¹ * chs b ((rep k)⁻¹ * h)
      = if a = b then (24 : E) * chs b (rep k)⁻¹ else 0 := by decide +kernel

/-- the Galois-conjugate table: `[3] ↔ [3']` and `[6] ↔ [6']` -/
def swp2 (c : Fin 7) : Fin 7 := ([0, 1, 2, 4, 3, 6, 5] : List (Fin 7)).getD c.val 0
def chs2 (b : Fin 7) (g : BT) : E := XE b (swp2 (cls g))

theorem starTable_eq : ∀ (b : Fin 7) (g : BT), chs2 b g = star (chiE b g) := by decide +kernel

theorem starTable_conv_still : ∀ a b k : Fin 7,
    chs2 b 1 * ∑ h : BT, chs2 a h⁻¹ * chs2 b ((rep k)⁻¹ * h)
      = if a = b then (24 : E) * chs2 b (rep k)⁻¹ else 0 := by decide +kernel

/-- control: Conv with the wrong weight `12` in place of `|G| = 24` -/
theorem conv_wrongWeight_bad : ¬ ∀ a b k : Fin 7,
    chiE b 1 * ∑ h : BT, chiE a h⁻¹ * chiE b ((rep k)⁻¹ * h)
      = if a = b then (12 : E) * chiE b (rep k)⁻¹ else 0 := by decide +kernel

/-- the table with the single entry `χ_{1'}(c₃)` changed from `ω` to `ω²` -/
def XEbad : Matrix (Fin 7) (Fin 7) E := fun b c => if b = 1 ∧ c = 3 then w2E else XE b c
def chiBad (b : Fin 7) (g : BT) : E := XEbad b (cls g)

theorem firstOrth_wrongEntry_bad : ¬ ∀ a b : Fin 7,
    ∑ h : BT, chiBad a h * chiBad b h⁻¹ = if a = b then (24 : E) else 0 := by decide +kernel

end BT

end TypeECRC
