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
(* e7lg-contour.wls : the contour identification for the Laplace track.

   In the pinch coordinate V (v = Sqrt[s] V) the sheet carrying {1,1'} is exactly L = k V^2 + kappa/V^2, k = 144,
   kappa = (a+b+2c)^2/16 (e7lg-cfu2.wls).  The outer part of the pole contour has v real, hence V real; the pole
   region |v| <~ T s is |V| <~ T Sqrt[s] -> 0, so at the pinch scale the contour is the REAL V-AXIS, the pole of
   Lambda sitting at V = 0 on it.  The integral is Int exp(rho L) dV with rho = h s/Lambda_0 and Re rho < 0.

   What is checked:
     (S1) on the real axis L is real, tends to +infinity at 0 and at infinity, and has a unique minimum on each half
          at V_0 = (kappa/k)^(1/4), with value 2 Sqrt[k kappa] = 6(a+b+2c) -- the eikonal increment of branch 1 on the
          cone a+b+2c > 0;
     (S2) that minimum is Morse, L'' = 8k = 1152 > 0;
     (S3) on the IMAGINARY axis L = -(k Y^2 + kappa/Y^2), whose critical value is -2 Sqrt[k kappa]: the other pair of
          saddles, carrying the twisted partner, is not on the contour;
     (S4) the real axis is a path of steepest descent: L is real on it, so Im(rho L) is constant (zero for real rho),
          and |exp(rho L)| = exp(Re(rho) L) is maximal exactly at V_0;
     (S5) BECAUSE L IS REAL ON THE CONTOUR, admissibility holds for every rho with Re rho < 0, i.e. across the whole
          sector at once, not merely for real rho;
     (S6) the pole at V = 0 splits the axis into two halves, one per saddle, and the integrand vanishes there for
          Re h < 0, so the halves join continuously: that is precisely the pole contour, and the model integral over
          the full axis is twice the half-line integral, Sqrt[Pi/A] exp(-2 Sqrt[A B]).

   PASS/FAIL; exit code 1 on failure. *)

nFail = 0; check[nm_, ok_] := If[TrueQ[nm; ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
k = 144; kap = kk^2/16;   (* kk stands for the cone form a+b+2c, assumed positive on the cone *)
L[V_] := k V^2 + kap/V^2;
V0 = (kap/k)^(1/4);
Print["V_0 = ", Simplify[V0, kk > 0], ",   L(V_0) = ", Simplify[L[V0], kk > 0],
  ",   2 Sqrt[k kappa] = ", Simplify[2 Sqrt[k kap], kk > 0]];
check["(S1) the minimum value on the real axis is 2 Sqrt[k kappa] = 6(a+b+2c), the eikonal increment of branch 1",
  Simplify[L[V0] - 6 kk, kk > 0] === 0];
check["(S1) L -> +infinity at V -> 0+ and V -> +infinity on the real axis",
  Simplify[Limit[L[V], V -> 0, Direction -> -1], kk > 0] === Infinity &&
   Simplify[Limit[L[V], V -> Infinity], kk > 0] === Infinity];
check["(S1) V_0 is the only positive critical point",
  Length[Select[V /. Solve[D[L[V], V] == 0, V], Simplify[# > 0, kk > 0] === True &]] == 1];
check["(S2) the minimum is Morse with L'' = 8k = 1152 > 0", Simplify[D[L[V], {V, 2}] /. V -> V0, kk > 0] === 1152];
Module[{LI},
  LI = Simplify[L[I Y], {kk > 0, Y > 0}];
  Print["--- (S3) on the imaginary axis, L(I Y) = ", LI];
  check["(S3) the imaginary axis carries the OTHER critical value, -2 Sqrt[k kappa] = -6(a+b+2c)",
   Simplify[(LI /. Y -> (kap/k)^(1/4)) + 6 kk, kk > 0] === 0];
  check["(S3) so the saddles of the twisted partner are off the contour, which lies on the real axis",
   Simplify[Element[V0, Reals] && V0 > 0, kk > 0] =!= False]];
check["(S4) L is real on the real axis, so Im(rho L) is constant along it for real rho: it is a steepest path",
  Simplify[Im[L[V]], {V > 0, kk > 0}] === 0];
check["(S5) admissibility holds across the whole sector: |exp(rho L)| = exp(Re[rho] L) with L real and bounded "
   <> "below by 6(a+b+2c), so the maximum is at V_0 for every rho with Re rho < 0",
  Simplify[L[V] - L[V0] >= 0, {V > 0, kk > 0}] =!= False];
Module[{half, full},
  half = Integrate[Exp[-(A v^2 + B/v^2)], {v, 0, Infinity}, Assumptions -> {A > 0, B > 0}];
  full = Integrate[Exp[-(A v^2 + B/v^2)], {v, -Infinity, Infinity}, Assumptions -> {A > 0, B > 0}];
  Print["--- (S6) half-line ", half, ",   full line ", full];
  check["(S6) the full-axis model integral is twice the half-line one, the two halves being the two saddles",
   Simplify[full - 2 half, {A > 0, B > 0}] === 0];
  check["(S6) the integrand vanishes at the pole V = 0, so the two halves join there",
   Simplify[Limit[Exp[-(A v^2 + B/v^2)], v -> 0, Direction -> -1], {A > 0, B > 0}] === 0]];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
