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
(* c8n-b.wls [t0] [slack] [out] [nmax] [nCap] -- agent c1-node (E8), stage C1, step B: the CERTIFIED enclosures of the two node corners of E8.
   EXACT RATIONAL ARITHMETIC ONLY (no machine or arbitrary-precision floats in any check; N[] is used only to print and to choose decimal
   scales for rounding UP).
   Arguments: t0 (default 5); slack (default 11/10: the factor by which a radius exceeds the majorant that produced it in the iteration
   that constructs the polydisc; the proof is the final verification, whatever the slack); out (write data/enc-Cminus.m, data/enc-Cplus.m
   only if this third argument is "out", nmax = 5 and all checks pass); nmax (default 5 = 2 g_C; a PILOT runs with a smaller nmax, which
   proves nothing at the required order and writes nothing); nCap (default 40: exponents of the sigma tallies above nCap are lumped into
   ep^nCap, rounded UP, valid on (0, ep0] by monotonicity).

   For each node corner p in {C- (label 6, sg = +1), C+ (label 1, sg = -1)} and every t >= t0 (ep = s = e^{-t/2} <= ep0, ep0 a certified
   rational upper bound of e^{-t0/2}):
   B1 [Step 3] The wall map F_p (c8n-a A2) in the unknowns v_j = u_j - sigma_{i_j} (u = (a1, a2, b4, b3, b2, b1, g), i = (1, 2, 4, 5, 6, 7, 8)),
      w2, w4, w8, om (w3 = r om):
        v_j -> -R_{i_j}(u, 1/w3);  w2 -> a2 - Q2 w3 a1/w2 + Q1 Q2^2 w3^2/w2^2;
        w4 -> b4 - Q4 b3 y + Q4^2 Q5 b2 y^2 - Q4^3 Q5^2 Q6 b1 y^3 + Q4^4 Q5^3 Q6^2 Q7 y^4 (y = w3/w4);  w8 -> g - Q8 w3/w8;
        om -> sg sqrt(w2 w4 w8) (principal root),
      maps the polydisc P_p(ep) = {|v_j| <= K_j ep^n_j, |w2 - 1| <= Ke ep^ne, |w4 - 1| <= Kf ep^nf, |w8 - 1| <= Kg ep^ng, |om - sg| <= Kw ep^nw}
      into itself for EVERY ep in (0, ep0]; F_p is continuous there (radii at ep0 < 1/10: w2, w4, w8, om != 0, |w2 w4 w8 - 1| < 1/10, so the
      principal square root is analytic there).  Brouwer: a fixed point; by c8n-a A2 a point X' of the fibre on the wall of alpha_3, so
      Lambda = kappa_C lambda_C, lambda_C = sigma_3 - w3 - R_3, is a root of D(.; t).
   B2 [Step 4] At any fixed point in P_p(ep): N := lambda_C - lambda*(1 + c) = sigma3 - sg r (2 + y + F) - R3rest - lambda*(1 + c) (c8n-a A3),
      expanded as a graded Taylor model exact to ep-order nmax = 5 = 2 g_C; all terms of order < 5 cancel EXACTLY (this certifies lambda* =
      (1 -+ r)^2 and the r Q2, r Q4 terms of c = -+ r (Q2 + Q4 + Q8)); |rho - 1| <= epsBar(ep) := epN(ep)/den, den <= |lambda*(1 + c)|, and
      E_b(t) := epsBar(ep)/(1 - epsBar(ep0)) >= |Log rho| (|Log(1 + z)| <= |z|/(1 - |z|)).
   B3 The separation of the C pair: Re(ell1_1 - ell1_6) - E_1 - E_6 >= c ep for all t >= t0, c > 0 an explicit rational; the offset bound
      |Re ell1_b - 199 t| <= offC for Step 5.
   Controls: wrong c (sign; coefficient; c = 0), wrong lambda*, wrong branch, radii too small, ep0 below e^{-t0/2}, a wrong cos bound, rounded-down
   compact polynomials, a rounded-down cap. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "c8n-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
slack = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 11/10];
writeOut = Length[argsB] >= 3 && argsB[[3]] === "out";
nmaxN = If[Length[argsB] >= 4, ToExpression[argsB[[4]]], 5];
nCap = If[Length[argsB] >= 5, ToExpression[argsB[[5]]], 40];
pilot = (nmaxN =!= 5);
Print["c8n-b.wls   ", DateString[], "   t0 = ", t0, "   slack = ", slack, "   write data files: ", writeOut, "   nmax = ", nmaxN, If[pilot, "  (PILOT: not the certified order)", ""], "   nCap = ", nCap];

(* ================================================================================================================ *)
section["B0  ep0 and the sigma majorants"];
ep0 = epZero[t0];
Print["  ep0 = ", ep0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/ep0, all terms positive)"];
chk["B0: e^{-t0/2} < ep0 (exact rational certificate by a partial sum of the exponential series)", epZeroCert[t0, ep0]];
ctrl["B0: a candidate ep0 - 2/10^6 is NOT certified (the certificate can fail)", ! epZeroCert[t0, ep0 - 2/10^6]];
roundUpSig[x_, d_] := If[x == 0, 0, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
(* capUp: exponents >= nCap lumped into ep^nCap with the coefficient sum_{n >= nCap} K_n ep0^(n - nCap) rounded UP (12 digits): dominates on (0, ep0] *)
tailAt[a_Association, nc_] := Total[KeyValueMap[#2 ep0^(#1 - nc) &, KeySelect[a, # >= nc &]]];
capUp[a_Association] := If[Max[Append[Keys[a], -Infinity]] <= nCap, a, epClean[Join[KeySelect[a, # < nCap &], <|nCap -> roundUpSig[tailAt[a, nCap], 12]|>]]];
capDominates[c_Association, a_Association] := epCheck[c] && AllTrue[Keys[KeySelect[a, # < nCap &]], Lookup[c, #, 0] >= a[#] &] && Lookup[c, nCap, 0] >= tailAt[a, nCap] &&
   AllTrue[Keys[c], # <= nCap &];
Qb = Table[{Qv[k], 1, 2 dd8[[k]]}, {k, 8}];                                   (* |Q_k| = ep^(2 dd_k) exactly along the path *)
sdevExact = Table[sigDevEp[baseIdx[[j]]], {j, 7}];                             (* |sigma_{i_j} - 1| <= sdevExact_j(ep): exact tallies of the orbits *)
sdev = capUp /@ sdevExact;
chk["B0: the sigma-deviation majorants (orbit tallies, exact) are ep-polys with non-negative integer coefficients and positive exponents, and their capped forms dominate them on (0, ep0]",
  AllTrue[sdevExact, epCheck[#] && epMin[#] >= 1 && AllTrue[Values[#], IntegerQ] &] && AllTrue[Range[7], capDominates[sdev[[#]], sdevExact[[#]]] &] && AllTrue[sdev, epMin[#] >= 1 &]];
Module[{bad = sdev[[2]]}, bad[nCap] = bad[nCap] 9/10;
  ctrl["B0: a cap coefficient lowered by 10% fails the dominance check", ! capDominates[bad, sdevExact[[2]]]]];
Print["  |sigma - 1| (a1, a2, b4, b3, b2, b1, g): leading orders ", epMin /@ sdev, ";  at ep0: ", sci /@ (epAt[#, ep0] & /@ sdev)];

(* ---------------- helpers ---------------- *)
rnd[x_] := Ceiling[x 10^8]/10^8;                                                (* round a positive rational UP *)
udevOf[rad_] := Table[roundUpSig[epAt[sdev[[j]], ep0] + rad[[j, 1]] ep0^rad[[j, 2]], 12], {j, 7}];   (* |u_j - 1| <= udev_j for all ep <= ep0 *)
bndBase[udev_, wb_] := Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 7}], {{wv, wb[[1]], wb[[2]]}}, Qb];   (* the order of RWvars *)
Rmaj[i_, udev_, wb_] := majRules[crOf[i], bndBase[udev, wb]];
crR3rest = Select[crOf[3], #[[1, posQ3]] >= 2 &];
crR3one = Select[crOf[3], #[[1, posQ3]] == 1 &];
one = <|0 -> 1|>;
nodeMaps[rad_, re_, rf_, rg_, rw_] := Module[{udev, rw0, re0, rf0, rg0, wb, M, Mpe, Mpf, Mg, Mw, w3p},
   udev = udevOf[rad];
   {rw0, re0, rf0, rg0} = (#[[1]] ep0^#[[2]]) & /@ {rw, re, rf, rg};
   wb = {roundUpSig[1/(1 - rw0), 12], -1};                                    (* |1/w3| = 1/(|r| |om|) <= ep^-1/(1 - rw0) *)
   w3p = 1 + rw0;                                                              (* |w3| <= ep (1 + rw0) *)
   M = Table[Rmaj[baseIdx[[j]], udev, wb], {j, 7}];                             (* |v_j'| = |R_{i_j}(u, 1/w3)| *)
   (* |w2' - 1| <= |a2 - 1| + |Q2||w3||a1|/|w2| + |Q1||Q2|^2|w3|^2/|w2|^2:  orders 2, 3, 10 *)
   Mpe = epAdd[sdev[[2]], epOfRad[rad[[2]]], <|3 -> (1 + udev[[1]]) w3p/(1 - re0)|>, <|10 -> w3p^2/(1 - re0)^2|>];
   (* |w4' - 1| <= |b4 - 1| + |Q4||b3||y| + |Q4|^2|Q5||b2||y|^2 + |Q4|^3|Q5|^2|Q6||b1||y|^3 + |Q4|^4|Q5|^3|Q6|^2|Q7||y|^4, |y| = |w3|/|w4|: orders 4, 5, 12, 21, 32 *)
   Mpf = epAdd[sdev[[3]], epOfRad[rad[[3]]], <|5 -> (1 + udev[[4]]) w3p/(1 - rf0)|>, <|12 -> (1 + udev[[5]]) w3p^2/(1 - rf0)^2|>,
     <|21 -> (1 + udev[[6]]) w3p^3/(1 - rf0)^3|>, <|32 -> w3p^4/(1 - rf0)^4|>];
   (* |w8' - 1| <= |g - 1| + |Q8||w3|/|w8|: orders 6, 7 *)
   Mg = epAdd[sdev[[7]], epOfRad[rad[[7]]], <|7 -> w3p/(1 - rg0)|>];
   (* |om' - sg| = |sqrt(P) - 1| <= |P - 1| <= (1 + |w2-1|)(1 + |w4-1|)(1 + |w8-1|) - 1  (|sqrt(1+x) - 1| = |x|/|1 + sqrt(1+x)| <= |x|, Re sqrt > 0) *)
   Mw = epAdd[epMul[epMul[epAdd[one, epOfRad[re]], epAdd[one, epOfRad[rf]]], epAdd[one, epOfRad[rg]]], <|0 -> -1|>];
   <|"udev" -> udev, "wb" -> wb, "M" -> M, "Mpe" -> Mpe, "Mpf" -> Mpf, "Mg" -> Mg, "Mw" -> Mw, "r0" -> {rw0, re0, rf0, rg0}|>];
upd[M_] := {rnd[slack epBound[M, epMin[M], ep0]], epMin[M]};
okIn[M_, {K_, n_}] := epCheck[M] && epMin[M] >= n && epBound[M, n, ep0] <= K;
verifyNode[rads_] := Module[{rad, re, rf, rg, rw, mp, oks, small},
   {rad, re, rf, rg, rw} = rads;
   mp = nodeMaps[rad, re, rf, rg, rw];
   oks = Join[Table[okIn[mp["M"][[j]], rad[[j]]], {j, 7}], {okIn[mp["Mpe"], re], okIn[mp["Mpf"], rf], okIn[mp["Mg"], rg], okIn[mp["Mw"], rw]}];
   small = Join[Thread[mp["r0"] < 1/10], Thread[mp["udev"] < 1/10], {epAt[mp["Mw"], ep0] < 1/10}];
   <|"maps" -> mp, "oks" -> oks, "small" -> small, "ok" -> (And @@ oks) && (And @@ small)|>];

(* ================================================================================================================ *)
section["B1  the self-map of the node wall map (Step 3)"];
rads = {ConstantArray[{1/100, 0}, 7], {1/100, 0}, {1/100, 0}, {1/100, 0}, {1/100, 0}};
Do[Module[{mp = nodeMaps @@ rads},
   rads = {Table[upd[mp["M"][[j]]], {j, 7}], upd[mp["Mpe"]], upd[mp["Mpf"]], upd[mp["Mg"]], upd[mp["Mw"]]}], {it, 8}];
ver = verifyNode[rads];
{radV, radE, radF, radG, radW} = rads;
Print["  radii {K, ep-order}:  v (a1, a2, b4, b3, b2, b1, g) ", radV, ";  |w2-1| ", radE, ", |w4-1| ", radF, ", |w8-1| ", radG, ", |om - sg| ", radW];
Print["  at ep0: |v_j| <= ", sci /@ (#[[1]] ep0^#[[2]] & /@ radV), ";  |w2-1|, |w4-1|, |w8-1|, |om-sg| <= ", sci /@ (#[[1]] ep0^#[[2]] & /@ {radE, radF, radG, radW})];
Print["  margins (image bound/radius at ep0): ", N[Join[Table[epAt[ver["maps"]["M"][[j]], ep0]/(radV[[j, 1]] ep0^radV[[j, 2]]), {j, 7}],
     {epAt[ver["maps"]["Mpe"], ep0]/(radE[[1]] ep0^radE[[2]]), epAt[ver["maps"]["Mpf"], ep0]/(radF[[1]] ep0^radF[[2]]), epAt[ver["maps"]["Mg"], ep0]/(radG[[1]] ep0^radG[[2]]),
      epAt[ver["maps"]["Mw"], ep0]/(radW[[1]] ep0^radW[[2]])}], 4]];
Print["  udev (|u_j - 1| <= at ep0): ", sci /@ ver["maps"]["udev"], ";  |1/w3| <= ", N[ver["maps"]["wb"][[1]], 10], " ep^-1;  Mw(ep0) = ", sci[epAt[ver["maps"]["Mw"], ep0]]];
chk["B1: the node wall map sends the polydisc P(ep) into itself for every ep in (0, ep0] (11 inequalities, monotone majorants; the same radii serve C- and C+, the map depends on sg only through om -> sg sqrt(.))",
  And @@ ver["oks"]];
chk["B1: the polydisc orders are those of the R_i at the node: v (a1, a2, b4, b3, b2, b1, g) of orders (7, 3, 5, 7, 9, 11, 7), |w2-1| 2, |w4-1| 4, |w8-1| 6, |om - sg| 2",
  radV[[All, 2]] == {7, 3, 5, 7, 9, 11, 7} && {radE[[2]], radF[[2]], radG[[2]], radW[[2]]} == {2, 4, 6, 2}];
chk["B1: continuity and branch: the radii of w2, w4, w8, om at ep0 are < 1/10 (divisors w2, w4, w8, om, w3 = r om nonzero), |u_j - 1| < 1/10, and |w2 w4 w8 - 1| <= Mw(ep0) < 1/10 (principal sqrt analytic)",
  And @@ ver["small"]];
chk["B1: all majorants used are ep-polys with non-negative rational coefficients and integer exponents (monotonicity applies)",
  AllTrue[Join[ver["maps"]["M"], {ver["maps"]["Mpe"], ver["maps"]["Mpf"], ver["maps"]["Mg"], ver["maps"]["Mw"]}], epCheck]];
(* controls: radii too small *)
Module[{rr2 = rads, v2},
  rr2[[5]] = {rads[[5, 1]]/4, rads[[5, 2]]};
  v2 = verifyNode[rr2];
  ctrl["B1: with the om-radius divided by 4 the self-map check FAILS", ! (And @@ v2["oks"])];
  rr2 = rads; rr2[[1, 2]] = {rads[[1, 2, 1]]/4, rads[[1, 2, 2]]};
  v2 = verifyNode[rr2];
  ctrl["B1: with the a2-radius divided by 4 the self-map check FAILS", ! (And @@ v2["oks"])];
  rr2 = rads; rr2[[1, 2]] = {rads[[1, 2, 1]], rads[[1, 2, 2]] + 1};
  v2 = verifyNode[rr2];
  ctrl["B1: with the a2-radius of one order higher (K ep^4 instead of K ep^3) the self-map check FAILS", ! (And @@ v2["oks"])];
  rr2 = rads; rr2[[3]] = {rads[[3, 1]]/4, rads[[3, 2]]};
  v2 = verifyNode[rr2];
  ctrl["B1: with the w4-radius divided by 4 (the quintic arm) the self-map check FAILS", ! (And @@ v2["oks"])]];

(* ================================================================================================================ *)
section["B2  the value (Step 4)"];
udevF = ver["maps"]["udev"]; wbF = ver["maps"]["wb"];
chk["B2: R_3 = Q3 a2 b4 g/w3 (coefficient 1) + R3rest, R3rest = the monomials with m3 >= 2, all of ep-order >= 9",
  crR3one === {{0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0} -> 1} && Length[crR3rest] == Length[crOf[3]] - 1 && Min[monoOrd /@ crR3rest[[All, 1]]] == 9];
R3r = majRules[crR3rest, bndBase[udevF, wbF]];
xPoly = ver["maps"]["Mw"];                                                     (* |x| = |w2 w4 w8 - 1| at the fixed point *)
xK = {epBound[xPoly, epMin[xPoly], ep0], epMin[xPoly]};
yPoly = epAdd[epMul[epMul[epAdd[one, sdev[[2]], epOfRad[radV[[2]]]], epAdd[one, sdev[[3]], epOfRad[radV[[3]]]]], epAdd[one, sdev[[7]], epOfRad[radV[[7]]]]], <|0 -> -1|>];
yK = {epBound[yPoly, epMin[yPoly], ep0], epMin[yPoly]};                        (* |y| = |a2 b4 g - 1| *)
e0x = xK[[1]] ep0^xK[[2]];
R3K = {epBound[R3r, epMin[R3r], ep0], epMin[R3r]};
Print["  |x| = |w2 w4 w8 - 1| <= ", sci[xK[[1]]], " ep^", xK[[2]], ";  |y| = |a2 b4 g - 1| <= ", sci[yK[[1]]], " ep^", yK[[2]], ";  |R3rest| <= ", sci[R3K[[1]]], " ep^", R3K[[2]]];
chk["B2: |x| <= xK ep^2 with xK ep0^2 < 1 (so the T1, T2 series converge: |T1| <= (1/8)|x|^2/(1-|x|), |T2| <= (3/8)|x|^2/(1-|x|)), |y| = O(ep^2), and R3rest is O(ep^9) (order > nmax: a bounded symbol suffices)",
  e0x < 1 && xK[[2]] >= 2 && yK[[2]] >= 2 && R3K[[2]] >= 9 && R3K[[2]] > nmaxN && epCheck[xPoly] && epCheck[yPoly] && epCheck[R3r]];
gsN = Join[DeleteCases[Qb, {Qv[3], _, _}], {{rr, 1, 1}}, Table[{vv[j], radV[[j, 1]], radV[[j, 2]]}, {j, 7}],
   {{T1s, (1/8) xK[[1]]^2/(1 - e0x), 2 xK[[2]]}, {T2s, (3/8) xK[[1]]^2/(1 - e0x), 2 xK[[2]]}, {xs, xK[[1]], xK[[2]]}, {ys, yK[[1]], yK[[2]]},
    {R3rs, R3K[[1]], R3K[[2]]}}];
gN[e_] := gtm[e /. Qv[3] -> rr^2, gsN, nmaxN];                                  (* at C: Q3 = r^2 exactly (r = e^{-x_3/2}) *)
gMN[a_, b_] := gtmMul[a, b, gsN, nmaxN];
(* sigma_i as a GTM: the exact monomials of order <= nmax and the (capped, rounded-up) tally of the others: an exact split of the orbit sum *)
sigG[i_] := sigG[i] = {Expand[sigLow[i, nmaxN] /. Qv[3] -> rr^2], capUp[sigHighEp[i, nmaxN]]};
chk["B2: the sigma GTMs split the orbit sums exactly: low part + (number of weights of the high part) = orbit size, and the capped high tallies dominate the exact ones",
  AllTrue[{1, 2, 3, 4, 8}, Function[i, Module[{lowN = Length[MonomialList[sigLow[i, nmaxN]]], hi = sigHighEp[i, nmaxN]},
      lowN + Total[Values[hi]] == orbitSizes8[[i]] && capDominates[capUp[hi], hi] && epMin[hi] > nmaxN]]]];
Ug[j_] := Ug[j] = gtmAdd[sigG[baseIdx[[j]]], {vv[j], <||>}];                   (* u_j = sigma_{i_j} + v_j *)
(* a2 = sigma2 - R_2(u, 1/w3) EXACTLY in its monomials of order <= nmax, with 1/w3 = sg (1 - x/2 + T2)/r and Q3 = r^2: a monomial Q3^m3 w3^-k becomes
   sg^k r^(2 m3 - k) (1 - x/2 + T2)^k; the monomials of order > nmax are majorised directly on the polydisc (|u_j| <= 1 + udev_j, |1/w3| <= wb ep^-1) *)
R2lo = Select[crOf[2], monoOrd[#[[1]]] <= nmaxN &]; R2hi = Select[crOf[2], monoOrd[#[[1]]] > nmaxN &];
R2hiMaj = majRules[R2hi, bndBase[udevF, wbF]];
Print["  R_2: ", Length[R2lo], " monomials of order <= ", nmaxN, " kept exactly, ", Length[R2hi], " majorised (min order ", Min[monoOrd /@ R2hi[[All, 1]]], ", bound ", sci[epBound[R2hiMaj, epMin[R2hiMaj], ep0]], " ep^", epMin[R2hiMaj], ")"];
chk["B2: the majorised part of R_2 consists of monomials of order > nmax (its majorant has min exponent > nmax)", epMin[R2hiMaj] > nmaxN && epCheck[R2hiMaj]];
R2gtm[sg_] := R2gtm[sg] = Module[{IZ = gN[sg (1 - xs/2 + T2s)], lo},
   lo = Map[Function[term, Module[{ex = term[[1]], mono},
       mono = term[[2]] (Times @@ (QQ^ReplacePart[ex[[9 ;; 16]], 3 -> 0])) rr^(2 ex[[posQ3]] - ex[[posWv]]);
       gtmMulL[Join[{gN[mono]}, Flatten[Table[ConstantArray[Ug[j], ex[[j]]], {j, 7}], 1], ConstantArray[IZ, ex[[posWv]]]], gsN, nmaxN]]], R2lo];
   gtmAdd[Fold[gtmAdd, {0, <||>}, lo], {0, R2hiMaj}]];
(* N = sigma3 - sg r (2 + y + F) - R3rest - lamS (1 + cc), y = a2 b4 g - 1 (a2 as above, b4 = sigma4 + v_b4, g = sigma8 + v_g), F = T1 + (1 + y) T2 - x y/2 *)
nodeInner[sg_] := nodeInner[sg] = Module[{A2g, Ym},
   A2g = gtmAdd[sigG[2], gtmNeg[R2gtm[sg]]];
   Ym = gtmAdd[gMN[gMN[A2g, Ug[3]], Ug[7]], gN[-1]];
   gtmScal[gMN[gN[rr], gtmAdd[gN[2 + T1s + (1 + ys) T2s - xs ys/2], Ym]], -sg]];    (* -sg r (2 + y + F) *)
nodeNum[sg_, lamS_, cc_] := gtmAdd[sigG[3], nodeInner[sg], gN[-R3rs], gN[-(lamS (1 + cc))]];
cornerData = <|"C-" -> <|"sg" -> 1, "label" -> "6", "file" -> "enc-Cminus.m"|>, "C+" -> <|"sg" -> -1, "label" -> "1", "file" -> "enc-Cplus.m"|>|>;
cb0 = ep0 (ep0^2 + ep0^4 + ep0^6);                                              (* |r y1| <= ep (ep^2 + ep^4 + ep^6) = cb *)
den0 = (1 - ep0)^2 (1 - cb0);                                                  (* |(1 - sg r)^2 (1 - sg r y1)| >= den0 for ep <= ep0 *)
chk["B2: den0 = (1 - ep0)^2 (1 - ep0 (ep0^2 + ep0^4 + ep0^6)) > 0 bounds |lambda*(1 + c)| from below on (0, ep0] (|r| = ep, |y1| = |Q2 + Q4 + Q8| <= ep^2 + ep^4 + ep^6)", den0 > 0 && cb0 < 1];
(* compact dominating polynomial (as E7): coefficients of s^5..s^nKeep rounded UP to 8 significant digits, the tail folded into s^(nKeep+1) *)
nKeep = 14;
tailOf[a_Association, nk_] := Total[KeyValueMap[#2 ep0^(#1 - nk - 1) &, KeySelect[a, # > nk &]]];
compactUp[a_Association, nk_] := epClean[Join[Map[roundUpSig[#, 8] &, KeySelect[a, # <= nk &]], <|nk + 1 -> roundUpSig[tailOf[a, nk], 8]|>]];
dominates[c_Association, a_Association, nk_] := epCheck[c] && AllTrue[Keys[c], nmaxN <= # <= nk + 1 &] &&
   AllTrue[Keys[KeySelect[a, # <= nk &]], Lookup[c, #, 0] >= a[#] &] && Lookup[c, nk + 1, 0] >= tailOf[a, nk];
results = <||>;
Do[Module[{sg = cornerData[cn]["sg"], lab = cornerData[cn]["label"], lamS, cc, N0, epN, low, epsBar, e0, Epoly, Ecomp, Kb, t1 = AbsoluteTime[]},
   lamS = cornC[cn]["lambdaStar"] /. r -> rr; cc = cornC[cn]["c"] /. r -> rr;
   N0 = nodeNum[sg, lamS, cc];
   low = N0[[1]]; epN = gtmBound[N0, gsN];
   Print["  ", cn, " (label ", lab, ", sg = ", sg, "): lambda* = ", lamS, ", c = ", cc, "   [", Round[AbsoluteTime[] - t1, 0.1], " s]"];
   Print["    N: exact part up to ep-order ", nmaxN, " = ", InputForm[low], ";  remainder min order ", epMin[N0[[2]]], ", ", Length[N0[[2]]], " terms"];
   chk["B2 " <> cn <> ": all terms of N of ep-order < " <> ToString[nmaxN] <> " cancel EXACTLY (certifies lambda* = " <> ToString[InputForm[lamS /. rr -> r]] <>
     " and the terms of c = " <> ToString[InputForm[cc /. rr -> r]] <> " of order < " <> ToString[nmaxN] <> ")",
    epMin[epN] >= nmaxN && epCheck[epN]];
   If[! pilot,
    chk["B2 " <> cn <> ": the exact part of N is exactly -sg r (T1 + T2 - x y/2) (order 5); no r Q2 (order 3) or r Q4 (order 5) term survives, so lambda* and the r Q2 and r Q4 terms of c are certified (r Q8 is of order 7 > 2 g_C)",
     Expand[low - (-sg) rr (T1s + T2s - xs ys/2)] === 0];
    chk["B2 " <> cn <> ": the bound is not vacuous: N is not O(ep^6) (its majorant has an ep^5 term)", epMin[epN] == 5];
    chk["B2 " <> cn <> ": consistency with the corner table: the exact part at the leading values x -> Q2, y -> Q2, T1 -> -x^2/8, T2 -> 3x^2/8 is the table's remainderLead " <>
      ToString[InputForm[cornC[cn]["remainderLead"]]],
     Expand[(low /. {T1s -> -xs^2/8, T2s -> 3 xs^2/8} /. {xs -> Qv[2], ys -> Qv[2]}) - (cornC[cn]["remainderLead"] /. r -> rr)] === 0]];
   epsBar = epScale[epN, 1/den0];
   e0 = epAt[epsBar, ep0];
   Epoly = epScale[epsBar, 1/(1 - e0)];                                       (* |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(ep)/(1 - epsBar(ep0)) *)
   Print["    |rho - 1| <= epsBar(ep) <= ", sci[epBound[epsBar, epMin[epsBar], ep0]], " ep^", epMin[epsBar], ";  epsBar(ep0) = ", sci[e0], ";  exact E_b: ", Length[Epoly], " terms, exponents ", epMin[Epoly], "..",
    Max[Keys[Epoly]], ", ", ByteCount[Epoly], " bytes;  E_b(t0) = ", sci[epAt[Epoly, ep0]], "   [", Round[AbsoluteTime[] - t1, 0.1], " s]"];
   chk["B2 " <> cn <> ": epsBar(ep0) < 1/2, and the exact E_b is an ep-poly with non-negative rational coefficients and all exponents >= " <> ToString[nmaxN] <> If[pilot, "", " = 2 g_C"],
    e0 < 1/2 && epCheck[Epoly] && epMin[Epoly] >= nmaxN];
   Ecomp = compactUp[Epoly, nKeep];
   chk["B2 " <> cn <> ": the compact E_b (" <> ToString[Length[Ecomp]] <> " terms, exponents " <> ToString[epMin[Ecomp]] <> ".." <> ToString[nKeep + 1] <> ") dominates the exact E_b on (0, ep0]: coefficientwise for n <= " <>
     ToString[nKeep] <> ", and its s^" <> ToString[nKeep + 1] <> " coefficient >= the tail bound sum_{n>" <> ToString[nKeep] <> "} E_n ep0^(n-" <> ToString[nKeep + 1] <> ") (exact)",
    dominates[Ecomp, Epoly, nKeep] && epMin[Ecomp] >= nmaxN];
   Kb = epBound[Ecomp, epMin[Ecomp], ep0];
   Print["    compact E_b(s) = ", InputForm[epPoly[Ecomp, Global`s]]];
   Print["    E_b(t) <= ", sci[Kb], " e^{-", epMin[Ecomp], " t/2}  (t >= ", t0, ");  E_b(t0) = ", sci[epAt[Ecomp, ep0]], " (exact E_b(t0) = ", sci[epAt[Epoly, ep0]], ")"];
   chk["B2 " <> cn <> ": E_b(t0) < 10^-3 (compact E_b)", epAt[Ecomp, ep0] < 10^-3];
   If[cn === "C-", EexactCm = Epoly];
   results[cn] = <|"sg" -> sg, "label" -> lab, "lamS" -> lamS, "c" -> cc, "low" -> low, "epsBar0" -> e0, "Epoly" -> Ecomp, "Kb" -> Kb, "Et0" -> epAt[Ecomp, ep0],
     "exactStats" -> {Length[Epoly], epMin[Epoly], Max[Keys[Epoly]], ByteCount[Epoly], N[epAt[Epoly, ep0], 10]}|>],
  {cn, {"C-", "C+"}}];
Module[{bad = results["C-"]["Epoly"], k0 = epMin[results["C-"]["Epoly"]]},
  bad[k0] = Floor[EexactCm[k0] 10^3]/10^3;
  ctrl["B2: a compact polynomial whose s^" <> ToString[k0] <> " coefficient is rounded DOWN (" <> sci[bad[k0]] <> " < exact " <> sci[EexactCm[k0]] <> ") fails the dominance check", ! dominates[bad, EexactCm, nKeep]];
  bad = results["C-"]["Epoly"]; bad[nKeep + 1] = bad[nKeep + 1]/2;
  ctrl["B2: a compact polynomial whose tail coefficient is halved fails the dominance check", ! dominates[bad, EexactCm, nKeep]]];
Clear[EexactCm];

(* ---------------- controls of Step 4 ---------------- *)
Module[{lamS = (1 - rr)^2, y1 = Qv[2] + Qv[4] + Qv[8], cases},
  cases = {
    {"C-: c with the wrong sign (+r (Q2 + Q4 + Q8))", nodeNum[1, lamS, rr y1]},
    {"C-: c with the wrong Q2 coefficient (-r (Q2/2 + Q4 + Q8))", nodeNum[1, lamS, -rr (Qv[2]/2 + Qv[4] + Qv[8])]},
    {"C-: no first correction (c = 0)", nodeNum[1, lamS, 0]},
    {"C-: wrong lambda* (1 - 2 r, the r^2 dropped)", nodeNum[1, 1 - 2 rr, -rr y1]},
    {"C-: wrong branch (the C+ fixed point, om = -sqrt(P), against the C- value (1 - r)^2 (1 - r y1))", nodeNum[-1, lamS, -rr y1]},
    {"C+: c with the wrong sign (-r (Q2 + Q4 + Q8))", nodeNum[-1, (1 + rr)^2, -rr y1]}};
  Do[Module[{epN = gtmBound[cs[[2]], gsN]},
     Print["    control ", cs[[1]], ": min order of N = ", epMin[epN], ";  lowest terms ", Short[Select[MonomialList[cs[[2, 1]], Join[{rr}, QQ]], (Exponent[#, rr] + Exponent[#, QQ] . (2 dd8)) < nmaxN &], 3]];
     ctrl["B2: " <> cs[[1]] <> ": the exact cancellation below order " <> ToString[nmaxN] <> " FAILS", ! (epMin[epN] >= nmaxN)]], {cs, cases}];
  (* the r Q4 term of c is of order 5 = 2 g_C itself: a wrong coefficient does not spoil the cancellation BELOW order 5, it leaves an r Q4 monomial in the
     exact order-5 part, so the controls are on the exact order-5 identity of the check above *)
  If[! pilot,
   Do[Module[{N1 = nodeNum[cs[[2]], cs[[3]], cs[[4]]], sg = cs[[2]]},
      Print["    control ", cs[[1]], ": exact order-5 part minus -sg r (T1 + T2 - x y/2) = ", InputForm[Expand[N1[[1]] - (-sg) rr (T1s + T2s - xs ys/2)]]];
      ctrl["B2: " <> cs[[1]] <> ": the exact order-5 identity N_5 = -sg r (T1 + T2 - x y/2) FAILS", Expand[N1[[1]] - (-sg) rr (T1s + T2s - xs ys/2)] =!= 0]],
    {cs, {{"C-: c with the wrong Q4 coefficient (-r (Q2 + 2 Q4 + Q8))", 1, lamS, -rr (Qv[2] + 2 Qv[4] + Qv[8])},
      {"C+: c without its r Q4 term (+r (Q2 + Q8))", -1, (1 + rr)^2, rr (Qv[2] + Qv[8])}}}];
   Module[{N1 = nodeNum[1, lamS, -rr (Qv[2] + Qv[4] + 2 Qv[8])]},
     Print["    (information, not a control: a wrong r Q8 coefficient, -r (Q2 + Q4 + 2 Q8), leaves the order-5 identity intact (",
      Expand[N1[[1]] - (-1) rr (T1s + T2s - xs ys/2)] === 0, "): r Q8 = O(ep^7) is beyond 2 g_C = 5 and is not determined by Step 4; the table's r Q8 term is LR8/a1's exact s^16 series)"]]]];

(* ================================================================================================================ *)
section["B3  the separation of the C pair"];
(* Re(ell1_1 - ell1_6) = 2 Re(Log(1 + r) - Log(1 - r)) + Re(Log(1 + r y1) - Log(1 - r y1)) = 4 Re artanh(r) + Re(...)  (same level and phase);
   4 Re artanh r >= 4 ep cos(pi/20) - (4/3) ep^3/(1 - ep^2)  (artanh r = sum r^(2k+1)/(2k+1), arg r = pi/20);
   |Log(1 +- r y1)| <= cb/(1 - cb), cb = ep (ep^2 + ep^4 + ep^6) >= |r y1|.
   Hence Re(ell1_1 - ell1_6) - E_1 - E_6 >= ep [4 cos(pi/20) - (4/3) ep^2/(1 - ep^2) - 2 (ep^2 + ep^4 + ep^6)/(1 - cb) - (E_1 + E_6)(ep)/ep],
   and every subtracted term is non-decreasing in ep (E_b has non-negative coefficients and exponents >= 5), so the bracket is >= its value at ep0. *)
kap = 98768/100000;
(* k < cos(pi/20) for k > 0  <=>  2k^2 - 1 < cos(pi/10) (cos^2(pi/20) = (1 + cos(pi/10))/2, c8n-a A6)  <=  [u := 2k^2 - 1 <= 0] or
   [8 u^2 - 5 < sqrt 5] (cos^2(pi/10) = (5 + sqrt5)/8, cos(pi/10) > 0)  <=  [v := 8 u^2 - 5 <= 0] or [v^2 < 5] *)
certCos20[k_] := k > 0 && Module[{u = 2 k^2 - 1, v}, v = 8 u^2 - 5; u <= 0 || v <= 0 || v^2 < 5];
chk["B3: cos(pi/20) > 98768/100000 (exact: u = 2 k^2 - 1 > 0, v = 8 u^2 - 5 > 0, v^2 < 5, from cos^2(pi/20) = (1 + cos(pi/10))/2, cos^2(pi/10) = (5 + sqrt 5)/8)",
  certCos20[kap] && 2 kap^2 - 1 > 0 && 8 (2 kap^2 - 1)^2 - 5 > 0];
ctrl["B3: the false bound cos(pi/20) > 98770/100000 (cos(pi/20) = 0.987688...) is rejected by the same certificate", ! certCos20[98770/100000]];
sepC = 4 kap - (4/3) ep0^2/(1 - ep0^2) - 2 (ep0^2 + ep0^4 + ep0^6)/(1 - cb0) - epAt[results["C+"]["Epoly"], ep0]/ep0 - epAt[results["C-"]["Epoly"], ep0]/ep0;
cSep = Floor[sepC 100]/100;
Print["  (Re(ell1_1 - ell1_6) - E_1 - E_6)/ep >= ", N[sepC, 8], " >= c = ", cSep, "  for all t >= t0"];
chk["B3: the C pair is separated: Re(ell1_1 - ell1_6) - E_1 - E_6 >= c ep with c = " <> ToString[cSep, InputForm] <> " > 0, for all t >= t0 (real parts: all lifts by 2 pi i at once)",
  sepC >= cSep && cSep > 0 && cb0 < 1 && AllTrue[{results["C+"]["Epoly"], results["C-"]["Epoly"]}, epMin[#] >= 1 && epCheck[#] &]];
chk["B3: E_b(t) <= E_b(t0) < pi for t >= t0 (non-negative coefficients, positive exponents)", results["C-"]["Et0"] < 3 && results["C+"]["Et0"] < 3];
(* for Step 5 (separation from the other levels): |Re ell1_b(t) - 199 t| <= 2 s/(1 - s) + cb/(1 - cb) for C-+, since Re 2 Log(1 -+ r) = 2 log|1 -+ r|
   lies in [2 log(1 - s), 2 log(1 + s)] and -log(1 - s) = sum s^k/k <= s/(1 - s); |Re Log(1 + c)| <= |c|/(1 - |c|) <= cb/(1 - cb); increasing in s. *)
offC = 2 ep0/(1 - ep0) + cb0/(1 - cb0);
Print["  |Re ell1_b(t) - 199 t| <= offC = ", N[offC, 8], "  (C-+, all t >= t0);  with E_b: |Re log u_b - 199 t| <= ", N[offC + Max[results["C-"]["Et0"], results["C+"]["Et0"]], 8]];
chk["B3: |Re ell1_b(t) - 199 t| <= offC = 2 s0/(1 - s0) + cb0/(1 - cb0) < 1/5 for C- and C+ and all t >= t0 (exact rational; a helper for the level separation of Step 5)", offC < 1/5];

(* ================================================================================================================ *)
section["B4  the enclosure data"];
sSym = Global`s; tSym = Global`t;
Print["  label  corner  E_b(t0)       K (E_b <= K s^5)   E_b(6) [numerical print]   E_b(10) [numerical print]"];
Do[Module[{rs = results[cn]},
   Print["  ", StringPadRight[rs["label"], 5], "  ", StringPadRight[cn, 6], "  ", sci[rs["Et0"]], "     ", sci[rs["Kb"]], "          ", sci[epAt[rs["Epoly"], Exp[-3]]], "     ", sci[epAt[rs["Epoly"], Exp[-5]]]]], {cn, {"C-", "C+"}}];
scriptShas = <|"c8n-lib.wl" -> sha[myDir <> "c8n-lib.wl"], "c8n-a.wls" -> sha[myDir <> "c8n-a.wls"], "c8n-b.wls" -> sha[myDir <> "c8n-b.wls"]|>;
inputShas = Join[Association[Table["P/work/route2e8/s0/lr/data/e8-levi-" <> ToString[i] <> ".m" -> sha[lrData <> "/e8-levi-" <> ToString[i] <> ".m"], {i, 8}]],
   <|"P/scripts/data/e8/e8-group-data.m" -> sha[projDir <> "/scripts/data/e8/e8-group-data.m"], "P/work/route2e8/lr8/a1/e8-corners.m" -> sha[lr8a1 <> "/e8-corners.m"]|>];
Print["  scripts sha256: ", scriptShas];
Print["  inputs sha256: ", inputShas];
chk["B4: the corner table read is e8-corners.m 05571af1... (the frozen table of LR8/a1)", StringStartsQ[inputShas["P/work/route2e8/lr8/a1/e8-corners.m"], "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"]];
If[writeOut && ! pilot && nFail == 0 && nCtrlSeen == nCtrl,
  Do[Module[{rs = results[cn], sg = cornerData[cn]["sg"], cExpr, ell1, note},
     cExpr = cornC[cn]["c"];                                                 (* in Global`r, Qv *)
     ell1 = Function[Evaluate[tSym], Evaluate[199 tSym - 113 I Pi/12 + 2 Log[1 - sg Exp[I Pi/20 - tSym/2]] +
         Log[1 - sg Exp[I Pi/20 - tSym/2] (Exp[I Pi/15 - tSym] + Exp[I Pi/12 - 2 tSym] + Exp[I Pi/20 - 3 tSym])]]];
     note = "agent c1-node of lr8c1 (stage C1, E8; c8n-b.wls " <> ToString[t0, InputForm] <> " " <> ToString[slack, InputForm] <> " out): certified enclosure of the node corner " <> cn <>
       " (label " <> rs["label"] <> ") of E8 for all t >= t0.  s = e^{-t/2} <= s0 (s0 rational, certified >= e^{-t0/2}).  For every t >= t0 the node wall map " <>
       "(unknowns v = (a1,a2,b4,b3,b2,b1,g) - sigma, w2, w4, w8, om; w3 = r om; the quintic recursion for w4) has a fixed point in the polydisc |v_j| <= K s^n, |w2-1|, |w4-1|, |w8-1| <= K s^n, " <>
       "|om - sg| <= K s^n (\"polydisc\", sg = " <> ToString[sg] <> "), which lies on the wall of alpha_3; its value u_b = kappa_C lambda_C is a root of D(.; t) with " <>
       "|Log rho_b| <= E_b(t) = Epoly(s), rho_b = u_b/(kappa_C lambda* (1 + c)), kappa_C = e^{<omega_3, X(t)>} = e^{199 t - 113 i pi/12}.  So u_b lies in " <>
       "exp(ell1_b(t) + closed disc(0, E_b(t))).  ell1_b(t) = 199 t - 113 i pi/12 + 2 Log(1 -+ r) + Log(1 + c), r = e^{i pi/20} s, Q_k = e^{pi i marks_k/60} s^(2 d_k) " <>
       "(Q2 = e^{i pi/15} s^2, Q4 = e^{i pi/12} s^4, Q8 = e^{i pi/20} s^6), principal Log (|r| < 1, |c| < 1).  Epoly has exponents >= 5 = 2 g_b; E_b(t) <= E_b(t0).  " <>
       "The C pair separation: Re(ell1_1 - ell1_6) - E_1 - E_6 >= separationC s for t >= t0.  INPUTS ASSUMED (not proved here): the Levi identity S_3 = w3 + R_3 " <>
       "(full expansion = the Stanage task of c1-pre; S_i for i != 3 proved by LR8/a1), Lemma 0 (LR8/a1 F0) and D(Lambda; t) = Disc(u(X(t)) - Lambda e_3) = Delta(X') (c1-pre, the E8 lem:E6Isamedisc).  " <>
       "Uniqueness of the root in the disc, simplicity and continuity in t (Steps 5, 6) are NOT part of this file: they need all nine corners.";
     Global`pkgPut[<|"corner" -> cn, "label" -> rs["label"], "t0" -> t0, "s0" -> ep0,
        "s0certificate" -> "Sum_{k=0..60} (t0/2)^k/k! > 1/s0 (exact), hence e^{-t0/2} < s0",
        "Epoly" -> epPoly[rs["Epoly"], sSym], "EpolyAssoc" -> rs["Epoly"], "Et0" -> rs["Et0"], "Kb" -> rs["Kb"], "Et0up" -> roundUpSig[rs["Et0"], 6], "Kbup" -> roundUpSig[rs["Kb"], 6],
        "EpolyNote" -> "compact form: dominates on (0, s0] the exact majorant epsBar(s)/(1 - epsBar(s0)) (" <> ToString[rs["exactStats"][[1]]] <>
          " terms, exponents " <> ToString[rs["exactStats"][[2]]] <> ".." <> ToString[rs["exactStats"][[3]]] <> "; exact value at s0 " <> sci[rs["exactStats"][[5]]] <>
          "): coefficients of s^5..s^14 rounded up, tail above s^14 bounded at s0 into the s^15 coefficient; dominance checked exactly in c8n-b.wls",
        "gb" -> 5/2, "cb" -> cExpr, "lamstar" -> cornC[cn]["lambdaStar"],
        "logLamStarCan" -> cornC[cn]["logLambdaStarCanonical"], "level" -> 199, "phaseOverPi" -> -113/12, "ell1" -> ell1,
        "QalongPath" -> Table[Qv[k] -> Exp[Pi I marks8[[k]]/60] Exp[-dd8[[k]] tSym], {k, 8}], "rAlongPath" -> (Global`r -> Exp[I Pi/20] Exp[-tSym/2]),
        "polydisc" -> <|"sg" -> sg, "v_a1" -> radV[[1]], "v_a2" -> radV[[2]], "v_b4" -> radV[[3]], "v_b3" -> radV[[4]], "v_b2" -> radV[[5]], "v_b1" -> radV[[6]], "v_g" -> radV[[7]],
          "w2-1" -> radE, "w4-1" -> radF, "w8-1" -> radG, "om-sg" -> radW, "format" -> "{K, n}: |unknown| <= K s^n for all s in (0, s0]"|>,
        "separationC" -> cSep, "separationNote" -> "Re(ell1_1 - ell1_6) - E_1 - E_6 >= separationC s for all t >= t0 (label 1 = C+, label 6 = C-); real parts, so all lifts by 2 pi i at once",
        "ReOffsetBound" -> offC, "ReOffsetBoundUp" -> roundUpSig[offC, 6],
        "ReOffsetNote" -> "|Re ell1_b(t) - 199 t| <= 2 s/(1-s) + cb/(1-cb) <= ReOffsetBound for all t >= t0, cb = s (s^2 + s^4 + s^6)",
        "slack" -> slack, "nCap" -> nCap,
        "status" -> "CERTIFIED-LOCAL",
        "dependsOn" -> {"Levi identity S_3 = w3 + R_3 by full expansion: Stanage task of c1-pre (lr8c1/c1-pre/stanage); S_i (i != 3) proved by LR8/a1 a1-levi",
          "Lemma 0 / the orbit-sum character family (LR8/a1 F0) and D(Lambda; t) = Disc(u(X(t)) - Lambda e_3), Disc(u(X')) = Delta(X'): the E8 lem:E6Isamedisc (c1-pre)"},
        "scripts" -> scriptShas, "inputs" -> inputShas, "note" -> note|>,
      myDir <> "../data/" <> cornerData[cn]["file"]];
     Print["  written data/", cornerData[cn]["file"]]], {cn, {"C-", "C+"}}],
  Print["  data files NOT written (third argument \"out\" absent, a pilot order, or a check failed)"]];

summaryExit[];
