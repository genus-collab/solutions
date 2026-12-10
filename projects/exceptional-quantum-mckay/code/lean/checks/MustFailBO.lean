import TypeECRC

/-! Controls that must NOT compile (stage 6, 2O; not part of the library): wrong variants of small
decision certificates of the 2O files. Expected: exactly four errors, one per example. The first
three (lines 12, 15, 18) are "decide proved that the proposition ... is false"; the fourth (stage 6b,
`fQ_mem` with a wrong age, line 25) is the `norm_num` falsity "unsolved goals case «6» ⊢ False",
the case of `[8']`. -/

open TypeECRC TypeECRC.BO

-- `classOf_one` with the wrong label (`{-1}` instead of `{1}`)
example : classData.classOf 1 = 1 := by rw [classOf_eq]; decide

-- `chi_zero` for the row `1'` (not constant): `∀ c, XE 1 c = 1`
example : ∀ c : Fin 8, XE 1 c = 1 := by decide

-- the representative of `[8]` with the real part of `[8']` (`-√2` doubled)
example : (x48 (rep 5)).re = -r2E := by decide

/-- `fQ` with the age of `[8']` replaced by its complement `5/8` (stage-6 review, fault B; every other
2O statement still holds for it, since the data depend only on the pair `(f, 1 - f)`) -/
def fQComplement8' : Fin 8 → ℚ := ![0, 1/2, 1/4, 1/3, 1/6, 1/8, 5/8, 1/4]

-- `fQ_mem` for it, with the library's own proof
example : ∀ c : Fin 8, 0 ≤ fQComplement8' c ∧ fQComplement8' c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQComplement8']
