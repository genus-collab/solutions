module

public import TypeECRC.BO.Group
public import Mathlib.Algebra.Group.ConjFinite
public import Mathlib.GroupTheory.OrderOfElement
public import Mathlib.GroupTheory.Subgroup.Centralizer
public import Mathlib.SetTheory.Cardinal.Finite

/-!
# The conjugacy classes of 2O, in the paper's order

The order of eq:E7w / lem:hgages (main_E_backup.tex, Sections 14, 17):
`γ₀..γ₇ = {1}, {-1}, [4], [3], [6], [8], [8'], [4']`, with the paper's descriptions (Section 17,
"The group"): `[4] = {±i, ±j, ±k}`, `[3]` and `[6]` the elements `(-1±i±j±k)/2`, resp. `(1±i±j±k)/2`,
`[8]` and `[8']` the elements `(1±e)/√2`, resp. `(-1±e)/√2`, `e ∈ {i,j,k}`, and `[4']` the twelve
`(±e_a±e_b)/√2`, `e_a ≠ e_b ∈ {i,j,k}`. The paper does not name representatives for 2O; this file
takes `1, -1, i, (-1+i+j+k)/2, (1+i+j+k)/2, (1+i)/√2, (-1+i)/√2, (i+j)/√2` (`rep_x`, doubled).

* `cls : BO → Fin 8`, the class label, read off the real part (`cls_re`); `isConj_iff_cls` from
  two kernel certificates: `cls` is conjugation invariant (`cls_conj`, all `48²` pairs) and every
  element is conjugate to its representative by an explicit conjugator (`conj_rep`).
* class sizes `(1,1,6,8,8,6,6,12)` (`classSize_eq`), centraliser orders `(48,48,8,6,6,8,8,4)`
  (`card_centralizer_rep`), element orders `(1,2,4,3,6,8,8,4)` (`orderOf_rep`);
* every class is self-inverse: `cls_inv : cls g⁻¹ = cls g` (`invc = id`);
* `rep_bijective`, so `Nat.card (ConjClasses BO) = 8`.
-/

@[expose] public section

namespace TypeECRC

namespace BO

/-- class labels in the paper's order `{1},{-1},[4],[3],[6],[8],[8'],[4']` -/
def clsL : List (Fin 8) :=
  [0, 1, 2, 2, 2, 2, 2, 2, 4, 4, 4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 5, 5, 6, 6, 5, 5, 6, 6, 5, 5, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7]

/-- the class label of an element -/
def cls (a : BO) : Fin 8 := clsL.getD (show Fin 48 from a).val 0

/-- representatives `1, -1, i, (-1+i+j+k)/2, (1+i+j+k)/2, (1+i)/√2, (-1+i)/√2, (i+j)/√2` -/
def rep (c : Fin 8) : BO := (([0, 1, 2, 16, 8, 24, 26, 36] : List (Fin 48)).getD c.val 0 : Fin 48)

/-- class sizes `(1,1,6,8,8,6,6,12)` -/
def csz (c : Fin 8) : ℕ := ([1, 1, 6, 8, 8, 6, 6, 12] : List ℕ).getD c.val 0

/-- centraliser orders `(48,48,8,6,6,8,8,4)` -/
def cent (c : Fin 8) : ℕ := ([48, 48, 8, 6, 6, 8, 8, 4] : List ℕ).getD c.val 0

/-- element orders `(1,2,4,3,6,8,8,4)` -/
def ord (c : Fin 8) : ℕ := ([1, 2, 4, 3, 6, 8, 8, 4] : List ℕ).getD c.val 0

/-- the representatives, doubled (`x48 (rep c) = 2 γ_c`, `r2E = √2`) -/
theorem rep_x : x48 (rep 0) = ⟨2, 0, 0, 0⟩ ∧ x48 (rep 1) = ⟨-2, 0, 0, 0⟩ ∧
    x48 (rep 2) = ⟨0, 2, 0, 0⟩ ∧ x48 (rep 3) = ⟨-1, 1, 1, 1⟩ ∧ x48 (rep 4) = ⟨1, 1, 1, 1⟩ ∧
    x48 (rep 5) = ⟨r2E, r2E, 0, 0⟩ ∧ x48 (rep 6) = ⟨-r2E, r2E, 0, 0⟩ ∧
    x48 (rep 7) = ⟨0, r2E, r2E, 0⟩ := by decide +kernel

/-- the doubled real part `2 Re g ∈ {2, -2, 0, -1, 1, √2, -√2, 0}` determines the class, apart from
`[4]` / `[4']` (distinguished by the coordinates: integral for `[4]`, multiples of `√2` for `[4']`) -/
def reL : Fin 8 → EO := ![2, -2, 0, -1, 1, r2E, -r2E, 0]

theorem cls_re : ∀ g : BO, (x48 g).re = reL (cls g) := by decide +kernel

theorem cls_rep : ∀ c : Fin 8, cls (rep c) = c := by decide +kernel

/-- conjugators: `conjOf a * rep (cls a) * (conjOf a)⁻¹ = a` -/
def conjL : List (Fin 48) :=
  [0, 0, 0, 4, 8, 11, 10, 9, 0, 25, 24, 2, 29, 4, 6, 37, 0, 25, 24, 2, 29, 4, 6, 37, 0, 4, 0, 4, 8, 11, 8, 11, 10, 9, 10, 9, 0, 2, 4, 6, 15, 9, 10, 12, 8, 14, 11, 13]

def conjOf (a : BO) : BO := (conjL.getD (show Fin 48 from a).val 0 : Fin 48)

theorem cls_conj : ∀ a c : BO, cls (c * a * c⁻¹) = cls a := by decide +kernel

theorem conj_rep : ∀ a : BO, conjOf a * rep (cls a) * (conjOf a)⁻¹ = a := by decide +kernel

/-- the class labels are the conjugacy classes -/
theorem isConj_iff_cls (a b : BO) : IsConj a b ↔ cls a = cls b := by
  rw [isConj_iff]
  constructor
  · rintro ⟨c, rfl⟩; exact (cls_conj a c).symm
  · intro h
    have ha := conj_rep a
    have hb := conj_rep b
    rw [h] at ha
    generalize conjOf a = p at ha
    generalize conjOf b = q at hb
    generalize rep (cls b) = r at ha hb
    subst ha hb
    exact ⟨q * p⁻¹, by group⟩

theorem isConj_rep_iff (g : BO) (c : Fin 8) : IsConj g (rep c) ↔ cls g = c := by
  rw [isConj_iff_cls, cls_rep]

/-- every class is self-inverse -/
theorem cls_inv : ∀ a : BO, cls a⁻¹ = cls a := by decide +kernel

theorem rep_inv (c : Fin 8) : cls (rep c)⁻¹ = c := by rw [cls_inv, cls_rep]

/-- class sizes `(1,1,6,8,8,6,6,12)` -/
theorem classSize_eq (c : Fin 8) :
    (Finset.univ.filter fun g : BO => IsConj g (rep c)).card = csz c := by
  have h : ∀ c : Fin 8, (Finset.univ.filter fun g : BO => cls g = c).card = csz c := by
    decide +kernel
  rw [Finset.filter_congr (fun g _ => isConj_rep_iff g c)]
  exact h c

/-- centraliser orders `(48,48,8,6,6,8,8,4)` -/
theorem card_centralizer_rep (c : Fin 8) :
    Nat.card (Subgroup.centralizer {rep c}) = cent c := by
  have h : ∀ c : Fin 8, (Finset.univ.filter fun g : BO => g * rep c = rep c * g).card = cent c := by
    decide +kernel
  rw [← h c, ← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
  exact Nat.card_congr (Equiv.subtypeEquivRight (fun g => Subgroup.mem_centralizer_singleton_iff))

/-- `|class| · |centraliser| = 48` -/
theorem csz_mul_cent : ∀ c : Fin 8, csz c * cent c = 48 := by decide

/-- element orders `(1,2,4,3,6,8,8,4)` -/
theorem orderOf_rep (c : Fin 8) : orderOf (rep c) = ord c := by
  have hpos : ∀ c : Fin 8, 0 < ord c := by decide
  have h : ∀ c : Fin 8, rep c ^ ord c = 1 ∧ ∀ m < ord c, 0 < m → rep c ^ m ≠ 1 := by
    decide +kernel
  rw [orderOf_eq_iff (hpos c)]
  exact h c

/-- the orders of the paper's generators: `4, 6, 8` -/
theorem orderOf_gen : orderOf (gen 0) = 4 ∧ orderOf (gen 1) = 6 ∧ orderOf (gen 2) = 8 := by
  have h0 : gen 0 = rep 2 := rfl
  have h1 : gen 1 = rep 4 := rfl
  have h2 : gen 2 = rep 5 := rfl
  rw [h0, h1, h2, orderOf_rep, orderOf_rep, orderOf_rep]
  exact ⟨rfl, rfl, rfl⟩

/-- `c ↦ [rep c]` is a bijection `Fin 8 → ConjClasses BO` -/
theorem rep_bijective : Function.Bijective (fun c : Fin 8 => ConjClasses.mk (rep c)) := by
  constructor
  · intro c d h
    have h' : IsConj (rep c) (rep d) := ConjClasses.mk_eq_mk_iff_isConj.mp h
    rw [isConj_iff_cls, cls_rep, cls_rep] at h'
    exact h'
  · intro x
    obtain ⟨g, rfl⟩ := ConjClasses.mk_surjective x
    refine ⟨cls g, ConjClasses.mk_eq_mk_iff_isConj.mpr ?_⟩
    rw [isConj_iff_cls, cls_rep]

theorem card_conjClasses : Nat.card (ConjClasses BO) = 8 := by
  rw [← Nat.card_eq_of_bijective _ rep_bijective, Nat.card_eq_fintype_card, Fintype.card_fin]

/-- `#irreps = #classes` in the form used by the general layer -/
theorem card_fin8_eq_card_conjClasses : Fintype.card (Fin 8) = Fintype.card (ConjClasses BO) :=
  Fintype.card_of_bijective rep_bijective

end BO

end TypeECRC
