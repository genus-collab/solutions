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
(* e7rev-B1.wls -- INDEPENDENT REVIEW, task B1: a second implementation of Step 1 of the exact R_E7 (the data at the orbifold point for
   Part B's eight chosen rays), with the LABELS obtained by W-TRANSPORT (affine Weyl group reduction to the fundamental alcove) of the
   wall labels at the two cluster points x0(+2), x0(-2) certified by the final run's start theory, instead of the local-model slopes.
   Own code, written from the definitions; reads project files by absolute path, writes nothing into the project.
   Conventions: root coordinates for roots and weights; q-coordinates q_i = <alpha_i, X>/(2 pi i) for torus points; the torus is
   h/(2 pi i Q^vee), i.e. q ~ q + Cart.n (n integer); <a, b> = a.Cart.b; e^{<c, X>} = exp(2 pi i c.q).
   s_beta acts on root coordinates by x -> x - <x, beta> beta and on q by q -> q - (beta.q) Cart.beta.
   Alcove: q_i >= 0 (i = 1..7) and theta.q <= 1 (theta = the highest root = marks); affine reflection q -> q - (theta.q - 1) Cart.theta. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> ToString[info]]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`pkgVProj;
FD = StringReplace[DirectoryName[First[$ScriptCommandLine]], "\\" -> "/"];
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
Print["e7rev-B1.wls   ", DateString[], "   folder ", FD];

(* ---------------- group data, and the roots and the 56 generated independently ---------------- *)
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
cart = "Cart" /. gd; marks = "marks" /. gd; posFile = "posRoots" /. gd; irr = "irrNames" /. gd; dims = "dims" /. gd;
id7 = IdentityMatrix[7];
pr[a_, b_] := a . cart . b;
sR[b_][x_] := x - pr[x, b] b;
reflMat[b_] := id7 - Outer[Times, b, cart . b];
orbitOf[x0_] := Module[{seen = <|x0 -> True|>, fr = {x0}, nw},
   While[fr =!= {}, nw = {};
    Do[Do[Module[{y = sR[id7[[j]]][x]}, If[! KeyExistsQ[seen, y], seen[y] = True; AppendTo[nw, y]]], {j, 7}], {x, fr}];
    fr = nw];
   Keys[seen]];
chk["the Cartan matrix is symmetric (simply laced) and positive definite", cart === Transpose[cart] && AllTrue[Eigenvalues[N[cart]], # > 0 &]];
rootsMine = orbitOf[id7[[1]]];
posMine = Select[rootsMine, AllTrue[#, # >= 0 &] &];
chk["the W-orbit of alpha_1 has 126 elements, all of norm 2, 63 positive, equal (as a set) to the file's posRoots", Length[rootsMine] == 126 &&
   AllTrue[rootsMine, pr[#, #] == 2 &] && Length[posMine] == 63 && Sort[posMine] === Sort[posFile]];
fw = Inverse[cart];
orbSizes = Table[Length[orbitOf[fw[[j]]]], {j, 7}];
Print["  fundamental weight orbit sizes: ", orbSizes];
jMin = First[Flatten[Position[orbSizes, 56]]];
w56 = orbitOf[fw[[jMin]]];
orbF = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"]; w56File = ("orbits" /. orbF)[[6]];
chk["the 56: the W-orbit of omega_" <> ToString[jMin] <> " (mark " <> ToString[marks[[jMin]]] <> ") has 56 elements, equal to e7-orbits.m's 6th orbit; it is self-dual (-56 = 56) and sums to 0",
  Length[w56] == 56 && Sort[w56] === Sort[w56File] && Sort[-w56] === Sort[w56] && Total[w56] === ConstantArray[0, 7]];
theta = Last[SortBy[posMine, Total]];
chk["the highest root is marks = " <> ToString[marks], theta === marks];
(* ---------------- xi, v, line points ---------------- *)
vR = -(id7[[1]] + 2 id7[[3]] + id7[[5]]);
nV = cart . vR;
chk["v = -(alpha_1 + 2 alpha_3 + alpha_5) has x-coordinates (-2,3,-4,3,-2,1,2)", nV === {-2, 3, -4, 3, -2, 1, 2}];
qxi = -marks/48;
chk["xi is off the walls: beta.qxi is not an integer for every root", AllTrue[rootsMine, ! IntegerQ[# . qxi] &]];
qLine[j_] := qxi + (2 j + 1) nV/48;
q0p = (-marks + nV)/48; q0m = (-marks - nV)/48;
chk["x0(+2) = line point j = 0 and x0(-2) = line point j = -1 (= j = 23 mod the lattice)", q0p === qLine[0] && q0m === qLine[-1] &&
   AllTrue[LinearSolve[cart, qLine[23] - q0m], IntegerQ]];
(* ---------------- the certified wall labels at x0(+-2) ---------------- *)
FR = PJ <> "/cluster/e7-track-final/";
asm = Global`pkgGet[FR <> "results/jobs/assembly.m"]; st = Global`pkgGet[FR <> "results/start.m"]; th = Global`pkgGet[FR <> "results/start-theory.m"];
ddF = FR <> "work/route2e7/cert7/tracker/data/e7-defdata.m"; defd = Global`pkgGet[ddF];
chk["integrity: the assembly is certified on (0, 6]; start.m and start-theory.m have the sha256 the assembly recorded; the theory is bound to start.m",
  TrueQ[asm["certified"]] && asm["range"] === {0, 6} && sha[FR <> "results/start.m"] === asm["inputs"]["start"] &&
   sha[FR <> "results/start-theory.m"] === asm["inputs"]["theory"] && th["startSha"] === asm["inputs"]["start"]];
chk["integrity: the start theory is ok (51 checks, 0 failed), labelsOK, version tracker-v3-e7r, bound to the pinned defdata",
  TrueQ[th["ok"]] && TrueQ[th["labelsOK"]] && th["checks"] === {51, 0} && th["version"] === "tracker-v3-e7r" && th["manifest"]["defdata"] === sha[ddF]];
chk["the start theory's cluster points are x0(+2) = (-marks + v_x)/48 and x0(-2) = (-marks - v_x)/48", th["x0plus"] === q0p && th["x0minus"] === q0m];
labT = defd["labels"]; wallsT = defd["walls"];
clLab[L0_] := labT[[First[Select[defd["clusters"], #["Lambda0"] == L0 &]]["labels"]]];
labP = clLab[2]; labM = clLab[-2];
Print["  cluster labels: +2 ", labP, ", -2 ", labM, ";  defdata walls: ", Thread[labT -> wallsT]];
wallOfLab = AssociationThread[labT -> wallsT[[All, 1]]];
phiPos[q_] := Select[posMine, IntegerQ[# . q] &];
chk["Phi(x0(+2))^+ is exactly the five defdata walls of the +2 labels, Phi(x0(-2))^+ the three of the -2 labels (as sets)",
  Sort[phiPos[q0p]] === Sort[wallOfLab /@ labP] && Sort[phiPos[q0m]] === Sort[wallOfLab /@ labM]];
(* own re-check of the certified label match: the slope ball of the wall of label b (start theory, in the order of the cluster labels) meets
   the certified start ball V_b(0) (start.m, defdata order) and is disjoint from ALL other seven V balls (exact rational test) *)
meetQ[{c1_, r1_}, {c2_, r2_}] := (Re[c1 - c2]^2 + Im[c1 - c2]^2) <= (r1 + r2)^2;
Vb = st["slopes"];
labelOfSlope[ball_] := Module[{hit = Select[Range[8], meetQ[ball, Vb[[#]]] &]}, If[Length[hit] == 1, labT[[hit[[1]]]], $Failed]];
slopeLabsP = labelOfSlope /@ th["slopesPlus"]; slopeLabsM = labelOfSlope /@ th["slopesMinus"];
chk["re-check: each certified wall-slope ball at x0(+-2) meets exactly ONE of the eight V_b(0), the one of its own label",
  slopeLabsP === labP && slopeLabsM === labM, ToString[{slopeLabsP, slopeLabsM}]];
minOther = Min[Flatten[Table[Module[{sb = Join[th["slopesPlus"], th["slopesMinus"]][[i]], own = Join[labP, labM][[i]]},
      Table[If[labT[[c]] === own, Infinity, N[Abs[sb[[1]] - Vb[[c, 1]]] - Vb[[c, 2]] - sb[[2]]]], {c, 8}]], {i, 8}]]];
Print["  least gap between a wall-slope ball and another label's V ball: ", minOther];
ctrl["a wall-slope ball moved by 10^3 i meets no V ball", labelOfSlope[{th["slopesPlus"][[1, 1]] + 10^3 I, th["slopesPlus"][[1, 2]]}] === $Failed];
(* the label table at the cluster points: wall (positive root) -> label *)
lab0 = <|2 -> AssociationThread[(wallOfLab /@ labP) -> labP], -2 -> AssociationThread[(wallOfLab /@ labM) -> labM]|>;
x0Of = <|2 -> q0p, -2 -> q0m|>;
(* ---------------- W-transport by reduction to the fundamental alcove ---------------- *)
alcove[q0_] := Module[{q = q0, M = id7, i, c, it = 0},
   While[True, it++; If[it > 200000, Return[$Failed, Module]];
    i = SelectFirst[Range[7], q[[#]] < 0 &, 0];
    If[i > 0, q = q - q[[i]] cart[[i]]; M = reflMat[id7[[i]]] . M; Continue[]];
    c = marks . q;
    If[c > 1, q = q - (c - 1) cart . marks; M = reflMat[marks] . M; Continue[]];
    Break[]];
   {q, M}];
inLatticeQ[d_] := AllTrue[LinearSolve[cart, d], IntegerQ];
{a0p, M0p} = alcove[q0p]; {a0m, M0m} = alcove[q0m];
alc0 = <|2 -> {a0p, M0p}, -2 -> {a0m, M0m}|>;
Print["  alcove points: x0(+2) -> ", a0p, ", x0(-2) -> ", a0m];
chk["the alcove reduction is consistent: M0 maps x0 to the alcove point modulo the lattice, and M0 permutes the roots",
  inLatticeQ[cart . M0p . LinearSolve[cart, q0p] - a0p] && inLatticeQ[cart . M0m . LinearSolve[cart, q0m] - a0m] &&
   Sort[M0p . # & /@ rootsMine] === Sort[rootsMine] && Sort[M0m . # & /@ rootsMine] === Sort[rootsMine]];
ctrl["the two cluster points lie in different W-orbits (different alcove points), and a perturbed point x0(+2) + (1/48, 0, ..) is in neither",
  a0p =!= a0m && ! MemberQ[{a0p, a0m}, alcove[q0p + {1/48, 0, 0, 0, 0, 0, 0}][[1]]]];
transportLabels[q_, L0_] := Module[{al = alcove[q], aX, MX, w, ph, b0, labs},
   {aX, MX} = alc0[L0];
   If[al === $Failed || al[[1]] =!= aX, Return[$Failed, Module]];
   w = Inverse[al[[2]]] . MX;                    (* maps the walls at x0 to the walls at q *)
   ph = phiPos[q];
   labs = Table[b0 = Inverse[w] . beta; Which[KeyExistsQ[lab0[L0], b0], lab0[L0][b0], KeyExistsQ[lab0[L0], -b0], lab0[L0][-b0], True, $Failed], {beta, ph}];
   <|"phi" -> ph, "labels" -> labs, "w" -> w, "wPhi" -> (Sort[(w . #) * Sign[Total[w . #]] & /@ Keys[lab0[L0]]] === Sort[ph])|>];
(* ---------------- (i) a numerical consistency check of the line through the 56 and the curve at y0 (not a proof) ---------------- *)
lineCheck[j_, uf_, mu_] := Module[{q = qLine[j], lhs, rhs, L},
   L = (-1)^j 2 Cosh[12 uf];
   lhs = Product[Exp[2 Pi I (w . q)] Exp[-uf pr[w, vR]] - mu, {w, w56}];
   rhs = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[L - mu^c - mu^-c, {c, {4, 6, 12}}];
   Abs[lhs - rhs]/Max[Abs[rhs], 10^-30]];
SeedRandom[20261006];
lcErr = Max[Table[lineCheck[j, RandomComplex[{-3/10 - I/5, 3/10 + I/5}, WorkingPrecision -> 60], RandomComplex[{-3/2 - 3 I/2, 3/2 + 3 I/2}, WorkingPrecision -> 60]], {j, {0, 1, 7, 18}}, {3}]];
chk["(i) numerical consistency (60 digits): prod over the 56 of (e^{<omega, X'_j - u v>} - mu) = p_3 prod_c (Lambda - Lambda_c) at Lambda = (-1)^j 2 cosh 12u, 12 random (j, u, mu)",
  lcErr < 10^-40, ToString[N[lcErr, 3], InputForm]];
ctrl["(i) the same with Lambda = (-1)^(j+1) 2 cosh 12u fails", Module[{q = qLine[0], uf = N[1/7 + I/11, 60], mu = N[3/5 + I 4/7, 60], lhs, rhs},
   lhs = Product[Exp[2 Pi I (w . q)] Exp[-uf pr[w, vR]] - mu, {w, w56}];
   rhs = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[-2 Cosh[12 uf] - mu^c - mu^-c, {c, {4, 6, 12}}];
   Abs[lhs - rhs]/Abs[rhs] > 10^-3]];
Print["  (i) done", tm[]];
(* ---------------- (ii)-(iv) per chosen ray and line point ---------------- *)
partB = Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays.m"]; chosen = "chosen" /. partB;
Print["  Part B's chosen rays: ", chosen];
op7 = Global`pkgGet[PJ <> "/work/route2e7/op7/route2e7-op.m"];
cl = AssociationThread[labT -> (If[MemberQ[labM, #], -2, 2] & /@ labT)];
k0[b_] := If[cl[b] == 2, 0, 1];
cols = irr;
rayData[{k_, m_}, j_, useMinus_: True, sgn_: -1, labTab_: Automatic] := Module[{q = qLine[j], L0 = (-1)^m 2, ph, pv, orth, g, wm, wp, w0, mb, tr, labs, row, eps},
   ph = phiPos[q]; pv = pr[#, vR] & /@ ph;
   orth = AllTrue[Subsets[ph, {2}], pr[#[[1]], #[[2]]] == 0 &];
   g = Fold[#2 . #1 &, id7, reflMat /@ ph];
   wm = Select[w56, pr[#, vR] == -12/k && IntegerQ[# . q - m/(2 k)] &];
   wp = Select[w56, pr[#, vR] == 12/k && IntegerQ[# . q - m/(2 k)] &];
   If[Length[wm] != 1 || Length[wp] != 1, Return[<|"ok" -> False, "why" -> {Length[wm], Length[wp]}|>, Module]];
   w0 = If[useMinus, wm[[1]], wp[[1]]];
   mb = sgn pr[w0, #] & /@ ph;
   tr = If[labTab === Automatic, transportLabels[q, L0], labTab[q, L0]];
   If[tr === $Failed, Return[<|"ok" -> False, "why" -> "transport failed"|>, Module]];
   labs = tr["labels"];
   eps = mb Sign[pv];
   row = AssociationThread[cols -> ConstantArray[0, 8]];
   Do[If[mb[[i]] != 0, row[labs[[i]]] += eps[[i]] qQ^(m - k0[labs[[i]]])], {i, Length[ph]}];
   <|"ok" -> True, "k" -> k, "m" -> m, "j" -> j, "L0" -> L0, "phi" -> ph, "pv" -> pv, "orth" -> orth, "gv" -> (g . vR === -vR), "gw" -> (g . wm[[1]] === wp[[1]]),
     "gq" -> inLatticeQ[cart . g . LinearSolve[cart, q] - q], "wm" -> wm[[1]], "wp" -> wp[[1]], "mb" -> mb, "labels" -> labs, "wPhi" -> tr["wPhi"], "row" -> Values[row]|>];
lineJs[m_] := Select[Range[0, 23], (-1)^# == (-1)^m &];
res = Table[rayData[r, j], {r, chosen}, {j, lineJs[r[[2]]]}];
flat = Flatten[res];
Print["  (ii)-(iv): 8 rays x 12 line points", tm[]];
chk["every line point over its Lambda0 carries a unique omega^- (<omega, v> = -12/k, e^{<omega, X'_j>} = e^{i pi m/k}) and a unique omega^+ (+12/k)", AllTrue[flat, TrueQ[#["ok"]] &]];
chk["Phi_*^+ has 5 (over +2) / 3 (over -2) mutually orthogonal roots with <beta, v> != 0; g = prod s_beta fixes X'_j (mod the lattice), g v = -v, g omega^- = omega^+",
  AllTrue[flat, Length[#["phi"]] == If[#["L0"] == 2, 5, 3] && #["orth"] && FreeQ[#["pv"], 0] && #["gv"] && #["gw"] && #["gq"] &]];
chk["m_beta = -<omega^-, beta> in {-1, 0, 1}; sum_beta m_beta <beta, v> = 24/k", AllTrue[flat, SubsetQ[{-1, 0, 1}, #["mb"]] && #["mb"] . #["pv"] == 24/#["k"] &]];
chk["W-transport: every line point is in the W-orbit of its cluster point (same alcove point), w maps the walls of x0 onto Phi_*(X'_j), and every wall gets a label of the right cluster, pairwise distinct",
  AllTrue[flat, #["wPhi"] && AllTrue[#["labels"], StringQ] && DuplicateFreeQ[#["labels"]] && AllTrue[#["labels"], Function[b, cl[b] == #["L0"]]] &]];
chk["|<beta, v>| = dim(b(beta)) for every wall at every line point (tail coefficient dim(b)/12)", AllTrue[flat, Abs[#["pv"]] === (AssociationThread[irr -> dims] /@ #["labels"]) &]];
chk["choice independence: for each ray the row is the same at all twelve line points", AllTrue[res, Length[Union[#[[All, "row"]]]] == 1 &]];
RB1 = Table[r[[1, "row"]], {r, res}];
detB1 = Factor[Det[RB1]];
Print["  R (rows ", chosen, ", columns ", cols, "):"]; Do[Print["    ", InputForm[r]], {r, RB1}];
Print["  det R = ", InputForm[detB1]];
Print["  op7's rays: (k, muExp, lineJ) = ", ({#["k"], #["muExp"], #["lineJ"]} & /@ op7["rays"])];
chk["op7's rows are Part B's chosen rays in order (k and the exponent of mu_* = zeta48^muExp, muExp = 24 m/k mod 48) and op7's columns are " <> ToString[cols],
  op7["Rcolumns"] === cols && Length[op7["rays"]] == 8 &&
   And @@ Table[op7["rays"][[i, "k"]] == chosen[[i, 1]] && Mod[op7["rays"][[i, "muExp"]] - 24 chosen[[i, 2]]/chosen[[i, 1]], 48] == 0, {i, 8}]];
ctrl["the same row test with the rays {4, 3} and {4, 1} exchanged fails (the order test is not vacuous)",
  ! (And @@ Table[Module[{ch = chosen[[{1, 7, 3, 4, 5, 6, 2, 8}]]}, op7["rays"][[i, "k"]] == ch[[i, 1]] && Mod[op7["rays"][[i, "muExp"]] - 24 ch[[i, 2]]/ch[[i, 1]], 48] == 0], {i, 8}])];
chk["op7's per-ray m_beta lists equal mine at op7's line point (same roots, same order after sorting)",
  And @@ Table[Module[{o = op7["rays"][[i]], mine},
     mine = SelectFirst[flat, #["k"] == chosen[[i, 1]] && #["m"] == chosen[[i, 2]] && #["j"] == o["lineJ"] &, None];
     mine =!= None && Sort[Transpose[{o["PhiStarPos"], o["m"]}]] === Sort[Transpose[{mine["phi"], mine["mb"]}]] &&
      Sort[Transpose[{o["PhiStarPos"], o["labels"]}]] === Sort[Transpose[{mine["phi"], mine["labels"]}]]], {i, 8}]];
chk["R (B1, W-transport labels) EQUALS op7's R in all 64 entries", Expand[RB1 - op7["R"]] === ConstantArray[0, {8, 8}]];
chk["det R = 16 q^22", Expand[detB1 - 16 qQ^22] === 0];
orbE = Global`pkgGet[PJ <> "/work/route2e7/rE7/data/e7-orb.m"];
chk["R (B1) equals the stored Step-1 R (e7-orb.m) and the stored per-point labels agree with the transported ones",
  Expand[RB1 - orbE["R"]] === ConstantArray[0, {8, 8}] &&
   AllTrue[Flatten[orbE["allPoints"]], Function[p, Module[{mine = SelectFirst[flat, #["k"] == p["k"] && #["m"] == p["m"] && #["j"] == p["j"] &]},
      Sort[Transpose[{mine["phi"], mine["labels"]}]] === Sort[Transpose[{p["posS"], p["labels"]}]] &&
       Sort[Transpose[{mine["phi"], mine["mb"]}]] === Sort[Transpose[{p["posS"], p["mb"]}]]]]]];
Do[Module[{r = res[[i, 1]]}, Print["  ray ", chosen[[i]], " (j = ", r["j"], ", Lambda0 = ", r["L0"], "): omega^- = ", r["wm"], ";  (beta, b, m_beta, <beta,v>): ",
    Transpose[{r["phi"], r["labels"], r["mb"], r["pv"]}]]], {i, 8}];
(* ---------------- controls ---------------- *)
Rwith[f_] := Table[f[r, lineJs[r[[2]]][[1]]]["row"], {r, chosen}];
ctrl["omega^+ in place of omega^- changes R", Expand[Rwith[rayData[#1, #2, False] &] - op7["R"]] =!= ConstantArray[0, {8, 8}]];
ctrl["m_beta with the opposite sign changes R", Expand[Rwith[rayData[#1, #2, True, +1] &] - op7["R"]] =!= ConstantArray[0, {8, 8}]];
swapTab[a_, b_][q_, L0_] := Module[{t = transportLabels[q, L0]}, If[t === $Failed, t, Append[t, "labels" -> (t["labels"] /. {a -> b, b -> a})]]];
ctrl["the certified labels 3 and 3' exchanged at x0(+2) change R", Expand[Rwith[rayData[#1, #2, True, -1, swapTab["3", "3'"]] &] - op7["R"]] =!= ConstantArray[0, {8, 8}]];
ctrl["the certified labels 2 and 2' exchanged at x0(-2) change R", Expand[Rwith[rayData[#1, #2, True, -1, swapTab["2", "2'"]] &] - op7["R"]] =!= ConstantArray[0, {8, 8}]];
ctrl["the certified labels 1' and 2'' exchanged at x0(+2) change R", Expand[Rwith[rayData[#1, #2, True, -1, swapTab["1'", "2''"]] &] - op7["R"]] =!= ConstantArray[0, {8, 8}]];
ctrl["a line point of the wrong parity is not in the W-orbit of the cluster point (transport fails)", transportLabels[qLine[1], 2] === $Failed && transportLabels[qLine[0], -2] === $Failed];
ctrl["k0 = 0 for every label (no height shift for the -2 cluster) changes R", Module[{RR},
   RR = Table[Module[{r = rayData[ray, lineJs[ray[[2]]][[1]]], row = AssociationThread[cols -> ConstantArray[0, 8]]},
       Do[If[r["mb"][[i]] != 0, row[r["labels"][[i]]] += r["mb"][[i]] Sign[r["pv"][[i]]] qQ^(r["m"])], {i, Length[r["phi"]]}]; Values[row]], {ray, chosen}];
   Expand[RR - op7["R"]] =!= ConstantArray[0, {8, 8}]]];
Global`pkgPut[<|"note" -> "e7rev-B1.wls: independent Step 1 with labels by W-transport", "R" -> RB1, "detR" -> detB1,
   "table" -> Map[KeyDrop[#, {"w"}] &, res[[All, 1]]], "checks" -> {nPass, nFail}|>, FD <> "e7rev-B1-out.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
