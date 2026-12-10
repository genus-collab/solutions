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
(* NOTE (added after run 1 of the flip mode, logs/v-thim-val-flip-t8-j8-run1.log; comment only, the code is as run): the PREDICTION of the flip
   mode below reads a reversed turning bend as the same loop in the other orientation; that premise is wrong -- in a taut string reversing the side
   of a turning bend replaces the near-full loop by the short arc (no loop) -- and its "changes at every h by > 100 x" criterion is too strict at
   h = -1/50 - i.  The thimbles integrated by run 1 are correct and are re-analysed with the events read off the arcs and the exact J^Z in
   v-flipcheck.wls (logs/v-flipcheck.log). *)
(* v-thim-val.wls -- agent v: validation of the thimble integrator and a test of the rules on strings they were not formulated on.
   Args: mode t jb [bends]
   mode "refine": the thimble of jb at t with refined parameters (precision 60, rhoT 3.4, 40 Gauss nodes) against the production value
     (precision 50, rhoT 2.6, 32 nodes; data/thim-t<t>-*-p50-r2.6-n32.m): the quadrature error estimate.
   mode "flip": for each listed bend index of the canonical string of jb, the thimble of the string with the SIDE of that bend reversed
     (the edges are unchanged; the path turns the other way around that obstacle).  Prediction of my bookkeeping engine (v-book.wl) for the
     modified string, on the skeleton derived at the same t: a U-turn or a C-turn reversed changes nothing (a full loop around a simple
     critical value is an involution); a pass reversed changes the gap of its passage.  Checks: |T_flip - V_flip|/|T_flip| is of the size of the
     canonical remainder (< 10 x the canonical one), and for the reversed passes |T_flip - T_canon| >> |T_canon - V_canon|.
   Writes data/val-<mode>-t<t>-j<jb>.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
myDir = DirectoryName[First[$ScriptCommandLine]];
args = Rest[$ScriptCommandLine];
mode = args[[1]]; tt = ToExpression[args[[2]]]; jb = ToExpression[args[[3]]];
bendsToFlip = If[Length[args] >= 4, ToExpression["{" <> args[[4]] <> "}"], {}];
Global`pkgGet[FileNameJoin[{myDir, "v-fib.wl"}]]; Global`pkgGet[FileNameJoin[{myDir, "v-thim.wl"}]]; Global`pkgGet[FileNameJoin[{myDir, "v-strings.wl"}]];
vCart = vCart; Global`pkgGet[FileNameJoin[{myDir, "v-book.wl"}]];
Off[N::precsm]; Off[General::munfl];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
Print["v-thim-val.wls  mode ", mode, "  t = ", tt, "  jb = ", jb, "  bends ", bendsToFlip, "   ", DateString[]];
od = Table[vOrbitData[i], {i, 7}];
hs = {-1/30, -1/50 + I/20, -1/25 - I/10, -1/50 - I};
labOrder = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};
prodFile = SelectFirst[Global`pkgFileNames["thim-t" <> ToString[tt] <> "-*-p50-r2.6-n32.m", FileNameJoin[{myDir, "data"}]],
   MemberQ[#["jb"] & /@ Global`pkgGet[#]["results"], jb] &];
prod = SelectFirst[Global`pkgGet[prodFile]["results"], #["jb"] == jb &];
Print["  production value from ", FileNameTake[prodFile], ": T = ", N[prod["T"], 12]];
(* the leading-term prediction of a row (6 point columns, c+, c-) *)
levPh = {{103, -137/24}, {105, -47/8}, {104, -137/24}, {110, -47/8}, {122, -6}, {107, -17/3}, {102, -67/12}};
Gp[h_] := {Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[3 h] Gamma[-4 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h]};
leadPred[row_, h_, t_] := Module[{q = Exp[I Pi h], H = HarmonicNumber[-1 - h], kap = Table[Exp[h (levPh[[e, 1]] t + I Pi levPh[[e, 2]])], {e, 7}], rr},
   rr = row /. qq -> q;
   Sum[rr[[p]] Gp[h][[p]] kap[[p]], {p, 6}] + kap[[7]] (rr[[7]] (t - I Pi/6 - 2 H) + rr[[8]] (t - I Pi/6 + 2 Pi I - 2 H))];
bkRow[s_] := Module[{L = vRefAt[tt], Nj, ev, r}, Nj = vBkN[L]; ev = vBkSkeleton[L, s, Nj]; r = vBkRun[ev];
   {Sign[r["gEnd"][[3]]] Join[r["row"], {r["cplus"], r["cminus"]}], r["gEnd"], ev}];
lab = vLabs[[jb]];
sCan = SelectFirst[vDef["strings"], #["jo"] == jb &];
{rowCan, gCan, evCan} = bkRow[sCan];
relCan = Table[Abs[prod["T"][[k]] - N[leadPred[rowCan, SetPrecision[hs[[k]], 40], tt], 40]]/Abs[prod["T"][[k]]], {k, 4}];
Print["  canonical string of ", lab, ": bookkeeping row ", InputForm[rowCan], ";  |T - V|/|T| = ", e2 /@ relCan];
out = <|"mode" -> mode, "t" -> tt, "jb" -> jb, "label" -> lab, "Tprod" -> prod["T"], "relCan" -> relCan|>;

If[mode === "refine",
  Module[{tdc, td, crits, res, d},
   tdc = vTData[tt, od, "Prec" -> 130]; td = vTData[tt, od, "Prec" -> 60];
   crits = vWithP[130, vCriticals[tdc, tt]];
   res = vThimble[td, crits, jb, hs, "RhoT" -> 3.4, "NGL" -> 40];
   Print["  refined run: ok ", res["ok"], ", nodes ", res["nodes"], " (production ", prod["nodes"], "), panels ", res["panels"], tm[]];
   d = Table[Abs[res["T"][[k]] - prod["T"][[k]]]/Abs[res["T"][[k]]], {k, 4}];
   Print["  |T_refined - T_production|/|T| at the four h: ", e2 /@ d];
   chk["refined (precision 60, rhoT 3.4, 40 nodes) and production thimbles of " <> lab <> " at t = " <> ToString[tt] <> " agree to 1e-20 relative", TrueQ[res["ok"]] && Max[d] < 10^-20];
   out = Join[out, <|"Tref" -> res["T"], "dev" -> d, "nodesRef" -> res["nodes"]|>]]];

If[mode === "flip",
  Module[{tdc, td, crits, var = {}},
   tdc = vTData[tt, od, "Prec" -> 110]; td = vTData[tt, od, "Prec" -> 50];
   crits = vWithP[110, vCriticals[tdc, tt]];
   Do[Module[{s2 = sCan, row2, g2, ev2, kind, res, rel2, chg, vtype},
      s2["canon"] = ReplacePart[sCan["canon"], {bi, 2} -> -sCan["canon"][[bi, 2]]];
      {row2, g2, ev2} = bkRow[s2];
      vtype = Module[{vEvs = Select[evCan, Lookup[#, "bend", 0] == bi &]},
        Which[vEvs === {}, "?", vEvs[[1]]["type"] === "Cturn", "C-turn", Lookup[vEvs[[1]], "vtype", ""] === "P", "pass", True, "U-turn"]];
      res = vThimble[td, crits, jb, hs, "Strings" -> ReplacePart[vDef["strings"], Position[vDef["strings"], sCan][[1]] -> s2]];
      If[! TrueQ[res["ok"]], Print["  bend ", bi, ": integration FAILED ", res["fail"]]; chk["flip " <> ToString[bi] <> " integrated", False],
       rel2 = Table[Abs[res["T"][[k]] - N[leadPred[row2, SetPrecision[hs[[k]], 40], tt], 40]]/Abs[res["T"][[k]]], {k, 4}];
       chg = Table[Abs[res["T"][[k]] - prod["T"][[k]]]/Abs[prod["T"][[k]]], {k, 4}];
       Print["  bend ", bi, " ", sCan["canon"][[bi]], " (", vtype, ") reversed: bookkeeping row ", If[Expand[row2 - rowCan] === Table[0, {8}], "UNCHANGED", InputForm[row2]],
        ";  |T_flip - T_canon|/|T_canon| = ", e2 /@ chg, ";  |T_flip - V_flip|/|T_flip| = ", e2 /@ rel2, ";  final root ", res["gamEnd"], tm[]];
       If[Expand[row2 - rowCan] === Table[0, {8}],
        chk["bend " <> ToString[bi] <> " (" <> vtype <> ") reversed: the bookkeeping predicts no change and the thimble is unchanged to 1e-20",
         Max[chg] < 10^-20],
        chk["bend " <> ToString[bi] <> " (" <> vtype <> ") reversed: the thimble changes (by more than 100 x the canonical remainder) and agrees with the bookkeeping prediction for the modified string to 10 x the canonical remainder",
         Min[chg/relCan] > 100 && Max[rel2/relCan] < 10]];
       AppendTo[var, <|"bend" -> bi, "vtype" -> vtype, "row" -> row2, "T" -> res["T"], "rel" -> rel2, "change" -> chg|>]]], {bi, bendsToFlip}];
   out = Join[out, <|"variants" -> var|>]]];
Global`pkgPut[out, FileNameJoin[{myDir, "data", "val-" <> mode <> "-t" <> ToString[tt] <> "-j" <> ToString[jb] <> ".m"}]];
Print[""]; Print["SUMMARY  checks: ", nPass, " passed, ", nFail, " failed; run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
