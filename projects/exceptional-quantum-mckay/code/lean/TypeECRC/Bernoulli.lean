module

public import Mathlib.NumberTheory.BernoulliPolynomials
public import Mathlib.RingTheory.PowerSeries.Exp
public import Mathlib.RingTheory.PowerSeries.Substitution
public import Mathlib.RingTheory.PowerSeries.Derivative
public import Mathlib.RingTheory.PowerSeries.NoZeroDivisors

/-!
# Stage 5: Tseng's `D_X` as the Bernoulli power series (eq:Deltafinal, lem:hgages)

All series are formal in `w = z/ν`: elements of `ℚ⟦X⟧` (`X` is `w`); `zSer φ ν` reads a series in
`w` as a series in `z` over a commutative ring `F` (`w ↦ z/ν`, `rescale ν⁻¹ ∘ map φ`).

* `bern n θ = B_n(θ)` is Mathlib's `Polynomial.bernoulli n` evaluated at `θ`. The paper's convention
  `w e^{wθ}/(e^w - 1) = ∑ B_m(θ) w^m/m!` (the Bernoulli remark after eq:Deltafinal) holds in the
  division-free form `bernGen θ * (e^w - 1) = w e^{θ w}` (`bernGen_mul_exp_sub_one`, from Mathlib's
  `Polynomial.bernoulli_generating_function`), and `bernGen θ` is the only series with this
  property (`bernGen_unique`; `e^w - 1 ≠ 0` in the domain `ℚ⟦X⟧`); `B_1(θ) = θ - 1/2` (`bern_one`).
* eq:Deltafinal per sector, a list `l` of line fractions `θ` (every rank 1):
  `lineSeries θ = ∑_{k≥1} B_{k+1}(θ)/((k+1)k) w^k`, `sectorLog l = ∑_{θ∈l} lineSeries θ`,
  `preExp l = ∑_{θ∈l} (1/2 - θ)` (the exponent of `λ` in the prefactor).
* lem:hgages: `closedLog f = 2 ∑_{j≥1} B_{2j}(f)/(2j(2j-1)) w^{2j-1}` (`2 B_{k+1}(f)/((k+1)k)` at odd
  `k`, `0` at even `k`), and for EVERY `f` and all degrees `sectorLog [f, 1 - f] = closedLog f`
  (`sectorLog_pair`, by the reflection `B_n(1-x) = (-1)^n B_n(x)`, Mathlib's
  `Polynomial.bernoulli_eval_one_sub`); `sectorLog [0, 0] = closedLog 0` (`sectorLog_zero_zero`, from
  `B_n(1) = B_n(0)` for `n ≥ 2`); `preExp [f, 1 - f] = 0`, `preExp [0, 0] = 1`.
* `expS g = exp ∘ g` (Mathlib's `PowerSeries.subst` into `PowerSeries.exp ℚ`), for `g` without
  constant term; `expS g * expS (-g) = 1` (`expS_mul_neg`, by the derivative); `Dser f = exp(-closedLog f)`
  (= `D_X|_c` at `f = f_c`) and `DeltaSer f = exp(closedLog f)` (`Δ_c`), `Dser f * DeltaSer f = 1`.
* The sign form of the proof of lem:hgcalOP: `signLog f = ∑_{m≥1} (-1)^m/(m(m+1)) (B_{m+1}(f) + B_{m+1}(1-f)) w^m
  = -closedLog f` (`signLog_eq`), so `exp(signLog f) = Dser f`.
* Coefficients: `closedLog f` and `Dser f` through `w^5` as polynomials in `f` (`closedLog_coeffs6`,
  `Dser_coeffs6`).
* Negative controls (each a wrong variant proved false at an explicit coefficient): `closedLog_age_shift_bad`,
  `Dser_ne_DeltaSer`, `even_orders_kept_bad`, `preExp_sign_bad`.
-/

@[expose] public section

open PowerSeries

namespace TypeECRC

/-! ### Bernoulli polynomials: the paper's convention -/

/-- `B_n(θ)`: Mathlib's Bernoulli polynomial `Polynomial.bernoulli n` evaluated at `θ` -/
noncomputable def bern (n : ℕ) (θ : ℚ) : ℚ := (Polynomial.bernoulli n).eval θ

/-- the series `∑_m B_m(θ) w^m/m!` -/
noncomputable def bernGen (θ : ℚ) : ℚ⟦X⟧ := PowerSeries.mk fun m => bern m θ / (m.factorial : ℚ)

/-- **the paper's generating function** (division-free form): `(∑ B_m(θ) w^m/m!)(e^w - 1) = w e^{θw}` -/
theorem bernGen_mul_exp_sub_one (θ : ℚ) :
    bernGen θ * (exp ℚ - 1) = X * rescale θ (exp ℚ) := by
  rw [← Polynomial.bernoulli_generating_function (A := ℚ) θ]
  congr 1
  ext m
  simp only [bernGen, bern, coeff_mk, map_smul, Polynomial.coe_aeval_eq_eval, smul_eq_mul]
  ring

theorem exp_sub_one_ne_zero : (exp ℚ - 1 : ℚ⟦X⟧) ≠ 0 := by
  intro h
  have h1 := congrArg (coeff 1) h
  simp at h1

/-- the generating function determines the series: `w e^{θw}/(e^w - 1) = bernGen θ` -/
theorem bernGen_unique (θ : ℚ) (G : ℚ⟦X⟧) (h : G * (exp ℚ - 1) = X * rescale θ (exp ℚ)) :
    G = bernGen θ :=
  mul_right_cancel₀ exp_sub_one_ne_zero (h.trans (bernGen_mul_exp_sub_one θ).symm)

theorem bern_zero (θ : ℚ) : bern 0 θ = 1 := by simp [bern]

/-- the convention agrees with the paper's: `B_1(θ) = θ - 1/2` -/
theorem bern_one (θ : ℚ) : bern 1 θ = θ - 1 / 2 := by
  simp [bern, Polynomial.bernoulli_one]

/-- the reflection `B_n(1 - θ) = (-1)^n B_n(θ)` (Mathlib's `Polynomial.bernoulli_eval_one_sub`) -/
theorem bern_one_sub (n : ℕ) (θ : ℚ) : bern n (1 - θ) = (-1) ^ n * bern n θ :=
  Polynomial.bernoulli_eval_one_sub n θ

/-- `B_n(1) = B_n(0)` for `n ≠ 1` -/
theorem bern_one_eq_zero (n : ℕ) (hn : n ≠ 1) : bern n 1 = bern n 0 := by
  rw [bern, bern, Polynomial.bernoulli_eval_one, Polynomial.bernoulli_eval_zero,
    bernoulli_eq_bernoulli'_of_ne_one hn]

/-! ### eq:Deltafinal per sector and lem:hgages -/

/-- one line of fraction `θ`: `∑_{k≥1} B_{k+1}(θ)/((k+1)k) w^k` -/
noncomputable def lineSeries (θ : ℚ) : ℚ⟦X⟧ :=
  PowerSeries.mk fun k => if k = 0 then 0 else bern (k + 1) θ / (((k : ℚ) + 1) * k)

/-- the series part of `log Δ_c` in eq:Deltafinal (at `λ = ν`, `w = z/ν`) for the lines `l` -/
noncomputable def sectorLog (l : List ℚ) : ℚ⟦X⟧ := (l.map lineSeries).sum

/-- the exponent of `λ` in the prefactor of eq:Deltafinal: `∑_{θ∈l} (1/2 - θ)` -/
def preExp (l : List ℚ) : ℚ := (l.map fun θ => 1 / 2 - θ).sum

/-- the closed form of lem:hgages: `2 B_{k+1}(f)/((k+1)k)` at odd `k`, `0` at even `k` -/
noncomputable def closedLog (f : ℚ) : ℚ⟦X⟧ :=
  PowerSeries.mk fun k => if Odd k then 2 * bern (k + 1) f / (((k : ℚ) + 1) * k) else 0

theorem coeff_closedLog (f : ℚ) (k : ℕ) :
    coeff k (closedLog f) = if Odd k then 2 * bern (k + 1) f / (((k : ℚ) + 1) * k) else 0 :=
  coeff_mk _ _

/-- **lem:hgages, all degrees**: the pair `(f, 1 - f)` cancels the even orders and doubles the odd ones -/
theorem sectorLog_pair (f : ℚ) : sectorLog [f, 1 - f] = closedLog f := by
  ext k
  simp only [sectorLog, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero, map_add,
    lineSeries, closedLog, coeff_mk, bern_one_sub]
  rcases Nat.even_or_odd k with he | ho
  · rw [ite_eq_right (Nat.not_odd_iff_even.mpr he), (Even.add_one he).neg_one_pow]
    split_ifs <;> ring
  · have hk : k ≠ 0 := by rintro rfl; exact Nat.not_odd_zero ho
    simp only [ho, hk, ↓reduceIte, (Odd.add_one ho).neg_one_pow]
    ring

theorem lineSeries_zero_eq_one : lineSeries 0 = lineSeries 1 := by
  ext k
  simp only [lineSeries, coeff_mk]
  split_ifs with hk
  · rfl
  · rw [bern_one_eq_zero (k + 1) (by omega)]

/-- the untwisted pair `(0, 0)` gives the closed form at `f = 0` -/
theorem sectorLog_zero_zero : sectorLog [0, 0] = closedLog 0 := by
  rw [← sectorLog_pair 0, sub_zero]
  simp only [sectorLog, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  rw [lineSeries_zero_eq_one]

theorem preExp_pair (f : ℚ) : preExp [f, 1 - f] = 0 := by
  simp only [preExp, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  ring

theorem preExp_zero_zero : preExp [0, 0] = 1 := by
  norm_num [preExp]

/-! ### The exponential of a series without constant term -/

/-- `exp(g) = exp ∘ g` (Mathlib's substitution into `PowerSeries.exp ℚ`); used for `g(0) = 0` -/
noncomputable def expS (g : ℚ⟦X⟧) : ℚ⟦X⟧ := (exp ℚ).subst g

theorem constantCoeff_expS (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) : constantCoeff (expS g) = 1 := by
  rw [expS, constantCoeff_eq, constantCoeff_subst_of_constantCoeff_zero hg, constantCoeff_exp, map_one]

/-- the chain rule: `(exp g)' = exp g · g'` -/
theorem derivative_expS (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) :
    d⁄dX (expS g) = expS g * d⁄dX g := by
  rw [expS, derivative_subst (HasSubst.of_constantCoeff_zero' hg), derivative_exp]

/-- `exp(g) exp(-g) = 1` -/
theorem expS_mul_neg (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) : expS g * expS (-g) = 1 := by
  have : HasUniqueDiv ℚ := .of_module_rat ℚ
  have hg' : constantCoeff (-g) = 0 := by rw [map_neg, hg, neg_zero]
  refine derivative.ext ?_ ?_
  · rw [Derivation.leibniz, derivative_expS g hg, derivative_expS (-g) hg', derivative_one, map_neg]
    simp only [smul_eq_mul]
    ring
  · rw [map_mul, constantCoeff_expS g hg, constantCoeff_expS _ hg', map_one, mul_one]

/-- the coefficient recursion of `exp(g)`: `(n+1) e_{n+1} = ∑_{i+j=n} e_i (j+1) g_{j+1}` -/
theorem coeff_expS_succ (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) (n : ℕ) :
    coeff (n + 1) (expS g) * (n + 1) =
      ∑ p ∈ Finset.antidiagonal n, coeff p.1 (expS g) * (coeff (p.2 + 1) g * (p.2 + 1)) := by
  rw [← coeff_derivative, derivative_expS g hg, coeff_mul]
  simp only [coeff_derivative]

theorem coeff_one_expS (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) : coeff 1 (expS g) = coeff 1 g := by
  have h := coeff_expS_succ g hg 0
  simp only [Finset.Nat.antidiagonal_zero, Finset.sum_singleton, coeff_zero_eq_constantCoeff_apply,
    constantCoeff_expS g hg] at h
  simpa using h

theorem constantCoeff_closedLog (f : ℚ) : constantCoeff (closedLog f) = 0 := by
  rw [← coeff_zero_eq_constantCoeff_apply, coeff_closedLog, ite_eq_right (by decide)]

/-- **Tseng's operator on the sector of age fraction `f`**: `D_X|_c = exp(-log Δ_c)` (series in `w = z/ν`) -/
noncomputable def Dser (f : ℚ) : ℚ⟦X⟧ := expS (-closedLog f)

/-- the series part of eq:Deltafinal on the sector: `Δ_c = exp(log Δ_c)` -/
noncomputable def DeltaSer (f : ℚ) : ℚ⟦X⟧ := expS (closedLog f)

theorem constantCoeff_Dser (f : ℚ) : constantCoeff (Dser f) = 1 :=
  constantCoeff_expS _ (by rw [map_neg, constantCoeff_closedLog, neg_zero])

theorem constantCoeff_DeltaSer (f : ℚ) : constantCoeff (DeltaSer f) = 1 :=
  constantCoeff_expS _ (constantCoeff_closedLog f)

/-- `D_X|_c · Δ_c = 1` -/
theorem Dser_mul_DeltaSer (f : ℚ) : Dser f * DeltaSer f = 1 := by
  rw [Dser, DeltaSer, mul_comm]
  exact expS_mul_neg _ (constantCoeff_closedLog f)

/-! ### The sign form of the proof of lem:hgcalOP -/

/-- `log Δ_{>0}|_c = ∑_{m≥1} (-1)^m/(m(m+1)) (B_{m+1}(f) + B_{m+1}(1-f)) w^m` -/
noncomputable def signLog (f : ℚ) : ℚ⟦X⟧ :=
  PowerSeries.mk fun m =>
    if m = 0 then 0 else (-1) ^ m / ((m : ℚ) * (m + 1)) * (bern (m + 1) f + bern (m + 1) (1 - f))

/-- the sign form equals `-closedLog f` (all degrees) -/
theorem signLog_eq (f : ℚ) : signLog f = -closedLog f := by
  ext m
  simp only [signLog, closedLog, coeff_mk, map_neg, bern_one_sub]
  rcases Nat.even_or_odd m with he | ho
  · rw [ite_eq_right (Nat.not_odd_iff_even.mpr he), (Even.add_one he).neg_one_pow, he.neg_one_pow]
    split_ifs <;> ring
  · have hk : m ≠ 0 := by rintro rfl; exact Nat.not_odd_zero ho
    simp only [ho, hk, ↓reduceIte, (Odd.add_one ho).neg_one_pow, ho.neg_one_pow]
    ring

/-- `Δ_{>0}|_c = exp(signLog f) = D_X|_c` -/
theorem expS_signLog (f : ℚ) : expS (signLog f) = Dser f := by
  rw [signLog_eq, Dser]

/-! ### Explicit coefficients through `w^5` -/

theorem bernoulli_three' : bernoulli 3 = 0 := bernoulli_eq_zero_of_odd (by decide) (by norm_num)
theorem bernoulli_four' : bernoulli 4 = -1 / 30 := by
  rw [bernoulli_eq_bernoulli'_of_ne_one (by decide), bernoulli'_four]
theorem bernoulli_five' : bernoulli 5 = 0 := bernoulli_eq_zero_of_odd (by decide) (by norm_num)
theorem bernoulli'_five : bernoulli' 5 = 0 := bernoulli'_eq_zero_of_odd (by decide) (by norm_num)
theorem bernoulli'_six : bernoulli' 6 = 1 / 42 := by
  have h2 : Nat.choose 6 2 = 15 := by decide
  have h3 : Nat.choose 6 3 = 20 := by decide
  have h4 : Nat.choose 6 4 = 15 := by decide
  rw [bernoulli'_def]
  norm_num [Finset.sum_range_succ, h2, h3, h4, bernoulli'_four, bernoulli'_five]
theorem bernoulli_six' : bernoulli 6 = 1 / 42 := by
  rw [bernoulli_eq_bernoulli'_of_ne_one (by decide), bernoulli'_six]

theorem bern_two (x : ℚ) : bern 2 x = x ^ 2 - x + 1 / 6 := by
  simp only [bern, Polynomial.bernoulli, Finset.sum_range_succ, Finset.sum_range_zero,
    Polynomial.eval_add, Polynomial.eval_monomial, Polynomial.eval_zero]
  norm_num
  ring

theorem bern_four (x : ℚ) : bern 4 x = x ^ 4 - 2 * x ^ 3 + x ^ 2 - 1 / 30 := by
  have c2 : Nat.choose 4 2 = 6 := by decide
  have c3 : Nat.choose 4 3 = 4 := by decide
  simp only [bern, Polynomial.bernoulli, Finset.sum_range_succ, Finset.sum_range_zero,
    Polynomial.eval_add, Polynomial.eval_monomial, Polynomial.eval_zero]
  norm_num [c2, c3, bernoulli_three', bernoulli_four']
  ring

theorem bern_six (x : ℚ) :
    bern 6 x = x ^ 6 - 3 * x ^ 5 + 5 / 2 * x ^ 4 - 1 / 2 * x ^ 2 + 1 / 42 := by
  have c2 : Nat.choose 6 2 = 15 := by decide
  have c3 : Nat.choose 6 3 = 20 := by decide
  have c4 : Nat.choose 6 4 = 15 := by decide
  have c5 : Nat.choose 6 5 = 6 := by decide
  simp only [bern, Polynomial.bernoulli, Finset.sum_range_succ, Finset.sum_range_zero,
    Polynomial.eval_add, Polynomial.eval_monomial, Polynomial.eval_zero]
  norm_num [c2, c3, c4, c5, bernoulli_three', bernoulli_four', bernoulli_five', bernoulli_six']
  ring

/-- the first `n` coefficients of a series, as a list -/
noncomputable def coeffList (n : ℕ) (g : ℚ⟦X⟧) : List ℚ := (List.range n).map fun k => coeff k g

theorem coeffList_six (g : ℚ⟦X⟧) :
    coeffList 6 g = [coeff 0 g, coeff 1 g, coeff 2 g, coeff 3 g, coeff 4 g, coeff 5 g] := rfl

/-- the closed-form log through `w^5`: `(0, B_2(f), 0, B_4(f)/6, 0, B_6(f)/15)` -/
theorem closedLog_coeffs6 (f : ℚ) :
    coeffList 6 (closedLog f) =
      [0, f ^ 2 - f + 1 / 6, 0, (f ^ 4 - 2 * f ^ 3 + f ^ 2 - 1 / 30) / 6, 0,
        (f ^ 6 - 3 * f ^ 5 + 5 / 2 * f ^ 4 - 1 / 2 * f ^ 2 + 1 / 42) / 15] := by
  rw [coeffList_six]
  simp only [coeff_closedLog]
  norm_num [show ¬ Odd 0 by decide, show Odd 1 by decide, show ¬ Odd 2 by decide,
    show Odd 3 by decide, show ¬ Odd 4 by decide, show Odd 5 by decide]
  simp only [bern_two, bern_four, bern_six]
  refine ⟨trivial, by ring, by ring⟩

theorem coeffList_getD {m n : ℕ} (h : n < m) (g : ℚ⟦X⟧) : (coeffList m g).getD n 0 = coeff n g := by
  simp [coeffList, h]

theorem coeff_closedLog_one (f : ℚ) : coeff 1 (closedLog f) = f ^ 2 - f + 1 / 6 := by
  rw [coeff_closedLog, ite_eq_left (by decide)]; norm_num [bern_two]

theorem coeff_closedLog_three (f : ℚ) :
    coeff 3 (closedLog f) = (f ^ 4 - 2 * f ^ 3 + f ^ 2 - 1 / 30) / 6 := by
  rw [coeff_closedLog, ite_eq_left (by decide)]; norm_num [bern_four]; ring

theorem coeff_closedLog_five (f : ℚ) :
    coeff 5 (closedLog f) = (f ^ 6 - 3 * f ^ 5 + 5 / 2 * f ^ 4 - 1 / 2 * f ^ 2 + 1 / 42) / 15 := by
  rw [coeff_closedLog, ite_eq_left (by decide)]; norm_num [bern_six]; ring

/-- the recursion of `D_X|_c`: `(n+1) d_{n+1} = -∑_{k≤n} d_k (n-k+1) l_{n-k+1}`, `l = closedLog f` -/
theorem coeff_Dser_succ (f : ℚ) (n : ℕ) :
    coeff (n + 1) (Dser f) * (n + 1) =
      -∑ k ∈ Finset.range (n + 1),
        coeff k (Dser f) * (coeff (n - k + 1) (closedLog f) * (((n - k : ℕ) : ℚ) + 1)) := by
  rw [Dser, coeff_expS_succ _ (by rw [map_neg, constantCoeff_closedLog, neg_zero]) n,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  simp only [map_neg]
  ring

/-- `D_X|_c` through `w^5` in terms of `l_1, l_3, l_5` (the odd coefficients of `closedLog f`) -/
theorem Dser_coeffs6_l (f : ℚ) :
    coeffList 6 (Dser f) =
      [1, -coeff 1 (closedLog f), coeff 1 (closedLog f) ^ 2 / 2,
        -coeff 1 (closedLog f) ^ 3 / 6 - coeff 3 (closedLog f),
        coeff 1 (closedLog f) ^ 4 / 24 + coeff 1 (closedLog f) * coeff 3 (closedLog f),
        -coeff 1 (closedLog f) ^ 5 / 120 - coeff 1 (closedLog f) ^ 2 * coeff 3 (closedLog f) / 2
          - coeff 5 (closedLog f)] := by
  rw [coeffList_six]
  set L := closedLog f
  set D := Dser f
  have hL0 : coeff 0 L = 0 := by rw [coeff_closedLog, ite_eq_right (by decide)]
  have hL2 : coeff 2 L = 0 := by rw [coeff_closedLog, ite_eq_right (by decide)]
  have hL4 : coeff 4 L = 0 := by rw [coeff_closedLog, ite_eq_right (by decide)]
  have h0 : coeff 0 D = 1 := by rw [coeff_zero_eq_constantCoeff_apply, constantCoeff_Dser]
  have r0 := coeff_Dser_succ f 0
  have r1 := coeff_Dser_succ f 1
  have r2 := coeff_Dser_succ f 2
  have r3 := coeff_Dser_succ f 3
  have r4 := coeff_Dser_succ f 4
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, Nat.reduceSub, Nat.reduceAdd,
    Nat.cast_ofNat, Nat.cast_zero, Nat.cast_one, tsub_zero, Nat.sub_self] at r0 r1 r2 r3 r4
  rw [hL2, hL4, h0] at *
  have h1 : coeff 1 D = -coeff 1 L := by linear_combination r0
  rw [h1] at r1 r2 r3 r4
  have h2 : coeff 2 D = coeff 1 L ^ 2 / 2 := by linear_combination r1 / 2
  rw [h2] at r2 r3 r4
  have h3 : coeff 3 D = -coeff 1 L ^ 3 / 6 - coeff 3 L := by linear_combination r2 / 3
  rw [h3] at r3 r4
  have h4 : coeff 4 D = coeff 1 L ^ 4 / 24 + coeff 1 L * coeff 3 L := by linear_combination r3 / 4
  rw [h4] at r4
  have h5 : coeff 5 D = -coeff 1 L ^ 5 / 120 - coeff 1 L ^ 2 * coeff 3 L / 2 - coeff 5 L := by
    linear_combination r4 / 5
  rw [h0, h1, h2, h3, h4, h5]

/-! ### Reading a series in `w = z/ν` as a series in `z` -/

section zSer

variable {F : Type*} [CommRing F]

/-- `g ↦ g(z/ν)`: `map φ` (coefficients into `F`) followed by `rescale ν⁻¹` (`w ↦ ν⁻¹ z`) -/
noncomputable def zSer (φ : ℚ →+* F) (ν : Fˣ) : ℚ⟦X⟧ →+* F⟦X⟧ :=
  (rescale ((ν⁻¹ : Fˣ) : F)).comp (map φ)

theorem coeff_zSer (φ : ℚ →+* F) (ν : Fˣ) (g : ℚ⟦X⟧) (n : ℕ) :
    coeff n (zSer φ ν g) = ((ν⁻¹ : Fˣ) : F) ^ n * φ (coeff n g) := by
  simp [zSer, coeff_rescale, coeff_map]

end zSer

/-! ### Negative controls -/

/-- wrong age: shifting the age fraction by `1/12` changes the series (`f = 1/4`, coefficient `w^1`) -/
theorem closedLog_age_shift_bad : closedLog (1 / 4 + 1 / 12) ≠ closedLog (1 / 4) := by
  intro h
  have h1 := congrArg (coeff 1) h
  rw [coeff_closedLog, coeff_closedLog, ite_eq_left (by decide), bern_two, bern_two] at h1
  norm_num at h1

/-- `Δ` for `Δ⁻¹`: `D_X|_c ≠ exp(+closedLog f)` (`f = 1/4`, coefficient `w^1`: `1/48` against `-1/48`) -/
theorem Dser_ne_DeltaSer : Dser (1 / 4) ≠ DeltaSer (1 / 4) := by
  intro h
  have h1 := congrArg (coeff 1) h
  have hD := congrArg (fun l => l[1]?) (Dser_coeffs6_l (1 / 4))
  simp only [coeffList_six, List.getElem?_cons_succ, List.getElem?_cons_zero] at hD
  rw [DeltaSer, coeff_one_expS _ (constantCoeff_closedLog _), Option.some.inj hD,
    coeff_closedLog, ite_eq_left (by decide), bern_two] at h1
  norm_num at h1

/-- even orders kept: `2 · lineSeries f ≠ closedLog f` (`f = 1/4`, coefficient `w^2`: `1/64` against `0`) -/
theorem even_orders_kept_bad : 2 * lineSeries (1 / 4) ≠ closedLog (1 / 4) := by
  intro h
  have h2 := congrArg (coeff 2) h
  have hb : bern 3 (1 / 4) = 3 / 64 := Polynomial.bernoulli_three_eval_one_quarter
  rw [two_mul, map_add, lineSeries, coeff_mk, coeff_closedLog,
    ite_eq_right (by decide), ite_eq_right (by decide), hb] at h2
  norm_num at h2

/-- wrong prefactor: with the sign of `B_1` reversed (`∑ (θ - 1/2)`) the untwisted exponent is `-1`, not `1` -/
theorem preExp_sign_bad : ((([0, 0] : List ℚ).map fun θ => θ - 1 / 2).sum) ≠ preExp [0, 0] := by
  rw [preExp_zero_zero]; norm_num

end TypeECRC
