module

public import TypeECRC
public import Mathlib.Algebra.QuadraticAlgebra.Basic
public import Mathlib.Data.ZMod.Defs
public import Mathlib.Tactic.Linarith

/-!
Non-vacuity check and negative controls for the stage-2 layer (NOT part of the library).

The cyclic group `C3 = Multiplicative (ZMod 3)` with its three characters over
`K = QuadraticAlgebra ℚ (-1) (-1) = ℚ(ω)`. In a separate `module` file, so that it also tests
that `decide +kernel` can unfold the library's definitions (`FirstOrth`, `ConvAt`) across files
(critic finding 6 / risk R1).

Positive: the stage-2 hypotheses (class functions, FirstOrth, ConvAt, hσ for σ = star,
#rows = #classes) hold for C3 (by `decide +kernel`), and the general theorems then apply
(conjugate-table inverse, complete orthogonal idempotents, ConvAt → Conv, transport by star).
Negative controls (each proved FALSE by `decide +kernel`):
* `firstOrth_bad` : a table with a repeated row fails FirstOrth;
* `convAt_bad` : the correct table with `|G|` replaced by 2 in ConvAt fails;
* `noconj_bad` : the UNconjugated table times the (scaled) `Ybar` is not `|G|·1` (the M1 point:
  `χ⁻¹ ≠ χ̄⁻¹`);
* `hσ_bad` : `χ(g⁻¹) = χ(g)` (σ = id) fails.
-/

@[expose] public section

namespace TypeECRC.CheckC3

abbrev K := QuadraticAlgebra ℚ (-1) (-1)

instance factK : Fact (∀ r : ℚ, r ^ 2 ≠ -1 + -1 * r) :=
  ⟨fun r h => by nlinarith [sq_nonneg (2 * r + 1)]⟩

abbrev G := Multiplicative (ZMod 3)

/-- `ω^n` for `n : ZMod 3` -/
def w (n : ZMod 3) : K := if n = 0 then 1 else if n = 1 then ⟨0, 1⟩ else ⟨-1, -1⟩

/-- the characters `χ_b(g) = ω^(b·g)` -/
def χ (b : ZMod 3) (g : G) : K := w (b * Multiplicative.toAdd g)

/-- a wrong table: rows 1 and 2 equal -/
def χbad (b : ZMod 3) (g : G) : K := w ((if b = 2 then 1 else b) * Multiplicative.toAdd g)

/-- the classes of an abelian group: every element is its own class -/
noncomputable def D : ClassData G (ZMod 3) where
  rep c := Multiplicative.ofAdd c
  bij := by
    constructor
    · intro a b h
      have := ConjClasses.mk_eq_mk_iff_isConj.mp h
      rw [isConj_iff_eq] at this
      simpa using this
    · intro x
      obtain ⟨g, rfl⟩ := ConjClasses.mk_surjective x
      exact ⟨Multiplicative.toAdd g, by simp⟩

lemma rep_eq (c : ZMod 3) : D.rep c = Multiplicative.ofAdd c := rfl

lemma classSize_eq (c : ZMod 3) : D.classSize c = 1 := by
  rw [ClassData.classSize, Finset.card_eq_one]
  exact ⟨D.rep c, by ext g; simp [isConj_iff_eq]⟩

theorem hχ : ∀ b, IsClassFn (χ b) := fun b g h => by
  simp [mul_comm h g]

theorem h1 : FirstOrth χ := by
  unfold FirstOrth; decide +kernel

theorem hconvAt : ConvAt D χ := by
  unfold ConvAt; simp only [rep_eq]; decide +kernel

theorem hσ : ∀ b g, χ b g⁻¹ = starRingEnd K (χ b g) := by
  simp only [starRingEnd_apply]; decide +kernel

theorem hG : (Fintype.card G : K) ≠ 0 := Nat.cast_ne_zero.mpr Fintype.card_ne_zero

theorem hn : Fintype.card (ZMod 3) = Fintype.card (ZMod 3) := rfl

/-- ConvAt → Conv (the bridge) -/
theorem hconv : Conv χ := (convAt_iff_conv D hχ).mp hconvAt

/-- S2.5 instance: the conjugate table's inverse is `Ybar` -/
theorem conj_inv_C3 : ((X D χ).map (starRingEnd K))⁻¹ = Ybar D χ :=
  conj_table_inv (starRingEnd K) hσ hχ hG h1

/-- S2.8 instance -/
theorem coi_C3 : CompleteOrthogonalIdempotents (idem χ) :=
  idem_completeOrthogonalIdempotents D hχ hG h1 hconv hn

/-- S2.9 instance: the conjugate characters satisfy FirstOrth and Conv too -/
theorem h1_star : FirstOrth (fun b g => starRingEnd K (χ b g)) := h1.map _
theorem hconv_star : Conv (fun b g => starRingEnd K (χ b g)) := hconv.map _

/-! Negative controls: each statement is proved false. -/

theorem firstOrth_bad : ¬ FirstOrth χbad := by
  unfold FirstOrth; decide +kernel

theorem convAt_bad : ¬ ∀ a b c : ZMod 3, χ b 1 * ∑ h, χ a h⁻¹ * χ b ((D.rep c)⁻¹ * h) =
    if a = b then (2 : K) * χ b (D.rep c)⁻¹ else 0 := by
  simp only [rep_eq]; decide +kernel

/-- the unconjugated table times `|G| · Ybar` (= `|c| χ_b(rep c)`) is not `|G| · 1` -/
theorem noconj_bad : ¬ ∀ a b : ZMod 3,
    ∑ c : ZMod 3, X D χ a c * ((D.classSize c : K) * χ b (D.rep c)) =
      if a = b then (Fintype.card G : K) else 0 := by
  simp only [X_apply, classSize_eq, rep_eq, Nat.cast_one, ZMod.card, Fintype.card_multiplicative]
  decide +kernel

/-- the same with the conjugate table holds (positive twin of `noconj_bad`) -/
theorem conj_ok : ∀ a b : ZMod 3,
    ∑ c : ZMod 3, (X D χ).map (starRingEnd K) a c * ((D.classSize c : K) * χ b (D.rep c)) =
      if a = b then (Fintype.card G : K) else 0 := by
  simp only [Matrix.map_apply, X_apply, classSize_eq, rep_eq, Nat.cast_one, ZMod.card,
    Fintype.card_multiplicative, starRingEnd_apply]
  decide +kernel

theorem hσ_bad : ¬ ∀ b g, χ b g⁻¹ = χ b g := by
  decide +kernel

end TypeECRC.CheckC3

#print axioms TypeECRC.CheckC3.h1
#print axioms TypeECRC.CheckC3.hconvAt
#print axioms TypeECRC.CheckC3.hσ
#print axioms TypeECRC.CheckC3.hconv
#print axioms TypeECRC.CheckC3.conj_inv_C3
#print axioms TypeECRC.CheckC3.coi_C3
#print axioms TypeECRC.CheckC3.h1_star
#print axioms TypeECRC.CheckC3.hconv_star
#print axioms TypeECRC.CheckC3.firstOrth_bad
#print axioms TypeECRC.CheckC3.convAt_bad
#print axioms TypeECRC.CheckC3.noconj_bad
#print axioms TypeECRC.CheckC3.conj_ok
#print axioms TypeECRC.CheckC3.hσ_bad
