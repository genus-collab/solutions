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
(* kr-main.wls -- agent v-kraw (E7 large radius, stage C1, workflow 2), 7 Oct 2026.
   INDEPENDENT CERTIFIED CONFIRMATION AT FIXED TIMES, PART 1 (the E7 analogue of PROJECT/work/route2/lr4/verify/verify4-c.wls, step (i)).

   For t in T = {5, 11/2, 6, 7, 8, 10, 12, 15, 20} and each of the eight roots of D(.; t):
   (K) a Krawczyk test in l = log Lambda for f(l) = D(e^l; t) = sum_{m=0}^{8} a_m(t) e^{m l} proves a UNIQUE zero of f in a closed square
       X = [x - rho, x + rho] + i [y - rho, y + rho] (x + i y = an exact dyadic centre from the numerical root, rho as small as the
       arithmetic allows: the least power of 2 that is >= 2 eta); the zero is simple and lies within r* = eta/(1 - kappa) of the centre.
       THE TEST.  C = an exact complex dyadic (about 1/f'(xc)).  eta >= |C f(xc)|,  kappa >= |1 - C f'(xc)| + |C| T,
       T = 3 rho sum_{m=1}^{8} m^2 |a_m e^{m xc}|  (>= sup over X of |f'(l) - f'(xc)|: |l - xc| <= sqrt2 rho < 3 rho/2 and
       e^x - 1 <= 2x for 0 <= x <= 1/2, needs 12 rho <= 1/2).  If eta + (3/2) rho kappa < rho then N(l) = l - C f(l) maps X into its
       interior and is a contraction (|N'| <= kappa < 2/3 on the convex X): a unique fixed point = a unique zero of f in X; f' != 0 there;
       |l* - xc| <= eta/(1 - kappa).  All bounds hold for EVERY polynomial whose coefficients lie in the coefficient balls.
   (D) the eight squares have pairwise disjoint Re-intervals (exact comparisons), so the eight roots e^{l*} have pairwise distinct moduli;
       a_8 = -27648 exactly (degree 8), hence they are ALL the roots of D(.; t), all simple; each square lies in -pi < Im l < pi (pi ball),
       so l* = Log u (principal) and the root of D in exp(X_b) is unique.
   (L) the corner of each root: by its level (Re l in [L t - 3, L t + 1] for exactly one level L of the corner table; these windows are
       pairwise disjoint for t > 4; the C pair (level 102) ordered by Re l: C+ has the larger modulus); certified consistency with the
       corner table's leading data: |Re l - L t - log|lambda*|| < 1/10 (A corners; C pair |Re l - L t| < 1/4) and
       Im l - pi (phase/pi + [lambda* < 0]) in 2 pi Z + (-1/10, 1/10);  and by track7 (NUMERICAL, not part of the certificate).
   NUMERICAL SANITY (not part of the certificate): theta_b = l_b - ell1_b(t) - 2 pi i M_b against the corner table, |theta_b|/s^(2 g_b).

   ARITHMETIC: the ball arithmetic of the certified tracker (vt-arith.wl, sha256 pinned in the certified run, copied into this folder):
   exact rational centres and radii, every rounding outward; pi by Machin, exp/cos/sin/log by series with explicit remainders.
   COEFFICIENTS: the certificate's coefficient balls (cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-coef.m, sha256 pinned):
   a_m(t) = sum_{k=-K_m}^{K_m} B_{m,k} q^k, q = e^{t/2}, B_{m,-k} = conj B_{m,k}; evaluated by Horner in ball arithmetic.
   HYPOTHESIS H1 (the certificate's input, not re-proved here): these balls contain the exact coefficients b_{m,k} of
   D(Lambda; t) = Disc(u(X(t)) - Lambda e_3) (cert7: exact CRT coefficients, e7-coefballs.wls).
   CONTROLS: shifted squares (Re and Im, 3 rho) fail; a coefficient ball with a moved centre, and one with an inflated radius, make the
   stored squares fail; a coefficient moved by 1e-20 is certified by Krawczyk for the WRONG polynomial but detected by track7; duplicated or
   widened squares fail the disjointness test; wrong level windows, a wrong level, a dropped i pi, a wrong |lambda*| fail; track7 at a
   wrong time does not match; a square pushed across pi fails the (-pi, pi) test.
   Output: data/kraw-squares.m.  Run: bash run-wl-par.sh 540 kr-main.wls *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "vt-arith.wl"}]];
T00 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T00, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
Print["kr-main.wls  ", DateString[], "  ", $Version, "  $VTBits = ", VTArith`$VTBits];

(* ====================================== A. inputs ====================================== *)
section["A  inputs (pinned files, coefficient structure, corner table)"];
projDir = Global`pkgVProj;
coefFile = projDir <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-coef.m";
sumsFile = projDir <> "/cluster/e7-track-final/CODE-SHA256SUMS.txt";
cornerFile = projDir <> "/work/route2e7/lr7/a1/e7-corners.m";
trackFile = projDir <> "/work/route2e7/track7/route2e7-track.m";
pinCoef = "2e660f55a14f923347a37dd30f859b9fc7489b2b223e60638181ea8da4944734";
pinArith = "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086";
hashOf[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
sums = Global`pkgImport[sumsFile, "Text"];
chk["the coefficient file has the sha256 pinned in the certified run (CODE-SHA256SUMS.txt): " <> pinCoef,
  hashOf[coefFile] === pinCoef && StringContainsQ[sums, pinCoef <> " *./work/route2e7/cert7/tracker/data/e7-coef.m"]];
chk["the ball arithmetic vt-arith.wl loaded here has the pinned sha256: " <> pinArith,
  hashOf[FileNameJoin[{myDir, "vt-arith.wl"}]] === pinArith && StringContainsQ[sums, pinArith <> " *./work/route2e7/cert7/tracker/vt-arith.wl"]];
cd = Global`pkgGet[coefFile];
Kst = cd["K"]; Bst = cd["B"];
radQ[x_] := MatchQ[x, _Integer | _Rational] && x >= 0;
chk["coefficient structure: deg 8, exponent step 1/2 (q = e^{t/2}), K = (1710, 1506, 1302, 1096, 888, 678, 464, 244, 0), B_m = K_m + 1 balls {exact centre, exact radius >= 0}",
  cd["deg"] == 8 && cd["step"] == 1/2 && Kst === {1710, 1506, 1302, 1096, 888, 678, 464, 244, 0} && (Length /@ Bst) === Kst + 1 &&
   AllTrue[Flatten[Bst, 1], (Length[#] == 2 && ExactNumberQ[#[[1]]] && radQ[#[[2]]]) &]];
chk["a_8(t) = -27648 exactly (K_8 = 0, the ball {-27648, 0} of radius 0): D(.; t) has degree exactly 8 for every t", Bst[[9]] === {{-27648, 0}}];
Print["  largest coefficient-ball radius ", N[Max[Flatten[Bst[[All, All, 2]]]], 4]];

cor = Global`pkgGet[cornerFile];
corners = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
cget[p_, k_] := cor["corners"][p][k];
levelOf = AssociationMap[cget[#, "level"] &, corners];
labelOf = AssociationMap[cget[#, "label"] &, corners];
chk["corner table (LR7/a1/e7-corners.m) = the brief's table: labels (4, 1, 3, 2, 3', 2', 1', 2''), levels (102, 102, 103, 105, 104, 110, 122, 107), g (5/2, 5/2, 2, 2, 3, 5, 7, 6)",
  Values[labelOf] === {"4", "1", "3", "2", "3'", "2'", "1'", "2''"} && Values[levelOf] === {102, 102, 103, 105, 104, 110, 122, 107} &&
   (cget[#, "g"] & /@ corners) === {5/2, 5/2, 2, 2, 3, 5, 7, 6}];
chk["corner table: cornerOfLabel is the inverse of the label column", AllTrue[corners, cor["cornerOfLabel"][labelOf[#]] === # &]];
(* the leading phase of each corner modulo 2 pi: phase/pi + (1 if lambda* < 0); |lambda*| for the A corners (exact rationals from the table) *)
aCorners = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
argShift = Join[<|"C-" -> 0, "C+" -> 0|>, AssociationMap[If[cget[#, "lamStar"] < 0, 1, 0] &, aCorners]];
lamAbs = AssociationMap[Abs[cget[#, "lamStar"]] &, aCorners];
chk["lambda* of the A corners: (-1/4, 4/27, -1/4, 4/27, -27/256, -1/4); log lambda*_can = log|lambda*| + i pi [lambda* < 0]",
  (cget[#, "lamStar"] & /@ aCorners) === {-1/4, 4/27, -1/4, 4/27, -27/256, -1/4} &&
   AllTrue[aCorners, (Exp[cget[#, "logLamStarCan"]] === cget[#, "lamStar"] && Im[cget[#, "logLamStarCan"]] === Pi argShift[#]) &]];
levelsAll = Union[Values[levelOf]];
levelMult = Sort[Values[levelOf]];

(* ====================================== B. arithmetic ====================================== *)
(* coefficient balls a_m(t), Horner in ball arithmetic (rigorous for every member of the input balls) *)
coefBalls[t_, B_] := Module[{qb = bExpR[t/2], qi = bExpR[-t/2]},
   Table[Module[{Bm = B[[m + 1]], Km = Kst[[m + 1]], acc, acc2},
     acc = Bm[[Km + 1]];
     Do[acc = bAdd[bMul[acc, qb], Bm[[k + 1]]], {k, Km - 1, 0, -1}];
     If[Km >= 1,
      acc2 = bConj[Bm[[Km + 1]]];
      Do[acc2 = bAdd[bMul[acc2, qi], bConj[Bm[[k + 1]]]], {k, Km - 1, 1, -1}];
      acc = bAdd[acc, bMul[acc2, qi]]];
     acc], {m, 0, 8}]];
(* numerical roots (NOT rigorous: only the centres of the squares come from here) *)
rootLogsNum[A_] := Module[{cN = N[A[[All, 1]], 420], rts},
   rts = xx /. NSolve[cN . xx^Range[0, 8] == 0, xx, WorkingPrecision -> 380];
   SortBy[Log[rts], N[Re[#], 30] &]];
dyadic[l_] := Round[Re[l] 2^400]/2^400 + I Round[Im[l] 2^400]/2^400;
(* the Krawczyk test on the square of centre xc and half-width rho *)
krawTest[A_, xc_, rho_] := Module[{e1, pw, aE, fx, fd, cpre, eta, tt, kap, ok},
   e1 = bExp[{xc, 0}];
   If[e1 === $Failed, Print["krawTest: bExp failed"]; Abort[]];
   pw = NestList[bMul[#, e1] &, {1, 0}, 8];
   aE = Table[bMul[A[[m + 1]], pw[[m + 1]]], {m, 0, 8}];
   fx = Fold[bAdd, {0, 0}, aE];
   fd = Fold[bAdd, {0, 0}, Table[bScale[aE[[m + 1]], m], {m, 1, 8}]];
   cpre = bRound[{1/fd[[1]], 0}][[1]];
   eta = bAbsUp[bMul[{cpre, 0}, fx]];
   tt = 3 rho Sum[m^2 bAbsUp[aE[[m + 1]]], {m, 1, 8}];
   kap = bAbsUp[bSub[{1, 0}, bMul[{cpre, 0}, fd]]] + bAbsUp[{cpre, 0}] tt;
   ok = TrueQ[rho > 0 && 12 rho <= 1/2 && eta + 3/2 rho kap < rho];
   <|"ok" -> ok, "eta" -> eta, "kappa" -> kap, "rstar" -> If[ok, eta/(1 - kap), Infinity], "Kratio" -> (eta + 3/2 rho kap)/rho|>];
rhoFor[eta_] := Module[{k = Ceiling[Log2[N[2 eta, 40]]]}, While[2^k < 2 eta, k++]; While[2^(k - 1) >= 2 eta, k--]; 2^k];
mkSquare[xc_, rho_] := <|"reL" -> {Re[xc] - rho, Re[xc] + rho}, "imL" -> {Im[xc] - rho, Im[xc] + rho}|>;
(* pi bounds (Machin, vt-arith) *)
piB = bPi[]; piLo = Re[piB[[1]]] - piB[[2]]; piHi = Re[piB[[1]]] + piB[[2]];
chk["pi ball: 314159/100000 < piLo <= pi <= piHi < 314160/100000 and piHi - piLo < 10^-100", 314159/100000 < piLo < piHi < 314160/100000 && piHi - piLo < 10^-100];
mulPi[q_] := If[q >= 0, {q piLo, q piHi}, {q piHi, q piLo}];      (* certified bounds of q pi, q rational *)
(* certified checks on one square *)
inStrip[sq_] := sq["imL"][[1]] > -piLo && sq["imL"][[2]] < piLo;     (* -pi < Im l < pi on the whole square *)
levelFind[sq_, t_, levs_] := Select[levs, (# t - 3 <= sq["reL"][[1]] && sq["reL"][[2]] <= # t + 1) &];
offsetOK[p_, sq_, t_, lamA_] := Module[{lo = sq["reL"][[1]] - levelOf[p] t, hi = sq["reL"][[2]] - levelOf[p] t},
   If[MemberQ[{"C-", "C+"}, p], lo > -1/4 && hi < 1/4,
    Module[{lb = bLogR[lamA[p]], lgLo, lgHi}, lgLo = Re[lb[[1]]] - lb[[2]]; lgHi = Re[lb[[1]]] + lb[[2]];
     lo - lgHi > -1/10 && hi - lgLo < 1/10]]];
phaseOK[p_, sq_, shiftA_] := Module[{ph = cget[p, "phaseOverPi"] + shiftA[p], lo = sq["imL"][[1]], hi = sq["imL"][[2]], k, tgt},
   k = Round[N[((lo + hi)/2 - ph Pi)/(2 Pi), 40]];
   tgt = mulPi[ph + 2 k];
   (lo - tgt[[2]] > -1/10) && (hi - tgt[[1]] < 1/10)];
reDisjoint[sqs_] := Module[{iv = SortBy[sqs[[All, "reL"]], First]}, AllTrue[Partition[iv, 2, 1], #[[1, 2]] < #[[2, 1]] &]];
(* corner assignment by level; the C pair by Re l (C+ the larger modulus) *)
assignCorners[sqs_, t_] := Module[{lv = levelFind[#, t, levelsAll] & /@ sqs, ok, cs},
   ok = AllTrue[lv, Length[#] == 1 &] && Sort[Flatten[lv]] === levelMult;
   If[! ok, Return[<|"ok" -> False, "levels" -> lv|>, Module]];
   cs = Table[Module[{L = lv[[j, 1]]},
      If[L == 102,
       Module[{other = First[Complement[Flatten[Position[lv, {102}]], {j}]]},
        If[sqs[[j]]["reL"][[1]] > sqs[[other]]["reL"][[2]], "C+", If[sqs[[j]]["reL"][[2]] < sqs[[other]]["reL"][[1]], "C-", "undecided"]]],
       First[Select[aCorners, levelOf[#] == L &]]]], {j, Length[sqs]}];
   <|"ok" -> (Sort[cs] === Sort[corners]), "levels" -> Flatten[lv], "corners" -> cs|>];

(* ====================================== C. track7 (numerical) and the first-order logs (numerical) ====================================== *)
tr = Global`pkgGet[trackFile];
smp = "samples" /. tr; argU = "argsUnwrapped" /. tr; trNames = "branches" /. tr;
chk["track7's branch order = the certificate's label order (2, 4, 2', 1, 1', 2'', 3', 3) = trackerOrder of the corner table",
  trNames === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"} && trNames === cor["trackerOrder"]];
trackAt[t_] := Module[{pos = Flatten[Position[smp[[All, 1]], t]]}, If[Length[pos] != 1, None, {smp[[pos[[1]], 2]], argU[[pos[[1]]]]}]];
(* match each centre to track7's eight values: |Re l - log|u_a|| < 1e-30 and |Im l - arg_a| < 1e-12 modulo 2 pi; unique; next best Re gap > 1e-6 *)
matchTrack[tq_, xcs_] := Module[{tk = trackAt[tq], lu, au},
   If[tk === None, Return[ConstantArray[<|"label" -> None|>, Length[xcs]], Module]];
   lu = SetPrecision[N[Log[Abs[tk[[1]]]], 45], 60]; au = SetPrecision[tk[[2]], 60];
   Table[Module[{dRe = Abs[N[Re[x], 60] - lu], dIm, good, second},
      dIm = Abs[Mod[N[Im[x], 60] - au + Pi, 2 Pi] - Pi];
      good = Flatten[Position[Transpose[{dRe, dIm}], {a_, b_} /; a < 10^-30 && b < 10^-12]];
      second = Sort[dRe][[2]];
      <|"label" -> If[Length[good] == 1 && second > 10^-6, trNames[[good[[1]]]], None], "dRe" -> N[Min[dRe], 3], "dIm" -> N[Min[dIm], 3], "gap" -> N[second, 3],
        "relU" -> If[Length[good] == 1, N[Abs[tk[[1, good[[1]]]] Exp[-N[x, 60]] - 1], 3], None]|>], {x, xcs}]];
marks = {2, 3, 4, 3, 2, 1, 2}; ddv = {1, 1, 1, 2, 3, 4, 5};
ell1Num[p_, t_] := Module[{rul, cc, ll},
   rul = {Global`r -> Exp[Pi I/12 - t/2], Global`Qv[kk_] :> Exp[2 Pi I marks[[kk]]/48 - t ddv[[kk]]]};
   cc = cget[p, "c"] /. rul; ll = cget[p, "logLamStarCan"] /. rul;
   N[levelOf[p] t + I Pi cget[p, "phaseOverPi"] + ll + Log[1 + cc], 80]];

(* ====================================== D. the certified squares ====================================== *)
section["D  Krawczyk squares at t in {5, 11/2, 6, 7, 8, 10, 12, 15, 20}"];
times = {5, 11/2, 6, 7, 8, 10, 12, 15, 20};
results = <||>;
Do[Module[{tq = t, A, lg, xcs, roots, sqs, asg, mt, relRad, ord},
   A = coefBalls[tq, Bst];
   relRad = Max[Table[A[[m + 1, 2]]/bAbsLow[{A[[m + 1, 1]], 0}], {m, 0, 7}]];
   lg = rootLogsNum[A];
   xcs = dyadic /@ lg;
   roots = Table[Module[{xc = xcs[[j]], k0, rho, kr, tries = 0},
       k0 = krawTest[A, xc, 1/2^2000];
       rho = rhoFor[k0["eta"]];
       kr = krawTest[A, xc, rho];
       While[! kr["ok"] && tries < 3, tries++; rho = 4 rho; kr = krawTest[A, xc, rho]];
       Join[<|"xc" -> xc, "rho" -> rho, "tries" -> tries|>, kr, mkSquare[xc, rho]]], {j, 8}];
   asg = assignCorners[roots, tq];
   mt = matchTrack[tq, xcs];
   results[tq] = <|"A" -> A, "roots" -> roots, "assign" -> asg, "track" -> mt, "relRad" -> relRad|>;
   Print["  t = ", tq, ": coefficient balls relative radius <= ", N[relRad, 3], ";  Krawczyk ", Count[roots, _?(#["ok"] &)], "/8;  levels ", asg["levels"],
     ";  corners ", Lookup[asg, "corners", "-"], tm[]];
   Do[Module[{rt = roots[[j]], p = Lookup[asg, "corners", ConstantArray["?", 8]][[j]]},
      Print["     ", StringPadRight[p, 6], " label ", StringPadRight[Lookup[labelOf, p, "?"], 4], " track7 ", StringPadRight[ToString[mt[[j]]["label"]], 4],
        " l = ", N[rt["xc"], 22], "  rho = ", N[rt["rho"], 3], "  eta/rho = ", N[rt["eta"]/rt["rho"], 4], "  kappa = ", N[rt["kappa"], 3],
        "  K/X = ", N[rt["Kratio"], 4], "  r* = ", N[rt["rstar"], 3], "  track7 |dRe| ", mt[[j]]["dRe"], " |dIm| ", mt[[j]]["dIm"], " next ", mt[[j]]["gap"]]], {j, 8}]],
  {t, times}];

allRoots = Flatten[Table[results[t]["roots"], {t, times}]];
chk["at every tested t and for all eight roots the Krawczyk test passes: f(l) = D(e^l; t) has exactly one zero in X_b(t), simple (72 squares)",
  Length[allRoots] == 72 && AllTrue[allRoots, #["ok"] &]];
Print["  half-widths rho: from ", N[Min[allRoots[[All, "rho"]]], 3], " to ", N[Max[allRoots[[All, "rho"]]], 3], ";  largest K/X ", N[Max[allRoots[[All, "Kratio"]]], 4],
  ";  largest kappa ", N[Max[allRoots[[All, "kappa"]]], 3], ";  retries ", Total[allRoots[[All, "tries"]]]];
chk["at every t the eight Re-intervals are pairwise disjoint (exact): the squares are pairwise disjoint modulo 2 pi i, the eight roots have distinct moduli, hence (degree 8) they are ALL the roots of D(.; t), all simple",
  AllTrue[times, reDisjoint[results[#]["roots"]] &]];
chk["every square lies in -pi < Im l < pi (pi ball): the zero in X_b(t) is the PRINCIPAL log of its root, and exp(X_b(t)) contains exactly one root of D(.; t)",
  AllTrue[allRoots, inStrip]];
chk["every square has half-width rho <= 1/24 (needed for e^x - 1 <= 2x) and the level windows [L t - 3, L t + 1] of the seven levels are pairwise disjoint at every tested t",
  AllTrue[allRoots, #["rho"] <= 1/24 &] && AllTrue[times, Function[tq, AllTrue[Partition[levelsAll, 2, 1], #[[1]] tq + 1 < #[[2]] tq - 3 &]]]];
chk["corner by level: at every t each root lies in exactly one level window, the levels found are {102, 102, 103, 104, 105, 107, 110, 122}, the C pair is ordered by Re l (C+ the larger), and the eight corners are distinct",
  AllTrue[times, results[#]["assign"]["ok"] &]];
cornerAt[tq_] := results[tq]["assign"]["corners"];
chk["corner table consistency (certified): |Re l - L t - log|lambda*|| < 1/10 for the six A corners and |Re l - L t| < 1/4 for C+-, on every square",
  AllTrue[times, Function[tq, AllTrue[Range[8], offsetOK[cornerAt[tq][[#]], results[tq]["roots"][[#]], tq, lamAbs] &]]]];
chk["corner table consistency (certified, pi ball): Im l - pi (phase_p/pi + [lambda*_p < 0]) lies in 2 pi Z + (-1/10, 1/10) on every square",
  AllTrue[times, Function[tq, AllTrue[Range[8], phaseOK[cornerAt[tq][[#]], results[tq]["roots"][[#]], argShift] &]]]];
chk["NUMERICAL (track7): every root matches exactly one of track7's eight values at the same t (|Re| < 1e-30, |Im| < 1e-12 mod 2 pi, next Re gap > 1e-6), and track7's label = the label of the corner found by level",
  AllTrue[times, Function[tq, AllTrue[Range[8], (results[tq]["track"][[#]]["label"] =!= None && results[tq]["track"][[#]]["label"] === labelOf[cornerAt[tq][[#]]]) &]]]];

(* ====================================== E. numerical sanity against the first-order logs ====================================== *)
section["E  NUMERICAL sanity (not part of the certificate): theta_b = l_b - ell1_b(t) - 2 pi i M_b against the corner table"];
thetaTab = Table[Module[{tq = t, sv = N[Exp[-t/2], 60]},
    Table[Module[{p = cornerAt[tq][[j]], l = N[results[tq]["roots"][[j]]["xc"], 80], e1, d, mM, th},
      e1 = ell1Num[p, tq]; d = l - e1; mM = Round[Im[d]/(2 Pi)]; th = d - 2 Pi I mM;
      <|"t" -> tq, "corner" -> p, "M" -> mM, "theta" -> N[Abs[th], 4], "ratio" -> N[Abs[th]/sv^(2 cget[p, "g"]), 4]|>], {j, 8}]], {t, times}];
Do[Print["  ", p, ":  M = ", Union[Cases[Flatten[thetaTab], a_ /; a["corner"] == p :> a["M"]]], ";  |theta|/s^(2g) at t = ", times, ": ",
   Cases[Flatten[thetaTab], a_ /; a["corner"] == p :> a["ratio"]]], {p, corners}];
chk["NUMERICAL: |theta_b| < s^(2 g_b) * 100 at every tested t for every corner (the first-order logs of the corner table describe the roots; the exponent 2 g_b is not contradicted)",
  AllTrue[Flatten[thetaTab], #["ratio"] < 100 &]];

(* ====================================== F. controls ====================================== *)
section["F  controls"];
(* F1: squares shifted off the root by 3 rho (in Re and in Im) fail the Krawczyk test *)
Do[Module[{tq = t, A = results[t]["A"], rs = results[t]["roots"], nRe, nIm},
   nRe = Count[rs, rt_ /; ! krawTest[A, rt["xc"] + 3 rt["rho"], rt["rho"]]["ok"]];
   nIm = Count[rs, rt_ /; ! krawTest[A, rt["xc"] + 3 I rt["rho"], rt["rho"]]["ok"]];
   ctrl["t = " <> ToString[tq] <> ": with the centre moved by 3 rho (Re) the Krawczyk test fails for " <> ToString[nRe] <> " of 8 roots, moved by 3 rho i (Im) for " <> ToString[nIm] <> " of 8",
    nRe == 8 && nIm == 8]], {t, {6, 20}}];
(* F2: a coefficient ball with a MOVED centre (B_{0,1710} + 2^-200; the true value is then outside the ball) makes the stored squares fail *)
topPert[shift_, rad_] := ReplacePart[Bst, {1, Kst[[1]] + 1} -> {Bst[[1, Kst[[1]] + 1, 1]] + shift, rad}];
Print["  B_{0,1710} = ", Bst[[1, Kst[[1]] + 1]], " (the top coefficient of a_0)"];
Module[{Bp = topPert[2^-200, Bst[[1, Kst[[1]] + 1, 2]]], Ap, rs = results[6]["roots"], bad},
  Ap = coefBalls[6, Bp];
  bad = Select[Range[8], ! krawTest[Ap, rs[[#]]["xc"], rs[[#]]["rho"]]["ok"] &];
  Print["  moved centre: the stored t = 6 squares fail for the corners ", cornerAt[6][[bad]]];
  ctrl["t = 6: with the centre of the coefficient ball B_{0,1710} moved by 2^-200 (>> its radius) the stored squares fail the Krawczyk test (" <> ToString[Length[bad]] <> " of 8)", Length[bad] >= 1]];
(* F3: the same ball with an INFLATED radius 2^-200 (it still contains the true value) makes the stored squares fail: the radii enter eta *)
Module[{Bp = topPert[0, 2^-200], Ap, rs = results[20]["roots"], bad},
  Ap = coefBalls[20, Bp];
  bad = Select[Range[8], ! krawTest[Ap, rs[[#]]["xc"], rs[[#]]["rho"]]["ok"] &];
  Print["  inflated radius: the stored t = 20 squares fail for the corners ", cornerAt[20][[bad]]];
  ctrl["t = 20: with the radius of B_{0,1710} inflated to 2^-200 the stored squares fail the Krawczyk test (" <> ToString[Length[bad]] <> " of 8)", Length[bad] >= 1]];
(* F4: a coefficient moved by 10^-20: Krawczyk certifies the roots of the WRONG polynomial; track7 (independent of the coefficient file) detects it *)
Module[{Bp = topPert[10^-20, Bst[[1, Kst[[1]] + 1, 2]]], Ap, lg, xcs, okK, mt, nBad},
  Ap = coefBalls[10, Bp]; lg = rootLogsNum[Ap]; xcs = dyadic /@ lg;
  okK = Count[xcs, x_ /; Module[{k0 = krawTest[Ap, x, 1/2^2000]}, krawTest[Ap, x, rhoFor[k0["eta"]]]["ok"]]];
  mt = matchTrack[10, xcs]; nBad = Count[mt, a_ /; a["label"] === None];
  Print["  B_{0,1710} + 10^-20 at t = 10: Krawczyk certifies ", okK, " of 8 roots of the perturbed polynomial; track7 matches ", 8 - nBad, " of 8 (|dRe| ", mt[[All, "dRe"]], ")"];
  ctrl["t = 10: the polynomial with B_{0,1710} moved by 10^-20 has certified roots (" <> ToString[okK] <> "/8) that track7 does not match (" <> ToString[nBad] <> " unmatched): the track7 comparison at 1e-30 tests the coefficient data", nBad >= 1]];
(* F5: disjointness: a duplicated square, and the C+ square widened over the C- square, fail *)
Module[{rs = results[20]["roots"], cs = cornerAt[20], iP, iM, dup, wid, w},
  iP = First[Flatten[Position[cs, "C+"]]]; iM = First[Flatten[Position[cs, "C-"]]];
  dup = ReplacePart[rs, iP -> rs[[iM]]];
  w = 2 (rs[[iP]]["xc"] - rs[[iM]]["xc"]) // Re;
  wid = ReplacePart[rs, iP -> Join[rs[[iP]], <|"reL" -> {Re[rs[[iP]]["xc"]] - w, Re[rs[[iP]]["xc"]] + w}|>]];
  ctrl["t = 20: the square list with the C+ square replaced by the C- square fails the disjointness test", ! reDisjoint[dup]];
  ctrl["t = 20: the C+ square widened in Re to half-width 2 |Re(l_C+ - l_C-)| (" <> ToString[N[w, 3]] <> ") fails the disjointness test", ! reDisjoint[wid]]];
(* F6: wrong level windows and a wrong level fail the corner assignment *)
ctrl["t = 6: the level windows evaluated at t + 1 = 7 (wrong time) assign no corner set (assignment fails)", ! assignCorners[results[6]["roots"], 7]["ok"]];
Module[{lev2 = levelOf, sv = levelsAll, smv = levelMult, res},
  levelOf["p6"] = 121; levelsAll = Union[Values[levelOf]]; levelMult = Sort[Values[levelOf]];
  res = assignCorners[results[6]["roots"], 6];
  levelOf = lev2; levelsAll = sv; levelMult = smv;
  ctrl["t = 6: with the p6 level replaced by 121 the corner assignment fails", ! res["ok"]]];
chk["levels restored after the control", Values[levelOf] === {102, 102, 103, 105, 104, 110, 122, 107} && levelsAll === {102, 103, 104, 105, 107, 110, 122}];
(* F7: the phase check with the i pi of lambda* = -1/4 dropped fails for the A1 corners; the offset check with |lambda*| = 1/4 for the A2 corners fails *)
Module[{sh = Join[argShift, <|"E2&E1" -> 0, "E4&E5" -> 0, "p7" -> 0|>], bad},
  bad = Select[Range[8], ! phaseOK[cornerAt[8][[#]], results[8]["roots"][[#]], sh] &];
  ctrl["t = 8: with the i pi of lambda* = -1/4 dropped the phase check fails for " <> ToString[cornerAt[8][[bad]]], Sort[cornerAt[8][[bad]]] === Sort[{"E2&E1", "E4&E5", "p7"}]]];
Module[{la = Join[lamAbs, <|"p1" -> 1/4, "E5&E6" -> 1/4|>], bad},
  bad = Select[Range[8], ! offsetOK[cornerAt[8][[#]], results[8]["roots"][[#]], 8, la] &];
  ctrl["t = 8: with |lambda*| = 1/4 for the A2 corners the offset check fails for " <> ToString[cornerAt[8][[bad]]], Sort[cornerAt[8][[bad]]] === Sort[{"p1", "E5&E6"}]]];
(* F8: track7 at a wrong time does not match *)
Module[{mt = matchTrack[11/2, results[6]["roots"][[All, "xc"]]]},
  ctrl["the t = 6 roots against track7's samples at t = 11/2: no root matches", AllTrue[mt, #["label"] === None &]]];
(* F9: a square pushed across pi fails the strip test *)
Module[{rs = results[20]["roots"], cs = cornerAt[20], i6, sq, eps},
  i6 = First[Flatten[Position[cs, "p6"]]]; sq = rs[[i6]];
  eps = piHi - sq["imL"][[2]];
  Print["  p6 at t = 20: pi - (upper Im end of its square) <= ", N[eps, 4], " (the p6 root lies just below the negative real axis)"];
  ctrl["t = 20: the p6 square moved up by 2 (piHi - its upper Im end) leaves the strip -pi < Im l < pi", ! inStrip[Join[sq, <|"imL" -> sq["imL"] + 2 eps|>]]]];

(* ====================================== G. output ====================================== *)
section["G  output data/kraw-squares.m"];
outData = <|"note" -> "agent v-kraw (E7 large radius, stage C1, workflow 2; kr-main.wls, 7 Oct 2026). For t in times and each corner p: the closed square X = [reL] + i [imL] in the plane of l = log Lambda (exact rationals; Im in (-pi, pi), certified). CERTIFIED: f(l) = D(e^l; t) has exactly one zero l* in X (Krawczyk; simple); |l* - centre| <= rstar; the eight squares at each t have pairwise disjoint Re-intervals, so the eight roots e^{l*} are all the roots of D(.; t), all simple; l* = Log u (principal). The corner of each square: by its level (certified windows [L t - 3, L t + 1], the C pair by Re l, C+ the larger modulus), consistent with the corner table's leading modulus and phase (certified) and with track7's labels (numerical). Hypothesis H1: the coefficient balls of the certificate contain the exact coefficients of D. eta, kappa, rstar: certified upper bounds rounded UP to 30 significant bits. NUMERICAL ONLY (not certified): M = the integer with |l* - ell1_p(t) - 2 pi i M| small (ell1 = the first-order log of the corner table), thetaNum = |l* - ell1_p(t) - 2 pi i M|, thetaOverS2g = thetaNum/s^(2 g_p), s = e^{-t/2}.",
   "agent" -> "v-kraw", "script" -> "kr-main.wls", "date" -> DateString[],
   "coefFile" -> coefFile, "coefSha256" -> pinCoef, "arith" -> "vt-arith.wl sha256 " <> pinArith <> ", $VTBits = " <> ToString[VTArith`$VTBits],
   "piBounds" -> {piLo, piHi}, "times" -> times, "corners" -> corners, "labelOf" -> labelOf,
   "squares" -> Association[Table[t -> Association[Table[Module[{rt = results[t]["roots"][[j]], p = cornerAt[t][[j]]},
         p -> <|"corner" -> p, "label" -> labelOf[p], "level" -> levelOf[p], "reL" -> rt["reL"], "imL" -> rt["imL"], "centre" -> {Re[rt["xc"]], Im[rt["xc"]]},
           "rho" -> rt["rho"], "rstar" -> rUp[rt["rstar"]], "eta" -> rUp[rt["eta"]], "kappa" -> rUp[rt["kappa"]], "krawczyk" -> rt["ok"],
           "trackLabel" -> results[t]["track"][[j]]["label"],
           "M" -> SelectFirst[thetaTab[[Position[times, t][[1, 1]]]], #["corner"] == p &]["M"],
           "thetaNum" -> N[SelectFirst[thetaTab[[Position[times, t][[1, 1]]]], #["corner"] == p &]["theta"]],
           "thetaOverS2g" -> N[SelectFirst[thetaTab[[Position[times, t][[1, 1]]]], #["corner"] == p &]["ratio"]]|>], {j, 8}]], {t, times}]]|>;
outFile = FileNameJoin[{myDir, "data", "kraw-squares.m"}];
Global`pkgPut[outData, outFile];
chk["data/kraw-squares.m written and read back identical (9 times x 8 corners, exact rational bounds)",
  Module[{bk = Global`pkgGet[outFile]}, bk === outData && Length[bk["squares"]] == 9 && AllTrue[Values[bk["squares"]], Length[#] == 8 &] &&
    AllTrue[Flatten[Table[Values[bk["squares"][t]], {t, times}]], (AllTrue[Join[#["reL"], #["imL"]], MatchQ[#, _Integer | _Rational] &]) &]]];
Print["  wrote ", outFile, "  sha256 ", hashOf[outFile]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T00, 0.1], " s"];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
