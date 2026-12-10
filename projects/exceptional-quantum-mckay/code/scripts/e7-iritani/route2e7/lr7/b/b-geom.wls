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
(* b-geom.wls -- agent b (E7 large radius, stage B), 6 Oct 2026.
   The LARGE-t GEOMETRY of the eight canonical strings of E7 (independent of h), as numerical INPUT for the bookkeeping (to be certified in stage C).
   Inputs (read only): the certificate's definitions data work/route2e7/cert7/tracker/data/e7-defdata.m (labels in tracker order, canonical bend lists,
   start lifts nStart, far-end heights k0, and "ref" = track7's continued logs ell_b(t) = log|u_b| + i arg_b at 792 samples, t in [1e-4, 20]);
   a1's corner table E7LR/a1/e7-corners.m (corner of each label, levels, phases, canonical log lambda*, lift offsets N_b).
   Obstacle j:n = ell_j + 2 pi i n (j = tracker index 1..8 = labels 2, 4, 2', 1, 1', 2'', 3', 3).  Far end F = log 50 + max_j Re ell_j + i pi k0.
   G0  corner data; the lift offsets N_j re-derived from the ref table at t = 10, 15, 20 (integers).
   G1  at every ref sample with 6 <= t <= 20: every canonical bend list is TAUT (turn x side > 0, a hairpin counted as pi); the far-end label is
       unique (p6); no obstacle crosses an edge between consecutive samples (side of every obstacle whose projection lies inside an edge is constant);
       the combinatorial fingerprint (bends, crossing lift intervals of every corner level, vertex types) is the same at all samples.
   G2  the event skeleton at t = 10, 15, 20: start (corner, local lift k = nStart + N, outward/inward, rotation sense), crossings (corner, gap, direction)
       with margins, vertices (C-turn / U-turn / pass, local lift, side); the plateau partners at the C-turns and starts.
   G3  the limit t -> infinity from the asymptotic positions ell_j ~ L_j t + log|lambda*_j| + i (pi phase_j + Im log lambda*_j + 2 pi N_j):
       every crossing classified as regular / degenerate at order 1/t (side from the 1/t term) / degenerate to all orders; compared with G2.
   Controls: a flipped first bend is not taut; a shifted lift changes the fingerprint; a wrong lift offset fails G0; the far end with k0 + 2 changes
   the last vertex type or gap.
   Writes data/b-geom.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
f4[x_] := ToString[NumberForm[N[x], {8, 4}]];
ts[x_] := ToString[x, InputForm];
proj = Global`pkgVProj;
me = (Global`pkgVSP <> "/e7lr");
Print["b-geom.wls  ", DateString[], "  ", $Version];

dd = Global`pkgGet[proj <> "/work/route2e7/cert7/tracker/data/e7-defdata.m"];
labs = dd["labels"]; ref = dd["ref"]; strs = dd["strings"];
a1 = Global`pkgGet[me <> "/a1/e7-corners.m"];
chk["tracker order of the certificate data = a1's tracker order {2, 4, 2', 1, 1', 2'', 3', 3}", labs === a1["trackerOrder"] === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}];
cname = Table[a1["cornerOfLabel"][labs[[j]]], {j, 8}];
crec = Table[a1["corners"][cname[[j]]], {j, 8}];
lev = #["level"] & /@ crec; phs = #["phaseOverPi"] & /@ crec; typ = #["model"] & /@ crec; Nj = #["N"] & /@ crec;
llsCan = #["logLamStarCan"] & /@ crec;                                     (* contains the symbol r for C+- *)
imLS = Table[If[typ[[j]] === "C", 0, Im[llsCan[[j]]]], {j, 8}];             (* Im log lambda*_can (C: 2 Im Log(1 -+ r) -> 0) *)
reLS = Table[If[typ[[j]] === "C", 0, Re[llsCan[[j]]]], {j, 8}];             (* log |lambda*| *)
section["G0  corner data (a1) per tracker index"];
Do[Print["  j=", j, "  label ", StringPadRight[labs[[j]], 3], " corner ", StringPadRight[cname[[j]], 6], " model ", typ[[j]], "  level ", lev[[j]], "  phase/pi ", ts[phs[[j]]],
   "  log lambda*_can ", ts[llsCan[[j]]], "  N ", Nj[[j]]], {j, 8}];
chk["levels {105, 102, 110, 102, 122, 107, 104, 103} and types {A2, C, A2, C, A3, A1, A1, A1} in tracker order",
  lev === {105, 102, 110, 102, 122, 107, 104, 103} && typ === {"A2", "C", "A2", "C", "A3", "A1", "A1", "A1"}];
rowAt[t_] := SelectFirst[ref, #[[1]] >= t - 10^-9 &];
NjOf[L_, t_] := Table[(Im[L[[j]]] - Pi phs[[j]] - imLS[[j]])/(2 Pi), {j, 8}];
Module[{dev = {}, ok = True},
  Do[Module[{row = rowAt[tt], v}, v = NjOf[row[[2]], row[[1]]];
     AppendTo[dev, Max[Abs[v - Nj]]];
     If[Round[v] =!= Nj, ok = False]], {tt, {10, 15, 20}}];
  Print["  max |N_j(t) - N_j| at t = 10, 15, 20: ", e2 /@ dev, " (for C the deviation is 2 Im Log(1 -+ r)/(2 pi) = O(e^{-t/2}))"];
  chk["the lift offsets N_j = (Im ell_j - pi phase_j - Im log lambda*_j)/(2 pi) of the ref table are the integers of a1's table at t = 10, 15, 20 (within 1e-2)",
   ok && Max[dev] < 10^-2]];
ctrl["a wrong lift offset (N of p6 = 3) is rejected by the same test", Module[{v = NjOf[rowAt[20][[2]], 20]}, Round[v] =!= ReplacePart[Nj, 5 -> 3]]];

(* ---------------------------------------------------------------- analysis of one string at one t ---------------------------------------------------------------- *)
obsPos[L_, {j_, n_}] := L[[j]] + 2 Pi I n;
kOf[{j_, n_}] := n + Nj[[j]];
gapOf[j_, nBelow_] := If[typ[[j]] === "A2", nBelow + Nj[[j]], nBelow + Nj[[j]] + 1];   (* A2: between o_k and o_{k+1} is gap k; A1/A3: gap k+1 *)
analyse[L_, s_, sideOverride_: None, k0Override_: None] := Module[{ids, sides, k0, far, pts, nb, turns, edges, verts, start, minTurn, cAt},
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   sides = Join[{0}, If[sideOverride === None, s["canon"][[All, 2]], sideOverride]];
   k0 = If[k0Override === None, s["k0"], k0Override];
   far = Log[50] + Max[Re[L]] + I Pi k0;
   pts = Append[Table[obsPos[L, id], {id, ids}], far];
   nb = Length[ids];
   turns = Table[If[i < nb && ids[[i - 1]] === ids[[i + 1]], Pi, Arg[(pts[[i + 1]] - pts[[i]])/(pts[[i]] - pts[[i - 1]])]], {i, 2, nb}];
   minTurn = If[nb >= 2, Min[turns sides[[2 ;;]]], Infinity];
   edges = Table[Module[{A = pts[[i]], B = pts[[i + 1]], lo, hi, cr = {}, cC = {}},
      lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
      Do[If[lo < Re[L[[j]]] < hi,
         Module[{y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]), f, nB},
          f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f];
          If[typ[[j]] === "C", AppendTo[cC, <|"j" -> j, "nBelow" -> nB|>],
           AppendTo[cr, <|"j" -> j, "level" -> lev[[j]], "nBelow" -> nB, "gap" -> gapOf[j, nB], "margin" -> 2 Pi Min[f - nB, nB + 1 - f], "f" -> f|>]]]], {j, 8}];
      cr = SortBy[cr, If[Re[B] > Re[A], #["level"], -#["level"]] &];
      <|"edge" -> i, "dir" -> Sign[Re[B] - Re[A]], "cross" -> cr, "Ccross" -> cC|>], {i, Length[pts] - 1}];
   verts = Table[Module[{id = ids[[i]], j, dIn, dOut, ty},
      j = id[[1]]; dIn = edges[[i - 1]]["dir"]; dOut = edges[[i]]["dir"];
      ty = Which[typ[[j]] === "C", "Cturn", dIn =!= dOut, "Uturn", True, "pass"];
      <|"id" -> id, "j" -> j, "corner" -> cname[[j]], "k" -> kOf[id], "side" -> sides[[i]], "dIn" -> dIn, "dOut" -> dOut, "type" -> ty,
        "hairpin" -> (i < nb && ids[[i - 1]] === ids[[i + 1]])|>], {i, 2, nb}];
   start = Module[{th = Arg[pts[[2]] - pts[[1]]], j = ids[[1, 1]]},
      <|"id" -> ids[[1]], "j" -> j, "corner" -> cname[[j]], "k" -> kOf[ids[[1]]], "theta" -> th, "dir" -> If[Abs[th] < Pi/2, "out", "in"],
        "rot" -> Which[Abs[th] < Pi/2, "none", th < 0, "clockwise", True, "counterclockwise"]|>];
   <|"ids" -> ids, "sides" -> Rest[sides], "pts" -> pts, "turns" -> turns, "minTurn" -> minTurn, "edges" -> edges, "verts" -> verts, "start" -> start|>];
fingerprint[a_] := {a["ids"], a["sides"], {#["dir"], {#["j"], #["nBelow"]} & /@ #["cross"], {#["j"], #["nBelow"]} & /@ #["Ccross"]} & /@ a["edges"],
   {#["type"], #["k"], #["side"]} & /@ a["verts"], a["start"]["dir"]};
(* side of every obstacle (j = 1..8, n = -9..9) whose projection lies strictly inside an edge, the edge's own end obstacles excluded *)
obsList = Flatten[Table[{j, n}, {j, 8}, {n, -9, 9}], 1];
sideTable[L_, a_] := Module[{ids = a["ids"], pts = a["pts"], res = <||>, P = N[obsPos[L, #] & /@ obsList]},
   Do[Module[{A = N[pts[[i]]], B = N[pts[[i + 1]]], dv, u, d, ends},
      dv = B - A; u = Re[(P - A) Conjugate[dv]]/Abs[dv]^2; d = Im[(P - A) Conjugate[dv]]/Abs[dv];
      ends = {ids[[i]], If[i + 1 <= Length[ids], ids[[i + 1]], None]};
      Do[If[0 < u[[m]] < 1 && ! MemberQ[ends, obsList[[m]]], res[{i, obsList[[m]]}] = {Sign[d[[m]]], Abs[d[[m]]]}], {m, Length[obsList]}]],
    {i, Length[pts] - 1}];
   res];
(* the C pair partner of a C-level obstacle: same local lift, the other C label *)
partnerOf[{j_, n_}] := Which[j == 4, {2, n + Nj[[4]] - Nj[[2]]}, j == 2, {4, n + Nj[[2]] - Nj[[4]]}, True, None];

(* ================================================================== G1 ================================================================== *)
section["G1  all ref samples with 6 <= t <= 20: tautness, far-end label, no edge crossings, constant fingerprint"];
samples = Select[ref, 6 - 10^-9 <= #[[1]] <= 20 + 10^-9 &];
Print["  ", Length[samples], " samples, t from ", N[samples[[1, 1]]], " to ", N[samples[[-1, 1]]], " (step ", N[samples[[2, 1]] - samples[[1, 1]]], ")"];
minTurnAll = Table[Infinity, 8]; farOK = True; flips = {}; fps = Table[{}, 8]; minClear = Table[Infinity, 8]; minClearAt = Table[None, 8]; partnerClear = Table[Infinity, 8];
prevSides = Table[<||>, 8];
Do[Module[{t = smp[[1]], L = smp[[2]]},
   If[Ordering[Re[L], -1] =!= {5} || Re[L[[5]]] - Max[Delete[Re[L], 5]] < 1, farOK = False];
   Do[Module[{a = analyse[L, strs[[b]]], sd},
      minTurnAll[[b]] = Min[minTurnAll[[b]], a["minTurn"]];
      AppendTo[fps[[b]], fingerprint[a]];
      sd = sideTable[L, a];
      KeyValueMap[Function[{key, val}, Module[{o = key[[2]], ends, pIs},
          pIs = MemberQ[{partnerOf[a["ids"][[key[[1]]]]], If[key[[1]] + 1 <= Length[a["ids"]], partnerOf[a["ids"][[key[[1]] + 1]]], None]}, o];
          If[pIs, partnerClear[[b]] = Min[partnerClear[[b]], val[[2]]],
           If[val[[2]] < minClear[[b]], minClear[[b]] = val[[2]]; minClearAt[[b]] = {N[t], key}]];
          If[KeyExistsQ[prevSides[[b]], key] && prevSides[[b]][key][[1]] =!= val[[1]], AppendTo[flips, {labs[[b]], N[t], key}]]]], sd];
      prevSides[[b]] = sd], {b, 8}]], {smp, samples}];
Do[Print["  string ", StringPadRight[labs[[b]], 3], ": min turn x side ", f4[minTurnAll[[b]]], ";  min clearance (non-partner obstacles inside an edge) ", e2[minClear[[b]]],
   " at ", minClearAt[[b]], ";  min distance of a C-pair partner inside an edge ", e2[partnerClear[[b]]],
   ";  distinct fingerprints ", Length[Union[fps[[b]]]]], {b, 8}];
chk["G1a every canonical bend list is taut (turn x side > 0) at all " <> ToString[Length[samples]] <> " samples in [6, 20]", AllTrue[minTurnAll, # > 0 &]];
chk["G1b the far-end label is p6 (j = 5, level 122) at all samples, ahead of the next by more than 1 in Re ell", farOK];
chk["G1c no obstacle changes side relative to an edge (projection inside the edge) between consecutive samples: the classes are constant", flips === {}];
If[flips =!= {}, Print["  flips: ", Take[flips, UpTo[20]]]];
chk["G1d the combinatorial fingerprint (bends, sides, crossing lift intervals, vertex types, start direction) is the same at all samples in [6, 20]",
  AllTrue[fps, Length[Union[#]] == 1 &]];
chk["G1e the non-partner clearance (distance of an obstacle whose projection lies inside an edge, the C-pair partners excluded) stays above 1e-3 at all samples", Min[minClear] > 10^-3];
ctrl["the string with the FIRST BEND FLIPPED is not taut at t = 6, 10, 20 (every label)",
  AllTrue[Flatten[Table[{tt, b}, {tt, {6, 10, 20}}, {b, 8}], 1], Module[{s = strs[[#[[2]]]], sd},
     sd = s["canon"][[All, 2]]; sd[[1]] = -sd[[1]]; analyse[rowAt[#[[1]]][[2]], s, sd]["minTurn"] < 0] &]];
(* control of the flip detector of G1c: the same loop on string 2 for t in [12, 14], with ell of label 3 (E2&E1) moved up by 2 pi i from t = 13 on
   (an artificial jump of the obstacles of level 103 by one lift): the detector must report flips and the fingerprint must change *)
Module[{prev = <||>, fl = {}, fpc = {}},
  Do[Module[{t = smp[[1]], L = smp[[2]], a, sd},
     If[t >= 13, L[[8]] += 2 Pi I];
     a = analyse[L, strs[[1]]]; AppendTo[fpc, fingerprint[a]]; sd = sideTable[L, a];
     KeyValueMap[Function[{key, val}, If[KeyExistsQ[prev, key] && prev[key][[1]] =!= val[[1]], AppendTo[fl, {N[t], key}]]], sd]; prev = sd],
   {smp, Select[ref, 12 <= #[[1]] <= 14 &]}];
  ctrl["the flip detector of G1c reports flips, and G1d's fingerprint changes, when the obstacles of level 103 jump by one lift at t = 13 (string 2)",
   fl =!= {} && Length[Union[fpc]] > 1]];
ctrl["a mislabelled lift (ell of label 2'' shifted by 2 pi i) changes the fingerprint of some string at t = 20",
  Module[{L = rowAt[20][[2]]}, L[[6]] += 2 Pi I; AnyTrue[Range[8], fingerprint[analyse[L, strs[[#]]]] =!= Last[fps[[#]]] &]]];

(* ================================================================== G2 ================================================================== *)
section["G2  the event skeleton at t = 10, 15, 20"];
res = Association[Table[{tt, b} -> analyse[rowAt[tt][[2]], strs[[b]]], {tt, {10, 15, 20}}, {b, 8}]];
Do[Module[{a = res[{20, b}], st},
   st = a["start"];
   Print[""]; Print["  --- string ", labs[[b]], " (t = 20): start ", st["id"], " at ", st["corner"], ", local lift k = ", st["k"], ", ", st["dir"], " (first edge at angle ",
    f4[st["theta"]], ", rotation ", st["rot"], ")"];
   Do[Module[{e = a["edges"][[i]]},
      Print["     edge ", i, " (", If[e["dir"] > 0, "up", "down"], "): ",
       StringRiffle[Table[cname[[c["j"]]] <> "[L" <> ToString[c["level"]] <> "] between " <> ToString[c["j"]] <> ":" <> ToString[c["nBelow"]] <> ",:" <> ToString[c["nBelow"] + 1] <>
          " gap " <> ToString[c["gap"]] <> " (margin " <> f4[c["margin"]] <> ")", {c, e["cross"]}], "; "],
       If[e["Ccross"] =!= {}, "   [crosses the C level of " <> ToString[{#["j"], #["nBelow"]} & /@ e["Ccross"]] <> "]", ""]];
      If[i <= Length[a["verts"]], With[{v = a["verts"][[i]]},
        Print["     vertex ", v["id"], " ", v["corner"], " k = ", v["k"], " side ", v["side"], " (in ", v["dIn"], ", out ", v["dOut"], "): ", v["type"], If[v["hairpin"], " (hairpin)", ""],
         "  turn x side ", f4[a["turns"][[i]] v["side"]]]]]], {i, Length[a["edges"]]}]], {b, 8}];
fp3 = Table[fingerprint[res[{tt, b}]], {tt, {10, 15, 20}}, {b, 8}];
chk["G2a the skeleton (fingerprint) is identical at t = 10, 15, 20 for all eight strings", fp3[[1]] === fp3[[2]] === fp3[[3]]];
allCr = Flatten[Table[res[{20, b}]["edges"][[All, "cross"]], {b, 8}], 2];
Print["  crossings: ", Length[allCr], ";  smallest margins at t = 10, 15, 20: ",
  Table[e2[Min[Flatten[Table[res[{tt, b}]["edges"][[All, "cross"]], {b, 8}], 2][[All, "margin"]]]], {tt, {10, 15, 20}}]];
chk["G2b no edge crosses the C level, except the first edge of the string of 4 (start at C-), which passes the level of C+ (part of the start)",
  Module[{cc = Table[{labs[[b]], i}, {b, 8}, {i, Length[res[{20, b}]["edges"]]}]},
   Select[Flatten[cc, 1], res[{20, Position[labs, #[[1]]][[1, 1]]}]["edges"][[#[[2]]]]["Ccross"] =!= {} &] === {{"4", 1}}]];
chk["G2c every vertex on the level of C is a lift 4:n of u_1 (label 1, C+) with dIn = -1 and dOut = +1 (a C-turn)",
  AllTrue[Flatten[Table[res[{20, b}]["verts"], {b, 8}]], If[typ[[#["j"]]] === "C", #["j"] == 4 && #["dIn"] == -1 && #["dOut"] == 1, True] &]];
Print["  C-turn sides (label: list of {id, side}): ", Table[labs[[b]] -> ({#["id"], #["side"]} & /@ Select[res[{20, b}]["verts"], #["type"] === "Cturn" &]), {b, 8}]];
(* plateau: partner of each C-turn and of the C starts *)
section["G2d  the C-pair partners at the C-turns and at the starts at C (t = 10, 15, 20)"];
plat = {}; platOK = True;
Do[Module[{a = res[{tt, b}], L = rowAt[tt][[2]]},
   Do[Module[{ii, V, P, A, B, uIn, uOut, sIn, sOut, ang},
      ii = Flatten[Position[a["verts"], v]][[1]] + 1;           (* position of this vertex in pts *)
      V = a["pts"][[ii]]; P = obsPos[L, partnerOf[v["id"]]]; A = a["pts"][[ii - 1]]; B = a["pts"][[ii + 1]];
      uIn = Re[(P - A) Conjugate[V - A]]/Abs[V - A]^2; uOut = Re[(P - V) Conjugate[B - V]]/Abs[B - V]^2;
      sIn = Sign[Im[(P - A) Conjugate[V - A]]]; sOut = Sign[Im[(P - V) Conjugate[B - V]]]; ang = Arg[P - V]/Pi;
      AppendTo[plat, {tt, labs[[b]], v["id"], v["side"], partnerOf[v["id"]], N[Abs[P - V]], N[ang], N[uIn], N[uOut], sIn, sOut}];
      If[! (uIn > 1 && uOut < 0 && Abs[ang + 11/12] < 1/50), platOK = False]],
    {v, Select[a["verts"], #["type"] === "Cturn" &]}]], {tt, {10, 15, 20}}, {b, 8}];
Print["  {t, label, vertex, side, partner, distance, arg/pi, u_in, u_out, side_in, side_out}:"];
Do[Print["    ", p], {p, Select[plat, #[[1]] == 20 &]}];
chk["G2d1 at every C-turn the partner (C-, same local lift) lies at the direction -11 pi/12 (+-0.02 pi) behind the vertex for both legs (u_in > 1, u_out < 0): outside the turn",
  platOK];
startC = Table[Module[{a = res[{tt, b}], L = rowAt[tt][[2]], S, B1, P, uu, sd, ang},
     S = a["pts"][[1]]; B1 = a["pts"][[2]]; P = obsPos[L, partnerOf[a["ids"][[1]]]];
     uu = Re[(P - S) Conjugate[B1 - S]]/Abs[B1 - S]^2; sd = Sign[Im[(P - S) Conjugate[B1 - S]]]; ang = Arg[P - S]/Pi;
     {tt, labs[[b]], a["ids"][[1]], partnerOf[a["ids"][[1]]], N[Abs[P - S]], N[ang], N[a["start"]["theta"]/Pi], N[uu], sd}], {tt, {10, 15, 20}}, {b, {2, 4}}];
Print["  starts at C {t, label, start, partner, distance, arg/pi of partner, arg/pi of first edge, u, side of the partner w.r.t. the first edge}:"];
Do[Print["    ", s], {s, Flatten[startC, 1]}];
chk["G2d2 at the start of 4 (C-) the partner (C+) lies at +pi/12 (+-0.02 pi), the first edge falls (arg in (-pi/2, 0)): the partner is not in the sector between the edge and the outward ray; at the start of 1 (C+) the partner (C-) lies at -11 pi/12 behind the start (u < 0) and the first edge rises",
  AllTrue[Flatten[startC, 1], If[#[[2]] === "4", Abs[#[[6]] - 1/12] < 1/50 && -1/2 < #[[7]] < 0, Abs[#[[6]] + 11/12] < 1/50 && #[[8]] < 0 && #[[7]] > 0] &]];
(* the start sectors.  At the level of the start the only obstacles are the other lifts of the start obstacle, on the VERTICAL line through the start
   (directions +-pi/2), and for a start at C the partner (checked in G2d2); there are no obstacles at levels strictly between two corner levels.  So the
   initial part of the first edge can be moved onto the horizontal ray of the start (outward if |theta| < pi/2, inward if |theta| > pi/2) without
   crossing an obstacle as soon as the first edge is not near vertical: the wedge between the edge and the ray then avoids the directions +-pi/2. *)
startTh = Table[{labs[[b]], res[{tt, b}]["start"]["dir"], N[res[{tt, b}]["start"]["theta"]], res[{tt, b}]["start"]["rot"]}, {tt, {10, 15, 20}}, {b, 8}];
Print["  first-edge angles theta (start dir, theta, rotation) at t = 10, 15, 20: ", startTh];
chk["G2e every first edge is far from vertical (| |theta| - pi/2 | > 1 at t = 10, 15, 20): the wedge between it and the horizontal ray of the start contains no obstacle",
  AllTrue[Flatten[startTh, 1], Abs[Abs[#[[3]]] - Pi/2] > 1 &]];
chk["G2f the inward starts (2', 1', 2'', 3', 3) all turn CLOCKWISE from the outward ray (theta in (-pi, -pi/2)), as the inward starts of E6; the outward ones are exactly 2, 4, 1",
  AllTrue[Flatten[startTh, 1], If[MemberQ[{"2'", "1'", "2''", "3'", "3"}, #[[1]]], #[[2]] === "in" && #[[4]] === "clockwise", #[[2]] === "out"] &]];

(* ================================================================== G3 ================================================================== *)
section["G3  the limit t -> infinity (asymptotic positions with the 1/t terms from log|lambda*|)"];
Clear[tt];
imInf[{j_, n_}, sh_] := Pi phs[[j]] + imLS[[j]] + 2 Pi (Nj[[j]] + n) + sh[[j]];
reM[j_] := lev[[j]] tt + reLS[[j]];
modelPred[b_, sh_: {0, 0, 0, 0, 0, 0, 0, 0}] := Module[{s = strs[[b]], ids, pts, out = {}, k0},
   k0 = s["k0"];
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   pts = Append[Table[{reM[id[[1]]], imInf[id, sh], id[[1]]}, {id, ids}], {reM[5] + Log[50], Pi k0, 0}];
   Do[Module[{A = pts[[i]], B = pts[[i + 1]], cr = {}},
      Do[Module[{rA = A[[1]] /. tt -> 1000, rB = B[[1]] /. tt -> 1000, rj = reM[j] /. tt -> 1000},
         If[typ[[j]] =!= "C" && Min[rA, rB] < rj < Max[rA, rB],
          Module[{y, f, fI, nI, kap, type, pn},
           y = A[[2]] + (B[[2]] - A[[2]]) (reM[j] - A[[1]])/(B[[1]] - A[[1]]);
           f = (y - (Pi phs[[j]] + imLS[[j]] + 2 Pi Nj[[j]] + sh[[j]]))/(2 Pi);
           fI = Limit[f, tt -> Infinity]; nI = Floor[fI];
           Which[fI != nI, type = "regular"; kap = None; pn = nI,
            True, kap = Limit[tt (f - fI), tt -> Infinity];
            Which[kap < 0, type = "1/t"; pn = nI - 1, kap > 0, type = "1/t"; pn = nI, True,
             If[Simplify[f - fI] === 0, type = "all orders"; pn = None, kap = Limit[tt^2 (f - fI), tt -> Infinity]; type = "1/t^2"; pn = If[kap < 0, nI - 1, nI]]]];
           AppendTo[cr, <|"j" -> j, "n" -> pn, "type" -> type, "fInf" -> fI, "kappa" -> kap|>]]]], {j, 8}];
      cr = SortBy[cr, If[(B[[1]] /. tt -> 1000) > (A[[1]] /. tt -> 1000), lev[[#["j"]]], -lev[[#["j"]]]] &];
      AppendTo[out, cr]], {i, Length[pts] - 1}];
   out];
pred = Table[modelPred[b], {b, 8}];
predCross[p_] := Map[{#["j"], #["n"]} &, p, {2}];
obsCross[a_] := ({#["j"], #["nBelow"]} & /@ #["cross"]) & /@ a["edges"];
Do[Print["  string ", labs[[b]], ": per edge {j, n, type, fInf, kappa}: ", Map[{#["j"], #["n"], #["type"], #["fInf"], If[#["kappa"] === None, "-", N[#["kappa"], 4]]} &, pred[[b]], {2}]], {b, 8}];
degList = Flatten[Table[Select[Flatten[pred[[b]], 1], #["type"] =!= "regular" &] /. x_Association :> Append[x, "label" -> labs[[b]]], {b, 8}], 1];
Print["  counts: regular ", Count[Flatten[pred, 2], _?(#["type"] === "regular" &)], ", degenerate at order 1/t ", Count[degList, _?(#["type"] === "1/t" &)],
  ", 1/t^2 ", Count[degList, _?(#["type"] === "1/t^2" &)], ", to all orders ", Count[degList, _?(#["type"] === "all orders" &)]];
Print["  degenerate crossings (label, corner, type, kappa): ", {#["label"], cname[[#["j"]]], #["type"], If[#["kappa"] === None, "-", N[#["kappa"], 5]]} & /@ degList];
chk["G3a every crossing that is regular or degenerate at a finite order in 1/t has, at t = 10, 15, 20, exactly the predicted lift interval (all eight strings)",
  AllTrue[Flatten[Table[{tt0, b}, {tt0, {10, 15, 20}}, {b, 8}], 1], Module[{o = obsCross[res[#]], p = predCross[pred[[#[[2]]]]]},
     Length[o] == Length[p] && And @@ Flatten[Table[Length[o[[e]]] == Length[p[[e]]] && And @@ Table[p[[e, c]] === o[[e, c]] || p[[e, c, 2]] === None && p[[e, c, 1]] == o[[e, c, 1]],
           {c, Length[o[[e]]]}], {e, Length[o]}]]] &]];
chk["G3b no crossing is degenerate to all orders in 1/t (every side is decided by the leading or the 1/t term)", Count[degList, _?(#["type"] === "all orders" &)] == 0];
(* G3c: tautness in the limit.  For a bend B with neighbours A, C (asymptotic positions), cross = Im((C - B) conj(B - A)) is linear in t; its leading
   coefficient must have the sign of the side (a hairpin, A = C, is taut with either side and is skipped). *)
limTurns = Flatten[Table[Module[{s = strs[[b]], ids, pts, out = {}},
     ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
     pts = Append[Table[{reM[id[[1]]], imInf[id, ConstantArray[0, 8]]}, {id, ids}], {reM[5] + Log[50], Pi s["k0"]}];
     Do[If[! (i < Length[ids] && ids[[i - 1]] === ids[[i + 1]]),
        Module[{A = pts[[i - 1]], B = pts[[i]], C = pts[[i + 1]], cr, lead},
         cr = Expand[(C[[2]] - B[[2]]) (B[[1]] - A[[1]]) - (C[[1]] - B[[1]]) (B[[2]] - A[[2]])];
         lead = If[Coefficient[cr, tt] =!= 0, Coefficient[cr, tt], cr /. tt -> 0];
         AppendTo[out, {labs[[b]], ids[[i]], s["canon"][[i - 1, 2]], Sign[N[lead]], N[lead/Pi]}]]], {i, 2, Length[ids]}];
     out], {b, 8}], 1];
Print["  leading cross products of the non-hairpin bends {label, bend, side, sign, coefficient/pi}: ", limTurns];
chk["G3c every non-hairpin bend is taut in the limit t -> infinity: the leading coefficient of Im((C - B) conj(B - A)) has the sign of the side",
  AllTrue[limTurns, #[[3]] == #[[4]] &]];
ctrl["with the limiting height of p7 (label 2'') lowered by pi/2 the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[Range[8], predCross[modelPred[#, {0, 0, 0, 0, 0, -Pi/2, 0, 0}]] =!= obsCross[res[{20, #}]] &]];
ctrl["with the limiting height of E5&E6 (label 2') lowered by pi the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[Range[8], predCross[modelPred[#, {0, 0, -Pi, 0, 0, 0, 0, 0}]] =!= obsCross[res[{20, #}]] &]];

(* ================================================================== output ================================================================== *)
skeleton = Association[Table[labs[[b]] -> Module[{a = res[{20, b}]},
     <|"start" -> KeyDrop[a["start"], {"theta"}], "edges" -> ({#["dir"], ({#["j"], cname[[#["j"]]], #["gap"], #["nBelow"]} & /@ #["cross"])} & /@ a["edges"]),
       "verts" -> (KeyTake[#, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] & /@ a["verts"]), "ids" -> a["ids"], "sides" -> a["sides"]|>], {b, 8}]];
Global`pkgPut[<|"note" -> "agent b, b-geom.wls: the large-t event skeleton of the eight canonical strings of E7 (numerical, from track7's continued logs; the same at all 281 samples in [6, 20]; G3: the t -> infinity limit). Obstacle j:n = ell_j + 2 pi i n, j = tracker index (labels 2, 4, 2', 1, 1', 2'', 3', 3); local lift k = n + N_j; side +1 = obstacle to the LEFT of the directed string; edge dir +1 = up (Re ell increasing); crossings {j, corner, gap, nBelow}: the edge passes between j:nBelow and j:nBelow+1; gap convention: A1/A3 gap n between o_{n-1} and o_n, A2 gap n between o_n and o_{n+1}.",
   "labels" -> labs, "corners" -> cname, "types" -> typ, "levels" -> lev, "N" -> Nj, "skeleton" -> skeleton,
   "degenerate" -> degList, "plateau" -> plat, "startC" -> startC, "minTurn" -> AssociationThread[labs -> minTurnAll], "minClear" -> AssociationThread[labs -> minClear]|>,
  me <> "/b/data/b-geom.m"];
Print["  wrote data/b-geom.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
