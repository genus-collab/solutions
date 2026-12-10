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
(* c1qi-b.wls [T0] [write|nowrite] [NMAX] -- agent c1-quint (E8 stage C1, workflow lr8c1): the CERTIFIED enclosures of the critical
   values of the quintic-arm corners E4&E5 (label 5, A1, f4 = f5, level 201) and E5&E6 (label 4, A2, f3 = f4, level 203) for all t >= t0
   (default t0 = 5).  EXACT RATIONAL ARITHMETIC ONLY in every proof step.
   s = e^{-t/2} <= s0, s0 a rational with e^{-t0/2} < s0 (certified by a partial sum of the exponential series).  For each corner b:
   (1) STEP 3 (existence): a polydisc P_b(s) (radii K_j s^n_j) in the unknowns of the wall map F_b (LR8/a1 a1-corner-lib.wl, re-derived
       in c1qi-a A2/A3) is mapped into itself for EVERY s in (0, s0]; F_b is continuous there (all divisors bounded away from 0, |ap| < 1/3
       for the h-series); Brouwer gives a fixed point; by c1qi-a A1-A3 and H1-H4 its Lambda = kappa_p lambda is a root of D(.; t).
   (2) the scales of the five roots of the arm quintic at the fixed point (Rouche on explicit circles + the explicit double root):
       which roots collide.
   (3) STEP 4 (value): rho_b = u_b/(kappa_p lambda*_p (1 + c_p)); den_b (rho_b - 1) = num_b (c1qi-a A5); rho_b - 1 = num_b/den_b as a graded
       Taylor model in s, exact up to order NMAX (default 8) >= 2 g_b = 4, all orders < 4 cancelling EXACTLY as polynomials in independent
       Q's (this certifies c_b; controls with wrong c_b), the exact order-4 part equal to the leading remainder of the corner table;
       along the path each Q-homogeneous exact part of order n is z_n s^n with |z_n| bounded by a certified rational (pi by Machin,
       cos by alternating partial sums); |rho_b - 1| <= epsBar_b(s), epsBar_b(s0) < 1/2, E_b(s) := epsBar_b(s)/(1 - epsBar_b(s0)) >= |Log rho_b|.
   Wall maps (base = (A1, A2, B4, B3, B2, B1, G) = sigma + v; al2 = Q7 B2/B1^2, k6 = Q6 B3 B1/B2^2, k5 = Q5 B4 B2/B3^2):
     E4&E5: v = -R(sigma + v, Uu), Uu = Q4 nu, nu = 4 B3/(B4^2 x3 y1^2), T1 = 1 - al2 k5 k6 y1,
            x2 = 1 - T1 k5 k6 y1 - al2 k5^2 k6^2 y1^2/4, x3 = 1 - x2 k5 y1 - T1 k5^2 k6 y1^2/4, y1 = (1 - x2 k5 y1^2/4)/x3.
     E5&E6: v = -R(sigma + v, Uu), Uu = Q4 Q5^2 nu, nu = B2^2/(B3^3 p q^3 b_+(ap)), t1 = al2 k6 q, D1 = 1 - t1,
            p = 1 - D1 k6 q - al2 k6^2 q^2 ap, q = (1 - D1 k6 q^2 ap - al2 k6^2 q^3 b_+)/p, ap = k5/(p q^2) - D1 k6 q b_+/p,
            b_+(a) = -4/27 + (2/3) a - (1/4) a^2 h(a).
   Output (unless "nowrite"): data/enc-E4E5.m, data/enc-E5E6.m. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1qi-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
writeOut = ! (Length[argsB] >= 2 && argsB[[2]] === "nowrite");
nmaxV = If[Length[argsB] >= 3, ToExpression[argsB[[3]]], 8];
Print["c1qi-b.wls  ", DateString[], "   t0 = ", t0, "   write = ", writeOut, "   NMAX = ", nmaxV];
shaList = <|"c1qi-lib.wl" -> sha[myDir <> "/c1qi-lib.wl"], "c1qi-a.wls" -> sha[myDir <> "/c1qi-a.wls"], "c1qi-b.wls" -> sha[myDir <> "/c1qi-b.wls"]|>;
inShaList = Join[Association[Table["e8-levi-" <> ToString[i] <> ".m" -> sha[leviFile[i]], {i, 8}]],
   <|"e8-group-data.m" -> sha[projDir <> "/scripts/data/e8/e8-group-data.m"], "e8-corners.m" -> sha[lr8Dir <> "/a1/e8-corners.m"]|>];
Print["  sha256 of the code: ", shaList];
Print["  sha256 of the inputs: ", inShaList];

section["B0  s0 and the sigma majorants"];
s0 = s0Of[t0];
Print["  s0 = ", s0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
chk["B0: e^{-t0/2} < s0 (exact rational certificate: partial sum of the exponential series exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
ctrl["B0: the same certificate for s0' = s0 - 2/10^6 (below e^{-t0/2}) fails", ! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/(s0 - 2/10^6))];
rnd[x_] := Ceiling[x 10^8]/10^8;                                       (* rounds a positive rational UP *)
sdev = Table[rUp[spAt[spTidy[sigHist[baseIdx[[j]]]], s0]], {j, 7}];   (* |sigma_{i_j} - 1| <= sdev_j for all s <= s0 (histogram, tidied) *)
Print["  |sigma - 1| at s0 (base order A1, A2, B4, B3, B2, B1, G): ", sci /@ sdev, ";  leading orders ", Min[Keys[sigHist[#]]] & /@ baseIdx];
udevOf[rad_] := Table[rUp[sdev[[j]] + rad[[j, 1]] s0^rad[[j, 2]]], {j, 7}];          (* |U_j - 1| <= udev_j for all s <= s0 *)
Rmaj[i_, udev_, {Kw_, nw_}] := majRules[rRules[[i]], Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 7}], {{Uu, Kw, nw}}, Qbnd]];
selfOK[M_, {K_, n_}] := (spMin[M] >= n && spBound[M, n, s0] <= K);
(* insideTest: |x| <= K s^n implies |x| < s^m for ALL s in (0, s0] iff n >= m and K s0^(n - m) < 1 (for n < m it fails as s -> 0) *)
insideTest[K_, n_, m_] := (n >= m && K s0^(n - m) < 1);
(* sizeTest: the size conditions on epsBar and E_b *)
sizeTest[e0_, Ep_] := (e0 < 1/2 && spOK[Ep] && spMin[Ep] >= 4 && spAt[Ep, s0] < 10^-3);
(* base positions: 1 A1, 2 A2, 3 B4, 4 B3, 5 B2, 6 B1, 7 G *)
kBounds[udev_] := <|"Kal2" -> rUp[(1 + udev[[5]])/(1 - udev[[6]])^2], "Kk6" -> rUp[(1 + udev[[4]]) (1 + udev[[6]])/(1 - udev[[5]])^2],
    "Kk5" -> rUp[(1 + udev[[3]]) (1 + udev[[5]])/(1 - udev[[4]])^2],
    (* lower bounds along the path (|Q7| = |Q6| = |Q5| = s^2 exactly) *)
    "al2lo" -> (1 - udev[[5]])/(1 + udev[[6]])^2, "k6lo" -> (1 - udev[[4]]) (1 - udev[[6]])/(1 + udev[[5]])^2, "k5lo" -> (1 - udev[[3]]) (1 - udev[[5]])/(1 + udev[[4]])^2|>;
results = <||>;

(* ================================================================================================================ *)
(*                                              E4&E5 (label 5)                                                      *)
(* ================================================================================================================ *)
e45Map[rad_, {Kx2_, Kx3_, Ky1_}] := Module[{udev, kb, Kal2, Kk6, Kk5, x20, x30, y10, KT1d, Mx2, Mx3, My1, Knu, M},
   udev = udevOf[rad]; kb = kBounds[udev]; {Kal2, Kk6, Kk5} = kb /@ {"Kal2", "Kk6", "Kk5"};
   x20 = Kx2 s0^4; x30 = Kx3 s0^2; y10 = Ky1 s0^2;                         (* |x2 - 1| <= x20, |x3 - 1| <= x30, |y1 - 1| <= y10 *)
   KT1d = rUp[Kal2 Kk5 Kk6 (1 + y10)];                                   (* |T1 - 1| = |al2 k5 k6 y1| <= KT1d s^6 *)
   Mx2 = spAdd[spMono[(1 + KT1d s0^6) Kk5 Kk6 (1 + y10), 4], spMono[Kal2 Kk5^2 Kk6^2 (1 + y10)^2/4, 10]];          (* |Fx2 - 1| *)
   Mx3 = spAdd[spMono[(1 + x20) Kk5 (1 + y10), 2], spMono[(1 + KT1d s0^6) Kk5^2 Kk6 (1 + y10)^2/4, 6]];            (* |Fx3 - 1| *)
   My1 = spScale[spAdd[spMono[Kx3, 2], spMono[(1 + x20) Kk5 (1 + y10)^2/4, 2]], 1/(1 - x30)];                     (* |Fy1 - 1| = |1 - x3 - x2 k5 y1^2/4|/|x3| *)
   Knu = rUp[4 (1 + udev[[4]])/((1 - udev[[3]])^2 (1 - x30) (1 - y10)^2)];  (* |nu| <= Knu, |Uu| = |Q4| |nu| <= Knu s^4 *)
   M = Table[Rmaj[baseIdx[[j]], udev, {Knu, 4}], {j, 7}];
   Join[kb, <|"udev" -> udev, "x20" -> x20, "x30" -> x30, "y10" -> y10, "KT1d" -> KT1d, "Mx2" -> Mx2, "Mx3" -> Mx3, "My1" -> My1, "Knu" -> Knu, "M" -> M|>]];
e45Check[rad_, kx_] := Module[{mp = e45Map[rad, kx], oks},
   oks = Join[Table[selfOK[mp["M"][[j]], rad[[j]]], {j, 7}], {selfOK[mp["Mx2"], {kx[[1]], 4}], selfOK[mp["Mx3"], {kx[[2]], 2}], selfOK[mp["My1"], {kx[[3]], 2}]},
     Thread[mp["udev"] < 1/10], {mp["x20"] < 1/10, mp["x30"] < 1/10, mp["y10"] < 1/10}];
   <|"ok" -> AllTrue[oks, TrueQ], "oks" -> oks, "map" -> mp|>];

section["B1  E4&E5 (label 5): the self-map of the polydisc (Step 3)"];
Module[{rad = ConstantArray[{1/100, 0}, 7], kx = {1, 1, 1}, mp, chkd},
  Do[mp = e45Map[rad, kx];
   rad = Table[{rnd[2 spBound[mp["M"][[j]], spMin[mp["M"][[j]]], s0]], spMin[mp["M"][[j]]]}, {j, 7}];
   kx = {rnd[2 spBound[mp["Mx2"], 4, s0]], rnd[2 spBound[mp["Mx3"], 2, s0]], rnd[2 spBound[mp["My1"], 2, s0]]}, {6}];
  chkd = e45Check[rad, kx]; mp = chkd["map"];
  Print["  radii of v = base - sigma (K, s-order), base order (A1, A2, B4, B3, B2, B1, G): ", rad];
  Print["  |x2 - 1| <= ", kx[[1]], " s^4;  |x3 - 1| <= ", kx[[2]], " s^2;  |y1 - 1| <= ", kx[[3]], " s^2;  |al2| <= ", sci[mp["Kal2"]], " s^2;  |k6| <= ", sci[mp["Kk6"]],
   " s^2;  |k5| <= ", sci[mp["Kk5"]], " s^2;  |Uu| <= ", sci[mp["Knu"]], " s^4;  max udev = ", sci[Max[mp["udev"]]]];
  Print["  self-map margins 1 - bound/radius: base ", Table[N[1 - spBound[mp["M"][[j]], rad[[j, 2]], s0]/rad[[j, 1]], 4], {j, 7}], ";  x2, x3, y1: ",
   N[{1 - spBound[mp["Mx2"], 4, s0]/kx[[1]], 1 - spBound[mp["Mx3"], 2, s0]/kx[[2]], 1 - spBound[mp["My1"], 2, s0]/kx[[3]]}, 4]];
  chk["B1 E4&E5: the wall map sends the polydisc {|v_j| <= K_j s^n_j, |x2 - 1| <= Kx2 s^4, |x3 - 1| <= Kx3 s^2, |y1 - 1| <= Ky1 s^2} into itself for every s in (0, s0], with |base - 1| < 1/10 and |x2 - 1|, |x3 - 1|, |y1 - 1| < 1/10 (F continuous: B_j, x3, y1 nonzero)",
   chkd["ok"]];
  results["E4&E5"] = <|"rad" -> rad, "kx" -> kx, "map" -> mp|>];

section["B2  E4&E5: the scales of the five roots of the quintic at the fixed point (which roots collide)"];
(* at a fixed point P(v) = C(v) (v - p1/2)^2, C = v^3 - T1 v^2 + T2 v - T3 (c1qi-a A2), T2 = al2 x2, T3 = k6 al2^2 x3, p1 = al2 k5 k6 y1.
   ROUCHE (by hand: for a polynomial C and a circle |v| = R on which |a_k| R^k > sum_{j != k} |a_j| R^j, C has exactly k zeros in |v| < R and none
   on the circle), applied for each s <= s0 to C on |v| = s (k = 2), |v| = s^3 (k = 1), |v| = s^5 (k = 0); all inequalities are reduced to
   polynomials in s with non-negative coefficients (worst case at s0).  Lower bounds use |Q7| = |Q6| = s^2 exactly along the path. *)
Module[{mp = results["E4&E5"]["map"], Kal2, Kk6, Kk5, T1lo, T1hi, KT2, KT3, T2lo, T3lo, Kp1, ra, rb, rc, rd},
  {Kal2, Kk6, Kk5} = mp /@ {"Kal2", "Kk6", "Kk5"};
  T1lo = 1 - mp["KT1d"] s0^6; T1hi = 1 + mp["KT1d"] s0^6;
  KT2 = Kal2 (1 + mp["x20"]); KT3 = Kk6 Kal2^2 (1 + mp["x30"]);              (* |T2| <= KT2 s^2, |T3| <= KT3 s^6 *)
  T2lo = mp["al2lo"] (1 - mp["x20"]); T3lo = mp["k6lo"] mp["al2lo"]^2 (1 - mp["x30"]);   (* |T2| >= T2lo s^2, |T3| >= T3lo s^6 *)
  Kp1 = Kal2 Kk5 Kk6 (1 + mp["y10"]);                                      (* |p1| <= Kp1 s^6 *)
  (* circle s:   |T1| s^2 > s^3 + |T2| s + |T3|  <=  T1lo > s0 + KT2 s0 + KT3 s0^4 *)
  ra = {T1lo, s0 + KT2 s0 + KT3 s0^4};
  (* circle s^3: |T2| s^3 > s^9 + |T1| s^6 + |T3|  <=  T2lo > s0^4 + T1hi s0 + KT3 s0 *)
  rb = {T2lo, s0^4 + T1hi s0 + KT3 s0};
  (* circle s^5: |T3| > s^15 + |T1| s^10 + |T2| s^5  <=  T3lo > s0^9 + T1hi s0^4 + KT2 s0 *)
  rc = {T3lo, s0^9 + T1hi s0^4 + KT2 s0};
  (* the double root inside s^5: |p1/2| <= (Kp1/2) s^6 < s^5  <=  (Kp1/2) s0 < 1 *)
  rd = {1, (Kp1/2) s0};                                                    (* = insideTest[Kp1/2, 6, 5] *)
  Print["  Rouche margins (dominant lower bound vs the rest, at s0): circle s: ", N[ra, 8], ";  circle s^3: ", N[rb, 8], ";  circle s^5: ", N[rc, 8], ";  |p1/2| s^-5 <= ", N[rd[[2]], 8]];
  Print["  root scales: |T1| in [", N[T1lo, 12], ", ", N[T1hi, 12], "], ", N[T2lo, 10], " s^2 <= |T2| <= ", N[KT2, 10], " s^2, ", N[T3lo, 10], " s^6 <= |T3| <= ", N[KT3, 10], " s^6, |p1/2| <= ", N[Kp1/2, 10], " s^6"];
  chk["B2 E4&E5 (Rouche, circle |v| = s): |T1| s^2 > s^3 + |T2| s + |T3| for all s <= s0: C has exactly 2 roots in |v| < s (one root |v1| > s)", ra[[1]] > ra[[2]]];
  chk["B2 E4&E5 (Rouche, circle |v| = s^3): |T2| s^3 > s^9 + |T1| s^6 + |T3|: C has exactly 1 root in |v| < s^3 (one root v2 with s^3 < |v2| < s)", rb[[1]] > rb[[2]]];
  chk["B2 E4&E5 (Rouche, circle |v| = s^5): |T3| > s^15 + |T1| s^10 + |T2| s^5: C has no root in |v| <= s^5 (one root v3 with s^5 < |v3| < s^3)", rc[[1]] > rc[[2]]];
  chk["B2 E4&E5: the double root p1/2 lies in |v| < s^5 for all s <= s0: the five roots satisfy |v1| > s > |v2| > s^3 > |v3| > s^5 > |v4| = |v5| = |p1/2|; the double root is the pair of the two SMALLEST roots, f4 = f5 (f_i = B1 v_i): the wall of alpha_4, multiplicity exactly 2",
   insideTest[Kp1/2, 6, 5]];
  ctrl["B2 E4&E5: the same inclusion test for the circle |v| = s^7 (smaller than the double root ~ s^6) fails", ! insideTest[Kp1/2, 6, 7]];
  ctrl["B2 E4&E5: the same Rouche test (k = 0) on the circle |v| = s^4, which passes near the root v3 ~ T3/T2 ~ s^4, FAILS (|T3| ~ s^6 is not dominant over |T2| s^4 ~ s^6): the test is not vacuous",
   ! (T3lo > s0^6 + T1hi s0^2 + KT2)];
  results["E4&E5"] = Join[results["E4&E5"], <|"roots" -> <|"T1lo" -> T1lo, "T1hi" -> T1hi, "T2lo" -> T2lo, "KT2" -> KT2, "T3lo" -> T3lo, "KT3" -> KT3, "Kp1half" -> Kp1/2,
      "circles" -> "s, s^3, s^5", "order" -> "|v1| > s > |v2| > s^3 > |v3| > s^5 > |v4| = |v5|"|>|>]];

(* the value: rho - 1 = num/den, num = (1/lamS)(Q4 B3 S3 - B4^2 x3 y1^2/4) - B3 (1 + c), den = B3 (1 + c)  (c1qi-a A5) *)
e45Value[cc_, lamS_, nmax_, nLev_ : 10] := Module[{st = results["E4&E5"], mp, rad, kx, gs, g, gM, U, B4, B3, B2, B1, iB3, iB2, iB1, k5, k6, al2, lev, xs, levs = {},
    S3, num, den, rhoM1, M3, K3, n3},
   mp = st["map"]; rad = st["rad"]; kx = st["kx"];
   M3 = Rmaj[3, mp["udev"], {mp["Knu"], 4}]; n3 = spMin[M3]; K3 = rUp[spBound[M3, n3, s0]];
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 7}], {{x2s, kx[[1]], 4}, {x3s, kx[[2]], 2}, {y1s, kx[[3]], 2}, {R3s, K3, n3}}];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   U = Table[gtmAdd[{sigLow[baseIdx[[j]], nmax], spTidy[sigHi[baseIdx[[j]], nmax]]}, g[vv[j]]], {j, 7}];
   {B4, B3, B2, B1} = U[[{3, 4, 5, 6}]];
   iB3 = gtmRecip[B3, gs, nmax, s0]; iB2 = gtmRecip[B2, gs, nmax, s0]; iB1 = gtmRecip[B1, gs, nmax, s0];
   al2 = gtmMulL[{g[Qv[7]], B2, iB1, iB1}, gs, nmax];
   k6 = gtmMulL[{g[Qv[6]], B3, B1, iB2, iB2}, gs, nmax];
   k5 = gtmMulL[{g[Qv[5]], B4, B2, iB3, iB3}, gs, nmax];
   lev[{x2G_, x3G_, y1G_}] := Module[{T1, x2N, x3N, y1N, k56 = gM[k5, k6]},
     T1 = gtmAdd[g[1], gtmNeg[gtmMulL[{al2, k56, y1G}, gs, nmax]]];
     x2N = gtmAdd[g[1], gtmNeg[gtmMulL[{T1, k56, y1G}, gs, nmax]], gtmScal[gtmMulL[{al2, k56, k56, y1G, y1G}, gs, nmax], -1/4]];
     x3N = gtmAdd[g[1], gtmNeg[gtmMulL[{x2G, k5, y1G}, gs, nmax]], gtmScal[gtmMulL[{T1, k5, k56, y1G, y1G}, gs, nmax], -1/4]];
     y1N = gM[gtmAdd[g[1], gtmScal[gtmMulL[{x2G, k5, y1G, y1G}, gs, nmax], -1/4]], gtmRecip[x3G, gs, nmax, s0]];
     {x2N, x3N, y1N}];
   xs = {g[1 + x2s], g[1 + x3s], g[1 + y1s]};                        (* level 0: the polydisc symbols *)
   Do[xs = lev[xs]; AppendTo[levs, xs], {nLev}];                     (* levels 1..nLev: exact identities at the fixed point *)
   S3 = gtmAdd[{sigLow[3, nmax], spTidy[sigHi[3, nmax]]}, gtmNeg[g[R3s]]];
   num = gtmAdd[gtmScal[gtmAdd[gtmMulL[{g[Qv[4]], B3, S3}, gs, nmax], gtmScal[gtmMulL[{B4, B4, xs[[2]], xs[[3]], xs[[3]]}, gs, nmax], -1/4]], 1/lamS],
     gtmNeg[gM[B3, g[1 + cc]]]];
   den = gM[B3, g[1 + cc]];
   rhoM1 = gM[num, gtmRecip[den, gs, nmax, s0]];
   <|"num" -> num, "den" -> den, "rhoM1" -> rhoM1, "gs" -> gs, "K3" -> K3, "n3" -> n3, "levels" -> levs|>];

(* the bound of |rho - 1| along the path from a GTM: the Q-only part of the exact part, order by order, by the certified modulus of
   z_n = (that part along the path)/s^n; the rest of the exact part by the triangle inequality; plus the remainder *)
pathBound[G_, gs_] := Module[{e = Expand[G[[1]]], cr, qOnly, rest, byOrd, zs, Mq},
   If[e === 0, Return[<|"bound" -> G[[2]], "z" -> <||>|>]];
   cr = CoefficientRules[e, gs[[All, 1]]];
   qOnly = Select[cr, Total[#[[1]][[9 ;;]]] == 0 &]; rest = Complement[cr, qOnly];
   byOrd = GroupBy[qOnly, #[[1]] . gs[[All, 3]] &];
   zs = Association[KeyValueMap[Function[{n, l}, n -> Module[{pq = FromCoefficientRules[l, gs[[All, 1]]], terms, U, zU},
         terms = pathTerms[pq]; U = absSqUpper[terms]; zU = sqrtUp[U];
         <|"poly" -> pq, "U" -> U, "zU" -> zU, "triangle" -> Total[Abs[terms[[All, 1]]]], "zNum" -> Abs[N[Total[#[[1]] Exp[I Pi #[[2]]/60] & /@ terms], 40]]|>]], byOrd]];
   Mq = Merge[KeyValueMap[<|#1 -> #2["zU"]|> &, zs], Total];
   <|"bound" -> spAdd[Mq, majRules[rest, gs], G[[2]]], "z" -> zs|>];

section["B3  E4&E5: the value (Step 4): exact cancellation below order 2 g = 4 and the bound"];
Module[{st = results["E4&E5"], mp, vl, G, gs, low, ord, part4, pb, epsN, e0, Ep, K, lv, lowParts},
  mp = st["map"];
  vl = e45Value[-2 Qv[4] - Qv[5]/2, -1/4, nmaxV];
  G = vl["rhoM1"]; gs = vl["gs"]; lv = vl["levels"];
  low = Expand[G[[1]]]; ord = gtmMinOrder[G, gs]; part4 = gtmOrderPart[G, gs, 4];
  Print["  |R_3| <= ", sci[vl["K3"]], " s^", vl["n3"], " at the fixed point;  levels of (x2, x3, y1): the exact parts of level ", Length[lv], ": ",
   InputForm[Expand[#[[1]]] & /@ Last[lv]]];
  Print["  aux symbols left in the exact parts, by level: ", Table[Intersection[Variables[Expand[#[[1]]] & /@ lv[[k]]], {x2s, x3s, y1s}], {k, Length[lv]}]];
  Print["  rho - 1: exact part (orders <= ", nmaxV, ") = ", InputForm[low]];
  Print["           min order of the exact part ", ord, ";  min order of the remainder ", spMin[G[[2]]], ";  memory ", memMB[], " MB"];
  lowParts = Table[gtmOrderPart[G, gs, n], {n, 0, 4}];
  chk["B3 E4&E5: the exact part of rho - 1 up to order 4 is a polynomial in Q1..Q8 only (the unknowns enter, after the level substitutions, only at higher order or in the remainder)",
   SubsetQ[QQ, Variables[Total[lowParts]]]];
  chk["B3 E4&E5: all terms of rho - 1 of s-order < 4 = 2 g_b cancel EXACTLY as polynomials in independent Q's (lambda* = -1/4 and the Q5-term -Q5/2 of c_b are right), and the remainder has order >= 4",
   ord >= 4 && spMin[G[[2]]] >= 4];
  chk["B3 E4&E5: the exact order-4 part of rho - 1 is Q5^2/16 - Q5 Q6/2, the leading remainder of the corner table (so also the Q4-term -2 Q4 of c_b is right: c_b = -2 Q4 - Q5/2 is the full first correction)",
   Expand[part4 - (Qv[5]^2/16 - Qv[5] Qv[6]/2)] === 0];
  pb = pathBound[G, gs]; epsN = pb["bound"];
  Print["  along the path: |z_n| bounds by order (certified zU, numerical |z_n|, triangle): ", KeyValueMap[{#1, N[#2["zU"], 8], N[#2["zNum"], 8], N[#2["triangle"], 8]} &, pb["z"]]];
  chk["B3 E4&E5: the certified bounds zU_n satisfy zU_n^2 >= U_n >= |z_n|^2 (exact for the first inequality; numerical sanity |z_n| <= zU_n for the second)",
   AllTrue[Values[pb["z"]], #["zU"]^2 >= #["U"] && #["zNum"] <= #["zU"] &]];
  ctrl["B3 E4&E5: a bound 10^-6 below the numerical |z_4| fails the exact test zU^2 >= U", ! ((pb["z"][4]["zNum"] - 10^-6)^2 >= pb["z"][4]["U"])];
  e0 = rUp[spAt[epsN, s0]];
  Ep = spScale[epsN, 1/(1 - e0)]; K = spBound[Ep, 4, s0];
  Print["  |rho - 1| <= epsBar(s), epsBar(s0) = ", sci[e0], ";  E_b(t0) = ", sci[spAt[Ep, s0]], ";  E_b(t) <= ", sci[K], " e^{-2 t} (t >= t0);  first coefficients of E_b: ",
   Table[{n, sci[Lookup[Ep, n, 0]]}, {n, 4, 10, 2}]];
  Print["    (12 digits) epsBar(s0) = ", N[e0, 12], ", E_b(t0) = ", N[spAt[Ep, s0], 12], ", K = ", N[K, 12]];
  chk["B3 E4&E5: epsBar(s0) < 1/2, E_b has non-negative rational coefficients and all exponents >= 4, and E_b(t0) < 10^-3", sizeTest[e0, Ep]];
  ctrl["B3 E4&E5: the same size test fails for 100 E_b (E_b(t0) < 10^-3 is not slack beyond a factor 100)", ! sizeTest[e0, spScale[Ep, 100]]];
  results["E4&E5"] = Join[results["E4&E5"], <|"Ep" -> Ep, "K" -> K, "epsBar0" -> e0, "rhoLow" -> low, "K3" -> vl["K3"], "n3" -> vl["n3"], "z" -> pb["z"]|>]];

(* ================================================================================================================ *)
(*                                              E5&E6 (label 4)                                                      *)
(* ================================================================================================================ *)
e56Map[rad_, {Kp_, Kq_, Kap_}, branch_ : "plus"] := Module[{udev, kb, Kal2, Kk6, Kk5, p0, q0, a0, hb, Kt1, bepHi, bepLo, Mp, Mq, Mapx, Knu, M},
   udev = udevOf[rad]; kb = kBounds[udev]; {Kal2, Kk6, Kk5} = kb /@ {"Kal2", "Kk6", "Kk5"};
   p0 = Kp s0^2; q0 = Kq s0^2; a0 = Kap s0^2;                             (* |p - 1| <= p0, |q - 1| <= q0, |ap| <= a0 *)
   hb = hBounds[a0];
   If[hb === $Failed, Return[<|"fail" -> "a0 >= 1/3"|>, Module]];
   Kt1 = rUp[Kal2 Kk6 (1 + q0)];                                          (* |t1| = |al2 k6 q| <= Kt1 s^4 *)
   {bepHi, bepLo} = If[branch === "plus",
     {4/27 + (2/3) a0 + (1/4) a0^2 hb["hAbsMax"], 4/27 - (2/3) a0 - (1/4) a0^2 hb["hAbsMax"]},
     {(1/4) a0^2 hb["hAbsMax"], 0}];                                      (* control branch b_- = (1/4) a^2 h(a): no positive lower bound *)
   If[! (bepLo > 0), Return[<|"fail" -> "no positive lower bound of |b(ap)|", "bepLo" -> bepLo|>, Module]];
   Mp = spAdd[spMono[(1 + Kt1 s0^4) Kk6 (1 + q0), 2], spMono[Kal2 Kk6^2 (1 + q0)^2 Kap, 8]];                                     (* |Fp - 1| *)
   Mq = spScale[spAdd[spMono[Kp, 2], spMono[(1 + Kt1 s0^4) Kk6 (1 + q0)^2 Kap, 4], spMono[Kal2 Kk6^2 (1 + q0)^3 bepHi, 6]], 1/(1 - p0)];  (* |Fq - 1| *)
   Mapx = spAdd[spMono[Kk5/((1 - p0) (1 - q0)^2), 2], spMono[(1 + Kt1 s0^4) Kk6 (1 + q0) bepHi/(1 - p0), 2]];                     (* |Fap| *)
   Knu = rUp[(1 + udev[[5]])^2/((1 - udev[[4]])^3 (1 - p0) (1 - q0)^3 bepLo)];  (* |nu| <= Knu, |Uu| = |Q4 Q5^2 nu| <= Knu s^8 *)
   M = Table[Rmaj[baseIdx[[j]], udev, {Knu, 8}], {j, 7}];
   Join[kb, <|"udev" -> udev, "p0" -> p0, "q0" -> q0, "a0" -> a0, "hb" -> hb, "Kt1" -> Kt1, "bepHi" -> bepHi, "bepLo" -> bepLo, "Mp" -> Mp, "Mq" -> Mq, "Map" -> Mapx, "Knu" -> Knu, "M" -> M|>]];
e56Check[rad_, ka_, branch_ : "plus"] := Module[{mp = e56Map[rad, ka, branch], oks},
   If[KeyExistsQ[mp, "fail"], Return[<|"ok" -> False, "map" -> mp|>, Module]];
   oks = Join[Table[selfOK[mp["M"][[j]], rad[[j]]], {j, 7}], {selfOK[mp["Mp"], {ka[[1]], 2}], selfOK[mp["Mq"], {ka[[2]], 2}], selfOK[mp["Map"], {ka[[3]], 2}]},
     Thread[mp["udev"] < 1/10], {mp["p0"] < 1/10, mp["q0"] < 1/10, mp["a0"] < 1/9}];   (* 3 a0 < 1/3: h converges (needs 3 a0 < 1) and the root ordering of B5 holds *)
   <|"ok" -> AllTrue[oks, TrueQ], "oks" -> oks, "map" -> mp|>];

section["B4  E5&E6 (label 4): the self-map of the polydisc (Step 3)"];
Module[{rad = ConstantArray[{1/100, 0}, 7], ka = {1, 1, 1}, mp, chkd},
  Do[mp = e56Map[rad, ka];
   If[KeyExistsQ[mp, "fail"], Break[]];
   rad = Table[{rnd[2 spBound[mp["M"][[j]], spMin[mp["M"][[j]]], s0]], spMin[mp["M"][[j]]]}, {j, 7}];
   ka = {rnd[2 spBound[mp["Mp"], 2, s0]], rnd[2 spBound[mp["Mq"], 2, s0]], rnd[2 spBound[mp["Map"], 2, s0]]}, {6}];
  If[KeyExistsQ[mp, "fail"], Print["  E5&E6: the map bounds break down during the radius iteration (", mp["fail"], "); the later sections are not run"];
   chk["B4 E5&E6: the wall map sends a polydisc into itself (radius iteration)", False]; summaryExit[]];
  chkd = e56Check[rad, ka]; mp = chkd["map"];
  Print["  radii of v (K, s-order), base order (A1, A2, B4, B3, B2, B1, G): ", rad];
  Print["  |p - 1| <= ", ka[[1]], " s^2;  |q - 1| <= ", ka[[2]], " s^2;  |ap| <= ", ka[[3]], " s^2 (", sci[mp["a0"]], " at s0);  |t1| <= ", sci[mp["Kt1"]], " s^4;  |b_+(ap)| in [",
   N[mp["bepLo"], 10], ", ", N[mp["bepHi"], 10], "];  |Uu| <= ", sci[mp["Knu"]], " s^8;  max udev = ", sci[Max[mp["udev"]]]];
  Print["  self-map margins 1 - bound/radius: base ", Table[N[1 - spBound[mp["M"][[j]], rad[[j, 2]], s0]/rad[[j, 1]], 4], {j, 7}], ";  p, q, ap: ",
   N[{1 - spBound[mp["Mp"], 2, s0]/ka[[1]], 1 - spBound[mp["Mq"], 2, s0]/ka[[2]], 1 - spBound[mp["Map"], 2, s0]/ka[[3]]}, 4]];
  chk["B4 E5&E6: the wall map sends the polydisc {|v_j| <= K_j s^n_j, |p - 1| <= Kp s^2, |q - 1| <= Kq s^2, |ap| <= Kap s^2} into itself for every s in (0, s0], with |base - 1| < 1/10, |p - 1|, |q - 1| < 1/10, |ap| < 1/9 (so 3|ap| < 1/3: F continuous: B_j, p, q nonzero, b_+(ap) != 0, h-series convergent)",
   chkd["ok"]];
  results["E5&E6"] = <|"rad" -> rad, "ka" -> ka, "map" -> mp|>];

section["B5  E5&E6: the scales of the five roots of the quintic at the fixed point (which roots collide)"];
(* at a fixed point P(v) = (v^2 - D1 v + D2)(v^3 - t1 v^2 + t2 v - t3) (c1qi-a A3), D1 = 1 - t1, D2 = al2 p, the cubic = t1^3 (y^3 - y^2 + ap y - b_+(ap))
   at v = t1 y, with roots t1 y_d (double), t1 y_3, y_d = (1 + s')/3, y_3 = (1 - 2 s')/3, s' = sqrt(1 - 3 ap) principal, |s' - 1| <= 3|ap| (c1qi-a A3, A4).
   ROUCHE for the quadratic on |v| = s (k = 1) and |v| = s^3 (k = 0). *)
Module[{mp = results["E5&E6"]["map"], Kal2, D1lo, D1hi, KD2, D2lo, e3, cubHi, ra, rb, rc, ok2},
  Kal2 = mp["Kal2"];
  D1lo = 1 - mp["Kt1"] s0^4; D1hi = 1 + mp["Kt1"] s0^4;
  KD2 = Kal2 (1 + mp["p0"]); D2lo = mp["al2lo"] (1 - mp["p0"]);             (* D2lo s^2 <= |D2| <= KD2 s^2 *)
  e3 = 3 mp["a0"];                                                          (* |s' - 1| <= e3 *)
  (* circle s:   |D1| s > s^2 + |D2|  <=  D1lo > s0 + KD2 s0 *)
  ra = {D1lo, s0 + KD2 s0};
  (* circle s^3: |D2| > s^6 + |D1| s^3  <=  D2lo > s0^4 + D1hi s0 *)
  rb = {D2lo, s0^4 + D1hi s0};
  (* the cubic's roots inside s^3: |t1| max(|y_d|, |y_3|) <= Kt1 s^4 (2 + e3)/3 < s^3  <=  Kt1 (2 + e3) s0/3 < 1 *)
  cubHi = mp["Kt1"] (2 + e3)/3;
  rc = {1, cubHi s0};
  ok2 = e3 < 1/3 && (2 - e3) > (1 + 2 e3);
  Print["  Rouche margins (at s0): quadratic on circle s: ", N[ra, 8], ";  on circle s^3: ", N[rb, 8], ";  cubic roots: |t1 y| <= ", N[cubHi, 8], " s^4, s^-3 |t1 y| <= ", N[rc[[2]], 8],
   ";  |s' - 1| <= ", sci[e3], ";  |y_d| >= ", N[(2 - e3)/3, 10], " > ", N[(1 + 2 e3)/3, 10], " >= |y_3|"];
  chk["B5 E5&E6 (Rouche, circle |v| = s): |D1| s > s^2 + |D2| for all s <= s0: the quadratic factor has exactly 1 root in |v| < s (the big root v1, |v1| > s)", ra[[1]] > ra[[2]]];
  chk["B5 E5&E6 (Rouche, circle |v| = s^3): |D2| > s^6 + |D1| s^3: the quadratic factor has no root in |v| <= s^3 (its second root v2: s^3 < |v2| < s)", rb[[1]] > rb[[2]]];
  chk["B5 E5&E6: the three roots of the cubic factor lie in |v| < s^3 for all s <= s0", insideTest[cubHi, 4, 3]];
  ctrl["B5 E5&E6: the same inclusion test for |v| < s^5 (smaller than the cubic roots ~ s^4) fails", ! insideTest[cubHi, 4, 5]];
  ctrl["B5 E5&E6: the Rouche test for the quadratic (k = 1) on the circle |v| = s^2, where its second root ~ al2 ~ s^2 lies, fails", ! (D1lo > s0^2 + KD2)];
  chk["B5 E5&E6: t1 = al2 k6 q != 0 (|t1| >= al2lo k6lo (1 - q0) s^4 > 0 along the path), so the cubic's roots t1 y_d, t1 y_3 are nonzero and ordered as y_d, y_3",
   mp["al2lo"] mp["k6lo"] (1 - mp["q0"]) > 0];
  ctrl["B5 E5&E6: the same lower bound with |q - 1| <= 1 (q = 0 allowed) is not positive", ! (mp["al2lo"] mp["k6lo"] (1 - 1) > 0)];
  chk["B5 E5&E6: |y_d| >= (2 - e)/3 > (1 + 2e)/3 >= |y_3| (e = 3 max|ap| < 1/3): the five roots satisfy |v1| > s > |v2| > s^3 > |v3| = |v4| = |t1 y_d| > |v5| = |t1 y_3|; the double root is the pair of the 3rd and 4th roots in modulus, f3 = f4 (f_i = B1 v_i): the wall of alpha_5, multiplicity exactly 2",
   ok2];
  ctrl["B5 E5&E6: for the other branch b_- (double root t1 (1 - s')/3, simple root t1 (1 + 2 s')/3, c1qi-a A3) the same ordering test |double| > |simple| fails (lower bound 0 < upper bound (3 + 2e)/3)",
   ! (0 > (3 + 2 e3)/3)];
  results["E5&E6"] = Join[results["E5&E6"], <|"roots" -> <|"D1lo" -> D1lo, "D1hi" -> D1hi, "D2lo" -> D2lo, "KD2" -> KD2, "Kt1" -> mp["Kt1"], "e3" -> e3,
      "ydLo" -> (2 - e3)/3, "y3Hi" -> (1 + 2 e3)/3, "circles" -> "s, s^3 (quadratic factor)", "order" -> "|v1| > s > |v2| > s^3 > |v3| = |v4| > |v5|"|>|>]];

(* the value: rho - 1 = num/den, num = (1/lamS)(Q4 Q5^2 B2^2 S3 - B3^3 p q^3 bep) - B2^2 (1 + c), den = B2^2 (1 + c)  (c1qi-a A5) *)
e56Value[cc_, lamS_, nmax_, branch_ : "plus", nLev_ : 10] := Module[{st = results["E5&E6"], mp, rad, ka, gs, g, gM, U, B4, B3, B2, B1, iB3, iB2, iB1, k5, k6, al2, bG, lev,
    xs, levs = {}, S3, num, den, rhoM1, M3, K3, n3, bep},
   mp = st["map"]; rad = st["rad"]; ka = st["ka"];
   M3 = Rmaj[3, mp["udev"], {mp["Knu"], 8}]; n3 = spMin[M3]; K3 = rUp[spBound[M3, n3, s0]];
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 7}], {{ps, ka[[1]], 2}, {qs, ka[[2]], 2}, {aps, ka[[3]], 2}, {R3s, K3, n3}}];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   U = Table[gtmAdd[{sigLow[baseIdx[[j]], nmax], spTidy[sigHi[baseIdx[[j]], nmax]]}, g[vv[j]]], {j, 7}];
   {B4, B3, B2, B1} = U[[{3, 4, 5, 6}]];
   iB3 = gtmRecip[B3, gs, nmax, s0]; iB2 = gtmRecip[B2, gs, nmax, s0]; iB1 = gtmRecip[B1, gs, nmax, s0];
   al2 = gtmMulL[{g[Qv[7]], B2, iB1, iB1}, gs, nmax];
   k6 = gtmMulL[{g[Qv[6]], B3, B1, iB2, iB2}, gs, nmax];
   k5 = gtmMulL[{g[Qv[5]], B4, B2, iB3, iB3}, gs, nmax];
   (* b(a): b_+(a) = -4/27 + (2/3) a - (1/4) a^2 h(a), h = sum_{k=2}^{Kh} hCoef[k] a^(k-2) + tail, |tail| <= hCoef[Kh+1] |a|^(Kh-1)/(1 - 3|a|) (c1qi-a A4);
      Kh chosen so that the term (1/4) a^2 tail (order >= (Kh + 1) m_a) is pure remainder; b_- = (1/4) a^2 h(a) for the control *)
   bG[aG_] := Module[{Ma = gtmBound[aG, gs], ma, a0, Kh, hP, a2h, tailS},
     ma = spMin[Ma]; a0 = rUp[spAt[Ma, s0]];
     If[! (3 a0 < 1 && ma >= 1), Print["  b(a): |a| bound >= 1/3 or order < 1"]; Abort[]];
     Kh = Max[2, Ceiling[(nmax + 1)/ma] - 1];
     hP = Fold[gtmAdd, g[hCoef[2]], Table[gtmScal[gtmPow[aG, k - 2, gs, nmax], hCoef[k]], {k, 3, Kh}]];
     tailS = spScale[spPow[Ma, Kh + 1], hCoef[Kh + 1]/(1 - 3 a0)];          (* bound of |a^2 (h - sum_{k<=Kh})| *)
     a2h = gtmAdd[gtmMulL[{aG, aG, hP}, gs, nmax], {0, tailS}];             (* a^2 h(a) *)
     If[branch === "plus", gtmAdd[g[-4/27], gtmScal[aG, 2/3], gtmScal[a2h, -1/4]], gtmScal[a2h, 1/4]]];
   lev[{pG_, qG_, aG_}] := Module[{t1, D1, bp, pN, qN, aN, ip = gtmRecip[pG, gs, nmax, s0], iq = gtmRecip[qG, gs, nmax, s0], k66 = gM[k6, k6]},
     t1 = gtmMulL[{al2, k6, qG}, gs, nmax]; D1 = gtmAdd[g[1], gtmNeg[t1]]; bp = bG[aG];
     pN = gtmAdd[g[1], gtmNeg[gtmMulL[{D1, k6, qG}, gs, nmax]], gtmNeg[gtmMulL[{al2, k66, qG, qG, aG}, gs, nmax]]];
     qN = gM[gtmAdd[g[1], gtmNeg[gtmMulL[{D1, k6, qG, qG, aG}, gs, nmax]], gtmNeg[gtmMulL[{al2, k66, qG, qG, qG, bp}, gs, nmax]]], ip];
     aN = gtmAdd[gtmMulL[{k5, ip, iq, iq}, gs, nmax], gtmNeg[gtmMulL[{D1, k6, qG, bp, ip}, gs, nmax]]];
     {pN, qN, aN}];
   xs = {g[1 + ps], g[1 + qs], g[aps]};                               (* level 0: the polydisc symbols *)
   Do[xs = lev[xs]; AppendTo[levs, xs], {nLev}];                      (* levels 1..nLev: exact identities at the fixed point *)
   bep = bG[xs[[3]]];
   S3 = gtmAdd[{sigLow[3, nmax], spTidy[sigHi[3, nmax]]}, gtmNeg[g[R3s]]];
   num = gtmAdd[gtmScal[gtmAdd[gtmMulL[{g[Qv[4] Qv[5]^2], B2, B2, S3}, gs, nmax], gtmNeg[gtmMulL[{B3, B3, B3, xs[[1]], xs[[2]], xs[[2]], xs[[2]], bep}, gs, nmax]]], 1/lamS],
     gtmNeg[gtmMulL[{B2, B2, g[1 + cc]}, gs, nmax]]];
   den = gtmMulL[{B2, B2, g[1 + cc]}, gs, nmax];
   rhoM1 = gM[num, gtmRecip[den, gs, nmax, s0]];
   <|"num" -> num, "den" -> den, "rhoM1" -> rhoM1, "gs" -> gs, "K3" -> K3, "n3" -> n3, "levels" -> levs|>];

section["B6  E5&E6: the value (Step 4): exact cancellation below order 2 g = 4 and the bound"];
Module[{st = results["E5&E6"], vl, G, gs, low, ord, part4, pb, epsN, e0, Ep, K, lv, lowParts},
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, nmaxV];
  G = vl["rhoM1"]; gs = vl["gs"]; lv = vl["levels"];
  low = Expand[G[[1]]]; ord = gtmMinOrder[G, gs]; part4 = gtmOrderPart[G, gs, 4];
  Print["  |R_3| <= ", sci[vl["K3"]], " s^", vl["n3"], " at the fixed point;  (p, q, ap) exact parts of level ", Length[lv], ": ", InputForm[Expand[#[[1]]] & /@ Last[lv]]];
  Print["  aux symbols left in the exact parts, by level: ", Table[Intersection[Variables[Expand[#[[1]]] & /@ lv[[k]]], {ps, qs, aps}], {k, Length[lv]}]];
  Print["  rho - 1: exact part (orders <= ", nmaxV, ") = ", InputForm[low]];
  Print["           min order of the exact part ", ord, ";  min order of the remainder ", spMin[G[[2]]], ";  memory ", memMB[], " MB"];
  lowParts = Table[gtmOrderPart[G, gs, n], {n, 0, 4}];
  chk["B6 E5&E6: the exact part of rho - 1 up to order 4 is a polynomial in Q1..Q8 only", SubsetQ[QQ, Variables[Total[lowParts]]]];
  chk["B6 E5&E6: all terms of rho - 1 of s-order < 4 = 2 g_b cancel EXACTLY as polynomials in independent Q's (lambda* = 4/27 and c_b = -3 Q5/2 - 2 Q6/3 are right), and the remainder has order >= 4",
   ord >= 4 && spMin[G[[2]]] >= 4];
  chk["B6 E5&E6: the exact order-4 part of rho - 1 is 3 Q5^2/16 + 5 Q5 Q6/6 + Q6^2/27 - 2 Q6 Q7/3, the leading remainder of the corner table",
   Expand[part4 - (3 Qv[5]^2/16 + 5 Qv[5] Qv[6]/6 + Qv[6]^2/27 - 2 Qv[6] Qv[7]/3)] === 0];
  pb = pathBound[G, gs]; epsN = pb["bound"];
  Print["  along the path: |z_n| bounds by order (certified zU, numerical |z_n|, triangle): ", KeyValueMap[{#1, N[#2["zU"], 8], N[#2["zNum"], 8], N[#2["triangle"], 8]} &, pb["z"]]];
  chk["B6 E5&E6: the certified bounds zU_n satisfy zU_n^2 >= U_n >= |z_n|^2 (exact for the first inequality; numerical sanity for the second)",
   AllTrue[Values[pb["z"]], #["zU"]^2 >= #["U"] && #["zNum"] <= #["zU"] &]];
  ctrl["B6 E5&E6: a bound 10^-6 below the numerical |z_4| fails the exact test zU^2 >= U", ! ((pb["z"][4]["zNum"] - 10^-6)^2 >= pb["z"][4]["U"])];
  e0 = rUp[spAt[epsN, s0]];
  Ep = spScale[epsN, 1/(1 - e0)]; K = spBound[Ep, 4, s0];
  Print["  |rho - 1| <= epsBar(s), epsBar(s0) = ", sci[e0], ";  E_b(t0) = ", sci[spAt[Ep, s0]], ";  E_b(t) <= ", sci[K], " e^{-2 t} (t >= t0);  first coefficients of E_b: ",
   Table[{n, sci[Lookup[Ep, n, 0]]}, {n, 4, 10, 2}]];
  Print["    (12 digits) epsBar(s0) = ", N[e0, 12], ", E_b(t0) = ", N[spAt[Ep, s0], 12], ", K = ", N[K, 12]];
  chk["B6 E5&E6: epsBar(s0) < 1/2, E_b has non-negative rational coefficients and all exponents >= 4, and E_b(t0) < 10^-3", sizeTest[e0, Ep]];
  ctrl["B6 E5&E6: the same size test fails for 100 E_b", ! sizeTest[e0, spScale[Ep, 100]]];
  results["E5&E6"] = Join[results["E5&E6"], <|"Ep" -> Ep, "K" -> K, "epsBar0" -> e0, "rhoLow" -> low, "K3" -> vl["K3"], "n3" -> vl["n3"], "z" -> pb["z"]|>]];

(* ================================================================================================================ *)
section["B7  controls (each must FAIL the corresponding check)"];
Module[{vl, r, lowOK},
  lowOK[v_] := (gtmMinOrder[v["rhoM1"], v["gs"]] >= 4);
  vl = e45Value[-Qv[4] - Qv[5]/2, -1/4, 4];
  ctrl["B7 E4&E5: c = -Q4 - Q5/2 (wrong Q4 coefficient): the order-4 part of rho - 1 is not the table's leading remainder",
   Expand[gtmOrderPart[vl["rhoM1"], vl["gs"], 4] - (Qv[5]^2/16 - Qv[5] Qv[6]/2)] =!= 0];
  vl = e45Value[-2 Qv[4] - Qv[5], -1/4, 4];
  ctrl["B7 E4&E5: c = -2 Q4 - Q5 (wrong Q5 coefficient): terms of order < 4 do not cancel", ! lowOK[vl]];
  vl = e45Value[-2 Qv[4] - Qv[5]/2, 1/4, 4];
  ctrl["B7 E4&E5: lambda* = +1/4 (wrong sign): the order-0 term does not cancel", ! lowOK[vl]];
  vl = e45Value[-2 Qv[4] - Qv[5]/2, -1/4, 4, 1];
  ctrl["B7 E4&E5: with ONE substitution level only the exact part up to order 4 still contains the polydisc symbols (or fails to cancel)",
   ! (SubsetQ[QQ, Variables[Total[Table[gtmOrderPart[vl["rhoM1"], vl["gs"], n], {n, 0, 4}]]]] && lowOK[vl])];
  r = e45Check[results["E4&E5"]["rad"], results["E4&E5"]["kx"] {1, 1/4, 1}];
  ctrl["B7 E4&E5: the polydisc with |x3 - 1| <= (Kx3/4) s^2 (radius too small) is NOT mapped into itself", ! r["ok"]];
  r = e45Check[results["E4&E5"]["rad"], results["E4&E5"]["kx"] {1, 1, 1/4}];
  ctrl["B7 E4&E5: the polydisc with |y1 - 1| <= (Ky1/4) s^2 is NOT mapped into itself", ! r["ok"]];
  r = e45Check[results["E4&E5"]["rad"], results["E4&E5"]["kx"] {1/4, 1, 1}];
  ctrl["B7 E4&E5: the polydisc with |x2 - 1| <= (Kx2/4) s^4 is NOT mapped into itself", ! r["ok"]];
  r = e45Check[ReplacePart[results["E4&E5"]["rad"], 4 -> {results["E4&E5"]["rad"][[4, 1]]/4, results["E4&E5"]["rad"][[4, 2]]}], results["E4&E5"]["kx"]];
  ctrl["B7 E4&E5: the polydisc with the B3-radius divided by 4 is NOT mapped into itself", ! r["ok"]];
  vl = e56Value[-Qv[5] - 2 Qv[6]/3, 4/27, 4];
  ctrl["B7 E5&E6: c = -Q5 - 2 Q6/3 (wrong Q5 coefficient): terms of order < 4 do not cancel", ! lowOK[vl]];
  vl = e56Value[-3 Qv[5]/2 - Qv[6]/3, 4/27, 4];
  ctrl["B7 E5&E6: c = -3 Q5/2 - Q6/3 (wrong Q6 coefficient): terms of order < 4 do not cancel", ! lowOK[vl]];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, -4/27, 4];
  ctrl["B7 E5&E6: lambda* = -4/27 (wrong sign): the order-0 term does not cancel", ! lowOK[vl]];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, 4, "minus"];
  ctrl["B7 E5&E6: the wrong branch b_- in the wall map: the order-0 term does not cancel", ! lowOK[vl]];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, 4, "plus", 1];
  ctrl["B7 E5&E6: with ONE substitution level only the exact part up to order 4 still contains the polydisc symbols (or fails to cancel)",
   ! (SubsetQ[QQ, Variables[Total[Table[gtmOrderPart[vl["rhoM1"], vl["gs"], n], {n, 0, 4}]]]] && lowOK[vl])];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["ka"], "minus"];
  ctrl["B7 E5&E6: the wall map with b_- does NOT pass the self-map check (|b_-(ap)| has no positive lower bound: nu unbounded)", ! r["ok"]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["ka"] {1/4, 1, 1}];
  ctrl["B7 E5&E6: the polydisc with |p - 1| <= (Kp/4) s^2 (radius too small) is NOT mapped into itself", ! r["ok"]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["ka"] {1, 1/4, 1}];
  ctrl["B7 E5&E6: the polydisc with |q - 1| <= (Kq/4) s^2 is NOT mapped into itself", ! r["ok"]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["ka"] {1, 1, 1/4}];
  ctrl["B7 E5&E6: the polydisc with |ap| <= (Kap/4) s^2 is NOT mapped into itself", ! r["ok"]];
  r = e56Check[ReplacePart[results["E5&E6"]["rad"], 5 -> {results["E5&E6"]["rad"][[5, 1]]/4, results["E5&E6"]["rad"][[5, 2]]}], results["E5&E6"]["ka"]];
  ctrl["B7 E5&E6: the polydisc with the B2-radius divided by 4 is NOT mapped into itself", ! r["ok"]]];

(* ================================================================================================================ *)
section["B8  the compact enclosure polynomials and the output files"];
compactE[Ep_, nKeep_] := Module[{rU, lo, hi, tailN, tailK, comp},
   rU[x_] := Ceiling[x 10^12]/10^12;
   lo = KeySelect[Ep, # <= nKeep &]; hi = KeySelect[Ep, # > nKeep &];
   tailN = spMin[hi]; tailK = If[Length[hi] == 0, 0, spBound[hi, tailN, s0]];
   comp = Merge[{Map[rU, lo], If[Length[hi] == 0, <||>, <|tailN -> rU[tailK]|>]}, Total];
   <|"comp" -> comp, "tailN" -> tailN, "tailK" -> tailK, "lo" -> lo, "hi" -> hi|>];
cornerSpec = <|
   "E4&E5" -> <|"label" -> "5", "file" -> "enc-E4E5.m", "gb" -> 2, "cb" -> -2 Qv[4] - Qv[5]/2, "lamstar" -> -1/4, "logLamStarCan" -> I Pi - Log[4],
     "level" -> 201, "phaseOverPi" -> -19/2, "Mp" -> Qv[4], "model" -> "A1",
     "pair" -> "f4 = f5 (the two smallest roots of the quintic arm polynomial), wall of alpha_4", "remLead" -> Qv[5]^2/16 - Qv[5] Qv[6]/2,
     "aux" -> {{"x2 - 1", 4}, {"x3 - 1", 2}, {"y1 - 1", 2}}, "auxKey" -> "kx"|>,
   "E5&E6" -> <|"label" -> "4", "file" -> "enc-E5E6.m", "gb" -> 2, "cb" -> -3 Qv[5]/2 - 2 Qv[6]/3, "lamstar" -> 4/27, "logLamStarCan" -> Log[4/27],
     "level" -> 203, "phaseOverPi" -> -289/30, "Mp" -> Qv[4] Qv[5]^2, "model" -> "A2",
     "pair" -> "f3 = f4 (the 3rd and 4th roots in modulus; the A2 triple f3, f4, f5 with f5 the smallest), wall of alpha_5",
     "remLead" -> 3 Qv[5]^2/16 + 5 Qv[5] Qv[6]/6 + Qv[6]^2/27 - 2 Qv[6] Qv[7]/3, "aux" -> {{"p - 1", 2}, {"q - 1", 2}, {"ap", 2}}, "auxKey" -> "ka"|>|>;
QalongPath = Table[Qv[k] -> Exp[Pi I marks[[k]]/60] Exp[-dd[[k]] Global`t], {k, 8}];
Print["  corner  label  g_b  K_b (E_b <= K_b e^{-2 t}, t >= t0)   E_b(t0)       E_b(6)        E_b(8)        E_b(10)       [compact form]"];
Do[Module[{res = results[cn], sp = cornerSpec[cn], ce, comp, dom, Ecomp, ell1, polyd, encA, Kc, sz, cbar},
   ce = compactE[res["Ep"], 2 sp["gb"] + 6]; comp = ce["comp"];
   dom = AllTrue[Keys[ce["lo"]], comp[#] >= ce["lo"][#] &] && (Length[ce["hi"]] == 0 || (comp[ce["tailN"]] >= ce["tailK"] && spMin[ce["hi"]] >= ce["tailN"])) && spMin[comp] >= 2 sp["gb"] && spOK[comp];
   chk["B8 " <> cn <> ": the compact E_b (orders <= 2 g_b + 6 rounded up to 10^-12, the tail bounded by monotonicity by one monomial) dominates the full E_b on (0, s0], with exponents >= 2 g_b", dom];
   Module[{lo1 = First[Keys[ce["lo"]]], compW},
    compW = ReplacePart[comp, Key[lo1] -> Floor[ce["lo"][lo1] 10^12]/10^12 - 10^-12];
    ctrl["B8 " <> cn <> ": the dominance test detects a compact form whose leading coefficient is rounded DOWN", ! AllTrue[Keys[ce["lo"]], compW[#] >= ce["lo"][#] &]]];
   Kc = spBound[comp, 2 sp["gb"], s0];
   Print["  ", StringPadRight[cn, 7], StringPadRight[sp["label"], 6], sp["gb"], "    ", sci[Kc], "                          ", sci[spAt[comp, s0]], "   ", sci[spAt[comp, Exp[-3]]], "   ",
    sci[spAt[comp, Exp[-4]]], "   ", sci[spAt[comp, Exp[-5]]]];
   chk["B8 " <> cn <> ": E_b(t0) < 10^-3 for the compact form, and E_b(t) <= E_b(t0) for t >= t0 (non-negative coefficients)", spAt[comp, s0] < 10^-3 && spOK[comp]];
   Ecomp = spToPoly[comp, Global`s];
   ell1 = sp["level"] Global`t + I sp["phaseOverPi"] Pi + sp["logLamStarCan"] + Log[1 + (sp["cb"] /. QalongPath)];
   polyd = Join[Table[{"v[" <> ToString[baseSyms[[j]], InputForm] <> "] = base - sigma", res["rad"][[j, 1]], res["rad"][[j, 2]]}, {j, 7}],
     Table[{sp["aux"][[k, 1]], res[sp["auxKey"]][[k]], sp["aux"][[k, 2]]}, {k, 3}]];
   cbar = rUp[spAt[majPoly[sp["cb"], Qbnd], s0]];
   encA = <|"corner" -> cn, "label" -> sp["label"], "t0" -> t0, "s0" -> s0, "Epoly" -> Ecomp, "gb" -> sp["gb"], "cb" -> sp["cb"], "lamstar" -> sp["lamstar"],
     "ell1" -> ell1, "polydisc" -> polyd,
     "scripts" -> Join[shaList, <|"run" -> "c1qi-b.wls " <> ToString[t0] <> " (logs/c1qi-b-t" <> ToString[t0] <> ".log)"|>], "inputs" -> inShaList,
     "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent c1-quint (E8 stage C1, workflow lr8c1, 15 Oct 2026). For every t >= t0 (s = e^{-t/2} <= s0, s0 > e^{-t0/2} certified): the wall map of the corner " <>
       "(LR8/a1 a1-corner-lib.wl, re-derived in c1qi-a) has a fixed point in the polydisc (radii K s^n, see polydisc: {unknown, K, n}; Brouwer), which gives a root u_b(t) of D(.; t) " <>
       "(X' on the wall " <> sp["pair"] <> ", by Rouche and the explicit double root, c1qi-b B2/B5), and rho_b := u_b/(kappa_p lambda*_p (1 + c_b)) satisfies " <>
       "|Log rho_b| <= Epoly(s) (principal Log), i.e. u_b lies in exp(ell1(t) + closed disc(0, Epoly)). kappa_p = e^{<varpi_p, X>}, <varpi_p, X(t)> = level t + i pi phaseOverPi exactly; " <>
       "ell1(t) = level t + i pi phaseOverPi + log lambda*_can + Log(1 + c_b(t)) with Q_k = e^{pi i marks_k/60} e^{-d_k t} (QalongPath). Epoly is the compact rounded-up form " <>
       "(dominance of the full exact majorant checked in c1qi-b B8); K: Epoly(s) <= K s^(2 g_b) on (0, s0]. Exact rational arithmetic in every proof step (the leading coefficients " <>
       "along the path by certified rational enclosures of pi and cos); c_b certified by exact cancellation of all orders < 2 g_b in general Q and by the exact order-2g_b part (= remLead). " <>
       "HYPOTHESES (inputs, not proved here): H1 the Levi identities S_i = s_i + R_i (LR8/a1 EXACT for i != 3; S_3 is the Stanage task of c1-pre: until it is run this file is " <>
       "conditional on S_3), H2 the conversion of base solutions + arm roots into fibre points (LR8/a1, E7 c1-quart Step 1), H3 Lemma 0 (characters = orbit sums; LR8/a1 F0), " <>
       "H4 Lambda is a root of D(.; t) iff the fibre over Lambda meets a reflection wall. The count of all roots, the disjointness of the nine sets and the lifts N_b are not part of this file.",
     "K" -> Kc, "Et0" -> spAt[comp, s0], "level" -> sp["level"], "phaseOverPi" -> sp["phaseOverPi"], "logLamStarCan" -> sp["logLamStarCan"], "Mp" -> sp["Mp"], "model" -> sp["model"],
     "collidingPair" -> sp["pair"], "remLead" -> sp["remLead"], "QalongPath" -> QalongPath, "epsBar0" -> res["epsBar0"],
     "rootScales" -> res["roots"], "EpolyFullTerms" -> Length[res["Ep"]], "EpolyFull" -> spToPoly[res["Ep"], Global`s], "nmax" -> nmaxV, "rhoExactPart" -> res["rhoLow"],
     "rhoExactPartNote" -> "the exact part (path orders <= nmax, general Q) of the graded Taylor model of rho_b - 1 at the fixed point; everything else is in the majorant",
     "leadZ" -> KeyValueMap[{#1, #2["zU"]} &, res["z"]],
     "cbarS0" -> cbar, "cbarNote" -> "|c_b(t)| <= cbarS0 for t >= t0 (majorant |Q_k| = s^(2 d_k) at s0), hence |Log(1 + c_b)| <= cbarS0/(1 - cbarS0)"|>;
   sz = ByteCount[encA];
   Print["    ", cn, ": ByteCount of the record ", sz, ";  full E_b has ", Length[res["Ep"]], " terms (orders ", spMin[res["Ep"]], "..", Max[Keys[res["Ep"]]], ");  cbar(s0) = ", sci[cbar],
    ";  Epoly = ", InputForm[N[Ecomp, 12]]];
   If[writeOut, Global`pkgPut[encA, FileNameJoin[{rootDir, "data", sp["file"]}]]; Print["    written data/", sp["file"], "  sha256 ", sha[FileNameJoin[{rootDir, "data", sp["file"]}]]]];
   results[cn] = Join[res, <|"comp" -> comp, "Kc" -> Kc|>]], {cn, {"E4&E5", "E5&E6"}}];
summaryExit[];
