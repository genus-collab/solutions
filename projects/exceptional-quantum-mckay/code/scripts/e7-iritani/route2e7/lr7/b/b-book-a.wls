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
(* b-book-a.wls -- agent b (E7 large radius, stage B), 6 Oct 2026.  THE BOOKKEEPING, implementation A, and the GO/NO-GO identity.
   Inputs: data/b-geom.m (the event skeleton of the eight canonical strings at large t: numerical input, stage C certifies it);
   b-lib-a.wl (the rules, by hand from lem:E6Icorner, lem:E6Iplateau and a2's Lemma A3.2); R(q) = work/route2e7/rE7/data/e7-R.m;
   A^{-1}_pred = work/eki/data/e7lg-k2.m (LP, LW, LR, AinvClosed); dims of the labels from scripts/data/e7/e7-group-data.m.
   B1  the passage rules are invertible and map roots to roots (all 126 roots, gaps -6..8, all six arm corners); the A3 relabelling has period 12.
   B2  the sign eps_b DERIVED from the tail normalisation A = +dim(b)/12 (the transported final root's alpha_3-coefficient is +-dim(b)).
   B3  the rows (C_{b,p}, c+_b, c-_b, W_b, R_b) and the event lists.
   B4  GO/NO-GO: R(q) M(h) = A^{-1}_pred(h) in all 64 entries: (i) the 64 Laurent identities sum_b R_kb C_bp = LP_pk, sum_b R_kb W_b = LW_k,
       sum_b R_kb R_b = LR_k; (ii) the 64 entries of R(q) M(h) - A^{-1}_pred(h) as meromorphic functions of h (q = e^{i pi h}, z = 2/h) simplified
       to 0 exactly; (iii) numerical evaluation of the same 64 differences at five complex h (40 digits) as a control of the simplification.
   B5  chart independence: other conventions for the top chart of E5&E6 (with the induced bottom chart of p6) and for the top chart of p6 give the
       same rows (the canonical labels above a corner are a convention).
   B6  controls: each replaces ONE rule by a plausible wrong one and must change the result.
   Writes data/b-book-a.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
me = (Global`pkgVSP <> "/e7lr");
proj = Global`pkgVProj;
Print["b-book-a.wls  ", DateString[], "  ", $Version];
Global`pkgGet[me <> "/b/b-lib-a.wl"];
geo = Global`pkgGet[me <> "/b/data/b-geom.m"]; sk = geo["skeleton"];
Rdat = Global`pkgGet[proj <> "/work/route2e7/rE7/data/e7-R.m"]; Rq = Rdat["R"] /. Global`qQ -> q;
k2 = Association[Global`pkgGet[proj <> "/work/eki/data/e7lg-k2.m"]];
LP = k2["LP"]; LW = k2["LW"]; LR = k2["LR"]; Ainv = k2["AinvClosed"];
labels = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};                 (* the columns of R(q) (R-E7-proof.txt) *)
chk["inputs: R is 8 x 8 with det 16 q^22; LP is 6 x 8; LW, LR have 8 entries; A^{-1}_pred is 8 x 8; ptNames of e7lg-k2.m = the point columns",
  Dimensions[Rq] == {8, 8} && Expand[Det[Rq] - 16 q^22] === 0 && Dimensions[LP] == {6, 8} && Length[LW] == 8 && Length[LR] == 8 && Dimensions[Ainv] == {8, 8} &&
   If[KeyExistsQ[k2, "ptNames"], k2["ptNames"] === pointCols, True]];
Print["  e7lg-k2 keys: ", Keys[k2], If[KeyExistsQ[k2, "ptNames"], "  ptNames " <> ts[k2["ptNames"]], ""]];

(* ======================================================= B1 ======================================================= *)
section["B1  the passage rules: inverses, roots to roots, periodicity"];
Module[{ok = True, bad = {}},
  Do[Do[Do[Module[{up = passUp[p, n, g], dn},
       dn = Catch[passDown[p, n, up[[2]]]];
       If[! ListQ[dn] || dn[[2]] =!= g || Expand[dn[[1]] + up[[1]]] =!= 0 || ! MemberQ[allRoots, up[[2]]], ok = False; AppendTo[bad, {p, n, g}]]],
      {g, allRoots}], {n, -6, 8}], {p, pointCols}];
  chk["passDown inverts passUp (root and value) and passUp maps roots to roots: all 126 roots, gaps -6..8, the six arm corners", ok];
  If[! ok, Print["  first failures: ", Take[bad, UpTo[5]]]]];
chk["the A3 relabelling and sheet map have period 12 in n (and not 6 or 4); A2 period 6; gap-0 passages are the identity on the canonical labels",
  AllTrue[Range[-12, 12], permIndex[cornerData[]["p6"], # + 12] === permIndex[cornerData[]["p6"], #] &] &&
   permIndex[cornerData[]["p6"], 6] =!= permIndex[cornerData[]["p6"], 0] && permIndex[cornerData[]["p6"], 4] =!= permIndex[cornerData[]["p6"], 0] &&
   AllTrue[Range[-6, 6], permIndex[cornerData[]["p1"], # + 6] === permIndex[cornerData[]["p1"], #] &] &&
   AllTrue[pointCols, permIndex[cornerData[][#], 0] === Range[Length[cornerData[][#]["idx"]]] &]];
chk["the passage values sum to 0 over the sheets of a corner in every gap (sum of the forms = d ell; lem:E6Icorner (d), a2 Lemma A3.2 (d))",
  AllTrue[Flatten[Table[{p, n}, {p, pointCols}, {n, -6, 8}], 1], Function[pn, Expand[Total[Table[Pn[cornerData[][pn[[1]]]["model"], pn[[2]], x], {x, cornerData[][pn[[1]]]["B"]}]]] === 0]]];
(* run 1 of this script had nested pure functions here (#[[1]] inside an inner #-function referred to the inner argument): a bug of the check, fixed *)
(* the passage of a root at p6 in a2's convention (v_i <-> f_i) reproduces a2's closed form passRootMod3 *)
a2dat = Global`pkgGet[me <> "/a2/e7-corner-integrals.m"];
Module[{pm = a2dat["A3"]["passRootMod3"], G3 = a2dat["Gamma"]["G3"], ok = True},
  Do[Module[{c = cvec[g, "456"], val, ref},
     val = Sum[c[[i]] Pn["A3", n, "v" <> ToString[i]], {i, 4}];
     ref = Expand[(pm[[Mod[n, 3] + 1]]/G3) /. {Global`aa -> pr[g, al[6]], Global`bb -> pr[g, al[5]], Global`cc -> pr[g, al[4]], Global`n -> n}];
     If[Expand[val - ref] =!= 0, ok = False]], {g, allRoots}, {n, 0, 11}];
  chk["with a2's labelling v_i <-> f_i the A3 passage values of all 126 roots in the gaps 0..11 equal a2's closed form passRootMod3 (transcription check)", ok]];

(* ======================================================= B2 ======================================================= *)
section["B2  the sign eps_b from the tail normalisation A = +dim(b)/12"];
one = Association[Table[l -> runString[sk[l], 1], {l, labels}]];
chk["every string was processed (no 'not a root', no failed inverse)", AllTrue[labels, AssociationQ[one[#]] &]];
If[! AllTrue[labels, AssociationQ[one[#]] &], Print["  failures: ", Select[one, ! AssociationQ[#] &]]];
c3 = Association[Table[l -> one[l]["gEnd"][[3]], {l, labels}]];
epsB = Association[Table[l -> Sign[c3[l]], {l, labels}]];
Do[Print["  T[", l, "]: final root (eps = +1) ", one[l]["gEnd"], ", alpha_3-coefficient ", c3[l], ", dim(b) = ", dimOf[l], "  ->  eps_b = ", epsB[l]], {l, labels}];
chk["|alpha_3-coefficient| of the transported final root = dim(b) for all eight labels (a check of the transport: dim(b) is not an input of the rules)",
  AllTrue[labels, Abs[c3[#]] == dimOf[#] &]];
Print["  eps_b: ", epsB];

(* ======================================================= B3 ======================================================= *)
section["B3  the rows and the event lists (eps derived)"];
der = Association[Table[l -> runString[sk[l], epsB[l]], {l, labels}]];
rows = Table[rowOf[der[l]], {l, labels}];
colNames = Join[pointCols, {"c+", "c-", "W", "R"}];
Do[Print["  T[", labels[[b]], "]: ", StringRiffle[Table[colNames[[c]] <> " " <> ts[rows[[b, c]]], {c, 10}], " | "]], {b, 8}];
section["event lists (tag, corner, gap or lift, direction or unit, root before (eps included), value, root after)"];
Do[Print["  --- T[", l, "]  (", Length[der[l]["events"]], " events)"]; Do[Print["     ", ts[e]], {e, der[l]["events"]}], {l, labels}];
nEv = Total[Length[der[#]["events"]] & /@ labels];
Print["  total events: ", nEv];

(* ======================================================= B4 ======================================================= *)
section["B4  GO/NO-GO: R(q) M(h) = A^{-1}_pred(h)"];
(* (o) the target rows R^{-1} A^{-1}_pred (for the comparison only; not an input) *)
tgtCols = Table[Join[Table[LP[[p, k]], {p, 6}], {LW[[k]], LR[[k]]}], {k, 8}];
target = Map[Factor[Together[#]] &, Inverse[Rq] . tgtCols, {2}];
derived = rows[[All, {1, 2, 3, 4, 5, 6, 9, 10}]];
Print["  target rows R(q)^{-1} A^{-1}_pred (columns E2&E1, p1, E4&E5, E5&E6, p6, p7, W, R):"];
Do[Print["    ", StringPadRight[labels[[b]], 3], ": ", StringRiffle[ts /@ (Expand /@ target[[b]]), " | "]], {b, 8}];
cmpTab = Table[Simplify[derived[[b, c]] - target[[b, c]]] === 0, {b, 8}, {c, 8}];
Do[Print["  T[", labels[[b]], "]: ", StringRiffle[Table[{"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "W", "R"}[[c]] <> If[cmpTab[[b, c]], " ok", " MISMATCH (" <> ts[derived[[b, c]]] <> " vs " <> ts[Expand[target[[b, c]]]] <> ")"], {c, 8}], "; "]], {b, 8}];
chk["the derived rows equal R(q)^{-1} A^{-1}_pred in all 64 entries (the bookkeeping reproduces the prediction label by label)", And @@ Flatten[cmpTab]];
(* (i) the 64 Laurent identities *)
lhs = Rq . derived;
lauOK = Table[Expand[lhs[[k, c]] - tgtCols[[k, c]]] === 0, {k, 8}, {c, 8}];
nLau = Count[Flatten[lauOK], True];
Print["  Laurent identities sum_b R_kb (C, W, R)_b = (LP, LW, LR)_k that hold: ", nLau, " of 64"];
chk["(i) the 64 Laurent identities in Z[i][q^+-1] hold", nLau == 64];
(* (ii) the 64 meromorphic entries *)
Clear[hh];
Gp = {Gamma[hh] Gamma[-2 hh]/Gamma[-hh], Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh], Gamma[hh] Gamma[-2 hh]/Gamma[-hh], Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh],
   Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh], Gamma[hh] Gamma[-2 hh]/Gamma[-hh]};
Mfull[rw_] := Table[Join[Table[rw[[b, p]] Gp[[p]]/zz, {p, 6}], {(2 rw[[b, 9]] HarmonicNumber[-1 - hh] + Pi rw[[b, 10]])/zz, rw[[b, 9]]}], {b, 8}];
subsH = {q -> Exp[I Pi hh], zz -> 2/hh};
AinvH = Ainv /. {Global`q -> q, Global`zz -> zz, Global`hh -> hh} /. subsH;
chk["A^{-1}_pred (AinvClosed) has the column structure LP_pk G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k (re-read from its closed form)",
  And @@ Flatten[Table[Simplify[(AinvH[[k, c]] - Join[Table[LP[[p, k]] Gp[[p]]/zz, {p, 6}], {(2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz, LW[[k]]}][[c]]) /. subsH] === 0, {k, 8}, {c, 8}]]];
difH = (Rq /. subsH) . (Mfull[rows] /. subsH) - AinvH;
merOK = Table[Simplify[Expand[difH[[k, c]]]] === 0, {k, 8}, {c, 8}];
nMer = Count[Flatten[merOK], True];
Print["  meromorphic entries of R(q) M(h) - A^{-1}_pred(h) simplified to 0: ", nMer, " of 64"];
chk["(ii) R(q) M(h) = A^{-1}_pred(h) as meromorphic functions of h in all 64 entries (exact simplification)", nMer == 64];
(* (iii) numerical control of the simplification *)
hList = {-1/50 - I, -3/10 + I/5, -37/100 + 81 I/100, -123/100 - 2 I/5, -271/100 + 13 I/10};
(* entrywise symmetric relative deviation |a - b|/(|a| + |b|) (0 when both vanish), maximised over the 64 entries; run 1 normalised by the largest
   entry, which hides the small entries when |q| is far from 1 (the control of run 1 was not detected for that reason) *)
relDev[a_, b_] := If[a == 0 && b == 0, 0, Abs[a - b]/(Abs[a] + Abs[b])];
numDev[rw_] := Table[Module[{lhsN, rhsN}, lhsN = N[((Rq /. subsH) . (Mfull[rw] /. subsH)) /. hh -> h0, 40]; rhsN = N[AinvH /. hh -> h0, 40];
     Max[MapThread[relDev, {Flatten[lhsN], Flatten[rhsN]}]]], {h0, hList}];
devGood = numDev[rows];
Print["  max over the 64 entries of |a - b|/(|a| + |b|), a = (R M)_kc, b = (A^{-1}_pred)_kc, at h = ", hList, ": ", e2 /@ devGood];
chk["(iii) numerically, at five complex h with Re h < 0 (40 digits): R(q) M(h) = A^{-1}_pred(h) to relative 1e-30", Max[devGood] < 10^-30];
rowsBad = rows; rowsBad[[3]] = rows[[4]]; rowsBad[[4]] = rows[[3]];
ctrl["(iii) the numerical test is not vacuous: with the rows of T_2 and T_2' exchanged the deviation exceeds 1e-3 at every h", Min[numDev[rowsBad]] > 10^-3];

(* ======================================================= B5 ======================================================= *)
section["B5  chart independence (the canonical labels above a corner are a convention)"];
runWith[o_Association] := Module[{save = $bkOpts, r}, $bkOpts = Join[$bkOpts, o];
   r = Table[Module[{d = runString[sk[l], epsB[l]]}, If[AssociationQ[d], rowOf[d], Table[Indeterminate, 10]]], {l, labels}]; $bkOpts = save; r];
chk["the top chart of E5&E6 taken as (t0, t1, t2) on (f2, f3, f4), with the induced bottom chart (v1, v2, v3, v4) of p6, gives the same rows",
  runWith[<|"E5E6top" -> "alt"|>] === rows];
chk["the top chart of p6 taken as (t0, t1, t2, t3) on (f1, f2, f3, f4) gives the same rows", runWith[<|"p6top" -> "alt"|>] === rows];

(* ======================================================= B6 ======================================================= *)
section["B6  controls (each changes ONE rule; eps as derived)"];
nMis[rw_] := Count[Flatten[Table[Simplify[rw[[b, {1, 2, 3, 4, 5, 6, 9, 10}]][[c]] - target[[b, c]]] === 0, {b, 8}, {c, 8}]], False];
ctrlList = {
   {"A1 passages without the (-1)^n relabelling", <|"A1relabel" -> False|>},
   {"A2 passages with the gap-0 relabelling in every gap", <|"A2mode" -> "gap0"|>},
   {"A3 passages with the gap-0 relabelling and sheet map in every gap", <|"A3mode" -> "gap0"|>},
   {"p6 bottom labels identified naively (v_i <-> f_i) instead of through the top chart of E5&E6", <|"p6bottom" -> "naive"|>},
   {"every passage one lift higher (q^{2n} -> q^{2n+2})", <|"liftShift" -> 1|>},
   {"C-turns one lift higher", <|"cturnShift" -> 1|>},
   {"arm U-turns and passes with the two gaps exchanged", <|"uturnSwap" -> True|>},
   {"no frame transport (root frozen at its start value)", <|"transport" -> False|>},
   {"start frames without the lift relabelling", <|"startRelabel" -> False|>}};
(* run 1 had the control "the clockwise C-turn with the opposite sign": NOT detected, because the only clockwise C-turn carries a root orthogonal to
   alpha_3 (value 0, no transport).  That is a statement about the strings, now checked positively: *)
cwTurns = Flatten[Table[Function[ev, Prepend[ev, l]] /@ Select[der[l]["events"], StringStartsQ[#[[1]], "Cturn(cw)"] &], {l, labels}], 1];
Print["  clockwise C-turns: ", cwTurns];
chk["the only clockwise C-turn (T_1' at 4:4, side -1) carries a root orthogonal to alpha_3: its value is 0 and it transports nothing, so the orientation of a C-turn never enters M",
  Length[cwTurns] == 1 && cwTurns[[1, 1]] === "1'" && pr[cwTurns[[1, 6]], al[3]] == 0 && cwTurns[[1, 7]] === 0 && runWith[<|"cturnCWsign" -> -1|>] === rows];
ctrlRes = {};
Do[Module[{rw = runWith[c[[2]]], nm}, nm = nMis[rw]; AppendTo[ctrlRes, {c[[1]], nm}];
   Print["  ", c[[1]], ": ", nm, " of 64 entries differ from the target"];
   ctrl[c[[1]] <> " produces mismatches", nm > 0]], {c, ctrlList}];
Module[{rw = rows}, rw[[2]] = -rows[[2]];
  ctrl["the sign eps_1' = -1 (T_1' with tail coefficient -1/12) produces mismatches", nMis[rw] > 0]];

Global`pkgPut[<|"note" -> "agent b, b-book-a.wls (implementation A): the E7 bookkeeping on the large-t skeleton of b-geom.wls. Rows = labels in R(q)'s column order; columns E2&E1, p1, E4&E5, E5&E6, p6, p7 (units G_p kappa_p^h), c+, c- (units kappa_C^h K_C+-), W = -(c+ + c-), R = 2 i c-. M_{b,p} = C_{b,p} G_p/z, M_{b,1C} = (2 W_b H_{-1-h} + pi R_b)/z, M_{b,omega} = W_b.",
   "labels" -> labels, "columns" -> colNames, "rows" -> rows, "eps" -> epsB, "finalRoots" -> Association[Table[l -> der[l]["gEnd"], {l, labels}]],
   "events" -> Association[Table[l -> der[l]["events"], {l, labels}]], "target" -> target, "laurentOK" -> lauOK, "meromorphicOK" -> merOK,
   "numDev" -> devGood, "controls" -> ctrlRes, "identityEntriesEqual" -> nMer, "identityTotal" -> 64|>, me <> "/b/data/b-book-a.m"];
Print["  wrote data/b-book-a.m"];
section["SUMMARY"];
Print["  identity entries equal: ", nMer, " of 64 (meromorphic), ", nLau, " of 64 (Laurent)"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
