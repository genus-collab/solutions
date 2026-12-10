Assumption (L) of Section 16 (label assm:E6IL, in parts/sec16-08-bounds.tex before lem:E6Ilocal)
=====================================================================================================

What it is.  The finitely many inequalities of the proof of lem:E6Ilocal(c): the validity conditions of the majorant bounds
(q <= 1/8, tau <= 1/10, |b/a| <= 1/8, w1 <= 1/8, Phi-argument <= 1/2) and Theta_p(lower end) + Theta_p(upper end) <= 1/3, at
t = 8, at the ends of the offset ranges of tab:E6Ilocal widened by 1/16 (the widening makes the Cauchy discs of radius 1/2 in
log lambda lie inside the certified ranges, referee MUST-FIX 1).  In the original runs (loc-b.wls part B4, g5-a.wls part 6)
these numbers were evaluated with Mathematica N[] to 4-5 digits, on the unwidened ranges only, not with outward rounding.
The write-up therefore states thm:E6Imain under (L).

How to certify it.  Run lr5-assmL-exact.wls (this folder; PREPARED, NOT RUN in the final write-up step, because Mathematica
runs were not authorised there).  It needs only route2/lr5/local/data/loc-bounds.m (default path inside the script; or pass
the path of the packaged copy, scripts/e6-iritani/data/route2/lr5/local/data/loc-bounds.m, as the first argument).
Expected: ALL CHECKS PASSED, 3 of 3 controls; largest validity quantity about 0.1148 (|b/a| at the upper end of p12), largest
Theta sum about 0.294 (p12).  These expectations come from scaling the logged N[] values by the exact y-dependence; if a check
FAILS, report it as it is and do not weaken it.

If the run passes, make (L) machine-certified in the text (all in writeup/parts; then rebuild with build/splice.sh):
  1. sec16-08-bounds.tex: turn \begin{assm}...\end{assm} into a lemma, e.g. \begin{lem}[the local inequalities; machine-
     certified]\label{assm:E6IL} (keeping the label, or renaming it and every \Cref to it), and replace the paragraph
     "\emph{The status of \Cref{assm:E6IL}.} ..." by one sentence: certified in exact rational arithmetic by
     lr5-assmL-exact.wls (checks, controls, sha256 of the script and of loc-bounds.m), with the margins printed by the run.
     In lem:E6Ilocal(c) delete ", under \Cref{assm:E6IL}" from the heading and say "by \Cref{assm:E6IL}" in the proof.
     In the "What is proved by hand ..." paragraph (input (i)) say that the end values are certified in exact arithmetic.
  2. sec16-01-framework.tex: first sentence ("This section proves, under one explicit numerical assumption ...") -> "This
     section proves ..."; the computer-assisted paragraph: delete "Apart from \Cref{assm:E6IL}," and the sentences on (L)
     ("\Cref{assm:E6IL} is a finite list ... under this assumption."); thm:E6Imain: delete "Assume \Cref{assm:E6IL}, and";
     the paragraph after the theorem: delete the sentence "\Cref{assm:E6IL} enters only through ... (f))."; overview (5):
     "(\Cref{lem:E6Ilocal}, under \Cref{assm:E6IL})" -> "(\Cref{lem:E6Ilocal})".
  3. sec16-07-bookkeeping.tex: lem:E6Ibook: delete "Assume \Cref{assm:E6IL}."; proof of (a): "(\Cref{lem:E6Ilocal}(c), under
     \Cref{assm:E6IL}; this is why ...)" -> "(\Cref{lem:E6Ilocal}(c); this is why ...)".
  4. sec16-10-proof.tex: delete the first sentence of the proof ("\Cref{assm:E6IL} is assumed throughout; ..."); Step 4 and
     Step 5(c): delete "under \Cref{assm:E6IL}"; cor:E6Isympl: delete "Under \Cref{assm:E6IL},"; rmk:E6Iinputs: (a) "Assumed:
     nothing is assumed" (keep the sentence on the convention for E_k); move the content of (f) into (e) as a machine-certified
     inequality and delete (f) (renumber (g) -> (f) and update the references "\Cref{rmk:E6Iinputs}(g)" in sec16-11 and
     "(e),(f)" in Step 5(c)).
  5. sec16-11-verification.tex: item (e): replace "These evaluations are the numerical evidence for \Cref{assm:E6IL} ...
     not outward-rounded." by the certified run (script name, checks, controls, hashes); package the script and its log.
  6. main-sec-e6i.tex (main.tex summary): delete "and assume the numerical inequalities (L) described below" from the theorem
     and the sentences on (L) in "What is proved and how"; then rebuild with build/splice-main.sh.
