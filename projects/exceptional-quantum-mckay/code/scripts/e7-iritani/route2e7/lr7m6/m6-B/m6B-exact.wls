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
(* m6B-exact.wls -- workflow 6 (E7 Iritani form, main theorem), agent m6-B: THE MATRIX B (the E7 analogue of prop:E6IB).  EXACT CHECKS.
   B is the 8 x 8 matrix with rows the eight Part B rays (k, m) in the Part B order {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} and
   columns the sector basis (1, -1, [4], [3], [6], [8], [8'], [4']) of H(X), X = [C^2/2O]:  B_{r,0} = Pi_r(0)/z,  B_{r,c} = d Pi_r/d tau_c (0).
   Arithmetic: Q(zeta_48), w = e^{2 pi i/48}, reduced modulo Phi_48(w) = w^16 - w^8 + 1 (the "cyclotomic" entry of the group data); the hand
   table of Xi uses the symbol SQ2 for sqrt2, reduced modulo SQ2^2 - 2, or replaced by w^6 - w^18.
   S1  the data: u(xi) = y0 and du/dtau = J(xi) M^-1 = LW from the exact 1-jets of the characters at xi; eq:E7P0; the first-order insertions
       iota^(k)_c on C_4, C_6, C_12 recomputed from the curve in TAU-columns (Laurent polynomials, |n| = k (1 - 2 f_1(c))), equal to Part B's iotaB.
   S2  the read-off vectors w^[k,m]_c = (-1)^m iota^(k)_c(e^{i pi m/k}) exactly, the constant matrix Xi (rows (1, -w^[k,m])) against the table
       derived by hand (entries in Z[sqrt2]), its block structure (C_4 rows vanish in [3],[6],[4']; C_6 rows in [4],[8],[8']), det Xi_4 = 128 sqrt2,
       det Xi_6 = 384, det Xi = -2^14 3 sqrt2, det(D_k Xi) = -sqrt2/1152 with D_k = diag(1/(2k)).
   S3  the closed forms as identities in h (Gamma functions as formal symbols after the shifts Gamma(x+1) = x Gamma(x)): Part B's Beta-integral
       recipe = the factorised form B = Gamma(-h)^-1 D_q D_k Xi G, D_q = diag(q^m), G = diag(Gamma(rho)^2/z, Gamma(rho+f1(c)) Gamma(rho+f2(c))),
       rho = -h/2, q = e^{i pi h}; Euler's Beta integral (Mathematica Integrate).
   S4  det B in closed form, exactly (determinant of the recipe matrix with formal Gamma symbols):
       det B = -sqrt2 q^25 Gamma(rho)^2 prod_c Gamma(rho+f1(c)) Gamma(rho+f2(c)) / (1152 z Gamma(-h)^8).
   S5  holomorphy data: every Gamma factor of a numerator is Gamma(f - h/2) with f >= 0, the only denominator Gamma is Gamma(-h).
   S6  numerical consistency (not part of the proof): the closed form against Part B's Bclosed / BclosedX (40 digits) and |det B| of its log;
       det B against Det of the numerical matrix; the OP-side reduction B Gamma_X = pi^2/(z Gamma(-h)) D_q D_k Xi S^-1 at two h to 1e-40.
   Controls (must be detected): a wrong ray order, a wrong sector (ages / insertion / LW column), a perturbed entry of Xi, the point -xi.
   Writes data/B.m.  Reads (read only) the project files listed under INPUTS.  PASS/FAIL, exit code 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
PJ = Global`pkgVProj;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
Print["m6B-exact.wls   ", DateString[], "   ", $Version];

section["INPUTS (read only)"];
files = <|"group" -> PJ <> "/scripts/data/e7/e7-group-data.m", "orbits" -> PJ <> "/scripts/data/e7/e7-orbits.m",
   "curve" -> PJ <> "/scripts/data/e7lg/curveE7-raw.m", "rays" -> PJ <> "/work/eki/data/e7lg-rays.m", "frame" -> PJ <> "/work/eki/data/e7lg-frame.m"|>;
Do[Print["  ", k, ": ", files[k], "   sha256 ", IntegerString[Global`pkgFileHash[files[k], "SHA256"], 16, 64]], {k, Keys[files]}];
gd = Global`pkgGet[files["group"]];
{classNames, ages, Mmat, Minv, Cart, marks, posRoots, cyc} = {"classNames", "ages", "Mmat", "Minv", "Cart", "marks", "posRoots", "cyclotomic"} /. gd;
of = Global`pkgGet[files["orbits"]]; {orbs, dynk} = {"orbits", "dynkin"} /. of;
raw = Global`pkgGet[files["curve"]];
rd = Global`pkgGet[files["rays"]];
{rdChosen, rdIota, rdBcl, rdBclX, rdH, rdZ} = {"chosen", "iotaB", "Bclosed", "BclosedX", "h", "z"} /. rd;
fr = Global`pkgGet[files["frame"]]; GammaXfr = "GammaX" /. fr;
red[e_List] := red /@ e;
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
rs2[e_List] := rs2 /@ e;
rs2[e_] := PolynomialRemainder[Expand[e], SQ2^2 - 2, SQ2];
chk["the cyclotomic polynomial of the group data is Phi_48(w) = w^16 - w^8 + 1", Expand[cyc - Cyclotomic[48, w]] === 0];
rays = {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}};
chk["the eight rays in the Part B order {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} are the rays chosen in data/e7lg-rays.m", rays === rdChosen];
secN = classNames[[2 ;; 8]]; f1 = ages[[2 ;; 8, 1]]; f2 = ages[[2 ;; 8, 2]];
Print["  sectors ", classNames, ";  age fractions (f1, f2): ", Transpose[{f1, f2}]];
chk["the sector basis is (1, -1, [4], [3], [6], [8], [8'], [4']) and every twisted sector has age f1 + f2 = 1 (all ages 1: rmk:E6Ihomog applies)",
  classNames === {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"} && f1 + f2 === ConstantArray[1, 7] && AllTrue[Range[7], 0 < f1[[#]] <= f2[[#]] < 1 &]];
chk["every class of 2O is self-inverse (the Chen-Ruan pairing is diagonal)", ("invClass" /. gd) === Range[8]];

(* ============================== S1 ============================== *)
section["S1  u(xi), du/dtau = LW, eq:E7P0, and the insertions in tau-columns recomputed from the curve"];
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
y0 = {-2, 3, -3, 0, 1, 0, 0};
epsV = Table[ee[i], {i, 7}];
chk["<omega, xi> = -2 pi i c.marks/48 with c.marks an integer for every weight of the three orbits used",
  AllTrue[Flatten[Table[orbs[[i, j]] . marks, {i, {1, 6, 7}}, {j, Length[orbs[[i]]]}]], IntegerQ]];
NJ = 1;
powTab[A_, N_] := Table[Table[Expand[(A[[r]] . epsV)^d], {d, 0, N}], {r, Length[A]}];
blockJet[pw_, Ev_, k_, N_] := Table[red[Sum[Ev[[r]]^k k^d pw[[r, d + 1]], {r, Length[Ev]}]/d!], {d, 0, N}];
jMul[a_, b_, N_] := Table[red[Sum[a[[i + 1]] b[[d - i + 1]], {i, 0, d}]], {d, 0, N}];
jConst[c_, N_] := Join[{c}, ConstantArray[0, N]];
jetAt[sgn_] := Module[{E56, ERt, E576, pw56, pwR, pw576, pk, PP1, PP2, yy, e2, e3, e4, p11, one = jConst[1, NJ]},
   E56 = (w^Mod[-sgn (# . marks), 48]) & /@ orbs[[6]]; ERt = (w^Mod[-sgn (# . marks), 48]) & /@ orbs[[1]]; E576 = (w^Mod[-sgn (# . marks), 48]) & /@ orbs[[7]];
   pw56 = powTab[dynk[[6]], NJ]; pwR = powTab[dynk[[1]], NJ]; pw576 = powTab[dynk[[7]], NJ];
   pk = Table[blockJet[pw56, E56, k, NJ], {k, 4}];
   PP1 = blockJet[pwR, ERt, 1, NJ] + jConst[7, NJ]; PP2 = blockJet[pwR, ERt, 2, NJ] + jConst[7, NJ]; yy = blockJet[pw576, E576, 1, NJ];
   p11 = jMul[pk[[1]], pk[[1]], NJ];
   e2 = (p11 - pk[[2]])/2;
   e3 = (jMul[p11, pk[[1]], NJ] - 3 jMul[pk[[1]], pk[[2]], NJ] + 2 pk[[3]])/6;
   e4 = (jMul[p11, p11, NJ] - 6 jMul[p11, pk[[2]], NJ] + 3 jMul[pk[[2]], pk[[2]], NJ] + 8 jMul[pk[[1]], pk[[3]], NJ] - 6 pk[[4]])/24;
   Map[red, {PP1, (jMul[PP1, PP1, NJ] - PP2)/2 - PP1, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], yy + 6 pk[[1]]}, {2}]];
jet = jetAt[1];
Jx = Table[red[Coefficient[jet[[j, 2]], ee[i]]], {j, 7}, {i, 7}];
Print["  u(xi) = ", jet[[All, 1]], tm[]];
chk["u(xi) = y0 = (-2, 3, -3, 0, 1, 0, 0) exactly (the characters from the recipe of verify-E7-group.wls, as in LR7/p1)", jet[[All, 1]] === y0];
chk["du/dtau at xi = J(xi) M^-1 = LW exactly (so the tau-columns of B are the derivatives along the sector coordinates tau_c, tau = M x)", red[Jx . Minv] === LW];
ctrl["at the point -xi (phases e^{+c.marks}) the linear parts J M^-1 are not LW", Module[{jm = jetAt[-1], J2},
   J2 = Table[red[Coefficient[jm[[j, 2]], ee[i]]], {j, 7}, {i, 7}]; red[J2 . Minv] =!= LW]];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}]; sub0 = Thread[uS -> y0];
chk["the curve has degree 3 in Lambda and 56 in mu", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56];
P0 = Expand[PL /. sub0];
chk["eq:E7P0: P|_{tau=0} = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k=4,6,12} (1 - Lambda mu^k + mu^2k) exactly",
  Expand[P0 - (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[1 - Lam mu^k + mu^(2 k), {k, {4, 6, 12}}]] === 0];
dPu = Table[Expand[D[PL, u[i]] /. sub0], {i, 7}];
dPLam = D[P0, Lam];
insFor[k_, LWm_] := Table[Together[(-(dPu . LWm[[All, c]])/dPLam) /. Lam -> mu^k + mu^-k], {c, 7}];
laurentQ[e_] := Module[{t = Together[e]}, PolynomialQ[Numerator[t], mu] && MatchQ[Denominator[t], 1 | mu^_. | _Integer | _Integer mu^_.]];
toList[e_] := Module[{x = Expand[e]}, Select[Table[{n, Coefficient[x mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]];
ins = Association[Table[k -> insFor[k, LW], {k, {4, 6, 12}}]];
iotaL = Association[Table[k -> (toList /@ ins[k]), {k, {4, 6, 12}}]];
Do[Print["  C_", k, ": ", Table[secN[[c]] -> Expand[ins[k][[c]]], {c, 7}]], {k, {4, 6, 12}}];
chk["on C_4, C_6, C_12 every insertion d Lambda/d tau_c |_{tau=0} = -(dP/dtau_c)/(dP/dLambda) is a Laurent polynomial in mu, iota_[-1] = 1, and every monomial has |n| = k (1 - 2 f1(c))",
  And @@ Flatten[Table[laurentQ[ins[k][[c]]] && (iotaL[k][[c]] === {} || Union[Abs[iotaL[k][[c, All, 1]]]] === {k (1 - 2 f1[[c]])}), {k, {4, 6, 12}}, {c, 7}]] &&
   And @@ Table[Expand[ins[k][[1]]] === 1, {k, {4, 6, 12}}]];
chk["the insertions equal Part B's iotaB (data/e7lg-rays.m) on C_4, C_6 and C_12", And @@ Table[iotaL[k] === (k /. rdIota), {k, {4, 6, 12}}]];
chk["zero pattern: on C_4 exactly the insertions of [3], [6], [4'] vanish, on C_6 exactly those of [4], [8], [8']",
  Flatten[Position[iotaL[4], {}]] === {3, 4, 7} && Flatten[Position[iotaL[6], {}]] === {2, 5, 6}];
ctrl["wrong sector: with the columns [3] and [6] of LW exchanged the insertions on C_6 differ from Part B's iotaB",
  Module[{LW2 = LW[[All, {1, 2, 4, 3, 5, 6, 7}]]}, (toList /@ insFor[6, LW2]) =!= (6 /. rdIota)]];

(* ============================== S2 ============================== *)
section["S2  the read-off vectors w^[k,m] = (-1)^m iota^(k)(e^{i pi m/k}) and the constant matrix Xi"];
jOf[{k_, m_}] := 24 m/k;
chk["24 m/k is an integer for the eight rays (e^{i pi m/k} = w^(24 m/k) lies in mu_48)", AllTrue[jOf /@ rays, IntegerQ]];
wRead[{k_, m_}, il_] := Table[red[(-1)^m Sum[t[[2]] w^Mod[t[[1]] jOf[{k, m}], 48], {t, il[[c]]}]], {c, 7}];
XiCalc = red[Table[Join[{1}, -wRead[r, iotaL[r[[1]]]]], {r, rays}]];
XiHand = {{1, -1, -2, 0, 0, 2, 2, 0}, {1, 1, 0, 0, 0, -SQ2, SQ2, 0}, {1, -1, 0, 4, 4, 0, 0, -6}, {1, -1, 0, 4, 4, 0, 0, 6},
   {1, 1, 0, 4, -4, 0, 0, 0}, {1, -1, -2, 0, 0, -2, -2, 0}, {1, 1, 0, 0, 0, SQ2, -SQ2, 0}, {1, -1, 2, 0, 0, 0, 0, 0}};
sq2w = red[w^6 - w^18];
chk["sqrt2 = w^6 - w^18 in Q(zeta_48) (its square is 2), and w^6 + w^18 is not (its square is -2)", red[sq2w^2] === 2 && red[(w^6 + w^18)^2] === -2];
toW[e_] := red[e /. SQ2 -> sq2w];
toWx[e_] := e /. SQ2 -> sq2w;
toN2[e_] := e /. SQ2 -> Sqrt[2];
Print["  w^[k,m] (columns [-1],[4],[3],[6],[8],[8'],[4']):"];
Do[Print["    ", rays[[i]], ": ", toN2[-XiHand[[i, 2 ;; 8]]]], {i, 8}];
chk["Xi computed from the insertions (rows (1, -w^[k,m])) equals the hand table, exactly in Q(zeta_48)", XiCalc === toW[XiHand]];
chk["formula by hand: on C_4 the row of Xi is (1, -cos(pi m), -2 cos(pi m/2), 0, 0, 2 cos(pi m/4), 2 cos(3 pi m/4), 0); on C_6 it is (1, -cos(pi m), 0, 4 cos(2 pi m/3), 4 cos(pi m/3), 0, 0, -6 cos(pi m/2))",
  Table[Module[{k = r[[1]], m = r[[2]]}, If[k == 4, {1, -Cos[Pi m], -2 Cos[Pi m/2], 0, 0, 2 Cos[Pi m/4], 2 Cos[3 Pi m/4], 0},
      {1, -Cos[Pi m], 0, 4 Cos[2 Pi m/3], 4 Cos[Pi m/3], 0, 0, -6 Cos[Pi m/2]}]], {r, rays}] === toN2[XiHand]];
c4 = Flatten[Position[rays[[All, 1]], 4]]; c6 = Flatten[Position[rays[[All, 1]], 6]];
Print["  rows on C_4: ", rays[[c4]], ";  rows on C_6: ", rays[[c6]]];
chk["block structure: the C_4 rows vanish in the columns [3], [6], [4'] and the C_6 rows in [4], [8], [8']",
  Union[Flatten[XiHand[[c4, {4, 5, 8}]]]] === {0} && Union[Flatten[XiHand[[c6, {3, 6, 7}]]]] === {0}];
Xi4 = XiHand[[c4, {1, 2, 3, 6, 7}]]; Xi6 = XiHand[[c6, {4, 5, 8}]];
dXi4 = rs2[Det[Xi4]]; dXi6 = rs2[Det[Xi6]]; dXi = rs2[Det[XiHand]];
Print["  det Xi_4 = ", toN2[dXi4], ",  det Xi_6 = ", dXi6, ",  det Xi = ", toN2[dXi]];
chk["det Xi_4 = 128 sqrt2 (rows (4,0),(4,3),(4,4),(4,1),(4,2); columns 1, [-1], [4], [8], [8'])", dXi4 === 128 SQ2];
chk["det Xi_6 = 384 (rows (6,0),(6,6),(6,9); columns [3], [6], [4'])", dXi6 === 384];
chk["det Xi = -2^14 * 3 * sqrt2 = -49152 sqrt2 = (sign -1 of the row and column permutations) det Xi_4 det Xi_6", dXi === -49152 SQ2 && rs2[dXi + dXi4 dXi6] === 0];
chk["det Xi = -49152 sqrt2 also in Q(zeta_48) from the computed matrix", red[Det[XiCalc]] === toW[-49152 SQ2]];
Dk = DiagonalMatrix[1/(2 rays[[All, 1]])];
chk["D_k = diag(1/(2k)) = diag(1/8, 1/8, 1/12, 1/12, 1/12, 1/8, 1/8, 1/8), det D_k = 1/(2^21 3^3), and det(D_k Xi) = -sqrt2/1152",
  Diagonal[Dk] === {1/8, 1/8, 1/12, 1/12, 1/12, 1/8, 1/8, 1/8} && Det[Dk] === 1/(2^21 3^3) && Expand[Det[Dk] dXi + SQ2/1152] === 0];
qExp = rays[[All, 2]];
chk["det D_q = q^(sum of m) = q^25", Total[qExp] === 25];
ctrl["perturbed entry: with Xi_{(4,3),[8]} = -sqrt2 replaced by +sqrt2 the determinant changes", rs2[Det[ReplacePart[XiHand, {2, 6} -> SQ2]] - dXi] =!= 0];

(* ============================== S3 ============================== *)
section["S3  the closed forms as identities in h (formal Gamma symbols)"];
betaInt = TimeConstrained[Integrate[x^(pp - 1) (1 + x)^(-pp - qq), {x, 0, Infinity}, Assumptions -> Re[pp] > 0 && Re[qq] > 0], 120, $Failed];
Print["  Integrate[x^(p-1) (1+x)^(-p-q), {x, 0, oo}] = ", InputForm[betaInt]];
chk["Euler's Beta integral int_0^oo x^(p-1) (1+x)^(-p-q) dx = Gamma(p) Gamma(q)/Gamma(p+q) for Re p, Re q > 0 (Mathematica Integrate)",
  betaInt =!= $Failed && FullSimplify[FunctionExpand[betaInt /. ConditionalExpression[e_, _] :> e] - Gamma[pp] Gamma[qq]/Gamma[pp + qq]] === 0];
(* the recipe of Part B: row (k, m) = {e^{i pi h m} G(-h,0)/(k z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/k} G(1-h, n/k)/k}, G(s,b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)) *)
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
rowRecipe[{k_, m_}, il_] := Join[{q^m Gf[-hb, 0]/(k z)},
   Table[hb q^m (-1)^m Sum[t[[2]] w^Mod[t[[1]] jOf[{k, m}], 48] Gf[1 - hb, t[[1]]/k], {t, il[[c]]}]/k, {c, 7}]];
Brecipe = Table[rowRecipe[r, iotaL[r[[1]]]], {r, rays}];
Gdiag[ff1_, ff2_] := DiagonalMatrix[Join[{Gamma[-hb/2]^2/z}, Table[Gamma[ff1[[c]] - hb/2] Gamma[ff2[[c]] - hb/2], {c, 7}]]];
Dq = DiagonalMatrix[q^qExp];
Bfact[Xm_, ff1_, ff2_] := (1/Gamma[-hb]) Dq . Dk . Xm . Gdiag[ff1, ff2];
gCan[x_] := Module[{xx = Expand[x], d, c, n, a}, d = Coefficient[xx, hb]; c = Expand[xx - d hb];
   If[! (IntegerQ[c] || Head[c] === Rational) || ! (IntegerQ[d] || Head[d] === Rational), Return[$Failed]];
   n = Floor[c]; a = c - n;
   If[n >= 0, GG[a, d] Product[a + jj + d hb, {jj, 0, n - 1}], GG[a, d]/Product[c + jj + d hb, {jj, 0, -n - 1}]]];
gc[e_] := e /. Gamma[x_] :> gCan[x];
zeroQ[e_] := Module[{t = Together[e]}, FreeQ[t, $Failed] && red[Numerator[t]] === 0];
chk["the shift rule of the formal Gamma symbols is consistent: Gamma(1-h) = -h Gamma(-h), Gamma(3/2 - h/2) = (1/2 - h/2) Gamma(1/2 - h/2), Gamma(-1/2 - h/2) = Gamma(1/2 - h/2)/(-1/2 - h/2)",
  zeroQ[gc[Gamma[1 - hb]] + hb gc[Gamma[-hb]]] && zeroQ[gc[Gamma[3/2 - hb/2]] - (1/2 - hb/2) gc[Gamma[1/2 - hb/2]]] && zeroQ[gc[Gamma[-1/2 - hb/2]] (-1/2 - hb/2) - gc[Gamma[1/2 - hb/2]]]];
ctrl["the formal symbols separate different Gamma functions: Gamma(1/8 - h/2) Gamma(7/8 - h/2) is not Gamma(3/8 - h/2) Gamma(5/8 - h/2)",
  ! zeroQ[gc[Gamma[1/8 - hb/2] Gamma[7/8 - hb/2] - Gamma[3/8 - hb/2] Gamma[5/8 - hb/2]]]];
chk["for every monomial of every insertion the arguments of G(1-h, n/k) are {rho + f1(c), rho + f2(c)} (rho = -h/2), as polynomials in h",
  And @@ Flatten[Table[Module[{n = t[[1]], k = r[[1]]}, Sort[{Expand[(1 - hb + n/k)/2], Expand[(1 - hb - n/k)/2]}] === Sort[{Expand[f1[[c]] - hb/2], Expand[f2[[c]] - hb/2]}]],
      {r, rays}, {c, 7}, {t, iotaL[r[[1]]][[c]]}]]];
Bf = Bfact[XiCalc, f1, f2];
eqRecipe = Table[zeroQ[gc[Brecipe[[i, j]]] - gc[Bf[[i, j]]]], {i, 8}, {j, 8}];
Print["  entries of B: recipe = factorised form exactly in ", Count[Flatten[eqRecipe], True], " of 64", tm[]];
chk["eq:E6IBentries/eq:E6IBfact for E7: Part B's Beta-integral recipe equals B = Gamma(-h)^-1 D_q D_k Xi G in all 64 entries, exactly as functions of h",
  And @@ Flatten[eqRecipe]];
chk["equivalently, entrywise: B_{(k,m),0} = q^m Gamma(rho)^2/(2k z Gamma(-h)) and B_{(k,m),c} = -q^m w^[k,m]_c Gamma(rho+f1(c)) Gamma(rho+f2(c))/(2k Gamma(-h))",
  And @@ Flatten[Table[Module[{k = rays[[i, 1]], m = rays[[i, 2]], wv = wRead[rays[[i]], iotaL[rays[[i, 1]]]]},
      Join[{zeroQ[gc[Brecipe[[i, 1]]] - gc[q^m Gamma[-hb/2]^2/(2 k z Gamma[-hb])]]},
       Table[zeroQ[gc[Brecipe[[i, c + 1]]] + gc[q^m wv[[c]] Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2]/(2 k Gamma[-hb])]], {c, 7}]]], {i, 8}]]];
nonzeroCols = Table[Count[XiCalc[[All, j]], x_ /; x =!= 0], {j, 8}];
chk["non-vacuity: every column of B has a nonzero entry (nonzero entries per column " <> ToString[nonzeroCols] <> ")", Min[nonzeroCols] >= 1];
ctrl["wrong sector: with the ages of [8'] put in the column [8] of G the identity recipe = factorised form fails",
  Module[{ff1 = ReplacePart[f1, 5 -> f1[[6]]], ff2 = ReplacePart[f2, 5 -> f2[[6]]], B2}, B2 = Bfact[XiCalc, ff1, ff2];
   ! (And @@ Flatten[Table[zeroQ[gc[Brecipe[[i, j]]] - gc[B2[[i, j]]]], {i, 8}, {j, 8}]])]];
ctrl["wrong sector: with the insertion of [8'] used for the column [8] the recipe differs from the factorised form",
  Module[{il2 = Association[Table[k -> ReplacePart[iotaL[k], 5 -> iotaL[k][[6]]], {k, {4, 6}}]], B3},
   B3 = Table[rowRecipe[r, il2[r[[1]]]], {r, rays}]; ! (And @@ Flatten[Table[zeroQ[gc[B3[[i, j]]] - gc[Bf[[i, j]]]], {i, 8}, {j, 8}]])]];
ctrl["perturbed entry: with Xi_{(4,0),[4]} = -2 replaced by -1 the factorised form differs from the recipe",
  Module[{B4 = Bfact[ReplacePart[XiCalc, {1, 3} -> -1], f1, f2]}, ! zeroQ[gc[Brecipe[[1, 3]]] - gc[B4[[1, 3]]]]]];
ctrl["wrong ray order: with the rows of the rays {4,3} and {6,0} of Xi exchanged in the factorised form only, it differs from the recipe",
  Module[{B5 = Bfact[XiCalc[[{1, 3, 2, 4, 5, 6, 7, 8}]], f1, f2]}, ! (And @@ Flatten[Table[zeroQ[gc[Brecipe[[i, j]]] - gc[B5[[i, j]]]], {i, 8}, {j, 8}]])]];

(* ============================== S4 ============================== *)
section["S4  det B in closed form, exactly"];
detClosed = -SQ2 q^25 Gamma[-hb/2]^2 Product[Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2], {c, 7}]/(1152 z Gamma[-hb]^8);
dRec = Det[gc[Brecipe]];
Print["  determinant of the recipe matrix computed", tm[]];
chk["eq:E6IdetB for E7: det B = -sqrt2 q^25 Gamma(rho)^2 prod_c Gamma(rho+f1(c)) Gamma(rho+f2(c)) / (1152 z Gamma(-h)^8), exactly (det of the recipe matrix)",
  zeroQ[dRec - gc[toWx[detClosed]]]];
chk["the same from the factorisation: det B = Gamma(-h)^-8 det D_q det D_k det Xi det G", zeroQ[gc[Det[Bf]] - gc[toWx[(1/Gamma[-hb])^8 q^25 Det[Dk] dXi Det[Gdiag[f1, f2]]]]]];
ctrl["wrong ray order: with the rows of the rays {4,3} and {6,0} exchanged the stated closed form fails (the sign)",
  ! zeroQ[Det[gc[Brecipe[[{1, 3, 2, 4, 5, 6, 7, 8}]]]] - gc[toWx[detClosed]]]];
ctrl["perturbed entry: with Xi_{(4,3),[8]} = -sqrt2 replaced by +sqrt2 the stated closed form fails",
  ! zeroQ[gc[Det[Bfact[ReplacePart[XiCalc, {2, 6} -> sq2w], f1, f2]]] - gc[toWx[detClosed]]]];
ctrl["wrong sector: with the ages of [8'] in the column [8] the stated closed form fails",
  ! zeroQ[gc[Det[Bfact[XiCalc, ReplacePart[f1, 5 -> f1[[6]]], ReplacePart[f2, 5 -> f2[[6]]]]]] - gc[toWx[detClosed]]]];
ctrl["a wrong q-exponent: q^24 in place of q^25 fails", ! zeroQ[dRec - gc[toWx[detClosed/q]]]];

(* ============================== S5 ============================== *)
section["S5  holomorphy on Re h < 0 and the zero set of det B (data for the hand argument)"];
numArgs = Union[Cases[Bf, Gamma[x_] :> Expand[x], Infinity]];
Print["  Gamma arguments in the factorised B: ", numArgs];
chk["in the factorised form every Gamma argument is f - h/2 with f in {0, 1/8, 1/6, 1/4, 1/3, 3/8, 1/2, 5/8, 2/3, 3/4, 5/6, 7/8} (numerators) or -h (the one denominator)",
  Sort[numArgs] === Sort[Join[{-hb}, Table[Expand[f - hb/2], {f, {0, 1/8, 1/6, 1/4, 1/3, 3/8, 1/2, 5/8, 2/3, 3/4, 5/6, 7/8}}]]]];
chk["every numerator Gamma argument has the form c - h/2 with c >= 0, so its real part is positive for Re h < 0; Gamma(-h) occurs only in the denominator",
  AllTrue[DeleteCases[numArgs, -hb], Coefficient[#, hb] === -1/2 && (# /. hb -> 0) >= 0 &] &&
   AllTrue[Flatten[Bf], FreeQ[# /. Power[Gamma[-hb], -1] -> GINV, Gamma[-hb]] &]];
chk["the closed form of det B has no factor other than a nonzero constant, sqrt2, q^25, 1/z, Gamma(f - h/2) (f >= 0) and Gamma(-h)^-8",
  Module[{fl = FactorList[detClosed /. {Gamma[x_] :> GA[Expand[x]]}]},
   Print["  factors of det B: ", fl];
   AllTrue[fl[[All, 1]], (NumericQ[#] && # != 0) || MatchQ[#, q | z | SQ2 | GA[_]] &] &&
    AllTrue[Cases[fl[[All, 1]], GA[x_] :> x], (# === -hb) || (Coefficient[#, hb] === -1/2 && (# /. hb -> 0) >= 0) &] &&
    Cases[fl, {GA[-hb], e_} :> e] === {-8} && Cases[fl, {q, e_} :> e] === {25} && Cases[fl, {z, e_} :> e] === {-1}]];

(* ============================== S6 ============================== *)
section["S6  numerical consistency (not part of the proof)"];
prec = 60;
Bnum[h0_, z0_] := N[(Brecipe /. {hb -> h0, z -> z0, q -> Exp[I Pi h0]}) /. w -> Exp[2 Pi I/48], prec];
BnumF[h0_, z0_, Xm_] := N[(Bfact[Xm, f1, f2] /. {hb -> h0, z -> z0, q -> Exp[I Pi h0]}) /. w -> Exp[2 Pi I/48], prec];
B0 = Bnum[rdH, rdZ];
dev = Max[Abs[B0 - rdBcl]]/Max[Abs[rdBcl]];
Print["  at Part B's h = ", rdH, ", z = ", rdZ, ":  |closed form - Bclosed|/max = ", sf[dev]];
chk["the closed form reproduces Part B's Bclosed (tau-columns, 40 digits) to 1e-35", dev < 10^-35];
MN = N[Mmat /. w -> Exp[2 Pi I/48], prec];
devX = Max[Abs[Table[Join[{B0[[i, 1]]}, B0[[i, 2 ;; 8]] . MN], {i, 8}] - rdBclX]]/Max[Abs[rdBclX]];
Print["  x-columns (tau = M x): |closed form . diag(1, M) - BclosedX|/max = ", sf[devX], "  (p1-num.wls matched its quadrature along Part B's detoured paths to BclosedX to <= 1.83e-31)"];
chk["the closed form in x-columns reproduces BclosedX to 1e-35 (the values against which LR7/p1 checked its quadrature)", devX < 10^-35];
devF = Max[Abs[BnumF[rdH, rdZ, XiCalc] - B0]]/Max[Abs[B0]];
chk["the factorised form evaluates to the same matrix (1e-50)", devF < 10^-50];
ctrl["wrong ray order: with the rays {4,3} and {6,0} exchanged the matrix does not match Bclosed", Max[Abs[B0[[{1, 3, 2, 4, 5, 6, 7, 8}]] - rdBcl]]/Max[Abs[rdBcl]] > 10^-3];
ctrl["wrong sector: with the columns [8] and [8'] exchanged the matrix does not match Bclosed", Max[Abs[B0[[All, {1, 2, 3, 4, 5, 7, 6, 8}]] - rdBcl]]/Max[Abs[rdBcl]] > 10^-3];
ctrl["perturbed entry: with Xi_{(4,0),[4]} = -2 replaced by -1 the matrix does not match Bclosed", Max[Abs[BnumF[rdH, rdZ, ReplacePart[XiCalc, {1, 3} -> -1]] - rdBcl]]/Max[Abs[rdBcl]] > 10^-3];
detN[h0_, z0_] := N[toN2[detClosed] /. {hb -> h0, z -> z0, q -> Exp[I Pi h0]}, prec];
dN = Det[B0]; dC = detN[rdH, rdZ];
Print["  det B at Part B's h: closed form ", sf[dC], ", Det of the numerical matrix ", sf[dN], ", |det B| printed by e7lg-rays.wls: 111.2351698630462505285"];
chk["det B at Part B's h: closed form = Det of the numerical matrix to 1e-45, and |det B| = 111.2351698630462505285 (Part B's log) to 1e-15",
  Abs[dC/dN - 1] < 10^-45 && Abs[Abs[dC]/111.2351698630462505285`25 - 1] < 10^-15];
hs = {-1/50 - I, -3/10 + 2 I/7, -7/3 + I/9, -1/7 - 5 I};
dRatios = Table[Module[{z0 = 2/h0, M0}, M0 = Bnum[h0, z0]; Abs[detN[h0, z0]/Det[M0] - 1]], {h0, hs}];
Print["  |closed form/Det - 1| at h = ", hs, ": ", sf /@ dRatios];
chk["det B: closed form = Det of the numerical matrix at four further h (1e-40)", Max[dRatios] < 10^-40];
(* OP-side reduction: B Gamma_X = pi^2/(z Gamma(-h)) D_q D_k Xi S^-1, S = diag(sin^2(pi h/2), sin(pi (f1 + h/2)) sin(pi (f1 - h/2))) *)
opRhs[h0_, sgnF_] := Module[{Sd = Join[{Sin[Pi h0/2]^2}, Table[Sin[Pi (If[sgnF == 1, f1[[c]], f2[[c]]] + h0/2)] Sin[Pi (f1[[c]] - h0/2)], {c, 7}]]},
   N[Pi^2/((2/h0) Gamma[-h0]) DiagonalMatrix[Exp[I Pi h0 qExp]] . Dk . toN2[XiHand] . DiagonalMatrix[1/Sd], prec]];
opDev[h0_, sgnF_] := Module[{z0 = 2/h0, lhs}, lhs = Bnum[h0, z0] . N[GammaXfr /. {nu -> 1, z -> z0}, prec]; Max[Abs[lhs - opRhs[h0, sgnF]]]/Max[Abs[lhs]]];
opD = Table[opDev[h0, 1], {h0, {-1/50 - I, -3/10 + 2 I/7}}];
Print["  OP-side reduction (Gamma_X of data/e7lg-frame.m at nu = 1): deviations ", sf /@ opD];
chk["the OP-side reduction (E7 analogue of eq:E6IOPside) holds at two h to 1e-40", Max[opD] < 10^-40];
ctrl["the OP-side reduction with sin(pi (f2 + h/2)) in place of sin(pi (f1 + h/2)) fails", opDev[-3/10 + 2 I/7, 2] > 10^-3];

(* ============================== OUTPUT ============================== *)
section["data/B.m"];
XiOut = toN2[XiHand];
kOf = rays[[All, 1]];
wOut = toN2[-XiHand[[All, 2 ;; 8]]];
BhExpr = Table[If[c == 1, Exp[I Pi hbar qExp[[i]]] Gamma[-hbar/2]^2/(2 kOf[[i]] z Gamma[-hbar]),
     -Exp[I Pi hbar qExp[[i]]] wOut[[i, c - 1]] Gamma[f1[[c - 1]] - hbar/2] Gamma[f2[[c - 1]] - hbar/2]/(2 kOf[[i]] Gamma[-hbar])], {i, 8}, {c, 8}];
BnuExpr = BhExpr /. hbar -> 2 nu/z;
detOut = (toN2[detClosed] /. hb -> hbar) /. q -> Exp[I Pi hbar];
ratQ2[e_] := Module[{t = Together[e], n, d, dc}, n = Numerator[t]; d = Denominator[t]; dc = d /. SQ2 -> -SQ2; rs2[rs2[n dc]/rs2[d dc]]];
XiInvS = Map[ratQ2, Inverse[XiHand], {2}];
chk["Xi^-1 exactly: Xi . Xi^-1 = Xi^-1 . Xi = 1 (entries a + b sqrt2 with a, b rational, reduced modulo SQ2^2 - 2)",
  rs2[XiHand . XiInvS] === IdentityMatrix[8] && rs2[XiInvS . XiHand] === IdentityMatrix[8] &&
   AllTrue[Flatten[XiInvS], PolynomialQ[#, SQ2] && Exponent[#, SQ2] <= 1 && FreeQ[#, Power[_, _Rational]] &]];
XiInvOut = toN2[XiInvS];
GinvH = DiagonalMatrix[1/Diagonal[Gdiag[f1, f2] /. hb -> hbar]];
BinvExpr = Gamma[-hbar] GinvH . XiInvOut . DiagonalMatrix[2 kOf] . DiagonalMatrix[Exp[-I Pi hbar qExp]];
OPmat = DiagonalMatrix[Exp[I Pi hbar qExp]] . Dk . XiOut . DiagonalMatrix[1/Join[{Sin[Pi hbar/2]^2}, Table[Sin[Pi (f1[[c]] + hbar/2)] Sin[Pi (f1[[c]] - hbar/2)], {c, 7}]]];
chk["the exported B^-1 = Gamma(-hbar) G^-1 Xi^-1 D_k^-1 D_q^-1 inverts B at h = -3/10 + 2i/7 and h = -7/3 + i/9 (1e-45)",
  AllTrue[{-3/10 + 2 I/7, -7/3 + I/9}, Module[{h0 = #, Bn, Bi}, Bn = N[BhExpr /. {hbar -> h0, z -> 2/h0}, prec]; Bi = N[BinvExpr /. {hbar -> h0, z -> 2/h0}, prec];
     Max[Abs[Bn . Bi - IdentityMatrix[8]]] < 10^-45 && Max[Abs[Bi . Bn - IdentityMatrix[8]]] < 10^-45] &]];
chk["the exported OP-side matrix: B Gamma_X = pi^2/(z Gamma(-hbar)) OPsideMatrix at h = -3/10 + 2i/7 (1e-40)",
  Module[{h0 = -3/10 + 2 I/7, lhs, rhs}, lhs = Bnum[h0, 2/h0] . N[GammaXfr /. {nu -> 1, z -> 2/h0}, prec];
   rhs = N[Pi^2/((2/h0) Gamma[-h0]) (OPmat /. hbar -> h0), prec]; Max[Abs[lhs - rhs]]/Max[Abs[lhs]] < 10^-40]];
chk["the exported expression B(hbar, z) equals the recipe at Part B's h (1e-35) and at h = -3/10 + 2i/7 (1e-45)",
  Max[Abs[N[BhExpr /. {hbar -> rdH, z -> rdZ}, prec] - rdBcl]]/Max[Abs[rdBcl]] < 10^-35 &&
   Module[{h0 = -3/10 + 2 I/7, Bn}, Bn = Bnum[h0, 2/h0]; Max[Abs[N[BhExpr /. {hbar -> h0, z -> 2/h0}, prec] - Bn]]/Max[Abs[Bn]] < 10^-45]];
chk["the exported expression B(nu, z) at nu = 1 equals B(hbar = 2/z, z) (1e-45 at z = -10/7 + i/7), and the exported det B equals Det of it",
  Module[{z0 = -10/7 + I/7, Ba, Bb}, Ba = N[BnuExpr /. {nu -> 1, z -> z0}, prec]; Bb = N[BhExpr /. {hbar -> 2/z0, z -> z0}, prec];
   Max[Abs[Ba - Bb]]/Max[Abs[Bb]] < 10^-45 && Abs[N[detOut /. {hbar -> 2/z0, z -> z0}, prec]/Det[Bb] - 1] < 10^-45]];
Global`pkgPut[{"rays" -> rays, "sectors" -> classNames, "ages" -> ages, "kOfRay" -> kOf, "qExp" -> qExp,
   "w" -> wOut, "Xi" -> XiOut, "Dk" -> Dk, "detXi" -> -49152 Sqrt[2], "detXi4" -> 128 Sqrt[2], "detXi6" -> 384, "detDkXi" -> -Sqrt[2]/1152,
   "BofHbarZ" -> BhExpr, "BofNuZ" -> BnuExpr, "detB" -> detOut, "detBofNuZ" -> (detOut /. hbar -> 2 nu/z),
   "Gdiag" -> (Gdiag[f1, f2] /. hb -> hbar), "XiInv" -> XiInvOut, "BinvOfHbarZ" -> BinvExpr, "OPsideMatrix" -> OPmat,
   "OPside" -> "B.GammaX = Pi^2/(z Gamma[-hbar]) DiagonalMatrix[Exp[I Pi hbar qExp]].Dk.Xi.DiagonalMatrix[1/S], S = {Sin[Pi hbar/2]^2, Sin[Pi (f1 + hbar/2)] Sin[Pi (f1 - hbar/2)] for the 7 twisted sectors}, GammaX as in work/eki/data/e7lg-frame.m (nu/z = hbar/2)",
   "note" -> "E7 matrix B (agent m6-B, workflow 6, 8 Oct 2026): rows = Part B rays {k,m} in the order of rays (ray mu = e^{i pi m/k} e^u on C_k, branch Lambda^h = e^{i pi h m} ((-1)^m Lambda)^h); columns = sectors (1, -1, [4], [3], [6], [8], [8'], [4']) = tau-columns (d/d tau_c, tau = M x).  B = Gamma(-hbar)^-1 D_q Dk Xi G with D_q = diag(q^qExp), q = e^{i pi hbar}, Dk = diag(1/(2k)), Xi rows (1, -w^[k,m]), w^[k,m]_c = (-1)^m iota^(k)_c(e^{i pi m/k}), G = Gdiag (rho = -hbar/2): B_{r,0} = q^m Gamma(rho)^2/(2k z Gamma(-hbar)), B_{r,c} = -q^m w_c Gamma(rho+f1) Gamma(rho+f2)/(2k Gamma(-hbar)).  BofHbarZ uses the symbols hbar, z; BofNuZ the symbols nu, z with hbar = 2 nu/z (as in e7lg-frame.m).  detB in hbar, z: -sqrt2 e^{25 pi i hbar} Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(1152 z Gamma(-hbar)^8), nonzero for Re hbar < 0.  Checked by m6B-exact.wls (exact) and m6B-num.wls (quadrature)."},
  dataDir <> "/B.m"];
Print["  written ", dataDir <> "/B.m", "   sha256 ", IntegerString[Global`pkgFileHash[dataDir <> "/B.m", "SHA256"], 16, 64]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
