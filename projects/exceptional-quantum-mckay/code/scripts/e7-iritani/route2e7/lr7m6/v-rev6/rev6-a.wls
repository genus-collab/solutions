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
(* rev6-a.wls -- agent v-rev6 (adversarial rigour review of workflow 6, E7 Iritani form), 8 Oct 2026.
   INDEPENDENT EXACT RE-CHECK of the assembled E7 main theorem, with code written from scratch for this review.  It reads NONE of
   asm-lib.wl, k-lib.wl, m6-B/data/B.m, m6-K/data/K.m (only at the very end, S11, are B.m and K.m compared, as a cross-check).
   Inputs (read only, absolute paths, sha256 printed):
     PROJECT/scripts/data/e7/e7-group-data.m          character table, ages, centralisers, nodeChar, Cartan matrix
     PROJECT/work/eki/data/e7lg-rays.m                Part B: the insertions iotaB on C_4, C_6 (Laurent polynomials)
     PROJECT/work/route2e7/rE7/data/e7-R.m            R(q) from the certified run
     PROJECT/work/route2e7/lr7d4/d12/data/d12.m       M(h) and its Laurent table (Cpoints, W, R)
     PROJECT/work/eki/data/e7lg-fix.m                 fixed points: weights, lamP, lamC, phiC (degrees on C)
     PROJECT/work/route2e7/lr7/p2/data/e7k1x-result.m exact M_K and the fibre characters of the R_rho at the fixed points
     PROJECT/work/eki/data/e7lg-frame.m               stored framings and pairings (compared with, never used to build)
   FIELD.  Q(sqrt2, i)(q), with two SYMBOLS s2 = sqrt2 and ii = i; numerators are reduced modulo s2^2 - 2 and ii^2 + 1 by
   polynomial remainders, denominators must stay nonzero.  This presentation differs from Phi_8 (m6-asm), Phi_24 and Phi_48 (m6-K).
   REDUCTIONS.  The Gamma-reflection reductions are the hand formulas of v-rev6/REPORT.txt section 3 (written out there), applied
   as closed q-forms; they are checked NUMERICALLY against the Gamma-function matrices at three values of h (S3, S4), and the
   numerics are only a check of the hand derivation, not the proof.
   One PASS or FAIL line per check; a control is a false claim that must be refuted.  Exit 0 iff all checks pass.  Writes nothing.
   RUN HISTORY (logs kept): run 1 FAILED one check (fRed applied to a whole matrix: a script bug, the difference was the zero matrix) and
   hit the 540 s limit in S7 (Inverse of an 8 x 8 matrix over Q(q)); run 2 FAILED one check (the same script bug in S11); run 3 all passed
   (script kept as rev6-a-run3.wls.txt); run 4 (this version) only TIGHTENS the controls: a control now needs a certified nonzero
   (fNonZeroQ) or a numerical deviation > 1e-3, because a failed reduction must never count as a refutation. *)

$HistoryLength = 0;
T00 = AbsoluteTime[];
nP = 0; nF = 0; nC = 0; nCd = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctl[l_, d_] := Module[{ok = TrueQ[d]}, nC++; If[ok, nCd++; nP++, nF++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sec[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T00, 0.1], " s]"]);
nt[x__] := Print["      ", x];
Print["rev6-a.wls  ", DateString[], "   Mathematica ", $VersionNumber, "   args ", $ScriptCommandLine];

(* ---------------- the field Q(sqrt2, i)(q) ---------------- *)
fRed[p_] := Module[{t = Expand[p]},
   t = PolynomialRemainder[t, s2^2 - 2, s2];
   t = PolynomialRemainder[Expand[t], ii^2 + 1, ii];
   Expand[t]];
pureQ[x_] := FreeQ[x, Complex | Pi | E | Gamma | HarmonicNumber | PolyGamma | hh | nu | zz | Sqrt] &&
   FreeQ[x, Power[_Integer | _Rational, _Rational]];
fZeroQ[x_] := Module[{t = Together[x], n, d},
   n = fRed[Numerator[t]]; d = fRed[Denominator[t]];
   pureQ[t] && n === 0 && d =!= 0];
(* the norm trick: an element of Q(s2, ii)(q) that lies in Q(q), in canonical form; $Failed otherwise *)
toQq[x_] := Module[{t = Together[x], n, d, dc, nn, dd},
   If[! pureQ[t], Return[$Failed, Module]];
   n = fRed[Numerator[t]]; d = fRed[Denominator[t]];
   dc = (d /. s2 -> -s2) (d /. ii -> -ii) (d /. {s2 -> -s2, ii -> -ii});
   nn = fRed[n dc]; dd = fRed[d dc];
   If[FreeQ[{nn, dd}, s2 | ii] && dd =!= 0, Together[nn/dd], $Failed]];
(* the eighth roots of unity as field elements: e^{i pi j/4} = ((1 + i)/sqrt2)^j = (s2 (1 + ii)/2)^j *)
z8[j_Integer] := fRed[(s2 (1 + ii)/2)^Mod[j, 8]];
matZeroQ[m_] := AllTrue[Flatten[m], fZeroQ];
(* a CERTIFIED nonzero (for controls): the reduction succeeded and the reduced numerator is a nonzero polynomial over Q(s2, ii); a failed
   reduction never counts as a refutation (run 3 used ! matZeroQ, which a failed reduction would have satisfied vacuously) *)
fNonZeroQ[x_] := Module[{t = Together[x], n, d}, n = fRed[Numerator[t]]; d = fRed[Denominator[t]];
   pureQ[t] && FreeQ[{n, d}, PolynomialRemainder] && n =!= 0 && d =!= 0];
someNonZero[m_] := AnyTrue[Flatten[m], fNonZeroQ];
lpQ[x_] := Module[{t = Together[x], n, d}, n = Numerator[t]; d = Denominator[t];
   FreeQ[t, s2 | ii] && PolynomialQ[n, q] && MatchQ[d, 1 | q | Power[q, _Integer?Positive]] && AllTrue[Flatten[CoefficientList[n, q]], IntegerQ]];

sec["S0  inputs and the field"];
PROJ = Global`pkgVProj;
inF = {
   {"e7-group-data.m", PROJ <> "/scripts/data/e7/e7-group-data.m", "a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380"},
   {"e7lg-rays.m", PROJ <> "/work/eki/data/e7lg-rays.m", "f4a72d236e8a4a2468ff6ee341dd28d6775cf13085ff335f0945ad2624576c20"},
   {"e7-R.m", PROJ <> "/work/route2e7/rE7/data/e7-R.m", "ebd6f9a653b7f3f1972509258d4e9f13ae4a3e00d1b13a5037d3e420b2918af0"},
   {"d12.m", PROJ <> "/work/route2e7/lr7d4/d12/data/d12.m", "cbfc89bc73a55060bdacdb70486ca9b4075e47207a532704109ddd17a2266cb8"},
   {"e7lg-fix.m", PROJ <> "/work/eki/data/e7lg-fix.m", "bd8aaac6a31871735620f0272b27b3b08b05d12f65e02f18997d2bcfe8929cb0"},
   {"e7k1x-result.m", PROJ <> "/work/route2e7/lr7/p2/data/e7k1x-result.m", "d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d"},
   {"e7lg-frame.m", PROJ <> "/work/eki/data/e7lg-frame.m", "81c03ae3865ecbe7fffc70efa35bd693a9927609e37fe6e316ab1585a4fe4cdb"}};
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Do[chk["S0: sha256 of " <> x[[1]] <> " = " <> StringTake[x[[3]], 8] <> "... (the file the chain used)", sha[x[[2]]] === x[[3]]], {x, inF}];
gd = Global`pkgGet[inF[[1, 2]]]; rayData = Global`pkgGet[inF[[2, 2]]]; eR = Global`pkgGet[inF[[3, 2]]]; d12 = Global`pkgGet[inF[[4, 2]]]; fix = Global`pkgGet[inF[[5, 2]]];
mkx = Global`pkgGet[inF[[6, 2]]]; fr = Global`pkgGet[inF[[7, 2]]];
chk["S0: field: (q^2 - s2 q + 1)(q^2 + s2 q + 1) = q^4 + 1, z8[2] = ii, z8[1]^8 = 1, z8[1] + z8[7] = s2",
  fZeroQ[(q^2 - s2 q + 1) (q^2 + s2 q + 1) - (q^4 + 1)] && fRed[z8[2] - ii] === 0 && fRed[z8[1]^8 - 1] === 0 && fRed[z8[1] + z8[7] - s2] === 0];
ctl["S0: field: s2 - 1 and q^2 + ii q - 1 - (q + ii)^2 are certified nonzero", fNonZeroQ[s2 - 1] && fNonZeroQ[q^2 + ii q - 1 - (q + ii)^2]];

(* ======================================================================================================================== *)
sec["S1  group data: the character table in Q(sqrt2), orthogonality, chi_V, the McKay graph, the Dynkin diagram"];
classNames = "classNames" /. gd; irrNames = "irrNames" /. gd; clSize = "clSize" /. gd; centOrd = "centOrd" /. gd;
ages = "ages" /. gd; nodeChar = "nodeChar" /. gd; cart = "Cart" /. gd; dims = "dims" /. gd;
wToS[x_] := Module[{v = RootReduce[x /. w -> Exp[2 Pi I/48]]},
   Which[IntegerQ[v], v, RootReduce[v - Sqrt[2]] === 0, s2, RootReduce[v + Sqrt[2]] === 0, -s2, True, $Failed]];
chiS = Map[wToS, "chi" /. gd, {2}];       (* rows irreps, columns classes *)
chk["S1: every character value lies in Z[sqrt2] (converted exactly from zeta_48)", FreeQ[chiS, $Failed]];
orth = Table[fRed[Sum[clSize[[c]] chiS[[a, c]] chiS[[b, c]], {c, 8}]], {a, 8}, {b, 8}];
chk["S1: row orthogonality sum_c |cl_c| chi_a chi_b = 48 delta_ab (the eight characters are the irreducible ones, all real)", orth === 48 IdentityMatrix[8]];
chk["S1: column orthogonality sum_rho chi_rho(c) chi_rho(d) = |C(g_c)| delta_cd",
  Table[fRed[Sum[chiS[[a, c]] chiS[[a, d]], {a, 8}]], {c, 8}, {d, 8}] === DiagonalMatrix[centOrd]];
chiV = chiS[[3]];
cos2pif[f_] := Which[f == 0, 2, f == 1/2, -2, f == 1/4, 0, f == 1/3, -1, f == 1/6, 1, f == 1/8, s2, f == 3/8, -s2, True, $Failed];
chk["S1: chi_2 (the natural representation V) at g_c is 2 cos(2 pi f1(c)), f1 the age fraction, for all eight classes; ages f1 + f2 = 1 on the twisted classes",
  chiV === (cos2pif /@ ages[[All, 1]]) && AllTrue[Rest[ages], Total[#] == 1 &]];
mck = Table[fRed[Sum[clSize[[c]] chiV[[c]] chiS[[a, c]] chiS[[b, c]], {c, 8}]/48], {a, 8}, {b, 8}];
dynAdj = 2 IdentityMatrix[7] - cart;
chk["S1: McKay graph (V x rho): the nodes E1..E7 = nodeChar carry the E7 Dynkin diagram, and 1 is joined exactly to the rep of E1 (affine E7)",
  mck[[nodeChar, nodeChar]] === dynAdj && mck[[1]] === UnitVector[8, nodeChar[[1]]] && Sort[Prepend[nodeChar, 1]] === Range[8]];
chk["S1: the nodes E1..E7 carry 2, 3, 4, 3', 2', 1', 2''", irrNames[[nodeChar]] === {"2", "3", "4", "3'", "2'", "1'", "2''"}];
autD = Select[Permutations[Range[7]], cart[[#, #]] === cart &];
autM = Select[Permutations[Range[8]], mck[[#, #]] === mck &];
chk["S1: the E7 Dynkin diagram has only the identity automorphism; the McKay graph has two, and only the identity fixes the trivial rep",
  autD === {Range[7]} && Length[autM] == 2 && Select[autM, First[#] == 1 &] === {Range[8]}];
ctl["S1: the A6 chain (nodes 1..6) has a nontrivial flip (the search is not vacuous)", Length[Select[Permutations[Range[6]], cart[[Range[6], Range[6]]][[#, #]] === cart[[Range[6], Range[6]]] &]] == 2];
chk["S1: every class is self-inverse (so every rho is self-dual)", ("invClass" /. gd) === Range[8]];

(* ======================================================================================================================== *)
sec["S2  the orbifold side: B in closed form (Lemma B2), from the insertions of Part B"];
rays = {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}};
chk["S2: Part B's chosen rays are, in order, {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2}", ("chosen" /. rayData) === rays];
iotaB = "iotaB" /. rayData;
(* |n|/k = 1 - 2 f1(c) for every monomial: then (1 - h +- n/k)/2 = {f1 - h/2, f2 - h/2} *)
chk["S2: every monomial mu^n of iota^(k)_c has |n|/k = 1 - 2 f1(c) (k = 4, 6; so the Beta arguments are rho + f1, rho + f2)",
  AllTrue[Flatten[Table[(Abs[#[[1]]]/k == 1 - 2 ages[[c + 1, 1]]) & /@ ((k /. iotaB)[[c]]), {k, {4, 6}}, {c, 7}]], TrueQ]];
chk["S2: the insertions are symmetric Laurent polynomials (a_n = a_{-n})",
  AllTrue[Flatten[Table[Sort[(k /. iotaB)[[c]]] === Sort[{-#[[1]], #[[2]]} & /@ ((k /. iotaB)[[c]])], {k, {4, 6}}, {c, 7}]], TrueQ]];
wF = Table[With[{k = rr[[1]], m = rr[[2]]}, fRed[(-1)^m Total[(#[[2]] z8[4 #[[1]] m/k]) & /@ ((k /. iotaB)[[c]])]]], {rr, rays}, {c, 7}];
chk["S2: w^[k,m]_c = (-1)^m iota^(k)_c(e^{i pi m/k}) is real (no ii)", FreeQ[wF, ii]];
wHand = {{1, 2, 0, 0, -2, -2, 0}, {-1, 0, 0, 0, s2, -s2, 0}, {1, 0, -4, -4, 0, 0, 6}, {1, 0, -4, -4, 0, 0, -6}, {-1, 0, -4, 4, 0, 0, 0},
   {1, 2, 0, 0, 2, 2, 0}, {-1, 0, 0, 0, -s2, s2, 0}, {1, -2, 0, 0, 0, 0, 0}};
chk["S2: w equals the hand table of m6-B Lemma B1 (8 x 7)", Map[fRed, wF - wHand, {2}] === ConstantArray[0, {8, 7}]];
XiB = Table[Prepend[-wF[[r]], 1], {r, 8}];             (* m6-B's Xi: rows (1, -w) *)
detXi = fRed[Det[XiB]];
chk["S2: det Xi = -49152 sqrt2 = -2^14 3 sqrt2 (Xi = rows (1, -w^[k,m]); m6-B Prop. B(iii))", detXi === -49152 s2];
chk["S2: det(D_k Xi) = -sqrt2/1152, det D_q = q^25 (sum of the m: 0+3+0+6+9+4+1+2)",
  fRed[detXi Product[1/(2 rr[[1]]), {rr, rays}]] === -s2/1152 && Total[rays[[All, 2]]] == 25];
(* B with Gamma symbols: rho = -hh/2, z = 2 nu/hh *)
zS = 2 nu/hh;
Bsym = Table[With[{k = rays[[r, 1]], m = rays[[r, 2]]},
    If[c == 1, qq^m Gamma[-hh/2]^2/(2 k zS Gamma[-hh]),
     -qq^m wF[[r, c - 1]] Gamma[ages[[c, 1]] - hh/2] Gamma[ages[[c, 2]] - hh/2]/(2 k Gamma[-hh])]], {r, 8}, {c, 8}];
(* Part B's recipe: B_{r,0} = e^{i pi h m} G(-h,0)/(k z), B_{r,c} = h e^{i pi (h-1) m} sum_n a_n e^{i pi n m/k} G(1-h, n/k)/k *)
gG[s_, b_] := Gamma[Expand[(s + b)/2]] Gamma[Expand[(s - b)/2]]/(2 Gamma[s]);
recipe = Table[With[{k = rays[[r, 1]], m = rays[[r, 2]]},
    If[c == 1, qq^m gG[-hh, 0]/(k zS),
     hh (-1)^m qq^m Sum[nk[[2]] z8[4 nk[[1]] m/k] gG[1 - hh, nk[[1]]/k], {nk, (k /. iotaB)[[c - 1]]}]/k]], {r, 8}, {c, 8}] /. Gamma[1 - hh] -> -hh Gamma[-hh];
dRec = Map[fRed[Numerator[Together[#]]] &, recipe - Bsym, {2}];
chk["S2: Part B's recipe = the closed form in all 64 entries (Gamma symbols independent; Gamma(1-h) = -h Gamma(-h))", dRec === ConstantArray[0, {8, 8}]];
chk["S2: non-vacuity: nonzero entries of B per column (8, 8, 3, 3, 3, 4, 4, 2)", Table[Count[Bsym[[All, c]], x_ /; x =!= 0], {c, 8}] === {8, 8, 3, 3, 3, 4, 4, 2}];
detBclosed = -s2 qq^25 Gamma[-hh/2]^2 Product[Gamma[ages[[c, 1]] - hh/2] Gamma[ages[[c, 2]] - hh/2], {c, 2, 8}]/(1152 zS Gamma[-hh]^8);
chk["S2: det B = -sqrt2 q^25 Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(1152 z Gamma(-h)^8) (Gamma symbols, exact)",
  fRed[Numerator[Together[Det[Bsym] - detBclosed]]] === 0];

(* ======================================================================================================================== *)
sec["S3  the orbifold-side reduction (B Gamma_X)/F in q, and its numerical check against the Gamma functions"];
(* hand formula: (B Gamma_X)_{r,c} = F (-2 q^{m+1}/k) Xi'_{r,c}/(q^2 - chi_V(g_c) q + 1), Xi'_{r,0} = 1, Xi'_{r,c} = w_{r,c} *)
OP = Table[With[{k = rays[[r, 1]], m = rays[[r, 2]]}, (-2 q^(m + 1)/k) If[c == 1, 1, wF[[r, c - 1]]]/(q^2 - chiV[[c]] q + 1)], {r, 8}, {c, 8}];
toNum[x_] := x /. {s2 -> Sqrt[2], ii -> I};
numGX[h0_] := DiagonalMatrix[Join[{Gamma[1 + h0/2]^2}, Table[Gamma[ages[[c, 1]] + h0/2] Gamma[ages[[c, 2]] + h0/2] (h0/2), {c, 2, 8}]]];
numB[h0_] := toNum[Bsym] /. {hh -> h0, nu -> 1, qq -> Exp[I Pi h0]};
numF[h0_] := Pi^2 h0/(2 Gamma[-h0]);
relDev[a_, b_] := Max[Abs[Flatten[a - b]]]/Max[Abs[Flatten[b]]];
hTest = {-31/100 + 27 I/100, -7/10 - I/5, -3/2 + 3 I/10};
(* the S2 controls, refuted NUMERICALLY (a formal difference of Gamma symbols alone would not refute an identity of functions) *)
numRec[h0_] := toNum[recipe] /. {hh -> h0, nu -> 1, qq -> Exp[I Pi h0]};
chk["S2: (numerical form of the S2 identity) Part B's recipe = the closed form at h1 to 1e-60", With[{h0 = N[hTest[[1]], 80]}, relDev[numRec[h0], numB[h0]] < 10^-60]];
ctl["S2: the closed form with the rows of the rays (4,0) and (4,4) exchanged differs from the recipe (relative deviation > 1e-3 at h1)",
  With[{h0 = N[hTest[[1]], 80]}, relDev[numRec[h0], numB[h0][[{6, 2, 3, 4, 5, 1, 7, 8}]]] > 10^-3]];
ctl["S2: the closed form with w^[4,3] replaced by w^[4,1] (the Galois-conjugate row) differs from the recipe (relative deviation > 1e-3 at h1)",
  With[{h0 = N[hTest[[1]], 80]}, relDev[numRec[h0], (toNum[ReplacePart[Bsym, 2 -> (Bsym[[2]] /. s2 -> -s2)]] /. {hh -> h0, nu -> 1, qq -> Exp[I Pi h0]})] > 10^-3]];
devOP = Table[With[{h0 = N[hv, 80]}, relDev[numB[h0].numGX[h0], numF[h0] (toNum[OP] /. q -> Exp[I Pi h0])]], {hv, hTest}];
nt["max relative deviation |B Gamma_X - F OP| at the three h: ", ScientificForm[N[devOP, 3]]];
chk["S3: (B Gamma_X) = F OP numerically (Gamma functions, 80 digits) at three h with Re h < 0: relative deviation < 1e-60", Max[devOP] < 10^-60];
ctl["S3: with chi_V(g_c) replaced by -chi_V(g_c) in the denominators the numerical check fails",
  Module[{op2 = Table[With[{k = rays[[r, 1]], m = rays[[r, 2]]}, (-2 q^(m + 1)/k) If[c == 1, 1, wF[[r, c - 1]]]/(q^2 + chiV[[c]] q + 1)], {r, 8}, {c, 8}], h0 = N[hTest[[1]], 80]},
   relDev[numB[h0].numGX[h0], numF[h0] (toNum[op2] /. q -> Exp[I Pi h0])] > 10^-3]];

(* ======================================================================================================================== *)
sec["S4  the large-radius side: M from its Laurent table, R M, and (R M Gamma_Z D)/F in q"];
Rq = Lookup[eR, "R"] /. qQ -> q;
chk["S4: R of e7-R.m (certified run) = R of d12.m; det R = 16 q^22", Expand[Rq - d12["R"]] === ConstantArray[0, {8, 8}] && Expand[Det[Rq]] === 16 q^22];
ML = d12["Mlaurent"]; Cp = ML["Cpoints"]; Wb = ML["W"]; Rb = ML["R"] /. Complex[a_, b_] :> a + b ii;
jj = {1, 2, 1, 2, 3, 1};
wts = "weights" /. fix;
chk["S4: the tangent weights at the six points are (-2j nu, (2j+2) nu), j = (1, 2, 1, 2, 3, 1)", wts === Table[{-2 j nu, (2 j + 2) nu}, {j, jj}]];
Mform = Table[Which[c <= 6, Cp[[b, c]] Gamma[jj[[c]] hh] Gamma[-(jj[[c]] + 1) hh]/(zz Gamma[-hh]),
     c == 7, (2 Wb[[b]] HarmonicNumber[-1 - hh] + Pi (Rb[[b]] /. ii -> I))/zz, True, Wb[[b]]], {b, 8}, {c, 8}];
chk["S4: d12's M equals the form C_bp G_p/z, (2 W_b H_{-1-h} + pi R_b)/z, W_b built from its Laurent table (64 entries, exact)",
  Expand[d12["M"] - Mform] === ConstantArray[0, {8, 8}]];
chk["S4: Laurent table: C, W in Z[q], R_b in 2i Z[q] (only R_4 = 2i q^10 nonzero)",
  AllTrue[Flatten[{Cp, Wb}], PolynomialQ[#, q] && AllTrue[CoefficientList[#, q], IntegerQ] &] && Rb === {0, 0, 0, 0, 0, 0, 0, 2 ii q^10}];
(* hand formula, per row b of M:
   (M Gamma_Z D)_{b,p}/F = 4 q^{2j+1} C_bp/((q^{2j} - 1)(q^{2j+2} - 1)),
   (M Gamma_Z D)_{b,1C}/F = 4 q (q^2 + 1) W_b/(q^2 - 1)^2 - 2 i q R_b/(q^2 - 1),     (M Gamma_Z D)_{b,omega}/F = -2 i q W_b/(q^2 - 1) *)
MGDF = Table[Which[c <= 6, 4 q^(2 jj[[c]] + 1) Cp[[b, c]]/((q^(2 jj[[c]]) - 1) (q^(2 jj[[c]] + 2) - 1)),
     c == 7, 4 q (q^2 + 1) Wb[[b]]/(q^2 - 1)^2 - 2 ii q Rb[[b]]/(q^2 - 1), True, -2 ii q Wb[[b]]/(q^2 - 1)], {b, 8}, {c, 8}];
LR = Rq.MGDF;
numGZ[h0_] := Module[{g = DiagonalMatrix[Join[Table[Gamma[1 + wts[[p, 1]] h0/2] Gamma[1 + wts[[p, 2]] h0/2] /. nu -> 1, {p, 6}], {Gamma[1 + h0], Gamma[1 + h0]}]]},
   ReplacePart[g, {8, 7} -> -h0 HarmonicNumber[h0] Gamma[1 + h0]]];    (* -(2/z) H_h Gamma(1+h), 2/z = h at nu = 1 *)
numD[h0_] := DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, Pi h0/2}];
numM[h0_] := d12["M"] /. {hh -> h0, zz -> 2/h0, q -> Exp[I Pi h0]};
devLR = Table[With[{h0 = N[hv, 80]}, relDev[Rq.numM[h0].numGZ[h0].numD[h0] /. q -> Exp[I Pi h0], numF[h0] (toNum[LR] /. q -> Exp[I Pi h0])]], {hv, hTest}];
nt["max relative deviation |R M Gamma_Z D - F LR| at the three h: ", ScientificForm[N[devLR, 3]]];
chk["S4: (R M Gamma_Z D) = F LR numerically at three h: relative deviation < 1e-60", Max[devLR] < 10^-60];
GZst = ("GammaZ" /. fr) /. z -> 2 nu/hh;
chk["S4: my Gamma_Z equals the stored Gamma_Z of e7lg-frame.m numerically at h = -31/100 + 27i/100 (nu = 1)",
  With[{h0 = N[hTest[[1]], 60]}, relDev[numGZ[h0], GZst /. {hh -> h0, nu -> 1}] < 10^-50]];

(* ======================================================================================================================== *)
sec["S5  ch_Z from the fixed-point data; ch_X from the characters"];
lamP = "lamP" /. fix; lamC = "lamC" /. fix; degC = ("phiC" /. fix)[[All, 2]];
chk["S5: the degrees on C = E_3 are d_k = delta_k3 (phiC), (lamC)_3 = 24", degC === UnitVector[7, 3] && lamC[[3]] == 24];
chZq = Join[Table[Append[Table[q^(-lamP[[p, k]]), {k, 7}], 1], {p, 6}],
   {Append[Table[q^(-lamC[[k]]), {k, 7}], 1], Append[Table[2 ii degC[[k]] q^(-lamC[[k]]), {k, 7}], 0]}];
chZst = (("chZ" /. fr) /. z -> 2 nu/hh) /. Power[E, y_] :> q^Together[y/(I Pi hh)];
Dsym = DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, Pi hh/(2 nu)}];
chk["S5: D chZq (my ch_Z) = the stored ch_Z of e7lg-frame.m (exact, 64 entries)", Together[Dsym.(chZq /. ii -> I) - chZst] === ConstantArray[0, {8, 8}]];
chX = Transpose[chiS];        (* (ch_X)_{c, rho} = chi_rho(g_c) *)
chXst = ("chXw" /. fr);
chk["S5: ch_X = the stored ch_X of e7lg-frame.m (via zeta_48)", Map[wToS, chXst, {2}] === chX];
MK = "MK" /. mkx;
chk["S5: M_K (LR7/p2 exact) has the stated columns: O_1 -> O_Z, O_1' -> O(phi_6), O_2 -> q O(phi_1) + q^-1 O_Z, ..., O_4 -> q^15 O(phi_3) + (q^-3 + q^-5 + q^-7) O_Z",
  Together[MK - Transpose[{UnitVector[8, 8], UnitVector[8, 6], q UnitVector[8, 1] + q^-1 UnitVector[8, 8], q^5 UnitVector[8, 5] + q^-5 UnitVector[8, 8],
       q^4 UnitVector[8, 7] + q^-4 UnitVector[8, 8], q^8 UnitVector[8, 2] + (q^-2 + q^-6) UnitVector[8, 8],
       q^10 UnitVector[8, 4] + (q^-4 + q^-6) UnitVector[8, 8], q^15 UnitVector[8, 3] + (q^-3 + q^-5 + q^-7) UnitVector[8, 8]}]] === ConstantArray[0, {8, 8}]];
chAt = "chAt" /. mkx; chRankC = "chRankC" /. mkx; chDegC = "chDegC" /. mkx;
chk["S5: localisation consistency of M_K with the cluster data of LR7/p2: (ch_Z M_K) at the six points = the fibre characters of R_rho, at 1_C = the rank part, at omega_C/(2i) = the degree part",
  Together[chZq[[1 ;; 6]].MK - chAt] === ConstantArray[0, {6, 8}] && Together[chZq[[7]].MK - chRankC] === ConstantArray[0, 8] &&
   fZeroQ[Total[(chZq[[8]]/(2 ii)).MK - chDegC]] && AllTrue[(chZq[[8]]/(2 ii)).MK - chDegC, fZeroQ]];
ctl["S5: M_K with the columns 3 and 3' exchanged contradicts the fibre characters", someNonZero[chZq[[1 ;; 6]].MK[[All, {1, 2, 3, 4, 5, 7, 6, 8}]] - chAt]];

(* ======================================================================================================================== *)
sec["S6  THE ASSEMBLED IDENTITY (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X, i.e. LR chZq M_K = OP ch_X, in Q(sqrt2, i)(q)"];
lhs = LR.chZq.MK; rhs = OP.chX;
idOK = Table[fZeroQ[lhs[[i, j]] - rhs[[i, j]]], {i, 8}, {j, 8}];
chk["S6: THE IDENTITY holds in all 64 entries (numerators reduced modulo s2^2 - 2, ii^2 + 1; denominators nonzero)", Count[Flatten[idOK], True] == 64];
chk["S6: non-vacuity: all 64 entries of OP ch_X are certified nonzero", Count[Flatten[Map[fNonZeroQ, rhs, {2}]], True] == 64];
chk["S6: both sides lie in Q(q) (the norm trick succeeds for all 64 entries of each side)", ! MemberQ[Flatten[Map[toQq, {lhs, rhs}, {3}]], $Failed]];
nt["example (ray {4,0}, rho = 1): OP ch_X = ", InputForm[Factor[toQq[rhs[[1, 1]]]]], "   (= 2/(sin(pi h) sin(4 pi h)) = -8 q^5/((q^2-1)(q^8-1)))"];
chk["S6: the example entry is -8 q^5/((q^2 - 1)(q^8 - 1))", Together[toQq[rhs[[1, 1]]] + 8 q^5/((q^2 - 1) (q^8 - 1))] === 0];
ctl["S6: M_K with the columns 2 and 2' exchanged breaks the identity", someNonZero[LR.chZq.MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]] - rhs]];
ctl["S6: ch_X with the columns 3 and 3' exchanged breaks the identity", someNonZero[lhs - OP.chX[[All, {1, 2, 3, 4, 5, 7, 6, 8}]]]];
ctl["S6: R(1) in place of R(q) breaks the identity", someNonZero[(Rq /. q -> 1).MGDF.chZq.MK - rhs]];
ctl["S6: one Laurent coefficient of M changed (C_{1, E2&E1} = 1 -> q) breaks the identity",
  someNonZero[Rq.ReplacePart[MGDF, {1, 1} -> q MGDF[[1, 1]]].chZq.MK - rhs]];
ctl["S6: chZq with its omega_C entry 2i replaced by 2 breaks the identity", someNonZero[LR.ReplacePart[chZq, {8, 3} -> chZq[[8, 3]]/ii].MK - rhs]];
ctl["S6: the lift of the ray (6,9) replaced by m = -3 (same direction mu = -i, q^9 -> q^-3) breaks the identity",
  someNonZero[lhs - ReplacePart[OP, 5 -> q^-12 OP[[5]]].chX]];
ctl["S6: the rows (4,0) and (4,4) of the orbifold side exchanged (a ray-order mismatch with R) break the identity", someNonZero[lhs - OP[[{6, 2, 3, 4, 5, 1, 7, 8}]].chX]];
ctl["S6: the Galois conjugate s2 -> -s2 applied to the orbifold side alone breaks the identity", someNonZero[lhs - (OP /. s2 -> -s2).chX]];

(* ======================================================================================================================== *)
sec["S7  U_K computed: V := (LR chZq)^{-1} (OP ch_X) over Q(q); V = M_K; GL_8(Z[q, 1/q]); det -q^43"];
Pq = Map[toQq, LR.chZq, {2}]; Qq = Map[toQq, rhs, {2}];
chk["S7: P := LR chZq and Q := OP ch_X lie in Q(q) entrywise", FreeQ[{Pq, Qq}, $Failed]];
detP = Factor[Together[Det[Pq]]];
nt["det P = ", InputForm[detP]];
chk["S7: det P is a nonzero element of Q(q)", detP =!= 0];
(* run 1 computed Inverse[Pq].Qq here and did not finish within the limit; the unique solution of P V = Q is now characterised by
   P M_K = Q with det P != 0, and V is also computed by LinearSolve at the end (S12) *)
chk["S7: P M_K = Q over Q(q) in all 64 entries; as det P != 0, the unique V with P V = Q is V = M_K (U_K = M_K)", Together[Pq.MK - Qq] === ConstantArray[0, {8, 8}]];
Vm = MK;
chk["S7: V = M_K has integer Laurent entries, det V = -q^43, V^{-1} has integer Laurent entries", AllTrue[Flatten[Vm], lpQ] && Together[Det[Vm]] === -q^43 && AllTrue[Flatten[Together[Inverse[Vm]]], lpQ]];
chk["S7: classical limit: V(1) sends O_1 to O_Z and O_rho to O(phi_{k(rho)}) + (dim rho - 1) O_Z",
  Module[{v1 = Vm /. q -> 1}, v1[[All, 1]] === UnitVector[8, 8] && AllTrue[Range[2, 8], v1[[All, #]] === UnitVector[8, First[FirstPosition[nodeChar, #]]] + (dims[[#]] - 1) UnitVector[8, 8] &]]];
ctl["S7: with R[{4,3}, column 3] = q^2 -> q^4 (P' invertible) P' M_K != Q, so the solution V' is not M_K",
  Module[{Pp = Map[toQq, ReplacePart[Rq, {2, 3} -> q^4].MGDF.chZq, {2}]}, FreeQ[Pp, $Failed] && Together[Det[Pp]] =!= 0 && someNonZero[Pp.MK - Qq]]];

(* ======================================================================================================================== *)
sec["S8  symplecticity, directly: M_K(1/q)^T S_Z M_K(q) = S_X with S = F(-z)^T eta F(z)/c(z), c(z) = -4 pi^2/(z^2 q)"];
(* hand formulas (REPORT section 3): at the point p (weights -2j, 2j+2):  [Gamma_Z(-z) eta_Z Gamma_Z(z)]_pp/c = -q^{2j+2}/((q^{2j}-1)(q^{2j+2}-1));
   on C: column V of F_Z(z) is Gamma(1+h) q^{e_V} (1, (2/z)(pi i d_V - H_h)), e_V = -(lamC)_V; the pairing of V (at -z) with W (at z) is
   c(z) q^{e_W - e_V + 2} ((q^2 + 1) + (d_W - d_V)(q^2 - 1))/(q^2 - 1)^2;  on X: [Gamma_X(-z) eta_X Gamma_X(z)]/c = diag(1/(48 (1 - 1/q)^2), 1/(|C(g_c)| (1 - chi_V(g_c)/q + 1/q^2))). *)
lamPx = Map[Append[#, 0] &, lamP]; lamCx = Append[lamC, 0]; degCx = Append[degC, 0];
pf[j_] := -q^(2 j + 2)/((q^(2 j) - 1) (q^(2 j + 2) - 1));
cTerm[v_, wv_] := q^((-lamCx[[wv]]) - (-lamCx[[v]]) + 2) ((q^2 + 1) + (degCx[[wv]] - degCx[[v]]) (q^2 - 1))/(q^2 - 1)^2;
SZ = Table[Sum[q^(lamPx[[p, v]] - lamPx[[p, wv]]) pf[jj[[p]]], {p, 6}] + cTerm[v, wv], {v, 8}, {wv, 8}];
xd = Join[{1/(48 (1 - 1/q)^2)}, Table[1/(centOrd[[c]] (1 - chiV[[c]]/q + 1/q^2)), {c, 2, 8}]];
SX = Transpose[chX].DiagonalMatrix[xd].chX;
chk["S8: S_Z/c (my localisation-type formula) = the stored chi_Z of e7lg-frame.m (64 entries)", Together[SZ - ("chiZ" /. fr)] === ConstantArray[0, {8, 8}]];
chk["S8: S_X/c (class sum) = the stored chi_X of e7lg-frame.m (64 entries)", matZeroQ[SX - ("chiX" /. fr)]];
symp = Transpose[MK /. q -> 1/q].SZ.MK - SX;
chk["S8: M_K(1/q)^T S_Z M_K(q) = S_X in all 64 entries; with U = F_Z M_K F_X^{-1} this is U(-z)^T eta_Z U(z) = eta_X", matZeroQ[symp]];
ctl["S8: M_K(q)^T in place of M_K(1/q)^T fails", someNonZero[Transpose[MK].SZ.MK - SX]];
ctl["S8: the C-term without its degree part (the omega_C row of ch_Z dropped) fails",
  someNonZero[Transpose[MK /. q -> 1/q].Table[Sum[q^(lamPx[[p, v]] - lamPx[[p, wv]]) pf[jj[[p]]], {p, 6}] + q^(lamCx[[v]] - lamCx[[wv]] + 2) (q^2 + 1)/(q^2 - 1)^2, {v, 8}, {wv, 8}].MK - SX]];
ctl["S8: M_K with the columns 2, 2' exchanged is not an isometry", someNonZero[Transpose[(MK /. q -> 1/q)[[All, {1, 2, 4, 3, 5, 6, 7, 8}]]].SZ.MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]] - SX]];
(* numerical: the hand formulas for S_Z, S_X against the Gamma-function framings at h1 *)
numChZ[h0_] := numD[h0].(toNum[chZq] /. q -> Exp[I Pi h0]);
etaZn = ("etaZ" /. fix) /. nu -> 1; etaXn = ("etaX" /. fr) /. nu -> 1;
cN[h0_] := -Pi^2 h0^2/Exp[I Pi h0];        (* c(z) = -4 pi^2/(z^2 q), z = 2/h0 *)
devS = With[{h0 = N[hTest[[1]], 80]}, {relDev[Transpose[numGZ[-h0].numChZ[-h0]].etaZn.numGZ[h0].numChZ[h0], cN[h0] (SZ /. q -> Exp[I Pi h0])],
    relDev[Transpose[numGX[-h0].toNum[chX]].etaXn.numGX[h0].toNum[chX], cN[h0] (toNum[SX] /. q -> Exp[I Pi h0])]}];
nt["relative deviations of the two framing pairings from c(z) S at h1: ", ScientificForm[N[devS, 3]]];
chk["S8: the framing pairings F(-z)^T eta F(z) equal c(z) S_Z and c(z) S_X numerically (80 digits, < 1e-60)", Max[devS] < 10^-60];

(* ======================================================================================================================== *)
sec["S9  numerical sanity of the whole statement with U = (R M)^{-1} B from the closed forms (no M_K used for U)"];
numU[h0_] := Inverse[Rq.numM[h0] /. q -> Exp[I Pi h0]].numB[h0];
hU = {-31/100 + 27 I/100, -1/4 + I/10^6, -3/4 + I/10^6, -1/4};
Do[With[{h0 = N[hv, 90]}, Module[{U = numU[h0], UK, dUK, symp0},
    If[hv === -1/4, chk["S9: at the odd quarter h = -1/4 the matrix U = (R M)^{-1} B is finite (max |U_ij| < 10)", Max[Abs[Flatten[U]]] < 10],
     UK = Inverse[numChZ[h0]].Inverse[numGZ[h0]].U.numGX[h0].toNum[chX];
     dUK = relDev[UK, MK /. q -> Exp[I Pi h0]];
     symp0 = Max[Abs[Flatten[Transpose[numU[-h0]].etaZn.U - etaXn]]];
     nt["h = ", hv, ":  |U_K - M_K|/|M_K| = ", ScientificForm[N[dUK, 3]], ",  |U(-z)^T eta_Z U(z) - eta_X| = ", ScientificForm[N[symp0, 3]]];
     chk["S9: at h = " <> ToString[hv, InputForm] <> ": U_K = M_K (rel. < 1e-30) and U(-z)^T eta_Z U(z) = eta_X (< 1e-30), U from the closed forms of R M and B",
      dUK < 10^-30 && symp0 < 10^-30]]]], {hv, hU}];

(* ======================================================================================================================== *)
sec["S10  determinants and exceptional sets"];
detChZ = Factor[toQq[Det[chZq]/(2 ii)]];
nt["det chZq/(2i) = ", InputForm[detChZ]];
cycOK[p_] := AllTrue[FactorList[p], MemberQ[{q, q - 1, q + 1, q^2 + 1, q^2 + q + 1, q^2 - q + 1}, #[[1]]] || NumberQ[#[[1]]] &];
chk["S10: det ch_Z = (2 pi i/z) PZ with PZ = q^-116 Phi1^6 Phi2^6 Phi4^2 Phi3 Phi6 (zeros: q^4 = 1 or q^6 = 1, h in (1/2)Z u (1/3)Z)",
  Together[detChZ - q^-116 (q - 1)^6 (q + 1)^6 (q^2 + 1)^2 (q^2 + q + 1) (q^2 - q + 1)] === 0];
PAm = Factor[toQq[16 q^22 Det[Join[Cp, Transpose[{Rb/(2 ii), Wb}], 2]]]];
nt["16 q^22 det[C | R/(2i) | W] = ", InputForm[PAm]];
chk["S10: det A^{-1}_K = (2 pi i/z) PA prod_p Gamma(j h) Gamma(-(j+1) h)/(z^6 Gamma(-h)^6), PA = 16 q^22 det[C | R/(2i) | W] = -16 q^78 Phi1^6 Phi2^6 Phi4^2 Phi3 Phi6",
  Together[PAm + 16 q^78 (q - 1)^6 (q + 1)^6 (q^2 + 1)^2 (q^2 + q + 1) (q^2 - q + 1)] === 0 && cycOK[Numerator[PAm]]];
chk["S10: det ch_X = 9216 sqrt2, (det ch_X)^2 = prod_c |C(g_c)|", fRed[Det[chX]] === 9216 s2 && 9216^2 2 == Times @@ centOrd];
chk["S10: det M_K = -q^43", Together[Det[MK]] === -q^43];
(* poles in Re h < 0, on the window [-6, 0) in steps of 1/24: Gamma(f + h/2) at h = -2(f + n); Gamma(1 + b h), b in {2,3,4} and Gamma(1 + h), H_h at -n/b *)
win = Range[-144, -1]/24;
polesGX = Select[win, Function[h0, (IntegerQ[-h0/2] && -h0/2 >= 1) || AnyTrue[Flatten[Rest[ages]], Function[f, IntegerQ[-h0/2 - f] && -h0/2 - f >= 0]]]];
bZ = Union[Append[(wts[[All, 2]] /. nu -> 1)/2, 1]];      (* Gamma(1 + b h): b = (j+1) at the points, 1 on C (also H_h) *)
chk["S10: the Gamma_Z factors with poles in Re h < 0 are Gamma(1 + b h), b in {1, 2, 3, 4} (the factors Gamma(1 - j h) have none)", bZ === {1, 2, 3, 4}];
polesGZ = Select[win, Function[h0, AnyTrue[bZ, IntegerQ[# h0] &]]];
SXw = Select[win, IntegerQ[4 #] || IntegerQ[3 #] &]; PJw = Select[win, IntegerQ[2 #] || IntegerQ[3 #] &];
chk["S10: on [-6, 0): poles of Gamma_X = poles of Gamma_Z = S_X; S_X minus P_J = the odd quarters; max S_X = -1/4, max P_J = -1/3",
  polesGX === SXw && polesGZ === SXw && Complement[SXw, PJw] === Select[win, IntegerQ[4 #] && ! IntegerQ[2 #] &] && Max[SXw] == -1/4 && Max[PJw] == -1/3];
chk["S10: det A^{-1}_K at the odd quarters: PA has no root at a primitive 8th root of unity, and the Gamma factors Gamma(j h), Gamma(-(j+1) h) are finite there",
  AllTrue[Range[0, 23], Function[n, With[{h0 = -(2 n + 1)/4}, ! fZeroQ[(PAm /. q -> z8[-(2 n + 1)])] && AllTrue[Flatten[Table[{j h0, -(j + 1) h0}, {j, jj}]], ! (IntegerQ[#] && # <= 0) &]]]]];

(* ======================================================================================================================== *)
sec["S11  cross-checks against the outputs of m6-B and m6-K (read only; not used above)"];
E7M6 = (Global`pkgVSP <> "/e7lr6");
B6 = Global`pkgGet[E7M6 <> "/m6-B/data/B.m"]; K6 = Global`pkgGet[E7M6 <> "/m6-K/data/K.m"];
chk["S11: m6-B's Xi equals mine (Sqrt[2] -> s2)", Map[fRed, (("Xi" /. B6) /. Sqrt[2] -> s2) - XiB, {2}] === ConstantArray[0, {8, 8}]];
chk["S11: m6-K's OPside equals my OP and its LRside equals my LR (R M route) in all 64 + 64 entries",
  matZeroQ[(("OPside" /. K6) /. {Sqrt[2] -> s2, Power[2, -1/2] -> s2/2}) - OP] && matZeroQ[(("LRside" /. K6) /. Complex[a_, b_] :> a + b ii) - LR]];
chk["S11: m6-K's M_K equals LR7/p2's", Together[("MK" /. K6) - MK] === ConstantArray[0, {8, 8}]];

sec["S12  V computed explicitly by LinearSolve over Q(q) (the redundant form of S7; time-boxed to 200 s)"];
VmLS = TimeConstrained[Together[LinearSolve[Pq, Qq]], 200, $Aborted];
If[VmLS === $Aborted, nt["LinearSolve did not finish within 200 s; S7 (P M_K = Q, det P != 0) stands"],
  chk["S12: V = LinearSolve(P, Q) equals M_K in all 64 entries", Together[VmLS - MK] === ConstantArray[0, {8, 8}]]];

sec["SUMMARY"];
Print["  checks: ", nP, " passed (controls included), ", nF, " failed;  controls: ", nCd, " of ", nC, " detected;  run time ", Round[AbsoluteTime[] - T00, 0.1], " s"];
If[nF == 0 && nCd == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
