module

public import TypeECRC.BI.Cert
public import TypeECRC.BI.Data
public import Mathlib.Algebra.Quaternion
public import Mathlib.Algebra.Group.MinimalAxioms
public import Mathlib.Algebra.Group.Conj
public import Mathlib.Algebra.Group.Subgroup.Lattice
public import Mathlib.Algebra.Group.Subgroup.Basic
public import Mathlib.Data.Fintype.Basic

/-!
# The binary icosahedral group 2I as `BI := Fin 120`

* `q2 a = R8.toH (raw a) ∈ ℍ[ℤ[φ]]`: twice the unit quaternion of element `a` (coordinates in
  `ℤ[φ]`: the exact integral encoding of decision D1, coordinates scaled by 2).
* `toQ a := ½ • qmap5 (q2 a) ∈ ℍ[K5]`, the unit quaternion over the field `K5 = ℚ(√5)`;
  `toQ_mul`, `toQ_inj`, `toQ_normSq`, `toQ_inv`; `instance : Group BI` by `Group.ofLeftAxioms`
  (associativity transported from `ℍ[K5]`); `toUnits : BI →* ℍ[K5]ˣ` injective; `card_BI = 120`.
* The multiplication table `tab` (data) is certified in two steps (kernel time about a minute
  instead of the ten minutes of `120²` quaternion products, 12 Nov 2026):
  `cert_gen`: `2 q(x g) = q(x) q(g)` for the 120 elements `x` and the three generators `g`;
  `cert_tab`: `tab a b` equals right multiplication of `a` along the word of `b` (`120²` lookups),
  `cert_one`: `tab 1 b = b`. Hence `toQ (tab a b) = toQ a * toQ b` for all `a, b` (`toQ_mul`).
* The paper's generators (ssec:E8defs) `i`, `c₆ = (1+i+j+k)/2`, `g₁₀ = (φ + φ⁻¹ i + j)/2`
  (`gen_q`, `gen_q2`) generate: `closure_gens' : closure {i, c₆, g₁₀} = ⊤`; also `c₃ = (-1+i+j+k)/2`.
-/

@[expose] public section

open Quaternion

namespace TypeECRC

open BICert

namespace BIData

instance decEqQuatZ5 : DecidableEq ℍ[Z5] := fun a b =>
  decidable_of_iff (a.re = b.re ∧ a.imI = b.imI ∧ a.imJ = b.imJ ∧ a.imK = b.imK)
    (by rw [QuaternionAlgebra.ext_iff])

/-- the coefficientwise map `ℍ[ℤ[φ]] → ℍ[ℚ(φ)]` -/
def qmap5 (q : ℍ[Z5]) : ℍ[K5] := ⟨iZ5 q.re, iZ5 q.imI, iZ5 q.imJ, iZ5 q.imK⟩

theorem qmap5_mul (p q : ℍ[Z5]) : qmap5 (p * q) = qmap5 p * qmap5 q := by
  ext <;> simp [qmap5] <;> ring

theorem qmap5_add (p q : ℍ[Z5]) : qmap5 (p + q) = qmap5 p + qmap5 q := by
  ext <;> simp [qmap5]

theorem qmap5_star (q : ℍ[Z5]) : qmap5 (star q) = star (qmap5 q) := by
  ext <;> simp [qmap5]

theorem qmap5_injective : Function.Injective qmap5 := by
  intro p q h
  have h1 := congrArg QuaternionAlgebra.re h
  have h2 := congrArg QuaternionAlgebra.imI h
  have h3 := congrArg QuaternionAlgebra.imJ h
  have h4 := congrArg QuaternionAlgebra.imK h
  simp only [qmap5] at h1 h2 h3 h4
  ext1
  · exact iZ5_injective h1
  · exact iZ5_injective h2
  · exact iZ5_injective h3
  · exact iZ5_injective h4

theorem qmap5_normSq (q : ℍ[Z5]) : Quaternion.normSq (qmap5 q) = iZ5 (Quaternion.normSq q) := by
  simp [qmap5, Quaternion.normSq_def']

/-- twice the unit quaternion of element `a`, in `ℍ[ℤ[φ]]` -/
def q2 (a : Fin 120) : ℍ[Z5] := R8.toH (raw a)

/-! ## Kernel certificates (Boolean loops, `BI.Cert`) -/

/-- `2 q(x g) = q(x) q(g)` for every `x` and the three generators `g` (360 products) -/
theorem cert_gen : allN 120 (fun x => allN 3 (fun k =>
    R8.dbl (rawN (tabNN x (gidx k))) == R8.mul (rawN x) (rawN (gidx k)))) = true := by
  decide +kernel

/-- `tab a b` is right multiplication of `a` along the word of `b` (`120²` entries) -/
theorem cert_tab : allN 120 (fun a => allN 120 (fun b => tabNN a b == foldW a (wordN b))) = true := by
  decide +kernel

/-- `tab 1 b = b` -/
theorem cert_one : allN 120 (fun b => tabNN 0 b == b) = true := by decide +kernel

/-- `raw` is injective (`120²` comparisons) -/
theorem cert_inj : allN 120 (fun a => allN 120 (fun b => !(rawN a == rawN b) || a == b)) = true := by
  decide +kernel

/-- `2 q(a⁻¹) = conj (2 q(a))` and `a⁻¹ a = 1` -/
theorem cert_inv : allN 120 (fun a => (rawN (invNN a) == R8.conj (rawN a)) && tabNN (invNN a) a == 0) =
    true := by decide +kernel

/-- `|2 q_a|² = 4` -/
theorem cert_nsq : allN 120 (fun a => R8.nsq0 (rawN a) == 4 && R8.nsq1 (rawN a) == 0) = true := by
  decide +kernel

/-! ## Consequences -/

theorem gidx_lt (k : ℕ) : gidx k < 120 := by unfold gidx; split_ifs <;> decide

/-- the generator with letter `k` (`0 = i`, `1 = c₆`, otherwise `g₁₀`) -/
def gF (k : ℕ) : Fin 120 := ⟨gidx k, gidx_lt k⟩

theorem gidx_red (k : ℕ) : ∃ j < 3, gidx k = gidx j := by
  by_cases h0 : k = 0
  · exact ⟨0, by omega, by rw [h0]⟩
  by_cases h1 : k = 1
  · exact ⟨1, by omega, by rw [h1]⟩
  exact ⟨2, by omega, by simp [gidx, h0, h1]⟩

theorem raw_gen (x : Fin 120) (k : ℕ) : R8.dbl (raw (tab x (gF k))) = R8.mul (raw x) (raw (gF k)) := by
  obtain ⟨j, hj, hk⟩ := gidx_red k
  have h := allN_true (allN_true cert_gen x.val x.isLt) j hj
  simp only [beq_iff_eq] at h
  simp only [raw, tab, gF, hk]
  exact h

/-- right multiplication along a word, in `Fin 120` -/
def foldF (a : Fin 120) (w : List ℕ) : Fin 120 := w.foldl (fun x k => tab x (gF k)) a

theorem foldF_val (a : Fin 120) (w : List ℕ) : (foldF a w).val = foldW a.val w := by
  induction w generalizing a with
  | nil => rfl
  | cons k w ih => exact ih (tab a (gF k))

theorem tab_eq_foldF (a b : Fin 120) : tab a b = foldF a (wordN b.val) := by
  apply Fin.ext
  rw [foldF_val]
  have h := allN_true (allN_true cert_tab a.val a.isLt) b.val b.isLt
  simp only [beq_iff_eq] at h
  exact h

theorem tab_zero (b : Fin 120) : tab 0 b = b := by
  apply Fin.ext
  have h := allN_true cert_one b.val b.isLt
  simp only [beq_iff_eq] at h
  exact h

theorem raw_inj : Function.Injective raw := by
  intro a b h
  have h' := allN_true (allN_true cert_inj a.val a.isLt) b.val b.isLt
  simp only [raw] at h
  simp only [h, beq_self_eq_true, Bool.not_true, Bool.false_or, beq_iff_eq] at h'
  exact Fin.ext h'

theorem raw_inv (a : Fin 120) : raw (invTab a) = R8.conj (raw a) := by
  have h := allN_true cert_inv a.val a.isLt
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact h.1

theorem tab_invTab (a : Fin 120) : tab (invTab a) a = 0 := by
  have h := allN_true cert_inv a.val a.isLt
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  exact Fin.ext h.2

theorem q2_normSq (a : Fin 120) : Quaternion.normSq (q2 a) = 4 := by
  have h := allN_true cert_nsq a.val a.isLt
  simp only [Bool.and_eq_true, beq_iff_eq] at h
  rw [q2, R8.normSq_toH]
  simp only [raw, h.1, h.2]
  rfl

theorem q2_inj : Function.Injective q2 := fun _ _ h => raw_inj (R8.toH_injective h)

theorem q2_inv (a : Fin 120) : q2 (invTab a) = star (q2 a) := by
  rw [q2, raw_inv, R8.toH_conj, q2]

theorem q2_zero : q2 0 = 2 := by
  have h : raw 0 = ⟨2, 0, 0, 0, 0, 0, 0, 0⟩ := by decide +kernel
  rw [q2, h]
  ext <;> simp [R8.toH] <;> rfl

/-- the unit quaternion of element `a`, over `K5 = ℚ(√5)` -/
def toQF (a : Fin 120) : ℍ[K5] := (1 / 2 : K5) • qmap5 (q2 a)

/-- if `2 q_c = q_a q_b` on the raw data then `toQF c = toQF a * toQF b` -/
theorem toQF_of_raw {a b c : Fin 120} (h : R8.dbl (raw c) = R8.mul (raw a) (raw b)) :
    toQF c = toQF a * toQF b := by
  have h' := congrArg (fun r => qmap5 (R8.toH r)) h
  simp only [R8.toH_dbl, R8.toH_mul, qmap5_add, qmap5_mul] at h'
  simp only [toQF, q2, smul_mul_smul_comm]
  rw [← h', smul_add, ← add_smul]
  norm_num

theorem toQF_gen (x : Fin 120) (k : ℕ) : toQF (tab x (gF k)) = toQF x * toQF (gF k) :=
  toQF_of_raw (raw_gen x k)

theorem toQF_foldF (a : Fin 120) (w : List ℕ) :
    toQF (foldF a w) = toQF a * (w.map fun k => toQF (gF k)).prod := by
  induction w generalizing a with
  | nil => simp [foldF]
  | cons k w ih =>
    have e : foldF a (k :: w) = foldF (tab a (gF k)) w := rfl
    rw [e, ih, toQF_gen, List.map_cons, List.prod_cons, mul_assoc]

theorem toQF_zero : toQF 0 = 1 := by
  have h : qmap5 (q2 0) = 2 := by
    rw [q2_zero]; ext <;> simp [qmap5] <;> rfl
  rw [toQF, h, show (2 : ℍ[K5]) = (2 : K5) • (1 : ℍ[K5]) by rw [two_smul, one_add_one_eq_two], smul_smul]
  norm_num

/-- `toQF` is multiplicative on the table: `q(ab) = q(a) q(b)` for all `120²` pairs -/
theorem toQF_tab (a b : Fin 120) : toQF (tab a b) = toQF a * toQF b := by
  have hb : toQF b = ((wordN b.val).map fun k => toQF (gF k)).prod := by
    have e : b = foldF 0 (wordN b.val) := by rw [← tab_eq_foldF, tab_zero]
    conv_lhs => rw [e]
    rw [toQF_foldF, toQF_zero, one_mul]
  rw [tab_eq_foldF, toQF_foldF, hb]

theorem toQF_inj : Function.Injective toQF := by
  intro a b h
  exact q2_inj (qmap5_injective (smul_right_injective _ (by norm_num : (1 / 2 : K5) ≠ 0) h))

theorem toQF_normSq (a : Fin 120) : Quaternion.normSq (toQF a) = 1 := by
  rw [toQF, Quaternion.normSq_smul, qmap5_normSq, q2_normSq]
  have h4 : iZ5 4 = 4 := map_ofNat iZ5 4
  rw [h4]
  norm_num

theorem toQF_inv (a : Fin 120) : toQF (invTab a) = star (toQF a) := by
  rw [toQF, q2_inv, qmap5_star, toQF, Quaternion.star_smul]

end BIData

open BIData

/-- the binary icosahedral group, carrier `Fin 120` -/
def BI : Type := Fin 120

namespace BI

instance : DecidableEq BI := inferInstanceAs (DecidableEq (Fin 120))
instance : Fintype BI := inferInstanceAs (Fintype (Fin 120))
instance : Mul BI := ⟨fun a b => (tab a b : Fin 120)⟩
instance : One BI := ⟨(0 : Fin 120)⟩
instance : Inv BI := ⟨fun a => (invTab a : Fin 120)⟩

/-- the element with index `i` -/
def of (i : Fin 120) : BI := i

/-- the unit quaternion of an element, over `K5 = ℚ(√5)` -/
def toQ (a : BI) : ℍ[K5] := toQF a

theorem toQ_mul (a b : BI) : toQ (a * b) = toQ a * toQ b := toQF_tab a b

theorem toQ_one : toQ 1 = 1 := toQF_zero

theorem toQ_inj : Function.Injective toQ := toQF_inj

theorem toQ_normSq (a : BI) : Quaternion.normSq (toQ a) = 1 := toQF_normSq a

instance : Group BI := Group.ofLeftAxioms
  (fun a b c => toQ_inj (by simp only [toQ_mul, mul_assoc]))
  (fun a => toQ_inj (by rw [toQ_mul, toQ_one, one_mul]))
  (fun a => tab_invTab a)

theorem mul_def (a b : BI) : a * b = (tab a b : Fin 120) := rfl
theorem inv_def (a : BI) : a⁻¹ = (invTab a : Fin 120) := rfl
theorem one_def : (1 : BI) = ((0 : Fin 120) : BI) := rfl

theorem toQ_inv (a : BI) : toQ a⁻¹ = star (toQ a) := toQF_inv a

theorem card_BI : Fintype.card BI = 120 := rfl

/-- injective group hom into the unit group of `ℍ[K5]` -/
def toUnits : BI →* (ℍ[K5])ˣ where
  toFun a := ⟨toQ a, toQ a⁻¹, by rw [← toQ_mul, mul_inv_cancel, toQ_one],
    by rw [← toQ_mul, inv_mul_cancel, toQ_one]⟩
  map_one' := Units.ext toQ_one
  map_mul' a b := Units.ext (toQ_mul a b)

theorem toUnits_injective : Function.Injective toUnits :=
  fun _ _ h => toQ_inj (congrArg Units.val h)

/-- 2I as a subgroup of `ℍ[K5]ˣ` -/
def asSubgroup : Subgroup (ℍ[K5])ˣ := toUnits.range

/-! ## The paper's generators `i`, `c₆`, `g₁₀` (ssec:E8defs) -/

/-- `i` -/
def gi : BI := of 2
/-- `c₆ = (1+i+j+k)/2` -/
def c6 : BI := of 8
/-- `g₁₀ = (φ + φ⁻¹ i + j)/2` -/
def g10 : BI := of 56
/-- `c₃ = (-1+i+j+k)/2` -/
def c3 : BI := of 16

theorem raw_gens : raw gi = ⟨0, 0, 2, 0, 0, 0, 0, 0⟩ ∧ raw c6 = ⟨1, 0, 1, 0, 1, 0, 1, 0⟩ ∧
    raw g10 = ⟨0, 1, -1, 1, 1, 0, 0, 0⟩ ∧ raw c3 = ⟨-1, 0, 1, 0, 1, 0, 1, 0⟩ := by decide +kernel

/-- the generators are the paper's quaternions, doubled, coordinates in `ℤ[φ]` -/
theorem gen_q2 : q2 gi = ⟨0, 2, 0, 0⟩ ∧ q2 c6 = ⟨1, 1, 1, 1⟩ ∧
    q2 g10 = ⟨phiZ, phiInvZ, 1, 0⟩ ∧ q2 c3 = ⟨-1, 1, 1, 1⟩ := by
  obtain ⟨h1, h2, h3, h4⟩ := raw_gens
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [q2, h1, h2, h3, h4, R8.toH] <;> rfl

theorem iZ5_mk (x y : ℤ) : iZ5 ⟨x, y⟩ = ⟨(x : ℚ), (y : ℚ)⟩ := rfl

/-- the generators over `K5`, in the paper's form `½ (…)`: `i`, `½(1+i+j+k)`, `½(φ + φ⁻¹ i + j)`,
`½(-1+i+j+k)` (with `φ⁻¹ = φ - 1`) -/
theorem gen_q : toQ gi = (1 / 2 : K5) • ⟨0, 2, 0, 0⟩ ∧ toQ c6 = (1 / 2 : K5) • ⟨1, 1, 1, 1⟩ ∧
    toQ g10 = (1 / 2 : K5) • ⟨phiK, phiK - 1, 1, 0⟩ ∧ toQ c3 = (1 / 2 : K5) • ⟨-1, 1, 1, 1⟩ := by
  obtain ⟨h1, h2, h3, h4⟩ := raw_gens
  refine ⟨?_, ?_, ?_, ?_⟩ <;>
  · simp only [toQ, toQF, q2, h1, h2, h3, h4, R8.toH, qmap5, iZ5_mk]
    congr 1
    all_goals (refine QuaternionAlgebra.ext ?_ ?_ ?_ ?_ <;> refine QuadraticAlgebra.ext ?_ ?_ <;>
      norm_num [phiK, QuadraticAlgebra.re_one, QuadraticAlgebra.im_one, QuadraticAlgebra.re_ofNat, QuadraticAlgebra.im_ofNat])

/-- `toQ gi = i` -/
theorem toQ_gi : toQ gi = ⟨0, 1, 0, 0⟩ := by
  rw [gen_q.1]
  refine QuaternionAlgebra.ext ?_ ?_ ?_ ?_ <;> simp

theorem gF_mem (k : ℕ) : gF k = gi ∨ gF k = c6 ∨ gF k = g10 := by
  obtain ⟨j, hj, hk⟩ := gidx_red k
  have e : gF k = gF j := Fin.ext hk
  rw [e]
  rcases (by omega : j = 0 ∨ j = 1 ∨ j = 2) with rfl | rfl | rfl
  · left; rfl
  · right; left; rfl
  · right; right; rfl

/-- **2I is generated by `i`, `c₆`, `g₁₀`** (every element is an explicit word, `tab_eq_foldF`) -/
theorem closure_gens' : Subgroup.closure ({gi, c6, g10} : Set BI) = ⊤ := by
  rw [eq_top_iff]
  intro b _
  have e : (b : Fin 120) = foldF 0 (wordN (show Fin 120 from b).val) := by
    rw [← tab_eq_foldF, tab_zero]
  rw [show b = (foldF 0 (wordN (show Fin 120 from b).val) : BI) from e]
  generalize wordN (show Fin 120 from b).val = w
  suffices h : ∀ x : BI, x ∈ Subgroup.closure ({gi, c6, g10} : Set BI) →
      (foldF x w : BI) ∈ Subgroup.closure ({gi, c6, g10} : Set BI) from
    h 1 (Subgroup.one_mem _)
  induction w with
  | nil => intro x hx; exact hx
  | cons k w ih =>
    intro x hx
    apply ih (tab x (gF k))
    have hg : (gF k : BI) ∈ Subgroup.closure ({gi, c6, g10} : Set BI) := by
      apply Subgroup.subset_closure
      rcases gF_mem k with h | h | h <;> rw [h] <;> simp
    exact Subgroup.mul_mem _ hx hg

end BI

end TypeECRC
