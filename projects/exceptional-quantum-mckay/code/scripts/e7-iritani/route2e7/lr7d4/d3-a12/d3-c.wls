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
(* d3-c.wls CHART -- agent d3-a12: NUMERICAL SANITY (not part of the proof).  CHART = E2E1, p1 or p7.
   The bounds of d3-b.wls against the exact fibre: at sample points (t = 8, 12, 16; offsets across the widened range; five phases of
   lambda) the upper-sheet fibre point over Lambda = kappa_p lambda is computed at 90 digits by iterating the exact base system and node
   equation (Levi form of LR7/a1), the arm roots by NSolve, and then, INDEPENDENTLY of the chart formulas of d3charts.wl, the exact
   parameter from the ROOTS:  E2&E1  lamEx = -e2 e3/(e2 + e3)^2 (e1 the root of largest modulus);  p1  lamEx = -v1 v2 v3 with
   v_i = (e_i/a1 - c)/s, s = sqrt(1 - 3 Q1 a2/a1^2), c = (1 - s)/3;  p7  lamEx = -g1 g2/(g1 + g2)^2.  theta = log(lamEx/lambda).
   Checks (each over all resolved samples): |theta| <= Theta;  |theta - thetaLead| <= Theta2;  p1: max_{i != j} |phi_i - phi_j| <= PhiBar;
   the Cauchy bound |d theta/d log lambda| <= 2 ThetaC at t = 8 (central differences);  the fibre point satisfies the RAW orbit-sum
   equations S_i(Q, w) = sigma_i (i != 3), S_3 = sigma_3 - lambda_C (independent of the Levi form) at t = 8;  at the critical value
   (lamEx = lambdaStar) the colliding pair is the certified one and lambda/(lambdaStar (1 + c_p)) lies in the C1 enclosure.
   Non-vacuity: max |theta|/Theta >= 1/10.  Controls (each must be violated at >= 1 sample): a majorant term dropped; a wrong first
   correction in thetaLead (against Theta2); for p1 the y^{-1/2} term of PhiBar dropped. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Global`pkgGet[myDir <> "d3charts.wl"];
argC = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "E2E1"];
nm = Switch[argC, "E2E1", "E2&E1", "p1", "p1", "p7", "p7", _, Print["unknown chart ", argC]; Exit[2]];
Print["d3-c.wls  ", DateString[], "   chart ", nm, "   (numerical sanity; not part of the proof)"];
eBt = 1832/10^5; buildBase[12, eBt^2];
ch = Switch[nm, "E2&E1", chartE2E1[], "p1", chartP1[], "p7", chartP7[]];
row = cornerRow[nm]; kOff = ch["k"];
prec = 90;
rangeW = <|"E2&E1" -> {-13/16, 3/4}, "p1" -> {-125/64, Infinity}, "p7" -> {-77/16, Infinity}|>[nm];
offs = Switch[nm, "E2&E1", {-13/16, -3/4, -1/2, -1/4, 0, 1/4, 1/2, 11/16, 3/4},
   "p1", {-125/64, -121/64, -7/4, -3/2, -1, -1/2, 0, 1, 3}, "p7", {-77/16, -19/4, -4, -3, -2, -1, 0, 2}];
phases = {0, 7/10, Pi/2, Pi, 3 Pi/2};
tList = {8, 12, 16};

(* ---------- the exact fibre (upper sheet) ---------- *)
setT[t_] := (
   Qn = Table[N[Exp[2 Pi I marksE[[k]]/48 - ddE[[k]] t], prec], {k, 7}];
   sigN = sigE /. Qv[k_] :> Qn[[k]];
   RtN = Expand[RW /. Qv[k_] :> Qn[[k]]];   (* no N[]: it would turn aS[1] into aS[1.] *)
   MpN = N[(1/row["kappaOverKappaC"]) /. Qv[k_] :> Qn[[k]], prec];);
fibre[lamN_] := Module[{lC = lamN/MpN, u = ConstantArray[1, 6], w3, un, w3n, rr, it = 0, err = 1},
   w3 = -lC;
   While[err > 10^-(prec - 8) && it < 200,
    rr = RtN /. Thread[baseSyms -> u] /. Ww -> 1/w3;
    un = sigN[[eqIdx]] - rr[[eqIdx]];
    w3n = sigN[[3]] - lC - (RtN[[3]] /. Thread[baseSyms -> un] /. Ww -> 1/w3);
    err = Max[Abs[un - u], Abs[w3n - w3]/Max[1, Abs[w3]]]; u = un; w3 = w3n; it++];
   <|"u" -> u, "w3" -> w3, "lC" -> lC, "it" -> it, "err" -> err|>];
cubicRoots[fb_] := Module[{a1 = fb["u"][[1]], a2 = fb["u"][[2]]},
   mu /. NSolve[mu^3 - a1 mu^2 + Qn[[1]] a2 mu - Qn[[1]]^2 Qn[[2]] fb["w3"] == 0, mu, WorkingPrecision -> prec - 5]];
quadRoots[fb_] := Module[{g = fb["u"][[6]], dsc}, dsc = Sqrt[g^2 - 4 Qn[[7]] fb["w3"]]; {(g + dsc)/2, (g - dsc)/2}];
quartRoots[fb_] := Module[{b1 = fb["u"][[5]], b2 = fb["u"][[4]], b3 = fb["u"][[3]]},
   mu /. NSolve[mu^4 - b1 mu^3 + Qn[[6]] b2 mu^2 - Qn[[6]]^2 Qn[[5]] b3 mu + Qn[[6]]^3 Qn[[5]]^2 Qn[[4]] fb["w3"] == 0, mu, WorkingPrecision -> prec - 5]];
(* the exact parameter from the roots, independent of the chart formulas *)
lamExRoots[fb_] := Module[{ee, e1, rest, a1, al, sA, cA, vv},
   Switch[nm,
    "E2&E1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; rest = Rest[ee]; -rest[[1]] rest[[2]]/(rest[[1]] + rest[[2]])^2,
    "p1", ee = cubicRoots[fb]; a1 = fb["u"][[1]]; al = Qn[[1]] fb["u"][[2]]/a1^2; sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3;
      vv = (ee/a1 - cA)/sA; -Times @@ vv,
    "p7", ee = quadRoots[fb]; -ee[[1]] ee[[2]]/(ee[[1]] + ee[[2]])^2]];
phiDiffMax[fb_] := Module[{ee = cubicRoots[fb], a1 = fb["u"][[1]], al, sA, cA, vv, ph},
   al = Qn[[1]] fb["u"][[2]]/a1^2; sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3; vv = (ee/a1 - cA)/sA;
   ph = Log[1 + cA/(sA vv)];
   Max[Abs[ph[[1]] - ph[[2]]], Abs[ph[[2]] - ph[[3]]], Abs[ph[[1]] - ph[[3]]]]];
thetaAt[lamN_] := Module[{fb = fibre[lamN]}, Log[lamExRoots[fb]/lamN]];
(* the exact parameter by the chart formula (well conditioned at the collision; used only for the critical-value iteration, where the
   roots of the colliding pair lose half their digits):  E2&E1 -be vB^3/(al vB - be)^2 (vB the root of v^3 - v^2 + al v - be nearest 1),
   p1 (c^2 (1 - 2c) - be)/s^3,  p7 -Q7 w3/g^2 (identities of d3-a A2) *)
lamExChart[fb_] := Module[{a1 = fb["u"][[1]], a2 = fb["u"][[2]], al, be, vB, sA, cA},
   al = Qn[[1]] a2/a1^2; be = Qn[[1]]^2 Qn[[2]] fb["w3"]/a1^3;
   Switch[nm,
    "E2&E1", vB = First[SortBy[vv /. NSolve[vv^3 - vv^2 + al vv - be == 0, vv, WorkingPrecision -> prec - 5], Abs[# - 1] &]]; -be vB^3/(al vB - be)^2,
    "p1", sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3; (cA^2 (1 - 2 cA) - be)/sA^3,
    "p7", -Qn[[7]] fb["w3"]/fb["u"][[6]]^2]];
(* raw orbit sums at the fibre point (independent of the Levi form): relative defects *)
orbitDefect[fb_] := Module[{ee = SortBy[cubicRoots[fb], -Abs[#] &], ff = quartRoots[fb], gg = quadRoots[fb], w, terms, defs},
   w = {ee[[1]], ee[[1]] ee[[2]]/Qn[[1]], fb["w3"], ff[[1]] ff[[2]] ff[[3]]/(Qn[[6]]^2 Qn[[5]]), ff[[1]] ff[[2]]/Qn[[6]], ff[[1]], gg[[1]]};
   defs = Table[terms = ((Times @@ (Qn^(fwE[[i]] - #))) (Times @@ (w^(CartE . #)))) & /@ orbsE[[i]];
     Abs[Total[terms] - If[i == 3, sigN[[3]] - fb["lC"], sigN[[i]]]]/Total[Abs[terms]], {i, 7}];
   Max[defs]];

(* ---------- bound functions (numerical values) ---------- *)
bnd[e_, t_, y_] := evNum[e, {ep -> N[Exp[-t/2], prec], yP -> y, yM -> 1/y}];
ThetaDrop = Switch[nm, "E2&E1", {ch["Theta"] - Ups[ch["aux"]["q"]], ch["Theta"] - 2 Ups[ch["aux"]["beta"]]},
   "p1", {ch["Theta"] - Ups[ch["aux"]["Xb"]]}, "p7", {ch["Theta"] - Ups[ch["aux"]["q"]]}];
leadWrong = Switch[nm, "E2&E1", -(2 Qv[1] lam + Qv[2] + Qv[2]/lam), "p1", Qv[1] + Qv[1]^2/(4 lam), "p7", -Qv[7] (1 + 1/lam)];
PhiDrop = If[nm === "p1", 2 Ups[(1/2) ch["aux"]["C"] Inv1m[3 ch["aux"]["A"]]], None];

section["samples"];
rows = {};
Do[setT[tt];
  Do[Module[{y = N[Exp[s tt], prec], lamN, fb, lex, th, thL, thLW, rTh, rTh2, rDrop, rW, rPhi, rPhiD, acc},
     lamN = y Exp[I N[ph, prec]];
     fb = fibre[lamN];
     lex = lamExRoots[fb]; th = Log[lex/lamN];
     thL = N[ch["thetaLead"] /. Qv[k_] :> Qn[[k]] /. lam -> lamN, prec];
     thLW = N[leadWrong /. Qv[k_] :> Qn[[k]] /. lam -> lamN, prec];
     acc = Accuracy[th - thL];
     rTh = Abs[th]/bnd[ch["Theta"], tt, y];
     rTh2 = Abs[th - thL]/bnd[ch["Theta2"], tt, y];
     rDrop = (Abs[th]/bnd[#, tt, y]) & /@ ThetaDrop;
     rW = Abs[th - thLW]/bnd[ch["Theta2"], tt, y];
     If[nm === "p1", rPhi = phiDiffMax[fb]/bnd[ch["PhiBar"], tt, y]; rPhiD = phiDiffMax[fb]/bnd[PhiDrop, tt, y], rPhi = 0; rPhiD = 0];
     AppendTo[rows, <|"t" -> tt, "s" -> s, "ph" -> ph, "it" -> fb["it"], "err" -> fb["err"], "acc" -> acc, "theta" -> th, "rTh" -> rTh, "rTh2" -> rTh2,
       "rDrop" -> rDrop, "rW" -> rW, "rPhi" -> rPhi, "rPhiD" -> rPhiD, "boundTh2" -> bnd[ch["Theta2"], tt, y]|>]],
   {s, offs}, {ph, phases}];
  Print["  t = ", tt, ": ", Count[rows, r_ /; r["t"] == tt], " samples;  max |theta|/Theta = ", NumberForm[Max[Select[rows, #["t"] == tt &][[All, "rTh"]]], 4],
   ";  max |theta - thetaLead|/Theta2 = ", NumberForm[Max[Select[rows, #["t"] == tt &][[All, "rTh2"]]], 4],
   If[nm === "p1", ";  max |phi_i - phi_j|/PhiBar = " <> ToString[NumberForm[Max[Select[rows, #["t"] == tt &][[All, "rPhi"]]], 4]], ""]],
  {tt, tList}];
(* resolution: the base iteration converged, and theta - thetaLead is known to at least 6 digits below the Theta2 bound *)
resolved = Select[rows, #["err"] < 10^-60 && #["acc"] > -Log10[#["boundTh2"]] + 6 &];
Print["  ", Length[rows], " samples, ", Length[resolved], " resolved (iteration converged to 1e-60 and theta - thetaLead accurate to 1e-6 of the Theta2 bound)"];
chk[nm <> ": at least 90% of the samples are resolved", Length[resolved] >= 0.9 Length[rows]];
chk[nm <> ": |theta| <= Theta at every resolved sample (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rTh"]]], 5]] <> ")", Max[resolved[[All, "rTh"]]] <= 1];
chk[nm <> ": non-vacuity: max |theta|/Theta >= 1/10", Max[resolved[[All, "rTh"]]] >= 1/10];
chk[nm <> ": |theta - thetaLead| <= Theta2 at every resolved sample (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rTh2"]]], 5]] <> ")", Max[resolved[[All, "rTh2"]]] <= 1];
Print["  max |theta - thetaLead|/Theta2 = ", NumberForm[Max[resolved[[All, "rTh2"]]], 5], " (sharpness of the second-order majorant)"];
Do[ctrl[nm <> ": the majorant with a term dropped (" <> ToString[i] <> ") is violated by the exact theta at " <>
    ToString[Count[resolved, r_ /; r["rDrop"][[i]] > 1]] <> " of " <> ToString[Length[resolved]] <> " samples", Count[resolved, r_ /; r["rDrop"][[i]] > 1] >= 1],
  {i, Length[ThetaDrop]}];
ctrl[nm <> ": a wrong first correction in thetaLead (" <> ToString[leadWrong, InputForm] <> ") violates the second-order bound Theta2 at " <>
   ToString[Count[resolved, r_ /; r["rW"] > 1]] <> " of " <> ToString[Length[resolved]] <> " samples", Count[resolved, r_ /; r["rW"] > 1] >= 1];
If[nm === "p1",
  chk["p1: max_{i != j} |phi_i - phi_j| <= PhiBar at every resolved sample (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rPhi"]]], 5]] <> ")", Max[resolved[[All, "rPhi"]]] <= 1];
  chk["p1: non-vacuity of PhiBar: max ratio >= 1/10", Max[resolved[[All, "rPhi"]]] >= 1/10];
  ctrl["p1: PhiBar with its y^{-1/2} term dropped is violated at " <> ToString[Count[resolved, r_ /; r["rPhiD"] > 1]] <> " samples", Count[resolved, r_ /; r["rPhiD"] > 1] >= 1]];

section["Cauchy bound (t = 8, phase 7/10, central differences)"];
setT[8];
Module[{cr = {}, hstep = 10^-12, sC},
  sC = Select[offs, (# >= rangeW[[1]] + 1/16) && (rangeW[[2]] === Infinity || # <= rangeW[[2]] - 1/16) &];
  Do[Module[{y = N[Exp[8 s], prec], lamN, d1, bC},
     lamN = y Exp[I N[7/10, prec]];
     d1 = (thetaAt[lamN Exp[N[hstep, prec]]] - thetaAt[lamN Exp[-N[hstep, prec]]])/(2 N[hstep, prec]);
     bC = 2 bnd[ch["Theta"] /. {yP -> (33/20) yP, yM -> (33/20) yM}, 8, y];
     AppendTo[cr, {s, Abs[d1], bC}]], {s, sC}];
  Print["  {s, |d theta/d log lambda|, 2 ThetaC}: ", N[cr, 4]];
  chk[nm <> ": |d theta/d log lambda| <= 2 ThetaC at all sampled offsets of the usable range (t = 8)", AllTrue[cr, #[[2]] <= #[[3]] &]]];

section["raw orbit sums at the fibre point (t = 8, phase 7/10; independent of the Levi form)"];
loadSigma[];
setT[8];
Module[{defs = Table[orbitDefect[fibre[N[Exp[8 s], prec] Exp[I N[7/10, prec]]]], {s, offs}]},
  Print["  relative defects max_i |S_i(Q, w) - target_i|/sum|terms|: ", N[defs, 3]];
  chk[nm <> ": the computed fibre points satisfy the raw orbit-sum equations to relative 1e-50", Max[defs] < 10^-50]];

section["the critical value: lamEx = lambda*, the colliding pair, and the C1 enclosure"];
Do[setT[tt];
  Module[{lamN = N[row["lamStar"], prec], fb, lex, th, it = 0, ee, cN, rho, Eb, pairOK, encOK},
   (* lambda = lambdaStar e^{-theta(lambda)} by iteration (theta varies slowly), theta from the chart formula *)
   While[it < 30, fb = fibre[lamN]; th = Log[lamExChart[fb]/lamN]; lamN = N[row["lamStar"], prec] Exp[-th]; it++];
   fb = fibre[lamN]; lex = lamExChart[fb];
   Print["  t = ", tt, ": chart formula against the roots at the critical point: |lamEx(chart) - lamEx(roots)| = ", ScientificForm[N[Abs[lex - lamExRoots[fb]], 3]]];
   cN = N[row["c"] /. Qv[k_] :> Qn[[k]], prec];
   rho = lamN/(row["lamStar"] (1 + cN));
   Eb = Switch[nm, "E2&E1", (Global`pkgGet[lr7c1Dir <> "/c1-a12/data/enc-E2E1.m"]["Epoly"] /. Global`s -> Exp[-tt/2]),
     "p1", (Global`pkgGet[lr7c1Dir <> "/c1-a12/data/enc-p1.m"]["Epoly"] /. Global`s -> Exp[-tt/2]),
     "p7", (Global`pkgGet[lr7c1Dir <> "/c1-a12/data/enc-p7.m"]["Epoly"] /. Global`s -> Exp[-tt/2])];
   Switch[nm,
    "E2&E1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; pairOK = Abs[ee[[2]] - ee[[3]]] < 10^-30 && Abs[ee[[1]]] > 2 Abs[ee[[2]]],
    "p1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; pairOK = Abs[ee[[1]] - ee[[2]]] < 10^-30 && Abs[ee[[2]]] > 1.5 Abs[ee[[3]]],
    "p7", ee = quadRoots[fb]; pairOK = Abs[ee[[1]] - ee[[2]]] < 10^-30];
   encOK = Abs[Log[rho]] <= N[Eb, 20];
   Print["  t = ", tt, ": lamEx - lambdaStar = ", ScientificForm[N[Abs[lex - row["lamStar"]], 5]], ", |root moduli| ", N[Abs[ee], 8],
    ", |Log rho| = ", ScientificForm[N[Abs[Log[rho]], 5]], " vs C1's E_b(t) = ", ScientificForm[N[Eb, 5]]];
   chk[nm <> ", t = " <> ToString[tt] <> ": at the critical value the colliding pair is the certified one (" <>
     Switch[nm, "E2&E1", "the two smallest roots, e2 = e3", "p1", "the two largest roots", "p7", "g1 = g2"] <> ")", pairOK];
   chk[nm <> ", t = " <> ToString[tt] <> ": the critical value lambda = lambdaStar e^{-theta} lies in the C1 enclosure |Log(lambda/(lambdaStar (1 + c_p)))| <= E_b(t)", encOK]],
  {tt, tList}];
summaryExit[];
