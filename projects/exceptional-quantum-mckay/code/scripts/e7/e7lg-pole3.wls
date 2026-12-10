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
(* e7lg-pole3.wls : statement (c) of e7lg/pole-contours.md, done properly.

   FIRST QUESTION (new, and prior to the winding numbers).  Over t = 0 the inner curve has three points: the two
   finite roots of N(zeta) = 4 a z^2 - 2 Sqrt2 I c z + a - b, where Lambda is finite, and zeta = Infinity, where
   Lambda has its pole.  Which of them does the real-t branch through the far-field point of the arc run into?  If a
   finite one, the real contour and the pole contour differ and the difference loop is a genuine cycle; if
   zeta = Infinity, the real contour ALREADY passes through the pole and there is nothing to compare.
   e7lg-pole2.wls run 3 found, by ODE continuation, that for d = (1,1/4,3/8) and (1,3/4,1/16) the H12 branch runs to
   zeta ~ 3 10^9 as t -> 0, i.e. to the pole.  This script decides the question for each direction by stopping the
   continuation at |t| = delta and classifying the endpoint against the three exact preimages of t = delta, which are
   separated by ~1/delta.

   SECOND QUESTION.  For the directions where both halves end at the SAME finite preimage, the difference loop
   (arc minus real lift) is closed, and its winding numbers about the four zeros of Lambda say which branch points
   the two contours separate -- the content of (c).  The overall normalisation is immaterial: the two closures at
   large |zeta| differ by a loop about zeta = Infinity, which contributes nothing for Re h < -1/4.

   METHOD AND CERTIFICATION.  The branch is continued by dzeta/dt = 1/t'(zeta), legitimate because no critical value
   of t is real (e7lg-pole2b.wls), so t' does not vanish on the path.  Every sampled point is then Newton-polished
   onto the curve and the residual |N - t D| is reported: this is what certifies that the trace stayed on the curve
   and on one branch, and it replaces both the nearest-root rule of runs 1-2 (which hopped where two sheets came
   close to the real axis) and the unpolished ODE of run 3 (whose residual was ~10^-7 over |t| <= 50).

   PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
prec = 30; T = 50; delta = 10^-6; RR = 200; nT = 300;
tZ[z_, {a_, b_, c_}] := (4 a z^2 - 2 Sqrt[2] I c z + a - b)/(8 Sqrt[2] z (1 + 2 z^2));
numT[z_, {a_, b_, c_}, tv_] := (4 a z^2 - 2 Sqrt[2] I c z + a - b) - tv (8 Sqrt[2] z (1 + 2 z^2));
lZ[z_] := -2 (1 + 8 z^2 + 8 z^4);
zerosL = N[{I Sin[Pi/8], -I Sin[Pi/8], I Sin[3 Pi/8], -I Sin[3 Pi/8]}, prec];
zerosName = {"+I s1", "-I s1", "+I s3", "-I s3"};
arcPt["H12", x_] := (Sinh[x] - I Cosh[x])/Sqrt[2];
arcPt["H4", x_] := (Sinh[x] + I Cosh[x])/Sqrt[2];
ffPt = <|"H12" -> -I/Sqrt[2], "H4" -> I/Sqrt[2]|>;
rootsAt[d_, tv_] := z /. NSolve[numT[z, d, tv] == 0, z, WorkingPrecision -> prec];
polish[z0_, d_, tv_] := z /. FindRoot[numT[z, d, tv] == 0, {z, z0}, WorkingPrecision -> prec];

(* continue the branch from t = sgn T to t = sgn delta; return the polished polyline, the worst residual, and the
   endpoint classification against the three preimages of t = sgn delta *)
traceHalf[d_, nm_, sgn_] := Module[{tp, z0, sol, ts, raw, pts, res, rts, ds, ord},
   tp = D[tZ[zz, d], zz];
   z0 = First[SortBy[rootsAt[d, sgn T], Abs[# - N[ffPt[nm], prec]] &]];
   sol = First[NDSolve[Evaluate[{zf'[s] == 1/(tp /. zz -> zf[s]), zf[sgn T] == z0}], zf, {s, sgn T, sgn delta},
      WorkingPrecision -> 25, AccuracyGoal -> 20, PrecisionGoal -> 20, MaxSteps -> 10^6]];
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
   p1 = Table[arcPt[nm, x], {x, xT1, -xR, (-xR - xT1)/400}];
   p2 = Table[arcPt[nm, x], {x, xR, xT2, (xT2 - xR)/400}];
   th1 = Arg[Last[p1]]; th2 = Arg[First[p2]];
   If[th2 < th1, th2 += 2 Pi];
   big = Table[Abs[Last[p1]] Exp[I th], {th, th1, th2, (th2 - th1)/400}];
   Join[p1, big, p2]];

windNo[pts_, p_] := Module[{args = Arg[(RotateLeft[pts] - p)/(pts - p)]}, {Total[args]/(2 Pi), Max[Abs[args]]}];

dirs = {{1, 0, 0}, {1, 0, 1/4}, {1, 1/2, -1/8}, {1, -1/2, 1/8}, {1, 1/4, 3/8}, {1, 3/4, 1/16}, {1, -1, 1/5}};
Print["zeros of Lambda: s1 = Sin[Pi/8] = ", N[Sin[Pi/8], 8], ", s3 = Sin[3Pi/8] = ", N[Sin[3 Pi/8], 8]];
Do[Module[{d = dd, cone1, cone3},
   cone1 = d[[1]] + d[[2]] + 2 d[[3]]; cone3 = d[[1]] + d[[2]] - 2 d[[3]];
   Print["=== direction (a,b,c) = ", InputForm[d], "   a+b+2c = ", N[cone1, 5], "   a+b-2c = ", N[cone3, 5]];
   Do[Module[{nm = nmm, tg = StringReplace[ToString[InputForm[dd]], " " -> ""], hm, hp, bigQ, minL, loop, ws, wr, wn,
      pts},
      If[(nm === "H12" && cone1 <= 0) || (nm === "H4" && cone3 <= 0), Continue[]];
      hm = traceHalf[d, nm, -1]; hp = traceHalf[d, nm, +1];
      check[nm <> " " <> tg <> ": both halves stay on the curve (worst polished residual "
         <> ToString[N[Max[hm[[2]], hp[[2]]], 3]] <> ")", Max[hm[[2]], hp[[2]]] < 10^-15];
      check[nm <> " " <> tg <> ": the endpoint over t = +-delta is unambiguous (worst nearest/second ratio "
         <> ToString[N[Max[hm[[4]], hp[[4]]], 3]] <> ")", Max[hm[[4]], hp[[4]]] < 1/10];
      bigQ = Max[Abs[hm[[3]]], Abs[hp[[3]]]] > 1/(100 delta);
      Print["   endpoints over t = -+delta: ", N[hm[[3]], 6], " and ", N[hp[[3]], 6],
        If[bigQ, "   ->  THE POLE zeta = Infinity", "   ->  finite, Lambda = " <> ToString[N[lZ[hp[[3]]], 6]]]];
      If[bigQ,
       Print["   the REAL contour itself passes through the pole of Lambda: it coincides with the pole contour, ",
         "and (c) is vacuous for this direction"];
       check[nm <> " " <> tg <> ": both halves agree on running to the pole",
        (Abs[hm[[3]]] > 1/(100 delta)) === (Abs[hp[[3]]] > 1/(100 delta))],
       check[nm <> " " <> tg <> ": the two halves meet at the same finite point over t = 0 (distance "
          <> ToString[N[Abs[hm[[3]] - hp[[3]]], 3]] <> ")", Abs[hm[[3]] - hp[[3]]] < 10^-4];
       pts = Join[hm[[1]], Reverse[hp[[1]]]];
       minL = Min[Flatten[Table[Abs[p - zk], {p, pts}, {zk, zerosL}]]];
       check[nm <> " " <> tg <> ": the real lift stays away from the zeros of Lambda (closest approach "
          <> ToString[N[minL, 3]] <> ")", minL > 10^-3];
       loop = Join[arcPath[d, nm], Reverse[pts]];
       ws = windNo[loop, #] & /@ zerosL; wr = ws[[All, 1]];
       check[nm <> " " <> tg <> ": the winding sum is computed with steps below Pi/2 (worst "
          <> ToString[N[Max[ws[[All, 2]]], 3]] <> ")", Max[ws[[All, 2]]] < Pi/2];
       check[nm <> " " <> tg <> ": the winding numbers are integers (worst deviation "
          <> ToString[N[Max[Abs[wr - Round[wr]]], 3]] <> ")", Max[Abs[wr - Round[wr]]] < 10^-4];
       wn = Round[wr] - Min[Round[wr]];
       Print["   winding numbers about (", StringRiffle[zerosName, ", "], "), normalised to minimum 0: ", wn];
       Print["   SEPARATED by the difference loop: ", Pick[zerosName, wn, 1], "   |   the rest: ",
         Pick[zerosName, wn, 0]];
       check[nm <> " " <> tg <> ": orientation control, reversing the loop negates every winding number",
        Round[(windNo[Reverse[loop], #] & /@ zerosL)[[All, 1]]] === -Round[wr]]]], {nmm, {"H12", "H4"}}]], {dd, dirs}];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
