scripts/hg -- the checks behind the higher-genus correspondence for 2T, 2O, 2I (Section 19 of main_E_backup.tex, Section 10 of main.tex)
==========================================================================================================================================

WHAT IS HERE
  Eleven Mathematica files and one data file: ten files and the data file developed on 23 and 24 Oct 2026 in work/hg (the development
  copies, logs and records are there; work/hg/records holds the status-log entries, the build outputs of the drafts and the proposed
  head patches), and hg-m1.wls, developed on 9 Nov 2026 on the laptop (development copy, logs, proof and reviews in work/m1).  "The
  type-D paper" below, and "TypeDCRC" in the comments of the scripts (its source folder), is Brini and Ma, "Integral and
  higher-genus quantum McKay correspondence in type D", arXiv:2610.22359 (15 Oct 2026); the labels the scripts cite
  (prop:DX_closed, lem:rcal_nonabelian, def:stokes_typeD, lem:LRC_semisimple, prop:curve_block) are those of its source:
    hg-lib.wl        the shared library: the PASS/FAIL framework, the location of the project root (the folder above scripts/),
                     the Stirling tail S(y), the generalised Stirling tails, Tseng's series of eq:Deltafinal, Givental's factor
                     D_(w1,...), Laurent-polynomial tests.  Loaded by every script from its own folder.
    hg-tails.wls     T1-T4: the Stirling-tail identities of the two ends (orbifold columns, corner Gamma ratios, the curve block,
                     the times-C shift), exact to order z^15, in the direct and the reflected (sector S_+) forms.
    hg-stokes.wls    C0: the sector S_+ (arg hbar in the first quadrant), the collapse of the trigonometric factors, the
                     classical canonical coordinates on the partial large-radius stratum LR_C for each group, the sheets of
                     the thimbles from the columns of R(q).
    hg-op.wls GROUP  O1-O4: the orbifold end for GROUP in {e6, e7, e8}: the factorised form of B, the stored OP-side matrices of
                     the K-side records (E7, E8), B against the shipped Bclosed (E6), the leading monomials of R(q)^-1 D_q D_k Xi
                     against the non-abelian orbifold-point lemma (the consistency check of rmk:hgorbifoldcheck), the typed R(q)
                     against the certified e7-R.m (E7).
    hg-lrc.wls GROUP L1-L3: the product on LR_C from the Bryan-Gholampour structure constants eq:cres alone: block diagonal in the
                     localised basis, the curve block omega_C * omega_C = (4 nu^2 Q - 4 nu Q omega_C)/(1 - Q), its eigenvalues and
                     canonical coordinates, and the node chart (1 - w)(1 - Q/w).
    hg-lr.wls GROUP  A1-A4: the columns of A^{-1}_pred (= A^{-1}): L_kp(q) G_p/z at the isolated points, (2 W H_{-1-hbar} + pi R)/z
                     and W on the curve block, the tails, the reflected forms, and the master identity from the stored records.
    hg-curve.wls     C5a: the curve block: the curve-block equation is the hypergeometric equation of the plateau integral, the
                     saddles and the Laplace expansions of the two thimbles of the node chart.
    hg-curve2.wls    C5b, the thimble side (order hbar^-NN, NN = 5 by default, an optional argument): the two saddle expansions as
                     the columns of a formal solution in Givental's orthonormal idempotent frame, R^thim = hbar^{1/2} rho(w),
                     rho^ = 1 + O(w) unitary (rho^(-w)^T rho^(w) = 1); the calibration of non-equivariant P^1 from the recursion
                     against the Bessel asymptotics of I_0, K_0; and the exclusion of the literal reading of the type-D Prop. 6.9
                     (R_P1 at the mirror point sqrt q = 2 nu artanh sqrt Q times D: transcendental in sqrt Q, while rho^ is
                     algebraic).  Writes out/hg/hg-curve2-rho.m (read by hg-curve3) and hg-curve2-RP1.m.
    hg-curve3.wls    C5b, route (A1) (order z^NN, NN = 5 by default): the canonical calibration of the curve block as the
                     specialisation b -> a of the A_1 resolution Tot O(-2) -> P^1 with the generic torus (weights a, b): the
                     quantum product from the toric I-function, the recursion with Givental's normalisation at the two isolated
                     fixed points (the discriminant rationalised, elementary integrals, no residue at the caustic), unitarity,
                     the limit at fixed Q, and the ratio thimble/canonical = a constant diagonal with log C = S(hbar) through
                     z^5 (the Bernoulli coefficients B_2, B_4, B_6): h_+- = S(hbar), prop:hgcurveR of Section 19.  Writes
                     out/hg/hg-curve3-RC.m.  Beyond order 4 its consistency checks R3a, R3c, R3d are evaluated at exact
                     rational sample points of (b, s); the result (the limit and the ratio) is symbolic at every order.
    hg-pl.wls        P1-P2 (24 Oct 2026, M3): the two exact cases behind lem:hgthimble (the thimbles of the sector S_+, which end at
                     the zeros of Lambda, against the ray periods, which end at its poles): the toy curve Lambda = mu + 1/mu,
                     Omega_+ = i tan(pi hbar/2) Pi = ((q-1)/(q+1)) Pi, and the node chart of the curve block, 2F1(-hbar,-hbar;1;Q) =
                     (tan(pi hbar)/(2 pi)) (Omega_zz - K_{C+}), the connection formula of 2F1 at Q = 1 with its Gamma coefficients
                     reduced by the reflection formula; the closed forms of the four integrals (symbolic and by 40-digit
                     quadrature at points of the strip -1 < Re hbar < 0), the continuation of the thimbles to Re hbar > 0 where
                     the pole-to-pole integrals have their poles, and the collapse of the coefficients to one monomial in q.
    hg-m1.wls GROUP  G0, A, A2, B, C, P0, E, D (9 Nov 2026, M1): the calibration at the orbifold point, lem:hgcalOP, i.e. eq:hgDX with
                     the conjugate table chibar_G^-1, for GROUP in {e6, e7, e8} (or all), exact in Q(w)[nu, 1/nu][z] to z^4: the class
                     algebra of G, its idempotents and norms, equal to the draft's structure constants at tau = 0; Zong's recipe
                     (arXiv:1604.07270, Section 6.1) with the class sum corrected to a sum over the elements of G, so that the matrix of
                     P = D_X in the orthonormal frame is (1/|G|) sum_g chi_a(g) chi_b(g^-1) D_X(g); Psi R|_OP = nu^(-delta_c0) D_X|_c
                     chi_b(gamma_c)/|C(gamma_c)| (for 2T the printed chi_G^-1 holds only after b -> b*); unitarity; Tseng's z^0
                     prefactor (eu V^(0))^(1/2) and the isometry eta_BG -> eta_X; the covector reading from the draft's own QDE
                     (eq:eikonal, eq:sectortoidem, eq:idempotents) at lambda = nu and the homogeneity of the genus-0 three-point
                     function in 1bar (a consequence of rmk:E6Ihomog and A2); the ages, against the list of lem:hgages and the
                     eigenvalues of the natural representation 2; and (D, consistency only, at nu = 1) the leading coefficients logged by hg-op O3: it reads scripts/logs/hg-op-GROUP.log, so hg-op GROUP
                     runs first.  Not machine-checked: Tseng's theorem and the dilaton equation in all genera, the uniqueness of the
                     R-matrix (Teleman, M2); B MAIN is an identity under the covector convention for Psi, which P0 and E anchor.
                     Packaged from work/m1/final/hg-m1.wls with only its I/O layer changed (hg-lib.wl, no ROOT argument;
                     work/m1/pkg/hg-m1.diff.txt), then revised after the audit (work/m1/audit/REPORT.txt: the ages check of G0 with a
                     control, two relabelled checks and one relabelled control, the script's own sha256 in the log;
                     work/m1/r3/hg-m1.r3.diff.txt); the dictionary of conventions it cites is work/m1/final/dictionary.txt.
    data/hg-R.m      the decomposition matrices Pi = R(q) T of eq:E6IR, eq:E7IR, eq:E8IR, typed from the long draft (the E7 one
                     is checked against scripts/e7-iritani/data/route2e7/rE7/data/e7-R.m by hg-op.wls e7).

HOW TO RUN
  From the folder scripts/:   ONLY=hg-tails,hg-stokes,hg-op-e6,hg-op-e7,hg-op-e8,hg-lrc-e6,hg-lrc-e7,hg-lrc-e8,hg-lr-e6,hg-lr-e7,hg-lr-e8,hg-curve,hg-curve2,hg-curve3,hg-pl,hg-m1-e6,hg-m1-e7,hg-m1-e8 bash run-all.sh
  or one script:               bash scripts/run-wl-tc.sh 1200 scripts/hg/hg-op.wls e7 > log 2>&1
  Each script prints one PASS or FAIL line per check, its controls as "PASS  CONTROL: ..." (a deliberately wrong input that must be
  detected), a SUMMARY with the counts and the kernel messages, and ALL CHECKS PASSED or SOME CHECKS FAILED (nonzero exit).
  Nothing is written except the logs and the three .m files of scripts/out/hg written by hg-curve2 and hg-curve3 (hg-curve3 reads
  hg-curve2-rho.m: run hg-curve2 first).  Kernel time: 3 to 23 s per run for the first twelve, 123 s (hg-curve2) and 165 s
  (hg-curve3) at the default order 5, 21 s (hg-pl), 7-20 s, 9-25 s and 95-250 s (hg-m1 e6, e7, e8, laptop); hg-curve2 at order 6 takes
  884 s and is not part of the run list.  hg-m1 writes nothing but its log.

INPUTS (read in place; every one is named with its sha256 in the log)
  scripts/data/e6/e6-group-data.m, e7/e7-group-data.m, e8/e8-group-data.m              ages, characters, Cartan matrix, roots, M
  scripts/e6-iritani/data/e6i/data/e6lg-fix.m, e6lg-rays.m, e6lg-apred2.m            fixed locus, Bclosed, the predicted matrix (E6)
  scripts/e7-iritani/data/eki/data/e7lg-fix.m, scripts/e8-iritani/data/eki/data/e8lg-fix.m         fixed loci (E7, E8)
  scripts/e7-iritani/data/route2e7/lr7m6/m6-K/data/K.m, scripts/e8-iritani/data/route2e8/lr8m6/m6-K/data/K.m   the K-side records
  scripts/e7-iritani/data/route2e7/rE7/data/e7-R.m                                   the certified R_E7
  hg/data/hg-R.m                                                                     the typed R(q) of the three groups
  scripts/logs/hg-op-e6.log, hg-op-e7.log, hg-op-e8.log                              the O3 records of hg-op (read by hg-m1, part D)

THE RUNS OF 23 OCT 2026 (run-all.sh, desktop, Mathematica 13.0.0, one kernel at a time; scripts/logs/hg-*.log, SUMMARY.tsv)
  hg-tails 23 checks, 7/7 controls; hg-stokes 25, 3/3; hg-op-e6 19, 3/3; hg-op-e7 21, 2/2; hg-op-e8 19, 2/2;
  hg-lrc-e6/e7/e8 21 each, 2/2 each; hg-lr-e6 12, 3/3; hg-lr-e7 15, 3/3; hg-lr-e8 15, 3/3; hg-curve 18, 5/5; and, run later the
  same day, hg-curve2 28, 4/4; hg-curve3 27, 3/3; and, on 24 Oct 2026, hg-pl 21, 4/4; and, on 9 Nov 2026 on the laptop (Mathematica
  13.0.0, run-all.sh, one kernel at a time), hg-m1-e6 64, 17/17; hg-m1-e7 62, 15/15; hg-m1-e8 63, 15/15.
  495 checks, 95 controls, all passed, no kernel messages.  (The same scripts in work/hg/scripts gave the same counts; hg-m1 in its
  development copy work/m1/final and in the staging tree work/m1/pkg/stage gave the same check lines, and the revised hg-m1 in
  work/m1/r3/stage the same lines apart from the three added (two checks of the ages and their control) and the three relabelled.)

WHAT THE CHECKS ESTABLISH AND WHAT THEY DO NOT
  They verify the group-dependent inputs of Section 19 exactly: the Gamma content of the columns of B and of A^{-1} and their
  Stirling tails S(hbar) - log Delta_c and S(hbar) + log D_p, the product on LR_C, the Gamma class of the curve block, the sector
  data, the consistency of the thimble labelling with the orbifold-point lemma, and (hg-curve, hg-curve2, hg-curve3) the curve
  block: the thimbles of the node chart are the horizontal sections of the curve block with their saddle expansions fixed, and
  their calibration is e^{S(hbar)} times the canonical one, obtained as the specialisation of the A_1 resolution with the generic
  torus (h_+- = S(hbar), prop:hgcurveR; the former item (M5) of rmk:hgstatus); and (hg-pl) the two exact cases of rmk:hgthimblecheck,
  which illustrate lem:hgthimble (the former item (M3): the thimbles of the sector against the ray periods, by twisted homology; the
  lemma itself is proved by hand, the script checks the two cases in which every integral is a Gamma function).  The inputs of that proposition that the scripts
  take as given: Givental's normalisation at the isolated fixed points of the A_1 resolution, the toric mirror theorem for its
  quantum product (its consequences are checked as series), the specialisation of the cohomological field theory in the weights
  (Teleman's uniqueness), and the identification of the curve block of Z with the fibrewise-action theory (M6).  And (hg-m1) the
  calibration at the orbifold point, lem:hgcalOP (the former item (M1)): the change of basis to the frame of eq:hgDX, the corrected
  class sum, the z^0 prefactor, the covector reading and the ages, exactly to z^4; it takes Tseng's theorem, the dilaton equation in all genera
  and the uniqueness of the R-matrix (Teleman, M2) as given.  They do not verify the other imported steps listed in rmk:hgstatus
  (M2-M4, M6-M10).

PITFALL (recorded in hg-lib.wl)
  Under tc-launch.wls the globals args, limit, target, rest, src, tmp, res hold the launcher's values (target = the script path, a
  String); a script must not define these names.  (The first run of hg-tails.wls failed on "target".)

Files: PACKAGE.txt (every file with its sha256 and origin), MANIFEST.sha256 (every file except itself; check with
  cd scripts/hg && sha256sum -c --quiet MANIFEST.sha256).
