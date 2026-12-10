# The quantum McKay correspondence in type E: crepant resolution conjectures for the binary tetrahedral, octahedral and icosahedral groups

**Strand:** solutions
**Status:** Active
**Proposal issue:** #7
**Credited to:** the GENUS collaboration

## Scope

The quantum McKay correspondence for [C²/G] with G ⊂ SU(2) finite of type E: the binary tetrahedral group 2T (E6),
the binary octahedral group 2O (E7) and the binary icosahedral group 2I (E8). The project proves (with the status given
below):

- the genus-zero crepant resolution conjecture of Bryan–Gholampour for the C*-equivariant Gromov–Witten theory of
  [C²/G], in all degrees, for 2T, 2O and 2I. The method reduces the conjecture, through Tseng's quantum Riemann–Roch
  theorem and the Jarvis–Kimura description of the theory of BG, to identities for the 1-jets of exponential solutions
  of the quantum differential equation at the orbifold point, which are evaluated by symmetries, by slices on which the
  theory is that of a smaller group (2D4 inside 2T, 2T inside 2O), and by twisted periods of the mirror of Brini, Ma and
  Strachan. The binary dihedral group 2D4 (type D4, a case of Hu's theorem) is treated first, as a warm-up and an input;
- the Iritani form of the conjecture for 2T, 2O and 2I: in Iritani's Γ-integral structures, the transformation that
  identifies the two quantum D-modules is the matrix of the equivariant McKay correspondence, given by the tautological
  bundles of the G-Hilbert scheme, identically in ħ = 2ν/z. The proofs are computer-assisted, with validated
  (interval-arithmetic) trackers certified on (0, 6] and exact coefficient certificates;
- the Hard Lefschetz quantised crepant resolution correspondence in all genera for 2T, 2O and 2I, following the type-D
  argument of Brini–Ma, and with it the Gromov–Witten/Donaldson–Thomas correspondence for [C²/G] × C. This step
  imports results flagged in the text (M1–M10 of `rmk:hgstatus`); M2 and M9 are open imports (see the claim table).

Outputs:

- [`output/main.pdf`](output/main.pdf) (530 pages; source `main.tex`, `sections/`, `refs.bib`): the full account,
  Sections 1–19 and Appendices A–C (the validated trackers for E6, E7, E8). Sections 1–12 treat the general setup and
  2D4, 13–15 the genus-zero conjecture for 2T, 2O, 2I, 16–18 its Iritani form, 19 the higher-genus correspondence.
- [`output/main_summary.pdf`](output/main_summary.pdf) (45 pages; source `main_summary.tex`, `summary/`): the abridged
  version, which proves the case of 2T in full and summarises 2O, 2I, the Iritani forms and the higher-genus
  correspondence.
- `code/`: the Mathematica verification scripts cited in the PDFs (`code/scripts/`, `code/verify-*.wls` and the other
  root scripts), the Lean 4 formalisation of the calibration at the orbifold point (`code/lean/`), and the cited
  reports and notes of the working folders (`code/work/`). See [`code/README.md`](code/README.md).
- `data/`: the large inputs, stored outputs and Stanage cluster copy-backs, released in
  [genus-collab/data](https://github.com/genus-collab/data). See [`data/README.md`](data/README.md).

"The supplementary material" in the PDFs is `code/` together with the release assets, unpacked as described in
[`data/README.md`](data/README.md); every path the PDFs cite is relative to `code/`.

Related work: the type-D companion, A. Brini and J. Ma, *Integral and higher-genus quantum McKay correspondence in
type D*, [arXiv:2610.22359](https://arxiv.org/abs/2610.22359) (cited as [Brini:2026kyf] in the PDFs), whose argument
Section 19 follows; and the mirror of A. Brini, J. Ma and I. A. B. Strachan, *Dubrovin duality and mirror symmetry for
ADE resolutions* (cited as [brini2025dubrovin]).

## Contributors

Listed for the record; workshop PDFs carry no individual author names
(git history is the durable record of participation).

- Andrea Brini (University of Sheffield)

## Methodology

1. **Tools used.**
   - Claude Code (Anthropic), September–November 2026, with the Claude Opus 5 / 5.5 and Claude Fable 5.1 / 5.2
     models, including multi-agent workflows (separate author, verifier, attacker and referee agents).
   - Wolfram Mathematica 13.0 (`wolframscript`, laptop) and 13.2.1 (the Stanage cluster), for the exact computations,
     the numerical checks and the validated trackers; Perl and bash for packaging, comparison and run control.
   - Lean 4 (v4.35.0) with Mathlib (commit `56a00585`), for the formalisation of the calibration at the orbifold point.
   - The Stanage HPC cluster (University of Sheffield), for the validated trackers, the coefficient certificates and the
     thimble runs of the Iritani sections.
2. **What they were used for.** The AI tools wrote the code, ran the computations, drafted the proofs and the LaTeX,
   and checked them in repeated independent agent passes: verifier and attacker passes on each proof, workflows that
   re-derive each computer-assisted input from the stored records, and controls (deliberately wrong inputs that each
   check must reject). The research direction, the strategy of the proofs and the rulings on which inputs are allowed
   were set by A. Brini.
3. **Human verification performed.** No claim has yet been checked by a contributor independent of its originator, so
   no claim is labelled *proved (human-checked)*. Contributors who check a statement: please record it in the table
   below and change its label in the LaTeX.
4. **Archived AI transcripts:** none; see [`transcripts/README.md`](transcripts/README.md).

## Claim status

*AI-verified, awaiting human check* means: drafted and checked by AI agents and by computer-assisted checks; no
independent human check yet.

Every theorem, proposition, lemma and corollary of `main.pdf` and `main_summary.pdf` carries a label. In `main.pdf`
(293 statements): 285 *AI-verified, awaiting human check*; 6 *numerically supported* (the local inequalities and the
certificates on (0, 6] of the validated trackers, `lem:E6IL`, `lem:E7IL`, `lem:E8IL`, `thm:E6Icert`, `thm:E7Icert`,
`thm:E8Icert`); 1 *formally verified* (`lem:hgcalOP`); and `thm:jk`, the theorem of Jarvis–Kimura quoted from the
literature, which carries no label. In `main_summary.pdf` (46 statements): 45 *AI-verified, awaiting human check* and
`thm:jk`. The main claims:

| Claim (label in `main.tex`; in `main_summary.tex`) | Status | Verifier / method |
|---|---|---|
| Genus-zero conjecture for 2D4, all degrees (Sections 2–12: `thm:allorders` with `thm:lastseries`; `thm:D4main`) | AI-verified, awaiting human check | AI verifier passes; `code/verify-*.wls`, `birkhoff*.wls` (exact). The second derivation of `thm:lastseries`(iii) rests on `assm:analytic` and is not used |
| Genus-zero conjecture for 2T, all degrees (`thm:E6main`; `thm:E6main`) | AI-verified, awaiting human check | AI verifier passes; `code/scripts/e6` (exact and certified numerics) |
| Genus-zero conjecture for 2O, all degrees (`thm:E7main`; `thm:E7main`) | AI-verified, awaiting human check | AI verifier passes; `code/scripts/e7` |
| Genus-zero conjecture for 2I, all degrees (`thm:E8main`; Section 6) | AI-verified, awaiting human check | AI verifier passes; `code/scripts/e8` |
| Iritani form for 2T, 2O, 2I (`thm:E6Imain`, `thm:E7Imain`, `thm:E8Imain`; `thm:E6Iritani`, `thm:E7Iritani`, `thm:E8Iritani`) | AI-verified, awaiting human check | AI verifier and attacker workflows; `code/scripts/e6-iritani`, `e7-iritani`, `e8-iritani` (each run re-derived from the packaged layout) |
| Validated trackers certified on (0, 6] (`thm:E6Icert`, `thm:E7Icert`, `thm:E8Icert`) and the local inequalities (`lem:E6IL`, `lem:E7IL`, `lem:E8IL`) | numerically supported | interval arithmetic on Stanage, verdict "CERTIFIED (0, 6]" re-derived from the copy-backs (`verdict-recheck.sh`) |
| Calibration at the orbifold point, any finite G ⊂ SU(2) (`lem:hgcalOP`, with `eq:hgDX` for 2T, 2O, 2I) | formally verified | Lean 4 + Mathlib (`code/lean`): `eq:hgDX` proved from kernel-certified character tables; the lemma proved with the cited inputs (localisation, Tseng, Jarvis–Kimura, Givental–Teleman, …) as explicit named hypotheses, each shown to be needed. That the χ_b are the irreducible characters is not formalised |
| Higher-genus correspondence for 2T, 2O, 2I (`thm:hgmain`, `thm:hgRequal`, `cor:hgthreefold`; `thm:hgmainshort`) | AI-verified, awaiting human check | AI verifier passes; `code/scripts/hg` (18 runs, exact); rests on the imports M1–M10 of `rmk:hgstatus` |
| GW/DT correspondence for [C²/G] × C (`thm:hggwdt`) | AI-verified, awaiting human check | as in the type-D paper, §7; rests on M9 |
| Import M2: Teleman's classification over C(ν) (`rmk:hgstatus` (c)) | conjectural | argued in the text (base change of Teleman's algebraic argument), not proved here |
| Import M8: semisimplicity at the orbifold point and the identification of R_X there (`rmk:hgstatus` (c)) | conjectural | proved in the steps of `lem:hgcalOP` subject to M2 |
| Import M9: the hypotheses of the theorems composed in `thm:hggwdt` (`rmk:hgstatus` (c)) | conjectural | checked in the type-D paper, §7, and stated to be the same here |

Allowed statuses: conjectural · numerically supported · AI-verified, awaiting human check ·
proved (human-checked) · formally verified.

## Reproducing

See [`code/README.md`](code/README.md). The PDFs are built with `latexmk -pdf main.tex` and
`latexmk -pdf main_summary.tex`, with `genus.sty` from
[genus-collab/meta](https://github.com/genus-collab/meta/tree/main/latex) in this folder.
