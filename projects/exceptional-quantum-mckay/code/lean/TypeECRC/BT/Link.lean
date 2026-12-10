module

public import TypeECRC.BT.CharTable
public import TypeECRC.Idempotents

/-!
# The general layer instantiated at 2T

`G = BT` (2T), `C = I = Fin 7` (the paper's classes `{1},{-1},[4],[3],[3'],[6],[6']` and irreducibles
`1,1',1'',2,2',2'',3`), `K = ℚ(ω)`, `χ = BT.chi` (the paper's table, certified in `BT.CharTable`).

* `classData` : the paper's class labelling as `ClassData BT (Fin 7)` (representatives
  `1, -1, i, c₃, c₃⁻¹, c₆, c₆⁻¹`); `classOf_eq : classOf g = cls g`.
* The hypotheses of the general layer, discharged from the kernel certificates:
  `chi_isClassFn` (class functions), `card_ne` (`|G| ≠ 0` in `K`), `chi_firstOrth` (FirstOrth),
  `chi_conv` (Conv, every `k`), `chi_convAt`, `chi_inv_starRingEnd` (`σ = star`), and
  `#I = #C` is `rfl` (`Fin 7`; that 7 is the number of classes is `card_fin7_eq_card_conjClasses`).
* 2T corollaries of the general theorems: the conjugate-table inverse
  `conjTable_inv : (χ̄)⁻¹ = Ybar`, entrywise `χ_b(γ_c)/|C(γ_c)|` (`conjTable_inv_apply`, with the
  certified centraliser orders `24,24,4,6,6,6,6`); it agrees with stage 3's direct certificate
  (`conjTable_inv_eq_Xstar_inv`); `X⁻¹ = Y`; second orthogonality; the idempotents
  (`idem_complete`, `idem_eq`, `classSum_mul_idem_2T`, `theta_idem_2T`), and
  `theta_classSum_mul_idem_2T : θ(K_c e_b) = (dim b/24) · χ_b(γ_c)/|C(γ_c)|`.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BT

/-- the paper's class labelling of 2T -/
def classData : ClassData BT (Fin 7) := ⟨rep, rep_bijective⟩

@[simp] theorem classData_rep (c : Fin 7) : classData.rep c = rep c := rfl

theorem classOf_eq (g : BT) : classData.classOf g = cls g := by
  rw [ClassData.classOf_eq_iff, classData_rep, isConj_rep_iff]

theorem classOf_one : classData.classOf 1 = 0 := by
  rw [classOf_eq]; decide

theorem classData_classSize (c : Fin 7) : classData.classSize c = csz c := classSize_eq c

theorem chi_isClassFn (b : Fin 7) : IsClassFn (chi b) := fun g h => chi_classFn b g h

theorem card_ne : (Fintype.card BT : K) ≠ 0 := by rw [card_BT_K]; norm_num

/-- FirstOrth, from the certificate `firstOrthE` -/
theorem chi_firstOrth : FirstOrth chi := firstOrth_mul

/-- Conv for every `k`, from the certificate `convE` -/
theorem chi_conv : Conv chi := conv_mul

theorem chi_convAt : ConvAt classData chi := (convAt_iff_conv classData chi_isClassFn).mpr chi_conv

theorem chi_convDiv : ConvDiv chi := (conv_iff_convDiv dims_ne).mp chi_conv

/-- `χ_b(g⁻¹) = σ(χ_b(g))` with `σ = star` (the Galois conjugation of `ℚ(ω)`) -/
theorem chi_inv_starRingEnd (b : Fin 7) (g : BT) : chi b g⁻¹ = starRingEnd K (chi b g) := by
  rw [starRingEnd_apply]; exact inv_star b g

/-- the general table is stage 3's table -/
theorem X_eq : TypeECRC.X classData chi = BT.X := rfl

theorem Y_eq : TypeECRC.Y classData chi = BT.Y := rfl

theorem Ybar_eq : TypeECRC.Ybar classData chi = BT.Ybar := rfl

theorem X_map_star : (BT.X).map (starRingEnd K) = (BT.X).map star := rfl

/-- `X⁻¹ = Y` from the general layer -/
theorem X_inv_general : (TypeECRC.X classData chi)⁻¹ = TypeECRC.Y classData chi :=
  TypeECRC.X_inv chi_isClassFn card_ne chi_firstOrth

/-- second orthogonality for 2T -/
theorem second_orth_2T (c d : Fin 7) :
    ∑ b, chi b (rep c)⁻¹ * chi b (rep d) = if c = d then (24 : K) / (csz c : K) else 0 := by
  have h := second_orth (D := classData) chi_isClassFn card_ne chi_firstOrth rfl c d
  simpa [classData_classSize, card_BT_K] using h

/-- **the conjugate-table inverse** from the general layer: `(σ X)⁻¹ = Ybar` -/
theorem conjTable_inv :
    ((TypeECRC.X classData chi).map (starRingEnd K))⁻¹ = TypeECRC.Ybar classData chi :=
  conj_table_inv (starRingEnd K) chi_inv_starRingEnd chi_isClassFn card_ne chi_firstOrth

/-- the same as stage 3's `Xstar_inv` (two independent proofs of one statement) -/
theorem conjTable_inv_eq_Xstar_inv : ((BT.X).map star)⁻¹ = BT.Ybar := conjTable_inv

/-- entrywise: `((X̄)⁻¹)_{cb} = χ_b(γ_c)/|C(γ_c)|`, `|C(γ_c)| = 24,24,4,6,6,6,6` -/
theorem conjTable_inv_apply (c b : Fin 7) :
    (((BT.X).map star)⁻¹) c b = chi b (rep c) / (cent c : K) := by
  rw [conjTable_inv_eq_Xstar_inv, ← Ybar_eq,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

/-- the `e_b` are complete orthogonal idempotents of `K[2T]` -/
theorem idem_complete : CompleteOrthogonalIdempotents (idem chi : Fin 7 → MonoidAlgebra K BT) :=
  idem_completeOrthogonalIdempotents classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl

/-- `e_b = (dim b/24) ∑_c χ_b(γ_c⁻¹) K_c` -/
theorem idem_eq (b : Fin 7) :
    idem chi b = ∑ c, ((dimL b : K) / 24 * chi b (rep c)⁻¹) • classSum (K := K) classData c := by
  rw [idem_eq_sum_classSum classData chi_isClassFn b]
  simp [chi_one, card_BT_K]

/-- `K_c e_b = (|c| χ_b(γ_c)/dim b) e_b` -/
theorem classSum_mul_idem_2T (c b : Fin 7) :
    classSum (K := K) classData c * idem chi b =
      ((csz c : K) * chi b (rep c) / (dimL b : K)) • idem chi b := by
  rw [classSum_mul_idem classData chi_isClassFn card_ne chi_firstOrth chi_conv rfl dims_ne c b]
  simp [chi_one, classData_classSize]

/-- `θ(e_b) = (dim b/24)²` -/
theorem theta_idem_2T (b : Fin 7) : theta (idem chi b) = ((dimL b : K) / 24) ^ 2 := by
  rw [theta_idem, chi_one, card_BT_K]

/-- `θ(K_c e_b) = (dim b/24) · χ_b(γ_c)/|C(γ_c)|` (the conjugate table; critic finding 3) -/
theorem theta_classSum_mul_idem_2T (c b : Fin 7) :
    theta (classSum (K := K) classData c * idem chi b) =
      (dimL b : K) / 24 * (chi b (rep c) / (cent c : K)) := by
  rw [theta_classSum_mul_idem_eq_Ybar classData chi_isClassFn, chi_one, card_BT_K,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

end BT

end TypeECRC
