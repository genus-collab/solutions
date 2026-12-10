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
(* b2-book.wls -- agent b2 of lr8 (E8 large radius, stage B, SECOND independent implementation), 15 Oct 2026.
   The bookkeeping along the nine canonical strings of E8 and the GO/NO-GO identity R(q) M(h) = A^{-1}_pred(h) (81 entries).
   Engine: b2-lib.wl (own code, from the rules).  Skeleton: data/b2-geom.m (b2-geom.wls, NUMERICAL large-t type).
   Inputs (read only, sha256 checked): P/scripts/data/e8/e8-group-data.m 4a106673; P/work/eki/data/e8lg-k2.m 75efd75d (LP, LW, LR, AinvClosed);
   P/work/route2e8/o2/s215/data/e8-s215.m 83a5311a (R; the O2 consumer checks of the brief); LR8/a2/e8-corner-integrals.m 50b75013 (transcription
   checks only); LR8/p3/e8-JZ-leading.m 3f1f791a (column order and leading terms); LR8/a1/e8-corners.m 05571af1 (via b2-geom.m).
   B0 inputs; B1 the rules (transcription, invertibility, periods, sheet sums, hairpins); B2 the sign eps_b from the tail; B3 rows, event lists,
   c+- against a2's by-product; B4 THE IDENTITY (81 Laurent identities, 81 meromorphic entries simplified exactly, numerical control at 5 complex h
   with a negative control); B5 chart conventions (rows unchanged) and the identifications I3, I4 denied (controls); B6 single wrong rules
   (controls).  Writes e8-M.m, data/b2-book.m, data/b2-events.txt.  Exit 0 iff all checks passed and all controls detected. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nP = 0; nF = 0; nC = 0; nCd = 0; fails = {};
check[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++; AppendTo[fails, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
control[l_, det_] := Module[{ok = TrueQ[det]}, nC++; If[ok, nCd++; nP++, nF++; AppendTo[fails, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sec[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
sci[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True,
    Module[{e = Floor[Log10[v]]}, ToString[NumberForm[v/10.^e, {3, 1}]] <> "e" <> ToString[e]]]];
P = Global`pkgVProj;
B2 = (Global`pkgVSP <> "/lr8/b2");
LR8 = DirectoryName[B2];
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
Print["b2-book.wls  ", DateString[], "  ", $Version];

sec["B0  inputs"];
fGD = P <> "/scripts/data/e8/e8-group-data.m"; fK2 = P <> "/work/eki/data/e8lg-k2.m"; fS215 = P <> "/work/route2e8/o2/s215/data/e8-s215.m";
fS215w = P <> "/work/route2e8/o2/s215/e8-s215.wls"; fA2 = LR8 <> "/a2/e8-corner-integrals.m"; fP3 = LR8 <> "/p3/e8-JZ-leading.m";
fGeo = B2 <> "/data/b2-geom.m"; fLib = B2 <> "/scripts/b2-lib.wl";
check["B0a e8-group-data.m sha256 4a106673...", sha[fGD] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
check["B0b e8lg-k2.m (A^{-1}_pred) sha256 75efd75d...", sha[fK2] === "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f"];
check["B0c e8-s215.m sha256 83a5311a...", sha[fS215] === "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"];
check["B0d e8-corner-integrals.m (a2) sha256 50b75013...", sha[fA2] === "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2"];
check["B0e e8-JZ-leading.m (p3) sha256 3f1f791a...", sha[fP3] === "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"];
Print["  b2-geom.m sha256 ", sha[fGeo], ";  b2-lib.wl sha256 ", sha[fLib]];
s215 = Global`pkgGet[fS215];
check["B0f O2 consumer check: e8-s215.m verdict result = ALL CHECKS PASSED (47/47 checks, 77/77 controls, 0 kernel messages)",
  s215["verdict"]["result"] === "ALL CHECKS PASSED" && s215["verdict"]["checks"] === {47, 0} && s215["verdict"]["controls"] === {77, 77} &&
   s215["verdict"]["kernelMessages"] === 0];
check["B0g O2 consumer check: the recorded script sha256 is 999da24d... (and the script file on disk has that hash)",
  s215["script"]["sha256"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034" && sha[fS215w] === s215["script"]["sha256"]];
check["B0h O2 consumer check: the orb sha256 b76d0fc5... is recorded in e8-s215.m",
  StringContainsQ[ToString[s215["orb"]], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"]];
check["B0i O2 consumer check: no e8-s215.FAILED.m beside e8-s215.m", ! Global`pkgFileExistsQ[DirectoryName[fS215] <> "e8-s215.FAILED.m"]];
Global`pkgGet[fLib];
k2 = Association[Global`pkgGet[fK2]]; a2 = Global`pkgGet[fA2]; p3 = Global`pkgGet[fP3]; geo = Global`pkgGet[fGeo];
Rq = s215["R"] /. Global`qQ -> q;
labs = geo["labels"];
check["B0j R: rows m = (0, 8, 10, 17, 18, 26, 35, 49, 51) = the rays of e8lg-k2.m in order; columns = the tracker labels; det R = -4 q^210 (recomputed)",
  s215["rows"] === k2["rays"][[All, 2]] === {0, 8, 10, 17, 18, 26, 35, 49, 51} && k2["rays"][[All, 1]] === ConstantArray[30, 9] &&
   s215["columns"] === labs === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Expand[Det[Rq] + 4 q^210] === 0];
check["B0k A^{-1}_pred point columns = (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8) with weights (-2,4),(-4,6),(-2,4),(-4,6),(-6,8),(-8,10),(-2,4); p3's columnOrder = these + (1_C, omega_C)",
  k2["ptNames"] === ptCols && k2["wts"] === {{-2, 4}, {-4, 6}, {-2, 4}, {-4, 6}, {-6, 8}, {-8, 10}, {-2, 4}} && p3["columnOrder"] === Join[ptCols, {"1_C", "omega_C"}]];
Gp = Table[Gamma[-k2["wts"][[p, 1]] hh/2] Gamma[-k2["wts"][[p, 2]] hh/2]/Gamma[-hh], {p, 7}];
check["B0l the Gamma factors are G1, G2, G1, G2, G3, G4, G1 (G_m = Gamma(m h) Gamma(-(m+1) h)/Gamma(-h)) and equal a2's",
  Gp === (Gamma[# hh] Gamma[-(# + 1) hh]/Gamma[-hh] & /@ {1, 2, 1, 2, 3, 4, 1}) &&
   Gp === ({a2["Gamma"]["G1"], a2["Gamma"]["G2"], a2["Gamma"]["G1"], a2["Gamma"]["G2"], a2["Gamma"]["G3"], a2["Gamma"]["G4"], a2["Gamma"]["G1"]})];
check["B0m p3's leading terms along the path: J_e = (2/h) e^{h (level_e t + i pi phase_e)} for the seven points (levels, phases of a2's table) and 1_C, J_omega = -x3 kappa_C^h with x3 = t - i pi/10",
  Module[{cols = p3["columns"], cr2 = a2["corners"], lp},
   lp = Table[SelectFirst[cr2, #["corner"] === c &], {c, ptCols}];
   AllTrue[Range[7], Simplify[cols[[#]]["leadingTermPath"] - 2 E^(hh (I Pi lp[[#]]["phaseOverPi"] + lp[[#]]["level"] Global`tt))/hh] === 0 &] &&
    Simplify[cols[[8]]["leadingTermPath"] - 2 E^(hh (I Pi (-113/12) + 199 Global`tt))/hh] === 0 &&
    Simplify[cols[[9]]["leadingTermPath"] + (Global`tt - I Pi/10) E^(hh (I Pi (-113/12) + 199 Global`tt))] === 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["B1  the rules: transcription against a2, invertibility, periods, sheet sums, hairpins"];
G4e = a2["Gamma"]["G4"]; G3e = a2["Gamma"]["G3"]; G2e = a2["Gamma"]["G2"]; G1e = a2["Gamma"]["G1"];
okPn4 = And @@ Flatten[Table[Expand[Simplify[(a2["A4"]["PnExpr"] /. {Global`n -> nn0, Global`i -> ii0})/G4e] - Pval["A4", nn0, vL[ii0]]] === 0,
     {nn0, 0, 19}, {ii0, 1, 5}]];
okRh4 = And @@ Flatten[Table[tL[a2["A4"]["relabelTopExpr"] /. {Global`n -> nn0, Global`i -> ii0}] === rhoTop["A4", nn0, vL[ii0]], {nn0, 0, 39}, {ii0, 1, 5}]];
check["B1a A4 (p7): my P_n[v_i] and rho_n[v_i] equal a2's PnExpr/G4 and relabelTopExpr for n = 0..19 (values) and 0..39 (relabelling), i = 1..5", okPn4 && okRh4];
okPn3 = And @@ Flatten[Table[Expand[Simplify[(a2["A3"]["PnExpr"] /. {Global`n -> nn0, Global`i -> ii0})/G3e] - Pval["A3", nn0, vL[ii0]]] === 0,
     {nn0, 0, 11}, {ii0, 1, 4}]];
okRh3 = And @@ Flatten[Table[tL[a2["A3"]["relabelTopExpr"] /. {Global`n -> nn0, Global`i -> ii0}] === rhoTop["A3", nn0, vL[ii0]], {nn0, 0, 23}, {ii0, 1, 4}]];
check["B1b A3 (E6&E7): my P_n and rho_n equal a2's PnExpr/G3 and relabelTopExpr (n = 0..11 / 0..23)", okPn3 && okRh3];
(* passage of every positive root with the NATURAL bottom chart (v_i on the i-th position of the corner) against a2's passRoot forms *)
natVal[m_, n_, cs_, labsN_] := Expand[Sum[cs[[i]] Pval[m, n, labsN[[i]]], {i, Length[cs]}]];
okPR4 = And @@ Flatten[Table[Module[{c = armC[g, "qui"], ab},
      ab = {Global`aa -> pr[g, al[7]], Global`bb -> pr[g, al[6]], Global`cc -> pr[g, al[5]], Global`dd -> pr[g, al[4]], Global`n -> nn0};
      Expand[Simplify[(a2["A4"]["passRoot"] /. ab)/G4e] - natVal["A4", nn0, c, vL /@ Range[5]]] === 0], {g, posR}, {nn0, 0, 19}]];
okPR3 = And @@ Flatten[Table[Module[{c = armC[g, "qui"][[2 ;; 5]], ab},
      ab = {Global`aa -> pr[g, al[6]], Global`bb -> pr[g, al[5]], Global`cc -> pr[g, al[4]], Global`n -> nn0};
      Expand[Simplify[(a2["A3"]["passRootMod3"][[Mod[nn0, 3] + 1]] /. ab)/G3e] - natVal["A3", nn0, c, vL /@ Range[4]]] === 0], {g, posR}, {nn0, 0, 11}]];
okPR2 = And @@ Flatten[Table[Module[{cE = armC[g, "cub"], cF = armC[g, "qui"][[3 ;; 5]], ab1, ab2, f},
      f = If[EvenQ[nn0], a2["A2"]["passRootEven"], a2["A2"]["passRootOdd"]];
      ab1 = {Global`aa -> pr[g, al[1]], Global`bb -> pr[g, al[2]], Global`n -> nn0}; ab2 = {Global`aa -> pr[g, al[5]], Global`bb -> pr[g, al[4]], Global`n -> nn0};
      Expand[Simplify[(f /. ab1)/G2e] - natVal["A2", nn0, cE, {"v1", "v2", "v3"}]] === 0 &&
       Expand[Simplify[(f /. ab2)/G2e] - natVal["A2", nn0, cF, {"v1", "v2", "v3"}]] === 0], {g, posR}, {nn0, 0, 5}]];
okPR1 = And @@ Flatten[Table[Module[{f = a2["A1"]["passRoot"]},
      And @@ Table[Expand[Simplify[(f /. {Global`bb -> pr[g, cr[[2]]], Global`n -> nn0})/G1e] - natVal["A1", nn0, armC[g, cr[[1]]][[cr[[3]]]], {"vL", "vs"}]] === 0,
        {cr, {{"cub", al[2], {2, 3}}, {"qui", al[4], {4, 5}}, {"oct", al[8], {1, 2}}}}]], {g, posR}, {nn0, 0, 5}]];
check["B1c the passage of each of the 120 positive roots equals a2's closed forms: A4 passRoot (n = 0..19), A3 passRootMod3 (0..11), A2 passRootEven/Odd at p1 and E5&E6 (0..5), A1 passRoot at E2&E1, E4&E5, p8 (0..5)",
  okPR4 && okPR3 && okPR2 && okPR1];
(* invertibility, roots to roots, integer Laurent values, for every corner and n in -10..30 *)
okInv = True; badInv = {};
Do[Do[Module[{u = up[p, nn0, g], d},
     If[! MemberQ[allR, u[[2]]], okInv = False; AppendTo[badInv, {p, nn0, g}]];
     d = Catch[down[p, nn0, u[[2]]]];
     If[! (ListQ[d] && d[[2]] === g && Expand[d[[1]] + u[[1]]] === 0), okInv = False; AppendTo[badInv, {p, nn0, g, "down"}]];
     If[! AllTrue[CoefficientList[Expand[q^60 u[[1]]], q], IntegerQ], okInv = False; AppendTo[badInv, {p, nn0, g, "nonint"}]]], {g, allR}, {nn0, -10, 30}],
  {p, ptCols}];
check["B1d for every corner, every root (240) and n = -10..30: the upward passage maps roots to roots, the downward passage inverts it (value negated), and the value is an integer Laurent polynomial",
  okInv];
If[badInv =!= {}, Print["  bad: ", Take[badInv, UpTo[10]]]];
period[p_] := Module[{cd = cornerTab[][p], ps}, ps = Table[perm[cd, nn0], {nn0, 0, 59}];
   SelectFirst[Range[60], AllTrue[Range[0, 59 - #], Function[x, ps[[x + 1]] === ps[[Mod[x + #, 60] + 1]]]] &]];
pers = period /@ ptCols;
Print["  periods of the position permutations pi_n: ", AssociationThread[ptCols -> pers]];
check["B1e the permutations pi_n have exact periods A1: 2 (E2&E1, E4&E5, p8), A2: 6 (p1, E5&E6), A3: 12 (E6&E7), A4: 20 (p7); pi_0 = identity at every corner",
  pers === {2, 6, 2, 6, 12, 20, 2} && AllTrue[ptCols, perm[cornerTab[][#], 0] === Range[Length[cornerTab[][#]["idx"]]] &]];
okSum = AllTrue[Flatten[Table[{p, nn0}, {p, ptCols}, {nn0, -10, 30}], 1],
   Function[pn, Expand[Total[Function[x, Pval[cornerTab[][pn[[1]]]["model"], pn[[2]], x]] /@ cornerTab[][pn[[1]]]["B"]]] === 0]];
check["B1f sheet sums: sum over the bottom labels of P_n vanishes at every corner and n = -10..30 (so a constant added to c changes no value)", okSum];
hpA4 = And @@ Flatten[Table[Module[{Kq = q^4 - q^-4},
      Table[Expand[Pval["A4", kk0, vL[ii0]] - Pval["A4", kk0 - 1, vL[ii0]] - If[ii0 == 1, -q^(2 kk0) Kq, If[Mod[ii0 - 2 + kk0, 4] == 0, q^(2 kk0) Kq, 0]]] === 0, {ii0, 1, 5}]],
     {kk0, -5, 22}]];
check["B1g A4 hairpins (P_k - P_{k-1})[v1] = -q^{2k} K_A4, +q^{2k} K_A4 on v_{j+2} with j = Mod[-k,4], 0 on the other small labels (k = -5..22)", hpA4];
Print["  canonical charts: ", Table[p -> {cornerTab[][p]["idx"], cornerTab[][p]["B"], cornerTab[][p]["T"]}, {p, ptCols}]];
check["B1h canonical charts: E6&E7 bottom (v1, v4, v2, v3) on (f2..f5), top (t0, t3, t1, t2); p7 bottom (v1, v2, v5, v3, v4) on (f1..f5), top (t4, t0, t3, t1, t2)",
  cornerTab[]["E6&E7"]["B"] === {"v1", "v4", "v2", "v3"} && cornerTab[]["E6&E7"]["T"] === {"t0", "t3", "t1", "t2"} &&
   cornerTab[]["p7"]["B"] === {"v1", "v2", "v5", "v3", "v4"} && cornerTab[]["p7"]["T"] === {"t4", "t0", "t3", "t1", "t2"}];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["B2  the strings with eps = +1; the sign eps_b from the tail coefficient"];
skel = geo["skeleton"];
run1 = Association[Table[l -> runStr[skel[l], 1], {l, labs}]];
check["B2a all nine strings run (every intermediate root is a root of E8)", AllTrue[Values[run1], AssociationQ]];
gEnd = Table[run1[l]["gEnd"], {l, labs}];
Do[Print["  ", StringPadRight[labs[[b]], 3], " final root (eps = +1) ", ts[gEnd[[b]]], "  alpha_3-coefficient ", gEnd[[b, 3]], "  dim ", dimsE8[[b]]], {b, 9}];
epsB = Sign[gEnd[[All, 3]]];
check["B2b |alpha_3-coefficient of the final root| = dim(b) for all nine labels (1,2,2,3,3,4,4,5,6): the tail coefficient is +-dim(b)/30 (not an input of the rules)",
  Abs[gEnd[[All, 3]]] === dimsE8];
Print["  eps_b = ", AssociationThread[labs -> epsB]];
check["B2c eps_b = +1 for all nine labels (the tail coefficient eps gamma_3/30 must be +dim(b)/30, lem:E8Inorm)", epsB === ConstantArray[1, 9]];
fRoot = epsB gEnd;
check["B2d the final root of string 6 (C-) is the highest root (2,4,6,5,4,3,2,3)", fRoot[[9]] === {2, 4, 6, 5, 4, 3, 2, 3}];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["B3  rows, the event lists, and a2's c+- prediction"];
rows = Table[epsB[[b]] rowOf[run1[labs[[b]]]], {b, 9}];
Cm = Expand[rows[[All, 1 ;; 7]]]; cP = Expand[rows[[All, 8]]]; cM = Expand[rows[[All, 9]]];
Wb = Expand[-(cP + cM)]; Rb = Expand[2 I cM];
Do[Print["  ", StringPadRight[labs[[b]], 3], " C = ", ts[Cm[[b]]], "  c+ = ", ts[cP[[b]]], "  c- = ", ts[cM[[b]]]], {b, 9}];
nEv = Table[Length[run1[l]["events"]], {l, labs}];
evTypes = Counts[Flatten[Table[#["type"] & /@ run1[l]["events"], {l, labs}]]];
Print["  events per string ", AssociationThread[labs -> nEv], "; total ", Total[nEv], "; by type ", evTypes];
check["B3a event count = 9 starts + 582 crossings + 119 passes + 2 x 54 U-turns + 56 C-turns = 874 (the skeleton of b2-geom.m)",
  Total[nEv] == 874 && Lookup[evTypes, "crossing"] == 582 && Lookup[evTypes, "pass"] == 119 && Lookup[evTypes, "Uturn"] == 108 && Lookup[evTypes, "Cturn"] == 56];
check["B3b c-: K_C- enters only T_6, with coefficient q^16; c+ equals a2's per-label prediction (1, q^2+q^12, q^8+q^14, ..., derived there from R and A^{-1}_pred)",
  cM === a2["C"]["closedFormPerLabel"]["cMinus"] && Expand[cP - a2["C"]["closedFormPerLabel"]["cPlus"]] === ConstantArray[0, 9]];
check["B3c every entry of the table is an integer Laurent polynomial in q", AllTrue[Flatten[{Cm, cP, cM}], AllTrue[CoefficientList[Expand[q^80 #], q], IntegerQ] &]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["B4  THE IDENTITY  R(q) M(h) = A^{-1}_pred(h)"];
LPm = k2["LP"]; LWv = k2["LW"]; LRv = k2["LR"];
lauOK[cm_, w_, rr_] := Join[Flatten[Table[Expand[(Rq . cm)[[kr, p]] - LPm[[p, kr]]] === 0, {kr, 9}, {p, 7}]],
   Table[Expand[(Rq . w)[[kr]] - LWv[[kr]]] === 0, {kr, 9}], Table[Expand[(Rq . rr)[[kr]] - LRv[[kr]]] === 0, {kr, 9}]];
lau = lauOK[Cm, Wb, Rb];
nEq = Count[lau, True];
Print["  Laurent identities holding: ", nEq, " of ", Length[lau]];
check["B4a the 81 Laurent identities sum_b R_kb C_bp = LP[p,k] (63), sum_b R_kb W_b = LW[k] (9), sum_b R_kb R_b = LR[k] (9) hold in Z[i][q, 1/q]",
  nEq == 81 && Length[lau] == 81];
Mm = Table[Join[Table[Cm[[b, p]] Gp[[p]]/zz, {p, 7}], {(2 Wb[[b]] HarmonicNumber[-1 - hh] + Pi Rb[[b]])/zz, Wb[[b]]}], {b, 9}];
subsQ = {q -> Exp[I Pi hh], zz -> 2/hh};
diffM = (Rq . Mm - k2["AinvClosed"]) /. subsQ;
merOK = Table[Simplify[Together[Expand[diffM[[kr, c]]]]] === 0, {kr, 9}, {c, 9}];
idEq = Count[Flatten[merOK], True];
Print["  meromorphic entries of R(q) M(h) - A^{-1}_pred(h) simplifying exactly to 0: ", idEq, " of 81"];
check["B4b all 81 entries of R(q) M(h) - A^{-1}_pred(h) simplify exactly to 0 as meromorphic functions of h (q = e^{i pi h}, z = 2/h)", idEq == 81];
check["B4c equivalently the derived rows equal R(q)^{-1} A^{-1}_pred row by row (exact, 9 x 9)",
  Module[{tgt = Inverse[Rq] . (k2["AinvClosed"])}, AllTrue[Flatten[(Mm - tgt) /. subsQ], Simplify[Together[Expand[#]]] === 0 &]]];
hs = {-1/50 - I, -3/10 + I/5, -37/100 + 81 I/100, -123/100 - 2 I/5, -271/100 + 13 I/10};
devAt[mm_, h0_] := Module[{A = N[(Rq . mm) /. subsQ /. hh -> h0, 40], B = N[k2["AinvClosed"] /. subsQ /. hh -> h0, 40]},
   Max[Flatten[MapThread[If[Abs[#1] + Abs[#2] == 0, 0, Abs[#1 - #2]/(Abs[#1] + Abs[#2])] &, {A, B}, 2]]]];
devs = devAt[Mm, #] & /@ hs;
Print["  numerical control at h = ", hs, ": entrywise relative deviations ", sci /@ devs];
check["B4d numerical control of the simplification (40 digits, 5 complex h, Re h < 0): every entrywise relative deviation < 1e-30", Max[devs] < 10^-30];
devsX = devAt[Permute[Mm, Cycles[{{2, 3}}]], #] & /@ hs;
control["the rows of T_2 and T_2' exchanged: the numerical deviation exceeds 1e-3 at every h (" <> StringRiffle[sci /@ devsX, ", "] <> ")", Min[devsX] > 10^-3];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["B5  chart conventions (rows must not change) and the identifications I3, I4 denied (must break the identity)"];
rowsWith[opts_] := Module[{res},
   $b2opt = Join[$b2opt0, opts];
   res = Catch[Table[Module[{r = runStr[skel[l], 1]}, If[! AssociationQ[r], Throw[{"engine refused", l, r}]]; epsB[[Position[labs, l][[1, 1]]]] rowOf[r]], {l, labs}]];
   $b2opt = $b2opt0; res];
nBad[rr_] := If[! MatrixQ[rr], 81, 81 - Count[lauOK[Expand[rr[[All, 1 ;; 7]]], Expand[-(rr[[All, 8]] + rr[[All, 9]])], Expand[2 I rr[[All, 9]]]], True]];
alts = {<|"E5E6T" -> "alt"|>, <|"E6E7T" -> "alt"|>, <|"p7T" -> "alt"|>, <|"p1T" -> "alt"|>, <|"E5E6T" -> "alt", "E6E7T" -> "alt", "p7T" -> "alt", "p1T" -> "alt"|>};
altOK = Table[Module[{rr = rowsWith[o]}, Print["  convention ", o, ": rows unchanged ", rr === rows]; rr === rows], {o, alts}];
check["B5a the top-chart conventions (E5&E6 (t0,t1,t2) with the induced bottom chart (v1,v2,v3,v4) of E6&E7; E6&E7 (t0,t1,t2,t3) with the induced bottom chart (v1,..,v5) of p7; p7 (t0,..,t4); p1 (t0,t1,t2); all four together) leave every row unchanged",
  And @@ altOK];
Module[{nb1 = nBad[rowsWith[<|"E6E7B" -> "naive"|>]], nb2 = nBad[rowsWith[<|"p7B" -> "naive"|>]]},
  control["denying I3 (naive bottom chart (v1,v2,v3,v4) of E6&E7, E5&E6 unchanged): " <> ToString[nb1] <> " of 81 entries fail", nb1 > 0];
  control["denying I4 (naive bottom chart (v1,..,v5) of p7, E6&E7 unchanged): " <> ToString[nb2] <> " of 81 entries fail", nb2 > 0]];

sec["B6  single wrong rules (each must break the identity)"];
ctl = {{"A1 without the odd-gap relabelling", <|"A1odd" -> False|>}, {"A2 gap-0 relabelling in every gap", <|"A2gap" -> False|>},
   {"A3 gap-0 relabelling in every gap", <|"A3gap" -> False|>}, {"A4 gap-0 relabelling in every gap", <|"A4gap" -> False|>},
   {"A4 values without the gap-sheet shift (P_n[v_{j+2}] = q^{2n} P_0[v_{j+2}])", <|"A4sheet" -> False|>},
   {"passages one lift higher", <|"liftShift" -> 1|>}, {"C-turns one lift higher", <|"cShift" -> 1|>}, {"pass gaps exchanged (passes only)", <|"uSwapP" -> True|>}, {"U-turn passages one lift higher (U-turns only)", <|"uLift" -> 1|>},
   {"no transport of the root", <|"transport" -> False|>}, {"starts without the lift relabelling", <|"startRelabel" -> False|>},
   {"A4 inward start with the wrong small label (v_{Mod[1-k,4]+2})", <|"A4inVb" -> "wrong"|>}};
(* fix round M2 (r2, 15 Oct 2026): r1's control "U-turn gaps exchanged" (uSwap) exchanged the gaps at the U-turns AND at the passes
   (LR8/v-book/REPORT.txt M2).  Split into "U-turns only" and "passes only": fix run 1 (logs/b2-book-fix-run1.log) found the U-turn-only
   exchange NOT detected (0 of 81 entries change; an exact symmetry, v-book E9), so it cannot be a control.  It is now the check B6a below
   (rows unchanged); the pass-only exchange is a control, and the U-turn rule is tested by the control "U-turn passages one lift higher". *)
Module[{rrU = rowsWith[<|"uSwapU" -> True|>]},
  check["B6a reading every U-turn with its two gaps exchanged (U-turns only, uSwapU) leaves every row unchanged (" <> ToString[nBad[rrU]] <>
    " of 81 entries change): an exact symmetry of the U-turn rule (v-book E9), hence not a control", rrU === rows && nBad[rrU] == 0]];
Do[Module[{nb = nBad[rowsWith[c[[2]]]]}, control[c[[1]] <> ": " <> ToString[nb] <> " of 81 entries fail", nb > 0]], {c, ctl}];
Module[{rr = rows}, rr[[3]] = -rr[[3]]; control["eps of label 2' flipped: " <> ToString[nBad[rr]] <> " of 81 entries fail", nBad[rr] > 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
sec["OUTPUT"];
rootS[g_] := If[g === None, "-", "(" <> StringRiffle[ToString /@ g, ","] <> ")"];
evLines = Flatten[Table[Module[{evs = run1[l]["events"], b = Position[labs, l][[1, 1]]},
     Join[Table[Module[{e = evs[[i]], val},
        val = epsB[[b]] e["value"];
        StringRiffle[{StringPadRight[l, 3], StringPadLeft[ToString[i], 4], StringPadRight[e["type"], 11], StringPadRight[e["corner"], 6],
           StringPadRight[If[StringStartsQ[e["type"], "start"] || e["type"] === "Cturn", "k=", "n="] <> ToString[e["n"]], 5], StringPadRight[e["dir"], 5],
           StringPadRight[If[e["vertex"] === None, "", ts[e["vertex"]]], 9], StringPadRight[rootS[If[e["before"] === None, None, epsB[[b]] e["before"]]], 20],
           ToString[InputForm[Expand[val]]] <> " [" <> e["unit"] <> "]", "-> " <> rootS[epsB[[b]] e["after"]]}, "  "]], {i, Length[evs]}],
      {"     final root " <> rootS[fRoot[[b]]] <> ", tail coefficient " <> ToString[fRoot[[b, 3]]] <> "/30 = dim(" <> l <> ")/30", ""}]], {l, labs}]];
Global`pkgExport[B2 <> "/data/b2-events.txt", StringRiffle[Join[{"E8 EVENT TABLE (agent b2 of lr8, b2-book.wls): per string, event index, type, corner, gap n (passages) or lift k (start, C-turn), direction, vertex (label index, n), root BEFORE the event (eps included; root coordinates c1..c8 = sum c_k alpha_k, project labelling), value [unit: G_p kappa_p^h for a point corner, kappa_C^h K_C+- for KCp/KCm], -> root after.",
     "Gap conventions: A1/A3 gap n between the local lifts n-1 and n; A2/A4 gap n between n and n+1.", ""}, evLines], "\n"] <> "\n", "Text"];
Print["  wrote data/b2-events.txt"];
Global`pkgPut[<|"note" -> "agent b2 of lr8, b2-book.wls (15 Oct 2026): rows of the E8 bookkeeping (eps_b, table C, c+-, W, R), the final roots, the event lists (eps = +1 values; multiply by eps_b), the identity flags.",
   "labels" -> labs, "eps" -> epsB, "finalRoots" -> fRoot, "C" -> Cm, "cPlus" -> cP, "cMinus" -> cM, "W" -> Wb, "R" -> Rb,
   "events" -> Table[l -> run1[l]["events"], {l, labs}], "laurent" -> lau, "meromorphic" -> merOK, "numericalDeviation" -> devs,
   "identity" -> {idEq, 81}|>, B2 <> "/data/b2-book.m"];
Global`pkgPut[<|"note" -> "agent b2 of lr8 (15 Oct 2026), b2-book.wls: THE MATRIX M(h) of the E8 large-radius bookkeeping (SECOND independent implementation). Rows = the labels b in R(q)'s column order (1, 2, 2', 3, 3', 4, 4', 5, 6); columns = (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) (p3's columnOrder, the columns of A^{-1}_pred in e8lg-k2.m). M_{b,p} = C_{b,p}(q) G_p(hh)/zz, M_{b,1C} = (2 W_b H_{-1-hh} + Pi R_b)/zz, M_{b,omega} = W_b, W_b = -(c+_b + c-_b), R_b = 2 I c-_b; q = E^(I Pi hh), zz = 2/hh, G_m = Gamma(m hh)Gamma(-(m+1) hh)/Gamma(-hh) (G1, G2, G1, G2, G3, G4, G1). V_b = sum_c M_{b,c} J_c + O(t e^{-t} |kappa_C^h|) with J_p = zz kappa_p^hh, J_1C = zz kappa_C^hh, J_omega = -x3 kappa_C^hh (p3). STATUS: the rules (a1)-(a5) HAND; eps_b, the sums and the identity R(q) M = A^{-1}_pred (81/81, exact) EXACT; the ONLY non-exact input is the large-t combinatorial type (S1)-(S5) of the strings (b2-geom.wls: NUMERICAL on [6, 20] + the exact t -> oo limit; to be certified in C3) together with the labels and N_b (a1, NUM; certified in C2); the identifications I1-I4 of the canonical chart are HAND at leading order (their certified form, the chart regions and the bands are stage C/D). R(q) = op's R EXACT (e8-s215.m 83a5311a); 'R is the ray matrix R_E8' is CONDITIONAL on lem:E8Inorm and PL(b).",
   "rows" -> labs, "columns" -> Join[ptCols, {"1_C", "omega_C"}], "C" -> Cm, "cPlus" -> cP, "cMinus" -> cM, "W" -> Wb, "R" -> Rb, "M" -> Mm,
   "symbols" -> "q = E^(I Pi hh), zz = 2/hh, hh = h (Re hh < 0)", "eps" -> AssociationThread[labs -> epsB], "finalRoots" -> AssociationThread[labs -> fRoot],
   "identityEntriesEqual" -> idEq, "identityTotal" -> 81, "laurentIdentities" -> {nEq, 81},
   "inputs" -> <|"e8-group-data.m" -> sha[fGD], "e8lg-k2.m" -> sha[fK2], "e8-s215.m" -> sha[fS215], "e8-corner-integrals.m" -> sha[fA2], "e8-JZ-leading.m" -> sha[fP3],
     "b2-geom.m" -> sha[fGeo], "b2-lib.wl" -> sha[fLib]|>|>, B2 <> "/e8-M.m"];
Print["  wrote e8-M.m (sha256 ", sha[B2 <> "/e8-M.m"], ") and data/b2-book.m"];
sec["SUMMARY"];
Print["SUMMARY  identity ", idEq, "/81 (Laurent ", nEq, "/81);  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCd, " of ", nC, " detected", tm[]];
If[fails =!= {}, Print["  failed: ", fails]];
If[nF == 0 && nCd == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
