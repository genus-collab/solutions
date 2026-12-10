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
(* e8k1x-build.wls : stage 1 of the EXACT Part K1 for E8 (G = 2I, the binary icosahedral group, |G| = 120), over K = Q(i, sqrt5).
   Re-does sections S0-S2 of PROJECT/work/eki/eklg-clustersp.wls (which works mod p = 1008001) over the exact field K, as
   PROJECT/work/route2e7/lr7/p2/e7k1x-build.wls did for E7 over Q(zeta_8).  Field arithmetic, the group and T_g: e8k1x-lib.wl.
   S0  2I = <i, (1+i+j+k)/2, (phi + phi^-1 i + j)/2> as unit quaternions over Q(sqrt5), mat g in SU(2) over K, the 9 conjugacy classes, the nine
       irreducible representations over K (1, V = mat, V' = sigma(mat), Sym^2 V, sigma(Sym^2 V), V (x) V', Sym^3 V, Sym^4 V, Sym^5 V; sigma:
       sqrt5 -> -sqrt5), identified with PROJECT/scripts/data/e8/e8-group-data.m by EXACT comparison of the characters in Q(zeta_120);
       the Galois facts (complex conjugation preserves {mat g}; sigma maps it to h^-1 {mat g} h, h = mat(1 + i)).
   S1+S2, degree by degree d = 0 .. Dmax (Dmax = 30: R/n vanishes in degree 30, so every cluster is determined by its pieces of degree <= 29):
       T_g on R_d (direct action, columns = images) for all 120 g by the recursion in d (K4 form); the multiplicities ms(d, rho) from the
       traces; the matrix units E_1k, E_k1 = (dim rho/120) sum_g rho(g^-1)_.. T_g (d <= Dmax - 1, only where ms(d, rho) > 0; the pairs g, -g
       combined); U_rho(R_d) = image of E_11 (reduced echelon basis over K); the images E_k1 u; the transfer data (U-coordinates of
       E_1k(x u), E_1k(y u), u in U_beta(R_(d-1))), exactness and the vanishing on non-adjacent pairs; the invariants and n_d, the Hilbert
       function of R/n; the matrix-unit relations and the completeness sum_rho sum_k E_k1 E_1k = 1 at two degrees.
   Arguments: [Dmax] or TEST (Dmax = 17, the truncated build of the bundle test).  Output: data/e8k1x-build.m (Dmax = 30) or
   data/e8k1x-build-D<Dmax>.m, written ONLY when every check passed and every control was detected (it carries "status" -> "OK" and is the
   build's checkpoint; the pattern tasks refuse a build file without that status); otherwise data/e8k1x-build[-D<Dmax>]-FAILED.m
   (diagnostics, "status" -> "FAILED").  Both are removed at the start of a run, so a result file present means that the last run passed.
   NO per-degree checkpoint (review k1x r1, MAJOR-2): every run computes and checks EVERY degree 0 .. Dmax, so the "for all d" checks below
   hold as stated; the full build takes about 40 s (desktop), far below any time limit.  PASS/FAIL lines, controls, SUMMARY, exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e8k1x-lib.wl"];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
args = Rest[$ScriptCommandLine];
testMode = Length[args] >= 1 && StringTrim[args[[1]]] === "TEST";
Dmax = Which[testMode, 17, Length[args] >= 1, ToExpression[args[[1]]], True, 30];
If[! (IntegerQ[Dmax] && 2 <= Dmax <= 30), hardFail["Dmax must be an integer in 2..30 (or TEST)"]];
fullRun = Dmax == 30;
outFile = dataDir <> If[fullRun, "/e8k1x-build.m", "/e8k1x-build-D" <> ToString[Dmax] <> ".m"];
failFile = dataDir <> If[fullRun, "/e8k1x-build-FAILED.m", "/e8k1x-build-D" <> ToString[Dmax] <> "-FAILED.m"];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  removed the earlier ", f, " (this run rewrites it only if every check passes)"]], {f, {outFile, failFile}}];
Print["e8k1x-build.wls   ", DateString[], "   E8 (2I) Part K1 over K = Q(i, sqrt5), stage 1;  Dmax = ", Dmax, If[fullRun, " (full)", " (TRUNCATED: checks that need Dmax = 30 are skipped)"],
  ";  $Version ", $Version, ";  PROJ = ", PROJ];
gd = Global`pkgGet[PROJ <> "/scripts/data/e8/e8-group-data.m"];
{irrNames, clSize, dims, chiW, nodeChar, Cart, cyc, ordersD, fieldGens} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "Cart", "cyclotomic", "orders", "fieldGens"} /. gd;
ncl = Length[dims]; rk = ncl - 1; nG = Total[dims^2];
cycW = Expand[cyc]; redW[e_] := PolynomialRemainder[Expand[e], cycW, w]; s5W = "sqrt5" /. fieldGens;
chk["group data: |G| = 120, 9 classes and 9 irreducible representations, cyclotomic = Phi_120, the data's sqrt5^2 = 5 modulo Phi_120",
  nG == 120 && ncl == 9 && Length[clSize] == 9 && Expand[cyc - Cyclotomic[120, w]] === 0 && redW[s5W^2] === 5];
chk["field arithmetic: i^2 = -1, sqrt5^2 = 5, phi^2 = phi + 1, finv correct on 20 random elements", rd[iu^2] === -1 && rd[s5^2] === 5 && rd[phiK^2 - phiK - 1] === 0 &&
   (SeedRandom[7]; andAll[Table[Module[{x = Sum[RandomInteger[{-9, 9}] {1, iu, s5, iu s5}[[k]]/RandomInteger[{1, 9}], {k, 4}]}, x === 0 || rd[x finv[x]] === 1], {20}]])];
ctrl["the zero test detects a nonzero element close to zero (sqrt5 - 2236067977499790/10^15)", ! ztK[s5 - 2236067977499790/10^15]];

(* ============================== S0 ============================== *)
section["S0  2I over K, classes, the nine irreducible representations, identification with the group data (exact)"];
gens = gens2I; GG = closure[gens]; nGG = Length[GG];
chk["the group generated by i, (1+i+j+k)/2, (phi + phi^-1 i + j)/2 has 120 elements, all unit quaternions", nGG == 120 && andAll[Table[rd[g . g] === 1, {g, GG}]]];
gi = Association[Table[GG[[j]] -> j, {j, nGG}]];
matG = Association[Table[g -> mat[g], {g, GG}]];
chk["mat is a homomorphism into SU(2): mat(g s) = mat(g) mat(s) for all 120 g and the 3 generators; det 1; mat(g^-1) = conjugate transpose",
  andAll[Table[Map[rd, matG[qmul[g, s]] - matG[g] . matG[s], {2}] === {{0, 0}, {0, 0}}, {g, GG}, {s, gens}]] &&
   andAll[Table[rd[Det[matG[g]]] === 1 && Map[rd, matG[qconj[g]] - Transpose[Map[cjK, matG[g], {2}]], {2}] === {{0, 0}, {0, 0}}, {g, GG}]]];
ordEl[g_] := Module[{k = 1, h = g}, While[h =!= e0, h = qmul[h, g]; k++]; k];
cls = Module[{left = GG, out = {}, c}, While[left =!= {}, c = Union[Table[qmul[x, qmul[First[left], qconj[x]]], {x, GG}]]; AppendTo[out, c]; left = Complement[left, c]]; out];
chk["9 conjugacy classes with sizes {1, 1, 30, 20, 20, 12, 12, 12, 12} (as a multiset)", Length[cls] == 9 && Sort[Length /@ cls] === Sort[clSize]];
T2 = closure[{qi, c6}];
chk["the subgroup 2T = <i, (1+i+j+k)/2> has 24 elements", Length[T2] == 24];
(* Sym^k(mat g), k <= 5, by the recursion (K4) *)
symUpTo5 = Association[Table[g -> Module[{S4 = S4one, m4 = mat4[matG[g]], out = {{{1}}}}, Do[S4 = symPowNext4[S4, m4]; AppendTo[out, Map[rd, fromK4[S4], {2}]], {5}]; out], {g, GG}]];
sg5M[m_] := Map[sg5K, m, {2}];
irrMats = {Function[g, {{1}}], Function[g, matG[g]], Function[g, sg5M[matG[g]]], Function[g, symUpTo5[g][[3]]], Function[g, sg5M[symUpTo5[g][[3]]]],
   Function[g, Map[rd, KroneckerProduct[matG[g], sg5M[matG[g]]], {2}]], Function[g, symUpTo5[g][[4]]], Function[g, symUpTo5[g][[5]]], Function[g, symUpTo5[g][[6]]]};
irrDescr = {"1", "V = mat", "V' = sigma(mat)", "Sym^2 V", "sigma(Sym^2 V)", "V (x) V'", "Sym^3 V", "Sym^4 V", "Sym^5 V"};
irrAll = Table[Association[Table[g -> irrMats[[a]][g], {g, GG}]], {a, 9}];
chk["Sym^k(mat g) by the recursion equals the expansion for k <= 5 at the three generators", andAll[Table[Map[rd, symUpTo5[s][[k + 1]] - symPowM[k, matG[s]], {2}] === 0 symPowM[k, matG[s]], {s, gens}, {k, 0, 5}]]];
chk["each of the nine matrix representations is a homomorphism: rho(e) = 1 and rho(g s) = rho(g) rho(s) for all 120 g and the three generators s (sufficient)",
  andAll[Table[irrAll[[a]][e0] === IdentityMatrix[Length[irrAll[[a]][e0]]] && andAll[Table[Map[rd, irrAll[[a]][qmul[g, s]] - irrAll[[a]][g] . irrAll[[a]][s], {2}] === 0 irrAll[[a]][g], {g, GG}, {s, gens}]], {a, 9}]]];
Print["  representations built and checked", tm[]];
chiDataW = Map[redW, chiW, {2}];
chiMineW = Table[toW120[rd[Tr[irrMats[[a]][First[c]]]], cycW, s5W], {a, 9}, {c, cls}];
Vdata = First[First[Position[irrNames, "2"]]];
vMineW = Table[toW120[rd[Tr[matG[First[c]]]], cycW, s5W], {c, cls}];
classCand = Table[Select[Range[9], vMineW[[#]] === chiDataW[[Vdata, j]] && Length[cls[[#]]] == clSize[[j]] &], {j, 9}];
classOrders = Select[Tuples[classCand], DuplicateFreeQ[#] && Sort[chiMineW[[All, #]]] === Sort[chiDataW] &];
chk["the class bijection (V-character = character of 2, class size, then all character rows, EXACT in Q(zeta_120)) exists and is unique", Length[classOrders] == 1];
If[Length[classOrders] != 1, hardFail["class identification"]];
classOrder = First[classOrders];
chk["element orders agree with the group data on every class", andAll[Table[ordEl[First[cls[[classOrder[[j]]]]]] == ordersD[[j]], {j, 9}]]];
irrMap = Table[Module[{c = Select[Range[9], chiMineW[[#, classOrder]] === chiDataW[[a]] &]}, If[Length[c] == 1, First[c], Missing[]]], {a, 9}];
chk["every data irrep is realised by exactly one constructed representation, characters EXACTLY equal (in Q(zeta_120))", FreeQ[irrMap, Missing] && Sort[irrMap] === Range[9]];
If[! (FreeQ[irrMap, Missing] && Sort[irrMap] === Range[9]), hardFail["irrep identification"]];
Print["  realisation: ", Table[irrNames[[a]] -> irrDescr[[irrMap[[a]]]], {a, 9}]];
irrK = irrAll[[irrMap]];                                               (* irrK[[a]][g] realises irrNames[[a]] *)
clsD = cls[[classOrder]]; repsD = First /@ clsD;                        (* the data class j and its representative *)
chk["the data character table is orthonormal (exact)", andAll[Table[redW[Sum[clSize[[c]] chiDataW[[a, c]] (chiDataW[[b, c]] /. w -> w^119), {c, 9}]] === If[a == b, 120, 0], {a, 9}, {b, 9}]]];
ctrl["the Galois conjugate sqrt5 -> -sqrt5 of the representation 2 has the character of 2' (the exact comparison distinguishes 2 from 2')",
  Module[{cG = Table[toW120[sg5K[rd[Tr[matG[r]]]], cycW, s5W], {r, repsD}]}, cG =!= chiDataW[[Vdata]] && cG === chiDataW[[First[First[Position[irrNames, "2'"]]]]]]];
(* the Galois facts on the matrix group *)
matSet = Sort[Values[matG]]; matS5 = Sort[Table[sg5M[matG[g]], {g, GG}]];
hTw = {{1 + iu, 0}, {0, 1 - iu}}; hTwInv = {{rd[finv[1 + iu]], 0}, {0, rd[finv[1 - iu]]}};
chk["complex conjugation of the entries preserves {mat g}; sigma (sqrt5 -> -sqrt5) does not, and sigma({mat g}) = h^-1 {mat g} h with h = mat(1 + i) = diag(1 + i, 1 - i)",
  Sort[Table[Map[cjK, matG[g], {2}], {g, GG}]] === matSet && matS5 =!= matSet && Sort[Table[Map[rd, hTwInv . matG[g] . hTw, {2}], {g, GG}]] === matS5];
centralSign = Table[Module[{m = irrK[[a]][rd /@ {-1, 0, 0, 0}]}, If[m === IdentityMatrix[dims[[a]]], 1, If[m === -IdentityMatrix[dims[[a]]], -1, 0]]], {a, 9}];
chk["-1 acts on every irreducible representation by a sign (central character)", FreeQ[centralSign, 0]];
Print["  central signs: ", Thread[irrNames -> centralSign], tm[]];

(* ============================== S1 + S2, degree by degree ============================== *)
section["S1 + S2  T_g on R_d, multiplicities, matrix units, U_rho(R_d), transfer data, invariants, n_d (d = 0 .. " <> ToString[Dmax] <> ")"];
negQ[g_] := rd /@ (-g);
reps60 = Module[{seen = <||>, out = {}}, Do[If[! KeyExistsQ[seen, g], AppendTo[out, g]; seen[g] = True; seen[negQ[g]] = True], {g, GG}]; out];
chk["the 120 elements split into 60 pairs {g, -g}", Length[reps60] == 60 && Sort[Join[reps60, negQ /@ reps60]] === Sort[GG]];
m4of = Association[Table[g -> mat4[matG[g]], {g, reps60}]];
(* rho_a(g^-1) in K4 coordinates, entry by entry, for the matrix units: irrInv4[[a]][g][[j, i]] = scal4 of rho_a(g^-1)_ji *)
irrInv4 = Table[Association[Table[g -> Map[scal4, irrK[[a]][qconj[g]], {2}], {g, reps60}]], {a, 9}];
chiAtRep = Table[rd[Tr[irrK[[a]][qconj[r]]]], {a, 9}, {r, repsD}];   (* chi_a(c^-1) at the data class representatives *)
adj = Table[rd[Sum[clSize[[c]] rd[Tr[matG[repsD[[c]]]]] rd[Tr[irrK[[a]][repsD[[c]]]]] rd[Tr[irrK[[b]][qconj[repsD[[c]]]]]], {c, 9}]/120], {a, 9}, {b, 9}];
chk["the McKay graph of V = 2 is the affine E8 diagram: adj symmetric 0/1, 2 - adj on the nodes (nodeChar) = Cart, the trivial representation adjacent only to 2",
  andAll[Map[MemberQ[{0, 1}, #] &, adj, {2}]] && adj === Transpose[adj] && Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 8}, {b, 8}] === Cart && adj[[1]] === UnitVector[9, Vdata]];
ctrl["the McKay graph of 2' (instead of V = 2) is not the E8 Cartan data on the nodes", Module[{i2p = First[First[Position[irrNames, "2'"]]], adj2},
   adj2 = Table[rd[Sum[clSize[[c]] rd[Tr[irrK[[i2p]][repsD[[c]]]]] rd[Tr[irrK[[a]][repsD[[c]]]]] rd[Tr[irrK[[b]][qconj[repsD[[c]]]]]], {c, 9}]/120], {a, 9}, {b, 9}];
   Table[2 KroneckerDelta[a, b] - adj2[[nodeChar[[a]], nodeChar[[b]]]], {a, 8}, {b, 8}] =!= Cart]];
tr4[A4_] := rd[Tr[A4[[1]]] + iu Tr[A4[[2]]] + s5 Tr[A4[[3]]] + iu s5 Tr[A4[[4]]]];
(* products in K4: matrix (or vector) A4 times vector v4 *)
mv4[A4_, v4_] := dot4[A4, v4];
toSym[A4_] := Map[rd, fromK4[A4], {ArrayDepth[A4[[1]]]}];
checkDegs = If[fullRun, {13, 29}, {Min[13, Dmax - 1], Dmax - 1}] // Union;
(* storage *)
msD = {}; UU = {}; UUk = {}; CU = {}; trans = Association[]; nB = {}; hilbN = {}; invB = {}; TTgens = {}; TTreps = {}; degTimes = {};
badDimU = {}; badParity = {}; badSum = {}; badCoords = {}; badIdem = {}; nNonAdj = 0; nNonAdjBad = 0; nAdjNonzero = 0; relOK = {};
U4prev = Table[{}, {9}];                                                (* K4 form of the U rows of the previous degree *)
T4 = Association[Table[g -> S4one, {g, reps60}]];
Tfull4[g_, d_] := If[KeyExistsQ[T4, g], T4[g], (-1)^d T4[negQ[g]]];
genT4[d_] := Table[Tfull4[s, d], {s, gens}];
Do[Module[{tD = AbsoluteTime[], trR, ms, units, C4, TT4, E4, unitPos, slotData = Table[{{{}, {}}, {}, {}}, {9}], U4cur = Table[{}, {9}], E1k4 = Table[{}, {9}], e4of, nrows},
   If[d >= 1, T4 = Association[KeyValueMap[#1 -> symPowNext4[#2, m4of[#1]] &, T4]]];
   (* multiplicities from the traces at the class representatives *)
   trR = Table[tr4[Tfull4[r, d]], {r, repsD}];
   ms = Table[rd[Sum[clSize[[c]] chiAtRep[[a, c]] trR[[c]], {c, 9}]/120], {a, 9}];
   If[! (andAll[Map[IntegerQ[#] && # >= 0 &, ms]] && dims . ms == d + 1), AppendTo[badSum, d]];
   If[! andAll[Table[ms[[a]] == 0 || centralSign[[a]] == (-1)^d, {a, 9}]], AppendTo[badParity, d]];
   AppendTo[msD, ms];
   (* every degree is computed and checked in this run (no per-degree checkpoint) *)
    (* the matrix units needed in degree d: all (a,1,k), (a,k,1) where ms > 0 (d <= Dmax - 1); in degree Dmax only the invariants (a = 1) *)
    units = Flatten[Table[If[ms[[a]] > 0 && (d <= Dmax - 1 || a == 1), Join[{{a, 1, 1}}, Table[{a, 1, k}, {k, 2, dims[[a]]}], Table[{a, k, 1}, {k, 2, dims[[a]]}]], {}], {a, 9}], 1];
    unitPos = Association[Table[units[[u]] -> u, {u, Length[units]}]];
    If[units =!= {},
     C4 = Table[Table[(2 dims[[un[[1]]]]/nG) irrInv4[[un[[1]]]][g][[un[[3]], un[[2]], k]], {un, units}, {g, reps60}], {k, 4}];
     TT4 = Table[Table[Flatten[T4[g][[k]]], {g, reps60}], {k, 4}];
     E4 = Table[0, {4}];
     Do[Module[{kf = mt4[[i + 1, j + 1]]}, If[Max[Abs[C4[[i + 1]]]] > 0, E4[[kf[[1]] + 1]] += kf[[2]] C4[[i + 1]] . TT4[[j + 1]]]], {i, 0, 3}, {j, 0, 3}];
     e4of[un_] := Table[If[E4[[k]] === 0, ConstantArray[0, {d + 1, d + 1}], Partition[E4[[k, unitPos[un]]], d + 1]], {k, 4}]];
    Do[If[ms[[a]] > 0 && (d <= Dmax - 1 || a == 1),
      Module[{E11 = e4of[{a, 1, 1}], rr, Urows, pv, Ek1, Uk, Ucoord},
       {Urows, pv} = rrefKfrom4[Map[Transpose, E11]];                  (* the image of E_11: reduced echelon basis of U_a(R_d) *)
       If[Length[Urows] != ms[[a]], AppendTo[badDimU, {d, a}]];
       U4cur[[a]] = toK4[Urows];
       E1k4[[a]] = Table[e4of[{a, 1, k}], {k, dims[[a]]}];
       Ek1 = Table[e4of[{a, k, 1}], {k, dims[[a]]}];
       (* E_11 u = u on U (idempotent), the images E_k1 u *)
       If[Table[mv4[E11, U4cur[[a]][[All, i]]], {i, Length[Urows]}] =!= Table[U4cur[[a]][[All, i]], {i, Length[Urows]}], AppendTo[badIdem, {d, a}]];
       Uk = Table[Table[Map[rd, fromK4[mv4[Ek1[[k]], U4cur[[a]][[All, i]]]]], {i, Length[Urows]}], {k, dims[[a]]}];
       Ucoord = Map[rd, fromK4[Map[#[[pv]] &, E11]], {2}];              (* CU: the rows pv of E_11 (U-coordinates of E_11 w) *)
       slotData[[a]] = {{Urows, pv}, Uk, Ucoord};
       If[MemberQ[checkDegs, d] && d <= Dmax - 1,
        Module[{ok = True},
         Do[ok = ok && dot4[E1k4[[a, k]], Ek1[[k]]] === E11 && dot4[Ek1[[k]], E11] === Ek1[[k]], {k, dims[[a]]}];
         ok = ok && dot4[E11, E11] === E11;
         AppendTo[relOK, {d, a, ok}]]]]], {a, 9}];
    If[MemberQ[checkDegs, d] && d <= Dmax - 1,
     Module[{sum = 0 Table[IdentityMatrix[d + 1], {4}]},
      Do[If[ms[[a]] > 0, Do[sum += dot4[e4of[{a, k, 1}], E1k4[[a, k]]], {k, dims[[a]]}]], {a, 9}];
      AppendTo[relOK, {d, "completeness sum_rho sum_k E_k1 E_1k = 1", sum === Join[{IdentityMatrix[d + 1]}, Table[0 IdentityMatrix[d + 1], {3}]]}]]];
    (* transfer data from degree d - 1: U-coordinates of E_1k(x u), E_1k(y u) *)
    If[d >= 1 && d <= Dmax - 1,
     Do[If[msD[[d, b]] > 0 && ms[[a]] > 0,
       Do[trans[{d - 1, b, i, a}] = Table[Module[{u4 = U4prev[[b]][[All, i]], v4, img, c4, pv = slotData[[a, 1, 2]]},
            v4 = If[vv == 1, Map[Append[#, 0] &, u4], Map[Prepend[#, 0] &, u4]];      (* x u, y u in R_d *)
            img = mv4[E1k4[[a, k]], v4];
            c4 = Map[#[[pv]] &, img];
            If[dot4[c4, U4cur[[a]]] =!= img, AppendTo[badCoords, {d, a, b, i, vv, k}]];
            If[adj[[a, b]] == 0, nNonAdj++; If[img =!= 0 img, nNonAdjBad++],
             If[img =!= 0 img, nAdjNonzero++]];
            Map[rd, fromK4[c4]]], {vv, 2}, {k, dims[[a]]}], {i, msD[[d, b]]}]], {b, 9}, {a, 9}]];
   (* the invariants, n_d and the Hilbert function of R/n *)
   AppendTo[invB, If[ms[[1]] > 0, slotData[[1, 1, 1]], {}]];
   nrows = Join @@ Table[If[e <= d && invB[[e + 1]] =!= {}, Flatten[Table[Join[ConstantArray[0, i], v, ConstantArray[0, d - e - i]], {v, invB[[e + 1]]}, {i, 0, d - e}], 1], {}], {e, 1, d}];
   AppendTo[nB, If[nrows === {}, {}, rrefK[nrows][[1]]]];
   AppendTo[hilbN, d + 1 - Length[nB[[-1]]]];
   If[d <= Dmax - 1,
    AppendTo[UU, slotData[[All, 1]]]; AppendTo[UUk, slotData[[All, 2]]]; AppendTo[CU, slotData[[All, 3]]];
    AppendTo[TTgens, Table[toSym[Tfull4[s, d]], {s, gens}]];
    AppendTo[TTreps, Table[toSym[Tfull4[r, d]], {r, repsD}]]];
   U4prev = U4cur;
   AppendTo[degTimes, {d, Round[AbsoluteTime[] - tD, 0.01]}];
   Print["  d = ", d, ":  ms = ", ms, ";  computed and checked in ", Round[AbsoluteTime[] - tD, 0.01], " s;  dim (R/n)_d = ", hilbN[[-1]], tm[]]],
  {d, 0, Dmax}];
chk["ms(d, rho) are nonnegative integers with sum_rho dim(rho) ms(d, rho) = d + 1 for all d <= " <> ToString[Dmax], badSum === {}];
chk["ms(d, rho) > 0 only if -1 acts on rho by (-1)^d (so the pairs g, -g combine with the factor 2)", badParity === {}];
chk["the multiplicities equal those of the bk pattern count (logs/e8k1-patterns.log; rows d = 0, 1, 2: 1; 2; 3; d = 15: {0,0,0,0,0,1,0,0,2}; d = 30: {1,0,0,2,2,0,2,2,0})",
  msD[[1]] === UnitVector[9, 1] && msD[[2]] === UnitVector[9, Vdata] && msD[[3]] === UnitVector[9, First[First[Position[irrNames, "3"]]]] &&
   (Dmax < 15 || msD[[16]] === {0, 0, 0, 0, 0, 1, 0, 0, 2}) && (Dmax < 30 || msD[[31]] === {1, 0, 0, 2, 2, 0, 2, 2, 0})];
chk["dim U_rho(R_d) = ms(d, rho) for all d <= " <> ToString[Dmax - 1] <> " and all rho (every degree computed in this run: " <> ToString[Length[degTimes]] <> " degrees)", badDimU === {} && Length[degTimes] == Dmax + 1];
chk["E_11 is the identity on U_rho(R_d) (exact idempotency on the computed basis), all slots", badIdem === {}];
chk["matrix-unit relations E_1k E_k1 = E_11, E_k1 E_11 = E_k1, E_11^2 = E_11 for every rho and k, and the completeness sum_rho sum_k E_k1 E_1k = 1 on R_d, d in " <> ToString[checkDegs],
  relOK =!= {} && andAll[relOK[[All, -1]]]];
chk["transfer data: every projection E_1k(x u), E_1k(y u) is an exact combination of the U basis (" <> ToString[Length[trans]] <> " quadruples)", badCoords === {}];
chk["the multiplication R_1 (x) beta -> R_(d+1) projects to zero on every alpha not adjacent to beta (" <> ToString[nNonAdj] <> " projections) and is nonzero on adjacent ones (" <> ToString[nAdjNonzero] <> ")",
  nNonAdjBad == 0 && nNonAdj > 0 && nAdjNonzero > 0];
invDegs = Select[Range[1, Dmax], invB[[# + 1]] =!= {} &];
Print["  invariants in degrees ", invDegs, ";  Hilbert function of R/n: ", hilbN];
hilbFp = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 0};
chk["the invariants of degree <= " <> ToString[Dmax] <> ": one each in the degrees of {12, 20, 24, 30} that are <= Dmax, none in other positive degrees",
  invDegs === Select[{12, 20, 24, 30}, # <= Dmax &] && andAll[Table[Length[invB[[e + 1]]] == 1, {e, invDegs}]]];
chk["the Hilbert function of R/n equals the F_p one (eklg-clustersp-8.log) in degrees 0.." <> ToString[Dmax], hilbN === Take[hilbFp, Dmax + 1]];
If[fullRun,
  chk["R/n vanishes in degree 30: every cluster (it contains n) has I_30 = R_30 and is determined by its pieces of degree <= 29", Last[hilbN] == 0];
  ctrl["without the invariant f30 the quotient does not vanish in degree 30 (the degree bound uses f30)",
   Module[{rows30 = Join @@ Table[Flatten[Table[Join[ConstantArray[0, i], v, ConstantArray[0, 30 - e - i]], {v, invB[[e + 1]]}, {i, 0, 30 - e}], 1], {e, {12, 20, 24}}]}, 31 - rkK[rows30] > 0]],
  Print["SKIP  (truncated build) the vanishing of R/n in degree 30 and its control need Dmax = 30"]];
ctrl["the exactness test of the transfer (reconstruction from the pivot coordinates) rejects a vector outside U: E_1k(x u) + e_c, c a non-pivot column, for the first adjacent quadruple",
  Module[{k1 = SelectFirst[Keys[trans], adj[[#[[4]], #[[2]]]] == 1 &], d1, a, Ur, pv, img, c, bad},
   d1 = k1[[1]] + 1; a = k1[[4]]; {Ur, pv} = UU[[d1 + 1, a]]; img = Map[rd, trans[k1][[1, 1]] . Ur];
   c = First[Complement[Range[d1 + 1], pv]]; bad = Map[rd, img + UnitVector[d1 + 1, c]];
   Map[rd, bad[[pv]] . Ur] =!= bad]];
Print["  per-degree times {d, s} (every degree computed and checked in this run): ", degTimes];
buildOK = nFail == 0 && nCtrlSeen == nCtrl;
Global`pkgPut[{"status" -> If[buildOK, "OK", "FAILED"], "irrNames" -> irrNames, "dims" -> dims, "nodeChar" -> nodeChar, "Cart" -> Cart, "adj" -> adj, "msD" -> msD, "Dmax" -> Dmax, "full" -> fullRun,
   "UU" -> UU, "UUk" -> UUk, "CU" -> CU, "trans" -> Normal[trans], "nB" -> nB, "invDegs" -> invDegs, "hilbN" -> hilbN,
   "gens" -> gens, "TTgens" -> TTgens, "repsD" -> repsD, "clSizeD" -> (Length /@ clsD), "TTreps" -> TTreps, "chiK" -> Table[rd[Tr[irrK[[a]][r]]], {a, 9}, {r, repsD}],
   "irrAtGens" -> Table[irrK[[a]][g], {a, 9}, {g, gens}], "centralSign" -> centralSign, "hTw" -> hTw, "degTimes" -> degTimes,
   "note" -> "E8 (2I) Part K1 stage 1 over K = Q(iu, s5) (iu^2 = -1, s5^2 = 5): UU[[d+1, a]] = {rows, pivots} of U_a(R_d) (d <= Dmax - 1); UUk[[d+1, a, k]] = the rows E_k1 u_i (k = 1: u_i); CU[[d+1, a]] = rows pivots of E_11 (U-coordinates of E_11 w); trans[{d, b, i, a}] = {x, y} x k: U_a(R_(d+1))-coordinates of E_1k(x u_i), E_1k(y u_i); nB[[d+1]] reduced basis of n_d; TTgens/TTreps: T_g on R_d (columns = images) for the generators / the data class representatives (d <= Dmax - 1); hTw = h with sigma({mat g}) = h^-1 {mat g} h"},
  If[buildOK, outFile, failFile]];
If[buildOK, Print["  written ", outFile, " (", Round[Global`pkgFileByteCount[outFile]/10.^6, 0.01], " MB)", tm[]],
  Print["  NOT written (a check failed or a control was not detected): ", outFile, ";  diagnostics in ", failFile, tm[]]];
finish[];
