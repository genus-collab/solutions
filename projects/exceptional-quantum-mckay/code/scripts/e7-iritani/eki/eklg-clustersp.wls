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
(* eklg-clustersp.wls : Part K1 for type E_T (T = 6, 7, 8) over a prime field F_p -- the C^x-fixed G-clusters of Z = G-Hilb(C^2), the
   tautological bundles and the McKay matrix, by the method of e6lg-clusters.wls (matrix units, quotient patterns, Schubert charts), with all
   linear algebra and the chart equations over F_p, p = 1 mod 240 (so that F_p contains the 120th roots of unity: i, sqrt2, sqrt3, sqrt5 are the
   images of their expressions in w = zeta_N of the group data under w -> r, r a primitive N-th root of unity mod p; the character table of the
   group data is then the character table mod p of the representations built here).  The clusters are defined over a number field and the
   statements used (ranks, the solution sets of the chart equations, the Hilbert functions, the Pluecker degrees) specialise to F_p for all but
   finitely many p; T = 6 is the regression test against the exact computation of e6lg-clusters.wls over Q(i, sqrt3).
   Patterns: EXHAUSTIVE for T = 6, 7; for T = 8 (argument "predicted") only the patterns predicted by the candidate McKay matrix (eklg-mkformula.wls)
   at the np isolated fixed points and on C: completeness then follows from the fixed-point count (the fixed locus of Z is np points and the curve C,
   eklg-frame.wls; distinct homogeneous clusters are distinct fixed points).
   Output: the fixed-point data of R_rho, [R_rho] by localisation, compared with the candidate EXACTLY; the McKay isometry.
   Arguments: T [p] [mode: "all" (default for 6, 7) or "predicted" (default for 8)].  Writes eki/data/e<T>lg-clustersp.m.  PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
pp = If[Length[args] >= 2 && StringTrim[args[[2]]] =!= "", ToExpression[args[[2]]], Module[{k = 4200}, While[! PrimeQ[1 + 240 k], k++]; 1 + 240 k]];
mode = If[Length[args] >= 3, StringTrim[args[[3]]], If[TT == 8, "predicted", "all"]];
gd = Global`pkgGet[(Global`TCProj <> "/scripts/data/e") <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
{irrNames, clSize, dims, chiW, nodeChar, Cart, cyc} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "Cart", "cyclotomic"} /. gd;
fr = Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"]; {kAt, kC, chiZ, chiX, Nw, ptNames, wts} = {"kAt", "kC", "chiZ", "chiX", "Nw", "ptNames", "wts"} /. fr;
fx = Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-fix.m"]; pts = "pts" /. fx; cN = "cN" /. fx;
MKcand = "MK" /. Global`pkgGet[dataDir <> "/e" <> ToString[TT] <> "lg-mkformula.m"];
ncl = Length[dims]; rk = ncl - 1; nG = Total[dims^2]; np = Length[pts];
Print["eklg-clustersp.wls   ", DateString[], "   type E", TT, ", |G| = ", nG, ", p = ", pp, ", mode ", mode];
chk["p is prime and p = 1 mod 240", PrimeQ[pp] && Mod[pp, 240] == 1];
(* ---------- F_p and the images of the constants ---------- *)
rr = PowerMod[PrimitiveRoot[pp], (pp - 1)/Nw, pp];
chk["r is a primitive N-th root of unity mod p and a root of the cyclotomic polynomial of the group data", MultiplicativeOrder[rr, pp] == Nw && Mod[cyc /. w -> rr, pp] == 0];
wP[e_] := Mod[e /. w -> rr, pp];
iP = Mod[rr^(Nw/4), pp]; s2P = Mod[rr^(Nw/8) + PowerMod[rr, -Nw/8, pp], pp]; s3P = Mod[rr^(Nw/12) + PowerMod[rr, -Nw/12, pp], pp];
s5P = If[Mod[Nw, 5] == 0, Mod[1 + 2 (rr^(Nw/5) + PowerMod[rr, -Nw/5, pp]), pp], 0];
chk["the images satisfy i^2 = -1, sqrt2^2 = 2, sqrt3^2 = 3 (and sqrt5^2 = 5 for T = 8) mod p", Mod[iP^2 + 1, pp] == 0 && Mod[s2P^2 - 2, pp] == 0 && Mod[s3P^2 - 3, pp] == 0 && (TT != 8 || Mod[s5P^2 - 5, pp] == 0)];
sqP[2] = s2P; sqP[3] = s3P; sqP[5] = s5P;
toP[x_] := Module[{y = x /. Complex[a_, b_] :> a + b iP}, y = y /. Power[n_Integer, e_Rational] /; Denominator[e] == 2 :> sqP[n]^(2 e); y = Together[y];
   If[! NumberQ[y], Print["toP: not a number: ", x]; Abort[]]; Mod[Numerator[y] PowerMod[Denominator[y], -1, pp], pp]];
toPm[m_] := Map[toP, m, {ArrayDepth[m]}];      (* at the ENTRY level: level {-1} would map toP over the atoms inside an entry such as (-1 + I Sqrt[3])/2 *)
invP[x_] := PowerMod[x, -1, pp];
rkP[M_] := If[M === {} || M[[1]] === {}, 0, MatrixRank[M, Modulus -> pp]];
rrefP[M_] := If[M === {} || M[[1]] === {}, {}, DeleteCases[RowReduce[M, Modulus -> pp], {0 ..}]];
nullP[M_] := If[M === {}, {}, NullSpace[M, Modulus -> pp]];

(* ============================== S0  the group, exactly, and its representations ============================== *)
section["S0  the binary polyhedral group as quaternions, its classes and its irreducible representations (exact), then mod p"];
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand[{a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2}];
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := {{a + I b, c + I d}, {-c + I d, a - I b}};
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2;
closure[gens_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gens, {e0}]];
phiG = (1 + Sqrt[5])/2;
gens = Switch[TT, 6, {qi, c6}, 7, {qi, c6, {1, 1, 0, 0}/Sqrt[2]}, 8, {qi, c6, Expand[{phiG, (Sqrt[5] - 1)/2, 1, 0}/2]}];
GG = closure[gens]; nGG = Length[GG];
chk["the group generated has |G| = " <> ToString[nG] <> " elements", nGG == nG];
gi = Association[Table[GG[[j]] -> j, {j, nGG}]];
ord[g_] := Module[{k = 1, h = g}, While[h =!= e0, h = qmul[h, g]; k++]; k];
conjCl[g_] := Union[Table[qmul[x, qmul[g, qconj[x]]], {x, GG}]];
cls = DeleteDuplicates[conjCl /@ GG];
chk["the number of conjugacy classes is rank + 1", Length[cls] == ncl];
T2 = closure[{qi, c6}];
(* the matrices of the irreducible representations, exactly *)
Tm[d_, g_] := Module[{m = mat[g]}, Transpose[Table[PadRight[CoefficientList[Expand[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], {i, 0, d}]]];
kIdx[g_] := Module[{Q8 = Select[T2, Count[#, 0] == 3 &], c3 = qmul[c6, c6]}, Which[MemberQ[Q8, g], 0, MemberQ[Q8, qmul[qconj[c3], g]], 1, True, 2]];
om = (-1 + I Sqrt[3])/2; omPow[k_] := {1, om, Expand[om^2]}[[Mod[k, 3] + 1]];
rotAbs[g_] := Table[Abs[Expand[qmul[g, qmul[UnitVector[4, j + 1], qconj[g]]]][[i + 1]]], {i, 3}, {j, 3}];   (* the permutation of the axes (octahedral) *)
s3std[g_] := Module[{P = rotAbs[g], b1 = {1, -1, 0}, b2 = {0, 1, -1}, co}, co[v_] := {v[[1]], -v[[3]]}; Transpose[{co[P . b1], co[P . b2]}]];
galois5[m_] := m /. Sqrt[5] -> -Sqrt[5];
irrMats = Switch[TT,
   6, {Function[g, {{1}}], Function[g, {{omPow[kIdx[g]]}}], Function[g, {{omPow[-kIdx[g]]}}], Function[g, mat[g]], Function[g, omPow[kIdx[g]] mat[g]], Function[g, omPow[-kIdx[g]] mat[g]], Function[g, Tm[2, g]]},
   7, Module[{sg}, sg[g_] := If[MemberQ[T2, g], 1, -1];
     {Function[g, {{1}}], Function[g, {{sg[g]}}], Function[g, mat[g]], Function[g, sg[g] mat[g]], Function[g, s3std[g]], Function[g, Tm[2, g]], Function[g, sg[g] Tm[2, g]], Function[g, KroneckerProduct[mat[g], s3std[g]]]}],
   8, {Function[g, {{1}}], Function[g, mat[g]], Function[g, galois5[mat[g]]], Function[g, Tm[2, g]], Function[g, galois5[Tm[2, g]]], Function[g, KroneckerProduct[mat[g], galois5[mat[g]]]],
     Function[g, Tm[3, g]], Function[g, Tm[4, g]], Function[g, Tm[5, g]]}];
(* identify with the group-data labels: class values numerically *)
repsC = First /@ cls;
chiMine = Table[N[Tr[irrMats[[a]][g]], 30], {a, ncl}, {g, repsC}];
chiDataC = N[chiW /. w -> Exp[2 Pi I/Nw], 30];
(* match classes: column j of the data table <-> my class via the V-character and the order, then irreps by rows *)
Vdata = First[First[Position[irrNames, "2"]]];
vMine = Table[N[2 g[[1]], 30], {g, repsC}];
classPerm = Table[Module[{c = Select[Range[ncl], Abs[vMine[[#]] - chiDataC[[Vdata, j]]] < 10^-20 && Length[cls[[#]]] == clSize[[j]] &]}, c], {j, ncl}];
(* resolve ties by the full rows of the characters *)
Module[{cands = Tuples[classPerm], okp},
  okp = Select[cands, DuplicateFreeQ[#] && Module[{t = chiMine[[All, #]]}, Sort[Round[t, 10^-15]] === Sort[Round[chiDataC, 10^-15]]] &];
  classOrder = If[okp === {}, $Failed, First[okp]]];
chk["the classes of the constructed group match the group-data classes (V-character, class size, character rows)", classOrder =!= $Failed];
irrMap = Table[First[Select[Range[ncl], Max[Abs[chiMine[[#, classOrder]] - chiDataC[[a]]]] < 10^-20 &], Missing[]], {a, ncl}];
chk["every data irrep is realised by exactly one constructed representation (the characters agree)", FreeQ[irrMap, Missing] && DuplicateFreeQ[irrMap]];
irrOfData = irrMats[[irrMap]];                                                       (* irrOfData[[a]] realises irrNames[[a]] *)
chk["each constructed representation is a homomorphism (30 random pairs each)", SeedRandom[240]; And @@ Flatten[Table[Module[{g = RandomChoice[GG], h = RandomChoice[GG]},
      Expand[irrOfData[[a]][qmul[g, h]] - irrOfData[[a]][g] . irrOfData[[a]][h]] === 0 irrOfData[[a]][g]], {a, ncl}, {30}]]];

(* ============================== S1  mod p: R_d, the invariants, R/n ============================== *)
section["S1  the action on R_d mod p, the invariants and the degree bound"];
Dmax = Switch[TT, 6, 12, 7, 18, 8, 30];
matP = Association[Table[g -> toPm[mat[g]], {g, GG}]];
TmP[d_, g_] := Module[{m = matP[g]}, Transpose[Table[Mod[PadRight[CoefficientList[Expand[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], pp], {i, 0, d}]]];
TT0 = Table[Table[TmP[d, g], {g, GG}], {d, 0, Dmax}];
Print["  R_d mod p built for d <= ", Dmax, tm[]];
invSpaceP[d_] := rrefP[Transpose[Mod[Total[TT0[[d + 1]]] invP[nG], pp]]];
invDegs = Select[Range[1, Dmax], invSpaceP[#] =!= {} &];
Print["  degrees <= ", Dmax, " carrying invariants: ", invDegs];
xMat[d_] := Table[If[r == c, 1, 0], {r, d + 2}, {c, d + 1}]; yMat[d_] := Table[If[r == c + 1, 1, 0], {r, d + 2}, {c, d + 1}];
r1Times[d_, B_] := If[B === {}, {}, Mod[Join[B . Transpose[xMat[d]], B . Transpose[yMat[d]]], pp]];
nRows[d_] := Module[{rows = {}}, Do[If[e >= 1 && invSpaceP[e] =!= {}, Module[{B = invSpaceP[e]}, Do[B = r1Times[f, B], {f, e, d - 1}]; rows = Join[rows, B]]], {e, 1, d}]; rows];
hilbN = Table[d + 1 - rkP[nRows[d]], {d, 0, Dmax}];
Print["  Hilbert function of R/n: ", hilbN];
chk["R/n vanishes in degree " <> ToString[Dmax] <> " (every cluster lives in degrees < " <> ToString[Dmax] <> ")", Last[hilbN] == 0];

(* ============================== S2  matrix units and transfer data ============================== *)
section["S2  multiplicities, matrix units E_ij mod p, weight-1 spaces, multiplication transfer"];
irrP = Table[Association[Table[g -> toPm[irrOfData[[a]][g]], {g, GG}]], {a, ncl}];
msD = Table[Module[{}, Mod[Sum[toP[Tr[irrOfData[[a]][qconj[g]]]] Tr[TT0[[d + 1, gi[g]]]], {g, GG}] invP[nG], pp]], {d, 0, Dmax}, {a, ncl}];
chk["the multiplicities sum correctly: sum_a dim_a ms(d, a) = d + 1 (as integers < p)", And @@ Table[dims . msD[[d + 1]] == d + 1, {d, 0, Dmax}]];
Eunit[d_, a_, i_, j_] := Mod[dims[[a]] invP[nG] Sum[irrP[[a]][qconj[g]][[j, i]] TT0[[d + 1, gi[g]]], {g, GG}], pp];
E11 = Table[Eunit[d, a, 1, 1], {d, 0, Dmax}, {a, ncl}];
UU = Table[rrefP[Transpose[E11[[d + 1, a]]]], {d, 0, Dmax}, {a, ncl}];
chk["dim U_a(R_d) = ms(d, a) for all d, a", And @@ Flatten[Table[Length[UU[[d + 1, a]]] == msD[[d + 1, a]], {d, 0, Dmax}, {a, ncl}]]];
pivOf[R_] := Table[First[Flatten[Position[R[[i]], x_ /; x != 0, 1, 1]]], {i, Length[R]}];
coordsP[d_, a_, v_] := Module[{R = UU[[d + 1, a]], pv}, pv = pivOf[R]; v[[pv]]];
E1k = Table[Table[Eunit[d, a, 1, k], {k, dims[[a]]}], {d, 0, Dmax}, {a, ncl}];
Ek1 = Table[Table[Eunit[d, a, k, 1], {k, dims[[a]]}], {d, 0, Dmax}, {a, ncl}];
Print["  matrix units built", tm[]];
adj = Table[Mod[Sum[toP[Tr[mat[g]] Tr[irrOfData[[a]][g]] Tr[irrOfData[[b]][qconj[g]]]], {g, GG}] invP[nG], pp], {a, ncl}, {b, ncl}];
trans = Association[];
Do[If[msD[[d + 1, b]] > 0 && msD[[d + 2, a]] > 0 && adj[[a, b]] == 1,
   Do[trans[{d, b, i, a}] = Table[coordsP[d + 1, a, Mod[E1k[[d + 2, a, k]] . (mm . UU[[d + 1, b, i]]), pp]], {mm, {xMat[d], yMat[d]}}, {k, dims[[a]]}], {i, msD[[d + 1, b]]}]], {d, 0, Dmax - 1}, {b, ncl}, {a, ncl}];
Print["  transfer data for ", Length[trans], " quadruples", tm[]];

(* ============================== S3  patterns ============================== *)
section["S3  the quotient patterns (" <> mode <> ")"];
degListOf[chP_] := Module[{e = Expand[chP /. q -> 1/qq]}, If[PolynomialQ[e, qq] && And @@ (NonNegative /@ CoefficientList[e, qq]), Flatten[Table[ConstantArray[d, Coefficient[e, qq, d]], {d, 0, Exponent[e, qq]}]], $Failed]];
predPat = Module[{pat, chAt, chCr},
   chAt = Table[Expand[Sum[MKcand[[k, a]] q^(kAt[[p, k]]), {k, rk + 1}]], {p, np}, {a, ncl}];
   chCr = Table[Expand[Sum[MKcand[[k, a]] q^(kC[[k, 1]]), {k, rk + 1}]], {a, ncl}];
   Join[Table[Association[Flatten[Table[Module[{dl = degListOf[chAt[[p, a]]]}, If[dl === $Failed, {{-1, a} -> -1}, Table[{d, a} -> Count[dl, d], {d, Union[dl]}]]], {a, ncl}], 1]], {p, np}],
    {Association[Flatten[Table[Module[{dl = degListOf[chCr[[a]]]}, If[dl === $Failed, {{-1, a} -> -1}, Table[{d, a} -> Count[dl, d], {d, Union[dl]}]]], {a, ncl}], 1]]}]];
chk["the candidate McKay matrix predicts at every fixed point and on C a character sum_d mult_d q^-d with nonnegative multiplicities and total dimension |G|",
  FreeQ[predPat, -1] && And @@ Table[Total[KeyValueMap[dims[[#1[[2]]]] #2 &, pt]] == nG, {pt, predPat}]];
patterns = If[mode === "predicted", predPat,
   Module[{out = {}, rec}, rec[d_, pat_, budget_] := Module[{slots, ranges, prev, pat2},
       If[Total[budget] == 0, AppendTo[out, pat]; Return[]]; If[d >= Dmax, Return[]];
       slots = Select[Range[ncl], msD[[d + 1, #]] > 0 &]; prev = Table[Lookup[pat, Key[{d - 1, b}], 0], {b, ncl}];
       ranges = Table[Range[0, Min[msD[[d + 1, a]], budget[[a]], Sum[adj[[a, b]] prev[[b]], {b, ncl}]]], {a, slots}];
       Do[If[Total[ch] > 0, pat2 = Join[pat, Association[Thread[Table[{d, a}, {a, slots}] -> ch]]];
          rec[d + 1, pat2, budget - Total[Table[ch[[i]] UnitVector[ncl, slots[[i]]], {i, Length[slots]}]]]], {ch, Tuples[ranges]}]];
     rec[1, <|{0, 1} -> 1|>, dims - UnitVector[ncl, 1]]; out]];
Print["  ", Length[patterns], " patterns", tm[]];
chk["every predicted pattern is among the patterns searched", mode === "predicted" || SubsetQ[Map[KeySort[Select[#, # > 0 &]] &, patterns], Map[KeySort[Select[#, # > 0 &]] &, predPat]]];

(* ============================== S4  charts ============================== *)
section["S4  Schubert charts and the ideal conditions over F_p"];
solveChart[pat_, piv_] := Module[{vars = {}, Psi = <||>, Ker = <||>, eqs = {}, sols, slotsAll, qv, ms, pv, M},
   slotsAll = Flatten[Table[{d, a}, {d, 0, Dmax - 1}, {a, ncl}], 1];
   Do[ms = msD[[s[[1]] + 1, s[[2]]]]; If[ms > 0, qv = Lookup[pat, Key[s], 0];
     Which[qv == ms, Psi[s] = IdentityMatrix[ms]; Ker[s] = {}, qv == 0, Psi[s] = {}; Ker[s] = IdentityMatrix[ms],
      True, pv = piv[s]; M = ConstantArray[0, {qv, ms}]; Do[M[[r, pv[[r]]]] = 1, {r, qv}];
       Do[If[! MemberQ[pv, c] && c > pv[[r]], M[[r, c]] = Unique["u"]; AppendTo[vars, M[[r, c]]]], {r, qv}, {c, ms}];
       Psi[s] = M; Ker[s] = Table[UnitVector[ms, c] - Sum[M[[r, c]] UnitVector[ms, pv[[r]]], {r, qv}], {c, Complement[Range[ms], pv]}]]], {s, slotsAll}];
   Do[If[msD[[d + 1, b]] > 0 && Ker[{d, b}] =!= {},
     Do[If[adj[[a, b]] == 1 && msD[[d + 2, a]] > 0 && Psi[{d + 1, a}] =!= {},
       Do[eqs = Join[eqs, Flatten[Psi[{d + 1, a}] . Sum[kr[[i]] trans[{d, b, i, a}][[vv, k]], {i, msD[[d + 1, b]]}]]], {kr, Ker[{d, b}]}, {vv, 2}, {k, dims[[a]]}]], {a, ncl}]], {d, 0, Dmax - 2}, {b, ncl}];
   eqs = DeleteCases[Expand[eqs], 0]; eqs = DeleteCases[PolynomialMod[eqs, pp], 0];
   sols = If[eqs === {}, {{}}, Quiet[Solve[Thread[eqs == 0], vars, Modulus -> pp]]];
   If[! ListQ[sols], Return[{}]];
   Table[Module[{free, tr, rules}, free = Complement[vars, sol[[All, 1]]]; tr = Thread[free -> Table[Symbol["t" <> ToString[i]], {i, Length[free]}]];
     rules = Join[Map[#[[1]] -> (#[[2]] /. tr) &, sol], tr];
     {pat, piv, Length[free], Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Ker[s] /. rules]], {d, 0, Dmax - 1}, {a, ncl}]}], {sol, sols}]];
raw = {};
Do[Module[{slots = Select[Keys[pat], 0 < pat[#] < msD[[#[[1]] + 1, #[[2]]]] &], chartsPer},
   chartsPer = Table[Subsets[Range[msD[[s[[1]] + 1, s[[2]]]]], {pat[s]}], {s, slots}];
   Do[raw = Join[raw, solveChart[pat, AssociationThread[slots -> pv]]], {pv, Tuples[chartsPer]}]], {pat, patterns}];
Print["  raw solutions: ", Length[raw], ";  free-parameter counts ", Tally[raw[[All, 3]]], tm[]];

(* ============================== S5  verification, deduplication, identification ============================== *)
section["S5  verification (ideal, G-stable, regular representation, contains n), deduplication, V(I), identification"];
tvalP = {t1 -> 3, t2 -> 5, t3 -> 7};
basesOf[kerT_] := Table[Join @@ Table[If[kerT[[d + 1, a]] === {}, {}, Module[{vecs = Mod[kerT[[d + 1, a]] . UU[[d + 1, a]], pp]},
        Flatten[Table[Mod[s . Transpose[Ek1[[d + 1, a, k]]], pp], {s, vecs}, {k, dims[[a]]}], 1]]], {a, ncl}], {d, 0, Dmax - 1}];
modRat[x_] := Mod[Numerator[x] PowerMod[Denominator[x], -1, pp], pp];
baseN[s_] := basesOf[Map[modRat, Together[s[[4]] /. tvalP], {-1}]];
idealQ[b_] := And @@ Table[rkP[Join[b[[d + 2]], r1Times[d, b[[d + 1]]]]] == rkP[b[[d + 2]]], {d, 0, Dmax - 2}];
stableQ[b_] := And @@ Flatten[Table[b[[d + 1]] === {} || rkP[Join[b[[d + 1]], Mod[b[[d + 1]] . Transpose[TT0[[d + 1, gi[g]]]], pp]]] == rkP[b[[d + 1]]], {d, 0, Dmax - 1}, {g, gens}]];
trOnP[W_, T_] := Module[{R = rrefP[W], pv}, If[R === {}, 0, pv = pivOf[R]; Mod[Tr[Mod[R . Transpose[T], pp][[All, pv]]], pp]]];
charQ[b_] := And @@ Table[Mod[Sum[Tr[TT0[[d + 1, gi[g]]]] - trOnP[b[[d + 1]], TT0[[d + 1, gi[g]]]], {d, 0, Dmax - 1}] - If[g === e0, nG, 0], pp] == 0, {g, repsC}];
containsNQ[b_] := And @@ Table[nRows[d] === {} || rkP[Join[b[[d + 1]], nRows[d]]] == rkP[b[[d + 1]]], {d, 0, Dmax - 1}];
quotDims[b_] := Table[d + 1 - rkP[b[[d + 1]]], {d, 0, Dmax - 1}];
canon[b_] := Table[rrefP[b[[d + 1]]], {d, 0, Dmax - 1}];
Pcent[d_, a_] := Mod[dims[[a]] invP[nG] Sum[toP[Tr[irrOfData[[a]][qconj[g]]]] TT0[[d + 1, gi[g]]], {g, GG}], pp];
PcentT = Table[Pcent[d, a], {d, 0, Dmax - 1}, {a, ncl}];
multW[W_, d_, a_] := If[W === {}, 0, rkP[Mod[W . Transpose[PcentT[[d + 1, a]]], pp]]/dims[[a]]];
VofI[b_] := Module[{res = {}}, Do[Module[{J = Join[If[d == 0, {}, r1Times[d - 1, b[[d]]]], nRows[d]], mI, mJ},
     If[b[[d + 1]] =!= {}, Do[mI = multW[b[[d + 1]], d, a]; mJ = If[J === {}, 0, multW[J, d, a]]; If[mI - mJ > 0, AppendTo[res, {d, a, mI - mJ}]], {a, ncl}]]], {d, 0, Dmax - 1}]; res];
iso = {}; fam = {}; nBad = 0;
Do[Module[{bN = baseN[s], ok, kk},
   ok = TrueQ[idealQ[bN] && stableQ[bN] && charQ[bN] && Total[quotDims[bN]] == nG && containsNQ[bN]];
   If[! ok, nBad++; Continue[]];
   If[s[[3]] == 0, kk = canon[bN]; If[! MemberQ[iso[[All, 1]], kk], AppendTo[iso, {kk, s, bN}]],
    If[fam === {}, AppendTo[fam, {canon[bN], s}]]]], {s, raw}];
Print["  verified: ", Length[raw] - nBad, " of ", Length[raw], ";  distinct isolated solutions ", Length[iso], ";  one-parameter families ", Length[fam], tm[]];
chk["every raw solution passes the verification (ideal, G-stable, contains n, R/I = C[G], dimension |G|)", nBad == 0];
viIso = Table[VofI[p[[3]]], {p, iso}];
curvesOf[vi_] := Sort[Flatten[Position[nodeChar, #] & /@ Union[vi[[All, 2]]]]];
onC = Table[MemberQ[curvesOf[vi], cN], {vi, viIso}];
isoOff = Pick[iso, onC, False]; viOff = Pick[viIso, onC, False];
Print["  isolated solutions: ", Length[isoOff], " off C (V(I) = ", Table[irrNames[[Union[v[[All, 2]]]]], {v, viOff}], "), ", Count[onC, True], " on C (chart points)"];
ptCurves = Table[Sort[DeleteCases[p[[2]], 0]], {p, pts}];
labels = Table[First[Flatten[Position[ptCurves, curvesOf[vi]]], 0], {vi, viOff}];
chk["exactly np isolated clusters off C, matched one-to-one with the fixed points by Ito-Nakamura (the curves carrying the summands of V(I))",
  Length[isoOff] == np && Sort[labels] === Range[np]];
chk["exactly one one-parameter family (the points of C)", Length[fam] == 1];
If[! (Length[isoOff] == np && Sort[labels] === Range[np] && Length[fam] == 1), Print["SOME CHECKS FAILED"]; Exit[1]];

(* ============================== S6  K-theory ============================== *)
section["S6  the fixed-point data of R_rho, [R_rho] by localisation, comparison with the candidate"];
degList[pat_, a_] := Flatten[Table[ConstantArray[k[[1]], pat[k]], {k, Select[Keys[pat], #[[2]] == a && pat[#] > 0 &]}]];
patAt = Table[isoOff[[First[First[Position[labels, p]]], 2, 1]], {p, np}];
chAt = Table[Total[q^-degList[patAt[[p]], a]], {p, np}, {a, ncl}];
famPat = fam[[1, 2, 1]]; famKer = fam[[1, 2, 4]];
(* row reduction over F_p(t1): entries rational functions with coefficients mod p *)
nrmP[e_] := Module[{t = Together[e], nu, de}, nu = PolynomialMod[Numerator[t], pp]; de = PolynomialMod[Denominator[t], pp]; If[nu === 0, 0, Together[nu/de]]];
ztP[e_] := nrmP[e] === 0;
rrefTP[M_] := Module[{A = Map[nrmP, M, {2}], nr, nc, r = 1, piv = {}, pr},
   {nr, nc} = Dimensions[A];
   Do[If[r > nr, Break[]]; pr = SelectFirst[Range[r, nr], ! ztP[A[[#, c]]] &, Missing[]];
    If[! MissingQ[pr], A[[{r, pr}]] = A[[{pr, r}]]; A[[r]] = Map[nrmP, A[[r]]/A[[r, c]]];
     Do[If[i != r && ! ztP[A[[i, c]]], A[[i]] = Map[nrmP, A[[i]] - A[[i, c]] A[[r]]]], {i, nr}]; AppendTo[piv, c]; r++], {c, nc}];
   A[[1 ;; Length[piv]]]];
bundleDegP[rows_] := Module[{Mx, mins, g}, If[rows === {}, Return[0]];
   Mx = rrefTP[rows]; If[Mx === {}, Return[0]];
   Mx = Map[Together, Mx, {2}]; Mx = Table[Module[{den = PolynomialLCM @@ (Denominator /@ row)}, PolynomialMod[Together[row den], pp]], {row, Mx}];
   mins = DeleteCases[PolynomialMod[Flatten[Minors[Mx, Length[Mx]]], pp], 0]; If[mins === {}, Return[0]];
   g = PolynomialGCD[Sequence @@ mins, Modulus -> pp];
   Max[Exponent[PolynomialQuotient[#, g, t1, Modulus -> pp], t1] & /@ mins]];
cDeg = Table[If[msD[[d + 1, a]] == 0 || famKer[[d + 1, a]] === {} || Lookup[famPat, Key[{d, a}], 0] == 0, 0, bundleDegP[famKer[[d + 1, a]]]], {d, 0, Dmax - 1}, {a, ncl}];
chRankC = Table[Total[q^-degList[famPat, a]], {a, ncl}]; chDegC = Table[Sum[q^-d cDeg[[d + 1, a]], {d, 0, Dmax - 1}], {a, ncl}];
Print["  degree parts on C (nonzero Pluecker degrees {d, rho, deg}): ", Select[Flatten[Table[{d, irrNames[[a]], cDeg[[d + 1, a]]}, {d, 0, Dmax - 1}, {a, ncl}], 1], #[[3]] != 0 &]];
chk["deg R_rho|_C = delta_{rho, node c}: only the tautological bundle of the trivalent node has degree one on C", Table[chDegC[[a]] /. q -> 1, {a, ncl}] === Table[If[a == nodeChar[[cN]], 1, 0], {a, ncl}]];
solveK[chP_, rkC_, dgC_] := Module[{rows, rhs},
   rows = Join[Table[Table[q^kAt[[p, k]], {k, rk + 1}], {p, np}], {Table[q^kC[[k, 1]], {k, rk + 1}]}, {Table[kC[[k, 2]] q^kC[[k, 1]], {k, rk + 1}]}];
   rhs = Join[chP, {rkC, dgC}]; Map[Together, LinearSolve[rows, rhs]]];
MK = Transpose[Table[solveK[chAt[[All, a]], chRankC[[a]], chDegC[[a]]], {a, ncl}]];
Print["  McKay matrix from the clusters:"]; Do[Print["    ", MK[[i]]], {i, rk + 1}];
chk["the McKay matrix from the clusters equals the candidate of eklg-mkformula.wls EXACTLY", Together[MK - MKcand] === ConstantArray[0, {rk + 1, rk + 1}]];
chk["the McKay isometry M(1/q)^T chi_Z M(q) = chi_X holds exactly", And @@ Flatten[Map[Together[#] === 0 &, Transpose[MK /. q -> 1/q] . chiZ . MK - chiX, {2}]]];
ctrl["the fixed-point character of the largest representation at the first point multiplied by q changes M_K", Module[{c2 = chAt, a = First[Ordering[dims, -1]], M2},
   c2[[1, a]] = q c2[[1, a]]; M2 = Transpose[Table[solveK[c2[[All, b]], chRankC[[b]], chDegC[[b]]], {b, ncl}]]; Together[M2 - MKcand] =!= ConstantArray[0, {rk + 1, rk + 1}]]];
Global`pkgPut[{"MK" -> MK, "p" -> pp, "mode" -> mode, "chAt" -> chAt, "chRankC" -> chRankC, "chDegC" -> chDegC, "labels" -> labels, "nPatterns" -> Length[patterns], "nRaw" -> Length[raw],
   "note" -> "E" <> ToString[TT] <> " clusters over F_p (Part K1): MK rows (O(phi_1..rk), O_Z), columns irrNames"}, dataDir <> "/e" <> ToString[TT] <> "lg-clustersp.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
