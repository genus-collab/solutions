module

public import TypeECRC.ClassFun
public import Mathlib.Algebra.MonoidAlgebra.Defs
public import Mathlib.Algebra.MonoidAlgebra.Module
public import Mathlib.Algebra.BigOperators.Ring.Finset
public import Mathlib.LinearAlgebra.LinearIndependent.Defs
public import Mathlib.LinearAlgebra.Span.Defs
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.FieldSimp

/-!
# The class algebra (stage 2, S2.7; algebraic part of lem:classalgebra)

In the group algebra `K[G]` (Mathlib's `MonoidAlgebra K G`, read through the `coeff` API):

* `ofFun f = ∑_g f(g) g`; a class function gives a central element (`ofFun_comm`);
* `classSum D c = K_c = ∑_{g ∈ c} g`; `classSum_comm`; `classSum_classOf_one : K_{[1]} = 1`;
* `classSum_linearIndependent` : the class sums are linearly independent over `K`;
* `eq_sum_classSum_of_comm` : an element commuting with every `single h 1` is
  `∑_c x(rep c) K_c` (in particular it lies in the span of the class sums);
* `classSum_mul` : `K_c K_d = ∑_e N(c,d,e) K_e`, with the structure constants
  `N(c,d,e) = #{(x,y) | x ∈ c, y ∈ d, x y = rep e}` (the `m_k` of lem:classalgebra);
* `theta x = x(1)/|G|` (lem:classalgebra's θ) and
  `theta_classSum_mul : θ(K_c K_d) = |c|/|G|` if `rep d ~ (rep c)⁻¹`, else `0`.

"Span of class sums = centre" is not stated (dropped by the user, 11 Nov 2026, critic finding 8).
-/

@[expose] public section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open MonoidAlgebra

namespace TypeECRC

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {C : Type*} [Fintype C] [DecidableEq C]
variable {K : Type*} [Field K]

/-! ## Functions on `G` as elements of `K[G]` -/

/-- a function on `G` as the element `∑_g f(g) g` of `K[G]` -/
noncomputable def ofFun (f : G → K) : MonoidAlgebra K G := ∑ g, single g (f g)

@[simp] lemma coeff_ofFun (f : G → K) (k : G) : (ofFun f).coeff k = f k := by
  simp [ofFun, coeff_sum, coeff_single, Finsupp.single_apply]

lemma ofFun_coeff (x : MonoidAlgebra K G) : ofFun (fun g => x.coeff g) = x := by
  ext k
  simp

lemma ofFun_injective : Function.Injective (ofFun : (G → K) → MonoidAlgebra K G) := by
  intro f f' h
  funext k
  have := congrArg (fun x => x.coeff k) h
  simpa using this

lemma coeff_ofFun_mul (f : G → K) (x : MonoidAlgebra K G) (k : G) :
    (ofFun f * x).coeff k = ∑ h, f h * x.coeff (h⁻¹ * k) := by
  rw [coeff_mul_apply_left, Finsupp.sum_fintype _ _ (by simp)]
  simp

lemma coeff_mul_ofFun (x : MonoidAlgebra K G) (f : G → K) (k : G) :
    (x * ofFun f).coeff k = ∑ h, x.coeff (k * h⁻¹) * f h := by
  rw [coeff_mul_apply_right, Finsupp.sum_fintype _ _ (by simp)]
  simp

/-- a class function gives a central element of `K[G]` -/
theorem ofFun_comm {f : G → K} (hf : IsClassFn f) (x : MonoidAlgebra K G) :
    ofFun f * x = x * ofFun f := by
  ext k
  rw [coeff_ofFun_mul, coeff_mul_ofFun]
  refine Fintype.sum_equiv (MulAut.conj k⁻¹).toEquiv _ _ fun h => ?_
  simp only [MulEquiv.toEquiv_eq_coe, MulEquiv.coe_toEquiv, MulAut.conj_apply, inv_inv]
  have e1 : k⁻¹ * h * k = k⁻¹ * h * k⁻¹⁻¹ := by group
  have e2 : k * (k⁻¹ * h * k)⁻¹ = h⁻¹ * k := by group
  rw [e2, e1, hf h k⁻¹, mul_comm]

/-- the coefficients of an element commuting with the group elements form a class function -/
lemma isClassFn_coeff_of_comm {x : MonoidAlgebra K G}
    (hx : ∀ h : G, x * single h 1 = single h 1 * x) : IsClassFn (fun g => x.coeff g) := by
  intro g h
  have e : x = single h 1 * x * single h⁻¹ 1 := by
    rw [← hx h, mul_assoc, single_mul_single, mul_inv_cancel, mul_one, ← one_def, mul_one]
  conv_lhs => rw [e]
  simp only [coeff_mul_single_apply, coeff_single_mul_apply, one_mul, mul_one, inv_inv]
  congr 1
  group

/-! ## Class sums -/

variable (D : ClassData G C)

/-- the class sum `K_c = ∑_{g ∈ c} g` -/
noncomputable def classSum (c : C) : MonoidAlgebra K G :=
  ofFun fun g => if D.classOf g = c then 1 else 0

lemma coeff_classSum (c : C) (g : G) :
    (classSum (K := K) D c).coeff g = if D.classOf g = c then 1 else 0 := by
  simp [classSum]

lemma isClassFn_ind (c : C) : IsClassFn (fun g : G => if D.classOf g = c then (1 : K) else 0) :=
  D.isClassFn_classOf.comp (fun c' => if c' = c then (1 : K) else 0)

theorem classSum_comm (c : C) (x : MonoidAlgebra K G) :
    classSum D c * x = x * classSum D c := ofFun_comm (isClassFn_ind D c) x

/-- a class function is the combination `∑_c f(rep c) K_c` of class sums -/
theorem ofFun_eq_sum_classSum {f : G → K} (hf : IsClassFn f) :
    ofFun f = ∑ c, f (D.rep c) • classSum (K := K) D c := by
  ext k
  simp only [coeff_ofFun, coeff_sum, coeff_smul, Finsupp.coe_finsetSum, Finset.sum_apply,
    Finsupp.smul_apply, smul_eq_mul, coeff_classSum, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  exact hf.eq_rep D k

lemma coeff_sum_smul_classSum (a : C → K) (g : G) :
    (∑ c, a c • classSum (K := K) D c).coeff g = a (D.classOf g) := by
  simp only [coeff_sum, coeff_smul, Finsupp.coe_finsetSum, Finset.sum_apply,
    Finsupp.smul_apply, smul_eq_mul, coeff_classSum, mul_ite, mul_one, mul_zero,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]

/-- the class sums are linearly independent -/
theorem classSum_linearIndependent : LinearIndependent K (classSum (K := K) D) := by
  rw [Fintype.linearIndependent_iff]
  intro a ha c
  have := congrArg (fun x : MonoidAlgebra K G => x.coeff (D.rep c)) ha
  simp only [coeff_sum_smul_classSum, D.classOf_rep] at this
  simpa using this

/-- an element commuting with the group elements is `∑_c x(rep c) K_c` -/
theorem eq_sum_classSum_of_comm {x : MonoidAlgebra K G}
    (hx : ∀ h : G, x * single h 1 = single h 1 * x) :
    x = ∑ c, x.coeff (D.rep c) • classSum (K := K) D c := by
  rw [← ofFun_eq_sum_classSum D (isClassFn_coeff_of_comm hx), ofFun_coeff]

/-- `K_{[1]} = 1` -/
theorem classSum_classOf_one : classSum (K := K) D (D.classOf 1) = 1 := by
  ext g
  simp only [coeff_classSum, D.classOf_eq_classOf_iff, isConj_one_left]
  rw [one_def, coeff_single, Finsupp.single_apply]
  by_cases hg : g = 1
  · simp [hg]
  · simp [hg, Ne.symm hg]

/-! ## Structure constants -/

/-- the structure constants `N(c,d,e) = #{(x,y) | x ∈ c, y ∈ d, x y = rep e}` -/
def structConst (c d e : C) : ℕ :=
  (Finset.univ.filter fun p : G × G =>
    IsConj p.1 (D.rep c) ∧ IsConj p.2 (D.rep d) ∧ p.1 * p.2 = D.rep e).card

lemma coeff_classSum_mul_classSum (c d : C) (k : G) :
    (classSum (K := K) D c * classSum D d).coeff k =
      ((Finset.univ.filter fun p : G × G =>
        IsConj p.1 (D.rep c) ∧ IsConj p.2 (D.rep d) ∧ p.1 * p.2 = k).card : K) := by
  rw [classSum, coeff_ofFun_mul]
  simp only [coeff_classSum, ← ite_and, ite_mul, one_mul, zero_mul]
  rw [Finset.sum_boole]
  congr 1
  refine Finset.card_bij' (fun h _ => (h, h⁻¹ * k)) (fun p _ => p.1) ?_ ?_ ?_ ?_
  · intro h hh
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hh ⊢
    exact ⟨D.classOf_eq_iff.mp hh.1, D.classOf_eq_iff.mp hh.2, by group⟩
  · intro p hp
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hp ⊢
    refine ⟨D.classOf_eq_iff.mpr hp.1, D.classOf_eq_iff.mpr ?_⟩
    have : p.1⁻¹ * k = p.2 := by rw [← hp.2.2]; group
    rw [this]; exact hp.2.1
  · intro h _; rfl
  · intro p hp
    simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hp
    ext
    · rfl
    · simp only; rw [← hp.2.2]; group

/-- **S2.7** the product of two class sums in the basis of class sums -/
theorem classSum_mul (c d : C) :
    classSum (K := K) D c * classSum D d = ∑ e, (structConst D c d e : K) • classSum D e := by
  have hx : ∀ h : G, classSum (K := K) D c * classSum D d * single h 1 =
      single h 1 * (classSum D c * classSum D d) := by
    intro h
    rw [mul_assoc, classSum_comm D d, ← mul_assoc, classSum_comm D c, mul_assoc]
  conv_lhs => rw [eq_sum_classSum_of_comm D hx]
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [coeff_classSum_mul_classSum, structConst]

/-! ## The trace form θ -/

/-- `θ(x) = x(1)/|G|`, the coefficient of the identity divided by the group order -/
noncomputable def theta (x : MonoidAlgebra K G) : K := x.coeff 1 / (Fintype.card G : K)

lemma theta_add (x y : MonoidAlgebra K G) : theta (x + y) = theta x + theta y := by
  simp [theta, coeff_add, add_div]

lemma theta_smul (r : K) (x : MonoidAlgebra K G) : theta (r • x) = r * theta x := by
  simp [theta, coeff_smul, mul_div_assoc]

lemma isConj_inv_of_isConj {a b : G} (h : IsConj a b) : IsConj a⁻¹ b⁻¹ := by
  obtain ⟨u, hu⟩ := isConj_iff.mp h
  exact isConj_iff.mpr ⟨u, by rw [← hu]; group⟩

/-- **S2.7** `θ(K_c K_d) = |c|/|G|` if `rep d` is conjugate to `(rep c)⁻¹`, else `0` -/
theorem theta_classSum_mul (c d : C) :
    theta (classSum (K := K) D c * classSum D d) =
      if IsConj (D.rep d) (D.rep c)⁻¹ then (D.classSize c : K) / (Fintype.card G : K) else 0 := by
  rw [theta, classSum, coeff_ofFun_mul]
  simp only [coeff_classSum, mul_one]
  have hsum : ∑ h : G, (if D.classOf h = c then (1 : K) else 0) *
      (if D.classOf h⁻¹ = d then 1 else 0) =
      if IsConj (D.rep d) (D.rep c)⁻¹ then (D.classSize c : K) else 0 := by
    have step : ∀ h : G, (if D.classOf h = c then (1 : K) else 0) *
        (if D.classOf h⁻¹ = d then 1 else 0) =
        if D.classOf h = c then (if IsConj (D.rep d) (D.rep c)⁻¹ then 1 else 0) else 0 := by
      intro h
      by_cases hc : D.classOf h = c
      · have hh : IsConj h⁻¹ (D.rep c)⁻¹ :=
          isConj_inv_of_isConj (D.classOf_eq_iff.mp hc)
        have iff : D.classOf h⁻¹ = d ↔ IsConj (D.rep d) (D.rep c)⁻¹ := by
          rw [D.classOf_eq_iff]
          exact ⟨fun H => H.symm.trans hh, fun H => hh.trans H.symm⟩
        simp only [hc, ite_true, one_mul]
        by_cases H : IsConj (D.rep d) (D.rep c)⁻¹
        · rw [ite_eq_left (iff.mpr H), ite_eq_left H]
        · rw [ite_eq_right (fun h' => H (iff.mp h')), ite_eq_right H]
      · simp [hc]
    rw [Finset.sum_congr rfl fun h _ => step h, ← Finset.sum_filter, Finset.sum_const,
      ← D.classSize_eq_card_classOf, nsmul_eq_mul]
    split_ifs <;> simp
  rw [hsum]
  split_ifs <;> simp

end TypeECRC
