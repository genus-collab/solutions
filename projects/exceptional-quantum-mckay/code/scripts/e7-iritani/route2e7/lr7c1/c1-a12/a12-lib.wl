(* a12-lib.wl -- agent c1-a12 (E7 large radius, stage C1, workflow 2), 7 Oct 2026.
   Shared definitions for the certified enclosures of the critical values at the corners
     E2&E1 (label 3, A1 on the cubic arm {2,1}),  p1 (label 2, A2 on the cubic arm),  p7 (label 2'', A1 on the quadratic arm {7}),
   the E7 analogue of Steps 2-4 of the proof of lem:E6Iencl (E6 model: work/route2/lr4/asym/asym-lib.wl, asym-a.wls, asym-b.wls).
   EVERYTHING HERE IS EXACT (symbolic, or exact rational arithmetic).  Numerical evaluation occurs only in a12-c.wls (sanity, not proof).

   Inputs (read only):
     PROJECT/scripts/data/e7/e7-group-data.m   Cartan matrix, marks
     PROJECT/scripts/data/e7/e7-orbits.m       the W-orbits of the seven fundamental weights (root coordinates)
     LR7/a1/data/e7-levi.m                     the Levi form S_i = s_i + R_i (exact; machine-verified in LR7/a1, e7lr-levi.wls)
     LR7/a1/e7-corners.m                       the corner table (varpi_p, levels, phases, lambda*, canonical logs, c_p, g_p, labels)

   Notation (LR7/a1 REPORT (a), (b)).  Base unknowns u = (a1, a2, b3, b2, b1, g) = (aS[1], aS[2], bS[3], bS[2], bS[1], gS), which are the
   grade-0 parts s_i of S_i for i = 1, 2, 4, 5, 6, 7 (baseIdx); s_3 = w3 = W3.  Ww := 1/w3.  sigma_i := S_i(Q, w = 1) = the orbit sum
   sum_{omega in W omega_i} Q^{omega_i - omega}.  The fibre over Lambda: u_j = sigma_{i_j} - R_{i_j}(u, Ww) (the base system) and
   lambda_C := Lambda e^{-<omega_3, X>} = sigma_3 - w3 - R_3(u, Ww).

   Majorant arithmetic (as asym-lib.wl).  s = e^{-t/2}; along the path |Q_k| = s^(2 dd_k) EXACTLY, dd = (1,1,1,2,3,4,5).
   An "ep-poly" is an Association n -> K (n integer, K >= 0 exact rational) standing for the function sum_n K s^n.  A bound |X| <= P
   (P an ep-poly) is claimed for EVERY s in (0, s0].  Since all K >= 0, P(s)/s^m (m <= min n) is non-decreasing in s, so
     P(s) <= epBound[P, m, s0] s^m,   epBound[P, m, s0] := sum_n K_n s0^(n - m),   for all 0 < s <= s0.
   epCap moves the terms of order > nc to order nc (K s^n <= K s0^(n - nc) s^nc for s <= s0); the result still majorises on (0, s0].
   Graded Taylor models (GTM) {P, R}: P an exact polynomial in graded symbols gs = {{symbol, K, n}, ..} (|symbol| <= K s^n on (0, s0]),
   keeping every monomial of order <= nmax (order = sum of exponent x n), R an ep-poly bounding everything discarded.  Products keep
   only the monomials of order <= nmax and move the rest, with its majorant, into R.  The low-order part is EXACT: cancellations in it
   are identities of polynomials in independent symbols, hence hold for the actual values. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data, Levi form, orbit sums ---------------- *)
gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
CartE = "Cart" /. gdE7;
marksE = "marks" /. gdE7;
fwE = Inverse[CartE];                                  (* rows: the fundamental weights in root coordinates *)
orbsE = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
ddE = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];
levE = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
RR = Expand[levE["R"] /. gradeTag -> 1];               (* R_1 .. R_7 *)
sGrade0 = levE["s"];                                   (* {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS} *)
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7};
baseNames = {"a1", "a2", "b3", "b2", "b1", "g"};
RW = Expand[RR /. W3 -> 1/Ww];                         (* R_i as polynomials in Ww = 1/w3 *)
sigE = Table[Total[(Times @@ (QQ^(fwE[[i]] - #))) & /@ orbsE[[i]]], {i, 7}];
Qbnd = Table[{Qv[k], 1, 2 ddE[[k]]}, {k, 7}];        (* |Q_k| = s^(2 dd_k) *)

(* ---------------- corner table (LR7/a1/e7-corners.m) ---------------- *)
cornersE7 = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"];
cornerRow[nm_] := cornersE7["corners"][nm];

(* ---------------- ep-polys ---------------- *)
epAdd[a_Association, b_Association] := DeleteCases[Merge[{a, b}, Total], 0];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]];
epPow[a_Association, k_Integer?NonNegative] := If[k == 0, <|0 -> 1|>, Fold[epMul[#1, #2] &, a, ConstantArray[a, k - 1]]];
epScale[a_Association, c_] := DeleteCases[Map[c # &, a], 0];
epMono[K_, n_] := If[K == 0, <||>, <|n -> K|>];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCap[a_Association, nc_, e0_] := Module[{lo = KeySelect[a, # <= nc &], hi = KeySelect[a, # > nc &]},
   If[Length[hi] == 0, lo, epAdd[lo, <|nc -> Total[KeyValueMap[#2 e0^(#1 - nc) &, hi]]|>]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
epToPoly[a_Association, var_] := Total[KeyValueMap[#2 var^#1 &, a]];
(* round a positive rational UP to d significant digits (keeps an upper bound) *)
rndUp[x_, d_ : 10] := If[x == 0, 0, Module[{e = Floor[Log10[x]] - d + 1}, Ceiling[x/10^e] 10^e]];
epRoundUp[a_Association, d_ : 10] := Map[rndUp[#, d] &, a];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K s^n.  Returns the ep-poly sum |c| prod K^e s^(e.n) *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, DeleteCases[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total], 0]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["majPoly: negative exponent"]; Abort[]];
   majRules[cr, bnd]];

(* ---------------- graded Taylor models ---------------- *)
(* TIDYING of remainder majorants (an ep-poly R that bounds a discarded part on (0, s0]): terms of order > gCap are moved to order gCap
   (K s^n <= K s0^(n - gCap) s^gCap for s <= s0) and every coefficient is rounded UP to gDig significant digits.  Both operations only
   increase R(s) for every s in (0, s0], so R stays a valid majorant; they keep the ep-polys short and their rationals small (without them
   the E7 orbit sums, of s-order up to 408, make exact rationals with thousands of digits).  gCap must exceed nmax (set per corner). *)
gCap = Infinity; gS0 = 1; gDig = 15;
epTidy[a_Association] := If[gCap === Infinity, a, epRoundUp[epCap[a, gCap, gS0], gDig]];
gtmSplit[p_, gs_List, nmax_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr, lo, hi},
   If[e === 0, Return[{0, <||>}]];
   If[! PolynomialQ[e, vars], Print["gtmSplit: NOT a polynomial in the graded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["gtmSplit: non-rational coefficient"]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["gtmSplit: negative exponent"]; Abort[]];
   lo = Select[cr, #[[1]] . gs[[All, 3]] <= nmax &]; hi = Select[cr, #[[1]] . gs[[All, 3]] > nmax &];
   {If[lo === {}, 0, FromCoefficientRules[lo, vars]], epTidy[majRules[hi, gs]]}];
gtm[p_, gs_, nmax_] := gtmSplit[p, gs, nmax];
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], epTidy[epAdd[r1, r2]]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_?NumericQ] := {Expand[c p], epTidy[epScale[r, Abs[c]]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{sp = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {sp[[1]], epTidy[epAdd[sp[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];
(* 1/(1 + x) for a GTM x with |x| <= xm(s) <= x0 < 1 on (0, s0]:
   1/(1+x) = sum_{k=0}^{N} (-x)^k + (-x)^(N+1)/(1+x),  |(-x)^(N+1)/(1+x)| <= xm(s)^(N+1)/(1 - x0).  x0 is rounded UP (a larger x0 only
   enlarges the bound). *)
gtmInv1[xG_, gs_, nmax_, nN_Integer?Positive, s0_] := Module[{xm = epTidy[gtmBound[xG, gs]], x0, sum, pw},
   x0 = rndUp[epAt[xm, s0], gDig];
   If[! (x0 < 1), Print["gtmInv1: |x| not < 1"]; Abort[]];
   sum = {1, <||>}; pw = {1, <||>};
   Do[pw = gtmMul[pw, gtmNeg[xG], gs, nmax]; sum = gtmAdd[sum, pw], {k, nN}];
   gtmAdd[sum, {0, epTidy[epScale[epPow[xm, nN + 1], 1/(1 - x0)]]}]];

(* ---------------- the cubic-arm wall: b_-(a) = a^2 h(a)/4, h(a) = 1 + a/2 + (9/16) a^2 + (27/32) a^3 + .. ---------------- *)
(* exact coefficients of h: (8/27) |binom(3/2, k)| 3^k a^(k-2), k >= 2 (asym-a A4; re-proved in a12-a.wls) *)
hCoef[k_] := (8/27) Abs[Binomial[3/2, k]] 3^k;          (* coefficient of a^(k-2) *)
(* tail after a^(m-2): |sum_{k > m} hCoef[k] a^(k-2)| <= hCoef[m+1] |a|^(m-1)/(1 - 3|a|) for |a| < 1/3 (|binom(3/2,k)| decreasing for k >= 2) *)
hTailConst[m_] := hCoef[m + 1];

(* ---------------- certified modulus of a homogeneous polynomial in Q along the path ---------------- *)
(* Along X(t), Q_k = w^marks_k s^(2 dd_k), w = e^{2 pi i/48}.  If P is a polynomial in Q with rational coefficients, all of whose monomials
   have s-order n, then P(Q(t)) = z s^n with z = sum_m c_m w^(m.marks), and |z|^2 = sum_{m,m'} c_m c_m' cos(2 pi (k_m - k_m')/48).
   Certified rational bounds:
     pi: Machin's formula pi = 16 arctan(1/5) - 4 arctan(1/239); for 0 < y <= 1 the series arctan y = sum (-1)^k y^(2k+1)/(2k+1) has
         decreasing terms, so its partial sums ending with a + term are upper bounds and those ending with a - term are lower bounds.
     cos(pi d/24), 0 < d < 24: x lies in [piLo d/24, piHi d/24] inside (0, pi), where cos decreases; for 0 <= y <= 4 the terms y^(2k)/(2k)!
         decrease for k >= 1 (y^2 < 12), so the partial sum to k = 21 (last term -) is a lower bound and to k = 20 (last term +) an upper bound:
         cos x >= cosPS[piHi d/24, 21] and cos x <= cosPS[piLo d/24, 20].  d = 0, 12, 24 are exact (1, 0, -1).
   U := the sum with each cos replaced by its upper (c c' > 0) or lower (c c' < 0) bound is >= |z|^2; zU := a rational with zU^2 >= U
   (checked exactly) is >= |z|. *)
atanPS[y_, n_] := Sum[(-1)^k y^(2 k + 1)/(2 k + 1), {k, 0, n}];
piLo = 16 atanPS[1/5, 21] - 4 atanPS[1/239, 20];        (* 16 x (lower bound) - 4 x (upper bound) *)
piHi = 16 atanPS[1/5, 20] - 4 atanPS[1/239, 21];        (* 16 x (upper bound) - 4 x (lower bound) *)
cosPS[y_, n_] := Sum[(-1)^k y^(2 k)/(2 k)!, {k, 0, n}];
cosEncl[d0_Integer] := Module[{d = Mod[d0, 48]}, d = Min[d, 48 - d];      (* cos(2 pi d0/48) = cos(pi d/24), 0 <= d <= 24 *)
   Which[d == 0, {1, 1}, d == 12, {0, 0}, d == 24, {-1, -1}, True, {cosPS[piHi d/24, 21], cosPS[piLo d/24, 20]}]];
phaseAbsBound[P_] := Module[{cr, ks, cs, U = 0, zU, n, enc},
   If[! (PolynomialQ[P, QQ] && Complement[Variables[P], QQ] === {}), Print["phaseAbsBound: not a polynomial in Q"]; Abort[]];
   cr = CoefficientRules[Expand[P], QQ];
   If[Length[Union[(#[[1]] . (2 ddE)) & /@ cr]] != 1, Print["phaseAbsBound: not homogeneous in s"]; Abort[]];
   ks = (#[[1]] . marksE) & /@ cr; cs = cr[[All, 2]];
   If[! AllTrue[cs, Element[#, Rationals] &], Print["phaseAbsBound: non-rational coefficient"]; Abort[]];
   n = Length[cr];
   Do[enc = cosEncl[ks[[i]] - ks[[j]]]; U += cs[[i]] cs[[j]] If[cs[[i]] cs[[j]] > 0, enc[[2]], enc[[1]]], {i, n}, {j, n}];
   zU = rndUp[Max[N[Sqrt[Max[U, 0]], 40], 10^-30], 8];
   While[! (zU^2 >= U && zU > 0), zU = zU (1 + 10^-8)];
   <|"zU" -> zU, "U" -> U, "zNum" -> Abs[N[Total[cs Exp[2 Pi I ks/48]], 30]], "order" -> cr[[1, 1]] . (2 ddE), "triangle" -> Total[Abs[cs]]|>];

(* ---------------- rational upper bound of e^{-t0/2} ---------------- *)
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/s0 (all terms > 0).
   The float N[..] only proposes the candidate; the decision is the exact rational inequality. *)
sZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["sZero: certificate failed"]; Abort[]];
   e0];
