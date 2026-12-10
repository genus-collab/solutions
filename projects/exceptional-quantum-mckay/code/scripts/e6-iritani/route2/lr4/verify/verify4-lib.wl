(* ::Package:: *)
(* verify4-lib.wl -- agent verify4 (item 4, ADVERSARIAL VERIFICATION): an INDEPENDENT re-certification of the item-4 stability
   conditions, written without using stab-lib.wl or comb-lib.wl code.

   Differences from agent stab's certificate (on purpose):
   - arithmetic: Mathematica Interval objects with EXACT rational end points (exact arithmetic, hence rigorous), hulls rounded
     outward to the grid 2^-$P after every non-trivial step; complex numbers = pairs of real Intervals (rectangles);
   - constants: pi by Machin with alternating-series brackets; log 2, log 3, log 5 by the series -log(1 - x) = sum x^k/k
     (x = 1/2, 1/3, 1/5) with the geometric tail; the phases e^{i pi/12}, e^{i pi/8} from their EXACT radicals
     ((sqrt 6 +- sqrt 2)/4, sqrt(2 +- sqrt 2)/2) with integer square roots; e^{-x} from the positive series of e^x with a tail bound;
   - positions: d_j = s^{o_j} D_j with ONE complex rectangle D_j = H_j(s) + disc(E_j(s)/s^{o_j}) per label (psi and theta lumped);
   - margins: expanded SYMBOLICALLY as polynomials in (t, s, D, pi, logs); the weight t^k s^m is read off the exact polynomial
     (k = t-degree of the s-free part, or m = the lowest s-power and k = the highest t-power at that s-power); every monomial
     t^a s^b becomes u^(k-a) s^(b-m) (a <= k) or v^(a-k) s^(b-m-(a-k)) (a > k; admissible only if b-m >= a-k), u = 1/t, v = t s;
   - enumeration: my own, from VTDefStrings, INCLUDING the string's own start lift jo:nStart as an obstacle of the edges that do
     not end at it (the classes construction, the tracker and comb/stab exclude it from every edge);
   - expected signs of the crossing and plateau conditions: read DIRECTLY from target's geometry table (e6lr-geometry-table.m),
     not from comb's tables.
   Positions: ell_j = L_j t + a_j + i pi y_j + psi_j + theta_j, |theta_j| <= E_j(t) (agent asym's enclosure lemma, t >= 5 / t >= 8). *)

v4Dir = Global`pkgSP <> "/route2/lr4/verify";
v4Scr = Global`pkgSP;

(* ============================== checks ============================== *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
t0v4 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - t0v4, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - t0v4, 0.1], " s"];
   If[failList =!= {}, Print["  failed: ", failList]];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
n6[x_] := N[x, 6];

(* ============================== real intervals (exact rationals, outward rounding) ============================== *)
$P = 200;
dn[x_] := Floor[x 2^$P]/2^$P;
up[x_] := Ceiling[x 2^$P]/2^$P;
rd[x_Interval] := Interval[{dn[Min[x]], up[Max[x]]}];
rd[x_?(NumericQ[#] && Element[#, Rationals] &)] := Interval[{dn[x], up[x]}];
ivLo[x_Interval] := Min[x]; ivHi[x_Interval] := Max[x];
absHi[x_Interval] := Max[Abs[Min[x]], Abs[Max[x]]];
isqrt[n_Integer?NonNegative] := Module[{s = Floor[Sqrt[n]]}, While[s^2 > n, s--]; While[(s + 1)^2 <= n, s++]; s];
sqrtLo[q_] := isqrt[Floor[q 4^$P]]/2^$P;
sqrtUp[q_] := Module[{n = Ceiling[q 4^$P], s}, s = isqrt[n]; If[s^2 < n, s++]; s/2^$P];
sqIv[q_] := Interval[{sqrtLo[q], sqrtUp[q]}];

(* ============================== complex rectangles ============================== *)
cR[z_] := {rd[Re[z]], rd[Im[z]]};
cRd[{a_, b_}] := {rd[a], rd[b]};
cPlus[{a_, b_}, {c_, d_}] := {a + c, b + d};
cTimes[{a_, b_}, {c_, d_}] := cRd[{a c - b d, a d + b c}];
cScale[{a_, b_}, q_] := {q a, q b};
cScaleIv[{a_, b_}, x_Interval] := cRd[{a x, b x}];
cAbsUp[{a_, b_}] := sqrtUp[absHi[a]^2 + absHi[b]^2];

(* ============================== constants ============================== *)
(* atan x (0 < x < 1): alternating series with decreasing terms, |atan x - S_K| <= x^(2K+3)/(2K+3) *)
atanIv[x_, K_] := Module[{S = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, K}], e = x^(2 K + 3)/(2 K + 3)}, Interval[{S - e, S + e}]];
piIv = rd[16 atanIv[1/5, 60] - 4 atanIv[1/239, 25]];
(* -log(1 - x) = sum_{k>=1} x^k/k (0 < x < 1): positive terms, tail after K <= x^(K+1)/((K+1)(1 - x)) *)
mlogIv[x_, K_] := Module[{S = Sum[x^k/k, {k, 1, K}]}, Interval[{S, S + x^(K + 1)/((K + 1) (1 - x))}]];
lg2Iv = rd[mlogIv[1/2, 260]];                       (* log 2 = -log(1/2) *)
lg3Iv = rd[lg2Iv + mlogIv[1/3, 170]];               (* log 3 = log 2 + log(3/2), log(3/2) = -log(1 - 1/3) *)
lg5Iv = rd[2 lg2Iv + mlogIv[1/5, 110]];             (* log 5 = 2 log 2 + log(5/4), log(5/4) = -log(1 - 1/5) *)
(* exact radicals: e^{i pi/12} = ((sqrt6 + sqrt2)/4, (sqrt6 - sqrt2)/4), e^{i pi/8} = (sqrt(2 + sqrt2)/2, sqrt(2 - sqrt2)/2) *)
e12 = cRd[{(sqIv[6] + sqIv[2])/4, (sqIv[6] - sqIv[2])/4}];
e8 = cRd[{Interval[{sqrtLo[2 + sqrtLo[2]]/2, sqrtUp[2 + sqrtUp[2]]/2}], Interval[{sqrtLo[2 - sqrtUp[2]]/2, sqrtUp[2 - sqrtLo[2]]/2}]}];
cPow[z_, 0] := cR[1];
cPow[z_, n_Integer?Positive] := Nest[cTimes[#, z] &, z, n - 1];
(* e^{i pi q}, q in (1/24) Z: = e12^a e8^b with 2a + 3b = 24 q (mod 48), a + b minimal *)
phaseIv[q0_] := phaseIv[q0] = Module[{m = Mod[24 q0, 48], sol},
    If[! IntegerQ[m], Print["phaseIv: q not in Z/24: ", q0]; Abort[]];
    sol = First[SortBy[Select[Tuples[{Range[0, 23], Range[0, 15]}], Mod[2 #[[1]] + 3 #[[2]] - m, 48] == 0 &], Total]];
    cTimes[cPow[e12, sol[[1]]], cPow[e8, sol[[2]]]]];
(* e^{-x}, x > 0 rational: e^x in [S_N, S_N + x^(N+1)/(N+1)! /(1 - x/(N+2))] *)
expPosIv[x_] := Module[{N0 = 150, S}, S = Sum[x^k/k!, {k, 0, N0}]; Interval[{S, S + x^(N0 + 1)/(N0 + 1)!/(1 - x/(N0 + 2))}]];
expNegIv[x_] := Module[{e = expPosIv[x]}, rd[Interval[{1/Max[e], 1/Min[e]}]]];

(* ============================== g(z) = Log(1 + z)/z on a rectangle ============================== *)
gIv[z_] := Module[{rho = cAbsUp[z], K, p, tail},
   If[! (rho < 1/2), Print["gIv: |z| too large: ", N[rho]]; Abort[]];
   K = If[rho == 0, 2, Max[2, Ceiling[N[(2 $P + 20) Log[2]/(-Log[N[rho]])]]]];
   K = Min[K, 4000];
   p = cR[1/(K + 1)];
   Do[p = cPlus[cR[1/(k + 1)], cScale[cTimes[z, p], -1]], {k, K - 1, 0, -1}];
   tail = up[rho^(K + 1)/((K + 2) (1 - rho))];
   cRd[{p[[1]] + Interval[{-tail, tail}], p[[2]] + Interval[{-tail, tail}]}]];

(* ============================== the E6 data (item 1, as stated in the task; checked against asym's file) ============================== *)
labs = {"2", "2''", "2'", "1", "1'", "1''", "3"};
Lv = {42, 39, 40, 38, 46, 41, 38};
avec = {{-2, 0, 0}, {-2, 0, 0}, {-2, 0, 0}, {0, 0, 0}, {2, -3, 0}, {2, -3, 0}, {0, 0, 0}};     (* log|lambda*| on (log2, log3, log5) *)
phaseQ = {-23/6, -23/6, -23/6, -11/3, -4, -4, -11/3};       (* Im log kappa_b / pi *)
argQ = {1, 1, 1, 0, 0, 0, 0};                                (* arg lambda*_b / pi: -1/4 -> pi *)
liftN = {3, 2, 2, 0, 3, 3, 3};
yv = phaseQ + argQ + 2 liftN;
marks = {1, 2, 3, 2, 1, 2}; ddv = {1, 1, 1, 2, 3, 4};
isC = {False, False, False, True, False, False, True};
sigC = {0, 0, 0, 1, 0, 0, -1};                               (* label 1: lambda* = (1 + r)^2; label 3: (1 - r)^2 *)
cPoly = {-2 Qs[6], -Qs[1]/2 - 2 Qs[2], -2 Qs[4] - Qs[5]/2, rr (Qs[2] + Qs[4] + Qs[6]), -3 Qs[5]/2, -3 Qs[1]/2, -rr (Qs[2] + Qs[4] + Qs[6])};
(* c_j = sum coef e^{i pi q} s^pw  (Q_k = e^{i pi marks_k/12} s^(2 dd_k), r = e^{i pi/8} s) *)
cTerms[j_] := cTerms[j] = Map[{#[[1, 1 ;; 6]] . (2 ddv) + #[[1, 7]], #[[2]], #[[1, 1 ;; 6]] . marks/12 + #[[1, 7]]/8} &,
     CoefficientRules[Expand[cPoly[[j]]], Join[Array[Qs, 6], {rr}]]];
cOrd[j_] := Min[cTerms[j][[All, 1]]];
oo = Table[If[isC[[j]], 1, cOrd[j]], {j, 7}];                 (* the s-order of psi_j *)

(* H_j(s) = psi_j/s^{o_j} on an s-interval S (S >= 0) *)
sPow[S_Interval, 0] := Interval[{1, 1}];
sPow[S_Interval, k_Integer?Positive] := rd[Interval[{Min[S]^k, Max[S]^k}]];      (* S >= 0 *)
ctIv[j_, S_] := Module[{o = cOrd[j]}, Fold[cPlus, cR[0], Map[cScaleIv[cScale[phaseIv[#[[3]]], #[[2]]], sPow[S, #[[1]] - o]] &, cTerms[j]]]];
Hfun[j_, S_] := Module[{o = cOrd[j], ct, c, sP},
   sP[k_] := sPow[S, k];
   ct = ctIv[j, S]; c = cScaleIv[ct, sP[o]];
   If[! isC[[j]], cTimes[ct, gIv[c]],
    Module[{sr = cScale[cScaleIv[e8, S], sigC[[j]]]},
     cPlus[cScale[cTimes[e8, gIv[sr]], 2 sigC[[j]]], cScaleIv[cTimes[ct, gIv[c]], sP[o - 1]]]]]];

(* asym's enclosure polynomials: |theta_j| <= sum_n K_n s^n for t >= t0E (t0E = 5 or 8) *)
encA = Global`pkgGet[v4Scr <> "/route2/lr4/asym/data/asym-enclosures.m"];
Epoly[t0E_, j_] := encA["t0Data"][t0E]["bounds"][labs[[j]]]["Epoly"];
EhatUp[t0E_, j_, sh_, sHi_] := Module[{ep = Epoly[t0E, j], ks, acc = 0, cur},
   If[Min[Keys[ep]] < sh, Print["EhatUp: order of E below ", sh]; Abort[]];
   If[! AllTrue[Values[ep], Element[#, Rationals] && # >= 0 &], Print["EhatUp: bad coefficient"]; Abort[]];
   ks = Sort[Keys[ep], Greater]; cur = First[ks];
   Do[acc = up[acc sHi^(cur - k)] + ep[k]; cur = k, {k, ks}];
   up[acc sHi^(cur - sh)]];

(* ============================== boxes ============================== *)
(* atoms: uu = 1/t, ss = s = e^{-t/2}, vv = t s, pp = pi, lg2, lg3, lg5, D_j = DX[j] + i DY[j] = (psi_j + theta_j)/s^{o_j} *)
Options[mkBox] = {"NoPsi" -> False};
mkBox[uI_, sI_, vI_, t0E_, OptionsPattern[]] := Module[{H, e},
   H = If[TrueQ[OptionValue["NoPsi"]], ConstantArray[cR[0], 7], Table[Hfun[j, sI], {j, 7}]];
   e = Table[EhatUp[t0E, j, oo[[j]], Max[sI]], {j, 7}];
   <|"rules" -> Join[{uu -> uI, ss -> sI, vv -> vI, pp -> piIv, lg2 -> lg2Iv, lg3 -> lg3Iv, lg5 -> lg5Iv},
      Table[dxS[[j]] -> rd[H[[j, 1]] + Interval[{-e[[j]], e[[j]]}]], {j, 7}], Table[dyS[[j]] -> rd[H[[j, 2]] + Interval[{-e[[j]], e[[j]]}]], {j, 7}]],
    "H" -> H, "E" -> e, "t0E" -> t0E, "s" -> sI|>];
boxPiece[ta_, tb_] := boxPiece[ta, tb] = Module[{sI = Interval[{Min[expNegIv[tb/2]], Max[expNegIv[ta/2]]}]},
    If[! (ta >= 5 && tb > ta), Abort[]];
    mkBox[rd[Interval[{1/tb, 1/ta}]], sI, rd[Interval[{ta Min[sI], tb Max[sI]}]], If[ta >= 8, 8, 5]]];
(* all t >= T1 (T1 >= 8): (u, s, v) in [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}] since t e^{-t/2} decreases for t > 2 *)
boxTail[T1_] := boxTail[T1] = Module[{s1 = Max[expNegIv[T1/2]]},
    If[! (T1 >= 8), Abort[]];
    mkBox[Interval[{0, up[1/T1]}], Interval[{0, s1}], Interval[{0, up[T1 s1]}], 8]];

(* ============================== positions and margins ============================== *)
lgs = {lg2, lg3, lg5};
dxS = {dx1, dx2, dx3, dx4, dx5, dx6, dx7}; dyS = {dy1, dy2, dy3, dy4, dy5, dy6, dy7};   (* plain symbols: ComplexExpand treats them as real *)
posS[{j_Integer, n_Integer}, k0_] := Lv[[j]] tt + avec[[j]] . lgs + I pp (yv[[j]] + 2 n) + ss^oo[[j]] (dxS[[j]] + I dyS[[j]]);
posS["far", k0_] := Lv[[5]] tt + (avec[[5]] + {1, 0, 2}) . lgs + I pp k0 + ss^oo[[5]] dxS[[5]];     (* log 50 + Re ell_1' + i pi k0 *)
(* leading data of an id: {L, avec, y} *)
leadOf[{j_Integer, n_Integer}, k0_] := {Lv[[j]], avec[[j]], yv[[j]] + 2 n};
leadOf["far", k0_] := {Lv[[5]], avec[[5]] + {1, 0, 2}, k0};
(* exact sign of a . (log2, log3, log5) *)
logSign[a_] := Sign[2^a[[1]] 3^a[[2]] 5^a[[3]] - 1];
lexSign[{dL_, da_}] := If[dL != 0, Sign[dL], logSign[da]];

compileF[expr_] := Module[{e = Expand[ComplexExpand[expr]], cr, b0, k, m, F, ok = True},
   If[e === 0, Return[<|"ok" -> False, "why" -> "identically zero"|>]];
   If[! FreeQ[e, Re | Im | Conjugate | Abs | Arg | Complex], Return[<|"ok" -> False, "why" -> "not a real polynomial after ComplexExpand"|>]];
   If[! PolynomialQ[e, Join[{tt, ss, pp, lg2, lg3, lg5}, dxS, dyS]], Return[<|"ok" -> False, "why" -> "not a polynomial"|>]];
   cr = CoefficientRules[e, {tt, ss}];
   b0 = Select[cr, #[[1, 2]] == 0 &];
   If[! FreeQ[b0[[All, 2]], Alternatives @@ Join[dxS, dyS]], Return[<|"ok" -> False, "why" -> "D at s^0"|>]];
   If[b0 =!= {}, k = Max[b0[[All, 1, 1]]]; m = 0,
    m = Min[cr[[All, 1, 2]]]; k = Max[Select[cr, #[[1, 2]] == m &][[All, 1, 1]]]];
   F = Total[Map[Function[r, Module[{a = r[[1, 1]], b = r[[1, 2]]},
        If[a <= k, r[[2]] uu^(k - a) ss^(b - m),
         If[b - m - (a - k) < 0, ok = False; 0, r[[2]] vv^(a - k) ss^(b - m - (a - k))]]]], cr]];
   If[! FreeQ[F, tt], ok = False];
   <|"ok" -> ok, "k" -> k, "m" -> m, "F" -> F, "nTerms" -> Length[cr]|>];
evalF[F_, bx_] := Module[{r = F /. bx["rules"]},
   Which[Head[r] === Interval, r, NumericQ[r] && Element[r, Rationals], Interval[{r, r}], True, Print["evalF: not an interval: ", Short[r, 3]]; Abort[]]];
(* signed certified lower bound: > 0 iff sgn F > 0 is certified *)
lbS[F_Interval, 1] := Min[F]; lbS[F_Interval, -1] := -Max[F];
