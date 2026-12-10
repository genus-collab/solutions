(* a1-lib.wl -- workflow lr8, agent a1 (E8 Iritani form, stage 3, large radius, stage A1), 15 Oct 2026.  Shared definitions.
   Adapted from P/work/route2e8/s0/lr/lr-lib.wl (agent lr, 9 Oct 2026; copied, not run from P) and from the E7 libraries
   P/work/route2e7/lr7/a1/e7lr-lib.wl, e7lr-corner-lib.wl (agent a1 of E7).  Read-only inputs under P (absolute paths); nothing is
   written outside this agent's folder.  ASCII only.
   CONVENTIONS (as lr): project labelling of E8 (chain 1-2-3-4-5-6-7, node 8 on 3, trivalent node 3; arms {2,1} (A2), {4,5,6,7} (A4),
   {8} (A1), listed from the node outwards); weights and roots in ROOT coordinates (c . Cart = Dynkin labels); x_k = <alpha_k, X>;
   X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3), d = (2,1,1,2,1,1,1,3) (decision D1);
   Q_k = e^{-x_k}; r = e^{-x_3/2} = e^{i pi/20} e^{-t/2}; w_j = e^{<omega_j, X' - X>};
   S_i(Q, w) = sum over omega in W(omega_i) of Q^{omega_i - omega} w^{Cart . omega}; Y_i(X') = e^{<omega_i, X>} S_i(Q, w).
   Arm variables: e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2;  f1 = w7, f2 = Q7 w6/w7, f3 = Q7 Q6 w5/w6, f4 = Q7 Q6 Q5 w4/w5,
   f5 = Q7 Q6 Q5 Q4 w3/w4;  g1 = w8, g2 = Q8 w3/w8.  Levi symbols: aS[1] = e_1(e), aS[2] = e_2(e)/Q1, bS[1] = e_1(f), bS[2] = e_2(f)/Q7,
   bS[3] = e_3(f)/(Q7^2 Q6), bS[4] = e_4(f)/(Q7^3 Q6^2 Q5), gS = g1 + g2, W3 = w3. *)

$HistoryLength = 0;
a1Dir = Module[{d = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]]}, d = StringReplace[d, "\\" -> "/"]; StringTrim[d, RegularExpression["/+$"]]];
a1Root = StringReplace[a1Dir, RegularExpression["/scripts$"] -> ""];
projDir = Global`pkgVProj;
lrDir = projDir <> "/work/route2e8/s0/lr";
If[! Global`pkgFileExistsQ[a1Dir <> "/a1-lib.wl"], Print["FAIL  cannot locate the script folder (", a1Dir, ")"]; Exit[3]];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[TrueQ[x == 0], "0", ToString[ScientificForm[N[Abs[x], 3], NumberFormat -> (If[#3 === "", #1, Row[{#1, "e", #3}]] &)]]];
sf6[x_] := StringReplace[ToString[N[x, 6], InputForm], RegularExpression["`[0-9.]*"] -> ""];
memMB[] := Round[MaxMemoryUsed[]/2.^20, 0.1];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", memMB[], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- group data ---------------- *)
gd8 = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
Cart = "Cart" /. gd8; marks = "marks" /. gd8; posRoots = "posRoots" /. gd8;
fw = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
arms = {{2, 1}, {4, 5, 6, 7}, {8}};
QQ = Array[Qv, 8];
armSyms = {{aS[1], aS[2]}, {bS[1], bS[2], bS[3], bS[4]}, {gS}};
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};      (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
levSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS};

(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed); verbatim from lr-lib.wl orbitRoot *)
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
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
orbitOf[i_] := orbitOf[i] = orbitRoot[i];

(* ---------------- the Levi forms of agent lr (read only) ---------------- *)
leviFile[i_] := lrDir <> "/data/e8-levi-" <> ToString[i] <> ".m";
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[leviFile[i]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];

(* arm variables as Laurent monomials in w *)
eW = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
fW = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
gW = {wv[8], Qv[8] wv[3]/wv[8]};
leviToW = {aS[1] -> Total[eW], aS[2] -> SymmetricPolynomial[2, eW]/Qv[1],
   bS[1] -> Total[fW], bS[2] -> SymmetricPolynomial[2, fW]/Qv[7], bS[3] -> SymmetricPolynomial[3, fW]/(Qv[7]^2 Qv[6]),
   bS[4] -> SymmetricPolynomial[4, fW]/(Qv[7]^3 Qv[6]^2 Qv[5]), gS -> Total[gW], W3 -> wv[3]};
(* the orbit sum as a Laurent polynomial in w over Z[Q] *)
SofQwSym[i_, C_] := Module[{lam = C . Cart, m = ConstantArray[fw[[i]], Length[C]] - C},
   Total[Table[(Times @@ (QQ^m[[r]])) (Times @@ (Array[wv, 8]^lam[[r]])), {r, Length[C]}]]];
nT[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];

(* ---------------- the corner skeleton of agent lr (read only) ---------------- *)
skel = Global`pkgGet[lrDir <> "/data/e8-corners-skeleton.m"];
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
skelRow[nm_] := SelectFirst[skel["corners"], #["corner"] === nm &];
varpiOf[nm_] := skelRow[nm]["varpi"];
mExpOf[nm_] := varpiOf[nm] - fw[[3]];
levelOf[nm_] := varpiOf[nm] . dd;
phaseOverPiOf[nm_] := -(varpiOf[nm] . marks)/60;
modelOf[nm_] := skelRow[nm]["model"];
lamStarOf[nm_, r_] := Switch[modelOf[nm], "A1", -1/4, "A2", 4/27, "A3", -27/256, "A4", 256/3125,
   "C", If[nm === "C-", (1 - r)^2, (1 + r)^2]];
logLamStarCan[nm_, r_] := Switch[modelOf[nm], "A1", -Log[4] + I Pi, "A2", Log[4/27], "A3", Log[27/256] + I Pi, "A4", Log[256/3125],
   "C", If[nm === "C-", 2 Log[1 - r], 2 Log[1 + r]]];
