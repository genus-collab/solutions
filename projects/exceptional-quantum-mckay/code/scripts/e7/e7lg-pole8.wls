#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* e7lg-pole8.wls : the decisive test of the wall rule.

   THE RULE.  Crossing a W1 wall -- a critical value of t becoming real -- reconnects the sheets of zeta -> t over the
   real t-line, so the real lift lands on a different preimage of t = 0: the ENDPOINT TYPE changes, finite <-> pole.
   Crossing a W2 wall -- a zero of Lambda passing through the landing point, i.e. one of the exact lines
   b = 1 - 4 y^2 + 2 Sqrt2 c y, y in {+-Sin[Pi/8], +-Sin[3Pi/8]} -- moves a branch point of Lambda^h across the real
   lift, so the ENCLOSED SET changes while the landing stays finite.  The t-projection does not involve Lambda at all,
   which is the structural reason to expect exactly this division of labour.

   WHY THIS RUN.  e7lg-pole6.wls bisected each family to a single wall but reported the transition type from the
   ORIGINAL endpoint labels, which is wrong as soon as a family contains more than one wall -- and family B does:
   e7lg-pole7.wls locates a W2 wall at b = 0.0083165 and a W1 wall at b = 0.1683248 in it.  Here the labels are
   computed on a grid straddling each wall separately, so every transition is classified by its OWN two neighbours.

   Also fixed: the empty-list bug of e7lg-pole5/7 (FindRoot /@ {} gives {}, then b /. {} returns the symbol b).

   PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
prec = 24; T = 50; delta = 10^-6; RR = 200; nT = 60;
tZ[z_, {a_, b_, c_}] := (4 a z^2 - 2 Sqrt[2] I c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2));
numT[z_, {a_, b_, c_}, tv_] := (4 a z^2 - 2 Sqrt[2] I c z + a - b) - tv (8 Sqrt[2] z (1 + 2 z^2));
pcrit[z_, {a_, b_, c_}] := 16 a z^4 - 16 Sqrt[2] I c z^3 + 4 (a - 3 b) z^2 + 2 (a - b);
ys = {Sin[Pi/8], -Sin[Pi/8], Sin[3 Pi/8], -Sin[3 Pi/8]};
zerosL = N[I ys, prec];
arcPt["H12", x_] := (Sinh[x] - I Cosh[x])/Sqrt[2];
arcPt["H4", x_] := (Sinh[x] + I Cosh[x])/Sqrt[2];
ffPt = <|"H12" -> -I/Sqrt[2], "H4" -> I/Sqrt[2]|>;
rootsAt[d_, tv_] := z /. NSolve[numT[z, d, tv] == 0, z, WorkingPrecision -> prec];
polish[z0_, d_, tv_] := z /. FindRoot[numT[z, d, tv] == 0, {z, z0}, WorkingPrecision -> prec];
critVals[b_, c_] := tZ[#, {1, b, c}] & /@ (z /. NSolve[N[pcrit[z, {1, b, c}], prec] == 0, z,
     WorkingPrecision -> prec]);
m1[b_?NumericQ, c_] := Min[Abs[Im[critVals[b, c]]]];
w2lines[c_] := N[Table[1 - 4 y^2 + 2 Sqrt[2] c y, {y, ys}], 20];
w1walls[c_, lo_, hi_] := Module[{bs, vals, dips, rts},
   bs = Table[bb, {bb, N[lo, 20], N[hi, 20], (N[hi, 20] - N[lo, 20])/600}];
   vals = m1[#, c] & /@ bs;
   dips = Select[Range[2, Length[bs] - 1], vals[[#]] < vals[[# - 1]] && vals[[#]] < vals[[# + 1]] &];
   If[dips === {}, Return[{}]];
   rts = Quiet[b /. FindRoot[m1[b, c], {b, bs[[#]], bs[[# - 1]], bs[[# + 1]]}, WorkingPrecision -> 20,
        AccuracyGoal -> 14]] & /@ dips;
   DeleteDuplicates[Round[Select[rts, NumericQ[#] && lo <= # <= hi &], 10^-9]]];

traceHalf[d_, nm_, sgn_] := Module[{tp, z0, sol, ts, raw, pts, res, rts, ds, ord},
   tp = D[tZ[zz, d], zz];
   z0 = First[SortBy[rootsAt[d, sgn T], Abs[# - N[ffPt[nm], prec]] &]];
   sol = First[NDSolve[Evaluate[{zf'[s] == 1/(tp /. zz -> zf[s]), zf[sgn T] == z0}], zf, {s, sgn T, sgn delta},
      WorkingPrecision -> 22, AccuracyGoal -> 18, PrecisionGoal -> 18, MaxSteps -> 10^6]];
   ts = Table[sgn (delta + (T - delta) u^3), {u, 1, 0, -1/nT}];
   raw = (zf[#] /. sol) & /@ ts;
   pts = MapThread[polish[#1, d, #2] &, {raw, ts}];
   res = Max[Abs[MapThread[numT[#1, d, #2] &, {pts, ts}]]];
   rts = rootsAt[d, sgn delta]; ds = Abs[Last[pts] - #] & /@ rts; ord = Ordering[ds];
   {pts, res, rts[[ord[[1]]]], ds[[ord[[1]]]]/ds[[ord[[2]]]]}];

arcPath[d_, nm_] := Module[{xT1, xT2, xR, p1, p2, th1, th2, big},
   xT1 = x /. FindRoot[Abs[tZ[arcPt[nm, x], d]] == T, {x, -0.02}, WorkingPrecision -> prec];
   xT2 = x /. FindRoot[Abs[tZ[arcPt[nm, x], d]] == T, {x, 0.02}, WorkingPrecision -> prec];
   xR = ArcSinh[2 RR];
   p1 = Table[arcPt[nm, x], {x, xT1, -xR, (-xR - xT1)/200}];
   p2 = Table[arcPt[nm, x], {x, xR, xT2, (xT2 - xR)/200}];
   th1 = Arg[Last[p1]]; th2 = Arg[First[p2]];
   If[th2 < th1, th2 += 2 Pi];
   big = Table[Abs[Last[p1]] Exp[I th], {th, th1, th2, (th2 - th1)/200}];
   Join[p1, big, p2]];

windNo[pts_, p_] := Module[{args = Arg[(RotateLeft[pts] - p)/(pts - p)]}, {Total[args]/(2 Pi), Max[Abs[args]]}];

label[d_, nm_] := Module[{hm, hp, pts, loop, ws, wr},
   hm = traceHalf[d, nm, -1]; hp = traceHalf[d, nm, +1];
   If[Max[Abs[hm[[3]]], Abs[hp[[3]]]] > 1/(100 delta),
    Return[<|"kind" -> "pole", "w" -> {}, "res" -> Max[hm[[2]], hp[[2]]], "rat" -> Max[hm[[4]], hp[[4]]],
      "step" -> 0, "int" -> 0|>]];
   pts = Join[hm[[1]], Reverse[hp[[1]]]];
   loop = Join[arcPath[d, nm], Reverse[pts]];
   ws = windNo[loop, #] & /@ zerosL; wr = ws[[All, 1]];
   <|"kind" -> "finite", "w" -> Round[wr] - Min[Round[wr]], "res" -> Max[hm[[2]], hp[[2]]],
    "rat" -> Max[hm[[4]], hp[[4]]], "step" -> Max[ws[[All, 2]]], "int" -> Max[Abs[wr - Round[wr]]]|>];
sameQ[l1_, l2_] := l1["kind"] === l2["kind"] && l1["w"] === l2["w"];

fams = {
   <|"n" -> "A", "arc" -> "H4", "c" -> -1/8, "bs" -> {3/10, 1/2, 52/100, 53/100, 56/100, 7/10}|>,
   <|"n" -> "B", "arc" -> "H12", "c" -> 3/8, "bs" -> {0, 4/1000, 12/1000, 5/100, 15/100, 165/1000, 172/1000, 25/100}|>,
   <|"n" -> "C", "arc" -> "H12", "c" -> 0, "bs" -> {25/100, 35/100, 41/100, 42/100, 45/100}|>,
   <|"n" -> "D", "arc" -> "H12", "c" -> 0, "bs" -> {-1/2, -3/10, -1/10}|>};

endpointChanges = 0; enclosedChanges = 0;
Do[Module[{fm = f, cc, bs, labs, w1s, w2s, k, l1, l2, kindCh, between, want, ok},
   cc = fm["c"]; bs = fm["bs"];
   w1s = w1walls[cc, Min[bs], Max[bs]]; w2s = Select[w2lines[cc], Min[bs] <= # <= Max[bs] &];
   Print["=== family ", fm["n"], ": c = ", cc, ", arc ", fm["arc"]];
   Print["   W1 walls in range: ", N[w1s, 10], "      W2 walls in range: ", N[w2s, 10]];
   labs = label[{1, #, cc}, fm["arc"]] & /@ bs;
   Do[Print["   b = ", N[bs[[k]], 6], "   ", labs[[k]]["kind"], " ", labs[[k]]["w"]], {k, Length[bs]}];
   check["family " <> fm["n"] <> ": all traces certified (residual " <> ToString[N[Max[#["res"] & /@ labs], 3]]
      <> ", ratio " <> ToString[N[Max[#["rat"] & /@ labs], 3]] <> ", integrality "
      <> ToString[N[Max[#["int"] & /@ labs], 3]] <> ", step " <> ToString[N[Max[#["step"] & /@ labs], 3]] <> ")",
    Max[#["res"] & /@ labs] < 10^-13 && Max[#["rat"] & /@ labs] < 1/10 && Max[#["int"] & /@ labs] < 10^-4 &&
     Max[#["step"] & /@ labs] < Pi/2];
   Do[l1 = labs[[k]]; l2 = labs[[k + 1]];
    If[! sameQ[l1, l2],
     kindCh = l1["kind"] =!= l2["kind"];
     If[kindCh, endpointChanges++, enclosedChanges++];
     between = {Select[w1s, bs[[k]] < # < bs[[k + 1]] &], Select[w2s, bs[[k]] < # < bs[[k + 1]] &]};
     want = If[kindCh, 1, 2];
     Print["   change on (", N[bs[[k]], 6], ", ", N[bs[[k + 1]], 6], "): ",
       If[kindCh, "ENDPOINT TYPE", "ENCLOSED SET"], "    W1 walls inside: ", N[between[[1]], 8],
       "    W2 walls inside: ", N[between[[2]], 8]];
     check["family " <> fm["n"] <> ", change on (" <> ToString[N[bs[[k]], 4]] <> ", "
        <> ToString[N[bs[[k + 1]], 4]] <> "): a " <> If[kindCh, "W1", "W2"] <> " wall lies inside, as the rule says",
      between[[want]] =!= {}];
     check["family " <> fm["n"] <> ", change on (" <> ToString[N[bs[[k]], 4]] <> ", "
        <> ToString[N[bs[[k + 1]], 4]] <> "): no wall of the OTHER type lies inside",
      between[[3 - want]] === {}]], {k, Length[bs] - 1}];
   If[fm["n"] === "D",
    check["family D (control): no wall in range and the label never changes",
     w1s === {} && w2s === {} && And @@ (sameQ[First[labs], #] & /@ labs)]]], {f, fams}];
check["non-vacuous: at least one endpoint-type change was seen (" <> ToString[endpointChanges] <> ")",
  endpointChanges >= 1];
check["non-vacuous: at least one enclosed-set change was seen (" <> ToString[enclosedChanges] <> ")",
  enclosedChanges >= 1];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
