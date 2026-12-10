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
(* s1-a.wls -- agent c3-one, step A: the inputs, the exact form of the positions, the window lemma (Step 5), the COMPLETE list of conditions
   with their exact leading forms and expected signs, the combinatorial type at t = infinity compared with LR7/b, numerical sanity of every
   sign at t = 5, 6, 8, 10, 15, 20 (NOT a certificate), and a first timing.  Writes data/s1-conds.m.
   A0  input files and their sha256
   A1  the exact form of the positions: ell1_b + 2 pi i N_b = L_b t + l_b + i pi y_b + psi_b (exact identity with C1's ell1), the corner
       table LR7/a1/e7-corners.m, the orders o_b, y_b in (1/24) Z, the pairs with equal limiting argument
   A2  interval library self-tests (numerical containment, sanity)
   A3  H_b(s) encloses psi_b/s^o_b at t = 5, 10, 20 (numerical sanity)
   A4  the window lemma (certified): sup_{t >= 5} |psi_b + theta_b| < pi/2 for every b
   A5  the conditions: enumeration, exact classification, exact decomposition of every margin, the leading normalised forms F0 (certified
       interval sign at t = infinity), expected signs, degenerate margins
   A6  the combinatorial type at t = infinity against LR7/b (b-geom.m): crossing lift intervals, vertex lifts and types, plateau sides
   A7  numerical sanity: every margin has its expected sign on the 400-digit critical values at t = 5, 6, 8, 10, 15, 20
   A8  first evaluation on [5, 6] and on the tail box [20, infinity) (timing)
   Arguments: none. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s1-lib.wl"}]];
Print["s1-a.wls  ", DateString[], "  ", $Version, "  myDir = ", myDir];

section["A0  input files"];
Do[chk["sha256 of " <> f <> " = " <> StringTake[shaExpected[f], 16] <> "...", sha256Hex[f] === shaExpected[f]], {f, Keys[shaExpected]}];

section["A1  the exact form of the positions"];
crn = Global`pkgGet[cornFile];
Print["  tracker order: ", labT, ";  corners: ", cornerJ /@ Range[nL]];
chk["the C1 file lists the tracker order (2, 4, 2', 1, 1', 2'', 3', 3) and the order by modulus 4 < 1 < 3 < 3' < 2 < 2'' < 2' < 1'",
  enc["trackerOrder"] === labT && enc["orderByModulus"] === {"4", "1", "3", "3'", "2", "2''", "2'", "1'"}];
chk["t0 = 5 and s0 = 41043/500000 in the C1 file", enc["t0"] == 5 && enc["s0"] == 41043/500000];
(* the corner table of LR7/a1 against the C1 bounds file *)
Module[{ok = True},
  Do[Module[{p = cornerJ[j], cr},
     cr = crn["corners"][p];
     If[! (cr["label"] === labT[[j]] && cr["trackerIndex"] == j && cr["level"] == levJ[j] && cr["phaseOverPi"] == bnd[j]["phaseOverPi"] &&
          Simplify[cr["lamStar"] - bnd[j]["lamstar"]] === 0 && cr["logLamStarCan"] === bnd[j]["logLamStarCan"] && Expand[cr["c"] - bnd[j]["c"]] === 0 && cr["g"] == bnd[j]["g"]),
      ok = False; Print["  MISMATCH at ", p]]], {j, nL}];
  chk["LR7/a1's corner table (e7-corners.m) agrees with the C1 bounds file in label, tracker index, level, phase, lambda*, log lambda*_can, c_p, g_p for all eight corners", ok]];
chk["LR7/a1's numerical lifts N (track7) equal the hypothesis N = (5, 4, 4, 0, 4, 4, 4, 4) in tracker order",
  Table[crn["corners"][cornerJ[j]]["N"], {j, nL}] === NHyp];
(* exact decomposition ell1_b + 2 pi i N_b = L_b t + l_b + i pi y_b + psi_b *)
canonL[e_] := Expand[e /. {Log[q_?(Element[#, Rationals] && # > 0 &)] :> (logVecOf[q] . {Log[2], Log[3], Log[5]}), Log[x_] :> Log[Expand[x]]}];
qRules[tv_] := Join[Table[Global`Qv[k] -> Exp[I Pi marks7[[k]]/24 - dd7[[k]] tv], {k, 7}], {Global`r -> Exp[I Pi/12 - tv/2]}];
psiExact[j_, tv_] := Log[1 + (cExprV[[j]] /. qRules[tv])] + If[isC[j], 2 Log[1 + sigCV[[j]] Exp[I Pi/12 - tv/2]], 0];
recon[j_, tv_] := levJ[j] tv + avec[j] . {Log[2], Log[3], Log[5]} + I Pi (yJ[j] - 2 NV[[j]]) + psiExact[j, tv];
chk["EXACT: ell1_b(t) (C1's Function) = L_b t + l_b + i pi (y_b - 2 N_b) + psi_b(t) for all eight labels, l_b = log|lambda*_b| (0 at C), psi_b = Log(1 + c_b) (+ 2 Log(1 -+ r) at C-+)",
  AllTrue[Range[nL], canonL[bnd[#]["ell1"][tsym] - recon[#, tsym]] === 0 &]];
chk["the same identity numerically at t = 5, 37/5, 20 (sanity; 60 digits)", AllTrue[Flatten[Table[Abs[N[bnd[j]["ell1"][tv], 60] - N[recon[j, tv], 60]] < 10^-50, {j, nL}, {tv, {5, 37/5, 20}}]], TrueQ]];
Print["  L = ", levJ /@ Range[nL], ";  l (log-vectors of |lambda*|) = ", avec /@ Range[nL], ";  y = ", yJ /@ Range[nL]];
Print["  psi orders o = ", oS /@ Range[nL], ";  c orders ", cOrd /@ Range[nL], ";  E orders ", Eord /@ Range[nL]];
chk["the c-term expansion reproduces C1's cAlongPathS exactly (Q_k = e^{i pi marks_k/24} s^{2 dd_k}, r = e^{i pi/12} s)",
  AllTrue[Range[nL], Expand[Total[Map[#[[2]] Exp[I Pi #[[3]]] Global`s^#[[1]] &, cTerms[#]]] - bnd[#]["cAlongPathS"]] === 0 &]];
chk["y_b = phase_b + arg(lambda*_b)/pi + 2 N_b = (33/8, 29/12, 17/8, -67/12, 3, 10/3, 79/24, 79/24)", (yJ /@ Range[nL]) === {33/8, 29/12, 17/8, -67/12, 3, 10/3, 79/24, 79/24}];
chk["the psi orders are o = (2, 1, 6, 1, 8, 10, 4, 2) and every E_b has order > o_b (theta is smaller than psi)",
  (oS /@ Range[nL]) === {2, 1, 6, 1, 8, 10, 4, 2} && AllTrue[Range[nL], Eord[#] > oS[#] &]];
chk["every y_b lies in (1/24) Z and every far-end height k0 is an integer (so leading heights differ by multiples of pi/24)",
  AllTrue[yJ /@ Range[nL], IntegerQ[24 #] &] && AllTrue[stringsS[[All, "k0"]], IntegerQ]];
chk["the E polynomials have non-negative rational coefficients", AllTrue[Flatten[Table[Values[Ecoef[j]], {j, nL}]], Element[#, Rationals] && # >= 0 &]];
samePairs = Select[Subsets[Range[nL], {2}], IntegerQ[(yJ[#[[1]]] - yJ[#[[2]]])/2] &];
Print["  pairs with y_a - y_b in 2 Z: ", Map[labT[[#]] &, samePairs], " with y_a - y_b = ", Map[yJ[#[[1]]] - yJ[#[[2]]] &, samePairs]];
chk["exactly three pairs have the same limiting argument mod 2 pi: (2, 2'), (4, 1) (the C pair), (3', 3)", Sort[samePairs] === Sort[{{1, 3}, {2, 4}, {7, 8}}]];
Print["  the strings (defdata): ", Map[{#["label"], idStr[{#["jo"], #["nStart"]}], #["k0"], Length[#["canon"]]} &, stringsS]];
chk["the eight strings of the defdata are in tracker order, jo = tracker index", stringsS[[All, "label"]] === labT && stringsS[[All, "jo"]] === Range[nL]];

section["A2  library self-tests (numerical sanity: containment of 100-digit values)"];
inQ[{a_, b_}, x_] := a <= x <= b;
cInQ[{re_, im_}, z_] := inQ[re, Re[z]] && inQ[im, Im[z]];
chk["pi, log 2, log 3, log 5 enclosed, widths < 2^-240",
  inQ[ivPi, N[Pi, 120]] && inQ[ivLog2, N[Log[2], 120]] && inQ[ivLog3, N[Log[3], 120]] && inQ[ivLog5, N[Log[5], 120]] &&
   Max[ivPi[[2]] - ivPi[[1]], ivLog2[[2]] - ivLog2[[1]], ivLog3[[2]] - ivLog3[[1]], ivLog5[[2]] - ivLog5[[1]]] < 2^-240];
chk["e^{i pi q} enclosed for q in {0, 1/24, 1/12, 1/8, 1/6, 5/24, 1/4, 7/24, 1/3, 5/12, 1/2, 7/12, 3/4, 1, 23/12, -1/8, 47/24}",
  AllTrue[{0, 1/24, 1/12, 1/8, 1/6, 5/24, 1/4, 7/24, 1/3, 5/12, 1/2, 7/12, 3/4, 1, 23/12, -1/8, 47/24}, cInQ[cExpIPi[#], N[Exp[I Pi #], 120]] &]];
chk["e^{-x} enclosed for x in {0, 1/7, 5/2, 3, 10, 81/4, 40, 80}", AllTrue[{0, 1/7, 5/2, 3, 10, 81/4, 40, 80}, inQ[expNegBr[#], N[Exp[-#], 150]] &]];
chk["g(z) = Log(1+z)/z enclosed at z = 1/20 + 3i/100, -2/25 + i/30, 10^-9 i", AllTrue[{1/20 + 3 I/100, -2/25 + I/30, 10^-9 I}, cInQ[gFun[cP[#]], N[Log[1 + #]/#, 120]] &]];

section["A3  H_b(s) encloses psi_b/s^o_b (numerical sanity)"];
Do[Module[{sI = {expNegLo[tv/2], expNegUp[tv/2]}, okAll},
   okAll = AllTrue[Range[nL], Function[j, cInQ[Hfun[j, sI], N[psiExact[j, tv]/Exp[-tv/2]^oS[j], 100]]]];
   chk["t = " <> ToString[tv] <> ": the interval H_b(s) contains psi_b/s^o_b for all eight labels", okAll]], {tv, {5, 10, 20}}];
Print["  H_b(0) (leading coefficients): ", Table[labT[[j]] -> N[Hfun[j, {0, 0}][[All, 1]], 8], {j, nL}]];

section["A4  the window lemma (Step 5): sup_{t >= 5} |psi_b + theta_b| < pi/2 (certified)"];
(* all t >= 5: s in [0, s0], s0 = 41043/500000 >= e^{-5/2} (C1); |psi_b| <= |H_b(s)| s^o_b, |theta_b| <= E_b(s0) *)
s0 = enc["s0"];
chk["s0 = 41043/500000 >= e^{-5/2} (certified here by the alternating series of e^{-5/2})", expNegUp[5/2] <= s0];
bxAll = mkBoxData[{0, 1/5}, {0, s0}, {0, s0 5}, {5, Infinity}];
dBar = Table[upB[cAbsUp[psiHat[bxAll, j, 0]] + ehat[bxAll, j, 0]], {j, nL}];
Print["  sup_{t>=5} |d_b| <= ", Table[labT[[j]] -> sci[dBar[[j]]], {j, nL}]];
chk["every |d_b| = |psi_b + theta_b| < pi/2 for all t >= 5", Max[dBar] < ivPi[[1]]/2];
chk["hence an obstacle whose leading height lies more than 2 pi outside the leading height range of an edge (so at least (2 + 1/24) pi outside) stays off the edge for all t >= 5: (2 + 1/24) pi > 2 max|d|",
  (2 + 1/24) ivPi[[1]] > 2 Max[dBar]];

section["A5  the conditions"];
tb = AbsoluteTime[];
b1list = enumB1[];
Print["  (edge, obstacle) pairs inside the Im windows: ", Length[b1list], ";  edges: ", Total[Length[#["canon"]] + 1 & /@ stringsS], ";  bends: ", Total[Length[#["canon"]] & /@ stringsS]];
chk["the enumeration has no duplicates", DuplicateFreeQ[b1list]];
ownStart = Select[b1list, #[[5]] === {stringOf[#[[1]]]["jo"], stringOf[#[[1]]]["nStart"]} &];
Print["  own-start pairs (the start of the string as an obstacle of a later edge): ", Length[ownStart]];
conds0 = buildConditions[];
Print["  built ", Length[conds0], " conditions in ", Round[AbsoluteTime[] - tb, 0.1], " s"];
chk["every margin decomposes EXACTLY as M00 + t A + B + Q with an admissible weight t^k s^m", AllTrue[conds0, #["nm"]["ok"] &]];
If[! AllTrue[conds0, #["nm"]["ok"] &], Print["  not ok: ", Take[Map[{#["id"], #["nm"]["why"]} &, Select[conds0, ! #["nm"]["ok"] &]], UpTo[8]]]];
chk["no obstacle lies on the level of an edge end with another l (class same-level-other does not occur)", FreeQ[conds0[[All, "class"]], "same-level-other"]];
Print["  classes: ", Tally[{#["kind"], #["class"]} & /@ conds0]];
(* the leading normalised form F0 = F at t = infinity (explicit part on the box (u, s, v) = (0, 0, 0)), certified interval *)
bInf = boxInf;
F0of[c_] := evalFp[c["nm"], bInf][[1]];
F0s = F0of /@ conds0;
zeroF0 = Pick[conds0, (#[[1]] <= 0 <= #[[2]]) & /@ F0s];
Print["  conditions whose leading normalised form F0 is not certified nonzero: ", Length[zeroF0], If[zeroF0 =!= {}, " " <> ToString[Take[zeroF0[[All, "id"]], UpTo[10]]], ""]];
chk["every condition has a certified nonzero leading normalised form F0 (the t -> infinity limit of M/(t^k s^m)): no margin is degenerate to all orders", zeroF0 === {}];
F0sign = Map[Which[#[[1]] > 0, 1, #[[2]] < 0, -1, True, 0] &, F0s];
(* expected signs *)
conds1 = MapThread[Function[{c, sg}, If[c["sgn"] == 0, Join[c, <|"sgn" -> sg|>], c]], {conds0, F0sign}];
mismatch = Select[Transpose[{conds1, F0sign}], #[[1, "sgn"]] != #[[2]] &];
Print["  fixed expected signs that disagree with F0: ", Length[mismatch], If[mismatch =!= {}, " " <> ToString[Take[Map[{#[[1, "id"]], #[[1, "sgn"]], #[[2]]} &, mismatch], UpTo[10]]], ""]];
chk["(B2) every non-hairpin bend has side x F0 > 0 (the leading turn has the sign of the side); (B1) far-behind F0 < 0, far-beyond F0 > 0", mismatch === {}];
(* the exact leading forms (rationals and exact log signs) agree with the certified F0 signs *)
okLead = AllTrue[Transpose[{conds1, F0sign}], Function[x, Module[{c = x[[1]], sg = x[[2]]},
      Switch[{c["kind"], c["class"]},
       {"B1", "regular"}, sg == Sign[c["lead"]["C1"]],
       {"B1", "1/t"}, sg == logSign[c["lead"]["C0vec"]],
       {"B2", "turn ~t"}, sg == Sign[c["lead"]["T1"]],
       {"B2", "turn bounded"}, sg == logSign[c["lead"]["T0vec"]],
       {"A", "bounded"}, sg == Sign[c["mq"]],
       {"B0", "levels"}, sg == Sign[levJ[c["pair"][[1]]] - levJ[c["pair"][[2]]]],
       _, True]]]];
chk["the certified F0 signs equal the exact leading forms: sign(C1) of every regular crossing, sign(T1) of every turn ~t, sign(pi m_q) of every bounded (A) pair, sign(L_a - L_b) of every level pair", okLead];
Print["  degenerate classes (M00 = 0 or a vanishing t-coefficient), weights and F0:"];
Do[Module[{sel = Select[Transpose[{conds1, F0s}], {#[[1, "kind"]], #[[1, "class"]]} === kc &]},
   If[sel =!= {}, Print["    ", kc, ": ", Length[sel], " conditions, weights (k, m) ", Union[{#[[1, "nm", "k"]], #[[1, "nm", "m"]]} & /@ sel],
     ", F0 in [", sci[Min[sel[[All, 2, 1]]]], ", ", sci[Max[sel[[All, 2, 2]]]], "]"]]],
  {kc, {{"A", "same limiting argument"}, {"B0", "C pair"}, {"B1", "plateau"}, {"B1", "1/t"}, {"B1", "all orders"}, {"B2", "turn bounded"}}}];
Do[Module[{c = conds1[[i]]}, If[c["class"] === "same limiting argument" || c["class"] === "C pair",
    Print["    ", c["id"], ": weight t^", c["nm"]["k"], " s^", c["nm"]["m"], ",  F0 = ", N[Mean[F0s[[i]]], 12], ",  expected sign ", c["sgn"]]]], {i, Length[conds1]}];
(* the second (A) margins 2 pi - sg m and the (S3) partner conditions *)
condsA2 = Map[mkSecondA[#, #["sgn"]] &, Select[conds1, #["kind"] === "A" &]];
platC = Select[conds1, #["kind"] === "B1" && #["class"] === "plateau" &];
condsS3 = Map[mkS3, Select[platC, If[#["at"] === "A", #["A"], #["B"]][[1]] == 4 &]];
Print["  plateau pairs: ", Length[platC], " (at C-turn vertices and at the starts of 1 and 4);  (S3) partner conditions: ", Length[condsS3]];
condsAll = Join[conds1, condsA2, condsS3];
F0all = F0of /@ condsAll;
chk["the (A) second margins 2 pi - |m| and the (S3) partner conditions have certified F0 of the expected sign",
  AllTrue[Transpose[{Join[condsA2, condsS3], Drop[F0all, Length[conds1]]}], lbSigned[#[[2]], #[[1, "sgn"]]] > 0 &]];
Print["  ALL CONDITIONS: ", Length[condsAll], ";  by kind/class: ", Tally[{#["kind"], #["class"]} & /@ condsAll]];
chk["the same-argument conditions: 28 pairs, 56 margins; level order: 28 pairs; the turns: the non-hairpin bends",
  Count[condsAll, _?(#["kind"] === "A" &)] == 56 && Count[condsAll, _?(#["kind"] === "B0" &)] == 28 &&
   Count[condsAll, _?(#["kind"] === "B2" &)] == Total[Map[Function[st, Count[Range[Length[st["canon"]]], _?(vertIds[st][[#]] =!= vertIds[st][[# + 2]] &)]], stringsS]]];
hairpins = Flatten[Map[Function[st, Map[{st["label"], #, vertIds[st][[# + 1]]} &, Select[Range[Length[st["canon"]]], vertIds[st][[#]] === vertIds[st][[# + 2]] &]]], stringsS], 1];
Print["  hairpins (string, bend, vertex): ", Map[{#[[1]], #[[2]], idStr[#[[3]]]} &, hairpins]];
chk["the hairpins are the seven bends at (1,1) between two visits of (1',-2) and the bend at (2,0) of T[1'] between two visits of (2'',0)",
  Length[hairpins] == 8 && Count[hairpins, _?(#[[3]] === {4, 1} &)] == 7 && MemberQ[hairpins, {"1'", 3, {1, 0}}] &&
   AllTrue[Select[hairpins, #[[3]] === {4, 1} &], vertIds[stringOf[#[[1]]]][[#[[2]]]] === {5, -2} &] && vertIds[stringOf["1'"]][[3]] === {6, 0}];

section["A5b  the large-t forms on [5, infinity): sign changes of F_lead(u), u = 1/t in [0, 1/5]"];
(* F_lead = the explicit part of F at s = 0 (the exponentially small terms dropped; psi_j -> s^o_j H_j(0), theta = 0), a polynomial of
   degree <= k in u.  Certified: its sign equals sgn(F0) for all u in [0, 1/5] (bisection in u, depth <= 14).  The exceptions are the
   conditions whose large-t form changes sign at some t >= 5; the certificate (s1-b) then decides the actual sign piece by piece. *)
tb = AbsoluteTime[];
leadOK = Map[leadCertify[#["nm"], #["sgn"], 0, 1/5, 14] &, condsAll];
exc = Pick[condsAll, leadOK, False];
Print["  large-t forms certified of constant sign on [5, infinity): ", Count[leadOK, True], " of ", Length[condsAll], " (", Round[AbsoluteTime[] - tb, 0.1], " s);  exceptions: ", Length[exc]];
(* the zero of the large-t form of each exception (bisection on point values; it only places the gap of the sign schedule) *)
leadZero[c_] := Module[{f = leadPoint[c["nm"], #] &, lo = 5, hi = 2000, mid},
   If[Sign[f[lo]] == Sign[f[hi]], Return[None, Module]];
   Do[mid = (lo + hi)/2; If[Sign[f[mid]] == Sign[f[lo]], lo = mid, hi = mid], {60}]; N[(lo + hi)/2, 15]];
excZ = Map[{#, leadZero[#]} &, exc];
Do[Print["    ", x[[1, "id"]], " (", x[[1, "kind"]], ", ", x[[1, "class"]], "): sign ", -x[[1, "sgn"]], " for t < t*, ", x[[1, "sgn"]], " for t > t*, t* = ", x[[2]],
   " (zero of the large-t form)"], {x, excZ}];
chk["the exceptions are exactly two plateau pairs: the partner (4,0) of the C-turn vertex B = (1,4) against the incoming FIRST edge of T[3] and of T[3'] (from the start at level 103, 104)",
  Length[exc] == 2 && AllTrue[exc, #["kind"] === "B1" && #["class"] === "plateau" && #["at"] === "B" && #["B"] === {4, 4} && #["O"] === {2, 0} && #["edge"] == 1 && MemberQ[{"3", "3'"}, #["string"]] &]];
chk["the large-t form of each exception is linear in u with its zero at t* = (log 4 + (7 pi/8) cot(pi/12))/|L_start - 102| (11.645 for T[3], 5.823 for T[3'])",
  AllTrue[excZ, NumberQ[#[[2]]] && Abs[#[[2]] - N[(Log[4] + (7 Pi/8) Cot[Pi/12])/Abs[levJ[stringOf[#[[1, "string"]]]["jo"]] - 102], 20]] < 10^-8 &] &&
   AllTrue[exc, #["nm"]["k"] == 1 && #["nm"]["m"] == 1 &]];
(* sign schedules {lo, hi, sign}: the exceptions get the gap (t* - 1/20, t* + 1/20) rounded outward to 1/100, with the large-t sign after it *)
schedOf[c_] := Module[{z = SelectFirst[excZ, #[[1, "id"]] === c["id"] &, None]},
   If[z === None, {{5, Infinity, c["sgn"]}}, Module[{a = Floor[(z[[2]] - 1/20) 100]/100, b = Ceiling[(z[[2]] + 1/20) 100]/100}, {{5, a, -c["sgn"]}, {b, Infinity, c["sgn"]}}]]];
condsAll = Map[Join[#, <|"sched" -> schedOf[#]|>] &, condsAll];
schedSign[c_, tv_] := Module[{sg = Select[c["sched"], #[[1]] <= tv <= #[[2]] &]}, If[sg === {}, 0, sg[[1, 3]]]];
Print["  sign schedules of the exceptions: ", Map[{#["id"], #["sched"]} &, Select[condsAll, Length[#["sched"]] > 1 &]]];
chk["for each exception the (S3) condition of the same (edge, obstacle) pair (f > |B - A|^2: the partner lies beyond the vertex B) has a large-t form of constant sign on [5, infinity); it supplies (B1) while the side changes",
  AllTrue[exc, Function[c, Module[{s3 = SelectFirst[condsAll, #["kind"] === "S3" && #["string"] === c["string"] && #["edge"] == c["edge"] && #["O"] === c["O"] &, None]},
      s3 =!= None && Length[s3["sched"]] == 1 && leadCertify[s3["nm"], s3["sgn"], 0, 1/5, 14]]]]];

section["A6  the combinatorial type against LR7/b (b-geom.m: numerical skeleton of track7 on [6, 20] and its t -> infinity limit)"];
bg = Global`pkgGet[bgeomFile];
chk["b-geom.m: labels, levels and N as here", bg["labels"] === labT && bg["levels"] === (levJ /@ Range[nL]) && bg["N"] === NHyp];
condBy = GroupBy[Select[condsAll, #["kind"] === "B1" &], {#["string"], #["edge"]} &];
(* crossing lift intervals: for every edge and every label whose level lies strictly between the end levels, the lifts below the line are
   those with (sign of c) x (edge direction) < 0; nBelow = the largest of them *)
crossOf[st_, e_] := Module[{ids = vertIds[st], k0 = st["k0"], A, B, LA, LB, dir, rows, js},
   A = ids[[e]]; B = ids[[e + 1]]; LA = ptLead[A, k0]["L"]; LB = ptLead[B, k0]["L"];
   dir = If[B === "far", 1, Sign[LB - LA]];
   rows = Select[condBy[{st["label"], e}], MemberQ[{"regular", "1/t", "all orders"}, #["class"]] &];
   js = Union[#["O"][[1]] & /@ rows];
   {dir, Table[Module[{rj = Select[rows, #["O"][[1]] == j &], below, above},
       below = Select[rj, #["sgn"] dir < 0 &][[All, "O", 2]]; above = Select[rj, #["sgn"] dir > 0 &][[All, "O", 2]];
       If[below === {} || above === {} || Max[below] + 1 != Min[above], Print["  BAD crossing lift interval: ", st["label"], " e", e, " ", labT[[j]], " below ", below, " above ", above]];
       {j, Max[below]}], {j, js}]}];
okCross = True; nCrossInt = 0;
Do[Module[{sk = bg["skeleton"][st["label"]], nb = Length[st["canon"]]},
   chk["T[" <> st["label"] <> "]: b-geom's vertex ids and sides equal the canonical bend list", sk["ids"] === Most[vertIds[st]] && sk["sides"] === st["canon"][[All, 2]]];
   Do[Module[{mine = crossOf[st, e], theirs = sk["edges"][[e]]},
      nCrossInt += Length[mine[[2]]];
      If[! (mine[[1]] == theirs[[1]] && Sort[mine[[2]]] === Sort[theirs[[2]][[All, {1, 4}]]]),
       okCross = False; Print["  MISMATCH T[", st["label"], "] e", e, ": mine ", mine, "  b-geom ", theirs]]], {e, nb + 1}]], {st, stringsS}];
chk["every edge of every string: direction and crossing lift intervals {label, nBelow} (expected signs) equal b-geom's skeleton (" <> ToString[nCrossInt] <> " crossing lift intervals)", okCross];
chk["the number of crossing lift intervals is 261 (LR7/b (S1)); no crossing pair is an exception (constant large-t sign)",
  nCrossInt == 261 && FreeQ[exc[[All, "class"]], "regular" | "1/t" | "all orders"]];
(* vertex lifts and types *)
vtype[st_, k_] := Module[{ids = vertIds[st], k0 = st["k0"], LP, LV, LN, dIn, dOut},
   LP = ptLead[ids[[k]], k0]["L"]; LV = ptLead[ids[[k + 1]], k0]["L"]; LN = ptLead[ids[[k + 2]], k0]["L"];
   dIn = Sign[LV - LP]; dOut = If[ids[[k + 2]] === "far", 1, Sign[LN - LV]];
   {dIn, dOut, Which[isC[ids[[k + 1]][[1]]], "Cturn", dIn != dOut, "Uturn", True, "pass"]}];
okV = AllTrue[stringsS, Function[st, Module[{sk = bg["skeleton"][st["label"]]},
     AllTrue[Range[Length[st["canon"]]], Function[k, Module[{v = sk["verts"][[k]], id = vertIds[st][[k + 1]], ty = vtype[st, k]},
        v["id"] === id && v["k"] == id[[2]] + NV[[id[[1]]]] && v["side"] == st["canon"][[k, 2]] && v["dIn"] == ty[[1]] && v["dOut"] == ty[[2]] && v["type"] === ty[[3]] &&
         v["hairpin"] === (vertIds[st][[k]] === vertIds[st][[k + 2]])]]] &&
      sk["start"]["id"] === vertIds[st][[1]] && sk["start"]["k"] == vertIds[st][[1, 2]] + NV[[vertIds[st][[1, 1]]]]]]];
chk["every vertex: local lift k = n + N_c, side, dIn, dOut, type (C-turn / U-turn / pass), hairpin; every start: id and local lift -- equal b-geom's skeleton", okV];
vt = Flatten[Table[vtype[st, k][[3]], {st, stringsS}, {k, Length[st["canon"]]}]];
chk["70 vertices = 29 C-turns + 26 U-turns + 15 passes (LR7/b (S1))", Length[vt] == 70 && Count[vt, "Cturn"] == 29 && Count[vt, "Uturn"] == 26 && Count[vt, "pass"] == 15];
(* plateau sides against b-geom's plateau list at t = 10, 15, 20 (sIn = side of the partner w.r.t. the incoming edge, sOut w.r.t. the
   outgoing edge), with the scheduled signs *)
okP = True; nP = 0;
Do[Module[{st = stringOf[p[[2]]], ids, kk, cin, cout},
    ids = vertIds[st];
    kk = Select[Range[Length[st["canon"]]], ids[[# + 1]] === p[[3]] && st["canon"][[#, 2]] == p[[4]] &];
    If[Length[kk] != 1, okP = False; Print["  plateau row not located: ", p],
     cin = SelectFirst[condBy[{st["label"], kk[[1]]}], #["class"] === "plateau" &];
     cout = SelectFirst[condBy[{st["label"], kk[[1]] + 1}], #["class"] === "plateau" &]; nP++;
     If[! (cin["O"] === p[[5]] && cout["O"] === p[[5]] && schedSign[cin, p[[1]]] == p[[10]] && schedSign[cout, p[[1]]] == p[[11]]), okP = False;
      Print["  PLATEAU MISMATCH ", p, "  mine ", {schedSign[cin, p[[1]]], schedSign[cout, p[[1]]]}]]]],
  {p, bg["plateau"]}];
chk["every C-turn at t = 10, 15, 20: the partner and its sides w.r.t. the incoming and outgoing edges (scheduled signs) equal b-geom's plateau list (" <> ToString[nP] <> " rows); in particular b-geom records the side -1 of T[3] at (1,4) at t = 10 and +1 at t = 15, 20", okP];
okSC = AllTrue[Flatten[bg["startC"], 1], Function[p, Module[{st = stringOf[p[[2]]], c1},
     c1 = SelectFirst[condBy[{st["label"], 1}], #["class"] === "plateau" &]; c1["O"] === p[[4]] && schedSign[c1, p[[1]]] == p[[9]]]]];
chk["the starts at C (strings 4 and 1, t = 10, 15, 20): the partner and its side w.r.t. the first edge equal b-geom's startC", okSC];
chk["(S3) at every C-turn the partner lies behind the vertex on both legs, and behind the start of T[1]: certified large-t forms of constant sign on [5, infinity) (u_in > 1, u_out < 0)",
  AllTrue[Select[condsAll, #["kind"] === "S3" &], leadCertify[#["nm"], #["sgn"], 0, 1/5, 14] &]];

section["A7  numerical sanity (NOT a certificate): every margin on the 400-digit critical values (C1's truth file) at t = 5, 6, 8, 10, 15, 20"];
numMin = <||>;
Do[Module[{ells = truthElls[tv, NV], vals, sgs, bad},
   vals = Map[trueF[#["nm"], ells, tv] &, condsAll];
   sgs = Map[schedSign[#, tv] &, condsAll];
   bad = Select[Transpose[{condsAll, vals, sgs}], #[[3]] != 0 && Sign[#[[2]]] != #[[3]] &];
   chk["t = " <> ToString[tv] <> ": all margins have their scheduled sign (" <> ToString[Count[sgs, 0]] <> " in a gap of the schedule)" <>
     If[bad === {}, "", " (" <> ToString[Length[bad]] <> " do not, e.g. " <> ToString[Take[bad[[All, 1, "id"]], UpTo[4]]] <> ")"], bad === {}];
   numMin[tv] = Association[Map[Function[kc, kc -> Min[Pick[vals sgs, {#["kind"], #["class"]} & /@ condsAll, kc]]], Union[{#["kind"], #["class"]} & /@ condsAll]]]], {tv, {5, 6, 8, 10, 15, 20}}];
Print["  smallest normalised margin sgn F per class (numerical; a margin in a gap of its schedule counts 0): "];
Do[Print["    ", kc, ": ", Table[ToString[tv] <> " -> " <> sci[numMin[tv][kc]], {tv, {5, 6, 8, 10, 15, 20}}]], {kc, Union[{#["kind"], #["class"]} & /@ condsAll]}];
Do[Module[{ells = truthElls[tv, NV]}, Print["  t = ", tv, ": the exceptional plateau margins c/(t s): ",
    Map[#["string"] -> N[trueF[#["nm"], ells, tv], 6] &, exc], ";  their (S3) margins (f - |B - A|^2)/(t s): ",
    Map[Function[c, c["string"] -> N[trueF[SelectFirst[condsAll, #["kind"] === "S3" && #["string"] === c["string"] && #["edge"] == c["edge"] && #["O"] === c["O"] &]["nm"], ells, tv], 6]], exc]]], {tv, {5, 6, 8, 10, 15, 20}}];
(* containment: at each truth time t the interval evaluation of the normalised margin on the point box t (u = 1/t, s and v = t s enclosed)
   contains the true normalised margin -- a test of the whole evaluation chain (H_b enclosures, E_b bounds, normalisation) *)
contain = Table[Module[{ells = truthElls[tv, NV], bxp = boxPiece[tv, tv], out},
    out = Map[Function[c, Module[{F = evalF[c["nm"], bxp], v = trueF[c["nm"], ells, tv]}, {F[[1]] <= v <= F[[2]], (F[[2]] - F[[1]])/Max[Abs[v], 10^-30]}]], condsAll];
    {tv, Count[out, _?(! #[[1]] &)], Max[out[[All, 2]]]}], {tv, {5, 6, 8, 10, 15, 20}}];
Print["  containment {t, conditions whose interval misses the true value, largest relative width}: ", Map[{#[[1]], #[[2]], sci[#[[3]]]} &, contain]];
chk["at t = 5, 6, 8, 10, 15, 20 the certified interval of every normalised margin (point box) contains its true value on the 400-digit critical values", AllTrue[contain, #[[2]] == 0 &]];
Module[{ells = truthElls[10, NV], c = SelectFirst[condsAll, #["id"] === "arg 2,2' (m)" &], F, v},
  F = evalF[c["nm"], boxPiece[10, 10]]; v = trueF[c["nm"], Join[ells[[1 ;; 1]] + 2 Pi I 10^-6, ells[[2 ;;]]], 10];
  ctrl["the containment test detects a perturbation of 10^-6 i in ell_2 at t = 10 (the pair (2, 2'), normalised by s^2: true value moved out of the interval)", ! (F[[1]] <= v <= F[[2]])]];
Module[{ells = truthElls[10, ReplacePart[NV, 6 -> NV[[6]] + 1]], vals, nb},
  vals = Map[trueF[#["nm"], ells, 10] &, condsAll];
  nb = Count[Transpose[{condsAll, vals}], _?(schedSign[#[[1]], 10] != 0 && Sign[#[[2]]] != schedSign[#[[1]], 10] &)];
  ctrl["the numerical sign test detects a wrong lift (truth continued with N_2'' + 1 at t = 10: " <> ToString[nb] <> " margins of the wrong sign)", nb > 0]];

section["A8  first evaluation: the piece [5, 6] and the tail box [20, infinity) (timing only)"];
tb = AbsoluteTime[]; bx56 = boxPiece[5, 6]; bxT = boxTail[20];
Print["  boxes built in ", Round[AbsoluteTime[] - tb, 0.01], " s"];
tb = AbsoluteTime[];
r56 = Map[certOnBoxS[#, bx56, #["sched"][[1, 3]]] &, condsAll];
Print["  [5, 6] with the sign of the first segment: ", Count[r56, _?(#["ok"] &)], " of ", Length[condsAll], " certified on the single piece (", Round[AbsoluteTime[] - tb, 0.1], " s);  not: ",
  Map[#["id"] &, Pick[condsAll, ! #["ok"] & /@ r56]]];
tb = AbsoluteTime[];
rT = Map[certOnBoxS[#, bxT, #["sched"][[-1, 3]]] &, condsAll];
Print["  tail [20, oo) with the sign of the last segment: ", Count[rT, _?(#["ok"] &)], " of ", Length[condsAll], " certified (", Round[AbsoluteTime[] - tb, 0.1], " s);  not: ",
  Map[#["id"] &, Pick[condsAll, ! #["ok"] & /@ rT]]];
Print["  smallest lower bounds on [5, 6] by class: ", Table[kc -> sci[Min[Pick[r56[[All, "lb"]], ({#["kind"], #["class"]} & /@ condsAll), kc]]], {kc, Union[{#["kind"], #["class"]} & /@ condsAll]}]];
Print["  smallest lower bounds on the tail by class: ", Table[kc -> sci[Min[Pick[rT[[All, "lb"]], ({#["kind"], #["class"]} & /@ condsAll), kc]]], {kc, Union[{#["kind"], #["class"]} & /@ condsAll]}]];

section["A9  data"];
condRec[c_] := KeyDrop[c, {"nm"}];
Global`pkgPut[<|"note" -> "agent c3-one, s1-a.wls: the complete condition list of the E7 stability theorem.  sgn = the sign at t = infinity (certified leading normalised form F0; the bend side for (B2); f < 0 / f > |B - A|^2 for far pairs and (S3)); sched = the sign schedule {lo, hi, sign} to be certified by s1-b (one segment [5, infinity) except for the two plateau pairs whose large-t form changes sign at t* >= 5).",
   "NHyp" -> NHyp, "conds" -> Map[condRec, condsAll], "F0" -> Map[N[Mean[#], 12] &, F0of /@ condsAll],
   "weights" -> Map[{#["nm"]["k"], #["nm"]["m"]} &, condsAll], "dBar" -> dBar, "exceptions" -> Map[{#[[1, "id"]], #[[2]]} &, excZ]|>, FileNameJoin[{myDir, "data", "s1-conds.m"}]];
Print["  wrote data/s1-conds.m (", Length[condsAll], " conditions)"];
summaryExit[];
