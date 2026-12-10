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
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m", "route2e7/lr7c23/c2-link/", "route2e7/lr7c23/c3-one/", "route2e7/lr7c23/c3-two/"};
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
(* asm-b.wls : agent c3-asm (E7 large radius, workflow 3).  The combinatorial type of the eight canonical strings for t >= 5, DERIVED from
   the bend lists (defdata), the link's N (C2) and the signs certified by the two stability implementations (C3), and checked item by item
   against the type assumed by the bookkeeping: LR7/b (S1)-(S5), its Appendix A (b-skeleton.txt), its b-geom.m skeleton (the file the
   bookkeeping scripts read), and c3-one's type.
   T1 the type from implementation 1 and from implementation 2 (edge directions from (B0), crossing lift intervals from the certified signs
      of c of the window lifts, vertex types, hairpins, partner relations);  T2 Appendix A;  T3 b-geom.m;  T4 c3-one's type;  T5 totals;
   I2 (S2) the level of C;  I3 (S3) the C-turns, with an explicit bound on the partner position (exact rational constant, all t >= 5);
   I4 (S4) the starts: direction, rotation sense, distance from the vertical, the C-start partners (exact rational inequalities with the
      certified sup bounds of |psi_b + theta_b| of both implementations);  I5 (S5);  NS numerical sanity (C1's truth roots; not proof);
   controls.  Writes data/asm-type.m. *)

Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-lib.wl"}]];
Print["asm-b.wls  ", DateString[]];
Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-data.wl"}]];

(* ---------- certified edge directions ---------- *)
b0Sign[impl_Integer, a_String, b_String] := Module[{x = certSign[impl, {{"B0", {a, b}}, "Re"}]},
   If[MissingQ[x], x = certSign[impl, {{"B0", {b, a}}, "Re"}]; If[MissingQ[x], Missing[], -x], x]];
onePrimeMax[impl_Integer] := AllTrue[DeleteCases[trk, "1'"], b0Sign[impl, "1'", #] === 1 &];
levelDir[lab_String, e_Integer] := Module[{ends = edgeEnds[lab, e]}, If[ends[[2]] === "far", 1, Sign[levOf[ends[[2, 1]]] - levOf[ends[[1, 1]]]]]];
edgeDirCert[impl_Integer, lab_String, e_Integer] := Module[{ends = edgeEnds[lab, e]},
   Which[ends[[2]] === "far", If[ends[[1, 1]] === "1'" && onePrimeMax[impl], 1, Missing[]],
    ends[[1, 1]] === ends[[2, 1]], Missing[],
    True, b0Sign[impl, ends[[2, 1]], ends[[1, 1]]]]];

(* ---------- derived crossings: the lifts of a crossed label inside the window, side from the certified sign of c ---------- *)
levOfV[v_] := If[v === "far", Infinity, levOf[v[[1]]]];
windowLifts[lab_String, e_Integer, c_String] := Sort[Select[kB1Two, #[[2]] === lab && #[[3]] === e && #[[4, 1]] === c &][[All, 4, 2]]];
crossDerived[impl_Integer, lab_String, e_Integer, sgnMod_: Identity] := Module[{ends = edgeEnds[lab, e], la, lb, dir, labs},
   la = levOfV[ends[[1]]]; lb = levOfV[ends[[2]]]; dir = levelDir[lab, e];
   labs = SortBy[Select[trk, Min[la, lb] < levOf[#] < Max[la, lb] &], dir levOf[#] &];
   Map[Function[c, Module[{ns = windowLifts[lab, e, c], sd, below, above, nB, ok},
       sd = Map[sgnMod[certSign[impl, {{"B1", lab, e, {c, #}}, "c"}]] dir &, ns];
       below = Pick[ns, sd, -1]; above = Pick[ns, sd, 1];
       ok = Length[below] > 0 && Length[above] > 0 && Length[below] + Length[above] == Length[ns] && Max[below] < Min[above] &&
         below === Range[Min[below], Max[below]] && above === Range[Min[above], Max[above]] && Max[below] + 1 == Min[above];
       nB = If[ok, Max[below], Missing[]];
       <|"label" -> c, "corner" -> cornerOf[c], "nBelow" -> nB, "gap" -> If[ok, gapFromLowerLift[cornerOf[c], nB + Nof[c]], Missing[]], "ok" -> ok,
         "window" -> ns|>]], labs]];

(* ---------- the derived type of a string ---------- *)
derivedType[impl_Integer, lab_String] := Module[{vv = vertsOf[lab], ne = nEdges[lab], dirs, edges, verts, st},
   dirs = Table[edgeDirCert[impl, lab, e], {e, ne}];
   edges = Table[<|"edge" -> e, "dir" -> dirs[[e]], "crossings" -> crossDerived[impl, lab, e]|>, {e, ne}];
   verts = Table[Module[{v = vv[[i + 1]], dIn = dirs[[i]], dOut = dirs[[i + 1]], typ},
      typ = Which[MemberQ[{"1", "4"}, v[[1]]], "Cturn", dIn =!= dOut, "Uturn", True, "pass"];
      <|"bend" -> i, "id" -> v, "corner" -> cornerOf[v[[1]]], "k" -> kOf[v], "side" -> sidesOf[lab][[i]], "dIn" -> dIn, "dOut" -> dOut,
        "type" -> typ, "hairpin" -> (vv[[i]] === vv[[i + 2]]), "cw" -> (typ === "Cturn" && sidesOf[lab][[i]] === -1)|>], {i, ne - 1}];
   st = <|"id" -> vv[[1]], "corner" -> cornerOf[lab], "k" -> kOf[vv[[1]]], "dir" -> If[dirs[[1]] === 1, "out", If[dirs[[1]] === -1, "in", Missing[]]]|>;
   <|"label" -> lab, "start" -> st, "edges" -> edges, "verts" -> verts|>];

(* ================================================================================================ *)
section["T1  the type derived from the bend lists, N (C2) and the certified signs of each implementation"];
check["T1 every edge joins two different labels or ends at the far end, and its two levels differ (no vertical edge at leading order)",
  AllTrue[Flatten[Table[{lab, e}, {lab, trk}, {e, nEdges[lab]}], 1], Function[le, Module[{ends = edgeEnds @@ le},
      ends[[2]] === "far" || (ends[[1, 1]] =!= ends[[2, 1]] && levOf[ends[[1, 1]]] != levOf[ends[[2, 1]]])]]]];
check["T1 every last edge starts at a lift of 1' (the label of maximal level), and (B0) certifies Re ell_1' > Re ell_c for every c != 1' in both implementations",
  AllTrue[trk, edgeEnds[#, nEdges[#]][[1, 1]] === "1'" &] && onePrimeMax[1] && onePrimeMax[2]];
typ1 = AssociationMap[derivedType[1, #] &, trk]; typ2 = AssociationMap[derivedType[2, #] &, trk];
check["T1 both implementations certify every edge direction (78 edges), equal to the sign of the level difference",
  AllTrue[trk, Function[lab, AllTrue[Range[nEdges[lab]], typ1[lab]["edges"][[#]]["dir"] === levelDir[lab, #] && typ2[lab]["edges"][[#]]["dir"] === levelDir[lab, #] &]]]];
allCross[ty_Association] := Flatten[Table[ty[lab]["edges"][[All, "crossings"]], {lab, trk}]];
check["T1 every crossed corner level has, inside the window, lifts certified below and lifts certified above the edge, consecutive in n (implementation 1)",
  AllTrue[allCross[typ1], TrueQ[#["ok"]] &]];
check["T1 the same for implementation 2", AllTrue[allCross[typ2], TrueQ[#["ok"]] &]];
stripWin[a_Association] := KeyDrop[Map[stripWin, a], "window"]; stripWin[l_List] := Map[stripWin, l]; stripWin[x_] := x;
check["T1 the two implementations give the same type (starts, edge directions, every crossing lift interval, vertices)",
  AllTrue[trk, Function[lab, stripWin[typ1[lab]] === stripWin[typ2[lab]]]]];
info["number of crossings: ", Length[allCross[typ1]], "; window lifts per crossing: ", Sort[Tally[Length[#["window"]] & /@ allCross[typ1]]]];

(* ================================================================================================ *)
section["T2  comparison with LR7/b Appendix A (b-skeleton.txt)"];
skelLines = Select[StringSplit[skelText, "\n"], StringContainsQ[#, ": start"] &];
parseSkel[line_String] := Module[{lb, rest, toks, st, eds, vts},
   {lb, rest} = StringSplit[line, ": ", 2];
   toks = StringSplit[rest, " | "];
   st = First[StringCases[toks[[1]], RegularExpression["start \\(([0-9']+),(-?[0-9]+)\\) (\\S+) k=(-?[0-9]+) (out|in)"] :>
        <|"id" -> {"$1", ToExpression["$2"]}, "corner" -> cornerShort["$3"], "k" -> ToExpression["$4"], "dir" -> "$5"|>]];
   eds = Map[Function[tk, <|"dir" -> If[StringStartsQ[tk, "up"], 1, -1],
        "crossings" -> StringCases[tk, RegularExpression["([A-Za-z0-9]+):(-?[0-9]+)"] :> {cornerShort["$1"], ToExpression["$2"]}]|>], toks[[2 ;; -2 ;; 2]]];
   vts = Map[Function[tk, First[StringCases[tk, RegularExpression["\\(([0-9']+),(-?[0-9]+)\\)([+-]) (\\S+) k=(-?[0-9]+) (\\S+)"] :>
         <|"id" -> {"$1", ToExpression["$2"]}, "side" -> If["$3" === "+", 1, -1], "corner" -> cornerShort["$4"], "k" -> ToExpression["$5"],
          "type" -> Which[StringStartsQ["$6", "Cturn"], "Cturn", StringStartsQ["$6", "U-turn"], "Uturn", "$6" === "pass", "pass", True, "??"],
          "hairpin" -> StringContainsQ["$6", "hairpin"], "cw" -> StringContainsQ["$6", "(cw)"]|>]]], toks[[3 ;; -2 ;; 2]]];
   <|"label" -> lb, "start" -> st, "edges" -> eds, "verts" -> vts, "far" -> (toks[[-1]] === "far")|>];
appA = AssociationMap[Function[lab, parseSkel[SelectFirst[skelLines, StringStartsQ[#, lab <> ": "] &]]], trk];
check["T2 Appendix A has one line per label, each ending at the far end, with as many edges and vertices as the bend list",
  Length[skelLines] == 8 && AllTrue[trk, appA[#]["label"] === # && appA[#]["far"] && Length[appA[#]["edges"]] == nEdges[#] && Length[appA[#]["verts"]] == nEdges[#] - 1 &]];
cmpAppA[ty_Association, ap_Association] := AllTrue[trk, Function[lab, Module[{d = ty[lab], a = ap[lab]},
      a["start"] === KeyTake[d["start"], {"id", "corner", "k", "dir"}] &&
       (a["edges"][[All, "dir"]] === d["edges"][[All, "dir"]]) &&
       (a["edges"][[All, "crossings"]] === Map[Function[ed, {#["corner"], #["gap"]} & /@ ed["crossings"]], d["edges"]]) &&
       (a["verts"] === Map[KeyTake[#, {"id", "side", "corner", "k", "type", "hairpin", "cw"}] &, d["verts"]])]]];
check["T2 Appendix A = the certified type: every start (label, n, corner, local lift k = n + N, out/in), every edge direction and crossing lift interval [corner:gap] in order, every vertex (label, n, side, corner, k, type, hairpin, cw)",
  cmpAppA[typ1, appA] && cmpAppA[typ2, appA]];

(* ================================================================================================ *)
section["T3  comparison with LR7/b's b-geom.m skeleton (the file read by the bookkeeping scripts b-book-a/b)"];
idx2[v_] := {idxOf[v[[1]]], v[[2]]};
cmpGeom[ty_Association] := AllTrue[trk, Function[lab, Module[{d = ty[lab], g = geom["skeleton"][lab]},
      g["start"]["id"] === idx2[d["start"]["id"]] && g["start"]["corner"] === d["start"]["corner"] && g["start"]["k"] === d["start"]["k"] &&
       g["start"]["dir"] === d["start"]["dir"] &&
       g["edges"][[All, 1]] === d["edges"][[All, "dir"]] &&
       g["edges"][[All, 2]] === Map[Function[ed, {idxOf[#["label"]], #["corner"], #["gap"], #["nBelow"]} & /@ ed["crossings"]], d["edges"]] &&
       Map[KeyTake[#, {"id", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] &, g["verts"]] ===
        Map[<|"id" -> idx2[#["id"]], "corner" -> #["corner"], "k" -> #["k"], "side" -> #["side"], "dIn" -> #["dIn"], "dOut" -> #["dOut"],
            "type" -> #["type"], "hairpin" -> #["hairpin"]|> &, d["verts"]]]]];
check["T3 b-geom.m's skeleton = the certified type (starts, edge directions, crossings {label, corner, gap, nBelow}, vertices {id, corner, k, side, dIn, dOut, type, hairpin})",
  cmpGeom[typ1] && cmpGeom[typ2]];
check["T3 b-geom.m's start rotation: 'clockwise' for the five inward starts, 'none' for the three outward ones (see I4 for the certified sense)",
  AllTrue[trk, geom["skeleton"][#]["start"]["rot"] === If[typ1[#]["start"]["dir"] === "in", "clockwise", "none"] &]];
check["T3 b-geom.m's N, corners, levels = the link's N, corners and the C1 levels", geom["N"] === Nlink && geom["corners"] === (cornerOf /@ trk) && geom["levels"] === (levOf /@ trk)];

(* ================================================================================================ *)
section["T4  comparison with c3-one's type (stab-one.m)"];
info["c3-one type keys: ", Keys[one["type"]["3"]], "; start: ", one["type"]["3"]["start"]];
cmpOne[ty_Association] := AllTrue[trk, Function[lab, Module[{d = ty[lab], o = one["type"][lab]},
      o["start"]["id"] === idx2[d["start"]["id"]] && o["start"]["corner"] === d["start"]["corner"] && o["start"]["k"] === d["start"]["k"] &&
       o["start"]["dir"] === d["start"]["dir"] && Length[o["edges"]] == Length[d["edges"]] &&
       AllTrue[Range[Length[d["edges"]]], Function[e, o["edges"][[e]]["dir"] === d["edges"][[e]]["dir"] &&
          ({#["label"], #["corner"], #["nBelow"], #["gap"]} & /@ o["edges"][[e]]["crossings"]) === ({#["label"], #["corner"], #["nBelow"], #["gap"]} & /@ d["edges"][[e]]["crossings"])]]]]];
check["T4 c3-one's type = the certified type (starts; per edge the direction and the crossings {label, corner, nBelow, gap})", cmpOne[typ1]];

(* ================================================================================================ *)
section["T5  totals"];
vAll = Flatten[Table[typ1[lab]["verts"], {lab, trk}]];
nCt = Count[vAll, x_ /; x["type"] === "Cturn"]; nU = Count[vAll, x_ /; x["type"] === "Uturn"]; nP = Count[vAll, x_ /; x["type"] === "pass"];
totals = <|"starts" -> 8, "crossings" -> Length[allCross[typ1]], "vertices" -> Length[vAll], "Cturns" -> nCt,
   "Cturns ccw" -> Count[vAll, x_ /; x["type"] === "Cturn" && x["side"] === 1], "Cturns cw" -> Count[vAll, x_ /; x["cw"]],
   "Cturn hairpins" -> Count[vAll, x_ /; x["type"] === "Cturn" && x["hairpin"]], "Uturns" -> nU,
   "Uturn hairpins" -> Count[vAll, x_ /; x["type"] === "Uturn" && x["hairpin"]], "passes" -> nP, "events" -> 8 + Length[allCross[typ1]] + nCt + 2 nU + nP|>;
info["totals: ", totals];
check["T5 8 starts, 261 crossings, 70 vertices = 29 C-turns (28 counterclockwise, 7 of them hairpins; 1 clockwise) + 26 U-turns (1 hairpin) + 15 passes; 365 events = 8 + 261 + 96",
  totals === <|"starts" -> 8, "crossings" -> 261, "vertices" -> 70, "Cturns" -> 29, "Cturns ccw" -> 28, "Cturns cw" -> 1, "Cturn hairpins" -> 7,
     "Uturns" -> 26, "Uturn hairpins" -> 1, "passes" -> 15, "events" -> 365|>];
check["T5 the C-turn hairpins are the 7 bends at (1,1) between two visits of (1',-2); the U-turn hairpin is (2,0) of T[1'] between two visits of (2'',0); the clockwise C-turn is the first (1,4) of T[1']",
  Module[{hp = Select[vAll, #["hairpin"] &]}, Count[hp, x_ /; x["id"] === {"1", 1}] == 7 && Count[hp, x_ /; x["id"] === {"2", 0}] == 1 && Length[hp] == 8 &&
    Select[Table[{lab, #["bend"]} & /@ Select[typ1[lab]["verts"], #["cw"] &], {lab, trk}], # =!= {} &] === {{{"1'", 1}}}]];
check["T5 every C-turn hairpin at (1,1) lies between two visits of (1',-2)",
  AllTrue[trk, Function[lab, AllTrue[Select[typ1[lab]["verts"], #["hairpin"] && #["id"] === {"1", 1} &], vertsOf[lab][[#["bend"]]] === {"1'", -2} &]]]];

(* ================================================================================================ *)
section["I2  (S2): crossing lift intervals and the level of C"];
info["(S2) first part = T1-T4: the 261 crossing lift intervals are fixed by the certified signs of c of the window lifts; lifts outside the window"];
info["      lie above or below the whole edge by the window lemma (both implementations)."];
check["I2 the only vertex of label 4 (C-) is the start of T[4]; so the only edge with an end on the level of C- is the first edge of T[4]",
  Count[Flatten[Table[Most[vertsOf[lab]], {lab, trk}], 1], x_ /; x[[1]] === "4"] == 1 && vertsOf["4"][[1]] === {"4", 1}];
check["I2 (B0) certifies Re ell_4 < Re ell_c for every c != 4, and Re ell_1 < Re ell_c for every c != 1, 4 (both implementations): no edge crosses the level of C except the first edge of T[4]",
  AllTrue[{1, 2}, Function[im, AllTrue[DeleteCases[trk, "4"], b0Sign[im, "4", #] === -1 &] && AllTrue[DeleteCases[trk, "1" | "4"], b0Sign[im, "1", #] === -1 &]]]];
c4cross = Function[im, Module[{ns = windowLifts["4", 1, "1"], sd},
    sd = Map[certSign[im, {{"B1", "4", 1, {"1", #}}, "c"}] &, ns]; {ns, sd}]];
info["T[4] e1 (up) against the lifts (1, n) in the window: {n, certified sign of c} = ", Transpose[c4cross[1]]];
check["I2 the first edge of T[4] (up, from (4,1)) passes the level of C+ between the lifts (1,4) (below, c < 0) and (1,5) (above, c > 0): between the local lifts 4 and 5, inside the start; both implementations",
  AllTrue[{1, 2}, Function[im, Module[{x = c4cross[im]}, Pick[x[[1]], x[[2]], -1] === Range[Min[x[[1]]], 4] && Pick[x[[1]], x[[2]], 1] === Range[5, Max[x[[1]]]]]]]];

(* ================================================================================================ *)
section["I3  (S3): the C-turns"];
cTurns = Flatten[Table[Map[Append[#, "string" -> lab] &, Select[typ1[lab]["verts"], #["type"] === "Cturn" &]], {lab, trk}]];
check["I3 every vertex on the level of C is a lift (1, k) of u_1 (C+), with both legs to the right (dIn = -1, dOut = +1, certified by (B0))",
  Length[cTurns] == 29 && AllTrue[cTurns, #["id"][[1]] === "1" && #["dIn"] === -1 && #["dOut"] === 1 &]];
partnerRel[im_Integer, ct_Association] := Module[{lab = ct["string"], i = ct["bend"], pn = {"4", ct["id"][[2]] - 4}},
   {certSign[im, {{"B1", lab, i, pn}, "f-l"}], certSign[im, {{"B1", lab, i + 1, pn}, "f"}]}];
check["I3 at every C-turn (1, k) the partner (4, k - 4) has the same local lift k, and it lies BEHIND the vertex for both legs: f - l > 0 on the incoming leg (u_in > 1), f < 0 on the outgoing leg (u_out < 0), certified by both implementations",
  AllTrue[cTurns, kOf[{"4", #["id"][[2]] - 4}] === #["k"] && partnerRel[1, #] === {1, -1} && partnerRel[2, #] === {1, -1} &]];
check["I3 all C-turns are counterclockwise (side +1) except the first visit of (1,4) by T[1'] (side -1); the sides are certified by (B2) (non-hairpins) in both implementations",
  Select[cTurns, #["side"] === -1 &][[All, {"string", "bend"}]] === {<|"string" -> "1'", "bend" -> 1|>} &&
   AllTrue[Select[cTurns, ! #["hairpin"] &], certSign[1, {{"B2", #["string"], #["bend"], #["id"]}, "T"}] === #["side"] && certSign[2, {{"B2", #["string"], #["bend"], #["id"]}, "T"}] === #["side"] &]];
info["Outside the turn (hand, on certified inputs): both legs point into the open right half-plane at (1,k) (their other ends lie on higher levels,"];
info["  (B0)), the partner lies in the open left half-plane (Re ell_4 < Re ell_1, (B0) C pair); the sectors swept by folding the legs onto the"];
info["  horizontal ray Sigma_+ lie within angle < pi/2 of Sigma_+, so they never contain the partner, and a loop around (1,k) of radius less than"];
info["  |ell_4 - ell_1 - 8 pi i| (> 0, the C pair is separated, C1) does not reach it.  Equivalently: the partner is behind both legs (certified above)."];
(* the partner position: |ell_4 - ell_1 - 8 pi i + 4 r| <= 4 s delta for all t >= 5, delta an exact rational (hand bound, constants from the C1 file) *)
s0 = c1["s0"];
cb4 = c1["bounds"]["4"]["cAlongPathS"]; cb1 = c1["bounds"]["1"]["cAlongPathS"];
check["I3 the C1 data: s0 = 41043/500000 (C1 certifies e^{-5/2} <= s0); c_{C+} = -c_{C-} along the path; c_{C-} = sum of unimodular multiples of s^3, s^5, s^11",
  s0 === 41043/500000 && Simplify[cb4 + cb1] === 0 && Sort[Exponent[cb4, Global`s, List]] === {3, 5, 11} &&
   AllTrue[{3, 5, 11}, Simplify[Abs[Coefficient[cb4, Global`s, #]]] === 1 &]];
cbBound[x_] := x^3 + x^5 + x^11;
ePolyOK[lab_String] := Module[{ep = c1["bounds"][lab]["Epoly"], cl}, cl = CoefficientList[ep, Global`s]; AllTrue[cl, # >= 0 &] && Min[Exponent[ep, Global`s, List]] >= 5];
check["I3 E_{C-}, E_{C+} are polynomials in s with non-negative coefficients and exponents >= 5 (so E_b(s)/s is non-decreasing)", ePolyOK["4"] && ePolyOK["1"]];
eAt[lab_String, x_] := c1["bounds"][lab]["Epoly"] /. Global`s -> x;
deltaP = (1/3) s0^2/(1 - s0^2) + (1/2) (cbBound[s0]/s0)/(1 - cbBound[s0]^2) + (eAt["4", s0] + eAt["1", s0])/(4 s0);
info["delta = ", N[deltaP, 8], "  (= (1/3) s0^2/(1 - s0^2) + (1/2)(s0^2 + s0^4 + s0^10)/(1 - (s0^3 + s0^5 + s0^11)^2) + (E_4(s0) + E_1(s0))/(4 s0))"];
check["I3 PARTNER POSITION: for every t >= 5 and every k, (4, k-4) - (1, k) = ell_4 - ell_1 - 8 pi i = -4 r (1 + eps) with |eps| <= delta < 1/150; hence the partner lies at the direction -11 pi/12 within arcsin(delta) < 0.0068 rad (0.0022 pi) and at the distance 4 s (1 +- delta) from (1, k)",
  deltaP < 1/150 && deltaP^2/(1 - deltaP^2) < (68/10000)^2];
info["Proof of the bound (hand, every step elementary): by the positions (c2-link A5), ell_4 - ell_1 - 8 pi i = (psi_4 - psi_1) + (theta_4 - theta_1), y_4 - y_1 = 8,"];
info["  psi_4 - psi_1 = 2 Log(1-r) - 2 Log(1+r) + Log(1+c_4) - Log(1-c_4) = -4 artanh(r) + 2 artanh(c_4) (principal branches, |r|, |c_4| < 1);"];
info["  |artanh z - z| <= |z|^3/(3(1-|z|^2)), |artanh w| <= |w|/(1-|w|^2), |c_4| <= s^3 + s^5 + s^11, |theta_b| <= E_b(s) <= (E_b(s0)/s0) s;"];
info["  each of the three resulting terms divided by 4 s is non-decreasing in s, so its value at s0 bounds it for all s <= s0, i.e. all t >= 5."];

(* ================================================================================================ *)
section["I4  (S4): the starts"];
dSupTwo = AssociationThread[trk -> (trk /. two["window"]["dSup"])];
dSupOne = AssociationThread[trk -> conds1["dBar"]];
check["I4 the certified sup bounds of |psi_b + theta_b| over t >= 5: exact positive rationals from both implementations (c3-two window lemma; c3-one dBar), all < pi/2",
  AllTrue[Join[Values[dSupTwo], Values[dSupOne]], Element[#, Rationals] && 0 < # < 157/100 &]];
info["sup |d_b| (c3-two): ", N[Values[dSupTwo], 4], ";  (c3-one): ", N[Values[dSupOne], 4]];
check["I4 l_p = a log 2 + b log 3 with the coefficients used here (exp compared exactly with the link's lp)", AllTrue[trk, Exp[link["lp"][#]] === 2^lCoef[#][[1]] 3^lCoef[#][[2]] &]];
startData[lab_String] := Module[{a = vertsOf[lab][[1]], b = vertsOf[lab][[2]]},
   <|"A" -> a, "B" -> b, "dL" -> levOf[b[[1]]] - levOf[a[[1]]], "dlc" -> lCoef[b[[1]]] - lCoef[a[[1]]], "dY" -> yy[b] - yy[a]|>];
startIneqs[lab_String, dsup_Association, tanAlpha_] := Module[{sd = startData[lab], dl, dlAbs, dd, reLow, imUp},
   dl = logComboBounds @@ sd["dlc"]; dlAbs = Max[Abs[dl]];
   dd = dsup[sd["A"][[1]]] + dsup[sd["B"][[1]]];
   reLow = 5 Abs[sd["dL"]] - dlAbs - dd;               (* |Re(B - A)| >= |dL| t - |dl| - dd >= reLow for t >= 5, increasing in t *)
   imUp = piBounds[[2]] Abs[sd["dY"]] + dd;              (* |Im(B - A)| <= pi |dY| + dd *)
   <|"dirOK" -> If[sd["dL"] > 0, 5 sd["dL"] + dl[[1]] - dd > 0, 5 sd["dL"] + dl[[2]] + dd < 0],
     "imOK" -> piBounds[[1]] Abs[sd["dY"]] > dd, "imSign" -> Sign[sd["dY"]], "steepOK" -> (reLow > tanAlpha imUp), "ratioLow" -> reLow/imUp|>];
expDirS4 = <|"2" -> "out", "4" -> "out", "1" -> "out", "2'" -> "in", "1'" -> "in", "2''" -> "in", "3'" -> "in", "3" -> "in"|>;
check["I4 (S4) the directions: outward (Re(B - A) > 0, |theta| < pi/2) for 1, 4, 2; inward for 2', 1', 2'', 3', 3 -- certified by (B0) in both implementations (T1), and again here by the exact inequality |dL| t + l-differences - sup|d| > 0 with each implementation's sup bounds",
  AllTrue[trk, typ1[#]["start"]["dir"] === expDirS4[#] && typ2[#]["start"]["dir"] === expDirS4[#] &] &&
   AllTrue[trk, startIneqs[#, dSupTwo, 1]["dirOK"] && startIneqs[#, dSupOne, 1]["dirOK"] &]];
check["I4 (S4) the rotation sense: Im(B - A) has the sign of pi (y_B - y_A) for every first edge (|pi dY| >= 7 pi/24 > sup|d_A| + sup|d_B|): the five inward first edges point into (-pi, -pi/2), i.e. all inward starts turn CLOCKWISE from the outward ray; outward: T[1] counterclockwise (Im > 0), T[4] and T[2] clockwise (Im < 0)",
  AllTrue[trk, startIneqs[#, dSupTwo, 1]["imOK"] && startIneqs[#, dSupOne, 1]["imOK"] &] &&
   AllTrue[{"2'", "1'", "2''", "3'", "3"}, startIneqs[#, dSupTwo, 1]["imSign"] === -1 &] &&
   (startIneqs[#, dSupTwo, 1]["imSign"] & /@ {"1", "4", "2"}) === {1, -1, -1}];
check["I4 (S4) every first edge is closer to the horizontal than to the vertical for every t >= 5: |Re(B - A)| > |Im(B - A)|, i.e. | |theta| - pi/2 | > pi/4 (exact bound with each implementation's sup bounds)",
  AllTrue[trk, startIneqs[#, dSupTwo, 1]["steepOK"] && startIneqs[#, dSupOne, 1]["steepOK"] &]];
info["certified lower bounds of |Re(B - A)|/|Im(B - A)| over t >= 5 (c3-two sup bounds): ", Thread[trk -> N[startIneqs[#, dSupTwo, 1]["ratioLow"] & /@ trk, 4]]];
info["LR7/b's (S4) states | |theta| - pi/2 | > 1, i.e. |Re| > tan(1) |Im| = 1.557 |Im|: this is NOT certified (and false at t = 5 for T[3], NS below);"];
info["  the start rule needs only that the first edge is not vertical (the other lifts of the start lie on the vertical through it, and no obstacle"];
info["  lies strictly between two corner levels), which the line above certifies with room to spare."];
check["I4 (S4) the start of 4 (C-): the partner (1,5) lies strictly in the open first quadrant at (4,1) -- Re(ell_1 - ell_4) > 0 ((B0) C pair) and Im((1,5) - (4,1)) = Im(ell_1 - ell_4) + 8 pi > 0 ((A) for (4,1): m = Im(ell_4 - ell_1) - 8 pi < 0, n_41 = 4) -- while the first edge points into the fourth quadrant (Re > 0, Im < 0): the partner is not in the sector swept between the edge and the outward ray; also c > 0 (above the edge); both implementations",
  b0Sign[1, "4", "1"] === -1 && b0Sign[2, "4", "1"] === -1 && certSign[1, {{"A", {"4", "1"}, "m"}, "m"}] === -1 && certSign[2, {{"A", {"4", "1"}, "m"}, "m"}] === -1 &&
   SelectFirst[condsOne, keyOne[#] === {"A", {"4", "1"}, "m"} &]["n"] === 4 && Round[(yOf["4"] - yOf["1"])/2] === 4 &&
   startIneqs["4", dSupTwo, 1]["imSign"] === -1 && certSign[1, {{"B1", "4", 1, {"1", 5}}, "c"}] === 1 && certSign[2, {{"B1", "4", 1, {"1", 5}}, "c"}] === 1];
check["I4 (S4) the start of 1 (C+): the partner (4,-4) lies behind the start (f < 0, both implementations) and in the open left half-plane (Re ell_4 < Re ell_1), while T[1]'s first edge points into the first quadrant: not in the swept sector",
  certSign[1, {{"B1", "1", 1, {"4", -4}}, "f"}] === -1 && certSign[2, {{"B1", "1", 1, {"4", -4}}, "f"}] === -1 && b0Sign[1, "4", "1"] === -1 &&
   startIneqs["1", dSupTwo, 1]["imSign"] === 1];
info["The partner directions themselves: (4,-4) - (1,0) = -4 r (1 + eps) and (1,5) - (4,1) = 4 r (1 - eps), |eps| <= delta (I3): -11 pi/12 and pi/12"];
info["  within 0.0022 pi (LR7/b G2d2 checked +-pi/50 numerically)."];

(* ================================================================================================ *)
section["I5  (S5): labels, N_b, far end"];
check["I5 the labels of the corners and the lift offsets N_b used by the bookkeeping (b-geom.m) are the ones certified by the link C2", geom["N"] === Nlink && geom["corners"] === (cornerOf /@ trk)];
check["I5 the far end is to the right of every obstacle: Re e_f = log 50 + Re ell_1' > Re ell_c for every label c ((B0), both implementations); every string ends with an up edge from a lift of 1'",
  onePrimeMax[1] && onePrimeMax[2] && AllTrue[trk, typ1[#]["edges"][[-1]]["dir"] === 1 &]];

(* ================================================================================================ *)
section["NS  numerical sanity on C1's truth roots (Newton, 400 digits; NOT part of the proof)"];
truth = Global`pkgGet[lr7c1 <> "/c1-asm/data/steps156-c-truth.m"];
tTimes = Sort[Keys[truth["u"]]];
info["truth times: ", tTimes];
ellNum[lab_String, tv_] := Module[{e1 = c1["bounds"][lab]["ell1"][tv], u = truth["u"][tv][cornerOf[lab]]},
   N[e1 + 2 Pi I Nof[lab] + Log[u Exp[-e1]], 60]];
posNum[tv_, v_List] := ellNum[v[[1]], tv] + 2 Pi I v[[2]];
check["NS the continued logarithms from the truth lie within E_b of ell1_b + 2 pi i N_b at every truth time (the link's N)",
  AllTrue[tTimes, Function[tv, AllTrue[trk, Abs[ellNum[#, tv] - N[c1["bounds"][#]["ell1"][tv] + 2 Pi I Nof[#], 60]] <= N[c1["bounds"][#]["Epoly"] /. Global`s -> Exp[-tv/2], 60] &]]]];
angNum[lab_String, tv_] := Module[{z = posNum[tv, vertsOf[lab][[2]]] - posNum[tv, vertsOf[lab][[1]]]}, Abs[Abs[Arg[z]] - Pi/2]];
info["| |theta| - pi/2 | of the first edges (rad):"];
Do[info["  t = ", tv, ": ", Thread[trk -> N[angNum[#, tv] & /@ trk, 4]]], {tv, tTimes}];
check["NS every first edge has | |theta| - pi/2 | > pi/4 at all truth times (consistent with I4)", AllTrue[tTimes, Function[tv, AllTrue[trk, angNum[#, tv] > Pi/4 &]]]];
check["NS LR7/b's literal criterion | |theta| - pi/2 | > 1 FAILS at t = 5 for T[3] (value " <> ToString[N[angNum["3", 5], 4]] <> "): the correction in I4 is needed", angNum["3", 5] < 1];
epsNum[tv_, ph_] := Module[{z = posNum[tv, {"4", -4}] - posNum[tv, {"1", 0}], rr = Exp[I ph] Exp[-tv/2]}, Abs[z + 4 rr]/(4 Exp[-tv/2])];
info["|(4,-4) - (1,0) + 4 r|/(4 s) at the truth times: ", Thread[tTimes -> N[epsNum[#, Pi/12] & /@ tTimes, 4]], "  (bound delta = ", N[deltaP, 4], ")"];
check["NS the partner-position bound holds at all truth times (ratio <= delta)", AllTrue[tTimes, epsNum[#, Pi/12] <= deltaP &]];

(* ================================================================================================ *)
section["CONTROLS (each must be detected)"];
appAalt = appA; appAalt["2"] = ReplacePart[appA["2"], {"edges", 2, "crossings", 1, 2} -> appA["2"]["edges"][[2]]["crossings"][[1, 2]] + 1];
control["KB1 one gap of Appendix A changed (T[2] e2, p1:4 -> p1:5): the comparison fails", ! cmpAppA[typ1, appAalt]];
appAalt2 = appA; appAalt2["2"] = ReplacePart[appA["2"], {"verts", 1, "type"} -> "pass"];
control["KB2 one vertex type of Appendix A changed (T[2] (2'',0) U-turn -> pass): the comparison fails", ! cmpAppA[typ1, appAalt2]];
control["KB3 one certified crossing sign flipped (implementation 2, T[2] e2 / (2,-1)): the derived interval no longer matches Appendix A",
  Module[{sg = sgnTwo, ty}, sg[{{"B1", "2", 2, {"2", -1}}, "c"}] = -sg[{{"B1", "2", 2, {"2", -1}}, "c"}];
   Block[{sgnTwo = sg}, ty = AssociationMap[derivedType[2, #] &, trk]]; ! cmpAppA[ty, appA]]];
control["KB4 the type derived with N_2 + 1 (wrong lift offset of label 2): local lifts and gaps no longer match Appendix A",
  Module[{nn = Nof, ty}, nn["2"] += 1; Block[{Nof = nn}, ty = AssociationMap[derivedType[1, #] &, trk]]; ! cmpAppA[ty, appA]]];
control["KB5 b-geom.m with one nBelow changed: the comparison fails",
  Module[{g = geom, ok}, g[["skeleton", "3", "edges"]] = ReplacePart[geom["skeleton"]["3"]["edges"], {2, 2, 1, 4} -> 0];
   Block[{geom = g}, ok = cmpGeom[typ1]]; ! ok]];
control["KB6 (S4) with the sup bounds times 3: the inequality |Re| > |Im| is no longer certified for T[3] (the bound is not vacuous)",
  ! startIneqs["3", 3 dSupTwo, 1]["steepOK"]];
control["KB7 (S4) LR7/b's quantitative claim |Re| > tan(1) |Im| (tan 1 > 1557/1000) is not certified for T[3] (and is false at t = 5, NS)",
  ! startIneqs["3", dSupTwo, 1557/1000]["steepOK"]];
control["KB8 the partner bound with E6's branch (r = e^{i pi/8} s in place of e^{i pi/12} s) is violated at t = 5 (truth)", epsNum[5, Pi/8] > deltaP];
control["KB9 a C-turn partner relation flipped (implementation 1, T[2] bend 2 incoming leg): the (S3) check fails",
  Module[{so = schedOne, ok}, so[{{"B1", "2", 2, {"4", 0}}, "f-l"}] = {{5, Infinity, -1}}; Block[{schedOne = so}, ok = AllTrue[cTurns, partnerRel[1, #] === {1, -1} &]]; ! ok]];
control["KB10 the sign of (1,5) against T[4] e1 flipped: the C+ crossing of the first edge of T[4] is no longer between the lifts 4 and 5",
  Module[{sg = sgnTwo, x}, sg[{{"B1", "4", 1, {"1", 5}}, "c"}] = -1; Block[{sgnTwo = sg}, x = c4cross[2]];
   ! (Pick[x[[1]], x[[2]], -1] === Range[Min[x[[1]]], 4] && Pick[x[[1]], x[[2]], 1] === Range[5, Max[x[[1]]]])]];

(* ================================================================================================ *)
section["data/asm-type.m"];
outType = <|"note" -> "agent c3-asm, asm-b.wls: the combinatorial type of the eight canonical strings for every t >= 5, derived from the bend lists (defdata 371b13bb), N of the link (C2) and the signs certified by both stability implementations (C3); equal to LR7/b Appendix A, b-geom.m and c3-one's type.  Gap convention of LR7/b: A1/A3 gap n between the local lifts n-1 and n, A2 gap n between n and n+1; local lift k = n + N.",
   "N" -> Nlink, "trackerOrder" -> trk, "corners" -> cornerOf, "type" -> stripWin[typ1], "totals" -> totals,
   "partnerDelta" -> deltaP, "startRatioLow" -> AssociationMap[startIneqs[#, dSupTwo, 1]["ratioLow"] &, trk],
   "inputs" -> <|"link" -> sha[e7c3 <> "/c2-link/data/link.m"], "stabOne" -> sha[e7c3 <> "/c3-one/data/stab-one.m"], "stabTwo" -> sha[e7c3 <> "/c3-two/data/stab-two.m"],
     "defdata" -> sha[deffile], "C1" -> sha[c1file], "skeleton" -> sha[lr7 <> "/b/data/b-skeleton.txt"], "bgeom" -> sha[lr7 <> "/b/data/b-geom.m"]|>|>;
Global`pkgPut[outType, asmHere <> "/data/asm-type.m"];
check["data/asm-type.m written and read back identical", Global`pkgGet[asmHere <> "/data/asm-type.m"] === outType];
finish[];
