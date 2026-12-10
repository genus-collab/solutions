module

public import TypeECRC.BT.Link
public import TypeECRC.BT.Ages
public import TypeECRC.HgDX

/-!
# Stage 4 at 2T: eq:hgDX on the 7 classes of 2T

The general identity `TypeECRC.hgDX_paper` instantiated at `G = 2T`, `C = I = Fin 7`, `K = ℚ(ω)`,
the certified table `chi`, the paper's ages (`0` on `{1}`, `1` on the six other classes), any
commutative `K`-algebra `A`, any unit `ν` of `A`, and any diagonal `D_X = diag(d_c)` with
`d_{c̄} = d_c` (`[3] ↔ [3']`, `[6] ↔ [6']`, the classes of `γ_c` and `γ_c⁻¹`):

  `(Ψ R)_{cb} = ν^{-δ_{c0}} d_c χ_b(γ_c)/|C(γ_c)|`,  i.e. `Ψ R = Δ_pre⁻¹ D_X (χ̄)⁻¹`,

with `χ̄ = X.map star` the conjugate table (`hgDX_2T`, `hgDX_2T_matrix`). `hgDX_2T_ages`: for a
`D_X` that depends on the class only through its age fraction `f_c` (`fQ`; `d_c = Φ(f_c)`, as for
the series `D_X|_c` of lem:hgages), the hypothesis `d_{c̄} = d_c` holds automatically.
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BT

/-- the class of the inverse: `c̄ = invc c` -/
theorem invClass_eq (c : Fin 7) : classData.invClass c = invc c := by
  rw [ClassData.invClass, classOf_eq, classData_rep, rep_inv]

/-- the paper's ages on `Fin 7`: `0` on `{1}`, `1` elsewhere -/
theorem paperAge_eq (c : Fin 7) : paperAge classData c = if c = 0 then 0 else 1 := by
  rw [paperAge, classOf_one]

/-- the age fractions are invariant under inversion: `f_{c̄} = f_c` -/
theorem fQ_invc : ∀ c : Fin 7, fQ (invc c) = fQ c := by
  intro c; fin_cases c <;> rfl

variable {A : Type*} [CommRing A] [Algebra K A]

/-- **eq:hgDX for 2T**: `(Ψ R)_{cb} = ν^{-δ_{c0}} d_c χ_b(γ_c)/|C(γ_c)|` -/
theorem hgDX_2T (ν : Aˣ) (d : Fin 7 → A) (hinv : ∀ c, d (invc c) = d c) (c b : Fin 7) :
    (Psi classData chi ν (paperAge classData) * Rop classData chi d) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * d c * algebraMap K A (chi b (rep c) / (cent c : K)) := by
  have hinv' : ∀ c, d (classData.invClass c) = d c := fun c => by rw [invClass_eq, hinv]
  rw [hgDX_paper chi_isClassFn card_ne chi_firstOrth rfl ν d hinv' c b, classOf_one, classData_rep,
    card_centralizer_rep]

/-- **eq:hgDX for 2T, matrix form**: `Ψ R = Δ_pre⁻¹ D_X (χ̄)⁻¹`, `χ̄ = X.map star` the conjugate table -/
theorem hgDX_2T_matrix (ν : Aˣ) (d : Fin 7 → A) (hinv : ∀ c, d (invc c) = d c) :
    Psi classData chi ν (paperAge classData) * Rop classData chi d =
      diagonal (fun c => (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * d c) *
        (((BT.X).map star)⁻¹).map (algebraMap K A) := by
  have hinv' : ∀ c, d (classData.invClass c) = d c := fun c => by rw [invClass_eq, hinv]
  rw [hgDX_matrix (starRingEnd K) chi_inv_starRingEnd chi_isClassFn card_ne chi_firstOrth ν
    (paperAge classData) d hinv']
  ext c b
  rw [diagonal_mul, diagonal_mul, units_pow_paperAge_sub_one, classOf_one]
  rfl

/-- **eq:hgDX for 2T with `D_X|_c = Φ(f_c)`** (no hypothesis left: `f_{c̄} = f_c`) -/
theorem hgDX_2T_ages (ν : Aˣ) (Φ : ℚ → A) (c b : Fin 7) :
    (Psi classData chi ν (paperAge classData) * Rop classData chi (fun c => Φ (fQ c))) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * Φ (fQ c) *
        algebraMap K A (chi b (rep c) / (cent c : K)) :=
  hgDX_2T ν (fun c => Φ (fQ c)) (fun c => by rw [fQ_invc]) c b

/-- the order-0 part: `Ψ_{cb} = ν^{-δ_{c0}} χ_b(γ_c)/|C(γ_c)|` -/
theorem Psi_2T (ν : Aˣ) (c b : Fin 7) :
    Psi classData chi ν (paperAge classData) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * algebraMap K A (chi b (rep c) / (cent c : K)) := by
  rw [Psi_eq chi_isClassFn, units_pow_paperAge_sub_one, classOf_one,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

/-- the frame `(f̃_b)` of 2T is orthonormal -/
theorem ftil_orthonormal_2T (ν : Aˣ) (a b : Fin 7) :
    etaBar K classData ν (ftil classData chi ν a) (ftil classData chi ν b) = if a = b then 1 else 0 :=
  etaBar_ftil chi_isClassFn card_ne chi_firstOrth ν a b

/-- `R` is the matrix of `P = diag(d)` in the frame `(f̃_b)` (2T) -/
theorem P_ftil_2T (ν : Aˣ) (d : Fin 7 → A) (b : Fin 7) :
    Pop d (ftil classData chi ν b) = ∑ a, Rop classData chi d a b • ftil classData chi ν a :=
  P_ftil chi_isClassFn card_ne chi_firstOrth rfl ν d b

end BT

end TypeECRC
