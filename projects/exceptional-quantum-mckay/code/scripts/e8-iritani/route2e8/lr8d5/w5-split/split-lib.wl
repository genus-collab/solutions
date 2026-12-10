(* split-lib.wl -- agent w5-split (E8 large radius, workflow lr8d5, stage D part 2, task D4: Steps 2-4 of the exact splitting,
   the E8 analogue of lem:E6Isplit of sec16-08-bounds.tex and lem:E7Isplit of sec17-08-bounds.tex), 18 Oct 2026.
   Shared definitions for split-a.wls.  Written independently of the code of w5-rep and w5-rest (the E7 split-lib.wl is the template):
     (1) the tropical slopes of the canonical arm roots are DERIVED from the Newton polygons of the three E8 arm polynomials of LR8/a2 4.1
         (cubic Ae, quintic Af, quadratic Ag; valuations |Q_k| = delta^{d_k}, d = (2,1,1,2,1,1,1,3); |w3| = e^{(L - 199) t} on the upper root);
     (2) the tropical slope of <gamma, dX'/d ell> is computed in ROOT coordinates, gamma . Cart . s_w, from the velocities s_w of the
         fundamental-weight variables (w1 = e1, w2 = e1 e2/Q1, w3, w4 = f1 f2 f3 f4/(..), w5 = f1 f2 f3/(..), w6 = f1 f2/Q7, w7 = f1, w8 = g1),
         and independently through the split form (gamma_3/30) dlog w3 + traceless arm parts (base coefficient 1/30);
     (3) corner part and rest are the orthogonal projections (Cartan form) of gamma onto span(W_p) and its orthogonal complement;
     (4) the event values and the root transport are recomputed from LR8/a2's closed forms (e8-corner-integrals.m: P_0, P_n (PnExpr), the
         relabellings (relabelTopExpr), K, K^in) on LR8/b1's canonical charts (REPORT section 2, (I1)-(I4)) and start rules (a5).
   Exact rational / Laurent arithmetic in every decision.  ASCII only.  Never a star right before a closing parenthesis in a comment.
   No hard-coded scratchpad path: the calling script defines `here` (its own folder, from First[$ScriptCommandLine]) before Get.
   Local and pattern names avoid the symbols of the data files (q, hh, zz, n, i, k, kk, aa, bb, cc, dd, g4, Q3, x3, rr, r, s, t, L, y, yy,
   tt, xv, delta, S0..S6). *)

If[! StringQ[here], Print["FAIL  split-lib.wl: `here` is not defined by the calling script"]; Exit[1]];
lr8d5 = Global`pkgParentDirectory[here];
proj = Global`pkgVProj;
lr8 = proj <> "/work/route2e8/lr8";
lr8d4 = proj <> "/work/route2e8/lr8d4";

(* ---------------- checks: checks and controls are counted separately (E7 lesson m5) ---------------- *)
nChk = 0; nChkFail = 0; nCtrl = 0; nCtrlSeen = 0; T0lib = AbsoluteTime[];
chk[lbl_, cnd_] := Module[{ok = TrueQ[cnd]}, nChk++; If[! ok, nChkFail++]; Print[If[ok, "PASS  ", "FAIL  "], lbl]; ok];
ctrl[lbl_, det_] := Module[{ok = TrueQ[det]}, nCtrl++; If[ok, nCtrlSeen++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], lbl]; ok];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0lib, 0.1], " s]"]);
allPassedSoFar[] := (nChkFail == 0 && nCtrlSeen == nCtrl);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nChk - nChkFail, " of ", nChk, " passed, ", nChkFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected;  PASS lines = ", (nChk - nChkFail) + nCtrlSeen, " = ", nChk - nChkFail, " checks + ", nCtrlSeen, " controls;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  memory in use ", Round[MemoryInUse[]/10.^6, 0.1], " MB, max ", Round[MaxMemoryUsed[]/10.^6, 0.1], " MB"];
   If[allPassedSoFar[], Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
allTrue[l_List] := And @@ (TrueQ /@ Flatten[l]);
expLow[x_, m_] := Sum[x^j/j!, {j, 0, m}];                                   (* <= e^x for x >= 0 *)
expUp[x_, m_] := expLow[x, m] + x^(m + 1)/(m + 1)!/(1 - x/(m + 2));         (* >= e^x for 0 <= x < m + 2 *)

(* ---------------- inputs of record (BRIEF-LR8D5 1.6 and the sibling records of this workflow): name -> {path, full sha256} ---------------- *)
inputTable = <|
   "rep" -> {FileNameJoin[{lr8d5, "w5-rep", "data", "rep.m"}], "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"},
   "tails" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "tails.m"}], "607d479864fe32b4ae41b94af129cd42a342f100ff0b87db560bbf912ef3785e"},
   "rest" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "rest.m"}], "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc69"},
   "band" -> {FileNameJoin[{lr8d5, "w5-band", "data", "band.m"}], "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"},
   "bandCoef" -> {FileNameJoin[{lr8d5, "w5-band", "data", "band-coefficients.m"}], "90e2068517323f01a3f4f105bf4e364e41b6e56f1a6671ba8242ee66cbdf875d"},
   "cornerIntegrals" -> {lr8 <> "/a2/e8-corner-integrals.m", "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2"},
   "corners" -> {lr8 <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "JZ" -> {lr8 <> "/p3/e8-JZ-leading.m", "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"},
   "M1" -> {lr8 <> "/b1/e8-M.m", "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d"},
   "M2" -> {lr8 <> "/b2/e8-M.m", "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d"},
   "group" -> {proj <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "d8asm" -> {lr8d4 <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"}|>;
(* the names under which the inputs are recorded (no absolute scratchpad path in the data file: E7 m8) *)
inputRecordName = <|"rep" -> "LR8D5/w5-rep/data/rep.m", "tails" -> "LR8D5/w5-rest/data/tails.m", "rest" -> "LR8D5/w5-rest/data/rest.m",
   "band" -> "LR8D5/w5-band/data/band.m", "bandCoef" -> "LR8D5/w5-band/data/band-coefficients.m",
   "cornerIntegrals" -> "LR8/a2/e8-corner-integrals.m", "corners" -> "LR8/a1/e8-corners.m", "JZ" -> "LR8/p3/e8-JZ-leading.m",
   "M1" -> "LR8/b1/e8-M.m", "M2" -> "LR8/b2/e8-M.m", "group" -> "P/scripts/data/e8/e8-group-data.m", "d8asm" -> "LR8D4/d3-asm/data/d8asm-a.m"|>;
(* bind the inputs: print each sha256 and CHECK it against the record BEFORE the file is read *)
bindInputs[] := Table[Module[{f = inputTable[ky][[1]], hv},
    hv = If[Global`pkgFileExistsQ[f], sha[f], "MISSING"];
    Print["  ", inputRecordName[ky], "  ", hv];
    chk["sha256 of " <> inputRecordName[ky] <> " is the one of record", hv === inputTable[ky][[2]]]], {ky, Keys[inputTable]}];
loadInputs[] := (
   rep = Global`pkgGet[inputTable["rep"][[1]]]; tailsDat = Global`pkgGet[inputTable["tails"][[1]]]; restDat = Global`pkgGet[inputTable["rest"][[1]]];
   bandDat = Global`pkgGet[inputTable["band"][[1]]]; bandCoef = Global`pkgGet[inputTable["bandCoef"][[1]]];
   ci = Global`pkgGet[inputTable["cornerIntegrals"][[1]]]; cornTab = Global`pkgGet[inputTable["corners"][[1]]]; jz = Global`pkgGet[inputTable["JZ"][[1]]];
   mat1 = Global`pkgGet[inputTable["M1"][[1]]]; mat2 = Global`pkgGet[inputTable["M2"][[1]]]; d8 = Global`pkgGet[inputTable["d8asm"][[1]]];
   grp = Association[Global`pkgGet[inputTable["group"][[1]]]];
   Cart = grp["Cart"]; posRoots = grp["posRoots"]; irrNames = grp["irrNames"]; dimsIrr = grp["dims"];
   allRoots = Join[posRoots, -posRoots]; dimOf = AssociationThread[irrNames -> dimsIrr]; strs = rep["strings"];);
labels = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};              (* R(q)'s column order = the tracker order, as LR8/b1 *)

(* ---------------- the root lattice ---------------- *)
alpha[kx_] := UnitVector[8, kx];
pr[va_, vb_] := va . Cart . vb;                                         (* the Cartan pairing, simply laced *)
refl[gm_, kx_] := gm - pr[gm, alpha[kx]] alpha[kx];
reflRoot[gm_, be_] := gm - (2 pr[gm, be]/pr[be, be]) be;
isRoot[gm_] := MemberQ[allRoots, gm];

(* ---------------- corners, regions, lines (my table; cross-checked against e8-corners.m and rep.m in split-a) ---------------- *)
cornerNames = {"C", "E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"};      (* region R = 0..7 holds cornerNames[[R + 1]] *)
armCorners = Rest[cornerNames];
cLevel = <|"C" -> 199, "E2&E1" -> 200, "E4&E5" -> 201, "p8" -> 202, "E5&E6" -> 203, "p1" -> 204, "E6&E7" -> 206, "p7" -> 210|>;
cType = <|"C" -> "C", "E2&E1" -> "A1", "E4&E5" -> "A1", "p8" -> "A1", "E5&E6" -> "A2", "p1" -> "A2", "E6&E7" -> "A3", "p7" -> "A4"|>;
cPhase = <|"C" -> -113/12, "E2&E1" -> -569/60, "E4&E5" -> -19/2, "p8" -> -142/15, "E5&E6" -> -289/30, "p1" -> -191/20, "E6&E7" -> -587/60,
   "p7" -> -119/12|>;
cArgOver = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 1, "p8" -> 1, "E5&E6" -> 0, "p1" -> 0, "E6&E7" -> 1, "p7" -> 0|>;   (* arg(lambda*_p)/pi *)
(* the simple roots of W_p in SLOT ORDER (slot s / slot s+1 = e^{<alpha_{beta_s}, X'>}; LR8/b1 REPORT section 2) *)
cWp = <|"C" -> {3}, "E2&E1" -> {2}, "E4&E5" -> {4}, "p8" -> {8}, "E5&E6" -> {5, 4}, "p1" -> {1, 2}, "E6&E7" -> {6, 5, 4}, "p7" -> {7, 6, 5, 4}|>;
cRegion = AssociationThread[cornerNames -> Range[0, 7]];
typePuiseux = <|"C" -> {1, 1}, "A1" -> {1, 1/2}, "A2" -> {1/2, 1/3}, "A3" -> {1/3, 1/4}, "A4" -> {1/4, 1/5}|>;   (* {bottom, top} *)
cPuiseux = Association[Table[cx -> typePuiseux[cType[cx]], {cx, cornerNames}]];
regionCorner[rg_] := cornerNames[[rg + 1]];
lineSym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4, Global`S5, Global`S6};
lineOf[jl_] := lineSym[[jl + 1]];
regionLo[rg_] := If[rg == 0, -Infinity, lineOf[rg - 1]];
regionHi[rg_] := If[rg == 7, Infinity, lineOf[rg]];
levelBelowLine[jl_] := cLevel[regionCorner[jl]];
levelAboveLine[jl_] := cLevel[regionCorner[jl + 1]];
(* the admissible split windows W* (w5-rep 2.1 = w5-rest 3.3): {lo, hi, loOpen, hiOpen} *)
WstarTab = <|"S0" -> {199 + 21/64, 199 + 7/12, False, False}, "S1" -> {200, 201 - 1/4, True, False}, "S2" -> {201, 201 + 43/64, True, False},
   "S3" -> {202, 203 - 1/4, True, False}, "S4" -> {203, 203 + 17/32, True, False}, "S5" -> {204 + 1/16, 206 - 5/16, False, False},
   "S6" -> {206, 207 + 7/16, True, False}|>;
bandSa = 203 + 1/2; bandSb = 204 + 1/2; bandCert = {203 + 7/16, 204 + 9/16};
cornerLevelsList = {199, 200, 201, 202, 203, 204, 206, 210};
annulusMids = {399/2, 401/2, 403/2, 405/2, 407/2, 205, 208, 211};          (* one level inside each annulus above 199 *)

(* ---------------- (1) tropical slopes from the Newton polygons of the arm polynomials (LR8/a2 4.1) ---------------- *)
dd8 = {2, 1, 1, 2, 1, 1, 1, 3};                                             (* <alpha_k, d>: |Q_k| = delta^{dd8_k} *)
valQ[m_List] := -m . dd8;                                                   (* valuation (in units of t) of Q^m *)
valW3[lev_] := Max[lev - 199, 0];                                           (* upper root: |w3| ~ |lambda_C| = e^{(L - 199) t} above 199 *)
(* coefficient valuations, listed from the leading power down to the constant term *)
cubicVals[lev_] := {0, 0, valQ[{1, 0, 0, 0, 0, 0, 0, 0}], valQ[{2, 1, 0, 0, 0, 0, 0, 0}] + valW3[lev]};      (* mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 *)
quinticVals[lev_] := {0, 0, valQ[{0, 0, 0, 0, 0, 0, 1, 0}], valQ[{0, 0, 0, 0, 0, 1, 2, 0}], valQ[{0, 0, 0, 0, 1, 2, 3, 0}],
   valQ[{0, 0, 0, 1, 2, 3, 4, 0}] + valW3[lev]};     (* mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3 *)
quadVals[lev_] := {0, 0, valQ[{0, 0, 0, 0, 0, 0, 0, 1}] + valW3[lev]};       (* mu^2 - g mu + Q8 w3 *)
(* root valuations of sum_k c_k mu^k with val(c_k) = v_k: the upper convex hull of the points (k, v_k); an edge from (k1, v1) to (k2, v2)
   carries k2 - k1 roots of valuation (v1 - v2)/(k2 - k1).  Sorted in DECREASING order = the canonical labels (e1, e2, e3), (f1, .., f5), (g1, g2) *)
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
sE[lev_] := sE[lev] = slopeVec[cubicVals, lev];
sF[lev_] := sF[lev] = slopeVec[quinticVals, lev];
sG[lev_] := sG[lev] = slopeVec[quadVals, lev];
sW3[lev_] := (valW3[lev + 1/1000] - valW3[lev])*1000;
(* the velocities of the fundamental-weight variables w_j = e^{<omega_j, X' - X>} *)
sW[lev_] := sW[lev] = Module[{ve = sE[lev], vf = sF[lev], vg = sG[lev]},
    {ve[[1]], ve[[1]] + ve[[2]], sW3[lev], vf[[1]] + vf[[2]] + vf[[3]] + vf[[4]], vf[[1]] + vf[[2]] + vf[[3]], vf[[1]] + vf[[2]], vf[[1]], vg[[1]]}];
(* tropical slope of <gamma, dX'/d ell>: <alpha_k, X' - X> = sum_j Cart_kj log w_j, so the slope is gamma . Cart . s_w *)
TS[gm_, lev_] := gm . Cart . sW[lev];
(* the per-arm traceless coefficients of the split form (my derivation from <gamma, dX'> = sum_j <gamma, alpha_j> dlog w_j and the products
   e1 e2 e3 = Q1^2 Q2 w3, f1..f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3): cubic on (e1, e2, e3) with (a, b) = (<g,a1>, <g,a2>), quintic on
   (f1, .., f5) with (a, b, c, d) = (<g,a7>, <g,a6>, <g,a5>, <g,a4>), quadratic on (g1, g2) with <g,a8>; base coefficient gamma . Cart . p *)
cubicCoef[gm_] := With[{av = pr[gm, alpha[1]], bv = pr[gm, alpha[2]]}, {(2 av + bv)/3, (bv - av)/3, -(av + 2 bv)/3}];
quinticCoef[gm_] := With[{av = pr[gm, alpha[7]], bv = pr[gm, alpha[6]], cv = pr[gm, alpha[5]], dv = pr[gm, alpha[4]]},
   {(4 av + 3 bv + 2 cv + dv)/5, (-av + 3 bv + 2 cv + dv)/5, (-av - 2 bv + 2 cv + dv)/5, (-av - 2 bv - 3 cv + dv)/5, -(av + 2 bv + 3 cv + 4 dv)/5}];
quadCoef[gm_] := With[{av = pr[gm, alpha[8]]}, {av/2, -av/2}];
TSsplit[gm_, lev_, base_: 1/30] := base gm[[3]] sW3[lev] + cubicCoef[gm] . sE[lev] + quinticCoef[gm] . sF[lev] + quadCoef[gm] . sG[lev];
bandSlope[gm_] := quinticCoef[gm] . sF[205];                               (* the quintic slope on 203 < L < 206 *)

(* ---------------- (3) corner part and rest: orthogonal projections ---------------- *)
projV[gm_, cr_] := Module[{sr = alpha /@ cWp[cr], gram, rhs, xs},
   gram = Table[pr[sr[[a1]], sr[[a2]]], {a1, Length[sr]}, {a2, Length[sr]}];
   rhs = Table[pr[gm, sr[[a1]]], {a1, Length[sr]}];
   xs = LinearSolve[gram, rhs]; xs . sr];
projPerp[gm_, cr_] := gm - projV[gm, cr];
modelBottomA[cr_, gm_] := TS[projV[gm, cr], cLevel[cr] - 1/2];
modelTopA[cr_, gm_] := TS[projV[gm, cr], cLevel[cr] + 1/2];
restSlopeBelow[cr_, gm_] := TS[projPerp[gm, cr], cLevel[cr] - 1/2];
restSlopeAbove[cr_, gm_] := TS[projPerp[gm, cr], cLevel[cr] + 1/2];
restSlope[cr_, gm_] := restSlopeAbove[cr, gm];
(* the slope of the form of region rg at its upper end (top) and at its lower end (bottom); E8 has no band region *)
formTop[rg_, gm_] := modelTopA[regionCorner[rg], gm] + restSlope[regionCorner[rg], gm];
formBottom[rg_, gm_] := modelBottomA[regionCorner[rg], gm] + restSlope[regionCorner[rg], gm];

(* ---------------- (4) event values and root transport from LR8/a2 and LR8/b1 ---------------- *)
qS = Global`q;
lau[x_] := Expand[Together[x]];
(* model one-form coefficients of LR8/a2 4.2 (A1: (1/2)<g,beta> dlog(v/(1-v)); A2: oneForm; A3, A4: "coeffs"); C: (1/2)<g,a3> dlog(w^2/Q3) *)
setupA2[] := (
   G1 = ci["Gamma"]["G1"]; G2 = ci["Gamma"]["G2"]; G3 = ci["Gamma"]["G3"]; G4 = ci["Gamma"]["G4"];
   Gtype = <|"A1" -> G1, "A2" -> G2, "A3" -> G3, "A4" -> G4|>;
   a2coefA3 = ci["A3"]["coeffs"]; a2coefA4 = ci["A4"]["coeffs"];
   P0A1form = lau[ci["A1"]["P0"]["vL"]/G1];             (* the FORM dlog(v/(1-v)) = dlog(vL/vs) on the sheet vL *)
   P0A1L = P0A1form/2; P0A1s = -P0A1form/2;              (* dlog vL + dlog vs = d ell has FP 0 over a full line *)
   P0A2 = lau[{ci["A2"]["P0"]["v1"], ci["A2"]["P0"]["v2"], ci["A2"]["P0"]["v3"]}/G2];
   PnA3fun = Function[Evaluate[ci["A3"]["PnExpr"] /. {Global`i -> #1, Global`n -> #2}]];
   relA3fun = Function[Evaluate[ci["A3"]["relabelTopExpr"] /. {Global`i -> #1, Global`n -> #2}]];
   PnA4fun = Function[Evaluate[ci["A4"]["PnExpr"] /. {Global`i -> #1, Global`n -> #2}]];
   relA4fun = Function[Evaluate[ci["A4"]["relabelTopExpr"] /. {Global`i -> #1, Global`n -> #2}]];
   KA = <|"A1" -> lau[ci["A1"]["K"]/G1], "A2" -> lau[ci["A2"]["K"]/G2], "A3" -> lau[ci["A3"]["K"]/G3], "A4" -> lau[ci["A4"]["K"]/G4]|>;
   KinA = <|"A1" -> lau[ci["A1"]["Kin"]/G1], "A2" -> lau[ci["A2"]["Kin"]/G2], "A3" -> lau[ci["A3"]["Kin"]/G3], "A4" -> lau[ci["A4"]["Kin"]/G4]|>;);
modelCoefB[cr_, gm_] := Switch[cType[cr],
   "A1", With[{xv1 = pr[gm, alpha[cWp[cr][[1]]]]/2}, {xv1, -xv1}],
   "A2", With[{av = pr[gm, alpha[cWp[cr][[1]]]], bv = pr[gm, alpha[cWp[cr][[2]]]]}, {(2 av + bv)/3, (bv - av)/3, -(av + 2 bv)/3}],
   "A3", a2coefA3 /. {Global`aa -> pr[gm, alpha[6]], Global`bb -> pr[gm, alpha[5]], Global`cc -> pr[gm, alpha[4]]},
   "A4", a2coefA4 /. {Global`aa -> pr[gm, alpha[7]], Global`bb -> pr[gm, alpha[6]], Global`cc -> pr[gm, alpha[5]], Global`dd -> pr[gm, alpha[4]]},
   "C", {pr[gm, alpha[3]]/2}];
(* model label slopes: A_m bottom (0, 1/m, .., 1/m) on the canonical positions (A1: (vL, vs) = (0, 1); A3 positions (v1, v4, v2, v3);
   A4 positions (v1, v2, v5, v3, v4)); top 1/(m+1) each; C top: dlog(w^2/Q3)/d ell -> 2 *)
bottomChartSlopes[cr_] := Switch[cType[cr], "A1", {0, 1}, "A2", {0, 1/2, 1/2}, "A3", {0, 1/3, 1/3, 1/3}, "A4", {0, 1/4, 1/4, 1/4, 1/4},
   "C", {Missing[]}];
topChartSlopes[cr_] := Switch[cType[cr], "A1", {1/2, 1/2}, "A2", {1/3, 1/3, 1/3}, "A3", {1/4, 1/4, 1/4, 1/4}, "A4", {1/5, 1/5, 1/5, 1/5, 1/5},
   "C", {2}];
modelBottomB[cr_, gm_] := modelCoefB[cr, gm] . bottomChartSlopes[cr];
modelTopB[cr_, gm_] := modelCoefB[cr, gm] . topChartSlopes[cr];
(* per-label P_n for dlog of the label alone, in units of G_m *)
PnLabel[typ_, lab_, gap_] := Switch[typ,
   "A1", qS^(2 gap) If[lab == 1, P0A1L, P0A1s],
   "A2", qS^(2 gap) Which[lab == 1, P0A2[[1]], EvenQ[gap], P0A2[[lab]], lab == 2, P0A2[[3]], True, P0A2[[2]]],
   "A3", lau[PnA3fun[lab, gap]/G3],
   "A4", lau[PnA4fun[lab, gap]/G4]];
(* the canonical chart of LR8/b1 section 2: bottom labels of the canonical positions, top labels (position s <-> top label T[[s]]) *)
bottomChart[typ_] := Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 4, 2, 3}, "A4", {1, 2, 5, 3, 4}];
topChart[typ_] := Switch[typ, "A1", {1, 2}, "A2", {2, 0, 1}, "A3", {0, 3, 1, 2}, "A4", {4, 0, 3, 1, 2}];
nTop[typ_] := Switch[typ, "A1", 2, "A2", 3, "A3", 4, "A4", 5];
(* the relabelling bottom label -> top label along the passage in the gap n (A1: 1 = vL -> 1 = v+ for n even; A2: lem:E6Icorner;
   A3, A4: LR8/a2 relabelTopExpr) *)
relabelCore[typ_, lab_, gap_] := Switch[typ,
   "A1", If[EvenQ[gap], lab, 3 - lab],
   "A2", Which[lab == 1, Mod[2 - gap, 3], lab == 2, If[EvenQ[gap], Mod[-gap, 3], Mod[1 - gap, 3]],
     True, If[EvenQ[gap], Mod[1 - gap, 3], Mod[-gap, 3]]],
   "A3", relA3fun[lab, gap],
   "A4", relA4fun[lab, gap]];
relabel[typ_, lab_, gap_] := relabelCore[typ, lab, gap];        (* controls replace relabel (Block) and fall back on relabelCore *)
piGap[typ_, gap_] := Module[{bc = bottomChart[typ], tc = topChart[typ]},
   Table[First[FirstPosition[tc, relabel[typ, bc[[jj]], gap]]], {jj, Length[bc]}]];
(* coefficients of proj_V(gamma) on the canonical positions (slots), and back *)
coefOf[cr_, gm_] := Module[{xs = LinearSolve[Table[pr[alpha[a1], alpha[a2]], {a1, cWp[cr]}, {a2, cWp[cr]}], Table[pr[gm, alpha[a1]], {a1, cWp[cr]}]]},
   Join[{xs[[1]]}, Differences[xs], {-xs[[-1]]}]];
fromCoef[cr_, cv_] := Accumulate[Most[cv]] . (alpha /@ cWp[cr]);
valueUp[cr_, gm_, gap_] := Module[{typ = cType[cr], cv = coefOf[cr, gm], bc = bottomChart[cType[cr]]},
   Expand[Sum[cv[[jj]] PnLabel[typ, bc[[jj]], gap], {jj, Length[bc]}]]];
transportUp[cr_, gm_, gap_] := Module[{cv = coefOf[cr, gm], pg = piGap[cType[cr], gap], cn},
   cn = ConstantArray[0, Length[cv]]; Do[cn[[pg[[jj]]]] = cv[[jj]], {jj, Length[cv]}]; gm - projV[gm, cr] + fromCoef[cr, cn]];
transportDown[cr_, gm_, gap_] := Module[{cv = coefOf[cr, gm], pg = piGap[cType[cr], gap], co},
   co = Table[cv[[pg[[jj]]]], {jj, Length[cv]}]; gm - projV[gm, cr] + fromCoef[cr, co]];
(* starts (LR8/b1 (a5); eps_b = +1): value q^{2k} K (outward) or q^{2k} K^in (inward) in units G_p; C: q^{2k} in units K_C+- kappa_C^h;
   the root after the start is the model root, e^{x} = va/vb, read on the canonical chart *)
posTopOf[typ_, m_] := First[FirstPosition[topChart[typ], Mod[m, nTop[typ]]]];
posBotOf[typ_, lab_] := First[FirstPosition[bottomChart[typ], lab]];
startPair[cr_, kst_, sdir_] := Module[{typ = cType[cr]},
   Switch[{typ, sdir},
    {"A1", -1}, {posBotOf[typ, 1], posBotOf[typ, 2]},                          (* (vL, vs): independent of the lift *)
    {"A1", 1}, If[EvenQ[kst], {1, 2}, {2, 1}],                                  (* (v+, v-) for k even, (v-, v+) for k odd *)
    {"A2", 1}, {posTopOf[typ, -kst], posTopOf[typ, 2 - kst]},                  (* (t_{-k}, t_{2-k}) *)
    {"A2", -1}, {posBotOf[typ, 1], posBotOf[typ, If[EvenQ[kst], 2, 3]]},       (* (v1, v2 | v3) *)
    {"A3", 1}, {posTopOf[typ, -kst], posTopOf[typ, 3 - kst]},                  (* (t_{-k}, t_{3-k}) *)
    {"A3", -1}, {posBotOf[typ, 1], posBotOf[typ, Mod[2 - kst, 3] + 2]},        (* (v1, v_{Mod[2-k,3]+2}) *)
    {"A4", 1}, {posTopOf[typ, -kst], posTopOf[typ, 4 - kst]},                  (* (t_{-k}, t_{4-k}) *)
    {"A4", -1}, {posBotOf[typ, 1], posBotOf[typ, Mod[-kst, 4] + 2]}]];         (* (v1, v_{Mod[-k,4]+2}) *)
startRoot[cr_, kst_, sdir_] := If[cr === "C", alpha[3],
   Module[{pq = startPair[cr, kst, sdir], cv}, cv = ConstantArray[0, Length[bottomChart[cType[cr]]]];
    cv[[pq[[1]]]] += 1; cv[[pq[[2]]]] -= 1; fromCoef[cr, cv]]];
startValue[cr_, kst_, sdir_] := If[cr === "C", qS^(2 kst), Expand[qS^(2 kst) If[sdir == 1, KA[cType[cr]], KinA[cType[cr]]]]];
cturnValue[gm_, kc_] := -pr[gm, alpha[3]] qS^(2 kc);
(* one event by the rules; the root before is given *)
eventRule[e_, bef_] := Module[{cr = e["corner"], val, aft},
   Switch[e["kind"],
    "start", val = startValue[cr, e["k"], e["dir"]]; aft = startRoot[cr, e["k"], e["dir"]],
    "cturn", val = cturnValue[bef, e["k"]]; aft = refl[bef, 3],
    _, If[e["dir"] == 1,
      val = valueUp[cr, bef, e["gap"]]; aft = transportUp[cr, bef, e["gap"]],
      aft = transportDown[cr, bef, e["gap"]]; val = -valueUp[cr, aft, e["gap"]]]];
   {Expand[val], aft}];
(* (i) per event, from the root before stored in rep.m; (ii) chained, from the start along the event list (the roots are the rules' own) *)
recomputeEach[b_] := Module[{evs = strs[b]["events"]}, Table[Module[{e = evs[[ix]], res},
     res = eventRule[e, e["rootBefore"]];
     <|"i" -> ix, "value" -> res[[1]], "rootAfter" -> res[[2]], "okValue" -> (Expand[res[[1]] - e["value"]] === 0),
      "okRoot" -> (res[[2]] === e["rootAfter"]), "okCont" -> If[ix > 1, evs[[ix - 1]]["rootAfter"] === e["rootBefore"], e["rootBefore"] === None]|>],
    {ix, Length[evs]}]];
runChain[b_] := Module[{evs = strs[b]["events"], cur = None, out = {}, res},
   Do[res = eventRule[evs[[ix]], cur]; AppendTo[out, <|"i" -> ix, "rootBefore" -> cur, "value" -> res[[1]], "rootAfter" -> res[[2]]|>];
    cur = res[[2]], {ix, Length[evs]}];
   out];
(* the vanishing root of the vertex o_k of a U-turn at an A3 or A4 corner: the pair joined by the inward half-thimble at the lift k (a5) *)
vanishingRoot[cr_, kv_] := startRoot[cr, kv, -1];
