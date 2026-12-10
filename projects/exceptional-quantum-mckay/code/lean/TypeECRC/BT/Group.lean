module

public import Mathlib.Algebra.Quaternion
public import Mathlib.Algebra.Group.MinimalAxioms
public import Mathlib.Algebra.Group.Conj
public import Mathlib.Data.Fintype.Basic
public import Mathlib.Data.Fin.VecNotation

/-!
# The binary tetrahedral group 2T as `BT := Fin 24`

* `q24 : Fin 24 → ℍ[ℚ]`: the 24 unit quaternions `±1, ±i, ±j, ±k, (±1 ± i ± j ± k)/2`.
* `tab`, `invTab`: the multiplication and inversion tables, as `List` literals (generated once,
  stage-1 survey `quat/T8.lean`), certified against `ℍ[ℚ]` by the kernel (`q24_mul`, `q24_inv`).
* `instance : Group BT` by `Group.ofLeftAxioms`; associativity is transported from `ℍ[ℚ]` through
  the injective multiplicative map `toQ` (no `24³` decision).
* `toUnits : BT →* ℍ[ℚ]ˣ`, injective: `BT` is the group of the 24 rational unit quaternions above.

The group operations of `BT` unfold definitionally to `tab`, `invTab` and `0`
(`mul_def`, `inv_def`, `one_def` are `rfl`), so kernel certificates can be stated directly
on `BT` with its group structure (critic finding 7).
-/

@[expose] public section

open Quaternion

namespace TypeECRC

instance decEqQuatQ : DecidableEq ℍ[ℚ] := fun a b =>
  decidable_of_iff (a.re = b.re ∧ a.imI = b.imI ∧ a.imJ = b.imJ ∧ a.imK = b.imK)
    (by rw [QuaternionAlgebra.ext_iff])

/-- the 24 elements, in the order ±1, ±i, ±j, ±k, (±1±i±j±k)/2 (signs lexicographic, + first) -/
def q24 : Fin 24 → ℍ[ℚ] :=
  ![⟨1,0,0,0⟩, ⟨-1,0,0,0⟩, ⟨0,1,0,0⟩, ⟨0,-1,0,0⟩, ⟨0,0,1,0⟩, ⟨0,0,-1,0⟩, ⟨0,0,0,1⟩, ⟨0,0,0,-1⟩,
   ⟨1/2, 1/2, 1/2, 1/2⟩, ⟨1/2, 1/2, 1/2, -1/2⟩, ⟨1/2, 1/2, -1/2, 1/2⟩, ⟨1/2, 1/2, -1/2, -1/2⟩,
   ⟨1/2, -1/2, 1/2, 1/2⟩, ⟨1/2, -1/2, 1/2, -1/2⟩, ⟨1/2, -1/2, -1/2, 1/2⟩, ⟨1/2, -1/2, -1/2, -1/2⟩,
   ⟨-1/2, 1/2, 1/2, 1/2⟩, ⟨-1/2, 1/2, 1/2, -1/2⟩, ⟨-1/2, 1/2, -1/2, 1/2⟩, ⟨-1/2, 1/2, -1/2, -1/2⟩,
   ⟨-1/2, -1/2, 1/2, 1/2⟩, ⟨-1/2, -1/2, 1/2, -1/2⟩, ⟨-1/2, -1/2, -1/2, 1/2⟩, ⟨-1/2, -1/2, -1/2, -1/2⟩]

/-- multiplication table: `q24 (tab a b) = q24 a * q24 b` (certified by `q24_mul`) -/
def tabL : List (List (Fin 24)) :=
[[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23],
    [1, 0, 3, 2, 5, 4, 7, 6, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8],
    [2, 3, 1, 0, 6, 7, 5, 4, 18, 16, 19, 17, 10, 8, 11, 9, 22, 20, 23, 21, 14, 12, 15, 13],
    [3, 2, 0, 1, 7, 6, 4, 5, 13, 15, 12, 14, 21, 23, 20, 22, 9, 11, 8, 10, 17, 19, 16, 18],
    [4, 5, 7, 6, 1, 0, 2, 3, 17, 21, 9, 13, 16, 20, 8, 12, 19, 23, 11, 15, 18, 22, 10, 14],
    [5, 4, 6, 7, 0, 1, 3, 2, 14, 10, 22, 18, 15, 11, 23, 19, 12, 8, 20, 16, 13, 9, 21, 17],
    [6, 7, 4, 5, 3, 2, 1, 0, 20, 12, 16, 8, 22, 14, 18, 10, 21, 13, 17, 9, 23, 15, 19, 11],
    [7, 6, 5, 4, 2, 3, 0, 1, 11, 19, 15, 23, 9, 17, 13, 21, 10, 18, 14, 22, 8, 16, 12, 20],
    [8, 23, 17, 14, 20, 11, 18, 13, 16, 4, 2, 9, 6, 12, 10, 0, 1, 21, 19, 7, 22, 3, 5, 15],
    [9, 22, 19, 12, 16, 15, 10, 21, 2, 17, 11, 7, 8, 4, 0, 13, 18, 1, 5, 23, 6, 20, 14, 3],
    [10, 21, 16, 15, 12, 19, 22, 9, 6, 8, 18, 2, 14, 0, 5, 11, 20, 4, 1, 17, 3, 13, 23, 7],
    [11, 20, 18, 13, 8, 23, 14, 17, 10, 2, 5, 19, 0, 9, 15, 7, 6, 16, 22, 1, 12, 4, 3, 21],
    [12, 19, 9, 22, 21, 10, 16, 15, 4, 13, 8, 0, 20, 3, 6, 14, 17, 7, 2, 11, 1, 23, 18, 5],
    [13, 18, 11, 20, 17, 14, 8, 23, 9, 7, 0, 15, 4, 21, 12, 3, 2, 19, 10, 5, 16, 1, 6, 22],
    [14, 17, 8, 23, 13, 18, 20, 11, 12, 0, 6, 10, 3, 15, 22, 5, 4, 9, 16, 2, 21, 7, 1, 19],
    [15, 16, 10, 21, 9, 22, 12, 19, 0, 11, 14, 5, 13, 7, 3, 23, 8, 2, 6, 18, 4, 17, 20, 1],
    [16, 15, 21, 10, 22, 9, 19, 12, 1, 20, 17, 4, 18, 6, 2, 8, 23, 3, 7, 13, 5, 14, 11, 0],
    [17, 14, 23, 8, 18, 13, 11, 20, 19, 1, 7, 21, 2, 16, 9, 4, 5, 22, 15, 3, 10, 6, 0, 12],
    [18, 13, 20, 11, 14, 17, 23, 8, 22, 6, 1, 16, 5, 10, 19, 2, 3, 12, 21, 4, 15, 0, 7, 9],
    [19, 12, 22, 9, 10, 21, 15, 16, 5, 18, 23, 1, 11, 2, 7, 17, 14, 6, 3, 20, 0, 8, 13, 4],
    [20, 11, 13, 18, 23, 8, 17, 14, 21, 3, 4, 12, 1, 22, 16, 6, 7, 15, 9, 0, 19, 5, 2, 10],
    [21, 10, 15, 16, 19, 12, 9, 22, 7, 23, 13, 3, 17, 1, 4, 20, 11, 5, 0, 14, 2, 18, 8, 6],
    [22, 9, 12, 19, 15, 16, 21, 10, 3, 14, 20, 6, 23, 5, 1, 18, 13, 0, 4, 8, 7, 11, 17, 2],
    [23, 8, 14, 17, 11, 20, 13, 18, 15, 5, 3, 22, 7, 19, 21, 1, 0, 10, 12, 6, 9, 2, 4, 16]]

def tab (a b : Fin 24) : Fin 24 := (tabL.getD a.val []).getD b.val 0

/-- inversion table: `q24 (invTab a) = star (q24 a)` (certified by `q24_inv`) -/
def invL : List (Fin 24) :=
  [0, 1, 3, 2, 5, 4, 7, 6, 15, 14, 13, 12, 11, 10, 9, 8, 23, 22, 21, 20, 19, 18, 17, 16]

def invTab (a : Fin 24) : Fin 24 := invL.getD a.val 0

/-- kernel certificate: `tab` is the quaternion product (576 products in `ℍ[ℚ]`) -/
theorem q24_mul : ∀ a b : Fin 24, q24 (tab a b) = q24 a * q24 b := by decide +kernel
theorem q24_inj : Function.Injective q24 := by
  have h : ∀ a b : Fin 24, q24 a = q24 b → a = b := by decide +kernel
  exact fun a b => h a b
theorem q24_inv : ∀ a : Fin 24, q24 (invTab a) = star (q24 a) := by decide +kernel
theorem q24_normSq : ∀ a : Fin 24, Quaternion.normSq (q24 a) = 1 := by decide +kernel
theorem q24_zero : q24 0 = 1 := by decide +kernel

/-- the binary tetrahedral group, carrier `Fin 24` -/
def BT : Type := Fin 24

namespace BT

instance : DecidableEq BT := inferInstanceAs (DecidableEq (Fin 24))
instance : Fintype BT := inferInstanceAs (Fintype (Fin 24))
instance : Mul BT := ⟨fun a b => (tab a b : Fin 24)⟩
instance : One BT := ⟨(0 : Fin 24)⟩
instance : Inv BT := ⟨fun a => (invTab a : Fin 24)⟩

/-- the element with index `i` -/
def of (i : Fin 24) : BT := i

/-- the quaternion of an element -/
def toQ (a : BT) : ℍ[ℚ] := q24 a

theorem toQ_mul (a b : BT) : toQ (a * b) = toQ a * toQ b := q24_mul a b
theorem toQ_one : toQ 1 = 1 := q24_zero
theorem toQ_inj : Function.Injective toQ := q24_inj
theorem toQ_normSq (a : BT) : Quaternion.normSq (toQ a) = 1 := q24_normSq a

instance : Group BT := Group.ofLeftAxioms
  (fun a b c => toQ_inj (by simp only [toQ_mul, mul_assoc]))
  (fun a => toQ_inj (by rw [toQ_mul, toQ_one, one_mul]))
  (fun a => by
    have h : ∀ a : Fin 24, tab (invTab a) a = 0 := by decide +kernel
    exact h a)

theorem mul_def (a b : BT) : a * b = (tab a b : Fin 24) := rfl
theorem inv_def (a : BT) : a⁻¹ = (invTab a : Fin 24) := rfl
theorem one_def : (1 : BT) = ((0 : Fin 24) : BT) := rfl

theorem toQ_inv (a : BT) : toQ a⁻¹ = star (toQ a) := q24_inv a

theorem card_BT : Fintype.card BT = 24 := rfl

/-- injective group hom into the unit group of `ℍ[ℚ]` -/
def toUnits : BT →* (ℍ[ℚ])ˣ where
  toFun a := ⟨toQ a, toQ a⁻¹, by rw [← toQ_mul, mul_inv_cancel, toQ_one],
    by rw [← toQ_mul, inv_mul_cancel, toQ_one]⟩
  map_one' := Units.ext toQ_one
  map_mul' a b := Units.ext (toQ_mul a b)

theorem toUnits_injective : Function.Injective toUnits :=
  fun _ _ h => toQ_inj (congrArg Units.val h)

/-- 2T as a subgroup of `ℍ[ℚ]ˣ` -/
def asSubgroup : Subgroup (ℍ[ℚ])ˣ := toUnits.range

end BT

end TypeECRC
