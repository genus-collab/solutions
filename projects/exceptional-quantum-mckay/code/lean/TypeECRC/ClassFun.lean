module

public import Mathlib.Algebra.Group.ConjFinite
public import Mathlib.GroupTheory.Index
public import Mathlib.Algebra.BigOperators.Group.Finset.Basic
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Tactic.Group

/-!
# Class functions and labelled conjugacy classes (stage 2, S2.1-S2.2)

General finite-group layer of the M1 pilot (PLAN.txt 1.2, file `ClassFun.lean`).

* `IsClassFn f` : `f` is constant on conjugacy classes (values in any type).
* `ClassData G C` : an explicit labelling of the conjugacy classes of `G` by an index type `C`,
  i.e. representatives `rep : C → G` such that `c ↦ ConjClasses.mk (rep c)` is a bijection.
  For a general group take `ClassData.ofConjClasses`; for 2T the index type is `Fin 7` with the
  paper's representatives (stage 3).
* `classSize D c = #{g | IsConj g (rep c)}` (computable when `G` has decidable equality).
* S2.1 `sum_classFn` : `∑ g, F g = ∑ c, classSize c • F (rep c)` for a class function `F`.
* S2.2 `classSize_mul_card_centralizer` : `classSize c * |C_G(rep c)| = |G|`.
-/

@[expose] public section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

namespace TypeECRC

variable {G : Type*} [Group G]

/-- A class function: constant on conjugacy classes. -/
def IsClassFn {R : Type*} (f : G → R) : Prop := ∀ g h : G, f (h * g * h⁻¹) = f g

namespace IsClassFn

variable {R S : Type*} {f f' : G → R}

lemma eq_of_isConj (hf : IsClassFn f) {a b : G} (h : IsConj a b) : f a = f b := by
  obtain ⟨c, rfl⟩ := isConj_iff.mp h
  exact (hf a c).symm

lemma of_isConj (h : ∀ a b : G, IsConj a b → f a = f b) : IsClassFn f :=
  fun _ h' => (h _ _ (isConj_iff.mpr ⟨h', rfl⟩)).symm

lemma comp (hf : IsClassFn f) (φ : R → S) : IsClassFn (fun g => φ (f g)) :=
  fun g h => by simp only [hf g h]

lemma const (r : R) : IsClassFn (fun _ : G => r) := fun _ _ => rfl

lemma inv (hf : IsClassFn f) : IsClassFn (fun g => f g⁻¹) := by
  intro g h
  have e : (h * g * h⁻¹)⁻¹ = h * g⁻¹ * h⁻¹ := by group
  simp only [e, hf g⁻¹ h]

lemma mul [Mul R] (hf : IsClassFn f) (hf' : IsClassFn f') : IsClassFn (fun g => f g * f' g) :=
  fun g h => by simp only [hf g h, hf' g h]

lemma add [Add R] (hf : IsClassFn f) (hf' : IsClassFn f') : IsClassFn (fun g => f g + f' g) :=
  fun g h => by simp only [hf g h, hf' g h]

lemma smul {M : Type*} [SMul R M] {F : G → M} (hf : IsClassFn f) (hF : IsClassFn F) :
    IsClassFn (fun g => f g • F g) :=
  fun g h => by simp only [hf g h, hF g h]

end IsClassFn

/-- An explicit labelling of the conjugacy classes of `G` by `C`: a representative for each label,
such that every class has exactly one label. -/
structure ClassData (G : Type*) [Group G] (C : Type*) where
  /-- the representative of the class with label `c` -/
  rep : C → G
  /-- every conjugacy class is labelled exactly once -/
  bij : Function.Bijective (fun c => ConjClasses.mk (rep c))

namespace ClassData

variable {C : Type*} (D : ClassData G C)

/-- the labelling as an equivalence `C ≃ ConjClasses G` -/
noncomputable def equiv : C ≃ ConjClasses G := Equiv.ofBijective _ D.bij

/-- the label of the class of `g` -/
noncomputable def classOf (g : G) : C := D.equiv.symm (ConjClasses.mk g)

lemma mk_rep_classOf (g : G) : ConjClasses.mk (D.rep (D.classOf g)) = ConjClasses.mk g := by
  have := D.equiv.apply_symm_apply (ConjClasses.mk g)
  exact this

lemma isConj_rep_classOf (g : G) : IsConj (D.rep (D.classOf g)) g :=
  ConjClasses.mk_eq_mk_iff_isConj.mp (D.mk_rep_classOf g)

lemma isConj_rep_iff {c d : C} : IsConj (D.rep c) (D.rep d) ↔ c = d := by
  rw [← ConjClasses.mk_eq_mk_iff_isConj]
  exact ⟨fun h => D.bij.1 h, fun h => h ▸ rfl⟩

lemma classOf_eq_iff {g : G} {c : C} : D.classOf g = c ↔ IsConj g (D.rep c) := by
  constructor
  · rintro rfl; exact (D.isConj_rep_classOf g).symm
  · intro h
    exact (D.isConj_rep_iff).mp ((D.isConj_rep_classOf g).trans h)

@[simp] lemma classOf_rep (c : C) : D.classOf (D.rep c) = c :=
  D.classOf_eq_iff.mpr (IsConj.refl _)

lemma classOf_eq_classOf_iff {g h : G} : D.classOf g = D.classOf h ↔ IsConj g h := by
  rw [D.classOf_eq_iff]
  exact ⟨fun H => H.trans (D.isConj_rep_classOf h), fun H => H.trans (D.isConj_rep_classOf h).symm⟩

lemma isClassFn_classOf : IsClassFn D.classOf :=
  IsClassFn.of_isConj fun _ _ h => D.classOf_eq_classOf_iff.mpr h

lemma _root_.TypeECRC.IsClassFn.eq_rep {R : Type*} {f : G → R} (hf : IsClassFn f) (g : G) :
    f g = f (D.rep (D.classOf g)) :=
  hf.eq_of_isConj (D.isConj_rep_classOf g).symm

/-- The labelling of `ConjClasses G` by itself, with representatives chosen by `exists_rep`. -/
noncomputable def ofConjClasses (G : Type*) [Group G] : ClassData G (ConjClasses G) where
  rep c := c.exists_rep.choose
  bij := by
    have h : (fun c : ConjClasses G => ConjClasses.mk c.exists_rep.choose) = id :=
      funext fun c => c.exists_rep.choose_spec
    rw [h]; exact Function.bijective_id

variable [Fintype G] [DecidableEq G]

/-- the size of the class with label `c` -/
def classSize (c : C) : ℕ := (Finset.univ.filter fun g : G => IsConj g (D.rep c)).card

lemma classSize_eq_card_classOf [DecidableEq C] (c : C) :
    D.classSize c = (Finset.univ.filter fun g : G => D.classOf g = c).card := by
  simp only [classSize, D.classOf_eq_iff]

lemma classSize_pos (c : C) : 0 < D.classSize c :=
  Finset.card_pos.mpr ⟨D.rep c, Finset.mem_filter.mpr ⟨Finset.mem_univ _, IsConj.refl _⟩⟩

lemma classSize_ne_zero (c : C) : D.classSize c ≠ 0 := (D.classSize_pos c).ne'

/-- **S2.1** A sum over the group of a class function, regrouped by classes with weight |c|. -/
theorem sum_classFn [Fintype C] [DecidableEq C] {M : Type*} [AddCommMonoid M] {F : G → M} (hF : IsClassFn F) :
    ∑ g, F g = ∑ c, D.classSize c • F (D.rep c) := by
  rw [← Finset.sum_fiberwise Finset.univ D.classOf F]
  refine Finset.sum_congr rfl fun c _ => ?_
  rw [D.classSize_eq_card_classOf, ← Finset.sum_const]
  refine Finset.sum_congr rfl fun g hg => ?_
  have hc := (Finset.mem_filter.mp hg).2
  rw [hF.eq_rep D g, hc]

/-- **S2.2** class size times centraliser order is the group order. -/
theorem classSize_mul_card_centralizer (c : C) :
    D.classSize c * Nat.card (Subgroup.centralizer {D.rep c}) = Fintype.card G := by
  have h1 := Subgroup.index_centralizer_eq_ncard (D.rep c)
  have h2 := (Subgroup.centralizer {D.rep c}).index_mul_card
  have e : D.classSize c = (conjugatesOf (D.rep c)).ncard := by
    rw [classSize, ← Set.ncard_coe_finset]
    congr 1
    ext g
    simp only [Finset.coe_filter, Finset.mem_univ, true_and, Set.mem_ofPred_eq, conjugatesOf]
    exact isConj_comm
  rw [e, ← h1, h2, Nat.card_eq_fintype_card]

end ClassData

end TypeECRC
