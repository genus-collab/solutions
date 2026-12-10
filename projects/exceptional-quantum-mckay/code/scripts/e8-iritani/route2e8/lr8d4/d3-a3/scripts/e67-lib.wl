(* e67-lib.wl -- agent d3-a3 of workflow lr8d4 (E8 large radius, stage 3, D part 1; 16 Oct 2026).
   THE A3 CHART AT THE CORNER E6&E7 (label 3, level 206, collision f2 = f3 INSIDE the quintic arm {4,5,6,7}):
   the deflation of the big root f1 (cancellation-free coefficients) followed by E7's Hessian-root Moebius chart
   (P/work/route2e7/lr7d4/d3-a3) applied to the normalised deflated quartic.  Shared definitions.
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerics only in e67-d.wls (sanity, not part of any proof).

   Generic machinery copied from LR8C1/c1-a3/scripts/a3-lib.wl (sha256 141283f7...: inputs with sha256, orbits, orbit sums, Levi forms,
   ep-polys, majorants) and from E7 lr7d4/d3-a3/d3a3-lib.wl (exponential enclosures, certified rational roots, outward rounding,
   b-polys), the b-polys being extended here to THREE variables.

   Inputs (read only, absolute paths under P; sha256 checked by the scripts):
     P/scripts/data/e8/e8-group-data.m          Cartan matrix, marks
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  the Levi forms S_i = s_i + R_i (proved by full expansion: LR8/a1 for i != 3, the Stanage
                                                task levi-S3 of lr8c1 for i = 3, bound to these bytes by LR8C1 post-s3)
     P/work/route2e8/lr8/a1/e8-corners.m        THE CORNER TABLE (05571af1)
     P/work/route2e8/lr8c1/c1-a3/data/enc-E6E7.m  C1 at E6&E7 (71a3cd7a; only for the consistency checks and one control)

   NOTATION (LR8/a1, LR8C1/c1-a3).  s = ep = e^{-t/2}, delta = s^2.  Along X(t), |Q_k| = s^(2 d_k) EXACTLY, d = (2,1,1,2,1,1,1,3).
   Base unknowns (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS) <- (S_1, S_2, S_4, .., S_8); Ww := 1/w3.
   At E6&E7: M_q = Q4 Q5^2 Q6^3 (|M_q| = s^14), kappa_p = kappa_C/M_q, lambda := Lambda/kappa_p = M_q lambda_C; offset o := L - 206;
   y := |lambda| = e^{o t}.  THE TWO END VARIABLES:
        yh := s^4/y = e^{-(2 + o) t}   (= 1 at o = -2, level 204: the forced lower end, E7's mechanism),
        yu := s^4 y = e^{-(2 - o) t}   (= 1 at o = +2, level 208: the reciprocal defect at the top),
   with yh yu = s^8 EXACTLY.
   Quintic arm (v = mu/b1): P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf, al2 = Q7 b2/b1^2, al3 = al2^2 k6, al4 = al2^3 k5, bf = al2^4 Bt,
        k6 = Q6 b3 b1/b2^2, k5 = Q6^2 Q5 b4 b1^2/b2^3, Bt = M_q w3 b1^3/b2^4 = -lambda (1 + x) b1^3/b2^4 (x = -T3/lambda, T3 = M_q (sigma3 - R3)).

   MAJORANT ALGEBRA.
   (1) univariate s-polys: Association n -> K (K >= 0 exact rational): sum_n K s^n.
   (2) TRI-POLYS: Association {kE, kH, kU} -> K (K >= 0 exact rational; kE rational, possibly negative in intermediate steps; kH, kU >= 0
       rational) standing for sum K ep^kE yh^kH yu^kU.  They are kept NORMALISED: no key has kH > 0 and kU > 0 (yh^m yu^m = ep^(8 m) is
       applied exactly, tpNorm).  A tri-poly with all K >= 0 and all kE, kH, kU >= 0 ("monotone", tpMonotone) is non-decreasing in each of
       ep, yh, yu on (0, oo)^3.  On a REGION {t >= tD, yh <= yhD, yu <= yuD} (every point has ep <= epD, yh <= yhD, yu <= yuD) its supremum is
       therefore at most its value at the corner (epD, yhD, yuD), an exact rational upper bound (tpAtUp, fractional powers rounded up by
       certified roots).  For a fixed offset range [oLo, oHi] in [-2, 2] at t >= tD: yh = e^{-(2 + o) t} <= e^{-(2 + oLo) tD} and
       yu <= e^{-(2 - oHi) tD}, so the fixed range lies in the region with yhD = e^{-(2 + oLo) tD}, yuD = e^{-(2 - oHi) tD} (rational upper
       bounds by expBounds).  Factors 1/(1 - g) (g monotone, g <= gStar on the region) are replaced by the CONSTANT 1/(1 - gStar). *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr8Dir = projDir <> "/work/route2e8/lr8";
lrDir = projDir <> "/work/route2e8/s0/lr";
lr8c1Dir = projDir <> "/work/route2e8/lr8c1";
e67Dir = Module[{f = If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine], $InputFileName]},
   StringReplace[StringReplace[DirectoryName[ExpandFileName[f]], "\\" -> "/"], RegularExpression["/+$"] -> ""]];
e67Root = StringReplace[e67Dir, RegularExpression["/scripts$"] -> ""];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := Module[{y = N[Abs[x], 20]}, If[y == 0, "0", ToString[ScientificForm[y, 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", ToString[NumberForm[AbsoluteTime[] - T0lib, {8, 1}]],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- inputs with their sha256 ---------------- *)
inputFiles = <|
   "group" -> {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "levi1" -> {lrDir <> "/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "levi2" -> {lrDir <> "/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "levi3" -> {lrDir <> "/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "levi4" -> {lrDir <> "/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "levi5" -> {lrDir <> "/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "levi6" -> {lrDir <> "/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "levi7" -> {lrDir <> "/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "levi8" -> {lrDir <> "/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   "corners" -> {lr8Dir <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "encE6E7" -> {lr8c1Dir <> "/c1-a3/data/enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304"}|>;
inputShaOK := inputShaOK = AllTrue[Values[inputFiles], sha[#[[1]]] === #[[2]] &];

(* ---------------- group data, orbits (verbatim from a3-lib.wl / lr-lib.wl orbitRoot) ---------------- *)
gd8 = Global`pkgGet[inputFiles["group"][[1]]];
Cart = "Cart" /. gd8; marks = "marks" /. gd8;
fw = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
QQ = Array[Qv, 8];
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
mExp[i_] := mExp[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitOf[i]];
ordOf[i_] := ordOf[i] = mExp[i] . (2 dd);
sigLow[i_, n_] := Module[{sel = Pick[mExp[i], Thread[ordOf[i] <= n]]}, Total[(Times @@ (QQ^#)) & /@ sel]];
sigHist[i_, nLo_, nHi_ : Infinity] := Module[{o = Select[ordOf[i], nLo < # <= nHi &]}, Association[Rule @@@ Tally[o]]];

(* ---------------- the Levi forms of agent lr (read only) ---------------- *)
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[inputFiles["levi" <> ToString[i]][[1]]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};     (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
baseNames = {"a1", "a2", "b4", "b3", "b2", "b1", "g"};
posB4 = 3; posB3 = 4; posB2 = 5; posB1 = 6;
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
RR = Table[leviR[i], {i, 8}];
RW = Table[Expand[RR[[i]] /. W3 -> 1/Ww], {i, 8}];
RWvars = Join[baseSyms, {Ww}, QQ];
RWcr = Table[CoefficientRules[RW[[i]], RWvars], {i, 8}];
Qbnd = Table[{Qv[k], 1, 2 dd[[k]]}, {k, 8}];                  (* |Q_k| = s^(2 d_k) *)
dRules[cr_List, k_Integer] := Select[Map[{#[[1]] - UnitVector[16, k], #[[2]] #[[1, k]]} &, cr], #[[1, k]] >= 0 &];

(* ---------------- corner data (checked against e8-corners.m in e67-a A0) ---------------- *)
cornersE8 := cornersE8 = Global`pkgGet[inputFiles["corners"][[1]]];
MqE = Qv[4] Qv[5]^2 Qv[6]^3; nMq = 14;
lamStarE = -27/256;
cE = -(4/3) Qv[6] - (3/4) Qv[7];
levelE = 206;

(* ---------------- s-polys ---------------- *)
epAdd[a_Association, b_Association] := DeleteCases[Merge[{a, b}, Total], 0];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   DeleteCases[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total], 0]];
epPow[a_Association, k_Integer?NonNegative] := If[k == 0, <|0 -> 1|>, Fold[epMul[#1, #2] &, a, ConstantArray[a, k - 1]]];
epScale[a_Association, c_] := DeleteCases[Map[c # &, a], 0];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCap[a_Association, nc_, e0_] := Module[{lo = KeySelect[a, # <= nc &], hi = KeySelect[a, # > nc &]},
   If[Length[hi] == 0, lo, epAdd[lo, <|nc -> Total[KeyValueMap[#2 e0^(#1 - nc) &, hi]]|>]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
majRules[cr_List, bnd_List] := If[cr === {}, <||>, DeleteCases[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total], 0]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient"]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["majPoly: negative exponent"]; Abort[]];
   majRules[cr, bnd]];

(* ---------------- rounding (outward), certified powers and exponentials ---------------- *)
(* rndUpSig / rndDnSig: to about 25 significant digits; the float only chooses the scale; the result is an exact rational >= c (resp. <= c) *)
rndUpSig[c_] := If[c == 0, 0, Module[{e = Floor[Log10[N[Abs[c], 50]]]}, Ceiling[c 10^(24 - e)]/10^(24 - e)]];
rndDnSig[c_] := If[c == 0, 0, Module[{e = Floor[Log10[N[Abs[c], 50]]]}, Floor[c 10^(24 - e)]/10^(24 - e)]];
rndUpDec[x_, d_ : 10] := Ceiling[x 10^d]/10^d;
rndDnDec[x_, d_ : 10] := Floor[x 10^d]/10^d;
(* upPow[x, r] >= x^r, loPow[x, r] <= x^r for rational x >= 0 and rational r >= 0 (certified by exact integer powers) *)
upPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Ceiling[N[x^r, 60] 10^40 + 1]/10^40;
    If[! (z > 0 && z^q >= x^p), Print["upPow: certificate failed"]; Abort[]]; z]];
loPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Floor[N[x^r, 60] 10^40 - 1]/10^40;
    If[! (z >= 0 && z^q <= x^p), Print["loPow: certificate failed"]; Abort[]]; z]];
expSeriesLo[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}];
expSeriesHi[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}] + 2 u^(k + 1)/(k + 1)!;      (* e^u <= partial sum + 2 u^(k+1)/(k+1)! for 0 <= u <= 1/2 *)
(* {lo, hi} with lo <= e^x <= hi, exact rationals (x rational); rounded outward to 30 significant digits *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 30},
   If[x == 0, Return[{1, 1}]];
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]; hi = expSeriesHi[ax/2^m, kk];
   Do[lo = rndDnSig[lo^2]; hi = rndUpSig[hi^2], {m}];
   If[x >= 0, {lo, hi}, {rndDnSig[1/hi], rndUpSig[1/lo]}]];

(* ---------------- tri-polys in (ep, yh, yu), yh yu = ep^8 ---------------- *)
tpNormKey[{kE_, kH_, kU_}] := If[kH > 0 && kU > 0, Module[{m = Min[kH, kU]}, {kE + 8 m, kH - m, kU - m}], {kE, kH, kU}];
tpClean[a_Association] := Select[a, # =!= 0 &];
tpNorm[a_Association] := tpClean[Merge[KeyValueMap[tpNormKey[#1] -> #2 &, a], Total]];
tpAdd[a_Association, b_Association] := tpClean[Merge[{a, b}, Total]];
tpAdd[a_Association, b_Association, c__Association] := tpAdd[tpAdd[a, b], c];
tpMul0[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   tpClean[Merge[Flatten[Table[tpNormKey[ka + kb] -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
tpMul[a_Association, b_Association] := tpCompress[tpMul0[a, b]];
tpMul[a_Association, b_Association, c__Association] := tpMul[tpMul[a, b], c];
tpPow[a_Association, n_Integer?Positive] := Fold[tpMul, a, ConstantArray[a, n - 1]];
tpScale[a_Association, c_] := tpClean[Map[c # &, a]];
tpConst[c_] := If[c === 0, <||>, <|{0, 0, 0} -> c|>];
tpMono[c_, kE_, kH_, kU_] := If[c === 0, <||>, tpNorm[<|{kE, kH, kU} -> c|>]];
tpFromS[s_Association] := tpClean[KeyMap[{#, 0, 0} &, s]];
tpMinE[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a][[All, 1]]]];
tpMinH[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a][[All, 2]]]];
tpMinU[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a][[All, 3]]]];
tpCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # > 0) &] && AllTrue[Flatten[Keys[a]], Element[#, Rationals] &] &&
   AllTrue[Keys[a], ! (#[[2]] > 0 && #[[3]] > 0) &];
tpMonotone[a_Association] := tpCheck[a] && tpMinE[a] >= 0 && tpMinH[a] >= 0 && tpMinU[a] >= 0;
tpPart0[a_Association] := KeySelect[a, #[[2]] == 0 && #[[3]] == 0 &];     (* the pure-ep part *)
tpPartH[a_Association] := KeySelect[a, #[[2]] > 0 &];                      (* the yh-part (lower end) *)
tpPartU[a_Association] := KeySelect[a, #[[3]] > 0 &];                      (* the yu-part (upper end) *)
tpShiftE[a_Association, k_] := KeyMap[{#[[1]] + k, #[[2]], #[[3]]} &, a];
(* COMPRESSION: within each (kH, kU) group, c ep^k <= c epD^(k - kmin) ep^kmin for ep <= epD (k >= kmin); coefficients rounded UP.
   Valid for every ep in (0, epD]; it needs the global epD. *)
tpCompress[a_Association] := Module[{grp = GroupBy[Normal[a], {#[[1, 2]], #[[1, 3]]} &]},
   Association[Table[Module[{kmin = Min[g[[All, 1, 1]]]}, {kmin, g[[1, 1, 2]], g[[1, 1, 3]]} ->
       rndUpSig[Total[(#[[2]] upPow[epD, #[[1, 1]] - kmin]) & /@ g]]], {g, Values[grp]}]]];
(* evaluation at the region corner (all exponents >= 0 required): an exact rational UPPER bound *)
tpAtUp[a_Association, e_, h_, u_] := Module[{},
   If[! tpMonotone[a] && Length[a] > 0, Print["tpAtUp: not a monotone tri-poly: ", Short[a, 3]]; Abort[]];
   Total[KeyValueMap[#2 upPow[e, #1[[1]]] upPow[h, #1[[2]]] upPow[u, #1[[3]]] &, a]]];
tpAtLo[a_Association, e_, h_, u_] := Total[KeyValueMap[#2 loPow[e, #1[[1]]] loPow[h, #1[[2]]] loPow[u, #1[[3]]] &, a]];
(* the region corner (set by the scripts): rgE = epD, rgH = yhD, rgU = yuD *)
st[g_Association] := Module[{}, If[Length[g] > 0 && ! tpMonotone[g], Print["st: not monotone: ", Short[g, 3]]; Abort[]]; tpAtUp[g, rgE, rgH, rgU]];
(* Ups(g) = g/(1 - g) <= g/(1 - gStar), gStar := g(corner) *)
tpUps[g_Association] := Module[{gs = st[g]}, If[gs < 1, tpScale[g, rndUpSig[1/(1 - gs)]], Print["tpUps: gStar >= 1 (", sci[gs], ")"]; $Failed]];
(* |log(1 + z) - z| <= |z|^2/(2 (1 - |z|)) <= g^2/(2 (1 - gStar)) *)
tpLogQuad[g_Association] := Module[{gs = st[g]}, If[gs < 1, tpScale[tpMul[g, g], rndUpSig[1/(2 (1 - gs))]], Print["tpLogQuad: gStar >= 1"]; $Failed]];
(* DIVISION BY A SCALE: F <= G0 ep^4 + Gu yu pointwise when every term of F is assigned to yu (if kU >= 1) or to ep^4 (if kE >= 4, kU < 1);
   G0, Gu are tri-polys with non-negative exponents.  Returns {G0, Gu} or $Failed if a term fits neither. *)
tpSplitScale[a_Association] := Module[{g0 = <||>, gu = <||>, ok = True},
   KeyValueMap[Function[{k, c}, Which[k[[3]] >= 1 && k[[1]] >= 0, gu = tpAdd[gu, <|{k[[1]], k[[2]], k[[3]] - 1} -> c|>],
       k[[1]] >= 4, g0 = tpAdd[g0, <|{k[[1]] - 4, k[[2]], k[[3]]} -> c|>], True, ok = False]], a];
   If[ok, {g0, gu}, $Failed]];

(* ---------------- tri-poly -> function of (y, delta) for the data files ---------------- *)
(* ep = delta^(1/2), yh = delta^2/y, yu = delta^2 y *)
tpToYD[a_Association] := Function[Evaluate[{Global`y, Global`delta}], Evaluate[Total[KeyValueMap[#2 Global`delta^(#1[[1]]/2) (Global`delta^2/Global`y)^#1[[2]] (Global`delta^2 Global`y)^#1[[3]] &, a]]]];
tpShow[a_Association, n_ : 8] := (Normal[a] /. Rule[k_, c_] :> {k, N[c, 6]})[[1 ;; Min[n, Length[a]]]];
