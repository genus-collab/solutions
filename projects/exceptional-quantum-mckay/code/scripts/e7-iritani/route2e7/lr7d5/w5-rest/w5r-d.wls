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
(* w5r-d.wls -- agent w5-rest (workflow 5): NUMERICAL SANITY OF THE REST RATES (NOT part of any proof).
   At t = 8, 12, 16, 20 and levels L across all regions (and the band), two phases of lambda_C, the upper-sheet fibre point over
   lambda_C = e^{(L - 102) t + i phi} is computed from the exact Levi form (LR7/a1) at 120 digits; the TRUE per-root densities nu = dlog mu/d ell of the
   three arms and nu_3 = dlog w3/d ell are computed by implicit differentiation of the base system, the node equation and the arm polynomials
   (independently of every chart formula).  Tests (scaled deviations D(t) := deviation x e^{r t} must stay bounded and must not grow from t = 16 to 20):
     R1  every arm A at every level with r_A(L) >= 1/4: max_i |nu_i - s_i| against min(r_A(L), L - 102) (s_i the tropical slopes; a root of slope 1 tracks w3, so its
         deviation contains nu_3 - 1, the base rate L - 102: the per-arm bound of the lemma is K (e^{-r_A t} + e^{-(L - 102) t}));
     R2  the base: |nu_3 - 1| against L - 102 (L <= 110: at 120 digits the deviation e^{-(L - 102) 20} is resolved up to L = 110);
     R3  the corner-arm invariant roots: e1 on B_E2&E1 (105 - L), f2 and f1 on B_E4&E5 (110 - L, 114 - L), f1 on B_E5&E6 (122 - L);
     R4  the assembled rest: for every region p and all 63 positive roots gamma, eps = (rest density) - s_p(gamma) against
         K(gamma) sum_{A != arm(p)} e^{-r_A(L) t}, K(gamma) = |gamma_3|/12 + sum |c_i(gamma)|;
     R5  the connector on S_0 in B_C (label 3): the rest <pi(gamma), dX'> has slope 0 and decays at rate min(103 - L, L - 101.5) at L = S_0.
   Controls: the rates increased by 1/2 fail the no-growth test (R1, R2). *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w5r-lib.wl"];
Print["w5r-d.wls   ", DateString[], "   (numerical sanity of the rest rates; NOT a proof)"];
prec = 120;
gd = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"]; cartE7 = "Cart" /. gd; marks = "marks" /. gd; fw = Inverse[cartE7]; posRoots = "posRoots" /. gd;
orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
levF = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"]; RR = Expand[levF["R"] /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS}; eqIdx = {1, 2, 4, 5, 6, 7}; xs = {x1, x2, x3, x4, x5, x6};
sig = Table[Total[(Times @@ (Array[Qv, 7]^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
RX = RR /. Thread[baseSyms -> xs];                     (* the base symbols replaced BEFORE any numerics *)
JX = Table[D[RX[[i]], xs[[j]]], {i, 7}, {j, 6}]; JW = D[RX, W3];

rBase[L_] := L - 102;
r21[L_] := Piecewise[{{103 - L, L <= 103}, {Min[(L - 103)/2, (105 - L)/2], L <= 105}}, (L - 105)/3];
r456[L_] := Piecewise[{{104 - L, L <= 104}, {Min[(L - 104)/2, (110 - L)/2], L <= 110}, {Min[(L - 110)/3, (122 - L)/3], L <= 122}}, (L - 122)/4];
r7[L_] := Piecewise[{{107 - L, L <= 107}}, (L - 107)/2];
rateFn = <|"base" -> rBase, "cubic" -> r21, "quartic" -> r456, "quadratic" -> r7|>;
slopesOf["cubic", L_] := Which[L < 103, {0, 0, 1}, L < 105, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
slopesOf["quartic", L_] := Which[L < 104, {0, 0, 0, 1}, L < 110, {0, 0, 1/2, 1/2}, L < 122, {0, 1/3, 1/3, 1/3}, True, {1/4, 1/4, 1/4, 1/4}];
slopesOf["quadratic", L_] := If[L < 107, {0, 1}, {1/2, 1/2}];

(* run 1 (logs/w5r-d-run1-timelimit.log): a machine-precision start with Newton refinement produced underflows (General::munfl), low-precision
   coefficients (NSolve::precw), an infinite Jacobian entry at some points, and exceeded the 540 s limit.  Now: the plain fixed-point iteration of
   d3asm-b (base map and node equation) at prec + 20 digits, which converges at every sampled point; NSolve at prec - 20 digits. *)
setT[t_] := Module[{},
   tt = t; Qn = Table[N[Exp[2 Pi I marks[[k]]/48 - {1, 1, 1, 2, 3, 4, 5}[[k]] t], prec + 20], {k, 7}];
   sigN = N[sig /. Qv[k_] :> Qn[[k]], prec + 20];
   RF = Function @@ {Append[xs, ww], N[RX /. Qv[k_] :> Qn[[k]] /. W3 -> ww, prec + 20]};
   JF = Function @@ {Append[xs, ww], N[JX /. Qv[k_] :> Qn[[k]] /. W3 -> ww, prec + 20]};
   WF = Function @@ {Append[xs, ww], N[JW /. Qv[k_] :> Qn[[k]] /. W3 -> ww, prec + 20]}];
fibre[lC_] := Module[{u = ConstantArray[N[1, prec + 20], 6], w3 = -lC, un, w3n, it = 0, err = 1},
   While[err > 10^-(prec - 5) && it < 400,
    un = sigN[[eqIdx]] - (RF @@ Append[u, w3])[[eqIdx]];
    w3n = sigN[[3]] - lC - (RF @@ Append[un, w3])[[3]];
    err = Max[Abs[un - u], Abs[w3n - w3]/Max[1, Abs[w3]]]; u = un; w3 = w3n; it++];
   {u, w3, err}];
(* densities: d/d ell with d lambda_C/d ell = lambda_C *)
rootsP[cf_] := Module[{c = SetPrecision[cf, prec - 20]}, SortBy[mu /. NSolve[c . (mu^Range[Length[c] - 1, 0, -1]) == 0, mu, WorkingPrecision -> prec - 20], -Abs[#] &]];
densities[lC_] := Module[{fb = fibre[lC], u, w3, A, bw, ap, dldw, w3p, up, a1, a2, b3, b2, b1, g, Q = Qn, eR, fR, gR, nuE, nuF, nuG},
   {u, w3} = fb[[1 ;; 2]];
   A = JF @@ Append[u, w3]; bw = WF @@ Append[u, w3];
   ap = LinearSolve[IdentityMatrix[6] + A[[eqIdx]], -bw[[eqIdx]]];        (* du/dw3 *)
   dldw = -1 - A[[3]] . ap - bw[[3]];                                       (* d lambda_C/dw3 *)
   w3p = lC/dldw; up = ap w3p;                                              (* dw3/d ell, du/d ell *)
   {a1, a2, b3, b2, b1, g} = u;
   eR = rootsP[{1, -a1, Q[[1]] a2, -Q[[1]]^2 Q[[2]] w3}];
   fR = rootsP[{1, -b1, Q[[6]] b2, -Q[[6]]^2 Q[[5]] b3, Q[[6]]^3 Q[[5]]^2 Q[[4]] w3}];
   gR = rootsP[{1, -g, Q[[7]] w3}];
   nuE = Map[Function[m, -(-m^2 up[[1]] + Q[[1]] m up[[2]] - Q[[1]]^2 Q[[2]] w3p)/((3 m^2 - 2 a1 m + Q[[1]] a2) m)], eR];
   nuF = Map[Function[m, -(-m^3 up[[5]] + Q[[6]] m^2 up[[4]] - Q[[6]]^2 Q[[5]] m up[[3]] + Q[[6]]^3 Q[[5]]^2 Q[[4]] w3p)/((4 m^3 - 3 b1 m^2 + 2 Q[[6]] b2 m - Q[[6]]^2 Q[[5]] b3) m)], fR];
   nuG = Map[Function[m, -(-m up[[6]] + Q[[7]] w3p)/((2 m - g) m)], gR];
   <|"err" -> fb[[3]], "nu3" -> w3p/w3, "cubic" -> nuE, "quartic" -> nuF, "quadratic" -> nuG, "roots" -> {eR, fR, gR}, "w3" -> w3|>];

levels = {102 + 3/10, 102 + 9/20, 102 + 9/10, 103 + 2/5, 103 + 3/5, 104, 104 + 3/10, 104 + 3/5, 104 + 9/10, 105 + 3/10, 105 + 1/2, 106 + 1/5, 106 + 3/5,
   107 + 1/2, 108 + 1/2, 109 + 1/2, 110, 111, 112 + 1/2, 113, 114, 115, 116, 117, 120, 124};
phis = {2/5, 21/10};
tList = {8, 12, 16, 20};
If[Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "timing", tList = {8}; levels = {103 + 2/5, 110, 124}; Print["  TIMING PROBE ONLY (no valid checks)"]];
data = <||>;
section["fibre points"];
Do[setT[t0];
  Module[{t1 = AbsoluteTime[]},
   Do[Module[{lC = N[Exp[(L - 102) t0 + I ph], prec + 20]}, data[{t0, L, ph}] = densities[lC]], {L, levels}, {ph, phis}];
   Print["  t = ", t0, ": ", Length[levels] Length[phis], " fibre points in ", Round[AbsoluteTime[] - t1, 0.1], " s, max iteration error ",
    ScientificForm[N[Max[Table[data[{t0, L, ph}]["err"], {L, levels}, {ph, phis}]], 3]]]],
  {t0, tList}];
chk["(sanity) every fibre iteration converged (error < 1e-110)", Max[Values[data][[All, "err"]]] < 10^-110];
chk["(sanity) the root densities of each arm sum to its tropical total (sum_i nu_i = nu_3: the product of the roots of an arm is a Q-monomial times w3), to 1e-90",
  AllTrue[Values[data], Abs[Total[#["cubic"]] - #["nu3"]] < 10^-90 && Abs[Total[#["quartic"]] - #["nu3"]] < 10^-90 && Abs[Total[#["quadratic"]] - #["nu3"]] < 10^-90 &]];

(* scaled deviations and the growth test *)
growthOK[ds_] := Module[{d16 = ds[[3]], d20 = ds[[4]]}, Max[ds] <= 30 && d20 <= 3 d16];
section["R1  the arms against min(r_A(L), L - 102) (scaled deviation max_i |nu_i - s_i| e^{min(r_A, r_base) t})"];
(* timing probe (logs/w5r-d-timing.log): against r_A(L) alone the quadratic arm at L = 103.4 had D = 4.4e7: its small root g2 = Q7 w3/g1 has slope 1 and
   deviation (nu_3 - 1) - nu(g1), i.e. the BASE rate L - 102 (here 1.4 < r_7 = 3.6).  The lemma always carries the base term; the test now uses
   min(r_A, r_base), as the per-root density bounds of the REPORT state. *)
r1rows = {};
Do[Do[Module[{r = Min[rateFn[arm][L], L - 102], ds, dsC},
     If[rateFn[arm][L] >= 1/4,
      ds = Table[Max[Abs[data[{t0, L, ph}][arm] - slopesOf[arm, L]]] Exp[r t0], {t0, tList}];
      dsC = Table[Max[Abs[data[{t0, L, ph}][arm] - slopesOf[arm, L]]] Exp[(r + 1/2) t0], {t0, tList}];
      AppendTo[r1rows, {arm, L, ph, N[r, 4], N[ds, 3], growthOK[ds], growthOK[dsC]}]]], {L, levels}, {ph, phis}], {arm, {"cubic", "quartic", "quadratic"}}];
Do[If[row[[3]] == phis[[1]], Print["  ", StringPadRight[row[[1]], 9], " L = ", N[row[[2]], 6], "  r = ", row[[4]], "  D(t = 8, 12, 16, 20) = ", row[[5]]]], {row, r1rows}];
chk["R1 (sanity): for every arm and every sampled level with r_A(L) >= 1/4 (" <> ToString[Length[r1rows]] <> " cases), the scaled deviation is bounded (<= 30) and does not grow from t = 16 to t = 20 (factor <= 3)",
  AllTrue[r1rows, #[[6]] &]];
ctrl["R1: the rates increased by 1/2 fail the test (scaled deviations grow) in at least half of the cases", Count[r1rows, r_ /; ! r[[7]]] >= Length[r1rows]/2];
Print["  sharpness: D(20)/D(16) in [", N[Min[(#[[5, 4]]/#[[5, 3]]) & /@ r1rows], 3], ", ", N[Max[(#[[5, 4]]/#[[5, 3]]) & /@ r1rows], 3], "] (about 1 where the rate is attained)"];

section["R2  the base: |nu_3 - 1| e^{(L - 102) t} (L <= 110)"];
r2rows = Flatten[Table[Module[{ds = Table[Abs[data[{t0, L, ph}]["nu3"] - 1] Exp[(L - 102) t0], {t0, tList}], dsC = Table[Abs[data[{t0, L, ph}]["nu3"] - 1] Exp[(L - 102 + 1/2) t0], {t0, tList}]},
     {L, ph, N[ds, 3], growthOK[ds], growthOK[dsC]}], {L, Select[levels, # <= 110 &]}, {ph, phis}], 1];
Print["  D at the first phase: ", Select[r2rows, #[[2]] == phis[[1]] &][[All, {1, 3}]] // N];
chk["R2 (sanity): |nu_3 - 1| <= 30 e^{-(L - 102) t} and the scaled deviation does not grow (N2 (c): Kw = 1.33537)", AllTrue[r2rows, #[[4]] &] && Max[r2rows[[All, 3]]] <= 1.33537];
ctrl["R2: the base rate increased by 1/2 fails", Count[r2rows, r_ /; ! r[[5]]] >= Length[r2rows]/2];

section["R3  the corner-arm invariant roots (the extra terms of B_E2&E1, B_E4&E5, B_E5&E6)"];
r3spec = {{"e1 on B_E2&E1", "cubic", 1, 0, Function[L, 105 - L], {102 + 3/10, 102 + 9/20, 102 + 9/10, 103 + 2/5, 103 + 3/5}},
   {"f2 on B_E4&E5", "quartic", 2, 0, Function[L, 110 - L], {103 + 2/5, 103 + 3/5, 104, 104 + 3/10, 104 + 3/5}},
   {"f1 on B_E4&E5", "quartic", 1, 0, Function[L, 114 - L], {103 + 2/5, 103 + 3/5, 104, 104 + 3/10, 104 + 3/5}},
   {"f1 on B_E5&E6", "quartic", 1, 0, Function[L, 122 - L], {111, 112 + 1/2, 113}}};
(* f1 on B_E5&E6 only at L >= 111: below, e^{-(122 - L) 20} < 1e-110 is not resolved at 120 digits *)
r3rows = Flatten[Table[Module[{sp = spec, ds},
     ds = Table[Abs[data[{t0, L, ph}][sp[[2]]][[sp[[3]]]] - sp[[4]]] Exp[sp[[5]][L] t0], {t0, tList}];
     {sp[[1]], L, ph, N[ds, 3], growthOK[ds]}], {spec, r3spec}, {L, spec[[6]]}, {ph, phis}], 2];
Do[If[row[[3]] == phis[[1]], Print["  ", row[[1]], "  L = ", N[row[[2]], 6], "  D = ", row[[4]]]], {row, r3rows}];
chk["R3 (sanity): the corner-arm invariant roots deviate at the stated extra rates (bounded, no growth)", AllTrue[r3rows, #[[5]] &]];

section["R4  the assembled rest eps for every region and all 63 positive roots"];
pr[g_, b_] := g . cartE7 . b; al[k_] := UnitVector[7, k];
coefC[g_] := Module[{a = pr[g, (2 al[1] + al[2])/3], b = pr[g, (al[1] + 2 al[2])/3]}, {a, b - a, -b}];
coefQ[g_] := Module[{a = pr[g, (3 al[6] + 2 al[5] + al[4])/4], b = pr[g, (al[6] + 2 al[5] + al[4])/2], c = pr[g, (al[6] + 2 al[5] + 3 al[4])/4]}, {a, b - a, c - b, -c}];
coefG[g_] := {pr[g, al[7]]/2, -pr[g, al[7]]/2};
coefArm[arm_, g_] := Switch[arm, "cubic", coefC[g], "quartic", coefQ[g], "quadratic", coefG[g]];
regs = <|"E2&E1" -> {"cubic", {2, 3}, {102 + 3/10, 102 + 9/20, 102 + 9/10, 103 + 2/5, 103 + 3/5}}, "E4&E5" -> {"quartic", {3, 4}, {103 + 2/5, 103 + 3/5, 104, 104 + 3/10, 104 + 3/5}},
   "p1" -> {"cubic", {1, 2, 3}, {104 + 3/10, 104 + 3/5, 105 + 3/10, 105 + 1/2, 106 + 1/5, 106 + 3/5}}, "p7" -> {"quadratic", {1, 2}, {105 + 3/10, 105 + 1/2, 106 + 1/5, 107 + 1/2, 108 + 1/2, 109 + 1/2}},
   "E5&E6" -> {"quartic", {2, 3, 4}, {107 + 1/2, 108 + 1/2, 109 + 1/2, 110, 111, 112 + 1/2, 113}}, "band" -> {None, {}, {113, 114, 115, 116}}, "p6" -> {"quartic", {1, 2, 3, 4}, {116, 117, 120, 124}}|>;
others = <|"E2&E1" -> {"base", "quartic", "quadratic"}, "E4&E5" -> {"base", "cubic", "quadratic"}, "p1" -> {"base", "quartic", "quadratic"},
   "p7" -> {"base", "cubic", "quartic"}, "E5&E6" -> {"base", "cubic", "quadratic"}, "band" -> {"base", "cubic", "quartic", "quadratic"}, "p6" -> {"base", "cubic", "quadratic"}|>;
restDens[g_, p_, dd_, useSlopes_, L_] := Module[{armP = regs[p][[1]], I0 = regs[p][[2]], nu3 = If[useSlopes, 1, dd["nu3"]], val, nuOf},
   nuOf[a_] := If[useSlopes, slopesOf[a, L], dd[a]];
   val = (g[[3]]/12) nu3 + Total[Table[coefArm[a, g] . nuOf[a], {a, DeleteCases[{"cubic", "quartic", "quadratic"}, armP]}]];
   If[armP =!= None, Module[{c = coefArm[armP, g], nv = nuOf[armP], cbar, out},
      cbar = Mean[c[[I0]]]; out = Complement[Range[Length[c]], I0];
      val = val + Total[c[[out]] nv[[out]]] + cbar Total[nv[[I0]]]]];
   val];
Kg[g_] := Abs[g[[3]]]/12 + Total[Abs[coefC[g]]] + Total[Abs[coefQ[g]]] + Total[Abs[coefG[g]]];
r4rows = {};
Do[Do[Module[{ds = Table[Max[Table[Abs[restDens[g, p, data[{t0, L, ph}], False, L] - restDens[g, p, Null, True, L]]/(Kg[g] Total[Exp[-rateFn[#][L] t0] & /@ others[p]]), {g, posRoots}]], {t0, tList}]},
     AppendTo[r4rows, {p, L, ph, N[ds, 3], growthOK[ds]}]], {L, regs[p][[3]]}, {ph, phis}], {p, Keys[regs]}];
Do[If[row[[3]] == phis[[1]], Print["  ", StringPadRight[row[[1]], 6], " L = ", N[row[[2]], 6], "  max_gamma |eps|/(K(gamma) sum e^{-r_A t}) at t = 8, 12, 16, 20: ", row[[4]]]], {row, r4rows}];
chk["R4 (sanity): for every region (maximal intervals, band included) and all 63 positive roots: |eps| <= 30 K(gamma) sum_{A != arm(p)} e^{-r_A(L) t}, without growth in t (" <> ToString[Length[r4rows]] <> " cases)",
  AllTrue[r4rows, #[[5]] &]];

section["R5  the connector on S_0 in B_C: the rest <pi(gamma), dX'> (pi = projection orthogonal to alpha_3)"];
r5rows = Flatten[Table[Module[{gp = g - (pr[g, al[3]]/2) al[3], rr = Min[103 - L, L - 102 + 1/2], ds},
      ds = Table[Abs[(gp[[3]]/12) data[{t0, L, ph}]["nu3"] + coefC[gp] . data[{t0, L, ph}]["cubic"] + coefQ[gp] . data[{t0, L, ph}]["quartic"] + coefG[gp] . data[{t0, L, ph}]["quadratic"]] Exp[rr t0]/Kg[g], {t0, tList}];
      {g, L, ph, N[ds, 3], growthOK[ds]}], {g, {al[2], al[1] + al[2], al[2] + al[3] + al[4] + al[7]}}, {L, {102 + 3/10, 102 + 9/20}}, {ph, phis}], 2];
Do[If[row[[3]] == phis[[1]], Print["  gamma = ", row[[1]], "  L = ", N[row[[2]], 6], "  |rest density| e^{min(103 - L, L - 101.5) t}/K(gamma) = ", row[[4]]]], {row, r5rows}];
chk["R5 (sanity): on S_0 the B_C rest has slope 0 and decays at rate min(103 - L, L - 101.5) (bounded, no growth)", AllTrue[r5rows, #[[5]] &]];

summaryExit[];
