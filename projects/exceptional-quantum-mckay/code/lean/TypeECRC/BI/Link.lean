module

public import TypeECRC.BI.CharTable
public import TypeECRC.Idempotents

/-!
# The general layer instantiated at 2I

`G = BI` (2I), `C = I = Fin 9` (the paper's classes `{1},{-1},[4],[3],[6],[5],[5'],[10],[10']` and
irreducibles `1,2,2',3,3',4,4',5,6`), `K = K5 = ℚ(√5)`, `χ = BI.chi` (the paper's table, certified
in `BI.CharTable`).

* `classData` : the paper's class labelling as `ClassData BI (Fin 9)`; `classOf_eq : classOf g = cls g`.
* The hypotheses of the general layer, discharged from the kernel certificates:
  `chi_isClassFn` (class functions), `card_ne` (`|G| ≠ 0` in `K5`), `chi_firstOrth` (FirstOrth),
  `chi_convAt` (ConvAt, certified at the nine representatives) and `chi_conv` (Conv, every `k`,
  from `convAt_iff_conv` of the general layer), `chi_inv_sigma` (`σ = id`: the table is real,
  `σ` is complex conjugation under `emb5C`), and `#I = #C` is `rfl` (`Fin 9`; that 9 is the number
  of classes is `card_fin9_eq_card_conjClasses`).
* 2I corollaries of the general theorems: the conjugate-table inverse `conjTable_inv : (σ X)⁻¹ = Ybar`
  (here `σ X = X`), entrywise `χ_b(γ_c)/|C(γ_c)|` (`conjTable_inv_apply`, centraliser orders
  `120,120,4,6,6,10,10,10,10`); it agrees with the direct certificate (`conjTable_inv_eq_Xsigma_inv`);
  `X⁻¹ = Y`; second orthogonality; the idempotents (`idem_complete`, `idem_eq`,
  `classSum_mul_idem_2I`, `theta_idem_2I`), and
  `theta_classSum_mul_idem_2I : θ(K_c e_b) = (dim b/120) · χ_b(γ_c)/|C(γ_c)|`.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BI

/-- the paper's class labelling of 2I -/
def classData : ClassData BI (Fin 9) := ⟨rep, rep_bijective⟩

@[simp] theorem classData_rep (c : Fin 9) : classData.rep c = rep c := rfl

theorem classOf_eq (g : BI) : classData.classOf g = cls g := by
  rw [ClassData.classOf_eq_iff, classData_rep, isConj_rep_iff]

theorem classOf_one : classData.classOf 1 = 0 := by
  rw [classOf_eq]; decide +kernel

theorem classData_classSize (c : Fin 9) : classData.classSize c = csz c := classSize_eq c

theorem chi_isClassFn (b : Fin 9) : IsClassFn (chi b) := fun g h => chi_classFn b g h

theorem card_ne : (Fintype.card BI : K5) ≠ 0 := by rw [card_BI_K]; norm_num

/-- FirstOrth, from the certificate `firstOrthE` -/
theorem chi_firstOrth : FirstOrth chi := firstOrth_mul

/-- ConvAt at the paper's representatives, from the certificate `convAtE` -/
theorem chi_convAt : ConvAt classData chi := convAt_mul

/-- Conv for every `k`, by the general layer (`convAt_iff_conv`) -/
theorem chi_conv : Conv chi := (convAt_iff_conv classData chi_isClassFn).mp chi_convAt

theorem chi_convDiv : ConvDiv chi := (conv_iff_convDiv dims_ne).mp chi_conv

/-- `χ_b(g⁻¹) = σ(χ_b(g))` with `σ = id` (the table is real) -/
theorem chi_inv_sigma' (b : Fin 9) (g : BI) : chi b g⁻¹ = sigma (chi b g) := chi_inv_sigma b g

/-- the general table is the certified table -/
theorem X_eq : TypeECRC.X classData chi = BI.X := rfl

theorem Y_eq : TypeECRC.Y classData chi = BI.Y := rfl

theorem Ybar_eq : TypeECRC.Ybar classData chi = BI.Ybar := rfl

/-- `X⁻¹ = Y` from the general layer -/
theorem X_inv_general : (TypeECRC.X classData chi)⁻¹ = TypeECRC.Y classData chi :=
  TypeECRC.X_inv chi_isClassFn card_ne chi_firstOrth

/-- second orthogonality for 2I -/
theorem second_orth_2I (c d : Fin 9) :
    ∑ b, chi b (rep c)⁻¹ * chi b (rep d) = if c = d then (120 : K5) / (csz c : K5) else 0 := by
  have h := second_orth (D := classData) chi_isClassFn card_ne chi_firstOrth rfl c d
  simpa [classData_classSize, card_BI_K] using h

/-- **the conjugate-table inverse** from the general layer: `(σ X)⁻¹ = Ybar` -/
theorem conjTable_inv :
    ((TypeECRC.X classData chi).map sigma)⁻¹ = TypeECRC.Ybar classData chi :=
  conj_table_inv sigma chi_inv_sigma chi_isClassFn card_ne chi_firstOrth

/-- the same as the direct certificate `Xsigma_inv` (two independent proofs of one statement) -/
theorem conjTable_inv_eq_Xsigma_inv : ((BI.X).map sigma)⁻¹ = BI.Ybar := conjTable_inv

/-- entrywise: `((σX)⁻¹)_{cb} = χ_b(γ_c)/|C(γ_c)|`, `|C(γ_c)| = 120,120,4,6,6,10,10,10,10` -/
theorem conjTable_inv_apply (c b : Fin 9) :
    (((BI.X).map sigma)⁻¹) c b = chi b (rep c) / (cent c : K5) := by
  rw [conjTable_inv_eq_Xsigma_inv, ← Ybar_eq,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

/-- the `e_b` are complete orthogonal idempotents of `K5[2I]` -/
theorem idem_complete : CompleteOrthogonalIdempotents (idem chi : Fin 9 → MonoidAlgebra K5 BI) :=
  idem_completeOrthogonalIdempotents classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl

/-- `e_b = (dim b/120) ∑_c χ_b(γ_c⁻¹) K_c` -/
theorem idem_eq (b : Fin 9) :
    idem chi b = ∑ c, ((dimL b : K5) / 120 * chi b (rep c)⁻¹) • classSum (K := K5) classData c := by
  rw [idem_eq_sum_classSum classData chi_isClassFn b]
  simp [chi_one, card_BI_K]

/-- `K_c e_b = (|c| χ_b(γ_c)/dim b) e_b` -/
theorem classSum_mul_idem_2I (c b : Fin 9) :
    classSum (K := K5) classData c * idem chi b =
      ((csz c : K5) * chi b (rep c) / (dimL b : K5)) • idem chi b := by
  rw [classSum_mul_idem classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl dims_ne c b]
  simp [chi_one, classData_classSize]

/-- `θ(e_b) = (dim b/120)²` -/
theorem theta_idem_2I (b : Fin 9) : theta (idem chi b) = ((dimL b : K5) / 120) ^ 2 := by
  rw [theta_idem, chi_one, card_BI_K]

/-- `θ(K_c e_b) = (dim b/120) · χ_b(γ_c)/|C(γ_c)|` -/
theorem theta_classSum_mul_idem_2I (c b : Fin 9) :
    theta (classSum (K := K5) classData c * idem chi b) =
      (dimL b : K5) / 120 * (chi b (rep c) / (cent c : K5)) := by
  rw [theta_classSum_mul_idem_eq_Ybar classData chi_isClassFn, chi_one, card_BI_K,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

end BI

end TypeECRC
