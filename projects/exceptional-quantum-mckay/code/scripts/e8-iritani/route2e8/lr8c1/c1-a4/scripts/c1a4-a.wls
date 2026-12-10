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
(* c1a4-a.wls -- agent c1-a4, step A: the EXACT identities behind the certified enclosure of the A4 corner p7 (label 2).  No floats.
   A1  the inputs: the Levi data of agent lr (grade-0 parts s_i, R_i polynomial in (base, Uu = 1/w3, Q) with integer coefficients, monomial counts,
       sha256 equal to the archived LR8/a1 values).  (The Levi identities S_i = s_i + R_i themselves: LR8/a1 L2, EXACT, i != 3; S_3 is the Stanage
       task of c1-pre.  Not re-run here.)
   A2  the eight Weyl orbits: sizes, omega_i - w >= 0 (so sigma_i = sum Q^(omega_i - w) is a polynomial in Q with sigma_i - 1 without constant
       term), exactly one top weight, distinct weights, closure under the eight simple reflections.
   A3  the quintic arm: Vieta (the arm variables f1..f5 in w are the roots of mu^5 - b1 mu^4 + .. - M_p w3 = b1^5 P(mu/b1)), the frame monomials
       e^{<alpha_j, X'>} = (1/Q_j) prod_k w_k^Cart[j,k]: alpha_7 -> f1/f2, alpha_6 -> f2/f3, alpha_5 -> f3/f4, alpha_4 -> f4/f5.
   A4  the p7 wall map: P'(v) = 5 v^3 (v - F_v(v)); P(v) = 0 <=> nu = 1/(B1^5 bfv(v)); X = B1^5 bfv polynomial; F_v - 4/5 = FvT(ib, iv);
       the Taylor identity of X at v (degree 5, exact) and the value identity (1 + c)(rho - 1) = num + X'(v)(w - v)/lambda*; the first iterate
       g(4/5) and g'(v); f0(4/5 + d) + 256/3125 = f0dev(d); the region-lemma identities (R1), (R2), (R3), (R4); the model's factorisation and
       discriminant.
   A5  the corner data of p7 against THE CORNER TABLE LR8/a1/e8-corners.m (05571af1): varpi = 5 omega_7, level 210, phase -119/12 pi, M_p,
       lambda* = 256/3125 with real canonical log, c = -(5/4) Q7, g = 2, remainderLead, label 2, wall f1 = f2 (alpha_7);
       exp(ell1(t)) = kappa_p lambda* (1 + c) exactly along the path.
   Controls: altered inputs make each kind of check fail. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a4-lib.wl"];
Print["c1a4-a.wls   ", DateString[], "   folder ", c1Dir];
zeroQ[e_] := TrueQ[Together[Expand[e]] === 0];

(* ================================================================ A1 ================================================================ *)
asec["A1  the Levi data of agent lr (inputs)"];
leviShaArch = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
leviSha = Table[sha[leviFile[i]], {i, 8}];
Print["  sha256 of e8-levi-1..8.m: ", StringTake[#, 16] & /@ leviSha];
achk["A1: the eight Levi files are byte-identical to the ones LR8/a1 and LR8/a4d used (sha256 as archived in LR8/a1/REPORT.txt section 1)", leviSha === leviShaArch];
achk["A1: the grade-0 part of S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i for i = 1..8", Table[Expand[grade0[leviS[i]]], {i, 8}] === sSym];
polyIntQ[p_] := PolynomialQ[p, allVars] && AllTrue[CoefficientRules[p, allVars][[All, 2]], IntegerQ];
achk["A1: every R_i is a polynomial in (base, Uu = 1/w3, Q) with integer coefficients (non-negative exponents)", AllTrue[Range[8], polyIntQ[RU[#]] &]];
cnts = Table[Length[CoefficientRules[RU[i], allVars]], {i, 8}];
Print["  monomial counts of R_1..R_8: ", cnts];
achk["A1: the monomial counts are 61, 1312, 12133, 3854, 944, 158, 15, 311 (LR REPORT 2.6, LR8/a1 L0)", cnts === {61, 1312, 12133, 3854, 944, 158, 15, 311}];
actrl["A1: the polynomiality test on altered input (R_7 + Q3 a2 W3, i.e. a term Q3 a2/Uu) fails", ! polyIntQ[Expand[RU[7] + Qv[3] aS[2]/Uu]]];
actrl["A1: the grade-0 test on altered input (b1 <-> b2 in the computed grade-0 list) fails",
  ReplacePart[Table[Expand[grade0[leviS[i]]], {i, 8}], {6 -> bS[1], 7 -> bS[2]}] =!= sSym];

(* ================================================================ A2 ================================================================ *)
asec["A2  the eight Weyl orbits (root coordinates) and sigma_i"];
achk["A2: Cart is the E8 Cartan matrix of the project (symmetric, det 1, diagonal 2) and the marks (2,4,6,5,4,3,2,3) are the root coordinates of omega_7 = the highest root",
  Cart === Transpose[Cart] && Det[Cart] == 1 && Diagonal[Cart] === ConstantArray[2, 8] && marksGD === marksE8 && fw[[7]] === marksE8 && marksE8 . Cart === UnitVector[8, 7]];
orbOK = Table[Module[{C = orbitOf[i], M = orbM[i], refl},
    refl = Table[Sort[C - Outer[Times, (C . Cart)[[All, k]], UnitVector[8, k]]], {k, 8}];
    {Length[C] == orbitSizesE8[[i]], Length[Union[C]] == Length[C], AllTrue[Flatten[M], IntegerQ[#] && # >= 0 &],
     Count[orbEx[i], 0] == 1 && Count[Total /@ M, 0] == 1, AllTrue[refl, # === Sort[C] &]}], {i, 8}];
Print["  {size, distinct, omega_i - w >= 0, one top weight, closed under s_1..s_8} per orbit: ", orbOK];
achk["A2: the orbits have the sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 and consist of distinct weights", AllTrue[Flatten[orbOK[[All, 1 ;; 2]]], TrueQ]];
achk["A2: omega_i - w is a non-negative integer vector for every w (so sigma_i is a polynomial in Q_1..Q_8), with exactly one w = omega_i (sigma_i - 1 has no constant term)",
  AllTrue[Flatten[orbOK[[All, 3 ;; 4]]], TrueQ]];
achk["A2: every orbit is closed under the eight simple reflections and contains omega_i: it is W omega_i (sizes as above)", AllTrue[orbOK[[All, 5]], TrueQ]];
Module[{C = orbitOf[7], bad},
  bad = ReplacePart[C, 2 -> fw[[7]] + UnitVector[8, 1]];
  actrl["A2: the non-negativity test on an altered orbit (one weight replaced by omega_7 + alpha_1) fails",
   ! AllTrue[Flatten[ConstantArray[fw[[7]], Length[bad]] - bad], # >= 0 &]]];
Print["  lowest exponents 2 (omega_i - w).d > 0 of each orbit: ", Table[Min[Select[orbEx[i], # > 0 &]], {i, 8}], ";  highest: ", Table[Max[orbEx[i]], {i, 8}]];
(* run1 expected 2 for every orbit: ill-posed (my error); the lowest term of sigma_i - 1 is Q_i (the weight omega_i - alpha_i), |Q_i| = s^(2 d_i) *)
achk["A2: the lowest positive exponent of orbit i is 2 d_i (the weight omega_i - alpha_i: |sigma_i - 1| = O(s^(2 d_i)))",
  Table[Min[Select[orbEx[i], # > 0 &]], {i, 8}] === 2 dE8 && AllTrue[Range[8], MemberQ[orbitOf[#], fw[[#]] - UnitVector[8, #]] &]];

(* ================================================================ A3 ================================================================ *)
asec["A3  the quintic arm and the frame"];
wvA = Array[wv, 8];
fW = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
bW = {Total[fW], SymmetricPolynomial[2, fW]/Qv[7], SymmetricPolynomial[3, fW]/(Qv[7]^2 Qv[6]), SymmetricPolynomial[4, fW]/(Qv[7]^3 Qv[6]^2 Qv[5])};
quinticW = mu^5 - bW[[1]] mu^4 + Qv[7] bW[[2]] mu^3 - Qv[7]^2 Qv[6] bW[[3]] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bW[[4]] mu - MpP7 wv[3];
achk["A3: prod_{i=1..5} (mu - f_i) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - M_p w3 (Vieta; f_i, b_k as Laurent monomials in w)",
  zeroQ[Times @@ (mu - fW) - quinticW]];
achk["A3: the quintic = b1^5 P(mu/b1) with al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3, al4 = Q7^3 Q6^2 Q5 b4/b1^4, bf = M_p w3/b1^5 (b symbolic)",
  zeroQ[B1s^5 PqE[mu/B1s, al2E[B1s, B2s], al3E[B1s, B3s], al4E[B1s, B4s], MpP7 W3/B1s^5] -
    (mu^5 - B1s mu^4 + Qv[7] B2s mu^3 - Qv[7]^2 Qv[6] B3s mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] B4s mu - MpP7 W3)]];
frameMon[j_] := (1/Qv[j]) Times @@ (wvA^Cart[[j]]);
achk["A3: e^{<alpha_j, X'>} = (1/Q_j) prod_k w_k^Cart[j,k] equals f1/f2, f2/f3, f3/f4, f4/f5 for j = 7, 6, 5, 4 (alpha_7 is the wall of the collision f1 = f2)",
  zeroQ[frameMon[7] - fW[[1]]/fW[[2]]] && zeroQ[frameMon[6] - fW[[2]]/fW[[3]]] && zeroQ[frameMon[5] - fW[[3]]/fW[[4]]] && zeroQ[frameMon[4] - fW[[4]]/fW[[5]]]];
actrl["A3: the claim f2/f1 for alpha_7 fails", ! zeroQ[frameMon[7] - fW[[2]]/fW[[1]]]];
(* run1 built this control by a replacement whose pattern no longer occurred in the simplified quinticW (control not detected: ill-posed
   construction); the altered quintic is now written out *)
actrl["A3: the Vieta check on altered input (b2 normalised by Q6 instead of Q7) fails",
  ! zeroQ[Times @@ (mu - fW) - (mu^5 - bW[[1]] mu^4 + Qv[7] (SymmetricPolynomial[2, fW]/Qv[6]) mu^3 - Qv[7]^2 Qv[6] bW[[3]] mu^2 +
       Qv[7]^3 Qv[6]^2 Qv[5] bW[[4]] mu - MpP7 wv[3])]];

(* ================================================================ A4 ================================================================ *)
asec["A4  the p7 wall map, the value identity, the region-lemma identities, the model"];
Module[{a2 = al2E[B1s, B2s], a3 = al3E[B1s, B3s], a4 = al4E[B1s, B4s], Pv, dPv, bfS},
  bfS = 1/(nuS B1s^5);                                                   (* bf = M_p w3/b1^5 with w3 = 1/(M_p nu) *)
  achk["A4: bf = M_p w3/B1^5 = 1/(nu B1^5) when w3 = 1/(M_p nu)", zeroQ[(MpP7 W3/B1s^5 /. W3 -> 1/(MpP7 nuS)) - bfS]];
  Pv = PqE[v, a2, a3, a4, bfS]; dPv = D[Pv, v];
  achk["A4: P'(v) = 5 v^3 (v - F_v(v)), F_v = 4/5 - (3 al2 v^2 - 2 al3 v + al4)/(5 v^3): for v != 0, v = F_v(v) <=> P'(v) = 0",
   zeroQ[dPv - 5 v^3 (v - FvE[v, B1s, B2s, B3s, B4s])]];
  achk["A4: P(v) = bfv(v) - bf, and X := B1^5 bfv(v) is the polynomial hXE: so P(v) = 0 <=> nu = 1/X (B1, v, nu != 0)",
   zeroQ[Pv - (bfvE[v, B1s, B2s, B3s, B4s] - bfS)] && zeroQ[hXE[v, B1s, B2s, B3s, B4s] - B1s^5 bfvE[v, B1s, B2s, B3s, B4s]]];
  achk["A4: X'(v) = B1^5 P'(v) (so X is stationary in v at a fixed point)", zeroQ[D[hXE[v, B1s, B2s, B3s, B4s], v] - B1s^5 dPv]];
  achk["A4: F_v - 4/5 = FvT with b2 = B2, b3 = B3, b4 = B4, ib = 1/B1, iv = 1/v (the polynomial form used for the derivative majorants)",
   zeroQ[(FvT /. {b2s -> B2s, b3s -> B3s, b4s -> B4s, ibs -> 1/B1s, ivs -> 1/v}) - (FvE[v, B1s, B2s, B3s, B4s] - 4/5)]];
  achk["A4: g(4/5) = 4/5 - (3/4) al2 + (5/8) al3 - (25/64) al4 (the first iterate) and g'(v) = (3/5) al2/v^2 - (4/5) al3/v^3 + (3/5) al4/v^4",
   zeroQ[(FvE[4/5, B1s, B2s, B3s, B4s]) - (4/5 - (3/4) a2 + (5/8) a3 - (25/64) a4)] &&
    zeroQ[D[FvE[v, B1s, B2s, B3s, B4s], v] - ((3/5) a2/v^2 - (4/5) a3/v^3 + (3/5) a4/v^4)]];
  actrl["A4: the wall map centred at the A3 value 3/4 (3/4 - (..)/(4 v^2)) does NOT reproduce P'(v)",
   ! zeroQ[dPv - 5 v^3 (v - (3/4 - (3 a2 v^2 - 2 a3 v + a4)/(4 v^2)))]]];
(* the Taylor identity and the value identity *)
Module[{X = hXE[v, B1s, B2s, B3s, B4s], Xw = hXE[ww, B1s, B2s, B3s, B4s], tay, lam, num, cc = cP7},
  tay = Sum[D[X, {v, k}]/k! (ww - v)^k, {k, 0, 5}];
  achk["A4: X(w) = sum_{k=0..5} X^(k)(v)/k! (w - v)^k exactly (X has degree 5 in v)", zeroQ[Xw - tay] && Exponent[X, v] == 5];
  lam = T3S - X;
  num = (T3S - Xw + Sum[D[X, {v, k}]/k! (ww - v)^k, {k, 2, 5}])/lamStarP7 - 1 - cc;
  achk["A4: (1 + c)(rho - 1) = lambda/lambda* - 1 - c = num + X'(v)(w - v)/lambda*, lambda = T3 - X(v); at a fixed point X'(v) = 0, so (1 + c)(rho - 1) = num",
   zeroQ[(lam/lamStarP7 - 1 - cc) - num - D[X, v] (ww - v)/lamStarP7]];
  achk["A4: num's low part equals numLow[lambda*, c] + (T3 + sum_{k>=2})/lambda* (numLow = -X(w)/lambda* - 1 - c with w = 4/5 - (3/4) Q7)",
   zeroQ[(num /. ww -> wP7) - numLow[lamStarP7, cc] - (T3S + (Sum[D[X, {v, k}]/k! (ww - v)^k, {k, 2, 5}] /. ww -> wP7))/lamStarP7 /. {bS[1] -> B1s, bS[2] -> B2s, bS[3] -> B3s, bS[4] -> B4s}]];
  actrl["A4: the value identity with the Taylor sum started at k = 3 (the quadratic term dropped) fails",
   ! zeroQ[(lam/lamStarP7 - 1 - cc) - ((T3S - Xw + Sum[D[X, {v, k}]/k! (ww - v)^k, {k, 3, 5}])/lamStarP7 - 1 - cc) - D[X, v] (ww - v)/lamStarP7]]];
achk["A4: f0(4/5 + d) + 256/3125 = (32/25) d^2 + (16/5) d^3 + 3 d^4 + d^5 (f0(v) = v^5 - v^4: no constant, no linear term)",
  zeroQ[(4/5 + dd)^5 - (4/5 + dd)^4 + 256/3125 - f0dev[dd]]];
(* region lemma identities *)
Module[{P = PqE[v, a, b, c, f], vs, p, q, r, rem, sol},
  achk["A4 (R1): 5P - vP' = -v^4 + 2a v^3 - 3b v^2 + 4c v - 5f", zeroQ[5 P - v D[P, v] - (-v^4 + 2 a v^3 - 3 b v^2 + 4 c v - 5 f)]];
  achk["A4 (R2): P' = v^3 (5v - 4) + 3a v^2 - 2b v + c;  (R3): P'' = 20 v^3 - 12 v^2 + 6 a v - 2 b, and P''(4/5) = 64/25 at a = b = 0",
   zeroQ[D[P, v] - (v^3 (5 v - 4) + 3 a v^2 - 2 b v + c)] && zeroQ[D[P, {v, 2}] - (20 v^3 - 12 v^2 + 6 a v - 2 b)] && ((20 v^3 - 12 v^2) /. v -> 4/5) == 64/25];
  p = 2 vs - 1; q = a + 3 vs^2 - 2 vs; r = -b + 2 vs q - vs^2 p;
  sol = Solve[{(P /. v -> vs) == 0, (D[P, v] /. v -> vs) == 0}, {c, f}][[1]];
  rem = Expand[(v - vs)^2 (v^3 + p v^2 + q v + r) - P];
  achk["A4 (R4): P = (v - vs)^2 (v^3 + p v^2 + q v + r), p = 2vs - 1, q = a + 3vs^2 - 2vs, r = -b + 2 vs q - vs^2 p, identically once P(vs) = P'(vs) = 0",
   zeroQ[rem /. sol]];
  actrl["A4 (R4): the factorisation with q = a + 3vs^2 - vs fails",
   ! zeroQ[(Expand[(v - vs)^2 (v^3 + p v^2 + (a + 3 vs^2 - vs) v + (-b + 2 vs (a + 3 vs^2 - vs) - vs^2 p)) - P]) /. sol]];
  achk["A4 (R4): at a = b = c = 0, vs = 4/5 the cubic is m(v) = v^3 + (3/5) v^2 + (8/25) v + 16/125, and r - 16/125 + b = 2 (4/5 + del)(8/25 + Dq) - (4/5 + del)^2 (3/5 + 2 del) - 16/125 when vs = 4/5 + del, q = 8/25 + Dq",
   ({p, q, r} /. {vs -> 4/5, a -> 0, b -> 0}) === {3/5, 8/25, 16/125} &&
    zeroQ[(r + b /. {vs -> 4/5 + del}) - (2 (4/5 + del) (q /. vs -> 4/5 + del) - (4/5 + del)^2 (3/5 + 2 del)) ] &&
    zeroQ[((q /. vs -> 4/5 + del) - 8/25) - (a + (14/5) del + 3 del^2)]]];
achk["A4 (model): v^5 - v^4 + 256/3125 = (v - 4/5)^2 (v^3 + (3/5) v^2 + (8/25) v + 16/125); disc_v(v^5 - v^4 + lambda) = const lambda^3 (3125 lambda - 256)",
  zeroQ[v^5 - v^4 + 256/3125 - (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125)] &&
   Module[{dsc = Factor[Discriminant[v^5 - v^4 + lm, v]]}, zeroQ[dsc/(lm^3 (3125 lm - 256))] === False && FreeQ[Together[dsc/(lm^3 (3125 lm - 256))], lm]]];

(* ================================================================ A5 ================================================================ *)
asec["A5  the corner data of p7 (THE CORNER TABLE, LR8/a1/e8-corners.m)"];
cornSha = sha[cornersFile];
Print["  e8-corners.m sha256 ", cornSha];
achk["A5: e8-corners.m is the archived corner table (sha256 05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896)",
  cornSha === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
corn = Global`pkgGet[cornersFile]["corners"]; rowP7 = corn["p7"];
achk["A5: the p7 row: model A4, arm {4,5,6,7}, wall f1 = f2, root a7, label 2, varpi = (10,20,30,25,20,15,10,15) = 5 omega_7",
  rowP7["model"] === "A4" && rowP7["arm"] === {4, 5, 6, 7} && rowP7["cornerArm"] === "f1 = f2" && rowP7["rootBeta"] === "a7" && rowP7["label"] === "2" &&
   rowP7["varpi"] === varpiP7 && varpiP7 === 5 fw[[7]]];
achk["A5: level = <varpi, d> = 210, phaseOverPi = -<varpi, marks>/60 = -119/12, varpi - omega_3 = (0,0,0,1,2,3,4,0), M_p = Q^(varpi - omega_3) = Q4 Q5^2 Q6^3 Q7^4, kappa/kappa_C = 1/M_p, |M_p| = s^22",
  rowP7["level"] == 210 && varpiP7 . dE8 == 210 && rowP7["phaseOverPi"] == -119/12 && -(varpiP7 . marksE8)/60 == -119/12 &&
   rowP7["varpiMinusOm3"] === MpExpP7 && varpiP7 - fw[[3]] === MpExpP7 && (Times @@ (QA^MpExpP7)) === MpP7 && zeroQ[rowP7["kappaOverKappaC"] - 1/MpP7] &&
   2 MpExpP7 . dE8 == 22];
achk["A5: lambda* = 256/3125 with canonical log -log(3125/256) (lambda* > 0: real), c = -(5/4) Q7, g = 2, remainderLead = -(5/4) Q6 Q7 + (5/128) Q7^2",
  rowP7["lambdaStar"] === lamStarP7 && zeroQ[rowP7["logLambdaStarCanonical"] - logLamStarCanP7] && zeroQ[rowP7["c"] - cP7] && rowP7["g"] == gP7 &&
   zeroQ[rowP7["remainderLead"] - remLeadP7]];
Module[{xk = Table[tt dE8[[k]] - 2 Pi I marksE8[[k]]/120, {k, 8}], ell1, cc},
  achk["A5: <varpi_p7, X(t)> = 210 t - (119/12) pi i exactly, and Q_7 = e^{i pi/30} e^{-t}, Q_6 = e^{i pi/20} e^{-t} along the path",
   zeroQ[varpiP7 . xk - (210 tt - (119/12) Pi I)] && zeroQ[Exp[-xk[[7]]] - Exp[I Pi/30] Exp[-tt]] && zeroQ[Exp[-xk[[6]]] - Exp[I Pi/20] Exp[-tt]]];
  cc = -(5/4) Exp[I Pi/30] Exp[-tt];
  ell1 = 210 tt - (119/12) Pi I - Log[3125/256] + Log[1 + cc];
  achk["A5: exp(ell1(t)) = kappa_p lambda* (1 + c) along the path, ell1(t) = 210 t - (119/12) pi i - log(3125/256) + Log(1 - (5/4) e^{i pi/30} e^{-t}) (ell1 - <varpi, X> has no t-linear part, and its exp is lambda* (1 + c))",
   Simplify[Exp[Expand[ell1 - varpiP7 . xk]] - lamStarP7 (1 + cc)] === 0 && FreeQ[Expand[ell1 - varpiP7 . xk - Log[1 + cc]], tt]];
  actrl["A5: the branch with + i pi (log lambda* = -log(3125/256) + i pi) gives -kappa_p lambda* (1 + c), not kappa_p lambda* (1 + c)",
   Simplify[Exp[Expand[ell1 + I Pi - varpiP7 . xk]] - lamStarP7 (1 + cc)] =!= 0]];
achk["A5: the other corners of the table (used in Step 5 of c1a4-b): levels 199, 199, 200, 204, 201, 203, 206, 202 < 210",
  Lookup[#, "level"] & /@ Values[KeyDrop[corn, "p7"]] === {199, 199, 200, 204, 201, 203, 206, 202}];

aSummaryExit[];
