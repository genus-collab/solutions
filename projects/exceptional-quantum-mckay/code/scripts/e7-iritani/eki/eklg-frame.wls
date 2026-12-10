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
Global`pkgDepth = 1;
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
(* [pkg] line 1 of the archived source, the work/ location block (nonfatal variant), was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] line 2 of the archived source (the location block) was removed by the packer *)
(* eklg-frame.wls : Part K, step K0 for type E_T (T = 6, 7, 8): the C^x-fixed-point data of the minimal resolution Z of C^2/G and the
   integral-structure framings, pairings and Euler pairings (main_D.tex eq:GammaX_chX_general -- lem:framing_isometry), as e6lg-fix.wls +
   e6lg-frame.wls did for E6 (T = 6 is the regression test: it must reproduce data/e6lg-frame.m of the E6 run).
   FIXED LOCUS (C^x acting by scalars, weights (nu, nu) on T_0 C^2): the curve C = E_c of the trivalent node c is pointwise fixed, with normal
   bundle O(-2) of weight 2 nu; on the arm E_{a_1} - E_{a_2} - ... - E_{a_L} leaving c (a_1 adjacent to c) the curve E_{a_j} has tangent weights
   (2j at the end towards c, -2j at the far end), so the isolated fixed points are E_{a_j} & E_{a_{j+1}} with weights (-2j along E_{a_j}, 2(j+1)
   along E_{a_{j+1}}) and the free point of E_{a_L} with (-2L along it, 2L + 2 normal): rules (W1) w1 + w2 = 2 nu, (W2) opposite weights at the
   two fixed points of a curve.  Checks: the equivariant volume is 1/(|G| nu^2); localisation reproduces -C^{-1}; the dual-basis property on C.
   Then, with q = e^{2 pi i nu/z}, h = 2 nu/z: Gamma_X, ch_X, eta_X (Chen-Ruan), Gamma_Z (with the (omega_C, 1_C) entry -(2/z) H_h Gamma(1+h)), ch_Z,
   eta_Z; chi_Z by localisation, chi_X by the class sum (exactly, rational in q); Serre duality on both sides; lem:framing_isometry on both sides
   at three generic (nu, z) to 1e-35; controls.  Arguments: T.  Writes data/e<T>lg-fix.m and data/e<T>lg-frame.m next to this script.
   PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
gdFile = (Global`TCProj <> "/scripts/data/e") <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m";
Print["eklg-frame.wls   ", DateString[], "   type E", TT, ";  group data ", gdFile];
gd = Global`pkgGet[gdFile];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, etaJK, nodeChar, Cart, marks, cyc} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "etaJK", "nodeChar", "Cart", "marks", "cyclotomic"} /. gd;
If[! ListQ[classNames], classNames = Table["c" <> ToString[i], {i, Length[dims]}]];
rk = Length[Cart]; ncl = Length[dims]; nG = Total[dims^2];
Nw = Module[{n = 1}, While[Cyclotomic[n, w] =!= Expand[cyc] && n < 400, n++]; n];
Print["  |G| = ", nG, ", rank ", rk, ", classes ", classNames, ", irreps ", irrNames, ", field Q(zeta_", Nw, ")"];
chk["the group data are consistent: sum of squares of the degrees = |G| = sum of the class sizes, rank + 1 classes, the cyclotomic polynomial identified",
  nG == Total[clSize] && ncl == rk + 1 && Cyclotomic[Nw, w] === Expand[cyc]];
red[e_] := PolynomialRemainder[Expand[e], cyc, w]; conjQ[e_] := red[Expand[e] /. w -> w^(Nw - 1)];
wN = Exp[2 Pi I/Nw]; toC[e_] := Expand[e /. w -> wN];

(* ============================== S0  the fixed locus from the Dynkin diagram ============================== *)
section["S0  the fixed locus: C = E_c (trivalent node) and the isolated points on the arms"];
adjN[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
cN = First[Select[Range[rk], Length[adjN[#]] == 3 &]];
arms = Table[Module[{path = {a}, prev = cN, cur = a, nxt}, While[(nxt = DeleteCases[adjN[cur], prev]) =!= {}, prev = cur; cur = First[nxt]; AppendTo[path, cur]]; path], {a, adjN[cN]}];
Print["  trivalent node c = E", cN, " (character ", irrNames[[nodeChar[[cN]]]], ", mark ", marks[[cN]], ");  arms from c: ", Table["E" <> ToString[#] & /@ a, {a, arms}]];
chk["the Dynkin diagram has one trivalent node, and its arms cover all other nodes once", Length[Flatten[arms]] == rk - 1 && Sort[Append[Flatten[arms], cN]] == Range[rk]];
(* isolated points: {name, curves {first, second (0 = normal)}, weights/nu {along first, along second}} *)
pts = Join @@ Table[Module[{L = Length[a]}, Join[Table[{"E" <> ToString[a[[j]]] <> "&E" <> ToString[a[[j + 1]]], {a[[j]], a[[j + 1]]}, {-2 j, 2 (j + 1)}}, {j, L - 1}],
      {{"p" <> ToString[a[[L]]], {a[[L]], 0}, {-2 L, 2 L + 2}}}]], {a, arms}];
np = Length[pts];
Print["  isolated points: ", Table[p[[1]] -> p[[3]], {p, pts}]];
chk["rank + 1 = (isolated points) + 2 localised classes on C", np + 2 == rk + 1];
chk["(W1) the two weights sum to 2 nu at every isolated point", And @@ (Total[#[[3]]] == 2 & /@ pts)];
w1w2 = Table[nu^2 p[[3, 1]] p[[3, 2]], {p, pts}];
vol = Together[Total[1/w1w2] + 1/(2 nu^2)];
Print["  equivariant volume = ", vol];
chk["the equivariant volume of Z is 1/(|G| nu^2) = int over [C^2/G] of 1", Together[vol - 1/(nG nu^2)] === 0];
ctrl["with the arm weights ±(2j+1) instead of ±2j the volume is wrong", Module[{w2 = Table[nu^2 (p[[3, 1]] - Sign[p[[3, 1]]]) (p[[3, 2]] + 1), {p, pts}]}, Together[Total[1/w2] + 1/(2 nu^2) - 1/(nG nu^2)] =!= 0]];
psiAt = Table[Table[Module[{pos = Position[p[[2]], i]}, If[pos === {}, 0, nu p[[3, 3 - pos[[1, 1]]]]]], {i, rk}], {p, pts}];
psiC = Table[Which[i == cN, {2 nu, -2}, MemberQ[adjN[cN], i], {0, 1}, True, {0, 0}], {i, rk}];
Cinv = Inverse[Cart];
phiAt = Table[-Sum[Cinv[[i, k]] psiAt[[p, i]], {i, rk}], {p, np}, {k, rk}];
phiC = Table[-Sum[Cinv[[i, k]] psiC[[i]], {i, rk}], {k, rk}];
intC[{a0_, a1_}] := a0/(2 nu^2) + a1/(2 nu); prodC[{a0_, a1_}, {b0_, b1_}] := {a0 b0, a0 b1 + a1 b0};
locInt[ap_, aC_] := Total[ap/w1w2] + intC[aC];
form = Table[Simplify[locInt[Table[phiAt[[p, k]] phiAt[[p, l]], {p, np}], prodC[phiC[[k]], phiC[[l]]]]], {k, rk}, {l, rk}];
chk["localisation reproduces the intersection form int_Z phi_k phi_l = -(C^{-1})_{kl} exactly", Simplify[form + Cinv] === ConstantArray[0, {rk, rk}]];
chk["the dual-basis property on C: the omega_C coefficient of phi_k|_C is delta_{k c}", Simplify[phiC[[All, 2]] - UnitVector[rk, cN]] === ConstantArray[0, rk]];
etaZ = DiagonalMatrix[Join[1/w1w2, {0, 0}]]; etaZ[[np + 1, np + 1]] = 1/(2 nu^2); etaZ[[np + 1, np + 2]] = etaZ[[np + 2, np + 1]] = 1/(2 nu);
lamP = Table[Simplify[-phiAt[[p, All]]/nu], {p, np}]; lamC = Simplify[-phiC[[All, 1]]/nu];
chk["lambda_C = 2 omega_c (twice the fundamental weight of the trivalent node)", Cart . lamC === 2 UnitVector[rk, cN]];
Print["  lambda_p (Dynkin labels): ", Table[pts[[p, 1]] -> Cart . lamP[[p]], {p, np}], ";  lambda_C: ", Cart . lamC];
Global`pkgPut[{"pts" -> pts, "weights" -> Table[nu p[[3]], {p, pts}], "w1w2" -> w1w2, "psiAt" -> psiAt, "psiC" -> psiC, "phiAt" -> phiAt, "phiC" -> phiC, "etaZ" -> etaZ,
   "lamP" -> lamP, "lamC" -> lamC, "Cinv" -> Cinv, "cN" -> cN, "arms" -> arms,
   "note" -> "E" <> ToString[TT] <> " resolution fixed-point data, nu symbolic: pts = {name, curves, weights/nu}; C = E_cN pointwise fixed, N_C weight 2 nu; psiAt[[p,i]] = psi_i|_p; phi = -psi C^-1; etaZ in the basis (P_1..P_np, 1_C, omega_C); lamP/lamC in root coordinates (J_p ~ z e^{(h/2)<lambda_p, X>})"},
  dataDir <> "/e" <> ToString[TT] <> "lg-fix.m"];

(* ============================== S1  framings and pairings ============================== *)
section["S1  Gamma_X, ch_X, eta_X, Gamma_Z, ch_Z, eta_Z"];
hh = 2 nu/z; qq = Exp[I Pi hh];
GammaX = DiagonalMatrix[Table[If[c == 1, Gamma[1 + nu/z]^2, Gamma[ages[[c, 1]] + nu/z] Gamma[ages[[c, 2]] + nu/z]/z], {c, ncl}]];
chXw = Table[chi[[r, invClass[[c]]]], {c, ncl}, {r, ncl}];
chX = Map[toC, chXw, {2}];
etaX = etaJK; etaX[[1, 1]] = 1/(nG nu^2);
wOver[e_] := Module[{r = Cancel[e/nu]}, If[IntegerQ[r], r, $Failed]];
GammaZ = DiagonalMatrix[Join[Table[Gamma[1 + p[[3, 1]] nu/z] Gamma[1 + p[[3, 2]] nu/z], {p, pts}], {Gamma[1 + hh], Gamma[1 + hh]}]];
GammaZ[[np + 2, np + 1]] = -(2/z) HarmonicNumber[hh] Gamma[1 + hh];
expAt = Table[wOver[phiAt[[p, k]]], {p, np}, {k, rk}]; expC = Table[wOver[phiC[[k, 1]]], {k, rk}]; degC = phiC[[All, 2]];
chk["the phi_k have integer weights/nu at the points and on C", FreeQ[{expAt, expC}, $Failed]];
chZ = Table[Which[k == rk + 1, If[c == np + 2, 0, 1], c <= np, qq^expAt[[c, k]], c == np + 1, qq^expC[[k]], True, (2 Pi I/z) degC[[k]] qq^expC[[k]]], {c, rk + 1}, {k, rk + 1}];
chk["ch_X: the identity row is the vector of degrees", chXw[[1]] === dims];

(* ============================== S2  Euler pairings ============================== *)
section["S2  chi_Z (localisation) and chi_X (class sum), exactly"];
kAt = Table[If[k == rk + 1, 0, expAt[[p, k]]], {p, np}, {k, rk + 1}]; kC = Table[If[k == rk + 1, {0, 0}, {expC[[k]], degC[[k]]}], {k, rk + 1}];
wts = Table[p[[3]], {p, pts}];
curveTerm[wA_, dA_, wB_, dB_] := q^(wB - wA) ((dB - dA + 1)/(1 - q^-2) + 2 q^-2/(1 - q^-2)^2);
chiZ = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, k]])/((1 - q^-wts[[p, 1]]) (1 - q^-wts[[p, 2]])), {p, np}] + curveTerm[kC[[k, 1]], kC[[k, 2]], kC[[l, 1]], kC[[l, 2]]]], {k, rk + 1}, {l, rk + 1}];
chk["equivariant Serre duality on Z: chi_Z(W, V)(q) = q^2 chi_Z(V, W)(1/q)", And @@ Flatten[Table[Together[chiZ[[l, k]] - q^2 (chiZ[[k, l]] /. q -> 1/q)] === 0, {k, rk + 1}, {l, rk + 1}]]];
serInt[e_, n_] := Module[{s = Series[e /. q -> 1/u, {u, 0, n}]}, And @@ (IntegerQ /@ Table[SeriesCoefficient[s, j], {j, 0, n}])];
chk["every entry of chi_Z expands in q^-1 with integer coefficients (order 12)", And @@ Flatten[Map[serInt[#, 12] &, chiZ, {2}]]];
chiV = chi[[First[First[Position[irrNames, "2"]]]]];
(* common denominator: the product over all classes of q^2 det(1 - g/q) = q^2 - chi_V(g) q + 1 (Galois-stable, hence rational) *)
denC = Table[q^2 - chiV[[c]] q + 1, {c, ncl}];
Dall = red[Expand[Times @@ denC]];
chk["the common denominator prod_g (q^2 - chi_V(g) q + 1) is rational (w-free after reduction)", FreeQ[Dall, w]];
numX[r_, s_] := red[Expand[Sum[clSize[[c]] red[chi[[r, c]] conjQ[chi[[s, c]]]] q^2 red[Expand[Times @@ Delete[denC, c]]], {c, ncl}]]];
chiX = Table[Module[{nm = numX[r, s]}, If[FreeQ[nm, w], Together[nm/(nG Dall)], $Failed]], {r, ncl}, {s, ncl}];
chk["chi_X is rational in q (the roots of unity cancel) and symmetric", FreeQ[chiX, $Failed] && And @@ Flatten[Table[Together[chiX[[r, s]] - chiX[[s, r]]] === 0, {r, ncl}, {s, ncl}]]];
chk["chi_X(1/q) = q^-2 chi_X(q)^T", And @@ Flatten[Table[Together[(chiX[[r, s]] /. q -> 1/q) - q^-2 chiX[[s, r]]] === 0, {r, ncl}, {s, ncl}]]];
symChar = Module[{lst = {ConstantArray[1, ncl], chiV}}, Do[AppendTo[lst, red /@ (chiV lst[[-1]] - lst[[-2]])], {14}]; lst];
multRS[r_, s_, d_] := red[Sum[clSize[[c]] chi[[r, c]] symChar[[d + 1, c]] conjQ[chi[[s, c]]], {c, ncl}]/nG];
chk["the q^-1-expansion of chi_X(rho, sigma) to order 14 is the graded multiplicity of sigma in rho (x) Sym Q", And @@ Flatten[Table[Module[{ser = Series[chiX[[r, s]] /. q -> 1/u, {u, 0, 14}]},
      And @@ Table[Module[{m = multRS[r, s, d]}, IntegerQ[m] && SeriesCoefficient[ser, d] == m], {d, 0, 14}]], {r, ncl}, {s, ncl}]]];

(* ============================== S3  the framing isometries ============================== *)
section["S3  (Gamma ch)(-z)^T eta (Gamma ch)(z) = -4 pi^2/(z^2 q) chi on both sides, three (nu, z), 50 digits"];
prec = 60; ev[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec]; evq[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
isoRes[GZ_, cZ_, eZ_, cZloc_, GX_, cX_, eX_, cXcl_, nu0_, z0_] := Module[{LZ, LX, cnst},
   cnst = N[-4 Pi^2/(z0^2 Exp[2 Pi I nu0/z0]), prec];
   LZ = Transpose[ev[GZ . cZ, nu0, -z0]] . ev[eZ, nu0, z0] . ev[GZ . cZ, nu0, z0]; LX = Transpose[ev[GX . cX, nu0, -z0]] . ev[eX, nu0, z0] . ev[GX . cX, nu0, z0];
   {Max[Abs[LZ - cnst evq[cZloc, nu0, z0]]]/Max[Abs[LZ]], Max[Abs[LX - cnst evq[cXcl, nu0, z0]]]/Max[Abs[LX]]}];
ptsNZ = {{29/100, 1}, {-2/10 + I/20, 1}, {23/100, -3/2 + I/3}};
res = Table[isoRes[GammaZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, p[[1]], p[[2]]], {p, ptsNZ}];
Print["  relative residuals (Z, X) at ", ptsNZ, ": ", Map[sf, res, {2}]];
chk["the framing isometry holds on Z at the three points to 1e-35", Max[res[[All, 1]]] < 10^-35];
chk["the framing isometry holds on X at the three points to 1e-35", Max[res[[All, 2]]] < 10^-35];
ctrl["the harmonic-number entry of Gamma_Z dropped: the Z isometry fails", Module[{GZ = GammaZ}, GZ[[np + 2, np + 1]] = 0; isoRes[GZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, 29/100, 1][[1]] > 10^-10]];
ctrl["the ages of the second twisted sector shifted by 1/20: the X isometry fails", Module[{GX = GammaX}, GX[[3, 3]] = Gamma[ages[[3, 1]] + 1/20 + nu/z] Gamma[ages[[3, 2]] - 1/20 + nu/z]/z; isoRes[GammaZ, chZ, etaZ, chiZ, GX, chX, etaX, chiX, 29/100, 1][[2]] > 10^-10]];

Global`pkgPut[{"GammaX" -> GammaX, "chX" -> chX, "chXw" -> chXw, "etaX" -> etaX, "GammaZ" -> GammaZ, "chZ" -> chZ, "etaZ" -> etaZ, "chiZ" -> chiZ, "chiX" -> chiX,
   "kAt" -> kAt, "kC" -> kC, "wts" -> wts, "classNames" -> classNames, "irrNames" -> irrNames, "ptNames" -> pts[[All, 1]], "cN" -> cN, "Nw" -> Nw,
   "note" -> "E" <> ToString[TT] <> " integral-structure framings (Part K0), symbols nu, z (h = 2 nu/z) and q = Exp[2 Pi I nu/z] in chiZ, chiX. H(X) = (1_0, twisted sectors in the group-data order); K(X) = (O_rho) in the irrNames order; H(Z) = (P_1..P_np, 1_C, omega_C); K(Z) = (O(phi_1..rk), O_Z); chZ omega row carries 2 pi i/z"},
  dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"];
Print["  written ", dataDir, "/e", TT, "lg-fix.m and e", TT, "lg-frame.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
