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
(* v-hthim.wls (agent verify, item 1-3 verification): the canonical thimble T_b(t) of ONE label at ONE time t and at an exponent h OTHER than the
   production h = -1/50 - i, by the recipe of agent classes (fix3 package: E6CPath -> E6TThimble -> E6CCanonicalT), for the all-h test of the derived
   large-radius coefficients.  The path, the branch and the sign convention (tail A = +A0) do not depend on h; only the integrand Lambda^h does.
   Arguments: label-tag (1, 1p, 1pp, 3, 2, 2p, 2pp)  t  h (Mathematica expression, e.g. -1/50+I/2)  [prec 50]  [tolExp 12]  [M 24]  [tagH, used in the file name]
   Output: data/hthim-<tag>-t<t>-<tagH>.m = <|label, t, h, T, Traw, A, sign, nodes, time, errEst, scale, fail, bends|> *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
SP = Global`pkgSP;
Global`pkgGet[SP <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
here = SP <> "/route2/lr/verify";
nPass = 0; nFail = 0; chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
sf[x_] := ToString[N[x, 6], InputForm]; sfl[x_] := ToString[N[x, 30], InputForm];
args = Rest[$ScriptCommandLine]; argOr[i_, def_] := If[Length[args] >= i && StringTrim[args[[i]]] =!= "", ToExpression[args[[i]]], def];
tag = StringTrim[args[[1]]]; lab = StringReplace[tag, "p" -> "'"]; tT = ToExpression[args[[2]]]; tT = If[ExactNumberQ[tT], tT, Rationalize[tT, 0]];
hV = ToExpression[args[[3]]]; prec = argOr[4, 50]; tolE = argOr[5, 12]; mV = argOr[6, 24]; tagH = If[Length[args] >= 7, StringTrim[args[[7]]], "h"];
flip = argOr[8, 0];   (* 0: the canonical bend list; k > 0: the k-th bend passed on the OTHER side (a non-canonical class, for the out-of-sample test of the corner rules) *)
outF = here <> "/data/" <> If[flip > 0, "flipthim-", "hthim-"] <> tag <> "-t" <> StringReplace[ToString[InputForm[tT]], "/" -> "_"] <> "-" <> tagH <>
   If[flip > 0, "-flip" <> ToString[flip], ""] <> ".m";
Print["v-hthim.wls  ", DateString[], "  label ", lab, ", t = ", tT, ", h = ", InputForm[hV], ", prec ", prec, ", panel tol 1e-", tolE, ", M ", mV, tm[]];
If[FileExistsQ[Global`pkgW[outF]], Print["  result exists: ", Global`pkgW[outF]]; Print["SUMMARY  checks: 0 passed, 0 failed (exists)"]; Exit[0]];
E6CInit[];
bendsUsed = Automatic;
If[flip > 0, bendsUsed = E6CBendsAt[lab, tT]; bendsUsed[[flip, 2]] = -bendsUsed[[flip, 2]]; Print["  NON-CANONICAL class: bend ", flip, " flipped: ", bendsUsed]];
path = E6CPath[lab, tT, "Prec" -> prec, "h" -> hV, "Bends" -> bendsUsed];
If[! AssociationQ[path] || ! KeyExistsQ[path, "spec"], Print["FAIL  no path: ", Short[path, 4]]; Print["SUMMARY  checks: 0 passed, 1 failed"]; Exit[1]];
Print["  path: level ", path["level"], ", bends ", path["bends"], ", ", Length[path["verts"]], " vertices, delta ", sf[path["checks"]["delta"]], ", dObs ", sf[path["checks"]["dObs"]],
  ", q ambiguity ", sf[path["checks"]["qAmbiguity"]], ", lift deviation ", sf[path["checks"]["liftDev"]], ", clearance ", sf[path["checks"]["clearance"]["min"]], tm[]];
chk["spec h is the requested h", path["spec"]["h"] === hV];
If[! chk["the integration path is homotopic to the taut string and the branch is unambiguous", TrueQ[path["ok"]] && path["checks"]["delta"] > 0],
 Print["SUMMARY  checks: ", nPass, " passed, ", nFail, " failed (no integration)"]; Exit[1]];
r = E6TThimble[path["cd"], path["spec"], "EllPath" -> path["verts"], "w1" -> path["w1"], "Tol" -> 10^-tolE, "M" -> mV, "MaxPanels" -> 5000];
Print["  T(raw) = ", sfl[r["T"]], "  ok ", r["ok"], " fail-string '", r["fail"], "'"];
Print["  nodes ", r["nodes"], ", panels ", r["panels"], ", solves ", r["solves"], ", time ", Round[r["time"]], " s;  tail n = ", r["tail"]["n"], ", A = ", r["tail"]["A"],
  ", neg. freq. ", sf[r["tail"]["negMax"]], ";  GL16-24 sum ", sf[r["errEst"]], " (scale ", sf[r["scale"]], ")", tm[]];
chk["the thimble integral completed", TrueQ[r["ok"]]];
chk["no panel hit the width floor", ! StringContainsQ[ToString[r["fail"]], "floor"]];
cT = E6CCanonicalT[lab, r];
Print["  canonical branch by the tail: A = ", r["tail"]["A"], " (A0 = ", E6CTailA0[lab], ") -> sign ", cT["sign"], ";  T = ", sfl[cT["T"]]];
If[flip == 0, chk["the tail coefficient is +-A0 (branch determined)", cT["sign"] =!= 0],
 Print["  (non-canonical class: the raw value is kept; its half is E6CPath's branch q at the start, the same as for the canonical path of this label)"]];
If[TrueQ[r["ok"]] && (cT["sign"] =!= 0 || flip > 0),
 Global`pkgPut[<|"label" -> lab, "flip" -> flip, "t" -> tT, "h" -> hV, "prec" -> prec, "tol" -> tolE, "M" -> mV, "T" -> cT["T"], "Traw" -> r["T"], "A" -> r["tail"]["A"], "sign" -> cT["sign"],
   "nodes" -> r["nodes"], "panels" -> r["panels"], "time" -> r["time"], "errEst" -> r["errEst"], "scale" -> r["scale"], "fail" -> r["fail"], "bends" -> path["bends"],
   "negMax" -> r["tail"]["negMax"], "qBranch" -> N[path["spec"]["q"], 20], "firstVertex" -> N[First[path["verts"]], 20]|>, outF];
 Print["  RESULT SAVED ", outF]];
Print["SUMMARY  checks: ", nPass, " passed, ", nFail, " failed", tm[]];
Exit[If[nFail == 0, 0, 1]];
