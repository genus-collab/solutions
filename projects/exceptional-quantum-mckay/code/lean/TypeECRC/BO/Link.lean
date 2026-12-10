module

public import TypeECRC.BO.CharTable
public import TypeECRC.Idempotents

/-!
# The general layer instantiated at 2O

`G = BO` (2O), `C = I = Fin 8` (the paper's classes `{1},{-1},[4],[3],[6],[8],[8'],[4']` and irreducibles
`1,1',2,2',2'',3,3',4`), `K = KO = ℚ(√2)`, `χ = BO.chi` (the paper's table, certified in `BO.CharTable`).

* `classData` : the paper's class labelling as `ClassData BO (Fin 8)`; `classOf_eq : classOf g = cls g`.
* The hypotheses of the general layer, discharged from the kernel certificates:
  `chi_isClassFn`, `card_ne` (`|G| ≠ 0` in `KO`), `chi_firstOrth`, `chi_conv` (every `k`), `chi_convAt`,
  `chi_inv_sigma` (`σ = RingHom.id KO`: real characters on self-inverse classes), and `#I = #C` is
  `rfl` (`Fin 8`; that 8 is the number of classes is `card_fin8_eq_card_conjClasses`).
* 2O corollaries: `conjTable_inv : (X.map σ)⁻¹ = Ybar`, entrywise `χ_b(γ_c)/|C(γ_c)|`
  (`conjTable_inv_apply`, centraliser orders `48,48,8,6,6,8,8,4`), equal to the direct certificate
  (`conjTable_inv_eq_Xsigma_inv`); `X⁻¹ = Y`; second orthogonality; the idempotents, and
  `theta_classSum_mul_idem_2O : θ(K_c e_b) = (dim b/48) · χ_b(γ_c)/|C(γ_c)|`.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BO

/-- the paper's class labelling of 2O -/
def classData : ClassData BO (Fin 8) := ⟨rep, rep_bijective⟩

@[simp] theorem classData_rep (c : Fin 8) : classData.rep c = rep c := rfl

theorem classOf_eq (g : BO) : classData.classOf g = cls g := by
  rw [ClassData.classOf_eq_iff, classData_rep, isConj_rep_iff]

theorem classOf_one : classData.classOf 1 = 0 := by
  rw [classOf_eq]; decide

theorem classData_classSize (c : Fin 8) : classData.classSize c = csz c := classSize_eq c

theorem chi_isClassFn (b : Fin 8) : IsClassFn (chi b) := fun g h => chi_classFn b g h

theorem card_ne : (Fintype.card BO : KO) ≠ 0 := by rw [card_BO_K]; norm_num

/-- FirstOrth, from the certificate `firstOrthE` -/
theorem chi_firstOrth : FirstOrth chi := firstOrth_mul

/-- Conv for every `k`, from the certificates `convE0 … convE7` -/
theorem chi_conv : Conv chi := conv_mul

theorem chi_convAt : ConvAt classData chi := (convAt_iff_conv classData chi_isClassFn).mpr chi_conv

theorem chi_convDiv : ConvDiv chi := (conv_iff_convDiv dims_ne).mp chi_conv

/-- `χ_b(g⁻¹) = σ(χ_b(g))` with `σ = RingHom.id KO` -/
theorem chi_inv_sigma (b : Fin 8) (g : BO) : chi b g⁻¹ = sigma (chi b g) := by
  show chi b g⁻¹ = chi b g; exact inv_self b g

/-- the general table is this file's table -/
theorem X_eq : TypeECRC.X classData chi = BO.X := rfl

theorem Y_eq : TypeECRC.Y classData chi = BO.Y := rfl

theorem Ybar_eq : TypeECRC.Ybar classData chi = BO.Ybar := rfl

/-- `X⁻¹ = Y` from the general layer -/
theorem X_inv_general : (TypeECRC.X classData chi)⁻¹ = TypeECRC.Y classData chi :=
  TypeECRC.X_inv chi_isClassFn card_ne chi_firstOrth

/-- second orthogonality for 2O -/
theorem second_orth_2O (c d : Fin 8) :
    ∑ b, chi b (rep c)⁻¹ * chi b (rep d) = if c = d then (48 : KO) / (csz c : KO) else 0 := by
  have h := second_orth (D := classData) chi_isClassFn card_ne chi_firstOrth rfl c d
  simpa [classData_classSize, card_BO_K] using h

/-- **the conjugate-table inverse** from the general layer: `(σ X)⁻¹ = Ybar`, `σ = id` -/
theorem conjTable_inv :
    ((TypeECRC.X classData chi).map sigma)⁻¹ = TypeECRC.Ybar classData chi :=
  conj_table_inv sigma chi_inv_sigma chi_isClassFn card_ne chi_firstOrth

/-- the same as the direct certificate `Xsigma_inv` (two independent proofs of one statement) -/
theorem conjTable_inv_eq_Xsigma_inv : ((BO.X).map sigma)⁻¹ = BO.Ybar := conjTable_inv

/-- entrywise: `((X̄)⁻¹)_{cb} = χ_b(γ_c)/|C(γ_c)|`, `|C(γ_c)| = 48,48,8,6,6,8,8,4` -/
theorem conjTable_inv_apply (c b : Fin 8) :
    (((BO.X).map sigma)⁻¹) c b = chi b (rep c) / (cent c : KO) := by
  rw [conjTable_inv_eq_Xsigma_inv, ← Ybar_eq,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

/-- the `e_b` are complete orthogonal idempotents of `KO[2O]` -/
theorem idem_complete : CompleteOrthogonalIdempotents (idem chi : Fin 8 → MonoidAlgebra KO BO) :=
  idem_completeOrthogonalIdempotents classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl

/-- `e_b = (dim b/48) ∑_c χ_b(γ_c⁻¹) K_c` -/
theorem idem_eq (b : Fin 8) :
    idem chi b = ∑ c, ((dimL b : KO) / 48 * chi b (rep c)⁻¹) • classSum (K := KO) classData c := by
  rw [idem_eq_sum_classSum classData chi_isClassFn b]
  simp [chi_one, card_BO_K]

/-- `K_c e_b = (|c| χ_b(γ_c)/dim b) e_b` -/
theorem classSum_mul_idem_2O (c b : Fin 8) :
    classSum (K := KO) classData c * idem chi b =
      ((csz c : KO) * chi b (rep c) / (dimL b : KO)) • idem chi b := by
  rw [classSum_mul_idem classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl dims_ne c b]
  simp [chi_one, classData_classSize]

/-- `θ(e_b) = (dim b/48)²` -/
theorem theta_idem_2O (b : Fin 8) : theta (idem chi b) = ((dimL b : KO) / 48) ^ 2 := by
  rw [theta_idem, chi_one, card_BO_K]

/-- `θ(K_c e_b) = (dim b/48) · χ_b(γ_c)/|C(γ_c)|` -/
theorem theta_classSum_mul_idem_2O (c b : Fin 8) :
    theta (classSum (K := KO) classData c * idem chi b) =
      (dimL b : KO) / 48 * (chi b (rep c) / (cent c : KO)) := by
  rw [theta_classSum_mul_idem_eq_Ybar classData chi_isClassFn, chi_one, card_BO_K,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

end BO

end TypeECRC
