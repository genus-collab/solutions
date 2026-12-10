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
(* ::Package:: *)

(* ==========================================================================
   e7lg-asv7.wls   --  the E7 analogue of thm:E6analyticV, for the four CLEAN contours of the type-E7 mirror.

   CONVENTIONS.  Lambda = -lambda (e7lg-local.wls).  P(Lambda, mu; u) = Praw(mu, -Lambda; u), u[0] -> 1;
   u = (u[1],...,u[7]) are the characters of the seven fundamental representations, u(0) = W(xi) = (-2,3,-3,0,1,0,0)
   and du/dtau|_0 = L_W (verify-E7-group.wls S9).  The family is POLYNOMIAL in u and tau |-> u(tau) is holomorphic
   with invertible differential at 0, so every estimate is carried out in v := u - W(xi); |v|_inf <= C_u |tau|_inf
   with C_u = max_i sum_c |L_W[i,c]| = 8 to first order.  Every tau-DERIVATIVE at tau = 0 is exact in these
   coordinates: d_c = sum_i L_W[i,c] d/du[i].

   P = A_3 Lambda^3 + A_2 Lambda^2 + A_1 Lambda + A_0,  A_3 = -mu^22 (mu^2-1)^2 (mu^2+1)^4  (u-independent), and
   at tau = 0,  P = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k in {4,6,12}} (1 - Lambda mu^k + mu^{2k}),
   so the three rational components are C_k : Lambda = mu^k + mu^-k, k = 4, 6, 12.

   THE FOUR CLEAN CONTOURS.  mu = mu_0 e^u, u = x + i y in Sigma := {|Im u| < delta}, delta = pi/144 (so k delta
   <= pi/12 on each).  On each, Lambda_* = s . 2 cosh(k u):
       A   C12,  mu_0 = e^{i pi/6}   = zeta^2 ,  k = 12, s = +1,  branch 2''  w = ( 1, 6,-4,-4, 0,      0,      0)
       B   C12,  mu_0 = e^{i pi/12}  = zeta   ,  k = 12, s = -1,  branch 2'   w = (-1, 0,-4, 4,-3Sqrt2, 3Sqrt2, 0)
       C   C12,  mu_0 = e^{i 5pi/12} = zeta^5 ,  k = 12, s = -1,  branch 2    w = (-1, 0,-4, 4, 3Sqrt2,-3Sqrt2, 0)
       D   C6,   mu_0 = e^{i pi/6}   = zeta^2 ,  k =  6, s = -1,  branch 4    w = (-1, 0, 2,-2, 0,      0,      0)
   (zeta = e^{i pi/12}, a primitive 24th root of unity; sector order [-1],[4],[3],[6],[8],[8'],[4']).

   WHAT IS ESTABLISHED (the three facts of the proof of thm:E6analyticV, with explicit constants):
     S0  exact structure: A_3; the reflection mu^56 P(1/mu) = P(mu); the tau = 0 factorisation; the shift
         u[3] -> u[3] - Lambda; the mu-WINDOWS [v_j, d_j] of the u-dependent parts of A_0, A_1, A_2 and the
         constants S_j, with non-vacuity (the endpoints ARE u-dependent, the next powers out are NOT).
     S1  (F1)  |A_3| >= c_a max(e^{22x}, e^{34x}) on Sigma with c_a > 0 explicit: A_3 is zero-free there.
     S2  (F2)  m_a cosh(kx) <= |Lambda_*| <= 2 cosh(kx) and |Lambda_* - Lambda_j| >= d_j cosh(K_j x), explicit.
     S3  (F3)  |delta A_j(mu)| <= S_j |v| max(e^{v_j x}, e^{d_j x}); Rouche with radius rho = 2E/(F D_1 D_2),
         E := (1.44 |dA_2| |L_*|^2 + 1.2 |dA_1| |L_*| + |dA_0|)/|A_3|, gives eta := rho/|Lambda_*| <=
         K_R |v| e^{-gamma |x|}, gamma > 0 explicit; numerics at |v| = 1e-3.
     S4  the critical point: S''(0;0) = k^2 exactly; the other two sheets carry DIFFERENT critical values there
         (the contour is clean); u_c(tau) persists, unique by the argument principle, S''(u_c(tau);tau) ~ k^2.
     S5  the Laplace data: Pi/(leading term) extrapolates to 1; (2/h) d_c log Pi -> w_c in all SEVEN directions
         at tau = 0 (exactly in Q(zeta_24), and through the period numerically); and
         d_c log Pi = h d_c S(u_c) - (1/2) d_c log S'' + O(1/h) at a sample tau /= 0.
   Every control must be DETECTED (the control quantity must FAIL its own test).

   PASS/FAIL, exit code 1 on any failure.  Optional argument: a string of contour letters, e.g. "AD".
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[mm, If[TrueQ[Last[mm]], AppendTo[$msgLog, ToString[Extract[mm, {1, 1}, HoldForm], InputForm]]]]];
(* every quadrature result is guarded: a non-numeric return is reported and poisons its check *)
safeN[r_] := If[NumericQ[r], r, Print["  !!  a quadrature returned a non-number -- the check that uses it will FAIL"]; $Failed];
DIR = pkgData <> "/";
Print["e7lg-asv7.wls   ", DateString[]];
args = Rest[$ScriptCommandLine];
onlyC = If[args === {} || First[args] === "", {"A", "B", "C", "D"}, Characters[ToUpperCase[First[args]]]];
Print["contours treated: ", onlyC];

prec = 150; hp = 60; wp = 35;
deltaStrip = Pi/144;
Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3},
   {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = {"[-1]", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"};
us = Table[u[i], {i, 7}];

(* ============================== S0 ============================== *)
section["S0  the curve, its tau = 0 factorisation, and the mu-windows of the u-dependence"];
Praw = Get[DIR <> "e7lg/curveE7-raw.m"];
P = Expand[Praw /. {u[0] -> 1, \[Lambda] -> -LL, \[Mu] -> m}];
A = Table[Collect[Coefficient[P, LL, j], m], {j, 0, 3}];
chk["A_3 = -mu^22 (mu^2-1)^2 (mu^2+1)^4 exactly, independent of u",
  Expand[A[[4]] + m^22 (m^2 - 1)^2 (m^2 + 1)^4] === 0 && FreeQ[A[[4]], u]];
chk["the reflection mu^56 P(Lambda, 1/mu; u) = P(Lambda, mu; u) holds identically in (Lambda, mu, u)",
  Expand[m^56 (P /. m -> 1/m) - P] === 0];
sub0 = Thread[us -> Wxi];
P0 = Expand[P /. sub0];
chk["at tau = 0:  P = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k=4,6,12} (1 - Lambda mu^k + mu^{2k})  exactly",
  Expand[P0 - Expand[(m - 1)^2 (m + 1)^2 (m^2 + 1)^4 Product[1 - LL m^kk + m^(2 kk), {kk, {4, 6, 12}}]]] === 0];
chk["the trivalent-node shift: dP/dLambda + dP/du[3] = 0, i.e. P(Lambda,mu;u) = A_0(mu; u - Lambda e_3), and dA_2/du[3] = -3 A_3",
  Expand[D[P, LL] + D[P, u[3]]] === 0 && Expand[D[A[[3]], u[3]] + 3 A[[4]]] === 0];

Acl = Table[PadRight[CoefficientList[A[[j + 1]], m], 57], {j, 0, 3}];
vvs = Table[vv[i], {i, 7}];
winDat = Table[Module[{cl = Acl[[j + 1]], win, Cn},
    win = Select[Range[0, 56], ! FreeQ[cl[[# + 1]], u] &];
    Cn = Table[Module[{g = Expand[cl[[n + 1]] /. Thread[us -> Wxi + vvs]]},
       g = Expand[g - (g /. Thread[vvs -> 0])];
       If[g === 0, 0, Total[Abs[#[[2]]] & /@ CoefficientRules[g, vvs]]]], {n, win}];
    <|"win" -> win, "v" -> Min[win], "d" -> Max[win], "S" -> Total[Cn]|>], {j, 0, 2}];
Do[Print["  A_", j - 1, ":  u-dependent mu-powers ", winDat[[j]]["v"], " .. ", winDat[[j]]["d"],
   " (", Length[winDat[[j]]["win"]], " of 57);   S_", j - 1, " = ", winDat[[j]]["S"]], {j, 3}];
chk["the u-dependent mu-windows are contiguous and equal A_0: [1,55], A_1: [6,50], A_2: [13,43], so (v_j, d_j) are "
   <> "the valuation and the degree of delta A_j := A_j(u) - A_j(W(xi))",
  {winDat[[1]]["v"], winDat[[1]]["d"], winDat[[2]]["v"], winDat[[2]]["d"], winDat[[3]]["v"], winDat[[3]]["d"]} === {1, 55, 6, 50, 13, 43} &&
   And @@ Table[winDat[[j]]["win"] === Range[winDat[[j]]["v"], winDat[[j]]["d"]], {j, 3}]];
ctrl["the windows are SHARP: mu^0, mu^56 in A_0, mu^5, mu^51 in A_1, mu^12, mu^44 in A_2 are u-FREE while the "
   <> "endpoints mu^1, mu^55, mu^6, mu^50, mu^13, mu^43 are u-dependent (so the u-dependence test is not vacuous)",
  And @@ Flatten[Table[Module[{cl = Acl[[j]], vj = winDat[[j]]["v"], dj = winDat[[j]]["d"]},
      {FreeQ[cl[[vj]], u], FreeQ[cl[[dj + 2]], u], ! FreeQ[cl[[vj + 1]], u], ! FreeQ[cl[[dj + 1]], u]}], {j, 3}]]];
SS = Table[winDat[[j]]["S"], {j, 3}];
vwin = Table[winDat[[j]]["v"], {j, 3}]; dwin = Table[winDat[[j]]["d"], {j, 3}];
SigmaE = 576/100 SS[[3]] + 24/10 SS[[2]] + SS[[1]];
Print["  the perturbation constant  5.76 S_2 + 2.4 S_1 + S_0 = ", N[SigmaE, 8]];

(* ============================== contour records ============================== *)
ctrs = <|
  "A" -> <|"lab" -> "A : C12, mu_0 = e^{i pi/6}   (branch 2'')", "k" -> 12, "n0" -> 2, "s" -> 1, "oth" -> {6, 4},
    "br" -> "2''", "w" -> {1, 6, -4, -4, 0, 0, 0}, "wz" -> {1, 6, -4, -4, 0, 0, 0}|>,
  "B" -> <|"lab" -> "B : C12, mu_0 = e^{i pi/12}  (branch 2' )", "k" -> 12, "n0" -> 1, "s" -> -1, "oth" -> {6, 4},
    "br" -> "2'", "w" -> {-1, 0, -4, 4, -3 Sqrt[2], 3 Sqrt[2], 0}, "wz" -> {-1, 0, -4, 4, -3 sq2, 3 sq2, 0}|>,
  "C" -> <|"lab" -> "C : C12, mu_0 = e^{i 5pi/12} (branch 2  )", "k" -> 12, "n0" -> 5, "s" -> -1, "oth" -> {6, 4},
    "br" -> "2", "w" -> {-1, 0, -4, 4, 3 Sqrt[2], -3 Sqrt[2], 0}, "wz" -> {-1, 0, -4, 4, 3 sq2, -3 sq2, 0}|>,
  "D" -> <|"lab" -> "D : C6,  mu_0 = e^{i pi/6}   (branch 4  )", "k" -> 6, "n0" -> 2, "s" -> -1, "oth" -> {12, 4},
    "br" -> "4", "w" -> {-1, 0, 2, -2, 0, 0, 0}, "wz" -> {-1, 0, 2, -2, 0, 0, 0}|>|>;
th[id_] := ctrs[id]["n0"] Pi/12;
lamOf[kk_, id_, uu_] := Module[{mm = Exp[I th[id] + uu]}, mm^kk + mm^-kk];

(* ============================== S1  (F1) ============================== *)
section["S1  (F1)  |A_3| >= c_a max(e^{22x}, e^{34x}) on the strip |Im u| <= pi/144"];
chk["exact lemma: for r >= 0,  r^2 - 2 r c + 1 >= (1-c)(r^2+1) for 0 <= c <= 1, and r^2 + 2 r c + 1 >= (1+c)(r^2+1) "
   <> "for -1 <= c <= 0   (both from 2r <= r^2+1); with t = mu^2, r = |t| = e^{2x}, this gives "
   <> "|t-1|^2 |t+1|^4 >= (1-cmax^+)(1+cmin^-)^2 (r^2+1)^3 >= c_a max(1, e^{12x})",
  Resolve[ForAll[{r, c}, r >= 0 && 0 <= c <= 1, r^2 - 2 r c + 1 >= (1 - c) (r^2 + 1)], Reals] &&
   Resolve[ForAll[{r, c}, r >= 0 && -1 <= c <= 0, r^2 + 2 r c + 1 >= (1 + c) (r^2 + 1)], Reals]];
caOf[id_] := caOf[id] = Module[{ph = 2 th[id], cmx, cmn},
   cmx = MaxValue[{Cos[ph + 2 y], -deltaStrip <= y <= deltaStrip}, y];
   cmn = MinValue[{Cos[ph + 2 y], -deltaStrip <= y <= deltaStrip}, y];
   {(1 - Max[cmx, 0]) (1 + Min[cmn, 0])^2, cmx, cmn}];
a3sym[mm_] := -mm^22 (mm^2 - 1)^2 (mm^2 + 1)^4;
Do[Module[{ca, cmx, cmn, grid, rat},
   {ca, cmx, cmn} = caOf[id];
   Print["  ", ctrs[id]["lab"], ":  arg(mu^2) in ", N[{2 th[id] - 2 deltaStrip, 2 th[id] + 2 deltaStrip}/Degree, 6],
     " deg;  cos in ", N[{cmn, cmx}, 6], ";   c_a = ", N[ca, 6]];
   grid = Flatten[Table[{x, y}, {x, -4, 4, 1/20}, {y, {-deltaStrip, -deltaStrip/2, 0, deltaStrip/2, deltaStrip}}], 1];
   rat = Min[Table[Module[{mm = N[Exp[I th[id] + g[[1]] + I g[[2]]], 40]},
       Abs[a3sym[mm]]/(ca Max[Exp[22 g[[1]]], Exp[34 g[[1]]]])], {g, grid}]];
   chk["  (F1) " <> id <> ":  |A_3| >= " <> ToString[N[ca, 6]] <> " max(e^{22x}, e^{34x}) at all 805 grid points of "
     <> "the strip;  min ratio to the bound = " <> ToString[N[rat, 6]] <> "  (>= 1, and O(1): the constant is sharp "
     <> "to within a factor 20)", rat >= 1 && rat < 20]], {id, onlyC}];
ctrl["contour A's constant c_a = " <> ToString[N[First[caOf["A"]], 6]] <> " FAILS on contour C, where the true "
   <> "constant is " <> ToString[N[First[caOf["C"]], 6]] <> ": the four strips are genuinely different",
  Module[{caA = First[caOf["A"]]},
   Min[Table[Module[{mm = N[Exp[I th["C"] + x], 40]}, Abs[a3sym[mm]]/(caA Max[Exp[22 x], Exp[34 x]])], {x, -2, 2, 1/10}]] < 1]];

(* ============================== S2  (F2) ============================== *)
section["S2  (F2)  the separation of the sheet from the other two roots, uniformly along the contour"];
chk["exact identity for mu = e^{i t + x + i y} and n >= 1:  Re(mu^n + mu^-n) = 2 cos(n t + n y) cosh(n x)  and  "
   <> "Im(mu^n + mu^-n) = 2 sin(n t + n y) sinh(n x)   (verified for n = 1..12)",
  And @@ Table[Module[{e = Exp[I tt + xx + I yy]},
     Simplify[ComplexExpand[Re[e^n + e^-n], TargetFunctions -> {Re, Im}] - 2 Cos[n tt + n yy] Cosh[n xx],
       Element[{tt, xx, yy}, Reals]] === 0 &&
      Simplify[ComplexExpand[Im[e^n + e^-n], TargetFunctions -> {Re, Im}] - 2 Sin[n tt + n yy] Sinh[n xx],
       Element[{tt, xx, yy}, Reals]] === 0], {n, 12}]];
sepOf[id_] := sepOf[id] = Module[{k = ctrs[id]["k"], t = th[id], amn, amx, aM, aX, res},
   {amn, amx} = {MinValue[{2 Cos[k t + k y], -deltaStrip <= y <= deltaStrip}, y],
     MaxValue[{2 Cos[k t + k y], -deltaStrip <= y <= deltaStrip}, y]};
   aM = If[amn > 0, amn, If[amx < 0, -amx, 0]]; aX = Max[Abs[amn], Abs[amx]];
   res = Table[Module[{bmn, bmx, bM, bX, cand},
      {bmn, bmx} = {MinValue[{2 Cos[kp t + kp y], -deltaStrip <= y <= deltaStrip}, y],
        MaxValue[{2 Cos[kp t + kp y], -deltaStrip <= y <= deltaStrip}, y]};
      bM = If[bmn > 0, bmn, If[bmx < 0, -bmx, 0]]; bX = Max[Abs[bmn], Abs[bmx]];
      cand = {};
      If[k > kp && aM > bX, AppendTo[cand, {aM - bX, k, "|a|min - |b|max"}]];
      If[kp > k && bM > aX, AppendTo[cand, {bM - aX, kp, "|b|min - |a|max"}]];
      If[(amx < 0 && bmn > 0) || (bmx < 0 && amn > 0),
       AppendTo[cand, {aM, k, "opposite signs"}]; AppendTo[cand, {bM, kp, "opposite signs"}]];
      First[SortBy[cand, {-#[[2]] &, -#[[1]] &}]]], {kp, ctrs[id]["oth"]}];
   <|"ma" -> 2 Cos[k deltaStrip], "sep" -> res|>];
Do[Module[{k = ctrs[id]["k"], sd, grid, ok, kap},
   sd = sepOf[id];
   Print["  ", ctrs[id]["lab"], ":  m_a = 2 cos(k delta) = ", N[sd["ma"], 7], " <= |Lambda_*| / cosh(", k, "x) <= 2"];
   Do[Print["      vs Lambda_", ctrs[id]["oth"][[i]], " :  |Lambda_* - Lambda| >= ", N[sd["sep"][[i, 1]], 7],
      " cosh(", sd["sep"][[i, 2]], " x)     [rule: ", sd["sep"][[i, 3]], "]"], {i, 2}];
   kap = Table[2/sd["sep"][[i, 1]], {i, 2}];
   Print["      kappa_i := sup |Lambda_*|/D_i <= ", N[kap, 7], ";   F := prod_i (1 - kappa_i/5) = ",
     N[Product[1 - kap[[i]]/5, {i, 2}], 7]];
   grid = Flatten[Table[{x, y}, {x, -4, 4, 1/20}, {y, {-deltaStrip, -deltaStrip/2, 0, deltaStrip/2, deltaStrip}}], 1];
   ok = And @@ Flatten[Table[Module[{uu = N[g[[1]] + I g[[2]], 40], xx = g[[1]], Ls},
        Ls = lamOf[k, id, uu];
        Join[{Abs[Ls] >= sd["ma"] Cosh[k xx] (1 - 10^-25), Abs[Ls] <= 2 Cosh[k xx] (1 + 10^-25),
          Abs[Ls - ctrs[id]["s"] 2 Cosh[k uu]] < 10^-25 Abs[Ls]},
         Table[Abs[Ls - lamOf[ctrs[id]["oth"][[i]], id, uu]] >= sd["sep"][[i, 1]] Cosh[sd["sep"][[i, 2]] xx] (1 - 10^-25),
          {i, 2}]]], {g, grid}]];
   chk["  (F2) " <> id <> ":  |Lambda_*| in [m_a cosh kx, 2 cosh kx], Lambda_* = " <> ToString[ctrs[id]["s"]]
     <> " . 2 cosh(" <> ToString[k] <> " u), and both separation bounds hold at all 805 grid points of the strip", ok]],
 {id, onlyC}];
ctrl["contour A's separation constant " <> ToString[N[First[First[sepOf["A"]["sep"]]], 6]] <> " FAILS for contour D's "
   <> "Lambda_4 separation, whose constant is " <> ToString[N[sepOf["D"]["sep"][[2, 1]], 6]] <> " (the C6 contour is "
   <> "the one with a genuinely weaker separation)",
  Min[Table[Module[{uu = N[x + I deltaStrip, 40]},
      Abs[lamOf[6, "D", uu] - lamOf[4, "D", uu]]/(N[First[First[sepOf["A"]["sep"]]], 40] Cosh[6 x])], {x, -1, 1, 1/20}]] < 1];

(* ============================== S3  (F3) + Rouche ============================== *)
section["S3  (F3) and the Rouche estimate:  eta <= K_R |v| e^{-gamma |x|}, and <= 1/20 for |v| small"];
Print["  |delta A_j(mu)| <= S_j |v| max(e^{v_j x}, e^{d_j x}) for |v|_inf <= 1, with (v_j, d_j, S_j) = ",
  Table[{vwin[[j]], dwin[[j]], SS[[j]]}, {j, 3}]];
KRtab = Association[Table[id -> Module[{k = ctrs[id]["k"], sd = sepOf[id], F, SigK, gam, KR},
     F = Product[1 - (2/sd["sep"][[i, 1]])/5, {i, 2}];
     SigK = k + Total[sd["sep"][[All, 2]]];
     gam = Min[Flatten[Table[{34 + SigK - dwin[[j]] - (j - 1) k, vwin[[j]] - 22 + SigK - (j - 1) k}, {j, 3}]]];
     KR = 16 SigmaE/(F sd["ma"] sd["sep"][[1, 1]] sd["sep"][[2, 1]] First[caOf[id]]);
     <|"F" -> F, "Sig" -> SigK, "gamma" -> gam, "KR" -> KR|>], {id, {"A", "B", "C", "D"}}]];
Do[Print["  ", ctrs[id]["lab"], ":  Sigma := k + K_1 + K_2 = ", KRtab[id]["Sig"], ";  F = ", N[KRtab[id]["F"], 6],
   ";  gamma = ", KRtab[id]["gamma"], ";  K_R = ", ScientificForm[N[KRtab[id]["KR"], 5]],
   ";   eta <= K_R |v| e^{-gamma|x|} <= 1/20 once |v| <= ", ScientificForm[N[1/(20 KRtab[id]["KR"]), 4]],
   "  (i.e. |tau| <= ", ScientificForm[N[1/(160 KRtab[id]["KR"]), 4]], ")"], {id, onlyC}];
chk["the (F3) window conditions hold on every contour treated:  v_j > 22 - Sigma + j k  and  d_j < 34 + Sigma - j k "
   <> "for j = 0,1,2, hence gamma > 0 and eta decays in |x|", And @@ Table[KRtab[id]["gamma"] > 0, {id, onlyC}]];

polyH[cl_, mm_] := Fold[#1 mm + #2 &, 0, Reverse[cl]];
dpolyH[cl_, mm_] := polyH[Table[kk cl[[kk + 1]], {kk, 1, Length[cl] - 1}], mm];
da3sym = D[a3sym[qq], qq];
da3f[z0_] := da3sym /. qq -> z0;
clExpr = Acl[[1 ;; 3]];
clNum[v_List] := N[clExpr /. Thread[us -> SetPrecision[Wxi + v, prec]], prec];
Print["  timing a single coefficient evaluation: ", Round[First[AbsoluteTiming[clNum[ConstantArray[0, 7]]]], 0.01], " s"];
cl0 = clNum[ConstantArray[0, 7]];
sheetN[cl_, mm_, L0_] := Module[{a3 = a3sym[mm], c2 = polyH[cl[[3]], mm], c1 = polyH[cl[[2]], mm], c0 = polyH[cl[[1]], mm], L = L0, j},
   Do[L = L - (((a3 L + c2) L + c1) L + c0)/((3 a3 L + 2 c2) L + c1), {j, 8}]; L];
residN[cl_, mm_, L_] := Abs[(((a3sym[mm] L + polyH[cl[[3]], mm]) L + polyH[cl[[2]], mm]) L + polyH[cl[[1]], mm])]/(Abs[a3sym[mm]] Abs[L]^3);
otherTwo[cl_, mm_, Lr_] := Module[{a3 = a3sym[mm], b, c, sq},
   b = polyH[cl[[3]], mm] + a3 Lr; c = polyH[cl[[2]], mm] + Lr b; sq = Sqrt[b^2 - 4 a3 c];
   If[Abs[b + sq] >= Abs[b - sq], {-(b + sq)/(2 a3), -2 c/(b + sq)}, {-(b - sq)/(2 a3), -2 c/(b - sq)}]];
SeedRandom[70707];
vscales = {10^-3, 10^-4};
(* the SAME three unit directions at both scales, so that eta(1e-3)/eta(1e-4) tests linearity in |v| *)
vdirs = Table[Module[{r = RandomComplex[{-1 - I, 1 + I}, 7]}, SetPrecision[r/Max[Abs[r]], prec]], {3}];
vsamp = Association[Table[sc -> (SetPrecision[sc #, prec] & /@ vdirs), {sc, vscales}]];
Print["  three random complex directions at each of |v|_inf = 1e-3 and 1e-4  (|tau| ~ |v|/8 through du/dtau = L_W)"];
rouStats[id_, v_] := Module[{k = ctrs[id]["k"], F = KRtab[id]["F"], gam = KRtab[id]["gamma"], cl = clNum[v], nv = Max[Abs[v]]},
   Flatten[Table[Module[{uu = SetPrecision[x + I y, prec], mm, Ls, Ds, dA, Ee, etaT, Lr, oth, etaA},
      mm = Exp[I th[id] + uu]; Ls = mm^k + mm^-k;
      Ds = Table[Abs[Ls - (mm^kp + mm^-kp)], {kp, ctrs[id]["oth"]}];
      dA = Table[Abs[polyH[cl[[j]] - cl0[[j]], mm]], {j, 3}];
      Ee = (144/100 dA[[3]] Abs[Ls]^2 + 12/10 dA[[2]] Abs[Ls] + dA[[1]])/Abs[a3sym[mm]];
      etaT = 2 Ee/(F Abs[Ls] Ds[[1]] Ds[[2]]);
      Lr = sheetN[cl, mm, Ls]; etaA = Abs[Lr/Ls - 1]; oth = otherTwo[cl, mm, Lr];
      {etaT, etaA, etaT Exp[gam Abs[x]]/nv, etaA <= etaT, Min[Abs[oth/Ls - 1]] > 4 etaT, residN[cl, mm, Lr]}],
     {x, -4, 4, 1/4}, {y, {-deltaStrip, 0, deltaStrip}}], 1]];
Do[Module[{KR = KRtab[id]["KR"], gam = KRtab[id]["gamma"], st, mx},
   st = Association[Table[sc -> Join @@ (rouStats[id, #] & /@ vsamp[sc]), {sc, vscales}]];
   mx = Association[Table[sc -> Table[Max[st[sc][[All, i]]], {i, {1, 2, 3, 6}}], {sc, vscales}]];
   Do[Print["  ", ctrs[id]["lab"], ",  |v| = ", ScientificForm[N[sc, 2]], ":  max eta_Rouche = ", N[mx[sc][[1]], 4],
      ";  max |Lambda/Lambda_* - 1| = ", N[mx[sc][[2]], 4], ";  max eta e^{", gam, "|x|}/|v| = ", N[mx[sc][[3]], 5],
      "  (closed form K_R = ", ScientificForm[N[KR, 4]], ");  max Newton residual = ", N[mx[sc][[4]], 3]], {sc, vscales}];
   Print["      linearity in |v|:  max eta(1e-3) / max eta(1e-4) = ", N[mx[10^-3][[1]]/mx[10^-4][[1]], 6], "  (expected 10)"];
   chk["  (F3)/Rouche " <> id <> ":  at 3 x 33 x 3 points and both scales, the sheet root is inside the Rouche disc "
     <> "(|Lambda/Lambda_* - 1| <= eta_Rouche), the other two roots are outside 4 eta, the observed eta e^{gamma|x|}/|v| "
     <> "is below the closed-form K_R, and Newton's relative residual is < 1e-40",
    And @@ Flatten[Table[{And @@ st[sc][[All, 4]], And @@ st[sc][[All, 5]], mx[sc][[3]] < KR, mx[sc][[4]] < 10^-40}, {sc, vscales}]]];
   chk["  (F3)/Rouche " <> id <> ":  eta_Rouche < 1/20 everywhere on the strip at |v| = 1e-4, and eta is LINEAR in "
     <> "|v| (the ratio of the two scales is 10 to 1%), so eta <= " <> ToString[N[mx[10^-4][[3]], 5]]
     <> " |v| e^{-" <> ToString[gam] <> "|x|} <= 1/20 for |v| <= " <> ToString[ScientificForm[N[1/(20 mx[10^-4][[3]]), 3]]],
    mx[10^-4][[1]] < 1/20 && Abs[mx[10^-3][[1]]/mx[10^-4][[1]] - 10] < 1/10]], {id, onlyC}];
ctrl["the sheet is NOT selected automatically: Newton started from the neighbouring root Lambda_{k'} at mu = mu_0, "
   <> "|v| = 1e-3, converges to that root, not to the sheet (|Lambda/Lambda_* - 1| > 1/5) -- the trap of an "
   <> "unguarded root finder",
  Module[{id = First[onlyC], k, cl, mm, Ls, Lo, Lr},
   k = ctrs[id]["k"]; cl = clNum[First[vsamp[10^-3]]]; mm = Exp[I th[id]]; Ls = mm^k + mm^-k;
   Lo = mm^(ctrs[id]["oth"][[1]]) + mm^-(ctrs[id]["oth"][[1]]);
   Lr = sheetN[cl, mm, Lo]; Abs[Lr/Ls - 1] > 1/5]];

(* ============================== tau-dependent machinery ============================== *)
(* the tau-points are indexed by integers so that the memoised coefficient lists are looked up by an integer key *)
tau0 = SetPrecision[{1, -2, 3, 1, -1, 2, 1}/400, prec];
v0 = SetPrecision[LW . tau0, prec];
dfd = 10^-9;
vAt[0] = ConstantArray[0, 7]; vAt[1] = v0;
Do[vAt[2 c] = SetPrecision[v0 + dfd LW . UnitVector[7, c], prec];
  vAt[2 c + 1] = SetPrecision[v0 - dfd LW . UnitVector[7, c], prec], {c, 7}];
clAt[i_Integer] := clAt[i] = clNum[vAt[i]];
Sfun[id_, i_Integer, uu_?NumericQ] := Module[{k = ctrs[id]["k"], mm, Ls},
   mm = Exp[I th[id] + SetPrecision[uu, hp]]; Ls = mm^k + mm^-k;
   Log[ctrs[id]["s"] sheetN[clAt[i], mm, Ls]]];
Spfun[id_, i_Integer, uu_?NumericQ] := Module[{k = ctrs[id]["k"], cl = clAt[i], mm, Ls, L, dL},
   mm = Exp[I th[id] + SetPrecision[uu, hp]]; Ls = mm^k + mm^-k; L = sheetN[cl, mm, Ls];
   dL = -(((da3f[mm] L + dpolyH[cl[[3]], mm]) L + dpolyH[cl[[2]], mm]) L + dpolyH[cl[[1]], mm])/
     ((3 a3sym[mm] L + 2 polyH[cl[[3]], mm]) L + polyH[cl[[2]], mm]);
   mm dL/L];
Sppfun[id_, i_Integer, uu_] := Module[{d = 10^-20}, (Spfun[id, i, uu + d] - Spfun[id, i, uu - d])/(2 d)];
ucrit[id_, i_Integer] := ucrit[id, i] = uu /. FindRoot[Spfun[id, i, uu] == 0, {uu, 0}, WorkingPrecision -> 45,
    AccuracyGoal -> 30, PrecisionGoal -> 30];
Uhalf[id_] := If[ctrs[id]["k"] == 12, 3/10, 1/2];
PiN[id_, i_Integer, h_] := PiN[id, i, h] = Module[{uc = ucrit[id, i], Sc, f, U = Uhalf[id]},
   Sc = Sfun[id, i, uc];
   f[uu_?NumericQ] := Exp[h (Sfun[id, i, uu] - Sc)];
   safeN[Quiet[NIntegrate[f[uu], {uu, -U, Re[uc], U}, WorkingPrecision -> wp, PrecisionGoal -> 22,
      AccuracyGoal -> 28, MaxRecursion -> 25], {NIntegrate::precw, NIntegrate::slwcon}]]];
(* fit  a + b_1/h + ... + b_{n-1}/h^{n-1}  through n values and return a: the h -> infinity limit *)
extrapN[vals_, hv_] := Module[{n = Length[hv]},
   If[! And @@ (NumericQ /@ vals), $Failed, First[LinearSolve[Table[hv[[i]]^-(j - 1), {i, n}, {j, n}], vals]]]];
extrap3[vals_, hv_] := extrapN[vals, hv];
nzeros[id_, i_Integer, R_] := Chop[safeN[Quiet[NIntegrate[Module[{uu = R Exp[2 Pi I q], d = 10^-15},
       R Exp[2 Pi I q] ((Spfun[id, i, uu + d] - Spfun[id, i, uu - d])/(2 d))/Spfun[id, i, uu]],
      {q, 0, 1}, WorkingPrecision -> 25, PrecisionGoal -> 8, MaxRecursion -> 12], {NIntegrate::precw}]], 10^-6];

(* ============================== S4 ============================== *)
section["S4  the critical point at tau = 0, its cleanness, and its persistence in tau"];
Print["  sample tau_0 = (1,-2,3,1,-1,2,1)/400,  |tau_0| = ", N[Max[Abs[tau0]], 4], ";  v_0 = L_W tau_0, |v_0| = ", N[Max[Abs[v0]], 4]];
Do[Module[{k = ctrs[id]["k"], s = ctrs[id]["s"], vals, uc, s2, nz0, nz1, R},
   R = N[Pi/(4 k), 30];
   chk["  " <> id <> ":  at tau = 0, Lambda_* = " <> ToString[s] <> " . 2 cosh(" <> ToString[k] <> " u) exactly, so "
     <> "S = log(2 cosh(" <> ToString[k] <> " u)) with S'(0) = 0 and S''(0) = " <> ToString[k^2] <> " exactly",
    Simplify[lamOf[k, id, uu] - s 2 Cosh[k uu]] === 0 && (D[Log[2 Cosh[k uu]], uu] /. uu -> 0) === 0 &&
     (D[Log[2 Cosh[k uu]], {uu, 2}] /. uu -> 0) === k^2];
   vals = N[Join[{lamOf[k, id, 0]}, Table[lamOf[kp, id, 0], {kp, ctrs[id]["oth"]}]], 40];
   Print["      the three sheet values at u = 0:  ", N[vals, 8], ";   min pairwise gap = ",
     N[Min[Abs[Subtract @@@ Subsets[vals, {2}]]], 8]];
   chk["  " <> id <> ":  CLEAN -- the three sheets take pairwise DISTINCT values at the critical point (min gap >= 1), "
     <> "so the critical point of the chosen sheet has no colliding partner",
    Min[Abs[Subtract @@@ Subsets[vals, {2}]]] >= 1];
   nz0 = nzeros[id, 0, R]; uc = ucrit[id, 1]; s2 = Sppfun[id, 1, uc]; nz1 = nzeros[id, 1, R];
   Print["      u_c(tau_0) = ", N[uc, 10], ";  S''(u_c(tau_0); tau_0) = ", N[s2, 12], "  (S''(0;0) = ", k^2,
     ");  zeros of S' in |u| < pi/(4k) by the argument principle: ", N[nz0, 6], " at tau = 0, ", N[nz1, 6], " at tau_0"];
   chk["  " <> id <> ":  the critical point persists -- S' has EXACTLY ONE zero in |u| < pi/(4k) both at tau = 0 and "
     <> "at tau_0, u_c(tau_0) = O(|tau_0|), and S''(u_c(tau_0); tau_0) is within 10% of k^2 = " <> ToString[k^2]
     <> " (nondegenerate, so the implicit function theorem applies)",
    Abs[nz0 - 1] < 1/20 && Abs[nz1 - 1] < 1/20 && Abs[uc] < 1/20 && Abs[s2/k^2 - 1] < 1/10]], {id, onlyC}];

(* ============================== S5 ============================== *)
section["S5  the read-off in all seven directions, and the Laplace expansion with its tau-derivative"];
dPall = Table[Expand[Sum[(D[P, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPl0 = D[P0, LL];
iotaOf[id_] := iotaOf[id] = Table[Cancel[Together[(-dPall[[c]]/dPl0) /. LL -> (m^ctrs[id]["k"] + m^-ctrs[id]["k"])]], {c, 7}];
redz[e_] := PolynomialRemainder[Expand[e], z^8 - z^4 + 1, z];
evalZ[f_, n0_] := Module[{g = Together[f], num, den, cl},
   num = Expand[Numerator[g]]; den = Expand[Denominator[g]];
   cl = CoefficientList[num, m]; num = Sum[cl[[j + 1]] z^Mod[n0 j, 24], {j, 0, Length[cl] - 1}];
   cl = CoefficientList[den, m]; den = Sum[cl[[j + 1]] z^Mod[n0 j, 24], {j, 0, Length[cl] - 1}];
   {redz[num], redz[den]}];
chk["Sqrt[2] = zeta + zeta^3 - zeta^5 in Q(zeta_24) = Q[z]/(z^8 - z^4 + 1)  (so the w-vectors of branches 2, 2' are "
   <> "exact elements of that field)", redz[Expand[(z + z^3 - z^5)^2 - 2]] === 0];
Do[Module[{k = ctrs[id]["k"], n0 = ctrs[id]["n0"], ins = iotaOf[id], lst, ok},
   lst = evalZ[m^k + m^-k, n0];
   ok = Table[Module[{nd = evalZ[ins[[c]], n0], wc = ctrs[id]["wz"][[c]] /. sq2 -> z + z^3 - z^5},
      redz[Expand[2 nd[[1]] lst[[2]] - wc nd[[2]] lst[[1]]]] === 0], {c, 7}];
   chk["  read-off " <> id <> ", EXACTLY in Q(zeta_24):  2 (d_c Lambda)/Lambda at mu_0 equals w^(" <> ctrs[id]["br"]
     <> ") = " <> ToString[ctrs[id]["w"], InputForm] <> " in all seven directions", And @@ ok]], {id, onlyC}];
ctrl["the same exact test against the WRONG branch fails: contour A's read-off is not branch 4's w-vector",
  Module[{ins = iotaOf["A"], lst = evalZ[m^12 + m^-12, 2]},
   ! And @@ Table[redz[Expand[2 First[evalZ[ins[[c]], 2]] lst[[2]] - ctrs["D"]["w"][[c]] Last[evalZ[ins[[c]], 2]] lst[[1]]]] === 0, {c, 7}]]];

theta = 1/5;
hsOf[id_] := N[If[ctrs[id]["k"] == 12, Table[-kk Exp[I theta], {kk, {40, 80, 160}}],
    Table[-kk Exp[I theta], {kk, {80, 160, 320}}]], 60];
(* at tau = 0 the integrals are elementary, so a fourth value of h and a four-term fit are affordable *)
hsRO[id_] := N[If[ctrs[id]["k"] == 12, Table[-kk Exp[I theta], {kk, {40, 80, 160, 320}}],
    Table[-kk Exp[I theta], {kk, {80, 160, 320, 640}}]], 60];
(* at tau = 0 the sheet is Lambda_* exactly, so the period and its tau-derivative are explicit;
   the integrand is normalised as cosh(k u)^h = e^{h (S(u) - S(0))}, so both integrals are O(1) *)
Do[Module[{k = ctrs[id]["k"], s = ctrs[id]["s"], ins = iotaOf[id], hs = hsRO[id], nh, U, dens, rows, ctlw, ctlrow},
   U = Uhalf[id]; nh = Length[hs];
   dens = Table[With[{hh = hs[[j]]},
      safeN[Quiet[NIntegrate[Cosh[k uu]^hh, {uu, -U, 0, U}, WorkingPrecision -> 60, PrecisionGoal -> 30,
         AccuracyGoal -> 40, MaxRecursion -> 30], {NIntegrate::precw, NIntegrate::slwcon}]]], {j, nh}];
   rows = Table[Module[{fc, vals},
      fc[uu_?NumericQ] := (ins[[c]] /. m -> Exp[I th[id] + SetPrecision[uu, 80]])/(s 2 Cosh[k SetPrecision[uu, 80]]);
      vals = Table[With[{hh = hs[[j]]},
         2 safeN[Quiet[NIntegrate[Cosh[k uu]^hh fc[uu], {uu, -U, 0, U}, WorkingPrecision -> 60, PrecisionGoal -> 30,
             AccuracyGoal -> 40, MaxRecursion -> 30], {NIntegrate::precw, NIntegrate::slwcon}]]/dens[[j]]], {j, nh}];
      {extrapN[vals, hs], N[ctrs[id]["w"][[c]], 20]}], {c, 7}];
   Print["  ", ctrs[id]["lab"], ":  2 lim (1/h) d_c log Pi  vs  w_c  (", nh, "-term fit from |h| = ", Round[Abs[hs]], "):"];
   Do[Print["      ", secN[[c]], "   ", N[rows[[c, 1]], 12], "   vs   ", N[rows[[c, 2]], 12], "     |diff| = ",
      N[Abs[rows[[c, 1]] - rows[[c, 2]]], 3]], {c, 7}];
   chk["  read-off through the PERIOD, " <> id <> ":  2 lim_{h -> inf} (1/h) d_c log Pi = w_c in all seven "
     <> "directions (agreement to 1e-8)",
    And @@ (NumericQ /@ rows[[All, 1]]) &&
     Max[Table[Abs[rows[[c, 1]] - rows[[c, 2]]], {c, 7}]] < 10^-8];
   ctlw = ctrs[If[id === "D", "A", "D"]]["w"];
   ctlrow = Max[Table[Abs[rows[[c, 1]] - ctlw[[c]]], {c, 7}]];
   ctrl["  " <> id <> ":  the same extrapolated read-off does NOT match another branch's w-vector (max mismatch "
     <> ToString[N[ctlrow, 4]] <> " > 1)", NumericQ[ctlrow] && ctlrow > 1]], {id, onlyC}];

Do[Module[{k = ctrs[id]["k"], hs = hsOf[id], uc, s2, ratios, rInf, rWrong, rows},
   uc = ucrit[id, 1]; s2 = Sppfun[id, 1, uc];
   ratios = Table[PiN[id, 1, h]/Sqrt[2 Pi/(-h s2)], {h, hs}];
   rInf = extrap3[ratios, hs];
   rWrong = extrap3[Table[PiN[id, 1, h]/Sqrt[2 Pi/(-h k^2)], {h, hs}], hs];
   Print["  ", ctrs[id]["lab"], ":  Laplace ratios at |h| = ", Round[Abs[hs]], " : ", N[ratios, 10], ";  extrapolated ",
     N[rInf, 10], ";  with S''(0;0) = ", k^2, " instead: ", N[rWrong, 10]];
   chk["  Laplace " <> id <> ":  Pi / (e^{h S(u_c)} sqrt(2 pi/(-h S''(u_c)))) extrapolates to 1 (to 1e-6)",
    NumericQ[rInf] && Abs[rInf - 1] < 10^-6];
   ctrl["  Laplace " <> id <> ":  with S''(0;0) = " <> ToString[k^2] <> " in place of S''(u_c(tau_0); tau_0) the "
     <> "extrapolated ratio differs from 1 by " <> ToString[N[Abs[rWrong - 1], 4]] <> " (> 1e-4)",
    NumericQ[rWrong] && Abs[rWrong - 1] > 10^-4];
   rows = Table[Module[{ip = 2 c, im = 2 c + 1, dS, dS0, dPref, Dh, DhW},
      dS = (Sfun[id, ip, uc] - Sfun[id, im, uc])/(2 dfd);
      dS0 = (Sfun[id, ip, 0] - Sfun[id, im, 0])/(2 dfd);
      dPref = -(1/2) (Log[Sppfun[id, ip, ucrit[id, ip]]] - Log[Sppfun[id, im, ucrit[id, im]]])/(2 dfd);
      (* PiN is normalised by e^{h S(u_c(tau);tau)}, so d_c log PiN = d_c log Pi - h d_c S(u_c) exactly *)
      Dh = Table[(Log[PiN[id, ip, h]] - Log[PiN[id, im, h]])/(2 dfd), {h, hs}];
      DhW = Table[Dh[[j]] + hs[[j]] (dS - dS0), {j, 3}];
      {Abs[extrap3[Dh, hs] - dPref], Abs[extrap3[DhW, hs] - dPref], N[extrap3[Dh, hs], 8], N[dPref, 8]}], {c, 7}];
   Print["      d_c log Pi - h d_c S(u_c)  extrapolated  vs  -(1/2) d_c log S''(u_c(tau); tau):"];
   Do[Print["      ", secN[[c]], "   ", rows[[c, 3]], "   vs   ", rows[[c, 4]], "     |diff| = ", N[rows[[c, 1]], 3]], {c, 7}];
   chk["  differentiability " <> id <> ":  in all seven directions d_c log Pi = h d_c S(u_c) - (1/2) d_c log S''(u_c) "
     <> "+ O(1/h)  (extrapolated agreement to 1e-4)", NumericQ[Max[rows[[All, 1]]]] && Max[rows[[All, 1]]] < 10^-4];
   ctrl["  differentiability " <> id <> ":  with d_c S taken at u = 0 instead of u_c(tau_0) the h-linear term does "
     <> "not cancel (max mismatch " <> ToString[N[Max[rows[[All, 2]]], 4]] <> " > 1e-2)",
    NumericQ[Max[rows[[All, 2]]]] && Max[rows[[All, 2]]] > 10^-2]], {id, onlyC}];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
  Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[600]]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
