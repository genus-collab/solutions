module

public import TypeECRC.QSqrt5
public import Mathlib.Algebra.Quaternion

/-!
# Raw integral data of 2I (kernel-friendly encoding)

`R8` is a record of eight integers `(r₀, r₁, i₀, i₁, j₀, j₁, k₀, k₁)` standing for the doubled
quaternion `2q = (r₀ + r₁φ) + (i₀ + i₁φ) i + (j₀ + j₁φ) j + (k₀ + k₁φ) k` with coordinates in `ℤ[φ]`.
`R8.mul` is the quaternion product followed by NO halving (so `R8.mul (2p) (2q) = 4pq = 2·(2pq)`),
written with plain integer arithmetic; `R8.toH : R8 → ℍ[Z5]` is the decoding, and `toH_mul` proves
once and for all (symbolically, by `ring`) that `R8.mul` is the product of `ℍ[ℤ[φ]]`. Kernel
certificates of `BI.Group` evaluate only `R8.mul` and integer equality (a direct evaluation in
`ℍ[Z5]` through Mathlib's instance hierarchy exceeded 16 GB of memory on 12 Nov 2026).
-/

@[expose] public section

open Quaternion

namespace TypeECRC

/-- eight integers: the doubled coordinates of a quaternion over `ℤ[φ]` -/
structure R8 where
  r0 : ℤ
  r1 : ℤ
  i0 : ℤ
  i1 : ℤ
  j0 : ℤ
  j1 : ℤ
  k0 : ℤ
  k1 : ℤ
deriving DecidableEq

namespace R8

/-- `ℤ[φ]` product on pairs: `(a₀ + a₁φ)(b₀ + b₁φ) = (a₀b₀ + a₁b₁) + (a₀b₁ + a₁b₀ + a₁b₁)φ` -/
def zm0 (a0 a1 b0 b1 : ℤ) : ℤ := a0 * b0 + a1 * b1
def zm1 (a0 a1 b0 b1 : ℤ) : ℤ := a0 * b1 + a1 * b0 + a1 * b1

/-- the quaternion product, coordinates in `ℤ[φ]` encoded as pairs -/
def mul (p q : R8) : R8 where
  r0 := zm0 p.r0 p.r1 q.r0 q.r1 - zm0 p.i0 p.i1 q.i0 q.i1 - zm0 p.j0 p.j1 q.j0 q.j1 - zm0 p.k0 p.k1 q.k0 q.k1
  r1 := zm1 p.r0 p.r1 q.r0 q.r1 - zm1 p.i0 p.i1 q.i0 q.i1 - zm1 p.j0 p.j1 q.j0 q.j1 - zm1 p.k0 p.k1 q.k0 q.k1
  i0 := zm0 p.r0 p.r1 q.i0 q.i1 + zm0 p.i0 p.i1 q.r0 q.r1 + zm0 p.j0 p.j1 q.k0 q.k1 - zm0 p.k0 p.k1 q.j0 q.j1
  i1 := zm1 p.r0 p.r1 q.i0 q.i1 + zm1 p.i0 p.i1 q.r0 q.r1 + zm1 p.j0 p.j1 q.k0 q.k1 - zm1 p.k0 p.k1 q.j0 q.j1
  j0 := zm0 p.r0 p.r1 q.j0 q.j1 - zm0 p.i0 p.i1 q.k0 q.k1 + zm0 p.j0 p.j1 q.r0 q.r1 + zm0 p.k0 p.k1 q.i0 q.i1
  j1 := zm1 p.r0 p.r1 q.j0 q.j1 - zm1 p.i0 p.i1 q.k0 q.k1 + zm1 p.j0 p.j1 q.r0 q.r1 + zm1 p.k0 p.k1 q.i0 q.i1
  k0 := zm0 p.r0 p.r1 q.k0 q.k1 + zm0 p.i0 p.i1 q.j0 q.j1 - zm0 p.j0 p.j1 q.i0 q.i1 + zm0 p.k0 p.k1 q.r0 q.r1
  k1 := zm1 p.r0 p.r1 q.k0 q.k1 + zm1 p.i0 p.i1 q.j0 q.j1 - zm1 p.j0 p.j1 q.i0 q.i1 + zm1 p.k0 p.k1 q.r0 q.r1

/-- doubling -/
def dbl (p : R8) : R8 := ⟨2 * p.r0, 2 * p.r1, 2 * p.i0, 2 * p.i1, 2 * p.j0, 2 * p.j1, 2 * p.k0, 2 * p.k1⟩

/-- quaternion conjugation -/
def conj (p : R8) : R8 := ⟨p.r0, p.r1, -p.i0, -p.i1, -p.j0, -p.j1, -p.k0, -p.k1⟩

/-- the norm `|p|²` as a pair in `ℤ[φ]` -/
def nsq0 (p : R8) : ℤ := zm0 p.r0 p.r1 p.r0 p.r1 + zm0 p.i0 p.i1 p.i0 p.i1 + zm0 p.j0 p.j1 p.j0 p.j1 + zm0 p.k0 p.k1 p.k0 p.k1
def nsq1 (p : R8) : ℤ := zm1 p.r0 p.r1 p.r0 p.r1 + zm1 p.i0 p.i1 p.i0 p.i1 + zm1 p.j0 p.j1 p.j0 p.j1 + zm1 p.k0 p.k1 p.k0 p.k1

/-- decoding into `ℍ[ℤ[φ]]` -/
def toH (p : R8) : ℍ[Z5] := ⟨⟨p.r0, p.r1⟩, ⟨p.i0, p.i1⟩, ⟨p.j0, p.j1⟩, ⟨p.k0, p.k1⟩⟩

theorem zmul (a0 a1 b0 b1 : ℤ) :
    (⟨a0, a1⟩ : Z5) * ⟨b0, b1⟩ = ⟨zm0 a0 a1 b0 b1, zm1 a0 a1 b0 b1⟩ := by
  ext <;> simp [zm0, zm1]

theorem toH_mul (p q : R8) : toH (mul p q) = toH p * toH q := by
  ext <;> simp [toH, mul, zm0, zm1] <;> ring

theorem toH_dbl (p : R8) : toH (dbl p) = toH p + toH p := by
  ext <;> simp [toH, dbl] <;> ring

theorem toH_conj (p : R8) : toH (conj p) = star (toH p) := by
  ext <;> simp [toH, conj]

theorem toH_injective : Function.Injective toH := by
  rintro ⟨a, b, c, d, e, f, g, h⟩ ⟨a', b', c', d', e', f', g', h'⟩ H
  simp only [toH, QuaternionAlgebra.mk.injEq, QuadraticAlgebra.mk.injEq] at H
  obtain ⟨⟨h1, h2⟩, ⟨h3, h4⟩, ⟨h5, h6⟩, ⟨h7, h8⟩⟩ := H
  subst h1 h2 h3 h4 h5 h6 h7 h8; rfl

theorem normSq_toH (p : R8) : Quaternion.normSq (toH p) = ⟨nsq0 p, nsq1 p⟩ := by
  rw [Quaternion.normSq_def']
  simp only [toH, sq, zmul]
  ext <;> simp [nsq0, nsq1, zm0, zm1]

end R8

end TypeECRC
