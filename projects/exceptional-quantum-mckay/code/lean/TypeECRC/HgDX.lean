module

public import TypeECRC.Idempotents

/-!
# Stage 4: the finite matrix identity of eq:hgDX (lem:hgcalOP), for any finite group

The finite (order-by-order algebraic) content of lem:hgcalOP of main_E_backup.tex, Section 19,
in the dictionary of `work/m1/final/dictionary.txt` (sections 1, 3, 4) and the proof of the lemma
(`work/m1/final/lemma-draft.txt`). Everything is over a commutative `K`-algebra `A` (in the paper
`A = ℂ(ν)[[z]]`; here abstract), with `ν : Aˣ` the equivariant weight.

The objects, for a class labelling `D : ClassData G C` and a table `χ : I → G → K`:

* the state space at the orbifold point is `C → A`, written in the normalised sector basis
  `1̄_c = ν^{-age c} 1_c` (`age : C → ℤ` arbitrary; the paper's ages are `paperAge`, `0` on the
  identity class and `1` elsewhere, as for every `G < SU(2)`);
* `etaBar K D ν x y = ∑_{a,e} x_a y_e θ(K_a K_e)/ν²`: the pairing `η_X = θ/ν²` transported by
  `1̄_c ↦ K_c` (lem:classalgebra; dictionary section 3), `θ` the trace form of `K[G]`;
* `unitVec ν age c`: the class `1_c = ν^{age c} 1̄_c`;
* `ftil D χ ν b`: the normalised idempotent `f̃_b = (|G| ν/dim b) f_b = ν ∑_c χ_b(γ_c⁻¹) 1̄_c`
  (`ftil_of_idem` shows it is `(|G|ν/χ_b(1)) e_b` under `1̄_c ↦ K_c`);
* `Psi D χ ν age`, `Ψ_{cb} = η_X(1_c, f̃_b)`;
* `Rop D χ d`, `R_{ab} = |G|⁻¹ ∑_{g ∈ G} χ_a(g) χ_b(g⁻¹) F(g)`, `F(g) = d_{[g]}`: the matrix of the
  operator `P = diag(d_c)` (diagonal on the sectors) in the frame `(f̃_b)`, the formula of the lemma.
  That `R_X|_OP` IS this matrix is the analytic content of the lemma (virtual localisation, Tseng's
  theorem, the dilaton equation, Teleman's uniqueness: flag M2); it is NOT formalised here (user
  decision 4, 11 Nov 2026), and the series `D_X|_c` is an abstract diagonal `d : C → A`.

Results:
* `etaBar_ftil` : `(f̃_b)` is orthonormal (first orthogonality only);
* `Rop_eq` : `R = X · diag(d) · Y` (S2.6), and `P_ftil` : `P f̃_b = ∑_a R_{ab} f̃_a`, i.e. `R` is the
  matrix of `P` in the frame `(f̃_b)`;
* `Psi_eq` : `Ψ_{cb} = ν^{age c - 1} χ_b(γ_c) |c|/|G|`; `Psi_eq_theta` : the same through
  `θ(K_c e_b)` (critic finding 3);
* `Psi_mul_Rop_apply` : `(Ψ R)_{cb} = ν^{age c - 1} d_{c̄} Ybar_{cb}` (no symmetry assumed on `d`);
* **`hgDX`** : if `d_{c̄} = d_c` (the ages of `γ_c⁻¹` are those of `γ_c`), then
  `(Ψ R)_{cb} = ν^{age c - 1} d_c χ_b(γ_c)/|C(γ_c)|`; `hgDX_matrix` : `Ψ R = diag(ν^{age-1} d) (σ X)⁻¹`
  (the conjugate table); `hgDX_paper` : with the paper's ages, `ν^{age c - 1} = ν^{-δ_{c0}}`.
* `etaBar_unitVec_paper` : with the paper's ages `η_X(1_0,1_0) = 1/(|G|ν²)` and, on twisted
  sectors, `η_X(1_a,1_e) = δ_{e,ā}/|C(γ_a)|` (the text after eq:E6Ibases).
-/

@[expose] public section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open Matrix

namespace TypeECRC

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {I C : Type*} [Fintype I] [DecidableEq I] [Fintype C] [DecidableEq C]

namespace ClassData

variable (D : ClassData G C)

/-- the label `c̄` of the class of `γ_c⁻¹` -/
noncomputable def invClass (c : C) : C := D.classOf (D.rep c)⁻¹

lemma isConj_rep_invClass (c : C) : IsConj (D.rep (D.invClass c)) (D.rep c)⁻¹ :=
  D.isConj_rep_classOf _

lemma invClass_eq_iff {c e : C} : D.invClass c = e ↔ IsConj (D.rep e) (D.rep c)⁻¹ := by
  rw [invClass, D.classOf_eq_iff]; exact isConj_comm

/-- `c̄` is the identity class only for the identity class -/
lemma invClass_eq_one_iff (c : C) : D.invClass c = D.classOf 1 ↔ c = D.classOf 1 := by
  rw [invClass, D.classOf_eq_classOf_iff, isConj_one_left, inv_eq_one]
  conv_rhs => rw [← D.classOf_rep c, D.classOf_eq_classOf_iff, isConj_one_left]

end ClassData

/-- `χ_b(γ_{c̄}⁻¹) = χ_b(γ_c)` for a class function -/
lemma IsClassFn.apply_inv_rep_invClass {R : Type*} {f : G → R} (hf : IsClassFn f)
    (D : ClassData G C) (c : C) : f (D.rep (D.invClass c))⁻¹ = f (D.rep c) := by
  have := hf.inv.eq_of_isConj (D.isConj_rep_invClass c)
  simpa using this

/-- the paper's ages for `G < SU(2)`: `0` on the identity class, `1` on every other class -/
noncomputable def paperAge (D : ClassData G C) (c : C) : ℤ := if c = D.classOf 1 then 0 else 1

section HgDX

variable {K : Type*} [Field K] {A : Type*} [CommRing A] [Algebra K A]
variable (D : ClassData G C)

variable (K) in
/-- the pairing `η_X = θ/ν²` in the normalised sector basis `1̄_c ↦ K_c`:
`etaBar x y = ∑_{a,e} x_a y_e θ(K_a K_e)/ν²` -/
noncomputable def etaBar (ν : Aˣ) (x y : C → A) : A :=
  ∑ a, ∑ e, x a * y e *
    (((ν⁻¹ : Aˣ) : A) ^ 2 * algebraMap K A (theta (classSum (K := K) D a * classSum D e)))

/-- the class `1_c = ν^{age c} 1̄_c`, in the coordinates of the normalised basis -/
noncomputable def unitVec (ν : Aˣ) (age : C → ℤ) (c : C) : C → A :=
  Pi.single c ((ν ^ age c : Aˣ) : A)

/-- the normalised idempotent `f̃_b = ν ∑_c χ_b(γ_c⁻¹) 1̄_c`, in normalised coordinates -/
noncomputable def ftil (χ : I → G → K) (ν : Aˣ) (b : I) : C → A :=
  fun c => (ν : A) * algebraMap K A (χ b (D.rep c)⁻¹)

/-- `Ψ_{cb} = η_X(1_c, f̃_b)` -/
noncomputable def Psi (χ : I → G → K) (ν : Aˣ) (age : C → ℤ) : Matrix C I A :=
  Matrix.of fun c b => etaBar K D ν (unitVec ν age c) (ftil D χ ν b)

/-- the lemma's formula `R_{ab} = |G|⁻¹ ∑_{g ∈ G} χ_a(g) χ_b(g⁻¹) F(g)`, `F(g) = d_{[g]}` -/
noncomputable def Rop (χ : I → G → K) (d : C → A) : Matrix I I A :=
  Matrix.of fun a b => algebraMap K A (Fintype.card G : K)⁻¹ *
    ∑ g, algebraMap K A (χ a g * χ b g⁻¹) * d (D.classOf g)

/-- the operator `P = diag(d_c)`, diagonal on the sectors -/
def Pop (d : C → A) (x : C → A) : C → A := fun c => d c * x c

/-- `η_X` pairs `1̄_a` only with `1̄_{ā}`, with weight `|a|/(|G| ν²)` -/
theorem etaBar_eq (ν : Aˣ) (x y : C → A) :
    etaBar K D ν x y = ∑ a, x a * y (D.invClass a) *
      (((ν⁻¹ : Aˣ) : A) ^ 2 * algebraMap K A ((D.classSize a : K) / (Fintype.card G : K))) := by
  unfold etaBar
  refine Finset.sum_congr rfl fun a _ => ?_
  have hiff : ∀ e, IsConj (D.rep e) (D.rep a)⁻¹ ↔ D.invClass a = e :=
    fun e => (D.invClass_eq_iff).symm
  simp only [theta_classSum_mul, hiff, apply_ite (algebraMap K A), map_zero, mul_ite, mul_zero]
  rw [Finset.sum_ite_eq]
  simp

/-- `η_X` is linear in its second argument -/
theorem etaBar_sum_smul_right (ν : Aˣ) (x : C → A) (r : I → A) (y : I → C → A) :
    etaBar K D ν x (∑ i, r i • y i) = ∑ i, r i * etaBar K D ν x (y i) := by
  simp only [etaBar_eq, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, Finset.mul_sum,
    Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun a _ => ?_
  ring

/-- the units identity `ν^k ν ν⁻² = ν^{k-1}` -/
lemma units_pow_mul (ν : Aˣ) (k : ℤ) :
    ((ν ^ k : Aˣ) : A) * (ν : A) * ((ν⁻¹ : Aˣ) : A) ^ 2 = ((ν ^ (k - 1) : Aˣ) : A) := by
  have h : ν ^ k * ν * ν⁻¹ ^ 2 = ν ^ (k - 1) := by group
  rw [← h, Units.val_mul, Units.val_mul, Units.val_pow_eq_pow_val]

/-- `η_X(1_c, y) = ν^{age c - 2} |c|/|G| · y_{c̄}` -/
theorem etaBar_unitVec (ν : Aˣ) (age : C → ℤ) (c : C) (y : C → A) :
    etaBar K D ν (unitVec ν age c) y = ((ν ^ age c : Aˣ) : A) * y (D.invClass c) *
      (((ν⁻¹ : Aˣ) : A) ^ 2 * algebraMap K A ((D.classSize c : K) / (Fintype.card G : K))) := by
  rw [etaBar_eq]
  rw [Finset.sum_eq_single c]
  · simp [unitVec]
  · intro a _ hac; simp [unitVec, hac]
  · intro h; exact absurd (Finset.mem_univ c) h

variable {D}
variable {χ : I → G → K}

/-- `f̃_b = (|G| ν/χ_b(1)) e_b` under `1̄_c ↦ K_c`: if `e_b = ∑_c a_c K_c` then
`f̃_b = ν (|G|/χ_b(1)) ∑_c a_c 1̄_c` -/
theorem ftil_of_idem (hG : (Fintype.card G : K) ≠ 0) {b : I} (hd : χ b 1 ≠ 0) (ν : Aˣ)
    (coef : C → K) (h : idem χ b = ∑ c, coef c • classSum (K := K) D c) (c : C) :
    ftil D χ ν b c = (ν : A) * algebraMap K A ((Fintype.card G : K) / χ b 1 * coef c) := by
  have hc := congrArg (fun x : MonoidAlgebra K G => x.coeff (D.rep c)) h
  simp only [coeff_sum_smul_classSum, D.classOf_rep, coeff_idem] at hc
  rw [ftil, ← hc]
  congr 2
  field_simp

/-- the frame `(f̃_b)` is orthonormal for `η_X` (first orthogonality) -/
theorem etaBar_ftil (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (ν : Aˣ) (a b : I) :
    etaBar K D ν (ftil D χ ν a) (ftil D χ ν b) = if a = b then 1 else 0 := by
  have hν : (ν : A) * (ν : A) * ((ν⁻¹ : Aˣ) : A) ^ 2 = 1 := by
    have := Units.mul_inv ν
    linear_combination ((ν : A) * ((ν⁻¹ : Aˣ) : A) + 1) * this
  rw [etaBar_eq]
  have e : ∀ c, ftil D χ ν a c * ftil D χ ν b (D.invClass c) *
      (((ν⁻¹ : Aˣ) : A) ^ 2 * algebraMap K A ((D.classSize c : K) / (Fintype.card G : K))) =
      algebraMap K A ((D.classSize c : K) / (Fintype.card G : K) *
        (χ a (D.rep c)⁻¹ * χ b (D.rep c))) := by
    intro c
    simp only [ftil, (hχ b).apply_inv_rep_invClass D c, map_mul]
    linear_combination (algebraMap K A ((D.classSize c : K) / (Fintype.card G : K)) *
      algebraMap K A (χ a (D.rep c)⁻¹) * algebraMap K A (χ b (D.rep c))) * hν
  rw [Finset.sum_congr rfl fun c _ => e c, ← map_sum]
  have h := inv_card_mul_sum (K := K) (A := K) D ((hχ a).inv.mul (hχ b))
  simp only [Algebra.algebraMap_self, RingHom.id_apply] at h
  rw [← h, h1.inv_left a b]
  split_ifs <;> simp [hG]

/-- **S2.6 for `R`**: `R = X · diag(d) · Y` -/
theorem Rop_eq (hχ : ∀ b, IsClassFn (χ b)) (d : C → A) :
    Rop D χ d = (X D χ).map (algebraMap K A) * diagonal d * (Y D χ).map (algebraMap K A) := by
  ext a b
  have h := change_of_basis (D := D) (A := A) hχ (F := fun g => d (D.classOf g))
    (D.isClassFn_classOf.comp d) a b
  simp only [D.classOf_rep] at h
  rw [Rop, of_apply]; exact h

/-- `R` is the matrix of `P = diag(d)` in the frame `(f̃_b)`: `P f̃_b = ∑_a R_{ab} f̃_a` -/
theorem P_ftil (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ)
    (hn : Fintype.card I = Fintype.card C) (ν : Aˣ) (d : C → A) (b : I) :
    Pop d (ftil D χ ν b) = ∑ a, Rop D χ d a b • ftil D χ ν a := by
  funext c
  have hR : ∀ a, Rop D χ d a b =
      ∑ e, algebraMap K A (X D χ a e) * d e * algebraMap K A (Y D χ e b) := by
    intro a
    rw [Rop_eq hχ, Matrix.mul_apply]
    refine Finset.sum_congr rfl fun e _ => ?_
    rw [Matrix.mul_diagonal, map_apply, map_apply]
  rw [Finset.sum_apply]
  simp only [Pi.smul_apply, smul_eq_mul, hR, ftil, Pop, Finset.sum_mul]
  rw [Finset.sum_comm]
  have hE : ∀ e : C, ∑ a, algebraMap K A (X D χ a e) * d e * algebraMap K A (Y D χ e b) *
      ((ν : A) * algebraMap K A (χ a (D.rep c)⁻¹)) =
      (ν : A) * d e * algebraMap K A ((∑ a, χ a (D.rep c)⁻¹ * χ a (D.rep e)) * Y D χ e b) := by
    intro e
    rw [Finset.sum_mul, map_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ => ?_
    simp only [X_apply, map_mul]; ring
  rw [Finset.sum_congr rfl fun e _ => hE e]
  simp only [second_orth hχ hG h1 hn c, ite_mul, zero_mul, apply_ite (algebraMap K A), map_zero,
    mul_ite, mul_zero]
  rw [Finset.sum_ite_eq]
  simp only [Finset.mem_univ, ite_true, Y_apply]
  have hs := classSize_ne_zero_of_card (D := D) hG c
  have : (Fintype.card G : K) / (D.classSize c : K) *
      ((D.classSize c : K) / (Fintype.card G : K) * χ b (D.rep c)⁻¹) = χ b (D.rep c)⁻¹ := by
    field_simp
  rw [this]; ring

/-- `Ψ_{cb} = η_X(1_c, f̃_b) = ν^{age c - 1} |c|/|G| χ_b(γ_c)` -/
theorem Psi_eq (hχ : ∀ b, IsClassFn (χ b)) (ν : Aˣ) (age : C → ℤ) (c : C) (b : I) :
    Psi D χ ν age c b = ((ν ^ (age c - 1) : Aˣ) : A) * algebraMap K A (Ybar D χ c b) := by
  rw [Psi, of_apply, etaBar_unitVec, ftil, (hχ b).apply_inv_rep_invClass D c, Ybar_apply,
    ← units_pow_mul ν (age c), map_mul]
  ring

/-- the same through the class algebra: `Ψ_{cb} = ν^{age c - 1} (|G|/χ_b(1)) θ(K_c e_b)` -/
theorem Psi_eq_theta (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) {b : I}
    (hd : χ b 1 ≠ 0) (ν : Aˣ) (age : C → ℤ) (c : C) :
    Psi D χ ν age c b = ((ν ^ (age c - 1) : Aˣ) : A) *
      algebraMap K A ((Fintype.card G : K) / χ b 1 * theta (classSum (K := K) D c * idem χ b)) := by
  rw [Psi_eq hχ, theta_classSum_mul_idem_eq_Ybar D hχ]
  congr 2
  field_simp

/-- **eq:hgDX, raw form**: `(Ψ R)_{cb} = ν^{age c - 1} d_{c̄} |c|/|G| χ_b(γ_c)`, with no
symmetry assumed on `d` (the lemma's computation `(Ψ R)_{cb} = η_X(1_c, P f̃_b)`) -/
theorem Psi_mul_Rop_apply (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Aˣ) (age : C → ℤ)
    (d : C → A) (c : C) (b : I) :
    (Psi D χ ν age * Rop D χ d) c b =
      ((ν ^ (age c - 1) : Aˣ) : A) * d (D.invClass c) * algebraMap K A (Ybar D χ c b) := by
  have hR : (Psi D χ ν age * Rop D χ d) c b =
      etaBar K D ν (unitVec ν age c) (Pop d (ftil D χ ν b)) := by
    rw [P_ftil hχ hG h1 hn ν d b, etaBar_sum_smul_right, mul_apply]
    refine Finset.sum_congr rfl fun a _ => ?_
    rw [Psi, of_apply, mul_comm]
  rw [hR, etaBar_unitVec, Pop, ftil, (hχ b).apply_inv_rep_invClass D c, Ybar_apply,
    ← units_pow_mul ν (age c), map_mul]
  ring

/-- **eq:hgDX** (lem:hgcalOP, the finite identity): if `d_{c̄} = d_c`, then
`(Ψ R)_{cb} = ν^{age c - 1} d_c χ_b(γ_c)/|C(γ_c)|` -/
theorem hgDX (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Aˣ) (age : C → ℤ)
    (d : C → A) (hinv : ∀ c, d (D.invClass c) = d c) (c : C) (b : I) :
    (Psi D χ ν age * Rop D χ d) c b = ((ν ^ (age c - 1) : Aˣ) : A) * d c *
      algebraMap K A (χ b (D.rep c) / (Nat.card (Subgroup.centralizer {D.rep c}) : K)) := by
  rw [Psi_mul_Rop_apply hχ hG h1 hn, hinv, Ybar_eq_div_centralizer hG]

/-- **eq:hgDX**, matrix form (`I = C`): `Ψ R = diag(ν^{age - 1} d) (σ X)⁻¹`, the inverse of the
conjugate table (`σ` with `χ_b(g⁻¹) = σ(χ_b(g))`, e.g. complex conjugation) -/
theorem hgDX_matrix {χ : C → G → K} (σ : K →+* K) (hσ : ∀ b g, χ b g⁻¹ = σ (χ b g))
    (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ)
    (ν : Aˣ) (age : C → ℤ) (d : C → A) (hinv : ∀ c, d (D.invClass c) = d c) :
    Psi D χ ν age * Rop D χ d = diagonal (fun c => ((ν ^ (age c - 1) : Aˣ) : A) * d c) *
      (((X D χ).map σ)⁻¹).map (algebraMap K A) := by
  ext c b
  rw [Psi_mul_Rop_apply hχ hG h1 rfl, hinv, diagonal_mul, map_apply,
    conj_table_inv σ hσ hχ hG h1]

/-- with the paper's ages, `ν^{age c - 1} = ν^{-δ_{c0}}` -/
lemma units_pow_paperAge_sub_one (D : ClassData G C) (ν : Aˣ) (c : C) :
    ((ν ^ (paperAge D c - 1) : Aˣ) : A) = if c = D.classOf 1 then ((ν⁻¹ : Aˣ) : A) else 1 := by
  unfold paperAge
  split_ifs <;> simp

/-- **eq:hgDX with the paper's ages** (`G < SU(2)`): `(Ψ R)_{cb} = ν^{-δ_{c0}} d_c χ_b(γ_c)/|C(γ_c)|` -/
theorem hgDX_paper (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Aˣ)
    (d : C → A) (hinv : ∀ c, d (D.invClass c) = d c) (c : C) (b : I) :
    (Psi D χ ν (paperAge D) * Rop D χ d) c b =
      (if c = D.classOf 1 then ((ν⁻¹ : Aˣ) : A) else 1) * d c *
        algebraMap K A (χ b (D.rep c) / (Nat.card (Subgroup.centralizer {D.rep c}) : K)) := by
  rw [hgDX hχ hG h1 hn ν (paperAge D) d hinv, units_pow_paperAge_sub_one]

variable (D)

/-- the pairing on the unnormalised classes with the paper's ages (the text after eq:E6Ibases):
`η_X(1_a, 1_e) = δ_{e,ā} |a|/|G|`, times `ν⁻²` on the untwisted sector only; i.e.
`η_X(1_0,1_0) = 1/(|G|ν²)` and `η_X(1_a,1_ā) = 1/|C(γ_a)|` for `a ≠ 0` -/
theorem etaBar_unitVec_paper (ν : Aˣ) (a e : C) :
    etaBar K D ν (unitVec ν (paperAge D) a) (unitVec ν (paperAge D) e) =
      if e = D.invClass a then
        (if a = D.classOf 1 then ((ν⁻¹ : Aˣ) : A) ^ 2 else 1) *
          algebraMap K A ((D.classSize a : K) / (Fintype.card G : K))
      else 0 := by
  rw [etaBar_unitVec]
  by_cases he : e = D.invClass a
  · subst he
    rw [ite_eq_left rfl, unitVec, Pi.single_eq_same]
    have hage : paperAge D (D.invClass a) = paperAge D a := by
      simp only [paperAge, D.invClass_eq_one_iff]
    rw [hage]
    unfold paperAge
    split_ifs
    · simp
    · have h : ν ^ (1 : ℤ) * ν ^ (1 : ℤ) * ν⁻¹ ^ 2 = 1 := by group
      have h' := congrArg Units.val h
      simp only [Units.val_mul, Units.val_pow_eq_pow_val, Units.val_one] at h'
      linear_combination (algebraMap K A ((D.classSize a : K) / (Fintype.card G : K))) * h'
  · rw [ite_eq_right he, unitVec, Pi.single_apply, ite_eq_right (Ne.symm he)]
    ring

end HgDX

end TypeECRC
