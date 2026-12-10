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
(* vatt-sample.wls [NPTS] -- agent v-att (lr8c1, E8 stage C1): NUMERICAL STRESS TEST, NOT A PROOF.
   The nine wall maps are re-implemented here from the formulas of the REPORTs (checked by hand in v-att's review), with the orbit sums
   sigma_i from Weyl orbits generated here by a DIFFERENT algorithm (closure under the simple reflections in Dynkin coordinates, layer by layer)
   and R_i from agent lr's Levi files (sha256-pinned).  The polydiscs, E_b and den0 are read from the nine FINAL corner files (sha256-pinned).
   At s = s0, s0/2, 1/1000 and NPTS random points per corner and s (2/3 of them on the distinguished boundary |x_j - c_j| = r_j, where the
   sup of |F_i - c_i| over a polydisc is attained, 1/3 inside), at 60 digits:
     S  self-map: max over the points of |F_i(x) - c_i|/r_i(s) for every component i (certified: <= the majorant/radius ratio < 1);
     V  value (node and cubic/quadratic corners, where the identity den (rho - 1) = num holds at EVERY point of the polydisc, see below):
        max |num(x)|/(den0 E_b(s)) (certified: |num| <= epN(s) <= den0 epsBar(s) <= den0 E_b(s));
     E  E6&E7 pass 1: max |Fz(x) - 3/4 - w1|/(KePass1 s^4) (certified < 1 on the whole polydisc).
   Controls: the images compared with the radii divided by 4 (some ratio exceeds 1); the value with c_b omitted (ratio far above 1).
   Value identities used at a general point x of the polydisc (each is the certificate's GTM before its bounded symbols are bounded):
     node: N = sigma_3 - w3' - Q3 P0'/w3' - R3rest(u, 1/w3') - lambda* (1 + c), w3' = r sg sqrt(w2 w4 w8), P0' = A2' b4 g, A2' = sigma_2 - R_2(u, 1/w3');
     E2&E1, p1, p8: num = den (lambda/lambda* - (1 + c)), lambda = M_p (sigma_3 - R_3(u, 1/w3) - w3) with the corner's wall value of 1/w3,
                    den = a1^3 (1 + c), a1 (1 + c), (1 + c). *)
$HistoryLength = 0;
here = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
vatt = StringReplace[here, RegularExpression["/scripts/?$"] -> ""];
lr8c1 = StringReplace[vatt, RegularExpression["/v-att$"] -> ""];
proj = Global`pkgVProj;
args = Rest[$ScriptCommandLine];
nPts = If[Length[args] >= 1, ToExpression[args[[1]]], 30];
prec = 60;
nP = 0; nF = 0; nC = 0; nCs = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctl[l_, det_] := Module[{ok = TrueQ[det]}, nC++; If[ok, nCs++; nP++, nF++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0 = AbsoluteTime[]; tm[] := ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s";
sec[x_] := (Print[""]; Print["=== ", x, "   [", tm[], "]"]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Print["vatt-sample.wls  ", DateString[], "  ", $Version, "   NPTS = ", nPts, "   precision ", prec, " digits   (NUMERICAL, NOT A PROOF)"];

sec["inputs"];
names = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
files = <|"C-" -> "c1-node/data/enc-Cminus.m", "C+" -> "c1-node/data/enc-Cplus.m", "E2&E1" -> "c1-cub/data/enc-E2E1.m", "p1" -> "c1-cub/data/enc-p1.m",
   "p8" -> "c1-cub/data/enc-p8.m", "E4&E5" -> "c1-quint/data/enc-E4E5.m", "E5&E6" -> "c1-quint/data/enc-E5E6.m", "E6&E7" -> "c1-a3/data/enc-E6E7.m",
   "p7" -> "c1-a4/data/enc-p7.m"|>;
pins = <|"C-" -> "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c", "C+" -> "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33",
   "E2&E1" -> "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143", "p1" -> "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7",
   "p8" -> "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291", "E4&E5" -> "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683",
   "E5&E6" -> "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5", "E6&E7" -> "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304",
   "p7" -> "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"|>;
leviShas = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
leviF[i_] := proj <> "/work/route2e8/s0/lr/data/e8-levi-" <> ToString[i] <> ".m";
gdFile = proj <> "/scripts/data/e8/e8-group-data.m";
chk["inputs: the nine corner files, the eight Levi files and the group data have the pinned sha256",
  AllTrue[names, sha[lr8c1 <> "/" <> files[#]] === pins[#] &] && AllTrue[Range[8], sha[leviF[#]] === leviShas[[#]] &] &&
   sha[gdFile] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
enc = Association[Table[p -> Global`pkgGet[lr8c1 <> "/" <> files[p]], {p, names}]];
gd = Global`pkgGet[gdFile]; Cart = "Cart" /. gd; marks = "marks" /. gd; fw = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
s0 = 41043/500000;

(* ---------------- Weyl orbits by closure under the simple reflections (Dynkin coordinates), layer by layer ---------------- *)
sec["Weyl orbits (closure under s_1..s_8, an algorithm different from the agents' orbitRoot)"];
orbitClosure[i_] := Module[{cur = {UnitVector[8, i]}, prev = {}, all = {}, nxt},
   While[cur =!= {},
    all = Join[all, cur];
    nxt = Union[Flatten[Table[cur - Outer[Times, cur[[All, k]], Cart[[k]]], {k, 8}], 1]];
    nxt = Complement[nxt, cur, prev];
    prev = cur; cur = nxt];
   all];
orbSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
mExp = Table[Module[{o = orbitClosure[i]}, Developer`ToPackedArray[ConstantArray[fw[[i]], Length[o]] - o . fw]], {i, 8}];
chk["orbits: sizes |W(E8)|/|W_i| = " <> ToString[orbSizes] <> ", distinct, exponent vectors omega_i - w non-negative integers, exactly one zero vector",
  (Length /@ mExp) === orbSizes && AllTrue[Range[8], Length[Union[mExp[[#]]]] == orbSizes[[#]] && Min[mExp[[#]]] >= 0 && AllTrue[Flatten[mExp[[#]]], IntegerQ] &&
     Count[mExp[[#]], {0, 0, 0, 0, 0, 0, 0, 0}] == 1 &]];
Print["  orbits generated   [", tm[], "]"];

(* ---------------- Levi remainders R_i(base, Uu, Q), Uu = 1/w3 ---------------- *)
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS}; baseIdx = {1, 2, 4, 5, 6, 7, 8};
Rcr = Table[Module[{S = Global`pkgGet[leviF[i]]["S"], R}, R = Expand[(S - (S /. gradeTag -> 0)) /. gradeTag -> 1];
    CoefficientRules[Expand[R /. W3 -> 1/Uu], Join[baseSyms, {Uu}, Array[Qv, 8]]]], {i, 8}];
chk["Levi remainders: every R_i is a polynomial in (base, 1/w3, Q) with non-negative exponents (" <> ToString[Length /@ Rcr] <> " monomials)",
  AllTrue[Rcr, AllTrue[#[[All, 1]], Min[#] >= 0 &] &] && (Length /@ Rcr) === {61, 1312, 12133, 3854, 944, 158, 15, 311}];

(* ---------------- the path at s ---------------- *)
pathAt[sv_] := Module[{tv = -2 Log[sv], xv, Q, r, sig, Rq},
   xv = N[-2 Pi I marks/120 + tv dd, prec + 10];
   Q = Exp[-xv]; r = Exp[-xv[[3]]/2];
   sig = Table[Total[Exp[-(mExp[[i]] . xv)]], {i, 8}];
   Rq = Table[{Rcr[[i]][[All, 1, 1 ;; 8]], Rcr[[i]][[All, 2]] Exp[-(Rcr[[i]][[All, 1, 9 ;; 16]] . xv)]}, {i, 8}];
   <|"s" -> N[sv, prec + 10], "Q" -> Q, "r" -> r, "sig" -> sig, "Rq" -> Rq|>];
Rval[P_, i_, base_, uu_] := P["Rq"][[i, 2]] . Exp[P["Rq"][[i, 1]] . Log[Join[base, {uu}]]];
sigB[P_] := P["sig"][[baseIdx]];
(* points: centre + radius rho e^{i theta}, rho = 1 (boundary, 2/3 of the points) or uniform in (0, 1) *)
SeedRandom[20261015];
pt[c_, rad_, bdry_] := c + rad If[bdry, 1, RandomReal[{0, 1}, WorkingPrecision -> prec]] Exp[I RandomReal[{0, 2 Pi}, WorkingPrecision -> prec]];
radAt[{K_, n_}, sv_] := K sv^n;

(* ---------------- the radii of each corner (from the files) ---------------- *)
baseRad[p_] := Switch[p,
   "C-" | "C+", enc[p]["polydisc"] /@ {"v_a1", "v_a2", "v_b4", "v_b3", "v_b2", "v_b1", "v_g"},
   "E2&E1" | "p1" | "p8", enc[p]["polydisc"]["radii"],
   "E4&E5" | "E5&E6", enc[p]["polydisc"][[1 ;; 7, 2 ;; 3]],
   "E6&E7" | "p7", enc[p]["polydisc"]["baseRadii"]];
auxRad[p_] := Switch[p,
   "C-" | "C+", enc[p]["polydisc"] /@ {"w2-1", "w4-1", "w8-1", "om-sg"},
   "E2&E1" | "p1" | "p8", {},
   "E4&E5" | "E5&E6", enc[p]["polydisc"][[8 ;; 10, 2 ;; 3]],
   "E6&E7", {enc[p]["polydisc"]["zRadius"], enc[p]["polydisc"]["nuRadius"]},
   "p7", {enc[p]["polydisc"]["vRadius"], enc[p]["polydisc"]["nuRadius"]}];
auxNames[p_] := Switch[p, "C-" | "C+", {"w2", "w4", "w8", "om"}, "E4&E5", {"x2", "x3", "y1"}, "E5&E6", {"p", "q", "ap"}, "E6&E7", {"z", "nu"}, "p7", {"v", "nu"}, _, {}];
chk["radii read from the files: 7 base radii for every corner and the auxiliary radii (node 4, quintic 3, E6&E7 2, p7 2)",
  AllTrue[names, Length[baseRad[#]] == 7 && Length[auxRad[#]] == Length[auxNames[#]] &]];

(* ---------------- the maps: return {images - centres (base 7 + aux), value numerator or None, extra (E6&E7 pass 1) or None} ---------------- *)
bMinus[a_] := (9 a - 2 + 2 (1 - 3 a)^(3/2))/27;     (* b_-, principal branch, b_-(0) = 0 *)
bPlus[a_] := (9 a - 2 - 2 (1 - 3 a)^(3/2))/27;      (* b_+, b_+(0) = -4/27 *)
mapOf[p_, P_, base_, aux_, cfac_ : 1] := Module[{Q = P["Q"], r = P["r"], sig = P["sig"], sB = sigB[P], u = base, a1, a2, b4, b3, b2, b1, g, out},
   {a1, a2, b4, b3, b2, b1, g} = u;
   Switch[p,
    "C-" | "C+", Module[{sg = If[p === "C-", 1, -1], w2, w4, w8, om, w3, y, w3p, Up, A2p, P0p, R3rest, lam, cc, Nv},
      {w2, w4, w8, om} = aux; w3 = r om; y = w3/w4;
      out = Join[Table[-Rval[P, baseIdx[[j]], u, 1/w3], {j, 7}],
        {a2 - Q[[2]] w3 a1/w2 + Q[[1]] Q[[2]]^2 w3^2/w2^2 - 1,
         b4 - Q[[4]] b3 y + Q[[4]]^2 Q[[5]] b2 y^2 - Q[[4]]^3 Q[[5]]^2 Q[[6]] b1 y^3 + Q[[4]]^4 Q[[5]]^3 Q[[6]]^2 Q[[7]] y^4 - 1,
         g - Q[[8]] w3/w8 - 1, sg Sqrt[w2 w4 w8] - sg}];
      w3p = r sg Sqrt[w2 w4 w8]; Up = 1/w3p;
      A2p = sig[[2]] - Rval[P, 2, u, Up]; P0p = A2p b4 g;
      R3rest = Rval[P, 3, u, Up] - Q[[3]] a2 b4 g Up;
      lam = (1 - sg r)^2; cc = cfac (-sg r (Q[[2]] + Q[[4]] + Q[[8]]));
      Nv = sig[[3]] - w3p - Q[[3]] P0p Up - R3rest - lam (1 + cc);
      {out, Nv, None}],
    "E2&E1" | "p1" | "p8", Module[{al, Uu, lamS, Mp, cc, den, lam},
      al = Q[[1]] a2/a1^2;
      Uu = Switch[p, "E2&E1", 4 Q[[2]] a1/(a2^2 (4 bMinus[al]/al^2)), "p1", Q[[1]]^2 Q[[2]]/(a1^3 bPlus[al]), "p8", 4 Q[[8]]/g^2];
      {lamS, Mp, cc} = Switch[p, "E2&E1", {-1/4, Q[[2]], -Q[[1]]/2 - 2 Q[[2]]}, "p1", {4/27, Q[[1]]^2 Q[[2]], -3 Q[[1]]/2}, "p8", {-1/4, Q[[8]], -2 Q[[8]]}];
      cc = cfac cc;
      den = Switch[p, "E2&E1", a1^3 (1 + cc), "p1", a1 (1 + cc), "p8", 1 + cc];
      lam = Mp (sig[[3]] - Rval[P, 3, u, Uu] - 1/Uu);
      out = Table[-Rval[P, baseIdx[[j]], u, Uu], {j, 7}];
      {out, (den/(1 + cc)) (lam/lamS - (1 + cc)), None}],
    "E4&E5", Module[{x2, x3, y1, al2, k6, k5, T1, nu, Uu},
      {x2, x3, y1} = aux;
      al2 = Q[[7]] b2/b1^2; k6 = Q[[6]] b3 b1/b2^2; k5 = Q[[5]] b4 b2/b3^2;
      T1 = 1 - al2 k5 k6 y1; nu = 4 b3/(b4^2 x3 y1^2); Uu = Q[[4]] nu;
      out = Join[Table[-Rval[P, baseIdx[[j]], u, Uu], {j, 7}],
        {1 - T1 k5 k6 y1 - al2 k5^2 k6^2 y1^2/4 - 1, 1 - x2 k5 y1 - T1 k5^2 k6 y1^2/4 - 1, (1 - x2 k5 y1^2/4)/x3 - 1}];
      {out, None, None}],
    "E5&E6", Module[{pp, qq, ap, al2, k6, k5, t1, D1, bp, nu, Uu},
      {pp, qq, ap} = aux;
      al2 = Q[[7]] b2/b1^2; k6 = Q[[6]] b3 b1/b2^2; k5 = Q[[5]] b4 b2/b3^2;
      t1 = al2 k6 qq; D1 = 1 - t1; bp = bPlus[ap];
      nu = b2^2/(b3^3 pp qq^3 bp); Uu = Q[[4]] Q[[5]]^2 nu;
      out = Join[Table[-Rval[P, baseIdx[[j]], u, Uu], {j, 7}],
        {1 - D1 k6 qq - al2 k6^2 qq^2 ap - 1, (1 - D1 k6 qq^2 ap - al2 k6^2 qq^3 bp)/pp - 1, k5/(pp qq^2) - D1 k6 qq bp/pp - 0}];
      {out, None, None}],
    "E6&E7", Module[{z, nu, al2, A2, A3, Fz, Btz, Uu, w1},
      {z, nu} = aux;
      al2 = Q[[7]] b2/b1^2; A2 = Q[[6]] b3 b1/b2^2; A3 = Q[[6]]^2 Q[[5]] b4 b1^2/b2^3;
      Fz = 3/4 + (5 al2 z^4 - 2 A2 z + A3)/(4 z^2);
      Btz = -(z^4 - z^3 - al2 z^5 + A2 z^2 - A3 z);
      Uu = Q[[4]] Q[[5]]^2 Q[[6]]^3 nu;
      w1 = (45/64) Q[[7]] - (2/3) Q[[6]];
      out = Join[Table[-Rval[P, baseIdx[[j]], u, Uu], {j, 7}], {Fz - 3/4, b1^3/(b2^4 Btz) - 256/27}];
      {out, None, Fz - 3/4 - w1}],
    "p7", Module[{v, nu, al2, al3, al4, Fv, bfv, Uu, c7},
      {v, nu} = aux;
      al2 = Q[[7]] b2/b1^2; al3 = Q[[7]]^2 Q[[6]] b3/b1^3; al4 = Q[[7]]^3 Q[[6]]^2 Q[[5]] b4/b1^4;
      Fv = 4/5 - (3 al2 v^2 - 2 al3 v + al4)/(5 v^3);
      bfv = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v;
      Uu = Q[[4]] Q[[5]]^2 Q[[6]]^3 Q[[7]]^4 nu;
      c7 = p7centre[P];
      out = Join[Table[-Rval[P, baseIdx[[j]], u, Uu], {j, 7}], {Fv - c7[[1]], 1/(b1^5 bfv) - c7[[2]]}];
      {out, None, None}]]];
(* the p7 centre: the second iterate with the base frozen at sigma (c1-a4 REPORT section 4) *)
p7centre[P_] := Module[{Q = P["Q"], sB = sigB[P], al2s, al3s, al4s, gg, v1, v2},
   al2s = Q[[7]] sB[[5]]/sB[[6]]^2; al3s = Q[[7]]^2 Q[[6]] sB[[4]]/sB[[6]]^3; al4s = Q[[7]]^3 Q[[6]]^2 Q[[5]] sB[[3]]/sB[[6]]^4;
   gg[v_] := 4/5 - (3 al2s v^2 - 2 al3s v + al4s)/(5 v^3);
   v1 = gg[4/5]; v2 = gg[v1];
   {v2, 1/(sB[[6]]^5 (v1^5 - v1^4 + al2s v1^3 - al3s v1^2 + al4s v1))}];
auxCentre[p_, P_] := Switch[p, "C-", {1, 1, 1, 1}, "C+", {1, 1, 1, -1}, "E4&E5", {1, 1, 1}, "E5&E6", {1, 1, 0}, "E6&E7", {3/4, 256/27}, "p7", p7centre[P], _, {}];
den0Of[p_] := Switch[p, "C-" | "C+", (1 - s0)^2 (1 - s0 (s0^2 + s0^4 + s0^6)), "E2&E1" | "p1" | "p8", enc[p]["rhoBound"]["den0"], _, None];

(* ---------------- the stress test ---------------- *)
sVals = {s0, s0/2, 1/1000};
radFac = 1;
results = <||>;
runCorner[p_, P_, sv_, denFac_, cfac_] := Module[{bR = baseRad[p], aR = auxRad[p], sB = sigB[P], ac = auxCentre[p, P], ratS = {}, ratV = {}, ratE = {}, Eb, d0, KeP},
   Eb = N[enc[p]["Epoly"] /. Global`s -> sv, prec]; d0 = den0Of[p];
   KeP = If[p === "E6&E7", enc[p]["polydisc"]["dzRefined"]["KePass1"], None];
   Do[Module[{bdry = (k <= Ceiling[2 nPts/3]), base, aux, res, rb, ra},
      rb = Table[radAt[bR[[j]], sv], {j, 7}]; ra = Table[radAt[aR[[j]], sv], {j, Length[aR]}];
      base = Table[pt[sB[[j]], rb[[j]], bdry], {j, 7}];
      aux = Table[pt[ac[[j]], ra[[j]], bdry], {j, Length[aR]}];
      res = mapOf[p, P, base, aux, cfac];
      AppendTo[ratS, Join[Table[Abs[res[[1, j]]]/(denFac rb[[j]]), {j, 7}], Table[Abs[res[[1, 7 + j]]]/(denFac ra[[j]]), {j, Length[aR]}]]];
      If[res[[2]] =!= None && d0 =!= None, AppendTo[ratV, Abs[res[[2]]]/(d0 Eb)]];
      If[res[[3]] =!= None && KeP =!= None, AppendTo[ratE, Abs[res[[3]]]/(KeP sv^4)]]], {k, nPts}];
   <|"S" -> Max /@ Transpose[ratS], "V" -> If[ratV === {}, None, Max[ratV]], "E" -> If[ratE === {}, None, Max[ratE]]|>];
Do[Module[{P = pathAt[sv]},
   sec["s = " <> ToString[sv, InputForm] <> " (t = " <> ToString[N[-2 Log[sv], 6]] <> ")"];
   Print["  path and orbit sums ready; |sigma_i - 1| = ", NumberForm[N[Abs[P["sig"] - 1], 4], 4], "   [", tm[], "]"];
   Do[Module[{rr = runCorner[p, P, sv, 1, 1]},
      results[{p, sv}] = rr;
      Print["  ", StringPadRight[p, 6], " S: max |F_i - c_i|/r_i  base ", NumberForm[N[rr["S"][[1 ;; 7]], 4], 4], If[Length[rr["S"]] > 7, "  " <> ToString[auxNames[p]] <> " " <> ToString[NumberForm[N[rr["S"][[8 ;;]], 4], 4]], ""],
       If[rr["V"] =!= None, ";  V: max |num|/(den0 E_b) = " <> ToString[NumberForm[N[rr["V"], 6], 6]], ""], If[rr["E"] =!= None, ";  E: max |Fz - 3/4 - w1|/(KePass1 s^4) = " <> ToString[NumberForm[N[rr["E"], 6], 6]], ""]]],
     {p, names}];
   If[sv === s0,
    Module[{rc = runCorner["E4&E5", P, sv, 1/4, 1], rd = runCorner["C-", P, sv, 1/4, 1], rv = runCorner["C-", P, sv, 1, 0], rw = runCorner["E2&E1", P, sv, 1, 0]},
     ctl["S at s0: the E4&E5 images compared with the radii divided by 4 exceed them somewhere (the sampled ratios are not slack)", Max[rc["S"]] > 1];
     ctl["S at s0: the node images compared with the radii divided by 4 exceed them somewhere", Max[rd["S"]] > 1];
     ctl["V at s0: the node value with c_b omitted gives |num|/(den0 E_b) > 1", rv["V"] > 1];
     ctl["V at s0: the E2&E1 value with c_b omitted gives |num|/(den0 E_b) > 1", rw["V"] > 1]]]],
  {sv, sVals}];

sec["verdict of the stress test (NUMERICAL)"];
chk["S: every sampled image lies inside its polydisc component (ratio < 1) for all nine corners at the three values of s", AllTrue[Values[results], Max[#["S"]] < 1 &]];
chk["V: every sampled value numerator obeys |num| <= den0 E_b(s) (ratio < 1) at the node and cubic/quadratic corners", AllTrue[Values[results], #["V"] === None || #["V"] < 1 &]];
chk["E: E6&E7 pass 1 bound |Fz - 3/4 - w1| <= KePass1 s^4 holds at every sampled point", AllTrue[Values[results], #["E"] === None || #["E"] < 1 &]];
Print["  largest self-map ratio per corner (over s): ", Table[p -> N[Max[Table[Max[results[{p, sv}]["S"]], {sv, sVals}]], 5], {p, names}]];
Print["  largest value ratio (over s): ", Table[p -> N[Max[Table[results[{p, sv}]["V"], {sv, sVals}] /. None -> 0], 5], {p, {"C-", "C+", "E2&E1", "p1", "p8"}}]];
sec["SUMMARY"];
Print["  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCs, " of ", nC, " detected;  run time ", tm[], ";  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
If[nF == 0 && nCs == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
