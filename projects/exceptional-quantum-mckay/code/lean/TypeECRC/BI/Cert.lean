module

public import TypeECRC.QSqrt5
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Algebra.BigOperators.Intervals

/-!
# Kernel-friendly checkers for the 2I certificates

Measured on 12 Nov 2026 (Lean v4.35.0 kernel): deciding `∀ h : Fin 1200, …` through Mathlib's
`Fintype` instances costs about 3.6 ms per element, a structurally recursive Boolean loop over
`ℕ` about 0.1 ms. The 2I certificates (`|G| = 120`) are therefore stated as Boolean loops
(`allN`, `allF`) and sums (`sumN`, `sumF`), evaluated by `decide +kernel`, and transported to the
ordinary statements (`∀`, `Finset.sum`) by the soundness lemmas of this file. Values in `ℤ[φ]`
are computed on pairs `ℤ × ℤ` (`zmulP`), transported to `Z5` by the additive map `toZ5`
(`toZ5_zmulP`). Nothing here is specific to 2I; no new axiom, no `native_decide`.
-/

@[expose] public section

namespace TypeECRC

namespace BICert

/-- `f 0 && … && f (n-1)` -/
def allN : ℕ → (ℕ → Bool) → Bool
  | 0, _ => true
  | n + 1, f => f n && allN n f

theorem allN_true {n : ℕ} {f : ℕ → Bool} (h : allN n f = true) : ∀ i < n, f i = true := by
  induction n with
  | zero => intro i hi; omega
  | succ n ih =>
    simp only [allN, Bool.and_eq_true] at h
    intro i hi
    rcases Nat.lt_succ_iff_lt_or_eq.mp hi with hi | rfl
    · exact ih h.2 i hi
    · exact h.1

/-- the Boolean loop over `Fin n` -/
def allF (n : ℕ) (P : Fin n → Bool) : Bool := allN n fun i => if h : i < n then P ⟨i, h⟩ else true

theorem allF_true {n : ℕ} {P : Fin n → Bool} (h : allF n P = true) (i : Fin n) : P i = true := by
  have := allN_true h i.val i.isLt
  simpa [i.isLt] using this

/-- `f 0 + … + f (n-1)` -/
def sumN {M : Type*} [AddCommMonoid M] : ℕ → (ℕ → M) → M
  | 0, _ => 0
  | n + 1, f => sumN n f + f n

theorem sumN_eq {M : Type*} [AddCommMonoid M] (n : ℕ) (f : ℕ → M) :
    sumN n f = ∑ i ∈ Finset.range n, f i := by
  induction n with
  | zero => rfl
  | succ n ih => rw [sumN, ih, Finset.sum_range_succ]

/-- the sum over `Fin n` -/
def sumF {M : Type*} [AddCommMonoid M] (n : ℕ) (f : Fin n → M) : M :=
  sumN n fun i => if h : i < n then f ⟨i, h⟩ else 0

theorem sumF_eq {M : Type*} [AddCommMonoid M] (n : ℕ) (f : Fin n → M) :
    sumF n f = ∑ i : Fin n, f i := by
  rw [sumF, sumN_eq, ← Fin.sum_univ_eq_sum_range (fun i => if h : i < n then f ⟨i, h⟩ else 0) n]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp [i.isLt]

/-! ### `ℤ[φ]` on pairs -/

/-- `(a₀ + a₁φ)(b₀ + b₁φ)` on pairs -/
def zmulP (x y : ℤ × ℤ) : ℤ × ℤ := (x.1 * y.1 + x.2 * y.2, x.1 * y.2 + x.2 * y.1 + x.2 * y.2)

/-- pairs to `ℤ[φ]`, as an additive map -/
def toZ5 : ℤ × ℤ →+ Z5 where
  toFun x := ⟨x.1, x.2⟩
  map_zero' := rfl
  map_add' _ _ := rfl

theorem toZ5_apply (x : ℤ × ℤ) : toZ5 x = ⟨x.1, x.2⟩ := rfl

theorem toZ5_zmulP (x y : ℤ × ℤ) : toZ5 (zmulP x y) = toZ5 x * toZ5 y := by
  ext <;> simp [toZ5_apply, zmulP]

theorem toZ5_sumF (n : ℕ) (f : Fin n → ℤ × ℤ) : toZ5 (sumF n f) = ∑ i : Fin n, toZ5 (f i) := by
  rw [sumF_eq, map_sum]

theorem toZ5_natPair (n : ℕ) : toZ5 ((n : ℤ), 0) = (n : Z5) := by
  ext <;> simp [toZ5_apply]

theorem toZ5_zero : toZ5 (0, 0) = 0 := rfl

end BICert

end TypeECRC
