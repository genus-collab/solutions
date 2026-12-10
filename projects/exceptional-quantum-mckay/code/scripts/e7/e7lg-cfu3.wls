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
(* e7lg-cfu3.wls : (CFU0) at the other collision point, Lambda_0 = -2 (the C6 pair).
   There the leading pinch part has minimal weight 3 and, after the L-free factor 128 V is dropped, degree 1 in L and
   4 in V -- the shape of a SINGLE model factor.  Tested: the essential part is const (V^2 L - k V^4 - kappa) with
   k = -36 (from Lambda_0 = -2 cosh 6 v) and kappa = -(a-b)^2/8 (the far-field constant of e7lg-match.wls).
   PASS/FAIL; exit 1 on failure. *)
$HistoryLength = 0; nFail = 0; check[nm_, ok_] := If[TrueQ[ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
cyc = w^16 - w^8 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
data = Get[dir <> "e7lg/e7lg-inner-trans.m"];
supp = "support" /. Normal[data]; coef = "coef" /. Normal[data];
terms = Flatten[Table[Module[{c = coef[nq] /. Lam -> -2 + l, n = nq[[1]], q = nq[[2]], ser},
    ser = CoefficientList[Expand[c], l];
    Table[{n/2 + q + (j - 1), Expand[ser[[j]] V^n L^(j - 1)]}, {j, Length[ser]}]], {nq, supp}], 1];
terms = Select[terms, #[[2]] =!= 0 &];
F = Expand[Total[Select[terms, #[[1]] == Min[terms[[All, 1]]] &][[All, 2]]]];
FE = Times @@ (First /@ Select[FactorList[F], ! FreeQ[First[#], L] &]);
k = -36; kap = -(a - b)^2/8;
cst = Simplify[Coefficient[FE, L, 1]/V^2];
Print["essential part: degree in L = ", Exponent[FE, L], ", in V = ", Exponent[FE, V], ";  constant = ", cst];
G = Expand[cst (V^2 L - k V^4 - kap)];
check["(CFU0) at Lambda_0 = -2 the essential pinch part IS the Bessel model V^2 L + 36 V^4 + (a-b)^2/8", zeroQ[FE - G]];
Module[{Lv = k V^2 + kap/V^2, crit, vals, sec},
  crit = V /. Solve[D[Lv, V] == 0, V];
  vals = Union[Simplify[Lv /. V -> #] & /@ crit]; sec = Union[Simplify[D[Lv, {V, 2}] /. V -> #] & /@ crit];
  Print["   critical values ", vals, ",  L'' = ", sec, ",  expected +-2 Sqrt[k kappa] = +-3 Sqrt[2] (a-b)"];
  check["the critical values are +-3 Sqrt2 (a-b), the C6 pair's characters", zeroQ[Times @@ (vals^2 - 18 (a - b)^2)]];
  check["the critical points are Morse, L'' = 8k = -288", And @@ (zeroQ[# - 8 k] & /@ sec)]];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
