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
(* a12-c.wls -- agent c1-a12 (E7 stage C1): NUMERICAL SANITY of the certified enclosures (high-precision floats; NOT part of the proof).
   C1  the fixed point of the wall map F_b, computed by iteration at 100 digits at t = 5, 11/2, 6, 7, 8, 10, 12, 15, 20: it lies in the polydisc
       P_b(s) of data/enc-*.m, and |Log rho_b| <= E_b(t) (the ratio is reported).
   C2  the same critical values against the exact fibre values of LR7/a1 (data/e7-corners-num.m, 120 digits) at t = 10, 15, 20.
   C3  against the tracked critical values of track7 (route2e7-track-plot.tsv, the continued logarithms ell_b = log|u_b| + i arg_b, about 7-8
       decimals) at t = 5, 5.05, .., 6 for the labels 3 and 2 (for 2'' the file's precision is far above E_b): ell_b - ell1_b - 2 pi i N_b, N_b of
       LR7/a1 (4, 5, 4 for labels 3, 2, 2''), has modulus <= E_b(t) + 3e-7 (allowance for the rounding of the file).
   Controls: a wrong c_b, and a wrong lift N_b, make the comparisons fail. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "a12-lib.wl"}]];
Print["a12-c.wls   ", DateString[], "   (numerical sanity; not part of the proof)"];
myCorners = {"E2&E1", "p1", "p7"};
enc = <|"E2&E1" -> Global`pkgGet[FileNameJoin[{myDir, "data", "enc-E2E1.m"}]], "p1" -> Global`pkgGet[FileNameJoin[{myDir, "data", "enc-p1.m"}]], "p7" -> Global`pkgGet[FileNameJoin[{myDir, "data", "enc-p7.m"}]]|>;
EbAt[cor_, tt_] := enc[cor]["Epoly"] /. Global`s -> Exp[-tt/2];
prec = 100;

(* the wall map at the numerical point *)
hNum[al_] := 4 (9 al - 2 + 2 (1 - 3 al)^(3/2))/(27 al^2);
bPlusNum[al_] := (9 al - 2 - 2 (1 - 3 al)^(3/2))/27;
fixedPoint[cor_, tt_] := Module[{Qn, sig, rulesQ, u, uN, W, it = 0, dev = 1, Wof, Rof, lamC, row = cornerRow[cor], M, rho, c},
   Qn = Table[N[Exp[2 Pi I marksE[[k]]/48 - ddE[[k]] tt], prec], {k, 7}];
   rulesQ = Thread[QQ -> Qn];
   sig = N[sigE /. rulesQ, prec];
   Wof[uu_] := Switch[cor,
     "E2&E1", Module[{al = Qn[[1]] uu[[2]]/uu[[1]]^2}, 4 Qn[[2]] uu[[1]]/(uu[[2]]^2 hNum[al])],
     "p1", Module[{al = Qn[[1]] uu[[2]]/uu[[1]]^2}, Qn[[1]]^2 Qn[[2]]/(uu[[1]]^3 bPlusNum[al])],
     "p7", 4 Qn[[7]]/uu[[6]]^2];
   Rof[uu_, w_] := (RW /. Join[Thread[baseSyms -> uu], {Ww -> w}, rulesQ]);
   u = N[ConstantArray[1, 6], prec];
   While[it < 400 && dev > 10^-(prec - 15), W = Wof[u]; uN = sig[[baseIdx]] - Rof[u, W][[baseIdx]]; dev = Max[Abs[uN - u]]; u = uN; it++];
   W = Wof[u];
   lamC = sig[[3]] - 1/W - Rof[u, W][[3]];
   M = Times @@ (Qn^row["varpiMinusOmega3"]);
   c = row["c"] /. rulesQ;
   rho = M lamC/(row["lamStar"] (1 + c));
   <|"u" -> u, "v" -> u - sig[[baseIdx]], "W" -> W, "lambda" -> M lamC, "rho" -> rho, "theta" -> Log[rho], "its" -> it, "dev" -> dev, "s" -> N[Exp[-tt/2], prec]|>];

section["C1  fixed points at 100 digits: polydisc and |Log rho_b| <= E_b(t)"];
tList = {5, 11/2, 6, 7, 8, 10, 12, 15, 20};
own = <||>;
Do[Module[{fp, rad = enc[cor]["polydisc"]["radii"], inP, ratio},
   fp = fixedPoint[cor, tt]; own[{cor, tt}] = fp;
   inP = AllTrue[Range[6], Abs[fp["v"][[#]]] <= rad[[#, 1]] fp["s"]^rad[[#, 2]] &];
   ratio = Abs[fp["theta"]]/EbAt[cor, tt];
   Print["  ", StringPadRight[cor, 6], " t = ", StringPadRight[ToString[tt], 5], ": iterations ", fp["its"], ", |theta| = ", sci[Abs[fp["theta"]]], ", E_b(t) = ", sci[EbAt[cor, tt]],
    ", ratio ", NumberForm[N[ratio], 4], ";  max_j |v_j|/(K_j s^n_j) = ", NumberForm[N[Max[Table[Abs[fp["v"][[j]]]/(rad[[j, 1]] fp["s"]^rad[[j, 2]]), {j, 6}]]], 4]];
   chk["C1 " <> cor <> " t = " <> ToString[tt] <> ": the numerical fixed point converged, lies in the polydisc, and |Log rho_b| <= E_b(t)",
    fp["dev"] < 10^-50 && inP && ratio < 1]], {cor, myCorners}, {tt, tList}];

section["C2  against the exact fibre values of LR7/a1 (e7-corners-num.m) at t = 10, 15, 20"];
numLR = Global`pkgGet[lr7Dir <> "/a1/data/e7-corners-num.m"];
Do[Module[{lr = numLR["num"][tt][cor]["lambda"], mine = own[{cor, tt}]["lambda"], rel},
   rel = Abs[mine/lr - 1];
   Print["  ", StringPadRight[cor, 6], " t = ", tt, ": |lambda_own/lambda_LR7 - 1| = ", sci[rel]];
   chk["C2 " <> cor <> " t = " <> ToString[tt] <> ": the own fixed point gives LR7's critical value lambda = u_b/kappa_p to 10^-60", rel < 10^-60]], {cor, myCorners}, {tt, {10, 15, 20}}];

section["C3  against track7 (route2e7-track-plot.tsv), t in [5, 6]"];
tsv = Global`pkgImport[projDir <> "/work/route2e7/track7/route2e7-track-plot.tsv", "TSV"];
hdr = First[tsv]; rowsT = Rest[tsv];
colOf[lab_] := Module[{iL = First[Flatten[Position[hdr, "log|u_" <> lab <> "|"]]], iA = First[Flatten[Position[hdr, "arg_" <> lab]]]}, {iL, iA}];
Nlift = <|"E2&E1" -> cornerRow["E2&E1"]["N"], "p1" -> cornerRow["p1"]["N"], "p7" -> cornerRow["p7"]["N"]|>;
Print["  lift integers N_b (LR7/a1): ", Nlift];
thetaTrk[cor_, rw_, Nb_] := Module[{lab = cornerRow[cor]["label"], cols, tt = rw[[1]], ell, ell1v},
   cols = colOf[lab]; ell = rw[[cols[[1]]]] + I rw[[cols[[2]]]];
   ell1v = N[enc[cor]["ell1"][tt], 30];
   ell - ell1v - 2 Pi I Nb];
Do[Module[{sel = Select[rowsT, 5 - 10^-9 <= #[[1]] <= 6 + 10^-9 &], th, worst, okAll},
   th = Table[{rw[[1]], Abs[thetaTrk[cor, rw, Nlift[cor]]], N[EbAt[cor, rw[[1]]]]}, {rw, sel}];
   worst = MaximalBy[th, #[[2]]/#[[3]] &][[1]];
   okAll = AllTrue[th, #[[2]] <= #[[3]] + 3 10^-7 &];
   Print["  ", StringPadRight[cor, 6], " (label ", cornerRow[cor]["label"], "): ", Length[sel], " grid points; largest |theta|/E_b = ", NumberForm[worst[[2]]/worst[[3]], 4], " at t = ", worst[[1]],
    " (|theta| = ", sci[worst[[2]]], ", E_b = ", sci[worst[[3]]], ")"];
   chk["C3 " <> cor <> ": the tracked continued log of label " <> cornerRow[cor]["label"] <> " satisfies |ell_b - ell1_b - 2 pi i N_b| <= E_b(t) + 3e-7 at every grid point of [5, 6], N_b = " <> ToString[Nlift[cor]], okAll]],
  {cor, {"E2&E1", "p1"}}];
(* p7: the file's rounding (about 1e-7) is far above E_b (< 2e-13): only the lift and the size are checked *)
Module[{sel = Select[rowsT, 5 - 10^-9 <= #[[1]] <= 6 + 10^-9 &], mx},
  mx = Max[Table[Abs[thetaTrk["p7", rw, Nlift["p7"]]], {rw, sel}]];
  Print["  p7     (label 2''): max |ell_b - ell1_b - 2 pi i N_b| on the grid of [5, 6] = ", sci[mx], " (the file's rounding is about 1e-7)"];
  chk["C3 p7: the tracked continued log of label 2'' agrees with ell1_b + 2 pi i N_b to 3e-7 on [5, 6], N_b = " <> ToString[Nlift["p7"]], mx < 3 10^-7]];
(* own fixed point vs track7 at t = 5, 6 *)
Do[Module[{rw = SelectFirst[rowsT, Abs[#[[1]] - tt] < 10^-9 &], d},
   d = Abs[thetaTrk[cor, rw, Nlift[cor]] - own[{cor, tt}]["theta"]];
   chk["C3 " <> cor <> " t = " <> ToString[tt] <> ": theta from track7 equals Log rho_b of the own fixed point to 3e-7 (|difference| = " <> sci[d] <> ")", d < 3 10^-7]],
  {cor, myCorners}, {tt, {5, 6}}];

section["C4  controls"];
Module[{rw = SelectFirst[rowsT, Abs[#[[1]] - 5] < 10^-9 &]},
  ctrl["C4 E2&E1: with the lift N_b + 1 the tracked log is NOT in the enclosure at t = 5", Abs[thetaTrk["E2&E1", rw, Nlift["E2&E1"] + 1]] > EbAt["E2&E1", 5] + 3 10^-7];
  ctrl["C4 p1: with the lift N_b - 1 the tracked log is NOT in the enclosure at t = 5", Abs[thetaTrk["p1", rw, Nlift["p1"] - 1]] > EbAt["p1", 5] + 3 10^-7]];
Module[{fp = own[{"E2&E1", 5}], Qn = Table[N[Exp[2 Pi I marksE[[k]]/48 - ddE[[k]] 5], prec], {k, 7}], cW, rhoW},
  cW = -Qn[[1]]/2 - Qn[[2]];                                         (* wrong c_b *)
  rhoW = fp["lambda"]/(cornerRow["E2&E1"]["lamStar"] (1 + cW));
  ctrl["C4 E2&E1: with the wrong first correction c = -Q1/2 - Q2, |Log rho| exceeds E_b(5)", Abs[Log[rhoW]] > EbAt["E2&E1", 5]]];
Module[{fp = own[{"p7", 8}], Qn = Table[N[Exp[2 Pi I marksE[[k]]/48 - ddE[[k]] 8], prec], {k, 7}], rhoW},
  rhoW = fp["lambda"]/(cornerRow["p7"]["lamStar"] (1 - Qn[[7]]));
  ctrl["C4 p7: with the wrong first correction c = -Q7, |Log rho| exceeds E_b(8)", Abs[Log[rhoW]] > EbAt["p7", 8]]];

summaryExit[];
