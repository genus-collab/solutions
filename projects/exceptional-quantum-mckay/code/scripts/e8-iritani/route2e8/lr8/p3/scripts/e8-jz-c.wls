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
(* e8-jz-c.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-c.wls to E8, with a new
   explicit majorant ALONG THE PATH (radius 1, all t > 0).
   C1  the one-variable recursion along the complex line X = xi + s d (y = e^{-s}), d = (2,1,1,2,1,1,1,3): P(y) = sum_n P_n y^n with
          -n P_n - (h/2) [K_d(0), P_n] = (h/2) sum_{m=1}^n K_{d,m} P_{n-m},  K_d(y) = K_d(0) + sum_{g>0} <g,d> (Theta(q^g y^{<g,d>}) - 1) G_g,
       q^g = e^{2 pi i g.marks/120}, G_g = 0 (+) (C g) g^T; delta_e(X(t)) = sum_n c_{e,n} e^{-n t}, c_{e,n} = (P_n)_{0.} (1, D_e) (points, 1_C),
       {(P_n)_{0.} (1, D_C), (P_n)_{0.} (0, -C_3.)} (omega_C).  At four h (100 digits):
       (i) CHECK c_{e,n} = sum_{<b,d> = n} [Q^b] delta_e q^b with the exact coefficients of e8-jz-b.wls (n <= nMax of b), to 1e-80 relative;
       (ii) CHECK c_{e,n} = 0 for n < n_e;  (iii) NUMERICAL illustration: |c_{e,n}|^{1/n} up to n = 60, |delta_e(X(t))| at t = 1/2 .. 8.
   C2  the explicit uniform majorant on polydiscs (E7's Proposition P3.3 with E8 data; exact rational constants) and its lower-bound check.
   C2p NEW: the path majorant.  In the basis W0, P~_n := W0^-1 P_n W0 satisfies the recursion with the operator X -> -(n + h(L_r - L_c)) X_rc
       - (h/2)[N_d, X] (N_d = -E_{1C,omega'}, ad_N^3 = 0, commuting with the diagonal part), so on K = {|h| <= R, dist(h, E_R) >= eps},
       E_R = {-n/DL : n >= 1, DL a nonzero level difference, n <= R|DL|}, |P~_n|_max <= (kappa/n) sum_{m=1}^n m |P~_{n-m}|_max with an explicit
       kappa, whence |P~_n|_max <= B_n, sum_n B_n y^n = exp(kappa y/(1 - y)): radius 1.  Exact constants; checked against the computed
       |P~_n|_max at the four h (NUMERICAL consistency); controls.
   C3  writes e8-JZ-leading.m (the leading terms J_e for the bookkeeping agents) and data/e8-jz-c.m.
   PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
baseDir = Global`pkgParentDirectory[myDir]; outDir = FileNameJoin[{baseDir, "data"}];
PROJ = Global`pkgVProj;
Print["e8-jz-c.wls   ", DateString[]];
gd = Global`pkgGet[PROJ <> "/scripts/data/e8/e8-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e8lg-k2.m"];
dA = Global`pkgGet[FileNameJoin[{outDir, "e8-jz-a.m"}]]; dB = Global`pkgGet[FileNameJoin[{outDir, "e8-jz-b.m"}]];
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; simple = IdentityMatrix[rk]; Cinv = Inverse[Cart]; np = 7; nc = 9; n2 = nc^2;
pr[u_, v_] := u . Cart . v;
posR = dA["posRoots"]; W0 = dA["W0"]; Dyn = dA["Dynkin"]; colNames = dA["colNames"]; W0i = Inverse[W0];
chk["the data of e8-jz-a (columns, W0, d) and e8-jz-b (coefficients through path degree " <> ToString[dB["nMax"]] <> ") are loaded and consistent",
  colNames === dB["colNames"] && Length[posR] == 120 && Det[W0] != 0 && dB["nMax"] >= 4 && dA["dd"] === dd && dB["dd"] === dd];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
Kd0 = Sum[dd[[j]] K0[[j]], {j, rk}];
levAll = dA["levels"];
chk["in the basis W0, K_d(0) = diag(2 L_e) + N_d with N_d = -E_{1C,omega'} (d_3 = 1): the path operator is diagonal plus nilpotent",
  W0i . Kd0 . W0 === DiagonalMatrix[2 levAll] - ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1]];
colVec = Join[Table[Prepend[Dyn[[e]], 1], {e, np}], {Prepend[Dyn[[8]], 1]}];
omVec = Prepend[-Cart[[3]], 0];
chk["row 0 of W0 is (1, ..., 1, 0): delta_e = sum_{r != omega'} (P~ - 1)_{r e}, so |c_{e,n}| <= 8 |P~_n|_max", W0[[1]] === Join[ConstantArray[1, 8], {0}]];

(* ============================== C1  the path series ============================== *)
section["C1  the one-variable recursion along the path, four values of h, 100 digits, n <= 60"];
prec = 100; nTop = 60;
pathSeries[hx_] := Module[{hv = SetPrecision[hx, prec], Kdm, P = <|0 -> IdentityMatrix[nc]|>, op, rhs, X, cs, bm},
   Kdm = Table[Sum[Module[{gdd = g . dd, s = 0}, If[Mod[m, gdd] == 0, s = 2 gdd SetPrecision[Exp[2 Pi I (m/gdd) (g . marks)/nG], prec] Gm[g]]; s], {g, posR}], {m, nTop}];
   op[n_] := -n IdentityMatrix[n2] - (hv/2) (KroneckerProduct[Kd0, IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[Kd0]]);
   Do[rhs = (hv/2) Sum[Kdm[[m]] . P[n - m], {m, n}]; X = LinearSolve[op[n], Flatten[rhs]]; P[n] = Partition[X, nc], {n, nTop}];
   cs = Table[Join[Table[P[n][[1]] . colVec[[e]], {e, 8}], {{P[n][[1]] . colVec[[8]], P[n][[1]] . omVec}}], {n, nTop}];
   bm = Table[Max[Abs[W0i . P[n] . W0]], {n, nTop}];
   {cs, bm}];
qb[b_] := Exp[2 Pi I (b . marks)/nG];
exactC[e_, n_, hx_] := Module[{bs = Select[Keys[dB["coef"][[e, 2]]], # . dd == n &]},
   N[Total[Table[(dB["coef"][[e, 2]][b] /. hh -> hx) qb[b], {b, bs}]] + If[e == nc, {0, 0}, 0], prec]];
hList = {-1/50 - I, -1/20 + I/2, -1/30 + I/20, -3/10 + I/5};
rates = dB["rates"];
growth = <||>; dvals = <||>; bmax = <||>;
Do[Module[{res = pathSeries[hx], cs, dev, zeroOK, gr, tv},
   cs = res[[1]]; bmax[hx] = res[[2]];
   dev = Max[Table[Module[{sc = Max[Table[Max[Abs[Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]}, Max[Table[Max[Abs[Flatten[{cs[[n, e]]}] - Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]/sc], {e, nc}]];
   zeroOK = AllTrue[Flatten[Table[If[n < rates[[e]], Abs[Flatten[{cs[[n, e]]}]], 0], {n, 4}, {e, nc}]], # < 10^-80 &];
   Print["  h = ", ts[hx], ": max relative deviation from the exact coefficients (n <= ", dB["nMax"], "): ", e2[dev], tm[]];
   chk["h = " <> ts[hx] <> ": the path coefficients c_{e,n} of the one-variable recursion equal sum_{<b,d>=n} [Q^b] delta_e q^b from the exact multi-variable recursion (n <= " <> ToString[dB["nMax"]] <> ", all nine columns), to 1e-80",
    dev < 10^-80];
   chk["h = " <> ts[hx] <> ": c_{e,n} = 0 for n < n_e (rates (1,2,1,1,1,1,3,1,1)), to 1e-80", zeroOK];
   chk["h = " <> ts[hx] <> ": non-vacuity of the zero test: c_{e,n_e} != 0 (|c| > 1e-10) in every column", AllTrue[Range[nc], Max[Abs[Flatten[{cs[[rates[[#]], #]]}]]] > 10^-10 &]];
   gr = Table[Max[Abs[Flatten[{cs[[n, e]]}]]]^(1/n), {e, nc}, {n, {20, 40, 60}}];
   Print["    |c_{e,n}|^{1/n} at n = 20, 40, 60 (NUMERICAL): ", Table[colNames[[e]] -> (NumberForm[N[#], 3] & /@ gr[[e]]), {e, nc}]];
   growth[hx] = gr;
   tv = {1/2, 1, 2, 3, 5, 8};
   dvals[hx] = Table[Table[Max[Abs[Flatten[{Sum[cs[[n, e]] Exp[-n t], {n, nTop}]}]]], {t, tv}], {e, nc}];
   Print["    |delta_e(X(t))| at t = ", tv, " (NUMERICAL, partial sums n <= 60): ", Table[colNames[[e]] -> (e2 /@ dvals[hx][[e]]), {e, nc}]];
   If[hx === hList[[1]],
    ctrl["with the phases q^g dropped (q^g -> 1) the path coefficients no longer match the exact ones",
     Module[{cs1}, cs1 = Block[{qb = (1 &)}, Table[Flatten[{exactC[1, n, hx]}], {n, 1, 3}]];
      Max[Abs[Flatten[Table[Flatten[{cs[[n, 1]]}], {n, 1, 3}]] - Flatten[cs1]]] > 10^-10]]]], {hx, hList}];

(* ============================== C2  the explicit uniform majorant on polydiscs ============================== *)
section["C2  explicit constants of the uniform polydisc majorant (Proposition P3.3 of the report), exact"];
lam8 = Join[lamP, {lamC}];
vs = Flatten[Table[If[F != Fp, (lam8[[F]] - lam8[[Fp]])/2, Nothing], {F, 8}, {Fp, 8}], 1];
Print["  |v|_inf over the 56 differences: ", Union[Max[Abs[#]] & /@ vs]];
chk["all 56 differences v = (lambda_F - lambda_F')/2 (F != F') are nonzero integer vectors, |v|_inf in {1, 2, 3, 4}",
  Length[vs] == 56 && AllTrue[vs, VectorQ[#, IntegerQ] && Max[Abs[#]] > 0 &] && Union[Max[Abs[#]] & /@ vs] === {1, 2, 3, 4}];
ctrl["with lambda_p7 replaced by lambda_p7 + alpha_7 some difference v is not integral", ! AllTrue[Flatten[Table[If[F != Fp, (ReplacePart[lam8, 6 -> lam8[[6]] + simple[[7]]][[F]] - ReplacePart[lam8, 6 -> lam8[[6]] + simple[[7]]][[Fp]])/2, Nothing], {F, 8}, {Fp, 8}], 1], VectorQ[#, IntegerQ] &]];
Gt = Table[W0i . Gm[g] . W0, {g, posR}];
normInf[m_] := Max[Total /@ Abs[m]];
nG1 = normInf /@ Gt;
Sj = Table[Sum[Abs[posR[[i, j]]] nG1[[i]], {i, 120}], {j, rk}]; Smax = Max[Sj];
Print["  S_j = sum_g |g_j| ||W0^-1 G_g W0||_inf: ", Sj, ";  S = ", Smax, " = ", N[Smax]];
cK[R_, eps_] := Min[1/rk, Min[Table[Module[{vv = Max[Abs[v]], mu0}, mu0 = Min[1/(2 vv^2), vv eps]; If[2 rk R vv <= 1, 1/(2 rk), Min[1/(2 rk), mu0/(2 rk R vv)]]], {v, vs}]]];
rhoK[R_, eps_] := Module[{c = cK[R, eps], a, A}, a = R/c; A = 1 + a + a^2; c/(c + A R Smax)];
cKtab = Table[{Rr, ee, cK[Rr, ee], rhoK[Rr, ee]}, {Rr, {1/2, 1}}, {ee, {1/20, 1/100}}];
Do[Module[{c = row[[3]], r = row[[4]]},
   Print["  K(R = ", row[[1]], ", eps = ", row[[2]], "): c_K = ", c, " = ", e2[c], ";  rho_K = ", e2[r], ";  |delta_e| <= 8((1 - m/rho_K)^{-8} - 1) for max|Q_k| = m < rho_K; along the path m = e^{-t} needs t >= log(2/rho_K) = ", N[Log[2/r], 4]]],
  {row, Flatten[cKtab, 1]}];
chk["the polydisc constants are positive exact rationals (c_K, rho_K for K(1/2, 1/20), K(1/2, 1/100), K(1, 1/20), K(1, 1/100))",
  AllTrue[Flatten[cKtab[[All, All, 3 ;; 4]]], Head[#] === Rational && # > 0 &]];
PJdist2[hx_] := Module[{xr = Re[hx], yi = Im[hx], cand}, cand = Union[Flatten[{Floor[3 xr]/3, Ceiling[3 xr]/3, Floor[4 xr]/4, Ceiling[4 xr]/4}]];
   cand = Select[cand, # != 0 &]; Min[Table[(xr - x)^2 + yi^2, {x, Join[cand, {1/3, -1/3, 1/4, -1/4}]}]]];
gridK = Select[Flatten[Table[a/6 + I b/6, {a, -6, 6}, {b, -6, 6}]], Abs[#]^2 <= 1 && PJdist2[#] >= 1/400 &];
bSmall = Select[Tuples[Range[0, 4], rk], 0 < Total[#] <= 4 &];
cG = cK[1, 1/20];
bMat = bSmall; tot2 = (Total /@ bMat)^2;
worst = Min[Flatten[Table[Module[{m = Transpose[Transpose[bMat] + hx v]}, Min[(Max /@ (Re[m]^2 + Im[m]^2))/tot2]], {hx, gridK}, {v, Join[vs, {ConstantArray[0, rk]}]}]]];
Print["  grid of ", Length[gridK], " exact points of K(1, 1/20), ", Length[bSmall], " multi-indices, 57 v's: min of max_j |b_j + h v_j|^2/|beta|^2 = ", N[worst, 6], " versus c_K^2 = ", N[cG^2, 6], tm[]];
chk["the lower bound max_j |b_j + h v_j| >= c_K |beta| holds at every grid point of K(1, 1/20), every v (including 0) and every |beta| <= 4 (exact)", worst >= cG^2];
ctrl["the lower bound fails at a resonance point (h = -1/4, v = (lambda_p7 - lambda_E67)/2 = 4 alpha_7, beta = alpha_7; run 1 had the sign of v reversed)",
  Max[Table[Abs[UnitVector[rk, 7][[j]] + (-1/4) ((lamP[[6]] - lamP[[5]])/2)[[j]]], {j, rk}]] < cG];

(* ============================== C2p  the path majorant ============================== *)
section["C2p  the explicit majorant along the path (radius 1 in y = e^{-t}), exact constants"];
dLev = DeleteCases[dA["levelDiffs"], 0]; dMax = Max[Abs[dLev]];
Print["  nonzero level differences DL: ", dLev, ";  max |DL| = ", dMax];
(* N_e := sum over the roots g with <g,d> = e of ||W0^-1 G_g W0||_inf; ||K~_{d,m}||_inf <= k_m := 2 sum_{e | m} e N_e; tau := sup_m k_m/m *)
gdV = posR . dd; eMax = Max[gdV];
Ne = Table[Total[Pick[nG1, gdV, e]], {e, eMax}];
fm[m_] := 2 Sum[If[Mod[m, e] == 0, e Ne[[e]]/m, 0], {e, eMax}];
tau = Max[Max[Table[fm[m], {m, eMax}]], 2 Sum[e Ne[[e]], {e, eMax}]/(eMax + 1)];
Print["  max <g, d> = ", eMax, ";  tau = sup_m k_m/m <= ", tau, " = ", N[tau], "  (k_m/m for m <= ", eMax, " exactly; for m > ", eMax, " bounded by 2 sum_e e N_e/", eMax + 1, ")"];
chk["tau is a positive rational, and k_m/m <= tau for m = 1 .. 500 (exact)", Head[tau] === Rational && tau > 0 && AllTrue[Range[500], fm[#] <= tau &]];
sLow[n_, R_, eps_] := Min[n, Min[Table[If[n <= R Abs[DL], Abs[DL] eps, n - R Abs[DL]], {DL, dLev}]]];
kapN[n_, R_, eps_] := Module[{s = sLow[n, R, eps]}, n (1 + R/s + R^2/s^2) R tau/(2 s)];
kapK[R_, eps_] := Module[{nCut = Ceiling[2 dMax R] + 1}, Max[Table[kapN[n, R, eps], {n, 1, nCut}]]];
(* for n > 2 dMax R: sLow = n - dMax R (all DL), and n (1 + R/s + R^2/s^2)/s is decreasing in n, so the max over n <= nCut is the sup *)
chk["for n > 2 dMax R the lower bound is n - dMax R and kapN is decreasing (checked exactly for R = 1, 11/10, n up to 400)",
  AllTrue[{1, 11/10}, Function[R, AllTrue[Range[Ceiling[2 dMax R] + 1, 400], sLow[#, R, 1/20] == # - dMax R && kapN[# + 1, R, 1/20] <= kapN[#, R, 1/20] &]]]];
kTab = Table[{Rr, ee, kapK[Rr, ee]}, {Rr, {1/2, 1, 11/10}}, {ee, {1/20, 1/100}}];
Do[Print["  K(R = ", row[[1]], ", eps = ", row[[2]], ") (dist(h, E_R) >= eps): kappa = ", e2[row[[3]]], ";  |delta_e(X(t))| <= 8 (e^{-t}/r)^{n_e} exp(kappa r/(1 - r)) for e^{-t} <= r < 1; with r = 1/(1 + kappa): the bound is < 1 once e^{-t} < (1 + kappa)^{-1} (8 e)^{-1}, i.e. t > ",
   N[Log[8 E (1 + row[[3]])], 4]], {row, Flatten[kTab, 1]}];
(* E_R: path resonance points; their distance from h *)
ERset[R_] := Union[Flatten[Table[If[n <= R Abs[DL], -n/DL, Nothing], {DL, dLev}, {n, 1, Floor[R dMax]}]]];
Print["  E_1 (path resonance points, |h| <= 1): ", Length[ERset[1]], " points, e.g. ", Take[ERset[1], UpTo[12]]];
chk["E_1 (the path resonance points with |h| <= 1) is real and finite and contains (Z/3 u Z/4) n [-1, 1] minus 0: the points of P_J are path resonance points too", SubsetQ[ERset[1], Select[Range[-1, 1, 1/12], # != 0 && (IntegerQ[3 #] || IntegerQ[4 #]) &]]];
(* consistency: the computed |P~_n|_max at the four h of C1 lie below the majorant B_n with kappa for K = {h} *)
Bser[kap_, nn_] := Module[{B = ConstantArray[0, nn + 1]}, B[[1]] = 1; Do[B[[n + 1]] = kap/n Sum[m B[[n - m + 1]], {m, 1, n}], {n, 1, nn}]; Rest[B]];
okMaj = Table[Module[{R = Abs[hx], eps, kap, B, er}, er = ERset[Ceiling[10 Abs[hx]]/10];
    eps = Min[Abs[hx - #] & /@ Join[er, {10^6}]]; R = Ceiling[10 Abs[hx]]/10; eps = Floor[1000 N[eps]]/1000;
    kap = kapK[R, eps]; B = N[Bser[kap, nTop], 30];
    Print["  h = ", ts[hx], ": R = ", R, ", eps = ", eps, ", kappa = ", e2[kap], ";  max_n |P~_n|_max/B_n = ", e2[Max[bmax[hx]/B]]];
    AllTrue[Range[nTop], bmax[hx][[#]] <= B[[#]] &]], {hx, hList}];
chk["NUMERICAL consistency: at the four h of C1 the computed |P~_n|_max (n <= 60) lie below the majorant coefficients B_n of exp(kappa y/(1 - y))", AllTrue[okMaj, TrueQ]];
ctrl["the path recursion is singular at a path resonance point that is NOT in P_J (h = -1/11: DL = 11 between C and p7, n = 1)",
  ! (IntegerQ[3 (-1/11)] || IntegerQ[4 (-1/11)]) && MatrixRank[-1 IdentityMatrix[n2] - (-1/11/2) (KroneckerProduct[Kd0, IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[Kd0]])] < n2];
ctrl["the lower bound sLow is violated at h = -1/11 (so the exclusion of E_R is needed): |1 + h DL| = 0 < sLow(1, 1, 1/20)", Abs[1 + (-1/11) 11] < sLow[1, 1, 1/20]];

(* ============================== C3  the data file for the bookkeeping agents ============================== *)
section["C3  e8-JZ-leading.m"];
levels = dA["levels"]; phO = dA["phasesOverPi"]; vom = dA["varpiMinusOmega3"];
rootName[v_] := StringRiffle[Table[If[v[[k]] == 0, Nothing, If[v[[k]] == 1, "", ToString[v[[k]]] <> " "] <> "alpha_" <> ToString[k]], {k, rk}], " + "];
Gp = dA["Gp"]; wts = ("pts" /. fx)[[All, 3]];
JleadX = Join[Table[(2/hh) Exp[(hh/2) lamP[[p]] . Array[xv, rk]], {p, np}], {(2/hh) Exp[(hh/2) lamC . Array[xv, rk]], -xv[3] Exp[(hh/2) lamC . Array[xv, rk]]}];
JleadPath = dA["JleadPath"];
cols = Table[<|"index" -> e, "name" -> colNames[[e]],
     "basisElement" -> If[e <= np, "P_" <> ToString[e] <> " (restricts to 1 at the fixed point " <> colNames[[e]] <> ", 0 elsewhere)", If[e == 8, "1_C (restricts to 1 on C = E_3)", "omega_C (restricts to c_1(O_C(1)) on C = E_3)"]],
     "fixedComponent" -> If[e <= np, colNames[[e]], "C = E_3"],
     "curvesThrough" -> If[e <= np, DeleteCases[pts[[e, 2]], 0], "C = E_3 itself"],
     "curvesMeeting" -> If[e <= np, DeleteCases[pts[[e, 2]], 0], {2, 3, 4, 8}],
     "tangentWeightsOverNu" -> If[e <= np, pts[[e, 3]], "C pointwise fixed, normal weight 2 (N_C = O(-2))"],
     "lambda" -> If[e <= np, lamP[[e]], lamC], "varpi" -> If[e <= np, lamP[[e]], lamC]/2,
     "varpiMinusOmega3" -> vom[[e]], "varpiMinusOmega3Roots" -> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = " <> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "level" -> levels[[e]], "phaseOverPi" -> phO[[e]],
     "leadingTermFormula" -> If[e <= 8, "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", "J_omega = -x_3 kappa_C^h, x_3 = <alpha_3, X>"],
     "leadingTermX" -> JleadX[[e]], "leadingTermPath" -> JleadPath[[e]],
     "AinvPredColumn" -> If[e <= np, "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", If[e == 8, "A^{-1}_{k,1C} = (2 LW[[k]] H_{-1-h} + pi LR[[k]])/z", "A^{-1}_{k,omega} = LW[[k]]"]],
     "GammaFactor" -> If[e <= np, Gp[[e]], If[e == 8, "2 H_{-1-h} (with LW) and pi (with LR), over z", "1"]],
     "instantonRate" -> rates[[e]],
     "leadingInstantonCoefficients" -> dB["leadCoef"][[e]],
     "leadingInstantonPath" -> dB["leadPath"][[e]],
     "polesOfCoefficients" -> dB["poles"][[e, 2]]|>, {e, nc}];
note = "E8 large-radius J-function of the minimal resolution Z of C^2/2I (agent p3, workflow lr8, 15 Oct 2026; scripts e8-jz-a/b/c.wls; E8 port of the E7 file work/route2e7/lr7/p3/e7-JZ-leading.m, same keys). " <>
   "Conventions: nu = 1, hh = hbar = h = 2/z (so z = 2/hh), q = e^{i pi hh}; X in the Cartan subalgebra of E8 (project labelling, Cart of scripts/data/e8/e8-group-data.m: chain 1-..-7, node 8 on 3), " <>
   "x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; weights in root coordinates, <lambda, X> = lambda . x. " <>
   "DEFINITION: J^Z(X, z) = z e^{tau'_X/z}(1_Z + sum_{beta != 0} e^{-<beta,X>} sum_i <phi_i/(z(z - psi))>_{0,1,beta}^{Z,Gm} phi^i) = sum_e J^Z_e e, tau'_X = -sum_k x_k phi_k " <>
   "(main_E_backup eq:E6IJZdef with the E8 data), components in the localised basis (P_1..P_7, 1_C, omega_C) of H(Z) = the column order of A^{-1}_pred in work/eki/data/e8lg-k2.m " <>
   "(P_1..P_7 = E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8 as in e8lg-fix.m). Pi_k = sum_e (A^{-1})_{ke} J^Z_e defines A^{-1}; the conjecture is A^{-1} = A^{-1}_pred. " <>
   "LEADING TERMS: J_e = z kappa_e^h (seven points and 1_C), J_omega = -x_3 kappa_C^h, kappa_e^h = e^{(h/2)<lambda_e, X>} with lambda_e = lamP, lamC of e8lg-fix.m (lambda/2 = varpi = the stage-0 corner vectors; kappa_e^h = (the stage-0 kappa_p)^h); " <>
   "along X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/120, marks = (2,4,6,5,4,3,2,3), <alpha_j, d> = dd_j = (2,1,1,2,1,1,1,3)): <lambda_e/2, X(t)> = level_e t + i pi phaseOverPi_e, x_3 = t - i pi/10; " <>
   "leadingTermPath = the exact J_e(X(t)) as a function of hh and tt (z = 2/hh). Levels: C 199 (1_C, omega_C), E2&E1 200, E4&E5 201, p8 202, E5&E6 203, p1 204, E6&E7 206, p7 210 (spread 11, all point levels distinct and > 199). " <>
   "INSTANTON CORRECTIONS (proved in REPORT.txt, Lemma P3.2): J^Z_e = J_e (1 + delta_e) (points, 1_C), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C; along the path " <>
   "delta_e(X(t)) = sum_{n >= n_e} c_{e,n}(hh) e^{-n t}, convergent for all t > 0 when hh is not in {0} U P_J, P_J = (Z/3 U Z/4) \\ {0}; n_e = instantonRate = (1,2,1,1,1,1,3,1,1); " <>
   "leadingInstantonPath = c_{e,n_e} (for omega_C: {delta_C, delta'_C}); leadingInstantonCoefficients = [Q^b] delta_e for the multi-indices b with <b, d> = n_e. " <>
   "Explicit path bound (Proposition P3.5): for h in K = {|h| <= R, dist(h, E_R) >= eps}, |delta_e(X(t))| <= 8 (e^{-t}/r)^{n_e} exp(kappa_K r/(1 - r)) for e^{-t} <= r < 1 (key pathMajorant). " <>
   "Bookkeeping: if T_b ~ sum_e M_{be}(hh) J_e, the GO test is R(q) M(hh) = A^{-1}_pred(hh) with the columns in this order and these J_e; leading large-radius form of Pi_k: sum_p LP[[p,k]] G_p kappa_p^h + kappa_C^h ((2 LW_k H_{-1-h} + pi LR_k) - LW_k x_3) (z-free). " <>
   "NOT INCLUDED: no numerical comparison with E8 thimble periods (V-d, deferred by D-6); the corner labels of the track are not established here (stage A / C2).";
Global`pkgPut[<|"note" -> note, "columnOrder" -> colNames, "columns" -> cols,
   "path" -> <|"marks" -> marks, "dd" -> dd, "xiRoots" -> "<alpha_j, xi> = -2 pi i marks_j/120", "x3OnPath" -> tt - I Pi/10, "Qk_on_path" -> Table[Exp[2 Pi I marks[[k]]/nG] Exp[-dd[[k]] tt], {k, rk}]|>,
   "levels" -> levels, "phasesOverPi" -> phO, "kappaC" -> "kappa_C^h = e^{h <omega_3, X>}, omega_3 = (10,20,30,24,18,12,6,15), level 199, phase -113 pi/12",
   "resonanceSet" -> "P_J = (Z/3 U Z/4) \\ {0}; Omega = {Re h < 0} \\ P_J; min |h| on P_J = 1/4",
   "PiLeadingForm" -> "Pi_k ~ sum_{p=1..7} LP[[p,k]](q) G_p(h) kappa_p^h + kappa_C^h ((2 LW[[k]] H_{-1-h} + pi LR[[k]]) - LW[[k]] x_3), times (1 + O(e^{-t})) column by column",
   "pathMajorant" -> <|"formula" -> "|delta_e(X(t))| <= 8 sum_{n >= n_e} B_n e^{-n t} <= 8 (e^{-t}/r)^{n_e} exp(kappa r/(1-r)), sum B_n y^n = exp(kappa y/(1-y))",
      "tau" -> tau, "kappaTable" -> kTab, "ER" -> "E_R = {-n/DL : n >= 1, DL a nonzero level difference, n <= R |DL|} (finite, real)"|>,
   "polydiscMajorant" -> <|"S" -> Smax, "cKrhoK" -> cKtab|>,
   "AinvPredSource" -> Global`pkgOrigP <> "/work/eki/data/e8lg-k2.m (sha256 75efd75d...)",   (* [pkg] pair p3-stored-path: the original path text as data *)
   "labelToCornerNumerical" -> "not established here (stage-0 skeleton labelPatternMcKay = PREDICTION; the track's corner labels are NUM at t = 20 and certified only by C2)",
   "symbols" -> "hh = hbar, tt = t, xv[k] = x_k = <alpha_k, X>"|>, FileNameJoin[{baseDir, "e8-JZ-leading.m"}]];
Global`pkgPut[<|"growth" -> growth, "dvals" -> dvals, "bmax" -> bmax, "Sj" -> Sj, "cK" -> cKtab, "kappa" -> kTab, "tau" -> tau, "Ne" -> Ne,
   "note" -> "e8-jz-c.wls output: NUMERICAL growth of the path coefficients, |delta_e(X(t))| partial sums, |P~_n|_max at the four h; exact majorant constants"|>, FileNameJoin[{outDir, "e8-jz-c.m"}]];
re = Global`pkgGet[FileNameJoin[{baseDir, "e8-JZ-leading.m"}]];
chk["e8-JZ-leading.m reads back: 9 columns in the order of e8lg-k2.m, the leading terms along the path are those of e8-jz-a, and the note is present",
  re["columnOrder"] === Join[("ptNames" /. k2), {"1_C", "omega_C"}] && Length[re["columns"]] == nc && (#["leadingTermPath"] & /@ re["columns"]) === JleadPath && StringQ[re["note"]]];
ctrl["the read-back comparison detects a wrong column order (reversed)", re["columnOrder"] =!= Reverse[Join[("ptNames" /. k2), {"1_C", "omega_C"}]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
