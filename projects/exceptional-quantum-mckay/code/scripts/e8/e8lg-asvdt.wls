(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-asvdt.wls : the constants of thm:E8dtsplit (the split-sheet contour of branch 4') at the eight doubled tangencies
   C15^2 + C30, Lambda0 = 2, mu0 = w^j, j in {4, 28, 44, 52, 68, 76, 92, 116}, on the strip |Im u| < pi/360, mu = mu0 e^u,
   where the doubled sheet is Lambda15 = 2 cosh(15 u) and its two split motions g, g' (lem:E8split) are Laurent polynomials.
   S0  the split motions at the point: which of g_+, g_- carries w^(4') (the sheet C15'), the other (w^(1) + b30)/2;
       g + g' and g g' are rational (the two motions are conjugate over Q(sqrt 5)).
   S1  (F1)  |A_9| >= c_a max(e^{106x}, e^{134x}) on the strip (the 28-root lemma of e8lg-asv.wls at these eight points).
   S2  (F2)  the separation of Lambda15 from the seven other sheets on |x| >= delta1 = pi/60: from the tangent sheet C30 by
       d30 cosh(30x), d30 = 2 cos(pi/12) - 2 cosh(15 delta1)/cosh(30 delta1), and from C5, C6, C10 (twice), Q+-, by the rules
       of e8lg-asv.wls with K = 15; verified on a grid.
   S3  Step 3 of the theorem (the PAIR): Rouche on the circle |Lambda - Lambda15| = R = (1/2) min_j D_j against tau = 0:
       eta_pair <= sum_{m,e} K_{m,e} |v|^m e^{-gamma_{m,e}|x|} with gamma = min(284 - nu' - 15e, nu + 44 - 15e) >= 0 from the
       windows of e8lg-asv0.m, and |v| <= r_pair; numerically at the samples of e8lg-asv0.m: exactly two roots in the disc,
       the seven others outside, on delta1 <= |x| <= 4.
   S4  Step 2 of the theorem (the WINDOW): the first-order split curve P_ref; the exact structure P_1 - P_1^ref = (Lambda -
       Lambda15)^2 B_1, P_2 - P_2^ref = (Lambda - Lambda15) B_2 (exact synthetic divisions by Lambda - Lambda15, identities in
       the direction dd), B_3 = P_3; the growth of B_1, B_2, B_3 along the strip and the lower bound of |g - g'| e^{-12|x|} for
       the sector directions [5], [5'], [10], [10'] and three random real directions (the cone K); the resulting radius
       r_2(X; d) of the two-disc Rouche on |x| <= X and its decay in X; numerically at the samples: the two roots nearest
       Lambda15 against Lambda15 + v.g and Lambda15 + v.g', the OBSERVED window X_obs(|v|) on which each root lies within half
       the twin separation of its prediction, its growth with log(1/|v|) at the rate 1/6 of the theorem, and the control that
       the window is finite at the coarsest scale.
   Every control must be detected.  PASS/FAIL, exit code 1 on failure.  Reads e8-group-data.m, curveE8-op.m, e8-prep.m,
   e8lg-dbl.m, e8lg-ins.m, e8lg-asv0.m.  No kernel-heavy passes.  Writes data/e8lg-asvdt.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
sf[x_] := ToString[N[x, 4], InputForm];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
Print["e8lg-asvdt.wls   ", DateString[]];
prec = 150; deltaStrip = Pi/360; delta1 = Pi/60;
secN = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; pd = Get[dataDir <> "/e8-prep.m"];
dbl = Get[dataDir <> "/e8lg-dbl.m"]; insd = Get[dataDir <> "/e8lg-ins.m"]; a0 = Get[dataDir <> "/e8lg-asv0.m"];
{LW, wch, cyc, irrNames, cfpt} = {"LW", "wch", "cyclotomic", "irrNames", "cfpt"} /. gd;
{Pe0, dPe0, dPeVars0, d, Ad} = {"Pe", "dPe", "dPeVars", "d", "Ad"} /. cd0;
{D1, H2, C3} = {"D1", "H2", "C3"} /. pd;
{windows, rouche, A0lists, scInv} = {"windows", "rouche", "A0lists", "scInv"} /. a0;
split15 = Select["split" /. dbl, #[[1]] === "C15" &][[1]];
ins30 = Select["insertions" /. insd, #[[1]] === "C30" &][[1]];
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, var_, j_] := redW[Expand[poly /. var -> w^j] /. w^m_ :> w^Mod[m, 120]];
toC[e_] := N[e /. w -> Exp[2 Pi I/120], prec];
dtJ = {4, 28, 44, 52, 68, 76, 92, 116};
chk["the eight doubled tangencies C15^2 + C30 at Lambda0 = 2 are j = 4, 28, 44, 52, 68, 76, 92, 116 (15 j = 60 mod 120, so Lambda15 = -(mu^15 + mu^-15) = 2 cosh(15u) and Lambda30 = 2 cosh(30u) there)",
  And @@ (Mod[15 #, 120] == 60 && Mod[30 #, 120] == 0 & /@ dtJ)];
w4p = wch[[Position[irrNames, "4'"][[1, 1]], 2 ;; 9]]; w1 = wch[[1, 2 ;; 9]];
gPl = split15[[4]]; gMi = split15[[5]];                                                  (* g_+ and g_- per sector, Laurent in mu over Q(w) *)
chk["the split record of C15 has k = 15 and eight sector entries for g_+ and g_-", split15[[2]] == 15 && Length[gPl] == 8 && Length[gMi] == 8];

(* ============================== S0 ============================== *)
section["S0  the split motions at the eight points"];
b30[j_] := Table[atW[ins30[[6, c]], mu, j], {c, 8}];                                       (* the C30 read-off 2 iota/Lambda0 = iota at Lambda0 = 2 *)
which4p = Association[];
Do[Module[{rP, rM, isP, isM},
   rP = Table[atW[gPl[[c]], mu, j], {c, 8}]; rM = Table[atW[gMi[[c]], mu, j], {c, 8}];
   isP = And @@ Table[redW[rP[[c]] - w4p[[c]]] === 0, {c, 8}]; isM = And @@ Table[redW[rM[[c]] - w4p[[c]]] === 0, {c, 8}];
   which4p[j] = Which[isP, "+", isM, "-", True, "none"];
   chk["  j = " <> ToString[j] <> ": exactly one split motion reads off w^(4') at the point (it is g_" <> which4p[j] <> "), the other reads (w^(1) + b30)/2, in all eight sectors",
    Xor[isP, isM] && Module[{other = If[isP, rM, rP]}, And @@ Table[redW[2 other[[c]] - w1[[c]] - b30[j][[c]]] === 0, {c, 8}]]]], {j, dtJ}];
gP[j_] := If[which4p[j] === "+", gPl, gMi];  gT[j_] := If[which4p[j] === "+", gMi, gPl];   (* the 4' sheet's motion, and the twin's *)
ctrl["the twin's read-off is NOT w^(4') at j = 4", ! (And @@ Table[redW[atW[gT[4][[c]], mu, 4] - w4p[[c]]] === 0, {c, 8}])];
gDiff = Table[redW[gP[j][[c]] - gT[j][[c]]], {j, dtJ}, {c, 8}];
chk["g - g' vanishes identically in the sectors [-1], [4], [3], [6] and has the monomials mu^{+-15(1-2 f_1)} = mu^{+-9}, mu^{+-3}, mu^{+-12}, mu^{+-6} in [5], [5'], [10], [10'], at all eight points",
  And @@ Flatten[Table[If[c <= 4, gDiff[[i, c]] === 0, Sort[Exponent[gDiff[[i, c]], mu, List]] === Sort[{-#, #} &[{9, 3, 12, 6}[[c - 4]]]]], {i, 8}, {c, 8}]]];
(* the direction is carried by the CHARACTER direction r = LW.d (eight symbols r[i]); the tau-direction d = LW^-1 r is a vector of integral
   linear forms in r (LW is unimodular). Working in r keeps the Taylor forms at 8 + 36 + 120 monomials; the tau-coordinates would expand
   each cubic monomial into 120 and blow the third-order form up to 10^8 terms. *)
rv = Table[r[i], {i, 8}]; invLW = Inverse[LW]; ddv = invLW . rv;
chk["LW is unimodular (det = 1), so the tau-direction d = LW^-1 r has integer coefficients in r", Det[LW] == 1 && And @@ (IntegerQ /@ Flatten[invLW])];
lnorm = Table[Total[Abs[LW[[i]]]], {i, 8}];                                                   (* |d|_inf <= 1 implies |r_i| <= lnorm_i *)
Lnorm = Max[lnorm];                                                                          (* and |r|_inf <= Lnorm *)
gSum = redW[Sum[ddv[[c]] (gPl[[c]] + gMi[[c]]), {c, 8}]]; gProd = redW[Expand[Sum[ddv[[c]] gPl[[c]], {c, 8}] Sum[ddv[[c]] gMi[[c]], {c, 8}]]];
chk["g + g' and g g' are RATIONAL Laurent polynomials in mu (no w after reduction modulo Phi_120): the two split motions are conjugate over Q(sqrt 5)", FreeQ[gSum, w] && FreeQ[gProd, w]];
ctrl["g itself is NOT rational: g_+ in the sector [5] involves w", ! FreeQ[redW[gPl[[5]]], w]];

(* ============================== S1  (F1) ============================== *)
section["S1  (F1)  |A_9| >= c_a max(e^{106x}, e^{134x}) at the eight points"];
zetas = {{Pi, 2}, {2 Pi/3, 3}, {-2 Pi/3, 3}, {2 Pi/5, 5}, {4 Pi/5, 5}, {-2 Pi/5, 5}, {-4 Pi/5, 5}};
caOf[j_] := caOf[j] = Module[{th = 2 Pi j/120, cms},
   cms = Table[MaxValue[{Cos[th + y - z[[1]]], -deltaStrip <= y <= deltaStrip}, y], {z, zetas}];
   {Times @@ Table[(1 - Max[cms[[i]], 0])^(zetas[[i, 2]]/2), {i, 7}], Max[cms]}];
a9f[mm_] := -mm^106 (1 + mm)^2 (1 + mm + mm^2)^3 (1 + mm + mm^2 + mm^3 + mm^4)^5;
chk["A_9 = -mu^106 (1+mu)^2 (1+mu+mu^2)^3 Phi_5^5 (Lambda-convention)", Expand[-Ad - a9f[mu]] === 0];
grid = Flatten[Table[{x, y}, {x, -4, 4, 1/20}, {y, {-deltaStrip, -deltaStrip/2, 0, deltaStrip/2, deltaStrip}}], 1];
Do[Module[{ca, cmx, rat},
   {ca, cmx} = caOf[j];
   rat = Min[Table[Module[{mm = N[Exp[I 2 Pi j/120 + g[[1]] + I g[[2]]], 40]}, Abs[a9f[mm]]/(ca Max[Exp[106 g[[1]]], Exp[134 g[[1]]]])], {g, grid}]];
   Print["  j = ", j, ":  max cos = ", N[cmx, 6], ";  c_a = ", sf[ca], ";  min ratio |A_9| / (c_a max(...)) on the grid = ", sf[rat], " (the crudeness of the multiplicity-5 bound)"];
   chk["  (F1) j = " <> ToString[j] <> ": c_a > 0 and |A_9| >= c_a max(e^{106x}, e^{134x}) at all 805 grid points", cmx < 1 && ca > 0 && rat >= 1]], {j, dtJ}];

(* ============================== S2  (F2) ============================== *)
section["S2  (F2)  the separation of Lambda15 = 2 cosh(15u) from the seven other sheets on |x| >= pi/60"];
others = {{5, -1}, {6, 1}, {10, 1}, {10, 1}, {15/2, 1}, {15/2, -1}, {30, 1}};
lamOf[{kk_, ss_}, th_, uu_] := ss (Exp[I kk th + kk uu] + Exp[-I kk th - kk uu]);
chk["on the eight contours Lambda15 = -(mu^15 + mu^-15) = 2 cosh(15u) and Lambda30 = 2 cosh(30u) exactly",
  And @@ Table[FullSimplify[lamOf[{15, -1}, 2 Pi j/120, uu] - 2 Cosh[15 uu]] === 0 && FullSimplify[lamOf[{30, 1}, 2 Pi j/120, uu] - 2 Cosh[30 uu]] === 0, {j, dtJ}]];
d30 = 2 Cos[Pi/12] - 2 Cosh[15 delta1]/Cosh[30 delta1];
chk["the tangent sheet: for |x| >= delta1, |Lambda30 - Lambda15| >= Re(Lambda30 - Lambda15) >= 2 cos(30 delta) cosh(30x) - 2 cosh(15x) >= d30 cosh(30x) with d30 = " <> ToString[N[d30, 5]] <> " > 0 (cosh 15x / cosh 30x decreases in |x|: its derivative has the sign of -(15/2) sinh 45x - (45/2) sinh 15x)",
  d30 > 0 && Expand[TrigToExp[15 Sinh[15 x] Cosh[30 x] - 30 Cosh[15 x] Sinh[30 x] + (15/2) Sinh[45 x] + (45/2) Sinh[15 x]]] === 0 &&
   And @@ Table[N[Cosh[15 x]/Cosh[30 x], 30] < N[Cosh[15 delta1]/Cosh[30 delta1], 30], {x, delta1 + 1/100, 4, 1/100}]];
rng[kk_, ss_, th_] := {MinValue[{2 ss Cos[kk th + kk y], -deltaStrip <= y <= deltaStrip}, y], MaxValue[{2 ss Cos[kk th + kk y], -deltaStrip <= y <= deltaStrip}, y]};
sepOf[j_] := sepOf[j] = Module[{th = 2 Pi j/120, amn, amx, aM, aX, res},
   {amn, amx} = rng[15, -1, th];
   aM = If[amn > 0, amn, If[amx < 0, -amx, 0]]; aX = Max[Abs[amn], Abs[amx]];
   res = Table[Module[{bmn, bmx, bM, bX, cand},
      If[o[[1]] == 30, {d30, 30, "tangent sheet, |x| >= delta1"},
       {bmn, bmx} = rng[o[[1]], o[[2]], th];
       bM = If[bmn > 0, bmn, If[bmx < 0, -bmx, 0]]; bX = Max[Abs[bmn], Abs[bmx]];
       cand = {};
       If[aM > bX, AppendTo[cand, {aM - bX, 15, "|a|min - |b|max"}]];
       If[(amx < 0 && bmn > 0) || (bmx < 0 && amn > 0), AppendTo[cand, {aM, 15, "opposite signs"}]];
       If[cand === {}, {0, 15, "NONE"}, First[SortBy[cand, -#[[1]] &]]]]], {o, others}];
   <|"ma" -> aM, "sep" -> res|>];
gridOut = Select[grid, Abs[#[[1]]] >= delta1 &];
Do[Module[{sd = sepOf[j], ok},
   Print["  j = ", j, ":  m_a = ", N[sd["ma"], 6], ";  d_j (sheet: constant, rule): ", Table[{others[[i]], N[sd["sep"][[i, 1]], 5], sd["sep"][[i, 3]]}, {i, 7}]];
   ok = And @@ Flatten[Table[Module[{uu = N[g[[1]] + I g[[2]], 40], xx = g[[1]], Ls},
        Ls = 2 Cosh[15 uu];
        Join[{Abs[Ls] >= sd["ma"] Cosh[15 xx] (1 - 10^-25), Abs[Ls] <= 2 Cosh[15 xx] (1 + 10^-25)},
         Table[Abs[Ls - lamOf[others[[i]], 2 Pi j/120, uu]] >= sd["sep"][[i, 1]] Cosh[sd["sep"][[i, 2]] xx] (1 - 10^-25), {i, 7}]]], {g, gridOut}]];
   chk["  (F2) j = " <> ToString[j] <> ": every d_j > 1/10, and the bounds hold at all grid points with |x| >= delta1", And @@ Table[sd["sep"][[i, 1]] > 1/10, {i, 7}] && ok]], {j, dtJ}];
ctrl["without the window |x| >= delta1 the tangent sheet is NOT separated: at x = 0 the two sheets touch (|Lambda30 - Lambda15| = 0 < d30), and on |x| < delta1/2 the bound d30 cosh(30x) fails at every grid point",
  Module[{j = 4}, Abs[2 Cosh[15 0] - 2 Cosh[30 0]] < d30 && And @@ Table[Abs[2 Cosh[30 xx] - 2 Cosh[15 xx]] < d30 Cosh[30 xx], {xx, 0, delta1/2, delta1/20}]]];

(* ============================== S3  the pair ============================== *)
section["S3  Step 3 of thm:E8dtsplit: the pair Rouche on the circle |Lambda - Lambda15| = R = (1/2) min_j D_j"];
winOf[m_, e_] := Select[windows, #[[1]] == m && #[[2]] == e &][[1]];
gamPair[m_, e_] := If[winOf[m, e][[5]] == 0, 1000, Min[284 - winOf[m, e][[4]] - 15 e, winOf[m, e][[3]] + 44 - 15 e]];
Print["  gamma_pair(m, e) = min(284 - nu' - 15e, nu + 44 - 15e), m = 1..4:"];
Do[Print["    m = ", m, ": ", Table[gamPair[m, e], {e, 0, 8}]], {m, 4}];
chk["the exponents of the pair close: gamma_pair >= 0 for every order and e (|A_9| R^2 prod D_j grows like e^{284x} and e^{44|x|}, x > 0 and x < 0)", And @@ Flatten[Table[gamPair[m, e] >= 0, {m, 4}, {e, 0, 8}]]];
pairTab = Association[Table[j -> Module[{sd = sepOf[j], rR, Kme, Km, rv},
     rR = Min[sd["sep"][[All, 1]]]/2;                                                     (* R >= rR cosh(15x) *)
     Kme = N[Table[2^7 4^e 2^9 winOf[m, e][[5]]/(caOf[j][[1]] rR^2 Product[sd["sep"][[i, 1]], {i, 7}]), {m, 4}, {e, 0, 8}], 30];
     Km = Total /@ Kme;
     rv = Module[{lo = N[0, 30], hi = N[1, 30], mid}, If[Sum[Km[[m]], {m, 4}] <= 1/2, 1, Do[mid = (lo + hi)/2; If[Sum[Km[[m]] mid^m, {m, 4}] <= 1/2, lo = mid, hi = mid], {400}]; lo]];
     <|"rR" -> rR, "Kme" -> Kme, "Km" -> Km, "rv" -> rv|>], {j, dtJ}]];
Do[Print["  j = ", j, ":  R >= ", N[pairTab[j]["rR"], 5], " cosh 15x;  K^{(m)} = ", sf /@ pairTab[j]["Km"], ";  two roots in the disc for |v| <= r_pair = ", sf[pairTab[j]["rv"]]], {j, dtJ}];
chk["every r_pair is positive", And @@ Table[pairTab[j]["rv"] > 0, {j, dtJ}]];
polyH[cl_, mm_] := Fold[#1 mm + #2 &, 0, Reverse[cl]];
cl0N = N[A0lists, prec];
allRoots[ae_] := LL /. NSolve[Sum[SetPrecision[ae[[e + 1]], 60] LL^e, {e, 0, 9}] == 0, LL, WorkingPrecision -> 60];
sampleN = Table[{s[[1]], s[[2]], Max[Abs[N[s[[3]], 30]]], N[s[[4]], prec], s[[3]]}, {s, rouche}];       (* {direction, 1/s, |v|, lists, v exact} *)
Print["  samples: (direction, 1/s, |v|_inf) = ", {#[[1]], #[[2]], sf[#[[3]]]} & /@ sampleN];
xp = Join[{delta1}, Range[1/4, 4, 1/4]];
gridW = Flatten[Table[{x, y}, {x, Join[-Reverse[xp], xp]}, {y, {-deltaStrip, 0, deltaStrip}}], 1];
pairStats[j_, samp_] := Module[{th = 2 Pi j/120, cl = samp[[4]]},
   Table[Module[{uu = SetPrecision[g[[1]] + I g[[2]], prec], mm, Ls, R, ae, rts, srt, two, rest},
      mm = Exp[I th + uu]; Ls = 2 Cosh[15 uu];
      R = Min[Table[Abs[Ls - lamOf[o, th, uu]], {o, others}]]/2;
      ae = Table[polyH[cl[[e + 1]], mm], {e, 0, 9}];
      rts = allRoots[ae]; srt = SortBy[rts, Abs[# - Ls] &]; two = srt[[1 ;; 2]]; rest = srt[[3 ;;]];
      {Abs[two[[1]] - Ls] < R && Abs[two[[2]] - Ls] < R, Min[Abs[rest - Ls]] > R, Abs[two[[1]] - two[[2]]]/Abs[Ls]}], {g, gridW}]];
Do[Module[{st},
   st = Table[pairStats[j, samp], {samp, sampleN}];
   Do[Print["  j = ", j, ", direction ", sampleN[[i, 1]], ", |v| = ", sf[sampleN[[i, 3]]], ":  pair inside R everywhere: ", And @@ st[[i]][[All, 1]],
      ";  others outside: ", And @@ st[[i]][[All, 2]], ";  max relative twin separation on the grid = ", sf[Max[st[[i]][[All, 3]]]], tm[]], {i, Length[sampleN]}];
   chk["  pair j = " <> ToString[j] <> ": at every grid point with |x| >= delta1 and every sample, exactly the two roots nearest Lambda15 lie inside the disc of radius R and the seven others outside",
    And @@ Flatten[Table[{And @@ st[[i]][[All, 1]], And @@ st[[i]][[All, 2]]}, {i, Length[sampleN]}]]]], {j, dtJ}];

(* ============================== S4  the window ============================== *)
section["S4  Step 2 of thm:E8dtsplit: the first-order split curve, the structure of P - P_ref, and the two-disc Rouche"];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1 ;; 2]] == s &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam], True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
(* rv = the character direction r = LW.d, the eight symbols r[i] (see S0) *)
P1 = Expand[Sum[rv[[i]] D1get[i], {i, 8}]];
P2 = Expand[Sum[rv[[i]] rv[[jj]] H2get[i, jj], {i, 8}, {jj, 8}]/2];
P3 = Expand[Sum[rv[[i]] rv[[jj]] rv[[kk]] C3get[i, jj, kk], {i, 8}, {jj, 8}, {kk, 8}]/6];
Print["  P_1, P_2, P_3 assembled as forms in dd (", Length[P1], ", ", Length[P2], ", ", Length[P3], " terms)", tm[]];
(* exact synthetic division by (Lambda - Lambda15), Lambda15 = -(mu^15 + mu^-15): for sum c_e Lambda^e the quotient is sum q_e Lambda^e with
   q_{n-1} = c_n, q_{e-1} = c_e + Lambda15 q_e, and the remainder c_0 + Lambda15 q_0 is the value at Lambda = Lambda15 (a Laurent polynomial in mu) *)
lam15 = -(mu^15 + mu^-15);
divL[poly_] := If[poly === 0, {0, 0}, Module[{cl = CoefficientList[poly, Lam], n, q, r}, n = Length[cl] - 1;
    q = ConstantArray[0, Max[n, 1]];
    If[n >= 1, q[[n]] = cl[[n + 1]]; Do[q[[e]] = Expand[cl[[e + 1]] + lam15 q[[e + 1]]], {e, n - 1, 1, -1}]];
    r = Expand[cl[[1]] + If[n >= 1, lam15 q[[1]], 0]];
    {If[n >= 1, Sum[q[[e]] Lam^(e - 1), {e, n}], 0], r}]];
{Q1, r01} = divL[PLam0]; {Q2, r02} = divL[Q1]; {Q1p, r1} = divL[P1];
chk["(Lambda - Lambda15) divides P_0 twice and P_1 once, exactly (lem:E8OP, lem:E8split), with P_0 = (Lambda - Lambda15)^2 Q_2", r01 === 0 && r02 === 0 && r1 === 0 && Expand[(Lam - lam15)^2 Q2 - PLam0] === 0];
ctrl["(Lambda - Lambda15) does NOT divide P_0 three times, nor P_1 twice", ! (divL[Q2][[2]] === 0) && ! (divL[Q1p][[2]] === 0)];
(* P_ref = A_9 (L - L15 - t g)(L - L15 - t g') prod_others = P_0 - t (g + g') P_0/(L - L15) + t^2 g g' P_0/(L - L15)^2 = P_0 - t (g + g') Q_1 + t^2 g g' Q_2 *)
P1ref = Expand[-gSum Q1]; P2ref = Expand[gProd Q2];
dif1 = Expand[P1 - P1ref]; dif2 = Expand[P2 - P2ref];
Print["  P_1 - P_1^ref and P_2 - P_2^ref assembled", tm[]];
{B1a, rr1} = divL[dif1]; {B1, rr2} = divL[B1a]; {B2, rr3} = divL[dif2];
chk["exact structure: P_1 - P_1^ref is divisible by (Lambda - Lambda15)^2 and P_2 - P_2^ref by (Lambda - Lambda15), as identities in mu and in the direction dd",
  rr1 === 0 && rr2 === 0 && rr3 === 0];
ctrl["P_1 - P_1^ref is NOT divisible by (Lambda - Lambda15)^3, and P_2 - P_2^ref not by (Lambda - Lambda15)^2 (the reference removes exactly the first-order motion of the pair)",
  ! (divL[B1][[2]] === 0) && ! (divL[B2][[2]] === 0)];
B3 = P3;
Print["  B_1, B_2, B_3 assembled (", Length[B1], ", ", Length[B2], ", ", Length[B3], " terms)", tm[]];
(* growth: bound |B(mu, Lambda; dd)| on the strip by the sum over the monomials dd^a Lam^e mu^k of |coefficient| |Lambda|^e e^{k x}, |dd|_inf <= 1 (Laurent in mu) *)
(* the monomials r^a Lam^e mu^k of B are bounded for |d|_inf <= 1 by |coefficient| prod_i lnorm_i^{a_i} |Lambda|^e e^{k x} *)
growthTab[B_] := Module[{lo = Exponent[B, mu, Min], rules, tab = <||>},
   rules = CoefficientRules[Expand[B mu^(-lo)], Join[rv, {Lam, mu}]];
   Do[Module[{e = rr[[1, 9]], k = rr[[1, 10]] + lo, a = Abs[N[rr[[2]] /. w -> Exp[2 Pi I/120], 30]] Times @@ (lnorm^rr[[1, 1 ;; 8]])},
      tab[{e, k}] = Lookup[tab, Key[{e, k}], 0] + a], {rr, rules}];
   tab];
gt = growthTab /@ {B1, B2, B3};
expoOf[tab_, sgn_] := Max[Table[15 kk[[1]] + sgn kk[[2]], {kk, Keys[tab]}]];                (* exponent of growth: |Lambda|^e ~ e^{15 e |x|}, mu^k ~ e^{k x} *)
Print["  growth exponents of |B_i| along the strip (x > 0, x < 0): ", Table[{expoOf[gt[[i]], 1], expoOf[gt[[i]], -1]}, {i, 3}], tm[]];
Print["  reference |A_9| |g - g'|^2 prod D_j grows like e^{278 x} (x > 0) and e^{38 |x|} (x < 0) with |g - g'| ~ e^{12|x|}; the loss exponents of the three terms G^2 B_1, G B_2, B_3 (x > 0): ",
  Table[{24, 12, 0}[[i]] + expoOf[gt[[i]], 1] - 278, {i, 3}], ";  (x < 0): ", Table[{24, 12, 0}[[i]] + expoOf[gt[[i]], -1] - 38, {i, 3}]];
lossPlus = Max[Table[{24, 12, 0}[[i]] + expoOf[gt[[i]], 1] - 278, {i, 3}]]; lossMinus = Max[Table[{24, 12, 0}[[i]] + expoOf[gt[[i]], -1] - 38, {i, 3}]];
chk["for directions with |g - g'| ~ e^{12|x|} (the cone K) the three terms of P - P_ref grow no faster than the reference in either direction: loss exponents <= 0 (the two-disc Rouche closes with margin; thm:E8dtsplit's rate r_K e^{-6X} holds with room)",
  lossPlus <= 0 && lossMinus <= 0];
ctrl["the margin is not vacuous: with |g - g'| ~ e^{3|x|} instead (the sector direction [5'] alone) the term B_3 loses e^{15|x|}", 275 - (134 + 6 + 120) == 15 && expoOf[gt[[3]], 1] - (134 + 6 + 120) > 0];
Bnum[i_, mm_, Lv_] := Module[{tab = gt[[i]]}, Sum[tab[kk] Abs[Lv]^kk[[1]] Abs[mm]^kk[[2]], {kk, Keys[tab]}]];    (* the bound at |dd| <= 1 *)
SeedRandom[90909];
dirs = Join[Table[UnitVector[8, c], {c, 5, 8}], Table[Module[{r = RandomInteger[{-9, 9}, 8]}, r/Max[Abs[r]]], {3}]];
Print["  directions for the window constants: the sectors [5], [5'], [10], [10'] and three random real directions ", dirs[[5 ;;]]];
(* r_2(X; d): the largest |v| for which the two-disc Rouche (discs of radius |v||g - g'|/2 about Lambda15 + v g and Lambda15 + v g') holds at every
   grid point with delta1 <= |x| <= X. On the circles |Lambda - Lambda15| <= |v| G with G = 2 max(|g|, |g'|), so
   |P - P_ref| <= |v|^3 (G^2 B_1 + G B_2 + B_3) + |v|^4 T, T = sum_e S_e^{(4)} max(e^{nu x}, e^{nu' x}) (4 cosh 15x)^e the order >= 4 remainder of
   e8lg-asv0.m, and |P_ref| >= |A_9| (|v||g - g'|/2)^2 prod D_j (1/2): the condition is |v| den + |v|^2 T < ref, ref = |A_9| |g - g'|^2 prod D_j / 8 *)
(* the order >= 4 remainder of e8lg-asv0.m is bounded in |v|_inf = |Delta Y|_inf; with v = LW.d, |v|_inf <= Lnorm |d|_inf, hence the factor Lnorm^4 *)
tailT[mm_, xx_] := Lnorm^4 Sum[winOf[4, e][[5]] Max[Exp[winOf[4, e][[3]] xx], Exp[winOf[4, e][[4]] xx]] (4 Cosh[15 xx])^e, {e, 0, 8}];
(* the growth of |g - g'|_d along the strip is e^{n_d |x|} with n_d the largest exponent present: n = 9, 3, 12, 6 in the sectors [5], [5'], [10], [10']
   (S0), so n_d = 12 exactly when the [10]-component of d is nonzero. The cone K of thm:E8dtsplit is: n_d = 12 and no zero of (g - g')_d on the
   closed strip. For d in K the loss exponents above give den/ref ~ e^{-3|x|}: the two-disc Rouche closes UNIFORMLY along the strip (r_2 does
   not decay with X; the theorem's rate e^{-6X} holds with room). For n_d < 12 the terms G B_2 and B_3 lose e^{(9 - n_d)|x|} and e^{(21 - 2 n_d)|x|}. *)
nSec = {9, 3, 12, 6};
ndOf[dv_] := If[dv[[5 ;; 8]] === {0, 0, 0, 0}, 0, Max[Pick[nSec, Table[dv[[4 + i]] != 0, {i, 4}]]]];
windowTab = {};
Do[Module[{th = 2 Pi j/120, gPd, gTd, dfd},
   gPd = Table[toC[Sum[dv[[c]] gP[j][[c]], {c, 8}]], {dv, dirs}]; gTd = Table[toC[Sum[dv[[c]] gT[j][[c]], {c, 8}]], {dv, dirs}];
   Do[Module[{dv = dirs[[q]], nd, vals, lowerG, r2tab, effExp},
      nd = ndOf[dv]; dfd = Expand[gPd[[q]] - gTd[[q]]];
      vals = Table[Module[{uu = N[g[[1]] + I g[[2]], 40], mm, Ls, sepG, G, den, ref, tl},
         mm = Exp[I th + uu]; Ls = 2 Cosh[15 uu];
         sepG = Abs[dfd /. mu -> mm]; G = 2 Max[Abs[gPd[[q]] /. mu -> mm], Abs[gTd[[q]] /. mu -> mm]];
         den = G^2 Bnum[1, mm, Ls] + G Bnum[2, mm, Ls] + Bnum[3, mm, Ls];
         ref = Abs[a9f[mm]] sepG^2 Product[Abs[Ls - lamOf[o, th, uu]], {o, others}]/8;
         tl = tailT[mm, g[[1]]];
         {g[[1]], sepG Exp[-nd Abs[g[[1]]]], (-den + Sqrt[den^2 + 4 tl ref])/(2 tl)}], {g, gridW}];
      lowerG = Min[vals[[All, 2]]];
      r2tab = Table[Min[Select[vals, Abs[#[[1]]] <= X &][[All, 3]]], {X, {1, 2, 3, 4}}];
      effExp = (Log[r2tab[[1]]] - Log[r2tab[[4]]])/3;
      AppendTo[windowTab, {j, q, lowerG, r2tab, effExp, nd}];
      Print["    j = ", j, ", direction ", q, " (n_d = ", nd, If[nd == 12, ", in K", ", not in K"], "):  inf |g - g'| e^{-n_d |x|} on the grid = ", sf[lowerG],
        ";  r_2 on |x| <= 1, 2, 3, 4: ", sf /@ r2tab, ";  decay per unit of X: ", N[Table[r2tab[[i + 1]]/r2tab[[i]], {i, 3}], 3], ";  effective exponent over [1, 4]: ", N[effExp, 4], tm[]]], {q, Length[dirs]}]], {j, dtJ}];
chk["for the four sector directions [5], [5'], [10], [10'] and the three random directions, at all eight points, |g - g'|_d e^{-n_d|x|} is bounded below on the grid (no zero of the splitting on the sampled strip) and r_2 > 0 on |x| <= 4",
  And @@ (#[[3]] > 10^-6 && Min[#[[4]]] > 0 & /@ windowTab)];
chk["the sector direction [10] and the three random directions lie in the cone K (n_d = 12), and for them r_2 is UNIFORM along the strip: r_2 on |x| <= 4 is at least half of r_2 on |x| <= 1, at all eight points (the theorem's rate r_K e^{-6X} holds with room)",
  Count[dirs, dv_ /; ndOf[dv] == 12] == 4 && And @@ (#[[4, 4]] >= #[[4, 1]]/2 & /@ Select[windowTab, #[[6]] == 12 &])];
chk["for the sector directions [5], [5'], [10'] (n_d = 9, 3, 6, not in K) r_2 decays with X at most like e^{-(21 - 2 n_d)} per unit up to a factor 2 (the loss of the term B_3), at all eight points",
  And @@ (Min[Table[#[[4, i + 1]]/#[[4, i]], {i, 3}]] >= Exp[-(21 - 2 #[[6]])]/2 & /@ Select[windowTab, #[[6]] < 12 &])];
ctrl["the cone K is needed: for the sector direction [5'] (n_d = 3) r_2 falls by more than a factor 100 from |x| <= 1 to |x| <= 4 at every point",
  And @@ (#[[4, 4]] < #[[4, 1]]/100 & /@ Select[windowTab, #[[6]] == 3 &])];
(* numerics at the samples: the two roots nearest Lambda15 against Lambda15 + v.g and Lambda15 + v.g'. The OBSERVED window X_obs(|v|) is the
   largest X in the grid such that at every grid point with delta1 <= |x| <= X each of the two roots lies within half the twin separation
   |v||g - g'| of its prediction (the two-disc conclusion of thm:E8dtsplit); the theorem gives X >= (1/6) log(r_K/|v|), so X_obs must grow
   with log(1/|v|) at a rate of at least 1/6 (up to the grid resolution 1/4) unless it reaches the end of the grid, |x| = 4 *)
obsWin[j_, samp_] := Module[{th = 2 Pi j/120, tauE = invLW . samp[[5]], gPd, gTd, tab, Xo = 0, inWin, devs, seps},
   (* the samples of e8lg-asv0.m are character shifts v = Delta Y (exact Gaussian rationals); the split motions g are per tau-sector, so the
      first-order prediction is Lambda15 + tau.g with tau = LW^-1 v *)
   gPd = toC[Sum[tauE[[c]] gP[j][[c]], {c, 8}]]; gTd = toC[Sum[tauE[[c]] gT[j][[c]], {c, 8}]];
   tab = Association[Table[g -> Module[{uu = SetPrecision[g[[1]] + I g[[2]], prec], mm, Ls, ae, rts, srt, predP, predT, eP, eT, sep},
        mm = Exp[I th + uu]; Ls = 2 Cosh[15 uu];
        ae = Table[polyH[samp[[4]][[e + 1]], mm], {e, 0, 9}]; rts = allRoots[ae]; srt = SortBy[rts, Abs[# - Ls] &];
        predP = Ls + (gPd /. mu -> mm); predT = Ls + (gTd /. mu -> mm); sep = Abs[predP - predT];
        eP = Min[Abs[srt[[1 ;; 2]] - predP]]; eT = Min[Abs[srt[[1 ;; 2]] - predT]];
        {Max[eP, eT]/sep, Abs[srt[[1]] - srt[[2]]]/sep}], {g, gridW}]];
   Do[If[And @@ Table[tab[g][[1]] < 1/2, {g, Select[gridW, Abs[#[[1]]] <= X &]}], Xo = X, Break[]], {X, xp}];
   inWin = Select[gridW, Abs[#[[1]]] <= Xo &];
   devs = If[inWin === {}, {}, Table[tab[g][[1]], {g, inWin}]]; seps = If[inWin === {}, {}, Table[tab[g][[2]], {g, inWin}]];
   {samp[[1]], samp[[2]], samp[[3]], Xo, If[devs === {}, None, Max[devs]], If[seps === {}, None, {Min[seps], Max[seps]}], tab[{4, 0}][[1]]}];
winObs = Association[];
Do[Module[{stats, byDir, okMono, okSlope, okFine},
   stats = Table[obsWin[j, samp], {samp, sampleN}];
   winObs[j] = stats;
   Do[Print["  j = ", j, ", direction ", st[[1]], ", 1/s = ", st[[2]], " (|v| = ", sf[st[[3]]], "):  X_obs = ", N[st[[4]], 3], ";  max |root - prediction|/separation on the window = ", If[st[[5]] === None, "-", sf[st[[5]]]],
      ";  observed/predicted separation on the window in ", If[st[[6]] === None, "-", N[st[[6]], 4]], ";  |root - prediction|/separation at x = 4: ", sf[st[[7]]], tm[]], {st, stats}];
   byDir = Table[SortBy[Select[stats, #[[1]] == gi &], #[[2]] &], {gi, Union[stats[[All, 1]]]}];                (* per direction, by increasing 1/s *)
   okMono = And @@ Table[And @@ Table[bd[[i + 1, 4]] >= bd[[i, 4]], {i, Length[bd] - 1}], {bd, byDir}];
   okSlope = And @@ Table[bd[[-1, 4]] >= 4 || (bd[[-1, 4]] - bd[[1, 4]])/Log[bd[[-1, 2]]/bd[[1, 2]]] >= 1/6 - 3/100, {bd, byDir}];
   okFine = And @@ Table[bd[[-1, 4]] >= 1, {bd, byDir}];
   chk["  window j = " <> ToString[j] <> ": X_obs(|v|) is non-decreasing in 1/|v| in both directions, grows at least at the rate 1/6 per unit of log(1/|v|) (up to the grid) or reaches |x| = 4, and is at least 1 at the finest scale",
    okMono && okSlope && okFine]], {j, dtJ}];
ctrl["the deviation from the first-order prediction is proportional to |v|: between the coarsest and the finest sample (a factor " <> ToString[Max[scInv]/Min[scInv]] <> " in |v|) the maximal deviation falls by that factor to within a factor 3, at every point and direction (the numerics are sensitive to the scale)",
  And @@ Flatten[Table[Module[{c0 = Select[winObs[j], #[[1]] == gi && #[[2]] == Min[scInv] &][[1]], c1 = Select[winObs[j], #[[1]] == gi && #[[2]] == Max[scInv] &][[1]], rat},
      rat = c0[[5]]/c1[[5]]; NumericQ[rat] && rat > (Max[scInv]/Min[scInv])/3 && rat < 3 Max[scInv]/Min[scInv]], {j, dtJ}, {gi, {1, 2}}]]];
ctrl["the twin prediction is genuinely needed: at j = 4, 1/s = " <> ToString[Max[scInv]] <> ", predicting BOTH roots by the 4' motion alone misses one of them by more than half the separation at x = 1/4",
  Module[{j = 4, th = 2 Pi 4/120, samp = First[Select[sampleN, #[[2]] == Max[scInv] &]], tauE, gPd, mm, Ls, ae, rts, srt, predP, sep, uu},
   tauE = invLW . samp[[5]]; gPd = toC[Sum[tauE[[c]] gP[j][[c]], {c, 8}]];
   uu = SetPrecision[1/4, prec]; mm = Exp[I th + uu]; Ls = 2 Cosh[15 uu];
   ae = Table[polyH[samp[[4]][[e + 1]], mm], {e, 0, 9}]; rts = allRoots[ae]; srt = SortBy[rts, Abs[# - Ls] &];
   predP = Ls + (gPd /. mu -> mm); sep = Abs[srt[[1]] - srt[[2]]];
   Max[Abs[srt[[1 ;; 2]] - predP]]/sep > 1/2]];
Put[{"dtJ" -> dtJ, "which4p" -> Normal[which4p], "ca" -> Table[{j, caOf[j][[1]]}, {j, dtJ}], "sep" -> Table[{j, sepOf[j]["sep"]}, {j, dtJ}],
   "pair" -> Table[{j, pairTab[j]["rR"], pairTab[j]["Km"], pairTab[j]["rv"]}, {j, dtJ}], "growth" -> Table[{expoOf[gt[[i]], 1], expoOf[gt[[i]], -1]}, {i, 3}],
   "window" -> windowTab, "dirs" -> dirs, "winObs" -> Normal[winObs],
   "note" -> "thm:E8dtsplit constants at the eight doubled tangencies: c_a, the separations {constant, K, rule}, the pair Rouche (R >= rR cosh 15x, K^{(m)}, r_pair), the growth exponents of B_1, B_2, B_3 (x > 0, x < 0), the window table {j, direction index, inf |g-g'| e^{-12|x|}, r_2 on |x| <= 1,2,3,4}, and the observed windows {direction, 1/s, |v|, X_obs, max deviation, separation ratio range, deviation at x = 4}"}, outDir <> "/e8lg-asvdt.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
