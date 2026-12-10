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
(* v-book.wls -- agent v, tasks 3 and 4: an independent implementation of the E7 bookkeeping (v-book.wl, slot formulation), the GO/NO-GO identity
   R(q) M(h) = A^{-1}_pred(h) recomputed with my own code, and the attack: one rule altered at a time.
   Inputs (read only): e7-defdata.m (strings, ref = track7's continued logs), e7-R.m (R(q)), e7lg-k2.m (LP, LW, LR, AinvClosed), a2's local data
   (transcribed in v-book.wl; a2's closed forms are re-derived numerically in v-a3.wls), b's rows (only for the comparison B2).
   B1 skeleton from the bend lists and the critical values at t = 10, 12, 15, 20 (lift offsets integral; same skeleton at all four times).
   B2 the rows; final roots with alpha_3-coefficient +dim(b) (eps = +1); comparison with b's table C7.
   B3 the identity: AinvClosed has the column structure (LP G_p/z, (2 LW H + pi LR)/z, LW); 64 Laurent identities; 64 meromorphic entries
      simplified to 0; numerically at five h with a control (two rows exchanged).
   B4 the attack: each alteration of one rule changes how many of the 64 entries (and whether |gamma_3^end| = dim(b) still holds).
   Writes data/v-book.m.  PASS/FAIL per check; controls must be detected. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
myDir = DirectoryName[First[$ScriptCommandLine]];
proj = Global`pkgVProj;
e7 = (Global`pkgVSP <> "/e7lr");
gd = Association[Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"]]; vCart = gd["Cart"];
Global`pkgGet[FileNameJoin[{myDir, "v-book.wl"}]];
def = Global`pkgGet[proj <> "/work/route2e7/cert7/tracker/data/e7-defdata.m"];
labs = def["labels"]; ref = def["ref"]; strs = def["strings"];
refAt[t_] := SelectFirst[ref, Abs[#[[1]] - t] < 10^-9 &][[2]];
order = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"}; dimOf = AssociationThread[order -> {1, 1, 2, 2, 2, 3, 3, 4}];
jOfLab = AssociationThread[labs -> Range[8]];
Print["v-book.wls  ", DateString[], "  ", $Version];

section["B1 the skeleton from the bend lists and the critical values (t = 10, 12, 15, 20)"];
skel = Table[Module[{L = refAt[tt], Nj, dev},
    Nj = vBkN[L]; dev = Max[Abs[vBkNdev[L][[{1, 3, 5, 6, 7, 8}]]]];
    <|"t" -> tt, "N" -> Nj, "Ndev" -> dev, "events" -> Table[vBkSkeleton[L, strs[[jOfLab[b]]], Nj], {b, order}]|>], {tt, {10, 12, 15, 20}}];
Do[Print["  t = ", s["t"], ": lift offsets N (tracker order) = ", s["N"], ", max deviation from an integer (arm corners) ", ScientificForm[N[s["Ndev"]], 3]], {s, skel}];
(* the deviation of (Im ell - pi phase - Im log lambdaStar)/(2 pi) from an integer is Im Log(1 + c_p)/(2 pi) = O(e^{-t}) (a1's c_p), so the test is
   "within 1e-3 and decreasing in t" (run 1 used 1e-6, which the O(e^{-t}) term exceeds at t = 10: a wrong tolerance of my check) *)
chk["the lift offsets are (5, 4, 4, 0, 4, 4, 4, 4) in tracker order at t = 10, 12, 15, 20; at the arm corners the deviation from an integer is < 1e-3 and decreases with t",
  AllTrue[skel, #["N"] == {5, 4, 4, 0, 4, 4, 4, 4} && #["Ndev"] < 10^-3 &] && OrderedQ[Reverse[#["Ndev"] & /@ skel]]];
strip[ev_] := KeyDrop[ev, {"x", "margin"}];
chk["the event skeleton (types, corners, gaps, directions, vertices, sides) is the same at t = 10, 12, 15, 20",
  Length[Union[Table[Map[strip, s["events"], {2}], {s, skel}]]] == 1];
evs = skel[[2]]["events"];        (* t = 12 *)
chk["no passage through the level of C (other than inside the start at C-)", FreeQ[evs, "Ccross"]];
minMargin = Min[Cases[Flatten[Table[s["events"], {s, skel}]], ev_Association /; KeyExistsQ[ev, "margin"] :> ev["margin"]]];
Print["  smallest crossing margin (in Im ell, out of 2 pi) over the four times: ", N[minMargin, 4]];
Print["  numbers of events per string (t = 12): ", Length /@ evs, ";  total ", Total[Length /@ evs]];
Do[Print["  ", order[[b]], ": ", StringRiffle[Table[Switch[ev["type"], "start", "start " <> vBkCorner[ev["j"]]["name"] <> " k=" <> ToString[ev["k"]] <> " " <> ev["dir"],
      "pass", vBkCorner[ev["j"]]["name"] <> ":" <> ToString[ev["n"]] <> If[ev["dir"] === "up", "u", "d"] <> If[ev["vertex"] === None, "", "[" <> ev["vtype"] <> "]"],
      "Cturn", "C(" <> ToString[ev["k"]] <> If[ev["side"] > 0, "+", "-"] <> If[ev["hairpin"], "h", ""] <> ")"], {ev, evs[[b]]}], " "]], {b, 8}];

section["B2 the rows (the rules as stated) and the sign"];
runs = Table[vBkRun[evs[[b]]], {b, 8}];
Do[Print["  ", StringPadRight[order[[b]], 3], " row ", InputForm[runs[[b]]["row"]], "  c+ ", InputForm[runs[[b]]["cplus"]], "  c- ", InputForm[runs[[b]]["cminus"]],
   "  final root ", runs[[b]]["gEnd"]], {b, 8}];
chk["with eps = +1 the final root of every string has alpha_3-coefficient +dim(b) (tail coefficient +dim(b)/12, the normalisation of T_b)",
  AllTrue[Range[8], runs[[#]]["gEnd"][[3]] == dimOf[order[[#]]] &]];
myRows = Table[Join[runs[[b]]["row"], {runs[[b]]["cplus"], runs[[b]]["cminus"]}], {b, 8}];
bk = Global`pkgGet[e7 <> "/b/data/b-book-a.m"];
bRows = (bk["rows"] /. q -> qq)[[All, 1 ;; 8]];
chk["my rows (6 corner columns, c+, c-) equal b's table C7 exactly (an independent third implementation)", Expand[myRows - bRows] === ConstantArray[0, {8, 8}]];
bFinal = bk["finalRoots"];
Print["  b's final roots: ", bFinal];

section["B3 the identity R(q) M(h) = A^{-1}_pred(h)"];
Rq = Global`pkgGet[proj <> "/work/route2e7/rE7/data/e7-R.m"]["R"] /. qQ -> qq;
k2 = Global`pkgGet[proj <> "/work/eki/data/e7lg-k2.m"];
LP = "LP" /. k2 /. q -> qq; LW = "LW" /. k2 /. q -> qq; LR = "LR" /. k2 /. q -> qq; AC = "AinvClosed" /. k2;
Gf[h_] := {Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[3 h] Gamma[-4 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h]};
structAC = Table[Join[Table[LP[[p, k]] Gf[hh][[p]]/zz, {p, 6}], {(2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz, LW[[k]]}] /. qq -> q, {k, 8}];
chk["e7lg-k2's AinvClosed has the column structure LP[[p,k]] G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k (64 entries, exact)",
  AllTrue[Flatten[AC - structAC], Simplify[#] === 0 &]];
Mrows[rows_] := Table[Join[rows[[b, 1 ;; 6]], {-(rows[[b, 7]] + rows[[b, 8]])}, {2 I rows[[b, 8]]}], {b, 8}];   (* C_bp, W_b, R_b *)
laurentDiff[rows_] := Module[{CWR = Mrows[rows]}, Table[Expand[Sum[Rq[[k, b]] CWR[[b, c]], {b, 8}] - If[c <= 6, LP[[c, k]], If[c == 7, LW[[k]], LR[[k]]]]], {k, 8}, {c, 8}]];
ld = laurentDiff[myRows];
nEq = Count[Flatten[ld], 0];
chk["R(q) M = A^{-1}_pred as 64 Laurent identities in Z[i][q^+-1] (6 point columns, W and R, eight rays): " <> ToString[nEq] <> " of 64", nEq == 64];
Mh = Table[Join[Table[myRows[[b, p]] Gf[hh][[p]]/zz, {p, 6}], {(2 (-(myRows[[b, 7]] + myRows[[b, 8]])) HarmonicNumber[-1 - hh] + Pi 2 I myRows[[b, 8]])/zz, -(myRows[[b, 7]] + myRows[[b, 8]])}], {b, 8}] /. qq -> q;
RM = (Rq /. qq -> q) . Mh;
merDiff = RM - AC;
nMer = Count[Flatten[Simplify[merDiff /. {zz -> 2/hh, q -> Exp[I Pi hh]}]], 0];
chk["R(q) M(h) - A^{-1}_pred(h) simplifies to 0 in all 64 entries as meromorphic functions of h (q = e^{i pi h}, z = 2/h): " <> ToString[nMer] <> " of 64", nMer == 64];
hTest = {-1/50 - I, -3/10 + I/5, -37/100 + 81 I/100, -123/100 - 2 I/5, -1/30};
dev0 = Max[Table[Module[{sub = {hh -> SetPrecision[h, 40], zz -> 2/SetPrecision[h, 40], q -> Exp[I Pi SetPrecision[h, 40]]}, A, B},
     A = N[RM /. sub, 40]; B = N[AC /. sub, 40]; Max[Abs[Flatten[A - B]]/(Abs[Flatten[A]] + Abs[Flatten[B]] + 10^-60)]], {h, hTest}]];
Print["  numerical: max entrywise relative deviation at five h (40 digits) = ", ScientificForm[N[dev0], 3]];
chk["numerically at five h (40 digits) every entry agrees to 1e-30 relative", dev0 < 10^-30];
devSwap = Max[Table[Module[{sub = {hh -> SetPrecision[h, 40], zz -> 2/SetPrecision[h, 40], q -> Exp[I Pi SetPrecision[h, 40]]}, A, B},
     A = N[((Rq /. qq -> q) . Mh[[{1, 2, 4, 3, 5, 6, 7, 8}]]) /. sub, 40]; B = N[AC /. sub, 40]; Max[Abs[Flatten[A - B]]/(Abs[Flatten[A]] + Abs[Flatten[B]] + 10^-60)]], {h, hTest}]];
ctrl["the numerical test detects the rows of 2 and 2' exchanged (deviation " <> ToString[ScientificForm[N[devSwap], 3]] <> ")", devSwap > 10^-3];

section["B4 the attack: one rule altered at a time"];
alterations = {
   {"A1: no reflection in the odd gaps (gap parity)", <|"A1noOddRelabel" -> True|>, {}},
   {"A2: the gap-0 relabelling in every gap", <|"A2gap0Relabel" -> True|>, {}},
   {"A2: the gap-0 sheets of P_n in every gap (no parity exchange of v2, v3)", <|"A2gap0Sheets" -> True|>, {}},
   {"A3: the gap-0 relabelling in every gap", <|"A3gap0Relabel" -> True|>, {}},
   {"A3: relabelling off by one (v_{j+2} -> v^(Mod[j+n,3] - n))", <|"A3relabelOffBy1" -> True|>, {}},
   {"A3: the gap-0 sheets of P_n in every gap", <|"A3gap0Sheets" -> True|>, {}},
   {"A3: the sheet map in the wrong direction (Mod[j - n, 3])", <|"A3sheetDir" -> True|>, {}},
   {"A3: the naive p6 charts (v1,v2,v3,v4)/(t0,t1,t2,t3) (denying the identification I3)", <|"naiveP6Chart" -> True|>, {}},
   {"A3: passage values one lift higher (q^2 P_n)", <|"A3valueLiftShift" -> True|>, {}},
   {"all passages: relabelling and sheets of the gap n+1", <|"relabelShift" -> True|>, {}},
   {"all passages: values and sheets of the gap n+1", <|"passOneLiftHigher" -> True|>, {}},
   {"all passages: the opposite sign of the values", <|"passSign" -> True|>, {}},
   {"all passages: no transport of the root", <|"noTransport" -> True|>, {}},
   {"U-turns: both passages in the gap on the incoming side (no turn around the obstacle)", <|"UturnSameGap" -> True|>, {"skel"}},
   {"U-turns: both gaps one lift higher", <|"UturnLiftShift" -> True|>, {"skel"}},
   {"U-turns: the two passages in the reverse order (the second passage first)", <|"UturnOrder" -> True|>, {"skel"}},
   {"passes (vertices without turning back): the gap on the other side of the obstacle", <|"passSideSwap" -> True|>, {"skel"}},
   {"C-turns: the opposite sign", <|"CturnSign" -> True|>, {}},
   {"C-turns: one lift higher", <|"CturnLiftShift" -> True|>, {}},
   {"C-turns: no reflection s3 of the root", <|"CturnNoS3" -> True|>, {}},
   {"starts: one lift higher", <|"startLiftShift" -> True|>, {}},
   {"starts: no lift relabelling of the start labels", <|"noStartRelabel" -> True|>, {}},
   {"lift offset of p6 shifted by one (N = 5)", <||>, {"N", 5, 5}},
   {"lift offset of p7 shifted by one (N = 5)", <||>, {"N", 6, 5}},
   {"lift offset of E5&E6 shifted by one (N = 5)", <||>, {"N", 3, 5}}};
attack = {};
Do[Module[{name = a[[1]], ev2, runs2, rows2, ld2, nBad, dimOK, signs, Nmod},
   vAlt = a[[2]];
   ev2 = Which[a[[3]] === {}, evs,
     a[[3]] === {"skel"}, Module[{L = refAt[12], Nj = vBkN[refAt[12]]}, Table[vBkSkeleton[L, strs[[jOfLab[b]]], Nj], {b, order}]],
     True, Module[{L = refAt[12], Nj = vBkN[refAt[12]]}, Nj[[a[[3, 2]]]] = a[[3, 3]]; Table[vBkSkeleton[L, strs[[jOfLab[b]]], Nj], {b, order}]]];
   runs2 = Quiet[Table[vBkRun[ev2[[b]]], {b, 8}]];
   signs = Table[If[runs2[[b]]["gEnd"][[3]] < 0, -1, 1], {b, 8}];       (* the normalisation A > 0 fixes eps *)
   rows2 = Table[signs[[b]] Join[runs2[[b]]["row"], {runs2[[b]]["cplus"], runs2[[b]]["cminus"]}], {b, 8}];
   dimOK = AllTrue[Range[8], Abs[runs2[[#]]["gEnd"][[3]]] == dimOf[order[[#]]] &];
   ld2 = laurentDiff[rows2];
   nBad = 64 - Count[Flatten[ld2], 0];
   AppendTo[attack, <|"name" -> name, "nBad" -> nBad, "dimOK" -> dimOK, "rowsChanged" -> Count[Table[Expand[rows2[[b]] - myRows[[b]]] === Table[0, {8}], {b, 8}], False], "rows" -> rows2|>];
   ctrl[name <> ": the identity fails in " <> ToString[nBad] <> " of 64 entries (rows changed " <> ToString[attack[[-1]]["rowsChanged"]] <> "; |gamma_3^end| = dim(b) " <> If[dimOK, "still holds", "fails"] <> ")", nBad > 0]],
  {a, alterations}];
vAlt = <||>;
(* a SYMMETRY, not a control: going around a simple (square-root) critical value once in the other orientation gives the same monodromy
   (the reflection) and the same value, so a U-turn may be read with the gaps of its two passages exchanged (the bend's side of a U-turn does
   not matter).  Run 3 had listed this as a control; it is not one (it changes nothing, as it must). *)
Do[Module[{runs2, rows2, ev2},
   vAlt = <|key -> True|>;
   ev2 = Table[vBkSkeleton[refAt[12], strs[[jOfLab[b]]], vBkN[refAt[12]]], {b, order}];
   runs2 = Table[vBkRun[ev2[[b]]], {b, 8}];
   rows2 = Table[Join[runs2[[b]]["row"], {runs2[[b]]["cplus"], runs2[[b]]["cminus"]}], {b, 8}];
   vAlt = <||>;
   chk["symmetry (" <> key <> "): reading every U-turn " <> If[key === "UturnSwap", "in the other orientation (the gaps of its two passages exchanged)", "with its two passages in the reverse order"] <>
     " leaves all eight rows and final roots unchanged (a loop around a simple critical value is an involution)",
    Expand[rows2 - myRows] === ConstantArray[0, {8, 8}] && AllTrue[Range[8], runs2[[#]]["gEnd"] === runs[[#]]["gEnd"] &]]], {key, {"UturnSwap"}}];
(* eps_b = -1 for one label at a time *)
Do[Module[{rows2 = myRows, nBad}, rows2[[b]] = -rows2[[b]]; nBad = 64 - Count[Flatten[laurentDiff[rows2]], 0];
   AppendTo[attack, <|"name" -> "eps = -1 for " <> order[[b]], "nBad" -> nBad, "rows" -> rows2|>];
   ctrl["eps_" <> order[[b]] <> " = -1: the identity fails in " <> ToString[nBad] <> " of 64 entries (and the tail coefficient would be -dim(b)/12)", nBad > 0]], {b, 8}];

Global`pkgPut[<|"order" -> order, "rows" -> myRows, "finalRoots" -> Table[runs[[b]]["gEnd"], {b, 8}], "events" -> evs, "logs" -> Table[runs[[b]]["log"], {b, 8}],
   "N" -> skel[[2]]["N"], "attack" -> attack, "laurentOK" -> nEq, "merOK" -> nMer, "numDev" -> dev0|>, FileNameJoin[{myDir, "data", "v-book.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
