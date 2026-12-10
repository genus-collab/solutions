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
(* split-a.wls -- agent w5-split (E7 large radius, workflow 5, stage D part 2, task D4), 8 Oct 2026.
   STEPS 2-4 OF THE EXACT SPLITTING (the E7 analogue of lem:E6Isplit, sec16-08-bounds.tex), machine-checked on the E7 data:
     A  inputs (sha256) and the corner table;
     B  the engines: tropical slopes from the Newton polygons, the split form of LR7/a1 (c), corner part and rest (projections);
     C  Step 2 (one piece): partition, piece kinds, run heights on the gap centre lines, vertical segments on the upper lines (one
        exception, whose corner part vanishes), the slope part (starts, C, ends at infinity), the event values recomputed from LR7/a2;
     D  Step 3 (assembly): sum_P V_P = V_b = sum_c M_bc J_c + r^J_b (table C7 of LR7/b, the E7 plateau lemma, the J_c of LR7/p3);
     E  Step 4 (telescoping): crossings = common ends of consecutive pieces, the four-way slope identity at every crossing (the two band
        lines included), the convergence orders and the tails ranges, the symbolic telescoping identity
        Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b for every row, with controls.
   Writes data/split.m (argument "nowrite" suppresses it).  Exact arithmetic only; no floating-point number decides anything.
   Iterators avoid the symbols of the data files (n, i, t, L, q, hh, aa, bb, cc, kk, g). *)

here = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{here, "split-lib.wl"}]];
argNoWrite = MemberQ[Rest[$ScriptCommandLine], "nowrite"];
colsP = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};          (* point columns, LR7/p3 and LR7/b order *)
expLow[x_, m_] := Sum[x^k/k!, {k, 0, m}];                       (* <= e^x for x >= 0 *)
expUp[x_, m_] := expLow[x, m] + x^(m + 1)/(m + 1)!/(1 - x/(m + 2));   (* >= e^x for 0 <= x < m + 2 *)

(* ============================================================================================================================== *)
section["A. INPUTS (sha256) AND THE CORNER TABLE"];
Do[Module[{hv = sha[f]}, Print["  ", FileNameTake[f, -2], "  ", hv];
   chk["sha256 of " <> FileNameTake[f, -2] <> " is the expected one", hv === expectedSha[f]]], {f, Keys[expectedSha]}];
ctab = cornTab["corners"];
cornKey = <|"C" -> {"C+", "C-"}, "E2&E1" -> {"E2&E1"}, "E4&E5" -> {"E4&E5"}, "p1" -> {"p1"}, "p7" -> {"p7"}, "E5&E6" -> {"E5&E6"},
   "p6" -> {"p6"}|>;
okCorn = Table[Module[{e = ctab[ky]}, {e["level"] == cLevel[cr], e["phaseOverPi"] == cPhase[cr], e["model"] === cType[cr],
     e["puiseux"] == cPuiseux[cr], Sort[Flatten[Position[#, 1] & /@ e["modelRoots"]]] == Sort[cWp[cr]]}], {cr, cornerNames}, {ky, cornKey[cr]}];
If[! allTrue[okCorn], Print["  e7-corners.m: ", InputForm[Table[{ky, ctab[ky]["level"], ctab[ky]["phaseOverPi"], ctab[ky]["model"],
      ctab[ky]["puiseux"], ctab[ky]["modelRoots"]}, {ky, Keys[ctab]}]]]];
chk["my corner table = LR7/a1 e7-corners.m (levels, phases, models, Puiseux orders, model roots) at the 8 corners", allTrue[okCorn]];
okRepCorn = Table[Module[{e = rep["corners"][cr]}, {e["level"] == cLevel[cr], e["type"] === cType[cr], e["phaseOverPi"] == cPhase[cr],
     e["WpSimpleRoots"] == cWp[cr], e["puiseuxBottomTop"] == cPuiseux[cr], e["region"] == cRegion[cr]}], {cr, cornerNames}];
chk["my corner table = w5-rep rep.m corners (level, type, phase, W_p, Puiseux, region)", allTrue[okRepCorn]];
okTailCorn = Table[tailsDat["puiseux"][ky] == cPuiseux[cr], {cr, cornerNames}, {ky, cornKey[cr]}];
chk["Puiseux orders = w5-rest tails.m (Lemma TAILS)", allTrue[okTailCorn]];
chk["regions and lines = rep.m (regionNames, lines)", rep["regionNames"] === regionNames && rep["lines"] === lineSym];
(* rep.m stores the window keys as the symbols S0..S4 (run 1 compared them with my string keys and failed on the key type only) *)
Print["  rep.m Wstar keys: ", InputForm[Keys[rep["bounds"]["Wstar"]]], " (heads ", Head /@ Keys[rep["bounds"]["Wstar"]], ")"];
chk["the split windows W* = rep.m bounds Wstar (keys compared by name, values exactly)",
  KeyMap[ToString, rep["bounds"]["Wstar"]] === Wstar];
chk["labels and dims: (1,1',2,2',2'',3,3',4) with dims (1,1,2,2,2,3,3,4)", Keys[strs] === labels && (dimOf /@ labels) === {1, 1, 2, 2, 2, 3, 3, 4}];

(* ============================================================================================================================== *)
section["B1. TROPICAL SLOPES FROM THE NEWTON POLYGONS OF THE ARM POLYNOMIALS (independent of w5-rep and w5-rest)"];
Do[Print["  L = ", lv, ":  e ", sE[lv], "  f ", sF[lv], "  g ", sG[lv], "  w3 ", sW3[lv], "  s_w ", sW[lv]], {lv, annulusMids}];
expTab = {{{0, 0, 1}, {0, 0, 0, 1}, {0, 1}}, {{0, 1/2, 1/2}, {0, 0, 0, 1}, {0, 1}}, {{0, 1/2, 1/2}, {0, 0, 1/2, 1/2}, {0, 1}},
   {{1/3, 1/3, 1/3}, {0, 0, 1/2, 1/2}, {0, 1}}, {{1/3, 1/3, 1/3}, {0, 0, 1/2, 1/2}, {1/2, 1/2}},
   {{1/3, 1/3, 1/3}, {0, 1/3, 1/3, 1/3}, {1/2, 1/2}}, {{1/3, 1/3, 1/3}, {1/4, 1/4, 1/4, 1/4}, {1/2, 1/2}}};
chk["derived per-label slopes = the canonical chart of LR7/b section 2 (cubic, quartic, quadratic) on the 7 annuli above 102",
  Table[{sE[annulusMids[[k]]], sF[annulusMids[[k]]], sG[annulusMids[[k]]]}, {k, 7}] === expTab];
chk["product relations: each arm's slopes sum to the slope of w3 (= 1) on every annulus",
  allTrue[Table[{Total[sE[lv]] == sW3[lv], Total[sF[lv]] == sW3[lv], Total[sG[lv]] == sW3[lv], sW3[lv] == 1}, {lv, annulusMids}]]];
chk["slopes constant on each annulus (mid -1/4, mid, mid +1/4)",
  allTrue[Table[sW[lv - 1/4] == sW[lv] == sW[lv + 1/4], {lv, annulusMids}]]];
armChange = Table[{sE[annulusMids[[k]]] =!= sE[annulusMids[[k + 1]]], sF[annulusMids[[k]]] =!= sF[annulusMids[[k + 1]]],
    sG[annulusMids[[k]]] =!= sG[annulusMids[[k + 1]]]}, {k, 6}];
Print["  arm slope changes at 103, 104, 105, 107, 110, 122 (cubic, quartic, quadratic): ", armChange];
chk["each arm changes slope exactly at its own corner levels (cubic 103, 105; quartic 104, 110, 122; quadratic 107)",
  armChange === {{True, False, False}, {False, True, False}, {True, False, False}, {False, False, True}, {False, True, False},
    {False, True, False}}];
chk["w3 changes slope only at 102 (below: 0, above: 1)", sW3[101] == 0 && allTrue[Table[sW3[lv] == 1, {lv, annulusMids}]]];
chk["top slope: TS(gamma, L > 122) = gamma_3/12 for all 126 roots", allTrue[Table[TS[rt, 125] == rt[[3]]/12, {rt, allRoots}]]];
chk["bottom annulus: TS(gamma, 102 < L < 103) = <gamma, alpha3> for all 126 roots",
  allTrue[Table[TS[rt, 205/2] == pr[rt, alpha[3]], {rt, allRoots}]]];
chk["root-coordinate slope = slope through the split form of LR7/a1 (c) (base 1/12), all 126 roots x 7 annuli",
  allTrue[Table[TS[rt, lv] == TSsplit[rt, lv], {rt, allRoots}, {lv, annulusMids}]]];
ctrl["the split form with E6's base coefficient 1/6 disagrees with the root-coordinate slope",
  ! allTrue[Table[TS[rt, lv] == TSsplit[rt, lv, 1/6], {rt, allRoots}, {lv, annulusMids}]]];
ctrl["a wrong Newton polygon (quartic mu^2 coefficient Q6^2 instead of Q6) changes the quartic slopes",
  Block[{quarticVals = Function[lv, {0, 0, valQ[{0, 0, 0, 0, 0, 2, 0}], valQ[{0, 0, 0, 0, 1, 2, 0}], valQ[{0, 0, 0, 1, 2, 3, 0}] + valW3[lv]}]},
   Table[sF[annulusMids[[k]]], {k, 7}] =!= expTab[[All, 2]]]];

section["B2. CORNER PART AND REST (orthogonal projections): end slopes by two routes, rest slopes constant on the regions"];
okPerp = Table[Table[pr[projPerp[rt, cr], alpha[kx]] == 0, {kx, cWp[cr]}], {cr, cornerNames}, {rt, allRoots}];
chk["the rest root gamma - proj_V(gamma) is orthogonal to the roots of W_p (7 corners x 126 roots)", allTrue[okPerp]];
okConst = Table[restSlopeBelow[cr, rt] == restSlopeAbove[cr, rt], {cr, cornerNames}, {rt, allRoots}];
chk["rest slope s_p(gamma) is the same just below and just above L_p (7 corners x 126 roots)", allTrue[okConst]];
chk["rest slope at C is 0 for every root (the W_C-invariant part has slope 0 on B_C)",
  allTrue[Table[restSlope["C", rt] == 0, {rt, allRoots}]]];
okTopZero = Table[modelTopA[cr, rt] == 0, {cr, DeleteCases[cornerNames, "C"]}, {rt, allRoots}];
chk["the corner part of every arm corner has slope 0 above its corner level (sum of its coefficients 0)", allTrue[okTopZero]];
okAB = Table[{If[cr === "C", True, modelBottomA[cr, rt] == modelBottomB[cr, rt]], modelTopA[cr, rt] == modelTopB[cr, rt]},
   {cr, cornerNames}, {rt, allRoots}];
chk["end slopes of the corner part: projection route = LR7/a2 model one-forms with the model label slopes and LR7/b's charts", allTrue[okAB]];
okCoefA2 = Table[coefOf[cr, rt] == modelCoefB[cr, rt], {cr, {"E2&E1", "E4&E5", "p7", "p1", "E5&E6", "p6"}}, {rt, allRoots}];
chk["coefficients of the projection on the canonical positions = LR7/a2's one-form coefficients (A1, A2, A3; 126 roots)",
  allTrue[okCoefA2]];
ctrl["route B with the top label slopes at the bottom of the A2 corners disagrees",
  Block[{bottomChartSlopes = Function[cr, Switch[cType[cr], "A1", {0, 1}, "A2", {1/3, 1/3, 1/3}, "A3", {0, 1/3, 1/3, 1/3}, "C", {Missing[]}]]},
   ! allTrue[Table[modelBottomA[cr, rt] == modelBottomB[cr, rt], {cr, {"p1", "E5&E6"}}, {rt, allRoots}]]]];
ctrl["route B with the A1-type slopes (0, 1, 0, 0) on the p6 bottom chart disagrees",
  Block[{bottomChartSlopes = Function[cr, Switch[cType[cr], "A1", {0, 1}, "A2", {0, 1/2, 1/2}, "A3", {0, 1, 0, 0}, "C", {Missing[]}]]},
   ! allTrue[Table[modelBottomA["p6", rt] == modelBottomB["p6", rt], {rt, allRoots}]]]];
(* comparison with the rest slopes stored by w5-rep (computed there by its own code) *)
repPairs = Flatten[Table[Module[{pc = pcx}, Table[{b, pc["index"], pc["region"], rs[[1]], rs[[2]]}, {rs, pc["restSlopes"]}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 2];
myRest[rg_, gm_] := If[rg == 6, bandSlope[gm], restSlope[regionCorner[rg], gm]];
okRepRest = (#[[5]] == myRest[#[[3]], #[[4]]]) & /@ repPairs;
Print["  (piece, root) pairs with a stored rest slope: ", Length[repPairs]];
chk["my rest slopes (band: full slope) = w5-rep's stored rest slopes on all " <> ToString[Length[repPairs]] <> " (piece, root) pairs",
  Length[repPairs] == 546 && allTrue[okRepRest]];

(* ============================================================================================================================== *)
section["C0. THE REGIONS FOR EVERY SPLIT SET IN W* (exact)"];
winOf[sx_] := If[NumberQ[sx], {sx, sx, False}, Module[{w = Wstar[SymbolName[sx]]}, {w[[1]], w[[2]], SymbolName[sx] =!= "S0"}]];
cornerLevels = {102, 103, 104, 105, 107, 110, 122};
regionOK = Table[Module[{lo = regionLo[rg], hi = regionHi[rg], cr = regionCorner[rg], wl, wh, insideOK, otherOK, lvls},
    wl = If[lo === -Infinity, {-Infinity, -Infinity, False}, winOf[lo]];
    wh = If[hi === Infinity, {Infinity, Infinity, False}, winOf[hi]];
    (* the union over W* of the region: from wl[[1]] (excluded if that window is open below) to wh[[2]] *)
    lvls = Select[cornerLevels, (If[wl[[3]], # > wl[[1]], # >= wl[[1]]] && # <= wh[[2]]) &];
    insideOK = If[cr === None, lvls === {},
      (wl[[2]] < cLevel[cr]) && (cLevel[cr] < wh[[1]] || (cLevel[cr] == wh[[1]] && wh[[3]]))];
    otherOK = If[cr === None, True, lvls === {cLevel[cr]}];
    Print["  region ", rg, " (", regionNames[[rg + 1]], "): corner levels in the union over W*: ", lvls];
    insideOK && otherOK], {rg, 0, 7}];
chk["for every S in W* each corner region contains exactly one corner level, strictly inside; the band contains none", allTrue[regionOK]];
(* the model obstacles of p lie at |lambda| = |lambda*_p| < 1 (A1 1/4, A2 4/27, A3 27/256), the upper line at |lambda| = e^{(S_up - L_p) t} > 1;
   at C, |lambda*_+-| = |1 -+ r|^2 <= (1 + e^{-4})^2 <= (1 + 1/50)^2 < 2 < 5 <= e^2 <= |lambda_C| on S0 (t >= 8, S0 >= 102 + 1/4) *)
chk["no model obstacle beyond the upper line of its region (A_n: |lambda*| < 1 < |lambda| there; C: (1 + 1/50)^2 < 2 < e^2)",
  1/4 < 1 && 4/27 < 1 && 27/256 < 1 && expLow[4, 8] >= 50 && (1 + 1/50)^2 < 2 && expLow[2, 2] >= 2 && 8 (Wstar["S0"][[1]] - 102) >= 2];

(* ============================================================================================================================== *)
section["C1-C2. STEP 2: THE PIECES (partition of the events, kinds)"];
okPart = Table[Module[{pcs = strs[b]["pieces"], ne = Length[strs[b]["events"]]},
    {Flatten[#["events"] & /@ pcs] === Range[ne], (#["index"] & /@ pcs) === Range[Length[pcs]],
     pcs[[1]]["entry"] === "start", pcs[[-1]]["exit"] === "infinity",
     allTrue[Table[pcs[[jx]]["entry"] === jx - 1, {jx, 2, Length[pcs]}]], allTrue[Table[pcs[[jx]]["exit"] === jx, {jx, 1, Length[pcs] - 1}]],
     Length[strs[b]["crossings"]] == Length[pcs] - 1, allTrue[Table[strs[b]["crossings"][[jx]]["index"] == jx, {jx, Length[pcs] - 1}]]}],
   {b, labels}];
chk["every event lies in exactly one piece, in order; piece j has entry j - 1 and exit j; first entry = start, last exit = infinity; " <>
   "crossings = pieces - 1 per string", allTrue[okPart]];
(* the pieces cover the representative exactly and the path is continuous: the segments of the pieces, in order, are the segments of
   the item list of rep.m, the crossings are its crossing items, and every segment starts where the previous one ends *)
segStart[sg_] := Switch[sg["kind"], "run" | "startRun" | "bandRun", {sg["from"], sg["Y"]}, "vert", {sg["line"], sg["Y1"]},
   "fold", {sg["from"], sg["Y"]}, "atInfinity", {Infinity, sg["Y1"]}, _, {"?"}];
segEnd[sg_] := Switch[sg["kind"], "run" | "startRun" | "bandRun", {sg["to"], sg["Y"]}, "vert", {sg["line"], sg["Y2"]},
   "fold", {sg["from"], sg["Y"]}, "atInfinity", {Infinity, sg["Y2"]}, _, {"?"}];
okCont = Table[Module[{its = strs[b]["items"], segsP, segsI, crI, ok1, ok2, ok3},
    segsP = Flatten[#["segments"] & /@ strs[b]["pieces"], 1];
    segsI = Select[its, #["item"] === "seg" &]; crI = Select[its, #["item"] === "cross" &];
    ok1 = (segsP === segsI) && (Length[crI] == Length[strs[b]["crossings"]]) &&
      allTrue[Table[KeyDrop[strs[b]["crossings"][[jx]], {"index", "slope"}] === crI[[jx]], {jx, Length[crI]}]];
    ok2 = allTrue[Table[segEnd[segsI[[jx]]] === segStart[segsI[[jx + 1]]], {jx, Length[segsI] - 1}]];
    (* every crossing item sits at the common point of the two segments around it *)
    ok3 = allTrue[Table[Module[{pos = First[FirstPosition[its, crI[[jx]]]], prev, next},
        prev = its[[pos - 1]]; next = its[[pos + 1]];
        segEnd[prev] === {crI[[jx]]["line"], crI[[jx]]["Y"]} && segStart[next] === {crI[[jx]]["line"], crI[[jx]]["Y"]}], {jx, Length[crI]}]];
    {ok1, ok2, ok3, segStart[First[segsI]][[1]] === "crit", segEnd[Last[segsI]][[1]] === Infinity}], {b, labels}];
Print["  path continuity per string {pieces = items, consecutive segments join, crossings at the joins, start at crit, end at +oo}: ",
  okCont];
chk["the pieces cover Gamma*_b exactly and the path is continuous (each segment starts where the previous ends; each crossing sits " <>
   "at the join of its two segments; the path starts at the critical value and ends at Re ell = +oo), so T_b = sum_P int_P", allTrue[okCont]];
ctrl["a vertical step with a wrong end height (T[1] item 2 ending at -137/24 + 2) breaks the continuity",
  Module[{its = strs["1"]["items"], segsI}, segsI = Select[its, #["item"] === "seg" &];
   segsI[[2]] = Append[segsI[[2]], "Y2" -> {-137/24 + 2, None}];
   ! allTrue[Table[segEnd[segsI[[jx]]] === segStart[segsI[[jx + 1]]], {jx, Length[segsI] - 1}]]]];
evOf[b_, ix_] := strs[b]["events"][[ix]];
kindOK[b_, pc_] := Module[{pe = pc["events"], kinds, rg = pc["region"], e1, e2},
   kinds = (evOf[b, #]["kind"]) & /@ pe;
   Switch[pc["kind"],
    "startC", rg == 0 && kinds === {"start"} && evOf[b, pe[[1]]]["corner"] === "C",
    "startOut", kinds === {"start"} && evOf[b, pe[[1]]]["dir"] == 1 && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "startIn", kinds === {"start"} && evOf[b, pe[[1]]]["dir"] == -1 && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "crossing", kinds === {"cross"} && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "pass", kinds === {"pass"} && rg == cRegion[evOf[b, pe[[1]]]["corner"]] && pc["exit"] =!= "infinity",
    "final pass", kinds === {"pass"} && evOf[b, pe[[1]]]["corner"] === "p6" && evOf[b, pe[[1]]]["dir"] == 1 && pc["exit"] === "infinity",
    "uturn", (e1 = evOf[b, pe[[1]]]; e2 = evOf[b, pe[[2]]];
      kinds === {"uturn1", "uturn2"} && e1["id"] === e2["id"] && Abs[e1["gap"] - e2["gap"]] == 1 && e1["dir"] == -e2["dir"] &&
       e1["corner"] === e2["corner"] && rg == cRegion[e1["corner"]]),
    "cturn", kinds === {"cturn"} && rg == 0,
    "band", kinds === {} && rg == 6,
    _, False]];
okKinds = Table[kindOK[b, pc], {b, labels}, {pc, strs[b]["pieces"]}];
kindCount = Counts[Flatten[Table[pc["kind"], {b, labels}, {pc, strs[b]["pieces"]}]]];
Print["  piece kinds: ", kindCount];
chk["every piece's kind matches its events (start, crossing, pass, final pass, U-turn = two passages at one vertex in adjacent gaps " <>
   "and opposite directions, C-turn, band = no event)", allTrue[okKinds]];
chk["counts: 380 pieces = startC 2 + startOut 1 + startIn 5 + crossing 261 + pass 7 + final pass 8 + uturn 26 + cturn 29 + band 41",
  Total[kindCount] == 380 && KeySort[kindCount] === KeySort[<|"startC" -> 2, "crossing" -> 261, "band" -> 41, "final pass" -> 8,
     "startIn" -> 5, "cturn" -> 29, "uturn" -> 26, "pass" -> 7, "startOut" -> 1|>]];
chk["every piece lies in one region (all its segments) and holds at most two events",
  allTrue[Table[{Length[Union[#["region"] & /@ pc["segments"]]] == 1, First[Union[#["region"] & /@ pc["segments"]]] == pc["region"],
     Length[pc["events"]] <= 2}, {b, labels}, {pc, strs[b]["pieces"]}]]];

section["C3-C5. STEP 2: THE MODEL PATHS (run heights, vertical segments, the downward-first U-turn)"];
argOver = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 1, "p1" -> 0, "p7" -> 1, "E5&E6" -> 0, "p6" -> 1|>;   (* arg(lambda*_p)/pi *)
gapCentre[cr_, gp_] := cPhase[cr] + 2 gp + If[cType[cr] === "A2", 1, 0];
segOK[b_, sg_] := Module[{rg = sg["region"], e},
   Switch[sg["kind"],
    "run", e = evOf[b, sg["event"]];
     MemberQ[{"cross", "uturn1", "uturn2", "pass"}, e["kind"]] && rg == cRegion[e["corner"]] &&
      sg["Y"] === {gapCentre[e["corner"], e["gap"]], None} && sg["dir"] == e["dir"] &&
      sg["from"] === If[e["dir"] == 1, regionLo[rg], regionHi[rg]] && sg["to"] === If[e["dir"] == 1, regionHi[rg], regionLo[rg]],
    "startRun", e = evOf[b, sg["event"]];
     e["kind"] === "start" && rg == cRegion[e["corner"]] && sg["from"] === "crit" &&
      sg["to"] === If[e["dir"] == 1, regionHi[rg], regionLo[rg]] && sg["Y"][[2]] === e["id"][[1]] &&
      sg["Y"][[1]] == cPhase[e["corner"]] + argOver[e["corner"]] + 2 e["k"],
    "fold", e = evOf[b, sg["event"]];
     e["kind"] === "cturn" && rg == 0 && sg["from"] === lineOf[0] && sg["to"] === "crit" && sg["Y"][[2]] === "1" &&
      sg["Y"][[1]] == cPhase["C"] + argOver["C"] + 2 e["k"],
    "bandRun", rg == 6 && MemberQ[{{113, 116, 1}, {116, 113, -1}}, {sg["from"], sg["to"], sg["dir"]}],
    "vert", MemberQ[{"step", "band", "U-turn"}, sg["role"]],
    "atInfinity", rg == 7,
    _, False]];
okSegs = Table[segOK[b, sg], {b, labels}, {pc, strs[b]["pieces"]}, {sg, pc["segments"]}];
chk["every run lies on the centre line of the gap of its event (A1, A3: phase + 2n; A2: phase + 2n + 1), spans its region in its " <>
   "direction; start runs begin at the critical value at the height of the local lift k; C-turn folds at the lift (1, k)", allTrue[okSegs]];
ctrlSegs = Module[{pc = strs["2'"]["pieces"][[5]], sg2},
   sg2 = SelectFirst[pc["segments"], #["kind"] === "run" &];
   ! segOK["2'", Append[sg2, "Y" -> {sg2["Y"][[1]] + 2, None}]]];
ctrl["a run moved by one gap (Y + 2) is refused", ctrlSegs];
vertList = Flatten[Table[Module[{pc = pcx}, Table[{b, pc["index"], pc["region"], sg}, {sg, Select[pc["segments"], #["kind"] === "vert" &]}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 2];
vertUpper = Select[vertList, #[[4]]["line"] === regionHi[#[[3]]] &];
vertLower = Select[vertList, #[[4]]["line"] === regionLo[#[[3]]] &];
Print["  vertical segments: ", Length[vertList], ", on the upper line of their region: ", Length[vertUpper], ", on the lower line: ",
  Length[vertLower], " ", InputForm[{#[[1]], #[[2]], #[[3]], #[[4]]["role"], #[[4]]["line"]} & /@ vertLower]];
chk["every vertical segment lies on the upper line of its region except exactly one: the U-turn segment of T[1'] piece 13 on S2 (p1)",
  Length[vertUpper] + Length[vertLower] == Length[vertList] && Length[vertLower] == 1 &&
   vertLower[[1, 1]] === "1'" && vertLower[[1, 2]] == 13 && vertLower[[1, 3]] == 3 && vertLower[[1, 4]]["role"] === "U-turn" &&
   vertLower[[1, 4]]["line"] === Global`S2];
uturnFar = Flatten[Table[Module[{pc = pcx, e1, far},
     If[pc["kind"] =!= "uturn", Nothing,
      e1 = evOf[b, pc["events"][[1]]]; far = If[e1["dir"] == 1, regionHi[pc["region"]], regionLo[pc["region"]]];
      {If[far === Infinity, Count[pc["segments"], s_ /; s["kind"] === "atInfinity"] == 1,
        Count[pc["segments"], s_ /; s["kind"] === "vert" && s["role"] === "U-turn" && s["line"] === far] == 1], far}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 1];
chk["every U-turn has its connecting segment on the far line in the direction of its first passage (25 upper, 16 of them at +oo, 1 lower)",
  allTrue[uturnFar[[All, 1]]] && Length[uturnFar] == 26 && Count[uturnFar[[All, 2]], Infinity] == 16];
(* the two gaps of a U-turn are the two gaps adjacent to its vertex obstacle o_k: {k, k + 1} (A1, A3), {k - 1, k} (A2) *)
uturnGaps = Flatten[Table[Module[{pc = pcx, e1, e2, kv},
     If[pc["kind"] =!= "uturn", Nothing, e1 = evOf[b, pc["events"][[1]]]; e2 = evOf[b, pc["events"][[2]]]; kv = e1["k"];
      Sort[{e1["gap"], e2["gap"]}] === If[cType[e1["corner"]] === "A2", {kv - 1, kv}, {kv, kv + 1}] && e2["k"] == kv]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 1];
chk["the two passages of every U-turn lie in the two gaps adjacent to its vertex obstacle (26 U-turns)", Length[uturnGaps] == 26 &&
   allTrue[uturnGaps]];
hairpin = strs["1'"]["pieces"][[13]];
hairRoots = Union[Join[{hairpin["rootIn"], hairpin["rootOut"]}, Flatten[{evOf["1'", #]["rootBefore"], evOf["1'", #]["rootAfter"]} & /@
      hairpin["events"], 1]]];
Print["  the downward-first U-turn: T[1'] piece ", hairpin["index"], ", corner ", hairpin["corner"], ", events ", hairpin["events"],
  ", roots ", hairRoots, ", values ", evOf["1'", #]["value"] & /@ hairpin["events"]];
chk["its root is orthogonal to alpha1, alpha2: the corner part at p1 vanishes identically (coefficients 0), its values are 0",
  hairpin["corner"] === "p1" && allTrue[Table[coefOf["p1", rt] == {0, 0, 0}, {rt, hairRoots}]] &&
   allTrue[(evOf["1'", #]["value"] === 0) & /@ hairpin["events"]]];
ctrl["the same test refuses the root alpha2 (not orthogonal to the roots of W_p1)", coefOf["p1", alpha[2]] =!= {0, 0, 0}];

section["C6. STEP 2: THE SLOPE PART CONTRIBUTES NOTHING TO V_P"];
startEvs = Flatten[Table[Module[{e = ex}, If[e["kind"] === "start", {{b, e}}, {}]], {b, labels}, {ex, strs[b]["events"]}], 2];
Print["  starts: ", {#[[1]], #[[2]]["cornerRaw"], #[[2]]["k"], #[[2]]["dir"], #[[2]]["rootAfter"]} & /@ startEvs];
chk["at every start the root lies in span(roots of W_p): its W_p-invariant part is 0, so s_p = 0 and the rest vanishes (8 starts)",
  Length[startEvs] == 8 && allTrue[Table[{projPerp[se[[2]]["rootAfter"], se[[2]]["corner"]] == ConstantArray[0, 7],
      restSlope[se[[2]]["corner"], se[[2]]["rootAfter"]] == 0}, {se, startEvs}]]];
ctrl["a start root with a non-zero invariant part (alpha6 + alpha5 + alpha4 + alpha3 at p6) has s_p != 0",
  restSlope["p6", {0, 0, 1, 1, 1, 1, 0}] != 0];
cturnEvs = Flatten[Table[Module[{e = ex}, If[e["kind"] === "cturn", {{b, e}}, {}]], {b, labels}, {ex, strs[b]["events"]}], 2];
chk["at every C-turn the two legs carry the same rest: proj_perp(s3 gamma) = proj_perp(gamma) (29 C-turns); the rest slope there is 0",
  Length[cturnEvs] == 29 && allTrue[Table[{projPerp[ce[[2]]["rootAfter"], "C"] == projPerp[ce[[2]]["rootBefore"], "C"],
      restSlope["C", ce[[2]]["rootBefore"]] == 0}, {ce, cturnEvs}]]];
endsInf = Table[Module[{pc = pcx}, {pc["entry"] === "start", MemberQ[{"startC", "startOut", "startIn"}, pc["kind"]]}], {b, labels},
   {pcx, strs[b]["pieces"]}];
chk["the extended model path of every piece except the 8 start pieces runs from an end at infinity to an end at infinity (FP of the " <>
   "slope part 0); the start pieces are exactly the pieces whose entry is a start", allTrue[Map[(#[[1]] == #[[2]]) &, endsInf, {2}]] &&
   Count[Flatten[endsInf[[All, All, 1]]], True] == 8];
fpTop = Integrate[Exp[Global`hx Global`xx], {Global`xx, Global`x0, Infinity}, Assumptions -> Re[Global`hx] < 0];
fpBot = Integrate[Exp[Global`hx Global`xx], {Global`xx, -Infinity, Global`x0}, Assumptions -> Re[Global`hx] > 0];
Print["  FP int_{x0}^{oo} e^{h x} dx = ", InputForm[fpTop], " (Re h < 0);  FP int_{-oo}^{x0} e^{h x} dx = ", InputForm[fpBot], " (Re h > 0)"];
chk["the two half-line finite parts of e^{h ell} cancel: -e^{h x0}/h + e^{h x0}/h = 0", Simplify[fpTop + fpBot] === 0 &&
   Simplify[fpTop + Exp[Global`hx Global`x0]/Global`hx] === 0];

section["C7. STEP 2: THE EVENT VALUES RECOMPUTED FROM LR7/a2 (independent implementation) AND V_P"];
chk["A1: per-label P_0 from the form value: P_0[vL] = -G1, P_0[vs] = G1 (LR7/a2 P0note); the form value of vs = -(form value of vL)",
  P0A1L === -1 && P0A1s === 1 && lau[ci["A1"]["P0"]["vs"]/G1] === -P0A1form];
chk["A2: P_0[v1] + P_0[v2] + P_0[v3] = 0; A3: P_n sums to 0 over the four labels (n = 0..11)",
  Expand[Total[P0A2]] === 0 && allTrue[Table[Expand[Sum[PnLabel["A3", lb, gp], {lb, 4}]] === 0, {gp, 0, 11}]]];
chk["transport tables: A3 pi_n has period 12 and is LR7/b's table (a2'); A2 pi_n period 6 (pi_1 = (3,2,1)); A1 swap for odd n",
  allTrue[Table[piGap["A3", gp] === piGap["A3", gp + 12], {gp, 0, 11}]] &&
   (piGap["A3", #] & /@ Range[0, 11]) === {{1, 2, 3, 4}, {2, 1, 3, 4}, {4, 1, 3, 2}, {3, 1, 4, 2}, {1, 3, 4, 2}, {2, 3, 4, 1}, {4, 3, 2, 1},
     {3, 4, 2, 1}, {1, 4, 2, 3}, {2, 4, 1, 3}, {4, 2, 1, 3}, {3, 2, 1, 4}} &&
   (piGap["A2", #] & /@ Range[0, 5]) === {{1, 2, 3}, {3, 2, 1}, {2, 3, 1}, {1, 3, 2}, {3, 1, 2}, {2, 1, 3}} &&
   allTrue[Table[piGap["A2", gp] === piGap["A2", gp + 6], {gp, 0, 5}]] && piGap["A1", 1] === {2, 1} && piGap["A1", 2] === {1, 2}];
chk["A1 and A2 passage values = LR7/a2's closed forms passRoot, passRootEven/Odd at the five A1/A2 corners (126 roots, gaps 0..11)",
  allTrue[Table[{
     Table[valueUp[cr, rt, gp] === Expand[ci["A1"]["passRoot"]/G1 /. {Global`bb -> pr[rt, alpha[cWp[cr][[1]]]], Global`n -> gp}],
      {cr, {"E2&E1", "E4&E5", "p7"}}],
     Table[valueUp[cr, rt, gp] === Expand[If[EvenQ[gp], ci["A2"]["passRootEven"], ci["A2"]["passRootOdd"]]/G2 /.
         {Global`aa -> pr[rt, alpha[cWp[cr][[1]]]], Global`bb -> pr[rt, alpha[cWp[cr][[2]]]], Global`n -> gp}], {cr, {"p1", "E5&E6"}}]},
    {rt, allRoots}, {gp, 0, 11}]]];
chk["A3 transcription: with the labelling v_i <-> f_i my passage values equal LR7/a2's passRootMod3 (126 roots, gaps 0..11)",
  Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 2, 3, 4}]]},
   allTrue[Table[valueUp["p6", rt, gp] === Expand[ci["A3"]["passRootMod3"][[Mod[gp, 3] + 1]]/G3 /.
        {Global`aa -> pr[rt, alpha[6]], Global`bb -> pr[rt, alpha[5]], Global`cc -> pr[rt, alpha[4]], Global`n -> gp}], {rt, allRoots}, {gp, 0, 11}]]]];
a3book[gm_, gp_] := Module[{av = pr[gm, alpha[6]], bv = pr[gm, alpha[5]], cv = pr[gm, alpha[4]]},
   Expand[-qS^(2 gp) Switch[Mod[gp, 3], 0, av qS^-2 + (av + bv) qS^2 + (av + bv + cv), 1, av qS^2 + (av + bv) + (av + bv + cv) qS^-2,
      2, av + (av + bv) qS^-2 + (av + bv + cv) qS^2]]];
chk["A3 passage values on the canonical chart (v1, v4, v2, v3) = LR7/b (a2') for all 126 roots, gaps 0..11",
  allTrue[Table[valueUp["p6", rt, gp] === a3book[rt, gp], {rt, allRoots}, {gp, 0, 11}]]];
chk["every passage transport maps roots to roots and is inverted by the downward transport (6 arm corners x 126 roots x gaps 0..11)",
  allTrue[Table[With[{gu = transportUp[cr, rt, gp]}, isRoot[gu] && transportDown[cr, gu, gp] == rt], {cr, DeleteCases[cornerNames, "C"]},
     {rt, allRoots}, {gp, 0, 11}]]];
recompute[b_] := Module[{evs = strs[b]["events"]},
   Table[Module[{e = evs[[ix]], cr, val, aft, bef},
     cr = e["corner"]; bef = e["rootBefore"];
     Switch[e["kind"],
      "start", val = startValue[cr, e["k"], e["dir"]]; aft = startRoot[cr, e["k"], e["dir"]],
      "cturn", val = cturnValue[bef, e["k"]]; aft = refl[bef, 3],
      _, If[e["dir"] == 1,
        val = valueUp[cr, bef, e["gap"]]; aft = transportUp[cr, bef, e["gap"]],
        aft = transportDown[cr, bef, e["gap"]]; val = -valueUp[cr, aft, e["gap"]]]];
     <|"i" -> ix, "value" -> Expand[val], "rootAfter" -> aft, "okValue" -> (Expand[val - e["value"]] === 0),
      "okRoot" -> (aft === e["rootAfter"]), "okCont" -> If[ix > 1, evs[[ix - 1]]["rootAfter"] === bef, True]|>], {ix, Length[evs]}]];
rec = AssociationMap[recompute, labels];
nOkV = Total[Table[Count[rec[b][[All, "okValue"]], True], {b, labels}]];
nOkR = Total[Table[Count[rec[b][[All, "okRoot"]], True], {b, labels}]];
nOkC = Total[Table[Count[rec[b][[All, "okCont"]], True], {b, labels}]];
Print["  recomputed values equal rep.m's: ", nOkV, " of 365;  roots after: ", nOkR, " of 365;  root continuity: ", nOkC, " of 365"];
chk["the 365 event values (starts, A1/A2/A3 passages up and down, U-turn passages, passes, C-turns) recomputed from LR7/a2's closed " <>
   "forms equal those of rep.m (= LR7/b), and so do the roots after the events", nOkV == 365 && nOkR == 365 && nOkC == 365];
chk["final roots: alpha3-coefficient = dim(b) and top slope TS(final root) = dim(b)/12 = A_0(b) for the 8 strings (tail normalisation)",
  allTrue[Table[With[{gf = rec[b][[-1]]["rootAfter"]}, gf[[3]] == dimOf[b] && TS[gf, 125] == dimOf[b]/12], {b, labels}]]];
countMis[] := Total[Table[Count[recompute[b][[All, "okValue"]], False] + Count[recompute[b][[All, "okRoot"]], False], {b, labels}]];
mis1 = Block[{piGap = Function[{typ, gp}, Module[{bc = bottomChart[typ], tc = topChart[typ]},
       Table[First[FirstPosition[tc, relabel[typ, bc[[jj]], If[typ === "A3", 0, gp]]]], {jj, Length[bc]}]]]}, countMis[]];
ctrl["A3 passages with the gap-0 relabelling in every gap: " <> ToString[mis1] <> " mismatches", mis1 > 0];
mis2 = Block[{PnLabel = Function[{typ, lab, gp}, Switch[typ, "A1", qS^(2 gp) If[lab == 1, P0A1L, P0A1s], "A2", qS^(2 gp) P0A2[[lab]],
        "A3", lau[PnA3fun[lab, gp]/G3]]]}, countMis[]];
ctrl["A2 passages without the odd-gap sheet exchange: " <> ToString[mis2] <> " mismatches", mis2 > 0];
mis3 = Block[{cturnValue = Function[{gm, kc}, -pr[gm, alpha[3]] qS^(2 kc + 2)]}, countMis[]];
ctrl["C-turns one lift higher: " <> ToString[mis3] <> " mismatches", mis3 > 0];
mis4 = Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 2, 3, 4}]]}, countMis[]];
ctrl["the naive p6 bottom chart (v1, v2, v3, v4) <-> (f1, f2, f3, f4): " <> ToString[mis4] <> " mismatches", mis4 > 0];
(* V_P per piece, in the units of its corner (G_p kappa_p^h; K_C+ kappa_C^h; K_C- kappa_C^h) *)
VPof[b_, pc_] := Total[(rec[b][[#]]["value"]) & /@ pc["events"]];
VPtab = Table[<|"string" -> b, "piece" -> pc["index"], "region" -> pc["region"], "kind" -> pc["kind"], "events" -> pc["events"],
     "VP" -> Expand[VPof[b, pc]], "unit" -> If[pc["region"] == 6, "none (band: no corner)",
       If[pc["region"] == 0, Module[{e = evOf[b, pc["events"][[1]]]}, If[e["kind"] === "start" && e["cornerRaw"] === "C-",
          "K_C- kappa_C^h", "K_C+ kappa_C^h"]], "G_p kappa_p^h (" <> regionCorner[pc["region"]] <> ")"]]|>,
    {b, labels}, {pc, strs[b]["pieces"]}];
chk["band pieces: no event, V_P = 0; each runs between the two band lines (one band run from 113 to 116 or back)",
  allTrue[Table[If[pc["region"] == 6, {pc["events"] === {}, VPof[b, pc] === 0,
       Sort[Cases[pc["segments"], s_ /; s["kind"] === "bandRun" :> Sort[{s["from"], s["to"]}]]] === {{113, 116}}}, True],
     {b, labels}, {pc, strs[b]["pieces"]}]]];

(* ============================================================================================================================== *)
section["D. STEP 3: sum_P V_P = V_b = sum_c M_bc J_c + r^J_b"];
rowFromPieces[b_] := Module[{acc = AssociationThread[colsP -> 0], cp = 0, cm = 0},
   Do[Module[{pc = pcx, v},
     v = VPof[b, pc];
     Which[pc["region"] == 6, Null,
      pc["region"] == 0, If[pc["kind"] === "startC" && evOf[b, pc["events"][[1]]]["cornerRaw"] === "C-", cm += v, cp += v],
      True, acc[regionCorner[pc["region"]]] += v]], {pcx, strs[b]["pieces"]}];
   Expand[Join[Values[acc], {cp, cm, -(cp + cm), 2 I cm}]]];
bookRows = AssociationThread[bk["labels"] -> bk["rows"]];
chk["b-book-a.m: columns (E2&E1, p1, E4&E5, E5&E6, p6, p7, c+, c-, W, R) and labels in R(q)'s order",
  bk["columns"] === Join[colsP, {"c+", "c-", "W", "R"}] && bk["labels"] === labels];
okRows = Table[Expand[rowFromPieces[b] - bookRows[b]] === ConstantArray[0, 10], {b, labels}];
chk["the per-piece model values add up, per corner, to the rows of table C7 of LR7/b (8 rows x 10 entries)", allTrue[okRows]];
chk["table C7: W_b = -(c+_b + c-_b) and R_b = 2 i c-_b in every row",
  allTrue[Table[Expand[bookRows[b][[9]] + bookRows[b][[7]] + bookRows[b][[8]]] === 0 && Expand[bookRows[b][[10]] - 2 I bookRows[b][[8]]] === 0,
    {b, labels}]]];
ctrlRow1 = Block[{VPof = Function[{bx, pc}, Total[(rec[bx][[#]]["value"]) & /@ pc["events"]] + If[bx === "1'" && pc["index"] == 3, qS^2, 0]]},
   Expand[rowFromPieces["1'"] - bookRows["1'"]] =!= ConstantArray[0, 10]];
ctrl["one event value altered (T[1'] piece 3 + q^2) breaks the row identity", ctrlRow1];
strsDrop = strs; strsDrop["2"] = Append[strs["2"], "pieces" -> Delete[strs["2"]["pieces"], 10]];
ctrlRow2 = Block[{strs = strsDrop}, Expand[rowFromPieces["2"] - bookRows["2"]] =!= ConstantArray[0, 10]];
ctrl["one piece dropped (T[2] piece 10) breaks the row identity", ctrlRow2];
jcols = jz["columns"]; tt = Global`tt; hhS = Global`hh;
chk["LR7/p3 column order (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C)", jz["columnOrder"] === Join[colsP, {"1_C", "omega_C"}]];
jOK = Table[Module[{cx = jcols[[k]], nm = jcols[[k]]["name"], lvl, ph},
    {lvl, ph} = If[MemberQ[colsP, nm], {cLevel[nm], cPhase[nm]}, {102, -67/12}];
    Simplify[cx["leadingTermPath"] - If[nm === "omega_C", -(tt - I Pi/6) Exp[hhS (lvl tt + I Pi ph)], (2/hhS) Exp[hhS (lvl tt + I Pi ph)]]] === 0],
   {k, 8}];
Print["  J leading terms along the path = z kappa_c^h (points, 1_C), -x3 kappa_C^h with x3 = t - i pi/6 (omega_C): ", jOK];
chk["J_c of LR7/p3 along X(t): J_p = z kappa_p^h, J_1C = z kappa_C^h, J_omega = -x3 kappa_C^h, kappa_c^h = e^{h (L_c t + i pi phase_c)}",
  allTrue[jOK]];
(* symbolic identity: V_b = sum_c M_bc J_c + kappa_C^h (c+ rho_+ + c- rho_-), K_C+ = x3 - 2H + rho_+, K_C- = x3 + 2 pi i - 2H + rho_- *)
zS = 2/hsym;
Vsym[row_] := Sum[row[[k]] Gsym[colsP[[k]]] kapS[colsP[[k]]], {k, 6}] +
   kapC (row[[7]] (x3s - 2 HH + rhoP) + row[[8]] (x3s + 2 Pi I - 2 HH + rhoM));
MJsym[row_, withR_: True] := Sum[(row[[k]] Gsym[colsP[[k]]]/zS) (zS kapS[colsP[[k]]]), {k, 6}] +
   ((2 row[[9]] HH + If[withR, Pi row[[10]], 0])/zS) (zS kapC) + row[[9]] (-x3s kapC);
rJsym[row_] := kapC (row[[7]] rhoP + row[[8]] rhoM);
okMJ = Table[Expand[Vsym[bookRows[b]] - MJsym[bookRows[b]] - rJsym[bookRows[b]]] === 0, {b, labels}];
chk["V_b = sum_c M_bc J_c + r^J_b exactly for the 8 rows (M_bp = C_bp G_p/z, M_b1C = (2 W_b H_{-1-h} + pi R_b)/z, M_b,omega = W_b; " <>
   "r^J_b = kappa_C^h (c+_b rho_+ + c-_b rho_-))", allTrue[okMJ]];
ctrl["without the term pi R_b of M_b,1C the identity fails (row 4, the only start at C-)",
  ! allTrue[Table[Expand[Vsym[bookRows[b]] - MJsym[bookRows[b], False] - rJsym[bookRows[b]]] === 0, {b, labels}]]];
kcp0 = ci["C"]["KCpTerm"] /. Global`kk -> 0;
chk["E7 plateau (LR7/a2 7): the k = 0 term of the series of K_C+ is x3 - 2 H_{-1-h}, so rho_+ = sum_{k >= 1} (terms) = O(Q3)",
  FullSimplify[kcp0 - (Global`x3 - 2 HarmonicNumber[-1 - Global`hh])] === 0];
chk["E7 plateau: K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q3) with 2F1 = 1 + O(Q3), so rho_- = rho_+ + 2 pi i (2F1 - 1) = O(Q3); a2's leading terms",
  SeriesCoefficient[ci["C"]["F"], {Global`Q3, 0, 0}] === 1 && Simplify[ci["C"]["leading"]["KCm"] - ci["C"]["leading"]["KCp"] - 2 Pi I] === 0 &&
   Simplify[ci["C"]["leading"]["KCp"] - (Global`x3 - 2 HarmonicNumber[-1 - Global`hh])] === 0];

(* ============================================================================================================================== *)
section["E1. STEP 4: EVERY CROSSING IS THE COMMON END OF TWO CONSECUTIVE PIECES IN ADJACENT REGIONS, WITH THE SAME ROOT AND POINT"];
crossInfo[b_, cx_] := Module[{pcs = strs[b]["pieces"], c = cx["index"], jl = cx["lineIndex"], pex, pen, plow, pup, endLow, endUp,
    dirv = cx["dir"]},
   pex = SelectFirst[pcs, #["exit"] === c &]; pen = SelectFirst[pcs, #["entry"] === c &];
   {plow, pup} = If[dirv == 1, {pex, pen}, {pen, pex}];
   endLow = If[dirv == 1, Last[plow["segments"]], First[plow["segments"]]];
   endUp = If[dirv == 1, First[pup["segments"]], Last[pup["segments"]]];
   <|"b" -> b, "c" -> c, "line" -> jl, "dir" -> dirv, "root" -> cx["root"], "Y" -> cx["Y"], "slope" -> cx["slope"],
    "plow" -> plow["index"], "pup" -> pup["index"], "rlow" -> plow["region"], "rup" -> pup["region"],
    "okRegions" -> (plow["region"] == jl && pup["region"] == jl + 1 && cx["lower"] == jl && cx["upper"] == jl + 1 && lineOf[jl] === cx["line"]),
    "okConsec" -> (pex["index"] == c && pen["index"] == c + 1),
    "okRoot" -> (pex["rootOut"] === cx["root"] && pen["rootIn"] === cx["root"]),
    "okPointUp" -> (MemberQ[{"run", "startRun", "bandRun"}, endUp["kind"]] && endUp["Y"] === cx["Y"] &&
        If[dirv == 1, endUp["from"] === lineOf[jl], endUp["to"] === lineOf[jl]]),
    "okPointLow" -> Which[endLow["kind"] === "vert", endLow["line"] === lineOf[jl] && If[dirv == 1, endLow["Y2"], endLow["Y1"]] === cx["Y"],
       MemberQ[{"run", "startRun", "bandRun"}, endLow["kind"]], endLow["Y"] === cx["Y"] &&
        If[dirv == 1, endLow["to"] === lineOf[jl], endLow["from"] === lineOf[jl]], True, False]|>];
crs = Flatten[Table[crossInfo[b, cx], {b, labels}, {cx, strs[b]["crossings"]}], 1];
Print["  crossings: ", Length[crs], "  per line: ", Counts[crs[[All, "line"]]]];
chk["372 crossings: each joins the pieces j and j + 1 of its string, lying in the regions below and above its line, in the direction eps",
  Length[crs] == 372 && allTrue[crs[[All, "okRegions"]]] && allTrue[crs[[All, "okConsec"]]]];
chk["at every crossing the two pieces carry the same root (exit root of the one = entry root of the other = the crossing root)",
  allTrue[crs[[All, "okRoot"]]]];
chk["at every crossing the two pieces end at the same point (same line, same height): the extension rays are the two halves of " <>
   "the horizontal line through ell_sigma", allTrue[crs[[All, "okPointUp"]]] && allTrue[crs[[All, "okPointLow"]]]];
chk["per line: 60, 59, 58, 61, 52, 41, 41 crossings on S0, S1, S2, S3, S4, 113, 116",
  KeySort[Counts[crs[[All, "line"]]]] === <|0 -> 60, 1 -> 59, 2 -> 58, 3 -> 61, 4 -> 52, 5 -> 41, 6 -> 41|>];

section["E2. STEP 4: AT EVERY CROSSING THE TOP SLOPE OF THE LOWER FORM = THE BOTTOM SLOPE OF THE UPPER FORM = THE TROPICAL SLOPE"];
slopeQuad[cr_] := Module[{gm = cr["root"], jl = cr["line"]},
   {formTop[jl, gm], formBottom[jl + 1, gm], TS[gm, (levelBelowLine[jl] + levelAboveLine[jl])/2], cr["slope"]}];
quads = slopeQuad /@ crs;
okQuad = (Equal @@ #) & /@ quads;
Print["  crossing slopes by line (distinct values): ", Table[jl -> Union[Pick[crs[[All, "slope"]], crs[[All, "line"]], jl]], {jl, 0, 6}]];
chk["four-way slope identity at all 372 crossings: top slope of the lower model form (rest included) = bottom slope of the upper " <>
   "model form = tropical slope of <gamma, dX'/d ell> between the two corner levels = the stored s_sigma", allTrue[okQuad]];
bandCr = Select[crs, MemberQ[{5, 6}, #["line"]] &];
chk["the two band lines (82 crossings): s_sigma = slope of the band form (110 < L < 122) = top slope of E5&E6 (at 113) = bottom slope " <>
   "of p6 (at 116); the band half of tau_sigma vanishes", Length[bandCr] == 82 &&
   allTrue[Table[With[{gm = crx["root"]}, If[crx["line"] == 5, formTop[5, gm] == bandSlope[gm] == crx["slope"],
       formBottom[7, gm] == bandSlope[gm] == crx["slope"]]], {crx, bandCr}]]];
bandTrav = Flatten[Table[Module[{pc = pcx, cin, cout},
     If[pc["region"] != 6, Nothing,
      cin = SelectFirst[crs, #["b"] === b && #["c"] === pc["entry"] &]; cout = SelectFirst[crs, #["b"] === b && #["c"] === pc["exit"] &];
      {cin["root"] === cout["root"], cin["slope"] == cout["slope"], Sort[{cin["line"], cout["line"]}] === {5, 6}}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 1];
chk["both crossings of every band traversal (41) carry the same root and the same slope", Length[bandTrav] == 41 && allTrue[bandTrav]];
ctrl["a stored crossing slope altered by 1/12 (T[1] crossing 6 on 113) is detected",
  crs[[6]]["b"] === "1" && crs[[6]]["c"] == 6 && ! (Equal @@ ReplacePart[slopeQuad[crs[[6]]], 4 -> crs[[6]]["slope"] + 1/12])];
ctrl["the slope of the wrong end (the top slope of the upper form in place of its bottom slope) fails at some crossing",
  ! allTrue[Table[formTop[crx["line"], crx["root"]] == formTop[crx["line"] + 1, crx["root"]], {crx, Select[crs, #["line"] < 6 &]}]]];
ctrl["the tropical slope taken one annulus too high fails at some crossing",
  ! allTrue[Table[TS[crx["root"], (levelBelowLine[crx["line"]] + levelAboveLine[crx["line"]])/2] ==
      TS[crx["root"], If[crx["line"] >= 5, 125, annulusMids[[crx["line"] + 2]]]], {crx, crs}]]];

section["E3. STEP 4: ABSOLUTE CONVERGENCE OF tau_sigma (Puiseux orders and the ranges of Lemma TAILS)"];
rTopOf[jl_] := If[jl == 6, Infinity, cPuiseux[regionCorner[jl]][[2]]];        (* the lower form's top order; band: pure slope *)
rBotOf[jl_] := If[jl == 5, Infinity, cPuiseux[regionCorner[jl + 1]][[1]]];    (* the upper form's bottom order; band: pure slope *)
ordTab = Table[{jl, rTopOf[jl], rBotOf[jl]}, {jl, 0, 6}];
Print["  per line {line, r_top of the lower form, r_bot of the upper form}: ", ordTab];
minTop = Min[rTopOf /@ crs[[All, "line"]]]; minBot = Min[rBotOf /@ crs[[All, "line"]]];
Print["  over the 372 crossings: tau_sigma converges absolutely for -", minBot, " < Re h < ", minTop];
chk["every tau_sigma converges absolutely on -1/3 < Re h < 1/3 (bottom order 1/3 only from p6 at 116; top order 1/3 from p1 at S3 " <>
   "and E5&E6 at 113), which contains the splitting strip -1/3 < Re h < 0", minBot == 1/3 && minTop == 1/3 &&
   Union[Select[crs, rBotOf[#["line"]] == 1/3 &][[All, "line"]]] === {6} && Union[Select[crs, rTopOf[#["line"]] == 1/3 &][[All, "line"]]] === {3, 5}];
chk["Lemma TAILS (w5-rest tails.m): splitting strip {-1/3, 0}", tailsDat["splittingStrip"] === {-1/3, 0}];
(* the ranges of the density bounds of Lemma TAILS on the extension rays, every S in W* and t >= 8: |lambda| at the split end is
   e^{(S - L_p) t}, monotone in t away from the range boundary, so t = 8 at the window end nearest L_p is the worst case *)
rangeOK = {
   "C top at S0: |lambda_C| >= e^2 >= 4" -> (8 (Wstar["S0"][[1]] - 102) == 2 && expLow[2, 2] >= 4),
   "A1 tops (E2&E1 at S1, E4&E5 at S2, p7 at S4): |lambda| > 1 > 1/4 since S > L_p (windows open below)" -> (Wstar["S1"][[1]] >= 103 &&
      Wstar["S2"][[1]] >= 104 && Wstar["S4"][[1]] >= 107),
   "A2 top p1 at S3: |lambda| > 1 > 4/27 (WIDE top range)" -> (Wstar["S3"][[1]] >= 105),
   "A2 top E5&E6 at 113: |lambda| = e^{3t} > 1" -> (113 - 110 > 0),
   "A1 bottom E2&E1 at S0: e^{-10/3} < 1/4" -> (8 (Wstar["S0"][[2]] - 103) == -10/3 && expLow[10/3, 1] > 4),
   "A1 bottom E4&E5 at S1: e^{-5/2} < 1/4" -> (8 (Wstar["S1"][[2]] - 104) == -5/2 && expLow[5/2, 2] > 4),
   "A1 bottom p7 at S3: e^{-2} < 1/4" -> (8 (Wstar["S3"][[2]] - 107) == -2 && expLow[2, 2] > 4),
   "A2 bottom p1 at S2: e^{-2} <= 7/50 (WIDE2)" -> (8 (Wstar["S2"][[2]] - 105) == -2 && expLow[2, 6] >= 50/7),
   "A2 bottom E5&E6 at S4: e^{-2} <= 7/50 (WIDE2)" -> (8 (Wstar["S4"][[2]] - 110) == -2 && expLow[2, 6] >= 50/7),
   "A3 bottom p6 at 116: e^{-48} <= 1/64" -> (8 (116 - 122) == -48 && expLow[48, 2] >= 64)};
Do[Print["    ", r[[1]], ": ", r[[2]]], {r, rangeOK}];
chk["on every extension ray the model parameter stays in the range of the density bound of Lemma TAILS (all S in W*, all t >= 8)",
  allTrue[Values[rangeOK]]];
ctrl["with the A2 bottom range |lambda| <= 1/8 (instead of WIDE2) the p1 bottom ray at S2 = 105 - 1/4 is not covered (e^2 < 8, " <>
   "so e^{-2} > 1/8)", expUp[2, 10] < 8];

section["E4. STEP 4: THE TELESCOPING IDENTITY Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b (symbolic, every row)"];
(* For each piece P and each of its ends at a crossing c on the line jl:  top end (jl = region of P): extension ray [ell_c, +oo);
   bottom end (jl = region of P - 1): ray (-oo, ell_c].  With TT, TB the tails of the piece's model form (relative to its own end
   slope), FP int_{ell_c}^{oo} e^{h ell} d ell = -ex/h and FP int_{-oo}^{ell_c} e^{h ell} d ell = ex/h (ex = e^{h ell_c}):
     top exit +(TT - sTop ex/h);  top entry -(TT - sTop ex/h);  bottom entry +(TB + sBot ex/h);  bottom exit -(TB + sBot ex/h).
   N_P = V_P - (entry ray + exit ray), int_P = E_P + N_P, T_b = sum_P int_P; tau_c = TT[lower piece] + TB[upper piece]. *)
rayTerm[b_, pc_, c_, role_, slopeShift_] := Module[{crx = SelectFirst[crs, #["b"] === b && #["c"] === c &], rg = pc["region"], side, gm},
   gm = crx["root"];
   side = Which[crx["line"] == rg, "top", crx["line"] == rg - 1, "bot", True, "INCONSISTENT"];
   Switch[{side, role},
    {"top", "exit"}, TT[b, pc["index"], c] - formTop[rg, gm] ex[b, c]/hsym,
    {"top", "entry"}, -(TT[b, pc["index"], c] - formTop[rg, gm] ex[b, c]/hsym),
    {"bot", "entry"}, TB[b, pc["index"], c] + (formBottom[rg, gm] + slopeShift) ex[b, c]/hsym,
    {"bot", "exit"}, -(TB[b, pc["index"], c] + (formBottom[rg, gm] + slopeShift) ex[b, c]/hsym),
    _, Indeterminate]];
raysOf[b_, pc_, shiftAt_] := (If[IntegerQ[pc["entry"]], rayTerm[b, pc, pc["entry"], "entry", If[shiftAt === pc["entry"], 1/12, 0]], 0] +
    If[IntegerQ[pc["exit"]], rayTerm[b, pc, pc["exit"], "exit", If[shiftAt === pc["exit"], 1/12, 0]], 0]);
tauOf[b_, crx_] := TT[b, crx["plow"], crx["c"]] + TB[b, crx["pup"], crx["c"]];
unitSym[b_, pc_] := Which[pc["region"] == 6, 0, pc["region"] == 0,
   If[pc["kind"] === "startC" && evOf[b, pc["events"][[1]]]["cornerRaw"] === "C-", kapC (x3s + 2 Pi I - 2 HH + rhoM), kapC (x3s - 2 HH + rhoP)],
   True, Gsym[regionCorner[pc["region"]]] kapS[regionCorner[pc["region"]]]];
telescope[b_, dropC_: None, flipC_: None, shiftC_: None] := Module[{pcs = strs[b]["pieces"], crb = Select[crs, #["b"] === b &], Tb, Rem, rhs},
   Tb = Total[(EP[b, #["index"]] + VPof[b, #] unitSym[b, #] - raysOf[b, #, shiftC]) & /@ pcs];
   Rem = Tb - MJsym[bookRows[b]];
   rhs = Total[EP[b, #["index"]] & /@ pcs] -
     Total[(If[#["c"] === flipC, -1, 1] #["dir"] tauOf[b, #]) & /@ Select[crb, #["c"] =!= dropC &]] + rJsym[bookRows[b]];
   Expand[Rem - rhs]];
resid = AssociationMap[telescope, labels];
Print["  residuals Rem_b - (sum E_P - sum eps tau + r^J_b): ", Values[resid]];
chk["for every row b the identity Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b holds symbolically (Steps 2-4 chained: " <>
   "pieces, rays, crossings, slopes, V_b = M J + r^J)", allTrue[(# === 0) & /@ Values[resid]]];
ctrl["a missing crossing (T[1] crossing 6, on 113, left out of the sum over sigma) breaks the identity", telescope["1", 6] =!= 0];
ctrl["one crossing with the wrong sign eps (T[2'] crossing 20) breaks the identity", telescope["2'", None, 20] =!= 0];
ctrl["a wrong slope at one crossing (the bottom slope of the upper form at T[4] crossing 30 shifted by 1/12) breaks the identity",
  Module[{r0 = telescope["4", None, None, 30]}, Print["    residual: ", r0]; r0 =!= 0]];
ctrl["a wrong event value (T[3] piece 7 + q^2) breaks the identity",
  Block[{VPof = Function[{bx, pc}, Total[(rec[bx][[#]]["value"]) & /@ pc["events"]] + If[bx === "3" && pc["index"] == 7, qS^2, 0]]},
   telescope["3"] =!= 0]];

section["E5. STEP 4: NO UNPAIRED BOUNDARY TERM"];
chk["the first piece of every string is its start piece (model path from the model critical value), the last piece its final pass to " <>
   "Re ell = +oo (no extension ray), all other piece ends are crossings",
  allTrue[Table[{MemberQ[{"startC", "startOut", "startIn"}, strs[b]["pieces"][[1]]["kind"]], strs[b]["pieces"][[-1]]["kind"] === "final pass",
     Count[Flatten[{#["entry"], #["exit"]} & /@ strs[b]["pieces"]], "start"] == 1,
     Count[Flatten[{#["entry"], #["exit"]} & /@ strs[b]["pieces"]], "infinity"] == 1}, {b, labels}]]];
chk["the 8 starts are at the corners C+ (1), p6 (1'), p1 (2), E5&E6 (2'), p7 (2''), E2&E1 (3), E4&E5 (3'), C- (4): the true critical " <>
   "value of an arm corner corresponds exactly to lambda*_p (LR7D4 Lemma D3 (a)); at C the critical-point shift is part of E_P",
  (#[[2]]["cornerRaw"] & /@ startEvs) === {"C+", "p6", "p1", "E5&E6", "p7", "E2&E1", "E4&E5", "C-"}];

(* ============================================================================================================================== *)
section["F. DATA FILE"];
crossOut = Table[<|"string" -> crx["b"], "crossing" -> crx["c"], "line" -> lineOf[crx["line"]], "eps" -> crx["dir"], "root" -> crx["root"],
    "Y" -> crx["Y"], "sSigma" -> crx["slope"], "lowerPiece" -> crx["plow"], "upperPiece" -> crx["pup"], "regions" -> {crx["rlow"], crx["rup"]},
    "rTopLower" -> rTopOf[crx["line"]], "rBotUpper" -> rBotOf[crx["line"]],
    "tauReducesTo" -> Which[crx["line"] == 5, "E5&E6 top tail alone (the band half vanishes)",
      crx["line"] == 6, "p6 bottom tail alone (the band half vanishes)", True, "top tail of the lower corner + bottom tail of the upper corner"]|>,
   {crx, crs}];
out = <|"note" -> "agent w5-split (E7 workflow 5, stage D part 2, task D4): Steps 2-4 of the exact splitting (E7 lem:E6Isplit).  " <>
     "pieces: V_P (Laurent polynomial in q) in the unit given; crossings: eps, root, s_sigma, the two pieces, the Puiseux orders of the " <>
     "two tails.  Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b on -1/3 < Re h < 0 (REPORT.txt).",
   "inputs" -> Association[Table[f -> expectedSha[f], {f, Keys[expectedSha]}]],
   "pieces" -> Flatten[VPtab, 1], "crossings" -> crossOut,
   "strip" -> <|"tauAbsolutelyConvergent" -> {-minBot, minTop}, "splitting" -> {-1/3, 0}|>,
   "rowsFromPieces" -> AssociationMap[rowFromPieces, labels],
   "residuals" -> resid, "scripts" -> {"split-lib.wl", "split-a.wls"}|>;
If[! argNoWrite, Global`pkgExport[FileNameJoin[{here, "data", "split.m"}], out, "Package"]; Print["  wrote data/split.m"];
  chk["data/split.m re-read equals what was written", Global`pkgGet[FileNameJoin[{here, "data", "split.m"}]] === out]];

summaryExit[];
