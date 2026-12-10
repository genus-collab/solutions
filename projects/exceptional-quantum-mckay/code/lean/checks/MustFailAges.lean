import TypeECRC

/-! Controls that must NOT compile (stage 6c, 2T and 2I; not part of the library): `fQ_mem` with a
wrong age, the age of one class replaced by its complement `1 - f_c`, each with the library's own
proof (`intro c; fin_cases c <;> norm_num`). Every other statement of the group about the ages holds
for such a table, since the data depend only on the pair `(f, 1 - f)`. Expected: exactly two errors,
each the `norm_num` falsity "unsolved goals case «k» ⊢ False" for the changed class: `case «2»`
(`[4]` of 2T, line 17) and `case «8»` (`[10']` of 2I, line 25). -/

open TypeECRC

/-- 2T: `fQ` with the age of `[4]` replaced by its complement `3/4` (`[4]` is its own inverse class,
so `fQ_invc` holds for this table too) -/
def fQComplement4T : Fin 7 → ℚ := ![0, 1/2, 3/4, 1/3, 1/3, 1/6, 1/6]

-- `BT.fQ_mem` for it, with the library's own proof
example : ∀ c : Fin 7, 0 ≤ fQComplement4T c ∧ fQComplement4T c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQComplement4T]

/-- 2I: `fQ` with the age of `[10']` replaced by its complement `7/10` -/
def fQComplement10'I : Fin 9 → ℚ := ![0, 1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 7/10]

-- `BI.fQ_mem` for it, with the library's own proof
example : ∀ c : Fin 9, 0 ≤ fQComplement10'I c ∧ fQComplement10'I c ≤ 1/2 := by
  intro c
  fin_cases c <;> norm_num [fQComplement10'I]
