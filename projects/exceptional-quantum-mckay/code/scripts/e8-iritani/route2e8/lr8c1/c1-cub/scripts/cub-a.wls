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
(* cub-a.wls -- agent c1-cub (E8 stage C1): the EXACT algebra behind Steps 2 and 4 for the corners E2&E1, p1, p8 (symbolic identities only);
   the E8 port of P/work/route2e7/lr7c1/c1-a12/a12-a.wls.
   A0  the corner data (LR8/a1/e8-corners.m) against the brief's table; M_p = Q^{varpi_p - omega_3}; levels, phases, canonical logs; the path.
   A1  the inputs: sha256 against LR8/a1's records; the Weyl orbits (closure, distinctness, sizes); the structure of the E8 Levi form used by the
       majorants (lr's e8-levi-i.m, used as given: S_i = s_i + R_i is PROVED in LR8/a1 for i != 3 and PENDING for i = 3); an input-consistency
       test of s_i + R_i against the orbit sums at random points modulo a prime (evidence, not a proof).
   A2  the walls: the cubic arm (discriminant, b_-+, the function h with its exact coefficients and tail bound), the quadratic arm {8}; the
       arm polynomials and the wall roots (H3); the wall maps.
   A3  the corner identities  den_b (rho_b - 1) = num_b  (rho_b := u_b/(kappa_p lambda*_p (1 + c_p)) = M_p lambda_C/(lambda*_p (1 + c_p))).
   Controls: a perturbed Levi term breaks A1; a non-closed orbit is detected; the wrong sign of the square root in b_- breaks A2; a wrong
   lambda*, a wrong M_p and the wrong branch break A3. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "cub-lib.wl"}]];
Print["cub-a.wls   ", DateString[]];

myCorners = {"E2&E1", "p1", "p8"};

section["A0  the corner data"];
chk["A0: E8 Cartan matrix in the project labelling: chain 1-2-3-4-5-6-7 with 8 on 3 (symmetric, diagonal 2, the edges as stated)",
  Cart == Table[Which[i == j, 2, MemberQ[{{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}, Sort[{i, j}]], -1, True, 0], {i, 8}, {j, 8}]];
chk["A0: marks (2,4,6,5,4,3,2,3) (group data) and d = (2,1,1,2,1,1,1,3) (corner table conventions)",
  marks == {2, 4, 6, 5, 4, 3, 2, 3} && dd == {2, 1, 1, 2, 1, 1, 1, 3} && cornersE8["conventions"]["d"] == dd && cornersE8["conventions"]["marks"] == marks];
chk["A0: alpha_k = sum_j Cart[k, j] omega_j (root coordinates: Cart . Inverse[Cart] = 1), omega_3 = (10,20,30,24,18,12,6,15)",
  Cart . fw == IdentityMatrix[8] && fw[[3]] == {10, 20, 30, 24, 18, 12, 6, 15} && AllTrue[Flatten[fw], IntegerQ]];
(* the brief's table for the three corners *)
briefT = <|"E2&E1" -> <|"label" -> "4'", "model" -> "A1", "arm" -> {2, 1}, "level" -> 200, "lamStar" -> -1/4, "c" -> -Qv[1]/2 - 2 Qv[2], "g" -> 2|>,
   "p1" -> <|"label" -> "2'", "model" -> "A2", "arm" -> {2, 1}, "level" -> 204, "lamStar" -> 4/27, "c" -> -3 Qv[1]/2, "g" -> 3|>,
   "p8" -> <|"label" -> "3'", "model" -> "A1", "arm" -> {8}, "level" -> 202, "lamStar" -> -1/4, "c" -> -2 Qv[8], "g" -> 4|>|>;
Do[Module[{row = cornerRow[nm], bt = briefT[nm]},
   chk["A0 " <> nm <> ": e8-corners.m agrees with the brief: label " <> bt["label"] <> ", model " <> bt["model"] <> ", arm " <> ToString[bt["arm"]] <>
     ", level " <> ToString[bt["level"]] <> ", lambda* " <> ToString[InputForm[bt["lamStar"]]] <> ", c_p " <> ToString[InputForm[bt["c"]]] <> ", g_p " <> ToString[bt["g"]],
    row["label"] === bt["label"] && row["model"] === bt["model"] && row["arm"] === bt["arm"] && row["level"] === bt["level"] &&
     row["lambdaStar"] === bt["lamStar"] && Expand[row["c"] - bt["c"]] === 0 && row["g"] === bt["g"]]], {nm, myCorners}];
predM = <|"E2&E1" -> {0, 1, 0, 0, 0, 0, 0, 0}, "p1" -> {2, 1, 0, 0, 0, 0, 0, 0}, "p8" -> {0, 0, 0, 0, 0, 0, 0, 1}|>;
Mp = <|"E2&E1" -> Qv[2], "p1" -> Qv[1]^2 Qv[2], "p8" -> Qv[8]|>;
Do[Module[{row = cornerRow[nm], vp},
   vp = row["varpi"];
   chk["A0 " <> nm <> ": varpi_p - omega_3 = " <> ToString[predM[nm]] <> " (so M_p = Q^{varpi_p - omega_3} = " <> ToString[InputForm[Mp[nm]]] <> " and kappa_p M_p = e^{<omega_3, X>})",
    vp - fw[[3]] == predM[nm] && row["varpiMinusOm3"] == predM[nm] && Expand[Times @@ (QQ^predM[nm]) - Mp[nm]] === 0 && Expand[row["kappaOverKappaC"] Mp[nm] - 1] === 0];
   chk["A0 " <> nm <> ": level L_p = <varpi_p, d> = " <> ToString[vp . dd] <> " and phase phi_p/pi = Im<varpi_p, xi>/pi = -2 varpi.marks/120 = " <> ToString[InputForm[-2 vp . marks/120]],
    vp . dd == row["level"] && -2 vp . marks/120 == row["phaseOverPi"]]], {nm, myCorners}];
chk["A0: phases phi/pi = -569/60 (E2&E1), -191/20 (p1), -142/15 (p8)", cornerRow["E2&E1"]["phaseOverPi"] == -569/60 && cornerRow["p1"]["phaseOverPi"] == -191/20 && cornerRow["p8"]["phaseOverPi"] == -142/15];
chk["A0: canonical logs of lambda*: -log 4 + i pi (A1: E2&E1, p8), log(4/27) (A2: p1); exp of each is lambda* exactly",
  cornerRow["E2&E1"]["logLambdaStarCanonical"] === I Pi - Log[4] && cornerRow["p8"]["logLambdaStarCanonical"] === I Pi - Log[4] &&
   FullSimplify[cornerRow["p1"]["logLambdaStarCanonical"] - Log[4/27]] === 0 &&
   AllTrue[myCorners, Simplify[Exp[cornerRow[#]["logLambdaStarCanonical"]] - cornerRow[#]["lambdaStar"]] === 0 &]];
(* the path: x_k = <alpha_k, X(t)> = -2 pi i marks_k/120 + d_k t; Q_k = e^{-x_k}; <c, X> = c . x for c in root coordinates *)
Module[{tt, xk, Qk},
  xk = Table[-2 Pi I marks[[k]]/120 + dd[[k]] tt, {k, 8}]; Qk = Exp[-xk];
  chk["A0: along the path Q_k = e^{2 pi i marks_k/120} s^(2 d_k) (s = e^{-t/2}): Q1 = e^{i pi/30} e^{-2t}, Q2 = e^{i pi/15} e^{-t}, Q3 = e^{i pi/10} e^{-t}, Q8 = e^{i pi/20} e^{-3t}, r = e^{-x_3/2} = e^{i pi/20} e^{-t/2}",
   Simplify[Qk - Table[Exp[2 Pi I marks[[k]]/120] Exp[-dd[[k]] tt], {k, 8}]] === Table[0, {8}] &&
    Simplify[{Qk[[1]] - Exp[I Pi/30 - 2 tt], Qk[[2]] - Exp[I Pi/15 - tt], Qk[[3]] - Exp[I Pi/10 - tt], Qk[[8]] - Exp[I Pi/20 - 3 tt], Exp[-xk[[3]]/2] - Exp[I Pi/20 - tt/2]}] === {0, 0, 0, 0, 0}];
  chk["A0: <varpi_p, X(t)> = L_p t + i pi phaseOverPi exactly (E2&E1, p1, p8)",
   AllTrue[myCorners, Simplify[cornerRow[#]["varpi"] . xk - (cornerRow[#]["level"] tt + I Pi cornerRow[#]["phaseOverPi"])] === 0 &]]];
chk["A3/A0: Q^m = e^{-<m, X>} for m in the root lattice (definition Q_k = e^{-x_k}), so kappa_p M_p = e^{<omega_3, X>} (symbolic, the three M_p)",
  AllTrue[myCorners, Simplify[Exp[cornerRow[#]["varpi"] . Array[xx, 8]] (Times @@ (Exp[-Array[xx, 8]]^predM[#])) - Exp[fw[[3]] . Array[xx, 8]]] === 0 &]];

section["A1  the inputs, the orbits, the E8 Levi form (lr's e8-levi-i.m, used as given): structure and input consistency"];
Do[chk["A1: sha256 of " <> FileNameTake[inputFiles[k][[1]]] <> " = " <> StringTake[inputFiles[k][[2]], 8] <> ".. (as recorded in LR8/a1/REPORT.txt)", sha[inputFiles[k][[1]]] === inputFiles[k][[2]]],
  {k, Keys[inputFiles]}];
(* orbits: the BFS output is closed under the simple reflections s_k(w) = w - (w . Cart)_k alpha_k, has distinct elements, contains omega_i,
   and has the size of W omega_i; hence it IS the orbit (closure + generation from omega_i by reflections). *)
Module[{okC, okD, okS, okW},
  okW = Table[MemberQ[orbitOf[i], fw[[i]]], {i, 8}];
  okD = Table[Length[Union[orbitOf[i]]] == orbitSizes[[i]] == Length[orbitOf[i]], {i, 8}];
  okC = Table[Module[{O = orbitOf[i], S = Union[orbitOf[i]]}, AllTrue[Range[8], Function[k, Union[O - Outer[Times, (O . Cart)[[All, k]], UnitVector[8, k]]] === S]]], {i, 8}];
  chk["A1: the eight BFS orbits contain omega_i, have distinct elements and sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280", And @@ Join[okW, okD]];
  chk["A1: each orbit is closed under the eight simple reflections (so it is W omega_i: generated from omega_i by reflections, and W-stable)", And @@ okC];
  Module[{O = orbitOf[7], S, Sp},
   S = Union[O]; Sp = Union[Drop[O, -1]];
   ctrl["A1: the closure test is not vacuous: the 240-orbit with one weight removed is not closed under the reflections",
    ! AllTrue[Range[8], Function[k, Union[Drop[O, -1] - Outer[Times, (Drop[O, -1] . Cart)[[All, k]], UnitVector[8, k]]] === Sp]]]];
  chk["A1: |W omega_i| = |W(E8)|/|W(stabiliser)| for the eight nodes (|W(E8)| = 696729600; stabilisers D7, A1xA6, A2xA4xA1, A4xA3, D5xA2, E6xA1, E7, A7 in the project labelling)",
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
(* input consistency: s_i + R_i = S_i(Q, w) at random points modulo the prime p = 2^61 - 1 (all denominators are monomials in Q and w; the
   values are invertible mod p).  EVIDENCE that the files are the Levi forms of the orbit sums (a probabilistic identity test), not a proof:
   the proof of S_i = s_i + R_i is LR8/a1's full expansion (i != 3) and the Stanage task (i = 3). *)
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
SofQwMod[i_, Qs_, wv_] := Module[{m = mExp[i], lam = orbitOf[i] . Cart, colQ, colW, prod},
   prod = ConstantArray[1, Length[m]];
   Do[prod = Mod[prod PowerMod[Qs[[k]], m[[All, k]], pMod], pMod], {k, 8}];
   Do[prod = Mod[prod PowerMod[wv[[k]], lam[[All, k]], pMod], pMod], {k, 8}];
   Mod[Total[prod], pMod]];
SeedRandom[81501];
Module[{pts = Table[{RandomInteger[{2, pMod - 1}, 8], RandomInteger[{2, pMod - 1}, 8]}, {2}], res, tA = AbsoluteTime[]},
  res = Table[Module[{Qs = pt[[1]], wv = pt[[2]], rl}, rl = leviAtMod[wv, Qs];
      Table[Mod[(sOfI[[i]] /. rl) + evalRmod[i, rl, Qs] - SofQwMod[i, Qs, wv], pMod], {i, 8}]], {pt, pts}];
  chk["A1: s_i + R_i = S_i(Q, w) at 2 random points modulo p = 2^61 - 1, i = 1..8 (input consistency; evidence, not a proof)   [" <> ToString[Round[AbsoluteTime[] - tA, 0.1]] <> " s]",
   Flatten[res] === Table[0, {16}]];
  Module[{Qs = pts[[1, 1]], wv = pts[[1, 2]], rl}, rl = leviAtMod[wv, Qs];
   ctrl["A1: with one Levi term perturbed (+Q2 Q3^2/w3 in R_3) the modular identity fails at the first point",
    Mod[(sOfI[[3]] /. rl) + evalRmod[3, rl, Qs] + Qs[[2]] Qs[[3]]^2 inv[wv[[3]]] - SofQwMod[3, Qs, wv], pMod] =!= 0]]];
Print["  low terms of sigma_i - 1 (s-order <= 8): ", Table[Expand[sigLow[i, 8] - 1], {i, 8}]];

section["A2  the walls"];
Module[{disc, bm, bp, hser, okT},
  disc = Discriminant[T^3 - T^2 + aa T - bb, T];
  chk["A2: disc_T(T^3 - T^2 + a T - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3)", Expand[disc + (27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3)] === 0];
  bm = (9 aa - 2 + 2 (1 - 3 aa)^(3/2))/27; bp = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27;
  chk["A2: b_-+(a) = (9a - 2 +- 2 (1 - 3a)^(3/2))/27 are the two roots of 27 b^2 + (4 - 18a) b - a^2 + 4a^3 (in b)",
   Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bm] === 0 && Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bp] === 0];
  chk["A2: b_+ = -4/27 + 2a/3 - b_-", Simplify[bp - (-4/27 + 2 aa/3 - bm)] === 0];
  ctrl["A2: the other sign of the square root is not O(a^2) (b_+(0) = -4/27 != 0), so b_- is the branch with b(0) = 0", (bp /. aa -> 0) =!= 0];
  hser = Series[4 bm/aa^2, {aa, 0, 30}];
  chk["A2: h(a) := 4 b_-(a)/a^2 = sum_{k>=2} (8/27)|binom(3/2,k)| 3^k a^(k-2): Taylor coefficients to order 30 agree exactly", CoefficientList[Normal[hser], aa] == Table[hCoef[k], {k, 2, 32}]];
  chk["A2: h = 1 + a/2 + (9/16) a^2 + (27/32) a^3 + ...", Table[hCoef[k], {k, 2, 5}] == {1, 1/2, 9/16, 27/32}];
  (* binom(3/2,k) = (3/2)(1/2)(-1/2)...(3/2-k+1)/k!: two positive factors, then k-2 negative ones, so (-1)^k binom(3/2,k) > 0 for k >= 2,
     and 2 (1-3a)^(3/2) = 2 - 9a + sum_{k>=2} 2 |binom(3/2,k)| 3^k a^k for |a| < 1/3 (principal branch: 1 - 3a in the disc |z - 1| < 1). *)
  chk["A2: (-1)^k binom(3/2,k) > 0 for 2 <= k <= 80 (sign pattern of the binomial series; by hand for all k >= 2)", AllTrue[Range[2, 80], (-1)^# Binomial[3/2, #] > 0 &]];
  chk["A2: binom(3/2,k+1)/binom(3/2,k) = (3/2 - k)/(k+1) (symbolic in k), and 0 < (k - 3/2)/(k + 1) < 1 for k >= 2 (since k - 3/2 < k + 1)",
   FullSimplify[FunctionExpand[Binomial[3/2, kk + 1]/Binomial[3/2, kk]] - (3/2 - kk)/(kk + 1)] === 0 &&
    Reduce[kk >= 2 && ! (0 < (kk - 3/2)/(kk + 1) < 1), kk, Reals] === False];
  (* hence |binom(3/2,k)| is decreasing for k >= 2 and, for m >= 1, the tail sum_{k>m} hCoef[k] a^(k-2) is bounded by hCoef[m+1] |a|^(m-1)/(1 - 3|a|):
     hCoef[k] <= hCoef[m+1] 3^(k-m-1) for k > m, because hCoef[k]/3^k = (8/27)|binom(3/2,k)| decreases for k >= 2; cub-b uses m = Kh = 3, 4 *)
  chk["A2: tail constants hCoef[4] = 9/16, hCoef[5] = 27/32, hCoef[6] = 189/128; hCoef[k] <= hCoef[m+1] 3^(k-m-1) for k > m, m = 1..10 (k <= 80)",
   hCoef[4] == 9/16 && hCoef[5] == 27/32 && hCoef[6] == 189/128 &&
    AllTrue[Flatten[Table[{m, k}, {m, 1, 10}, {k, m + 1, 80}], 1], hCoef[#[[2]]] <= hCoef[#[[1]] + 1] 3^(#[[2]] - #[[1]] - 1) &]];
  okT = Table[Module[{x = a0, h = 4 (9 a0 - 2 + 2 (1 - 3 a0)^(3/2))/(27 a0^2)}, N[Abs[h - 1 - x/2 - (9/16) x^2], 40] <= N[(27/32) Abs[x]^3/(1 - 3 Abs[x]), 40]], {a0, {1/100, 1/10, 3/10, -1/10}}];
  chk["A2: numerical sanity of the tail bound |h - 1 - a/2 - (9/16)a^2| <= (27/32)|a|^3/(1 - 3|a|) at a = 1/100, 1/10, 3/10, -1/10 (sampled, not a proof)", And @@ okT];
  chk["A2: the double root at b = b_-(a) is O(a) and at b = b_+(a) is 2/3 + O(a) (a = 1/1000; illustration of which pair collides: e2 = e3 at E2&E1, e1 = e2 at p1)",
   Module[{rtm = T /. Solve[T^3 - T^2 + (1/1000) T - (bm /. aa -> 1/1000) == 0, T], rtp = T /. Solve[T^3 - T^2 + (1/1000) T - (bp /. aa -> 1/1000) == 0, T]},
    Count[N[rtm, 30], x_ /; Abs[x] < 1/100] == 2 && Count[N[rtp, 30], x_ /; Abs[x - 2/3] < 1/100] == 2]];
  chk["A2: the quadratic arm {8}: disc_mu(mu^2 - g mu + Q8 w3) = g^2 - 4 Q8 w3, so w3 = g^2/(4 Q8) is the double root g1 = g2 = g/2",
   Expand[Discriminant[mu^2 - gS mu + Qv[8] W3, mu] - (gS^2 - 4 Qv[8] W3)] === 0 && Expand[(mu^2 - gS mu + Qv[8] W3) /. W3 -> gS^2/(4 Qv[8])] === Expand[(mu - gS/2)^2]];
  (* the arm polynomials from the arm variables (lr / LR8/a1 conventions): their roots are e1..e3, f1..f5, g1, g2 *)
  Module[{wl = Array[wv, 8], e, f, gg, ruleW},
   e = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
   f = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
   gg = {wv[8], Qv[8] wv[3]/wv[8]};
   ruleW = {aS[1] -> Total[e], aS[2] -> SymmetricPolynomial[2, e]/Qv[1], W3 -> wv[3], gS -> Total[gg],
     bS[1] -> Total[f], bS[2] -> SymmetricPolynomial[2, f]/Qv[7], bS[3] -> SymmetricPolynomial[3, f]/(Qv[7]^2 Qv[6]), bS[4] -> SymmetricPolynomial[4, f]/(Qv[7]^3 Qv[6]^2 Qv[5])};
   chk["A2 (H2): prod (mu - e_j) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3; prod (mu - f_j) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q4 Q5^2 Q6^3 Q7^4 w3; prod (mu - g_j) = mu^2 - g mu + Q8 w3 (arm variables of LR8/a1)",
    Together[Times @@ (mu - e) - ((mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3) /. ruleW)] === 0 &&
     Together[Times @@ (mu - f) - ((mu^5 - bS[1] mu^4 + Qv[7] bS[2] mu^3 - Qv[7]^2 Qv[6] bS[3] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mu - Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 W3) /. ruleW)] === 0 &&
     Together[Times @@ (mu - gg) - ((mu^2 - gS mu + Qv[8] W3) /. ruleW)] === 0];
   (* H3: e1/e2 = w^{Cart_1}/Q1, e2/e3 = w^{Cart_2}/Q2, g1/g2 = w^{Cart_8}/Q8; with w_j = e^{<omega_j, X' - X>}, Q_k = e^{-<alpha_k, X>} and
      alpha_k = sum_j Cart[k, j] omega_j this is e^{<alpha_k, X'>}: a double root e2 = e3 (E2&E1), e1 = e2 (p1), g1 = g2 (p8) puts X' on a wall *)
   chk["A2 (H3): e1/e2 = w^{Cart_1}/Q1, e2/e3 = w^{Cart_2}/Q2, g1/g2 = w^{Cart_8}/Q8 (so they are e^{<alpha_1, X'>}, e^{<alpha_2, X'>}, e^{<alpha_8, X'>})",
    Together[e[[1]]/e[[2]] - (Times @@ (wl^Cart[[1]]))/Qv[1]] === 0 && Together[e[[2]]/e[[3]] - (Times @@ (wl^Cart[[2]]))/Qv[2]] === 0 &&
     Together[gg[[1]]/gg[[2]] - (Times @@ (wl^Cart[[8]]))/Qv[8]] === 0]];
  (* the cubic arm polynomial in v = mu/a1: mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 = a1^3 (v^3 - v^2 + al v - be) *)
  chk["A2: mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 = a1^3 (v^3 - v^2 + al v - be) at mu = a1 v, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3",
   Together[(mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3 /. mu -> aS[1] vv0) - aS[1]^3 (vv0^3 - vv0^2 + (Qv[1] aS[2]/aS[1]^2) vv0 - Qv[1]^2 Qv[2] W3/aS[1]^3)] === 0];
  chk["A2: the wall maps: 1/w3 = 4 Q2 a1/(a2^2 h(al)) gives be = b_-(al) = al^2 h/4 (E2&E1); 1/w3 = Q1^2 Q2/(a1^3 b_+) gives be = b_+ (p1); 1/w3 = 4 Q8/g^2 gives g^2 = 4 Q8 w3 (p8)",
   Module[{al = Qv[1] aS[2]/aS[1]^2},
    Together[(Qv[1]^2 Qv[2] W3/aS[1]^3 /. W3 -> aS[2]^2 hh/(4 Qv[2] aS[1])) - al^2 hh/4] === 0 &&
     Together[(Qv[1]^2 Qv[2] W3/aS[1]^3 /. W3 -> aS[1]^3 bpp/(Qv[1]^2 Qv[2])) - bpp] === 0 && Together[(gS^2 - 4 Qv[8] W3) /. W3 -> gS^2/(4 Qv[8])] === 0]];
  (* the same walls as LR8/a1's maps (a1-corner-lib.wl stepIso: nu = (1/w3)/M_p = A1/(A2^2 HF), HF = b_-/al^2 = h/4 (E2&E1); 1/(A1^3 b_+) (p1); 4/G^2 (p8)) *)
  chk["A2: these are LR8/a1's corner maps: (1/w3)/M_p = a1/(a2^2 (h/4)) (E2&E1, M = Q2), 1/(a1^3 b_+) (p1, M = Q1^2 Q2), 4/g^2 (p8, M = Q8)",
   Together[(4 Qv[2] aS[1]/(aS[2]^2 hh))/Qv[2] - aS[1]/(aS[2]^2 (hh/4))] === 0 && Together[(Qv[1]^2 Qv[2]/(aS[1]^3 bpp))/(Qv[1]^2 Qv[2]) - 1/(aS[1]^3 bpp)] === 0 &&
    Together[(4 Qv[8]/gS^2)/Qv[8] - 4/gS^2] === 0]];

section["A3  the corner identities den (rho - 1) = num"];
(* generic symbols: A1, A2, G (base values at the wall point), sig3 (sigma_3), R3s (R_3 at the wall point), hh (h(al)) *)
cE = cornerRow["E2&E1"]["c"]; cP1 = cornerRow["p1"]["c"]; cP8 = cornerRow["p8"]["c"];
numE[c_] := A1^2 A2^2 hh - A1^3 (4 Qv[2] sig3 - 4 Qv[2] R3s + 1 + c);
numP1[c_] := (27/4) A1 Qv[1]^2 Qv[2] sig3 + A1^4 - (9/2) Qv[1] A2 A1^2 + (27/16) Qv[1]^2 A2^2 hh - (27/4) A1 Qv[1]^2 Qv[2] R3s - A1 (1 + c);
numP8[c_] := G^2 - 4 Qv[8] sig3 + 4 Qv[8] R3s - (1 + c);
(* lambda_C = sigma_3 - w3 - R_3 (Lambda = Y_3(X) - Y_3(X') = e^{<omega_3, X>} (sigma_3 - S_3(Q, w)), S_3 = w3 + R_3), lambda = M_p lambda_C *)
rhoOf[M_, lamS_, c_, Wv_] := M (sig3 - 1/Wv - R3s)/(lamS (1 + c));
Module[{al = Qv[1] A2/A1^2, WE, WP1, WP8, bpl},
  WE = 4 Qv[2] A1/(A2^2 hh);                        (* E2&E1: w3 = a1^3 b_-(al)/(Q1^2 Q2), b_- = al^2 h/4 *)
  bpl = -4/27 + 2 al/3 - al^2 hh/4;                 (* b_+ in terms of h (A2) *)
  WP1 = Qv[1]^2 Qv[2]/(A1^3 bpl);                   (* p1: w3 = a1^3 b_+(al)/(Q1^2 Q2) *)
  WP8 = 4 Qv[8]/G^2;                                (* p8: w3 = g^2/(4 Q8) *)
  chk["A3 E2&E1: (rho - 1) A1^3 (1 + c) = A1^2 A2^2 h(al) - A1^3 (4 Q2 sigma_3 - 4 Q2 R_3 + 1 + c), rho = Q2 lambda_C/(-(1/4)(1 + c)), c = -Q1/2 - 2 Q2",
   Together[(rhoOf[Qv[2], -1/4, cE, WE] - 1) A1^3 (1 + cE) - numE[cE]] === 0];
  chk["A3 p1: (rho - 1) A1 (1 + c) = (27/4) A1 Q1^2 Q2 sigma_3 + A1^4 - (9/2) Q1 A2 A1^2 + (27/16) Q1^2 A2^2 h - (27/4) A1 Q1^2 Q2 R_3 - A1 (1 + c), rho = Q1^2 Q2 lambda_C/((4/27)(1 + c)), c = -3 Q1/2",
   Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cP1, WP1] - 1) A1 (1 + cP1) - numP1[cP1]] === 0];
  chk["A3 p8: (rho - 1)(1 - 2 Q8) = G^2 - 4 Q8 sigma_3 + 4 Q8 R_3 - (1 - 2 Q8), rho = Q8 lambda_C/(-(1/4)(1 + c)), c = -2 Q8",
   Together[(rhoOf[Qv[8], -1/4, cP8, WP8] - 1) (1 + cP8) - numP8[cP8]] === 0 && Expand[1 + cP8 - (1 - 2 Qv[8])] === 0];
  chk["A3: the three identities hold with c a free symbol (c enters only through den and the constant)",
   Together[(rhoOf[Qv[2], -1/4, cc, WE] - 1) A1^3 (1 + cc) - numE[cc]] === 0 && Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cc, WP1] - 1) A1 (1 + cc) - numP1[cc]] === 0 &&
    Together[(rhoOf[Qv[8], -1/4, cc, WP8] - 1) (1 + cc) - numP8[cc]] === 0];
  ctrl["A3 E2&E1: with lambda* = +1/4 (wrong sign) the identity fails", Together[(rhoOf[Qv[2], 1/4, cE, WE] - 1) A1^3 (1 + cE) - numE[cE]] =!= 0];
  ctrl["A3 p1: with M_p = Q1 Q2 (wrong scale) the identity fails", Together[(rhoOf[Qv[1] Qv[2], 4/27, cP1, WP1] - 1) A1 (1 + cP1) - numP1[cP1]] =!= 0];
  ctrl["A3 p8: with the A3 value lambda* = -27/256 the identity fails", Together[(rhoOf[Qv[8], -27/256, cP8, WP8] - 1) (1 + cP8) - numP8[cP8]] =!= 0];
  ctrl["A3 p8: with the E7 arm (M_p = Q7, w3 = g^2/(4 Q7)) the identity fails", Together[(rhoOf[Qv[7], -1/4, cP8, 4 Qv[7]/G^2] - 1) (1 + cP8) - numP8[cP8]] =!= 0];
  ctrl["A3 p1: with the wrong branch b_- = al^2 h/4 in place of b_+ the identity fails",
   Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cP1, Qv[1]^2 Qv[2]/(A1^3 al^2 hh/4)] - 1) A1 (1 + cP1) - numP1[cP1]] =!= 0]];
(* the scale: u_b = kappa_p lambda_p with lambda_p = M_p lambda_C (LR8/a1 lamOfIso); kappa_p M_p = e^{<omega_3, X>} (A0), and
   Lambda = e^{<omega_3, X>} lambda_C.  So rho_b = u_b/(kappa_p lambda*_p (1 + c_p)) = M_p lambda_C/(lambda*_p (1 + c_p)). *)

summaryExit[];
