module

public import TypeECRC.BT.CharTable
public import Mathlib.Algebra.QuaternionBasis
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
public import Mathlib.LinearAlgebra.Matrix.Trace

/-!
# The defining 2-dimensional representation and the column `χ₂`

`rho ω hω : ℍ[ℚ] →ₐ[ℚ] M₂(L)` for any field `L` of characteristic 0 containing a primitive cube
root of unity `ω` (`i ↦ [[0,1],[-1,0]]`, `j ↦ [[ω,ω²],[ω²,-ω]]`); its trace is `2 re q`, its
determinant `normSq q`, and for a unit quaternion its characteristic polynomial is
`X² - 2 re(q) X + 1` (stage-1 survey `quat/T7.lean`).

With `L = K = ℚ(ω)`: `rhoK := rho wK wK_rel`, and the row `χ₂` (index 3) of the certified table
is the trace of this representation: `chi 3 g = trace (rhoK (toQ g)) = 2 re (toQ g)`
(`chiV_eq_trace`, `chiV_eq_two_re`). So the table's `2`-row is the character of an explicit
representation of 2T, not only a row of numbers.
-/

@[expose] public section

open Quaternion Matrix Polynomial

namespace TypeECRC

section Rep
variable {L : Type*} [Field L] [CharZero L]

/-- `i ↦ I`, `j ↦ J`, `k ↦ I J` with `I = [[0,1],[-1,0]]`, `J = [[ω,ω²],[ω²,-ω]]` -/
def qBasis (ω : L) (hω : ω ^ 2 + ω + 1 = 0) :
    QuaternionAlgebra.Basis (Matrix (Fin 2) (Fin 2) L) (-1 : ℚ) 0 (-1) where
  i := !![0, 1; -1, 0]
  j := !![ω, ω ^ 2; ω ^ 2, -ω]
  k := !![0, 1; -1, 0] * !![ω, ω ^ 2; ω ^ 2, -ω]
  i_mul_i := by
    ext a b; fin_cases a <;> fin_cases b <;> simp [Matrix.mul_apply, Fin.sum_univ_two]
  j_mul_j := by
    ext a b; fin_cases a <;> fin_cases b <;> simp [Matrix.mul_apply, Fin.sum_univ_two] <;>
      first | ring1 | linear_combination (ω ^ 2 - ω + 1) * hω
  i_mul_j := rfl
  j_mul_i := by
    ext a b; fin_cases a <;> fin_cases b <;> simp [Matrix.mul_apply, Fin.sum_univ_two]

/-- the representation `ρ : ℍ[ℚ] →ₐ[ℚ] M₂(L)` -/
noncomputable def rho (ω : L) (hω : ω ^ 2 + ω + 1 = 0) : ℍ[ℚ] →ₐ[ℚ] Matrix (Fin 2) (Fin 2) L :=
  (qBasis ω hω).liftHom

theorem rho_apply (ω : L) (hω : ω ^ 2 + ω + 1 = 0) (q : ℍ[ℚ]) :
    rho ω hω q = !![(q.re : L) + q.imJ * ω + q.imK * ω ^ 2, q.imI + q.imJ * ω ^ 2 - q.imK * ω;
                    -q.imI + q.imJ * ω ^ 2 - q.imK * ω, (q.re : L) - q.imJ * ω - q.imK * ω ^ 2] := by
  ext a b; fin_cases a <;> fin_cases b <;>
    simp [rho, qBasis, QuaternionAlgebra.Basis.lift,
      Algebra.algebraMap_eq_smul_one, Rat.smul_def] <;> ring

theorem trace_rho (ω : L) (hω : ω ^ 2 + ω + 1 = 0) (q : ℍ[ℚ]) :
    (rho ω hω q).trace = 2 * (q.re : L) := by
  rw [rho_apply ω hω, trace_fin_two_of]; ring

theorem det_rho (ω : L) (hω : ω ^ 2 + ω + 1 = 0) (q : ℍ[ℚ]) :
    (rho ω hω q).det = ((Quaternion.normSq q : ℚ) : L) := by
  rw [rho_apply ω hω, det_fin_two_of, Quaternion.normSq_def']; push_cast
  linear_combination (-((q.imJ : L) ^ 2 + (q.imK : L) ^ 2) * (ω ^ 2 - ω + 1)) * hω

theorem charpoly_rho (ω : L) (hω : ω ^ 2 + ω + 1 = 0) (q : ℍ[ℚ]) (hq : Quaternion.normSq q = 1) :
    (rho ω hω q).charpoly = X ^ 2 - C (2 * (q.re : L)) * X + 1 := by
  rw [charpoly_fin_two, trace_rho, det_rho, hq]; simp

end Rep

namespace BT

/-- the defining representation over `K = ℚ(ω)` -/
noncomputable def rhoK := rho (L := K) wK wK_rel

/-- it is multiplicative on 2T -/
theorem rhoK_mul (a b : BT) : rhoK (toQ (a * b)) = rhoK (toQ a) * rhoK (toQ b) := by
  rw [toQ_mul, map_mul]

/-- the values `2 re γ` on the classes: `(2,-2,0,-1,-1,1,1)` -/
def vL : Fin 7 → ℤ := ![2, -2, 0, -1, -1, 1, 1]

theorem two_re_cert : ∀ g : BT, 2 * (toQ g).re = (vL (cls g) : ℚ) := by decide +kernel

theorem XE_row2 : ∀ c : Fin 7, XE 3 c = (vL c : E) := by decide +kernel

/-- `χ₂(g) = 2 re(g)` -/
theorem chiV_eq_two_re (g : BT) : chi 3 g = 2 * ((toQ g).re : K) := by
  rw [chi, chiE, XE_row2, iE_intCast]
  have h := congrArg (fun r : ℚ => (r : K)) (two_re_cert g)
  simp only [Rat.cast_mul, Rat.cast_ofNat, Rat.cast_intCast] at h
  exact h.symm

/-- `χ₂(g) = trace ρ(g)`: the row `2` is the character of the defining representation -/
theorem chiV_eq_trace (g : BT) : chi 3 g = (rhoK (toQ g)).trace := by
  rw [show rhoK = rho (L := K) wK wK_rel from rfl, trace_rho, chiV_eq_two_re]

/-- the characteristic polynomial of `ρ(g)` is `X² - χ₂(g) X + 1` -/
theorem charpoly_rhoK (g : BT) : (rhoK (toQ g)).charpoly =
    Polynomial.X ^ 2 - C (chi 3 g) * Polynomial.X + 1 := by
  rw [show rhoK = rho (L := K) wK wK_rel from rfl, charpoly_rho _ _ _ (toQ_normSq g),
    chiV_eq_two_re]

end BT

end TypeECRC
