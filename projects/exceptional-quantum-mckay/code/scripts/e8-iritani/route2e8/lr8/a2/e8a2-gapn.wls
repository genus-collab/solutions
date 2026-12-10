(* ---- TypeECRC scripts package, folder e8-iritani (the Iritani form of the CRC for E8, G = 2I: U_K = M_K, symplecticity).
   This block was inserted by the packer (tools/pack-e8i.pl); the script below it is the original one with the path rewrites listed in
   e8-iritani/PACKAGE.txt (tools/unpack-e8i.pl rebuilds the original byte for byte).  The package is located from this script's own path
   (the first element of $ScriptCommandLine, under "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders
   below scripts/e8-iritani.  <rel> = a path relative to the work/ folder of the original runs (project files outside work/: project/<path>;
   files of the session scratchpad never copied into work/: scratchpad/<path>).
     pkgIRoot = scripts/e8-iritani        the packaged scripts and libraries, at <rel>
     pkgSP    = scripts/e8-iritani/data   verbatim: the inputs, the original outputs and a copy of every packaged script and library, at <rel>
     pkgData  = scripts/data              the shared data (e8/, e6/), not copied
     pkgOut   = scripts/out/e8-iritani    everything the scripts write, at <rel>
     pkgProjIn = the project folder (the environment variable PKG_PROJECT if set, else the folder above scripts/): read in place, never
               written: the E8 root inputs (DictFileRed.bin, SolFileE8Red.bin, roots/), the cluster copy-backs cited in place, the E6/E7 files
               read across trees, and (fallback) any other file of the E8 work/ folders (cited/fallback-*.sha256)
   The project folder and the session scratchpad of the original runs are two VIRTUAL folders that are never created, pkgVProj =
   pkgIRoot/@project and pkgVSP = pkgIRoot/@scratchpad; Global`TCProj = pkgVProj (or pkgVProj/work/<tree> for a script that ran inside an
   unpacked bundle) and Global`TCWork = TCProj/work replace the location block of the archived sources.  The script sees ITSELF at its
   original place: First[$ScriptCommandLine] is rebound to the virtual path of the script (pkgVProj/work/<rel>), and the arguments
   @project, @scratchpad (at the start of an argument or after "key=") are expanded to pkgVProj, pkgVSP; @classes to the run-time unpack
   of the class tarball, pkgOut/unpack/e8-thim-classes (tool entry e8i-unpack-classes).
   Every file operation of the scripts and libraries goes through a wrapper (pkgGet, pkgImport, pkgPut, pkgPutAppend, pkgExport,
   pkgDumpSave, pkgCreateDirectory, pkgFileHash, pkgFileExistsQ, pkgDirectoryQ, pkgFileByteCount, pkgFileNames, pkgReadString, pkgReadList,
   pkgOpenRead, pkgOpenWrite, pkgOpenAppend, pkgBinaryReadList, pkgReadByteArray, pkgDeleteFile, pkgRenameFile, pkgCopyFile,
   pkgDeleteDirectory, pkgFileDate, pkgParentDirectory) that maps a path under pkgVProj/scripts/data to pkgData, and a path under pkgVProj, pkgVSP (the
   scratchpad map M of tools/maps-e8i.tsv), pkgIRoot, pkgSP or pkgOut to its <rel>; a name alias A of maps-e8i.tsv then renames <rel>
   (the O2 layout, the classes-back folders, the bundles' copies of scripts/data -> pkgData).  Then
     WRITE  -> pkgOut/<rel>, printed once as "[pkg] write -> ..."; no shipped file and no project file is ever written.  Any other path is
            written only below pkgOut or below the temporary folder outside the scripts tree; else it is REFUSED and redirected below
            pkgOut/outside (absolute) or pkgOut/relative (a relative path); deletions and renames there are refused (printed).
     DELETE / RENAME of a shipped or project file only hides it from this run (copy-on-write); in pkgOut the file itself is changed.
     READ   (Get of a data file, Import, FileHash, FileByteCount, FileExistsQ, ReadString, ReadList, OpenRead, BinaryReadList, ...), the first
            that applies: a file this run deleted -> absent;  a file this run wrote -> pkgOut/<rel>;  <rel> in pkgVerbatim (the V rows), or
            any file for a script flagged allverb, or -- for a script flagged verblogs -- a final log of a run-list entry or another .log,
            .txt or .sha256 file that is NOT a declared output of an entry (tools/outputs-e8i.tsv) -> the shipped original;  the final log of a
            run-list entry (tools/origlogs.txt) -> the regenerated log (scripts/logs/<tag>.log, or out/e8-iritani/<rel> for an out:<rel>
            line) if it exists, never this run's own (environment variable PKG_TAG);  a file an earlier run wrote -> pkgOut/<rel>;  the
            shipped copy pkgSP/<rel> or pkgIRoot/logs-original/<rel>;  a read alias R (a byte copy omitted by the archive -> its original);
            an in-place read I or the in-place fallback W -> pkgProjIn/<path> (printed once as "[pkg] read in place <- ...").  A declared
            output or a final log read from its shipped original by this last rule prints "[pkg] read shipped original <- <rel>" (or, for an
            output of this run itself, "[pkg] shipped original of an output of this run <- <rel>").  Nothing found: "[pkg] MISSING <rel>"
            is printed once and the (absent) shipped path is used.
     LOAD   (Get of a .wl or .wls) -> the packaged copy pkgIRoot/<rel> if there is one, else as READ ("[pkg] load (not rewritten) <- ...").
     pkgFileNames lists the files of pkgOut/<rel>, pkgSP/<rel>, logs-original/<rel>, the read aliases and the in-place folder together.
     pkgFileDate of a shipped or in-place file returns the ORIGINAL modification time (tools/mtimes-e8i.tsv) when it is recorded.
   pkgVerbatim (set below by the packer) = the <rel> and folder prefixes read from the shipped copies even when a regenerated copy exists.
   Global`pkgMapStored[s] maps a machine path stored in an original data file (the project folder or the session scratchpad, any slash
   form) to its virtual path (used only by the documented pairs of tools/pairs/).  ---- *)
Global`pkgDepth = 3;
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt"};
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> False, "allverb" -> False|>;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgProjIn = Module[{pkE = Environment["PKG_PROJECT"]}, StringReplace[If[StringQ[pkE] && StringLength[StringTrim[pkE]] > 0, StringTrim[pkE], Global`pkgProj], {"\\" -> "/", RegularExpression["/+$"] -> ""}]];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e8-iritani";
Global`pkgVProj = Global`pkgIRoot <> "/@project";
Global`pkgVSP = Global`pkgIRoot <> "/@scratchpad";
Global`TCProj = If[pkgE8`flags["tree"] === "", Global`pkgVProj, Global`pkgVProj <> "/work/" <> pkgE8`flags["tree"]]; Global`TCWork = Global`TCProj <> "/work";
(* private copies: the scripts may reassign the Global` names (e8lg-rays.wls sets pkgData), the wrappers use these *)
pkgE8`iroot = Global`pkgIRoot; pkgE8`root = Global`pkgRoot; pkgE8`pdata = Global`pkgData; pkgE8`sp = Global`pkgSP; pkgE8`projIn = Global`pkgProjIn;
pkgE8`out = Global`pkgOut; pkgE8`lo = Global`pkgIRoot <> "/logs-original"; pkgE8`vproj = Global`pkgVProj; pkgE8`vsp = Global`pkgVSP;
pkgE8`verb = Global`pkgVerbatim; pkgE8`wrote = <||>; pkgE8`deleted = <||>; pkgE8`deldirs = {}; pkgE8`noted = <||>;
pkgE8`win = StringStartsQ[$OperatingSystem, "Windows"]; pkgE8`tmpd = StringReplace[$TemporaryDirectory, "\\" -> "/"];
If[! DirectoryQ[pkgE8`sp] || ! FileExistsQ[pkgE8`pdata <> "/e8/e8-group-data.m"] || ! FileExistsQ[pkgE8`iroot <> "/tools/maps-e8i.tsv"],
  Print["FAIL  [pkg] package data not found (", pkgE8`sp, ", ", pkgE8`pdata, "/e8/e8-group-data.m, tools/maps-e8i.tsv)"]; Exit[2]];
If[! DirectoryQ[pkgE8`out], Quiet[CreateDirectory[pkgE8`out, CreateIntermediateDirectories -> True]]];
(* the path tables (tools/maps-e8i.tsv) *)
pkgE8`maps = Module[{pkL = Select[StringSplit[StringReplace[Import[pkgE8`iroot <> "/tools/maps-e8i.tsv", "Text"], "\r" -> ""], "\n"], StringLength[#] > 0 && ! StringStartsQ[#, "#"] &]},
   GroupBy[Map[StringSplit[#, "\t", All] &, pkL], First -> (Rest[#] &)]];
pkgE8`origP = StringReplace[First[Lookup[pkgE8`maps, "ORIGP", {{""}}]][[1]], "\\" -> "/"]; pkgE8`origSP = StringReplace[First[Lookup[pkgE8`maps, "ORIGSP", {{""}}]][[1]], "\\" -> "/"];
Global`pkgOrigP = pkgE8`origP;   (* the project folder of the original runs, as data (pair vbind-projdir) *)
pkgE8`spmap = SortBy[Map[{#[[1]], #[[2]]} &, Lookup[pkgE8`maps, "M", {}]], -StringLength[#[[1]]] &];
pkgE8`alias = SortBy[Map[{#[[1]], #[[2]]} &, Lookup[pkgE8`maps, "A", {}]], -StringLength[#[[1]]] &];
pkgE8`ralias = Association[Map[#[[1]] -> #[[2]] &, Lookup[pkgE8`maps, "R", {}]]];
pkgE8`inplace = SortBy[Map[{#[[1]], #[[2]]} &, Lookup[pkgE8`maps, "I", {}]], -StringLength[#[[1]]] &];
pkgE8`fallback = Map[#[[1]] &, Lookup[pkgE8`maps, "W", {}]];
pkgE8`canon[pkP_String] := Module[{pkS = StringReplace[pkP, "\\" -> "/"], pkLead = "", pkAcc = {}},
   Which[StringStartsQ[pkS, "//"], pkLead = "//"; pkS = StringDrop[pkS, 2], StringStartsQ[pkS, "/"], pkLead = "/"; pkS = StringDrop[pkS, 1]];
   Do[Which[pkQ === ".", Null, pkQ === ".." && pkAcc =!= {} && Last[pkAcc] =!= "..", pkAcc = Most[pkAcc], True, AppendTo[pkAcc, pkQ]],
    {pkQ, StringSplit[pkS, "/"]}];
   pkLead <> StringJoin[Riffle[pkAcc, "/"]]];
pkgE8`under[pkG_String, pkR_String] := StringStartsQ[pkG <> "/", pkR <> "/", IgnoreCase -> pkgE8`win];
pkgE8`rest[pkG_String, pkR_String] := If[StringLength[pkG] <= StringLength[pkR] + 1, "", StringDrop[pkG, StringLength[pkR] + 1]];
pkgE8`pre[pkX_String, pkP_String] := StringStartsQ[pkX, pkP] || (StringEndsQ[pkP, "/"] && pkX === StringDrop[pkP, -1]);
pkgE8`sprel[pkX_String] := Module[{pkM = SelectFirst[pkgE8`spmap, pkgE8`pre[pkX, #[[1]]] &]},
   If[MissingQ[pkM], "scratchpad/" <> pkX, StringTrim[pkM[[2]] <> StringDrop[pkX, Min[StringLength[pkX], StringLength[pkM[[1]]]]], "/" ~~ EndOfString]]];
(* a name alias A: <rel> -> <rel> or pdata:<path> *)
pkgE8`aliased[pkR_String] := Module[{pkM = SelectFirst[pkgE8`alias, pkgE8`pre[pkR, #[[1]]] &], pkT},
   If[MissingQ[pkM], {"w", pkR},
    pkT = StringTrim[pkM[[2]] <> StringDrop[pkR, Min[StringLength[pkR], StringLength[pkM[[1]]]]], "/" ~~ EndOfString];
    If[StringStartsQ[pkT, "pdata:"], {"pdata", StringDrop[pkT, 6]}, {"w", pkT}]]];
(* the class of a path: {"pdata", path below scripts/data} | {"w", <rel>} | {"none", path} *)
pkgE8`cls[pkF_String] := Module[{pkG = pkgE8`canon[pkF]},
   Which[
    pkgE8`under[pkG, pkgE8`vproj <> "/scripts/data"], {"pdata", pkgE8`rest[pkG, pkgE8`vproj <> "/scripts/data"]},
    pkgE8`under[pkG, pkgE8`vproj <> "/work"], pkgE8`aliased[pkgE8`rest[pkG, pkgE8`vproj <> "/work"]],
    pkgE8`under[pkG, pkgE8`vproj], pkgE8`aliased["project/" <> pkgE8`rest[pkG, pkgE8`vproj]],
    pkgE8`under[pkG, pkgE8`vsp], pkgE8`aliased[pkgE8`sprel[pkgE8`rest[pkG, pkgE8`vsp]]],
    pkgE8`under[pkG, pkgE8`out], pkgE8`aliased[pkgE8`rest[pkG, pkgE8`out]],
    pkgE8`under[pkG, pkgE8`sp], pkgE8`aliased[pkgE8`rest[pkG, pkgE8`sp]],
    pkgE8`under[pkG, pkgE8`lo] || pkgE8`under[pkG, pkgE8`iroot <> "/tools"], {"none", pkF},
    pkgE8`under[pkG, pkgE8`iroot], pkgE8`aliased[pkgE8`rest[pkG, pkgE8`iroot]],
    pkgE8`under[pkG, pkgE8`pdata], {"pdata", pkgE8`rest[pkG, pkgE8`pdata]},
    True, {"none", pkF}]];
pkgE8`cls[pkF_] := {"none", pkF};
pkgE8`shipP[pkR_String] := pkgE8`sp <> "/" <> pkR; pkgE8`outP[pkR_String] := pkgE8`out <> "/" <> pkR;
pkgE8`codeP[pkR_String] := pkgE8`iroot <> "/" <> pkR; pkgE8`logP[pkR_String] := pkgE8`lo <> "/" <> pkR;
pkgE8`codeOK[pkR_String] := MemberQ[pkgE8`topdirs, First[Append[StringSplit[pkR, "/"], ""]]];   (* a code-tree path whose top folder is real (else it is a virtual path, see pkgE8`virt) *)
pkgE8`note[pkM_String, pkP_String] := (If[! KeyExistsQ[pkgE8`noted, pkM <> pkP], pkgE8`noted[pkM <> pkP] = True; Print["[pkg] ", pkM, pkP]]; pkP);
(* the declared outputs of the run-list entries (tools/outputs-e8i.tsv: tag, output rel, original): rel -> {tags} *)
pkgE8`outmap := pkgE8`outmap = Module[{pkF = pkgE8`iroot <> "/tools/outputs-e8i.tsv", pkL},
   If[! FileExistsQ[pkF], <||>,
    pkL = Select[Rest[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"]], StringLength[StringTrim[#]] > 0 &];
    GroupBy[Select[Map[StringSplit[#, "\t"] &, pkL], Length[#] >= 2 &], (#[[2]] &) -> (#[[1]] &)]]];
pkgE8`outQ[pkR_String] := KeyExistsQ[pkgE8`outmap, pkR];
(* the final logs of the run-list entries (tools/origlogs.txt: tag, log rel, optional out:<rel>): rel -> {tag, rel, ...} *)
pkgE8`logmap := pkgE8`logmap = Module[{pkF = pkgE8`iroot <> "/tools/origlogs.txt", pkL},
   If[! FileExistsQ[pkF], <||>,
    pkL = Select[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"], StringLength[StringTrim[#]] > 0 && ! StringStartsQ[StringTrim[#], "#"] &];
    Association[Map[With[{pkW = StringSplit[StringTrim[#]]}, If[Length[pkW] >= 2, pkW[[2]] -> pkW, Nothing]] &, pkL]]]];
pkgE8`flogQ[pkR_String] := KeyExistsQ[pkgE8`logmap, pkR];
(* the tag of this run (the environment variable PKG_TAG, set by tools/run-par-e8i.pl; "" for a run made by hand) *)
pkgE8`tag = Module[{pkE = Environment["PKG_TAG"]}, If[StringQ[pkE], StringTrim[pkE], ""]];
(* the read rule of decision R1 (E7's D4) and R1': the global V rows and allverb read the shipped originals; a script flagged verblogs reads the
   ORIGINAL of every final log of a run-list entry and of every other .log, .txt and .sha256 file (records: READMEs, REPORTs, SHA256SUMS,
   copies) -- but never of a declared output of a run-list entry (outputs-e8i.tsv), which it reads from out/ once regenerated *)
pkgE8`verbQ[pkR_String] := TrueQ[pkgE8`flags["allverb"]] || AnyTrue[pkgE8`verb, (pkR === # || StringStartsQ[pkR, If[StringEndsQ[#, "/"], #, # <> "/"]]) &] ||
   (TrueQ[pkgE8`flags["verblogs"]] && ! pkgE8`outQ[pkR] && (pkgE8`flogQ[pkR] || StringEndsQ[pkR, {".log", ".txt", ".sha256"}]));
pkgE8`delQ[pkR_String] := KeyExistsQ[pkgE8`deleted, pkR] || AnyTrue[pkgE8`deldirs, StringStartsQ[pkR, # <> "/"] &];
(* the regenerated final log of an entry: scripts/logs/<tag>.log, or out/e8-iritani/<rel> for an origlogs line with out:<rel> (the s212
   driver, the verdict-recheck entries); never the log of this run itself (PKG_TAG) *)
pkgE8`regen[pkR_String] := Module[{pkT = Lookup[pkgE8`logmap, pkR, None], pkP},
   If[pkT === None || pkT[[1]] === pkgE8`tag, None,
    pkP = If[Length[pkT] >= 3 && StringStartsQ[pkT[[3]], "out:"], pkgE8`out <> "/" <> StringDrop[pkT[[3]], 4], pkgE8`root <> "/logs/" <> pkT[[1]] <> ".log"];
    If[FileExistsQ[pkP], pkP, None]]];
(* in place (read only): I rows, then the fallback W -> <project>/work/<rel> *)
pkgE8`inplaceP[pkR_String] := Module[{pkM = SelectFirst[pkgE8`inplace, pkgE8`pre[pkR, #[[1]]] &]},
   Which[! MissingQ[pkM], pkgE8`projIn <> "/" <> pkM[[2]] <> StringDrop[pkR, Min[StringLength[pkR], StringLength[pkM[[1]]]]],
    StringStartsQ[pkR, "project/"], None,
    AnyTrue[pkgE8`fallback, pkgE8`pre[pkR, #] &], pkgE8`projIn <> "/work/" <> pkR,
    True, None]];
(* the shipped original of <rel>: data/, logs-original/, a read alias (its original), in place; None if there is none *)
pkgE8`shipFind[pkR_String] := Module[{pkA, pkI},
   Which[
    FileExistsQ[pkgE8`shipP[pkR]] || DirectoryQ[pkgE8`shipP[pkR]], pkgE8`shipP[pkR],
    FileExistsQ[pkgE8`logP[pkR]], pkgE8`logP[pkR],
    KeyExistsQ[pkgE8`ralias, pkR] && (pkA = pkgE8`shipFind[pkgE8`ralias[pkR]]) =!= None, pkA,
    (pkI = pkgE8`inplaceP[pkR]) =!= None && (FileExistsQ[pkI] || DirectoryQ[pkI]), pkgE8`note["read in place <- ", pkI],
    True, None]];
pkgE8`rdw[pkR_String] := Module[{pkP},
   Which[
    KeyExistsQ[pkgE8`wrote, pkR], pkgE8`outP[pkR],
    pkgE8`delQ[pkR], pkgE8`outP[pkR],
    pkgE8`verbQ[pkR] && (pkP = pkgE8`shipFind[pkR]) =!= None, pkP,
    (pkP = pkgE8`regen[pkR]) =!= None, pkgE8`note["read <- ", pkP],
    FileExistsQ[pkgE8`outP[pkR]], pkgE8`note["read <- ", pkgE8`outP[pkR]],
    (pkP = pkgE8`shipFind[pkR]) =!= None,
     (* a declared output or a final log of an entry read from its SHIPPED ORIGINAL (not a V row, not a verblogs read): printed, so that a
        regeneration shows every consumer that computed from an original instead of the regenerated file (review MAJOR-2); for an output of
        this run itself (PKG_TAG) the line says so (e.g. the stale-output tests of the O2 scripts before they write) *)
     If[pkgE8`outQ[pkR] || pkgE8`flogQ[pkR],
      If[pkgE8`tag =!= "" && (MemberQ[Lookup[pkgE8`outmap, pkR, {}], pkgE8`tag] || Lookup[pkgE8`logmap, pkR, {""}][[1]] === pkgE8`tag),
       pkgE8`note["shipped original of an output of this run <- ", pkR], pkgE8`note["read shipped original <- ", pkR]]]; pkP,
    True, If[pkgE8`tag =!= "" && MemberQ[Lookup[pkgE8`outmap, pkR, {}], pkgE8`tag], pkgE8`note["absent output of this run (not yet written) <- ", pkR],
      pkgE8`note["MISSING ", pkR]]; pkgE8`shipP[pkR]]];
pkgE8`outside[pkF_String] := Module[{pkG = pkgE8`canon[pkF]},
   If[StringMatchQ[pkG, RegularExpression["^([A-Za-z]:/|/).*"]] && ! pkgE8`under[pkG, pkgE8`root] && ! pkgE8`under[pkG, pkgE8`tmpd] && ! pkgE8`under[pkG, pkgE8`projIn],
    pkgE8`note["read outside the package <- ", pkF]]; pkF];
pkgE8`rd[pkF_String] := Module[{pkC = pkgE8`cls[pkF]},
   Switch[pkC[[1]],
    "pdata", If[KeyExistsQ[pkgE8`wrote, "pdata:" <> pkC[[2]]], pkgE8`out <> "/scripts-data/" <> pkC[[2]], pkgE8`pdata <> "/" <> pkC[[2]]],
    "w", pkgE8`rdw[pkC[[2]]],
    _, pkgE8`outside[pkF]]];
pkgE8`rd[pkF_] := pkF;
pkgE8`ld[pkF_String] := Module[{pkC = pkgE8`cls[pkF], pkP},
   If[pkC[[1]] === "w" && StringEndsQ[pkC[[2]], {".wl", ".wls"}] && ! KeyExistsQ[pkgE8`wrote, pkC[[2]]] && pkgE8`codeOK[pkC[[2]]] && FileExistsQ[pkgE8`codeP[pkC[[2]]]],
    pkgE8`codeP[pkC[[2]]],
    pkP = pkgE8`rd[pkF];
    If[StringQ[pkP] && StringEndsQ[pkP, {".wl", ".wls"}] && ! pkgE8`under[pkgE8`canon[pkP], pkgE8`out], pkgE8`note["load (not rewritten) <- ", pkP]]; pkP]];
pkgE8`ld[pkF_] := pkF;
pkgE8`mkparent[pkG_String] := If[! DirectoryQ[DirectoryName[pkG]], Quiet[CreateDirectory[DirectoryName[pkG], CreateIntermediateDirectories -> True]]];
(* THE WRITE NET for a path that is not a package path (class "none"): allowed only below pkgOut, or below the temporary folder OUTSIDE the
   scripts tree (Mathematica's own temporary files; the tree itself may lie under %TEMP%, e.g. a staging copy: its logs-original/, tools/,
   scripts/logs are NOT exempt, review MINOR-4); any other absolute path is refused and redirected below pkgOut/outside; a RELATIVE path
   (which would land in the current folder) is refused and redirected below pkgOut/relative *)
pkgE8`absQ[pkG_String] := StringMatchQ[pkG, RegularExpression["^([A-Za-z]:/|/).*"]];
pkgE8`wokQ[pkF_String] := With[{pkG = pkgE8`canon[pkF]}, pkgE8`absQ[pkG] && (pkgE8`under[pkG, pkgE8`out] || (pkgE8`under[pkG, pkgE8`tmpd] && ! pkgE8`under[pkG, pkgE8`root]))];
pkgE8`wredir[pkF_String] := Module[{pkG = pkgE8`canon[pkF], pkT},
   If[pkgE8`absQ[pkG],
    pkgE8`note["write outside the package REFUSED (redirected below pkgOut/outside): ", pkF];
    pkT = If[pkgE8`under[pkG, pkgE8`root], pkgE8`out <> "/outside/scripts/" <> pkgE8`rest[pkG, pkgE8`root],   (* short: a path inside the scripts tree *)
      pkgE8`out <> "/outside/" <> StringReplace[pkG, {":" -> "", "//" -> "/"}]],
    pkgE8`note["write of a relative path REFUSED (redirected below pkgOut/relative): ", pkF];
    pkT = pkgE8`out <> "/relative/" <> StringReplace[pkG, {".." -> "_up_", ":" -> ""}]];
   pkgE8`mkparent[pkT]; pkT];
pkgE8`wp[pkF_String] := Module[{pkC = pkgE8`cls[pkF], pkG},
   pkG = Switch[pkC[[1]],
     "pdata", pkgE8`wrote["pdata:" <> pkC[[2]]] = True; pkgE8`out <> "/scripts-data/" <> pkC[[2]],
     "w", pkgE8`wrote[pkC[[2]]] = True; KeyDropFrom[pkgE8`deleted, pkC[[2]]]; pkgE8`outP[pkC[[2]]],
     _, pkF];
   If[pkG =!= pkF, pkgE8`mkparent[pkG]; pkgE8`note["write -> ", pkG],
    If[! pkgE8`wokQ[pkF], pkG = pkgE8`wredir[pkF]]];
   pkG];
pkgE8`wp[pkF_] := pkF;
pkgE8`dq[pkF_String] := Module[{pkC = pkgE8`cls[pkF], pkR, pkI},
   Switch[pkC[[1]], "pdata", DirectoryQ[pkgE8`pdata <> "/" <> pkC[[2]]],
    "w", pkR = pkC[[2]];
     If[pkgE8`delQ[pkR] && ! DirectoryQ[pkgE8`outP[pkR]], False,
      DirectoryQ[pkgE8`outP[pkR]] || DirectoryQ[pkgE8`shipP[pkR]] || DirectoryQ[pkgE8`logP[pkR]] || (pkgE8`codeOK[pkR] && DirectoryQ[pkgE8`codeP[pkR]]) ||
       AnyTrue[Keys[pkgE8`ralias], StringStartsQ[#, pkR <> "/"] &] || ((pkI = pkgE8`inplaceP[pkR]) =!= None && DirectoryQ[pkI])],
    _, DirectoryQ[pkF]]];
pkgE8`fn[pkPat_, pkD_String, pkO___] := Module[{pkC = pkgE8`cls[pkD], pkR, pkDs, pkN, pkI, pkV},
   Switch[pkC[[1]],
    "pdata", FileNames[pkPat, pkgE8`pdata <> "/" <> pkC[[2]], pkO],
    "w", pkR = pkC[[2]]; pkI = pkgE8`inplaceP[pkR];
     pkDs = Select[DeleteDuplicates[{pkgE8`outP[pkR], pkgE8`shipP[pkR], pkgE8`logP[pkR], If[pkI === None, Nothing, pkI]}], DirectoryQ];
     pkN = Union[Flatten[Map[Function[pkX, Map[StringDrop[StringReplace[#, "\\" -> "/"], StringLength[pkX] + 1] &, FileNames[pkPat, pkX, pkO]]], pkDs]]];
     pkV = Select[Keys[pkgE8`ralias], StringStartsQ[#, pkR <> "/"] && ! StringContainsQ[StringDrop[#, StringLength[pkR] + 1], "/"] &];
     pkV = Select[Map[StringDrop[#, StringLength[pkR] + 1] &, pkV], If[StringQ[pkPat], StringMatchQ[#, pkPat], If[ListQ[pkPat] && AllTrue[pkPat, StringQ], AnyTrue[pkPat, Function[pkQ, StringMatchQ[#, pkQ]]], False]] &];
     pkN = Select[Union[pkN, pkV], ! pkgE8`delQ[pkR <> "/" <> #] || KeyExistsQ[pkgE8`wrote, pkR <> "/" <> #] &];
     (pkgE8`canon[pkD] <> "/" <> #) & /@ pkN,
    _, FileNames[pkPat, pkD, pkO]]];
pkgE8`fn[pkPat_, pkDs_List, pkO___] := Flatten[pkgE8`fn[pkPat, #, pkO] & /@ pkDs];
pkgE8`fn[pkPat_] := FileNames[pkPat];
pkgE8`fn[pkX___] := FileNames[pkX];
(* the original modification times (tools/mtimes-e8i.tsv), loaded on the first pkgFileDate of a shipped or in-place file *)
pkgE8`mtimes := pkgE8`mtimes = Module[{pkF = pkgE8`iroot <> "/tools/mtimes-e8i.tsv"},
   If[! FileExistsQ[pkF], <||>, Association[Map[With[{pkW = StringSplit[#, "\t"]}, If[Length[pkW] == 2, pkW[[1]] -> ToExpression[pkW[[2]]], Nothing]] &,
     Select[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"], StringLength[#] > 0 && ! StringStartsQ[#, "#"] &]]]]];
(* stored machine paths of the original runs -> their virtual paths (for the documented pairs only) *)
Global`pkgMapStored[pkS_String] := Module[{pkT = StringReplace[pkS, "\\" -> "/"], pkR},
   Which[pkgE8`origSP =!= "" && StringStartsQ[pkT <> "/", pkgE8`origSP <> "/", IgnoreCase -> pkgE8`win],
     pkR = pkgE8`sprel[StringTrim[StringDrop[pkT, StringLength[pkgE8`origSP]], StartOfString ~~ "/"]];
     Which[StringStartsQ[pkR, "project/"], pkgE8`vproj <> "/" <> StringDrop[pkR, 8], StringStartsQ[pkR, "scratchpad/"], pkgE8`vsp <> "/" <> StringDrop[pkR, 11],
      True, pkgE8`vproj <> "/work/" <> pkR],
    pkgE8`origP =!= "" && StringStartsQ[pkT <> "/", pkgE8`origP <> "/", IgnoreCase -> pkgE8`win], pkgE8`vproj <> StringDrop[pkT, StringLength[pkgE8`origP]],
    True, pkS]];
Global`pkgMapStored[pkX_] := pkX;
(* the real location behind a virtual path (for the documented pair s214b-rerun: the pinned code it runs does its own file operations) *)
Global`pkgReal[pkF_String] := Module[{pkC = pkgE8`cls[pkF]},
   Switch[pkC[[1]], "w", pkgE8`mkparent[pkgE8`outP[pkC[[2]]]]; pkgE8`outP[pkC[[2]]], "pdata", pkgE8`rd[pkF], _, pkF]];
Global`pkgGet[pkF_String, pkO___] := Get[pkgE8`ld[pkF], pkO];
Global`pkgGet[pkX___] := Get[pkX];
Global`pkgImport[pkF_String, pkO___] := Import[pkgE8`rd[pkF], pkO];
Global`pkgImport[pkX___] := Import[pkX];
Global`pkgFileHash[pkF_String, pkO___] := FileHash[pkgE8`rd[pkF], pkO];
Global`pkgFileHash[pkX___] := FileHash[pkX];
Global`pkgFileExistsQ[pkF_String] := FileExistsQ[pkgE8`rd[pkF]];
Global`pkgFileExistsQ[pkX___] := FileExistsQ[pkX];
Global`pkgFileByteCount[pkF_String] := FileByteCount[pkgE8`rd[pkF]];
Global`pkgFileByteCount[pkX___] := FileByteCount[pkX];
Global`pkgReadString[pkF_String, pkO___] := ReadString[pkgE8`rd[pkF], pkO];
Global`pkgReadString[pkX___] := ReadString[pkX];
Global`pkgReadList[pkF_String, pkO___] := ReadList[pkgE8`rd[pkF], pkO];
Global`pkgReadList[pkX___] := ReadList[pkX];
Global`pkgOpenRead[pkF_String, pkO___] := OpenRead[pkgE8`rd[pkF], pkO];
Global`pkgOpenRead[pkX___] := OpenRead[pkX];
Global`pkgBinaryReadList[pkF_String, pkO___] := BinaryReadList[pkgE8`rd[pkF], pkO];
Global`pkgBinaryReadList[pkX___] := BinaryReadList[pkX];
Global`pkgReadByteArray[pkF_String, pkO___] := ReadByteArray[pkgE8`rd[pkF], pkO];
Global`pkgReadByteArray[pkX___] := ReadByteArray[pkX];
(* ParentDirectory of a virtual path (pkgVProj, pkgVSP: never created) is taken on the string, as the original runs took it on existing folders *)
Global`pkgParentDirectory[pkD_String, pkN_Integer : 1] := Module[{pkG = pkgE8`canon[pkD], pkP},
   If[(pkgE8`under[pkG, pkgE8`vproj] || pkgE8`under[pkG, pkgE8`vsp]) && pkN >= 0,
    pkP = StringSplit[pkG, "/"]; StringJoin[Riffle[Take[pkP, Max[1, Length[pkP] - pkN]], "/"]], ParentDirectory[pkD, pkN]]];
Global`pkgParentDirectory[pkX___] := ParentDirectory[pkX];
Global`pkgDirectoryQ[pkF_String] := pkgE8`dq[pkF];
Global`pkgDirectoryQ[pkX___] := DirectoryQ[pkX];
Global`pkgFileNames[pkX___] := pkgE8`fn[pkX];
Global`pkgFileDate[pkF_String, pkO___] := Module[{pkC = pkgE8`cls[pkF], pkP = pkgE8`rd[pkF], pkT},
   If[pkC[[1]] === "w" && ! pkgE8`under[pkgE8`canon[pkP], pkgE8`out] && (MatchQ[{pkO}, {} | {"Modification"}]) && NumberQ[pkT = Lookup[pkgE8`mtimes, pkC[[2]], None]],
    pkgE8`note["original modification time of ", pkC[[2]]]; FromUnixTime[pkT], FileDate[pkP, pkO]]];
Global`pkgFileDate[pkX___] := FileDate[pkX];
Global`pkgPut[pkX___, pkF_String] := Put[pkX, pkgE8`wp[pkF]];
Global`pkgPut[pkX___] := Put[pkX];
Global`pkgPutAppend[pkX___, pkF_String] := Module[{pkR = pkgE8`rd[pkF], pkG = pkgE8`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; PutAppend[pkX, pkG]];
Global`pkgPutAppend[pkX___] := PutAppend[pkX];
Global`pkgExport[pkF_String, pkX___] := Export[pkgE8`wp[pkF], pkX];
Global`pkgExport[pkX___] := Export[pkX];
Global`pkgDumpSave[pkF_String, pkX___] := DumpSave[pkgE8`wp[pkF], pkX];
Global`pkgDumpSave[pkX___] := DumpSave[pkX];
Global`pkgCreateDirectory[pkF_String, pkO___] := Module[{pkC = pkgE8`cls[pkF], pkG},
   If[pkC[[1]] === "none", If[pkgE8`wokQ[pkF], CreateDirectory[pkF, pkO], Quiet[CreateDirectory[pkgE8`wredir[pkF], CreateIntermediateDirectories -> True]]; pkF],
    pkG = If[pkC[[1]] === "pdata", pkgE8`out <> "/scripts-data/" <> pkC[[2]], pkgE8`outP[pkC[[2]]]];
    If[pkC[[1]] === "w", pkgE8`deldirs = DeleteCases[pkgE8`deldirs, pkC[[2]]]];
    If[! DirectoryQ[pkG], Quiet[CreateDirectory[pkG, CreateIntermediateDirectories -> True]]]; pkF]];
Global`pkgCreateDirectory[pkX___] := CreateDirectory[pkX];
Global`pkgOpenWrite[pkF_String, pkO___] := OpenWrite[pkgE8`wp[pkF], pkO];
Global`pkgOpenWrite[pkX___] := OpenWrite[pkX];
Global`pkgOpenAppend[pkF_String, pkO___] := Module[{pkR = pkgE8`rd[pkF], pkG = pkgE8`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; OpenAppend[pkG, pkO]];
Global`pkgOpenAppend[pkX___] := OpenAppend[pkX];
(* copy-on-write: a shipped or project file is never deleted, renamed or overwritten; this run only stops seeing it *)
pkgE8`del1[pkF_String] := Module[{pkC = pkgE8`cls[pkF], pkR, pkE},
   If[pkC[[1]] === "none", If[pkgE8`wokQ[pkF], DeleteFile[pkF], pkgE8`note["delete outside the package REFUSED (nothing deleted): ", pkF]; Null], If[pkC[[1]] === "pdata", If[FileExistsQ[pkgE8`out <> "/scripts-data/" <> pkC[[2]]], DeleteFile[pkgE8`out <> "/scripts-data/" <> pkC[[2]]]]; Return[Null, Module]];
    pkR = pkC[[2]]; pkE = FileExistsQ[pkgE8`rd[pkF]];
    If[! pkE, DeleteFile[pkgE8`outP[pkR]],
     If[FileExistsQ[pkgE8`outP[pkR]], DeleteFile[pkgE8`outP[pkR]]]; KeyDropFrom[pkgE8`wrote, pkR]; pkgE8`deleted[pkR] = True; Null]]];
Global`pkgDeleteFile[pkF_String] := pkgE8`del1[pkF];
Global`pkgDeleteFile[pkL_List] := Scan[pkgE8`del1, pkL];
Global`pkgDeleteFile[pkX___] := DeleteFile[pkX];
Global`pkgRenameFile[pkA_String, pkB_String, pkO___] := Module[{pkCa = pkgE8`cls[pkA], pkRa = pkgE8`rd[pkA], pkWb, pkRes},
   If[pkCa[[1]] =!= "w" && ! pkgE8`virt[pkA] && ! pkgE8`virt[pkB], If[pkgE8`wokQ[pkA] && (pkgE8`cls[pkB][[1]] =!= "none" || pkgE8`wokQ[pkB]), RenameFile[pkA, pkB, pkO], pkgE8`note["rename outside the package REFUSED (nothing renamed): ", pkA]; $Failed],
    pkWb = pkgE8`wp[pkB];
    pkRes = If[pkgE8`under[pkgE8`canon[pkRa], pkgE8`out], RenameFile[pkRa, pkWb, pkO], CopyFile[pkRa, pkWb, pkO]];
    If[pkRes === $Failed, pkRes, KeyDropFrom[pkgE8`wrote, pkCa[[2]]]; pkgE8`deleted[pkCa[[2]]] = True; pkB]]];
Global`pkgRenameFile[pkX___] := RenameFile[pkX];
Global`pkgCopyFile[pkA_String, pkB_String, pkO___] := Module[{pkRes = CopyFile[pkgE8`rd[pkA], pkgE8`wp[pkB], pkO]}, If[pkRes === $Failed, pkRes, pkB]];
Global`pkgCopyFile[pkX___] := CopyFile[pkX];
Global`pkgDeleteDirectory[pkD_String, pkO___] := Module[{pkC = pkgE8`cls[pkD]},
   If[pkC[[1]] =!= "w", If[pkC[[1]] === "none", If[pkgE8`wokQ[pkD], DeleteDirectory[pkD, pkO], pkgE8`note["delete outside the package REFUSED (nothing deleted): ", pkD]; Null], Null],
    If[DirectoryQ[pkgE8`outP[pkC[[2]]]], DeleteDirectory[pkgE8`outP[pkC[[2]]], pkO]];
    pkgE8`wrote = KeySelect[pkgE8`wrote, ! StringStartsQ[#, pkC[[2]] <> "/"] &]; pkgE8`deldirs = Append[pkgE8`deldirs, pkC[[2]]]; Null]];
Global`pkgDeleteDirectory[pkX___] := DeleteDirectory[pkX];
(* THE SAFETY NET for code that the packer cannot rewrite: a file function given a path in a VIRTUAL folder (pkgVProj, pkgVSP: never created,
   so no real file is ever there) is routed through its wrapper.  This covers a wrapped function used as a value (writeOut[..., Get],
   Scan[DeleteFile, ...], FileExistsQ /@ ...) and code evaluated from text (e.g. the e8s2 reader lines of the pinned vtrack-assemble.wls that
   the O2 scripts evaluate "as they stand").  The wrappers themselves never pass a virtual path on, so there is no recursion; a real path
   is never affected. *)
pkgE8`topdirs = Map[FileNameTake, Select[FileNames["*", pkgE8`iroot], DirectoryQ]];   (* the real folders of e8-iritani: data, logs-original, tools, ... *)
pkgE8`virt[pkF_String] := (StringContainsQ[pkF, "@"] && With[{pkG = pkgE8`canon[pkF]}, pkgE8`under[pkG, pkgE8`vproj] || pkgE8`under[pkG, pkgE8`vsp]]) ||
   (StringContainsQ[pkF, "e8-iritani"] && With[{pkG = pkgE8`canon[pkF]}, pkgE8`under[pkG, pkgE8`iroot] &&
      With[{pkT = First[Append[StringSplit[pkgE8`rest[pkG, pkgE8`iroot], "/"], ""]]}, pkT =!= "" && ! MemberQ[pkgE8`topdirs, pkT]]]);   (* e.g. the O2 layout's X/inputs, X/b-s212 *)
pkgE8`virt[_] := False;
pkgE8`virtL[pkL_List] := AnyTrue[pkL, pkgE8`virt];
Unprotect[Get, Import, FileHash, FileExistsQ, DirectoryQ, FileByteCount, FileNames, ReadString, ReadList, OpenRead, BinaryReadList, ReadByteArray,
  FileDate, ParentDirectory, Put, PutAppend, Export, DumpSave, CreateDirectory, OpenWrite, OpenAppend, DeleteFile, RenameFile, CopyFile, DeleteDirectory];
Get[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgGet[pkF, pkO];
Import[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgImport[pkF, pkO];
FileHash[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgFileHash[pkF, pkO];
FileExistsQ[pkF_String /; pkgE8`virt[pkF]] := Global`pkgFileExistsQ[pkF];
DirectoryQ[pkF_String /; pkgE8`virt[pkF]] := Global`pkgDirectoryQ[pkF];
FileByteCount[pkF_String /; pkgE8`virt[pkF]] := Global`pkgFileByteCount[pkF];
FileNames[pkP_, pkD_String /; pkgE8`virt[pkD], pkO___] := Global`pkgFileNames[pkP, pkD, pkO];
FileNames[pkP_, pkD_List /; pkgE8`virtL[pkD], pkO___] := Global`pkgFileNames[pkP, pkD, pkO];
ReadString[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgReadString[pkF, pkO];
ReadList[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgReadList[pkF, pkO];
OpenRead[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgOpenRead[pkF, pkO];
BinaryReadList[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgBinaryReadList[pkF, pkO];
ReadByteArray[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgReadByteArray[pkF, pkO];
FileDate[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgFileDate[pkF, pkO];
ParentDirectory[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgParentDirectory[pkF, pkO];
Put[pkX___, pkF_String /; pkgE8`virt[pkF]] := Global`pkgPut[pkX, pkF];
PutAppend[pkX___, pkF_String /; pkgE8`virt[pkF]] := Global`pkgPutAppend[pkX, pkF];
Export[pkF_String /; pkgE8`virt[pkF], pkX___] := Global`pkgExport[pkF, pkX];
DumpSave[pkF_String /; pkgE8`virt[pkF], pkX___] := Global`pkgDumpSave[pkF, pkX];
CreateDirectory[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgCreateDirectory[pkF, pkO];
OpenWrite[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgOpenWrite[pkF, pkO];
OpenAppend[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgOpenAppend[pkF, pkO];
DeleteFile[pkF_String /; pkgE8`virt[pkF]] := Global`pkgDeleteFile[pkF];
DeleteFile[pkL_List /; pkgE8`virtL[pkL]] := Global`pkgDeleteFile[pkL];
RenameFile[pkA_String, pkB_String, pkO___] /; pkgE8`virt[pkA] || pkgE8`virt[pkB] := Global`pkgRenameFile[pkA, pkB, pkO];
CopyFile[pkA_String, pkB_String, pkO___] /; pkgE8`virt[pkA] || pkgE8`virt[pkB] := Global`pkgCopyFile[pkA, pkB, pkO];
DeleteDirectory[pkF_String /; pkgE8`virt[pkF], pkO___] := Global`pkgDeleteDirectory[pkF, pkO];
Protect[Get, Import, FileHash, FileExistsQ, DirectoryQ, FileByteCount, FileNames, ReadString, ReadList, OpenRead, BinaryReadList, ReadByteArray,
  FileDate, ParentDirectory, Put, PutAppend, Export, DumpSave, CreateDirectory, OpenWrite, OpenAppend, DeleteFile, RenameFile, CopyFile, DeleteDirectory];
(* the script sees itself at its original place, and its arguments in the virtual folders *)
pkgE8`vrel = If[pkgE8`flags["vrel"] =!= "", pkgE8`flags["vrel"], StringDrop[Global`pkgScript, StringLength[pkgE8`iroot] + 1]];
pkgE8`vscript = Which[StringStartsQ[pkgE8`vrel, "project/"], pkgE8`vproj <> "/" <> StringDrop[pkgE8`vrel, 8],
   StringStartsQ[pkgE8`vrel, "scratchpad/"], pkgE8`vsp <> "/" <> StringDrop[pkgE8`vrel, 11], True, pkgE8`vproj <> "/work/" <> pkgE8`vrel];
pkgE8`argmap[pkA_String] := StringReplace[pkA, {StartOfString ~~ "@project" -> pkgE8`vproj, "=@project" -> "=" <> pkgE8`vproj,
    StartOfString ~~ "@scratchpad" -> pkgE8`vsp, "=@scratchpad" -> "=" <> pkgE8`vsp,
    StartOfString ~~ "@classes" -> pkgE8`out <> "/unpack/e8-thim-classes", "=@classes" -> "=" <> pkgE8`out <> "/unpack/e8-thim-classes"}];
pkgE8`scl = $ScriptCommandLine;
Unprotect[$ScriptCommandLine]; $ScriptCommandLine = Join[{pkgE8`vscript}, Map[If[StringQ[#], pkgE8`argmap[#], #] &, Rest[pkgE8`scl]]];
Print["[pkg] e8-iritani package: script ", Global`pkgScript, " (as ", pkgE8`vscript, "); inputs ", pkgE8`sp, "; outputs ", pkgE8`out, "; project read in place ", pkgE8`projIn,
  If[Rest[pkgE8`scl] =!= Rest[$ScriptCommandLine], "; arguments " <> ToString[Rest[$ScriptCommandLine], InputForm], ""], If[pkgE8`tag =!= "", "; run-list tag " <> pkgE8`tag, ""]];
(* ---- end of the package block; the original script follows ---- *)
(* e8a2-gapn.wls -- agent a2 of lr8: the passages in the gap n and the relabelling of the roots along a passage, for the E8 corners.
   G1  A4 (corner p7): for n = 0..19 the bottom labels v1 = 1 - lambda + .., v_{j+2} = e^{(ell + 2 pi i j)/4}(1 + ..) on the gap-n centre line
       (ell = log sigma + i pi (2n+1), lambda = -sigma < 0) are matched to the roots at sigma0 = 1e-9, continued numerically along sigma up to
       1e9 (nearest-root continuation on a log grid, with a step-size test), and matched there to the top labels
       v^(k) = 1/5 + e^{(ell + i pi (2k+1))/5}(1 + ..); the map is compared with topLabelA4, and the gap-0 sheet reached by each bottom label
       is recorded (classes: v1 real > 1, v2 Im > 0 Re > 0, v3 Im > 0 Re < 0, v4 Im < 0 Re < 0, v5 Im < 0 Re > 0).
       Also: the canonical half-thimble at lift 0 (lambda = lambda* s, s from 1 + 1e-12 to 1e9; va, vb = Im >< 0, Re > 0) reaches the top labels
       v^(0), v^(4); its inward half (s from 1 - 1e-12 to 1e-9) reaches the bottom labels v1, v2 (ell real: mu_0 real positive).
   G2  the same for E7's A3 (n = 0..11) and E6's A1 (n = 0..5) and A2 (n = 0..5): the rules re-checked (as E7's a2-gapn G1, G2).
   G3  P_n[v_i] for n = 0..19 from the A4 quadrature values (e8a2-quad-a4 SET 1, 2: six h): q^{2n} x (the gap-0 passage of the sheet found in G1),
       against the closed form PA4gapn; the hairpins (P_k - P_{k-1})[x] (k = 1..19) against -+ q^{2k} K_A4 (quadrature value) or 0.
   G4  the passage of every positive root of E8 (120) at p7 (n = 0..19) from the numerical P_n, against passA4; at E6&E7 (A3, n = 0..11) from
       the e8a2-quad-a3 values and the G2 sheets, against passA3 with (<g,a6>,<g,a5>,<g,a4>); at the A1/A2 corners of E8 (E2&E1 a2, E4&E5 a4,
       p8 a8; p1 (a1,a2), E5&E6 (a5,a4)) from the e8a2-quad-a12 values, against eq:E6Ipassval with the E8 roots (n = 0..5).
   Controls: the identity relabelling, the unshifted P_n, an A3-like rule, the reversed shift, the n -> n+1 formula, A2 without the swap.
   ARGUMENTS: none.  Reads data/e8a2-quad-a4-set1.m, -set2.m, data/e8a2-quad-a3-set1.m, data/e8a2-quad-a12-set1.m (written by those scripts). *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "e8a2-lib.wl"];
proj = Global`pkgVProj;
Print["e8a2-gapn.wls (run 2: closed forms evaluated at 100 digits before the comparison; finiteMax)   ", DateString[]];
wpT = 40;
rts4[lam_] := Module[{T}, T /. NSolve[T^5 - T^4 + lam == 0, T, WorkingPrecision -> wpT]];
rts3[lam_] := Module[{T}, T /. NSolve[T^4 - T^3 - lam == 0, T, WorkingPrecision -> wpT]];
rts2[lam_] := Module[{T}, T /. NSolve[T^3 - T^2 + lam == 0, T, WorkingPrecision -> wpT]];
rts1[lam_] := Module[{T}, T /. NSolve[T^2 - T - lam == 0, T, WorkingPrecision -> wpT]];
matchTo[targets_, roots_] := Module[{idx = Table[First[Ordering[Abs[roots - t]]], {t, targets}], sepOK},
   sepOK = AllTrue[targets, Module[{d = Sort[Abs[roots - #]]}, d[[1]] < d[[2]]/20] &];
   If[! sepOK || ! DuplicateFreeQ[idx], Print["  [match] ambiguous"]; $Failed, idx]];
track[rootsF_, lamOf_, grid_, start_] := Module[{cur = start, ok = True, new, idx, minSep, maxStep = 0},
   Do[new = rootsF[lamOf[s]];
    idx = Table[First[Ordering[Abs[new - c]]], {c, cur}];
    minSep = Min[Flatten[Table[If[i < j, Abs[new[[i]] - new[[j]]], Infinity], {i, Length[new]}, {j, Length[new]}]]];
    maxStep = Max[maxStep, Max[Abs[new[[idx]] - cur]]/minSep];
    If[! DuplicateFreeQ[idx] || Max[Abs[new[[idx]] - cur]] > minSep/4, ok = False; Break[]];
    cur = new[[idx]], {s, grid}];
   If[ok, {cur, maxStep}, $Failed]];
s0 = 10^-9; s1 = 10^9;
(* run 2: a maximum that is Infinity unless every entry is a finite real number (no Indeterminate, ComplexInfinity, Overflow, symbolic rest) *)
finiteMax[l_List] := Module[{f = Flatten[l]}, If[AllTrue[f, NumberQ[#] && Im[#] == 0 && # >= 0 &], Max[f], Print["  [finiteMax] non-finite entries: ", Count[f, x_ /; ! NumberQ[x]]]; Infinity]];
nX[e_] := N[e, 100];
grid = Table[10^x, {x, -9, 9, 1/100}];

section["G1  A4: bottom labels -> top labels along the gap-n centre line, n = 0..19; the canonical half-thimble"];
startRoots = rts4[N[-s0, wpT]];
tr = track[rts4, N[-#, wpT] &, Rest[grid], startRoots];
Print["  tracking from sigma = 1e-9 to 1e9 (lambda = -sigma) on ", Length[grid] - 1, " log steps: ", If[tr === $Failed, "FAILED", "ok, max step/min separation = " <> sfE[tr[[2]]]]];
finalRoots = If[tr === $Failed, startRoots, tr[[1]]];
classA4[x_] := Which[Abs[Im[x]] < 10^-20 && Re[x] > 1/2, 1, Im[x] > 0 && Re[x] > 0, 2, Im[x] > 0 && Re[x] < 0, 3, Im[x] < 0 && Re[x] < 0, 4, True, 5];
classOK = AllTrue[Range[5], Function[i, Module[{x = startRoots[[i]], y = finalRoots[[i]]}, classA4[x] == classA4[y] && Abs[Re[x]] > 10^-20 && Abs[Re[y]] > 10^-20]]];
mapA4 = Table[Module[{ell0 = Log[s0] + I Pi (2 n + 1), ell1 = Log[s1] + I Pi (2 n + 1), bot, top, ib, it},
    bot = Join[{1 + s0}, Table[Exp[(ell0 + 2 Pi I j)/4], {j, 0, 3}]];
    top = Table[1/5 + Exp[(ell1 + I Pi (2 k + 1))/5], {k, 0, 4}];
    ib = matchTo[N[bot, wpT], startRoots]; it = matchTo[N[top, wpT], finalRoots];
    If[ib === $Failed || it === $Failed, $Failed,
     {Table[Position[it, ib[[i]]][[1, 1]] - 1, {i, 5}], Table[classA4[startRoots[[ib[[i]]]]], {i, 5}]}]], {n, 0, 19}];
Print["  gap n -> top labels k of (v1, .., v5):   ", Table[mapA4[[n + 1, 1]], {n, 0, 19}]];
Print["  gap n -> gap-0 sheet of (v1, .., v5):     ", Table[mapA4[[n + 1, 2]], {n, 0, 19}]];
chk["G1a: the tracking is valid (bijective nearest-root continuation, steps < 1/4 of the root separation), all label matchings are unambiguous, and every root keeps its gap-0 class (no root crosses the real or the imaginary axis)",
  tr =!= $Failed && FreeQ[mapA4, $Failed] && classOK];
chk["G1b: the top relabelling in the gap n (n = 0..19) is v1 -> v^(Mod[-n-1,5]), v_{j+2} -> v^(Mod[Mod[j+n,4] - n, 5]) (topLabelA4)",
  AllTrue[Range[0, 19], mapA4[[# + 1, 1]] == Table[topLabelA4[#, i], {i, 5}] &]];
chk["G1c: the bottom label v_{j+2} of the gap n lies on the gap-0 sheet v_{Mod[j+n,4]+2}, and v1 on v1 (n = 0..19)",
  AllTrue[Range[0, 19], mapA4[[# + 1, 2]] == Join[{1}, Table[Mod[j + #, 4] + 2, {j, 0, 3}]] &]];
ctrl["the identity relabelling (v_i -> v^(i-1) in every gap) is refuted for some n", ! AllTrue[Range[0, 19], mapA4[[# + 1, 1]] == {0, 1, 2, 3, 4} &]];
ctrl["the reversed shift (v_{j+2} on the gap-0 sheet v_{Mod[j-n,4]+2}) is refuted", ! AllTrue[Range[0, 19], mapA4[[# + 1, 2]] == Join[{1}, Table[Mod[j - #, 4] + 2, {j, 0, 3}]] &]];
ctrl["an A3-like rule (period 3 on v2, v3, v4; v5 fixed) is refuted", ! AllTrue[Range[0, 19], mapA4[[# + 1, 2]] == Join[{1}, Table[Mod[j + #, 3] + 2, {j, 0, 2}], {5}] &]];
(* the canonical half-thimble at lift 0 *)
Module[{eps = 10^-12, st, trO, trI, gridO, gridI, va, vb, topL, botL, ellT = Log[N[256/3125 10^9, wpT]], ellB = Log[N[256/3125 10^-9, wpT]], kO, kI},
  st = rts4[N[256/3125 (1 + eps), wpT]];
  va = First[Select[st, Im[#] > 0 && Re[#] > 0 &]]; vb = First[Select[st, Im[#] < 0 && Re[#] > 0 &]];
  gridO = Table[1 + 10^x, {x, -12, 9, 1/50}];
  trO = track[rts4, N[256/3125 #, wpT] &, Rest[gridO], {va, vb}];
  topL = Table[1/5 + Exp[(ellT + I Pi (2 k + 1))/5], {k, 0, 4}];
  kO = If[trO === $Failed, $Failed, Module[{all = rts4[N[256/3125 Last[gridO], wpT]], idx}, idx = matchTo[N[topL, wpT], all];
      If[idx === $Failed, $Failed, Table[Position[idx, First[Ordering[Abs[all - trO[[1, i]]]]]][[1, 1]] - 1, {i, 2}]]]];
  st = rts4[N[256/3125 (1 - eps), wpT]];
  {va, vb} = {Max[Re[Select[st, Abs[Im[#]] < 10^-25 && Re[#] > 4/5 &]]], Max[Re[Select[st, Abs[Im[#]] < 10^-25 && 0 < Re[#] < 4/5 &]]]};
  gridI = Join[Table[1 - 10^x, {x, -12, Log[10, 1/2], 1/50}], Table[10^x, {x, Log[10, 1/2] - 1/100, -9, -1/100}]];
  trI = track[rts4, N[256/3125 #, wpT] &, Rest[gridI], {va, vb}];
  botL = Join[{1 - 256/3125 10^-9}, Table[Exp[(ellB + 2 Pi I j)/4], {j, 0, 3}]];
  kI = If[trI === $Failed, $Failed, Module[{all = rts4[N[256/3125 Last[gridI], wpT]], idx}, idx = matchTo[N[botL, wpT], all];
      If[idx === $Failed, $Failed, Table[Position[idx, First[Ordering[Abs[all - trI[[1, i]]]]]][[1, 1]] - 1, {i, 2}]]]];
  Print["  canonical outward half (lift 0): (va, vb) reach the top labels v^(k), k = ", kO, ";  inward half: (va, vb) reach the bottom labels v_(i+1), i = ", kI,
   ";  max step/separation ", If[trO === $Failed || trI === $Failed, "FAILED", sfE /@ {trO[[2]], trI[[2]]}]];
  chk["G1d: the canonical half-thimble at lift 0: outward (va, vb) -> top labels (v^(0), v^(4)); inward (va, vb) -> bottom labels (v1, v2)", kO === {0, 4} && kI === {0, 1}]];

section["G2  E7's A3 and E6's A1, A2: the relabelling rules re-checked by tracking"];
st3 = rts3[N[s0, wpT]]; tr3 = track[rts3, N[#, wpT] &, Rest[grid], st3];
classA3[x_] := Which[Abs[Im[x]] < 10^-20 && Re[x] > 1/2, 1, Abs[Im[x]] < 10^-20 && Re[x] < 0, 3, Im[x] > 0, 2, True, 4];
mapA3 = Table[Module[{ell0 = Log[s0] + 2 Pi I n, ell1 = Log[s1] + 2 Pi I n, bot, top, ib, it},
    bot = Join[{1 + s0}, Table[Exp[(ell0 + I Pi (2 j + 1))/3], {j, 0, 2}]];
    top = Table[1/4 + Exp[(ell1 + 2 Pi I k)/4], {k, 0, 3}];
    ib = matchTo[N[bot, wpT], st3]; it = matchTo[N[top, wpT], tr3[[1]]];
    If[ib === $Failed || it === $Failed, $Failed, {Table[Position[it, ib[[i]]][[1, 1]] - 1, {i, 4}], Table[classA3[st3[[ib[[i]]]]], {i, 4}]}]], {n, 0, 11}];
chk["G2a: A3 (E6&E7): tracking valid; top relabelling = topLabelA3 and gap-0 sheets v_{Mod[j+n,3]+2} for n = 0..11 (E7's Lemma A3.2 (c))",
  tr3 =!= $Failed && FreeQ[mapA3, $Failed] && AllTrue[Range[0, 11], mapA3[[# + 1, 1]] == Table[topLabelA3[#, i], {i, 4}] &] &&
   AllTrue[Range[0, 11], mapA3[[# + 1, 2]] == Join[{1}, Table[Mod[j + #, 3] + 2, {j, 0, 2}]] &]];
st1 = rts1[N[s0, wpT]]; tr1 = track[rts1, N[#, wpT] &, Rest[grid], st1];
mapA1 = Table[Module[{ell1 = Log[s1] + 2 Pi I n, ib, it},
    ib = matchTo[N[{1 + s0, -s0}, wpT], st1]; it = matchTo[N[{1/2 + Exp[ell1/2], 1/2 - Exp[ell1/2]}, wpT], tr1[[1]]];
    Table[{"+", "-"}[[Position[it, ib[[i]]][[1, 1]]]], {i, 2}]], {n, 0, 5}];
chk["G2b: A1: v_L -> v_+ and v_s -> v_- for n even, v_L -> v_-, v_s -> v_+ for n odd (n = 0..5)", tr1 =!= $Failed &&
  AllTrue[Range[0, 5], mapA1[[# + 1]] == {topLabelA1[#, "L"], topLabelA1[#, "s"]} &]];
st2 = rts2[N[-s0, wpT]]; tr2 = track[rts2, N[-#, wpT] &, Rest[grid], st2];
classA2[x_] := Which[Abs[Im[x]] < 10^-20, 1, Im[x] > 0, 2, True, 3];
mapA2 = Table[Module[{ell0 = Log[s0] + I Pi (2 n + 1), ell1 = Log[s1] + I Pi (2 n + 1), ib, it},
    ib = matchTo[N[{1 + s0, Exp[ell0/2], -Exp[ell0/2]}, wpT], st2];
    it = matchTo[N[Table[1/3 + Exp[(ell1 + I Pi (2 k + 1))/3], {k, 0, 2}], wpT], tr2[[1]]];
    {Table[Position[it, ib[[i]]][[1, 1]] - 1, {i, 3}], Table[classA2[st2[[ib[[i]]]]], {i, 3}]}], {n, 0, 5}];
chk["G2c: A2: eq:E6Irelabel and the gap-0 sheets (v2, v3) -> (v2, v3) for n even, (v3, v2) for n odd (n = 0..5)", tr2 =!= $Failed &&
  AllTrue[Range[0, 5], mapA2[[# + 1, 1]] == Table[topLabelA2[#, i], {i, 3}] &] && AllTrue[Range[0, 5], mapA2[[# + 1, 2]] == If[EvenQ[#], {1, 2, 3}, {1, 3, 2}] &]];
ctrl["A2 without the parity swap is refuted", ! AllTrue[Range[0, 5], mapA2[[# + 1, 1, 2 ;; 3]] == {Mod[-#, 3], Mod[1 - #, 3]} &]];

section["G3  A4: the gap-n passages and the hairpins from the quadrature values (6 values of h)"];
d1 = Global`pkgGet[a2Dir <> "data/e8a2-quad-a4-set1.m"]; d2 = Global`pkgGet[a2Dir <> "data/e8a2-quad-a4-set2.m"];
qa4 = Join[d1["res"], d2["res"]]; hsA4 = Keys[qa4];
Print["  h values: ", InputForm[hsA4]];
PnNum[h_, n_, i_] := qq[h]^(2 n) qa4[h]["PA4_" <> ToString[mapA4[[n + 1, 2, i]]]];
errG3 = finiteMax[Table[relErr[PnNum[h, n, i], PA4gapn[n, i, h]], {h, hsA4}, {n, 0, 19}, {i, 5}]];
Print["  max rel. error of P_n[v_i] (n = 0..19, i = 1..5) against the closed form: ", sfE[errG3]];
chk["G3a: P_n[v_i] = q^{2n} P_0[v_{sheet}] (sheets from G1) equals the closed form PA4gapn to 1e-30 for n = 0..19, i = 1..5, at the 6 h", errG3 < 10^-30];
errHP = finiteMax[Table[Module[{K = qa4[h]["KA4"], q = nX[qq[h]]},
      Table[Abs[(PnNum[h, k, i] - PnNum[h, k - 1, i]) - Which[i == 1, -q^(2 k) K, Mod[i - 2 + k, 4] == 0, q^(2 k) K, True, 0]]/Abs[q^(2 k) K], {k, 1, 19}, {i, 5}]], {h, hsA4}]];
Print["  max |hairpin - prediction|/|q^{2k} K_A4| over k = 1..19, 5 sheets, 6 h: ", sfE[errHP]];
chk["G3b: hairpins on the quadrature values: (P_k - P_{k-1})[v1] = -q^{2k} K_A4, = +q^{2k} K_A4 on v_{Mod[-k,4]+2}, 0 on the other three (k = 1..19) to 1e-30", errHP < 10^-30];
ctrl["the unshifted closed form q^{2n} P_0[v_i] misses the numerical P_n[v_i] for n = 1, 2, 3 by > 1e-10",
  AllTrue[{1, 2, 3}, Function[n, AllTrue[hsA4, Function[h, Max[Table[relErr[PnNum[h, n, i], qq[h]^(2 n) PA4gap0[i, h]], {i, 2, 5}]] > 10^-10]]]]];

section["G4  the passage of a root: p7 (A4), E6&E7 (A3), and the A1/A2 corners, for the 120 positive roots of E8"];
gd = Global`pkgGet[proj <> "/scripts/data/e8/e8-group-data.m"]; Cart = "Cart" /. gd; posRoots = "posRoots" /. gd;
pair[gm_, k_] := gm . Cart[[All, k]];
errP7 = finiteMax[Table[Module[{abcd = {pair[gm, 7], pair[gm, 6], pair[gm, 5], pair[gm, 4]}, num, cf},
      num = Sum[cA4[abcd][[i]] PnNum[h, n, i], {i, 5}]; cf = nX[passA4[n, abcd, h]];
      Abs[num - cf]/nX[Abs[qq[h]^(2 n) G4[h]]]], {h, hsA4}, {n, 0, 19}, {gm, posRoots}]];
Print["  p7: max |sum c_i P_n[v_i] - passA4|/|q^{2n} G4| over 120 roots, n = 0..19, 6 h: ", sfE[errP7]];
chk["G4a: p7: the passage of every positive root gamma in the gap n (n = 0..19), sum_i c_i(gamma) P_n[v_i] (numerical), equals passA4 (closed form) to 1e-30 (relative to q^{2n} G4)",
  errP7 < 10^-30];
ctrl["the n -> n+1 formula (passA4[n+1] q^-2) misses the numerical passage of alpha_7 by > 1e-10 (n = 0, 1, 2)",
  AllTrue[{0, 1, 2}, Function[n, AllTrue[hsA4, Function[h, TrueQ[Abs[Sum[cA4[{2, -1, 0, 0}][[i]] PnNum[h, n, i], {i, 5}] - nX[passA4[n + 1, {2, -1, 0, 0}, h] qq[h]^-2]]/nX[Abs[qq[h]^(2 n) G4[h]]] > 10^-10]]]]]];
e3 = Global`pkgGet[a2Dir <> "data/e8a2-quad-a3-set1.m"]; qa3 = e3["res"]; hsA3 = Keys[qa3];
PnA3[h_, n_, i_] := qq[h]^(2 n) qa3[h]["PA3_" <> ToString[mapA3[[n + 1, 2, i]]]];
errA3 = finiteMax[Table[Module[{abc = {pair[gm, 6], pair[gm, 5], pair[gm, 4]}},
      Abs[Sum[cA3[abc][[i]] PnA3[h, n, i], {i, 4}] - nX[passA3[n, abc, h]]]/nX[Abs[qq[h]^(2 n) G3[h]]]], {h, hsA3}, {n, 0, 11}, {gm, posRoots}]];
Print["  E6&E7: max deviation over 120 roots, n = 0..11, ", Length[hsA3], " h: ", sfE[errA3]];
chk["G4b: E6&E7 (A3): the passage of every positive root of E8, (a,b,c) = (<g,a6>,<g,a5>,<g,a4>), equals passA3 (n = 0..11) to 1e-30", errA3 < 10^-30];
e12 = Global`pkgGet[a2Dir <> "data/e8a2-quad-a12-set1.m"]; qa12 = e12["res"]; hs12 = Select[Keys[qa12], KeyExistsQ[qa12[#], "PA2_1"] &];
PnA2[h_, n_, i_] := qq[h]^(2 n) qa12[h]["PA2_" <> ToString[mapA2[[n + 1, 2, i]]]];
errA12 = finiteMax[Table[Module[{outA1, outA2},
      outA1 = Table[Abs[(1/2) pair[gm, bk] nX[qq[h]^(2 n)] qa12[h]["PA1L"] - nX[-pair[gm, bk] qq[h]^(2 n) G1[h]]]/nX[Abs[qq[h]^(2 n) G1[h]]], {bk, {2, 4, 8}}];
      outA2 = Table[Module[{a = ab[[1]], b = ab[[2]]}, Abs[Sum[cA2[{a, b}][[i]] PnA2[h, n, i], {i, 3}] -
           nX[qq[h]^(2 n) If[EvenQ[n], -(a + b) - a qq[h]^2, -a - (a + b) qq[h]^2] G2[h]]]/nX[Abs[qq[h]^(2 n) G2[h]]]], {ab, {{pair[gm, 1], pair[gm, 2]}, {pair[gm, 5], pair[gm, 4]}}}];
      Join[outA1, outA2]], {h, hs12}, {n, 0, 5}, {gm, posRoots}]];
Print["  A1/A2 corners of E8: max deviation over 120 roots, n = 0..5, ", Length[hs12], " h: ", sfE[errA12]];
chk["G4c: E2&E1, E4&E5, p8 (A1) and p1, E5&E6 (A2): the passage of every positive root of E8 equals eq:E6Ipassval with the E8 roots, n = 0..5, to 1e-30", errA12 < 10^-30];
Global`pkgPut[<|"note" -> "agent a2 (lr8), e8a2-gapn: the tracked relabelling maps (NUM) for A4 (n = 0..19), A3 (n = 0..11), A1, A2 (n = 0..5).",
   "mapA4" -> mapA4, "mapA3" -> mapA3, "mapA1" -> mapA1, "mapA2" -> mapA2|>, a2Dir <> "data/e8a2-gapn.m"];
summaryExit[];
