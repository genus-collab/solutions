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
(* e7lg-detect.wls
   INDEPENDENT validation of the "minimum pairwise separation" collision detector.
   Written from scratch; no other e7lg script is read or reused.

   Curve : P(lambda,mu;u) from curveE7-raw.m, deg 3 in lambda, deg 56 in mu.
   Point : orbifold point tau=0, u[0..7] = {1,-2,3,-3,0,1,0,0}.
   Sheets: with Lambda = -lambda and mu = I E^v the exact closed forms are
             C4 : Lambda = 2 Cosh[4v],  C6 : Lambda = -2 Cosh[6v],  C12: Lambda = 2 Cosh[12v].
   Known exact collisions: C12=C6 at v = I Pi/18 (both = -1); C4=C6 at v = I Pi/10.
   Far-from-collision control point: v = 0.3 I.

   Method: substitute NUMERIC mu and u into the raw expression (no Expand/Together),
   let Plus auto-collect powers of lambda, read off the cubic, solve at high precision.
*)

$HistoryLength = 0;

nCheck = 0; nFail = 0;
rep[lbl_, ok_, extra_: ""] := (
  nCheck++;
  If[TrueQ[ok],
    Print["PASS  ", lbl, If[extra === "", "", "   [" <> ToString[extra] <> "]"]],
    nFail++;
    Print["FAIL  ", lbl, If[extra === "", "", "   [" <> ToString[extra] <> "]"]]];
  TrueQ[ok]);

sci[x_] := ToString[N[x, 5]];

root = pkgData <> "/e7lg";
file = root <> "/curveE7-raw.m";

Print["============================================================"];
Print["e7lg-detect.wls  -- independent test of the collision detector"];
Print["============================================================"];
Print["[load] ", file];
{tload, P} = AbsoluteTiming[Get[file]];
Print["[load] ", Round[tload, 0.01], " s   LeafCount = ", LeafCount[P],
      "   ByteCount = ", ByteCount[P]];
rep["curve file loaded, large nonatomic expression", !AtomQ[P] && LeafCount[P] > 100000,
    "leaves=" <> ToString[LeafCount[P]]];

PREC  = 250;
uv    = {1, -2, 3, -3, 0, 1, 0, 0};              (* u[0], u[1], ..., u[7] *)
subsU = Table[u[i] -> uv[[i + 1]], {i, 0, 7}];
Print["[point] u[0..7] = ", uv, "   working precision = ", PREC];

(* ---- numeric cubic in lambda at a numeric mu -------------------------------- *)
cubic[muv_] := Module[{e, cl},
  e  = P /. Prepend[subsU, \[Mu] -> muv];
  cl = CoefficientList[e, \[Lambda]];
  cl];

wpOf[cl_] := Module[{ps}, ps = Select[Precision /@ cl, NumberQ]; If[ps === {}, PREC, Floor[Min[ps]]]];

(* ---- the three Lambda = -lambda sheet values at a numeric mu ---------------- *)
LamRoots[muv_] := Module[{cl, wp, sol},
  cl = cubic[muv];
  If[Length[cl] =!= 4, Return[{$Failed, cl}]];
  wp  = wpOf[cl];
  sol = \[Lambda] /. NSolve[cl[[1]] + cl[[2]] \[Lambda] + cl[[3]] \[Lambda]^2 + cl[[4]] \[Lambda]^3 == 0,
                            \[Lambda], WorkingPrecision -> wp];
  {-sol, cl, wp}];

minsep[Ls_]      := Min[Abs[Subtract @@@ Subsets[Ls, {2}]]];
closed[v_]       := SetPrecision[{2 Cosh[4 v], -2 Cosh[6 v], 2 Cosh[12 v]}, PREC];
dev[Ls_, cf_]    := Min[Table[Max[Abs[Ls[[p]] - cf]], {p, Permutations[Range[3]]}]];

(* ---- one sample point ------------------------------------------------------- *)
sample[v_, lbl_, devtol_] := Module[{muv, t, r, Ls, cl, wp, cf, d, dOpp, dWrong, ms},
  muv = SetPrecision[I Exp[v], PREC];
  {t, r} = AbsoluteTiming[LamRoots[muv]];
  If[r[[1]] === $Failed,
    rep[lbl <> ": cubic has degree 3 in lambda", False, "len=" <> ToString[Length[r[[2]]]]];
    Return[$Failed]];
  {Ls, cl, wp} = r;
  rep[lbl <> ": cubic degree 3, leading coeff nonzero", Length[cl] == 4 && cl[[4]] =!= 0];
  cf     = closed[v];
  d      = dev[Ls, cf];
  dOpp   = dev[-Ls, cf];
  dWrong = dev[Ls, SetPrecision[{2 Cosh[5 v], -2 Cosh[6 v], 2 Cosh[12 v]}, PREC]];
  ms     = minsep[Ls];
  Print["   ", lbl, "  t=", Round[t, 0.01], "s  coefPrec=", wp,
        "  minsep=", sci[ms], "  devClosed=", sci[d],
        "  [Lambda=+lambda dev=", sci[dOpp], ", wrong-form dev=", sci[dWrong], "]"];
  rep[lbl <> ": 3 roots match closed forms {2ch4v,-2ch6v,2ch12v}", d < devtol, "dev=" <> sci[d]];
  rep[lbl <> ": closed-form check NON-VACUOUS (wrong form rejected)", dWrong > 10^-3,
      "wrongdev=" <> sci[dWrong]];
  {ms, d, Ls, cl}];

deltas = {10^-3, 10^-5, 10^-7, 10^-9};
dlbl   = {"1e-3", "1e-5", "1e-7", "1e-9"};

ladder[v0_, tag_, devtol_] := Module[{res, ms, ratio, p},
  res = MapThread[sample[v0 + #1, tag <> " d=" <> #2, devtol] &, {deltas, dlbl}];
  If[MemberQ[res, $Failed], Return[$Failed]];
  ms = res[[All, 1]];
  Print["   ", tag, " separations  = ", N[ms, 6]];
  ratio = ms[[1]]/ms[[-1]];
  p     = Log10[ratio]/6;
  Print["   ", tag, " FIRST/LAST ratio = ", N[ratio, 8],
        "    empirical exponent p (sep ~ delta^p) = ", N[p, 6]];
  {ms, ratio, p, res}];

(* ============================ A : POSITIVE CONTROL =========================== *)
Print[""];
Print["=== A. POSITIVE CONTROL: known exact C12/C6 collision at v = I Pi/18 ==="];
Print["    (approach along the real ray v = I Pi/18 + delta, delta real > 0)"];
vA = I Pi/18;
A  = ladder[vA, "A", 10^-80];
If[A === $Failed, Print["ABORT: evaluator failed at A"]; Exit[1]];
{msA, ratioA, pA} = A[[1 ;; 3]];
rep["A: DETECTOR FIRES -- separation collapses by >100x over six decades",
    ratioA > 100, "ratio=" <> sci[ratioA]];
rep["A: separation is monotonically decreasing along the ray",
    And @@ Table[msA[[i]] > msA[[i + 1]], {i, 3}]];

Print[""];
Print["--- A0: exactly AT the collision, v = I Pi/18 ---"];
A0 = sample[vA, "A0 d=0", 10^-40];
If[A0 === $Failed, Print["ABORT at A0"]; Exit[1]];
Print["   Lambda roots at v = I Pi/18 : ", N[A0[[3]], 24]];
Print["   exact expectation           : {2cos(40deg), -1, -1} = ", N[{2 Cos[2 Pi/9], -1, -1}, 24]];
rep["A0: min separation is numerically ZERO at the exact collision point",
    A0[[1]] < 10^-50, "minsep=" <> sci[A0[[1]]]];
rep["A0: the colliding pair sits at Lambda = -1",
    Min[Abs[A0[[3]] + 1]] < 10^-50, "min|Lambda+1|=" <> sci[Min[Abs[A0[[3]] + 1]]]];

(* ============================ C : NEGATIVE CONTROL =========================== *)
Print[""];
Print["=== C. NEGATIVE CONTROL: v = 0.3 I, far from every collision ==="];
vC = 3 I/10;
C1 = ladder[vC, "C", 10^-80];
If[C1 === $Failed, Print["ABORT: evaluator failed at C"]; Exit[1]];
{msC, ratioC, pC} = C1[[1 ;; 3]];
rep["C: detector STAYS FLAT far from a collision (0.5 < ratio < 2)",
    0.5 < N[ratioC] < 2, "ratio=" <> sci[ratioC]];
rep["C: separations are O(1), not small", Min[msC] > 10^-3, "min=" <> sci[Min[msC]]];

(* ============================ B : SECOND POSITIVE ============================ *)
Print[""];
Print["=== B. SECOND POSITIVE CONTROL: known exact C4/C6 collision at v = I Pi/10 ==="];
vB = I Pi/10;
B  = ladder[vB, "B", 10^-80];
If[B === $Failed, Print["ABORT: evaluator failed at B"]; Exit[1]];
{msB, ratioB, pB} = B[[1 ;; 3]];
rep["B: DETECTOR FIRES at the second known collision (ratio > 100)",
    ratioB > 100, "ratio=" <> sci[ratioB]];

(* ============================ D : EVALUATOR SELF-CHECK ======================= *)
Print[""];
Print["=== D. evaluator self-consistency: direct numeric evaluation vs the cubic ==="];
vD   = 3 I/10 + 1/10;
muD  = SetPrecision[I Exp[vD], PREC];
clD  = cubic[muD];
lamD = SetPrecision[7/13 + 5 I/11, PREC];
{tD, valFull} = AbsoluteTiming[P /. Join[{\[Lambda] -> lamD, \[Mu] -> muD}, subsU]];
valCub = clD[[1]] + clD[[2]] lamD + clD[[3]] lamD^2 + clD[[4]] lamD^3;
relD   = Abs[valFull - valCub]/Abs[valFull];
Print["   direct P value = ", N[valFull, 12]];
Print["   cubic  P value = ", N[valCub, 12], "   rel.diff = ", sci[relD], "   t=", Round[tD, 0.01], "s"];
rep["D: reconstructed cubic reproduces the direct full substitution",
    relD < 10^-150, "rel=" <> sci[relD]];
rep["D: direct value is nonzero (check non-vacuous)", Abs[valFull] > 10^-6,
    "|P|=" <> sci[Abs[valFull]]];

(* ============================ SUMMARY ======================================== *)
Print[""];
Print["============================ SUMMARY ============================"];
Print["A  v=I Pi/18 (C12=C6 known collision)"];
Print["   separations at delta = 1e-3,1e-5,1e-7,1e-9 : ", N[msA, 6]];
Print["   first/last ratio = ", N[ratioA, 8], "    exponent p = ", N[pA, 6]];
Print["B  v=I Pi/10 (C4=C6 known collision)"];
Print["   separations = ", N[msB, 6]];
Print["   first/last ratio = ", N[ratioB, 8], "    exponent p = ", N[pB, 6]];
Print["C  v=0.3 I (no collision)"];
Print["   separations = ", N[msC, 6]];
Print["   first/last ratio = ", N[ratioC, 8], "    exponent p = ", N[pC, 6]];
Print[""];
Print["sqrt-branch-point expectation over six decades : ratio 1.0e3 (p=0.5)"];
Print["transversal-crossing expectation              : ratio 1.0e6 (p=1.0)"];
Print["no-collision expectation                      : ratio ~ 1     (p=0)"];
Print[""];
Print["checks run = ", nCheck, "    failures = ", nFail];
Print[If[nFail == 0, "ALL CHECKS PASSED", "THERE WERE FAILURES"]];
Exit[If[nFail == 0, 0, 1]];
