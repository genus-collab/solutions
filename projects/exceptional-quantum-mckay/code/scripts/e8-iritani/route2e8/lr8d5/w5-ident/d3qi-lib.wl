(* d3qi-lib.wl -- agent d3-quint (E8 large radius, stage D part 1, workflow lr8d4), 16 Oct 2026.
   Local bounds at the two lower corners of the QUINTIC arm {4,5,6,7} of E8: E4&E5 (level 201, A1, collision f4 = f5) and
   E5&E6 (level 203, A2, collision f3 = f4).  The E8 port of E7's d3-quart (P/work/route2e7/lr7d4/d3-quart/d3q-lib.wl): the monotone
   majorant language and its box evaluator are copied verbatim from there; the data loading follows LR8C1/c1-quint (c1qi-lib.wl).
   Everything used in a proof is EXACT (symbolic identities, exact rationals with outward rounding); floating point appears only in
   the sanity part (numEnv, numBaseNode, numE45, numE56) and in printing.

   Inputs (read only):
     P/scripts/data/e8/e8-group-data.m          (Cartan matrix, marks)
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  (the Levi forms S_i = s_i + R_i of agent lr; the identities are LR8/a1's L2 and c1-pre)
   Conventions (LR8/a1/REPORT.txt 2.2, LR8C1/c1-quint REPORT section 0): project labelling of E8 (chain 1-..-7, node 8 on 3); X(t) = xi + t d,
     d = (2,1,1,2,1,1,1,3), Q_k = e^{pi i marks_k/60} delta^{d_k}, delta = e^{-t}: |Q_k| = delta^{d_k} EXACTLY along the path.
     Base unknowns (S-index 1, 2, 4, 5, 6, 7, 8) = (A1, A2, B4, B3, B2, B1, G) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS); Uu := 1/w3.
     Base system: base_j = sigma_{i_j} - R_{i_j}(base, Uu);  node: lambda_C = sigma_3 - w3 - R_3(base, Uu).
     Quintic arm: f_i = B1 v_i, v_i the roots of P(v) = v^5 - v^4 + a v^3 - b v^2 + c v - e, a = Q7 B2/B1^2, b = k6 a^2, c = k5 k6^2 a^3,
       e = bt k5^2 k6^3 a^4, k6 = Q6 B3 B1/B2^2, k5 = Q5 B4 B2/B3^2, bt = Q4 w3 B3/B4^2 (d3qi-a A1).
     lambda := Lambda/kappa_p = M_p lambda_C with M_p = Q4 (E4&E5), Q4 Q5^2 (E5&E6); y := |lambda|; offset off := log(y)/t = L - L_p.

   THE MONOTONE MAJORANT LANGUAGE (verbatim from E7 d3q-lib.wl).  A majorant is an expression in the symbols dl (= delta) and yy (= y)
     built ONLY from non-negative rationals, Plus, Times, Power[e, n] (n a positive integer), monomials dl^al yy^be (al, be rational), and
     the increasing heads inv1m[e] = 1/(1 - e), phiF[e] = e/(1 - e) (e < 1), invSqrt1m[e] = 1/sqrt(1 - e) (e < 1), opsInv[e] = 1/(1 + sqrt(1 - e))
     (e <= 1), sqrtU[e] = sqrt(e), cbrtU[e] = e^(1/3), maxF, minF, expF[e] = e^e, nlog1m[e] = -log(1 - e) (e < 1; |Log(1 + z)| <= -log(1 - |z|)
     for |z| < 1), and node references nd[name] (defined by ndDef[name]: a DAG).
   Every such expression is a non-decreasing function of each of its monomials.  supB[e, reg] returns an exact rational upper bound of
   the supremum over the region {t >= tD, off in [lo, hi]} (or a threshold region): every monomial dl^al yy^be = e^{-(al - be off) t} is
   bounded by its own supremum, which is attained at t = tD and an end of the piece once al - be off >= 0 at both ends (checked; the
   monomial is then non-increasing in t at every offset of the piece); the operations are evaluated with outward rounding; anything
   outside the language aborts. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lrDir = projDir <> "/work/route2e8/s0/lr";
lr8Dir = projDir <> "/work/route2e8/lr8";
lr8c1Dir = projDir <> "/work/route2e8/lr8c1";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
gd8 = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
Cart = "Cart" /. gd8; marks = "marks" /. gd8;
fw = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
QQ = Array[Qv, 8];

(* Weyl orbits (root coordinates); verbatim from LR8C1/c1-quint/scripts/c1qi-lib.wl orbitRoot (itself from LR8/a1 a1-lib.wl) *)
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
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
(* the exponent vectors omega_i - omega of the terms of sigma_i = S_i(Q, w = 1) (coefficient 1 each); delta-orders (omega_i - omega).d *)
mOf[i_] := mOf[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitRoot[i]];
hOf[i_] := hOf[i] = mOf[i] . dd;
(* majorant of |sigma_i - 1| as a polynomial in dl (all coefficients positive integers; |Q^m| = dl^(m.d) exactly along the path) *)
sigMaj[i_] := sigMaj[i] = Total[KeyValueMap[#2 dl^#1 &, KeyDrop[Counts[hOf[i]], 0]]];
(* the terms of sigma_i of delta-order 1 (exponent vectors) *)
sigOrder1[i_] := Select[mOf[i], (# . dd) == 1 &];

(* ---------------- the Levi forms (agent lr, read only) ---------------- *)
leviFile[i_] := lrDir <> "/data/e8-levi-" <> ToString[i] <> ".m";
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[leviFile[i]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};      (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
Rpoly = Table[Expand[leviR[i] /. W3 -> 1/Uu], {i, 8}];          (* polynomials in Uu = 1/w3 *)
allV = Join[baseSyms, {Uu}, QQ];
rRules = Table[CoefficientRules[Rpoly[[i]], allV], {i, 8}];

(* ---------------- exact rational helpers (outward rounding) [verbatim from E7 d3q-lib.wl] ---------------- *)
rUp[x_] := Which[x == 0, 0, x < 0, Print["rUp: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(28 - e)]/10^(28 - e)]];
rDown[x_] := Which[x == 0, 0, x < 0, Print["rDown: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Floor[x 10^(28 - e)]/10^(28 - e)]];
isqrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 2, Return[n, Module]]; x = 2^Ceiling[BitLength[n]/2]; While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrtN self-check failed"]; Abort[]]; x];
icbrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 8, Return[If[n == 0, 0, 1], Module]]; x = 2^Ceiling[BitLength[n]/3 + 1]; While[True, y = Quotient[2 x + Quotient[n, x^2], 3]; If[y >= x, Break[]]; x = y];
   While[x^3 > n, x--]; While[(x + 1)^3 <= n, x++]; x];
rootScale = 10^30;
sqrtUp[r_] := If[r == 0, 0, (isqrtN[Ceiling[r rootScale^2]] + 1)/rootScale];          (* >= Sqrt[r] *)
sqrtLo[r_] := isqrtN[Floor[r rootScale^2]]/rootScale;                                  (* <= Sqrt[r] *)
cbrtUp[r_] := If[r == 0, 0, (icbrtN[Ceiling[r rootScale^3]] + 1)/rootScale];          (* >= r^(1/3) *)
expLoPos[u_] := expLoPos[u] = Module[{m = 0, v, lo}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   lo = rDown[Sum[v^j/j!, {j, 0, 40}]]; Do[lo = rDown[lo^2], {m}]; lo];               (* <= e^u, u >= 0 *)
expHiPos[u_] := expHiPos[u] = Module[{m = 0, v, hi}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   hi = rUp[Sum[v^j/j!, {j, 0, 40}] + 2 v^41/41!]; Do[hi = rUp[hi^2], {m}]; hi];       (* >= e^u, u >= 0 *)
expUp[u_] := If[u >= 0, expHiPos[u], rUp[1/expLoPos[-u]]];                             (* >= e^u *)
expLo[u_] := If[u >= 0, expLoPos[u], rDown[1/expHiPos[-u]]];                           (* <= e^u *)
nlog1mUp[v_] := Module[{p = 1, s = 0, k = 0, tail},
   If[v == 0, Return[0, Module]];
   While[True, k++; p = rUp[p v]; s = rUp[s + rUp[p/k]];
    tail = rUp[rUp[p v]/((k + 1) (1 - v))];
    If[tail <= 10^-25 s || k >= 4000, Break[]]];
   rUp[s + tail]];
powUp[kap_, be_] := Module[{p = Numerator[be], q = Denominator[be]},
   Which[q == 1, kap^p, q == 2, If[p > 0, sqrtUp[kap^p], rUp[1/sqrtLo[kap^(-p)]]],
    q == 3, If[p > 0, cbrtUp[kap^p], Print["powUp: unsupported"]; Abort[]], True, Print["powUp: unsupported exponent ", be]; Abort[]]];

(* ---------------- the monotone majorant language [verbatim from E7 d3q-lib.wl] ---------------- *)
supVerbose = False;
failInv[msg___] := (If[supVerbose, Print[msg]]; Throw[$Failed, "invalid"]);
monoSup[c_, al_, be_, reg_] := Module[{tD = reg["tD"], lo = reg["lo"], hi = reg["hi"], ex, val},
   If[! (c >= 0), Print["monoSup: negative coefficient ", c]; Abort[]];
   If[c == 0, Return[0, Module]];
   Which[
    be == 0, If[al < 0, Print["monoSup: negative dl-exponent ", al]; Abort[]]; rUp[c expUp[-al tD]],
    be > 0,
     Which[hi[[1]] === "off",
      ex = al - be hi[[2]]; If[ex < 0, failInv["monoSup: monomial dl^", al, " yy^", be, " NOT non-increasing in t at the upper end ", hi]];
      If[lo[[1]] === "off" && al - be lo[[2]] < 0, failInv["monoSup: monomial fails at the lower end"]];
      rUp[c expUp[-ex tD]],
      hi[[1]] === "thr",
      ex = al - hi[[2]] be; If[ex < 0, failInv["monoSup: monomial dl^", al, " yy^", be, " not dominated by the upper threshold ", hi]];
      rUp[c powUp[hi[[3]], be] expUp[-ex tD]]],
    be < 0,
     Which[lo[[1]] === "off",
      ex = al - be lo[[2]]; If[ex < 0, failInv["monoSup: monomial dl^", al, " yy^", be, " NOT non-increasing in t at the lower end ", lo]];
      If[hi[[1]] === "off" && al - be hi[[2]] < 0, failInv["monoSup: monomial fails at the upper end"]];
      rUp[c expUp[-ex tD]],
      lo[[1]] === "thr",
      ex = al - lo[[2]] (-be); If[ex < 0, failInv["monoSup: monomial dl^", al, " yy^", be, " not dominated by the lower threshold ", lo]];
      rUp[c powUp[lo[[3]], -be] expUp[-ex tD]]]]];
monoPart[f_] := Which[
   NumericQ[f], {f, 0, 0, {}},
   f === dl, {1, 1, 0, {}}, f === yy, {1, 0, 1, {}},
   MatchQ[f, Power[dl, _]], {1, f[[2]], 0, {}}, MatchQ[f, Power[yy, _]], {1, 0, f[[2]], {}},
   True, {1, 0, 0, {f}}];
supCache = <||>;
supB[e_, reg_] := Module[{key = {e, reg}}, If[KeyExistsQ[supCache, key], supCache[key], supCache[key] = supB0[e, reg]]];
supB0[e_, reg_] := Module[{v, fs, parts, c, al, be, others, a},
   Which[
    NumericQ[e], If[! (Element[e, Rationals] && e >= 0), Print["supB: not a non-negative rational: ", e]; Abort[]]; e,
    Head[e] === nd, supB[ndDef[e[[1]]], reg],
    e === dl || e === yy || MatchQ[e, Power[dl | yy, _]], parts = monoPart[e]; monoSup[1, parts[[2]], parts[[3]], reg],
    Head[e] === Plus, rUp[Total[supB[#, reg] & /@ (List @@ e)]],
    Head[e] === Times,
     fs = monoPart /@ (List @@ e);
     c = Times @@ fs[[All, 1]]; al = Total[fs[[All, 2]]]; be = Total[fs[[All, 3]]]; others = Flatten[fs[[All, 4]], 1];
     If[! (Element[c, Rationals] && c >= 0), Print["supB: bad coefficient in a product: ", c]; Abort[]];
     rUp[monoSup[c, al, be, reg] Times @@ (supB[#, reg] & /@ others)],
    Head[e] === Power,
     If[! (IntegerQ[e[[2]]] && e[[2]] > 0), Print["supB: a non-positive or non-integer power of a non-monomial: ", Short[e, 2]]; Abort[]];
     rUp[supB[e[[1]], reg]^e[[2]]],
    Head[e] === inv1m, v = supB[e[[1]], reg]; If[! (v < 1), failInv["supB: inv1m argument not < 1: ", N[v]]]; rUp[1/(1 - v)],
    Head[e] === phiF, v = supB[e[[1]], reg]; If[! (v < 1), failInv["supB: phiF argument not < 1: ", N[v]]]; rUp[v/(1 - v)],
    Head[e] === invSqrt1m, v = supB[e[[1]], reg]; If[! (v < 1), failInv["supB: invSqrt1m argument not < 1: ", N[v]]]; rUp[1/sqrtLo[1 - v]],
    Head[e] === opsInv, v = supB[e[[1]], reg]; If[! (v <= 1), failInv["supB: opsInv argument not <= 1: ", N[v]]]; rUp[1/(1 + sqrtLo[1 - v])],
    Head[e] === sqrtU, sqrtUp[supB[e[[1]], reg]],
    Head[e] === expF, expUp[supB[e[[1]], reg]],
    Head[e] === nlog1m, v = supB[e[[1]], reg]; If[! (v < 1), failInv["supB: nlog1m argument not < 1: ", N[v]]]; nlog1mUp[v],
    Head[e] === cbrtU, cbrtUp[supB[e[[1]], reg]],
    Head[e] === maxF, Max[supB[#, reg] & /@ (List @@ e)],
    Head[e] === minF, Module[{vs = Select[Catch[supB[#, reg], "invalid"] & /@ (List @@ e), # =!= $Failed &]}, If[vs === {}, failInv["minF: no admissible argument"], Min[vs]]],
    True, Print["supB: expression outside the monotone language: ", Short[e, 3]]; Abort[]]];
supT[e_, reg_] := Catch[supB[e, reg], "invalid"];
dlExpsOK[e_] := Module[{ok = True, walk, seen = <||>},
   walk[x_] := Which[
     NumericQ[x], Null,
     Head[x] === nd, If[! KeyExistsQ[seen, x[[1]]], seen[x[[1]]] = True; walk[ndDef[x[[1]]]]],
     x === dl || x === yy || MatchQ[x, Power[dl | yy, _]], Null,
     Head[x] === Times, Module[{fs = monoPart /@ (List @@ x)}, If[Total[fs[[All, 2]]] < 0, ok = False]; walk /@ Flatten[fs[[All, 4]], 1]],
     True, walk /@ (List @@ x)];
   walk[e]; ok];
numRules = {inv1m[a_] :> 1/(1 - a), phiF[a_] :> a/(1 - a), invSqrt1m[a_] :> 1/Sqrt[1 - a], opsInv[a_] :> 1/(1 + Sqrt[1 - a]),
   sqrtU[a_] :> Sqrt[a], cbrtU[a_] :> a^(1/3), maxF[a__] :> Max[a], minF[a__] :> Min[a], expF[a_] :> Exp[a], nlog1m[a_] :> -Log[1 - a]};
nEvalNode[n_, d_, y_] := nEvalNode[n, d, y] = evalAt[ndDef[n], d, y];
evalAt[e_, d_, y_] := ((e /. nd[n_] :> nEvalNode[n, d, y]) /. {dl -> d, yy -> y}) //. numRules;
nodesOf[e_] := Module[{seen = <||>, order = {}, visit},
   visit[x_] := Scan[Function[nn, If[! KeyExistsQ[seen, nn], seen[nn] = True; visit[ndDef[nn]]; AppendTo[order, nn]]], Cases[{x}, nd[n_] :> n, Infinity]];
   visit[e]; order];

(* ---------------- majorants of the Levi remainders on the base polydisc (E8 port of E7 d3q-lib.wl) ---------------- *)
(* the terms of R_i as {|c|, |base exponent|, Uu-exponent k, delta-exponent n} *)
rTerms[i_] := rTerms[i] = ({Abs[#[[2]]], Total[#[[1, 1 ;; 7]]], #[[1, 8]], #[[1, 9 ;; 16]] . dd} & /@ rRules[[i]]);
assocToExpr[as_Association, Ue_] := Total[KeyValueMap[Function[{nk, c}, c dl^nk[[1]] If[nk[[2]] == 0, 1, Ue^nk[[2]]]], as]];

(* ---------------- majorants of Laurent maps on a polydisc (NEW for E8) ----------------
   expr: a Laurent polynomial in the UNKNOWNS u_j (|u_j - 1| <= r_j, r_j a rational or a language expression < 1) and a polynomial in
   the PARAMETERS p_i, each with a majorant |p_i| <= mono_i * K_i, mono_i a polynomial in dl, yy with non-negative coefficients
   (rational exponents allowed) and K_i a language expression; rational coefficients.  On the polydisc |u^n| <= (1 + r)^n (n >= 0),
   <= (1/(1 - r))^(-n) (n < 0).  lmaj returns sum over the terms of |coef| * Expand[prod mono_i^e_i] * prod K_i^e_i * prod (bounds of
   u^n): an expression of the monotone language bounding |expr| on the polydisc.  lmajD[.., j] bounds |d expr/d u_j| likewise.  The
   monomial parts are multiplied out (Expand) so that every dl-power stays attached to its yy-power (the evaluator needs this). *)
lmTerms[expr_, syms_List] := Module[{e = Expand[expr], ts},
   If[e === 0, Return[{}, Module]];
   ts = If[Head[e] === Plus, List @@ e, {e}];
   Map[Function[tm, Module[{ex = Exponent[tm, #] & /@ syms, c},
      c = tm/(Times @@ (syms^ex));
      If[! (NumericQ[c] && Element[c, Rationals]), Print["lmTerms: non-rational coefficient ", c, " in ", tm]; Abort[]];
      {c, ex}]], ts]];
ubPow[r_, n_] := Which[n == 0, 1, n > 0, (1 + r)^n, True, inv1m[r]^(-n)];
lmaj[expr_, unk_List, par_List] := Module[{syms = Join[unk[[All, 1]], par[[All, 1]]], nu = Length[unk], ts},
   ts = lmTerms[expr, syms];
   If[AnyTrue[ts, Min[#[[2, nu + 1 ;;]]] < 0 &], Print["lmaj: a negative parameter exponent"]; Abort[]];
   Total[Map[Function[tm, Module[{eu = tm[[2, 1 ;; nu]], ep = tm[[2, nu + 1 ;;]]},
       Expand[Abs[tm[[1]]] Times @@ (par[[All, 2]]^ep)] (Times @@ (par[[All, 3]]^ep)) (Times @@ MapThread[ubPow, {unk[[All, 2]], eu}])]], ts]]];
lmajD[expr_, unk_List, par_List, j_] := Module[{syms = Join[unk[[All, 1]], par[[All, 1]]], nu = Length[unk], ts},
   ts = Select[lmTerms[expr, syms], #[[2, j]] != 0 &];
   Total[Map[Function[tm, Module[{eu = tm[[2, 1 ;; nu]], ep = tm[[2, nu + 1 ;;]], eu1},
       eu1 = eu; eu1[[j]] = eu1[[j]] - 1;
       Expand[Abs[tm[[1]] eu[[j]]] Times @@ (par[[All, 2]]^ep)] (Times @@ (par[[All, 3]]^ep)) (Times @@ MapThread[ubPow, {unk[[All, 2]], eu1}])]], ts]]];
(* prod_i (1 + x_i) - 1 written as a sum of products (no subtraction): non-decreasing in every x_i >= 0 *)
prodm1[xs_List] := Total[Times @@@ Rest[Subsets[xs]]];

(* ---------------- numerical fibre (SANITY ONLY, never used in a proof) ---------------- *)
(* sigma_i at Q along the path: sum over the orbit of Q^(omega_i - omega), with the exact phases e^{pi i marks/60} *)
numSigma[t_, prec_] := Module[{Qs = Table[N[Exp[Pi I marks[[k]]/60], prec + 20] Exp[-dd[[k]] SetPrecision[t, prec + 20]], {k, 8}], logQ},
   logQ = Log[Qs];
   <|"Q" -> Qs, "sig" -> Table[Total[Exp[mOf[i] . logQ]], {i, 8}]|>];
xbVars = {xb1, xb2, xb3, xb4, xb5, xb6, xb7}; xqVars = {xq1, xq2, xq3, xq4, xq5, xq6, xq7, xq8};
rFun = Function @@ {Join[xbVars, {xU}, xqVars], Rpoly /. Join[Thread[baseSyms -> xbVars], {Uu -> xU}, Thread[QQ -> xqVars]]};
rNum[env_, base_, U_] := env["rFun"] @@ Join[base, {U}, env["Q"]];
(* SANITY ONLY: the R_i pruned to the monomials of delta-order <= nKeep, nKeep = ceiling((prec + 20) log(10)/t) + 2; the dropped terms are below
   sum |c| (1 + rho)^|a| delta^n Ue^k <= 10^-(prec + 10) at |Uu| <= 4 (the lumped tails of d3qi-maj.wl bound them); not used in any proof *)
rPruned[nKeep_] := rPruned[nKeep] = Table[Module[{cr = Select[rRules[[i]], (#[[1, 9 ;; 16]] . dd) <= nKeep &]}, If[cr === {}, 0, FromCoefficientRules[cr, allV]]], {i, 8}];
numEnv[t_, prec_] := Module[{ns = numSigma[t, prec], nKeep = Ceiling[(prec + 20) Log[10.]/t] + 2},
   <|"t" -> t, "prec" -> prec, "Q" -> ns["Q"], "sig" -> ns["sig"], "nKeep" -> nKeep,
     "rFun" -> (Function @@ {Join[xbVars, {xU}, xqVars], rPruned[nKeep] /. Join[Thread[baseSyms -> xbVars], {Uu -> xU}, Thread[QQ -> xqVars]]})|>];
numBaseNode[env_, lC_] := Module[{B = ConstantArray[1, 7], w3 = -lC, Rv, it = 0, dev = 1, p = env["prec"]},
   B = SetPrecision[B, p + 10]; w3 = SetPrecision[w3, p + 10];
   While[it < 300 && dev > 10^-(p + 5),
    Rv = rNum[env, B, 1/w3];
    dev = Max[Abs[Join[B - (env["sig"][[baseIdx]] - Rv[[baseIdx]]), {(w3 - (env["sig"][[3]] - lC - Rv[[3]]))/lC}]]];
    B = env["sig"][[baseIdx]] - Rv[[baseIdx]]; w3 = env["sig"][[3]] - lC - Rv[[3]]; it++];
   <|"B" -> B, "w3" -> w3, "its" -> it, "dev" -> dev|>];
