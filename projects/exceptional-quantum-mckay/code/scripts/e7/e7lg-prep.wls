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
(* e7lg-prep.wls : one-off cache for the weighted local models of the E7 56-curve at mu = i (e7lg-model2.wls).
   For j = 0..3 and n = 0..NV, S_jn(u) is the coefficient of lambda^j v^n in P(i e^v, lambda; u), where u = (u1..u7) are
   the fundamental characters of the nodes E1..E7 (CurveE7.nb, with u0 = 1).  T_jn(dd) is its Taylor polynomial at the
   orbifold point u = Wxi = (-2,3,-3,0,1,0,0), of total degree <= KO in dd = u - Wxi.  It is computed monomial by monomial
   from the exponent vectors of S_jn, so no discarded order is ever expanded (e7lg-model.wls expanded everything and spent
   1912 s on this step).  Exact throughout; the unit i = w^12 of Q(zeta_48) is written I here.
   Writes e7lg-taylor-KO4-NV9.mx (symbol taylorData).  Prints PASS/FAIL; exit code 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
dir = pkgData <> "/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
KO = 4; NV = 9;
uv = Table[u[i], {i, 7}]; ddv = Table[dd[i], {i, 7}]; Wxi = {-2, 3, -3, 0, 1, 0, 0};

Praw = Get[dir <> "e7lg/curveE7-raw.m"];
P1 = Expand[Praw /. u[0] -> 1];
Acoef = Table[CoefficientList[Coefficient[P1, \[Lambda], j], \[Mu]], {j, 0, 3}];
(* v-expansion at mu = i:  A_j(i e^v) = sum_n v^n/n! sum_k c_jk(u) i^k k^n  (the n = 0 factor written as 1, not k^0) *)
Sjn = Table[Expand[Sum[Acoef[[j + 1, k + 1]] I^k If[n == 0, 1, k^n], {k, 0, Length[Acoef[[j + 1]]] - 1}]/n!], {j, 0, 3}, {n, 0, NV}];
Print["[", tm[], " s] S_jn built"];
check["the S_jn are polynomials in u1..u7 (no other symbol)", Complement[Variables[Flatten[Sjn]], uv] === {}];

mIdx = Select[Tuples[Range[0, KO], 7], Total[#] <= KO &];
Print["multi-indices of total degree <= ", KO, ": ", Length[mIdx]];

taylorPoly[f_] := Module[{cr, ex, cv, g},
   cr = CoefficientRules[f, uv];
   If[cr === {}, 0,
    ex = cr[[All, 1]]; cv = cr[[All, 2]];
    (* g[[i, k+1]]: the vector over the monomials of Binomial[e_i, k] Wxi_i^(e_i - k), with 0^0 = 1 *)
    g = Table[With[{col = ex[[All, i]]},
       If[Wxi[[i]] == 0, 1 - Unitize[col - k], Binomial[col, k] Wxi[[i]]^Clip[col - k, {0, Infinity}]]], {i, 7}, {k, 0, KO}];
    Total[Table[(cv . (Times @@ Table[g[[i, kv[[i]] + 1]], {i, 7}])) (Times @@ (ddv^kv)), {kv, mIdx}]]]];

Staylor = Table[taylorPoly[Sjn[[j + 1, n + 1]]], {j, 0, 3}, {n, 0, NV}];
Print["[", tm[], " s] Taylor data built; nonzero entries: ", Count[Flatten[Staylor], Except[0]], " of ", 4 (NV + 1)];

check["T_jn(0) = S_jn(Wxi) for all j, n",
  And @@ Flatten[Table[Expand[(Staylor[[j + 1, n + 1]] /. Thread[ddv -> 0]) - (Sjn[[j + 1, n + 1]] /. Thread[uv -> Wxi])] === 0, {j, 0, 3}, {n, 0, NV}]]];
check["every T_jn has total degree <= KO in dd",
  And @@ Flatten[Table[With[{p = Staylor[[j + 1, n + 1]]}, p === 0 || Max[Total /@ CoefficientRules[p, ddv][[All, 1]]] <= KO], {j, 0, 3}, {n, 0, NV}]]];

(* Exact check along integer directions r: T_jn(t r) equals S_jn(Wxi + t r) truncated at t^KO, the latter by full expansion. *)
SeedRandom[20260915];
dirs = Table[RandomInteger[{-3, 3}, 7], {3}];
pairs = {{0, 0}, {0, 4}, {1, 3}, {2, 7}, {2, 9}};
Do[Module[{f = Sjn[[jn[[1]] + 1, jn[[2]] + 1]], tp = Staylor[[jn[[1]] + 1, jn[[2]] + 1]], exact, trunc, lhs, exact2, trunc2},
   exact = Expand[f /. Thread[uv -> Wxi + t r]];
   trunc = Sum[Coefficient[exact, t, m] t^m, {m, 0, KO}];
   lhs = Expand[tp /. Thread[ddv -> t r]];
   check["T_" <> ToString[jn] <> " along r = " <> ToString[r] <> "  (t-degree of the truncation: " <> ToString[Exponent[trunc, t]] <> ")",
    Expand[lhs - trunc] === 0];
   (* control: the Taylor data along r must not reproduce the truncation along a different direction *)
   exact2 = Expand[f /. Thread[uv -> Wxi + t (r + 1)]];
   trunc2 = Sum[Coefficient[exact2, t, m] t^m, {m, 0, KO}];
   If[Expand[trunc2 - trunc] =!= 0,
    check["  control: the direction r + (1,...,1) is detected", Expand[lhs - trunc2] =!= 0],
    Print["  (control not applicable: the truncations along r and r + (1,...,1) coincide)"]]],
  {jn, pairs}, {r, dirs}];

taylorData = <|"KO" -> KO, "NV" -> NV, "Wxi" -> Wxi, "Staylor" -> Staylor|>;
DumpSave[pkgOut <> "/e7lg-taylor-KO4-NV9.mx", taylorData];
Print["[", tm[], " s] wrote e7lg-taylor-KO4-NV9.mx"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
