module

public import Mathlib.RepresentationTheory.Character
public import Mathlib.Algebra.Quaternion

/-! Stage 0 smoke test: Mathlib resolves and its compiled files are used. -/

example : (2 : ℚ) + 2 = 4 := by norm_num
