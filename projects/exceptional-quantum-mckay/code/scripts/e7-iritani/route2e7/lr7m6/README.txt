work/route2e7/lr7m6 -- E7 IRITANI FORM, THE MAIN THEOREM (WORKFLOW 6, 8 Oct 2026, desktop)

Copied on 8 Oct 2026 from the session scratchpad folder e7lr6/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e7-main-theorem
(run wf_18addb39-e72, task wulpggw5a) completed: 4 agents, 0 errors, 3.0 h.  Byte-identical copy (74 files, sha256 lists compared).
BRIEF.txt = the common brief; workflow6-result.json.txt = the structured results of the four agents.

RESULT: THE E7 ANALOGUE OF thm:E6Imain (m6-asm/REPORT.txt section 3: statement; section 4: proof, Steps 1-6; section 5: symplecticity;
sections 6-7: labelling, inputs with their kinds, scope).
  (i) U_K = M_K as meromorphic functions on Omega = {Re h < 0} minus ((1/2)Z_{<0} u (1/3)Z_{<0}), hence identically; U_K in GL_8(Z[q, 1/q]),
      det U_K = -q^43; equivalently U Gamma_X ch_X = Gamma_Z ch_Z M_K; U continues meromorphically to C^x; every Gamma, digamma and trigonometric
      function cancels in U_K.
  (ii) U(-z)^T eta_Z U(z) = eta_X, for U the meromorphic continuation of (i) (review m1).
  No labelling choice for E7: every class of 2O is self-inverse, so the identification of the curves is forced.
FOLDERS
 m6-B    the E7 prop:E6IB: Pi = B J^X near tau = 0 (from LR7/p1 Lemma P1, thm:E7main with Tseng, uniqueness); the closed forms
         B_{r,0} = q^m Gamma(rho)^2/(2k z Gamma(-h)), B_{r,c} = -q^m w^[k,m]_c Gamma(rho + f1) Gamma(rho + f2)/(2k Gamma(-h)), rho = -h/2;
         B = Gamma(-h)^{-1} D_q D_k Xi G with a CONSTANT Xi (det Xi = -2^14 3 sqrt2; five rays on C_4, three on C_6, D_k = diag(1/(2k)));
         det B = -sqrt2 q^25 Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(1152 z Gamma(-h)^8), nonzero for every Re h < 0.
         Logs: m6B-exact (61, 16/16), m6B-num (54, 5/5; numerical), m6B-jet (50, 13/13; numerical, Pi = B J^OP through degree 4).
 m6-K    the E7 prop:E6Iidentity, prop:E6Ipred: the Gamma-reflection reductions (the E7 eq:E6IOPside, eq:E6ILRside) certified exactly two ways;
         B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K in 64/64 entries with the EXACT M_K (two routes); no root of q needed (both sides over F in
         Q(q)); determinants: A^{-1}_K holomorphic and invertible on all of Omega; the framings singular in Omega only at h = -(2n+1)/4; M_K in
         GL_8(Z[q, 1/q]), det -q^43; the framing isometries and the McKay isometry exactly.  Log: k-main (84, 20/20).
 m6-asm  Lemma E7-CONN (U = A B), Theorem E7-MAIN (i) with Steps 3-5 = the large-radius chain (LR7D5/w5-ident), Corollary E7-SYMPL (ii), the
         remarks (labelling, inputs, scope).  Logs: asm-a (97 incl. 26 controls), asm-b (22 incl. 4).
 v-rev6  adversarial review: no CRITICAL, no MAJOR, eight MINOR (m1-m8: wording of (ii); one name for Xi; add K0 (eklg-frame.wls, e7lg-fix.m) to
         the inputs list; audit by per-folder SHA256SUMS at packaging; one loose parenthesis in m6-B; reducer-refusal controls; d12 wording on
         where U1 enters; packaging).  All six final scripts re-run from byte copies with identical check lines; an independent exact re-check
         from the raw inputs (rev6-a, 85 incl. 18 controls; a fourth representation of the field) and input probes (rev6-b, 16 incl. 4).
Failed development runs are kept as they were (m6B-jet-1: a Newton stopping bug and an ill-posed control replaced; k-main-run1: absolute
numerical thresholds at |M_K| ~ e^{15 pi} replaced by relative ones, no exact check changed; asm-a-run1: a reducer bug; rev6-a runs: time limit
and a script bug).  Audit of 8 Oct (main session): no check weakened.
RE-RUNNING: the scripts hard-code scratchpad or project paths; convert them to the location block (work/README.md) before re-running from here.
