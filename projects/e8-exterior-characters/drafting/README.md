# Drafting notes

The computation was designed and run first, and documented by the originator in a handover note
(`E8_Kumar_Shioda_handover.md`, 14 December 2026). The note is not included here; its content is in `../main.tex`
and in `../code/e8-production/README.md`. The LaTeX was then drafted from the note, the code and arXiv:1902.04380.

Points the drafting found and the text records:

- the normalisation of the Kumar–Shioda resultant at the identity (`prop:normalisation`) and the identification of
  the stored stencil with the adjoint matrix of Steinberg's cross-section (`hyp:stencil`) are used by the code but not
  proved; both are labelled *numerically supported*, and `rmk:aposteriori` explains why the agreement with the 2019
  table confirms them at every point used;
- the bounds on the section parameters, recomputed as sums of absolute values of coefficients, are
  (3, 10, 30, 21, 10, 5, 2, 7); the code uses the larger (3, 12, 40, 21, 10, 5, 2, 7), which is still valid;
- each entry of the stencil occurs once, so the Frobenius sum in `verify.wls` is the correct bound.
