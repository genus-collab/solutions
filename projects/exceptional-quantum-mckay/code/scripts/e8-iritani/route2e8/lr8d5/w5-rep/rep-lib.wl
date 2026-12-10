(* rep-lib.wl -- agent w5-rep (E8 large radius, workflow lr8d5, stage D part 2), 18 Oct 2026.
   Shared definitions for rep-a.wls (the canonical representatives Gamma*_b of the nine E8 strings and their machine-checked facts),
   rep-b.wls (the certified inequalities: deviation bounds of the positions for t >= 8, obstacle distances from the split lines, the split
   windows, chart coverage, the band facts, the vertical clearance, the constants of the canonical-sheet lemma), rep-c.wls (numerical sanity,
   NOT a proof) and rep-table.wls (a readable listing).
   Conventions (LR8/b1, LR8C23, LR8D4): Y := Im ell/pi; levels L := Re ell/t; regions R = 0..7 = B_C, B_E2&E1, B_E4&E5, B_p8, B_E5&E6, B_p1,
   B_E6&E7, B_p7; lines j = 0..6 = S0..S6, line j separates region j (below) and region j + 1 (above).  The band [203 + 1/2, 204 + 1/2] (the
   user's decision of 18 Oct 2026) lies inside B_p1 and is NOT a region.  Heights of runs: A1 and A3 gap n: phase/pi + 2n; A2 and A4 gap n:
   phase/pi + 2n + 1; a critical value (start or C-turn lift) {lead, label}: lead = y_label + 2n, true height lead + Im(psi + theta)/pi.
   Exact rational arithmetic in every decision; no floating-point number decides anything.  No hard-coded scratchpad path: the scripts locate
   this folder from First[$ScriptCommandLine]; project files are read by absolute path (read only).
   Symbols of the data files (Global`q, Global`s, Global`r, Global`t, Global`ep, ...) are never assigned here. *)

proj = Global`pkgVProj;
lr8 = proj <> "/work/route2e8/lr8";
lr8c1 = proj <> "/work/route2e8/lr8c1";
lr8c23 = proj <> "/work/route2e8/lr8c23";
lr8d4 = proj <> "/work/route2e8/lr8d4";

(* ---------------- checks: checks and controls are counted separately (E7 lesson m5) ---------------- *)
nChk = 0; nChkFail = 0; nCtrl = 0; nCtrlSeen = 0; T0lib = AbsoluteTime[];
chk[l_, c_] := Module[{ok = TrueQ[c]}, nChk++; If[! ok, nChkFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0lib, 0.1], " s]"]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nChk - nChkFail, " of ", nChk, " passed, ", nChkFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected;  PASS lines = ", (nChk - nChkFail) + nCtrlSeen, " = ", nChk - nChkFail, " checks + ", nCtrlSeen, " controls;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  memory in use ", Round[MemoryInUse[]/10.^6, 0.1], " MB, max ", Round[MaxMemoryUsed[]/10.^6, 0.1], " MB"];
   If[nChkFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nd[x_, k_: 6] := ToString[NumberForm[N[x, 20], k]];
sci[x_] := Module[{v = N[Abs[x], 20], ex}, If[v == 0, "0", ex = Floor[Log10[v]];
    If[x < 0, "-", ""] <> ToString[NumberForm[v/10^ex, {4, 3}]] <> "e" <> ToString[ex]]];

(* ---------------- inputs of record: path -> full sha256 (BRIEF-LR8D5 1.6; the defdata of record for the NUMERICAL rep-c only) ---------------- *)
fAsm = lr8c23 <> "/c3-asm/data/asm8.m";
fLink = lr8c23 <> "/c2-link/data/link.m";
fEnc = lr8c1 <> "/post-s3/bind/asm/out/e8-enclosures-t5.m";
fEv1 = lr8 <> "/b1/data/b1-events.txt";
fEv2 = lr8 <> "/b2/data/b2-events.txt";
fGeom1 = lr8 <> "/b1/data/b1-geom.m";
fGeom2 = lr8 <> "/b2/data/b2-geom.m";
fCorn = lr8 <> "/a1/e8-corners.m";
fInt = lr8 <> "/a2/e8-corner-integrals.m";
fM1 = lr8 <> "/b1/e8-M.m";
fM2 = lr8 <> "/b2/e8-M.m";
fLocC = lr8d4 <> "/d3-node/data/local-C.m";
fLocB = lr8d4 <> "/d3-node/data/local-base.m";
fLocC16 = lr8d4 <> "/d3-node/data/local-C-t8-c1o16-c2-1o16.m";
fLocB16 = lr8d4 <> "/d3-node/data/local-base-t8-c1o16-c2-1o16.m";
fD8 = lr8d4 <> "/d3-asm/data/d8asm-a.m";
fGrp = proj <> "/scripts/data/e8/e8-group-data.m";
fDef = proj <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
shaOfRecord = <|
   fAsm -> "df918f192b544166d11f0eec3a6df17972d0c44c6c2c30c10a11c965e16c5661",
   fLink -> "744b05d79c57d1651deecee9125ac80439344f9b13ff05c960a789cb8464315c",
   fEnc -> "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d",
   fEv1 -> "95b0237c5951dfcd0f30db6560363be3016257447037ec2adfe9ad40bfc36ee6",
   fEv2 -> "89e30c984781f6413f63bb38a9d2a0a08aa81e6c6ab9e74d8d0d79559754036c",
   fGeom1 -> "0c0481a1e83f61d52af498551b9b8277338f8e57fb8060804e0d79c3fa4c433f",
   fGeom2 -> "3b232e186c5779a913b6934077a387d52477d73662c74b9f9f91210e558fb7d1",
   fCorn -> "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896",
   fInt -> "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2",
   fM1 -> "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d",
   fM2 -> "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d",
   fLocC -> "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a",
   fLocB -> "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8",
   fLocC16 -> "f97c11cb8be9e96e9149c5d0452152ca7e1c527ec2040179a08c5852fc6fb3e1",
   fLocB16 -> "bffce45fbb4a1395383237f580d6532ef19156d8a09b215d9327792bd5eaf6dc",
   fD8 -> "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb",
   fGrp -> "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550",
   fDef -> "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"|>;
(* bind the inputs a script reads: print each sha256, CHECK it against the record; returns True only if all agree *)
bindInputs[files_List] := Module[{res},
   res = Table[Module[{h = sha[f]}, Print["  ", f, "  sha256 ", h, If[h === shaOfRecord[f], "  = record", "  != RECORD " <> shaOfRecord[f]]];
      h === shaOfRecord[f]], {f, files}];
   And @@ res];

(* ---------------- group data (P/scripts/data/e8/e8-group-data.m; chain 1-..-7, node 8 on 3) ---------------- *)
loadGroup[] := Module[{g = Association[Global`pkgGet[fGrp]]}, Cart = g["Cart"]; dimsIrr = g["dims"]; irrNames = g["irrNames"]; posRoots = g["posRoots"];
   dimOf = AssociationThread[irrNames -> dimsIrr]; g];
alpha[k_] := UnitVector[8, k];
pr[g_, h_] := g . Cart . h;

(* ---------------- certified elementary constants (exact rationals) ---------------- *)
expLow[x_, n_] := Sum[x^k/k!, {k, 0, n}];                              (* <= e^x for x >= 0 *)
eUp[x_, n_] := expLow[x, n] + x^(n + 1)/(n + 1)!/(1 - x/(n + 2));      (* >= e^x for 0 <= x < n + 2 *)
atanhLow[x_, n_] := Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}];            (* 0 < x < 1 *)
atanhUp[x_, n_] := atanhLow[x, n] + x^(2 n + 3)/((2 n + 3) (1 - x^2));
atanAlt[x_, n_] := Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, n}];      (* n even: upper bound, n odd: lower bound, 0 < x < 1 *)
rDown[x_, d_] := Floor[x 10^d]/10^d; rUp[x_, d_] := Ceiling[x 10^d]/10^d;
piLow = rDown[16 atanAlt[1/5, 21] - 4 atanAlt[1/239, 6], 15];
piUp = rUp[16 atanAlt[1/5, 20] - 4 atanAlt[1/239, 7], 15];
log2Low = rDown[2 atanhLow[1/3, 30], 15]; log2Up = rUp[2 atanhUp[1/3, 30], 15];
log32Low = rDown[2 atanhLow[1/5, 25], 15]; log32Up = rUp[2 atanhUp[1/5, 25], 15];       (* log(3/2) *)
log54Low = rDown[2 atanhLow[1/9, 20], 15]; log54Up = rUp[2 atanhUp[1/9, 20], 15];       (* log(5/4) *)
log3Low = log2Low + log32Low; log3Up = log2Up + log32Up;
log5Low = 2 log2Low + log54Low; log5Up = 2 log2Up + log54Up;
logBox = <|"log4" -> {2 log2Low, 2 log2Up}, "log27/4" -> {3 log3Low - 2 log2Up, 3 log3Up - 2 log2Low},
   "log256/27" -> {8 log2Low - 3 log3Up, 8 log2Up - 3 log3Low}, "log3125/256" -> {5 log5Low - 8 log2Up, 5 log5Up - 8 log2Low}|>;
(* sin(pi/20), cos(pi/20) from the alternating Taylor series at the pi enclosure (both monotone on [0, pi/2]) *)
x20Low = piLow/20; x20Up = piUp/20;
sin20Low = x20Low - x20Low^3/6; sin20Up = x20Up - x20Up^3/6 + x20Up^5/120;
cos20Low = 1 - x20Up^2/2 + x20Up^4/24 - x20Up^6/720; cos20Up = 1 - x20Low^2/2 + x20Low^4/24;
s8 = 18317/1000000;                                                    (* >= e^{-4} = e^{-t/2} at t = 8, certified in rep-b B0 *)

(* ---------------- corners, labels, regions ---------------- *)
labels = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};             (* R(q)'s column order = the tracker order j = 1..9 *)
labelOfJ[j_Integer] := labels[[j]];
idLab[{j_Integer, n_Integer}] := {labels[[j]], n};
cornerNames = {"C", "E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"};     (* region R = 0..7 holds cornerNames[[R + 1]] *)
cLevel = <|"C" -> 199, "E2&E1" -> 200, "E4&E5" -> 201, "p8" -> 202, "E5&E6" -> 203, "p1" -> 204, "E6&E7" -> 206, "p7" -> 210|>;
cType = <|"C" -> "C", "E2&E1" -> "A1", "E4&E5" -> "A1", "p8" -> "A1", "E5&E6" -> "A2", "p1" -> "A2", "E6&E7" -> "A3", "p7" -> "A4"|>;
cPhase = <|"C" -> -113/12, "E2&E1" -> -569/60, "E4&E5" -> -19/2, "p8" -> -142/15, "E5&E6" -> -289/30, "p1" -> -191/20, "E6&E7" -> -587/60,
   "p7" -> -119/12|>;
cArg = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 1, "p8" -> 1, "E5&E6" -> 0, "p1" -> 0, "E6&E7" -> 1, "p7" -> 0|>;   (* arg(lambda*_p)/pi, canonical log *)
cRegion = AssociationThread[cornerNames -> Range[0, 7]];
(* the simple roots of W_p in SLOT ORDER (slot s / slot s+1 = e^{<alpha_{beta_s}, X'>}, LR8/b1 REPORT section 2) *)
cWp = <|"C" -> {3}, "E2&E1" -> {2}, "E4&E5" -> {4}, "p8" -> {8}, "E5&E6" -> {5, 4}, "p1" -> {1, 2}, "E6&E7" -> {6, 5, 4}, "p7" -> {7, 6, 5, 4}|>;
cSlots = <|"E2&E1" -> {"e2", "e3"}, "E4&E5" -> {"f4", "f5"}, "p8" -> {"g1", "g2"}, "E5&E6" -> {"f3", "f4", "f5"}, "p1" -> {"e1", "e2", "e3"},
   "E6&E7" -> {"f2", "f3", "f4", "f5"}, "p7" -> {"f1", "f2", "f3", "f4", "f5"}|>;
cArm = <|"C" -> "node", "E2&E1" -> "cubic", "p1" -> "cubic", "E4&E5" -> "quintic", "E5&E6" -> "quintic", "E6&E7" -> "quintic", "p7" -> "quintic",
   "p8" -> "quadratic"|>;
typePuiseux = <|"C" -> {1, 1}, "A1" -> {1, 1/2}, "A2" -> {1/2, 1/3}, "A3" -> {1/3, 1/4}, "A4" -> {1/4, 1/5}|>;   (* {bottom, top} *)
cPuiseux = Association[Table[c -> typePuiseux[cType[c]], {c, cornerNames}]];
labelCorner = <|"1" -> "C", "2" -> "p7", "2'" -> "p1", "3" -> "E6&E7", "3'" -> "p8", "4" -> "E5&E6", "4'" -> "E2&E1", "5" -> "E4&E5", "6" -> "C"|>;
labelCornerRaw = <|"1" -> "C+", "2" -> "p7", "2'" -> "p1", "3" -> "E6&E7", "3'" -> "p8", "4" -> "E5&E6", "4'" -> "E2&E1", "5" -> "E4&E5", "6" -> "C-"|>;
cLabels = <|"C" -> {"1", "6"}, "E2&E1" -> {"4'"}, "E4&E5" -> {"5"}, "p8" -> {"3'"}, "E5&E6" -> {"4"}, "p1" -> {"2'"}, "E6&E7" -> {"3"}, "p7" -> {"2"}|>;
cornerOf[c_String] := If[MemberQ[{"C+", "C-"}, c], "C", c];
regionName = cornerNames;
rName[R_] := regionName[[R + 1]];
regionCorner[R_] := regionName[[R + 1]];
lineSym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4, Global`S5, Global`S6};
lineOf[j_] := lineSym[[j + 1]];                                         (* j = 0 .. 6 *)
regionLo[R_] := If[R == 0, -Infinity, lineOf[R - 1]];
regionHi[R_] := If[R == 7, Infinity, lineOf[R]];
(* the band of the quintic arm (user's decision of 18 Oct 2026): used on [S_a, S_b], certified (by w5-band) on bandCert *)
bandSa = 203 + 1/2; bandSb = 204 + 1/2; bandCert = {203 + 7/16, 204 + 9/16};
(* the Tier S windows of LR8D4/d3-asm (data/d8asm-a.m "windows": keys S, fixed for S5; {lo, hi, loOpen, hiOpen}); read in loadWindows[] *)
loadWindows[d8_] := Module[{w = d8["windows"]},
   <|Global`S0 -> w["S0"]["S"], Global`S1 -> w["S1"], Global`S2 -> w["S2"]["S"], Global`S3 -> w["S3"], Global`S4 -> w["S4"]["S"],
    Global`S5 -> w["S5"]["fixed"], Global`S6 -> w["S6"]["S"]|>];

(* ---------------- positions (LR8C23 c3-asm 3.2): ell_b = L_b t + l_b + i pi y_b + psi_b(t) + theta_b(t) ---------------- *)
lAbsBox = <|"1" -> {0, 0}, "6" -> {0, 0}, "4'" -> logBox["log4"], "5" -> logBox["log4"], "3'" -> logBox["log4"],
   "2'" -> logBox["log27/4"], "4" -> logBox["log27/4"], "3" -> logBox["log256/27"], "2" -> logBox["log3125/256"]|>;
lExact = <|"1" -> 0, "6" -> 0, "4'" -> -Log[4], "5" -> -Log[4], "3'" -> -Log[4], "2'" -> -Log[27/4], "4" -> -Log[27/4], "3" -> -Log[256/27],
   "2" -> -Log[3125/256]|>;

(* ---------------- heights ---------------- *)
gapY[c_, n_] := cPhase[c] + 2 n + If[MemberQ[{"A2", "A4"}, cType[c]], 1, 0];
critY[b_, n_] := {yOf[b] + 2 n, b};                                   (* yOf is set by the scripts from link.m *)
exactY[y_] := {y, None};

(* ---------------- the deviation bounds dbar_b >= sup_{t >= 8} |psi_b + theta_b| ---------------- *)
Ups[x_] := x/(1 - x);
(* the triangle inequality term by term: every term of c_b along the path is (rational) x (unit-modulus exponential) x s^k *)
cbarTermwise[cAlong_] := Module[{e = Expand[cAlong], terms, tm},
   terms = If[Head[e] === Plus, List @@ e, {e}];
   Expand[Total[Table[Module[{kk = Exponent[tm, Global`s], cf}, cf = tm/Global`s^kk; Abs[cf] Global`s^kk], {tm, terms}]]]];
dbarAt[encB_, b_, sv_] := Module[{cb = encB["cbar"] /. Global`s -> sv, Ev = encB["Epoly"] /. Global`s -> sv},
   Ups[cb] + If[labelCorner[b] === "C", 2 Ups[sv], 0] + Ev];

(* ---------------- distances of the obstacles from the bounding lines of their region (REPORT 3.1 B2) ---------------- *)
(* Re ell_b = L_b t + l_b + Re(psi_b + theta_b), l_b <= 0 with |l_b| in lAbsBox[b] = {low, up}, |psi_b + theta_b| <= dbar_b (t >= 8):
   line S below the corner level:  Re ell_b - S t >= (L_p - S) t - |l_b|up - dbar_b;    line S above:  S t - Re ell_b >= (S - L_p) t + |l_b|low - dbar_b.
   The bounds are linear in (S, t); Global`t and Global`S0..S6 are symbols. *)
distLo[b_, S_, tt_, dbar_] := (cLevel[labelCorner[b]] - S) tt - lAbsBox[b][[2]] - dbar[b];
distHi[b_, S_, tt_, dbar_] := (S - cLevel[labelCorner[b]]) tt + lAbsBox[b][[1]] - dbar[b];
distanceTable[dbar_] := Module[{R, cc, bb}, Flatten[Table[R = cRegion[cc];
     Table[{If[R > 0, <|"corner" -> cc, "label" -> bb, "side" -> "lo", "lineIndex" -> R - 1, "line" -> lineOf[R - 1],
         "bound" -> distLo[bb, lineOf[R - 1], Global`t, dbar]|>, Nothing],
       If[R < 7, <|"corner" -> cc, "label" -> bb, "side" -> "hi", "lineIndex" -> R, "line" -> lineOf[R],
         "bound" -> distHi[bb, lineOf[R], Global`t, dbar]|>, Nothing]}, {bb, cLabels[cc]}], {cc, cornerNames}]]];

(* ---------------- the type (LR8C23 c3-asm data/asm8.m "type", certified for t >= 5) -> events ---------------- *)
gapBelow[c_, k_] := If[MemberQ[{"A2", "A4"}, cType[c]], k - 1, k];
gapAbove[c_, k_] := If[MemberQ[{"A2", "A4"}, cType[c]], k, k + 1];
gapOnSide[c_, k_, side_, d_] := If[side d == 1, gapBelow[c, k], gapAbove[c, k]];   (* side d = 1: the obstacle lies above the string *)
otherGap[c_, k_, g_] := If[g == gapBelow[c, k], gapAbove[c, k], gapBelow[c, k]];
vertexEvents[v_] := Module[{c = cornerOf[v["corner"]]}, Switch[v["type"],
   "Cturn", {<|"kind" -> "cturn", "corner" -> "C", "k" -> v["k"], "dir" -> 0, "id" -> idLab[v["id"]], "side" -> v["side"], "cw" -> (v["side"] == -1),
      "hairpin" -> v["hairpin"], "dIn" -> v["dIn"], "dOut" -> v["dOut"]|>},
   "Uturn", Module[{g1 = gapOnSide[c, v["k"], v["side"], v["dIn"]]},
     {<|"kind" -> "uturn1", "corner" -> c, "gap" -> g1, "dir" -> v["dIn"], "id" -> idLab[v["id"]], "side" -> v["side"], "k" -> v["k"],
        "hairpin" -> v["hairpin"]|>,
      <|"kind" -> "uturn2", "corner" -> c, "gap" -> otherGap[c, v["k"], g1], "dir" -> v["dOut"], "id" -> idLab[v["id"]], "side" -> v["side"],
        "k" -> v["k"], "hairpin" -> v["hairpin"]|>}],
   "pass", {<|"kind" -> "pass", "corner" -> c, "gap" -> gapOnSide[c, v["k"], v["side"], v["dIn"]], "dir" -> v["dIn"], "id" -> idLab[v["id"]],
      "side" -> v["side"], "k" -> v["k"]|>},
   _, {<|"kind" -> "UNKNOWN"|>}]];
evFromType[b_, typeAssoc_] := Module[{ty = typeAssoc[b], st, edges, verts, evs = {}, i, cr},
   st = ty["start"]; edges = ty["edges"]; verts = ty["verts"];
   AppendTo[evs, <|"kind" -> "start", "corner" -> cornerOf[st["corner"]], "cornerRaw" -> st["corner"], "k" -> st["k"],
      "dir" -> If[st["dir"] === "out", 1, -1], "id" -> idLab[st["id"]], "rotSign" -> st["rotSign"]|>];
   Do[Do[AppendTo[evs, <|"kind" -> "cross", "corner" -> cr["corner"], "gap" -> cr["gap"], "dir" -> edges[[i]]["dir"],
        "label" -> labelOfJ[cr["j"]], "nBelow" -> cr["nBelow"]|>], {cr, edges[[i]]["crossings"]}];
    If[i <= Length[verts], evs = Join[evs, vertexEvents[verts[[i]]]]], {i, Length[edges]}];
   MapIndexed[Append[#1, "i" -> First[#2]] &, evs]];
myKey[e_] := {Switch[e["kind"], "uturn1" | "uturn2", "uturn", _, e["kind"]], e["corner"], If[KeyExistsQ[e, "gap"], e["gap"], e["k"]], e["dir"]};

(* ---------------- the event tables of LR8/b1 and LR8/b2 (text files of record) ---------------- *)
(* b1: per label a header line "label b  (...)" and event lines "  i  tag  corner  n|k  dir|unit  rootBefore|eps  value  rootAfter" *)
parseB1[file_] := Module[{lines = Global`pkgImport[file, "Lines"], cur = None, out = <||>, toks, ln},
   Do[Which[
      StringStartsQ[ln, "label "], cur = StringTrim[StringTake[ln, {7, First[First[StringPosition[ln, "  ("]]] - 1}]]; out[cur] = {},
      StringMatchQ[ln, RegularExpression["^  \\d+  .*"]],
       toks = ToExpression /@ StringSplit[StringTrim[ln], RegularExpression["\\s{2,}"]];
       AppendTo[out[cur], <|"i" -> toks[[1]], "tag" -> toks[[2]], "cornerRaw" -> toks[[3]], "nk" -> toks[[4]], "dirOrUnit" -> toks[[5]],
         "rootBefore" -> If[MemberQ[{"start(out)", "start(in)"}, toks[[2]]], None, toks[[6]]], "eps" -> If[MemberQ[{"start(out)", "start(in)"}, toks[[2]]], toks[[6]], None],
         "value" -> toks[[7]], "rootAfter" -> toks[[8]], "ntok" -> Length[toks]|>],
      True, Null], {ln, lines}];
   out];
b1Key[x_] := Switch[x["tag"],
   "start(out)", {"start", cornerOf[x["cornerRaw"]], x["nk"], 1},
   "start(in)", {"start", cornerOf[x["cornerRaw"]], x["nk"], -1},
   "cross", {"cross", x["cornerRaw"], x["nk"], If[x["dirOrUnit"] === "up", 1, -1]},
   "Uturn", {"uturn", x["cornerRaw"], x["nk"], If[x["dirOrUnit"] === "up", 1, -1]},
   "pass", {"pass", x["cornerRaw"], x["nk"], If[x["dirOrUnit"] === "up", 1, -1]},
   "Cturn" | "Cturn(hairpin)", {"cturn", "C", x["nk"], 0},
   _, {"UNKNOWN"}];
(* b2: fixed-column lines "label  i  type  corner  n=..|k=..  [up|down]  [{j, n}]  (root)|-  value [unit]  -> (root)" *)
b2Regex = RegularExpression["^(\\S+)\\s+(\\d+)\\s+(start\\(out\\)|start\\(in\\)|crossing|pass|Uturn|Cturn)\\s+(\\S+)\\s+(n|k)=(-?\\d+)\\s+(?:(up|down)\\s+)?(?:\\{(-?\\d+), (-?\\d+)\\}\\s+)?(\\([-0-9,]+\\)|-)\\s+(.*?)\\s+\\[(.*?)\\]\\s+->\\s+\\(([-0-9,]+)\\)\\s*$"];
parseRootStr[x_String] := ToExpression["{" <> StringReplace[x, {"(" -> "", ")" -> ""}] <> "}"];
parseB2[file_] := Module[{lines = Global`pkgImport[file, "Lines"], out = <||>, m, nUnparsed = 0, ln},
   Do[If[StringMatchQ[ln, RegularExpression["^\\S+\\s+\\d+\\s+(start\\(out\\)|start\\(in\\)|crossing|pass|Uturn|Cturn)\\s.*"]],
      m = StringCases[ln, b2Regex :> {"$1", "$2", "$3", "$4", "$5", "$6", "$7", "$8", "$9", "$10", "$11", "$12", "$13"}];
      If[Length[m] != 1, nUnparsed++,
       m = First[m];
       If[! KeyExistsQ[out, m[[1]]], out[m[[1]]] = {}];
       AppendTo[out[m[[1]]], <|"i" -> ToExpression[m[[2]]], "tag" -> m[[3]], "cornerRaw" -> m[[4]], "nk" -> ToExpression[m[[6]]],
          "dir" -> Switch[m[[7]], "up", 1, "down", -1, _, 0], "id" -> If[m[[8]] === "", None, {ToExpression[m[[8]]], ToExpression[m[[9]]]}],
          "rootBefore" -> If[m[[10]] === "-", None, parseRootStr[m[[10]]]], "value" -> ToExpression[m[[11]]], "unit" -> m[[12]],
          "rootAfter" -> parseRootStr["(" <> m[[13]] <> ")"]|>]]], {ln, lines}];
   <|"events" -> out, "unparsed" -> nUnparsed|>];
b2Key[x_] := Switch[x["tag"],
   "start(out)", {"start", cornerOf[x["cornerRaw"]], x["nk"], 1},
   "start(in)", {"start", cornerOf[x["cornerRaw"]], x["nk"], -1},
   "crossing", {"cross", x["cornerRaw"], x["nk"], x["dir"]},
   "Uturn", {"uturn", x["cornerRaw"], x["nk"], x["dir"]},
   "pass", {"pass", x["cornerRaw"], x["nk"], x["dir"]},
   "Cturn", {"cturn", "C", x["nk"], 0},
   _, {"UNKNOWN"}];

(* ---------------- the bookkeeping rules (LR8/b1 REPORT section 4 (a1)-(a5)), a THIRD implementation ---------------- *)
(* canonical charts (LR8/b1 REPORT section 2): the bottom labels B(s) and the top labels T(s) of the slots of each corner *)
chartB = <|"E2&E1" -> {"vL", "vs"}, "E4&E5" -> {"vL", "vs"}, "p8" -> {"vL", "vs"}, "p1" -> {"v1", "v2", "v3"}, "E5&E6" -> {"v1", "v2", "v3"},
   "E6&E7" -> {"v1", "v4", "v2", "v3"}, "p7" -> {"v1", "v2", "v5", "v3", "v4"}|>;
chartT = <|"E2&E1" -> {"v+", "v-"}, "E4&E5" -> {"v+", "v-"}, "p8" -> {"v+", "v-"}, "p1" -> {"t2", "t0", "t1"}, "E5&E6" -> {"t2", "t0", "t1"},
   "E6&E7" -> {"t0", "t3", "t1", "t2"}, "p7" -> {"t4", "t0", "t3", "t1", "t2"}|>;
vIndex[x_String] := ToExpression[StringDrop[x, 1]];                     (* "v3" -> 3, "t2" -> 2 *)
tName[m_Integer] := "t" <> ToString[m];
(* the top label reached by the bottom label x in the gap n: A1, A2 from LR8/a2's relabelTop (lem:E6Icorner); A3, A4 from a2's relabelTopExpr,
   turned into pure functions at load time (the stored expressions contain Global`i, Global`n; no dynamic scoping can reach them afterwards) *)
rhoTop[c_, x_, nG_] := Switch[cType[c],
   "A1", If[EvenQ[nG], If[x === "vL", "v+", "v-"], If[x === "vL", "v-", "v+"]],
   "A2", Switch[x, "v1", tName[Mod[2 - nG, 3]], "v2", tName[If[EvenQ[nG], Mod[-nG, 3], Mod[1 - nG, 3]]], "v3", tName[If[EvenQ[nG], Mod[1 - nG, 3], Mod[-nG, 3]]]],
   "A3", tName[a3Top[vIndex[x], nG]],
   "A4", tName[a4Top[vIndex[x], nG]]];
(* P_n[x] in units of G_m (form dlog of the slot): A1 (dlog v), A2 lem:E6Icorner; A3, A4 from a2's PnExpr divided by its Gamma factor *)
Pn[c_, x_, nG_] := Switch[cType[c],
   "A1", If[x === "vL", -Global`q^(2 nG), Global`q^(2 nG)],
   "A2", Switch[x, "v1", -Global`q^(2 nG) (1 + Global`q^2), "v2", Global`q^(2 nG) If[EvenQ[nG], Global`q^2, 1], "v3", Global`q^(2 nG) If[EvenQ[nG], 1, Global`q^2]],
   "A3", Expand[a3Pn[vIndex[x], nG]],
   "A4", Expand[a4Pn[vIndex[x], nG]]];
G3sym = Gamma[-4 Global`hh] Gamma[3 Global`hh]/Gamma[-Global`hh];
G4sym = Gamma[-5 Global`hh] Gamma[4 Global`hh]/Gamma[-Global`hh];
loadA34[ci_] := (
   With[{ex = ci["A3"]["relabelTopExpr"] /. {Global`i -> Slot[1], Global`n -> Slot[2]}}, a3Top = Function[ex]];
   With[{ex = ci["A4"]["relabelTopExpr"] /. {Global`i -> Slot[1], Global`n -> Slot[2]}}, a4Top = Function[ex]];
   With[{ex = (ci["A3"]["PnExpr"]/G3sym) /. {Global`i -> Slot[1], Global`n -> Slot[2]}}, a3Pn = Function[ex]];
   With[{ex = (ci["A4"]["PnExpr"]/G4sym) /. {Global`i -> Slot[1], Global`n -> Slot[2]}}, a4Pn = Function[ex]];);
(* the slot map pi_n(s) = T^{-1}(rho_n(B(s))) *)
piN[c_, nG_] := Module[{ss}, Table[First[First[Position[chartT[c], rhoTop[c, chartB[c][[ss]], nG]]]], {ss, Length[chartB[c]]}]];
(* the slot coefficients of a root: c_s - c_{s+1} = <g, alpha_{beta_s}>, sum c_s = 0 *)
slotCoef[g_, c_] := Module[{be = cWp[c], m, d, c1, ss, ll},
   m = Length[be] + 1; d = pr[g, alpha[#]] & /@ be;
   c1 = Sum[Sum[d[[ll]], {ll, 1, ss - 1}], {ss, 1, m}]/m;
   Table[c1 - Sum[d[[ll]], {ll, 1, ss - 1}], {ss, 1, m}]];
(* the root g' in g + span(beta) with prescribed slot coefficients *)
rootWithCoef[g_, c_, cNew_] := Module[{be = cWp[c], xs, sol, ss},
   xs = Array[xxv, Length[be]];
   sol = Solve[Table[pr[g + xs . (alpha /@ be), alpha[be[[ss]]]] == cNew[[ss]] - cNew[[ss + 1]], {ss, Length[be]}], xs];
   g + (xs /. First[sol]) . (alpha /@ be)];
upPass[g_, c_, nG_] := Module[{cf = slotCoef[g, c], p = piN[c, nG], cNew, ss},
   cNew = Table[0, {Length[cf]}]; Do[cNew[[p[[ss]]]] = cf[[ss]], {ss, Length[cf]}];
   <|"value" -> Expand[Sum[cf[[ss]] Pn[c, chartB[c][[ss]], nG], {ss, Length[cf]}]], "rootAfter" -> rootWithCoef[g, c, cNew]|>];
downPass[g_, c_, nG_] := Module[{cf = slotCoef[g, c], p = piN[c, nG], c0, ss},
   c0 = Table[cf[[p[[ss]]]], {ss, Length[cf]}];
   <|"value" -> -Expand[Sum[c0[[ss]] Pn[c, chartB[c][[ss]], nG], {ss, Length[c0]}]], "rootAfter" -> rootWithCoef[g, c, c0]|>];
cTurnRule[g_, k_] := <|"value" -> Expand[-pr[g, alpha[3]] Global`q^(2 k)], "rootAfter" -> g - pr[g, alpha[3]] alpha[3]|>;
(* the root between two slots: e^x = slot ia/slot ib *)
rootBetween[c_, ia_, ib_] := Module[{ll}, Which[ia < ib, Sum[alpha[cWp[c][[ll]]], {ll, ia, ib - 1}], ia > ib, -Sum[alpha[cWp[c][[ll]]], {ll, ib, ia - 1}],
    True, Table[0, {8}]]];
(* (a5) the start at the local lift k: value (eps_b = 1) q^{2k} K_p (units G_m or K_C+-) and root e^x = va/vb on the canonical chart *)
startRule[c_, k_, dir_] := Module[{ty = cType[c], va, vb, onTop, K},
   If[ty === "C", Return[<|"value" -> Global`q^(2 k), "rootAfter" -> alpha[3]|>]];
   {va, vb, onTop, K} = Switch[{ty, dir},
     {"A1", 1}, If[EvenQ[k], {"v+", "v-"}, {"v-", "v+"}] ~Join~ {True, Global`q^2 - 1},
     {"A1", -1}, {"vL", "vs", False, Global`q^2 + 1},
     {"A2", 1}, {tName[Mod[-k, 3]], tName[Mod[2 - k, 3]], True, Global`q^2 - Global`q^-2},
     {"A2", -1}, {"v1", If[EvenQ[k], "v2", "v3"], False, Global`q^2 + 1 + Global`q^-2},
     {"A3", 1}, {tName[Mod[-k, 4]], tName[Mod[3 - k, 4]], True, Global`q^4 - Global`q^-2},
     {"A3", -1}, {"v1", "v" <> ToString[Mod[2 - k, 3] + 2], False, Global`q^4 + Global`q^2 + 1 + Global`q^-2},
     {"A4", 1}, {tName[Mod[-k, 5]], tName[Mod[4 - k, 5]], True, Global`q^4 - Global`q^-4},
     {"A4", -1}, {"v1", "v" <> ToString[Mod[-k, 4] + 2], False, Global`q^4 + Global`q^2 + 1 + Global`q^-2 + Global`q^-4}];
   With[{ch = If[onTop, chartT[c], chartB[c]]},
    <|"value" -> Expand[Global`q^(2 k) K], "rootAfter" -> rootBetween[c, First[First[Position[ch, va]]], First[First[Position[ch, vb]]]]|>]];
(* run the rules along an event list (kinds from the type); returns the list of {rootBefore, value, rootAfter} *)
runRules[evs_] := Module[{g = None, out = {}, r, ee},
   Do[r = Switch[ee["kind"],
      "start", startRule[ee["corner"], ee["k"], ee["dir"]],
      "cturn", cTurnRule[g, ee["k"]],
      _, If[ee["dir"] == 1, upPass[g, ee["corner"], ee["gap"]], downPass[g, ee["corner"], ee["gap"]]]];
    AppendTo[out, <|"rootBefore" -> g, "value" -> r["value"], "rootAfter" -> r["rootAfter"]|>]; g = r["rootAfter"], {ee, evs}];
   out];
(* the transport tables as TYPED in LR8/b1 REPORT section 4 (a2), (a2'), (a2''): a transcription check of the derived pi_n *)
piTableB1 = <|"A2" -> {{1, 2, 3}, {3, 2, 1}, {2, 3, 1}, {1, 3, 2}, {3, 1, 2}, {2, 1, 3}},
   "A3" -> {{1, 2, 3, 4}, {2, 1, 3, 4}, {4, 1, 3, 2}, {3, 1, 4, 2}, {1, 3, 4, 2}, {2, 3, 4, 1}, {4, 3, 2, 1}, {3, 4, 2, 1}, {1, 4, 2, 3}, {2, 4, 1, 3},
     {4, 2, 1, 3}, {3, 2, 1, 4}},
   "A4" -> {{1, 2, 3, 4, 5}, {3, 2, 1, 4, 5}, {5, 2, 1, 4, 3}, {4, 2, 1, 5, 3}, {2, 4, 1, 5, 3}, {1, 4, 2, 5, 3}, {3, 4, 2, 5, 1}, {5, 4, 2, 3, 1},
     {4, 5, 2, 3, 1}, {2, 5, 4, 3, 1}, {1, 5, 4, 3, 2}, {3, 5, 4, 1, 2}, {5, 3, 4, 1, 2}, {4, 3, 5, 1, 2}, {2, 3, 5, 1, 4}, {1, 3, 5, 2, 4},
     {3, 1, 5, 2, 4}, {5, 1, 3, 2, 4}, {4, 1, 3, 2, 5}, {2, 1, 3, 4, 5}}|>;

(* ---------------- regions and heights of the events ---------------- *)
evRegion[e_] := cRegion[e["corner"]];
evY[e_, b_] := Switch[e["kind"],
   "start", critY[b, e["id"][[2]]],
   "cturn", critY["1", e["id"][[2]]],
   _, exactY[gapY[e["corner"], e["gap"]]]];

(* ---------------- the canonical representative Gamma*_b (REPORT section 2.3) ---------------- *)
(* items in path order: segments <|"item" -> "seg", "kind", "region", ...|> and crossings <|"item" -> "cross", "lineIndex", "line", "Y", "dir",
   "root", "lower", "upper"|>.  Rules:
     start: run from the critical value to the boundary of its region in its direction (outward = up, inward = down; C starts outward to S0);
     passage (crossing, U-turn half, pass): run across the region on the centre line of its gap, in its direction (p7 upward: to +oo);
     C-turn at the lift (1, k): the run folded onto the horizontal ray from the lift: from S0 to the critical value, a small counterclockwise
       loop about it (radius e^{-t/2}/100), and back to S0;
     consecutive events in adjacent regions: vertical segment on the separating line, assigned to the LOWER region; the crossing is at the
       height of the run of the upper region;
     a U-turn (two consecutive passages at one corner): vertical segment on the far line of the region in the direction of the first passage,
       assigned to the region of the corner (at p7 upward: joined at Re ell = +oo, no finite segment);
     the run of the last event (an upward pass at p7) continues to +oo. *)
buildRep[b_, evs_] := Catch[Module[{items = {}, n = Length[evs], e, e2, R, R2, Y1, Y2, g, i},
   Do[e = evs[[i]]; R = evRegion[e];
    Switch[e["kind"],
     "start", AppendTo[items, <|"item" -> "seg", "kind" -> "startRun", "region" -> R, "from" -> "crit",
        "to" -> If[e["dir"] == 1, regionHi[R], regionLo[R]], "Y" -> evY[e, b], "event" -> i, "dir" -> e["dir"]|>],
     "cturn", AppendTo[items, <|"item" -> "seg", "kind" -> "fold", "region" -> 0, "from" -> lineOf[0], "to" -> "crit",
        "Y" -> evY[e, b], "event" -> i, "cw" -> e["cw"]|>],
     _, AppendTo[items, <|"item" -> "seg", "kind" -> "run", "region" -> R, "from" -> If[e["dir"] == 1, regionLo[R], regionHi[R]],
        "to" -> If[e["dir"] == 1, regionHi[R], regionLo[R]], "Y" -> evY[e, b], "event" -> i, "dir" -> e["dir"]|>]];
    If[i < n,
     e2 = evs[[i + 1]]; R2 = evRegion[e2]; Y1 = evY[e, b]; Y2 = evY[e2, b]; g = e["rootAfter"];
     If[g =!= e2["rootBefore"], Throw[{"root mismatch between events", b, i}]];
     Which[
      R2 == R,
       If[! (e["kind"] === "uturn1" && e2["kind"] === "uturn2" && e["id"] === e2["id"]), Throw[{"same region without a U-turn", b, i}]];
       With[{ln = If[e["dir"] == 1, regionHi[R], regionLo[R]]},
        AppendTo[items, If[ln === Infinity,
          <|"item" -> "seg", "kind" -> "atInfinity", "region" -> R, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>,
          <|"item" -> "seg", "kind" -> "vert", "role" -> "U-turn", "region" -> R, "line" -> ln, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>]]],
      Abs[R2 - R] == 1,
       With[{j = Min[R, R2], up = R2 > R},
        If[up,
         AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "step", "region" -> j, "line" -> lineOf[j], "Y1" -> Y1, "Y2" -> Y2,
           "root" -> g|>];
         AppendTo[items, <|"item" -> "cross", "lineIndex" -> j, "line" -> lineOf[j], "Y" -> Y2, "dir" -> 1, "root" -> g, "lower" -> j,
           "upper" -> j + 1|>],
         AppendTo[items, <|"item" -> "cross", "lineIndex" -> j, "line" -> lineOf[j], "Y" -> Y1, "dir" -> -1, "root" -> g, "lower" -> j,
           "upper" -> j + 1|>];
         AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "step", "region" -> j, "line" -> lineOf[j], "Y1" -> Y1, "Y2" -> Y2,
           "root" -> g|>]]],
      True, Throw[{"non-adjacent events", b, i, R, R2}]]],
    {i, n}];
   If[! (evs[[n]]["kind"] === "pass" && evs[[n]]["corner"] === "p7" && evs[[n]]["dir"] == 1), Throw[{"last event is not an upward pass at p7", b}]];
   items]];
piecesOf[items_] := Module[{pcs = {}, cur = {}, crossIdx = 0, entry = "start", ev, it, j},
   Do[If[it["item"] === "cross", crossIdx++;
      AppendTo[pcs, <|"segments" -> cur, "entry" -> entry, "exit" -> crossIdx|>]; cur = {}; entry = crossIdx,
      AppendTo[cur, it]], {it, items}];
   AppendTo[pcs, <|"segments" -> cur, "entry" -> entry, "exit" -> "infinity"|>];
   Table[Module[{p = pcs[[j]], regs},
     regs = Union[#["region"] & /@ p["segments"]];
     ev = Cases[#["event"] & /@ p["segments"], _Integer];
     Join[p, <|"index" -> j, "regions" -> regs, "region" -> If[Length[regs] == 1, First[regs], "INCONSISTENT"], "events" -> ev|>]],
    {j, Length[pcs]}]];
crossingsOf[items_] := MapIndexed[Append[#1, "index" -> First[#2]] &, Select[items, #["item"] === "cross" &]];

(* ---------------- tropical slopes of the canonical chart: <g, dX'> = sum_j <g, alpha_j> dlog w_j, velocities of log w_j per d ell ---------------- *)
(* w1 = e1, w2 = e1 e2/Q1, w3 = e1 e2 e3/(Q1^2 Q2) = f1..f5/(..) = g1 g2/Q8; w7 = f1, w6 = f1 f2/Q7, w5 = f1 f2 f3/(..), w4 = f1..f4/(..), w8 = g1.
   Arm velocities between consecutive corner levels (199 < L): cubic {2,1}: collisions e2 = e3 at 200, e1 = e2 at 204; quintic {4,..,7}: f4 = f5 at
   201, f3 = f4 at 203, f2 = f3 at 206, f1 = f2 at 210; quadratic {8}: g1 = g2 at 202; the node w3 has velocity 1 above 199.  Below 199 every
   velocity is 0 (the upper node root -> 1, every arm at its bottom). *)
velE[L_] := Which[L < 200, {0, 0, 1}, L < 204, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
velF[L_] := Which[L < 201, {0, 0, 0, 0, 1}, L < 203, {0, 0, 0, 1/2, 1/2}, L < 206, {0, 0, 1/3, 1/3, 1/3}, L < 210, {0, 1/4, 1/4, 1/4, 1/4},
   True, {1/5, 1/5, 1/5, 1/5, 1/5}];
velG[L_] := If[L < 202, {0, 1}, {1/2, 1/2}];
velW[L_] := Module[{vE = velE[L], vF = velF[L], vG = velG[L]},
   {vE[[1]], vE[[1]] + vE[[2]], 1, vF[[1]] + vF[[2]] + vF[[3]] + vF[[4]], vF[[1]] + vF[[2]] + vF[[3]], vF[[1]] + vF[[2]], vF[[1]], vG[[1]]}];
slopeAt[g_, L_] := If[L < 199, 0, Sum[pr[g, alpha[j]] velW[L][[j]], {j, 8}]];
cornerLevels = {199, 200, 201, 202, 203, 204, 206, 210};
crossingSlope[cr_] := slopeAt[cr["root"], (cLevel[regionCorner[cr["lower"]]] + cLevel[regionCorner[cr["upper"]]])/2];
(* the W_p-invariant projection (orthogonal for the Cartan form) *)
projInv[g_, c_] := Module[{sr = alpha /@ cWp[c], cc, xs},
   xs = Array[cc, Length[sr]];
   g - (xs /. First[Solve[Table[pr[g - xs . sr, sr[[j]]] == 0, {j, Length[sr]}], xs]]) . sr];
midBelow[c_] := If[c === "C", 397/2, (cLevel[c] + Max[Select[cornerLevels, # < cLevel[c] &]])/2];
midAbove[c_] := If[c === "p7", 211, (cLevel[c] + Min[Select[cornerLevels, # > cLevel[c] &]])/2];
(* the rest slope s_p(g) on the region of p: the slope of the W_p-invariant part (constant on B_p, fact F9) *)
restSlope[g_, R_] := slopeAt[projInv[g, regionCorner[R]], midAbove[regionCorner[R]]];
(* the quintic-arm coefficients of a root on (f1, .., f5) (mean removed) and their slope on 203 < L < 206 (for the band) *)
quinticCoef[g_] := slotCoef[g, "p7"];
quinticSlopeBand[g_] := quinticCoef[g] . {0, 0, 1/3, 1/3, 1/3};

(* ---------------- the canonical sheet: the constants of the C-ray argument at s = sv (all monotone in s, REPORT section 4) ---------------- *)
(* KDelta: |Delta_C| <= KDelta e^{-3t/2} on |w3| >= e^{-t/2}/4 (d3-node N3 (a)); Keta: |zeta_pm -+ 1| <= Keta e^{-t} (N5); rho2: the fixed radius
   of Part 2 in the c-plane (Part 2 covers |c - c0| <= rho2, Part 1 covers rho >= rho1(s); rho2 >= rho1(s8) is required). *)
maj1[sv_, KD_, Ke_, rho2_, rB_] := Module[{eta, j0, e0, a0, imB, reB, phiMax, sinLow, rho1, e1, d1sq},
   eta = KD sv^2;                                      (* |Delta_C|/|r| <= eta on the whole chart *)
   j0 = (Ke sv^2)^2/(1 - Ke sv^2);                     (* |J(zeta_sigma) - 2 sigma| <= j0 *)
   e0 = j0 + eta;                                      (* |c_0 - 2 sigma| <= e0 *)
   a0 = 2 sv + sv^2 + sv e0;                           (* |lambda*_sigma - 1| <= a0 *)
   imB = 2 sv sin20Up + sv^2 + sv e0;                  (* |Im lambda*_sigma| <= 2 s sin(pi/20) + s^2 + s e0 *)
   reB = 1 - 2 sv - sv e0;                             (* Re lambda*_sigma >= 1 - 2 s - s e0 *)
   phiMax = imB/reB;                                   (* |arg lambda*_sigma| <= arctan(|Im|/Re) <= |Im|/Re *)
   sinLow = sin20Low - phiMax;                         (* sin(beta) = sin(pi/20 - arg lambda_star) >= sin(pi/20) - phiMax *)
   rho1 = 2 (e0 + eta)/sinLow;
   e1 = e0 + rho2;
   d1sq = 2 (e1 + eta);
   <|"s" -> sv, "eta" -> eta, "j0" -> j0, "e0" -> e0, "a0" -> a0, "imB" -> imB, "reB" -> reB, "phiMax" -> phiMax, "sinLow" -> sinLow,
    "rho1" -> rho1, "rho2" -> rho2, "e1" -> e1, "d1sq" -> d1sq, "rB" -> rB,
    "condA0" -> (a0 <= 1/2),
    "condRe" -> (reB > 0),
    "condPhi" -> (sinLow > 0 && phiMax < x20Low),
    "condRho12" -> (rho1 <= rho2),
    "condOuter" -> (1 - 256 sv^6 - 16 sv^2 (3 + sv^2) - 16 KD sv^5 > 0),
    "condRho2x" -> ((1 - a0)/sv >= rho2),
    "condFar" -> (e1 + eta < 1/2),
    "condDisc" -> (d1sq <= rB^2),
    "condRoucheB" -> (rB^2/(1 + rB) - e1 > eta),
    "condRoucheDeriv" -> ((5/2) KD sv^2 < (rB (2 - rB))/(1 + rB)^2),
    "condCauchyDisc" -> (1 - rB - 2/5 > 1/4),
    "condModelInside" -> (16 sv^2 (3 + sv^2) + 16 sv^3 < 1),
    "condLoop" -> ((1 + a0) (1/100) eUp[1/100, 10] <= Min[rho2, 1/50])|>];
maj1CondNames = {"condA0", "condRe", "condPhi", "condRho12", "condOuter", "condRho2x", "condFar", "condDisc", "condRoucheB", "condRoucheDeriv",
   "condCauchyDisc", "condModelInside", "condLoop"};
