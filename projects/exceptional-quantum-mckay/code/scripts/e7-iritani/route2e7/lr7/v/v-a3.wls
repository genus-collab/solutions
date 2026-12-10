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
(* v-a3.wls -- agent v, task 1: an independent numerical re-derivation of the corner integrals of the A3 model (and a regression for A1, A2),
   compared with a2's closed forms (E7LR/a2/e7-corner-integrals.m).
   METHOD (different from a2's NSolve + lambda-quadrature): the model lambda = (-1)^n v^n (1 - v) (n = 3: v^4 - v^3 = lambda) is integrated on the
   lines ell = u + i theta (u real) of the log-plane: a root x(u) is continued by Newton from node to node (Gauss-Legendre, 32 nodes), the
   integrand is e^{h ell} d log x/du, and the infinite ends are added EXACTLY from my own Lagrange-inversion Puiseux series:
     bottom, small labels: x = mu (1 - x)^{-1/n}, mu^n = (-1)^n lambda, log(x/mu) = sum_k a_k mu^k, a_k = (1/(n k)) [w^{k-1}] (1-w)^{-1-k/n};
     bottom, v1: x = 1 + z, z = (-1)^n lambda (1+z)^{-n}, log(1+z) = sum_k b_k ((-1)^n lambda)^k, b_k = (1/k) [w^{k-1}] (1+w)^{-n k - 1};
     top: x = nu (1 - 1/x)^{-1/(n+1)}, nu^{n+1} = (-1)^{n+1} lambda, log(x/nu) = sum_k c_k nu^{-k}, c_k = (1/((n+1) k)) [w^{k-1}] (1-w)^{k/(n+1) - 1};
   so that int e^{h ell} d log x over a half-line is a sum of terms e^{(h - k/m) ell}/(h - k/m) (finite part = analytic continuation in h).
   The labels: bottom v1 (near 1), v_{j+2} = y(mu_j) (n = 3: mu_j = e^{(ell + i pi (2j+1))/3}); top v^(k) = 1/4 + nu_k (1 + ..), nu_k = e^{(ell + 2 pi i k)/4}.
   Definitions as a2's REPORT section 4 (K_A3, K_A3^in, P_n[x]).
   Checks (tolerance 1e-30, at 50-digit working precision, six values of h): K_A3, K_A3^in, P_0[v1..v4], P_n[v_i] for n = 0..11 with the
   relabelling of the top labels, the relations and hairpins, the passage of every positive root of E7 at p6 (a2's passRootMod3); the
   regression A1, A2 (E6's lem:E6Icorner, a2's file).  Controls: G2 for G3; the lift of log lambda* without i pi; P_0[v2] with q^0;
   a2's relabelling shifted by one; the A3 passage formula of the n = 1 case used at n = 0. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
e7 = (Global`pkgVSP <> "/e7lr");
proj = Global`pkgVProj;
Print["v-a3.wls  ", DateString[]];
P = 50; KT = 120;   (* working precision, number of Puiseux terms *)
SetAttributes[withP, HoldRest]; withP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
gl = Module[{r = NIntegrate`GaussRuleData[32, P + 10]}, {r[[1]], r[[2]]}];

(* ---------------------------------------------------------------- Puiseux coefficients (exact rationals) ---------------------------------------------------------------- *)
aCo[n_, k_] := (1/(n k)) Binomial[k - 1 + k/n, k - 1];                     (* [w^{k-1}] (1-w)^{-1-k/n} = Binomial[k-1 + k/n, k-1] *)
bCo[n_, k_] := (1/k) Binomial[-n k - 1, k - 1];                            (* [w^{k-1}] (1+w)^{-n k - 1} *)
cCo[n_, k_] := (1/((n + 1) k)) (-1)^(k - 1) Binomial[k/(n + 1) - 1, k - 1];   (* [w^{k-1}] (1-w)^{k/(n+1) - 1} *)
(* exact checks of the three series against the model at a sample point (n = 3) *)
model[n_][x_] := (-1)^n x^n (1 - x);

(* label functions at a point ell (n generic): the bottom small label with phase index j (mu = e^{(ell + i pi (2j+1))/n}); v1; top label k *)
muOf[n_, ell_, j_] := Exp[(ell + I Pi (2 j + 1))/n];       (* mu^n = -e^ell; (-1)^n lambda = mu^n requires lambda = (-1)^{n+1} e^ell ... see note *)
(* For n = 3 the model is v^3(v-1) = lambda = e^ell, the small roots satisfy x^3 (1 - x) = -lambda = mu^3 with mu = e^{(ell + i pi (2j+1))/3}.
   In general x^n (1-x) = (-1)^n lambda; the small labels are x ~ ((-1)^n lambda)^{1/n}; we use a2's phases:
   n = 3: mu_j = e^{(ell + i pi (2j+1))/3};  n = 2: (v2, v3) ~ (+e^{ell/2}, -e^{ell/2});  n = 1: vs ~ -lambda = -e^ell. *)
smallMu[n_, ell_, j_] := Switch[n, 3, Exp[(ell + I Pi (2 j + 1))/3], 2, {1, -1}[[j + 1]] Exp[ell/2], 1, -Exp[ell]];
topNu[n_, ell_, k_] := Switch[n, 3, Exp[(ell + 2 Pi I k)/4], 2, Exp[(ell + I Pi (2 k + 1))/3], 1, {1, -1}[[k + 1]] Exp[ell/2]];
(* note for n = 2, 1: the top labels are v^(k) = 1/3 + e^{(ell + i pi (2k+1))/3}(..) and v+- = 1/2 +- e^{ell/2}(..): the series in nu below is for
   x = nu (1 - 1/x)^{-1/(n+1)}, i.e. x^{n+1}(1 - 1/x) = x^n (x - 1) = nu^{n+1}; with nu^{n+1} = (-1)^{n+1} lambda. *)
smallSeries[n_, mu_] := mu Exp[Sum[aCo[n, k] mu^k, {k, KT}]];
v1Series[n_, ell_] := Exp[Sum[bCo[n, k] ((-1)^(n + 1) Exp[ell])^k, {k, KT}]];       (* z = (-1)^{n+1} lambda (1+z)^{-n}: x^n (x - 1) = (-1)^{n+1}... *)
topSeries[n_, nu_] := nu Exp[Sum[cCo[n, k] nu^-k, {k, KT}]];

section["S0 the Puiseux series (exact coefficients) against the model at sample points"];
Module[{ell0 = -5 + 1/3 I, ellT = 3 + 1/5 I, n = 3, xs, xv, xt},
  withP[P, Module[{lam = Exp[SetPrecision[ell0, P]], lamT = Exp[SetPrecision[ellT, P]]},
     xs = Table[smallSeries[3, smallMu[3, SetPrecision[ell0, P], j]], {j, 0, 2}];
     xv = Exp[Sum[bCo[3, k] (lam)^k, {k, KT}]];
     xt = Table[topSeries[3, topNu[3, SetPrecision[ellT, P], k]], {k, 0, 3}];
     Print["  residuals of v^4 - v^3 - lambda: small ", e2 /@ (xs^4 - xs^3 - lam), "  v1 ", e2[xv^4 - xv^3 - lam], "  top ", e2 /@ (xt^4 - xt^3 - lamT)];
     chk["the bottom series (three small labels, v1) and the top series (four labels) solve v^4 - v^3 = lambda to 1e-40", Max[Abs[Join[xs^4 - xs^3 - lam, {xv^4 - xv^3 - lam}, xt^4 - xt^3 - lamT]]] < 10^-40]]]];

(* ---------------------------------------------------------------- the engine ---------------------------------------------------------------- *)
(* the polynomial of the model in x with lambda = e^ell: A3: x^4 - x^3 - lambda; A2: x^3 - x^2 + lambda; A1: x^2 - x - lambda *)
polyC[n_, lam_] := Switch[n, 3, {1, -1, 0, 0, -lam}, 2, {1, -1, 0, lam}, 1, {1, -1, -lam}];
horner[c_, z_] := Fold[#1 z + #2 &, 0, c]; polyD[c_] := Module[{m = Length[c] - 1}, Table[(m - k + 1) c[[k]], {k, 1, m}]];
newton[c_, z0_] := Module[{z = z0, dz, cd = polyD[c], it = 0}, While[it < 60, dz = horner[c, z]/horner[cd, z]; z -= dz; it++; If[Abs[dz] < 10^-(P - 4) Abs[z], Break[]]]; z];
(* integrate e^{h ell} dlog x along ell = u + i theta, u in [u1, u2], starting from the root x0 at u1; returns {integral (vector over hs), x at u2} *)
lineInt[n_, theta_, u1_, u2_, x0_, hs_, nPan_] := Module[{x = x0, uPrev = u1, acc = Table[0, {Length[hs]}], du = (u2 - u1)/nPan, a, b, uN, ell, lam, xp, dxdu, cs},
   Do[a = u1 + (ip - 1) du; b = a + du;
    Do[uN = a + du gl[[1, k]]; ell = uN + I theta; lam = Exp[ell];
     (* continue the root from uPrev to uN in small steps *)
     Module[{nsub = 4}, Do[Module[{us = uPrev + (uN - uPrev) s/nsub}, x = newton[polyC[n, Exp[us + I theta]], x]], {s, nsub}]];
     cs = polyC[n, lam];
     (* d x/du = -(dP/du)/P'(x), dP/du = -lam (A3, A1), +lam (A2) *)
     dxdu = -(Switch[n, 3, -lam, 2, lam, 1, -lam])/horner[polyD[cs], x];
     acc += du gl[[2, k]] Exp[hs ell] dxdu/x; uPrev = uN, {k, 32}], {ip, nPan}];
   x = Module[{xx = x}, Do[xx = newton[polyC[n, Exp[uPrev + (u2 - uPrev) s/4 + I theta]], xx], {s, 4}]; xx];
   {acc, x}];
(* tails: int_{-inf}^{u1} e^{h ell} dlog x for a small label (log x = log mu + sum a_k mu^k, mu = e^{(ell + i phi)/n}),
   for v1 (log x = sum b_k ((-1)^{n+1} lambda)^k), and int_{u2}^{inf} for a top label (log x = log nu + sum c_k nu^-k, nu = e^{(ell + i psi)/(n+1)}) *)
tailSmall[n_, ell1_, phi_, hs_] := Table[Exp[h ell1] (1/n)/h + Sum[aCo[n, k] (k/n) Exp[I k phi/n] Exp[(h + k/n) ell1]/(h + k/n), {k, KT}], {h, hs}];
tailV1[n_, ell1_, hs_] := Table[Sum[bCo[n, k] k ((-1)^(n + 1))^k Exp[(h + k) ell1]/(h + k), {k, KT}], {h, hs}];
tailTop[n_, ell2_, psi_, hs_] := Table[-Exp[h ell2] (1/(n + 1))/h + Sum[cCo[n, k] (-k/(n + 1)) Exp[-I k psi/(n + 1)] (-Exp[(h - k/(n + 1)) ell2]/(h - k/(n + 1))), {k, KT}], {h, hs}];
(* identify the top label of x at ell2: nearest of the top series values *)
topLabelOf[n_, ell2_, x_] := Module[{cands = Table[topSeries[n, topNu[n, ell2, k]], {k, 0, n}]}, First[Ordering[Abs[cands - x], 1]] - 1];

(* ---------------------------------------------------------------- closed forms (a2) ---------------------------------------------------------------- *)
a2d = Block[{$Context = "aTwo`", $ContextPath = {"System`"}}, Global`pkgGet[e7 <> "/a2/e7-corner-integrals.m"]];
cf[expr_, h_] := expr /. {aTwo`hh -> h, aTwo`q -> Exp[I Pi h]};
G3[h_] := Gamma[3 h] Gamma[-4 h]/Gamma[-h]; G2[h_] := Gamma[2 h] Gamma[-3 h]/Gamma[-h]; G1[h_] := Gamma[h] Gamma[-2 h]/Gamma[-h];
hs = SetPrecision[{-1/50 - I, -3/10 + I/5, -3/20, -2/5 + 7 I/10, -1/8 - 3 I/2, -9/20, -13/100 + 37 I/100}, P];
Print["  h values: ", N[hs, 4]];
rel[a_, b_] := Module[{d = a - b}, If[d == 0, 10^-Accuracy[d], Abs[d]]/Max[Abs[b], 10^-60]];   (* a difference that is an exact zero at working precision is reported by its accuracy bound *)

section["S1 the A3 integrals P_0[v1..v4] on the gap-0 line and P_n for n = 0..11; the top labels reached"];
u1 = Log[SetPrecision[27/256, P]] - 4; u2 = Log[SetPrecision[27/256, P]] + 6;    (* bottom series ratio e^{-4/3}, top e^{-6/4} *)
Pnum = Association[]; topReached = Association[];
withP[P, Do[
   (* v1 *)
   Module[{ell1 = u1 + 2 Pi I n, x0, li, top, tl},
    x0 = Exp[Sum[bCo[3, k] Exp[ell1]^k, {k, KT}]];
    li = lineInt[3, 2 Pi n, u1, u2, x0, hs, 12];
    top = topLabelOf[3, u2 + 2 Pi I n, li[[2]]];
    tl = tailTop[3, u2 + 2 Pi I n, 2 Pi top, hs];
    Pnum[{n, 1}] = li[[1]] + tl + tailV1[3, ell1, hs]; topReached[{n, 1}] = top];
   (* v_{j+2} *)
   Do[Module[{ell1 = u1 + 2 Pi I n, x0, li, top, tl, phi = Pi (2 j + 1)},
      x0 = smallSeries[3, Exp[(ell1 + I phi)/3]];
      li = lineInt[3, 2 Pi n, u1, u2, x0, hs, 12];
      top = topLabelOf[3, u2 + 2 Pi I n, li[[2]]];
      tl = tailTop[3, u2 + 2 Pi I n, 2 Pi top, hs];
      Pnum[{n, j + 2}] = li[[1]] + tl + tailSmall[3, ell1, phi, hs]; topReached[{n, j + 2}] = top], {j, 0, 2}],
   {n, 0, 11}]];
Print["  done", tm[]];
devP0 = Max[Flatten[Table[rel[Pnum[{0, i}][[ih]], cf[a2d["A3"]["P0"][{"v1", "v2", "v3", "v4"}[[i]]], hs[[ih]]]], {i, 4}, {ih, Length[hs]}]]];
Print["  P_0[v1..v4] against a2's closed forms: max relative deviation ", e2[devP0]];
chk["P_0[v1] = -(q^2+1+q^-2) G3, P_0[v2] = q^2 G3, P_0[v3] = G3, P_0[v4] = q^-2 G3 at seven h (to 1e-30)", devP0 < 10^-30];
devPn = Max[Flatten[Table[rel[Pnum[{n, i}][[ih]], cf[a2d["A3"]["PnExpr"] /. {aTwo`n -> n, aTwo`i -> i}, hs[[ih]]]], {n, 0, 11}, {i, 4}, {ih, Length[hs]}]]];
Print["  P_n[v_i], n = 0..11, against a2's P_n = q^{2n} P_0[sheet map]: max relative deviation ", e2[devPn]];
chk["P_n[v1] = q^{2n} P_0[v1], P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,3]+2}] for n = 0..11 (to 1e-30)", devPn < 10^-30];
relabOK = AllTrue[Flatten[Table[{n, i}, {n, 0, 11}, {i, 4}], 1], topReached[#] == (a2d["A3"]["relabelTopExpr"] /. {aTwo`n -> #[[1]], aTwo`i -> #[[2]]}) &];
Print["  top labels reached (n = 0..11, labels v1..v4): ", Table[Table[topReached[{n, i}], {i, 4}], {n, 0, 11}]];
chk["the top label reached by the root tracker equals a2's relabelling v1 -> v^(Mod[-n,4]), v_{j+2} -> v^(Mod[Mod[j+n,3]+1-n,4]) for n = 0..11", relabOK];
ctrl["the relabelling shifted by one gap (n+1 in a2's formula) disagrees with the tracker",
  ! AllTrue[Flatten[Table[{n, i}, {n, 0, 11}, {i, 4}], 1], topReached[#] == (a2d["A3"]["relabelTopExpr"] /. {aTwo`n -> #[[1]] + 1, aTwo`i -> #[[2]]}) &]];
ctrl["P_0[v2] with q^0 in place of q^2 disagrees", Min[Table[rel[Pnum[{0, 2}][[ih]], G3[hs[[ih]]]], {ih, Length[hs]}]] > 10^-10];
ctrl["P_0[v1] with G2 in place of G3 disagrees", Min[Table[rel[Pnum[{0, 1}][[ih]], -(Exp[2 Pi I hs[[ih]]] + 1 + Exp[-2 Pi I hs[[ih]]]) G2[hs[[ih]]]], {ih, Length[hs]}]] > 10^-10];
(* relative to the largest of the four values (run 1 used the absolute size, which |q|^{2n} up to 1e45 at h = -1/8 - 3i/2 makes meaningless) *)
sheetSum = Max[Flatten[Table[Module[{v = Table[Pnum[{n, i}][[ih]], {i, 4}], d}, d = Total[v]; If[d == 0, 10^-Accuracy[d], Abs[d]]/Max[Abs[v]]], {n, 0, 11}, {ih, Length[hs]}]]];
Print["  max over n, h of |sum_i P_n[v_i]| / max_i |P_n[v_i]| = ", e2[sheetSum]];
chk["the four sheets sum to 0 in every gap (sum_i P_n[v_i] = 0, dell has finite part 0; relative to the largest value, to 1e-30)", sheetSum < 10^-30];

section["S2 K_A3 and K_A3^in from their definitions"];
uStar = Log[SetPrecision[27/256, P]];
Knum = withP[P, Module[{w1 = SetPrecision[1/2, P], acc = Table[0, {Length[hs]}], xa, xb, uS, ell, lam, cs, dxa, dxb, top1, top2, li1, li2, u3 = uStar + 6},
    (* near u* use u = u* + w^2 (w in [0, w1]); the two roots of the double root 3/4 split as 3/4 +- sqrt((8/9)(lambda - lambdaStar)) *)
    (* the line: ell = u + i pi (lambda = -e^u), u from u* to u3, then the top tail *)
    Module[{a = 0, b = w1, wN, wPrev = 0, xa0, xb0},
     Do[wN = a + (b - a) gl[[1, k]]; uS = uStar + wN^2; ell = uS + I Pi; lam = Exp[ell];
      If[k == 1,
       Module[{d = Sqrt[(8/9) (lam - (-27/256))]}, xa = newton[polyC[3, lam], 3/4 + d]; xb = newton[polyC[3, lam], 3/4 - d];
        If[Im[xa] < 0, {xa, xb} = {xb, xa}]],
       Module[{}, Do[Module[{ws = wPrev + (wN - wPrev) s/4}, xa = newton[polyC[3, Exp[uStar + ws^2 + I Pi]], xa]; xb = newton[polyC[3, Exp[uStar + ws^2 + I Pi]], xb]], {s, 4}]]];
      cs = polyC[3, lam];
      dxa = lam/horner[polyD[cs], xa]; dxb = lam/horner[polyD[cs], xb];
      acc += (b - a) gl[[2, k]] Exp[hs ell] (dxa/xa - dxb/xb) 2 wN; wPrev = wN, {k, 32}];
     {li1, li2} = {lineInt[3, Pi, uStar + w1^2, u3, newton[polyC[3, Exp[uStar + w1^2 + I Pi]], xa], hs, 10], lineInt[3, Pi, uStar + w1^2, u3, newton[polyC[3, Exp[uStar + w1^2 + I Pi]], xb], hs, 10]};
     top1 = topLabelOf[3, u3 + I Pi, li1[[2]]]; top2 = topLabelOf[3, u3 + I Pi, li2[[2]]];
     acc += li1[[1]] - li2[[1]] + tailTop[3, u3 + I Pi, 2 Pi top1, hs] - tailTop[3, u3 + I Pi, 2 Pi top2, hs];   (* nu_k = e^{(ell + 2 pi i k)/4}, ell incl. i pi *)
     <|"K" -> acc, "tops" -> {top1, top2}|>]]];
Print["  K_A3: va, vb reach the top labels ", Knum["tops"], tm[]];
devK = Max[Table[rel[Knum["K"][[ih]], cf[a2d["A3"]["K"], hs[[ih]]]], {ih, Length[hs]}]];
Print["  K_A3 against (q^4 - q^-2) G3: max relative deviation ", e2[devK]];
chk["K_A3 = (q^4 - q^-2) G3 at seven h (to 1e-30)", devK < 10^-30];
(* K^in: FP int_{s=1}^{0}: ell = u + i pi, u from u* down to -infinity; va -> v1 (in (3/4,1)), vb -> the small root in (0, 3/4) *)
Kin = withP[P, Module[{w1 = SetPrecision[1/2, P], acc = Table[0, {Length[hs]}], xa, xb, wPrev = 0, wN, uS, ell, lam, cs, dxa, dxb, liA, liB, u0 = uStar - 6, tA, tB, a = 0, b},
    b = w1;
    Do[wN = a + (b - a) gl[[1, k]]; uS = uStar - wN^2; ell = uS + I Pi; lam = Exp[ell];
     If[k == 1,
      Module[{d = Sqrt[(8/9) (lam - (-27/256))]}, xa = newton[polyC[3, lam], 3/4 + d]; xb = newton[polyC[3, lam], 3/4 - d];
       If[Re[xa] < Re[xb], {xa, xb} = {xb, xa}]],
      Do[Module[{ws = wPrev + (wN - wPrev) s/4}, xa = newton[polyC[3, Exp[uStar - ws^2 + I Pi]], xa]; xb = newton[polyC[3, Exp[uStar - ws^2 + I Pi]], xb]], {s, 4}]];
     cs = polyC[3, lam]; dxa = lam/horner[polyD[cs], xa]; dxb = lam/horner[polyD[cs], xb];
     (* the integral from s = 1 to 0 runs from u* to -inf: d ell = -2 w dw *)
     acc += (b - a) gl[[2, k]] Exp[hs ell] (dxa/xa - dxb/xb) (-2 wN); wPrev = wN, {k, 32}];
    (* continue va, vb from the last node to the junction u* - w1^2 exactly *)
    Do[Module[{ws = wPrev + (w1 - wPrev) s/4}, xa = newton[polyC[3, Exp[uStar - ws^2 + I Pi]], xa]; xb = newton[polyC[3, Exp[uStar - ws^2 + I Pi]], xb]], {s, 4}];
    (* from u* - w1^2 down to u0: integrate upward and subtract *)
    liA = lineInt[3, Pi, u0, uStar - w1^2, Exp[Sum[bCo[3, k] Exp[u0 + I Pi]^k, {k, KT}]], hs, 10];
    liB = lineInt[3, Pi, u0, uStar - w1^2, smallSeries[3, Exp[(u0 + I Pi + I Pi (2 2 + 1))/3]], hs, 10];
    tA = tailV1[3, u0 + I Pi, hs]; tB = tailSmall[3, u0 + I Pi, Pi (2 2 + 1), hs];
    <|"Kin" -> acc - (liA[[1]] + tA) + (liB[[1]] + tB), "matchA" -> N[Abs[liA[[2]] - xa], 6], "matchB" -> N[Abs[liB[[2]] - xb], 6]|>]];
Print["  K_A3^in: the bottom labels v1 and v4 continued up to u* - 1/4 land on va, vb with |difference| ", Kin["matchA"], ", ", Kin["matchB"]];
chk["K_A3^in: va continues to the bottom label v1 and vb to v4 (j = 2, mu real positive on Im ell = pi)", Kin["matchA"] < 10^-30 && Kin["matchB"] < 10^-30];
devKin = Max[Table[rel[Kin["Kin"][[ih]], cf[a2d["A3"]["Kin"], hs[[ih]]]], {ih, Length[hs]}]];
Print["  K_A3^in against (q^4 + q^2 + 1 + q^-2) G3: max relative deviation ", e2[devKin]];
chk["K_A3^in = (q^4 + q^2 + 1 + q^-2) G3 at seven h (to 1e-30)", devKin < 10^-30];
ctrl["K_A3 with the lift log lambda* = log(27/256) - i pi (q^-2 times the value) disagrees", Min[Table[rel[Knum["K"][[ih]] Exp[-2 Pi I hs[[ih]]], cf[a2d["A3"]["K"], hs[[ih]]]], {ih, Length[hs]}]] > 10^-10];
ctrl["K_A3 against (q^4 - q^-2) G2 (a wrong Gamma ratio) disagrees", Min[Table[rel[Knum["K"][[ih]], (Exp[4 Pi I hs[[ih]]] - Exp[-2 Pi I hs[[ih]]]) G2[hs[[ih]]]], {ih, Length[hs]}]] > 10^-10];

section["S3 relations, hairpins and the passage of every positive root of E7 at p6"];
qf[h_] := Exp[I Pi h];
relOK = Max[Flatten[Table[{
      rel[Pnum[{0, 1}][[ih]] - Pnum[{0, 4}][[ih]], Knum["K"][[ih]] - Kin["Kin"][[ih]]],
      rel[Pnum[{0, 1}][[ih]] - Pnum[{0, 2}][[ih]], -qf[hs[[ih]]]^-2 (Knum["K"][[ih]] + Kin["Kin"][[ih]])]}, {ih, Length[hs]}]]];
chk["P_0[v1] - P_0[v4] = K - K^in and P_0[v1] - P_0[v2] = -q^-2 (K + K^in) (numerical values; to 1e-30)", relOK < 10^-30];
hairOK = Max[Flatten[Table[Module[{q = qf[hs[[ih]]], K = Knum["K"][[ih]], d},
      d = Table[Pnum[{k + 1, i}][[ih]] - Pnum[{k, i}][[ih]], {i, 4}];
      {rel[d[[1]], -q^(2 k) K], rel[d[[Mod[2 - k, 3] + 2]], q^(2 k) K], Abs[d[[Mod[2 - k + 1, 3] + 2]]]/Abs[q^(2 k) K], Abs[d[[Mod[2 - k + 2, 3] + 2]]]/Abs[q^(2 k) K]}], {k, 0, 10}, {ih, Length[hs]}]]];
Print["  hairpins: max deviation relative to q^{2k} K: ", e2[hairOK]];
chk["hairpins (P_{k+1} - P_k)[v1] = -q^{2k} K, = +q^{2k} K on v_{Mod[2-k,3]+2}, 0 on the other two small labels (k = 0..10; to 1e-30)", hairOK < 10^-30];
gd = Association[Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"]]; Cart = gd["Cart"]; posR = gd["posRoots"];
passFormula[n_, a_, b_, c_, h_] := Module[{q = qf[h]}, -q^(2 n) G3[h] Sum[{a, a + b, a + b + c}[[j + 1]] q^(2 - 2 Mod[j + n, 3]), {j, 0, 2}]];
passOK = Max[Flatten[Table[Module[{a = g . Cart . UnitVector[7, 6], b = g . Cart . UnitVector[7, 5], c = g . Cart . UnitVector[7, 4], cc, num},
       cc = {(3 a + 2 b + c)/4, (-a + 2 b + c)/4, (-a - 2 b + c)/4, -(a + 2 b + 3 c)/4};
       num = Sum[cc[[i]] Pnum[{n, i}][[ih]], {i, 4}];
       If[a == 0 && b == 0 && c == 0, Abs[num]/Abs[qf[hs[[ih]]]^(2 n) G3[hs[[ih]]]], Abs[num - passFormula[n, a, b, c, hs[[ih]]]]/Abs[qf[hs[[ih]]]^(2 n) G3[hs[[ih]]]]]], {g, posR}, {n, 0, 11}, {ih, {1, 2, 4}}]]];
Print["  passages: max deviation relative to q^{2n} G3: ", e2[passOK]];
chk["the passage of every positive root of E7 at p6 in the gap n (n = 0..11) is -q^{2n} G3 sum_j m_{j+1} q^{2-2Mod[j+n,3]}, m = (a, a+b, a+b+c) (to 1e-30)", passOK < 10^-30];
(* alpha_6: (a, b, c) = (2, -1, 0), coefficients (1, -1, 0, 0), m = (2, 1, 1): the n = 1 bracket differs from the n = 0 one *)
ctrl["the n = 1 formula used in the gap 0 fails for alpha_6", Module[{num = Pnum[{0, 1}][[2]] - Pnum[{0, 2}][[2]]},
   Abs[num - passFormula[1, 2, -1, 0, hs[[2]]]/qf[hs[[2]]]^2]/Abs[G3[hs[[2]]]] > 10^-10]];

section["S4 regression: the A2 and A1 models (E6's corner integrals, a2's file) with the same engine"];
Module[{n = 2, us1, us2, res = {}, dev2},
  us1 = Log[SetPrecision[4/27, P]] - 4; us2 = Log[SetPrecision[4/27, P]] + 5;
  withP[P, Do[Module[{theta = Pi (2 m + 1), ell1 = us1 + I Pi (2 m + 1), li, top, x0},
      (* v1 *)
      x0 = Exp[Sum[bCo[2, k] (-Exp[ell1])^k, {k, KT}]];
      li = lineInt[2, theta, us1, us2, x0, hs, 12]; top = topLabelOf[2, us2 + I theta, li[[2]]];
      AppendTo[res, {m, 1, li[[1]] + tailTop[2, us2 + I theta, Pi (2 top + 1), hs] + tailV1[2, ell1, hs], top}];
      Do[Module[{x0s = smallSeries[2, {1, -1}[[j + 1]] Exp[ell1/2]], li2, top2},
         li2 = lineInt[2, theta, us1, us2, x0s, hs, 12]; top2 = topLabelOf[2, us2 + I theta, li2[[2]]];
         AppendTo[res, {m, j + 2, li2[[1]] + tailTop[2, us2 + I theta, Pi (2 top2 + 1), hs] + Table[Exp[hh ell1] (1/2)/hh + Sum[aCo[2, k] (k/2) If[j == 0, 1, (-1)^k] Exp[(hh + k/2) ell1]/(hh + k/2), {k, KT}], {hh, hs}], top2}]], {j, 0, 1}]], {m, 0, 5}]];
  dev2 = Max[Flatten[Table[Module[{m = r[[1]], i = r[[2]], expect},
       expect = Table[Exp[2 Pi I m hh] cf[a2d["A2"]["P0"][If[i == 1, "v1", If[EvenQ[m], {"v2", "v3"}[[i - 1]], {"v3", "v2"}[[i - 1]]]]], hh], {hh, hs}];
       rel[#[[1]], #[[2]]] & /@ Transpose[{r[[3]], expect}]], {r, res}]]];
  Print["  A2: P_m[v_i], m = 0..5, against q^{2m} P_0[sheet] (a2/E6): max relative deviation ", e2[dev2], "; top labels reached ", {#[[1]], #[[2]], #[[4]]} & /@ res];
  chk["A2 regression: P_m[v1] = q^{2m} P_0[v1], P_m[v2], P_m[v3] = q^{2m} P_0[v2 or v3] (exchanged for odd m), m = 0..5 (to 1e-30)", dev2 < 10^-30];
  chk["A2 regression: top labels v1 -> v^(2-m), (v2, v3) -> (v^(-m), v^(1-m)) (m even), (v^(1-m), v^(-m)) (m odd) (mod 3)",
   AllTrue[res, #[[4]] == Mod[If[#[[2]] == 1, 2 - #[[1]], If[EvenQ[#[[1]]], {-#[[1]], 1 - #[[1]]}[[#[[2]] - 1]], {1 - #[[1]], -#[[1]]}[[#[[2]] - 1]]]], 3] &]]];
Module[{n = 1, us1, us2, res = {}, dev1},
  us1 = Log[SetPrecision[1/4, P]] - 4; us2 = Log[SetPrecision[1/4, P]] + 5;
  withP[P, Do[Module[{theta = 2 Pi m, ell1 = us1 + 2 Pi I m, li, top, x0},
      x0 = Exp[Sum[bCo[1, k] Exp[ell1]^k, {k, KT}]];
      li = lineInt[1, theta, us1, us2, x0, hs, 12]; top = topLabelOf[1, us2 + I theta, li[[2]]];
      AppendTo[res, {m, li[[1]] + tailTop[1, us2 + I theta, 2 Pi top, hs] + tailV1[1, ell1, hs], top}]], {m, 0, 3}]];
  dev1 = Max[Flatten[Table[rel[r[[2]][[ih]], Exp[2 Pi I r[[1]] hs[[ih]]] (-G1[hs[[ih]]])], {r, res}, {ih, Length[hs]}]]];
  Print["  A1: P_m[vL] (form dlog v), m = 0..3, against -q^{2m} G1: max relative deviation ", e2[dev1], "; top labels (0 = v+, 1 = v-) ", {#[[1]], #[[3]]} & /@ res];
  chk["A1 regression: P_m[vL] = -q^{2m} G1 and vL -> v+ (m even), v- (m odd) (to 1e-30)", dev1 < 10^-30 && AllTrue[res, #[[3]] == Mod[#[[1]], 2] &]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
