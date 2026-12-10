(* split-lib.wl -- agent w5-split (E7 large radius, workflow 5, stage D part 2, task D4: Steps 2-4 of the exact splitting,
   the E7 analogue of lem:E6Isplit of sec16-08-bounds.tex), 8 Oct 2026.
   Shared definitions for split-a.wls.  Everything here is written independently of the scripts of w5-rep and w5-rest:
     (1) the tropical slopes of the canonical variables are DERIVED from the Newton polygons of the three arm polynomials of LR7/a1 (b)
         (valuations |Q_k| = delta^{d_k}, d = (1,1,1,2,3,4,5), |w3| = e^{(L - 102) t} on the upper root);
     (2) the tropical slope of <gamma, dX'/d ell> is computed in ROOT coordinates, gamma . Cart . s_w, from the velocities s_w of the
         fundamental-weight variables w_j (w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1, w7 = g1), and
         independently through the split form of LR7/a1 (c) (base coefficient 1/12);
     (3) corner part and rest are the orthogonal projections (Cartan form) of gamma onto span(W_p) and its orthogonal complement;
     (4) the event values and the root transport are recomputed from LR7/a2's closed forms (e7-corner-integrals.m: P_0, P_n, the
         relabellings, K, K^in) and LR7/b's canonical charts (section 2) and start rules (a5).
   Exact rational / Laurent arithmetic in every decision.  ASCII only.  Never a star right before a closing parenthesis in a comment.
   Pattern names avoid the symbols of the data files (n, i, t, L, q, hh, aa, bb, cc, kk). *)

e7d5 = (Global`pkgVSP <> "/e7lr5");
proj = Global`pkgVProj;
lr7 = proj <> "/work/route2e7/lr7";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; T0lib = AbsoluteTime[];
chk[lbl_, cnd_] := Module[{ok = TrueQ[cnd]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], lbl]; ok];
ctrl[lbl_, det_] := Module[{ok = TrueQ[det]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], lbl]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0lib, 0.1], " s]"]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed (controls included), ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
allTrue[l_List] := And @@ (TrueQ /@ Flatten[l]);

(* ---------------- inputs ---------------- *)
fRep = e7d5 <> "/w5-rep/data/rep.m";
fBook = lr7 <> "/b/data/b-book-a.m";
fCI = lr7 <> "/a2/e7-corner-integrals.m";
fGrp = proj <> "/scripts/data/e7/e7-group-data.m";
fCorn = lr7 <> "/a1/e7-corners.m";
fJZ = lr7 <> "/p3/e7-JZ-leading.m";
fTails = e7d5 <> "/w5-rest/data/tails.m";
fBand = e7d5 <> "/w5-band/data/band.m";
expectedSha = <|
   fRep -> "4aca10762d84573fe440b9f8f81dfca461f406e53f5b4bd293955cb717cbcc66",
   fBook -> "ab22bfa95de2a6b44ef95f8a541ee229b02b96cca29bd84ecd0025ccec8ef9e9",
   fCI -> "6f2b352fa2b09edf1fe1fb5e5062b3ba25ef73757b36dab953b62ead763a750e",
   fGrp -> "a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380",
   fCorn -> "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58",
   fJZ -> "8d0a40f957a2c24fd851a4c3bb048716f50e559ef2c983672c48f85d3de9133a",
   fTails -> "9ecea81291859ed7c4cd3281db19d7ab8338cb887025d9553db479e0860cc6c0",
   fBand -> "175e41c7dbfb9da1c47aea132c1377adf2e05f13e8d44fec29715b2a4b054d87"|>;
rep = Global`pkgGet[fRep]; bk = Global`pkgGet[fBook]; ci = Global`pkgGet[fCI]; grp = Global`pkgGet[fGrp]; cornTab = Global`pkgGet[fCorn]; jz = Global`pkgGet[fJZ]; tailsDat = Global`pkgGet[fTails];
Cart = "Cart" /. grp; posRoots = "posRoots" /. grp; irrNames = "irrNames" /. grp; dimsIrr = "dims" /. grp;
allRoots = Join[posRoots, -posRoots];
labels = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};      (* R(q)'s column order, as LR7/b *)
dimOf = AssociationThread[irrNames -> dimsIrr];
strs = rep["strings"];

(* ---------------- the root lattice ---------------- *)
alpha[kx_] := UnitVector[7, kx];
pr[va_, vb_] := va . Cart . vb;                               (* the Cartan pairing, simply laced *)
refl[gm_, kx_] := gm - pr[gm, alpha[kx]] alpha[kx];
isRoot[gm_] := MemberQ[allRoots, gm];

(* ---------------- corners, regions, lines (my table; cross-checked against e7-corners.m and rep.m in split-a) ---------------- *)
cornerNames = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "p6"};
cLevel = <|"C" -> 102, "E2&E1" -> 103, "E4&E5" -> 104, "p1" -> 105, "p7" -> 107, "E5&E6" -> 110, "p6" -> 122|>;
cType = <|"C" -> "C", "E2&E1" -> "A1", "E4&E5" -> "A1", "p1" -> "A2", "p7" -> "A1", "E5&E6" -> "A2", "p6" -> "A3"|>;
cPhase = <|"C" -> -67/12, "E2&E1" -> -137/24, "E4&E5" -> -137/24, "p1" -> -47/8, "p7" -> -17/3, "E5&E6" -> -47/8, "p6" -> -6|>;
cWp = <|"C" -> {3}, "E2&E1" -> {2}, "E4&E5" -> {4}, "p1" -> {1, 2}, "p7" -> {7}, "E5&E6" -> {5, 4}, "p6" -> {6, 5, 4}|>;
cRegion = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 2, "p1" -> 3, "p7" -> 4, "E5&E6" -> 5, "p6" -> 7|>;
(* Puiseux orders (bottom, top) of the corner model forms (LR7/a1 (d), LR7/a2 2, w5-rest Lemma TAILS) *)
cPuiseux = <|"C" -> {1, 1}, "E2&E1" -> {1, 1/2}, "E4&E5" -> {1, 1/2}, "p1" -> {1/2, 1/3}, "p7" -> {1, 1/2}, "E5&E6" -> {1/2, 1/3},
   "p6" -> {1/3, 1/4}|>;
regionNames = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "band", "p6"};
regionCorner[rg_] := If[rg == 6, None, regionNames[[rg + 1]]];
lineSym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4, 113, 116};
lineOf[jl_] := lineSym[[jl + 1]];
regionLo[rg_] := If[rg == 0, -Infinity, lineOf[rg - 1]];
regionHi[rg_] := If[rg == 7, Infinity, lineOf[rg]];
(* the split windows W* of w5-rep (S0 closed at both ends, the others open below and closed above) *)
Wstar = <|"S0" -> {409/4, 1231/12}, "S1" -> {103, 1659/16}, "S2" -> {104, 419/4}, "S3" -> {105, 427/4}, "S4" -> {107, 439/4}|>;
levelBelowLine[jl_] := Module[{cr = regionCorner[jl]}, If[cr === None, 110, cLevel[cr]]];
levelAboveLine[jl_] := Module[{cr = regionCorner[jl + 1]}, If[cr === None, 122, cLevel[cr]]];

(* ---------------- (1) tropical slopes from the Newton polygons of the arm polynomials (LR7/a1 (b)) ---------------- *)
dd = {1, 1, 1, 2, 3, 4, 5};                                    (* <alpha_k, d>: |Q_k| = delta^{dd_k} *)
valQ[m_List] := -m . dd;                                       (* valuation (in units of t) of Q^m *)
valW3[lev_] := Max[lev - 102, 0];                              (* upper root: |w3| ~ |lambda_C| = e^{(L - 102) t} above level 102 *)
(* coefficient valuations, listed from the leading power down to the constant term *)
cubicVals[lev_] := {0, 0, valQ[{1, 0, 0, 0, 0, 0, 0}], valQ[{2, 1, 0, 0, 0, 0, 0}] + valW3[lev]};   (* mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 *)
quarticVals[lev_] := {0, 0, valQ[{0, 0, 0, 0, 0, 1, 0}], valQ[{0, 0, 0, 0, 1, 2, 0}],
   valQ[{0, 0, 0, 1, 2, 3, 0}] + valW3[lev]};                                                     (* mu^4 - b1 mu^3 + Q6 b2 mu^2 - .. + Q6^3 Q5^2 Q4 w3 *)
quadVals[lev_] := {0, 0, valQ[{0, 0, 0, 0, 0, 0, 1}] + valW3[lev]};                                (* mu^2 - g mu + Q7 w3 *)
(* root valuations of sum_k c_k mu^k with val(c_k) = v_k: the upper convex hull of the points (k, v_k); an edge from (k1, v1) to (k2, v2)
   carries k2 - k1 roots of valuation (v1 - v2)/(k2 - k1).  Sorted in DECREASING order = the canonical labels (e1, e2, e3), .. *)
rootVals[valsTopDown_List] := Module[{deg = Length[valsTopDown] - 1, pts, hull, cur, best, res = {}},
   pts = Table[{kk1, valsTopDown[[deg - kk1 + 1]]}, {kk1, 0, deg}];
   cur = 0; hull = {pts[[1]]};
   While[cur < deg,
    best = Last[SortBy[Table[{(pts[[kk2 + 1, 2]] - pts[[cur + 1, 2]])/(kk2 - cur), kk2}, {kk2, cur + 1, deg}], {First, Last}]];
    AppendTo[hull, pts[[best[[2]] + 1]]]; cur = best[[2]]];
   Do[Module[{pa = hull[[jj]], pb = hull[[jj + 1]]},
     res = Join[res, ConstantArray[(pa[[2]] - pb[[2]])/(pb[[1]] - pa[[1]]), pb[[1]] - pa[[1]]]]], {jj, Length[hull] - 1}];
   Reverse[Sort[res]]];
(* per-label tropical slopes d val/d L on the annulus containing lev (lev strictly between consecutive corner levels, step 1/1000) *)
slopeVec[valsFun_, lev_] := (rootVals[valsFun[lev + 1/1000]] - rootVals[valsFun[lev]])*1000;
sE[lev_] := slopeVec[cubicVals, lev]; sF[lev_] := slopeVec[quarticVals, lev]; sG[lev_] := slopeVec[quadVals, lev];
sW3[lev_] := (valW3[lev + 1/1000] - valW3[lev])*1000;
(* the velocities of the fundamental-weight variables w_j = e^{<omega_j, X' - X>} *)
sW[lev_] := Module[{ve = sE[lev], vf = sF[lev], vg = sG[lev]},
   {ve[[1]], ve[[1]] + ve[[2]], sW3[lev], vf[[1]] + vf[[2]] + vf[[3]], vf[[1]] + vf[[2]], vf[[1]], vg[[1]]}];
(* tropical slope of <gamma, dX'/d ell>: e^{<alpha_k, X'>} = prod_j w_j^{Cart_kj}/Q_k, so the slope is gamma . Cart . s_w *)
TS[gm_, lev_] := gm . Cart . sW[lev];
(* the same through the split form of LR7/a1 (c): (gamma_3/12) dlog w3 + a12 dlog(e1/e2) + b12 dlog(e2/e3) + a456 dlog(f1/f2) + .. *)
splitCoef[gm_, base_] := {gm[[3]] base, pr[gm, (2 alpha[1] + alpha[2])/3], pr[gm, (alpha[1] + 2 alpha[2])/3],
   pr[gm, (3 alpha[6] + 2 alpha[5] + alpha[4])/4], pr[gm, (alpha[6] + 2 alpha[5] + alpha[4])/2], pr[gm, (alpha[6] + 2 alpha[5] + 3 alpha[4])/4],
   pr[gm, alpha[7]]/2};
TSsplit[gm_, lev_, base_: 1/12] := Module[{cf = splitCoef[gm, base], ve = sE[lev], vf = sF[lev], vg = sG[lev]},
   cf[[1]] sW3[lev] + cf[[2]] (ve[[1]] - ve[[2]]) + cf[[3]] (ve[[2]] - ve[[3]]) + cf[[4]] (vf[[1]] - vf[[2]]) + cf[[5]] (vf[[2]] - vf[[3]]) +
    cf[[6]] (vf[[3]] - vf[[4]]) + cf[[7]] (vg[[1]] - vg[[2]])];
annulusMids = {205/2, 207/2, 209/2, 106, 217/2, 116, 125};     (* one level inside each annulus above 102 *)

(* ---------------- (3) corner part and rest: orthogonal projections ---------------- *)
projV[gm_, cr_] := Module[{sr = alpha /@ cWp[cr], gram, rhs, xs},
   gram = Table[pr[sr[[a1]], sr[[a2]]], {a1, Length[sr]}, {a2, Length[sr]}];
   rhs = Table[pr[gm, sr[[a1]]], {a1, Length[sr]}];
   xs = LinearSolve[gram, rhs]; xs . sr];
projPerp[gm_, cr_] := gm - projV[gm, cr];
(* end slopes of the corner part (route A: projection and the canonical slopes) and the rest slope (constant on the region) *)
modelBottomA[cr_, gm_] := TS[projV[gm, cr], cLevel[cr] - 1/2];
modelTopA[cr_, gm_] := TS[projV[gm, cr], cLevel[cr] + 1/2];
restSlopeBelow[cr_, gm_] := TS[projPerp[gm, cr], cLevel[cr] - 1/2];
restSlopeAbove[cr_, gm_] := TS[projPerp[gm, cr], cLevel[cr] + 1/2];
restSlope[cr_, gm_] := restSlopeAbove[cr, gm];
bandSlope[gm_] := TS[gm, 116];                                 (* the band: no corner, the whole form, annulus 110 < L < 122 *)
(* the slope of the form of region rg at its upper end (top) and at its lower end (bottom) *)
formTop[rg_, gm_] := If[rg == 6, bandSlope[gm], modelTopA[regionCorner[rg], gm] + restSlope[regionCorner[rg], gm]];
formBottom[rg_, gm_] := If[rg == 6, bandSlope[gm], modelBottomA[regionCorner[rg], gm] + restSlope[regionCorner[rg], gm]];

(* route B: the model one-forms of LR7/a2 section 5 with the model label slopes and the canonical charts of LR7/b section 2 *)
a2coefA3 = ci["A3"]["coeffs"];                                  (* in aa, bb, cc = <gamma, alpha6>, <gamma, alpha5>, <gamma, alpha4> *)
modelCoefB[cr_, gm_] := Switch[cType[cr],
   "A1", With[{xv = pr[gm, alpha[cWp[cr][[1]]]]/2}, {xv, -xv}],
   "A2", With[{av = pr[gm, alpha[cWp[cr][[1]]]], bv = pr[gm, alpha[cWp[cr][[2]]]]}, {(2 av + bv)/3, (bv - av)/3, -(av + 2 bv)/3}],
   "A3", a2coefA3 /. {Global`aa -> pr[gm, alpha[6]], Global`bb -> pr[gm, alpha[5]], Global`cc -> pr[gm, alpha[4]]},
   "C", {pr[gm, alpha[3]]/2}];
(* model label slopes: A_n bottom (0, 1/n, .., 1/n) for (v1, v2, .., v_{n+1}) (A1: (vL, vs) = (0, 1)); top 1/(n+1) each; C top: dlog(w^2/Q3) -> 2 *)
bottomChartSlopes[cr_] := Switch[cType[cr],
   "A1", {0, 1},                      (* (pos1, pos2) = (vL, vs) *)
   "A2", {0, 1/2, 1/2},               (* (v1, v2, v3) *)
   "A3", {0, 1/3, 1/3, 1/3},          (* canonical (f1, f2, f3, f4) = (v1, v4, v2, v3) *)
   "C", {Missing[]}];
topChartSlopes[cr_] := Switch[cType[cr], "A1", {1/2, 1/2}, "A2", {1/3, 1/3, 1/3}, "A3", {1/4, 1/4, 1/4, 1/4}, "C", {2}];
modelBottomB[cr_, gm_] := modelCoefB[cr, gm] . bottomChartSlopes[cr];
modelTopB[cr_, gm_] := modelCoefB[cr, gm] . topChartSlopes[cr];

(* ---------------- (4) event values and root transport from LR7/a2 and LR7/b ---------------- *)
qS = Global`q;
G1 = ci["Gamma"]["G1"]; G2 = ci["Gamma"]["G2"]; G3 = ci["Gamma"]["G3"];
lau[x_] := Expand[Together[x]];
(* per-label P_0 for dlog of the label alone, in units of G *)
P0A1form = lau[ci["A1"]["P0"]["vL"]/G1];                 (* the FORM dlog(v/(1-v)) = dlog(vL/vs) on the sheet vL *)
P0A1L = P0A1form/2; P0A1s = -P0A1form/2;                  (* dlog vL + dlog vs = d ell has FP 0 over a full line *)
P0A2 = lau[{ci["A2"]["P0"]["v1"], ci["A2"]["P0"]["v2"], ci["A2"]["P0"]["v3"]}/G2];
PnA3fun = Function[Evaluate[ci["A3"]["PnExpr"] /. {Global`i -> #1, Global`n -> #2}]];
relA3fun = Function[Evaluate[ci["A3"]["relabelTopExpr"] /. {Global`i -> #1, Global`n -> #2}]];
PnLabel[typ_, lab_, gap_] := Switch[typ,
   "A1", qS^(2 gap) If[lab == 1, P0A1L, P0A1s],
   "A2", qS^(2 gap) Which[lab == 1, P0A2[[1]], EvenQ[gap], P0A2[[lab]], lab == 2, P0A2[[3]], True, P0A2[[2]]],
   "A3", lau[PnA3fun[lab, gap]/G3]];
(* bottom labels of the canonical positions, top chart (position k <-> top label T[[k]]), relabelling bottom label -> top label *)
bottomChart[typ_] := Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 4, 2, 3}];
topChart[typ_] := Switch[typ, "A1", {1, 2}, "A2", {2, 0, 1}, "A3", {0, 3, 1, 2}];
relabel[typ_, lab_, gap_] := Switch[typ,
   "A1", If[EvenQ[gap], lab, 3 - lab],                       (* vL -> v+, vs -> v- (gap even); swapped (gap odd) *)
   "A2", Which[lab == 1, Mod[2 - gap, 3], lab == 2, If[EvenQ[gap], Mod[-gap, 3], Mod[1 - gap, 3]],
     True, If[EvenQ[gap], Mod[1 - gap, 3], Mod[-gap, 3]]],
   "A3", relA3fun[lab, gap]];
piGap[typ_, gap_] := Module[{bc = bottomChart[typ], tc = topChart[typ]},
   Table[First[FirstPosition[tc, relabel[typ, bc[[jj]], gap]]], {jj, Length[bc]}]];
(* coefficients of proj_V(gamma) on the canonical positions, and back *)
coefOf[cr_, gm_] := Module[{xs = LinearSolve[Table[pr[alpha[a1], alpha[a2]], {a1, cWp[cr]}, {a2, cWp[cr]}], Table[pr[gm, alpha[a1]], {a1, cWp[cr]}]]},
   Switch[cType[cr], "A1", {xs[[1]], -xs[[1]]}, "A2", {xs[[1]], xs[[2]] - xs[[1]], -xs[[2]]},
    "A3", {xs[[1]], xs[[2]] - xs[[1]], xs[[3]] - xs[[2]], -xs[[3]]}]];
fromCoef[cr_, cv_] := Module[{sr = alpha /@ cWp[cr], xs},
   xs = Switch[cType[cr], "A1", {cv[[1]]}, "A2", {cv[[1]], -cv[[3]]}, "A3", {cv[[1]], cv[[1]] + cv[[2]], -cv[[4]]}]; xs . sr];
valueUp[cr_, gm_, gap_] := Module[{typ = cType[cr], cv = coefOf[cr, gm], bc = bottomChart[cType[cr]]},
   Expand[Sum[cv[[jj]] PnLabel[typ, bc[[jj]], gap], {jj, Length[bc]}]]];
transportUp[cr_, gm_, gap_] := Module[{cv = coefOf[cr, gm], pg = piGap[cType[cr], gap], cn},
   cn = ConstantArray[0, Length[cv]]; Do[cn[[pg[[jj]]]] = cv[[jj]], {jj, Length[cv]}]; gm - projV[gm, cr] + fromCoef[cr, cn]];
transportDown[cr_, gm_, gap_] := Module[{cv = coefOf[cr, gm], pg = piGap[cType[cr], gap], co},
   co = Table[cv[[pg[[jj]]]], {jj, Length[cv]}]; gm - projV[gm, cr] + fromCoef[cr, co]];
(* starts (LR7/b (a5); eps_b = +1): value q^{2k} K (outward) or K^in (inward) in units G_p, C: K_C+- with coefficient q^{2k};
   the root after the start is the model root, e^{x} = va/vb, read on the canonical chart *)
KA = <|"A1" -> lau[ci["A1"]["K"]/G1], "A2" -> lau[ci["A2"]["K"]/G2], "A3" -> lau[ci["A3"]["K"]/G3]|>;
KinA = <|"A1" -> lau[ci["A1"]["Kin"]/G1], "A2" -> lau[ci["A2"]["Kin"]/G2], "A3" -> lau[ci["A3"]["Kin"]/G3]|>;
posTopOf[typ_, m_] := First[FirstPosition[topChart[typ], Mod[m, If[typ === "A2", 3, 4]]]];
posBotOf[typ_, lab_] := First[FirstPosition[bottomChart[typ], lab]];
startPair[cr_, kst_, sdir_] := Module[{typ = cType[cr]},
   Switch[{typ, sdir},
    {"A1", -1}, {posBotOf[typ, 1], posBotOf[typ, 2]},                         (* (vL, vs): independent of the lift *)
    {"A2", 1}, {posTopOf[typ, -kst], posTopOf[typ, 2 - kst]},                (* (t_{-k}, t_{2-k}) *)
    {"A2", -1}, {posBotOf[typ, 1], posBotOf[typ, If[EvenQ[kst], 2, 3]]},     (* (v1, v2 or v3) *)
    {"A3", -1}, {posBotOf[typ, 1], posBotOf[typ, Mod[2 - kst, 3] + 2]},      (* (v1, v_{Mod[2-k,3]+2}) *)
    _, Missing["start rule not used"]]];
startRoot[cr_, kst_, sdir_] := If[cr === "C", alpha[3],
   Module[{pq = startPair[cr, kst, sdir], cv}, cv = ConstantArray[0, Length[bottomChart[cType[cr]]]];
    cv[[pq[[1]]]] += 1; cv[[pq[[2]]]] -= 1; fromCoef[cr, cv]]];
startValue[cr_, kst_, sdir_] := If[cr === "C", qS^(2 kst), Expand[qS^(2 kst) If[sdir == 1, KA[cType[cr]], KinA[cType[cr]]]]];
cturnValue[gm_, kc_] := -pr[gm, alpha[3]] qS^(2 kc);
