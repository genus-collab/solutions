(* asym-lib.wl -- agent asym (item 4): rigorous enclosures of the seven continued logs ell_b(t) = log u_b(t), t >= t0.
   Shared definitions.  EVERYTHING HERE IS EXACT (symbolic or exact rational); numerics live only in asym-c.wls.

   Inputs used (read only):
     trop-lib.wl / data/trop-levi.m (agent trop): the orbit sums SofQz[i] = S_i(Q, z) and the Levi form of S_i in
       (s1e, s2e, s1f, s2f, s1g, Zv; Qv); asym-a.wls RE-VERIFIES the Levi form as an identity of Laurent polynomials in z.
     group data <project>/scripts/data/e6/e6-group-data.m (Cartan matrix, marks, positive roots).

   Normalised base variables (as agent local): A1 = s1e, A2 = s2e/Q1, B1 = s1f, B2 = s2f/Q5, G1 = s1g, Z = z3; then
     S_i = g_i + R_i(A1, A2, B1, B2, G1, 1/Z; Q),   g = (A1, A2, Z, B2, B1, G1),
   and the fibre over Lambda is   S_i = sigma_i (i != 3),  S_3 = sigma_3 - lambda_C,  lambda_C = Lambda/E_3,  sigma_i = S_i(Q, 1).

   Majorant arithmetic.  ep = e^{-t/2} (so delta = e^{-t} = ep^2, |Q_k| = ep^(2 dd_k), |r| = ep along d).  An "ep-poly" is an
   Association n -> K (K >= 0 exact rational) standing for the function sum_n K ep^n.  A bound "|X| <= P" with P an ep-poly is
   claimed for EVERY ep in (0, ep0].  Since all K >= 0, P(ep)/ep^m (m <= min n) is increasing in ep, so
     P(ep) <= epBound[P, m] ep^m,  epBound[P, m] := sum_n K_n ep0^(n - m),   for all 0 < ep <= ep0.
   Constants that come from non-polynomial factors (1/(1-x), sqrt, ...) are always evaluated at ep0 where they are largest.

   Graded Taylor models (GTM): {P, R}: P an exact polynomial in graded symbols (every monomial of order <= nmax, order = the
   ep-exponent of its bound), R an ep-poly bounding the discarded part.  Products keep only the monomials of order <= nmax and
   move the rest (with its majorant) into R.  The low-order part is therefore EXACT and cancellations in it are exact. *)

asymDir = Global`pkgSP <> "/route2/lr4/asym";
trDirA = Global`pkgSP <> "/route2/lr/trop";
Global`pkgGet[trDirA <> "/trop-lib.wl"];                    (* Cart, fw, marks, posRoots, orbs, SofQz, Qv, zv, ... *)

(* ---------- checks (own counters) ---------- *)
aPass = 0; aFail = 0; aCtrl = 0; aCtrlSeen = 0;
achk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, aPass++, aFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
actrl[l_, detected_] := Module[{ok = TrueQ[detected]}, aCtrl++; If[ok, aCtrlSeen++; aPass++, aFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
aT0 = AbsoluteTime[];
atm[] := "   [" <> ToString[Round[AbsoluteTime[] - aT0, 0.1]] <> " s]";
asec[s_] := (Print[""]; Print["=== ", s, atm[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];   (* one-line scientific *)
aSummaryExit[] := (asec["SUMMARY"];
   Print["  checks: ", aPass, " passed, ", aFail, " failed;  controls: ", aCtrlSeen, " of ", aCtrl, " detected;  run time ", Round[AbsoluteTime[] - aT0, 0.1], " s"];
   If[aFail == 0 && aCtrlSeen == aCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- the Levi form in normalised variables ---------- *)
levDataA = Global`pkgGet[trDirA <> "/data/trop-levi.m"];
leviRawA = levDataA["leviForm"];
normRulesA = {s1e -> A1, s2e -> Qv[1] A2, s1f -> B1, s2f -> Qv[5] B2, s1g -> G1};
leviNA = Expand[leviRawA /. normRulesA /. gradeTag -> 1];
grade0A = {A1, A2, Zv, B2, B1, G1};
RA = Expand[leviNA - grade0A];                     (* R_i, i = 1..6 *)
sigA = Table[Expand[SofQz[i] /. zv[_] -> 1], {i, 6}];   (* sigma_i = S_i(Q, z = 1): the orbit sums, exact *)
bVars = {A1, A2, B1, B2, G1};                      (* base variables *)
bIdx = {1, 2, 5, 4, 6};                            (* the S-index of each base variable: A1 <- S_1, A2 <- S_2, B1 <- S_5, B2 <- S_4, G1 <- S_6 *)
ddA = {1, 1, 1, 2, 3, 4};
QA = Array[Qv, 6];

(* ---------- ep-polys ---------- *)
epAdd[a_Association, b_Association] := Merge[{a, b}, Total];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]];
epScale[a_Association, c_] := Map[c # &, a];
epMono[K_, n_] := <|n -> K|>;
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
(* K with P(ep) <= K ep^m on (0, ep0]; $Failed if some exponent < m *)
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];

(* ---------- majorants of polynomials in bounded symbols ---------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K ep^n.  Returns the ep-poly sum |c| prod K^e ep^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]];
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
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_] := {Expand[c p], epScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{s = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {s[[1]], epAdd[s[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];

(* ---------- rational upper bounds for e^{-t0/2} ---------- *)
(* ep0 rational with e^{-t0/2} < ep0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/ep0 *)
epZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["epZero: certificate failed"]; Abort[]];
   e0];

(* ---------- the corner data (item 1, conventions.md) ---------- *)
labelsA = {"2", "2''", "2'", "1", "1'", "1''", "3"};    (* tracker order *)
cornerOf = <|"2" -> "p6", "2''" -> "E12", "2'" -> "E45", "1" -> "C+", "1'" -> "p5", "1''" -> "p1", "3" -> "C-"|>;
kvA = <|"C-" -> {2, 4, 6, 4, 2, 3}, "C+" -> {2, 4, 6, 4, 2, 3}, "E12" -> {2, 5, 6, 4, 2, 3}, "E45" -> {2, 4, 6, 5, 2, 3},
   "p1" -> {4, 5, 6, 4, 2, 3}, "p6" -> {2, 4, 6, 4, 2, 4}, "p5" -> {2, 4, 6, 5, 4, 3}|>;
(* first corrections c_b of item 1 (polynomials in Q and r; r = rr with rr^2 = Q3) *)
cFirst = <|"C-" -> -rr (Qv[2] + Qv[4] + Qv[6]), "C+" -> rr (Qv[2] + Qv[4] + Qv[6]), "E12" -> -Qv[1]/2 - 2 Qv[2], "E45" -> -2 Qv[4] - Qv[5]/2,
   "p1" -> -3 Qv[1]/2, "p6" -> -2 Qv[6], "p5" -> -3 Qv[5]/2|>;
(* lambda*: A1 -1/4, A2 4/27, C (1 -+ r)^2 *)
lamStar = <|"C-" -> (1 - rr)^2, "C+" -> (1 + rr)^2, "E12" -> -1/4, "E45" -> -1/4, "p1" -> 4/27, "p6" -> -1/4, "p5" -> 4/27|>;
(* the scale kappa_p/E_3 as a Q-monomial: lambda_p = (Q-monomial) lambda_C *)
scaleQ = <|"C-" -> 1, "C+" -> 1, "E12" -> Qv[2], "E45" -> Qv[4], "p1" -> Qv[1]^2 Qv[2], "p6" -> Qv[6], "p5" -> Qv[4] Qv[5]^2|>;
(* the lift integers N_b (conventions.md section 2; confirmed numerically in asym-c) *)
liftN = <|"2" -> 3, "2''" -> 2, "2'" -> 2, "1" -> 0, "1'" -> 3, "1''" -> 3, "3" -> 3|>;
