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
(* e7k1x-analyse.wls : P2, stage 3 of the EXACT Part K1 for E7 (2O): the clusters, their identification, the tautological bundles and the McKay matrix.
   Inputs: data/e7k1x-build.m (stage 1), data/e7k1x-charts-all.m and data/e7k1x-charts-pred.m (stage 2); the project's K0 data
   (work/eki/data/e7lg-fix.m, e7lg-frame.m), the candidate (e7lg-mkformula.m) and the F_p result (e7lg-clustersp.m), read only.
   S5  every raw solution, rebuilt as subspaces I_d of R_d (d <= 17) over K (the family also over K(t1) and at five values of t1), is verified
       EXACTLY to be a homogeneous 2O-cluster: an ideal (m I_d in I_(d+1)), G-stable, containing n, with R/I the regular representation of
       dimension 48; distinctness; V(I) = I/(mI + n) and the identification with the fixed points (Ito-Nakamura: I lies on E_rho iff rho is a
       summand of V(I); nodeChar gives the curve of each irrep).
   S6  tangent weights of Hom_R(I, R/I)^G from the pattern (T_I Hilb = chi(O,O) - chi(I,I), so T_I Z = [H + q^2 Hbar - q^2 Hbar H Lambda]^G,
       H = sum_d [(R/I)_d] q^-d, Lambda = 1 - [V] q^-1 + q^-2), against the fixed-point weights of e7lg-fix.m; regression on the E6 clusters.
   S7  the family on C: the Pluecker degree of every isotypic piece (degree of t1 -> S_(d,rho)(t1) as a map P^1 -> Grassmannian, gcd over K).
   S8  localisation: [R_rho] in the basis (O(phi_1..7), O_Z), the McKay matrix M_K EXACTLY; comparison with the candidate and with the F_p result;
       McKay isometry, determinant, classical limit (GSV).
   S9  minimal generators of the clusters (printed, zet = e^{i pi/4}).
   Writes data/e7k1x-result.m.  PASS/FAIL lines, exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e7k1x-lib.wl"];
dataDir = spDir <> "/data";
Print["e7k1x-analyse.wls   ", DateString[], "   E7 (2O) Part K1 over K = Q(zeta_8), stage 3"];
bd = Global`pkgGet[dataDir <> "/e7k1x-build.m"];
{irrNames, dims, nodeChar, Cart, adj, msD, Dmax, UU, Ek1, nRows, TTgens, TTreps, Pcent} = {"irrNames", "dims", "nodeChar", "Cart", "adj", "msD", "Dmax", "UU", "Ek1", "nRows", "TTgens", "TTreps", "Pcent"} /. bd;
ncl = 8; rk = 7; nG = 48;
chAll = Global`pkgGet[dataDir <> "/e7k1x-charts-all.m"]; chPred = Global`pkgGet[dataDir <> "/e7k1x-charts-pred.m"];
rawAll = "raw" /. chAll; rawPred = "raw" /. chPred;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-fix.m"]; {pts, wtsFix, cN, arms} = {"pts", "weights", "cN", "arms"} /. fx;
fr = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-frame.m"]; {kAt, kC, chiZ, chiX, ptNames} = {"kAt", "kC", "chiZ", "chiX", "ptNames"} /. fr;
MKcand = "MK" /. Global`pkgGet[PROJ <> "/work/eki/data/e7lg-mkformula.m"];
fpData = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-clustersp.m"];
np = Length[pts];
kc[e_] := Module[{tg = Together[e]}, rd[Numerator[tg] finv[Denominator[tg]]]];           (* a constant of K in reduced form *)

(* ============================== S5 ============================== *)
section["S5  the raw solutions as clusters: exact verification, V(I), identification"];
normPat[pt_] := KeySort[Select[pt, # > 0 &]];
normRaw[s_] := {normPat[s[[1]]], KeySort[s[[2]]], s[[3]], s[[4]]};
chk["stage 2 (exhaustive, all 1013 patterns) and stage 2 (predicted patterns) found the same 8 solutions, with identical patterns, cells and subspaces",
  Length[rawAll] == 8 && Sort[normRaw /@ rawAll] === Sort[normRaw /@ rawPred]];
chk["stage 2: every chart of the exhaustive search was either decided empty by a Groebner basis {1} or certified complete (" <> ToString["nCharts" /. chAll] <> " charts, " <> ToString["nEmpty" /. chAll] <> " empty)",
  ("nCharts" /. chAll) == ("nEmpty" /. chAll) + Length[rawAll] && andAll["certLog" /. chAll]];
raw = rawAll;
r1Times[d_, B_] := If[B === {}, {}, Join[Map[Append[#, 0] &, B], Map[Prepend[#, 0] &, B]]];           (* x B, y B in degree d + 1 *)
basesOf[kerT_, nrm_] := Table[Join @@ Table[If[kerT[[d + 1, a]] === {}, {}, Module[{vecs = Map[nrm, kerT[[d + 1, a]] . UU[[d + 1, a, 1]], {2}]},
        Flatten[Table[Map[nrm, s . Transpose[Ek1[[d + 1, a, k]]]], {s, vecs}, {k, dims[[a]]}], 1]]], {a, ncl}], {d, 0, Dmax - 1}];
idealQ[b_] := andAll[Table[rkK[Join[b[[d + 2]], r1Times[d, b[[d + 1]]]]] == rkK[b[[d + 2]]], {d, 0, Dmax - 2}]];
stableQ[b_] := andAll[Table[b[[d + 1]] === {} || rkK[Join[b[[d + 1]], Map[rd, b[[d + 1]] . Transpose[TTgens[[s, d + 1]]], {2}]]] == rkK[b[[d + 1]]], {d, 0, Dmax - 1}, {s, 3}]];
charQ[b_] := andAll[Table[rd[Sum[rd[Tr[TTreps[[c, d + 1]]]] - trOn[b[[d + 1]], TTreps[[c, d + 1]]], {d, 0, Dmax - 1}] - If[c == 1, nG, 0]] === 0, {c, 8}]];
containsNQ[b_] := andAll[Table[nRows[[d + 1]] === {} || rkK[Join[b[[d + 1]], nRows[[d + 1]]]] == rkK[b[[d + 1]]], {d, 0, Dmax - 1}]];
quotDims[b_] := Table[d + 1 - rkK[b[[d + 1]]], {d, 0, Dmax - 1}];
canon[b_] := Table[rrefK[b[[d + 1]]][[1]], {d, 0, Dmax - 1}];
clusterQ[b_] := TrueQ[idealQ[b] && stableQ[b] && charQ[b] && Total[quotDims[b]] == nG && containsNQ[b]];
multW[W_, d_, a_] := If[W === {}, 0, rkK[Map[rd, W . Transpose[Pcent[[d + 1, a]]], {2}]]/dims[[a]]];
VofI[b_] := Module[{res = {}}, Do[Module[{J = Join[If[d == 0, {}, r1Times[d - 1, b[[d]]]], nRows[[d + 1]]], mI, mJ},
     If[b[[d + 1]] =!= {}, Do[mI = multW[b[[d + 1]], d, a]; mJ = multW[J, d, a]; If[mI - mJ > 0, AppendTo[res, {d, a, mI - mJ}]], {a, ncl}]]], {d, 0, Dmax - 1}]; res];
tVals = {3, 0, -1, 1/2, zet};
isoRaw = Select[raw, #[[3]] == 0 &]; famRaw = Select[raw, #[[3]] == 1 &];
chk["7 isolated solutions and 1 one-parameter family", Length[isoRaw] == 7 && Length[famRaw] == 1];
isoB = Table[basesOf[Map[kc, s[[4]], {4}], rd], {s, isoRaw}];
famKer = famRaw[[1, 4]]; famPat = normPat[famRaw[[1, 1]]];
famB[tv_] := basesOf[Map[kc, famKer /. t1 -> tv, {4}], rd];
chk["every isolated solution is a homogeneous 2O-cluster: ideal, G-stable, contains n, R/I = C[G] (character of the regular representation), dim 48 (EXACT over K)",
  andAll[clusterQ /@ isoB]];
chk["the family is a 2O-cluster at t1 = 3, 0, -1, 1/2 and zet (EXACT over K)", andAll[Table[clusterQ[famB[tv]], {tv, tVals}]]];
famBT = basesOf[famKer, nrmT];
chk["over K(t1): the family's subspaces have the ranks of the pattern for generic t1 (rank over K(t1)) and the ideal condition holds identically in t1",
  Table[d + 1 - rkT[famBT[[d + 1]]], {d, 0, Dmax - 1}] === quotDims[famB[3]] && andAll[Table[rkT[Join[famBT[[d + 2]], r1Times[d, famBT[[d + 1]]]]] == rkT[famBT[[d + 2]]], {d, 0, Dmax - 2}]]];
isoCanon = canon /@ isoB;
chk["the 7 isolated clusters are pairwise distinct", DuplicateFreeQ[isoCanon]];
chk["(remark) every cluster is defined over Q: the reduced echelon bases of all I_d (isolated clusters; the family at t1 = 3 and over Q(t1)) have rational entries",
  FreeQ[isoCanon, zet] && FreeQ[canon[famB[3]], zet] && FreeQ[Table[rrefT[famBT[[d + 1]]][[1]], {d, 0, Dmax - 1}], zet]];
ctrl["the rationality test detects a subspace not defined over Q (span{(1, sqrt2)})", ! FreeQ[rrefK[{{1, s2K}}][[1]], zet]];
viIso = VofI /@ isoB; viFam = VofI[famB[3]];
nodeOfIrr[a_] := Module[{pp = Position[nodeChar, a]}, If[pp === {}, 0, pp[[1, 1]]]];
curvesOf[vi_] := Sort[DeleteCases[nodeOfIrr /@ Union[vi[[All, 2]]], 0]];
Do[Print["  isolated cluster ", i, ": V(I) = ", Table[{irrNames[[v[[2]]]], "degree " <> ToString[v[[1]]], v[[3]]}, {v, viIso[[i]]}], " -> curves E", curvesOf[viIso[[i]]]], {i, 7}];
Print["  family (t1 = 3): V(I) = ", Table[{irrNames[[v[[2]]]], "degree " <> ToString[v[[1]]], v[[3]]}, {v, viFam}], " -> curves E", curvesOf[viFam]];
iFour = First[First[Position[irrNames, "4"]]]; nbrIrr = Sort[nodeChar[[Select[Range[rk], Cart[[cN, #]] == -1 &]]]];      (* the irreps of the curves meeting C *)
viFamT = Table[VofI[famB[tv]], {tv, tVals}];
Print["  family V(I) at t1 = ", tVals, ": ", Table[Table[{irrNames[[v[[2]]]], v[[1]]}, {v, vi}], {vi, viFamT}]];
chk["the family lies on C = E_3 (4 is a summand of V(I), in degree 9) at every tested t1, and V(I) has no summand other than 4 and the irreps " <> ToString[irrNames[[nbrIrr]]] <> " of the three curves meeting C",
  andAll[Table[MemberQ[vi, {9, iFour, 1}] && SubsetQ[Join[{iFour}, nbrIrr], vi[[All, 2]]], {vi, viFamT}]] && viFam === {{9, iFour, 1}}];
(* the special points of C inside the cell: where V(I_t1) acquires a second summand.  Only J_d = m I_(d-1) + n_d can vary with t1 (I_d has constant
   isotypic multiplicities); the multiplicity of rho in V(I)_d jumps exactly where the rank of the U_rho-coordinates of E_11 J_d(t1) drops below its
   generic value, i.e. at the common zeros of its maximal generic minors: their gcd over K[t1] *)
specialPts = Module[{out = {}}, Do[Module[{J = Join[If[d == 0, {}, r1Times[d - 1, famBT[[d]]]], nRows[[d + 1]]], M, rg, mins, g},
      If[! FreeQ[J, t1], Do[If[msD[[d + 1, a]] > 0,
         M = Map[nrmT, Table[Module[{img = Map[nrmT, Ek1[[d + 1, a, 1]] . v]}, img[[UU[[d + 1, a, 2]]]]], {v, J}], {2}];   (* E_11 = Ek1[[.., 1]]: coordinates at the pivots of U *)
         rg = rkT[M];
         If[0 < rg, mins = DeleteCases[Map[nrmT, Flatten[Minors[M, rg]]], _?(ztT[#] &)];
          g = gcdListK[Table[Module[{x = ratDen[m]}, x[[1]]], {m, mins}], t1];
          If[Exponent[g, t1] > 0, AppendTo[out, {d, a, g, rg}]]]], {a, ncl}]]], {d, 0, Dmax - 1}]; out];
Print["  rank drops of E_11 (m I_(d-1) + n_d) along the cell {degree, irrep, gcd of the maximal minors, generic rank}: ", Table[{s[[1]], irrNames[[s[[2]]]], s[[3]], s[[4]]}, {s, specialPts}]];
specVals = Union[Flatten[Table[t1 /. Solve[s[[3]] == 0, t1], {s, specialPts}]]];
viSpec = Table[VofI[famB[tv]], {tv, specVals}];
Print["  special values of t1 and V(I) there: ", Table[{specVals[[i]], Table[{irrNames[[v[[2]]]], v[[1]]}, {v, viSpec[[i]]}]}, {i, Length[specVals]}]];
chk["exactly three special points of C in the cell, at rational t1, where V(I) = 4 + one of 3, 3', 2'' (each once): the points C & E_2, C & E_4, C & E_7 (Ito-Nakamura)",
  Length[specVals] == 3 && andAll[ratQ /@ specVals] && Sort[Table[Complement[vi[[All, 2]], {iFour}], {vi, viSpec}]] === Sort[List /@ nbrIrr] && andAll[Table[MemberQ[vi, {9, iFour, 1}], {vi, viSpec}]]];
onC = Table[MemberQ[curvesOf[vi], cN], {vi, viIso}];
isoOff = Pick[Range[7], onC, False]; isoOn = Pick[Range[7], onC, True];
ptCurves = Table[Sort[DeleteCases[p[[2]], 0]], {p, pts}];
labels = Table[First[Flatten[Position[ptCurves, curvesOf[viIso[[i]]]]], 0], {i, isoOff}];
Print["  isolated clusters off C -> fixed points: ", Table[ptNames[[l]], {l, labels}], ";  on C: ", Length[isoOn], " (V(I) curves ", curvesOf /@ viIso[[isoOn]], ")"];
chk["exactly six isolated clusters lie off C, and their V(I) (Ito-Nakamura) put them one each at the six isolated fixed points E2&E1, p1, E4&E5, E5&E6, p6, p7 of e7lg-fix.m",
  Length[isoOff] == np && Sort[labels] === Range[np]];
chk["the seventh isolated solution (the cell point I_inf completing the family's cell A^1 to C = P^1) lies on C and on no other curve (V(I) = 4 in degree 9): it is a generic point of C",
  Length[isoOn] == 1 && viIso[[isoOn[[1]]]] === {{9, iFour, 1}} && normPat[isoRaw[[isoOn[[1]], 1]]] === famPat];
If[! (Length[isoOff] == np && Sort[labels] === Range[np]), hardFail["identification"]];
clusterAt = Table[isoOff[[First[First[Position[labels, p]]]]], {p, np}];          (* index in isoRaw of the cluster at the point p *)
(* controls of the verification *)
Module[{b0 = isoB[[1]], b1, b2, b3, b4, dTop},
  b1 = b0; b1[[2]] = {{1, 0}};
  dTop = Max[Select[Range[Dmax], b0[[#]] =!= {} &]]; b2 = b0; b2[[dTop]] = {};
  b3 = famB[3]; b3[[10]] = {};
  b4 = b0; b4[[9]] = Select[b0[[9]], rkK[Join[nRows[[9]], {#}]] > rkK[nRows[[9]]] &];
  ctrl["stableQ rejects I_1 = span(x) (non-vacuity of the G-stability test)", stableQ[b1] === False];
  ctrl["idealQ rejects the first cluster with its top nonzero piece (degree " <> ToString[dTop - 1] <> ") removed", idealQ[b2] === False];
  ctrl["charQ rejects the family with its degree-9 piece removed", charQ[b3] === False];
  ctrl["containsNQ rejects the first cluster with its degree-8 piece cut down to rows outside the span of the invariant", containsNQ[b4] === False];
  ctrl["clusterQ rejects a perturbed isolated cluster (another point of the same Schubert cell: the first cell coordinate of the first isolated solution with a non-trivial cell shifted by 1)",
   Module[{s = SelectFirst[isoRaw, Length[#[[2]]] > 0 &], k4, sl, pv},
     sl = First[Keys[s[[2]]]]; pv = s[[2]][sl][[1]]; k4 = s[[4]];
     k4[[sl[[1]] + 1, sl[[2]], 1, pv]] = k4[[sl[[1]] + 1, sl[[2]], 1, pv]] + 1;
     ! clusterQ[basesOf[Map[kc, k4, {4}], rd]]]]];

(* ============================== S6 ============================== *)
section["S6  tangent weights from the patterns: T_I Z = [H + q^2 Hbar - q^2 Hbar H Lambda]^G"];
patOf[s_] := Select[s[[1]], # > 0 &];
tangentChar[pat_, adjM_] := Module[{dd = Union[Keys[pat][[All, 1]]], nr = Length[adjM], P, A, vec},
   vec[d_] := Table[Lookup[pat, Key[{d, a}], 0], {a, nr}];
   Expand[1 + q^2 - q^2 Sum[q^(d - e) ((1 + q^-2) vec[d] . vec[e] - q^-1 vec[d] . adjM . vec[e]), {d, dd}, {e, dd}]]];
weightsOf[tc_] := Module[{e = Expand[tc q^40]}, If[! (PolynomialQ[e, q] && andAll[(IntegerQ[#] && # >= 0) & /@ CoefficientList[e, q]]), $Failed,
    Sort[Flatten[Table[ConstantArray[k - 40, Coefficient[e, q, k]], {k, 0, Exponent[e, q]}]]]]];
twIso = Table[weightsOf[tangentChar[patOf[isoRaw[[i]]], adj]], {i, 7}]; twFam = weightsOf[tangentChar[famPat, adj]];
Print["  tangent weights/nu: isolated ", twIso, ";  family ", twFam];
chk["every cluster has a two-dimensional tangent space with weights of the fixed-point data: at the cluster of each point p the weights of e7lg-fix.m ((-2,4), (-4,6), (-2,4), (-4,6), (-6,8), (-2,4)); {0, 2} on C (family and the seventh point)",
  andAll[Table[twIso[[clusterAt[[p]]]] === Sort[wtsFix[[p]]/nu], {p, np}]] && twFam === {0, 2} && twIso[[isoOn[[1]]]] === {0, 2}];
ctrl["the tangent formula detects a wrong pattern: the first cluster with its top piece moved one degree up gives weights different from the fixed-point data",
  Module[{pt = patOf[isoRaw[[clusterAt[[1]]]]], top, pt2}, top = Last[SortBy[Keys[pt], First]]; pt2 = KeyDrop[pt, {top}]; pt2[{top[[1]] + 1, top[[2]]}] = pt[top];
   weightsOf[tangentChar[pt2, adj]] =!= Sort[wtsFix[[1]]/nu]]];
(* regression: the E6 clusters of e6lg-clusters.wls (whose tangent weights were computed there directly from Hom_R(I, R/I)^G) *)
Module[{gd6 = Global`pkgGet[PROJ <> "/scripts/data/e6/e6-group-data.m"], cl6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-clusters.m"], fx6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-fix.m"],
   irr6, nc6, ct6, adj6, ch6, pat6, w6, iV, fam6},
  {irr6, nc6, ct6} = {"irrNames", "nodeChar", "Cart"} /. gd6; iV = First[First[Position[irr6, "2"]]];
  adj6 = ConstantArray[0, {7, 7}]; adj6[[1, iV]] = adj6[[iV, 1]] = 1; Do[If[i != j, adj6[[nc6[[i]], nc6[[j]]]] = -ct6[[i, j]]], {i, 6}, {j, 6}];
  ch6 = "chAt" /. cl6; w6 = "weights" /. fx6;
  pat6[chs_] := Association[Flatten[Table[Module[{e = Expand[chs[[a]] /. q -> 1/qq]}, Table[{d, a} -> Coefficient[e, qq, d], {d, Select[Range[0, 20], Coefficient[e, qq, #] > 0 &]}]], {a, 7}], 1]];
  fam6 = weightsOf[tangentChar[pat6["chRankC" /. cl6], adj6]];
  Print["  E6 regression: weights from the formula ", Table[weightsOf[tangentChar[pat6[ch6[[p]]], adj6]], {p, 5}], " vs e6lg-fix.m ", Table[Sort[w6[[p]]/nu], {p, 5}], ";  family ", fam6];
  chk["regression: the formula reproduces the E6 tangent weights at the five isolated clusters (computed directly from Hom_R(I, R/I)^G by e6lg-clusters.wls, = e6lg-fix.m) and {0, 2} on C",
   andAll[Table[weightsOf[tangentChar[pat6[ch6[[p]]], adj6]] === Sort[w6[[p]]/nu], {p, 5}]] && fam6 === {0, 2} && Sort[Sort /@ ("isoWeights" /. cl6)] === Sort[Table[Sort[w6[[p]]/nu], {p, 5}]]]];

(* ============================== S7 ============================== *)
section["S7  the family on C: Pluecker degrees of the isotypic pieces"];
pluckerDeg[rows_] := Module[{r = Length[rows], mins, rd2, den},
   If[r == 0, Return[0]]; mins = DeleteCases[Map[nrmT, Flatten[Minors[rows, r]]], _?(ztT[#] &)]; If[mins === {}, Return[$Failed]];
   rd2 = ratDen /@ mins; den = PolynomialLCM @@ rd2[[All, 2]];
   mapDegK[Table[rd[Together[x[[1]] den/x[[2]]]], {x, rd2}], t1]];
cDeg = Table[If[msD[[d + 1, a]] == 0 || famKer[[d + 1, a]] === {} || Lookup[famPat, Key[{d, a}], 0] == 0, 0, pluckerDeg[famKer[[d + 1, a]]]], {d, 0, Dmax - 1}, {a, ncl}];
nzDeg = Select[Flatten[Table[{d, irrNames[[a]], cDeg[[d + 1, a]]}, {d, 0, Dmax - 1}, {a, ncl}], 1], #[[3]] =!= 0 &];
Print["  nonzero Pluecker degrees {d, rho, deg} along C: ", nzDeg, ";  the family's varying slots: ", Select[Flatten[Table[{d, irrNames[[a]], famKer[[d + 1, a]]}, {d, 0, Dmax - 1}, {a, ncl}], 1], ! FreeQ[#[[3]], t1] &]];
chk["deg R_rho|_C = delta_{rho, 4}: only the degree-9 piece of the tautological bundle of the trivalent node (4) has degree 1 on C, all other pieces are trivial",
  FreeQ[cDeg, $Failed] && nzDeg === {{9, "4", 1}}];
chk["the family's parametrisation is injective (t1 is a coordinate of the Schubert cell, so distinct t1 give distinct clusters): the cell coordinate appears linearly in the Ker rows",
  Module[{v = Select[Flatten[famKer], ! FreeQ[#, t1] &]}, v =!= {} && andAll[Table[PolynomialQ[x, t1] && Exponent[x, t1] == 1, {x, v}]]]];
ctrl["the Pluecker degree detects a reparametrisation of degree 2 (t1 -> t1^2 gives degree 2 on the varying slot)", Module[{sl = First[Position[famKer, _?(! FreeQ[#, t1] &), {2}, Heads -> False]]},
   pluckerDeg[famKer[[sl[[1]], sl[[2]]]] /. t1 -> t1^2] === 2]];
chRankC = Table[Total[q^-Flatten[Table[ConstantArray[k[[1]], famPat[k]], {k, Select[Keys[famPat], #[[2]] == a &]}]]], {a, ncl}];
chDegC = Table[Sum[q^-d cDeg[[d + 1, a]], {d, 0, Dmax - 1}], {a, ncl}];

(* ============================== S8 ============================== *)
section["S8  localisation: [R_rho] in the basis (O(phi_1..7), O_Z), the McKay matrix, comparisons"];
degList[pat_, a_] := Flatten[Table[ConstantArray[k[[1]], pat[k]], {k, Select[Keys[pat], #[[2]] == a && pat[#] > 0 &]}]];
chAt = Table[Total[q^-degList[isoRaw[[clusterAt[[p]], 1]], a]], {p, np}, {a, ncl}];
chk["every fibre of R_rho has rank dim rho (six points and C), the trivial representation sits only in degree 0", andAll[Table[(chAt[[p, a]] /. q -> 1) == dims[[a]], {p, np}, {a, ncl}]] &&
   andAll[Table[(chRankC[[a]] /. q -> 1) == dims[[a]], {a, ncl}]] && andAll[Table[chAt[[p, 1]] === 1, {p, np}]] && chRankC[[1]] === 1];
solveK[chP_, rkC_, dgC_] := Module[{rows, rhs},
   rows = Join[Table[Table[q^kAt[[p, k]], {k, rk + 1}], {p, np}], {Table[q^kC[[k, 1]], {k, rk + 1}]}, {Table[kC[[k, 2]] q^kC[[k, 1]], {k, rk + 1}]}];
   rhs = Join[chP, {rkC, dgC}]; Map[Together, LinearSolve[rows, rhs]]];
locMat = Join[Table[Table[q^kAt[[p, k]], {k, rk + 1}], {p, np}], {Table[q^kC[[k, 1]], {k, rk + 1}]}, {Table[kC[[k, 2]] q^kC[[k, 1]], {k, rk + 1}]}];
chk["the localisation matrix (restrictions of O(phi_1..7), O_Z to the six points and to C) is invertible over Q(q)", Together[Det[locMat]] =!= 0];
MK = Transpose[Table[solveK[chAt[[All, a]], chRankC[[a]], chDegC[[a]]], {a, ncl}]];
Print["  M_K from the exact clusters (rows O(phi_1..7), O_Z; columns ", irrNames, "):"]; Do[Print["    ", MK[[i]]], {i, rk + 1}];
laurentQ[e_] := PolynomialQ[Expand[e q^60], q];
chk["all 64 entries of M_K are Laurent polynomials in q with integer coefficients", andAll[Map[laurentQ[#] && andAll[IntegerQ /@ CoefficientList[Expand[# q^60], q]] &, MK, {2}]]];
chk["M_K (exact clusters) equals the CANDIDATE of eklg-mkformula.wls (e7lg-mkformula.m) EXACTLY, all 64 entries", Map[Together, MK - MKcand, {2}] === ConstantArray[0, {8, 8}]];
chk["M_K (exact clusters) equals the F_p result of eklg-clustersp.wls (e7lg-clustersp.m, p = 1008001) EXACTLY", Map[Together, MK - ("MK" /. fpData), {2}] === ConstantArray[0, {8, 8}]];
chk["the fixed-point data equal the F_p data exactly: fibre characters at the six points, rank and degree parts on C",
  Map[Expand, chAt - ("chAt" /. fpData), {2}] === ConstantArray[0, {6, 8}] && Expand[chRankC - ("chRankC" /. fpData)] === ConstantArray[0, 8] && Expand[chDegC - ("chDegC" /. fpData)] === ConstantArray[0, 8]];
detMK = Factor[Det[MK]];
Print["  det M_K = ", detMK];
chk["det M_K is a unit +-q^m of Z[q, q^-1]", MatchQ[detMK, 1 | -1 | q^_. | -q^_.]];
chk["classical limit q -> 1 (Gonzalez-Sprinberg - Verdier): the O(phi_k)-coefficients become delta_{k, node(rho)}, the O_Z-coefficient dim rho - 1; R_1 = O_Z",
  andAll[Table[Table[MK[[k, a]] /. q -> 1, {k, rk}] === Table[If[nodeOfIrr[a] == k, 1, 0], {k, rk}] && (MK[[rk + 1, a]] /. q -> 1) == If[a == 1, 1, dims[[a]] - 1], {a, ncl}]]];
isoRes[M_] := Map[Together, Transpose[M /. q -> 1/q] . chiZ . M - chiX, {2}];
chk["the McKay isometry M_K(1/q)^T chi_Z M_K(q) = chi_X holds exactly (chi_Z, chi_X of eklg-frame.wls)", isoRes[MK] === ConstantArray[0, {8, 8}]];
ctrl["the fibre character of 4 at the first point multiplied by q changes M_K", Module[{c2 = chAt, a = 8, M2}, c2[[1, a]] = q c2[[1, a]];
   M2 = Transpose[Table[solveK[c2[[All, b]], chRankC[[b]], chDegC[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {8, 8}]]];
ctrl["the identification matters: with the clusters at p1 and p6 exchanged the localisation does not give the candidate", Module[{c2 = chAt[[{1, 5, 3, 4, 2, 6}]], M2},
   M2 = Transpose[Table[solveK[c2[[All, b]], chRankC[[b]], chDegC[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {8, 8}]]];
ctrl["the degree part matters: with deg R_4|_C = 0 the localisation does not give the candidate", Module[{d2 = chDegC, M2}, d2[[8]] = 0;
   M2 = Transpose[Table[solveK[chAt[[All, b]], chRankC[[b]], d2[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {8, 8}]]];
ctrl["the McKay isometry fails for M_K with one O_Z coefficient changed by a factor q", Module[{M2 = MK}, M2[[8, 6]] = q M2[[8, 6]]; isoRes[M2] =!= ConstantArray[0, {8, 8}]]];

(* ============================== S9 ============================== *)
section["S9  minimal generators of the clusters (zet = e^{i pi/4}; coefficients normalised to leading coefficient 1)"];
(* minimal generators: in each degree d <= 18 (I_18 = R_18), the rows of I_d independent modulo m I_(d-1), by incremental elimination *)
minGensF[b_, zt_, nrm_, inv_] := Module[{fb = Append[b, IdentityMatrix[Dmax + 1]]}, Table[Module[{ech = {{}, {}}, gg = {}, res},
      If[d > 0, Do[ech = echAdd[ech, v, zt, nrm, inv][[1]], {v, r1Times[d - 1, fb[[d]]]}]];
      Do[res = echAdd[ech, v, zt, nrm, inv]; If[res[[2]], ech = res[[1]]; AppendTo[gg, v]], {v, fb[[d + 1]]}]; gg], {d, 0, Dmax}]];
monic[v_] := Module[{c = SelectFirst[v, # =!= 0 &]}, Map[rd, v finv[c]]];
polyOf[d_, v_] := Sum[v[[i + 1]] xx^(d - i) yy^i, {i, 0, d}];
isoMG = Table[minGensF[isoB[[i]], ztR, rd, finv], {i, 7}];
isoGens = Table[Flatten[Table[polyOf[d, monic[#]] & /@ isoMG[[i, d + 1]], {d, 0, Dmax}]], {i, 7}];
isoGenDeg = Table[Flatten[Table[ConstantArray[d, Length[isoMG[[i, d + 1]]]], {d, 0, Dmax}]], {i, 7}];
Do[Print["  ", If[MemberQ[isoOff, i], ptNames[[labels[[First[First[Position[isoOff, i]]]]]]], "C (cell point I_inf)"], ": V(I) = ", Table[{irrNames[[v[[2]]]], v[[1]]}, {v, viIso[[i]]}],
   ";  ", Length[isoGens[[i]]], " minimal generators of degrees ", isoGenDeg[[i]], ":  ", isoGens[[i]]], {i, 7}];
famMG = minGensF[famBT, ztT, nrmT, 1/# &];
famGensT = Flatten[Table[polyOf[d, Map[Together, #]] & /@ famMG[[d + 1]], {d, 0, Dmax}]];
famGenDeg = Flatten[Table[ConstantArray[d, Length[famMG[[d + 1]]]], {d, 0, Dmax}]];
Print["  the family I_t1 (C): ", Length[famGensT], " minimal generators of degrees ", famGenDeg, ":  ", famGensT];
chk["the generators of V(I) are consistent with the minimal generators: every degree of V(I) is a degree of a minimal generator (isolated clusters and the family)",
  andAll[Table[SubsetQ[isoGenDeg[[i]], viIso[[i, All, 1]]], {i, 7}]] && SubsetQ[famGenDeg, viFam[[All, 1]]]];
Global`pkgPut[{"MK" -> MK, "chAt" -> chAt, "chRankC" -> chRankC, "chDegC" -> chDegC, "ptNames" -> ptNames, "irrNames" -> irrNames, "clusterAt" -> clusterAt,
   "isoV" -> Table[Table[{irrNames[[v[[2]]]], v[[1]], v[[3]]}, {v, viIso[[i]]}], {i, 7}], "isoWeights" -> twIso, "famWeights" -> twFam, "famV" -> Table[{irrNames[[v[[2]]]], v[[1]], v[[3]]}, {v, viFam}],
   "famPluecker" -> nzDeg, "isoGens" -> isoGens, "famGens" -> famGensT, "labelsOff" -> Transpose[{isoOff, ptNames[[labels]]}], "specialT1" -> Transpose[{specVals, viSpec}],
   "note" -> "E7 (2O) Part K1 over the exact field K = Q(zet), zet = e^{i pi/4}: MK rows (O(phi_1..7), O_Z), columns irrNames; chAt[[p, rho]] = fibre character of R_rho at the point p (frame order); generators in xx, yy (direct action)"},
  dataDir <> "/e7k1x-result.m"];
Print["  written ", dataDir, "/e7k1x-result.m", tm[]];
finish[];
