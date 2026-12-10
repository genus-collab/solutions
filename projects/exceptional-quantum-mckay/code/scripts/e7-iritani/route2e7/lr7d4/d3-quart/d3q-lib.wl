(* d3q-lib.wl -- agent d3-quart (E7 large radius, stage D part 1, workflow 4), 7 Oct 2026.
   Local bounds at the two lower corners of the QUARTIC arm {4,5,6}: E4&E5 (level 104, A1, chart (d3)) and E5&E6 (level 110, A2,
   chart (d4)).  Shared definitions.  Everything used in a proof is EXACT (symbolic identities, exact rationals with outward
   rounding); floating point appears only in the sanity part (the functions numEnv, rNum, numBaseNode) and in printing.

   Inputs (read only):
     PROJECT/scripts/data/e7/e7-group-data.m, e7-orbits.m   (Cartan matrix, marks, the seven fundamental W-orbits)
     LR7/a1/data/e7-levi.m                                   (the Levi form S_i = s_i + R_i, agent a1 of workflow 1)
   Conventions (LR7/a1/REPORT.txt section 0): x_k = <alpha_k, X>, X = xi + t d, <alpha_k, xi> = -2 pi i marks_k/48, <alpha_k, d> = dd_k,
     Q_k = e^{-x_k} = e^{2 pi i marks_k/48} delta^dd_k, delta = e^{-t}: |Q_k| = delta^dd_k EXACTLY along the path, dd = (1,1,1,2,3,4,5).
     Base unknowns (S-index 1, 2, 4, 5, 6, 7) = (A1, A2, B3, B2, B1, G) = (aS[1], aS[2], bS[3], bS[2], bS[1], gS); Uu := 1/w3.
     Base system: base_j = sigma_{i_j} - R_{i_j}(base, Uu);  node: lambda_C = sigma_3 - w3 - R_3(base, Uu).
     Quartic arm: f1..f4 = B1 v_i, v_i the roots of P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf,
       al2 = Q6 B2/B1^2, al3 = Q6^2 Q5 B3/B1^3 = k5 al2^2 (k5 := Q5 B3 B1/B2^2), bf = Q6^3 Q5^2 Q4 w3/B1^4.
     lambda := Lambda/kappa_p = M_p lambda_C with M_p = Q4 (E4&E5), Q4 Q5^2 (E5&E6); y := |lambda|; offset off := log(y)/t = L - L_p.

   THE MONOTONE MAJORANT LANGUAGE.  A majorant is an expression in the symbols dl (= delta) and yy (= y) built ONLY from
     non-negative rationals, Plus, Times, Power[e, n] (n a positive integer), monomials dl^al yy^be (al, be rational), and the
     increasing heads  inv1m[e] = 1/(1 - e),  phiF[e] = e/(1 - e)  (e < 1),  invSqrt1m[e] = 1/sqrt(1 - e)  (e < 1),
     opsInv[e] = 1/(1 + sqrt(1 - e))  (e <= 1),  sqrtU[e] = sqrt(e),  cbrtU[e] = e^(1/3),  maxF[a, b] = max(a, b),  minF[a, b] = min(a, b),  expF[e] = e^e,
     nlog1m[e] = -log(1 - e) (e < 1; |Log(1 + z)| <= -log(1 - |z|) for |z| < 1), and node references nd[name] (defined by ndDef[name]: a DAG).
   Every such expression is a non-decreasing function of each of its monomials (all operations are non-decreasing in each argument
   on the domain where the heads are defined).  A REGION is a set of (t, y) with t >= tD; supB[e, reg] returns an exact rational
   upper bound of sup over the region, by bounding every monomial by its own supremum (monoSup below) and evaluating the operations
   with outward rounding; it ABORTS on any structure outside the language (a negative coefficient, a negative power of a non-monomial,
   a monomial whose supremum is not attained at the boundary as required).  monoSup: on {t >= tD, off in [lo, hi]} the monomial
   dl^al yy^be = e^{-(al - be off) t}; if al - be off >= 0 at both ends (hence on [lo, hi]) it is non-increasing in t, and its
   supremum is e^{-min(al - be lo, al - be hi) tD}.  Threshold ends: an upper end "dl^a yy <= kap" gives, for be > 0 and al >= a be,
   dl^al yy^be = (dl^a yy)^be dl^(al - a be) <= kap^be e^{-(al - a be) tD}; a lower end "dl^a/yy <= kap" likewise for be < 0. *)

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
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data, Levi form ---------------- *)
gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gdE7; marks = "marks" /. gdE7;
orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
fw = Inverse[Cart];
dd = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];
levE7 = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7};
Rpoly = Table[Expand[levE7["R"][[i]] /. W3 -> 1/Uu], {i, 7}];
sigE7 = Table[Total[(Times @@ (QQ^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];

(* ---------------- exact rational helpers (outward rounding) ---------------- *)
rUp[x_] := Which[x == 0, 0, x < 0, Print["rUp: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(28 - e)]/10^(28 - e)]];
rDown[x_] := Which[x == 0, 0, x < 0, Print["rDown: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Floor[x 10^(28 - e)]/10^(28 - e)]];
(* exact integer square and cube roots (IntegerSqrt does not evaluate in 13.0) *)
isqrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 2, Return[n, Module]]; x = 2^Ceiling[BitLength[n]/2]; While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrtN self-check failed"]; Abort[]]; x];
icbrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 8, Return[If[n == 0, 0, 1], Module]]; x = 2^Ceiling[BitLength[n]/3 + 1]; While[True, y = Quotient[2 x + Quotient[n, x^2], 3]; If[y >= x, Break[]]; x = y];
   While[x^3 > n, x--]; While[(x + 1)^3 <= n, x++]; x];
rootScale = 10^30;
sqrtUp[r_] := If[r == 0, 0, (isqrtN[Ceiling[r rootScale^2]] + 1)/rootScale];          (* >= Sqrt[r] *)
sqrtLo[r_] := isqrtN[Floor[r rootScale^2]]/rootScale;                                  (* <= Sqrt[r] *)
cbrtUp[r_] := If[r == 0, 0, (icbrtN[Ceiling[r rootScale^3]] + 1)/rootScale];          (* >= r^(1/3) *)
(* e^u for rational u: enclosures by the exponential series with an explicit remainder and squaring (lower bounds rounded down,
   upper bounds rounded up after each squaring) *)
expLoPos[u_] := expLoPos[u] = Module[{m = 0, v, lo}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   lo = rDown[Sum[v^j/j!, {j, 0, 40}]]; Do[lo = rDown[lo^2], {m}]; lo];               (* <= e^u, u >= 0 *)
expHiPos[u_] := expHiPos[u] = Module[{m = 0, v, hi}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   hi = rUp[Sum[v^j/j!, {j, 0, 40}] + 2 v^41/41!]; Do[hi = rUp[hi^2], {m}]; hi];       (* >= e^u, u >= 0 *)
expUp[u_] := If[u >= 0, expHiPos[u], rUp[1/expLoPos[-u]]];                             (* >= e^u *)
expLo[u_] := If[u >= 0, expLoPos[u], rDown[1/expHiPos[-u]]];                           (* <= e^u *)
(* -log(1 - v) for rational 0 <= v < 1: upper bound sum_{k<=K} v^k/k + v^(K+1)/((K+1)(1 - v)) (all terms rounded up), K adaptive *)
nlog1mUp[v_] := Module[{p = 1, s = 0, k = 0, tail},
   If[v == 0, Return[0, Module]];
   While[True, k++; p = rUp[p v]; s = rUp[s + rUp[p/k]];
    tail = rUp[rUp[p v]/((k + 1) (1 - v))];
    If[tail <= 10^-25 s || k >= 4000, Break[]]];
   rUp[s + tail]];
(* kap^be for rational kap > 0 and be with denominator 1, 2 or 3: upper bound *)
powUp[kap_, be_] := Module[{p = Numerator[be], q = Denominator[be]},
   Which[q == 1, kap^p, q == 2, If[p > 0, sqrtUp[kap^p], rUp[1/sqrtLo[kap^(-p)]]],
    q == 3, If[p > 0, cbrtUp[kap^p], Print["powUp: unsupported"]; Abort[]], True, Print["powUp: unsupported exponent ", be]; Abort[]]];

(* ---------------- the monotone majorant language ---------------- *)
supVerbose = False;
failInv[msg___] := (If[supVerbose, Print[msg]]; Throw[$Failed, "invalid"]);
(* region: <|"tD" -> tD, "lo" -> {"off", lo} | {"thr", a, kap}, "hi" -> {"off", hi} | {"thr", a, kap}|>
   "thr" lower end: dl^a/yy <= kap;  "thr" upper end: dl^a yy <= kap. *)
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
(* split a Times/Power/symbol into (coefficient, dl-exponent, yy-exponent, other factors) *)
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
(* supT: returns $Failed (instead of aborting) when a head argument reaches its singularity *)
supT[e_, reg_] := Catch[supB[e, reg], "invalid"];
(* every monomial has a non-negative dl-exponent (so the majorant is non-decreasing in delta at fixed y) *)
dlExpsOK[e_] := Module[{ok = True, walk, seen = <||>},
   walk[x_] := Which[
     NumericQ[x], Null,
     Head[x] === nd, If[! KeyExistsQ[seen, x[[1]]], seen[x[[1]]] = True; walk[ndDef[x[[1]]]]],
     x === dl || x === yy || MatchQ[x, Power[dl | yy, _]], Null,
     Head[x] === Times, Module[{fs = monoPart /@ (List @@ x)}, If[Total[fs[[All, 2]]] < 0, ok = False]; walk /@ Flatten[fs[[All, 4]], 1]],
     True, walk /@ (List @@ x)];
   walk[e]; ok];
(* pointwise numerical value (sanity only) *)
numRules = {inv1m[a_] :> 1/(1 - a), phiF[a_] :> a/(1 - a), invSqrt1m[a_] :> 1/Sqrt[1 - a], opsInv[a_] :> 1/(1 + Sqrt[1 - a]),
   sqrtU[a_] :> Sqrt[a], cbrtU[a_] :> a^(1/3), maxF[a__] :> Max[a], minF[a__] :> Min[a], expF[a_] :> Exp[a], nlog1m[a_] :> -Log[1 - a]};
(* explicit form (for the data files): the heads written out as elementary functions, kept unevaluated *)
explicitRules = {inv1m[a_] :> HoldForm[1/(1 - a)], phiF[a_] :> HoldForm[a/(1 - a)], invSqrt1m[a_] :> HoldForm[1/Sqrt[1 - a]],
   opsInv[a_] :> HoldForm[1/(1 + Sqrt[1 - a])], sqrtU[a_] :> HoldForm[Sqrt[a]], cbrtU[a_] :> HoldForm[a^(1/3)], maxF[a__] :> HoldForm[Max[a]], minF[a__] :> HoldForm[Min[a]], expF[a_] :> HoldForm[Exp[a]],
   nlog1m[a_] :> HoldForm[-Log[1 - a]]};
nEvalNode[n_, d_, y_] := nEvalNode[n, d, y] = evalAt[ndDef[n], d, y];
evalAt[e_, d_, y_] := ((e /. nd[n_] :> nEvalNode[n, d, y]) /. {dl -> d, yy -> y}) //. numRules;
(* the node definitions reachable from an expression, in dependency order (children first) *)
nodesOf[e_] := Module[{seen = <||>, order = {}, visit},
   visit[x_] := Scan[Function[nn, If[! KeyExistsQ[seen, nn], seen[nn] = True; visit[ndDef[nn]]; AppendTo[order, nn]]], Cases[{x}, nd[n_] :> n, Infinity]];
   visit[e]; order];

(* ---------------- majorants of the Levi remainders on the base polydisc ---------------- *)
(* the terms of R_i as {|c|, |base exponent|, Uu-exponent k, delta-exponent n}; grouped by (n, k) *)
rTerms[i_] := Module[{cr = CoefficientRules[Rpoly[[i]], Join[baseSyms, {Uu}, QQ]]},
   {Abs[#[[2]]], Total[#[[1, 1 ;; 6]]], #[[1, 7]], #[[1, 8 ;; 14]] . dd} & /@ cr];
(* majorant, B-Lipschitz (sum over j of |d/dB_j|) and Uu-derivative majorants, as {n, k} -> coefficient associations *)
rMajAssoc[i_, rho_] := Merge[(({#[[4]], #[[3]]} -> #[[1]] (1 + rho)^#[[2]]) & /@ rTerms[i]), Total];
rLipBAssoc[i_, rho_] := Merge[(({#[[4]], #[[3]]} -> #[[1]] #[[2]] (1 + rho)^(#[[2]] - 1)) & /@ Select[rTerms[i], #[[2]] > 0 &]), Total];
rLipUAssoc[i_, rho_] := Merge[(({#[[4]], #[[3]] - 1} -> #[[1]] #[[3]] (1 + rho)^#[[2]]) & /@ Select[rTerms[i], #[[3]] > 0 &]), Total];
(* as majorant expressions in dl and an expression Ue (the bound of |Uu|) *)
assocToExpr[as_Association, Ue_] := Total[KeyValueMap[Function[{nk, c}, c dl^nk[[1]] If[nk[[2]] == 0, 1, Ue^nk[[2]]]], as]];
(* |sigma_i - 1|, |sigma_i - 1 - (linear part)| as polynomials in dl *)
sigMaj[i_] := Expand[(sigE7[[i]] - 1) /. Thread[QQ -> dl^dd]];                  (* all coefficients are positive integers *)

(* ---------------- numerical fibre (SANITY ONLY, never used in a proof) ---------------- *)
numEnv[t_, prec_] := Module[{x, Qs}, x = SetPrecision[2 Pi I (-marks)/48 + t dd, prec + 20]; Qs = Exp[-x];
   <|"t" -> t, "prec" -> prec, "Q" -> Qs, "sig" -> (sigE7 /. Thread[QQ -> Qs])|>];
xbVars = {xb1, xb2, xb3, xb4, xb5, xb6}; xqVars = {xq1, xq2, xq3, xq4, xq5, xq6, xq7};
rFun = Function @@ {Join[xbVars, {xU}, xqVars], Rpoly /. Join[Thread[baseSyms -> xbVars], {Uu -> xU}, Thread[QQ -> xqVars]]};
rNum[env_, base_, U_] := rFun @@ Join[base, {U}, env["Q"]];
(* the base and the upper node root at a given lambda_C *)
numBaseNode[env_, lC_] := Module[{B = ConstantArray[1, 6], w3 = -lC, Rv, it = 0, dev = 1, p = env["prec"]},
   B = SetPrecision[B, p + 10]; w3 = SetPrecision[w3, p + 10];
   While[it < 200 && dev > 10^-(p + 5),
    Rv = rNum[env, B, 1/w3];
    dev = Max[Abs[Join[B - (env["sig"][[baseIdx]] - Rv[[baseIdx]]), {(w3 - (env["sig"][[3]] - lC - Rv[[3]]))/lC}]]];
    B = env["sig"][[baseIdx]] - Rv[[baseIdx]]; w3 = env["sig"][[3]] - lC - Rv[[3]]; it++];
   <|"B" -> B, "w3" -> w3, "its" -> it, "dev" -> dev|>];

(* the two charts at a given lambda (SANITY ONLY).  Returns the chart quantities and theta; the roots of the quartic by NSolve. *)
numE45[env_, lam_] := Module[{Qs = env["Q"], p = env["prec"], lC, nb, B, w3, k5, al2, al3, bt, bf, AA, Bp, CC, EE, ph, z, phN, zN, lamEx, theta, rts, sm, Sp, Pr},
   lC = lam/Qs[[4]]; nb = numBaseNode[env, lC]; B = nb["B"]; w3 = nb["w3"];
   k5 = Qs[[5]] B[[3]] B[[5]]/B[[4]]^2; al2 = Qs[[6]] B[[4]]/B[[5]]^2; al3 = k5 al2^2; bt = Qs[[4]] w3 B[[4]]/B[[3]]^2; bf = k5^2 al2^3 bt;
   AA = k5; Bp = bt k5^2 al2; CC = bt k5; EE = k5 al2;
   ph = SetPrecision[1, p + 10]; z = ph;
   Do[phN = 1 - Bp/ph - AA z/ph + EE AA z^2/ph^2; zN = 1 - CC/ph + EE CC z/ph^2; ph = phN; z = zN, {400}];
   lamEx = -bt ph/z^2;
   theta = Log[-w3/lC] + Log[B[[4]]] - 2 Log[B[[3]]] + Log[ph] - 2 Log[z];
   Sp = k5 al2 z/ph; Pr = bf/(al2 ph);
   rts = SortBy[xv /. NSolve[xv^4 - xv^3 + al2 xv^2 - al3 xv + bf == 0, xv, WorkingPrecision -> p], -Abs[#] &];
   <|"lC" -> lC, "B" -> B, "w3" -> w3, "q" -> Abs[(w3 + lC)/lC], "ph" -> ph, "z" -> z, "lamEx" -> lamEx, "theta" -> theta, "rts" -> rts,
     "Sp" -> Sp, "Pr" -> Pr, "al2" -> al2, "k5" -> k5, "bt" -> bt|>];
numE56[env_, lam_] := Module[{Qs = env["Q"], p = env["prec"], lC, nb, B, w3, k5, al2, al3, bh, bf, mu, vB, alp, bep, sp, cp, lamEx, W, Kp, x, theta, rts, us},
   lC = lam/(Qs[[4]] Qs[[5]]^2); nb = numBaseNode[env, lC]; B = nb["B"]; w3 = nb["w3"];
   k5 = Qs[[5]] B[[3]] B[[5]]/B[[4]]^2; al2 = Qs[[6]] B[[4]]/B[[5]]^2; al3 = k5 al2^2; bh = Qs[[5]]^2 Qs[[4]] w3 B[[5]]^2/B[[4]]^3; bf = bh al2^3;
   mu = SetPrecision[1, p + 10];
   Do[vB = 1 - al2 mu; mu = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3, {200}];
   vB = 1 - al2 mu;
   alp = (k5 - al2 bh/vB)/(vB mu^2); bep = bh/(vB mu^3); sp = Sqrt[1 - 3 alp]; cp = (1 - sp)/3;
   lamEx = (cp^2 (1 - 2 cp) - bep)/sp^3;
   W = B[[4]]^2 (1 - 3 alp); Kp = B[[4]]^3 vB mu^3/B[[5]]^2; x = (-w3/lC - 1) + cp^2 (1 - 2 cp) Kp/lam;
   theta = 2 Log[B[[5]]] - Log[vB] - 3 Log[mu] - (3/2) Log[W] + Log[1 + x];
   rts = SortBy[xv /. NSolve[xv^4 - xv^3 + al2 xv^2 - al3 xv + bf == 0, xv, WorkingPrecision -> p], -Abs[#] &];
   us = xu /. NSolve[xu^3 - xu^2 + lamEx == 0, xu, WorkingPrecision -> p];
   <|"lC" -> lC, "B" -> B, "w3" -> w3, "q" -> Abs[(w3 + lC)/lC], "mu" -> mu, "vB" -> vB, "alp" -> alp, "sp" -> sp, "cp" -> cp, "W" -> W, "x" -> x,
     "lamEx" -> lamEx, "theta" -> theta, "rts" -> rts, "us" -> us, "Phi" -> Log[1 + cp/(sp us)], "al2" -> al2, "k5" -> k5, "bh" -> bh|>];
