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
(* rep-c.wls -- agent w5-rep (E7 workflow 5, stage D part 2), 7 Oct 2026.  NUMERICAL SANITY CHECK (not part of any proof).
   At t = 8, 12, 20 and two split sets in W*: the obstacles from C1's first-order logarithms (ell1_b + 2 pi i (N_b + n); theta_b <= E_b is
   negligible here), the canonical strings of the certificate (defdata: start, bend list with sides, far end log 50 + Re ell_1' + i pi k0), and
   the representatives of data/rep.m (items, levels evaluated at the chosen S).  Machine precision (all distances involved are >= 1e-5).
     (N1) the items of every representative join up geometrically (each segment starts where the previous one ends);
     (N2) every obstacle other than the start and the C-turn lifts keeps a distance > 1e-6 (>> eps = 1e-8) from the representative;
     (N3) the closed curve  string (bends pushed off on their sides by arcs of radius eps)  +  vertical at X_far  +  reversed representative
          (C-turn folds with a full loop around the lift) has winding number 0 around every obstacle (the start excluded).
   Zero winding numbers are a NECESSARY condition for the homotopy of Step 1 (the proof is the region-by-region argument of the report).
   Controls: one run of a representative moved by one gap; one C-turn of a string turned the other way round. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "rep-lib.wl"}]];
Print["rep-c.wls  ", DateString[], "  ", $Version, "   (numerical sanity check)"];
rep = Global`pkgGet[FileNameJoin[{myDir, "data", "rep.m"}]];
dd = Global`pkgGet[proj <> "/work/route2e7/cert7/tracker/data/e7-defdata.m"];
trkOrd = dd["labels"];
obst[c_, n_, tv_] := N[enc["ell1"][c][tv] + 2 Pi I (NOf[c] + n)];
actIm[Y_, tv_] := If[Y[[2]] === None, N[Pi Y[[1]]], Im[obst[Y[[2]], (Y[[1]] - yOf[Y[[2]]])/2, tv]]];
arcPts[V_, uin_, uout_, side_, eps_] := Module[{a1 = Arg[-uin], a2 = Arg[uout], sw},
   sw = If[side == 1, Mod[a2 - a1, 2 Pi], -Mod[a1 - a2, 2 Pi]];
   If[Abs[sw] < 10^-12, sw = If[side == 1, 2 Pi, -2 Pi]];
   Table[V + eps Exp[I (a1 + sw j/48)], {j, 0, 48}]];
strOf[b_] := SelectFirst[dd["strings"], #["label"] === b &];
stringPts[b_, tv_, eps_, xfar_, flip_: None] := Module[{s = strOf[b], P0, verts, F, all, pts},
   P0 = obst[b, s["nStart"], tv];
   verts = Table[With[{v = s["canon"][[i]]}, {obst[trkOrd[[v[[1, 1]]]], v[[1, 2]], tv], If[flip === i, -v[[2]], v[[2]]]}], {i, Length[s["canon"]]}];
   F = N[Log[50] + Re[obst["1'", 0, tv]] + I Pi s["k0"]];
   all = Join[{P0}, verts[[All, 1]], {F}];
   pts = {P0};
   Do[Module[{V = verts[[i, 1]], uin = all[[i + 1]] - all[[i]], uout = all[[i + 2]] - all[[i + 1]]},
      pts = Join[pts, arcPts[V, uin/Abs[uin], uout/Abs[uout], verts[[i, 2]], eps]]], {i, Length[verts]}];
   Join[pts, {F, xfar + I Im[F]}]];
repSegs[b_, tv_, Sv_, eps_, xfar_, shiftRun_: None] := Module[{items = rep["strings"][b]["items"], P0, out = {}, xv, k = 0},
   P0 = obst[b, strOf[b]["nStart"], tv];
   xv[x_] := If[x === Infinity, xfar, N[(x /. Sv) tv]];
   Do[If[it["item"] === "seg", k++;
      AppendTo[out, Switch[it["kind"],
        "startRun", {P0, xv[it["to"]] + I Im[P0]},
        "run" | "bandRun", Module[{y = actIm[it["Y"], tv] + If[shiftRun === k, 2 N[Pi], 0]}, {xv[it["from"]] + I y, xv[it["to"]] + I y}],
        "vert", {xv[it["line"]] + I actIm[it["Y1"], tv], xv[it["line"]] + I actIm[it["Y2"], tv]},
        "atInfinity", {xfar + I actIm[it["Y1"], tv], xfar + I actIm[it["Y2"], tv]},
        "fold", Module[{V = obst["1", (it["Y"][[1]] - yOf["1"])/2, tv], x0 = xv[it["from"]]},
          Join[{x0 + I Im[V], V + eps}, arcPts[V, -1, 1, If[TrueQ[it["cw"]], -1, 1], eps], {V + eps, x0 + I Im[V]}]]]]], {it, items}];
   out];
joinGap[segs_] := Max[Table[Abs[Last[segs[[j]]] - First[segs[[j + 1]]]], {j, Length[segs] - 1}]];
winding[pts_, O_] := Module[{z = Append[pts, First[pts]] - O}, Round[Total[Arg[Rest[z]/Most[z]]]/(2 Pi)]];
segDist[a_, b_, p_] := Module[{d = b - a, u}, If[Abs[d] == 0, Abs[p - a], u = Clip[Re[(p - a) Conjugate[d]]/Abs[d]^2, {0, 1}]; Abs[a + u d - p]]];
polyDist[pts_, p_] := Min[Table[segDist[pts[[j]], pts[[j + 1]], p], {j, Length[pts] - 1}]];
flatPts[segs_] := Module[{f = Flatten[segs]}, Prepend[Select[Transpose[{Most[f], Rest[f]}], Abs[#[[1]] - #[[2]]] > 0 &][[All, 2]], First[f]]];

splitSets = <|"mid" -> {Global`S0 -> 102 + 5/12, Global`S1 -> 103 + 1/3, Global`S2 -> 104 + 1/2, Global`S3 -> 106, Global`S4 -> 108 + 1/2},
   "corner" -> {Global`S0 -> 102 + 1/4, Global`S1 -> 103 + 11/16, Global`S2 -> 105 - 1/4, Global`S3 -> 107 - 1/4, Global`S4 -> 110 - 1/4}|>;
eps = 10^-8;
allOK = True; contOK = True; distMin = Infinity; worst = {}; nW = 0;
Do[Module[{Sv = splitSets[sk], xfar, obsts},
   xfar = N[122 tv + 20];
   obsts = Flatten[Table[{c, n, obst[c, n, tv]}, {c, labels}, {n, -14, 14}], 1];
   Do[Module[{sP = stringPts[b, tv, eps, xfar], rSegs = repSegs[b, tv, Sv, eps, xfar], rP, closed, ws, P0, jg, dmin, foldLifts},
      jg = joinGap[rSegs]; If[jg > 10^-9, contOK = False; Print["  join gap ", b, " t = ", tv, " ", sk, ": ", jg]];
      rP = flatPts[rSegs]; P0 = First[sP];
      closed = Join[sP, Reverse[rP]];
      foldLifts = Union[Cases[rep["strings"][b]["items"], s_ /; s["item"] === "seg" && s["kind"] === "fold" :> (s["Y"][[1]] - yOf["1"])/2]];
      ws = Table[If[Abs[o[[3]] - P0] < 10^-9, "start", winding[closed, o[[3]]]], {o, obsts}]; nW += Length[ws];
      dmin = Min[Table[If[Abs[o[[3]] - P0] < 10^-9 || (o[[1]] === "1" && MemberQ[foldLifts, o[[2]]]), Infinity, polyDist[rP, o[[3]]]], {o, obsts}]];
      distMin = Min[distMin, dmin];
      With[{nz = Select[Transpose[{obsts[[All, 1]], obsts[[All, 2]], ws}], #[[3]] =!= "start" && #[[3]] != 0 &]},
       If[nz =!= {}, allOK = False; AppendTo[worst, {b, tv, sk, nz}]]]], {b, labels}];
   Print["  t = ", tv, ", split set ", sk, ": done; running minimum distance ", sci[distMin]]], {tv, {8, 12, 20}}, {sk, Keys[splitSets]}];
Print["  winding numbers computed: ", nW];
chk["(N1) the items of every representative join up geometrically (gap < 1e-9), at t = 8, 12, 20 and both split sets", contOK];
chk["(N2) every obstacle other than the start and the C-turn lifts keeps a distance > 1e-6 from the representative (min " <> sci[distMin] <> ")",
  distMin > 10^-6];
chk["(N3) the closed curve string + reversed representative has winding number 0 around every obstacle (start excluded), all 8 strings, t = 8, 12, 20, both split sets", allOK];
If[! allOK, Print["  nonzero windings: ", Short[worst, 20]]];
(* controls *)
Module[{tv = 12, Sv = splitSets["mid"], xfar, b = "2''", sP, rP, obsts, ws, segList, k},
  xfar = N[122 tv + 20];
  obsts = Flatten[Table[{c, n, obst[c, n, tv]}, {c, labels}, {n, -14, 14}], 1];
  segList = Select[rep["strings"][b]["items"], #["item"] === "seg" &];
  k = SelectFirst[Range[Length[segList]], segList[[#]]["kind"] === "run" && segList[[#]]["region"] == 2 &];
  sP = stringPts[b, tv, eps, xfar];
  rP = flatPts[repSegs[b, tv, Sv, eps, xfar, k]];
  ws = Table[If[Abs[o[[3]] - First[sP]] < 10^-9, 0, winding[Join[sP, Reverse[rP]], o[[3]]]], {o, obsts}];
  ctrl["(N3) is not vacuous: T[2''] with its first run in the region of E4&E5 (segment " <> ToString[k] <> ") moved up by one gap has a nonzero winding number around some obstacle (" <>
    ToString[Count[ws, w_ /; w != 0]] <> ")", Count[ws, w_ /; w != 0] > 0];
  rP = flatPts[repSegs[b, tv, Sv, eps, xfar]];
  sP = stringPts[b, tv, eps, xfar, 1];
  ws = Table[If[Abs[o[[3]] - First[sP]] < 10^-9, 0, winding[Join[sP, Reverse[rP]], o[[3]]]], {o, obsts}];
  ctrl["(N3) is not vacuous: T[2''] with its first bend (the C-turn at (1,4)) turned the other way round has a nonzero winding number around some obstacle (" <>
    ToString[Count[ws, w_ /; w != 0]] <> ")", Count[ws, w_ /; w != 0] > 0]];
summaryExit[];
