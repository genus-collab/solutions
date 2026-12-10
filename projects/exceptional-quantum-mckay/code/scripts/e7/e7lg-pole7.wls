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
(* e7lg-pole7.wls : locate the wall conditions W1 and W2 exactly along the four families of e7lg-pole6.wls, and
   compare them with the walls that run's bisection found in the chamber labels.  No contour tracing here, so this is
   seconds rather than an hour.

   WHY A NEW DETECTOR IS NEEDED.  e7lg-pole6.wls tested W1 and W2 by the sign of a product, and both tests were
   structurally blind:
     * the critical points of t are invariant under zeta -> -conj(zeta), and t(-conj(zeta)) = -conj(t(zeta)), so the
       four critical values pair up with EQUAL imaginary parts and Prod_k Im t_c is a perfect square -- it touches
       zero at a W1 wall but never changes sign.  (This identity is verified exactly below.)
     * at c = 0 the W2 lines from y = +Sin[Pi/8] and y = -Sin[Pi/8] coincide, so the product of the four linear forms
       has a double root and again no sign change.
   Here W1 walls are found as zeros of the individual Im t_c (tracked as the minimum over k, with FindRoot on the
   brackets where it dips), and W2 walls are the four exact lines themselves.

   The walls found by e7lg-pole6.wls, from its bisection of the chamber label, are hard-coded below for comparison,
   together with the transition each one carries.

   PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
prec = 30;
tZ[z_, {a_, b_, c_}] := (4 a z^2 - 2 Sqrt[2] I c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2));
pcrit[z_, {a_, b_, c_}] := 16 a z^4 - 16 Sqrt[2] I c z^3 + 4 (a - 3 b) z^2 + 2 (a - b);
ys = {Sin[Pi/8], -Sin[Pi/8], Sin[3 Pi/8], -Sin[3 Pi/8]};
critVals[b_, c_] := tZ[#, {1, b, c}] & /@ (z /. NSolve[pcrit[z, {1, b, c}] == 0, z, WorkingPrecision -> prec]);
m1[b_?NumericQ, c_] := Min[Abs[Im[critVals[b, c]]]];
w2lines[c_] := N[Table[1 - 4 y^2 + 2 Sqrt[2] c y, {y, ys}], 20];

(* the structural identity that defeated the product test, checked exactly at random rational points *)
Module[{sd = {{3/5, -2/7, 4/9}, {1, 1/2, -1/8}, {2/3, 5/4, 3/8}}, zs = {2/5 + 3/7 I, -1/3 + 5/6 I, 7/8 - 2/9 I}, ok1,
   ok2},
  ok1 = And @@ Flatten[Table[Simplify[Conjugate[pcrit[-Conjugate[zz], dd]] - pcrit[zz, dd]] === 0,
      {dd, sd}, {zz, zs}]];
  ok2 = And @@ Flatten[Table[Simplify[Conjugate[tZ[-Conjugate[zz], dd]] + tZ[zz, dd]] === 0, {dd, sd}, {zz, zs}]];
  check["the critical-point set is invariant under zeta -> -conj(zeta): conj(P(-conj z)) = P(z)", ok1];
  check["t(-conj z) = -conj(t(z)), hence critical values pair up with equal imaginary parts", ok2]];

(* families, with the wall that e7lg-pole6.wls bisected out of the chamber label, and its transition type *)
fams = {<|"n" -> "A", "c" -> -1/8, "lo" -> 3/10, "hi" -> 7/10, "wall" -> 0.5258300781, "kind" -> "endpoint"|>,
   <|"n" -> "B", "c" -> 3/8, "lo" -> 0, "hi" -> 1/2, "wall" -> 0.0083618164, "kind" -> "endpoint"|>,
   <|"n" -> "C", "c" -> 0, "lo" -> 1/4, "hi" -> 1/2, "wall" -> 0.4142150879, "kind" -> "enclosed"|>,
   <|"n" -> "D", "c" -> 0, "lo" -> -1/2, "hi" -> -1/10, "wall" -> None, "kind" -> "none"|>};

Do[Module[{fm = f, cc, bs, vals, dips, w1r, w2r, near1, near2, tol = 10^-3},
   cc = fm["c"];
   bs = Table[b, {b, N[fm["lo"], 20], N[fm["hi"], 20], (N[fm["hi"], 20] - N[fm["lo"], 20])/400}];
   vals = m1[#, cc] & /@ bs;
   dips = Select[Range[2, Length[bs] - 1], vals[[#]] < vals[[# - 1]] && vals[[#]] < vals[[# + 1]] &];
   w1r = DeleteDuplicates[Round[Select[b /. (Quiet[FindRoot[m1[b, cc], {b, bs[[#]], bs[[# - 1]], bs[[# + 1]]},
          WorkingPrecision -> 20, AccuracyGoal -> 14]] & /@ dips), fm["lo"] <= # <= fm["hi"] &], 10^-9]];
   w2r = Select[w2lines[cc], fm["lo"] <= # <= fm["hi"] &];
   Print["=== family ", fm["n"], ": c = ", cc, ", b in [", N[fm["lo"], 4], ", ", N[fm["hi"], 4], "]"];
   Print["   smallest min_k |Im t_c| on the grid: ", N[Min[vals], 4], "    dips at b = ", N[bs[[dips]], 6]];
   Print["   W1 walls (zeros of min_k |Im t_c|): ", N[w1r, 10]];
   Print["   W2 walls (exact lines) in range:    ", N[w2r, 10]];
   If[fm["wall"] === None,
    check["family " <> fm["n"] <> " (control): no W1 or W2 wall lies in the range",
     w1r === {} && w2r === {}],
    near1 = If[w1r === {}, Infinity, Min[Abs[w1r - fm["wall"]]]];
    near2 = If[w2r === {}, Infinity, Min[Abs[w2r - fm["wall"]]]];
    Print["   chamber wall from the bisection: b = ", fm["wall"], "  (", fm["kind"], " change)",
      "    distance to the nearest W1 wall: ", N[near1, 4], "    to the nearest W2 wall: ", N[near2, 4]];
    check["family " <> fm["n"] <> ": the chamber wall coincides with a W1 or a W2 wall (to " <> ToString[tol] <> ")",
     Min[near1, near2] < tol];
    check["family " <> fm["n"] <> ": an " <> fm["kind"] <> " change goes with a "
       <> If[fm["kind"] === "endpoint", "W1", "W2"] <> " wall",
     If[fm["kind"] === "endpoint", near1 < tol, near2 < tol]]]], {f, fams}];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
