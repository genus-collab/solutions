import TypeECRC

/-! Controls that must NOT compile (not part of the library): wrong variants of the small
decision certificates added in the link and stage-4 files. Expected: exactly two errors, one per
example, each "decide proved that the proposition ... is false". (Review fix of 11 Nov 2026: a third
example, `fQ c = fQ 3` for all c, failed only by `rfl`/reduction, which does not prove falsity; it is
now proved false in checks/Negations.lean.) -/

open TypeECRC TypeECRC.BT

-- `classOf_one` with the wrong label (`{-1}` instead of `{1}`)
example : classData.classOf 1 = 1 := by rw [classOf_eq]; decide

-- `chi_zero` for the row `1'` (not constant): `∀ c, XE 1 c = 1`
example : ∀ c : Fin 7, XE 1 c = 1 := by decide
