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
(* vatt-global.wls -- agent v-att (lr8c1, E8 stage C1, adversarial round 1): an INDEPENDENT re-implementation of the global checks on the NINE
   FINAL corner files (pinned by sha256 to the files the agents wrote and that v-att regenerated byte for byte from unchanged copies).
   Nothing here reuses the agents' libraries (c1pre8-lib.wl, ...): the log bounds, the cos bound and the s0 certificate use other formulas.
   G0  inputs: the nine corner files, the corner table, the group data, the exact coefficient file (all sha256-pinned).
   G1  per file [EXACT]: corner, t0 = 5, s0 = 41043/500000 with an own certificate; Epoly (non-negative rationals, exponents >= 2 g_p of the
       table); gb, lamstar, cb = the table; the table's level and phase recomputed from varpi, d, marks; exp(log lambda*_can) = lambda*; the file's
       ell1 = L t + i pi phi + log lambda*_can + Log(1 + c(t)) along the path (exact Simplify; else NUM at 60 digits, reported as such); the
       recorded input sha256 of the file include the eight Levi files, the group data and the corner table of LR8/a1.
   G2  Step 5 [EXACT]: all 35 pairs on different levels with SIGNED certified log bounds (artanh series with an explicit tail) and the files'
       Ebar = Epoly(s0); the C pair with an own cos(pi/20) lower bound (alternating Taylor sum at an upper bound of pi/20, pi by Euler's
       arctan formula); the lift constant Ebar < 3 < pi.
   G3  [NUM, not a proof] the nine roots of D(.; t) from the certified tracker's EXACT coefficient file at t = 5, 21/4, 6, 8, 12: each D_b(t)
       contains exactly one root (mod 2 pi i), a bijection; the containment ratio |theta|/E_b and the distance to the other sets.
   G4  the selection hazard of steps156-d: other enc-*.m files in the agents' data/ folders.
   Controls (each must FAIL): s0 - 2/10^6; a false log bound; E4&E5 moved to level 200; the C pair
   reversed; cos(pi/20) > 98769/100000; a level shifted by 1 in the ell1 comparison; the E_b of the sharpest NUM case halved; the C- and C+ ell1
   swapped in the root assignment. *)
$HistoryLength = 0;
here = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
vatt = StringReplace[here, RegularExpression["/scripts/?$"] -> ""];
lr8c1 = StringReplace[vatt, RegularExpression["/v-att$"] -> ""];
proj = Global`pkgVProj;
nP = 0; nF = 0; nC = 0; nCs = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctl[l_, det_] := Module[{ok = TrueQ[det]}, nC++; If[ok, nCs++; nP++, nF++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0 = AbsoluteTime[]; tm[] := ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s";
sec[x_] := (Print[""]; Print["=== ", x, "   [", tm[], "]"]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[Abs[x], 20], 6, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
Print["vatt-global.wls  ", DateString[], "  ", $Version];

(* ------------------------------------------------------------------ G0 ------------------------------------------------------------------ *)
sec["G0  inputs (sha256-pinned)"];
names = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
files = <|"C-" -> "c1-node/data/enc-Cminus.m", "C+" -> "c1-node/data/enc-Cplus.m", "E2&E1" -> "c1-cub/data/enc-E2E1.m", "p1" -> "c1-cub/data/enc-p1.m",
   "p8" -> "c1-cub/data/enc-p8.m", "E4&E5" -> "c1-quint/data/enc-E4E5.m", "E5&E6" -> "c1-quint/data/enc-E5E6.m", "E6&E7" -> "c1-a3/data/enc-E6E7.m",
   "p7" -> "c1-a4/data/enc-p7.m"|>;
pins = <|"C-" -> "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c", "C+" -> "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33",
   "E2&E1" -> "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143", "p1" -> "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7",
   "p8" -> "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291", "E4&E5" -> "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683",
   "E5&E6" -> "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5", "E6&E7" -> "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304",
   "p7" -> "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"|>;
cornFile = proj <> "/work/route2e8/lr8/a1/e8-corners.m"; cornSha = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
gdFile = proj <> "/scripts/data/e8/e8-group-data.m"; gdSha = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
coefFile = proj <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/data/e8-coef.m"; coefSha = "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1";
leviShas = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
chk["G0: the nine corner files have the pinned sha256 (= the files v-att regenerated byte for byte from unchanged script copies)",
  AllTrue[names, sha[lr8c1 <> "/" <> files[#]] === pins[#] &]];
chk["G0: corner table 05571af1.., group data 4a106673.., exact coefficient file 6d98e6c6..", sha[cornFile] === cornSha && sha[gdFile] === gdSha && sha[coefFile] === coefSha];
enc = Association[Table[p -> Global`pkgGet[lr8c1 <> "/" <> files[p]], {p, names}]];
(* the files store ell1 either as a Function of t (node, cub, a3, a4) or as an EXPRESSION in Global`t (quint): both are read here *)
ellFormat = Association[Table[p -> If[Head[enc[p]["ell1"]] === Function, "Function", "expression in t"], {p, names}]];
ellFn[p_] := If[Head[enc[p]["ell1"]] === Function, enc[p]["ell1"], Function[{tv}, Evaluate[enc[p]["ell1"] /. Global`t -> tv]]];
Print["  ell1 storage format: ", ellFormat];
corn = Global`pkgGet[cornFile]["corners"];
gd = Global`pkgGet[gdFile]; marks = "marks" /. gd;
dd = {2, 1, 1, 2, 1, 1, 1, 3};
chk["G0: the group data marks are (2,4,6,5,4,3,2,3) (the highest root; the path phases <alpha_k, xi> = -2 pi i marks_k/120)", marks === {2, 4, 6, 5, 4, 3, 2, 3}];
s0 = 41043/500000;
expLow[x_, n_] := Sum[x^k/k!, {k, 0, n}];       (* x >= 0: a lower bound of e^x (positive terms) *)
chk["G0: s0 = 41043/500000 > e^{-5/2}: sum_{k<=40} (5/2)^k/k! > 1/s0 (positive terms: a lower bound of e^{5/2})", expLow[5/2, 40] > 1/s0];
ctl["G0: s0 - 2/10^6 is NOT certified by the same test", ! (expLow[5/2, 40] > 1/(s0 - 2/10^6)) && ! (expLow[5/2, 400] > 1/(s0 - 2/10^6))];

(* ------------------------------------------------------------------ G1 ------------------------------------------------------------------ *)
sec["G1  the nine files against the corner table (exact)"];
pathRules[tt_] := Join[Table[Qv[k] -> Exp[I Pi marks[[k]]/60] Exp[-dd[[k]] tt], {k, 8}], {Global`r -> Exp[I Pi/20] Exp[-tt/2]}];
epOf[p_] := Module[{e = enc[p]["Epoly"]}, e];
okE = <||>; Ebar = <||>; ell1Exp = <||>;
Do[Module[{a = enc[p], tr = corn[p], g, L, phi, Ep, sv, cr, ell1e, dif, exactOK, numOK, txt},
   g = tr["g"]; L = tr["varpi"] . dd; phi = -(tr["varpi"] . marks)/60;
   Ep = a["Epoly"]; sv = Global`s;
   cr = If[PolynomialQ[Ep, sv], CoefficientRules[Ep, {sv}], {}];
   chk["G1 " <> p <> ": corner key, t0 = 5, s0 = 41043/500000", a["corner"] === p && a["t0"] === 5 && a["s0"] === s0];
   chk["G1 " <> p <> ": Epoly is a polynomial in s with non-negative rational coefficients, all exponents >= 2 g_p = " <> ToString[2 g] <> " (g from the table)",
    cr =!= {} && AllTrue[cr, (Head[#[[2]]] === Rational || IntegerQ[#[[2]]]) && #[[2]] >= 0 && #[[1, 1]] >= 2 g &] && Complement[Variables[Ep], {sv}] === {}];
   chk["G1 " <> p <> ": gb, lamstar, cb equal the table's g, lambdaStar, c", a["gb"] === g && Expand[a["lamstar"] - tr["lambdaStar"]] === 0 && Expand[a["cb"] - tr["c"]] === 0];
   chk["G1 " <> p <> ": the table's level and phase recomputed from varpi = " <> ToString[tr["varpi"]] <> ": L = varpi.d = " <> ToString[L] <> ", phaseOverPi = -varpi.marks/60 = " <> ToString[phi, InputForm],
    tr["level"] === L && tr["phaseOverPi"] === phi];
   chk["G1 " <> p <> ": exp(log lambda*_can) = lambda* exactly (" <> ToString[InputForm[tr["logLambdaStarCanonical"]]] <> ")",
    Simplify[PowerExpand[Exp[tr["logLambdaStarCanonical"]]] - tr["lambdaStar"]] === 0];
   ell1e = Function[{tv}, Evaluate[L tv + I Pi phi + (tr["logLambdaStarCanonical"] /. pathRules[tv]) + Log[1 + (tr["c"] /. pathRules[tv])]]];
   ell1Exp[p] = ell1e;
   dif = Quiet[Simplify[ellFn[p][tvv] - ell1e[tvv], tvv > 0]];
   exactOK = (dif === 0);
   numOK = If[exactOK, True, AllTrue[{5, 7, 31/3, 20, 60}, Abs[N[ellFn[p][#] - ell1e[#], 70]] < 10^-60 &]];
   chk["G1 " <> p <> ": the file's ell1(t) = L t + i pi phi + log lambda*_can + Log(1 + c(t)) along the path " <> If[exactOK, "[EXACT: Simplify of the difference is 0]",
      "[NUM: |difference| < 10^-60 at t = 5, 7, 31/3, 20, 60 (exact Simplify did not return 0)]"], exactOK || numOK];
   txt = ToString[InputForm[a]];
   chk["G1 " <> p <> ": the file records the sha256 of the eight Levi files of LR8/a1, the group data and the corner table", AllTrue[Join[leviShas, {gdSha, cornSha}], StringContainsQ[txt, #] &]];
   chk["G1 " <> p <> ": status CERTIFIED-LOCAL", a["status"] === "CERTIFIED-LOCAL"];
   Ebar[p] = Ep /. sv -> s0;
   Print["    ", StringPadRight[p, 6], " label ", StringPadRight[ToString[a["label"]], 3], " level ", L, "  E_b(5) = ", sci[Ebar[p]], "   Epoly = ", InputForm[N[Ep, 8]]]], {p, names}];
ctl["G1: the ell1 comparison detects a level shifted by 1 (E4&E5 compared with 202 t + ...)",
  ! (Abs[N[ellFn["E4&E5"][7] - (ell1Exp["E4&E5"][7] + 7), 40]] < 10^-30)];

(* ------------------------------------------------------------------ G2 ------------------------------------------------------------------ *)
sec["G2  Step 5 (exact): all 35 pairs on different levels and the C pair"];
(* signed bounds of log y, y > 0 rational: log y = 2 artanh z, z = (y - 1)/(y + 1), |z| < 1; P_N = 2 sum_{k<=N} z^(2k+1)/(2k+1),
   |log y - P_N| <= 2 |z|^(2N+3)/((2N+3)(1 - z^2)) *)
logBounds[y_, n_ : 400] := If[y == 1, {0, 0}, Module[{z = (y - 1)/(y + 1), P, R}, P = 2 Sum[z^(2 k + 1)/(2 k + 1), {k, 0, n}];
    R = 2 Abs[z]^(2 n + 3)/((2 n + 3) (1 - z^2)); {P - R, P + R}]];
absLam0[p_] := Abs[corn[p]["lambdaStar"] /. Global`r -> 0];
isC[p_] := MemberQ[{"C-", "C+"}, p];
cbarAt[p_, sv_] := Module[{cr = CoefficientRules[corn[p]["c"], Join[{Global`r}, Array[Qv, 8]]]},
   Total[Abs[#[[2]]] sv^(#[[1]] . Join[{1}, 2 dd]) & /@ cr]];
delta[p_] := Module[{cb = cbarAt[p, s0]}, cb/(1 - cb) + If[isC[p], 2 s0/(1 - s0), 0]];
chk["G2: cbar_p(s0) < 1/2 for every corner (principal Log(1 + c_p); |Re Log(1 + z)| <= |z|/(1 - |z|))", AllTrue[names, cbarAt[#, s0] < 1/2 &]];
lb = Association[Table[p -> logBounds[absLam0[p]], {p, names}]];
chk["G2: the signed log bounds enclose log|lambda*_p| (lo <= hi, width < 10^-30; numerical sanity: N[log] inside)",
  AllTrue[names, lb[#][[1]] <= lb[#][[2]] && lb[#][[2]] - lb[#][[1]] < 10^-30 && lb[#][[1]] <= N[Log[absLam0[#]], 50] <= lb[#][[2]] &]];
ctl["G2: a false log bound (log 4 < 138/100) is rejected by the same enclosure", ! (logBounds[4][[2]] < 138/100) && logBounds[4][[1]] > 138/100];
pairs = Flatten[Table[If[i < j && Sort[{names[[i]], names[[j]]}] =!= Sort[{"C-", "C+"}],
     Module[{a = names[[i]], b = names[[j]]},
      If[corn[a]["level"] > corn[b]["level"], {a, b} = {b, a}];
      {<|"a" -> a, "b" -> b, "La" -> corn[a]["level"], "Lb" -> corn[b]["level"],
        "m" -> (corn[b]["level"] - corn[a]["level"]) 5 + lb[b][[1]] - lb[a][[2]] - delta[a] - delta[b] - Ebar[a] - Ebar[b]|>}], {}], {i, 9}, {j, 9}], 2];
chk["G2: 35 pairs, all on different levels", Length[pairs] == 35 && AllTrue[pairs, #["La"] < #["Lb"] &]];
Do[Print["    ", StringPadRight[pr["a"] <> " (" <> ToString[pr["La"]] <> ") - " <> pr["b"] <> " (" <> ToString[pr["Lb"]] <> ")", 28], "  min_{t>=5} [Re ell1_b - E_b - (Re ell1_a + E_a)] >= ", N[pr["m"], 10]],
  {pr, Take[SortBy[pairs, #["m"] &], 8]}];
chk["G2: for every pair on different levels and every t >= 5: min log|D_b(t)| - max log|D_a(t)| >= (L_b - L_a) t0 + lo log|lam*_b| - hi log|lam*_a| - delta_a(s0) - delta_b(s0) - Ebar_a - Ebar_b > 0 (the left side increases in t: L_b > L_a, delta and E_p increase in s)",
  AllTrue[pairs, #["m"] > 0 &]];
pmin = First[MinimalBy[pairs, #["m"] &]];
Print["  smallest margin ", N[pmin["m"], 12], " (", pmin["a"], " - ", pmin["b"], ")"];
Module[{bad = pairs, lev2},
  lev2 = corn; lev2[["E4&E5", "level"]] = 200;
  bad = Select[Flatten[Table[If[i < j && Sort[{names[[i]], names[[j]]}] =!= Sort[{"C-", "C+"}], Module[{a = names[[i]], b = names[[j]]},
        If[lev2[a]["level"] > lev2[b]["level"], {a, b} = {b, a}];
        {(lev2[b]["level"] - lev2[a]["level"]) 5 + lb[b][[1]] - lb[a][[2]] - delta[a] - delta[b] - Ebar[a] - Ebar[b]}], {}], {i, 9}, {j, 9}]], # <= 0 &];
  ctl["G2: E4&E5 moved to level 200 (= E2&E1's) makes a margin non-positive", Length[bad] > 0]];
(* the C pair: Re(ell1_1 - ell1_6) = 4 Re artanh r + Re(Log(1 + r y1) - Log(1 - r y1)), labels 1 = C+, 6 = C- *)
piHiE = 4 (Sum[(-1)^k (1/2)^(2 k + 1)/(2 k + 1), {k, 0, 30}] + Sum[(-1)^k (1/3)^(2 k + 1)/(2 k + 1), {k, 0, 30}]);   (* Euler pi/4 = atan(1/2) + atan(1/3); last terms + *)
piLoE = 4 (Sum[(-1)^k (1/2)^(2 k + 1)/(2 k + 1), {k, 0, 31}] + Sum[(-1)^k (1/3)^(2 k + 1)/(2 k + 1), {k, 0, 31}]);   (* last terms - *)
chk["G2: Euler's pi enclosure piLo < pi < piHi (alternating arctan sums with decreasing terms), width < 10^-15 (numerical sanity: N[Pi] inside)",
  piLoE < piHiE && piHiE - piLoE < 10^-15 && piLoE < N[Pi, 40] < piHiE];
cosLo = Module[{x = piHiE/20}, 1 - x^2/2 + x^4/24 - x^6/720 + x^8/40320 - x^10/3628800];   (* alternating, decreasing terms (x < 1), last term -: <= cos x <= cos(pi/20) *)
cosUp = Module[{x = piLoE/20}, 1 - x^2/2 + x^4/24 - x^6/720 + x^8/40320];                 (* last term +: >= cos x >= cos(pi/20) *)
chk["G2: cos(pi/20) in [cosLo, cosUp] (alternating Taylor sums at piHi/20 and piLo/20; cos decreasing on (0, pi)); cosLo > 98768/100000", cosLo <= cosUp && cosLo > 98768/100000 && cosLo <= N[Cos[Pi/20], 40] <= cosUp];
ctl["G2: the false bound cos(pi/20) > 98769/100000 is rejected (cosUp < 98769/100000)", cosUp < 98769/100000];
Module[{cb0 = s0 (s0^2 + s0^4 + s0^6), Bfun, B0, Brev},
  Bfun[sg_] := sg (4 cosLo - (4/3) s0^2/(1 - s0^2) - 2 (s0^2 + s0^4 + s0^6)/(1 - cb0)) - (Ebar["C+"] + Ebar["C-"])/s0;
  B0 = Bfun[1];
  Print["  C pair: (Re(ell1_1 - ell1_6) - E_1 - E_6)/s >= ", N[B0, 10], " for all t >= 5 (each subtracted term non-decreasing in s; E_b/s has exponents >= 4)"];
  chk["G2: the C pair (labels 1 = C+, 6 = C-, level 199) is separated: Re(ell1_1 - ell1_6) - E_1 - E_6 >= B0 s > 0 for all t >= 5 (real parts: all 2 pi i lifts)", B0 > 0 && B0 >= 392/100];
  ctl["G2: the reversed C pair (Re(ell1_6 - ell1_1) as a lower bound) fails", ! (Bfun[-1] > 0)]];
chk["G2: lift constant: Ebar_p < 3 < pi for every corner (3 < piLo)", AllTrue[names, Ebar[#] < 3 &] && 3 < piLoE];
chk["G2: the design target Ebar_p < 10^-3 holds for every corner", AllTrue[names, Ebar[#] < 10^-3 &]];

(* ------------------------------------------------------------------ G3 ------------------------------------------------------------------ *)
sec["G3  [NUM, not a proof] the nine roots of D(.; t) from the exact coefficient file against the nine final sets"];
cdat = Global`pkgGet[coefFile]; Km = cdat["K"]; coords = cdat["coords"];
chk["G3: the coefficient file has K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0)", Km === {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0}];
prec = 420;
zp = N[Exp[2 Pi I Range[0, 31]/120], prec];
bmk = Table[coords[[m + 1]] . zp, {m, 0, 9}];
worst = <||>; minOther = <||>;
assign[tv_, ellF_] := Module[{q = N[Exp[tv], prec], am, cs, xs, lr, mat},
   am = Table[Total[bmk[[m + 1]] q^Range[-Km[[m + 1]], Km[[m + 1]]]], {m, 0, 9}];
   cs = Table[am[[m + 1]] q^(203 m), {m, 0, 9}];
   xs = xx /. NSolve[Sum[cs[[m + 1]] xx^m, {m, 0, 9}] == 0, xx, WorkingPrecision -> 300];
   lr = Log[xs] + 203 tv;
   mat = Table[Module[{z = lr[[j]] - N[ellF[p][tv], 120]}, Re[z] + I (Im[z] - 2 Pi Round[Im[z]/(2 Pi)])], {j, 9}, {p, names}];
   <|"am9" -> am[[10]], "lr" -> lr, "d" -> mat|>];
tList = {5, 21/4, 6, 8, 12};
ellFile = Association[Table[p -> ellFn[p], {p, names}]];
Do[Module[{as = assign[tv, ellFile], d, Et, inside, okBij, ratios},
   d = as["d"]; Et = Table[N[enc[p]["Epoly"] /. Global`s -> Exp[-tv/2], 40], {p, names}];
   inside = Table[Boole[Abs[d[[j, k]]] <= Et[[k]]], {j, 9}, {k, 9}];
   okBij = AllTrue[Total[inside], # == 1 &] && AllTrue[Total[inside, {2}], # == 1 &];
   ratios = Table[Min[Abs[d[[All, k]]]]/Et[[k]], {k, 9}];
   Do[worst[{names[[k]], tv}] = ratios[[k]];
    minOther[{names[[k]], tv}] = Module[{j0 = First[Ordering[Abs[d[[All, k]]], 1]]}, Min[Abs[Re[Delete[d[[All, k]], j0]]]]], {k, 9}];
   Print["  t = ", tv, ": a_9 = ", N[as["am9"], 10], ";  |theta|/E_b (", StringRiffle[names, ", "], ") = ", NumberForm[N[ratios, 6], 6]];
   Print["          nearest other root (|Re log - Re ell1_b|): ", NumberForm[N[Table[minOther[{p, tv}], {p, names}], 6], 6]];
   chk["G3 t = " <> ToString[tv, InputForm] <> ": every final set D_b(t) contains exactly one root of D(.; t) (mod 2 pi i) and every root lies in exactly one set (NUM)", okBij]],
  {tv, tList}];
Module[{key = First[MaximalBy[Keys[worst], worst[#] &]], p, tv, as, d, Et},
  {p, tv} = key;
  Print["  sharpest case: ", p, " at t = ", tv, ", |theta|/E_b = ", N[worst[key], 10]];
  as = assign[tv, ellFile]; d = as["d"]; Et = N[enc[p]["Epoly"] /. Global`s -> Exp[-tv/2], 40]/2;
  ctl["G3: with E_b halved for the sharpest case (" <> p <> ", t = " <> ToString[tv, InputForm] <> ") its set contains no root",
   Count[Abs[d[[All, First[Flatten[Position[names, p]]]]]], x_ /; x <= Et] == 0]];
Module[{sw = ellFile, as, d, Et, inside},
  sw["C-"] = ellFile["C+"];   (* run 2 had swapped BOTH centres, which only exchanges the roots of the two sets: an ill-posed control (my error) *)
  as = assign[5, sw]; d = as["d"]; Et = Table[N[enc[p]["Epoly"] /. Global`s -> Exp[-5/2], 40], {p, names}];
  inside = Table[Boole[Abs[d[[j, k]]] <= Et[[k]]], {j, 9}, {k, 9}];
  ctl["G3: with the C- centre replaced by the C+ ell1 (E_b kept) the bijection test fails at t = 5 (one root in two sets, one root in none)",
   ! (AllTrue[Total[inside], # == 1 &] && AllTrue[Total[inside, {2}], # == 1 &])]];

(* ------------------------------------------------------------------ G4 ------------------------------------------------------------------ *)
sec["G4  other enc-*.m files in the agents' data/ folders (what a smallest-Ebar selector would see)"];
Module[{all = Flatten[Table[Global`pkgFileNames["enc-*.m", lr8c1 <> "/" <> f <> "/data"], {f, {"c1-node", "c1-cub", "c1-quint", "c1-a3", "c1-a4"}}]], extra},
  extra = Select[all, ! MemberQ[Values[files], StringReplace[StringReplace[#, "\\" -> "/"], lr8c1 <> "/" -> ""]] &];
  Do[Module[{a = Quiet[Global`pkgGet[f]], p, e},
     p = If[AssociationQ[a], a["corner"], "?"];
     e = If[AssociationQ[a] && KeyExistsQ[a, "Epoly"] && MemberQ[names, p], N[a["Epoly"] /. Global`s -> s0, 8], "-"];
     Print["  ", f, ":  corner ", p, ", t0 = ", If[AssociationQ[a], a["t0"], "?"], ", status ", If[AssociationQ[a], a["status"], "?"], ", Epoly(s0(5)) = ", e,
      If[MemberQ[names, p] && NumericQ[e], If[e < Ebar[p], "   SMALLER than the pinned file's " <> sci[Ebar[p]], "   (pinned file " <> sci[Ebar[p]] <> ")"], ""]]], {f, extra}];
  Print["  ", Length[extra], " extra file(s)"]];

sec["SUMMARY"];
Print["  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCs, " of ", nC, " detected;  run time ", tm[], ";  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
If[nF == 0 && nCs == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
