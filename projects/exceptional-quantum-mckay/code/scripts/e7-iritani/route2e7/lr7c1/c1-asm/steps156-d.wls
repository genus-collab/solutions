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
(* steps156-d.wls [t0=T] [FOLDER ...] -- agent c1-pre, stage C1 (E7): the EXACT assembly of Step 5 (labels on different levels) and of the
   Step 6 constant from the corner agents' bounds files.  Exact rational arithmetic only.  FOLDER as in steps156-c.wls (default: c1-node,
   c1-a12, c1-quart, c1-a3; mock = c1-pre/mock, a TEST of this script, never a proof).  T = the target t0 (default 5; exact, e.g. t0=6).
   D1  each file: Epoly a polynomial in one symbol s with non-negative exact rational coefficients and all exponents >= 2 g_b; gb, cb, lamstar
       against the corner table; t0 <= 6 exact; s0 exact rational with the certificate sum_{k<=60} (t0/2)^k/k! > 1/s0.
   D2  s0 := s0Of[T] (certified >= e^{-T/2}).  For each corner, among its files that pass D1 and have t0 <= T, the one with the smallest
       Ebar_p := Epoly_p(s0) (exact rational; E_p(t) <= Ebar_p for all t >= T since Epoly_p has non-negative coefficients).
   D3  Step 5 for every pair of corners on different levels with both corners covered: Ebar_a + Ebar_b < margin_ab (marginsFor of c1pre-lib.wl
       at T); the brief's design hypothesis Ebar_p <= 1/100; Step 6: Ebar_p < 3 < pi.  The C pair is the node agent's: not decided here.
   Controls: an Epoly with a term below the order 2 g_b; a negative coefficient; an s0 below e^{-5/2}; inflated Ebar on the smallest margin.
   Run history: run 1 (logs/steps156-d-default-run1.log) had a control built wrong (it subtracted s^(2 g + 3), which is not a negative
   coefficient when Epoly already has a coefficient >= 1 there); fixed.  Run 2 kept only the first file of each corner; replaced by D2. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
e7c1Dir = StringReplace[ParentDirectory[c1Dir], "\\" -> "/"] <> "/";
argsD = Rest[$ScriptCommandLine];
t0T = 5;
Do[If[StringStartsQ[x, "t0="], t0T = ToExpression[StringDrop[x, 3]]], {x, argsD}];
argsD = Select[argsD, ! StringStartsQ[#, "t0="] &];
folders = If[argsD === {}, {"c1-node", "c1-a12", "c1-quart", "c1-a3"}, argsD];
folderPath[f_] := Which[f === "mock", c1Dir <> "mock", StringStartsQ[f, "C:" | "c:" | "/" | "G:"], f, True, e7c1Dir <> f];
Print["steps156-d.wls   ", DateString[], "   target t0 = ", t0T, "   bounds folders ", folders];
If[! (Head[t0T] === Rational || IntegerQ[t0T]) || t0T > 6, Print["FAIL  the target t0 must be an exact rational <= 6"]; Exit[1]];
userSym[e_] := Union[Cases[e, _Symbol?(! MemberQ[{"System`"}, Context[#]] &), {0, Infinity}, Heads -> False]];

section["D1  the bounds files"];
encFiles = Flatten[Table[Module[{d = folderPath[f] <> "/data/"}, If[Global`pkgDirectoryQ[d], Global`pkgFileNames["enc-*.m", d], {}]], {f, folders}]];
Print["  bounds files found: ", Length[encFiles]];
encList = {}; isMock = False;
Do[Module[{a = Quiet[Global`pkgGet[f]], p},
   If[! AssociationQ[a], Print["  WARNING: ", f, " is not an Association; skipped"]; Continue[]];
   p = Which[MemberQ[cornerNames, a["corner"]], a["corner"], KeyExistsQ[cornerOfLabel, a["label"]], cornerOfLabel[a["label"]], True, $Failed];
   If[p === $Failed, Print["  NOTE: ", f, ": no recognised corner or label key (an auxiliary file?); skipped"]; Continue[]];
   If[StringContainsQ[ToString[a["note"]], "MOCK"], isMock = True];
   AppendTo[encList, Join[a, <|"cornerKey" -> p, "file" -> f, "tag" -> p <> " [" <> FileNameTake[f] <> "]"|>]]; Print["  ", p, " <- ", f, "   sha256 ", StringTake[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], 16], "..."]], {f, encFiles}];
If[isMock, Print["  *** MOCK FILES PRESENT: this run tests the script; it proves nothing ***"]];
If[encList === {}, Print["  NO ENCLOSURE FILES FOUND: nothing to assemble (no verdict; exit code 2)"]; Exit[2]];
validEpoly[Ep_, g_] := Module[{sv = userSym[Ep], cr},
   Length[sv] == 1 && PolynomialQ[Ep, First[sv]] && (cr = CoefficientRules[Ep, sv]; AllTrue[cr, (Head[#[[2]]] === Rational || IntegerQ[#[[2]]]) && #[[2]] >= 0 && #[[1, 1]] >= 2 g &])];
s0Certified[t0_, s0_] := (Head[t0] === Rational || IntegerQ[t0]) && (Head[s0] === Rational || IntegerQ[s0]) && 0 < s0 < 1 && Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0;
okFile = <||>;
Do[Module[{a = encList[[i]], c, p, tag, ok1, ok2, ok3, ok4},
   p = a["cornerKey"]; c = cor[p]; tag = a["tag"];
   ok1 = chk["D1 " <> tag <> ": Epoly is a polynomial in one symbol with non-negative exact rational coefficients, all exponents >= 2 g_b = " <> ToString[2 c["g"]], validEpoly[a["Epoly"], c["g"]]];
   ok2 = chk["D1 " <> tag <> ": gb = " <> ToString[c["g"], InputForm] <> " and lamstar = lambda*_p of the corner table", a["gb"] === c["g"] && KeyExistsQ[a, "lamstar"] && Expand[a["lamstar"] - c["lamStar"]] === 0];
   ok3 = If[KeyExistsQ[a, "cb"] && FreeQ[a["cb"], x_Symbol /; (Context[x] =!= "System`" && x =!= Global`r && x =!= Global`Qv)],
     chk["D1 " <> tag <> ": cb = c_p of the corner table", Expand[a["cb"] - c["c"]] === 0],
     Print["  (", tag, ": cb not given in the symbols Qv[k], r; not compared)"]; True];
   ok4 = chk["D1 " <> tag <> ": t0 = " <> ToString[a["t0"], InputForm] <> " <= 6 exact, s0 = " <> ToString[a["s0"], InputForm] <> " certified >= e^{-t0/2} (exact partial sum)", a["t0"] <= 6 && s0Certified[a["t0"], a["s0"]]];
   okFile[i] = ok1 && ok2 && ok3 && ok4], {i, Length[encList]}];

section["D2  the target t0, s0, and the file used for each corner"];
mr = marginsFor[t0T, levTab, chk];
s0c = mr["s0"];
use = <||>; Ebar = <||>;
Do[Module[{cand = Select[Range[Length[encList]], encList[[#]]["cornerKey"] === p && TrueQ[okFile[#]] && encList[[#]]["t0"] <= t0T &], vals, best},
   If[cand === {}, Print["  ", StringPadRight[p, 6], " no valid file with t0 <= ", t0T, " (pending)"]; Continue[]];
   vals = (encList[[#]]["Epoly"] /. First[userSym[encList[[#]]["Epoly"]]] -> s0c) & /@ cand;
   best = cand[[First[Ordering[vals, 1]]]];
   use[p] = encList[[best]]; Ebar[p] = Min[vals];
   Print["  ", StringPadRight[p, 6], " uses ", encList[[best]]["tag"], " (t0 = ", encList[[best]]["t0"], "):  Ebar_p = Epoly_p(s0) = ", sfE[Ebar[p]], If[Length[cand] > 1, "   (" <> ToString[Length[cand]] <> " valid files; the smallest Ebar is used)", ""]]],
  {p, cornerNames}];
Print["  target t0 = ", t0T, ", s0 = ", s0c, " (certified)"];
If[Length[Ebar] > 0, chk["D2: every Ebar_p used is an exact non-negative rational (Epoly_p has non-negative coefficients, so E_p(t) <= Ebar_p for all t >= t0)", AllTrue[Values[Ebar], (Head[#] === Rational || IntegerQ[#]) && # >= 0 &]]];

section["D3  Step 5 (different levels) and the Step 6 constant"];
Module[{have = Keys[Ebar], done, pend},
  done = Select[mr["pairs"], MemberQ[have, #["a"]] && MemberQ[have, #["b"]] &];
  pend = Complement[mr["pairs"], done];
  Do[chk["D3: " <> pr["a"] <> " (" <> pr["labelA"] <> ", level " <> ToString[pr["La"]] <> ") and " <> pr["b"] <> " (" <> pr["labelB"] <> ", level " <> ToString[pr["Lb"]] <>
     "): Ebar_a + Ebar_b = " <> sfE[Ebar[pr["a"]] + Ebar[pr["b"]]] <> " < margin " <> sfE[pr["margin"]] <> " (exact): D_a(t), D_b(t) disjoint for all t >= " <> ToString[t0T],
     Ebar[pr["a"]] + Ebar[pr["b"]] < pr["margin"]], {pr, done}];
  Print["  pairs decided: ", Length[done], " of 27;  pending (a corner not covered): ", Length[pend], If[pend === {}, "", " " <> ToString[{#["a"], #["b"]} & /@ pend]]];
  Do[chk["D3 " <> p <> ": Step 6 constant: Ebar_p < 3 < pi (so |Log rho_p| < pi and the lift integer is constant)", Ebar[p] < 3], {p, have}];
  Do[Print["  ", StringPadRight[p, 6], " the brief's design hypothesis Ebar_p <= 1/100: ", If[Ebar[p] <= 1/100, "holds", "DOES NOT HOLD (the margins above decide Step 5)"], " (Ebar_p = ", sfE[Ebar[p]], ")"], {p, have}];
  Print["  C pair (C-, C+, level 102): NOT decided here (the node agent's separation)"];
  Print["  STEP 5 (different levels) ", If[pend === {} && AllTrue[done, Ebar[#["a"]] + Ebar[#["b"]] < #["margin"] &], "ESTABLISHED for all 27 pairs for t >= " <> ToString[t0T], "NOT YET COMPLETE"],
   If[isMock, "   [MOCK RUN: a test of the script, not a proof]", ""]]];

section["D4  controls"];
Module[{a = First[encList], p, g, Ep, sv},
  p = a["cornerKey"]; g = cor[p]["g"]; Ep = a["Epoly"]; sv = First[userSym[Ep]];
  ctrl["D4: an Epoly with an extra term of order 2 g_b - 1 (" <> p <> ") is rejected", ! validEpoly[Ep + sv^(2 g - 1), g]];
  ctrl["D4: an Epoly with a negative coefficient (" <> p <> ": - s^(deg + 1) added) is rejected", ! validEpoly[Ep - sv^(Exponent[Ep, sv] + 1), g]]];
ctrl["D4: s0 = 82084/1000000 (below e^{-5/2}) is not certified for t0 = 5", ! s0Certified[5, 82084/1000000]];
Module[{pm = First[MinimalBy[mr["pairs"], #["margin"] &]], Ebad},
  Ebad = Join[AssociationThread[cornerNames, ConstantArray[0, 8]], Ebar];
  Ebad[pm["a"]] = pm["margin"]/2; Ebad[pm["b"]] = pm["margin"]/2;
  ctrl["D4: with Ebar = margin/2 on both corners of the smallest margin (" <> pm["a"] <> ", " <> pm["b"] <> ") the separation inequality fails (it is strict)", ! (Ebad[pm["a"]] + Ebad[pm["b"]] < pm["margin"])]];
summaryExit[];
