#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* e7lg-apex.wls : the apex normalisation A_0(0) = 1, A_k(0) = 0 (k >= 1), verified as an INDEPENDENT consistency
   check on the pinch bookkeeping of e7lg-expand.wls.

   THE STATEMENT.  In  Pi^P(sd)/Pi_0 = exp(L/z) (Sum_k A_k(sd) z^k + R_N), the terms that survive at s = 0 are exactly
   the MARGINAL ones, (a,b) = (2b, b), of relative size eps^(2b) p^(-b) = (Lambda_0 z/2)^b.  Writing
        m_b := (Lambda_0/2)^b * [eps^(2b) p^(-b)] <exp(p Sum_{a>=1} eps^a Phi_a)> ,
   the amplitude at the apex is (Sum_b m_b z^b)/R(z), where R(z) = Pi_0 / (its leading Laplace term).  So
        A_0(0) = 1 and A_k(0) = 0 for k >= 1   <==>   Sum_b m_b z^b = R(z)  exactly.
   Pi_0 is obtained here in CLOSED FORM from a Beta integral and Stirling, with no Laplace bookkeeping at all, so the
   comparison is a genuine test of the pinch side.

   WHY THE EIKONAL DOES NOT INTERFERE.  Dividing out exp(p * DeltaPhi_crit(eps)) multiplies by factors of type
   (a, b) = (Sum a_i, -r) with Sum a_i >= 2r; combined with an admissible (a', b'), a' >= 2b', the total satisfies
   a - 2b >= 4r > 0 for r >= 1.  So the eikonal removal never touches the marginal line, and m_b may be read off the
   raw average.  The same argument shows the marginal coefficients see only the TOP monomial V^(a+2) of each Phi_a,
   which by the outer matching of e7lg-expand.wls is the tau = 0 sheet's Taylor coefficient: p Phi|_top is exactly
   h log cosh(kappa v).  That is the mechanism, and it is checked here as well.

   Inputs: e7lg/e7lg-pinch-w<WMAX>.mx if present, else built from curveE7-raw.m exactly as in e7lg-expand.wls.
   Usage: e7lg-apex.wls [WMAX] [AMAX]     (defaults 7 and 6, giving b <= 3 on all three sheets).
   PASS/FAIL; exit code 1 on any failure.  Log: e7lg-apex-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
WMAX = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
AMAX = If[Length[args] >= 2, ToExpression[args[[2]]], 6];
NVmax = 2 WMAX; KOmax = WMAX;
Print["=== e7lg-apex.wls   WMAX = ", WMAX, "  (NV = ", NVmax, ", KO = ", KOmax, "),  a <= ", AMAX,
  "  so b <= ", Floor[AMAX/2]];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
sqrt2 = red[w^6 + w^42];
gauss[xx_] := Module[{y = Quiet[Check[red[xx], xx]] /. w^12 -> I},
   If[FreeQ[y, w], Quiet[Check[TimeConstrained[Factor[y, GaussianIntegers -> True], 60, Together[y]], y]],
    Quiet[Check[TimeConstrained[
       FullSimplify[ComplexExpand[Simplify[xx /. w -> Exp[I Pi/24]]], Element[{a, b, c}, Reals]], 90, y], y]]]];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];
laur[G_] := Module[{t = Together[G], num, den, e, cst, cl},
  num = red[Expand[Numerator[t]]]; den = Expand[Denominator[t]];
  e = If[FreeQ[den, V], 0, Exponent[den, V, Min]];
  cst = Expand[Cancel[den/V^e]];
  If[! FreeQ[cst, V], Return[{{}, False}]];
  cl = CoefficientList[num, V];
  {DeleteCases[Table[{i - 1 - e, Expand[cl[[i]]/cst]}, {i, Length[cl]}], {_, 0}], True}];

(* ================================================================================================
   PART A.  Pi_0 in closed form, INDEPENDENTLY of the pinch.
   At tau = 0 the sheet is Lambda = sigma * 2 cosh(kappa v), sigma = +-1, so
        Pi_0 = Int_R Lambda^h dv = sigma^h (1/kappa) Int_R (2 cosh u)^h du ,
   and the u-integral is a Beta integral: Int_R (2 cosh u)^(-2s) du = B(s,s)/2 = Gamma[s]^2/(2 Gamma[2s]).
   ================================================================================================ *)
Print[""]; Print["===== PART A: Pi_0 in closed form ====="];
(* Lambda = Lambda_0 cosh(kappa v) at tau = 0, so Pi_0 = Lambda_0^h (1/kappa) Int_R cosh(u)^h du and the branch
   factor Lambda_0^h is carried as an OPAQUE symbol L0h: it cancels against the same factor in the leading Laplace
   term, so no branch of (-2)^h is ever chosen.  The u-integral is a Beta integral. *)
cosInt[hh_] := Sqrt[Pi] Gamma[-hh/2]/Gamma[(1 - hh)/2];
Print["    Pi_0 = Lambda_0^h (1/kappa) Int_R cosh(u)^h du,   Int_R cosh(u)^h du = Sqrt[Pi] Gamma[-h/2]/Gamma[(1-h)/2]"];
Print["                                                                       = 2^-h Gamma[-h/2]^2/(2 Gamma[-h])"];
check["PART A: the two Beta/Gamma forms agree (Legendre duplication)",
  TrueQ[FullSimplify[cosInt[hh] - 2^-hh Gamma[-hh/2]^2/(2 Gamma[-hh])] == 0]];
Module[{sym},
 sym = Quiet[TimeConstrained[Integrate[Cosh[uu]^hh, {uu, -Infinity, Infinity}, Assumptions -> hh < 0], 120, $Failed]];
 If[sym === $Failed || ! FreeQ[sym, Integrate],
  Print["    (symbolic Integrate returned no closed form; the identity is checked numerically instead)"],
  Print["    symbolic Integrate returns: ", InputForm[Simplify[sym]]];
  check["PART A: symbolic Integrate agrees with Sqrt[Pi] Gamma[-h/2]/Gamma[(1-h)/2]",
   TrueQ[Simplify[sym - cosInt[hh], hh < 0] == 0]]];
 check["PART A: the Beta integral is right, numerically at h = -37/2, -5, -3/2 (35 digits)",
  And @@ Table[Module[{num},
     num = NIntegrate[Cosh[uu]^hv, {uu, -Infinity, -1, 0, 1, Infinity}, WorkingPrecision -> 35,
        PrecisionGoal -> 25, MaxRecursion -> 40];
     Abs[num - N[cosInt[hv], 35]] < 10^-20 Abs[num]], {hv, {-37/2, -5, -3/2}}]];
 check["PART A CONTROL: the same formula with h replaced by h/2 does NOT reproduce the integral, so the check is "
   <> "not vacuous",
  Module[{num, hv = -5}, num = NIntegrate[Cosh[uu]^hv, {uu, -Infinity, -1, 0, 1, Infinity},
      WorkingPrecision -> 35, PrecisionGoal -> 25, MaxRecursion -> 40];
    Abs[num - N[cosInt[hv/2], 35]] > 10^-3 Abs[num]]]];

(* R(h) := Pi_0 / (its leading Laplace term Lambda_0^h Sqrt[Pi Lambda_0/(-h k)]).  The claim is that this is the same
   universal function on all three sheets, namely Sqrt[zeta] Gamma[zeta]/Gamma[zeta+1/2] with zeta = -h/2 = -1/z. *)
Runiv[zz_] := Sqrt[zz] Gamma[zz]/Gamma[zz + 1/2];
zser = Normal[Series[Runiv[zz], {zz, Infinity, 6}]] /. zz -> -1/zc;
zcoef = Table[Simplify[SeriesCoefficient[Series[zser, {zc, 0, 6}], n]], {n, 0, 5}];
Print["    R(z) = Pi_0/(leading) = ", InputForm[Sum[zcoef[[n + 1]] zc^n, {n, 0, 5}]], " + O(z^6)"];
Print["    first four z-coefficients: ", InputForm[Take[zcoef, 4]]];
check["PART A: R(0) = 1 (the leading Laplace term IS the leading term of Pi_0)", zcoef[[1]] === 1];

(* ================================================================================================
   PART B.  The pinch expansion, its sheets and the deviations Lbar_a.  (Same machinery as e7lg-expand.wls.)
   ================================================================================================ *)
KOn[n_] := Max[0, Floor[WMAX - n/2]];
cacheFile = dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx";
If[FileExistsQ[cacheFile],
  Print[""]; Print["[", tm[], " s] reading cache ", FileNameTake[cacheFile]]; Get[cacheFile],
  Print[""]; Print["[", tm[], " s] building the pinch expansion to weight ", WMAX, " ..."];
  Module[{dvec, data, Cart, marks, Minv, orbF, orbs, roots, Praw, P1, Acoef, Sjn, uv, ddv, Wxi, uu, del, pw, dp,
    mIdx, taylorPoly, Staylor, Svals, tmul, truncS, toWc, Wdir, cf},
   dvec = {0, 0, 0, 0, a, b, c};
   data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
   orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
   uv = Table[u[i], {i, 7}]; ddv = Table[dd[i], {i, 7}]; Wxi = {-2, 3, -3, 0, 1, 0, 0};
   Praw = Get[dir <> "e7lg/curveE7-raw.m"];
   P1 = Expand[Praw /. u[0] -> 1];
   Acoef = Table[CoefficientList[Coefficient[P1, \[Lambda], jx], \[Mu]], {jx, 0, 3}];
   Sjn = Table[Expand[Sum[Acoef[[jx + 1, kx + 1]] I^kx If[n == 0, 1, kx^n], {kx, 0, Length[Acoef[[jx + 1]]] - 1}]/n!],
     {jx, 0, 3}, {n, 0, NVmax}];
   Print["[", tm[], " s] S_jn built for n <= ", NVmax];
   taylorPoly[f_, K_] := Module[{cr, ex, cv, g, idx},
     cr = CoefficientRules[f, uv];
     If[cr === {}, Return[0]];
     ex = cr[[All, 1]]; cv = cr[[All, 2]];
     idx = Join @@ Table[Flatten[Permutations /@ (PadRight[#, 7] & /@ IntegerPartitions[tot, 7]), 1], {tot, 0, K}];
     g = Table[With[{col = ex[[All, i]]},
        If[Wxi[[i]] == 0, 1 - Unitize[col - kx], Binomial[col, kx] Wxi[[i]]^Clip[col - kx, {0, Infinity}]]],
       {i, 7}, {kx, 0, K}];
     Total[Table[(cv . (Times @@ Table[g[[i, kv[[i]] + 1]], {i, 7}])) (Times @@ (ddv^kv)), {kv, idx}]]];
   Staylor = Table[taylorPoly[Sjn[[jx + 1, n + 1]], KOn[n]], {jx, 0, 3}, {n, 0, NVmax}];
   Print["[", tm[], " s] Taylor data built; order in dd per n: ", Table[KOn[n], {n, 0, NVmax}]];
   truncS[e_] := Sum[Coefficient[e, s, jx] s^jx, {jx, 0, KOmax}];
   tmul[x1_, y1_] := red[truncS[Expand[x1 y1]]];
   toWc[x1_] := x1 /. Complex[pp_, qq_] :> pp + qq w^12;
   Wdir[dv_] := Module[{lin, psum, pp, P133, y576, e1, e2, e3, e4, E2, p1sq},
     lin[wt_] := (Cart . wt) . (Minv . dv);
     psum[ws_, kx_] := red[Sum[w^Mod[-kx (wt . marks), 48] (1 + Sum[(kx s lin[wt])^jx/jx!, {jx, 1, KOmax}]), {wt, ws}]];
     pp = Table[psum[orbs[[6]], kx], {kx, 4}]; P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
     p1sq = tmul[pp[[1]], pp[[1]]];
     e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
     e3 = (tmul[p1sq, pp[[1]]] - 3 tmul[pp[[1]], pp[[2]]] + 2 pp[[3]])/6;
     e4 = (tmul[p1sq, p1sq] - 6 tmul[p1sq, pp[[2]]] + 3 tmul[pp[[2]], pp[[2]]] + 8 tmul[pp[[1]], pp[[3]]] - 6 pp[[4]])/24;
     E2 = (tmul[P133[[1]], P133[[1]]] - P133[[2]])/2;
     red[Expand[#]] & /@ {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
   uu = Wdir[dvec];
   check["PART B: the characters at s = 0 are those of the orbifold point",
    Expand[(uu /. s -> 0) - Wxi] === ConstantArray[0, 7]];
   del = uu - Wxi;
   pw = Table[NestList[tmul[#, del[[i]]] &, 1, KOmax], {i, 7}];
   mIdx = Join @@ Table[Flatten[Permutations /@ (PadRight[#, 7] & /@ IntegerPartitions[tot, 7]), 1], {tot, 0, KOmax}];
   Print["[", tm[], " s] multi-indices of degree <= ", KOmax, ": ", Length[mIdx]];
   dp = Association[Table[kv -> Fold[tmul, 1, DeleteCases[Table[pw[[i, kv[[i]] + 1]], {i, 7}], 1]], {kv, mIdx}]];
   Print["[", tm[], " s] dd-monomials along d built"];
   Svals = Table[red[Total[Map[toWc[#[[2]]] dp[#[[1]]] &, CoefficientRules[Staylor[[jx + 1, n + 1]], ddv]]]],
     {jx, 0, 3}, {n, 0, NVmax}];
   cf = Association[];
   Do[Module[{e = red[Sum[(-Lam)^jx Coefficient[Svals[[jx + 1, n + 1]], s, q], {jx, 0, 3}]]},
      If[e =!= 0, cf[{n, q}] = e]], {n, 0, NVmax}, {q, 0, KOn[n]}];
   pinchCoef = cf; pinchSupp = Sort[Keys[cf]];
   DumpSave[cacheFile, {pinchCoef, pinchSupp}];
   Print["[", tm[], " s] wrote ", FileNameTake[cacheFile]]]];

Module[{old, osupp, ocoef, common},
 old = Get[dir <> "e7lg/e7lg-inner-trans.m"];
 osupp = "support" /. Normal[old]; ocoef = "coef" /. Normal[old];
 common = Select[osupp, #[[1]] <= NVmax && #[[2]] <= KOn[#[[1]]] &];
 check["PART B CONTROL: the pinch expansion agrees with e7lg-inner-trans.m on all " <> ToString[Length[common]] <>
   " common (n,q)", And @@ Table[zeroQ[Lookup[pinchCoef, Key[nq], 0] - ocoef[nq]], {nq, common}]];
 check["PART B CONTROL is not vacuous: a corrupted coefficient IS detected",
  ! zeroQ[Lookup[pinchCoef, Key[common[[1]]], 0] + 1 - ocoef[common[[1]]]]]];

mkterms[L0_] := Select[Flatten[Table[Module[{cc = pinchCoef[nq] /. Lam -> L0 + l, n = nq[[1]], q = nq[[2]], ser},
     ser = CoefficientList[Expand[cc], l];
     Table[{n/2 + q + (jx - 1), Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]], {nq, pinchSupp}], 1],
   #[[2]] =!= 0 &];
epsC[fj_, degL_, Xlist_, am_] := Module[{Xc = PadRight[Xlist, am + 1, 0], pj},
  pj[0] = Table[If[m == 0, 1, 0], {m, 0, am}];
  Do[pj[j] = Table[rr[Sum[Xc[[i + 1]] pj[j - 1][[m - i + 1]], {i, 0, m}]], {m, 0, am}], {j, 1, degL}];
  Table[rr[Sum[fj[aa, j] pj[j][[ai - aa + 1]], {aa, 0, ai}, {j, 0, degL}]], {ai, 0, am}]];
solveSheet[terms_, wmin_, am_, L0expr_] := Module[{Fw, fj, degL, den, Xl, known},
  Fw[aa_] := Fw[aa] = Expand[Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]]];
  degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[Fw[aa], L], {aa, 0, am}], -Infinity]];
  fj[aa_, j_] := fj[aa, j] = Coefficient[Fw[aa], L, j];
  den = rr[D[Fw[0], L] /. L -> L0expr];
  Xl = {L0expr};
  Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]], {ai, 1, am}];
  {Xl, den, Fw, fj, degL}];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; kap6 = -(a - b)^2/8;
sheets = {
  <|"nm" -> "C12", "L0" -> 2, "wmin" -> 4, "kp" -> 144, "j" -> kap1, "V02" -> (a + b + 2 c)/48,
    "wd" -> 6 (a + b + 2 c), "kappa" -> 12, "sig" -> 1|>,
  <|"nm" -> "C4", "L0" -> 2, "wmin" -> 4, "kp" -> 16, "j" -> kap2, "V02" -> (a + b - 2 c)/16,
    "wd" -> 2 (a + b - 2 c), "kappa" -> 4, "sig" -> 1|>,
  <|"nm" -> "C6", "L0" -> -2, "wmin" -> 3, "kp" -> -36, "j" -> kap6, "V02" -> (a - b) sqrt2/24,
    "wd" -> 3 sqrt2 (a - b), "kappa" -> 6, "sig" -> -1|>};

(* the closed form of Pi_0 per sheet, and the check that R is universal *)
Print[""];
Do[Module[{sh = sheets[[is]], kapp, sig, L0, kp, Rsh, Rbad},
   kapp = sh["kappa"]; sig = sh["sig"]; L0 = sh["L0"]; kp = sh["kp"];
   check[sh["nm"] <> ": the pinch curvature is k = sigma kappa^2 and Lambda_0 = 2 sigma, so k/Lambda_0 = kappa^2/2 "
     <> "exactly -- this is what makes the leading Laplace term sheet-independent after normalisation",
    kp == sig kapp^2 && L0 == 2 sig];
   (* Pi_0 = L0h (1/kappa) cosInt[h];  leading Laplace term = L0h Sqrt[Pi Lambda_0/(-h k)] = L0h Sqrt[2 Pi/(-h kappa^2)] *)
   Rsh = FullSimplify[(1/kapp) cosInt[hh]/Sqrt[2 Pi/(-hh kapp^2)]];
   Print["    ", sh["nm"], ":  Lambda_0 = ", L0, ", kappa = ", kapp, ", k = ", kp,
     ";   Pi_0 = Lambda_0^h (1/", kapp, ") Sqrt[Pi] Gamma[-h/2]/Gamma[(1-h)/2]"];
   check[sh["nm"] <> ": Pi_0 / (its leading Laplace term Lambda_0^h Sqrt[Pi Lambda_0/(-h k)]) is the UNIVERSAL "
     <> "Sqrt[zeta] Gamma[zeta]/Gamma[zeta+1/2], zeta = -h/2: the same function on all three sheets, kappa and the "
     <> "branch factor Lambda_0^h both cancelling",
    TrueQ[FullSimplify[Rsh - Runiv[-hh/2], hh < 0] == 0]];
   Rbad = (1/kapp) cosInt[hh]/Sqrt[2 Pi/(hh kapp^2)];   (* Lambda_0 -> -Lambda_0 in the leading term *)
   check[sh["nm"] <> " CONTROL: flipping the sign of Lambda_0 in the leading Laplace term does NOT give R (it "
     <> "turns the square root imaginary)",
    Abs[N[Rbad /. hh -> -5, 30] - N[Runiv[5/2], 30]] > 10^-3];
   check[sh["nm"] <> ": A_0(0) = 1 -- the prefactor identity of e7lg-assemble.wls, Sqrt[s] Sqrt[Pi/(-p k)] = "
     <> "Sqrt[Pi Lambda_0/(-h k)] with p = h s/Lambda_0, so the pinch's leading term IS Pi_0's leading term",
    TrueQ[Simplify[Sqrt[ss] Sqrt[Pi/(-(hh ss/L0) kp)] - Sqrt[Pi L0/(-hh kp)], ss > 0 && hh < 0] == 0]]],
 {is, 1, Length[sheets]}];
Print["[", tm[], " s] PART A/B done"];

(* ================================================================================================
   PART C.  The marginal coefficients m_b from the pinch, and the comparison.
   ================================================================================================ *)
Print[""]; Print["===== PART C: the marginal coefficients m_b ====="];
RK[n_] := With[{m = If[n >= 0, n, -n - 1]}, Sum[(m + l)!/(l! (m - l)! (2 x)^l), {l, 0, m}]];
avgFull[G_, V02_] := Module[{lp = laur[G]},
  If[! lp[[2]], Return[$Failed]];
  Total[Map[If[OddQ[#[[1]]], 0, #[[2]] V02^(#[[1]]/2) RK[#[[1]]/2]] &, lp[[1]]]]];

(* marginals[PhiList, V02, wdv, L0, am] : m_b for b = 0 .. Floor[am/2], where PhiList[[m]] = Phi_m (m = 1..am). *)
marginals[PhiList_, V02_, wdv_, L0_, am_] := Module[{SC, pow, gc, psgn = -Sign[L0], av, res},
  SC = Table[If[m1 == 0, 0, PhiList[[m1]]], {m1, 0, am}];        (* SC[[m+1]] = [eps^m] S *)
  pow[0] = Table[If[m1 == 0, 1, 0], {m1, 0, am}];
  Do[pow[n] = Table[rr[Sum[SC[[i + 1]] pow[n - 1][[m1 - i + 1]], {i, 0, m1}]], {m1, 0, am}], {n, 1, am}];
  gc[A_] := rr[Sum[p^n/n! pow[n][[A + 1]], {n, 0, A}]];          (* [eps^A] exp(p S), Laurent in V, poly in p *)
  res = Table[Module[{G = gc[2 bb], cl, tot, pol},
      cl = laur[G];
      tot = Total[Map[If[OddQ[#[[1]]], 0, #[[2]] V02^(#[[1]]/2) RK[#[[1]]/2]] &, cl[[1]]]];
      pol = Expand[Expand[tot /. x -> psgn p wdv] p^(2 am + 2)];
      rr[(L0/2)^bb Coefficient[pol, p, 2 am + 2 - bb]]], {bb, 0, Floor[am/2]}];
  res];

phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 1, am}]];

Do[Module[{sh = sheets[[is]], nm, L0, wmin, kp, jj, terms, am, Lbar, den, Fw, fj, degL, L0expr, Phis, mm, tops,
   topPhis, mmTop, bmax, logc, kapp},
  nm = sh["nm"]; L0 = sh["L0"]; wmin = sh["wmin"]; kp = sh["kp"]; jj = sh["j"]; kapp = sh["kappa"];
  terms = mkterms[L0];
  am = Min[2 (WMAX - wmin), AMAX]; bmax = Floor[am/2];
  check[nm <> ": every layer used, to weight " <> ToString[wmin + am/2] <> ", is complete in the expansion",
   wmin + am/2 <= WMAX];
  L0expr = kp V^2 + jj/V^2;
  {Lbar, den, Fw, fj, degL} = solveSheet[terms, wmin, am, L0expr];
  check[nm <> ": the solved sheet annihilates the pinch equation through order eps^" <> ToString[am],
   And @@ (zeroQ /@ epsC[fj, degL, Lbar, am])];
  Phis = phiOf[Lbar, L0, am];
  Print["--- ", nm, "   (a <= ", am, ", b <= ", bmax, ")"];
  (* the top coefficients of Phi_a ARE the Taylor coefficients of Lambda_0 log cosh(kappa v) *)
  tops = Table[Total[Cases[laur[Phis[[aa]]][[1]], {aa + 2, cv_} :> cv]], {aa, 1, am}];
  logc = Table[L0 SeriesCoefficient[Log[Cosh[kapp vv]], {vv, 0, aa + 2}], {aa, 1, am}];
  Print["    [V^(a+2)] Phi_a         = ", InputForm[Simplify[tops]]];
  Print["    Lambda_0 [v^(a+2)] log cosh(kappa v) = ", InputForm[logc]];
  check[nm <> ": the top coefficient of Phi_a is exactly Lambda_0 [v^(a+2)] log cosh(kappa v), i.e. p Phi|_top = "
    <> "h log(Lambda_0(v)/Lambda_0): the marginal data is the tau = 0 phase and nothing else",
   And @@ Table[zeroQ[tops[[i]] - logc[[i]]], {i, Length[tops]}]];
  check[nm <> ": that check is not vacuous (some top coefficient is nonzero)", ! (And @@ (zeroQ /@ logc))];
  mm = marginals[Phis, sh["V02"], sh["wd"], L0, am];
  Print["    m_b (b = 0..", bmax, ") = ", InputForm[gauss /@ mm]];
  Print["    [z^b] R(z)            = ", InputForm[Take[zcoef, bmax + 1]]];
  check[nm <> ": THE APEX CANCELLATION -- m_b = [z^b] R(z) EXACTLY (symbolically, in a, b, c) for b = 0.."
    <> ToString[bmax] <> ": the marginal series is precisely Pi_0's own expansion, so A_0(0) = 1 and A_k(0) = 0 "
    <> "for k >= 1", And @@ Table[zeroQ[mm[[i]] - zcoef[[i]]], {i, bmax + 1}]];
  check[nm <> ": m_0 = 1, i.e. A_0(0) = 1 with the prefactor of e7lg-assemble.wls", zeroQ[mm[[1]] - 1]];
  check[nm <> ": the m_b are pure NUMBERS -- all dependence on the direction (a,b,c) cancels, as it must since "
    <> "R(z) is direction-independent", And @@ (FreeQ[Simplify[#], a | b | c] & /@ mm)];
  (* the marginal coefficients see only the top monomials *)
  topPhis = Table[tops[[aa]] V^(aa + 2), {aa, 1, am}];
  mmTop = marginals[topPhis, sh["V02"], sh["wd"], L0, am];
  check[nm <> ": m_b is unchanged when every Phi_a is replaced by its TOP monomial alone -- the marginal line sees "
    <> "only the large-V (outer) data, which is why it must reproduce Pi_0",
   And @@ Table[zeroQ[mm[[i]] - mmTop[[i]]], {i, bmax + 1}]];
  (* CONTROLS *)
  Module[{bad},
   bad = ReplacePart[Phis, 2 -> rr[Phis[[2]] + V^4]];
   check[nm <> ": CONTROL 1 -- perturbing ONE marginal coefficient ([V^4] of Phi_2, by 1) breaks the agreement",
    ! (And @@ Table[zeroQ[marginals[bad, sh["V02"], sh["wd"], L0, am][[i]] - zcoef[[i]]], {i, bmax + 1}])]];
  Module[{mmw},
   mmw = marginals[Phis, sh["V02"], sh["wd"], -L0, am];   (* wrong sign of Lambda_0: flips psgn and (L0/2)^b *)
   check[nm <> ": CONTROL 2 -- the WRONG sign of Lambda_0 (which flips both p's sign and (Lambda_0/2)^b) breaks "
     <> "the agreement", ! (And @@ Table[zeroQ[mmw[[i]] - zcoef[[i]]], {i, bmax + 1}])]];
  Module[{nonmarg, psgn = -Sign[L0]},
   nonmarg = Table[Module[{G, cl, tot, pol},
       G = Module[{SC, pow},
         SC = Table[If[m2 == 0, 0, Phis[[m2]]], {m2, 0, am}];
         pow[0] = Table[If[m2 == 0, 1, 0], {m2, 0, am}];
         Do[pow[n] = Table[rr[Sum[SC[[i + 1]] pow[n - 1][[m2 - i + 1]], {i, 0, m2}]], {m2, 0, am}], {n, 1, am}];
         rr[Sum[p^n/n! pow[n][[2 bb + 1]], {n, 0, 2 bb}]]];
       cl = laur[G];
       tot = Total[Map[If[OddQ[#[[1]]], 0, #[[2]] sh["V02"]^(#[[1]]/2) RK[#[[1]]/2]] &, cl[[1]]]];
       pol = Expand[Expand[tot /. x -> psgn p sh["wd"]] p^(2 am + 2)];
       rr[(L0/2)^bb Coefficient[pol, p, 2 am + 2 - (bb - 1)]]], {bb, 1, bmax}];
   Print["    CONTROL 3: the NON-marginal (a,b) = (2b, b-1) coefficients = ", InputForm[gauss /@ nonmarg]];
   check[nm <> ": CONTROL 3 -- substituting the NON-marginal (2b, b-1) coefficient for the marginal one does NOT "
     <> "reproduce R(z)", ! (And @@ Table[zeroQ[nonmarg[[i]] - zcoef[[i + 1]]], {i, bmax}])]]],
 {is, 1, Length[sheets]}];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
