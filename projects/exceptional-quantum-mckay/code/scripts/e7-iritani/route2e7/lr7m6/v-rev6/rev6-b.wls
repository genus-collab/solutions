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
(* rev6-b.wls -- agent v-rev6 (adversarial rigour review of workflow 6, E7 Iritani form), 8 Oct 2026.
   Probes of the inputs that the assembly takes from the data files, made from scratch:
     B1  the group 2O built as 48 unit quaternions: classes, sizes, orders, traces (= chi_V), centraliser orders, self-inverse classes,
         the power map g -> g^5, compared with scripts/data/e7/e7-group-data.m;
     B2  the equivariant restrictions of the line bundles O(phi_k) (lamP, lamC of work/eki/data/e7lg-fix.m, used in ch_Z and in the
         leading terms of J^Z): the GKM conditions along every exceptional curve (degree delta_jk on E_j), the weights at the fixed points,
         the normalisation phi_k|_C = -2 nu (C^-1)_{3k};
     B3  the 56: W(omega_6) has 56 elements and is closed under negation (no alternative orbit, rmk:E7Ilabelling (d)).
   One PASS or FAIL line per check; controls must fail.  Writes nothing. *)

$HistoryLength = 0;
T00 = AbsoluteTime[];
nP = 0; nF = 0; nC = 0; nCd = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctl[l_, d_] := Module[{ok = TrueQ[d]}, nC++; If[ok, nCd++; nP++, nF++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sec[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T00, 0.1], " s]"]);
nt[x__] := Print["      ", x];
Print["rev6-b.wls  ", DateString[], "   Mathematica ", $VersionNumber];
PROJ = Global`pkgVProj;
gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"];
fix = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-fix.m"];
orbF = PROJ <> "/scripts/data/e7/e7-orbits.m";
Print["  sha256: e7-group-data.m ", IntegerString[Global`pkgFileHash[PROJ <> "/scripts/data/e7/e7-group-data.m", "SHA256"], 16, 64],
  ";  e7lg-fix.m ", IntegerString[Global`pkgFileHash[PROJ <> "/work/eki/data/e7lg-fix.m", "SHA256"], 16, 64],
  ";  e7-orbits.m ", IntegerString[Global`pkgFileHash[orbF, "SHA256"], 16, 64]];

(* ======================================================================================================================== *)
sec["B1  the binary octahedral group as unit quaternions"];
(* quaternion a + b i + c j + d k as {a, b, c, d}; 2O = 2T (the 24 Hurwitz units) u (the 24 units (+-e1 +- e2)/sqrt2, e1 != e2 among 1, i, j, k) *)
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qinv[{a_, b_, c_, d_}] := {a, -b, -c, -d};
units8 = Join[IdentityMatrix[4], -IdentityMatrix[4]];
hurw = Tuples[{1/2, -1/2}, 4];
oct = Union[Flatten[Table[si UnitVector[4, i]/Sqrt[2] + sj UnitVector[4, j]/Sqrt[2], {i, 4}, {j, i + 1, 4}, {si, {1, -1}}, {sj, {1, -1}}], 3]];
chk["B1: 24 elements (+-e_a +- e_b)/sqrt2, 16 elements (+-1 +-i +-j +-k)/2, 8 elements +-1, +-i, +-j, +-k", Length[oct] == 24 && Length[hurw] == 16 && Length[units8] == 8];
grp = Union[Join[units8, hurw, oct]];
chk["B1: 48 elements, all of norm 1, closed under multiplication and inverse",
  Length[grp] == 48 && AllTrue[grp, Expand[#.#] == 1 &] && SubsetQ[grp, Union[Flatten[Table[Expand[qmul[x, y]], {x, grp}, {y, grp}], 1]]] && SubsetQ[grp, qinv /@ grp]];
conjClass[g_] := Union[Table[Expand[qmul[qmul[x, g], qinv[x]]], {x, grp}]];
classes = Union[conjClass /@ grp];
tr[g_] := 2 g[[1]];                     (* the trace in SU(2), i.e. chi_V *)
ord[g_] := Module[{x = g, n = 1}, While[x =!= {1, 0, 0, 0}, x = Expand[qmul[x, g]]; n++]; n];
clData = SortBy[Table[{Length[c], ord[First[c]], tr[First[c]]}, {c, classes}], {#[[2]], -#[[3]], #[[1]]} &];
nt["classes (size, order, trace): ", clData];
dataCl = Transpose[{"clSize" /. gd, "orders" /. gd, Map[RootReduce[# /. w -> Exp[2 Pi I/48]] &, ("chi" /. gd)[[3]]]}];
chk["B1: eight classes; (size, order, trace) agree with the group data as multisets (sizes 1,1,6,8,8,6,6,12; orders 1,2,4,3,6,8,8,4; traces 2,-2,0,-1,1,sqrt2,-sqrt2,0)",
  Length[classes] == 8 && Sort[Map[{#[[1]], #[[2]], RootReduce[#[[3]]]} &, clData]] === Sort[Map[{#[[1]], #[[2]], RootReduce[#[[3]]]} &, dataCl]]];
chk["B1: every class is closed under inversion (every rho is self-dual)", AllTrue[classes, Sort[qinv /@ #] === Sort[#] &]];
chk["B1: centraliser orders 48/|class| are the group data's centOrd (as a multiset with the classes' traces)",
  Sort[Table[{48/Length[c], RootReduce[tr[First[c]]]}, {c, classes}]] === Sort[Transpose[{"centOrd" /. gd, RootReduce /@ dataCl[[All, 3]]}]]];
pow5[g_] := Nest[Expand[qmul[#, g]] &, g, 4];
c8 = Select[classes, ord[First[#]] == 8 &];
chk["B1: the power map g -> g^5 exchanges the two classes of order 8 (traces sqrt2, -sqrt2) and fixes every other class",
  Length[c8] == 2 && AllTrue[c8, ! MemberQ[#, pow5[First[#]]] &] && AllTrue[Complement[classes, c8], MemberQ[#, pow5[First[#]]] &]];
chk["B1: ages: for each class the eigenvalues of g are e^{+-2 pi i f1}, f1 the group data's age fraction (trace = 2 cos 2 pi f1)",
  AllTrue[Transpose[{("chi" /. gd)[[3]], ("ages" /. gd)[[All, 1]]}], RootReduce[(#[[1]] /. w -> Exp[2 Pi I/48]) - 2 Cos[2 Pi #[[2]]]] === 0 &]];
ctl["B1: the binary tetrahedral subgroup (the 24 Hurwitz-type units) has a class not closed under inversion (the E6 case is different)",
  Module[{g24 = Union[Join[units8, hurw]], cls}, cls = Union[Table[Union[Table[Expand[qmul[qmul[x, g], qinv[x]]], {x, g24}]], {g, g24}]];
   AnyTrue[cls, Sort[qinv /@ #] =!= Sort[#] &]]];

(* ======================================================================================================================== *)
sec["B2  the equivariant restrictions of O(phi_k): GKM along the exceptional curves, weights, normalisation"];
lamP = "lamP" /. fix; lamC = "lamC" /. fix; pts = "pts" /. fix; cart = "Cart" /. gd; degC = ("phiC" /. fix)[[All, 2]];
(* weight of O(phi_k) at a fixed point = -lam nu; curves: E_j joins its two fixed points; at a point on C the weight is lamC.
   pts = {name, {curves through it (0 = none)}, {tangent weights/nu in that order}}.
   E1: E2&E1 -- p1;  E2: C -- E2&E1;  E4: C -- E4&E5;  E5: E4&E5 -- E5&E6;  E6: E5&E6 -- p6;  E7: C -- p7;  E3 = C. *)
wAt[name_] := If[name === "C", -lamC, -lamP[[First[FirstPosition[pts[[All, 1]], name]]]]];
tanAt[name_, j_] := Module[{p = pts[[First[FirstPosition[pts[[All, 1]], name]]]]}, p[[3, First[FirstPosition[p[[2]], j]]]]];
curveEnds = {{1, "E2&E1", "p1"}, {2, "E2&E1", "C"}, {4, "E4&E5", "C"}, {5, "E4&E5", "E5&E6"}, {6, "E5&E6", "p6"}, {7, "p7", "C"}};
gkm = Table[With[{j = ce[[1]], a = ce[[2]], b = ce[[3]]}, wAt[a] - wAt[b] === tanAt[a, j] UnitVector[7, j]], {ce, curveEnds}];
nt["GKM: weight(L_a) - weight(L_b) = deg_{E_j}(L) x (tangent weight of E_j at a), per curve: ", gkm];
chk["B2: GKM along E1, E2, E4, E5, E6, E7: the restrictions of the seven O(phi_k) differ only in k = j, by the tangent weight (degree delta_jk)", And @@ gkm];
chk["B2: on C = E_3 the degrees are delta_k3 and the weights are -2 nu (C^-1)_{3k} (phi_k = -sum_j [E_j] (C^-1)_{jk}, [E_3]|_C of weight 2 nu)",
  degC === UnitVector[7, 3] && lamC === 2 Inverse[cart][[3]]];
chk["B2: at every isolated fixed point the two tangent weights add up to 2 (dx ^ dy has weight -2 nu), and along every curve between two isolated points they are opposite",
  AllTrue[pts, Total[#[[3]]] == 2 &] && tanAt["E2&E1", 1] == -tanAt["p1", 1] && tanAt["E4&E5", 5] == -tanAt["E5&E6", 5] && tanAt["E5&E6", 6] == -tanAt["p6", 6]];
chk["B2: along the curves meeting C the tangent weight at the isolated end is -2 (the normal weight of C is +2)",
  tanAt["E2&E1", 2] == -2 && tanAt["E4&E5", 4] == -2 && tanAt["p7", 7] == -2];
ctl["B2: lamP with the rows of E4&E5 and E5&E6 exchanged violates GKM",
  Module[{lp2 = lamP[[{1, 2, 4, 3, 5, 6}]], w2},
   w2[name_] := If[name === "C", -lamC, -lp2[[First[FirstPosition[pts[[All, 1]], name]]]]];
   ! And @@ Table[With[{j = ce[[1]], a = ce[[2]], b = ce[[3]]}, w2[a] - w2[b] === tanAt[a, j] UnitVector[7, j]], {ce, curveEnds}]]];

(* ======================================================================================================================== *)
sec["B3  the 56 weights W(omega_6)"];
orbs = "orbits" /. Global`pkgGet[orbF];
o56 = orbs[[6]];
chk["B3: the orbit of omega_6 has 56 elements, closed under negation (-1 in W(E7)), and it is the only orbit of size 56",
  Length[o56] == 56 && Sort[o56] === Sort[-o56] && Count[Length /@ orbs, 56] == 1];
ctl["B3: the negation test refutes closure for the 56 with one weight doubled (the test is not vacuous)",
  Module[{m = ReplacePart[o56, 1 -> 2 o56[[1]]]}, VectorQ[Flatten[m], IntegerQ[#] || Head[#] === Rational &] && Sort[m] =!= Sort[-m]]];
ctl["B3: the false claim 'the orbit of omega_1 has 56 elements' is refuted by the size test (it has 126)", Length[orbs[[1]]] == 126];

Print[""]; Print["=== SUMMARY   [", Round[AbsoluteTime[] - T00, 0.1], " s]"];
Print["  checks: ", nP, " passed (controls included), ", nF, " failed;  controls: ", nCd, " of ", nC, " detected"];
If[nF == 0 && nCd == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
