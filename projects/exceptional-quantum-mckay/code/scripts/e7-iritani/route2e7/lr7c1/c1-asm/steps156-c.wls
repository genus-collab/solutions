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
(* steps156-c.wls [FOLDER ...] -- agent c1-pre, stage C1 (E7): NUMERICAL SANITY of the enclosures (the E7 analogue of E6's asym-c.wls).
   NOT PART OF THE PROOF: high-precision numerics without error control.
   FOLDER: an agent folder name under E7C1 (c1-node, c1-a12, c1-quart, c1-a3; the default is all four), the word mock (= c1-pre/mock), or an
   absolute path; every file FOLDER/data/enc-*.m is read (format of the brief, section 6).
   C1  the "truth": the eight critical values u_b(t) at t = 5, 6, 8, 10, 15, 20 (5 added to the brief's list) as roots of D(Lambda; t) from the CERTIFIED exact coefficient
       file (work/route2e7/cert7/data/e7-coef.m, sha256 359e0408...), by Newton at fixed precision 300 and 400 digits, started from track7's
       tracked values (state-A.m, 40 digits, tracker order 2, 4, 2', 1, 1', 2'', 3', 3).  Independent of the Levi reduction.  Compared with
       track7 (all six times) and with LR7/a1's exact fibre values (data/e7-corners-num.m, about 116 digits; t = 10, 15, 20); the product
       and the sum of the eight roots against a_0/a_8 and -a_7/a_8 (so they are all the roots).  Writes data/steps156-c-truth.m.
   C1b for all eight corners (no bounds file needed): theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] (principal), |theta_b|/s^(2 g_b);
       theta_b against the leading remainder R_b of LR7/a1 (e) at t = 15, 20 (relative 1e-2); the lift: (ell_cont - ell1_b - theta_b)/(2 pi i)
       is the integer N_b of LR7/a1, ell_cont = log|u| + i arg (track7's continued argument, principal at t = 1e-4).
   C2  for each bounds file: its fields against the corner table (gb, cb, lamstar, ell1, the exponents of Epoly >= 2 g_b, s0 >= e^{-t0/2});
       theta_b against E_b(t) = Epoly_b(e^{-t/2}); E_b(t) < |c_b(t)|/10 (resolution).
   C3  controls (must fall OUTSIDE the enclosure): c_b omitted; c_b with one wrong coefficient; the C pair swapped; the critical value of the
       wrong model (A1 <-> A2; A3 with +27/256); the lift N_b + 1. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
e7c1Dir = StringReplace[ParentDirectory[c1Dir], "\\" -> "/"] <> "/";
argsC = Rest[$ScriptCommandLine];
folders = If[argsC === {}, {"c1-node", "c1-a12", "c1-quart", "c1-a3"}, argsC];
folderPath[f_] := Which[f === "mock", c1Dir <> "mock", StringStartsQ[f, "C:" | "c:" | "/" | "G:"], f, True, e7c1Dir <> f];
Print["steps156-c.wls   ", DateString[], "   bounds folders ", folders, "   (NUMERICAL SANITY, NOT PART OF THE PROOF)"];
tList = {5, 6, 8, 10, 15, 20};                 (* the brief asks for 6, 8, 10, 15, 20; t = 5 (the target t0) is added *)
P1 = 300; P2 = 400;

(* ---------------- C1: the truth ---------------- *)
section["C1  the critical values at t = 5, 6, 8, 10, 15, 20: Newton on D(Lambda; t) from the certified exact coefficients"];
coefFile = projDir <> "/work/route2e7/cert7/data/e7-coef.m";
chk["C1: the coefficient file is the certified one (sha256 359e0408...)", IntegerString[Global`pkgFileHash[coefFile, "SHA256"], 16, 64] === "359e04088bb6456ac0109c6397d6cb5222474eeb4d13b8dac06a65deeb5eb406"];
cf = Global`pkgGet[coefFile]; Kc = cf["K"]; coords = cf["coords"];
coefAt[t_, P_] := Module[{zp = N[Exp[2 Pi I Range[0, 31]/96], P + 40], q = N[Exp[t/2], P + 40]},
   Table[Module[{km = 2 Kc[[m + 1]]}, (coords[[m + 1]] . zp) . (q^Range[-km, km])], {m, 0, 8}]];
newton[cs0_, u0_, P_] := Block[{$MinPrecision = P, $MaxPrecision = P}, Module[{cs = SetPrecision[cs0, P], dcs, u = SetPrecision[u0, P], du = 1, it = 0},
    dcs = Table[m cs[[m + 1]], {m, 1, 8}];
    While[it < 40 && Abs[du] > 10^(-P + 12), it++; du = (cs . u^Range[0, 8])/(dcs . u^Range[0, 7])/u; u = u (1 - du)];
    {u, it, Abs[du]}]];
stA = Global`pkgGet[projDir <> "/work/route2e7/track7/state-A.m"];
trkNames = stA["names"];                                    (* tracker order *)
chk["C1: track7's tracker order is the corner table's tracker order", trkNames === corTab["trackerOrder"]];
trkCorner = cornerOfLabel /@ trkNames;
a1num = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/data/e7-corners-num.m"];
truth = <||>; argsTrk = <||>; uTrk = <||>;
Do[Module[{j, smp, cs1, cs2, r1, r2, dev12, devTrk, devA1, prodRel, sumRel, sep},
   j = First[Flatten[Position[stA["samples"][[All, 1]], x_ /; x == t]]];
   smp = stA["samples"][[j]];
   uTrk[t] = smp[[2]]; argsTrk[t] = smp[[5]];
   cs1 = coefAt[t, P1]; cs2 = coefAt[t, P2];
   r1 = Table[newton[cs1, smp[[2, b]], P1], {b, 8}];
   r2 = Table[newton[cs2, r1[[b, 1]], P2], {b, 8}];
   (* deviations at FIXED precision P2 (lower-precision operands padded by SetPrecision), so that they are actual numbers, not fuzzy zeros *)
   {dev12, devTrk, sep, prodRel, sumRel} = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Module[{u2 = SetPrecision[r2[[All, 1]], P2], c2 = SetPrecision[cs2, P2]},
      {Max[Abs[SetPrecision[r1[[All, 1]], P2]/u2 - 1]], Max[Abs[u2/SetPrecision[smp[[2]], P2] - 1]],
       Min[Flatten[Table[Abs[u2[[a]]/u2[[b]] - 1], {a, 8}, {b, a + 1, 8}]]],
       Abs[(Times @@ u2)/(c2[[1]]/c2[[9]]) - 1], Abs[Total[u2]/(-c2[[8]]/c2[[9]]) - 1]}]];
   Print["  t = ", t, ": Newton iterations ", r1[[All, 2]], " / ", r2[[All, 2]], ";  |u_300/u_400 - 1| <= ", sfE[dev12], ";  |u/u_track7 - 1| <= ", sfE[devTrk],
    ";  min relative separation ", sfE[sep], ";  |prod u/(a0/a8) - 1| = ", sfE[prodRel], ", |sum u/(-a7/a8) - 1| = ", sfE[sumRel]];
   chk["C1 t = " <> ToString[t] <> ": Newton converged for all eight labels at 300 and 400 digits, agreeing to 1e-250; the eight roots are distinct", AllTrue[r2[[All, 3]], # < 10^-380 &] && dev12 < 10^-250 && sep > 10^-10];
   chk["C1 t = " <> ToString[t] <> ": the roots agree with track7's tracked values to 1e-35 (relative; label by label)", devTrk < 10^-35];
   chk["C1 t = " <> ToString[t] <> ": prod u_b = a_0/a_8 and sum u_b = -a_7/a_8 to 1e-200 (the eight roots are all the roots)", prodRel < 10^-200 && sumRel < 10^-200];
   If[KeyExistsQ[a1num["num"], t], Module[{devA},
      devA = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Max[Table[Abs[SetPrecision[r2[[b, 1]], P2]/SetPrecision[a1num["num"][t][trkCorner[[b]]]["u"], P2] - 1], {b, 8}]]];
      Print["    against LR7/a1's exact fibre values (Levi corner maps, ~116 digits): max relative deviation ", sfE[devA]];
      chk["C1 t = " <> ToString[t] <> ": the roots agree with LR7/a1's corner values (data/e7-corners-num.m) to 1e-100, corner by corner", devA < 10^-100]]];
   truth[t] = AssociationThread[trkCorner, r2[[All, 1]]]], {t, tList}];
Global`pkgPut[<|"note" -> "agent c1-pre, steps156-c.wls: the eight critical values u_p(t) (keys: corners of LR7/a1) as roots of D(Lambda; t) from the certified exact coefficient file, Newton at 400 digits (NUMERICAL, not rigorous); labels by continuity from track7 (tracker order).",
   "u" -> truth|>, c1Dir <> "data/steps156-c-truth.m"];

(* ---------------- the first-order logs ---------------- *)
QsAt[t_, P_] := Table[Qv[k] -> N[Exp[I Pi marks[[k]]/24] Exp[-dd[[k]] t], P], {k, 7}];
rAt[t_, P_] := Global`r -> N[Exp[I Pi/12] Exp[-t/2], P];
cAt[p_, t_, P_, cOverride_: Automatic] := (If[cOverride === Automatic, cor[p]["c"], cOverride] /. QsAt[t, P]) /. rAt[t, P];
ell1[p_, t_, P_, cOverride_: Automatic, lamOverride_: Automatic] := Module[{lls},
   lls = If[lamOverride === Automatic, cor[p]["logLamStarCan"] /. rAt[t, P], Log[lamOverride /. rAt[t, P]]];
   N[cor[p]["level"] t + I Pi cor[p]["phaseOverPi"], P] + lls + Log[1 + cAt[p, t, P, cOverride]]];
thetaOf[u_, p_, t_, P_, cO_: Automatic, lO_: Automatic] := Log[u Exp[-ell1[p, t, P, cO, lO]]];
liftN = AssociationThread[trkCorner, corTab["NtrackerOrder"]];

(* ---------------- C1b: theta_b from the truth, for all eight corners (no bounds file needed) ---------------- *)
section["C1b  theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] from the truth, all corners: size, leading remainder of LR7/a1 (e), lifts"];
Print["  corner  t    |theta_b|      |theta_b|/s^(2g)   |c_b(t)|       |theta_b - R_b(t)|/|R_b(t)|   (R_b = leading remainder of LR7/a1 (e) along the path)"];
thetaTab = <||>;
Do[Module[{c = cor[p], th, sg, Rl, relR, idx, ellC, nB},
   th = thetaOf[truth[t][p], p, t, P2];
   sg = N[Exp[-c["g"] t], 30];                                     (* s^(2 g) *)
   Rl = cAt[p, t, P2, c["remainderLeading"]];
   relR = Abs[th - Rl]/Abs[Rl];
   thetaTab[{p, t}] = th;
   Print["  ", StringPadRight[p, 7], StringPadLeft[ToString[t], 3], "   ", StringPadRight[sfE[Abs[th]], 15], StringPadRight[sfE[Abs[th]/sg], 19], StringPadRight[sfE[Abs[cAt[p, t, 40]]], 15], sfE[relR]];
   idx = First[Flatten[Position[trkCorner, p]]];
   ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
   nB = (ellC - ell1[p, t, P2] - th)/(2 Pi I);
   chk["C1b " <> p <> " t = " <> ToString[t] <> ": the continued log (track7: log|u| + i arg, principal at t = 1e-4) has the lift N_b = " <> ToString[liftN[p]] <> " of LR7/a1 (|N - N_b| < 1e-8; arguments at 15 digits)",
    Abs[nB - liftN[p]] < 10^-8];
   If[t >= 15, chk["C1b " <> p <> " t = " <> ToString[t] <> ": theta_b agrees with the leading remainder R_b of LR7/a1 (e) to relative 1e-2 (so c_b and g_b of the table are right, numerically)", relR < 10^-2]]],
  {p, cornerNames}, {t, tList}];
Do[Print["  ", StringPadRight[p, 7], " max over t in ", tList, " of |theta_b|/s^(2 g_b) = ", sfE[Max[Table[Abs[thetaTab[{p, t}]]/N[Exp[-cor[p]["g"] t], 30], {t, tList}]]],
   "   (a certified E_b = K s^(2 g_b) + ... needs K above this)"], {p, cornerNames}];
Module[{p = "E2&E1", t = 20, th},
  th = thetaOf[truth[t][p], p, t, P2, 0];
  ctrl["C1b: with c_b omitted (E2&E1, t = 20) theta is far from the leading remainder (relative deviation > 1)", Abs[th - cAt[p, t, P2, cor[p]["remainderLeading"]]]/Abs[cAt[p, t, P2, cor[p]["remainderLeading"]]] > 1]];

(* ---------------- C2: the bounds files ---------------- *)
section["C2  the bounds files (every file is checked; several files for one corner, e.g. variants with different t0, are all compared)"];
encFiles = Flatten[Table[Module[{d = folderPath[f] <> "/data/"}, If[Global`pkgDirectoryQ[d], Global`pkgFileNames["enc-*.m", d], {}]], {f, folders}]];
Print["  bounds files found: ", Length[encFiles]];
Do[Print["    ", f, "   sha256 ", StringTake[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], 16], "..."], {f, encFiles}];
encList = {};
Do[Module[{a = Quiet[Global`pkgGet[f]], p},
   If[! AssociationQ[a], Print["  WARNING: ", f, " is not an Association; skipped"]; Continue[]];
   p = Which[MemberQ[cornerNames, a["corner"]], a["corner"], KeyExistsQ[cornerOfLabel, a["label"]], cornerOfLabel[a["label"]], True, $Failed];
   If[p === $Failed, Print["  NOTE: ", f, ": no recognised corner or label key (an auxiliary file?); skipped"]; Continue[]];
   If[StringContainsQ[ToString[a["note"]], "MOCK"], Print["  NOTE: ", f, " is a MOCK file (not certified)"]];
   AppendTo[encList, Join[a, <|"cornerKey" -> p, "file" -> f, "tag" -> p <> " [" <> FileNameTake[f] <> "]"|>]]], {f, encFiles}];
If[encList === {}, Print["  NO ENCLOSURE FILES FOUND: only the truth (C1, C1b) was checked"]];
userSym[e_] := Union[Cases[e, _Symbol?(! MemberQ[{"System`"}, Context[#]] &), {0, Infinity}, Heads -> False]];
evalAtT[e_, t_, P_] := Which[Head[e] === Function, N[e[t], P], Length[userSym[e]] == 1, N[e /. First[userSym[e]] -> t, P], Length[userSym[e]] == 0, N[e, P], True, $Failed];
EofT[a_, t_] := Module[{sv = userSym[a["Epoly"]]}, If[sv === {}, N[a["Epoly"], 50], N[a["Epoly"] /. First[sv] -> Exp[-t/2], 50]]];
rows = {};
Do[Module[{p = a["cornerKey"], tag = a["tag"], c, Ep, sv, cr, tUse},
   c = cor[p]; Ep = a["Epoly"]; sv = userSym[Ep];
   chk["C2 " <> tag <> ": Epoly is a polynomial in one symbol with non-negative exact rational coefficients and all exponents >= 2 g_b = " <> ToString[2 c["g"]],
    Length[sv] <= 1 && (sv === {} || (PolynomialQ[Ep, First[sv]] && (cr = CoefficientRules[Ep, sv]; AllTrue[cr, (Element[#[[2]], Rationals] && #[[2]] >= 0 && #[[1, 1]] >= 2 c["g"]) &])))];
   chk["C2 " <> tag <> ": gb = " <> ToString[c["g"], InputForm] <> " (the corner table)", a["gb"] === c["g"]];
   chk["C2 " <> tag <> ": t0 = " <> ToString[a["t0"], InputForm] <> " <= 6 and s0 >= e^{-t0/2} (numerical)", NumericQ[a["t0"]] && a["t0"] <= 6 && NumericQ[a["s0"]] && N[a["s0"], 30] >= N[Exp[-a["t0"]/2], 30]];
   If[KeyExistsQ[a, "cb"] && FreeQ[a["cb"], x_Symbol /; (Context[x] =!= "System`" && x =!= Global`r && x =!= Global`Qv)],
    chk["C2 " <> tag <> ": cb = c_p of the corner table (symbolic)", Expand[a["cb"] - c["c"]] === 0],
    Print["  (", tag, ": cb not in the symbols Qv[k], r: compared numerically below only through ell1)"]];
   If[KeyExistsQ[a, "lamstar"], chk["C2 " <> tag <> ": lamstar = lambda*_p of the corner table", Expand[a["lamstar"] - c["lamStar"]] === 0]];
   tUse = Select[tList, # >= a["t0"] &];
   Do[Module[{u = truth[t][p], th, E, cabs, e1, nB, ellC, idx, e1f},
      e1 = ell1[p, t, P2];
      th = thetaOf[u, p, t, P2];
      E = EofT[a, t];
      cabs = Abs[cAt[p, t, 50]];
      idx = First[Flatten[Position[trkCorner, p]]];
      ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
      nB = (ellC - e1 - th)/(2 Pi I);
      e1f = If[KeyExistsQ[a, "ell1"], evalAtT[a["ell1"], t, 60], Missing[]];
      AppendTo[rows, {tag, t, Abs[th], E, cabs, nB}];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the critical value lies in the enclosure, |theta_b| <= E_b(t)  (|theta| = " <> sfE[Abs[th]] <> ", E = " <> sfE[E] <> ")", Abs[th] <= E];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the enclosure resolves the first correction, E_b(t) < |c_b(t)|/10", E < cabs/10];
      If[! MissingQ[e1f] && e1f =!= $Failed,
       chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the file's ell1 equals the corner table's ell1 (1e-40)", Abs[e1f - e1] < 10^-40]];
      (* ---- controls ---- *)
      Module[{thNoC, cWrong, thWrong, lamWrong, thLam},
       thNoC = thetaOf[u, p, t, P2, 0];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": without c_b the value falls outside the enclosure", Abs[thNoC] > E];
       cWrong = Switch[p, "C-", -Global`r (2 Qv[2] + Qv[4] + Qv[7]), "C+", Global`r (2 Qv[2] + Qv[4] + Qv[7]), "E2&E1", -Qv[1]/2 - Qv[2], "p1", -Qv[1],
         "E4&E5", -Qv[4] - Qv[5]/2, "E5&E6", -3 Qv[5]/2 - Qv[6]/3, "p6", -Qv[6], "p7", -Qv[7]];
       thWrong = thetaOf[u, p, t, P2, cWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with a wrong coefficient in c_b (" <> ToString[InputForm[cWrong]] <> ") it falls outside", Abs[thWrong] > E];
       lamWrong = Switch[c["model"], "A1", 4/27, "A2", -1/4, "A3", 27/256, "C", If[p === "C-", (1 + Global`r)^2, (1 - Global`r)^2]];
       thLam = thetaOf[u, p, t, P2, Automatic, lamWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with the critical value of the wrong model (" <> ToString[InputForm[lamWrong]] <> ") it falls outside", Abs[thLam] > E];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": the lift N_b + 1 falls outside (|ell_cont - ell1 - 2 pi i (N_b + 1)| > E_b)", Abs[ellC - e1 - 2 Pi I (liftN[p] + 1)] > E]]],
    {t, tUse}]], {a, encList}];
(* the C pair swapped: every C- file against every C+ file *)
Do[If[am["cornerKey"] === "C-" && ap["cornerKey"] === "C+",
   Do[If[t >= Max[am["t0"], ap["t0"]],
     ctrl["C3 t = " <> ToString[t] <> ": the C pair swapped (u_{C+} against " <> am["tag"] <> ", u_{C-} against " <> ap["tag"] <> ") falls outside",
      Abs[thetaOf[truth[t]["C+"], "C-", t, P2]] > EofT[am, t] && Abs[thetaOf[truth[t]["C-"], "C+", t, P2]] > EofT[ap, t]]], {t, tList}]], {am, encList}, {ap, encList}];

section["C4  table: |theta_b| against E_b(t)"];
Print["  file                                   t    |theta_b|      E_b(t)        |theta|/E_b    |c_b(t)|       lift N (continued log; should be an integer)"];
Do[Print["  ", StringPadRight[r[[1]], 38], StringPadLeft[ToString[r[[2]]], 3], "   ", StringPadRight[sfE[r[[3]]], 15], StringPadRight[sfE[r[[4]]], 14], StringPadRight[sfE[r[[3]]/r[[4]]], 15],
   StringPadRight[sfE[r[[5]]], 15], N[Chop[r[[6]], 10^-12], 12]], {r, rows}];
Do[Module[{sel = Select[rows, #[[1]] == tg &]}, If[sel =!= {}, Print["  ", StringPadRight[tg, 38], " max |theta|/E_b over t = ", sel[[All, 2]], ": ", sfE[Max[sel[[All, 3]]/sel[[All, 4]]]]]]], {tg, Union[rows[[All, 1]]]}];
Print["  bounds files compared: ", Length[encList], ";  corners covered: ", Union[#["cornerKey"] & /@ encList], " of 8"];
summaryExit[];
