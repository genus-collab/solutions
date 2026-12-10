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
(* a3-a.wls -- agent c1-a3 (E8 stage C1, lr8c1): the EXACT algebra behind Steps 1, 2 and 4 at the A3 corner E6&E7 (label 3, f2 = f3 on the
   quintic arm, level 206); symbolic identities only.  The E8 port of P/work/route2e7/lr7c1/c1-a3/c1a3-a.wls along LR8/a4d item (3).
   A0  the corner data (LR8/a1/e8-corners.m) against the brief's table; M_q = Q^{varpi_p - omega_3} = Q4 Q5^2 Q6^3; level, phase, canonical log;
       the path; kappa_p M_q = e^{<omega_3, X>}.
   A1  the inputs: sha256; the Weyl orbits (closure, distinctness, sizes); the structure of the E8 Levi form used by the majorants (lr's
       e8-levi-i.m, used as given: S_i = s_i + R_i PROVED in LR8/a1 for i != 3, PENDING for i = 3); an input-consistency test at random
       points modulo a prime (evidence, not a proof).  (Copied from LR8C1/c1-cub/scripts/cub-a.wls A1.)
   A2  the quintic arm and its wall: Vieta (the arm polynomial has the roots f1..f5); the frame (alpha_7, alpha_6, alpha_5, alpha_4 -> f1/f2,
       f2/f3, f3/f4, f4/f5: a double root f2 = f3 is the alpha_6 wall); the normalised quintic P(v) and the z-form Pz(z) = -P(al2 z)/al2^4 with
       A2, A3, Bt in the base unknowns and nu; the wall map (4 z^2 (Fz - z) = -Pz'(z), Fnu - nu = -nu Pz(z)/fz(z)); the stationary Taylor
       form of fz at 3/4; the cofactor identity Pz = (z - w)^2 K(z) behind the region lemma D6'; the model quadratic K0 and its minimum modulus.
   A3  the value identity  (1 + c) b1^5 (rho - 1) = numE  at a fixed point (rho := u/(kappa_p lambda* (1 + c)) = M_q lambda_C/(lambda* (1 + c))).
   Controls: a non-closed orbit; a perturbed Levi term; alpha_6 -> f1/f2 (the p7 wall) fails; a wrong cofactor coefficient fails; the wrong
   lambda* breaks A3; the identity without the stationarity term fails. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "a3-lib.wl"}]];
Print["a3-a.wls   ", DateString[], "   ", $Version];

section["A0  the corner data"];
chk["A0: E8 Cartan matrix in the project labelling: chain 1-2-3-4-5-6-7 with 8 on 3 (symmetric, diagonal 2, the edges as stated)",
  Cart == Table[Which[i == j, 2, MemberQ[{{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}, Sort[{i, j}]], -1, True, 0], {i, 8}, {j, 8}]];
chk["A0: marks (2,4,6,5,4,3,2,3) (group data) and d = (2,1,1,2,1,1,1,3) (corner table conventions)",
  marks == {2, 4, 6, 5, 4, 3, 2, 3} && dd == {2, 1, 1, 2, 1, 1, 1, 3} && cornersE8["conventions"]["d"] == dd && cornersE8["conventions"]["marks"] == marks];
chk["A0: alpha_k = sum_j Cart[k, j] omega_j (Cart . Inverse[Cart] = 1), omega_3 = (10,20,30,24,18,12,6,15)",
  Cart . fw == IdentityMatrix[8] && fw[[3]] == {10, 20, 30, 24, 18, 12, 6, 15} && AllTrue[Flatten[fw], IntegerQ]];
Module[{row = cornerRow[corE]},
  chk["A0 E6&E7: e8-corners.m agrees with the brief: label 3, model A3, arm {4,5,6,7}, cornerArm f2 = f3, level 206, lambda* = -27/256, c = -(4/3) Q6 - (3/4) Q7, g = 2",
   row["label"] === "3" && row["model"] === "A3" && row["arm"] === {4, 5, 6, 7} && row["cornerArm"] === "f2 = f3" && row["level"] === 206 &&
    row["lambdaStar"] === -27/256 && Expand[row["c"] - cE] === 0 && row["g"] === 2];
  chk["A0 E6&E7: varpi_p - omega_3 = (0,0,0,1,2,3,0,0), so M_q = Q^{varpi_p - omega_3} = Q4 Q5^2 Q6^3 (|M_q| = s^14) and kappaOverKappaC = 1/M_q",
   row["varpi"] - fw[[3]] == MqExp && row["varpiMinusOm3"] == MqExp && Expand[Times @@ (QQ^MqExp) - MqE] === 0 && Expand[row["kappaOverKappaC"] MqE - 1] === 0 &&
    MqExp . (2 dd) == nMq];
  chk["A0 E6&E7: level L_p = <varpi_p, d> = 206 and phase phi_p/pi = -2 varpi.marks/120 = -587/60",
   row["varpi"] . dd == 206 == levelE && -2 row["varpi"] . marks/120 == row["phaseOverPi"] == phaseOverPiE];
  chk["A0 E6&E7: canonical log of lambda*: i pi - log(256/27), and exp of it is -27/256 exactly",
   row["logLambdaStarCanonical"] === logLamStarCanE && Simplify[Exp[logLamStarCanE] + 27/256] === 0];
  chk["A0 E6&E7: the leading remainder of LR8/a1 (order-4 part of (1 + c)(rho - 1)) is -(4/3) Q5 Q6 + (2/27) Q6^2 + (11/12) Q6 Q7 + (3/128) Q7^2",
   Expand[row["remainderLead"] - remLeadE] === 0]];
Module[{tt, xk, Qk},
  xk = Table[-2 Pi I marks[[k]]/120 + dd[[k]] tt, {k, 8}]; Qk = Exp[-xk];
  chk["A0: along the path Q_k = e^{2 pi i marks_k/120} s^(2 d_k) (s = e^{-t/2}): Q5 = e^{i pi/15} e^{-t}, Q6 = e^{i pi/20} e^{-t}, Q7 = e^{i pi/30} e^{-t}, Q4 = e^{i pi/12} e^{-2t}",
   Simplify[Qk - Table[Exp[2 Pi I marks[[k]]/120] Exp[-dd[[k]] tt], {k, 8}]] === Table[0, {8}] &&
    Simplify[{Qk[[5]] - Exp[I Pi/15 - tt], Qk[[6]] - Exp[I Pi/20 - tt], Qk[[7]] - Exp[I Pi/30 - tt], Qk[[4]] - Exp[I Pi/12 - 2 tt]}] === {0, 0, 0, 0}];
  chk["A0: <varpi_p, X(t)> = 206 t - (587/60) i pi exactly (E6&E7)", Simplify[cornerRow[corE]["varpi"] . xk - (206 tt - (587/60) I Pi)] === 0]];
chk["A0: Q^m = e^{-<m, X>} (Q_k = e^{-x_k}), so kappa_p M_q = e^{<omega_3, X>} (symbolic): lambda := Lambda/kappa_p = M_q lambda_C with Lambda = e^{<omega_3, X>} lambda_C",
  Simplify[Exp[cornerRow[corE]["varpi"] . Array[xx, 8]] (Times @@ (Exp[-Array[xx, 8]]^MqExp)) - Exp[fw[[3]] . Array[xx, 8]]] === 0];

section["A1  the inputs, the orbits, the E8 Levi form (lr's e8-levi-i.m, used as given): structure and input consistency"];
Do[chk["A1: sha256 of " <> FileNameTake[inputFiles[k][[1]]] <> " = " <> StringTake[inputFiles[k][[2]], 8] <> ".. (as recorded in LR8/a1/REPORT.txt)", sha[inputFiles[k][[1]]] === inputFiles[k][[2]]],
  {k, Keys[inputFiles]}];
Module[{okC, okD, okW},
  okW = Table[MemberQ[orbitOf[i], fw[[i]]], {i, 8}];
  okD = Table[Length[Union[orbitOf[i]]] == orbitSizes[[i]] == Length[orbitOf[i]], {i, 8}];
  okC = Table[Module[{O = orbitOf[i], S = Union[orbitOf[i]]}, AllTrue[Range[8], Function[k, Union[O - Outer[Times, (O . Cart)[[All, k]], UnitVector[8, k]]] === S]]], {i, 8}];
  chk["A1: the eight BFS orbits contain omega_i, have distinct elements and sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280", AllTrue[Join[okW, okD], TrueQ]];
  chk["A1: each orbit is closed under the eight simple reflections (so it is W omega_i)", AllTrue[okC, TrueQ]];
  Module[{O = orbitOf[7], Sp},
   Sp = Union[Drop[O, -1]];
   ctrl["A1: the closure test is not vacuous: the 240-orbit with one weight removed is not closed under the reflections",
    ! AllTrue[Range[8], Function[k, Union[Drop[O, -1] - Outer[Times, (Drop[O, -1] . Cart)[[All, k]], UnitVector[8, k]]] === Sp]]]];
  chk["A1: |W omega_i| = |W(E8)|/|W(stabiliser)| for the eight nodes (|W(E8)| = 696729600)",
   orbitSizes == 696729600/{2^6 5040, 2 5040, 6 120 2, 120 24, 2^4 120 6, 51840 2, 2903040, 40320}]];
chk["A1: every exponent vector omega_i - omega of sigma_i is non-negative (sigma_i is a polynomial in Q with all coefficients 1; one constant term)",
  AllTrue[Range[8], Min[mExp[#]] >= 0 && Count[ordOf[#], 0] == 1 &]];
chk["A1: the grade-0 part of lr's S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i, so R_i = S_i - s_i is the positive-grade part",
  AllTrue[Range[8], Expand[Coefficient[leviS[#], gradeTag, 0] - sOfI[[#]]] === 0 &]];
Module[{ok = True, okQ3 = True, info = {}},
  Do[Module[{cr = RWcr[[i]]},
     If[! (PolynomialQ[RW[[i]], RWvars] && AllTrue[cr[[All, 2]], IntegerQ] && AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &]), ok = False];
     If[! AllTrue[cr[[All, 1]], #[[8 + 3]] >= 1 &], okQ3 = False];
     AppendTo[info, {i, Length[cr], Max[cr[[All, 1, 8]]], Max[Abs[cr[[All, 2]]]]}]], {i, 8}];
  Print["  {i, #monomials, max power of 1/w3, max |coefficient|}: ", info];
  chk["A1: every R_i (i = 1..8) is a polynomial in (a1, a2, b4, b3, b2, b1, g, 1/w3, Q1..Q8) with non-negative exponents and integer coefficients", ok];
  chk["A1: every monomial of every R_i contains Q3 to a positive power", okQ3];
  chk["A1: numbers of monomials of R_1..R_8: 61, 1312, 12133, 3854, 944, 158, 15, 311", (Length /@ RWcr) == {61, 1312, 12133, 3854, 944, 158, 15, 311}]];
(* input consistency at random points modulo p = 2^61 - 1 (cub-a.wls A1): EVIDENCE, not a proof *)
pMod = 2^61 - 1;
inv[x_] := PowerMod[x, -1, pMod];
leviAtMod[wv_List, Qs_List] := Module[{e, f, gg, sym},
   e = Mod[{wv[[1]], Qs[[1]] wv[[2]] inv[wv[[1]]], Qs[[1]] Qs[[2]] wv[[3]] inv[wv[[2]]]}, pMod];
   f = Mod[{wv[[7]], Qs[[7]] wv[[6]] inv[wv[[7]]], Qs[[7]] Qs[[6]] wv[[5]] inv[wv[[6]]], Qs[[7]] Qs[[6]] Qs[[5]] wv[[4]] inv[wv[[5]]],
      Qs[[7]] Qs[[6]] Qs[[5]] Qs[[4]] wv[[3]] inv[wv[[4]]]}, pMod];
   gg = Mod[{wv[[8]], Qs[[8]] wv[[3]] inv[wv[[8]]]}, pMod];
   sym[k_, l_] := Mod[SymmetricPolynomial[k, l], pMod];
   {aS[1] -> sym[1, e], aS[2] -> Mod[sym[2, e] inv[Qs[[1]]], pMod], W3 -> wv[[3]], bS[1] -> sym[1, f], bS[2] -> Mod[sym[2, f] inv[Qs[[7]]], pMod],
    bS[3] -> Mod[sym[3, f] inv[Qs[[7]]^2 Qs[[6]]], pMod], bS[4] -> Mod[sym[4, f] inv[Qs[[7]]^3 Qs[[6]]^2 Qs[[5]]], pMod], gS -> sym[1, gg]}];
evalRmod[i_, rl_, Qs_] := Module[{vals = Join[baseSyms /. rl, {inv[W3 /. rl]}, Qs], cr = RWcr[[i]]},
   Mod[Total[Mod[#[[2]], pMod] Times @@ PowerMod[vals, #[[1]], pMod] & /@ cr], pMod]];
SofQwMod[i_, Qs_, wv_] := Module[{m = mExp[i], lam = orbitOf[i] . Cart, prod},
   prod = ConstantArray[1, Length[m]];
   Do[prod = Mod[prod PowerMod[Qs[[k]], m[[All, k]], pMod], pMod], {k, 8}];
   Do[prod = Mod[prod PowerMod[wv[[k]], lam[[All, k]], pMod], pMod], {k, 8}];
   Mod[Total[prod], pMod]];
SeedRandom[81502];
Module[{pts = Table[{RandomInteger[{2, pMod - 1}, 8], RandomInteger[{2, pMod - 1}, 8]}, {2}], res, tA = AbsoluteTime[]},
  res = Table[Module[{Qs = pt[[1]], wv = pt[[2]], rl}, rl = leviAtMod[wv, Qs];
      Table[Mod[(sOfI[[i]] /. rl) + evalRmod[i, rl, Qs] - SofQwMod[i, Qs, wv], pMod], {i, 8}]], {pt, pts}];
  chk["A1: s_i + R_i = S_i(Q, w) at 2 random points modulo p = 2^61 - 1, i = 1..8 (input consistency; evidence, not a proof)   [" <> ToString[Round[AbsoluteTime[] - tA, 0.1]] <> " s]",
   Flatten[res] === Table[0, {16}]];
  Module[{Qs = pts[[1, 1]], wv = pts[[1, 2]], rl}, rl = leviAtMod[wv, Qs];
   ctrl["A1: with one Levi term perturbed (+Q2 Q3^2/w3 in R_3) the modular identity fails at the first point",
    Mod[(sOfI[[3]] /. rl) + evalRmod[3, rl, Qs] + Qs[[2]] Qs[[3]]^2 inv[wv[[3]]] - SofQwMod[3, Qs, wv], pMod] =!= 0]]];
Print["  low terms of sigma_i - 1 (s-order <= 4), i = 4, 5, 6, 7: ", Table[Expand[sigLow[i, 4] - 1], {i, {4, 5, 6, 7}}]];

section["A2  the quintic arm, its wall, the z-form, the wall map, the region-lemma identities"];
Module[{wl = Array[wv, 8], f, ruleW, k},
  f = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
  ruleW = {W3 -> wv[3], bS[1] -> Total[f], bS[2] -> SymmetricPolynomial[2, f]/Qv[7], bS[3] -> SymmetricPolynomial[3, f]/(Qv[7]^2 Qv[6]),
    bS[4] -> SymmetricPolynomial[4, f]/(Qv[7]^3 Qv[6]^2 Qv[5])};
  chk["A2 (H2): prod (mu - f_j) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q4 Q5^2 Q6^3 Q7^4 w3 (arm variables f1 = w7, f2 = Q7 w6/w7, .., f5 = Q7 Q6 Q5 Q4 w3/w4 of LR8/a1)",
   Together[Times @@ (mu - f) - ((mu^5 - bS[1] mu^4 + Qv[7] bS[2] mu^3 - Qv[7]^2 Qv[6] bS[3] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mu - Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 W3) /. ruleW)] === 0];
  (* the frame: e^{<alpha_k, X'>} = (1/Q_k) prod_j w_j^Cart[k, j] (w_j = e^{<omega_j, X' - X>}, Q_k = e^{-<alpha_k, X>}) *)
  chk["A2 (H3): f1/f2 = w^{Cart_7}/Q7, f2/f3 = w^{Cart_6}/Q6, f3/f4 = w^{Cart_5}/Q5, f4/f5 = w^{Cart_4}/Q4: they are e^{<alpha_7, X'>}, .., e^{<alpha_4, X'>}; a double root f2 = f3 puts X' on the alpha_6 wall",
   Together[f[[1]]/f[[2]] - (Times @@ (wl^Cart[[7]]))/Qv[7]] === 0 && Together[f[[2]]/f[[3]] - (Times @@ (wl^Cart[[6]]))/Qv[6]] === 0 &&
    Together[f[[3]]/f[[4]] - (Times @@ (wl^Cart[[5]]))/Qv[5]] === 0 && Together[f[[4]]/f[[5]] - (Times @@ (wl^Cart[[4]]))/Qv[4]] === 0];
  ctrl["A2: the frame test is not vacuous: f2/f3 is NOT w^{Cart_7}/Q7 (that is the p7 wall alpha_7)", Together[f[[2]]/f[[3]] - (Times @@ (wl^Cart[[7]]))/Qv[7]] =!= 0]];
(* the normalised quintic and the z-form *)
Module[{al2 = al2Of[bS[1], bS[2]], al3 = Qv[7]^2 Qv[6] bS[3]/bS[1]^3, al4 = Qv[7]^3 Qv[6]^2 Qv[5] bS[4]/bS[1]^4, bf, A2, A3, Bt},
  bf = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 W3/bS[1]^5;
  chk["A2: mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - M_q Q7^4 w3 = b1^5 P(mu/b1), P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf",
   Together[(mu^5 - bS[1] mu^4 + Qv[7] bS[2] mu^3 - Qv[7]^2 Qv[6] bS[3] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mu - MqE Qv[7]^4 W3) - bS[1]^5 PvF[mu/bS[1], al2, al3, al4, bf]] === 0];
  A2 = A2Of[bS[1], bS[2], bS[3]]; A3 = A3Of[bS[1], bS[2], bS[4]]; Bt = BtOf[bS[1], bS[2], nuS];
  chk["A2: A2 := al3/al2^2 = Q6 b3 b1/b2^2, A3 := al4/al2^3 = Q6^2 Q5 b4 b1^2/b2^3, and with w3 = 1/(M_q nu): Bt := bf/al2^4 = b1^3/(nu b2^4)",
   Together[al3/al2^2 - A2] === 0 && Together[al4/al2^3 - A3] === 0 && Together[(bf /. W3 -> 1/(MqE nuS))/al2^4 - Bt] === 0];
  chk["A2: -P(al2 z)/al2^4 = Pz(z) = z^4 - z^3 - al2 z^5 + A2 z^2 - A3 z + Bt (with w3 = 1/(M_q nu)); so the roots of P are al2 times the roots of Pz",
   Together[-PvF[al2 zS, al2, al3, al4, bf /. W3 -> 1/(MqE nuS)]/al2^4 - PzF[zS, al2, A2, A3, Bt]] === 0];
  chk["A2: the wall map: 4 z^2 (Fz - z) = -Pz'(z) and Fnu - nu = -nu Pz(z)/fz(z), Fnu = b1^3/(b2^4 Btz(z)), Btz = -fz; so a fixed point (z, nu) has Pz(z) = Pz'(z) = 0 (fz(z) != 0, nu != 0)",
   Together[4 zS^2 (FzF[zS, al2, A2, A3] - zS) + dfzF[zS, al2, A2, A3]] === 0 && Expand[D[PzF[zS, aa, aA, aB, aC], zS] - dfzF[zS, aa, aA, aB]] === 0 &&
    Together[(bS[1]^3/(bS[2]^4 (-fzF[zS, al2, A2, A3])) - nuS) + nuS PzF[zS, al2, A2, A3, Bt]/fzF[zS, al2, A2, A3]] === 0];
  chk["A2: the corner model: at al2 = A2 = A3 = 0, Pz = z^4 - z^3 + Bt has the double root 3/4 exactly when Bt = 27/256 (= -lambda*)",
   Expand[PzF[zS, 0, 0, 0, 27/256] - (zS - 3/4)^2 (zS^2 + zS/2 + 3/16)] === 0]];
(* the stationary Taylor form *)
chk["A2: fz(3/4 + d) = phi_0 + g(d) + d fz'(3/4 + d), g(d) = -sum_{k=2}^5 (k - 1) phi_k d^k, phi_k the Taylor coefficients of fz at 3/4 (no term linear in d: stationarity)",
  Expand[fzF[3/4 + xd, aa, aA, aB] - (phiE[[1]] + gStat[xd] + xd dfzF[3/4 + xd, aa, aA, aB])] === 0];
chk["A2: phi_0 = -27/256 - (243/1024) a + (9/16) A - (3/4) B, phi_2 = 9/8 - (135/32) a + A, phi_3 = 2 - (45/8) a, phi_4 = 1 - (15/4) a, phi_5 = -a",
  Expand[phiE[[1]] - (-27/256 - (243/1024) aa + (9/16) aA - (3/4) aB)] === 0 && Expand[phiE[[3]] - (9/8 - (135/32) aa + aA)] === 0 &&
   Expand[phiE[[4]] - (2 - (45/8) aa)] === 0 && Expand[phiE[[5]] - (1 - (15/4) aa)] === 0 && Expand[phiE[[6]] + aa] === 0];
ctrl["A2: the stationary form without the term d fz'(3/4 + d) is NOT an identity", Expand[fzF[3/4 + xd, aa, aA, aB] - (phiE[[1]] + gStat[xd])] =!= 0];
chk["A2: Fz - 3/4 = (5/4) al2 z^2 - A2/(2z) + A3/(4 z^2); at z = 3/4 its part linear in (al2, A2) is (45/64) al2 - (2/3) A2 (so w1 = (45/64) Q7 - (2/3) Q6 at b = 1)",
  Together[FzF[zS, aa, aA, aB] - 3/4 - ((5/4) aa zS^2 - aA/(2 zS) + aB/(4 zS^2))] === 0 && Expand[(5/4) aa (3/4)^2 - aA/(2 (3/4)) - ((45/64) aa - (2/3) aA)] === 0 &&
   Expand[w1E - ((45/64) Qv[7] - (2/3) Qv[6])] === 0];
(* the region lemma identities *)
Module[{w = xw, Kc, PzW, Bsol, Csol, remd},
  Kc = -aa xz^3 + (1 - 2 aa w) xz^2 + (2 w - 1 - 3 aa w^2) xz + (aA - 2 w + 3 w^2 - 4 aa w^3);
  Bsol = 4 w^3 - 3 w^2 - 5 aa w^4 + 2 aA w;                        (* Pz'(w) = 0 solved for B (linear in B) *)
  Csol = -(w^4 - w^3 - aa w^5 + aA w^2 - Bsol w);                  (* Pz(w) = 0 solved for C (linear in C) *)
  chk["A2 (D6' (K)): if Pz(w) = Pz'(w) = 0 then Pz(z) = (z - w)^2 K(z), K = -a z^3 + (1 - 2aw) z^2 + (2w - 1 - 3a w^2) z + (A - 2w + 3w^2 - 4a w^3) (B, C eliminated by the two linear conditions)",
   Expand[PzF[xz, aa, aA, Bsol, Csol] - (xz - w)^2 Kc] === 0 && Expand[(dfzF[w, aa, aA, aB] /. aB -> Bsol)] === 0 && Expand[PzF[w, aa, aA, Bsol, Csol]] === 0];
  ctrl["A2: a wrong cofactor coefficient (-2w + 3w^2 replaced by -w + 3w^2) breaks the identity",
   Expand[PzF[xz, aa, aA, Bsol, Csol] - (xz - w)^2 (Kc + w)] =!= 0];
  chk["A2 (D6' (Ka)): K - K0 = -a z^3 - 2aw z^2 + (2(w - 3/4) - 3a w^2) z + ((5/2)(w - 3/4) + 3 (w - 3/4)^2 + A - 4a w^3), K0 = z^2 + z/2 + 3/16",
   Expand[Kc - (xz^2 + xz/2 + 3/16) - (-aa xz^3 - 2 aa w xz^2 + (2 (w - 3/4) - 3 aa w^2) xz + ((5/2) (w - 3/4) + 3 (w - 3/4)^2 + aA - 4 aa w^3))] === 0];
  chk["A2 (D6' (Kb)): the quadratic part of K is (1 - 2aw)(z^2 + p z + q), p - 1/2 = (2(w - 3/4) - 3a w^2 + a w)/(1 - 2aw), q - 3/16 = ((5/2)(w - 3/4) + 3(w - 3/4)^2 + A - 4a w^3 + (3/8) a w)/(1 - 2aw)",
   Module[{p = (2 w - 1 - 3 aa w^2)/(1 - 2 aa w), q = (aA - 2 w + 3 w^2 - 4 aa w^3)/(1 - 2 aa w)},
    Together[(Kc + aa xz^3) - (1 - 2 aa w) (xz^2 + p xz + q)] === 0 && Together[p - 1/2 - (2 (w - 3/4) - 3 aa w^2 + aa w)/(1 - 2 aa w)] === 0 &&
     Together[q - 3/16 - ((5/2) (w - 3/4) + 3 (w - 3/4)^2 + aA - 4 aa w^3 + (3/8) aa w)/(1 - 2 aa w)] === 0]];
  chk["A2 (D6' (Kb)): p^2/4 - q + 1/8 = (p - 1/2)(p + 1/2)/4 - (q - 3/16) (so |D + 1/8| <= pd (1 + pd)/4 + qd)", Expand[pp^2/4 - qq + 1/8 - ((pp - 1/2) (pp + 1/2)/4 - (qq - 3/16))] === 0];
  chk["A2 (D6' (D)): Pz''(z) = 12 z^2 - 6 z - 20 a z^3 + 2 A, and 12 z^2 - 6 z - 9/4 = 12 d + 12 d^2 at z = 3/4 + d",
   Expand[D[PzF[xz, aa, aA, aB, aC], {xz, 2}] - (12 xz^2 - 6 xz - 20 aa xz^3 + 2 aA)] === 0 && Expand[(12 xz^2 - 6 xz - 9/4 /. xz -> 3/4 + xd) - (12 xd + 12 xd^2)] === 0];
  chk["A2 (D6' (M)): Pz'(z) = z^2 (4z - 3) - (5 a z^4 - 2 A z + B)", Expand[dfzF[xz, aa, aA, aB] - (xz^2 (4 xz - 3) - (5 aa xz^4 - 2 aA xz + aB))] === 0];
  chk["A2 (D6' (S)): P(v) - (-v^4 + a v^3) = v^5 - b v^2 + c v - e for the arm P = v^5 - v^4 + a v^3 - b v^2 + c v - e; with b = A a^2, c = B a^3, e = C a^4 this is the family of Pz",
   Expand[PvF[xv, aa, bb3, cc4, ee] - (-xv^4 + aa xv^3) - (xv^5 - bb3 xv^2 + cc4 xv - ee)] === 0 &&
    Together[-PvF[aa xz, aa, aA aa^2, aB aa^3, aC aa^4]/aa^4 - PzF[xz, aa, aA, aB, aC]] === 0];
  (* the model quadratic K0: zeros, their modulus and distance, and the minimum modulus on |z| = m *)
  chk["A2 (D6' (Ka)): K0 = z^2 + z/2 + 3/16 has the zeros (-1 +- i sqrt 2)/4, both of modulus sqrt(3)/4, at distance sqrt(2)/2",
   Expand[(xz - (-1 + I Sqrt[2])/4) (xz - (-1 - I Sqrt[2])/4) - (xz^2 + xz/2 + 3/16)] === 0 && Simplify[Abs[(-1 + I Sqrt[2])/4]^2 - 3/16] === 0];
  chk["A2 (D6' (Ka)): |K0(m e^{i theta})|^2 = (3/4) m^2 c^2 + m (m^2 + 3/16) c + m^2/4 + (m^2 - 3/16)^2, c = cos theta (exact, symbolic m, theta)",
   Simplify[ComplexExpand[Abs[(xm Exp[I th])^2 + xm Exp[I th]/2 + 3/16]^2, TargetFunctions -> {Re, Im}] -
      ((3/4) xm^2 Cos[th]^2 + xm (xm^2 + 3/16) Cos[th] + xm^2/4 + (xm^2 - 3/16)^2), Element[{xm, th}, Reals]] === 0];
  chk["A2 (D6' (Ka)): numerical sanity of minK0sq at m = 7/10: the exact minimum equals the sampled minimum of |K0|^2 over 2000 points of the circle to 1e-6 (not part of the proof)",
   Abs[N[minK0sq[7/10], 20] - Min[Table[N[Abs[(7/10 Exp[I th])^2 + 7/10 Exp[I th]/2 + 3/16]^2, 20], {th, 0, 2 Pi, 2 Pi/2000}]]] < 10^-6]];

section["A3  the value identity  (1 + c) b1^5 (rho - 1) = numE  at a fixed point of the wall map"];
(* at a fixed point: nu = Fnu, so 1/nu = b2^4 Btz(z)/b1^3 = -b2^4 fz(z)/b1^3, and lambda = M_q lambda_C = T3 - 1/nu, T3 := M_q (sigma_3 - R_3);
   fz(z) = phi_0 + g(dz) + dz fz'(z) and fz'(z) = Pz'(z) = 0 (A2).  rho = lambda/(lambda* (1 + c)) *)
Module[{al2 = al2Of[bS[1], bS[2]], A2 = A2Of[bS[1], bS[2], bS[3]], A3 = A3Of[bS[1], bS[2], bS[4]], z, lamGen, rhoGen, stat, num0, numW},
  z = 3/4 + dzS;
  lamGen = T3S + (bS[2]^4/bS[1]^3) fzF[z, al2, A2, A3];              (* = T3 - 1/nu at nu = Fnu *)
  rhoGen[lamS_, cc_] := lamGen/(lamS (1 + cc));
  stat = (bS[2]^4/bS[1]^3) dzS dfzF[z, al2, A2, A3];                  (* vanishes at a fixed point *)
  num0 = numE[lamStarE, cE];
  Print["  numE: ", Length[num0], " monomials; variables ", Variables[num0]];
  chk["A3: numE (a3-lib.wl) is a polynomial in (b1, b2, b3, b4, dz, T3, Q) with rational coefficients", PolynomialQ[num0, Join[{bS[1], bS[2], bS[3], bS[4], dzS, T3S}, QQ]]];
  chk["A3: lambda = T3 - 1/nu at nu = Fnu equals T3 + (b2^4/b1^3) fz(z) (Fnu = b1^3/(b2^4 Btz), Btz = -fz)",
   Together[(T3S - 1/(bS[1]^3/(bS[2]^4 (-fzF[z, al2, A2, A3])))) - lamGen] === 0];
  chk["A3: (1 + c) b1^5 (rho - 1) = numE + b1^5 stat/lambda*, stat = (b2^4/b1^3) dz Pz'(z) = 0 at a fixed point; c = -(4/3) Q6 - (3/4) Q7, lambda* = -27/256",
   Together[(1 + cE) bS[1]^5 (rhoGen[lamStarE, cE] - 1) - (num0 + bS[1]^5 stat/lamStarE)] === 0];
  chk["A3: the identity holds with c a free symbol (c enters only through den and the constant)",
   Together[(1 + xc) bS[1]^5 (rhoGen[lamStarE, xc] - 1) - (numE[lamStarE, xc] + bS[1]^5 stat/lamStarE)] === 0];
  ctrl["A3: with lambda* = -1/4 in rho but numE built with -27/256 the identity fails", Together[(1 + cE) bS[1]^5 (rhoGen[-1/4, cE] - 1) - (num0 + bS[1]^5 stat/lamStarE)] =!= 0];
  ctrl["A3: without the stationarity term (stat) the identity fails (the fixed-point condition Pz'(z) = 0 is used)",
   Together[(1 + cE) bS[1]^5 (rhoGen[lamStarE, cE] - 1) - num0] =!= 0];
  (* leading order by hand (LR8/a4d S8): b2^4/b1^3 = 1 + 4 Q6 - 3 Q7 + .., (9/4) al2 - (16/3) A2: rho - 1 = 4 Q6 - 3 Q7 + (9/4) Q7 - (16/3) Q6 = -(4/3) Q6 - (3/4) Q7 *)
  chk["A3 (hand reading, LR8/a4d S8): at first order, with b2 = 1 + Q6, b1 = 1 + Q7, b3 = b4 = 1, dz = T3 = 0: lambda/lambda* - 1 = -(4/3) Q6 - (3/4) Q7 + O(Q^2)",
   Module[{ex = (lamGen/lamStarE - 1) /. {bS[2] -> 1 + eps Qv[6], bS[1] -> 1 + eps Qv[7], bS[3] -> 1, bS[4] -> 1, dzS -> 0, T3S -> 0, Qv[k_] :> eps Qv[k]}},
    Expand[Normal[Series[ex, {eps, 0, 1}]] /. eps -> 1] === Expand[cE]]]];

summaryExit[];
