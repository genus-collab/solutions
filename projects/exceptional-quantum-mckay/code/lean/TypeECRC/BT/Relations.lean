module

public import TypeECRC.BT.CharTable

/-!
# Tensor relations and homomorphism property of the 2T table (review fix, 11 Nov 2026)

Review round 1 of the M1 pilot (attack finding 1) showed that the certificates of `BT.CharTable`
do not pin the row labels `2'`, `2''`: the table with these two rows swapped is again a character
table with relabelled irreducibles and passes every certificate there. The paper fixes the labels
by `χ_{2'} = χ_2 χ_{1'}`, `χ_{2''} = χ_2 χ_{1''}` (main_E_backup.tex, ssec:E6defs). This file
certifies those relations and `χ_3 = χ_2² - 1` (`tensor_rel`), the multiplicativity of the two
non-trivial one-dimensional rows (`oneDim_hom`, attack finding 3), and, as a control, that the
relation fails for the swapped table (`rowSwap_rel_bad`). The remaining labelling choice, `1'`
against `1''`, is the Galois convention documented in `BT.CharTable`.
-/

@[expose] public section

namespace TypeECRC

namespace BT

/-- the paper's relations `χ_{2'} = χ_2 χ_{1'}`, `χ_{2''} = χ_2 χ_{1''}`, `χ_3 = χ_2² - 1` -/
theorem tensor_rel : ∀ g : BT, chiE 4 g = chiE 3 g * chiE 1 g ∧ chiE 5 g = chiE 3 g * chiE 2 g ∧
    chiE 6 g = chiE 3 g * chiE 3 g - 1 := by decide +kernel

/-- the rows `1'`, `1''` are homomorphisms `2T → ℤ[ω]ˣ` -/
theorem oneDim_hom : ∀ g h : BT, chiE 1 (g * h) = chiE 1 g * chiE 1 h ∧
    chiE 2 (g * h) = chiE 2 g * chiE 2 h := by decide +kernel

/-- the row permutation exchanging `2'` and `2''` only -/
def rowSwap (b : Fin 7) : Fin 7 := ([0, 1, 2, 3, 5, 4, 6] : List (Fin 7)).getD b.val 0

/-- the table with the rows `2'`, `2''` exchanged -/
def chiRowSwap (b : Fin 7) (g : BT) : E := chiE (rowSwap b) g

/-- control: the relation `χ_{2'} = χ_2 χ_{1'}` fails for the row-swapped table -/
theorem rowSwap_rel_bad : ¬ ∀ g : BT, chiRowSwap 4 g = chiRowSwap 3 g * chiRowSwap 1 g := by
  decide +kernel

/-- the same relations over `K` -/
theorem tensor_rel_K (g : BT) : chi 4 g = chi 3 g * chi 1 g ∧ chi 5 g = chi 3 g * chi 2 g ∧
    chi 6 g = chi 3 g * chi 3 g - 1 := by
  obtain ⟨h4, h5, h6⟩ := tensor_rel g
  refine ⟨?_, ?_, ?_⟩ <;> simp only [chi, h4, h5, h6, map_mul, map_sub, map_one]

end BT

end TypeECRC
