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
Global`pkgDepth = 5;
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt", "route2e8/s0/lr/data/e8-levi-3.m"};
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> True, "allverb" -> False|>;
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
(* vbind.wls -- agent v-bind of lr8c1 (post-S3), 15 Oct 2026.  QUESTION: does the S_3 identity proved on Stanage (task levi-S3 of bundle
   e8-lr-c1; copy-back P/cluster/e8-lr-c1) discharge EXACTLY the hypothesis H1 (i = 3) used by the C1 proofs?
   (A) PROVENANCE OF R_3 for the twelve runs of record that load the Levi form: which file each loads (the path in its frozen library), and
       how its sha256 is bound (VERIFIED in the run / RECORDED by the run / NONE); then, for every frozen loader, the R_3 it builds from a
       byte copy of that file is IDENTICAL (SameQ, and Expand of the difference = 0) to the R_3 of the identity levi-S3 proved (the bundle's
       e8-levi-3.m f28d8e18, loaded by levi-S3's own statements), and its term list has the monomial-list hash printed in the Stanage log.
   (B) THE STATEMENT: levi-S3's orbit sum is S_3(Q, w) of Step 1 (same Q, w, normalisation, s_3 = w3), computed from the group data only
       (dependency analysis of its parsed statements), its arm map is Step 1's (Vieta), and its result and log are one passing run, with a
       control that fails only on the two L2 lines.
   The frozen code is not run: its loader STATEMENTS are parsed from byte copies of the frozen libraries (Import HeldExpressions), compared
   with transcriptions (SameQ), and evaluated verbatim; the only binding changed is projDir (the project root), set to a byte-copy mirror.
   EXACT checks (expression identities, sha256, parsed code, log text); EVIDENCE lines (file-system dates) are labelled and are not proof steps.
   Reads v-bind/inputs (byte copies, sha256-pinned below) and the sha256 and date of P/work/route2e8/s0/lr/data/e8-levi-3.m; writes only
   v-bind/controls (altered copies for the controls).
   Run (from v-bind/scripts): bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 vbind.wls > ../logs/vbind.log 2>&1 *)
$HistoryLength = 0;
T0 = AbsoluteTime[];
vbHere = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[vbHere, "/"], vbHere = vbHere <> "/"];
vbRoot = StringReplace[vbHere, RegularExpression["scripts/$"] -> ""];
vbIn = vbRoot <> "inputs/";
vbCtl = vbRoot <> "controls/";
If[! Global`pkgFileExistsQ[vbIn <> "COPY-SHA256.txt"], Print["FAIL  cannot locate the inputs folder (", vbIn, ")"]; Exit[2]];
Pfile = (Global`pkgVProj <> "/work/route2e8/s0/lr/data/e8-levi-3.m");
Proot = Global`pkgVProj;
vbMirror = vbIn <> "Pmirror";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; vbInControl = False; vbCtlChecks = {};
chk[l_, c_] := Module[{ok = TrueQ[c]},
   If[TrueQ[vbInControl], AppendTo[vbCtlChecks, {l, ok}]; Print["  [inside a control] ", If[ok, "pass  ", "fail  "], l],
    If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
evid[l_, c_] := chk["EVIDENCE (file system; not a proof step): " <> l, c];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tm[]]);
realSummary[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
(* summaryExit is what the frozen needSha of c1pre8-lib.wl calls on a mismatch: inside a control it only stops the loader *)
summaryExit[] := If[TrueQ[vbInControl], Throw["stopped by needSha", "vbStop"], realSummary[]];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
readLines[f_] := StringSplit[StringReplace[Global`pkgImport[f, "Text"], "\r\n" -> "\n"], "\n"];
Print["vbind.wls   ", DateString[], "   ", $Version, "   root ", vbRoot];
Print["  script sha256 ", sha[ExpandFileName[First[$ScriptCommandLine]]]];

(* ---------------- pins ---------------- *)
f28 = "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a";
leviPins = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707", f28,
   "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930",
   "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2",
   "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
groupPin = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
cornersPin = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
scriptPin = "cbd952bac8a7c3544bf65908db654034787fbb5dc13df27138bc7374001ba13a";
resultPin = "cd7902805ae1fd424b6b58b663323c8d8d4d915c8280c49be0006f8c1ee1cd93";
logPin = "66eea9aa6321747fe4ec94113ea7e233e14309195da743b98ef026cdfbc126ac";
pins = Join[Table[{"Pmirror/work/route2e8/s0/lr/data/e8-levi-" <> ToString[k] <> ".m", leviPins[[k]]}, {k, 8}], {
   {"Pmirror/scripts/data/e8/e8-group-data.m", groupPin},
   {"Pmirror/work/route2e8/lr8/a1/e8-corners.m", cornersPin},
   {"Pmirror/work/route2e8/lr8/a1/scripts/a1-lib.wl", "0e36b587224ad174bbbbe9873b8b8ff4ee1eeadd9514cf3f9bce873e8b28f7f6"},
   {"bundle/tasks/levi-S3/levi-S3.wls", scriptPin},
   {"bundle/tasks/levi-S3/data/e8-levi-3.m", f28},
   {"bundle/tasks/levi-S3/data/e8-group-data.m", groupPin},
   {"bundle/results/levi-S3/out/levi-S3-result.m", resultPin},
   {"bundle/results/levi-S3-ctl/out/levi-S3-result-CONTROL.m", "fb8505f2d192b6ac066ae1113a78ac939a4c2c03db4d3643d343423862964c75"},
   {"bundle/logs/levi-S3.log", logPin},
   {"bundle/logs/levi-S3-ctl.log", "74a4fd34a5c6e2a2944dbdf1039351d1938dc8894d15a637f3dda981bbabdfee"},
   {"bundle/logs/levi-S4.log", "af79383f69f665d3f5d04a46724e2b98f2fd8c40e7829a5ded382d08ac0bf235"},
   {"bundle/results/VERDICT.txt", "f376ff2a606813681d6c3080f801bcf5a1b92e59c64842a4090b9b403c730799"},
   {"agents/c1-node/scripts/c8n-lib.wl", "b3ddaa0a79fccc21487a9e293efbea3cc69a90348d33bffb3c967e7183030bd2"},
   {"agents/c1-node/scripts/c8n-a.wls", "051a442e3498f963ea57f714182beb60d635fc2ffc95e6561c16707a6ec63fac"},
   {"agents/c1-node/scripts/c8n-b.wls", "bd03e40539190ead648740415cc4c354bfdc0e415f2ba24023eea8bb2ff11ffb"},
   {"agents/c1-node/logs/c8n-a.log", "21ba5f0a49e0261f2c69a98758d70e379c96107fa8b93b17d7ab3d6b90eaa182"},
   {"agents/c1-node/logs/c8n-b.log", "53b4308d3ca3767659dfc5d490173aa5407f82c03aa28a66ae7d04eacf00ea37"},
   {"agents/c1-node/data/enc-Cminus.m", "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c"},
   {"agents/c1-node/data/enc-Cplus.m", "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33"},
   {"agents/c1-cub/scripts/cub-lib.wl", "669e8647b040965f96063d5db98f3bb3961848b8201fff0fcc964a088d4b3515"},
   {"agents/c1-cub/scripts/cub-a.wls", "baa7fcc0a1a3da3396e9e01ceffdb4b3ade26a2e7cd4416dd9bb5b39794b96e6"},
   {"agents/c1-cub/scripts/cub-b.wls", "de1fcdb1cd598e1e54fcb03cdbd7dca55ce447459a76eeddcdfa869721de323a"},
   {"agents/c1-cub/logs/cub-a.log", "58c9795f98f5e091433908acb1318202ea60d73f2e16caebe55f5bc765910d9c"},
   {"agents/c1-cub/logs/cub-b-t5.log", "8c2795f233e5ca5a54f01cfafa299327d8c635b6eafcfafdd0843b4e9fa178e7"},
   {"agents/c1-cub/data/enc-E2E1.m", "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143"},
   {"agents/c1-cub/data/enc-p1.m", "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7"},
   {"agents/c1-cub/data/enc-p8.m", "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291"},
   {"agents/c1-quint/scripts/c1qi-lib.wl", "05277ec480519a66c191a7191c6353fe3728872799d395fe360bac665b05f1f8"},
   {"agents/c1-quint/scripts/c1qi-a.wls", "deca6bbb4b8988a636d940c630090266c84be87c4c4efd122437db8986cc8b99"},
   {"agents/c1-quint/scripts/c1qi-b.wls", "aa5ffc90e3e58b01579cd89bb643e358b30036f5b95a0a51524cc748893eaa09"},
   {"agents/c1-quint/logs/c1qi-a.log", "d73e1afceb4bfa9b9dec3578476a6134790f6dec554f586c6abe8c4a712ff6ea"},
   {"agents/c1-quint/logs/c1qi-b-t5.log", "04193e1a5d4023244a02876eaf49e98bfd5d8bd5e66c84cdec8fd8ed22ac4785"},
   {"agents/c1-quint/data/enc-E4E5.m", "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683"},
   {"agents/c1-quint/data/enc-E5E6.m", "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5"},
   {"agents/c1-a3/scripts/a3-lib.wl", "141283f7ec1f9f29df8139150b52bb104c93056a024f687e9dfa1780d83ba6e4"},
   {"agents/c1-a3/scripts/a3-a.wls", "2778e5036b1dfae9744f9c3125578f6dfdc3987074aa7afa68ad6027de2d24d3"},
   {"agents/c1-a3/scripts/a3-b.wls", "d0fda5620123152f71c3775f3f063b29e561975348cebfc8082d45fe720658c0"},
   {"agents/c1-a3/scripts/a3-d.wls", "83857be9e295f28988df66273f087499bdac8239136c4631f8fa3d770f87e5d0"},
   {"agents/c1-a3/logs/a3-a.log", "4b27aacf32acf14976095985b561a466f1fc7c2eb552abbe615b7f4df676e86d"},
   {"agents/c1-a3/logs/a3-b-t5.log", "f846f3187fd483aa5e8eb87cb57dad47ce5cfa6969b6e421381c6907c9d56a9f"},
   {"agents/c1-a3/logs/a3-d.log", "ce3b3e35c05186f9ab04a545eae96dc516be505283885fa43c29f13cd61c1e83"},
   {"agents/c1-a3/data/enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304"},
   {"agents/c1-a4/scripts/c1a4-lib.wl", "65c4d25fd080a4d5569b9de37004137e5c60476e6ab00741e704e0d9995f4b5e"},
   {"agents/c1-a4/scripts/c1a4-a.wls", "6f67a64119de0a0baa5fc673cc6500a9a6972ada2cddc2bae669f09f847f82d1"},
   {"agents/c1-a4/scripts/c1a4-b.wls", "a91114c7edb9512774b5fb5809dda5597d84aa37edbcb84f7121f21dbccfb4a3"},
   {"agents/c1-a4/logs/c1a4-a.log", "032a599299f5788ffaa464b9a699ea34db907da1c9b296f2c6609d34a40e822c"},
   {"agents/c1-a4/logs/c1a4-b.log", "81e0f5beda11f3491a60d304c88a7ff13dc1b28d2ce6dd8e4e868bf54388d8ab"},
   {"agents/c1-a4/data/enc-p7.m", "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"},
   {"agents/c1-pre/c1pre8-lib.wl", "28ebb81a9919369c17d375e51f1b97fd38f173c0699a6ff5fed3d0aea71d53f6"},
   {"agents/c1-pre/steps156-a.wls", "be529ee8444e54e91172439a3b9e945981749f1e0ba989bdb10e3a1151432c8b"},
   {"agents/c1-pre/logs/steps156-a.log", "a7d07752464aefc619abdbd6c91eb25d88f0f4f27019d66cf541bd214075edb7"}}];

section["V0  the byte copies carry the pinned sha256 (frozen files of record, P originals, the Stanage copy-back)"];
Do[chk["V0: inputs/" <> p[[1]] <> "  sha256 " <> StringTake[p[[2]], 16] <> "...", Global`pkgFileExistsQ[vbIn <> p[[1]]] && sha[vbIn <> p[[1]]] === p[[2]]], {p, pins}];
chk["V0: P/work/route2e8/s0/lr/data/e8-levi-3.m (read by every C1 loader) has sha256 f28d8e18... now, = the bundle's file proved by levi-S3", sha[Pfile] === f28];

(* ---------------- parsed statements ---------------- *)
splitCE[HoldComplete[CompoundExpression[a___]]] := Flatten[splitCE /@ (List @@ (HoldComplete /@ HoldComplete[a]))];
splitCE[h_HoldComplete] := {h};
heldStmts[file_] := Flatten[splitCE /@ Global`pkgImport[file, {"Package", "HeldExpressions"}]];
headName[HoldComplete[s_Symbol]] := SymbolName[Unevaluated[s]];
headName[HoldComplete[s_Symbol[___]]] := SymbolName[Unevaluated[s]];
headName[_] := None;
lhsName[HoldComplete[(Set | SetDelayed)[l_, _]]] := headName[HoldComplete[l]];
lhsName[_] := None;
stmtsNamed[hs_, nm_] := Select[hs, lhsName[#] === nm &];
allAssigned[hs_] := Flatten[Cases[#, HoldPattern[(Set | SetDelayed)[l_, _]] :> headName[HoldComplete[l]], {0, Infinity}] & /@ hs];
refNames[h_] := Union[Cases[h, s_Symbol :> SymbolName[Unevaluated[s]], {0, Infinity}, Heads -> True]];
shaArgs[hs_] := Flatten[Cases[#, HoldPattern[sha[a_]] :> HoldComplete[a], {0, Infinity}] & /@ hs];
getArgs[h_] := Cases[h, HoldPattern[Get[a_]] :> HoldComplete[a], {0, Infinity}];
loaderNames = {"lrData", "lrDir", "lr8Dir", "leviDat", "leviS", "leviS0", "leviR", "RW", "RR", "Rpoly", "RU", "grade0", "leviFile", "leviDir",
   "leviSha", "needSha", "inputFiles", "inputShaOK", "RWcr", "rRules", "crOf", "projDir"};

(* ---------------- the frozen loaders: transcriptions of the statements that build R_3 ---------------- *)
tLeviRcub = HoldComplete[leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1]];
tLeviSdat = HoldComplete[leviS[i_] := leviS[i] = Module[{dat = Get[leviFile[i]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]]];
libs = {
   <|"tag" -> "node", "file" -> "agents/c1-node/scripts/c8n-lib.wl", "runs" -> "c8n-a, c8n-b",
     "stmts" -> {HoldComplete[lrData = projDir <> "/work/route2e8/s0/lr/data"],
       HoldComplete[leviDat[i_] := leviDat[i] = Module[{d = Get[lrData <> "/e8-levi-" <> ToString[i] <> ".m"]}, If[d["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; d]],
       HoldComplete[leviS[i_] := leviDat[i]["S"]],
       HoldComplete[leviS0[i_] := Coefficient[leviS[i], gradeTag, 0]],
       HoldComplete[leviR[i_] := leviR[i] = Expand[(leviS[i] - leviS0[i]) /. gradeTag -> 1]],
       HoldComplete[RW[i_] := RW[i] = Expand[leviR[i] /. W3 -> 1/wv]]},
     "untranscribed" -> {}, "loaderStmt" -> "leviDat", "get" -> Hold[{leviR[3], RW[3], wv}]|>,
   <|"tag" -> "cub", "file" -> "agents/c1-cub/scripts/cub-lib.wl", "runs" -> "cub-a, cub-b",
     "stmts" -> {HoldComplete[lr8Dir = projDir <> "/work/route2e8/lr8"], HoldComplete[lrDir = projDir <> "/work/route2e8/s0/lr"],
       HoldComplete[inputShaOK = AllTrue[Values[inputFiles], sha[#[[1]]] === #[[2]] &]],
       HoldComplete[leviS[i_] := leviS[i] = Module[{dat = Get[inputFiles["levi" <> ToString[i]][[1]]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]]],
       tLeviRcub, HoldComplete[RR = Table[leviR[i], {i, 8}]], HoldComplete[RW = Table[Expand[RR[[i]] /. W3 -> 1/Ww], {i, 8}]]},
     "untranscribed" -> {"inputFiles"}, "loaderStmt" -> "leviS", "get" -> Hold[{RR[[3]], RW[[3]], Ww}]|>,
   <|"tag" -> "quint", "file" -> "agents/c1-quint/scripts/c1qi-lib.wl", "runs" -> "c1qi-a, c1qi-b",
     "stmts" -> {HoldComplete[lrDir = projDir <> "/work/route2e8/s0/lr"], HoldComplete[leviFile[i_] := lrDir <> "/data/e8-levi-" <> ToString[i] <> ".m"],
       tLeviSdat, tLeviRcub, HoldComplete[leviS0[i_] := Coefficient[leviS[i], gradeTag, 0]], HoldComplete[Rpoly = Table[Expand[leviR[i] /. W3 -> 1/Uu], {i, 8}]]},
     "untranscribed" -> {}, "loaderStmt" -> "leviS", "get" -> Hold[{leviR[3], Rpoly[[3]], Uu}]|>,
   <|"tag" -> "a3", "file" -> "agents/c1-a3/scripts/a3-lib.wl", "runs" -> "a3-a, a3-b, a3-d",
     "stmts" -> {HoldComplete[lr8Dir = projDir <> "/work/route2e8/lr8"], HoldComplete[lrDir = projDir <> "/work/route2e8/s0/lr"],
       HoldComplete[inputShaOK = AllTrue[Values[inputFiles], sha[#[[1]]] === #[[2]] &]],
       HoldComplete[leviS[i_] := leviS[i] = Module[{dat = Get[inputFiles["levi" <> ToString[i]][[1]]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]]],
       tLeviRcub, HoldComplete[RR = Table[leviR[i], {i, 8}]], HoldComplete[RW = Table[Expand[RR[[i]] /. W3 -> 1/Ww], {i, 8}]]},
     "untranscribed" -> {"inputFiles"}, "loaderStmt" -> "leviS", "get" -> Hold[{RR[[3]], RW[[3]], Ww}]|>,
   <|"tag" -> "a4", "file" -> "agents/c1-a4/scripts/c1a4-lib.wl", "runs" -> "c1a4-a, c1a4-b",
     "stmts" -> {HoldComplete[lrData = projDir <> "/work/route2e8/s0/lr/data"], HoldComplete[leviFile[i_] := lrData <> "/e8-levi-" <> ToString[i] <> ".m"],
       tLeviSdat, HoldComplete[grade0[f_] := Coefficient[f, gradeTag, 0]],
       HoldComplete[RU[i_] := RU[i] = Expand[Expand[(leviS[i] - grade0[leviS[i]]) /. gradeTag -> 1] /. W3 -> 1/Uu]]},
     "untranscribed" -> {}, "loaderStmt" -> "leviS", "get" -> Hold[{Expand[RU[3] /. Uu -> 1/W3], RU[3], Uu}]|>,
   <|"tag" -> "pre", "file" -> "agents/c1-pre/c1pre8-lib.wl", "runs" -> "steps156-a",
     "stmts" -> {HoldComplete[needSha[f_, h_, what_] := Module[{hh = sha[f]}, If[! chk["input " <> what <> " " <> FileNameTake[f] <> " is the recorded file (sha256 " <> StringTake[h, 16] <> "...)", hh === h],
          Print["  found sha256 ", hh, ": STOP"]; summaryExit[]]]],
       HoldComplete[leviDir = projDir <> "/work/route2e8/s0/lr/data"], HoldComplete[leviFile[i_] := leviDir <> "/e8-levi-" <> ToString[i] <> ".m"],
       HoldComplete[leviS[i_] := leviS[i] = Module[{dat}, needSha[leviFile[i], leviSha[[i]], "Levi form S_" <> ToString[i]]; dat = Get[leviFile[i]];
          If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]]], tLeviRcub},
     "untranscribed" -> {"leviSha"}, "loaderStmt" -> "leviS", "get" -> Hold[{leviR[3], None, None}]|>};

section["A1  the frozen libraries: the statements that build R_3, parsed from the byte copies; where they read e8-levi-3.m"];
libHeld = Association[Table[L["tag"] -> heldStmts[vbIn <> L["file"]], {L, libs}]];
libSel = Association[Table[Module[{hs = libHeld[L["tag"]], names},
     names = Join[lhsName /@ L["stmts"], L["untranscribed"]];
     L["tag"] -> Select[hs, MemberQ[names, lhsName[#]] &]], {L, libs}]];
Do[Module[{hs = libHeld[L["tag"]], tr = L["stmts"], sel},
   chk["A1 " <> L["file"] <> ": the project root is set once, projDir = \"" <> Global`pkgOrigP <> "\"",
    stmtsNamed[hs, "projDir"] === With[{pkO = Global`pkgOrigP}, {HoldComplete[projDir = pkO]}]];   (* [pkg] pair vbind-projdir: the original path as data *)
   chk["A1 " <> L["file"] <> ": each loader name (" <> StringRiffle[Join[lhsName /@ tr, L["untranscribed"]], ", "] <> ") is assigned in exactly one top-level statement",
    AllTrue[Join[lhsName /@ tr, L["untranscribed"]], Length[stmtsNamed[hs, #]] == 1 &]];
   chk["A1 " <> L["file"] <> ": the transcribed loader statements are IDENTICAL (SameQ) to the parsed frozen statements",
    AllTrue[tr, Function[t, stmtsNamed[hs, lhsName[t]] === {t}]]];
   chk["A1 " <> L["file"] <> ": the library defines sha[f_] := IntegerString[FileHash[f, \"SHA256\"], 16, 64] (as this script)",
    stmtsNamed[hs, "sha"] === {HoldComplete[sha[f_] := IntegerString[FileHash[f, "SHA256"], 16, 64]]}]], {L, libs}];
ctrl["A1: a variant transcription (leviR without the grade-0 subtraction) is NOT identical to the frozen statement",
  stmtsNamed[libHeld["quint"], "leviR"] =!= {HoldComplete[leviR[i_] := leviR[i] = Expand[leviS[i] /. gradeTag -> 1]]}];

(* evaluate the selected statements in file order with projDir bound; returns the getter's value *)
runLib[L_, proj_] := (ClearAll @@ loaderNames; projDir = proj; Scan[ReleaseHold, libSel[L["tag"]]]; ReleaseHold[L["get"]]);
(* the path that the loader statement Gets for i = 3, with projDir as given (no file is read) *)
pathFor3[L_, proj_] := Module[{st = First[stmtsNamed[libHeld[L["tag"]], L["loaderStmt"]]], ga},
   ClearAll @@ loaderNames; projDir = proj;
   Scan[ReleaseHold, Select[libSel[L["tag"]], MemberQ[{"lrData", "lrDir", "lr8Dir", "leviDir", "leviFile", "inputFiles", "leviSha"}, lhsName[#]] &]];
   ga = getArgs[st]; If[Length[ga] != 1, $Failed, ReleaseHold[First[ga] /. HoldPattern[i] -> 3]]];
Do[Module[{p = pathFor3[L, Proot]},
   chk["A1 " <> L["tag"] <> " (" <> L["runs"] <> "): with the frozen projDir the loader Gets exactly P/work/route2e8/s0/lr/data/e8-levi-3.m", p === Pfile]], {L, libs}];
Module[{p},
  ClearAll @@ loaderNames; projDir = Proot; Scan[ReleaseHold, Select[libSel["cub"], lhsName[#] =!= "inputShaOK" && MemberQ[{"lr8Dir", "lrDir", "inputFiles"}, lhsName[#]] &]];
  chk["A1 cub-lib.wl: inputFiles[\"levi3\"] = {P/work/route2e8/s0/lr/data/e8-levi-3.m, f28d8e18...(full)}: the pin its run-time check B0/A1 compares", inputFiles["levi3"] === {Pfile, f28}];
  ClearAll @@ loaderNames; projDir = Proot; Scan[ReleaseHold, Select[libSel["a3"], MemberQ[{"lr8Dir", "lrDir", "inputFiles"}, lhsName[#]] &]];
  chk["A1 a3-lib.wl: inputFiles[\"levi3\"] = {P/work/route2e8/s0/lr/data/e8-levi-3.m, f28d8e18...(full)}", inputFiles["levi3"] === {Pfile, f28}];
  ClearAll @@ loaderNames; projDir = Proot; Scan[ReleaseHold, Select[libSel["pre"], lhsName[#] === "leviSha" &]];
  chk["A1 c1pre8-lib.wl: leviSha = the eight Levi pins, leviSha[[3]] = f28d8e18...(full) (checked by needSha BEFORE the Get)", leviSha === leviPins]];

section["A2  the twelve runs of record that load R_3: how each binds the sha256 of the file it read"];
runs = {
   {"c8n-a", "c1-node", "logs/c8n-a.log", "scripts/c8n-a.wls", "node", "NONE"},
   {"c8n-b", "c1-node", "logs/c8n-b.log", "scripts/c8n-b.wls", "node", "RECORDED"},
   {"cub-a", "c1-cub", "logs/cub-a.log", "scripts/cub-a.wls", "cub", "VERIFIED"},
   {"cub-b", "c1-cub", "logs/cub-b-t5.log", "scripts/cub-b.wls", "cub", "VERIFIED"},
   {"c1qi-a", "c1-quint", "logs/c1qi-a.log", "scripts/c1qi-a.wls", "quint", "NONE"},
   {"c1qi-b", "c1-quint", "logs/c1qi-b-t5.log", "scripts/c1qi-b.wls", "quint", "RECORDED"},
   {"a3-a", "c1-a3", "logs/a3-a.log", "scripts/a3-a.wls", "a3", "VERIFIED"},
   {"a3-b", "c1-a3", "logs/a3-b-t5.log", "scripts/a3-b.wls", "a3", "VERIFIED"},
   {"a3-d", "c1-a3", "logs/a3-d.log", "scripts/a3-d.wls", "a3", "NONE"},
   {"c1a4-a", "c1-a4", "logs/c1a4-a.log", "scripts/c1a4-a.wls", "a4", "VERIFIED"},
   {"c1a4-b", "c1-a4", "logs/c1a4-b.log", "scripts/c1a4-b.wls", "a4", "RECORDED"},
   {"steps156-a", "c1-pre", "logs/steps156-a.log", "steps156-a.wls", "pre", "VERIFIED"}};
libOf = Association[Table[L["tag"] -> L, {L, libs}]];
extraNames = <|"node" -> {"crOf", "RWvars"}, "cub" -> {"RWcr", "RWvars"}, "quint" -> {"rRules", "allV"}, "a3" -> {"RWcr", "RWvars"}, "a4" -> {"allVars"}, "pre" -> {}|>;
relevantNames[tag_] := Join[lhsName /@ libOf[tag]["stmts"], libOf[tag]["untranscribed"], {"projDir"}, extraNames[tag]];
libFileOf = <|"node" -> "c8n-lib.wl", "cub" -> "cub-lib.wl", "quint" -> "c1qi-lib.wl", "a3" -> "a3-lib.wl", "a4" -> "c1a4-lib.wl", "pre" -> "c1pre8-lib.wl"|>;
monNum = <|"Jan" -> 1, "Feb" -> 2, "Mar" -> 3, "Apr" -> 4, "May" -> 5, "Jun" -> 6, "Jul" -> 7, "Aug" -> 8, "Sep" -> 9, "Oct" -> 10, "Nov" -> 11, "Dec" -> 12|>;
runStart[ls_, nm_] := Module[{h = Select[ls, StringStartsQ[#, nm <> ".wls "] &], c},
   If[h === {}, $Failed, c = StringCases[First[h], RegularExpression["(\\d+) (\\w{3}) (\\d{4}) (\\d\\d):(\\d\\d):(\\d\\d)"] -> {"$1", "$2", "$3", "$4", "$5", "$6"}];
    If[c === {}, $Failed, AbsoluteTime[{ToExpression[c[[1, 3]]], monNum[c[[1, 2]]], ToExpression[c[[1, 1]]], ToExpression[c[[1, 4]]], ToExpression[c[[1, 5]]], ToExpression[c[[1, 6]]]}]]]];
logPassesOK[ls_] := Module[{nb = Select[ls, StringTrim[#] =!= "" &]}, nb =!= {} && Last[nb] === "ALL CHECKS PASSED" && NoneTrue[ls, StringStartsQ[#, "FAIL"] &]];
recLevi3[file_] := Module[{e = Global`pkgGet[file] //. a_Association :> Normal[a]},
   Join[Cases[e, HoldPattern[Rule[k_String /; StringEndsQ[k, "e8-levi-3.m"], v_String]] :> v, {0, Infinity}], Cases[e, {_String, "e8-levi-3.m", v_String} :> v, {0, Infinity}]]];
pModified = AbsoluteTime[Global`pkgFileDate[Pfile, "Modification"]];
Print["  P/work/route2e8/s0/lr/data/e8-levi-3.m last modified ", DateString[pModified], " (FileDate)"];
runTimes = {};
Do[Module[{nm = r[[1]], ag = r[[2]], ls = readLines[vbIn <> "agents/" <> r[[2]] <> "/" <> r[[3]]], sc = vbIn <> "agents/" <> r[[2]] <> "/" <> r[[4]], hs, txt, t0r, kind = r[[6]]},
   hs = heldStmts[sc]; txt = StringJoin[Riffle[ls, "\n"]];
   t0r = runStart[ls, nm]; AppendTo[runTimes, {nm, kind, t0r}];
   chk["A2 " <> nm <> ": its log of record passes (header names " <> nm <> ".wls, no FAIL line, last line ALL CHECKS PASSED)", NumberQ[t0r] && logPassesOK[ls]];
   chk["A2 " <> nm <> ": the script loads " <> libFileOf[r[[5]]] <> " and assigns none of that library's loader names (" <> StringRiffle[relevantNames[r[[5]]], ", "] <> ")",
    StringContainsQ[Global`pkgImport[sc, "Text"], libFileOf[r[[5]]]] && Intersection[allAssigned[hs], relevantNames[r[[5]]]] === {}];
   evid["A2 " <> nm <> ": e8-levi-3.m was last modified (" <> DateString[pModified] <> ") before the run started (" <> If[NumberQ[t0r], DateString[t0r], "?"] <> ")", NumberQ[t0r] && pModified < t0r];
   Switch[kind,
    "NONE",
     chk["A2 " <> nm <> " [NONE]: the run neither checks nor records the sha256 of e8-levi-3.m (no sha256 of a Levi path in its script, no f28d8e18 in its log)",
      FreeQ[shaArgs[hs], s_String /; StringContainsQ[s, "levi"]] && FreeQ[shaArgs[hs], leviFile | lrData | lrDir | leviDir] && ! StringContainsQ[txt, "f28d8e18"]];
     Print["  (information) ", nm, " refers to the R_i through: ",
      Intersection[Union @@ (refNames /@ hs), {"RR", "RW", "RWcr", "leviR", "leviS", "Rmaj", "Rnum", "RU", "Rpoly", "rRules", "crOf"}]],
    "RECORDED",
     Module[{la = First[getArgs[First[stmtsNamed[libHeld[r[[5]]], Switch[r[[5]], "node", "leviDat", _, "leviS"]]]]]},
      chk["A2 " <> nm <> " [RECORDED]: the sha256 it records is computed (sha[...]) from the SAME path expression the frozen loader Gets: " <> ToString[InputForm[la]],
       MemberQ[shaArgs[hs], la]]],
    "VERIFIED", Null];
   Switch[nm,
    "c8n-b", chk["A2 c8n-b: its log prints P/work/route2e8/s0/lr/data/e8-levi-3.m -> f28d8e18...(full sha256)",
      AnyTrue[ls, StringStartsQ[#, "  inputs sha256: "] && StringContainsQ[#, "P/work/route2e8/s0/lr/data/e8-levi-3.m -> " <> f28] &]],
    "c1qi-b", chk["A2 c1qi-b: its log prints e8-levi-3.m -> f28d8e18...(full sha256)",
      AnyTrue[ls, StringStartsQ[#, "  sha256 of the inputs: "] && StringContainsQ[#, "e8-levi-3.m -> " <> f28] &]],
    "c1a4-b", Null,
    "cub-a" | "a3-a", (chk["A2 " <> nm <> " [VERIFIED]: log line PASS  A1: sha256 of e8-levi-3.m = f28d8e18..; the script compares sha[inputFiles[k][[1]]] === inputFiles[k][[2]] for every input",
       MemberQ[ls, "PASS  A1: sha256 of e8-levi-3.m = f28d8e18.. (as recorded in LR8/a1/REPORT.txt)"] &&
        ! FreeQ[hs, HoldPattern[sha[inputFiles[k][[1]]] === inputFiles[k][[2]]]]]),
    "cub-b" | "a3-b", chk["A2 " <> nm <> " [VERIFIED]: log line PASS  B0: the inputs have the sha256 recorded by LR8/a1 (...); the script's B0 check is chk[..., inputShaOK]",
      MemberQ[ls, "PASS  B0: the inputs have the sha256 recorded by LR8/a1 (group data, Levi forms 1..8, corner table)"] &&
       ! FreeQ[hs, HoldPattern[chk["B0: the inputs have the sha256 recorded by LR8/a1 (group data, Levi forms 1..8, corner table)", inputShaOK]]]],
    "c1a4-a", Module[{arch = Cases[hs, HoldPattern[leviShaArch = l_List] :> l, {0, Infinity}]},
      chk["A2 c1a4-a [VERIFIED]: leviSha = Table[sha[leviFile[i]], {i, 8}] is compared with leviShaArch (third entry f28d8e18...(full)); its log prints f28d8e189a2640ed as the third and PASS  A1",
       Length[arch] == 1 && arch[[1]] === leviPins && ! FreeQ[hs, HoldPattern[leviSha = Table[sha[leviFile[i]], {i, 8}]]] &&
        ! FreeQ[hs, HoldPattern[achk[_, leviSha === leviShaArch]]] &&
        AnyTrue[ls, StringStartsQ[#, "  sha256 of e8-levi-1..8.m: "] && StringContainsQ[#, "4cd6d009abc41438, f28d8e189a2640ed, f87586e3db673273"] &] &&
        MemberQ[ls, "PASS  A1: the eight Levi files are byte-identical to the ones LR8/a1 and LR8/a4d used (sha256 as archived in LR8/a1/REPORT.txt section 1)"]]],
    "steps156-a", chk["A2 steps156-a [VERIFIED]: log line PASS  input Levi form S_3 e8-levi-3.m is the recorded file (sha256 f28d8e189a2640ed...) (needSha, before the Get)",
      MemberQ[ls, "PASS  input Levi form S_3 e8-levi-3.m is the recorded file (sha256 f28d8e189a2640ed...)"]],
    "a3-d", chk["A2 a3-d [NONE, unused]: a3-d loads a3-lib.wl (which builds RR at load time) but none of its statements refers to R_i (RR, RW, RWcr, leviR, leviS, Rmaj, Rnum)",
      Intersection[Union @@ (refNames /@ hs), {"RR", "RW", "RWcr", "leviR", "leviS", "Rmaj", "Rnum", "RU", "Rpoly", "rRules"}] === {}],
    _, Null]], {r, runs}];
ctrl["A2: the NONE test sees a printed sha256: applied to c8n-b.log (which prints f28d8e18) it reports a sha256 line",
  StringContainsQ[StringJoin[Riffle[readLines[vbIn <> "agents/c1-node/logs/c8n-b.log"], "\n"]], "f28d8e18"]];
ctrl["A2: the passing-log test rejects a log whose last line is SOME CHECKS FAILED (the Stanage control log)", ! logPassesOK[readLines[vbIn <> "bundle/logs/levi-S3-ctl.log"]]];
Do[Module[{rec = recLevi3[vbIn <> "agents/" <> e]},
   chk["A2 the file of record " <> e <> " records e8-levi-3.m -> f28d8e18...(full sha256) and nothing else for that file", Length[rec] >= 1 && Union[rec] === {f28}]],
  {e, {"c1-node/data/enc-Cminus.m", "c1-node/data/enc-Cplus.m", "c1-cub/data/enc-E2E1.m", "c1-cub/data/enc-p1.m", "c1-cub/data/enc-p8.m",
    "c1-quint/data/enc-E4E5.m", "c1-quint/data/enc-E5E6.m", "c1-a3/data/enc-E6E7.m", "c1-a4/data/enc-p7.m"}}];
ctrl["A2: the record extraction sees a different sha256 (enc-p7.m with f28d8e18 replaced by v-att's tamper a845da9e...)",
  Module[{e = Global`pkgGet[vbIn <> "agents/c1-a4/data/enc-p7.m"] /. f28 -> "a845da9e10bcd44328f515d8dea10438ddf8443282d56a8fd1513ae7e0f025f6", tmp = vbCtl <> "enc-p7-altered-record.m"},
   If[! Global`pkgDirectoryQ[vbCtl], Global`pkgCreateDirectory[vbCtl]]; Global`pkgPut[e, tmp]; Union[recLevi3[tmp]] =!= {f28}]];
ctrl["A2: the date evidence can fail (a run start of 1 Oct 2026 is not after the file's modification)", ! (pModified < AbsoluteTime[{2026, 10, 1, 0, 0, 0}])];
Print["  run starts (kind): ", Map[#[[1]] <> " " <> #[[2]] <> " " <> If[NumberQ[#[[3]]], DateString[#[[3]], {"Hour", ":", "Minute", ":", "Second"}], "?"] &, SortBy[runTimes, Last]]];

section["B1  the R_3 of the identity levi-S3 proved: the bundle's e8-levi-3.m loaded by levi-S3's OWN statements (parsed from levi-S3.wls cbd952ba)"];
hsS3 = heldStmts[vbIn <> "bundle/tasks/levi-S3/levi-S3.wls"];
s3Loader = {HoldComplete[leviFile = dataDir <> "/e8-levi-" <> ToString[orbit] <> ".m"], HoldComplete[dat = Get[leviFile]], HoldComplete[S = Expand[dat["S"] /. gradeTag -> 1]],
   HoldComplete[Se = Expand[S]], HoldComplete[mons = If[Head[Se] === Plus, List @@ Se, {Se}]], HoldComplete[nMon = Length[mons]], HoldComplete[monHash = Hash[mons, "SHA256"]]};
chk["B1: levi-S3.wls's statements building the expanded s_3 + R_3 (leviFile, dat, S, Se, mons, nMon, monHash) are IDENTICAL to the transcription, each assigned once",
  AllTrue[s3Loader, Function[t, stmtsNamed[hsS3, lhsName[t]] === {t}]]];
pureData[file_] := Module[{h = Global`pkgImport[file, {"Package", "HeldExpressions"}]},
   Length[h] == 1 && MatchQ[h[[1]], HoldComplete[_Association]] &&
    SubsetQ[{"aS", "Association", "bS", "gradeTag", "gS", "HoldComplete", "List", "Plus", "Power", "Qv", "Rule", "Times", "W3"}, refNames[h[[1]]]]];
chk["B1: the bundle's e8-levi-3.m and the byte copy of P's are pure data (one Association; symbols only aS, bS, gS, Qv, W3, gradeTag and arithmetic): Get cannot assign anything",
  pureData[vbIn <> "bundle/tasks/levi-S3/data/e8-levi-3.m"] && pureData[vbMirror <> "/work/route2e8/s0/lr/data/e8-levi-3.m"]];
s3Log = readLines[vbIn <> "bundle/logs/levi-S3.log"];
stanageMonHash = Module[{l = Select[s3Log, StringStartsQ[#, "  S_3: 12134 monomials (s_i + R_i), total swell 59082082 generated terms; monomial-list hash "] &]},
   If[Length[l] == 1, First[StringCases[l[[1]], RegularExpression["monomial-list hash ([0-9a-f]{64})"] -> "$1"]], $Failed]];
Print["  the Stanage log's monomial-list hash: ", stanageMonHash];
loadS3way[dir_] := (ClearAll["leviFile", "dat", "S", "Se", "mons", "nMon", "monHash"]; dataDir = dir; orbit = 3; Scan[ReleaseHold, s3Loader];
   <|"i" -> dat["i"], "grade0" -> Coefficient[dat["S"], gradeTag, 0], "R3" -> Expand[S - W3], "nMon" -> nMon, "monHash" -> IntegerString[monHash, 16, 64], "sha" -> sha[leviFile]|>);
B = loadS3way[vbIn <> "bundle/tasks/levi-S3/data"];
R3proved = B["R3"];
chk["B1: the file is the form of S_3 (key i = 3) with grade-0 part EXACTLY W3: s_3 = w3 (leviToW sends W3 -> wv[3])", B["i"] === 3 && B["grade0"] === W3];
chk["B1: 12134 terms of the expanded s_3 + R_3 (as the Stanage log), so R_3 := (s_3 + R_3) - W3 has 12133 terms and no gradeTag",
  B["nMon"] == 12134 && Length[R3proved] == 12133 && FreeQ[R3proved, gradeTag]];
chk["B1: the monomial-list hash of this 13.0 load equals the hash printed by the Stanage run (13.2.1): " <> ToString[stanageMonHash] <>
   " -- the expression levi-S3 expanded on Stanage is the one loaded here", StringQ[stanageMonHash] && B["monHash"] === stanageMonHash];
ClearAll["dat", "S", "Se", "mons"];

section["B2  every frozen loader, on the byte copy of the file its runs read, builds EXACTLY that R_3"];
rec = Association[];
Do[Module[{res, R3, R3W, var, h},
   res = runLib[L, vbMirror]; {R3, R3W, var} = res;
   If[MemberQ[{"cub", "a3"}, L["tag"]],
    chk["B2 " <> L["tag"] <> ": the frozen run-time input check inputShaOK holds on the byte-copy mirror (all ten pinned inputs)", inputShaOK === True]];
   chk["B2 " <> L["tag"] <> " (" <> L["runs"] <> "): R_3 from the frozen loader is IDENTICAL to the proved R_3: SameQ, and Expand of the difference is 0" <>
     If[L["tag"] === "a4", " (RU[3] with Uu -> 1/W3)", ""], SameQ[R3, R3proved] && Expand[R3 - R3proved] === 0];
   If[R3W =!= None,
    chk["B2 " <> L["tag"] <> ": the form the corner code uses, R_3 with W3 -> 1/" <> ToString[var] <> ", is IDENTICAL to Expand[R3proved /. W3 -> 1/" <> ToString[var] <> "]",
     SameQ[R3W, Expand[R3proved /. W3 -> 1/var]]]];
   h = IntegerString[Hash[List @@ Expand[W3 + R3], "SHA256"], 16, 64];
   chk["B2 " <> L["tag"] <> ": the term list of W3 + R_3 (this loader) has the Stanage monomial-list hash " <> StringTake[ToString[stanageMonHash], 16] <> "...", h === stanageMonHash];
   rec[L["tag"]] = Length[R3]], {L, libs}];
Print["  R_3 term counts by loader: ", rec];

section["B3  CONTROLS: copies of e8-levi-3.m with ONE coefficient of R_3 altered are detected by every loader comparison; s_3 and pure-data controls"];
cpOver[src_, dst_] := (If[Global`pkgFileExistsQ[dst], Global`pkgDeleteFile[dst]]; Global`pkgCopyFile[src, dst]);   (* only inside v-bind/controls *)
mkMirror[name_, alter_] := Module[{dst = vbCtl <> name, str, new},
   Scan[(If[! Global`pkgDirectoryQ[#], Global`pkgCreateDirectory[#, CreateIntermediateDirectories -> True]]) &,
    {dst <> "/work/route2e8/s0/lr/data", dst <> "/scripts/data/e8", dst <> "/work/route2e8/lr8/a1"}];
   Do[cpOver[vbMirror <> "/work/route2e8/s0/lr/data/e8-levi-" <> ToString[k] <> ".m", dst <> "/work/route2e8/s0/lr/data/e8-levi-" <> ToString[k] <> ".m"], {k, {1, 2, 4, 5, 6, 7, 8}}];
   cpOver[vbMirror <> "/scripts/data/e8/e8-group-data.m", dst <> "/scripts/data/e8/e8-group-data.m"];
   cpOver[vbMirror <> "/work/route2e8/lr8/a1/e8-corners.m", dst <> "/work/route2e8/lr8/a1/e8-corners.m"];
   str = Global`pkgReadString[vbMirror <> "/work/route2e8/s0/lr/data/e8-levi-3.m"];
   If[StringCount[str, alter[[1]]] =!= 1, $Failed,
    new = StringReplace[str, alter[[1]] -> alter[[2]]];
    Module[{s = Global`pkgOpenWrite[dst <> "/work/route2e8/s0/lr/data/e8-levi-3.m", BinaryFormat -> True]}, WriteString[s, new]; Close[s]]; dst]];
alters = {
   {"K1", {"   6*gradeTag^2*aS[1]*bS[3]*Qv[2]*Qv[3]^2*Qv[4]*Qv[8] + ", "   7*gradeTag^2*aS[1]*bS[3]*Qv[2]*Qv[3]^2*Qv[4]*Qv[8] + "},
    -aS[1]*bS[3]*Qv[2]*Qv[3]^2*Qv[4]*Qv[8], "the grade-2 term -6 a1 b3 Q2 Q3^2 Q4 Q8 -> -7 a1 b3 Q2 Q3^2 Q4 Q8"},
   {"K2", {"(18*gradeTag^56*aS[2]^2*bS[4]*Qv[1]^18*Qv[2]^36*Qv[3]^56*", "(19*gradeTag^56*aS[2]^2*bS[4]*Qv[1]^18*Qv[2]^36*Qv[3]^56*"},
    aS[2]^2*bS[4]*Qv[1]^18*Qv[2]^36*Qv[3]^56*Qv[4]^44*Qv[5]^33*Qv[6]^22*Qv[7]^11*Qv[8]^28/W3^3, "the grade-56 term 18 a2^2 b4 Q^.../w3^3 -> 19 a2^2 b4 Q^.../w3^3"}};
Do[Module[{nm = K[[1]], dst = mkMirror[K[[1]], K[[2]]], BK, dif},
   chk["B3 " <> nm <> ": the altered copy was built (the replaced substring occurs exactly once): " <> K[[4]], StringQ[dst]];
   If[StringQ[dst],
    BK = loadS3way[dst <> "/work/route2e8/s0/lr/data"]; dif = Expand[BK["R3"] - R3proved];
    chk["B3 " <> nm <> ": the alteration changes exactly that one coefficient by one (difference = " <> ToString[InputForm[K[[3]]]] <> ")", dif === K[[3]]];
    ctrl["B3 " <> nm <> ": levi-S3's own input check would refuse the copy (sha256 differs from f28d8e18)", BK["sha"] =!= f28];
    ctrl["B3 " <> nm <> ": the monomial-list hash of the altered copy differs from the Stanage hash", BK["monHash"] =!= stanageMonHash];
    Do[Module[{res, ok},
       vbInControl = True; vbCtlChecks = {};
       res = Catch[runLib[L, dst], "vbStop"];
       vbInControl = False;
       If[res === "stopped by needSha",
        ctrl["B3 " <> nm <> " " <> L["tag"] <> ": the frozen loader REFUSES the altered copy (needSha: sha256 mismatch, the run would stop)",
         MatchQ[vbCtlChecks, {{_String, False}}]],
        ok = SameQ[res[[1]], R3proved] || Expand[res[[1]] - R3proved] === 0;
        If[MemberQ[{"cub", "a3"}, L["tag"]], ctrl["B3 " <> nm <> " " <> L["tag"] <> ": the frozen run-time check inputShaOK is False on the altered mirror", inputShaOK === False]];
        ctrl["B3 " <> nm <> " " <> L["tag"] <> ": R_3 from the frozen loader on the altered copy is NOT identical to the proved R_3", ! ok]]], {L, libs}]]], {K, alters}];
Module[{dst = vbCtl <> "K3", str, s, g0},
  If[! Global`pkgDirectoryQ[dst], Global`pkgCreateDirectory[dst]];
  str = Global`pkgReadString[vbMirror <> "/work/route2e8/s0/lr/data/e8-levi-3.m"];
  chk["B3 K3: the s_3 control copy is built (\"S\" -> W3 + occurs once; replaced by \"S\" -> 2*W3 + )", StringCount[str, "\"S\" -> W3 + "] === 1];
  s = Global`pkgOpenWrite[dst <> "/e8-levi-3.m", BinaryFormat -> True]; WriteString[s, StringReplace[str, "\"S\" -> W3 + " -> "\"S\" -> 2*W3 + "]]; Close[s];
  g0 = loadS3way[dst];
  ctrl["B3 K3: with s_3 altered (2 W3) the grade-0 check s_3 = W3 fails", g0["grade0"] =!= W3];
  ctrl["B3 K3: with s_3 altered the monomial-list hash differs from the Stanage hash", g0["monHash"] =!= stanageMonHash]];
Module[{dst = vbCtl <> "K4", str, s},
  If[! Global`pkgDirectoryQ[dst], Global`pkgCreateDirectory[dst]];
  str = Global`pkgReadString[vbMirror <> "/work/route2e8/s0/lr/data/e8-levi-3.m"];
  s = Global`pkgOpenWrite[dst <> "/e8-levi-3.m", BinaryFormat -> True]; WriteString[s, "Cart = IdentityMatrix[8];\r\n" <> str]; Close[s];
  ctrl["B3 K4: a copy with an assignment (Cart = IdentityMatrix[8]) prepended is NOT pure data", ! pureData[dst <> "/e8-levi-3.m"]]];
ClearAll["dat", "S", "Se", "mons"];

section["C1  the statement proved: levi-S3's arm map, orbit generator and orbit sum are those of LR8/a1 and of Step 1 (c1pre8-lib)"];
hsA1 = heldStmts[vbIn <> "Pmirror/work/route2e8/lr8/a1/scripts/a1-lib.wl"];
hsPre = libHeld["pre"];
Do[chk["C1: levi-S3.wls's " <> n <> " is IDENTICAL (parsed, SameQ) to a1-lib.wl's (0e36b587, the script of the seven proved identities i != 3)",
   Length[stmtsNamed[hsS3, n]] == 1 && stmtsNamed[hsS3, n] === stmtsNamed[hsA1, n]], {n, {"orbitRoot", "eW", "fW", "gW", "leviToW", "SofQwSym"}}];
Do[chk["C1: levi-S3.wls's " <> n <> " is IDENTICAL to c1pre8-lib.wl's (28ebb81a, the library of Step 1, steps156-a A0 and A3)",
   stmtsNamed[hsS3, n] === stmtsNamed[hsPre, n]], {n, {"orbitRoot", "eW", "fW", "gW", "leviToW"}}];
Scan[ReleaseHold, Join @@ (stmtsNamed[hsS3, #] & /@ {"eW", "fW", "gW", "leviToW"})];
Module[{a1w, a2w, b1w, b2w, b3w, b4w, gw, mu},
  {a1w, a2w, b1w, b2w, b3w, b4w, gw} = {aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS} /. leviToW;
  chk["C1 Vieta (Step 1 (1), c1-pre REPORT section 1) with levi-S3's map: prod (mu - e_i) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3",
   Expand[Times @@ (mu - eW) - (mu^3 - a1w mu^2 + Qv[1] a2w mu - Qv[1]^2 Qv[2] wv[3])] === 0];
  chk["C1 Vieta: prod (mu - f_i) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3",
   Expand[Times @@ (mu - fW) - (mu^5 - b1w mu^4 + Qv[7] b2w mu^3 - Qv[7]^2 Qv[6] b3w mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] b4w mu - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] wv[3])] === 0];
  chk["C1 Vieta: prod (mu - g_i) = mu^2 - g mu + Q8 w3, and W3 -> wv[3] (s_3 = w3 is the variable w_3)",
   Expand[Times @@ (mu - gW) - (mu^2 - gw mu + Qv[8] wv[3])] === 0 && (W3 /. leviToW) === wv[3]];
  ctrl["C1 Vieta: with a2 = e_2(e) (the 1/Q1 normalisation dropped) the cubic identity fails",
   Expand[Times @@ (mu - eW) - (mu^3 - a1w mu^2 + Qv[1] SymmetricPolynomial[2, eW] mu - Qv[1]^2 Qv[2] wv[3])] =!= 0]];

section["C2  the orbit side: group data -> Cart, fw -> orbitRoot[3] = W(E8) omega_3 -> SofQwSym = S_3(Q, w) of Step 1"];
s3Group = {HoldComplete[groupFile = dataDir <> "/e8-group-data.m"], HoldComplete[gd8 = Get[groupFile]], HoldComplete[Cart = "Cart" /. gd8], HoldComplete[fw = Inverse[Cart]],
   HoldComplete[QQ = Array[Qv, 8]]};
chk["C2: levi-S3.wls's statements groupFile, gd8, Cart, fw, QQ are IDENTICAL to the transcription", AllTrue[s3Group, Function[t, stmtsNamed[hsS3, lhsName[t]] === {t}]]];
dataDir = vbIn <> "bundle/tasks/levi-S3/data"; orbit = 3;
Scan[ReleaseHold, s3Group];
Scan[ReleaseHold, Join @@ (stmtsNamed[hsS3, #] & /@ {"orbitRoot", "SofQwSym"})];
chk["C2: the group file read is the bundle's e8-group-data.m 4a106673 (the project's group data)", sha[groupFile] === groupPin];
Module[{adj = ConstantArray[0, {8, 8}]},
  Scan[(adj[[#[[1]], #[[2]]]] = 1; adj[[#[[2]], #[[1]]]] = 1) &, {{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}];
  chk["C2: Cart is the E8 Cartan matrix of the project labelling (chain 1-2-3-4-5-6-7, node 8 on 3), fw = Cart^-1 is integral (unimodular)",
   Cart === 2 IdentityMatrix[8] - adj && fw . Cart === IdentityMatrix[8] && MatrixQ[fw, IntegerQ]]];
orb3 = orbitRoot[3];
Module[{closed},
  closed[C_, k_] := Sort[C - Outer[Times, (C . Cart)[[All, k]], UnitVector[8, k]]] === Sort[C];
  chk["C2: orbitRoot[3] (levi-S3's code) has 483840 distinct integral weights (root coordinates) and contains omega_3 = fw[[3]]",
   Length[orb3] == 483840 && Length[Union[orb3]] == 483840 && MatrixQ[orb3, IntegerQ] && MemberQ[orb3, fw[[3]]]];
  chk["C2: it is closed under the eight simple reflections s_k(v) = v - (v . Cart)_k e_k, so it contains W omega_3; with |W omega_3| = |W(E8)|/|W(A2 x A4 x A1)| = 696729600/1440 = 483840 it IS W omega_3",
   AllTrue[Range[8], closed[orb3, #] &] && 696729600/(6*120*2) == 483840];
  ctrl["C2: with one weight moved (+ alpha_1) the closure test fails", ! AllTrue[Range[8], closed[ReplacePart[orb3, 1 -> orb3[[1]] + UnitVector[8, 1]], #] &]]];
vbS[i_, C_] := Total[Table[Product[Qv[k]^(fw[[i, k]] - C[[r, k]]), {k, 8}] Product[wv[j]^Sum[Cart[[j, l]] C[[r, l]], {l, 8}], {j, 8}], {r, Length[C]}]];
Do[Module[{o = orbitRoot[i]},
   chk["C2: SofQwSym[" <> ToString[i] <> ", orbitRoot[" <> ToString[i] <> "]] (levi-S3's code) = sum over W omega_i of Q^(omega_i - omega) w^(Cart . omega) (Step 1's S_i, independent code), " <>
     ToString[Length[o]] <> " weights", Expand[SofQwSym[i, o] - vbS[i, o]] === 0]], {i, {7, 1, 8}}];
chk["C2: normalisation: the term of omega = omega_3 is exactly wv[3] = w3 (= s_3), so S_3 = w3 + (terms of omega < omega_3)", SofQwSym[3, {fw[[3]]}] === wv[3]];
ctrl["C2: with the exponent omega - omega_i (sign flipped) the independent orbit sum differs (orbit of omega_7)",
  Module[{o = orbitRoot[7]}, Expand[SofQwSym[7, o] - Total[Table[Product[Qv[k]^(o[[r, k]] - fw[[7, k]]), {k, 8}] Product[wv[j]^Sum[Cart[[j, l]] o[[r, l]], {l, 8}], {j, 8}], {r, Length[o]}]]] =!= 0]];
ClearAll[orb3];

section["C3  non-circularity: in levi-S3.wls the orbit side is computed from the group data only (parsed dependency analysis)"];
orbitSide = {"groupFile", "gd8", "Cart", "fw", "QQ", "orbitRoot", "SofQwSym", "orbC", "rhs"};
leviSide = {"dat", "S", "Se", "mons", "nMon", "monHash", "lhs", "acc", "ex", "leviToW", "leviFile", "eW", "fW", "gW", "aS", "bS", "gS", "W3", "gradeTag",
   "blocks", "sws", "swTot", "mergeAcc", "nUse", "cumMon", "armCount", "swellOfMon", "armVarsSub", "armSyms", "armPart"};
asg = allAssigned[hsS3];
chk["C3: each orbit-side name (" <> StringRiffle[orbitSide, ", "] <> ") is assigned exactly once in levi-S3.wls (at any depth)",
  AllTrue[orbitSide, Count[asg, #] == 1 &]];
dependsOnLevi[h_] := Intersection[refNames[h], leviSide] =!= {};
chk["C3: no orbit-side statement refers to any Levi-side name (" <> StringRiffle[leviSide, ", "] <> ")",
  NoneTrue[Join @@ (stmtsNamed[hsS3, #] & /@ orbitSide), dependsOnLevi]];
chk["C3: orbC = orbitRoot[orbit] and rhs = SofQwSym[orbit, orbC]; the comparison is d = Expand[lhs - rhs], okI = d === 0, and the L2 checks are chk[..., okI] and chk[..., nT[lhs] == nT[rhs] == orbitSizes[[orbit]]]",
  stmtsNamed[hsS3, "orbC"] === {HoldComplete[orbC = orbitRoot[orbit]]} && stmtsNamed[hsS3, "rhs"] === {HoldComplete[rhs = SofQwSym[orbit, orbC]]} &&
   stmtsNamed[hsS3, "d"] === {HoldComplete[d = Expand[lhs - rhs]]} && stmtsNamed[hsS3, "okI"] === {HoldComplete[okI = d === 0]} &&
   ! FreeQ[hsS3, HoldPattern[chk[_, okI]]] && ! FreeQ[hsS3, HoldPattern[chk[_, nT[lhs] == nT[rhs] == orbitSizes[[orbit]]]]]];
chk["C3: the Levi side is the expansion ex = Expand[Total[mons[[idx]]] /. leviToW] accumulated into lhs, over every block (block 2 skipped only if control === \"skip\")",
  ! FreeQ[hsS3, HoldPattern[ex = Expand[Total[mons[[idx]]] /. leviToW]]] &&
   ! FreeQ[hsS3, HoldPattern[If[control === "skip" && b == 2, _, _]]]];
ctrl["C3: the presence test is not vacuous: a statement absent from levi-S3.wls (ex = Expand[Total[mons[[idx]]]], no leviToW) is not found",
  FreeQ[hsS3, HoldPattern[ex = Expand[Total[mons[[idx]]]]]]];
ctrl["C3: the dependency test flags a synthetic rhs = SofQwSym[orbit, orbC] + 0*mons[[1]]", dependsOnLevi[HoldComplete[rhs = SofQwSym[orbit, orbC] + 0*mons[[1]]]]];

section["D  the Stanage run: VERDICT, the passing log and result are ONE run of cbd952ba on f28d8e18; the control fails only on the two L2 lines"];
s3LogCrit[ls_] := <|
   "script" -> (Count[ls, l_ /; StringStartsQ[l, "  script "] && StringEndsQ[l, "sha256 " <> scriptPin]] == 1),
   "inLevi" -> MemberQ[ls, "PASS  input e8-levi-3.m is agent lr's file (sha256 f28d8e189a2640ed...)"],
   "inGroup" -> MemberQ[ls, "PASS  input e8-group-data.m is the project's file (sha256 4a1066735fd39e54...)"],
   "form" -> MemberQ[ls, "PASS  the Levi file is the form of S_3 (key i)"],
   "terms" -> MemberQ[ls, "PASS  the 12134 terms of the expanded s_3 + R_3 are monomials (free of Plus) and sum to it"],
   "args" -> (Count[ls, l_ /; StringStartsQ[l, "  args "] && StringContainsQ[l, "orbit 3, block 500"] && StringContainsQ[l, "stopAfter Infinity, limit Infinity, control none"]] == 1),
   "fresh" -> (MemberQ[ls, "  no valid checkpoint: starting from block 1"] && NoneTrue[ls, StringContainsQ[#, "RESUMED"] &]),
   "allBlocks" -> AnyTrue[ls, StringStartsQ[#, "  block 304/304: "] && StringContainsQ[#, "swell done 59082082,"] &],
   "orbit" -> (Count[ls, l_ /; StringStartsQ[l, "  orbit of omega_3: 483840 weights, orbit sum 483840 terms"]] == 1),
   "diff0" -> (Count[ls, l_ /; StringStartsQ[l, "  difference: 0  ("]] == 1),
   "L2a" -> MemberQ[ls, "PASS  the orbit of omega_3 has the orbit size 483840 and distinct weights"],
   "L2b" -> MemberQ[ls, "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)"],
   "L2c" -> MemberQ[ls, "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)"],
   "wrote" -> AnyTrue[ls, StringStartsQ[#, "  wrote "] && StringEndsQ[#, "/results/levi-S3/out/levi-S3-result.m"] &],
   "counts" -> (Count[ls, l_ /; StringStartsQ[l, "PASS  "]] == 7 && Count[ls, l_ /; StringStartsQ[l, "FAIL"]] == 0),
   "summary" -> AnyTrue[ls, StringStartsQ[#, "=== SUMMARY  checks: 7 passed, 0 failed;"] &],
   "last" -> (Last[Select[ls, StringTrim[#] =!= "" &]] === "ALL CHECKS PASSED"),
   "noControl" -> NoneTrue[ls, StringContainsQ[#, "CONTROL"] &]|>;
logHash = stanageMonHash;
logMachine = Module[{l = Select[s3Log, StringStartsQ[#, "levi-S3.wls "] &]}, If[Length[l] == 1, First[StringCases[l[[1]], RegularExpression["machine (\\S+)"] -> "$1"]], $Failed]];
logRunTime = Module[{l = Select[s3Log, StringStartsQ[#, "=== SUMMARY"] &]}, If[Length[l] == 1, ToExpression[First[StringCases[l[[1]], RegularExpression["run time ([0-9.]+) s"] -> "$1"]]], $Failed]];
s3ResCrit[r_] := AssociationQ[r] && <|"orbit" -> r["orbit"] === 3, "identity" -> r["identity"] === True, "control" -> r["control"] === "none",
     "counts" -> (r["monomials"] === 12134 && r["orbitTerms"] === 483840 && r["expandedTerms"] === 483840 && r["swell"] === 59082082),
     "shas" -> (r["leviSha"] === f28 && r["groupSha"] === groupPin && r["scriptSha"] === scriptPin),
     "sameRun" -> (r["monHash"] === logHash && r["machine"] === logMachine && NumberQ[logRunTime] && Round[r["secondsThisRun"], 0.1] == logRunTime && r["secondsEarlierRuns"] === 0)|>;
crit = s3LogCrit[s3Log];
Print["  log criteria: ", crit];
chk["D: the levi-S3 log (66eea9aa) is the passing S_3 run: script cbd952ba, inputs f28d8e18 and 4a106673, orbit 3 with no control/limit/stopAfter, ONE uninterrupted run (no resume), all 304 blocks (59082082 generated terms), orbit 483840, difference 0, the two PASS L2 lines, 7 PASS 0 FAIL, ALL CHECKS PASSED",
  AllTrue[Values[crit], TrueQ]];
res = Global`pkgGet[vbIn <> "bundle/results/levi-S3/out/levi-S3-result.m"];
rc = s3ResCrit[res];
Print["  result criteria: ", rc, ";  log machine ", logMachine, ", run time ", logRunTime, " s"];
chk["D: the result levi-S3-result.m (cd790280) records identity True, control none, 12134 monomials, 483840 orbit = expanded terms, swell 59082082, Levi f28d8e18, group 4a106673, script cbd952ba",
  AssociationQ[rc] && AllTrue[KeyDrop[rc, "sameRun"], TrueQ]];
chk["D: result and log are the SAME run: monHash = the log's hash, machine = the log's (" <> ToString[logMachine] <> "), secondsThisRun = the log's run time, no earlier runs",
  AssociationQ[rc] && TrueQ[rc["sameRun"]]];
Module[{v = Global`pkgImport[vbIn <> "bundle/results/VERDICT.txt", "Text"]},
  chk["D: VERDICT.txt starts VERIFIED and records the sha256 of exactly these result and log files (cd790280..., 66eea9aa...)",
   StringStartsQ[v, "VERIFIED"] && StringContainsQ[v, "levi-S3-result.m sha256 " <> resultPin] && StringContainsQ[v, "logs/levi-S3.log sha256 " <> logPin] &&
    sha[vbIn <> "bundle/results/levi-S3/out/levi-S3-result.m"] === resultPin && sha[vbIn <> "bundle/logs/levi-S3.log"] === logPin]];
ctlLog = readLines[vbIn <> "bundle/logs/levi-S3-ctl.log"];
ctlRes = Global`pkgGet[vbIn <> "bundle/results/levi-S3-ctl/out/levi-S3-result-CONTROL.m"];
chk["D control: the skipped-block control (same script, same input) fails ONLY on the two L2 lines: block 2 SKIPPED, FAIL lines = exactly the two L2 lines, the other 5 checks PASS, SOME CHECKS FAILED",
  Count[ctlLog, l_ /; StringStartsQ[l, "  script "] && StringEndsQ[l, "sha256 " <> scriptPin]] == 1 &&
   MemberQ[ctlLog, "  CONTROL: block 2 (monomials 205..344) deliberately SKIPPED"] &&
   Select[ctlLog, StringStartsQ[#, "FAIL"] &] === {"FAIL  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)  [CONTROL RUN: one block skipped; this check MUST FAIL]",
     "FAIL  L2: the expanded Levi form has exactly the orbit's terms (483840)  [CONTROL RUN: MUST FAIL]"} &&
   Select[ctlLog, StringStartsQ[#, "PASS"] &] === {"PASS  input e8-levi-3.m is agent lr's file (sha256 f28d8e189a2640ed...)", "PASS  input e8-group-data.m is the project's file (sha256 4a1066735fd39e54...)",
     "PASS  the Levi file is the form of S_3 (key i)", "PASS  the 12134 terms of the expanded s_3 + R_3 are monomials (free of Plus) and sum to it",
     "PASS  the orbit of omega_3 has the orbit size 483840 and distinct weights"} &&
   Last[Select[ctlLog, StringTrim[#] =!= "" &]] === "SOME CHECKS FAILED"];
chk["D control: its result records identity False, control skip, the same script, Levi, group sha256 and the same monomial-list hash",
  ctlRes["identity"] === False && ctlRes["control"] === "skip" && ctlRes["scriptSha"] === scriptPin && ctlRes["leviSha"] === f28 && ctlRes["groupSha"] === groupPin &&
   ctlRes["monHash"] === logHash];
ctrl["D: the log criteria reject the control log", ! AllTrue[Values[s3LogCrit[ctlLog]], TrueQ]];
ctrl["D: the log criteria reject the passing S_4 log (levi-S4.log)", ! AllTrue[Values[s3LogCrit[readLines[vbIn <> "bundle/logs/levi-S4.log"]]], TrueQ]];
ctrl["D: the result criteria reject the control result", Module[{c = s3ResCrit[ctlRes]}, ! (AssociationQ[c] && AllTrue[Values[c], TrueQ])]];

section["E  CONCLUSION"];
Print["  (A) all twelve runs of record that load R_3 read P/work/route2e8/s0/lr/data/e8-levi-3.m (path in the frozen libraries); sha256: VERIFIED in cub-a, cub-b, a3-a, a3-b,"];
Print["      c1a4-a, steps156-a; RECORDED (computed from the loaded path, = f28d8e18) in c8n-b, c1qi-b, c1a4-b; NONE in c8n-a, c1qi-a, a3-d (a3-d does not use R_3):"];
Print["      for these the file is f28d8e18 now and was last modified on 9 Oct, before every run (EVIDENCE).  Every frozen loader builds from those bytes EXACTLY the R_3 proved."];
Print["  (B) levi-S3 proves S_3(Q, w) = w3 + R_3 with Step 1's S_3, Step 1's arm map and s_3 = w3, the orbit side from the group data only; result and log are one passing run."];
realSummary[];
