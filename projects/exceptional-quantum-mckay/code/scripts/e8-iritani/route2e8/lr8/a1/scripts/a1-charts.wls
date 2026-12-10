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
(* a1-charts.wls -- lr8/a1, item (2) A1e: the exact charts at the E8 corners, theta_p, and the EXACT overlap test at each handover.
   NOTATION (quintic arm, v = mu/b1): P(v) = v^5 - v^4 + a v^3 - b v^2 + c v - e with a = al2 = Q7 b2/b1^2, b = al3 = Q7^2 Q6 b3/b1^3,
   c = al4 = Q7^3 Q6^2 Q5 b4/b1^4, e = bf = Q4 Q5^2 Q6^3 Q7^4 w3/b1^5; along the path |a| ~ delta, |b| ~ delta^3, |c| ~ delta^6, and at level L
   (|lambda_C| = e^{(L-199) t}, w3 ~ -lambda_C on the upper sheet) |e| ~ delta^{210 - L}.  Cubic arm (verbatim E6/E7): C(v) = v^3 - v^2 + al v - be,
   al = Q1 a2/a1^2 ~ delta^2, be = Q1^2 Q2 w3/a1^3 ~ delta^{204 - L}.  Roots of P: r1 (big, ~1), r2, ..., ordered by size at the corner.
   K   THE CHARTS (exact identities of rational functions, symbolic):
       K1 E2&E1 (A1, pair (e2,e3)), p1 (A2), p8 (A1 on {8}): E7's (d1), (d2), p7-chart verbatim (re-verified).
       K2 E4&E5 (A1, pair r4, r5; three big roots deflated, cubic factor T): lamEx = -p2/p1^2 = -e T3^3/(c T3 - T2 e)^2.
       K3 E5&E6 (A2, triple r3..r5; pair (r1, r2) deflated, quadratic factor D): the affine chart of the normalised cubic
          y^3 - y^2 + al' y - be' (al' = t2/t1^2, be' = t3/t1^3): lamEx = (c'^2 (1 - 2c') - be')/s'^3, s' = sqrt(1 - 3 al'), c' = (1 - s')/3.
       K4 E6&E7 (A3, quartic r2..r5; big root r1 = vB deflated): the binary-quartic invariants I, J of y^4 - y^3 + A2 y^2 - A3 y + A4
          (A_k = E_k/E1^k): lamEx = -(27/64) I^3/J^2 = -A4 (1 + iota')^3/(1 - jota')^2 (E7's (d5) for the deflated quartic).
       K5 p7 (A4): no Moebius-exact chart (two moduli); the corner is the fixed point P = P' = 0 (a1-corner-lib.wl).
       K6 theta_p = log(lamEx_p/lambda) with lambda = M_p lambda_C EXACTLY: lambda = (lead monomial in a, b, c, e) x (B-ratio) x (lambda_C/(-w3)):
          E4&E5: -e b/c^2 x b4^2/b3;  E5&E6: -e a^2/b^3 x b3^3/b2^2;  E6&E7: -e/a^4 x b2^4/b1^3;  p7: -e x b1^5 (exact identities).
       K7 THE RECIPROCAL IDENTITY at the handover E5&E6 -> E6&E7 (exact, in the roots r1, r2 and the triple's t1, t2, t3):
          3 al' iota' = -(1 + eta - gam)(X - 1 - eta + gam)^2/(4 X^2) + 3 (1 + eta - gam)(gam - eta)(r2 + t1) r2^2/(4 X^2 t3),
          X = r2^2 t1/t3, eta = r2/r1, gam = c/(r1 t3), c = e_4(r1, r2, triple)  (the E8 counterpart of E7 v-rev4's identity).
   T   TROPICAL VALIDITY (the overlap test): for each chart, R := lamEx/lead (= e^{theta_arm}) as an exact Puiseux series in s at sampled levels
       L (half-integers), a = A s^2, b = B s^6, c = C s^12, e = E s^{2(210 - L)} (cubic: al = A s^4, be = E s^{2(204 - L)}), with A, B, C, E two
       independent draws of exact random Gaussian rationals; rate(L) = (order of R - 1 in delta).  The chart is usable at level L as t -> oo iff
       rate(L) > 0.  CONTROL: the same code on E7's quartic arm (al2 ~ delta^4, al3 ~ delta^11, bf ~ delta^{122 - L}) reproduces the E7 limits
       E4&E5 < 107, 104 < E5&E6 < 114, p6 > 114 (lr7d4/d3-quart, d3-a3; v-rev4: no overlap at 114).
   Output: data/a1-charts.m. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "a1-lib.wl"];
mode = If[Length[Rest[$ScriptCommandLine]] >= 1, Rest[$ScriptCommandLine][[1]], "E8"];
Print["a1-charts.wls  ", DateString[], "  mode ", mode, " (E8: K + T for E8 + A4 + data/a1-charts.m;  E7: the E7 control of T only)"];

If[mode === "E8",
(* ======================= K ======================= *)
section["K  the charts: exact identities"];
Clear[v, y, lam, a, b, c, e];
(* K1: the A1 and A2 charts of the cubic arm (E7 (d1), (d2)), and the A1 chart of the quadratic arm *)
Module[{vB, al, be, Cc, P2, sP, cP, lamE, u1, u2, roots, ok1, ok2},
  (* (d1): if vB is a root of C = v^3 - v^2 + al v - be, the other two roots x satisfy x^2 - (1 - vB) x + be/vB = 0, and with
     x = (1 - vB) u: u^2 - u = lamEx, lamEx = -be/(vB (1 - vB)^2) = -be vB^3/(al vB - be)^2 *)
  Cc = v^3 - v^2 + al v - be;
  ok1 = Together[PolynomialRemainder[Cc, v - vB, v] /. be -> (vB^3 - vB^2 + al vB)] === 0 &&
    Together[(-be/(vB (1 - vB)^2)) - (-be vB^3/(al vB - be)^2) /. be -> (vB^3 - vB^2 + al vB)] === 0 &&
    Together[PolynomialQuotient[Cc, v - vB, v] - (v^2 - (1 - vB) v + be/vB) /. be -> (vB^3 - vB^2 + al vB)] === 0;
  chk["K1 (d1) E2&E1: deflating the root vB of the cubic leaves x^2 - (1 - vB) x + be/vB; in u = x/(1 - vB) this is u^2 - u = lamEx, lamEx = -be/(vB (1 - vB)^2) = -be vB^3/(al vB - be)^2", ok1];
  (* (d2): y = s u + c maps the roots of u^3 - u^2 + lamEx to those of y^3 - y^2 + al y - be when s = sqrt(1 - 3 al), c = (1 - s)/3 *)
  sP = Sqrt[1 - 3 al]; cP = (1 - sP)/3; lamE = (cP^2 (1 - 2 cP) - be)/sP^3;
  ok2 = Simplify[Expand[(((sP u1 + cP)^3 - (sP u1 + cP)^2 + al (sP u1 + cP) - be)/sP^3) - (u1^3 - u1^2 + lamE)]] === 0;
  chk["K1 (d2) p1: (y^3 - y^2 + al y - be)/s^3 at y = s u + c equals u^3 - u^2 + lamEx, s = sqrt(1 - 3 al), c = (1 - s)/3, lamEx = (c^2 (1 - 2c) - be)/s^3", ok2];
  chk["K1 p8: the arm quadratic mu^2 - g mu + Q8 w3 in v = mu/g is v^2 - v = lamEx = -Q8 w3/g^2 (a double root iff lamEx = -1/4)",
   Expand[(mu^2 - gg mu + q8 w3)/gg^2 /. mu -> gg v] === Expand[v^2 - v + q8 w3/gg^2] && (Discriminant[v^2 - v - lam, v] /. lam -> -1/4) == 0];
  ctrl["K1: with c = (1 + s)/3 the affine map does not reduce the cubic to the model", Simplify[Expand[(((sP u1 + (1 + sP)/3)^3 - (sP u1 + (1 + sP)/3)^2 + al (sP u1 + (1 + sP)/3) - be)/sP^3) - (u1^3 - u1^2 + lamE)]] =!= 0]];
(* K2-K4 and K7: the quintic factorisations through the roots *)
Module[{R5 = Array[rr, 5], P5, ee5, T1, T2, T3, p1, p2, lamE2, D1, D2, t1, t2, t3, alp, bep, E1, E2, E3, E4, A2, A3, A4, II, JJ, iot, jot, lamE4, lamModel, X, eta, gam, idL, idR, ok},
  P5 = Expand[Times @@ (v - R5)];
  ee5 = Table[SymmetricPolynomial[k, R5], {k, 5}];          (* e1 = 1 after normalisation; a = e2, b = e3, c = e4, e = e5 *)
  (* K2 E4&E5 *)
  {T1, T2, T3} = Table[SymmetricPolynomial[k, R5[[1 ;; 3]]], {k, 3}]; {p1, p2} = {R5[[4]] + R5[[5]], R5[[4]] R5[[5]]};
  chk["K2 E4&E5: with the cubic factor T (roots r1, r2, r3) and the pair (r4, r5): e_4 = T3 p1 + T2 p2, e_5 = T3 p2, and lamEx := -p2/p1^2 = -e T3^3/(c T3 - T2 e)^2 (c = e_4, e = e_5); the pair is double iff lamEx = -1/4",
   Expand[ee5[[4]] - (T3 p1 + T2 p2)] === 0 && Expand[ee5[[5]] - T3 p2] === 0 && Together[-p2/p1^2 - (-ee5[[5]] T3^3/(ee5[[4]] T3 - T2 ee5[[5]])^2)] === 0 &&
    Together[(-p2/p1^2 /. R5[[5]] -> R5[[4]]) + 1/4] === 0];
  (* K3 E5&E6 *)
  {D1, D2} = {R5[[1]] + R5[[2]], R5[[1]] R5[[2]]}; {t1, t2, t3} = Table[SymmetricPolynomial[k, R5[[3 ;; 5]]], {k, 3}];
  chk["K3 E5&E6: with the quadratic factor D (roots r1, r2) and the triple: 1 = D1 + t1 (normalised), a = D2 + D1 t1 + t2, b = D2 t1 + D1 t2 + t3, c = D2 t2 + D1 t3, e = D2 t3 (Vieta)",
   Expand[ee5[[1]] - (D1 + t1)] === 0 && Expand[ee5[[2]] - (D2 + D1 t1 + t2)] === 0 && Expand[ee5[[3]] - (D2 t1 + D1 t2 + t3)] === 0 && Expand[ee5[[4]] - (D2 t2 + D1 t3)] === 0 &&
    Expand[ee5[[5]] - D2 t3] === 0];
  (* K4 E6&E7: the quartic of the four small roots *)
  {E1, E2, E3, E4} = Table[SymmetricPolynomial[k, R5[[2 ;; 5]]], {k, 4}];
  chk["K4 E6&E7: deflating vB = r1: E4 = e/r1, E3 = (c - E4)/r1, E2 = (b - E3)/r1, E1 = (a - E2)/r1 = 1 - r1 (the recursion used for the A3 chart)",
   Together[E4 - ee5[[5]]/R5[[1]]] === 0 && Together[E3 - (ee5[[4]] - E4)/R5[[1]]] === 0 && Together[E2 - (ee5[[3]] - E3)/R5[[1]]] === 0 &&
    Together[E1 - (ee5[[2]] - E2)/R5[[1]]] === 0 && Expand[E1 - (ee5[[1]] - R5[[1]])] === 0];
  Module[{q2, q3, q4, la, IIg, JJg, qq, disc},
   IIg = 12 q4 - 3 q3 + q2^2; JJg = 72 q2 q4 + 9 q2 q3 - 27 q3^2 - 27 q4 - 2 q2^3;
   disc = Discriminant[y^4 - y^3 + q2 y^2 - q3 y + q4, y];
   chk["K4: for y^4 - y^3 + A2 y^2 - A3 y + A4: 27 disc = 4 I^3 - J^2 with I = 12 A4 - 3 A3 + A2^2, J = 72 A2 A4 + 9 A2 A3 - 27 A3^2 - 27 A4 - 2 A2^3; on the model (A2 = A3 = 0, A4 = -lam) lamEx := -(27/64) I^3/J^2 = lam",
    Expand[27 disc - (4 IIg^3 - JJg^2)] === 0 && Together[(-(27/64) IIg^3/JJg^2 /. {q2 -> 0, q3 -> 0, q4 -> -la}) - la] === 0];
   chk["K4: lamEx = -A4 (1 + iota')^3/(1 - jota')^2, iota' = (A2^2 - 3 A3)/(12 A4), jota' = (8/3) A2 + (9 A2 A3 - 27 A3^2 - 2 A2^3)/(27 A4) (E7 theta_p6 form)",
    Together[-(27/64) IIg^3/JJg^2 - (-q4 (1 + (q2^2 - 3 q3)/(12 q4))^3/(1 - ((8/3) q2 + (9 q2 q3 - 27 q3^2 - 2 q2^3)/(27 q4)))^2)] === 0];
   ctrl["K4: with J's coefficient 72 replaced by 64 the identity 27 disc = 4 I^3 - J^2 fails", Expand[27 disc - (4 IIg^3 - (JJg - 8 q2 q4)^2)] =!= 0]];
  (* K7: the reciprocal identity *)
  X = R5[[2]]^2 t1/t3; eta = R5[[2]]/R5[[1]]; gam = ee5[[4]]/(R5[[1]] t3);
  alp = t2/t1^2;
  iot = Together[(E2^2 - 3 E1 E3)/(12 E4)];           (* = (A2^2 - 3 A3)/(12 A4) with A_k = E_k/E1^k *)
  chk["K7: iota' = (A2^2 - 3 A3)/(12 A4) = (E2^2 - 3 E1 E3)/(12 E4) for A_k = E_k/E1^k",
   Together[((E2/E1^2)^2 - 3 E3/E1^3)/(12 E4/E1^4) - iot] === 0];
  idL = 3 alp iot;
  idR = -(1 + eta - gam) (X - 1 - eta + gam)^2/(4 X^2) + 3 (1 + eta - gam) (gam - eta) (R5[[2]] + t1) R5[[2]]^2/(4 X^2 t3);
  ok = Together[idL - idR] === 0;
  chk["K7 THE RECIPROCAL IDENTITY (exact): 3 al'(E5&E6) iota'(E6&E7) = -(1 + eta - gam)(X - 1 - eta + gam)^2/(4 X^2) + 3 (1 + eta - gam)(gam - eta)(r2 + t1) r2^2/(4 X^2 t3), X = r2^2 t1/t3, eta = r2/r1, gam = c/(r1 t3)", ok];
  ctrl["K7: with -1/4 replaced by -1/3 in the first term the identity fails", Together[idL - (idR + (1/4 - 1/3) (1 + eta - gam) (X - 1 - eta + gam)^2/X^2)] =!= 0];
  chk["K7: also t2 = -(t3/r2)(1 + eta - gam) and r2 t2 + t3 = t3 (gam - eta) (the relations behind the identity)",
   Together[t2 + (t3/R5[[2]]) (1 + eta - gam)] === 0 && Together[R5[[2]] t2 + t3 - t3 (gam - eta)] === 0]];
(* K6: lambda against the lead monomials (exact, in the Levi symbols) *)
Module[{al2, al3, al4, bf, M7, Mp, w3s = ww3, Bs = {B1, B2, B3, B4}, lamOf},
  al2 = Qv[7] B2/B1^2; al3 = Qv[7]^2 Qv[6] B3/B1^3; al4 = Qv[7]^3 Qv[6]^2 Qv[5] B4/B1^4; M7 = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4; bf = M7 w3s/B1^5;
  lamOf[nm_] := -(Times @@ (QQ^mExpOf[nm])) w3s;          (* lambda = M_p lambda_C with lambda_C -> -w3 (the ratio lambda_C/(-w3) is the base factor) *)
  chk["K6: lambda_p = M_p lambda_C = (lead) x (B-ratio) x (lambda_C/(-w3)): E4&E5 lead -e b/c^2, ratio b4^2/b3; E5&E6 lead -e a^2/b^3, ratio b3^3/b2^2; E6&E7 lead -e/a^4, ratio b2^4/b1^3; p7 lead -e, ratio b1^5",
   Together[lamOf["E4&E5"] - (-bf al3/al4^2) B4^2/B3] === 0 && Together[lamOf["E5&E6"] - (-bf al2^2/al3^3) B3^3/B2^2] === 0 &&
    Together[lamOf["E6&E7"] - (-bf/al2^4) B2^4/B1^3] === 0 && Together[lamOf["p7"] - (-bf) B1^5] === 0];
  ctrl["K6: the E5&E6 lambda is not -e b/c^2 x (any power product of the b's alone)", ! FreeQ[Together[lamOf["E5&E6"]/(-bf al3/al4^2)], Qv[5]]]];

]; (* end of K *)
(* ======================= T ======================= *)
section["T  tropical validity of the charts (exact Puiseux series at sampled levels)"];
nIt = 16;   (* each iteration of a deflation map gains a factor of order delta^(1/2) or better in relative accuracy at the sampled levels *)
expS[x_] := If[Head[x] === SeriesData, MapAt[Together, x, 3], x];
(* order (in s) of the first nonzero coefficient of a series; {order, truncation} *)
leadOrd[sr_] := Module[{cs = sr[[3]], k}, k = SelectFirst[Range[Length[cs]], Together[cs[[#]]] =!= 0 &, None];
   If[k === None, {Infinity, sr[[5]]/sr[[6]]}, {(sr[[4]] + k - 1)/sr[[6]], sr[[5]]/sr[[6]]}]];
(* R = lamEx/lead after n iterations of the deflation map (exact Puiseux series in s, numbers from the draw) *)
RE8[chart_, L_, {A_, B_, C_, E_}, n_] := Module[{NS = Max[34, 2 (210 - L) + 24], a, b, c, ee, T1, T2, T3, p1, p2, D1, D2, t1, t2, t3, alp, bep, sp, cp, vB, E1, E2, E3, E4, A2, A3, A4, al, be},
   a = A s^2 + O[s]^NS; b = B s^6 + O[s]^NS; c = C s^12 + O[s]^NS; ee = E s^(2 (210 - L)) + O[s]^NS;
   Switch[chart,
    "E4&E5", T1 = 1 + O[s]^NS; T2 = a; T3 = b; p1 = c/b; p2 = ee/b;
     Do[p2 = ee/T3; p1 = (c - T2 p2)/T3; T3 = b - T2 p1 - T1 p2; T2 = a - T1 p1 - p2; T1 = 1 - p1, {n}];
     (p2 c^2)/(p1^2 ee b),
    "E5&E6", D1 = 1 + O[s]^NS; D2 = a; t1 = b/a; t3 = ee/a;
     Do[t3 = ee/D2; t2 = (c - D1 t3)/D2; t1 = (b - D1 t2 - t3)/D2; D2 = a - D1 t1 - t2; D1 = 1 - t1, {n}];
     alp = t2/t1^2; bep = t3/t1^3; sp = Sqrt[1 - 3 alp]; cp = (1 - sp)/3;
     ((cp^2 (1 - 2 cp) - bep)/sp^3)/(-ee a^2/b^3),
    "E6&E7", vB = 1 + O[s]^NS;
     Do[E4 = ee/vB; E3 = (c - E4)/vB; E2 = (b - E3)/vB; E1 = (a - E2)/vB; vB = 1 - E1, {n}];
     A2 = E2/E1^2; A3 = E3/E1^3; A4 = E4/E1^4;
     (-(27/64) (12 A4 - 3 A3 + A2^2)^3/(72 A2 A4 + 9 A2 A3 - 27 A3^2 - 27 A4 - 2 A2^3)^2)/(-ee/a^4),
    "E2&E1", al = A s^4 + O[s]^NS; be = E s^(2 (204 - L)) + O[s]^NS; vB = 1 + O[s]^NS;
     Do[vB = 1 - (al - be/vB)/vB, {n}];
     vB^3/(1 - be/(al vB))^2,
    "p1", al = A s^4 + O[s]^NS; be = E s^(2 (204 - L)) + O[s]^NS; sp = Sqrt[1 - 3 al]; cp = (1 - sp)/3;
     ((cp^2 (1 - 2 cp) - be)/sp^3)/(-be)]];
(* E7 control: quartic v^4 - v^3 + al2 v^2 - al3 v + bf, al2 ~ s^8, al3 ~ s^22, bf ~ s^{2(122 - L)} *)
RE7[chart_, L_, {A_, B_, C_, E_}, n_] := Module[{NS = Max[50, 2 (122 - L) + 26], a, b, ee, D1, D2, p1, p2, vB, t1, t2, t3, alp, bep, sp, cp},
   a = A s^8 + O[s]^NS; b = B s^22 + O[s]^NS; ee = E s^(2 (122 - L)) + O[s]^NS;
   Switch[chart,
    "E4&E5", D1 = 1 + O[s]^NS; D2 = a; p1 = b/a; p2 = ee/a;
     Do[p2 = ee/D2; p1 = (b - D1 p2)/D2; D2 = a - D1 p1 - p2; D1 = 1 - p1, {n}];
     (-p2/p1^2)/(-ee a/b^2),
    "E5&E6", vB = 1 + O[s]^NS;
     Do[t3 = ee/vB; t2 = (b - t3)/vB; t1 = (a - t2)/vB; vB = 1 - t1, {n}];
     alp = t2/t1^2; bep = t3/t1^3; sp = Sqrt[1 - 3 alp]; cp = (1 - sp)/3;
     ((cp^2 (1 - 2 cp) - bep)/sp^3)/(-ee/a^3),
    "p6", (-(27/64) (12 ee - 3 b + a^2)^3/(72 a ee + 9 a b - 27 b^2 - 27 ee - 2 a^3)^2)/(-ee)]];
(* the rate: {order in delta of R - 1, truncation (delta), converged}: converged = the change of R under 6 more iterations is of higher
   order than R - 1 (the leading term of R - 1 is that of the fixed point) *)
rateOf[Rf_, chart_, L_, dr_] := Module[{R1 = Rf[chart, L, dr, nIt], R2 = Rf[chart, L, dr, nIt + 6], l1, l12},
   l1 = leadOrd[expS[R1 - 1]]; l12 = leadOrd[expS[R1 - R2]];
   {l1[[1]]/2, l1[[2]]/2, TrueQ[l12[[1]] > l1[[1]]] || (l1[[1]] === Infinity)}];
rateE8[chart_, L_, dr_] := rateOf[RE8, chart, L, dr];
rateE7[chart_, L_, dr_] := rateOf[RE7, chart, L, dr];
SeedRandom[20261015];
draw[] := Table[RandomInteger[{1, 9}]/RandomInteger[{1, 9}] + I RandomInteger[{-9, 9}]/RandomInteger[{1, 9}], {4}];
d1 = draw[]; d2 = draw[];
Print["  random coefficient draws (A, B, C, E): ", d1, ", ", d2];
If[mode === "E8",
gridE8 = <|"E2&E1" -> Range[399/2, 407/2, 1/2], "p1" -> Range[399/2, 412/2, 1/2], "E4&E5" -> Range[399/2, 405/2, 1/2], "E5&E6" -> Range[401/2, 411/2, 1/2],
   "E6&E7" -> Range[407/2, 419/2, 1/2]|>;
(* HAND predictions (section 3 of REPORT): the rate functions, minimum of linear forms in L (delta-orders) *)
predE8 = <|"E2&E1" -> Function[L, Min[2, 202 - L]], "p1" -> Function[L, Min[2, L - 200]],
   "E4&E5" -> Function[L, Min[1, 202 - L]],
   "E5&E6" -> Function[L, Min[1, L - 201, 204 - L]], "E6&E7" -> Function[L, Min[1, L - 204, 208 - L]]|>;
tabE8 = Association[Table[Module[{tA = AbsoluteTime[], out}, out = Table[Module[{r1 = rateE8[ch, L, d1], r2 = rateE8[ch, L, d2]}, {L, r1, r2}], {L, gridE8[ch]}];
     Print["    (", ch, ": ", Round[AbsoluteTime[] - tA, 0.1], " s)"]; ch -> out], {ch, Keys[gridE8]}]];
Do[Print["  E8 ", StringPadRight[ch, 6], " {L, rate (delta-order of R - 1), truncation}: ", Table[{r[[1]], r[[2, 1]], r[[2, 2]]}, {r, tabE8[ch]}]], {ch, Keys[gridE8]}];
chk["T: the two random draws give the same rate at every sampled level (genericity), every rate is resolved below its truncation, and every leading term is converged (6 more iterations change R only at higher order)",
  AllTrue[Flatten[Values[tabE8], 1], #[[2, 1]] == #[[3, 1]] && #[[2, 1]] =!= Infinity && #[[2, 1]] < #[[2, 2]] && #[[2, 3]] && #[[3, 3]] &]];
validE8 = Association[Table[ch -> Select[tabE8[ch], #[[2, 1]] > 0 &][[All, 1]], {ch, Keys[gridE8]}]];
Print["  sampled levels where the chart is usable (rate > 0): ", validE8];
(* the predicted open validity intervals (HAND, REPORT section 3): E2&E1 (-, 202), p1 (200, oo), E4&E5 (-, 202), E5&E6 (201, 204), E6&E7 (204, 208) *)
intE8 = <|"E2&E1" -> {-Infinity, 202}, "p1" -> {200, Infinity}, "E4&E5" -> {-Infinity, 202}, "E5&E6" -> {201, 204}, "E6&E7" -> {204, 208}|>;
chk["T: on the sampled grids each chart is usable exactly at the levels inside its predicted open interval: E2&E1 L < 202, p1 L > 200, E4&E5 L < 202, E5&E6 201 < L < 204, E6&E7 204 < L < 208",
  AllTrue[Keys[gridE8], Function[ch, validE8[ch] == Select[gridE8[ch], intE8[ch][[1]] < # < intE8[ch][[2]] &]]]];
chk["T: the sampled rates equal the HAND rate functions where the chart is usable: E2&E1 min(2, 202 - L), p1 min(2, L - 200), E4&E5 min(1, 202 - L), E5&E6 min(1, L - 201, 204 - L), E6&E7 min(1, L - 204, 208 - L)",
  AllTrue[{"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7"}, Function[ch, AllTrue[Select[tabE8[ch], #[[2, 1]] > 0 &], #[[2, 1]] == predE8[ch][#[[1]]] &]]]];
(* the handovers *)
ov = <|"cubic 200 -> 204 (E2&E1 -> p1)" -> Intersection[validE8["E2&E1"], validE8["p1"]], "quintic 201 -> 203 (E4&E5 -> E5&E6)" -> Intersection[validE8["E4&E5"], validE8["E5&E6"]],
   "quintic 203 -> 206 (E5&E6 -> E6&E7)" -> Intersection[validE8["E5&E6"], validE8["E6&E7"]]|>;
Print["  sampled levels where both charts of a handover are usable: ", ov];
chk["T: OVERLAP at the cubic handover 200 -> 204 (both charts usable at L = 201: rates 1 and 1) and at the quintic handover 201 -> 203 (both usable at L = 403/2: rates 1/2 and 1/2)",
  MemberQ[ov["cubic 200 -> 204 (E2&E1 -> p1)"], 201] && MemberQ[ov["quintic 201 -> 203 (E4&E5 -> E5&E6)"], 403/2]];
chk["T: NO OVERLAP at the quintic handover 203 -> 206: no sampled level has both charts usable, and at L = 204 both rates vanish (E5&E6 from above, E6&E7 from below)",
  ov["quintic 203 -> 206 (E5&E6 -> E6&E7)"] === {} && SelectFirst[tabE8["E5&E6"], #[[1]] == 204 &][[2, 1]] <= 0 && SelectFirst[tabE8["E6&E7"], #[[1]] == 204 &][[2, 1]] <= 0];
];
(* E7 control *)
If[mode === "E7",
gridE7 = <|"E4&E5" -> {105, 106, 213/2, 107, 215/2}, "E5&E6" -> {207/2, 104, 209/2, 105, 106, 110, 227/2, 114, 229/2}, "p6" -> {227/2, 114, 229/2, 116, 120}|>;
tabE7 = Association[Table[Module[{tA = AbsoluteTime[], out}, out = Table[{L, rateE7[ch, L, d1]}, {L, gridE7[ch]}]; Print["    (E7 ", ch, ": ", Round[AbsoluteTime[] - tA, 0.1], " s)"]; ch -> out], {ch, Keys[gridE7]}]];
validE7 = Association[Table[ch -> Select[tabE7[ch], #[[2, 1]] > 0 &][[All, 1]], {ch, Keys[gridE7]}]];
chk["T (E7 control): every E7 rate is resolved below its truncation and converged", AllTrue[Flatten[Values[tabE7], 1], #[[2, 1]] =!= Infinity && #[[2, 1]] < #[[2, 2]] && #[[2, 3]] &]];
Print["  E7 control, usable sampled levels: ", Map[MinMax, validE7]];
ctrl["T (E7 control): the same test reproduces the E7 limits: E4&E5 usable for L < 107, E5&E6 for 104 < L < 114, p6 for L > 114, and E5&E6/p6 have no common usable level (v-rev4 CRITICAL-1)",
  validE7["E4&E5"] == Select[gridE7["E4&E5"], # < 107 &] && validE7["E5&E6"] == Select[gridE7["E5&E6"], 104 < # < 114 &] && validE7["p6"] == Select[gridE7["p6"], # > 114 &] &&
   Intersection[validE7["E5&E6"], validE7["p6"]] === {} && Intersection[validE7["E4&E5"], validE7["E5&E6"]] =!= {}];
Do[Print["  E7 ", StringPadRight[ch, 6], " {L, {rate, truncation, converged}}: ", tabE7[ch]], {ch, Keys[gridE7]}];
Global`pkgPut[<|"note" -> "lr8/a1 a1-charts.wls E7: the E7 control of the tropical chart test (quartic arm of E7).", "rates" -> tabE7, "valid" -> validE7|>, a1Root <> "/data/a1-charts-E7.m"];
];
If[mode === "E8",
(* the reciprocal identity in action at the 203 -> 206 window: the sizes of X, eta, gam *)
Module[{L = 409/2, A, B, C, E, rt},
  {A, B, C, E} = d1;
  Print["  at L = 409/2 (inside the 203 -> 206 window, both charts O(1)): rates ", rateE8["E5&E6", L, d1], ", ", rateE8["E6&E7", L, d1]]];
ctrl["T: the test detects an unusable chart: E4&E5 at L = 405/2 (above its interval) has rate <= 0", SelectFirst[tabE8["E4&E5"], #[[1]] == 405/2 &][[2, 1]] <= 0];

(* the reciprocal identity in action: 3 al'(E5&E6) iota'(E6&E7) -> -1/4 in the window 203 < L < 205 (X large, eta, gam small) *)
prodAt[L_, {A_, B_, C_, E_}] := Module[{NS = Max[34, 2 (210 - L) + 24], a, b, c, ee, D1, D2, t1, t2, t3, r2, E1, E2, E3, E4, alp, iot, pr},
   a = A s^2 + O[s]^NS; b = B s^6 + O[s]^NS; c = C s^12 + O[s]^NS; ee = E s^(2 (210 - L)) + O[s]^NS;
   D1 = 1 + O[s]^NS; D2 = a; t1 = b/a; t3 = ee/a;
   Do[t3 = ee/D2; t2 = (c - D1 t3)/D2; t1 = (b - D1 t2 - t3)/D2; D2 = a - D1 t1 - t2; D1 = 1 - t1, {nIt + 6}];
   r2 = (D1 - Sqrt[D1^2 - 4 D2])/2;
   E1 = r2 + t1; E2 = r2 t1 + t2; E3 = r2 t2 + t3; E4 = r2 t3;
   alp = t2/t1^2; iot = (E2^2 - 3 E1 E3)/(12 E4);
   pr = expS[3 alp iot];
   {leadOrd[pr][[1]]/2, Together[SeriesCoefficient[pr, 0]], leadOrd[expS[pr + 1/4]][[1]]/2}];
prodTab = Table[{L, prodAt[L, d1]}, {L, {407/2, 204, 409/2}}];
Print["  3 al' iota' at L = 407/2, 204, 409/2: {L, {leading order (delta), constant term, order of (3 al' iota' + 1/4)}}: ", prodTab];
chk["T: at L = 407/2, 204, 409/2 the product 3 al'(E5&E6) iota'(E6&E7) is -1/4 + O(delta^k), k > 0 (the reciprocal identity K7 in the window): |3 al'| and |iota'| cannot both be small there",
  AllTrue[prodTab, #[[2, 1]] == 0 && #[[2, 2]] == -1/4 && #[[2, 3]] > 0 &]];

(* A4: the model region in the root sense (HAND; exponent arithmetic).  The A4 model is P_0(v) = v^5 - v^4 - e (lambda = -e); the actual quintic
   differs by a v^3 - b v^2 + c v.  For 0 < u = 210 - L the four small roots of the model have size rho = |e|^{1/4} and there the dominant terms are
   v^4 and e; the perturbation terms relative to v^4 at |v| = rho are a/rho, b/rho^2, c/rho^3, of orders 1 - u/4, 3 - u/2, 6 - 3u/4 (the big root
   ~ 1 sees a, b, c directly, orders 1, 3, 6).  All positive iff u < 4, i.e. L > 206.  (For u < 0 the five roots ~ |e|^{1/5} > 1 and the ratios
   a/rho^2, b/rho^3, c/rho^4 have orders 1 - 2u/5, 3 - 3u/5, 6 - 4u/5 > 0.)
   Run 1 of this script used the coefficients E2, E3 of the DEFLATED quartic instead of a, b, c: wrong, since the model itself has E2 = e at leading
   order (the deflation of v^5 - v^4 - e); the check then failed at L = 210, the model point, which exposed the error. *)
a4ord = Table[{L, Module[{u = 210 - L}, If[u >= 0, {1 - u/4, 3 - u/2, 6 - 3 u/4}, {1 - 2 u/5, 3 - 3 u/5, 6 - 4 u/5}]]}, {L, Range[204, 212, 1/2]}];
Print["  A4 model region (root sense; orders of the three perturbation ratios at L): ", a4ord];
chk["T (A4, HAND arithmetic): the A4 model holds in the root sense exactly for L > 206 on the sampled levels 204 .. 212 (all three ratios of positive order)",
  Select[a4ord, Min[#[[2]]] > 0 &][[All, 1]] == Select[Range[204, 212, 1/2], # > 206 &]];
ctrl["T (A4): the criterion is not vacuous: at L = 205 the ratio a/rho has negative order", Min[SelectFirst[a4ord, #[[1]] == 205 &][[2]]] < 0];

Global`pkgPut[<|"note" -> "lr8/a1 a1-charts.wls: tropical rates (delta-order of theta_arm = log(lamEx/lead) as t -> oo at fixed level L) of the E7-type charts at the E8 corners, sampled at half-integer levels with two random coefficient draws; validity intervals (open) and the handover overlaps; E7 control; the A4 model region in the root sense (no chart).",
   "rates" -> tabE8, "valid" -> validE8, "intervals" -> intE8, "overlaps" -> ov, "E7control" -> "data/a1-charts-E7.m (mode E7)",
   "regions" -> <|"C-" -> "node chart (E7 type), not tested here", "C+" -> "node chart (E7 type), not tested here", "E2&E1" -> "L < 202", "p1" -> "L > 200", "E4&E5" -> "L < 202 (quintic side)",
     "E5&E6" -> "201 < L < 204", "E6&E7" -> "204 < L < 208", "p7" -> "no chart; A4 model region (root sense) L > 206", "p8" -> "exact A1 chart on {8}, all L above the node region"|>,
   "ownRate" -> <|"E2&E1" -> 1, "p1" -> 2, "E4&E5" -> 1, "E5&E6" -> 1, "E6&E7" -> 1, "p7" -> 1, "p8" -> 3, "C-" -> 3/2, "C+" -> 3/2|>,
   "ownRateDefinition" -> "ownRate = the lowest delta-order of c_p along the path (a1-series.wls cOrdersAlongD), i.e. the order of theta_p at lambda = lambda*_p (E7 check: the leading term of theta_p at lambda* is -c_p's leading part); for C-+ it is the order of c = -+ r (Q2 + Q4 + Q8); E7's node 'own rate 1' (L(W) at a generic w3) is not computed here",
   "armRate" -> <|"E2&E1" -> "min(2, 202 - L)", "p1" -> "min(2, L - 200)", "E4&E5" -> "min(1, 202 - L)", "E5&E6" -> "min(1, L - 201, 204 - L)", "E6&E7" -> "min(1, L - 204, 208 - L)",
     "p7" -> "no chart (A4 model, root sense: min(1 - u/4, 3 - u/2, 6 - 3u/4), u = 210 - L)", "p8" -> "exact chart", "C-" -> "not tested", "C+" -> "not tested"|>,
   "armRateDefinition" -> "the delta-order of theta_arm = log(lamEx/lead) as t -> oo at fixed level L (|lambda_C| = e^{(L - 199) t}); EXACT at sampled half-integer levels (two random draws), HAND as the min of linear forms; base corrections (log(-w3/lambda_C), b-ratios) are O(delta) and not included"|>, a1Root <> "/data/a1-charts.m"];
Print["  wrote data/a1-charts.m"]];
summaryExit[];
