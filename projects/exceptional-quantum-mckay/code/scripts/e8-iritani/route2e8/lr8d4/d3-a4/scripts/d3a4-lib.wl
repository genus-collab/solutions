(* d3a4-lib.wl -- agent d3-a4 (E8 large radius, stage 3, workflow lr8d4 = WF4, D3 at the A4 corner p7; 16 Oct 2026).  Shared definitions.
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerics only in d3a4-d.wls and the explore scripts (NUM, never a proof step).

   Inputs (read only, absolute paths under P = [PROJECT]):
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m   the exact E8 Levi forms S_i = s_i + R_i (agent lr), s = (a1, a2, w3, b4, b3, b2, b1, g)
     P/scripts/data/e8/e8-group-data.m           Cartan matrix, marks
     P/work/route2e8/lr8/a1/e8-corners.m         THE CORNER TABLE (05571af1...)
     P/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m   C1 file of record (compact, 120d2e87...): E_2(t), ell1_2, c_2
     P/work/route2e8/lr8c1/c1-a4/data/enc-p7.m   C1 p7 corner file (01ea2293...): the base radii of the C1 polydisc (consistency only)
   Conventions (LR8/a1 REPORT section 0, 2.2; LR8C1/c1-a4 REPORT section 0): project labelling; X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/120,
   marks = (2,4,6,5,4,3,2,3), d = (2,1,1,2,1,1,1,3); Q_k = e^{2 pi i marks_k/120} s^{2 d_k}, s = e^{-t/2}, delta = s^2 = e^{-t}.  Base unknowns
   (S_1, S_2, S_4, S_5, S_6, S_7, S_8) -> (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS);  S_3 -> W3 = w3;  Uu := 1/w3.
   Quintic arm in v = mu/b1: P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf, al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3, al4 = Q7^3 Q6^2 Q5 b4/b1^4,
   bf = M_p w3/b1^5, M_p = Q4 Q5^2 Q6^3 Q7^4 (|M_p| = s^22).  lambda := Lambda/kappa_p = M_p lambda_C, lambda_C = sigma_3 - w3 - R_3, T3 := M_p (sigma_3 - R_3),
   so M_p w3 = T3 - lambda and bf = -lambda (1 + x)/b1^5, x := -T3/lambda.  Offset o := L - 210, y := |lambda| = e^{o t}, yh := delta^4/y = e^{-(4 + o) t}.

   Majorant arithmetic (as LR8C1/c1-a4 and E7 lr7d4/d3-a3).  An s-poly is an Association n -> K (K >= 0 exact rational) standing for sum_n K s^n;
   P(s) <= epBound[P, m, s0] s^m for 0 < s <= s0 when every exponent is >= m (P(s)/s^m non-decreasing).  A b-poly is an Association {kS, kY} -> K
   standing for sum K s^kS yh^kY; with K >= 0 and kS, kY >= 0 it is non-decreasing in s and in yh (bMonotone). *)

$HistoryLength = 0;
dDir = Module[{f = If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine], $InputFileName]},
   StringReplace[StringReplace[DirectoryName[ExpandFileName[f]], "\\" -> "/"], RegularExpression["/+$"] -> ""]];
If[! Global`pkgFileExistsQ[dDir <> "/d3a4-lib.wl"], Print["FAIL  cannot locate the script folder (", dDir, ")"]; Exit[3]];
agentDir = StringReplace[dDir, RegularExpression["/scripts$"] -> ""];
projDir = Global`pkgVProj;
lrData = projDir <> "/work/route2e8/s0/lr/data";
gdFile = projDir <> "/scripts/data/e8/e8-group-data.m";
cornersFile = projDir <> "/work/route2e8/lr8/a1/e8-corners.m";
c1CompactFile = projDir <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m";
c1P7File = projDir <> "/work/route2e8/lr8c1/c1-a4/data/enc-p7.m";
leviFile[i_] := lrData <> "/e8-levi-" <> ToString[i] <> ".m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
pinned = <|"levi1" -> "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "levi2" -> "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "levi3" -> "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "levi4" -> "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "levi5" -> "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "levi6" -> "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "levi7" -> "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "levi8" -> "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea",
   "groupData" -> "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550", "corners" -> "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896",
   "c1Compact" -> "120d2e875323eeb9035d3cbdc3c3d5ba03edf321b32a76b819327764b1e82d62", "c1P7" -> "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"|>;
inputFiles = <|"levi1" -> leviFile[1], "levi2" -> leviFile[2], "levi3" -> leviFile[3], "levi4" -> leviFile[4], "levi5" -> leviFile[5], "levi6" -> leviFile[6],
   "levi7" -> leviFile[7], "levi8" -> leviFile[8], "groupData" -> gdFile, "corners" -> cornersFile, "c1Compact" -> c1CompactFile, "c1P7" -> c1P7File|>;

(* ---------- checks ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0d = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0d, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sci[x_] := Module[{y = N[Abs[x], 20]}, If[y == 0, "0", ToString[ScientificForm[y, 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0d, 0.1],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- group data, orbits (verbatim from LR8C1/c1-a4 c1a4-lib.wl, itself from lr-lib.wl orbitRoot) ---------- *)
gd8 = Global`pkgGet[gdFile];
Cart = "Cart" /. gd8;
fw = Inverse[Cart];
marksE8 = {2, 4, 6, 5, 4, 3, 2, 3};
dE8 = {2, 1, 1, 2, 1, 1, 1, 3};
QA = Array[Qv, 8];
Qbnd = Table[{Qv[k], 1, 2 dE8[[k]]}, {k, 8}];        (* |Q_k| = s^(2 d_k) along the path *)
orbitSizesE8 = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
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
orbM[i_] := orbM[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizesE8[[i]]] - orbitOf[i]];
orbEx[i_] := orbEx[i] = 2 (orbM[i] . dE8);

(* ---------- the Levi forms of agent lr (read only) ---------- *)
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[leviFile[i]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
grade0[f_] := Coefficient[f, gradeTag, 0];
sSym = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7, 8};
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};   (* positions 1..7: A1, A2, B4, B3, B2, B1, G *)
posB4 = 3; posB3 = 4; posB2 = 5; posB1 = 6;
RU[i_] := RU[i] = Expand[Expand[(leviS[i] - grade0[leviS[i]]) /. gradeTag -> 1] /. W3 -> 1/Uu];     (* R_i in (base, Uu, Q) *)
allVars = Join[baseSyms, {Uu}, QA];
MpP7 = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4;
lamStar = 256/3125;

(* ---------- s-polys (from c1a4-lib.wl) ---------- *)
epClean[a_Association] := Select[a, # =!= 0 &];
epAdd[a_Association, b_Association] := epClean[Merge[{a, b}, Total]];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   epClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
epMul[a_Association, b_Association, c__Association] := epMul[epMul[a, b], c];
epScale[a_Association, c_] := epClean[Map[c # &, a]];
epPow[a_Association, k_Integer?NonNegative] := If[k == 0, <|0 -> 1|>, Fold[epMul[#1, #2] &, a, ConstantArray[a, k - 1]]];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
(* outward rounding of exact rationals to 30 significant digits (upper bounds up, lower bounds down; exact Ceiling/Floor) *)
rUp[x_] := Which[x === 0 || x == 0, 0, ! (Element[x, Rationals] && x > 0), Print["rUp: not a non-negative rational: ", Short[x, 2]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 30]]]}, Ceiling[x 10^(29 - e)]/10^(29 - e)]];
rDn[x_] := Which[! (Element[x, Rationals] && x > 0), Print["rDn: not a positive rational: ", Short[x, 2]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 30]]]}, Floor[x 10^(29 - e)]/10^(29 - e)]];
epRound[a_Association] := epClean[Map[rUp, a]];
epCompress[a_Association, nK_, e0_] := Module[{lo = KeySelect[a, # <= nK &], hi = KeySelect[a, # > nK &]},
   If[Length[hi] == 0, lo, epAdd[lo, <|nK + 1 -> rUp[Total[KeyValueMap[#2 e0^(#1 - nK - 1) &, hi]]]|>]]];
epBinomDev[u_Association, k_Integer?Positive] := Fold[epAdd, <||>, Table[epScale[epPow[u, j], Binomial[k, j]], {j, 1, k}]];
(* a one-monomial bound K s^m >= P(s) on (0, s0], m = min exponent *)
epMono[a_Association, s0_] := If[Length[a] == 0, <||>, <|epMin[a] -> rUp[epBound[a, epMin[a], s0]]|>];
majRules[cr_List, bnd_List] := If[cr === {}, <||>, epClean[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]]];
skelOf[cr_List] := If[cr === {}, <||>, Map[epClean[Merge[#, Total]] &, GroupBy[cr, (#[[1, 1 ;; 8]]) & -> (((#[[1, 9 ;; 16]] . (2 dE8)) -> Abs[#[[2]]]) &)]]];
(* the same sum as c1a4-lib's Fold of epAdd, collected by ONE Merge (faster; identical result: checked against majRules in d3a4-b B1) *)
majSkel[sk_Association, Kb_List, nU_] := epClean[Merge[Flatten[KeyValueMap[Function[{sub, ep}, With[{f = Times @@ (Kb^sub), sh = nU sub[[8]]},
       KeyValueMap[(#1 + sh) -> f #2 &, ep]]], sk]], Total]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient"]; Abort[]];
   majRules[cr, bnd]];
tallyToEp[l_List] := If[l === {}, <||>, Association[Rule @@@ Tally[l]]];
sigDevMajRaw[i_] := sigDevMajRaw[i] = tallyToEp[Select[orbEx[i], # > 0 &]];        (* |sigma_i - 1| <= sum over weights w != omega_i of s^(2 (omega_i - w).d) *)

(* ---------- b-polys in (s, yh) (from E7 d3a3-lib.wl) ---------- *)
bClean[a_Association] := Select[a, # =!= 0 &];
bAdd[a_Association, b_Association] := bClean[Merge[{a, b}, Total]];
bAdd[a_Association, b_Association, c__Association] := bAdd[bAdd[a, b], c];
bMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   bClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
bScale[a_Association, c_] := bClean[Map[c # &, a]];
bConst[c_] := If[c === 0, <||>, <|{0, 0} -> c|>];
bMono[c_, kS_, kY_] := <|{kS, kY} -> c|>;
bFromS[s_Association] := KeyMap[{#, 0} &, s];
bCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Flatten[Keys[a]], Element[#, Rationals] &];
bMonotone[a_Association] := bCheck[a] && (Length[a] == 0 || (Min[Keys[a][[All, 1]]] >= 0 && Min[Keys[a][[All, 2]]] >= 0));
bExpr[a_Association, s_, yh_] := Total[KeyValueMap[#2 s^#1[[1]] yh^#1[[2]] &, a]];

(* ---------- certified rational powers, roots, exponentials, cosines ---------- *)
upPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Ceiling[N[x^r, 60] 10^40 + 1]/10^40;
    If[! (z > 0 && z^q >= x^p), Print["upPow: certificate failed"]; Abort[]]; z]];
loPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Floor[N[x^r, 60] 10^40 - 1]/10^40;
    If[! (z >= 0 && z^q <= x^p), Print["loPow: certificate failed"]; Abort[]]; z]];
bAtUp[a_Association, e_, yv_] := Total[KeyValueMap[#2 upPow[e, #1[[1]]] upPow[yv, #1[[2]]] &, a]];
(* e^u for rational 0 <= u <= 1/2: lower = partial sum, upper = partial sum + 2 u^(k+1)/(k+1)!; range reduction by squaring *)
expSeriesLo[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}];
expSeriesHi[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}] + 2 u^(k + 1)/(k + 1)!;
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 30},
   If[x == 0, Return[{1, 1}]];
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]^(2^m); hi = expSeriesHi[ax/2^m, kk]^(2^m);
   {lo, hi} = {rDn[lo], rUp[hi]};
   If[x >= 0, {lo, hi}, {rDn[1/hi], rUp[1/lo]}]];
expLo[x_] := expBounds[x][[1]]; expHi[x_] := expBounds[x][[2]];
(* cos y for rational |y| <= 4: alternating Taylor series, remainder <= |y|^(2k+2)/(2k+2)! (for 2k+2 > |y|) *)
cosBounds[y_] := Module[{ay = Abs[y], k = 30, s, r},
   If[ay == 0, Return[{1, 1}]];
   If[ay > 4, Print["cosBounds: |y| > 4"]; Abort[]];
   s = Sum[(-1)^j ay^(2 j)/(2 j)!, {j, 0, k}]; r = ay^(2 k + 2)/(2 k + 2)!;
   {rDn[s - r + 10] - 10, rUp[s + r + 10] - 10}];       (* shift by 10 so that rUp/rDn act on positive numbers *)
(* rational lower/upper bounds of sqrt(x), x >= 0 rational *)
sqrtLo[x_] := If[x <= 0, 0, Module[{z = Floor[N[Sqrt[x], 50] 10^35 - 1]/10^35}, If[! (z >= 0 && z^2 <= x), Print["sqrtLo failed"]; Abort[]]; z]];
sqrtHi[x_] := If[x <= 0, 0, Module[{z = Ceiling[N[Sqrt[x], 50] 10^35 + 1]/10^35}, If[! (z^2 >= x), Print["sqrtHi failed"]; Abort[]]; z]];
(* Upsilon(x) = x/(1 - x) and -log(1 - x) <= x/(1 - x) for 0 <= x < 1 *)
Ups[x_] := x/(1 - x);

(* ---------- the A4 model at p7: f0(v) = v^5 - v^4, m_lam(v) = f0(v) + lam, critical point 4/5, critical value lam* = 256/3125 ---------- *)
f0[v_] := v^5 - v^4;
mModel[v_, lam_] := v^5 - v^4 + lam;
hDev[d_] := (32/25) d^2 + (16/5) d^3 + 3 d^4 + d^5;            (* f0(4/5 + d) + 256/3125 = hDev(d) *)
gHi[r_] := (32/25) r^2 + (16/5) r^3 + 3 r^4 + r^5;               (* |hDev(d)| <= gHi(|d|) *)
mCub[v_] := v^3 + (3/5) v^2 + (8/25) v + 16/125;                  (* m_{lam*}(v) = (v - 4/5)^2 mCub(v) *)
wModel[u_] := (u - 1)/(5 u - 4);                                    (* dlog u/dlog lam on the model curve *)

(* min of |g(v)|^2 over a circle |v - c| = R (c, R rational; g a polynomial with rational coefficients), at the 4n exact rational points
   v = c + R (1 - u^2 + 2 i u)/(1 + u^2), u = k/n in [-1, 1], and their reflections v = c - R (...): every point of the circle is within arc
   length R/n... (the angle 2 arctan u has derivative <= 2, step 1/n) -- at most R/n from a sample.  Returns {min |g|^2 at the samples, R/n}. *)
circleSamples[c_, R_, n_] := Module[{pts = Table[R (1 - u^2 + 2 I u)/(1 + u^2), {u, Range[-n, n]/n}]}, Join[c + pts, c - pts]];
minAbs2OnCircle[g_, c_, R_, n_] := Module[{vals = (ComplexExpand[Abs[g[#]]^2]) & /@ circleSamples[c, R, n]}, {Min[vals], R/n}];
