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
(* p1-exact-a.wls -- E8 Lemma P1 (lr8/p1): the E8-specific inputs of the chain lem:E6shift -> lem:E6sheet -> lem:E6exact -> lem:E6Irays(c)
   for Part B's nine rays on C_30.  EXACT checks.  Conventions: Lambda = -lambda (curveE8-op.m uses the notebook shift u_3 -> u_3 + lambda);
   P(mu, Lambda; y0) = sum_e (-Lambda)^e Pe[[e+1]]; e8-prep.m gives d_{u_i} P, d_{u_i} d_{u_j} P, d^3 P at y0 for i, j in {1,2,4,..,8} as
   polynomials in (mu, Lam), with d/du_3 = -d/dLambda (by construction, eq:E8P).  w = e^{2 pi i/120}, arithmetic in Q(zeta_120) mod Phi_120.
   S1  the curve at the orbifold point: degrees 9 and 240; eq:E8A9 (A_9 = -mu^106 V); the factorisation eq:E8P0 in sheet form; palindromy;
       the mu^0 and mu^240 coefficients of P are 1 and those of every first, second and third u-derivative are 0 (consistent with
       r_0 = r_240 = T_0 = 1 for all u in eq:E8red; used in the identity-theorem step); the two data files agree on d_{u_i} P (control: +Lambda).
   S2  walls and path: m_beta in [1, 119]; <beta, d> >= 1 for d = (2,1,1,2,1,1,1,3); Im <beta, X(t)> at distance >= 2 pi/120 from 2 pi Z;
       ages f1 + f2 = 1 in all eight twisted sectors.
   S3  the marked node: ht(omega_3) = 135 is the unique maximum of the heights of the fundamental weights; u_3's dominant weights other than
       omega_3 (multiplicity 1) and all dominant weights of u_j (j != 3) have height < 135 (so u_3 = Yhat_3 + a polynomial in the Yhat_j, j != 3,
       and no u_j, j != 3, involves Yhat_3: d/du_3 = d/dYhat_3).
   S5  the normalisation constant: the class algebra of 2I (integers, unit part 120 eta); the nine central characters solve it; M^T eta M = -C;
       the x-eikonal system at xi (c^0 = -120 C, c^k_ij = sum_beta <a_i,b><a_j,b> b_k Theta(q^beta)) is solved by the nine M^T w^(alpha)
       (control Theta -> -Theta); the insertions iota_c = -(d_tau_c P)/(d_Lambda P) at the sixteen clean points of C_30 recomputed from e8-prep.m
       and L_W (= e8lg-ins.m's Laurent polynomials there); iota_[-1] = 1, so c = +-2; c = -2 gives no central character; c = 2 gives w^(2) or
       w^(2') in all eight sectors, as listed in lem:E8OP(a); controls c = -2, 1, 4; the tacnode w^10 (C_6 meets C_30) gives no central character.
   S6  the calculus of lem:E6exact with EIGHT directions, curve-independent (generic branch theta(t_1..t_8, Lambda)); controls 1/4 -> 1/2,
       4 l l -> 2 l l, h = 1/z.
   Reads (read only): P/scripts/data/e8/{e8-group-data.m, curveE8-op.m, e8-prep.m, e8lg-ins.m}, P/work/eki/data/e8lg-rays.m, P/scripts/data/e8/e8-orbits.m.
   PASS/FAIL per check, controls must be detected, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = Global`pkgVProj;
ME = First[$ScriptCommandLine]; BASE = DirectoryName[DirectoryName[ME]];
Print["p1-exact-a.wls   ", DateString[]];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
files = {PJ <> "/scripts/data/e8/e8-group-data.m" -> "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550",
   PJ <> "/scripts/data/e8/curveE8-op.m" -> "e2a7413da3863472a890e6ae7506c9294edd2da6f81347989f6943fd57f94f93",
   PJ <> "/scripts/data/e8/e8-prep.m" -> "9cad2e38d74930de6fb8f613c01bdd96abeac48d9570ea429d3a04ec4bb76429",
   PJ <> "/scripts/data/e8/e8lg-ins.m" -> "6ca0ff86a14d46743efb125bb191b7b6478d14fd4fb00a03cb2c147f7db061a1",
   PJ <> "/work/eki/data/e8lg-rays.m" -> "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8",
   PJ <> "/scripts/data/e8/e8-orbits.m" -> "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"};
section["S0  input hashes"];
Do[chk["sha256 of " <> FileNameTake[f[[1]]] <> " = " <> StringTake[f[[2]], 8] <> "...", sha[f[[1]]] === f[[2]]], {f, files}];
gd = Global`pkgGet[files[[1, 1]]]; cv = Global`pkgGet[files[[2, 1]]]; prep = Global`pkgGet[files[[3, 1]]]; insF = Global`pkgGet[files[[4, 1]]]; rays = Global`pkgGet[files[[5, 1]]];
{chiW, clSize, nG, clNames, irrNames, Cart, marks, posRoots, mBetaG, Mm, Minv, etaJK, wchW, LW, PhiW, agesG} =
  {"chi", "clSize", "nG", "classNames", "irrNames", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv", "etaJK", "wch", "LW", "cyclotomic", "ages"} /. gd;
redW[e_List] := redW /@ e;
redW[e_] := PolynomialRemainder[Expand[e], PhiW, w];
invW[p_] := Module[{gg = PolynomialExtendedGCD[redW[p], PhiW, w]}, If[FreeQ[gg[[1]], w] && gg[[1]] =!= 0, redW[gg[[2, 1]]/gg[[1]]], $Failed]];
zeroW[e_] := redW[e] === 0;

(* ============================== S1 ============================== *)
section["S1  the curve at the orbifold point (curveE8-op.m, e8-prep.m)"];
Pe = "Pe" /. cv; Ad = "Ad" /. cv; dPe = "dPe" /. cv; dPeVars = "dPeVars" /. cv;
PL = Expand[Sum[(-Lam)^e Pe[[e + 1]], {e, 0, 9}]];
chk["P(mu, Lambda; y0) has degree 9 in Lambda and 240 in mu, and the variables of the data are mu (curve) and mu, Lam (Taylor data)",
  Exponent[PL, Lam] == 9 && Exponent[PL, mu] == 240 && Union[Variables[("D1" /. prep)[[All, 2]]]] === {Lam, mu}];
V5 = (1 + mu)^2 (1 + mu + mu^2)^3 (1 + mu + mu^2 + mu^3 + mu^4)^5;
chk["eq:E8A9 with the sign of the record: the Lambda^9 coefficient is A_9 = -mu^106 (1+mu)^2 (1+mu+mu^2)^3 (1+...+mu^4)^5 (= -Ad)",
  Expand[Coefficient[PL, Lam, 9] + mu^106 V5] === 0 && Expand[Ad - mu^106 V5] === 0];
LJ[j_, s_] := s (mu^j + mu^-j);
sheetProd[j15_, s15_] := (Lam - LJ[30, 1]) (Lam - LJ[5, -1]) (Lam - LJ[6, 1]) (Lam - LJ[10, 1])^2 (Lam - LJ[j15, s15])^2 (Lam^2 - (mu^15 + 2 + mu^-15));
sheetDiff[j15_, s15_] := Expand[Numerator[Together[PL + mu^106 V5 sheetProd[j15, s15]]]];
chk["(E1) P(mu, Lambda; y0) = A_9 (L - L_30)(L - L_5)(L - L_6)(L - L_10)^2 (L - L_15)^2 (L^2 - mu^15 - 2 - mu^-15), L_j = s_j (mu^j + mu^-j), s = (1,-1,1,1,-1)",
  sheetDiff[15, -1] === 0];
ctrl["with (L - L_12)^2 in place of (L - L_15)^2 the factorisation fails",
  sheetDiff[12, -1] =!= 0];
chk["palindromy at y0: mu^240 P(1/mu, Lambda) = P(mu, Lambda)", Expand[mu^240 (PL /. mu -> 1/mu) - PL] === 0];
chk["the mu^0 and mu^240 coefficients of P(mu, Lambda; y0) are 1, independent of Lambda (P monic of degree 240 in mu, constant term 1)",
  Coefficient[PL, mu, 0] === 1 && Coefficient[PL, mu, 240] === 1];
D1 = Association[Rule @@@ ("D1" /. prep)]; H2 = "H2" /. prep; C3 = "C3" /. prep;
allDer = Join[Values[D1], H2[[All, 3]], C3[[All, 4]]];
chk["the mu^0 and mu^240 coefficients of all 7 first, 28 second and 84 third u-derivatives of P at y0 vanish (r_0 = r_240 = 1 for all u, to third order)",
  Length[allDer] == 119 && AllTrue[allDer, Coefficient[#, mu, 0] === 0 && Coefficient[#, mu, 240] === 0 &]];
ctrl["(non-vacuity) the mu^120 coefficient of d_{u_1} P is nonzero and depends on Lambda", ! FreeQ[Coefficient[D1[1], mu, 120], Lam]];
chk["the two data files agree: d_{u_i} P (e8-prep.m) = sum_e (-Lambda)^e d_{u_i} Pe (curveE8-op.m) for the seven i != 3",
  dPeVars === Keys[D1] && And @@ Table[Expand[D1[dPeVars[[ii]]] - Sum[(-Lam)^e dPe[[ii, e + 1]], {e, 0, 9}]] === 0, {ii, 7}]];
ctrl["with lambda = +Lambda the first derivatives of the two files disagree", Expand[D1[1] - Sum[(Lam)^e dPe[[1, e + 1]], {e, 0, 9}]] =!= 0];

(* ============================== S2 ============================== *)
section["S2  walls at the orbifold point and along the path"];
mB = posRoots . marks;
dd = {2, 1, 1, 2, 1, 1, 1, 3};
chk["120 positive roots; m_beta = <beta, marks> agrees with the group data and 1 <= m_beta <= 119 (Q_beta(xi) = w^m_beta != 1)",
  Length[posRoots] == 120 && mB === mBetaG && Min[mB] >= 1 && Max[mB] <= 119];
ctrl["the same test applied to m_beta + 1 detects the value 120 (a wall) at the highest root", Max[mB + 1] == 120];
chk["|G| = 120 = 1 + sum n_k^2 (n = marks)", 1 + marks . marks == 120 && nG == 120];
chk["<beta, d> = beta . (2,1,1,2,1,1,1,3) >= 1 for every positive root (|Q_beta(X(t))| = e^{-t <beta, d>} < 1 for t > 0)", Min[posRoots . dd] >= 1];
ctrl["for d' = (2,1,1,2,1,1,1,-3) some positive root has <beta, d'> <= 0", Min[posRoots . {2, 1, 1, 2, 1, 1, 1, -3}] <= 0];
chk["Im <beta, X(t)> = -2 pi m_beta/120 is constant along the path and at distance >= 2 pi/120 from 2 pi Z (a uniform wall-free tube)",
  Min[Table[Min[Mod[mm, 120], 120 - Mod[mm, 120]], {mm, mB}]] >= 1];
chk["every twisted sector of 2I has age f1 + f2 = 1 (the QDE at lambda = nu is the QDE at lambda = 1 with z -> z/nu, rmk:E6Ihomog)",
  Length[agesG] == 9 && AllTrue[Total /@ agesG[[2 ;; 9]], # == 1 &]];

(* ============================== S3 ============================== *)
section["S3  the marked node: heights of the fundamental weights"];
Cinv = Inverse[Cart]; ht = Total /@ Cinv;
Print["  ht(omega_j), j = 1..8 (u-order, node 3 trivalent): ", ht];
chk["node 3 is trivalent (Cart row 3 has three -1's: nodes 2, 4, 8) and ht(omega_3) = 135 is the unique maximum",
  Count[Cart[[3]], -1] == 3 && ht[[3]] == 135 && Max[Delete[ht, 3]] < 135];
ctrl["node 4 (next highest) is not of maximal height", ht[[4]] < Max[ht]];
orbF = Global`pkgGet[files[[6, 1]]];
dom = "dominant" /. orbF;
chk["u_3's highest weight omega_3 has multiplicity 1 and its other dominant weights have height < 135; all dominant weights of u_j (j != 3) have height < 135",
  dom[[3, 1, 1]] === Cinv[[3]] && dom[[3, 1, 2]] == 1 && AllTrue[Rest[dom[[3]]], Total[#[[1]]] < 135 &] &&
   AllTrue[Flatten[Table[Total[e[[1]]], {j, Delete[Range[8], 3]}, {e, dom[[j]]}]], # < 135 &]];

(* ============================== S5 ============================== *)
section["S5  the normalisation constant c of the shift lemma for E8"];
chk["all nine classes of 2I are self-inverse", ("invClass" /. gd) === Range[9]];
chiR = redW[chiW];
aa = Table[redW[clSize[[g]] clSize[[h]]/nG Sum[chiR[[al, g]] chiR[[al, h]] chiR[[al, m]]/chiR[[al, 1]], {al, 9}]], {g, 9}, {h, 9}, {m, 9}];
chk["the class-sum structure constants a^m_{gh} are integers with unit component a^1_{gh} = |C_g| delta_{gh} = 120 eta_{gh}",
  AllTrue[Flatten[aa], IntegerQ] && And @@ Flatten[Table[aa[[g, h, 1]] == If[g == h, clSize[[g]], 0] && aa[[g, h, 1]] == nG etaJK[[g, h]], {g, 9}, {h, 9}]]];
wT = redW[wchW[[All, 2 ;; 9]]];
eikRes[uu_] := Flatten[Table[redW[uu[[g - 1]] uu[[h - 1]] - aa[[g, h, 1]] - Sum[aa[[g, h, m]] uu[[m - 1]], {m, 2, 9}]], {g, 2, 9}, {h, 2, 9}]];
chk["the nine central characters solve the degree-zero eikonal system of the class algebra (lem:E8S)", AllTrue[Flatten[eikRes /@ wT], # === 0 &]];
thetaQ = Association[Table[m -> redW[(1 + w^m) invW[1 - w^m]], {m, Union[mB]}]];
chk["Theta(q^beta) = (1 + w^m)/(1 - w^m) is well defined in Q(zeta_120) for every m_beta", AllTrue[Values[thetaQ], # =!= $Failed &]];
dyn = Table[Cart . b, {b, posRoots}];
cX[sgn_] := Table[redW[Sum[dyn[[r, i]] dyn[[r, j]] posRoots[[r, kk]] sgn thetaQ[mB[[r]]], {r, 120}]], {i, 8}, {j, 8}, {kk, 8}];
cXp = cX[1]; cXm = cX[-1];
c0X = -120 Cart;
eikX[cc_, L_] := Flatten[Table[redW[L[[i]] L[[j]] - c0X[[i, j]] - Sum[cc[[i, j, kk]] L[[kk]], {kk, 8}]], {i, 8}, {j, 8}]];
MtW = Table[redW[Transpose[Mm] . wT[[al]]], {al, 9}];
chk["M^T eta M = -C on the twisted sectors (lem:mckaydict for 2I), exactly in Q(zeta_120)",
  AllTrue[Flatten[redW[Transpose[Mm] . etaJK[[2 ;; 9, 2 ;; 9]] . Mm + Cart]], # === 0 &]];
chk["the nine vectors M^T w^(alpha) solve the x-eikonal system at xi with c^0 = -120 C and c^k_ij(xi) = sum_beta <a_i,b><a_j,b> b_k Theta(q^beta)",
  AllTrue[Flatten[eikX[cXp, #] & /@ MtW], # === 0 &]];
ctrl["with Theta -> -Theta no M^T w^(alpha) solves the x-eikonal system", AllTrue[MtW, ! AllTrue[eikX[cXm, #], # === 0 &] &]];
ctrl["with |G| = 120 replaced by 60 in c^0 (c^0 = -60 C) no M^T w^(alpha) solves it",
  AllTrue[MtW, Function[L, ! AllTrue[Flatten[Table[redW[L[[i]] L[[j]] + 60 Cart[[i, j]] - Sum[cXp[[i, j, kk]] L[[kk]], {kk, 8}]], {i, 8}, {j, 8}]], # === 0 &]]]];
(* insertions at the clean points from e8-prep.m and L_W *)
evalAt[pol_, j_] := Module[{cl = CoefficientList[pol, mu]}, redW[Sum[cl[[n + 1]] w^Mod[j n, 120], {n, 0, Length[cl] - 1}]]];
PLL = D[PL, Lam];
cleanA = {2, 22, 38, 58, 62, 82, 98, 118}; cleanB = {14, 26, 34, 46, 74, 86, 94, 106};
iotaAt[j_, L0_] := Module[{fl = evalAt[PLL /. Lam -> L0, j], dP, ifl},
   ifl = invW[fl]; If[ifl === $Failed, Return[$Failed, Module]];
   dP = Table[Sum[If[i == 3, -fl, evalAt[D1[i] /. Lam -> L0, j]] LW[[i, c]], {i, 8}], {c, 8}];
   redW[-dP ifl]];
ins30 = SelectFirst[("insertions" /. insF), #[[1]] === "C30" &][[6]];
iotaLaurent[j_] := redW[Table[Module[{e = Expand[ins30[[c]]]}, Sum[Coefficient[e, mu, n] w^Mod[j n, 120], {n, -30, 30}]], {c, 8}]];
res16 = Table[Module[{onC = evalAt[PL /. Lam -> -2, j], io = iotaAt[j, -2]},
    <|"j" -> j, "on" -> (onC === 0), "io" -> io, "lau" -> If[io === $Failed, False, io === iotaLaurent[j]]|>], {j, Join[cleanA, cleanB]}];
chk["at the sixteen clean points mu_0 = w^j: P(mu_0, -2; y0) = 0 and d_Lambda P != 0 (a simple root on C_30), so iota(mu_0) is defined",
  AllTrue[res16, #["on"] && #["io"] =!= $Failed &]];
chk["iota(mu_0) from e8-prep.m and L_W equals e8lg-ins.m's Laurent insertions on C_30 at all sixteen clean points (all eight sectors)", AllTrue[res16, #["lau"] &]];
chk["iota_[-1](mu_0) = 1 at all sixteen clean points", AllTrue[res16, #["io"][[1]] === 1 &]];
chk["every central character has [-1]-entry +1 or -1, so the read-off (c/Lambda_0) iota_[-1] = -c/2 forces c = 2 or c = -2", Sort[Union[wT[[All, 1]]]] === {-1, 1}];
readOff[c_, io_] := redW[c io/(-2)];
isCentral[v_] := MemberQ[wT, v];
chk["c = -2 is excluded: the read-off -(2/Lambda_0) iota = iota is no central character at any of the sixteen clean points",
  NoneTrue[res16, isCentral[readOff[-2, #["io"]]] &]];
chk["with c = 2 the read-off (2/Lambda_0) iota(mu_0) is w^(2) for j in {2,22,38,58,62,82,98,118} and w^(2') for j in {14,26,34,46,74,86,94,106}, in all eight sectors",
  AllTrue[res16[[1 ;; 8]], readOff[2, #["io"]] === wT[[2]] &] && AllTrue[res16[[9 ;; 16]], readOff[2, #["io"]] === wT[[3]] &]];
Module[{j17 = 34, j49 = 98},
  chk["Part B's clean rays: ray 17 (mu_* = e^{i pi 17/30} = w^34) reads w^(2'), ray 49 (w^98) reads w^(2); both are chosen rays and clean in e8lg-rays.m",
   readOff[2, res16[[Position[res16[[All, "j"]], j17][[1, 1]]]]["io"]] === wT[[3]] && readOff[2, res16[[Position[res16[[All, "j"]], j49][[1, 1]]]]["io"]] === wT[[2]] &&
    SubsetQ[("chosen" /. rays), {17, 49}] && SubsetQ[("clean" /. rays), {17, 49}]]];
ctrl["c = 1 and c = 4 give no central character at mu_0 = w^98 (ray 49)", ! isCentral[readOff[1, res16[[7]]["io"]]] && ! isCentral[readOff[4, res16[[7]]["io"]]]];
Module[{sv, eqs, ws = wT[[2]]},
  eqs = {Expand[(s ws[[1]])^2 - aa[[2, 2, 1]] - Sum[aa[[2, 2, m]] s ws[[m - 1]], {m, 2, 9}]],
     redW[Expand[(s ws[[1]]) (s ws[[3]]) - aa[[2, 4, 1]] - Sum[aa[[2, 4, m]] s ws[[m - 1]], {m, 2, 9}]]]};
  sv = Solve[Thread[eqs == 0], s];
  Print["  on the line u = s w^(2): the ([-1],[-1]) and ([-1],[3]) equations ", eqs, "; solutions ", sv];
  chk["on the line u = s w^(2) the ([-1],[-1]) and ([-1],[3]) equations have the single common solution s = 1", sv === {{s -> 1}}]];
Module[{io10 = iotaLaurent[10], ok},
  ok = Table[isCentral[readOff[cc, io10]], {cc, {2, -2, 1, 4}}];
  Print["  at the tacnode w^10 (C_6 meets C_30, Lambda = -2) the C_30 insertion is ", io10];
  ctrl["at the tacnode mu = w^10 the read-off (c/2) iota of C_30 is no central character for c in {2, -2, 1, 4} (a clean point is needed)", ! Or @@ ok];
  chk["(non-vacuity of that control) d_Lambda P vanishes at (w^10, -2): the formula -d_tau P/d_Lambda P is undefined there", iotaAt[10, -2] === $Failed]];

(* ============================== S6 ============================== *)
section["S6  the calculus of lem:E6exact with eight directions (curve-independent, generic branch)"];
Clear[th, C0s, Cms];
NV = 8; tv = Array[t, NV];
thf = th @@ Append[tv, L];
vv[g_] := D[thf, tv[[g]]];
varpi = D[thf, L];
fixmu[g_][f_] := D[f, tv[[g]]] - (vv[g]/varpi) D[f, L];
Dmu[f_] := D[f, L]/varpi;
lg[g_] := -vv[g]/(L varpi);
dlog = 1/(L varpi);
C0s[g_, k_] := C0s[Min[g, k], Max[g, k]] /; g > k;
Cms[m_, g_, k_] := Cms[m, Min[g, k], Max[g, k]] /; g > k;
Rg[g_, k_, a4_] := a4 lg[g] lg[k] - C0s[g, k] - 2 Sum[Cms[m, g, k] lg[m], {m, NV}];
Psi[g_, k_, a4_] := Rg[g, k, a4]/(2 dlog);
Eg[g_, k_, q4_] := D[thf, tv[[g]], tv[[k]]] - q4 L C0s[g, k] D[L D[thf, L], L] + (L/2) Sum[Cms[m, g, k] D[thf, tv[[m]], L], {m, NV}];
zeroQ[e_] := Expand[Numerator[Together[e]]] === 0;
red6[g_, k_, a4_, q4_] := Dmu[Psi[g, k, a4]] - 2 fixmu[g][lg[k]] - (2/(L varpi)) Eg[g, k, q4];
pairs8 = Flatten[Table[{i, j}, {i, NV}, {j, i, NV}], 1];
chk["D Psi_gk - 2 d_g d_k log Lambda = (2/(Lambda varpi)) E_gk(theta) for all 36 pairs (g, k), identically in the jets of a generic theta(t_1..t_8, Lambda)",
  AllTrue[pairs8, zeroQ[red6[#[[1]], #[[2]], 4, 1/4]] &]];
Print["  ", tm[]];
ctrl["with 1/4 replaced by 1/2 in E_gk the identity fails", ! AllTrue[pairs8[[{1, 2, 10}]], zeroQ[red6[#[[1]], #[[2]], 4, 1/2]] &]];
ctrl["with 4 l_g l_k replaced by 2 l_g l_k in R_gk the identity fails", ! AllTrue[pairs8[[{1, 2, 10}]], zeroQ[red6[#[[1]], #[[2]], 2, 1/4]] &]];
exactForm[g_, k_, zz_, hh_] := Module[{lamh = L^hh, op, rhs},
   op = zz fixmu[g][fixmu[k][lamh]] - C0s[g, k] lamh/zz - Sum[Cms[m, g, k] fixmu[m][lamh], {m, NV}];
   rhs = Dmu[lamh Psi[g, k, 4]];
   (op - rhs)/lamh - (2 fixmu[g][lg[k]] - Dmu[Psi[g, k, 4]])];
chk["with h = 2/z: [z d_g d_k - C^0/z - sum_m C^m d_m] Lambda^h - D(Lambda^h Psi_gk) = Lambda^h (2 d_g d_k log Lambda - D Psi_gk) for all 36 pairs",
  AllTrue[pairs8, zeroQ[PowerExpand[exactForm[#[[1]], #[[2]], zz, 2/zz]]] &]];
ctrl["with h = 1/z in place of 2/z the reduction fails", ! AllTrue[pairs8[[{1, 2, 10}]], zeroQ[PowerExpand[exactForm[#[[1]], #[[2]], zz, 1/zz]]] &]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
