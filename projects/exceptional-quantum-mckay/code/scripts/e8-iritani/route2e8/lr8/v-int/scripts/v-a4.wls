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
(* v-a4.wls -- lr8 agent v-int, task V-a (1): an INDEPENDENT numerical re-derivation of the corner integrals of the E8 corners, above all the
   new A4 corner p7 (model v^5 - v^4 + lambda = 0), compared with a2's closed forms (LR8/a2/e8-corner-integrals.m, sha256 50b75013...).
   METHOD (not a2's): a2 integrates the definitions in the lambda-plane after NSolve root selection.  Here the model
   lambda = (-1)^n v^n (1 - v), i.e. v^{n+1} - v^n + (-1)^n lambda = 0 (n = 1, 2, 3, 4), is integrated on lines ell = u + i theta of the log-plane;
   the root is continued by Newton from Gauss node to Gauss node, the integrand is e^{h ell} dlog x/du, and the two infinite ends are added
   EXACTLY from Lagrange-inversion Puiseux series (exact rational coefficients), as finite parts (bottom continued from Re h > 0, top from Re h < 0):
     small bottom labels: x = mu (1 - x)^{-1/n}, mu^n = (-1)^n lambda, log(x/mu) = sum_k a_k mu^k, a_k = (1/(n k)) Binomial[k - 1 + k/n, k - 1];
     bottom v1:           x = 1 + z, z = (-1)^{n+1} lambda (1 + z)^{-n}, log x = sum_k b_k ((-1)^{n+1} lambda)^k, b_k = (1/k) Binomial[-n k - 1, k - 1];
     top labels:          x = nu (1 - 1/x)^{-1/(n+1)}, nu^{n+1} = (-1)^{n+1} lambda, log(x/nu) = sum_k c_k nu^-k,
                          c_k = (1/((n+1) k)) (-1)^{k-1} Binomial[k/(n+1) - 1, k - 1].
   The labels are DEFINED from these series (a2's REPORT section 2): for n even mu_j = e^{(ell + 2 pi i j)/n}, for n odd e^{(ell + i pi (2j+1))/n};
   top nu_k = e^{(ell + 2 pi i k)/(n+1)} (n odd), e^{(ell + i pi (2k+1))/(n+1)} (n even).  No relabelling rule of a2 is used by the integrator:
   the top label reached is found by comparing the continued root with the n+1 top series.  The one-form of every positive root of E8 is
   derived here from the Cartan pairing (<gamma, dX'> = sum_k (gamma, alpha_k) dlog w_k, w's in terms of the arm roots), not read from a2.
   Engine adapted from the E7 verifier's v-a3.wls (P/work/route2e7/lr7/v/v-a3.wls), generalised to n = 4; nothing of a2's code is used.
   Sections: S0 inputs and series; S1 A4 P_n[v1..v5], n = 0..19, relabelling; S2 K_A4, K_A4^in; S3 A4 relations, hairpins, passages of all 120
   positive roots; S4 A3 at E6&E7 (n = 0..11, K, K^in, passages of the E8 roots); S5 A1, A2 regression; S6 detection of altered closed forms
   (one Gamma factor, one relabelling, one label swap in a2's file) -- the comparison must flag each.  Tolerance 1e-30 (fixed in advance). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
sha[f_] := ToLowerCase[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64]];
lr8 = (Global`pkgVSP <> "/lr8");
proj = Global`pkgVProj;
Print["v-a4.wls  ", DateString[]];
P = 60; KT = 120;
SetAttributes[withP, HoldRest]; withP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
NG = 40; gl = Module[{r = NIntegrate`GaussRuleData[NG, P + 10]}, {r[[1]], r[[2]]}];

section["S0 inputs (sha256) and the Puiseux series"];
fA2 = lr8 <> "/a2/e8-corner-integrals.m"; fGD = proj <> "/scripts/data/e8/e8-group-data.m";
chk["a2's deliverable e8-corner-integrals.m has sha256 50b75013...", sha[fA2] == "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2"];
chk["E8 group data e8-group-data.m has sha256 4a106673...", sha[fGD] == "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
a2d = Block[{$Context = "aTwo`", $ContextPath = {"System`"}}, Global`pkgGet[fA2]];
gd = Association[Global`pkgGet[fGD]]; Cart = gd["Cart"]; posR = gd["posRoots"];
chk["E8 data: 120 positive roots, Cartan matrix of the project labelling (node 3 trivalent, arms {2,1}, {4,5,6,7}, {8})",
  Length[posR] == 120 && Cart[[3, 2]] == Cart[[3, 4]] == Cart[[3, 8]] == -1 && Count[Cart[[3]], -1] == 3];

aCo[n_, k_] := (1/(n k)) Binomial[k - 1 + k/n, k - 1];
bCo[n_, k_] := (1/k) Binomial[-n k - 1, k - 1];
cCo[n_, k_] := (1/((n + 1) k)) (-1)^(k - 1) Binomial[k/(n + 1) - 1, k - 1];
smallPhi[n_, j_] := If[EvenQ[n], 2 Pi j, Pi (2 j + 1)];
topPsi[n_, k_] := If[OddQ[n], 2 Pi k, Pi (2 k + 1)];
smallSeries[n_, mu_] := mu Exp[Sum[aCo[n, k] mu^k, {k, KT}]];
v1Series[n_, lam_] := Exp[Sum[bCo[n, k] ((-1)^(n + 1) lam)^k, {k, KT}]];
topSeries[n_, nu_] := nu Exp[Sum[cCo[n, k] nu^-k, {k, KT}]];
polyC[n_, lam_] := Join[{1, -1}, ConstantArray[0, n - 1], {(-1)^n lam}];   (* x^{n+1} - x^n + (-1)^n lambda *)
horner[c_, z_] := Fold[#1 z + #2 &, 0, c]; polyD[c_] := Module[{m = Length[c] - 1}, Table[(m - k + 1) c[[k]], {k, 1, m}]];
lamStar[n_] := (-1)^n n^n/(n + 1)^(n + 1);
Module[{ok = True, res = {}},
  withP[P, Do[Module[{ellB = -4 + I/3, ellT = 6 + I/5, lamB, lamT, xs, xv, xt},
      lamB = Exp[SetPrecision[ellB, P]] Abs[lamStar[n]]; lamT = Exp[SetPrecision[ellT, P]] Abs[lamStar[n]];
      xs = Table[smallSeries[n, Exp[(Log[lamB] + I smallPhi[n, j])/n]], {j, 0, n - 1}];
      xv = v1Series[n, lamB];
      xt = Table[topSeries[n, Exp[(Log[lamT] + I topPsi[n, k])/(n + 1)]], {k, 0, n}];
      AppendTo[res, {n, Max[Abs[horner[polyC[n, lamB], #] & /@ Join[xs, {xv}]]], Max[Abs[horner[polyC[n, lamT], #] & /@ xt]],
         Length[Union[Round[10^8 Join[xs, {xv}]]]] == n + 1, Length[Union[Round[10^8 xt]]] == n + 1}]], {n, 1, 4}]];
  Print["  {n, max residual bottom (n small + v1), top (n+1), bottom distinct, top distinct}: ", {#[[1]], e2[#[[2]]], e2[#[[3]]], #[[4]], #[[5]]} & /@ res];
  chk["the exact Puiseux series give n+1 distinct roots of v^{n+1} - v^n + (-1)^n lambda at the bottom and n+1 at the top, residual < 1e-45 (n = 1..4) at the junctions u1 = log|lambdaStar| - 4, u2 = log|lambdaStar| + 6 used by the engine (run 1 sampled the top at +3, where the n = 4 series ratio e^{-3/5} leaves 1e-34 after 120 terms)",
   AllTrue[res, #[[2]] < 10^-45 && #[[3]] < 10^-45 && #[[4]] && #[[5]] &]]];
chk["the A4 critical value: the double root of v^5 - v^4 + lambda is 4/5 at lambda = 256/3125, and lamStar[n] = 4/27, -27/256, 256/3125 for n = 2, 3, 4 (exact)",
  Module[{v}, Resultant[v^5 - v^4 + 256/3125, 5 v^4 - 4 v^3, v] == 0 && (v^5 - v^4 + 256/3125 /. v -> 4/5) == 0 && lamStar /@ {1, 2, 3, 4} == {-1/4, 4/27, -27/256, 256/3125}]];

(* ---------------------------------------------------------------- the engine ---------------------------------------------------------------- *)
newton[c_, z0_] := Module[{z = z0, dz, cd = polyD[c], it = 0}, While[it < 60, dz = horner[c, z]/horner[cd, z]; z -= dz; it++; If[Abs[dz] < 10^-(P - 4) Abs[z], Break[]]]; z];
dxduOf[n_, lam_, x_] := -((-1)^n lam)/horner[polyD[polyC[n, lam]], x];
lineInt[n_, theta_, u1_, u2_, x0_, hs_, nPan_] := Module[{x = x0, uPrev = u1, acc = Table[0, {Length[hs]}], du = (u2 - u1)/nPan, a, uN, ell, lam},
   Do[a = u1 + (ip - 1) du;
    Do[uN = a + du gl[[1, k]]; ell = uN + I theta; lam = Exp[ell];
     Do[Module[{us = uPrev + (uN - uPrev) s/4}, x = newton[polyC[n, Exp[us + I theta]], x]], {s, 4}];
     acc += du gl[[2, k]] Exp[hs ell] dxduOf[n, lam, x]/x; uPrev = uN, {k, NG}], {ip, nPan}];
   x = Module[{xx = x}, Do[xx = newton[polyC[n, Exp[uPrev + (u2 - uPrev) s/4 + I theta]], xx], {s, 4}]; xx];
   {acc, x}];
tailSmall[n_, ell1_, phi_, hs_] := Table[Exp[h ell1] (1/n)/h + Sum[aCo[n, k] (k/n) Exp[I k phi/n] Exp[(h + k/n) ell1]/(h + k/n), {k, KT}], {h, hs}];
tailV1[n_, ell1_, hs_] := Table[Sum[bCo[n, k] k ((-1)^(n + 1))^k Exp[(h + k) ell1]/(h + k), {k, KT}], {h, hs}];
tailTop[n_, ell2_, psi_, hs_] := Table[-Exp[h ell2] (1/(n + 1))/h + Sum[cCo[n, k] (-k/(n + 1)) Exp[-I k psi/(n + 1)] (-Exp[(h - k/(n + 1)) ell2]/(h - k/(n + 1))), {k, KT}], {h, hs}];
topLabelOf[n_, ell2_, x_] := Module[{cands = Table[topSeries[n, Exp[(ell2 + I topPsi[n, k])/(n + 1)]], {k, 0, n}], o},
   o = Ordering[Abs[cands - x]]; If[Abs[cands[[o[[1]]]] - x] > 10^-30 || Abs[cands[[o[[2]]]] - x] < 10^-3, -99, o[[1]] - 1]];   (* -99: ambiguous *)
(* P_n[x] for all bottom labels of the gap with centre line Im ell = theta: v1 and the n small labels; returns {values per label, top labels} *)
gapLine[n_, theta_, hs_, nPan_] := Module[{u1 = Log[SetPrecision[Abs[lamStar[n]], P]] - 4, u2 = Log[SetPrecision[Abs[lamStar[n]], P]] + 6, ell1, ell2, out = {}, tops = {}},
   ell1 = u1 + I theta; ell2 = u2 + I theta;
   Module[{x0 = v1Series[n, Exp[ell1]], li, top},
    li = lineInt[n, theta, u1, u2, x0, hs, nPan]; top = topLabelOf[n, ell2, li[[2]]];
    AppendTo[out, li[[1]] + tailTop[n, ell2, topPsi[n, Max[top, 0]], hs] + tailV1[n, ell1, hs]]; AppendTo[tops, top]];
   Do[Module[{x0 = smallSeries[n, Exp[(ell1 + I smallPhi[n, j])/n]], li, top},
     li = lineInt[n, theta, u1, u2, x0, hs, nPan]; top = topLabelOf[n, ell2, li[[2]]];
     AppendTo[out, li[[1]] + tailTop[n, ell2, topPsi[n, Max[top, 0]], hs] + tailSmall[n, ell1, smallPhi[n, j], hs]]; AppendTo[tops, top]], {j, 0, n - 1}];
   {out, tops}];
(* K and K^in of the A_n model from their definitions: lambda = lamStar s on the line Im ell = thetaK (thetaK = 0 for n even, pi for n odd: the
   canonical lift 0); va = the root from the double root with Im va > 0 (outward), resp. with the larger real part (inward). *)
vStar[n_] := n/(n + 1); kap[n_] := (-1)^n (-n vStar[n]^(n - 2)/2);   (* lambda - lamStar = kap (v - vStar)^2 + .. *)
KandKin[n_, hs_] := Module[{thK = If[EvenQ[n], 0, Pi], uS = Log[SetPrecision[Abs[lamStar[n]], P]], w1 = SetPrecision[1/2, P], Kv, Kinv, tops, mA, mB},
   (* outward: u = uS + w^2 *)
   Kv = Module[{acc = Table[0, {Length[hs]}], xa, xb, wPrev = 0, wN, ell, lam, li1, li2, u3 = uS + 6, t1, t2},
     Do[wN = w1 gl[[1, k]]; ell = uS + wN^2 + I thK; lam = Exp[ell];
      If[k == 1, Module[{d = Sqrt[(lam - lamStar[n])/kap[n]]}, xa = newton[polyC[n, lam], vStar[n] + d]; xb = newton[polyC[n, lam], vStar[n] - d]; If[Im[xa] < 0, {xa, xb} = {xb, xa}]],
       Do[Module[{ws = wPrev + (wN - wPrev) s/4}, xa = newton[polyC[n, Exp[uS + ws^2 + I thK]], xa]; xb = newton[polyC[n, Exp[uS + ws^2 + I thK]], xb]], {s, 4}]];
      acc += w1 gl[[2, k]] Exp[hs ell] (dxduOf[n, lam, xa]/xa - dxduOf[n, lam, xb]/xb) 2 wN; wPrev = wN, {k, NG}];
     Do[Module[{ws = wPrev + (w1 - wPrev) s/4}, xa = newton[polyC[n, Exp[uS + ws^2 + I thK]], xa]; xb = newton[polyC[n, Exp[uS + ws^2 + I thK]], xb]], {s, 4}];
     li1 = lineInt[n, thK, uS + w1^2, u3, xa, hs, 10]; li2 = lineInt[n, thK, uS + w1^2, u3, xb, hs, 10];
     t1 = topLabelOf[n, u3 + I thK, li1[[2]]]; t2 = topLabelOf[n, u3 + I thK, li2[[2]]]; tops = {t1, t2};
     acc + li1[[1]] - li2[[1]] + tailTop[n, u3 + I thK, topPsi[n, Max[t1, 0]], hs] - tailTop[n, u3 + I thK, topPsi[n, Max[t2, 0]], hs]];
   (* inward: u = uS - w^2, then down to -infinity; va -> v1, vb -> the small label that is real positive on Im ell = thK *)
   Kinv = Module[{acc = Table[0, {Length[hs]}], xa, xb, wPrev = 0, wN, ell, lam, liA, liB, u0 = uS - 6, jPos, tA, tB},
     jPos = SelectFirst[Range[0, n - 1], Abs[Exp[I (thK + smallPhi[n, #])/n] - 1] < 10^-20 &];
     Do[wN = w1 gl[[1, k]]; ell = uS - wN^2 + I thK; lam = Exp[ell];
      If[k == 1, Module[{d = Sqrt[(lam - lamStar[n])/kap[n]]}, xa = newton[polyC[n, lam], vStar[n] + d]; xb = newton[polyC[n, lam], vStar[n] - d]; If[Re[xa] < Re[xb], {xa, xb} = {xb, xa}]],
       Do[Module[{ws = wPrev + (wN - wPrev) s/4}, xa = newton[polyC[n, Exp[uS - ws^2 + I thK]], xa]; xb = newton[polyC[n, Exp[uS - ws^2 + I thK]], xb]], {s, 4}]];
      acc += w1 gl[[2, k]] Exp[hs ell] (dxduOf[n, lam, xa]/xa - dxduOf[n, lam, xb]/xb) (-2 wN); wPrev = wN, {k, NG}];
     Do[Module[{ws = wPrev + (w1 - wPrev) s/4}, xa = newton[polyC[n, Exp[uS - ws^2 + I thK]], xa]; xb = newton[polyC[n, Exp[uS - ws^2 + I thK]], xb]], {s, 4}];
     liA = lineInt[n, thK, u0, uS - w1^2, v1Series[n, Exp[u0 + I thK]], hs, 10];
     liB = lineInt[n, thK, u0, uS - w1^2, smallSeries[n, Exp[(u0 + I thK + I smallPhi[n, jPos])/n]], hs, 10];
     mA = Abs[liA[[2]] - xa]; mB = Abs[liB[[2]] - xb];
     tA = tailV1[n, u0 + I thK, hs]; tB = tailSmall[n, u0 + I thK, smallPhi[n, jPos], hs];
     {acc - (liA[[1]] + tA) + (liB[[1]] + tB), jPos}];
   <|"K" -> Kv, "Kin" -> Kinv[[1]], "tops" -> tops, "jPos" -> Kinv[[2]], "matchA" -> mA, "matchB" -> mB|>];

(* ---------------------------------------------------------------- closed forms (a2) ---------------------------------------------------------------- *)
cf[expr_, h_] := Module[{v = expr /. {aTwo`hh -> SetPrecision[h, 100], aTwo`q -> Exp[I Pi SetPrecision[h, 100]]}}, N[v, 100]];
G[m_][h_] := Gamma[m h] Gamma[-(m + 1) h]/Gamma[-h];
hs = SetPrecision[{-1/50 - I, -3/10 + I/5, -3/20, -2/5 + 7 I/10, -1/8 - 3 I/2, -9/20, -13/100 + 37 I/100}, P];
nh = Length[hs]; qf[h_] := Exp[I Pi h];
Print["  h values: ", N[hs, 4]];
rel[a_, b_] := Module[{d = a - b}, If[d == 0, 10^-Accuracy[d], Abs[d]]/Max[Abs[b], 10^-80]];
absD[x_] := If[x == 0, 10^-Accuracy[x], Abs[x]];   (* run 3: a numerical zero is measured by its accuracy, so a low-accuracy zero cannot pass a 1e-30 test vacuously (run 2 printed the A3 passages as 0) *)
finiteMax[l_] := Module[{f = N[Flatten[l]]}, If[AllTrue[f, NumericQ[#] && Im[#] == 0 && # >= 0 &], Max[f], Infinity]];

section["S1 A4 (corner p7): P_n[v1..v5] on the gap-n centre lines Im ell = pi (2n+1), n = 0..19, and the top labels reached"];
PA4 = Association[]; topA4 = Association[];
withP[P, Do[Module[{g = gapLine[4, Pi (2 n + 1), hs, 16]}, Do[PA4[{n, i}] = g[[1, i]]; topA4[{n, i}] = g[[2, i]], {i, 5}]], {n, 0, 19}]];
Print["  done", tm[]];
dP0 = finiteMax[Table[rel[PA4[{0, i}][[ih]], cf[a2d["A4"]["P0"][{"v1", "v2", "v3", "v4", "v5"}[[i]]], hs[[ih]]]], {i, 5}, {ih, nh}]];
Print["  P_0[v1..v5] against a2's closed forms -(q^4+q^2+1+q^-2) G4, q^4 G4, q^2 G4, G4, q^-2 G4: max relative deviation ", e2[dP0]];
chk["A4: P_0[v1..v5] = (-(q^4+q^2+1+q^-2), q^4, q^2, 1, q^-2) G4 at seven h (to 1e-30)", dP0 < 10^-30];
dPn = finiteMax[Table[rel[PA4[{n, i}][[ih]], cf[a2d["A4"]["PnExpr"] /. {aTwo`n -> n, aTwo`i -> i}, hs[[ih]]]], {n, 0, 19}, {i, 5}, {ih, nh}]];
Print["  P_n[v_i], n = 0..19, against a2's PnExpr (q^{2n} P_0[gap-0 sheet Mod[j+n,4]+2]): max relative deviation ", e2[dPn]];
chk["A4: P_n[v1] = q^{2n} P_0[v1], P_n[v_{j+2}] = q^{2n+4-2Mod[j+n,4]} G4 for n = 0..19, i = 1..5, seven h (to 1e-30)", dPn < 10^-30];
topTab = Table[topA4[{n, i}], {n, 0, 19}, {i, 5}];
Print["  top labels reached (rows n = 0..19, labels v1..v5): ", topTab];
chk["A4: every continued root reaches exactly one top label (no ambiguity) and the five labels of each gap reach five distinct top labels",
  FreeQ[topTab, -99] && AllTrue[topTab, Sort[#] == Range[0, 4] &]];
relabA4 = Table[a2d["A4"]["relabelTopExpr"] /. {aTwo`n -> n, aTwo`i -> i}, {n, 0, 19}, {i, 5}];
chk["A4: the top label reached by the root tracker equals a2's relabelling v1 -> v^(Mod[-n-1,5]), v_{j+2} -> v^(Mod[Mod[j+n,4]-n,5]) for n = 0..19", topTab === relabA4];
chk["A4: the tracked relabelling table, extended by period 20, has period exactly 20 (no proper divisor of 20 is a period of the tracked rows)",
  Module[{per = Select[{1, 2, 4, 5, 10}, Function[p, AllTrue[Range[0, 19 - p], topTab[[# + 1]] == topTab[[# + p + 1]] &]]]}, per === {}]];
ssum = finiteMax[Table[Module[{v = Table[PA4[{n, i}][[ih]], {i, 5}], d}, d = Total[v]; If[d == 0, 10^-Accuracy[d], Abs[d]]/Max[Abs[v]]], {n, 0, 19}, {ih, nh}]];
Print["  max over n, h of |sum_i P_n[v_i]| / max_i |P_n[v_i]| = ", e2[ssum]];
chk["A4: the five sheets sum to 0 in every gap (v1 v2 v3 v4 v5 = -lambda; relative to the largest value, to 1e-30)", ssum < 10^-30];

section["S2 A4: K_A4 and K_A4^in from their definitions (lift 0, real log lambdaStar = log(256/3125))"];
KA4 = withP[P, KandKin[4, hs]];
Print["  outward half (va, vb) ends on the top labels ", KA4["tops"], "; inward: vb is the small label j = ", KA4["jPos"], " (v", KA4["jPos"] + 2, "), match |va - v1| = ", e2[KA4["matchA"]], ", |vb - v_small| = ", e2[KA4["matchB"]], tm[]];
chk["A4: the canonical half-thimble at lift 0 joins the top labels (v^(0), v^(4)) outward and the bottom labels (v1, v2) inward (Kin: va -> v1, vb -> v2 matched to 1e-40)",
  KA4["tops"] == {0, 4} && KA4["jPos"] == 0 && KA4["matchA"] < 10^-40 && KA4["matchB"] < 10^-40];
dK = finiteMax[Table[rel[KA4["K"][[ih]], cf[a2d["A4"]["K"], hs[[ih]]]], {ih, nh}]];
dKin = finiteMax[Table[rel[KA4["Kin"][[ih]], cf[a2d["A4"]["Kin"], hs[[ih]]]], {ih, nh}]];
Print["  K_A4 against (q^4 - q^-4) G4: ", e2[dK], ";  K_A4^in against (q^4+q^2+1+q^-2+q^-4) G4: ", e2[dKin]];
chk["A4: K_A4 = (q^4 - q^-4) G4 at seven h (to 1e-30)", dK < 10^-30];
chk["A4: K_A4^in = (q^4 + q^2 + 1 + q^-2 + q^-4) G4 at seven h (to 1e-30)", dKin < 10^-30];
dKB = finiteMax[Table[{rel[KA4["K"][[ih]], cf[a2d["A4"]["KBeta"]["K"], hs[[ih]]]], rel[KA4["Kin"][[ih]], cf[a2d["A4"]["KBeta"]["Kin"], hs[[ih]]]],
     rel[PA4[{0, 1}][[ih]], cf[a2d["A4"]["P0Beta"]["v1"], hs[[ih]]]]}, {ih, nh}]];
chk["A4: the Beta forms K = (q^-1 - q) B(-5h, 1+h), K^in = B(4h, 1+h), P_0[v1] = q B(-5h, 1+h) of a2's file agree (to 1e-30)", dKB < 10^-30];

section["S3 A4: relations, hairpins, and the passage of every positive root of E8 at p7"];
relA4 = finiteMax[Table[Module[{q = qf[hs[[ih]]], K = KA4["K"][[ih]], Ki = KA4["Kin"][[ih]], p = Table[PA4[{0, i}][[ih]], {i, 5}]},
     {rel[p[[1]] - p[[2]], -(K + Ki)], rel[p[[1]] - p[[5]], q^2 (K - Ki)], rel[(q^2 - 1) p[[1]], -q^2 K],
      Max[Table[rel[PA4[{n + 4, i}][[ih]], q^8 PA4[{n, i}][[ih]]], {n, 0, 15}, {i, 5}]]}], {ih, nh}]];
chk["A4 relations from the numerical values: P0[v1] - P0[v2] = -(K + K^in), P0[v1] - P0[v5] = q^2 (K - K^in), (q^2 - 1) P0[v1] = -q^2 K, P_{n+4} = q^8 P_n (to 1e-30)", relA4 < 10^-30];
hairA4 = finiteMax[Table[Module[{q = qf[hs[[ih]]], K = KA4["K"][[ih]], d, jj},
     d = Table[PA4[{k, i}][[ih]] - PA4[{k - 1, i}][[ih]], {i, 5}]; jj = Mod[-k, 4] + 2;
     Join[{rel[d[[1]], -q^(2 k) K], rel[d[[jj]], q^(2 k) K]}, Table[absD[d[[i]]]/Abs[q^(2 k) K], {i, Complement[Range[2, 5], {jj}]}]]], {k, 1, 19}, {ih, nh}]];
Print["  hairpins k = 1..19: max deviation relative to q^{2k} K: ", e2[hairA4]];
chk["A4 hairpins around o_k: (P_k - P_{k-1})[v1] = -q^{2k} K, = +q^{2k} K on v_{Mod[-k,4]+2}, 0 on the other three small labels (k = 1..19; to 1e-30)", hairA4 < 10^-30];
(* the one-form of gamma at p7, derived here: <gamma, dX'> = sum_k (gamma, alpha_k) dlog w_k; w7 = f1, w6 = f1 f2/Q7, w5 = f1 f2 f3/(..), w4, w3 likewise,
   so the arm part is sum_i C_i dlog f_i with C_i = sum of (gamma, alpha_k) over the arm nodes k at or beyond position i (node 3 included);
   the part anti-invariant under S5 (permutations of f1..f5) is C_i - mean(C). *)
pair[g_, k_] := (g . Cart)[[k]];
cA4mine[g_] := Module[{C = Table[Total[pair[g, #] & /@ Take[{7, 6, 5, 4, 3}, {i, 5}]], {i, 5}]}, C - Mean[C]];
cA4a2[g_] := a2d["A4"]["coeffs"] /. {aTwo`aa -> pair[g, 7], aTwo`bb -> pair[g, 6], aTwo`cc -> pair[g, 5], aTwo`dd -> pair[g, 4]};
chk["A4 one-forms: my coefficients (Cartan pairing, anti-invariant part) equal a2's cA4 for all 120 positive roots (exact)", AllTrue[posR, cA4mine[#] == cA4a2[#] &]];
Print["  distinct (a, b, c, d) at p7 among the positive roots: ", Length[Union[{pair[#, 7], pair[#, 6], pair[#, 5], pair[#, 4]} & /@ posR]]];
passA4 = finiteMax[Table[Module[{c = cA4mine[g], num, ex, sc},
     num = Sum[c[[i]] PA4[{n, i}][[ih]], {i, 5}];
     ex = cf[a2d["A4"]["passRoot"] /. {aTwo`aa -> pair[g, 7], aTwo`bb -> pair[g, 6], aTwo`cc -> pair[g, 5], aTwo`dd -> pair[g, 4], aTwo`n -> n}, hs[[ih]]];
     sc = Abs[qf[hs[[ih]]]^(2 n) G[4][hs[[ih]]]] Max[1, Abs[qf[hs[[ih]]]]^4, Abs[qf[hs[[ih]]]]^-4];
     absD[num - ex]/sc], {g, posR}, {n, 0, 19}, {ih, {1, 2, 5, 6}}]];
Print["  passages (120 roots x n = 0..19 x 4 h): max deviation relative to |q^{2n} G4| max(1, |q|^{+-4}): ", e2[passA4], tm[]];
chk["A4 passage of every positive root of E8 at p7 in the gap n (n = 0..19) equals a2's -q^{2n} G4 sum_j m_{j+1} q^{4-2Mod[j+n,4]} (to 1e-30)", passA4 < 10^-30];

section["S4 A3 at E6&E7 (inside the quintic arm, on (f2..f5)): P_n, n = 0..11, K, K^in, and the passages of the E8 roots"];
PA3 = Association[]; topA3 = Association[];
withP[P, Do[Module[{g = gapLine[3, 2 Pi n, hs, 16]}, Do[PA3[{n, i}] = g[[1, i]]; topA3[{n, i}] = g[[2, i]], {i, 4}]], {n, 0, 11}]];
dA3 = finiteMax[Table[rel[PA3[{n, i}][[ih]], cf[a2d["A3"]["PnExpr"] /. {aTwo`n -> n, aTwo`i -> i}, hs[[ih]]]], {n, 0, 11}, {i, 4}, {ih, nh}]];
Print["  A3 P_n[v_i] (n = 0..11) against a2's PnExpr: ", e2[dA3], tm[]];
chk["A3: P_n[v1..v4] = a2's PnExpr (q^{2n} P_0[sheet]) for n = 0..11, seven h (to 1e-30)", dA3 < 10^-30];
chk["A3: the tracked top labels equal a2's relabelTopExpr for n = 0..11",
  Table[topA3[{n, i}], {n, 0, 11}, {i, 4}] === Table[a2d["A3"]["relabelTopExpr"] /. {aTwo`n -> n, aTwo`i -> i}, {n, 0, 11}, {i, 4}]];
KA3 = withP[P, KandKin[3, hs]];
dKA3 = finiteMax[Table[{rel[KA3["K"][[ih]], cf[a2d["A3"]["K"], hs[[ih]]]], rel[KA3["Kin"][[ih]], cf[a2d["A3"]["Kin"], hs[[ih]]]]}, {ih, nh}]];
Print["  A3: tops ", KA3["tops"], ", inward small label j = ", KA3["jPos"], "; K, K^in against a2: ", e2[dKA3]];
chk["A3: K_A3 = (q^4 - q^-2) G3 and K_A3^in = (q^4+q^2+1+q^-2) G3 (a2's file) at seven h (to 1e-30), inward vb = v4 (j = 2)", dKA3 < 10^-30 && KA3["jPos"] == 2];
cA3mine[g_] := Module[{C = Table[Total[pair[g, #] & /@ Take[{6, 5, 4, 3}, {i, 4}]], {i, 4}]}, C - Mean[C]];
chk["A3 one-forms at E6&E7 (my derivation on f2..f5) equal a2's A3 coeffs with (a,b,c) = (<g,a6>,<g,a5>,<g,a4>) for all 120 roots",
  AllTrue[posR, cA3mine[#] == (a2d["A3"]["coeffs"] /. {aTwo`aa -> pair[#, 6], aTwo`bb -> pair[#, 5], aTwo`cc -> pair[#, 4]}) &]];
passA3 = finiteMax[Table[Module[{c = cA3mine[g], num, ex, sc},
     num = Sum[c[[i]] PA3[{n, i}][[ih]], {i, 4}];
     ex = cf[a2d["A3"]["passRootMod3"][[Mod[n, 3] + 1]] /. {aTwo`aa -> pair[g, 6], aTwo`bb -> pair[g, 5], aTwo`cc -> pair[g, 4], aTwo`n -> n}, hs[[ih]]];
     sc = Abs[qf[hs[[ih]]]^(2 n) G[3][hs[[ih]]]] Max[1, Abs[qf[hs[[ih]]]]^2, Abs[qf[hs[[ih]]]]^-2];
     absD[num - ex]/sc], {g, posR}, {n, 0, 11}, {ih, {1, 2, 5, 6}}]];
Print["  A3 passages of the 120 E8 roots at E6&E7: ", e2[passA3]];
chk["A3 passage of every positive root of E8 at E6&E7 (n = 0..11) equals a2's passRootMod3 (to 1e-30)", passA3 < 10^-30];

section["S5 regression: A2 (p1, E5&E6) and A1 (E2&E1, E4&E5, p8) model integrals against a2's file"];
Module[{res2 = {}, dev2, res1 = {}, dev1, relab2, relab1},
  withP[P, Do[Module[{g = gapLine[2, Pi (2 m + 1), hs, 12]}, AppendTo[res2, {m, g}]], {m, 0, 5}]];
  dev2 = finiteMax[Table[Module[{m = r[[1]], g = r[[2]]},
      Table[rel[g[[1, i]][[ih]], cf[Exp[2 Pi I m aTwo`hh] a2d["A2"]["P0"][If[i == 1, "v1", If[EvenQ[m], {"v2", "v3"}[[i - 1]], {"v3", "v2"}[[i - 1]]]]] /. aTwo`q -> Exp[I Pi aTwo`hh], hs[[ih]]]], {i, 3}, {ih, nh}]], {r, res2}]];
  relab2 = AllTrue[res2, Function[r, r[[2, 2]] == Table[Mod[If[i == 1, 2 - r[[1]], If[EvenQ[r[[1]]], {-r[[1]], 1 - r[[1]]}[[i - 1]], {1 - r[[1]], -r[[1]]}[[i - 1]]]], 3], {i, 3}]]];
  Print["  A2: max relative deviation ", e2[dev2], "; tops ", {#[[1]], #[[2, 2]]} & /@ res2];
  chk["A2: P_m[v1..v3] = q^{2m} P_0[v1, v2/v3 (exchanged for odd m)] of a2's file and the relabelling of a2's file, m = 0..5 (to 1e-30)", dev2 < 10^-30 && relab2];
  withP[P, Do[Module[{g = gapLine[1, 2 Pi m, hs, 12]}, AppendTo[res1, {m, g}]], {m, 0, 3}]];
  dev1 = finiteMax[Table[rel[r[[2, 1, 1]][[ih]], cf[Exp[2 Pi I r[[1]] aTwo`hh] (a2d["A1"]["P0"]["vL"]/2), hs[[ih]]]], {r, res1}, {ih, nh}]];
  relab1 = AllTrue[res1, #[[2, 2, 1]] == Mod[#[[1]], 2] &];
  Print["  A1: P_m[vL] (form dlog v) against q^{2m} P0[vL]/2 of a2's file (P0 there is for dlog(v/(1-v))): ", e2[dev1], "; tops of vL ", {#[[1]], #[[2, 2, 1]]} & /@ res1];
  chk["A1: P_m[vL] = -q^{2m} G1 (dlog v) and vL -> v+ (m even), v- (m odd) (to 1e-30)", dev1 < 10^-30 && relab1]];
KA1 = withP[P, KandKin[1, hs]]; KA2 = withP[P, KandKin[2, hs]];
dK12 = finiteMax[Table[{rel[KA2["K"][[ih]], cf[a2d["A2"]["K"], hs[[ih]]]], rel[KA2["Kin"][[ih]], cf[a2d["A2"]["Kin"], hs[[ih]]]],
     rel[KA1["K"][[ih]], cf[a2d["A1"]["K"], hs[[ih]]]], rel[KA1["Kin"][[ih]], cf[a2d["A1"]["Kin"], hs[[ih]]]]}, {ih, nh}]];
Print["  A2 K, K^in and A1 K, K^in (A1: dlog(v/(1-v)) = dlog(va/vb) on the pair): ", e2[dK12]];
chk["A1, A2: K and K^in of a2's file (A1: (q^2 - 1) G1, (q^2 + 1) G1 for dlog(va/vb); A2: (q^2 - q^-2) G2, (q^2+1+q^-2) G2) (to 1e-30)", dK12 < 10^-30];

section["S6 detection: altered closed forms (one Gamma factor, one relabelling, one label swap, one lift) must be flagged by the same comparisons"];
ctrl["K_A4 compared with (q^4 - q^-4) G3 (one Gamma factor altered: G4 -> G3) is flagged", finiteMax[Table[rel[KA4["K"][[ih]], (qf[hs[[ih]]]^4 - qf[hs[[ih]]]^-4) G[3][hs[[ih]]]], {ih, nh}]] > 10^-10];
ctrl["P_n against PnExpr with Gamma(-5h) replaced by Gamma(-4h) (the Gamma(-(m+1)h) factor altered) is flagged",
  finiteMax[Table[rel[PA4[{n, 2}][[ih]], cf[(a2d["A4"]["PnExpr"] /. {aTwo`n -> n, aTwo`i -> 2}) Gamma[-4 aTwo`hh]/Gamma[-5 aTwo`hh], hs[[ih]]]], {n, 0, 3}, {ih, nh}]] > 10^-10];
ctrl["a2's top relabelling shifted by one gap (n -> n+1) disagrees with the tracker", Table[a2d["A4"]["relabelTopExpr"] /. {aTwo`n -> n + 1, aTwo`i -> i}, {n, 0, 19}, {i, 5}] =!= topTab];
ctrl["the relabelling v1 -> v^(Mod[-n,5]) (E7 A3 pattern, no -1) disagrees with the tracker", Table[topTab[[n + 1, 1]] == Mod[-n, 5], {n, 0, 19}] =!= ConstantArray[True, 20]];
ctrl["a period-4 sheet map used for the top labels (v_{j+2} -> v^(Mod[j+n,4]+1), no -n) disagrees with the tracker",
  Table[Mod[Mod[i - 2 + n, 4] + 1, 5], {n, 0, 19}, {i, 2, 5}] =!= topTab[[All, 2 ;; 5]]];
ctrl["a2's file with P0[v3] and P0[v4] swapped is flagged by the P_0 comparison",
  finiteMax[Table[rel[PA4[{0, i}][[ih]], cf[a2d["A4"]["P0"][{"v1", "v2", "v4", "v3", "v5"}[[i]]], hs[[ih]]]], {i, 5}, {ih, nh}]] > 10^-10];
ctrl["K_A4 with the lift log lambdaStar + 2 pi i (q^2 times the value) is flagged", finiteMax[Table[rel[KA4["K"][[ih]] qf[hs[[ih]]]^2, cf[a2d["A4"]["K"], hs[[ih]]]], {ih, nh}]] > 10^-10];
ctrl["the A4 passage formula of the gap n+1 used in the gap n (alpha_4: (a,b,c,d) = (0,0,-1,2)) is flagged",
  Module[{g = SelectFirst[posR, # == UnitVector[8, 4] &], c, num, ex}, c = cA4mine[g]; num = Sum[c[[i]] PA4[{0, i}][[2]], {i, 5}];
   ex = cf[(a2d["A4"]["passRoot"] /. {aTwo`aa -> 0, aTwo`bb -> 0, aTwo`cc -> -1, aTwo`dd -> 2, aTwo`n -> 1})/aTwo`q^2, hs[[2]]];
   Abs[num - ex]/Abs[G[4][hs[[2]]]] > 10^-10]];
ctrl["the one-form with the A3 pattern on (f1..f4) (E7's p6 coefficients one position too low) gives different passages for alpha_4",
  Module[{g = UnitVector[8, 4], c, num, ex}, c = Append[(a2d["A3"]["coeffs"] /. {aTwo`aa -> pair[g, 7], aTwo`bb -> pair[g, 6], aTwo`cc -> pair[g, 5]}), 0];
   num = Sum[c[[i]] PA4[{0, i}][[2]], {i, 5}]; ex = cf[a2d["A4"]["passRoot"] /. {aTwo`aa -> 0, aTwo`bb -> 0, aTwo`cc -> -1, aTwo`dd -> 2, aTwo`n -> 0}, hs[[2]]];
   Abs[num - ex]/Abs[G[4][hs[[2]]]] > 10^-10]];

section["SUMMARY"];
Global`pkgPut[<|"note" -> "lr8/v-int v-a4.wls: independent log-plane quadrature (Newton continuation + exact Puiseux finite parts) of the A1..A4 model integrals; values per h (hs) for comparison",
   "hs" -> hs, "PA4" -> PA4, "topA4" -> topTab, "KA4" -> KA4["K"], "KinA4" -> KA4["Kin"], "PA3" -> PA3, "KA3" -> KA3["K"], "KinA3" -> KA3["Kin"],
   "maxDev" -> <|"P0" -> dP0, "Pn" -> dPn, "K" -> dK, "Kin" -> dKin, "relations" -> relA4, "hairpins" -> hairA4, "passA4" -> passA4, "A3" -> dA3, "passA3" -> passA3|>|>,
  lr8 <> "/v-int/data/v-a4.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
