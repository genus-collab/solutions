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
(* c8n-a.wls -- agent c1-node (E8), stage C1, step A: the EXACT algebra behind the node-corner enclosures (symbolic identities only).
   The E8 analogue of E7's c1n-a.wls.
   A0  transcription of the inputs: orbits, Cartan matrix and marks, Levi form R_i (s_i, counts, structure, grade-one parts, 2 m3 - k >= 1),
       the corner table rows C-, C+; and a spot check of the Levi identity S_i(Q, w) = s_i + R_i at two random points MODULO A PRIME for all
       eight orbits (the identities for i != 3 are LR8/a1's full-expansion results; S_3 by full expansion is the Stanage task of c1-pre;
       this spot check only checks that the form is read and used with the right conventions here).
   A1  the frame: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w8) (Cartan row of alpha_3), and the arm variables and their products.
   A2  the node wall maps: the fixed-point equations for w2, w4, w8 make e3 = Q1 Q2 w3/w2, f5 = Q7 Q6 Q5 Q4 w3/w4, g1 = w8 roots of the arm
       polynomials, with e1 e2 = Q1 w2, f1 f2 f3 f4 = Q7^3 Q6^2 Q5 w4, g2 = Q8 w3/w8; the arm variables of the torus point built from these
       roots are these roots; om^2 = w2 w4 w8 with w3 = r om, Q3 = r^2 puts X' on the wall of alpha_3.
   A3  the node identity: lambda_C - lambda*(1 + c) = (sigma3 - 1 - Q3) - sg r (F + y - y1) - R3rest - 2 Q3 y1 + sg r Q3 y1, with
       P0 = a2 b4 g, y = P0 - 1, y1 = Q2 + Q4 + Q8, R3 = Q3 P0/w3 + R3rest, w3 = r om, om = sg sq, sq = sqrt(P), P = w2 w4 w8 = 1 + x,
       F = sq + P0/sq - 2 - y = T1 + (1 + y) T2 - x y/2, and 1/w3 = sg (1 - x/2 + T2)/r.
   A4  the binomial-series constants used for T1, T2.
   A5  level, phase and kappa of the node corners along X = xi + t d; the branch of r; Q2, Q4, Q8 along the path.
   A6  the exact trigonometric identities behind the cos(pi/20) certificate of c8n-b B3.
   Controls: a wrong arm map, a wrong frame monomial, a wrong wall equation, a wrong c, a wrong lambda*, a perturbed Levi term, the other branch. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "c8n-lib.wl"];
Print["c8n-a.wls   ", DateString[]];

(* ================================================================================================================ *)
section["A0  inputs"];
chk["A0: orbit sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 (= |W(E8)|/|W_i|, total 881760), omega_i in W(omega_i), each orbit duplicate-free and W-closed under the 8 simple reflections",
  (Length /@ Table[orbitOf[i], {i, 8}]) == orbitSizes8 && Total[orbitSizes8] == 881760 && AllTrue[Range[8], MemberQ[orbitOf[#], fw8[[#]]] &] &&
   AllTrue[Range[8], Length[Union[orbitOf[#]]] == orbitSizes8[[#]] &] &&
   AllTrue[Range[8], Function[i, Module[{O = orbitOf[i], set}, set = Union[O];
      AllTrue[Range[8], Function[k, Union[O - Outer[Times, (O . Cart8)[[All, k]], UnitVector[8, k]]] === set]]]]]];
chk["A0: Cartan matrix of E8 (chain 1-2-3-4-5-6-7, node 8 on 3) and marks (2,4,6,5,4,3,2,3); Cart . fw = 1",
  Cart8 == {{2, -1, 0, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0, 0}, {0, 0, 0, -1, 2, -1, 0, 0},
    {0, 0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 0, 2}} && marks8 == {2, 4, 6, 5, 4, 3, 2, 3} && Cart8 . fw8 == IdentityMatrix[8] &&
   fw8[[3]] == {10, 20, 30, 24, 18, 12, 6, 15}];
chk["A0: every exponent vector omega_i - omega is a non-negative integer vector, zero only for omega = omega_i (so sigma_i - 1 has non-negative integer coefficients, no constant term)",
  AllTrue[Range[8], Min[sigExp[#]] >= 0 && Count[sigOrd[#], 0] == 1 && AllTrue[Flatten[sigExp[#]], IntegerQ] &]];
chk["A0: the grade-0 part of S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i, and R_i := S_i(gradeTag -> 1) - s_i has no constant term in gradeTag",
  Table[leviS0[i], {i, 8}] === sOfI && AllTrue[Range[8], FreeQ[leviR[#], gradeTag] &]];
Module[{crs = Table[crOf[i], {i, 8}]},
  chk["A0: R_i (W3 -> 1/wv) are polynomials in (a1, a2, b4, b3, b2, b1, g, 1/w3, Q1..Q8) with integer coefficients; 61, 1312, 12133, 3854, 944, 158, 15, 311 monomials",
   AllTrue[Range[8], PolynomialQ[RW[#], RWvars] &] && (Length /@ crs) == {61, 1312, 12133, 3854, 944, 158, 15, 311} && AllTrue[Flatten[crs[[All, All, 2]]], IntegerQ]];
  chk["A0: every monomial of every R_i contains Q3 (m3 >= 1), its Q3-exponent equals its gradeTag-exponent (the alpha_3 grade), and 2 m3 - k >= 1 (k = power of 1/w3)",
   AllTrue[Flatten[crs, 1], #[[1, posQ3]] >= 1 && 2 #[[1, posQ3]] - #[[1, posWv]] >= 1 &] &&
    AllTrue[Range[8], Function[i, Module[{ex = Expand[leviS[i] - leviS0[i]], ml}, ml = If[Head[ex] === Plus, List @@ ex, {ex}];
       AllTrue[ml, Exponent[#, gradeTag] == Exponent[#, Qv[3]] &]]]]];
  chk["A0: grade-one parts: R1 Q1 Q2 Q3 b4 g/w3, R2 Q2 Q3 a1 b4 g/w3, R3 Q3 a2 b4 g/w3, R4 Q3 Q4 a2 b3 g/w3, R5 Q3 Q4 Q5 a2 b2 g/w3, R6 Q3 Q4 Q5 Q6 a2 b1 g/w3, R7 Q3 Q4 Q5 Q6 Q7 a2 g/w3, R8 Q3 Q8 a2 b4/w3",
   Table[Expand[Total[Select[MonomialList[leviR[i], QQ], Exponent[#, Qv[3]] == 1 &]]], {i, 8}] ===
    Expand[{Qv[1] Qv[2] Qv[3] bS[4] gS/W3, Qv[2] Qv[3] aS[1] bS[4] gS/W3, Qv[3] aS[2] bS[4] gS/W3, Qv[3] Qv[4] aS[2] bS[3] gS/W3,
      Qv[3] Qv[4] Qv[5] aS[2] bS[2] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] aS[2] bS[1] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] Qv[7] aS[2] gS/W3, Qv[3] Qv[8] aS[2] bS[4]/W3}] &&
    Table[leviDat[i]["grade1"], {i, 8}] === Table[Expand[Total[Select[MonomialList[leviR[i], QQ], Exponent[#, Qv[3]] == 1 &]]], {i, 8}]];
  chk["A0: ep-orders at the node (|Q_k| = ep^(2 d_k), |1/w3| ~ ep^-1, base symbols order 0): min orders of R_1, R_2, R_4, .., R_8 = 7, 3, 5, 7, 9, 11, 7, attained once each; R_3 min order 1 (its grade-one term only)",
   Table[Min[monoOrd /@ crs[[i, All, 1]]], {i, {1, 2, 4, 5, 6, 7, 8}}] == {7, 3, 5, 7, 9, 11, 7} &&
    AllTrue[{1, 2, 4, 5, 6, 7, 8}, Count[monoOrd /@ crs[[#, All, 1]], Min[monoOrd /@ crs[[#, All, 1]]]] == 1 &] && Min[monoOrd /@ crs[[3, All, 1]]] == 1]];
(* spot check of the Levi identity modulo a prime: S_i(Q, w) = sum_omega Q^(omega_i - omega) w^(Cart . omega) against (s_i + R_i)(arm variables) *)
pSpot = 2305843009213693951;                                             (* 2^61 - 1, prime *)
inv[a_] := PowerMod[a, -1, pSpot];
leviArmMod[Qs_, ws_] := Module[{e, f, g},
   e = {ws[[1]], Mod[Qs[[1]] ws[[2]] inv[ws[[1]]], pSpot], Mod[Qs[[1]] Qs[[2]] ws[[3]] inv[ws[[2]]], pSpot]};
   f = {ws[[7]], Mod[Qs[[7]] ws[[6]] inv[ws[[7]]], pSpot], Mod[Qs[[7]] Qs[[6]] ws[[5]] inv[ws[[6]]], pSpot], Mod[Qs[[7]] Qs[[6]] Qs[[5]] ws[[4]] inv[ws[[5]]], pSpot],
     Mod[Qs[[7]] Qs[[6]] Qs[[5]] Qs[[4]] ws[[3]] inv[ws[[4]]], pSpot]};
   g = {ws[[8]], Mod[Qs[[8]] ws[[3]] inv[ws[[8]]], pSpot]};
   {aS[1] -> Mod[Total[e], pSpot], aS[2] -> Mod[SymmetricPolynomial[2, e] inv[Qs[[1]]], pSpot],
    bS[1] -> Mod[Total[f], pSpot], bS[2] -> Mod[SymmetricPolynomial[2, f] inv[Qs[[7]]], pSpot], bS[3] -> Mod[SymmetricPolynomial[3, f] inv[Qs[[7]]^2 Qs[[6]]], pSpot],
    bS[4] -> Mod[SymmetricPolynomial[4, f] inv[Qs[[7]]^3 Qs[[6]]^2 Qs[[5]]], pSpot], gS -> Mod[Total[g], pSpot], W3 -> ws[[3]]}];
SofQwMod[i_, Qs_, ws_] := Module[{m = sigExp[i], lam = orbitOf[i] . Cart8, a, b},
   a = Mod[Times @@ Table[PowerMod[Qs[[k]], m[[All, k]], pSpot], {k, 8}], pSpot];
   b = Mod[Times @@ Table[PowerMod[ws[[k]], lam[[All, k]], pSpot], {k, 8}], pSpot];
   Mod[Total[Mod[a b, pSpot]], pSpot]];
evalRMod[poly_, rules_] := Module[{cr = CoefficientRules[Expand[poly /. W3 -> 1/wv], RWvars], vals},
   vals = Join[baseSyms /. rules, {inv[W3 /. rules]}, QQ /. rules];
   Mod[Total[Map[Mod[#[[2]] Times @@ MapThread[PowerMod[#1, #2, pSpot] &, {vals, #[[1]]}], pSpot] &, cr]], pSpot]];
SeedRandom[80810];
Module[{ok = True, Qs, ws, rules, d, sv},
  Do[Qs = RandomInteger[{2, pSpot - 1}, 8]; ws = RandomInteger[{2, pSpot - 1}, 8];
   rules = Join[leviArmMod[Qs, ws], Thread[QQ -> Qs]];
   d = Table[Mod[SofQwMod[i, Qs, ws] - (Mod[(sOfI[[i]] /. rules), pSpot] + evalRMod[leviR[i], rules]), pSpot], {i, 8}];
   Print["  point ", pt, ": S_i(Q, w) - (s_i + R_i) mod p = ", d];
   If[d =!= Table[0, {8}], ok = False], {pt, 2}];
  chk["A0: spot check (2 random points mod p = 2^61 - 1, all eight orbits): S_i(Q, w) = s_i + R_i(a1, a2, b4, b3, b2, b1, g, w3) with the arm variables of LR8/a1 (a transcription check, not a proof)", ok];
  rules = Join[leviArmMod[Qs, ws], Thread[QQ -> Qs]];
  ctrl["A0: a perturbed R_3 (one term Q3 a2/w3^2 added) fails the spot check", Mod[SofQwMod[3, Qs, ws] - (Mod[(W3 /. rules), pSpot] + evalRMod[leviR[3] + Qv[3] aS[2]/W3^2, rules]), pSpot] =!= 0];
  ctrl["A0: the E7-type normalisation b4 = e_4(f)/(Q7^3 Q6^2) (Q5 dropped) fails the spot check for S_4",
   Module[{r2 = rules /. (bS[4] -> v_) :> (bS[4] -> Mod[v Qs[[5]], pSpot])}, Mod[SofQwMod[4, Qs, ws] - (Mod[(bS[4] /. r2), pSpot] + evalRMod[leviR[4], r2]), pSpot] =!= 0]]];
Module[{cm = cornC["C-"], cp = cornC["C+"]},
  chk["A0: corner table rows: C- label 6, C+ label 1, level 199, phase -113/12 pi, varpi = omega_3, lambda* = (1 -+ r)^2, log lambda*_can = 2 Log(1 -+ r), c = -+ r (Q2 + Q4 + Q8), g = 5/2, model C",
   cm["label"] === "6" && cp["label"] === "1" && cm["level"] == 199 && cp["level"] == 199 && cm["phaseOverPi"] == -113/12 && cp["phaseOverPi"] == -113/12 &&
    cm["varpi"] == fw8[[3]] && cp["varpi"] == fw8[[3]] && Expand[cm["lambdaStar"] - (1 - r)^2] === 0 && Expand[cp["lambdaStar"] - (1 + r)^2] === 0 &&
    cm["logLambdaStarCanonical"] === 2 Log[1 - r] && cp["logLambdaStarCanonical"] === 2 Log[1 + r] &&
    Expand[cm["c"] + r (Qv[2] + Qv[4] + Qv[8])] === 0 && Expand[cp["c"] - r (Qv[2] + Qv[4] + Qv[8])] === 0 && cm["g"] == 5/2 && cp["g"] == 5/2 &&
    cm["model"] === "C" && cp["model"] === "C" && cm["kappaOverKappaC"] === 1 && cp["kappaOverKappaC"] === 1]];
chk["A0: the corner table's leading remainders are +- r Q2^2/4 (C-: +, C+: -), of order 5 = 2 g_C along the path",
  Expand[cornC["C-"]["remainderLead"] - r Qv[2]^2/4] === 0 && Expand[cornC["C+"]["remainderLead"] + r Qv[2]^2/4] === 0];

(* ================================================================================================================ *)
section["A1  the frame monomial of alpha_3 and the arm variables"];
Module[{w, mon, e1, e2, e3, f1, f2, f3, f4, f5, g1, g2},
  w = Array[ww, 8];
  mon = (1/Qv[3]) Times @@ (w^Cart8[[3]]);                     (* e^{<alpha_3, X'>} = e^{<alpha_3, X>} prod_k w_k^{Cart[3,k]} *)
  chk["A1: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w8) (row 3 of the Cartan matrix: (0, -1, 2, -1, 0, 0, 0, -1))", Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[8])] === 0];
  ctrl["A1: the E7-type monomial w3^2/(Q3 w2 w4 w7) is NOT e^{<alpha_3, X'>} for E8", Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[7])] =!= 0];
  e1 = ww[1]; e2 = Qv[1] ww[2]/ww[1]; e3 = Qv[1] Qv[2] ww[3]/ww[2];
  f1 = ww[7]; f2 = Qv[7] ww[6]/ww[7]; f3 = Qv[7] Qv[6] ww[5]/ww[6]; f4 = Qv[7] Qv[6] Qv[5] ww[4]/ww[5]; f5 = Qv[7] Qv[6] Qv[5] Qv[4] ww[3]/ww[4];
  g1 = ww[8]; g2 = Qv[8] ww[3]/ww[8];
  chk["A1: the arm variables are LR8/a1's (a1-lib.wl eW, fW, gW = lr's note): e = (w1, Q1 w2/w1, Q1 Q2 w3/w2), f = (w7, Q7 w6/w7, Q7 Q6 w5/w6, Q7 Q6 Q5 w4/w5, Q7 Q6 Q5 Q4 w3/w4), g = (w8, Q8 w3/w8)",
   StringContainsQ[leviDat[1]["note"], "e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2"] && StringContainsQ[leviDat[1]["note"], "f5 = Q7 Q6 Q5 Q4 w3/w4"] &&
    StringContainsQ[leviDat[1]["note"], "g1 = w8, g2 = Q8 w3/w8"] && StringContainsQ[leviDat[1]["note"], "b4 = e_4(f)/(Q7^3 Q6^2 Q5)"]];
  chk["A1: product relations e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3; and w2 = e1 e2/Q1, w4 = f1 f2 f3 f4/(Q7^3 Q6^2 Q5), w5 = f1 f2 f3/(Q7^2 Q6), w6 = f1 f2/Q7, w8 = g1",
   Together[{e1 e2 e3 - Qv[1]^2 Qv[2] ww[3], f1 f2 f3 f4 f5 - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] ww[3], g1 g2 - Qv[8] ww[3], e1 e2/Qv[1] - ww[2],
      f1 f2 f3 f4/(Qv[7]^3 Qv[6]^2 Qv[5]) - ww[4], f1 f2 f3/(Qv[7]^2 Qv[6]) - ww[5], f1 f2/Qv[7] - ww[6], g1 - ww[8]}] === Table[0, {8}]]];

(* ================================================================================================================ *)
section["A2  the node wall maps"];
chk["A2: the arm polynomials mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3, mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3, mu^2 - g mu + Q8 w3 have the arm variables as roots (their coefficients are the normalised symmetric functions)",
  Module[{e1, e2, e3, f1, f2, f3, f4, f5, g1, g2, rules},
   e1 = ww[1]; e2 = Qv[1] ww[2]/ww[1]; e3 = Qv[1] Qv[2] ww[3]/ww[2];
   f1 = ww[7]; f2 = Qv[7] ww[6]/ww[7]; f3 = Qv[7] Qv[6] ww[5]/ww[6]; f4 = Qv[7] Qv[6] Qv[5] ww[4]/ww[5]; f5 = Qv[7] Qv[6] Qv[5] Qv[4] ww[3]/ww[4];
   g1 = ww[8]; g2 = Qv[8] ww[3]/ww[8];
   rules = {aS[1] -> e1 + e2 + e3, aS[2] -> SymmetricPolynomial[2, {e1, e2, e3}]/Qv[1], bS[1] -> f1 + f2 + f3 + f4 + f5,
     bS[2] -> SymmetricPolynomial[2, {f1, f2, f3, f4, f5}]/Qv[7], bS[3] -> SymmetricPolynomial[3, {f1, f2, f3, f4, f5}]/(Qv[7]^2 Qv[6]),
     bS[4] -> SymmetricPolynomial[4, {f1, f2, f3, f4, f5}]/(Qv[7]^3 Qv[6]^2 Qv[5]), gS -> g1 + g2, W3 -> ww[3]};
   Together[(cubicE[mu] /. rules) - (mu - e1) (mu - e2) (mu - e3)] === 0 && Together[(quintF[mu] /. rules) - (mu - f1) (mu - f2) (mu - f3) (mu - f4) (mu - f5)] === 0 &&
    Together[(quadG[mu] /. rules) - (mu - g1) (mu - g2)] === 0]];
Module[{w2, w4, w8, e3, f5, g1},
  e3 = Qv[1] Qv[2] W3/w2; f5 = Qv[7] Qv[6] Qv[5] Qv[4] W3/w4; g1 = w8;
  chk["A2: cubic(e3) = Q1 e3 (Phi2(w2) - w2) for e3 := Q1 Q2 w3/w2: the w2-equation makes e3 a root",
   Together[cubicE[e3] - Qv[1] e3 (Phi2[aS[1], aS[2], w2, W3] - w2)] === 0];
  chk["A2: and cubic(mu) = (mu - e3)(mu^2 - (a1 - e3) mu + Q1 w2) + Q1 (Phi2(w2) - w2) mu: the other two roots have e1 e2 = Q1 w2 and e1 + e2 + e3 = a1",
   Together[cubicE[mu] - ((mu - e3) (mu^2 - (aS[1] - e3) mu + Qv[1] w2) + Qv[1] (Phi2[aS[1], aS[2], w2, W3] - w2) mu)] === 0];
  chk["A2: quintic(f5) = Q7^3 Q6^2 Q5 f5 (Phi4(w4) - w4) for f5 := Q7 Q6 Q5 Q4 w3/w4, Phi4 = b4 - Q4 b3 y + Q4^2 Q5 b2 y^2 - Q4^3 Q5^2 Q6 b1 y^3 + Q4^4 Q5^3 Q6^2 Q7 y^4, y = w3/w4: the w4-equation makes f5 a root",
   Together[quintF[f5] - Qv[7]^3 Qv[6]^2 Qv[5] f5 (Phi4[bS[4], bS[3], bS[2], bS[1], w4, W3] - w4)] === 0];
  chk["A2: the w4 map is LR8/a1's quintic recursion (a1 REPORT 2.3: w4 = b4 - Q4 b3 y + Q4^2 Q5 b2 y^2 - Q4^3 Q5^2 Q6 b1 y^3 + Q4^4 Q5^3 Q6^2 Q7 y^4)",
   Expand[Phi4[bS[4], bS[3], bS[2], bS[1], w4, W3] - (bS[4] - Qv[4] bS[3] (W3/w4) + Qv[4]^2 Qv[5] bS[2] (W3/w4)^2 - Qv[4]^3 Qv[5]^2 Qv[6] bS[1] (W3/w4)^3 + Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] (W3/w4)^4)] === 0];
  chk["A2: quintic(mu) = (mu - f5) q(mu) + quintic(f5) with q monic quartic, q(mu) = mu^4 - (b1 - f5) mu^3 + ..., q(0) = quintic(f5)/f5 + Q7^3 Q6^2 Q5 w4: at the fixed point the other four roots have sum b1 - f5 and product q(0) = Q7^3 Q6^2 Q5 w4",
   Module[{qq = PolynomialQuotient[quintF[mu], mu - f5, mu], rem = PolynomialRemainder[quintF[mu], mu - f5, mu]},
    Together[rem - quintF[f5]] === 0 && Together[Coefficient[qq, mu, 4] - 1] === 0 && Together[Coefficient[qq, mu, 3] + (bS[1] - f5)] === 0 &&
     Together[(qq /. mu -> 0) - (quintF[f5]/f5 + Qv[7]^3 Qv[6]^2 Qv[5] w4)] === 0 && Exponent[qq, mu] == 4]];
  chk["A2: quad(g1) = w8 (w8 - Phi8(w8)) for g1 := w8: the w8-equation makes g1 a root; quad(mu) = (mu - g1)(mu - (g - g1)) + quad(g1), and g - Phi8(w8) = Q8 w3/w8, so g2 = g - g1 = Q8 w3/w8 at the fixed point",
   Together[quadG[g1] - w8 (w8 - Phi8[gS, w8, W3])] === 0 && Together[quadG[mu] - ((mu - g1) (mu - (gS - g1)) + quadG[g1])] === 0 &&
    Together[(gS - Phi8[gS, w8, W3]) - Qv[8] W3/w8] === 0];
  ctrl["A2: a wrong w4 map (sign of the y^4 term flipped) does NOT make f5 a root",
   Together[quintF[f5] - Qv[7]^3 Qv[6]^2 Qv[5] f5 ((Phi4[bS[4], bS[3], bS[2], bS[1], w4, W3] - 2 Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] (W3/w4)^4) - w4)] =!= 0];
  ctrl["A2: the E7-type w4 map (the quartic-arm recursion b3 - Q4 b2 y + Q4^2 Q5 b1 y^2 - Q4^3 Q5^2 Q6 y^3, with b4, b3, b2 in place of b3, b2, b1) does NOT make f5 a root",
   Together[quintF[f5] - Qv[7]^3 Qv[6]^2 Qv[5] f5 ((bS[4] - Qv[4] bS[3] W3/w4 + Qv[4]^2 Qv[5] bS[2] W3^2/w4^2 - Qv[4]^3 Qv[5]^2 Qv[6] W3^3/w4^3) - w4)] =!= 0];
  ctrl["A2: a wrong w2 map (Q1 Q2^2 w3^2/w2^2 dropped) does NOT make e3 a root", Together[cubicE[e3] - Qv[1] e3 (aS[2] - Qv[2] W3 aS[1]/w2 - w2)] =!= 0]];
(* the torus point: the arm variables of X' built from the chosen roots are these roots *)
Module[{e1, e2, e3, f1, f2, f3, f4, f5, g1, g2, w, armOfW},
  (* e1, e2: the two other roots of the cubic (any order); f1..f4: the four other roots of the quintic (any order); g1 = w8.
     X' is defined by w_j := e^{<omega_j, X' - X>} = (e1, e1 e2/Q1, w3, f1 f2 f3 f4/(Q7^3 Q6^2 Q5), f1 f2 f3/(Q7^2 Q6), f1 f2/Q7, f1, g1).  Given the
     products of all roots (e1 e2 e3 = Q1^2 Q2 w3, f1 .. f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3), the definitions of the arm variables return the roots: *)
  e3 = Qv[1]^2 Qv[2] W3/(e1 e2); f5 = Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W3/(f1 f2 f3 f4); g2 = Qv[8] W3/g1;
  w = {e1, e1 e2/Qv[1], W3, f1 f2 f3 f4/(Qv[7]^3 Qv[6]^2 Qv[5]), f1 f2 f3/(Qv[7]^2 Qv[6]), f1 f2/Qv[7], f1, g1};
  armOfW = {w[[1]], Qv[1] w[[2]]/w[[1]], Qv[1] Qv[2] w[[3]]/w[[2]], w[[7]], Qv[7] w[[6]]/w[[7]], Qv[7] Qv[6] w[[5]]/w[[6]], Qv[7] Qv[6] Qv[5] w[[4]]/w[[5]],
    Qv[7] Qv[6] Qv[5] Qv[4] w[[3]]/w[[4]], w[[8]], Qv[8] w[[3]]/w[[8]]};
  chk["A2: the arm variables of the torus point w = (e1, e1 e2/Q1, w3, f1 f2 f3 f4/(Q7^3 Q6^2 Q5), f1 f2 f3/(Q7^2 Q6), f1 f2/Q7, f1, g1) are (e1, e2, e3, f1, .., f5, g1, g2)",
   Together[armOfW - {e1, e2, e3, f1, f2, f3, f4, f5, g1, g2}] === Table[0, {10}]];
  chk["A2: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w8) = (r om)^2/(r^2 w2 w4 w8) = 1 when om^2 = w2 w4 w8 (w3 = r om, Q3 = r^2), for both signs om = +- sqrt(w2 w4 w8)",
   Together[(W3^2/(Qv[3] ww[2] ww[4] ww[8]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> Sqrt[ww[2] ww[4] ww[8]]] === 1 &&
    Together[(W3^2/(Qv[3] ww[2] ww[4] ww[8]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> -Sqrt[ww[2] ww[4] ww[8]]] === 1];
  ctrl["A2: with om^2 = w2 w4 (w8 omitted) the point is NOT on the wall", Together[(W3^2/(Qv[3] ww[2] ww[4] ww[8]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> Sqrt[ww[2] ww[4]]] =!= 1]];

(* ================================================================================================================ *)
section["A3  the node identity"];
Module[{y1 = Qv[2] + Qv[4] + Qv[8], P0, R3full, R3rest, Num},
  P0 = aS[2] bS[4] gS;
  R3full = leviR[3]; R3rest = Expand[R3full - Qv[3] P0/W3];
  chk["A3: R3 = Q3 a2 b4 g/w3 + R3rest, where R3rest has no term of grade one (every monomial of R3rest has Q3^m3 with m3 >= 2)",
   AllTrue[CoefficientRules[Expand[R3rest /. W3 -> 1/wv], RWvars], #[[1, posQ3]] >= 2 &]];
  chk["A3: every monomial of R3rest has ep-order >= 9 at the node (|Q_k| = ep^(2 d_k), |1/w3| ~ ep^-1), attained by exactly one monomial (so R3rest is O(ep^9): a bounded symbol suffices at order 5)",
   Module[{o = monoOrd /@ CoefficientRules[Expand[R3rest /. W3 -> 1/wv], RWvars][[All, 1]]}, Min[o] == 9 && Count[o, 9] == 1]];
  Do[Module[{lab = If[sg == 1, "C-", "C+"], cc, lam, lamCC},
     cc = cornC[lab]["c"] /. r -> rS; lam = cornC[lab]["lambdaStar"] /. r -> rS;
     lamCC = sig3S - rS sg sq - (rS^2 P0/(rS sg sq)) - R3r;                 (* lambda_C = sigma_3 - w3 - Q3 P0/w3 - R3rest, w3 = r sg sq *)
     Num = (sig3S - 1 - rS^2) - sg rS (Fs + yS - y1) - R3r - 2 rS^2 y1 + sg rS rS^2 y1;
     chk["A3 " <> lab <> ": lambda_C - lambda*(1 + c) = (sigma3 - 1 - Q3) - sg r (F + y - y1) - R3rest - 2 Q3 y1 + sg r Q3 y1 with F = sq + P0/sq - 2 - y, y = P0 - 1 (sg = " <> ToString[sg] <> ")",
      Together[(lamCC - lam (1 + cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] === 0];
     chk["A3 " <> lab <> ": with Q3 = r^2 and w3 = r om, om = sg sq: w3 + Q3 P0/w3 = sg r (sq + P0/sq) (sg^2 = 1)", Together[(rS sg sq + rS^2 P0/(rS (sg sq))) - sg rS (sq + P0/sq)] === 0];
     ctrl["A3 " <> lab <> ": the identity with the sign-swapped first correction (c -> -c) fails",
      Together[(lamCC - lam (1 - cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] =!= 0];
     ctrl["A3 " <> lab <> ": the identity with the other lambda* (1 +- r)^2 fails",
      Together[(lamCC - (1 + sg rS)^2 (1 + cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] =!= 0]], {sg, {1, -1}}];
  chk["A3: with sqrt(1+x) = 1 + x/2 + T1 and (1+x)^(-1/2) = 1 - x/2 + T2: F = T1 + (1 + y) T2 - x y/2",
   Expand[((1 + xx/2 + T1s) + (1 + yy) (1 - xx/2 + T2s) - 2 - yy) - (T1s + (1 + yy) T2s - xx yy/2)] === 0];
  chk["A3: 1/w3 = 1/(r sg sq) = sg (1 - x/2 + T2)/r when 1/sq = 1 - x/2 + T2 (sg = +-1)",
   AllTrue[{1, -1}, Together[1/(rS # sqq) - # (1/sqq)/rS] === 0 &]];
  chk["A3: every monomial Q3^m3 w3^-k of R_2 becomes sg^k r^(2 m3 - k) (1 - x/2 + T2)^k with 2 m3 - k >= 1 (a polynomial in r)",
   AllTrue[crOf[2], 2 #[[1, posQ3]] - #[[1, posWv]] >= 1 &]]];

(* ================================================================================================================ *)
section["A4  the binomial-series constants"];
chk["A4: binom(a, k+1) = binom(a, k) (a - k)/(k + 1) for a = 1/2, -1/2 (the definition; exact check k = 2..200)",
  AllTrue[Range[2, 200], Binomial[1/2, # + 1] == Binomial[1/2, #] (1/2 - #)/(# + 1) && Binomial[-1/2, # + 1] == Binomial[-1/2, #] (-1/2 - #)/(# + 1) &]];
chk["A4: |(1/2 - k)/(k + 1)| < 1 and |(-1/2 - k)/(k + 1)| < 1 for k >= 2 (so |binom(1/2,k)| <= |binom(1/2,2)| = 1/8, |binom(-1/2,k)| <= |binom(-1/2,2)| = 3/8)",
  Reduce[Abs[(1/2 - k)/(k + 1)] >= 1 && k >= 2, k, Reals] === False && Reduce[Abs[(-1/2 - k)/(k + 1)] >= 1 && k >= 2, k, Reals] === False &&
   Abs[Binomial[1/2, 2]] == 1/8 && Abs[Binomial[-1/2, 2]] == 3/8];
chk["A4: the Taylor coefficients: sqrt(1+x) = 1 + x/2 + sum_{k>=2} binom(1/2,k) x^k, (1+x)^(-1/2) = 1 - x/2 + sum_{k>=2} binom(-1/2,k) x^k (to order 30)",
  CoefficientList[Normal[Series[Sqrt[1 + x], {x, 0, 30}]], x] == Table[Binomial[1/2, k], {k, 0, 30}] &&
   CoefficientList[Normal[Series[1/Sqrt[1 + x], {x, 0, 30}]], x] == Table[Binomial[-1/2, k], {k, 0, 30}]];
ctrl["A4: the constant 1/8 is NOT a bound for |binom(-1/2, 2)| (so the two constants are not interchangeable)", ! (Abs[Binomial[-1/2, 2]] <= 1/8)];

(* ================================================================================================================ *)
section["A5  level, phase, kappa and the branch of r"];
Module[{xi = -2 Pi I marks8/120, x3},
  chk["A5: <omega_3, d> = 199 and Im <omega_3, xi> = -2 pi (omega_3 . marks)/120 = -113 pi/12 (omega_3 = (10, 20, 30, 24, 18, 12, 6, 15) in root coordinates)",
   fw8[[3]] . dd8 == 199 && -2 Pi (fw8[[3]] . marks8)/120 == -113 Pi/12];
  x3 = xi[[3]] + tS dd8[[3]];
  chk["A5: x_3 = <alpha_3, X(t)> = t - i pi/10, so r = e^{-x_3/2} = e^{i pi/20} e^{-t/2} (|r| = s, arg r = pi/20) and r^2 = e^{-x_3} = Q_3",
   Simplify[x3 - (tS - I Pi/10)] === 0 && Simplify[Exp[-x3/2] - Exp[I Pi/20] Exp[-tS/2]] === 0 && Simplify[Exp[-x3/2]^2 - Exp[-x3]] === 0];
  chk["A5: Q_k = e^{-x_k} = e^{pi i marks_k/60} e^{-d_k t}: Q2 = e^{i pi/15} s^2, Q4 = e^{i pi/12} s^4, Q8 = e^{i pi/20} s^6",
   Simplify[Exp[-(xi[[2]] + tS dd8[[2]])] - Exp[I Pi/15] Exp[-tS]] === 0 && Simplify[Exp[-(xi[[4]] + tS dd8[[4]])] - Exp[I Pi/12] Exp[-2 tS]] === 0 &&
    Simplify[Exp[-(xi[[8]] + tS dd8[[8]])] - Exp[I Pi/20] Exp[-3 tS]] === 0];
  chk["A5: the corner table's conventions: Q_k = e^{pi i marks_k/60} e^{-d_k t}, r = e^{i pi/20} e^{-t/2} (note of e8-corners.m), d and marks as here",
   StringContainsQ[corn8["note"], "r = e^{-x_3/2} = e^{i pi/20} e^{-t/2}"] && StringContainsQ[corn8["note"], "Q_k = e^{-<alpha_k, X>} = e^{pi i marks_k/60} e^{-d_k t}"] &&
    corn8["conventions"]["d"] == dd8 && corn8["conventions"]["marks"] == marks8];
  ctrl["A5: the other branch r = -e^{i pi/20} s does not satisfy r = e^{-x_3/2}", Simplify[Exp[-x3/2] + Exp[I Pi/20] Exp[-tS/2]] =!= 0];
  ctrl["A5: the E7 phase pi/12 is NOT arg r for E8", Simplify[Exp[-x3/2] - Exp[I Pi/12] Exp[-tS/2]] =!= 0]];

(* ================================================================================================================ *)
section["A6  the trigonometric identities for the cos(pi/20) certificate"];
chk["A6: cos^2(pi/20) = (1 + cos(pi/10))/2 and cos^2(pi/10) = (5 + sqrt 5)/8 (exact; with cos(pi/20), cos(pi/10) > 0 these give the squaring certificate of c8n-b B3)",
  FullSimplify[Cos[Pi/20]^2 - (1 + Cos[Pi/10])/2] === 0 && FullSimplify[Cos[Pi/10]^2 - (5 + Sqrt[5])/8] === 0 && RootReduce[Cos[Pi/10]^2 - (5 + Sqrt[5])/8] === 0];
ctrl["A6: the E7 identity cos^2(pi/12) = (2 + sqrt 3)/4 is NOT cos^2(pi/20)", FullSimplify[Cos[Pi/20]^2 - (2 + Sqrt[3])/4] =!= 0];

summaryExit[];
