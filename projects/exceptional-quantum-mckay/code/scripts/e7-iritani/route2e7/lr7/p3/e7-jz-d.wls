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
(* e7-jz-d.wls -- agent p3 (E7 large radius, workflow 1), 6 Oct 2026.  NUMERICAL CONFIRMATION (not an input of any proof):
   the normalisation of J^Z against the columns of A^{-1}_pred, and a preview of A^{-1} = A^{-1}_pred, at h1 = -1/50 - i.
   The eight ray periods Pi_k(t) of the Stanage thimble run (work/route2e7/thim7/data/thim7-cluster.m, "Pi": rays {k, m} -> t -> value,
   t = 1/4, ..., 3, h1 = -1/50 - i) are compared with  sum_e (A^{-1}_pred)_{ke}(h1) J^Z_e(X(t)),  where A^{-1}_pred is the closed form of
   work/eki/data/e7lg-k2.m and J^Z_e(X(t)) = J_e (1 + delta_e) (points, 1_C), J_omega (1 + delta_C) + J_1C delta'_C (omega_C), with the
   leading terms J_e of e7-jz-a and the path series delta_e(t) = sum_{n <= nTop} c_{e,n} e^{-n t} of the one-variable recursion (e7-jz-c C1).
   Pre-registered (before the first run): for t in {1/2, 3/4, 1, 5/4, 3/2, 2, 3} and all eight rays the relative deviation is <= 1e-25;
   controls that must FAIL that test: (c1) the columns E2&E1 and E4&E5 exchanged (same weights, same Gamma factor); (c2) J_omega with +x_3;
   (c3) the leading terms only (no instanton corrections), at t = 3; (c4) the point columns without the factor z.
   Arguments: [nTop] (default 260), [prec] (default 150).  PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
PROJ = Global`pkgVProj;
args = Rest[$ScriptCommandLine]; nTop = If[Length[args] >= 1, ToExpression[args[[1]]], 260]; prec = If[Length[args] >= 2, ToExpression[args[[2]]], 150];
Print["e7-jz-d.wls   ", DateString[], "   nTop = ", nTop, ", precision ", prec];
gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-k2.m"];
th = Global`pkgGet[PROJ <> "/work/route2e7/thim7/data/thim7-cluster.m"];
dA = Global`pkgGet[FileNameJoin[{myDir, "data", "e7-jz-a.m"}]];
rk = 7; nG = 48; dd = {1, 1, 1, 2, 3, 4, 5}; Cinv = Inverse[Cart];
posR = dA["posRoots"]; Dyn = dA["Dynkin"]; JleadPath = dA["JleadPath"];
h1 = -1/50 - I;
rays = "rays" /. k2; AC = "AinvClosed" /. k2;
PiD = th["Pi"];
chk["the thim7 cluster data hold the eight rays of e7lg-k2.m (same {k, m} keys)", Sort[Keys[PiD]] === Sort[rays]];
tList = {1/4, 1/2, 3/4, 1, 5/4, 3/2, 2, 3};
chk["every ray has a period at every t in {1/4, ..., 3}", AllTrue[rays, Function[r, AllTrue[tList, KeyExistsQ[PiD[r], #] &]]]];

(* the path series at h1 *)
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
Kd0 = Sum[dd[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
GmL = Gm /@ posR; gdl = (# . dd) & /@ posR; gml = (# . marks) & /@ posR;
hv = SetPrecision[h1, prec];
Kdm = Table[Sum[If[Mod[m, gdl[[i]]] == 0, 2 gdl[[i]] SetPrecision[Exp[2 Pi I (m/gdl[[i]]) gml[[i]]/48], prec] GmL[[i]], 0], {i, 63}], {m, nTop}];
M0 = N[(hv/2) (KroneckerProduct[Kd0, IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[Kd0]]), prec];
P = Table[0, {nTop}]; P0 = IdentityMatrix[8];
Do[Module[{rhs = (hv/2) (Kdm[[n]] . P0 + Sum[Kdm[[m]] . P[[n - m]], {m, 1, n - 1}])}, P[[n]] = Partition[LinearSolve[-n IdentityMatrix[64] - M0, Flatten[rhs]], 8]], {n, nTop}];
colVec = Join[Table[Prepend[Dyn[[e]], 1], {e, 7}]]; omVec = Prepend[-Cart[[3]], 0];
cs = Table[Join[Table[P[[n]][[1]] . colVec[[e]], {e, 7}], {P[[n]][[1]] . omVec}], {n, nTop}];   (* columns 1..7: delta's; 8: delta'_C *)
Print["  path series computed to n = ", nTop, tm[], ";  |c_{e,n}|^{1/n} at n = nTop: ", NumberForm[N[Max[Abs[cs[[nTop]]]]^(1/nTop)], 4]];
deltas[t_] := Table[Sum[cs[[n, e]] Exp[-n t], {n, nTop}], {e, 8}];
tailEst[t_] := Max[Abs[cs[[nTop]]]] Exp[-nTop t];
JL[t_] := N[JleadPath /. {hh -> hv, tt -> t}, prec];
JZof[t_, opt_] := Module[{jl = JL[t], dl = deltas[t], jz},
   If[opt === "zfree", jl = ReplacePart[jl, Table[e -> jl[[e]]/(2/hv), {e, 6}]]];
   If[opt === "omegaPlus", jl = ReplacePart[jl, 8 -> -jl[[8]]]];
   jz = Join[Table[jl[[e]] (1 + dl[[e]]), {e, 7}], {jl[[8]] (1 + dl[[7]]) + jl[[7]] dl[[8]]}];
   If[opt === "leading", jz = jl];
   If[opt === "swap13", jz = jz[[{3, 2, 1, 4, 5, 6, 7, 8}]]];
   jz];
Ainv = N[AC /. {hh -> hv, zz -> 2/hv, q -> Exp[I Pi hv]}, prec];
devOf[opt_, t_] := Max[Table[Module[{pi = SetPrecision[PiD[rays[[k]]][t], prec], pred = Ainv[[k]] . JZof[t, opt]}, Abs[pi - pred]/Abs[pi]], {k, 8}]];

section["the comparison Pi_k(t) = sum_e (A^{-1}_pred)_{ke} J^Z_e(X(t)) at h1 = -1/50 - i"];
res = Table[{t, devOf["full", t], devOf["leading", t], tailEst[t]}, {t, tList}];
Do[Print["  t = ", r[[1]], ":  max over the 8 rays of |Pi - A^{-1}_pred J^Z|/|Pi| = ", e2[r[[2]]], ";  with the leading terms J_e only: ", e2[r[[3]]],
   ";  series tail estimate |c_nTop| e^{-nTop t} = ", e2[r[[4]]]], {r, res}];
Print["  sizes at t = 3: |Pi_k| = ", e2 /@ Table[PiD[r][3], {r, rays}], ";  max |(A^{-1}_pred)_{ke} J^Z_e| = ", e2[Max[Abs[Flatten[Table[Ainv[[k]] JZof[3, "full"], {k, 8}]]]]]];
chk["NUMERICAL: for t in {1/2, 3/4, 1, 5/4, 3/2, 2, 3} and all eight rays, Pi_k(t) = sum_e (A^{-1}_pred)_{ke} J^Z_e(X(t)) to 1e-25 relative (J^Z with the instanton series)",
  AllTrue[Select[res, #[[1]] >= 1/2 &], #[[2]] <= 10^-25 &]];
Print["  (t = 1/4: deviation ", e2[res[[1, 2]]], ", tail estimate ", e2[res[[1, 4]]], "; informative only, the series converges slowly there)"];
ctrl["(c3) the leading terms alone fail the 1e-25 test at t = 3 (the instanton corrections are needed)", devOf["leading", 3] > 10^-25];
ctrl["(c1) with the columns E2&E1 and E4&E5 of J^Z exchanged the test fails at t = 3", devOf["swap13", 3] > 10^-25];
ctrl["(c2) with J_omega = +x_3 kappa_C (opposite sign) the test fails at t = 3", devOf["omegaPlus", 3] > 10^-25];
ctrl["(c4) with the point columns without the factor z the test fails at t = 3", devOf["zfree", 3] > 10^-25];
Print["  control deviations at t = 3: leading only ", e2[devOf["leading", 3]], ", swap ", e2[devOf["swap13", 3]], ", omega sign ", e2[devOf["omegaPlus", 3]], ", no z ", e2[devOf["zfree", 3]]];
Global`pkgPut[<|"h" -> h1, "res" -> res, "nTop" -> nTop, "prec" -> prec|>, FileNameJoin[{myDir, "data", "e7-jz-d.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
