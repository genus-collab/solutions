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
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m", "route2e7/lr7c23/c2-link/", "route2e7/lr7c23/c3-one/", "route2e7/lr7c23/c3-two/"};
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
(* asm-c.wls : agent c3-asm (E7 large radius, workflow 3).  The E7 stability theorem for t >= 5 as assembled from the two implementations:
   M1 the unified classes of the 1746 common conditions (a partition) and, per class, the certified minimal normalised margins of BOTH
      implementations on [5, 6], over all t >= 5 and on the tail t >= 20 (the analogue of tab:E6Iclasses);
   M2 consistency of these minima with the implementations' own class tables;
   M3 the conditions that are degenerate at leading order (the analogue of rmk:E6Imargins): exact first-correction limits, the C pair,
      the C partners, no crossing of order 1/t, no bounded turn, and the list of all margins whose leading t-form vanishes;
   M4 the near-degenerate far-behind pair and the binding margins;
   M5 the constants of the theorem; data/asm.m.
   Everything here is read from the certified files of c3-one, c3-two (checked in asm-a) and the C1 file; leading forms are exact. *)

Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-lib.wl"}]];
Print["asm-c.wls  ", DateString[]];
Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-data.wl"}]];

common = Intersection[ckOne, ckTwo];
check["M0 1746 common conditions (as in asm-a)", Length[common] == 1746];

(* ---------- per-condition certified minima ---------- *)
c20ById = AssociationThread[(#["id"] & /@ cert20["conditions"]) -> cert20["conditions"]];
c12ById = AssociationThread[(#["id"] & /@ cert12["conditions"]) -> cert12["conditions"]];
oneMin[id_String] := Module[{a = c20ById[id], b = c12ById[id], p20, p12},
   p20 = a["segments"][[1]]["pieces"]; p12 = b["segments"][[1]]["pieces"];
   <|"m56" -> Min[Select[p20, #[[2]] <= 6 &][[All, 4]]], "all20" -> Min[Append[p20[[All, 4]], a["segments"][[1]]["tail"]["lb"]]],
     "all12" -> Min[Append[p12[[All, 4]], b["segments"][[1]]["tail"]["lb"]]], "tail20" -> a["segments"][[1]]["tail"]["lb"],
     "best" -> Max[Min[Append[p20[[All, 4]], a["segments"][[1]]["tail"]["lb"]]], Min[Append[p12[[All, 4]], b["segments"][[1]]["tail"]["lb"]]]]|>];
twoMin[ck_] := Module[{c = twoByCK[ck]}, <|"m56" -> c["minLB56"], "all12" -> Min[c["cover12"]["piecesMin"], c["cover12"]["tailMin"]],
    "all20" -> Min[c["cover20"]["piecesMin"], c["cover20"]["tailMin"]], "tail20" -> c["cover20"]["tailMin"], "best" -> c["certifiedMinMargin"]|>];
check["M0 every common condition of c3-one has a single segment in both certificate files (so its minima are over all of [5, infinity))",
  AllTrue[common, Length[c20ById[oneByCK[#]["id"]]["segments"]] == 1 && Length[c12ById[oneByCK[#]["id"]]["segments"]] == 1 &]];
mins1 = AssociationMap[oneMin[oneByCK[#]["id"]] &, common];
mins2 = AssociationMap[twoMin, common];
check["M0 c3-two's certifiedMinMargin is the better of its two covers, and every certified minimum of both implementations is positive",
  AllTrue[common, mins2[#]["best"] == Max[mins2[#]["all12"], mins2[#]["all20"]] && mins2[#]["best"] > 0 && mins1[#]["best"] > 0 && mins1[#]["m56"] > 0 && mins2[#]["m56"] > 0 &]];

(* ---------- M1 unified classes ---------- *)
ownStartQ[ck_] := ck[[1, 1]] === "B1" && ck[[1, 4]] === vertsOf[ck[[1, 2]]][[1]];
uclass[ck_] := Module[{c2 = twoByCK[ck]["class"], kd = ck[[1, 1]], rl = ck[[2]]},
   Which[
    kd === "A" && c2 === "bounded", "(A) y_a - y_b not in 2Z",
    kd === "A" && c2 === "exp-small", "(A) y_a - y_b in 2Z",
    kd === "A", "(A) the side 2 pi - |m_ab|",
    kd === "B0" && c2 === "levels", "(B0) different levels",
    kd === "B0", "(B0) the pair C+-",
    kd === "B2", "(B2) turns",
    c2 === "crossing", "(B1) regular crossings",
    MemberQ[{"same-level@A", "same-level@B"}, c2], "(B1) same-level pairs",
    c2 === "far-behind", "(B1) foot behind the edge",
    c2 === "far-beyond", "(B1) foot beyond the edge",
    c2 === "plateau@A" && rl === "f", "(B1) C partner behind the vertex (outgoing legs, start of 1)",
    c2 === "plateau@B" && rl === "f-l", "(B1) C partner beyond the vertex (incoming legs)",
    c2 === "plateau@A" && rl === "c", "(B1) C partner of the start of 4",
    True, "??"]];
uOrder = {"(A) y_a - y_b not in 2Z", "(A) y_a - y_b in 2Z", "(A) the side 2 pi - |m_ab|", "(B0) different levels", "(B0) the pair C+-",
   "(B1) regular crossings", "(B1) same-level pairs", "(B1) foot behind the edge", "(B1) foot beyond the edge",
   "(B1) C partner behind the vertex (outgoing legs, start of 1)", "(B1) C partner beyond the vertex (incoming legs)", "(B1) C partner of the start of 4",
   "(B2) turns"};
leadText = <|
   "(A) y_a - y_b not in 2Z" -> "dist(pi(y_a - y_b), 2 pi Z) >= pi/24",
   "(A) y_a - y_b in 2Z" -> "first corrections, see M3 (a)",
   "(A) the side 2 pi - |m_ab|" -> "2 pi - |m_ab| > pi",
   "(B0) different levels" -> "(L_a - L_b) t + l_a - l_b",
   "(B0) the pair C+-" -> "Re(ell_1 - ell_4) = 4 cos(pi/12) s + O(s^3)",
   "(B1) regular crossings" -> "pi (C1 t + C0), C1 != 0, |C1| >= 7/8",
   "(B1) same-level pairs" -> "pi C1 t (2 pi dn log 50 on the last edges)",
   "(B1) foot behind the edge" -> "f < 0, f/t^2 -> (L_O - L_A)(L_B - L_A) (f/t on the last edges)",
   "(B1) foot beyond the edge" -> "f - l > 0, (f - l)/t^2 -> (L_O - L_B)(L_B - L_A)",
   "(B1) C partner behind the vertex (outgoing legs, start of 1)" -> "-f = 4 cos(pi/12) |dL| t s + ...",
   "(B1) C partner beyond the vertex (incoming legs)" -> "f - l = 4 cos(pi/12) |dL| t s + ...",
   "(B1) C partner of the start of 4" -> "c = 12 sin(pi/12) t s + ...",
   "(B2) turns" -> "pi (T1 t + T0), T1 != 0, |T1| >= 29/24"|>;
ucl = AssociationMap[uclass, common];
check["M1 the 13 unified classes partition the 1746 common conditions with the numbers 25, 3, 28, 27, 1, 670, 492, 267, 111, 30, 29, 1, 62",
  FreeQ[Values[ucl], "??"] && (Count[Values[ucl], #] & /@ uOrder) === {25, 3, 28, 27, 1, 670, 492, 267, 111, 30, 29, 1, 62}];
rdn[x_, d_: 4] := If[x <= 0, x, Module[{e = Floor[Log10[x]] - (d - 1)}, N[Floor[x/10^e] 10^e]]];   (* round DOWN to d significant digits *)
classRow[cl_String] := Module[{cks = Select[common, ucl[#] === cl &], os},
   os = Count[cks, x_ /; ownStartQ[x]];
   <|"class" -> cl, "number" -> Length[cks], "ownStart" -> os, "lead" -> leadText[cl],
     "one56" -> Min[mins1[#]["m56"] & /@ cks], "oneAll" -> Min[mins1[#]["best"] & /@ cks], "oneTail20" -> Min[mins1[#]["tail20"] & /@ cks],
     "two56" -> Min[mins2[#]["m56"] & /@ cks], "twoAll" -> Min[mins2[#]["best"] & /@ cks], "twoTail20" -> Min[mins2[#]["tail20"] & /@ cks],
     "argmin56" -> First[MinimalBy[cks, mins2[#]["m56"] &]]|>];
rows = classRow /@ uOrder;
section["M1  THE MARGIN TABLE (certified lower bounds of sign*M/w, rounded down to 4 digits; c3-one / c3-two)"];
Do[info[StringPadRight[rw["class"], 64], " n = ", StringPadLeft[ToString[rw["number"]], 3], If[rw["ownStart"] > 0, " (own start " <> ToString[rw["ownStart"]] <> ")", "                 "],
   "  [5,6] ", rdn[rw["one56"]], " / ", rdn[rw["two56"]], "   t>=5 ", rdn[rw["oneAll"]], " / ", rdn[rw["twoAll"]], "   t>=20 ", rdn[rw["oneTail20"]], " / ", rdn[rw["twoTail20"]],
   "   lead: ", rw["lead"]], {rw, rows}];
ownRows = Module[{cks = Select[common, ownStartQ]}, <|"number" -> Length[cks], "one" -> Min[mins1[#]["best"] & /@ cks], "two" -> Min[mins2[#]["best"] & /@ cks]|>];
info["own-start pairs (28, included above): min over t >= 5 ", rdn[ownRows["one"]], " / ", rdn[ownRows["two"]]];
check["M1 the own-start pairs: 28 = 9 crossings + 7 same-level + 6 foot behind + 6 foot beyond", ownRows["number"] == 28 &&
   Sort[Tally[ucl[#] & /@ Select[common, ownStartQ]]] === Sort[{{"(B1) regular crossings", 9}, {"(B1) same-level pairs", 7}, {"(B1) foot behind the edge", 6}, {"(B1) foot beyond the edge", 6}}]];
platOne = Select[condsOne, #["kind"] === "B1" && #["class"] === "plateau" &];
platMin = Module[{const = Select[platOne, Length[#["schedule"]] == 1 &]}, Min[oneMin[#["id"]]["best"] & /@ const]];
info["(information, c3-one only) plateau c-sides: 58 of constant side, certified min over t >= 5 ", rdn[platMin],
  "; the 2 scheduled sides of T[3] e1 and T[3'] e1 against (4,0) are not needed for (B1) (M3 (e))"];

(* ---------- M2 consistency with the implementations' own class tables ---------- *)
section["M2  the class minima agree with the implementations' own tables"];
cmOne = one["classMinima"];
oneMin56Any[id_String] := Min[Select[Flatten[Map[#["pieces"] &, c20ById[id]["segments"]], 1], #[[2]] <= 6 &][[All, 4]]];
oneClassCheck = KeyValueMap[Function[{key, cm}, Module[{cs = Select[condsOne, {#["kind"], #["class"]} === key &], m},
      m = Min[oneMin56Any[#["id"]] & /@ cs];
      {key, Length[cs] == Round[cm["number"]] && Abs[cm["min56"] - m] <= 10^-9 (1 + Abs[m])}]], cmOne];
info["c3-one classes {class, agrees}: ", oneClassCheck];
check["M2 c3-one: for each of its 14 classes the recorded number and minimum on [5,6] (classMinima) equal those recomputed from its certificate file (T1 = 20)",
  Length[oneClassCheck] == 14 && AllTrue[oneClassCheck, #[[2]] &]];
twoClassCheck = Map[Function[cm, Module[{key = cm["class"], cs, m},
      cs = Select[condsTwo, #["kind"] === key[[1]] && #["class"] === key[[2]] && TrueQ[#["ownStart"]] === (Length[key] == 3) &];
      m = Min[#["minLB56"] & /@ cs];
      {key, Length[cs] == cm["number"] && m == cm["min56"]}]], two["classes"]];
info["c3-two classes {class, agrees}: ", twoClassCheck];
check["M2 c3-two: for each of its 19 classes (own-start pairs listed separately) the recorded number and minimum on [5,6] equal those recomputed from its per-condition data",
  Length[twoClassCheck] == 19 && AllTrue[twoClassCheck, #[[2]] &]];

(* ---------- M3 degenerate conditions ---------- *)
section["M3  the conditions that are degenerate at leading order"];
psiPath[lab_String] := (c1["bounds"][lab]["logLamStarCan"] - (c1["bounds"][lab]["logLamStarCan"] /. Global`r -> 0)) /. Global`r -> Exp[I Pi/12] Global`s;
psiS[lab_String] := psiPath[lab] + Log[1 + c1["bounds"][lab]["cAlongPathS"]];
oOrd = {2, 1, 6, 1, 8, 10, 4, 2};
D0 = Table[Simplify[Coefficient[Normal[Series[psiS[trk[[j]]], {Global`s, 0, oOrd[[j]]}]], Global`s, oOrd[[j]]]], {j, 8}];
check["M3 D_b(0) := lim psi_b/s^(o_b) (exact, C1 file): D_2 = -(3/2) e^(i pi/12), D_4 = -2 e^(i pi/12), D_1 = 2 e^(i pi/12), D_3 = -(1/2) e^(i pi/12) - 2 e^(i pi/8)",
  Simplify[D0[[1]] + (3/2) Exp[I Pi/12]] === 0 && Simplify[D0[[2]] + 2 Exp[I Pi/12]] === 0 && Simplify[D0[[4]] - 2 Exp[I Pi/12]] === 0 &&
   Simplify[D0[[8]] + (1/2) Exp[I Pi/12] + 2 Exp[I Pi/8]] === 0];
lfExact[str_String, dz_List] := ToExpression[str] /. {Global`pp -> Pi, Global`lg2 -> Log[2], Global`lg3 -> Log[3], Global`lg5 -> Log[5],
     Global`dx[jj_Integer] :> ComplexExpand[Re[dz[[jj]]]], Global`dy[jj_Integer] :> ComplexExpand[Im[dz[[jj]]]]};
expA = {{{{"A", {"2", "2'"}, "m"}, "m"}, -(3/2) Sin[Pi/12], "e^t m_{2,2'}"}, {{{"A", {"4", "1"}, "m"}, "m"}, -4 Sin[Pi/12], "e^(t/2) m_{4,1}"},
   {{{"A", {"3'", "3"}, "m"}, "m"}, (1/2) Sin[Pi/12] + 2 Sin[Pi/8], "e^t m_{3',3}"}};
check["M3 (a) the three same-argument pairs: c3-two's exact leading forms equal -(3/2) sin(pi/12) (2,2'), -4 sin(pi/12) (4,1), (1/2) sin(pi/12) + 2 sin(pi/8) (3',3); weights e^{-t}, e^{-t/2}, e^{-t}",
  AllTrue[expA, Simplify[lfExact[twoByCK[#[[1]]]["leadingForm"], D0] - #[[2]]] === 0 &] &&
   (twoByCK[#[[1]]]["weight"] & /@ expA) === {{0, 2}, {0, 1}, {0, 2}}];
Do[info["   ", ea[[3]], " -> ", N[ea[[2]], 6], ";  certified for all t >= 5: c3-one ", If[ea[[2]] < 0, "<= ", ">= "], Sign[ea[[2]]] rdn[mins1[ea[[1]]]["best"], 5],
   ", c3-two ", If[ea[[2]] < 0, "<= ", ">= "], Sign[ea[[2]]] rdn[mins2[ea[[1]]]["best"], 5], ";  on [5,6]: ", rdn[mins1[ea[[1]]]["m56"], 5], " / ", rdn[mins2[ea[[1]]]["m56"], 5]], {ea, expA}];
cPairCK = {{"B0", {"4", "1"}}, "Re"};
check["M3 (d) the C pair in (B0): leading form of e^{t/2} Re(ell_4 - ell_1) is -4 cos(pi/12) (exact), expected sign -1",
  Simplify[lfExact[twoByCK[cPairCK]["leadingForm"], D0] + 4 Cos[Pi/12]] === 0 && twoByCK[cPairCK]["weight"] === {0, 1} && sgnTwo[cPairCK] === -1];
info["   e^{t/2} Re(ell_1 - ell_4) -> 4 cos(pi/12) = ", N[4 Cos[Pi/12], 6], "; certified >= ", rdn[mins1[cPairCK]["best"], 5], " (c3-one), ", rdn[mins2[cPairCK]["best"], 5], " (c3-two) for all t >= 5"];
partnerCKs = Select[common, MemberQ[{"(B1) C partner behind the vertex (outgoing legs, start of 1)", "(B1) C partner beyond the vertex (incoming legs)"}, ucl[#]] &];
dLof[ck_] := Module[{ends = edgeEnds[ck[[1, 2]], ck[[1, 3]]]}, levOf[ends[[2, 1]]] - levOf[ends[[1, 1]]]];
check["M3 (e) the 59 C-turn partner conditions: exact leading form 4 cos(pi/12) |dL| (normalised by t s, signed as required), dL the level difference of the leg",
  Length[partnerCKs] == 59 && AllTrue[partnerCKs, twoByCK[#]["weight"] === {1, 1} &&
     Simplify[sgnTwo[#] lfExact[twoByCK[#]["leadingForm"], D0] - 4 Cos[Pi/12] Abs[dLof[#]]] === 0 &]];
start4CK = {{"B1", "4", 1, {"1", 5}}, "c"};
check["M3 (e) the partner (1,5) of the start of 4: exact leading form of c/(t s) is 12 sin(pi/12)",
  twoByCK[start4CK]["weight"] === {1, 1} && Simplify[lfExact[twoByCK[start4CK]["leadingForm"], D0] - 12 Sin[Pi/12]] === 0];
degTwo = Select[common, twoByCK[#]["weight"][[2]] > 0 &];
check["M3 every common condition whose normalisation carries a power of s (leading t-form zero) is one of: the 3 same-argument pairs, the C pair, the 59 C-turn partner pairs, the partner of the start of 4 (64 in all)",
  Sort[degTwo] === Sort[Join[expA[[All, 1]], {cPairCK}, partnerCKs, {start4CK}]]];
wOneAll = AssociationThread[(#["id"] & /@ conds1["conds"]) -> conds1["weights"]];
degOne = Select[condsOne, wOneAll[#["id"]][[2]] > 0 &];
check["M3 in c3-one the same list plus its 59 plateau c-sides (123 = 64 + 59)", Length[degOne] == 123 &&
   Complement[condOne /@ degOne, common] === Sort[{#[[1]], "c"} & /@ partnerCKs]];
check["M3 (b) no crossing of order 1/t, none degenerate to all orders: every crossing has C1 != 0 (min |C1| = 7/8, asm-a S5); (c) no bounded turn: |T1| >= 29/24 (asm-a S5); every crossing and turn is normalised by t",
  AllTrue[Select[common, ucl[#] === "(B1) regular crossings" || ucl[#] === "(B2) turns" &], twoByCK[#]["weight"] === {1, 0} &]];

(* ---------- M4 the binding margins ---------- *)
section["M4  the binding margins"];
binding = Take[SortBy[common, mins2[#]["best"] &], 12];
Do[info["   ", StringPadRight[ToString[bd], 60], " ", ucl[bd], ":  t >= 5 ", rdn[mins1[bd]["best"]], " / ", rdn[mins2[bd]["best"]], ",  [5,6] ", rdn[mins1[bd]["m56"]], " / ", rdn[mins2[bd]["m56"]]], {bd, binding}];
nearCK = {{"B1", "3", 1, {"3'", -1}}, "f"};
check["M4 the smallest certified margin (both implementations) is the foot behind the edge of T[3] e1 (3,0)->(1,4) against (3',-1)",
  First[SortBy[common, mins2[#]["best"] &]] === nearCK && First[SortBy[common, mins1[#]["best"] &]] === nearCK];
fLead = Function[tv, -tv^2 + tv Log[4] + 7 Pi^2/4];
tZero = (Log[4] + Sqrt[Log[4]^2 + 7 Pi^2])/2;
check["M4 its leading form f = -t^2 + t log 4 + 7 pi^2/4 (O - A = t - 2 pi i, B - A = -t + log 4 - 7 pi i/8) vanishes at t = (log 4 + sqrt(log^2 4 + 7 pi^2))/2 = 4.906 < 5; the sign of c is certified too (c3-two, +1)",
  Simplify[fLead[tZero]] === 0 && 4.9 < N[tZero] < 4.91 && cSignTwo[nearCK[[1]]] === 1 &&
   yy[{"3'", -1}] - yy[{"3", 0}] === -2 && yy[{"1", 4}] - yy[{"3", 0}] === -7/8 && levOf["3'"] - levOf["3"] === 1 && levOf["1"] - levOf["3"] === -1];
info["   f/t^2 certified <= -", rdn[mins1[nearCK]["best"]], " (c3-one, [5,6] unit piece) / -", rdn[mins2[nearCK]["best"]], " (c3-two, [5,11/2]); true value -0.0124 at t = 5 (c3-two report)"];

(* ---------- M5 constants of the theorem and the data file ---------- *)
section["M5  constants of the theorem"];
info["tracker order ", trk, ", corners ", cornerOf /@ trk];
info["L = ", levOf /@ trk, ";  l = ", link["lp"] /@ trk];
info["y = ", yOf /@ trk, ";  N = ", Nlink, ";  o = ", oOrd];
info["psi_b = logLamStarCan_b(r) - logLamStarCan_b(0) + Log(1 + c_b):"];
Do[info["   ", lab, " (", cornerOf[lab], "): ", InputForm[psiS[lab] /. Global`s -> Global`sS]], {lab, trk}];
info["D_b(0) = ", Thread[trk -> D0]];
info["C1: E_b(5) <= ", Thread[trk -> (rdn[N[c1["bounds"][#]["Et0"], 20], 6] & /@ trk)], ";  g_b = ", Thread[trk -> (c1["bounds"][#]["g"] & /@ trk)]];
info["    Estar_b = ", Thread[trk -> (rdn[N[c1["bounds"][#]["Estar"], 20], 6] & /@ trk)], " (E_b(t) <= Estar_b e^{-g_b t}, t >= 5)"];
info["window: obstacles with leading height outside [y_lo - 2, y_hi + 2] pi lie >= 49/24 pi outside; sup|d_b| (c3-two) ", N[trk /. two["window"]["dSup"], 4]];
asm = <|"note" -> "agent c3-asm, asm-c.wls: the E7 stability theorem for t >= 5 assembled from the two implementations c3-one, c3-two (hypothesis on N discharged by the link c2-link): the unified classes, per class the certified minimal normalised margins of both implementations ([5,6], all t >= 5, tail t >= 20), the degenerate conditions, the binding margins, the constants.  Per condition: key, relation, expected sign, class, weight {k, m} of t^k s^m, the exact leading form (c3-two) and the certified minima of both.",
   "N" -> Nlink, "trackerOrder" -> trk, "corners" -> cornerOf, "levels" -> levOf, "l" -> link["lp"], "y" -> yOf, "o" -> AssociationThread[trk -> oOrd],
   "D0" -> AssociationThread[trk -> D0], "psi" -> AssociationMap[psiS, trk],
   "classes" -> rows, "ownStart" -> ownRows,
   "degenerate" -> <|"sameArgument" -> Map[<|"cond" -> #[[1]], "limit" -> #[[2]], "normalised" -> #[[3]], "one" -> mins1[#[[1]]], "two" -> mins2[#[[1]]]|> &, expA],
     "Cpair" -> <|"cond" -> cPairCK, "limit" -> -4 Cos[Pi/12], "one" -> mins1[cPairCK], "two" -> mins2[cPairCK]|>,
     "partners" -> partnerCKs, "startOf4" -> start4CK, "nearFarBehind" -> <|"cond" -> nearCK, "leadingZero" -> tZero, "one" -> mins1[nearCK], "two" -> mins2[nearCK]|>|>,
   "conditions" -> Map[<|"key" -> #[[1]], "relation" -> #[[2]], "expectedSign" -> sgnTwo[#], "class" -> ucl[#], "weight" -> twoByCK[#]["weight"],
       "leadingForm" -> twoByCK[#]["leadingForm"], "one" -> mins1[#], "two" -> mins2[#]|> &, common],
   "inputs" -> <|"stabOne" -> sha[e7c3 <> "/c3-one/data/stab-one.m"], "certOne20" -> sha[e7c3 <> "/c3-one/data/s1-cert-T20.m"], "certOne12" -> sha[e7c3 <> "/c3-one/data/s1-cert-T12.m"],
     "stabTwo" -> sha[e7c3 <> "/c3-two/data/stab-two.m"], "link" -> sha[e7c3 <> "/c2-link/data/link.m"], "C1" -> sha[c1file], "defdata" -> sha[deffile]|>|>;
Global`pkgPut[asm, asmHere <> "/data/asm.m"];
check["M5 data/asm.m written and read back identical", Global`pkgGet[asmHere <> "/data/asm.m"] === asm];

(* ---------- controls ---------- *)
section["CONTROLS (each must be detected)"];
control["KC1 a class assignment with one crossing moved to the same-level class breaks the stated partition",
  Module[{u2 = ucl}, u2[SelectFirst[common, ucl[#] === "(B1) regular crossings" &]] = "(B1) same-level pairs";
   (Count[Values[u2], #] & /@ uOrder) =!= {25, 3, 28, 27, 1, 670, 492, 267, 111, 30, 29, 1, 62}]];
control["KC2 the same-argument limits with E6's branch (r = e^{i pi/8} s at C+-) disagree with c3-two's leading form of (4,1)",
  Module[{dz = D0}, dz[[2]] = -2 Exp[I Pi/8]; dz[[4]] = 2 Exp[I Pi/8]; Simplify[lfExact[twoByCK[expA[[2, 1]]]["leadingForm"], dz] - expA[[2, 2]]] =!= 0]];
control["KC3 the C-partner leading forms with the first correction of the C labels omitted (D_C(0) = 0) are refused",
  Module[{dz = D0}, dz[[2]] = 0; dz[[4]] = 0; ! AllTrue[partnerCKs, Simplify[sgnTwo[#] lfExact[twoByCK[#]["leadingForm"], dz] - 4 Cos[Pi/12] Abs[dLof[#]]] === 0 &]]];
control["KC4 a per-condition minimum of c3-two lowered below the recorded class minimum changes the class row (the minima are really recomputed)",
  Module[{m2 = mins2, ck0 = rows[[6]]["argmin56"], rw}, m2[ck0] = Append[m2[ck0], "m56" -> m2[ck0]["m56"]/2];
   Block[{mins2 = m2}, rw = classRow["(B1) regular crossings"]]; rw["two56"] < rows[[6]]["two56"]]];
control["KC5 a crossing given a weight with a power of s would enter the list of degenerate conditions (the list check is not vacuous)",
  Module[{w2 = AssociationMap[twoByCK[#]["weight"] &, common], ck0 = SelectFirst[common, ucl[#] === "(B1) regular crossings" &]}, w2[ck0] = {1, 1};
   Sort[Select[common, w2[#][[2]] > 0 &]] =!= Sort[Join[expA[[All, 1]], {cPairCK}, partnerCKs, {start4CK}]]]];
control["KC6 c3-one's recorded class minimum altered by 1e-6 is detected by the class comparison",
  Module[{cm = cmOne[{"B1", "regular"}], cs = Select[condsOne, {#["kind"], #["class"]} === {"B1", "regular"} &], m},
   m = Min[oneMin56Any[#["id"]] & /@ cs]; ! (Abs[(cm["min56"] + 10^-6) - m] <= 10^-9 (1 + Abs[m]))]];
finish[];
