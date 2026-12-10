(* e8a2-lib.wl -- agent a2 of the E8 workflow lr8 (15 Oct 2026): a byte copy of the E7 library work/route2e7/lr7/a2/a2-lib.wl (sha256
   3d63a869...), unchanged in its E7 part, with an E8 block appended at the end (the A4 corner p7 of E8: G4, closed forms, gap-n rules,
   passage of a root, relabelling; model polynomial A4 and its Puiseux sheets for the quadrature engine).
   Original header of a2-lib.wl follows.
   a2-lib.wl -- agent a2 (E7 large radius, stage A part 2): the corner integrals exactly in h.
   Adapted from the E6 library PROJECT/work/route2/lr/corner/corner-lib.wl (read only; copied logic, no location block).
   Shared definitions: check helpers, the closed forms (A1, A2 of E6 = lem:E6Icorner; A3 NEW, derived in REPORT.txt), and a quadrature
   engine that evaluates the DEFINITIONS of the model integrals numerically (roots selected by explicit rules, FP at the infinite ends by the
   exact Puiseux series of the model roots integrated term by term: top = continuation from Re h < 0, bottom = from Re h > 0).
   Conventions: h the exponent, q = e^{i pi h}, z = 2/h.
     G1(h) = Gamma(h) Gamma(-2h)/Gamma(-h)   [tangent weights (-2,4)],
     G2(h) = Gamma(2h) Gamma(-3h)/Gamma(-h)  [tangent weights (-4,6)],
     G3(h) = Gamma(3h) Gamma(-4h)/Gamma(-h)  [tangent weights (-6,8), the NEW A3 corner p6 of E7].
   Models (lambda = Lambda/kappa_p):  A1: v^2 - v = lambda;  A2: v^3 - v^2 + lambda = 0 (lambda = v^2(1-v));
                                      A3: v^4 - v^3 - lambda = 0 (lambda = v^3 (v-1));  C: lambda = (1-w)(1-Q/w). *)

(* ---------- checks ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0cn = AbsoluteTime[];
tmCn[] := "   [" <> ToString[Round[AbsoluteTime[] - T0cn, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmCn[]]);
sfE[x_] := If[x == 0, "0", Module[{m = MantissaExponent[N[Abs[x], 20]]}, ToString[NumberForm[10 m[[1]], {3, 2}]] <> "e" <> ToString[m[[2]] - 1]]];
s12[x_] := ToString[NumberForm[N[x, 20], 16, ExponentFunction -> (If[-12 < # < 12, Null, #] &)]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0cn, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- closed forms ---------- *)
qq[h_] := Exp[I Pi h];
G1[h_] := Gamma[h] Gamma[-2 h]/Gamma[-h];
G2[h_] := Gamma[2 h] Gamma[-3 h]/Gamma[-h];
G3[h_] := Gamma[3 h] Gamma[-4 h]/Gamma[-h];
colF[{a1_, a2_}, h_] := Gamma[-a1 h/2] Gamma[-a2 h/2]/((2/h) Gamma[-h]);   (* column factor of A^{-1}_pred (e7lg-k2.m), z = 2/h *)
(* the Laurent-polynomial x Gamma-ratio forms *)
cfL = <|
   "KA1" -> Function[h, (qq[h]^2 - 1) G1[h]],
   "KA2" -> Function[h, (qq[h]^2 - qq[h]^-2) G2[h]],
   "KA1in" -> Function[h, (qq[h]^2 + 1) G1[h]],
   "KA2in" -> Function[h, (qq[h]^2 + 1 + qq[h]^-2) G2[h]],
   "PA1L" -> Function[h, -2 G1[h]], "PA1s" -> Function[h, 2 G1[h]],
   "PA2_1" -> Function[h, -(qq[h]^2 + 1) G2[h]], "PA2_2" -> Function[h, qq[h]^2 G2[h]], "PA2_3" -> Function[h, G2[h]],
   (* A3, NEW: canonical lift log lambda* = log(27/256) + i pi; gap 0 = centre line Im ell = 0 (lambda > 0);
      bottom labels v1 = 1 + lambda + ..., v_{j+2} = e^{(ell + i pi (2j+1))/3} (1 + ...), j = 0, 1, 2 *)
   "KA3" -> Function[h, (qq[h]^4 - qq[h]^-2) G3[h]],
   "KA3in" -> Function[h, (qq[h]^4 + qq[h]^2 + 1 + qq[h]^-2) G3[h]],
   "PA3_1" -> Function[h, -(qq[h]^2 + 1 + qq[h]^-2) G3[h]],
   "PA3_2" -> Function[h, qq[h]^2 G3[h]], "PA3_3" -> Function[h, G3[h]], "PA3_4" -> Function[h, qq[h]^-2 G3[h]]|>;
(* the Beta forms, as they come out of the derivations *)
cfB = <|
   "KA1" -> Function[h, I Pi qq[h] Gamma[1 - 2 h]/Gamma[1 - h]^2],
   "KA2" -> Function[h, -2 I Sin[Pi h] Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h]],
   "KA1in" -> Function[h, (qq[h]/2) Gamma[h]^2/Gamma[2 h]],
   "KA2in" -> Function[h, Gamma[2 h] Gamma[1 + h]/Gamma[1 + 3 h]],
   "PA1L" -> Function[h, -Gamma[h] Gamma[1 - 2 h]/Gamma[1 - h]], "PA1s" -> Function[h, Gamma[h] Gamma[1 - 2 h]/Gamma[1 - h]],
   "PA2_1" -> Function[h, qq[h] Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h]],
   "PA2_2" -> Function[h, qq[h]^2 Gamma[2 h] Gamma[-3 h]/Gamma[-h]],
   "PA2_3" -> Function[h, Gamma[2 h] Gamma[-3 h]/Gamma[-h]],
   "KA3" -> Function[h, qq[h] (qq[h]^-1 - qq[h]) Gamma[-4 h] Gamma[1 + h]/Gamma[1 - 3 h]],        (* q (q^-1 - q) B(-4h, 1+h) *)
   "KA3in" -> Function[h, qq[h] Gamma[3 h] Gamma[1 + h]/Gamma[1 + 4 h]],                          (* q B(3h, 1+h) *)
   "PA3_1" -> Function[h, Gamma[-4 h] Gamma[1 + h]/Gamma[1 - 3 h]],                               (* B(-4h, 1+h) *)
   "PA3_2" -> Function[h, qq[h]^2 Gamma[3 h] Gamma[-4 h]/Gamma[-h]],                               (* q^2 B(3h, -4h) *)
   "PA3_3" -> Function[h, Gamma[3 h] Gamma[-4 h]/Gamma[-h]],                                       (* B(3h, -4h) *)
   "PA3_4" -> Function[h, qq[h]^-2 Gamma[3 h] Gamma[-4 h]/Gamma[-h]]|>;                            (* q^-2 B(3h, -4h) *)
(* gap-n passages of A3: P_n[v1] = q^{2n} P_0[v1];  P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,3]+2}] *)
PA3gap0[i_, h_] := cfL["PA3_" <> ToString[i]][h];
PA3gapn[n_, i_, h_] := qq[h]^(2 n) If[i == 1, PA3gap0[1, h], PA3gap0[Mod[i - 2 + n, 3] + 2, h]];
(* the passage of a root at the A3 corner (a, b, c) = (<g,beta1>, <g,beta2>, <g,beta3>), (beta1, beta2, beta3) = (alpha6, alpha5, alpha4) *)
cA3[{a_, b_, c_}] := {(3 a + 2 b + c)/4, (-a + 2 b + c)/4, (-a - 2 b + c)/4, -(a + 2 b + 3 c)/4};
cA2[{a_, b_}] := {(2 a + b)/3, (b - a)/3, -(a + 2 b)/3};                     (* eq:E6Ici *)
passA3[n_, {a_, b_, c_}, h_] := Module[{q = qq[h]}, q^(2 n) G3[h] Switch[Mod[n, 3],
     0, -a q^2 - (a + b) - (a + b + c) q^-2,
     1, -a - (a + b) q^-2 - (a + b + c) q^2,
     2, -a q^-2 - (a + b) q^2 - (a + b + c)]];
(* top-label index (mod 4) reached by the bottom label i in the gap n:  v1 -> v^{(-n)},  v_{j+2} -> v^{(Mod[j+n,3] + 1 - n)} *)
topLabelA3[n_, i_] := If[i == 1, Mod[-n, 4], Mod[Mod[i - 2 + n, 3] + 1 - n, 4]];
(* E6's relabelling (eq:E6Irelabel) for A1 and A2, for the re-check *)
topLabelA1[n_, x_] := If[EvenQ[n], If[x === "L", "+", "-"], If[x === "L", "-", "+"]];
topLabelA2[n_, i_] := Switch[i, 1, Mod[2 - n, 3], 2, If[EvenQ[n], Mod[-n, 3], Mod[1 - n, 3]], 3, If[EvenQ[n], Mod[1 - n, 3], Mod[-n, 3]]];

(* the C plateau (exact in Q; log Q := -x3): as E6 (lem:E6Iplateau) *)
FQ[h_, Q_] := Hypergeometric2F1[-h, -h, 1, Q];
KCpSer[h_, Q_, x3_, K_: 400] := Sum[(Pochhammer[-h, k]/k!)^2 Q^k (x3 + 2 PolyGamma[k + 1] - 2 PolyGamma[k - h]), {k, 0, K}];
KCmSer[h_, Q_, x3_, K_: 400] := KCpSer[h, Q, x3, K] + 2 Pi I FQ[h, Q];
PCcf[h_, Q_] := 2 qq[h] Gamma[-h] Gamma[1 + h] FQ[h, Q];
loopCf[h_, Q_] := 4 Pi I FQ[h, Q];
KCpLead[h_, x3_] := x3 - 2 HarmonicNumber[-1 - h];
KCmLead[h_, x3_] := x3 + 2 Pi I - 2 HarmonicNumber[-1 - h];

(* ---------- quadrature engine (as corner-lib.wl) ---------- *)
wp = 60; pg = 40;
nint[f_, rng_List] := NIntegrate[f[u], Evaluate[Prepend[rng, u]], WorkingPrecision -> wp, PrecisionGoal -> pg, AccuracyGoal -> Infinity,
    MaxRecursion -> 60, Method -> {"GlobalAdaptive", Method -> {"GaussKronrodRule", "Points" -> 15}}];
SetAttributes[nint, HoldFirst];

(* model polynomials in (T, lambda) *)
polyA1[T_, lam_] := T^2 - T - lam;
polyA2[T_, lam_] := T^3 - T^2 + lam;
polyA3[T_, lam_] := T^4 - T^3 - lam;
polyC[Z_, lam_, Q_] := Z^2 - (1 + Q - lam) Z + Q;
rootsA1[lam_] := {1/2 + Sqrt[1/4 + lam], 1/2 - Sqrt[1/4 + lam]};
rootsA2[lam_] := Module[{T}, T /. NSolve[polyA2[T, lam] == 0, T, WorkingPrecision -> wp + 20]];
rootsA3[lam_] := Module[{T}, T /. NSolve[polyA3[T, lam] == 0, T, WorkingPrecision -> wp + 20]];
rootsC[lam_, Q_] := Module[{b = 1 + Q - lam, d}, d = Sqrt[b^2 - 4 Q]; {(b + d)/2, (b - d)/2}];
(* d/dlambda of the model 1-forms *)
omA1[T_] := 1/((2 T - 1) T (1 - T));          (* d log(T/(1-T)) *)
dlA2[T_] := -1/(T^2 (3 T - 2));               (* d log T on A2: lambda = T^2 - T^3 *)
dlA3[T_] := 1/(T^3 (4 T - 3));                (* d log T on A3: lambda = T^4 - T^3 *)
omC[Z_, Q_] := 2 Z/(Q - Z^2);                 (* d log(Z^2/Q) *)

(* ---- exact FP ends by convergent Puiseux series of the model roots, integrated term by term (corner-lib.wl) ----
   TOP (sigma >= s2): T_i = y_i(eps)/eps, eps = sigma^(-1/n), y_i analytic at eps = 0 (root of pyTop(y, eps)); slope = sum coef_i/n + extraSlope.
   BOTTOM (0 < sigma <= s1): T_i = mu^(p_i) y_i(mu), mu = sigma^(1/m), y_i analytic at mu = 0 (root of pyBot(y, mu)); slope = sum coef_i p_i/m + extraSlope.
   Branches y_i(0) are chosen by matching the numerically selected root at the junction point.  Series arithmetic in fixed precision fpS. *)
fpS = 120;
serNewton[py_, y0_, K_] := Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{y = SetPrecision[y0, fpS], e},
   Do[y = Normal[Series[(y - py[y, e]/(D[py[yy, e], yy] /. yy -> y)), {e, 0, K}]], {Ceiling[Log[2, K + 1]] + 2}];
   Function[Evaluate[y /. e -> #]]]];
bCoeffs[phiExpr_, e_, K_] := Block[{$MinPrecision = fpS, $MaxPrecision = fpS},
   Module[{s = Series[D[phiExpr, e], {e, 0, K}]}, Table[SeriesCoefficient[s, k], {k, 0, K}]]];
relErr[a_, b_] := Module[{bN = N[b, 90]}, Block[{$MinPrecision = 70, $MaxPrecision = 70}, Module[{aa = SetPrecision[a, 70], bb = SetPrecision[bN, 70]}, Abs[aa - bb]/Abs[bb]]]];
tailInt[h_, logc_, n_, slope_, bks_List, s2_] := Exp[h logc] (slope (-(s2^h)/h) +
     Sum[-(1/n) bks[[k + 1]] s2^(h - (1 + k)/n)/((1 + k)/n - h), {k, 0, Length[bks] - 1}]);
topTail[h_, logc_, n_, sheetsTop_, extraSlope_, s2_, K_] := Module[{e2 = N[s2^(-1/n), 80], slope, bks = 0, e},
   slope = Total[sheetsTop[[All, 1]]]/n + extraSlope;
   Do[Module[{cands = serNewton[sh[[2]], #, K] & /@ sh[[3]], yf},
      yf = First[SortBy[cands, Abs[#[e2]/e2 - sh[[4]]] &]];
      bks += sh[[1]] bCoeffs[Log[yf[e]], e, K]], {sh, sheetsTop}];
   Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, tailInt[SetPrecision[h, fpS], SetPrecision[logc, fpS], n, slope, bks, SetPrecision[s2, fpS]]]];
bottomFP[h_, logc_, m_, sheetsBot_, extraSlope_, s1_, K_] := Module[{mu1 = N[s1^(1/m), 80], sN = N[s1, wp], slope, tot = 0, e},
   slope = Total[#[[1]] #[[2]] & /@ sheetsBot]/m + extraSlope;
   Do[Module[{cands = serNewton[sh[[3]], #, K] & /@ sh[[4]], yf, ds},
      yf = First[SortBy[cands, Abs[#[mu1] mu1^sh[[2]] - sh[[5]]] &]];
      ds = bCoeffs[Log[yf[e]], e, K];
      tot += Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{hN = SetPrecision[h, fpS], sP = SetPrecision[s1, fpS]},
         sh[[1]] Sum[(1/m) ds[[j + 1]] sP^(hN + (j + 1)/m)/(hN + (j + 1)/m), {j, 0, K}]]]], {sh, sheetsBot}];
   Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{hN = SetPrecision[h, fpS], sP = SetPrecision[s1, fpS]},
     Exp[hN SetPrecision[logc, fpS]] (slope sP^hN/hN + tot)]]];
rootsOfUnityTimes[w_, k_] := Table[N[Abs[w]^(1/k) Exp[I (Arg[w] + 2 Pi j)/k], 100], {j, 0, k - 1}];

(* ======================================================================================================================================
   E8 BLOCK (agent a2, lr8).  The A4 corner p7 of E8 (tangent weights (-8,10), arm {4,5,6,7}, roots (alpha7, alpha6, alpha5, alpha4)).
   Model (stage 0, lr-a4.wls): v^5 - v^4 + lambda = 0, lambda = v^4 (1 - v), lambda* = 256/3125 at the double root v = 4/5; canonical log
   real (lift 0); obstacles o_k = log(256/3125) + 2 pi i k.  Gap n = strip between o_n and o_{n+1} (as A2 of E6), centre line
   Im ell_p = pi (2n+1), lambda = -sigma < 0 there, lambda^h = q^{2n+1} sigma^h.
   Bottom labels (|lambda| < 256/3125): v1 = 1 - lambda - 4 lambda^2 + .. (a function of lambda); v_{j+2} = y(mu_j), mu_j = e^{(ell_p + 2 pi i j)/4},
   y = mu (1 - y)^{-1/4} = mu + mu^2/4 + .., j = 0..3 (on the gap-0 line: v2 at arg pi/4, v3 at 3pi/4, v4 at 5pi/4, v5 at 7pi/4).
   Top labels (|lambda| > 256/3125): v^(k) = 1/5 + nu_k (1 + O(nu_k^-2)), nu_k = e^{(ell_p + i pi (2k+1))/5}, k in Z/5.
   ====================================================================================================================================== *)
G4[h_] := Gamma[4 h] Gamma[-5 h]/Gamma[-h];
AssociateTo[cfL, {
   "KA4" -> Function[h, (qq[h]^4 - qq[h]^-4) G4[h]],
   "KA4in" -> Function[h, (qq[h]^4 + qq[h]^2 + 1 + qq[h]^-2 + qq[h]^-4) G4[h]],
   "PA4_1" -> Function[h, -(qq[h]^4 + qq[h]^2 + 1 + qq[h]^-2) G4[h]],
   "PA4_2" -> Function[h, qq[h]^4 G4[h]], "PA4_3" -> Function[h, qq[h]^2 G4[h]], "PA4_4" -> Function[h, G4[h]], "PA4_5" -> Function[h, qq[h]^-2 G4[h]]}];
AssociateTo[cfB, {
   "KA4" -> Function[h, (qq[h]^-1 - qq[h]) Gamma[-5 h] Gamma[1 + h]/Gamma[1 - 4 h]],          (* (q^-1 - q) B(-5h, 1+h) *)
   "KA4in" -> Function[h, Gamma[4 h] Gamma[1 + h]/Gamma[1 + 5 h]],                             (* B(4h, 1+h) *)
   "PA4_1" -> Function[h, qq[h] Gamma[-5 h] Gamma[1 + h]/Gamma[1 - 4 h]],                      (* q B(-5h, 1+h) *)
   "PA4_2" -> Function[h, qq[h]^4 Gamma[4 h] Gamma[-5 h]/Gamma[-h]],                           (* q^4 B(4h, -5h) *)
   "PA4_3" -> Function[h, qq[h]^2 Gamma[4 h] Gamma[-5 h]/Gamma[-h]],                           (* q^2 B(4h, -5h) *)
   "PA4_4" -> Function[h, Gamma[4 h] Gamma[-5 h]/Gamma[-h]],                                    (* B(4h, -5h) *)
   "PA4_5" -> Function[h, qq[h]^-2 Gamma[4 h] Gamma[-5 h]/Gamma[-h]]}];                        (* q^-2 B(4h, -5h) *)
(* gap-n passages of A4: P_n[v1] = q^{2n} P_0[v1];  P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,4]+2}] = q^{2n + 4 - 2 Mod[j+n,4]} G4 *)
PA4gap0[i_, h_] := cfL["PA4_" <> ToString[i]][h];
PA4gapn[n_, i_, h_] := qq[h]^(2 n) If[i == 1, PA4gap0[1, h], PA4gap0[Mod[i - 2 + n, 4] + 2, h]];
(* model one-form coefficients at the A4 corner, (a, b, c, d) = (<g,alpha7>, <g,alpha6>, <g,alpha5>, <g,alpha4>) on (f1, .., f5) *)
cA4[{a_, b_, c_, d_}] := {(4 a + 3 b + 2 c + d)/5, (-a + 3 b + 2 c + d)/5, (-a - 2 b + 2 c + d)/5, (-a - 2 b - 3 c + d)/5, -(a + 2 b + 3 c + 4 d)/5};
(* passage of a root in the gap n, bottom to top, on the sheet whose bottom labels (v1, .., v5) carry (c1, .., c5):
   -q^{2n} G4 sum_{j=0}^{3} m_{j+1} q^{4 - 2 Mod[j+n,4]},  m = (a, a+b, a+b+c, a+b+c+d) = (c1-c2, c1-c3, c1-c4, c1-c5) *)
passA4[n_, {a_, b_, c_, d_}, h_] := Module[{q = qq[h], m = {a, a + b, a + b + c, a + b + c + d}},
   -q^(2 n) G4[h] Sum[m[[j + 1]] q^(4 - 2 Mod[j + n, 4]), {j, 0, 3}]];
(* top-label index (mod 5) reached by the bottom label i in the gap n:  v1 -> v^(Mod[-n-1,5]),  v_{j+2} -> v^(Mod[Mod[j+n,4] - n, 5]) *)
topLabelA4[n_, i_] := If[i == 1, Mod[-n - 1, 5], Mod[Mod[i - 2 + n, 4] - n, 5]];
(* hairpin around o_k (between the gaps k-1 and k): (P_k - P_{k-1})[x] *)
hairpinA4[k_, i_, h_] := If[i == 1, -qq[h]^(2 k) cfL["KA4"][h], If[Mod[i - 2 + k, 4] == 0, qq[h]^(2 k) cfL["KA4"][h], 0]];
polyA4[T_, lam_] := T^5 - T^4 + lam;
rootsA4[lam_] := Module[{T}, T /. NSolve[polyA4[T, lam] == 0, T, WorkingPrecision -> wp + 20]];
dlA4[T_] := 1/(T^4 (4 - 5 T));                (* d log T / d lambda on A4: lambda = T^4 - T^5 *)
