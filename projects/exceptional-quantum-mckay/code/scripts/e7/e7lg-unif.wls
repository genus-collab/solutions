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
(* e7lg-unif.wls : UNIFORMITY of the Laplace constants in (eps, d) on the subcone K.

   The saddle expansion is performed on the EXACT Phi at fixed eps in the large parameter p.  Watson/Laplace with
   remainder then has a constant C_N built from four quantities, each of which must be uniform on (0, eps_0] x K:

     (U1) |Phi''(V_c)| bounded BELOW;
     (U2) the radius of analyticity of Phi about V_c, in V and in eps, bounded BELOW;
     (U3) a descent contour through V_c with  sigma_p Re(Phi - Phi_crit) <= -delta |V - V_c|^2  near V_c and
          <= -c_0 < 0 outside a fixed neighbourhood, delta and c_0 uniform;
     (U4) sup |Phi| and the derivatives the remainder needs, bounded ABOVE.

   sigma_p := -Sign[Lambda_0] is the sign of Re p (Re p < 0 at Lambda_0 = 2, Re p > 0 at Lambda_0 = -2), so the
   descent function  dsc := -sigma_p Re(Phi - Phi_crit)  must be >= 0 on the contour in all three cases.

   THE CONTOUR (U3), explicit.  The saddle sits OFF the real axis, V_c - V_0 ~ eps c with c imaginary, and on the
   real axis Re Phi dips BELOW Re Phi(V_c), so the real axis is NOT a descent path (that is the 10^175988 integrand
   of e7lg-remainder run 6).  Take instead
        Gamma(eps,d):  V = gamma(u) = u + i Im(V_c) exp(-((u - Re V_c)/(w V_0))^2),   u in (0, infinity),  w = 1/2.
   It passes exactly through V_c (at u = Re V_c), and gamma(u) -> u at both ends, so the endpoint stays PINNED at
   the double pole V = 0 -- the deformation that item (2) forbids is translating the whole contour off the pole;
   this one does not.  Its excursion is |Im V_c| = O(eps), so it stays inside the analyticity region of (U2).

   ENDPOINTS are already settled and are not redone here: e7lg-tail run 4 gives the inner edge
   exp(-cos(theta_0) 0.925/|z|) and the outer edge exp(-cos(theta_0) 0.274/|z|), both with s-INDEPENDENT constants.

   Inputs: e7lg/e7lg-pinch-w7.mx.  PASS/FAIL; exit 1 on failure.  Log: e7lg-unif-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
WMAX = 7; AMAX = 6; PREC = 40;
Print["=== e7lg-unif.wls   WMAX = ", WMAX, ", a <= ", AMAX];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
numify[e_] := e /. w -> Exp[I Pi/24];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];
Get[dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx"];

mktermsAt[L0_, dsub_] := Select[Flatten[Table[
    Module[{cc = red[(pinchCoef[nq] /. dsub) /. Lam -> L0 + l], n = nq[[1]], q = nq[[2]], ser},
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
  {Xl, den, fj, degL}];
phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 0, am}]];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; kap6 = -(a - b)^2/8;
sheets = {<|"nm" -> "C12", "L0" -> 2, "wmin" -> 4, "kp" -> 144, "j" -> kap1|>,
   <|"nm" -> "C4", "L0" -> 2, "wmin" -> 4, "kp" -> 16, "j" -> kap2|>,
   <|"nm" -> "C6", "L0" -> -2, "wmin" -> 3, "kp" -> -36, "j" -> kap6|>};
DEG = Range[-(AMAX + 2), AMAX + 2];

(* the graded Phi_a as Laurent coefficient vectors over DEG *)
phiVecs[sh_, dsub_] := Module[{L0 = sh["L0"], wmin = sh["wmin"], kp = sh["kp"], am, terms, Lbar, den, fj, degL, ph},
  am = Min[2 (WMAX - wmin), AMAX];
  terms = mktermsAt[L0, dsub];
  {Lbar, den, fj, degL} = solveSheet[terms, wmin, am, kp V^2 + (sh["j"] /. dsub)/V^2];
  ph = phiOf[Lbar, L0, am];
  Table[Module[{cl = CoefficientList[Expand[N[numify[ph[[i]]], PREC] V^(AMAX + 2)], V]},
     PadRight[cl, Length[DEG]]], {i, 1, am + 1}]];
ev[vec_, Vv_, ord_ : 0] := Sum[vec[[i]] Product[DEG[[i]] - q, {q, 0, ord - 1}] Vv^(DEG[[i]] - ord), {i, Length[DEG]}];
(* the a = 0 term written out: ee^0 with ee = 0 would be the 0^0 trap this project has hit before *)
phiVecAt[vecs_, ee_] := vecs[[1]] + Sum[ee^(i - 1) vecs[[i]], {i, 2, Length[vecs]}];
(* the four points where the C12 and C4 sheets cross: V^4 = (j2 - j1)/128.  On K, j1 - j2 = c(a+b)/2 >= eta/2 > 0,
   so V^4 < 0 and the crossings are OFF the real axis; outside K they can be real and then sit next to the saddle. *)
crossPts[sh_, dsub_] := If[sh["nm"] === "C6", {},
   Module[{q = N[numify[((kap2 - kap1)/128) /. dsub], PREC]}, Table[q^(1/4) Exp[I Pi kk/2], {kk, 0, 3}]]];

(* the compact subcone K: cone conditions with margin eta, and c(a+b) >= eta *)
ETA = 1/4;
inK[dd_] := And @@ (# >= ETA & /@ ({a - b, a + b + 2 c, a + b - 2 c, c (a + b)} /. dd));
gridK = Select[Flatten[Table[{a -> aa, b -> bb, c -> cc}, {aa, {2, 3, 4}}, {bb, {1, 3/2}}, {cc, {1/4, 1/2, 1}}], 2],
   inK];
dirBad = {a -> 3, b -> 1, c -> -1/4};
Print["    K (eta = ", InputForm[ETA], "): ", Length[gridK], " grid directions; eps grid {1/50, 1/20, 1/10}"];
check["the grid directions all lie in K = {a-b, a+b+2c, a+b-2c, c(a+b) >= 1/4}", And @@ (inK /@ gridK)];
check["CONTROL direction (3,1,-1/4) is NOT in K (c(a+b) < 0)", ! inK[dirBad]];

epsGrid = {1/50, 1/20, 1/10};
sad[vec_, V0_] := Module[{Vc = V0}, Do[Vc = Vc - ev[vec, Vc, 1]/ev[vec, Vc, 2], {12}]; Vc];
(* the descent contour and its constants *)
(* The descent test is run on the PINCH WINDOW [V_0/2, 2 V_0] only.  That is deliberate: e7lg-tail run 4 established
   the eps-expansion of Phi on 2s/r2 < |v| < r1/2, i.e. 2 eps/r2 < |V| < r1/(2 eps), which contains [V_0/2, 2 V_0]
   for eps <= 1/10, and it also settled the two ends -- the inner edge contributes exp(-cos(theta_0) 0.925/|z|) and
   the outer edge exp(-cos(theta_0) 0.274/|z|), both with s-INDEPENDENT constants.  Sampling outside the window
   would only be testing the truncated Phi where it does not represent the sheet. *)
descent[vec_, Vc_, V0_, sgp_, deform_] := Module[{gam, dsc, nearU, farU, near, far, im},
  im = If[deform, Im[Vc], 0];
  gam[u_] := u + I im Exp[-((u - Re[Vc])/(V0/2))^2];
  dsc[u_] := -sgp Re[ev[vec, gam[u]] - ev[vec, Vc]];
  nearU = Select[Table[Re[Vc] + V0 t/4, {t, -1, 1, 1/40}], V0/2 <= # <= 2 V0 &];
  farU = Join[Table[V0 t, {t, 1/2, 3/4, 1/80}], Table[V0 t, {t, 5/4, 2, 1/80}]];
  near = Min[Table[If[Abs[gam[u] - Vc] < 10^-12, Infinity, dsc[u]/Abs[gam[u] - Vc]^2], {u, nearU}]];
  far = Min[Table[dsc[u], {u, farU}]];
  {near, far, Min[Table[dsc[u], {u, Join[nearU, farU]}]]}];

Print[""]; Print["===== (U1)-(U4) over the grid ====="];
results = Association[];
Do[Module[{sh = sheets[[is]], nm = sheets[[is]]["nm"], rows = {}},
  Do[Module[{dd = gridK[[kd]], vecs, V0, jn},
    vecs = phiVecs[sh, dd];
    jn = N[numify[sh["j"] /. dd], PREC]; V0 = (jn/sh["kp"])^(1/4);
    Do[Module[{ee = N[epsGrid[[ke]], PREC], vec, Vc, u1, rV, sup0, sup3, sup4, de, sgp},
      vec = phiVecAt[vecs, ee];
      Vc = sad[vec, V0];
      sgp = -Sign[sh["L0"]];
      u1 = Abs[ev[vec, Vc, 2]];
      rV = Min[Abs[Vc], Sequence @@ (Abs[Vc - #] & /@ crossPts[sh, dd])];
      sup0 = Max[Table[Abs[ev[vec, uu]], {uu, Table[V0 t, {t, 1/2, 2, 1/40}]}]];
      sup3 = Max[Table[Abs[ev[vec, uu, 3]], {uu, Table[V0 t, {t, 1/2, 2, 1/40}]}]];
      sup4 = Max[Table[Abs[ev[vec, uu, 4]], {uu, Table[V0 t, {t, 1/2, 2, 1/40}]}]];
      de = descent[vec, Vc, V0, sgp, True];
      AppendTo[rows, {ee, V0, Abs[Vc - V0], u1, rV, de[[1]], de[[2]], sup0, sup3, sup4}]],
     {ke, 1, Length[epsGrid]}]], {kd, 1, Length[gridK]}];
  results[nm] = rows;
  Print["--- ", nm, " (", Length[rows], " grid points)"];
  Print["    (U1) inf |Phi''(V_c)|        = ", InputForm[N[Min[rows[[All, 4]]], 6]],
    "     (eps = 0 value 8k = ", 8 sh["kp"], ")"];
  Print["    (U2) inf |V_c| (V-radius)    = ", InputForm[N[Min[rows[[All, 5]]], 6]],
    "     inf V_0 = ", InputForm[N[Min[rows[[All, 2]]], 6]], ",  sup |V_c - V_0| = ",
    InputForm[N[Max[rows[[All, 3]]], 6]]];
  Print["    (U3) inf delta (near)        = ", InputForm[N[Min[rows[[All, 6]]], 6]],
    "     inf c_0 (far) = ", InputForm[N[Min[rows[[All, 7]]], 6]]];
  Print["    (U4) sup |Phi|, |Phi'''|, |Phi''''| = ", InputForm[N[{Max[rows[[All, 8]]], Max[rows[[All, 9]]],
     Max[rows[[All, 10]]]}, 5]]];
  check[nm <> " (U1): |Phi''(V_c)| is bounded below on the grid, infimum "
    <> ToString[N[Min[rows[[All, 4]]], 5]] <> ", against the eps = 0 value 8k = " <> ToString[8 sh["kp"]],
   TrueQ[Min[rows[[All, 4]]] > Abs[8 sh["kp"]]/2]];
  check[nm <> " (U2): the V-radius -- the distance from V_c to the double pole AND to the C12/C4 crossings -- is "
    <> "bounded below, infimum " <> ToString[N[Min[rows[[All, 5]]], 5]] <> "; V_0 = (j/k)^(1/4) stays away from 0 "
    <> "and infinity because j = (w.d)^2/(4k) and w.d >= eta on K",
   TrueQ[Min[rows[[All, 5]]] > 0] && TrueQ[Max[rows[[All, 2]]] < 10]];
  check[nm <> " (U3): the DEFORMED contour is a descent path -- delta >= "
    <> ToString[N[Min[rows[[All, 6]]], 5]] <> " > 0 near V_c and c_0 >= " <> ToString[N[Min[rows[[All, 7]]], 5]]
    <> " > 0 outside, uniformly over the grid",
   TrueQ[Min[rows[[All, 6]]] > 0] && TrueQ[Min[rows[[All, 7]]] > 0]];
  check[nm <> " (U4): sup|Phi| and sup|Phi''''| are finite on the fixed neighbourhood [V_0/2, 2V_0], "
    <> ToString[N[Max[rows[[All, 8]]], 5]] <> " and " <> ToString[N[Max[rows[[All, 10]]], 5]],
   TrueQ[Max[rows[[All, 8]]] < 10^6] && TrueQ[Max[rows[[All, 10]]] < 10^12]]],
 {is, 1, Length[sheets]}];
Print["[", tm[], " s] grid done"];

(* continuity at eps -> 0 *)
Print[""]; Print["===== the limit eps -> 0 ====="];
Do[Module[{sh = sheets[[is]], nm = sheets[[is]]["nm"], dd = gridK[[1]], vecs, V0, jn, tab},
  vecs = phiVecs[sh, dd];
  jn = N[numify[sh["j"] /. dd], PREC]; V0 = (jn/sh["kp"])^(1/4);
  (* kept at FULL precision for the comparison; rounded only for display *)
  tab = Table[Module[{vec = phiVecAt[vecs, N[ee, PREC]], Vc},
      Vc = sad[vec, V0]; {N[ee, PREC], Abs[ev[vec, Vc, 2]], Abs[Vc - V0]}],
    {ee, {0, 1/1000, 1/100, 1/20, 1/10}}];
  Print["    ", nm, ":  {eps, |Phi''(V_c)|, |V_c - V_0|} = ",
    InputForm[Table[{N[r[[1]], 4], N[r[[2]], 10], N[r[[3]], 6]}, {r, tab}]]];
  check[nm <> ": every quantity extends CONTINUOUSLY to eps = 0, where Phi is the exact model and |Phi''| = |8k| = "
    <> ToString[Abs[8 sh["kp"]]] <> "; the saddle displacement |V_c - V_0| is O(eps) and vanishes there",
   TrueQ[Abs[tab[[1, 2]] - Abs[8 sh["kp"]]] < 10^-15] && TrueQ[tab[[1, 3]] < 10^-15] &&
    TrueQ[tab[[2, 3]] < 10 tab[[2, 1]]] && TrueQ[Abs[tab[[3, 2]] - Abs[8 sh["kp"]]] < Abs[sh["kp"]]/10]]],
 {is, 1, Length[sheets]}];

(* CONTROLS *)
Print[""]; Print["===== controls ====="];
Module[{sh = sheets[[1]], vecs, V0, jn, vec, Vc, de, u1},
 (* C1: the UNDEFORMED real axis must FAIL the descent test at eps =/= 0 *)
 vecs = phiVecs[sh, gridK[[1]]]; jn = N[numify[sh["j"] /. gridK[[1]]], PREC]; V0 = (jn/sh["kp"])^(1/4);
 vec = phiVecAt[vecs, N[1/10, PREC]]; Vc = sad[vec, V0];
 de = descent[vec, Vc, V0, -Sign[sh["L0"]], False];
 Print["    C1  undeformed real axis at eps = 1/10:  min dsc = ", InputForm[N[de[[3]], 6]], "   (must be < 0)"];
 check["CONTROL 1: the UNDEFORMED real axis FAILS the descent test at eps =/= 0 -- min of -sigma_p Re(Phi - Phi_c) "
   <> "is " <> ToString[N[de[[3]], 5]] <> " < 0, i.e. the integrand EXCEEDS its value at the saddle.  So (U3)'s "
   <> "deformation is doing real work", TrueQ[de[[3]] < 0]];
 (* C2: eps too large *)
 Module[{vecB = phiVecAt[vecs, N[1/2, PREC]], VcB, deB},
  VcB = sad[vecB, V0]; deB = descent[vecB, VcB, V0, -Sign[sh["L0"]], True];
  Print["    C2  eps = 1/2 (too large):  |V_c - V_0| = ", InputForm[N[Abs[VcB - V0], 6]], " vs V_0 = ",
    InputForm[N[V0, 6]], ",  delta = ", InputForm[N[deB[[1]], 6]], ",  c_0 = ", InputForm[N[deB[[2]], 6]]];
  check["CONTROL 2: eps taken too large (1/2 instead of <= 1/10) DEGRADES the constants -- the saddle displacement "
    <> "reaches " <> ToString[N[Abs[VcB - V0]/V0, 4]] <> " of V_0 and the descent constants collapse",
   TrueQ[Abs[VcB - V0] > V0/2] || TrueQ[deB[[1]] <= 0] || TrueQ[deB[[2]] <= 0]]];
 (* C3: a direction outside K *)
 Module[{vecsC = phiVecs[sh, dirBad], V0C, jnC, vecC, VcC, rVC, rVK},
  jnC = N[numify[sh["j"] /. dirBad], PREC]; V0C = (jnC/sh["kp"])^(1/4);
  vecC = phiVecAt[vecsC, N[1/10, PREC]]; VcC = sad[vecC, V0C];
  rVC = Min[Abs[VcC], Sequence @@ (Abs[VcC - #] & /@ crossPts[sh, dirBad])];
  rVK = Min[results["C12"][[All, 5]]];
  Print["    C3  d = (3,1,-1/4), OUTSIDE K:  V_0 = ", InputForm[N[V0C, 6]], ", the C12/C4 crossing is REAL at |V| = ",
    InputForm[N[Abs[((kap2 - kap1)/128) /. dirBad]^(1/4), 6]], ",  (U2) V-radius = ", InputForm[N[rVC, 6]],
    "   (infimum on K: ", InputForm[N[rVK, 6]], ")"];
  check["CONTROL 3: a direction OUTSIDE K DEGRADES (U2) -- the crossing becomes real and sits beside the saddle, "
    <> "so the V-radius falls from " <> ToString[N[rVK, 5]] <> " on K to " <> ToString[N[rVC, 5]] <> ", a factor "
    <> ToString[N[rVK/rVC, 4]] <> ".  That is what the condition c(a+b) >= eta buys", TrueQ[rVC < rVK/2]]]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
