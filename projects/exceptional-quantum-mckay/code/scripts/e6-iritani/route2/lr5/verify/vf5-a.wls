(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* vf5-a.wls -- agent verify5 (adversarial verification of item 5), 29 Sep 2026.  EXACT checks, independent code (nothing from g5-lib):
   1. Levels <kv_c, d> from e6lg-fix lamP/lamC; distinctness; |J_p5/J_C| at h4, t = 10 (frame's 4.65e-11).
   2. An INDEPENDENT implementation of the located rate function rho_S(L) (tails of each arm from the Puiseux orders of its two corner models; the
      corner arm's own theta rates read off local's leading theta forms), the strip half-width a*(S) = min_{L<46} rho_S(L)/(46 - L), min rho, and the
      single-remainder rate c(a) = min_L (rho_S(L) + a (L - 38)) on U; both split sets; an optimisation of a* over split sets (informative).
   3. The QDE conventions (main_E_backup eq:cres with |G| = 24, lambda = nu = 1) against the route-2 J exponents:
        eikonal  <lam_c, a_i><lam_c, a_j> = -24 C_ij + sum_{beta>0} <a_i,beta><a_j,beta><lam_c,beta>   for the 5 points and C,
        log condition at C: <lam_C,a_i> C_3j + <lam_C,a_j> C_3i = sum_{beta>0} <a_i,beta><a_j,beta><a_3,beta>.
      Controls: the identities fail for -lam_p, and the log condition fails at an isolated point.
   Thresholds fixed before the first run. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
scr = Global`pkgSP;
myDir = scr <> "/route2/lr5/verify";
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
Cm = "Cart" /. gd; marks = "marks" /. gd;
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; lamP = "lamP" /. fx; lamC = "lamC" /. fx;
dd = {1, 1, 1, 2, 3, 4};
Print["vf5-a.wls  ", DateString[], "  Cartan ", Cm, "  marks ", marks];
out = <||>;

section["1. levels and the p5/C ratio"];
lev = Join[(#/2) . dd & /@ lamP, {(lamC/2) . dd}];
Print["  levels (E1^E2, p1, E4^E5, p5, p6, C) = ", lev];
chk["levels <lambda/2, d> = (39, 41, 40, 46, 42, 38), pairwise distinct", lev === {39, 41, 40, 46, 42, 38} && DuplicateFreeQ[lev]];
xi = -2 Pi I marks/24;
ratio = Abs[Exp[((-3/10 + I/5)/2) (lamP[[4]] - lamC) . (xi + 10 dd)]];
Print["  |kappa_p5^h/kappa_C^h| at h4 = -3/10 + i/5, t = 10: ", N[ratio, 4], "  (frame: 4.65e-11; exact form e^{8 Re(h) t + (pi/3) Im h} = ", N[Exp[8 (-3/10) 10 + (Pi/3) (1/5)], 4], ")"];
chk["|kappa_p5^h/kappa_C^h| = e^{8 Re h t + (pi/3) Im h} at h4, t = 10", Abs[N[ratio - Exp[-24 + Pi/15], 30]] < 10^-25];

section["2. independent located rate function"];
(* arm tails: Puiseux order x distance to the nearest corner of the arm *)
tail["base", L_] := L - 38;
tail["12", L_] := Which[L <= 39, 39 - L, L <= 41, Min[(L - 39)/2, (41 - L)/2], True, (L - 41)/3];
tail["45", L_] := Which[L <= 40, 40 - L, L <= 46, Min[(L - 40)/2, (46 - L)/2], True, (L - 46)/3];
tail["6", L_] := If[L <= 42, 42 - L, (L - 42)/2];
arms = {"base", "12", "45", "6"};
corners = {38, 39, 40, 41, 42, 46}; armOfC = <|38 -> "base", 39 -> "12", 40 -> "45", 41 -> "12", 42 -> "6", 46 -> "45"|>;
(* the corner arm's own error rates, read off local's leading theta forms (y = e^{(L - p) t}):
   E12: delta (343/81 + 1/y + 2y); E45: delta^2 (2 + 1/y) + delta^3 y; p1: 3 delta/2 + delta^2/(4y) + delta^3/y (+ 0.6 delta y^{-1/2}, g5-lib);
   p6: delta^4 (2 + 1/y); p5: 3 delta^3/2 + delta^8/y (+ 0.6 delta^3 y^{-1/2}); C: absolute O(delta) *)
own[38, L_] := {1};
own[39, L_] := {1, L - 38, 40 - L};
own[40, L_] := {2, L - 38, 43 - L};
own[41, L_] := {1, L - 39, L - 38, (L - 39)/2};
own[42, L_] := {4, L - 38};
own[46, L_] := {3, L - 38, (L - 40)/2};
regOf[L_, S_] := Which[L < S[[1]], 38, L < S[[2]], 39, L < S[[3]], 40, L < S[[4]], 41, L < S[[5]], 42, True, 46];
rho[L_, S_] := Module[{p = regOf[L, S], on = MemberQ[S, L], below},
   If[on,
    below = corners[[Position[corners, p][[1, 1]] - 1]];
    Min[Join[tail[#, L] & /@ arms, own[p, L], own[below, L]]],
    Min[Join[tail[#, L] & /@ DeleteCases[arms, armOfC[p]], own[p, L]]]]];
(* exact evaluation: rho is piecewise linear; its breakpoints are among the splits, the levels and the pairwise crossings of the linear pieces *)
pieces = {L - 38, 39 - L, (L - 39)/2, (41 - L)/2, (L - 41)/3, 40 - L, (L - 40)/2, (46 - L)/2, (L - 46)/3, 42 - L, (L - 42)/2, 1, 2, 3, 4,
   L - 39, 43 - L, 40 - L};
cross = Select[Union[Flatten[Table[L /. Solve[pieces[[i]] == pieces[[j]], L], {i, Length[pieces]}, {j, i + 1, Length[pieces]}]]], NumericQ[#] && 38 <= # <= 46 &];
ptsOf[S_] := Module[{base = Union[Join[corners, S, cross, Range[38, 46, 1/240]]], ext},
   ext = Flatten[Table[{b - 1/10^6, b + 1/10^6}, {b, Join[S, corners]}]];
   Select[Union[Join[base, ext]], 38 <= # < 46 &]];
aStar[S_] := Min[Table[rho[L, S]/(46 - L), {L, ptsOf[S]}]];
minRho[S_] := Min[Table[rho[L, S], {L, ptsOf[S]}]];
cOfA[a_, S_] := Min[Table[rho[L, S] + a (L - 38), {L, Join[ptsOf[S], Range[46, 60, 1/24]]}]];
Sopt = {77/2, 119/3, 81/2, 167/4, 44}; Shalf = {77/2, 79/2, 81/2, 83/2, 44};
Do[Module[{S = s[[2]], as, mr, arg},
   as = aStar[S]; mr = minRho[S];
   arg = Select[ptsOf[S], rho[#, S]/(46 - #) == as &];
   Print["  ", s[[1]], " splits ", S, ": min rho = ", mr, ", a* = ", as, " = ", N[as, 5], ", attained at L = ", arg];
   Print["     rho at splits ", Table[{x, rho[x, S]}, {x, S}], "; at levels ", Table[{x, rho[x, S]}, {x, corners}]];
   Print["     c(a) at a = 1/100, 2/100, 3/100: ", Table[cOfA[a, S], {a, {1/100, 2/100, 3/100}}], "  (8a = 2/25, 4/25, 6/25)"];
   out[s[[1]]] = <|"aStar" -> as, "minRho" -> mr, "arg" -> arg, "cU" -> Table[cOfA[a, S], {a, {1/100, 2/100, 3/100}}]|>], {s, {{"opt", Sopt}, {"half", Shalf}}}];
chk["independent rho: optimised splits give min rho = 1/4 and a* = 1/22 (global5's values)", out["opt"]["minRho"] == 1/4 && out["opt"]["aStar"] == 1/22];
chk["independent rho: halfway splits give min rho = 1/6 and a* = 1/27 (global5's values)", out["half"]["minRho"] == 1/6 && out["half"]["aStar"] == 1/27];
chk["TARGET: c(a) > 8a for a in {1/100, 2/100, 3/100} and c(a) >= 1/4 there (optimised splits)",
  And @@ Table[cOfA[a, Sopt] > 8 a && cOfA[a, Sopt] >= 1/4, {a, {1/100, 2/100, 3/100}}]];
(* sup over the whole disc: c(a) - 8a is decreasing in a? check on a fine grid of a in [1/100, 3/100] *)
chk["TARGET on the whole disc: c(a) - 8a > 0 on a grid of 21 values a in [1/100, 3/100]", And @@ Table[cOfA[a, Sopt] - 8 a > 0, {a, Range[1/100, 3/100, 1/1000]}]];
Print["  informative: c(a) at h4 (a = 3/10): ", cOfA[3/10, Sopt], " (observed remainder rate at h4 ~ 0.93: consistent)"];
(* informative: best a* over split sets on a grid *)
(* the binding split S2 lies between E4^E5 (40) and p1 (41): rho(S2) <= min((S2 - 40)/2, (41 - S2)/2) <= 1/4, so a* <= 1/22 for every split set of
   this bookkeeping; scan S2 with the other splits fixed (informative) *)
best = Module[{bestV = 0, bestS = {}},
   Do[Module[{S = ReplacePart[Sopt, 3 -> s2], v}, v = aStar[S]; If[v > bestV, bestV = v; bestS = S]], {s2, Range[161/4, 163/4, 1/24]}];
   {bestV, bestS}];
Print["  informative: best a* over S2 in [40.25, 40.75] (step 1/24) = ", best[[1]], " = ", N[best[[1]], 5], " at S = ", best[[2]]];
out["best"] = best;

section["3. QDE conventions (eq:cres, |G| = 24, nu = 1) versus the route-2 J exponents"];
(* positive roots by BFS: beta + alpha_i is a root iff <beta, alpha_i> = -1 (simply laced; beta != alpha_i positive) *)
pr[u_, v_] := u . Cm . v;
simple = IdentityMatrix[6];
posRoots = Module[{R = simple, frontier = simple, new},
   While[frontier =!= {},
    new = Union[Flatten[Table[If[pr[b, simple[[i]]] == -1, {b + simple[[i]]}, {}], {b, frontier}, {i, 6}], 2]];
    new = Complement[new, R]; R = Join[R, new]; frontier = new];
   SortBy[R, Total]];
chk["36 positive roots, highest root = marks (1,2,3,2,1,2)", Length[posRoots] == 36 && Last[posRoots] === marks];
Print["  posRoots agree with e6-group-data posRoots: ", Sort[posRoots] === Sort["posRoots" /. gd]];
eik[lam_] := Table[pr[lam, simple[[i]]] pr[lam, simple[[j]]] - (-24 Cm[[i, j]] + Sum[pr[simple[[i]], b] pr[simple[[j]], b] pr[lam, b], {b, posRoots}]), {i, 6}, {j, 6}];
logc[lam_] := Table[pr[lam, simple[[i]]] Cm[[3, j]] + pr[lam, simple[[j]]] Cm[[3, i]] - Sum[pr[simple[[i]], b] pr[simple[[j]], b] pr[simple[[3]], b], {b, posRoots}], {i, 6}, {j, 6}];
eikOK = AllTrue[Join[lamP, {lamC}], Union[Flatten[eik[#]]] === {0} &];
chk["eikonal identity holds exactly for lamP (5 points) and lamC: the route-2 exponents z e^{(1/z)<lam, X>} solve the leading QDE of eq:cres", eikOK];
chk["log condition at C holds exactly: -x_3 e^{(1/z)<lam_C, X>} is the second leading solution (J_omega)", Union[Flatten[logc[lamC]]] === {0}];
ctrl["the eikonal identity fails for -lam_p (wrong sign convention would be detected)", AllTrue[lamP, Union[Flatten[eik[-#]]] =!= {0} &]];
ctrl["the log condition fails at an isolated point (p1)", Union[Flatten[logc[lamP[[2]]]]] =!= {0}];
out["posRoots"] = posRoots;
Global`pkgPut[out, myDir <> "/data/vf5-a.m"];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
