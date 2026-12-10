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
(* e7lg-shift.wls : the shift structure (S) of the E7 56-curve.
   Claim to test: with the normalisation u[0] = 1, lambda enters P only through a single fundamental character,
   P(lambda) = P(0) with u[k] -> u[k] + sg lambda, for exactly one pair (k, sg).  This is the hypothesis called (S)
   in e7lg/pole-contours.md, the gate on statement (d) (the twisted-period property on the pole contours), and the
   E7 analogue of P = Q(Y_3 -> Y_3 - Lambda) for E6.
   Method: each of the 14 pairs (k, sg) is first tested by EXACT rational evaluation at one rational point.  A nonzero
   value there is a proof that the pair fails, so this step rules pairs out rigorously and cheaply; the surviving pair
   is then certified by an exact polynomial expansion, and so is the resulting shift identity.
   Also checked: the lambda^3 coefficient is independent of u[1..7] and equals the expected A_3 up to sign (this is the
   fact used in step (a.3) of the lifting proof).
   PASS/FAIL; exit code 1 on any failure. *)
dir = pkgData <> "/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
T0 = AbsoluteTime[];
P = Get[dir <> "e7lg/curveE7-raw.m"];
Print["leaf count of the raw curve: ", LeafCount[P], "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
P0 = Expand[P /. u[0] -> 1];
check["P is cubic in lambda", Exponent[P0, \[Lambda]] == 3];
dl = D[P0, \[Lambda]];
du = Association[Table[k -> D[P0, u[k]], {k, 1, 7}]];
pt = Join[{\[Mu] -> 7/5, \[Lambda] -> 13/11}, Table[u[k] -> {3/2, 5/3, -7/4, 2/5, 11/6, -3/7, 4/9}[[k]], {k, 1, 7}]];
dlv = dl /. pt; duv = Association[Table[k -> (du[k] /. pt), {k, 1, 7}]];
check["the point is non-degenerate: dP/dlambda does not vanish there", dlv =!= 0];
cand = Select[Tuples[{Range[7], {1, -1}}], (dlv - #[[2]] duv[#[[1]]]) === 0 &];
Print["pairs (k, sign) surviving the rational point: ", cand, "   (", 14 - Length[cand], " of 14 ruled out exactly)"];
check["exactly one pair survives the rational point", Length[cand] == 1];
If[Length[cand] == 1,
  Module[{k = cand[[1, 1]], sg = cand[[1, 2]]},
   Print["candidate: lambda enters through u[", k, "] with sign ", sg, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
   check["CERTIFIED exactly: dP/dlambda = " <> ToString[sg] <> " dP/du[" <> ToString[k] <> "]",
    Expand[dl - sg du[k]] === 0];
   check["CERTIFIED exactly: P(lambda) = P(0) with u[" <> ToString[k] <> "] -> u[" <> ToString[k] <> "] + " <>
      ToString[sg] <> " lambda   (this is (S))",
    Expand[P0 - ((P0 /. \[Lambda] -> 0) /. u[k] -> u[k] + sg \[Lambda])] === 0];
   check["control: the opposite sign fails at the rational point", (dlv + sg duv[k]) =!= 0]]];
c3 = Coefficient[P0, \[Lambda], 3];
check["the lambda^3 coefficient is independent of u[1..7]", FreeQ[c3, u[_]]];
Print["lambda^3 coefficient, factored: ", Factor[c3]];
check["the lambda^3 coefficient is +-(mu-1)^2 mu^22 (mu+1)^2 (mu^2+1)^4",
  MemberQ[{1, -1}, Simplify[c3/((\[Mu] - 1)^2 \[Mu]^22 (\[Mu] + 1)^2 (\[Mu]^2 + 1)^4)]]];
Print["done in ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
