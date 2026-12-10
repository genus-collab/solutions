import TypeECRC

/-! Compiling controls (not part of the library), review fix of 11 Nov 2026: wrong variants
proved FALSE. Replaces the third example of the former MustFailHg.lean and the vacuous
checks/from-s2/MustFail.lean (moved to checks/retired/), whose failures did not prove falsity. -/

open TypeECRC TypeECRC.BT

/-- `fQ_invc` with the wrong map: `fQ` is not constant -/
theorem fQ_not_const : ¬ ∀ c : Fin 7, fQ c = fQ 3 := by
  intro h
  have h0 := h 0
  norm_num [fQ] at h0

#print axioms fQ_not_const
