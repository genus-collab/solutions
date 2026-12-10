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
(* c1a4-b.wls [T0] [NMAX] -- agent c1-a4, step B: the CERTIFIED enclosure of the critical value of the A4 corner p7 (label 2), EXACT RATIONAL
   ARITHMETIC ONLY in every proof step.  Default t0 = 5, nmax = 6 (the GTM order of the value; >= 2 g = 4).  s = e^{-t/2}; s0 is a certified
   rational upper bound of e^{-t0/2}, so t >= t0 <=> s in (0, s0].
   B0  s0.
   B1  the region lemma D_A4 for P(v) = v^5 - v^4 + a v^3 - b v^2 + c v - f (|a| <= A, |b| <= B, |c| <= Cc, |f + 256/3125| <= C): every multiple root
       vs satisfies |vs - 4/5| <= rho, is exactly double, and the other three roots have modulus < R1 < 4/5 - rho <= |vs| (the top pair).
   B2  the orbit sums sigma_i: majorants of |sigma_i - 1| and the exact low parts (from the eight Weyl orbits).
   B3  the CENTRE: the second iterate of the wall map from c0 = (sigma; 4/5; -3125/256) with the base part frozen at sigma:
         g(v) := F_v(sigma, v),  v1 := g(4/5),  v2 := g(v1),  nuc := 1/(sigma_7^5 bfv_sigma(v1)),   c := (sigma_base; v2; nuc).
       Explicit bounds (contraction principle on a disc D = {|v - 4/5| <= Kg s^2} mapped into itself by g, Lipschitz ell = sup_D |g'|):
         |v1 - 4/5| <= m1,  |v2 - v1| <= ell m1,  |g(v2) - v2| <= ell^2 m1 =: deltaV,
         |F_nu(c) - nuc| = |1/(s7^5 bfv(v2)) - 1/(s7^5 bfv(v1))| <= deltaNu (mean value on [v1, v2], P'(v) = 5 v^3 (v - g(v))).
   B4  the polydisc P(s) (radii K_j s^n_j) around c: F maps P(s) into itself for EVERY s in (0, s0]: base rows directly (|R_j| <= K_j s^n_j),
       the v and nu rows by the mean value inequality |F_i(x) - c_i| <= |F_i(c) - c_i| + sum_k sup_P |dF_i/dx_k| r_k, with the sharp bound
       sup_P |P'(v)| <= 5 |v|^3 (r_v + deltaV + sum_k D_vk r_k) (P'(v) = 5 v^3 (v - F_v(x)), F_v(c) = g(v2)).  F continuous; Brouwer.
   B5  contraction: weighted Lipschitz L_i(s) = sum_k sup_P |dF_i/dx_k| r_k/r_i (s-polys, exponents >= 0), max_i L_i(s0) < 1: unique fixed point,
       continuity in t.
   B6  the fixed point lies in D_A4: the double root of P is the top pair (f1 = f2, the alpha_7 wall), not a lower collision.
   B7  the value: GTM of (1 + c)(rho - 1) = -X(w)/lambda* - 1 - c + (T3 + sum_{k=2..5} X^(k)(vs)/k! (w - vs)^k)/lambda*, w = 4/5 - (3/4) Q7, vs the v of x*
       (c1a4-a A4); all terms of order < 4 = 2 g cancel EXACTLY (certifies c = -(5/4) Q7); the exact order-4 part is the corner table's
       remainderLead; |rho - 1| <= epsBar(s), E(t) := epsBar(s)/(1 - epsBar(s0)); the compact E polynomial (dominance), data/enc-p7.m.
   B8  the p7 part of Step 5 (separation in Re log Lambda from the other eight first-order logs).
   B9  controls: c = -(4/3) Q7 (order 2 survives), c with a wrong order-4 term, lambda* = -27/256 and 4/27, radii too small (v, nu), a base radius
       of too high an order, the leading-value centre c0 and the first iterate c1 (no order-6 v-radius), a region containing a lower collision. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a4-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
nmax = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 6];
Print["c1a4-b.wls   ", DateString[], "   t0 = ", t0, "   nmax = ", nmax, "   folder ", c1Dir];
If[! (IntegerQ[nmax] && nmax >= 2 gP7), Print["FAIL  nmax must be an integer >= 2 g = 4"]; Exit[2]];
rnd[x_] := If[IntegerQ[x] || Head[x] === Rational, Ceiling[x 10^8]/10^8, Print["rnd: not a rational: ", Short[x, 2]]; Abort[]];   (* round a rational UP *)
nK = 60;                                                                          (* compression of the orbit majorants above s^60 *)
fsAbs = 256/3125;

(* ---------------------------------------------------------------- B0 ---------------------------------------------------------------- *)
asec["B0  s0"];
s0 = epZero[t0];
Print["  s0 = ", s0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
achk["B0: e^{-t0/2} < s0 (exact rational certificate: a partial sum of e^{t0/2} exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];

(* ---------------------------------------------------------------- B1 ---------------------------------------------------------------- *)
asec["B1  the region lemma D_A4 (exact rational inequalities; identities in c1a4-a A4)"];
mC[v_] := v^3 + 3/5 v^2 + 8/25 v + 16/125;
zz2Max = (16/125)/(484/1000);
achk["B1: the model cubic m (= (v^5 - v^4 + 256/3125)/(v - 4/5)^2) has one real root, in (-486/1000, -484/1000) (sign change; m' = 3v^2 + (6/5) v + 8/25 > 0 on R since its discriminant 36/25 - 96/25 < 0), and a complex pair with |z|^2 = (16/125)/|x_real| <= 0.2645: all roots of m have modulus < 52/100",
  mC[-486/1000] < 0 && mC[-484/1000] > 0 && (6/5)^2 - 4 3 (8/25) < 0 && zz2Max < (52/100)^2 && 486/1000 < 52/100];
(* min |m| on |v| = R1: exact values at the rational points v = R1 (1 - u^2 + 2 i u)/(1 + u^2), u = k/n in [-1, 1] (|v| = R1 exactly; the angle
   2 arctan u covers [-pi/2, pi/2] with steps <= 2/n) and their negatives (the other half); every point of the circle is within arc length R1/n of
   a sample; |m'| <= 3 R1^2 + (6/5) R1 + 8/25 on the circle.  So min |m| >= sqrt(min sample |m|^2) - (3 R1^2 + (6/5) R1 + 8/25) R1/n. *)
minModOnCircle[R1_, n_] := Module[{pts, vals, lip},
   pts = Join[#, -#] &[Table[R1 (1 - u^2 + 2 I u)/(1 + u^2), {u, Range[-n, n]/n}]];
   vals = Abs[mC[#]]^2 & /@ pts;
   lip = 3 R1^2 + (6/5) R1 + 8/25;
   {Min[vals], lip R1/n}];
regionLemma[A_, B_, Cc_, C_, R1_] := Module[{g, r0, rho, it, sup2, expr, dq, dr, pert, mm, steps},
   g[r_] := r^4 + 2 A r^3 + 3 B r^2 + 4 Cc r;
   r0 = Max[Select[Range[1, 1000]/1000, g[#] < 5 (fsAbs - C) &]];
   If[! (NumericQ[r0] && r0 > 0), Return[<|"ok" -> False, "steps" -> <|"R1" -> False|>, "rho" -> Infinity, "r0" -> 0|>]];
   Do[rho = (3 A/r0 + 2 B/r0^2 + Cc/r0^3)/5; r0 = Max[r0, 4/5 - rho], {it, 4}];
   sup2 = rho (60 (4/5 + rho)^2 + 24 (4/5 + rho)) + 6 A (4/5 + rho) + 2 B;
   expr = Expand[2 (4/5 + del) (8/25 + Dq) - (4/5 + del)^2 (3/5 + 2 del) - 16/125];
   dq = A + (14/5) rho + 3 rho^2;
   dr = B + Total[Abs[#[[2]]] rho^#[[1, 1]] dq^#[[1, 2]] & /@ CoefficientRules[expr, {del, Dq}]];
   pert = 2 rho R1^2 + dq R1 + dr;
   mm = minModOnCircle[R1, 400];
   steps = <|
     "R1: |vs| > r0 > 0 from |vs|^4 + 2A|vs|^3 + 3B|vs|^2 + 4Cc|vs| >= 5|f| >= 5(256/3125 - C) (the left side increases in |vs|)" -> (r0 > 0 && 5 (fsAbs - C) > 0),
     "R2: |vs - 4/5| <= rho = (3A/r0 + 2B/r0^2 + Cc/r0^3)/5 (from P'(vs) = 0, iterated with r0 := max(r0, 4/5 - rho)) and rho < 1/10" -> (rho < 1/10),
     "R3: |P''(vs) - 64/25| <= rho sup|60 v^2 - 24 v| + 6A(4/5 + rho) + 2B < 64/25 (vs is exactly double)" -> (sup2 < 64/25),
     "R4: Rouche on |v| = R1: |cubic - m| <= 2 rho R1^2 + dq R1 + dr < min|m| (certified by squaring), all roots of m inside, R1 < 4/5 - rho" ->
       ((pert + mm[[2]])^2 < mm[[1]] && R1 < 4/5 - rho && zz2Max < R1^2 && 486/1000 < R1)|>;
   <|"ok" -> AllTrue[Values[steps], TrueQ], "steps" -> steps, "rho" -> rho, "r0" -> r0, "sup2" -> sup2, "pert" -> pert, "arc" -> mm[[2]], "minm2" -> mm[[1]],
     "A" -> A, "B" -> B, "Cc" -> Cc, "C" -> C, "R1" -> R1|>];
showReg[nm_, r_] := Print["  ", nm, ": A = ", r["A"], ", B = ", r["B"], ", Cc = ", r["Cc"], ", C = ", r["C"], " (|f| >= ", N[fsAbs - r["C"], 6], "), R1 = ", r["R1"],
   ":  r0 = ", N[r["r0"], 6], ", rho = ", sci[r["rho"]], ", |P'' - 64/25| <= ", sci[r["sup2"]], ", cubic perturbation ", sci[r["pert"]], " + arc ", sci[r["arc"]],
   " vs min|m| >= ", sci[Sqrt[N[r["minm2"], 20]]]];
reg1 = regionLemma[1/100, 1/10^4, 1/10^8, 1/50, 7/10]; showReg["D1", reg1];
KeyValueMap[achk["B1 (D1 = D_A4(1/100, 1e-4, 1e-8, 1/50)): " <> #1, #2] &, reg1["steps"]];
reg2 = regionLemma[1/100, 1/10^4, 1/10^8, fsAbs - 1/1000, 7/10]; showReg["D2", reg2];
KeyValueMap[achk["B1 (D2 = D_A4(1/100, 1e-4, 1e-8, |fs| - 1/1000), i.e. |f| >= 1/1000): " <> #1, #2] &, reg2["steps"]];
achk["B1: the lemma: for (a, b, c, f) in D2 (|a| <= 1/100, |b| <= 1e-4, |c| <= 1e-8, |f| >= 1/1000 on the disc |f + 256/3125| <= |fs| - 1/1000) P has at most one multiple root; if it has one, it is a double root vs with |vs - 4/5| <= rho and the other three roots have modulus < 7/10 < 4/5 - rho <= |vs|: the two roots of LARGEST modulus coincide (no lower collision)",
  reg2["ok"] && reg1["ok"] && reg2["rho"] <= reg1["rho"] + 1/10^6];
(* the exact lower collision used by the control (pilot run: a real v0 gives f0 > 0, i.e. f on the far side of 0 from fs = -256/3125, which is
   not the situation to exhibit; corrected): v0 = (1 + i)/1000 (v0^4 = -4/10^12 < 0), a0 = (4 v0 - 5 v0^2)/3, b = c = 0,
   f0 = v0^5 - v0^4 + a0 v0^3 = v0^4 (1 - 2 v0)/3 (Re f0 < 0, |f0| ~ 1.3e-12): a double root at v0 (P0'(v0) = v0^2 (5 v0^2 - 4 v0 + 3 a0) = 0) *)
Module[{v0 = (1 + I)/1000, a0, f0, P0, regBad, Cbad = fsAbs - 1/10^12},
  a0 = (4 v0 - 5 v0^2)/3; f0 = v0^5 - v0^4 + a0 v0^3;
  P0[v_] := v^5 - v^4 + a0 v^3 - f0;
  regBad = regionLemma[1/100, 1/10^4, 1/10^8, Cbad, 7/10];
  Print["  lower collision: a0 = ", a0, " (|a0| = ", sci[a0], "), f0 = ", N[f0, 6], ", double root v0 = (1 + i)/1000;  region C = |fs| - 1e-12: ok = ", regBad["ok"]];
  achk["B1: (exact, Gaussian rationals) P0 = v^5 - v^4 + a0 v^3 - f0 (|a0| = 1.9e-3, |f0| = 1.3e-12) has the double root v0 = (1 + i)/1000 (P0(v0) = P0'(v0) = 0, P0''(v0) != 0), far from 4/5, and (a0, 0, 0, f0) lies in the region |a| <= 1/100, |f + 256/3125| <= |fs| - 1e-12 (checked by squaring)",
   P0[v0] == 0 && (D[P0[vv], vv] /. vv -> v0) == 0 && (D[P0[vv], {vv, 2}] /. vv -> v0) != 0 && Abs[v0 - 4/5]^2 > (1/10)^2 &&
    Abs[a0]^2 <= (1/100)^2 && Abs[f0 + fsAbs]^2 <= Cbad^2];
  actrl["B1: the region C = |fs| - 1e-12 (it contains this lower, E6&E7-type collision, where the lemma's conclusion is false) is NOT certified", ! regBad["ok"]]];
actrl["B1: a region with |a| <= 1/8 is NOT certified", ! regionLemma[1/8, 1/10^4, 1/10^8, 1/50, 7/10]["ok"]];

(* ---------------------------------------------------------------- B2 ---------------------------------------------------------------- *)
asec["B2  the orbit sums sigma_i: majorants of |sigma_i - 1| (counts of weights by exponent) and exact low parts"];
sigDev = Table[epCompress[sigDevMajRaw[i], nK, s0], {i, 8}];
Print["  orbit sizes ", Length /@ Table[orbitOf[i], {i, 8}], ";  |sigma_i - 1| leading terms: ", Table[{epMin[sigDev[[i]]], sigDev[[i]][epMin[sigDev[[i]]]]}, {i, 8}]];
Print["  |sigma_i - 1| at s0: ", sci /@ Table[epAt[sigDev[[i]], s0], {i, 8}]];
achk["B2: the majorants of |sigma_i - 1| are s-polys with non-negative rational coefficients, lowest exponent 2 d_i (compressed above s^60: valid on (0, s0])",
  AllTrue[sigDev, epCheck] && Table[epMin[sigDev[[i]]], {i, 8}] === 2 dE8 && Total[Values[sigDevMajRaw[3]]] == orbitSizesE8[[3]] - 1];
uS[i_] := sigDev[[i]]; uC[i_] := uC[i] = rUp[epAt[sigDev[[i]], s0]];        (* s-poly and its value at s0 (rounded up) *)

(* ---------------------------------------------------------------- B3 ---------------------------------------------------------------- *)
asec["B3  the centre: the second iterate v2 = g(g(4/5)), nuc = 1/(sigma_7^5 bfv(v1)) (base frozen at sigma), and its defects"];
(* outward rounding: upper bounds rUp, lower bounds rDn (lib) *)
s7min = rDn[1 - uC[7]];
Kal2s = rUp[(1 + uC[6])/s7min^2]; Kal3s = rUp[(1 + uC[5])/s7min^3]; Kal4s = rUp[(1 + uC[4])/s7min^4];   (* |al2_sigma| <= Kal2s s^2, |al3| <= Kal3s s^6, |al4| <= Kal4s s^12 *)
gDevD[Kg_] := Module[{ivD = rUp[1/(4/5 - Kg s0^2)]}, <|2 -> (3/5) Kal2s ivD, 6 -> (2/5) Kal3s ivD^2, 12 -> (1/5) Kal4s ivD^3|>];   (* sup_D |g - 4/5| *)
Kg = rnd[2 epBound[gDevD[1], 2, s0]];
ivD = rUp[1/(4/5 - Kg s0^2)]; vD = rUp[4/5 + Kg s0^2];
ell = epRound[<|2 -> (3/5) Kal2s ivD^2, 6 -> (4/5) Kal3s ivD^3, 12 -> (3/5) Kal4s ivD^4|>];        (* sup_D |g'| *)
m1 = epRound[<|2 -> 3/4 Kal2s, 6 -> 5/8 Kal3s, 12 -> 25/64 Kal4s|>];                              (* |v1 - 4/5| = |g(4/5) - 4/5| *)
dv21 = epRound[epMul[ell, m1]];                                                                     (* |v2 - v1| <= ell |v1 - 4/5| *)
deltaV = epRound[epMul[ell, dv21]];                                                                 (* |g(v2) - v2| <= ell |v2 - v1| *)
rhoC = epAdd[m1, dv21];                                                                             (* |v2 - 4/5| *)
bfvDevD = epRound[epAdd[<|4 -> (32/25) Kg^2, 6 -> (16/5) Kg^3, 8 -> 3 Kg^4, 10 -> Kg^5|>, <|2 -> Kal2s vD^3, 6 -> Kal3s vD^2, 12 -> Kal4s vD|>]];   (* sup_D |bfv_sigma + 256/3125| *)
bfvMinD = rDn[fsAbs - epAt[bfvDevD, s0]];
ppSeg = epRound[epScale[epMul[dv21, epAdd[<|0 -> 1|>, epScale[ell, 2]]], 5 vD^3]];                (* sup over [v1, v2] of |P'_sigma| <= 5 |v|^3 (1 + 2 ell) |v2 - v1| *)
deltaNu = epRound[epScale[epMul[ppSeg, dv21], 1/(s7min^5 bfvMinD^2)]];
s75 = epRound[epCompress[epBinomDev[uS[7], 5], nK, s0]];                                           (* |sigma_7^5 - 1| *)
nucDev = epRound[epCompress[epScale[epAdd[epScale[s75, rUp[fsAbs + epAt[bfvDevD, s0]]], bfvDevD], (1/fsAbs)/(s7min^5 bfvMinD)], nK, s0]];   (* |nuc + 3125/256| *)
Print["  |al2_sigma| <= ", sci[Kal2s], " s^2, |al3| <= ", sci[Kal3s], " s^6, |al4| <= ", sci[Kal4s], " s^12;  disc D: |v - 4/5| <= Kg s^2, Kg = ", Kg];
Print["  ell = sup_D |g'| <= ", sci[epBound[ell, 2, s0]], " s^2;  |v1 - 4/5| <= ", sci[epBound[m1, 2, s0]], " s^2;  |v2 - v1| <= ", sci[epBound[dv21, 4, s0]],
  " s^4;  deltaV <= ", sci[epBound[deltaV, 6, s0]], " s^6;  deltaNu <= ", sci[epBound[deltaNu, 8, s0]], " s^8;  |nuc + 3125/256| <= ", sci[epBound[nucDev, 2, s0]], " s^2"];
achk["B3: the disc D = {|v - 4/5| <= Kg s^2} is mapped into itself by g = F_v(sigma, .) for every s <= s0 (sup_D |g - 4/5| <= Kg s^2), and Kg s0^2 < 1/10",
  epMin[gDevD[Kg]] >= 2 && epBound[gDevD[Kg], 2, s0] <= Kg && Kg s0^2 < 1/10];
achk["B3: hence 4/5, v1 = g(4/5), v2 = g(v1) lie in D, and by the mean value inequality on the convex D: |v2 - v1| <= ell |v1 - 4/5|, deltaV := |g(v2) - v2| <= ell^2 |v1 - 4/5| (s-polys with non-negative coefficients; orders 2, 4, 6)",
  AllTrue[{ell, m1, dv21, deltaV}, epCheck] && epMin[ell] == 2 && epMin[m1] == 2 && epMin[dv21] == 4 && epMin[deltaV] == 6];
achk["B3: on D, |bfv_sigma(v)| >= 256/3125 - sup_D|bfv_sigma + 256/3125| > 0 and |sigma_7| >= 1 - |sigma_7 - 1|(s0) > 0: nuc and F_nu(c) are defined; deltaNu := |F_nu(c) - nuc| <= 5 vD^3 (1 + 2 ell) |v2 - v1|^2/(|sigma_7|^5 bfvMin^2) (order 8)",
  bfvMinD > 0 && s7min > 0 && epCheck[deltaNu] && epMin[deltaNu] == 8 && epCheck[nucDev] && epMin[nucDev] == 2];

(* ---------------------------------------------------------------- B4 ---------------------------------------------------------------- *)
asec["B4  the polydisc P(s) around c and the self-map, for every s in (0, s0]"];
tSk = AbsoluteTime[];
crR = Table[CoefficientRules[RU[i], allVars], {i, 8}];
skR = Table[skelOf[crR[[i]]], {i, 8}];
skDR = Table[skelOf[CoefficientRules[D[RU[baseIdx[[j]]], allVars[[l]]], allVars]], {j, 7}, {l, 8}];      (* l = 1..7 base, l = 8: Uu *)
Print["  majorant skeletons of R_i and of the 7 x 8 derivatives: ", Round[AbsoluteTime[] - tSk, 0.1], " s;  (base, Uu)-exponent groups per R_i: ", Length /@ skR];
Module[{bt = Join[Table[{baseSyms[[j]], 1 + j/1000, 0}, {j, 7}], {{Uu, 13, 22}}, Qbnd]},
  achk["B4: the regrouped majorant (skeleton) equals the monomial-by-monomial majorant exactly (R_1, R_7, R_8 and dR_8/dB1, test bounds)",
   AllTrue[{1, 7, 8}, majSkel[skR[[#]], bt[[1 ;; 8, 2]], 22] === majRules[crR[[#]], bt] &] &&
    majSkel[skDR[[7, 6]], bt[[1 ;; 8, 2]], 22] === majRules[CoefficientRules[D[RU[8], bS[1]], allVars], bt]];
  actrl["B4: the skeleton comparison on altered input (R_8 skeleton with one coefficient doubled) fails",
   majSkel[MapAt[2 # &, skR[[8]], {1}], bt[[1 ;; 8, 2]], 22] =!= majRules[crR[[8]], bt]]];
fvVars = {b2s, b3s, b4s, ibs, ivs};
dFvT = <|posB4 -> D[FvT, b4s], posB3 -> D[FvT, b3s], posB2 -> D[FvT, b2s], posB1 -> Expand[-ibs^2 D[FvT, ibs]], 8 -> Expand[-ivs^2 D[FvT, ivs]]|>;
XT = Expand[hXE[4/5 + dds, b1s, b2s, b3s, b4s]];
dXT = <|posB4 -> D[XT, b4s], posB3 -> D[XT, b3s], posB2 -> D[XT, b2s], posB1 -> D[XT, b1s]|>;
(* cen = "c2" (the certified centre), "c1" (first iterate: v-centre v1, defect <= ell m1), "c0" (leading value 4/5, defect m1): controls *)
mapsP7[rad_, Kv_, Knu_, cen_ : "c2"] := Module[{dV, udev, KU, bnds, M, rv, rnu, rr, rhoP, rhoPc, vmax, ivmax, u7c, u6c, u5c, u4c, ibmax, KdP, Kal2P, Kal3P, Kal4P,
    fvB, Dv, DvR, SV, xB, bfvDevP, bfvMinP, Xmin, XvMaj, Dn, DnR, SN, rC},
   dV = Switch[cen, "c2", deltaV, "c1", dv21, "c0", m1];
   rC = Switch[cen, "c2", rhoC, "c1", m1, "c0", <||>];
   udev = Table[rUp[uC[baseIdx[[j]]] + rad[[j, 1]] s0^rad[[j, 2]]], {j, 7}];
   KU = rUp[1/fsAbs + epAt[nucDev, s0] + Knu s0^8];                             (* |Uu| = |M_p nu| <= KU s^22 *)
   bnds = Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 7}], {{Uu, KU, 22}}, Qbnd];
   M = Table[epRound[majSkel[skR[[baseIdx[[j]]]], bnds[[1 ;; 8, 2]], 22]], {j, 7}];   (* |F_base_j - sigma_j| = |R_j| <= M_j(s) *)
   rv = <|6 -> Kv|>; rnu = <|8 -> Knu|>;
   rr = Join[Table[<|rad[[j, 2]] -> rad[[j, 1]]|>, {j, 7}], {rv, rnu}];
   rhoP = epAdd[rC, rv]; rhoPc = rUp[epAt[rhoP, s0]];                            (* |v - 4/5| <= rhoP(s) on P *)
   vmax = rUp[4/5 + rhoPc]; ivmax = rUp[1/(4/5 - rhoPc)];
   {u4c, u5c, u6c, u7c} = udev[[{posB4, posB3, posB2, posB1}]];
   ibmax = rUp[1/(1 - u7c)];
   KdP = rUp[epBound[rhoP, 2, s0]];
   Kal2P = rUp[(1 + u6c) ibmax^2]; Kal3P = rUp[(1 + u5c) ibmax^3]; Kal4P = rUp[(1 + u4c) ibmax^4];
   (* the v row: F_v - 4/5 = FvT(Q, b2, b3, b4, ib, iv) *)
   fvB = Join[{{b2s, 1 + u6c, 0}, {b3s, 1 + u5c, 0}, {b4s, 1 + u4c, 0}, {ibs, ibmax, 0}, {ivs, ivmax, 0}}, Qbnd];
   Dv = Table[If[KeyExistsQ[dFvT, k], epRound[majPoly[dFvT[k], fvB]], <||>], {k, 9}];
   DvR = epRound[Fold[epAdd, <||>, Table[epMul[Dv[[k]], rr[[k]]], {k, 9}]]];
   SV = epAdd[dV, DvR];                                                         (* |F_v(x) - v_c| <= |F_v(c) - v_c| + sum_k D_vk r_k *)
   (* the nu row: F_nu = 1/X, X = B1^5 bfv(v) (polynomial XT in d = v - 4/5) *)
   xB = Join[{{dds, KdP, 2}, {b1s, 1 + u7c, 0}, {b2s, 1 + u6c, 0}, {b3s, 1 + u5c, 0}, {b4s, 1 + u4c, 0}}, Qbnd];
   bfvDevP = epRound[epAdd[majPoly[f0dev[dds], {{dds, KdP, 2}}], <|2 -> Kal2P vmax^3, 6 -> Kal3P vmax^2, 12 -> Kal4P vmax|>]];   (* sup_P |bfv + 256/3125| *)
   bfvMinP = rDn[fsAbs - epAt[bfvDevP, s0]];
   Xmin = rDn[(1 - u7c)^5 bfvMinP];
   XvMaj = epRound[epScale[epAdd[rv, dV, DvR], 5 vmax^3 (1 + u7c)^5]];          (* sup_P |dX/dv| = sup |B1^5 P'(v)|, P' = 5 v^3 (v - F_v) *)
   Dn = Table[Which[KeyExistsQ[dXT, k], epRound[epScale[majPoly[dXT[k], xB], 1/Xmin^2]], k == 8, epRound[epScale[XvMaj, 1/Xmin^2]], True, <||>], {k, 9}];
   DnR = epRound[Fold[epAdd, <||>, Table[epMul[Dn[[k]], rr[[k]]], {k, 9}]]];
   SN = epAdd[If[cen === "c2", deltaNu, <|2 -> rUp[epBound[nucDev, 2, s0]]|>], DnR];
   <|"udev" -> udev, "KU" -> KU, "bnds" -> bnds, "M" -> M, "rr" -> rr, "rhoP" -> rhoP, "rhoPc" -> rhoPc, "vmax" -> vmax, "ivmax" -> ivmax, "ibmax" -> ibmax,
     "KdP" -> KdP, "Kal2P" -> Kal2P, "Kal3P" -> Kal3P, "Kal4P" -> Kal4P, "Dv" -> Dv, "DvR" -> DvR, "SV" -> SV, "xB" -> xB, "bfvDevP" -> bfvDevP,
     "bfvMinP" -> bfvMinP, "Xmin" -> Xmin, "XvMaj" -> XvMaj, "Dn" -> Dn, "DnR" -> DnR, "SN" -> SN, "u7c" -> u7c|>];
(* the radii are PROPOSED by iterating the majorant maps (factor 2 of slack, rounded up) and then VERIFIED independently by verifyP7 *)
selfMapP7[] := Module[{rad = Table[{1/10^8, 22}, {7}], Kv = rnd[2 epBound[deltaV, 6, s0]], Knu = rnd[2 epBound[deltaNu, 8, s0]], mp, it},
   Do[mp = mapsP7[rad, Kv, Knu];
    rad = Table[{rnd[2 epBound[mp["M"][[j]], epMin[mp["M"][[j]]], s0]], epMin[mp["M"][[j]]]}, {j, 7}];
    Kv = rnd[2 epBound[mp["SV"], 6, s0]]; Knu = rnd[2 epBound[mp["SN"], 8, s0]], {it, 5}];
   {rad, Kv, Knu}];
verifyP7[rad_, Kv_, Knu_, cen_ : "c2"] := Module[{mp = mapsP7[rad, Kv, Knu, cen], oks, ratios},
   ratios = Join[Table[If[epMin[mp["M"][[j]]] >= rad[[j, 2]], epBound[mp["M"][[j]], rad[[j, 2]], s0]/rad[[j, 1]], Infinity], {j, 7}],
     {If[epMin[mp["SV"]] >= 6, epBound[mp["SV"], 6, s0]/Kv, Infinity], If[epMin[mp["SN"]] >= 8, epBound[mp["SN"], 8, s0]/Knu, Infinity]}];
   oks = <|
     "base: epMin[M_j] >= n_j and M_j(s) <= theta K_j s^n_j, theta < 1, for all s <= s0, j = 1..7" -> AllTrue[ratios[[1 ;; 7]], # < 1 &],
     "v: |F_v(x) - v2| <= deltaV + sum_k D_vk r_k <= theta Kv s^6, theta < 1, for all s <= s0" -> (ratios[[8]] < 1),
     "nu: |F_nu(x) - nuc| <= deltaNu + sum_k D_nu,k r_k <= theta Knu s^8, theta < 1, for all s <= s0" -> (ratios[[9]] < 1),
     "domain: |B1 - 1| <= udev(B1) < 1/10 (B1 != 0: al2, al3, al4, F_v divide by powers of B1)" -> (mp["u7c"] < 1/10),
     "domain: |v - 4/5| <= rhoP(s0) < 1/10 (v != 0: F_v divides by v^3)" -> (mp["rhoPc"] < 1/10),
     "domain: |X| = |B1^5 bfv(v)| >= (1 - udev(B1))^5 (256/3125 - sup_P |bfv + 256/3125|) = Xmin > 0 (F_nu = 1/X finite)" -> (mp["bfvMinP"] > 0 && mp["Xmin"] > 0),
     "domain: |nu + 3125/256| <= |nuc + 3125/256| + Knu s0^8 < 3125/256 (nu != 0: w3 = 1/(M_p nu) defined)" -> (epAt[nucDev, s0] + Knu s0^8 < 1/fsAbs),
     "all majorants are s-polys with non-negative rational coefficients" -> AllTrue[Join[mp["M"], {mp["SV"], mp["SN"], mp["XvMaj"], mp["bfvDevP"]}], epCheck]|>;
   <|"mp" -> mp, "ok" -> oks, "ratios" -> ratios|>];
tB4 = AbsoluteTime[];
{rad, Kv, Knu} = selfMapP7[];
ver = verifyP7[rad, Kv, Knu];
mp = ver["mp"];
Print["  radii proposal + verification: ", Round[AbsoluteTime[] - tB4, 0.1], " s"];
Print["  base radii {K_j, n_j} (A1, A2, B4, B3, B2, B1, G): ", rad];
Print["  |v - v2| <= ", Kv, " s^6;  |nu - nuc| <= ", Knu, " s^8;  |1/w3| <= ", sci[mp["KU"]], " s^22;  on P: |v - 4/5| <= ", sci[mp["rhoPc"]], " (", sci[mp["KdP"]], " s^2)"];
Print["  self-map ratios sup|F_i - c_i|/r_i (base A1..G, v, nu): ", sci /@ ver["ratios"]];
Print["  on P: |al2| <= ", sci[mp["Kal2P"]], " s^2, |al3| <= ", sci[mp["Kal3P"]], " s^6, |al4| <= ", sci[mp["Kal4P"]], " s^12, |bfv + 256/3125| <= ", sci[epAt[mp["bfvDevP"], s0]],
  ";  Xmin = ", sci[mp["Xmin"]], ";  udev = ", sci /@ mp["udev"]];
KeyValueMap[achk["B4 (self-map): " <> #1, #2] &, ver["ok"]];
achk["B4: F is continuous (holomorphic) on P(s): polynomials and quotients by B1^k, v^3 and X = B1^5 bfv(v), all bounded away from 0 there; P(s) is a compact convex polydisc mapped into itself, so by Brouwer F has a fixed point x*(t) in P(s) for every s in (0, s0]",
  AllTrue[Values[ver["ok"]], TrueQ]];

(* ---------------------------------------------------------------- B5 ---------------------------------------------------------------- *)
asec["B5  contraction on P(s): uniqueness of the fixed point and continuity in t"];
(* weighted max norm ||x|| = max_i |x_i - y_i|/r_i(s); L_i(s) := sum_k sup_P |dF_i/dx_k| r_k/r_i, an s-poly; if every exponent of every L_i is >= 0
   then L_i(s) <= L_i(s0), and max_i L_i(s0) < 1 makes F a contraction of P(s) (convex; F holomorphic: mean value inequality) for every s <= s0 *)
lipP7[rad_, Kv_, Knu_, mp_] := Module[{bnds = mp["bnds"], rr = mp["rr"], Db, L, invR},
   invR[i_] := <|-First[Keys[rr[[i]]]] -> 1/First[Values[rr[[i]]]]|>;
   Db = Table[Join[Table[epRound[majSkel[skDR[[j, l]], bnds[[1 ;; 8, 2]], 22]], {l, 7}],
      {<||>, epRound[epMul[<|22 -> 1|>, majSkel[skDR[[j, 8]], bnds[[1 ;; 8, 2]], 22]]]}], {j, 7}];   (* base rows; d/dnu = M_p d/dUu *)
   L = epRound /@ Join[Table[epMul[Fold[epAdd, <||>, Table[epMul[Db[[j, k]], rr[[k]]], {k, 9}]], invR[j]], {j, 7}],
     {epMul[mp["DvR"], invR[8]], epMul[mp["DnR"], invR[9]]}];
   <|"L" -> L, "minOrd" -> Min[epMin /@ L], "rows" -> Table[If[epMin[L[[i]]] >= 0, epBound[L[[i]], 0, s0], $Failed], {i, 9}]|>];
lip = lipP7[rad, Kv, Knu, mp];
lipMax = If[MemberQ[lip["rows"], $Failed], $Failed, Max[lip["rows"]]];
Print["  weighted Lipschitz bound: min exponent ", lip["minOrd"], ";  L_i(s0) (A1, A2, B4, B3, B2, B1, G, v, nu): ", If[MemberQ[lip["rows"], $Failed], lip["rows"], sci /@ lip["rows"]]];
Print["  max_i L_i(s0) = ", If[lipMax === $Failed, "n/a", sci[lipMax]], " = ", If[lipMax === $Failed, "n/a", sci[lipMax/s0^2]], " s0^2;  v row L_v(s) leading term ",
  If[Length[lip["L"][[8]]] > 0, {epMin[lip["L"][[8]]], sci[lip["L"][[8]][epMin[lip["L"][[8]]]]]}, "-"]];
achk["B5: every L_i(s) is an s-poly with non-negative coefficients and all exponents >= 0, and max_i L_i(s0) < 1: F is a contraction of P(s) for every s in (0, s0]; so the fixed point x*(t) is UNIQUE in P(s(t))",
  lipMax =!= $Failed && lipMax < 1 && AllTrue[lip["L"], epCheck]];
achk["B5: the self-map is strict (all ratios < 1, B4) and F_t, the centre c(t) and the radii depend continuously on t: x*(t) lies in the interior of P(s(t)), I - DF is invertible (||DF|| < 1), so by the implicit function theorem and uniqueness x*(t) is continuous (analytic) in t >= t0",
  lipMax =!= $Failed && lipMax < 1 && Max[ver["ratios"]] < 1];

(* ---------------------------------------------------------------- B6 ---------------------------------------------------------------- *)
asec["B6  the fixed point lies in D_A4: the top double root (the collision f1 = f2, the alpha_7 wall)"];
Module[{al2B = mp["Kal2P"] s0^2, al3B = mp["Kal3P"] s0^6, al4B = mp["Kal4P"] s0^12, fB = epAt[mp["bfvDevP"], s0]},
  Print["  at x*: |al2| <= ", sci[al2B], " (D: 1/100, margin ", N[(1/100)/al2B, 4], "), |al3| <= ", sci[al3B], ", |al4| <= ", sci[al4B], ", |bf + 256/3125| = |bfv(v*) + 256/3125| <= ", sci[fB],
   " (D1: 1/50; D2: |fs| - 1/1000)"];
  achk["B6: at the fixed point bf = 1/(nu B1^5) = bfv(v*) (nu = F_nu) and (al2, al3, al4, bf) lies in D1 subset D2 for every s <= s0: |al2| <= Kal2P s0^2 <= 1/100, |al3| <= 1e-4, |al4| <= 1e-8, |bf + 256/3125| <= sup_P |bfv + 256/3125| <= 1/50",
   al2B <= 1/100 && al3B <= 1/10^4 && al4B <= 1/10^8 && fB <= 1/50 && fB <= fsAbs - 1/1000];
  achk["B6: so (B1) P has exactly one multiple root at x*: the double root v* (P(v*) = P'(v*) = 0 at a fixed point, c1a4-a A4), |v* - 4/5| <= min(rho_D1, rhoP(s0)), the other three roots of modulus < 7/10 < |v*|: f1 = f2 = B1 v* is the collision of the two arm roots of LARGEST modulus (alpha_7 wall), not a lower collision",
   reg1["ok"] && reg2["ok"] && 7/10 < 4/5 - Min[reg1["rho"], mp["rhoPc"]]];
  Print["  |v* - 4/5| <= ", sci[Min[reg1["rho"], mp["rhoPc"]]], ";  |v* - v2| <= Kv s0^6 = ", sci[Kv s0^6]]];

(* ---------------------------------------------------------------- B7 ---------------------------------------------------------------- *)
asec["B7  the value: GTM of (1 + c)(rho - 1) to s-order " <> ToString[nmax] <> " (all orders < 4 = 2 g must cancel exactly)"];
gs = Qbnd;
g[e_] := gtm[e, gs, nmax];
atomB[i_, pos_] := {sigLow[i, nmax], epAdd[epCompress[sigHighMajRaw[i, nmax], nK, s0], mp["rr"][[pos]]]};   (* B = sigma_i + (base - sigma_i) *)
atoms = {atomB[7, posB1], atomB[6, posB2], atomB[5, posB3], atomB[4, posB4]};
gtmOfLow[num_] := Module[{vars = {bS[1], bS[2], bS[3], bS[4]}, cr, powT, res = {0, <||>}},
   powT[k_, 0] := {1, <||>}; powT[k_, e_] := powT[k, e] = gtmPow[atoms[[k]], e, gs, nmax];
   If[! PolynomialQ[num, Join[vars, QA]], Print["gtmOfLow: not a polynomial"]; Abort[]];
   cr = CoefficientRules[num, vars];
   Do[Module[{ex = term[[1]], f = g[term[[2]]]},
      Do[If[ex[[k]] > 0, f = gtmMul[f, powT[k, ex[[k]]], gs, nmax]], {k, 4}];
      res = gtmAdd[res, f]], {term, cr}];
   res];
ordOf[p_] := If[p === 0, {}, (#[[1]] . gs[[All, 3]]) & /@ CoefficientRules[p, gs[[All, 1]]]];
partOfOrder[p_, n_] := Module[{sel}, If[p === 0, Return[0]];
   sel = Select[CoefficientRules[p, gs[[All, 1]]], #[[1]] . gs[[All, 3]] == n &];
   If[sel === {}, 0, FromCoefficientRules[sel, gs[[All, 1]]]]];
tB7 = AbsoluteTime[];
N0 = gtmOfLow[numLow[lamStarP7, cP7]];
Print["  GTM of -X(w)/lambda* - 1 - c: ", Round[AbsoluteTime[] - tB7, 0.1], " s;  exact part ", InputForm[N0[[1]]], ";  orders present ", Union[ordOf[N0[[1]]]],
  ";  remainder min order ", epMin[N0[[2]]]];
achk["B7: all terms of (1 + c)(rho - 1) of s-order < 4 = 2 g cancel EXACTLY (exact part has no monomial of order < 4; the remainder has min order > nmax >= 4): the first correction c_p7 = -(5/4) Q7 is right",
  AllTrue[ordOf[N0[[1]]], # >= 4 &] && epMin[N0[[2]]] > nmax];
achk["B7: the exact order-4 part is -(5/4) Q6 Q7 + (5/128) Q7^2 = the corner table's remainderLead of p7 (LR8/a1, an independent series computation)",
  Expand[partOfOrder[N0[[1]], 4] - remLeadP7] === 0];
(* the other pieces: T3 and the Taylor tail; |w - v*| <= |w - v1| + |v1 - v2| + |v2 - v*| *)
R3maj = epRound[majSkel[skR[[3]], mp["bnds"][[1 ;; 8, 2]], 22]];
T3maj = epRound[epCompress[epMul[<|22 -> 1|>, epAdd[<|0 -> 1|>, uS[3], R3maj]], nK, s0]];   (* |T3| = |M_p| |sigma_3 - R_3| <= s^22 (1 + |sigma_3 - 1| + |R_3|) *)
al2mQ7 = epRound[epCompress[epScale[epMul[<|2 -> 1|>, epAdd[uS[6], epScale[uS[7], 2], epMul[uS[7], uS[7]]]], 1/s7min^2], nK, s0]];   (* |al2_sigma - Q7| = |Q7| |sigma_6 - sigma_7^2|/|sigma_7|^2 *)
wv1 = epAdd[epScale[al2mQ7, 3/4], <|6 -> 5/8 Kal3s, 12 -> 25/64 Kal4s|>];       (* |w - v1| *)
epsW = epRound[epCompress[epAdd[wv1, dv21, mp["rr"][[8]]], nK, s0]];              (* |w - v*| *)
hk = Table[epRound[majPoly[Expand[D[hXE[vv, b1s, b2s, b3s, b4s], {vv, k}] /. vv -> 4/5 + dds], mp["xB"]]], {k, 2, 5}];   (* sup_P |X^(k)| *)
tail = epRound[epCompress[Fold[epAdd, <||>, Table[epScale[epMul[hk[[k - 1]], epPow[epsW, k]], 1/k!], {k, 2, 5}]], nK, s0]];
Nmaj = epRound[epAdd[gtmBound[N0, gs], epScale[epAdd[T3maj, tail], 1/lamStarP7]]];
Print["  |T3| <= ", sci[epBound[T3maj, 22, s0]], " s^22;  |w - v*| <= ", sci[epBound[epsW, 4, s0]], " s^4;  Taylor tail/lambda* <= ", sci[epBound[epScale[tail, 1/lamStarP7], epMin[tail], s0]], " s^", epMin[tail]];
achk["B7: |w - v*| is O(s^4) and the Taylor tail O(s^8), T3 O(s^22): the bound of (1 + c)(rho - 1) is an s-poly with non-negative rational coefficients and all exponents >= 4",
  epMin[epsW] >= 4 && epMin[tail] >= 8 && epMin[T3maj] >= 22 && epCheck[Nmaj] && epMin[Nmaj] >= 4];
denL = 1 - (5/4) s0^2;                                                            (* |1 + c| = |1 - (5/4) Q7| >= 1 - (5/4) s^2 >= denL *)
epsBar = epRound[epScale[Nmaj, 1/denL]];
e0 = rUp[epAt[epsBar, s0]];                                                       (* rounded up: still an upper bound of epsBar(s0) *)
achk["B7: epsBar(s0) < 1/2 (so |rho - 1| <= epsBar(s) <= epsBar(s0) < 1/2, rho != 0, and |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(s)/(1 - epsBar(s0)); Log principal, |c| <= (5/4) s0^2 < 1)",
  e0 < 1/2 && (5/4) s0^2 < 1];
Efull = epRound[epScale[epsBar, 1/(1 - e0)]];
Kstar = epBound[Efull, 4, s0];
Print["  |rho - 1| <= epsBar(s) <= ", sci[epBound[epsBar, 4, s0]], " s^4 on (0, s0];  E(t) <= ", sci[Kstar], " e^{-2 t};  E(t0) = ", sci[epAt[Efull, s0]], ";  s^4-coefficient of E: ",
  sci[Efull[4]], ";  s^6: ", sci[Lookup[Efull, 6, 0]]];
achk["B7: E(s) = epsBar(s)/(1 - epsBar(s0)) has non-negative rational coefficients and all exponents >= 4 = 2 g_p7", epCheck[Efull] && epMin[Efull] >= 4];
restE = KeyDrop[Efull, 4];
c4 = rnd[Efull[4]]; c6 = rnd[epBound[restE, 6, s0]];
Ecomp = <|4 -> c4, 6 -> c6|>;
achk["B7: dominance on (0, s0]: E(s) = E_4 s^4 + rest(s) <= c4 s^4 + c6 s^6, since E_4 <= c4, every exponent of rest is >= 6 and rest(s) <= rest(s0)/s0^6 s^6 <= c6 s^6",
  Efull[4] <= c4 && epMin[restE] >= 6 && epBound[restE, 6, s0] <= c6];
EcompT0 = epAt[Ecomp, s0];
Print["  E_2(t) <= ", c4, " s^4 + ", c6, " s^6  (s = e^{-t/2}, t >= ", t0, ");  E_2(t0) <= ", sci[EcompT0]];
achk["B7: E_2(t0) < 10^-3 (the E6 criterion; in particular E <= E(t0) < 1/2 < pi for t >= t0)", EcompT0 < 10^-3];

(* ---------------------------------------------------------------- B8 ---------------------------------------------------------------- *)
asec["B8  the p7 part of Step 5: D_2(t) is far from the other eight sets in Re log Lambda (conditional on their E_b)"];
(* Re ell1_p7(t) - Re ell1_b(t) = (210 - L_b) t + log|lambda*_p7| - log|lambda*_b| + Re Log(1 + c_p7) - Re Log(1 + c_b) (corner table: levels, lambda*, c).
   |log|lambda*||: log(3125/256) < 3, log(256/27) < 3 (e^3 > 3125/256 > 256/27), log 4 < 2, log(27/4) < 2 (e^2 > 27/4 > 4), partial sums of the
   exponential series; |log|1 -+ r|^2| <= 2 s/(1 - s) at the node (|r| = s); |Re Log(1 + c)| <= cbar/(1 - cbar), cbar >= |c_b| on (0, s0].
   The bound increases with t (210 - L_b >= 4). *)
Module[{corn = Global`pkgGet[cornersFile]["corners"], others, cbar, lstarLog, sep, expPS},
  expPS[k_] := Sum[k^j/j!, {j, 0, 30}];
  achk["B8: e^3 > 3125/256 > 256/27 and e^2 > 27/4 > 4 (partial sums of the exponential series, all terms positive)", expPS[3] > 3125/256 > 256/27 && expPS[2] > 27/4 > 4];
  achk["B8: the corner table (files rule): p7 has level 210, lambda* = 256/3125, c = -(5/4) Q7, g = 2, label 2",
   corn["p7"]["level"] == 210 && corn["p7"]["lambdaStar"] === lamStarP7 && Expand[corn["p7"]["c"] - cP7] === 0 && corn["p7"]["g"] == 2 && corn["p7"]["label"] === "2"];
  others = DeleteCases[Keys[corn], "p7"];
  cbar = Max[Table[epAt[majPoly[corn[b]["c"] /. Global`r -> rS, Append[Qbnd, {rS, 1, 1}]], s0], {b, Keys[corn]}]];
  lstarLog[b_] := Switch[corn[b]["model"], "C", 2 s0/(1 - s0), "A1", 2, "A2", 2, "A3", 3, "A4", 3];
  sep = Table[b -> (210 - corn[b]["level"]) t0 - lstarLog["p7"] - lstarLog[b] - 2 cbar/(1 - cbar), {b, others}];
  Print["  cbar = ", sci[cbar], ";  lower bounds of Re(ell1_2 - ell1_b) for t >= t0: ", Map[#[[1]] -> N[#[[2]], 5] &, sep]];
  achk["B8: all other levels are <= 206 (210 - L_b >= 4 > 0)", AllTrue[others, corn[#]["level"] <= 206 &]];
  achk["B8: for every other label b and every t >= t0, Re(ell1_2(t) - ell1_b(t)) >= " <> ToString[Floor[Min[sep[[All, 2]]]]] <> "; hence D_2(t) and D_b(t) are disjoint whenever E_2(t) + E_b(t) is smaller (e.g. E_b(t0) <= 1)",
   Min[sep[[All, 2]]] > 2];
  sepMin = Min[sep[[All, 2]]]];

(* ---------------------------------------------------------------- data ---------------------------------------------------------------- *)
asec["the data file"];
Epoly = c4 Global`s^4 + c6 Global`s^6;
inShas = <|"c1a4-lib.wl" -> sha[c1Dir <> "/c1a4-lib.wl"], "c1a4-b.wls" -> sha[First[$ScriptCommandLine]],
   "c1a4-a.wls" -> If[Global`pkgFileExistsQ[c1Dir <> "/c1a4-a.wls"], sha[c1Dir <> "/c1a4-a.wls"], "missing"],
   "c1a4-c.wls" -> If[Global`pkgFileExistsQ[c1Dir <> "/c1a4-c.wls"], sha[c1Dir <> "/c1a4-c.wls"], "missing"],
   "inputs" -> Join[Association[Table[("e8-levi-" <> ToString[i] <> ".m") -> sha[leviFile[i]], {i, 8}]],
     <|"e8-group-data.m" -> sha[gdFile], "e8-corners.m" -> sha[cornersFile]|>]|>;
encOut = <|"corner" -> "p7", "label" -> "2", "t0" -> t0, "s0" -> s0, "nmax" -> nmax,
   "Epoly" -> Epoly, "EpolyFull" -> Total[KeyValueMap[#2 Global`s^#1 &, Efull]], "E0" -> EcompT0, "E0approx" -> sci[EcompT0], "Estar" -> rnd[epBound[Ecomp, 4, s0]],
   "EstarMeaning" -> "E(t) <= Estar e^{-2 t} for t >= t0", "lipschitzF" -> lipMax, "lipschitzFapprox" -> sci[lipMax], "uniqueFixedPoint" -> True,
   "selfMapRatios" -> ver["ratios"], "lipschitzRows" -> lip["rows"], "rowOrder" -> {"A1", "A2", "B4", "B3", "B2", "B1", "G", "v", "nu"},
   "gb" -> gP7, "cb" -> cP7, "cbAlongPath" -> -(5/4) Exp[I Pi/30] Global`s^2, "lamstar" -> lamStarP7, "logLamStarCan" -> logLamStarCanP7,
   "remainderLead" -> remLeadP7, "level" -> levelP7, "phaseOverPi" -> phaseOverPiP7,
   "kappaLog" -> Function[{Global`t}, 210 Global`t - (119/12) Pi I],
   "ell1" -> Function[{Global`t}, 210 Global`t - (119/12) Pi I - Log[3125/256] + Log[1 - (5/4) Exp[I Pi/30] Exp[-Global`t]]],
   "polydisc" -> <|"unknowns" -> "x = (A1, A2, B4, B3, B2, B1, G; v; nu) = (a1, a2, b4, b3, b2, b1, g; the double root of P; (1/w3)/M_p)",
     "centre" -> "c = (sigma_1, sigma_2, sigma_4, sigma_5, sigma_6, sigma_7, sigma_8; v2; nuc): sigma_i = S_i(Q, 1) (orbit sums); g(v) = 4/5 - (3 al2 v^2 - 2 al3 v + al4)/(5 v^3) with al2 = Q7 sigma_6/sigma_7^2, al3 = Q7^2 Q6 sigma_5/sigma_7^3, al4 = Q7^3 Q6^2 Q5 sigma_4/sigma_7^4; v1 = g(4/5), v2 = g(v1); nuc = 1/(sigma_7^5 (v1^5 - v1^4 + al2 v1^3 - al3 v1^2 + al4 v1)): the second iterate of the wall map from c0 = (sigma; 4/5; -3125/256) with the base part frozen at sigma",
     "baseRadii" -> rad, "vRadius" -> {Kv, 6}, "nuRadius" -> {Knu, 8}, "meaning" -> "{K, n}: |x_j - centre_j| <= K s^n for every s in (0, s0]",
     "centreDefects" -> <|"deltaV" -> deltaV, "deltaNu" -> deltaNu, "v1minus45" -> m1, "v2minusv1" -> dv21, "nucPlus3125over256" -> nucDev, "Kg" -> Kg|>|>,
   "region" -> <|"D1" -> {1/100, 1/10^4, 1/10^8, 1/50}, "D2" -> {1/100, 1/10^4, 1/10^8, fsAbs - 1/1000}, "R1" -> 7/10, "rhoD1" -> reg1["rho"], "rhoD2" -> reg2["rho"],
     "meaning" -> "D_A4(A, B, Cc, C) = {|al2| <= A, |al3| <= B, |al4| <= Cc, |bf + 256/3125| <= C}: every multiple root of P = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf is a double root vs with |vs - 4/5| <= rho, the other three roots of modulus < R1 < 4/5 - rho <= |vs| (top pair, f1 = f2); the fixed point lies in D1 subset D2 for t >= t0"|>,
   "step5" -> <|"minSeparation" -> sepMin, "meaning" -> "Re(ell1_2(t) - ell1_b(t)) >= minSeparation for every other corner b and t >= t0"|>,
   "Q" -> "Q_k = e^{2 pi i marks_k/120} s^{2 d_k}, marks = (2,4,6,5,4,3,2,3), d = (2,1,1,2,1,1,1,3); Q7 = e^{i pi/30} s^2",
   "scripts" -> inShas,
   "status" -> If[aFail == 0 && aCtrlSeen == aCtrl, "CERTIFIED-LOCAL", "FAILED"],
   "hypotheses" -> {"(H1) E8 Lemma 0 (LR8/a1 F0: the character family {u_i(X') = u_i(X), i != 3} is the orbit-sum family and Lambda = Y_3(X) - Y_3(X') on it; HAND + EXACT data)",
     "(H2) D(Lambda; t) vanishes at Lambda when the fibre over Lambda contains a point X' on a root wall (Disc(u(X')) = prod_beta (1 - e^{<beta, X'>}); the E8 analogue of E7's R-E7-proof section 0; cited)",
     "(H3) the Levi identities S_i = s_i + R_i: EXACT for i = 1, 2, 4..8 (LR8/a1 L2); S_3 = w3 + R_3 is the Stanage task of c1-pre (used only for the value Lambda = kappa_C lambda_C)"},
   "note" -> "agent c1-a4 (stage C1, lr8c1, 15 Oct 2026): certified enclosure of the critical value u_2(t) of the A4 corner p7 for t >= t0: for every t >= t0 the closed set exp(ell1(t) + closed disc(0, E(t))) contains a root of D(.; t) (the Lambda-value kappa_p (T3 - 1/nu) of the unique fixed point in the polydisc of the p7 wall map P = P' = 0, a point of the fibre on the alpha_7 wall with the collision f1 = f2 of the two LARGEST roots of the quintic arm), and |Log rho| <= E(t), rho = u/(kappa_p lambda* (1 + c)). E(t) = Epoly with s = e^{-t/2}; EpolyFull is the exact majorant it dominates on (0, s0]. The wall map is a contraction of the polydisc (Lipschitz lipschitzF), the self-map strict, so u_2(t) is continuous (analytic) in t >= t0. In D1 every multiple root of the quintic arm is the top double root. The count of all roots, simple roots and the lift integer N_2 (Steps 5-7, C2) are not part of this corner file."|>;
outFile = agentDir <> "/data/" <> If[t0 === 5 && nmax === 6, "enc-p7.m", "enc-p7-info-t" <> StringReplace[ToString[t0, InputForm], "/" -> "o"] <> "-n" <> ToString[nmax] <> ".m"];
Global`pkgPut[encOut, outFile];
If[! (t0 === 5 && nmax === 6), Print["  (information/pilot run: the file above is for comparison only)"]];
Print["  written ", outFile, "  (", Global`pkgFileByteCount[outFile], " bytes)"];
achk["B: the data file reads back identically", Global`pkgGet[outFile] === encOut];

(* ---------------------------------------------------------------- B9 ---------------------------------------------------------------- *)
asec["B9  controls"];
Module[{Nw = gtmOfLow[numLow[lamStarP7, -(4/3) Qv[7]]]},
  actrl["B9: the wrong first correction c = -(4/3) Q7 (the A3 pattern): a term of order < 4 survives (order " <> ToString[Min[ordOf[Nw[[1]]]]] <> ")",
   AnyTrue[ordOf[Nw[[1]]], # < 4 &]]];
Module[{Nw = gtmOfLow[numLow[lamStarP7, cP7 + Qv[6] Qv[7]]]},
  actrl["B9: c = -(5/4) Q7 + Q6 Q7 (wrong at order 4 only): orders < 4 cancel but the exact order-4 part is NOT remainderLead",
   AllTrue[ordOf[Nw[[1]]], # >= 4 &] && Expand[partOfOrder[Nw[[1]], 4] - remLeadP7] =!= 0]];
Module[{Nw = gtmOfLow[numLow[-27/256, cP7]]},
  actrl["B9: the wrong lambda* = -27/256 (the A3 value): an order-0 term survives", MemberQ[ordOf[Nw[[1]]], 0]]];
Module[{Nw = gtmOfLow[numLow[4/27, cP7]]},
  actrl["B9: the wrong lambda* = 4/27 (the A2 value): an order-0 term survives", MemberQ[ordOf[Nw[[1]]], 0]]];
Module[{v1 = verifyP7[rad, epBound[mp["SV"], 6, s0]/2, Knu]},
  actrl["B9: the v-radius halved below the bound of F_v (Kv -> bound/2): the self-map inequality for v FAILS",
   ! TrueQ[v1["ok"]["v: |F_v(x) - v2| <= deltaV + sum_k D_vk r_k <= theta Kv s^6, theta < 1, for all s <= s0"]]]];
Module[{v1 = verifyP7[rad, Kv, epBound[mp["SN"], 8, s0]/2]},
  actrl["B9: the nu-radius halved below the bound of F_nu: the self-map inequality for nu FAILS",
   ! TrueQ[v1["ok"]["nu: |F_nu(x) - nuc| <= deltaNu + sum_k D_nu,k r_k <= theta Knu s^8, theta < 1, for all s <= s0"]]]];
Module[{radW = ReplacePart[rad, 2 -> {rad[[2, 1]], rad[[2, 2]] + 2}], v1},
  v1 = verifyP7[radW, Kv, Knu];
  actrl["B9: a base radius with too high an order (A2: s^(n+2)): the base self-map inequality FAILS",
   ! TrueQ[v1["ok"]["base: epMin[M_j] >= n_j and M_j(s) <= theta K_j s^n_j, theta < 1, for all s <= s0, j = 1..7"]]]];
Module[{v0 = verifyP7[rad, Kv, Knu, "c0"], v1 = verifyP7[rad, Kv, Knu, "c1"]},
  Print["  information: the v self-map majorant with the centre c0 (v = 4/5) has min order ", epMin[v0["mp"]["SV"]], ", with the first iterate c1 (v = v1) ", epMin[v1["mp"]["SV"]], " (needed: 6)"];
  actrl["B9: with the leading-value centre c0 (v-centre 4/5, E7's design) the order-6 v-radius self-map FAILS (its defect m1 is O(s^2))",
   ! TrueQ[v0["ok"]["v: |F_v(x) - v2| <= deltaV + sum_k D_vk r_k <= theta Kv s^6, theta < 1, for all s <= s0"]]];
  actrl["B9: with the first iterate c1 (v-centre v1) the order-6 v-radius self-map FAILS (its defect ell m1 is O(s^4)): the second iterate is needed",
   ! TrueQ[v1["ok"]["v: |F_v(x) - v2| <= deltaV + sum_k D_vk r_k <= theta Kv s^6, theta < 1, for all s <= s0"]]]];
Module[{bad = ReplacePart[lip["L"], 8 -> epAdd[lip["L"][[8]], <|0 -> 1|>]]},
  actrl["B9: the contraction test on altered input (L_v + 1) fails", ! (Max[Table[epBound[bad[[i]], 0, s0], {i, 9}]] < 1)]];

aSummaryExit[];
