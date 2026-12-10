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
(* a3-b.wls [T0] [MODE] [nowrite] -- agent c1-a3 (E8 stage C1, lr8c1): the CERTIFIED enclosure of the critical value of the A3 corner E6&E7
   (label 3, collision f2 = f3 on the quintic arm, level 206).  EXACT RATIONAL ARITHMETIC ONLY in every proof step.  Default T0 = 5.
   MODE = "final" (default: graded Taylor models exact to s-order 6, certified moduli of the order-4 and order-6 parts along the path) or
   "pilot" (exact to s-order 4 = 2 g only, triangle inequality; no data file).  s = e^{-t/2}; s0 a certified rational upper bound of e^{-T0/2}.
   B0  s0; certified pi and cos(pi d/60) enclosures.
   B1  REGION LEMMA D6' (a3-lib.wl regionD6p; identities in a3-a A2) with E7's D6 constants (|al2|, |A2|, |A3| <= 1/100, |Bt - 27/256| <= 1/20):
       big-root separation, root localisation of the four small roots, every multiple root is the top small double root z* near 3/4, exactly
       double, the other two small roots simple, distinct and smaller; so a multiple root of the arm is the collision f2 = f3 and nothing else.
   B2  the wall map F (base -> sigma - R(base, M_q nu); z -> Fz = 3/4 + (5 al2 z^4 - 2 A2 z + A3)/(4 z^2); nu -> Fnu = b1^3/(b2^4 Btz(z))) maps
       an explicit polydisc P(s) (radii K_j s^{n_j}, centre (sigma; 3/4; 256/27)) into itself for EVERY s in (0, s0], strictly; F continuous;
       Brouwer.  The fixed point lies in D6' (B2c), so its double root is the E6&E7 collision.
   B2b contraction (weighted Lipschitz < 1): the fixed point is unique in P(s); continuity in t (implicit function theorem).
   B3  dz := z* - 3/4 at the fixed point: dz = Fz(xs) - 3/4 (xs the fixed point) = w1 + O(s^4), w1 = (45/64) Q7 - (2/3) Q6 (the order-2 part checked exactly),
       |dz - w1| <= Ke s^4 (pass 1), then the graded Taylor model of dz itself (pass 2).
   B4  the value: GTM of numE = (1 + c) b1^5 (rho - 1) (a3-lib numE, identity a3-a A3); all terms of order < 4 = 2 g cancel EXACTLY (this
       certifies c = -(4/3) Q6 - (3/4) Q7, including the new -(3/4) Q7 of the big root); the exact order-4 part = LR8/a1's remainderLead;
       |rho - 1| <= epsBar(s), epsBar(s0) < 1/2, E(t) := epsBar(s)/(1 - epsBar(s0)) >= |Log rho|.
   B5  the compact E polynomial (dominance proved) and data/enc-E6E7.m (final mode, t0 = 5, unless "nowrite").
   B6  the E6&E7 part of Step 5: Re(ell1_3 - ell1_b) bounded away from 0 for the eight other labels, all t >= t0.
   B7  controls (each must FAIL the certified check it targets). *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "a3-lib.wl"}]];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
mode = If[Length[argsB] >= 2 && MemberQ[{"final", "pilot"}, argsB[[2]]], argsB[[2]], "final"];
doWrite = mode === "final" && t0 === 5 && ! MemberQ[argsB, "nowrite"];
nmaxV = If[mode === "final", 6, 4];
phaseOn = mode === "final";
regConst = {1/100, 1/100, 1/100, 1/20};                         (* E7's D6 constants: |al2|, |A2|, |A3| <= 1/100, |Bt - 27/256| <= 1/20 *)
Print["a3-b.wls   ", DateString[], "   t0 = ", t0, "   mode = ", mode, "   nmax = ", nmaxV, "   phase = ", phaseOn, "   write = ", doWrite, "   ", $Version];
chk["B0: the inputs have the sha256 recorded by LR8/a1 (group data, Levi forms 1..8, corner table)", inputShaOK];
rnd[x_] := If[IntegerQ[x] || Head[x] === Rational, Ceiling[x 10^8]/10^8, Print["rnd: not a rational: ", Short[x, 2]]; Abort[]];   (* round a rational UP *)

(* ---------------------------------------------------------------- B0 ---------------------------------------------------------------- *)
section["B0  s0, pi, cos(pi d/60)"];
s0 = sZero[t0];
Print["  s0 = ", s0, " = ", N[s0, 12], " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
chk["B0: e^{-t0/2} < s0 (exact rational certificate: a partial sum of e^{t0/2} exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
ctrl["B0: the candidate s0 - 2/10^6 (< e^{-t0/2}) fails the same certificate", ! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/(s0 - 2/10^6))];
chk["B0: Machin's identity pi/4 = 4 arctan(1/5) - arctan(1/239): (5 + i)^4 (239 - i) = 114244 (1 + i) exactly", Expand[(5 + I)^4 (239 - I)] === 114244 (1 + I)];
chk["B0: certified pi enclosure piLo < piHi (alternating partial sums), width < 10^-25, piHi 59/60 < piLo (pi d/60 in (0, pi) for 0 < d < 60), pi < sqrt 12",
  piLo < piHi && piHi - piLo < 10^-25 && piHi 59/60 < piLo && piLo > 3 && piHi < 22/7 && piHi^2 < 12];
Module[{encs = Table[cosEncl[d], {d, 1, 59}]},
  chk["B0: cos(pi d/60), d = 1..59: rational enclosures lo <= hi with hi - lo < 10^-20", AllTrue[encs, #[[1]] <= #[[2]] && #[[2]] - #[[1]] < 10^-20 &]];
  chk["B0: numerical sanity: N[pi] and N[cos(pi d/60)] lie in the enclosures (not part of the proof)", piLo <= N[Pi, 50] <= piHi && AllTrue[Range[59], encs[[#, 1]] <= N[Cos[Pi #/60], 50] <= encs[[#, 2]] &]]];
ctrl["B0: the enclosure test is not vacuous: with the evaluation points swapped (lower sum at piLo, upper sum at piHi) lo <= hi fails for d = 1",
  ! (cosPS[piLo 1/60, 21] <= cosPS[piHi 1/60, 20])];
gS0 = s0; gCap = nmaxV + 24;
sdev = Table[epRoundUp[epCap[sigHist[baseIdx[[j]], 0], 60, s0], 15], {j, 7}];       (* |sigma_{i_j} - 1| <= sdev_j(s) on (0, s0] *)
sdev3 = epRoundUp[epCap[sigHist[3, 0], 60, s0], 15];
Print["  |sigma - 1| (a1, a2, b4, b3, b2, b1, g): leading orders ", epMin /@ sdev, ";  at s0: ", sci /@ (epAt[#, s0] & /@ sdev), tmL[]];
chk["B0: every ep-poly |sigma_i - 1| has non-negative rational coefficients and integer exponents (histograms of the orbits, capped at s^60 and rounded up)",
  AllTrue[Append[sdev, sdev3], epCheck]];

(* ---------------------------------------------------------------- B1 ---------------------------------------------------------------- *)
section["B1  the region lemma D6' for z^4 - z^3 - al2 z^5 + A2 z^2 - A3 z + Bt, with the big-root separation (exact rational inequalities)"];
showReg[nm_, rg_] := Print["  ", nm, ": a0 = ", rg["a0"], ", A0 = ", rg["A0"], ", B0 = ", rg["B0"], ", C0 = ", rg["C0"], "; R = ", rg["R"], ", rl = ", rg["rl"], ", m = ", rg["m"], ", r = ", rg["r"],
   ":  (S) ", sci[rg["gLo"]], " > ", sci[rg["gUp"]], ";  rho = ", sci[rg["rho"]], " (pass 1: ", sci[rg["rho1"]], ");  |Pz'' - 9/4| <= ", sci[rg["P2dev"]],
   ";  (Ka) Pert(m) = ", sci[rg["pert"]], " vs min|K0| = ", sci[Sqrt[N[rg["minK0"], 20]]], ";  (Kb) pd = ", sci[rg["pd"]], ", qd = ", sci[rg["qd"]], ", Dd = ", sci[rg["Dd"]],
   " < 1/8, mq = ", N[rg["mq"], 4], ", dy = ", N[rg["dy"], 4], ";  allOK = ", rg["allOK"]];
reg = regionD6p @@ regConst;
showReg["D6'", reg];
KeyValueMap[chk["B1 (D6'(1/100, 1/100, 1/100, 1/20)): " <> #1, #2] &, reg["ok"]];
regTry = regionD6p[1/50, 1/50, 1/100, 1/20];
showReg["information: D6'(1/50, 1/50, 1/100, 1/20) (would be needed near t0 = 4)", regTry];
Module[{bad = regionD6p[1/8, 1/100, 1/100, 1/20]},
  ctrl["B1: the region with |al2| <= 1/8 is NOT certified (the certificate can fail)", ! TrueQ[bad["allOK"]]]];
(* a region reaching the lower collisions: C0 = 27/256, so Bt may be tiny.  An exact point there with a double root far from 3/4:
   w = -1/152, a = 1/10^6, A = (3w - 4w^2)/2, B = 4w^3 - 3w^2 - 5a w^4 + 2A w (Pz'(w) = 0), C = -(w^4 - w^3 - a w^5 + A w^2 - B w) (Pz(w) = 0) *)
Module[{w = -1/152, a = 1/10^6, xA, xB, xC, bad = regionD6p[1/100, 1/100, 1/100, 27/256]},
  xA = (3 w - 4 w^2)/2; xB = 4 w^3 - 3 w^2 - 5 a w^4 + 2 xA w; xC = -(w^4 - w^3 - a w^5 + xA w^2 - xB w);
  chk["B1 (control set-up): the exact point a = 10^-6, A = " <> ToString[N[xA, 6], InputForm] <> ", B = " <> ToString[N[xB, 3], InputForm] <> ", C = " <> ToString[N[xC, 6], InputForm] <>
    " lies in the region (1/100, 1/100, 1/100, C0 = 27/256) and Pz has the double root w = -1/152 there (Pz(w) = Pz'(w) = 0 exactly): a lower collision, far from 3/4",
   0 < a <= 1/100 && Abs[xA] <= 1/100 && Abs[xB] <= 1/100 && Abs[xC - 27/256] <= 27/256 && PzF[w, a, xA, xB, xC] == 0 && dfzF[w, a, xA, xB] == 0 && Abs[w - 3/4] > 1/2];
  ctrl["B1: the region with C0 = 27/256 (Bt down to 0, where lower collisions exist: the point above) is NOT certified", ! TrueQ[bad["allOK"]]]];

(* ---------------------------------------------------------------- B2 ---------------------------------------------------------------- *)
section["B2  the wall map: self-map of a polydisc for every s in (0, s0]"];
udevOf[rad_] := Table[rndUp[epAt[sdev[[j]], s0] + rad[[j, 1]] s0^rad[[j, 2]], 15], {j, 7}];     (* |u_j - 1| <= udev_j on (0, s0] *)
baseBnd[udev_] := Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 7}];
Rmaj[i_, udev_, KU_] := majRules[RWcr[[i]], Join[baseBnd[udev], {{Ww, KU, nMq}}, Qbnd]];
uPoly[j_, rad_] := epAdd[sdev[[j]], <|rad[[j, 2]] -> rad[[j, 1]]|>];                           (* |u_j - 1| <= uPoly(s) *)
mapsE[rad_, Kz_, Knu_] := Module[{udev, KU, M, u1, u2, u3, u4, Kal2, KA2, KA3, zmax, zmin, Mz, bdev, bdev0, denNu, B13, B24, Mnu},
   udev = udevOf[rad];
   KU = 256/27 + Knu s0^2;                                       (* |1/w3| = |M_q| |nu| <= KU s^14 *)
   M = Table[Rmaj[baseIdx[[j]], udev, KU], {j, 7}];              (* |F_base_j - sigma_j| = |R_{i_j}| <= M_j(s) *)
   {u4, u3, u2, u1} = udev[[{posB4, posB3, posB2, posB1}]];
   Kal2 = (1 + u2)/(1 - u1)^2;                                  (* |al2| = |Q7 b2/b1^2| <= Kal2 s^2 *)
   KA2 = (1 + u3) (1 + u1)/(1 - u2)^2;                          (* |A2| = |Q6 b3 b1/b2^2| <= KA2 s^2 *)
   KA3 = (1 + u4) (1 + u1)^2/(1 - u2)^3;                        (* |A3| = |Q6^2 Q5 b4 b1^2/b2^3| <= KA3 s^6 *)
   zmax = 3/4 + Kz s0^2; zmin = 3/4 - Kz s0^2;
   Mz = <|2 -> (5 Kal2 zmax^4 + 2 KA2 zmax)/(4 zmin^2), 6 -> KA3/(4 zmin^2)|>;   (* |Fz - 3/4| <= (5|al2||z|^4 + 2|A2||z| + |A3|)/(4|z|^2) *)
   (* |Btz(z) - 27/256| <= |dz|^2 |9/8 + 2 dz + dz^2| + |al2| |z|^5 + |A2| |z|^2 + |A3| |z|  (Btz = -fz, -(z^4 - z^3) - 27/256 = -((9/8) dz^2 + 2 dz^3 + dz^4)) *)
   bdev = epAdd[<|4 -> Kz^2 (9/8 + 2 Kz s0^2 + Kz^2 s0^4)|>, <|2 -> Kal2 zmax^5 + KA2 zmax^2|>, <|6 -> KA3 zmax|>];
   bdev0 = epAt[bdev, s0];
   B13 = epRoundUp[epCap[epBinomDev[uPoly[posB1, rad], 3], 40, s0], 15];   (* |b1^3 - 1| <= (1 + u)^3 - 1 *)
   B24 = epRoundUp[epCap[epBinomDev[uPoly[posB2, rad], 4], 40, s0], 15];   (* |b2^4 - 1| <= (1 + u)^4 - 1 *)
   denNu = (1 - u2)^4 (27/256 - bdev0);                         (* |b2^4 Btz| >= denNu *)
   (* Fnu - 256/27 = [(b1^3 - 1) - (b2^4 - 1) - (256/27) b2^4 (Btz - 27/256)]/(b2^4 Btz) *)
   Mnu = If[denNu > 0 && zmin > 0, epScale[epAdd[B13, B24, epScale[epMul[epAdd[<|0 -> 1|>, B24], bdev], 256/27]], 1/denNu], <|0 -> 10^10|>];
   <|"udev" -> udev, "KU" -> KU, "M" -> M, "Mz" -> Mz, "Mnu" -> Mnu, "Kal2" -> Kal2, "KA2" -> KA2, "KA3" -> KA3, "zmax" -> zmax, "zmin" -> zmin,
     "bdev" -> bdev, "bdev0" -> bdev0, "denNu" -> denNu, "u" -> {u1, u2, u3, u4}|>];
(* the radii are PROPOSED by iterating the majorant maps (factor 2 of slack, rounded up) and VERIFIED by verifyE; pass 0 fixes the base orders *)
selfMapE[] := Module[{rad = ConstantArray[{1/100, 0}, 7], Kz = 2, Knu = 400, mp, it},
   mp = mapsE[rad, Kz, Knu];
   rad = Table[{rnd[2 epBound[mp["M"][[j]], epMin[mp["M"][[j]]], s0]], epMin[mp["M"][[j]]]}, {j, 7}];
   Do[mp = mapsE[rad, Kz, Knu];
    If[! (epMin[mp["Mz"]] >= 2 && epMin[mp["Mnu"]] >= 2), Print["selfMapE: a z- or nu-majorant has order < 2 at iteration ", it]; Abort[]];
    rad = Table[{rnd[2 epBound[mp["M"][[j]], epMin[mp["M"][[j]]], s0]], epMin[mp["M"][[j]]]}, {j, 7}];
    Kz = rnd[2 epBound[mp["Mz"], 2, s0]]; Knu = rnd[2 epBound[mp["Mnu"], 2, s0]], {it, 5}];
   {rad, Kz, Knu}];
verifyE[rad_, Kz_, Knu_] := Module[{mp = mapsE[rad, Kz, Knu], oks, marg},
   oks = <|
     "base: epMin[M_j] >= n_j and M_j(s) <= K_j s^n_j for all s <= s0, j = 1..7 (|R_{i_j}| with |u_k| <= 1 + udev_k, |1/w3| <= KU s^14, |Q_k| = s^(2 d_k))" ->
       AllTrue[Table[epMin[mp["M"][[j]]] >= rad[[j, 2]] && epBound[mp["M"][[j]], rad[[j, 2]], s0] <= rad[[j, 1]], {j, 7}], TrueQ],
     "z: |Fz - 3/4| <= Kz s^2 for all s <= s0" -> (epMin[mp["Mz"]] >= 2 && epBound[mp["Mz"], 2, s0] <= Kz),
     "nu: |Fnu - 256/27| <= Knu s^2 for all s <= s0" -> (epMin[mp["Mnu"]] >= 2 && epBound[mp["Mnu"], 2, s0] <= Knu),
     "domain: |b1 - 1|, |b2 - 1| < 1/10 (al2, A2, A3, Fnu divide by powers of b1, b2; the other base unknowns enter polynomially)" -> (mp["u"][[1]] < 1/10 && mp["u"][[2]] < 1/10),
     "domain: |z - 3/4| <= Kz s0^2 < 1/4 (z != 0, |z| > 1/2)" -> (Kz s0^2 < 1/4),
     "domain: |nu - 256/27| <= Knu s0^2 < 256/27 (nu != 0, w3 = 1/(M_q nu) defined)" -> (Knu s0^2 < 256/27),
     "domain: |Btz - 27/256| <= bdev(s0) < 27/256 and |b2^4 Btz| >= denNu > 0 (Fnu finite)" -> (mp["bdev0"] < 27/256 && mp["denNu"] > 0)|>;
   marg = Join[Table[If[epMin[mp["M"][[j]]] >= rad[[j, 2]], 1 - epBound[mp["M"][[j]], rad[[j, 2]], s0]/rad[[j, 1]], -1], {j, 7}],
     {If[epMin[mp["Mz"]] >= 2, 1 - epBound[mp["Mz"], 2, s0]/Kz, -1], If[epMin[mp["Mnu"]] >= 2, 1 - epBound[mp["Mnu"], 2, s0]/Knu, -1]}];
   <|"mp" -> mp, "ok" -> oks, "margins" -> marg|>];
{rad, Kz, Knu} = selfMapE[];
ver = verifyE[rad, Kz, Knu];
mp = ver["mp"];
Print["  radii of base - sigma {K_j, n_j} (a1, a2, b4, b3, b2, b1, g): ", rad];
Print["  |z - 3/4| <= ", Kz, " s^2 = ", sci[Kz s0^2], " at s0;  |nu - 256/27| <= ", Knu, " s^2 = ", sci[Knu s0^2], " at s0;  |1/w3| <= ", sci[mp["KU"]], " s^14"];
Print["  |al2| <= ", sci[mp["Kal2"]], " s^2, |A2| <= ", sci[mp["KA2"]], " s^2, |A3| <= ", sci[mp["KA3"]], " s^6;  |Btz - 27/256| <= ", sci[mp["bdev0"]], " at s0;  udev at s0: ", sci /@ mp["udev"]];
Print["  self-map margins 1 - bound/radius (base 1..7, z, nu): ", N[ver["margins"], 6], tmL[]];
KeyValueMap[chk["B2 (self-map): " <> #1, #2] &, ver["ok"]];
chk["B2: the self-map is strict (every margin > 0: F maps P(s) into a strictly smaller polydisc, so every fixed point lies in the interior)", AllTrue[ver["margins"], # > 0 &]];
chk["B2: F is continuous on P(s) (polynomials, and quotients by z^2, b1^2, b2^3, b2^4 Btz(z), all bounded away from 0 there) and P(s) is a product of closed discs (compact, convex): Brouwer gives a fixed point x*(s) for every s in (0, s0]",
  AllTrue[Values[ver["ok"]], TrueQ]];

section["B2c  the fixed point lies in D6': its double root is the collision f2 = f3 (the alpha_6 wall), not another collision"];
Module[{a0 = mp["Kal2"] s0^2, A0x = mp["KA2"] s0^2, B0x = mp["KA3"] s0^6, C0x = mp["bdev0"]},
  Print["  at x*: |al2| <= ", sci[a0], " (D6': ", regConst[[1]], ", margin ", N[regConst[[1]]/a0, 4], "), |A2| <= ", sci[A0x], " (margin ", N[regConst[[2]]/A0x, 4], "), |A3| <= ", sci[B0x],
   ", |Bt - 27/256| = |Btz(z*) - 27/256| <= ", sci[C0x], " (D6': ", regConst[[4]], ")"];
  chk["B2c: at the fixed point Bt = b1^3/(nu b2^4) = Btz(z*) (nu = Fnu) and (al2, A2, A3, Bt) lies in D6' for every s <= s0: |al2| <= Kal2 s0^2 <= 1/100, |A2| <= KA2 s0^2 <= 1/100, |A3| <= KA3 s0^6 <= 1/100, |Bt - 27/256| <= bdev(s0) <= 1/20; and al2 = Q7 b2/b1^2 != 0",
   reg["allOK"] && a0 <= regConst[[1]] && A0x <= regConst[[2]] && B0x <= regConst[[3]] && C0x <= regConst[[4]] && mp["u"][[2]] < 1];
  chk["B2c: hence (D6') the arm P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf at x* has exactly one multiple root v* = al2 z* (z* the fixed point's z: Pz(z*) = Pz'(z*) = 0, a3-a A2), exactly double, |z* - 3/4| <= rho; one root vB with |vB| > 1/2 > |v*|; the other two simple, distinct, |v| < |al2| m < |v*|: f1 > f2 = f3 > f4, f5 in modulus (f = b1 v): the E6&E7 collision on the alpha_6 wall, no other coincidence",
   reg["allOK"]];
  Print["  INFO: |z* - 3/4| <= min(rho, Kz s0^2) = min(", sci[reg["rho"]], ", ", sci[Kz s0^2], ")"]];

(* ---------------------------------------------------------------- B2b ---------------------------------------------------------------- *)
section["B2b  contraction of the wall map on P(s): uniqueness of the fixed point, continuity in t"];
(* weighted max norm ||x|| = max_i |x_i|/r_i(s); L_i(s) := sum_k sup_P |dF_i/dx_k| r_k(s)/r_i(s), s-polys; if all exponents are >= 0 then
   L_i(s) <= L_i(s0), and max_i L_i(s0) < 1 makes F a contraction of the convex P(s) for every s in (0, s0] (F holomorphic there). *)
dRules[cr_List, k_Integer] := Select[Map[{#[[1]] - UnitVector[16, k], #[[2]] #[[1, k]]} &, cr], #[[1, k]] >= 0 &];
lipE[rad_, Kz_, Knu_, mp_] := Module[{udev = mp["udev"], KU = mp["KU"], bnds, u1, u2, u3, u4, Kal2 = mp["Kal2"], KA2 = mp["KA2"], KA3 = mp["KA3"], zmax = mp["zmax"],
    zmin = mp["zmin"], denNu = mp["denNu"], dmat, rr, L, Ppz, YB1, YB2},
   {u1, u2, u3, u4} = mp["u"];
   bnds = Join[baseBnd[udev], {{Ww, KU, nMq}}, Qbnd];
   dmat = ConstantArray[<||>, {9, 9}];
   Do[dmat[[j, l]] = majRules[dRules[RWcr[[baseIdx[[j]]]], l], bnds], {j, 7}, {l, 7}];                    (* d(sigma_j - R_j)/d base_l *)
   Do[dmat[[j, 9]] = epMul[<|nMq -> 1|>, majRules[dRules[RWcr[[baseIdx[[j]]]], 8], bnds]], {j, 7}];        (* d/dnu = M_q d/d(1/w3), |M_q| = s^14 *)
   (* the z row: Fz = 3/4 + (5/4) al2 z^2 - A2/(2z) + A3/(4 z^2) *)
   dmat[[8, 8]] = <|2 -> (5/2) Kal2 zmax + KA2/(2 zmin^2), 6 -> KA3/(2 zmin^3)|>;
   dmat[[8, posB1]] = <|2 -> ((5/2) Kal2 zmax^2 + KA2/(2 zmin))/(1 - u1), 6 -> KA3/(2 zmin^2 (1 - u1))|>;
   dmat[[8, posB2]] = <|2 -> ((5/4) Kal2 zmax^2 + KA2/zmin)/(1 - u2), 6 -> 3 KA3/(4 zmin^2 (1 - u2))|>;
   dmat[[8, posB3]] = <|2 -> (1 + u1)/(2 zmin (1 - u2)^2)|>;
   dmat[[8, posB4]] = <|6 -> (1 + u1)^2/(4 zmin^2 (1 - u2)^3)|>;
   (* the nu row: Fnu = b1^3/Y, Y = b2^4 Btz(z) = b2^4 (z^3 - z^4) + Q7 b2^5 z^5/b1^2 - Q6 b3 b1 b2^2 z^2 + Q6^2 Q5 b4 b1^2 b2 z, |Y| >= denNu;
      Y_z = -b2^4 Pz'(z), |Pz'(z)| <= |z|^2 |4z - 3| + 5|al2||z|^4 + 2|A2||z| + |A3| *)
   Ppz = <|2 -> 4 zmax^2 Kz + 5 Kal2 zmax^4 + 2 KA2 zmax, 6 -> KA3|>;
   dmat[[9, 8]] = epScale[Ppz, (1 + u1)^3 (1 + u2)^4/denNu^2];
   YB1 = <|2 -> 2 (1 + u2)^5 zmax^5/(1 - u1)^3 + (1 + u3) (1 + u2)^2 zmax^2, 6 -> 2 (1 + u4) (1 + u1) (1 + u2) zmax|>;
   dmat[[9, posB1]] = epAdd[<|0 -> 3 (1 + u1)^2/denNu|>, epScale[YB1, (1 + u1)^3/denNu^2]];
   YB2 = <|0 -> 4 (1 + u2)^3 zmax^3 (1/4 + Kz s0^2), 2 -> 5 (1 + u2)^4 zmax^5/(1 - u1)^2 + 2 (1 + u3) (1 + u1) (1 + u2) zmax^2, 6 -> (1 + u4) (1 + u1)^2 zmax|>;
   dmat[[9, posB2]] = epScale[YB2, (1 + u1)^3/denNu^2];
   dmat[[9, posB3]] = <|2 -> (1 + u1)^4 (1 + u2)^2 zmax^2/denNu^2|>;
   dmat[[9, posB4]] = <|6 -> (1 + u1)^5 (1 + u2) zmax/denNu^2|>;
   rr = Join[rad, {{Kz, 2}, {Knu, 2}}];
   L = Table[Fold[epAdd, <||>, Table[If[Length[dmat[[i, k]]] == 0, <||>, epMul[dmat[[i, k]], <|rr[[k, 2]] - rr[[i, 2]] -> rr[[k, 1]]/rr[[i, 1]]|>]], {k, 9}]], {i, 9}];
   <|"L" -> L, "minOrd" -> Min[epMin /@ L], "Lip" -> If[Min[epMin /@ L] >= 0, Max[Table[epBound[L[[i]], 0, s0], {i, 9}]], $Failed]|>];
lip = lipE[rad, Kz, Knu, mp];
Print["  weighted Lipschitz bound of F on P(s): min exponent ", lip["minOrd"], ", max_i L_i(s0) = ", If[lip["Lip"] === $Failed, "n/a", sci[lip["Lip"]]],
  ";  rows at s0: ", If[lip["Lip"] === $Failed, "n/a", sci /@ Table[epBound[lip["L"][[i]], 0, s0], {i, 9}]], tmL[]];
chk["B2b: every L_i(s) is an s-poly with non-negative rational coefficients and all exponents >= 0, and max_i L_i(s0) < 1: F is a contraction of P(s) for every s in (0, s0]; so the fixed point x*(t) is UNIQUE in P(s(t))",
  lip["Lip"] =!= $Failed && lip["Lip"] < 1 && AllTrue[lip["L"], epCheck]];
chk["B2b: continuity: F, the centre and the radii depend continuously (analytically) on t, the self-map is strict (B2), so x*(t) lies in the interior of P(s(t)); I - DF is invertible (||DF|| < 1), and by the implicit function theorem and uniqueness x*(t), hence u_3(t), is continuous (analytic) in t >= t0",
  lip["Lip"] =!= $Failed && lip["Lip"] < 1 && AllTrue[ver["margins"], # > 0 &]];

(* ---------------------------------------------------------------- B3 ---------------------------------------------------------------- *)
section["B3  dz = z* - 3/4 at the fixed point: dz = w1 + O(s^4), then its graded Taylor model"];
R3maj = Rmaj[3, mp["udev"], mp["KU"]];
T3maj = epMul[<|nMq -> 1|>, epAdd[<|0 -> 1|>, sdev3, R3maj]];      (* |T3| = |M_q| |sigma_3 - R_3| <= s^14 (1 + |sigma_3 - 1| + |R_3|) *)
KT3 = rndUp[epBound[T3maj, nMq, s0], 15];
Print["  |T3| = |M_q (sigma_3 - R_3)| <= ", sci[KT3], " s^14;  |R_3| <= ", sci[epBound[R3maj, epMin[R3maj], s0]], " s^", epMin[R3maj]];
vvB = Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 7}];
(* the GTM of Fz - 3/4 = (5/4) al2 z^2 - A2/(2z) + A3/(4 z^2) at a point of P(s), for a given GTM dzG of z - 3/4 *)
fzStep[gs_, nm_, dzG_] := Module[{B, x1, x2, ib1, ib2, al2G, A2G, A3G, zG, iz, iz2, G, g},
   g[e_] := gtm[e, gs, nm];
   B = Table[gtmAdd[gtmSigma[baseIdx[[j]], nm], g[vv[j]]], {j, 7}];     (* u_j = sigma_{i_j} + v_j *)
   x1 = gtmAdd[B[[posB1]], {-1, <||>}]; x2 = gtmAdd[B[[posB2]], {-1, <||>}];
   ib1 = gtmInv1[x1, gs, nm, Floor[nm/2], s0]; ib2 = gtmInv1[x2, gs, nm, Floor[nm/2], s0];     (* x1, x2 of s-order >= 2 *)
   al2G = gtmMulL[{g[Qv[7]], B[[posB2]], ib1, ib1}, gs, nm];
   A2G = gtmMulL[{g[Qv[6]], B[[posB3]], B[[posB1]], ib2, ib2}, gs, nm];
   A3G = gtmMulL[{g[Qv[6]^2 Qv[5]], B[[posB4]], B[[posB1]], B[[posB1]], ib2, ib2, ib2}, gs, nm];
   zG = gtmAdd[{3/4, <||>}, dzG];
   iz = gtmScal[gtmInv1[gtmScal[dzG, 4/3], gs, nm, Floor[nm/2], s0], 4/3];      (* 1/z = (4/3)/(1 + (4/3) dz), dz of s-order >= 2 *)
   iz2 = gtmMul[iz, iz, gs, nm];
   G = gtmAdd[gtmScal[gtmMulL[{al2G, zG, zG}, gs, nm], 5/4], gtmScal[gtmMul[A2G, iz, gs, nm], -1/2], gtmScal[gtmMul[A3G, iz2, gs, nm], 1/4]];
   <|"G" -> G, "B" -> B|>];
(* pass 1: dz a graded symbol with the polydisc bound Kz s^2 *)
gs1 = Join[Qbnd, vvB, {{dzS, Kz, 2}}];
st1 = fzStep[gs1, nmaxV, gtm[dzS, gs1, nmaxV]];
G1 = st1["G"];
e1 = gtmAdd[G1, gtmNeg[gtm[w1E, gs1, nmaxV]]];
e1Maj = epTidy[gtmBound[e1, gs1]];
Print["  pass 1: exact part of Fz - 3/4 of s-order 2: ", InputForm[homPart[G1[[1]], gs1, 2]], ";  of order 0: ", InputForm[homPart[G1[[1]], gs1, 0]], tmL[]];
chk["B3: the order-0 part of Fz - 3/4 vanishes and its order-2 part is EXACTLY w1 = (45/64) Q7 - (2/3) Q6 (identity of polynomials in independent symbols)",
  homPart[G1[[1]], gs1, 0] === 0 && Expand[homPart[G1[[1]], gs1, 2] - w1E] === 0];
chk["B3: |Fz(x) - 3/4 - w1| <= e1Maj(s), an s-poly with non-negative coefficients and all exponents >= 4, for every x in P(s), s <= s0", epCheck[e1Maj] && epMin[e1Maj] >= 4];
Ke = rndUp[epBound[e1Maj, 4, s0], 15];
Print["  |dz - w1| <= Ke s^4, Ke = ", sci[Ke], "  (at the fixed point dz = Fz(x*) - 3/4 with x* in P(s));  |w1| <= (45/64 + 2/3) s^2"];
(* pass 2: dz = w1 + eS, |eS| <= Ke s^4 (pass 1): for every x in P(s) with |z - 3/4 - w1| <= Ke s^4, |Fz(x) - 3/4 - w1| <= Ke2 s^4; at the
   fixed point z - 3/4 = Fz(xs) - 3/4, so |dz - w1| <= Ke2 s^4 there.  Pass 3: the same with eS bounded by Ke2; its GTM is the GTM of dz at the
   fixed point used in the value step (T3S enters the value). *)
gsOf[K_] := Join[Qbnd, vvB, {{eS, K, 4}, {T3S, KT3, nMq}}];
gs2 = gsOf[Ke];
st2 = fzStep[gs2, nmaxV, gtmAdd[gtm[w1E, gs2, nmaxV], gtm[eS, gs2, nmaxV]]];
e2Maj = epTidy[gtmBound[gtmAdd[st2["G"], gtmNeg[gtm[w1E, gs2, nmaxV]]], gs2]];
chk["B3: pass 2 reproduces the order-2 part w1 exactly and |dz - w1| <= Ke2 s^4 at the fixed point (an s-poly of order >= 4)",
  homPart[st2["G"][[1]], gs2, 0] === 0 && Expand[homPart[st2["G"][[1]], gs2, 2] - w1E] === 0 && epMin[e2Maj] >= 4 && epCheck[e2Maj]];
Ke2 = Min[Ke, rndUp[epBound[e2Maj, 4, s0], 15]];
gsV = gsOf[Ke2];
chk["B3/B4: every graded symbol has a non-negative rational bound K and a non-negative integer order n (|symbol| <= K s^n on (0, s0])",
  AllTrue[gsV, (Element[#[[2]], Rationals] && #[[2]] >= 0 && IntegerQ[#[[3]]] && #[[3]] >= 0) &]];
st3 = fzStep[gsV, nmaxV, gtmAdd[gtm[w1E, gsV, nmaxV], gtm[eS, gsV, nmaxV]]];
dzV = st3["G"];                                                     (* the GTM of dz = Fz(xs) - 3/4 (xs the fixed point) at the fixed point *)
e3Maj = epTidy[gtmBound[gtmAdd[dzV, gtmNeg[gtm[w1E, gsV, nmaxV]]], gsV]];
Print["  pass 2: |dz - w1| <= Ke2 s^4, Ke2 = ", sci[Ke2], ";  pass 3: exact part of dz: ", Length[CoefficientRules[dzV[[1]], gsV[[All, 1]]]], " monomials, order-4 part ",
  InputForm[homPart[dzV[[1]], gsV, 4]], ";  |dz - w1| <= ", sci[epBound[e3Maj, 4, s0]], " s^4", tmL[]];
chk["B3: pass 3 reproduces the order-2 part w1 exactly and |dz - w1| = O(s^4)", homPart[dzV[[1]], gsV, 0] === 0 && Expand[homPart[dzV[[1]], gsV, 2] - w1E] === 0 && epMin[e3Maj] >= 4];
st2 = st3;

(* ---------------------------------------------------------------- B4 ---------------------------------------------------------------- *)
section["B4  the value: graded Taylor model of numE = (1 + c) b1^5 (rho - 1) to s-order " <> ToString[nmaxV] <> " (all orders < 4 = 2 g must cancel exactly)"];
atomsV = <|bS[1] -> st2["B"][[posB1]], bS[2] -> st2["B"][[posB2]], bS[3] -> st2["B"][[posB3]], bS[4] -> st2["B"][[posB4]], dzS -> dzV, T3S -> gtm[T3S, gsV, nmaxV]|>;
gtmOfNum[num_] := Module[{vars = Keys[atomsV], cr, powT, res = {0, <||>}},
   powT[k_, 0] := {1, <||>}; powT[k_, e_] := powT[k, e] = gtmPow[atomsV[vars[[k]]], e, gsV, nmaxV];
   If[! PolynomialQ[num, Join[vars, QQ]], Print["gtmOfNum: not a polynomial"]; Abort[]];
   cr = CoefficientRules[num, vars];
   Do[Module[{ex = term[[1]], f = gtm[term[[2]], gsV, nmaxV]},
      Do[If[ex[[k]] > 0, f = gtmMul[f, powT[k, ex[[k]]], gsV, nmaxV]], {k, Length[vars]}];
      res = gtmAdd[res, f]], {term, cr}];
   res];
(* the value step for given lambda*, c (controls use wrong ones) *)
valueStep[lamS_, cc_] := Module[{N0 = gtmOfNum[numE[lamS, cc]], low, epN0, P4, P6, rest, pb4 = None, pb6 = None, epN},
   low = N0[[1]]; epN0 = gtmBound[N0, gsV];
   P4 = homPart[low, gsV, 4]; P6 = If[nmaxV >= 6, homPart[low, gsV, 6], 0];
   epN = epN0;
   If[phaseOn && epMin[epN0] >= 4,
    If[! (P4 === 0) && FreeQ[P4, vv | eS | T3S], pb4 = phaseAbsBound[P4]];
    If[! (P6 === 0) && FreeQ[P6, vv | eS | T3S], pb6 = phaseAbsBound[P6]];
    rest = Expand[low - If[pb4 === None, 0, P4] - If[pb6 === None, 0, P6]];
    epN = epAdd[If[pb4 === None, <||>, <|4 -> pb4["zU"]|>], If[pb6 === None, <||>, <|6 -> pb6["zU"]|>], majPoly[rest, gsV], N0[[2]]]];
   <|"N0" -> N0, "low" -> low, "epN0" -> epN0, "epN" -> epN, "P4" -> P4, "P6" -> P6, "pb4" -> pb4, "pb6" -> pb6, "cancel" -> (epMin[epN0] >= 4),
     "lowBelow" -> Expand[Sum[homPart[low, gsV, n], {n, 0, 3}]]|>];
tV = AbsoluteTime[];
vs = valueStep[lamStarE, cE];
Print["  numE: ", Length[numE[lamStarE, cE]], " monomials;  exact part of the GTM: ", Length[CoefficientRules[vs["low"], gsV[[All, 1]]]], " monomials;  remainder from order ",
  epMin[vs["N0"][[2]]], "   [", Round[AbsoluteTime[] - tV, 0.1], " s]"];
Print["  exact order-4 part: ", InputForm[vs["P4"]]];
If[nmaxV >= 6, Print["  exact order-6 part: ", InputForm[vs["P6"]]]];
chk["B4: all terms of (1 + c) b1^5 (rho - 1) of s-order < 4 = 2 g cancel EXACTLY (the exact part has no monomial of order < 4; the remainder has order > nmax): the first correction c = -(4/3) Q6 - (3/4) Q7 is right, including the -(3/4) Q7 of the big root",
  vs["cancel"] && vs["lowBelow"] === 0];
chk["B4: the exact order-4 part equals LR8/a1's remainderLead -(4/3) Q5 Q6 + (2/27) Q6^2 + (11/12) Q6 Q7 + (3/128) Q7^2 (an independent series computation)",
  Expand[vs["P4"] - remLeadE] === 0];
If[phaseOn,
  Module[{pb4 = vs["pb4"], pb6 = vs["pb6"]},
   Print["  along the path: order-4 part = z4 s^4, |z4| <= ", sci[pb4["zU"]], " (numerically ", sci[pb4["zNum"]], "; triangle ", sci[pb4["triangle"]], ");  order-6 part = z6 s^6, |z6| <= ",
    If[pb6 === None, "n/a", sci[pb6["zU"]] <> " (numerically " <> sci[pb6["zNum"]] <> "; triangle " <> sci[pb6["triangle"]] <> ")"]];
   chk["B4: along the path the order-4 part is z4 s^4 with |z4| <= zU4 (certified: zU4^2 >= U4 >= |z4|^2, U4 from rational enclosures of pi and cos(pi d/60))",
    pb4 =!= None && pb4["zU"] > 0 && pb4["zU"]^2 >= pb4["U"] && pb4["order"] == 4];
   chk["B4: the order-6 part is a polynomial in Q only (no vv, e, T3) and along the path z6 s^6 with |z6| <= zU6 (certified likewise)",
    pb6 =!= None && pb6["zU"] > 0 && pb6["zU"]^2 >= pb6["U"] && pb6["order"] == 6]]];
chk["B4: the bound epN of |numE| is an s-poly with non-negative rational coefficients and all exponents >= 4", epCheck[vs["epN"]] && epMin[vs["epN"]] >= 4];
Print["  diagnostic: |numE| <= epN(s), first coefficients {order, K}: ", N[Take[SortBy[Normal[vs["epN"]] /. Rule -> List, First], UpTo[6]], 5],
  ";  of which the GTM remainder: ", N[Take[SortBy[Normal[vs["N0"][[2]]] /. Rule -> List, First], UpTo[4]], 5]];
cmax = epAt[majPoly[cE, Qbnd], s0];
den0 = (1 - cmax) (1 - mp["u"][[1]])^5;                            (* |den| = |1 + c| |b1|^5 >= (1 - |c|)(1 - |b1 - 1|)^5 *)
chk["B4: |den| = |(1 + c) b1^5| >= den0 = " <> sci[den0] <> " > 0 on (0, s0] (|c| <= (4/3 + 3/4) s0^2 = " <> sci[cmax] <> " < 1, |b1 - 1| <= udev < 1/10)", den0 > 0 && cmax < 1];
epsBar = epScale[vs["epN"], 1/den0];
e0 = rndUp[epAt[epsBar, s0], 15];
chk["B4: epsBar(s0) < 1/2 (so |rho - 1| <= epsBar(s) <= epsBar(s0) < 1/2, rho != 0, Log rho principal, |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(s)/(1 - epsBar(s0)))", e0 < 1/2];
Efull = epScale[epsBar, 1/(1 - e0)];
Kstar = epBound[Efull, 4, s0];
Print["  |rho - 1| <= epsBar(s) <= ", sci[epBound[epsBar, 4, s0]], " s^4 on (0, s0];  E(t) <= ", sci[Kstar], " e^{-2 t} (t >= ", t0, ");  E(t0) = ", sci[epAt[Efull, s0]],
  ";  s^4, s^6 coefficients of E: ", sci[Lookup[Efull, 4, 0]], ", ", sci[Lookup[Efull, 6, 0]], tmL[]];
chk["B4: E(s) = epsBar(s)/(1 - epsBar(s0)) has non-negative rational coefficients and all exponents >= 4 = 2 g", epCheck[Efull] && epMin[Efull] >= 4];

(* ---------------------------------------------------------------- B5 ---------------------------------------------------------------- *)
section["B5  the compact E polynomial and the data file"];
capOrd = 12;
Ecap0 = epCap[Efull, capOrd, s0];
Ecap = epRoundUp[Ecap0, 12];
chk["B5: dominance on (0, s0]: the stored E (terms of order > 12 moved to s^12 with K s0^(n - 12), every coefficient rounded UP to 12 digits) >= E(s) for every s in (0, s0]; exponents >= 4",
  AllTrue[Keys[Ecap0], Ecap[#] >= Ecap0[#] &] && Sort[Keys[Ecap]] === Sort[Keys[Ecap0]] && epMin[Ecap] >= 4 && epCheck[Ecap] && Max[Keys[Ecap]] <= capOrd];
EcapT0 = epAt[Ecap, s0];
Print["  E_3(t) <= ", InputForm[epToPoly[Ecap, Global`s]], "  (s = e^{-t/2}, t >= ", t0, ");  E_3(t0) <= ", sci[EcapT0], ";  E_3(6) <= ", sci[epAt[Ecap, 1/E^3]], ";  E_3(10) <= ", sci[epAt[Ecap, 1/E^5]]];
chk["B5: E_3(t0) < 10^-3 (the E6 criterion; in particular E <= E(t0) < 1/2 < pi for t >= t0)", EcapT0 < 10^-3];
chk["B5: |c| <= cmax < 1/50 on t >= t0 (the principal Log(1 + c) in ell1 is analytic in t)", cmax < 1/50];

(* ---------------------------------------------------------------- B6 ---------------------------------------------------------------- *)
section["B6  the E6&E7 part of Step 5: D_3(t) is far from the other eight sets in Re log Lambda (conditional on their E_b)"];
(* Re ell1_b(t) = L_b t + log|lambda*_b| + Re Log(1 + c_b(t)).  |log|lambda*||: log 4 < 3/2, log(27/4) < 2, log(256/27) < 23/10, log(3125/256) < 13/5
   (y < expPS[x] < e^x), |log|1 -+ r|^2| <= 2 s/(1 - s) (C pair, |r| = s); |Re Log(1 + c)| <= cbar/(1 - cbar), cbar >= |c_b| for all b on (0, s0].
   For t >= t0: |Re(ell1_3 - ell1_b)| >= |206 - L_b| t0 - lstar(E6&E7) - lstar(b) - 2 cbar/(1 - cbar) (|206 - L_b| >= 2, increasing in t). *)
sepE = Module[{corn = cornersE8["corners"], others, cbar, lstarUB, sep},
   chk["B6: e^{3/2} > 4, e^2 > 27/4, e^{23/10} > 256/27, e^{13/5} > 3125/256 (partial sums of the exponential series, all terms positive)",
    expPS[3/2] > 4 && expPS[2] > 27/4 && expPS[23/10] > 256/27 && expPS[13/5] > 3125/256];
   others = DeleteCases[Keys[corn], corE];
   cbar = Max[Table[epAt[majPoly[corn[b]["c"] /. Global`r -> rS, Append[Qbnd, {rS, 1, 1}]], s0], {b, Keys[corn]}]];
   lstarUB[b_] := Switch[corn[b]["model"], "C", 2 s0/(1 - s0), "A1", 3/2, "A2", 2, "A3", 23/10, "A4", 13/5];
   chk["B6: the corner table models and lambda* used in the bound: C: (1 -+ r)^2, A1: -1/4, A2: 4/27, A3: -27/256 (E6&E7 only), A4: 256/3125 (p7 only)",
    AllTrue[others, MemberQ[{"C", "A1", "A2", "A4"}, corn[#]["model"]] &] && corn[corE]["model"] === "A3" &&
     AllTrue[others, Switch[corn[#]["model"], "A1", corn[#]["lambdaStar"] === -1/4, "A2", corn[#]["lambdaStar"] === 4/27, "A4", corn[#]["lambdaStar"] === 256/3125,
        "C", MemberQ[{(1 - Global`r)^2, (1 + Global`r)^2}, corn[#]["lambdaStar"]], _, False] &]];
   sep = Table[b -> Abs[206 - corn[b]["level"]] t0 - lstarUB[corE] - lstarUB[b] - 2 cbar/(1 - cbar), {b, others}];
   Print["  cbar = ", sci[cbar], ";  lower bounds of |Re(ell1_3 - ell1_b)| for t >= t0: ", Map[#[[1]] -> N[#[[2]], 5] &, sep]];
   chk["B6: every other level differs from 206 (|206 - L_b| >= 2: p1 at 204, p7 at 210)", AllTrue[others, Abs[206 - corn[#]["level"]] >= 2 &]];
   chk["B6: for every other label b and every t >= t0, |Re(ell1_3(t) - ell1_b(t))| >= " <> ToString[N[Min[sep[[All, 2]]], 4]] <> " > 0; so D_3(t) and D_b(t) are disjoint whenever E_3(t) + E_b(t) is smaller",
    Min[sep[[All, 2]]] > 0 && cbar < 1/10];
   <|"cbar" -> cbar, "sep" -> Association[sep]|>];

(* ---------------------------------------------------------------- data file ---------------------------------------------------------------- *)
If[doWrite,
  section["the data file data/enc-E6E7.m"];
  Module[{scr, inps, cT, ell1, out, outFile},
   scr = Table[{f, sha[FileNameJoin[{myDir, f}]]}, {f, {"a3-lib.wl", "a3-a.wls", "a3-b.wls"}}];
   inps = KeyValueMap[{#1, FileNameTake[#2[[1]]], #2[[2]]} &, inputFiles];
   cT = cE /. Qv[kk_] :> Exp[2 Pi I marks[[kk]]/120] Exp[-dd[[kk]] Global`t];
   ell1 = Function @@ {Global`t, levelE Global`t + I Pi phaseOverPiE + logLamStarCanE + Log[1 + cT]};
   out = <|"corner" -> corE, "label" -> "3", "labelStatus" -> "NUM (LR8/a1); certified only by C2", "model" -> "A3", "arm" -> {4, 5, 6, 7}, "cornerArm" -> "f2 = f3",
     "level" -> levelE, "t0" -> t0, "s0" -> s0,
     "s0certificate" -> "Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0 (exact; all terms positive), hence e^{-t0/2} < s0",
     "Epoly" -> epToPoly[Ecap, Global`s],
     "EpolyNote" -> "E_3(t) = Epoly with s = e^{-t/2}; non-negative rational coefficients, exponents >= 2 g = 4; a bound for |theta_3(t)| = |Log rho_3(t)| valid for 0 < s <= s0 (t >= t0) along X(t) = xi + t d; capped at s^12 and rounded up from the computed polynomial E = epsBar/(1 - epsBar(s0))",
     "EbAtT0" -> EcapT0, "EbAtT0Upper" -> rndUp[EcapT0, 6], "K" -> rndUp[epBound[Ecap, 4, s0], 8], "KNote" -> "E_3(t) <= K e^{-2 t} for t >= t0",
     "gb" -> gE, "cb" -> cE, "cbAlongPath" -> -(4/3) Exp[I Pi/20] Global`s^2 - (3/4) Exp[I Pi/30] Global`s^2, "lamstar" -> lamStarE, "logLamStarCan" -> logLamStarCanE,
     "phaseOverPi" -> phaseOverPiE, "Mp" -> MqE, "kappaLog" -> Function[{Global`t}, 206 Global`t - (587/60) Pi I],
     "ell1" -> ell1,
     "ell1Note" -> "ell1_3(t) = 206 t + i pi (-587/60) + (i pi - log(256/27)) + Log(1 + c(t)), c = -(4/3) Q6 - (3/4) Q7, Q_k = e^{2 pi i marks_k/120} e^{-d_k t}, principal Log (|c| <= cmax < 1/50 for t >= t0); exp(ell1_3) = kappa_p lambda* (1 + c)",
     "polydisc" -> <|"unknowns" -> "x = (a1, a2, b4, b3, b2, b1, g; z; nu): the base unknowns, z = v*/al2 (v* the double root of the quintic arm in v = mu/b1), nu = (1/w3)/M_q, M_q = Q4 Q5^2 Q6^3",
       "centre" -> "(sigma_1, sigma_2, sigma_4, sigma_5, sigma_6, sigma_7, sigma_8; 3/4; 256/27), sigma_i = S_i(Q, 1)",
       "baseRadii" -> rad, "zRadius" -> {Kz, 2}, "nuRadius" -> {Knu, 2}, "meaning" -> "{K, n}: |x_j - centre_j| <= K s^n for every s in (0, s0]",
       "dzRefined" -> <|"w1" -> w1E, "Ke" -> Ke2, "KePass1" -> Ke, "meaning" -> "at the fixed point |z* - 3/4 - w1| <= Ke s^4 (pass 2; pass 1 gave KePass1)"|>,
       "wallMap" -> "base -> sigma - R(base, M_q nu); z -> 3/4 + (5 al2 z^4 - 2 A2 z + A3)/(4 z^2); nu -> b1^3/(b2^4 Btz(z)), Btz = -(z^4 - z^3 - al2 z^5 + A2 z^2 - A3 z), al2 = Q7 b2/b1^2, A2 = Q6 b3 b1/b2^2, A3 = Q6^2 Q5 b4 b1^2/b2^3",
       "udev" -> mp["udev"], "selfMapMargins" -> ver["margins"], "lipschitzF" -> lip["Lip"], "uniqueFixedPoint" -> True, "T3bound" -> {KT3, nMq}|>,
     "region" -> <|"a0" -> regConst[[1]], "A0" -> regConst[[2]], "B0" -> regConst[[3]], "C0" -> regConst[[4]], "rho" -> reg["rho"], "m" -> reg["m"], "R" -> reg["R"],
       "meaning" -> "D6' = {0 < |al2| <= a0, |A2| <= A0, |A3| <= B0, |Bt - 27/256| <= C0}: the quintic arm has one root vB with |vB| > 1/2 and four of modulus < 1/2 (= al2 times the roots of Pz in |z| < R); every multiple root is al2 z*, |z* - 3/4| <= rho, exactly double, the other two small roots simple, distinct, of modulus < |al2| m < |al2 z*|: the collision f2 = f3 and no other",
       "atFixedPoint" -> <|"al2" -> mp["Kal2"] s0^2, "A2" -> mp["KA2"] s0^2, "A3" -> mp["KA3"] s0^6, "Bt" -> mp["bdev0"]|>|>,
     "rhoBound" -> <|"epsBarAtS0" -> e0, "den0" -> den0, "numLeading" -> vs["P4"], "leadingModulusBound" -> If[vs["pb4"] === None, None, vs["pb4"]["zU"]],
       "leadingModulusNumeric" -> If[vs["pb4"] === None, None, "NUM " <> sci[vs["pb4"]["zNum"]]], "order6ModulusBound" -> If[vs["pb6"] === None, None, vs["pb6"]["zU"]], "cmax" -> cmax|>,
     "separation" -> <|"cbar" -> sepE["cbar"], "lowerBounds" -> sepE["sep"], "meaning" -> "|Re(ell1_3(t) - ell1_b(t))| >= value for all t >= t0"|>,
     "method" -> "a3-b.wls 5 final (nmax 6; certified moduli of the order-4 and order-6 parts of numE along the path)",
     "scripts" -> scr, "inputs" -> inps,
     "status" -> "CERTIFIED-LOCAL",
     "hypotheses" -> "H1 S_i = s_i + R_i (LR8/a1 full expansion for i != 3, EXACT; S_3 PENDING: the Stanage task of lr8c1, role c1-pre); H2 the converse direction (a base solution gives a fibre point; the arm algebra EXACT in a3-a A2, the rest HAND as E6/E7 Step 1); H3 the walls (EXACT, a3-a A2: f2 = f3 is the alpha_6 wall); H4 a root of D(.; t) iff the fibre meets a reflection wall (E6's lem:E6Isamedisc (a), for the assembly)",
     "note" -> "agent c1-a3 (E8 stage C1, lr8c1, 15 Oct 2026). For every t >= t0 the closed set D_3(t) = exp(ell1_3(t) + closed disc(0, E_3(t))) contains a root of D(.; t): u_3(t) = kappa_p lambda* (1 + c) rho_3, the Lambda-value of the UNIQUE fixed point in the polydisc of the E6&E7 wall map (z = v/al2: E7's A3 wall map plus -al2 z^5; no deflation), a point of the fibre on the alpha_6 wall with the collision f2 = f3 of the 2nd and 3rd largest roots of the quintic arm (region lemma D6' with the big-root separation; no other coincidence), |Log rho_3| <= E_3(t); u_3 is continuous (analytic) in t >= t0. The exact cancellation below s^4 certifies c = -(4/3) Q6 - (3/4) Q7. Steps 1, 5, 6 (exact reduction, all roots, simple roots, lifts) and the link C2 are not in this file; |Re(ell1_3 - ell1_b)| lower bounds for Step 5 are under separation."|>;
   outFile = FileNameJoin[{myDir, "..", "data", "enc-E6E7.m"}];
   Global`pkgPut[out, outFile];
   Print["  wrote ", outFile, " (", Global`pkgFileByteCount[outFile], " bytes);  Epoly = ", InputForm[out["Epoly"]]];
   (* Function bodies are held: a re-read body is the parse of the printed text, structurally different from the evaluated original although
      equal; so the Function fields (ell1, kappaLog) are compared by their values at a symbol, every other field with === *)
   Module[{back = Global`pkgGet[outFile]},
    chk["B5: the data file reads back identically (Function fields ell1, kappaLog compared as functions of t, all other fields with ===)",
     AssociationQ[back] && Keys[back] === Keys[out] &&
      AllTrue[Keys[out], Function[k, If[Head[out[k]] === Function, Simplify[out[k][tProbe] - back[k][tProbe]] === 0 && Head[back[k]] === Function, out[k] === back[k]]]]];
    Module[{bad = back}, bad["ell1"] = Function @@ {Global`t, back["ell1"][Global`t] + 2 Pi I};
     ctrl["B5: the readback comparison is not vacuous: an ell1 shifted by 2 pi i is detected", Simplify[out["ell1"][tProbe] - bad["ell1"][tProbe]] =!= 0]]];
   Global`pkgPut[<|"note" -> "agent c1-a3: the exact majorant E(s) = epsBar(s)/(1 - epsBar(s0)) of |Log rho_3| (an ep-poly n -> K: E(s) = sum K s^n on (0, s0]); the compact Epoly of enc-E6E7.m dominates it (a3-b.wls B5).",
     "t0" -> t0, "s0" -> s0, "Efull" -> Efull|>, FileNameJoin[{myDir, "..", "data", "enc-E6E7-fullmajorant.m"}]]]];

(* ---------------------------------------------------------------- B7 ---------------------------------------------------------------- *)
section["B7  controls (each must FAIL the certified check it targets)"];
Module[{w = valueStep[lamStarE, -(4/3) Qv[6]]},
  ctrl["B7: c = -(4/3) Q6 (E7's p6 value, WITHOUT the big root's -(3/4) Q7): a term of order < 4 survives: " <> ToString[InputForm[w["lowBelow"]]], ! w["cancel"] && w["lowBelow"] =!= 0]];
Module[{w = valueStep[lamStarE, cE + Qv[6] Qv[7]]},
  ctrl["B7: c = -(4/3) Q6 - (3/4) Q7 + Q6 Q7 (wrong at order 4 only): orders < 4 cancel but the order-4 part is NOT remainderLead", w["cancel"] && Expand[w["P4"] - remLeadE] =!= 0]];
Module[{w = valueStep[-1/4, cE]}, ctrl["B7: lambda* = -1/4 (the A1 value): an order-0 term survives", ! w["cancel"]]];
Module[{w = valueStep[4/27, cE]}, ctrl["B7: lambda* = 4/27 (the A2 value): an order-0 term survives", ! w["cancel"]]];
Module[{v1 = verifyE[rad, epBound[mp["Mz"], 2, s0]/2, Knu]},
  ctrl["B7: the z-radius halved below the bound of Fz (Kz -> bound/2): the self-map inequality for z FAILS", ! TrueQ[v1["ok"]["z: |Fz - 3/4| <= Kz s^2 for all s <= s0"]]]];
Module[{v1 = verifyE[rad, Kz, epBound[mp["Mnu"], 2, s0]/2]},
  ctrl["B7: the nu-radius halved below the bound of Fnu: the self-map inequality for nu FAILS", ! TrueQ[v1["ok"]["nu: |Fnu - 256/27| <= Knu s^2 for all s <= s0"]]]];
Module[{radW = ReplacePart[rad, 2 -> {rad[[2, 1]], rad[[2, 2]] + 2}], v1},
  v1 = verifyE[radW, Kz, Knu];
  ctrl["B7: a base radius with too high an order (a2: s^(n+2)): the base self-map inequality FAILS",
   ! TrueQ[v1["ok"]["base: epMin[M_j] >= n_j and M_j(s) <= K_j s^n_j for all s <= s0, j = 1..7 (|R_{i_j}| with |u_k| <= 1 + udev_k, |1/w3| <= KU s^14, |Q_k| = s^(2 d_k))"]]]];
Module[{eW = gtmAdd[G1, gtmNeg[gtm[(45/64) Qv[7], gs1, nmaxV]]]},
  ctrl["B3/B7: the centre test is not vacuous: with w1 = (45/64) Q7 (the -(2/3) Q6 of A2 dropped) the remainder of Fz - 3/4 - w1 has an order-2 term", epMin[epTidy[gtmBound[eW, gs1]]] < 4]];
If[phaseOn,
  Module[{pb = vs["pb4"], zD},
   zD = Floor[pb["zNum"] (1 - 10^-6) 10^10]/10^10;
   ctrl["B7: the leading-coefficient certificate rejects a value 10^-6 below |z4| (zD^2 >= U4 fails)", ! (zD^2 >= pb["U"])]]];
Module[{Lalt = MapAt[epAdd[#, <|0 -> 1|>] &, lip["L"], 8]},
  ctrl["B7: the contraction test on altered input (the z row L_z + 1) fails", ! (Max[Table[epBound[Lalt[[i]], 0, s0], {i, 9}]] < 1)]];

summaryExit[];
