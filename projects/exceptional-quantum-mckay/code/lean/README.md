# TypeECRC Lean formalisation

Pilot: M1 (lem:hgcalOP, eq:hgDX with the conjugate table) in stages 0-7, the last with its fix round of 14 Nov 2026
(status log: context/plans/zippy-conjuring-pnueli.md, entries from 10 Nov 2026).

## Layout

- `lakefile.toml`, `lean-toolchain` (leanprover/lean4:v4.35.0, copied from Mathlib), `lake-manifest.json` (written by Lake).
- `TypeECRC.lean` (root), `TypeECRC/*.lean` (sources; Mathlib's module system: `module` + `public import`).
- `.lake/` build output of this project only (a few MB); not to be synced by hand.

Mathlib v4.35.0 (commit 56a005855ea17e0b0958f73ec801ae140b0a1679) is a standalone checkout outside Drive,
`<user home>\lean-cache\mathlib`, with its prebuilt cache (`lake exe cache get`, 6.9 GB) and its own
dependencies in its `.lake/packages`; `packagesDir` in `lakefile.toml` points there, so nothing large lands here.

## Building

From PowerShell (a `lake build` started from Git Bash stalled with no CPU and no I/O on 10 Nov 2026):

    cd "G:\My Drive\Projects\TypeECRC\lean"
    lake build

A build from scratch took 27 min at stage 6 (the merged tree, most of it the 2O and 2I kernel certificates; see stage 6).
A single module that imports Mathlib takes about 25-100 s, most of it loading the imports (measured 14 Nov 2026); a no-op
rebuild 11-22 s (measured 14-15 Nov 2026).
Check a single file with `lake env lean <file>`. Files must be UTF-8 without a byte-order mark (a BOM gives
"error: expected token" at 1:0).

## Rules

No `sorry`, no new `axiom`, no `native_decide` in the formal results; external theorems enter as explicit hypotheses
of the statements that use them. Kernel certificates are `decide +kernel` over `E = Z[omega]`
(`QuadraticAlgebra Z (-1) (-1)`), transported to `K = Q(omega)` by the injective `iE`.

## Contents (stages 2-4, installed 11 Nov 2026)

General finite-group layer (any finite group `G`, explicit class representatives `ClassData`, a field `K`):

- `ClassFun.lean`, `CharTable.lean`: class functions, `FirstOrth`, the table `X`, its inverse `Y`, the conjugate-table
  inverse `Ybar = (X.map sigma)^-1` with `Ybar c b = chi_b(gamma_c)/|C(gamma_c)|`, second orthogonality, the change of
  basis. Hypotheses (decision of 11 Nov): class functions, `|G| != 0`, `FirstOrth`, `#irreps = #classes`.
- `ClassAlgebra.lean`, `Idempotents.lean`: class sums, structure constants, `theta(x) = x(1)/|G|`, the central idempotents
  under `Conv`, `theta(K_c e_b) = (chi_b(1)/|G|^2) |c| chi_b(gamma_c)`.
- `HgDX.lean` (stage 4): the finite identity of eq:hgDX, `(Psi R)_{cb} = nu^{-delta_{c0}} d_c chi_b(gamma_c)/|C(gamma_c)|`,
  i.e. `Psi R = diag(nu^{-delta_{c0}} d_c) (chibar)^-1` (`hgDX`, `hgDX_paper`, `hgDX_matrix`), with `D_X = diag(d_c)`
  abstract and `d_{cbar} = d_c`; `R` is the lemma's formula and `P_ftil` proves it is the matrix of `P` in the frame.

2T (`BT/`, `QOmega.lean`): 2T as 24 quaternions with rational coordinates; the paper's classes, representatives, sizes,
centraliser orders and ages (eq:E6classes, lem:hgages); the paper's character table in the paper's order, certified
(first orthogonality, `Conv` at all 24 elements, `chi(g^-1) = star chi(g)`, both conjugate-table products, the tensor
relations `chi_{2'} = chi_2 chi_{1'}`, `chi_{2''} = chi_2 chi_{1''}`, `chi_3 = chi_2^2 - 1`); `chi_2` = the trace of the
defining representation; `embC : K -> C` with `omega -> exp(2 pi i/3)`. `BT/Link.lean` discharges every hypothesis of the
general layer at 2T; `BT/HgDX.lean` gives eq:hgDX at 2T (`hgDX_2T_ages` has no hypothesis left).

Negative controls in the library (each proves a wrong variant FALSE): `BT/Controls.lean` (unconjugated table, column
swap, wrong weight, wrong entry), `BT/HgControls.lean` (plain `X^-1`, `nu^{+delta}`, dropping `d_{cbar} = d_c`, Zong's
`1/|G|` weight), `BT/Relations.lean` (`rowSwap_rel_bad`).

Not formalised: that the `chi_b` are the irreducible characters (the classical theorem, decision 1); the analytic content
of lem:hgcalOP (localisation, Tseng, dilaton, Teleman: flag M2); 2O, 2I.

## Contents (stage 5, D_X as the Bernoulli series, installed 12 Nov 2026)

- `Bernoulli.lean` (any `f : ℚ`, all degrees, formal in `w = z/ν` over `ℚ⟦w⟧`): Mathlib's `Polynomial.bernoulli` satisfies
  the paper's generating function `w e^{wθ}/(e^w-1) = Σ B_m(θ) w^m/m!` (stated without division, with uniqueness; `B_1 = θ - 1/2`);
  `lineSeries`, `sectorLog`, `preExp` from eq:Deltafinal; `closedLog f = 2 Σ_j B_{2j}(f)/(2j(2j-1)) w^{2j-1}`;
  `sectorLog_pair`: `sectorLog [f, 1-f] = closedLog f` (lem:hgages, by the reflection), `sectorLog [0,0] = closedLog 0`,
  `preExp [f,1-f] = 0`, `preExp [0,0] = 1`; `Dser f = exp(-closedLog f)` (`PowerSeries.subst` into `exp`), `Dser · DeltaSer = 1`;
  `signLog_eq` (the sign form of the proof of lem:hgcalOP); `zSer` = `rescale ν⁻¹ ∘ map` (the series in `z/ν`).
- `BT/HgDXBern.lean` (2T): `linesBT c` = `[0,0]` / `[f_c, 1-f_c]`, tied to the eigenvalues (`charpoly_linesBT`), in `[0,1)`
  (`linesBT_range`); `dX ν c = D_X|_c(z/ν)` in `F⟦z⟧` (`F` any commutative `K`-algebra, `ν : Fˣ`); `hgDX_2T_bern`,
  `hgDX_2T_bern_matrix` (eq:hgDX with this `D_X`, no hypothesis left; the content is the definition of `dX`, pinned by
  `coeff_dX`, `constantCoeff_dX`, `Dser_linesBT_coeffs`, `prefactor_dX_mul_DeltaFull`); `hgDX_2T_bern_full`:
  `Ψ R = diag((Δ_c^{full})⁻¹) (χ̄)⁻¹` with `Δ^{full}` the whole eq:Deltafinal incl. its prefactor; `hgDX_2T_bern_ratFunc` (`F = K(X)`, `ν = X`);
  literal tables of `log Δ_c` and `D_X|_c` through `w^5` for the 7 classes, checked against `checks/ref/bern-ref.wls`
  (Mathematica, from the generating function, not `BernoulliB`). Controls: age `+1/12`, `Δ` for `Δ⁻¹`, even orders kept,
  `B_1` sign, `Δ_pre` dropped (each proved false). Not formalised: that Tseng's `D_X` is this series (lem:hgcalOP, M2),
  the Stirling/Gamma tail, 2O and 2I.

## Contents (stage 6, 2O and 2I, installed 13 Nov 2026)

The 2T file set repeated for 2O (`QSqrt2.lean`, `BO/*`, namespace `TypeECRC.BO`) and 2I (`QSqrt5.lean`, `BI/*`, namespace
`TypeECRC.BI`); the general layer is unchanged.
- Fields (decisions D1, D2): `K_O = ℚ(√2)`, certificates over `ℤ[√2]`; `K_I = ℚ(√5)` via `φ² = φ + 1`, certificates over `ℤ[φ]`;
  the embeddings send `√2`, `√5` to the positive roots. Quaternion coordinates are stored as exact integers (2O: doubled
  coordinates over `ℤ[√2]`), with an injective multiplicative map into the quaternions over the field.
- Group: 48 / 120 elements, multiplication certified, generated by the paper's generators (`closure_gen`, `cert_gen`).
  Classes in the paper's order (2O `{1},{-1},[4],[3],[6],[8],[8'],[4']`; 2I `{1},{-1},[4],[3],[6],[5],[5'],[10],[10']`), sizes,
  centralisers, orders, every class self-inverse. The 2O representatives are a choice (the paper names none).
- Table (decision D3): typed from the paper (2O Section 17; 2I ssec:E8defs), cross-checked against
  `scripts/data/e7/e7-group-data.m`, `e8-group-data.m` (`checks/ref/table-2o.wls`, `table-ref-2I.wls`). Certified by
  `decide +kernel`: first orthogonality, Conv (2O in 8 row blocks), both conjugate-table products; `Link.lean` discharges
  the general layer's hypotheses. All characters are real: `σ = id` (the 2T form `χ(g⁻¹) = star χ(g)` is false here, proved).
- Labels: the paper's tensor relations (`tensor_rel`; for 2I also `χ_5 = χ_2 χ_4 - χ_3`, `χ_6 = χ_2 χ_{3'}`), the Galois
  conjugation and the power maps exchanging the conjugate rows and columns. One choice is left in each group and is fixed only by
  `χ_2` = trace of the defining representation with D2: 2O `2/2'` (`[8]/[8']`), 2I `2/2'`, `3/3'` (`[5],[10]` against
  `[5'],[10']`); the Galois-conjugated table passes every table certificate (proved: `starTable_conv_still`, `galTable_conv_still`).
- Ages and eq:hgDX: `2 cos(2π f_c) = χ_2(γ_c)` (`two_cos_age`), charpoly of the defining representation; `hgDX_2O`, `hgDX_2I`
  (+ `_matrix`, `_ages`); the Bernoulli instances `hgDX_2O_bern`, `hgDX_2I_bern` (+ `_matrix`, `_full` with `Δ^{full}`, `_ratFunc`),
  `linesBO`, `linesBI` in `[0,1)`, tied to the eigenvalues; value tables through `w^5`, checked against
  `checks/ref/bern-ref-2o.wls`, `bern-ref-2I.wls` (from the generating function). Controls proved false: conjugated or
  wrong-entry tables, column/row swaps, wrong weights and ages, `ν^{+δ}`, Zong's `1/|G|`, the prefactor dropped.
- Kernel times (laptop, single-threaded): longest certificates 2O Conv blocks 33-50 s each, 2O multiplication 42 s,
  2I Conv 110 s; full build of the merged tree 27 min from scratch.

Not formalised (as for 2T): that the `χ_b` are the irreducible characters; that Tseng's `D_X` is the Bernoulli series (M2).
Review (workflow `wf_d03e0b99-3fd`): verifier and attacker per group, all PASS, 0 CRITICAL, 0 MAJOR, 10 MINOR (wording,
`#print axioms` coverage, linter warnings, controls stated at the checker level in 2I); records in `work/lean-s4`.
Minor fixes (13 Nov 2026, workflow `wf_8c71da95-273`, records in `work/lean-s5`): the module-walking `AllAxioms` check
and its must-fail file; `BO.fQ_mem` proved case by case (a wrong age fails with a proved falsity; its docstring says this
lemma alone pins `f_c` against `1 - f_c`); the `σ` wording ("via `embCO`"); for 2I the mathematical negations over `ℤ[φ]`
(`swap_conv_bad_Z5`, `conv_wrongWeight_bad_Z5`, `firstOrth_wrongEntry_bad_Z5`, beside the checker-level ones),
`two_cos_age_chi`, `Dser_fQ_coeffs` (old name kept), the unused private `tc` removed, no linter warnings; the two
Mathematica checks above. On 14 Nov `BT.fQ_mem` and `BI.fQ_mem` were changed the same way as `BO.fQ_mem` (statements unchanged; control
`checks/MustFailAges.lean`; records in `work/lean-s6c`).

## Contents (stage 7, lem:hgcalOP with explicit hypotheses, built 14 Nov 2026, installed 15 Nov 2026)

The chain of lem:hgcalOP stated in Lean with every external input an explicit, named hypothesis. Design: the stage-7
proposal `work/lean-s7/design/final/PROPOSAL-FINAL.txt` (14 Nov 2026; errata to its section 3 (H3) and section 6.4 in
`work/lean-s7/README.txt`), accepted by the user the same day ("happy with all recommendations, go ahead": Q1-Q7); built
from its compiled sketch `work/lean-s7/design/final/sketch/HypFinal.lean` (sha256 44d4bb50...) with statements and proofs
unchanged (namespace `TypeECRC`). Three new modules; the general layer and the `BT/`, `BO/`, `BI/` files are unchanged.
Fix round (14 Nov 2026, the user: "yes, go ahead please", on the verifier's and the attacker's reports; records in
`work/lean-s7`): the field `GroupHyps.chiV_row` with the control `not_groupHyps_cooked` (attack M1); one fidelity control
for every premise inside a named hypothesis (attack M2); the flags of (H1), (H3), (H5), (H7), (H8) below.

- `HgCalOP.lean` (any finite `G`): the abstract `Model` (potentials, the quantised action `T̂`, Tseng's change of variables
  `chg`, trivial theories `triv`; NOT formalised; ONE quantisation convention for Tseng's `Δ̂` and Givental-Teleman's `R̂`,
  decision Q2); the explicit objects (`tripleCount` `N_abc`, `c3Class = ν⁻² N/|G|`, the three-point function `tri`, the pairings
  `gramOf`, `gramBG`, the frame predicate `IsNormIdemFrame`, the frames `ftil`, `eBG` with the norms `normX = ν|G|/dim b`,
  `normBG = |G|/dim b`, `frameMat`, `frameInv`, Tseng's operator `tsengOp` with `sEuInv` (`s_k ν^k = (-1)^k (k-1)!`) and an
  integral `z⁰` exponent `IsZ0Exp`, `DeltaPre`, `IsRMat`, `dXg`, and `calR T = Φ⁻¹ T Φ`, the DEFINITION of `R_X|_OP`); the named
  hypotheses, the group data, the P-lemmas, the theorem, the Q6 lemmas.
- The nine named hypotheses (one `Prop` each; plain words, citation with MR numbers and flags in the docstrings; no (H4):
  `e^{s₀} = ν⁻¹` is fixed in `Hyps`):
  - `H1_loc` (H1) virtual localisation, `Z_X^desc = Z_BG^tw`. MR1666787; MR2578300 §4.3. FLAG: S1b is argued in the text
    without a citation (the coarse space `ℂ²/G` is affine, so a stable map is constant on it).
  - `H2_ob` (H2) the obstruction-bundle count, `c3X = ν⁻² N/|G|` in the basis `1̄` (decision Q4). MR2104605, MR2450211,
    MR1950944. Used for the pairing and, through `FrameX`, for the product.
  - `H3_tseng` (H3) Tseng's theorem at Tseng's values for `e⁻¹`, `Z_BG^tw = chg(Δ_pre)(Δ̂ Z_BG)` for every integral `z⁰`
    exponent. MR2578300. The values `s_k = (-1)^k (k-1)!/ν^k`, `e^{s₀} = ν⁻¹` are Tseng's own: MR2578300 §6.2, proof of
    Prop. 6.2.1, the inverse `ℂ*`-equivariant Euler class (`s*_k = (-1)^(k+1) s_k`, `s*_0 = -s_0 - π√-1`, with the values
    (5.1.0.1) of the Euler class, `λ = -ν`); no flag for them. The earlier flag ("specialised formal parameters, the
    draft's own step") was wrong and is withdrawn (erratum in `work/lean-s7/README.txt`).
  - `H5_nat` (H5) naturality of quantisation, `L(T̂ Z) = (L T L⁻¹)^(L Z)` for Tseng's operator, premised on the isometry
    `Δ_pre : (H, η_BG) → (H, η_X)` (proved, `DeltaPre_isometry`). MR1901075 (the formalism). FLAG: no numbered statement;
    the paper uses it without citation.
  - `H6_jk` (H6) Jarvis-Kimura, `Z_BG = triv(e_b, |G|/dim b)`. MR1950944.
  - `H7_dil` (H7) the dilaton step, `chg(Δ_pre) triv(e_b, |G|/dim b) = triv(Δ_pre e_b, ν|G|/dim b)`. MR2578300 §2.5.7,
    MR1950944. FLAG: this use, the expansion of `Z_BG` at the shifted dilaton point `-ν⁻¹ z 1₀`, is not stated by Tseng
    (CITATIONS 1(e)); the text now says so explicitly.
  - `H8_da` (H8) descendant = ancestor at `τ = 0`, argued in the text: every stable map to `X` has degree 0, so its coarse
    marked domain is stable and the descendant classes `ψ_i` are pulled back from `M̄_{g,n}`, as the ancestor classes are;
    `S_0 = 1`, no Novikov variables. FLAG: argued in the text without a citation; not formalised.
  - `H9_gt` (H9) Givental-Teleman: given `FrameX`, `Z_X^anc = T̂ Z_I` with `T` an R-matrix for `η_X`. MR1866444,
    MR1901075, MR2917177 Thm 2, (0.5). FLAG: M2.
  - `H10_uniq` (H10) uniqueness of the R-matrix, given `FrameX`. MR2917177, MR1901075. FLAG: M2; no single numbered
    statement (CITATIONS 9).
  `FrameX` (`(f̃_b)` with norms `ν|G|/dim b` is the normalised idempotent frame of the algebra with three-point function
  `c3X`) is the premise of (H9) and (H10), not a hypothesis of the theorem: it is proved from (H2) (`ftil_isNormIdemFrame`,
  through `Conv`, no structure-constant table), and it pins the norms (`normX_unique`, decision Q6).
- (G) `GroupHyps`: class functions, `|G| ≠ 0`, `FirstOrth`, `Conv`, `dim b ≠ 0`, `#irreps = #classes`, `f_0 = 0`, `f_c ≠ 0`
  off the identity, `0 ≤ f_c ≤ 1/2`, `f_{c̄} = f_c`, `chiV_row`: `χ_V` is a row of the character table (the character of
  the representation `V`; the instances take the defining representation `V = ℂ² ⊂ SU(2)`), and `ages`:
  `ι(χ_V(γ_c)) = 2cos(2π f_c)` (the trace form, decision Q3), the ages of the representation whose character is that row
  (for `V` in `SU(2)`: the eigenvalues of `γ_c` on `V` are `exp(±2πi f_c)`); with the range the row determines `f`
  (`ages_unique`, `GroupHyps.ages_unique`, decision Q6). At 2T `GroupHyps` forces `χ_V = χ₂` and `f = fQ`
  (`groupHyps_2T_f_unique`); at 2O and 2I `chiV_row` also admits the Galois or outer conjugate row `2'`, the character of
  another embedding of the group in `SU(2)`: not an error, and not excluded. `Hyps` bundles the nine hypotheses at the
  paper's values (`s = sEuInv`, `e^{s₀} = ν⁻¹`, the norm `ν|G|/dim b`).
- **`hgcalOP`** (any finite `G`; `hgcalOP_of_hyps` with `Hyps`): from (G) and (H1)-(H3), (H5)-(H10), `calR T = Rop (dXg ...)`,
  i.e. `R_X|_OP = R(D_X)` with `R_ab = (1/|G|) Σ_g χ_a(g) χ_b(g⁻¹) F(g)`, `F = D_X`; and eq:hgDX entrywise,
  `(Ψ_X R)_cb = ν^{-δ_c0} D_X|_c χ_b(γ_c)/|C(γ_c)|`, with `Ψ_X` computed from the pairing of `X`.
- `HgCalOPInst.lean`: `groupHyps_2T`, `_2O`, `_2I` (every group hypothesis discharged from the certified tables; `χ_V = χ₂`,
  the defining row, `chiV_row` by `⟨3, rfl⟩`, `⟨2, rfl⟩`, `⟨1, rfl⟩`; `ι = embC`, `embCO`, `emb5C`); `hgcalOP_2T`, `_2O`, `_2I`
  (only `h : Hyps ...` remains; `D_X` the Bernoulli series of stage 5; the third conclusion is the installed matrix identity
  `Ψ_X R = (eu V^(0))^{-1/2} D_X χ̄_G⁻¹`); `hgcalOP_2T_ratFunc` (`F = K(ν)`, `ν = X`, all three conclusions);
  `hyps_satisfiable_2T`, `_2O`, `_2I`; `ob3_side_2T`, `nuX_side`; the controls at 2T: `not_groupHyps_fBad` (a wrong age
  table fails `ages`), `not_groupHyps_cooked` (the wrong table `fSw`, the ages of `{-1}` and `[4]` exchanged, with the cooked
  `χ_V = chiVSw`, which fits `ages`, fails `chiV_row`: `chiVSw_not_row`; this `GroupHyps` held before the field, the record
  `groupHyps_2T_cooked` of the stage-7 attack); and `groupHyps_2T_f_unique` (`χ_V = χ₂`, `f = fQ`).
- Controls, `HgCalOPControls.lean` (each a proved statement): `hyps_satisfiable` (the regular model satisfies all the
  hypotheses, so they are consistent); drop one hypothesis (a model of all the others in which the conclusion fails, all
  with `T = 1`): `loc_needed`, `tseng_needed`, `nat_needed`, `jk_needed`, `da_needed`, `gt_needed`, `uniq_needed` (each the
  other eight named hypotheses exactly), and `dil_needed`, which drops (H7) and also replaces its norm (it carries (H7) with
  the norm `normBG`); perturb one: `ob3_needed` ((H2) changed at one twisted triple, the pairing unchanged;
  `not_frameX_c3Bad1`), `sign_needed` (`Δ` for `Δ⁻¹`), `s0_needed` (`e^{s₀} = ν`), `dil_needed` (the norm without `ν`);
  definition level: `DeltaPre_eBG_wrong_sign`, `eBG_ne_ftil`, `DeltaSer_ne_dXg`, `one_ne_Rop_dXg`; fidelity, one control for
  every premise inside a named hypothesis (in an explicit model the hypothesis holds and its form without that premise,
  written out in the statement, is false): `fid_H3_isZ0Exp` ((H3), `IsZ0Exp`), `fid_H5_isometry`, `fid_H5_isZ0Exp` ((H5),
  the isometry, `IsZ0Exp`), `fid_H9_frameX` ((H9), `FrameX`), `fid_H10_frameX`, `fid_H10_isRMat1`, `fid_H10_isRMat2` ((H10),
  `FrameX`, `IsRMat T₁`, `IsRMat T₂`); models `z0Model`, `rModel`, `natModel`, `unitModel`, `regModel`; the two `IsZ0Exp`
  controls need `ν ≠ 1` (true at `ν = X`: `nuX_side`). Deleting a premise from its definition makes the build fail at the
  matching control (shown in a scratch copy, the plants of the fix round); the forms of (H10) without `IsRMat T₁` and
  without `IsRMat T₂` are equivalent, so either deletion fails both `fid_H10_isRMat` controls; the stage-7 attack's plant P8
  ((H10) without `IsRMat T₁`), which built before, now fails there. The equations between potentials are uninterpreted
  (all hold in `Pot = Unit`): the drop-one controls show that each named link is needed, the perturbation controls that the
  explicit data inside the links carry weight, the fidelity controls that no premise inside a link can be deleted silently;
  the truth of each link is the cited theorem. No must-fail file was added: these controls are proved negations.
- Remains informal (proposal 6.4, with its erratum): the truth of (H1)-(H10), with the flags above (S1b and S6a argued in the
  text without a citation; (H5) used without citation; (H7) not stated by Tseng; (H10) no single numbered statement; (H9),
  (H10) are M2); the fidelity of `Model` (potentials read in their own symplectic spaces, one quantisation convention); that
  `c3X` are the invariants of `X` and that `η`, `⋆` are read off them; Teleman's `E` against Givental's `R` (the sign of
  `z`); the irreducibility of the `χ_b` (decision of 11 Nov); the link of `Ψ_X R` to eq:QDEtau (prop:hgorbifold). For
  lem:hgcalOP this replaces the "not formalised: the analytic content of lem:hgcalOP" notes of stages 2-6: the chain is
  formal, its analytic inputs are the named hypotheses.
- Build (laptop, 14-15 Nov 2026, module times of the runs of stage 7 and its fix round): `HgCalOP` 29-83 s,
  `HgCalOPControls` 26-71 s, `HgCalOPInst` 29-70 s (up to about 100 s while other jobs ran); the only kernel
  certificates added are two small `decide +kernel` over the 2T table (`chiVSw_not_row`, `groupHyps_2T_f_unique`);
  0 warnings.

## Checks (outside the library)

    lake env lean checks/Axioms.lean        # #print axioms of 865 declarations: only propext, Classical.choice, Quot.sound (2 use none)
    lake env lean checks/AllAxioms.lean     # walks EVERY constant of every TypeECRC.* module (1967; 49 files, none unimported):
                                            #   only propext, Classical.choice, Quot.sound; run from this folder
    lake env lean checks/MustFailAllAxioms.lean   # must FAIL: exactly 3 "BAD AXIOMS (this file)" lines (a planted axiom,
                                            #   a theorem using it, a sorry) + the AUDIT RESULT error; same audit code
    lake env lean checks/Negations.lean     # compiles: fQ_not_const
    lake env lean checks/MustFailHg.lean    # must FAIL with exactly two "decide proved ... is false" errors
    lake env lean checks/MustFailBO.lean    # must FAIL with exactly four errors (2O): three "decide proved ... is false",
                                            #   and "unsolved goals case «6» ⊢ False" (age of [8'] set to 5/8)
    lake env lean checks/MustFailAges.lean  # must FAIL with exactly two errors "unsolved goals case «k» ⊢ False":
                                            #   2T age of [4] set to 3/4 (case «2»), 2I age of [10'] set to 7/10 (case «8»)
    lake env lean checks/from-s2/ControlC3.lean   # the abelian witness C3, with proved-false controls

Mathematica cross-checks that parse the Lean sources (through `scripts/run-wl-tc.sh`): `checks/ref/vfy-2o.wls`
(72 PASS incl. 9 controls; also parses the 2O table, class sizes and ages from main_E_backup.tex) and
`checks/ref/verify-2I.wls` (45 PASS incl. 10 controls). The older retyped references stay beside them.

`checks/retired/MustFail-s2-vacuous.lean` is kept as a record only: its failure ("failed to reduce") did not prove
falsity. Records of the work (stage reports, reviews, workflows), one folder per stage: `work/lean-s1`, `work/lean-s2`,
`work/lean-s3`, `work/lean-s4`, `work/lean-s5`, `work/lean-s6c`, `work/lean-s7`.
