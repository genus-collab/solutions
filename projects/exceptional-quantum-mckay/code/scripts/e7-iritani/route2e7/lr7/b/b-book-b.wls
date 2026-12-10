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
(* b-book-b.wls -- agent b (E7 large radius, stage B), 6 Oct 2026.  THE BOOKKEEPING, implementation B (independent of b-lib-a.wl).
   Differences from implementation A:
   - the local data are READ from a2's deliverable E7LR/a2/e7-corner-integrals.m (passRoot (A1), passRootEven/Odd (A2), PnExpr and relabelTopExpr (A3),
     K, Kin), not transcribed; the A2 relabelling is E6's piGap of v-rules-lib.wl;
   - the chart of p6 is DERIVED in the script: its bottom labels from the top chart of E5&E6 by "top label t_j of E5&E6 = bottom label v_{j+2} of p6",
     its top chart by the requirement that the gap-0 passage be the identity;
   - the root is transported by WEYL WORDS: the element w of the corner's Weyl group (S_2, S_3 or S_4, enumerated by words in its simple reflections)
     with c(w gamma) = the permuted coefficient vector; downward passages by searching the orbit for the unique root whose upward passage gives the
     top root;
   - the vertex rule is formulated geometrically: the obstacle lies above the incoming edge iff side x direction = +1; the incoming edge passes in the
     gap on the other side; a U-turn then passes the other adjacent gap in the outgoing direction; a pass makes the single passage;
   - the crossing gaps are recomputed from nBelow and the lift offsets N (not read from the skeleton's gap field).
   Checks: the eps_b from the tail; the rows; the event lists agree with implementation A event by event (data/b-book-a.m); the rows equal R(q)^{-1}
   A^{-1}_pred; the 64 Laurent identities.  Controls: a wrong A3 relabelling (gap-0 map in every gap), the naive p6 bottom chart, the A2 relabelling of
   gap 0 in every gap, and a wrong A3 local value (P_n[v1] with q^{2n+2}) must change the rows.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
me = (Global`pkgVSP <> "/e7lr");
proj = Global`pkgVProj;
Print["b-book-b.wls  ", DateString[], "  ", $Version];
gd = Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"];
Cm = "Cart" /. gd; posR = "posRoots" /. gd; allR = Join[posR, -posR];
dims = AssociationThread[("irrNames" /. gd) -> ("dims" /. gd)];
sa[i_] := UnitVector[7, i];
ip[a_, b_] := a . Cm . b;
refl[b_, g_] := g - ip[g, b] b;
(* a2's expressions use the symbols i, n, aa, bb, cc; they are renamed on load, so that no iterator or pattern variable of this script can capture
   them (run 1 substituted Global`n -> n inside functions with the pattern variable n_, a no-op that left them symbolic) *)
a2 = Global`pkgGet[me <> "/a2/e7-corner-integrals.m"] /. {Global`i -> iA2, Global`n -> nA2, Global`aa -> aaA2, Global`bb -> bbA2, Global`cc -> ccA2};
geo = Global`pkgGet[me <> "/b/data/b-geom.m"]; sk = geo["skeleton"]; Nj = geo["N"]; cnames = geo["corners"];
labels = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};
G1 = a2["Gamma"]["G1"]; G2 = a2["Gamma"]["G2"]; G3 = a2["Gamma"]["G3"];
modelOf = Association[Table[c["corner"] -> c["model"], {c, a2["corners"]}]];
Print["  models (a2): ", modelOf];

(* ---------- corner geometry: positions on the arm, the ordered corner roots (chain), Weyl group generated by them ---------- *)
armOfCorner = <|"E2&E1" -> "12", "p1" -> "12", "E4&E5" -> "456", "E5&E6" -> "456", "p6" -> "456", "p7" -> "7"|>;
armVars = <|"12" -> 3, "456" -> 4, "7" -> 2|>;
cornerPos = <|"E2&E1" -> {2, 3}, "p1" -> {1, 2, 3}, "E4&E5" -> {3, 4}, "E5&E6" -> {2, 3, 4}, "p6" -> {1, 2, 3, 4}, "p7" -> {1, 2}|>;
cornerRoots = <|"E2&E1" -> {sa[2]}, "p1" -> {sa[1], sa[2]}, "E4&E5" -> {sa[4]}, "E5&E6" -> {sa[5], sa[4]}, "p6" -> {sa[6], sa[5], sa[4]}, "p7" -> {sa[7]}|>;
(* coefficient vector on the corner's own positions (sum 0): c_i - c_{i+1} = <gamma, r_i> *)
cLoc[g_, p_] := Module[{rs = cornerRoots[p], m, d, c}, m = Length[rs] + 1; d = ip[g, #] & /@ rs; c = Table[Total[d[[i ;;]]], {i, m}]; c - Total[c]/m];
(* Weyl group of the corner as words (lists of indices into cornerRoots[p]); w = {i1, i2, ..} acts as s_{i1} s_{i2} .. *)
actWord[w_, g_, p_] := Fold[refl[cornerRoots[p][[#2]], #1] &, g, Reverse[w]];
wordsOf[p_] := wordsOf[p] = Module[{gen = Range[Length[cornerRoots[p]]], probe = LinearSolve[Cm, {1, 3, 7, 19, 41, 89, 173}], seen, frontier, out},
    (* a STRICTLY DOMINANT probe: every positive root pairs positively with it, so its W-stabiliser is trivial (run 2 used {3, 5, .., 19}, which is
       orthogonal to alpha_2, and the orbit search collapsed) *)
    seen = <|actWord[{}, probe, p] -> {}|>; frontier = {{}};
    While[frontier =!= {}, Module[{nf = {}}, Do[Do[Module[{w2 = Append[w, i], im}, im = actWord[w2, probe, p];
           If[! KeyExistsQ[seen, im], seen[im] = w2; AppendTo[nf, w2]]], {i, gen}], {w, frontier}]; frontier = nf]];
    Values[seen]];
transport[g_, p_, perm_] := Module[{c = cLoc[g, p], cn, hits},
   cn = ConstantArray[0, Length[c]]; Do[cn[[perm[[i]]]] = c[[i]], {i, Length[c]}];
   hits = Select[wordsOf[p], cLoc[actWord[#, g, p], p] == cn &];
   If[hits === {}, Throw[{"no Weyl word", p, g, perm}]];
   actWord[First[hits], g, p]];

(* ---------- the charts: bottom labels B and top labels T per corner (labels as a2's indices) ---------- *)
(* A1: bottom (vL, vs) = indices (1, 2), top (v+, v-) = (1, 2).  A2: bottom (v1, v2, v3) = (1, 2, 3); top canonical (t2, t0, t1) [E6, idxTop].
   A3: bottom label index i = 1..4 (v_i); top index k = 0..3 (t_k). *)
idxTop[k_] := {2, 3, 1}[[Mod[k, 3] + 1]];                          (* canonical position of t_k above an A2 corner: (t2, t0, t1) *)
topE5E6 = Table[First[FirstPosition[idxTop /@ {0, 1, 2}, pos]] - 1, {pos, 3}];  (* the t-index at each canonical position (f2, f3, f4) of E5&E6 *)
p6Bottom = Join[{1}, (# + 2) & /@ topE5E6];                           (* f1 = v1; f_{pos+1} = t_j of E5&E6 = v_{j+2} of p6 *)
rhoA3[ii_, nn_] := a2["A3"]["relabelTopExpr"] /. {iA2 -> ii, nA2 -> nn};
$bOpt = <|"A3relabel" -> "true", "p6chart" -> "derived", "A2relabel" -> "true", "A3valueShift" -> 0|>;
p6BottomUsed[] := If[$bOpt["p6chart"] === "derived", p6Bottom, {1, 2, 3, 4}];
p6Top[] := Table[rhoA3[p6BottomUsed[][[pos]], 0], {pos, 4}];          (* the gap-0 passage is the identity on the canonical labels *)
Print["  derived: top chart of E5&E6 t-indices on (f2, f3, f4) = ", topE5E6, ";  bottom chart of p6 (v-indices on f1..f4) = ", p6Bottom,
  ";  top chart of p6 (t-indices on f1..f4) = ", p6Top[]];
chk["the derived charts of p6: bottom (v1, v4, v2, v3) and top (t0, t3, t1, t2) on (f1, f2, f3, f4)", p6Bottom === {1, 4, 2, 3} && p6Top[] === {0, 3, 1, 2}];
piGapA2[n_] := Module[{nn = If[$bOpt["A2relabel"] === "true", n, 0]},
   {idxTop[2 - nn], If[EvenQ[nn], idxTop[-nn], idxTop[1 - nn]], If[EvenQ[nn], idxTop[1 - nn], idxTop[-nn]]}];
permOf[p_, n_] := Switch[modelOf[p],
   "A1", If[OddQ[n], {2, 1}, {1, 2}],
   "A2", piGapA2[n],
   "A3", Table[First[FirstPosition[p6Top[], rhoA3[p6BottomUsed[][[pos]], If[$bOpt["A3relabel"] === "true", n, 0]]]], {pos, 4}]];
(* ---------- passage values from a2's closed forms (divided by the Gamma factor) ---------- *)
valUp[p_, nn_, g_] := Switch[modelOf[p],
   "A1", Expand[(a2["A1"]["passRoot"]/G1) /. {bbA2 -> ip[g, cornerRoots[p][[1]]], nA2 -> nn}],
   "A2", Expand[(If[EvenQ[nn] || $bOpt["A2relabel"] =!= "true", a2["A2"]["passRootEven"], a2["A2"]["passRootOdd"]]/G2) /.
      {aaA2 -> ip[g, cornerRoots[p][[1]]], bbA2 -> ip[g, cornerRoots[p][[2]]], nA2 -> nn}],
   "A3", Module[{c = cLoc[g, p]}, Expand[Sum[c[[pos]] (a2["A3"]["PnExpr"]/G3 /. {iA2 -> p6BottomUsed[][[pos]], nA2 -> If[$bOpt["A3relabel"] === "true", nn, 0]})
         q^(2 (nn - If[$bOpt["A3relabel"] === "true", nn, 0])) If[p6BottomUsed[][[pos]] == 1, q^(2 $bOpt["A3valueShift"]), 1], {pos, 4}]]]];
up[p_, n_, g_] := {valUp[p, n, g], transport[g, p, permOf[p, n]]};
down[p_, n_, gT_] := Module[{cands},
   cands = Select[DeleteDuplicates[actWord[#, gT, p] & /@ wordsOf[p]], up[p, n, #][[2]] === gT &];
   If[Length[cands] =!= 1, Throw[{"downward passage not unique", p, n, gT, cands}]];
   {-up[p, n, First[cands]][[1]], First[cands]}];
(* ---------- starts ---------- *)
armRoot[p_, posA_, posB_, eps_] := Module[{rs = cornerRoots[p], ia, ib},      (* e^{gamma} = x_{posA}/x_{posB} on the corner's own positions *)
   ia = posA; ib = posB; eps If[ia < ib, Total[rs[[ia ;; ib - 1]]], -Total[rs[[ib ;; ia - 1]]]]];
startB[p_, k_, dir_, eps_] := Which[
   p === "C+", {"KCp", eps q^(2 k), eps sa[3]},
   p === "C-", {"KCm", eps q^(2 k), eps sa[3]},
   True, Switch[{modelOf[p], dir},
    {"A1", "out"}, {p, eps q^(2 k) Expand[a2["A1"]["K"]/G1], If[OddQ[k], -1, 1] eps cornerRoots[p][[1]]},
    {"A1", "in"}, {p, eps q^(2 k) Expand[a2["A1"]["Kin"]/G1], eps cornerRoots[p][[1]]},
    {"A2", "out"}, {p, eps q^(2 k) Expand[a2["A2"]["K"]/G2], armRoot[p, idxTop[-k], idxTop[2 - k], eps]},
    {"A2", "in"}, {p, eps q^(2 k) Expand[a2["A2"]["Kin"]/G2], armRoot[p, 1, If[EvenQ[k], 2, 3], eps]},
    {"A3", "out"}, {p, eps q^(2 k) Expand[a2["A3"]["K"]/G3], armRoot[p, First[FirstPosition[p6Top[], Mod[-k, 4]]], First[FirstPosition[p6Top[], Mod[3 - k, 4]]], eps]},
    {"A3", "in"}, {p, eps q^(2 k) Expand[a2["A3"]["Kin"]/G3], armRoot[p, First[FirstPosition[p6BottomUsed[], 1]], First[FirstPosition[p6BottomUsed[], Mod[2 - k, 3] + 2]], eps]}]];
(* ---------- one string ---------- *)
gapFrom[p_, nBelow_, j_] := If[modelOf[p] === "A2", nBelow + Nj[[j]], nBelow + Nj[[j]] + 1];
adjGaps[p_, k_] := If[modelOf[p] === "A2", <|"above" -> k, "below" -> k - 1|>, <|"above" -> k + 1, "below" -> k|>];
runB[lab_, eps_] := Catch[Module[{s = sk[lab], acc = <||>, g, ev = {}, st, u, pass},
    Do[acc[p] = 0, {p, {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "KCp", "KCm"}}];
    pass[p_, n_, d_, tag_] := Module[{r = If[d === 1, up[p, n, g], down[p, n, g]]},
      If[! MemberQ[allR, r[[2]]], Throw[{"not a root", lab, p, n}]];
      AppendTo[ev, {tag, p, n, If[d === 1, "up", "down"], g, r[[1]], r[[2]]}]; acc[p] += r[[1]]; g = r[[2]]];
    st = s["start"]; u = startB[st["corner"], st["k"], st["dir"], eps]; acc[u[[1]]] += u[[2]]; g = u[[3]];
    AppendTo[ev, {"start(" <> st["dir"] <> ")", st["corner"], st["k"], u[[1]], eps, Expand[u[[2]]], g}];
    Do[Module[{e = s["edges"][[i]]},
       Do[pass[c[[2]], gapFrom[c[[2]], c[[4]], c[[1]]], e[[1]], "cross"], {c, e[[2]]}];
       If[i <= Length[s["verts"]], Module[{v = s["verts"][[i]], ga, above, first, second},
          If[v["type"] === "Cturn",
           AppendTo[ev, {"Cturn" <> If[v["side"] === -1, "(cw)", ""], "C", v["k"], "KCp", g, Expand[-ip[g, sa[3]] q^(2 v["k"])], refl[sa[3], g]}];
           acc["KCp"] += -ip[g, sa[3]] q^(2 v["k"]); g = refl[sa[3], g],
           ga = adjGaps[v["corner"], v["k"]];
           above = (v["side"] v["dIn"] === 1);                         (* the obstacle lies above the incoming edge *)
           first = If[above, ga["below"], ga["above"]]; second = If[above, ga["above"], ga["below"]];
           pass[v["corner"], first, v["dIn"], If[v["dIn"] === v["dOut"], "pass", "Uturn"]];
           If[v["dIn"] =!= v["dOut"], pass[v["corner"], second, v["dOut"], "Uturn"]]]]]], {i, Length[s["edges"]]}];
    <|"acc" -> Map[Expand, acc], "events" -> ev, "gEnd" -> g|>]];
rowB[r_] := Expand[Join[r["acc"] /@ {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"}, {r["acc"]["KCp"], r["acc"]["KCm"], -(r["acc"]["KCp"] + r["acc"]["KCm"]), 2 I r["acc"]["KCm"]}]];

section["the sign from the tail, the rows"];
oneB = Association[Table[l -> runB[l, 1], {l, labels}]];
chk["every string processed by implementation B", AllTrue[labels, AssociationQ[oneB[#]] &]];
If[! AllTrue[labels, AssociationQ[oneB[#]] &], Print["  failures: ", Select[oneB, ! AssociationQ[#] &]]];
epsBB = Association[Table[l -> Sign[oneB[l]["gEnd"][[3]]], {l, labels}]];
chk["|alpha_3-coefficient of the final root| = dim(b) for all labels; eps_b = +1 for all eight labels",
  AllTrue[labels, Abs[oneB[#]["gEnd"][[3]]] == dims[#] &] && Values[epsBB] === ConstantArray[1, 8]];
derB = Association[Table[l -> runB[l, epsBB[l]], {l, labels}]];
rowsB = Table[rowB[derB[l]], {l, labels}];
Do[Print["  T[", labels[[b]], "]: ", ts[rowsB[[b]]]], {b, 8}];

section["comparison with implementation A (data/b-book-a.m) and with R(q)^{-1} A^{-1}_pred"];
bA = Global`pkgGet[me <> "/b/data/b-book-a.m"];
chk["implementation B gives the same eps_b as A", Normal[epsBB] === Normal[bA["eps"]]];
chk["implementation B gives the same rows as A (all 8 x 10 entries)", Expand[rowsB - bA["rows"]] === ConstantArray[0, {8, 10}]];
evCmp = Table[Module[{ea = bA["events"][l], eb = derB[l]["events"]},
    {l, Length[ea], Length[eb], Length[ea] == Length[eb] && And @@ MapThread[#1[[2 ;; 3]] === #2[[2 ;; 3]] && #1[[5]] === #2[[5]] && Expand[#1[[6]] - #2[[6]]] === 0 && #1[[7]] === #2[[7]] &, {ea, eb}]}], {l, labels}];
Print["  events per label {label, #A, #B, identical}: ", evCmp];
chk["the event lists of A and B agree event by event (corner, gap or lift, root before, value, root after) for all eight strings", AllTrue[evCmp, #[[4]] &]];
Rdat = Global`pkgGet[proj <> "/work/route2e7/rE7/data/e7-R.m"]; Rq = Rdat["R"] /. Global`qQ -> q;
k2 = Association[Global`pkgGet[proj <> "/work/eki/data/e7lg-k2.m"]];
tgtCols = Table[Join[Table[k2["LP"][[p, k]], {p, 6}], {k2["LW"][[k]], k2["LR"][[k]]}], {k, 8}];
lauB = Table[Expand[(Rq . rowsB[[All, {1, 2, 3, 4, 5, 6, 9, 10}]])[[k, c]] - tgtCols[[k, c]]] === 0, {k, 8}, {c, 8}];
Print["  Laurent identities holding with B's rows: ", Count[Flatten[lauB], True], " of 64"];
chk["implementation B: the 64 Laurent identities R(q) (C | W | R) = (LP^T | LW | LR) hold", And @@ Flatten[lauB]];

section["controls (implementation B)"];
runWithB[o_] := Module[{save = $bOpt, r}, $bOpt = Join[$bOpt, o];
   r = Table[Module[{d = runB[l, epsBB[l]]}, If[AssociationQ[d], rowB[d], ConstantArray[Indeterminate, 10]]], {l, labels}]; $bOpt = save; r];
lauCount[rw_] := Count[Flatten[Table[Expand[(Rq . rw[[All, {1, 2, 3, 4, 5, 6, 9, 10}]])[[k, c]] - tgtCols[[k, c]]] === 0, {k, 8}, {c, 8}]], False];
Do[Module[{rw = runWithB[c[[2]]], nm}, nm = lauCount[rw]; Print["  ", c[[1]], ": ", nm, " of the 64 identities fail"];
   ctrl[c[[1]] <> " breaks the identity", nm > 0]],
  {c, {{"A3 relabelling and sheet map of gap 0 in every gap", <|"A3relabel" -> "gap0"|>},
    {"naive p6 bottom chart (v_i <-> f_i)", <|"p6chart" -> "naive"|>},
    {"A2 relabelling of gap 0 in every gap", <|"A2relabel" -> "gap0"|>},
    {"A3 value P_n[v1] one lift higher", <|"A3valueShift" -> 1|>}}}];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
