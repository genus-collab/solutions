module

public import TypeECRC.BT.Group
public import Mathlib.Algebra.Group.ConjFinite
public import Mathlib.GroupTheory.OrderOfElement
public import Mathlib.GroupTheory.Subgroup.Centralizer
public import Mathlib.SetTheory.Cardinal.Finite

/-!
# The conjugacy classes of 2T, in the paper's order

The order of `eq:E6classes` (main_E_backup.tex, ssec:E6defs):
`γ₀..γ₆ = {1}, {-1}, [4], [3], [3'], [6], [6']`, with representatives
`1, -1, i, c₃, c₃⁻¹, c₆, c₆⁻¹`, `c₃ = (-1+i+j+k)/2`, `c₆ = (1+i+j+k)/2` (`rep_q`).

* `cls : BT → Fin 7`, the class label; `isConj_iff_cls` (kernel certificate over all `24²` pairs).
* `rep : Fin 7 → BT`, the representatives, `cls_rep`.
* class sizes `(1,1,6,4,4,4,4)` (`classSize_eq`), centraliser orders `(24,24,4,6,6,6,6)`
  (`card_centralizer_rep`), element orders `(1,2,4,3,3,6,6)` (`orderOf_rep`),
  inversion on classes `[3] ↔ [3']`, `[6] ↔ [6']` (`cls_inv`).
* `rep_bijective`: `c ↦ ConjClasses.mk (rep c)` is a bijection `Fin 7 ≃ ConjClasses BT`
  (the data of a class labelling for the general layer), so `Nat.card (ConjClasses BT) = 7`.
-/

@[expose] public section

namespace TypeECRC

namespace BT

/-- class labels in the paper's order (quat survey labels relabelled by `[0,1,2,5,6,3,4]`) -/
def clsL : List (Fin 7) := [0, 1, 2, 2, 2, 2, 2, 2, 5, 6, 6, 5, 6, 5, 5, 6, 3, 4, 4, 3, 4, 3, 3, 4]

/-- the class label of an element, in the order {1}, {-1}, [4], [3], [3'], [6], [6'] -/
def cls (a : BT) : Fin 7 := clsL.getD (show Fin 24 from a).val 0

/-- representatives `1, -1, i, c₃, c₃⁻¹, c₆, c₆⁻¹` -/
def rep (c : Fin 7) : BT := (([0, 1, 2, 16, 23, 8, 15] : List (Fin 24)).getD c.val 0 : Fin 24)

/-- class sizes `(1,1,6,4,4,4,4)` -/
def csz (c : Fin 7) : ℕ := ([1, 1, 6, 4, 4, 4, 4] : List ℕ).getD c.val 0

/-- centraliser orders `(24,24,4,6,6,6,6)` -/
def cent (c : Fin 7) : ℕ := ([24, 24, 4, 6, 6, 6, 6] : List ℕ).getD c.val 0

/-- element orders `(1,2,4,3,3,6,6)` -/
def ord (c : Fin 7) : ℕ := ([1, 2, 4, 3, 3, 6, 6] : List ℕ).getD c.val 0

/-- the inversion map on class labels: `[3] ↔ [3']`, `[6] ↔ [6']` -/
def invc (c : Fin 7) : Fin 7 := ([0, 1, 2, 4, 3, 6, 5] : List (Fin 7)).getD c.val 0

/-- the representatives are the paper's quaternions -/
theorem rep_q : toQ (rep 0) = 1 ∧ toQ (rep 1) = -1 ∧ toQ (rep 2) = ⟨0, 1, 0, 0⟩ ∧
    toQ (rep 3) = ⟨-1/2, 1/2, 1/2, 1/2⟩ ∧ rep 4 = (rep 3)⁻¹ ∧
    toQ (rep 5) = ⟨1/2, 1/2, 1/2, 1/2⟩ ∧ rep 6 = (rep 5)⁻¹ := by decide +kernel

theorem cls_rep : ∀ c : Fin 7, cls (rep c) = c := by decide +kernel

/-- the class labels are the conjugacy classes (kernel certificate) -/
theorem isConj_iff_cls (a b : BT) : IsConj a b ↔ cls a = cls b := by
  have h : ∀ a b : BT, (∃ c : BT, c * a * c⁻¹ = b) ↔ cls a = cls b := by
    decide +kernel
  rw [isConj_iff]; exact h a b

theorem isConj_rep_iff (g : BT) (c : Fin 7) : IsConj g (rep c) ↔ cls g = c := by
  rw [isConj_iff_cls, cls_rep]

theorem cls_inv : ∀ a : BT, cls a⁻¹ = invc (cls a) := by decide +kernel

theorem rep_inv : ∀ c : Fin 7, cls (rep c)⁻¹ = invc c := by decide +kernel

/-- class sizes `(1,1,6,4,4,4,4)` -/
theorem classSize_eq (c : Fin 7) :
    (Finset.univ.filter fun g : BT => IsConj g (rep c)).card = csz c := by
  have h : ∀ c : Fin 7, (Finset.univ.filter fun g : BT => cls g = c).card = csz c := by
    decide +kernel
  rw [Finset.filter_congr (fun g _ => isConj_rep_iff g c)]
  exact h c

/-- centraliser orders `(24,24,4,6,6,6,6)` -/
theorem card_centralizer_rep (c : Fin 7) :
    Nat.card (Subgroup.centralizer {rep c}) = cent c := by
  have h : ∀ c : Fin 7, (Finset.univ.filter fun g : BT => g * rep c = rep c * g).card = cent c := by
    decide +kernel
  rw [← h c, ← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
  exact Nat.card_congr (Equiv.subtypeEquivRight (fun g => Subgroup.mem_centralizer_singleton_iff))

/-- `|class| · |centraliser| = 24` -/
theorem csz_mul_cent : ∀ c : Fin 7, csz c * cent c = 24 := by decide

/-- element orders `(1,2,4,3,3,6,6)` -/
theorem orderOf_rep (c : Fin 7) : orderOf (rep c) = ord c := by
  have hpos : ∀ c : Fin 7, 0 < ord c := by decide
  have h : ∀ c : Fin 7, rep c ^ ord c = 1 ∧ ∀ m < ord c, 0 < m → rep c ^ m ≠ 1 := by
    decide +kernel
  rw [orderOf_eq_iff (hpos c)]
  exact h c

/-- `c ↦ [rep c]` is a bijection `Fin 7 → ConjClasses BT` -/
theorem rep_bijective : Function.Bijective (fun c : Fin 7 => ConjClasses.mk (rep c)) := by
  constructor
  · intro c d h
    have h' : IsConj (rep c) (rep d) := ConjClasses.mk_eq_mk_iff_isConj.mp h
    rw [isConj_iff_cls, cls_rep, cls_rep] at h'
    exact h'
  · intro x
    obtain ⟨g, rfl⟩ := ConjClasses.mk_surjective x
    refine ⟨cls g, ConjClasses.mk_eq_mk_iff_isConj.mpr ?_⟩
    rw [isConj_iff_cls, cls_rep]

theorem card_conjClasses : Nat.card (ConjClasses BT) = 7 := by
  rw [← Nat.card_eq_of_bijective _ rep_bijective, Nat.card_eq_fintype_card, Fintype.card_fin]

/-- `#irreps = #classes` in the form used by the general layer: `card (Fin 7) = card (ConjClasses BT)` -/
theorem card_fin7_eq_card_conjClasses : Fintype.card (Fin 7) = Fintype.card (ConjClasses BT) :=
  Fintype.card_of_bijective rep_bijective

end BT

end TypeECRC
