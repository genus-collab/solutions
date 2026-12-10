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
(* ::Package:: *)

(* probe-E7slice.wls  (exploratory)
   Is the fixed locus of the outer Z2 of 2T (E6: tau_[3'] = tau_[3], tau_[6'] = tau_[6]) the 2T-slice of 2O
   (E7: tau_[8] = tau_[8'] = tau_[4'] = 0)?  Compared through total degree 4 in tau, all components, all powers of z,
   with iota: 1^{2O}_[3] -> 1_[3] + 1_[3'], 1^{2O}_[6] -> 1_[6] + 1_[6'], 1_[-1], 1_[4] unchanged.
   Data: jop-e6-NJ6.m (E6 J^OP through degree 6) and jop-e7-NJ4.m (E7 J^OP through degree 4), both lam = 1. *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm]]]]]];
P = pkgData <> "";
f6 = P <> "/e6/jop-e6-NJ6.m"; f7 = P <> "/e7/jop-e7-NJ4.m";
Print["probe-E7slice.wls   ", DateString[]];
Do[Print["  input ", f, " MD5 ", IntegerString[FileHash[f, "MD5"], 16, 32]], {f, {f6, f7}}];

e6 = Get[f6]; e7 = Get[f7];
J6 = "J" /. e6; v6 = "vars" /. e6; J7 = "J" /. e7; v7 = "vars" /. e7;
chk["conventions: E6 components 0,[-1],[4],[3],[3'],[6],[6'] with 6 variables; E7 components 0,[-1],[4],[3],[6],[8],[8'],[4'] with 7 variables; both lam = 1",
  ("compNames" /. e6) === {"0", "[-1]", "[4]", "[3]", "[3']", "[6]", "[6']"} && ("compNames" /. e7) === {"0", "[-1]", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"} &&
   Length[v6] == 6 && Length[v7] == 7 && StringContainsQ["note" /. e6, "lam = 1"] && StringContainsQ["note" /. e7, "lam = 1"]];

trunc[e_, d_] := Module[{ex = Expand[e /. Thread[{a, b, s, r} -> ep {a, b, s, r}]]}, Expand[Sum[Coefficient[ex, ep, k], {k, 0, d}]]];
s7 = Thread[v7 -> {a, b, s, r, 0, 0, 0}];           (* the 2T-slice of 2O *)
s6 = Thread[v6 -> {a, b, s, s, r, r}];              (* the fixed locus of the outer Z2 of 2T *)
J7S = trunc[# /. s7, 4] & /@ J7;
J6S = trunc[# /. s6, 4] & /@ J6;

chk["closure on the E7 side: the [8], [8'], [4'] components of J^OP vanish on the 2T-slice (through degree 4)", J7S[[6 ;; 8]] === {0, 0, 0}];
chk["symmetry on the E6 side: on the fixed locus J_[3'] = J_[3] and J_[6'] = J_[6] (through degree 4)", J6S[[5]] === J6S[[4]] && J6S[[7]] === J6S[[6]]];
map = {1, 2, 3, 4, 6};                               (* E7 component c <-> E6 component map[[c]] *)
nz = Length[Flatten[Table[DeleteCases[Flatten[CoefficientRules[Expand[J7S[[c]] z^4], {a, b, s, r, z}]], 0], {c, 5}]]];
nzT = Total[Table[Count[CoefficientRules[Expand[J7S[[c]] z^4], {a, b, s, r, z}], ({ea_, eb_, es_, er_, _} -> co_) /; (es + er > 0 && ea + eb + es + er >= 3 && co =!= 0)], {c, 5}]];
chk["IDENTITY: J^OP of E7 on the 2T-slice = J^OP of E6 on the outer fixed locus, components 0, [-1], [4], [3], [6], through degree 4, every power of z (" <>
   ToString[nz] <> " nonzero coefficients; " <> ToString[nzT] <> " of degree 3 or 4 involve tau_[3] or tau_[6])",
  And @@ Table[Expand[J7S[[c]] - J6S[[map[[c]]]]] === 0, {c, 5}] && nzT > 0];
Print["  example, the [3]-component at degree 3 (E7 slice): ", Expand[Coefficient[trunc[J7S[[4]], 3] - trunc[J7S[[4]], 2], z, -2]]];

chk["CONTROL: E6 with tau on [3] and [6] only (tau_[3'] = tau_[6'] = 0, not the fixed locus) does not match",
  ! (And @@ Table[Expand[J7S[[c]] - trunc[J6[[map[[c]]]] /. Thread[v6 -> {a, b, s, 0, r, 0}], 4]] === 0, {c, 5}])];
chk["CONTROL: exchanging the roles of [3] and [6] in the identification does not match",
  ! (And @@ Table[Expand[(J7S[[c]] /. {s -> r, r -> s}) - J6S[[{1, 2, 3, 6, 4}[[c]]]]] === 0, {c, 5}])];
chk["CONTROL: iota without the factor structure (E6 tau_[3'] = -tau_[3], tau_[6'] = -tau_[6]) does not match",
  ! (And @@ Table[Expand[J7S[[c]] - trunc[J6[[map[[c]]]] /. Thread[v6 -> {a, b, s, -s, r, -r}], 4]] === 0, {c, 5}])];

Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
chk["no Mathematica message was displayed during the run (" <> ToString[Length[$msgLog]] <> " recorded)", $msgLog === {}];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
