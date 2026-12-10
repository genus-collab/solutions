module

public import TypeECRC
public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Data.ZMod.Defs

/-! Control that must NOT compile (not part of the library): the unconjugated table of C3 times
`|c| χ_b(rep c)` claimed to be `|G| · 1`, by `decide +kernel`. Expected: a decide failure
("evaluates to false"). The same characters as checks/ControlC3.lean. -/

@[expose] public section

namespace TypeECRC.MustFail

abbrev K := QuadraticAlgebra ℚ (-1) (-1)
abbrev G := Multiplicative (ZMod 3)
def w (n : ZMod 3) : K := if n = 0 then 1 else if n = 1 then ⟨0, 1⟩ else ⟨-1, -1⟩
def χ (b : ZMod 3) (g : G) : K := w (b * Multiplicative.toAdd g)

theorem noconj_claimed : ∀ a b : ZMod 3,
    ∑ c : ZMod 3, χ a (Multiplicative.ofAdd c) * (1 * χ b (Multiplicative.ofAdd c)) =
      if a = b then (3 : K) else 0 := by
  decide +kernel

/-- and FirstOrth for a table with a repeated row -/
def χbad (b : ZMod 3) (g : G) : K := w ((if b = 2 then 1 else b) * Multiplicative.toAdd g)

theorem firstOrth_claimed : FirstOrth χbad := by
  unfold FirstOrth; decide +kernel

end TypeECRC.MustFail
