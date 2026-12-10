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
(* e7k2x-identity.wls : P2, consequence for Part K2 of E7.  Re-verifies the exact identity of PROJECT/work/eki/eklg-k2.wls (section S3)
     B Gamma_X ch_X = A^{-1}_closed Gamma_Z ch_Z M_K,
   reduced (by the reflection formula of the Gamma function) to an identity of matrices of rational functions of v = e^{i pi h/2} over
   Q(zeta_48), with M_K the McKay matrix obtained from the EXACT clusters (data/e7k1x-result.m) instead of the candidate formula.
   All other inputs are read from the project (read only): the Part B rays and insertion lists (e7lg-rays.m: "chosen", "iotaB"), the group data
   (ages, characters), the K0 framing data (e7lg-frame.m: chXw, kAt, kC, wts, Gamma_X, Gamma_Z, ch_Z), and the closed-form Laurent polynomials
   LP, LW, LR of the predicted matrix (e7lg-k2.m), which the identity verifies.  The reductions to rational functions are hand computations:
     B Gamma_X = F BGratOP(v),   A^{-1}_closed Gamma_Z D = F LRrat(v),   ch_Z = D chZrat(v),   F = pi^2/(z Gamma(-h)),  D = diag(1,...,1, pi/z)
   (Gamma(-x) Gamma(1+x) = -pi/sin(pi x), psi(-h) - psi(1+h) = pi cot(pi h)); they are confirmed numerically at three values of h (60 digits).
   PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e7k1x-lib.wl"];
dataDir = spDir <> "/data";
Print["e7k2x-identity.wls   ", DateString[], "   E7 Part K2 identity with the exact-cluster M_K"];
gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"];
{irrNames, ages, cyc} = {"irrNames", "ages", "cyclotomic"} /. gd;
fr = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-frame.m"];
{GammaX, chXw, GammaZ, chZ, kAt, kC, wts, Nw} = {"GammaX", "chXw", "GammaZ", "chZ", "kAt", "kC", "wts", "Nw"} /. fr;
rdat = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-rays.m"]; ib = Association["iotaB" /. rdat];
rays = Table[{r[[1]], r[[2]], ib[r[[1]]]}, {r, "chosen" /. rdat}];
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-k2.m"]; {LPs, LWs, LRs, Aclosed} = {"LP", "LW", "LR", "AinvClosed"} /. k2;
MKx = "MK" /. Global`pkgGet[dataDir <> "/e7k1x-result.m"];
MKc = "MK" /. Global`pkgGet[PROJ <> "/work/eki/data/e7lg-mkformula.m"];
ncl = Length[irrNames]; nsec = ncl - 1; np = Length[wts];
chk["inputs: 8 rays from Part B, the closed form for the same rays, Q(zeta_48), the exact-cluster M_K is 8 x 8 and equals the candidate used by eklg-k2.wls",
  Length[rays] == 8 && ("rays" /. k2) === rays[[All, 1 ;; 2]] && Nw == 48 && Dimensions[MKx] == {8, 8} && Map[Together, MKx - MKc, {2}] === ConstantArray[0, {8, 8}]];
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
iw = red[w^(Nw/4)];
zeta[r_] := w^Mod[Nw r/2, Nw];
sinPl[r_, s_] := (zeta[r] v^s - zeta[-r] v^-s)/(2 iw); sinH[a_] := (v^a - v^-a)/(2 iw); cotH = iw (v^4 + 1)/(v^4 - 1);
fs = ages[[2 ;; ncl, 1]];
BGratOP = Table[Module[{k = r[[1]], m = r[[2]], ibl = r[[3]]}, Join[{v^(2 m)/(2 k sinH[1]^2)},
      Table[-(-1)^m v^(2 m) Sum[t[[2]] zeta[t[[1]] m/k], {t, ibl[[c]]}]/(2 k sinPl[fs[[c]], 1] sinPl[fs[[c]], -1]), {c, nsec}]]], {r, rays}];
LRrat = Table[Join[Table[(LPs[[p, kk]] /. q -> v^2)/(sinH[wts[[p, 1]]] sinH[wts[[p, 2]]]), {p, np}],
     {-(2 (LWs[[kk]] /. q -> v^2) cotH + ((LRs[[kk]] /. q -> v^2) /. Complex[a_, b_] :> a + b iw))/sinH[2], -(LWs[[kk]] /. q -> v^2)/sinH[2]}], {kk, ncl}];
chZrat = Table[Which[kk == ncl, If[c == np + 2, 0, 1], c <= np, v^(2 kAt[[c, kk]]), c == np + 1, v^(2 kC[[kk, 1]]), True, 2 iw kC[[kk, 2]] v^(2 kC[[kk, 1]])], {c, np + 2}, {kk, ncl}];
zeroRat[e_] := Module[{tg = Together[e /. Complex[a_, b_] :> a + b iw]}, red[Numerator[tg]] === 0];
section["the identity as rational functions of v over Q(zeta_48), with the exact-cluster M_K"];
diff = BGratOP . chXw - LRrat . chZrat . (MKx /. q -> v^2);
zs = Table[zeroRat[diff[[i, j]]], {i, ncl}, {j, ncl}];
nEq = Count[Flatten[zs], True];
Print["  entries of BGratOP ch_X = LRrat chZrat M_K verified exactly: ", nEq, " of ", ncl^2, tm[]];
chk["the identity holds EXACTLY in all 64 entries with M_K from the exact clusters", nEq == 64];
ctrl["with the exponent of [R_4] -> O(phi_3) raised by one (q^16 instead of q^15) the identity fails", Module[{M2 = MKx}, M2[[3, 8]] = q M2[[3, 8]];
   ! andAll[Table[zeroRat[e], {e, Flatten[BGratOP . chXw - LRrat . chZrat . (M2 /. q -> v^2)]}]]]];
ctrl["with the columns of 2 and 2' of M_K exchanged (the Galois-conjugate labelling sqrt2 -> -sqrt2) the identity fails", Module[{M2 = MKx[[All, {1, 2, 4, 3, 5, 6, 7, 8}]]},
   ! andAll[Table[zeroRat[e], {e, Flatten[BGratOP . chXw - LRrat . chZrat . (M2 /. q -> v^2)]}]]]];
section["numerical confirmation of the hand reductions (Gamma reflection), 60 digits, three h"];
prec = 60; Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
toCn[e_] := e /. w -> Exp[2 Pi I/Nw];
Brow[{k_, m_, ibl_}, h_, z0_] := Join[{Exp[I Pi h m] Gf[-h, 0]/(k z0)}, Table[h Exp[I Pi (h - 1) m] Sum[toCn[t[[2]]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, ibl[[c]]}]/k, {c, nsec}]];
Dz[z0_] := DiagonalMatrix[Join[ConstantArray[1, np + 1], {Pi/z0}]];
errs = Table[Module[{z0 = 2/h0, lhsOP, rhsOP, lhsZ, rhsZ, fac, chZn, chZr},
     fac = N[Pi^2/(z0 Gamma[-h0]), prec];
     lhsOP = N[Table[Brow[r, h0, z0], {r, rays}], prec] . N[GammaX /. {nu -> 1, z -> z0}, prec];
     rhsOP = fac N[toCn[BGratOP] /. v -> Exp[I Pi h0/2], prec];
     lhsZ = N[Aclosed /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, prec] . N[GammaZ /. {nu -> 1, z -> z0}, prec] . N[Dz[z0], prec];
     rhsZ = fac N[toCn[LRrat] /. v -> Exp[I Pi h0/2], prec];
     chZn = N[chZ /. {nu -> 1, z -> z0}, prec]; chZr = N[Dz[z0] . (toCn[chZrat] /. v -> Exp[I Pi h0/2]), prec];
     {Max[Abs[lhsOP - rhsOP]]/Max[Abs[lhsOP]], Max[Abs[lhsZ - rhsZ]]/Max[Abs[lhsZ]], Max[Abs[chZn - chZr]]/Max[Abs[chZn]]}], {h0, {-1/50 - I, 3/10 + I/5, -7/13 + 2 I/11}}];
Print["  relative residuals {B Gamma_X vs F BGratOP, A^-1 Gamma_Z D vs F LRrat, ch_Z vs D chZrat} at three h: ", Map[ToString[N[#, 3], InputForm] &, errs, {2}]];
chk["the three reductions hold to 1e-40 at three h (B Gamma_X = F BGratOP, A^{-1}_closed Gamma_Z D = F LRrat, ch_Z = D chZrat)", Max[errs] < 10^-40];
ctrl["the Z-side reduction without the factor D (pi/z on the omega_C column) fails numerically", Module[{h0 = 3/10 + I/5, z0},
   z0 = 2/h0; Max[Abs[N[Aclosed /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, prec] . N[GammaZ /. {nu -> 1, z -> z0}, prec] - N[Pi^2/(z0 Gamma[-h0]), prec] N[toCn[LRrat] /. v -> Exp[I Pi h0/2], prec]]] > 10^-5]];
finish[];
