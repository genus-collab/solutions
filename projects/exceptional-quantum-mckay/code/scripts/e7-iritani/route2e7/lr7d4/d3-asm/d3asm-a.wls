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
(* d3asm-a.wls -- agent d3-asm (E7 large radius, stage D part 1, workflow 4): THE ASSEMBLY CERTIFICATE (exact).
   Reads the data files of the chart agents d3-node, d3-a12, d3-quart, d3-a3 and of d12, and the corner table of LR7/a1, and checks in
   exact rational arithmetic:
     A1  the corner data: level L_p = 102 + (delta-exponent of the scale M_p = kappa_C/kappa_p) for all six isolated corners, the labels and
         levels stored by the agents, and d12's column levels;
     A2  t_D = 8 everywhere, and the constants that stand for e^{-t_D/2} are >= e^{-4};
     A3  the ranges: usable = pointwise widened range shrunk by 1/(2 t_D) = 1/16 (the Cauchy margin), the t-independent bounds;
     A4  the absolute level intervals of all charts;
     A5  the compatibility of the node chart, the upper root and the corner charts (same branch: the upper node root, base polydisc 1/100);
     A6  the coverage of each arm from the region of C upwards (and the exact uncovered interval of the quartic arm);
     A7  the admissible windows of the split points S_0 .. S_5 and of the handovers;
     A8  d12 against the corner data.
   Every check has a control that must fail.  Inputs are read by absolute path; nothing is written outside the folder of this script. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
e7d4 = StringReplace[ParentDirectory[myDir], "\\" -> "/"] <> "/";
Global`pkgGet[myDir <> "d3asm-lib.wl"];
Print["d3asm-a.wls  ", DateString[], "   (exact assembly certificate; workflow 4)"];
ddE = {1, 1, 1, 2, 3, 4, 5};
tD = 8; cm = 1/(2 tD);   (* the Cauchy margin: a disc of radius 1/2 in log lambda moves the offset by <= 1/(2t) <= 1/16 *)

(* ======================================================================================================== *)
section["A0  inputs (read only) and their SHA-256"];
files = <|"C" -> "d3-node/data/local-C.m", "base" -> "d3-node/data/local-base.m", "E2E1" -> "d3-a12/data/local-E2E1.m",
   "p1" -> "d3-a12/data/local-p1.m", "p7" -> "d3-a12/data/local-p7.m", "p6" -> "d3-a3/data/local-p6.m",
   "E4E5" -> "d3-quart/data/local-E4E5.m", "E5E6" -> "d3-quart/data/local-E5E6.m", "d12" -> "d12/data/d12.m"|>;
cornerFile = lr7Dir <> "/a1/e7-corners.m";
dat = Association[KeyValueMap[#1 -> Global`pkgGet[e7d4 <> #2] &, files]];
Do[Print["  ", StringPadRight[k, 5], " ", files[k], "   sha256 ", sha[e7d4 <> files[k]]], {k, Keys[files]}];
Print["  table ", cornerFile, "   sha256 ", sha[cornerFile]];
cornersE7 = Global`pkgGet[cornerFile]["corners"];
chk["A0: all nine data files and the corner table load as Associations", AllTrue[Append[Values[dat], cornersE7], AssociationQ]];

(* ======================================================================================================== *)
section["A1  the corner data (LR7/a1 corner table): levels, scales, labels"];
dExp[mono_] := Total[Table[Exponent[mono, Qv[k]] ddE[[k]], {k, 7}]];   (* |monomial in Q| = delta^dExp along the path *)
isoCorners = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
fileOf = <|"E2&E1" -> "E2E1", "p1" -> "p1", "p7" -> "p7", "E4&E5" -> "E4E5", "E5&E6" -> "E5E6", "p6" -> "p6"|>;
Lp = Association[(# -> cornersE7[#]["level"]) & /@ isoCorners];
Mp = Association[(# -> Together[1/cornersE7[#]["kappaOverKappaC"]]) & /@ isoCorners];
Do[Print["  ", StringPadRight[nm, 6], " label ", StringPadRight[cornersE7[nm]["label"], 4], " model ", cornersE7[nm]["model"], "  level ", Lp[nm],
   "  M_p = kappa_C/kappa_p = ", InputForm[Mp[nm]], "  |M_p| = delta^", dExp[Mp[nm]]], {nm, isoCorners}];
chk["A1: for every isolated corner, M_p is a monomial in the Q_k and L_p = 102 + (its delta-exponent) (levels 103, 105, 104, 110, 122, 107)",
  AllTrue[isoCorners, (Lp[#] == 102 + dExp[Mp[#]] && FreeQ[Mp[#], Plus]) &] && (Lp /@ isoCorners) === {103, 105, 104, 110, 122, 107}];
chk["A1: the node corners C+ and C- have level 102 and kappa_C/kappa_p = 1", cornersE7["C+"]["level"] == 102 && cornersE7["C-"]["level"] == 102 &&
   cornersE7["C+"]["kappaOverKappaC"] == 1 && cornersE7["C-"]["kappaOverKappaC"] == 1];
chk["A1: the scales used by the agents are those of the table: E2&E1 Q2, p1 Q1^2 Q2, p7 Q7 (d3-a12), E4&E5 Q4, E5&E6 Q4 Q5^2 (d3-quart), p6 Q4 Q5^2 Q6^3 (d3-a3)",
  Mp["E2&E1"] === Qv[2] && Mp["p1"] === Qv[1]^2 Qv[2] && Mp["p7"] === Qv[7] && Mp["E4&E5"] === Qv[4] && Mp["E5&E6"] === Qv[4] Qv[5]^2 &&
   Mp["p6"] === Qv[4] Qv[5]^2 Qv[6]^3];
chk["A1: the stored scale of d3-quart's E5&E6 file reads 'Q4 Q5^2 lambda_C' and its offset 'L - 110'",
  StringContainsQ[dat["E5E6"]["symbols"], "Q4 Q5^2 lambda_C"] && StringContainsQ[dat["E5E6"]["symbols"], "L - 110"]];
chk["A1: the levels and labels stored in the corner files agree with the table (E2&E1 3/103, p1 2/105, p7 2''/107, E4&E5 3'/104, E5&E6 2'/110; p6 1', offsets o = L - 122)",
  AllTrue[{"E2&E1", "p1", "p7", "E4&E5", "E5&E6"}, (dat[fileOf[#]]["level"] == Lp[#] && dat[fileOf[#]]["label"] === cornersE7[#]["label"]) &] &&
   dat["p6"]["label"] === cornersE7["p6"]["label"] && StringContainsQ[dat["p6"]["range"]["meaning"], "o = L - 122"]];
chk["A1: the node chart's offsets are s = L - 102 (|lambda_C| = e^{s t})", StringContainsQ[dat["C"]["range"]["offsetNote"], "s = L - 102"]];
ctrl["A1: a wrong scale (Q4 Q5 for E5&E6) gives the level 106, not 110", 102 + dExp[Qv[4] Qv[5]] != Lp["E5&E6"]];

(* ======================================================================================================== *)
section["A2  t_D and the constants standing for e^{-t_D/2} = e^{-4}"];
chk["A2: tD = 8 in all eight chart files", AllTrue[{"C", "base", "E2E1", "p1", "p7", "p6", "E4E5", "E5E6"}, dat[#]["tD"] == 8 &]];
e4lo = expEncl[4][[1]]; e4hi = expEncl[4][[2]];
chk["A2: the enclosure of e^4 is tight (width < 1e-30) and brackets 54.598150033", e4hi - e4lo < 10^-30 && e4lo < 54598150034/10^9 && e4hi > 54598150033/10^9];
ebs = {dat["C"]["eB"], dat["base"]["eB"], dat["p6"]["epD"], 1832/10^5};
Print["  the constants (node, base, p6, and d3-a12/d3-quart's 1832/10^5): ", N[ebs, 8]];
chk["A2: each constant eB is >= e^{-4} (1/eB <= a lower bound of e^4), so majorants non-decreasing in e^{-t/2} evaluated at eB bound all t >= 8",
  AllTrue[ebs, (1/# <= e4lo) &]];
ctrl["A2: 1830/10^5 is NOT >= e^{-4} (10^5/1830 exceeds an upper bound of e^4)", 10^5/1830 > e4hi];

(* ======================================================================================================== *)
section["A3  the ranges, the Cauchy margin 1/(2 t_D) = 1/16, the t-independent bounds"];
shrink[{a_, b_}, m_] := {If[a === -Infinity, a, a + m], If[b === Infinity, b, b - m]};
Do[Print["  ", k, ": usable ", dat[k]["range"], "  pointwise (widened) ", dat[k]["rangeWidened"]], {k, {"E2E1", "p1", "p7", "E4E5", "E5E6"}}];
Print["  E4E5 Tier S: usable ", dat["E4E5"]["rangeS"], "  widened ", dat["E4E5"]["rangeSWidened"], ";  E5E6 Tier S: usable ", dat["E5E6"]["rangeS"],
  "  widened ", dat["E5E6"]["rangeSWidened"]];
Print["  p6: ", KeyDrop[dat["p6"]["range"], "meaning"], ";  node: offsetMax ", dat["C"]["range"]["offsetMax"], ", Cauchy ", dat["C"]["range"]["offsetMaxCauchy"],
  ", wide ", dat["C"]["wide"]["offsetMax"], " / ", dat["C"]["wide"]["offsetMaxCauchy"]];
okW = AllTrue[{"E2E1", "p1", "p7", "E4E5", "E5E6"}, shrink[dat[#]["rangeWidened"], cm] == dat[#]["range"] &] &&
   AllTrue[{"E4E5", "E5E6"}, shrink[dat[#]["rangeSWidened"], cm] == dat[#]["rangeS"] &] &&
   dat["p6"]["range"]["cauchy"] == dat["p6"]["range"]["pointwise"] + {cm, 0} &&
   dat["C"]["range"]["offsetMaxCauchy"] == dat["C"]["range"]["offsetMax"] - cm && dat["C"]["wide"]["offsetMaxCauchy"] == dat["C"]["wide"]["offsetMax"] - cm;
chk["A3: every usable range is its pointwise range shrunk by exactly 1/16 at each finite end (all eight charts and tiers)", okW];
ctrl["A3: with a margin of 1/32 instead of 1/16 the ranges do not match", ! (shrink[dat["E2E1"]["rangeWidened"], 1/32] == dat["E2E1"]["range"])];
chk["A3: the stored level intervals of d3-a12 equal L_p + usable range", AllTrue[{"E2E1", "p1", "p7"}, dat[#]["levels"] == dat[#]["level"] + dat[#]["range"] &]];
chk["A3: the cubic/quadratic charts: certified max Theta <= 1/3 and max ThetaC (Cauchy majorant) <= 1/3 (E2&E1 0.315103, p1 0.209650, p7 0.288281)",
  AllTrue[{"E2E1", "p1", "p7"}, dat[#]["thetaBoundCertifiedMax"] <= 1/3 && dat[#]["ThetaCMax"] <= 1/3 &]];
chk["A3: p6: thetaBound = 3409091/12500000 <= 1/3 and the Phi bound <= 1/4", dat["p6"]["thetaBound"] <= 1/3 && dat["p6"]["phiBound"] <= 1/4];
chk["A3: the quartic charts, Tier S: Theta <= 1/3 (E4&E5 " <> fmt[dat["E4E5"]["thetaBoundS"]] <> ", E5&E6 " <> fmt[dat["E5E6"]["thetaBoundS"]] <>
   "); Tier X: finite (E4&E5 " <> fmt[dat["E4E5"]["thetaBound"]] <> ", E5&E6 " <> fmt[dat["E5E6"]["thetaBound"]] <> ")",
  dat["E4E5"]["thetaBoundS"] <= 1/3 && dat["E5E6"]["thetaBoundS"] <= 1/3 && dat["E4E5"]["thetaBound"] < 2 && dat["E5E6"]["thetaBound"] < 1];
chk["A3: the node chart: LBarSup = " <> fmt[dat["C"]["thetaBound"]["LBarSup"]] <> " <= 1/3 and DeltaBar <= KDelta e^{-3t/2}, KDelta = " <> fmt[dat["C"]["thetaBound"]["KDelta"]],
  dat["C"]["thetaBound"]["LBarSup"] <= 1/3 && dat["C"]["thetaBound"]["KDelta"] < 5];
chk["A3: Cauchy radius 1/2 in all corner files (log lambda), and 1/2 in log w3 at the node",
  AllTrue[{"E2E1", "p1", "p7", "p6", "E4E5", "E5E6"}, dat[#]["cauchyRadius"] == 1/2 &] && StringContainsQ[ToString[dat["C"]["cauchyRadius"]], "1/2"]];

(* ======================================================================================================== *)
section["A4  absolute level intervals L = L_p + offset (usable = with the Cauchy bounds; pointwise = |theta| <= Theta only)"];
lev[nm_, r_] := Lp[nm] + r;
iv = <|
   "node" -> {-Infinity, 102 + dat["C"]["range"]["offsetMaxCauchy"]}, "nodePt" -> {-Infinity, 102 + dat["C"]["range"]["offsetMax"]},
   "nodeWide" -> {-Infinity, 102 + dat["C"]["wide"]["offsetMaxCauchy"]},
   "upperRoot" -> {102 + dat["base"]["upperRoot"]["offsetFrom"], Infinity}, "upperRootDer" -> {102 + dat["base"]["upperRoot"]["offsetFromDerivative"], Infinity},
   "E2E1" -> lev["E2&E1", dat["E2E1"]["range"]], "E2E1Pt" -> lev["E2&E1", dat["E2E1"]["rangeWidened"]],
   "p1" -> lev["p1", dat["p1"]["range"]], "p1Pt" -> lev["p1", dat["p1"]["rangeWidened"]],
   "p7" -> lev["p7", dat["p7"]["range"]], "p7Pt" -> lev["p7", dat["p7"]["rangeWidened"]],
   "E4E5S" -> lev["E4&E5", dat["E4E5"]["rangeS"]], "E4E5X" -> lev["E4&E5", dat["E4E5"]["range"]],
   "E4E5XPt" -> lev["E4&E5", dat["E4E5"]["rangeWidened"]],
   "E5E6S" -> lev["E5&E6", dat["E5E6"]["rangeS"]], "E5E6X" -> lev["E5&E6", dat["E5E6"]["range"]],
   "E5E6XPt" -> lev["E5&E6", dat["E5E6"]["rangeWidened"]],
   "p6" -> lev["p6", dat["p6"]["range"]["cauchy"]], "p6Pt" -> lev["p6", dat["p6"]["range"]["pointwise"]]|>;
Do[Print["  ", StringPadRight[k, 13], " [", fmtQ[iv[k][[1]]], ", ", fmtQ[iv[k][[2]]], "]"], {k, Keys[iv]}];
chk["A4: the usable level intervals are: node (-oo, 102 + 7/12], E2&E1 [409/4, 1659/16], p1 [6599/64, oo), p7 [409/4, oo), E4&E5 S [6549/64, 6827/64], X [3269/32, 3419/32], E5&E6 S [3333/32, 3633/32], X [6665/64, 7277/64], p6 [1825/16, oo)",
  iv["node"][[2]] == 102 + 7/12 && iv["E2E1"] == {409/4, 1659/16} && iv["p1"] == {6599/64, Infinity} && iv["p7"] == {409/4, Infinity} &&
   iv["E4E5S"] == {6549/64, 6827/64} && iv["E4E5X"] == {3269/32, 3419/32} && iv["E5E6S"] == {3333/32, 3633/32} && iv["E5E6X"] == {6665/64, 7277/64} &&
   iv["p6"] == {1825/16, Infinity}];

(* ======================================================================================================== *)
section["A5  compatibility: the node chart, the upper root and the corner charts describe one sheet (upper node root, base polydisc 1/100)"];
ovNodeUR = {Max[iv["node"][[1]], iv["upperRoot"][[1]]], Min[iv["node"][[2]], iv["upperRoot"][[2]]]};
ovNodeURD = {Max[iv["node"][[1]], iv["upperRootDer"][[1]]], Min[iv["node"][[2]], iv["upperRootDer"][[2]]]};
Print["  node chart (usable) and upper root overlap on levels [", fmtQ[ovNodeUR[[1]]], ", ", fmtQ[ovNodeUR[[2]]], "]; with the derivative bound N2(c) on [",
  fmtQ[ovNodeURD[[1]]], ", ", fmtQ[ovNodeURD[[2]]], "]"];
chk["A5: the node chart (Cauchy margin) and the upper-root statement overlap: [102 + 3/32, 102 + 7/12], and [102 + 17/96, 102 + 7/12] with the derivative bound",
  ovNodeUR == {102 + 3/32, 102 + 7/12} && ovNodeURD == {102 + 17/96, 102 + 7/12} && ovNodeURD[[1]] < ovNodeURD[[2]]];
ptLows = <|"E2E1" -> iv["E2E1Pt"][[1]], "p1" -> iv["p1Pt"][[1]], "p7" -> iv["p7Pt"][[1]], "E4E5X" -> iv["E4E5XPt"][[1]],
   "E4E5S" -> lev["E4&E5", dat["E4E5"]["rangeSWidened"]][[1]], "E5E6X" -> iv["E5E6XPt"][[1]], "E5E6S" -> lev["E5&E6", dat["E5E6"]["rangeSWidened"]][[1]], "p6" -> iv["p6Pt"][[1]]|>;
chk["A5: every corner chart's pointwise range lies at levels >= 102 + 3/32 (|lambda_C| >= 2 for all t >= 8), where N2(b) gives exactly one chart root (the upper root): its node root is that one",
  AllTrue[Values[ptLows], # >= 102 + dat["base"]["upperRoot"]["offsetFrom"] &]];
Print["  lowest pointwise levels: ", N[ptLows, 8], "  (E4&E5 Tier X reaches 102 + 3/32 exactly)"];
Print["  NOTE: the threshold-form ends of E4&E5 (lower) reach |lambda_C| >= e^{-1/2}/K (pointwise, K <= 1/3, i.e. |lambda_C| >= 1.82): below 2; there d3-quart's own",
  " contraction on D = {|w3 + lambda_C| <= 1001/1000} identifies its root; the usable parts (|lambda_C| >= 1/K >= 3) lie above 2."];
nuOf = dat["base"]["upperRoot"]["nuOf"];
nuSub = Together[(nuOf - 1) /. LL -> 1001/1000 + 1/ii];
nuNum = Expand[Numerator[nuSub]]; nuDen = Expand[Denominator[nuSub]];
nuMonoOK = PolynomialQ[nuNum, {ep, ii}] && AllTrue[CoefficientRules[nuNum, {ep, ii}][[All, 2]], # >= 0 &] &&
   PolynomialQ[nuDen, {ep, ii}] && Length[CoefficientRules[nuDen, {ep, ii}]] == 1 && AllTrue[CoefficientRules[nuDen, {ep, ii}][[All, 2]], # > 0 &];
chk["A5: the node's upper-root bound nu(|lambda_C|) - 1 is a non-negative combination of ep^a (|lambda_C| - 1001/1000)^-k: non-increasing in |lambda_C|, non-decreasing in ep",
  nuMonoOK];
nu2 = nuOf /. {ep -> dat["base"]["eB"], LL -> 2};
Print["  nu(2) at eB = ", N[nu2, 12]];
chk["A5: nu(2) <= 1001/1000: for |lambda_C| >= 2 and all t >= 8 the upper root lies in D = {|w3 + lambda_C| <= 1001/1000}, the branch of d3-quart (nuBar) and d3-a3 (KT); d3-a12 uses the same root (its D-uniqueness)",
  nu2 <= 1001/1000 && dat["E4E5"]["parameters"]["nuBar"] == 1001/1000 && dat["E5E6"]["parameters"]["nuBar"] == 1001/1000 && dat["p6"]["base"]["KT"] == 1001/1000];
ctrl["A5: nu(2) <= 1.0006 is false (the node bound is 1.000682)", ! (nu2 <= 10006/10000)];
chk["A5: the base polydisc radius is 1/100 for d3-node (rho), d3-quart (rho) and d3-a12 (its validity rows 'base self-map ... <= 1/100')",
  dat["base"]["rho"] == 1/100 && dat["E4E5"]["parameters"]["rho"] == 1/100 && dat["E5E6"]["parameters"]["rho"] == 1/100 &&
   ! FreeQ[dat["E2E1"]["validity"], 1/100]];
sdevB = dat["base"]["sdev"];
radP6 = dat["p6"]["base"]["radii"];
Print["  d3-node sdev has ", Length[sdevB], " entries; d3-a3 base radii {K_j, n_j}: ", N[radP6, 6]];
p6inP = If[Length[sdevB] == 6 && Length[radP6] == 6,
   Table[(sdevB[[j]] /. ep -> dat["base"]["eB"]) + radP6[[j, 1]] dat["p6"]["epD"]^radP6[[j, 2]], {j, 6}], {}];
Print["  |sigma_j - 1| + K_j eB^n_j at eB (j = a1, a2, b3, b2, b1, g): ", N[p6inP, 6]];
chk["A5: d3-a3's base polydisc {|base_j - sigma_j| <= K_j ep^n_j} lies inside d3-node's {|a_j - 1| <= 1/100} for all t >= 8 (sdev_j non-decreasing in ep): the same fixed point",
  Length[p6inP] == 6 && AllTrue[p6inP, # <= 1/100 &] && AllTrue[sdevB, (PolynomialQ[#, ep] && AllTrue[CoefficientList[#, ep], NonNegative]) &]];

(* ======================================================================================================== *)
section["A6  coverage of each arm from the region of C upwards (usable ranges, fixed offsets)"];
(* union of closed intervals: the uncovered open intervals inside [from, oo) *)
gaps[ivs_List, from_] := Module[{s = SortBy[ivs, First], cur = from, out = {}},
   Do[If[x[[1]] > cur, AppendTo[out, {cur, x[[1]]}]]; cur = Max[cur, x[[2]]], {x, s}];
   If[cur < Infinity, AppendTo[out, {cur, Infinity}]]; out];
cubicGaps = gaps[{iv["E2E1"], iv["p1"]}, iv["E2E1"][[1]]];
quadGaps = gaps[{iv["p7"]}, iv["p7"][[1]]];
quartGapsS = gaps[{iv["E4E5S"], iv["E5E6S"], iv["p6"]}, iv["E4E5S"][[1]]];
quartGapsX = gaps[{iv["E4E5X"], iv["E5E6X"], iv["p6"]}, iv["E4E5X"][[1]]];
quartGapsPt = gaps[{iv["E4E5XPt"], iv["E5E6XPt"], iv["p6Pt"]}, iv["E4E5XPt"][[1]]];
Print["  cubic arm {2,1}:     E2&E1 u p1 from ", fmtQ[iv["E2E1"][[1]]], ": uncovered ", cubicGaps];
Print["  quadratic arm {7}:   p7 from ", fmtQ[iv["p7"][[1]]], ": uncovered ", quadGaps];
Print["  quartic arm {4,5,6}: Tier S: uncovered ", quartGapsS, " = ", N[quartGapsS, 9]];
Print["                       Tier X: uncovered ", quartGapsX, " = ", N[quartGapsX, 9]];
Print["                       pointwise (widened) X ranges: uncovered ", quartGapsPt, " = ", N[quartGapsPt, 9]];
chk["A6: the cubic arm is covered without gap on [102 + 1/4, oo) (E2&E1 up to 103 + 11/16, p1 from 105 - 121/64 = 103.109375)", cubicGaps === {}];
chk["A6: the quadratic arm is covered on [102 + 1/4, oo) by p7 alone", quadGaps === {}];
chk["A6 (FINDING, not coverage): the quartic arm has exactly ONE uncovered interval, between E5&E6 and p6: (110 + 113/32, 122 - 127/16) = (113.53125, 114.0625) for Tier S, (110 + 237/64, 114.0625) = (113.703125, 114.0625) for Tier X, and (110 + 241/64, 114) = (113.765625, 114) for the pointwise ranges",
  quartGapsS == {{110 + 113/32, 122 - 127/16}} && quartGapsX == {{110 + 237/64, 122 - 127/16}} && quartGapsPt == {{110 + 241/64, 114}}];
ctrl["A6: with a fictitious p6 chart usable from level 113 + 1/2 the quartic arm would be covered (the gap check is not vacuous)",
  gaps[{iv["E4E5S"], iv["E5E6S"], {113 + 1/2, Infinity}}, iv["E4E5S"][[1]]] === {}];
(* the threshold forms of the E5&E6 chart towards p6: {delta^4 |lambda_E5E6| <= K} usable, {<= K e^r} pointwise; X := delta^4 |lambda_E5E6| = e^{(L - 114) t} *)
thrHi = Select[Values[dat["E5E6"]["thresholdEnds"]], #["side"] === "upper" &];
thrTab = {#["K"], #["cauchyRadius"], #["thetaBound"]} & /@ thrHi;
Print["  E5&E6 threshold ends towards p6 {K, Cauchy radius r, Theta bound}: ", N[thrTab, 6]];
kerMax = Max[(#[[1]] expEncl[#[[2]]][[2]]) & /@ thrTab];
chk["A6: every E5&E6 threshold end satisfies K e^r < 1 (exactly, with an upper enclosure of e^r): its pointwise region {X <= K e^r} lies strictly below level 114 for EVERY t >= 8, and the usable one {X <= K} too",
  AllTrue[thrTab, (#[[1]] expEncl[#[[2]]][[2]] < 1) &] && kerMax < 1];
kerArg = First[MaximalBy[thrTab, (#[[1]] expEncl[#[[2]]][[2]]) &]];
Print["  the largest pointwise E5&E6 threshold K e^r <= ", N[kerMax, 8], " (attained by K = ", kerArg[[1]], ", r = ", kerArg[[2]], "), the largest usable K = ", Max[thrTab[[All, 1]]],
  " (r = 1/4);  p6: pointwise from X >= 1 (level 114), usable from X >= e^{t/16} (level 114 + 1/16)"];
Print["  so for every t >= 8 the quartic arm is uncovered on X in (", N[kerMax, 6], ", 1) (pointwise) and X in (1/4, e^{t/16}) (usable), i.e. levels (114 + log(", N[kerMax, 4], ")/t, 114) and (114 - log(4)/t, 114 + 1/16);",
  " at t = 8: (", N[114 + Log[kerMax]/8, 8], ", 114) and (", N[114 - Log[4]/8, 8], ", 114.0625)"];
chk["A6 (FINDING): in the variable X = delta^4 |lambda_E5E6| = delta^-8 |lambda_p6| the uncovered set contains (K e^r, 1) for every certified E5&E6 end, independently of t: the gap does not close as t grows",
  kerMax < 1 && dat["p6"]["range"]["pointwise"][[1]] == -8];

(* ======================================================================================================== *)
section["A7  admissible windows of the split points and of the handovers (constraints on the split set S of workflow 5)"];
(* a window is {lo, hi, loOpen, hiOpen}; it is non-empty iff lo < hi, or lo == hi with both ends closed *)
win[lo_, hi_, lo0_, hi0_] := {lo, hi, lo0, hi0};
nonEmpty[w_] := w[[1]] < w[[2]] || (w[[1]] == w[[2]] && ! w[[3]] && ! w[[4]]);
cap[ws__] := Module[{l = {ws}, lo, hi, loO, hiO},
   lo = Max[l[[All, 1]]]; hi = Min[l[[All, 2]]];
   loO = AnyTrue[Select[l, #[[1]] == lo &], #[[3]] &]; hiO = AnyTrue[Select[l, #[[2]] == hi &], #[[4]] &];
   {lo, hi, loO, hiO}];
showW[nm_, w_] := Print["  ", StringPadRight[nm, 44], If[nonEmpty[w], If[w[[3]], "(", "["] <> fmtQ[w[[1]]] <> ", " <> fmtQ[w[[2]]] <> If[w[[4]], ")", "]"], "EMPTY  (" <> fmtQ[w[[1]]] <> " > " <> fmtQ[w[[2]]] <> ")"]];
closed[{a_, b_}] := {a, b, False, False};
between[a_, b_] := {a, b, True, True};
(* S_0: B_C = (-oo, S_0] in the node chart (usable); above S_0 the base part through N2 (c) (derivative bound); B_E2&E1 = [S_0, S_1] needs the E2&E1 chart
   (corner arm); the quadratic arm needs p7 (or N3 (d) of the node chart); the quartic arm needs E4&E5 (or N3 (d) of the node chart). *)
w0X = cap[between[102, 103], closed[iv["node"]], closed[iv["upperRootDer"]], closed[iv["E2E1"]], closed[iv["p7"]], closed[iv["E4E5X"]]];
w0S = cap[between[102, 103], closed[iv["node"]], closed[iv["upperRootDer"]], closed[iv["E2E1"]], closed[iv["p7"]], closed[iv["E4E5S"]]];
w0wide = cap[between[102, 103], closed[iv["nodeWide"]], closed[iv["upperRootDer"]], closed[iv["E2E1"]], closed[iv["p7"]], closed[iv["E4E5X"]]];
(* S_1: B_E2&E1 = [S_0, S_1] (E2&E1 chart), B_E4&E5 = [S_1, S_2] (E4&E5 chart) *)
w1 = cap[between[103, 104], closed[iv["E2E1"]], closed[iv["E4E5S"]]];
(* S_2: B_E4&E5 up to S_2 (E4&E5), B_p1 from S_2 (p1) *)
w2 = cap[between[104, 105], closed[iv["E4E5S"]], closed[iv["p1"]]];
(* S_3: B_p1 up to S_3 (p1), B_p7 from S_3 (p7) *)
w3 = cap[between[105, 107], closed[iv["p1"]], closed[iv["p7"]]];
(* S_4: B_p7 up to S_4 (p7), B_E5&E6 from S_4 (E5&E6) *)
w4 = cap[between[107, 110], closed[iv["p7"]], closed[iv["E5E6S"]]];
(* S_5: B_E5&E6 up to S_5 (E5&E6), B_p6 from S_5 (p6): the quartic arm is the CORNER arm on both sides *)
w5S = cap[between[110, 122], closed[iv["E5E6S"]], closed[iv["p6"]]];
w5X = cap[between[110, 122], closed[iv["E5E6X"]], closed[iv["p6"]]];
w5Pt = cap[between[110, 122], closed[iv["E5E6XPt"]], closed[iv["p6Pt"]]];
(* handovers *)
hc = cap[closed[iv["E2E1"]], closed[iv["p1"]]];
hq1S = cap[closed[iv["E4E5S"]], closed[iv["E5E6S"]]];
hq1X = cap[closed[iv["E4E5X"]], closed[iv["E5E6X"]]];
showW["S_0 (C | E2&E1), quartic arm via E4&E5 Tier X", w0X];
showW["S_0 (C | E2&E1), quartic arm via E4&E5 Tier S", w0S];
showW["S_0 with the wide node chart (Tier X)", w0wide];
showW["S_1 (E2&E1 | E4&E5)", w1];
showW["S_2 (E4&E5 | p1)", w2];
showW["S_3 (p1 | p7)", w3];
showW["S_4 (p7 | E5&E6)", w4];
showW["S_5 (E5&E6 | p6), Tier S", w5S];
showW["S_5 (E5&E6 | p6), Tier X", w5X];
showW["S_5 (E5&E6 | p6), pointwise only", w5Pt];
showW["cubic handover E2&E1 -> p1", hc];
showW["quartic handover E4&E5 -> E5&E6, Tier S", hq1S];
showW["quartic handover E4&E5 -> E5&E6, Tier X", hq1X];
chk["A7: S_0 window = [102 + 1/4, 102 + 7/12] (quartic arm in E4&E5 Tier X or N3 (d)), = [102 + 21/64, 102 + 7/12] if E4&E5 Tier S is required; [102 + 1/4, 102 + 3/4] with the wide node chart",
  w0X == {102 + 1/4, 102 + 7/12, False, False} && w0S == {102 + 21/64, 102 + 7/12, False, False} && w0wide == {102 + 1/4, 102 + 3/4, False, False}];
chk["A7: S_1 window = (103, 103 + 11/16] (the E2&E1 chart must cover B_E2&E1)", w1 == {103, 103 + 11/16, True, False}];
chk["A7: S_2, S_3, S_4 are unconstrained by the charts: (104, 105), (105, 107), (107, 110)",
  w2 == {104, 105, True, True} && w3 == {105, 107, True, True} && w4 == {107, 110, True, True}];
chk["A7 (FINDING): the S_5 window is EMPTY for Tier S, Tier X and even for the pointwise ranges (E5&E6 ends at 113.53125 / 113.703125 / 113.765625, p6 starts at 114.0625 / 114)",
  ! nonEmpty[w5S] && ! nonEmpty[w5X] && ! nonEmpty[w5Pt]];
chk["A7: the cubic handover window is [105 - 121/64, 103 + 11/16] = [103.109375, 103.6875] (both charts usable), and it contains the E6-type choice 103 + 2/3",
  hc == {105 - 121/64, 103 + 11/16, False, False} && hc[[1]] <= 103 + 2/3 <= hc[[2]]];
chk["A7: the quartic handover E4&E5 -> E5&E6 window is [110 - 187/32, 104 + 171/64] = [104.15625, 106.671875] (Tier S) and [110 - 375/64, 104 + 91/32] (Tier X)",
  hq1S == {110 - 187/32, 104 + 171/64, False, False} && hq1X == {110 - 375/64, 104 + 91/32, False, False}];
ctrl["A7: with the E2&E1 chart ending at 103 - 1/64 the S_1 window would be empty", ! nonEmpty[cap[between[103, 104], closed[{iv["E2E1"][[1]], 103 - 1/64}], closed[iv["E4E5S"]]]]];
ctrl["A7: with the node chart's usable end at 102 + 3/16 the S_0 window would be empty", ! nonEmpty[cap[between[102, 103], closed[{-Infinity, 102 + 3/16}], closed[iv["upperRootDer"]], closed[iv["E2E1"]], closed[iv["p7"]], closed[iv["E4E5X"]]]]];
ctrl["A7: with p1 usable only from 103 + 3/4 the cubic handover window would be empty", ! nonEmpty[cap[closed[iv["E2E1"]], closed[{103 + 3/4, Infinity}]]]];
ctrl["A7: with a fictitious p6 chart usable from 113 + 1/2 the S_5 window would be non-empty", nonEmpty[cap[between[110, 122], closed[iv["E5E6S"]], closed[{113 + 1/2, Infinity}]]]];
(* every other arm covered in every region (only coverage, any chart): for windows chosen as above *)
Print["  other arms in each region (coverage by some usable chart): cubic in B_E4&E5, B_p7, B_E5&E6, B_p6 via E2&E1 u p1 (covers [102.25, oo)); quadratic via p7 (covers [102.25, oo));",
  " quartic in B_E2&E1 via E4&E5 (from 102.15625 X / 102.328125 S, or N3 (d) of the node chart up to 102 + 31/48), in B_p1 and B_p7 via E4&E5 u E5&E6 (covers [102.15625, 113.703125])."];
chk["A7: the quartic arm as another arm in B_p1 u B_p7 (levels in (104, 110)) is covered by E4&E5 u E5&E6 (Tier S: [102.328125, 113.53125])",
  gaps[{iv["E4E5S"], iv["E5E6S"]}, iv["E4E5S"][[1]]] === {{iv["E5E6S"][[2]], Infinity}} && iv["E5E6S"][[2]] > 110];

(* ======================================================================================================== *)
section["A8  d12 (D1-D2) against the corner data"];
colLev = Association[Thread[dat["d12"]["columnOrder"] -> dat["d12"]["levels"]]];
chk["A8: d12's column levels equal the table: E2&E1 103, p1 105, E4&E5 104, E5&E6 110, p6 122, p7 107, 1_C and omega_C 102",
  AllTrue[isoCorners, colLev[#] == Lp[#] &] && colLev["1_C"] == 102 && colLev["omega_C"] == 102];
chk["A8: d12's level gaps to C are the levels minus 102 (1, 3, 2, 8, 20, 5, 0, 0); the largest is 20 (p6)",
  dat["d12"]["levelGapsToC"] == dat["d12"]["levels"] - 102 && Max[dat["d12"]["levelGapsToC"]] == 20];
pjw = dat["d12"]["PJnegativeWindow"];
Print["  P_J n [-6, 0) (d12): ", Short[pjw, 3]];
chk["A8: the largest element of P_J n {Re h < 0} is -1/3, so every strip -a* < Re h < 0 with a* <= 1/3 lies in Omega", ListQ[pjw] && Max[pjw] == -1/3];
ctrl["A8: -1/4 is not in P_J (a strip with a* = 1/3 contains no point of P_J), while -1/3 is", ! MemberQ[pjw, -1/4] && MemberQ[pjw, -1/3]];

(* ======================================================================================================== *)
section["A9  the final logs of the five agents (task item 1): ALL CHECKS PASSED, no FAIL line, 0 failed, all controls detected"];
finalLogs = {"d12/logs/d12-a-5.log", "d12/logs/d12-b-1-n4.log", "d12/logs/d12-c-3.log",
   "d3-node/logs/d3n-a.log", "d3-node/logs/d3n-b-t8.log", "d3-node/logs/d3n-c-t8.log", "d3-node/logs/d3n-c-t10.log", "d3-node/logs/d3n-c-t15.log",
   "d3-node/logs/d3n-c-t20.log",
   "d3-a12/logs/d3-a.log", "d3-a12/logs/d3-b.log", "d3-a12/logs/d3-c-E2E1.log", "d3-a12/logs/d3-c-p1.log", "d3-a12/logs/d3-c-p7.log",
   "d3-quart/logs/d3q-a.log", "d3-quart/logs/d3q-b.log", "d3-quart/logs/d3q-c.log", "d3-quart/logs/d3q-profile.log",
   "d3-a3/logs/d3a3-a.log", "d3-a3/logs/d3a3-b.log", "d3-a3/logs/d3a3-b-t5.log", "d3-a3/logs/d3a3-c.log", "d3-a3/logs/d3a3-d.log"};
logVerdict[f_] := Module[{txt = Global`pkgImport[e7d4 <> f, "Text"], lines, fails, cs, ct},
   lines = StringSplit[txt, "\n"];
   fails = Select[lines, StringStartsQ[#, "FAIL"] &];   (* column 0: the check lines; indented FAIL lines are the expected failures inside controls *)
   cs = StringCases[txt, "checks: " ~~ p : DigitCharacter .. ~~ " passed, " ~~ q : DigitCharacter .. ~~ " failed" :> {ToExpression[p], ToExpression[q]}];
   ct = StringCases[txt, "controls: " ~~ a : DigitCharacter .. ~~ " of " ~~ b : DigitCharacter .. :> {ToExpression[a], ToExpression[b]}];
   <|"all" -> StringContainsQ[txt, "ALL CHECKS PASSED"], "some" -> StringContainsQ[txt, "SOME CHECKS FAILED"], "failLines" -> Length[fails],
     "checks" -> If[cs === {}, Missing[], Last[cs]], "controls" -> If[ct === {}, {0, 0}, Last[ct]]|>];
logOK[v_] := v["all"] && ! v["some"] && v["failLines"] == 0 && ListQ[v["checks"]] && v["checks"][[2]] == 0 && v["controls"][[1]] == v["controls"][[2]];
logRes = Association[(# -> logVerdict[#]) & /@ finalLogs];
Do[Print["  ", StringPadRight[f, 34], " checks ", logRes[f]["checks"], "  controls ", logRes[f]["controls"], "  ", If[logOK[logRes[f]], "OK", "NOT OK"],
   "   sha256 ", StringTake[sha[e7d4 <> f], 16], ".."], {f, finalLogs}];
Print["  totals: ", Total[(logRes[#]["checks"][[1]]) & /@ finalLogs], " checks passed, ", Total[(logRes[#]["controls"][[2]]) & /@ finalLogs], " controls detected"];
chk["A9: every final log of d12, d3-node, d3-a12, d3-quart and d3-a3 ends with ALL CHECKS PASSED, has no FAIL line, 0 failed checks and all its controls detected",
  AllTrue[Values[logRes], logOK]];
ctrl["A9: the development log d12/logs/d12-a-1.log (one FAILED check) is rejected by the same test", ! logOK[logVerdict["d12/logs/d12-a-1.log"]]];
ctrl["A9: the development log d3-a12/logs/d3-b-run2.log (one FAILED control) is rejected by the same test", ! logOK[logVerdict["d3-a12/logs/d3-b-run2.log"]]];

summaryExit[];
