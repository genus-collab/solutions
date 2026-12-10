module

public import TypeECRC.BI.CharTable

/-!
# Relations pinning the row labels of the 2I table

The paper (ssec:E8defs) fixes the labels by: `V = χ₂` is the defining representation (`BI.Rep`),
`χ₃ = χ₂² - 1`, and `χ_{2'}`, `χ_{3'}` are the Galois conjugates of `χ₂`, `χ₃` under `√5 ↦ -√5`
(`star` on `ℤ[φ]`, `φ ↦ 1 - φ`). Certified here, column by column (`cert_rel`) and hence as
functions on the group (`rel_E`, `rel_K`):

* `χ₃ = χ₂² - 1`, `χ_{2'} = star χ₂`, `χ_{3'} = star χ₃` (the paper's relations);
* `χ_{4'} = χ₂ χ_{2'}`, `χ₄ = χ₂ χ₃ - χ₂`, `χ₅ = χ₂ χ₄ - χ₃`, `χ₆ = χ₂ χ_{3'}` (the tensor products
  `2⊗2' = 4'`, `2⊗3 = 2+4`, `2⊗4 = 3+5`, `2⊗3' = 6`; not printed in the paper, they pin the labels
  `4, 4', 5, 6`, which the paper fixes by the table itself).

Given `χ₂` (the trace of the defining representation, with `φ ↦ +(1+√5)/2`, decision D2), these
relations determine every row; no labelling choice remains. Controls: the tables with the rows
`2 ↔ 2'` or `4 ↔ 4'` exchanged violate a relation (`swap22_rel_bad`, `swap44_rel_bad`).
-/

@[expose] public section

namespace TypeECRC

open BICert

namespace BI

/-- the relations, column by column -/
theorem cert_rel : allF 9 (fun c =>
    (XE 3 c == XE 1 c * XE 1 c - 1) && (XE 2 c == star (XE 1 c)) && (XE 4 c == star (XE 3 c)) &&
    (XE 6 c == XE 1 c * XE 2 c) && (XE 5 c == XE 1 c * XE 3 c - XE 1 c) &&
    (XE 7 c == XE 1 c * XE 5 c - XE 3 c) && (XE 8 c == XE 1 c * XE 4 c)) = true := by decide +kernel

theorem rel_col (c : Fin 9) :
    XE 3 c = XE 1 c * XE 1 c - 1 ∧ XE 2 c = star (XE 1 c) ∧ XE 4 c = star (XE 3 c) ∧
    XE 6 c = XE 1 c * XE 2 c ∧ XE 5 c = XE 1 c * XE 3 c - XE 1 c ∧
    XE 7 c = XE 1 c * XE 5 c - XE 3 c ∧ XE 8 c = XE 1 c * XE 4 c := by
  have h := allF_true cert_rel c
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩, h7⟩ := h
  exact ⟨h1, h2, h3, h4, h5, h6, h7⟩

/-- the relations as functions on 2I, over `ℤ[φ]` -/
theorem rel_E (g : BI) :
    chiE 3 g = chiE 1 g * chiE 1 g - 1 ∧ chiE 2 g = star (chiE 1 g) ∧
    chiE 4 g = star (chiE 3 g) ∧ chiE 6 g = chiE 1 g * chiE 2 g ∧
    chiE 5 g = chiE 1 g * chiE 3 g - chiE 1 g ∧ chiE 7 g = chiE 1 g * chiE 5 g - chiE 3 g ∧
    chiE 8 g = chiE 1 g * chiE 4 g := rel_col (cls g)

/-- the relations over `K5`; `star` is the Galois conjugation `√5 ↦ -√5` -/
theorem rel_K (g : BI) :
    chi 3 g = chi 1 g * chi 1 g - 1 ∧ chi 2 g = star (chi 1 g) ∧
    chi 4 g = star (chi 3 g) ∧ chi 6 g = chi 1 g * chi 2 g ∧
    chi 5 g = chi 1 g * chi 3 g - chi 1 g ∧ chi 7 g = chi 1 g * chi 5 g - chi 3 g ∧
    chi 8 g = chi 1 g * chi 4 g := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := rel_E g
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    simp only [chi, h1, h2, h3, h4, h5, h6, h7, map_mul, map_sub, map_one, iZ5_star]

/-- the row permutation exchanging two rows -/
def rowSwap (i j b : Fin 9) : Fin 9 := if b = i then j else if b = j then i else b

/-- control: with the rows `2 ↔ 2'` exchanged, `χ₃ = χ₂² - 1` fails (column `[5]`) -/
theorem swap22_rel_bad :
    ¬ ∀ c : Fin 9, XE (rowSwap 1 2 3) c = XE (rowSwap 1 2 1) c * XE (rowSwap 1 2 1) c - 1 := by
  intro h
  have h5 := h 5
  revert h5
  decide +kernel

/-- control: with the rows `4 ↔ 4'` exchanged, `χ_{4'} = χ₂ χ_{2'}` fails (column `{-1}`) -/
theorem swap44_rel_bad :
    ¬ ∀ c : Fin 9, XE (rowSwap 5 6 6) c = XE (rowSwap 5 6 1) c * XE (rowSwap 5 6 2) c := by
  intro h
  have h1 := h 1
  revert h1
  decide +kernel

end BI

end TypeECRC
