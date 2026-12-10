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
(* e8-jz-a.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-a.wls to E8.
   Prerequisite P3: the E8 large-radius J-function J^Z in the localised basis (P_1..P_7, 1_C, omega_C) of H(Z), the columns of A^{-1}_pred.
   Exact arithmetic throughout.
   S0   the C^x-fixed locus of Z from the Dynkin diagram by the hand rules (W1) w1 + w2 = 2 nu at an isolated fixed point,
        (W2) opposite tangent weights at the two fixed points of an invariant P^1; lambda_F, i_F^* phi_k; compared with
        work/eki/data/e8lg-fix.m; localisation identities (volume 1/120, int E_i E_j = -C_ij).  The same code reproduces E6 (proven
        theorem's data, work/e6i/data/e6lg-fix.m) and E7 (work/eki/data/e7lg-fix.m).
   S0b  regression of the generic Part K code on E6 (as in E7's p3).
   S1   the E8 equivariant quantum product (Bryan-Gholampour, eq:cres / eq:E8cres, |G| = 120) in flat coordinates: 120 positive roots,
        associativity at random exact points, the E8 dictionary M^T eta M = -C over Q(zeta_120), the Q = 0 eikonal system SOLVED exactly
        (its distinct solutions = the Dynkin labels of the eight lambda_F), the Jordan identity of C, the block form of K_j(0) in W0.
   S2   the leading terms J_e (z kappa_p, z kappa_C, -x_3 kappa_C) solve the Q = 0 QDE exactly; levels, phases along X(t) = xi + t d
        (d = (2,1,1,2,1,1,1,3), <alpha_k, xi> = -2 pi i marks_k/120) and their agreement with the stage-0 corner skeleton
        (work/route2e8/s0/lr/data/e8-corners-skeleton.m); e8lg-frame.m rebuilt from eq:E6IGammaZ, eq:E6IchZ with the E8 data; the column
        structure of A^{-1}_pred in e8lg-k2.m (point columns L(q) G_p/z, 1_C column (2 W H_{-1-h} + pi R)/z, omega_C column W).
   S3   the resonance set P_J (pairs of fixed components); the Gamma-factor poles of every A^{-1}_pred point column in Re h < 0 lie in P_J
        and are the resonance points of the column with its lower neighbour.
   Writes data/e8-jz-a.m.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
myDir = DirectoryName[First[$ScriptCommandLine]];
outDir = FileNameJoin[{Global`pkgParentDirectory[myDir], "data"}];
PROJ = Global`pkgVProj;
Print["e8-jz-a.wls   ", DateString[], "   folder ", myDir];

gd = Global`pkgGet[PROJ <> "/scripts/data/e8/e8-group-data.m"];
{Cart, marks, posRootsGD, mBetaGD} = {"Cart", "marks", "posRoots", "mBeta"} /. gd;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-fix.m"];
fr = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-frame.m"];
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-k2.m"];
skel = Global`pkgGet[PROJ <> "/work/route2e8/s0/lr/data/e8-corners-skeleton.m"];
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; np = 7; nc = 9;
Cinv = Inverse[Cart];
pr[u_, v_] := u . Cart . v;
simple = IdentityMatrix[rk];
chk["d = (2,1,1,2,1,1,1,3) is the recommended direction of the stage-0 skeleton (the user's choice D1)", skel["dRecommended"] === dd];

(* ============================== S0  the fixed locus by the hand rules ============================== *)
section["S0  the fixed locus of Z from the Dynkin diagram (hand rules W1, W2), lambda_F, localisation"];
fixedLocus[Cm_] := Module[{n = Length[Cm], adj, cN, arms, pts, Ci, resAt, lamPts, lamCv, nbr},
   adj[i_] := Select[Range[Length[Cm]], # != i && Cm[[i, #]] == -1 &];
   cN = First[Select[Range[n], Length[adj[#]] == 3 &]];
   arms = Table[Module[{path = {a}, prev = cN, cur = a, nxt},
       While[(nxt = DeleteCases[adj[cur], prev]) =!= {}, prev = cur; cur = First[nxt]; AppendTo[path, cur]]; path], {a, adj[cN]}];
   pts = Join @@ Table[Module[{L = Length[a]},
       Join[Table[{"E" <> ToString[a[[j]]] <> "&E" <> ToString[a[[j + 1]]], {a[[j]], a[[j + 1]]}, {-2 j, 2 (j + 1)}}, {j, L - 1}],
        {{"p" <> ToString[a[[L]]], {a[[L]], 0}, {-2 L, 2 L + 2}}}]], {a, arms}];
   Ci = Inverse[Cm];
   resAt = Table[Table[Which[p[[2, 1]] == i, p[[3, 2]], p[[2, 2]] == i, p[[3, 1]], True, 0], {i, n}], {p, pts}];
   lamPts = Table[Sum[resAt[[k, i]] Ci[[i]], {i, n}], {k, Length[pts]}];
   lamCv = 2 Ci[[cN]];
   nbr = adj[cN];
   <|"cN" -> cN, "arms" -> arms, "pts" -> pts, "resAt" -> resAt, "lamP" -> lamPts, "lamC" -> lamCv, "nbr" -> nbr|>];
FL = fixedLocus[Cart];
Print["  trivalent node ", FL["cN"], "; arms ", FL["arms"], "; isolated points ", Table[p[[1]] -> p[[3]], {p, FL["pts"]}]];
chk["the hand rules give the seven isolated points with the names, curves and tangent weights of e8lg-fix.m (in its order)", FL["pts"] === ("pts" /. fx)];
chk["the arms {2,1}, {4,5,6,7}, {8} and the node 3 agree with e8lg-fix.m", FL["arms"] === ("arms" /. fx) && FL["cN"] === ("cN" /. fx) && FL["cN"] === 3];
chk["(W1) the two tangent weights sum to 2 at every isolated point", AllTrue[FL["pts"], Total[#[[3]]] == 2 &]];
chk["lambda_p re-derived from the normal weights = lamP of e8lg-fix.m (root coordinates)", FL["lamP"] === ("lamP" /. fx)];
chk["lambda_C = 2 omega_3 = lamC of e8lg-fix.m", FL["lamC"] === ("lamC" /. fx) && FL["lamC"] === 2 Cinv[[3]]];
chk["phiAt, phiC of e8lg-fix.m are i_p^* phi_k = -nu (lambda_p)_k and i_C^* phi_k = -nu (lambda_C)_k 1_C + delta_{k3} omega_C",
  ("phiAt" /. fx) === -nu FL["lamP"] && ("phiC" /. fx) === Table[{-nu FL["lamC"][[k]], KroneckerDelta[k, 3]}, {k, rk}]];
chk["Cinv of e8lg-fix.m = Inverse[Cart] (det Cart = 1)", ("Cinv" /. fx) === Cinv && Det[Cart] == 1];
w1w2 = Times @@@ FL["pts"][[All, 3]];
vol = Total[1/w1w2] + 1/2;
chk["localisation: int_Z 1 = sum_p 1/(w1 w2) + 1/2 = 1/120 = 1/|2I| (nu = 1)", vol === 1/120];
resC = Table[Which[i == FL["cN"], {2, -2}, MemberQ[FL["nbr"], i], {0, 1}, True, {0, 0}], {i, rk}];
chk["psiC of e8lg-fix.m (restriction of [E_i] to C: (2 nu, -2) for i = 3, (0, 1) for i = 2, 4, 8) agrees with the hand rule", ("psiC" /. fx /. nu -> 1) === resC];
chk["psiAt of e8lg-fix.m = the restrictions of [E_i] to the isolated points (normal weights)", ("psiAt" /. fx /. nu -> 1) === FL["resAt"]];
intEE[i_, j_] := Sum[FL["resAt"][[p, i]] FL["resAt"][[p, j]]/w1w2[[p]], {p, Length[w1w2]}] +
   (resC[[i, 1]] resC[[j, 1]] + resC[[i, 1]] resC[[j, 2]] + resC[[j, 1]] resC[[i, 2]])/2;
chk["localisation: int_Z [E_i][E_j] = -C_ij for all i, j (the intersection form)", Table[intEE[i, j], {i, rk}, {j, rk}] === -Cart];
ctrl["with the arm weights +-(2j+1) instead of +-2j the volume is not 1/120",
  Module[{w2 = Table[(p[[3, 1]] - Sign[p[[3, 1]]]) (p[[3, 2]] + 1), {p, FL["pts"]}]}, Total[1/w2] + 1/2 =!= 1/120]];
ctrl["with the normal weights of p1 exchanged (along/normal) lambda_p1 differs from lamP", Module[{p = FL["pts"][[2]], l},
   l = p[[3, 1]] Cinv[[p[[2, 1]]]]; l =!= ("lamP" /. fx)[[2]]]];
gd6 = Global`pkgGet[PROJ <> "/scripts/data/e6/e6-group-data.m"]; Cart6 = "Cart" /. gd6;
fx6run = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-fix.m"];
FL6 = fixedLocus[Cart6];
chk["E6: the same derivation reproduces lamP, lamC of work/e6i/data/e6lg-fix.m (the data of the proven E6 theorem, lem:E6Ifixed)",
  FL6["lamP"] === ("lamP" /. fx6run) && FL6["lamC"] === ("lamC" /. fx6run)];
gd7 = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"]; Cart7 = "Cart" /. gd7;
fx7 = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-fix.m"];
FL7 = fixedLocus[Cart7];
chk["E7: the same derivation reproduces pts, lamP, lamC of work/eki/data/e7lg-fix.m (E7 Iritani stage-3 data)",
  FL7["pts"] === ("pts" /. fx7) && FL7["lamP"] === ("lamP" /. fx7) && FL7["lamC"] === ("lamC" /. fx7)];

(* ============================== S0b  regression of the generic Part K code on E6 ============================== *)
section["S0b  the generic Part K code (eki, T = 6) against the E6 run (e6i): fixed data, framings, predicted A^{-1}"];
fx6gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-fix.m"];
fr6run = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-frame.m"]; fr6gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-frame.m"];
k26gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-k2.m"]; ap6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-apred2.m"];
zeroQ[e_] := TrueQ[Simplify[e] === 0];
chk["E6: lamP, lamC, etaZ of the generic run equal those of the E6 run", ("lamP" /. fx6gen) === ("lamP" /. fx6run) &&
   ("lamC" /. fx6gen) === ("lamC" /. fx6run) && Simplify[("etaZ" /. fx6gen) - ("etaZ" /. fx6run)] === ConstantArray[0, {7, 7}]];
chk["E6: GammaZ and chZ of the generic run equal those of the E6 run, entry by entry (symbolic in nu, z)",
  AllTrue[Flatten[("GammaZ" /. fr6gen) - ("GammaZ" /. fr6run)], zeroQ] && AllTrue[Flatten[("chZ" /. fr6gen) - ("chZ" /. fr6run)], zeroQ]];
chk["E6: the generic K2 closed form (LP, LW, LR) equals the E6 run's prediction in labelling A",
  Expand[("LP" /. k26gen) - ("A" /. ("LP" /. ap6))] === ConstantArray[0, Dimensions["LP" /. k26gen]] &&
   Expand[("LW" /. k26gen) - ("A" /. ("LW" /. ap6))] === ConstantArray[0, 7] && Expand[("LR" /. k26gen) - ("A" /. ("LR" /. ap6))] === ConstantArray[0, 7]];
ctrl["E6: the generic K2 closed form differs from the labelling-B prediction (so the comparison above is not vacuous)",
  Expand[("LP" /. k26gen) - ("B" /. ("LP" /. ap6))] =!= ConstantArray[0, Dimensions["LP" /. k26gen]]];
chk["E8: every conjugacy class of 2I is self-inverse (invClass = identity), so labellings A and B coincide", ("invClass" /. gd) === Range[9]];

(* ============================== S1  the Bryan-Gholampour product of type E8 ============================== *)
section["S1  the E8 quantum product (BG, eq:cres with |G| = 120) in flat coordinates; dictionary; Q = 0 eikonal; Jordan block of C"];
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
allRoots = FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple];
posR = SortBy[Select[allRoots, Min[#] >= 0 &], {Total[#] &, Identity}];
chk["the reflection closure of the simple roots has 240 roots, 120 positive, all of norm 2, highest root = marks (2,4,6,5,4,3,2,3)",
  Length[allRoots] == 240 && Length[posR] == 120 && AllTrue[allRoots, pr[#, #] == 2 &] && Last[SortBy[posR, Total]] === marks];
Print["  (diagnostic) Length[posRootsGD] = ", Length[posRootsGD], ", Length[mBetaGD] = ", Length[mBetaGD], ", Head = ", Head[mBetaGD], ", first entries ", Take[mBetaGD, UpTo[6]],
  ", posRootsGD . marks first entries ", Take[posRootsGD . marks, UpTo[6]]];
chk["the positive roots equal posRoots of the group data (as sets)", Sort[posR] === Sort[posRootsGD]];
(* run 2 asserted min m_beta = 1 (as for E7); E8 has no node of mark 1, so the minimum is 2 (alpha_1, alpha_7); eq:E8cres states 1 <= m_beta <= 119 *)
chk["m_beta = beta . marks lies in [2, 119] (inside the range 1 <= m_beta <= 119 of eq:E8cres; 2 for alpha_1, alpha_7, 119 for the highest root), so Q^beta != 1 on the path", Min[posR . marks] == 2 && Max[posR . marks] == 119];
chk["mBeta of the group data equals beta . marks over posRoots of the group data (in its order)", (posRootsGD . marks) === mBetaGD];
chk["the path direction d is regular: <beta, d> >= 1 for all 120 positive roots, max <theta, d> = 42", Min[posR . dd] >= 1 && Max[posR . dd] == 42];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
c0 = -nG Cart;
CmatTh[a_, th_, c0m_] := Module[{m = ConstantArray[0, {rk + 1, rk + 1}]},
   Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
   Do[m[[b + 1, 1]] = c0m[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, posR[[g]]] posR[[g, c]] th[[g]], {g, 120}], {c, rk}], {b, rk}]; m];
ThetaAt[Qv_] := Table[With[{x = Times @@ (Qv^g)}, (1 + x)/(1 - x)], {g, posR}];
SeedRandom[20261015];
qPts = Table[Table[RandomInteger[{1, 9}]/RandomInteger[{11, 29}] + I RandomInteger[{-5, 5}]/RandomInteger[{11, 29}], {rk}], {3}];
comm[Qv_, c0m_, thf_] := Module[{th = thf[Qv], ms}, ms = Table[CmatTh[a, th, c0m], {a, rk}];
   Count[Flatten[Table[ms[[a]] . ms[[b]] - ms[[b]] . ms[[a]], {a, rk}, {b, a + 1, rk}]], x_ /; x =!= 0]];
assoc = Table[comm[Qv, c0, ThetaAt], {Qv, qPts}];
Print["  nonzero commutator entries at the three random points: ", assoc, tm[]];
chk["associativity: [C_a(Q), C_b(Q)] = 0 exactly for all a < b at three random exact complex points Q (|Q_k| < 1)", assoc === {0, 0, 0}];
ctrl["with the sign of c^0 reversed the matrices do not commute", comm[qPts[[1]], -c0, ThetaAt] > 0];
ctrl["with Theta(Q) replaced by its first-order truncation 1 + 2Q the matrices do not commute (the check sees the instanton part)",
  comm[qPts[[1]], c0, Function[Qv, Table[1 + 2 Times @@ (Qv^g), {g, posR}]]] > 0];
ctrl["with |G| = 48 instead of 120 in c^0 the matrices do not commute", comm[qPts[[1]], -48 Cart, ThetaAt] > 0];
{Mmat, etaJK, cyc} = {"Mmat", "etaJK", "cyclotomic"} /. gd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
etaTw = etaJK[[2 ;;, 2 ;;]];
chk["the dictionary data have the expected shapes (Mmat 8 x 8, etaJK 9 x 9 with eta_00 = 1/120, cyclotomic of degree 32 = phi(120))",
  Dimensions[Mmat] == {8, 8} && Dimensions[etaJK] == {9, 9} && etaJK[[1, 1]] == 1/120 && Exponent[cyc, w] == 32];
MtEtaM = Map[redW, Transpose[Mmat] . etaTw . Mmat, {2}];
chk["E8 dictionary: M^T eta M = -C exactly over Q(zeta_120) (eta = the Chen-Ruan pairing on the eight twisted sectors), so c^0 = -120 C becomes C^0 = 120 eta (eq:E8cres)",
  MtEtaM === -Cart];
ctrl["with the pairing of the last sector doubled, M^T eta M differs from -C", Map[redW, Transpose[Mmat] . ReplacePart[etaTw, {8, 8} -> 2 etaTw[[8, 8]] + If[etaTw[[8, 8]] === 0, 1, 0]] . Mmat, {2}] =!= -Cart];
th0 = ConstantArray[1, 120]; Cm0 = Table[CmatTh[a, th0, c0], {a, rk}];
cc0T = Table[Sum[Kab[a, b, g] g[[c]], {g, posR}], {a, rk}, {b, rk}, {c, rk}];
cc0[a_, b_, c_] := cc0T[[a, b, c]];
dv = Array[dvar, rk];
eik = Flatten[Table[dv[[a]] dv[[b]] == c0[[a, b]] + Sum[cc0[a, b, c] dv[[c]], {c, rk}], {a, rk}, {b, a, rk}]];
solEik = TimeConstrained[Solve[eik, dv], 300, $Failed];
DynF = Join[Cart . # & /@ FL["lamP"], {Cart . FL["lamC"]}];
Print["  Q = 0 eikonal system (36 quadratic equations in 8 unknowns) solved", tm[]];
If[solEik === $Failed, chk["the Q = 0 eikonal system was solved within 300 s", False],
 Module[{sv = Sort[dv /. solEik]},
  Print["  its solutions (Dynkin labels, with the multiplicities reported by Solve): ", sv];
  chk["the Q = 0 eikonal system has exactly 8 DISTINCT solutions, the Dynkin labels C.lambda_F of the seven points and of C (the weights of the fixed locus re-derived from the BG product alone)",
   Union[sv] === Sort[DynF] && Length[Union[sv]] == 8];
  (* run 1 asserted "Solve reports C twice" (as for E7); for E8 Solve reports the solution of C three times (logs/e8-jz-a-1.log), so the
     multiplicity convention of Solve is not the scheme length.  The length is decided below exactly, from the regular representation. *)
  Print["  Solve's multiplicities: C ", Count[sv, DynF[[8]]], " times, the points ", Table[Count[sv, DynF[[F]]], {F, 7}], " (information only)"]]];
(* the quotient C[D]/(eikonal) is spanned by 1, D_1..D_8 (each quadratic monomial is linear by the equations); the commuting Q = 0
   multiplication matrices give a 9-dimensional module, so the algebra has dimension 9 = dim H(Z) and its local lengths are the
   multiplicities of the joint eigenvalues of the K_j(0) = sum_a (C^-1)_ja C_a(0) *)
commQ0 = Count[Flatten[Table[Cm0[[a]] . Cm0[[b]] - Cm0[[b]] . Cm0[[a]], {a, rk}, {b, a + 1, rk}]], x_ /; x =!= 0];
chk["at Q = 0 the multiplication matrices C_a(0) commute exactly (so the Q = 0 algebra acts on H(Z), dimension 9)", commQ0 === 0];
rGen = 31^Range[0, 7];   (* run 2 used (3,1,4,1,5,9,2,6), not generic: E2&E1 and E4&E5 had the same eigenvalue; base 31 > 2 max|lambda_F - lambda_F'| separates all eight *)
Kgen = Sum[rGen[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
cpG = Factor[CharacteristicPolynomial[Kgen, xx]];
mults = Table[Module[{ev = Total[rGen (Cinv . DynF[[F]])]}, {Exponent[cpG /. xx -> xx + ev, xx, Min] , ev}], {F, 8}];
rkC = MatrixRank[Kgen - Total[rGen (Cinv . DynF[[8]])] IdentityMatrix[nc]];
Print["  generic K = sum_j r_j K_j(0), r = ", rGen, ": eigenvalues <lambda_F, r> with algebraic multiplicities ", mults, "; rank(K - ev_C) = ", rkC];
chk["the Q = 0 algebra has length 9 = 7 x 1 + 2: for a generic K = sum r_j K_j(0) the eigenvalue of each point is simple, that of C has algebraic multiplicity 2 and geometric multiplicity 1 (rank 8: a Jordan block; C non-reduced)",
  mults[[All, 1]] === {1, 1, 1, 1, 1, 1, 1, 2} && DuplicateFreeQ[mults[[All, 2]]] && rkC == 8 && Exponent[cpG, xx] == 9];
DC = Cart . FL["lamC"];
jord[Dv_] := AllTrue[Flatten[Table[Sum[cc0[a, b, c] Cart[[3, c]], {c, rk}] - (Cart[[3, a]] Dv[[b]] + Cart[[3, b]] Dv[[a]]), {a, rk}, {b, a, rk}]], # == 0 &];
chk["the Jordan identity of C: sum_c c^c_ab(0) C_3c = C_3a D_C,b + C_3b D_C,a for all a <= b (so -x_3 kappa_C solves the Q = 0 system)", jord[DC]];
ctrl["the Jordan identity fails with the Dynkin labels of p1 in place of those of C", ! jord[DynF[[2]]]];
W0 = Transpose[Join[Table[Prepend[DynF[[F]], 1], {F, np}], {Prepend[DC, 1], Prepend[-Cart[[3]], 0]}]];
chk["the leading basis W0 (columns (1, D_F) for the seven points and 1_C, (0, -C_3.) for omega') is invertible", Det[W0] != 0];
Kj0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
lamAll = Join[FL["lamP"], {FL["lamC"], FL["lamC"]}];
blockOK = Table[Inverse[W0] . Kj0[[j]] . W0 === DiagonalMatrix[lamAll[[All, j]]] - KroneckerDelta[j, 3] ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1], {j, rk}];
chk["block form: W0^-1 K_j(0) W0 = diag((lambda_F)_j) + N_j with N_j = -delta_{j3} E_{1C,omega'} for j = 1..8 (K_j = sum_a (C^-1)_ja C_a)", AllTrue[blockOK, TrueQ]];
ctrl["the block form fails if omega' is taken as (0, +C_3.)", Module[{W1 = W0}, W1[[All, 9]] = Prepend[Cart[[3]], 0];
   ! AllTrue[Table[Inverse[W1] . Kj0[[j]] . W1 === DiagonalMatrix[lamAll[[All, j]]] - KroneckerDelta[j, 3] ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1], {j, rk}], TrueQ]]];
Print["  det W0 = ", Det[W0]];

(* ============================== S2  leading terms, levels, framings, A^{-1}_pred columns ============================== *)
section["S2  the leading terms J_e, levels and phases along X(t), framings and the columns of A^{-1}_pred"];
yv = Array[yvar, rk]; xs = Cart . yv;
kap[l_] := Exp[(l . xs)/zs];
Jlead = Join[Table[zs kap[FL["lamP"][[p]]], {p, np}], {zs kap[FL["lamC"]], -xs[[3]] kap[FL["lamC"]]}];
qdeRes[J_, lam_] := Table[Simplify[(zs D[J, yv[[a]], yv[[b]]] - c0[[a, b]] J/zs - Sum[cc0[a, b, c] D[J, yv[[c]]], {c, rk}])/kap[lam]], {a, rk}, {b, a, rk}];
resLead = Table[qdeRes[Jlead[[e]], lamAll[[e]]], {e, nc}];
chk["the nine leading terms z kappa_p (seven points), z kappa_C, -x_3 kappa_C solve the Q = 0 QDE z d_a d_b J = c0_ab J/z + sum_c c^c_ab(0) d_c J exactly (36 pairs each)",
  AllTrue[Flatten[resLead], # === 0 &]];
ctrl["-x_3^2 kappa_C does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[-xs[[3]]^2 kap[FL["lamC"]], FL["lamC"]]], # === 0 &]];
ctrl["z kappa with lambda_p1 + 2 alpha_1 does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[zs kap[FL["lamP"][[2]] + 2 simple[[1]]], FL["lamP"][[2]] + 2 simple[[1]]]], # === 0 &]];
varpi = lamAll/2; om3 = Cinv[[3]];
levels = varpi . dd; phases = -(2 Pi/nG) varpi . marks;
colNames = Join[("pts" /. fx)[[All, 1]], {"1_C", "omega_C"}];
Print["  columns ", colNames];
Print["  levels <varpi_e, d>: ", levels, ";  phases varpi_e . xi / (i pi): ", phases/Pi];
Print["  varpi_e - omega_3 (root coordinates): ", Table[colNames[[e]] -> varpi[[e]] - om3, {e, nc}]];
chk["levels = (200, 204, 201, 203, 206, 210, 202, 199, 199): pairwise distinct for the seven points, all above the level 199 of C",
  levels === {200, 204, 201, 203, 206, 210, 202, 199, 199} && DuplicateFreeQ[levels[[1 ;; np]]] && Min[levels[[1 ;; np]]] > 199];
chk["the varpi_e - omega_3 are a2, 2a1 + a2, a4, a4 + 2a5, a4 + 2a5 + 3a6, a4 + 2a5 + 3a6 + 4a7, a8, 0, 0",
  (varpi - ConstantArray[om3, nc]) === {simple[[2]], 2 simple[[1]] + simple[[2]], simple[[4]], simple[[4]] + 2 simple[[5]],
     simple[[4]] + 2 simple[[5]] + 3 simple[[6]], simple[[4]] + 2 simple[[5]] + 3 simple[[6]] + 4 simple[[7]], simple[[8]], 0 simple[[1]], 0 simple[[1]]}];
chk["the levels sum (C counted twice) to <2 rho, d> = 1824", Total[levels] == 2 Total[Cinv] . dd == 1824];
chk["the phases (units of pi): C -113/12; E2&E1 -569/60, p1 -191/20, E4&E5 -19/2, E5&E6 -289/30, E6&E7 -587/60, p7 -119/12, p8 -142/15",
  phases/Pi === {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15, -113/12, -113/12}];
(* agreement with the stage-0 skeleton (corner order C-, C+, E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8) *)
skC = skel["corners"]; skNames = #["corner"] & /@ skC;
skIdx = Join[Table[First[Flatten[Position[skNames, colNames[[e]]]]], {e, np}], {1, 2}];
chk["stage-0 skeleton (e8-corners-skeleton.m): for every column the corner of the same name (C-, C+ for 1_C, omega_C) has the same varpi, level and phase",
  Table[skC[[skIdx[[e]]]]["varpi"], {e, nc}] === varpi && Table[skC[[skIdx[[e]]]]["level"], {e, nc}] === levels &&
   Table[skC[[skIdx[[e]]]]["phaseOverPi"], {e, nc}] === phases/Pi && skel["levelsRecommended"] === Join[{199, 199}, levels[[1 ;; np]]]];
ctrl["the skeleton comparison detects a wrong direction (E7-style levels)", skel["levelsE7style"] =!= Join[{199, 199}, levels[[1 ;; np]]]];
xPath = dd tt - 2 Pi I marks/nG;
chk["along X(t) = xi + t d: <varpi_e, X(t)> = L_e t + i phi_e exactly, and x_3(t) = t - i pi/10",
  Simplify[varpi . xPath - (levels tt + I phases)] === ConstantArray[0, nc] && Simplify[xPath[[3]] - (tt - I Pi/10)] === 0];
JleadPath = Join[Table[(2/hh) Exp[hh (levels[[e]] tt + I phases[[e]])], {e, np + 1}], {-(tt - I Pi/10) Exp[hh (levels[[nc]] tt + I phases[[nc]])]}];
chk["the leading terms along the path, with z = 2/h: z e^{h(L_e t + i phi_e)} (points, 1_C) and -(t - i pi/10) e^{h(199 t + i phi_C)} (omega_C), agree with J_e(X(t))",
  Simplify[(Jlead /. zs -> 2/hh /. Thread[yv -> Cinv . xPath]) - JleadPath] === ConstantArray[0, nc]];
wts = FL["pts"][[All, 3]];
myGZ = DiagonalMatrix[Join[Table[Gamma[1 + w[[1]] nu/z] Gamma[1 + w[[2]] nu/z], {w, wts}], {Gamma[1 + 2 nu/z], Gamma[1 + 2 nu/z]}]];
myGZ[[np + 2, np + 1]] = -(2/z) HarmonicNumber[2 nu/z] Gamma[1 + 2 nu/z];
qn = Exp[2 Pi I nu/z];
mychZ = Table[Which[k == rk + 1, If[c == np + 2, 0, 1], c <= np, qn^(-FL["lamP"][[c, k]]), c == np + 1, qn^(-FL["lamC"][[k]]),
     True, (2 Pi I/z) KroneckerDelta[k, 3] qn^(-FL["lamC"][[k]])], {c, rk + 1}, {k, rk + 1}];
myEta = DiagonalMatrix[Join[1/(nu^2 w1w2), {0, 0}]]; myEta[[np + 1, np + 1]] = 1/(2 nu^2); myEta[[np + 1, np + 2]] = myEta[[np + 2, np + 1]] = 1/(2 nu);
chk["e8lg-frame.m: GammaZ = diag(Gamma(1 + a1 nu/z) Gamma(1 + a2 nu/z)), C block Gamma(1+h)(1, 0; -(2/z) H_h, 1) (eq:E6IGammaZ with the E8 data)",
  Dimensions["GammaZ" /. fr] == {nc, nc} && AllTrue[Flatten[myGZ - ("GammaZ" /. fr)], zeroQ]];
chk["e8lg-frame.m: chZ = q^{-(lambda_p)_k}, q^{-(lambda_C)_k}, (2 pi i/z) delta_k3 q^{-60}, column O_Z = (1,..,1,1,0) (eq:E6IchZ with the E8 data)",
  Dimensions["chZ" /. fr] == {nc, nc} && AllTrue[Flatten[PowerExpand[mychZ - ("chZ" /. fr)]], zeroQ]];
chk["e8lg-frame.m and e8lg-fix.m: etaZ = diag(1/(w1 w2 nu^2)), (1/(2 nu^2), 1/(2 nu); 1/(2 nu), 0) on (1_C, omega_C)",
  Simplify[myEta - ("etaZ" /. fr)] === ConstantArray[0, {nc, nc}] && Simplify[myEta - ("etaZ" /. fx)] === ConstantArray[0, {nc, nc}]];
ctrl["with the omega_C row of chZ without the factor 2 pi i/z the rebuilt chZ differs from the file",
  ! AllTrue[Flatten[PowerExpand[ReplacePart[mychZ, {nc, 3} -> qn^(-60)] - ("chZ" /. fr)]], zeroQ]];
chk["e8lg-k2.m: the columns are (P_1..P_7, 1_C, omega_C) with ptNames and wts equal to the points and weights of e8lg-fix.m; nine rays",
  ("ptNames" /. k2) === ("pts" /. fx)[[All, 1]] && ("wts" /. k2) === ("pts" /. fx)[[All, 3]] && Length["rays" /. k2] == 9];
AC = "AinvClosed" /. k2; LP = "LP" /. k2; LW = "LW" /. k2; LR = "LR" /. k2;
Gp[w_] := Gamma[-w[[1]] hh/2] Gamma[-w[[2]] hh/2]/Gamma[-hh];
colOK = Table[AllTrue[Join[Table[Simplify[AC[[k, p]] - LP[[p, k]] Gp[wts[[p]]]/zz] === 0, {p, np}],
      {Simplify[AC[[k, np + 1]] - (2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz] === 0, Simplify[AC[[k, nc]] - LW[[k]]] === 0}], TrueQ], {k, 9}];
chk["e8lg-k2.m: A^{-1}_{k,p} = LP[[p,k]] G_p/z with G_p = Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h); A_{k,1C} = (2 LW_k H_{-1-h} + pi LR_k)/z; A_{k,omega} = LW_k (all 9 rays)",
  Dimensions[AC] == {9, nc} && AllTrue[colOK, TrueQ]];
ctrl["the column check detects the 1_C column read without the pi LR term (ray {30, 35} has LR = 2 i q^50)",
  ! TrueQ[Simplify[AC[[7, np + 1]] - (2 LW[[7]] HarmonicNumber[-1 - hh])/zz] === 0]];
Print["  G_p by column: ", Table[colNames[[p]] -> Gp[wts[[p]]], {p, np}]];
chk["the Gamma factors: G(h)G(-2h)/G(-h) for E2&E1, E4&E5, p8 ((-2,4)); G(2h)G(-3h)/G(-h) for p1, E5&E6 ((-4,6)); G(3h)G(-4h)/G(-h) for E6&E7 ((-6,8)); G(4h)G(-5h)/G(-h) for p7 ((-8,10))",
  Table[Gp[wts[[p]]], {p, np}] === {Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[3 hh] Gamma[-4 hh], Gamma[4 hh] Gamma[-5 hh], Gamma[hh] Gamma[-2 hh]}/Gamma[-hh]];

(* ============================== S3  the resonance set ============================== *)
section["S3  the resonance set P_J and the poles of the A^{-1}_pred columns in Re h < 0"];
comps = Join[("pts" /. fx)[[All, 1]], {"C"}];
lam8 = Join[FL["lamP"], {FL["lamC"]}]; u8 = lam8/2 - ConstantArray[om3, 8]; lev8 = (lam8/2) . dd;
nonneg = Select[Flatten[Table[If[F != Fp, {F, Fp, (lam8[[F]] - lam8[[Fp]])/2}, Nothing], {F, 8}, {Fp, 8}], 1], Min[#[[3]]] >= 0 && Max[#[[3]]] > 0 &];
Print["  the ordered pairs (F, F') with (lambda_F - lambda_F')/2 in N^8 \\ 0: ", Table[{comps[[x[[1]]]], comps[[x[[2]]]], x[[3]], GCD @@ x[[3]]}, {x, nonneg}]];
gens = Union[Table[GCD @@ x[[3]], {x, nonneg}]];
chk["exactly 14 ordered pairs have (lambda_F - lambda_F')/2 in N^8 \\ 0: from C to the seven points, p1 over E2&E1 (2 a1), and the six pairs of the quintic arm (2a5, 2a5+3a6, 2a5+3a6+4a7, 3a6, 3a6+4a7, 4a7); the gcds are 1 (x10), 2 (x2), 3 (x1), 4 (x1)",
  Length[nonneg] == 14 && Sort[Table[GCD @@ x[[3]], {x, nonneg}]] === {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 3, 4}];
PJin[x_] := x != 0 && AnyTrue[nonneg, Module[{v = #[[3]]}, AllTrue[x v, IntegerQ] && (Min[x v] >= 0 && Max[x v] > 0 || Max[x v] <= 0 && Min[x v] < 0)] &];
gridH = Range[-3, 3, 1/60];
PJgrid = Select[gridH, PJin];
chk["P_J = (Z/3 union Z/4) \\ {0} (tested exactly on the grid (1/60)Z in [-3, 3]); real; min |h| = 1/4; P_J in Re h < 0 = (Z/3 union Z/4)_{<0}",
  PJgrid === Select[gridH, # != 0 && (IntegerQ[3 #] || IntegerQ[4 #]) &] && gens === {1, 2, 3, 4} && Min[Abs[PJgrid]] == 1/4];
ctrl["P_J is not (Z/2 union Z/3) \\ {0} (the E7 set): -1/4 lies in the E8 P_J", PJin[-1/4] && ! (IntegerQ[2 (-1/4)] || IntegerQ[3 (-1/4)])];
lowerOf = Table[Module[{cand = Select[Range[8], # != p && Min[u8[[p]] - u8[[#]]] >= 0 && Max[u8[[p]] - u8[[#]]] > 0 &]}, Last[SortBy[cand, lev8[[#]] &]]], {p, np}];
Print["  lower neighbours: ", Table[comps[[p]] -> comps[[lowerOf[[p]]]], {p, np}], ";  differences ", Table[u8[[p]] - u8[[lowerOf[[p]]]], {p, np}]];
resPts[p_, hmin_] := Module[{v = u8[[p]] - u8[[lowerOf[[p]]]], g}, g = GCD @@ v; Table[-k/g, {k, 1, Floor[-hmin g]}]];
gammaPoles[w_, hmin_] := Sort[Select[Union[Table[-2 n/(-w[[1]]), {n, 1, Ceiling[-hmin (-w[[1]])/2]}]], # >= hmin &]];
okPoles = Table[Sort[resPts[p, -3]] === gammaPoles[wts[[p]], -3] && SubsetQ[PJgrid, gammaPoles[wts[[p]], -3]], {p, np}];
Print["  poles of G_p in [-3, 0): ", Table[comps[[p]] -> gammaPoles[wts[[p]], -3], {p, np}]];
chk["for every point column, the poles of G_p in [-3, 0) (from Gamma(-a1 h/2); Gamma(-a2 h/2) and 1/Gamma(-h) have none there) are exactly the resonance points h (varpi_p - varpi_lower) in -N^8 \\ 0, and lie in P_J",
  AllTrue[okPoles, TrueQ] && AllTrue[wts, #[[1]] < 0 && #[[2]] > 0 &]];
chk["lower neighbours: E2&E1 -> C, p1 -> E2&E1, E4&E5 -> C, E5&E6 -> E4&E5, E6&E7 -> E5&E6, p7 -> E6&E7, p8 -> C",
  comps[[lowerOf]] === {"C", "E2&E1", "C", "E4&E5", "E5&E6", "E6&E7", "C"}];
chk["the 1_C column's H_{-1-h} = psi(-h) + gamma has no pole in Re h < 0, the omega_C column none at all: A^{-1}_pred is holomorphic on Omega = {Re h < 0} \\ P_J",
  TrueQ[FullSimplify[HarmonicNumber[-1 - hh] == EulerGamma + PolyGamma[0, -hh]]] &&
   AllTrue[{-1/3, -1/4, -7/5, -5/2}, TrueQ[FullSimplify[HarmonicNumber[-1 - #] == EulerGamma + PolyGamma[0, -#]]] &]];
ctrl["a Gamma(5h) factor would have the pole -1/5, which is not in P_J", ! PJin[-1/5]];
ctrl["with the p7 weights (-8, 10) replaced by (-6, 8) the p7 column's poles no longer match its resonance points", Sort[resPts[6, -3]] =!= gammaPoles[{-6, 8}, -3]];
colRes = Table[Module[{F = If[e <= np, e, 8]}, Select[Range[-3, 3, 1/12], # != 0 && AnyTrue[Range[8], Function[Fp, Fp != F && Module[{v = (lam8[[F]] - lam8[[Fp]])/2}, AllTrue[# v, IntegerQ] && Min[# v] >= 0 && Max[# v] > 0]]] &]], {e, nc}];
Print["  column-wise resonance points in [-3, 3] on (1/12)Z: ", Table[colNames[[e]] -> colRes[[e]], {e, nc}]];
(* level differences (for the path majorant of e8-jz-c) *)
dLev = Union[Flatten[Table[lev8[[F]] - lev8[[Fp]], {F, 8}, {Fp, 8}]]];
Print["  level differences L_F - L_F' over all pairs of fixed components: ", dLev, ";  spread ", Max[lev8] - Min[lev8]];
chk["the level spread of the eight fixed components is 11 (210 - 199; recorded for the path majorant of e8-jz-c)", Max[lev8] - Min[lev8] == 11];

If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
Global`pkgPut[<|"colNames" -> colNames, "comps" -> comps, "pts" -> ("pts" /. fx), "lamAll" -> lamAll, "varpi" -> varpi, "varpiMinusOmega3" -> varpi - ConstantArray[om3, nc],
   "levels" -> levels, "phasesOverPi" -> phases/Pi, "Dynkin" -> Join[DynF, {DC}], "W0" -> W0, "posRoots" -> posR, "nonnegPairs" -> nonneg,
   "lowerOf" -> lowerOf, "Gp" -> Table[Gp[wts[[p]]], {p, np}], "colRes" -> colRes, "JleadPath" -> JleadPath, "levelDiffs" -> dLev, "dd" -> dd,
   "note" -> "e8-jz-a.wls output (agent p3, lr8): symbols hh (= hbar = h), tt (= t); JleadPath = the leading terms along X(t) with z = 2/hh; W0 = leading basis (columns (1, D_F) for P_1..P_7, 1_C and (0, -C_3.) for omega')"|>,
  FileNameJoin[{outDir, "e8-jz-a.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
