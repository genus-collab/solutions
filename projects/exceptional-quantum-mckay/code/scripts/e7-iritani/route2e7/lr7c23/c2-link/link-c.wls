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
(* link-c.wls -- agent c2-link (E7 stage C2, 7 Oct 2026): NUMERICAL SANITY of the link (NOT part of the proof).
   Independent of vt-arith and of link-lib.wl's ball evaluator: Mathematica's own arbitrary-precision numerics.
   (S1) the ball centres of ell1_b(t) used by link-a agree with N[ell1_b(t), 80] (the C1 Function evaluated by Mathematica);
   (S2) the lifts read off numerically, round((Im z_j - Im ell1_b(t))/(2 pi)), are N = (5,4,4,0,4,4,4,4) at all nine ball sets, and the
        numerical |z_j - ell1_b - 2 pi i N_b|/E_b(t) agrees with the certified upper bounds in data/link.m;
   (S3) the tracker's roots agree with C1's truth (steps156-c: Newton at 400 digits on the certified EXACT coefficients, independent of the
        tracker) at t = 5 and t = 6, corner by corner under the certified label map;
   (S4) C1 review finding F8: the p6 root (label 1') lies close to the negative real axis; its distance in argument, at t = 5 and 6, and the
        observation that the link never takes a principal logarithm of a critical value;
   (S5) data/link.m reads back with the expected N, y, labels. *)
t00 = AbsoluteTime[];
here = DirectoryName[First[$ScriptCommandLine]];
proj = Global`pkgVProj;
cert = proj <> "/cluster/e7-track-final";
npass = 0; nfail = 0; nctl = 0; nctlOK = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, accepted_, info_: ""] := (nctl++; If[! TrueQ[accepted], nctlOK++; Print["PASS  CONTROL refused: ", name, "  ", info],
     nfail++; Print["FAIL  CONTROL NOT refused: ", name, "  ", info]]);
Global`pkgGet[here <> "lib/vt-arith.wl"]; Global`pkgGet[here <> "lib/link-lib.wl"];
enc = Global`pkgGet[proj <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m"];
lk = Global`pkgGet[here <> "data/link.m"];
trk = lk["trackerOrder"]; Nb = lk["N"]; corner = lk["cornerOfTrackerLabel"];
jobs = Association[Table[jn -> Global`pkgGet[cert <> "/results/jobs/" <> jn <> "/result.m"], {jn, {"fx-14", "fx-15", "fx-16", "fx-17", "fx-18"}}]];
ballSets = {{5, "fx-15", "startBalls"}, {5, "fx-14", "endBalls"}, {21/4, "fx-15", "endBalls"}, {21/4, "fx-16", "startBalls"}, {11/2, "fx-16", "endBalls"},
   {11/2, "fx-17", "startBalls"}, {23/4, "fx-17", "endBalls"}, {23/4, "fx-18", "startBalls"}, {6, "fx-18", "endBalls"}};
times = {5, 21/4, 11/2, 23/4, 6};
ell1N[lab_, tt_] := N[enc["bounds"][lab]["ell1"][tt], 150];
EN[lab_, tt_] := N[enc["bounds"][lab]["Epoly"] /. Global`s -> Exp[-tt/2], 40];

Print["=== (S1) ball centres of ell1 against Mathematica's N ==="];
VTArith`$VTBits = 400;
dev = Max[Flatten[Table[Abs[lkEll1Fun[enc["bounds"][lab], tt][[1]] - ell1N[lab, tt]], {tt, times}, {lab, trk}]]];
chk["(S1) |centre(ball of ell1_b(t)) - N[ell1_b(t), 150]| < 10^-100 for the 40 cases", dev < 10^-100, "max " <> lkSci[dev]];

Print["=== (S2) numerical lifts and |theta|/E at the nine ball sets ==="];
Do[Module[{tt = bs[[1]], bl = jobs[bs[[2]]][bs[[3]]], nn, ratios, cert1},
   nn = Table[Round[(Im[bl[[j, 1]]] - Im[ell1N[trk[[j]], tt]])/(2 Pi)], {j, 8}];
   ratios = Table[Abs[bl[[j, 1]] - ell1N[trk[[j]], tt] - 2 Pi I Nb[trk[[j]]]]/EN[trk[[j]], tt], {j, 8}];
   cert1 = lk["checks"];
   chk["(S2) t = " <> ToString[tt, InputForm] <> " " <> bs[[2]] <> " " <> bs[[3]] <> ": round((Im z_j - Im ell1_j)/(2 pi)) = (5,4,4,0,4,4,4,4)", nn === lk["Nlist"], ToString[nn]];
   Print["      numerical |theta|/E: ", Table[trk[[j]] -> N[ratios[[j]], 8], {j, 8}]]], {bs, ballSets}];
Module[{m = lk["linkAt5"]["margins"], bl = jobs["fx-15"]["startBalls"], dd},
  dd = Max[Table[Abs[m[trk[[j]]]["thetaOverEUp"] - Abs[bl[[j, 1]] - ell1N[trk[[j]], 5] - 2 Pi I Nb[trk[[j]]]]/EN[trk[[j]], 5]], {j, 8}]];
  chk["(S2) at t1 = 5 the certified upper bounds of |theta_b|/E_b (data/link.m, 10 digits up) agree with the numerical values to 1e-8", dd < 10^-8, "max difference " <> lkSci[dd]]];

Print["=== (S3) the tracker roots against C1's truth (Newton on the exact coefficients, independent of the tracker) ==="];
truth = Global`pkgGet[proj <> "/work/route2e7/lr7c1/c1-asm/data/steps156-c-truth.m"]["u"];
Do[Module[{tt = bs[[1]], bl = jobs[bs[[2]]][bs[[3]]], rel},
   rel = Table[Abs[Exp[N[bl[[j, 1]], 120]]/truth[tt][corner[trk[[j]]]] - 1], {j, 8}];
   chk["(S3) t = " <> ToString[tt, InputForm] <> " " <> bs[[2]] <> " " <> bs[[3]] <> ": exp(z_j) = truth u of corner(j) to relative 1e-15, every j (label map p1, C-, E5&E6, C+, p6, p7, E4&E5, E2&E1)",
    Max[rel] < 10^-15, "max relative " <> lkSci[Max[rel]]];
   (* control: the C pair exchanged in the label map must fail *)
   ctl["(S3) t = " <> ToString[tt, InputForm] <> ": the same comparison with the corners of 4 and 1 exchanged",
    Max[Table[Abs[Exp[N[bl[[j, 1]], 120]]/truth[tt][corner[trk[[{1, 4, 3, 2, 5, 6, 7, 8}[[j]]]]]] - 1], {j, 8}]] < 10^-15]],
  {bs, {{5, "fx-15", "startBalls"}, {6, "fx-18", "endBalls"}}}];
(* the C1 asm-c table of |theta_b|/E_b (truth-based), 5 digits, tracker order *)
c1ratio5 = {0.96721, 0.20758, 0.86820, 0.18852, 0.84691, 0.99930, 0.97848, 0.56641};
c1ratio6 = {0.97808, 0.22064, 0.94731, 0.20792, 0.93765, 0.99979, 0.99219, 0.77682};
Module[{r5 = Table[lk["linkAt5"]["margins"][trk[[j]]]["thetaOverEUp"], {j, 8}], r6 = Table[lk["checks"]["6 fx-18 endBalls"]["margins"][trk[[j]]]["thetaOverEUp"], {j, 8}]},
  chk["(S3) the certified |theta|/E bounds at t = 5 and 6 round to C1's truth-based table (asm-c, 5 digits)", Max[Abs[N[r5] - c1ratio5]] < 6*10^-6 && Max[Abs[N[r6] - c1ratio6]] < 6*10^-6,
   lkSci[Max[Abs[N[r5] - c1ratio5]]] <> ", " <> lkSci[Max[Abs[N[r6] - c1ratio6]]]]];

Print["=== (S4) finding F8: the p6 root next to the negative real axis ==="];
Do[Module[{bl = jobs[bs[[2]]][bs[[3]]], z, d},
   z = N[bl[[5, 1]], 60]; d = Im[z] - 3 Pi;
   Print["  t = ", ToString[bs[[1]], InputForm], ": Im ell^trk_1'(t) - 3 pi = ", N[d, 6], " (the root's angle from the negative real axis); principal Arg of the root - pi = ",
    N[Arg[Exp[z]] - Pi, 6], ";  pi y_1' = 3 pi with N_1' = 4, the continued log is NOT the principal one (Im = 3 pi, not pi)"]],
  {bs, {{5, "fx-15", "startBalls"}, {6, "fx-18", "endBalls"}}}];
chk["(S4) Im ell^trk_1'(t) - 3 pi is negative and of size (4/3) e^{-4t} sin(pi/24) at t = 5 and 6 (to 1e-3 relative)",
  AllTrue[{{5, "fx-15", "startBalls"}, {6, "fx-18", "endBalls"}}, Module[{d = Im[N[jobs[#[[2]]][#[[3]]][[5, 1]], 60]] - 3 Pi, pred = -(4/3) Exp[-4 #[[1]]] Sin[Pi/24]},
     d < 0 && Abs[d/pred - 1] < 10^-3] &]];

Print["=== (S5) data/link.m ==="];
chk["(S5) data/link.m: t1 = 5, N = (5,4,4,0,4,4,4,4), corners (p1, C-, E5&E6, C+, p6, p7, E4&E5, E2&E1), y = (33/8, 29/12, 17/8, -67/12, 3, 10/3, 79/24, 79/24)",
  lk["t1"] === 5 && lk["Nlist"] === {5, 4, 4, 0, 4, 4, 4, 4} && Values[corner] === {"p1", "C-", "E5&E6", "C+", "p6", "p7", "E4&E5", "E2&E1"} &&
   Values[lk["y"]] === {33/8, 29/12, 17/8, -67/12, 3, 10/3, 79/24, 79/24} && lk["linkAt5"]["proof"] === True && lk["linkAt5"]["consistent"] === True &&
   AllTrue[Values[lk["checks"]], #["ok"] === True &]];

Print["\nSUMMARY (NUMERICAL SANITY, not proof)  checks passed ", npass, ", failed ", nfail, ";  controls refused ", nctlOK, " of ", nctl, ";  ", Round[AbsoluteTime[] - t00], " s"];
If[nfail == 0 && nctlOK == nctl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
