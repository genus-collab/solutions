(* ::Package:: *)
(* st2-lib.wl -- agent c3-two, E7 stage C3: library of the SECOND, INDEPENDENT certificate of the stability conditions
   (A), (B0), (B1) (with every own-start pair) and (B2) of the eight canonical strings for all t >= 5 (the E7 analogue of
   thm:E6Istab).  ASCII only.  Written from scratch for this stage; the model is E6's verify4-a.wls (route2/lr4/verify).

   Arithmetic: Mathematica Interval objects with EXACT rational end points, rounded outward to the grid 2^-200 (ivR);
   a complex number is a rectangle {re, im} of two real intervals.
   Constants (own series, all with explicit remainders):
     pi    = 8 atan(1/3) + 4 atan(1/7) (Hutton), alternating series brackets;
     log 2 = sum_k 1/(k 2^k) (positive terms, geometric tail);
     log 3 = 2 log 2 - log(4/3), log(4/3) = sum_k 4^-k/k (positive terms, geometric tail);
     log 5 = 2 log 2 + log(1 + 1/4) (alternating series bracket);
     e^{i pi k/24} = (e^{i pi/24})^k with e^{i pi/24} = (sqrt((1 + c)/2), sqrt((1 - c)/2)), c = cos(pi/12) = (sqrt 6 + sqrt 2)/4,
       square roots by Newton's method on integers (exact floor square roots);
     e^{-x}: halve x to y <= 1/4, alternating series of e^{-y}, square back.
   Positions (C1 enclosure lemma and the hypothesis N): ell_j = L_j t + l_j + i pi y_j + d_j, d_j = psi_j + theta_j,
     |theta_j| <= E_j(t) (t >= 5); D_j := d_j/s^{o_j} lies in ONE complex rectangle H_j(S) + [-e_j, e_j]^2 per box, H_j = psi_j/s^{o_j}.
   Normalisation (own): each margin is expanded EXACTLY as a polynomial in t, s, pi, log 2, log 3, log 5 and the real and
     imaginary parts dx[j], dy[j] of D_j; its weight t^k s^m is the dominant monomial (m = the minimal s-power, k = the maximal
     t-power at it); F = margin/(t^k s^m) = sum_{p,q} t^p s^q coef_{p,q}, and every monomial t^p s^q is enclosed DIRECTLY on the
     box (pieces: monotone end points; tail t >= T: t^p s^q decreasing for t > 2p/q). *)

$HistoryLength = 0;
PROJ = Global`pkgVProj;
fDef = PROJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
fEnc = PROJ <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
fCor = PROJ <> "/work/route2e7/lr7/a1/e7-corners.m";
fSkel = PROJ <> "/work/route2e7/lr7/b/data/b-skeleton.txt";
fEv = PROJ <> "/work/route2e7/lr7/b/data/b-events.txt";
fTruth = PROJ <> "/work/route2e7/lr7c1/c1-asm/data/steps156-c-truth.m";
shaDef = "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0";
shaEnc = "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e";
sha256[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];

(* ============================== checks ============================== *)
nPass = 0; nFail = 0; nCtl = 0; nCtlOk = 0; failNames = {};
check[name_, cond_] := Module[{ok = TrueQ[cond]}, If[ok, nPass++, nFail++; AppendTo[failNames, name]];
   Print[If[ok, "PASS  ", "FAIL  "], name]; ok];
control[name_, detected_] := Module[{ok = TrueQ[detected]}, nCtl++; If[ok, nCtlOk++; nPass++, nFail++; AppendTo[failNames, "CONTROL " <> name]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], name]; ok];
tStart = AbsoluteTime[];
elapsed[] := ToString[Round[AbsoluteTime[] - tStart, 0.1]] <> " s";
section[str_] := (Print[""]; Print["--- ", str, "   [", elapsed[], "]"]);
finish[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtlOk, " of ", nCtl, " detected;  run time ", elapsed[]];
   If[failNames =!= {}, Print["  failed: ", failNames]];
   If[nFail == 0 && nCtlOk == nCtl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
(* ASCII number formatting for the logs: k significant digits, C-style exponent *)
nd[x_List, k_: 6] := Map[nd[#, k] &, x];
nd[x_?NumericQ, k_: 6] := Module[{v = N[x, k + 10]}, If[v == 0, "0", ToString[CForm[N[v, k]]]]];
nd[x_, k_: 6] := ToString[x, InputForm];

(* ============================== real intervals ============================== *)
$Bits = 200; $Grid = 2^$Bits;
rDn[x_] := Floor[x $Grid]/$Grid;
rUp[x_] := Ceiling[x $Grid]/$Grid;
ivR[x_Interval] := Interval[{rDn[Min[x]], rUp[Max[x]]}];
ivR[x_Integer | x_Rational] := Interval[{rDn[x], rUp[x]}];
ptI[x_] := Interval[{x, x}];
absMax[x_Interval] := Max[Abs[Min[x]], Abs[Max[x]]];
exactIvQ[x_] := Head[x] === Interval && Length[x] == 1 && AllTrue[First[x], (Head[#] === Integer || Head[#] === Rational) &];

(* floor square root of a non-negative integer: Newton's method on integers *)
isqrt[n_Integer?NonNegative] := Module[{x, y},
   If[n < 2, Return[n]];
   x = 2^(Quotient[BitLength[n], 2] + 1);
   y = Quotient[x + Quotient[n, x], 2];
   While[y < x, x = y; y = Quotient[x + Quotient[n, x], 2]];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrt failed"]; Abort[]];
   x];
sqLo[q_] := isqrt[Floor[q 4^$Bits]]/2^$Bits;
sqHi[q_] := (isqrt[Ceiling[q 4^$Bits]] + 1)/2^$Bits;
sqI[x_Interval] := (If[Min[x] < 0, Print["sqI: negative"]; Abort[]]; Interval[{sqLo[Min[x]], sqHi[Max[x]]}]);

(* ============================== complex rectangles ============================== *)
cZero = {ptI[0], ptI[0]};
cPt[z_] := {ivR[Re[z]], ivR[Im[z]]};
cAdd[{a_, b_}, {c_, d_}] := {a + c, b + d};
cSub[{a_, b_}, {c_, d_}] := {a - c, b - d};
cMul[{a_, b_}, {c_, d_}] := {ivR[a c - b d], ivR[a d + b c]};
cSc[{a_, b_}, x_] := {ivR[x a], ivR[x b]};
cAbsUp[{a_, b_}] := sqHi[absMax[a]^2 + absMax[b]^2];
cRound[{a_, b_}] := {ivR[a], ivR[b]};

(* ============================== constants ============================== *)
atanBr[x_, K_] := Module[{S = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, K}], r = x^(2 K + 3)/(2 K + 3)}, Interval[{S - r, S + r}]];
piIv = ivR[8 atanBr[1/3, 75] + 4 atanBr[1/7, 45]];
lg2Iv = Module[{K = 240, S}, S = Sum[1/(k 2^k), {k, 1, K}]; ivR[Interval[{S, S + 1/((K + 1) 2^K)}]]];
lg43Iv = Module[{K = 120, S}, S = Sum[(1/4)^k/k, {k, 1, K}]; Interval[{S, S + 4 (1/4)^(K + 1)/(3 (K + 1))}]];
lg54Iv = Module[{K = 120, S, r}, S = Sum[(-1)^(k + 1) (1/4)^k/k, {k, 1, K}]; r = (1/4)^(K + 1)/(K + 1); Interval[{S - r, S + r}]];
lg3Iv = ivR[2 lg2Iv - lg43Iv];
lg5Iv = ivR[2 lg2Iv + lg54Iv];
cos12Iv = ivR[(sqI[ptI[6]] + sqI[ptI[2]])/4];
e24 = {sqI[ivR[(1 + cos12Iv)/2]], sqI[ivR[(1 - cos12Iv)/2]]};
(* e^{i pi k/24}: k = 0..6 by at most six products (angles <= pi/4), then the exact symmetries (x, y) -> (y, x) (reflection in the
   diagonal: angle pi/2 - a) and multiplication by i, (x, y) -> (-y, x); no wrapping growth beyond six products *)
phBase = NestList[cMul[#, e24] &, {ptI[1], ptI[0]}, 6];
phOf[k0_Integer] := Module[{k = Mod[k0, 48], a, b, z},
   a = Quotient[k, 12]; b = Mod[k, 12];
   z = If[b <= 6, phBase[[b + 1]], Reverse[phBase[[12 - b + 1]]]];
   Do[z = {-z[[2]], z[[1]]}, {a}];
   z];
phTab = Table[phOf[k], {k, 0, 47}];
phR[q_] := Module[{k = 24 q}, If[! IntegerQ[k], Print["phR: not in Z/24: ", q]; Abort[]]; phTab[[Mod[k, 48] + 1]]];
expNeg[x_] := expNeg[x] = Module[{m = 0, y = x, K = 40, S, err, e},
    If[! (x >= 0), Print["expNeg: negative"]; Abort[]];
    If[x == 0, Return[ptI[1]]];
    While[y > 1/4, y = y/2; m++];
    S = Sum[(-y)^k/k!, {k, 0, K}]; err = y^(K + 1)/(K + 1)!;
    e = ivR[Interval[{S - err, S + err}]];
    Do[e = ivR[e^2], {m}];
    e];

(* g(z) = Log(1 + z)/z on a rectangle, |z| <= rho < 1/2: Horner sum of K + 1 terms plus the tail rho^(K+1)/((K+2)(1-rho)) *)
gRect[z_] := Module[{rho = cAbsUp[z], K, p, tl},
   If[! (rho < 1/2), Print["gRect: |z| too large: ", N[rho]]; Abort[]];
   K = If[rho == 0, 1, Max[2, Ceiling[230/(-Log2[N[rho, 30]])]]];
   p = cPt[(-1)^K/(K + 1)];
   Do[p = cAdd[cPt[(-1)^k/(k + 1)], cMul[z, p]], {k, K - 1, 0, -1}];
   tl = rUp[rho^(K + 1)/((K + 2) (1 - rho))];
   {ivR[p[[1]] + Interval[{-tl, tl}]], ivR[p[[2]] + Interval[{-tl, tl}]]}];

(* ============================== the E7 data (tracker order), typed here and checked against the C1 file ============================== *)
labs = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
corn = {"p1", "C-", "E5&E6", "C+", "p6", "p7", "E4&E5", "E2&E1"};
skelCorn = {"p1", "C-", "E56", "C+", "p6", "p7", "E45", "E21"};
evCorn = {"p1", "C", "E5&E6", "C", "p6", "p7", "E4&E5", "E2&E1"};
model = {"A2", "C", "A2", "C", "A3", "A1", "A1", "A1"};
Lv = {105, 102, 110, 102, 122, 107, 104, 103};
lvec = {{2, -3, 0}, {0, 0, 0}, {2, -3, 0}, {0, 0, 0}, {-8, 3, 0}, {-2, 0, 0}, {-2, 0, 0}, {-2, 0, 0}};   (* log|lambda*| on (log 2, log 3, log 5) *)
phq = {-47/8, -67/12, -47/8, -67/12, -6, -17/3, -137/24, -137/24};   (* phaseOverPi *)
argq = {0, 0, 0, 0, 1, 1, 1, 1};                                      (* arg lambda* / pi *)
hypN = {5, 4, 4, 0, 4, 4, 4, 4};                                      (* THE HYPOTHESIS (stage C2) *)
curN = hypN;                                                          (* N in use (changed only inside controls) *)
yOf[j_] := phq[[j]] + argq[[j]] + 2 curN[[j]];
sigC = {0, -1, 0, 1, 0, 0, 0, 0};                                     (* C-: 2 Log(1 - r), C+: 2 Log(1 + r) *)
marks = {2, 3, 4, 3, 2, 1, 2}; ddv = {1, 1, 1, 2, 3, 4, 5};
cQ = {-3 qv[1]/2, -rr (qv[2] + qv[4] + qv[7]), -3 qv[5]/2 - 2 qv[6]/3, rr (qv[2] + qv[4] + qv[7]),
   -4 qv[6]/3, -2 qv[7], -2 qv[4] - qv[5]/2, -qv[1]/2 - 2 qv[2]};
(* c_j along the path as terms {coef, q, e}: coef e^{i pi q} s^e  (Q_k = e^{i pi marks_k/24} s^(2 dd_k), r = e^{i pi/12} s) *)
cTermsOf[cexpr_] := Map[Function[r, Module[{ev = r[[1]]}, {r[[2]], Take[ev, 7] . marks/24 + ev[[8]]/12, Take[ev, 7] . (2 ddv) + ev[[8]]}]],
    CoefficientRules[Expand[cexpr], Join[Array[qv, 7], {rr}]]];
setCTerms[] := (cTerms = Table[cTermsOf[cQ[[j]]], {j, 8}];
   oo = Table[If[model[[j]] === "C", 1, Min[cTerms[[j]][[All, 3]]]], {j, 8}]);
setCTerms[];

(* ============================== H_j = psi_j/s^{o_j} on an s-interval S >= 0 ============================== *)
sPowI[S_Interval, k_Integer] := If[k == 0, ptI[1], If[k < 0, Print["sPowI: negative power"]; Abort[], ivR[Interval[{Min[S]^k, Max[S]^k}]]]];
termsRect[tl_, S_, shift_] := Fold[cAdd, cZero, Map[cSc[cSc[phR[#[[2]]], #[[1]]], sPowI[S, #[[3]] - shift]] &, tl]];
Hrect[j_, S_] := Module[{ct = termsRect[cTerms[[j]], S, oo[[j]]], cc = termsRect[cTerms[[j]], S, 0], main},
   main = cMul[ct, gRect[cc]];
   If[model[[j]] =!= "C", main,
    Module[{sg = sigC[[j]], rI = cSc[phR[1/12], S]},
     cAdd[cSc[cMul[phR[1/12], gRect[cSc[rI, sg]]], 2 sg], main]]]];

(* ============================== the enclosure polynomials (C1, exact file) ============================== *)
encData = Global`pkgGet[fEnc];
epRules = Table[Module[{ep = encData["bounds"][labs[[j]]]["Epoly"]}, CoefficientRules[ep, {Global`s}]], {j, 8}];
EhatUp[j_, shi_] := rUp[Total[Map[#[[2]] shi^(#[[1, 1]] - oo[[j]]) &, epRules[[j]]]]];

(* ============================== boxes ============================== *)
noPsi = False;
mkBoxRaw[ta_, tb_] := Module[{slo, shi, S, H, ee, vals},
   If[! (ta >= 5), Print["mkBox: ta < 5"]; Abort[]];
   shi = Max[expNeg[ta/2]];
   slo = If[tb === Infinity, 0, Min[expNeg[tb/2]]];
   S = Interval[{slo, shi}];
   H = If[noPsi, Table[cZero, {8}], Table[Hrect[j, S], {j, 8}]];
   ee = Table[EhatUp[j, shi], {j, 8}];
   vals = Join[{pp -> piIv, lg2 -> lg2Iv, lg3 -> lg3Iv, lg5 -> lg5Iv},
     Table[dx[j] -> ivR[H[[j, 1]] + Interval[{-ee[[j]], ee[[j]]}]], {j, 8}],
     Table[dy[j] -> ivR[H[[j, 2]] + Interval[{-ee[[j]], ee[[j]]}]], {j, 8}]];
   <|"ta" -> ta, "tb" -> tb, "slo" -> slo, "shi" -> shi, "S" -> S, "H" -> H, "E" -> ee, "vals" -> vals|>];
mkBox[ta_, tb_] := mkBox[ta, tb] = mkBoxRaw[ta, tb];
(* t^p s^q on a box *)
monoIv[bx_, p_, q_] := Module[{ta = bx["ta"], tb = bx["tb"], tp, sq},
   Which[p == 0 && q == 0, ptI[1],
    tb === Infinity,
    If[q == 0, If[p > 0, Print["monoIv: t^p unbounded"]; Abort[]]; Interval[{0, rUp[ta^p]}],
     If[p > 0 && ta < 2 p/q, Print["monoIv: tail not monotone"]; Abort[]]; Interval[{0, rUp[ta^p bx["shi"]^q]}]],
    True,
    tp = If[p >= 0, {ta^p, tb^p}, {tb^p, ta^p}];
    sq = {bx["slo"]^q, bx["shi"]^q};
    Interval[{rDn[tp[[1]] sq[[1]]], rUp[tp[[2]] sq[[2]]]}]]];

(* ============================== positions and margins ============================== *)
lgs = {lg2, lg3, lg5};
atoms = Join[{tt, ss, pp, lg2, lg3, lg5}, Array[dx, 8], Array[dy, 8]];
posP[{j_Integer, n_Integer}] := {Lv[[j]] tt + lvec[[j]] . lgs + ss^oo[[j]] dx[j], pp (yOf[j] + 2 n) + ss^oo[[j]] dy[j]};
posP[{"far", k0_Integer}] := {Lv[[5]] tt + (lvec[[5]] + {1, 0, 2}) . lgs + ss^oo[[5]] dx[5], pp k0};   (* log 50 + Re ell_1' + i pi k0 *)
reMC[{a1_, b1_}, {a2_, b2_}] := a1 a2 + b1 b2;      (* Re[(a1 + i b1) conj(a2 + i b2)] *)
imMC[{a1_, b1_}, {a2_, b2_}] := b1 a2 - a1 b2;      (* Im[(a1 + i b1) conj(a2 + i b2)] *)
mC[o_, a_, b_] := imMC[posP[o] - posP[a], posP[b] - posP[a]];     (* crossing function c *)
mFb[o_, a_, b_] := reMC[posP[o] - posP[a], posP[b] - posP[a]];    (* foot f *)
mFa[o_, a_, b_] := reMC[posP[o] - posP[b], posP[b] - posP[a]];    (* f - l *)
mT[p_, v_, w_] := imMC[posP[w] - posP[v], posP[v] - posP[p]];     (* turn *)

compileM[expr_] := Module[{e = Expand[expr], cr, m, k},
   If[e === 0, Return[<|"ok" -> False, "why" -> "identically zero"|>]];
   If[! PolynomialQ[e, atoms], Return[<|"ok" -> False, "why" -> "not a polynomial in the atoms"|>]];
   cr = CoefficientRules[e, {tt, ss}];
   m = Min[cr[[All, 1, 2]]];
   k = Max[Select[cr, #[[1, 2]] == m &][[All, 1, 1]]];
   <|"ok" -> True, "k" -> k, "m" -> m, "terms" -> Map[{#[[1, 1]] - k, #[[1, 2]] - m, #[[2]]} &, cr]|>];
evalCM[cm_, bx_] := Module[{acc = ptI[0], v},
   Do[v = tm[[3]] /. bx["vals"];
    If[! (exactIvQ[v] || Head[v] === Integer || Head[v] === Rational), Print["evalCM: not an exact interval: ", Short[v, 3]]; Abort[]];
    acc = ivR[acc + monoIv[bx, tm[[1]], tm[[2]]] v], {tm, cm["terms"]}];
   acc];
(* numerical value of a compiled margin at given t and numerical D (sanity only) *)
numCM[cm_, t_, sv_, Dn_] := Total[Map[t^#[[1]] sv^#[[2]] (#[[3]] /. Join[{pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]},
        Table[dx[j] -> Re[Dn[[j]]], {j, 8}], Table[dy[j] -> Im[Dn[[j]]], {j, 8}]]) &, cm["terms"]]];

(* ============================== certification on boxes ============================== *)
lbOf[F_Interval, sg_] := If[sg == 1, Min[F], -Max[F]];
certBox[cond_, bx_] := Catch[Module[{best = -Infinity, bestRel = None},
    Do[Module[{F = evalCM[a["cm"], bx], sgs},
       sgs = If[a["sg"] == 0, {1, -1}, {a["sg"]}];
       Do[Module[{lb = lbOf[F, sg]},
          If[lb > 0, Throw[<|"ok" -> True, "lb" -> lb, "rel" -> a["rel"], "sg" -> sg|>]];
          If[lb > best, best = lb; bestRel = a["rel"]]], {sg, sgs}]], {a, cond["alts"]}];
    <|"ok" -> False, "lb" -> best, "rel" -> bestRel, "sg" -> 0|>]];
certCover[cond_, T1_, maxD_] := Module[{pieces = {}, fails = {}, rec, tail},
   rec[ta_, tb_, d_] := Module[{r = certBox[cond, mkBox[ta, tb]]},
      If[r["ok"], AppendTo[pieces, {ta, tb, d, r["lb"], r["rel"], r["sg"]}],
       If[d < maxD, rec[ta, (ta + tb)/2, d + 1]; rec[(ta + tb)/2, tb, d + 1], AppendTo[fails, {ta, tb, d, r["lb"]}]]]];
   Do[rec[g, g + 1/2, 0], {g, 5, T1 - 1/2, 1/2}];
   tail = certBox[cond, mkBox[T1, Infinity]];
   <|"pieces" -> SortBy[pieces, First], "fails" -> fails, "tail" -> tail|>];
tilesQ[pc_, a_, b_] := pc =!= {} && pc[[1, 1]] == a && pc[[-1, 2]] == b && AllTrue[Range[Length[pc] - 1], pc[[#, 2]] == pc[[# + 1, 1]] &];

(* ============================== leading data, comparison of leading Re ============================== *)
leadRe[{j_Integer, n_Integer}] := {Lv[[j]], lvec[[j]]};
leadRe[{"far", k0_Integer}] := {Lv[[5]], lvec[[5]] + {1, 0, 2}};
leadY[{j_Integer, n_Integer}] := yOf[j] + 2 n;
leadY[{"far", k0_Integer}] := k0;
logSgn[a_] := Sign[2^a[[1]] 3^a[[2]] 5^a[[3]] - 1];
cmpRe[x_, y_] := Module[{a = leadRe[x], b = leadRe[y]}, If[a[[1]] != b[[1]], Sign[a[[1]] - b[[1]]], logSgn[a[[2]] - b[[2]]]]];
idLab[{j_Integer, n_Integer}] := {labs[[j]], n};
idLab[{"far", k0_Integer}] := {"far", k0};
idStr[{j_Integer, n_Integer}] := "(" <> labs[[j]] <> "," <> ToString[n] <> ")";
idStr[{"far", k0_Integer}] := "far";
