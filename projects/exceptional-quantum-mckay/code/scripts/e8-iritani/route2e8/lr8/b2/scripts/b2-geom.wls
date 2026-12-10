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
(* b2-geom.wls -- agent b2 of lr8 (E8 large radius, stage B, the SECOND independent implementation), 15 Oct 2026.
   THE LARGE-t GEOMETRY OF THE NINE CANONICAL STRINGS OF E8 (independent of h): the numerical INPUT (S1)-(S5) of the bookkeeping, to be certified
   in stage C (C3).  Own code (the E7 b-geom.wls was read for the method only).
   Inputs (read only, sha256 checked before use):
     DEF = P/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m  (cf25a987...): labels in tracker order,
           canonical bend lists (jo, nStart, k0, canon), "ref" = the run-1 track's continued logs ell_j(t) at 1049 samples (281 in [6, 20]);
     A1  = LR8/a1/e8-corners.m (05571af1...): corner of each label, level, phase, canonical log lambda*, model, N_b (NUM).
   Obstacle j:n = ell_j + 2 pi i n (j = tracker index 1..9 = labels 1, 2, 2', 3, 3', 4, 4', 5, 6); local lift k = n + N_j.
   Far end = log 50 + max_j Re ell_j + i pi k0 (the tracker's convention, vt-events.wl (B)).
   Gap conventions: lambda* < 0 (A1, A3): o_k at Im ell_p = pi(2k+1), gap n between o_{n-1} and o_n -> a crossing between the lifts k, k+1 is in the
   gap k+1;  lambda* > 0 (A2, A4): o_k at 2 pi k, gap n between o_n and o_{n+1} -> a crossing between k, k+1 is in the gap k.
   Sections: G0 inputs and corner data, N_j from the ref table; G1 all samples in [6, 20]; G2 the skeleton at t = 10, 15, 20 with the C-level
   structure, the partners, the starts; G3 the exact limit t -> oo.  Writes data/b2-geom.m (the skeleton) and data/b2-skeleton.txt.
   One PASS/FAIL line per check; controls must be detected; exit 0 iff all passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nP = 0; nF = 0; nC = 0; nCd = 0; fails = {};
check[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++; AppendTo[fails, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
control[l_, det_] := Module[{ok = TrueQ[det]}, nC++; If[ok, nCd++; nP++, nF++; AppendTo[fails, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sec[s_] := (Print[""]; Print["=== ", s, tm[]]);
sci[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True,
    Module[{e = Floor[Log10[v]]}, ToString[NumberForm[v/10.^e, {3, 1}]] <> "e" <> ToString[e]]]];
fx[x_] := ToString[NumberForm[N[x], {7, 4}]];
ts[x_] := ToString[x, InputForm];
P = Global`pkgVProj;
B2 = (Global`pkgVSP <> "/lr8/b2");
LR8 = DirectoryName[B2];
Print["b2-geom.wls  ", DateString[], "  ", $Version];
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
fDEF = P <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
fA1 = LR8 <> "/a1/e8-corners.m";

sec["G0  inputs and corner data"];
check["G0a DEF e8-defdata.m has sha256 cf25a987... (the pinned file of the certified run)",
  sha[fDEF] === "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"];
check["G0b A1 e8-corners.m has sha256 05571af1...", sha[fA1] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
dd = Global`pkgGet[fDEF]; a1 = Global`pkgGet[fA1];
labs = dd["labels"]; ref = dd["ref"]; strs = dd["strings"];
check["G0c tracker order {1, 2, 2', 3, 3', 4, 4', 5, 6} in DEF = A1's trackerOrder; nine strings with jo = 1..9 and their labels",
  labs === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && labs === a1["conventions"]["trackerOrder"] &&
   (#["jo"] & /@ strs) === Range[9] && (#["label"] & /@ strs) === labs];
cn = Table[a1["cornerOfLabel"][labs[[j]]], {j, 9}];
cr = Table[a1["corners"][cn[[j]]], {j, 9}];
typ = #["model"] & /@ cr; lev = #["level"] & /@ cr; phs = #["phaseOverPi"] & /@ cr; Nj = #["Nb"] & /@ cr;
lsc = #["logLambdaStarCanonical"] & /@ cr;      (* the symbol r appears for C+- *)
imLS = Table[If[typ[[j]] === "C", 0, Im[lsc[[j]]]], {j, 9}];
reLS = Table[If[typ[[j]] === "C", 0, Re[lsc[[j]]]], {j, 9}];
Do[Print["  j=", j, " label ", StringPadRight[labs[[j]], 3], cn[[j]] // StringPadRight[#, 6] &, " ", typ[[j]], " level ", lev[[j]], " phase/pi ", ts[phs[[j]]],
   " log lambda*_can ", ts[lsc[[j]]], " N ", Nj[[j]]], {j, 9}];
check["G0d corners in tracker order (C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-), types (C, A4, A2, A3, A1, A2, A1, A1, C), levels (199, 210, 204, 206, 202, 203, 200, 201, 199)",
  cn === {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"} && typ === {"C", "A4", "A2", "A3", "A1", "A2", "A1", "A1", "C"} &&
   lev === {199, 210, 204, 206, 202, 203, 200, 201, 199}];
rowAt[t_] := SelectFirst[ref, #[[1]] >= t - 10^-9 &];
offs[row_] := Table[(Im[row[[2, j]]] - Pi phs[[j]] - imLS[[j]])/(2 Pi), {j, 9}];
Module[{dv = {}, ok = True},
  Do[Module[{v = offs[rowAt[tt]]}, AppendTo[dv, Max[Abs[v - Nj]]]; If[Round[v] =!= Nj, ok = False]], {tt, {10, 15, 20}}];
  Print["  max |N_j(t) - N_j| at t = 10, 15, 20: ", sci /@ dv];
  check["G0e the lift offsets (Im ell_j - pi phase_j - Im log lambda*_can)/(2 pi) of the ref table round to A1's N = (0,8,7,7,7,8,7,7,7) at t = 10, 15, 20 (deviation < 1e-2)",
   ok && Max[dv] < 10^-2]];
control["a wrong offset (N of p7 = 7) is rejected by the same test", Round[offs[rowAt[20]]] =!= ReplacePart[Nj, 2 -> 7]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
(* the analysis of one string at one sample.  vertices: v_1 = start (jo, nStart), v_2.. = bends; far end last.                         *)
gapIdx[j_, nB_] := If[MemberQ[{"A2", "A4"}, typ[[j]]], nB + Nj[[j]], nB + Nj[[j]] + 1];
pos[L_, {j_, n_}] := L[[j]] + 2 Pi I n;
anaStr[L_, s_, sidesAlt_: None, k0Alt_: None] := Module[{ids, sd, k0, far, P, nv, turns, edges, verts, st, hp},
   ids = Prepend[s["canon"][[All, 1]], {s["jo"], s["nStart"]}];
   sd = If[sidesAlt === None, s["canon"][[All, 2]], sidesAlt];
   k0 = If[k0Alt === None, s["k0"], k0Alt];
   far = Log[50] + Max[Re[L]] + I Pi k0;
   P = Append[pos[L, #] & /@ ids, far]; nv = Length[ids];
   hp = Table[i < nv && ids[[i - 1]] === ids[[i + 1]], {i, 2, nv}];
   turns = Table[If[hp[[i - 1]], Pi, Arg[(P[[i + 1]] - P[[i]])/(P[[i]] - P[[i - 1]])]], {i, 2, nv}];
   edges = Table[Module[{A = P[[e]], B = P[[e + 1]], lo, hi, cs = {}, cc = {}},
      lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
      Do[If[lo < Re[L[[j]]] < hi,
         Module[{y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]), f, nB},
          f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f];
          If[typ[[j]] === "C", AppendTo[cc, {j, nB}],
           AppendTo[cs, <|"j" -> j, "nB" -> nB, "gap" -> gapIdx[j, nB], "mrg" -> 2 Pi Min[f - nB, nB + 1 - f]|>]]]], {j, 9}];
      cs = SortBy[cs, Sign[Re[B] - Re[A]] lev[[#["j"]]] &];
      <|"dir" -> Sign[Re[B] - Re[A]], "cross" -> cs, "Ccross" -> cc|>], {e, nv}];
   verts = Table[Module[{j = ids[[i, 1]], dIn = edges[[i - 1]]["dir"], dOut = edges[[i]]["dir"]},
      <|"id" -> ids[[i]], "j" -> j, "corner" -> cn[[j]], "k" -> ids[[i, 2]] + Nj[[j]], "side" -> sd[[i - 1]], "dIn" -> dIn, "dOut" -> dOut,
        "type" -> Which[typ[[j]] === "C", "Cturn", dIn =!= dOut, "Uturn", True, "pass"], "hairpin" -> hp[[i - 1]]|>], {i, 2, nv}];
   st = Module[{th = Arg[P[[2]] - P[[1]]], j = ids[[1, 1]]},
      <|"id" -> ids[[1]], "j" -> j, "corner" -> cn[[j]], "k" -> ids[[1, 2]] + Nj[[j]], "theta" -> th, "dir" -> If[Abs[th] < Pi/2, "out", "in"],
        "rot" -> Which[Abs[th] < Pi/2, If[th < 0, "clockwise", "counterclockwise"], th < 0, "clockwise", True, "counterclockwise"]|>];
   <|"ids" -> ids, "sides" -> sd, "P" -> P, "turns" -> turns, "hp" -> hp,
     "minTS" -> If[nv >= 2, Min[turns sd], Infinity], "edges" -> edges, "verts" -> verts, "start" -> st|>];
fp[a_] := {a["ids"], a["sides"], {#["dir"], {#["j"], #["nB"]} & /@ #["cross"], #["Ccross"]} & /@ a["edges"],
   {#["type"], #["k"], #["side"]} & /@ a["verts"], a["start"]["dir"]};
obsAll = Flatten[Table[{j, n}, {j, 9}, {n, -16, 16}], 1];
partner[{j_, n_}] := Which[j == 1, {9, n + Nj[[1]] - Nj[[9]]}, j == 9, {1, n + Nj[[9]] - Nj[[1]]}, True, None];
sideTab[L_, a_] := Module[{ids = a["ids"], P = a["P"], out = <||>, X = N[pos[L, #] & /@ obsAll]},
   Do[Module[{A = N[P[[e]]], B = N[P[[e + 1]]], dv, u, d, ends},
      dv = B - A; u = Re[(X - A) Conjugate[dv]]/Abs[dv]^2; d = Im[(X - A) Conjugate[dv]]/Abs[dv];
      ends = {ids[[e]], If[e + 1 <= Length[ids], ids[[e + 1]], "far"]};
      Do[If[0 < u[[m]] < 1 && ! MemberQ[ends, obsAll[[m]]], out[{e, obsAll[[m]]}] = {Sign[d[[m]]], Abs[d[[m]]]}], {m, Length[obsAll]}]],
    {e, Length[P] - 1}];
   out];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
sec["G1  all ref samples in [6, 20]: tautness, far-end label, no side changes, constant fingerprint, clearance"];
smp = Select[ref, 6 - 10^-9 <= #[[1]] <= 20 + 10^-9 &];
Print["  ", Length[smp], " samples, t from ", N[smp[[1, 1]]], " to ", N[smp[[-1, 1]]]];
check["G1o there are 281 samples in [6, 20]", Length[smp] == 281];
mTS = Table[Infinity, 9]; farOK = True; farMargin = Infinity; flips = {}; fps = Table[{}, 9]; mClr = Table[Infinity, 9]; mClrAt = Table[None, 9];
pClr = Table[Infinity, 9]; prevS = Table[<||>, 9];
Do[Module[{t = row[[1]], L = N[row[[2]]]},
   If[Ordering[Re[L], -1] =!= {2}, farOK = False]; farMargin = Min[farMargin, Re[L[[2]]] - Max[Delete[Re[L], 2]]];
   Do[Module[{a = anaStr[L, strs[[b]]], st},
      mTS[[b]] = Min[mTS[[b]], a["minTS"]]; AppendTo[fps[[b]], fp[a]];
      st = sideTab[L, a];
      KeyValueMap[Function[{key, val}, Module[{e = key[[1]], o = key[[2]], isP},
          isP = MemberQ[{partner[a["ids"][[e]]], If[e + 1 <= Length[a["ids"]], partner[a["ids"][[e + 1]]], None]}, o];
          If[isP, pClr[[b]] = Min[pClr[[b]], val[[2]]], If[val[[2]] < mClr[[b]], mClr[[b]] = val[[2]]; mClrAt[[b]] = {N[t], key}]];
          If[KeyExistsQ[prevS[[b]], key] && prevS[[b]][key][[1]] =!= val[[1]], AppendTo[flips, {labs[[b]], N[t], key}]]]], st];
      prevS[[b]] = st], {b, 9}]], {row, smp}];
Do[Print["  string ", StringPadRight[labs[[b]], 3], ": min turn x side ", fx[mTS[[b]]], "; min clearance ", sci[mClr[[b]]], " at ", mClrAt[[b]],
   "; min partner distance inside an edge ", sci[pClr[[b]]], "; fingerprints ", Length[Union[fps[[b]]]]], {b, 9}];
Print["  far-end margin min over samples (Re ell_p7 - max of the others): ", fx[farMargin]];
check["G1a every canonical bend list is taut (turn x side > 0; a hairpin counts pi) at all 281 samples", AllTrue[mTS, # > 0 &]];
check["G1b the far-end label is p7 (j = 2, level 210) at every sample, ahead of the next by more than 1 in Re ell", farOK && farMargin > 1];
check["G1c no obstacle changes side relative to an edge between consecutive samples (projection strictly inside the edge)", flips === {}];
If[flips =!= {}, Print["  flips: ", Take[flips, UpTo[20]]]];
check["G1d the fingerprint (bends, sides, crossings j:nBelow per edge, C-level crossings, vertex types and lifts, start direction) is the same at all samples",
  AllTrue[fps, Length[Union[#]] == 1 &]];
check["G1e the non-partner clearance stays above 1e-3 at all samples", Min[mClr] > 10^-3];
control["the string with the FIRST BEND's side flipped is not taut at t = 6, 10, 20 (all nine labels)",
  AllTrue[Flatten[Table[{tt, b}, {tt, {6, 10, 20}}, {b, 9}], 1],
   Module[{s = strs[[#[[2]]]], sd}, sd = s["canon"][[All, 2]]; sd[[1]] = -sd[[1]]; anaStr[N[rowAt[#[[1]]][[2]]], s, sd]["minTS"] < 0] &]];
Module[{prev = <||>, fl = {}, fpc = {}},
  Do[Module[{t = row[[1]], L = N[row[[2]]], a, st},
     If[t >= 13, L[[3]] += 2 Pi I];       (* the obstacles of p1 (level 204) jump by one lift at t = 13 *)
     a = anaStr[L, strs[[4]]]; AppendTo[fpc, fp[a]]; st = sideTab[L, a];
     KeyValueMap[Function[{key, val}, If[KeyExistsQ[prev, key] && prev[key][[1]] =!= val[[1]], AppendTo[fl, {N[t], key}]]], st]; prev = st],
   {row, Select[ref, 12 <= #[[1]] <= 14 &]}];
  control["the flip detector reports flips and the fingerprint changes when the obstacles of p1 jump by one lift at t = 13 (string 3)",
   fl =!= {} && Length[Union[fpc]] > 1]];
control["a mislabelled lift (ell of p8, label 3', shifted by 2 pi i) changes the fingerprint of some string at t = 20",
  Module[{L = N[rowAt[20][[2]]]}, L[[5]] += 2 Pi I; AnyTrue[Range[9], fp[anaStr[L, strs[[#]]]] =!= Last[fps[[#]]] &]]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
sec["G2  the event skeleton at t = 10, 15, 20"];
res = Association[Table[{tt, b} -> anaStr[N[rowAt[tt][[2]]], strs[[b]]], {tt, {10, 15, 20}}, {b, 9}]];
Do[Module[{a = res[{20, b}], st = res[{20, b}]["start"]},
   Print[""]; Print["  --- string ", labs[[b]], " (t = 20): start ", st["id"], " ", st["corner"], " k = ", st["k"], " ", st["dir"], " theta ", fx[st["theta"]],
    " (", st["rot"], ")"];
   Do[Module[{e = a["edges"][[i]]},
      Print["     edge ", i, If[e["dir"] > 0, " up: ", " dn: "], StringRiffle[Table[cn[[c["j"]]] <> ":" <> ToString[c["gap"]] <> " (" <> ToString[c["j"]] <> ":" <>
           ToString[c["nB"]] <> ", mrg " <> fx[c["mrg"]] <> ")", {c, e["cross"]}], " "], If[e["Ccross"] =!= {}, "  [C level: " <> ts[e["Ccross"]] <> "]", ""]];
      If[i <= Length[a["verts"]], With[{v = a["verts"][[i]]},
        Print["     vertex ", ts[v["id"]], If[v["side"] > 0, "+", "-"], " ", v["corner"], " k=", v["k"], " ", v["type"], If[v["hairpin"], " (hairpin)", ""],
         "  turn x side ", fx[a["turns"][[i]] v["side"]]]]]], {i, Length[a["edges"]]}]], {b, 9}];
fp3 = Table[fp[res[{tt, b}]], {tt, {10, 15, 20}}, {b, 9}];
check["G2a the skeleton is identical at t = 10, 15, 20 (all nine strings)", fp3[[1]] === fp3[[2]] === fp3[[3]]];
allCr = Flatten[Table[res[{20, b}]["edges"][[All, "cross"]], {b, 9}], 2];
Print["  crossings: ", Length[allCr], "; smallest crossing margins at t = 10, 15, 20: ",
  Table[fx[Min[Flatten[Table[res[{tt, b}]["edges"][[All, "cross"]], {b, 9}], 2][[All, "mrg"]]]], {tt, {10, 15, 20}}]];
cLev = Select[Flatten[Table[{labs[[b]], i, res[{20, b}]["edges"][[i]]["Ccross"]}, {b, 9}, {i, Length[res[{20, b}]["edges"]]}], 1], #[[3]] =!= {} &];
Print["  edges crossing the C level (label, edge, {j, nBelow}): ", cLev];
check["G2b no edge crosses the C level except the first edge of string 6 (start at C-), which passes the level of C+ (inside the start)",
  cLev[[All, {1, 2}]] === {{"6", 1}} && cLev[[1, 3, All, 1]] === {1}];
check["G2c every vertex on the C level is a lift (1, n) of u_1 (label 1, C+), with both legs to the right (dIn = -1, dOut = +1)",
  AllTrue[Flatten[Table[res[{20, b}]["verts"], {b, 9}]], If[typ[[#["j"]]] === "C", #["j"] == 1 && #["dIn"] == -1 && #["dOut"] == 1, True] &]];
Print["  C-turns (label: {vertex, side, hairpin}): ", Table[labs[[b]] -> ({#["id"], #["side"], #["hairpin"]} & /@ Select[res[{20, b}]["verts"], #["type"] === "Cturn" &]), {b, 9}]];
sec["G2d  the C-pair partners at the C-turns and at the starts at C"];
plat = {}; platOK = True;
Do[Module[{a = res[{tt, b}], L = N[rowAt[tt][[2]]]},
   Do[Module[{ii = Position[a["ids"], v["id"]][[1, 1]], V, Pp, A, B, uIn, uOut, ang},
      ii = Flatten[Position[a["verts"], v]][[1]] + 1;
      V = a["P"][[ii]]; Pp = pos[L, partner[v["id"]]]; A = a["P"][[ii - 1]]; B = a["P"][[ii + 1]];
      uIn = Re[(Pp - A) Conjugate[V - A]]/Abs[V - A]^2; uOut = Re[(Pp - V) Conjugate[B - V]]/Abs[B - V]^2; ang = Arg[Pp - V]/Pi;
      AppendTo[plat, {tt, labs[[b]], v["id"], v["side"], partner[v["id"]], N[Abs[Pp - V]], N[ang], N[uIn], N[uOut]}];
      If[! (uIn > 1 && uOut < 0 && Abs[ang + 19/20] < 1/50), platOK = False]], {v, Select[a["verts"], #["type"] === "Cturn" &]}]], {tt, {10, 15, 20}}, {b, 9}];
Print["  {t, label, vertex, side, partner, distance, arg/pi, u_in, u_out} at t = 20:"]; Do[Print["    ", p], {p, Select[plat, #[[1]] == 20 &]}];
check["G2d1 at every C-turn the partner (C-, same local lift) lies at the direction -19 pi/20 (+-0.02 pi) behind the vertex on both legs (u_in > 1, u_out < 0)",
  platOK && plat =!= {}];
startC = Flatten[Table[Module[{a = res[{tt, b}], L = N[rowAt[tt][[2]]], S, B1, Pp, uu, sd, ang},
     S = a["P"][[1]]; B1 = a["P"][[2]]; Pp = pos[L, partner[a["ids"][[1]]]];
     uu = Re[(Pp - S) Conjugate[B1 - S]]/Abs[B1 - S]^2; sd = Sign[Im[(Pp - S) Conjugate[B1 - S]]]; ang = Arg[Pp - S]/Pi;
     {tt, labs[[b]], a["ids"][[1]], partner[a["ids"][[1]]], N[Abs[Pp - S]], N[ang], N[a["start"]["theta"]/Pi], N[uu], sd}], {tt, {10, 15, 20}}, {b, {1, 9}}], 1];
Print["  starts at C {t, label, start, partner, distance, arg/pi of partner, arg/pi of first edge, u, side of partner w.r.t. first edge}:"];
Do[Print["    ", s], {s, startC}];
startTh = Table[{labs[[b]], res[{tt, b}]["start"]["dir"], N[res[{tt, b}]["start"]["theta"]], res[{tt, b}]["start"]["rot"], res[{tt, b}]["start"]["k"]}, {tt, {10, 15, 20}}, {b, 9}];
Print["  starts {label, dir, theta, rotation, k} at t = 10, 15, 20: "]; Do[Print["    ", x], {x, startTh}];
check["G2e every first edge makes an angle of more than pi/4 with the vertical (|Re Delta| > |Im Delta| for the first edge Delta) at t = 10, 15, 20",
  AllTrue[Flatten[startTh, 1], Abs[Abs[#[[3]]] - Pi/2] > Pi/4 &]];
check["G2f outward starts exactly 1, 2', 3', 4, 4', 5, 6; inward starts exactly 2 (p7) and 3 (E6&E7), both turning CLOCKWISE from the outward ray (theta in (-pi, -pi/2))",
  AllTrue[Flatten[startTh, 1], If[MemberQ[{"2", "3"}, #[[1]]], #[[2]] === "in" && -Pi < #[[3]] < -Pi/2, #[[2]] === "out"] &]];
check["G2g at the start (9,1) of string 6 (C-, k = 8) the partner (1,8) lies at +pi/20 (+-0.02 pi), to the LEFT of the falling first edge (theta in (-pi/2, 0)): not in the sector between the first edge and the outward ray; at the start (1,0) of string 1 (C+) the partner (9,-7) lies at -19 pi/20 behind the start (u < 0) and the first edge rises",
  AllTrue[startC, If[#[[2]] === "6", Abs[#[[6]] - 1/20] < 1/50 && -1/2 < #[[7]] < 0 && #[[9]] == 1, Abs[#[[6]] + 19/20] < 1/50 && #[[8]] < 0 && #[[7]] > 0] &]];
check["G2h at every vertex: dIn and dOut are nonzero; the first vertex after an outward start lies on a higher level (first edge up), after an inward start on a lower level",
  AllTrue[Flatten[Table[res[{tt, b}], {tt, {10, 15, 20}}, {b, 9}]],
   AllTrue[#["edges"], #["dir"] =!= 0 &] && If[#["start"]["dir"] === "out", #["edges"][[1]]["dir"] == 1, #["edges"][[1]]["dir"] == -1] &]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
sec["G3  the limit t -> oo from the asymptotic positions ell_j ~ L_j t + log|lambda*_j| + i (pi phase_j + Im log lambda*_j + 2 pi N_j)"];
Clear[tt];
imInf[{j_, n_}, sh_] := Pi phs[[j]] + imLS[[j]] + 2 Pi (Nj[[j]] + n) + sh[[j]];
reInf[j_] := lev[[j]] tt + reLS[[j]];
limCross[b_, sh_: ConstantArray[0, 9]] := Module[{s = strs[[b]], ids, Pts, out = {}},
   ids = Prepend[s["canon"][[All, 1]], {s["jo"], s["nStart"]}];
   Pts = Append[Table[{reInf[id[[1]]], imInf[id, sh]}, {id, ids}], {reInf[2] + Log[50], Pi s["k0"]}];
   Do[Module[{A = Pts[[e]], B = Pts[[e + 1]], cs = {}},
      Do[Module[{rA = A[[1]] /. tt -> 1000, rB = B[[1]] /. tt -> 1000, rj = reInf[j] /. tt -> 1000},
         If[typ[[j]] =!= "C" && Min[rA, rB] < rj < Max[rA, rB],
          Module[{y, f, fI, nI, ty, kap},
           y = A[[2]] + (B[[2]] - A[[2]]) (reInf[j] - A[[1]])/(B[[1]] - A[[1]]);
           f = (y - (Pi phs[[j]] + imLS[[j]] + 2 Pi Nj[[j]] + sh[[j]]))/(2 Pi);
           fI = Limit[f, tt -> Infinity]; nI = Floor[fI];
           If[fI != nI, ty = "regular"; kap = None,
            kap = Limit[tt (f - fI), tt -> Infinity]; ty = If[kap == 0, "degenerate beyond 1/t", "1/t"]; If[kap < 0, nI = nI - 1]];
           AppendTo[cs, <|"j" -> j, "n" -> nI, "type" -> ty, "fInf" -> fI, "kap" -> kap|>]]]], {j, 9}];
      cs = SortBy[cs, If[(B[[1]] /. tt -> 1000) > (A[[1]] /. tt -> 1000), lev[[#["j"]]], -lev[[#["j"]]]] &];
      AppendTo[out, cs]], {e, Length[Pts] - 1}];
   out];
pred = Table[limCross[b], {b, 9}];
pc[p_] := Map[{#["j"], #["n"]} &, p, {2}];
oc[a_] := ({#["j"], #["nB"]} & /@ #["cross"]) & /@ a["edges"];
nReg = Count[Flatten[pred, 2], _?(#["type"] === "regular" &)]; nDeg = Length[Flatten[pred, 2]] - nReg;
Print["  limit crossings: ", Length[Flatten[pred, 2]], " (regular ", nReg, ", degenerate ", nDeg, ")"];
Print["  smallest distance of a limiting crossing height from a lift (units of 2 pi): ",
  fx[Min[(Min[Mod[#, 1], 1 - Mod[#, 1]] &[#["fInf"]]) & /@ Flatten[pred, 2]]]];
limMin = Min[(Min[Mod[#, 1], 1 - Mod[#, 1]] &[#["fInf"]]) & /@ Flatten[pred, 2]];
check["G3o the smallest distance of a limiting crossing height from a lift is positive (units of 2 pi; exact)", limMin > 0];
check["G3a every limiting crossing is REGULAR (the limiting height is not on a lift): no degenerate crossing", nDeg == 0];
check["G3b at t = 10, 15, 20 every crossing has exactly the predicted lift interval (all nine strings)",
  AllTrue[Flatten[Table[{tq, b}, {tq, {10, 15, 20}}, {b, 9}], 1], pc[pred[[#[[2]]]]] === oc[res[#]] &]];
limT = Flatten[Table[Module[{s = strs[[b]], ids, Pts, out = {}},
     ids = Prepend[s["canon"][[All, 1]], {s["jo"], s["nStart"]}];
     Pts = Append[Table[{reInf[id[[1]]], imInf[id, ConstantArray[0, 9]]}, {id, ids}], {reInf[2] + Log[50], Pi s["k0"]}];
     Do[If[! (i < Length[ids] && ids[[i - 1]] === ids[[i + 1]]),
        Module[{A = Pts[[i - 1]], B = Pts[[i]], C = Pts[[i + 1]], x, ld},
         x = Expand[(C[[2]] - B[[2]]) (B[[1]] - A[[1]]) - (C[[1]] - B[[1]]) (B[[2]] - A[[2]])];
         ld = If[Coefficient[x, tt] =!= 0, Coefficient[x, tt], x /. tt -> 0];
         AppendTo[out, {labs[[b]], ids[[i]], s["canon"][[i - 1, 2]], Sign[N[ld]], N[ld/Pi]}]]], {i, 2, Length[ids]}]; out], {b, 9}], 1];
Print["  limiting turns {label, bend, side, sign, leading coefficient/pi}: "]; Print["    ", limT];
check["G3c every non-hairpin bend is taut in the limit (the leading coefficient of the turn has the sign of the side)", AllTrue[limT, #[[3]] == #[[4]] &]];
control["with the limiting height of p1 (label 2') lowered by pi the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[Range[9], pc[limCross[#, ReplacePart[ConstantArray[0, 9], 3 -> -Pi]]] =!= oc[res[{20, #}]] &]];
control["with the limiting height of E6&E7 (label 3) raised by pi the predicted lift intervals differ for some string",
  AnyTrue[Range[9], pc[limCross[#, ReplacePart[ConstantArray[0, 9], 4 -> Pi]]] =!= oc[res[{20, #}]] &]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
sec["OUTPUT"];
skel = Association[Table[labs[[b]] -> Module[{a = res[{20, b}]},
     <|"start" -> KeyDrop[a["start"], {"theta"}], "edges" -> ({#["dir"], ({#["j"], cn[[#["j"]]], #["gap"], #["nB"]} & /@ #["cross"]), #["Ccross"]} & /@ a["edges"]),
       "verts" -> (KeyTake[#, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] & /@ a["verts"]), "ids" -> a["ids"], "sides" -> a["sides"]|>], {b, 9}]];
nV = Length[Flatten[Values[skel][[All, "verts"]]]];
cnt = Counts[Flatten[Values[skel][[All, "verts"]]][[All, "type"]]];
nX = Total[Length /@ Flatten[Table[skel[l]["edges"][[All, 2]], {l, labs}], 1]];
Print["  totals: 9 starts, ", nX, " crossings, ", nV, " vertices ", cnt];
Global`pkgPut[<|"note" -> "agent b2 of lr8, b2-geom.wls (15 Oct 2026): the large-t event skeleton of the nine canonical strings of E8 (NUMERICAL, from the run-1 track's continued logs in the ref table of e8-defdata.m cf25a987; the same fingerprint at all 281 samples in [6, 20]; G3: the exact t -> oo limit, every crossing regular). Obstacle j:n = ell_j + 2 pi i n, j = tracker index (labels 1, 2, 2', 3, 3', 4, 4', 5, 6 = corners C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-); local lift k = n + N_j, N = (0,8,7,7,7,8,7,7,7) (a1, NUM); side +1 = obstacle to the LEFT of the directed string; edge dir +1 = up (Re ell increasing); edges: {dir, crossings {j, corner, gap, nBelow}, C-level crossings {j, nBelow}}; gap conventions: A1/A3 gap n between o_{n-1} and o_n; A2/A4 gap n between o_n and o_{n+1}. To be certified in stage C (C3).",
   "labels" -> labs, "corners" -> cn, "types" -> typ, "levels" -> lev, "N" -> Nj, "skeleton" -> skel, "plateau" -> plat, "startC" -> startC,
   "startTheta" -> startTh, "minTurnSide" -> AssociationThread[labs -> mTS], "minClear" -> AssociationThread[labs -> mClr],
   "limitCrossings" -> pred, "limitTurns" -> limT, "totals" -> <|"starts" -> 9, "crossings" -> nX, "vertices" -> nV, "types" -> cnt|>|>, B2 <> "/data/b2-geom.m"];
Print["  wrote data/b2-geom.m"];
(* the skeleton text (Appendix A of the report) *)
Module[{lines = {}, gl},
  gl[c_] := c[[2]] <> ":" <> ToString[c[[3]]];
  Do[Module[{s = skel[l], parts = {}},
     AppendTo[parts, "start " <> ts[s["start"]["id"]] <> " " <> s["start"]["corner"] <> " k=" <> ToString[s["start"]["k"]] <> " " <> s["start"]["dir"]];
     Do[AppendTo[parts, If[s["edges"][[i, 1]] > 0, "up", "dn"] <> If[s["edges"][[i, 2]] === {}, "", " [" <> StringRiffle[gl /@ s["edges"][[i, 2]], " "] <> "]"] <>
         If[s["edges"][[i, 3]] === {}, "", " [C level " <> ts[s["edges"][[i, 3]]] <> "]"]];
      If[i <= Length[s["verts"]], With[{v = s["verts"][[i]]}, AppendTo[parts, ts[v["id"]] <> If[v["side"] > 0, "+", "-"] <> " " <> v["corner"] <> " k=" <>
           ToString[v["k"]] <> " " <> v["type"] <> If[v["hairpin"], "(hairpin)", ""]]], AppendTo[parts, "far"]], {i, Length[s["edges"]]}];
     AppendTo[lines, l <> ": " <> StringRiffle[parts, " | "]]], {l, labs}];
  Global`pkgExport[B2 <> "/data/b2-skeleton.txt", StringRiffle[lines, "\n"] <> "\n", "Text"]];
Print["  wrote data/b2-skeleton.txt"];
sec["SUMMARY"];
Print["SUMMARY  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCd, " of ", nC, " detected", tm[]];
If[fails =!= {}, Print["  failed: ", fails]];
If[nF == 0 && nCd == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
