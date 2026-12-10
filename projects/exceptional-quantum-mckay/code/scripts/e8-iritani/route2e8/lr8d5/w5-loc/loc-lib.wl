(* loc-lib.wl -- agent w5-loc (E8 large radius, workflow lr8d5, stage D part 2, task D5), 18 Oct 2026.
   Adapted from the E7 role's loc-lib.wl (P/work/route2e7/lr7d5/w5-loc, 0c5431b4); changes: the node level 199 in the zz rule, the
   memory report, the full-sha256 pins.  Shared definitions for loc-a.wls, loc-b.wls, loc-c.wls:
   (1) the check framework (one PASS or FAIL line per check, controls that must fail, SUMMARY with checks and controls counted
       separately, exit code);
   (2) exact piecewise-linear (PL) functions of the level L on an interval [lo, hi] (hi may be Infinity), with exact rational
       break points: pointwise Min, Max, Plus, scaling, evaluation, restriction, concatenation, conversion from expressions with Min,
       Max, Piecewise;
   (3) the structural RATE ENGINE for the stored majorants of LR8D4: for a monotone majorant M built from non-negative rationals,
       +, x, powers, monomials in delta (dl), ep = delta^(1/2), y (yy, yP), 1/y (yM), zz = |w3| (node chart only), the heads Ups,
       phiF, nlog1m (rate of the argument), Inv1m, inv1m, invSqrt1m, opsInv, expF (bounded heads, rate 0), sqrtU, cbrtU (rate/2,
       rate/3), Max/maxF (min of rates), minF (max of rates), denominators (c0 + X)^(-n) with c0 > 0 (bounded, rate 0) and products
       prod_i (1 + X_i) - 1 (min of the rates), it returns an exact PL function r(L) with M <= K e^{-r(L) t} for all t >= 8 and all
       L in the interval (K finite, independent of t and L).  A monomial delta^a y^b, y = e^{(L - Lp) t}, has rate a - b (L - Lp);
       at the node, zz^n has rate n (199 - L) for n > 0 (|w3| <= K e^{(L - 199) t} on the C pieces) and n/2 for n < 0
       (|w3| >= (3/4) e^{-t/2} on the C pieces).  Proof: REPORT section 2.
   Mathematica 13.0, ASCII only.  NOTE: never put a star right before a closing parenthesis inside a comment. *)

(* ---------------- (1) checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0loc = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0loc, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
nf[x_] := ToString[N[x, 6]];
summaryExit[] := (section["SUMMARY"];
   Print["  PASS lines: ", nPass, " (= ", nPass - nCtrlSeen, " checks + ", nCtrlSeen, " detected controls), FAIL lines: ", nFail,
    ";  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0loc, 0.1], " s;  max memory ",
    Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha256[file_] := IntegerString[Global`pkgFileHash[file, "SHA256"], 16, 64];
(* andAll: a conjunction over a FLAT list of booleans (nested tables would stay unevaluated under And @@) *)
andAll[l_List] := AllTrue[Flatten[l], TrueQ];

(* ---------------- (2) PL functions ----------------
   pl = <|"x" -> {x0, ..., xn}, "c" -> {{a1, b1}, ..., {an, bn}}|>: value a_i + b_i L on [x_{i-1}, x_i].  plINF = rate +Infinity. *)
plINF = "plINF";
plMake[xs_List, cs_List] := <|"x" -> xs, "c" -> cs|>;
plConst[c_, lo_, hi_] := plMake[{lo, hi}, {{c, 0}}];
plLine[a_, b_, lo_, hi_] := plMake[{lo, hi}, {{a, b}}];
plLo[f_] := First[f["x"]]; plHi[f_] := Last[f["x"]];
midOf[a_, b_] := If[b === Infinity, a + 1, (a + b)/2];
pieceAt[f_, xm_] := Module[{xs = f["x"], i}, i = 1;
   While[i < Length[xs] - 1 && ! (xm <= xs[[i + 1]]), i++]; i];
plEval[f_, x_] := Which[f === plINF, Infinity,
   x === Infinity, Module[{c = Last[f["c"]]}, Which[c[[2]] > 0, Infinity, c[[2]] < 0, -Infinity, True, c[[1]]]],
   True, Module[{c = f["c"][[pieceAt[f, x]]]}, c[[1]] + c[[2]] x]];
plSimplify[f_] := Module[{xs = f["x"], cs = f["c"], nx, nc, i},
   nx = {xs[[1]]}; nc = {};
   Do[If[nc =!= {} && Last[nc] === cs[[i]], nx[[-1]] = xs[[i + 1]], AppendTo[nc, cs[[i]]]; AppendTo[nx, xs[[i + 1]]]], {i, Length[cs]}];
   plMake[nx, nc]];
plRefine[f_, pts_List] := Module[{lo = plLo[f], hi = plHi[f], nx, nc},
   nx = Union[f["x"], Select[pts, (NumericQ[#] && lo < # && (hi === Infinity || # < hi)) &]];
   nc = Table[f["c"][[pieceAt[f, midOf[nx[[j]], nx[[j + 1]]]]]], {j, Length[nx] - 1}];
   plMake[nx, nc]];
plBin[f_, g_, op_] := Which[
   f === plINF && g === plINF, plINF,
   f === plINF, If[op === Plus || op === Max, plINF, g],
   g === plINF, If[op === Plus || op === Max, plINF, f],
   True, Module[{ff, gg, xs, cs = {}, nx, a1, b1, a2, b2, xa, xb, xi, pick},
    If[plLo[f] =!= plLo[g] || plHi[f] =!= plHi[g], Print["plBin: interval mismatch ", {plLo[f], plHi[f]}, {plLo[g], plHi[g]}]; Abort[]];
    xs = Union[f["x"], g["x"]]; ff = plRefine[f, xs]; gg = plRefine[g, xs];
    nx = {First[xs]};
    Do[{a1, b1} = ff["c"][[j]]; {a2, b2} = gg["c"][[j]]; xa = xs[[j]]; xb = xs[[j + 1]];
     If[op === Plus, AppendTo[cs, {a1 + a2, b1 + b2}]; AppendTo[nx, xb],
      pick[x_] := If[op === Min, If[a1 + b1 x <= a2 + b2 x, {a1, b1}, {a2, b2}], If[a1 + b1 x >= a2 + b2 x, {a1, b1}, {a2, b2}]];
      xi = If[b1 =!= b2, (a2 - a1)/(b1 - b2), None];
      If[xi =!= None && xa < xi && (xb === Infinity || xi < xb),
       AppendTo[cs, pick[(xa + xi)/2]]; AppendTo[nx, xi]; AppendTo[cs, pick[midOf[xi, xb]]]; AppendTo[nx, xb],
       AppendTo[cs, pick[midOf[xa, xb]]]; AppendTo[nx, xb]]], {j, Length[xs] - 1}];
    plSimplify[plMake[nx, cs]]]];
plMin[fs_List] := Fold[plBin[#1, #2, Min] &, First[fs], Rest[fs]];
plMax[fs_List] := Fold[plBin[#1, #2, Max] &, First[fs], Rest[fs]];
plPlus[fs_List] := Fold[plBin[#1, #2, Plus] &, First[fs], Rest[fs]];
plScale[k_, f_] := Which[f === plINF, If[k > 0, plINF, If[k == 0, plINF, Abort[]]],
   k >= 0, plMake[f["x"], k f["c"]], True, Print["plScale: negative factor"]; Abort[]];
plRestrict[f_, lo_, hi_] := If[f === plINF, plINF,
   Module[{g = plRefine[f, {lo, hi}], keep},
    keep = Select[Range[Length[g["c"]]], (g["x"][[#]] >= lo && (hi === Infinity || g["x"][[# + 1]] <= hi)) &];
    plMake[Append[g["x"][[keep]], g["x"][[Last[keep] + 1]]], g["c"][[keep]]]]];
plConcat[fs_List] := Module[{xs = First[fs]["x"], cs = First[fs]["c"]},
   Do[If[First[f["x"]] =!= Last[xs], Print["plConcat: gap"]; Abort[]]; xs = Join[xs, Rest[f["x"]]]; cs = Join[cs, f["c"]], {f, Rest[fs]}];
   plSimplify[plMake[xs, cs]]];
plBreaks[f_] := If[f === plINF, {}, f["x"]];
(* minimum over the closed interval (finite hi), or the infimum on [lo, oo) if the last slope is >= 0 *)
plMinValue[f_] := If[f === plINF, Infinity,
   Module[{vals = plEval[f, #] & /@ Select[f["x"], # =!= Infinity &]},
    If[plHi[f] === Infinity && Last[f["c"]][[2]] < 0, -Infinity, Min[vals]]]];
plArgMin[f_] := Module[{m = plMinValue[f]}, Select[Select[f["x"], # =!= Infinity &], plEval[f, #] == m &]];
plEqual[f_, g_] := Module[{xs, ff, gg}, If[f === plINF || g === plINF, f === g,
    plLo[f] === plLo[g] && plHi[f] === plHi[g] && (xs = Union[f["x"], g["x"]]; ff = plRefine[f, xs]; gg = plRefine[g, xs]; ff["c"] === gg["c"])]];
(* f >= g on the whole interval (both PL, same interval): f - g is linear between consecutive common break points, so it suffices
   to check the finite break points and, on an unbounded last piece, that the slope of f is >= the slope of g *)
plGeq[f_, g_] := Which[f === plINF, True, g === plINF, False,
   True, Module[{xs = Union[f["x"], g["x"]], fin}, fin = Select[xs, # =!= Infinity &];
    AllTrue[Table[plEval[f, x] >= plEval[g, x], {x, fin}], TrueQ] &&
     (plHi[f] =!= Infinity || Last[f["c"]][[2]] >= Last[g["c"]][[2]])]];
plShow[f_] := If[f === plINF, "Infinity",
   StringRiffle[Table[ToString[StringForm["[``, ``]: ``", ts[f["x"][[i]]], ts[f["x"][[i + 1]]], ToString[Expand[f["c"][[i, 1]] + f["c"][[i, 2]] Global`L], InputForm]]], {i, Length[f["c"]]}], "; "]];

(* conversion of an expression in the symbol x (Min, Max, Plus, Times by constants, Piecewise with conditions x <= k, x < k, k >= x,
   k > x, linear terms) to a PL function on [lo, hi] *)
condPoint[c_, x_] := Replace[c, {(LessEqual | Less)[x, k_?NumericQ] :> k, (GreaterEqual | Greater)[k_?NumericQ, x] :> k,
    (GreaterEqual | Greater)[x, k_?NumericQ] :> k, (LessEqual | Less)[k_?NumericQ, x] :> k, _ :> (Print["condPoint: ", c]; Abort[])}];
plFromExpr[e_, x_Symbol, lo_, hi_] := Which[
   FreeQ[e, x], plConst[e, lo, hi],
   Head[e] === Plus, plPlus[plFromExpr[#, x, lo, hi] & /@ List @@ e],
   Head[e] === Times, Module[{dep = Select[List @@ e, ! FreeQ[#, x] &], cst = Select[List @@ e, FreeQ[#, x] &]},
    If[Length[dep] != 1, If[PolynomialQ[e, x] && Exponent[e, x] <= 1, plLine[e /. x -> 0, Coefficient[e, x], lo, hi], Print["plFromExpr: nonlinear product ", e]; Abort[]],
     Module[{k = Times @@ cst, f = plFromExpr[First[dep], x, lo, hi]}, If[k >= 0, plScale[k, f],
       (* negative constant times a PL: only allowed for a single line *)
       If[Length[f["c"]] == 1, plMake[f["x"], k f["c"]], Print["plFromExpr: negative scaling of a non-linear PL ", e]; Abort[]]]]]],
   Head[e] === Min, plMin[plFromExpr[#, x, lo, hi] & /@ List @@ e],
   Head[e] === Max, plMax[plFromExpr[#, x, lo, hi] & /@ List @@ e],
   Head[e] === Piecewise, Module[{br = e[[1]], def = e[[2]], pts, ints, parts},
    pts = Union[Select[condPoint[#[[2]], x] & /@ br, (lo < # && (hi === Infinity || # < hi)) &]];
    ints = Partition[Join[{lo}, pts, {hi}], 2, 1];
    parts = Table[Module[{xm = midOf[iv[[1]], iv[[2]]], sel},
       sel = SelectFirst[br, TrueQ[#[[2]] /. x -> xm] &, {def, True}];
       plFromExpr[sel[[1]], x, iv[[1]], iv[[2]]]], {iv, ints}];
    plConcat[parts]],
   PolynomialQ[e, x] && Exponent[e, x] <= 1, plLine[e /. x -> 0, Coefficient[e, x], lo, hi],
   True, Print["plFromExpr: cannot convert ", e]; Abort[]];
plFromFunction[fun_, lo_, hi_] := Module[{xx}, plFromExpr[fun[xx], xx, lo, hi]];

(* ---------------- (3) the rate engine ----------------
   ctx: <|"lo", "hi" (the interval of L), "sym" -> <|symbol -> {a, b}|> (rate a + b L per unit exponent; the symbol zz is special),
         "Lp" (corner level), "nodes" (for nd[...]), "tag"|>.
   rateRecord collects the bounded factors (denominators and bounded heads) whose boundedness is certified by the source agent. *)
nodeLevel = 199;
rateRecord = {};
monoLine[e_, ctx_] := Module[{fac, a = 0, b = 0, c = 1, s, n},
   fac = If[Head[e] === Times, List @@ e, {e}];
   Do[Which[
      NumericQ[f], c = c f,
      Head[f] === Symbol || (Head[f] === Power && Head[f[[1]]] === Symbol && NumericQ[f[[2]]]),
       {s, n} = If[Head[f] === Symbol, {f, 1}, {f[[1]], f[[2]]}];
       Which[s === Global`zz, If[n > 0, a += n nodeLevel; b += -n, a += n/2],
        KeyExistsQ[ctx["sym"], s], a += n ctx["sym"][s][[1]]; b += n ctx["sym"][s][[2]],
        True, Print["monoLine: unknown symbol ", s, " in ", ctx["tag"]]; Abort[]],
      True, Return[$Failed, Module]], {f, fac}];
   If[c <= 0, Return[$Failed, Module]];
   {a, b}];
monomialQ[e_, ctx_] := monoLine[e, ctx] =!= $Failed;
rateOf[e_, ctx_] := Module[{lo = ctx["lo"], hi = ctx["hi"], ml},
   Which[
    NumericQ[e], Which[e > 0, plConst[0, lo, hi], e == 0, plINF, True, Print["rateOf: negative constant ", e, " in ", ctx["tag"]]; Abort[]],
    (ml = monoLine[e, ctx]) =!= $Failed, plLine[ml[[1]], ml[[2]], lo, hi],
    Head[e] === Plus && MemberQ[List @@ e, -1], rateMinusOne[DeleteCases[e, -1, {1}, 1], ctx],
    Head[e] === Plus, plMin[rateOf[#, ctx] & /@ List @@ e],
    Head[e] === Times, plPlus[rateOf[#, ctx] & /@ List @@ e],
    Head[e] === Power && NumericQ[e[[2]]] && e[[2]] > 0, plScale[e[[2]], rateOf[e[[1]], ctx]],
    Head[e] === Power && NumericQ[e[[2]]] && e[[2]] < 0, rateDen[e[[1]], -e[[2]], ctx],
    MatchQ[e, (Global`Ups | Global`phiF | Global`nlog1m)[_]], rateOf[e[[1]], ctx],
    MatchQ[e, (Global`Inv1m | Global`inv1m | Global`invSqrt1m)[_]], rateBoundedArg[e[[1]], ctx, ToString[Head[e]]],
    MatchQ[e, Global`opsInv[_]], rateBoundedArg[e[[1]], ctx, "opsInv"],
    MatchQ[e, Global`expF[_]], rateBoundedArg[e[[1]], ctx, "expF"],
    MatchQ[e, Global`sqrtU[_]], plScale[1/2, rateOf[e[[1]], ctx]],
    MatchQ[e, Global`cbrtU[_]], plScale[1/3, rateOf[e[[1]], ctx]],
    MatchQ[e, (Max | Global`maxF)[__]], plMin[rateOf[#, ctx] & /@ Flatten[List @@ e]],
    MatchQ[e, Global`minF[__]], plMax[rateOf[#, ctx] & /@ Flatten[List @@ e]],
    MatchQ[e, Global`nd[_String]], rateNode[e[[1]], ctx],
    True, Print["rateOf: unknown form ", Short[e, 3], " in ", ctx["tag"]]; Abort[]]];
(* a bounded head h(X) (1/(1 - X), 1/sqrt(1 - X), 1/(1 + sqrt(1 - X)), exp X): rate 0, provided X is bounded uniformly (its rate is
   >= 0 on the interval); the source agent certified sup X < 1 (resp. X bounded) by its box evaluation *)
rateBoundedArg[x_, ctx_, what_] := Module[{r = rateOf[x, ctx]},
   AppendTo[rateRecord, {ctx["tag"], what, plMinValue[r]}];
   If[! (r === plINF || plMinValue[r] >= 0), Print["rateOf: unbounded argument of ", what, " in ", ctx["tag"]]; Abort[]];
   plConst[0, ctx["lo"], ctx["hi"]]];
(* denominators: (c0 + X)^(-n), c0 > 0 numeric, X a sum of terms (signed): rate 0 provided every term of X has rate >= 0 *)
rateDen[b_, n_, ctx_] := Module[{terms, c0, rest, r},
   If[monomialQ[b, ctx], Module[{ml = monoLine[b, ctx]}, Return[plLine[-n ml[[1]], -n ml[[2]], ctx["lo"], ctx["hi"]], Module]]];
   terms = If[Head[b] === Plus, List @@ b, {b}];
   c0 = Total[Select[terms, NumericQ]]; rest = Select[terms, ! NumericQ[#] &];
   If[! (c0 > 0), Print["rateDen: no positive constant in a denominator in ", ctx["tag"], ": ", Short[b, 2]]; Abort[]];
   r = If[rest === {}, plINF, plMin[rateOf[absTerm[#], ctx] & /@ rest]];
   AppendTo[rateRecord, {ctx["tag"], "denominator", plMinValue[r]}];
   If[! (r === plINF || plMinValue[r] >= 0), Print["rateDen: unbounded denominator term in ", ctx["tag"]]; Abort[]];
   plConst[0, ctx["lo"], ctx["hi"]]];
(* P - 1 for P = prod_i f_i, each f_i = 1 + X_i (X_i >= 0), (1 + X_i)^k (k > 0) or (1 - X_i)^(-k) (X_i bounded < 1, certified by the
   source agent): P - 1 = sum_i (f_i - 1) prod_{j < i} f_j with bounded f_j, so rate(P - 1) >= min_i rate(X_i) *)
rateMinusOne[p_, ctx_] := Module[{facs = If[Head[p] === Times, List @@ p, {p}], one},
   one[f_] := Which[
     Head[f] === Plus && MemberQ[List @@ f, 1],
      rateOf[DeleteCases[f, 1, {1}, 1], ctx],   (* rateOf refuses any negative coefficient in X *)
     Head[f] === Power && NumericQ[f[[2]]] && f[[2]] > 0, one[f[[1]]],
     Head[f] === Power && NumericQ[f[[2]]] && f[[2]] < 0 && Head[f[[1]]] === Plus && MemberQ[List @@ f[[1]], 1],
      Module[{x = DeleteCases[f[[1]], 1, {1}, 1], r}, r = plMin[rateOf[absTerm[#], ctx] & /@ If[Head[x] === Plus, List @@ x, {x}]];
       AppendTo[rateRecord, {ctx["tag"], "denominator in P - 1", plMinValue[r]}];
       If[! (plMinValue[r] >= 0), Print["rateMinusOne: unbounded denominator in ", ctx["tag"]]; Abort[]]; r],
     True, Print["rateMinusOne: factor not of the form 1 + X in ", ctx["tag"], ": ", Short[f, 3]]; Abort[]];
   plMin[one /@ facs]];
absTerm[z_] := Module[{f = If[Head[z] === Times, List @@ z, {z}]}, Times @@ (If[NumericQ[#], Abs[#], #] & /@ f)];
rateMemo = <||>;
rateNode[name_, ctx_] := Module[{key = {ctx["tag"], name}},
   If[KeyExistsQ[rateMemo, key], rateMemo[key],
    rateMemo[key] = rateOf[ctx["nodes"][name], ctx]]];
mkCtx[tag_, lo_, hi_, Lp_, nodes_: <||>] := <|"tag" -> tag, "lo" -> lo, "hi" -> hi, "Lp" -> Lp, "nodes" -> nodes,
   "sym" -> <|Global`delta -> {1, 0}, Global`dl -> {1, 0}, Global`ep -> {1/2, 0},
     Global`y -> {Lp, -1}, Global`yy -> {Lp, -1}, Global`yP -> {Lp, -1}, Global`yM -> {-Lp, 1}|>|>;
(* rate of a Function[{y, delta}, ...] majorant *)
rateOfFunction[fun_Function, tag_, lo_, hi_, Lp_] := rateOf[fun[Global`y, Global`delta], mkCtx[tag, lo, hi, Lp]];
