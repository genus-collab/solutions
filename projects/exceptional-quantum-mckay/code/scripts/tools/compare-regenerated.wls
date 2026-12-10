#!/usr/bin/env wolframscript
(* compare-regenerated.wls : the data files shipped in data/ against the copies the generator scripts wrote to out/.
   Each pair is compared as Mathematica expressions (===), not as bytes.  A .mx file restores a symbol rather than
   returning a value; for those the symbol is named.  PASS/FAIL per file; exit 1 on any failure or missing file. *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data"; pkgOut = pkgRoot <> "/out";
nPass = 0; nFail = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
loadM[f_] := Get[f];
loadMX[f_, sym_String] := Module[{}, Clear[taylorData]; Get[f]; ToExpression[sym]];
pairs = {
  {"e6/e6-group-data.m", "e6-group-data.m", "verify-E6-group.wls", None},
  {"e6/e6-jets-NJ6.m", "e6-jets-NJ6.m", "e6-jets.wls 6 merge", None},
  {"e7/e7-group-data.m", "e7-group-data.m", "verify-E7-group.wls", None},
  {"e7/e7-orbits.m", "e7-orbits.m", "verify-E7-group.wls", None},
  {"e7lg/curveE7-raw.m", "curveE7-raw.m", "extract-curve.wls (from CurveE7.nb)", None},
  {"e7lg/e7lg-taylor-KO4-NV9.mx", "e7lg-taylor-KO4-NV9.mx", "e7lg-prep.wls", "taylorData"},
  {"e7lg/e7lg-model2-slice+2.m", "e7lg-model2-slice+2.m", "e7lg-model2.wls slice+2", None},
  {"e7lg/e7lg-model2-slice-2.m", "e7lg-model2-slice-2.m", "e7lg-model2.wls slice-2", None},
  {"e7lg/e7lg-model2-trans+2.m", "e7lg-model2-trans+2.m", "e7lg-model2.wls trans+2", None},
  {"e7lg/e7lg-model2-trans-2.m", "e7lg-model2-trans-2.m", "e7lg-model2.wls trans-2", None},
  {"e7lg/e7lg-inner-trans.m", "e7lg-inner-trans.m", "e7lg-inner.wls", None}};
Do[Module[{shipped = pkgData <> "/" <> p[[1]], fresh = pkgOut <> "/" <> p[[2]], a, b},
   If[! FileExistsQ[fresh], check[p[[1]] <> ": regenerated copy present (run " <> p[[3]] <> " first)", False]; Continue[]];
   If[p[[4]] === None, a = loadM[shipped]; b = loadM[fresh], a = loadMX[shipped, p[[4]]]; b = loadMX[fresh, p[[4]]]];
   check[p[[1]] <> " is reproduced exactly by " <> p[[3]] <> " (" <> ToString[LeafCount[a]] <> " leaves)",
    a === b && LeafCount[a] > 10]], {p, pairs}];
(* control: the comparison is not vacuous -- two different shipped files do not compare equal *)
check["control: two different data files (the E6 and the E7 group data) are NOT equal as expressions",
  loadM[pkgData <> "/e6/e6-group-data.m"] =!= loadM[pkgData <> "/e7/e7-group-data.m"]];
Print[""]; Print[nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
