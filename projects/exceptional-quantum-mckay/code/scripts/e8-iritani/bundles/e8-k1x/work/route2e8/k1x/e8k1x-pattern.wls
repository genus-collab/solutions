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
(* e8k1x-pattern.wls IDX [TEST] : stage 2 of the EXACT Part K1 for E8 (2I), ONE predicted quotient pattern (IDX = 1..7: the isolated fixed points
   of e8lg-fix.m in the frame order E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8; IDX = 8: the curve C = E_3), over K = Q(i, sqrt5).
   Method of e7k1x-charts.wls / e7k1x-analyse.wls (E7) and eklg-clustersp.wls S3-S5 (E8 over F_p):
   S3  the pattern predicted by the candidate McKay matrix (e8lg-mkformula.m) at the point (or on C): pat(d, rho) = multiplicity of rho in (R/I)_d.
   S4  the Schubert charts of the pattern (the cells partition the Grassmannians of the multiplicity spaces, so every cluster with this pattern lies
       in exactly one chart); the ideal condition m I_d in I_(d+1) as polynomial equations in the cell coordinates over K (transfer data).
       SOLVING: G = the reduced lex Groebner basis over Q of (equations, iu^2 + 1, s5^2 - 5) in Q[cell coordinates, iu, s5]; since
       Q[iu, s5]/(iu^2 + 1, s5^2 - 5) = K is a field, Q[u, iu, s5]/(..) = K[u]/(equations): G = {1} certifies that the chart is EMPTY; G = {u_i - p_i(iu, s5)}
       u {iu^2 + 1, s5^2 - 5} gives the solution u = p in K and certifies that it is the ONLY one (every u_i - p_i lies in the ideal).  Otherwise
       Solve over Q-bar (iu -> I, s5 -> Sqrt[5]), conversion back to K (or K(t) for a family), and the E7 certificates.  Every solution is
       verified EXACTLY by substitution into the equations.
   S5  each solution rebuilt as I_d in R_d (d <= 29) and verified EXACTLY to be a homogeneous 2I-cluster: an ideal, G-stable, containing n, with
       R/I the regular representation (character) of dimension 120; the family (IDX = 8) at six values of t and over K(t); V(I) = I/(mI + n) and
       the identification with the fixed point by Ito-Nakamura (I lies on E_rho iff rho is a summand of V(I)); the tangent weights from the
       pattern against e8lg-fix.m; the Galois controls for the seven isolated clusters: complex conjugation fixes I (I is defined over Q(sqrt5)),
       and T_h(sigma(I)) = I with sigma: sqrt5 -> -sqrt5 and h = mat(1 + i) (the twisted symmetry of e8k1x-build.wls S0).
   S6  (IDX = 8) the family on C: Pluecker degrees of the isotypic pieces; the special points of C (where V(I_t) acquires a second summand).
   TEST: reads the truncated build data/e8k1x-build-D17.m and processes the pattern truncated to degrees <= 16 (the charts, equations, solving,
   certificates and the substitution checks run on real data; the checks that need the full degree range are skipped, and printed as SKIP).
   FALLBACK (a test switch, after IDX and TEST if given: e8k1x-pattern.wls IDX [TEST] FALLBACK): every chart with equations that is not empty is
   solved by the fallback (Solve over Q-bar, conversion to K, the certificate certIso) instead of being read off the reduced lex basis, and
   the fallback solution is compared with the Groebner one; output data/e8k1x-pattern-<IDX>[-test]-fallback.m (never read by the analysis).
   The build file must carry "status" -> "OK" (written by e8k1x-build.wls only when all its checks passed); otherwise the task stops.
   Output: data/e8k1x-pattern-<IDX>.m (TEST: data/e8k1x-pattern-<IDX>-test.m), written ONLY when every check passed (it is the task's checkpoint);
   otherwise data/e8k1x-pattern-<IDX>-FAILED.m (diagnostics).  Both are removed at the start of a run.  PASS/FAIL lines, controls, SUMMARY,
   exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e8k1x-lib.wl"];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine];
IDX = If[Length[args] >= 1, ToExpression[args[[1]]], 0];
optArgs = StringTrim /@ Drop[args, Min[1, Length[args]]];
testMode = MemberQ[optArgs, "TEST"];
forceFallback = MemberQ[optArgs, "FALLBACK"];       (* test switch: force the Solve-over-Q-bar path (review k1x r1, MINOR-6) *)
If[! (IntegerQ[IDX] && 1 <= IDX <= 8 && SubsetQ[{"TEST", "FALLBACK"}, optArgs]), hardFail["usage: e8k1x-pattern.wls IDX [TEST] [FALLBACK], IDX = 1..8"]];
buildFile = dataDir <> If[testMode, "/e8k1x-build-D17.m", "/e8k1x-build.m"];
outFile = dataDir <> "/e8k1x-pattern-" <> ToString[IDX] <> If[testMode, "-test", ""] <> If[forceFallback, "-fallback", ""] <> ".m";
failFile = dataDir <> "/e8k1x-pattern-" <> ToString[IDX] <> If[testMode, "-test", ""] <> If[forceFallback, "-fallback", ""] <> "-FAILED.m";
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  removed the earlier ", f, " (this run rewrites the result only if every check passes)"]], {f, {outFile, failFile}}];
Print["e8k1x-pattern.wls   ", DateString[], "   E8 (2I) Part K1 over K = Q(i, sqrt5), stage 2: pattern ", IDX, If[testMode, "   TEST (truncated build, degrees <= 16)", ""],
  If[forceFallback, "   FALLBACK FORCED (test switch)", ""], ";  $Version ", $Version];
If[! Global`pkgFileExistsQ[buildFile], hardFail["the build data " <> buildFile <> " is missing (run e8k1x-build.wls first)"]];
bd = Global`pkgGet[buildFile];
{irrNames, dims, nodeChar, Cart, adj, msD, Dmax, fullBuild, UU, UUk, CU, nB, TTgens, TTreps, clSizeD, hTw} =
  {"irrNames", "dims", "nodeChar", "Cart", "adj", "msD", "Dmax", "full", "UU", "UUk", "CU", "nB", "TTgens", "TTreps", "clSizeD", "hTw"} /. bd;
trans = Association["trans" /. bd];
buildStatus = "status" /. bd;
chk["build data: written by a build whose checks all passed (status OK), " <> If[testMode, "the truncated build (Dmax = 17)", "the full build (Dmax = 30)"] <> ", 9 irreducible representations, the slots of degrees <= Dmax - 1",
  buildStatus === "OK" && If[testMode, Dmax == 17 && ! fullBuild, Dmax == 30 && TrueQ[fullBuild]] && Length[UU] == Dmax && Length[irrNames] == 9];
If[buildStatus =!= "OK", hardFail["the build file " <> buildFile <> " does not carry status OK (status: " <> ToString[buildStatus] <> "): rerun the build (FORCE=1 FORCE_BUILD=1 bash submit.sh todo)"]];
If[! (If[testMode, Dmax == 17, Dmax == 30]), hardFail["wrong build file"]];
ncl = 9; rk = 8; nG = 120;
fr = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-frame.m"]; {kAt, kC, ptNames} = {"kAt", "kC", "ptNames"} /. fr;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-fix.m"]; {pts, wtsFix, cN} = {"pts", "weights", "cN"} /. fx;
MKcand = "MK" /. Global`pkgGet[PROJ <> "/work/eki/data/e8lg-mkformula.m"];
np = Length[pts];
TTgens4 = Map[toK4, TTgens, {2}]; TTreps4 = Map[toK4, TTreps, {2}];
targetName = If[IDX <= np, ptNames[[IDX]], "C"];
Print["  target: ", targetName, If[IDX <= np, "  (curves " <> ToString[pts[[IDX, 2]]] <> ", weights/nu " <> ToString[pts[[IDX, 3]]] <> ")", "  (the curve E_" <> ToString[cN] <> ")"]];

(* ============================== S3  the pattern ============================== *)
section["S3  the predicted quotient pattern"];
degListOf[chP_] := Module[{e = Expand[chP /. q -> 1/qq]}, If[PolynomialQ[e, qq] && andAll[NonNegative /@ CoefficientList[e, qq]],
    Flatten[Table[ConstantArray[d, Coefficient[e, qq, d]], {d, 0, Exponent[e, qq]}]], $Failed]];
patOfChars[chs_] := Association[Flatten[Table[Module[{dl = degListOf[chs[[a]]]}, If[dl === $Failed, {{-1, a} -> -1}, Table[{d, a} -> Count[dl, d], {d, Union[dl]}]]], {a, ncl}], 1]];
predPat = Join[Table[patOfChars[Table[Expand[Sum[MKcand[[k, a]] q^(kAt[[p, k]]), {k, rk + 1}]], {a, ncl}]], {p, np}],
   {patOfChars[Table[Expand[Sum[MKcand[[k, a]] q^(kC[[k, 1]]), {k, rk + 1}]], {a, ncl}]]}];
patFull = predPat[[IDX]];
chk["the candidate McKay matrix predicts at the seven points and on C characters sum_d mult_d q^-d with nonnegative multiplicities, total dimension 120, all degrees <= 29, the trivial representation only in degree 0",
  FreeQ[predPat, -1] && andAll[Table[Total[KeyValueMap[dims[[#1[[2]]]] #2 &, pt]] == nG && Max[Keys[pt][[All, 1]]] <= 29 && Lookup[pt, Key[{0, 1}], 0] == 1 && Count[Keys[pt], {_, 1}] == 1, {pt, predPat}]]];
pat = KeySelect[patFull, #[[1]] <= Dmax - 1 &];
chk["the pattern respects the multiplicities: pat(d, rho) <= ms(d, rho) in every slot of degree <= " <> ToString[Dmax - 1], andAll[KeyValueMap[#2 <= msD[[#1[[1]] + 1, #1[[2]]]] &, pat]]];
Print["  pattern (degree lists): ", Table[irrNames[[a]] -> Sort[Flatten[Table[ConstantArray[k[[1]], pat[k]], {k, Select[Keys[pat], #[[2]] == a &]}]]], {a, ncl}]];

(* ============================== S4  charts ============================== *)
section["S4  Schubert charts and the ideal conditions, solved exactly over K"];
slotsAll = Flatten[Table[{d, a}, {d, 0, Dmax - 1}, {a, ncl}], 1];
chartEqs[pt_, piv_] := Module[{vars = {}, Psi = <||>, Ker = <||>, eqs = {}, ms, qv, pv, M},
   Do[ms = msD[[s[[1]] + 1, s[[2]]]]; If[ms > 0, qv = Lookup[pt, Key[s], 0];
     Which[qv == ms, Psi[s] = IdentityMatrix[ms]; Ker[s] = {}, qv == 0, Psi[s] = {}; Ker[s] = IdentityMatrix[ms],
      True, pv = piv[s]; M = ConstantArray[0, {qv, ms}]; Do[M[[r, pv[[r]]]] = 1, {r, qv}];
       Do[If[! MemberQ[pv, c] && c > pv[[r]], M[[r, c]] = Unique["u"]; AppendTo[vars, M[[r, c]]]], {r, qv}, {c, ms}];
       Psi[s] = M; Ker[s] = Table[UnitVector[ms, c] - Sum[M[[r, c]] UnitVector[ms, pv[[r]]], {r, qv}], {c, Complement[Range[ms], pv]}]]], {s, slotsAll}];
   Do[If[msD[[d + 1, b]] > 0 && Ker[{d, b}] =!= {},
     Do[If[adj[[a, b]] == 1 && msD[[d + 2, a]] > 0 && Psi[{d + 1, a}] =!= {},
       Do[eqs = Join[eqs, Flatten[Psi[{d + 1, a}] . Sum[kr[[i]] trans[{d, b, i, a}][[vv, k]], {i, msD[[d + 1, b]]}]]], {kr, Ker[{d, b}]}, {vv, 2}, {k, dims[[a]]}]], {a, ncl}]], {d, 0, Dmax - 2}, {b, ncl}];
   eqs = DeleteCases[rd /@ eqs, 0];
   {vars, eqs, Ker}];
fieldRel = {iu^2 + 1, s5^2 - 5};
gbLex[vars_, eqs_] := GroebnerBasis[Join[eqs, fieldRel], Join[vars, {iu, s5}], MonomialOrder -> Lexicographic];
emptyQ[vars_, eqs_] := Which[eqs === {}, False, vars === {}, True, True, gbLex[vars, eqs] === {1}];
(* the unique-solution form of the reduced lex basis: {u_i - p_i(iu, s5)} plus the field relations; returns the rules or $Failed *)
uniqueFromGB[vars_, gb_] := Module[{lin, rest, rules},
   lin = Select[gb, ! FreeQ[#, Alternatives @@ vars] &]; rest = Complement[gb, lin];
   (* the field part must generate the ideal (iu^2 + 1, s5^2 - 5): compared by the reduced lex bases, not literally (normalisation-proof) *)
   If[rest === {} || GroebnerBasis[rest, {iu, s5}, MonomialOrder -> Lexicographic] =!= GroebnerBasis[fieldRel, {iu, s5}, MonomialOrder -> Lexicographic] ||
      Length[lin] != Length[vars], Return[$Failed]];
   rules = Table[Module[{vs = Select[vars, ! FreeQ[e, #] &], c}, If[Length[vs] != 1 || Exponent[e, vs[[1]]] != 1, Return[$Failed, Module]];
      c = Coefficient[e, vs[[1]]]; If[! ratQ[c] || c == 0, Return[$Failed, Module]]; vs[[1]] -> rd[-(e - c vs[[1]])/c]], {e, lin}];
   If[! FreeQ[rules, $Failed] || Sort[rules[[All, 1]]] =!= Sort[vars] || ! FreeQ[rules[[All, 2]], Alternatives @@ vars], $Failed, rules]];
(* the E7 certificate for a solution from Solve: every u_i - p_i(iu, s5) lies in the ideal (eqs, field relations) *)
certIso[vars_, eqs_, rules_] := Module[{ord = Join[vars, {iu, s5}], gb}, gb = GroebnerBasis[Join[eqs, fieldRel], ord, MonomialOrder -> Lexicographic];
   andAll[Table[PolynomialReduce[v - (v /. rules), gb, ord, MonomialOrder -> Lexicographic][[2]] === 0, {v, vars}]]];
nEmpty = 0; nCharts = 0; nSolveFail = 0; nConvFail = 0; nVerFail = 0; raw = {}; chartLog = {}; certLog = {}; methodLog = {}; fbAgree = {};
slotsVar = Select[Keys[pat], 0 < pat[#] < msD[[#[[1]] + 1, #[[2]]]] &];
chartsPer = Table[Subsets[Range[msD[[s[[1]] + 1, s[[2]]]]], {pat[s]}], {s, slotsVar}];
Print["  variable slots {d, rho} (0 < pat < ms): ", Table[{s[[1]], irrNames[[s[[2]]]]}, {s, slotsVar}], ";  charts: ", Times @@ (Length /@ chartsPer)];
Do[Module[{piv = AssociationThread[slotsVar -> pv], vars, eqs, Ker, gb, sols, rules, ver, gbRules},
   nCharts++; {vars, eqs, Ker} = chartEqs[pat, piv];
   Which[
    eqs =!= {} && vars === {}, nEmpty++,                                   (* a nonzero constant equation: empty *)
    eqs === {},                                                            (* no equations: the whole cell, every coordinate free *)
     rules = Thread[vars -> Table[Symbol["t" <> ToString[i]], {i, Length[vars]}]];
     AppendTo[raw, {pat, piv, Length[vars], Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Map[nrmT, Ker[s] /. rules, {2}]]], {d, 0, Dmax - 1}, {a, ncl}]}];
     AppendTo[chartLog, {Length[vars], 0, Length[vars]}]; AppendTo[certLog, True]; AppendTo[methodLog, "whole cell (no equations)"],
    True,
     gb = gbLex[vars, eqs];
     If[gb === {1}, nEmpty++,
      gbRules = uniqueFromGB[vars, gb];
      rules = If[forceFallback, $Failed, gbRules];                       (* FALLBACK: skip the Groebner read-off *)
      If[rules =!= $Failed,
       ver = andAll[ztK /@ (eqs /. rules)];
       If[! ver, nVerFail++; Print["  exact verification FAILED: chart ", pv],
        AppendTo[raw, {pat, piv, 0, Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Map[rd, Ker[s] /. rules, {2}]]], {d, 0, Dmax - 1}, {a, ncl}]}];
        AppendTo[chartLog, {Length[vars], Length[eqs], 0}]; AppendTo[certLog, True]; AppendTo[methodLog, "lex Groebner basis {u - p(iu, s5)}: unique solution"]],
       (* fallback: Solve over Q-bar *)
       sols = Quiet[Solve[Thread[(eqs /. {iu -> I, s5 -> Sqrt[5]}) == 0], vars]];
       If[! ListQ[sols], nSolveFail++; Print["  Solve failed: chart ", pv],
        Do[Module[{free, tr, conv},
           free = Complement[vars, sol[[All, 1]]]; tr = Thread[free -> Table[Symbol["t" <> ToString[i]], {i, Length[free]}]];
           conv = Map[#[[1]] -> toKT[#[[2]] /. tr] &, sol];
           If[! FreeQ[conv, $Failed], nConvFail++; Print["  conversion to K failed: chart ", pv, " ", sol],
            rules = Join[conv, tr];
            ver = andAll[ztT /@ (eqs /. rules)];
            If[! ver, nVerFail++; Print["  exact verification FAILED: chart ", pv],
             AppendTo[raw, {pat, piv, Length[free], Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Map[nrmT, Ker[s] /. rules, {2}]]], {d, 0, Dmax - 1}, {a, ncl}]}];
             AppendTo[chartLog, {Length[vars], Length[eqs], Length[free]}];
             AppendTo[methodLog, "Solve over Q-bar"];
             If[forceFallback && Length[free] == 0 && gbRules =!= $Failed, AppendTo[fbAgree, andAll[Table[ztT[(v /. rules) - (v /. gbRules)], {v, vars}]]]];
             AppendTo[certLog, If[Length[free] == 0, Length[sols] == 1 && certIso[vars, eqs, rules], False]]]]], {sol, sols}]]]]]], {pv, Tuples[chartsPer]}];
Print["  charts ", nCharts, ";  decided empty: ", nEmpty, ";  solutions ", Length[raw], " (free-parameter counts ", Tally[raw[[All, 3]]], ");  {#vars, #eqs, #free}: ", chartLog, ";  methods: ", methodLog, tm[]];
chk["every non-empty chart gave solutions over K (or K(t)) that were verified EXACTLY in the chart equations; Solve/conversion never failed", nSolveFail == 0 && nConvFail == 0 && nVerFail == 0 && raw =!= {}];
chk["every non-empty chart is certified complete: an isolated solution is the whole solution set of its chart (u_i - p_i in the ideal), a family fills its whole cell (no equations)",
  Length[certLog] == Length[raw] && andAll[certLog]];
chk["no solution has two or more free parameters (the fixed locus of Z is at most one-dimensional)", raw === {} || Max[raw[[All, 3]]] <= 1];
If[forceFallback,
  chk["FALLBACK (forced): at least one chart with equations was solved by Solve over Q-bar with the conversion to K and the certificate certIso (methods " <> ToString[Union[methodLog]] <> ")",
   MemberQ[methodLog, "Solve over Q-bar"]];
  chk["FALLBACK (forced): every isolated Solve solution, converted to K, equals the unique solution read off the reduced lex Groebner basis (" <> ToString[Length[fbAgree]] <> " charts)",
   fbAgree =!= {} && andAll[fbAgree]]];
If[! testMode,
  chk[If[IDX <= np, "exactly ONE solution, isolated (the cluster at " <> targetName <> ")", "exactly two solutions: a one-parameter family (the cell A^1) and one isolated cell point (C = P^1)"],
   If[IDX <= np, Length[raw] == 1 && raw[[1, 3]] == 0, Sort[raw[[All, 3]]] === {0, 1}]],
  Print["  (TEST) solutions of the truncated system: ", Length[raw], ", free-parameter counts ", raw[[All, 3]]]];
(* controls of the solving machinery, on the first chart with equations *)
Module[{withEq = Select[Range[Length[raw]], chartLog[[#, 2]] > 0 &]},
  If[withEq =!= {}, Module[{s = raw[[withEq[[1]]]], vars, eqs, Ker, gb, rules},
     {vars, eqs, Ker} = chartEqs[pat, s[[2]]]; gb = gbLex[vars, eqs]; rules = uniqueFromGB[vars, gb];
     If[rules =!= $Failed,
      ctrl["the first solved chart with one coordinate shifted by 1 violates its equations exactly", ! andAll[ztK /@ (eqs /. MapAt[rd[# + 1] &, rules, {1, 2}])]];
      ctrl["the same chart with the extra equation u_1 = u_1(solution) + 1 is decided empty by the Groebner basis", emptyQ[vars, Append[eqs, rd[vars[[1]] - (vars[[1]] /. rules) - 1]]]];
      ctrl["the uniqueness certificate (ideal membership of u_i - p_i) fails for a wrong point (first coordinate + 1)", ! certIso[vars, eqs, MapAt[rd[# + 1] &, rules, {1, 2}]]],
      Print["  (the first chart with equations has a non-unique solution set: the solving controls are not applicable)"]]],
   Print["  (no chart with equations: the solving controls are not applicable)"]]];

(* ============================== S5  the clusters ============================== *)
section["S5  the solutions as clusters: exact verification, V(I), identification, tangent weights, Galois controls"];
r1Times4[B4_] := Table[Join[Map[Append[#, 0] &, B4[[k]]], Map[Prepend[#, 0] &, B4[[k]]]], {k, 4}];          (* x B, y B *)
join4[A4_, B4_] := Table[Join[A4[[k]], B4[[k]]], {k, 4}];
nonEmpty4[A4_] := A4[[1]] =!= {};
rk4[A4_] := If[! nonEmpty4[A4], 0, rkKfrom4[A4]];
toK4r[rows_] := If[rows === {}, {{}, {}, {}, {}}, toK4[rows]];
basesOf[kerT_] := Table[Join @@ Table[If[kerT[[d + 1, a]] === {}, {}, Flatten[Table[Map[rd, kr . UUk[[d + 1, a, k]]], {kr, kerT[[d + 1, a]]}, {k, dims[[a]]}], 1]], {a, ncl}], {d, 0, Dmax - 1}];
basesOfT[kerT_] := Table[Join @@ Table[If[kerT[[d + 1, a]] === {}, {}, Flatten[Table[Map[nrmT, kr . UUk[[d + 1, a, k]]], {kr, kerT[[d + 1, a]]}, {k, dims[[a]]}], 1]], {a, ncl}], {d, 0, Dmax - 1}];
nB4 = Map[toK4r, nB[[1 ;; Dmax]]];
idealQ[b4_] := andAll[Table[If[! nonEmpty4[b4[[d + 1]]], True, rk4[join4[b4[[d + 2]], r1Times4[b4[[d + 1]]]]] == rk4[b4[[d + 2]]]], {d, 0, Dmax - 2}]];
stableQ[b4_] := andAll[Table[! nonEmpty4[b4[[d + 1]]] || rk4[join4[b4[[d + 1]], dot4[b4[[d + 1]], Map[Transpose, TTgens4[[d + 1, s]]]]]] == rk4[b4[[d + 1]]], {d, 0, Dmax - 1}, {s, 3}]];
containsNQ[b4_] := andAll[Table[! nonEmpty4[nB4[[d + 1]]] || rk4[join4[b4[[d + 1]], nB4[[d + 1]]]] == rk4[b4[[d + 1]]], {d, 0, Dmax - 1}]];
quotDims[b4_] := Table[d + 1 - rk4[b4[[d + 1]]], {d, 0, Dmax - 1}];
(* the trace of T on the subspace W (rows; T columns = images): reduced echelon basis R, trace of the pivot block of R T^T *)
trOn4[W_, T4_] := If[W === {}, 0, Module[{R, pv, P4}, {R, pv} = rrefK[W]; P4 = dot4[toK4[R], Map[Transpose, T4]]; rd[fromK4[Map[Tr[#[[All, pv]]] &, P4]]]]];
charQ[b_] := andAll[Table[rd[Sum[rd[fromK4[Map[Tr, TTreps4[[d + 1, c]]]]] - trOn4[b[[d + 1]], TTreps4[[d + 1, c]]], {d, 0, Dmax - 1}] - If[c == 1, nG, 0]] === 0, {c, 9}]];
canon[b_] := Table[rrefK[b[[d + 1]]][[1]], {d, 0, Dmax - 1}];
clusterChecks[b_] := Module[{b4 = Map[toK4r, b]}, {idealQ[b4], stableQ[b4], containsNQ[b4], If[testMode, Null, charQ[b]], Total[quotDims[b4]]}];
clusterQ[b_] := Module[{c = clusterChecks[b]}, TrueQ[c[[1]] && c[[2]] && c[[3]] && c[[4]] && c[[5]] == nG]];
CU4 = Map[toK4r, CU, {2}];
multW4[W4_, d_, a_] := If[! nonEmpty4[W4] || CU4[[d + 1, a, 1]] === {}, 0, rk4[dot4[W4, Map[Transpose, CU4[[d + 1, a]]]]]];
VofI[b_] := Module[{b4 = Map[toK4r, b], res = {}}, Do[Module[{J4, mI, mJ},
     J4 = If[d == 0, nB4[[1]], If[nonEmpty4[b4[[d]]], If[nonEmpty4[nB4[[d + 1]]], join4[r1Times4[b4[[d]]], nB4[[d + 1]]], r1Times4[b4[[d]]]], nB4[[d + 1]]]];
     If[nonEmpty4[b4[[d + 1]]], Do[If[msD[[d + 1, a]] > 0, mI = multW4[b4[[d + 1]], d, a]; mJ = multW4[J4, d, a]; If[mI - mJ > 0, AppendTo[res, {d, a, mI - mJ}]]], {a, ncl}]]], {d, 0, Dmax - 1}]; res];
nodeOfIrr[a_] := Module[{p = Position[nodeChar, a]}, If[p === {}, 0, p[[1, 1]]]];
curvesOf[vi_] := Sort[DeleteCases[nodeOfIrr /@ Union[vi[[All, 2]]], 0]];
fmtV[vi_] := Table[{irrNames[[v[[2]]]], v[[1]]}, {v, vi}];
(* Galois controls on the reduced echelon bases: cj(I) = I (no iu), and T_h(sigma(I)) = I: coefficient j of a degree-d row is multiplied by
   h11^(d-j) h22^j (T_h x^(d-j) y^j = h11^(d-j) h22^j x^(d-j) y^j for the diagonal h) after sigma *)
twistRows[rows_, d_] := If[rows === {}, {}, Table[Table[rd[sg5K[r[[j + 1]]] hTw[[1, 1]]^(d - j) hTw[[2, 2]]^j], {j, 0, d}], {r, rows}]];
galoisQ[cn_] := {FreeQ[cn, iu], andAll[Table[rrefK[twistRows[cn[[d + 1]], d]][[1]] === cn[[d + 1]], {d, 0, Dmax - 1}]]};
(* tangent weights from the pattern: T_I Z = [H + q^2 Hbar - q^2 Hbar H Lambda]^G (e7k1x-analyse.wls S6) *)
tangentChar[pt_, adjM_] := Module[{dd = Union[Keys[pt][[All, 1]]], nr = Length[adjM], vec},
   vec[d_] := Table[Lookup[pt, Key[{d, a}], 0], {a, nr}];
   Expand[1 + q^2 - q^2 Sum[q^(d - e) ((1 + q^-2) vec[d] . vec[e] - q^-1 vec[d] . adjM . vec[e]), {d, dd}, {e, dd}]]];
weightsOf[tc_] := Module[{e = Expand[tc q^60]}, If[! (PolynomialQ[e, q] && andAll[(IntegerQ[#] && # >= 0) & /@ CoefficientList[e, q]]), $Failed,
    Sort[Flatten[Table[ConstantArray[k - 60, Coefficient[e, q, k]], {k, 0, Exponent[e, q]}]]]]];
kc[e_] := Module[{tg = Together[e]}, rd[Numerator[tg] finv[Denominator[tg]]]];
isoRaw = Select[raw, #[[3]] == 0 &]; famRaw = Select[raw, #[[3]] == 1 &];
isoB = Table[basesOf[Map[kc, s[[4]], {4}]], {s, isoRaw}];
result = <|"idx" -> IDX, "target" -> targetName, "pattern" -> Normal[pat], "nCharts" -> nCharts, "nEmpty" -> nEmpty, "chartLog" -> chartLog, "certLog" -> certLog, "methodLog" -> methodLog,
   "raw" -> raw, "test" -> testMode, "fallback" -> forceFallback|>;
isoInfo = Table[Module[{b = isoB[[i]], cc, vi, cn, gal},
    cc = clusterChecks[b];
    vi = If[testMode, Null, VofI[b]];
    cn = canon[b];
    gal = galoisQ[cn];
    <|"checks" -> cc, "V" -> vi, "canon" -> cn, "galois" -> gal, "hash" -> Hash[cn]|>], {i, Length[isoB]}];
Print["  isolated solutions: ", Length[isoB], ";  checks {ideal, G-stable, contains n, character of C[G], dim R/I}: ", isoInfo[[All, "checks"]], tm[]];
If[! testMode,
  chk["every isolated solution is a homogeneous 2I-cluster: an ideal, G-stable, containing n, R/I = C[G] (the character of the regular representation), dimension 120 (EXACT over K)",
   isoInfo =!= {} && andAll[Table[TrueQ[c[[1]] && c[[2]] && c[[3]] && c[[4]] && c[[5]] == nG], {c, isoInfo[[All, "checks"]]}]]];
  Do[Print["  isolated solution ", i, ": V(I) = ", fmtV[isoInfo[[i, "V"]]], " -> curves E", curvesOf[isoInfo[[i, "V"]]], ";  Galois {defined over Q(sqrt5), T_h sigma(I) = I}: ", isoInfo[[i, "galois"]]], {i, Length[isoInfo]}],
  chk["(TEST) every isolated solution of the truncated system satisfies the ideal condition and G-stability in degrees <= 16",
   andAll[Table[TrueQ[c[[1]] && c[[2]]], {c, isoInfo[[All, "checks"]]}]]];
  Print["  (TEST) contains n in degrees <= 16: ", isoInfo[[All, "checks", 3]], ";  Galois {no iu, T_h sigma(I) = I} on the truncated solutions: ", isoInfo[[All, "galois"]], " (INFO: a truncated solution need not be unique)"];
  Print["SKIP  (TEST) R/I = C[G], dimension 120, V(I), the identification, the tangent weights and the Galois CHECKS need the full degree range"]];
If[! testMode && IDX <= np,
  Module[{vi = isoInfo[[1, "V"]], tw},
   chk["V(I) puts the cluster at " <> targetName <> " (Ito-Nakamura): the curves E_k with nodeChar(k) in V(I) are exactly the curves through the point " <> ToString[DeleteCases[pts[[IDX, 2]], 0]],
    curvesOf[vi] === Sort[DeleteCases[pts[[IDX, 2]], 0]] && ! MemberQ[curvesOf[vi], cN]];
   tw = weightsOf[tangentChar[pat, adj]];
   Print["  tangent weights/nu from the pattern: ", tw, ";  e8lg-fix.m: ", Sort[wtsFix[[IDX]]/nu]];
   chk["the tangent space is two-dimensional with the weights of the fixed-point data e8lg-fix.m at " <> targetName, tw === Sort[wtsFix[[IDX]]/nu]];
   ctrl["the tangent formula detects a wrong pattern (the top piece moved one degree up)", Module[{top = Last[SortBy[Keys[pat], First]], pt2}, pt2 = KeyDrop[pat, {top}]; pt2[{top[[1]] + 1, top[[2]]}] = pat[top];
      weightsOf[tangentChar[pt2, adj]] =!= Sort[wtsFix[[IDX]]/nu]]];
   chk["Galois control 1: complex conjugation fixes the cluster, i.e. its reduced echelon bases have entries in Q(sqrt5) (Galois descent; all characters of 2I are real and the homogeneous cluster at the point is unique)",
    isoInfo[[1, "galois", 1]]];
   chk["Galois control 2: T_h(sigma(I)) = I in every degree (sigma: sqrt5 -> -sqrt5, h = mat(1 + i)): the twisted Galois symmetry of 2I fixes the homogeneous cluster at the point",
    isoInfo[[1, "galois", 2]]];
   ctrl["Galois control 2 is not vacuous: sigma(I) without the twist T_h differs from I in some degree", Module[{cn = isoInfo[[1, "canon"]]},
      ! andAll[Table[rrefK[Map[sg5K, cn[[d + 1]], {2}] /. {} -> {}][[1]] === cn[[d + 1]] || cn[[d + 1]] === {}, {d, 0, Dmax - 1}]]]];
   result["V"] = isoInfo[[1, "V"]]; result["tangent"] = tw; result["hash"] = isoInfo[[1, "hash"]]; result["canon"] = isoInfo[[1, "canon"]]; result["galois"] = isoInfo[[1, "galois"]]]];
(* controls of the verification, on the first isolated solution *)
If[isoB =!= {},
  Module[{b0 = isoB[[1]], b1, b2, b4x, dTop},
   b1 = b0; b1[[2]] = {{1, 0}};
   ctrl["the G-stability test rejects I_1 = span(x)", stableQ[Map[toK4r, b1]] === False];
   dTop = Max[Select[Range[Dmax], b0[[#]] =!= {} &]];
   If[dTop >= 2, b2 = b0; b2[[dTop]] = {}; ctrl["the ideal test rejects the first solution with its top nonzero piece (degree " <> ToString[dTop - 1] <> ") removed", idealQ[Map[toK4r, b2]] === False]];
   If[! testMode,
    b4x = b0; b4x[[13]] = Select[b0[[13]], rkK[Join[nB[[13]], {#}]] > rkK[nB[[13]]] &];
    ctrl["the n-containment test rejects the cluster with its degree-12 piece cut down to rows outside the span of the invariant f12", containsNQ[Map[toK4r, b4x]] === False];
    ctrl["the character test rejects the cluster with its degree-" <> ToString[dTop - 1] <> " piece removed", charQ[b2] === False]]]];
(* ---------- the family on C (IDX = 8) ---------- *)
If[IDX == 8 && famRaw =!= {},
  section["S6  the family on C: verification at six values of t and over K(t), Pluecker degrees, special points"];
  Module[{famKer = famRaw[[1, 4]], tVals = {3, 0, -1, 1/2, iu, s5}, famB, famBT, famPat = famRaw[[1, 1]], cDeg, nzDeg, famV, specialPts, specVals, viSpec, pluckerDeg, tsym,
     tDeg, varying},
   tsym = First[Cases[famKer, _Symbol?(StringStartsQ[SymbolName[#], "t"] &), Infinity]];
   famB[tv_] := basesOf[Map[kc, famKer /. tsym -> tv, {4}]];
   varying = Select[slotsAll, ! FreeQ[famKer[[#[[1]] + 1, #[[2]]]], tsym] &];
   Print["  the family's parameter ", tsym, " varies the slots {d, rho}: ", Table[{s[[1]], irrNames[[s[[2]]]]}, {s, varying}]];
   If[! testMode,
    chk["the family is a 2I-cluster at t = 3, 0, -1, 1/2, i and sqrt5 (EXACT over K)", andAll[Table[clusterQ[famB[tv]], {tv, tVals}]]];
    famV = VofI[famB[3]]; Print["  family at t = 3: V(I) = ", fmtV[famV], " -> curves E", curvesOf[famV]];
    chk["the family lies on C: V(I_3) = {6 in degree 15} (the irreducible representation of the trivalent node E_" <> ToString[cN] <> ")", famV === {{15, nodeChar[[cN]], 1}}]];
   famBT = basesOfT[famKer];
   tDeg = Select[Range[0, Dmax - 1], ! FreeQ[famBT[[# + 1]], tsym] &];
   chk["over K(t): the family's pieces have the pattern ranks for generic t (block rank over Q(t)) and the ideal condition holds identically in t (degrees " <> ToString[tDeg] <> " involve t)",
    andAll[Table[If[MemberQ[tDeg, d], rkTblock[famBT[[d + 1]]] == Total[Table[dims[[a]] (msD[[d + 1, a]] - Lookup[famPat, Key[{d, a}], 0]), {a, ncl}]], True], {d, 0, Dmax - 1}]] &&
     andAll[Table[If[MemberQ[tDeg, d] || MemberQ[tDeg, d + 1], famBT[[d + 1]] === {} || rkTblock[Join[famBT[[d + 2]], Join[Map[Append[#, 0] &, famBT[[d + 1]]], Map[Prepend[#, 0] &, famBT[[d + 1]]]]]] == rkTblock[famBT[[d + 2]]], True], {d, 0, Dmax - 2}]]];
   pluckerDeg[rows_] := Module[{r = Length[rows], mins, rd2, den},
     If[r == 0, Return[0]]; mins = DeleteCases[Map[nrmT, Flatten[Minors[rows, r]]], _?(ztT[#] &)]; If[mins === {}, Return[$Failed]];
     rd2 = ratDen /@ mins; den = PolynomialLCM @@ rd2[[All, 2]];
     mapDegK[Table[rd[Together[x[[1]] den/x[[2]]]], {x, rd2}], tsym]];
   cDeg = Table[If[msD[[d + 1, a]] == 0 || famKer[[d + 1, a]] === {} || Lookup[famPat, Key[{d, a}], 0] == 0, 0, pluckerDeg[famKer[[d + 1, a]]]], {d, 0, Dmax - 1}, {a, ncl}];
   nzDeg = Select[Flatten[Table[{d, irrNames[[a]], cDeg[[d + 1, a]]}, {d, 0, Dmax - 1}, {a, ncl}], 1], #[[3]] =!= 0 &];
   Print["  nonzero Pluecker degrees {d, rho, deg} along C: ", nzDeg];
   chk["the family's parametrisation is injective: the cell coordinate appears linearly in the Ker rows", Module[{v = Select[Flatten[famKer], ! FreeQ[#, tsym] &]},
      v =!= {} && andAll[Table[PolynomialQ[Together[x], tsym] && Exponent[Together[x], tsym] == 1, {x, v}]]]];
   ctrl["the Pluecker degree detects a reparametrisation of degree 2 (t -> t^2 on the varying slot)", pluckerDeg[famKer[[varying[[1, 1]] + 1, varying[[1, 2]]]] /. tsym -> tsym^2] === 2];
   If[! testMode,
    chk["deg R_rho|_C = delta_{rho, 6}: only the degree-15 piece of the tautological bundle of the trivalent node (6) has degree 1 on C (as the F_p run: {{15, 6, 1}})",
     FreeQ[cDeg, $Failed] && nzDeg === {{15, "6", 1}}];
    (* the special points of C in the cell: rank drops of the U-coordinates of E_11 (m I_(d-1) + n_d)(t) *)
    specialPts = Module[{out = {}}, Do[Module[{J = Join[If[d == 0, {}, Join[Map[Append[#, 0] &, famBT[[d]]], Map[Prepend[#, 0] &, famBT[[d]]]]], nB[[d + 1]]], M, rg, mins, g},
        If[! FreeQ[J, tsym], Do[If[msD[[d + 1, a]] > 0,
           M = Map[nrmT, J . Transpose[CU[[d + 1, a]]], {2}];
           rg = rkTblock[M];
           If[0 < rg, mins = DeleteCases[Map[nrmT, Flatten[Minors[M, rg]]], _?(ztT[#] &)];
            g = gcdListK[Table[ratDen[m][[1]], {m, mins}], tsym];
            If[Exponent[g, tsym] > 0, AppendTo[out, {d, a, g, rg}]]]], {a, ncl}]]], {d, 0, Dmax - 1}]; out];
    Print["  rank drops along the cell {degree, irrep, gcd of the maximal minors, generic rank}: ", Table[{s[[1]], irrNames[[s[[2]]]], s[[3]], s[[4]]}, {s, specialPts}]];
    specVals = Union[Flatten[Table[toK /@ (tsym /. Solve[(s[[3]] /. {iu -> I, s5 -> Sqrt[5]}) == 0, tsym]), {s, specialPts}]]];
    Print["  special values of t: ", specVals];
    chk["the special values of t are in K", specVals =!= {} && FreeQ[specVals, $Failed]];
    viSpec = Table[VofI[famB[tv]], {tv, specVals}];
    Print["  V(I) at the special points: ", Table[{specVals[[i]], fmtV[viSpec[[i]]]}, {i, Length[specVals]}]];
    Module[{nbr = Sort[nodeChar[[Select[Range[rk], Cart[[cN, #]] == -1 &]]]]},
     chk["exactly three special points of C in the cell, where V(I) = 6 + one of the irreps " <> ToString[irrNames[[nbr]]] <> " of the three curves meeting C (each once): C & E_2, C & E_4, C & E_8",
      Length[specVals] == 3 && Sort[Table[Complement[vi[[All, 2]], {nodeChar[[cN]]}], {vi, viSpec}]] === Sort[List /@ nbr] && andAll[Table[MemberQ[vi, {15, nodeChar[[cN]], 1}], {vi, viSpec}]]]];
    result["special"] = Table[{specVals[[i]], viSpec[[i]]}, {i, Length[specVals]}]; result["famV"] = famV];
   result["pluecker"] = nzDeg; result["cDeg"] = cDeg; result["famPat"] = Normal[famPat];
   If[! testMode && isoRaw =!= {},
    Module[{vi = isoInfo[[1, "V"]]},
     Print["  the cell point: V(I) = ", fmtV[vi], " -> curves E", curvesOf[vi], ";  Galois (INFO, C is pointwise fixed, so no uniqueness): ", isoInfo[[1, "galois"]]];
     chk["the isolated solution of the C pattern (the cell point completing the cell A^1 to C = P^1) is a 2I-cluster on C and on no other curve (V(I) = 6 in degree 15)",
      TrueQ[isoInfo[[1, "checks", 1]] && isoInfo[[1, "checks", 2]] && isoInfo[[1, "checks", 3]] && isoInfo[[1, "checks", 4]] && isoInfo[[1, "checks", 5]] == nG] && vi === {{15, nodeChar[[cN]], 1}}];
     result["cellPointV"] = vi; result["cellPointHash"] = isoInfo[[1, "hash"]]]]]];
If[IDX == 8 && famRaw === {} && ! testMode, chk["the C pattern has a one-parameter family", False]];
result["isoChecks"] = isoInfo[[All, "checks"]];
result["status"] = If[nFail == 0 && nCtrlSeen == nCtrl, "OK", "FAILED"];
Global`pkgPut[Normal[result], If[nFail == 0 && nCtrlSeen == nCtrl, outFile, failFile]];
Print["  written ", If[nFail == 0 && nCtrlSeen == nCtrl, outFile, failFile], tm[]];
finish[];
