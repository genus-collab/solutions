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
(* vb-book.wls -- agent v-book (lr8 phase 3, V-c), tasks (1) and (2):
   S0 inputs (sha256), the O2 consumer checks of the brief;
   S1 the local rules read from a2's file and checked against a2's passRoot closed forms (all 120 positive roots, many gaps); periods; bijectivity;
   S2 the canonical charts DERIVED from the identification rule (compared with b1's recorded charts);
   S3 the skeleton from the defdata bend lists and the ref table at t = 10, 15, 20; arc reading = flag reading;
   S4 my rows, eps, final roots;
   S5 (task 1) b1's and b2's M(h) compared entry by entry exactly; b1 vs b2 vs mine event by event;
   S6 (task 2) R(q) M(h) = A^{-1}_pred(h) with my rows: 81 Laurent identities, 81 meromorphic entries, numerics with a control.
   Writes data/vb-book.m.  PASS/FAIL per check; every control must be detected. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "vb-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "vb-common.wl"}]];
outDir = FileNameJoin[{Global`pkgParentDirectory[myDir], "data"}];
Print["vb-book.wls  ", DateString[], "  ", $Version];

section["S0 inputs and the O2 consumer checks"];
Do[chk["sha256 of " <> FileNameTake[f] <> " = " <> StringTake[expectSha[f], 8], sha[f] === expectSha[f]], {f, Keys[expectSha]}];
loadInputs[];
chk["e8-s215.m: verdict ALL CHECKS PASSED, mode full, checks {47, 0}, controls {77, 77}, 0 kernel messages",
  s215["verdict"]["result"] === "ALL CHECKS PASSED" && s215["verdict"]["mode"] === "full" && s215["verdict"]["checks"] === {47, 0} &&
   s215["verdict"]["controls"] === {77, 77} && s215["verdict"]["kernelMessages"] === 0];
chk["e8-s215.m records the script sha256 999da24d... (and the script on disk has it)", s215["script"]["sha256"] === expectSha[fS215w]];
chk["e8-s215.m records orb's sha256 b76d0fc5...", StringContainsQ[ToString[s215["orb"]], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"]];
chk["no e8-s215.FAILED.m beside e8-s215.m", ! Global`pkgFileExistsQ[proj <> "/work/route2e8/o2/s215/data/e8-s215.FAILED.m"]];
chk["R: rows = the rays of e8lg-k2.m in order, columns = the labels of the defdata in order; det R = -4 q^210",
  s215["rows"] === k2["rays"][[All, 2]] && s215["columns"] === labs && Expand[Det[Rq]] === -4 q^210];
chk["the strings of the defdata are in tracker order (jo = j, label = labels[[j]])", AllTrue[Range[9], strs[[#]]["jo"] == # && strs[[#]]["label"] === labs[[#]] &]];
Print["  corners in tracker order: ", Table[vbC[j]["name"] <> "(" <> vbC[j]["type"] <> ")", {j, 9}]];
chk["the corner types and levels: C+ C at 199, p7 A4 210, p1 A2 204, E6&E7 A3 206, p8 A1 202, E5&E6 A2 203, E2&E1 A1 200, E4&E5 A1 201, C- C 199",
  Table[{vbC[j]["name"], vbC[j]["type"], vbC[j]["level"]}, {j, 9}] ===
   {{"C+", "C", 199}, {"p7", "A4", 210}, {"p1", "A2", 204}, {"E6&E7", "A3", 206}, {"p8", "A1", 202}, {"E5&E6", "A2", 203}, {"E2&E1", "A1", 200}, {"E4&E5", "A1", 201}, {"C-", "C", 199}}];
gamOK = AllTrue[Range[7], Function[p, Module[{cn = ptNames[[p]], c}, c = SelectFirst[a2["corners"], Function[x, x["corner"] === cn]]; Simplify[Gcol[[p]] - a2["Gamma"][c["gammaFactor"]]] === 0]]];
chk["the column factor of A^{-1}_pred from the tangent weights (e8lg-k2 wts) equals a2's Gamma factor = a2's Gamma factor for all seven point columns", gamOK];

section["S1 the local rules read from a2's file"];
(* passage values with the identity chart B = (v1..v_{m+1}) (a2's labelling v_i <-> slot i) against a2's closed forms for all 120 positive roots *)
pos = gd["posRoots"];
Print["  number of positive roots: ", Length[pos]];
idChartValue[j_, n_, g_] := Module[{ty = vbC[j]["type"], c = vbCoef[j, g], B},
   B = If[ty === "A1", {"L", "s"}, Range[Length[c]]];
   Expand[Sum[c[[s]] vbPn[ty, n, B[[s]]], {s, Length[B]}]]];
a2pass[j_, nv_, g_] := Module[{ty = vbC[j]["type"], bs = vbC[j]["betas"], pr, rep, G},
   pr = vbPair[g, #] & /@ bs; G = a2["Gamma"][Switch[ty, "A1", "G1", "A2", "G2", "A3", "G3", "A4", "G4"]];
   rep = If[ty === "A1", {Global`bb -> pr[[1]]}, Thread[{Global`aa, Global`bb, Global`cc, Global`dd}[[1 ;; Length[pr]]] -> pr]];
   Expand[Together[(Switch[ty, "A1", a2["A1"]["passRoot"], "A2", If[EvenQ[nv], a2["A2"]["passRootEven"], a2["A2"]["passRootOdd"]],
         "A3", a2["A3"]["passRootMod3"][[Mod[nv, 3] + 1]], "A4", a2["A4"]["passRoot"]] /. rep /. Global`n -> nv)/G]]];
Print["  a2 A4 keys: ", Keys[a2["A4"]]];
Do[Module[{bad = 0, tot = 0},
   Do[tot++; If[idChartValue[j, nn, g] =!= a2pass[j, nn, g], bad++], {g, pos}, {nn, -6, 25}];
   chk["corner " <> vbC[j]["name"] <> " (" <> vbC[j]["type"] <> "): my value sum_s c_s P_n[v_s] (c by LinearSolve, P_n from a2's data) equals a2's passRoot closed form for all 120 positive roots and gaps n = -6..25 (" <> ToString[tot] <> " cases, " <> ToString[bad] <> " differ)", bad == 0 && tot == 3840]],
  {j, {7, 3, 4, 2}}];
(* control: A4 values on the gap-0 sheets *)
vbAlt = <|"A4gap0Sheets" -> True|>;
ctrlBad = Count[Table[idChartValue[2, nn, g] === a2pass[2, nn, g], {g, pos}, {nn, 1, 3}], False, 2];
vbAlt = <||>;
ctrl["the comparison detects A4 values taken on the gap-0 sheets in the gaps 1..3 (" <> ToString[ctrlBad] <> " of 360 differ)", ctrlBad > 0];
(* sheet sums: P_n summed over the labels of a corner vanishes (adding a constant to c changes no value) *)
chk["sheet sums: sum over the bottom labels of P_n = 0 for A1..A4, n = -10..30",
  AllTrue[Flatten[Table[Expand[Sum[vbPn[ty, nn, lab], {lab, If[ty === "A1", {"L", "s"}, Range[Switch[ty, "A2", 3, "A3", 4, "A4", 5]]]}]] === 0, {ty, {"A1", "A2", "A3", "A4"}}, {nn, -10, 30}]], TrueQ]];
(* relabellings: bijective onto the top labels, exact periods *)
relab[ty_, nn_] := Table[vbRho[ty, nn, lab], {lab, If[ty === "A1", {"L", "s"}, Range[Switch[ty, "A2", 3, "A3", 4, "A4", 5]]]}];
chk["rho_n is a bijection onto the top labels for A1..A4, n = -10..40",
  AllTrue[Flatten[Table[Sort[relab[ty, nn]] === Sort[relab[ty, 0]], {ty, {"A1", "A2", "A3", "A4"}}, {nn, -10, 40}]], TrueQ]];
pers = Table[SelectFirst[Range[40], Function[p, AllTrue[Range[-10, 30], Function[nn, relab[ty, nn + p] === relab[ty, nn]]]]], {ty, {"A1", "A2", "A3", "A4"}}];
Print["  relabelling periods (A1, A2, A3, A4): ", pers];
chk["the relabelling periods are exactly 2, 6, 12, 20 (no smaller period)", pers === {2, 6, 12, 20}];
chk["P_{n+per}/q^{2 per} = P_n with the sheet periods 2, 2, 3, 4 (A1 trivially 1)",
  AllTrue[Flatten[Table[Expand[vbPn[ty, nn + per, lab] q^(-2 per) - vbPn[ty, nn, lab]] === 0,
     {tp, {{"A2", 2}, {"A3", 3}, {"A4", 4}}}, {ty, {tp[[1]]}}, {per, {tp[[2]]}}, {nn, -5, 25}, {lab, Range[Switch[ty, "A2", 3, "A3", 4, "A4", 5]]}]], TrueQ]];
Print["  K factors (units G): ", vbK, "   Kin: ", vbKin];
chk["K and K^in from a2: A4 K = q^4 - q^-4, K^in = q^4 + q^2 + 1 + q^-2 + q^-4; A3 q^4 - q^-2, q^4 + q^2 + 1 + q^-2; A2 q^2 - q^-2, q^2 + 1 + q^-2; A1 q^2 - 1, q^2 + 1",
  Expand[{vbK["A4"] - (q^4 - q^-4), vbKin["A4"] - (q^4 + q^2 + 1 + q^-2 + q^-4), vbK["A3"] - (q^4 - q^-2), vbKin["A3"] - (q^4 + q^2 + 1 + q^-2),
     vbK["A2"] - (q^2 - q^-2), vbKin["A2"] - (q^2 + 1 + q^-2), vbK["A1"] - (q^2 - 1), vbKin["A1"] - (q^2 + 1)}] === ConstantArray[0, 8]];
(* the A4 one-form coefficients by LinearSolve equal a2's closed form cA4 for all 120 roots *)
cA4[g_] := Module[{aa = vbPair[g, UnitVector[8, 7]], bb = vbPair[g, UnitVector[8, 6]], cc = vbPair[g, UnitVector[8, 5]], dd = vbPair[g, UnitVector[8, 4]]},
   {(4 aa + 3 bb + 2 cc + dd)/5, (-aa + 3 bb + 2 cc + dd)/5, (-aa - 2 bb + 2 cc + dd)/5, (-aa - 2 bb - 3 cc + dd)/5, -(aa + 2 bb + 3 cc + 4 dd)/5}];
chk["the coefficients by LinearSolve at p7 equal a2's closed form cA4 for all 120 positive roots", AllTrue[pos, vbCoef[2, #] === cA4[#] &]];

section["S2 the canonical charts, derived from the identification rule and T = rho_0(B)"];
Do[If[vbC[j]["type"] =!= "C", Print["  ", StringPadRight[vbC[j]["name"], 6], " bottom ", vbChart[j][[1]], "  top ", vbChart[j][[2]]]], {j, 9}];
b1M = Global`pkgGet[lr8 <> "/b1/e8-M.m"]; b2M = Global`pkgGet[lr8 <> "/b2/e8-M.m"];
chk["the derived charts equal b1's recorded charts (e8-M.m 'charts') at all seven corners",
  AllTrue[Select[Range[9], vbC[#]["type"] =!= "C" &], vbChart[#] === b1M["charts"][vbC[#]["name"]] &]];
chk["gap-0 passage is the identity on the canonical positions (sigma_0 = id) at every corner", AllTrue[Select[Range[9], vbC[#]["type"] =!= "C" &], vbSigma[#, 0] === Range[Length[vbChart[#][[1]]]] &]];
chk["every slot map sigma_n (n = -10..40) is a permutation at every corner", AllTrue[Flatten[Table[Sort[vbSigma[j, nn]] === Range[Length[vbChart[j][[1]]]], {j, Select[Range[9], vbC[#]["type"] =!= "C" &]}, {nn, -10, 40}]], TrueQ]];
(* transport by reflections: up then down returns the root, for all 240 roots, all corners, n = -10..30 *)
allRoots = Join[pos, -pos];
vbErr = 0;
invOK = AllTrue[Flatten[Table[Module[{u = vbUp[j, nn, g]}, vbDown[j, nn, u[[2]]][[2]] === g && MemberQ[allRoots, u[[2]]]], {j, Select[Range[9], vbC[#]["type"] =!= "C" &]}, {nn, -10, 30}, {g, allRoots}]], TrueQ];
chk["transport (reduced words of reflections): roots go to roots, down o up = id, coefficient check at every step (240 roots x 41 gaps x 7 corners; internal errors " <> ToString[vbErr] <> ")", invOK && vbErr == 0];

section["S3 the skeleton from the defdata (bend lists, ref table) at t = 10, 15, 20"];
strip[ev_] := KeyDrop[ev, {"x", "margin", "insideStart", "nBelow"}];
sk = Table[Module[{L = refAt[tt], Nj, sks},
    Nj = vbN[L]; sks = skelAt[L, Nj];
    <|"t" -> tt, "N" -> Nj, "Ndev" -> Max[vbNdev[L][[2 ;; 8]]], "NdevC" -> Max[vbNdev[L][[{1, 9}]]], "geo" -> sks[[All, "geo"]], "flag" -> sks[[All, "flag"]], "info" -> sks[[All, "info"]]|>], {tt, {10, 15, 20}}];
Do[Print["  t = ", s["t"], ": N = ", s["N"], ", deviation from an integer (arm corners) ", ScientificForm[N[s["Ndev"]], 3], ", (C) ", ScientificForm[N[s["NdevC"]], 3]], {s, sk}];
chk["the lift offsets re-derived from the ref table are a1's N_b (0,8,7,7,7,8,7,7,7) at t = 10, 15, 20, deviations < 1e-2 and decreasing",
  AllTrue[sk, #["N"] == Table[vbC[j]["Nb"], {j, 9}] == {0, 8, 7, 7, 7, 8, 7, 7, 7} && #["Ndev"] < 10^-2 &] && OrderedQ[Reverse[#["Ndev"] & /@ sk]]];
chk["at every vertex the events read off the arc equal those of the side-flag rule (t = 10, 15, 20)", AllTrue[sk, Map[strip, #["geo"], {2}] === Map[strip, #["flag"], {2}] &]];
chk["the event skeleton is the same at t = 10, 15, 20", Length[Union[Map[strip, #["geo"], {2}] & /@ sk]] == 1];
evs = sk[[1]]["geo"];
counts = <|"events" -> Total[Length /@ evs], "starts" -> 9, "crossings" -> Count[Flatten[evs], e_Association /; e["type"] === "pass" && e["vtype"] === "X"],
   "Uturns" -> Count[Flatten[evs], e_Association /; e["type"] === "pass" && e["vtype"] === "U1"], "passes" -> Count[Flatten[evs], e_Association /; e["type"] === "pass" && e["vtype"] === "P"],
   "Cturns" -> Count[Flatten[evs], e_Association /; e["type"] === "Cturn"], "hairpins" -> Count[Flatten[evs], e_Association /; e["type"] === "Cturn" && e["hairpin"]],
   "CcrossInsideStart" -> Count[Flatten[evs], e_Association /; e["type"] === "Ccross" && TrueQ[e["insideStart"]]], "CcrossOther" -> Count[Flatten[evs], e_Association /; e["type"] === "Ccross" && ! TrueQ[e["insideStart"]]]|>;
Print["  counts: ", counts];
chk["counts: 582 crossings, 54 U-turns, 119 passes, 56 C-turns (8 hairpins), 874 events (with the C-level crossing inside the start of T_6 counted separately: 1); no other C-level crossing",
  counts["crossings"] == 582 && counts["Uturns"] == 54 && counts["passes"] == 119 && counts["Cturns"] == 56 && counts["hairpins"] == 8 &&
   counts["CcrossInsideStart"] == 1 && counts["CcrossOther"] == 0 && counts["events"] - counts["CcrossInsideStart"] == 874];
chk["all 56 C-turns are counterclockwise (side +1) and at lifts of C+ (tracker index 1)", AllTrue[Select[Flatten[evs], #["type"] === "Cturn" &], #["side"] == 1 && #["j"] == 1 &]];
minMargin = Min[Cases[Flatten[Table[s["geo"], {s, sk}]], e_Association /; KeyExistsQ[e, "margin"] :> e["margin"]]];
Print["  smallest crossing margin over t = 10, 15, 20 (Im ell, of 2 pi): ", N[minMargin, 4]];
minTurn = Min[Cases[Flatten[Table[s["info"], {s, sk}]], e_Association :> e["turnTimesSide"]]];
Print["  smallest turn x side over the vertices: ", N[minTurn, 4]];
chk["every bend is taut at t = 10, 15, 20 (turn x side > 0)", minTurn > 0];

section["S4 my rows, the sign, the final roots"];
vbErr = 0;
runs = runAll[evs];
myRows = rowsOf[runs];
Do[Print["  ", StringPadRight[labs[[b]], 3], " C ", InputForm[myRows[[b, 1 ;; 7]]], " c+ ", InputForm[myRows[[b, 8]]], " c- ", InputForm[myRows[[b, 9]]], " end ", runs[[b]]["gEnd"]], {b, 9}];
chk["no internal error in the run (coefficient checks of the transport, inversions, C-level)", vbErr == 0];
chk["with eps = +1 every final root has alpha_3-coefficient +dim(b) (tail coefficient +dim(b)/30): eps_b = +1 for all nine", AllTrue[Range[9], runs[[#]]["gEnd"][[3]] == dimOf[labs[[#]]] &]];
chk["the final roots are roots; string 6 ends on the highest root (2,4,6,5,4,3,2,3)", AllTrue[runs, MemberQ[allRoots, #["gEnd"]] &] && runs[[9]]["gEnd"] === {2, 4, 6, 5, 4, 3, 2, 3}];
chk["all entries are integer Laurent polynomials in q", AllTrue[Flatten[myRows], Function[x, PolynomialQ[Expand[x q^40], q] && AllTrue[CoefficientList[Expand[x q^40], q], IntegerQ]]]];

section["S5 (task 1) b1 vs b2 vs this engine, exactly"];
b1B = Global`pkgGet[lr8 <> "/b1/data/b1-book.m"]; b2B = Global`pkgGet[lr8 <> "/b2/data/b2-book.m"];
zeroQ[x_] := AllTrue[Flatten[{Expand[x]}], # === 0 &];   (* run 1 tested Expand[matrix] === 0, which is False for a zero matrix: a bug of the check *)
chk["b1 and b2: M(h) equal entry by entry exactly (81 entries, Together[M1 - M2] = 0)", Dimensions[b1M["M"]] == {9, 9} && AllTrue[Flatten[Together[b1M["M"] - b2M["M"]]], # === 0 &]];
chk["b1 and b2: C (63), cPlus, cMinus, W, R equal exactly", zeroQ[b1M["C"] - b2M["C"]] && zeroQ[b1M["cPlus"] - b2M["cPlus"]] && zeroQ[b1M["cMinus"] - b2M["cMinus"]] && zeroQ[b1M["W"] - b2M["W"]] && zeroQ[b1M["R"] - b2M["R"]]];
chk["b1 and b2: eps and the final roots equal", Values[b1M["eps"]] === Values[b2M["eps"]] && Values[b1M["finalRoots"]] === Values[b2M["finalRoots"]] && b1M["labels"] === b2M["rows"] && b1M["columns"] === b2M["columns"]];
myM = Mof[myRows];
chk["this engine vs b1 and b2: C, cPlus, cMinus equal exactly", zeroQ[myRows[[All, 1 ;; 7]] - b1M["C"]] && zeroQ[myRows[[All, 8]] - b1M["cPlus"]] && zeroQ[myRows[[All, 9]] - b1M["cMinus"]] && zeroQ[myRows[[All, 1 ;; 7]] - b2M["C"]]];
chk["this engine vs b1 and b2: M(h) equal entry by entry exactly (81 entries each)", AllTrue[Flatten[Together[myM - b1M["M"]]], # === 0 &] && AllTrue[Flatten[Together[myM - b2M["M"]]], # === 0 &]];
chk["this engine's final roots = b1's = b2's", Table[runs[[b]]["gEnd"], {b, 9}] === Values[b1M["finalRoots"]]];
(* event lists *)
normMine[e_] := If[StringStartsQ[e[[1]], "start"], {e[[1]], e[[2]], e[[3]], "", None, Expand[e[[4]]], e[[5]]}, {e[[1]], e[[2]], e[[3]], e[[4]], e[[5]], Expand[e[[6]]], e[[7]]}];
normB1[e_] := If[StringStartsQ[e[[1]], "start"], {e[[1]], e[[2]], e[[3]], "", None, Expand[e[[5]] e[[6]]], e[[7]]},
   {e[[1]] /. {"cross" -> "crossing", "Cturn(hairpin)" -> "Cturn"}, e[[2]], e[[3]], If[StringStartsQ[e[[1]], "Cturn"], "", e[[4]]], e[[5]], Expand[e[[6]]], e[[7]]}];
normB2[e_] := If[StringStartsQ[e["type"], "start"], {e["type"], e["corner"], e["n"], "", None, Expand[e["value"]], e["after"]},
   {e["type"], e["corner"], e["n"], If[e["type"] === "Cturn", "", e["dir"]], e["before"], Expand[e["value"]], e["after"]}];
evMine = Table[normMine /@ runs[[b]]["log"], {b, 9}];
evB1 = Table[normB1 /@ b1B["events"][labs[[b]]], {b, 9}];
evB2 = Table[normB2 /@ (labs[[b]] /. b2B["events"]), {b, 9}];
Print["  event counts mine / b1 / b2: ", Length /@ evMine, " / ", Length /@ evB1, " / ", Length /@ evB2];
Print["  types mine ", Union[Flatten[evMine[[All, All, 1]]]], " b1 ", Union[Flatten[evB1[[All, All, 1]]]], " b2 ", Union[Flatten[evB2[[All, All, 1]]]]];
firstDiff[x_, y_] := Module[{p = SelectFirst[Range[Min[Length[x], Length[y]]], x[[#]] =!= y[[#]] &]}, If[MissingQ[p], If[Length[x] == Length[y], None, {"length", Length[x], Length[y]}], {p, x[[p]], y[[p]]}]];
Do[Module[{d12 = firstDiff[evB1[[b]], evB2[[b]]], d1m = firstDiff[evMine[[b]], evB1[[b]]]}, If[d12 =!= None, Print["  b1/b2 label ", labs[[b]], " first difference ", d12]];
   If[d1m =!= None, Print["  mine/b1 label ", labs[[b]], " first difference ", d1m]]], {b, 9}];
chk["b1 and b2: the 874 events agree one by one (type, corner, gap or lift, direction, root before, value, root after) for all nine strings", evB1 === evB2 && Total[Length /@ evB1] == 874];
chk["this engine and b1 (hence b2): the 874 events agree one by one", evMine === evB1];
ctrl["the entrywise comparison of M detects b2's M with one entry (label 4, column E6&E7) multiplied by q^2",
  ! AllTrue[Flatten[Together[b1M["M"] - ReplacePart[b2M["M"], {6, 5} -> q^2 b2M["M"][[6, 5]]]]], # === 0 &]];
ctrl["the event comparison detects one altered value (b2, string 4, event 20, value + q^2)", evB1 =!= ReplacePart[evB2, {6, 20, 6} -> Expand[evB2[[6, 20, 6]] + q^2]]];
ctrl["the event comparison detects one altered root after an event (b2, string 3', event 50, root after + alpha8)", evB1 =!= ReplacePart[evB2, {5, 50, 7} -> evB2[[5, 50, 7]] + UnitVector[8, 8]]];

section["S6 (task 2) R(q) M(h) = A^{-1}_pred(h) with this engine's rows"];
structAC = Table[Join[Table[LP[[p, k]] Gcol[[p]]/zz, {p, 7}], {(2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz, LW[[k]]}], {k, 9}];
chk["e8lg-k2's AinvClosed has the column structure LP[[p,k]] G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k (81 entries, exact)", AllTrue[Flatten[Together[AC - structAC]], # === 0 &]];
ld = laurentDiff[myRows]; nEq = Count[Flatten[ld], 0];
chk["81 Laurent identities in Z[i][q^+-1] (63 point, 9 W, 9 R): " <> ToString[nEq] <> " of 81", nEq == 81];
RM = Rq . myM;
merDiff = Simplify[(RM - AC) /. {zz -> 2/hh, q -> Exp[I Pi hh]}];
nMer = Count[Flatten[merDiff], 0];
chk["R(q) M(h) - A^{-1}_pred(h) simplifies to 0 in all 81 entries (q = e^{i pi h}, z = 2/h, Gamma factors, H_{-1-h}): " <> ToString[nMer] <> " of 81", nMer == 81];
rowsTarget = Simplify[Inverse[Rq] . Table[Join[Table[LP[[p, k]], {p, 7}], {LW[[k]], LR[[k]]}], {k, 9}]];
chk["equivalently my (C | W, R) rows = R(q)^{-1} (LP^T | LW, LR) row by row (81 entries)", AllTrue[Flatten[Together[cwr[myRows] - rowsTarget]], # === 0 &]];
hTest = {-1/50 - I, -3/10 + I/5, -37/100 + 81 I/100, -123/100 - 2 I/5, -271/100 + 13 I/10};
devAt[Mx_] := Max[Table[Module[{hp = SetPrecision[h, 40], sub, A, B}, sub = {hh -> hp, zz -> 2/hp, q -> Exp[I Pi hp]};
     A = N[(Rq . Mx) /. sub, 40]; B = N[AC /. sub, 40]; Max[Abs[Flatten[A - B]]/(Abs[Flatten[A]] + Abs[Flatten[B]] + 10^-60)]], {h, hTest}]];
dev0 = devAt[myM];
Print["  numerical: max entrywise relative deviation at five h (40 digits) = ", ScientificForm[N[dev0], 3]];
chk["numerically at five h (40 digits) every entry agrees to 1e-30 relative", dev0 < 10^-30];
devSw = devAt[myM[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]]];
ctrl["the numerical test detects the rows of 2 and 2' exchanged (deviation " <> ToString[ScientificForm[N[devSw], 3]] <> ")", devSw > 10^-3];
ctrl["the Laurent test detects the rows of 4 and 4' exchanged (" <> ToString[nBadOf[myRows[[{1, 2, 3, 4, 5, 7, 6, 8, 9}]]]] <> " of 81 fail)", nBadOf[myRows[[{1, 2, 3, 4, 5, 7, 6, 8, 9}]]] > 0];

Global`pkgPut[<|"note" -> "agent v-book (lr8 phase 3, V-c), vb-book.wls: the third implementation of the E8 bookkeeping. rows = {C (7 point columns, units G_p kappa_p^h), c+, c-} per label in R's column order; finalRoots; events (normalised: type, corner, gap or lift, direction, root before, value, root after); N; counts; flags.",
   "labels" -> labs, "rows" -> myRows, "finalRoots" -> Table[runs[[b]]["gEnd"], {b, 9}], "events" -> evMine, "N" -> sk[[1]]["N"], "counts" -> counts,
   "laurentOK" -> nEq, "merOK" -> nMer, "numDev" -> dev0, "charts" -> Association[Table[vbC[j]["name"] -> vbChart[j], {j, Select[Range[9], vbC[#]["type"] =!= "C" &]}]],
   "minMargin" -> minMargin, "minTurn" -> minTurn|>, FileNameJoin[{outDir, "vb-book.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
