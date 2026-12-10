(* ---- TypeECRC scripts package, folder e7-iritani (the Iritani form of the CRC for E7, G = 2O: U_K = M_K, symplecticity).
   This block was inserted by the packer (tools/pack-e7i.pl); the script below it is the original one with the path rewrites listed in
   e7-iritani/PACKAGE.txt (tools/unpack-e7i.pl rebuilds the original byte for byte).  The package is located from this script's own
   path (the first element of $ScriptCommandLine, under "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth
   folders below scripts/e7-iritani.  <rel> below = a path relative to the work/ folder of the original runs (project files outside work/
   and scripts/data: project/<path>; files of the session scratchpad that were never copied into work/: scratchpad/<path>).
     pkgIRoot = scripts/e7-iritani        the packaged scripts and libraries, at <rel>
     pkgSP    = scripts/e7-iritani/data   verbatim: the inputs, the original outputs and a copy of every packaged script and library, at <rel>
     pkgData  = scripts/data              the shared data (e7/, e7lg/, e6/)
     pkgOut   = scripts/out/e7-iritani    everything the scripts write, at <rel> (scripts/data targets under pkgOut/scripts-data)
   The project folder and the session scratchpad of the original runs are replaced by two virtual folders that are never created,
   pkgVProj = pkgIRoot/@project and pkgVSP = pkgIRoot/@scratchpad (Global`TCProj = pkgVProj and Global`TCWork = pkgVProj/work replace the
   location block of the archived sources).  Every file operation of the scripts goes through a wrapper (pkgGet, pkgImport, pkgPut,
   pkgPutAppend, pkgExport, pkgDumpSave, pkgCreateDirectory, pkgFileHash, pkgFileExistsQ, pkgDirectoryQ, pkgFileByteCount, pkgFileNames,
   pkgReadString, pkgReadList, pkgOpenRead, pkgOpenWrite, pkgOpenAppend) that maps a path under pkgVProj/scripts/data to pkgData, and a
   path under pkgVProj/work, pkgVProj, pkgVSP (e7lr, e7lr2, ..., e7lr6 = route2e7/lr7, lr7c1, lr7c23, lr7d4, lr7d5, lr7m6), pkgIRoot (the
   self-located folders of the scripts), pkgSP or pkgOut to its <rel>; other paths are left alone.  Then
     WRITE  -> pkgOut/<rel>, printed once as "[pkg] write -> ..."; no shipped file is ever written.
     READ   (Get of a data file, Import, FileHash, FileByteCount, FileExistsQ, ReadString, ReadList, OpenRead), the first that applies:
            a file this run has written -> pkgOut/<rel>;  <rel> in pkgVerbatim -> the shipped copy;  the final log of a run-list entry
            (tools/origlogs.txt) -> the regenerated log scripts/logs/<tag>.log if it exists;  a file an earlier run wrote -> pkgOut/<rel>;
            else the shipped copy pkgSP/<rel> (a log: pkgIRoot/logs-original/<rel>).  Reads from pkgOut or scripts/logs are printed
            once as "[pkg] read <- ...".  A packaged script or library that is hashed or read as text is read from its verbatim copy.
     LOAD   (Get of a .wl or .wls) -> the packaged copy pkgIRoot/<rel> if there is one, else as READ.
     pkgFileNames lists the files of pkgOut/<rel> and pkgSP/<rel> together; pkgDirectoryQ is True if either folder exists.
   pkgVerbatim (set below by the packer for this script) = the <rel> and folder prefixes read from the shipped copies even when a
   regenerated copy exists: outputs that store machine paths or hashes of rewritten files or of logs, and the record trees that this
   script audits (PACKAGE.txt, README.txt).  ---- *)
Global`pkgDepth = 3;
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m"};
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e7-iritani";
Global`pkgVProj = Global`pkgIRoot <> "/@project";
Global`pkgVSP = Global`pkgIRoot <> "/@scratchpad";
Global`TCProj = Global`pkgVProj; Global`TCWork = Global`pkgVProj <> "/work";
(* private copies: the scripts may reassign the Global` names (e7lg-rays.wls sets pkgData), the wrappers use these *)
pkgE7`iroot = Global`pkgIRoot; pkgE7`root = Global`pkgRoot; pkgE7`pdata = Global`pkgData; pkgE7`sp = Global`pkgSP;
pkgE7`out = Global`pkgOut; pkgE7`lo = Global`pkgIRoot <> "/logs-original"; pkgE7`vproj = Global`pkgVProj; pkgE7`vsp = Global`pkgVSP;
pkgE7`verb = Global`pkgVerbatim; pkgE7`wrote = <||>; pkgE7`noted = <||>; pkgE7`win = StringStartsQ[$OperatingSystem, "Windows"];
If[! DirectoryQ[pkgE7`sp] || ! FileExistsQ[pkgE7`pdata <> "/e7/e7-group-data.m"],
  Print["FAIL  [pkg] package data not found (", pkgE7`sp, ", ", pkgE7`pdata, "/e7/e7-group-data.m)"]; Exit[2]];
If[! DirectoryQ[pkgE7`out], Quiet[CreateDirectory[pkgE7`out, CreateIntermediateDirectories -> True]]];
pkgE7`canon[pkP_String] := Module[{pkS = StringReplace[pkP, "\\" -> "/"], pkLead = "", pkAcc = {}},
   Which[StringStartsQ[pkS, "//"], pkLead = "//"; pkS = StringDrop[pkS, 2], StringStartsQ[pkS, "/"], pkLead = "/"; pkS = StringDrop[pkS, 1]];
   Do[Which[pkQ === ".", Null, pkQ === ".." && pkAcc =!= {} && Last[pkAcc] =!= "..", pkAcc = Most[pkAcc], True, AppendTo[pkAcc, pkQ]],
    {pkQ, StringSplit[pkS, "/"]}];
   pkLead <> StringRiffle[pkAcc, "/"]];
pkgE7`under[pkG_String, pkR_String] := StringStartsQ[pkG <> "/", pkR <> "/", IgnoreCase -> pkgE7`win];
pkgE7`rest[pkG_String, pkR_String] := If[StringLength[pkG] <= StringLength[pkR] + 1, "", StringDrop[pkG, StringLength[pkR] + 1]];
pkgE7`sprel[pkX_String] := Module[{pkF = If[pkX === "", "", First[StringSplit[pkX, "/"]]], pkT},
   pkT = StringDrop[pkX, StringLength[pkF]];
   Switch[pkF, "e7lr", "route2e7/lr7" <> pkT, "e7lr2", "route2e7/lr7c1" <> pkT, "e7lr3", "route2e7/lr7c23" <> pkT, "e7lr4", "route2e7/lr7d4" <> pkT,
    "e7lr5", "route2e7/lr7d5" <> pkT, "e7lr6", "route2e7/lr7m6" <> pkT, _, "scratchpad/" <> pkX]];
(* the class of a path: {"pdata", path below scripts/data} | {"w", <rel>} | {"none", path} *)
pkgE7`cls[pkF_String] := Module[{pkG = pkgE7`canon[pkF]},
   Which[
    pkgE7`under[pkG, pkgE7`vproj <> "/scripts/data"], {"pdata", pkgE7`rest[pkG, pkgE7`vproj <> "/scripts/data"]},
    pkgE7`under[pkG, pkgE7`vproj <> "/work"], {"w", pkgE7`rest[pkG, pkgE7`vproj <> "/work"]},
    pkgE7`under[pkG, pkgE7`vproj], {"w", "project/" <> pkgE7`rest[pkG, pkgE7`vproj]},
    pkgE7`under[pkG, pkgE7`vsp], {"w", pkgE7`sprel[pkgE7`rest[pkG, pkgE7`vsp]]},
    pkgE7`under[pkG, pkgE7`out], {"w", pkgE7`rest[pkG, pkgE7`out]},
    pkgE7`under[pkG, pkgE7`sp], {"w", pkgE7`rest[pkG, pkgE7`sp]},
    pkgE7`under[pkG, pkgE7`lo] || pkgE7`under[pkG, pkgE7`iroot <> "/tools"], {"none", pkF},
    pkgE7`under[pkG, pkgE7`iroot], {"w", pkgE7`rest[pkG, pkgE7`iroot]},
    True, {"none", pkF}]];
pkgE7`cls[pkF_] := {"none", pkF};
pkgE7`shipP[pkR_String] := pkgE7`sp <> "/" <> pkR; pkgE7`outP[pkR_String] := pkgE7`out <> "/" <> pkR;
pkgE7`codeP[pkR_String] := pkgE7`iroot <> "/" <> pkR; pkgE7`logP[pkR_String] := pkgE7`lo <> "/" <> pkR;
pkgE7`ship[pkR_String] := Which[FileExistsQ[pkgE7`shipP[pkR]], pkgE7`shipP[pkR], FileExistsQ[pkgE7`logP[pkR]], pkgE7`logP[pkR], True, pkgE7`shipP[pkR]];
pkgE7`verbQ[pkR_String] := AnyTrue[pkgE7`verb, (pkR === # || StringStartsQ[pkR, If[StringEndsQ[#, "/"], #, # <> "/"]]) &];
pkgE7`logmap := pkgE7`logmap = Module[{pkF = pkgE7`iroot <> "/tools/origlogs.txt", pkL},
   If[! FileExistsQ[pkF], <||>,
    pkL = Select[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"], StringLength[StringTrim[#]] > 0 && ! StringStartsQ[StringTrim[#], "#"] &];
    Association[Map[With[{pkW = StringSplit[StringTrim[#]]}, If[Length[pkW] >= 2, pkW[[2]] -> pkW[[1]], Nothing]] &, pkL]]]];
pkgE7`regen[pkR_String] := Module[{pkT = Lookup[pkgE7`logmap, pkR, None], pkP},
   If[pkT === None, None, pkP = pkgE7`root <> "/logs/" <> pkT <> ".log"; If[FileExistsQ[pkP], pkP, None]]];
pkgE7`note[pkM_String, pkP_String] := (If[! KeyExistsQ[pkgE7`noted, pkM <> pkP], pkgE7`noted[pkM <> pkP] = True; Print["[pkg] ", pkM, pkP]]; pkP);
pkgE7`rd[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkR, pkP},
   Switch[pkC[[1]],
    "pdata", If[KeyExistsQ[pkgE7`wrote, "pdata:" <> pkC[[2]]], pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", pkR = pkC[[2]];
     Which[
      KeyExistsQ[pkgE7`wrote, pkR], pkgE7`outP[pkR],
      pkgE7`verbQ[pkR], pkgE7`ship[pkR],
      (pkP = pkgE7`regen[pkR]) =!= None, pkgE7`note["read <- ", pkP],
      FileExistsQ[pkgE7`outP[pkR]], pkgE7`note["read <- ", pkgE7`outP[pkR]],
      True, pkgE7`ship[pkR]],
    _, pkF]];
pkgE7`rd[pkF_] := pkF;
pkgE7`ld[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   If[pkC[[1]] === "w" && StringEndsQ[pkC[[2]], {".wl", ".wls"}] && ! KeyExistsQ[pkgE7`wrote, pkC[[2]]] && FileExistsQ[pkgE7`codeP[pkC[[2]]]],
    pkgE7`codeP[pkC[[2]]], pkgE7`rd[pkF]]];
pkgE7`ld[pkF_] := pkF;
pkgE7`wp[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkG},
   pkG = Switch[pkC[[1]],
     "pdata", pkgE7`wrote["pdata:" <> pkC[[2]]] = True; pkgE7`out <> "/scripts-data/" <> pkC[[2]],
     "w", pkgE7`wrote[pkC[[2]]] = True; pkgE7`outP[pkC[[2]]],
     _, pkF];
   If[pkG =!= pkF, If[! DirectoryQ[DirectoryName[pkG]], Quiet[CreateDirectory[DirectoryName[pkG], CreateIntermediateDirectories -> True]]];
    pkgE7`note["write -> ", pkG]];
   pkG];
pkgE7`wp[pkF_] := pkF;
pkgE7`dq[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   Switch[pkC[[1]], "pdata", DirectoryQ[pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", DirectoryQ[pkgE7`outP[pkC[[2]]]] || DirectoryQ[pkgE7`shipP[pkC[[2]]]] || DirectoryQ[pkgE7`logP[pkC[[2]]]] || DirectoryQ[pkgE7`codeP[pkC[[2]]]],
    _, DirectoryQ[pkF]]];
pkgE7`fn[pkPat_, pkD_String, pkO___] := Module[{pkC = pkgE7`cls[pkD], pkDs, pkN},
   Switch[pkC[[1]],
    "pdata", FileNames[pkPat, pkgE7`pdata <> "/" <> pkC[[2]], pkO],
    "w", pkDs = Select[{pkgE7`outP[pkC[[2]]], pkgE7`shipP[pkC[[2]]], pkgE7`logP[pkC[[2]]]}, DirectoryQ];
     pkN = Union[Flatten[Map[FileNameTake, FileNames[pkPat, #, pkO] & /@ pkDs, {2}]]];
     (pkgE7`canon[pkD] <> "/" <> #) & /@ pkN,
    _, FileNames[pkPat, pkD, pkO]]];
pkgE7`fn[pkPat_, pkDs_List, pkO___] := Flatten[pkgE7`fn[pkPat, #, pkO] & /@ pkDs];
pkgE7`fn[pkX___] := FileNames[pkX];
Global`pkgGet[pkF_String, pkO___] := Get[pkgE7`ld[pkF], pkO];
Global`pkgGet[pkX___] := Get[pkX];
Global`pkgImport[pkF_String, pkO___] := Import[pkgE7`rd[pkF], pkO];
Global`pkgImport[pkX___] := Import[pkX];
Global`pkgFileHash[pkF_String, pkO___] := FileHash[pkgE7`rd[pkF], pkO];
Global`pkgFileHash[pkX___] := FileHash[pkX];
Global`pkgFileExistsQ[pkF_String] := FileExistsQ[pkgE7`rd[pkF]];
Global`pkgFileExistsQ[pkX___] := FileExistsQ[pkX];
Global`pkgFileByteCount[pkF_String] := FileByteCount[pkgE7`rd[pkF]];
Global`pkgFileByteCount[pkX___] := FileByteCount[pkX];
Global`pkgReadString[pkF_String, pkO___] := ReadString[pkgE7`rd[pkF], pkO];
Global`pkgReadString[pkX___] := ReadString[pkX];
Global`pkgReadList[pkF_String, pkO___] := ReadList[pkgE7`rd[pkF], pkO];
Global`pkgReadList[pkX___] := ReadList[pkX];
Global`pkgOpenRead[pkF_String, pkO___] := OpenRead[pkgE7`rd[pkF], pkO];
Global`pkgOpenRead[pkX___] := OpenRead[pkX];
Global`pkgDirectoryQ[pkF_String] := pkgE7`dq[pkF];
Global`pkgDirectoryQ[pkX___] := DirectoryQ[pkX];
Global`pkgFileNames[pkX___] := pkgE7`fn[pkX];
Global`pkgPut[pkX___, pkF_String] := Put[pkX, pkgE7`wp[pkF]];
Global`pkgPut[pkX___] := Put[pkX];
Global`pkgPutAppend[pkX___, pkF_String] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; PutAppend[pkX, pkG]];
Global`pkgPutAppend[pkX___] := PutAppend[pkX];
Global`pkgExport[pkF_String, pkX___] := Export[pkgE7`wp[pkF], pkX];
Global`pkgExport[pkX___] := Export[pkX];
Global`pkgDumpSave[pkF_String, pkX___] := DumpSave[pkgE7`wp[pkF], pkX];
Global`pkgDumpSave[pkX___] := DumpSave[pkX];
Global`pkgCreateDirectory[pkF_String, pkO___] := Module[{pkC = pkgE7`cls[pkF], pkG},
   If[pkC[[1]] === "none", CreateDirectory[pkF, pkO],
    pkG = If[pkC[[1]] === "pdata", pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`outP[pkC[[2]]]];
    If[! DirectoryQ[pkG], Quiet[CreateDirectory[pkG, CreateIntermediateDirectories -> True]]]; pkF]];
Global`pkgCreateDirectory[pkX___] := CreateDirectory[pkX];
Global`pkgOpenWrite[pkF_String, pkO___] := OpenWrite[pkgE7`wp[pkF], pkO];
Global`pkgOpenWrite[pkX___] := OpenWrite[pkX];
Global`pkgOpenAppend[pkF_String, pkO___] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; OpenAppend[pkG, pkO]];
Global`pkgOpenAppend[pkX___] := OpenAppend[pkX];
Print["[pkg] e7-iritani package: script ", Global`pkgScript, "; inputs ", pkgE7`sp, "; outputs ", pkgE7`out];
(* ---- end of the package block; the original script follows ---- *)
(* cmp-final.wls -- the FINAL certified run (Stanage, 6 Oct 2026; copy-back cluster/e7-track-final) against
   (1) the desktop re-assembly of the same results (final-check/e7-track-final/results/jobs/assembly.m) and
   (2) the review's regression runs on the same reviewed code (e7rev/synth/runs-final: start, theory, ev-00, [1/4, 3/10], [1, 21/20],
       [3/2, 38/25]).  Every computed quantity must be IDENTICAL (===); only timings and absolute paths may differ.
   One PASS/FAIL line per check; controls (perturbed copies) must be detected; nonzero exit on failure. *)
FIN = (Global`pkgVProj <> "/cluster/e7-track-final/results/");
FC = (Global`pkgVSP <> "/final-check/");
RG = (Global`pkgVSP <> "/e7rev/synth/runs-final/");
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
npass = 0; nfail = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
ctl[name_, ok_, info_: ""] := chk["CONTROL (must be False): " <> name, ! TrueQ[ok], info];
dropTime[s_] := KeyDrop[s, {"time"}];
diffKeys[a_, b_, ks_] := Select[ks, a[#] =!= b[#] &];

(* ---------------- (1) the assembly: cluster vs desktop ---------------- *)
aC = Global`pkgGet[FC <> "assembly-cluster.m"]; aD = Global`pkgGet[FC <> "e7-track-final/results/jobs/assembly.m"];
Print["assembly.m keys: ", Keys[aC]];
kA = Union[Keys[aC], Keys[aD]];
dA = diffKeys[aC, aD, kA];
Print["  keys that differ between the cluster's and the desktop's assembly.m: ", dA];
chk["(assembly) both certified, range {0, 6}, the same checks and controls counts", TrueQ[aC["certified"]] && TrueQ[aD["certified"]] && aC["range"] === aD["range"] === {0, 6} &&
   aC["checks"] === aD["checks"] && aC["controls"] === aD["controls"], ToString[{aC["checks"], aC["controls"], aD["checks"], aD["controls"]}]];
kComputed = Complement[kA, {"inputs"}];
chk["(assembly) every key except the input record IDENTICAL (" <> ToString[Length[kComputed]] <> " keys)", diffKeys[aC, aD, kComputed] === {}, ToString[diffKeys[aC, aD, kComputed]]];
If[KeyExistsQ[aC, "inputs"],
  Module[{hC = Cases[aC["inputs"], s_String /; StringMatchQ[s, RegularExpression["[0-9a-f]{64}"]], Infinity], hD = Cases[aD["inputs"], s_String /; StringMatchQ[s, RegularExpression["[0-9a-f]{64}"]], Infinity]},
   chk["(assembly) the input record: the same sha256 hashes in the same order (" <> ToString[Length[hC]] <> " hashes; file paths may differ)", hC === hD && Length[hC] >= 27]]];
ctl["(assembly) the same comparison with the first two same-argument events exchanged", Module[{x = aD}, x["sameArg"] = Permute[x["sameArg"], Cycles[{{1, 2}}]]; diffKeys[aC, x, kComputed] === {}]];

(* ---------------- (2a) the start regime ---------------- *)
sF = Global`pkgGet[FIN <> "start.m"]; sR = Global`pkgGet[RG <> "start/start.m"];
kS = Complement[Union[Keys[sF], Keys[sR]], {"params"}];
chk["(start) every key but params IDENTICAL (" <> ToString[kS] <> ")", diffKeys[sF, sR, kS] === {}, ToString[diffKeys[sF, sR, kS]]];
chk["(start) params identical except the absolute path of the coefficient file (same file name)",
  KeyDrop[sF["params"], "coef"] === KeyDrop[sR["params"], "coef"] && FileNameTake[sF["params"]["coef"], -2] === FileNameTake[sR["params"]["coef"], -2],
  ToString[{sF["params"]["coef"], sR["params"]["coef"]}]];
chk["(start) ok, checks {62, 0}", TrueQ[sF["ok"]] && sF["checks"] === {62, 0}];
ctl["(start) the same comparison with the end balls of labels 1 and 1' exchanged", Module[{x = sF}, x["endBalls"] = Permute[x["endBalls"], Cycles[{{4, 5}}]]; diffKeys[x, sR, kS] === {}]];

(* ---------------- (2b) the start theory ---------------- *)
tF = Global`pkgGet[FIN <> "start-theory.m"]; tR = Global`pkgGet[RG <> "start/start-theory.m"];
kT = Complement[Union[Keys[tF], Keys[tR]], {"start", "startSha"}];
chk["(theory) every key but the start file's name and hash IDENTICAL (" <> ToString[Length[kT]] <> " keys)", diffKeys[tF, tR, kT] === {}, ToString[diffKeys[tF, tR, kT]]];
chk["(theory) ok, labelsOK, checks {51, 0}", TrueQ[tF["ok"]] && TrueQ[tF["labelsOK"]] && tF["checks"] === {51, 0}];
chk["(theory) each theory result is bound (sha256) to its own start.m", tF["startSha"] === sha[FIN <> "start.m"] && tR["startSha"] === sha[RG <> "start/start.m"]];

(* ---------------- (2c) ev-00: the whole task ---------------- *)
Module[{a = Global`pkgGet[FIN <> "jobs/ev-00/result.m"], b = Global`pkgGet[RG <> "jobs/ev-00/result.m"], ks},
  ks = Complement[Union[Keys[a], Keys[b]], {"wall", "subs"}];
  chk["(ev-00) every key but wall and subs IDENTICAL (" <> ToString[Length[ks]] <> " keys: params, manifest, sig, version, balls, lists, events, status)", diffKeys[a, b, ks] === {}, ToString[diffKeys[a, b, ks]]];
  chk["(ev-00) the " <> ToString[Length[a["subs"]]] <> " subintervals IDENTICAL except their timings", (dropTime /@ a["subs"]) === (dropTime /@ b["subs"])];
  ctl["(ev-00) the same comparison with the end balls of labels 2 and 4 exchanged", Module[{x = a}, x["endBalls"] = Permute[x["endBalls"], Cycles[{{1, 2}}]]; diffKeys[x, b, ks] === {}]]];

(* ---------------- (2d) the three regression pieces inside longer final tasks ---------------- *)
(* the final task's bend lists at T: for each string, bendsBefore of its first string event starting at or after T, else its end lists *)
labels = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
listsAt[a_, T_] := Table[Module[{ev = SortBy[Select[a["events"], MemberQ[{"insert", "release"}, #["type"]] && #["string"] === labels[[s]] && #["tlo"] >= T &], #["tlo"] &]},
    If[ev === {}, a["endBends"][[s]], ev[[1, "bendsBefore"]]]], {s, 8}];
prefixCmp[nm_, fA_, fB_] := Module[{a = Global`pkgGet[fA], b = Global`pkgGet[fB], k, T2, evA},
   T2 = b["T2"]; k = Length[b["subs"]];
   chk["(" <> nm <> ") same T1, mode, params, manifest, version, start balls and start lists as the final task", a["T1"] === b["T1"] && a["mode"] === b["mode"] &&
      a["params"] === b["params"] && a["manifest"] === b["manifest"] && a["version"] === b["version"] && a["startBalls"] === b["startBalls"] && a["startBends"] === b["startBends"],
     ToString[Select[{"T1", "mode", "params", "manifest", "version", "startBalls", "startBends"}, a[#] =!= b[#] &]]];
   chk["(" <> nm <> ") the final task's first " <> ToString[k] <> " subintervals IDENTICAL to the regression's (timings excepted), ending exactly at T2 = " <> ToString[InputForm[T2]],
     Length[a["subs"]] > k && (dropTime /@ Take[a["subs"], k]) === (dropTime /@ b["subs"]) && a["subs"][[k + 1, "t"]] === T2];
   evA = Select[a["events"], #["thi"] <= T2 &];
   chk["(" <> nm <> ") the final task's events inside [T1, T2] IDENTICAL to the regression's (" <> ToString[Length[b["events"]]] <> " events)", evA === b["events"] && b["status"] === "CERTIFIED",
     ToString[{Length[evA], Length[b["events"]]}]];
   chk["(" <> nm <> ") the final task's bend lists at T2 = the regression's end lists", listsAt[a, T2] === b["endBends"]];
   If[b["events"] =!= {}, ctl["(" <> nm <> ") the same event comparison with the first event's enclosure widened by 1e-30",
      Module[{e = b["events"]}, e[[1, "thi"]] = e[[1, "thi"]] + 10^-30; evA === e]]];   (* no event control on a piece without events (it would be vacuous) *)
   ctl["(" <> nm <> ") the same subinterval comparison shifted by one", (dropTime /@ Take[a["subs"], {2, k + 1}]) === (dropTime /@ b["subs"])]];
prefixCmp["[1/4, 3/10] in ev-02", FIN <> "jobs/ev-02/result.m", RG <> "jobs2/tstar/result.m"];
prefixCmp["[1, 21/20] in ev-05", FIN <> "jobs/ev-05/result.m", RG <> "jobs2/t1004/result.m"];
prefixCmp["[3/2, 38/25] in fx-01", FIN <> "jobs/fx-01/result.m", RG <> "jobs2/fixed/result.m"];

Print[""]; Print["=== SUMMARY  checks: ", npass, " passed, ", nfail, " failed"];
If[nfail == 0, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
