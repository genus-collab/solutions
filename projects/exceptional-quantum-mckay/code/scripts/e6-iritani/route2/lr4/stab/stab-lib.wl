(* stab-lib.wl -- agent stab (item 4, the STABILITY THEOREM): shared definitions.

   WHAT IS PROVED WITH IT.  For every event condition of comb's table (comb-a.m: the 676 (edge, obstacle) pairs (B1), the 29 non-hairpin
   turns (B2), the 21 same-argument pairs (A)) and for the level order of the seven labels (B0: 1' is the unique maximum of Re ell, which
   defines the far end; no two levels exchange order), the margin keeps its tabulated sign for ALL t >= t*, with the positions of the
   obstacles taken from agent asym's certified enclosures:
       ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t),   |theta_b(t)| <= E_b(t) = sum_n K_n e^{-n t/2}   (t >= t0 = 5, resp. 8).
   Write  ell1_b + 2 pi i N_b = P0_b(t) + psi_b(t),  P0_b = L_b t + a_b + i pi y_b  (exact),  psi_b = Log(1 + c_b) (+ 2 Log(1 -+ r) at C).
   With s = e^{-t/2}:  psi_b = s^{o_b} H_b(s),  H_b analytic at s = 0 (o_b = 8, 2, 4, 1, 6, 2, 1), because Log(1 + z) = z g(z),
   g(z) = sum_k (-z)^k/(k+1).

   THE REDUCTION OF "FOR ALL t >= t*" TO FINITELY MANY INTERVAL EVALUATIONS.  Every margin M is Re or Im of X conj(Y) (bilinear) or of X
   (linear), X, Y = signed sums of positions.  Exactly (symbolic, checked):  M = M00(t) + t A(d) + B(d) + Q(d),  d_j = psi_j + theta_j,
   M00 a polynomial of degree <= 2 in t (coefficients in Q[pi, log 2, log 3, log 5]), A, B real-linear in the d_j, Q = Re/Im(dX conj dY).
   With a weight w = t^k s^m (k = deg M00 and m = 0, or M00 = 0 and m = the s-order of the leading part) the NORMALISED margin is
       F = M/w = sum_i C_i u^(k-i) + [t^(1-k) s^-m] A(psi) + u^k s^-m B(psi) + u^k s^-m Q(psi)  +- (theta terms),
   a continuous function of (u, s, v) = (1/t, e^{-t/2}, t e^{-t/2}) in which every negative power of s is cancelled EXACTLY by the
   factorisation psi_j = s^o_j H_j and by the orders of the polynomials E_j.  For t in [ta, tb] the point (u, s, v) lies in the box
   [1/tb, 1/ta] x [e^{-tb/2}, e^{-ta/2}] x [ta e^{-tb/2}, tb e^{-ta/2}];  for ALL t >= T1 (T1 >= 2: t e^{-t/2} is decreasing) it lies in
   the box [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}].  An interval evaluation of F on the box with sign(F) certified therefore proves
   sign(M(t)) for every t of the piece, resp. for every t >= T1.  A finite cover of [t*, T1] plus the tail box proves it for all t >= t*.

   ARITHMETIC.  Real intervals {lo, hi} with exact rational end points, rounded OUTWARD to the grid 2^-$B after every operation; complex
   intervals = pairs of real intervals (rectangles).  Constants: pi (Machin), log 2, log 3, log 5 (atanh series with remainder), cos/sin
   (alternating Taylor series), e^{-x} (alternating series and powers), sqrt (exact integer square roots).  No floating point number enters
   any certified inequality (machine numbers only choose series lengths and print). *)

stabDir = Global`pkgSP <> "/route2/lr4/stab";
scrDirS = Global`pkgSP;
asymDirS = scrDirS <> "/route2/lr4/asym";
combDirS = scrDirS <> "/route2/lr4/comb";

(* ============================== checks ============================== *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0stab = AbsoluteTime[];
tmS[] := "   [" <> ToString[Round[AbsoluteTime[] - T0stab, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmS[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0stab, 0.1], " s"];
   If[failList =!= {}, Print["  failed: ", failList]];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sci[x_] := Module[{v = N[x, 20]}, Which[! NumericQ[v], ToString[x], v == 0, "0",
    True, Module[{e = Floor[Log10[Abs[v]]]}, If[v < 0, "-", ""] <> ToString[NumberForm[N[Abs[v]/10^e], {4, 3}]] <> "e" <> ToString[e]]]];

(* ============================== real intervals ============================== *)
$B = 256;
dnB[x_] := Floor[x 2^$B]/2^$B;
upB[x_] := Ceiling[x 2^$B]/2^$B;
rR[{a_, b_}] := {dnB[a], upB[b]};
rI[x_] := {x, x};
rAdd[{a_, b_}, {c_, d_}] := rR[{a + c, b + d}];
rAdd[x_, y_, z__] := rAdd[rAdd[x, y], z];
rNeg[{a_, b_}] := {-b, -a};
rSub[x_, y_] := rAdd[x, rNeg[y]];
rMul[{a_, b_}, {c_, d_}] := Module[{p = {a c, a d, b c, b d}}, rR[{Min[p], Max[p]}]];
rSc[{a_, b_}, q_] := rR[If[q >= 0, {q a, q b}, {q b, q a}]];
rInv[{a_, b_}] := If[a > 0 || b < 0, rR[{1/b, 1/a}], (Print["rInv: 0 in interval"]; Abort[])];
rAbsUp[{a_, b_}] := Max[Abs[a], Abs[b]];
rWiden[{a_, b_}, e_] := rR[{a - e, b + e}];
rPow[x_, 0] := {1, 1};
rPow[x_, n_Integer?Positive] := Nest[rMul[#, x] &, x, n - 1];
rContains[{a_, b_}, x_] := a <= x <= b;
(* exact integer square roots and rational square roots rounded down / up *)
isqrtF[n_Integer?NonNegative] := Module[{s = Floor[Sqrt[N[n, Max[40, 2 IntegerLength[n] + 20]]]]}, While[s^2 > n, s--]; While[(s + 1)^2 <= n, s++]; s];
sqrtDn[q_] := isqrtF[Floor[q 4^$B]]/2^$B;
sqrtUp[q_] := Module[{n = Ceiling[q 4^$B], s}, s = isqrtF[n]; If[s^2 < n, s++]; s/2^$B];
rSqrt[{a_, b_}] := {sqrtDn[Max[a, 0]], sqrtUp[b]};

(* ============================== complex intervals (rectangles) ============================== *)
cP[z_] := {rI[Re[z]], rI[Im[z]]};                        (* exact rational complex point *)
cAdd[{a_, b_}, {c_, d_}] := {rAdd[a, c], rAdd[b, d]};
cAdd[x_, y_, z__] := cAdd[cAdd[x, y], z];
cNeg[{a_, b_}] := {rNeg[a], rNeg[b]};
cSub[x_, y_] := cAdd[x, cNeg[y]];
cConj[{a_, b_}] := {a, rNeg[b]};
cMul[{a_, b_}, {c_, d_}] := {rSub[rMul[a, c], rMul[b, d]], rAdd[rMul[a, d], rMul[b, c]]};
cSc[{a_, b_}, q_] := {rSc[a, q], rSc[b, q]};              (* rational scalar *)
cMulR[{a_, b_}, x_] := {rMul[a, x], rMul[b, x]};         (* real-interval scalar *)
cAbsUp[{a_, b_}] := sqrtUp[rAbsUp[a]^2 + rAbsUp[b]^2];
cWiden[{a_, b_}, e_] := {rWiden[a, e], rWiden[b, e]};
cZero = {{0, 0}, {0, 0}}; cOne = {{1, 1}, {0, 0}};

(* ============================== constants ============================== *)
(* atan(x), 0 < x < 1 rational: alternating series with decreasing terms; S_{2n} >= atan x >= S_{2n} - x^{4n+3}/(4n+3) *)
atanBr[x_, n_: 45] := Module[{s = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 n}]}, rR[{s - x^(4 n + 3)/(4 n + 3), s}]];
(* atanh(x), 0 < x < 1 rational: positive series; tail <= x^{2N+3}/((2N+3)(1 - x^2)) *)
atanhBr[x_, n_: 90] := Module[{s = Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}]}, rR[{s, s + x^(2 n + 3)/((2 n + 3) (1 - x^2))}]];
ivPi = rSub[rSc[atanBr[1/5], 16], rSc[atanBr[1/239], 4]];
ivLog2 = rSc[atanhBr[1/3], 2];                             (* atanh(1/3) = log(2)/2 *)
ivLog3 = rAdd[ivLog2, rSc[atanhBr[1/5], 2]];              (* 2 atanh(1/5) = log(3/2) *)
ivLog5 = rAdd[rSc[ivLog2, 2], rSc[atanhBr[1/9], 2]];      (* 2 atanh(1/9) = log(5/4) *)
(* sin, cos at a rational point 0 <= x <= 3/2: alternating series whose terms decrease from the second on; 41 terms *)
sinBr[x_] := Module[{s = Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, 40}]}, rR[{s - x^83/83!, s}]];      (* last term k = 40 positive *)
cosBr[x_] := Module[{s = Sum[(-1)^k x^(2 k)/(2 k)!, {k, 0, 40}]}, rR[{s - x^82/82!, s}]];
(* on an interval inside [0, 3/2]: sin increasing, cos decreasing *)
rSin[{a_, b_}] := If[0 <= a && b <= 3/2, {sinBr[a][[1]], sinBr[b][[2]]}, (Print["rSin: outside [0, 3/2]"]; Abort[])];
rCos[{a_, b_}] := If[0 <= a && b <= 3/2, {cosBr[b][[1]], cosBr[a][[2]]}, (Print["rCos: outside [0, 3/2]"]; Abort[])];
(* e^{i pi q}, q rational *)
cExpIPi[q0_] := cExpIPi[q0] = Module[{q = Mod[q0, 2]},
   Which[
    q == 0, cOne, q == 1/2, {{0, 0}, {1, 1}}, q == 1, {{-1, -1}, {0, 0}}, q == 3/2, {{0, 0}, {-1, -1}},
    q >= 1, cNeg[cExpIPi[q - 1]],
    q > 1/2, cMul[{{0, 0}, {1, 1}}, cExpIPi[q - 1/2]],
    q <= 1/4, Module[{x = rSc[ivPi, q]}, {rCos[x], rSin[x]}],
    True, Module[{x = rSc[ivPi, 1/2 - q]}, {rSin[x], rCos[x]}]]];
(* e^{-x}, x >= 0 rational: m = ceil(x), y = x/m <= 1, alternating series of e^{-y} (decreasing terms), then the m-th power *)
expNegBr[x_] := expNegBr[x] = If[x == 0, {1, 1}, Module[{m = Max[1, Ceiling[x]], y, s, lo, hi},
     y = x/m; s = Sum[(-y)^k/k!, {k, 0, 60}];            (* ends with a positive term: upper *)
     lo = dnB[s - y^61/61!]; hi = upB[s];
     {Nest[dnB[# lo] &, lo, m - 1], Nest[upB[# hi] &, hi, m - 1]}]];
expNegLo[x_] := expNegBr[x][[1]]; expNegUp[x_] := expNegBr[x][[2]];
(* evaluation of exact real constants: polynomials in the symbols pp (= pi), lg2, lg3, lg5 with rational coefficients *)
constSyms = {pp, lg2, lg3, lg5};
constIv = {ivPi, ivLog2, ivLog3, ivLog5};
evalConst[expr_] := Module[{e = Expand[expr], cr},
   If[e === 0, Return[{0, 0}]];
   If[! PolynomialQ[e, constSyms], Print["evalConst: not a polynomial in pi, logs: ", e]; Abort[]];
   cr = CoefficientRules[e, constSyms];
   If[! AllTrue[cr[[All, 2]], Element[#, Rationals] &], Print["evalConst: non-rational coefficient in ", e]; Abort[]];
   Fold[rAdd, {0, 0}, Map[Function[term, rSc[Fold[rMul, {1, 1}, Flatten[Table[ConstantArray[constIv[[i]], term[[1, i]]], {i, 4}], 1]], term[[2]]]], cr]]];

(* ============================== g(z) = Log(1 + z)/z ============================== *)
(* g(z) = sum_{k>=0} (-z)^k/(k+1) (Horner), |tail after k = K| <= rho^{K+1}/((K+2)(1 - rho)), rho >= |z|, rho < 1/2 *)
gFun[z_] := Module[{rho = cAbsUp[z], K, p, tail},
   If[! (rho < 1/2), Print["gFun: |z| too large: ", N[rho]]; Abort[]];
   K = If[rho == 0, 2, Max[2, Ceiling[($B + 8) Log[2.]/(-Log[N[rho]])]]];
   p = cP[1/(K + 1)];
   Do[p = cSub[cP[1/(k + 1)], cMul[z, p]], {k, K - 1, 0, -1}];
   tail = upB[rho^(K + 1)/((K + 2) (1 - rho))];
   cWiden[p, tail]];

(* ============================== asym's enclosure data ============================== *)
encS = Global`pkgGet[asymDirS <> "/data/asym-enclosures.m"];
labS = encS["labels"];                                     (* {"2", "2''", "2'", "1", "1'", "1''", "3"} *)
marksS = {1, 2, 3, 2, 1, 2}; ddS = {1, 1, 1, 2, 3, 4};
isC[j_] := MemberQ[{"C+", "C-"}, encS["corner"][labS[[j]]]];
sigC[j_] := Switch[encS["corner"][labS[[j]]], "C+", 1, "C-", -1, _, 0];
(* c_b as a sum of terms coef s^p e^{i pi q}: Q_k = s^{2 dd_k} e^{i pi marks_k/12}, r = s e^{i pi/8} *)
cTerms[j_] := cTerms[j] = Module[{cr = CoefficientRules[Expand[encS["c"][labS[[j]]]], Join[Array[Qv, 6], {rr}]]},
    Map[{#[[1, 1 ;; 6]] . (2 ddS) + #[[1, 7]], #[[2]], #[[1, 1 ;; 6]] . marksS/12 + #[[1, 7]]/8} &, cr]];
cOrd[j_] := Min[cTerms[j][[All, 1]]];
oS[j_] := If[isC[j], 1, cOrd[j]];                         (* s-order of psi_j *)
(* the leading data P0_j = L_j t + a_j + i pi y_j, from asym's ell1 + 2 pi i N *)
logVecOf[q_] := Module[{v = {0, 0, 0}},                     (* log q = v . (log 2, log 3, log 5), q > 0 rational *)
   If[Numerator[q] > 1, Do[Module[{pos = Position[{2, 3, 5}, f[[1]]]}, If[pos === {}, Print["logVecOf: prime ", f[[1]]]; Abort[]]; v[[pos[[1, 1]]]] += f[[2]]], {f, FactorInteger[Numerator[q]]}]];
   If[Denominator[q] > 1, Do[Module[{pos = Position[{2, 3, 5}, f[[1]]]}, If[pos === {}, Print["logVecOf: prime ", f[[1]]]; Abort[]]; v[[pos[[1, 1]]]] -= f[[2]]], {f, FactorInteger[Denominator[q]]}]];
   v];
lamStarS[j_] := Switch[encS["corner"][labS[[j]]], "C+" | "C-", 1, _, Exp[encS["logLambdaStar"][labS[[j]]]]];   (* constant part of lambda* *)
levS[j_] := encS["level"][labS[[j]]];
avecS[j_] := If[isC[j], {0, 0, 0}, logVecOf[Abs[lamStarS[j]]]];
yS[j_] := encS["phase"][labS[[j]]]/Pi + If[isC[j], 0, Arg[lamStarS[j]]/Pi] + 2 encS["liftN"][labS[[j]]];
(* the E polynomials (asym-e, rounded up): valid for t >= 5 (key 5) and t >= 8 (key 8) *)
Epoly[t0_, j_] := encS["t0Data"][t0]["bounds"][labS[[j]]]["Epoly"];
Eord[t0_, j_] := Min[Keys[Epoly[t0, j]]];

(* ============================== positions (symbolic) and margins ============================== *)
(* deviation of label j: d_j = xx[j] + i yy[j] = psi_j + theta_j *)
posSym[{j_Integer, n_Integer}, k0_] := levS[j] tt + avecS[j] . {lg2, lg3, lg5} + I pp (yS[j] + 2 n) + xx[j] + I yy[j];
posSym["far", k0_] := levS[5] tt + (avecS[5] + {1, 0, 2}) . {lg2, lg3, lg5} + I pp k0 + xx[5];   (* log 50 + Re ell_1' + i pi k0 *)
devRules = {xx[_] -> 0, yy[_] -> 0};
realExpand[e_] := Expand[ComplexExpand[e]];                (* tt, xx, yy, pp, lg* are real *)
(* coefficients alpha, beta of a deviation combination dX = sum_j alpha_j d_j + beta_j conj(d_j) *)
abOf[dX_] := Table[Module[{a = Coefficient[dX, xx[j]], b = Coefficient[dX, yy[j]]/I}, {(a + b)/2, (a - b)/2}], {j, 7}];
(* compile a margin.  type: "ImProd"/"ReProd" (Im/Re of X conj Y) or "Im"/"Re" (of X); X, Y symbolic sums of positions; shift = constant subtracted *)
compileMargin[type_, X_, Y_, shift_] := Module[{expr, M00, cl, lin, dX, dY, quadSym, rest, k, m, p0, p1, supA, supB, oX, oY, mX, mY, ok = True, why = ""},
   expr = realExpand[Switch[type, "ImProd", Im[X Conjugate[Y]], "ReProd", Re[X Conjugate[Y]], "Im", Im[X], "Re", Re[X]] - shift];
   M00 = Expand[expr /. devRules];
   cl = If[M00 === 0, {}, CoefficientList[M00, tt]];
   p0 = Table[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules /. tt -> 0, {j, 7}];                       (* B: the t^0 linear part *)
   p1 = Table[Coefficient[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules, tt, 1], {j, 7}];              (* A: the t^1 linear part *)
   If[! FreeQ[Table[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules, {j, 7}], tt^2], ok = False; why = "t^2 in the linear part"];
   dX = Expand[X - (X /. devRules)]; dY = If[MemberQ[{"ImProd", "ReProd"}, type], Expand[Y - (Y /. devRules)], 0];
   quadSym = If[MemberQ[{"ImProd", "ReProd"}, type], realExpand[If[type === "ImProd", Im, Re][dX Conjugate[dY]]], 0];
   rest = Expand[expr - M00 - Sum[(p0[[j, 1]] + p1[[j, 1]] tt) xx[j] + (p0[[j, 2]] + p1[[j, 2]] tt) yy[j], {j, 7}] - quadSym];
   If[rest =!= 0, ok = False; why = "decomposition M00 + t A + B + Q is not exact: " <> ToString[Short[rest, 2], InputForm]];
   supA = Select[Range[7], p1[[#]] =!= {0, 0} &]; supB = Select[Range[7], p0[[#]] =!= {0, 0} &];
   (* weight w = t^k s^m *)
   If[M00 =!= 0, k = Length[cl] - 1; m = 0,
    If[supA =!= {}, k = 1; m = Min[oS /@ supA], k = 0; m = If[supB =!= {}, Min[oS /@ supB], Infinity]]];
   If[m === Infinity, ok = False; why = "identically zero margin"];
   If[k == 0 && supA =!= {} && m != 0, ok = False; why = "k = 0 with a t-linear part and m > 0"];
   (* the orders needed: A-part s^-m (k = 1, 2) or s^-(m+1) (k = 0); B-part s^-m *)
   If[ok && supA =!= {} && Min[oS /@ supA] < If[k == 0, m + 1, m], ok = False; why = "A-part order too low"];
   If[ok && supB =!= {} && Min[oS /@ supB] < m, ok = False; why = "B-part order too low"];
   oX = With[{sx = Select[Range[7], abOf[dX][[#]] =!= {0, 0} &]}, If[sx === {}, Infinity, Min[oS /@ sx]]];
   oY = With[{sy = Select[Range[7], abOf[dY][[#]] =!= {0, 0} &]}, If[sy === {}, Infinity, Min[oS /@ sy]]];
   mX = Min[m, oX]; mY = m - mX;
   If[ok && MemberQ[{"ImProd", "ReProd"}, type] && quadSym =!= 0 && mY > oY, ok = False; why = "quadratic part order too low"];
   <|"type" -> type, "ok" -> ok, "why" -> why, "k" -> k, "m" -> m, "M00" -> cl, "p0" -> p0, "p1" -> p1, "supA" -> supA, "supB" -> supB,
     "abX" -> abOf[dX], "abY" -> abOf[dY], "mX" -> mX, "mY" -> mY, "bil" -> MemberQ[{"ImProd", "ReProd"}, type] && quadSym =!= 0, "expr" -> expr|>];

(* numeric intervals of the exact coefficients of a compiled margin (done once) *)
numMargin[cm_] := Join[cm, <|"M00iv" -> (evalConst /@ cm["M00"]), "p0iv" -> Map[evalConst, cm["p0"], {2}], "p1iv" -> Map[evalConst, cm["p1"], {2}]|>];

(* ============================== boxes ============================== *)
(* H_j(s) on an s-interval (psi_j = s^o_j H_j) *)
cTil[j_, sI_] := Module[{o = cOrd[j]}, Fold[cAdd, cZero, Map[cSc[cMulR[cExpIPi[#[[3]]], rPow[sI, #[[1]] - o]], #[[2]]] &, cTerms[j]]]];
Hfun[j_, sI_] := Module[{ct = cTil[j, sI], cv, gc},
   cv = cMulR[ct, rPow[sI, cOrd[j]]]; gc = gFun[cv];
   If[! isC[j], cMul[ct, gc],
    Module[{sg = sigC[j], er = cExpIPi[1/8], rI0},
     rI0 = cMulR[er, sI];                                  (* r = s e^{i pi/8} *)
     cAdd[cSc[cMul[er, gFun[cSc[rI0, sg]]], 2 sg], cMulR[cMul[ct, gc], rPow[sI, cOrd[j] - 1]]]]]];
(* E_j(s)/s^sh <= sum_n K_n s_hi^(n - sh) (non-negative coefficients: increasing in s); Horner from the top exponent, every partial
   result rounded UP (all quantities >= 0, so the result is an upper bound); Missing when the order of E_j is below sh *)
powUp[x_, 0] := 1;
powUp[x_, n_Integer?Positive] := Nest[upB[# x] &, x, n - 1];
EhatUp[t0_, j_, sh_, sHi_] := Module[{ep = Epoly[t0, j], ns, acc = 0, cur},
   If[Min[Keys[ep]] < sh, Return[Missing["order"]]];
   ns = Sort[Keys[ep], Greater]; cur = First[ns];
   Do[acc = upB[acc powUp[sHi, cur - n]] + ep[n]; cur = n, {n, ns}];
   upB[acc powUp[sHi, cur - sh]]];
mkBoxData[uI_, sI_, vI_, t0E_, desc_] := Module[{H = Table[Hfun[j, sI], {j, 7}]},
   <|"u" -> uI, "s" -> sI, "v" -> vI, "t0E" -> t0E, "desc" -> desc, "H" -> H,
     "sp" -> Table[rPow[sI, n], {n, 0, 12}],                                         (* s^n, n = 0..12 *)
     "Ehat" -> Table[EhatUp[t0E, j, sh, sI[[2]]], {j, 7}, {sh, 0, 6}]|>];            (* Ehat[[j, sh + 1]] *)
(* the box of a t-piece [ta, tb] (5 <= ta <= tb) *)
boxPiece[ta_, tb_] := boxPiece[ta, tb] = Module[{sI = {expNegLo[tb/2], expNegUp[ta/2]}},
    mkBoxData[rR[{1/tb, 1/ta}], sI, rR[{ta sI[[1]], tb sI[[2]]}], If[ta >= 8, 8, 5], {ta, tb}]];
(* the tail box of all t >= T1 (T1 >= 8): (1/t, e^{-t/2}, t e^{-t/2}) in [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}] *)
boxTail[T1_] := boxTail[T1] = Module[{s1 = expNegUp[T1/2]}, If[! (T1 >= 8), Abort[]];
    mkBoxData[{0, upB[1/T1]}, {0, s1}, {0, upB[T1 s1]}, 8, {T1, Infinity}]];
(* psi_j / s^sh on a box: s^(o_j - sh) H_j *)
psiHat[bx_, j_, sh_] := If[oS[j] < sh, (Print["psiHat: order"]; Abort[]), cMulR[bx["H"][[j]], bx["sp"][[oS[j] - sh + 1]]]];
(* the deviation combination sum_j alpha_j psi_j + beta_j conj psi_j, divided by s^sh *)
combHat[bx_, ab_, sh_] := Fold[cAdd, cZero, Table[If[ab[[j]] === {0, 0}, cZero,
     Module[{ph = psiHat[bx, j, sh]}, cAdd[cSc[ph, ab[[j, 1]]], cSc[cConj[ph], ab[[j, 2]]]]]], {j, 7}]];
ehat[bx_, j_, sh_] := Module[{e = bx["Ehat"][[j, sh + 1]]}, If[! (Element[e, Rationals] && e >= 0), Print["ehat: E_", j, "/s^", sh, " not available"]; Abort[]]; e];
Ecomb[bx_, ab_, sh_] := Total[Table[If[ab[[j]] === {0, 0}, 0, (Abs[ab[[j, 1]]] + Abs[ab[[j, 2]]]) ehat[bx, j, sh]], {j, 7}]];
(* a real-linear functional sum_j p_j . (Re, Im) psi_j/s^sh *)
linHat[bx_, piv_, sup_, sh_] := Fold[rAdd, {0, 0}, Table[Module[{ph = psiHat[bx, j, sh]}, rAdd[rMul[piv[[j, 1]], ph[[1]]], rMul[piv[[j, 2]], ph[[2]]]]], {j, sup}]];
linE[bx_, piv_, sup_, sh_] := Total[Table[(rAbsUp[piv[[j, 1]]] + rAbsUp[piv[[j, 2]]]) ehat[bx, j, sh], {j, sup}]];

(* ============================== the normalised margin F = M/w on a box ============================== *)
evalF[nm_, bx_] := Module[{p = evalFp[nm, bx]}, rWiden[p[[1]], upB[p[[2]]]]];
(* {explicit part (interval: M00 and psi terms), R = upper bound of the theta (enclosure-error) terms} *)
evalFp[nm_, bx_] := Module[{k = nm["k"], m = nm["m"], u = bx["u"], v = bx["v"], F = {0, 0}, R = 0, uk, tA},
   uk = rPow[u, k];
   (* M00/w (m = 0 only) *)
   If[nm["M00iv"] =!= {}, Do[F = rAdd[F, rMul[nm["M00iv"][[i + 1]], rPow[u, k - i]]], {i, 0, Length[nm["M00iv"]] - 1}]];
   (* the t-linear part: (t/w) A(psi) *)
   If[nm["supA"] =!= {},
    Switch[k,
     1, F = rAdd[F, linHat[bx, nm["p1iv"], nm["supA"], m]]; R += linE[bx, nm["p1iv"], nm["supA"], m],
     2, F = rAdd[F, rMul[u, linHat[bx, nm["p1iv"], nm["supA"], m]]]; R += rAbsUp[u] linE[bx, nm["p1iv"], nm["supA"], m],
     0, F = rAdd[F, rMul[v, linHat[bx, nm["p1iv"], nm["supA"], m + 1]]]; R += rAbsUp[v] linE[bx, nm["p1iv"], nm["supA"], m + 1]]];
   (* the t^0 linear part: u^k B(psi)/s^m *)
   If[nm["supB"] =!= {},
    F = rAdd[F, rMul[uk, linHat[bx, nm["p0iv"], nm["supB"], m]]]; R += rAbsUp[uk] linE[bx, nm["p0iv"], nm["supB"], m]];
   (* the quadratic part: u^k Re/Im(dX conj dY)/s^m *)
   If[nm["bil"],
    Module[{dXh = combHat[bx, nm["abX"], nm["mX"]], dYh = combHat[bx, nm["abY"], nm["mY"]], EX, EY, pr},
     EX = Ecomb[bx, nm["abX"], nm["mX"]]; EY = Ecomb[bx, nm["abY"], nm["mY"]];
     pr = cMul[dXh, cConj[dYh]];
     F = rAdd[F, rMul[uk, If[nm["type"] === "ImProd", pr[[2]], pr[[1]]]]];
     R += rAbsUp[uk] (EX (cAbsUp[dYh] + EY) + cAbsUp[dXh] EY)]];
   {F, upB[R]}];
(* certified lower bound of sgn * F (> 0 means certified) *)
lbSigned[F_, sgn_] := If[sgn == 1, F[[1]], -F[[2]]];

(* ============================== the strings and the conditions ============================== *)
stringsS := stringsS = (Global`pkgGet[scrDirS <> "/route2/vtrack/build/e6-def.wl"]; VTDefStrings);
stringOf[lab_] := SelectFirst[stringsS, #["label"] === lab &];
vertIdsS[s_] := Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]], {"far"}];
yLeadS[{j_Integer, n_Integer}, k0_] := yS[j] + 2 n; yLeadS["far", k0_] := k0;
idStr[{j_, n_}] := ToString[j] <> ":" <> ToString[n]; idStr["far"] = "far";
(* my own enumeration of the (edge, obstacle) pairs whose obstacle lies in the Im window [ymin - 2 pi, ymax + 2 pi] of the edge (leading y),
   all labels, all lifts, without the string's start and the edge's own end vertices (the tracker's rule, vt-events.wl) *)
enumB1[] := Flatten[Table[Module[{ids = vertIdsS[s], k0 = s["k0"], nb = Length[s["canon"]]},
     Table[Module[{A = ids[[e]], B = ids[[e + 1]], ymin, ymax, excl, cands},
       {ymin, ymax} = MinMax[{yLeadS[A, k0], yLeadS[B, k0]}];
       excl = Cases[{ids[[1]], A, B}, {_Integer, _Integer}];
       cands = Select[Flatten[Table[{j, n}, {j, 7}, {n, Ceiling[(ymin - 2 - yS[j])/2], Floor[(ymax + 2 - yS[j])/2]}], 1], ! MemberQ[excl, #] &];
       Map[{s["label"], e, A, B, #} &, cands]], {e, nb + 1}]], {s, stringsS}], 2];
alt[name_, type_, X_, Y_, shift_, sgn_] := <|"name" -> name, "sgn" -> sgn, "nm" -> numMargin[compileMargin[type, X, Y, shift]]|>;
(* ca = comb-a.m, ccRows = comb-c.m rows (the tabulated signs) *)
buildConditions[ca_, ccRows_] := Module[{conds = {}, sgnB1, sgnA},
   sgnB1 = Association[Map[{#["string"], #["edge"], #["O"]} -> #["sgn"] &, Select[ccRows, #["kind"] === "B1" &]]];
   sgnA = Association[Map[#["pair"] -> #["sgn"] &, Select[ccRows, #["kind"] === "A" &]]];
   (* (B1) *)
   Do[Module[{s = stringOf[r["string"]], k0, PA, PB, PO, alts},
      k0 = s["k0"]; PA = posSym[r["A"], k0]; PB = posSym[r["B"], k0]; PO = posSym[r["O"], k0];
      alts = Switch[r["class"],
        "far-behind", {alt["fb", "ReProd", PO - PA, PB - PA, 0, -1], alt["fa", "ReProd", PO - PB, PB - PA, 0, 1], alt["c", "ImProd", PO - PA, PB - PA, 0, 0]},
        "far-beyond", {alt["fa", "ReProd", PO - PB, PB - PA, 0, 1], alt["fb", "ReProd", PO - PA, PB - PA, 0, -1], alt["c", "ImProd", PO - PA, PB - PA, 0, 0]},
        _, {alt["c", "ImProd", PO - PA, PB - PA, 0, sgnB1[{r["string"], r["edge"], r["O"]}]]}];
      AppendTo[conds, <|"kind" -> "B1", "class" -> r["class"], "id" -> "T[" <> r["string"] <> "] e" <> ToString[r["edge"]] <> " " <> idStr[r["A"]] <> "->" <> idStr[r["B"]] <> " / " <> idStr[r["O"]],
        "string" -> r["string"], "edge" -> r["edge"], "A" -> r["A"], "B" -> r["B"], "O" -> r["O"], "alts" -> alts|>]], {r, ca["b1"]}];
   (* (B2) the non-hairpin turns: side * T > 0 *)
   Do[If[KeyExistsQ[r, "T1"], Module[{s = stringOf[r["string"]], ids, k0, k = r["bend"], PP, PV, PN},
       ids = vertIdsS[s]; k0 = s["k0"]; PP = posSym[ids[[k]], k0]; PV = posSym[ids[[k + 1]], k0]; PN = posSym[ids[[k + 2]], k0];
       AppendTo[conds, <|"kind" -> "B2", "class" -> r["class"], "id" -> "T[" <> r["string"] <> "] bend " <> ToString[k] <> " at " <> idStr[r["at"]],
         "string" -> r["string"], "bend" -> k, "alts" -> {alt["T", "ImProd", PN - PV, PV - PP, 0, r["side"]]}|>]]], {r, ca["turns"]}];
   (* (A) same argument: m = Im(ell_a - ell_b) - 2 pi n has the tabulated sign sg, and 2 pi - sg m > 0 (so no multiple of 2 pi is hit) *)
   Do[Module[{a = r["pair"][[1]], b = r["pair"][[2]], n = r["n"], sg, Pa, Pb},
      sg = sgnA[r["pair"]]; Pa = posSym[{a, 0}, 0]; Pb = posSym[{b, 0}, 0];
      AppendTo[conds, <|"kind" -> "A", "class" -> r["class"], "id" -> "arg " <> labS[[a]] <> "," <> labS[[b]] <> " (m)", "pair" -> r["pair"],
        "alts" -> {alt["m", "Im", Pa - Pb, 0, 2 pp n, sg]}|>];
      AppendTo[conds, <|"kind" -> "A", "class" -> r["class"] <> " (2pi side)", "id" -> "arg " <> labS[[a]] <> "," <> labS[[b]] <> " (2pi - |m|)", "pair" -> r["pair"],
        "alts" -> {alt["mu", "Im", -sg (Pa - Pb), 0, -2 pp - 2 pp n sg, 1]}|>]], {r, ca["sameArg"]}];
   (* (B0) the level order: Re(ell_i - ell_j) has the sign of L_i - L_j; the C pair (1, 3): Re ell_1 > Re ell_3 *)
   Do[Module[{sg = If[levS[i] == levS[j], If[{i, j} == {4, 7}, 1, 0], Sign[levS[i] - levS[j]]]},
      If[sg == 0, Print["level pair with equal levels other than (1, 3): ", {i, j}]; Abort[]];
      AppendTo[conds, <|"kind" -> "B0", "class" -> If[levS[i] == levS[j], "C pair", "levels"], "id" -> "Re " <> labS[[i]] <> " - " <> labS[[j]], "pair" -> {i, j},
        "alts" -> {alt["lev", "Re", posSym[{i, 0}, 0] - posSym[{j, 0}, 0], 0, 0, sg]}|>]], {i, 7}, {j, i + 1, 7}];
   conds];

(* ============================== certification ============================== *)
(* one condition on one box: the first alternative whose sign is certified; sgn 0 = either sign *)
certOnBox[cond_, bx_] := Catch[Module[{best = <|"ok" -> False, "lb" -> -Infinity, "alt" -> None, "sgn" -> 0|>},
    Do[Module[{F = evalF[a["nm"], bx], sg, lb},
       If[a["sgn"] == 0, sg = Which[F[[1]] > 0, 1, F[[2]] < 0, -1, True, 0]; lb = If[sg == 0, Max[F[[1]], -F[[2]]], lbSigned[F, sg]],
        sg = a["sgn"]; lb = lbSigned[F, sg]];
       If[lb > 0, Throw[<|"ok" -> True, "lb" -> lb, "alt" -> a["name"], "sgn" -> sg, "F" -> F|>]];
       If[lb > best["lb"], best = <|"ok" -> False, "lb" -> lb, "alt" -> a["name"], "sgn" -> sg, "F" -> F|>]], {a, cond["alts"]}];
    best]];
(* the cover of [grid_1, grid_last] by pieces (bisected up to maxDepth times where needed) and the tail box of [T1, infinity) *)
certifyCond[cond_, grid_, T1_, maxDepth_] := Module[{pieces = {}, fails = {}, rec, tail},
   rec[ta_, tb_, d_] := Module[{r = certOnBox[cond, boxPiece[ta, tb]]},
      If[r["ok"], AppendTo[pieces, {ta, tb, d, r["lb"], r["alt"], r["sgn"]}],
       If[d < maxDepth, rec[ta, (ta + tb)/2, d + 1]; rec[(ta + tb)/2, tb, d + 1], AppendTo[fails, {ta, tb, d, r["lb"]}]]]];
   Do[rec[grid[[i]], grid[[i + 1]], 0], {i, Length[grid] - 1}];
   tail = certOnBox[cond, boxTail[T1]];
   <|"pieces" -> SortBy[pieces, First], "fails" -> fails, "tail" -> KeyDrop[tail, "F"]|>];
(* the pieces tile [a, b] exactly *)
tilesQ[pieces_, a_, b_] := pieces =!= {} && pieces[[1, 1]] == a && pieces[[-1, 2]] == b && AllTrue[Range[Length[pieces] - 1], pieces[[#, 2]] == pieces[[# + 1, 1]] &];

(* ============================== numerical truth (NOT a certificate) ============================== *)
(* the continued logs of asym's 210-digit truth: ell1_b + 2 pi i N_b + Log(u_b e^{-ell1_b}) *)
ell1Num[j_, t_, p_] := Module[{b = labS[[j]], Qs, r},
   Qs = Table[Qv[k] -> Exp[I Pi marksS[[k]]/12] Exp[-ddS[[k]] t], {k, 6}]; r = Exp[I Pi/8] Exp[-t/2];
   N[levS[j] t + I encS["phase"][b] + (encS["logLambdaStar"][b] /. rr -> r) + Log[1 + (encS["c"][b] /. Qs /. rr -> r)], p]];
truthElls[truth_, t_] := Table[Module[{e1 = ell1Num[j, t, 180]}, e1 + 2 Pi I encS["liftN"][labS[[j]]] + Log[truth["u"][t][[j]] Exp[-e1]]], {j, 7}];
(* the true normalised margin F = M/(t^k s^m) of a compiled margin, from the deviations d_j = ell_j - P0_j *)
trueF[nm_, ells_, t_] := Module[{rules, M},
   rules = Join[Flatten[Table[Module[{d = ells[[j]] - (levS[j] t + avecS[j] . Log[{2, 3, 5}] + I Pi yS[j])}, {xx[j] -> Re[d], yy[j] -> Im[d]}], {j, 7}]],
     {tt -> t, pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]}];
   M = N[nm["expr"] /. rules, 150];
   M/(t^nm["k"] Exp[-t/2]^nm["m"])];
