module

public import TypeECRC.BO.CharTable

/-!
# Relations pinning the labels of the 2O table

main_E_backup.tex, Section 17 (after the table): `χ_{2'} = χ_2 χ_{1'}` is the Galois conjugate of
`χ_2` under `√2 ↦ -√2`; `χ_{1'}` and `χ_{2''}` factor through `2O/Q₈ ≅ S₃`; `χ_3 = χ_2² - 1`,
`χ_{3'} = χ_3 χ_{1'}`; `χ_4 = χ_2 χ_{2''}`. Section 17, rmk:E7Ilabelling(b): the Galois conjugation
exchanges `2` and `2'` and the classes `[8]`, `[8']`, and is the power map `γ ↦ γ⁵` on the classes.

Certified here (kernel, over `ℤ[√2]`, all 48 elements):
* `tensor_rel`: `χ_{2'} = χ_2 χ_{1'}`, `χ_3 = χ_2² - 1`, `χ_{3'} = χ_3 χ_{1'}`, `χ_4 = χ_2 χ_{2''}`;
* `oneDim_hom`: `χ_{1'}` is a homomorphism `2O → {±1}`;
* `factor_Q8`: `χ_{1'}` and `χ_{2''}` are constant on the cosets of `Q₈ = {±1,±i,±j,±k}`
  (the classes `{1},{-1},[4]`), and `Q8_normal`: `Q₈` is normal (conjugation preserves it);
* `galois_rows`: `star ∘ χ_2 = χ_{2'}`, `star ∘ χ_{2'} = χ_2`, and `star ∘ χ_b = χ_b` for the other rows
  (`star` = the Galois conjugation of `ℚ(√2)`), and `galois_pow5`: `χ_b(g⁵) = star χ_b(g)`.

What pins the labels: `1` is the trivial row; `1'` the only other one-dimensional row; `2''` the only
two-dimensional row trivial on `-1`; `3 = χ_2² - 1` and `3' = 3 ⊗ 1'`; `4` the only row of degree 4.
The remaining choice `2` against `2'` is NOT fixed by any relation above (the row-swapped table
satisfies them all, `χ_{2'}² = χ_2²` and `χ_2 = χ_{2'} χ_{1'}`) nor by any certificate of `BO.CharTable`
(the Galois-conjugate table passes them: `BO.Controls.starTable_conv_still`); it is fixed by
`χ_2 = trace` of the defining representation (the paper's `V = 2`, `BO.Rep.chiV_eq_trace`) under the
embedding `√2 ↦ +√2` (decision D2). Controls: `rowSwap_trace_bad` (rows `2 ↔ 2'` break `χ_2 = 2 Re`),
`rowSwap3_rel_bad` (rows `3 ↔ 3'` break `χ_3 = χ_2² - 1`).
-/

@[expose] public section

namespace TypeECRC

namespace BO

/-- the paper's relations `χ_{2'} = χ_2 χ_{1'}`, `χ_3 = χ_2² - 1`, `χ_{3'} = χ_3 χ_{1'}`, `χ_4 = χ_2 χ_{2''}` -/
theorem tensor_rel : ∀ g : BO, chiE 3 g = chiE 2 g * chiE 1 g ∧ chiE 5 g = chiE 2 g * chiE 2 g - 1 ∧
    chiE 6 g = chiE 5 g * chiE 1 g ∧ chiE 7 g = chiE 2 g * chiE 4 g := by decide +kernel

/-- the row `1'` is a homomorphism `2O → ℤ[√2]ˣ` (values `±1`) -/
theorem oneDim_hom : ∀ g h : BO, chiE 1 (g * h) = chiE 1 g * chiE 1 h := by decide +kernel

/-- `Q₈ = {±1, ±i, ±j, ±k}` (the classes `{1}, {-1}, [4]`) -/
def inQ8 (q : BO) : Prop := cls q = 0 ∨ cls q = 1 ∨ cls q = 2

instance (q : BO) : Decidable (inQ8 q) := inferInstanceAs (Decidable (_ ∨ _))

/-- `Q₈` is a normal subgroup: closed under products, inverses and conjugation -/
theorem Q8_normal : (∀ p q : BO, inQ8 p → inQ8 q → inQ8 (p * q)) ∧
    (∀ g q : BO, inQ8 q → inQ8 (g * q * g⁻¹)) := by decide +kernel

/-- `χ_{1'}` and `χ_{2''}` factor through `2O/Q₈`: constant on the cosets `g Q₈` -/
theorem factor_Q8 : ∀ g q : BO, inQ8 q → chiE 1 (g * q) = chiE 1 g ∧ chiE 4 (g * q) = chiE 4 g := by
  decide +kernel

/-- the Galois conjugation `√2 ↦ -√2` exchanges the rows `2`, `2'` and fixes the others -/
theorem galois_rows : ∀ g : BO, star (chiE 2 g) = chiE 3 g ∧ star (chiE 3 g) = chiE 2 g ∧
    star (chiE 0 g) = chiE 0 g ∧ star (chiE 1 g) = chiE 1 g ∧ star (chiE 4 g) = chiE 4 g ∧
    star (chiE 5 g) = chiE 5 g ∧ star (chiE 6 g) = chiE 6 g ∧ star (chiE 7 g) = chiE 7 g := by
  decide +kernel

/-- the Galois conjugation is the power map `γ ↦ γ⁵`: `χ_b(g⁵) = star χ_b(g)` -/
theorem galois_pow5 : ∀ (b : Fin 8) (g : BO), chiE b (g ^ 5) = star (chiE b g) := by decide +kernel

/-- on the classes, `γ ↦ γ⁵` exchanges `[8]` and `[8']` and fixes the others -/
theorem cls_pow5 : ∀ g : BO, cls (g ^ 5) = ([0, 1, 2, 3, 4, 6, 5, 7] : List (Fin 8)).getD (cls g).val 0 := by
  decide +kernel

/-- the row permutation exchanging `2` and `2'` only -/
def rowSwap (b : Fin 8) : Fin 8 := ([0, 1, 3, 2, 4, 5, 6, 7] : List (Fin 8)).getD b.val 0

/-- the table with the rows `2`, `2'` exchanged -/
def chiRowSwap (b : Fin 8) (g : BO) : EO := chiE (rowSwap b) g

/-- the row-swapped table still satisfies all relations of `tensor_rel` (so they do not pin `2` vs `2'`) -/
theorem rowSwap_rel_still : ∀ g : BO, chiRowSwap 3 g = chiRowSwap 2 g * chiRowSwap 1 g ∧
    chiRowSwap 5 g = chiRowSwap 2 g * chiRowSwap 2 g - 1 ∧
    chiRowSwap 6 g = chiRowSwap 5 g * chiRowSwap 1 g ∧
    chiRowSwap 7 g = chiRowSwap 2 g * chiRowSwap 4 g := by decide +kernel

/-- `χ_2(g) = 2 Re g` (the doubled real part `(x48 g).re`), the trace of the defining representation
(`BO.Rep`) -/
theorem two_re_cert : ∀ g : BO, chiE 2 g = (x48 g).re := by decide +kernel

/-- control: the row-swapped table fails `χ_2 = 2 Re` (the trace of the defining representation) -/
theorem rowSwap_trace_bad : ¬ ∀ g : BO, chiRowSwap 2 g = (x48 g).re := by decide +kernel

/-- the table with the rows `3`, `3'` exchanged -/
def chiRowSwap3 (b : Fin 8) (g : BO) : EO :=
  chiE (([0, 1, 2, 3, 4, 6, 5, 7] : List (Fin 8)).getD b.val 0) g

/-- control: rows `3 ↔ 3'` exchanged fail `χ_3 = χ_2² - 1` -/
theorem rowSwap3_rel_bad : ¬ ∀ g : BO, chiRowSwap3 5 g = chiRowSwap3 2 g * chiRowSwap3 2 g - 1 := by
  decide +kernel

/-- the relations over `KO` -/
theorem tensor_rel_K (g : BO) : chi 3 g = chi 2 g * chi 1 g ∧ chi 5 g = chi 2 g * chi 2 g - 1 ∧
    chi 6 g = chi 5 g * chi 1 g ∧ chi 7 g = chi 2 g * chi 4 g := by
  obtain ⟨h3, h5, h6, h7⟩ := tensor_rel g
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [chi, h3, h5, h6, h7, map_mul, map_sub, map_one]

/-- `χ_{2'}` is the Galois conjugate of `χ_2` as a function on 2O (over `KO`) -/
theorem chi_galois_K (g : BO) : chi 3 g = star (chi 2 g) ∧ chi 2 g = star (chi 3 g) := by
  obtain ⟨h1, h2, -⟩ := galois_rows g
  simp only [chi, ← iO_star, h1, h2, and_self]

end BO

end TypeECRC
