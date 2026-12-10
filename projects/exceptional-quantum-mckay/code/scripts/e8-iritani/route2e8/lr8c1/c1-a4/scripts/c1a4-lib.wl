(* c1a4-lib.wl -- agent c1-a4 (E8 large radius, stage C1, workflow lr8c1, 15 Oct 2026): the A4 corner p7 (label 2, collision f1 = f2 on the
   quintic arm {4,5,6,7}, level 210, model v^5 - v^4 + lambda = 0, lambda* = 256/3125, c = -(5/4) Q7, g = 2).  Shared definitions.
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerics live only in c1a4-c.wls (sanity, not part of the proof).

   Inputs (read only, absolute paths under P = [PROJECT]):
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m   the exact E8 Levi forms S_i = s_i + R_i (agent lr), s = (a1, a2, w3, b4, b3, b2, b1, g)
     P/scripts/data/e8/e8-group-data.m           Cartan matrix, marks
     P/work/route2e8/lr8/a1/e8-corners.m         THE CORNER TABLE (05571af1...)
   Conventions (LR8/a1 REPORT section 2.2; LR REPORT section 0): project labelling (chain 1-2-3-4-5-6-7, node 8 on 3; arms {2,1}, {4,5,6,7}, {8});
   weights in root coordinates; X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3), d = (2,1,1,2,1,1,1,3);
   Q_k = e^{-<alpha_k, X>} = e^{2 pi i marks_k/120} s^{2 d_k}, s = e^{-t/2}.  Base unknowns (S_1, S_2, S_4, S_5, S_6, S_7, S_8) ->
   (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS);  S_3 -> W3 = w3;  Uu := 1/w3.
   Quintic arm in v = mu/b1: P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf, al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3, al4 = Q7^3 Q6^2 Q5 b4/b1^4,
   bf = M_p w3/b1^5, M_p = Q4 Q5^2 Q6^3 Q7^4 (|M_p| = s^22).  At p7: nu := (1/w3)/M_p, so bf = 1/(nu b1^5); lambda = Lambda/kappa_p = M_p lambda_C,
   lambda_C = sigma_3 - w3 - R_3; T3 := M_p (sigma_3 - R_3); lambda = T3 - 1/nu.

   Majorant arithmetic (as E6's asym-lib.wl and E7's c1a3-lib.wl).  An "s-poly" is an Association n -> K (K >= 0 exact rational) standing for
   sum_n K s^n.  A bound |X| <= P (P an s-poly) is claimed for EVERY s in (0, s0].  Since all K >= 0, P(s)/s^m (m <= min n) is non-decreasing in s:
     P(s) <= sBound[P, m] s^m,  sBound[P, m] := sum_n K_n s0^(n - m),   for all 0 < s <= s0.
   epCompress keeps the exponents <= N and replaces the rest by one term (sum_{n > N} K_n s0^(n-N-1)) s^(N+1): a valid majorant on (0, s0].
   Graded Taylor models (GTM): {P, R}: P an exact polynomial in graded symbols (every monomial of order <= nmax; the order of a monomial is the
   s-exponent of its bound), R an s-poly bounding the discarded part.  Products keep the monomials of order <= nmax exactly and move the rest
   (with its majorant) into R; so the low-order part is EXACT and cancellations in it are exact. *)

$HistoryLength = 0;
c1Dir = Module[{f = If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine], $InputFileName]},
   StringReplace[StringReplace[DirectoryName[ExpandFileName[f]], "\\" -> "/"], RegularExpression["/+$"] -> ""]];
If[! Global`pkgFileExistsQ[c1Dir <> "/c1a4-lib.wl"], Print["FAIL  cannot locate the script folder (", c1Dir, ")"]; Exit[3]];
agentDir = StringReplace[c1Dir, RegularExpression["/scripts$"] -> ""];
projDir = Global`pkgVProj;
lrData = projDir <> "/work/route2e8/s0/lr/data";
gdFile = projDir <> "/scripts/data/e8/e8-group-data.m";
cornersFile = projDir <> "/work/route2e8/lr8/a1/e8-corners.m";
leviFile[i_] := lrData <> "/e8-levi-" <> ToString[i] <> ".m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------- checks ---------- *)
aPass = 0; aFail = 0; aCtrl = 0; aCtrlSeen = 0;
achk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, aPass++, aFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
actrl[l_, detected_] := Module[{ok = TrueQ[detected]}, aCtrl++; If[ok, aCtrlSeen++; aPass++, aFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
aT0 = AbsoluteTime[];
atm[] := "   [" <> ToString[Round[AbsoluteTime[] - aT0, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
asec[s_] := (Print[""]; Print["=== ", s, atm[]]);
sci[x_] := Module[{y = N[Abs[x], 20]}, If[y == 0, "0", ToString[ScientificForm[y, 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]]];
aSummaryExit[] := (asec["SUMMARY"];
   Print["  checks: ", aPass, " passed, ", aFail, " failed;  controls: ", aCtrlSeen, " of ", aCtrl, " detected;  run time ", Round[AbsoluteTime[] - aT0, 0.1],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[aFail == 0 && aCtrlSeen == aCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- group data ---------- *)
gd8 = Global`pkgGet[gdFile];
Cart = "Cart" /. gd8; marksGD = "marks" /. gd8;
fw = Inverse[Cart];                                   (* rows: the fundamental weights in root coordinates *)
marksE8 = {2, 4, 6, 5, 4, 3, 2, 3};
dE8 = {2, 1, 1, 2, 1, 1, 1, 3};
QA = Array[Qv, 8];
Qbnd = Table[{Qv[k], 1, 2 dE8[[k]]}, {k, 8}];        (* |Q_k| = s^(2 d_k) along the path *)
orbitSizesE8 = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};

(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed); verbatim from lr-lib.wl / lr8 a1-lib.wl orbitRoot *)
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
(* M-matrix of orbit i: rows omega_i - w (root coordinates, non-negative integers); sigma_i = sum_rows Q^row; |Q^row| = s^(2 row.d) *)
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

(* ---------- the corner p7 (LR8/a1 e8-corners.m row "p7"; re-checked in c1a4-a A5 and c1a4-b B7) ---------- *)
MpP7 = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4;
MpExpP7 = {0, 0, 0, 1, 2, 3, 4, 0};
varpiP7 = {10, 20, 30, 25, 20, 15, 10, 15};
lamStarP7 = 256/3125;
logLamStarCanP7 = -Log[3125/256];
cP7 = -(5/4) Qv[7];
gP7 = 2;
levelP7 = 210; phaseOverPiP7 = -119/12;
remLeadP7 = -(5/4) Qv[6] Qv[7] + (5/128) Qv[7]^2;

(* ---------- the quintic arm ---------- *)
al2E[B1_, B2_] := Qv[7] B2/B1^2;
al3E[B1_, B3_] := Qv[7]^2 Qv[6] B3/B1^3;
al4E[B1_, B4_] := Qv[7]^3 Qv[6]^2 Qv[5] B4/B1^4;
PqE[v_, a_, b_, c_, f_] := v^5 - v^4 + a v^3 - b v^2 + c v - f;
(* the p7 wall map in the arm: F_v (P'(v) = 0 solved for 5v - 4) and bfv (P(v) = 0 <=> bf = bfv(v)) *)
FvE[v_, B1_, B2_, B3_, B4_] := 4/5 - (3 al2E[B1, B2] v^2 - 2 al3E[B1, B3] v + al4E[B1, B4])/(5 v^3);
bfvE[v_, B1_, B2_, B3_, B4_] := v^5 - v^4 + al2E[B1, B2] v^3 - al3E[B1, B3] v^2 + al4E[B1, B4] v;
(* X := B1^5 bfv(v) as a POLYNOMIAL in (v, B1..B4, Q); F_nu = 1/X *)
hXE[v_, B1_, B2_, B3_, B4_] := B1^5 (v^5 - v^4) + Qv[7] B2 B1^3 v^3 - Qv[7]^2 Qv[6] B3 B1^2 v^2 + Qv[7]^3 Qv[6]^2 Qv[5] B4 B1 v;
(* F_v - 4/5 as a POLYNOMIAL in (Q, b2, b3, b4, ib = 1/B1, iv = 1/v) *)
FvT = -(3/5) Qv[7] b2s ibs^2 ivs + (2/5) Qv[7]^2 Qv[6] b3s ibs^3 ivs^2 - (1/5) Qv[7]^3 Qv[6]^2 Qv[5] b4s ibs^4 ivs^3;
(* f0(4/5 + d) + 256/3125, f0(v) = v^5 - v^4: no constant or linear term *)
f0dev[d_] := (32/25) d^2 + (16/5) d^3 + 3 d^4 + d^5;
(* the explicit second-order point for the value step *)
wP7 = 4/5 - (3/4) Qv[7];
(* the low-order part of (1 + c)(rho - 1) used in the value step, for given lambda* and c (controls use wrong ones):
   (1 + c)(rho - 1) = lambda/lambda* - 1 - c, lambda = T3 - X(vs), X(vs) = X(w) - sum_{k=2..5} X^(k)(vs)/k! (w - vs)^k, since X'(vs) = 0
   at the fixed point (vs = its v-component) *)
numLow[lamS_, cc_] := Expand[-hXE[wP7, bS[1], bS[2], bS[3], bS[4]]/lamS - 1 - cc];

(* ---------- s-polys ---------- *)
(* zero coefficients are dropped everywhere, so that epMin never reports the exponent of a vanishing term *)
epClean[a_Association] := Select[a, # =!= 0 &];
epAdd[a_Association, b_Association] := epClean[Merge[{a, b}, Total]];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   epClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
epScale[a_Association, c_] := epClean[Map[c # &, a]];
epPow[a_Association, k_Integer?NonNegative] := If[k == 0, <|0 -> 1|>, Fold[epMul[#1, #2] &, a, ConstantArray[a, k - 1]]];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
(* OUTWARD ROUNDING of exact rationals to 30 significant digits (power-of-10 denominators): rUp[x] >= x > 0 (upper bounds), 0 < rDn[x] <= x (lower
   bounds).  A float is used only to choose the decimal exponent; the rounding itself is an exact Ceiling/Floor, so the direction is guaranteed. *)
rUp[x_] := Which[x === 0 || x == 0, 0, ! (Element[x, Rationals] && x > 0), Print["rUp: not a non-negative rational: ", Short[x, 2]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 30]]]}, Ceiling[x 10^(29 - e)]/10^(29 - e)]];
rDn[x_] := Which[! (Element[x, Rationals] && x > 0), Print["rDn: not a positive rational: ", Short[x, 2]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 30]]]}, Floor[x 10^(29 - e)]/10^(29 - e)]];
epRound[a_Association] := epClean[Map[rUp, a]];        (* every coefficient rounded UP: still a majorant *)
epCompress[a_Association, nK_, e0_] := Module[{lo = KeySelect[a, # <= nK &], hi = KeySelect[a, # > nK &]},
   If[Length[hi] == 0, lo, epAdd[lo, <|nK + 1 -> rUp[Total[KeyValueMap[#2 e0^(#1 - nK - 1) &, hi]]]|>]]];
(* (1 + u)^k - 1 for an s-poly u (|u| <= u): majorant of |x^k - 1| when |x - 1| <= u *)
epBinomDev[u_Association, k_Integer?Positive] := Fold[epAdd, <||>, Table[epScale[epPow[u, j], Binomial[k, j]], {j, 1, k}]];

(* ---------- majorants of polynomials in bounded symbols ---------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K s^n.  Returns the s-poly sum |c| prod K^e s^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, epClean[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]]];
(* the same majorant, regrouped (exact, equal to majRules): for rules over allVars = (7 base, Uu, 8 Q) with the Q's bounded by (1, 2 d_k), group the
   monomials by their (base, Uu) exponent vector; skel = sub -> s-poly sum |c| s^(Q-order); then the majorant for bounds Kb (8 constants: base, Uu)
   and Uu-order nU is sum_sub prod Kb^sub s^(nU sub_8) skel[sub]. *)
skelOf[cr_List] := If[cr === {}, <||>, Map[epClean[Merge[#, Total]] &, GroupBy[cr, (#[[1, 1 ;; 8]]) & -> (((#[[1, 9 ;; 16]] . (2 dE8)) -> Abs[#[[2]]]) &)]]];
majSkel[sk_Association, Kb_List, nU_] := Fold[epAdd, <||>, KeyValueMap[Function[{sub, ep}, epScale[KeyMap[# + nU sub[[8]] &, ep], Times @@ (Kb^sub)]], sk]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   majRules[cr, bnd]];

(* ---------- graded Taylor models ---------- *)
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
gtmScal[{p_, r_}, c_] := {Expand[c p], epScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{s = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {s[[1]], epAdd[s[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];

(* ---------- a rational upper bound of e^{-t0/2} (E7 c1a3-lib epZero) ---------- *)
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/s0 (all terms positive,
   so e^{t0/2} > the partial sum > 1/s0).  The rounding (to 10^-6, upwards plus 10^-6) uses a float only to PROPOSE s0; the certificate is exact. *)
epZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["epZero: certificate failed"]; Abort[]];
   e0];

(* ---------- the orbit sums sigma_i (exact): low parts and majorants ---------- *)
(* |sigma_i - 1| <= sigDevMaj[i] (s-poly: the number of weights w != omega_i at each exponent 2 (omega_i - w).d), compressed above nK;
   sigma_i = sigLow[i, n] + (the rest), |rest| <= sigHighMaj[i, n, ..]. *)
tallyToEp[l_List] := If[l === {}, <||>, Association[Rule @@@ Tally[l]]];
sigDevMajRaw[i_] := sigDevMajRaw[i] = tallyToEp[Select[orbEx[i], # > 0 &]];
sigLow[i_, n_] := Module[{sel = Pick[orbM[i], Thread[orbEx[i] <= n]]}, Total[(Times @@ (QA^#)) & /@ sel]];
sigHighMajRaw[i_, n_] := tallyToEp[Select[orbEx[i], # > n &]];
