(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* compare-e8.wls : the shipped data files of Section 15 (data/e8) against the copies regenerated into out/ by the
   packaging run, compared as expressions (Get on both, SameQ after removing the run-dependent "note" and timing keys).
   Exit code 1 on any difference or missing regenerated copy. *)
$HistoryLength = 0;
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
files = {"e8-group-data.m", "e8-orbits.m", "e8-torus-points.m", "curveE8-op.m", "e8lg-op.m", "e8lg-coll.m", "e8lg-sums.m", "e8lg-tac.m",
   "e8lg-f2-100000000.m", "e8-hess.m", "e8-cubic.m", "e8-prep.m", "e8lg-ins.m", "e8lg-dbl.m", "e8lg-dt.m", "e8lg-pinch.m", "e8lg-asv0.m", "e8lg-asvdt.m"};
strip[e_] := e /. {("note" -> _) -> Nothing};
Do[Module[{a = dataDir <> "/" <> f, b = outDir <> "/" <> f},
   If[! FileExistsQ[b], check["regenerated copy exists: out/" <> f, False],
    check["shipped data/e8/" <> f <> " = regenerated out/" <> f <> " as expressions", strip[Get[a]] === strip[Get[b]]]]], {f, files}];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
