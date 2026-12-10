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
(* vr-sample.wls [nS] -- agent v-rev (E7 stage C1, adversarial review), 7 Oct 2026.  NUMERICAL STRESS TEST, NOT A PROOF.
   For each of the eight corners, with the polydisc radii, the stored E_b and the denominators of the frozen corner files:
   S  (Step 3) the wall map, re-implemented from the agent's stated formulas, is evaluated at random points of the polydisc P(s)
      (half on the distinguished boundary, half inside); every component of the image must lie in its disc: ratio |F_j - c_j|/r_j(s) < 1;
   V  (Step 4) the value numerator num_b of the agent's exact identity den_b (rho_b - 1) = num_b, evaluated at random points of the domain
      on which the agent's graded Taylor model bounds it (the fixed-point substitutions made exactly as in the agent's script), must satisfy
      |num_b| <= den0_b E_b(s) (the stored compact E_b dominates epsBar_b(s)/(1 - epsBar_b(s0)) = epN_b(s)/(den0_b (1 - epsBar_b(s0)))).
   at s = s0, s0/2, s0/8, 1/1000 along the path (Q_k = e^{2 pi i marks_k/48} s^(2 dd_k), r = e^{i pi/12} s), 120-digit arithmetic.
   Controls: radii / 4 must make S fail; c_b -> 0 must make V fail. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "vr-lib.wl"];
argsS = Rest[$ScriptCommandLine];
nS = If[Length[argsS] >= 1, ToExpression[argsS[[1]]], 40];
SeedRandom[20261007];
Print["vr-sample.wls   ", DateString[], "   samples per (corner, s, test): ", nS];
sVals = {s0, s0/2, s0/8, 1/1000};

(* ---------------- corner definitions ---------------- *)
(* each corner: "rad"[s] -> list of radii (with "cen"[sigBase] the centres), "F"[pt, q, r, sig] -> image minus centre,
   "vdom"[s, sigBase] -> a random point of the value domain, "num"[pt, q, r, sig, cfac] -> num_b (cfac multiplies c_b: 1 true, 0 control),
   "Eb"[s] -> den0 E_b(s) *)
corners = <||>;
epolyF[f_] := Function[{x}, Evaluate[encF[f]["Epoly"] /. Global`s -> x]];

(* ===== node corners C- (sg = +1) and C+ (sg = -1) ===== *)
Module[{pdm = encF["enc-Cminus.m"]["polydisc"], radNode, Ke, Kf, Kg, Kw, xK, den0N},
  radNode = Join[Table[pdm[k], {k, {"v_a1", "v_a2", "v_b3", "v_b2", "v_b1", "v_g"}}], {pdm["w2-1"], pdm["w4-1"], pdm["w7-1"], pdm["om-sg"]}];
  {Ke, Kf, Kg, Kw} = {pdm["w2-1"][[1]], pdm["w4-1"][[1]], pdm["w7-1"][[1]], pdm["om-sg"][[1]]};
  xK = ((1 + Ke s0^2) (1 + Kf s0^4) (1 + Kg s0^10) - 1)/s0^2;
  den0N = (1 - s0)^2 (1 - s0 (s0^2 + s0^4 + s0^10));
  Do[With[{sg = sgv, file = If[sgv == 1, "enc-Cminus.m", "enc-Cplus.m"], rn = radNode, xKK = xK, dn = den0N},
     corners[If[sg == 1, "C-", "C+"]] = <|
       "rad" -> Function[{s}, (#[[1]] s^#[[2]]) & /@ rn],
       "cen" -> Function[{sb}, Join[sb, {1, 1, 1, sg}]],
       "F" -> Function[{pt, q, r, sig}, Module[{a1, a2, b3, b2, b1, g, w2, w4, w7, om, w3, uu, Fv},
          {a1, a2, b3, b2, b1, g, w2, w4, w7, om} = pt; w3 = r om; uu = 1/w3;
          Fv = Table[-RN[baseIdx[[j]], {a1, a2, b3, b2, b1, g}, uu, q], {j, 6}];
          Join[Fv - 0, {a2 - q[[2]] w3 a1/w2 + q[[1]] q[[2]]^2 w3^2/w2^2 - 1,
            b3 - q[[4]] b2 w3/w4 + q[[4]]^2 q[[5]] b1 w3^2/w4^2 - q[[4]]^3 q[[5]]^2 q[[6]] w3^3/w4^3 - 1,
            g - q[[7]] w3/w7 - 1, sg Sqrt[w2 w4 w7] - sg}]]],
       (* F returns (F_v - 0) for the base, whose centres are subtracted below as F_base = sigma + F_v: the base deviation is F_v itself *)
       "baseIsDev" -> True,
       "vdom" -> Function[{s, sb, mode}, Join[Table[rpt[sb[[j]], rn[[j, 1]] s^rn[[j, 2]], mode], {j, 6}], {rpt[0, xKK s^2, mode]}]],
       "num" -> Function[{pt, q, r, sig, cfac}, Module[{u, x, sq, w3, uu, a2o, P0, R3rest, lamS, cc},
          u = Take[pt, 6]; x = pt[[7]]; sq = Sqrt[1 + x]; w3 = r sg sq; uu = 1/w3;
          a2o = sig[[2]] - RN[2, u, uu, q];
          P0 = a2o u[[3]] u[[6]];
          R3rest = RN[3, u, uu, q] - q[[3]] u[[2]] u[[3]] u[[6]] uu;
          lamS = (1 - sg r)^2; cc = cfac (-sg r (q[[2]] + q[[4]] + q[[7]]));
          sig[[3]] - w3 - q[[3]] P0 uu - R3rest - lamS (1 + cc)]],
       "Eb" -> With[{ef = epolyF[file]}, Function[{s}, dn ef[s]]]|>], {sgv, {1, -1}}]];

(* ===== A1/A2 corners on the cubic arm and the quadratic arm (c1-a12) ===== *)
bMinus[al_] := (9 al - 2 + 2 (1 - 3 al)^(3/2))/27;
bPlus[al_] := (9 al - 2 - 2 (1 - 3 al)^(3/2))/27;
Do[With[{cor = corv, file = Switch[corv, "E2&E1", "enc-E2E1.m", "p1", "enc-p1.m", "p7", "enc-p7.m"]},
   With[{rn = encF[file]["polydisc"]["radii"], dn = encF[file]["rhoBound"]["den0"]},
    corners[cor] = <|
      "rad" -> Function[{s}, (#[[1]] s^#[[2]]) & /@ rn],
      "baseIsDev" -> True,
      "F" -> Function[{pt, q, r, sig}, Module[{a1, a2, b3, b2, b1, g, al, uu},
         {a1, a2, b3, b2, b1, g} = pt; al = q[[1]] a2/a1^2;
         uu = Switch[cor, "E2&E1", 4 q[[2]] a1/(a2^2 (4 bMinus[al]/al^2)), "p1", q[[1]]^2 q[[2]]/(a1^3 bPlus[al]), "p7", 4 q[[7]]/g^2];
         Table[-RN[baseIdx[[j]], {a1, a2, b3, b2, b1, g}, uu, q], {j, 6}]]],
      "vdom" -> Function[{s, sb, mode}, Table[rpt[sb[[j]], rn[[j, 1]] s^rn[[j, 2]], mode], {j, 6}]],
      "num" -> Function[{pt, q, r, sig, cfac}, Module[{a1, a2, b3, b2, b1, g, al, h, uu, R3, cc},
         {a1, a2, b3, b2, b1, g} = pt; al = q[[1]] a2/a1^2; h = 4 bMinus[al]/al^2;
         uu = Switch[cor, "E2&E1", 4 q[[2]] a1/(a2^2 h), "p1", q[[1]]^2 q[[2]]/(a1^3 bPlus[al]), "p7", 4 q[[7]]/g^2];
         R3 = RN[3, {a1, a2, b3, b2, b1, g}, uu, q];
         cc = cfac Switch[cor, "E2&E1", -q[[1]]/2 - 2 q[[2]], "p1", -3 q[[1]]/2, "p7", -2 q[[7]]];
         Switch[cor,
          "E2&E1", a1^2 a2^2 h - a1^3 (4 q[[2]] sig[[3]] - 4 q[[2]] R3 + 1 + cc),
          "p1", (27/4) a1 q[[1]]^2 q[[2]] sig[[3]] + a1^4 - (9/2) q[[1]] a2 a1^2 + (27/16) q[[1]]^2 a2^2 h - (27/4) a1 q[[1]]^2 q[[2]] R3 - a1 (1 + cc),
          "p7", g^2 - 4 q[[7]] sig[[3]] + 4 q[[7]] R3 - (1 + cc)]]],
      "Eb" -> With[{ef = epolyF[file]}, Function[{s}, dn ef[s]]]|>]], {corv, {"E2&E1", "p1", "p7"}}];

(* ===== quartic-arm corners (c1-quart) ===== *)
With[{pd = encF["enc-E4E5.m"]["polydisc"], dn = encF["enc-E4E5.m"]["denMin"]},
  corners["E4&E5"] = <|
    "rad" -> Function[{s}, (#[[2]] s^#[[3]]) & /@ pd],
    "baseIsDev" -> False,
    "cen" -> Function[{sb}, Join[sb, {1}]],
    "F" -> Function[{pt, q, r, sig}, Module[{u, sigp, B3, B2, B1, k5, al2, Sp, X, Dd0, nu, uu},
       u = Take[pt, 6]; sigp = pt[[7]]; {B3, B2, B1} = u[[{3, 4, 5}]];
       k5 = q[[5]] B3 B1/B2^2; al2 = q[[6]] B2/B1^2; Sp = k5 al2 sigp; X = (3/4) k5 sigp - (1/2) k5 sigp Sp;
       Dd0 = sigp - (1 - Sp) k5 sigp^3/4; nu = 4 B2/(B3^2 Dd0); uu = q[[4]] nu;
       Join[Table[sig[[baseIdx[[j]]]] - RN[baseIdx[[j]], u, uu, q], {j, 6}], {1/(1 - X)}]]],
    "vdom" -> Function[{s, sb, mode}, Join[Table[rpt[sb[[j]], pd[[j, 2]] s^pd[[j, 3]], mode], {j, 6}], {rpt[1, pd[[7, 2]] s^pd[[7, 3]], mode]}]],
    "num" -> Function[{pt, q, r, sig, cfac}, Module[{u, sigp0, B3, B2, B1, k5, al2, Dof, Xof, sigp1, D0, nu0, uu0, R3, cc},
       u = Take[pt, 6]; sigp0 = pt[[7]]; {B3, B2, B1} = u[[{3, 4, 5}]];
       k5 = q[[5]] B3 B1/B2^2; al2 = q[[6]] B2/B1^2;
       Xof[sp_] := (3/4) k5 sp - (1/2) k5 sp (k5 al2 sp); Dof[sp_] := sp - (1 - k5 al2 sp) k5 sp^3/4;
       sigp1 = 1/(1 - Xof[sigp0]);
       nu0 = 4 B2/(B3^2 Dof[sigp0]); uu0 = q[[4]] nu0;
       R3 = RN[3, u, uu0, q];
       cc = cfac (-2 q[[4]] - q[[5]]/2);
       -4 q[[4]] B2 (sig[[3]] - R3) + B3^2 Dof[sigp1] - B2 (1 + cc)]],
    "Eb" -> With[{ef = epolyF["enc-E4E5.m"]}, Function[{s}, dn ef[s]]]|>];
With[{pd = encF["enc-E5E6.m"]["polydisc"], dn = encF["enc-E5E6.m"]["denMin"]},
  corners["E5&E6"] = <|
    "rad" -> Function[{s}, (#[[2]] s^#[[3]]) & /@ pd],
    "baseIsDev" -> False,
    "cen" -> Function[{sb}, Join[sb, {1, -4/27}]],
    "F" -> Function[{pt, q, r, sig}, Module[{u, mu, bh, B3, B2, B1, k5, al2, vB, alp, nu, uu},
       u = Take[pt, 6]; {mu, bh} = pt[[{7, 8}]]; {B3, B2, B1} = u[[{3, 4, 5}]];
       k5 = q[[5]] B3 B1/B2^2; al2 = q[[6]] B2/B1^2; vB = 1 - al2 mu; alp = (k5 - al2 bh/vB)/(vB mu^2);
       nu = B1^2/(B2^3 bh); uu = q[[4]] q[[5]]^2 nu;
       Join[Table[sig[[baseIdx[[j]]]] - RN[baseIdx[[j]], u, uu, q], {j, 6}],
        {(vB^2 - k5 al2 vB + al2^2 bh)/vB^3, vB mu^3 bPlus[alp]}]]],
    "vdom" -> Function[{s, sb, mode}, Join[Table[rpt[sb[[j]], pd[[j, 2]] s^pd[[j, 3]], mode], {j, 6}],
       {rpt[1, pd[[7, 2]] s^pd[[7, 3]], mode], rpt[-4/27, pd[[8, 2]] s^pd[[8, 3]], mode]}]],
    "num" -> Function[{pt, q, r, sig, cfac}, Module[{u, m, b, B3, B2, B1, k5, al2, vB, alp, nu0, uu0, R3, cc, mN, bN},
       u = Take[pt, 6]; {m, b} = pt[[{7, 8}]]; {B3, B2, B1} = u[[{3, 4, 5}]];
       k5 = q[[5]] B3 B1/B2^2; al2 = q[[6]] B2/B1^2;
       nu0 = B1^2/(B2^3 b); uu0 = q[[4]] q[[5]]^2 nu0;
       R3 = RN[3, u, uu0, q];
       Do[vB = 1 - al2 m; alp = (k5 - al2 b/vB)/(vB m^2);
        mN = 1/vB - k5 al2/vB^2 + al2^2 b/vB^3; bN = vB m^3 bPlus[alp]; m = mN; b = bN, {3}];
       cc = cfac (-3 q[[5]]/2 - 2 q[[6]]/3);
       (27/4) q[[4]] q[[5]]^2 B1^2 (sig[[3]] - R3) - (27/4) B2^3 b - B1^2 (1 + cc)]],
    "Eb" -> With[{ef = epolyF["enc-E5E6.m"]}, Function[{s}, dn ef[s]]]|>];

(* ===== the A3 corner p6 (c1-a3) ===== *)
With[{pd = encF["enc-p6.m"]["polydisc"], dn = 1 - (4/3) s0^8},
  With[{rn = Join[pd["baseRadii"], {pd["vRadius"], pd["nuRadius"]}]},
   corners["p6"] = <|
     "rad" -> Function[{s}, (#[[1]] s^#[[2]]) & /@ rn],
     "baseIsDev" -> False,
     "cen" -> Function[{sb}, Join[sb, {3/4, 256/27}]],
     "F" -> Function[{pt, q, r, sig}, Module[{u, vv, nu, B3, B2, B1, al2, al3, Mp, uu, bfv},
        u = Take[pt, 6]; {vv, nu} = pt[[{7, 8}]]; {B3, B2, B1} = u[[{3, 4, 5}]];
        al2 = q[[6]] B2/B1^2; al3 = q[[6]]^2 q[[5]] B3/B1^3; Mp = q[[4]] q[[5]]^2 q[[6]]^3; uu = Mp nu;
        bfv = -(vv^4 - vv^3 + al2 vv^2 - al3 vv);
        Join[Table[sig[[baseIdx[[j]]]] - RN[baseIdx[[j]], u, uu, q], {j, 6}], {3/4 + (al3 - 2 al2 vv)/(4 vv^2), 1/(B1^4 bfv)}]]],
     "vdom" -> Function[{s, sb, mode}, Join[Table[rpt[sb[[j]], rn[[j, 1]] s^rn[[j, 2]], mode], {j, 6}],
        {rpt[3/4, rn[[7, 1]] s^rn[[7, 2]], mode], rpt[256/27, rn[[8, 1]] s^rn[[8, 2]], mode]}]],
     "num" -> Function[{pt, q, r, sig, cfac}, Module[{u, vv, nu, B3, B2, B1, Mp, uu, T3, dv, c6},
        u = Take[pt, 6]; {vv, nu} = pt[[{7, 8}]]; {B3, B2, B1} = u[[{3, 4, 5}]];
        Mp = q[[4]] q[[5]]^2 q[[6]]^3; uu = Mp nu;
        T3 = Mp (sig[[3]] - RN[3, u, uu, q]); dv = vv - 3/4;
        (* numP6 of c1a3-lib.wl with c = cfac (-4 Q6/3): (lambda - lamS (1 + c))/lamS, lamS = -27/256 *)
        c6 = cfac (-4 q[[6]]/3);
        ((T3 - ((27/256) B1^4 - (9/16) q[[6]] B2 B1^2 + (3/4) q[[6]]^2 q[[5]] B3 B1 + B1^4 dv^2 (9/8 + 4 dv + 3 dv^2) + q[[6]] B2 B1^2 dv^2)) -
          (-27/256) (1 + c6))/(-27/256)]],
     "Eb" -> With[{ef = epolyF["enc-p6.m"]}, Function[{s}, dn ef[s]]]|>]];


(* ---------------- the tests ---------------- *)
sigCache = <||>;
sigAt[s_] := Lookup[sigCache, s, sigCache[s] = sigNum[qPath[s]]];
selfMapRatios[cn_, s_, radFac_, n_] := Module[{cd = corners[cn], q = qPath[s], r = rPath[s], sig, sb, rad, mx, pt, img, dev, nC},
   sig = sigAt[s]; sb = sig[[baseIdx]]; rad = radFac cd["rad"][s]; nC = Length[rad];
   mx = ConstantArray[0, nC];
   Do[Module[{mode = If[k <= n/2, "bd", "in"]},
      pt = Which[
        cn === "C-" || cn === "C+", Join[Table[rpt[sb[[j]], rad[[j]], mode], {j, 6}], {rpt[1, rad[[7]], mode], rpt[1, rad[[8]], mode], rpt[1, rad[[9]], mode],
           rpt[If[cn === "C-", 1, -1], rad[[10]], mode]}],
        MemberQ[{"E2&E1", "p1", "p7"}, cn], Table[rpt[sb[[j]], rad[[j]], mode], {j, 6}],
        True, Module[{cen = cd["cen"][sb]}, Table[rpt[cen[[j]], rad[[j]], mode], {j, nC}]]];
      img = cd["F"][pt, q, r, sig];
      dev = If[TrueQ[cd["baseIsDev"]], img, img - cd["cen"][sb]];
      mx = MapThread[Max, {mx, Abs[dev]/rad}]], {k, n}];
   mx];
valueRatio[cn_, s_, cfac_, n_] := Module[{cd = corners[cn], q = qPath[s], r = rPath[s], sig, sb, mx = 0, pt, nm, eb},
   sig = sigAt[s]; sb = sig[[baseIdx]]; eb = N[cd["Eb"][s], prec];
   Do[pt = cd["vdom"][s, sb, If[k <= n/2, "bd", "in"]];
    nm = cd["num"][pt, q, r, sig, cfac];
    mx = Max[mx, Abs[nm]/eb], {k, n}];
   mx];

cornerList = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
section["S  self-maps of the polydiscs (Step 3), random points, s = s0, s0/2, s0/8, 1/1000"];
Do[Module[{res = Table[selfMapRatios[cn, s, 1, nS], {s, sVals}], mxAll},
   mxAll = Max[Flatten[res]];
   Print["  ", StringPadRight[cn, 6], " max |F_j - c_j|/r_j(s) per component (max over s): ", sf /@ (Max /@ Transpose[res]), ";  per s: ", sf /@ (Max /@ res)];
   chk["S " <> cn <> ": every sampled image lies in the polydisc (max ratio " <> sf[mxAll] <> " < 1)", mxAll < 1]], {cn, cornerList}];

section["V  value numerators (Step 4): |num_b| <= den0_b E_b(s) at random points of the Taylor-model domain"];
Do[Module[{res = Table[valueRatio[cn, s, 1, nS], {s, sVals}], mxAll},
   mxAll = Max[res];
   Print["  ", StringPadRight[cn, 6], " max |num|/(den0 E_b(s)) per s: ", sf /@ res];
   chk["V " <> cn <> ": every sampled |num_b| is below den0_b E_b(s) (max ratio " <> sf[mxAll] <> " < 1)", mxAll < 1]], {cn, cornerList}];

section["C  controls"];
Do[Module[{mx = Max[selfMapRatios[cn, s0, 1/4, Max[8, Floor[nS/4]]]]},
   ctrl["C " <> cn <> ": with all radii divided by 4 some sampled image component leaves the polydisc (max ratio " <> sf[mx] <> " > 1)", mx > 1]], {cn, cornerList}];
Do[Module[{mx = Max[Table[valueRatio[cn, s, 0, Max[8, Floor[nS/4]]], {s, {s0/8, 1/1000}}]]},
   ctrl["C " <> cn <> ": with c_b omitted the value bound fails (max ratio " <> sf[mx] <> " > 1)", mx > 1]], {cn, cornerList}];

summaryExit[];
