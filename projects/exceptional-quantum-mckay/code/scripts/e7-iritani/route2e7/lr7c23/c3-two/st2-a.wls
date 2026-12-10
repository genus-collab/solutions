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
(* st2-a.wls -- agent c3-two (E7 stage C3, the SECOND, INDEPENDENT implementation): certificate of the stability conditions
   (A), (B0), (B1) including every own-start pair, and (B2), of the eight canonical strings, for ALL t >= 5, under the hypothesis
   N = (5,4,4,0,4,4,4,4) (tracker order) and the C1 enclosure lemma.
   Arguments: T1 (default 12): the cover is the half-unit pieces of [5, T1] (bisected up to 4 times where needed) and the tail box
   of all t >= T1.  Second argument "noctl" skips the controls (development only).
   Inputs (read only): the certified defdata file (strings), the C1 exact enclosure file, LR7/a1's corner table, LR7/b's skeleton and
   event table (expected signs), the C1 numerical truth (sanity only).  Writes data/stab-two-T<T1>.m in this folder. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "st2-lib.wl"}]];
argv = Rest[$ScriptCommandLine];
T1 = If[Length[argv] >= 1, ToExpression[argv[[1]]], 12];
doCtl = ! (Length[argv] >= 2 && argv[[2]] === "noctl");
Print["st2-a.wls  ", DateString[], "  ", $Version, "   T1 = ", T1, "   controls: ", doCtl];

(* ============================== S0 inputs ============================== *)
section["S0  inputs and their hashes"];
check["defdata file is the certified one (sha256 371b13bb...)", sha256[fDef] === shaDef];
check["C1 exact enclosure file is the assembled one (sha256 01c527bf...)", sha256[fEnc] === shaEnc];
Print["  sha256 skeleton ", sha256[fSkel], "\n  sha256 events   ", sha256[fEv], "\n  sha256 corners  ", sha256[fCor], "\n  sha256 truth    ", sha256[fTruth]];
defd = Global`pkgGet[fDef];
corT = Global`pkgGet[fCor]["corners"];
check["T1 is an integer or half-integer >= 8", (IntegerQ[2 T1]) && T1 >= 8];

(* ============================== S1 library sanity (numerical, not certificates) ============================== *)
section["S1  library sanity (numerical containment at 100 digits; NOT certificates)"];
inI[x_Interval, v_] := Min[x] <= v <= Max[x];
inR[{a_, b_}, z_] := inI[a, Re[z]] && inI[b, Im[z]];
check["pi, log 2, log 3, log 5 enclosures contain the 100-digit values, widths < 2^-195",
  inI[piIv, N[Pi, 100]] && inI[lg2Iv, N[Log[2], 100]] && inI[lg3Iv, N[Log[3], 100]] && inI[lg5Iv, N[Log[5], 100]] &&
   Max[Max[#] - Min[#] & /@ {piIv, lg2Iv, lg3Iv, lg5Iv}] < 2^-195];
check["phase table: rectangle k contains e^{i pi k/24} (k = 0..47), widths < 2^-190",
  AllTrue[Range[0, 47], inR[phTab[[# + 1]], N[Exp[I Pi #/24], 100]] &] && Max[Flatten[Map[Max[#] - Min[#] &, phTab, {2}]]] < 2^-190];
check["e^{-x} enclosures contain the 100-digit values (x = 5/2, 11/4, 6, 10, 0)",
  AllTrue[{5/2, 11/4, 6, 10, 0}, inI[expNeg[#], N[Exp[-#], 100]] &]];
check["g(z) = Log(1+z)/z enclosure contains the value at z = (3 - 2i)/40", inR[gRect[cPt[(3 - 2 I)/40]], N[Log[1 + (3 - 2 I)/40]/((3 - 2 I)/40), 100]]];
psiNum[j_, t_] := Module[{sv = Exp[-t/2], c},
   c = cQ[[j]] /. {qv[k_] :> Exp[I Pi marks[[k]]/24] sv^(2 ddv[[k]]), rr -> Exp[I Pi/12] sv};
   N[Log[1 + c] + If[model[[j]] === "C", 2 Log[1 + sigC[[j]] Exp[I Pi/12] sv], 0], 100]];
check["H_j rectangles on the point s = e^{-5} contain psi_j(10)/s^{o_j} for all eight labels",
  AllTrue[Range[8], Function[j, Module[{sI = expNeg[5]}, inR[Hrect[j, sI], psiNum[j, 10]/N[Exp[-5], 100]^oo[[j]]]]]]];

(* ============================== S2 data ============================== *)
section["S2  data: typed constants against the C1 file and LR7/a1's corner table; the strings"];
bd = encData["bounds"];
check["C1 file: tracker order and corners = mine", encData["trackerOrder"] === labs && (bd[#]["corner"] & /@ labs) === corn];
check["C1 file: levels, phases (phaseOverPi) = mine", (bd[#]["level"] & /@ labs) === Lv && (bd[#]["phaseOverPi"] & /@ labs) === phq];
check["C1 file: log lambda*_can = l_j + i pi arg_j exactly at the arm corners (exp of the real part and the imaginary part), 2 Log(1 + sigma r) at C",
  AllTrue[Range[8], Function[j, Module[{ll = bd[labs[[j]]]["logLamStarCan"]},
     If[model[[j]] === "C", ll === 2 Log[1 + sigC[[j]] Global`r],
      Simplify[Exp[ll - I Pi argq[[j]]] == 2^lvec[[j, 1]] 3^lvec[[j, 2]] 5^lvec[[j, 3]]] && Simplify[Im[ll] == Pi argq[[j]]]]]]]];
check["C1 file: first corrections c_b = mine (Qv -> qv, r -> rr), and g_b", AllTrue[Range[8],
   Expand[(bd[labs[[#]]]["c"] /. {Global`Qv -> qv, Global`r -> rr}) - cQ[[#]]] === 0 &] && (bd[#]["g"] & /@ labs) === {2, 5/2, 5, 5/2, 7, 6, 3, 2}];
check["C1 file: c_b along the path (cAlongPathS) = my terms coef e^{i pi q} s^e", AllTrue[Range[8], Function[j,
    Simplify[ExpToTrig[Expand[bd[labs[[j]]]["cAlongPathS"] - Total[Map[#[[1]] Exp[I Pi #[[2]]] Global`s^#[[3]] &, cTerms[[j]]]]]]] === 0]]];
check["o_j = (2, 1, 6, 1, 8, 10, 4, 2); every E_j has non-negative rational coefficients and exponents >= 2 g_j >= o_j",
  oo === {2, 1, 6, 1, 8, 10, 4, 2} && AllTrue[Range[8], Function[j, AllTrue[epRules[[j]],
      (#[[1, 1]] >= 2 bd[labs[[j]]]["g"] >= oo[[j]] && (Head[#[[2]]] === Integer || Head[#[[2]]] === Rational) && #[[2]] >= 0) &]]]];
check["C1 file: the ell1 Functions agree with my positions at t = 7 (60 digits; sanity of the transcription)",
  AllTrue[Range[8], Function[j, Module[{t = 7, sv = Exp[-7/2], mine},
     mine = Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi (phq[[j]] + argq[[j]]) + psiNum[j, 7];
     Abs[N[bd[labs[[j]]]["ell1"][t] - mine, 60]] < 10^-50]]]];
check["LR7/a1 corner table: label, level, phaseOverPi, lambda*, c, N (= the hypothesis) and tracker index agree",
  AllTrue[Range[8], Function[j, Module[{cr = corT[corn[[j]]]},
     cr["label"] === labs[[j]] && cr["level"] === Lv[[j]] && cr["phaseOverPi"] === phq[[j]] && cr["N"] === hypN[[j]] && cr["trackerIndex"] === j &&
      Expand[(cr["c"] /. {Global`Qv -> qv, Global`r -> rr}) - cQ[[j]]] === 0 &&
      If[model[[j]] === "C", Expand[cr["lamStar"] - (1 + sigC[[j]] Global`r)^2] === 0, cr["lamStar"] === (-1)^argq[[j]] 2^lvec[[j, 1]] 3^lvec[[j, 2]] 5^lvec[[j, 3]]]]]]];
yv0 = Table[yOf[j], {j, 8}];
Print["  y_j = phase + arg + 2 N_j (units of pi): ", Thread[labs -> yv0]];
check["all y_j and k0 lie in (1/24) Z", AllTrue[yv0, IntegerQ[24 #] &]];
strs = Map[KeyTake[#, {"label", "jo", "nStart", "k0", "canon"}] &, defd["strings"]];
check["defdata: labels = mine; eight strings, in tracker order, jo = index; canonFrom = 5/4",
  defd["labels"] === labs && Length[strs] == 8 && strs[[All, "label"]] === labs && strs[[All, "jo"]] === Range[8] && defd["canonFrom"] === 5/4];
vids[sr_] := Join[{{sr["jo"], sr["nStart"]}}, sr["canon"][[All, 1]], {{"far", sr["k0"]}}];
Do[Print["  T[", sr["label"], "] k0 = ", sr["k0"], ":  ", StringRiffle[Map[idStr, vids[sr]], " "], "   sides ", sr["canon"][[All, 2]]], {sr, strs}];
nBends = Total[Length /@ strs[[All, "canon"]]];
check["70 bends, 78 edges", nBends == 70 && Total[Length[vids[#]] - 1 & /@ strs] == 78];

(* ============================== S3 the bookkeeping skeleton and the event table ============================== *)
section["S3  LR7/b's skeleton (b-skeleton.txt) and event table (b-events.txt): parse and check against the strings"];
parseSkelLine[line_] := Module[{lab, rest, toks, st, edges = {}, vtx = {}, ok = True, m},
   {lab, rest} = StringSplit[line, ": ", 2];
   toks = StringTrim /@ StringSplit[rest, "|"];
   m = StringCases[toks[[1]], RegularExpression["^start \\((.+?),(-?\\d+)\\) (\\S+) k=(-?\\d+) (in|out)$"] :> {"$1", "$2", "$3", "$4", "$5"}];
   If[Length[m] != 1, Return[$Failed]];
   st = {m[[1, 1]], ToExpression[m[[1, 2]]], m[[1, 3]], ToExpression[m[[1, 4]]], m[[1, 5]]};
   If[toks[[-1]] =!= "far" || EvenQ[Length[toks]], Return[$Failed]];
   Do[If[OddQ[i],
      m = StringCases[toks[[i]], RegularExpression["^\\((.+?),(-?\\d+)\\)([+-]) (\\S+) k=(-?\\d+) (\\S+)$"] :> {"$1", "$2", "$3", "$4", "$5", "$6"}];
      If[Length[m] != 1, ok = False, AppendTo[vtx, {m[[1, 1]], ToExpression[m[[1, 2]]], If[m[[1, 3]] === "+", 1, -1], m[[1, 4]], ToExpression[m[[1, 5]]], m[[1, 6]]}]],
      m = StringCases[toks[[i]], RegularExpression["^(up|dn)(?: \\[(.*)\\])?$"] :> {"$1", "$2"}];
      If[Length[m] != 1, ok = False, AppendTo[edges, {If[m[[1, 1]] === "up", 1, -1],
         Map[Module[{pq = StringSplit[#, ":"]}, {pq[[1]], ToExpression[pq[[2]]]}] &, StringSplit[m[[1, 2]]]]}]]], {i, 2, Length[toks] - 1}];
   If[! ok, Return[$Failed]];
   <|"label" -> lab, "start" -> st, "edges" -> edges, "vtx" -> vtx|>];
parseSkel[text_] := Map[parseSkelLine, Select[StringTrim /@ StringSplit[text, "\n"], # =!= "" &]];
labIdx = AssociationThread[labs -> Range[8]];
skelText = Global`pkgImport[fSkel, "Text"];
toTracker[raw_] := If[! FreeQ[raw, $Failed] || Sort[raw[[All, "label"]]] =!= Sort[labs], $Failed, Table[SelectFirst[raw, #["label"] === labs[[i]] &], {i, 8}]];
skelRaw = parseSkel[skelText];
Print["  skeleton lines in the file's order: ", If[FreeQ[skelRaw, $Failed], skelRaw[[All, "label"]], "parse failure"]];
skel = toTracker[skelRaw];
check["skeleton: eight lines parsed, one per label; reordered into tracker order", skel =!= $Failed && Length[skel] == 8 && skel[[All, "label"]] === labs];
skelOK[sk_, sr_] := Module[{ids = vids[sr], j0 = sr["jo"]},
   sk["start"][[1]] === labs[[j0]] && sk["start"][[2]] === sr["nStart"] && MemberQ[{skelCorn[[j0]], corn[[j0]]}, sk["start"][[3]]] && sk["start"][[4]] === sr["nStart"] + hypN[[j0]] &&
    Length[sk["vtx"]] == Length[sr["canon"]] && Length[sk["edges"]] == Length[sr["canon"]] + 1 &&
    AllTrue[Range[Length[sr["canon"]]], Function[i, Module[{v = sk["vtx"][[i]], cn = sr["canon"][[i]]},
       KeyExistsQ[labIdx, v[[1]]] && labIdx[v[[1]]] === cn[[1, 1]] && v[[2]] === cn[[1, 2]] && v[[3]] === cn[[2]] &&
        v[[4]] === skelCorn[[cn[[1, 1]]]] && v[[5]] === cn[[1, 2]] + hypN[[cn[[1, 1]]]]]]]];
check["skeleton = the canonical strings: starts (label, n, corner, local lift k = n + N), every vertex (label, n, side, corner, k = n + N), edge count",
  AllTrue[Range[8], skelOK[skel[[#]], strs[[#]]] &]];
(* the leading-order geometry of the edges: crossing lists must be exactly the corner levels strictly between, in the order met *)
cornLevelOrder[a_, b_] := Module[{dir = cmpRe[b, a], js},
   js = Select[Range[8], cmpRe[{#, 0}, a] == dir && cmpRe[{#, 0}, b] == -dir &];
   js = SortBy[js, Function[j, dir {Lv[[j]], N[lvec[[j]] . Log[{2., 3., 5.}]]}]];
   {dir, skelCorn[[js]]}];
edgeGeo = Table[Module[{ids = vids[strs[[i]]]}, Table[cornLevelOrder[ids[[e]], ids[[e + 1]]], {e, Length[ids] - 1}]], {i, 8}];
check["skeleton: every edge's direction (up/dn) = sign Re(B - A) at leading order, and its crossing list = the corners strictly between, in order",
  AllTrue[Range[8], Function[i, AllTrue[Range[Length[skel[[i]]["edges"]]], Function[e,
      skel[[i]]["edges"][[e, 1]] === edgeGeo[[i, e, 1]] && skel[[i]]["edges"][[e, 2]][[All, 1]] === edgeGeo[[i, e, 2]]]]]]];
skelStats = Module[{vt = Flatten[skel[[All, "vtx"]], 1]},
   <|"crossings" -> Total[Length /@ Flatten[skel[[All, "edges"]][[All, All, 2]], 1]], "vertices" -> Length[vt], "types" -> Tally[vt[[All, 6]]]|>];
Print["  skeleton: ", skelStats];
check["skeleton totals as LR7/b states: 261 crossings, 70 vertices (29 C-turns incl. 1 clockwise and 7 hairpins, 26 U-turns incl. 1 hairpin, 15 passes)",
  skelStats["crossings"] == 261 && skelStats["vertices"] == 70 &&
   Sort[skelStats["types"]] === Sort[{{"pass", 15}, {"U-turn", 25}, {"U-turn(hairpin)", 1}, {"Cturn", 21}, {"Cturn(cw)", 1}, {"Cturn(hairpin)", 7}}]];
(* the event table *)
evText = Global`pkgImport[fEv, "Text"];
evRows = Select[Map[StringSplit, StringSplit[evText, "\n"]], Length[#] >= 5 && StringMatchQ[#[[2]], DigitCharacter ..] && KeyExistsQ[labIdx, #[[1]]] &&
     MemberQ[{"crossing", "Uturn", "pass", "Cturn", "Cturn(cw)", "start(out)", "start(in)"}, #[[3]]] &];
evCross[lab_] := Map[{#[[4]], ToExpression[StringDrop[#[[5]], 2]], #[[6]]} &, Select[evRows, #[[1]] === lab && #[[3]] === "crossing" &]];
skCross[i_] := Flatten[Map[Function[ed, Map[{evCorn[[First[Flatten[Position[skelCorn, #[[1]]]]]]], #[[2]], If[ed[[1]] == 1, "up", "down"]} &, ed[[2]]]], skel[[i]]["edges"]], 1];
evVtx[lab_] := Flatten[Map[Function[row, StringCases[StringRiffle[row, " "], RegularExpression["\\((\\S+?),(-?\\d+)\\)([+-])"] :> {"$1", "$2", "$3"}]], Select[evRows, #[[1]] === lab &]], 1];
check["event table: per string, the crossing events (corner, gap, direction) = the skeleton's crossing lists, in order (261 in all)",
  AllTrue[Range[8], evCross[labs[[#]]] === skCross[#] &] && Total[Length[evCross[#]] & /@ labs] == 261];
check["event table: per string, the vertices with sides = the skeleton's, in order",
  AllTrue[Range[8], Function[i, Map[{#[[1]], ToExpression[#[[2]]], If[#[[3]] === "+", 1, -1]} &, evVtx[labs[[i]]]] === skel[[i]]["vtx"][[All, 1 ;; 3]]]]];

(* ============================== S4 my enumeration of the conditions ============================== *)
section["S4  enumeration: (B1) pairs in the Im windows (leading Im within 2 pi of the edge's leading Im range), own starts INCLUDED; (B2); (A); (B0)"];
classify[o_, a_, b_] := Module[{dir = cmpRe[b, a], rA = cmpRe[o, a], rB = cmpRe[o, b]},
   Which[dir == 0, "degenerate edge",
    rA == 0, If[leadY[o] == leadY[a], "plateau@A", "same-level@A"],
    rB == 0, If[leadY[o] == leadY[b], "plateau@B", "same-level@B"],
    rA == dir && rB == -dir, "crossing",
    rA == -dir, "far-behind",
    True, "far-beyond"]];
enumPairs[] := Flatten[Table[Module[{sr = strs[[i]], ids, st},
     ids = vids[sr]; st = {sr["jo"], sr["nStart"]};
     Table[Module[{a = ids[[e]], b = ids[[e + 1]], ylo, yhi, cands},
       {ylo, yhi} = MinMax[{leadY[a], leadY[b]}];
       cands = Flatten[Table[{j, n}, {j, 8}, {n, Ceiling[(ylo - 2 - yOf[j])/2], Floor[(yhi + 2 - yOf[j])/2]}], 1];
       cands = Select[cands, # =!= a && # =!= b &];
       Map[<|"si" -> i, "string" -> sr["label"], "edge" -> e, "A" -> a, "B" -> b, "O" -> #, "start" -> (# === st), "cls" -> classify[#, a, b]|> &, cands]],
      {e, Length[ids] - 1}]], {i, 8}], 2];
pairs = enumPairs[];
Print["  (edge, obstacle) pairs: ", Length[pairs], ";  by class: ", Tally[pairs[[All, "cls"]]]];
startPairs = Select[pairs, #["start"] &];
Print["  pairs whose obstacle is the string's OWN START (edges not ending at it): ", Length[startPairs], ";  by class: ", Tally[startPairs[[All, "cls"]]]];
check["no degenerate edge (A and B of every edge have different leading Re); the own start is never an end point of an edge other than the first",
  FreeQ[pairs[[All, "cls"]], "degenerate edge"] && AllTrue[strs, Function[sr, ! MemberQ[Rest[vids[sr]], {sr["jo"], sr["nStart"]}]]]];
Print["  own-start pairs inside the windows: ", Length[startPairs], " (an own start outside a window is excluded by the window lemma, S6, like every other obstacle)"];

(* expected signs.  crossing: READ FROM THE SKELETON (gap of the corner of O on this edge, local lift k = n + N, A1/A3 gap g between
   the lifts g-1 and g, A2 gap g between g and g+1, sign = edge direction x (above ? +1 : -1));
   same-level: DERIVED (skeleton direction x sign of the lift difference);
   plateau (C pairs): READ FROM THE SKELETON (vertex type C-turn: the partner is behind the vertex for both legs, (S3); the starts, (S4));
   far-behind / far-beyond: DERIVED (f < 0 / f > l at leading order). *)
skelEdge[p_] := skel[[p["si"]]]["edges"][[p["edge"]]];
skelVtxOf[p_, which_] := Module[{sk = skel[[p["si"]]], idx = If[which === "A", p["edge"] - 1, p["edge"]]},
   If[idx == 0, {"start", sk["start"]}, If[idx > Length[sk["vtx"]], {"far"}, {"vtx", sk["vtx"][[idx]]}]]];
crossSign[p_] := Module[{ed = skelEdge[p], j = p["O"][[1]], ent, g, k, above},
   ent = Select[ed[[2]], #[[1]] === skelCorn[[j]] &];
   If[Length[ent] != 1, Return[0]];
   g = ent[[1, 2]]; k = p["O"][[2]] + hypN[[j]];
   above = If[model[[j]] === "A2", k >= g + 1, k >= g];
   ed[[1]] If[above, 1, -1]];
expect[p_] := Module[{cl = p["cls"], ed = skelEdge[p]},
   Switch[cl,
    "crossing", <|"rel" -> "c", "sg" -> crossSign[p], "src" -> "skeleton (crossing gap)"|>,
    "same-level@A", <|"rel" -> "c", "sg" -> ed[[1]] Sign[leadY[p["O"]] - leadY[p["A"]]], "src" -> "derived (lift order, skeleton direction)"|>,
    "same-level@B", <|"rel" -> "c", "sg" -> ed[[1]] Sign[leadY[p["O"]] - leadY[p["B"]]], "src" -> "derived (lift order, skeleton direction)"|>,
    "plateau@A", Module[{v = skelVtxOf[p, "A"]},
     Which[v[[1]] === "vtx" && StringStartsQ[v[[2, 6]], "Cturn"] && v[[2, 4]] === "C+", <|"rel" -> "fb", "sg" -> -1, "src" -> "skeleton (C-turn, (S3): behind)"|>,
      v[[1]] === "start" && v[[2, 3]] === "C+", <|"rel" -> "fb", "sg" -> -1, "src" -> "skeleton (start of 1, (S4): behind)"|>,
      v[[1]] === "start" && v[[2, 3]] === "C-", <|"rel" -> "c", "sg" -> ed[[1]], "src" -> "skeleton (start of 4, (S4): above the first edge)"|>,
      True, <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]],
    "plateau@B", Module[{v = skelVtxOf[p, "B"]},
     If[v[[1]] === "vtx" && StringStartsQ[v[[2, 6]], "Cturn"] && v[[2, 4]] === "C+", <|"rel" -> "fa", "sg" -> 1, "src" -> "skeleton (C-turn, (S3): beyond)"|>,
      <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]],
    "far-behind", <|"rel" -> "fb", "sg" -> -1, "src" -> "derived (foot behind)"|>,
    "far-beyond", <|"rel" -> "fa", "sg" -> 1, "src" -> "derived (foot beyond)"|>,
    _, <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]];
expTab = Association[Map[{#["string"], #["edge"], #["O"]} -> expect[#] &, pairs]];      (* frozen before any control *)
check["every (B1) pair has a definite expected relation and sign", AllTrue[Values[expTab], #["sg"] != 0 && #["rel"] =!= "?" &]];
crossPairs = Select[pairs, #["cls"] === "crossing" &];
check["every crossing pair has exactly one skeleton entry for its corner on its edge",
  AllTrue[crossPairs, Length[Select[skelEdge[#][[2]], Function[en, en[[1]] === skelCorn[[#["O"][[1]]]]]]] == 1 &]];
check["every skeleton crossing entry has crossing pairs (every corner crossed has at least one lift in the window)",
  AllTrue[Range[8], Function[i, AllTrue[Range[Length[skel[[i]]["edges"]]], Function[e,
      Sort[skel[[i]]["edges"][[e, 2]][[All, 1]]] === Sort[Union[skelCorn[[#["O"][[1]]]] & /@ Select[crossPairs, #["si"] == i && #["edge"] == e &]]]]]]]];
(* comparison with MY leading-order analysis (a check of the reading, not the source of the signs): the t-coefficient of c *)
leadC1[p_] := Module[{a = p["A"], b = p["B"], o = p["O"]},
   (leadY[o] - leadY[a]) (leadRe[b][[1]] - leadRe[a][[1]]) - (leadRe[o][[1]] - leadRe[a][[1]]) (leadY[b] - leadY[a])];
c1zero = Select[crossPairs, leadC1[#] == 0 &];
mismC = Select[crossPairs, Sign[leadC1[#]] != expTab[{#["string"], #["edge"], #["O"]}]["sg"] &];
check["all crossings regular at leading order (t-coefficient C1 != 0), and the skeleton's sides = sign C1 on all " <> ToString[Length[crossPairs]] <> " crossing pairs (mismatches " <> ToString[Length[mismC]] <> ")",
  c1zero === {} && mismC === {}];
If[mismC =!= {}, Print["  MISMATCH: ", Take[{#["string"], #["edge"], idStr[#["O"]], leadC1[#], expTab[{#["string"], #["edge"], #["O"]}]["sg"]} & /@ mismC, UpTo[20]]]];
platPairs = Select[pairs, StringStartsQ[#["cls"], "plateau"] &];
Print["  plateau pairs: ", Length[platPairs], "  ", Tally[Map[{#["cls"], expTab[{#["string"], #["edge"], #["O"]}]["rel"]} &, platPairs]]];
check["plateau pairs = the C partners: 29 C-turn vertices x 2 legs + the starts of 1 and 4 = 60, all of labels {1, 4}",
  Length[platPairs] == 60 && AllTrue[platPairs, MemberQ[{2, 4}, #["O"][[1]]] &]];
Print["  start pairs: ", Map[{"T[" <> #["string"] <> "] e" <> ToString[#["edge"]], idStr[#["O"]], #["cls"], expTab[{#["string"], #["edge"], #["O"]}]["sg"]} &, startPairs]];
(* (B2) *)
turns = Flatten[Table[Module[{sr = strs[[i]], ids}, ids = vids[sr];
     Table[If[ids[[k]] =!= ids[[k + 2]], <|"si" -> i, "string" -> sr["label"], "bend" -> k, "P" -> ids[[k]], "V" -> ids[[k + 1]], "W" -> ids[[k + 2]],
        "side" -> skel[[i]]["vtx"][[k, 3]], "sideCanon" -> sr["canon"][[k, 2]]|>, Nothing], {k, Length[sr["canon"]]}]], {i, 8}], 1];
hairpins = Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[If[ids[[k]] === ids[[k + 2]], {strs[[i]]["label"], k, idStr[ids[[k + 1]]]}, Nothing], {k, Length[strs[[i]]["canon"]]}]], {i, 8}], 1];
Print["  hairpins (structural, turning angle pi): ", hairpins];
check["62 non-hairpin bends, 8 hairpins (7 at (1,1) between two visits of (1',-2); (2,0) in T[1']); skeleton sides = canonical sides",
  Length[turns] == 62 && Length[hairpins] == 8 && Count[hairpins, {_, _, "(1,1)"}] == 7 && MemberQ[hairpins, {"1'", _, "(2,0)"}] &&
   AllTrue[turns, #["side"] === #["sideCanon"] &]];
(* comparison with MY leading-order analysis (a check, not the source): T = pi (T1 t + T0) + ..., T1 = (yW - yV)(LV - LP) - (yV - yP)(LW - LV) *)
turnT1[r_] := (leadY[r["W"]] - leadY[r["V"]]) (leadRe[r["V"]][[1]] - leadRe[r["P"]][[1]]) - (leadY[r["V"]] - leadY[r["P"]]) (leadRe[r["W"]][[1]] - leadRe[r["V"]][[1]]);
check["every non-hairpin turn has T1 != 0 (no bounded turn) and sign T1 = the skeleton's side (62 of 62)",
  AllTrue[turns, turnT1[#] != 0 && Sign[turnT1[#]] == #["side"] &]];
Print["  smallest |T1| / (|W - V| |V - P|) leading angle coefficient (angle ~ pi T1/(dL0 dL1 t)): ",
  nd[Min[Map[Abs[turnT1[#]]/(Max[1, Abs[leadRe[#["W"]][[1]] - leadRe[#["V"]][[1]]]] Abs[leadRe[#["V"]][[1]] - leadRe[#["P"]][[1]]]) &, turns]], 4]];
(* (A) *)
lead0 = Table[Hrect[j, ptI[0]], {j, 8}];      (* H_j(0): rectangles of the leading coefficients *)
Apairs = Flatten[Table[If[a < b, {a, b}, Nothing], {a, 8}, {b, 8}], 1];
Ainfo = Map[Function[ab, Module[{a = ab[[1]], b = ab[[2]], yd, n, mq, sg, src, lim},
     yd = yOf[a] - yOf[b];
     If[Abs[FractionalPart[yd/2]] == 1/2, Print["tie in n_ab"]; Abort[]];
     n = Round[yd/2]; mq = yd - 2 n;
     If[mq != 0, sg = Sign[mq]; src = "derived (leading arguments differ by " <> ToString[mq, InputForm] <> " pi)",
      lim = Which[oo[[a]] < oo[[b]], lead0[[a, 2]], oo[[a]] > oo[[b]], -lead0[[b, 2]], True, lead0[[a, 2]] - lead0[[b, 2]]];
      sg = Which[Min[lim] > 0, 1, Max[lim] < 0, -1, True, 0];
      src = "derived (first corrections: Im of the leading s-term, rigorous interval, " <> ToString[nd[(Min[lim] + Max[lim])/2, 6]] <> ")"];
     <|"a" -> a, "b" -> b, "n" -> n, "mq" -> mq, "sg" -> sg, "src" -> src|>]], Apairs];
check["(A): 28 pairs, no tie in n_ab, definite expected signs; the pairs with y_a - y_b in 2Z are exactly (2, 2'), (4, 1), (3', 3)",
  Length[Ainfo] == 28 && AllTrue[Ainfo, #["sg"] != 0 &] && Sort[Map[labs[[{#["a"], #["b"]}]] &, Select[Ainfo, #["mq"] == 0 &]]] === Sort[{{"2", "2'"}, {"4", "1"}, {"3'", "3"}}]];
Print["  (A) exponentially small pairs: ", Map[{labs[[#["a"]]], labs[[#["b"]]], "n = " <> ToString[#["n"]], "sign " <> ToString[#["sg"]], #["src"]} &, Select[Ainfo, #["mq"] == 0 &]]];
(* (B0): expected signs from C1's certified order by modulus *)
ordM = encData["orderByModulus"];
posM = AssociationThread[ordM -> Range[8]];
B0info = Map[Function[ab, Module[{a = ab[[1]], b = ab[[2]]}, <|"a" -> a, "b" -> b, "sg" -> Sign[posM[labs[[a]]] - posM[labs[[b]]]]|>]], Apairs];
check["(B0): C1's order by modulus {4, 1, 3, 3', 2, 2'', 2', 1'} agrees with the levels on all 27 different-level pairs; the C pair 4 < 1 also by the first corrections",
  ordM === {"4", "1", "3", "3'", "2", "2''", "2'", "1'"} && AllTrue[B0info, Lv[[#["a"]]] == Lv[[#["b"]]] || #["sg"] == Sign[Lv[[#["a"]]] - Lv[[#["b"]]]] &] &&
   Module[{cp = SelectFirst[B0info, Lv[[#["a"]]] == Lv[[#["b"]]] &], lim}, lim = lead0[[2, 1]] - lead0[[4, 1]];
    labs[[{cp["a"], cp["b"]}]] === {"4", "1"} && cp["sg"] == -1 && Max[lim] < 0]];

(* ============================== S5 the conditions, compiled ============================== *)
section["S5  the conditions and their exact normalisation"];
mkAlt[rel_, expr_, sg_] := <|"rel" -> rel, "sg" -> sg, "cm" -> compileM[expr]|>;
b1Alts[p_, ex_] := Module[{o = p["O"], a = p["A"], b = p["B"]},
   Switch[ex["rel"],
    "c", {mkAlt["c", mC[o, a, b], ex["sg"]]},
    "fb", If[StringStartsQ[p["cls"], "far"], {mkAlt["fb", mFb[o, a, b], -1], mkAlt["c", mC[o, a, b], 0], mkAlt["fa", mFa[o, a, b], 1]}, {mkAlt["fb", mFb[o, a, b], -1]}],
    "fa", If[StringStartsQ[p["cls"], "far"], {mkAlt["fa", mFa[o, a, b], 1], mkAlt["c", mC[o, a, b], 0], mkAlt["fb", mFb[o, a, b], -1]}, {mkAlt["fa", mFa[o, a, b], 1]}]]];
buildConds[] := Module[{cs = {}},
   Do[Module[{ex = expTab[{p["string"], p["edge"], p["O"]}]},
      AppendTo[cs, <|"kind" -> "B1", "class" -> p["cls"], "start" -> p["start"],
        "key" -> {"B1", p["string"], p["edge"], idLab[p["A"]], idLab[p["B"]], idLab[p["O"]]},
        "id" -> "T[" <> p["string"] <> "] e" <> ToString[p["edge"]] <> " " <> idStr[p["A"]] <> "->" <> idStr[p["B"]] <> " / " <> idStr[p["O"]],
        "rel" -> ex["rel"], "sg" -> ex["sg"], "src" -> ex["src"], "obj" -> p, "alts" -> b1Alts[p, ex]|>]], {p, pairs}];
   Do[AppendTo[cs, <|"kind" -> "B2", "class" -> "turn", "start" -> False, "key" -> {"B2", r["string"], r["bend"], idLab[r["V"]]},
       "id" -> "T[" <> r["string"] <> "] bend " <> ToString[r["bend"]] <> " at " <> idStr[r["V"]], "rel" -> "T", "sg" -> r["side"], "src" -> "skeleton (side)", "obj" -> r,
       "alts" -> {mkAlt["T", mT[r["P"], r["V"], r["W"]], r["side"]]}|>], {r, turns}];
   Do[Module[{a = ai["a"], b = ai["b"], expr},
      expr = (posP[{a, 0}] - posP[{b, 0}])[[2]] - 2 pp ai["n"];
      AppendTo[cs, <|"kind" -> "A", "class" -> If[ai["mq"] == 0, "exp-small", "bounded"], "start" -> False, "key" -> {"A", labs[[{a, b}]], "m"},
        "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (m)", "rel" -> "m", "sg" -> ai["sg"], "src" -> ai["src"], "obj" -> ai, "alts" -> {mkAlt["m", expr, ai["sg"]]}|>];
      AppendTo[cs, <|"kind" -> "A", "class" -> If[ai["mq"] == 0, "exp-small (2pi side)", "bounded (2pi side)"], "start" -> False, "key" -> {"A", labs[[{a, b}]], "2pi-|m|"},
        "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (2pi - |m|)", "rel" -> "mu", "sg" -> 1, "src" -> ai["src"], "obj" -> ai, "alts" -> {mkAlt["mu", 2 pp - ai["sg"] expr, 1]}|>]], {ai, Ainfo}];
   Do[Module[{a = bi["a"], b = bi["b"]},
      AppendTo[cs, <|"kind" -> "B0", "class" -> If[Lv[[a]] == Lv[[b]], "C pair", "levels"], "start" -> False, "key" -> {"B0", labs[[{a, b}]]},
        "id" -> "Re " <> labs[[a]] <> " - " <> labs[[b]], "rel" -> "Re", "sg" -> bi["sg"], "src" -> "C1 order by modulus", "obj" -> bi,
        "alts" -> {mkAlt["Re", (posP[{a, 0}] - posP[{b, 0}])[[1]], bi["sg"]]}|>]], {bi, B0info}];
   cs];
tc0 = AbsoluteTime[];
conds = buildConds[];
Print["  ", Length[conds], " conditions built and compiled in ", Round[AbsoluteTime[] - tc0, 0.1], " s:  ", Tally[Map[{#["kind"], #["class"]} &, conds]]];
check["every margin compiles to an exact normalised sum of t^p s^q times polynomials in the atoms (q = 0 only with p <= 0)",
  AllTrue[Flatten[conds[[All, "alts"]]], #["cm"]["ok"] && AllTrue[#["cm"]["terms"], Function[tm, tm[[2]] > 0 || tm[[1]] <= 0]] &]];
check["(B1) count = pairs, (B2) 62, (A) 56, (B0) 28; the keys are distinct",
  Count[conds, _?(#["kind"] === "B1" &)] == Length[pairs] && Count[conds, _?(#["kind"] === "B2" &)] == 62 &&
   Count[conds, _?(#["kind"] === "A" &)] == 56 && Count[conds, _?(#["kind"] === "B0" &)] == 28 && DuplicateFreeQ[conds[[All, "key"]]]];
Print["  weights (k, m) of the primary relations: ", Tally[Map[{#["alts"][[1, "cm", "k"]], #["alts"][[1, "cm", "m"]]} &, conds]]];
Print["  largest tail exponent ratio p/q (p > 0): ", Max[Append[Flatten[Map[Function[tm, If[tm[[1]] > 0, tm[[1]]/tm[[2]], Nothing]], Flatten[Map[#["cm"]["terms"] &, Flatten[conds[[All, "alts"]]]], 1]]], 0]]];

(* ============================== S6 the window lemma ============================== *)
section["S6  window lemma (certified): obstacles outside the windows are off the edges for all t >= 5"];
bxAll = mkBox[5, Infinity];       (* all t >= 5 *)
dSup = Table[rUp[bxAll["shi"]^oo[[j]] cAbsUp[{dx[j], dy[j]} /. bxAll["vals"]]], {j, 8}];
Print["  sup_{t >= 5} |d_j| <= ", Thread[labs -> nd[dSup, 4]]];
minOut = Min[Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[Module[{ylo, yhi},
       {ylo, yhi} = MinMax[{leadY[ids[[e]]], leadY[ids[[e + 1]]]}];
       Table[Module[{nlo = Ceiling[(ylo - 2 - yOf[j])/2], nhi = Floor[(yhi + 2 - yOf[j])/2]},
         Min[ylo - (yOf[j] + 2 (nlo - 1)), (yOf[j] + 2 (nhi + 1)) - yhi]], {j, 8}]], {e, Length[ids] - 1}]], {i, 8}]]];
check["every lift outside the windows has leading Im at least " <> ToString[minOut, InputForm] <> " pi (> 2 pi) away from the edge's leading Im range, and " <>
   ToString[minOut, InputForm] <> " pi - 2 max_j sup|d_j| > 0 (certified); the far end has no Im deviation",
  minOut > 2 && Min[piIv] minOut - 2 Max[dSup] > 0];

classKey0[c_] := {c["kind"], c["class"]};
If[Length[argv] >= 2 && argv[[2]] === "probe",
  section["PROBE (development only, no verdict): the cover on a sample of 150 conditions"];
  SeedRandom[7];
  Module[{smp = RandomSample[Range[Length[conds]], Min[150, Length[conds]]], t0 = AbsoluteTime[], rr},
   rr = Table[certCover[conds[[i]], T1, 4], {i, smp}];
   Print["  sample time ", Round[AbsoluteTime[] - t0, 0.1], " s for ", Length[smp], " conditions; with failures: ", Count[rr, _?(#["fails"] =!= {} || ! #["tail"]["ok"] &)]];
   Print["  failed: ", Select[Transpose[{conds[[smp, "id"]], rr}], #[[2, "fails"]] =!= {} || ! #[[2, "tail", "ok"]] &][[All, 1]]];
   Print["  min lb by class in the sample: ", Map[{#[[1, 1]], nd[Min[#[[All, 2]]], 4]} &, GatherBy[Transpose[{classKey0 /@ conds[[smp]], Map[Min[Append[#["pieces"][[All, 4]], #["tail"]["lb"]]] &, rr]}], First]]]];
  Print["PROBE ONLY: no verdict"]; Exit[2]];

(* ============================== S7 the cover ============================== *)
section["S7  certification on the half-unit pieces of [5, " <> ToString[T1] <> "] (bisection <= 4) and on the tail box t >= " <> ToString[T1]];
tc0 = AbsoluteTime[];
res = Table[certCover[c, T1, 4], {c, conds}];
Print["  certification time ", Round[AbsoluteTime[] - tc0, 0.1], " s;  boxes built: ", Length[DownValues[mkBox]] - 1];
nFailP = Total[Length /@ res[[All, "fails"]]];
check["every condition is certified on every piece of [5, " <> ToString[T1] <> "] (" <> ToString[Total[Length /@ res[[All, "pieces"]]]] <> " pieces; failed pieces " <> ToString[nFailP] <> ")", nFailP == 0];
If[nFailP > 0, Print["  FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "fails"]], 5]} &, Select[Transpose[{conds, res}], #[[2, "fails"]] =!= {} &]], UpTo[30]]]];
check["for every condition the certified pieces tile [5, " <> ToString[T1] <> "] exactly", AllTrue[res, tilesQ[#["pieces"], 5, T1] &]];
check["every condition is certified on the tail box (all t >= " <> ToString[T1] <> ")", AllTrue[res, #["tail"]["ok"] &]];
If[! AllTrue[res, #["tail"]["ok"] &], Print["  TAIL FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "tail", "lb"]], 5]} &, Select[Transpose[{conds, res}], ! #[[2, "tail", "ok"]] &]], UpTo[30]]]];
check["every fixed-sign condition is certified with its expected relation and sign (no fallback used)",
  AllTrue[Transpose[{conds, res}], Function[cr, Length[cr[[1, "alts"]]] > 1 || (AllTrue[cr[[2, "pieces"]], #[[5]] === cr[[1, "rel"]] && #[[6]] == cr[[1, "sg"]] &] && cr[[2, "tail", "rel"]] === cr[[1, "rel"]])]]];
farUse = Tally[Flatten[Map[Join[#[[2, "pieces"]][[All, 5]], {#[[2, "tail", "rel"]]}] &, Select[Transpose[{conds, res}], Length[#[[1, "alts"]]] > 1 &]]]];
Print["  far pairs: relations used on the pieces and tails ", farUse];
classKey[c_] := Which[c["kind"] === "B1" && c["start"], {"B1", c["class"], "own start"}, True, {c["kind"], c["class"]}];
Print["  per class: number, max depth, min certified lower bound of sign*F over the pieces in [5, 6], over all pieces, and on the tail:"];
classRows = Map[Function[k, Module[{sel = Select[Transpose[{conds, res}], classKey[#[[1]]] === k &], lb56, lbAll, lbT, dep},
     lb56 = Min[Flatten[Map[Select[#[[2, "pieces"]], Function[pc, pc[[2]] <= 6]][[All, 4]] &, sel]]];
     lbAll = Min[Flatten[Map[#[[2, "pieces"]][[All, 4]] &, sel]]];
     lbT = Min[Map[#[[2, "tail", "lb"]] &, sel]];
     dep = Max[Flatten[Map[#[[2, "pieces"]][[All, 3]] &, sel]]];
     Print["    ", StringPadRight[StringRiffle[k, " / "], 40], StringPadLeft[ToString[Length[sel]], 5], "  depth ", dep, "   [5,6] ", nd[lb56, 4], "   all ", nd[lbAll, 4], "   tail ", nd[lbT, 4]];
     <|"class" -> k, "number" -> Length[sel], "depth" -> dep, "lb56" -> Floor[lb56 10^8]/10^8, "lbAll" -> Floor[lbAll 10^8]/10^8, "lbTail" -> Floor[lbT 10^8]/10^8|>]], Union[classKey /@ conds]];
worst = Take[SortBy[Map[{Min[#[[2, "pieces"]][[All, 4]]], #[[1, "id"]], #[[2, "pieces"]][[First[Ordering[#[[2, "pieces"]][[All, 4]], 1]], {1, 2}]]} &, Transpose[{conds, res}]], First], 8];
Print["  the eight smallest certified normalised margins: ", Map[{nd[#[[1]], 4], #[[2]], #[[3]]} &, worst]];
(* information for the comparison of the two implementations (not part of the certificate's logic): for the (B1) pairs certified by a
   foot relation (far pairs, C partners), is the sign of the crossing function c ALSO certified, constant on every half-unit piece and the tail? *)
cAlsoSign[c_] := Module[{p = c["obj"], alt, sg},
   alt = mkAlt["c", mC[p["O"], p["A"], p["B"]], 0];
   sg = Append[Table[certBox[<|"alts" -> {alt}|>, mkBox[g, g + 1/2]]["sg"], {g, 5, T1 - 1/2, 1/2}], certBox[<|"alts" -> {alt}|>, mkBox[T1, Infinity]]["sg"]];
   If[Length[Union[sg]] == 1 && First[sg] != 0, First[sg], 0]];
cInfo = Table[If[conds[[i, "kind"]] === "B1" && conds[[i, "rel"]] =!= "c", cAlsoSign[conds[[i]]], Missing["c is the relation"]], {i, Length[conds]}];
Print["  foot-relation pairs whose c sign is also certified everywhere (+1/-1) or not (0): ",
  Tally[Map[{#[[1, "class"]], #[[2]]} &, Select[Transpose[{conds, cInfo}], ! MissingQ[#[[2]]] &]]]];

(* ============================== S8 numerical sanity at the truth times ============================== *)
section["S8  numerical sanity (NOT a certificate): C1's 400-digit roots at t = 5, 6, 8, 10, 15, 20"];
truth = Global`pkgGet[fTruth];
trueEll[t_] := Table[Module[{u = truth["u"][t][corn[[j]]], e1 = bd[labs[[j]]]["ell1"][t]}, N[e1 + 2 Pi I hypN[[j]] + Log[u Exp[-e1]], 80]], {j, 8}];
boxAt[t_] := If[t >= T1, mkBox[T1, Infinity], mkBox[Floor[2 t]/2, Floor[2 t]/2 + 1/2]];
relUsedAt[i_, t_] := Module[{hit},
   If[t >= T1, {res[[i, "tail", "rel"]], res[[i, "tail", "sg"]]},
    hit = SelectFirst[res[[i, "pieces"]], #[[1]] <= t <= #[[2]] &]; {hit[[5]], hit[[6]]}]];
directVal[c_, rel_, ells_, posN_] := Module[{o = c["obj"]},
   Switch[c["kind"],
    "B1", Module[{zo = posN[o["O"]], za = posN[o["A"]], zb = posN[o["B"]]},
     Switch[rel, "c", Im[(zo - za) Conjugate[zb - za]], "fb", Re[(zo - za) Conjugate[zb - za]], "fa", Re[(zo - zb) Conjugate[zb - za]]]],
    "B2", Im[(posN[o["W"]] - posN[o["V"]]) Conjugate[posN[o["V"]] - posN[o["P"]]]],
    "A", Module[{m = Im[ells[[o["a"]]] - ells[[o["b"]]]] - 2 Pi o["n"]}, If[rel === "m", m, 2 Pi - o["sg"] m]],
    "B0", Re[ells[[o["a"]]] - ells[[o["b"]]]]]];
Module[{bad = {}, nOK = 0, badD = {}, maxRel = 0, nVal = 0},
  Do[Module[{ells = trueEll[t], sv = N[Exp[-t/2], 80], Dn, bx = boxAt[t], posN},
     Dn = Table[(ells[[j]] - (Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi yOf[j]))/sv^oo[[j]], {j, 8}];
     If[! AllTrue[Range[8], inI[dx[#] /. bx["vals"], Re[Dn[[#]]]] && inI[dy[#] /. bx["vals"], Im[Dn[[#]]]] &], AppendTo[badD, t]];
     posN[{j_Integer, n_Integer}] := ells[[j]] + 2 Pi I n;
     posN[{"far", k0_Integer}] := Log[50] + Re[ells[[5]]] + I Pi k0;
     Do[Module[{c = conds[[i]], used = relUsedAt[i, t], okI = True},
        Do[Module[{cm = a["cm"], direct, Fv, Fi},
           direct = N[directVal[c, a["rel"], ells, posN]/(t^cm["k"] sv^cm["m"]), 40];
           Fv = N[numCM[cm, t, sv, Dn], 40]; Fi = evalCM[cm, bx]; nVal++;
           maxRel = Max[maxRel, Abs[Fv - direct]/Max[10^-30, Abs[direct]]];
           If[! (inI[Fi, Fv] && Abs[Fv - direct] <= 10^-30 (1 + Abs[direct])), okI = False];
           If[a["rel"] === used[[1]] && ! (used[[2]] Fv > 0), okI = False]], {a, c["alts"]}];
        If[okI, nOK++, AppendTo[bad, {t, c["id"], used}]]], {i, Length[conds]}]], {t, {5, 6, 8, 10, 15, 20}}];
  (* resolving power of the comparison: one compiled margin with ONE coefficient changed by a relative 10^-25 must be flagged *)
  If[doCtl, Module[{t = 10, ells = trueEll[10], sv = N[Exp[-5], 80], Dn, posN, c = conds[[1]], cm, cmBad, d1, d2},
     Dn = Table[(ells[[j]] - (Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi yOf[j]))/sv^oo[[j]], {j, 8}];
     posN[{j_Integer, n_Integer}] := ells[[j]] + 2 Pi I n; posN[{"far", k0_Integer}] := Log[50] + Re[ells[[5]]] + I Pi k0;
     cm = c["alts"][[1, "cm"]]; cmBad = cm; cmBad["terms"] = MapAt[(1 + 10^-25) # &, cm["terms"], {1, 3}];
     d1 = Abs[N[numCM[cm, t, sv, Dn] - directVal[c, c["alts"][[1, "rel"]], ells, posN]/(t^cm["k"] sv^cm["m"]), 40]];
     d2 = Abs[N[numCM[cmBad, t, sv, Dn] - directVal[c, c["alts"][[1, "rel"]], ells, posN]/(t^cm["k"] sv^cm["m"]), 40]];
     control["the compiled-versus-direct comparison resolves a relative change 10^-25 of one coefficient (" <> c["id"] <> ": deviation " <> nd[d1, 3] <> " -> " <> nd[d2, 3] <> ")",
      d1 <= 10^-30 (1 + Abs[N[numCM[cm, t, sv, Dn], 40]]) && d2 > 10^-30 (1 + Abs[N[numCM[cm, t, sv, Dn], 40]])]]];
  check["the true D_j at t = 5, 6, 8, 10, 15, 20 lie in the box rectangles (D = (ell - L t - l - i pi y)/s^o)", badD === {}];
  check["at t = 5, 6, 8, 10, 15, 20, for all " <> ToString[Length[conds]] <> " conditions (" <> ToString[nVal] <> " relation values): compiled value = direct value (max rel. dev. " <>
     nd[maxRel, 3] <> "), inside the box interval, and the relation used by the certificate there has the certified sign", bad === {}];
  If[bad =!= {}, Print["  BAD: ", Take[bad, UpTo[12]]]]];

(* ============================== S9 controls ============================== *)
If[doCtl,
section["S9  controls (each must be detected)"];
bx1 = mkBox[5, 11/2]; bxT = mkBox[T1, Infinity];
fixedQ[c_] := Length[c["alts"]] == 1 && c["alts"][[1, "sg"]] != 0;
flipC[c_] := Join[c, <|"alts" -> Map[Join[#, <|"sg" -> -#["sg"]|>] &, c["alts"]]|>];
fixedConds = Select[conds, fixedQ];
Module[{n1 = Count[fixedConds, _?(certBox[flipC[#], bx1]["ok"] &)], nT = Count[fixedConds, _?(certBox[flipC[#], bxT]["ok"] &)]},
  control["all " <> ToString[Length[fixedConds]] <> " fixed-sign conditions with the sign FLIPPED are refused on [5, 11/2] (" <> ToString[n1] <> " accepted) and on the tail (" <> ToString[nT] <> " accepted)", n1 == 0 && nT == 0]];
Module[{farC = Select[conds, Length[#["alts"]] > 1 &], prim, n1, nT},
  prim[c_] := <|"alts" -> {Join[c["alts"][[1]], <|"sg" -> -c["alts"][[1, "sg"]]|>]}|>;
  n1 = Count[farC, _?(certBox[prim[#], bx1]["ok"] &)]; nT = Count[farC, _?(certBox[prim[#], bxT]["ok"] &)];
  control["all " <> ToString[Length[farC]] <> " far pairs with the foot relation REVERSED (f > 0 behind, f < l beyond; no other alternative) are refused on [5, 11/2] (" <>
    ToString[n1] <> " accepted) and on the tail (" <> ToString[nT] <> " accepted)", Length[farC] > 0 && n1 == 0 && nT == 0]];
Module[{degen, nOk, bx0},
  noPsi = True; bx0 = mkBoxRaw[5, 11/2]; noPsi = False;
  degen = Select[conds, MemberQ[{"plateau@A", "plateau@B", "exp-small", "C pair"}, #["class"]] &];
  nOk = Count[degen, _?(certBox[#, bx0]["ok"] &)];
  control["with psi omitted (D = enclosure error only) none of the " <> ToString[Length[degen]] <> " degenerate conditions (60 plateau pairs, 3 exp-small pairs, the C pair) is certified on [5, 11/2] (" <> ToString[nOk] <> " certified)",
   Length[degen] == 64 && nOk == 0]];
Module[{save = cQ, bxW, sel, nRef},
  cQ[[8]] = qv[1]/2 + 2 qv[2]; cQ[[1]] = 3 qv[1]/2; setCTerms[];          (* first corrections of 3 (E2&E1) and 2 (p1) with the WRONG sign *)
  bxW = mkBoxRaw[5, 11/2];
  sel = Select[conds, MemberQ[{{"A", {"2", "2'"}, "m"}, {"A", {"3'", "3"}, "m"}}, #["key"]] &];
  nRef = Count[sel, _?(! certBox[#, bxW]["ok"] &)];
  cQ = save; setCTerms[];
  control["with the first corrections of 2 and 3 of the wrong sign, the exp-small pairs (2, 2') and (3', 3) are refused on [5, 11/2] (" <> ToString[nRef] <> " of " <> ToString[Length[sel]] <> ")", Length[sel] == 2 && nRef == 2]];
check["first corrections restored", cTerms === Table[cTermsOf[cQ[[j]]], {j, 8}] && oo === {2, 1, 6, 1, 8, 10, 4, 2}];
Module[{sub, nRef},
  curN = hypN; curN[[6]] += 1;                                                    (* the lift of 2'' shifted by one *)
  sub = Select[pairs, (#["O"][[1]] === 6 || #["A"][[1]] === 6 || #["B"][[1]] === 6) && ! StringStartsQ[#["cls"], "far"] &];
  nRef = Count[sub, _?(Function[p, Module[{ex = expTab[{p["string"], p["edge"], p["O"]}], cm},
        cm = compileM[Switch[ex["rel"], "c", mC[p["O"], p["A"], p["B"]], "fb", mFb[p["O"], p["A"], p["B"]], "fa", mFa[p["O"], p["A"], p["B"]]]];
        ! (lbOf[evalCM[cm, bx1], ex["sg"]] > 0)]])];
  curN = hypN;
  control["with the lift of 2'' shifted by one (N_2'' = 5), some of the " <> ToString[Length[sub]] <> " (edge, obstacle) sides involving 2'' are refused with the frozen signs (" <> ToString[nRef] <> " refused)", nRef > 0]];
check["N restored", curN === hypN];
Module[{txt2, sk2, saveSkel = skel, chg, nRef},
  txt2 = StringReplace[skelText, "1: start (1,0) C+ k=0 out | up [E21:0 " -> "1: start (1,0) C+ k=0 out | up [E21:1 "];   (* one gap of the skeleton changed *)
  sk2 = toTracker[parseSkel[txt2]]; skel = sk2;
  chg = Select[crossPairs, crossSign[#] != expTab[{#["string"], #["edge"], #["O"]}]["sg"] &];
  nRef = Count[chg, _?(Function[p, ! (lbOf[evalCM[compileM[mC[p["O"], p["A"], p["B"]]], bx1], crossSign[p]] > 0)])];
  skel = saveSkel;
  control["with one skeleton gap changed (T[1] edge 1, E21:0 -> E21:1), the changed expected sides (" <> ToString[Length[chg]] <> ") are all refused on [5, 11/2] (" <> ToString[nRef] <> ")",
   Length[chg] >= 1 && nRef == Length[chg]]];
Module[{sel, nRef},
  sel = Select[conds, MemberQ[{"plateau@A", "plateau@B"}, #["class"]] && MemberQ[{"fa", "fb"}, #["rel"]] &];
  nRef = Count[sel, _?(Function[c, Module[{p = c["obj"], alt},
        alt = If[c["rel"] === "fb", mkAlt["fa", mFa[p["O"], p["A"], p["B"]], 1], mkAlt["fb", mFb[p["O"], p["A"], p["B"]], -1]];
        ! certBox[<|"alts" -> {alt}|>, bx1]["ok"]]])];
  control["the C-turn partner relations swapped (behind <-> beyond) are refused on [5, 11/2] for all " <> ToString[Length[sel]] <> " (" <> ToString[nRef] <> ")", Length[sel] == 59 && nRef == 59]];
Module[{minOut0},
  minOut0 = Min[Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[Module[{ylo, yhi},
         {ylo, yhi} = MinMax[{leadY[ids[[e]]], leadY[ids[[e + 1]]]}];
         Table[Module[{nlo = Ceiling[(ylo - yOf[j])/2], nhi = Floor[(yhi - yOf[j])/2]},
           Min[ylo - (yOf[j] + 2 (nlo - 1)), (yOf[j] + 2 (nhi + 1)) - yhi]], {j, 8}]], {e, Length[ids] - 1}]], {i, 8}]]];
  control["with windows of width 0 the exclusion inequality is NOT certified (min distance " <> ToString[minOut0, InputForm] <> " pi < 2 max sup|d|)", ! (Min[piIv] minOut0 - 2 Max[dSup] > 0)]];
Module[{pc = res[[1, "pieces"]]}, control["the tiling test detects a removed piece", tilesQ[pc, 5, T1] && ! tilesQ[Delete[pc, Ceiling[Length[pc]/2]], 5, T1]]];
];

(* ============================== S10 the data file ============================== *)
section["S10  data file"];
rd8[x_] := Floor[x 10^8]/10^8;
outF = FileNameJoin[{myDir, "data", "stab-two-T" <> ToString[T1] <> ".m"}];
Global`pkgPut[<|"note" -> "agent c3-two (E7 stage C3, second independent implementation), st2-a.wls: certified stability conditions (A), (B0), (B1) incl. every own-start pair, (B2) for all t >= 5, under N = (5,4,4,0,4,4,4,4) (tracker order) and the C1 enclosure lemma. Cover: half-unit pieces of [5, T1] (bisected up to 4 times) + the tail box t >= T1. Margins normalised by the dominant monomial t^k s^m. lb = certified lower bound of sign*F (rounded down to 1e-8).",
   "T1" -> T1, "hypN" -> Thread[labs -> hypN], "inputs" -> <|"defdata" -> sha256[fDef], "enclosures" -> sha256[fEnc], "skeleton" -> sha256[fSkel], "events" -> sha256[fEv], "corners" -> sha256[fCor]|>,
   "canonicalForm" -> "B1: {\"B1\", string, edge index (1 = from the start), A, B, obstacle} with ids {label, n} or {\"far\", k0}; B2: {\"B2\", string, bend index, vertex}; A: {\"A\", {a, b} (tracker order), \"m\" | \"2pi-|m|\"}; B0: {\"B0\", {a, b}}",
   "relations" -> "c = Im[(O-A) conj(B-A)]; fb = Re[(O-A) conj(B-A)] (foot); fa = Re[(O-B) conj(B-A)] (foot minus length); T = Im[(W-V) conj(V-P)]; m = Im(ell_a - ell_b) - 2 pi n_ab; mu = 2 pi - sg m; Re = Re(ell_a - ell_b). Required: sg * relation > 0.",
   "conditions" -> Table[Module[{c = conds[[i]], r = res[[i]], pcs = res[[i, "pieces"]]},
      <|"key" -> c["key"], "kind" -> c["kind"], "class" -> c["class"], "start" -> c["start"], "relation" -> c["rel"], "expectedSign" -> c["sg"], "signSource" -> c["src"],
        "weight" -> {c["alts"][[1, "cm", "k"]], c["alts"][[1, "cm", "m"]]},
        "minLB" -> rd8[Min[pcs[[All, 4]]]], "minLBpiece" -> pcs[[First[Ordering[pcs[[All, 4]], 1]], {1, 2}]], "minLB56" -> rd8[Min[Select[pcs, #[[2]] <= 6 &][[All, 4]]]],
        "tailLB" -> rd8[r["tail", "lb"]], "maxDepth" -> Max[pcs[[All, 3]]], "relationsUsed" -> Union[Append[pcs[[All, 5]], r["tail", "rel"]]],
        "cSign" -> If[c["kind"] =!= "B1", Missing["not B1"], If[c["rel"] === "c", c["sg"], cInfo[[i]]]],
        "leadingForm" -> ToString[Total[Map[If[#[[1]] == 0 && #[[2]] == 0, #[[3]], 0] &, c["alts"][[1, "cm", "terms"]]]], InputForm],
        "allPiecesAndTailCertified" -> (r["fails"] === {} && r["tail", "ok"] && tilesQ[pcs, 5, T1])|>], {i, Length[conds]}],
   "classes" -> classRows, "dSup" -> Thread[labs -> Map[rUp[#] &, dSup]], "windowMinOut" -> minOut,
   "pairsBySet" -> Map[{#["string"], #["edge"], idLab[#["O"]], #["cls"]} &, pairs]|>, outF];
Print["  wrote ", outF];
finish[];
