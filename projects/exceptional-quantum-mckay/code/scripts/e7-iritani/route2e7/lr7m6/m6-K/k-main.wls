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
(* k-main.wls -- agent m6-K of workflow 6 (E7 Iritani form, the main theorem): Part K for the E7 analogue of thm:E6Imain.
   (1) the Gamma-reflection reductions of the two ends (the E7 analogues of eq:E6IOPside and eq:E6ILRside): mechanically from the
       Gamma-function matrices (S2, over Q(zeta_48)(v), v = e^{i pi h/2}) and by the hand formulas in q = e^{i pi h} (S3, over Q(zeta_24)(q)),
       the two agreeing exactly;  the fields of the entries by Galois tests;
   (2) the identity  B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K  in all 64 entries EXACTLY, with the exact M_K of LR7/p2, by both routes,
       with controls (wrong M_K entries, wrong framings, transposed ch) (S4);
   (3) invertibility off a discrete set: exact determinants of ch_X, ch_Z, A^{-1}_K (and of the constant matrix Xi of B, as a cross-check),
       the determinant identity, and M_K in GL_8(Z[q, q^-1]) with det M_K = -q^43 (S5);
   (4) the framing isometries on both sides (S7) and the McKay isometry (S8), exactly, with controls;
   (5) the labelling: no labelling choice for E7 (S9);
   S6 numerical sanity (not used in any proof);  S10 writes data/K.m.
   Inputs are read only (paths and sha256 in S0).  PASS/FAIL per check, exit code 1 on failure. *)
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/k-lib.wl"];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
Print["k-main.wls   ", DateString[], "   E7 Part K for the main theorem (agent m6-K)"];

(* ============================== S0  inputs ============================== *)
section["S0  inputs (read only) and their consistency"];
inF = {"group" -> PROJ <> "/scripts/data/e7/e7-group-data.m", "rays" -> PROJ <> "/work/eki/data/e7lg-rays.m",
   "frame" -> PROJ <> "/work/eki/data/e7lg-frame.m", "fix" -> PROJ <> "/work/eki/data/e7lg-fix.m", "k2" -> PROJ <> "/work/eki/data/e7lg-k2.m",
   "MKexact" -> PROJ <> "/work/route2e7/lr7/p2/data/e7k1x-result.m", "MKcand" -> PROJ <> "/work/eki/data/e7lg-mkformula.m",
   "e6group" -> PROJ <> "/scripts/data/e6/e6-group-data.m"};
inHash = Table[f[[1]] -> sha[f[[2]]], {f, inF}];
Do[Print["  ", f[[1]], ": ", f[[2]], "   sha256 ", f[[1]] /. inHash], {f, inF}];
gd = Global`pkgGet["group" /. inF];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, nodeChar, Cart, marks, cycG} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "nodeChar", "Cart", "marks", "cyclotomic"} /. gd;
rd = Global`pkgGet["rays" /. inF];
chosen = "chosen" /. rd; iotaB = Association["iotaB" /. rd]; Bclosed = "Bclosed" /. rd; nuB = "nu" /. rd; zB = "z" /. rd;
fr = Global`pkgGet["frame" /. inF];
{GammaXd, chXd, chXw, etaXd, GammaZd, chZd, etaZd, chiZd, chiXd, kAt, kC, wts, ptNames} =
  {"GammaX", "chX", "chXw", "etaX", "GammaZ", "chZ", "etaZ", "chiZ", "chiX", "kAt", "kC", "wts", "ptNames"} /. fr;
fx = Global`pkgGet["fix" /. inF]; {ptsF, lamP, lamC, cN} = {"pts", "lamP", "lamC", "cN"} /. fx;
k2 = Global`pkgGet["k2" /. inF]; {raysK2, LP, LW, LR, AinvClosed} = {"rays", "LP", "LW", "LR", "AinvClosed"} /. k2;
mkx = Global`pkgGet["MKexact" /. inF]; {MK, isoV, clusterAt, ptNamesX} = {"MK", "isoV", "clusterAt", "ptNames"} /. mkx;
MKc = "MK" /. Global`pkgGet["MKcand" /. inF];
gd6 = Global`pkgGet["e6group" /. inF];
np = Length[wts]; ncl = Length[irrNames]; nsec = ncl - 1; nr = Length[chosen]; fs = ages[[2 ;; ncl, 1]];
zero88 = ConstantArray[0, {8, 8}];
Print["  classes ", classNames, ";  irreducibles ", irrNames, ";  rays {k, m} ", chosen];
Print["  isolated fixed points ", ptNames, " with tangent weights/nu ", wts, ";  C = E_", cN];
chk["group data of 2O: |G| = 48 = sum of dim^2 = sum of the class sizes, 8 classes, |C(g)| = 48/|class|, cyclotomic polynomial Phi_48",
  Total[dims^2] == 48 && Total[clSize] == 48 && ncl == 8 && centOrd == 48/clSize && Expand[cycG - cyc48] === 0];
chk["ages: f1(c) + f2(c) = 1 and 0 < f1(c) <= 1/2 on the seven twisted sectors", andAll[Table[ages[[c, 1]] + ages[[c, 2]] == 1 && 0 < ages[[c, 1]] <= 1/2, {c, 2, ncl}]]];
chk["Part B data: eight rays, on the components C_4 and C_6 only, in the row order of the closed corner form e7lg-k2.m",
  nr == 8 && SubsetQ[{4, 6}, Union[chosen[[All, 1]]]] && raysK2 === chosen && nuB == 1];
chk["Part B insertions: integer coefficients, a_{c,n} = a_{c,-n}, iota_[-1] = 1, and |n|/k = 1 - 2 f1(c) for every monomial",
  andAll[Table[Module[{lst = iotaB[r[[1]]][[c]], kk = r[[1]]},
      lst === {} || (And @@ (IntegerQ /@ lst[[All, 2]]) && Sort[lst] === Sort[({-#[[1]], #[[2]]} &) /@ lst] && And @@ Table[Abs[t[[1]]]/kk == 1 - 2 fs[[c]], {t, lst}])],
     {r, chosen}, {c, nsec}]] && And @@ Table[iotaB[r[[1]]][[1]] === {{0, 1}}, {r, chosen}]];
chk["the exact McKay matrix of LR7/p2 (exact clusters over Q(zeta_8)) equals the candidate e7lg-mkformula.m in all 64 entries", Map[Together, MK - MKc, {2}] === zero88];
chk["fixed-point data: kAt = -lambda_p, kC = (-lambda_C, delta_{k,3}), C = E_3, weights (-2j, 2j+2), point names as in LR7/p2",
  kAt[[All, 1 ;; 7]] === -lamP && kAt[[All, 8]] === ConstantArray[0, np] && kC[[1 ;; 7, 1]] === -lamC && kC[[1 ;; 7, 2]] === UnitVector[7, 3] &&
   kC[[8]] === {0, 0} && cN == 3 && wts === ptsF[[All, 3]] && ptNames === ptNamesX && And @@ ((Total[#] == 2 && EvenQ[#[[1]]] && #[[1]] < 0) & /@ wts)];

(* ============================== S1  the matrices ============================== *)
section["S1  the matrices with inert Gamma, H and e^{i pi x} (h = hh, nu = z hh/2), and their agreement with the stored data"];
toInert[e_] := (e /. {Gamma[x_] :> gam[Expand[x]], HarmonicNumber[x_] :> harm[Expand[x]]}) /. Power[E, x_] :> ep[Expand[x/(I Pi)]];
normI[e_] := e /. {gam[x_] :> gam[Expand[x]], harm[x_] :> harm[Expand[x]], ep[x_] :> If[Expand[x] === 0, 1, ep[Expand[x]]]};   (* ep[0] = e^0 = 1 *)
sameQ[a_, b_] := Together[normI[a] - normI[b]] === 0;
sameM[a_, b_] := Dimensions[a] == Dimensions[b] && andAll[MapThread[sameQ, {a, b}, 2]];
qE = ep[hh];                                                                (* q = e^{i pi h} *)
Gc[c_] := If[c == 1, gam[-hh/2]^2/z, gam[fs[[c - 1]] - hh/2] gam[1 - fs[[c - 1]] - hh/2]];
Bsym = Table[Module[{kk = r[[1]], mm = r[[2]]}, Join[{ep[hh mm] gam[-hh/2] gam[-hh/2]/(2 gam[-hh])/(kk z)},
      Table[hh ep[(hh - 1) mm] Sum[t[[2]] ep[t[[1]] mm/kk] gam[(1 - hh + t[[1]]/kk)/2] gam[(1 - hh - t[[1]]/kk)/2]/(2 gam[1 - hh]), {t, iotaB[kk][[c]]}]/kk, {c, nsec}]]], {r, chosen}];
GXsym = DiagonalMatrix[Join[{gam[1 + hh/2]^2}, Table[gam[ages[[c, 1]] + hh/2] gam[ages[[c, 2]] + hh/2]/z, {c, 2, ncl}]]];
GZsym = DiagonalMatrix[Join[Table[gam[1 + wts[[p, 1]] hh/2] gam[1 + wts[[p, 2]] hh/2], {p, np}], {gam[1 + hh], gam[1 + hh]}]];
GZsym[[np + 2, np + 1]] = -(2/z) harm[hh] gam[1 + hh];
chZsym = Table[Which[c <= np, ep[kAt[[c, j]] hh], c == np + 1, ep[kC[[j, 1]] hh], True, (2 Pi I/z) kC[[j, 2]] ep[kC[[j, 1]] hh]], {c, np + 2}, {j, ncl}];
AKsym = Table[Join[Table[(LP[[p, i]] /. q -> qE) gam[-wts[[p, 1]] hh/2] gam[-wts[[p, 2]] hh/2]/(z gam[-hh]), {p, np}],
     {(2 (LW[[i]] /. q -> qE) harm[-1 - hh] + Pi (LR[[i]] /. q -> qE))/z, LW[[i]] /. q -> qE}], {i, nr}];
Dsym = DiagonalMatrix[Join[ConstantArray[1, np + 1], {Pi/z}]];
Fsym = Pi^2/(z gam[-hh]);
etaZsym = DiagonalMatrix[Join[Table[1/(wts[[p, 1]] wts[[p, 2]] nu^2), {p, np}], {0, 0}]];
etaZsym[[np + 1, np + 1]] = 1/(2 nu^2); etaZsym[[np + 1, np + 2]] = 1/(2 nu); etaZsym[[np + 2, np + 1]] = 1/(2 nu);
etaXsym = DiagonalMatrix[Join[{1/(48 nu^2)}, Table[1/centOrd[[c]], {c, 2, ncl}]]];
chk["Gamma_X built from the ages equals GammaX of e7lg-frame.m (nu/z = h/2)", sameM[GXsym, toInert[GammaXd /. nu -> z hh/2]]];
chk["Gamma_Z built from the weights (with the entry -(2/z) H_h Gamma(1+h) in row omega_C, column 1_C) equals GammaZ of e7lg-frame.m", sameM[GZsym, toInert[GammaZd /. nu -> z hh/2]]];
chk["ch_Z built from kAt, kC equals chZ of e7lg-frame.m", sameM[chZsym, toInert[chZd /. nu -> z hh/2]]];
chk["ch_X: (ch_X)_{c,rho} = chi_rho(g_c^-1) (group data) equals chXw and, exactly in Q(zeta_48), the stored exponential form chX",
  chXw === Transpose[chi][[invClass]] && andAll[Table[zero48[convWV[chXw[[c, r]] - toInert[chXd[[c, r]]]]], {c, ncl}, {r, ncl}]]];
chk["eta_Z and eta_X built from the weights and the centralisers equal etaZ, etaX of e7lg-frame.m", Map[Together, etaZsym - etaZd, {2}] === zero88 && Map[Together, etaXsym - etaXd, {2}] === zero88];
chk["A^{-1}_K built from LP, LW, LR equals AinvClosed of e7lg-k2.m (zz = z, q = e^{i pi h})", sameM[AKsym, toInert[AinvClosed /. {zz -> z, q -> qE}]]];
errB = Module[{bn = numAt[Bsym, 2 nuB/zB, 50]}, Max[Abs[Flatten[bn - Bclosed]]]/Max[Abs[Flatten[Bclosed]]]];
Print["  |B(recipe) - Bclosed|/|Bclosed| at the stored (nu, z) = (1, ", zB, "): ", sf[errB]];
chk["B built from the Part B recipe (chosen, iotaB) reproduces the stored tau-column matrix Bclosed at the stored (nu, z) to 1e-30", errB < 10^-30];

(* ============================== S2  mechanical reductions ============================== *)
section["S2  the Gamma-reflection reductions, mechanically and exactly (rules G1, G2, H1, H2 of k-lib.wl), F = pi^2/(z Gamma(-h))"];
BGX = Bsym . GXsym;
redOP = Table[reduceRatio[BGX[[i, c]], Fsym], {i, nr}, {c, ncl}];
chk["every entry of B Gamma_X is F times a rational function of v = e^{i pi h/2} over Q(zeta_48), free of pi, z, h: 64 of 64", andAll[redOP[[All, All, 1]]]];
OPv = redOP[[All, All, 2]];
AGD = AKsym . GZsym . Dsym;
redLR = Table[reduceRatio[AGD[[i, c]], Fsym], {i, nr}, {c, ncl}];
chk["every entry of A^{-1}_K Gamma_Z D, D = diag(1,..,1, pi/z), is F times a rational function of v over Q(zeta_48) (the H's cancel): 64 of 64", andAll[redLR[[All, All, 1]]]];
LRv = redLR[[All, All, 2]];
chZv = Map[Together[convWV[#]] &, Inverse[Dsym] . chZsym, {2}];
chk["ch_Z = D chZ(v), the omega_C row of chZ(v) being 2 i (exponent) without pi or z", FreeQ[chZv, Pi | z | hh | ep | gam]];
redXi = Table[reduceRatio[Bsym[[i, c]], ep[hh chosen[[i, 2]]] Gc[c]/(2 gam[-hh])], {i, nr}, {c, ncl}];
chk["B = (1/(2 Gamma(-h))) D_q Xi G with D_q = diag(q^m), G = diag(Gamma(-h/2)^2/z, Gamma(f1 - h/2) Gamma(f2 - h/2)) and Xi CONSTANT (free of h): 64 of 64",
  andAll[redXi[[All, All, 1]]] && FreeQ[redXi[[All, All, 2]], v]];
XiW = redXi[[All, All, 2]];

(* ============================== S3  the hand formulas in q ============================== *)
section["S3  the hand formulas in q = e^{i pi h} over Q(zeta_24) (eq:E7IOPside, eq:E7ILRside) and their exact agreement with S2"];
qToV[e_] := (e /. q -> v^2) /. y -> w^2;
chiy = Map[wToY, chi, {2}]; chXy = Map[wToY, chXw, {2}];
chk["the characters of 2O lie in Q(zeta_24) (even powers of zeta_48 only)", FreeQ[{chiy, chXy}, $Failed]];
chiVy = Table[If[c == 1, 2, y^Mod[24 ages[[c, 1]], 24] + y^Mod[-24 ages[[c, 1]], 24]], {c, ncl}];
pos2 = First[First[Position[irrNames, "2"]]];
chk["chi_V(g_c) = 2 cos(2 pi f1(c)) is the character of the natural representation V = 2 (exactly), so q^2 - chi_V(g) q + 1 = q^2 det(1 - g/q)",
  andAll[Table[zero24[chiVy[[c]] - chiy[[pos2, c]]], {c, ncl}]]];
XiPy = Table[Module[{kk = r[[1]], mm = r[[2]]}, Join[{1}, Table[(-1)^mm Sum[t[[2]] y^Mod[12 t[[1]] mm/kk, 24], {t, iotaB[kk][[c]]}], {c, nsec}]]], {r, chosen}];
OPq = Table[(-2 q^(chosen[[i, 2]] + 1)/chosen[[i, 1]]) XiPy[[i, c]]/(q^2 - chiVy[[c]] q + 1), {i, nr}, {c, ncl}];
bb = wts/2;
LRq = Table[Join[Table[-4 LP[[p, i]]/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}],
     {4 q (q^2 + 1) LW[[i]]/(q^2 - 1)^2 - 2 y^6 q iToY[LR[[i]]]/(q^2 - 1), -2 y^6 q LW[[i]]/(q^2 - 1)}], {i, nr}];
chZq = Table[Which[c <= np, q^kAt[[c, j]], c == np + 1, q^kC[[j, 1]], True, 2 y^6 kC[[j, 2]] q^kC[[j, 1]]], {c, np + 2}, {j, ncl}];
chk["eq:E7IOPside: (B Gamma_X)/F = (-2 q^{m+1}/k) Xi'_{r,c}/(q^2 - chi_V(g_c) q + 1) equals the mechanical reduction exactly: 64 of 64",
  andAll[Table[zero48[OPv[[i, c]] - qToV[OPq[[i, c]]]], {i, nr}, {c, ncl}]]];
chk["Xi = rows (1/k, -Xi'_{r,c}/k) with Xi'_{r,c} = (-1)^m iota^(k)_c(e^{i pi m/k}) (the constant matrix of S2) exactly: 64 of 64",
  andAll[Table[zero48[XiW[[i, c]] - qToV[If[c == 1, 1, -XiPy[[i, c]]]/chosen[[i, 1]]]], {i, nr}, {c, ncl}]]];
chk["eq:E7ILRside: (A^{-1}_K Gamma_Z D)/F (isolated: 4 q^{2j+1} L/((q^{2j}-1)(q^{2j+2}-1)); 1_C: 4q(q^2+1)W/(q^2-1)^2 - 2iqR/(q^2-1); omega_C: -2iqW/(q^2-1)) equals the mechanical reduction exactly: 64 of 64",
  andAll[Table[zero48[LRv[[i, c]] - qToV[LRq[[i, c]]]], {i, nr}, {c, ncl}]]];
chk["the isolated columns in the closed form 4 q^{2j+1}/((q^{2j}-1)(q^{2j+2}-1)) for the weights (-2j, 2j+2)",
  andAll[Table[Together[-4/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])) - Module[{jj = -bb[[p, 1]]}, 4 q^(2 jj + 1)/((q^(2 jj) - 1) (q^(2 jj + 2) - 1))]] === 0, {p, np}]]];
chk["chZ(q) (ch_Z with 2 pi i/z -> 2 i in the omega_C row) equals the mechanical chZ(v) exactly", andAll[Table[zero48[chZv[[c, j]] - qToV[chZq[[c, j]]]], {c, np + 2}, {j, ncl}]]];
Print["  Xi' (rows = rays ", chosen, ", columns 1_0, [-1], [4], [3], [6], [8], [8'], [4']), zeta_24 form: ", InputForm[Map[red24, XiPy, {2}]]];
Print["  chi_V(g_c), zeta_24 form: ", InputForm[Map[red24, chiVy]]];

(* ============================== S4  the identity ============================== *)
section["S4  the identity B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K, exactly, with the exact M_K of LR7/p2"];
lhsQ = OPq . chXy; rhsQ = LRq . chZq . MK;
zq = Table[zero24[lhsQ[[i, j]] - rhsQ[[i, j]]], {i, nr}, {j, ncl}];
Print["  route Q (hand formulas, Q(zeta_24)(q), numerators mod Phi_24): ", Count[Flatten[zq], True], " of 64 entries", tm[]];
chk["(route Q) the identity holds EXACTLY in all 64 entries as rational functions of q over Q(zeta_24)", andAll[zq]];
lhsV = OPv . chXw; rhsV = LRv . chZv . (MK /. q -> v^2);
zv = Table[zero48[lhsV[[i, j]] - rhsV[[i, j]]], {i, nr}, {j, ncl}];
Print["  route V (mechanical reductions, Q(zeta_48)(v), numerators mod Phi_48): ", Count[Flatten[zv], True], " of 64 entries", tm[]];
chk["(route V) the identity holds EXACTLY in all 64 entries as rational functions of v over Q(zeta_48)", andAll[zv]];
failsQ[lhs_, rhs_] := ! andAll[Table[zero24[lhs[[i, j]] - rhs[[i, j]]], {i, Length[lhs]}, {j, Length[lhs[[1]]]}]];
ctrl["a wrong M_K entry: [R_4] with q^16 O(phi_3) instead of q^15 O(phi_3) -- the identity fails", Module[{m2 = MK}, m2[[3, 8]] = q m2[[3, 8]]; failsQ[lhsQ, LRq . chZq . m2]]];
ctrl["a wrong M_K entry: the O_Z part of [R_3] q^-2 + q^-4 instead of q^-2 + q^-6 -- the identity fails", Module[{m2 = MK}, m2[[8, 6]] = q^-2 + q^-4; failsQ[lhsQ, LRq . chZq . m2]]];
ctrl["a wrong M_K: the columns of 2 and 2' exchanged (the Galois-conjugate labelling) -- the identity fails", failsQ[lhsQ, LRq . chZq . MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]]]];
ctrl["a transposed ch: B Gamma_X ch_X^T -- the identity fails", failsQ[OPq . Transpose[chXy], rhsQ]];
ctrl["a transposed ch: A^{-1}_K Gamma_Z ch_Z^T M_K -- the identity fails", failsQ[lhsQ, LRq . Transpose[chZq] . MK]];
ctrl["a wrong framing on Z: the weight of O(phi_6) at p6 q^-10 instead of q^-12 in ch_Z -- the identity fails", Module[{c2 = chZq}, c2[[5, 6]] = q^-10; failsQ[lhsQ, LRq . c2 . MK]]];
ctrl["a wrong framing on X: the denominators of [8] and [8'] exchanged (chi_V = sqrt2 <-> -sqrt2 in the Gamma_X reduction) -- the identity fails",
  Module[{cv = chiVy[[{1, 2, 3, 4, 5, 7, 6, 8}]], op2}, op2 = Table[(-2 q^(chosen[[i, 2]] + 1)/chosen[[i, 1]]) XiPy[[i, c]]/(q^2 - cv[[c]] q + 1), {i, nr}, {c, ncl}]; failsQ[op2 . chXy, rhsQ]]];
numFull[e_, h0_] := numAt[e /. {w -> Exp[2 Pi I/48], q -> ep[hh]}, h0, 60];
relErr[a_, b_] := Max[Abs[Flatten[{a - b}]]]/Max[Abs[Flatten[{a}]]];
relErrRows[a_, b_] := Max[Table[Max[Abs[a[[i]] - b[[i]]]]/Max[Abs[a[[i]]]], {i, Length[a]}]];     (* relative to the scale of each row *)
hC = -1/50 - I;
ctrl["a wrong framing on Z: Gamma_Z without its entry -(2/z) H_h Gamma(1+h) -- the reduction of A^{-1}_K Gamma_Z D fails (H does not cancel) and the identity is violated numerically",
  Module[{gz2 = GZsym, ok2, nd}, gz2[[np + 2, np + 1]] = 0; ok2 = andAll[Table[reduceRatio[(AKsym . gz2 . Dsym)[[i, c]], Fsym][[1]], {i, nr}, {c, ncl}]];
    nd = relErrRows[numFull[Bsym . GXsym . chXw, hC], numFull[AKsym . gz2 . chZsym . MK, hC]]; Print["    row-relative violation ", sf[nd]]; ! ok2 && nd > 10^-3]];
ctrl["a wrong framing on X: Gamma_X with the Gamma factors of [8] and [8'] exchanged -- the reduction of B Gamma_X fails and the identity is violated numerically",
  Module[{gx2 = GXsym, ok2, nd}, gx2[[6, 6]] = GXsym[[7, 7]]; gx2[[7, 7]] = GXsym[[6, 6]]; ok2 = andAll[Table[reduceRatio[(Bsym . gx2)[[i, c]], Fsym][[1]], {i, nr}, {c, ncl}]];
    nd = relErrRows[numFull[Bsym . gx2 . chXw, hC], numFull[AKsym . GZsym . chZsym . MK, hC]]; Print["    row-relative violation ", sf[nd]]; ! ok2 && nd > 10^-3]];
(* fields *)
inSub[e_, as_] := andAll[Table[zero24[e - gal24[e, a]], {a, as}]];
chk["(B Gamma_X)/F lies in Q(sqrt2)(q): every entry is fixed by zeta_24 -> zeta_24^7, ^17, ^23 (the automorphisms fixing sqrt2)", andAll[Map[inSub[#, {7, 17, 23}] &, OPq, {2}]]];
chk["... and not in Q(q): zeta_24 -> zeta_24^5 (sqrt2 -> -sqrt2) moves entries of the columns [8], [8']", ! andAll[Map[inSub[#, {5}] &, OPq[[All, {6, 7}]], {2}]]];
chk["(A^{-1}_K Gamma_Z D)/F and chZ(q) lie in Q(i)(q): fixed by zeta_24 -> zeta_24^5, ^13, ^17 (the automorphisms fixing i)",
  andAll[Map[inSub[#, {5, 13, 17}] &, LRq, {2}]] && andAll[Map[inSub[#, {5, 13, 17}] &, chZq, {2}]]];
chk["both sides of the identity, divided by F, lie in Q(q): every entry of (B Gamma_X ch_X)/F is fixed by all of Gal(Q(zeta_24)/Q)", andAll[Map[inSub[#, Rest[units24]] &, lhsQ, {2}]]];
Tq = Map[Module[{tt = Together[iToY[#]]}, Together[red24[Numerator[tt]]/red24[Denominator[tt]]]] &, rhsQ, {2}];
chk["the common value T = (B Gamma_X ch_X)/F = (A^{-1}_K Gamma_Z ch_Z M_K)/F has a representative in Q(q) free of zeta", FreeQ[Tq, y] && andAll[Table[zero24[Tq[[i, j]] - lhsQ[[i, j]]], {i, nr}, {j, ncl}]]];
(* Sqrt[2] and I forms for data/K.m *)
XiPs = Table[Module[{kk = r[[1]], mm = r[[2]]}, Join[{1}, Table[(-1)^mm Sum[t[[2]] Cos[Pi t[[1]] mm/kk], {t, iotaB[kk][[c]]}], {c, nsec}]]], {r, chosen}];
chiVs = Table[2 Cos[2 Pi ages[[c, 1]]], {c, ncl}];
OPs = Table[(-2 q^(chosen[[i, 2]] + 1)/chosen[[i, 1]]) XiPs[[i, c]]/(q^2 - chiVs[[c]] q + 1), {i, nr}, {c, ncl}];
LRs = Table[Join[Table[-4 LP[[p, i]]/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}],
     {4 q (q^2 + 1) LW[[i]]/(q^2 - 1)^2 - 2 I q LR[[i]]/(q^2 - 1), -2 I q LW[[i]]/(q^2 - 1)}], {i, nr}];
chZs = chZq /. y -> Exp[I Pi/12];
chXs = Map[ToRadicals[RootReduce[# /. w -> Exp[2 Pi I/48]]] &, chXw, {2}];
chk["the Sqrt[2]/I forms written to data/K.m (Xi', chi_V, OP side, LR side, chZ, ch_X) equal the cyclotomic forms exactly",
  andAll[Table[zero24[toY[OPs[[i, c]]] - OPq[[i, c]]] && zero24[toY[XiPs[[i, c]]] - XiPy[[i, c]]] && zero24[toY[LRs[[i, c]]] - LRq[[i, c]]], {i, nr}, {c, ncl}]] &&
   andAll[Table[zero24[toY[chiVs[[c]]] - chiVy[[c]]], {c, ncl}]] && andAll[Table[zero24[toY[chXs[[c, r]]] - chXy[[c, r]]], {c, ncl}, {r, ncl}]] &&
   andAll[Table[zero24[toY[chZs[[c, j]] /. Exp[I Pi/12] -> y] - chZq[[c, j]]], {c, np + 2}, {j, ncl}]]];
Print["  Xi' = ", InputForm[XiPs]];
Print["  chi_V(g_c) = ", InputForm[chiVs]];
exT = Factor[Tq[[1, 1]]];
Print["  example: T at (ray {4,0}, rho = 1) = ", InputForm[exT]];
chk["example (ray {4,0}, rho = 1): -(q/2)[1/(q-1)^2 + 1/(q+1)^2 + 2/(q^2+1) - 4(q^2+1)/(q^4+1)] (hand, the sqrt2 cancelling in the [8] + [8'] pair) equals T exactly",
  Together[exT - (-(q/2) (1/(q - 1)^2 + 1/(q + 1)^2 + 2/(q^2 + 1) - 4 (q^2 + 1)/(q^4 + 1)))] === 0];

(* ============================== S5  invertibility ============================== *)
section["S5  invertibility off a discrete set: exact determinants; the McKay matrix"];
dChX = red24[Det[chXy]];
sgnX = Which[zero24[dChX - 9216 s2Y], 1, zero24[dChX + 9216 s2Y], -1, True, 0];
Print["  det ch_X = ", sgnX, " x 9216 sqrt2"];
chk["det ch_X = +-9216 sqrt2, and (det ch_X)^2 = prod_c |C(g_c)| = 2^21 3^4 (column orthogonality of the real character table)", sgnX != 0 && zero24[dChX^2 - Times @@ centOrd] && Times @@ centOrd == 2^21 3^4];
dChZ = Together[iToY[Det[chZq]]];
PZ = Together[red24[Numerator[dChZ] (-y^6)/2]/red24[Denominator[dChZ]]];
Print["  det ch_Z = (2 pi i/z) PZ(q), PZ = ", InputForm[Factor[PZ]]];
chk["det ch_Z = (2 pi i/z) PZ(q) with PZ a nonzero Laurent polynomial with integer coefficients", FreeQ[PZ, y] && PZ =!= 0 && Module[{tt = Together[PZ]}, PolynomialQ[Numerator[tt], q] && MatchQ[Denominator[tt], 1 | q | q^_Integer] && And @@ (IntegerQ /@ CoefficientList[Numerator[tt], q])]];
LRWy = Table[Join[Table[LP[[p, i]], {p, np}], {iToY[LR[[i]]], LW[[i]]}], {i, nr}];
dLRW = Together[iToY[Det[LRWy]]];
PA = Together[red24[Numerator[dLRW] (-y^6)/2]/red24[Denominator[dLRW]]];
Print["  det[L | R | W] = 2 i PA(q), PA = ", InputForm[Factor[PA]]];
chk["det[L | R | W] = 2i PA(q) with PA a nonzero Laurent polynomial with integer coefficients", FreeQ[PA, y] && PA =!= 0 && Module[{tt = Together[PA]}, PolynomialQ[Numerator[tt], q] && MatchQ[Denominator[tt], 1 | q | q^_Integer] && And @@ (IntegerQ /@ CoefficientList[Numerator[tt], q])]];
dAcore = Det[Table[Join[Table[LP[[p, i]], {p, np}], {(2 LW[[i]] HHs + Pi iToY[LR[[i]]])/z, LW[[i]]}], {i, nr}]];
chk["multilinearity: det[L | (2 W H + pi R)/z | W] = (pi/z) det[L | R | W] identically in H (so det A^{-1}_K = (pi/z) 2i PA(q) prod_p Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h)))",
  zero24[dAcore - (Pi/z) Det[LRWy]]];
cycFactors[pp_] := Module[{fl = FactorList[Together[pp] q^200]}, fl];
Print["  factors of PZ q^200: ", InputForm[cycFactors[PZ]]];
Print["  factors of PA q^200: ", InputForm[cycFactors[PA]]];
cycProd = Cyclotomic[1, q]^6 Cyclotomic[2, q]^6 Cyclotomic[4, q]^2 Cyclotomic[3, q] Cyclotomic[6, q];
chk["PZ = q^-116 Phi_1^6 Phi_2^6 Phi_4^2 Phi_3 Phi_6 and PA = -16 q^78 Phi_1^6 Phi_2^6 Phi_4^2 Phi_3 Phi_6 exactly (so both vanish at q = e^{i pi h} iff q^4 = 1 or q^6 = 1, i.e. h in (1/2)Z u (1/3)Z)",
  Together[PZ q^116 - cycProd] === 0 && Together[PA + 16 q^78 cycProd] === 0];
chk["prod_c (q^2 - chi_V(g_c) q + 1) = Phi_1^2 Phi_2^2 Phi_4^2 Phi_3 Phi_6 Phi_8 (the denominators of the orbifold side; [8] and [8'] pair to Phi_8 = q^4 + 1)",
  zero24[Product[q^2 - chiVy[[c]] q + 1, {c, ncl}] - Cyclotomic[1, q]^2 Cyclotomic[2, q]^2 Cyclotomic[4, q]^2 Cyclotomic[3, q] Cyclotomic[6, q] Cyclotomic[8, q]]];
dXi = red24[Det[XiPy]];
Print["  det Xi' = ", InputForm[dXi], "  (= ", InputForm[ToRadicals[RootReduce[dXi /. y -> Exp[I Pi/12]]]], ")"];
chk["(cross-check of Part B) det Xi' != 0, so det B = (2 Gamma(-h))^-8 q^25 det Xi det G != 0 for Re h < 0", dXi =!= 0 && nz24[dXi]];
detOP = Product[-2 q^(chosen[[i, 2]] + 1)/chosen[[i, 1]], {i, nr}] Det[XiPy] Product[1/(q^2 - chiVy[[c]] q + 1), {c, ncl}];
detLR = Product[-4/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}] (-2 y^6 q/(q^2 - 1))^2 Det[LRWy];
chk["the factored determinants agree with direct determinants of the 8 x 8 matrices at q = 3/7 (exact)",
  zero24[(detOP /. q -> 3/7) - Det[OPq /. q -> 3/7]] && zero24[(detLR /. q -> 3/7) - Det[LRq /. q -> 3/7]]];
chk["determinant identity: det(OP) det(ch_X) = det(LR) det(chZ) det(M_K) exactly (the determinant of the identity)", zero24[detOP Det[chXy] - detLR Det[chZq] Det[MK]]];
laurentZ[e_] := Module[{tt = Together[e]}, PolynomialQ[Numerator[tt], q] && MatchQ[Denominator[tt], 1 | q | q^_Integer] && And @@ (IntegerQ /@ CoefficientList[Numerator[tt], q])];
chk["M_K has integer Laurent polynomial entries", andAll[Map[laurentZ, MK, {2}]]];
chk["det M_K = -q^43", Together[Det[MK] + q^43] === 0];
MKinv = Map[Together, Inverse[MK], {2}];
chk["M_K^-1 has integer Laurent polynomial entries: M_K in GL_8(Z[q, q^-1])", andAll[Map[laurentZ, MKinv, {2}]] && Map[Together, MKinv . MK - IdentityMatrix[8], {2}] === zero88];
permMK = Table[Flatten[Position[MK[[i]], x_ /; x =!= 0, {1}, Heads -> False]], {i, 7}];
chk["by hand: the rows O(phi_1..7) have one nonzero entry each, in the columns 2, 3, 4, 3', 2', 1', 2'' (the characters of the nodes), a monomial; the row O_Z has 1 in the column 1; the permutation has sign -1 and the exponents sum to 43",
  (Length /@ permMK) === ConstantArray[1, 7] && Flatten[permMK] === nodeChar && MK[[8, 1]] === 1 &&
   Signature[Append[Flatten[permMK], 1]] == -1 && Total[Table[Exponent[MK[[i, permMK[[i, 1]]]], q], {i, 7}]] == 43 && And @@ Table[MatchQ[MK[[i, permMK[[i, 1]]]], 1 | q | q^_Integer], {i, 7}]];
gsv = MK /. q -> 1;
chk["classical limit q = 1: column rho of M_K = e_{phi_k(rho)} + (dim rho - 1) e_{O_Z}, k(rho) the node of rho; column 1 = e_{O_Z} (Gonzalez-Sprinberg-Verdier)",
  And @@ Table[gsv[[All, rr]] === If[rr == 1, UnitVector[8, 8], UnitVector[8, First[First[Position[nodeChar, rr]]]] + (dims[[rr]] - 1) UnitVector[8, 8]], {rr, ncl}]];

(* ============================== S6  numerical sanity ============================== *)
section["S6  numerical sanity (60 digits; NOT used in any proof)"];
numV[e_, h0_] := N[e /. {v -> Exp[I Pi h0/2], w -> Exp[2 Pi I/48]}, 60];
h0s = {-1/50 - I, -3/10 + I/7};
resN = Table[Module[{fn = numFull[Fsym, h0]},
    {relErrRows[numFull[Bsym . GXsym . chXw, h0], numFull[AKsym . GZsym . chZsym . MK, h0]],
     relErrRows[numFull[BGX, h0], fn numV[OPv, h0]], relErrRows[numFull[AGD, h0], fn numV[LRv, h0]]}], {h0, h0s}];
Print["  {identity, OP reduction, LR reduction} row-relative residuals at h = ", h0s, ": ", Map[sf, resN, {2}]];
chk["[NUM] the identity with the Gamma functions, and both reductions, hold numerically to 1e-40 at two h", Max[resN] < 10^-40];
x0 = 3/10 + 7 I/10;
chk["[NUM] rule H1 (H_x = H_{-x} + 1/x - pi cot(pi x)) holds numerically at x = 3/10 + 7i/10", Abs[N[HarmonicNumber[x0], 40] - N[HarmonicNumber[-x0] + 1/x0 - Pi Cot[Pi x0], 40]] < 10^-35];
resU = Table[Module[{uz, umz, uk, sy},
    uz = Inverse[numFull[AKsym, h0]] . numFull[Bsym, h0]; umz = Inverse[numFull[AKsym, -h0]] . numFull[Bsym, -h0];
    uk = Inverse[numFull[GZsym . chZsym, h0]] . uz . numFull[GXsym . chXw, h0];
    sy = Transpose[umz] . numFull[etaZsym, h0] . uz;
    {relErr[numFull[MK, h0], uk], relErr[numFull[etaXsym, h0], sy]}], {h0, h0s}];
Print["  U = (A^{-1}_K)^-1 B at nu = 1, z = 2/h:  {|U_K - M_K|/|M_K| (max norm; |M_K| ~ e^{15 pi} at Im h = -1), symplecticity residual} = ", Map[sf, resU, {2}]];
chk["[NUM] U_K = M_K (relative to max |M_K|) and U(-z)^T eta_Z U(z) = eta_X for U = (A^{-1}_K)^-1 B, to 1e-35 at two h", Max[resU] < 10^-35];

(* ============================== S7  framing isometries ============================== *)
section["S7  the framing isometries (lem:framing_isometry for E7), exactly: (Gamma ch)(-z)^T eta (Gamma ch)(z) = c(z) chi, c(z) = -4 pi^2/(z^2 q)"];
chiZloc = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, kk]])/((1 - q^-wts[[p, 1]]) (1 - q^-wts[[p, 2]])), {p, np}] +
      q^(kC[[l, 1]] - kC[[kk, 1]]) ((kC[[l, 2]] - kC[[kk, 2]] + 1)/(1 - q^-2) + 2 q^-2/(1 - q^-2)^2)], {kk, ncl}, {l, ncl}];
chk["chi_Z of e7lg-frame.m equals chi_{C*}(Z, V^v (x) W) by localisation (six points and the curve C, N_C^v = O(2) q^-2), recomputed here", Map[Together, chiZloc - chiZd, {2}] === zero88];
chiXcls = Table[(1/48) Sum[clSize[[c]] chiy[[rr, c]] gal24[chiy[[ss, c]], 23]/(1 - chiVy[[c]]/q + q^-2), {c, ncl}], {rr, ncl}, {ss, ncl}];
chk["chi_X of e7lg-frame.m equals the class sum (1/48) sum_g chi_rho(g) conj(chi_sigma(g))/det(1 - g/q), recomputed here over Q(zeta_24)",
  andAll[Table[zero24[chiXcls[[rr, ss]] - chiXd[[rr, ss]]], {rr, ncl}, {ss, ncl}]]];
cz = -4 Pi^2/(z^2 qE);
isoZ[gz_, et_, cfac_] := Module[{fz = gz . chZsym, lz, rz}, lz = Transpose[flipZ[fz]] . (et /. nu -> z hh/2) . fz;
   rz = Table[reduceRatio[lz[[i, j]], cfac], {i, ncl}, {j, ncl}];
   If[! andAll[rz[[All, All, 1]]], {False, "reduction fails"}, {andAll[Table[zero48[rz[[i, j, 2]] - (chiZd[[i, j]] /. q -> v^2)], {i, ncl}, {j, ncl}]], "compared"}]];
isoX[gx_, et_, cfac_] := Module[{fx2 = gx . chXw, lx, rx}, lx = Transpose[flipZ[fx2]] . (et /. nu -> z hh/2) . fx2;
   rx = Table[reduceRatio[lx[[i, j]], cfac], {i, ncl}, {j, ncl}];
   If[! andAll[rx[[All, All, 1]]], {False, "reduction fails"}, {andAll[Table[zero48[rx[[i, j, 2]] - (chiXd[[i, j]] /. q -> v^2)], {i, ncl}, {j, ncl}]], "compared"}]];
rZ = isoZ[GZsym, etaZsym, cz]; Print["  Z side: ", rZ, tm[]];
chk["(Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = c(z) chi_Z EXACTLY: every entry reduces (G1, G2, H1, H2) and equals chi_Z(q): 64 of 64", rZ[[1]]];
rX = isoX[GXsym, etaXsym, cz]; Print["  X side: ", rX, tm[]];
chk["(Gamma_X ch_X)(-z)^T eta_X (Gamma_X ch_X)(z) = c(z) chi_X EXACTLY: every entry reduces (G1, G2) and equals chi_X(q): 64 of 64", rX[[1]]];
ctrl["Gamma_Z without its harmonic-number entry: the Z isometry fails", Module[{gz2 = GZsym}, gz2[[np + 2, np + 1]] = 0; ! isoZ[gz2, etaZsym, cz][[1]]]];
ctrl["eta_Z without its off-diagonal entries 1/(2 nu): the Z isometry fails", Module[{et2 = etaZsym}, et2[[np + 1, np + 2]] = 0; et2[[np + 2, np + 1]] = 0; ! isoZ[GZsym, et2, cz][[1]]]];
ctrl["Gamma_X with the Gamma factors of the sector [8] replaced by those of [4] (ages 1/4, 3/4): the X isometry fails", Module[{gx2 = GXsym}, gx2[[6, 6]] = GXsym[[3, 3]]; ! isoX[gx2, etaXsym, cz][[1]]]];
ctrl["eta_X with 1/|C(g)| of [4'] replaced by 1/8 (that of [4]): the X isometry fails", Module[{et2 = etaXsym}, et2[[8, 8]] = 1/8; ! isoX[GXsym, et2, cz][[1]]]];
ctrl["c(z) without the factor 1/q: both isometries fail", ! isoZ[GZsym, etaZsym, -4 Pi^2/z^2][[1]] && ! isoX[GXsym, etaXsym, -4 Pi^2/z^2][[1]]];

(* ============================== S8  McKay isometry ============================== *)
section["S8  the McKay isometry M_K(1/q)^T chi_Z M_K(q) = chi_X, exactly, for the exact M_K"];
mckRes[m_] := Map[Together, Transpose[m /. q -> 1/q] . chiZd . m - chiXd, {2}];
chk["M_K(1/q)^T chi_Z M_K(q) = chi_X EXACTLY in all 64 entries (rational functions of q over Q)", mckRes[MK] === zero88];
chk["the same with chi_Z, chi_X recomputed in S7 (localisation, class sum)", andAll[Table[zero24[(Transpose[MK /. q -> 1/q] . chiZloc . MK)[[i, j]] - chiXcls[[i, j]]], {i, ncl}, {j, ncl}]]];
ctrl["one entry of M_K multiplied by q ([R_1'] = q O(phi_6)): the isometry fails", Module[{m2 = MK}, m2[[6, 2]] = q; mckRes[m2] =!= zero88]];
ctrl["the columns of 2 and 2' of M_K exchanged: the isometry fails", mckRes[MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]]] =!= zero88];
ctrl["M_K(q)^T in place of M_K(1/q)^T: the isometry fails", Map[Together, Transpose[MK] . chiZd . MK - chiXd, {2}] =!= zero88];
tw1 = Table[First[First[Position[Table[andAll[Table[zero24[chiy[[rr, c]] chiy[[2, c]] - chiy[[ss, c]]], {c, ncl}]], {ss, ncl}], True]]], {rr, ncl}];
Print["  tensoring by the sign character 1' permutes the irreducibles as ", irrNames[[tw1]]];
chk["(information) the permutation rho -> rho (x) 1' preserves chi_X exactly (P^T chi_X P = chi_X); it moves the trivial representation",
  Map[Together, chiXd[[tw1, tw1]] - chiXd, {2}] === zero88 && tw1[[1]] != 1];

(* ============================== S9  the labelling ============================== *)
section["S9  the labelling: E7 has no labelling choice"];
dualPerm[ch_, cycl_, var_, nn_] := Table[First[Flatten[Position[Table[
        Map[PolynomialRemainder[#, cycl, var] &, Expand[(ch[[rr]] /. var -> var^(nn - 1)) - ch[[ss]]]] === ConstantArray[0, Length[ch[[1]]]], {ss, Length[ch]}], True]]], {rr, Length[ch]}];
dP7 = dualPerm[chi, cyc48, w, 48];
gd6chi = "chi" /. gd6; gd6cyc = "cyclotomic" /. gd6; gd6irr = "irrNames" /. gd6;
dP6 = dualPerm[gd6chi, gd6cyc, w, 24];
Print["  rho -> rho^* (the character of the dual is the complex conjugate):  E7 ", irrNames[[dP7]], ";  E6 ", gd6irr[[dP6]]];
chk["every class of 2O is self-inverse (invClass = identity)", invClass === Range[8]];
chk["every irreducible character of 2O is real (fixed by zeta_48 -> zeta_48^47), so rho^* = rho for all eight rho: the matrix of O_rho -> [R_rho^*] IS the matrix of O_rho -> [R_rho] (labellings A and B coincide)", dP7 === Range[8]];
ctrl["the same test on 2T (E6) finds the non-self-dual pairs 1' <-> 1'', 2' <-> 2'' (the two E6 labellings)", dP6 === {1, 3, 2, 4, 6, 5, 7}];
autD[cm_] := Select[Permutations[Range[Length[cm]]], cm[[#, #]] === cm &];
aut7 = autD[Cart]; aut6 = autD["Cart" /. gd6];
chk["the E7 Dynkin diagram has no automorphism other than the identity (all 5040 permutations tested)", aut7 === {Range[7]}];
ctrl["the same search on the E6 Cartan matrix finds the flip (two automorphisms)", Length[aut6] == 2];
adjV = Table[(1/48) Sum[clSize[[c]] chiy[[pos2, c]] chiy[[rr, c]] gal24[chiy[[ss, c]], 23], {c, ncl}], {rr, ncl}, {ss, ncl}];
adjV = Map[red24, adjV, {2}];
autM = Select[Permutations[Range[8]], adjV[[#, #]] === adjV &];
Print["  automorphisms of the McKay graph of V: ", Map[irrNames[[#]] &, autM]];
chk["the McKay graph of V (affine E7) has exactly two automorphisms; the only one fixing the trivial representation is the identity; the other is rho -> rho (x) 1'",
  FreeQ[adjV, y] && Length[autM] == 2 && Select[autM, #[[1]] == 1 &] === {Range[8]} && MemberQ[autM, tw1]];
chk["Ito-Nakamura (LR7/p2): at every isolated fixed point the nontrivial summands of V(I) are exactly the characters chi_k = nodeChar(k) of the curves E_k through it",
  And @@ Table[Sort[isoV[[clusterAt[[p]]]][[All, 1]]] === Sort[irrNames[[nodeChar[[DeleteCases[ptsF[[p, 2]], 0]]]]]], {p, np}]];
worbit[cm_, st_] := Module[{seen = {st}, front = {st}, nw, rk = Length[cm]},
   While[front =!= {}, nw = Union[Flatten[Table[If[f[[ii]] != 0, f - f[[ii]] cm[[ii]], Nothing], {f, front}, {ii, rk}], 1]];
     nw = Complement[nw, seen]; seen = Union[seen, nw]; front = nw]; seen];
mnode = First[First[Position[marks, 1]]];
orb7 = worbit[Cart, UnitVector[7, mnode]];
orb6 = worbit["Cart" /. gd6, UnitVector[6, 1]];
chk["the minuscule weight omega_" <> ToString[mnode] <> " of E7 (mark 1) has a W-orbit of 56 weights, closed under negation: -1 lies in W(E7) and W(omega) = -W(omega), so the orbit choice of rmk:E6Ilabelling(d) does not arise",
  Length[orb7] == 56 && Sort[-orb7] === Sort[orb7]];
ctrl["the same test on E6: W(omega_1) has 27 weights and is NOT closed under negation (the E6 choice W(omega_1) versus W(omega_5) = -W(omega_1))", Length[orb6] == 27 && Sort[-orb6] =!= Sort[orb6]];

(* ============================== S10  data/K.m ============================== *)
section["S10  data/K.m"];
Kdata = {
   "note" -> "m6-K (workflow 6, 8 Oct 2026): E7 Part K for the main theorem.  Conventions: h = 2 nu/z, q = e^{i pi h}, F = pi^2/(z Gamma(-h)), D = diag(1,..,1, pi/z) (omega_C column/row). " <>
     "Rows = the Part B rays in the order 'rays'; columns of B and Gamma_X: H(X) basis (1_0, [-1], [4], [3], [6], [8], [8'], [4']); K(X) basis O_rho, rho in 'irrNames'; " <>
     "H(Z) basis (P_1..P_6 in 'ptNames', 1_C, omega_C); K(Z) basis (O(phi_1..7), O_Z).  All matrices below are exact.",
   "inputs" -> Table[f[[1]] -> {f[[2]], f[[1]] /. inHash}, {f, inF}],
   "rays" -> chosen, "irrNames" -> irrNames, "classNames" -> classNames, "ptNames" -> ptNames, "weights" -> wts, "ages" -> ages,
   "XiPrime" -> XiPs, "chiV" -> chiVs,
   "OPside" -> OPs, "OPsideFormula" -> "(B Gamma_X)_{r,c} = F (-2 q^{m+1}/k) XiPrime_{r,c}/(q^2 - chiV_c q + 1) = -F q^m XiPrime_{r,c}/(2 k sin pi(f1(c) + h/2) sin pi(f1(c) - h/2)), r = {k, m}, f1(1_0) = 0",
   "LRside" -> LRs, "LRsideFormula" -> "(A^{-1}_K Gamma_Z D)/F: isolated column p with weights (-2j, 2j+2): 4 q^{2j+1} L_{kp}/((q^{2j}-1)(q^{2j+2}-1)) = L/(sin(pi a1 h/2) sin(pi a2 h/2)); 1_C: 4q(q^2+1)W/(q^2-1)^2 - 2iqR/(q^2-1) = -(2W cot(pi h) + R)/sin(pi h); omega_C: -2iqW/(q^2-1) = -W/sin(pi h)",
   "chZq" -> chZs, "chZqNote" -> "ch_Z = D chZq: the omega_C row 2 pi i/z delta_{k3} q^-24 = (pi/z) 2 i delta_{k3} q^-24",
   "chX" -> chXs, "T" -> Tq, "TNote" -> "T = (B Gamma_X ch_X)/F = (A^{-1}_K Gamma_Z ch_Z M_K)/F, in Q(q)",
   "Bfactorisation" -> "B = (1/(2 Gamma(-h))) D_q Xi G, D_q = diag(q^m), G = diag(Gamma(-h/2)^2/z, Gamma(f1 - h/2) Gamma(f2 - h/2)), Xi rows (1/k, -XiPrime_{r,c}/k): constant",
   "detXiPrime" -> ToRadicals[RootReduce[dXi /. y -> Exp[I Pi/12]]],
   "MK" -> MK, "MKinv" -> MKinv, "detMK" -> -q^43,
   "detChX" -> sgnX 9216 Sqrt[2], "PZ" -> PZ, "detChZ" -> "(2 pi i/z) PZ(q)", "PA" -> PA,
   "detAK" -> "det A^{-1}_K = (pi/z) 2 i PA(q) prod_p Gamma(-a1(p) h/2) Gamma(-a2(p) h/2)/(z Gamma(-h))",
   "detGammaX" -> "Gamma(1+h/2)^2 prod_{c twisted} Gamma(f1(c)+h/2) Gamma(f2(c)+h/2)/z", "detGammaZ" -> "prod_p Gamma(1+a1(p)h/2) Gamma(1+a2(p)h/2) Gamma(1+h)^2",
   "PZfactored" -> "q^-116 Phi_1^6 Phi_2^6 Phi_4^2 Phi_3 Phi_6", "PAfactored" -> "-16 q^78 Phi_1^6 Phi_2^6 Phi_4^2 Phi_3 Phi_6",
   "exceptionalSets" -> {"SX" -> "poles of Gamma_X and of Gamma_Z in Re h < 0: -((1/4)Z_{>0} u (1/3)Z_{>0})",
     "zerosDetChZ" -> "(1/2)Z u (1/3)Z (in Re h < 0: P_J n {Re h < 0})", "polesAK" -> "in Re h < 0: -((1/2)Z_{>0} u (1/3)Z_{>0}) = P_J n {Re h < 0}",
     "zerosDetAK" -> "(1/2)Z u (1/3)Z, so A^{-1}_K is holomorphic and invertible on all of Omega = {Re h < 0} minus P_J",
     "framingsInvertible" -> "Gamma_X ch_X and Gamma_Z ch_Z are holomorphic and invertible on {Re h < 0} minus -((1/4)Z_{>0} u (1/3)Z_{>0}); on Omega they fail only at h = -(2n+1)/4"},
   "cz" -> -4 Pi^2/(z^2 q), "etaX" -> etaXd, "etaZ" -> etaZd, "chiX" -> chiXd, "chiZ" -> chiZd,
   "labelling" -> {"selfDual" -> (dP7 === Range[8]), "dynkinAutomorphisms" -> Length[aut7], "mckayGraphAutomorphisms" -> Length[autM],
     "mckayAutFixingTrivial" -> Length[Select[autM, #[[1]] == 1 &]], "minusOneInWeylGroup" -> (Sort[-orb7] === Sort[orb7]), "tensorBy1prime" -> irrNames[[tw1]]},
   "checksAtWrite" -> {"passed" -> nPass, "failed" -> nFail, "controls" -> nCtrl, "controlsDetected" -> nCtrlSeen}};
Global`pkgPut[Kdata, dataDir <> "/K.m"];
chk["data/K.m written and read back", Global`pkgFileExistsQ[dataDir <> "/K.m"] && (("MK" /. Global`pkgGet[dataDir <> "/K.m"]) === MK)];
finish[];
