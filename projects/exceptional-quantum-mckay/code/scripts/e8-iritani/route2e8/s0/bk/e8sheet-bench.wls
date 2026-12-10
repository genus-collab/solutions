(* e8sheet-bench.wls -- bk Stage-0 measurement (9 Oct 2026; a feasibility and cost measurement, NOT a certificate): the E8 sheet lemma on the
   nine rays of C_30, the analogue of PROJECT/work/route2e7/rE7/e7-sheet.wls (lem:E7Isheet; R-E7-proof.txt Step 2a).
   S1  the exact facts: (E1) eq:E8P0, P(mu, Lambda; u(xi)) = (1+mu)^2 (1+mu+mu^2)^3 (1+..+mu^4)^5 C_5 C_6 C_10^2 C_15^2 C_30 Q, with the top
       coefficient eq:E8A9, checked EXACTLY on the orbifold-point curve scripts/data/e8/curveE8-op.m; (E2) palindromy mu^240 P(1/mu) = P(mu).
   S2  (E3)/(E4) for E8 from scripts/data/e8/e8lg-asv0.m ("windows" = {order m, e, nu, nu', S_e^(m)}, thm:E8clean (F3)): for |y - y0|_inf <= 1,
       |A_e(mu; y) - A_e(mu; y0)| <= |y - y0|_inf S_e max(R^nu_e, R^nu'_e) with S_e := sum_m S_e^(m) on the order-1 window; the end-bound degree gap.
   S3  per ray m: the special points on |mu| = 1 (zeros of A_9; coincidences of C_30 with C_5, C_6, C_10, C_15 and Q; Lambda_30 = +-2 and 0), the
       least distance to the detoured path (real axis + upper half-circle |u| = r, r = 1/25 as in e8lg-rays.wls), the tube radius eps by the E7
       rule (a rational below dmin/4, r/4 and 1/(10 k)), the box cover of the tube in |Re u| <= 2 (side eps/2; the E7 selection).
   S4  the certified per-box bounds (vt-arith.wl balls, package default bits) on a SAMPLE of boxes of two rays: lower bounds of |A_9|, of the
       eight |Lambda_30 - Lambda_j| (factorisations into linear factors |mu - zeta|; the Q sheets in nu = mu^(1/2)), of |Lambda_30|, the upper
       bound of F, the Rouche radius r(u) and the Lipschitz constant; TIMED and extrapolated to the full covers.
   Controls: C_12^2 in place of C_15^2 breaks (E1); a box containing a coincidence point gets a lower bound 0 and r = 0.
   Reads (read only): PROJECT/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl, scripts/data/e8/curveE8-op.m, e8lg-asv0.m.
   Writes data/e8sheet-bench.m next to the script.  PASS/FAIL per check, controls, SUMMARY, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = "G:/My Drive/Projects/TypeECRC";
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
Print["e8sheet-bench.wls   ", DateString[], "   $Version ", $Version, ";  $ProcessorCount ", $ProcessorCount];
Get[PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl"];
Print["  ball arithmetic: VTArith`$VTBits = ", VTArith`$VTBits];

section["S1  the exact facts at the orbifold point (eq:E8P0, eq:E8A9, palindromy)"];
cd0 = Get[PJ <> "/scripts/data/e8/curveE8-op.m"]; Pe = "Pe" /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];
Print["  P at the orbifold point: degree ", Exponent[P0L, Lam], " in Lambda, ", Exponent[P0L, mu], " in mu", tm[]];
A9 = mu^106 (1 + mu)^2 (1 + mu + mu^2)^3 (1 + mu + mu^2 + mu^3 + mu^4)^5;
top = Coefficient[P0L, Lam, 9];
sgnA = Which[Expand[top - A9] === 0, 1, Expand[top + A9] === 0, -1, True, 0];
chk["eq:E8A9: the Lambda^9 coefficient of P at the orbifold point is +-mu^106 (1+mu)^2 (1+mu+mu^2)^3 (1+mu+mu^2+mu^3+mu^4)^5 (sign " <> ToString[sgnA] <> " in the convention of curveE8-op.m)", sgnA != 0];
Ck[k_, s_] := 1 - s Lam mu^k + mu^(2 k);
cyc = (1 + mu)^2 (1 + mu + mu^2)^3 (1 + mu + mu^2 + mu^3 + mu^4)^5;
rhs = Expand[cyc Ck[5, -1] Ck[6, 1] Ck[10, 1]^2 Ck[15, -1]^2 Ck[30, 1] ((1 + mu^15)^2 - Lam^2 mu^15)];
e1 = Which[Expand[P0L - rhs] === 0, 1, Expand[P0L + rhs] === 0, -1, True, 0];
chk["(E1) eq:E8P0: P(mu, Lambda; u(xi)) = (1+mu)^2 (1+mu+mu^2)^3 (1+..+mu^4)^5 C_5 C_6 C_10^2 C_15^2 C_30 Q exactly (P = " <> If[e1 == -1, "-", "+"] <> "RHS in the convention of curveE8-op.m)", e1 != 0];
ctrl["(E1) with C_12^2 in place of C_15^2 the factorisation fails", Module[{r2 = Expand[cyc Ck[5, -1] Ck[6, 1] Ck[10, 1]^2 Ck[12, -1]^2 Ck[30, 1] ((1 + mu^15)^2 - Lam^2 mu^15)]}, Expand[P0L - r2] =!= 0 && Expand[P0L + r2] =!= 0]];
chk["(E2) palindromy at the orbifold point: mu^240 P(1/mu, Lambda) = P(mu, Lambda)", Expand[P0L - Expand[mu^240 (P0L /. mu -> 1/mu)]] === 0];
Print["  (the main term of the Rouche argument on a ray of C_30: |A_9| prod over the eight other sheets |Lambda - Lambda_j|, with Lambda_5 = -(mu^5+mu^-5), Lambda_6 = mu^6+mu^-6, Lambda_10 (twice), Lambda_15 = -(mu^15+mu^-15) (twice), Q+- = +-(mu^15/2 + mu^-15/2))", tm[]];

section["S2  (E3)/(E4) for E8 from the windows of thm:E8clean (F3), scripts/data/e8/e8lg-asv0.m"];
asv = Get[PJ <> "/scripts/data/e8/e8lg-asv0.m"]; win = "windows" /. asv;
Print["  ", Length[win], " window rows {order, e, nu, nu', S}", tm[]];
w1 = Table[First[Select[win, #[[1]] == 1 && #[[2]] == e &]], {e, 0, 8}];
nuLo = w1[[All, 3]]; nuHi = w1[[All, 4]];
SE = Table[Total[Select[win, #[[2]] == e &][[All, 5]]], {e, 0, 8}];
chk["(E3) the windows of orders 2, 3, >= 4 lie inside the order-1 window of the same e, for e = 0..8 (so the order-1 window carries the all-order bound)",
  And @@ Flatten[Table[Module[{w = Select[win, #[[2]] == e && #[[1]] > 1 &]}, And @@ Table[x[[3]] >= nuLo[[e + 1]] && x[[4]] <= nuHi[[e + 1]], {x, w}]], {e, 0, 8}]]];
chk["(E3) the order-1 windows are symmetric about 120 (palindromy) and shrink with e; A_9 has no window in any order (S = 0)",
  (And @@ Table[nuLo[[e + 1]] + nuHi[[e + 1]] == 240, {e, 0, 8}]) && OrderedQ[nuLo] && (And @@ (#[[5]] == 0 & /@ Select[win, #[[2]] == 9 &]))];
chk["(E4) the constants S_e^(m) are positive integers for e <= 8 (exact l^1 norms of the orders 1-3, a row bound for the order >= 4)", And @@ (IntegerQ[#[[5]]] && #[[5]] > 0 & /@ Select[win, #[[2]] <= 8 &])];
Print["  order-1 windows [nu_e, nu'_e]: ", Table[{e, nuLo[[e + 1]], nuHi[[e + 1]]}, {e, 0, 8}]];
Print["  all-order constants S_e = sum_m S_e^(m): ", Table[{e, ScientificForm[N[SE[[e + 1]], 3]]}, {e, 0, 8}]];
degs = Table[nuHi[[e + 1]] + 30 e, {e, 0, 8}]; NF = Max[degs]; gapE8 = 134 + 240 + 30 - NF;
Print["  end bounds on C_30 (R = e^{Re u} -> infinity): main term |A_9| ~ R^134, eight other sheets ~ R^30 each, rho_0 ~ |Lambda_30|/5 ~ R^30: degree 404;  perturbation F = sum_e (6/5)^e |Lambda|^e S_e max(R^nu, R^nu'): degrees nu'_e + 30 e = ", degs, ", N_F = ", NF, ";  decay gap = 404 - N_F = ", gapE8];
chk["the end bounds decay on C_30: gap = 404 - N_F >= 1", gapE8 >= 1];

section["S3  per ray: the special points, the tube radius and the box cover"];
k = 30; rk = 1/25; X0 = 2;
rays = {0, 8, 10, 17, 18, 26, 35, 49, 51}; cleanRays = {17, 49};   (* the two clean rays of lem:E8OP(a) among the nine; e8lg-rays.wls integrates them along the real axis, the other seven along the detour *)
qRoots[n_, s_] := If[s == 1, Table[2 l/n, {l, 0, n - 1}], Table[(2 l + 1)/n, {l, 0, n - 1}]];   (* theta/pi of the roots of mu^n = s *)
qA9 = Join[{1}, {2/3, 4/3}, {2/5, 4/5, 6/5, 8/5}];
sheets = {{5, -1}, {6, 1}, {10, 1}, {15, -1}};
qCo = Join[Flatten[Table[Join[qRoots[30 + j[[1]], j[[2]]], qRoots[30 - j[[1]], j[[2]]]], {j, sheets}]], qRoots[75, 1], qRoots[45, 1]];
qAll = Union[Join[qA9, qCo, qRoots[60, 1], qRoots[60, -1]]];
Print["  ", Length[qAll], " distinct special angles theta/pi on |mu| = 1 (zeros of A_9; C_30 against C_5, C_6, C_10, C_15, Q; Lambda_30 = +-2; Lambda_30 = 0)"];
dist[{x_, y_}, r_] := Min[If[Abs[x] >= r, Abs[y], Sqrt[(Abs[x] - r)^2 + y^2]], If[y >= 0, Abs[Sqrt[x^2 + y^2] - r], Sqrt[(Abs[x] - r)^2 + y^2]]];
rayGeom[m_] := Module[{dq, dlist, dmin, qmin, eps, h, xs, ys, boxes},
   dq = Union[Mod[# - m/30 + 1, 2] - 1 & /@ qAll];
   dlist = Table[{q, Which[q == 0, rk, q > 0, Abs[Pi q - rk], True, Sqrt[rk^2 + (Pi q)^2]]}, {q, dq}];
   dmin = Min[dlist[[All, 2]]]; qmin = First[Select[dlist, #[[2]] == dmin &]][[1]];
   eps = Floor[Min[rk/4, dmin/4, 1/(10 k)] 10^6]/10^6;
   h = eps/2; xs = Range[-X0 - h, X0 + h, h]; ys = Range[-eps - h, rk + eps + h, h];
   boxes = Select[Tuples[{xs + h/2, ys + h/2}], dist[N[#], N[rk]] <= N[eps + h] || (MemberQ[cleanRays, m] && Norm[N[#]] <= N[rk + h] && #[[2]] >= -h) &];   (* clean rays: also the upper half-disc |u| <= r, for the Cauchy step that makes their detour invisible *)
   <|"m" -> m, "collision" -> MemberQ[dq, 0], "dmin" -> N[dmin, 6], "qmin" -> qmin, "eps" -> eps, "h" -> h, "boxes" -> boxes|>];
geom = Association[];
Do[geom[m] = rayGeom[m];
   Print["  ray m = ", m, If[MemberQ[cleanRays, m], " (clean ray; detoured here, with the half-disc)", " (special ray, detoured as in e8lg-rays.wls)"], ": least distance of a special point to the path ", geom[m]["dmin"], " (at theta/pi - m/30 = ", geom[m]["qmin"], "); eps = ", N[geom[m]["eps"], 5], " = ", geom[m]["eps"], "; boxes ", Length[geom[m]["boxes"]], tm[]], {m, rays}];
chk["every ray has a positive tube radius below a quarter of the least distance of a special point, below r/4 and below 1/(10 k)", And @@ Table[0 < geom[m]["eps"] && geom[m]["eps"] < geom[m]["dmin"]/4 && geom[m]["eps"] < rk/4 && geom[m]["eps"] < 1/(10 k), {m, rays}]];
chk["every ray base point mu = e^{i pi m/30} is a critical point of C_30 (Lambda_30 = +-2 there), so the relative angle 0 is a special point of every ray and every path is detoured (the clean rays 17, 49 included, with the half-disc added to their cover)", AllTrue[rays, geom[#]["collision"] &]];
chk["2 cos(k (r + eps)) > 1/2 at the top of every tube (Re((-1)^m Lambda_B) stays above 1/4 there)", And @@ Table[2 Cos[k (rk + geom[m]["eps"])] > 1/2, {m, rays}]];
totalBoxes = Total[Table[Length[geom[m]["boxes"]], {m, rays}]];
Print["  total boxes over the nine rays: ", totalBoxes];

section["S4  the certified bounds on sample boxes, timed"];
rootsB[n_, s_] := rootsB[n, s] = Table[bCis2Pi[q/2], {q, qRoots[n, s]}];     (* bCis2Pi[q] = exp(2 pi i q): theta = pi q *)
lowProd[zB_, zs_] := Times @@ (bAbsLow[bSub[zB, #]] & /@ zs);
expLo[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] - b[[2]]]; expUp[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] + b[[2]]];
cube = Table[bCis2Pi[l/3], {l, 1, 2}]; fifth = Table[bCis2Pi[l/5], {l, 1, 4}]; mOne = {-1, 0};
t1 = AbsoluteTime[]; Scan[rootsB[#[[1]], #[[2]]] &, {{35, -1}, {25, -1}, {36, 1}, {24, 1}, {40, 1}, {20, 1}, {45, -1}, {15, -1}, {75, 1}, {45, 1}, {75, -1}, {60, -1}}];
nLin = 2 + 6 + 20 + 35 + 25 + 36 + 24 + 40 + 20 + 45 + 15 + 75 + 45 + 75 + 45 + 60;
Print["  roots of unity as balls cached (", nLin, " linear factors per box) in ", Round[AbsoluteTime[] - t1, 0.1], " s"];
boxBound[m_, c_, h_] := Module[{rad = 71 h/100, U, xlo, xup, muB, nuB, A, B5, B6, B10, B15, BQp, BQm, Llow, Lup, mUp, mUpS, F, rho0, prodB, kU2, eP, eM, ch, sh, re, dP, dM, rr, CC},
   U = {c[[1]] + I c[[2]], rad}; xlo = c[[1]] - rad; xup = c[[1]] + rad;
   muB = bMul[bCis2Pi[m/60], bExp[U]]; nuB = bMul[bCis2Pi[m/120], bExp[bScale[U, 1/2]]];
   If[muB === $Failed || nuB === $Failed, Return[$Failed, Module]];
   A = expLo[106 xlo] bAbsLow[bSub[muB, mOne]]^2 lowProd[muB, cube]^3 lowProd[muB, fifth]^5;
   B5 = lowProd[muB, rootsB[35, -1]] lowProd[muB, rootsB[25, -1]]/expUp[30 xup];
   B6 = lowProd[muB, rootsB[36, 1]] lowProd[muB, rootsB[24, 1]]/expUp[30 xup];
   B10 = lowProd[muB, rootsB[40, 1]] lowProd[muB, rootsB[20, 1]]/expUp[30 xup];
   B15 = lowProd[muB, rootsB[45, -1]] lowProd[muB, rootsB[15, -1]]/expUp[30 xup];
   BQp = lowProd[nuB, rootsB[75, 1]] lowProd[nuB, rootsB[45, 1]]/expUp[30 xup];
   BQm = lowProd[nuB, rootsB[75, -1]] lowProd[nuB, rootsB[45, -1]]/expUp[30 xup];
   Llow = lowProd[muB, rootsB[60, -1]]/expUp[30 xup]; Lup = expUp[30 xup] + expUp[-30 xlo];
   mUp = expUp[xup]; mUpS = Ceiling[mUp 2^40]/2^40;
   F = Sum[(6/5)^e Lup^e SE[[e + 1]] Max[mUpS^nuLo[[e + 1]], mUpS^nuHi[[e + 1]]], {e, 0, 8}];   (* max over R in [mLow, mUp] of max(R^nu, R^nu'): both increasing in R *)
   rho0 = Min[Llow/5, B5/3, B6/3, B10/3, B15/3, BQp/3, BQm/3];
   prodB = B5 B6 B10^2 B15^2 BQp BQm;
   kU2 = bScale[U, 15]; eP = bExp[kU2]; eM = bExp[bNeg[kU2]];
   If[eP === $Failed || eM === $Failed, Return[$Failed, Module]];
   ch = bScale[bAdd[eP, eM], 1/2]; sh = bScale[bSub[eP, eM], 1/2];
   re = bLowRe[bAdd[bMul[eP, eP], bMul[eM, eM]]];
   dP = 4 bAbsLow[sh]^2; dM = 4 bAbsLow[ch]^2;
   rr = If[F > 0, (2/3)^8 A prodB rho0/F, Infinity];
   CC = If[A prodB Llow > 0, (3/2)^8 F/(A prodB Llow), Infinity];
   <|"r" -> rr, "C" -> CC, "re" -> re, "dP" -> dP, "dM" -> dM, "A" -> A, "B" -> {B5, B6, B10, B15, BQp, BQm}, "L" -> Llow, "F" -> F|>];
nSample = 60; sampleRes = Association[]; perBox = Association[];
Do[Module[{bx = geom[m]["boxes"], n, idx, res, t0},
   n = Length[bx]; idx = Union[Round[Range[1, n, (n - 1)/(nSample - 1)]]];
   t0 = AbsoluteTime[]; res = Table[boxBound[m, bx[[i]], geom[m]["h"]], {i, idx}]; perBox[m] = (AbsoluteTime[] - t0)/Length[idx];
   sampleRes[m] = res;
   Print["  ray m = ", m, ": ", Length[idx], " sample boxes of ", n, " in ", Round[AbsoluteTime[] - t0, 0.1], " s = ", Round[1000 perBox[m], 1], " ms per box;  full cover extrapolated ", Round[n perBox[m]/60, 0.1], " min;  sample minima: r ", ScientificForm[N[Min[res[[All, "r"]]], 3]],
     ", max C ", ScientificForm[N[Max[res[[All, "C"]]], 3]], ", min Re((-1)^m Lambda_B) ", N[Min[res[[All, "re"]]], 4], ", min |Lambda_B -+ 2| ", N[Min[Join[res[[All, "dP"]], res[[All, "dM"]]]], 4],
     ", min A ", ScientificForm[N[Min[res[[All, "A"]]], 3]], ", min B_j ", ScientificForm[N[Min[Flatten[res[[All, "B"]]]], 3]], ", max F ", ScientificForm[N[Max[res[[All, "F"]]], 3]]]], {m, {0, 17}}];
chk["on every sampled box of the rays 0 and 17 the bounds are positive: A, the six B_j, L > 0, r(u) > 0, Re((-1)^m Lambda_B) > 1/4, |Lambda_B -+ 2| > 0",
  And @@ Flatten[Table[Table[r =!= $Failed && r["A"] > 0 && Min[r["B"]] > 0 && r["L"] > 0 && r["r"] > 0 && r["re"] > 1/4 && r["dP"] > 0 && r["dM"] > 0, {r, sampleRes[m]}], {m, {0, 17}}]]];
ctrl["a box centred at u = 0 of the collision ray m = 0 (mu = 1, where C_30 meets C_6, C_10^2 and Q) gets the lower bound 0 for a coincidence and r = 0",
  Module[{b = boxBound[0, {0, 0}, geom[0]["h"]]}, b =!= $Failed && Min[b["B"]] == 0 && b["r"] == 0]];
ctrl["a box of the clean ray m = 17 centred at its nearest special point (theta/pi - m/30 = " <> ToString[geom[17]["qmin"]] <> ") gets a lower bound 0 and r = 0",
  Module[{q = geom[17]["qmin"], c, b}, c = {0, Rationalize[N[Pi q, 40], 10^-30]}; b = boxBound[17, c, geom[17]["h"]]; b =!= $Failed && (Min[b["B"]] == 0 || b["L"] == 0 || b["A"] == 0) && b["r"] == 0]];
rate = Mean[Values[perBox]];
extrap = Table[{m, Length[geom[m]["boxes"]], Round[Length[geom[m]["boxes"]] rate/60, 0.1]}, {m, rays}];
Print["  extrapolation at the mean rate ", Round[1000 rate, 1], " ms per box: {ray, boxes, minutes} ", extrap, ";  total ", Round[Total[extrap[[All, 3]]]/60, 0.01], " kernel-hours for the middle parts of all nine rays (the end bounds are exact, seconds)"];
Put[{"rays" -> Table[{m, geom[m]["collision"], geom[m]["dmin"], geom[m]["qmin"], geom[m]["eps"], Length[geom[m]["boxes"]]}, {m, rays}], "perBoxSeconds" -> Normal[perBox], "extrapMinutes" -> extrap,
   "sampleMinR" -> Table[{m, N[Min[sampleRes[m][[All, "r"]]]]}, {m, {0, 17}}], "sampleMaxC" -> Table[{m, N[Max[sampleRes[m][[All, "C"]]]]}, {m, {0, 17}}],
   "windows1" -> Table[{e, nuLo[[e + 1]], nuHi[[e + 1]]}, {e, 0, 8}], "SE" -> SE, "NF" -> NF, "gap" -> gapE8, "signE1" -> e1, "signA9" -> sgnA, "VTBits" -> VTArith`$VTBits,
   "note" -> "bk Stage-0 measurement e8sheet-bench.wls (9 Oct 2026): E8 sheet-lemma feasibility; r = Rouche radius in |y - y0|_inf per sampled box"}, dataDir <> "/e8sheet-bench.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
