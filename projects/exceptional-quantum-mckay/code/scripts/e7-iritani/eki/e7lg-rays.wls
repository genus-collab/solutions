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
(* e7lg-rays.wls (v2) : Part B for E7 -- the orbifold-point Jacobian of eight ray periods on the rational components of the E7 curve.
   The curve (eq:E7P): P(mu, Lambda; u) = P_file(lambda = -Lambda; u), degree 3 in Lambda, 56 in mu (data/e7lg/curveE7-raw.m); lem:E7shift in the form
   P(mu, Lambda; u) = P(mu, 0; u_3 -> u_3 - Lambda).  At the orbifold point u = W(xi) = (-2, 3, -3, 0, 1, 0, 0) (eq:E7P0):
   P = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k = 4, 6, 12} C_k,  C_k: Lambda = mu^k + mu^-k.
   RAYS: R_{k,m} = {mu = e^{i pi m/k} e^u, u real} on C_k (Lambda = (-1)^m 2 cosh ku), k in {4, 6, 12}, m = 0..2k-1, continued to tau != 0 as the nearby
   root; branch Lambda^h := e^{i pi h m} ((-1)^m Lambda)^h.  At a special point (u = 0 a collision of C_k with another component or a vertical line)
   the ray is detoured along the semicircle |u| = r_k = 6/(5k) above u = 0 (the zeros of Lambda_{C_k} nearest to u = 0 are at u = +-i pi/(2k),
   outside: k r_k = 6/5 < pi/2, so the tau = 0 integrand h Lambda^{h-1} iota is analytic inside and the closed forms are unchanged).
   WHY SEVERAL COMPONENTS (found in run 1, log e7lg-rays-v1-partial.log): on C_12 the insertion iota_[4'] vanishes identically, so no ray on C_12 has
   a [4']-derivative; and a CLEAN ray's row of B is its value times a vector fixed by its branch (master identity), so clean rays span only as many
   directions as branches.  The eight rays are chosen greedily (best smallest singular value of the normalised rows) among all rays of C_4, C_6, C_12.
   S1  the insertions on the three components (Laurent polynomials, |n| = k (1 - 2 f_1(c))), the census of the critical points mu^{2k} = 1 of each
       component (collision or not, read-off);  S2 closed forms and the choice;  S3 numerics: Pi(0) against the closed form and central differences
       in u = W(xi) +- eps L_W e_c for the chosen rays (the O(eps^2) terms of u(tau) cancel), both detour sides on one special ray.
   Writes data/e7lg-rays.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; pkgData = (Global`TCProj <> "/scripts/data");
args = Rest[$ScriptCommandLine];
nuV = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7]; hV = 2 nuV/zV;
Print["e7lg-rays.wls   ", DateString[], "   nu = ", nuV, ", z = ", zV, ", h = ", N[hV, 6]];
gd = Global`pkgGet[pkgData <> "/e7/e7-group-data.m"];
{irrNames, classNames, ages, wch, M} = {"irrNames", "classNames", "ages", "wch", "Mmat"} /. gd;
wN = Exp[2 Pi I/48]; toC[e_] := Expand[e /. w -> wN];
Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = classNames[[2 ;; 8]]; fage = ages[[2 ;; 8, 1]];
raw = Global`pkgGet[pkgData <> "/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
chk["P has degree 3 in Lambda and 56 in mu", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56];
chk["lem:E7shift: P(mu, Lambda; u) = P(mu, 0; u_3 -> u_3 - Lambda)", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] - Lam)] === 0];
ctrl["the opposite shift u_3 -> u_3 + Lambda does not reproduce P", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] + Lam)] =!= 0];
sub0 = Thread[uS -> Wxi];
P0 = Expand[PL /. sub0];
ref = (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4 Product[1 - Lam mu^k + mu^(2 k), {k, {4, 6, 12}}];
chk["eq:E7P0: P|_{tau=0} = (mu-1)^2 (mu+1)^2 (mu^2+1)^4 prod_{k=4,6,12} (1 - Lambda mu^k + mu^{2k}) exactly", Expand[P0 - ref] === 0];
ks = {4, 6, 12};

(* ============================== S1  insertions and census ============================== *)
section["S1  the insertions on C_4, C_6, C_12 and the census of their critical points"];
dPtau = Table[Expand[Sum[(D[PL, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPLam = D[P0, Lam];
laurentQ[e_] := Module[{t = Together[e]}, PolynomialQ[Numerator[t], mu] && MatchQ[Denominator[t], 1 | mu^_. | _Integer | _Integer mu^_.]];
ins = Association[Table[k -> Table[Together[(-dPtau[[c]]/dPLam) /. Lam -> mu^k + mu^-k], {c, 7}], {k, ks}]];
iotaB = Association[Table[k -> Table[Module[{e = Expand[ins[k][[c]]]}, Select[Table[{n, Coefficient[e mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]], {c, 7}], {k, ks}]];
Do[Print["  C_", k, ": ", Table[secN[[c]] -> Expand[ins[k][[c]]], {c, 7}]], {k, ks}];
chk["on every component every insertion is a Laurent polynomial, iota_[-1] = 1, and the exponents are |n| = k (1 - 2 f_1(c)) where nonzero",
  And @@ Flatten[Table[laurentQ[ins[k][[c]]] && (iotaB[k][[c]] === {} || Union[Abs[iotaB[k][[c, All, 1]]]] === {k (1 - 2 fage[[c]])}), {k, ks}, {c, 7}]] &&
   And @@ Table[Expand[ins[k][[1]]] === 1, {k, ks}]];
zeroSec = Table[k -> secN[[Select[Range[7], iotaB[k][[#]] === {} &]]], {k, ks}];
Print["  sectors with a vanishing insertion: ", zeroSec];
chk["the [4']-insertion vanishes on C_12 (the reason why rays on C_12 alone cannot give a basis)", iotaB[12][[7]] === {}];
wchN = N[toC[wch], 30];
census = Association[Table[k -> Table[Module[{m0 = Exp[I Pi m/k], L0 = (-1)^m 2, cof, coll, ro, match},
      cof = Together[P0/(1 - Lam mu^k + mu^(2 k))]; coll = Chop[N[cof /. {mu -> m0, Lam -> L0}, 40], 10^-25] == 0;
      ro = Table[N[2 (ins[k][[c]] /. mu -> m0)/L0, 30], {c, 7}];
      match = Select[Range[8], Max[Abs[ro - wchN[[#, 2 ;; 8]]]] < 10^-20 &];
      {m, coll, If[match === {}, "none", irrNames[[First[match]]]]}], {m, 0, 2 k - 1}], {k, ks}]];
Do[Print["  C_", k, ": clean ", Select[census[k], ! #[[2]] &][[All, {1, 3}]], ";  special (collision) m = ", Select[census[k], #[[2]] &][[All, 1]]], {k, ks}];
chk["the clean points agree with eq:E7clean: on C_12 branches 2, 2', 2'' (twelve points), on C_6 branch 4",
  Sort[Union[Select[census[12], ! #[[2]] &][[All, 3]]]] === Sort[{"2", "2'", "2''"}] && Length[Select[census[12], ! #[[2]] &]] == 12 && Union[Select[census[6], ! #[[2]] &][[All, 3]]] === {"4"}];

(* ============================== S2  closed forms and the choice ============================== *)
section["S2  closed forms and the choice of eight rays among the rays of C_4, C_6, C_12"];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[k_, m_, h_] := Exp[I Pi h m] Gf[-h, 0]/k;
dPi[k_, m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, iotaB[k][[c]]}]/k;
Brow[k_, m_, h_, z_] := N[Join[{P0cf[k, m, h]/z}, Table[dPi[k, m, c, h], {c, 7}]], 40];
cands = Flatten[Table[{k, m}, {k, ks}, {m, 0, 2 k - 1}], 1];
rowN = Association[Table[r -> N[Brow[r[[1]], r[[2]], hV, zV]], {r, cands}]];
Print["  rank of all rows: C_12 alone ", MatrixRank[Table[rowN[{12, m}], {m, 0, 23}], Tolerance -> 10^-10], ", C_6 alone ", MatrixRank[Table[rowN[{6, m}], {m, 0, 11}], Tolerance -> 10^-10],
  ", C_4 alone ", MatrixRank[Table[rowN[{4, m}], {m, 0, 7}], Tolerance -> 10^-10], ", all ", MatrixRank[Values[rowN], Tolerance -> 10^-10]];
Print["  rank of the clean rows of C_12: ", MatrixRank[Table[rowN[{12, c[[1]]}], {c, Select[census[12], ! #[[2]] &]}], Tolerance -> 10^-10], " (= the number of branches read off there)"];
normRow[v_] := v/Norm[v];
(* [pkg] pair rays-pin (user decision of 8 Oct 2026, option A'): the greedy choice of the original line meets exact ties at steps 1, 2, 3, 5, 7
   and 8, which machine rounding broke (differently on the laptop and on the desktop at step 8).  The eight rays of the certified chain are
   pinned (taken from cands through MaximalBy as before, so that chosen is the same expression, packed elements included: Put wraps
   packed and unpacked lists differently), and a check at the end of the script (pair
   rays-pin-check) verifies from the 40-digit rows that they are a greedy choice up to exact ties.  The original line chose greedily, at each
   of the 8 steps, First[MaximalBy[remaining rays, smallest singular value of the normalised machine-precision rows]]. *)
pinRays = {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}};
chosen = Module[{sel = {}, rest = cands, best}, Do[best = First[MaximalBy[rest, If[# === pinRays[[i]], 1, 0] &]];
    AppendTo[sel, best]; rest = DeleteCases[rest, best], {i, 8}]; sel];
Bcl = Table[Brow[r[[1]], r[[2]], hV, zV], {r, chosen}];
isSpecial[r_] := census[r[[1]]][[r[[2]] + 1, 2]];
Print["  chosen rays {k, m}: ", chosen, ";  special (detoured): ", Select[chosen, isSpecial], ";  condition ", sf[Module[{sv = SingularValueList[normRow /@ N[Bcl]]}, Min[sv]/Max[sv]]], ";  |det B| = ", sf[Abs[Det[Bcl]]]];
chk["the chosen eight rays give an invertible B", Abs[Det[Bcl]] > 10^-20 && MatrixRank[normRow /@ N[Bcl], Tolerance -> 10^-10] == 8];


(* ============================== S3  numerics (v3: one ray per kernel) ============================== *)
(* 3rd argument = mode: "closed" (no numerics; writes data/e7lg-rays.m for Part K), an index i in 1..8 (the numerics of the i-th chosen ray; writes
   data/e7lg-rays-num<i>.m), or "all" (every chosen ray in sequence, then the data file).  Changes from v2 (log e7lg-rays-v2-partial.log): central
   differences with eps = 1e-8 (truncation ~ eps^2), 40-digit quadrature with PrecisionGoal 28, a precision-safe Newton step (the coefficients of the
   curve lose digits by cancellation at |mu| far from 1; the iterate is kept at fixed precision; the first-order forward error of the root
   (from the accuracies of the coefficients) is propagated to the integrand and its maximum along the contours is printed and checked), the detour-side check on EVERY detoured ray, and a per-ray insertion-swap control (the
   v2 control used the [3]- and [6]-insertions of the first ray, both zero on C_4: vacuous). *)
mode = If[Length[args] >= 3, StringTrim[args[[3]]], "all"];
raysNum = Which[mode === "closed", {}, mode === "all", Range[Length[chosen]], True, {ToExpression[mode]}];
section["S3  numerics (mode " <> mode <> ": rays " <> ToString[chosen[[raysNum]]] <> ")"];
chk["non-vacuity of the closed forms: every sector has a derivative of order |h Pi(0)| on at least one chosen ray",
  And @@ Table[Max[Table[Abs[dPi[r[[1]], r[[2]], c, hV]]/Abs[hV P0cf[r[[1]], r[[2]], hV]], {r, chosen}]] > 10^-3, {c, 7}]];
hp = 90; wp = 40; epsD = 10^-8; maxErr = 0;
coefsAt[uv_] := Module[{Pu = Expand[PL /. Thread[uS -> uv]]}, Table[CoefficientList[Coefficient[Pu, Lam, j], mu, 57], {j, 0, 3}]];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a0 = Table[horner[cf[[j + 1]], m], {j, 0, 3}], a, L, dL, it = 0},
   a = SetPrecision[a0, hp]; L = SetPrecision[L0, hp];
   While[it < 40, dL = (a[[1]] + a[[2]] L + a[[3]] L^2 + a[[4]] L^3)/(a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2); L = SetPrecision[L - dL, hp]; it++;
     If[Abs[dL] < 10^-(hp - 10) Abs[L], Break[]]];
   lastRel = Sum[10^-Accuracy[a0[[j + 1]]] Abs[L]^j, {j, 0, 3}]/(Abs[a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2] Abs[L]);   (* first-order forward error of the root from the accuracies of the coefficients *)
   L];
lgk[k_, u_] := If[Re[u] <= 0, -k u + Log[1 + Exp[2 k u]], k u + Log[1 + Exp[-2 k u]]];
integrand[k_, m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = SetPrecision[Exp[I Pi m/k], hp] Exp[u1]; L = rootNear[cf, mm, mm^k + mm^-k];
   Module[{val = N[Exp[I Pi h m] Exp[h (lgk[k, u1] + Log[(-1)^m L/(2 Cosh[k u1])])], wp + 10]}, maxErr = Max[maxErr, Abs[val] (Abs[h] lastRel + 10^-(wp + 10))]; val]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 28, AccuracyGoal -> 50, MaxRecursion -> 30};
PiRay[{k_, m_}, cf_, h_, side_: 1] := Module[{f = integrand[k, m, cf, h], U = Ceiling[100/(13/10 k)], r = 6/(5 k)},
   If[! census[k][[m + 1, 2]], NIntegrate[f[x], {x, -U, 0, U}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -U, -r}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, r, U}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[r Exp[I side ph]] I side r Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
secs[t0_] := "  [" <> ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s]";
If[raysNum =!= {},
  cf0 = coefsAt[Wxi];
  cfPM = Table[{coefsAt[Wxi + epsD LW[[All, c]]], coefsAt[Wxi - epsD LW[[All, c]]]}, {c, 7}];
  Print["  curve coefficients at the fourteen perturbed points built", tm[]];
  If[MemberQ[raysNum, 1], Module[{cl = First[Select[census[12], ! #[[2]] &]], r, v, t0 = AbsoluteTime[]},
     r = {12, cl[[1]]}; maxErr = 0; v = PiRay[r, cf0, hV];
     Print["  clean ray ", r, ": |Pi(0)/closed form - 1| = ", sf[Abs[v/P0cf[12, r[[2]], hV] - 1]], ", max absolute error of the integrand values ", sf[maxErr], secs[t0]];
     chk["the clean ray " <> ToString[r] <> ": Pi(0) = e^{i pi h m} G(-h, 0)/k to 1e-24", Abs[v/P0cf[12, r[[2]], hV] - 1] < 10^-24];
     ctrl["with the phase e^{-i pi h m} the value of the clean ray " <> ToString[r] <> " does not match", Abs[v/(Exp[-I Pi hV r[[2]]] Gf[-hV, 0]/12) - 1] > 10^-3]]];
  numRes = Table[Module[{r = chosen[[i]], k, m, spc, v0, e0, rows, devs = {}, t0 = AbsoluteTime[], hP0, lab},
     {k, m} = r; spc = isSpecial[r]; maxErr = 0; lab = "ray " <> ToString[r] <> ": ";
     v0 = PiRay[r, cf0, hV]; e0 = Abs[v0/P0cf[k, m, hV] - 1]; hP0 = Abs[hV P0cf[k, m, hV]];
     Print["  ray ", r, If[spc, " (detoured above)", " (clean)"], ": |Pi(0)/closed form - 1| = ", sf[e0], secs[t0]];
     chk[lab <> "Pi(0) = e^{i pi h m} G(-h, 0)/k to 1e-24", e0 < 10^-24];
     rows = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV], pm = PiRay[r, cfPM[[c, 2]], hV], cd, cf = dPi[k, m, c, hV]}, cd = (pp - pm)/(2 epsD); {cd, cf, Abs[cd - cf]/hP0}], {c, 7}];
     Print["  ray ", r, ": |central difference - closed form|/|h Pi(0)| per sector ", sf /@ rows[[All, 3]], ";  |closed form|/|h Pi(0)| ", sf /@ (Abs[rows[[All, 2]]]/hP0), secs[t0]];
     chk[lab <> "the central differences equal the closed-form derivatives in all seven sectors to 1e-10 of |h Pi(0)|", Max[rows[[All, 3]]] < 10^-10];
     Module[{c1 = First[Ordering[-Abs[rows[[All, 2]]], 1]], c2},
       c2 = SelectFirst[Range[7], Abs[rows[[#, 2]] - rows[[c1, 2]]] > 10^-3 hP0 &];
       ctrl[lab <> "the closed form of the largest sector replaced by that of another sector does not match the central difference",
         ! MissingQ[c2] && Abs[rows[[c1, 1]] - rows[[c2, 2]]] > 10^-3 hP0]];
     If[spc,
       devs = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV, -1], pm = PiRay[r, cfPM[[c, 2]], hV, -1]}, Abs[(pp - pm)/(2 epsD) - rows[[c, 2]]]/hP0], {c, 7}];
       Print["  ray ", r, " detoured BELOW: deviations ", sf /@ devs, secs[t0]];
       chk[lab <> "detoured below, the same derivatives to 1e-10 (the detour side is invisible at first order)", Max[devs] < 10^-10]];
     Print["  ray ", r, ": max absolute error of the integrand values along all contours ", sf[maxErr], " = ", sf[maxErr/hP0], " |h Pi(0)|"];
     chk[lab <> "the integrand values (significance arithmetic) carry absolute errors below 1e-32 |h Pi(0)| along every contour", maxErr < 10^-32 hP0];
     {r, v0, rows, devs}], {i, raysNum}];
  If[mode =!= "all", Global`pkgPut[{"mode" -> mode, "numRes" -> numRes, "h" -> hV, "epsD" -> epsD}, dataDir <> "/e7lg-rays-num" <> mode <> ".m"]]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 8]] . MN], {i, 8}];
If[mode === "closed" || mode === "all",
  Global`pkgPut[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "census" -> Normal[census], "iotaB" -> Normal[iotaB], "Bclosed" -> Bcl, "BclosedX" -> BclX,
     "recipe" -> "row {k, m}: {e^{i pi h m} G(-h,0)/(k z), h e^{i pi (h-1) m} sum_n a^(k)_{c,n} e^{i pi n m/k} G(1-h, n/k)/k for the 7 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iotaB[k][[c]] = {{n, a}}",
     "note" -> "Part B for E7 (v3): rays R_{k,m} = {e^{i pi m/k} e^u} on C_k (k = 4, 6, 12), branch e^{i pi h m} ((-1)^m Lambda)^h, special rays detoured above along |u| = 6/(5k); numerics per ray in e7lg-rays-num<i>.m"},
    dataDir <> "/e7lg-rays.m"]];
(* [pkg] pair rays-pin-check: the pinned rays are a greedy choice up to exact ties (placed here, after every output is written, because
   evaluating the 40-digit rows of all candidates earlier changes the trailing digits of the stored rows) *)
row40 = Association[Table[r -> Brow[r[[1]], r[[2]], hV, zV], {r, cands}]];
score40[sel_, r_] := Module[{sv = SingularValueList[normRow /@ Table[row40[x], {x, Append[sel, r]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]];
adm40 = Table[Module[{sel = Take[pinRays, i - 1]}, {score40[sel, pinRays[[i]]], Max[score40[sel, #] & /@ DeleteCases[cands, Alternatives @@ sel]]}], {i, 8}];
chk["[pkg] the pinned rays are a greedy choice up to exact ties: at each of the 8 steps the score of the pinned ray equals the best score of the remaining rays to a relative 10^-30 (40-digit rows)",
  And @@ Table[adm40[[i, 1]] >= (1 - 10^-30) adm40[[i, 2]], {i, 8}]];
ctrl["[pkg] the ray {12, 0} in place of the eighth pinned ray is not a greedy choice (its score falls short of the best by more than a relative 10^-30)",
  score40[Take[pinRays, 7], {12, 0}] < (1 - 10^-30) adm40[[8, 2]]];
chk["[pkg] chosen is the pinned list", chosen === pinRays];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
