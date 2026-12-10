(* c8n-lib.wl -- E8 large radius, stage C1 (workflow lr8c1), agent c1-node, 15 Oct 2026.
   Shared definitions for the CERTIFIED enclosures of the two node corners C- (label 6) and C+ (label 1) of E8: the E8 analogue of
   Steps 2-4 of the proof of lem:E6Iencl (sec16-09-combinatorics.tex), adapted from the E7 agent c1-node (P/work/route2e7/lr7c1/c1-node,
   c1n-lib.wl b4ae1b70...) and E6's asym-lib.wl.
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerical evaluation lives only in c8n-c.wls (sanity, not part of the proof).

   Inputs (read only, absolute paths under the project P):
     P/scripts/data/e8/e8-group-data.m                    Cart, marks
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m            the E8 Levi form S_i (agent lr); R_i := S_i - (grade-0 part) at gradeTag = 1
     P/work/route2e8/lr8/a1/e8-corners.m                  the corner table (05571af1...)
   The Weyl orbits W(omega_i) are generated here by orbitRoot, copied verbatim from LR8/a1's a1-lib.wl (itself verbatim from lr-lib.wl);
   their sizes are checked against |W(E8)|/|W_i| (c8n-a A0).

   Notation (LR8/a1 conventions).  Project labelling of E8: chain 1-2-3-4-5-6-7, node 8 on 3; trivalent node 3; arms {2,1} (cubic),
   {4,5,6,7} (quintic), {8} (quadratic), listed from the node outwards.  ep = s = e^{-t/2}.  Along X(t) = xi + t d,
   <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3), d = dd = (2,1,1,2,1,1,1,3):
   Q_k = e^{-x_k} = e^{pi i marks_k/60} ep^(2 dd_k), so |Q_k| = ep^(2 dd_k); r = e^{-x_3/2} = e^{i pi/20} ep, r^2 = Q_3.
   Base unknowns (s_1, s_2, s_4, s_5, s_6, s_7, s_8) = (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS)
   <- S-index (1, 2, 4, 5, 6, 7, 8).  W3 = w_3.

   Majorant arithmetic (as c1n-lib.wl / asym-lib.wl).  An "ep-poly" is an Association n -> K (K >= 0 exact rational, n an integer)
   standing for sum_n K ep^n.  A bound "|X| <= P" is claimed for EVERY ep in (0, ep0].  Since all K >= 0, P(ep)/ep^m (m <= min n) is
   non-decreasing in ep, so P(ep) <= epBound[P, m] ep^m with epBound[P, m] := sum_n K_n ep0^(n - m), for all 0 < ep <= ep0.
   Graded Taylor models (GTM) {P, R}: P an exact polynomial in graded symbols (every monomial of order <= nmax; order = the ep-exponent
   of its bound), R an ep-poly bounding the discarded part.  Products keep the monomials of order <= nmax and move the rest (with its
   majorant) into R.  The low-order part is therefore EXACT, and cancellations in it are exact. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lrData = projDir <> "/work/route2e8/s0/lr/data";
lr8a1 = projDir <> "/work/route2e8/lr8/a1";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[NumberForm[N[x/10^e, 20], {5, 3}]] <> "e" <> ToString[e]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- group data ---------------- *)
gd8 = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
Cart8 = "Cart" /. gd8; marks8 = "marks" /. gd8;
dd8 = {2, 1, 1, 2, 1, 1, 1, 3};
fw8 = Inverse[Cart8];                                     (* rows = root coordinates of omega_1..omega_8 *)
QQ = Array[Qv, 8];

(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed): VERBATIM from LR8/a1's a1-lib.wl orbitRoot (Cart -> Cart8, fw -> fw8) *)
orbitRoot[i_] := Module[{cart = Cart8, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fw8;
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
   Developer`ToPackedArray[lamAll . fw8]];
orbitSizes8 = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
orbitOf[i_] := orbitOf[i] = orbitRoot[i];

(* sigma_i = S_i(Q, 1) = sum over omega in W(omega_i) of Q^(omega_i - omega).  Distinct weights give distinct Q-monomials, each with
   coefficient 1.  sigExp[i] = the exponent vectors m = omega_i - omega (non-negative integers); sigOrd[i] = their ep-orders 2 m . dd. *)
sigExp[i_] := sigExp[i] = Developer`ToPackedArray[ConstantArray[fw8[[i]], orbitSizes8[[i]]] - orbitOf[i]];
sigOrd[i_] := sigOrd[i] = sigExp[i] . (2 dd8);
(* the ep-poly majorant of sigma_i - 1 (all weights but omega_i): a tally, exact non-negative integers *)
sigDevEp[i_] := sigDevEp[i] = Module[{o = DeleteCases[sigOrd[i], 0]}, Association[Map[#[[1]] -> #[[2]] &, Tally[o]]]];
(* the exact part of sigma_i of ep-order <= nmax (as a polynomial in Qv) and the ep-poly of the rest *)
sigLow[i_, nmax_] := sigLow[i, nmax] = Total[(Times @@ (QQ^#)) & /@ Pick[sigExp[i], UnitStep[nmax - sigOrd[i]], 1]];
sigHighEp[i_, nmax_] := sigHighEp[i, nmax] = KeySelect[Association[Map[#[[1]] -> #[[2]] &, Tally[sigOrd[i]]]], # > nmax &];

(* ---------------- the Levi form (agent lr) ---------------- *)
leviDat[i_] := leviDat[i] = Module[{d = Global`pkgGet[lrData <> "/e8-levi-" <> ToString[i] <> ".m"]}, If[d["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; d];
leviS[i_] := leviDat[i]["S"];
leviS0[i_] := Coefficient[leviS[i], gradeTag, 0];                         (* the grade-0 part: s_i *)
leviR[i_] := leviR[i] = Expand[(leviS[i] - leviS0[i]) /. gradeTag -> 1];  (* R_i *)
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7, 8};                                         (* S-index of each base unknown *)
baseNames = {"a1", "a2", "b4", "b3", "b2", "b1", "g"};
RW[i_] := RW[i] = Expand[leviR[i] /. W3 -> 1/wv];                         (* polynomials in wv = 1/w3 *)
RWvars = Join[baseSyms, {wv}, QQ];                                        (* exponent positions: 1..7 base, 8 wv, 9..16 Q1..Q8 (Q3 at 11) *)
posWv = 8; posQ3 = 11;
crOf[i_] := crOf[i] = CoefficientRules[RW[i], RWvars];
(* ep-order of a monomial (exponent vector e of RWvars) under |Q_k| = ep^(2 dd_k), |1/w3| ~ ep^-1, base symbols of order 0 *)
monoOrd[e_] := e[[9 ;; 16]] . (2 dd8) - e[[posWv]];

(* ---------------- ep-polys ---------------- *)
epClean[a_Association] := Select[a, # =!= 0 &];
epAdd[a_Association, b_Association] := epClean[Merge[{a, b}, Total]];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   epClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
epScale[a_Association, c_] := epClean[Map[c # &, a]];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
epOfRad[{K_, n_}] := <|n -> K|>;
epPoly[a_Association, x_] := Total[KeyValueMap[#2 x^#1 &, a]];
(* lump all exponents above nCap into ep^nCap (valid on (0, ep0] by monotonicity: K ep^n <= K ep0^(n - nCap) ep^nCap): keeps rationals small *)
epCap[a_Association, nCap_, e0_] := epClean[Merge[{KeySelect[a, # <= nCap &], <|nCap -> Total[KeyValueMap[#2 e0^(#1 - nCap) &, KeySelect[a, # > nCap &]]]|>}, Total]];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K ep^n.  Returns the ep-poly sum |c| prod K^e ep^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, epClean[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   majRules[cr, bnd]];

(* ---------------- graded Taylor models ---------------- *)
gtmSplit[p_, gs_List, nmax_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr, lo, hi},
   If[e === 0, Return[{0, <||>}]];
   If[! PolynomialQ[e, vars], Print["gtmSplit: NOT a polynomial in the graded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["gtmSplit: non-rational coefficient"]; Abort[]];
   lo = Select[cr, #[[1]] . gs[[All, 3]] <= nmax &]; hi = Select[cr, #[[1]] . gs[[All, 3]] > nmax &];
   {If[lo === {}, 0, FromCoefficientRules[lo, vars]], majRules[hi, gs]}];
gtm[p_, gs_, nmax_] := gtmSplit[p, gs, nmax];
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], epAdd[r1, r2]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_] := {Expand[c p], epScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{sp = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {sp[[1]], epAdd[sp[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];

(* ---------------- rational upper bounds for e^{-t0/2} ---------------- *)
(* ep0 rational with e^{-t0/2} < ep0, certified by a partial sum of the exponential series (all terms positive):
   sum_{k<=60} (t0/2)^k/k! < e^{t0/2}, so  sum > 1/ep0  implies  e^{-t0/2} < ep0. *)
epZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["epZero: certificate failed"]; Abort[]];
   e0];
epZeroCert[t0_, e0_] := Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/e0;

(* ---------------- the corner table (LR8/a1) ---------------- *)
corn8 = Global`pkgGet[lr8a1 <> "/e8-corners.m"];
cornC = corn8["corners"];

(* ---------------- the node wall maps (Step 2) ---------------- *)
(* w3 = r om;  y4 := w3/w4 *)
Phi2[a1_, a2_, w2_, w3_] := a2 - Qv[2] w3 a1/w2 + Qv[1] Qv[2]^2 w3^2/w2^2;
Phi4[b4_, b3_, b2_, b1_, w4_, w3_] := Module[{y = w3/w4},
   b4 - Qv[4] b3 y + Qv[4]^2 Qv[5] b2 y^2 - Qv[4]^3 Qv[5]^2 Qv[6] b1 y^3 + Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] y^4];
Phi8[g_, w8_, w3_] := g - Qv[8] w3/w8;
cubicE[mu_] := mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3;
quintF[mu_] := mu^5 - bS[1] mu^4 + Qv[7] bS[2] mu^3 - Qv[7]^2 Qv[6] bS[3] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mu - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W3;
quadG[mu_] := mu^2 - gS mu + Qv[8] W3;
