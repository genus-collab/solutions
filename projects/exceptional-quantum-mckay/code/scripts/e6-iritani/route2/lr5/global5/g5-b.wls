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
(* g5-b.wls -- agent global5 (item 5 = G3), 29 Sep 2026: NUMERICAL checks of the global bound.
   Data: h1 = -1/50 - i, the cluster ray periods (T = R^{-1} Pi, 60 digits, t in [4, 20]); h2 = -1/50 + i/2 and h3 = -1/30 + i/20 (verify/data/hthim-*.m);
   h4 = -3/10 + i/5 (frame/data/fthim-*.m).  Rem_b = T_b - sum_c M_bc J_c.
   1. h1: the remainders and the column-scale ratios rho_bc = |Rem_b|/|M_bc J_c|.
   2. h1, A POSTERIORI column decomposition.  If A^{-1} = R M (item-3 claim) then, by agent frame's F1/F2, T_b = sum_c M_bc J^Z_c EXACTLY, i.e.
        Rem_b(t) = sum_p M_bp J_p delta_p + (M_b1C J_1C + M_bw J_w) delta_C + M_bw J_1C delta'_C,
      with delta = (5 isolated-point corrections, delta_C, delta'_C) INDEPENDENT of the row b and equal to Q-power series with first term e^{-t} x const
      (Q1, Q2, Q3 have |Q| = e^{-t} along d).  The 7 x 7 system is solved at every t; the prediction is f_c(t) = e^t delta_c(t) = K_c + K'_c e^{-t} + O(e^{-2t}).
      Test: a least-squares fit of f_c on [10, 20] to K + K' e^{-t} + K'' e^{-2t} leaves a residual <= 1e-6 max|f_c|.  Controls (each must leave a residual
      > 1e-2 max|f_c| in some column): labelling A; trop-c's eps_{1'} = -1; T[1] p5 entry 1 -> 1 + q^4; T[2] p6 entry q^2 + q^8 -> q^2 + q^6.
   3. h1, the A PRIORI located bound B_b(t) (g5-lib boundTerms, optimised splits; halfway at t = 20) against |Rem_b| at t = 8, 12, 16, 20; the column-by-column
      a priori bounds against the a posteriori column errors of 2; decay rates.  Controls: the omega entry of T[1] changed by q^2 and the row T[1'] negated
      must violate the bound at t = 20.
   4. h2, h3, h4: |Rem_b| <= B_b(t; h) for every available thimble.
   All thresholds fixed before the first run. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/global5/g5-lib.wl"];
Print["g5-b.wls  ", DateString[], "  ", $Version];
prec = 50; out = <||>;
h1 = -1/50 - I; h2 = -1/50 + I/2; h3 = -1/30 + I/20; h4 = -3/10 + I/5;

section["0. data"];
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
chk["the cluster data are at h1 = -1/50 - i", ("h" /. rp) === h1];
tAll = Sort[Intersection @@ Table[#["t"] & /@ ("samples" /. perRay[[k + 1]]), {k, 0, 6}]];
tGrid = Select[tAll, # >= 4 &];
Rnum = N[Rsym /. q -> Exp[I Pi h1], 60];
Tclus = Association[Table[tv -> LinearSolve[Rnum, Table[SelectFirst["samples" /. perRay[[k + 1]], #["t"] == tv &]["period"], {k, 0, 6}]], {tv, tGrid}]];
Print["  common t grid: ", Length[tGrid], " points in [", First[tGrid], ", ", Last[tGrid], "]"];
coefOf[Mm_, hv_] := Table[coefM[Mm[[b]], c, hv, prec], {b, 7}, {c, 7}];
coef1 = coefOf[ML, h1];
Jt1 = Association[Table[tv -> Table[Jf[c, h1, tv, prec], {c, 7}], {tv, tGrid}]];
rem[cf_, tv_] := Tclus[tv] - cf . Jt1[tv];

section["1. h1: remainders and column-scale ratios"];
Do[Print["  t = ", tv, ": |Rem_b|/|kappa_C^h| = ", e2 /@ (Abs[rem[coef1, tv]]/Abs[kC[h1, tv]])], {tv, {8, 12, 16, 20}}];
Do[Print["  T[", labels[[b]], "] rho_bc(20) = |Rem|/|M_bc J_c|: ", Table[colNames[[c]] -> e2[Abs[rem[coef1, 20][[b]]]/Abs[coef1[[b, c]] Jt1[20][[c]]]], {c, 7}]], {b, 7}];

section["2. h1: a posteriori column decomposition Rem_b = sum_c M_bc J_c delta_c (delta row-independent)"];
sysA[cf_, tv_] := Module[{J = Jt1[tv]}, Table[Join[Table[cf[[b, c]] J[[c]], {c, 5}], {cf[[b, 6]] J[[6]] + cf[[b, 7]] J[[7]], cf[[b, 7]] J[[6]]}], {b, 7}]];
deltaOf[cf_, tv_] := LinearSolve[sysA[cf, tv], rem[cf, tv]];
tFit = Select[tGrid, 10 <= # <= 20 &];
fitF[cf_] := Module[{fs = Table[Exp[tv] deltaOf[cf, tv], {tv, tFit}], res},
   res = Table[Module[{y = fs[[All, c]], A, sol, r},
      A = N[Table[{1, Exp[-tv], Exp[-2 tv]}, {tv, tFit}], prec];
      sol = LeastSquares[A, y]; r = Max[Abs[A . sol - y]]/Max[Abs[y]];
      <|"K" -> sol[[1]], "K1" -> sol[[2]], "res" -> r, "f10" -> y[[1]], "f20" -> y[[-1]]|>], {c, 7}];
   res];
names7 = {"E1^E2", "p1", "E4^E5", "p5", "p6", "delta_C", "delta'_C"};
fitB = fitF[coef1];
Do[Print["  ", names7[[c]], ": K = e^t delta -> ", ToString[N[fitB[[c]]["K"], 8], InputForm], ";  |f(10)|, |f(20)| = ", e2[fitB[[c]]["f10"]], ", ", e2[fitB[[c]]["f20"]],
   ";  K' = ", e2[fitB[[c]]["K1"]], ";  fit residual / max|f| = ", e2[fitB[[c]]["res"]]], {c, 7}];
chk["h1: each of the 7 row-independent corrections satisfies e^t delta_c(t) = K + K' e^{-t} + K'' e^{-2t} on [10, 20] to 1e-6 (the a posteriori column-by-column form, rate 1 in every column)",
  Max[#["res"] & /@ fitB] <= 10^-6];
Module[{d20 = deltaOf[coef1, 20]},
 Print["  a posteriori column errors at t = 20: |delta_c| = ", Table[names7[[c]] -> e2[d20[[c]]], {c, 7}], "  (e^{-20} = ", e2[Exp[-20.]], ")"]];
out["aposteriori"] = fitB;
(* controls *)
MA = Table[rowFromC[tg["CtargetA"][[b]]], {b, 7}];
Mflip = ReplacePart[ML, 2 -> -ML[[2]]];
Mp5 = ReplacePart[ML, {1, 4} -> 1 + q^4];
Mp6 = ReplacePart[ML, {5, 5} -> q^2 + q^6];
Do[Module[{fc = fitF[coefOf[cc[[2]], h1]], mr},
   mr = Max[#["res"] & /@ fc];
   Print["  control ", cc[[1]], ": max fit residual / max|f| = ", e2[mr], ";  per column ", e2 /@ (#["res"] & /@ fc)];
   ctrl["a posteriori decomposition with " <> cc[[1]] <> ": the corrections are no longer K + O(e^{-t}) (residual > 1e-2 in some column)", mr > 10^-2]],
  {cc, {{"labelling A", MA}, {"eps_{1'} = -1 (row T[1'] negated)", Mflip}, {"T[1] p5 entry 1 + q^4", Mp5}, {"T[2] p6 entry q^2 + q^6", Mp6}}}];

section["3. h1: the a priori located bound (g5-lib) against |Rem_b|"];
pathsO = Association[Table[l -> pathOf[l, splitsOpt], {l, labels}]];
pathsH = Association[Table[l -> pathOf[l, splitsHalf], {l, labels}]];
tB = {8, 12, 16, 20};
bnd = Association[Table[{l, tv} -> boundTerms[pathsO[l], splitsOpt, h1, tv], {l, labels}, {tv, tB}]];
okB = True; ratios = {};
Do[Module[{b = First[Flatten[Position[labels, l]]], B, R, dom},
   B = boundTotal[bnd[{l, tv}]]; R = Abs[rem[coef1, tv][[b]]];
   dom = First[MaximalBy[bnd[{l, tv}], #["val"] &]];
   AppendTo[ratios, R/B];
   If[! (R <= B), okB = False];
   If[tv == 20 || tv == 8, Print["  T[", l, "] t = ", tv, ": |Rem| = ", e2[R], ", B = ", e2[B], ", |Rem|/B = ", e2[R/B], ";  largest term: ", dom["kind"], " at level ", dom["loc"],
     " (", e2[dom["val"]], ")"]]], {l, labels}, {tv, tB}];
chk["h1: |Rem_b(t)| <= B_b(t) for all 7 strings at t = 8, 12, 16, 20 (optimised splits)", okB];
Print["  |Rem|/B over all (b, t): max ", e2[Max[ratios]], ", min ", e2[Min[ratios]]];
Module[{okH = True},
 Do[Module[{b = First[Flatten[Position[labels, l]]], B}, B = boundTotal[boundTerms[pathsH[l], splitsHalf, h1, 20]];
   If[! (Abs[rem[coef1, 20][[b]]] <= B), okH = False]; Print["  halfway splits, T[", l, "], t = 20: B = ", e2[B], ", |Rem|/B = ", e2[Abs[rem[coef1, 20][[b]]]/B]]], {l, labels}];
 chk["h1: |Rem_b(20)| <= B_b(20) with the halfway splits as well", okH]];
(* decay rates: observed rate of |Rem|/|kappa_C| on [10,20] versus the a priori rate c(a) = min_L (rho(L) + a (L - 38)), a = 1/50, and of B itself *)
fitRate[pts_] := -LeastSquares[N[Table[{1, p[[1]]}, {p, pts}]], N[pts[[All, 2]]]][[2]];
cA = Min[Table[rhoFun[L, splitsOpt] + (1/50) (L - 38), {L, Union[Join[Table[38 + k/240, {k, 0, 1919}], splitsOpt, levList]]}]];
okR = True;
Do[Module[{b = First[Flatten[Position[labels, l]]], obs, bR},
   obs = fitRate[Table[{tv, Log[Abs[rem[coef1, tv][[b]]]/Abs[kC[h1, tv]]]}, {tv, tFit}]];
   bR = fitRate[Table[{tv, Log[boundTotal[bnd[{l, tv}]]/Abs[kC[h1, tv]]]}, {tv, {12, 16, 20}}]];
   Print["  T[", l, "]: observed rate of |Rem|/|kappa_C| = ", f3[obs], ";  rate of B/|kappa_C| = ", f3[bR], ";  a priori rate c(1/50) = ", f3[cA]];
   If[! (obs >= cA), okR = False]], {l, labels}];
chk["h1: every observed remainder rate (relative to kappa_C) is at least the a priori rate c(1/50)", okR];
(* column by column (informative: the charging of an error term to a column is not unique, so column bounds of two decompositions are not comparable
   entry by entry; the pass/fail content is |Rem_b| <= B_b above) *)
Module[{tv = 20, d = deltaOf[coef1, 20], obsEps},
 obsEps = Join[Abs[d[[1 ;; 5]]], {Abs[d[[6]]], Abs[d[[6]] + Jt1[20][[6]]/Jt1[20][[7]] d[[7]]]}];
 Print["  a posteriori relative column errors at t = 20 (row-independent): ", Table[colNames[[c]] -> e2[obsEps[[c]]], {c, 7}]];
 Do[Module[{b = First[Flatten[Position[labels, l]]], bc = boundByCol[bnd[{l, tv}]], epsB},
    epsB = Table[If[c == 6, 0, bc[[c]]/Abs[coef1[[b, c]] Jt1[tv][[c]]]], {c, 7}];
    Print["  T[", l, "] t = 20: a priori charged eps_bc bounds (C-located terms charged to omega): ", Table[colNames[[c]] -> e2[epsB[[c]]], {c, 7}]]], {l, labels}]];
(* controls of the a priori bound *)
Module[{cfw = coefOf[ReplacePart[ML, {1, 7} -> -1 - q^2], h1], cff = coefOf[Mflip, h1], Bw, Bf},
 Bw = boundTotal[bnd[{"1", 20}]]; Bf = boundTotal[bnd[{"1'", 20}]];
 Print["  controls at t = 20: |T - M'J| / B for T[1] omega entry -1 - q^2: ", e2[Abs[rem[cfw, 20][[1]]]/Bw], ";  T[1'] negated: ", e2[Abs[rem[cff, 20][[2]]]/Bf]];
 ctrl["the omega entry of T[1] changed by q^2 violates the a priori bound at t = 20", Abs[rem[cfw, 20][[1]]] > Bw];
 ctrl["the row T[1'] negated (trop-c's eps) violates the a priori bound at t = 20", Abs[rem[cff, 20][[2]]] > Bf];
 Do[Module[{cfx = coefOf[cc[[2]], h1], b = cc[[3]]},
    Print["  informative: ", cc[[1]], ": |T - M'J|/B at t = 20 = ", e2[Abs[rem[cfx, 20][[b]]]/boundTotal[bnd[{labels[[b]], 20}]]]]],
  {cc, {{"labelling A, row T[1']", MA, 2}, {"labelling A, row T[2']", MA, 6}, {"T[1] p5 entry 1 + q^4", Mp5, 1}, {"T[2] p6 entry q^2 + q^6", Mp6, 5}}}]];
out["bound"] = Association[Table[{l, tv} -> <|"B" -> boundTotal[bnd[{l, tv}]], "byCol" -> boundByCol[bnd[{l, tv}]],
      "top" -> Take[ReverseSortBy[bnd[{l, tv}], #["val"] &], 5]|>, {l, labels}, {tv, tB}]];

section["4. other h: the thimbles of verify (h1 calibration, h2, h3) and frame (h4)"];
files = Join[FileNames["hthim-*.m", scr <> "/route2/lr/verify/data"], FileNames["fthim-*.m", scr <> "/route2/lr5/frame/data"]];
okO = True;
Do[Module[{d = Global`pkgGet[f], b, hv, tv, cf, Jv, R, B, pth},
   hv = d["h"]; tv = d["t"]; b = First[Flatten[Position[labels, d["label"]]]];
   cf = Table[coefM[ML[[b]], c, hv, 40], {c, 7}]; Jv = Table[Jf[c, hv, tv, 40], {c, 7}];
   R = Abs[d["T"] - cf . Jv];
   pth = pathsO[d["label"]]; B = boundTotal[boundTerms[pth, splitsOpt, hv, tv]];
   Print["  ", FileNameTake[f], ": h = ", ts[hv], ", t = ", tv, ": |Rem|/|kappa_C| = ", e2[R/Abs[kC[hv, tv, 30]]], ", B/|kappa_C| = ", e2[B/Abs[kC[hv, tv, 30]]],
    ", |Rem|/B = ", e2[R/B], ";  column ratios |Rem|/|M_bc J_c| = ", e2 /@ Table[R/Abs[cf[[c]] Jv[[c]]], {c, 7}]];
   If[! (R <= B), okO = False]], {f, files}];
chk["|Rem_b| <= B_b(t; h) for every available thimble at h1 (low precision), h2, h3, h4", okO];

Global`pkgPut[out, g5Dir <> "/data/g5-b.m"];
summaryExit[];
