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
Global`pkgDepth = 4;
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt"};
pkgE8`flags = <|"tree" -> "", "vrel" -> "route2e8/notes/e8-notes-k.wls", "verblogs" -> False, "allverb" -> False|>;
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
(* [pkg] location block 51a9dedd, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] location block 51a9dedd, line 2 of 2 was removed by the packer *)
(* e8-notes-k.wls [PROJ] -- E8 Iritani form, Part A, Route 2, O2 round 2: the NOTES writer's check (14 Oct 2026).  ASCII only; one kernel;
   every input read in place, read only, and bound by its full SHA-256 before it is read.  PROJ = the project folder (default
   [PROJECT]); F = PROJ/cluster/e8-track-final/e8-track-survey, the S2.11 certified copy-back.
   WHAT IS CHECKED (statements proved by hand in notes/R-E8-proof.txt, N-3 Steps 8 and 10; this script checks them, it is not the proof):
   (A) EXACT, symbolic (every symbol real; Ft_c - Ft_b and F_b complex through their real and imaginary parts):
     A1  c_K/s - c_50/s = (log K - log 50) Im(Ft_c - Ft_b) identically, where c_K/s := Im[(Ft_c - Ft_b) conj(B_K - A)] and
         B_K - A = log K + Re F_js - F_b (the far end of the straight string with the constant K, A its start);
     A2  for P = A + alpha (B_50 - A) + beta (B_K - A), B_K - A = (B_50 - A) + L with L = log(K/50) real: c_50(P) = beta C, c_K(P) = -alpha C,
         C := Im[(B_K - A) conj(B_50 - A)] = L Im F_b, and c_50(P) c_K(P) = -alpha beta C^2;
     A3  x, y of one strict sign and L >= 0 give x + L y of that sign (both signs), and not without L >= 0.
   (B) the certified start's check (3): the text of the pinned vtrack-start.wls and e8-def.wl, the PASS lines of F/logs/start.log, and the
       exact slopes of the certified start theory:
     B1  check (3) (vtrack-start.wls:169-180) runs over VTDefPairs (e8-def.wl:40: all 36 pairs) and, for a pair in one cluster, requires the
         range of Im(Ft_a - Ft_b) on [0, 1/2] to be of one strict sign; Ft = the FtTM of line 157, the TMs of the cluster branch of check (4)
         (line 190);
     B2  start.log:59-94 are its 36 PASS lines; exactly the 16 same-cluster pairs of the defdata clusters print a range Im(Ft_a - Ft_b) in
         {lo, hi}, each of one strict sign;
     B3  for each of the 16 pairs the exact value at s = 0, Im(Ft_a(0) - Ft_b(0)) = R Im((s_a - s_b)/Lambda0) (R = 1/5000; s = slopesExact of
         start-theory.m at zeta = e^(2 pi i/120); Ft(0) = F'(0) = R V(0)/Lambda0 with V(0) = s), lies in [lo, hi] up to one unit of the last
         printed digit at each end and has its strict sign.
   READING: start-theory.m, the defdata and assembly.m through the e8s2 reader (lines 166-172 of the pinned vtrack-assemble.wls, evaluated
     after its SHA-256 check); the code texts and the log as bytes (never evaluated).
   PASS RULE: every check passed, every control detected, the pinned numbers of checks and controls, no printed kernel message (counted by a
     Message handler, tested by one deliberate message).  FAIL-CLOSED OUTPUT (BRIEF-O2-R2 R4 F0): the stale data/e8-notes-k.m, .FAILED.m and
     .tmp of this script are deleted before the first check; data/e8-notes-k.m is written only on ALL CHECKS PASSED, after the last check;
     otherwise, and on any Abort, data/e8-notes-k.FAILED.m; nonzero exit on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[N[Round[AbsoluteTime[] - T0, 1/10]]] <> " s]";
EXPECTEDCHECKS = 15; EXPECTEDCONTROLS = 9;
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
nMsg = 0; msgNames = {};
Internal`AddHandler["Message", Function[mh, If[Last[mh] === True, nMsg++; If[Length[msgNames] < 20, AppendTo[msgNames, ToString[Extract[mh, {1, 1}, HoldForm], InputForm]]]]]];
chk[l_String, c_] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_String, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
args = Rest[$ScriptCommandLine];
If[Length[args] > 1 || (Length[args] == 1 && ! StringQ[args[[1]]]), Print["e8-notes-k: ARGUMENT ERROR: the only argument is PROJ"]; Print["SOME CHECKS FAILED"]; Exit[2]];
projRoot = slashes[If[Length[args] >= 1, args[[1]], Global`pkgVProj]];
outDir = Global`TCWork <> "/route2e8/notes/data"; outF = outDir <> "/e8-notes-k.m"; failF = outDir <> "/e8-notes-k.FAILED.m";
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
(* F0 (a): before the first check, the stale outputs of THIS script are removed *)
staleOld = If[Global`pkgDirectoryQ[outDir], Select[Join[{outF, failF}, Global`pkgFileNames["e8-notes-k*.tmp", outDir]], FileExistsQ], {}];
Scan[DeleteFile, staleOld];
hashRes = None; pinSpec = None; pins = None; haveReader = False;
inputsSoFar[] := If[ListQ[hashRes] && ListQ[pinSpec] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
writeOut[data_, f_, reader_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Block[{$CharacterEncoding = "PrintableASCII"}, Global`pkgPut[data, tmp]];
   back = Quiet[Check[reader[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
outData = <||>;
(* endRun[stage] is the only way the script ends: it freezes the counts, prints the SUMMARY, writes ONE file and exits *)
endRun[stage_] := Module[{pass, verdict, ok, why = {}},
   If[stage =!= "complete", AppendTo[why, "the run stopped at " <> stage]];
   If[nFail > 0, AppendTo[why, ToString[nFail] <> " FAIL line(s)"]];
   If[nCtrlSeen != nCtrl, AppendTo[why, "a control was not detected"]];
   If[nChk != EXPECTEDCHECKS, AppendTo[why, "checks run " <> ToString[nChk] <> " != expected " <> ToString[EXPECTEDCHECKS]]];
   If[nCtrl != EXPECTEDCONTROLS, AppendTo[why, "controls run " <> ToString[nCtrl] <> " != expected " <> ToString[EXPECTEDCONTROLS]]];
   If[nMsg != 0, AppendTo[why, ToString[nMsg] <> " kernel message(s): " <> StringRiffle[msgNames, ", "]]];
   pass = why === {};
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "S0", "STOPPED AT S0", stage === "ABORTED", "ABORTED", True, "SOME CHECKS FAILED"],
     "nChecks" -> nChk, "nChecksPassed" -> nChkPass, "nChecksExpected" -> EXPECTEDCHECKS, "nFail" -> nFail, "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen,
     "nCtrlExpected" -> EXPECTEDCONTROLS, "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   Print["SUMMARY  e8-notes-k: checks ", nChkPass, " of ", nChk, " passed (expected ", EXPECTEDCHECKS, "); controls ", nCtrlSeen, " of ", nCtrl, " detected (expected ",
    EXPECTEDCONTROLS, "); FAIL lines ", nFail, "; kernel messages ", nMsg, "; stage ", stage, "; run time ", N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF, safeGet];
    If[TrueQ[ok], Print["  wrote ", outF, " (sha256 ", sha[outF], "), read back through the e8s2 reader: verdict ", verdict["result"], ", script sha256 ", scriptSha];
     Print["ALL CHECKS PASSED"]; Exit[0],
     Print["FAIL  the output ", outF, " could not be written or read back"]; Print["SOME CHECKS FAILED"]; Exit[1]],
    Print["  not passed: ", StringRiffle[why, "; "]];
    ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "why" -> why, "script" -> scriptRec, "inputs" -> inputsSoFar[]|>, failF, Get];
    Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> ")", "the failure record " <> failF <> " could not be written"],
     ";  data/e8-notes-k.m NOT written"];
    Print["SOME CHECKS FAILED", If[stage === "ABORTED", " (ABORTED)", ""]]; Exit[1]]];
Print["e8-notes-k.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ")"];
Print["  PROJ = ", projRoot, ";  work tree = ", Global`TCWork];
Print["  F0: the stale outputs of this script removed before the first check: ", If[staleOld === {}, "none were present", StringRiffle[staleOld, ", "]]];
(* F0 (b): any Abort (a vt-arith contract, Abort[], a caught time-limit abort) ends in endRun["ABORTED"]: FAILED.m written, nonzero exit *)
CheckAbort[
 notesk::selftest = "DELIBERATE test message of the kernel-message counter (expected here; excluded from the count)";
 msgTestDelta = Module[{n0 = nMsg, l0 = msgNames, d}, Message[notesk::selftest]; d = nMsg - n0; nMsg = n0; msgNames = l0; d];
 ctrl["S0: the kernel-message counter of the pass rule counts a printed message (the deliberate test message above; excluded from the count)", msgTestDelta === 1];

 (* ================================================================ S0 INPUTS ================================================================ *)
 section["S0  INPUTS: SHA-256 pins (a mismatch stops the script); the e8s2 reader"];
 FR = "cluster/e8-track-final/e8-track-survey/";
 pinSpec = {
   {"anchor", "PROJ", FR <> "CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"vtstart", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-start.wls", "15377ee11ed563b0ed7b96713ca3b573f130c7dba59865bc36dae3a0b70d6ef4"},
   {"edef", "PROJ", FR <> "work/route2e8/cert8/tracker/e8-def.wl", "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938"},
   {"assembler", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"defdata", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"theory", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"assembly", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"startlog", "PROJ", FR <> "logs/start.log", "bc0cad96bcc31c1efffe8e69d49306bacea5db2106dfaf3d002d2567cb49a80a"}};
 pins = Map[{#[[1]], projRoot <> "/" <> #[[3]], #[[4]]} &, pinSpec];
 fileOf = AssociationThread[pins[[All, 1]] -> pins[[All, 2]]];
 hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];
 Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], "  ", r[[2]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
 hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
 If[! chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256", hashFlags[hashRes[[All, 4]]] === {}],
  Print["  S0: STOP -- an input is missing or differs from its pin; nothing is read."]; endRun["S0"]];
 (* the detection run on altered CONTENT: one byte of start.log changed; the SHA-256 of the altered bytes must be flagged for that file alone *)
 Module[{j = 8, ba, lst, k, hOrig, hAlt, flagged},
  ba = Global`pkgReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  ctrl["S0: the pin detection run on ALTERED CONTENT (start.log with byte " <> ToString[k] <> " of " <> ToString[Length[lst]] <> " xor 1; the unaltered bytes reproduce FileHash) flags exactly start.log",
   hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {"startlog"}]];
 (* the anchor lists the pinned code and data *)
 codeSums = Module[{txt = FromCharacterCode[Global`pkgBinaryReadList[fileOf["anchor"], "Byte"]], lns},
   lns = Select[StringSplit[txt, {"\r\n", "\n"}], StringMatchQ[#, RegularExpression["[0-9a-f]{64} \\*\\./.+"]] &];
   Association[Map[StringDrop[StringSplit[#, " ", 2][[2]], 3] -> StringTake[#, 64] &, lns]]];
 needSums = {"work/route2e8/cert8/tracker/vtrack-start.wls" -> "vtstart", "work/route2e8/cert8/tracker/e8-def.wl" -> "edef",
   "work/route2e8/cert8/tracker/vtrack-assemble.wls" -> "assembler", "work/route2e8/cert8/tracker/data/e8-defdata.m" -> "defdata"};
 chk["S0: the anchor CODE-SHA256SUMS.txt (sha256 0e43a0cc...) lists 33 files, among them vtrack-start.wls, e8-def.wl, vtrack-assemble.wls and the defdata with exactly the SHA-256 found here",
  Length[codeSums] == 33 && AllTrue[needSums, Lookup[codeSums, #[[1]], "absent"] === sha[fileOf[#[[2]]]] &]];
 (* the e8s2 reader: lines 166-172 of the pinned assembler, evaluated as they stand *)
 asmLines = StringSplit[FromCharacterCode[Global`pkgBinaryReadList[fileOf["assembler"], "Byte"]], "\n", All];
 readerPrefix = {166 -> "safeAllowed = {\"HoldComplete\", \"List\", \"Association\"", 167 -> "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = Join[{9, 10, 13}, Range[32, 126]];",
   168 -> "safeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]];", 169 -> "   If[! SubsetQ[safeCodes, Union[ToCharacterCode[s]]]",
   170 -> "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]];", 171 -> "   If[! SubsetQ[safeFull, Union[Cases[h, x_Symbol",
   172 -> "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}"};
 readerLinesOK = Length[asmLines] > 172 && AllTrue[readerPrefix, StringStartsQ[asmLines[[#[[1]]]], #[[2]]] &];
 If[readerLinesOK, Scan[ToExpression, {asmLines[[166]], asmLines[[167]], StringRiffle[asmLines[[168 ;; 171]], "\n"], asmLines[[172]]}]];
 haveReader = readerLinesOK && Length[DownValues[safeGet]] == 1 && Length[DownValues[safeParse]] == 1;
 If[! chk["S0: the e8s2 reader is lines 166-172 of the pinned vtrack-assemble.wls (each line begins as expected), evaluated as they stand: safeAllowed (18 names), safeCodes, safeParse, safeGet defined",
   haveReader && ListQ[safeFull] && Length[safeFull] == 18 && safeCodes === Join[{9, 10, 13}, Range[32, 126]]],
  Print["  S0: STOP -- the reader lines are not the expected ones."]; endRun["S0"]];
 ctrl["S0: the e8s2 reader refuses a data text holding a Global symbol (its twin with data atoms only is accepted)",
  safeParse["<|\"a\" -> {1, 2/3, noteskEvil}|>"] === $Failed && AssociationQ[safeParse["<|\"a\" -> {1, 2/3, None}|>"]]];
 thD = safeGet[fileOf["theory"]]; ddD = safeGet[fileOf["defdata"]]; asmD = safeGet[fileOf["assembly"]];
 If[! chk["S0: start-theory.m, the defdata and assembly.m are read through the e8s2 reader as data (associations)", AllTrue[{thD, ddD, asmD}, AssociationQ]],
  Print["  S0: STOP -- a data file was refused by the reader."]; endRun["S0"]];
 chk["S0: binding: assembly.m is certified on (0, 6] (version tracker-v3-e8, not partial) and records start-theory.m with the SHA-256 found here; start-theory.m is ok, labelsOK, checks {81, 0}",
  asmD["certified"] === True && asmD["range"] === {0, 6} && asmD["version"] === "tracker-v3-e8" && asmD["partial"] === False && AssociationQ[asmD["inputs"]] &&
   asmD["inputs"]["theory"] === sha[fileOf["theory"]] && thD["ok"] === True && thD["labelsOK"] === True && thD["checks"] === {81, 0}];

 (* ================================================================ A EXACT ALGEBRA ================================================================ *)
 section["A  EXACT symbolic identities of the hand step (N-3 Step 10 and Step 8); every symbol real"];
 ftD = (xc + I yc) - (xb + I yb);      (* Ft_c - Ft_b *)
 fB = xF + I yF;                         (* F_b *)
 bma[lk_] := lk + rjs - fB;              (* B_{K,js} - A = log K + Re F_js - F_b *)
 csK[lk_] := ComplexExpand[Im[ftD Conjugate[bma[lk]]]];
 chk["A1 (EXACT): c_K/s - c_50/s = (log K - log 50) Im(Ft_c - Ft_b) identically, c_K/s := Im[(Ft_c - Ft_b) conj(B_K - A)], B_K - A = log K + Re F_js - F_b",
  Expand[csK[lK] - csK[l50] - (lK - l50) ComplexExpand[Im[ftD]]] === 0];
 ctrl["A1: the same with Re(Ft_c - Ft_b) in place of Im(Ft_c - Ft_b) is NOT an identity",
  Expand[csK[lK] - csK[l50] - (lK - l50) ComplexExpand[Re[ftD]]] =!= 0];
 dd = l50 + rjs - fB; dK = dd + LL;    (* B_50 - A and B_K - A = (B_50 - A) + L, L = log(K/50) *)
 pA = al dd + be dK;                     (* P - A *)
 c50P = ComplexExpand[Im[pA Conjugate[dd]]]; cKP = ComplexExpand[Im[pA Conjugate[dK]]]; cC = ComplexExpand[Im[dK Conjugate[dd]]];
 chk["A2 (EXACT): for P = A + alpha (B_50 - A) + beta (B_K - A), B_K - A = (B_50 - A) + L: c_50(P) = beta C, c_K(P) = -alpha C, C = Im[(B_K - A) conj(B_50 - A)] = L Im F_b, c_50(P) c_K(P) = -alpha beta C^2",
  Expand[c50P - be cC] === 0 && Expand[cKP + al cC] === 0 && Expand[cC - LL yF] === 0 && Expand[c50P cKP + al be cC^2] === 0];
 ctrl["A2: with a vertical shift (B_K - A = (B_50 - A) + i L) the identity C = L Im F_b fails",
  Expand[ComplexExpand[Im[(dd + I LL) Conjugate[dd]]] - LL yF] =!= 0];
 a3 = {Resolve[ForAll[{u1, u2, u3}, u1 > 0 && u2 > 0 && u3 >= 0, u1 + u3 u2 > 0], Reals], Resolve[ForAll[{u1, u2, u3}, u1 < 0 && u2 < 0 && u3 >= 0, u1 + u3 u2 < 0], Reals]};
 chk["A3 (EXACT): x, y of one strict sign and L >= 0 give x + L y of that sign (both signs)", a3 === {True, True}];
 ctrl["A3: without L >= 0 the statement is false", Resolve[ForAll[{u1, u2, u3}, u1 > 0 && u2 > 0, u1 + u3 u2 > 0], Reals] === False];

 (* ================================================================ B CHECK (3) ================================================================ *)
 section["B  the certified start's check (3): the code text, the log lines, the exact values at s = 0"];
 txtLines[f_] := StringReplace[StringSplit[FromCharacterCode[Global`pkgBinaryReadList[f, "Byte"]], "\n", All], "\r" -> ""];
 vsL = txtLines[fileOf["vtstart"]]; edL = txtLines[fileOf["edef"]]; slL = txtLines[fileOf["startlog"]];
 b1want = {157 -> "FtTM[[b]] = tmShiftDiv[F]", 169 -> "(3) same-argument exclusion on s in [0, 1/2]",
   171 -> "sameCl = MemberQ[First[Select[VTDefClusters, MemberQ[#[\"labels\"], a] &]][\"labels\"], b]", 174 -> "If[sameCl,",
   176 -> "h = VTCImTM[tmSub[FtTM[[a]], FtTM[[b]]]]", 177 -> "hr = VTCRange[h, 0, 1/2]; ok = (hr[[1]] > 0 || hr[[2]] < 0)", 180 -> "{pr, VTDefPairs}",
   181 -> "(4) straight strings", 182 -> "l50 = bLogR[50];", 185 -> "BmA = tmAdd[tmAddBall[VTCReTM[FTM[[js]]], l50], tmNeg[FTM[[jo]]]]",
   186 -> "conjB = tmConj[BmA];", 190 -> "c = VTCImTM[tmMul[tmSub[FtTM[[j]], FtTM[[jo]]], conjB]]", 192 -> "rg = VTCRange[c, 0, 1/2];"};
 chk["B1: vtrack-start.wls (pinned): check (3) (lines 169-180) runs over VTDefPairs and for a pair in one cluster requires the range of Im(Ft_a - Ft_b) on [0, 1/2] to be of one strict sign; Ft = FtTM of line 157, the TMs of the cluster branch of check (4) (line 190)",
  Length[vsL] >= 200 && AllTrue[b1want, StringContainsQ[vsL[[#[[1]]]], #[[2]]] &]];
 chk["B1: e8-def.wl (pinned) line 40: VTDefPairs = all 36 pairs {a, b}, a < b, of the nine labels",
  Length[edL] >= 40 && StringContainsQ[edL[[40]], "VTDefPairs = Flatten[Table[{a, b}, {a, 9}, {b, a + 1, 9}], 1];"]];
 labs = ddD["labels"]; clus = ddD["clusters"];
 l0Of = Association[Flatten[Map[Function[cl, Map[labs[[#]] -> cl["Lambda0"] &, cl["labels"]]], clus]]];
 pairRe = RegularExpression["^PASS  no same-argument event on \\(0, R/2\\]: ([^,]+), (\\S+)  (.*)$"];
 rows = Table[StringCases[StringTrim[slL[[i]]], pairRe :> {"$1", "$2", "$3"}], {i, 59, 94}];
 okRows = Length[slL] >= 123 && AllTrue[rows, Length[#] == 1 &];
 prs = If[okRows, rows[[All, 1]], {}];
 chk["B2: start.log:59-94 are 36 PASS lines of check (3), one for each unordered pair of the nine labels; start.log:9 has R = 1/5000 and (0, 1/10000]; start.log:123 has 74 passed, 0 failed",
  okRows && Length[prs] == 36 && Sort[Map[Sort, prs[[All, {1, 2}]]]] === Sort[Map[Sort, Subsets[labs, {2}]]] &&
   StringContainsQ[slL[[9]], "vtrack-start: R = 1/5000, decided (0, 1/10000]"] && StringContainsQ[slL[[123]], "checks passed 74, failed 0"]];
 decRe = "-?[0-9]+\\.[0-9]+";
 rngRe = RegularExpression["^Im\\(Ft_a - Ft_b\\) in \\{(" <> decRe <> "), (" <> decRe <> ")\\}$"];
 absRe = RegularExpression["^\\|Im\\(F_a - F_b\\)\\| < (" <> decRe <> ")$"];
 dec[s_String] := Module[{neg = StringStartsQ[s, "-"], pp}, pp = StringSplit[StringDelete[s, "-"], "."]; If[neg, -1, 1] (FromDigits[pp[[1]]] + FromDigits[pp[[2]]]/10^StringLength[pp[[2]]])];
 ulp[s_String] := 10^-StringLength[Last[StringSplit[s, "."]]];
 rngOf = Association[Map[Function[r, Module[{m = StringCases[r[[3]], rngRe :> {"$1", "$2"}]}, {r[[1]], r[[2]]} -> If[Length[m] == 1, m[[1]], None]]], prs]];
 same16 = Select[Keys[rngOf], rngOf[#] =!= None &];
 cross20 = Select[prs, Length[StringCases[#[[3]], absRe]] == 1 &];
 b2Pred[l0m_] := Sort[Map[Sort, same16]] === Sort[Map[Sort, Select[Subsets[labs, {2}], l0m[#[[1]]] === l0m[#[[2]]] &]]];
 chk["B2: exactly the 16 same-cluster pairs of the defdata clusters ({1, 3, 3', 4', 5} over 2; {2, 2', 4, 6} over -2) print a range Im(Ft_a - Ft_b) in {lo, hi}; the other 20 print |Im(F_a - F_b)| < x",
  Length[same16] == 16 && Length[cross20] == 20 && b2Pred[l0Of] && Sort[Values[l0Of]] === Sort[{2, 2, 2, 2, 2, -2, -2, -2, -2}]];
 ctrl["B2: with the clusters of the labels 3 and 2 exchanged the same-cluster pairs are not the pairs that print a range", ! b2Pred[Join[l0Of, <|"3" -> l0Of["2"], "2" -> l0Of["3"]|>]]];
 chk["B2: each of the 16 printed ranges is of one strict sign (lo <= hi and lo > 0 or hi < 0): check (3) certified Im(Ft_a - Ft_b) sign-definite on [0, 1/2] for every same-cluster pair",
  Length[same16] == 16 && AllTrue[same16, Module[{lo = dec[rngOf[#][[1]]], hi = dec[rngOf[#][[2]]]}, lo <= hi && (lo > 0 || hi < 0)] &]];
 slE = Association[thD["slopesExact"]];
 RR = 1/5000; zv = Exp[2 Pi I/120];
 exact0[slm_, l0m_][pr_] := RR ComplexExpand[Im[(slm[pr[[1]]] - slm[pr[[2]]]) /. \[FormalZ] -> zv]]/l0m[pr[[1]]];
 b3Row[slm_, l0m_][pr_] := Module[{v = exact0[slm, l0m][pr], s1 = rngOf[pr][[1]], s2 = rngOf[pr][[2]], lo, hi, inQ, sgnQ},
   lo = dec[s1]; hi = dec[s2];
   inQ = TrueQ[lo - ulp[s1] <= v] && TrueQ[v <= hi + ulp[s2]];
   sgnQ = If[lo > 0, TrueQ[v > 0], TrueQ[v < 0]];
   {pr, inQ, sgnQ, ToString[N[v, 10]]}];
 b3 = Map[b3Row[slE, l0Of], same16];
 Do[Print["    pair (", r[[1, 1]], ", ", r[[1, 2]], "): certified range {", rngOf[r[[1]]][[1]], ", ", rngOf[r[[1]]][[2]], "}, exact R Im((s_a - s_b)/Lambda0) = ", r[[4]],
   ", inside ", r[[2]], ", same sign ", r[[3]]], {r, b3}];
 chk["B3: for each of the 16 same-cluster pairs (a, b) the exact value at s = 0, Im(Ft_a(0) - Ft_b(0)) = R Im((s_a - s_b)/Lambda0) (R = 1/5000; s = slopesExact of start-theory.m at zeta = e^(2 pi i/120)), lies in the certified range of start.log (one unit of the last printed digit added at each end) and has its strict sign",
  Length[b3] == 16 && AllTrue[b3, #[[2]] && #[[3]] &]];
 ctrl["B3: with the exact slopes of 3 and 3' exchanged some pair leaves its certified range or changes sign",
  ! AllTrue[Map[b3Row[Join[slE, <|"3" -> slE["3'"], "3'" -> slE["3"]|>], l0Of], same16], #[[2]] && #[[3]] &]];
 ctrl["B3: with Lambda0 of the wrong sign all 16 exact values disagree in sign with the certified ranges",
  AllTrue[Map[b3Row[slE, Map[-# &, l0Of]], same16], ! #[[3]] &]];
 chk["S0: every input still has its pinned SHA-256 at the end of the run", AllTrue[pins, sha[#[[2]]] === #[[3]] &]];
 outData = <|"item" -> "O2 notes round 2: machine checks of the hand step N-3 (Step 10, all K >= 50; Step 8) and of the orientation of the start's check (3)",
   "inputs" -> inputsSoFar[],
   "checkThreePairs" -> Map[<|"pair" -> #[[1]], "certifiedRange" -> rngOf[#[[1]]], "exactAtZero" -> #[[4]], "inside" -> #[[2]], "sameSign" -> #[[3]]|> &, b3]|>;
 endRun["complete"],
 endRun["ABORTED"]];
