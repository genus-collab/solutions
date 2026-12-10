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
(* extract-curve.wls : read the spectral curve from CurveE7.nb (user-supplied) into an expression file; report its shape *)
$HistoryLength = 0;
src = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"] <> "/CurveE7.nb";   (* the notebook in the project root *)
out = pkgOut <> "/curveE7-raw.m";   (* regenerated into out/; the shipped copy is data/e7lg/curveE7-raw.m *)
nb = Get[src];
ins = Cases[nb, Cell[b_, "Input", ___] :> b, Infinity];
outs = Cases[nb, Cell[b_, "Output", ___] :> b, Infinity];
Print["input cells: ", Length[ins], ";  output cells: ", Length[outs]];
Print["input boxes: ", ToString[ins, InputForm]];
P = ToExpression[First[outs]];
Print["head: ", Head[P], ";  leaf count: ", LeafCount[P]];
vars = Variables[P];
Print["variables: ", vars];
lam = Select[vars, StringMatchQ[ToString[#], "*lambda*" | "*\[Lambda]*" | "\[Lambda]" | "l"] &];
Print["candidate spectral variables (symbols not of the form u[i]): ", Select[vars, ! MatchQ[#, _[_Integer]] &]];
Do[Print["  degree in ", v, ": ", Exponent[P, v], ";  low degree: ", Exponent[P, v, Min]], {v, Select[vars, ! MatchQ[#, _[_Integer]] &]}];
Do[Print["  degree in ", v, ": ", Exponent[P, v]], {v, Select[vars, MatchQ[#, _[_Integer]] &]}];
Put[P, out];
Print["written: ", out];
