(* c1pre8-lib.wl -- agent c1-pre of workflow lr8c1 (E8 Iritani form, stage 3, C1), 15 Oct 2026.  Shared definitions for steps156-a/b/c/d.wls
   and make-mock.wls.  The E8 port of P/work/route2e7/lr7c1/c1-pre/c1pre-lib.wl (E7, 7 Oct 2026); the orbit generator orbitRoot and the Levi
   conventions are copied verbatim from P/work/route2e8/lr8/a1/scripts/a1-lib.wl (0e36b587..; agent a1, itself copied from lr-lib.wl), not run
   from P.  Read-only inputs under P (absolute paths, sha256 checked on loading; nothing is written outside this agent's folder):
     scripts/data/e8/e8-group-data.m                    4a106673..  (Cartan matrix, marks, positive roots)
     work/route2e8/lr8/a1/e8-corners.m                  05571af1..  (THE CORNER TABLE)
     work/route2e8/s0/lr/data/e8-levi-1..8.m            (the Levi forms S_i = s_i + R_i of agent lr; loaded only when used)
   Conventions (as LR8/a1): project labelling of E8 (chain 1-..-7, node 8 on 3, trivalent node 3; arms {2,1} (A2), {4,5,6,7} (A4), {8} (A1));
   weights and roots in ROOT coordinates (c . Cart = Dynkin labels); x_k = <alpha_k, X>, X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/120,
   marks = (2,4,6,5,4,3,2,3), d = dd = (2,1,1,2,1,1,1,3); Q_k = e^{-x_k} = e^{pi i marks_k/60} s^(2 dd_k), s = e^{-t/2}; r = e^{-x_3/2} =
   e^{i pi/20} s; w_j = e^{<omega_j, X' - X>}.  ASCII only. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
c1Dir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
c1Dir = StringReplace[c1Dir, "\\" -> "/"];
If[! StringEndsQ[c1Dir, "/"], c1Dir = c1Dir <> "/"];
If[! Global`pkgFileExistsQ[c1Dir <> "c1pre8-lib.wl"], Print["FAIL  cannot locate the script folder (", c1Dir, ")"]; Exit[3]];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[TrueQ[x == 0], "0", ToString[NumberForm[N[x, 4], 4, ExponentFunction -> (If[-3 <= # <= 3, Null, #] &), NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
memMB[] := Round[MaxMemoryUsed[]/2.^20, 0.1];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1],
    " s;  max memory ", memMB[], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
(* an input bound by sha256: registered as a check; on a mismatch the run stops (nothing downstream would mean anything) *)
needSha[f_, h_, what_] := Module[{hh = sha[f]}, If[! chk["input " <> what <> " " <> FileNameTake[f] <> " is the recorded file (sha256 " <> StringTake[h, 16] <> "...)", hh === h],
    Print["  found sha256 ", hh, ": STOP"]; summaryExit[]]];

(* ---------------- group data ---------------- *)
groupFile = projDir <> "/scripts/data/e8/e8-group-data.m";
needSha[groupFile, "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550", "group data"];
gd8 = Global`pkgGet[groupFile];
Cart = "Cart" /. gd8; marks = "marks" /. gd8; posRoots = "posRoots" /. gd8;
fw = Inverse[Cart];                                   (* rows = root coordinates of omega_1..omega_8 *)
dd = {2, 1, 1, 2, 1, 1, 1, 3};
arms = {{2, 1}, {4, 5, 6, 7}, {8}};
QQ = Array[Qv, 8];
levSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS};
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};   (* s_i, i = 1..8 *)
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};

(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed): VERBATIM from a1-lib.wl (= lr-lib.wl orbitRoot) *)
orbitRoot[i_] := Module[{cart = Cart, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fw;
   lam0 = UnitVector[rk, i];
   pend = <|(lam0 . hvec) -> {lam0}|>;
   While[Length[pend] > 0,
    h = Max[Keys[pend]]; L = Union[pend[h]]; pend = KeyDrop[pend, h];
    AppendTo[out, L];
    Do[sub = Pick[L, Positive[L[[All, k]]]];
     If[Length[sub] > 0,
      ch = sub - Outer[Times, sub[[All, k]], cart[[k]]];
      hs = ch . hvec;
      grpH = GatherBy[Range[Length[ch]], hs[[#]] &];
      Do[Module[{hh = hs[[First[idx]]]}, pend[hh] = Join[Lookup[pend, hh, {}], ch[[idx]]]], {idx, grpH}]],
     {k, rk}]];
   lamAll = Join @@ out;
   Developer`ToPackedArray[lamAll . fw]];
orbitOf[i_] := orbitOf[i] = orbitRoot[i];

(* ---------------- the Levi forms of agent lr (read only; sha256 as recorded by LR8/a1 REPORT section 1) ---------------- *)
leviDir = projDir <> "/work/route2e8/s0/lr/data";
leviSha = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
leviFile[i_] := leviDir <> "/e8-levi-" <> ToString[i] <> ".m";
leviS[i_] := leviS[i] = Module[{dat}, needSha[leviFile[i], leviSha[[i]], "Levi form S_" <> ToString[i]]; dat = Global`pkgGet[leviFile[i]];
    If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];

(* arm variables as Laurent monomials in w (a1-lib.wl, verbatim) *)
eW = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
fW = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
gW = {wv[8], Qv[8] wv[3]/wv[8]};
leviToW = {aS[1] -> Total[eW], aS[2] -> SymmetricPolynomial[2, eW]/Qv[1],
   bS[1] -> Total[fW], bS[2] -> SymmetricPolynomial[2, fW]/Qv[7], bS[3] -> SymmetricPolynomial[3, fW]/(Qv[7]^2 Qv[6]),
   bS[4] -> SymmetricPolynomial[4, fW]/(Qv[7]^3 Qv[6]^2 Qv[5]), gS -> Total[gW], W3 -> wv[3]};
nT[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];

(* ---------------- the corner table (LR8/a1) ---------------- *)
cornerFile = projDir <> "/work/route2e8/lr8/a1/e8-corners.m";
needSha[cornerFile, "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896", "corner table"];
corTab = Global`pkgGet[cornerFile];
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
cor[p_] := corTab["corners"][p];
labelOf = AssociationThread[cornerNames, cor[#]["label"] & /@ cornerNames];
cornerOfLabel = corTab["cornerOfLabel"];
levTab = AssociationThread[cornerNames, cor[#]["level"] & /@ cornerNames];
isC[p_] := MemberQ[{"C-", "C+"}, p];
fileTag = <|"C-" -> "Cminus", "C+" -> "Cplus", "E2&E1" -> "E2E1", "p1" -> "p1", "E4&E5" -> "E4E5", "E5&E6" -> "E5E6", "E6&E7" -> "E6E7", "p7" -> "p7", "p8" -> "p8"|>;

(* ---------------- majorants in s (exact) ---------------- *)
(* |Q_k| = s^(2 dd_k), |r| = s along the path; majorant of a polynomial in Q_k, r with exact coefficients: sum |coef| s^(order) *)
majS[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, Join[QQ, {Global`r}]];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Algebraics]) &], Print["majS: non-numeric coefficient"]; Abort[]];
   Total[Abs[#[[2]]] Global`s^(#[[1]] . Join[2 dd, {1}]) & /@ cr]];
(* certified rational s0 >= e^{-t0/2}: a partial sum of the exponential series (all terms positive) exceeds 1/s0 *)
expLower[x_, K_: 60] := Sum[x^k/k!, {k, 0, K}];          (* for x >= 0 rational: a lower bound of e^x *)
s0Of[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6},
   If[! (expLower[t0/2] > 1/e0), Print["s0Of: certificate failed"]; Abort[]]; e0];
(* certified upper bound x (rational, step 10^-6) of log y for a rational y >= 1:  expLower[x] > y  implies e^x > y *)
logUpper[y_] := If[y == 1, 0, Module[{x = Ceiling[N[Log[y], 30] 10^6 + 1]/10^6}, If[! (expLower[x] > y), Print["logUpper: certificate failed for ", y]; Abort[]]; x]];

(* ---------------- Step 5: the level-separation margins (exact rationals) ---------------- *)
absLam = <|"C-" -> 1, "C+" -> 1, "E2&E1" -> 1/4, "p1" -> 4/27, "E4&E5" -> 1/4, "E5&E6" -> 4/27, "E6&E7" -> 27/256, "p7" -> 256/3125, "p8" -> 1/4|>;   (* |lambda*_p| at r = 0 *)
cbarTab = AssociationThread[cornerNames, majS[cor[#]["c"]] & /@ cornerNames];
(* marginsFor[t0, lev, ck]: s0 = s0Of[t0]; delta_p = cbar_p(s0)/(1 - cbar_p(s0)) (+ 2 s0/(1 - s0) at C-+); for the 35 pairs other than the C pair,
   a = the corner of the lower level (by the level table lev), margin = (L_b - L_a) t0 - U_ab - delta_a - delta_b, U_ab >= |log y_ab| certified.
   ck = chk (registered checks) or (TrueQ[#2] &) (silent). *)
marginsFor[t0_, lev_, ck_] := Module[{s0, delta, pairs, n = Length[cornerNames]},
   s0 = s0Of[t0];
   ck["B1 t0 = " <> ToString[t0, InputForm] <> ": s0 = " <> ToString[s0, InputForm] <> " >= e^{-t0/2} (exact: sum_{k<=60} (t0/2)^k/k! > 1/s0; all terms positive)", expLower[t0/2] > 1/s0];
   ck["B1 t0 = " <> ToString[t0, InputForm] <> ": cbar_p(s0) < 1/2 for every corner and s0 < 1/2 (Log(1 + c_p) and Log(1 -+ r) are principal, continuous, and the bounds apply)",
    AllTrue[cornerNames, (cbarTab[#] /. Global`s -> s0) < 1/2 &] && s0 < 1/2];
   delta = AssociationThread[cornerNames, Module[{cb = cbarTab[#] /. Global`s -> s0}, cb/(1 - cb) + If[isC[#], 2 s0/(1 - s0), 0]] & /@ cornerNames];
   pairs = Flatten[Table[If[Sort[{cornerNames[[i]], cornerNames[[j]]}] =!= Sort[{"C-", "C+"}],
       Module[{a, b, y, U},
        {a, b} = SortBy[{cornerNames[[i]], cornerNames[[j]]}, lev];
        y = absLam[b]/absLam[a];
        U = logUpper[Max[y, 1/y]];
        {<|"a" -> a, "b" -> b, "labelA" -> labelOf[a], "labelB" -> labelOf[b], "La" -> lev[a], "Lb" -> lev[b], "y" -> y, "U" -> U,
          "deltaA" -> delta[a], "deltaB" -> delta[b], "margin" -> (lev[b] - lev[a]) t0 - U - delta[a] - delta[b]|>}], {}], {i, n}, {j, i + 1, n}], 2];
   ck["B1 t0 = " <> ToString[t0, InputForm] <> ": the 35 pairs of corners other than the C pair lie on different levels; every log bound U_ab is certified: U = 0 if y = 1, else sum_{k<=60} U^k/k! > max(y, 1/y)",
    Length[pairs] == 35 && AllTrue[pairs, #["La"] < #["Lb"] &] && AllTrue[pairs, If[#["y"] == 1, #["U"] == 0, expLower[#["U"]] > Max[#["y"], 1/#["y"]]] &]];
   <|"t0" -> t0, "s0" -> s0, "delta" -> delta, "pairs" -> pairs|>];
