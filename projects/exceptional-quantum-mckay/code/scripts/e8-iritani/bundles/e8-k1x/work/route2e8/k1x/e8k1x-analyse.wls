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
(* e8k1x-analyse.wls [TEST] : stage 3 of the EXACT Part K1 for E8 (2I) over K = Q(i, sqrt5): the clusters assembled, the tautological bundles,
   the McKay matrix M_K, and the Part K2 identity with the exact M_K.  The E8 port of e7k1x-analyse.wls (S8, S9) and e7k2x-identity.wls.
   Inputs: data/e8k1x-pattern-1..8.m (stage 2; each written only when all its checks passed), data/e8k1x-build.m (stage 1); read only from the
   project layout: work/eki/data/e8lg-fix.m, e8lg-frame.m (the K0 frame: kAt, kC, chiZ, chiX, Gamma_X, ch_X, Gamma_Z, ch_Z), e8lg-mkformula.m
   (the candidate), e8lg-clustersp.m (the F_p result, p = 1008001), e8lg-k2.m (LP, LW, LR, the closed form), e8lg-rays.m (Part B: chosen rays,
   iotaB); scripts/data/e8/e8-group-data.m; the E6 regression data work/e6i/data/e6lg-clusters.m, e6lg-fix.m, scripts/data/e6/e6-group-data.m.
   S7  assembly: every pattern file present and OK; seven isolated clusters, one at each isolated fixed point (V(I), Ito-Nakamura), with the tangent
       weights of e8lg-fix.m and the two Galois controls; the family on C (Pluecker degree, three special points) and its cell point; all
       distinct.  With LEMMA A (LEMMA-A-E8.txt: the C*-fixed locus of Z is C and seven isolated points) these are ALL the homogeneous clusters.
       The E6 regression of the tangent-weight formula.
   S8  localisation: [R_rho] in the basis (O(phi_1..8), O_Z), M_K EXACTLY; comparison with the candidate and with the F_p result (M_K and the
       fixed-point data); det M_K a unit; the classical limit (Gonzalez-Sprinberg - Verdier); the McKay isometry; controls.
       EVIDENCE (review k1x r1, MAJOR-3): the pattern tasks search the patterns PREDICTED from the candidate, so rows 1-8 of the localisation
       system (the fibre characters at the seven points, the ranks on C) equal the candidate's prediction BY CONSTRUCTION; what is established
       is that each predicted pattern is realised by a cluster verified EXACTLY at the predicted point (S7), which by Lemma A is the only
       homogeneous cluster there, so the predicted characters ARE the fibre characters.  Row 9 (the degree part on C, from the Pluecker
       degrees of the family) is the one row computed independently of the candidate.  "M_K = candidate" is ONE fact resting on these three
       inputs (the verified clusters, Lemma A, the computed row 9); the equality with the F_p result is a consistency check (the F_p run
       searched the same predicted patterns), except for the degree part, which both runs compute from the family.
   S9  the Part K2 identity B Gamma_X ch_X = A^{-1}_closed Gamma_Z ch_Z M_K (eklg-k2.wls S3) with the EXACT M_K, as rational functions of
       v = e^{i pi h/2} over Q(zeta_120), all 81 entries; controls; the hand reductions confirmed numerically (60 digits, three h).
   S10 minimal generators of the seven isolated clusters and of the cell point (degrees printed; the generators in the result file).
   TEST: no pattern files of the full run are needed: the fixed-point data are taken from the F_p result (stand-in, so that S8 and S9 run on
   real data) and the TEST pattern files present (data/e8k1x-pattern-<i>-test.m) are listed with their status.
   PARTIAL: a diagnostic of this script, not a result: S7 and S10 on the full pattern files that are present (some may be missing); S8 and S9
   are skipped and nothing is written.
   Output: data/e8k1x-result.m (TEST: data/e8k1x-result-test.m), written only when every check passed.  PASS/FAIL, controls, SUMMARY, exit 1
   on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e8k1x-lib.wl"];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine];
testMode = Length[args] >= 1 && StringTrim[args[[1]]] === "TEST";
partialMode = Length[args] >= 1 && StringTrim[args[[1]]] === "PARTIAL";   (* a diagnostic of S7 and S10 on the full pattern files present; writes nothing *)
outFile = dataDir <> If[testMode, "/e8k1x-result-test.m", "/e8k1x-result.m"];
If[! partialMode && Global`pkgFileExistsQ[outFile], Global`pkgDeleteFile[outFile]; Print["  removed the earlier ", outFile, " (this run rewrites it only if every check passes)"]];
Print["e8k1x-analyse.wls   ", DateString[], "   E8 (2I) Part K1 over K = Q(i, sqrt5), stage 3", If[testMode, "   TEST (fixed-point data from the F_p run as stand-in)", ""], ";  $Version ", $Version];
gd = Global`pkgGet[PROJ <> "/scripts/data/e8/e8-group-data.m"];
{irrNames, dims, nodeChar, Cart, ages, cyc} = {"irrNames", "dims", "nodeChar", "Cart", "ages", "cyclotomic"} /. gd;
ncl = 9; rk = 8; nG = 120;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-fix.m"]; {pts, wtsFix, cN} = {"pts", "weights", "cN"} /. fx;
fr = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-frame.m"];
{kAt, kC, chiZ, chiX, ptNames, GammaX, chXw, GammaZ, chZ, wts, Nw} = {"kAt", "kC", "chiZ", "chiX", "ptNames", "GammaX", "chXw", "GammaZ", "chZ", "wts", "Nw"} /. fr;
MKcand = "MK" /. Global`pkgGet[PROJ <> "/work/eki/data/e8lg-mkformula.m"];
fpData = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-clustersp.m"];
np = Length[pts];
chk["inputs: 7 isolated fixed points and C = E_3, the frame data for 9 classes, the candidate and the F_p McKay matrices 9 x 9, Q(zeta_120)",
  np == 7 && cN == 3 && Dimensions[kAt] == {7, 9} && Dimensions[MKcand] == {9, 9} && Dimensions["MK" /. fpData] == {9, 9} && Nw == 120];
adjE8 = Module[{a = ConstantArray[0, {9, 9}], iV = First[First[Position[irrNames, "2"]]]}, a[[1, iV]] = a[[iV, 1]] = 1;
   Do[If[i != j && Cart[[i, j]] == -1, a[[nodeChar[[i]], nodeChar[[j]]]] = 1], {i, 8}, {j, 8}]; a];
nodeOfIrr[a_] := Module[{p = Position[nodeChar, a]}, If[p === {}, 0, p[[1, 1]]]];
curvesOf[vi_] := Sort[DeleteCases[nodeOfIrr /@ Union[vi[[All, 2]]], 0]];
fmtV[vi_] := Table[{irrNames[[v[[2]]]], v[[1]]}, {v, vi}];
(* S10: minimal generators of the isolated clusters res["canon"] (indices res["isoIdx"]).  In degree d: P0 = the pivots of m I_(d-1) (reduced
   basis), P1 = the pivots of the reduced basis w_c of I_d; the rows w_c, c in P1 minus P0, are independent modulo m I_(d-1) (a nonzero
   combination leads at a position of P1 minus P0, every element of m I_(d-1) leads in P0) and there are dim I_d - dim m I_(d-1) of them: a
   minimal generating set (I_30 = R_30). *)
minGensSection[] := Module[{gensOf, polyOf, monic, pivOf, idxs = res["isoIdx"], mg},
   section["S10  minimal generators of the isolated clusters (in xx, yy; leading coefficient 1)"];
   polyOf[d_, vv_] := Sum[vv[[i + 1]] xx^(d - i) yy^i, {i, 0, d}];
   monic[vv_] := Module[{c = SelectFirst[vv, # =!= 0 &]}, Map[rd, vv finv[c]]];
   pivOf[row_] := First[FirstPosition[row, x_ /; x =!= 0, {0}, {1}, Heads -> False]];
   gensOf[cn_] := Module[{full = Append[cn, IdentityMatrix[31]]}, Table[Module[{base = If[d == 0 || full[[d]] === {}, {}, Join[Map[Append[#, 0] &, full[[d]]], Map[Prepend[#, 0] &, full[[d]]]]], p0},
        p0 = If[base === {}, {}, rrefK[base][[2]]];
        Map[polyOf[d, monic[#]] &, Select[full[[d + 1]], ! MemberQ[p0, pivOf[#]] &]]], {d, 0, 30}]];
   mg = Table[gensOf[res["canon"][[k]]], {k, Length[idxs]}];
   Do[Print["  ", ptNames[[idxs[[k]]]], ": ", Total[Length /@ mg[[k]]], " minimal generators of degrees ", Flatten[Table[ConstantArray[d, Length[mg[[k, d + 1]]]], {d, 0, 30}]]], {k, Length[idxs]}];
   chk["every degree of V(I) is a degree of a minimal generator (the isolated clusters " <> ToString[ptNames[[idxs]]] <> ")",
    idxs =!= {} && andAll[Table[SubsetQ[Flatten[Table[ConstantArray[d, Length[mg[[k, d + 1]]]], {d, 0, 30}]], res["V"][[k, All, 1]]], {k, Length[idxs]}]]];
   ctrl["the generator test is not vacuous: with I_d replaced by m I_(d-1) in the first V(I)-degree d = " <> ToString[res["V"][[1, 1, 1]]] <> " of the first cluster, d has no generator (the V(I) check would fail)",
    Module[{cn = res["canon"][[1]], dV = res["V"][[1, 1, 1]]}, cn[[dV + 1]] = rrefK[Join[Map[Append[#, 0] &, cn[[dV]]], Map[Prepend[#, 0] &, cn[[dV]]]]][[1]];
     gensOf[cn][[dV + 1]] === {} && Length[mg[[1, dV + 1]]] > 0]];
   res["minGens"] = Table[Flatten[mg[[k]]], {k, Length[idxs]}]];
degList[pat_, a_] := Flatten[Table[ConstantArray[k[[1]], pat[k]], {k, Select[Keys[pat], #[[2]] == a && pat[#] > 0 &]}]];
tangentChar[pt_, adjM_] := Module[{dd = Union[Keys[pt][[All, 1]]], nr = Length[adjM], vec},
   vec[d_] := Table[Lookup[pt, Key[{d, a}], 0], {a, nr}];
   Expand[1 + q^2 - q^2 Sum[q^(d - e) ((1 + q^-2) vec[d] . vec[e] - q^-1 vec[d] . adjM . vec[e]), {d, dd}, {e, dd}]]];
weightsOf[tc_] := Module[{e = Expand[tc q^60]}, If[! (PolynomialQ[e, q] && andAll[(IntegerQ[#] && # >= 0) & /@ CoefficientList[e, q]]), $Failed,
    Sort[Flatten[Table[ConstantArray[k - 60, Coefficient[e, q, k]], {k, 0, Exponent[e, q]}]]]]];

(* ============================== S7 ============================== *)
section["S7  assembly of the clusters" <> If[testMode, " (TEST: the TEST pattern files are listed; the fixed-point data come from the F_p run)", ""]];
res = <||>;
If[! testMode,
  Module[{files = Table[dataDir <> "/e8k1x-pattern-" <> ToString[i] <> ".m", {i, 8}], missing, P, labels, isoA, hashes},
   missing = Select[Range[8], ! Global`pkgFileExistsQ[files[[#]]] &]; avail = Complement[Range[8], missing];
   If[partialMode,
    Print["  PARTIAL (a diagnostic of this script on the pattern files present, not a result): present ", avail, ", missing ", missing];
    If[avail === {}, hardFail["PARTIAL: no pattern file present"]],
    chk["all eight pattern files are present (" <> If[missing === {}, "none missing", "MISSING: " <> ToString[missing]] <> ")", missing === {}];
    If[missing =!= {}, hardFail["the analysis needs all eight pattern files: resubmit the missing pattern tasks (submit.sh todo)"]]];
   P = Association[Table[i -> Association[Global`pkgGet[files[[i]]]], {i, avail}]];
   isoA = Select[avail, # <= np &];
   chk["every pattern file present is the result of a full (not TEST) run whose checks all passed (status OK)", andAll[Table[P[i]["status"] === "OK" && P[i]["test"] === False && P[i]["idx"] == i, {i, avail}]]];
   labels = Table[Module[{c = curvesOf[P[i]["V"]]}, First[Flatten[Position[Table[Sort[DeleteCases[pts[[p, 2]], 0]], {p, np}], c]], 0]], {i, isoA}];
   Print["  isolated clusters: ", Table[{ptNames[[i]], fmtV[P[i]["V"]], "tangent " <> ToString[P[i]["tangent"]], "Galois " <> ToString[P[i]["galois"]]}, {i, isoA}]];
   If[isoA =!= {},
    chk[If[partialMode, "the isolated clusters present: ", "seven isolated clusters: "] <> "ONE at each of the fixed points " <> ToString[ptNames[[isoA]]] <> " of e8lg-fix.m (its V(I) gives exactly the curves through the point)",
     labels === isoA];
    chk["their tangent weights are those of e8lg-fix.m", andAll[Table[P[i]["tangent"] === Sort[wtsFix[[i]]/nu], {i, isoA}]]];
    chk["both Galois controls hold for them (defined over Q(sqrt5); T_h(sigma(I)) = I)", andAll[Table[P[i]["galois"] === {True, True}, {i, isoA}]]]];
   If[MemberQ[avail, 8],
    chk["the curve C: one family (the cell A^1, Pluecker degree 1 in the slot (15, 6) only) and one cell point on C only; three special points C & E_2, C & E_4, C & E_8 in the cell",
     P[8]["pluecker"] === {{15, "6", 1}} && P[8]["cellPointV"] === {{15, nodeChar[[cN]], 1}} && Length[P[8]["special"]] == 3];
    Print["  special points of C (t, V(I)): ", Table[{s[[1]], fmtV[s[[2]]]}, {s, P[8]["special"]}]]];
   hashes = Join[Table[P[i]["hash"], {i, isoA}], If[MemberQ[avail, 8], {P[8]["cellPointHash"]}, {}]];
   chk["the isolated clusters present and the cell point are pairwise distinct (hashes of the reduced echelon bases)", DuplicateFreeQ[hashes]];
   res["isoIdx"] = isoA; res["V"] = Table[P[i]["V"], {i, isoA}]; res["canon"] = Table[P[i]["canon"], {i, isoA}];
   If[! partialMode,
    res["patterns"] = Table[P[i]["pattern"], {i, 8}]; res["tangent"] = Table[P[i]["tangent"], {i, np}]; res["special"] = P[8]["special"]; res["pluecker"] = P[8]["pluecker"];
    chAt = Table[Total[q^-degList[Association[P[p]["pattern"]], a]], {p, np}, {a, ncl}];
    chRankC = Table[Total[q^-degList[Association[P[8]["famPat"]], a]], {a, ncl}];
    chDegC = Table[Sum[q^-d P[8]["cDeg"][[d + 1, a]], {d, 0, Length[P[8]["cDeg"]] - 1}], {a, ncl}]]],
  (* TEST *)
  Module[{tf = Select[Table[dataDir <> "/e8k1x-pattern-" <> ToString[i] <> "-test.m", {i, 8}], FileExistsQ]},
   Print["  TEST pattern files present: ", FileNameTake /@ tf, ";  status: ", Table[("status" /. Global`pkgGet[f]), {f, tf}]];
   chk["(TEST) at least one TEST pattern file is present and every one present has status OK", tf =!= {} && andAll[Table[("status" /. Global`pkgGet[f]) === "OK", {f, tf}]]];
   chAt = "chAt" /. fpData; chRankC = "chRankC" /. fpData; chDegC = "chDegC" /. fpData;
   Print["SKIP  (TEST) the assembly checks of the eight full pattern files; the fixed-point data below are the F_p ones (stand-in)"]]];
(* E6 regression of the tangent formula (the formula used by the pattern tasks) *)
Module[{gd6 = Global`pkgGet[PROJ <> "/scripts/data/e6/e6-group-data.m"], cl6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-clusters.m"], fx6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-fix.m"],
   irr6, nc6, ct6, adj6, ch6, pat6, w6, iV, fam6},
  {irr6, nc6, ct6} = {"irrNames", "nodeChar", "Cart"} /. gd6; iV = First[First[Position[irr6, "2"]]];
  adj6 = ConstantArray[0, {7, 7}]; adj6[[1, iV]] = adj6[[iV, 1]] = 1; Do[If[i != j, adj6[[nc6[[i]], nc6[[j]]]] = -ct6[[i, j]]], {i, 6}, {j, 6}];
  ch6 = "chAt" /. cl6; w6 = "weights" /. fx6;
  pat6[chs_] := Association[Flatten[Table[Module[{e = Expand[chs[[a]] /. q -> 1/qq]}, Table[{d, a} -> Coefficient[e, qq, d], {d, Select[Range[0, 20], Coefficient[e, qq, #] > 0 &]}]], {a, 7}], 1]];
  fam6 = weightsOf[tangentChar[pat6["chRankC" /. cl6], adj6]];
  chk["regression: the tangent formula reproduces the E6 weights at the five isolated clusters (computed directly from Hom_R(I, R/I)^G by e6lg-clusters.wls) and {0, 2} on C",
   andAll[Table[weightsOf[tangentChar[pat6[ch6[[p]]], adj6]] === Sort[w6[[p]]/nu], {p, 5}]] && fam6 === {0, 2}]];
If[partialMode, minGensSection[]; Print["  PARTIAL: S8 (localisation) and S9 (the K2 identity) need all eight pattern files; nothing is written"]; finish[]];
Module[{twF = Table[weightsOf[tangentChar[Association[Flatten[Table[Module[{e = Expand[chAt[[p, a]] /. q -> 1/qq]}, Table[{d, a} -> Coefficient[e, qq, d], {d, Select[Range[0, 30], Coefficient[e, qq, #] > 0 &]}]], {a, ncl}], 1]], adjE8]], {p, np}]},
  Print["  tangent weights/nu from the fixed-point characters used below: ", twF];
  chk["the fixed-point characters used for the localisation give the tangent weights of e8lg-fix.m at the seven points", andAll[Table[twF[[p]] === Sort[wtsFix[[p]]/nu], {p, np}]]]];

(* ============================== S8 ============================== *)
section["S8  localisation: [R_rho] in the basis (O(phi_1..8), O_Z), the McKay matrix, comparisons"];
chk["every fibre of R_rho has rank dim rho (seven points and C); the trivial representation sits only in degree 0",
  andAll[Table[(chAt[[p, a]] /. q -> 1) == dims[[a]], {p, np}, {a, ncl}]] && andAll[Table[(chRankC[[a]] /. q -> 1) == dims[[a]], {a, ncl}]] && andAll[Table[chAt[[p, 1]] === 1, {p, np}]] && chRankC[[1]] === 1];
locMat = Join[Table[Table[q^kAt[[p, k]], {k, rk + 1}], {p, np}], {Table[q^kC[[k, 1]], {k, rk + 1}]}, {Table[kC[[k, 2]] q^kC[[k, 1]], {k, rk + 1}]}];
solveK[chP_, rkC_, dgC_] := Map[Together, LinearSolve[locMat, Join[chP, {rkC, dgC}]]];
chk["the localisation matrix (restrictions of O(phi_1..8), O_Z to the seven points and to C) is invertible over Q(q)", Together[Det[locMat]] =!= 0];
MK = Transpose[Table[solveK[chAt[[All, a]], chRankC[[a]], chDegC[[a]]], {a, ncl}]];
Print["  M_K (rows O(phi_1..8), O_Z; columns ", irrNames, "):"]; Do[Print["    ", MK[[i]]], {i, rk + 1}];
laurentQ[e_] := PolynomialQ[Expand[e q^80], q] && andAll[IntegerQ /@ CoefficientList[Expand[e q^80], q]];
chk["all 81 entries of M_K are Laurent polynomials in q with integer coefficients", andAll[Map[laurentQ, MK, {2}]]];
Print["  evidence: rows 1-8 of the localisation system (fibre characters at the seven points, ranks on C) are the patterns PREDICTED from the candidate",
  If[testMode, " (TEST: the F_p data, which were also searched as predicted patterns)", ", realised by the clusters verified EXACTLY at the predicted points in S7 (unique there by Lemma A)"],
  "; row 9, the degree part on C (Pluecker degrees of the family), is the one row computed independently of the candidate: chDegC = ", chDegC];
chk["(provenance: true BY CONSTRUCTION, not independent evidence) rows 1-8: the fibre characters at the seven points and the ranks on C are the candidate's prediction locMat[[1..8]] . MKcand, all 72 entries",
  Map[Together, Take[locMat, 8] . MKcand - Join[chAt, {chRankC}], {2}] === ConstantArray[0, {8, 9}]];
chk["(the one row independent of the candidate) row 9: the degree part on C computed from the family's Pluecker degrees equals the candidate's prediction locMat[[9]] . MKcand, all 9 entries",
  Map[Together, locMat[[9]] . MKcand - chDegC] === ConstantArray[0, 9]];
ctrl["the rows 1-8 comparison is not vacuous: the candidate with its entry [O(phi_3), 6] multiplied by q does not reproduce them",
  Module[{M2 = MKcand}, M2[[3, 9]] = q M2[[3, 9]]; Map[Together, Take[locMat, 8] . M2 - Join[chAt, {chRankC}], {2}] =!= ConstantArray[0, {8, 9}]]];
ctrl["the row-9 comparison is not vacuous: a degree part with deg R_6|_C doubled does not match the candidate's prediction",
  Map[Together, locMat[[9]] . MKcand - ReplacePart[chDegC, 9 -> 2 chDegC[[9]]]] =!= ConstantArray[0, 9]];
chk["M_K (the localisation of these fixed-point data) equals the CANDIDATE of eklg-mkformula.wls (e8lg-mkformula.m) EXACTLY, all 81 entries -- given the two lines above and det locMat != 0: the verified clusters at the predicted points (Lemma A) and the computed row 9 give M_K = candidate",
  Map[Together, MK - MKcand, {2}] === ConstantArray[0, {9, 9}]];
chk["M_K equals the F_p result of eklg-clustersp.wls (e8lg-clustersp.m, p = 1008001) EXACTLY (a consistency check: the F_p run searched the same predicted patterns)", Map[Together, MK - ("MK" /. fpData), {2}] === ConstantArray[0, {9, 9}]];
If[! testMode,
  chk["the fibre characters at the seven points and the ranks on C equal the F_p data (a consistency check: both runs used the patterns predicted from the candidate)",
   Map[Expand, chAt - ("chAt" /. fpData), {2}] === ConstantArray[0, {7, 9}] && Expand[chRankC - ("chRankC" /. fpData)] === ConstantArray[0, 9]];
  chk["the degree part on C equals the F_p one (computed in both runs from the family's Pluecker degrees: over K here, mod p = 1008001 there)",
   Expand[chDegC - ("chDegC" /. fpData)] === ConstantArray[0, 9]],
  Print["SKIP  (TEST) the comparison of the exact fixed-point data with the F_p data (the F_p data are the stand-in)"]];
detMK = Factor[Det[MK]];
Print["  det M_K = ", detMK];
chk["det M_K is a unit +-q^m of Z[q, q^-1]", MatchQ[detMK, 1 | -1 | q^_. | -q^_. | -1 q^_.]];
chk["classical limit q -> 1 (Gonzalez-Sprinberg - Verdier): the O(phi_k)-coefficients become delta_{k, node(rho)}, the O_Z-coefficient dim rho - 1; R_1 = O_Z",
  andAll[Table[Table[MK[[k, a]] /. q -> 1, {k, rk}] === Table[If[nodeOfIrr[a] == k, 1, 0], {k, rk}] && (MK[[rk + 1, a]] /. q -> 1) == If[a == 1, 1, dims[[a]] - 1], {a, ncl}]]];
isoRes[M_] := Map[Together, Transpose[M /. q -> 1/q] . chiZ . M - chiX, {2}];
chk["the McKay isometry M_K(1/q)^T chi_Z M_K(q) = chi_X holds exactly (chi_Z, chi_X of eklg-frame.wls)", isoRes[MK] === ConstantArray[0, {9, 9}]];
ctrl["the fibre character of 6 at the first point multiplied by q changes M_K", Module[{c2 = chAt, M2}, c2[[1, 9]] = q c2[[1, 9]];
   M2 = Transpose[Table[solveK[c2[[All, b]], chRankC[[b]], chDegC[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {9, 9}]]];
ctrl["the identification matters: with the clusters at p1 and p7 exchanged the localisation does not give the candidate", Module[{c2 = chAt[[{1, 6, 3, 4, 5, 2, 7}]], M2},
   M2 = Transpose[Table[solveK[c2[[All, b]], chRankC[[b]], chDegC[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {9, 9}]]];
ctrl["the degree part matters: with deg R_6|_C = 0 the localisation does not give the candidate", Module[{d2 = chDegC, M2}, d2[[9]] = 0;
   M2 = Transpose[Table[solveK[chAt[[All, b]], chRankC[[b]], d2[[b]]], {b, ncl}]]; Map[Together, M2 - MKcand, {2}] =!= ConstantArray[0, {9, 9}]]];
ctrl["the McKay isometry fails for M_K with one O_Z coefficient changed by a factor q", Module[{M2 = MK}, M2[[9, 6]] = q M2[[9, 6]]; isoRes[M2] =!= ConstantArray[0, {9, 9}]]];

(* ============================== S9 ============================== *)
section["S9  the Part K2 identity with this M_K, as rational functions of v over Q(zeta_120)"];
rdat = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-rays.m"];
rays = Table[{30, m, "iotaB" /. rdat}, {m, "chosen" /. rdat}];
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-k2.m"]; {LPs, LWs, LRs, Aclosed} = {"LP", "LW", "LR", "AinvClosed"} /. k2;
nsec = ncl - 1;
chk["inputs: 9 rays {30, m} from Part B with an insertion list per twisted sector, the closed form for the same rays", Length[rays] == 9 && ("rays" /. k2) === rays[[All, 1 ;; 2]] &&
   andAll[(Length[#[[3]]] == nsec &) /@ rays]];
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
iw = red[w^(Nw/4)];
zeta[r_] := w^Mod[Nw r/2, Nw];
sinPl[r_, s_] := (zeta[r] v^s - zeta[-r] v^-s)/(2 iw); sinH[a_] := (v^a - v^-a)/(2 iw); cotH = iw (v^4 + 1)/(v^4 - 1);
fs = ages[[2 ;; ncl, 1]];
BGratOP = Table[Module[{k = r[[1]], m = r[[2]], ibl = r[[3]]}, Join[{v^(2 m)/(2 k sinH[1]^2)},
      Table[-(-1)^m v^(2 m) Sum[t[[2]] zeta[t[[1]] m/k], {t, ibl[[c]]}]/(2 k sinPl[fs[[c]], 1] sinPl[fs[[c]], -1]), {c, nsec}]]], {r, rays}];
LRrat = Table[Join[Table[(LPs[[p, kk]] /. q -> v^2)/(sinH[wts[[p, 1]]] sinH[wts[[p, 2]]]), {p, np}],
     {-(2 (LWs[[kk]] /. q -> v^2) cotH + ((LRs[[kk]] /. q -> v^2) /. Complex[a_, b_] :> a + b iw))/sinH[2], -(LWs[[kk]] /. q -> v^2)/sinH[2]}], {kk, ncl}];
chZrat = Table[Which[kk == ncl, If[c == np + 2, 0, 1], c <= np, v^(2 kAt[[c, kk]]), c == np + 1, v^(2 kC[[kk, 1]]), True, 2 iw kC[[kk, 2]] v^(2 kC[[kk, 1]])], {c, np + 2}, {kk, ncl}];
zeroRat[e_] := Module[{tg = Together[e /. Complex[a_, b_] :> a + b iw]}, red[Numerator[tg]] === 0];
idRows = BGratOP . chXw; idRight = LRrat . chZrat;
diff = idRows - idRight . (MK /. q -> v^2);
zs = Table[zeroRat[diff[[i, j]]], {i, ncl}, {j, ncl}];
nEq = Count[Flatten[zs], True];
Print["  entries of BGratOP ch_X = LRrat chZrat M_K verified exactly: ", nEq, " of ", ncl^2, tm[]];
chk["the identity holds EXACTLY in all 81 entries with this M_K", nEq == 81];
ctrl["with the exponent of [R_6] -> O(phi_3) raised by one (q^46 instead of q^45) the identity fails", Module[{M2 = MK}, M2[[3, 9]] = q M2[[3, 9]];
   ! andAll[Table[zeroRat[e], {e, Flatten[idRows[[All, 9]] - idRight . (M2[[All, 9]] /. q -> v^2)]}]]]];
ctrl["with the columns of 2 and 2' of M_K exchanged (the Galois-conjugate labelling) the identity fails", Module[{M2 = MK[[All, {1, 3, 2, 4, 5, 6, 7, 8, 9}]]},
   ! andAll[Table[zeroRat[e], {e, Flatten[idRows[[All, {2, 3}]] - idRight . (M2[[All, {2, 3}]] /. q -> v^2)]}]]]];
section["numerical confirmation of the hand reductions (Gamma reflection), 60 digits, three h"];
prec = 60; Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
toCn[e_] := e /. w -> Exp[2 Pi I/Nw];
Brow[{k_, m_, ibl_}, h_, z0_] := Join[{Exp[I Pi h m] Gf[-h, 0]/(k z0)}, Table[h Exp[I Pi (h - 1) m] Sum[toCn[t[[2]]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, ibl[[c]]}]/k, {c, nsec}]];
Dz[z0_] := DiagonalMatrix[Join[ConstantArray[1, np + 1], {Pi/z0}]];
errs = Table[Module[{z0 = 2/h0, lhsOP, rhsOP, lhsZ, rhsZ, fac, chZn, chZr},
     fac = N[Pi^2/(z0 Gamma[-h0]), prec];
     lhsOP = N[Table[Brow[r, h0, z0], {r, rays}], prec] . N[GammaX /. {nu -> 1, z -> z0}, prec];
     rhsOP = fac N[toCn[BGratOP] /. v -> Exp[I Pi h0/2], prec];
     lhsZ = N[Aclosed /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, prec] . N[GammaZ /. {nu -> 1, z -> z0}, prec] . N[Dz[z0], prec];
     rhsZ = fac N[toCn[LRrat] /. v -> Exp[I Pi h0/2], prec];
     chZn = N[chZ /. {nu -> 1, z -> z0}, prec]; chZr = N[Dz[z0] . (toCn[chZrat] /. v -> Exp[I Pi h0/2]), prec];
     {Max[Abs[lhsOP - rhsOP]]/Max[Abs[lhsOP]], Max[Abs[lhsZ - rhsZ]]/Max[Abs[lhsZ]], Max[Abs[chZn - chZr]]/Max[Abs[chZn]]}], {h0, {-1/50 - I, 3/10 + I/5, -7/13 + 2 I/11}}];
Print["  relative residuals {B Gamma_X vs F BGratOP, A^-1 Gamma_Z D vs F LRrat, ch_Z vs D chZrat} at three h: ", Map[ToString[N[#, 3], InputForm] &, errs, {2}]];
chk["the three reductions hold to 1e-40 at three h (B Gamma_X = F BGratOP, A^{-1}_closed Gamma_Z D = F LRrat, ch_Z = D chZrat; F = pi^2/(z Gamma(-h)), D = diag(1,..,1, pi/z))", Max[errs] < 10^-40];
ctrl["the Z-side reduction without the factor D (pi/z on the omega_C column) fails numerically", Module[{h0 = 3/10 + I/5, z0},
   z0 = 2/h0; Max[Abs[N[Aclosed /. {hh -> h0, zz -> z0, q -> Exp[I Pi h0]}, prec] . N[GammaZ /. {nu -> 1, z -> z0}, prec] - N[Pi^2/(z0 Gamma[-h0]), prec] N[toCn[LRrat] /. v -> Exp[I Pi h0/2], prec]]] > 10^-5]];

(* ============================== S10 ============================== *)
If[! testMode, minGensSection[]];
res["MK"] = MK; res["chAt"] = chAt; res["chRankC"] = chRankC; res["chDegC"] = chDegC; res["detMK"] = detMK; res["identityEntries"] = nEq; res["test"] = testMode;
res["note"] = "E8 (2I) Part K1 over the exact field K = Q(i, sqrt5)" <> If[testMode, " -- TEST: fixed-point data from the F_p run", ""] <>
   ": MK rows (O(phi_1..8), O_Z), columns irrNames; chAt[[p, rho]] = fibre character of R_rho at the point p (frame order " <> ToString[ptNames] <> "); V(I) {degree... } as {d, irrep index, multiplicity}; generators in xx, yy (direct action)";
If[nFail == 0 && nCtrlSeen == nCtrl, Global`pkgPut[Normal[res], outFile]; Print["  written ", outFile, tm[]], Print["  NOT written (a check failed): ", outFile]];
finish[];
