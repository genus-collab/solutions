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
(* a1-sym.wls CASES [NIT] [TLIM] [IMPL] [K] -- lr8/a1, FIX ROUND F2 (15 Oct 2026): the tropical chart rates of A1e (a1-charts.wls) with
   SYMBOLIC leading coefficients A, B, C, E (symbols aA, bB, cC, eE) in place of the two random draws.  A port of the verifier's v-a1-sym.wls
   (LR8/v-rev/scripts, sha256 d4e47f67...) into a1's folder as a check of record, one sampled level per case, a longer per-case limit, and
   two implementations of the same recursions:
     IMPL = verbatim  a1's function RE8, copied VERBATIM from a1-charts.wls (sha256 32b0bdab...; checked below: the block of a1-charts.wls
                      appears byte for byte in this file), evaluated with the symbols;
     IMPL = norm      RE8n: the same recursions, with every intermediate series normalised (Together on each coefficient, leading zeros
                      trimmed) and the leading coefficient of EVERY divisor recorded (Sow); the relative truncation K (NS = 2(210 - L) + K on the
                      quintic arm; K = a1 gives a1's NS = Max[34, 2(210 - L) + 24]; the cubic arm always uses a1's NS).
   CASES: comma list chart:level, chart in E21 (E2&E1), p1, E45 (E4&E5), E56 (E5&E6), E67 (E6&E7); e.g. E45:403/2.  NIT: n (default 10); the
   convergence test compares n and n + 4 iterations.  TLIM: seconds per case (TimeConstrained).
   PER CASE (one PASS/FAIL line each):
     c1 the case finished within TLIM;
     c2 the rate (delta-order of R - 1) equals a1's HAND rate function, below the truncation, converged: the coefficients of R - 1 of lower
        order vanish IDENTICALLY as rational functions of aA, bB, cC, eE;
     c3 where a HAND leading coefficient is predicted (REPORT r2, 2.2.2): the leading coefficient of R - 1 equals it;
     c4 (norm) every divisor's leading coefficient, at every step, is a nonzero MONOMIAL in aA, bB, cC, eE: then every coefficient of every
        intermediate series is a Laurent polynomial, the computation specialises at EVERY nonzero (A, B, C, E), and the identical vanishing of
        c2 holds there;
     c5 validation: the symbolic R (both n and n + 4) specialised at a1's draws d1, d2 (SeedRandom[20261015], a1-charts.wls) equals a1's RE8 run
        with those numbers, up to the common truncation, which lies above the rate.
   CONTROLS (the check code on altered input): the rate code on R - 1 + s^(2 rate - 1); the validation of the first case with d2's numbers
   against d1's specialisation; (norm) the monomial test on the divisor list with one entry multiplied by (aA + eE); the leading-coefficient
   comparison against the prediction times (1 + aA).
   Writes data/a1-sym-IMPL-TAG.m.  ASCII only; exit 1 on any failure. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "a1-lib.wl"];
args = Rest[$ScriptCommandLine];
casesArg = If[Length[args] >= 1, args[[1]], "E45:403/2"];
nIt = If[Length[args] >= 2, ToExpression[args[[2]]], 10];
tLim = If[Length[args] >= 3, ToExpression[args[[3]]], 120];
impl = If[Length[args] >= 4, args[[4]], "norm"];
kArg = If[Length[args] >= 5, args[[5]], "a1"];
codeOf = <|"E21" -> "E2&E1", "p1" -> "p1", "E45" -> "E4&E5", "E56" -> "E5&E6", "E67" -> "E6&E7"|>;
cases = Map[Function[c, Module[{p = StringSplit[c, ":"]}, {codeOf[p[[1]]], ToExpression[p[[2]]]}]], StringSplit[casesArg, ","]];
Print["a1-sym.wls  ", DateString[], "  cases ", cases, "  n = ", nIt, " (and n + 4)  per-case limit ", tLim, " s  implementation ", impl, "  K = ", kArg];
If[! MemberQ[{"verbatim", "norm"}, impl] || ! (kArg === "a1" || IntegerQ[ToExpression[kArg]]) || MemberQ[cases, {Missing[__], _}],
  Print["FAIL  bad arguments"]; Print["SOME CHECKS FAILED"]; Exit[1]];

section["S0  the verbatim copy of a1's RE8"];
fCh = a1Dir <> "/a1-charts.wls";
chk["a1-charts.wls sha256 32b0bdab94e8664fcc73cf082fbf45a6690ea9c82b09fc92a5955b510399b14f", sha[fCh] === "32b0bdab94e8664fcc73cf082fbf45a6690ea9c82b09fc92a5955b510399b14f"];
txtCh = StringReplace[Global`pkgReadString[fCh], "\r\n" -> "\n"]; txtMe = StringReplace[Global`pkgReadString[First[$ScriptCommandLine]], "\r\n" -> "\n"];
blkStart = "RE8[chart_, L_, {A_, B_, C_, E_}, n_] := Module["; blkEnd = "((cp^2 (1 - 2 cp) - be)/sp^3)/(-be)]];";
blk = Module[{p1 = StringPosition[txtCh, blkStart, 1], p2 = StringPosition[txtCh, blkEnd, 1]},
   If[p1 === {} || p2 === {}, "", StringTake[txtCh, {p1[[1, 1]], p2[[1, 2]]}]]];
chk["the definition of RE8 in a1-charts.wls (" <> ToString[StringLength[blk]] <> " characters) appears byte for byte in this script", StringLength[blk] > 1000 && StringContainsQ[txtMe, blk]];

(* ---------------- a1's RE8, VERBATIM from a1-charts.wls (do not edit: the S0 check compares the text) ---------------- *)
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
(* ---------------- end of the verbatim copy ---------------- *)

(* ---------------- RE8n: the same recursions, normalised, with every divisor's leading coefficient recorded ---------------- *)
trimS[sd_] := Module[{cs = sd[[3]], k}, k = LengthWhile[cs, # === 0 &];
   Which[k == 0, sd, k == Length[cs], SeriesData[sd[[1]], sd[[2]], {}, sd[[5]], sd[[5]], sd[[6]]], True, SeriesData[sd[[1]], sd[[2]], Drop[cs, k], sd[[4]] + k, sd[[5]], sd[[6]]]]];
nz[x_] := If[Head[x] === SeriesData, trimS[MapAt[Together, x, 3]], Together[x]];
lcS[x_] := If[Head[x] === SeriesData, If[x[[3]] === {}, 0, First[x[[3]]]], x];
dv[x_] := (Sow[lcS[x], "div"]; x);
RE8n[chart_, L_, {A_, B_, C_, E_}, n_, kk_] := Module[{NS, NSc = Max[34, 2 (210 - L) + 24], a, b, c, ee, T1, T2, T3, p1, p2, D1, D2, t1, t2, t3, alp, bep, sp, cp, vB, E1, E2, E3, E4, A2, A3, A4, al, be, JJ},
   NS = If[kk === "a1", NSc, 2 (210 - L) + kk];
   a = A s^2 + O[s]^NS; b = B s^6 + O[s]^NS; c = C s^12 + O[s]^NS; ee = E s^(2 (210 - L)) + O[s]^NS;
   Switch[chart,
    "E4&E5", T1 = 1 + O[s]^NS; T2 = a; T3 = b; p1 = nz[c/dv[b]]; p2 = nz[ee/dv[b]];
     Do[p2 = nz[ee/dv[T3]]; p1 = nz[(c - T2 p2)/dv[T3]]; T3 = nz[b - T2 p1 - T1 p2]; T2 = nz[a - T1 p1 - p2]; T1 = nz[1 - p1], {n}];
     nz[(p2 c^2)/(dv[p1]^2 dv[ee] dv[b])],
    "E5&E6", D1 = 1 + O[s]^NS; D2 = a; t1 = nz[b/dv[a]]; t3 = nz[ee/dv[a]];
     Do[t3 = nz[ee/dv[D2]]; t2 = nz[(c - D1 t3)/dv[D2]]; t1 = nz[(b - D1 t2 - t3)/dv[D2]]; D2 = nz[a - D1 t1 - t2]; D1 = nz[1 - t1], {n}];
     alp = nz[t2/dv[t1]^2]; bep = nz[t3/dv[t1]^3]; sp = nz[Sqrt[1 - 3 alp]]; cp = nz[(1 - sp)/3];
     nz[((cp^2 (1 - 2 cp) - bep)/dv[sp]^3)/dv[nz[-ee a^2/dv[b]^3]]],
    "E6&E7", vB = 1 + O[s]^NS;
     Do[E4 = nz[ee/dv[vB]]; E3 = nz[(c - E4)/dv[vB]]; E2 = nz[(b - E3)/dv[vB]]; E1 = nz[(a - E2)/dv[vB]]; vB = nz[1 - E1], {n}];
     A2 = nz[E2/dv[E1]^2]; A3 = nz[E3/dv[E1]^3]; A4 = nz[E4/dv[E1]^4];
     JJ = nz[72 A2 A4 + 9 A2 A3 - 27 A3^2 - 27 A4 - 2 A2^3];
     nz[(-(27/64) nz[(12 A4 - 3 A3 + A2^2)^3]/dv[JJ]^2)/dv[nz[-ee/dv[a]^4]]],
    "E2&E1", al = A s^4 + O[s]^NSc; be = E s^(2 (204 - L)) + O[s]^NSc; vB = 1 + O[s]^NSc;
     Do[vB = nz[1 - (al - be/dv[vB])/dv[vB]], {n}];
     nz[vB^3/dv[nz[1 - be/(dv[al] dv[vB])]]^2],
    "p1", al = A s^4 + O[s]^NSc; be = E s^(2 (204 - L)) + O[s]^NSc; sp = nz[Sqrt[1 - 3 al]]; cp = nz[(1 - sp)/3];
     nz[((cp^2 (1 - 2 cp) - be)/dv[sp]^3)/dv[-be]]]];

expS[x_] := If[Head[x] === SeriesData, MapAt[Together, x, 3], x];
leadOrd[sr_] := Module[{cs = sr[[3]], k}, k = SelectFirst[Range[Length[cs]], Together[cs[[#]]] =!= 0 &, None];
   If[k === None, {Infinity, sr[[5]]/sr[[6]], None}, {(sr[[4]] + k - 1)/sr[[6]], sr[[5]]/sr[[6]], Factor[cs[[k]]]}]];
syms = {aA, bB, cC, eE};
monoQ[f_] := Module[{t = Together[f]}, t =!= 0 && AllTrue[{Numerator[t], Denominator[t]}, Length[MonomialList[Expand[#], syms]] == 1 &]];
pred = <|"E2&E1" -> Function[L, Min[2, 202 - L]], "p1" -> Function[L, Min[2, L - 200]], "E4&E5" -> Function[L, Min[1, 202 - L]],
   "E5&E6" -> Function[L, Min[1, L - 201, 204 - L]], "E6&E7" -> Function[L, Min[1, L - 204, 208 - L]]|>;
(* HAND leading coefficients of R - 1 (REPORT r2, section 2.2.2) *)
predLead = <|{"E2&E1", 401/2} -> 2 eE/aA, {"E2&E1", 201} -> 2 eE/aA, {"E2&E1", 403/2} -> 2 eE/aA,
   {"p1", 401/2} -> -aA^2/(4 eE), {"p1", 201} -> -aA^2/(4 eE), {"p1", 403/2} -> -aA^2/(4 eE), {"p1", 203} -> 9 aA/2,
   {"E4&E5", 401/2} -> -aA cC/bB^2, {"E4&E5", 403/2} -> 2 aA eE/(bB cC), {"E5&E6", 403/2} -> -cC^2/(4 bB eE),
   {"E5&E6", 203} -> (9 aA^3 cC - 9 aA^2 eE - 4 bB^3)/(2 aA^2 bB^2)|>;
SeedRandom[20261015];
draw[] := Table[RandomInteger[{1, 9}]/RandomInteger[{1, 9}] + I RandomInteger[{-9, 9}]/RandomInteger[{1, 9}], {4}];
d1 = draw[]; d2 = draw[];
Print["  a1's random coefficient draws (A, B, C, E): ", d1, ", ", d2];
chk["the draws are a1's (a1-charts.log line 23): d1 = {4 + 5i/3, 5/3 + i/3, 3/4 + 3i/2, 3/4 + i/2}, d2 = {1/2 - 9i/4, 7/8 + i/2, 9/8 - 2i/9, 1 + 5i/8}",
  d1 === {4 + 5 I/3, 5/3 + I/3, 3/4 + 3 I/2, 3/4 + I/2} && d2 === {1/2 - 9 I/4, 7/8 + I/2, 9/8 - 2 I/9, 1 + 5 I/8}];
symR[ch_, L_, n_] := If[impl === "verbatim", {RE8[ch, L, syms, n], {}}, Module[{rr = Reap[RE8n[ch, L, syms, n, If[kArg === "a1", "a1", ToExpression[kArg]]], "div"]},
     {rr[[1]], Flatten[rr[[2]]]}]];
(* the validation: a symbolic series specialised at a draw against a1's RE8 at the same draw (numbers); {all coefficients equal, common truncation in delta} *)
valid[Rs_, d_, ch_, L_, n_] := Module[{Rn = RE8[ch, L, d, n], df}, df = expS[(Rs /. Thread[syms -> d]) - Rn];
   {leadOrd[df][[1]] === Infinity, leadOrd[df][[2]]/2}];

res = {};
Do[Module[{ch = cs[[1]], L = cs[[2]], tA = AbsoluteTime[], r, ok},
   section["case " <> ch <> " at L = " <> ToString[L, InputForm]];
   r = TimeConstrained[Module[{o1 = symR[ch, L, nIt], o2, l1, l12},
       o2 = symR[ch, L, nIt + 4];
       l1 = leadOrd[expS[o1[[1]] - 1]]; l12 = leadOrd[expS[o1[[1]] - o2[[1]]]];
       <|"R1" -> o1[[1]], "R2" -> o2[[1]], "rate" -> l1[[1]]/2, "trunc" -> l1[[2]]/2, "conv" -> TrueQ[l12[[1]] > l1[[1]]], "lead" -> l1[[3]],
        "divs" -> Union[Join[o1[[2]], o2[[2]]]]|>], tLim, $Aborted];
   Print["  ", If[r === $Aborted, "TIME LIMIT (" <> ToString[tLim] <> " s)",
      "rate " <> ToString[r["rate"], InputForm] <> " (HAND " <> ToString[pred[ch][L], InputForm] <> "), truncation " <> ToString[r["trunc"], InputForm] <>
       ", converged " <> ToString[r["conv"]] <> ", leading coefficient " <> ToString[r["lead"], InputForm] <> ", a monomial: " <> ToString[monoQ[r["lead"]]]],
     "   [", Round[AbsoluteTime[] - tA, 0.1], " s, max memory ", memMB[], " MB]"];
   ok = chk["c1 " <> ch <> " L = " <> ToString[L, InputForm] <> ": the symbolic computation finished within " <> ToString[tLim] <> " s", r =!= $Aborted];
   If[ok,
    chk["c2 " <> ch <> " L = " <> ToString[L, InputForm] <> ": rate with symbolic A, B, C, E = the HAND rate " <> ToString[Max[0, pred[ch][L]], InputForm] <>
      " (the lower coefficients of R - 1 vanish identically), resolved below the truncation " <> ToString[r["trunc"], InputForm] <> ", converged (n vs n + 4)",
     r["rate"] == Max[0, pred[ch][L]] && r["rate"] < r["trunc"] && r["conv"]];
    If[KeyExistsQ[predLead, {ch, L}],
     chk["c3 " <> ch <> " L = " <> ToString[L, InputForm] <> ": the leading coefficient of R - 1 equals the HAND prediction " <> ToString[predLead[{ch, L}], InputForm],
      Together[r["lead"] - predLead[{ch, L}]] === 0]];
    If[impl === "norm",
     Print["  divisors: ", Length[r["divs"]], " distinct leading coefficients, e.g. ", Short[Take[r["divs"], UpTo[6]], 2]];
     chk["c4 " <> ch <> " L = " <> ToString[L, InputForm] <> ": every divisor's leading coefficient (" <> ToString[Length[r["divs"]]] <>
       " distinct, all steps, n and n + 4) is a nonzero monomial in aA, bB, cC, eE (the computation specialises at every nonzero (A, B, C, E))",
      Length[r["divs"]] > 0 && AllTrue[r["divs"], monoQ]]];
    Module[{v11 = valid[r["R1"], d1, ch, L, nIt], v12 = valid[r["R1"], d2, ch, L, nIt], v21 = valid[r["R2"], d1, ch, L, nIt + 4], v22 = valid[r["R2"], d2, ch, L, nIt + 4]},
     Print["  validation against a1's RE8 at the draws (equal, common truncation in delta): d1 ", v11, ", d2 ", v12, " (n);  d1 ", v21, ", d2 ", v22, " (n + 4)"];
     chk["c5 " <> ch <> " L = " <> ToString[L, InputForm] <> ": the symbolic R (n and n + 4) specialised at a1's draws d1, d2 equals a1's RE8 with those numbers up to the common truncation, which lies above the rate",
      AllTrue[{v11, v12, v21, v22}, #[[1]] && #[[2]] > r["rate"] &]]];
    AppendTo[res, <|"chart" -> ch, "level" -> L, "impl" -> impl, "K" -> kArg, "nIt" -> nIt, "seconds" -> Round[AbsoluteTime[] - tA, 0.1], "rate" -> r["rate"],
      "handRate" -> Max[0, pred[ch][L]], "truncation" -> r["trunc"], "converged" -> r["conv"], "lead" -> ToString[r["lead"], InputForm], "leadMonomial" -> monoQ[r["lead"]],
      "leadPredicted" -> If[KeyExistsQ[predLead, {ch, L}], ToString[predLead[{ch, L}], InputForm], None],
      "divisorsAllMonomial" -> If[impl === "norm", AllTrue[r["divs"], monoQ], "not recorded (verbatim)"], "nDivisors" -> Length[r["divs"]]|>];
    If[! ValueQ[firstR], firstR = <|"ch" -> ch, "L" -> L, "r" -> r|>],
    AppendTo[res, <|"chart" -> ch, "level" -> L, "impl" -> impl, "K" -> kArg, "nIt" -> nIt, "seconds" -> Round[AbsoluteTime[] - tA, 0.1], "finished" -> False|>]]],
  {cs, cases}];

section["controls (the check code on altered input; on the first finished case)"];
If[ValueQ[firstR],
  Module[{ch = firstR["ch"], L = firstR["L"], r = firstR["r"]},
   ctrl["the rate code detects a lower order: R - 1 + s^(2 rate - 1) for " <> ch <> " at L = " <> ToString[L, InputForm],
    leadOrd[expS[r["R1"] - 1 + s^(2 r["rate"] - 1)]][[1]]/2 < r["rate"]];
   ctrl["the validation detects a wrong specialisation: the symbolic R at d1 against a1's RE8 at d2 (" <> ch <> ", L = " <> ToString[L, InputForm] <> ")",
    Module[{df = expS[(r["R1"] /. Thread[syms -> d1]) - RE8[ch, L, d2, nIt]]}, leadOrd[df][[1]] < leadOrd[df][[2]]]];
   If[KeyExistsQ[predLead, {ch, L}],
    ctrl["the leading-coefficient comparison detects a wrong prediction (the prediction times 1 + aA)", Together[r["lead"] - predLead[{ch, L}] (1 + aA)] =!= 0]];
   If[impl === "norm",
    ctrl["the monomial test detects a non-monomial divisor (the first recorded divisor times aA + eE)",
     ! AllTrue[ReplacePart[r["divs"], 1 -> r["divs"][[1]] (aA + eE)], monoQ]]]],
  Print["  no case finished: the controls cannot run"]; chk["at least one case finished (the controls need one)", False]];

tag = StringReplace[casesArg, {":" -> "-", "/" -> "o", "," -> "_", "&" -> ""}];
Global`pkgPut[<|"note" -> "lr8/a1 a1-sym.wls (fix round F2, 15 Oct 2026): the tropical chart rates of A1e with SYMBOLIC leading coefficients (aA, bB, cC, eE) at sampled levels; rate = delta-order of R - 1 = lamEx/lead - 1; lead = the leading coefficient of R - 1 (InputForm); divisorsAllMonomial = every divisor's leading coefficient is a monomial (norm implementation only): then the vanishing below the rate holds at every nonzero (A, B, C, E) and the rate is exact wherever lead does not vanish; validated against a1's RE8 (a1-charts.wls 32b0bdab) at a1's two draws.",
   "cases" -> res, "args" -> args|>, a1Root <> "/data/a1-sym-" <> impl <> "-" <> tag <> ".m"];
Print["  wrote data/a1-sym-" <> impl <> "-" <> tag <> ".m"];
summaryExit[];
