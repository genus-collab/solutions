work/route2e7/lr7c1 -- E7 LARGE RADIUS, STAGE C1 (WORKFLOW 2, 7 Oct 2026, desktop): CERTIFIED ENCLOSURES OF THE EIGHT CRITICAL VALUES

Copied on 7 Oct 2026 from the session scratchpad folder e7lr2/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow
e7-stage-c1-enclosures (run wf_c32c27a5-5a9, task wi84l2dnv) completed: 9 agents, 0 errors, 2.1 h.  Byte-identical copy (270 files, sha256
lists compared).  BRIEF.txt = the common brief; workflow2-result.json.txt = the structured results of the nine agents.

RESULT: the E7 analogue of lem:E6Iencl (a), (b), certified for every t >= t0 = 5 (s0 = 41043/500000 > e^{-5/2}, certified by a partial sum
of the exponential series).  For each label b there is a polynomial E_b in s = e^{-t/2} with non-negative rational coefficients and all
exponents >= 2 g_b such that, for every t >= 5, the eight sets D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))) are pairwise disjoint, each
contains exactly one root of D(.; t) = Disc(u(X(t)) - Lambda e_3), these are all the roots and they are simple, and every continuous logarithm
of the root in D_b(t) on [5, infinity) equals ell1_b + 2 pi i N_b + theta_b with |theta_b| <= E_b(t) and N_b constant.
Exact bounds: c1-asm/data/e7-enclosures-t5.m, with the compact rounded-up file and its certified dominance check.
  E_b(5): C- and C+ 1.42e-5;  E2&E1 4.09e-5;  p1 6.19e-5;  E4&E5 6.27e-7;  E5&E6 2.41e-11;  p6 9.93e-16;  p7 1.89e-13.
  Certified by-products: the C-pair separation Re(ell1_1 - ell1_4) - E_1 - E_4 >= (96/25) s; every different-level pair has slack >= 3.417;
  the eight critical values are strictly ordered by modulus for every t >= 5: 4 < 1 < 3 < 3' < 2 < 2'' < 2' < 1'.
Cited inputs (as in E6): Lemma 0 of lr7/a1 (characters versus orbit sums; hand proof) and Disc(u(X')) = Delta(X') (Bourbaki VI.3.4).  The
value -27648 of the leading coefficient comes from the certified coefficient file; the enclosures also force it (c_8 = -1/prod lambda*_p).
NOT part of C1: the labels and the N_b of the continued logarithms (stage C2, the link at t1 in [5, 6]; numerically N = (5,4,4,0,4,4,4,4) in
tracker order 2, 4, 2', 1, 1', 2'', 3', 3), stability (C3), the A3 chart over the full range of offsets (stage D).

FOLDERS (each holds REPORT.txt, scripts, data/, logs/)
 c1-node   C- (label 4), C+ (label 1): node wall maps, Steps 2-4, the C-pair separation.  Final logs: c1n-a, c1n-b (t0 = 5), c1n-c (sanity).
 c1-a12    E2&E1 (3), p1 (2), p7 (2''): Steps 2-4.  Final logs: a12-a, a12-b-t5, a12-c (sanity).
 c1-quart  E4&E5 (3'), E5&E6 (2') on the quartic arm: Steps 2-4, the colliding pairs certified.  Final logs: c1q-a, c1q-b-t5, c1q-c (sanity).
 c1-a3     p6 (1'), the A3 corner: wall map from P = P' = 0 in fixed-point form, a contraction (unique fixed point); region lemma D6 (the fixed
           point is the top double root, not a lower collision); Steps 3-4.  Final logs: c1a3-a, c1a3-b, c1a3-d, c1a3-e, c1a3-c (sanity).
           NOTE: data/enc-p6-info-t1..t4.m are information files of the exploratory runs at t0 = 1..4 (enc-p6-info-t1.m comes from the failing
           run c1a3-b-t1.log).  They are not inputs of the proof (the assembly reads sha256-checked frozen files).  Exclude them when packaging
           (review finding F3).
 c1-pre    Step 1 (the Levi identities by full expansion; the E7 analogue of lem:E6Isamedisc), deg D = 8 with constant leading coefficient,
           D(0; t) != 0, Step 5 for labels on different levels, Step 6, the sanity script.  Final logs: steps156-a, -b, -c-*, -d-*.
 c1-asm    Assembly: consistency of the eight corner files (frozen with sha256), t0 = 5, Step 5 (all 28 pairs, all lifts), the root count,
           Step 6, the bounds files.  Final logs: asm-a (188 checks, 13/13 controls), asm-c, steps156-c-final, steps156-d-final.
 v-kraw    Independent: certified Krawczyk squares of the eight roots at t = 5, 11/2, 6, 7, 8, 10, 12, 15, 20, on the coefficient balls of the
           certificate (the pinned copies of the certified run).  Final logs: kr-main, kr-recheck.
 v-kraw2   Containment of the 72 squares in the assembled enclosures (exact rational intervals): all hold; sharpness up to 1 - 1.9e-10
           (label 2'' at t = 20).  Final log: kr2-main (86 checks, 14/14 controls).
 v-rev     Adversarial rigour review: no CRITICAL or MAJOR finding, eight MINOR ones (F1-F8 in REPORT.txt); all 12 final certified scripts
           re-run from unchanged copies (692 checks, 119/119 controls, data byte-identical); stress test vr-sample; vr-kraw2.

Failed runs are kept as they were: development runs (fixed; either the same check passing later, or an ill-posed check corrected or a
control rebuilt, each explained in the REPORTs) and exploratory runs below t0 = 5 (information only).  Audit of 7 Oct (main session): no check
was weakened.

RE-RUNNING: the scripts use the absolute scratchpad path of e7lr2 and/or the absolute project path; adapt them to the location block
(work/README.md) before re-running from here.  Packaging into scripts/ is done at the end (CLAUDE.md rule 11).

NOTE FOR C2: the certified tracker code is the pinned copy in work/route2e7/cert7/cluster/e7-track-final (CODE-SHA256SUMS.txt: vt-core.wl
244e714f, e7-def.wl 1e299a85), identical to the copy-back in cluster/e7-track-final.  work/route2e7/cert7/tracker holds the pre-review versions
(vt-core.wl 23ebd083, e7-def.wl 06110a83).  vt-arith.wl and the coefficient files (balls 2e660f55, exact 359e0408) are identical in all three.
