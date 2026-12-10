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
(* e7k1x-charts.wls : P2, stage 2 of the EXACT Part K1 for E7 (2O): quotient patterns, Schubert charts, the ideal conditions solved exactly over K.
   Method of e6lg-clusters.wls / eklg-clustersp.wls (S3, S4): a homogeneous cluster I is determined by the subspaces S_(d,rho) of the
   multiplicity spaces U_rho(R_d) (the rho-isotypic part of I_d is rho (x) S_(d,rho)), d <= 17.  Its quotient pattern is
   pat(d, rho) = ms(d, rho) - dim S_(d,rho).  For each pattern every combination of Schubert cells is a chart (the cells partition the
   Grassmannians, so each cluster with that pattern lies in exactly one chart); the ideal condition m I_d in I_(d+1) is, by the transfer data,
   a system of polynomial equations in the cell coordinates with coefficients in K.
   Solving: (1) the system is decided EMPTY rigorously when the Groebner basis over Q of (equations, zet^4 + 1) in Q[cell coordinates, zet] is {1}
   (since zet^4 + 1 is irreducible, Q[u, zet]/(eqs, zet^4+1) = K[u]/(eqs), which is 0 iff the system has no solution over the algebraic closure);
   (2) otherwise Solve over Q-bar (zet -> (1+i)/sqrt2) gives the solutions, which are converted back to the reduced form over K (or K(t) for a
   family) and VERIFIED exactly by substitution into the equations.
   Arguments: mode = "pred" (default: the patterns predicted by the candidate McKay matrix at the six isolated points and on C) or "all" (the
   exhaustive enumeration), and for "all" an optional range i0 i1 of pattern indices.  Writes data/e7k1x-charts-<mode>[-i0-i1].m.
   PASS/FAIL lines, exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e7k1x-lib.wl"];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine]; mode = If[Length[args] >= 1, StringTrim[args[[1]]], "pred"];
rng = If[Length[args] >= 3, {ToExpression[args[[2]]], ToExpression[args[[3]]]}, All];
Print["e7k1x-charts.wls   ", DateString[], "   mode ", mode, ", range ", rng];
bd = Global`pkgGet[dataDir <> "/e7k1x-build.m"];
{irrNames, dims, nodeChar, adj, msD, Dmax} = {"irrNames", "dims", "nodeChar", "adj", "msD", "Dmax"} /. bd;
trans = Association["trans" /. bd];
ncl = 8; rk = 7; nG = 48;
fr = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-frame.m"]; {kAt, kC} = {"kAt", "kC"} /. fr;
MKcand = "MK" /. Global`pkgGet[PROJ <> "/work/eki/data/e7lg-mkformula.m"];
np = Length[kAt];

(* ============================== S3  patterns ============================== *)
section["S3  quotient patterns (" <> mode <> ")"];
degListOf[chP_] := Module[{e = Expand[chP /. q -> 1/qq]}, If[PolynomialQ[e, qq] && andAll[NonNegative /@ CoefficientList[e, qq]],
    Flatten[Table[ConstantArray[d, Coefficient[e, qq, d]], {d, 0, Exponent[e, qq]}]], $Failed]];
patOfChars[chs_] := Association[Flatten[Table[Module[{dl = degListOf[chs[[a]]]}, If[dl === $Failed, {{-1, a} -> -1}, Table[{d, a} -> Count[dl, d], {d, Union[dl]}]]], {a, ncl}], 1]];
predPat = Join[Table[patOfChars[Table[Expand[Sum[MKcand[[k, a]] q^(kAt[[p, k]]), {k, rk + 1}]], {a, ncl}]], {p, np}],
   {patOfChars[Table[Expand[Sum[MKcand[[k, a]] q^(kC[[k, 1]]), {k, rk + 1}]], {a, ncl}]]}];
chk["the candidate McKay matrix predicts at the six points and on C characters sum_d mult_d q^-d with nonnegative multiplicities, total dimension 48, mult <= ms(d, rho)",
  FreeQ[predPat, -1] && andAll[Table[Total[KeyValueMap[dims[[#1[[2]]]] #2 &, pt]] == nG && andAll[KeyValueMap[#2 <= msD[[#1[[1]] + 1, #1[[2]]]] &, pt]], {pt, predPat}]]];
allPatterns[] := Module[{out = {}, rec}, rec[d_, pat_, budget_] := Module[{slots, ranges, prev, pat2},
     If[Total[budget] == 0, AppendTo[out, pat]; Return[]]; If[d >= Dmax, Return[]];
     slots = Select[Range[ncl], msD[[d + 1, #]] > 0 &]; prev = Table[Lookup[pat, Key[{d - 1, b}], 0], {b, ncl}];
     ranges = Table[Range[0, Min[msD[[d + 1, a]], budget[[a]], Sum[adj[[a, b]] prev[[b]], {b, ncl}]]], {a, slots}];
     Do[If[Total[ch] > 0, pat2 = Join[pat, Association[Thread[Table[{d, a}, {a, slots}] -> ch]]];
        rec[d + 1, pat2, budget - Total[Table[ch[[i]] UnitVector[ncl, slots[[i]]], {i, Length[slots]}]]]], {ch, Tuples[ranges]}]];
   rec[1, <|{0, 1} -> 1|>, dims - UnitVector[ncl, 1]]; out];
normPat[pt_] := KeySort[Select[pt, # > 0 &]];
patterns = If[mode === "all", Module[{ap = allPatterns[]}, Print["  exhaustive enumeration: ", Length[ap], " patterns"];
     chk["every predicted pattern is among the exhaustively enumerated ones", SubsetQ[normPat /@ ap, normPat /@ predPat]];
     If[rng === All, ap, ap[[rng[[1]] ;; Min[rng[[2]], Length[ap]]]]]], DeleteDuplicates[normPat /@ predPat]];
Print["  ", Length[patterns], " patterns to process", tm[]];

(* ============================== S4  charts ============================== *)
section["S4  Schubert charts and the ideal conditions, solved exactly over K"];
slotsAll = Flatten[Table[{d, a}, {d, 0, Dmax - 1}, {a, ncl}], 1];
chartEqs[pat_, piv_] := Module[{vars = {}, Psi = <||>, Ker = <||>, eqs = {}, ms, qv, pv, M},
   Do[ms = msD[[s[[1]] + 1, s[[2]]]]; If[ms > 0, qv = Lookup[pat, Key[s], 0];
     Which[qv == ms, Psi[s] = IdentityMatrix[ms]; Ker[s] = {}, qv == 0, Psi[s] = {}; Ker[s] = IdentityMatrix[ms],
      True, pv = piv[s]; M = ConstantArray[0, {qv, ms}]; Do[M[[r, pv[[r]]]] = 1, {r, qv}];
       Do[If[! MemberQ[pv, c] && c > pv[[r]], M[[r, c]] = Unique["u"]; AppendTo[vars, M[[r, c]]]], {r, qv}, {c, ms}];
       Psi[s] = M; Ker[s] = Table[UnitVector[ms, c] - Sum[M[[r, c]] UnitVector[ms, pv[[r]]], {r, qv}], {c, Complement[Range[ms], pv]}]]], {s, slotsAll}];
   Do[If[msD[[d + 1, b]] > 0 && Ker[{d, b}] =!= {},
     Do[If[adj[[a, b]] == 1 && msD[[d + 2, a]] > 0 && Psi[{d + 1, a}] =!= {},
       Do[eqs = Join[eqs, Flatten[Psi[{d + 1, a}] . Sum[kr[[i]] trans[{d, b, i, a}][[vv, k]], {i, msD[[d + 1, b]]}]]], {kr, Ker[{d, b}]}, {vv, 2}, {k, dims[[a]]}]], {a, ncl}]], {d, 0, Dmax - 2}, {b, ncl}];
   eqs = DeleteCases[rd /@ eqs, 0];
   {vars, eqs, Ker}];
emptyQ[vars_, eqs_] := Which[eqs === {}, False, vars === {}, True, True, GroebnerBasis[Append[eqs, zet^4 + 1], Append[vars, zet]] === {1}];
toKT[x_] := Module[{y, tg}, y = x /. {Power[-1, r_Rational] /; IntegerQ[4 r] :> zet^Mod[4 r, 8]} /. {Complex[a_, b_] :> a + b zet^2} /.
     {Power[2, r_Rational] /; Denominator[r] == 2 :> 2^(r - 1/2) (zet - zet^3)};
   tg = Together[y]; If[! FreeQ[tg, Power[_?NumberQ, _Rational] | Complex | Root | AlgebraicNumber | I], Return[$Failed]]; nrmT[tg]];
nEmpty = 0; nCharts = 0; nSolveFail = 0; nConvFail = 0; nVerFail = 0; raw = {}; chartLog = {}; certLog = {};
(* certificate that a non-empty chart has NO other solutions: an isolated solution u = p(zet) is the whole solution set iff every u_i - p_i(zet)
   lies in J = (eqs, zet^4 + 1) (then every solution over the algebraic closure has u_i = p_i(zet)); a family must fill the whole cell (no equations) *)
certIso[vars_, eqs_, rules_] := Module[{ord = Append[vars, zet], gb}, gb = GroebnerBasis[Append[eqs, zet^4 + 1], ord, MonomialOrder -> Lexicographic];
   andAll[Table[Module[{tg = Together[v /. rules]}, PolynomialReduce[v - rd[Numerator[tg] finv[Denominator[tg]]], gb, ord, MonomialOrder -> Lexicographic][[2]] === 0], {v, vars}]]];
Do[Module[{pat = patterns[[ip]], slots, chartsPer},
   slots = Select[Keys[pat], 0 < pat[#] < msD[[#[[1]] + 1, #[[2]]]] &];
   chartsPer = Table[Subsets[Range[msD[[s[[1]] + 1, s[[2]]]]], {pat[s]}], {s, slots}];
   Do[Module[{piv = AssociationThread[slots -> pv], vars, eqs, Ker, sols, ver},
      nCharts++; {vars, eqs, Ker} = chartEqs[pat, piv];
      If[emptyQ[vars, eqs], nEmpty++,
       sols = If[eqs === {}, {{}}, Quiet[Solve[Thread[(eqs /. zet -> (1 + I)/Sqrt[2]) == 0], vars]]];
       If[! ListQ[sols], nSolveFail++; Print["  Solve failed: pattern ", ip, " chart ", pv],
        Do[Module[{free, tr, rules, conv},
           free = Complement[vars, sol[[All, 1]]]; tr = Thread[free -> Table[Symbol["t" <> ToString[i]], {i, Length[free]}]];
           conv = Map[#[[1]] -> toKT[#[[2]] /. tr] &, sol];
           If[! FreeQ[conv, $Failed], nConvFail++; Print["  conversion to K failed: pattern ", ip, " ", sol],
            rules = Join[conv, tr];
            ver = andAll[ztT /@ (eqs /. rules)];
            If[! ver, nVerFail++; Print["  exact verification FAILED: pattern ", ip, " chart ", pv],
             AppendTo[raw, {pat, piv, Length[free], Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Map[nrmT, Ker[s] /. rules, {2}]]], {d, 0, Dmax - 1}, {a, ncl}], ip}];
             AppendTo[chartLog, {ip, Length[vars], Length[eqs], Length[free]}];
             AppendTo[certLog, Which[Length[free] == 0 && vars === {}, True, Length[free] == 0, Length[sols] == 1 && certIso[vars, eqs, rules], True, eqs === {} && Length[sols] == 1]]]]], {sol, sols}]]]], {pv, Tuples[chartsPer]}]], {ip, Length[patterns]}];
Print["  charts ", nCharts, ";  decided empty by the Groebner basis {1}: ", nEmpty, ";  raw solutions ", Length[raw], " (free-parameter counts ", Tally[raw[[All, 3]]], ");  chart sizes {pattern, #vars, #eqs, #free} of the solutions: ", chartLog, tm[]];
chk["Solve returned a solution list for every non-empty chart, every solution converted to K (or K(t)) and verified EXACTLY in the chart equations", nSolveFail == 0 && nConvFail == 0 && nVerFail == 0];
chk["no solution component has two or more free parameters (the fixed locus of Z is at most one-dimensional)", raw === {} || Max[raw[[All, 3]]] <= 1];
chk["every non-empty chart is certified complete: an isolated solution is the whole solution set of its chart (u_i - p_i(zet) in the ideal, Groebner basis), a family fills its whole cell (no equations)",
  Length[certLog] == Length[raw] && andAll[certLog]];
Print["  certificates per raw solution: ", certLog];
(* controls of the solving machinery, on the first solution with no free parameter *)
Module[{iso = Select[raw, #[[3]] == 0 &]},
  If[iso =!= {}, Module[{s = iso[[1]], pat, piv, vars, eqs, Ker},
     pat = s[[1]]; piv = s[[2]]; {vars, eqs, Ker} = chartEqs[pat, piv];
     If[vars =!= {}, Module[{sol = Quiet[Solve[Thread[(eqs /. zet -> (1 + I)/Sqrt[2]) == 0], vars]], rules},
        rules = Map[#[[1]] -> toKT[#[[2]]] &, First[sol]];
        ctrl["the first isolated solution with one coordinate shifted by 1 violates the chart equations exactly", ! andAll[ztT /@ (eqs /. MapAt[rd[# + 1] &, rules, {1, 2}])]];
        ctrl["the same chart with an extra equation u_1 = u_1(solution) + 1 is decided empty by the Groebner basis", emptyQ[vars, Append[eqs, rd[vars[[1]] - (vars[[1]] /. rules) - 1]]]];
        ctrl["the completeness certificate fails for a wrong point (first coordinate + 1)", ! certIso[vars, eqs, MapAt[rd[# + 1] &, rules, {1, 2}]]]]]]]];
Global`pkgPut[{"mode" -> mode, "range" -> rng, "nPatterns" -> Length[patterns], "nCharts" -> nCharts, "nEmpty" -> nEmpty, "raw" -> raw, "chartLog" -> chartLog, "certLog" -> certLog,
   "note" -> "E7 Part K1 stage 2 over K = Q(zet): raw = {pattern, pivots, #free parameters (t1, ...), Ker[[d+1, a]] = basis rows (U_a(R_d)-coordinates) of S_(d,a), pattern index}"},
  dataDir <> "/e7k1x-charts-" <> mode <> If[rng === All, "", "-" <> ToString[rng[[1]]] <> "-" <> ToString[rng[[2]]]] <> ".m"];
Print["  written ", dataDir, "/e7k1x-charts-", mode, If[rng === All, "", "-" <> ToString[rng[[1]]] <> "-" <> ToString[rng[[2]]]], ".m", tm[]];
finish[];
