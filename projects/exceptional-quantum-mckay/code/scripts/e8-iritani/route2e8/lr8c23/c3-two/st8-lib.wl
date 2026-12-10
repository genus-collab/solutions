(* ::Package:: *)
(* st8-lib.wl -- agent c3-two, E8 stage C3 (workflow lr8c23): library of the SECOND, INDEPENDENT certificate of the stability
   conditions (A), (B0), (B1) (every own-start pair included), (B2) and the start conditions (S4) of the nine canonical strings of
   E8 for all t >= 5 (the E8 analogue of thm:E6Istab).  ASCII only.  Written for this stage; the architecture follows the E7 role
   c3-two (P/work/route2e7/lr7c23/c3-two, read for the method); the folder of the E8 c3-one was NOT read.

   Arithmetic: Mathematica Interval objects with EXACT rational end points, rounded outward to the grid 2^-200 (rd); a complex
   number is a rectangle {re, im} of two real intervals.  No floating-point number enters a decision.
   Constants (this file's own series, explicit remainders):
     pi    = 48 atan(1/18) + 32 atan(1/57) - 20 atan(1/239) (Gauss), alternating-series brackets;
     log 2 = sum_k 1/(k 2^k), log(3/2) = sum_k 1/(k 3^k), log(5/4) = sum_k 1/(k 5^k) (Mercator, positive terms, geometric tails);
       log 3 = log 2 + log(3/2), log 5 = 2 log 2 + log(5/4);
     e^{i pi k/60} = e^{i 18 m deg} e^{i 15 n deg} (m = k mod 5, 3k = 18 m + 15 n) with the exact radicals
       cos 15 = (sqrt 6 + sqrt 2)/4, sin 15 = (sqrt 6 - sqrt 2)/4, sin 18 = (sqrt 5 - 1)/4, cos 18 = sqrt(10 + 2 sqrt 5)/4,
       cos 36 = (1 + sqrt 5)/4, sin 36 = sqrt(10 - 2 sqrt 5)/4, cos 30 = sqrt 3/2, cos 45 = sqrt 2/2 (ONE rectangle product per phase),
       square roots by Newton's method on integers (exact floor square roots);
     e^{-x} = 1/e^x, e^x by its positive Taylor series with the tail bound x^(K+1)/(K+1)! / (1 - x/(K+2)).
   Positions (C1 enclosure lemma + the hypothesis N): ell_j = L_j t + l_j + i pi y_j + d_j, d_j = psi_j + theta_j, |theta_j| <= E_j(t)
     (t >= 5); D_j := d_j/s^{o_j} lies in the complex rectangle H_j(S) + [-e_j, e_j]^2 of each box, H_j = psi_j/s^{o_j}.
   Normalisation: every margin is expanded EXACTLY as a polynomial in t, s, pi, log 2, log 3, log 5, Re D_j, Im D_j; its weight t^k s^m
     is the dominant monomial (m = the minimal s-power, k = the maximal t-power at it); F = margin/(t^k s^m) = sum t^p s^q coef_{p,q};
     each t^p s^q is enclosed DIRECTLY on the box. *)

$HistoryLength = 0;
PROJ = Global`pkgVProj;
fDef = PROJ <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
fAnchor = PROJ <> "/cluster/e8-track-final/e8-track-survey/CODE-SHA256SUMS.txt";
fEnc = PROJ <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m";
fEncC = PROJ <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m";
fCor = PROJ <> "/work/route2e8/lr8/a1/e8-corners.m";
fGeo = PROJ <> "/work/route2e8/lr8/b2/data/b2-geom.m";
fSkel = PROJ <> "/work/route2e8/lr8/b2/data/b2-skeleton.txt";
fEv = PROJ <> "/work/route2e8/lr8/b2/data/b2-events.txt";
fTruth = PROJ <> "/work/route2e8/lr8c1/c1-asm/data/steps156-c-truth.m";
shaDef = "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0";
shaAnchor = "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557";
shaEnc = "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d";
shaEncC = "120d2e875323eeb9035d3cbdc3c3d5ba03edf321b32a76b819327764b1e82d62";
shaCor = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
shaGeo = "3b232e186c5779a913b6934077a387d52477d73662c74b9f9f91210e558fb7d1";
shaSkel = "d29ae57ce65c9e3ffccea69c9bc7b49d02a2146bbe977bf2d32859e50d6562cf";
shaEv = "89e30c984781f6413f63bb38a9d2a0a08aa81e6c6ab9e74d8d0d79559754036c";
shaTruth = "4759de4330ba1cc1690568f7a09e1d57c4d56e356659ae951ae5edd861848bb1";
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
nd[x_List, k_: 6] := Map[nd[#, k] &, x];
nd[x_?NumericQ, k_: 6] := Module[{v = N[x, k + 10]}, If[v == 0, "0", ToString[CForm[N[v, k]]]]];
nd[x_, k_: 6] := ToString[x, InputForm];

(* ============================== real intervals, grid 2^-200 ============================== *)
$B = 200; $G = 2^$B;
lo[x_] := Floor[x $G]/$G;
hi[x_] := Ceiling[x $G]/$G;
rd[x_Interval] := Interval[{lo[Min[x]], hi[Max[x]]}];
rd[x_Integer | x_Rational] := Interval[{lo[x], hi[x]}];
pI[x_] := Interval[{x, x}];
amax[x_Interval] := Max[Abs[Min[x]], Abs[Max[x]]];
exactIvQ[x_] := Head[x] === Interval && Length[x] == 1 && AllTrue[First[x], (Head[#] === Integer || Head[#] === Rational) &];
inIv[x_Interval, v_] := Min[x] <= v <= Max[x];

(* floor square root by Newton's method on integers, started above the root *)
isqrtN[n_Integer] := Module[{x, y},
   If[n < 0, Print["isqrtN: negative"]; Abort[]];
   If[n < 2, Return[n]];
   x = 2^Ceiling[BitLength[n]/2];
   While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrtN failed"]; Abort[]];
   x];
$SB = 224;
sqDn[q_] := isqrtN[Floor[q 4^$SB]]/2^$SB;
sqUp[q_] := (isqrtN[Ceiling[q 4^$SB]] + 1)/2^$SB;
sqrtIv[x_Interval] := (If[Min[x] < 0, Print["sqrtIv: negative"]; Abort[]]; rd[Interval[{sqDn[Min[x]], sqUp[Max[x]]}]]);

(* ============================== complex rectangles ============================== *)
cZ = {pI[0], pI[0]};
cPt[z_] := {rd[Re[z]], rd[Im[z]]};
cAdd[{a_, b_}, {c_, d_}] := {a + c, b + d};
cSub[{a_, b_}, {c_, d_}] := {a - c, b - d};
cMul[{a_, b_}, {c_, d_}] := {rd[a c - b d], rd[a d + b c]};
cSc[{a_, b_}, x_] := {rd[x a], rd[x b]};
cAbsHi[{a_, b_}] := hi[sqUp[amax[a]^2 + amax[b]^2]];
inRect[{a_, b_}, z_] := inIv[a, Re[z]] && inIv[b, Im[z]];

(* ============================== constants ============================== *)
atanBr[x_, K_] := Module[{S = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, K}], e = x^(2 K + 3)/(2 K + 3)}, Interval[{S - e, S + e}]];
piI = rd[48 atanBr[1/18, 40] + 32 atanBr[1/57, 30] - 20 atanBr[1/239, 20]];
mercI[m_, K_] := Module[{S = Sum[1/(k m^k), {k, 1, K}], tl = m/((K + 1) (m - 1) m^(K + 1))}, Interval[{S, S + tl}]];
lg2I = rd[mercI[2, 230]];
lg3I = rd[lg2I + mercI[3, 150]];
lg5I = rd[2 lg2I + mercI[5, 100]];
r2I = sqrtIv[pI[2]]; r3I = sqrtIv[pI[3]]; r5I = sqrtIv[pI[5]]; r6I = sqrtIv[pI[6]];
c15I = rd[(r6I + r2I)/4]; s15I = rd[(r6I - r2I)/4];
c30I = rd[r3I/2]; s30I = pI[1/2];
c45I = rd[r2I/2];
s18I = rd[(r5I - 1)/4]; c18I = sqrtIv[rd[(10 + 2 r5I)/16]];
c36I = rd[(1 + r5I)/4]; s36I = sqrtIv[rd[(10 - 2 r5I)/16]];
e18Tab = {{pI[1], pI[0]}, {c18I, s18I}, {c36I, s36I}, {s36I, c36I}, {s18I, c18I}};       (* e^{i 18 m deg}, m = 0..4 *)
e15Base = {{pI[1], pI[0]}, {c15I, s15I}, {c30I, s30I}, {c45I, c45I}, {s30I, c30I}, {s15I, c15I}};   (* e^{i 15 n deg}, n = 0..5 *)
e15[n_Integer] := Module[{n0 = Mod[n, 24], z},
   z = e15Base[[Mod[n0, 6] + 1]];
   Do[z = {-z[[2]], z[[1]]}, {Quotient[n0, 6]}];     (* multiplication by i, exact *)
   z];
ph60[k_Integer] := Module[{m = Mod[k, 5], n},
   n = (3 k - 18 m)/15;
   If[! IntegerQ[n], Print["ph60: not integral"]; Abort[]];
   If[m == 0, e15[n], cMul[e18Tab[[m + 1]], e15[n]]]];
phTab = Table[ph60[k], {k, 0, 119}];
phR[q_] := Module[{k = 60 q}, If[! IntegerQ[k], Print["phR: not in Z/60: ", q]; Abort[]]; phTab[[Mod[k, 120] + 1]]];
expPos[x_] := Module[{K = 8, T, R},
   If[! (x >= 0 && (IntegerQ[x] || Head[x] === Rational)), Print["expPos: bad argument"]; Abort[]];
   If[x == 0, Return[Interval[{1, 1}]]];
   While[K + 2 <= 2 x || x^(K + 1)/(K + 1)! >= 2^-240, K++];
   T = Sum[x^k/k!, {k, 0, K}]; R = x^(K + 1)/(K + 1)!/(1 - x/(K + 2));
   Interval[{T, T + R}]];
expNeg[x_] := expNeg[x] = Module[{E1 = expPos[x]}, rd[Interval[{1/Max[E1], 1/Min[E1]}]]];

(* g(z) = Log(1 + z)/z on a rectangle with |z| <= rho < 1/2: Horner sum of the first K + 1 terms, tail rho^(K+1)/((K+2)(1-rho)) *)
gRect[z_] := Module[{rho = cAbsHi[z], K, acc, tl},
   If[! (rho < 1/2), Print["gRect: |z| too large: ", N[rho]]; Abort[]];
   K = If[rho == 0, 0, Ceiling[240/(-Log2[N[rho, 30]])] + 1];
   acc = cPt[(-1)^K/(K + 1)];
   Do[acc = cAdd[cPt[(-1)^k/(k + 1)], cMul[z, acc]], {k, K - 1, 0, -1}];
   tl = hi[rho^(K + 1)/((K + 2) (1 - rho))];
   {rd[acc[[1]] + Interval[{-tl, tl}]], rd[acc[[2]] + Interval[{-tl, tl}]]}];

(* ============================== the E8 data in tracker order (typed here; checked against the C1 file and the corner table) ============================== *)
labs = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
corn = {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"};
model = {"C", "A4", "A2", "A3", "A1", "A2", "A1", "A1", "C"};
Lv = {199, 210, 204, 206, 202, 203, 200, 201, 199};
lvec = {{0, 0, 0}, {8, 0, -5}, {2, -3, 0}, {-8, 3, 0}, {-2, 0, 0}, {2, -3, 0}, {-2, 0, 0}, {-2, 0, 0}, {0, 0, 0}};   (* log|lambda*| on (log 2, log 3, log 5) *)
phq = {-113/12, -119/12, -191/20, -587/60, -142/15, -289/30, -569/60, -19/2, -113/12};     (* phaseOverPi *)
argq = {0, 0, 0, 1, 1, 0, 1, 1, 0};                                                        (* arg lambda*/pi *)
hypN = {0, 8, 7, 7, 7, 8, 7, 7, 7};                                                        (* THE HYPOTHESIS (stage C2) *)
curN = hypN;
yOf[j_] := phq[[j]] + argq[[j]] + 2 curN[[j]];
sigC = {1, 0, 0, 0, 0, 0, 0, 0, -1};                                                       (* C+: 2 Log(1 + r), C-: 2 Log(1 - r) *)
gTyped = {5/2, 2, 3, 2, 4, 2, 2, 2, 5/2};
marks = {2, 4, 6, 5, 4, 3, 2, 3}; ddv = {2, 1, 1, 2, 1, 1, 1, 3};
cQ0 = {rr (qq[2] + qq[4] + qq[8]), -5 qq[7]/4, -3 qq[1]/2, -4 qq[6]/3 - 3 qq[7]/4, -2 qq[8],
   -3 qq[5]/2 - 2 qq[6]/3, -qq[1]/2 - 2 qq[2], -2 qq[4] - qq[5]/2, -rr (qq[2] + qq[4] + qq[8])};
cQ = cQ0;
(* c_j along the path: terms {coef, q, e} meaning coef e^{i pi q} s^e (Q_k = e^{i pi marks_k/60} s^(2 dd_k), r = e^{i pi/20} s) *)
cTermsOf[cexpr_] := Map[Function[ru, Module[{ev = ru[[1]]}, {ru[[2]], Take[ev, 8] . marks/60 + 3 ev[[9]]/60, Take[ev, 8] . (2 ddv) + ev[[9]]}]],
    CoefficientRules[Expand[cexpr], Join[Array[qq, 8], {rr}]]];
setCTerms[] := (cTerms = Table[cTermsOf[cQ[[j]]], {j, 9}];
   oo = Table[If[model[[j]] === "C", 1, Min[cTerms[[j]][[All, 3]]]], {j, 9}]);
setCTerms[];

(* ============================== H_j = psi_j/s^{o_j} on an s-interval S >= 0 ============================== *)
sPow[S_Interval, k_Integer] := If[k == 0, pI[1], If[k < 0, Print["sPow: negative power"]; Abort[], rd[Interval[{Min[S]^k, Max[S]^k}]]]];
termsRect[tl_, S_, shift_] := Fold[cAdd, cZ, Map[cSc[cSc[phR[#[[2]]], #[[1]]], sPow[S, #[[3]] - shift]] &, tl]];
Hrect[j_, S_] := Module[{ct = termsRect[cTerms[[j]], S, oo[[j]]], cc = termsRect[cTerms[[j]], S, 0], main},
   main = cMul[ct, gRect[cc]];
   If[model[[j]] =!= "C", main,
    Module[{sg = sigC[[j]], rI = cSc[phR[1/20], S]},
     cAdd[cSc[cMul[phR[1/20], gRect[cSc[rI, sg]]], 2 sg], main]]]];

(* ============================== the enclosure polynomials (C1 file of record) ============================== *)
encData = Global`pkgGet[fEnc];
epRules = Table[CoefficientRules[encData["bounds"][labs[[j]]]["Epoly"], {Global`s}], {j, 9}];
EhatUp[j_, shi_] := hi[Total[Map[#[[2]] shi^(#[[1, 1]] - oo[[j]]) &, epRules[[j]]]]];

(* ============================== boxes ============================== *)
noPsi = False;
mkBoxRaw[ta_, tb_] := Module[{slo, shi, S, H, ee, vals},
   If[! (ta >= 5), Print["mkBox: ta < 5"]; Abort[]];
   shi = Max[expNeg[ta/2]];
   slo = If[tb === Infinity, 0, Min[expNeg[tb/2]]];
   S = Interval[{slo, shi}];
   H = If[noPsi, Table[cZ, {9}], Table[Hrect[j, S], {j, 9}]];
   ee = Table[EhatUp[j, shi], {j, 9}];
   vals = Join[{pp -> piI, lg2 -> lg2I, lg3 -> lg3I, lg5 -> lg5I},
     Table[dx[j] -> rd[H[[j, 1]] + Interval[{-ee[[j]], ee[[j]]}]], {j, 9}],
     Table[dy[j] -> rd[H[[j, 2]] + Interval[{-ee[[j]], ee[[j]]}]], {j, 9}]];
   <|"ta" -> ta, "tb" -> tb, "slo" -> slo, "shi" -> shi, "S" -> S, "H" -> H, "E" -> ee, "vals" -> Dispatch[vals], "valList" -> vals|>];
mkBox[ta_, tb_] := mkBox[ta, tb] = mkBoxRaw[ta, tb];
monoIv[bx_, p_, q_] := Module[{ta = bx["ta"], tb = bx["tb"], tp},
   Which[p == 0 && q == 0, pI[1],
    tb === Infinity,
     If[q == 0, If[p > 0, Print["monoIv: t^p unbounded on the tail"]; Abort[]]; Interval[{0, hi[ta^p]}],
      If[p > 0 && ta < 2 p/q, Print["monoIv: tail not monotone"]; Abort[]]; Interval[{0, hi[ta^p bx["shi"]^q]}]],
    True,
     tp = If[p >= 0, {ta^p, tb^p}, {tb^p, ta^p}];
     Interval[{lo[tp[[1]] bx["slo"]^q], hi[tp[[2]] bx["shi"]^q]}]]];

(* ============================== positions and margins ============================== *)
lgs = {lg2, lg3, lg5};
atoms = Join[{tt, ss, pp, lg2, lg3, lg5}, Array[dx, 9], Array[dy, 9]];
posP[{j_Integer, n_Integer}] := {Lv[[j]] tt + lvec[[j]] . lgs + ss^oo[[j]] dx[j], pp (yOf[j] + 2 n) + ss^oo[[j]] dy[j]};
posP[{"far", k0_Integer}] := {Lv[[2]] tt + (lvec[[2]] + {1, 0, 2}) . lgs + ss^oo[[2]] dx[2], pp k0};   (* log 50 + Re ell_2 + i pi k0 *)
reMC[{a1_, b1_}, {a2_, b2_}] := a1 a2 + b1 b2;      (* Re[(a1 + i b1) conj(a2 + i b2)] *)
imMC[{a1_, b1_}, {a2_, b2_}] := b1 a2 - a1 b2;      (* Im[(a1 + i b1) conj(a2 + i b2)] *)
mC[o_, a_, b_] := imMC[posP[o] - posP[a], posP[b] - posP[a]];     (* crossing function c *)
mFb[o_, a_, b_] := reMC[posP[o] - posP[a], posP[b] - posP[a]];    (* foot f *)
mFa[o_, a_, b_] := reMC[posP[o] - posP[b], posP[b] - posP[a]];    (* f - l *)
mT[p_, v_, w_] := imMC[posP[w] - posP[v], posP[v] - posP[p]];     (* turn *)
mRe[a_, b_] := (posP[b] - posP[a])[[1]];                           (* Re(B - A) *)
mIm[a_, b_] := (posP[b] - posP[a])[[2]];                           (* Im(B - A) *)

compileM[expr_] := Module[{e = Expand[expr], cr, m, k},
   If[e === 0, Return[<|"ok" -> False, "why" -> "identically zero"|>]];
   If[! PolynomialQ[e, atoms], Return[<|"ok" -> False, "why" -> "not a polynomial in the atoms"|>]];
   cr = CoefficientRules[e, {tt, ss}];
   m = Min[cr[[All, 1, 2]]];
   k = Max[Select[cr, #[[1, 2]] == m &][[All, 1, 1]]];
   <|"ok" -> True, "k" -> k, "m" -> m, "terms" -> Map[{#[[1, 1]] - k, #[[1, 2]] - m, #[[2]]} &, cr]|>];
evalCM[cm_, bx_] := Module[{acc = pI[0], v},
   Do[v = tm[[3]] /. bx["vals"];
    If[! (exactIvQ[v] || Head[v] === Integer || Head[v] === Rational), Print["evalCM: not an exact interval: ", Short[v, 3]]; Abort[]];
    acc = rd[acc + monoIv[bx, tm[[1]], tm[[2]]] v], {tm, cm["terms"]}];
   acc];
numCM[cm_, t_, sv_, Dn_] := Total[Map[t^#[[1]] sv^#[[2]] (#[[3]] /. Join[{pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]},
        Table[dx[j] -> Re[Dn[[j]]], {j, 9}], Table[dy[j] -> Im[Dn[[j]]], {j, 9}]]) &, cm["terms"]]];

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

(* ============================== leading data ============================== *)
leadRe[{j_Integer, n_Integer}] := {Lv[[j]], lvec[[j]]};
leadRe[{"far", k0_Integer}] := {Lv[[2]], lvec[[2]] + {1, 0, 2}};
leadY[{j_Integer, n_Integer}] := yOf[j] + 2 n;
leadY[{"far", k0_Integer}] := k0;
logSgn[a_] := Sign[2^a[[1]] 3^a[[2]] 5^a[[3]] - 1];
cmpRe[x_, y_] := Module[{a = leadRe[x], b = leadRe[y]}, If[a[[1]] != b[[1]], Sign[a[[1]] - b[[1]]], logSgn[a[[2]] - b[[2]]]]];
idLab[{j_Integer, n_Integer}] := {labs[[j]], n};
idLab[{"far", k0_Integer}] := {"far", k0};
idStr[{j_Integer, n_Integer}] := "(" <> labs[[j]] <> "," <> ToString[n] <> ")";
idStr[{"far", k0_Integer}] := "far";
