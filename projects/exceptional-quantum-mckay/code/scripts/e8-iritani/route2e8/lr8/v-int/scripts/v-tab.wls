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
(* v-tab.wls -- lr8 agent v-int, task V-a (3): an INDEPENDENT re-derivation of a sample of a1's corner table (LR8/a1/e8-corners.m, 05571af1...)
   and of a2's corner rows (LR8/a2/e8-corner-integrals.m "corners"), and a comparison with them.
   T1 [EXACT] the corners, their levels and lambdaStar from the arm polynomials alone (a2 REPORT 4.1 form, base symbols set to 1, w3 = -lambda_C):
      quintic  Af = mu^5 - mu^4 + Q7 mu^3 - Q7^2 Q6 mu^2 + Q7^3 Q6^2 Q5 mu - Q7^4 Q6^3 Q5^2 Q4 w3,
      cubic    Ae = mu^3 - mu^2 + Q1 mu - Q1^2 Q2 w3,     {8}  Ag = mu^2 - mu + Q8 w3.
      Under a grading Q_k -> s^{d'_k} the lower Newton polygon of Disc_mu(A) in (degree in w3, degree in s) has one edge per corner of the arm;
      its slope is the corner's exponent <beta_p, d'> (w3 ~ s^{-<beta_p,d'>}) and its edge polynomial in lambda = -w3 s^{<beta_p,d'>} has exactly
      one nonzero root, the model critical value lambdaStar_p.  With d' = d and d' = d + e_k (k on the arm) this gives beta_p EXACTLY, hence
      varpi_p = omega_3 + beta_p, level = <varpi_p, d>, phaseOverPi = -<varpi_p, marks>/60 (from <alpha_k, xi> = -2 pi i marks_k/120),
      kappa_p/kappa_C = Q^{-beta_p}.  Independent of a1's Levi data and series and of a2's scaled models.
   T2 [EXACT] readings: a_9 = -1/prod lambdaStar = -337500; the large-t arguments phaseOverPi + arg(lambdaStar)/pi mod 2: only the node pair coincides.
   T3 [NUM] a1's c_p, g_p, leading remainder and N_b against the run-1 TRACK (state-B.m 9a6a63d4, the validated tracker on the full curve; not
      a1's Levi maps): rho_b = u_b/(kappa_p lambdaStar_p) - 1 with MY kappa_p = e^{level t + i pi phase} (exact level and phase from T1), at the
      checkpoints t = 10 and 20; E_b = |rho_b - c_p - R_p|/|R_p| with R_p = a1's remainderLead, pre-registered bound E_b <= 100 delta^{1/2}
      (delta = e^{-t}); and |rho_b - c_p| <= 100 |delta|^{g_p} (the order g_p).  N_b from the track's continued arguments.
   Controls: a wrong c (p7: -(4/3) Q7; p1: -2 Q1), a wrong level (p7: 209), a wrong phase (E6&E7: +1/60), the sign of lambdaStar at E6&E7, a label
   swap (2 <-> 3), an edge polynomial at the slope +- 1 (no nonzero root). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
absD[x_] := If[x == 0, 10^-Accuracy[x], Abs[x]];   (* a numerical zero is measured by its accuracy (run 2) *)
sha[f_] := ToLowerCase[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64]];
lr8 = (Global`pkgVSP <> "/lr8");
proj = Global`pkgVProj;
Print["v-tab.wls  ", DateString[]];

section["S0 inputs"];
fA1 = lr8 <> "/a1/e8-corners.m"; fA2 = lr8 <> "/a2/e8-corner-integrals.m"; fGD = proj <> "/scripts/data/e8/e8-group-data.m";
fFix = proj <> "/work/eki/data/e8lg-fix.m"; fSt = proj <> "/cluster/e8-run1/e8-track/results/state-B.m";
chk["a1's corner table e8-corners.m sha256 05571af1...", sha[fA1] == "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
chk["a2's deliverable sha256 50b75013...", sha[fA2] == "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2"];
chk["group data sha256 4a106673...", sha[fGD] == "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
chk["e8lg-fix.m sha256 e7a607f6...", sha[fFix] == "e7a607f613e6d80d3f9bde170ac273e8daec4d2b699a2e4eb4629f6826bd6306"];
chk["state-B.m sha256 9a6a63d4...", sha[fSt] == "9a6a63d45fedee4a8649edbc9b934ab58800fa0b752f8c74888448cf7c21cc36"];
a1d = Block[{$Context = "aOne`", $ContextPath = {"System`"}}, Global`pkgGet[fA1]];
a2d = Block[{$Context = "aTwo`", $ContextPath = {"System`"}}, Global`pkgGet[fA2]];
gd = Association[Global`pkgGet[fGD]]; Cart = gd["Cart"]; marks = gd["marks"]; fix = Association[Global`pkgGet[fFix]];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
om3 = Inverse[Cart][[3]];   (* omega_3 in root coordinates *)
chk["omega_3 = (10,20,30,24,18,12,6,15) in root coordinates, level <omega_3, d> = 199, phase -<omega_3, marks>/60 = -113/12", om3 == {10, 20, 30, 24, 18, 12, 6, 15} && om3 . dd == 199 && -om3 . marks/60 == -113/12];

section["T1 corners from the Newton polygon of the arm discriminants (exact)"];
Clear[mu, w3, s, lam];
Qs[k_, dp_] := s^dp[[k]];
armPoly[arm_, dp_] := Switch[arm,
   "quintic", mu^5 - mu^4 + Qs[7, dp] mu^3 - Qs[7, dp]^2 Qs[6, dp] mu^2 + Qs[7, dp]^3 Qs[6, dp]^2 Qs[5, dp] mu - Qs[7, dp]^4 Qs[6, dp]^3 Qs[5, dp]^2 Qs[4, dp] w3,
   "cubic", mu^3 - mu^2 + Qs[1, dp] mu - Qs[1, dp]^2 Qs[2, dp] w3,
   "eight", mu^2 - mu + Qs[8, dp] w3];
(* lower Newton polygon of a polynomial in (w3, s): points (i, j) for the monomials w3^i s^j; edges of the lower hull with i increasing *)
lowerEdges[poly_] := Module[{rules = CoefficientRules[Expand[poly], {w3, s}], pts, hull = {}, cur, best},
   pts = Sort[#[[1]] & /@ rules];
   pts = Table[{i, Min[Cases[pts, {i, j_} :> j]]}, {i, Union[pts[[All, 1]]]}];
   cur = First[pts];
   While[cur[[1]] < Last[pts][[1]],
    best = First[SortBy[Select[pts, #[[1]] > cur[[1]] &], {(#[[2]] - cur[[2]])/(#[[1]] - cur[[1]]), -#[[1]]} &]];
    AppendTo[hull, {cur, best}]; cur = best];
   hull];
(* along an edge from (i1, j1) to (i2, j2) the slope sigma = (j2 - j1)/(i2 - i1): w3 ~ s^{sigma}, i.e. w3 = -lam s^{sigma}; edge polynomial in lam *)
edgePoly[poly_, sigma_] := Module[{sub = Expand[poly /. w3 -> -lam s^(-sigma)], lowest},
   lowest = Min[Exponent[sub, s, Min]]; Expand[Coefficient[sub, s, lowest] /. s -> 1]];
cornersOfArm[arm_, dp_] := Module[{disc = Discriminant[armPoly[arm, dp], mu], edges},
   edges = lowerEdges[disc];
   Table[Module[{sig = (e[[2, 2]] - e[[1, 2]])/(e[[2, 1]] - e[[1, 1]]), ep, nz},
     (* the monomials w3^i s^j balance at w3 ~ s^{-gamma} with gamma = the edge slope; edgePoly uses w3 = -lam s^{-gamma} *)
     ep = edgePoly[disc, sig]; nz = Select[lam /. Solve[ep == 0, lam], # =!= 0 &];
     <|"gamma" -> sig, "edgePoly" -> Factor[ep], "nonzeroRoots" -> nz|>], {e, edges}]];
armNodes = <|"quintic" -> {7, 6, 5, 4}, "cubic" -> {1, 2}, "eight" -> {8}|>;
cornerNamesArm = <|"quintic" -> {"E4&E5", "E5&E6", "E6&E7", "p7"}, "cubic" -> {"E2&E1", "p1"}, "eight" -> {"p8"}|>;
mine = Association[];
Do[Module[{cs = cornersOfArm[arm, dd], csk, ord, betas},
   Print["  arm ", arm, ": Newton-polygon edges under d: ", {#["gamma"], #["edgePoly"], #["nonzeroRoots"]} & /@ cs];
   (* the corners in increasing order of gamma = <beta, d> (increasing level) are listed in a1's order by level *)
   csk = Table[cornersOfArm[arm, dd + UnitVector[8, k]], {k, armNodes[arm]}];
   betas = Table[Module[{b = ConstantArray[0, 8]},
      Do[b[[armNodes[arm][[kk]]]] = csk[[kk]][[ic]]["gamma"] - cs[[ic]]["gamma"], {kk, Length[armNodes[arm]]}]; b], {ic, Length[cs]}];
   Do[mine[{arm, ic}] = <|"gamma" -> cs[[ic]]["gamma"], "beta" -> betas[[ic]], "lambdaStar" -> cs[[ic]]["nonzeroRoots"], "edgePoly" -> cs[[ic]]["edgePoly"],
      "consistent" -> AllTrue[csk, Length[#] == Length[cs] &]|>, {ic, Length[cs]}]], {arm, {"quintic", "cubic", "eight"}}];
(* assign names: within an arm, the corner with the smallest gamma is the lowest level *)
myCorners = Association[];
Do[Module[{ics = SortBy[Select[Keys[mine], #[[1]] == arm &], mine[#]["gamma"] &], lev, nm},
   Do[Module[{m = mine[ics[[ii]]], vp},
      vp = om3 + m["beta"];
      myCorners[cornerNamesArm[arm][[Ordering[#["level"] & /@ (a1d["corners"] /@ cornerNamesArm[arm])][[ii]]]]] =
       <|"beta" -> m["beta"], "varpi" -> vp, "level" -> vp . dd, "phaseOverPi" -> -vp . marks/60, "lambdaStar" -> m["lambdaStar"], "gamma" -> m["gamma"],
        "edgePoly" -> m["edgePoly"], "consistent" -> m["consistent"]|>], {ii, Length[ics]}]], {arm, {"quintic", "cubic", "eight"}}];
Print["  derived: ", Table[{nm, myCorners[nm]["beta"], myCorners[nm]["level"], myCorners[nm]["phaseOverPi"], myCorners[nm]["lambdaStar"]}, {nm, Keys[myCorners]}]];
isoNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
chk["T1: each arm discriminant has one lower edge per corner (quintic 4, cubic 2, {8} 1), the same count under d and every d + e_k, and each edge polynomial has exactly ONE nonzero root",
  Length[myCorners] == 7 && AllTrue[isoNames, myCorners[#]["consistent"] && Length[myCorners[#]["lambdaStar"]] == 1 &]];
chk["T1: lambdaStar from the edge polynomials = -1/4, 4/27, -1/4, 4/27, -27/256, 256/3125, -1/4 at E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8 (exact)",
  (First[myCorners[#]["lambdaStar"]] & /@ isoNames) == {-1/4, 4/27, -1/4, 4/27, -27/256, 256/3125, -1/4}];
chk["T1: beta_p = (0,1,0..), (2,1,0..), alpha4, alpha4 + 2 alpha5, alpha4 + 2 alpha5 + 3 alpha6, alpha4 + 2 alpha5 + 3 alpha6 + 4 alpha7, alpha8 (exact, from 9 gradings)",
  (myCorners[#]["beta"] & /@ isoNames) == {{0, 1, 0, 0, 0, 0, 0, 0}, {2, 1, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0, 0, 0}, {0, 0, 0, 1, 2, 0, 0, 0}, {0, 0, 0, 1, 2, 3, 0, 0}, {0, 0, 0, 1, 2, 3, 4, 0}, {0, 0, 0, 0, 0, 0, 0, 1}}];
(* comparisons with a1 and a2 and with e8lg-fix.m *)
a1row[nm_] := a1d["corners"][nm]; a2row[nm_] := SelectFirst[a2d["corners"], #["corner"] == nm &];
fixVarpi = Association[Table[fix["pts"][[i, 1]] -> fix["lamP"][[i]]/2, {i, Length[fix["pts"]]}]];
cmp = Table[{nm,
    myCorners[nm]["varpi"] == a1row[nm]["varpi"] == a2row[nm]["varpi"] == fixVarpi[nm],
    myCorners[nm]["beta"] == a1row[nm]["varpiMinusOm3"] == a2row[nm]["varpiMinusOmega3"],
    myCorners[nm]["level"] == a1row[nm]["level"] == a2row[nm]["level"],
    myCorners[nm]["phaseOverPi"] == a1row[nm]["phaseOverPi"] == a2row[nm]["phaseOverPi"],
    First[myCorners[nm]["lambdaStar"]] == a1row[nm]["lambdaStar"] == a2row[nm]["lambdaStar"],
    (a1row[nm]["kappaOverKappaC"] /. aOne`Qv[k_] :> QQ[k]) == Product[QQ[k]^(-myCorners[nm]["beta"][[k]]), {k, 8}] == (a2row[nm]["kappaOverKappaC"] /. aTwo`Qsym[k_] :> QQ[k]),
    Simplify[a1row[nm]["logLambdaStarCanonical"] - If[First[myCorners[nm]["lambdaStar"]] > 0, Log[First[myCorners[nm]["lambdaStar"]]], I Pi + Log[-First[myCorners[nm]["lambdaStar"]]]]] == 0},
   {nm, isoNames}];
Print["  {corner, varpi (mine = a1 = a2 = lamP/2), beta, level, phase, lambdaStar, kappa/kappa_C, canonical log}: ", cmp];
chk["T1 vs a1, a2, e8lg-fix.m: varpi, beta, level, phaseOverPi, lambdaStar, kappa_p/kappa_C and the canonical log of lambdaStar agree at all seven isolated corners", AllTrue[Flatten[cmp[[All, 2 ;;]]], TrueQ]];
chk["T1 the model type and the Gamma factor: the A_m corner (m = number of colliding roots - 1 = degree of the edge polynomial's nonzero factor + ..) of each row is a1's/a2's model, with G_m: E2&E1 A1 G1, p1 A2 G2, E4&E5 A1 G1, E5&E6 A2 G2, E6&E7 A3 G3, p7 A4 G4, p8 A1 G1",
  Module[{mods = {"A1", "A2", "A1", "A2", "A3", "A4", "A1"}, lamS = {-1/4, 4/27, -1/4, 4/27, -27/256, 256/3125, -1/4}},
   And @@ Table[a1row[isoNames[[i]]]["model"] == a2row[isoNames[[i]]]["model"] == mods[[i]] && a2row[isoNames[[i]]]["gammaFactor"] == "G" <> StringDrop[mods[[i]], 1] &&
      Module[{m = ToExpression[StringDrop[mods[[i]], 1]]}, (-1)^m m^m/(m + 1)^(m + 1) == lamS[[i]]], {i, 7}]]];
ctrl["the edge polynomial of the p7 edge evaluated at slope gamma + 1 is a monomial in lambda (no nonzero root): the corner sits exactly at <beta, d> = 11",
  Module[{disc = Discriminant[armPoly["quintic", dd], mu], ep}, ep = edgePoly[disc, myCorners["p7"]["gamma"] + 1]; Select[lam /. Solve[ep == 0, lam], # =!= 0 &] === {}]];
ctrl["a wrong level (p7 at 209) disagrees with the derived level", myCorners["p7"]["level"] != 209];

section["T2 readings (exact)"];
lamAll = Join[{1, 1}, First[myCorners[#]["lambdaStar"]] & /@ isoNames];
chk["T2: -1/prod_p lambdaStar_p (node pair at r = 0) = -337500 = a1's a9", -1/Times @@ lamAll == -337500 == a1d["conventions"]["a9"]];
largeArg = Association[Table[nm -> Mod[If[MemberQ[{"C-", "C+"}, nm], a1row[nm]["phaseOverPi"], myCorners[nm]["phaseOverPi"] + If[First[myCorners[nm]["lambdaStar"]] > 0, 0, 1]] + 1, 2] - 1, {nm, Join[{"C-", "C+"}, isoNames]}]];
Print["  large-t arguments / pi: ", largeArg];
chk["T2: the large-t arguments arg u_p/pi = phaseOverPi + arg lambdaStar/pi mod 2 equal a1's largeTArgOverPi at all nine corners",
  AllTrue[Keys[largeArg], Mod[largeArg[#] - a1row[#]["largeTArgOverPi"], 2] == 0 &]];
Module[{v = Values[largeArg], ks = Keys[largeArg], pairs, diffs},
  pairs = Subsets[Range[9], {2}];
  diffs = Table[{ks[[p[[1]]]], ks[[p[[2]]]], Min[Mod[v[[p[[1]]]] - v[[p[[2]]]], 2], Mod[v[[p[[2]]]] - v[[p[[1]]]], 2]]}, {p, pairs}];
  Print["  smallest nonzero differences / pi: ", Take[SortBy[Select[diffs, #[[3]] > 0 &], Last], 3]];
  chk["T2: exactly one pair of corners has equal large-t argument, the node pair (C-, C+); every other pair differs by at least pi/60",
   Select[diffs, #[[3]] == 0 &][[All, 1 ;; 2]] == {{"C-", "C+"}} && Min[Select[diffs, #[[3]] > 0 &][[All, 3]]] == 1/60]];

section["T3 a1's c_p, g_p, leading remainders and N_b against the run-1 track (NUM)"];
st = Global`pkgGet[fSt]; names9 = st["names"];
chk["T3: the track state has d = (2,1,1,2,1,1,1,3) and labels 1, 2, 2', 3, 3', 4, 4', 5, 6", st["d"] == dd && names9 == {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];
tsAvail = #["t"] & /@ st["cps"]; Print["  checkpoints in state-B.m at t = ", tsAvail];
allC = Join[{"C-", "C+"}, isoNames];
levelOf[nm_] := If[MemberQ[{"C-", "C+"}, nm], 199, myCorners[nm]["level"]]; phaseOf[nm_] := If[MemberQ[{"C-", "C+"}, nm], -113/12, myCorners[nm]["phaseOverPi"]];
lamOf[nm_, rr_] := Switch[nm, "C-", (1 - rr)^2, "C+", (1 + rr)^2, _, First[myCorners[nm]["lambdaStar"]]];
logLamCan[nm_, rr_] := Switch[nm, "C-", 2 Log[1 - rr], "C+", 2 Log[1 + rr], _, If[lamOf[nm, 0] > 0, Log[lamOf[nm, 0]], I Pi + Log[-lamOf[nm, 0]]]];
evalA1[expr_, Qv_, rr_] := expr /. {aOne`Qv[k_] :> Qv[[k]], aOne`r -> rr};
t3 = Association[];
Do[Module[{rec = SelectFirst[st["cps"], #["t"] == tt &], row = SelectFirst[st["samples"], #[[1]] == tt &], p, us, x, Qv, rr, del},
   p = rec["p"]; us = rec["us"]; x = SetPrecision[-2 Pi I marks/120 + tt dd, p]; Qv = Exp[-x]; rr = Exp[-x[[3]]/2]; del = Exp[-SetPrecision[tt, p]];
   Do[Module[{lab = a1row[nm]["label"], b, kap, lamS, rho, c, R, g, E, Eg, ellb, Nb},
      b = Position[names9, lab][[1, 1]];
      kap = Exp[levelOf[nm] SetPrecision[tt, p] + I Pi phaseOf[nm]]; lamS = lamOf[nm, rr];
      rho = us[[b]]/(kap lamS) - 1;
      c = evalA1[a1row[nm]["c"], Qv, rr]; R = evalA1[a1row[nm]["remainderLead"], Qv, rr]; g = a1row[nm]["g"];
      E = Abs[rho - c - R]/Abs[R]; Eg = Abs[rho - c]/del^g;
      ellb = Log[Abs[us[[b]]]] + I row[[5]][[b]];
      Nb = (ellb - levelOf[nm] tt - I Pi phaseOf[nm] - logLamCan[nm, rr] - Log[1 + rho])/(2 Pi I);
      t3[{tt, nm}] = <|"label" -> lab, "rho" -> rho, "c" -> c, "E" -> E, "Eg" -> Eg, "relC" -> Abs[rho/c - 1], "Nb" -> Nb, "del" -> del, "Qv" -> Qv, "rr" -> rr, "us" -> us, "kap" -> kap, "lamS" -> lamS|>], {nm, allC}];
   Print["  t = ", tt, " (precision ", p, "): {corner, label, |rho/c - 1|, E = |rho - c - R|/|R|, |rho - c|/delta^g, N_b}: ",
    Table[{nm, t3[{tt, nm}]["label"], e2[t3[{tt, nm}]["relC"]], e2[t3[{tt, nm}]["E"]], e2[t3[{tt, nm}]["Eg"]], N[Re[t3[{tt, nm}]["Nb"]], 6]}, {nm, allC}]]], {tt, {10, 20}}];
chk["T3: at t = 10 and 20, with a1's labels, rho_b = u_b/(kappa_p lambdaStar_p) - 1 matches a1's c_p and remainderLead: E_b <= 100 delta^{1/2} at every corner",
  AllTrue[Flatten[Table[t3[{tt, nm}]["E"] <= 100 Sqrt[t3[{tt, nm}]["del"]], {tt, {10, 20}}, {nm, allC}]], TrueQ]];
chk["T3: the order g_p: |rho_b - c_p| <= 100 delta^{g_p} at t = 10 and 20, and |rho_b - c_p| >= delta^{g_p}/100 at t = 20 (the remainder is really of order g_p)",
  AllTrue[Flatten[Table[t3[{tt, nm}]["Eg"] <= 100, {tt, {10, 20}}, {nm, allC}]], TrueQ] && AllTrue[Table[t3[{20, nm}]["Eg"] >= 1/100, {nm, allC}], TrueQ]];
chk["T3: N_b from the track's continued arguments is an integer to 1e-12 and equals a1's Nb at every corner, t = 10 and 20 (E7 lift convention)",
  AllTrue[Flatten[Table[absD[t3[{tt, nm}]["Nb"] - a1row[nm]["Nb"]] < 10^-12, {tt, {10, 20}}, {nm, allC}]], TrueQ]];
ctrl["p7 with c = -(4/3) Q7 (the A3 pattern) violates the E bound at t = 20",
  Module[{z = t3[{20, "p7"}], c2}, c2 = -(4/3) z["Qv"][[7]]; Abs[z["rho"] - c2]/Abs[z["rho"] - z["c"]] > 10^3]];
ctrl["p1 with c = -2 Q1 violates the E bound at t = 20", Module[{z = t3[{20, "p1"}], R}, R = evalA1[a1row["p1"]["remainderLead"], z["Qv"], z["rr"]];
   Abs[z["rho"] - (-2 z["Qv"][[1]]) - R]/Abs[R] > 100 Sqrt[z["del"]]]];
ctrl["E6&E7 with phase -587/60 + 1/60 gives |rho| of order 1 at t = 20 (not small)", Module[{z = t3[{20, "E6&E7"}], k2},
   k2 = z["kap"] Exp[I Pi/60]; Abs[z["us"][[Position[names9, "3"][[1, 1]]]]/(k2 z["lamS"]) - 1] > 10^-2]];
ctrl["E6&E7 with lambdaStar = +27/256 gives |rho| ~ 2 at t = 20", Module[{z = t3[{20, "E6&E7"}]}, Abs[z["us"][[Position[names9, "3"][[1, 1]]]]/(-z["kap"] z["lamS"]) - 1] > 1]];
ctrl["labels 2 and 3 swapped (p7 <-> E6&E7): rho is not small at t = 20", Module[{z = t3[{20, "p7"}]}, Abs[z["us"][[Position[names9, "3"][[1, 1]]]]/(z["kap"] z["lamS"]) - 1] > 10^-2]];
ctrl["p7 at level 209: rho is not small at t = 20", Module[{z = t3[{20, "p7"}]}, Abs[z["us"][[Position[names9, "2"][[1, 1]]]]/(z["kap"] Exp[-20] z["lamS"]) - 1] > 10^-2]];

section["SUMMARY"];
Global`pkgPut[<|"note" -> "lr8/v-int v-tab.wls: corners derived from the Newton polygons of the arm discriminants (beta, varpi, level, phase, lambdaStar; EXACT) and a1's c, g, remainderLead, N_b tested against the run-1 track at t = 10, 20 (NUM)",
   "derived" -> myCorners, "track" -> Association[Table[ToString[k] -> KeyDrop[t3[k], {"Qv", "us"}], {k, Keys[t3]}]]|>, lr8 <> "/v-int/data/v-tab.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
