module

public import TypeECRC.BI.Link
public import TypeECRC.BI.Ages
public import TypeECRC.HgDX

/-!
# eq:hgDX on the 9 classes of 2I

The general identity `TypeECRC.hgDX_paper` instantiated at `G = 2I`, `C = I = Fin 9`, `K = K5`,
the certified table `chi`, the paper's ages (`0` on `{1}`, `1` on the eight other classes), any
commutative `K5`-algebra `A`, any unit `ν` of `A`, and any diagonal `D_X = diag(d_c)`. Every class of
2I is self-inverse, so the hypothesis `d_{c̄} = d_c` of the general layer holds for EVERY `d`
(`invClass_eq`), and there is no hypothesis left:

  `(Ψ R)_{cb} = ν^{-δ_{c0}} d_c χ_b(γ_c)/|C(γ_c)|`,  i.e. `Ψ R = Δ_pre⁻¹ D_X (σ X)⁻¹`

with `σ X = X.map σ = X` the conjugate table (`σ = id`, the table is real; `hgDX_2I`,
`hgDX_2I_matrix`). `hgDX_2I_ages`: `D_X|_c = Φ(f_c)` (the form of lem:hgages).
-/

@[expose] public section

open Matrix

namespace TypeECRC

namespace BI

/-- the class of the inverse: `c̄ = c` -/
theorem invClass_eq (c : Fin 9) : classData.invClass c = c := by
  rw [ClassData.invClass, classOf_eq, classData_rep, rep_inv]; rfl

/-- the paper's ages on `Fin 9`: `0` on `{1}`, `1` elsewhere -/
theorem paperAge_eq (c : Fin 9) : paperAge classData c = if c = 0 then 0 else 1 := by
  rw [paperAge, classOf_one]

variable {A : Type*} [CommRing A] [Algebra K5 A]

/-- **eq:hgDX for 2I**: `(Ψ R)_{cb} = ν^{-δ_{c0}} d_c χ_b(γ_c)/|C(γ_c)|`, any diagonal `d` -/
theorem hgDX_2I (ν : Aˣ) (d : Fin 9 → A) (c b : Fin 9) :
    (Psi classData chi ν (paperAge classData) * Rop classData chi d) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * d c * algebraMap K5 A (chi b (rep c) / (cent c : K5)) := by
  have hinv' : ∀ c, d (classData.invClass c) = d c := fun c => by rw [invClass_eq]
  rw [hgDX_paper chi_isClassFn card_ne chi_firstOrth rfl ν d hinv' c b, classOf_one, classData_rep,
    card_centralizer_rep]

/-- **eq:hgDX for 2I, matrix form**: `Ψ R = Δ_pre⁻¹ D_X (σ X)⁻¹`, `σ X = X.map σ` the conjugate table -/
theorem hgDX_2I_matrix (ν : Aˣ) (d : Fin 9 → A) :
    Psi classData chi ν (paperAge classData) * Rop classData chi d =
      diagonal (fun c => (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * d c) *
        (((BI.X).map sigma)⁻¹).map (algebraMap K5 A) := by
  have hinv' : ∀ c, d (classData.invClass c) = d c := fun c => by rw [invClass_eq]
  rw [hgDX_matrix sigma chi_inv_sigma chi_isClassFn card_ne chi_firstOrth ν
    (paperAge classData) d hinv']
  ext c b
  rw [diagonal_mul, diagonal_mul, units_pow_paperAge_sub_one, classOf_one]
  rfl

/-- **eq:hgDX for 2I with `D_X|_c = Φ(f_c)`** -/
theorem hgDX_2I_ages (ν : Aˣ) (Φ : ℚ → A) (c b : Fin 9) :
    (Psi classData chi ν (paperAge classData) * Rop classData chi (fun c => Φ (fQ c))) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * Φ (fQ c) *
        algebraMap K5 A (chi b (rep c) / (cent c : K5)) :=
  hgDX_2I ν (fun c => Φ (fQ c)) c b

/-- the order-0 part: `Ψ_{cb} = ν^{-δ_{c0}} χ_b(γ_c)/|C(γ_c)|` -/
theorem Psi_2I (ν : Aˣ) (c b : Fin 9) :
    Psi classData chi ν (paperAge classData) c b =
      (if c = 0 then ((ν⁻¹ : Aˣ) : A) else 1) * algebraMap K5 A (chi b (rep c) / (cent c : K5)) := by
  rw [Psi_eq chi_isClassFn, units_pow_paperAge_sub_one, classOf_one,
    TypeECRC.Ybar_eq_div_centralizer (D := classData) card_ne c b, classData_rep, card_centralizer_rep]

/-- the frame `(f̃_b)` of 2I is orthonormal -/
theorem ftil_orthonormal_2I (ν : Aˣ) (a b : Fin 9) :
    etaBar K5 classData ν (ftil classData chi ν a) (ftil classData chi ν b) = if a = b then 1 else 0 :=
  etaBar_ftil chi_isClassFn card_ne chi_firstOrth ν a b

/-- `R` is the matrix of `P = diag(d)` in the frame `(f̃_b)` (2I) -/
theorem P_ftil_2I (ν : Aˣ) (d : Fin 9 → A) (b : Fin 9) :
    Pop d (ftil classData chi ν b) = ∑ a, Rop classData chi d a b • ftil classData chi ν a :=
  P_ftil chi_isClassFn card_ne chi_firstOrth rfl ν d b

end BI

end TypeECRC
