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
(* c1qi-a.wls -- agent c1-quint (E8 stage C1, workflow lr8c1): the EXACT algebra behind the enclosures of the two quintic-arm corners
   E4&E5 (label 5, model A1, collision f4 = f5) and E5&E6 (label 4, model A2, collision f3 = f4).  Symbolic identities only; no inequalities.
   A0  the input data: R_i polynomial in (base, Uu = 1/w3, Q) with integer coefficients, every monomial with Q3 (exponent = grade >= 1);
       grade-0 parts s_i; sigma_i a polynomial in Q (omega_i - omega >= 0), one constant term, distinct exponents (coefficients 1);
       the Levi identity S_i(Q, w) = s_i + R_i re-evaluated EXACTLY MODULO A PRIME at a random point (a data-integrity check of the input
       files; the identity itself is LR8/a1 (EXACT for i != 3; S_3 is the Stanage task of c1-pre)).
   A1  the frame on the quintic arm: with w7 = f1, w6 = f1 f2/Q7, w5 = f1 f2 f3/(Q7^2 Q6), w4 = f1 f2 f3 f4/(Q7^3 Q6^2 Q5) and
       f1 f2 f3 f4 f5 = Q7^4 Q6^3 Q5^2 Q4 w3: e^{<alpha_4,X'>} = f4/f5, e^{<alpha_5,X'>} = f3/f4, e^{<alpha_6,X'>} = f2/f3, e^{<alpha_7,X'>} = f1/f2;
       the normalised quintic P(v); al3 = k6 al2^2, al4 = k5 k6^2 al2^3.
   A2  E4&E5: the wall map (unknowns base, x2, x3, y1; nu = 4 B3/(B4^2 x3 y1^2), Uu = Q4 nu) and the factorisation
       P(v) - (v^3 - T1 v^2 + T2 v - T3)(v - p1/2)^2 = al2 (Fx2 - x2) v^3 - k6 al2^2 (Fx3 - x3) v^2 + k5 k6^2 al2^3 x3 (Fy1 - y1) v.
   A3  E5&E6: the wall map (unknowns base, p, q, ap; nu = B2^2/(B3^3 p q^3 b_+(ap)), Uu = Q4 Q5^2 nu) and the factorisation
       P(v) - (v^2 - D1 v + D2)(v^3 - t1 v^2 + t2 v - t3) = al2 (Fp - p) v^3 - k6 al2^2 p (Fq - q) v^2 + k6^2 al2^3 p q^2 (Fap - ap) v;
       the cubic at v = t1 y; the A2 double root of y^3 - y^2 + a y - b_+(a).
   A4  b_+-(a), h(a) = 4 b_-(a)/a^2, its coefficients and tail bounds; the principal square root bound; the Log bound.
   A5  the value identities den_b (rho_b - 1) = num_b, rho_b = u_b/(kappa_p lambda*_p (1 + c_p)).
   A6  the corner data of the two corners against LR8/a1/e8-corners.m and the brief's table.
   A7  the constants: Machin's identity for pi; the alternating-series enclosures.
   Controls in each section. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1qi-lib.wl"];
Print["c1qi-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A0  the input data (P/work/route2e8/s0/lr/data/e8-levi-*.m, the orbits)"];
chk["A0: R_i (W3 -> 1/Uu) is a polynomial in (a1, a2, b4, b3, b2, b1, g, Uu, Q1..Q8) with integer coefficients, i = 1..8",
  AllTrue[Range[8], PolynomialQ[Rpoly[[#]], allV] && AllTrue[rRules[[#]][[All, 2]], IntegerQ] &]];
chk["A0: numbers of monomials of R_1..R_8 are 61, 1312, 12133, 3854, 944, 158, 15, 311 (= LR8/a1's Levi-form counts minus the grade-0 term; R_3: 12133 as LR8/a1 REPORT 6)",
  (Length /@ rRules) == {61, 1312, 12133, 3854, 944, 158, 15, 311}];
chk["A0: every monomial of every R_i contains Q3 to a positive power (and the base symbols, Uu with non-negative exponents: R_i is a polynomial)",
  AllTrue[rRules, AllTrue[#, #[[1, 11]] >= 1 && AllTrue[#[[1]], NonNegative] &] &]];
chk["A0: the grade-0 parts are s = (a1, a2, w3, b4, b3, b2, b1, g)", Table[leviS0[i], {i, 8}] === sOfI];
chk["A0: orbit sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 (total 881760); omega_i - omega >= 0 in root coordinates on every orbit (so sigma_i is a polynomial in Q)",
  (Length[orbitOf[#]] & /@ Range[8]) == orbitSizes && AllTrue[Range[8], Min[mOf[#]] >= 0 &]];
chk["A0: in each orbit the exponent vectors omega_i - omega are pairwise distinct and exactly one is 0, so sigma_i - 1 has coefficients 1 and its s-poly on |Q_k| = s^(2 d_k) is the histogram of the orders 2 (omega_i - omega).d",
  AllTrue[Range[8], Length[Union[mOf[#]]] == orbitSizes[[#]] && Count[hOf[#], 0] == 1 && Count[Total /@ mOf[#], 0] == 1 &]];
chk["A0: d = (2,1,1,2,1,1,1,3) > 0 componentwise (so the order 2 (omega_i - omega).d vanishes only at omega = omega_i)", AllTrue[dd, # > 0 &]];
(* the Levi identity modulo a prime at a random point *)
pr = 2147483629;   (* a prime below 2^31 *)
chk["A0: pr = 2147483629 is prime", PrimeQ[pr]];
SeedRandom[15102026];
levModCheck[pert_] := Module[{Qr, wr, inv, ev, fv, gv, base, Sorb, sv, Slev, Rv},
   Qr = RandomInteger[{2, pr - 1}, 8]; wr = RandomInteger[{2, pr - 1}, 8];
   inv[x_] := PowerMod[x, -1, pr];
   ev = {wr[[1]], Mod[Qr[[1]] wr[[2]] inv[wr[[1]]], pr], Mod[Qr[[1]] Qr[[2]] wr[[3]] inv[wr[[2]]], pr]};
   fv = {wr[[7]], Mod[Qr[[7]] wr[[6]] inv[wr[[7]]], pr], Mod[Qr[[7]] Qr[[6]] wr[[5]] inv[wr[[6]]], pr], Mod[Qr[[7]] Qr[[6]] Qr[[5]] wr[[4]] inv[wr[[5]]], pr],
     Mod[Qr[[7]] Qr[[6]] Qr[[5]] Qr[[4]] wr[[3]] inv[wr[[4]]], pr]};
   gv = {wr[[8]], Mod[Qr[[8]] wr[[3]] inv[wr[[8]]], pr]};
   (* base = (a1, a2, b4, b3, b2, b1, g): a1 = e_1(e), a2 = e_2(e)/Q1, b1 = e_1(f), b2 = e_2(f)/Q7, b3 = e_3(f)/(Q7^2 Q6), b4 = e_4(f)/(Q7^3 Q6^2 Q5), g = g1 + g2 *)
   base = Mod[{Total[ev], SymmetricPolynomial[2, ev] inv[Qr[[1]]], SymmetricPolynomial[4, fv] inv[Mod[Qr[[7]]^3 Qr[[6]]^2 Qr[[5]], pr]],
      SymmetricPolynomial[3, fv] inv[Mod[Qr[[7]]^2 Qr[[6]], pr]], SymmetricPolynomial[2, fv] inv[Qr[[7]]], Total[fv], Total[gv]}, pr];
   Sorb = Table[Module[{m = mOf[i], lam = orbitOf[i] . Cart, col},
      col = ConstantArray[1, Length[m]];
      Do[col = Mod[col PowerMod[Qr[[k]], m[[All, k]], pr], pr]; col = Mod[col PowerMod[wr[[k]], lam[[All, k]], pr], pr], {k, 8}];
      Mod[Total[col], pr]], {i, 8}];
   sv = {base[[1]], base[[2]], wr[[3]], base[[3]], base[[4]], base[[5]], base[[6]], base[[7]]};
   Rv = Table[Module[{cr = rRules[[i]], vals = Join[base, {inv[wr[[3]]]}, Qr], col},
      If[i == 3 && pert, cr = Append[cr, {UnitVector[16, 11] + UnitVector[16, 8], 1}]];   (* control: + Q3 Uu in R_3 *)
      col = Mod[cr[[All, 2]], pr];
      Do[col = Mod[col PowerMod[vals[[k]], cr[[All, 1, k]], pr], pr], {k, 16}];
      Mod[Total[col], pr]], {i, 8}];
   Slev = Mod[sv + Rv, pr];
   Mod[Sorb - Slev, pr]];
tLev = AbsoluteTime[];
dLev = levModCheck[False];
Print["  S_i(Q, w) - (s_i + R_i) mod pr at a random point: ", dLev, "   (", Round[AbsoluteTime[] - tLev, 0.1], " s)"];
chk["A0: S_i(Q, w) (orbit sums of all 881760 weights) = s_i + R_i(base, 1/w3, Q) MODULO pr at a random point of F_pr (arm variables e, f, g of lr's conventions), i = 1..8 [data-integrity check, not a proof; the identity is LR8/a1 (i != 3) and c1-pre's Stanage task (i = 3)]",
  dLev === ConstantArray[0, 8]];
SeedRandom[15102026];
ctrl["A0: the same check with R_3 perturbed by Q3 Uu fails (for i = 3 only)", Module[{d = levModCheck[True]}, d[[3]] =!= 0 && Delete[d, 3] === ConstantArray[0, 7]]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A1  the frame on the quintic arm {4,5,6,7}"];
Module[{f1, f2, f3, f4, f5, W, w, mon},
  f5 = Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W/(f1 f2 f3 f4);
  w = {e1, e1 e2/Qv[1], W, f1 f2 f3 f4/(Qv[7]^3 Qv[6]^2 Qv[5]), f1 f2 f3/(Qv[7]^2 Qv[6]), f1 f2/Qv[7], f1, g1};
  (* e^{<alpha_j, X'>} = e^{<alpha_j, X>} e^{<alpha_j, X' - X>} = (1/Q_j) prod_k w_k^Cart[j,k]   (alpha_j = sum_k Cart[j,k] omega_k) *)
  mon = Table[(1/Qv[j]) Times @@ (w^Cart[[j]]), {j, 8}];
  chk["A1: Cart . fw = 1 (alpha_j = sum_k Cart[j,k] omega_k) and the torus point with prescribed w_j = e^{<omega_j, X' - X>} exists (x' - x = Cart . log w)",
   Cart . fw == IdentityMatrix[8] && fw . Cart == IdentityMatrix[8]];
  chk["A1: the Dynkin diagram: chain 1-2-3-4-5-6-7 and node 8 on 3 (Cart off-diagonal -1 exactly at these edges)",
   Sort[Sort /@ Position[Cart, -1]] == Sort[Sort /@ Join[{{1, 2}, {2, 1}, {2, 3}, {3, 2}, {3, 4}, {4, 3}, {4, 5}, {5, 4}, {5, 6}, {6, 5}, {6, 7}, {7, 6}, {3, 8}, {8, 3}}]] && Diagonal[Cart] == ConstantArray[2, 8]];
  chk["A1: with w4 = f1f2f3f4/(Q7^3 Q6^2 Q5), w5 = f1f2f3/(Q7^2 Q6), w6 = f1f2/Q7, w7 = f1, f5 = Q7^4 Q6^3 Q5^2 Q4 w3/(f1f2f3f4): e^{<a4,X'>} = f4/f5, e^{<a5,X'>} = f3/f4, e^{<a6,X'>} = f2/f3, e^{<a7,X'>} = f1/f2",
   zeroQ[mon[[4]] - f4/f5] && zeroQ[mon[[5]] - f3/f4] && zeroQ[mon[[6]] - f2/f3] && zeroQ[mon[[7]] - f1/f2]];
  chk["A1: the arm variables of these w's are the f's: w7 = f1, Q7 w6/w7 = f2, Q7 Q6 w5/w6 = f3, Q7 Q6 Q5 w4/w5 = f4, Q7 Q6 Q5 Q4 w3/w4 = f5 (lr's conventions)",
   zeroQ[w[[7]] - f1] && zeroQ[Qv[7] w[[6]]/w[[7]] - f2] && zeroQ[Qv[7] Qv[6] w[[5]]/w[[6]] - f3] && zeroQ[Qv[7] Qv[6] Qv[5] w[[4]]/w[[5]] - f4] && zeroQ[Qv[7] Qv[6] Qv[5] Qv[4] W/w[[4]] - f5]];
  ctrl["A1: the alpha_4 monomial without the factor 1/Q4 is not f4/f5", ! zeroQ[Times @@ (w^Cart[[4]]) - f4/f5]]];
(* the quintic: mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3 at mu = b1 v *)
Pq[v_] := v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf;
chk["A1: the roots f1..f5 have e_1 = b1, e_2 = Q7 b2, e_3 = Q7^2 Q6 b3, e_4 = Q7^3 Q6^2 Q5 b4 (lr's definitions of b_k) and e_5 = Q7^4 Q6^3 Q5^2 Q4 w3 (the product of the five f's of A1)",
  zeroQ[Times @@ {f1, Qv[7] W6/f1, Qv[7] Qv[6] W5/W6, Qv[7] Qv[6] Qv[5] W4/W5, Qv[7] Qv[6] Qv[5] Qv[4] W/W4} - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W]];
chk["A1: at mu = b1 v the quintic is b1^5 P(v), P = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf, al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3, al4 = Q7^3 Q6^2 Q5 b4/b1^4, bf = Q4 Q5^2 Q6^3 Q7^4 w3/b1^5",
  zeroQ[((b1 v)^5 - b1 (b1 v)^4 + Qv[7] b2 (b1 v)^3 - Qv[7]^2 Qv[6] b3 (b1 v)^2 + Qv[7]^3 Qv[6]^2 Qv[5] b4 (b1 v) - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W) -
     b1^5 (Pq[v] /. {al2 -> Qv[7] b2/b1^2, al3 -> Qv[7]^2 Qv[6] b3/b1^3, al4 -> Qv[7]^3 Qv[6]^2 Qv[5] b4/b1^4, bf -> Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] W/b1^5})]];
alRules = {al2 -> Qv[7] B2/B1^2, k6 -> Qv[6] B3 B1/B2^2, k5 -> Qv[5] B4 B2/B3^2};
chk["A1: with al2 = Q7 B2/B1^2, k6 := Q6 B3 B1/B2^2, k5 := Q5 B4 B2/B3^2: al3 = k6 al2^2 and al4 = k5 k6^2 al2^3",
  zeroQ[Qv[7]^2 Qv[6] B3/B1^3 - ((k6 al2^2) /. alRules)] && zeroQ[Qv[7]^3 Qv[6]^2 Qv[5] B4/B1^4 - ((k5 k6^2 al2^3) /. alRules)]];
ctrl["A1: al4 = k5 k6 al2^3 (a wrong power of k6) fails", ! zeroQ[Qv[7]^3 Qv[6]^2 Qv[5] B4/B1^4 - ((k5 k6 al2^3) /. alRules)]];
PqS[v_] := Pq[v] /. {al3 -> k6 al2^2, al4 -> k5 k6^2 al2^3};

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A2  E4&E5: the wall map and the factorisation"];
(* unknowns: base, x2, x3, y1; T1 = 1 - p1, T2 = al2 x2, T3 = al3 x3 = k6 al2^2 x3, p1 = al2 k5 k6 y1, p2 = p1^2/4;
   Fx2 = 1 - T1 k5 k6 y1 - al2 k5^2 k6^2 y1^2/4, Fx3 = 1 - x2 k5 y1 - T1 k5^2 k6 y1^2/4, Fy1 = (1 - x2 k5 y1^2/4)/x3 (LR8/a1 a1-corner-lib.wl);
   nu = 4 B3/(B4^2 x3 y1^2), Uu = 1/w3 = Q4 nu (M_p = Q4) *)
Module[{p1, T1, T2, T3, Fx2, Fx3, Fy1, nuE, WE, bfQ, bfE, Cc, res},
  p1 = al2 k5 k6 y1; T1 = 1 - p1; T2 = al2 x2; T3 = k6 al2^2 x3;
  Fx2 = 1 - T1 k5 k6 y1 - al2 k5^2 k6^2 y1^2/4; Fx3 = 1 - x2 k5 y1 - T1 k5^2 k6 y1^2/4; Fy1 = (1 - x2 k5 y1^2/4)/x3;
  nuE = 4 B3/(B4^2 x3 y1^2); WE = 1/(Qv[4] nuE);
  bfQ = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 WE/B1^5;
  bfE = al2^4 k5^2 k6^3 x3 y1^2/4;
  chk["A2: bf = Q4 Q5^2 Q6^3 Q7^4 w3/B1^5 with 1/w3 = Q4 nu, nu = 4 B3/(B4^2 x3 y1^2), equals al2^4 k5^2 k6^3 x3 y1^2/4 = T3 p2 (al2, k5, k6 in terms of B, Q)",
   zeroQ[bfQ - (bfE /. alRules)] && zeroQ[bfE - T3 p1^2/4]];
  ctrl["A2: the same with nu = 4 B3/(B4 x3 y1^2) (a wrong power of B4) fails",
   ! zeroQ[Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 (B4 x3 y1^2/(4 B3 Qv[4]))/B1^5 - (bfE /. alRules)]];
  Cc = v^3 - T1 v^2 + T2 v - T3;
  res = al2 (Fx2 - x2) v^3 - k6 al2^2 (Fx3 - x3) v^2 + k5 k6^2 al2^3 x3 (Fy1 - y1) v;
  chk["A2: P(v) - (v^3 - T1 v^2 + T2 v - T3)(v - p1/2)^2 = al2 (Fx2 - x2) v^3 - k6 al2^2 (Fx3 - x3) v^2 + k5 k6^2 al2^3 x3 (Fy1 - y1) v identically (bf = T3 p1^2/4); so at a fixed point (x2, x3, y1) = (Fx2, Fx3, Fy1) P = C(v) (v - p1/2)^2: a double root p1/2",
   zeroQ[(PqS[v] /. bf -> bfE) - Cc (v - p1/2)^2 - res]];
  ctrl["A2: with 1/4 replaced by 1/2 in Fy1 the factorisation identity fails",
   ! zeroQ[(PqS[v] /. bf -> bfE) - Cc (v - p1/2)^2 - (al2 (Fx2 - x2) v^3 - k6 al2^2 (Fx3 - x3) v^2 + k5 k6^2 al2^3 x3 ((1 - x2 k5 y1^2/2)/x3 - y1) v)]];
  chk["A2: (orientation) the formal fixed point to first order in k5: x3 = 1 - k5 + .., y1 = 1 + (3/4) k5 + .., so nu = 4 B3/B4^2 (1 - k5/2 + ..)",
   Normal[Series[(1 - k5)^-1 (1 - k5/4), {k5, 0, 1}]] === 1 + (3/4) k5]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A3  E5&E6: the wall map, the factorisation and the A2 double root"];
(* unknowns: base, p, q, ap; t1 = al2 k6 q, D1 = 1 - t1, D2 = al2 p, t2 = t1^2 ap, t3 = t1^3 bep, bep = b_+(ap);
   Fp = 1 - D1 k6 q - al2 k6^2 q^2 ap, Fq = (1 - D1 k6 q^2 ap - al2 k6^2 q^3 bep)/p, Fap = k5/(p q^2) - D1 k6 q bep/p (LR8/a1 a1-corner-lib.wl);
   nu = B2^2/(B3^3 p q^3 bep), Uu = 1/w3 = Q4 Q5^2 nu (M_p = Q4 Q5^2) *)
Module[{t1, D1, D2, t2, t3, Fp, Fq, Fap, nuE, WE, bfQ, bfE, quad, cub, res, sq},
  t1 = al2 k6 q; D1 = 1 - t1; D2 = al2 p; t2 = t1^2 ap; t3 = t1^3 bep;
  Fp = 1 - D1 k6 q - al2 k6^2 q^2 ap; Fq = (1 - D1 k6 q^2 ap - al2 k6^2 q^3 bep)/p; Fap = k5/(p q^2) - D1 k6 q bep/p;
  nuE = B2^2/(B3^3 p q^3 bep); WE = 1/(Qv[4] Qv[5]^2 nuE);
  bfQ = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 WE/B1^5;
  bfE = al2^4 k6^3 p q^3 bep;
  chk["A3: bf = Q4 Q5^2 Q6^3 Q7^4 w3/B1^5 with 1/w3 = Q4 Q5^2 nu, nu = B2^2/(B3^3 p q^3 bep), equals al2^4 k6^3 p q^3 bep = D2 t3",
   zeroQ[bfQ - (bfE /. alRules)] && zeroQ[bfE - D2 t3]];
  ctrl["A3: the same with M_p = Q4 Q5 (a wrong power of Q5) fails", ! zeroQ[Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 (1/(Qv[4] Qv[5] nuE))/B1^5 - (bfE /. alRules)]];
  quad = v^2 - D1 v + D2; cub = v^3 - t1 v^2 + t2 v - t3;
  res = al2 (Fp - p) v^3 - k6 al2^2 p (Fq - q) v^2 + k6^2 al2^3 p q^2 (Fap - ap) v;
  chk["A3: P(v) - (v^2 - D1 v + D2)(v^3 - t1 v^2 + t2 v - t3) = al2 (Fp - p) v^3 - k6 al2^2 p (Fq - q) v^2 + k6^2 al2^3 p q^2 (Fap - ap) v identically (bf = D2 t3); so at a fixed point P = quad * cub",
   zeroQ[(PqS[v] /. bf -> bfE) - quad cub - res]];
  ctrl["A3: with D1 = 1 + t1 (wrong sign) the factorisation identity fails", ! zeroQ[(PqS[v] /. bf -> bfE) - (v^2 - (1 + t1) v + D2) cub - res]];
  chk["A3: at v = t1 y: v^3 - t1 v^2 + t2 v - t3 = t1^3 (y^3 - y^2 + ap y - bep)", zeroQ[(cub /. v -> t1 y) - t1^3 (y^3 - y^2 + ap y - bep)]];
  (* the double root: y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3), a = (1 - s^2)/3, b_+ = (1 - 3 s^2 - 2 s^3)/27 *)
  chk["A3: with s^2 = 1 - 3a and b_+(a) = (9a - 2 - 2 s^3)/27 = (1 - 3 s^2 - 2 s^3)/27: y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3) (identity in s)",
   zeroQ[(y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 - 2 sq^3)/27) - (y - (1 + sq)/3)^2 (y - (1 - 2 sq)/3)] && zeroQ[(9 ((1 - sq^2)/3) - 2 - 2 sq^3)/27 - (1 - 3 sq^2 - 2 sq^3)/27]];
  ctrl["A3: with b_- = (1 - 3 s^2 + 2 s^3)/27 (the other branch) the double root is (1 - s)/3, not (1 + s)/3",
   ! zeroQ[(y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 + 2 sq^3)/27) - (y - (1 + sq)/3)^2 (y - (1 - 2 sq)/3)] &&
    zeroQ[(y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 + 2 sq^3)/27) - (y - (1 - sq)/3)^2 (y - (1 + 2 sq)/3)]];
  chk["A3: (orientation) the formal fixed point to first order: p = 1 - k6 + .., q = 1 + k6 + .., ap = k5 + (4/27) k6 + ..; Fap at p = q = 1, ap = 0, bep = -4/27, D1 = 1 is k5 + (4/27) k6",
   Expand[(Fap /. {p -> 1, q -> 1, bep -> -4/27, al2 -> 0})] === k5 + 4 k6/27]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A4  b_+-(a), h(a) = 4 b_-(a)/a^2 and its tail bounds; the square root and Log bounds"];
(* hCoef[k] = (8/27) |binom(3/2,k)| 3^k is defined in c1qi-lib.wl *)
Module[{disc, bm, bp, hser},
  disc = Discriminant[y^3 - y^2 + aa y - bb, y];
  chk["A4: disc_y(y^3 - y^2 + a y - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3)", Expand[disc + (27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3)] === 0];
  bm = (9 aa - 2 + 2 (1 - 3 aa)^(3/2))/27; bp = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27;
  chk["A4: b_-+ = (9a - 2 +- 2 (1 - 3a)^(3/2))/27 are the two roots in b", Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bm] === 0 && Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bp] === 0];
  chk["A4: b_+ = -4/27 + (2/3) a - b_-", Simplify[bp - (-4/27 + 2 aa/3 - bm)] === 0];
  hser = Series[4 bm/aa^2, {aa, 0, 30}];
  chk["A4: h(a) = 4 b_-(a)/a^2 = sum_{k>=2} hCoef[k] a^(k-2), hCoef[k] = (8/27)|binom(3/2,k)| 3^k: Taylor coefficients to order 30 agree", CoefficientList[Normal[hser], aa] == Table[hCoef[k], {k, 2, 32}]];
  chk["A4: hCoef[2..5] = 1, 1/2, 9/16, 27/32", Table[hCoef[k], {k, 2, 5}] == {1, 1/2, 9/16, 27/32}];
  chk["A4: binom(3/2,k) (-1)^k > 0 for 2 <= k <= 60 (two positive factors 3/2, 1/2, then k - 2 negative ones; all k by the same count), so h has positive coefficients",
   AllTrue[Range[2, 60], Binomial[3/2, #] (-1)^# > 0 &]];
  chk["A4: binom(3/2,k+1)/binom(3/2,k) = (3/2 - k)/(k + 1) (symbolic identity in k) of modulus (k - 3/2)/(k + 1) < 1 for k >= 2: so hCoef[k+1] <= 3 hCoef[k], and for m >= 1, |a| < 1/3: |sum_{k>m} hCoef[k] a^(k-2)| <= hCoef[m+1] |a|^(m-1)/(1 - 3|a|)",
   AllTrue[Range[2, 200], Binomial[3/2, # + 1]/Binomial[3/2, #] == (3/2 - #)/(# + 1) && hCoef[# + 1] <= 3 hCoef[#] &]];
Print["  (the identity binom(3/2,k+1) = binom(3/2,k) (3/2 - k)/(k + 1) holds for all k by the definition binom(x,k) = x(x-1)...(x-k+1)/k!; checked exactly for k = 2..200)"];
  chk["A4: numerical sanity of the tail bound with m = 3, 4 at a = 1/100, 1/10, 3/10 (sampled, not a proof)",
   AllTrue[Flatten[Table[{m, x}, {m, 3, 4}, {x, {1/100, 1/10, 3/10}}], 1], Module[{m = #[[1]], x = #[[2]], h},
      h = 4 (9 x - 2 + 2 (1 - 3 x)^(3/2))/(27 x^2); N[Abs[h - Sum[hCoef[k] x^(k - 2), {k, 2, m}]], 40] <= N[hCoef[m + 1] x^(m - 1)/(1 - 3 x), 40]] &]];
  ctrl["A4: the other root b_- does not satisfy b(0) = -4/27 (b_-(0) = 0): the branch matters", (bm /. aa -> 0) =!= -4/27 && (bp /. aa -> 0) === -4/27]];
chk["A4: the principal square root: for |x| < 1 and s = sqrt(1 - x) (principal, Re s > 0), s - 1 = -x/(1 + s) (identity), |1 + s| > 1, so |s - 1| <= |x| and 2 - |x| <= |1 + s| <= 2 + |x|",
  zeroQ[(sq - 1) + (1 - sq^2)/(1 + sq)]];
chk["A4: |Log(1 + z)| <= sum_k |z|^k/k <= |z|/(1 - |z|) for |z| < 1 (termwise 1/k <= 1)", AllTrue[Range[1, 50], 1/# <= 1 &]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A5  the value identities den_b (rho_b - 1) = num_b"];
(* lambda = Lambda/kappa_p = M_p lambda_C, lambda_C = sigma_3 - w3 - R_3, 1/w3 = Uu = M_p nu  =>  lambda = M_p (sigma_3 - R_3) - 1/nu *)
Module[{lamC, lam, rho, nuE, num, den, c45 = -2 Qv[4] - Qv[5]/2},
  nuE = 4 B3/(B4^2 x3 y1^2);
  lamC = sig3 - 1/(Qv[4] nuE) - R3s; lam = Qv[4] lamC;
  chk["A5 E4&E5: lambda = Q4 lambda_C = Q4 (sigma_3 - R_3) - 1/nu = Q4 (sigma_3 - R_3) - B4^2 x3 y1^2/(4 B3)", zeroQ[lam - (Qv[4] (sig3 - R3s) - B4^2 x3 y1^2/(4 B3))]];
  rho = lam/((-1/4) (1 + c45));
  num = -4 (Qv[4] B3 (sig3 - R3s) - B4^2 x3 y1^2/4) - B3 (1 + c45); den = B3 (1 + c45);
  chk["A5 E4&E5: (rho - 1) B3 (1 + c) = (1/lambda*)(Q4 B3 (sigma_3 - R_3) - B4^2 x3 y1^2/4) - B3 (1 + c), lambda* = -1/4, c = -2 Q4 - Q5/2", zeroQ[(rho - 1) den - num]];
  ctrl["A5 E4&E5: with the wrong scale M = Q4 Q5 the identity fails", ! zeroQ[((Qv[4] Qv[5] (sig3 - 1/(Qv[4] nuE) - R3s))/((-1/4) (1 + c45)) - 1) den - num]];
  ctrl["A5 E4&E5: with lambda* = +1/4 the identity fails", ! zeroQ[(lam/((1/4) (1 + c45)) - 1) den - num]]];
Module[{lamC, lam, rho, nuE, num, den, c56 = -3 Qv[5]/2 - 2 Qv[6]/3},
  nuE = B2^2/(B3^3 p q^3 bep);
  lamC = sig3 - 1/(Qv[4] Qv[5]^2 nuE) - R3s; lam = Qv[4] Qv[5]^2 lamC;
  chk["A5 E5&E6: lambda = Q4 Q5^2 lambda_C = Q4 Q5^2 (sigma_3 - R_3) - B3^3 p q^3 bep/B2^2", zeroQ[lam - (Qv[4] Qv[5]^2 (sig3 - R3s) - B3^3 p q^3 bep/B2^2)]];
  rho = lam/((4/27) (1 + c56));
  num = (27/4) (Qv[4] Qv[5]^2 B2^2 (sig3 - R3s) - B3^3 p q^3 bep) - B2^2 (1 + c56); den = B2^2 (1 + c56);
  chk["A5 E5&E6: (rho - 1) B2^2 (1 + c) = (27/4)(Q4 Q5^2 B2^2 (sigma_3 - R_3) - B3^3 p q^3 bep) - B2^2 (1 + c), lambda* = 4/27, c = -3 Q5/2 - 2 Q6/3", zeroQ[(rho - 1) den - num]];
  ctrl["A5 E5&E6: with lambda* = -4/27 the identity fails", ! zeroQ[(lam/((-4/27) (1 + c56)) - 1) den - num]]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A6  the corner data against LR8/a1/e8-corners.m (05571af1) and the brief's table"];
crnFile = lr8Dir <> "/a1/e8-corners.m";
Print["  e8-corners.m sha256 ", sha[crnFile]];
chk["A6: the corner table file is the archived one (sha256 05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896)", sha[crnFile] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
crn = Global`pkgGet[crnFile];
Module[{c45 = crn["corners"]["E4&E5"], c56 = crn["corners"]["E5&E6"], om3 = fw[[3]]},
  Print["  E4&E5: ", KeyTake[c45, {"label", "model", "arm", "varpi", "varpiMinusOm3", "kappaOverKappaC", "level", "phaseOverPi", "cornerArm", "lambdaStar", "logLambdaStarCanonical", "c", "g", "remainderLead"}]];
  Print["  E5&E6: ", KeyTake[c56, {"label", "model", "arm", "varpi", "varpiMinusOm3", "kappaOverKappaC", "level", "phaseOverPi", "cornerArm", "lambdaStar", "logLambdaStarCanonical", "c", "g", "remainderLead"}]];
  chk["A6: omega_3 = (10, 20, 30, 24, 18, 12, 6, 15) in root coordinates; marks = (2,4,6,5,4,3,2,3)", om3 == {10, 20, 30, 24, 18, 12, 6, 15} && marks == {2, 4, 6, 5, 4, 3, 2, 3}];
  chk["A6 E4&E5: label 5, model A1, arm {4,5,6,7}, cornerArm f4 = f5, varpi = omega_3 + alpha_4 (M_p = Q4; kappaOverKappaC = 1/Q4), level <varpi, d> = 201, phaseOverPi = -<varpi, marks>/60 = -19/2",
   c45["label"] === "5" && c45["model"] === "A1" && c45["arm"] === {4, 5, 6, 7} && c45["cornerArm"] === "f4 = f5" && c45["varpi"] - om3 == UnitVector[8, 4] && c45["varpiMinusOm3"] == UnitVector[8, 4] &&
    zeroQ[c45["kappaOverKappaC"] - 1/Qv[4]] && c45["varpi"] . dd == 201 && c45["level"] == 201 && -(c45["varpi"] . marks)/60 == -19/2 && c45["phaseOverPi"] == -19/2];
  chk["A6 E4&E5: lambda* = -1/4, log lambda*_can = -log 4 + i pi, c = -2 Q4 - Q5/2, g = 2, leading remainder Q5^2/16 - Q5 Q6/2",
   c45["lambdaStar"] == -1/4 && Simplify[c45["logLambdaStarCanonical"] - (I Pi - Log[4])] === 0 && Expand[c45["c"] - (-2 Qv[4] - Qv[5]/2)] === 0 && c45["g"] == 2 &&
    Expand[c45["remainderLead"] - (Qv[5]^2/16 - Qv[5] Qv[6]/2)] === 0];
  chk["A6 E5&E6: label 4, model A2, arm {4,5,6,7}, cornerArm f3 = f4, varpi = omega_3 + alpha_4 + 2 alpha_5 (M_p = Q4 Q5^2), level 203, phaseOverPi -289/30",
   c56["label"] === "4" && c56["model"] === "A2" && c56["arm"] === {4, 5, 6, 7} && c56["cornerArm"] === "f3 = f4" && c56["varpi"] - om3 == UnitVector[8, 4] + 2 UnitVector[8, 5] &&
    zeroQ[c56["kappaOverKappaC"] - 1/(Qv[4] Qv[5]^2)] && c56["varpi"] . dd == 203 && c56["level"] == 203 && -(c56["varpi"] . marks)/60 == -289/30 && c56["phaseOverPi"] == -289/30];
  chk["A6 E5&E6: lambda* = 4/27, log lambda*_can = log(4/27), c = -3 Q5/2 - 2 Q6/3, g = 2, leading remainder 3 Q5^2/16 + 5 Q5 Q6/6 + Q6^2/27 - 2 Q6 Q7/3",
   c56["lambdaStar"] == 4/27 && Simplify[c56["logLambdaStarCanonical"] - Log[4/27]] === 0 && Expand[c56["c"] - (-3 Qv[5]/2 - 2 Qv[6]/3)] === 0 && c56["g"] == 2 &&
    Expand[c56["remainderLead"] - (3 Qv[5]^2/16 + 5 Qv[5] Qv[6]/6 + Qv[6]^2/27 - 2 Qv[6] Qv[7]/3)] === 0];
  chk["A6: along the path Q_k = e^{pi i marks_k/60} s^(2 d_k): Q4 = e^{pi i/12} s^4, Q5 = e^{pi i/15} s^2, Q6 = e^{pi i/20} s^2, Q7 = e^{pi i/30} s^2; Q3 = e^{pi i/10} s^2 = r^2 with r = e^{pi i/20} s",
   marks[[4 ;; 7]]/60 == {1/12, 1/15, 1/20, 1/30} && 2 dd[[4 ;; 7]] == {4, 2, 2, 2} && marks[[3]]/60 == 1/10 && 2 dd[[3]] == 2];
  chk["A6: the corner names of the brief and the label map of the table agree (cornerOfLabel 5 -> E4&E5, 4 -> E5&E6)",
   crn["cornerOfLabel"]["5"] === "E4&E5" && crn["cornerOfLabel"]["4"] === "E5&E6"];
  ctrl["A6: the E4&E5 level is not that of E2&E1 (200) or p8 (202): the A1 corners of nearby argument are separated by their levels",
   c45["level"] != crn["corners"]["E2&E1"]["level"] && c45["level"] != crn["corners"]["p8"]["level"]]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A7  the constants: pi and cos(pi m/60)"];
chk["A7: Machin's identity (5 + i)^4 (239 - i) = 114244 (1 + i), i.e. 4 arctan(1/5) - arctan(1/239) = pi/4 (arguments; both factors in the right half plane, sum of arguments in (-pi, pi))",
  Expand[(5 + I)^4 (239 - I)] === 114244 (1 + I)];
chk["A7: the arctan and cos series used are alternating with decreasing term moduli (x^-(2k+1)/(2k+1) for x = 5, 239: all k; x^(2k)/(2k)! for 0 <= x <= 3: ratio x^2/((2k+1)(2k+2)) <= 9/12 < 1 for k >= 1), so consecutive partial sums (from S_1 on) enclose the value",
  AllTrue[Range[0, 40], (5^-(2 # + 3)/(2 # + 3) < 5^-(2 # + 1)/(2 # + 1)) && (239^-(2 # + 3)/(2 # + 3) < 239^-(2 # + 1)/(2 # + 1)) &] && AllTrue[Range[1, 40], 9/((2 # + 1) (2 # + 2)) < 1 &]];
chk["A7: cos enclosure at x = 0 is exactly {1, 1} (the k = 0 term is written as 1)", cosEnclX[0, 12] === {1, 1} && cosPiM60[0] === {1, 1}];
Print["  pi in [", N[piEncl[[1]], 30], ", ", N[piEncl[[2]], 30], "], width ", sci[piEncl[[2]] - piEncl[[1]]]];
chk["A7: the certified pi enclosure has width < 10^-40 and lies in [3.14159, 3.1416] (exact rational comparison)", piEncl[[2]] - piEncl[[1]] < 10^-40 && 314159/100000 < piEncl[[1]] && piEncl[[2]] < 31416/10000];
encSane[pe_] := pe[[1]] < N[Pi, 80] < pe[[2]] && AllTrue[Range[0, 57], Module[{x1 = pe[[1]] #/60, x2 = pe[[2]] #/60, ce},
     ce = {cosEnclX[x2, 30][[1]], cosEnclX[x1, 30][[2]]}; ce[[1]] <= N[Cos[Pi #/60], 80] <= ce[[2]] && ce[[2]] - ce[[1]] < 10^-30] &];
chk["A7: numerical sanity: N[Pi] lies in the enclosure, and cos(pi m/60) lies in its certified enclosure for m = 0..57 (sampled, not a proof)", encSane[piEncl]];
ctrl["A7: the same sanity test detects a pi enclosure shifted by 10^-35", ! encSane[piEncl + 10^-35]];

summaryExit[];
