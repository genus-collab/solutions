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
(* eklg-k2.wls : Part K2 for type E_T (T = 6, 7, 8) -- the predicted large-radius matrix, its structure, and the Iritani identity exactly.
   Inputs: the Part B ray data (T = 6: e6i/data/e6lg-rays.m + e6lg-op.m; T = 7, 8: eki/data/e<T>lg-rays.m), the framings eki/data/e<T>lg-frame.m (K0),
   the McKay matrix eki/data/e<T>lg-mkformula.m (the candidate; for T = 6 equal to the cluster result).
   B in TAU-columns: row of the ray {k, m} on the component Lambda = mu^k + mu^-k: {e^{i pi h m} G(-h,0)/(k z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/k} G(1-h, n/k)/k}.
   S1  the prediction A^{-1}_pred = B Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1} = S Gamma_Z^{-1};  S2 its STRUCTURE by the discrete Fourier transform on a
       circle in v = e^{i pi h/2}: isolated columns L(q) Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h)), omega_C column W(q), 1_C column (2 W H_{-1-h} + pi R)/z,
       with L, W, R Laurent polynomials in q with Gaussian-integer coefficients;  S3 the identity B Gamma_X ch_X = A^{-1}_closed Gamma_Z ch_Z M_K EXACTLY as
       rational functions of v over Q(zeta_N) (Gamma functions reduced by reflection);  S4 U = A B numerically: U_K = M_K and U(-z)^T eta_Z U(z) = eta_X.
   Argument: T.  Writes eki/data/e<T>lg-k2.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; e6Dir = StringReplace[spDir, "eki" -> "e6i"] <> "/data";
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
gd = Global`pkgGet[(Global`TCProj <> "/scripts/data/e") <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
{irrNames, ages, chi, invClass, cyc} = {"irrNames", "ages", "chi", "invClass", "cyclotomic"} /. gd;
fr = Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"];
{GammaX, chX, chXw, etaX, GammaZ, chZ, etaZ, kAt, kC, wts, Nw, ptNames} = {"GammaX", "chX", "chXw", "etaX", "GammaZ", "chZ", "etaZ", "kAt", "kC", "wts", "Nw", "ptNames"} /. fr;
MK = "MK" /. Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-mkformula.m"];
ncl = Length[irrNames]; nsec = ncl - 1; np = Length[wts];
red[e_] := PolynomialRemainder[Expand[e], cyc, w]; wN = Exp[2 Pi I/Nw]; toC[e_] := Expand[e /. w -> wN];
(* the rays: {k, m, iota lists per twisted sector} *)
rays = Switch[TT,
   6, Module[{rd = Global`pkgGet[e6Dir <> "/e6lg-rays.m"], op = Global`pkgGet[e6Dir <> "/e6lg-op.m"]}, Table[{6, m, "iotaB" /. op}, {m, "chosen" /. rd}]],
   7, Module[{rd = Global`pkgGet[dataDir <> "/e7lg-rays.m"], ib}, ib = Association["iotaB" /. rd]; Table[{r[[1]], r[[2]], ib[r[[1]]]}, {r, "chosen" /. rd}]],
   8, Module[{rd = Global`pkgGet[dataDir <> "/e8lg-rays.m"]}, Table[{30, m, "iotaB" /. rd}, {m, "chosen" /. rd}]]];
Print["eklg-k2.wls   ", DateString[], "   type E", TT, ";  rays {k, m}: ", rays[[All, 1 ;; 2]], ";  field Q(zeta_", Nw, ")"];
chk["as many rays as sectors + 1, each with an insertion list per twisted sector", Length[rays] == ncl && And @@ (Length[#[[3]]] == nsec &) /@ rays];
fs = ages[[2 ;; ncl, 1]];
chk["every insertion monomial has |n|/k = 1 - 2 f_1(c)", And @@ Flatten[Table[Abs[t[[1]]]/r[[1]] == 1 - 2 fs[[c]], {r, rays}, {c, nsec}, {t, r[[3, c]]}]]];

(* ============================== S1  the prediction ============================== *)
section["S1  B (tau-columns) and A^{-1}_pred = B Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1}"];
prec = 60;
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
Brow[{k_, m_, ib_}, h_, z0_] := Join[{Exp[I Pi h m] Gf[-h, 0]/(k z0)}, Table[h Exp[I Pi (h - 1) m] Sum[toC[t[[2]]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, ib[[c]]}]/k, {c, nsec}]];
Bnum[h_, z0_] := N[Table[Brow[r, h, z0], {r, rays}], prec];
evNZ[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec]; evQ[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
SAt[h_] := Module[{nu0 = 1, z0 = 2/h}, Bnum[h, z0] . evNZ[GammaX, nu0, z0] . evNZ[chX, nu0, z0] . Inverse[evQ[MK, nu0, z0]] . Inverse[evNZ[chZ, nu0, z0]]];
Module[{hh = -1/50 - I, B0}, B0 = Bnum[hh, 2/hh]; Print["  |det B| at h = -1/50 - i: ", sf[Abs[Det[B0]]]]; chk["B is invertible at h = -1/50 - i", Abs[Det[B0]] > 10^-30]];

(* ============================== S2  structure by DFT ============================== *)
section["S2  the structure of A^{-1}_pred: Laurent polynomials with integer coefficients (discrete Fourier transform on a circle in v)"];
Np = 1000; Jw = 400; y0 = 1/20; x0 = 1/(7 Np);
hs = Table[N[-2 + 4 j/Np + x0 + I y0, prec], {j, 0, Np - 1}]; vs = Exp[I Pi hs/2];
Vpow = Table[vs^mm, {mm, -Jw, Jw}]; VpowInv = 1/Vpow;
dft[g_] := Module[{c = (VpowInv . g)/Np, rec}, rec = c . Vpow; {c, Norm[rec - g]/Norm[g]}];
terms[c_] := Select[Table[{mm, c[[mm + Jw + 1]]}, {mm, -Jw, Jw}], Abs[#[[2]]] > 10^-30 Max[Abs[c]] &];
gInt[c_] := Round[Re[c]] + I Round[Im[c]];
laurentInfo[g_] := If[Max[Abs[g]] < 10^-35, {0, True, 0}, Module[{f = dft[g], tt, ok}, tt = terms[f[[1]]];
    ok = f[[2]] < 10^-30 && And @@ Table[Abs[t[[2]] - gInt[t[[2]]]] < 10^-25 && EvenQ[t[[1]]], {t, tt}];
    {f[[2]], ok, Total[Table[gInt[t[[2]]] q^(t[[1]]/2), {t, tt}]]}]];
Sdata = Table[SAt[h], {h, hs}];
Print["  S = T_OP M_K^{-1} ch_Z^{-1} at the ", Np, " points", tm[]];
cotV = I (1 + vs^4)/(vs^4 - 1);
LP = Table[Module[{a1 = wts[[p, 1]], a2 = wts[[p, 2]]}, Table[laurentInfo[Table[Sdata[[i]][[kk, p]]/(Gamma[1 + a1 hs[[i]]/2] Gamma[1 + a2 hs[[i]]/2]) (2/hs[[i]]) Gamma[-hs[[i]]]/(Gamma[-a1 hs[[i]]/2] Gamma[-a2 hs[[i]]/2]), {i, Np}]], {kk, ncl}]], {p, np}];
Wv = Table[Table[Sdata[[i]][[kk, np + 2]]/Gamma[1 + hs[[i]]], {i, Np}], {kk, ncl}];
L1v = Table[Table[(2/hs[[i]]) Sdata[[i]][[kk, np + 1]]/Gamma[1 + hs[[i]]], {i, Np}], {kk, ncl}];
LW = Table[laurentInfo[Wv[[kk]]], {kk, ncl}]; LR = Table[laurentInfo[(L1v[[kk]] - 2 Pi Wv[[kk]] cotV)/Pi], {kk, ncl}];
Do[Print["  ray ", rays[[kk, 1 ;; 2]], ":  ", Table[ptNames[[p]] -> LP[[p, kk, 3]], {p, np}], ";  W = ", LW[[kk, 3]], ";  R = ", LR[[kk, 3]]], {kk, ncl}];
Print["  largest DFT residuals: isolated ", sf[Max[LP[[All, All, 1]]]], ", omega ", sf[Max[LW[[All, 1]]]], ", R ", sf[Max[LR[[All, 1]]]], tm[]];
chk["every entry of A^{-1}_pred has the corner-integral form with Gaussian-integer Laurent coefficients (isolated, omega_C, and 1_C via H_{-1-h})",
  And @@ Flatten[{LP[[All, All, 2]], LW[[All, 2]], LR[[All, 2]]}]];
ctrl["without the Gamma normalisation the first isolated entry of the first ray is not Laurent", dft[Table[Sdata[[i]][[1, 1]], {i, Np}]][[2]] > 10^-3];
Aclosed = Table[Join[Table[LP[[p, kk, 3]] Gamma[-wts[[p, 1]] hh/2] Gamma[-wts[[p, 2]] hh/2]/(zz Gamma[-hh]), {p, np}],
    {(2 LW[[kk, 3]] HarmonicNumber[-1 - hh] + Pi LR[[kk, 3]])/zz, LW[[kk, 3]]}], {kk, ncl}];
Module[{errs = Table[Module[{num = SAt[h0] . Inverse[evNZ[GammaZ, 1, 2/h0]], cf}, cf = N[Aclosed /. {hh -> h0, zz -> 2/h0, q -> Exp[I Pi h0]}, prec]; Max[Abs[num - cf]]/Max[Abs[num]]],
      {h0, {-1/50 - I, 3/10 + I/5, -7/13 + 2 I/11}}]},
  Print["  closed form vs numerical prediction at three independent h: ", sf /@ errs];
  chk["the closed-form A^{-1} reproduces the numerical prediction at three independent h to 1e-40", Max[errs] < 10^-40]];

(* ============================== S3  the identity exactly ============================== *)
section["S3  the identity as rational functions of v over Q(zeta_N)"];
iw = red[w^(Nw/4)];                                                                  (* i *)
zeta[r_] := w^Mod[Nw r/2, Nw];                                                        (* e^{i pi r} *)
sinPl[r_, s_] := (zeta[r] v^s - zeta[-r] v^-s)/(2 iw); sinH[a_] := (v^a - v^-a)/(2 iw); cotH = iw (v^4 + 1)/(v^4 - 1);
BGratOP = Table[Module[{k = r[[1]], m = r[[2]], ib = r[[3]]}, Join[{v^(2 m)/(2 k sinH[1]^2)},
      Table[-(-1)^m v^(2 m) Sum[t[[2]] zeta[t[[1]] m/k], {t, ib[[c]]}]/(2 k sinPl[fs[[c]], 1] sinPl[fs[[c]], -1]), {c, nsec}]]], {r, rays}];
LRrat = Table[Join[Table[(LP[[p, kk, 3]] /. q -> v^2)/(sinH[wts[[p, 1]]] sinH[wts[[p, 2]]]), {p, np}],
     {-(2 (LW[[kk, 3]] /. q -> v^2) cotH + ((LR[[kk, 3]] /. q -> v^2) /. Complex[a_, b_] :> a + b iw))/sinH[2], -(LW[[kk, 3]] /. q -> v^2)/sinH[2]}], {kk, ncl}];
chZrat = Table[Which[kk == ncl, If[c == np + 2, 0, 1], c <= np, v^(2 kAt[[c, kk]]), c == np + 1, v^(2 kC[[kk, 1]]), True, 2 iw kC[[kk, 2]] v^(2 kC[[kk, 1]])], {c, np + 2}, {kk, ncl}];
Module[{errs = Table[Module[{z0 = 2/h0, lhs, rhs}, lhs = Bnum[h0, z0] . N[GammaX /. {nu -> 1, z -> z0}, prec];
      rhs = N[Pi^2/(z0 Gamma[-h0]) toC[BGratOP /. v -> Exp[I Pi h0/2]], prec]; Max[Abs[lhs - rhs]]/Max[Abs[lhs]]], {h0, {-1/50 - I, 3/10 + I/5}}]},
  chk["the OP-side reduction B Gamma_X = pi^2/(z Gamma(-h)) x (rational in v) is exact (to 1e-40 at two h)", Max[errs] < 10^-40]];
zeroRat[e_] := Module[{t = Together[e /. Complex[a_, b_] :> a + b iw]}, red[Numerator[t]] === 0];
diff = BGratOP . chXw - LRrat . chZrat . (MK /. q -> v^2);
zs = Table[zeroRat[diff[[i, j]]], {i, ncl}, {j, ncl}];
Print["  entries of the identity verified exactly: ", Count[Flatten[zs], True], " of ", ncl^2, tm[]];
chk["B Gamma_X ch_X = A^{-1} Gamma_Z ch_Z M_K holds EXACTLY (all entries, rational functions of v over Q(zeta_N))", And @@ Flatten[zs]];
ctrl["with the first isolated entry of the first ray changed by a factor q^2 the identity fails in that row",
  Module[{d = BGratOP[[1]] . chXw - ReplacePart[LRrat, {1, 1} -> LRrat[[1, 1]] v^4][[1]] . chZrat . (MK /. q -> v^2)}, ! (And @@ Table[zeroRat[d[[j]]], {j, ncl}])]];

(* ============================== S4  U = A B ============================== *)
section["S4  U = A B: U_K = M_K and symplecticity"];
Uof[nu0_, z0_] := Module[{h0 = 2 nu0/z0}, Inverse[N[Aclosed /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, prec]] . Bnum[h0, z0]];
ev[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0, q -> Exp[2 Pi I nu0/z0]}, prec];
res = Table[Module[{nu0 = p[[1]], z0 = p[[2]], U, Um, UK, sy}, U = Uof[nu0, z0]; Um = Uof[nu0, -z0];
     UK = Inverse[ev[GammaZ . chZ, nu0, z0]] . U . ev[GammaX . chX, nu0, z0]; sy = Transpose[Um] . ev[etaZ, nu0, z0] . U - ev[etaX, nu0, z0];
     {Max[Abs[UK - ev[MK, nu0, z0]]], Max[Abs[sy]]/Max[Abs[ev[etaX, nu0, z0]]]}], {p, {{29/100, 1}, {-1/5 + I/20, 1}, {23/100, -3/2 + I/3}}}];
Print["  |U_K - M_K| ", sf /@ res[[All, 1]], ";  symplecticity residual ", sf /@ res[[All, 2]]];
chk["U_K = M_K to 1e-35 at three (nu, z)", Max[res[[All, 1]]] < 10^-35];
chk["U(-z)^T eta_Z U(z) = eta_X to 1e-35 at three (nu, z)", Max[res[[All, 2]]] < 10^-35];
Global`pkgPut[{"rays" -> rays[[All, 1 ;; 2]], "LP" -> LP[[All, All, 3]], "LW" -> LW[[All, 3]], "LR" -> LR[[All, 3]], "AinvClosed" -> Aclosed, "ptNames" -> ptNames, "wts" -> wts,
   "note" -> "E" <> ToString[TT] <> " Part K2: closed form of the predicted large-radius matrix, rows = rays, columns (P_1..P_np, 1_C, omega_C): A^{-1}_{kp} = LP[[p,k]](q) Gamma(-a1 hh/2) Gamma(-a2 hh/2)/(zz Gamma(-hh)); A_{k,1C} = (2 LW[[k]] H_{-1-hh} + Pi LR[[k]])/zz; A_{k,omega} = LW[[k]]; q = e^{i pi hh}"},
  dataDir <> "/e" <> ToString[TT] <> "lg-k2.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
