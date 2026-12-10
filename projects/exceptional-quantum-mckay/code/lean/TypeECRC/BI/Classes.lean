module

public import TypeECRC.BI.Group
public import Mathlib.Algebra.Group.ConjFinite
public import Mathlib.GroupTheory.OrderOfElement
public import Mathlib.GroupTheory.Subgroup.Centralizer
public import Mathlib.SetTheory.Cardinal.Finite

/-!
# The conjugacy classes of 2I, in the paper's order

The order of eq:E8classes (main_E_backup.tex, ssec:E8defs):
`γ₀..γ₈ = {1}, {-1}, [4], [3], [6], [5], [5'], [10], [10']`, with representatives
`1, -1, i, c₃, c₆, g₁₀², g₁₀⁴, g₁₀, g₁₀³` (`rep_eq`, `rep_q`).

* `cls : BI → Fin 9`, the class label; `isConj_iff_cls`: `cls` is invariant under conjugation by
  the three generators (`cert_conjGen`, 360 lookups) hence by every element (`closure_gens'`), and
  every `a` is conjugate to `rep (cls a)` by the explicit conjugator `witN a` (`cert_wit`).
* `rep : Fin 9 → BI`, `cls_rep`; class sizes `(1,1,30,20,20,12,12,12,12)` (`classSize_eq`),
  centraliser orders `(120,120,4,6,6,10,10,10,10)` (`card_centralizer_rep`), element orders
  `(1,2,4,3,6,5,5,10,10)` (`orderOf_rep`).
* every class is self-inverse: `invc = id` (`cls_inv`, `invc_eq_id`).
* `rep_bijective`: `c ↦ ConjClasses.mk (rep c)` is a bijection `Fin 9 ≃ ConjClasses BI`.
-/

@[expose] public section

namespace TypeECRC

open BICert BIData

namespace BI

/-- the class label of an element, in the order {1},{-1},[4],[3],[6],[5],[5'],[10],[10'] -/
def cls (a : BI) : Fin 9 := clsN a

/-- representatives `1, -1, i, c₃, c₆, g₁₀², g₁₀⁴, g₁₀, g₁₀³` -/
def rep (c : Fin 9) : BI := repN c

/-- class sizes `(1,1,30,20,20,12,12,12,12)` -/
def csz (c : Fin 9) : ℕ := ![1, 1, 30, 20, 20, 12, 12, 12, 12] c

/-- centraliser orders `(120,120,4,6,6,10,10,10,10)` -/
def cent (c : Fin 9) : ℕ := ![120, 120, 4, 6, 6, 10, 10, 10, 10] c

/-- element orders `(1,2,4,3,6,5,5,10,10)` -/
def ord (c : Fin 9) : ℕ := ![1, 2, 4, 3, 6, 5, 5, 10, 10] c

/-- the inversion map on class labels: the identity (every class of 2I is self-inverse) -/
def invc (c : Fin 9) : Fin 9 := c

theorem invc_eq_id : invc = id := rfl

/-- the representatives are the paper's elements -/
theorem rep_eq : rep 0 = 1 ∧ rep 2 = gi ∧ rep 3 = c3 ∧ rep 4 = c6 ∧ rep 5 = g10 ^ 2 ∧
    rep 6 = g10 ^ 4 ∧ rep 7 = g10 ∧ rep 8 = g10 ^ 3 ∧ rep 1 = gi ^ 2 := by decide +kernel

/-- `-1` is the quaternion `-1` -/
theorem toQ_rep_one : toQ (rep 1) = -1 := by
  have h : raw (rep 1) = ⟨-2, 0, 0, 0, 0, 0, 0, 0⟩ := by decide +kernel
  simp only [toQ, toQF, q2, h, R8.toH, qmap5, iZ5_mk]
  refine QuaternionAlgebra.ext ?_ ?_ ?_ ?_ <;> refine QuadraticAlgebra.ext ?_ ?_ <;> norm_num

theorem cls_rep : ∀ c : Fin 9, cls (rep c) = c := by decide +kernel

/-! ## Kernel certificates -/

/-- `cls (g a g⁻¹) = cls a` for the three generators `g` (360 lookups) -/
theorem cert_conjGen : allN 120 (fun a => allN 3 (fun k =>
    clsNN (tabNN (tabNN (gidx k) a) (invNN (gidx k))) == clsNN a)) = true := by decide +kernel

/-- `witN a · γ_(cls a) · (witN a)⁻¹ = a` -/
theorem cert_wit : allF 120 (fun a =>
    tab (tab (witN a) (repN (clsN a))) (invTab (witN a)) == a) = true := by decide +kernel

/-- every class is self-inverse -/
theorem cert_clsInv : allF 120 (fun a => clsN (invTab a) == clsN a) = true := by decide +kernel

/-- class sizes -/
theorem cert_csz : allF 9 (fun c => sumF 120 (fun g => if clsN g = c then 1 else 0) == csz c) = true := by
  decide +kernel

/-- centraliser orders -/
theorem cert_cent : allF 9 (fun c =>
    sumF 120 (fun g => if tab g (repN c) = tab (repN c) g then 1 else 0) == cent c) = true := by
  decide +kernel

/-! ## Consequences -/

theorem cls_conj_gen (a : BI) (k : ℕ) : cls (of (gF k) * a * (of (gF k))⁻¹) = cls a := by
  obtain ⟨j, hj, hk⟩ := gidx_red k
  have h := allN_true (allN_true cert_conjGen (show Fin 120 from a).val (show Fin 120 from a).isLt) j hj
  simp only [beq_iff_eq] at h
  rw [show gF k = gF j from Fin.ext hk]
  exact Fin.ext h

theorem cls_conj (c a : BI) : cls (c * a * c⁻¹) = cls a := by
  have hc : c ∈ Subgroup.closure ({gi, c6, g10} : Set BI) := by rw [closure_gens']; trivial
  induction hc using Subgroup.closure_induction generalizing a with
  | mem x hx =>
    rcases hx with rfl | rfl | rfl
    · exact cls_conj_gen a 0
    · exact cls_conj_gen a 1
    · exact cls_conj_gen a 2
  | one => simp
  | mul x y _ _ hx hy =>
    rw [show x * y * a * (x * y)⁻¹ = x * (y * a * y⁻¹) * x⁻¹ by group, hx, hy]
  | inv x _ hx =>
    have h := hx (x⁻¹ * a * x⁻¹⁻¹)
    rw [show x * (x⁻¹ * a * x⁻¹⁻¹) * x⁻¹ = a by group] at h
    exact h.symm

theorem wit_conj (a : BI) : of (witN a) * rep (cls a) * (of (witN a))⁻¹ = a := by
  have h : tab (tab (witN a) (repN (clsN a))) (invTab (witN a)) = (show Fin 120 from a) :=
    (beq_iff_eq (α := Fin 120)).mp (allF_true cert_wit a)
  exact h

/-- the class labels are the conjugacy classes -/
theorem isConj_iff_cls (a b : BI) : IsConj a b ↔ cls a = cls b := by
  constructor
  · intro h
    obtain ⟨c, rfl⟩ := isConj_iff.mp h
    exact (cls_conj c a).symm
  · intro h
    have ha : IsConj (rep (cls a)) a := isConj_iff.mpr ⟨of (witN a), wit_conj a⟩
    have hb : IsConj (rep (cls b)) b := isConj_iff.mpr ⟨of (witN b), wit_conj b⟩
    rw [h] at ha
    exact ha.symm.trans hb

theorem isConj_rep_iff (g : BI) (c : Fin 9) : IsConj g (rep c) ↔ cls g = c := by
  rw [isConj_iff_cls, cls_rep]

theorem cls_inv (a : BI) : cls a⁻¹ = invc (cls a) := by
  have h : clsN (invTab a) = clsN a := (beq_iff_eq (α := Fin 9)).mp (allF_true cert_clsInv a)
  exact h

theorem rep_inv (c : Fin 9) : cls (rep c)⁻¹ = invc c := by rw [cls_inv, cls_rep]

/-- class sizes `(1,1,30,20,20,12,12,12,12)` -/
theorem classSize_eq (c : Fin 9) :
    (Finset.univ.filter fun g : BI => IsConj g (rep c)).card = csz c := by
  have h := allF_true cert_csz c
  simp only [beq_iff_eq, sumF_eq] at h
  rw [Finset.filter_congr (fun g _ => isConj_rep_iff g c), Finset.card_filter]
  exact h

/-- centraliser orders `(120,120,4,6,6,10,10,10,10)` -/
theorem card_centralizer_rep (c : Fin 9) :
    Nat.card (Subgroup.centralizer {rep c}) = cent c := by
  have h := allF_true cert_cent c
  simp only [beq_iff_eq, sumF_eq] at h
  have h' : (Finset.univ.filter fun g : BI => g * rep c = rep c * g).card = cent c := by
    rw [Finset.card_filter]; exact h
  rw [← h', ← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
  exact Nat.card_congr (Equiv.subtypeEquivRight (fun g => Subgroup.mem_centralizer_singleton_iff))

/-- `|class| · |centraliser| = 120` -/
theorem csz_mul_cent : ∀ c : Fin 9, csz c * cent c = 120 := by decide

/-- element orders `(1,2,4,3,6,5,5,10,10)` -/
theorem orderOf_rep (c : Fin 9) : orderOf (rep c) = ord c := by
  have hpos : ∀ c : Fin 9, 0 < ord c := by decide
  have h : ∀ c : Fin 9, rep c ^ ord c = 1 ∧ ∀ m < ord c, 0 < m → rep c ^ m ≠ 1 := by
    decide +kernel
  rw [orderOf_eq_iff (hpos c)]
  exact h c

/-- the generators have orders 4, 6, 10 -/
theorem orderOf_gens : orderOf gi = 4 ∧ orderOf c6 = 6 ∧ orderOf g10 = 10 := by
  obtain ⟨_, h2, _, h4, _, _, h7, _, _⟩ := rep_eq
  refine ⟨?_, ?_, ?_⟩
  · rw [← h2, orderOf_rep]; rfl
  · rw [← h4, orderOf_rep]; rfl
  · rw [← h7, orderOf_rep]; rfl

/-- `c ↦ [rep c]` is a bijection `Fin 9 → ConjClasses BI` -/
theorem rep_bijective : Function.Bijective (fun c : Fin 9 => ConjClasses.mk (rep c)) := by
  constructor
  · intro c d h
    have h' : IsConj (rep c) (rep d) := ConjClasses.mk_eq_mk_iff_isConj.mp h
    rw [isConj_iff_cls, cls_rep, cls_rep] at h'
    exact h'
  · intro x
    obtain ⟨g, rfl⟩ := ConjClasses.mk_surjective x
    refine ⟨cls g, ConjClasses.mk_eq_mk_iff_isConj.mpr ?_⟩
    rw [isConj_iff_cls, cls_rep]

theorem card_conjClasses : Nat.card (ConjClasses BI) = 9 := by
  rw [← Nat.card_eq_of_bijective _ rep_bijective, Nat.card_eq_fintype_card, Fintype.card_fin]

/-- `#irreps = #classes` in the form used by the general layer -/
theorem card_fin9_eq_card_conjClasses : Fintype.card (Fin 9) = Fintype.card (ConjClasses BI) :=
  Fintype.card_of_bijective rep_bijective

end BI

end TypeECRC
