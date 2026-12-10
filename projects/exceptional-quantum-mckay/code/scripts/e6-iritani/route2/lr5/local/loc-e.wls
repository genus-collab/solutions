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
(* loc-e.wls -- agent local, step E: the leading forms of the proved bound functions, two remaining contraction constants, and the
   summary data file data/loc-summary.m (rates, bound functions, check results of loc-c and loc-d).
   E1  leading forms: Theta_p(y) = delta^gamma (a + b/y + c y) + higher order (series in eps = delta^{1/2} at fixed y); DeltaBar, LBar, PhiBar.
   E2  node 3 at high levels: the map Z -> sigma_3 - lambda_C - R_3(u(Z), 1/Z) on |Z + lambda_C| <= nu has derivative
       <= 2 M_3(rho, 2/|Z|)/|Z| (Cauchy on the disc of radius |Z|/2) <= 4 e^{-t/2} M_3(rho, 4 e^{-t/2}) for |lambda_C| >= e^{t/2}: must be < 1/2.
   E3  the arm-12 big root TB (E1^E2 chart): T -> 1 - a/T + b/T^2 on |T - 1| <= tau contracts with constant |a|/(1-tau)^2 + 2|b|/(1-tau)^3 < 1/2.
   E4  the summary file. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
Print["loc-e.wls   ", DateString[]];
bd = Global`pkgGet[locDir <> "/data/loc-bounds.m"];
section["E1  leading forms of the bound functions (t >= 8)"];
gam = <|"p6" -> 4, "E12" -> 1, "E45" -> 2, "p1" -> 1, "p5" -> 3|>;
lead = <||>;
Do[Module[{f = bd["Theta"][p] /. dl -> ep^2, s},
   s = Normal[Series[f, {ep, 0, 2 gam[p] + 1}]];
   s = Collect[Expand[s], {ep, y}, Simplify];
   lead[p] = s;
   Print["  Theta_", p, "(y) = ", InputForm[s], "  + O(eps^", 2 gam[p] + 2, ")"]], {p, {"p6", "E12", "E45", "p1", "p5"}}];
Print["  DeltaBar(|Z|) = ", InputForm[Collect[Normal[Series[bd["DeltaBar"] /. dl -> ep^2, {ep, 0, 5}]], ep]], " (YY = 1/|Z|)"];
Print["  LBar(|Z|)     = ", InputForm[Collect[Normal[Series[bd["LBar"] /. dl -> ep^2, {ep, 0, 4}]], ep]], " (zz = |Z|)"];
Print["  PhiBar_p1(y) = ", InputForm[Normal[Series[bd["PhiBar"]["p1"] /. Min[a_, b_] :> mm, {ep, 0, 3}]]], " with mm = min(1/2, sqrt(2 |lamT|/3))"];
Print["  PhiBar_p5(y) = ", InputForm[Normal[Series[bd["PhiBar"]["p5"] /. Min[a_, b_] :> mm, {ep, 0, 7}]]]];
(* the constants of the leading forms, as a table {a, b, c} for Theta_p = delta^gamma (a + b/y + c y) *)
coefTab = Table[Module[{s = Expand[lead[p]/ep^(2 gam[p])], a, b, c},
    a = Coefficient[s /. ep -> 0, y, 0]; b = Coefficient[s /. ep -> 0, y, -1]; c = Coefficient[s /. ep -> 0, y, 1];
    p -> {a, b, c}], {p, {"p6", "E12", "E45", "p1", "p5"}}];
Print["  leading coefficients {a, b, c} of delta^-gamma Theta_p = a + b/y + c y (eps -> 0): ", coefTab];

section["E2  node 3 at high levels: contraction constant"];
Module[{M3 = majOf3 = Total[(Abs[#[[1]]] dl^(#[[4]] . ddLoc) (1 + 1/100)^Total[#[[2]]] YY^(-#[[3]])) & /@ termList[Global`pkgGet[locDir <> "/data/loc-levi-normalised.m"]["Rpart"][[3]]]], v},
  v = N[4 Exp[-4] (M3 /. {YY -> 4 Exp[-4], dl -> Exp[-8]}), 10];
  Print["  4 e^{-t/2} M_3(rho, 4 e^{-t/2}) at t = 8: ", v];
  chk["E2: the node-3 map contracts (derivative <= 1/2) for |lambda_C| >= e^{t/2}, t >= 8 (value at t = 8; every term decreases in t)", v <= 1/2]];

section["E3  the arm-12 big root: contraction constant"];
Module[{a = 11/10 Exp[-8] 1., b, tau},
  (* |a| <= 1.1 delta, |b| = |a| |b/a| <= |a| (1/8) on the E1^E2 chart domain, tau <= 1/10 *)
  b = a/8; tau = 1/10;
  Print["  |a|/(1-tau)^2 + 2|b|/(1-tau)^3 at t = 8: ", a/(1 - tau)^2 + 2 b/(1 - tau)^3];
  chk["E3: the TB map contracts (constant <= 1/2) on |T - 1| <= 1/10 for t >= 8", a/(1 - tau)^2 + 2 b/(1 - tau)^3 <= 1/2]];

section["E4  summary file"];
cRes = Table[Module[{d = Global`pkgGet[locDir <> "/data/loc-c-t" <> ToString[t] <> ".m"], out = <||>},
    Do[Module[{keys = Union[Flatten[Keys /@ d["res"][p]]]},
       Do[Module[{vals = If[k === "U", Flatten[Lookup[#, k, Nothing] & /@ d["res"][p], 1], Lookup[#, k, Nothing] & /@ d["res"][p]], resv},
          resv = Select[vals, #[[3]] >= 6 &];
          out[{p, k}] = <|"n" -> Length[vals], "resolved" -> Length[resv],
            "maxRatio" -> If[resv === {}, None, N[Max[resv[[All, 1]]/resv[[All, 2]]], 8]],
            "nViol" -> Count[resv, _?(#[[1]] > #[[2]] &)]|>], {k, keys}]], {p, Keys[d["res"]]}];
    t -> <|"checks" -> out, "stabilityMax" -> N[Max[d["stability"][[All, 3]]], 3]|>], {t, {8, 10, 15, 20}}];
Do[Print["  t = ", t[[1]], ": max TH ratios ", Table[p -> NumberForm[t[[2]]["checks"][{p, "TH"}]["maxRatio"], 7], {p, {"p6", "E12", "E45", "p1", "p5"}}],
   ";  W ", Table[p -> NumberForm[t[[2]]["checks"][{p, "W"}]["maxRatio"], 3], {p, {"p6", "E12", "E45", "p1", "p5"}}],
   ";  C: Delta ", NumberForm[t[[2]]["checks"][{"C", "Delta"}]["maxRatio"], 6], ", L ", NumberForm[t[[2]]["checks"][{"C", "L"}]["maxRatio"], 6],
   ";  ctl-e p5 violations ", t[[2]]["checks"][{"p5", "ctl-e"}]["nViol"]], {t, cRes}];
d1 = Global`pkgGet[locDir <> "/data/loc-d1.m"]["D1"]; d2 = Global`pkgGet[locDir <> "/data/loc-d2.m"]["D2"];
rates = <|
   "bulk" -> <|"C" -> 1, "E12" -> 1, "E45" -> 2, "p1" -> 1, "p6" -> 4, "p5" -> 3|>,
   "note bulk" -> "relative error of the exact local parameter (theta_p, pointwise) and of the integrated start pieces; at C the error is ABSOLUTE O(delta) (critical-point shift (Q2+Q4+Q6)/2 in w = Z/r, and the arm tails in L), i.e. O(delta/t) relative to K_C ~ x3; pointwise the C-model error is O(delta^{3/2}) near the critical points and O(delta^2) on and above the plateau",
   "puiseuxOrders" -> <|"C" -> {1, 1}, "A1" -> {1, 1/2}, "A2" -> {1/2, 1/3}|>,
   "edgeHalfway" -> <|"38.5 (C|E12)" -> {"C top", 1/2, "E12 bottom", 1/2}, "39.5 (E12|E45)" -> {"E12 top", 1/4, "E45 bottom", 1/2},
     "40.5 (E45|p1)" -> {"E45 top", 1/4, "p1 bottom", 1/4}, "41.5 (p1|p6)" -> {"p1 top", 1/6, "p6 bottom", 1/2}, "44 (p6|p5)" -> {"p6 top", 1, "p5 bottom", 1}|>,
   "note edges" -> "an edge term at a split point at level L between corners p- < L < p+ is |Lambda_L^h| e^{-rho t} with rho = r D/2 (r the Puiseux order of the tail, D/2 the log-distance); with the Re h dependence the tail of the lower model is |kappa_{p-}^h| e^{-(r - Re h) D t/2}. Arm-wise bookkeeping (each arm compared with its own exact chart through all levels) leaves only the same-arm splits: arm 12 near level 40 - log(8)/t (rate 1/2 - O(1/t)), arm 45 near level 43 (rate 3/2 - O(1/t)); arm 6 and the base need no split.",
   "stripWidthHalfway" -> 1/27, "note strip" -> "identification of every column on -eps < Re h < 0 needs rho_e > (46 - L_e) |Re h| for every error term (level L_e, rate rho_e); with halfway splits the binding one is the p1 top tail at 41.5 (rho = 1/6, 46 - 41.5 = 4.5): eps = 1/27; the J-functions' own Q-corrections at C give 1/8."|>;
Global`pkgPut[<|"note" -> "agent local (item 5): local error bounds for the E6 large-radius corner models. See the report text for the lemmas.",
   "files" -> {"loc-lib.wl", "loc-a.wls", "loc-b.wls", "loc-c.wls", "loc-d.wls", "loc-e.wls", "data/loc-levi-normalised.m", "data/loc-bounds.m", "data/loc-c-t{8,10,15,20}.m", "data/loc-d1.m", "data/loc-d2.m"},
   "ThetaLeading" -> lead, "ThetaLeadingCoefficients" -> coefTab, "rates" -> rates, "pointwiseChecks" -> cRes,
   "integratedChecksD1" -> d1, "generalPiecesD2" -> d2|>, locDir <> "/data/loc-summary.m"];
Print["  written data/loc-summary.m"];
summaryExit[];
