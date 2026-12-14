# Exterior powers of the adjoint representation of E8: a short derivation by modular interpolation

**Strand:** solutions
**Status:** Active
**Proposal issue:** [genus-collab/solutions#9](https://github.com/genus-collab/solutions/issues/9)
**Credited to:** the GENUS collaboration

## Scope

For 1 ≤ k ≤ 120, the polynomial 𝔭_k ∈ ℤ[x₁,…,x₈] with χ(∧^k 𝔢₈) = 𝔭_k(χ₁,…,χ₈) in the representation ring of
E8 was determined in [arXiv:1902.04380](https://arxiv.org/abs/1902.04380) by a computation in multiprecision
floating point with rigorous rounding, whose dominant step was estimated at about 7.5 CPU-years. This project gives a
second derivation whose ten modular passes take about three minutes on one 20-core node:

- exact evaluation of the exterior characters over prime fields, through the multiplicative excellent family of
  Kumar and Shioda (arXiv:1204.1531), with the adjoint matrix of Steinberg's cross-section as a check and fallback;
- Newton interpolation along each axis on the a priori support of arXiv:1902.04380, a lower set of 950 077
  exponents;
- a Chinese remainder lift from ten 29-bit primes, made unique by a proved coefficient bound |N| < 2^266.

The result agrees coefficient by coefficient with the table of arXiv:1902.04380.

Outputs:

- [`output/main.pdf`](output/main.pdf) (source `main.tex`, `preamble.tex`, `sections/`, `refs.bib`): the note.
- [`output/main_summary.pdf`](output/main_summary.pdf) (source `main_summary.tex`, `summary/`): a two-page summary.
- `code/`: the production and benchmark packages for the Stanage cluster, the comparison with the 2019 table, and the
  small result files of the run. See [`code/README.md`](code/README.md).
- `data/`: the two binary tables (`DictFile.bin`, `SolFileE8.bin`), released in
  [genus-collab/data](https://github.com/genus-collab/data). See [`data/README.md`](data/README.md).

Related: arXiv:1902.04380 (the first computation, whose table this one reproduces), arXiv:1711.05958 (E8 spectral
curves).

## Contributors

Listed for the record; workshop PDFs carry no individual author names
(git history is the durable record of participation).

- Andrea Brini (University of Sheffield)

## Methodology

1. **Tools used.**
   - Codex (OpenAI) with GPT 6.3 Astra, December 2026, for the design and the code of the computation (production and benchmark
     packages) and the handover note.
   - Claude Code (Anthropic) with Claude Opus 5.5, December 2026, for the review of the code, the check of the
     coefficient bound and the parameter bounds, and the drafting of the LaTeX and of this folder.
   - GCC 14.3.0 with OpenMP (C++17) and Wolfram Mathematica 13.2.1 on the Stanage HPC cluster (University of
     Sheffield); GCC 13.2 and Python 3 locally.
2. **What they were used for.** The AI tools wrote the code, ran the comparison and drafted the text. The problem, the
   choice of method to pursue and the runs on Stanage were directed by A. Brini.
3. **Human verification performed.** None independent of the originator yet, so no claim is labelled *proved
   (human-checked)*. Contributors who check a statement: please record it in the table below and change its label in
   the LaTeX.
4. **Archived AI transcripts:** none; see [`transcripts/README.md`](transcripts/README.md).

## Claim status

*AI-verified, awaiting human check* means: drafted and checked by AI agents and by computer-assisted checks; no
independent human check yet.

| Claim (label in `main.tex`) | Status | Verifier / method |
|---|---|---|
| Main theorem: the coefficients, their support and bound, and agreement with arXiv:1902.04380 (`thm:main`; `thm:summain` in the summary) | AI-verified, awaiting human check | the Stanage run (job 12607152, source hash `d97ae13097b59188`); `code/comparison.csv`: 0 differences in all 120 degrees |
| Support of the coefficients (`lem:support`) | quoted | arXiv:1902.04380, Lemma 2.1 |
| Newton interpolation on a lower set (`lem:newton`) | AI-verified, awaiting human check | proof in §2 |
| Exterior characters from the root values (`lem:EF`) | AI-verified, awaiting human check | proof in §3 |
| Normalisation of the Kumar–Shioda resultant (`prop:normalisation`) | numerically supported | checked against the Steinberg evaluator at every prime and in the benchmark; forced a posteriori at every sample point by the agreement with the 2019 table (`rmk:aposteriori`) |
| The stored stencil is the adjoint matrix of Steinberg's cross-section (`hyp:stencil`) | numerically supported | same checks; its consequence det(1+zA) = E_g(z) holds a posteriori |
| Coefficient bound \|N\| < 2^266 (`thm:bound`), assuming `hyp:stencil` | AI-verified, awaiting human check | proof in §5; the arithmetic checked exactly by `code/e8-production/verify.wls`; the parameter bounds recomputed (they are at most the values used) |
| Uniqueness of the Chinese remainder lift (`cor:lift`) | AI-verified, awaiting human check | proof in §5 |

Allowed statuses: conjectural · numerically supported · AI-verified, awaiting human check ·
proved (human-checked) · formally verified.

## Reproducing

See [`code/README.md`](code/README.md). The PDFs are built with `latexmk -pdf main.tex` and
`latexmk -pdf main_summary.tex`, with `genus.sty` from
[genus-collab/meta](https://github.com/genus-collab/meta/tree/main/latex) in this folder.
