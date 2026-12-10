module

public import TypeECRC.HgDX
public import TypeECRC.Bernoulli
public import Mathlib.RingTheory.PowerSeries.Log
public import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Stage 7: lem:hgcalOP with explicit, named hypotheses (any finite group)

The chain of lem:hgcalOP (main_E_backup.tex Section 19, main.tex Section 10) stated with every external
input an explicit, named hypothesis, so that the chain can be audited. Design: the proposal
`work/lean-s7/design/final/PROPOSAL-FINAL.txt` of 14 Nov 2026 (errata to its section 3 (H3) and section
6.4 in `work/lean-s7/README.txt`), accepted by the user the same day ("happy with all recommendations, go
ahead"): Q1 the design below; Q2 one quantisation convention for Tseng's `Δ̂` and Givental-Teleman's `R̂`
(the `Model` docstring); Q3 `GroupHyps.ages` in the trace form; Q4 (H2) in the basis `1̄`; Q6 the options
`ages_unique` and `normX_unique`; Q7 three modules: this file (objects, hypotheses, P-lemmas, the
theorem), `HgCalOPControls.lean` (models, satisfiability, controls) and `HgCalOPInst.lean` (2T, 2O, 2I).
Source: the compiled sketch `work/lean-s7/design/final/sketch/HypFinal.lean` (sha256 44d4bb50...), whose
statements and proofs are moved here unchanged (namespace `TypeECRC` instead of `HypFinal`). Fix round of
14 Nov 2026 (the user: "yes, go ahead please"): the new field `GroupHyps.chiV_row` (`χ_V` is a row of the
table; the pattern that takes `GroupHyps` apart in `hgcalOP` has one more `-`), and the flags of (H1),
(H3), (H5), (H7), (H8).

* The abstract side, NOT formalised (`Model`): potentials, the quantised action `T̂`, Tseng's change of
  variables `chg`, trivial theories `triv`. The potentials `Z_X`, `Z_BG` enter only through the named
  equations.
* The explicit objects: the three-point function (`tripleCount`, `c3Class`, `tri`), the pairings
  (`gramOf`, `gramBar`, `gramBG`), normalised idempotent frames (`IsNormIdemFrame`, `ftil`, `eBG`, the
  norms `normX`, `normBG`), the frame matrices `frameMat`, `frameInv`, Tseng's operator (`tsengLine`,
  `tsengDelta`, `tsengOp` with an integral `z⁰` exponent, `IsZ0Exp`; `sEuInv`), `Δ_pre` (`DeltaPre`),
  Givental's conditions `IsRMat`, `D_X` (`dXg`), and `R_X|_OP` as the DEFINITION `calR T = Φ⁻¹ T Φ`.
* The nine named hypotheses (there is no (H4)): `H1_loc`, `H2_ob`, `H3_tseng`, `H5_nat`, `H6_jk`,
  `H7_dil`, `H8_da`, `H9_gt`, `H10_uniq`, each with plain words, citation (MR numbers) and flags in its
  docstring; (H9), (H10) are premised on the frame identification `FrameX`, which is proved from (H2);
  the group data `GroupHyps`; the bundle `Hyps` (`s = sEuInv`, `e^{s₀} = ν⁻¹`, the norm `ν|G|/dim b`).
* The P-lemmas, among them `ftil_isNormIdemFrame` (under (H2), `(f̃_b)` with norms `ν|G|/dim b` is the
  normalised idempotent frame of the algebra of `X` at OP), `DeltaPre_isometry`, `tsengOp_zero` (Tseng's
  operator is `diag(D_X)`), `isRMat_diag_dXg` (`P = diag(D_X)` is an R-matrix), `calR_diagonal`.
* **`hgcalOP`**, `hgcalOP_of_hyps`: `R_X|_OP = R(D_X)`, and eq:hgDX with `Ψ_X` computed from the pairing
  of `X`, for any finite `G`.
* Q6: `ages_unique`, `GroupHyps.ages_unique` (with the range, the trace form determines the ages);
  `IsNormIdemFrame.norm_unique`, `normX_unique`, `normX_unique_c3Class` (`FrameX` pins the norms
  `ν|G|/dim b`).

What remains informal (proposal 6.4, with its erratum): the truth of (H1)-(H10), cited or argued in the
text, with the flags: S1b (in (H1)) and S6a ((H8)) are argued in the text without a citation; (H5) has no
numbered statement, and the text uses it without citation; (H7), the expansion of `Z_BG` at the shifted
dilaton point `-ν⁻¹ z 1₀`, is not stated by Tseng (CITATIONS 1(e)), as the text says; (H10) has no single
numbered statement; (H9) and (H10) are M2. The values `s_k`, `e^{s₀}` of (H3) are Tseng's own
(MR2578300 §6.2, proof of Prop. 6.2.1), not a step of the draft. The fidelity of `Model` (potentials
read in their own symplectic spaces, one quantisation convention). That `c3X` are the invariants of `X`,
and that `η` and `⋆` are read off them (fundamental-class axiom, `η(x ⋆ y, w) = ⟨x, y, w⟩`). Teleman's
`E` against Givental's `R` (the sign of `z`). The irreducibility of the `χ_b` (decision of 11 Nov 2026).
The link of `Ψ_X R` to the solutions of eq:QDEtau (prop:hgorbifold, outside the lemma).
-/

@[expose] public noncomputable section

-- style linter only: the section `variable`s are shared by all statements of this file
set_option linter.unusedSectionVars false

open Matrix PowerSeries

namespace TypeECRC

universe u

/-! ## The abstract side (NOT formalised) -/

/-- The objects that stay abstract. `Pot`: potentials (all genera, modulo the constants of Tseng
Thm 4.2.1), each read in its own symplectic space (`BG`, twisted `BG`, `X`); `act T`: the quantised
action `T̂` of an operator on `H[[z]]`, given by its matrix in the basis `1̄`, with ONE quantisation
convention for Tseng's `Δ̂` (Coates-Givental) and Givental-Teleman's `R̂`; `chg L`: the change of
variables along the linear isometry `L` (Tseng's identification, Lemma 3.2.1, with the twisted
dilaton shift); `triv ψ n`: the trivial theory whose correlators vanish unless all insertions lie on
one `ψ_b`, and are then `n_b^{2g-2+k}` times those of a point. `ZXd`, `ZXa`: descendant and ancestor
potentials of `X` at `τ = 0`; `ZBGtw`: the `(e_{G_m}^{-1}, V)`-twisted potential of `BG`; `ZBG`: the
potential of `BG`. None of these is formalised; they enter only through the named hypotheses.

The quantisation convention (user decision Q2, 14 Nov 2026): ONE `act` serves both Tseng's `Δ̂` in (H3),
(H5) and Givental-Teleman's `R̂` in (H9), (H10). For `P = diag(D_X)` the ambiguities `R ↔ R(-z)⁻¹` and
`R ↔ Rᵀ` are invisible, since `P(-z) P(z) = 1` and `F_{c̄} = F_c`; the ambiguity `R ↔ R⁻¹` is exactly
C2 (`Δ` for `Δ⁻¹`), which the control `sign_needed` (`HgCalOPControls.lean`) checks. -/
structure Model (Cs Is A : Type*) where
  Pot : Type u
  act : Matrix Cs Cs A → Pot → Pot
  chg : Matrix Cs Cs A → Pot → Pot
  triv : (Is → Cs → A) → (Is → A) → Pot
  ZXd : Pot
  ZXa : Pot
  ZBGtw : Pot
  ZBG : Pot

section General

variable {G : Type*} [Group G] [Fintype G] [DecidableEq G]
variable {I C : Type*} [Fintype I] [DecidableEq I] [Fintype C] [DecidableEq C]
variable {K : Type*} [Field K] {F : Type*} [Field F] [Algebra K F]

/-! ## The explicit objects -/

/-- `ν` as a unit of `A = F⟦z⟧` (the constant series), as `BT.nuA` -/
def nuA (ν : Fˣ) : (F⟦X⟧)ˣ := Units.map (PowerSeries.C : F →+* F⟦X⟧).toMonoidHom ν

@[simp] theorem nuA_coe (ν : Fˣ) : ((nuA ν : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C (ν : F) := rfl

theorem nuA_inv_coe (ν : Fˣ) :
    (((nuA ν)⁻¹ : (F⟦X⟧)ˣ) : F⟦X⟧) = PowerSeries.C ((ν⁻¹ : Fˣ) : F) := by
  rw [nuA, Units.coe_map_inv]; rfl

theorem C_inv_mul_C (e : Fˣ) : PowerSeries.C ((e⁻¹ : Fˣ) : F) * PowerSeries.C (e : F) = 1 := by
  rw [← map_mul, Units.inv_mul, map_one]

theorem C_mul_C_inv (e : Fˣ) : PowerSeries.C (e : F) * PowerSeries.C ((e⁻¹ : Fˣ) : F) = 1 := by
  rw [← map_mul, Units.mul_inv, map_one]

/-- `N_abc = #{(g₁,g₂,g₃) ∈ a × b × c | g₁g₂g₃ = 1}`, counted through `(g₁, g₂)`, `g₃ = (g₁g₂)⁻¹` -/
def tripleCount (D : ClassData G C) (a b c : C) : ℕ :=
  (Finset.univ.filter fun p : G × G =>
    IsConj p.1 (D.rep a) ∧ IsConj p.2 (D.rep b) ∧ IsConj (p.1 * p.2)⁻¹ (D.rep c)).card

/-- the right-hand side of the obstruction-bundle count in the basis `1̄`: `ν⁻² N_abc/|G|` -/
def c3Class (D : ClassData G C) (ν : Fˣ) (a b c : C) : F :=
  ((ν⁻¹ : Fˣ) : F) ^ 2 * ((tripleCount D a b c : F) / (Fintype.card G : F))

/-- the Gram matrix (basis `1̄`) of the pairing `η(x, y) = ⟨x, y, 1⟩_{0,3}` of a three-point
function (fundamental class axiom), as constant series -/
def gramOf (D : ClassData G C) (c3 : C → C → C → F) : Matrix C C F⟦X⟧ :=
  Matrix.of fun a e => PowerSeries.C (c3 a e (D.classOf 1))

variable (K) in
/-- the Gram matrix of the library's `etaBar` (`η_X = θ/ν²` under `1̄_c ↦ K_c`) -/
def gramBar (D : ClassData G C) (ν : Fˣ) : Matrix C C F⟦X⟧ :=
  Matrix.of fun a e => (((nuA ν)⁻¹ : (F⟦X⟧)ˣ) : F⟦X⟧) ^ 2 *
    algebraMap K F⟦X⟧ (theta (classSum (K := K) D a * classSum D e))

/-- the Gram matrix of BG's pairing in the basis `1̄`: `η_BG(1̄_a, 1̄_e) = ν^{-age a - age e} N_{ae1}/|G|`
(MR1950944 Prop 3.1, Cor 3.2: `η_BG(1_a, 1_e) = δ_{e,ā}/|C(γ_a)|`), written `(1 or ν⁻²) N_{ae1}/|G|`
since `N_{ae1} = 0` unless `e = ā`, and `age ā = age a` -/
def gramBG (D : ClassData G C) (ν : Fˣ) : Matrix C C F⟦X⟧ :=
  Matrix.of fun a e => PowerSeries.C ((if a = D.classOf 1 then 1 else ((ν⁻¹ : Fˣ) : F) ^ 2) *
    ((tripleCount D a e (D.classOf 1) : F) / (Fintype.card G : F)))

/-- `Ψ_{cb} = η(1_c, f̃_b)` for the pairing with Gram matrix `gr` (covector components) -/
def PsiG (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (gr : Matrix C C F⟦X⟧) :
    Matrix C I F⟦X⟧ :=
  Matrix.of fun c b => unitVec (nuA ν) (paperAge D) c ⬝ᵥ (gr *ᵥ ftil D χ (nuA ν) b)

/-- the frame matrix `Φ`: column `b` is `f̃_b` in the basis `1̄` -/
def frameMat (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) : Matrix C I F⟦X⟧ :=
  Matrix.of fun c b => ftil D χ (nuA ν) b c

/-- its inverse: `(Φ⁻¹)_{bc} = η(f̃_b, 1̄_c) = ν⁻¹ |c|/|G| χ_b(γ_c)` -/
def frameInv (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) : Matrix I C F⟦X⟧ :=
  Matrix.of fun b c => PowerSeries.C ((ν⁻¹ : Fˣ) : F) * algebraMap K F⟦X⟧ (Ybar D χ c b)

/-- **`R_X|_OP`, a definition**: the matrix `Φ⁻¹ T Φ` of the calibration `T` (an operator on `H[[z]]`,
basis `1̄`, the object Givental and Teleman quantise) in the frame `(f̃_b)`; `calR_frame`:
`T f̃_b = ∑_a (calR T)_{ab} f̃_a` (the column convention O9) -/
def calR (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (T : Matrix C C F⟦X⟧) : Matrix I I F⟦X⟧ :=
  frameInv D χ ν * T * frameMat D χ ν

/-- Givental's conditions on a calibration (basis `1̄`, `gr` the Gram matrix of `η`):
`T(0) = 1` and the symplectic condition `T(-z)ᵀ η T(z) = η` -/
def IsRMat (gr T : Matrix C C F⟦X⟧) : Prop :=
  T.map (PowerSeries.constantCoeff (R := F)) = 1 ∧ (T.map evalNegHom)ᵀ * gr * T = gr

/-- the genus-0 three-point function `⟨x, y, 1̄_k⟩ = ∑_{i,j} x_i y_j c3(i, j, k)` of `c3` -/
def tri (c3 : C → C → C → F) (x y : C → F⟦X⟧) (k : C) : F⟦X⟧ :=
  ∑ i, ∑ j, x i * y j * PowerSeries.C (c3 i j k)

/-- `(ψ_b)` is an orthonormal frame of normalised idempotents, with norms `n_b`, of the Frobenius
algebra whose three-point function is `c3` (pairing `η(x, y) = ⟨x, y, 1̄_1⟩`, product by
`η(x ⋆ y, w) = ⟨x, y, w⟩`): `η(ψ_a, ψ_b) = δ_ab` and `ψ_a ⋆ ψ_b = δ_ab n_b ψ_b`, the latter in the form
`⟨ψ_a, ψ_b, 1̄_k⟩ = δ_ab n_b η(1̄_k, ψ_b)` for every `k` (equivalent, `η` being nondegenerate) -/
def IsNormIdemFrame (D : ClassData G C) (c3 : C → C → C → F) (ψ : I → C → F⟦X⟧)
    (n : I → F⟦X⟧) : Prop :=
  (∀ a b, tri c3 (ψ a) (ψ b) (D.classOf 1) = if a = b then 1 else 0) ∧
    ∀ a b k, tri c3 (ψ a) (ψ b) k =
      if a = b then n b * tri c3 (Pi.single k 1) (ψ b) (D.classOf 1) else 0

/-- the eigenline fractions of `V` on the sector `c` (`G < SU(2)`, lem:hgages) -/
def linesOf (D : ClassData G C) (f : C → ℚ) (c : C) : List ℚ :=
  if c = D.classOf 1 then [0, 0] else [f c, 1 - f c]

/-- Tseng's coefficients for `c = e_{G_m}^{-1}` on a line of weight `ν`, in `w = z/ν`:
`s_k ν^k = (-1)^k (k-1)!` (`k ≥ 1`) -/
def sEuInv (k : ℕ) : ℚ := (-1) ^ k * ((k - 1).factorial : ℚ)

/-- the draft's eq:sk, `s_k ν^k = (k-1)!` (the class `(λ - x)^{-1}`): used only in the control
`sign_needed` -/
def sDraft (k : ℕ) : ℚ := ((k - 1).factorial : ℚ)

/-- one eigenline `θ` on a point sector (Tseng Thm 1, `m = k+1`): `∑_{k ≥ 1} s_k B_{k+1}(θ)/(k+1)! w^k` -/
def tsengLine (s : ℕ → ℚ) (θ : ℚ) : ℚ⟦X⟧ :=
  PowerSeries.mk fun k => if k = 0 then 0 else s k * bern (k + 1) θ / ((k + 1).factorial : ℚ)

/-- the coefficient of `s₀` in the `z⁰` part of `log Δ` on a sector: `(1/2) rk V^(0) + ∑_θ B₁(θ)` -/
def s0Exp (l : List ℚ) : ℚ := (l.count 0 : ℚ) / 2 + (l.map (bern 1)).sum

/-- the series part of Tseng's `Δ` on the sector with lines `l`, class with coefficients `s`, in `z` -/
def tsengDelta (s : ℕ → ℚ) (φ : ℚ →+* F) (ν : Fˣ) (l : List ℚ) : F⟦X⟧ :=
  zSer φ ν (expS ((l.map (tsengLine s)).sum))

/-- `q c` is the exponent of the `z⁰` factor `exp(s₀ · s0Exp)` of Tseng's `Δ` on the sector `c`,
required to be an integer (it is `0` here: `isZ0Exp_iff`) -/
def IsZ0Exp (D : ClassData G C) (f : C → ℚ) (q : C → ℤ) : Prop :=
  ∀ c, (q c : ℚ) = s0Exp (linesOf D f c)

/-- Tseng's operator on the point sectors of `BG` at `e^{s₀} = es0`: `z⁰` factor `(e^{s₀})^{q_c}` times
the series part, for the class with coefficients `s` -/
def tsengOp (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (s : ℕ → ℚ) (es0 : Fˣ)
    (q : C → ℤ) : Matrix C C F⟦X⟧ :=
  diagonal fun c => PowerSeries.C (((es0 ^ q c : Fˣ)) : F) * tsengDelta s φ ν (linesOf D f c)

/-- `D_X|_c(z) = exp(-closedLog f_c)(z/ν)` for any `G` -/
def dXg (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (c : C) : F⟦X⟧ := zSer φ ν (Dser (f c))

/-- the inverse of Tseng's identification `a ↦ a √c(V^(0))` when `e^{s₀} = es0` -/
def DeltaPre (D : ClassData G C) (es0 : Fˣ) : Matrix C C F⟦X⟧ :=
  diagonal fun c => if c = D.classOf 1 then PowerSeries.C ((es0⁻¹ : Fˣ) : F) else 1

def DeltaPreInv (D : ClassData G C) (es0 : Fˣ) : Matrix C C F⟦X⟧ :=
  diagonal fun c => if c = D.classOf 1 then PowerSeries.C (es0 : F) else 1

/-- the orthonormal idempotent frame of `BG`, `e_b = ∑_c χ_b(γ_c⁻¹) 1_c`, in the coordinates of `1̄` -/
def eBG (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (b : I) : C → F⟦X⟧ :=
  fun c => ((nuA ν ^ paperAge D c : (F⟦X⟧)ˣ) : F⟦X⟧) * algebraMap K F⟦X⟧ (χ b (D.rep c)⁻¹)

/-- the norm `|G|/dim b` of the trivial theory of `BG` (JK Prop. 4.2) -/
def normBG (χ : I → G → K) (b : I) : F⟦X⟧ := algebraMap K F⟦X⟧ ((Fintype.card G : K) / χ b 1)

/-- the norm `|G|ν/dim b` of the trivial theory of `X` at OP -/
def normX (χ : I → G → K) (ν : Fˣ) (b : I) : F⟦X⟧ := PowerSeries.C (ν : F) * normBG χ b

/-- the trivial theory of the frame `(f̃_b)` with norms `|G|ν/dim b` (that it is the trivial theory of
`(H(X), ⋆|_OP, η_X)` is the premise `FrameX` of (H9), (H10), discharged by (H2) and a P-lemma) -/
def ZI (M : Model.{u} C I F⟦X⟧) (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) : M.Pot :=
  M.triv (ftil D χ (nuA ν)) (normX χ ν)

/-! ## The hypotheses, each a named `Prop` (in the order of the proof) -/

/-- **(H1) Virtual localisation** [S1a-S1c].
Plain words: the `G_m`-equivariant theory of `X`, in all genera and sectors, is the
`(e_{G_m}^{-1}, V)`-twisted theory of `BG`. The fixed locus is the origin (S1a), and there are no compact
curves, so all stable maps are constant (S1b); virtual localisation (S1c).
Lean: the descendant potential of `X` at `τ = 0` is the twisted potential of `BG`.
Cite: MR1666787 (Graber-Pandharipande); the orbifold form for `[ℂⁿ/G]` with an isolated fixed point:
MR2578300 §4.3.
FLAG: S1b is argued in the text without a citation (the coarse space `ℂ²/G` is affine, so a stable map is
constant on it). -/
def H1_loc (M : Model.{u} C I F⟦X⟧) : Prop := M.ZXd = M.ZBGtw

/-- **(H2) The obstruction-bundle count** [S2a, S2c, S2d].
Plain words: in the basis `1̄`, the genus-0 three-point invariants of `X` at `τ = 0` are
`⟨1̄_a, 1̄_b, 1̄_c⟩ = ν⁻² N_abc/|G|`. The product `⋆` at `τ = 0` is the equivariant Chen-Ruan product
(S2a); the obstruction bundle `(H¹(Σ, O_Σ) ⊗ V)^H` has rank `∑ age - codim V^H` and weight `ν`, and the
integration is over `V^H` (S2c); `N_abc/|G|` is the three-point function of `BG` (S2d; the basis `1̄`
absorbs the factor `ν^{∑ age}`, user decision Q4).
Lean: the three-point table `c3X` of `X` is `c3Class D ν`. It is used twice: for the pairing `η_X`
(`gramOf`, the fundamental-class axiom; it enters `Ψ_X` and the R-matrix conditions), and for the
product (`η(x ⋆ y, w) = ⟨x, y, w⟩`) through the premise `FrameX` of (H9) and (H10)
(`ftil_isNormIdemFrame`).
Cite: MR2104605 §4.1, proof of Thm 4.1.5, Prop 4.2.2; MR2450211 Thm 7.2.1; MR1950944 Prop 3.1.
FLAG: none. -/
def H2_ob (D : ClassData G C) (ν : Fˣ) (c3X : C → C → C → F) : Prop := c3X = c3Class D ν

/-- **(H3) Tseng's theorem at Tseng's values for `e⁻¹`** [S3a, S3b, S3d].
Plain words: the twisted potential of `BG` is Tseng's `Δ̂` applied to `Z_BG`, read through Tseng's
identification `chg (Δ_pre)`. On each point sector `Δ` is the product of two factors: the exponential
of `∑_k s_k ∑_θ B_{k+1}(θ)/(k+1)! (z/ν)^k`, summed over the eigenline fractions `θ` of `V` on the
sector (`linesOf`, `tsengDelta`); and the `z⁰` factor `exp(s₀ (½ rk V^(0) + ∑_θ B₁(θ)))`, written
`(e^{s₀})^q` for every integral exponent `q` (`IsZ0Exp`; `q = 0` here, `isZ0Exp_iff`).
Lean: for every such `q`, `Z_BG^tw = chg (Δ_pre) (act (tsengOp D φ ν f s e^{s₀} q) Z_BG)`; `Hyps` uses
it at `s = sEuInv` (`s_k = (-1)^k (k-1)!/ν^k`, `k ≥ 1`, the class `e⁻¹`) and `e^{s₀} = ν⁻¹`.
Cite: MR2578300 Thm 1, Thm 4.2.1, Def 4.1.2, Assumption 2.5.9, Rmk 4.2.4 (the convention for `e⁻¹`);
Lemma 3.2.1, (3.2.1.1), §3.2 (the identification `chg`); for the values, MR2578300 §6.2, proof of
Prop. 6.2.1. There Tseng himself applies Thm 4.2.1, with the differential equation (6.2.1.1) in the
`s_k`, to the twisted theory at the values of the inverse `ℂ*`-equivariant Euler class, in all genera (the
descendant potential): `e⁻¹ = exp(∑ s*_k ch_k)` with `s*_k = (-1)^(k+1) s_k` for `k > 0` and
`s*_0 = -s_0 - π√-1`, where `s_0 = ln λ` and `s_k = (-1)^(k-1) (k-1)!/λ^k` (`k > 0`) are the values
(5.1.0.1) of the Euler class. With `λ = -ν` these are the values used here: `s*_k = (-1)^k (k-1)!/ν^k`
(`sEuInv k = s*_k ν^k`) and `e^{s*_0} = ν⁻¹` (exactly; `s*_0` itself is `-log ν` up to the branch of the
logarithm).
FLAG: none for the values, which are Tseng's. What Tseng does not state is the expansion of `Z_BG` at the
shifted dilaton point `-ν⁻¹ z 1₀`: that is (H7), and it is flagged there (CITATIONS 1(e)). -/
def H3_tseng (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (M : Model.{u} C I F⟦X⟧)
    (s : ℕ → ℚ) (es0 : Fˣ) : Prop :=
  ∀ q, IsZ0Exp D f q → M.ZBGtw = M.chg (DeltaPre D es0) (M.act (tsengOp D φ ν f s es0 q) M.ZBG)

/-- **(H5) Naturality of quantisation** [S5a, S5f].
Plain words: `Δ_pre` is a linear isometry `(H, η_BG) → (H, η_X)`. For it, changing variables after
quantising equals quantising the conjugated operator: `L(T̂ Z) = (L T L⁻¹)^ (L Z)`.
Lean: stated for Tseng's operator only (an instance of naturality), and premised on the isometry
`Δ_preᵀ η_X Δ_pre = η_BG` with `η_X` read off `c3X`; at the paper's values the premise is proved
(`DeltaPre_isometry`).
Cite: none in the text for this step; the quantisation formalism is Givental's, MR1901075.
FLAG: no numbered statement; the paper uses it without citation. -/
def H5_nat (D : ClassData G C) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (M : Model.{u} C I F⟦X⟧)
    (c3X : C → C → C → F) (s : ℕ → ℚ) (es0 : Fˣ) : Prop :=
  (DeltaPre D es0)ᵀ * gramOf D c3X * DeltaPre D es0 = gramBG D ν →
    ∀ q, IsZ0Exp D f q →
      M.chg (DeltaPre D es0) (M.act (tsengOp D φ ν f s es0 q) M.ZBG) =
        M.act (DeltaPre D es0 * tsengOp D φ ν f s es0 q * DeltaPreInv D es0)
          (M.chg (DeltaPre D es0) M.ZBG)

/-- **(H6) Jarvis-Kimura** [S5b, S5e].
Plain words: the potential of `BG` is the trivial theory of its orthonormal idempotent frame
`e_b = ∑_c χ_b(γ_c⁻¹) 1_c`, with norms `|G|/dim b`.
Lean: `Z_BG = triv (eBG D χ ν) (normBG χ)`.
Cite: MR1950944 Cor 3.2, Props 4.1-4.3.
FLAG: none. -/
def H6_jk (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (M : Model.{u} C I F⟦X⟧) : Prop :=
  M.ZBG = M.triv (eBG D χ ν) (normBG χ)

/-- **(H7) The dilaton step** [S5c-S5e].
Plain words: Tseng's identification carries the trivial theory of `BG` (frame `e_b`, norms
`|G|/dim b`) to the trivial theory of the frame `Δ_pre e_b` with norms `n_b`; at `e^{s₀} = ν⁻¹` the
norms are `n_b = ν|G|/dim b`. This is the homogeneity of the correlators of `BG`: `Z_BG` is
re-expanded at `-ν⁻¹ z 1₀` through the dilaton equation.
Lean: `chg (Δ_pre) (triv (eBG D χ ν) (normBG χ)) = triv (Δ_pre e_b) n`; `Hyps` uses it at
`e^{s₀} = ν⁻¹` and `n = normX χ ν`.
Cite: MR2578300 §2.5.7 with Lemma 3.2.1, (3.2.1.1), §3.2; the frame bookkeeping of MR1950944
Props 4.2-4.3.
FLAG: this use is NOT stated by Tseng (CITATIONS 1(e)); the text now says so explicitly (the expansion
of `Z_BG` at `-ν⁻¹ z 1₀` is "a step not stated in" MR2578300). -/
def H7_dil (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (M : Model.{u} C I F⟦X⟧) (es0 : Fˣ)
    (n : I → F⟦X⟧) : Prop :=
  M.chg (DeltaPre D es0) (M.triv (eBG D χ ν) (normBG χ)) =
    M.triv (fun b => DeltaPre D es0 *ᵥ eBG D χ ν b) n

/-- **(H8) Descendant = ancestor at `τ = 0`** [S6a].
Plain words: at `τ = 0` the descendant and the ancestor potentials of `X` agree. Argued in the text:
every stable map to `X` has degree `0`, so its coarse marked domain is stable and the descendant classes
`ψ_i` are pulled back from `M̄_{g,n}`, as the ancestor classes are; `S_0 = 1`, no Novikov variables.
Lean: `Z_X^desc = Z_X^anc`.
Cite: none for this step (the text argues it); the descendant and ancestor potentials are those of
MR1866444, MR1901075.
FLAG: argued in the text without a citation; not formalised. -/
def H8_da (M : Model.{u} C I F⟦X⟧) : Prop := M.ZXd = M.ZXa

/-- **The premise of (H9) and (H10)** [S2e-S2i]: `(f̃_b)` with norms `ν|G|/dim b` is the normalised
idempotent frame of the Frobenius algebra of `X` at OP whose three-point function is `c3X`. It is not a
hypothesis of `hgcalOP`: (H2) and `ftil_isNormIdemFrame` prove it; it pins the norms
(`normX_unique`). -/
def FrameX (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (c3X : C → C → C → F) : Prop :=
  IsNormIdemFrame D c3X (ftil D χ (nuA ν)) (normX χ ν)

/-- **(H9) Givental-Teleman (M2)** [S6b].
Plain words: Teleman's classification over `ℂ(ν)`, applied to `X`. GIVEN `FrameX` (that `(f̃_b)` with
norms `ν|G|/dim b` is the normalised idempotent frame of the algebra of `X` at OP), the ancestor
potential at OP is `T̂` applied to the trivial theory of that frame, with `T` an R-matrix for `η_X`
(`T(0) = 1`, `T(-z)ᵀ η T(z) = η`, `IsRMat`).
Lean: `FrameX D χ ν c3X → Z_X^anc = act T (ZI M D χ ν) ∧ IsRMat (gramOf D c3X) T`.
Cite: MR1866444, MR1901075; MR2917177 Thm 2, (0.5).
FLAG: M2. -/
def H9_gt (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (M : Model.{u} C I F⟦X⟧)
    (c3X : C → C → C → F) (T : Matrix C C F⟦X⟧) : Prop :=
  FrameX D χ ν c3X → M.ZXa = M.act T (ZI M D χ ν) ∧ IsRMat (gramOf D c3X) T

/-- **(H10) Uniqueness of the R-matrix (M2)** [S6c].
Plain words: GIVEN `FrameX`, two R-matrices that produce the same theory from the trivial theory are
equal (a Hodge twist changes genus `≥ 1`).
Lean: `FrameX D χ ν c3X → ∀ T₁ T₂`, both R-matrices for `η_X`, `act T₁ Z_I = act T₂ Z_I → T₁ = T₂`.
Cite: MR2917177 (3.5), Lemma 3.8, Thm 2, over `ℂ(ν)` by (0.5); MR1901075 Prop 6.7(b), §9, Thm 4.1,
Thm 9.1.
FLAG: M2; there is no single numbered statement (CITATIONS 9). -/
def H10_uniq (D : ClassData G C) (χ : I → G → K) (ν : Fˣ) (M : Model.{u} C I F⟦X⟧)
    (c3X : C → C → C → F) : Prop :=
  FrameX D χ ν c3X → ∀ T₁ T₂, IsRMat (gramOf D c3X) T₁ → IsRMat (gramOf D c3X) T₂ →
    M.act T₁ (ZI M D χ ν) = M.act T₂ (ZI M D χ ν) → T₁ = T₂

/-- **(G) The group data**, discharged per group from the certified tables (`groupHyps_2T`,
`groupHyps_2O`, `groupHyps_2I` in `HgCalOPInst.lean`). `χ_V` is a row of the character table
(`chiV_row`), the character of the representation `V`; the instances take the defining representation
`V = ℂ² ⊂ SU(2)`. `ages` is in the trace form (user decision Q3): the ages are those of the representation
whose character is the row `χ_V`; with `age_range` they are determined by that row (`ages_unique`). A wrong
table fails `ages` (`not_groupHyps_fBad`); a wrong table with a `χ_V` cooked to fit it, which is not a
row, fails `chiV_row` (`not_groupHyps_cooked`). At 2T the field forces the row `χ₂` and `f = fQ`
(`groupHyps_2T_f_unique`). At 2O and 2I it also admits the Galois or outer conjugate row (`2'` in both
groups), the character of another embedding of the group in `SU(2)`: that is not an error, and it is not
excluded. -/
structure GroupHyps (D : ClassData G C) (χ : I → G → K) (f : C → ℚ) (ι : K →+* ℂ) (χV : G → K) :
    Prop where
  /-- the `χ_b` are class functions -/
  classFn : ∀ b, IsClassFn (χ b)
  /-- `|G| ≠ 0` in `K` -/
  card_ne : (Fintype.card G : K) ≠ 0
  /-- first orthogonality -/
  firstOrth : FirstOrth χ
  /-- generalised orthogonality -/
  conv : Conv χ
  /-- `dim b = χ_b(1) ≠ 0` -/
  dims_ne : ∀ b, χ b 1 ≠ 0
  /-- as many rows as classes -/
  card_eq : Fintype.card I = Fintype.card C
  /-- `f_0 = 0` -/
  age_one : f (D.classOf 1) = 0
  /-- `f_c ≠ 0` off the identity class -/
  age_pos : ∀ c, c ≠ D.classOf 1 → f c ≠ 0
  /-- `0 ≤ f_c ≤ 1/2`: the smaller member of the pair `(f_c, 1 - f_c)` (lem:hgages) -/
  age_range : ∀ c, 0 ≤ f c ∧ f c ≤ 1 / 2
  /-- `f_{c̄} = f_c` -/
  age_inv : ∀ c, f (D.invClass c) = f c
  /-- `χ_V` is a row of the character table (the character of the representation `V`; the instances
  take the defining representation `V = ℂ² ⊂ SU(2)`) -/
  chiV_row : ∃ b₀, χV = χ b₀
  /-- the ages are those of the representation `V` whose character is the row `χ_V` (`chiV_row`):
  `ι(χ_V(γ_c)) = 2 cos(2π f_c)` (`ι` an embedding of the character field); for `V` in `SU(2)` (rank 2,
  determinant 1) this says that the eigenvalues of `γ_c` on `V` are `exp(± 2πi f_c)` -/
  ages : ∀ c, ι (χV (D.rep c)) = ((2 * Real.cos (2 * Real.pi * (f c : ℝ)) : ℝ) : ℂ)

/-- the earlier form of the age condition: `f_c ∉ {0, 1}` off the identity class (from `age_pos` and
`age_range`) -/
theorem GroupHyps.hf01 {D : ClassData G C} {χ : I → G → K} {f : C → ℚ} {ι : K →+* ℂ}
    {χV : G → K} (h : GroupHyps D χ f ι χV) : ∀ c, c ≠ D.classOf 1 → f c ≠ 0 ∧ f c ≠ 1 :=
  fun c hc => ⟨h.age_pos c hc, fun h1 => by
    have := (h.age_range c).2
    rw [h1] at this
    norm_num at this⟩

/-- **All the named hypotheses** at the paper's values: Tseng's `s_k` for `e^{-1}` (`sEuInv`),
`e^{s₀} = ν⁻¹`, the norm `ν|G|/dim b` in (H7). Nine fields, each exactly one named `Prop` (there is no
(H4)). `R_X|_OP` is `calR D χ ν T` (a definition, not a field). -/
structure Hyps (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (M : Model.{u} C I F⟦X⟧) (c3X : C → C → C → F) (T : Matrix C C F⟦X⟧) : Prop where
  /-- (H1) virtual localisation -/
  loc : H1_loc M
  /-- (H2) the obstruction-bundle count -/
  ob : H2_ob D ν c3X
  /-- (H3) Tseng's theorem at `s = sEuInv`, `e^{s₀} = ν⁻¹`, Tseng's values for `e⁻¹` (MR2578300 §6.2,
  proof of Prop. 6.2.1) -/
  tseng : H3_tseng D φ ν f M sEuInv ν⁻¹
  /-- (H5) naturality of quantisation -/
  natural : H5_nat D φ ν f M c3X sEuInv ν⁻¹
  /-- (H6) Jarvis-Kimura -/
  jk : H6_jk D χ ν M
  /-- (H7) the dilaton step at `e^{s₀} = ν⁻¹`, norm `ν|G|/dim b` (FLAG: not stated by Tseng) -/
  dil : H7_dil D χ ν M ν⁻¹ (normX χ ν)
  /-- (H8) descendant = ancestor at `τ = 0` (FLAG: argued in the text without a citation; not
  formalised) -/
  descAnc : H8_da M
  /-- (H9) Givental-Teleman (M2) -/
  gt : H9_gt D χ ν M c3X T
  /-- (H10) uniqueness of the R-matrix (M2) -/
  uniq : H10_uniq D χ ν M c3X

/-! ## P-lemmas -/

section P

variable (D : ClassData G C)

/-- (P, S2c-S2e) `N_{ae1} = |a|` if `e = ā`, else `0` -/
theorem tripleCount_one (a e : C) :
    tripleCount D a e (D.classOf 1) = if IsConj (D.rep e) (D.rep a)⁻¹ then D.classSize a else 0 := by
  have h1 : ∀ x : G, IsConj x (D.rep (D.classOf 1)) ↔ x = 1 := fun x => by
    rw [← D.classOf_eq_iff, D.classOf_eq_classOf_iff, isConj_one_left]
  simp only [tripleCount, h1, inv_eq_one]
  split_ifs with h
  · rw [ClassData.classSize]
    refine Finset.card_bij' (fun p _ => p.1) (fun g _ => (g, g⁻¹)) ?_ ?_ ?_ ?_
    · intro p hp
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hp ⊢
      exact hp.1
    · intro g hg
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hg ⊢
      exact ⟨hg, (isConj_inv_of_isConj hg).trans h.symm, mul_inv_cancel g⟩
    · intro p hp
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hp
      ext
      · rfl
      · exact (eq_inv_of_mul_eq_one_right hp.2.2).symm
    · intro g _; rfl
  · rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    rintro ⟨x, y⟩ - ⟨hx, hy, hxy⟩
    apply h
    have hy' : IsConj x⁻¹ (D.rep e) := by rwa [← eq_inv_of_mul_eq_one_right hxy]
    exact hy'.symm.trans (isConj_inv_of_isConj hx)

/-- (P) under (H2) the pairing of `X` at OP is the library's `η_X = θ/ν²` -/
theorem gramOf_c3Class (ν : Fˣ) : gramOf D (c3Class D ν) = gramBar K D ν := by
  ext a e
  simp only [gramOf, gramBar, c3Class, Matrix.of_apply, tripleCount_one, theta_classSum_mul,
    nuA_inv_coe, PowerSeries.algebraMap_apply]
  rw [← map_pow, ← map_mul]
  congr 1
  split_ifs <;> simp [map_div₀]

theorem etaBar_eq_dot (ν : Fˣ) (x y : C → F⟦X⟧) :
    etaBar K D (nuA ν) x y = x ⬝ᵥ (gramBar K D ν *ᵥ y) := by
  simp only [etaBar, dotProduct, mulVec, gramBar, Matrix.of_apply, Finset.mul_sum]
  refine Finset.sum_congr rfl fun a _ => Finset.sum_congr rfl fun e _ => ?_
  ring

/-- (P) `Ψ` computed with `η_X = θ/ν²` is the library's `Psi` -/
theorem PsiG_gramBar (χ : I → G → K) (ν : Fˣ) :
    PsiG D χ ν (gramBar K D ν) = Psi D χ (nuA ν) (paperAge D) := by
  ext c b
  rw [PsiG, Psi, Matrix.of_apply, Matrix.of_apply, etaBar_eq_dot]

/-- (P) the three-point function with `1̄_1` inserted is the pairing (fundamental class axiom) -/
theorem tri_one (c3 : C → C → C → F) (x y : C → F⟦X⟧) :
    tri c3 x y (D.classOf 1) = x ⬝ᵥ (gramOf D c3 *ᵥ y) := by
  simp only [tri, dotProduct, mulVec, gramOf, Matrix.of_apply, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  ring

/-- (P, frame) `∑_{i,j} χ_a(γ_i⁻¹) χ_b(γ_j⁻¹) N_{ijk} = δ_ab (|G|/χ_b(1)) |k| χ_b(γ_k)`: the double sum
over classes is a sum over pairs `(g₁, g₂)` with `(g₁g₂)⁻¹ ∈ k`; reindex `g = g₁g₂`; generalised
orthogonality (`Conv`) -/
theorem sum_tripleCount {χ : I → G → K} (hχ : ∀ b, IsClassFn (χ b)) (hconv : Conv χ)
    (hd : ∀ b, χ b 1 ≠ 0) (a b : I) (k : C) :
    ∑ i, ∑ j, χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ * (tripleCount D i j k : K) =
      if a = b then (Fintype.card G : K) / χ b 1 * ((D.classSize k : K) * χ b (D.rep k)) else 0 := by
  have e1 : ∀ i j, (tripleCount D i j k : K) = ∑ p : G × G,
      if IsConj p.1 (D.rep i) ∧ IsConj p.2 (D.rep j) ∧ IsConj (p.1 * p.2)⁻¹ (D.rep k)
        then 1 else 0 :=
    fun i j => Finset.natCast_card_filter _ _
  have e2 : ∀ p : G × G, ∑ i, ∑ j, χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ *
      (if IsConj p.1 (D.rep i) ∧ IsConj p.2 (D.rep j) ∧ IsConj (p.1 * p.2)⁻¹ (D.rep k)
        then (1 : K) else 0) =
      if IsConj (p.1 * p.2)⁻¹ (D.rep k) then χ a p.1⁻¹ * χ b p.2⁻¹ else 0 := by
    intro p
    have hi : ∀ i, IsConj p.1 (D.rep i) ↔ D.classOf p.1 = i := fun i => D.classOf_eq_iff.symm
    have hj : ∀ j, IsConj p.2 (D.rep j) ↔ D.classOf p.2 = j := fun j => D.classOf_eq_iff.symm
    have ha : χ a (D.rep (D.classOf p.1))⁻¹ = χ a p.1⁻¹ := ((hχ a).inv.eq_rep D p.1).symm
    have hb : χ b (D.rep (D.classOf p.2))⁻¹ = χ b p.2⁻¹ := ((hχ b).inv.eq_rep D p.2).symm
    simp only [hi, hj, ite_and, mul_ite, mul_one, mul_zero, Finset.sum_ite_irrel,
      Finset.sum_const_zero, Finset.sum_ite_eq, Finset.mem_univ, ite_true, ha, hb]
  have step1 : ∑ i, ∑ j, χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ * (tripleCount D i j k : K) =
      ∑ p : G × G, if IsConj (p.1 * p.2)⁻¹ (D.rep k) then χ a p.1⁻¹ * χ b p.2⁻¹ else 0 := by
    simp only [e1, Finset.mul_sum]
    conv_lhs => arg 2; ext i; rw [Finset.sum_comm]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun p _ => e2 p
  have step2 : ∀ g₁ : G, ∑ g₂ : G,
      (if IsConj (g₁ * g₂)⁻¹ (D.rep k) then χ a g₁⁻¹ * χ b g₂⁻¹ else 0) =
      ∑ g : G, (if IsConj g⁻¹ (D.rep k) then χ a g₁⁻¹ * χ b (g⁻¹ * g₁) else 0) := by
    intro g₁
    exact Fintype.sum_equiv (Equiv.mulLeft g₁)
      (fun g₂ => if IsConj (g₁ * g₂)⁻¹ (D.rep k) then χ a g₁⁻¹ * χ b g₂⁻¹ else 0)
      (fun g => if IsConj g⁻¹ (D.rep k) then χ a g₁⁻¹ * χ b (g⁻¹ * g₁) else 0)
      (fun g₂ => by simp only [Equiv.coe_mulLeft, _root_.mul_inv_rev, inv_mul_cancel_right])
  have hcd : ConvDiv χ := (conv_iff_convDiv hd).mp hconv
  have hsum : ∑ g : G, (if IsConj g⁻¹ (D.rep k) then χ b g⁻¹ else 0) =
      (D.classSize k : K) * χ b (D.rep k) := by
    have e4 : ∑ g : G, (if IsConj g⁻¹ (D.rep k) then χ b g⁻¹ else 0) =
        ∑ x : G, (if IsConj x (D.rep k) then χ b x else 0) :=
      Fintype.sum_equiv (Equiv.inv G) (fun g => if IsConj g⁻¹ (D.rep k) then χ b g⁻¹ else 0)
        (fun x => if IsConj x (D.rep k) then χ b x else 0) (fun g => by simp)
    have e3 : ∀ x : G, (if IsConj x (D.rep k) then χ b x else 0) =
        (if IsConj x (D.rep k) then (1 : K) else 0) * χ b (D.rep k) := by
      intro x
      split_ifs with h
      · rw [one_mul]; exact (hχ b).eq_of_isConj h
      · rw [zero_mul]
    rw [e4, Finset.sum_congr rfl fun x _ => e3 x, ← Finset.sum_mul, Finset.sum_boole]
    rfl
  calc ∑ i, ∑ j, χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ * (tripleCount D i j k : K)
      = ∑ p : G × G, (if IsConj (p.1 * p.2)⁻¹ (D.rep k) then χ a p.1⁻¹ * χ b p.2⁻¹ else 0) :=
        step1
    _ = ∑ g₁ : G, ∑ g : G, (if IsConj g⁻¹ (D.rep k) then χ a g₁⁻¹ * χ b (g⁻¹ * g₁) else 0) := by
        rw [Fintype.sum_prod_type]
        exact Finset.sum_congr rfl fun g₁ _ => step2 g₁
    _ = ∑ g : G, (if IsConj g⁻¹ (D.rep k) then ∑ g₁ : G, χ a g₁⁻¹ * χ b (g⁻¹ * g₁) else 0) := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun g _ => by rw [Finset.sum_ite_irrel, Finset.sum_const_zero]
    _ = ∑ g : G, (if IsConj g⁻¹ (D.rep k) then
          (if a = b then (Fintype.card G : K) / χ b 1 * χ b g⁻¹ else 0) else 0) :=
        Finset.sum_congr rfl fun g _ => by rw [hcd a b g]
    _ = if a = b then (Fintype.card G : K) / χ b 1 * ((D.classSize k : K) * χ b (D.rep k))
          else 0 := by
        by_cases hab : a = b
        · simp only [ite_eq_left hab]
          rw [← hsum, Finset.mul_sum]
          exact Finset.sum_congr rfl fun g _ => by rw [mul_ite, mul_zero]
        · simp only [ite_eq_right hab, ite_self, Finset.sum_const_zero]

/-- **(P, S2e-S2i) the frame of `X`'s algebra**: under (H2), `(f̃_b)` with norms `ν|G|/dim b` is an
orthonormal frame of normalised idempotents of the algebra with three-point function `ν⁻² N/|G|`
(`f̃_a ⋆ f̃_b = δ_ab (ν|G|/dim b) f̃_b`) -/
theorem ftil_isNormIdemFrame {χ : I → G → K} (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hconv : Conv χ) (hd : ∀ b, χ b 1 ≠ 0)
    (ν : Fˣ) : IsNormIdemFrame D (c3Class D ν) (ftil D χ (nuA ν)) (normX χ ν) := by
  have hcν := C_mul_C_inv ν
  refine ⟨fun a b => ?_, fun a b k => ?_⟩
  · rw [tri_one, gramOf_c3Class (K := K), ← etaBar_eq_dot, etaBar_ftil hχ hG h1]
  · have hterm : ∀ i j, ftil D χ (nuA ν) a i * ftil D χ (nuA ν) b j *
        PowerSeries.C (c3Class D ν i j k) = algebraMap K F⟦X⟧ ((Fintype.card G : K)⁻¹ *
          (χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ * (tripleCount D i j k : K))) := by
      intro i j
      have hc3 : PowerSeries.C (c3Class D ν i j k) = PowerSeries.C ((ν⁻¹ : Fˣ) : F) ^ 2 *
          algebraMap K F⟦X⟧ ((tripleCount D i j k : K) / (Fintype.card G : K)) := by
        rw [c3Class, PowerSeries.algebraMap_apply, map_div₀, map_natCast, map_natCast, map_mul,
          map_pow]
      have hK : (Fintype.card G : K)⁻¹ * (χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ *
          (tripleCount D i j k : K)) = χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ *
          ((tripleCount D i j k : K) / (Fintype.card G : K)) := by ring
      rw [hK, map_mul, map_mul, hc3]
      simp only [ftil, nuA_coe]
      linear_combination (algebraMap K F⟦X⟧ (χ a (D.rep i)⁻¹) * algebraMap K F⟦X⟧ (χ b (D.rep j)⁻¹) *
        algebraMap K F⟦X⟧ ((tripleCount D i j k : K) / (Fintype.card G : K)) *
        (PowerSeries.C (ν : F) * PowerSeries.C ((ν⁻¹ : Fˣ) : F) + 1)) * hcν
    have hL : tri (c3Class D ν) (ftil D χ (nuA ν) a) (ftil D χ (nuA ν) b) k =
        algebraMap K F⟦X⟧ ((Fintype.card G : K)⁻¹ *
          ∑ i, ∑ j, χ a (D.rep i)⁻¹ * χ b (D.rep j)⁻¹ * (tripleCount D i j k : K)) := by
      simp only [tri, hterm, Finset.mul_sum, map_sum]
    have hR : tri (c3Class D ν) (Pi.single k 1) (ftil D χ (nuA ν) b) (D.classOf 1) =
        PowerSeries.C ((ν⁻¹ : Fˣ) : F) *
          (algebraMap K F⟦X⟧ ((D.classSize k : K) / (Fintype.card G : K)) *
            algebraMap K F⟦X⟧ (χ b (D.rep k))) := by
      rw [tri_one, gramOf_c3Class (K := K), ← etaBar_eq_dot, etaBar_eq]
      simp only [Pi.single_apply, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq', Finset.mem_univ,
        ite_true]
      simp only [ftil, (hχ b).apply_inv_rep_invClass D k, nuA_coe, nuA_inv_coe]
      linear_combination (algebraMap K F⟦X⟧ (χ b (D.rep k)) *
        algebraMap K F⟦X⟧ ((D.classSize k : K) / (Fintype.card G : K)) *
        PowerSeries.C ((ν⁻¹ : Fˣ) : F)) * hcν
    rw [hL, sum_tripleCount D hχ hconv hd]
    by_cases hab : a = b
    · rw [ite_eq_left hab, ite_eq_left hab, hR, normX, normBG]
      have hK : (Fintype.card G : K)⁻¹ * ((Fintype.card G : K) / χ b 1 *
          ((D.classSize k : K) * χ b (D.rep k))) = (Fintype.card G : K) / χ b 1 *
          ((D.classSize k : K) / (Fintype.card G : K) * χ b (D.rep k)) := by
        field_simp
      rw [hK, map_mul, map_mul]
      linear_combination (-(algebraMap K F⟦X⟧ ((Fintype.card G : K) / χ b 1) *
        (algebraMap K F⟦X⟧ ((D.classSize k : K) / (Fintype.card G : K)) *
          algebraMap K F⟦X⟧ (χ b (D.rep k))))) * hcν
    · rw [ite_eq_right hab, ite_eq_right hab, mul_zero, map_zero]

variable {D} {χ : I → G → K}

/-- (P, S2h) the frame has the left inverse `frameInv` (first orthogonality) -/
theorem frameInv_mul_frameMat (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (ν : Fˣ) : frameInv D χ ν * frameMat D χ ν = 1 := by
  have hν : PowerSeries.C ((ν⁻¹ : Fˣ) : F) * PowerSeries.C (ν : F) = 1 := C_inv_mul_C ν
  ext b b'
  have h := congrFun (congrFun (Xbar_mul_Ybar (D := D) hχ hG h1) b') b
  rw [Matrix.mul_apply] at h
  rw [Matrix.mul_apply]
  have e : ∀ c, frameInv D χ ν b c * frameMat D χ ν c b' =
      algebraMap K F⟦X⟧ (Xbar D χ b' c * Ybar D χ c b) := by
    intro c
    simp only [frameInv, frameMat, ftil, Matrix.of_apply, nuA_coe, Xbar_apply, map_mul]
    linear_combination (algebraMap K F⟦X⟧ (Ybar D χ c b) *
      algebraMap K F⟦X⟧ (χ b' (D.rep c)⁻¹)) * hν
  rw [Finset.sum_congr rfl fun c _ => e c, ← map_sum, h]
  simp only [Matrix.one_apply]
  by_cases hbb : b = b'
  · subst hbb; simp
  · rw [ite_eq_right (Ne.symm hbb), ite_eq_right hbb, map_zero]

/-- (P) and the right inverse (second orthogonality, `#I = #C`) -/
theorem frameMat_mul_frameInv (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) :
    frameMat D χ ν * frameInv D χ ν = 1 := by
  have hν : PowerSeries.C ((ν⁻¹ : Fˣ) : F) * PowerSeries.C (ν : F) = 1 := C_inv_mul_C ν
  ext c c'
  have h := congrFun (congrFun (Ybar_mul_Xbar (D := D) hχ hG h1 hn) c') c
  rw [Matrix.mul_apply] at h
  rw [Matrix.mul_apply]
  have e : ∀ b, frameMat D χ ν c b * frameInv D χ ν b c' =
      algebraMap K F⟦X⟧ (Ybar D χ c' b * Xbar D χ b c) := by
    intro b
    simp only [frameInv, frameMat, ftil, Matrix.of_apply, nuA_coe, Xbar_apply, map_mul]
    linear_combination (algebraMap K F⟦X⟧ (χ b (D.rep c)⁻¹) *
      algebraMap K F⟦X⟧ (Ybar D χ c' b)) * hν
  rw [Finset.sum_congr rfl fun b _ => e b, ← map_sum, h]
  simp only [Matrix.one_apply]
  by_cases hcc : c = c'
  · subst hcc; simp
  · rw [ite_eq_right (Ne.symm hcc), ite_eq_right hcc, map_zero]

theorem frameMat_mul_frameInv_assoc (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) (Z : Matrix C C F⟦X⟧) :
    frameMat D χ ν * (frameInv D χ ν * Z) = Z := by
  rw [← Matrix.mul_assoc, frameMat_mul_frameInv hχ hG h1 hn ν, Matrix.one_mul]

/-- (P, S7b) `P_ftil` in matrix form: `diag(d) Φ = Φ R(d)` -/
theorem diag_mul_frameMat (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) (d : C → F⟦X⟧) :
    diagonal d * frameMat D χ ν = frameMat D χ ν * Rop D χ d := by
  ext c b : 1
  have h := congrFun (P_ftil (D := D) hχ hG h1 hn (nuA ν) d b) c
  simp only [Pop, Finset.sum_apply, Pi.smul_apply, smul_eq_mul] at h
  rw [diagonal_mul, Matrix.mul_apply]
  simp only [frameMat, Matrix.of_apply]
  rw [h]
  refine Finset.sum_congr rfl fun a _ => ?_
  ring

/-- (P) `calR T` is the matrix of `T` in the frame: `Φ (calR T) = T Φ` -/
theorem calR_frame (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) (T : Matrix C C F⟦X⟧) :
    frameMat D χ ν * calR D χ ν T = T * frameMat D χ ν := by
  rw [calR, ← Matrix.mul_assoc, ← Matrix.mul_assoc, frameMat_mul_frameInv hχ hG h1 hn ν,
    Matrix.one_mul]

theorem calR_one (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (ν : Fˣ) : calR D χ ν 1 = 1 := by
  rw [calR, Matrix.mul_one, frameInv_mul_frameMat hχ hG h1 ν]

/-- (P, S7b) the matrix of `P = diag(d)` in the frame is the lemma's `R(d)` -/
theorem calR_diagonal (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) (d : C → F⟦X⟧) :
    calR D χ ν (diagonal d) = Rop D χ d := by
  rw [calR, Matrix.mul_assoc, diag_mul_frameMat hχ hG h1 hn ν d, ← Matrix.mul_assoc,
    frameInv_mul_frameMat hχ hG h1 ν, Matrix.one_mul]

/-- `d ↦ R(d)` is injective (the frame is invertible) -/
theorem Rop_injective (hχ : ∀ b, IsClassFn (χ b)) (hG : (Fintype.card G : K) ≠ 0)
    (h1 : FirstOrth χ) (hn : Fintype.card I = Fintype.card C) (ν : Fˣ) {d d' : C → F⟦X⟧}
    (h : Rop D χ d = Rop D χ d') : d = d' := by
  have e : ∀ d : C → F⟦X⟧, diagonal d = frameMat D χ ν * Rop D χ d * frameInv D χ ν := fun d => by
    rw [← diag_mul_frameMat hχ hG h1 hn ν d, Matrix.mul_assoc, frameMat_mul_frameInv hχ hG h1 hn ν,
      Matrix.mul_one]
  have h' : diagonal d = diagonal d' := by rw [e d, e d', h]
  funext c
  simpa using congrFun (congrFun h' c) c

variable (D)

/-- (P, S5b) `Δ_pre e_b = f̃_b` when `e^{s₀} = ν⁻¹` -/
theorem DeltaPre_eBG (χ : I → G → K) (ν : Fˣ) (b : I) :
    DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b = ftil D χ (nuA ν) b := by
  funext c
  rw [DeltaPre, mulVec_diagonal]
  simp only [eBG, ftil, paperAge, inv_inv]
  split_ifs with hc
  · simp
  · simp

theorem DeltaPreInv_mul_DeltaPre (e : Fˣ) : DeltaPreInv D e * DeltaPre D e = 1 := by
  rw [DeltaPreInv, DeltaPre, diagonal_mul_diagonal, ← diagonal_one]
  congr 1; funext c
  split_ifs
  · rw [mul_comm]; exact C_inv_mul_C e
  · ring

/-- (P, S5f) `Δ_pre` commutes with every operator diagonal on the sectors -/
theorem DeltaPre_comm (e : Fˣ) (d : C → F⟦X⟧) :
    DeltaPre D e * diagonal d * DeltaPreInv D e = diagonal d := by
  rw [DeltaPre, DeltaPreInv, diagonal_mul_diagonal, diagonal_mul_diagonal]
  congr 1; funext c
  split_ifs
  · linear_combination d c * C_inv_mul_C e
  · ring

theorem DeltaPre_mul_diagonal_assoc (e : Fˣ) (d : C → F⟦X⟧) (Z : Matrix C C F⟦X⟧) :
    DeltaPre D e * (diagonal d * Z) = diagonal d * (DeltaPre D e * Z) := by
  have hc : DeltaPre D e * diagonal d = diagonal d * DeltaPre D e := by
    rw [DeltaPre, diagonal_mul_diagonal, diagonal_mul_diagonal]
    congr 1; funext c; ring
  rw [← Matrix.mul_assoc, hc, Matrix.mul_assoc]

theorem DeltaPre_mul_EBG (χ : I → G → K) (ν : Fˣ) :
    DeltaPre D ν⁻¹ * (Matrix.of fun c b => eBG D χ ν b c) = frameMat D χ ν := by
  ext c b
  have h := congrFun (DeltaPre_eBG D χ ν b) c
  rw [mulVec, dotProduct] at h
  rw [Matrix.mul_apply, frameMat, Matrix.of_apply, ← h]
  rfl

theorem DeltaPre_mul_EBG_assoc (χ : I → G → K) (ν : Fˣ) (Z : Matrix I C F⟦X⟧) :
    DeltaPre D ν⁻¹ * ((Matrix.of fun c b => eBG D χ ν b c) * Z) = frameMat D χ ν * Z := by
  rw [← Matrix.mul_assoc, DeltaPre_mul_EBG]

theorem ofDeltaPreEBG (χ : I → G → K) (ν : Fˣ) :
    (Matrix.of fun c b => (DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b) c) = frameMat D χ ν := by
  ext c b : 1
  rw [Matrix.of_apply, DeltaPre_eBG, frameMat, Matrix.of_apply]

/-- (P, S5a) `Δ_pre` is an isometry `(H, η_BG) → (H, η_X)` when `e^{s₀} = ν⁻¹` (`η_X` from (H2)) -/
theorem DeltaPre_isometry (ν : Fˣ) :
    (DeltaPre D ν⁻¹)ᵀ * gramOf D (c3Class D ν) * DeltaPre D ν⁻¹ = gramBG D ν := by
  have hcν := C_mul_C_inv ν
  ext a e : 1
  rw [DeltaPre, diagonal_transpose, mul_diagonal, diagonal_mul]
  simp only [gramOf, gramBG, c3Class, Matrix.of_apply, inv_inv]
  by_cases h : IsConj (D.rep e) (D.rep a)⁻¹
  · have hae : e = D.classOf 1 ↔ a = D.classOf 1 := by
      rw [← (D.invClass_eq_iff).mpr h]; exact D.invClass_eq_one_iff a
    by_cases ha : a = D.classOf 1
    · simp only [ite_eq_left ha, ite_eq_left (hae.mpr ha), one_mul]
      rw [map_mul, map_pow]
      linear_combination (PowerSeries.C ((tripleCount D a e (D.classOf 1) : F) /
        (Fintype.card G : F)) * (PowerSeries.C (ν : F) * PowerSeries.C ((ν⁻¹ : Fˣ) : F) + 1)) * hcν
    · have he : ¬ e = D.classOf 1 := fun h' => ha (hae.mp h')
      simp only [ite_eq_right ha, ite_eq_right he, one_mul, mul_one]
  · rw [tripleCount_one D a e, ite_eq_right h]
    simp

/-- (P, the critic's 5.6) `Δ_pre` from the line data: on the sector `c` it is `(e^{s₀})^{-r/2}`, `r` the
number of zero fractions among the lines of `c` (`rk V^(0)`: `2` on the identity sector, `0`
elsewhere), the same `√c(V^(0))` as in Tseng's `Δ` -/
theorem DeltaPre_eq_lines (f : C → ℚ) (hf01 : ∀ c, c ≠ D.classOf 1 → f c ≠ 0 ∧ f c ≠ 1)
    (es0 : Fˣ) :
    DeltaPre D es0 =
      diagonal fun c => PowerSeries.C (((es0⁻¹ ^ ((linesOf D f c).count 0 / 2) : Fˣ)) : F) := by
  unfold DeltaPre
  congr 1; funext c
  unfold linesOf
  split_ifs with hc
  · simp
  · obtain ⟨h0, h1⟩ := hf01 c hc
    have h1' : 1 - f c ≠ 0 := sub_ne_zero.mpr (Ne.symm h1)
    simp [h0, h1']

/-- (P, the critic's 5.11) the sum of the line fractions of a sector is its age -/
theorem sum_linesOf (f : C → ℚ) (c : C) : (linesOf D f c).sum = (paperAge D c : ℚ) := by
  unfold linesOf paperAge
  split_ifs <;> simp

/-- (P, S3c) Tseng's coefficients for `e^{-1}` are those of `log c(L) - s₀ = -log(1 + w)` -/
theorem sEuInv_eq_log (k : ℕ) (hk : 1 ≤ k) :
    (k.factorial : ℚ) * coeff k (-(PowerSeries.log ℚ)) = sEuInv k := by
  obtain ⟨n, rfl⟩ := Nat.exists_eq_add_of_le hk
  rw [map_neg, coeff_log, ite_eq_right (by omega), sEuInv, Algebra.algebraMap_self,
    RingHom.id_apply, add_comm 1 n, Nat.add_sub_cancel, Nat.factorial_succ]
  push_cast
  have hn : ((n : ℚ) + 1) ≠ 0 := by positivity
  field_simp
  ring

theorem tsengLine_pair (f : ℚ) : tsengLine sEuInv f + tsengLine sEuInv (1 - f) = signLog f := by
  ext m
  simp only [tsengLine, signLog, sEuInv, map_add, coeff_mk]
  rcases Nat.eq_zero_or_pos m with h0 | hpos
  · subst h0; simp
  · obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hpos.ne'
    simp only [Nat.succ_ne_zero, ↓reduceIte, Nat.succ_sub_one, Nat.factorial_succ]
    push_cast
    have hf : (n.factorial : ℚ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero n
    field_simp

theorem tsengLine_zero_eq_one (s : ℕ → ℚ) : tsengLine s 0 = tsengLine s 1 := by
  ext k
  simp only [tsengLine, coeff_mk]
  split_ifs with hk
  · rfl
  · rw [bern_one_eq_zero (k + 1) (by omega)]

/-- (P, S3d) the `z⁰` part of Tseng's `Δ` vanishes on every sector -/
theorem s0Exp_linesOf (f : C → ℚ) (hf : ∀ c, c ≠ D.classOf 1 → f c ≠ 0 ∧ f c ≠ 1) (c : C) :
    s0Exp (linesOf D f c) = 0 := by
  unfold linesOf s0Exp
  split_ifs with hc
  · norm_num [bern_one]
  · obtain ⟨h0, h1⟩ := hf c hc
    have h1' : 1 - f c ≠ 0 := sub_ne_zero.mpr (Ne.symm h1)
    simp [h0, h1', bern_one]
    ring

/-- (P) the only integral `z⁰` exponents are `0` -/
theorem isZ0Exp_iff (f : C → ℚ) (hf01 : ∀ c, c ≠ D.classOf 1 → f c ≠ 0 ∧ f c ≠ 1) (q : C → ℤ) :
    IsZ0Exp D f q ↔ q = 0 := by
  constructor
  · intro hq
    funext c
    have h := hq c
    rw [s0Exp_linesOf D f hf01 c] at h
    simpa using h
  · rintro rfl c
    rw [Pi.zero_apply, Int.cast_zero, s0Exp_linesOf D f hf01 c]

theorem sum_tsengLine_linesOf (f : C → ℚ) (hf0 : f (D.classOf 1) = 0) (c : C) :
    ((linesOf D f c).map (tsengLine sEuInv)).sum = -closedLog (f c) := by
  unfold linesOf
  split_ifs with hc
  · rw [hc, hf0]
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    have h := (tsengLine_pair 0).trans (signLog_eq 0)
    rwa [sub_zero, ← tsengLine_zero_eq_one] at h
  · simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
    exact (tsengLine_pair (f c)).trans (signLog_eq (f c))

/-- (P, S4) Tseng's operator on the eigenlines of `V` is `D_X` -/
theorem tsengDelta_linesOf (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (hf0 : f (D.classOf 1) = 0)
    (c : C) : tsengDelta sEuInv φ ν (linesOf D f c) = dXg φ ν f c := by
  rw [tsengDelta, sum_tsengLine_linesOf D f hf0 c, dXg, Dser]

/-- (P, S3d + S4) Tseng's full operator with the `z⁰` exponent `0` is `diag(D_X)`, for every `e^{s₀}` -/
theorem tsengOp_zero (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (hf0 : f (D.classOf 1) = 0) (es0 : Fˣ) :
    tsengOp D φ ν f sEuInv es0 0 = diagonal (dXg φ ν f) := by
  unfold tsengOp
  congr 1; funext c
  rw [Pi.zero_apply, zpow_zero, Units.val_one, map_one, one_mul, tsengDelta_linesOf D φ ν f hf0 c]

/-- the draft's sign: one line is the library's `lineSeries` -/
theorem tsengLine_sDraft (θ : ℚ) : tsengLine sDraft θ = lineSeries θ := by
  ext m
  simp only [tsengLine, lineSeries, sDraft, coeff_mk]
  rcases Nat.eq_zero_or_pos m with h0 | hpos
  · subst h0; simp
  · obtain ⟨n, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hpos.ne'
    simp only [Nat.succ_ne_zero, ↓reduceIte, Nat.succ_sub_one, Nat.factorial_succ]
    push_cast
    have hf : (n.factorial : ℚ) ≠ 0 := by exact_mod_cast Nat.factorial_ne_zero n
    rw [div_eq_div_iff (by positivity) (by positivity)]
    ring

theorem sum_tsengLine_sDraft_linesOf (f : C → ℚ) (hf0 : f (D.classOf 1) = 0) (c : C) :
    ((linesOf D f c).map (tsengLine sDraft)).sum = closedLog (f c) := by
  have e : tsengLine sDraft = lineSeries := funext tsengLine_sDraft
  rw [e]
  change sectorLog (linesOf D f c) = closedLog (f c)
  unfold linesOf
  split_ifs with hc
  · rw [hc, hf0, sectorLog_zero_zero]
  · exact sectorLog_pair (f c)

/-- with the draft's sign Tseng's operator becomes `Δ = D_X⁻¹` (the series `DeltaSer`) -/
theorem tsengOp_sDraft_zero (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (hf0 : f (D.classOf 1) = 0)
    (es0 : Fˣ) :
    tsengOp D φ ν f sDraft es0 0 = diagonal fun c => zSer φ ν (DeltaSer (f c)) := by
  unfold tsengOp
  congr 1; funext c
  rw [Pi.zero_apply, zpow_zero, Units.val_one, map_one, one_mul, tsengDelta,
    sum_tsengLine_sDraft_linesOf D f hf0 c, DeltaSer]

theorem rescale_expS (r : ℚ) (g : ℚ⟦X⟧) (hg : constantCoeff g = 0) :
    rescale r (expS g) = expS (rescale r g) := by
  rw [expS, expS, rescale_eq_subst r ((exp ℚ).subst g),
    subst_comp_subst_apply (HasSubst.of_constantCoeff_zero' hg) (HasSubst.smul_X' r),
    ← rescale_eq_subst]

theorem rescale_neg_closedLog (f : ℚ) : rescale (-1 : ℚ) (closedLog f) = -closedLog f := by
  ext k
  rw [coeff_rescale, coeff_closedLog, map_neg, coeff_closedLog]
  split_ifs with hk
  · rw [hk.neg_one_pow]; ring
  · simp

/-- (P) `D_X|_c(-w) = Δ_c(w)`: `log D_X` is odd -/
theorem evalNeg_Dser (f : ℚ) : evalNegHom (Dser f) = DeltaSer f := by
  rw [evalNegHom, Dser, DeltaSer,
    rescale_expS _ _ (by rw [map_neg, constantCoeff_closedLog, neg_zero]), map_neg,
    rescale_neg_closedLog, neg_neg]

theorem evalNeg_DeltaSer (f : ℚ) : evalNegHom (DeltaSer f) = Dser f := by
  rw [evalNegHom, DeltaSer, Dser, rescale_expS _ _ (constantCoeff_closedLog f),
    rescale_neg_closedLog]

theorem evalNeg_zSer (φ : ℚ →+* F) (ν : Fˣ) (g : ℚ⟦X⟧) :
    evalNegHom (zSer φ ν g) = zSer φ ν (evalNegHom g) := by
  ext n
  simp only [evalNegHom, zSer, RingHom.comp_apply, coeff_rescale, coeff_map, map_mul, map_pow,
    map_neg, map_one]
  ring

theorem evalNeg_dXg_mul (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (c : C) :
    evalNegHom (dXg φ ν f c) * dXg φ ν f c = 1 := by
  rw [dXg, evalNeg_zSer, evalNeg_Dser, ← map_mul, mul_comm, Dser_mul_DeltaSer, map_one]

theorem constantCoeff_zSer (φ : ℚ →+* F) (ν : Fˣ) (g : ℚ⟦X⟧) :
    constantCoeff (zSer φ ν g) = φ (constantCoeff g) := by
  rw [← coeff_zero_eq_constantCoeff_apply, coeff_zSer, pow_zero, one_mul,
    coeff_zero_eq_constantCoeff_apply]

theorem constantCoeff_dXg (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ) (c : C) :
    constantCoeff (dXg φ ν f c) = 1 := by
  rw [dXg, constantCoeff_zSer, constantCoeff_Dser, map_one]

/-- (P) a diagonal `T` with `T(0) = 1`, `T(-z) T(z) = 1` and `d_{c̄} = d_c` is an R-matrix for `η_X` -/
theorem isRMat_diagonal (ν : Fˣ) (d : C → F⟦X⟧) (h0 : ∀ c, constantCoeff (d c) = 1)
    (hs : ∀ c, evalNegHom (d c) * d c = 1) (hinv : ∀ c, d (D.invClass c) = d c) :
    IsRMat (gramBar K D ν) (diagonal d) := by
  refine ⟨?_, ?_⟩
  · rw [Matrix.diagonal_map (map_zero (PowerSeries.constantCoeff (R := F)))]
    simp only [h0]
    exact diagonal_one
  · rw [Matrix.diagonal_map (map_zero (evalNegHom (A := F))), diagonal_transpose]
    ext a e : 1
    rw [Matrix.mul_diagonal, Matrix.diagonal_mul]
    by_cases h : IsConj (D.rep e) (D.rep a)⁻¹
    · have he : e = D.invClass a := ((D.invClass_eq_iff).mpr h).symm
      have hd : d e = d a := by rw [he, hinv]
      have hm := hs a
      simp only [hd]
      calc evalNegHom (d a) * gramBar K D ν a e * d a
          = gramBar K D ν a e * (evalNegHom (d a) * d a) := by ring
        _ = gramBar K D ν a e := by rw [hm, mul_one]
    · have hW : gramBar K D ν a e = 0 := by
        simp only [gramBar, Matrix.of_apply, theta_classSum_mul, h, ↓reduceIte, map_zero, mul_zero]
      simp only [hW, mul_zero, zero_mul]

/-- (P, the paper's implicit step) `P = diag(D_X)` is an R-matrix for `η_X` (needs `f_{c̄} = f_c`) -/
theorem isRMat_diag_dXg (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (hfinv : ∀ c, f (D.invClass c) = f c) :
    IsRMat (gramBar K D ν) (diagonal (dXg φ ν f)) :=
  isRMat_diagonal D ν _ (constantCoeff_dXg φ ν f) (evalNeg_dXg_mul φ ν f)
    (fun c => by simp only [dXg, hfinv])

/-- the identity is an R-matrix for any pairing -/
theorem isRMat_one (gr : Matrix C C F⟦X⟧) : IsRMat gr 1 := by
  refine ⟨Matrix.map_one _ (map_zero _) (map_one _), ?_⟩
  rw [Matrix.map_one _ (map_zero _) (map_one _), transpose_one, Matrix.one_mul, Matrix.mul_one]

end P

/-! ## The conclusion theorem (any finite `G`) -/

/-- **lem:hgcalOP with explicit hypotheses.** (G) as `GroupHyps`; (H1)-(H10) in the order of the proof.
Conclusion: `R_X|_OP = calR T` is the lemma's formula `R(D_X)`, and eq:hgDX with `Ψ` computed from the
pairing of `X`. -/
theorem hgcalOP (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV)
    (M : Model.{u} C I F⟦X⟧) (c3X : C → C → C → F) (T : Matrix C C F⟦X⟧)
    (hLoc : H1_loc M) (hOb : H2_ob D ν c3X) (hTseng : H3_tseng D φ ν f M sEuInv ν⁻¹)
    (hNat : H5_nat D φ ν f M c3X sEuInv ν⁻¹) (hJK : H6_jk D χ ν M)
    (hDil : H7_dil D χ ν M ν⁻¹ (normX χ ν)) (hDA : H8_da M) (hGT : H9_gt D χ ν M c3X T)
    (hUniq : H10_uniq D χ ν M c3X) :
    calR D χ ν T = Rop D χ (dXg φ ν f) ∧
      ∀ c b, (PsiG D χ ν (gramOf D c3X) * calR D χ ν T) c b =
        (if c = D.classOf 1 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dXg φ ν f c *
          algebraMap K F⟦X⟧ (χ b (D.rep c) / (Nat.card (Subgroup.centralizer {D.rep c}) : K)) := by
  have hf01 := hgrp.hf01
  obtain ⟨hχ, hG, h1, hconv, hd, hn, hf0, -, -, hfinv, -, -⟩ := hgrp
  unfold H1_loc at hLoc
  unfold H2_ob at hOb
  unfold H3_tseng at hTseng
  unfold H5_nat at hNat
  unfold H6_jk at hJK
  unfold H7_dil at hDil
  unfold H8_da at hDA
  unfold H9_gt at hGT
  unfold H10_uniq at hUniq
  subst hOb
  -- (H2) and the P-lemma: `(f̃, ν|G|/dim b)` is the frame of `X`'s algebra
  have hframe : FrameX D χ ν (c3Class D ν) := ftil_isNormIdemFrame D hχ hG h1 hconv hd ν
  obtain ⟨hGT', hGTR⟩ := hGT hframe
  have hU := hUniq hframe
  have hq : IsZ0Exp D f 0 := (isZ0Exp_iff D f hf01 0).mpr rfl
  have hΔ : tsengOp D φ ν f sEuInv ν⁻¹ 0 = diagonal (dXg φ ν f) := tsengOp_zero D φ ν f hf0 ν⁻¹
  have hfr : (fun b => DeltaPre D ν⁻¹ *ᵥ eBG D χ ν b) = ftil D χ (nuA ν) :=
    funext (DeltaPre_eBG D χ ν)
  -- KEY 1: `Z_X = P̂ Z_I`
  have key1 : M.ZXd = M.act (diagonal (dXg φ ν f)) (ZI M D χ ν) := by
    rw [hLoc, hTseng 0 hq, hNat (DeltaPre_isometry D ν) 0 hq, hΔ, DeltaPre_comm, hJK, hDil, hfr]
    rfl
  -- KEY 2 with KEY 1
  have key2 : M.act T (ZI M D χ ν) = M.act (diagonal (dXg φ ν f)) (ZI M D χ ν) := by
    rw [← hGT', ← hDA, key1]
  rw [gramOf_c3Class (K := K) D ν] at hGTR hU ⊢
  -- uniqueness: `T = P`
  have hT : T = diagonal (dXg φ ν f) := hU _ _ hGTR (isRMat_diag_dXg D φ ν f hfinv) key2
  have hRR : calR D χ ν T = Rop D χ (dXg φ ν f) := by rw [hT, calR_diagonal hχ hG h1 hn ν]
  have hinv : ∀ c, dXg φ ν f (D.invClass c) = dXg φ ν f c := fun c => by simp only [dXg, hfinv]
  refine ⟨hRR, fun c b => ?_⟩
  rw [PsiG_gramBar, hRR]
  have h := hgDX_paper (D := D) hχ hG h1 hn (nuA ν) (dXg φ ν f) hinv c b
  rwa [nuA_inv_coe] at h

/-- the same with the hypotheses bundled -/
theorem hgcalOP_of_hyps (D : ClassData G C) (χ : I → G → K) (φ : ℚ →+* F) (ν : Fˣ) (f : C → ℚ)
    (ι : K →+* ℂ) (χV : G → K) (hgrp : GroupHyps D χ f ι χV)
    (M : Model.{u} C I F⟦X⟧) (c3X : C → C → C → F) (T : Matrix C C F⟦X⟧)
    (h : Hyps D χ φ ν f M c3X T) :
    calR D χ ν T = Rop D χ (dXg φ ν f) ∧
      ∀ c b, (PsiG D χ ν (gramOf D c3X) * calR D χ ν T) c b =
        (if c = D.classOf 1 then PowerSeries.C ((ν⁻¹ : Fˣ) : F) else 1) * dXg φ ν f c *
          algebraMap K F⟦X⟧ (χ b (D.rep c) / (Nat.card (Subgroup.centralizer {D.rep c}) : K)) :=
  hgcalOP D χ φ ν f ι χV hgrp M c3X T h.loc h.ob h.tseng h.natural h.jk h.dil h.descAnc h.gt h.uniq

/-! ## The options of Q6 (decided 14 Nov 2026): the ages and the norms are determined -/

/-- (Q6 (i)) **The ages are determined by `V`**: two age tables in `[0, 1/2]` that satisfy the trace
form of `GroupHyps.ages` for the same `D`, `ι`, `χ_V` are equal (`cos` is injective on `[0, π]`) -/
theorem ages_unique {D : ClassData G C} {ι : K →+* ℂ} {χV : G → K} {f f' : C → ℚ}
    (hf : ∀ c, 0 ≤ f c ∧ f c ≤ 1 / 2) (hf' : ∀ c, 0 ≤ f' c ∧ f' c ≤ 1 / 2)
    (ha : ∀ c, ι (χV (D.rep c)) = ((2 * Real.cos (2 * Real.pi * (f c : ℝ)) : ℝ) : ℂ))
    (ha' : ∀ c, ι (χV (D.rep c)) = ((2 * Real.cos (2 * Real.pi * (f' c : ℝ)) : ℝ) : ℂ)) :
    f' = f := by
  have hmem : ∀ x : ℚ, 0 ≤ x ∧ x ≤ 1 / 2 → 2 * Real.pi * (x : ℝ) ∈ Set.Icc 0 Real.pi := by
    rintro x ⟨h0, h1⟩
    have h0' : (0 : ℝ) ≤ (x : ℝ) := Rat.cast_nonneg.mpr h0
    have h1' : (x : ℝ) ≤ ((1 / 2 : ℚ) : ℝ) := Rat.cast_le.mpr h1
    refine ⟨mul_nonneg (by positivity) h0', ?_⟩
    calc 2 * Real.pi * (x : ℝ) ≤ 2 * Real.pi * ((1 / 2 : ℚ) : ℝ) :=
          mul_le_mul_of_nonneg_left h1' (by positivity)
      _ = Real.pi := by push_cast; ring
  funext c
  have h2 : 2 * Real.cos (2 * Real.pi * (f' c : ℝ)) = 2 * Real.cos (2 * Real.pi * (f c : ℝ)) :=
    Complex.ofReal_injective ((ha' c).symm.trans (ha c))
  have hcos : Real.cos (2 * Real.pi * (f' c : ℝ)) = Real.cos (2 * Real.pi * (f c : ℝ)) :=
    mul_left_cancel₀ two_ne_zero h2
  have h3 := Real.injOn_cos (hmem _ (hf' c)) (hmem _ (hf c)) hcos
  have hpi : (2 * Real.pi) ≠ 0 := by positivity
  exact Rat.cast_injective (mul_left_cancel₀ hpi h3)

/-- (Q6 (i)) under `GroupHyps`: any age table `f'` with the range `[0, 1/2]` and the trace form of
`ages` (for the same `D`, `ι`, `χ_V`) is the table `f` of the group data -/
theorem GroupHyps.ages_unique {D : ClassData G C} {χ : I → G → K} {f : C → ℚ} {ι : K →+* ℂ}
    {χV : G → K} (h : GroupHyps D χ f ι χV) {f' : C → ℚ} (hr : ∀ c, 0 ≤ f' c ∧ f' c ≤ 1 / 2)
    (ha : ∀ c, ι (χV (D.rep c)) = ((2 * Real.cos (2 * Real.pi * (f' c : ℝ)) : ℝ) : ℂ)) : f' = f :=
  TypeECRC.ages_unique h.age_range hr h.ages ha

/-- the norms of a normalised idempotent frame satisfy `n_b · η(1̄_1, ψ_b) = 1` (orthonormality and the
product clause at `a = b`, `k = 1`) -/
theorem IsNormIdemFrame.norm_mul_eta {D : ClassData G C} {c3 : C → C → C → F}
    {ψ : I → C → F⟦X⟧} {n : I → F⟦X⟧} (h : IsNormIdemFrame D c3 ψ n) (b : I) :
    n b * tri c3 (Pi.single (D.classOf 1) 1) (ψ b) (D.classOf 1) = 1 := by
  have h1 := h.1 b b
  have h2 := h.2 b b (D.classOf 1)
  rw [ite_eq_left rfl] at h1
  rw [ite_eq_left rfl] at h2
  exact h2.symm.trans h1

/-- the norms of a normalised idempotent frame are determined by the frame and the three-point
function -/
theorem IsNormIdemFrame.norm_unique {D : ClassData G C} {c3 : C → C → C → F}
    {ψ : I → C → F⟦X⟧} {n n' : I → F⟦X⟧} (h : IsNormIdemFrame D c3 ψ n)
    (h' : IsNormIdemFrame D c3 ψ n') : n = n' := by
  funext b
  have e := h.norm_mul_eta b
  have e' := h'.norm_mul_eta b
  calc n b = n b * (n' b * tri c3 (Pi.single (D.classOf 1) 1) (ψ b) (D.classOf 1)) := by
        rw [e', mul_one]
    _ = n' b * (n b * tri c3 (Pi.single (D.classOf 1) 1) (ψ b) (D.classOf 1)) := by ring
    _ = n' b := by rw [e, mul_one]

/-- (Q6 (ii)) **`FrameX` pins the norms**: if `(f̃_b)` is, with norms `n`, a normalised idempotent frame
of the algebra with three-point function `c3X`, and `FrameX` holds (the premise of (H9) and (H10)),
then `n_b = ν|G|/dim b` -/
theorem normX_unique {D : ClassData G C} {χ : I → G → K} {ν : Fˣ} {c3X : C → C → C → F}
    (hX : FrameX D χ ν c3X) {n : I → F⟦X⟧} (h : IsNormIdemFrame D c3X (ftil D χ (nuA ν)) n) :
    n = normX χ ν :=
  h.norm_unique hX

/-- (Q6 (ii)) under (H2): the only norms with which `(f̃_b)` is a normalised idempotent frame of
`ν⁻² N/|G|` are `ν|G|/dim b` -/
theorem normX_unique_c3Class (D : ClassData G C) {χ : I → G → K} (hχ : ∀ b, IsClassFn (χ b))
    (hG : (Fintype.card G : K) ≠ 0) (h1 : FirstOrth χ) (hconv : Conv χ) (hd : ∀ b, χ b 1 ≠ 0)
    (ν : Fˣ) {n : I → F⟦X⟧} (h : IsNormIdemFrame D (c3Class D ν) (ftil D χ (nuA ν)) n) :
    n = normX χ ν :=
  normX_unique (ftil_isNormIdemFrame D hχ hG h1 hconv hd ν) h

end General

end TypeECRC
