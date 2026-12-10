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
(* e7lg-remainder-c46.wls : the (T1)/(T2) remainder test of e7lg-remainder.wls (frozen at run 15, NOT modified)
   extended from the C12 sheet to C4 and C6.

   STAGE T below is STAGE 2 of the frozen script with its numerics unchanged -- 60-digit fixed precision, the same
   Laurent (DFT) recovery of the phase, the same bump contour V_0/2 -> V_c -> 2 V_0 through the exact saddle, the same
   ladder |p| = 10^2..10^5.5 with beta_0..beta_3 fitted at the four largest |p| and the remainder tested at the four
   smallest, the same 5-point stencil in a with step 10^-12, the same three controls -- parametrised by the sheet.
   The sheet-dependent inputs are Lambda_0, k, j(a,b,c), the minimal pinch weight wmin, and THE SIGN OF p:

       p = h s/Lambda_0 with Re h < 0,  i.e.  p = -Sign[Lambda_0] |p| :   p < 0 on C12 and C4 (Lambda_0 = +2),
                                                                           p > 0 on C6 (Lambda_0 = -2, k = -36, j < 0).

   The model half-line integral is (1/2) Sqrt[Pi/A] exp(-2 Sqrt[A B]) with A = -p k, B = -p j, both of positive real
   part on the cone with THIS sign of p.  The form 2 p Sqrt[k j] of the exponent is right only where p < 0 and has the
   WRONG sign on C6.  The sign is CHECKED, not assumed (STAGE S, run first on C6): at eps -> 0 the quadrature must
   reproduce the model integral on each half-line, and with the flipped sign the same quadrature must NOT.

   Inputs: e7lg/e7lg-pinch-w7.mx (WMAX = 7, a <= 6).  PASS/FAIL; exit 1 on failure.
   Usage: e7lg-remainder-c46.wls [SHEETS] [MODE] [HSTEP]
          SHEETS  comma list from C12,C4,C6 (default C4,C6)      MODE  sign | T | both (default both)
          HSTEP   stencil step (default 10^-12, as frozen)        Log   e7lg-remainder-c46-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
SHEETS = If[Length[args] >= 1, StringSplit[args[[1]], ","], {"C4", "C6"}];
MODE = If[Length[args] >= 2, args[[2]], "both"];
HSTEP = If[Length[args] >= 3, ToExpression[args[[3]]], 10^-12];
WMAX = 7; AMAX = 6; PREC = 60;
Print["=== e7lg-remainder-c46.wls   sheets ", SHEETS, ", mode ", MODE, ", hstep ", ToString[HSTEP, InputForm],
  ", WMAX = ", WMAX, ", a <= ", AMAX, ", fixed precision ", PREC, "   (", $Version, ")"];

(* printing helpers: machine-precision renderings of 60-digit numbers, outside the fixed-precision Block *)
fm[x_] := Block[{$MinPrecision = 0, $MaxPrecision = Infinity}, ToString[N[x], InputForm]];
fmn[x_, n_] := Block[{$MinPrecision = 0, $MaxPrecision = Infinity}, ToString[NumberForm[N[x], n]]];
fml[l_] := "{" <> StringRiffle[fm /@ l, ", "] <> "}";
fml2[l_] := "{" <> StringRiffle[fmn[#, 8] & /@ l, ", "] <> "}";

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
numify[e_] := e /. w -> Exp[I Pi/24];

cacheFile = dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx";
If[! FileExistsQ[cacheFile], Print["[fatal] no cache ", cacheFile]; Exit[1]];
Get[cacheFile];
Print["[", tm[], " s] cache read: ", Length[pinchSupp], " entries, n <= ", Max[pinchSupp[[All, 1]]]];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; kap6 = -(a - b)^2/8;
sheetsAll = <|
  "C12" -> <|"nm" -> "C12", "L0" -> 2, "wmin" -> 4, "kp" -> 144, "j" -> kap1, "kappa" -> 12, "cl" -> "{1,1'}"|>,
  "C4" -> <|"nm" -> "C4", "L0" -> 2, "wmin" -> 4, "kp" -> 16, "j" -> kap2, "kappa" -> 4, "cl" -> "{3,3'}"|>,
  "C6" -> <|"nm" -> "C6", "L0" -> -2, "wmin" -> 3, "kp" -> -36, "j" -> kap6, "kappa" -> 6, "cl" -> "{2,2'}"|>|>;
If[! SubsetQ[Keys[sheetsAll], SHEETS], Print["[fatal] unknown sheet in ", SHEETS]; Exit[1]];
dsub0 = {a -> 3, b -> 1, c -> 1/4};
check["the direction d = (3, 1, 1/4) lies in the cone K = {a-b, a+b+2c, a+b-2c, c(a+b) >= 1/4}",
  And @@ (# >= 1/4 & /@ ({a - b, a + b + 2 c, a + b - 2 c, c (a + b)} /. dsub0))];
Do[With[{sh = sheetsAll[s]},
   check[s <> ": k/Lambda_0 = kappa^2/2 exactly (k = " <> ToString[sh["kp"]] <> ", Lambda_0 = " <> ToString[sh["L0"]]
     <> ", kappa = " <> ToString[sh["kappa"]] <> ")", sh["kp"]/sh["L0"] == sh["kappa"]^2/2]], {s, SHEETS}];

(* ================================================================================================
   The numerical core, verbatim from e7lg-remainder.wls STAGE 2 except that the sheet data (L0, wmin, kp, j) and eps
   travel in the record pr instead of being closure variables.  See the frozen script for the rationale of each step
   (fixed precision, Laurent recovery by DFT, the bump contour).
   ================================================================================================ *)
mkLayersN[L0_, wmin_, am_, dsubN_] := Module[{terms, degL, cfs, sel},
   terms = Select[Flatten[Table[Module[{cc, n = nq[[1]], q = nq[[2]], ser},
        cc = Expand[(N[numify[pinchCoef[nq]], PREC] /. dsubN) /. Lam -> L0 + l];
        ser = CoefficientList[cc, l];
        Table[{n/2 + q + (jx - 1), Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]], {nq, pinchSupp}], 1],
      #[[2]] =!= 0 && #[[1]] <= wmin + am/2 &];
   sel[aa_] := Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]];
   degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[sel[aa], L], {aa, 0, am}], -Infinity]];
   cfs = Table[CoefficientList[Coefficient[sel[aa], L, jj], V], {aa, 0, am}, {jj, 0, degL}];
   {cfs, degL}];
lbarAt[cfs_, degL_, kp_, jn_, am_, Vv_] := Module[{f, X, den, kn},
   f[aa_, jj_] := If[Length[cfs[[aa + 1, jj + 1]]] == 0, 0,
      Fold[#1 Vv + #2 &, 0, Reverse[cfs[[aa + 1, jj + 1]]]]];
   X = {kp Vv^2 + jn/Vv^2};
   den = Sum[jj f[0, jj] X[[1]]^(jj - 1), {jj, 1, degL}];
   Do[Module[{Xc = Append[X, 0], pwj},
      pwj[0] = Table[If[m == 0, 1, 0], {m, 0, ai}];
      Do[pwj[jj] = Table[Sum[Xc[[i + 1]] pwj[jj - 1][[m - i + 1]], {i, 0, m}], {m, 0, ai}], {jj, 1, degL}];
      kn = Sum[f[aa, jj] pwj[jj][[ai - aa + 1]], {aa, 0, ai}, {jj, 0, degL}];
      AppendTo[X, -kn/den]], {ai, 1, am}];
   X];
(* the defining evaluation: Phi = (Lambda_0/eps^2) log(1 + eps^2 Lbar/Lambda_0), the m = 1 term written out so that
   eps = 0 is admissible (0^0 would otherwise appear); identical to the frozen phiSlow for eps != 0 *)
phiSlow[pr_, Vv_] := Module[{Lb, Lf, epsv = pr["eps"], L0 = pr["L0"], am = pr["am"]},
   Lb = lbarAt[pr["cf"], pr["degL"], pr["kp"], pr["j"], am, Vv];
   Lf = Lb[[1]] + Sum[epsv^aa Lb[[aa + 1]], {aa, 1, am}];
   Lf + Sum[(-1)^(m1 - 1) epsv^(2 m1 - 2) Lf^m1/(m1 L0^(m1 - 1)), {m1, 2, Floor[am/2] + 1}]];
phiFit[pr_] := Module[{am = pr["am"], MM, rad, pts, vals},
   MM = 8 (am + 2) + 1; rad = pr["V0"]; pts = Table[rad Exp[2 Pi I mm/MM], {mm, 0, MM - 1}];
   vals = phiSlow[pr, #] & /@ pts;
   Table[Sum[vals[[mm + 1]] pts[[mm + 1]]^(-dgg), {mm, 0, MM - 1}]/MM, {dgg, pr["degs"]}]];
phiV[pr_, Vv_] := pr["pc"] . (Vv^pr["degs"]);
prepd[sh_, dsubN_, epsval_] := Module[{L0 = sh["L0"], wmin = sh["wmin"], kp = sh["kp"], am, cl, jn, V0, degs, pr, pc,
    d1, d2, Vc},
   am = Min[2 (WMAX - wmin), AMAX];
   cl = mkLayersN[L0, wmin, am, dsubN];
   jn = (N[numify[sh["j"]], PREC] /. dsubN);
   V0 = (jn/kp)^(1/4);
   degs = Range[-4 (am + 2), 4 (am + 2)];
   pr = <|"nm" -> sh["nm"], "L0" -> L0, "kp" -> kp, "am" -> am, "eps" -> epsval, "cf" -> cl[[1]], "degL" -> cl[[2]],
     "j" -> jn, "V0" -> V0, "degs" -> degs|>;
   pc = phiFit[pr];
   pr = Append[pr, "pc" -> pc];
   d1[Vx_] := (pc degs) . (Vx^(degs - 1));
   d2[Vx_] := (pc degs (degs - 1)) . (Vx^(degs - 2));
   Vc = V0;
   Do[Vc = SetPrecision[Vc - d1[Vc]/d2[Vc], PREC], {12}];
   If[! NumericQ[Vc], Print["[fatal] the saddle Newton solve did not converge: Vc = ", Vc]; Exit[1]];
   Append[pr, {"Vc" -> Vc, "c" -> phiV[pr, Vc], "d2c" -> d2[Vc]}]];
seg[pr_, pv_, z1_, z2_, cc_, cluster_] := Module[{ig, pts},
   ig[t_?NumericQ] := Exp[pv (phiV[pr, z1 + t (z2 - z1)] - cc)] (z2 - z1);
   pts = If[cluster === "hi", {0, 1/2, 3/4, 7/8, 15/16, 31/32, 1}, {0, 1/32, 1/16, 1/8, 1/4, 1/2, 1}];
   NIntegrate[ig[t], Evaluate[Join[{t}, pts]], WorkingPrecision -> PREC, PrecisionGoal -> PREC - 18,
     MaxRecursion -> 25]];
Bval[pr_, pv_] := (seg[pr, pv, pr["V0"]/2, pr["Vc"], pr["c"], "hi"] +
     seg[pr, pv, pr["Vc"], 2 pr["V0"], pr["c"], "lo"])/((1/2) Sqrt[Pi/(-pv pr["kp"])]);
(* diagnostic (new): the same integral with a DIFFERENT point set, a higher precision goal and deeper recursion; the
   difference from Bval measures the quadrature error, which the stencil divides by 12 h (m = 1) or 12 h^2 (m = 2) *)
segAlt[pr_, pv_, z1_, z2_, cc_, cluster_] := Module[{ig, pts},
   ig[t_?NumericQ] := Exp[pv (phiV[pr, z1 + t (z2 - z1)] - cc)] (z2 - z1);
   pts = If[cluster === "hi", {0, 1/3, 2/3, 5/6, 11/12, 23/24, 47/48, 1}, {0, 1/48, 1/24, 1/12, 1/6, 1/3, 2/3, 1}];
   NIntegrate[ig[t], Evaluate[Join[{t}, pts]], WorkingPrecision -> PREC, PrecisionGoal -> PREC - 10,
     MaxRecursion -> 30]];
BvalAlt[pr_, pv_] := (segAlt[pr, pv, pr["V0"]/2, pr["Vc"], pr["c"], "hi"] +
     segAlt[pr, pv, pr["Vc"], 2 pr["V0"], pr["c"], "lo"])/((1/2) Sqrt[Pi/(-pv pr["kp"])]);
(* diagnostic (new): is the bump path a descent path for exp(p (Phi - c))?  max of Re[p (Phi - c)] along both legs *)
descentMax[pr_, pv_] := Module[{z1 = pr["V0"]/2, z2 = pr["Vc"], z3 = 2 pr["V0"], cc = pr["c"], ts},
   ts = Table[SetPrecision[i/400, PREC], {i, 0, 400}];
   Max[Join[Table[Re[pv (phiV[pr, z1 + t (z2 - z1)] - cc)], {t, ts}],
     Table[Re[pv (phiV[pr, z2 + t (z3 - z2)] - cc)], {t, ts}]]]];

(* ================================================================================================
   STAGE S.  The sign of p, checked at eps -> 0 against the model integral, on each half-line.
   With p = -Sign[Lambda_0] |p| and A = -p k, B = -p j:  the explicit eps = 0 phase Phi_0 = k V^2 + j/V^2 is
   integrated over the FULL half-lines (0, inf) and (-inf, 0) and compared with (1/2) Sqrt[Pi/A] exp(-2 Sqrt[A B]);
   then the pipeline of STAGE T (recovered phase, bump contour, normalisation by (1/2) Sqrt[Pi/A]) is run at eps = 0,
   10^-3, 10^-4 on both half-lines (the - half-line at eps being the + half-line at -eps, Phi(-V; eps) = Phi(V; -eps),
   which is verified numerically) and must tend to the model.  CONTROL: the flipped sign must not reproduce it.
   ================================================================================================ *)
signCheck[sh_] := Module[{nm = sh["nm"], L0 = sh["L0"], kp = sh["kp"], pabs = 100, psgn, pv, dsubN, jn, AA, BB, AAw,
    model, naive, V0, c0, Iplus, Iminus, wrong, rat, prp, prm, par, Bp, Bm, Ipe, Ime},
  Print[""]; Print["----- STAGE S: the sign of p on ", nm, "  (Lambda_0 = ", L0, ", k = ", kp, ", cluster ",
    sh["cl"], ") -----"];
  psgn = -Sign[L0]; pv = SetPrecision[psgn pabs, PREC];
  dsubN = {a -> SetPrecision[3, PREC], b -> SetPrecision[1, PREC], c -> SetPrecision[1/4, PREC]};
  jn = N[numify[sh["j"]], PREC] /. dsubN;
  AA = -pv kp; BB = -pv jn; AAw = pv kp;
  Print["    j(d) = ", fm[jn], ";  p = -Sign[Lambda_0] |p| = ", fm[pv], ":  A = -p k = ", fm[AA], ",  B = -p j = ",
    fm[BB], ";  the flipped sign would give A = ", fm[AAw], ", B = ", fm[-BB]];
  check[nm <> " SIGN: with p = -Sign[Lambda_0] |p|, A = -p k and B = -p j both have POSITIVE real part",
    Re[AA] > 0 && Re[BB] > 0];
  check[nm <> " SIGN CONTROL: with the flipped sign A < 0, so exp(p Phi_0) ~ exp(-A V^2) GROWS at large V, the "
    <> "half-line integral does not exist and the model prefactor Sqrt[Pi/A] is imaginary", Re[AAw] < 0];
  model = (1/2) Sqrt[Pi/AA] Exp[-2 Sqrt[AA BB]];
  naive = 2 pv Sqrt[kp jn];
  Print["    model exponent -2 Sqrt[A B] = ", fm[-2 Sqrt[AA BB]], "   vs the p<0-only form 2 p Sqrt[k j] = ",
    fm[naive]];
  check[nm <> " SIGN: the form 2 p Sqrt[k j] " <> If[psgn < 0, "agrees with -2 Sqrt[A B] here (p < 0)",
      "has the WRONG SIGN here (p > 0): the trap is real, and -2 Sqrt[A B] is the form used"],
    If[psgn < 0, Abs[naive + 2 Sqrt[AA BB]] < 10^-40 Abs[naive], Abs[naive - 2 Sqrt[AA BB]] < 10^-40 Abs[naive]]];
  V0 = (jn/kp)^(1/4); c0 = kp V0^2 + jn/V0^2;
  Print["    V_0 = (j/k)^(1/4) = ", fm[V0], ",  Phi_0(V_0) = ", fm[c0], ",  p Phi_0(V_0) = ", fm[pv c0]];
  check[nm <> " SIGN: p Phi_0(V_0) = -2 Sqrt[A B]: with THIS sign of p the model exponent is p times the critical "
    <> "value", Abs[pv c0 + 2 Sqrt[AA BB]] < 10^-40 Abs[pv c0]];
  Iplus = NIntegrate[Exp[pv (kp V^2 + jn/V^2)], {V, 0, V0, Infinity}, WorkingPrecision -> PREC,
    PrecisionGoal -> PREC - 18, MaxRecursion -> 25];
  Iminus = NIntegrate[Exp[pv (kp V^2 + jn/V^2)], {V, -Infinity, -V0, 0}, WorkingPrecision -> PREC,
    PrecisionGoal -> PREC - 18, MaxRecursion -> 25];
  Print["    eps = 0, explicit quadrature of exp(p Phi_0) over the full half-lines, /model - 1:   (+) ",
    fm[Iplus/model - 1], "   (-) ", fm[Iminus/model - 1]];
  check[nm <> " SIGN (eps = 0): the + half-line quadrature of exp(p Phi_0) reproduces the model "
    <> "(1/2) Sqrt[Pi/A] exp(-2 Sqrt[A B])", Abs[Iplus/model - 1] < 10^-30];
  check[nm <> " SIGN (eps = 0): the - half-line quadrature reproduces the same model integral",
    Abs[Iminus/model - 1] < 10^-30];
  wrong = NIntegrate[Exp[-pv (kp V^2 + jn/V^2 - c0)], {V, V0/2, V0, 2 V0}, WorkingPrecision -> PREC,
    PrecisionGoal -> 20, MaxRecursion -> 25];
  Print["    CONTROL: the flipped sign, on the truncated segment [V_0/2, 2 V_0] with c_0 subtracted, normalised by "
    <> "(1/2) Sqrt[Pi/A]: ", fm[wrong/((1/2) Sqrt[Pi/AA])]];
  check[nm <> " SIGN CONTROL: the flipped sign does NOT reproduce the model: the same quadrature is off by a factor "
    <> "> 10^100", Abs[wrong/((1/2) Sqrt[Pi/AA])] > 10^100];
  Do[
   prp = prepd[sh, dsubN, ev]; prm = prepd[sh, dsubN, -ev];
   par = Max[Table[Abs[phiV[prp, -u] - phiV[prm, u]], {u, V0 {17/13, 23/31, 41/29}}]];
   Bp = Bval[prp, pv]; Bm = Bval[prm, pv];
   Ipe = Exp[pv prp["c"]] (1/2) Sqrt[Pi/AA] Bp; Ime = Exp[pv prm["c"]] (1/2) Sqrt[Pi/AA] Bm;
   Print["    pipeline, eps = ", ToString[ev, InputForm], ":  V_c(+eps) = ", fm[prp["Vc"]], ",  c(+eps) - c_0 = ",
     fm[prp["c"] - c0], ",  c(-eps) - c_0 = ", fm[prm["c"] - c0]];
   Print["        parity residual max|Phi(-V; eps) - Phi(V; -eps)| = ", fm[par], ";   B(+eps) - 1 = ", fm[Bp - 1],
     ",  B(-eps) - 1 = ", fm[Bm - 1]];
   Print["        I_+/model - 1 = ", fm[Ipe/model - 1], ",   I_-/model - 1 = ", fm[Ime/model - 1]];
   rat[ev] = {Ipe/model - 1, Ime/model - 1, Bp - 1, Bm - 1, par}, {ev, {0, 1/1000, 1/10000}}];
  check[nm <> " SIGN (eps = 0, pipeline): the bump-contour quadrature of the recovered phase, normalised by the model, "
    <> "gives B = 1 on both half-lines", Abs[rat[0][[3]]] < 10^-30 && Abs[rat[0][[4]]] < 10^-30];
  check[nm <> " SIGN: Phi(-V; eps) = Phi(V; -eps) numerically, so the - half-line at eps IS the + half-line at -eps",
    Max[rat[1/1000][[5]], rat[1/10000][[5]]] < 10^-40];
  check[nm <> " SIGN (eps -> 0): both half-line integrals tend to the model: |I/model - 1| < 10^-3 at eps = 10^-4, "
    <> "shrinking like eps^2 (ratio between eps = 10^-3 and 10^-4 within [50, 200])",
    Abs[rat[1/10000][[1]]] < 10^-3 && Abs[rat[1/10000][[2]]] < 10^-3 &&
     50 < Abs[rat[1/1000][[1]]/rat[1/10000][[1]]] < 200 && 50 < Abs[rat[1/1000][[2]]/rat[1/10000][[2]]] < 200];
  Print["[", tm[], " s] STAGE S ", nm, " done"]];

(* ================================================================================================
   STAGE T.  The quadrature test of (T1) and (T2): e7lg-remainder.wls STAGE 2, per sheet.
   ================================================================================================ *)
summ = <||>;
stageT[sh_] := Module[{nm = sh["nm"], L0 = sh["L0"], wmin = sh["wmin"], kp = sh["kp"], am, epsv = 1/10, hstep = HSTEP,
    psgn, stencil, results, ladder, nfit, ntest, Bof, BofC, fitb, RN, slope, expo, lead, ctrl, resid, dmax},
  am = Min[2 (WMAX - wmin), AMAX]; psgn = -Sign[L0];
  Print[""]; Print["----- STAGE T: quadrature test of (T1) and (T2) on ", nm, "  (Lambda_0 = ", L0, ", k = ", kp,
    ", wmin = ", wmin, ", a <= ", am, ", cluster ", sh["cl"], ") -----"];
  stencil = {-2, -1, 0, 1, 2};
  results = Association[Table[k -> prepd[sh, {a -> SetPrecision[3 + k hstep, PREC], b -> SetPrecision[1, PREC],
       c -> SetPrecision[1/4, PREC]}, epsv], {k, stencil}]];
  Print["    ", nm, ", eps = ", ToString[epsv, InputForm], " (s = ", ToString[epsv^2, InputForm],
    "), d = (3, 1, 1/4),  p = ", If[psgn < 0, "-", "+"], "|p|"];
  Print["    V_0 = ", fm[results[0]["V0"]], ",  exact saddle V_c = ", fm[results[0]["Vc"]], ",  (V_c - V_0)/eps = ",
    fm[(results[0]["Vc"] - results[0]["V0"])/epsv], ",  Phi''(V_c) = ", fm[results[0]["d2c"]], "  (8k = ", 8 kp, ")"];
  resid = Max[Table[Abs[phiV[results[0], pt] - phiSlow[results[0], pt]], {pt, results[0]["V0"] {17/13, 23/31, 41/29}}]];
  Print["    Laurent recovery of Phi: residual against the defining recursion at three fresh points = ", fm[resid]];
  check[nm <> ": the Laurent recovery of Phi reproduces the defining order-by-order recursion at fresh points, so the "
    <> "phase used by the quadrature is represented EXACTLY (no model error)", resid < 10^-25];
  Print["    |[V^-8] Phi| = ", fm[Abs[results[0]["pc"][[-8 + 4 (am + 2) + 1]]]], ",  |[V^8] Phi| = ",
    fm[Abs[results[0]["pc"][[8 + 4 (am + 2) + 1]]]]];
  check[nm <> " CONTROL: the recovery is not vacuous -- the coefficients at degrees -(am+2) = -8 and +(am+2) = +8 are "
    <> "both NONZERO", TrueQ[Abs[results[0]["pc"][[-8 + 4 (am + 2) + 1]]] > 10^-30] &&
    TrueQ[Abs[results[0]["pc"][[8 + 4 (am + 2) + 1]]] > 10^-30]];
  check[nm <> ": the exact saddle is within O(eps) of V_0 and sits OFF the real axis, while the contour of "
    <> "integration stays real", Abs[results[0]["Vc"] - results[0]["V0"]] < 5 epsv && Abs[Im[results[0]["Vc"]]] > 10^-6];
  check[nm <> ": the saddle is nondegenerate: |Phi''(V_c)| is comparable to |8k| = " <> ToString[Abs[8 kp]]
    <> ", not small", Abs[results[0]["d2c"]] > 0.4 Abs[8 kp]];
  ladder = Table[SetPrecision[psgn 10^(2 + j/2), PREC], {j, 0, 7}];
  dmax = Max[Table[descentMax[results[0], pv], {pv, ladder[[{1, -1}]]}]];
  Print["    descent check: max Re[p (Phi - c)] along the bump path V_0/2 -> V_c -> 2 V_0 (401 points per leg, at "
    <> "|p| = 10^2 and 10^5.5) = ", fm[dmax]];
  check[nm <> ": the bump path through V_c is a descent path for the integrand, Re[p (Phi - c)] <= 0 along it",
    dmax < 10^-30];
  nfit = Range[5, 8]; ntest = Range[1, 4];
  Bof[k_] := Bof[k] = Table[Bval[results[k], SetPrecision[pv, PREC]], {pv, ladder}];
  BofC[k_] := BofC[k] = Table[Exp[ladder[[jx]] (results[k]["c"] - results[0]["c"])] Bof[k][[jx]],
     {jx, 1, Length[ladder]}];
  fitb[vals_] := LinearSolve[Table[(1/ladder[[i]])^kk, {i, nfit}, {kk, 0, 3}], Table[vals[[i]], {i, nfit}]];
  RN[vals_, bet_, nn_] := Table[vals[[i]] - Sum[bet[[kk + 1]]/ladder[[i]]^kk, {kk, 0, nn - 1}], {i, ntest}];
  slope[rn_] := Module[{xs, ys, n = Length[rn], sx, sy, sxx, sxy},
    xs = Table[Log[Abs[1/ladder[[i]]]], {i, ntest}]; ys = Log[Abs[rn]];
    sx = Total[xs]; sy = Total[ys]; sxx = xs . xs; sxy = xs . ys;
    Re[(n sxy - sx sy)/(n sxx - sx^2)]];
  Print["[", tm[], " s] ladder p = ", If[psgn < 0, "-", "+"], "10^2..10^5.5 (", Length[ladder],
    " points), 5 stencil directions"];
  expo = <||>; lead = <||>; ctrl = <||>;
  Module[{vals = Bof[0], bet},
   bet = fitb[vals];
   Print["    beta_0..beta_3 = ", fml[bet]];
   check[nm <> ": beta_0 is close to 1: the leading half-line amplitude is 1 + O(eps^2)", Abs[bet[[1]] - 1] < 1/5];
   Do[Module[{sl = slope[RN[vals, bet, nn]]},
      expo[{"R", nn}] = sl;
      Print["    (T1)  N = ", nn, ":  fitted exponent of |R_N| against |z| = ", fmn[sl, 8]];
      check[nm <> " (T1) N = " <> ToString[nn] <> ": the remainder scales as |z|^" <> ToString[nn]
        <> "; fitted exponent " <> fmn[sl, 8], Abs[sl - nn] < 0.2];
      check[nm <> " (T1) CONTROL N = " <> ToString[nn] <> ": the fitted exponent is neither " <> ToString[nn - 1]
        <> " nor " <> ToString[nn + 1] <> ", so N off by one IS detected",
       Abs[sl - (nn - 1)] > 0.5 && Abs[sl - (nn + 1)] > 0.5]], {nn, 1, 3}];
   Module[{bad = bet, sl},
    bad[[3]] = bad[[3]] (1 + 1/100);
    sl = slope[RN[vals, bad, 3]]; ctrl["beta2"] = sl;
    Print["    (T1) CONTROL: with beta_2 perturbed by 1% the N = 3 fitted exponent becomes ", fmn[sl, 8]];
    check[nm <> " (T1) CONTROL: a perturbed beta_2 IS detected -- the N = 3 exponent collapses to 2",
      Abs[sl - 2] < 0.2]]];
  Print["[", tm[], " s] (T1) done"];
  Do[Module[{wts, dvals, bet},
     wts = Switch[mm, 1, {1, -8, 0, 8, -1}/(12 hstep), 2, {-1, 16, -30, 16, -1}/(12 hstep^2)];
     dvals = Table[Sum[wts[[i]] Bof[stencil[[i]]][[jx]], {i, 1, 5}], {jx, 1, Length[ladder]}];
     bet = fitb[dvals]; lead[mm] = bet[[1]];
     Print["    (T2)  m = ", mm, ":  leading coefficient of d^m B = ", fm[bet[[1]]],
       "   (must be O(1), not O(p) ~ 10^", If[mm == 1, 2, 4], "..);  fitted beta_0..beta_3 = ", fml[bet]];
     check[nm <> " (T2) m = " <> ToString[mm] <> ": d^m B is O(1) -- a d-derivative does NOT cost a power of p",
      Abs[bet[[1]]] < 10^3];
     Do[Module[{sl = slope[RN[dvals, bet, nn]]},
        expo[{"D", mm, nn}] = sl;
        Print["          m = ", mm, ", N = ", nn, ":  fitted exponent = ", fmn[sl, 8]];
        check[nm <> " (T2) m = " <> ToString[mm] <> ", N = " <> ToString[nn] <> ": the derivative remainder still "
          <> "scales as |z|^" <> ToString[nn] <> "; fitted " <> fmn[sl, 8], Abs[sl - nn] < 0.25]], {nn, 2, 3}]],
   {mm, 1, 2}];
  Module[{wts = {1, -8, 0, 8, -1}/(12 hstep), dvals, bet, sl},
   dvals = Table[Sum[wts[[i]] BofC[stencil[[i]]][[jx]], {i, 1, 5}], {jx, 1, Length[ladder]}];
   bet = fitb[dvals]; sl = slope[RN[dvals, bet, 3]]; ctrl["cnd"] = sl; ctrl["cndlead"] = bet[[1]];
   Print["    (T2) CONTROL: with c NOT differentiated (exp(L/z) not fully factored out), m = 1: leading fitted "
     <> "coefficient = ", fm[bet[[1]]], " (now O(p)), N = 3 fitted exponent = ", fmn[sl, 8], "   (drop from ",
     fmn[expo[{"D", 1, 3}], 8], " by ", fmn[expo[{"D", 1, 3}] - sl, 6], ")"];
   check[nm <> " (T2) CONTROL: if c is NOT differentiated, the insertion p d_d Phi does not vanish at the saddle, a "
     <> "p^(+1) term appears which no 1/p series can absorb, and the N = 3 exponent DROPS by exactly one",
    TrueQ[Abs[sl - 2] < 0.3]]];
  (* ---- DIAGNOSTICS.  Nothing above is changed; these say where the 10^-4-level deviations of the fitted exponents
     from the integers come from.  (D1) local exponents between consecutive test points: if the deviation is the next
     term beta_{N+1}/p^{N+1} of the asymptotic series it shrinks towards the larger |p|; if it is quadrature noise it
     grows there, where R_N is smallest.  (D2) a 5-term fit (beta_0..beta_4 at the FIVE largest |p|, tested at the
     three smallest).  (D3) the quadrature error at the test points, measured by re-integrating with a different point
     set, and the noise floor it implies for the stencil derivatives, against the smallest remainder actually used. *)
  Module[{vals = Bof[0], bet, localExp, wts1, wts2, dv1, dv2, bet1, bet2, fit5, RN5, slope3, alt, dif, floor1, floor2,
     minR1, minR2},
   bet = fitb[vals];
   localExp[rn_] := Table[Re[Log[Abs[rn[[i]]/rn[[i + 1]]]]/Log[Abs[ladder[[i + 1]]/ladder[[i]]]]],
     {i, 1, Length[rn] - 1}];
   wts1 = {1, -8, 0, 8, -1}/(12 hstep); wts2 = {-1, 16, -30, 16, -1}/(12 hstep^2);
   dv1 = Table[Sum[wts1[[i]] Bof[stencil[[i]]][[jx]], {i, 1, 5}], {jx, 1, Length[ladder]}];
   dv2 = Table[Sum[wts2[[i]] Bof[stencil[[i]]][[jx]], {i, 1, 5}], {jx, 1, Length[ladder]}];
   bet1 = fitb[dv1]; bet2 = fitb[dv2];
   Print["    DIAG (D1) local exponents between consecutive test points (|p| = 10^2:10^2.5, 10^2.5:10^3, 10^3:10^3.5)"];
   Do[Print["         R_N     N = ", nn, ": ", fml2[localExp[RN[vals, bet, nn]]]], {nn, 1, 3}];
   Do[Print["         d_d R_N N = ", nn, ": ", fml2[localExp[RN[dv1, bet1, nn]]], ";   d^2_d R_N N = ", nn, ": ",
      fml2[localExp[RN[dv2, bet2, nn]]]], {nn, 2, 3}];
   Print["         |R_3| at the four test points:  B ", fml[Abs /@ RN[vals, bet, 3]], ";  d_d B ",
     fml[Abs /@ RN[dv1, bet1, 3]], ";  d^2_d B ", fml[Abs /@ RN[dv2, bet2, 3]]];
   fit5[v_] := LinearSolve[Table[(1/ladder[[i]])^kk, {i, 4, 8}, {kk, 0, 4}], Table[v[[i]], {i, 4, 8}]];
   RN5[v_, bt_, nn_] := Table[v[[i]] - Sum[bt[[kk + 1]]/ladder[[i]]^kk, {kk, 0, nn - 1}], {i, 1, 3}];
   slope3[rn_] := Module[{xs = Table[Log[Abs[1/ladder[[i]]]], {i, 1, 3}], ys = Log[Abs[rn]], n = 3, sx, sy, sxx, sxy},
     sx = Total[xs]; sy = Total[ys]; sxx = xs . xs; sxy = xs . ys; Re[(n sxy - sx sy)/(n sxx - sx^2)]];
   Print["    DIAG (D2) 5-term fit (beta_0..beta_4 at |p| = 10^3.5..10^5.5, tested at 10^2..10^3):  R_N exponents "
     <> "N = 1..4 = ", StringRiffle[fmn[slope3[RN5[vals, fit5[vals], #]], 8] & /@ {1, 2, 3, 4}, ", "],
     ";  d_d R_N N = 2..4 = ", StringRiffle[fmn[slope3[RN5[dv1, fit5[dv1], #]], 8] & /@ {2, 3, 4}, ", "],
     ";  d^2_d R_N N = 2..4 = ", StringRiffle[fmn[slope3[RN5[dv2, fit5[dv2], #]], 8] & /@ {2, 3, 4}, ", "]];
   Print["         5-term beta_0..beta_4 of B = ", fml[fit5[vals]]];
   alt = Table[BvalAlt[results[0], pv], {pv, ladder[[{1, 4}]]}];
   dif = Table[Abs[alt[[i]] - vals[[{1, 4}[[i]]]]], {i, 1, 2}];
   floor1 = Max[dif] 18/(12 hstep); floor2 = Max[dif] 64/(12 hstep^2);
   minR1 = Min[Abs /@ RN[dv1, bet1, 3]]; minR2 = Min[Abs /@ RN[dv2, bet2, 3]];
   Print["    DIAG (D3) quadrature error at |p| = 10^2 and 10^3.5 (|B_alt - B|, different point set, precision goal "
     <> "50, recursion 30) = ", fml[dif], ";  implied stencil noise floor: m = 1 ", fm[floor1], ", m = 2 ", fm[floor2],
     ";  smallest |R_3| used: m = 1 ", fm[minR1], ", m = 2 ", fm[minR2]];
   check[nm <> " DIAG: the stencil noise floor implied by the measured quadrature error is below 1/100 of the smallest "
     <> "derivative remainder used, for m = 1 and m = 2: the derivative exponents are signal, not quadrature noise",
    floor1 < minR1/100 && floor2 < minR2/100]];
  summ[nm] = <|"expo" -> expo, "lead" -> lead, "ctrl" -> ctrl|>;
  Print["    SUMMARY ", nm, ":  R_N exponents (N = 1, 2, 3) = ", StringRiffle[fmn[expo[{"R", #}], 8] & /@ {1, 2, 3}, ", "],
    ";  d_d R_N (N = 2, 3) = ", StringRiffle[fmn[expo[{"D", 1, #}], 8] & /@ {2, 3}, ", "],
    ";  d^2_d R_N (N = 2, 3) = ", StringRiffle[fmn[expo[{"D", 2, #}], 8] & /@ {2, 3}, ", "]];
  Print["    SUMMARY ", nm, ":  leading coefficient of d_d B = ", fm[lead[1]], ",  of d^2_d B = ", fm[lead[2]],
    ";  controls: c not differentiated -> N = 3 exponent ", fmn[ctrl["cnd"], 6], " (lead ", fm[ctrl["cndlead"]],
    "),  beta_2 + 1% -> N = 3 exponent ", fmn[ctrl["beta2"], 6]];
  Print["[", tm[], " s] STAGE T ", nm, " done"]];

Block[{$MinPrecision = PREC, $MaxPrecision = PREC},
 If[MODE === "sign" || MODE === "both", Do[signCheck[sheetsAll[s]], {s, SHEETS}]];
 If[MODE === "T" || MODE === "both", Do[stageT[sheetsAll[s]], {s, SHEETS}]]];

If[Length[summ] > 0,
 Print[""]; Print["TABLE of fitted exponents.  C12 reference (e7lg-remainder run 15): R_N 1.0000074, 2.000182, "
   <> "3.000167; d_d R_N 2.000162, 3.000109; d^2_d R_N 2.000105, 3.000103; leading d_d B 6.69e-3, d^2_d B 1.38e-4; "
   <> "controls: c not differentiated 2.0299, beta_2 + 1% 1.9811"];
 Do[With[{r = summ[s]},
   Print["  ", s, ":  R_N ", StringRiffle[fmn[r["expo"][{"R", #}], 8] & /@ {1, 2, 3}, ", "], ";  d_d R_N ",
     StringRiffle[fmn[r["expo"][{"D", 1, #}], 8] & /@ {2, 3}, ", "], ";  d^2_d R_N ",
     StringRiffle[fmn[r["expo"][{"D", 2, #}], 8] & /@ {2, 3}, ", "], ";  lead d_d B ", fm[r["lead"][1]],
     ", d^2_d B ", fm[r["lead"][2]], ";  controls ", fmn[r["ctrl"]["cnd"], 6], ", ", fmn[r["ctrl"]["beta2"], 6]]],
  {s, Keys[summ]}]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
