#!/usr/bin/env wolframscript
(* hg-m1.wls [GROUP] -- the calibration at the orbifold point (flag M1 of rmk:hgstatus, eq:hgDX of sec19-02), by the
   recipe of Zong, arXiv:1604.07270, Section 6.1, with the class sum corrected, for GROUP in {e6, e7, e8, all} (default all).
   The project root (the folder above scripts/) is located by hg-lib.wl; the inputs scripts/data/<g>/<g>-group-data.m and
   scripts/logs/hg-op-<g>.log are only read (each named with its sha256 in the log); nothing is written but the log.

   Conventions (dictionary.txt of the development folder, see README.txt):
     sectors c = 1..n in the order of the group data (c = 1 the untwisted sector); 1_c the fundamental classes (eq:E6Ibases);
     eta_X(1_1,1_1) = 1/(|G| nu^2), eta_X(1_g,1_k) = delta_{k, g^-1}/|C(g)| (twisted), as in the text after eq:E6Ibases;
     age_c = f1 + f2 (0 or 1);  Zong's normalised classes 1bar_c = 1_c / nu^age_c (scalar weights w_1 = w_2 = nu);
     chi[[b, c]] = chi_b(gamma_c) (rows irreps, columns classes) = the draft's character table chi_G;
     f_b = (dim b/|G|) sum_c chi_b(gamma_c^-1) 1bar_c (the central idempotent of b under 1bar_c -> class sum; eq:idempotents);
     phit_b = nu sum_c chi_b(gamma_c^-1) 1bar_c (Zong's orthonormal frame, = f_b/sqrt(eta(f_b,f_b)), sqrt = dim b/(|G| nu));
     F_c(z) = prod_k exp(sum_m (-1)^m B_{m+1}(c_k) (z/w_k)^m/(m(m+1))) with w_k = nu (Zong's P, eigenvalue on 1bar_c);
     D_c(z) of lem:hgages: log D_c = -2 sum_j B_{2j}(f_c)/(2j(2j-1)) (z/nu)^(2j-1), f_1 = 0 (typed independently);
     Rt = the matrix of P in the frame phit (Zong's R~ at t = Q = 0);  Psi[[c, b]] = eta_X(1_c, phit_b) (covector components:
     the differential of the normalised canonical coordinates, Brini-Cavalieri-Ross App. A.2.1, = the d_{tau_c} of the draft);
     M = Psi . Rt, the left side of eq:hgDX;  right sides: nu^(-delta_c1) D_c (chibar^-1)_{cb} (corrected) and
     nu^(-delta_c1) D_c (chi^-1)_{cb} (as printed).
   Series are exact polynomials in z truncated at z^4 (rule 3); the field Q(w) of the group data is exact (PolynomialRemainder
   by the cyclotomic polynomial of the data).
   Checks:  G0 group data (with the ages: the list of lem:hgages and the eigenvalues of the natural representation 2);  A the class algebra, its idempotents and norms (A2: the orbifold-point product of X from the draft's
   structure constants eq:E6cres/eq:E7Icres/eq:E8cres at tau = 0, lambda = 1, is the class algebra; E8: against ccTab);
   B the change of basis: the matrix of P in the frame phit with the corrected class sum, and Psi R|_OP against eq:hgDX;
   C unitarity;  P0 Tseng's z^0 prefactor: (eu V^(0))^(1/2), the isometry eta_BG -> eta_X, and the factor nu^(-delta_c0) of
   eq:hgDX as its inverse;  E the covector reading from the draft's OWN quantum differential equation at lambda = nu
   (eq:QDEtau, eq:eikonal, the eigenvalue table wch of eq:sectortoidem, the idempotents f_b of eq:idempotents with the
   conjugate for 2T, the pairing eq:E6IJX) and the homogeneity of the genus-0 three-point function in 1bar (a consequence of
   rmk:E6Ihomog and A2, not a test of the dilaton equation);  D the logged leading coefficients of
   hg-op (O3) (a repeat at nu = 1: sign and character convention only, not the power of nu).
   Controls: the ages of two self-inverse sectors swapped; Zong's display (10) as printed; a wrong age in one sector; nu^+1
   on the untwisted sector; a non-character row; the prefactor with the exponent flipped; the three-point function with the
   wrong degree in nu; eikonal values not
   rescaled by nu; eigenvalue rows of other irreps (for 2T: of the dual irrep, b-star); chi_G^-1 literally for 2T.
   Every check prints one PASS or FAIL line; any kernel message is a failure; nonzero exit on any failure.
   WHAT IS NOT MACHINE-CHECKED: the identification Psi R|_OP = P in the frame phit itself (Tseng's theorem, the dilaton
   equation in all genera, and the uniqueness of the R-matrix, Teleman, flag M2).  B and C verify the change of basis and
   the corrected class sum under the stated covector convention for Psi; P0 and E verify that convention and the factor
   nu^(-delta_c0) against the draft's own pairing, structure constants and QDE (z^0 level); the nu-dependence of the draft's
   structure constants is taken from rmk:E6Ihomog (degree axiom), an input of E.
   Run:  bash scripts/run-wl-tc.sh 600 scripts/hg/hg-m1.wls e6 > scripts/logs/hg-m1-e6.log 2>&1   (from the project folder)
   Packaged on 9 Nov 2026 from the development copy (work/m1/final/hg-m1.wls): only the I/O layer changed (the PASS/FAIL
   framework and the location of the root from hg-lib.wl, no ROOT argument, the summary by finish[] of hg-lib.wl); no check changed.
   Revised on 9 Nov 2026 after the audit (work/m1/audit/REPORT.txt; the change: work/m1/r3/hg-m1.r3.diff.txt): the B MAIN label
   says it is an identity under the covector convention, anchored by P0 and E (MINOR-1); G0 checks the ages against
   lem:hgages and the natural representation, with a control (MINOR-2); the E "dilaton step" check is relabelled as the
   homogeneity of the genus-0 three-point function (MINOR-3); the log prints the script's own sha256 (NOTE-8).  The other
   checks are unchanged. *)

(* the PASS/FAIL framework (chk, ctrl, section, the message log, finish) and the project root hgRoot, from hg-lib.wl *)
Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];

argv = $ScriptCommandLine;
grpArg = If[Length[argv] >= 2, argv[[2]], "all"];
root = hgRoot;
groups = Which[grpArg === "all", {"e6", "e7", "e8"}, MemberQ[{"e6", "e7", "e8"}, grpArg], {grpArg}, True, Print["FAIL  usage: hg-m1.wls [e6|e7|e8|all]"]; Exit[2]];
Print["hg-m1.wls ", grpArg, "   ", DateString[], "   Mathematica ", $Version];
Print["  root ", root];
(* the script's own sha256 (audit NOTE-8): under tc-launch.wls First[$ScriptCommandLine] is the original script path, not the
   launcher's temporary copy; hgScript of hg-lib.wl is that path *)
Print["  script ", hgScript, "  sha256 ", IntegerString[FileHash[hgScript, "SHA256"], 16, 64]];
sha[f_] := IntegerString[FileHash[f, "SHA256"], 16, 64];
getIn[rel_] := Module[{f = root <> "/" <> rel}, If[! FileExistsQ[f], Print["FAIL  input not found: ", f]; Exit[2]];
   Print["  input ", rel, "  sha256 ", sha[f]]; Get[f]];
readIn[rel_] := Module[{f = root <> "/" <> rel}, If[! FileExistsQ[f], Print["FAIL  input not found: ", f]; Exit[2]];
   Print["  input ", rel, "  sha256 ", sha[f]]; Import[f, "Text"]];

KK = 4;                                       (* order in z: z^0 .. z^4 *)
trunc[e_] := Module[{x = Expand[e]}, Sum[Coefficient[x, z, k] z^k, {k, 0, KK}]];
truncM[m_] := Map[trunc, m, {2}];

runGroup[grp_] := Module[{gd, chi, dims, clSize, cent, inv, ages, names, irr, n, Gord, cyc, nz, red, isZ, isZM, conjW, age,
    f1, f2, chibar, mm, mmZ, unit1, star, etaB, eps, etaX, etaXinv, vphi, Phi, Ftab, Dtab, Rt, RtPrinted, Psi, Mx, Xc, Yl,
    RHSc, RHSl, RHSplus, dual, logF, logD, logDeltaT, ok, txt, recs, tw, kapT, kap0, convLine, Ffun, mkRt, mkM, star2, epsOf,
    Mm, Mi, Cart, roots, mBeta, inverseW, Cmgk, C0gk, ell, ccTab, chiBad, ag2, logDeltaStd, pre, preF, eu0, D0, D0f, EBG,
    wch, etaJK, prodX, starX, eta3, dL, dL1, fX, nrm, PsiE, notConst, nonSelfDual, lemAges, b2, agesLemQ, natQ, agSw},
  section[grp <> ": inputs and group data (G0)"];
  gd = getIn["scripts/data/" <> grp <> "/" <> grp <> "-group-data.m"];
  chi = "chi" /. gd; dims = "dims" /. gd; clSize = "clSize" /. gd; cent = "centOrd" /. gd; inv = "invClass" /. gd;
  ages = "ages" /. gd; names = "classNames" /. gd; irr = "irrNames" /. gd; n = Length[names]; Gord = Total[clSize];
  cyc = "cyclotomic" /. gd;
  nz = First[Select[Range[2, 240], Expand[Cyclotomic[#, w] - cyc] === 0 &], 0];
  If[nz == 0, Print["FAIL  cyclotomic polynomial not recognised"]; Exit[2]];
  Print["  |G| = ", Gord, ", classes ", names, ", irreps ", irr, ", w = exp(2 pi i/", nz, ")"];
  red[e_List] := Map[red, e];
  red[e_] := PolynomialRemainder[Expand[e], cyc, w];
  isZ[e_List] := And @@ Map[isZ, Flatten[e]];
  isZ[e_] := Together[red[e]] === 0;
  isZM[m_] := isZ[m];        (* isZ[e_List] flattens and reduces every entry (review fix: Map at {-1} reached the atoms) *)
  conjW[p_] := red[p /. w -> w^(nz - 1)];
  chk[grp <> ": G0 the table is square, class 1 is the identity (size 1, centraliser |G|, ages {0,0}), chi(1) = dims, sum dim^2 = |G|, |class| |C| = |G|",
    Dimensions[chi] == {n, n} && names[[1]] == "1" && clSize[[1]] == 1 && cent[[1]] == Gord && ages[[1]] == {0, 0} &&
    chi[[All, 1]] == dims && Total[dims^2] == Gord && clSize cent == ConstantArray[Gord, n]];
  chk[grp <> ": G0 every twisted sector has the complementary pair (f, 1 - f), f in (0,1) (lem:hgages: G < SU(2), age 1)",
    And @@ Table[0 < ages[[c, 1]] < 1 && ages[[c, 1]] + ages[[c, 2]] == 1, {c, 2, n}]];
  (* the ages themselves (audit MINOR-2, 9 Nov 2026): the list of lem:hgages, typed from the staged
     work/writeup/parts/sec19-02-orbifold.tex l. 35-37 (identical to main_E_backup.tex lem:hgages, l. 33316-33318), and the
     eigenvalues of the natural representation 2 of G < SU(2): chi_2(gamma_c) = w^(|G| f_c) + w^(-|G| f_c) for every class *)
  lemAges = <|"e6" -> {1/2, 1/4, 1/3, 1/3, 1/6, 1/6}, "e7" -> {1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4},
     "e8" -> {1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10}|>[grp];
  b2 = Flatten[Position[irr, "2"]];
  agesLemQ[ag_] := ag[[2 ;; n, 1]] == lemAges;
  natQ[ag_] := Length[b2] == 1 && nz == Gord && dims[[First[b2]]] == 2 && ag[[1]] == {0, 0} &&
    And @@ Flatten[Table[IntegerQ[Gord ag[[c, 1]]] && isZ[chi[[First[b2], c]] - (w^(Gord ag[[c, 1]]) + w^(Gord - Gord ag[[c, 1]]))], {c, n}]];
  chk[grp <> ": G0 the ages of the group data are those of lem:hgages, f_c = " <> ToString[lemAges, InputForm] <> " (typed from sec19-02-orbifold.tex, = main_E_backup lem:hgages)",
    agesLemQ[ages]];
  chk[grp <> ": G0 the ages are the eigenvalue exponents of the natural representation 2: chi_2(gamma_c) = w^(|G| f_c) + w^(-|G| f_c) exactly in Q(w) for every class c (w = exp(2 pi i/|G|))",
    natQ[ages]];
  agSw = ages; agSw[[{2, 3}]] = ages[[{3, 2}]];
  ctrl[grp <> ": the ages of the self-inverse sectors " <> names[[2]] <> " and " <> names[[3]] <> " swapped fail both ages checks (detected)",
    inv[[2]] == 2 && inv[[3]] == 3 && ages[[2]] =!= ages[[3]] && ! agesLemQ[agSw] && ! natQ[agSw]];
  chk[grp <> ": G0 invClass is an involution with chi_b(gamma_c^-1) = conj chi_b(gamma_c) exactly in Q(w), and the inverse class has the same ages",
    Sort[inv] == Range[n] && inv[[inv]] == Range[n] &&
    And @@ Flatten[Table[isZ[chi[[b, inv[[c]]]] - conjW[chi[[b, c]]]], {b, n}, {c, n}]] &&
    And @@ Table[Sort[ages[[inv[[c]]]]] == Sort[ages[[c]]], {c, n}]];
  chibar = Map[conjW, chi, {2}];                   (* chibar[[b, c]] = chi_b(gamma_c^-1) *)
  realQ = And @@ Flatten[Table[isZ[chibar[[b, c]] - chi[[b, c]]], {b, n}, {c, n}]];
  dual = Table[First[Select[Range[n], Function[bb, And @@ Table[isZ[chi[[bb, c]] - chibar[[b, c]]], {c, n}]]], 0], {b, n}];
  Print["  all characters real: ", realQ, ";  dual irreps b -> b*: ", Thread[irr -> irr[[dual]]]];
  chk[grp <> ": G0 b -> b* (chi_b* = conj chi_b) is a well-defined involution of the irreps", FreeQ[dual, 0] && dual[[dual]] == Range[n]];
  age = Total /@ ages;                             (* 0 untwisted, 1 twisted *)

  (* ================= A: the class algebra, idempotents, norms ================= *)
  section[grp <> ": A  the class algebra (Jarvis-Kimura), idempotents and norms; 1bar_c -> class sum K_c"];
  mmZ[ch_] := Table[red[clSize[[i]] clSize[[j]]/Gord Sum[ch[[b, i]] ch[[b, j]] conjW[ch[[b, k]]]/ch[[b, 1]], {b, n}]], {i, n}, {j, n}, {k, n}];
  mm = mmZ[chi];                                   (* K_i K_j = sum_k mm[[i,j,k]] K_k  (Burnside's formula) *)
  chk[grp <> ": A the structure constants from the characters are non-negative integers, commutative, with unit K_1, and associative",
    And @@ Flatten[Map[IntegerQ[#] && # >= 0 &, mm, {3}]] && mm == Transpose[mm, {2, 1, 3}] && mm[[1]] == IdentityMatrix[n] &&
    And @@ Flatten[Table[Sum[mm[[i, j, l]] mm[[l, k, m]], {l, n}] == Sum[mm[[j, k, l]] mm[[i, l, m]], {l, n}], {i, n}, {j, n}, {k, n}, {m, n}]]];
  chk[grp <> ": A the identity coefficient of K_i K_j is |class i| delta_{j, i^-1} (the trace form theta(K_i K_j) = eta_JK)",
    And @@ Flatten[Table[mm[[i, j, 1]] == clSize[[i]] KroneckerDelta[j, inv[[i]]], {i, n}, {j, n}]]];
  If[grp === "e8",
    ccTab = "ccTab" /. gd;
    chk["e8: A the structure constants equal the class multiplication table ccTab of the group data (computed from the group elements)",
      Dimensions[ccTab] == {n, n, n} && mm == ccTab]];
  star[x_, y_] := Table[red[Sum[x[[i]] y[[j]] mm[[i, j, k]], {i, n}, {j, n}]], {k, n}];   (* product in the 1bar basis *)
  etaB = Table[KroneckerDelta[c, inv[[a]]]/(cent[[a]] nu^2), {a, n}, {c, n}];            (* eta_X in the 1bar basis *)
  etaX = Table[If[a == 1 && c == 1, 1/(Gord nu^2), If[a > 1 && c > 1, KroneckerDelta[c, inv[[a]]]/cent[[a]], 0]], {a, n}, {c, n}];
  etaXinv = Table[If[a == 1 && c == 1, Gord nu^2, If[a > 1 && c > 1, cent[[a]] KroneckerDelta[c, inv[[a]]], 0]], {a, n}, {c, n}];
  chk[grp <> ": A eta_X of eq:E6IJX (1/(|G| nu^2) untwisted, delta_{k,g^-1}/|C(g)| twisted) is, in 1bar_c = nu^-age_c 1_c, delta_{c,a^-1}/(|C(a)| nu^2) for every sector; etaXinv is its inverse",
    Together[DiagonalMatrix[nu^-age] . etaX . DiagonalMatrix[nu^-age] - etaB] == ConstantArray[0, {n, n}] && Together[etaX . etaXinv] == IdentityMatrix[n]];
  epsOf[ch_, b_] := Table[ch[[b, 1]]/Gord conjW[ch[[b, c]]], {c, n}];
  eps = Table[epsOf[chi, b], {b, n}];
  bil[x_, y_, g_] := red[x . g . y];
  chk[grp <> ": A f_b = (dim b/|G|) sum_c chi_b(gamma_c^-1) 1bar_c are orthogonal idempotents: f_b * f_b' = delta f_b",
    And @@ Flatten[Table[isZ[star[eps[[b]], eps[[bb]]] - KroneckerDelta[b, bb] eps[[b]]], {b, n}, {bb, n}]]];
  chk[grp <> ": A sum_b f_b = 1bar_1 = 1_0 (the unit)", isZ[Total[eps] - UnitVector[n, 1]]];
  chk[grp <> ": A eta_X(f_b, f_b') = delta (dim b/|G|)^2 / nu^2  (Zong's nu_alpha with Delta_b = nu^2/nu_alpha = (|G| nu/dim b)^2 the inverse norm)",
    And @@ Flatten[Table[isZ[bil[eps[[b]], eps[[bb]], etaB] - KroneckerDelta[b, bb] (dims[[b]]/Gord)^2/nu^2], {b, n}, {bb, n}]]];
  Phi = Transpose[Table[nu conjW[chi[[b, c]]], {b, n}, {c, n}]];                     (* Phi[[c, b]]: phit_b in the 1bar basis *)
  chk[grp <> ": A Zong's phit_b = nu sum_c chi_b(gamma_c^-1) 1bar_c = (|G| nu/dim b) f_b: orthonormal, eta_X(phit_a, phit_b) = delta",
    And @@ Flatten[Table[isZ[bil[Phi[[All, a]], Phi[[All, b]], etaB] - KroneckerDelta[a, b]], {a, n}, {b, n}]] &&
    And @@ Table[isZ[Phi[[All, b]] - (Gord nu/dims[[b]]) eps[[b]]], {b, n}]];
  chk[grp <> ": A phit_a * phit_b = delta (|G| nu/dim b) phit_b (Zong's display, |G| sqrt(w1 w2)/dim V)",
    And @@ Flatten[Table[isZ[star[Phi[[All, a]], Phi[[All, b]]] - KroneckerDelta[a, b] (Gord nu/dims[[b]]) Phi[[All, b]]], {a, n}, {b, n}]]];
  (* control: a non-character row *)
  chiBad = chi; chiBad[[n, n]] = chiBad[[n, n]] + 1;
  ctrl[grp <> ": a non-character row (chi_" <> irr[[n]] <> " + 1 on the last class): its f_b is not an idempotent of the class algebra (A fails)",
    ! isZ[star[epsOf[chiBad, n], epsOf[chiBad, n]] - epsOf[chiBad, n]]];

  (* ---- A2: the orbifold-point product of X from the draft's structure constants (via the proved genus-zero CRC) ---- *)
  section[grp <> ": A2  the draft's structure constants at tau = 0 (eq:E6cres type, lambda = 1) against the class algebra"];
  Mm = "Mmat" /. gd; Mi = "Minv" /. gd; Cart = "Cart" /. gd; roots = "posRoots" /. gd; mBeta = "mBeta" /. gd;
  chk[grp <> ": A2 Minv . Mmat = 1 in Q(w); the m_beta lie in [1, |G| - 1]; w is a primitive |G|-th root of unity (q^beta = w^m_beta)",
    isZM[Mi . Mm - IdentityMatrix[n - 1]] && Min[mBeta] >= 1 && Max[mBeta] <= Gord - 1 && nz == Gord];
  inverseW[p_] := Module[{g = PolynomialExtendedGCD[p, cyc, w]}, If[g[[1]] =!= 1, Print["  no inverse"]; Abort[]]; red[g[[2, 1]]]];
  ell = Table[red[Sum[(Cart . beta)[[l]] Mi[[l, g]], {l, n - 1}]], {beta, roots}, {g, n - 1}];
  Theta = Table[red[(1 + w^m) inverseW[1 - w^m]], {m, mBeta}];
  MB = Table[red[Mm . beta], {beta, roots}];
  Cmgk = Table[red[Sum[ell[[r, g]] ell[[r, k]] MB[[r, m]] Theta[[r]], {r, Length[roots]}]], {g, n - 1}, {k, n - 1}, {m, n - 1}];
  C0gk = Table[red[Sum[Mi[[i, g]] Mi[[j, k]] (-Gord Cart[[i, j]]), {i, n - 1}, {j, n - 1}]], {g, n - 1}, {k, n - 1}];
  chk[grp <> ": A2 C^m_gk(0) = sum_beta l_beta,g l_beta,k (M beta)_m Theta(q^beta) equals the class-algebra constant mm[[g,k,m]] for all twisted g, k, m (exact in Q(w))",
    And @@ Flatten[Table[isZ[Cmgk[[g, k, m]] - mm[[g + 1, k + 1, m + 1]]], {g, n - 1}, {k, n - 1}, {m, n - 1}]]];
  chk[grp <> ": A2 C^0_gk = -|G| (Minv^T C Minv)_gk equals |G| eta_X(1_g,1_k) = mm[[g,k,1]] (the unit component)",
    And @@ Flatten[Table[isZ[C0gk[[g, k]] - mm[[g + 1, k + 1, 1]]], {g, n - 1}, {k, n - 1}]]];
  Print["  so at lambda = nu (rmk:E6Ihomog: C^m ~ nu, C^0 ~ nu^2) 1_g * 1_k = nu sum_m mm 1_m + nu^2 mm[[g,k,1]] 1_0, i.e. 1bar_c -> K_c is a ring isomorphism"];

  (* ================= B: Zong's recipe with the corrected class sum ================= *)
  section[grp <> ": B  Psi R|_OP from Zong's recipe (corrected class sum) against eq:hgDX"];
  logF[{a1_, a2_}] := Sum[(-1)^m (BernoulliB[m + 1, a1] + BernoulliB[m + 1, a2]) (z/nu)^m/(m (m + 1)), {m, 1, KK}];
  logD[f_] := -2 Sum[BernoulliB[2 j, f]/(2 j (2 j - 1)) (z/nu)^(2 j - 1), {j, 1, Ceiling[KK/2]}];
  logDeltaT[{a1_, a2_}] := Sum[((k - 1)!/nu^k) (BernoulliB[k + 1, a1] + BernoulliB[k + 1, a2]) z^k/(k + 1)!, {k, 1, KK}];
  Ffun[ag_] := Table[trunc[Normal[Series[Exp[logF[ag[[c]]]], {z, 0, KK}]]], {c, n}];
  Ftab = Ffun[ages];
  Dtab = Table[trunc[Normal[Series[Exp[logD[ages[[c, 1]]]], {z, 0, KK}]]], {c, n}];
  chk[grp <> ": B Zong's eigenvalue F_z(c) (w_k = nu, both ages) equals D_X|_c of lem:hgages to z^4, for every sector",
    And @@ Table[Together[Ftab[[c]] - Dtab[[c]]] === 0, {c, n}]];
  chk[grp <> ": B ... and equals 1/Delta_c of the series part of eq:Deltafinal with the draft's s_k of eq:sk (lambda = nu) to z^4; the untwisted one is Givental's exp(-2 S(nu/z))",
    And @@ Table[Together[Ftab[[c]] - trunc[Normal[Series[Exp[-logDeltaT[ages[[c]]]], {z, 0, KK}]]]] === 0, {c, n}] &&
    Together[Ftab[[1]] - trunc[Normal[Series[Exp[-2 Sum[BernoulliB[2 j]/(2 j (2 j - 1)) (z/nu)^(2 j - 1), {j, 1, 2}]], {z, 0, KK}]]]] === 0];
  (* the standard coefficients of c = e_T^-1 for a line of weight nu: log(1/(nu + x)) = -log nu + sum_k s_k x^k/k!, s_k = (-1)^k (k-1)!/nu^k *)
  logDeltaStd[{a1_, a2_}] := Sum[((-1)^k (k - 1)!/nu^k) (BernoulliB[k + 1, a1] + BernoulliB[k + 1, a2]) z^k/(k + 1)!, {k, 1, KK}];
  chk[grp <> ": B the s_k are those of log(1/(nu + x)) (series of the inverse Euler class of a line of weight nu), and with them the series part of Tseng's Delta IS F_c = D_X|_c (P = Delta_{>0}, the direction of Z_X = Delta^ Z_BG); eq:sk has the opposite sign for k >= 1",
    Together[trunc[Normal[Series[-Log[1 + x/nu], {x, 0, KK}]] /. x -> z] -       (* -log(1 + x/nu) = log(1/(nu + x)) + log nu *)
        Sum[((-1)^k (k - 1)!/nu^k) z^k/k!, {k, 1, KK}]] === 0 &&
    And @@ Table[Together[Ftab[[c]] - trunc[Normal[Series[Exp[logDeltaStd[ages[[c]]]], {z, 0, KK}]]]] === 0, {c, n}]];
  chk[grp <> ": B log F_c is odd in z (F_c(-z) F_c(z) = 1 to z^4)", And @@ Table[Together[trunc[Ftab[[c]] (Ftab[[c]] /. z -> -z)] - 1] === 0, {c, n}]];
  (* the matrix of P in the frame phit: Rt with Phi . Rt = diag(F) . Phi (Phi invertible by the orthonormality above) *)
  mkRt[ch_, F_] := Table[red[Sum[clSize[[c]]/Gord ch[[a, c]] conjW[ch[[b, c]]] F[[c]], {c, n}]], {a, n}, {b, n}];     (* corrected: (1/|G|) sum over ELEMENTS *)
  Rt = mkRt[chi, Ftab];
  RtPrinted = Table[red[1/Gord Sum[chi[[b, c]] conjW[chi[[a, c]]] Ftab[[c]], {c, n}]], {a, n}, {b, n}];          (* Zong (10) as printed: (1/|G|) sum over CLASSES *)
  chk[grp <> ": B the corrected display, Rt_ab = (1/|G|) sum_{g in G} chi_a(g) chi_b(g^-1) F(g), is the matrix of P in the frame phit: Phi . Rt = diag(F) . Phi (to z^4, exact)",
    isZM[truncM[Phi . Rt - DiagonalMatrix[Ftab] . Phi]]];
  chk[grp <> ": B Rt is symmetric (F(g) = F(g^-1) for G < SU(2)), so the order of the indices in display (10) does not matter here",
    isZM[Rt - Transpose[Rt]]];
  ctrl[grp <> ": Zong's display (10) as printed, (1/|G|) sum over CONJUGACY CLASSES, is not the matrix of P (detected)",
    ! isZM[truncM[Phi . RtPrinted - DiagonalMatrix[Ftab] . Phi]]];
  chk[grp <> ": B at z = 0 the corrected Rt is the identity (P(0) = 1)", isZM[(Rt /. z -> 0) - IdentityMatrix[n]]];
  vphi = Table[nu^(1 - age[[c]]) conjW[chi[[b, c]]], {c, n}, {b, n}];        (* phit_b in the basis 1_c (vector components) *)
  chk[grp <> ": B the vector components of phit_b in the basis 1_c are nu^(1 - age_c) chi_b(gamma_c^-1) (Phi rescaled)", isZM[vphi - DiagonalMatrix[nu^-age] . Phi]];
  Psi = Map[red, etaX . vphi, {2}];                  (* Psi[[c, b]] = eta_X(1_c, phit_b): covector components *)
  mkM[R_] := Map[red, truncM[Psi . R], {2}];
  Mx = mkM[Rt];
  Xc = Table[chi[[b, c]]/cent[[c]], {c, n}, {b, n}];      (* candidate (chibar)^-1 *)
  Yl = Table[chibar[[b, c]]/cent[[c]], {c, n}, {b, n}];   (* candidate chi^-1 *)
  chk[grp <> ": B (chibar_G)^-1 has entries chi_b(gamma_c)/|C(gamma_c)| and chi_G^-1 has entries chi_b(gamma_c^-1)/|C(gamma_c)| (verified as products = 1)",
    isZM[chibar . Xc - IdentityMatrix[n]] && isZM[chi . Yl - IdentityMatrix[n]]];
  RHSc = Table[nu^(-KroneckerDelta[c, 1]) Dtab[[c]] Xc[[c, b]], {c, n}, {b, n}];
  RHSl = Table[nu^(-KroneckerDelta[c, 1]) Dtab[[c]] Yl[[c, b]], {c, n}, {b, n}];
  RHSplus = Table[nu^(KroneckerDelta[c, 1]) Dtab[[c]] Xc[[c, b]], {c, n}, {b, n}];
  chk[grp <> ": B MAIN  Psi R|_OP = (eu V^(0))^(-1/2) D_X (chibar_G)^-1, entry (c, b) = nu^(-delta_c0) D_X|_c chi_b(gamma_c)/|C(gamma_c)|, exactly to z^4 (identity under the covector convention Psi = eta_X(1_c, phit_b); anchored by P0 and E)",
    isZM[Mx - RHSc]];
  chk[grp <> ": B eq:hgDX as printed (chi_G^-1) agrees with Psi R|_OP exactly when all characters are real, and otherwise after relabelling the columns b -> b* (dual irrep)",
    If[realQ, isZM[Mx - RHSl], (! isZM[Mx - RHSl]) && isZM[Mx - RHSl[[All, dual]]]]];
  Print["  FINDING (", grp, "): eq:hgDX with chi_G^-1 literally (column b = the idempotent f_b of eq:idempotents) holds: ", isZM[Mx - RHSl],
    If[realQ, "  (all characters real)", "  -- it holds with chibar_G^-1 = (chi_G^-1)^* , or with column b read as f_{b*}"]];
  chk[grp <> ": B the vector form eta_X^-1 Psi R|_OP has entries nu^(+delta_c0) D_X|_c chi_b(gamma_c^-1): the 'naive translation' (nu on the untwisted sector) is the vector, not the covector, form",
    isZM[truncM[etaXinv . Mx] - Table[nu^(KroneckerDelta[c, 1]) Dtab[[c]] chibar[[b, c]], {c, n}, {b, n}]]];
  ctrl[grp <> ": nu^(+1) in place of nu^(-1) on the untwisted sector of eq:hgDX does not equal Psi R|_OP (detected)", ! isZM[Mx - RHSplus]];
  ag2 = ages; ag2[[2]] = {ages[[2, 1]] + 1/12, ages[[2, 2]] - 1/12};
  ctrl[grp <> ": a wrong age in one sector (" <> names[[2]] <> ": f -> f + 1/12, complement kept) in Zong's F: Psi R|_OP differs from eq:hgDX (detected)",
    ! isZM[mkM[mkRt[chi, Ffun[ag2]]] - RHSc]];
  ctrl[grp <> ": Zong's display (10) as printed gives Psi R|_OP different from eq:hgDX in both readings (detected)",
    Module[{Mp = mkM[RtPrinted]}, ! isZM[Mp - RHSc] && ! isZM[Mp - RHSl]]];
  ctrl[grp <> ": a non-character row in the recipe: Psi R|_OP differs from the right side built from the same table (detected)",
    Module[{psiB, MB2, XB}, psiB = Map[red, etaX . Table[nu^(1 - age[[c]]) conjW[chiBad[[b, c]]], {c, n}, {b, n}], {2}];
      MB2 = Map[red, truncM[psiB . mkRt[chiBad, Ftab]], {2}]; XB = Table[chiBad[[b, c]]/cent[[c]], {c, n}, {b, n}];
      ! isZM[MB2 - Table[nu^(-KroneckerDelta[c, 1]) Dtab[[c]] XB[[c, b]], {c, n}, {b, n}]]]];

  (* ================= C: unitarity ================= *)
  section[grp <> ": C  unitarity (symplecticity)"];
  chk[grp <> ": C Rt(-z)^T Rt(z) = 1 to z^4 in the orthonormal frame phit (bilinear transpose, no conjugation)",
    isZM[truncM[Transpose[Rt /. z -> -z] . Rt] - IdentityMatrix[n]]];
  chk[grp <> ": C in the flat basis 1_c: M(-z) M(z)^T = eta_X and M(z)^T eta_X^-1 M(-z) = 1 to z^4 (M = Psi R|_OP)",
    isZM[truncM[(Mx /. z -> -z) . Transpose[Mx]] - etaX] && isZM[truncM[Transpose[Mx] . etaXinv . (Mx /. z -> -z)] - IdentityMatrix[n]]];
  ctrl[grp <> ": Zong's display (10) as printed is not unitary (detected)",
    ! isZM[truncM[Transpose[RtPrinted /. z -> -z] . RtPrinted] - IdentityMatrix[n]]];
  ctrl[grp <> ": the nu^(+1) form is not symplectic for eta_X (detected; it is the vector form, symplectic for eta_X^-1, so this restates the covector convention and is not evidence for it: see P0 and E)",
    ! isZM[truncM[(RHSplus /. z -> -z) . Transpose[RHSplus]] - etaX]];

  (* ================= P0: Tseng's z^0 prefactor ================= *)
  section[grp <> ": P0  the z^0 prefactor of Tseng's Delta (eq:Deltafinal) and the factor (eu V^(0))^(-1/2) of eq:hgDX"];
  pre = Table[nu^Total[1/2 - ages[[c]]], {c, n}];        (* lambda^{sum over the eigenlines of (1/2 - age)}, lambda = nu *)
  eu0 = Table[nu^Count[ages[[c]], 0], {c, n}];           (* eu(V^(0)): weight nu on each gamma_c-invariant line of V *)
  Print["  prefactor ", pre, ";  eu(V^(0)) ", eu0];
  chk[grp <> ": P0 the prefactor is nu on the untwisted sector and 1 on every twisted one, i.e. (eu V^(0))^(1/2) (pre^2 = eu(V^(0)), computed from the ages)",
    pre == nu^(1 - age) && Together[pre^2 - eu0] == ConstantArray[0, n]];
  etaJK = "etaJK" /. gd;
  D0 = DiagonalMatrix[pre];
  chk[grp <> ": P0 the group data's etaJK (the Jarvis-Kimura pairing of BG) is delta_{c,a^-1}/|C(a)|, and Delta_0 = diag(prefactor) is an isometry (H, eta_BG) -> (H, eta_X): Delta_0 eta_X Delta_0 = eta_BG",
    etaJK == Table[KroneckerDelta[c, inv[[a]]]/cent[[a]], {a, n}, {c, n}] && Together[D0 . etaX . D0 - etaJK] == ConstantArray[0, {n, n}]];
  D0f = DiagonalMatrix[nu^-(1 - age)];
  ctrl[grp <> ": the prefactor with the exponent sign flipped (nu^-1 on the untwisted sector) is not an isometry eta_BG -> eta_X (detected)",
    Together[D0f . etaX . D0f - etaJK] =!= ConstantArray[0, {n, n}]];
  EBG = Table[conjW[chi[[b, c]]], {c, n}, {b, n}];        (* the orthonormal idempotent frame of BG (JK) in the basis 1_c *)
  chk[grp <> ": P0 the BG frame e_b = sum_c chi_b(gamma_c^-1) 1_c is eta_BG-orthonormal, and Delta_0 e_b = phit_b (the frame of Z_I, vector components vphi)",
    isZ[Transpose[EBG] . etaJK . EBG - IdentityMatrix[n]] && isZ[D0 . EBG - vphi]];
  chk[grp <> ": P0 Psi|_{z=0} = eta_X Delta_0 E_BG = Delta_0^-1 eta_BG E_BG, with eta_BG E_BG = (chibar_G)^-1: the factor nu^(-delta_c0) of eq:hgDX is Delta_0^-1 = (eu V^(0))^(-1/2), from lowering the index with eta_X",
    isZ[Psi - Inverse[D0] . etaJK . EBG] && isZ[etaJK . EBG - Xc] && isZ[(RHSc /. z -> 0) - Inverse[D0] . Xc]];

  (* ================= E: the draft's own QDE at lambda = nu ================= *)
  section[grp <> ": E  the covector reading from the draft's QDE (eq:QDEtau, eq:eikonal) at lambda = nu, and the homogeneity of the genus-0 three-point function"];
  wch = "wch" /. gd;
  chk[grp <> ": E the group data's wch (the draft's eigenvalue table, eq:sectortoidem / eq:E6w) is |c| chi_b(gamma_c)/dim b, with pairwise distinct rows",
    isZ[wch - Table[clSize[[c]] chi[[b, c]]/dims[[b]], {b, n}, {c, n}]] && Length[DeleteDuplicates[Map[red, wch, {2}]]] == n];
  (* the product at lambda = nu in the basis 1_c, from the draft's constants (A2) scaled as in rmk:E6Ihomog; C^gamma_{0k} = delta *)
  prodX = Table[Which[a == 1, UnitVector[n, b], b == 1, UnitVector[n, a], True,
      Prepend[nu Cmgk[[a - 1, b - 1]], nu^2 C0gk[[a - 1, b - 1]]]], {a, n}, {b, n}];
  starX[x_, y_] := red[Sum[x[[a]] y[[b]] prodX[[a, b]], {a, n}, {b, n}]];
  eta3 = Table[red[prodX[[a, b]] . etaX[[All, c]]], {a, n}, {b, n}, {c, n}];
  chk[grp <> ": E with the draft's constants at lambda = nu and eta_X of eq:E6IJX, (H, star, eta_X) is a commutative Frobenius algebra: eta_X(1_a * 1_b, 1_c) = eta_X(1_a, 1_b * 1_c) for all sectors",
    isZ[prodX - Transpose[prodX, {2, 1, 3}]] && isZ[Table[eta3[[a, b, c]] - eta3[[b, c, a]], {a, n}, {b, n}, {c, n}]]];
  chk[grp <> ": E homogeneity of the genus-0 three-point function in 1bar (consequence of rmk:E6Ihomog and A2): <1bar_a,1bar_b,1bar_c>_X = nu^-2 <1_a,1_b,1_c>_BG, i.e. nu^-2 sum_m mm[a,b,m] eta_BG[m,c], for all sectors",
    isZ[Table[nu^-(age[[a]] + age[[b]] + age[[c]]) eta3[[a, b, c]] - nu^-2 Sum[mm[[a, b, m]] etaJK[[m, c]], {m, n}], {a, n}, {b, n}, {c, n}]]];
  ctrl[grp <> ": homogeneity of the genus-0 three-point function in 1bar with the wrong degree (nu^-1 per insertion, nu^-3 at three points, in place of nu^-2) does not give the 3-point function of X (detected; differs from the check by a power of nu, a degree control only)",
    ! isZ[Table[nu^-(age[[a]] + age[[b]] + age[[c]]) eta3[[a, b, c]] - nu^-3 Sum[mm[[a, b, m]] etaJK[[m, c]], {m, n}], {a, n}, {b, n}, {c, n}]]];
  dL[b_] := Prepend[nu wch[[b, 2 ;; n]], 1];               (* d_c L_b at lambda = nu; d_0 L = 1 by the string equation *)
  chk[grp <> ": E for every b, d_c L_b = nu^age_c w^(b)_c solves the eikonal system eq:eikonal (d_g L d_h L = C^0_gh + sum_k C^k_gh d_k L) with the constants at lambda = nu; the n rows are distinct, so these are all its solutions",
    isZ[Table[dL[b][[g]] dL[b][[h]] - prodX[[g, h]] . dL[b], {b, n}, {g, n}, {h, n}]]];
  dL1[b_] := Prepend[wch[[b, 2 ;; n]], 1];
  ctrl[grp <> ": the eikonal values not rescaled by nu (those of lambda = 1) do not solve eq:eikonal at lambda = nu (detected)",
    ! isZ[Table[dL1[b][[g]] dL1[b][[h]] - prodX[[g, h]] . dL1[b], {b, n}, {g, n}, {h, n}]]];
  fX[b_] := Table[dims[[b]]/Gord conjW[chi[[b, c]]] nu^-age[[c]], {c, n}];     (* f_b of eq:idempotents (conjugate for 2T), basis 1_c *)
  chk[grp <> ": E the draft's idempotent f_b (with the conjugate character, main_E_backup 4325) is the eigenvector of the solution labelled b by eq:sectortoidem: 1_g * f_b = d_g L_b f_b",
    isZ[Table[starX[UnitVector[n, g], fX[b]] - dL[b][[g]] fX[b], {b, n}, {g, n}]]];
  ctrl[grp <> ": f_b with the eigenvalue row of the next irrep (cyclically) is not an eigenvector pair (detected)",
    ! isZ[Table[starX[UnitVector[n, g], fX[b]] - dL[Mod[b, n] + 1][[g]] fX[b], {b, n}, {g, n}]]];
  If[! realQ,
    ctrl[grp <> ": f_b with the eigenvalue row of the dual irrep b* (the reading chi_b(gamma_c^-1) of the label) is not an eigenvector pair (detected)",
      ! isZ[Table[starX[UnitVector[n, g], fX[b]] - dL[dual[[b]]][[g]] fX[b], {b, n}, {g, n}]]]];
  nrm = Table[red[fX[b] . etaX . fX[b]], {b, n}];
  chk[grp <> ": E eta_X(f_b, f_b) = (dim b/(|G| nu))^2 with eta_X of eq:E6IJX",
    isZ[nrm - Table[(dims[[b]]/(Gord nu))^2, {b, n}]]];
  PsiE = Table[dims[[b]]/(Gord nu) dL[b][[c]], {c, n}, {b, n}];   (* the gradient of the b-th asymptotic solution, normalised by sqrt(eta_X(f_b,f_b)) *)
  chk[grp <> ": E MAIN the normalised gradients sqrt(eta_X(f_b,f_b)) d_c L_b (covector components of the asymptotic solutions of eq:QDEtau) equal eq:hgDX at z = 0 with nu^-1 on the untwisted sector and (chibar_G)^-1, and equal B's Psi = eta_X(1_c, phit_b)",
    isZ[PsiE - (RHSc /. z -> 0)] && isZ[PsiE - Psi]];
  ctrl[grp <> ": the nu^(+1) form at z = 0 differs from the normalised gradients (detected)", ! isZ[PsiE - (RHSplus /. z -> 0)]];
  If[! realQ,
    ctrl[grp <> ": eq:hgDX with chi_G^-1 literally (column b = f_b) differs from the normalised gradients at z = 0 (detected)",
      ! isZ[PsiE - (RHSl /. z -> 0)]]];

  (* ================= D: the logged thimble data of hg-op (O3) ================= *)
  section[grp <> ": D  the leading coefficients of hg-op O3 (scripts/logs/hg-op-" <> grp <> ".log) against eq:hgDX (consistency, not part of the proof)"];
  txt = readIn["scripts/logs/hg-op-" <> grp <> ".log"];
  recs = StringCases[txt, RegularExpression["b = (\\S+):\\s+kappa \\(chi_b\\(c\\)\\) = [\\s\\S]*?-> (constant ([^;]*)|not constant);\\s+kappa \\(chi_b\\(c\\^-1\\)\\) -> (constant ([^;]*)|not constant);\\s+untwisted kappa_0 = (\\S+)"] :>
     {"$1", "$2", "$3", "$4", "$6"}];
  num[s_] := Module[{t = StringCases[s, RegularExpression["-?[0-9]+\\.[0-9]+"]]}, If[t === {}, Indeterminate, ToExpression[First[t]]]];
  convLine = StringCases[txt, RegularExpression["consistent convention: (\\S+)"] :> "$1"];
  Print["  parsed ", Length[recs], " thimble records: ", Map[{#[[1]], #[[2]], #[[4]], #[[5]]} &, recs]];
  chk[grp <> ": D the log of hg-op " <> grp <> " ends with ALL CHECKS PASSED and has one O3 record per irrep",
    StringContainsQ[txt, "ALL CHECKS PASSED"] && Sort[recs[[All, 1]]] == Sort[irr]];
  kapT = num /@ recs[[All, 3]]; kap0 = num /@ recs[[All, 5]];
  chk[grp <> ": D for every thimble b: v_b(c)|C(gamma_c)|/chi_b(gamma_c) = -1 on the twisted sectors and v_b(0)|G|/dim b = +1 (logged, 8 digits)",
    And @@ Map[StringStartsQ[#, "constant"] &, recs[[All, 2]]] && Max[Abs[kapT + 1]] < 10^-6 && Max[Abs[kap0 - 1]] < 10^-6];
  chk[grp <> ": D the logged character convention is chi_b(gamma_c) (that of (chibar_G)^-1, the corrected form)", convLine === {"chi_b(gamma_c)"}];
  notConst = Sort[Select[recs, StringStartsQ[#[[4]], "not"] &][[All, 1]]];
  nonSelfDual = Sort[irr[[Select[Range[n], dual[[#]] =!= # &]]]];
  chk[grp <> ": D the reading chi_b(gamma_c^-1) is logged as not constant exactly for the irreps with b* != b " <> ToString[nonSelfDual, InputForm] <> " (none for real tables)",
    notConst === nonSelfDual];
  ctrl[grp <> ": D the parsed constants discriminate: twisted kappa = +1 (the opposite sign) is not what the log says (detected)",
    ! (Max[Abs[kapT - 1]] < 10^-6)];
  Print["  NOTE: the hg-op data are at nu = 1 (hg-op-e6.log: 'Bclosed ... at nu = 1'); D repeats O3's sign and character convention",
    " and does not test the power of nu (that is P0 and E)."];
 ];

Scan[runGroup, groups];

Print[""]; Print["  messages: ", Length[$msgLog], " ", $msgLog];
chk["no kernel messages during the run (any message, e.g. from Series, PolynomialRemainder or Inverse, is a failure)", $msgLog === {}];
finish["hg-m1.wls"];
