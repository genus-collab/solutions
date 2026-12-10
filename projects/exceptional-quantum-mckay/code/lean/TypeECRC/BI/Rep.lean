module

public import TypeECRC.BI.CharTable
public import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
public import Mathlib.LinearAlgebra.Matrix.Trace
public import Mathlib.Basic.Complex.Basic

/-!
# The defining 2-dimensional representation of 2I and the row `χ₂`

`ℍ[K5]` is a division algebra (`K5` is real), so the defining representation is written over a field
`L` with a ring map `ι : K5 →+* L` and an element `I` with `I² = -1`:
`rho ι I q = [[a + bI, c + dI], [-c + dI, a - bI]]` for `q = a + bi + cj + dk` (`i ↦ diag(I, -I)`,
`j ↦ [[0,1],[-1,0]]`, `k ↦ [[0,I],[I,0]]`). It is multiplicative (`rho_mul`), its trace is
`2 ι(re q)`, its determinant `ι(|q|²)`, and for a unit quaternion its characteristic polynomial is
`X² - 2 ι(re q) X + 1`.

With `L = ℂ`, `ι = emb5C` (`φ ↦ (1+√5)/2`, decision D2), `I = i`: `rhoC`. The row `χ₂` (index 1)
of the certified table is `2 re(toQ g)` exactly in `K5` (`chiV_eq_two_re`, a kernel certificate on
the 120 elements), hence the trace of the defining representation under `emb5C`
(`chiV_eq_trace`), and `charpoly ρ(g) = X² - χ₂(g) X + 1` (`charpoly_rhoC`).
-/

@[expose] public section

open Quaternion Matrix Polynomial

namespace TypeECRC

section Rep5
variable {L : Type*} [Field L]

/-- the defining representation `ℍ[K5] → M₂(L)` -/
def rho5 (ι : K5 →+* L) (I : L) (q : ℍ[K5]) : Matrix (Fin 2) (Fin 2) L :=
  !![ι q.re + ι q.imI * I, ι q.imJ + ι q.imK * I; -ι q.imJ + ι q.imK * I, ι q.re - ι q.imI * I]

variable (ι : K5 →+* L) (I : L) (hI : I * I = -1)
include hI

theorem rho5_mul (p q : ℍ[K5]) : rho5 ι I (p * q) = rho5 ι I p * rho5 ι I q := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp only [rho5, Matrix.mul_apply, Fin.sum_univ_two, Quaternion.re_mul, Quaternion.imI_mul,
      Quaternion.imJ_mul, Quaternion.imK_mul, map_add, map_sub, map_mul, Matrix.of_apply,
      Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.empty_val',
      Matrix.cons_val_fin_one, Fin.zero_eta, Fin.mk_one, Fin.isValue]
  · linear_combination (-(ι p.imI * ι q.imI + ι p.imK * ι q.imK)) * hI
  · linear_combination (-(ι p.imI * ι q.imK - ι p.imK * ι q.imI)) * hI
  · linear_combination (-(ι p.imK * ι q.imI - ι p.imI * ι q.imK)) * hI
  · linear_combination (-(ι p.imK * ι q.imK + ι p.imI * ι q.imI)) * hI

omit hI in
theorem trace_rho5 (q : ℍ[K5]) : (rho5 ι I q).trace = 2 * ι q.re := by
  rw [rho5, trace_fin_two_of]; ring

theorem det_rho5 (q : ℍ[K5]) : (rho5 ι I q).det = ι (Quaternion.normSq q) := by
  rw [rho5, det_fin_two_of, Quaternion.normSq_def']
  simp only [map_add, map_pow]
  linear_combination (-(ι q.imI) ^ 2 - (ι q.imK) ^ 2) * hI

theorem charpoly_rho5 (q : ℍ[K5]) (hq : Quaternion.normSq q = 1) :
    (rho5 ι I q).charpoly = X ^ 2 - C (2 * ι q.re) * X + 1 := by
  rw [charpoly_fin_two, trace_rho5, det_rho5 ι I hI, hq, map_one]
  simp

end Rep5

namespace BI

open BICert BIData

/-- the defining representation over `ℂ` (`φ ↦ (1+√5)/2`) -/
noncomputable def rhoC (q : ℍ[K5]) : Matrix (Fin 2) (Fin 2) ℂ := rho5 emb5C Complex.I q

/-- it is multiplicative on 2I -/
theorem rhoC_mul (a b : BI) : rhoC (toQ (a * b)) = rhoC (toQ a) * rhoC (toQ b) := by
  rw [toQ_mul]; exact rho5_mul emb5C Complex.I Complex.I_mul_I _ _

/-- `2 re(q_g) = χ₂(g)` on the doubled coordinates (120 lookups) -/
theorem cert_twoRe : allF 120 (fun g => ((raw g).r0, (raw g).r1) == XPN 1 (clsN g).val) = true := by
  decide +kernel

/-- `χ₂(g) = 2 re(g)` in `K5` -/
theorem chiV_eq_two_re (g : BI) : chi 1 g = 2 * (toQ g).re := by
  have h := (beq_iff_eq (α := ℤ × ℤ)).mp (allF_true cert_twoRe g)
  have e1 : chi 1 g = iZ5 ⟨(raw g).r0, (raw g).r1⟩ := by
    rw [chi, chiE_eq]; exact congrArg (fun x => iZ5 (toZ5 x)) h.symm
  rw [e1]
  simp only [toQ, toQF, q2, R8.toH, qmap5, QuaternionAlgebra.re_smul, smul_eq_mul]
  ring

/-- `χ₂(g) = trace ρ(g)` under `emb5C`: the row `2` is the character of the defining representation -/
theorem chiV_eq_trace (g : BI) : emb5C (chi 1 g) = (rhoC (toQ g)).trace := by
  rw [rhoC, trace_rho5, chiV_eq_two_re, map_mul, map_ofNat]

/-- the characteristic polynomial of `ρ(g)` is `X² - χ₂(g) X + 1` -/
theorem charpoly_rhoC (g : BI) : (rhoC (toQ g)).charpoly =
    Polynomial.X ^ 2 - C (emb5C (chi 1 g)) * Polynomial.X + 1 := by
  rw [rhoC, charpoly_rho5 emb5C Complex.I Complex.I_mul_I _ (toQ_normSq g), chiV_eq_two_re]
  simp only [map_mul, map_ofNat]

end BI

end TypeECRC
