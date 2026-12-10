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
(* levi-S3.wls [key=value ...] -- STANAGE TASK levi-S3 of workflow lr8c1 (E8 Iritani form, stage 3, C1), prepared by agent c1-pre, 15 Oct 2026.
   THE LEVI IDENTITY S_3(Q, w) = w3 + R_3 BY FULL EXPANSION, as an identity of Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8]
   (the eighth Levi identity of LR8/a1 item (1); the other seven are proved by a1-levi.wls, P/work/route2e8/lr8/a1).  The method is a1-levi.wls
   L2 (P/work/route2e8/lr8/a1/scripts/a1-levi.wls b76da8b5.., itself E7's steps156-a A2), re-implemented here with CHECKPOINT/RESUME:
     S_i(Q, w) := sum over omega in W(omega_i) of Q^(omega_i - omega) w^(Cart . omega)   (the orbit sum; the orbit by orbitRoot of a1-lib.wl);
     the Levi form S_i = s_i + R_i of agent lr (data/e8-levi-i.m, P/work/route2e8/s0/lr/data) with a1 = e_1(e), a2 = e_2(e)/Q1, b_k = e_k(f)/N_k,
     g = g1 + g2, w3 = w3 replaced by the arm variables e, f, g written as Laurent monomials in w (leviToW, a1-lib.wl verbatim);
     the monomials of s_i + R_i (MonomialList, deterministic order) are expanded in blocks of BLOCK and accumulated; the accumulated sum is
     compared with the orbit sum: identity <=> the difference is 0 (and the expanded form has exactly the orbit's terms).
   Self-contained: reads only DATADIR/e8-levi-<i>.m and DATADIR/e8-group-data.m (sha256 checked against the values below); writes only
   OUTDIR/levi-S<i>-result.m and CKPTDIR/ckpt-S<i>-*.mx/.ok.  Paths default to the folder of this script (found from First[$ScriptCommandLine]).
   ARGUMENTS (key=value; none starts with "-"):
     orbit=3        the orbit i (1..8; the task is i = 3; the others are for validating this script against a1's results)
     block=500      at most this many monomials per Expand block
     maxswell=200000  and at most this many generated terms per block (memory: about 4 KB per generated term in one Expand on 13.0)
     merge=10       the block results are summed in groups of MERGE before being added to the partial sum (fewer merges with the big sum)
     ckpt=2000      write a checkpoint after every CKPT monomials (rounded to whole blocks); 0 = never
     budget=8400    soft budget in seconds: after a block, if the run time exceeds it, write a checkpoint and exit with code 3 (RESUMABLE)
     stopAfter=N    TEST ONLY: stop after N monomials (checkpoint written), exit code 6
     limit=N        PILOT ONLY: process only the first N monomials, no final comparison (rates and memory only)
     control=skip   CONTROL ONLY: skip block 2 (the final identity must then FAIL; use resume=no and a separate ckptdir)
     resume=yes|no  default yes: resume from the newest valid checkpoint of this orbit and block size if one exists
     datadir=, outdir=, ckptdir=   absolute paths (default: <script folder>/data, /out, /ckpt)
   EXIT CODES: 0 = ALL CHECKS PASSED (identity proved), 1 = SOME CHECKS FAILED, 3 = budget reached (resume), 5 = pilot done, 6 = test stop,
   2 = bad input (4 is run-guarded.sh's start-up failure, 124/125 tc-launch.wls's time/memory limits).  Judge by the log: "PASS  L2 ..." and "ALL CHECKS PASSED". *)
$HistoryLength = 0;
T0 = AbsoluteTime[];
scriptPath = ExpandFileName[First[$ScriptCommandLine]];
here = StringReplace[DirectoryName[scriptPath], "\\" -> "/"]; If[! StringEndsQ[here, "/"], here = here <> "/"];
kv = Association[Map[Module[{p = StringSplit[#, "=", 2]}, If[Length[p] == 2, p[[1]] -> p[[2]], # -> "yes"]] &, Rest[$ScriptCommandLine]]];
getI[k_, d_] := If[KeyExistsQ[kv, k], ToExpression[kv[k]], d];
orbit = getI["orbit", 3]; blk = getI["block", 500]; maxSw = getI["maxswell", 200000]; mrg = getI["merge", 10]; ckEvery = getI["ckpt", 2000]; budget = getI["budget", 8400];
stopAfter = getI["stopAfter", Infinity]; limitN = getI["limit", Infinity]; control = Lookup[kv, "control", "none"]; doResume = Lookup[kv, "resume", "yes"] =!= "no";
dataDir = Lookup[kv, "datadir", here <> "data"]; outDir = Lookup[kv, "outdir", here <> "out"]; ckDir = Lookup[kv, "ckptdir", here <> "ckpt"];
Scan[If[! Global`pkgDirectoryQ[#], Global`pkgCreateDirectory[#, CreateIntermediateDirectories -> True]] &, {outDir, ckDir}];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
tm[] := Round[AbsoluteTime[] - T0, 0.1];
memMB[] := Round[MaxMemoryUsed[]/2.^20, 0.1];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Print["levi-S3.wls   ", DateString[], "   ", $Version, "   machine ", $MachineName, "   processors ", $ProcessorCount];
Print["  args ", kv, ";  orbit ", orbit, ", block ", blk, ", maxswell ", maxSw, ", merge ", mrg, ", checkpoint every ", ckEvery, " monomials, budget ", budget, " s, stopAfter ", stopAfter, ", limit ", limitN, ", control ", control, ", resume ", doResume];
Print["  script ", scriptPath, "   sha256 ", sha[scriptPath]];
Print["  datadir ", dataDir, ";  outdir ", outDir, ";  ckptdir ", ckDir];
If[! MemberQ[Range[8], orbit] || ! IntegerQ[blk] || blk < 1, Print["FAIL  bad arguments"]; Exit[2]];

(* ---------------- inputs (sha256 as recorded by LR8/a1 REPORT section 1 and the project) ---------------- *)
leviSha = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
groupSha = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
leviFile = dataDir <> "/e8-levi-" <> ToString[orbit] <> ".m"; groupFile = dataDir <> "/e8-group-data.m";
If[! Global`pkgFileExistsQ[leviFile] || ! Global`pkgFileExistsQ[groupFile], Print["FAIL  input missing: ", leviFile, " or ", groupFile]; Exit[2]];
If[! chk["input e8-levi-" <> ToString[orbit] <> ".m is agent lr's file (sha256 " <> StringTake[leviSha[[orbit]], 16] <> "...)", sha[leviFile] === leviSha[[orbit]]], Exit[2]];
If[! chk["input e8-group-data.m is the project's file (sha256 4a1066735fd39e54...)", sha[groupFile] === groupSha], Exit[2]];
gd8 = Global`pkgGet[groupFile]; Cart = "Cart" /. gd8; fw = Inverse[Cart];
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
QQ = Array[Qv, 8];
levSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS};
(* Weyl orbits: VERBATIM from a1-lib.wl (= lr-lib.wl orbitRoot) *)
orbitRoot[i_] := Module[{cart = Cart, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fw;
   lam0 = UnitVector[rk, i];
   pend = <|(lam0 . hvec) -> {lam0}|>;
   While[Length[pend] > 0,
    h = Max[Keys[pend]]; L = Union[pend[h]]; pend = KeyDrop[pend, h];
    AppendTo[out, L];
    Do[sub = Pick[L, Positive[L[[All, k]]]];
     If[Length[sub] > 0,
      ch = sub - Outer[Times, sub[[All, k]], cart[[k]]];
      hs = ch . hvec;
      grpH = GatherBy[Range[Length[ch]], hs[[#]] &];
      Do[Module[{hh = hs[[First[idx]]]}, pend[hh] = Join[Lookup[pend, hh, {}], ch[[idx]]]], {idx, grpH}]],
     {k, rk}]];
   lamAll = Join @@ out;
   Developer`ToPackedArray[lamAll . fw]];
(* arm variables as Laurent monomials in w (a1-lib.wl, verbatim) *)
eW = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
fW = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
gW = {wv[8], Qv[8] wv[3]/wv[8]};
leviToW = {aS[1] -> Total[eW], aS[2] -> SymmetricPolynomial[2, eW]/Qv[1],
   bS[1] -> Total[fW], bS[2] -> SymmetricPolynomial[2, fW]/Qv[7], bS[3] -> SymmetricPolynomial[3, fW]/(Qv[7]^2 Qv[6]),
   bS[4] -> SymmetricPolynomial[4, fW]/(Qv[7]^3 Qv[6]^2 Qv[5]), gS -> Total[gW], W3 -> wv[3]};
SofQwSym[i_, C_] := Module[{lam = C . Cart, m = ConstantArray[fw[[i]], Length[C]] - C},
   Total[Table[(Times @@ (QQ^m[[r]])) (Times @@ (Array[wv, 8]^lam[[r]])), {r, Length[C]}]]];
nT[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];
armSyms = {{aS[1], aS[2]}, {bS[1], bS[2], bS[3], bS[4]}, {gS}};
armPart[mon_, a_] := Times @@ (armSyms[[a]]^Exponent[mon, armSyms[[a]]]);
armVarsSub = {aS[1] -> Total[Array[ev, 3]], aS[2] -> SymmetricPolynomial[2, Array[ev, 3]], bS[1] -> Total[Array[fv, 5]],
   bS[2] -> SymmetricPolynomial[2, Array[fv, 5]], bS[3] -> SymmetricPolynomial[3, Array[fv, 5]], bS[4] -> SymmetricPolynomial[4, Array[fv, 5]],
   gS -> Total[Array[gv, 2]]};
armCount[p_] := armCount[p] = nT[Expand[p /. armVarsSub]];
swellOfMon[m_] := Times @@ Table[armCount[armPart[m, a]], {a, 3}];

(* ---------------- the Levi form and its monomials ---------------- *)
dat = Global`pkgGet[leviFile];
If[! chk["the Levi file is the form of S_" <> ToString[orbit] <> " (key i)", dat["i"] === orbit], Exit[2]];
S = Expand[dat["S"] /. gradeTag -> 1];
(* the monomials of the Laurent polynomial s_i + R_i: the terms of its expanded form (W3 appears with exponents -6..1, so MonomialList with
   W3 -> 1/wI, as in a1-levi.wls, returns the WHOLE of S_3 as one element: s_3 = W3 gives the non-polynomial 1/wI; a1's S_3 swell count
   113721769 is that one element's product of arm counts at the maximal exponents, not the sum over the monomials) *)
Se = Expand[S]; mons = If[Head[Se] === Plus, List @@ Se, {Se}];
If[! chk["the " <> ToString[Length[mons]] <> " terms of the expanded s_" <> ToString[orbit] <> " + R_" <> ToString[orbit] <> " are monomials (free of Plus) and sum to it",
    AllTrue[mons, FreeQ[#, Plus] &] && Expand[Total[mons] - Se] === 0], Exit[2]];
nMon = Length[mons]; monHash = Hash[mons, "SHA256"];
sws = swellOfMon /@ mons; swTot = Total[sws];
Print["  S_", orbit, ": ", nMon, " monomials (s_i + R_i), total swell ", swTot, " generated terms; monomial-list hash ", IntegerString[monHash, 16, 64], "   [", tm[], " s]"];
Module[{a1style = MonomialList[Expand[S /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]]},
  Print["  [record] the monomial list of a1-levi.wls (MonomialList with W3 -> 1/wI) has ", Length[a1style], " element(s) for S_", orbit, If[Length[a1style] == nMon, " (= the terms)",
    " (NOT the " <> ToString[nMon] <> " terms: a1-levi.wls would expand S_" <> ToString[orbit] <> " in ONE block and count its swell as " <> ToString[Total[swellOfMon /@ a1style]] <> ")"]]];
nUse = Min[nMon, limitN];
Print["  cumulative swell at 1000, 2000, ...: ", Table[{k, Total[Take[sws, k]]}, {k, Join[Range[1000, nMon, 1000], {nMon}]}]];
Print["  per-monomial swell: max ", Max[sws], ", mean ", N[Mean[sws], 5], ", monomials above maxswell = ", maxSw, ": ", Count[sws, x_ /; x > maxSw]];
(* blocks: consecutive monomials, at most BLOCK of them and at most MAXSWELL generated terms (a single heavier monomial is a block of its own) *)
blocks = Module[{out = {}, cur = {}, cs = 0},
   Do[If[cur =!= {} && (Length[cur] >= blk || cs + sws[[k]] > maxSw), AppendTo[out, cur]; cur = {}; cs = 0]; AppendTo[cur, k]; cs += sws[[k]], {k, nUse}];
   If[cur =!= {}, AppendTo[out, cur]]; out];
cumMon = Accumulate[Length /@ blocks];
Print["  ", Length[blocks], " blocks (at most ", blk, " monomials and ", maxSw, " generated terms each); the block results are summed in groups of ", mrg,
  " before they are added to the partial sum; checkpoint every >= ", ckEvery, " monomials"];

(* ---------------- resume ---------------- *)
ckTag = "ckpt-S" <> ToString[orbit] <> "-b" <> ToString[blk] <> "-m" <> ToString[maxSw];
ckBase = ckDir <> "/" <> ckTag;
ckNum[f_] := ToExpression[StringCases[FileNameTake[f], RegularExpression["-(\\d+)\\.ok$"] -> "$1"][[1]]];
lhs = 0; nextBlock = 1; tPrev = 0; peak = 0; ckLog = {}; lastCkMon = 0;
If[doResume, Module[{oks = Global`pkgFileNames[ckTag <> "-*.ok", ckDir], cands, ok = False},
   cands = Reverse[SortBy[oks, ckNum]];
   Do[Module[{mk = Quiet[Global`pkgGet[f]], mx = StringReplace[f, RegularExpression["\\.ok$"] -> ".mx"], cp},
      If[AssociationQ[mk] && Global`pkgFileExistsQ[mx],
       cp = Quiet[Global`pkgImport[mx, "MX"]];
       If[AssociationQ[cp] && cp["orbit"] === orbit && cp["block"] === blk && cp["maxSwell"] === maxSw && cp["monHash"] === monHash && cp["leviSha"] === leviSha[[orbit]] &&
          cp["nextBlock"] === mk["nextBlock"] && Hash[cp["lhs"]] === mk["lhsHash"] && nT[cp["lhs"]] === mk["terms"],
        lhs = cp["lhs"]; nextBlock = cp["nextBlock"]; tPrev = cp["seconds"]; peak = cp["peak"]; ckLog = cp["ckLog"]; ok = True; lastCkMon = cumMon[[nextBlock - 1]];
        Print["  RESUMED from ", mx, ": blocks 1..", nextBlock - 1, " done (", cumMon[[nextBlock - 1]], " monomials), partial sum ", nT[lhs], " terms, ",
         Round[tPrev, 0.1], " s of earlier runs   [", tm[], " s]"],
        Print["  checkpoint ", mx, " REFUSED (meta, hash or term-count mismatch)"]]];
      If[ok, Break[]]], {f, cands}];
   If[! ok, Print["  no valid checkpoint: starting from block 1"]]]];

(* the checkpoint: the partial sum after block nb - 1 (the group accumulator acc must be merged first) *)
writeCkpt[nb_] := Module[{f = ckBase <> "-" <> ToString[nb], h, t1 = AbsoluteTime[], old},
   h = Hash[lhs];
   Global`pkgExport[f <> ".mx", <|"orbit" -> orbit, "block" -> blk, "maxSwell" -> maxSw, "monHash" -> monHash, "leviSha" -> leviSha[[orbit]], "nextBlock" -> nb, "lhs" -> lhs,
      "seconds" -> tPrev + (AbsoluteTime[] - T0), "peak" -> peak, "ckLog" -> ckLog|>, "MX"];
   Global`pkgPut[<|"nextBlock" -> nb, "lhsHash" -> h, "terms" -> nT[lhs], "date" -> DateString[]|>, f <> ".ok"];
   old = Select[Global`pkgFileNames[ckTag <> "-*.ok", ckDir], ckNum[#] < nb &];
   Scan[(Quiet[Global`pkgDeleteFile[#]]; Quiet[Global`pkgDeleteFile[StringReplace[#, RegularExpression["\\.ok$"] -> ".mx"]]]) &, old];
   AppendTo[ckLog, {nb - 1, Round[AbsoluteTime[] - t1, 0.01], nT[lhs], Round[Global`pkgFileByteCount[f <> ".mx"]/2.^20, 0.1]}];
   lastCkMon = cumMon[[nb - 1]];
   Print["  checkpoint after block ", nb - 1, " (", cumMon[[nb - 1]], " monomials): ", nT[lhs], " terms, ", Round[Global`pkgFileByteCount[f <> ".mx"]/2.^20, 0.1], " MB, written in ",
    Round[AbsoluteTime[] - t1, 0.01], " s   [", tm[], " s, max memory ", memMB[], " MB]"]];

(* ---------------- expansion ---------------- *)
tExp0 = AbsoluteTime[]; swDone = 0; tAdd = 0; tMerge = 0; acc = 0; nAcc = 0;
mergeAcc[] := Module[{ta = AbsoluteTime[]}, If[nAcc > 0, lhs = lhs + acc; acc = 0; nAcc = 0; peak = Max[peak, nT[lhs]]]; tMerge += AbsoluteTime[] - ta];
Do[Module[{idx = blocks[[b]], ex, ta, last = (b == Length[blocks])},
   If[control === "skip" && b == 2, Print["  CONTROL: block ", b, " (monomials ", First[idx], "..", Last[idx], ") deliberately SKIPPED"],
    ex = Expand[Total[mons[[idx]]] /. leviToW];
    ta = AbsoluteTime[]; acc = acc + ex; nAcc++; tAdd += AbsoluteTime[] - ta;
    swDone += Total[sws[[idx]]]];
   If[nAcc >= mrg || last, mergeAcc[]];
   If[Mod[b, 10] == 0 || last, Print["  block ", b, "/", Length[blocks], ": monomials ..", Last[idx], ", partial sum ", nT[lhs], " terms (+ ", nT[acc], " pending), swell done ", swDone,
     ", ", Round[(AbsoluteTime[] - tExp0)/Max[swDone, 1], 10.^-8], " s per generated term (this run); add ", Round[tAdd, 0.1], " s, merge ", Round[tMerge, 0.1], " s   [", tm[], " s, max memory ", memMB[], " MB]"]];
   If[! last && ckEvery > 0 && cumMon[[b]] - lastCkMon >= ckEvery, mergeAcc[]; writeCkpt[b + 1]];
   If[! last && cumMon[[b]] >= stopAfter, mergeAcc[]; If[lastCkMon < cumMon[[b]], writeCkpt[b + 1]];
    Print["TEST STOP after block ", b, " (", cumMon[[b]], " monomials) as requested (stopAfter); resume with the same arguments without stopAfter"]; Exit[6]];
   If[! last && AbsoluteTime[] - T0 > budget, mergeAcc[]; If[lastCkMon < cumMon[[b]], writeCkpt[b + 1]];
    Print["BUDGET REACHED after block ", b, ": checkpoint written; RESUMABLE (run again with the same arguments)"]; Exit[3]]],
  {b, nextBlock, Length[blocks]}];
mergeAcc[];
tExp = AbsoluteTime[] - tExp0;
Print["  expansion of blocks ", nextBlock, "..", Length[blocks], " in this run: ", Round[tExp, 0.1], " s for ", swDone, " generated terms = ", Round[tExp/Max[swDone, 1], 10.^-8],
  " s per generated term (of which adding block results ", Round[tAdd, 0.1], " s, merging into the partial sum ", Round[tMerge, 0.1], " s); partial sum ", nT[lhs], " terms, largest ", peak,
  "   [", tm[], " s, max memory ", memMB[], " MB]"];
If[nUse < nMon,
  Print["PILOT DONE (limit = ", nUse, " of ", nMon, " monomials): no comparison; projected expansion of all ", swTot, " generated terms at this run's rate: ",
   Round[swTot tExp/Max[swDone, 1]], " s (assumes time linear in the generated terms)"];
  Global`pkgPut[<|"orbit" -> orbit, "mode" -> "pilot", "limit" -> nUse, "block" -> blk, "maxSwell" -> maxSw, "merge" -> mrg, "swellDone" -> swDone, "seconds" -> tExp, "addSeconds" -> tAdd,
     "mergeSeconds" -> tMerge, "rate" -> tExp/Max[swDone, 1], "partialTerms" -> nT[lhs], "peak" -> peak, "maxMemMB" -> memMB[], "ckLog" -> ckLog, "swellTotal" -> swTot,
     "version" -> $Version, "machine" -> $MachineName|>, outDir <> "/levi-S" <> ToString[orbit] <> "-pilot-" <> ToString[nUse] <> ".m"];
  Exit[5]];

(* ---------------- the comparison ---------------- *)
tO = AbsoluteTime[]; orbC = orbitRoot[orbit]; rhs = SofQwSym[orbit, orbC]; tOrb = AbsoluteTime[] - tO;
Print["  orbit of omega_", orbit, ": ", Length[orbC], " weights, orbit sum ", nT[rhs], " terms, ", Round[tOrb, 0.1], " s   [", tm[], " s, max memory ", memMB[], " MB]"];
tC = AbsoluteTime[]; d = Expand[lhs - rhs]; tCmp = AbsoluteTime[] - tC;
okI = d === 0;
Print["  difference: ", If[okI, "0", ToString[nT[d]] <> " terms, e.g. " <> ToString[InputForm[Take[d, UpTo[3]]]]], "  (", Round[tCmp, 0.1], " s)"];
chk["the orbit of omega_" <> ToString[orbit] <> " has the orbit size " <> ToString[orbitSizes[[orbit]]] <> " and distinct weights", Length[orbC] == orbitSizes[[orbit]] && Length[Union[orbC]] == Length[orbC]];
chk["L2: S_" <> ToString[orbit] <> "(Q, w) = s_" <> ToString[orbit] <> " + R_" <> ToString[orbit] <> " EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all " <> ToString[nMon] <> " monomials)" <>
   If[control === "skip", "  [CONTROL RUN: one block skipped; this check MUST FAIL]", ""], okI];
chk["L2: the expanded Levi form has exactly the orbit's terms (" <> ToString[orbitSizes[[orbit]]] <> ")" <> If[control === "skip", "  [CONTROL RUN: MUST FAIL]", ""], nT[lhs] == nT[rhs] == orbitSizes[[orbit]]];
res = <|"orbit" -> orbit, "identity" -> okI, "control" -> control, "monomials" -> nMon, "orbitTerms" -> nT[rhs], "expandedTerms" -> nT[lhs], "swell" -> swTot, "block" -> blk,
   "maxSwell" -> maxSw, "merge" -> mrg, "secondsThisRun" -> AbsoluteTime[] - T0, "secondsEarlierRuns" -> tPrev, "expansionSecondsThisRun" -> tExp, "orbitSumSeconds" -> tOrb, "compareSeconds" -> tCmp, "peakPartialTerms" -> peak,
   "maxMemMB" -> memMB[], "checkpoints" -> ckLog, "leviSha" -> leviSha[[orbit]], "groupSha" -> groupSha, "scriptSha" -> sha[scriptPath], "monHash" -> IntegerString[monHash, 16, 64],
   "version" -> $Version, "machine" -> $MachineName, "date" -> DateString[],
   "note" -> "levi-S3.wls (lr8c1 c1-pre Stanage task): the Levi identity S_i(Q, w) = s_i + R_i by full expansion as Laurent polynomials in w over Z[Q]; identity -> True is the proof (with the log's PASS lines)."|>;
Global`pkgPut[res, outDir <> "/levi-S" <> ToString[orbit] <> "-result" <> If[control === "skip", "-CONTROL", ""] <> ".m"];
Print["  wrote ", outDir <> "/levi-S" <> ToString[orbit] <> "-result" <> If[control === "skip", "-CONTROL", ""] <> ".m"];
Print[""]; Print["=== SUMMARY  checks: ", nPass, " passed, ", nFail, " failed;  run time ", tm[], " s (earlier runs ", Round[tPrev, 0.1], " s);  max memory ", memMB[], " MB"];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
