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
(* e8-jz-b.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-b.wls to E8.
   The instanton corrections of the E8 J^Z, column by column, EXACTLY.
   Setting (nu = 1, h = 2/z): X = sum_l y_l alpha_l, x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; the QDE of Z (Bryan-Gholampour,
   eq:cres / eq:E8cres, |G| = 120) z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab(Q) d_c Phi, c0 = -120 C, c^c_ab = sum_{g>0} <a_a,g><a_b,g> g_c Theta(Q^g).
   The column of a fixed component F is  Phi_F = e^{<lambda_F, X>/z} sum_b Q^b (A_b + B_b x_3),  b in N^8, with
      points and 1_C: A_0 = z, B_0 = 0  (J^Z_e = z kappa_e (1 + delta_e), [Q^b] delta_e = A_b/z);
      omega_C:        A_0 = 0, B_0 = -1 (J^Z_omega = -x_3 kappa_C (1 + delta_C) + z kappa_C delta'_C: B_b = -[Q^b] delta_C, A_b = z [Q^b] delta'_C).
   The coefficient of e^{<lambda/z - b, X>} gives, for each of the 36 pairs a <= b (w = lambda h/2 - b, w' = lambda h/2 - (b - m g)):
      L(w) A_b + D(w) B_b = sum_{g>0, m>=1} 2 K(g) [<g, w'> A_{b-mg} + <g, a_3> B_{b-mg}],   L(w) B_b = sum 2 K(g) <g, w'> B_{b-mg},
      L_ab(w) = z <a_a,w><a_b,w> + 120 C_ab/z - sum_g K_ab(g) <g,w>,  D_ab(w) = z (<a_a,w> C_3b + <a_b,w> C_3a) - sum_g K_ab(g) <g,a_3>.
   B1 base case; B2 recursion through path degree b.dd <= nMax (d = (2,1,1,2,1,1,1,3)), EXACT rational functions of h, all 36 pair equations
   hold identically (one solves, 35 check); control: the opposite quantum sign fails.  B3 poles = column resonance points; O(h^2) at h = 0.
   B4 the support rule of virtual localisation (proved by hand) and the refined rule for delta_C; controls.  B5 first instanton orders n_e
   along the path and exact leading coefficients; B5b degree-one coefficients against virtual-localisation formulas derived by hand.
   B6 a second implementation (the matrix recursion of the proof) at two exact h, |b| <= 2.  B7 the QDE residual of the truncated series by
   direct differentiation at an exact h through path degree min(4, nMax) (graded truncated products).
   Arguments: [nMax] (default 4).  Writes data/e8-jz-b.m.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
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
args = Rest[$ScriptCommandLine]; nMax = If[Length[args] >= 1, ToExpression[args[[1]]], 4];
Print["e8-jz-b.wls   ", DateString[], "   nMax = ", nMax];

gd = Global`pkgGet[PROJ <> "/scripts/data/e8/e8-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; simple = IdentityMatrix[rk]; np = 7; nc = 9; npr = 36;
pr[u_, v_] := u . Cart . v;
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
posR = SortBy[Select[FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple], Min[#] >= 0 &], {Total[#] &, Identity}];
chk["120 positive roots of E8 (reflection closure)", Length[posR] == 120];
pairs = Flatten[Table[{a, b}, {a, rk}, {b, a, rk}], 1];
chk["36 pairs a <= b", Length[pairs] == npr];
KP = Association[Table[g -> Table[(Cart . g)[[p[[1]]]] (Cart . g)[[p[[2]]]], {p, pairs}], {g, posR}]];
Cpair = Table[Cart[[p[[1]], p[[2]]]], {p, pairs}];
C3A = Table[Cart[[3, p[[2]]]], {p, pairs}]; C3B = Table[Cart[[3, p[[1]]]], {p, pairs}];
Kb3 = Sum[KP[g] pr[g, simple[[3]]], {g, posR}];
bList[n_] := SortBy[Select[Tuples[Table[Range[0, Floor[n/dd[[k]]]], {k, rk}]], # . dd <= n &], {# . dd &, Identity}];
colNames = Join[pts[[All, 1]], {"1_C", "omega_C"}];
colLam = Join[lamP, {lamC, lamC}];
lam8 = Join[lamP, {lamC}];
colF = {1, 2, 3, 4, 5, 6, 7, 8, 8};
types = Join[Table[{lamP[[p]], 2/hh, 0}, {p, np}], {{lamC, 2/hh, 0}, {lamC, 0, -1}}];
stepB[lam_, b_, A_, B_, hv_, qs_] := Module[{z = 2/hv, w, aw, Lv, Dv, rA = ConstantArray[0, npr], rB = ConstantArray[0, npr], bp, m, k, Ab, Bb, wp},
   w = lam hv/2 - b; aw = Cart . w;
   Lv = Together[z aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair/z - Sum[KP[g] pr[g, w], {g, posR}]];
   Dv = Together[z (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
   Do[m = 1; bp = b - g;
    While[Min[bp] >= 0, wp = lam hv/2 - bp;
     rA += 2 qs KP[g] (pr[g, wp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 qs KP[g] pr[g, wp] B[bp]; m++; bp = b - m g], {g, posR}];
   rA = Together[rA]; rB = Together[rB];
   k = SelectFirst[Range[npr], Lv[[#]] =!= 0 &];
   Bb = Together[rB[[k]]/Lv[[k]]]; Ab = Together[(rA[[k]] - Dv[[k]] Bb)/Lv[[k]]];
   {Ab, Bb, Count[Together[Join[Lv Ab + Dv Bb - rA, Lv Bb - rB]], x_ /; x =!= 0], k}];
runCol[{lam_, A0_, B0_}, n_, hv_, qs_] := Module[{A = <||>, B = <||>, bad = 0, r},
   A[ConstantArray[0, rk]] = A0 /. hh -> hv; B[ConstantArray[0, rk]] = B0;
   Do[If[b . dd > 0, r = stepB[lam, b, A, B, hv, qs]; A[b] = r[[1]]; B[b] = r[[2]]; bad += r[[3]]], {b, bList[n]}];
   <|"A" -> A, "B" -> B, "bad" -> bad|>];

(* ============================== B1  base case ============================== *)
section["B1  the base case b = 0 for the nine columns (eikonal and Jordan identity)"];
base = Table[Module[{lam = types[[e, 1]], A0 = types[[e, 2]], B0 = types[[e, 3]], w, aw, Lv, Dv},
    w = lam hh/2; aw = Cart . w;
    Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
    Dv = Together[(2/hh) (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
    Count[Together[Join[Lv A0 + Dv B0, Lv B0]], x_ /; x =!= 0]], {e, nc}];
chk["at b = 0 the 36 pair equations (both parts) hold identically in h for all nine columns", base === ConstantArray[0, nc]];
ctrl["with lambda_p1 replaced by lambda_p1 + 2 alpha_1 the base case fails", Module[{lam = lamP[[2]] + 2 simple[[1]], w, aw, Lv},
   w = lam hh/2; aw = Cart . w; Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
   Count[Together[Lv (2/hh)], x_ /; x =!= 0] > 0]];

(* ============================== B2  the recursion ============================== *)
section["B2  the recursion through path degree " <> ToString[nMax] <> ", exact rational functions of h (" <> ToString[Length[bList[nMax]]] <> " multi-indices)"];
sols = Table[Module[{s = runCol[types[[e]], nMax, hh, 1]}, Print["  column ", colNames[[e]], ": inconsistent pair equations ", s["bad"], tm[]]; s], {e, nc}];
chk["all 36 pair equations hold identically in h for every multi-index with b.dd <= " <> ToString[nMax] <> ", all nine columns (one solves, the others check)",
  AllTrue[sols, #["bad"] == 0 &]];
(* runs 1-2 used the column p1 to degree 2 (as E7): along d = (2,1,1,2,1,1,1,3) the only nonzero p1 coefficient of degree <= 2 is that of
   Q_1, a first-order term, which merely changes sign, so that control could not fail; the column E2&E1 has second-order terms at degree 2
   (e.g. Q_2 Q_3), where the two orders mix *)
negS = runCol[types[[1]], 2, hh, -1];
ctrl["with the opposite sign of the quantum corrections some pair equation fails identically (column E2&E1, degree <= 2)", negS["bad"] > 0];
chk["the omega_C column's B-part is -1/z times the 1_C column's A-part (both are -[Q^b] delta_C)",
  AllTrue[bList[nMax], Together[sols[[9]]["B"][#] + sols[[8]]["A"][#] hh/2] === 0 &]];
chk["the point and 1_C columns have no x_3-part (B_b = 0)", AllTrue[Flatten[Table[sols[[e]]["B"] /@ bList[nMax], {e, 8}]], # === 0 &]];
coefD[e_, b_] := Which[e <= 8, Together[sols[[e]]["A"][b] hh/2], True, {Together[-sols[[9]]["B"][b]], Together[sols[[9]]["A"][b] hh/2]}];
nz[e_, b_] := If[e <= 8, coefD[e, b] =!= 0, coefD[e, b] =!= {0, 0}];
bNZ = Rest[bList[nMax]];

(* ============================== B3  poles and the order at h = 0 ============================== *)
section["B3  the poles of the coefficients, and their order at h = 0"];
colRes[F_, r_] := r != 0 && AnyTrue[Range[8], Function[Fp, Fp != F && Module[{v = r (lam8[[F]] - lam8[[Fp]])/2}, AllTrue[v, IntegerQ] && Min[v] >= 0 && Max[v] > 0]]];
polesOf[c_] := Module[{den = Denominator[Together[c]], fac}, fac = FactorList[den][[2 ;;, 1]];
   Join @@ Table[If[Exponent[f, hh] == 1, {-Coefficient[f, hh, 0]/Coefficient[f, hh, 1]}, If[FreeQ[f, hh], {}, {"nonlinear factor " <> ts[f]}]], {f, fac}]];
poleTab = Table[Union[Flatten[Table[polesOf /@ Flatten[{coefD[e, b]}], {b, bNZ}]]], {e, nc}];
Do[Print["  column ", colNames[[e]], ": poles of the coefficients [Q^b] delta (b.dd <= ", nMax, "): ", poleTab[[e]]], {e, nc}];
chk["every pole of every coefficient is a rational number r != 0 with r (lambda_F - lambda_F')/2 in N^8 \\ 0 for some other fixed component F' (the column's own resonance points; in particular in P_J), and h = 0 is not a pole",
  AllTrue[Range[nc], Function[e, AllTrue[poleTab[[e]], NumericQ[#] && colRes[colF[[e]], #] &]]]];
(* runs 1-2 had the signs of these two controls wrong: the column of F has the pole h when h (lambda_F - lambda_F')/2 is in N^8 \ 0, so
   a component F' ABOVE F on its arm gives negative poles of the column F *)
ctrl["the pole test is sharper than membership in (Z/4) \\ {0}: the E5&E6 column has the pole -1/3 (resonance with E6&E7 above it, -3 alpha_6), which is not in Z/4", MemberQ[poleTab[[4]], -1/3] && ! IntegerQ[4 (-1/3)]];
ctrl["the pole test sees the A4 resonance: the E6&E7 column has the pole -1/4 (resonance with p7 above it, -4 alpha_7) and the p7 column the pole +1/4; neither is in Z/3", MemberQ[poleTab[[5]], -1/4] && MemberQ[poleTab[[6]], 1/4] && ! IntegerQ[3 (1/4)]];
ordOK = AllTrue[Flatten[Table[Function[c, c === 0 || ! MatchQ[Denominator[Together[c/hh^2]] /. hh -> 0, 0]] /@ Flatten[{coefD[e, b]}], {e, nc}, {b, bNZ}]], TrueQ];
chk["every coefficient [Q^b] delta is O(h^2) at h = 0 (the J-function's corrections start at z^-2)", ordOK];
ctrl["the coefficient of Q_1 in delta_p1 is not O(h^3) (so the order test is sharp)", Module[{c = coefD[2, UnitVector[rk, 1]], d0}, d0 = Denominator[Together[c/hh^3]] /. hh -> 0; c =!= 0 && d0 === 0]];

(* ============================== B4  the support rule ============================== *)
section["B4  the support rule of virtual localisation"];
adj[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
connectedQ[s_] := Module[{seen = {First[s]}, front = {First[s]}, nx}, While[front =!= {}, nx = Complement[Intersection[Union @@ (adj /@ front), s], seen]; seen = Union[seen, nx]; front = nx]; Sort[seen] === Sort[s]];
meet = Join[Table[DeleteCases[p[[2]], 0], {p, pts}], {{2, 3, 4, 8}, {2, 3, 4, 8}}];
allowed[e_, b_, mt_] := Module[{s = Flatten[Position[b, _?Positive]]}, connectedQ[s] && Intersection[s, mt[[e]]] =!= {}];
forb = Table[Select[bNZ, ! allowed[e, #, meet] &], {e, nc}];
viol = Table[Select[forb[[e]], nz[e, #] &], {e, nc}];
alw = Table[Select[bNZ, allowed[e, #, meet] &], {e, nc}];
nzAllowed = Table[Count[alw[[e]], b_ /; nz[e, b]], {e, nc}];
Print["  multi-indices predicted zero (forbidden) per column: ", Length /@ forb, ";  allowed: ", Length /@ alw, ";  allowed with a nonzero coefficient: ", nzAllowed];
chk["every coefficient that the support rule predicts to vanish (supp b disconnected, or no curve of supp b meets F) vanishes identically in h, all nine columns",
  AllTrue[viol, # === {} &] && Min[Length /@ forb] > 0];
chk["non-vacuity: in every column the support rule predicts some zeros and some allowed coefficients are nonzero (counts printed above)",
  AllTrue[Length /@ forb, # > 0 &] && AllTrue[nzAllowed, # > 0 &]];
noE3 = Select[bNZ, #[[3]] == 0 &];
chk["refined rule (hand-proved: a class supported at a point of C restricts to C as a multiple of omega_C): [Q^b] delta_C = 0 unless E_3 lies in supp(b); checked on the 1_C column and on the delta_C part of omega_C (" <> ToString[Length[noE3]] <> " multi-indices without E_3)",
  AllTrue[noE3, coefD[8, #] === 0 && coefD[9, #][[1]] === 0 &] && Length[noE3] > 0];
ctrl["the refined rule is false for the delta'_C part: the coefficient of Q_2 in delta'_C is nonzero", coefD[9, UnitVector[rk, 2]][[2]] =!= 0];
wrongMeet = ReplacePart[meet, 6 -> {6}];
ctrl["with p7 attributed to the curve E_6 instead of E_7 the support rule is violated (the coefficient of Q_7 in delta_p7 is nonzero)",
  Select[Select[bNZ, ! allowed[6, #, wrongMeet] &], nz[6, #] &] =!= {}];
ctrl["with C attributed only to E_3 (forgetting the curves E_2, E_4, E_8 that meet it) the support rule is violated by the omega_C column (delta'_C)",
  Select[Select[bNZ, ! allowed[9, #, ReplacePart[meet, 9 -> {3}]] &], nz[9, #] &] =!= {}];

(* ============================== B5  rates and leading coefficients ============================== *)
section["B5  the first instanton order of each column along the path and its exact coefficients"];
rates = Table[Min[(# . dd) & /@ Select[bNZ, nz[e, #] &]], {e, nc}];
Print["  first orders n_e (delta_e = O(e^{-n_e t}) along the path): ", Thread[colNames -> rates]];
chk["the first orders are (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) = (1, 2, 1, 1, 1, 1, 3, 1, 1): the smallest <b, d> over the allowed b",
  rates === {1, 2, 1, 1, 1, 1, 3, 1, 1} && rates === Table[Min[(# . dd) & /@ alw[[e]]], {e, nc}]];
ctrl["with p8 attributed to E_3 the predicted first order of p8 would be 1, not the observed 3", Min[(# . dd) & /@ Select[bNZ, allowed[7, #, ReplacePart[meet, 7 -> {3}]] &]] == 1 && rates[[7]] == 3];
lead = Table[Select[bNZ, # . dd == rates[[e]] && nz[e, #] &], {e, nc}];
leadCoef = Table[Table[b -> Factor[coefD[e, b]], {b, lead[[e]]}], {e, nc}];
Do[Print["  ", colNames[[e]], ": ", Table[ts[l[[1]]] -> ts[l[[2]]], {l, leadCoef[[e]]}]], {e, nc}];
qPhase[b_] := Exp[2 Pi I (b . marks)/nG];
leadPath = Table[Total[Table[(Flatten[{coefD[e, b]}]) qPhase[b], {b, lead[[e]]}]], {e, nc}];
Print["  leading relative corrections along the path, delta_e(X(t)) = e^{-n_e t} x (these) + O(e^{-(n_e + 1) t}) (omega_C: {delta_C, delta'_C}): "];
Do[Print["    ", colNames[[e]], ": ", ts[Simplify[leadPath[[e]]]]], {e, nc}];
chk["every leading path coefficient c_{e,n_e} is a nonzero function of h (so the first order is sharp along the path, not cancelled by the phases q^b)",
  AllTrue[Range[nc], Function[e, AnyTrue[Flatten[{Simplify[leadPath[[e]]]}], # =!= 0 &]]]];

(* ============================== B5b  degree-one localisation (independent of the QDE) ============================== *)
section["B5b  the degree-one coefficients against the virtual-localisation formulas derived by hand (report, lemma P3.2(e))"];
zS = 2/hh;
locPairs = Flatten[Table[Module[{p = pts[[e]]}, Table[{e, p[[2, i]], p[[3, i]]}, {i, Select[{1, 2}, p[[2, #]] != 0 &]}]], {e, np}], 1];
locPt = Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 (2 - lp[[3]])/(zS (zS + lp[[3]]))], {lp, locPairs}];
Print["  point/curve pairs (column, k, tangent weight of E_k at the point): ", locPairs];
chk["for all 11 pairs (isolated fixed point p, curve E_k through p) the recursion gives [Q_k] delta_p = 2 w'/(z (z + w)) exactly (degree-one localisation)",
  Length[locPairs] == 11 && AllTrue[locPt, # === 0 &]];
locC = {Together[coefD[8, UnitVector[rk, 3]] - 4/zS^2], Together[coefD[9, UnitVector[rk, 3]] - {4/zS^2, -(4/zS^2) (1 + 2/zS)}],
   Table[Together[coefD[9, UnitVector[rk, k]] - {0, 2/(zS (zS + 2))}], {k, {2, 4, 8}}]};
chk["for C: [Q_3] delta_C = 4/z^2, [Q_3] delta'_C = -(4/z^2)(1 + 2/z), and [Q_k] (delta_C, delta'_C) = (0, 2/(z(z+2))) for k = 2, 4, 8, exactly",
  AllTrue[Flatten[locC], # === 0 &]];
ctrl["with w' and w exchanged in the point formula (2 w/(z (z + w')))) the comparison fails",
  ! AllTrue[Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 lp[[3]]/(zS (zS + 2 - lp[[3]]))], {lp, locPairs}], # === 0 &]];
ctrl["with the obstruction weight 1 instead of 2 (half the formula) the C comparison fails", Together[coefD[8, UnitVector[rk, 3]] - 2/zS^2] =!= 0];

(* ============================== B6  second implementation: the matrix recursion ============================== *)
section["B6  the matrix recursion (proof of lem:E6Iinst adapted to E8) at two exact h, |b| <= 2"];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
Cinv = Inverse[Cart]; K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
GmA = Association[Table[g -> Gm[g], {g, posR}]];
Dyn = Join[Cart . # & /@ lamP, {Cart . lamC}];
n2 = nc^2;
matRec[hv_, nb_] := Module[{P = <|ConstantArray[0, rk] -> IdentityMatrix[nc]|>, bs, ops, rhs, X, sys, vec, bad = 0},
   bs = SortBy[Select[Tuples[Range[0, nb], rk], 0 < Total[#] <= nb &], Total];
   Do[ops = Table[-b[[j]] IdentityMatrix[n2] - (hv/2) (KroneckerProduct[K0[[j]], IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[K0[[j]]]]), {j, rk}];
    rhs = Table[(hv/2) Sum[Module[{s = 0, m = 1, bp = b - g}, While[Min[bp] >= 0, s += 2 g[[j]] GmA[g] . P[bp]; m++; bp = b - m g]; s], {g, posR}], {j, rk}];
    sys = Join @@ ops; vec = Join @@ (Flatten /@ rhs);
    X = LinearSolve[sys, vec];
    If[Count[sys . X - vec, x_ /; x =!= 0] > 0 || MatrixRank[sys] < n2, bad++];
    P[b] = Partition[X, nc], {b, bs}];
   <|"P" -> P, "bad" -> bad, "bs" -> bs|>];
deltaFromP[Pb_, e_] := Which[e <= 8, Pb[[1]] . Prepend[Dyn[[colF[[e]]]], 1], True, {Pb[[1]] . Prepend[Dyn[[8]], 1], Pb[[1]] . Prepend[-Cart[[3]], 0]}];
hTest = {-1/50 - I, 3/7 + 2 I/5};
Do[Module[{mr = matRec[hv, 2], cmp, sc},
   sc = Select[mr["bs"], # . dd <= nMax &];
   cmp = Table[Module[{dm = deltaFromP[mr["P"][b], e], ds = Flatten[{coefD[e, b]}] /. hh -> hv}, Flatten[{dm}] - ds], {e, nc}, {b, sc}];
   Print["  h = ", ts[hv], ": ", Length[mr["bs"]], " multi-indices, ", Length[sc], " of them compared; inconsistent or singular systems: ", mr["bad"], tm[]];
   chk["h = " <> ts[hv] <> ": every P_b (|b| <= 2) is the unique solution of its 8 x 81 overdetermined system, exactly", mr["bad"] == 0];
   chk["h = " <> ts[hv] <> ": the delta's from P_b (delta_p = (P_b)_{0.} (1, D_p), delta'_C = (P_b)_{0.} (0, -C_3.)) equal those of the scalar recursion, all nine columns",
    AllTrue[Flatten[cmp], # === 0 &]];
   If[hv === hTest[[1]], ctrl["with the formula for delta'_C using (0, +C_3.) the matrix and scalar results differ",
     ! AllTrue[Flatten[Table[(mr["P"][b][[1]] . Prepend[Cart[[3]], 0]) - (coefD[9, b][[2]] /. hh -> hv), {b, sc}]], # === 0 &]]]], {hv, hTest}];

(* ============================== B7  third check: the QDE residual by direct differentiation ============================== *)
n7 = Min[4, nMax]; hv7 = -1/50 - I; z7 = 2/hv7; Qv = Array[qv, rk];
section["B7  the QDE residual of the truncated series, by direct differentiation, at h = -1/50 - i, through path degree " <> ToString[n7]];
(* graded truncation: grade p = list of its homogeneous parts of path degree 0..n7 (Q_k has degree dd_k) *)
grade[p_] := Module[{cl = CoefficientList[Expand[p /. Thread[Qv -> s7^dd Qv]], s7]}, PadRight[cl, n7 + 1][[1 ;; n7 + 1]]];
tmul[gp_, gq_] := Sum[Expand[gp[[i + 1]] gq[[k - i + 1]]], {k, 0, n7}, {i, 0, k}];   (* truncated product, as a polynomial *)
thetaG[g_] := grade[1 + 2 Sum[Times @@ (Qv^(m g)), {m, 1, Floor[n7/(g . dd)]}]];
ccQG = Table[grade[Sum[Kab[a, b, g] g[[c]] (1 + 2 Sum[Times @@ (Qv^(m g)), {m, 1, Floor[n7/(g . dd)]}]), {g, posR}]], {a, rk}, {b, rk}, {c, rk}];
dOp[a_, F_, lam_] := (hv7/2) (Cart . lam)[[a]] F + Sum[-Cart[[k, a]] Qv[[k]] D[F, Qv[[k]]], {k, rk}] + Cart[[3, a]] D[F, x3];
resF[F_, lam_] := Module[{dF = Table[dOp[c, F, lam], {c, rk}]},
   Table[Expand[z7 dOp[a, dF[[b]], lam] - (-nG Cart[[a, b]]) F/z7 - Sum[tmul[ccQG[[a, b, c]], grade[dF[[c]]]], {c, rk}]], {a, rk}, {b, a, rk}]];
res7 = Table[Module[{lam = colLam[[e]], F, r},
    F = Sum[Times @@ (Qv^b) ((sols[[e]]["A"][b] /. hh -> hv7) + (sols[[e]]["B"][b] /. hh -> hv7) x3), {b, bList[n7]}];
    r = resF[F, lam];
    Count[Flatten[r], x_ /; x =!= 0]], {e, nc}];
Print["  nonzero residual entries per column: ", res7, tm[]];
chk["the truncated series of all nine columns solve the QDE exactly through path degree " <> ToString[n7] <> " (residual computed by direct differentiation, truncated products)", res7 === ConstantArray[0, nc]];
ctrl["with the coefficient of Q_1 in the p1 column changed by 1 the residual through degree " <> ToString[n7] <> " is nonzero",
  Module[{lam = colLam[[2]], F}, F = Sum[Times @@ (Qv^b) (sols[[2]]["A"][b] /. hh -> hv7), {b, bList[n7]}] + qv[1];
   Count[Flatten[resF[F, lam]], x_ /; x =!= 0] > 0]];
ctrl["with the coefficient of Q_7^2 Q_6 (path degree 3) in the p7 column changed by 1 the residual is nonzero (the check reaches degree 3 in the A4 arm)",
  Module[{lam = colLam[[6]], F}, F = Sum[Times @@ (Qv^b) (sols[[6]]["A"][b] /. hh -> hv7), {b, bList[n7]}] + qv[7]^2 qv[6];
   Count[Flatten[resF[F, lam]], x_ /; x =!= 0] > 0]];

If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
Global`pkgPut[<|"nMax" -> nMax, "colNames" -> colNames, "bList" -> bList[nMax], "dd" -> dd,
   "coef" -> Table[colNames[[e]] -> Association[Table[b -> coefD[e, b], {b, bNZ}]], {e, nc}],
   "rates" -> rates, "leadCoef" -> leadCoef, "leadPath" -> leadPath, "poles" -> Thread[colNames -> poleTab], "meet" -> meet,
   "note" -> "e8-jz-b.wls (agent p3, lr8): coef[[col]][b] = [Q^b] delta_e (points, 1_C) or {[Q^b] delta_C, [Q^b] delta'_C} (omega_C), exact rational functions of hh (= hbar); Q^b = e^{-<b, X>}; along X(t), Q^b = e^{2 pi i b.marks/120} e^{-b.dd t}, dd = (2,1,1,2,1,1,1,3); rates = first instanton order n_e; leadPath = coefficient of e^{-n_e t} in delta_e(X(t))"|>,
  FileNameJoin[{outDir, "e8-jz-b.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
