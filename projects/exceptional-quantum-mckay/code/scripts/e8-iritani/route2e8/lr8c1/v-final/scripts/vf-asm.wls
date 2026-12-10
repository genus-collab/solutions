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
(* vf-asm.wls -- agent v-final (lr8c1), 15 Oct 2026.  INDEPENDENT EXACT CHECK OF THE ASSEMBLED STAGE-C1 FILES (E8), own code (no code shared
   with asm8-a.wls, c1pre8-lib.wl or the reviewers' scripts).  Every decision is an exact rational comparison; transcendental constants
   enter only through certified rational bounds made here:
     e      > sum_{k<=12} 1/k!                         (positive terms)                 -> e^{-t/2} < s0(t) via e^t > s0^-2 (powers)
     log 2, log(3/2), log(5/4)  in [partial sum, partial sum + tail] of 2 artanh x = log((1+x)/(1-x)), x = 1/3, 1/5, 1/9
     pi     < 22/7 (HAND: Dalzell, int_0^1 x^4 (1-x)^4/(1+x^2) dx = 22/7 - pi > 0),  cos x >= 1 - x^2/2 (all real x)
     |Log(1+z)| <= |z| + |z|^2/(2(1 - |z|)), |artanh z| <= |z| + |z|^3/(3(1 - |z|^2))  (|z| < 1, principal branch, power series)
   Inputs (sha256 pinned, read only): v-final/data/local/e8-enclosures-t5.m and -compact-t5.m (my regeneration, = c1-asm's 40a067c1, 38f9b1b0),
   v-final/data/bundle/*.m (my mode=bundle regeneration), the nine frozen corner files (v-final/rep/m/c1-asm/final/data, byte copies), the
   corner table P/work/route2e8/lr8/a1/e8-corners.m 05571af1 and the group data P/scripts/data/e8/e8-group-data.m 4a106673.
   V0 pins.  V1 the assembled file against the corner files and the table (Epoly, ell1, constants).  V2 s0 certificates.  V3 Step 5 for the
   35 level pairs (own bounds).  V4 the C pair (own bound).  V5 order by modulus, all 36 pairs, all lifts.  V6 root-count numbers from the
   Cartan matrix (own positive roots).  V7 the stated constants of the statement (REPORT section 7) are upward roundings.  V8 the compact file.
   V9 local vs bundle outputs.  VC controls (each must fail).  Writes nothing.
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 vf-asm.wls > ../logs/vf-asm.log 2>&1 *)
$HistoryLength = 0;
T0 = AbsoluteTime[];
vfDir = StringReplace[Global`pkgParentDirectory[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]]], "\\" -> "/"] <> "/";
projDir = (Global`pkgVProj <> "/");
nP = 0; nF = 0; nC = 0; nCok = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, c_] := Module[{ok = TrueQ[c]}, nC++; If[ok, nCok++; nP++, nF++]; Print[If[ok, "PASS  CONTROL rejected as it must: ", "FAIL  CONTROL NOT rejected: "], l]; ok];
hsh[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
isRat[x_] := IntegerQ[x] || Head[x] === Rational;
nf6[x_] := ToString[NumberForm[N[x, 10], 6]];
Print["vf-asm.wls   ", DateString[], "   ", $Version, "   v-final folder ", vfDir];
Print["  sha256 of this script ", hsh[ExpandFileName[First[$ScriptCommandLine]]]];

(* ---------------- V0 pins ---------------- *)
Print[""]; Print["=== V0  inputs and their sha256"];
fLoc = vfDir <> "data/local/e8-enclosures-t5.m"; fLocC = vfDir <> "data/local/e8-enclosures-compact-t5.m";
fBun = vfDir <> "data/bundle/e8-enclosures-t5.m"; fBunC = vfDir <> "data/bundle/e8-enclosures-compact-t5.m";
fTab = projDir <> "work/route2e8/lr8/a1/e8-corners.m"; fGrp = projDir <> "scripts/data/e8/e8-group-data.m";
finD = vfDir <> "rep/m/c1-asm/final/data/";
pins = <|"C-" -> {"enc-Cminus.m", "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c"},
   "C+" -> {"enc-Cplus.m", "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33"},
   "E2&E1" -> {"enc-E2E1.m", "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143"},
   "p1" -> {"enc-p1.m", "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7"},
   "E4&E5" -> {"enc-E4E5.m", "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683"},
   "E5&E6" -> {"enc-E5E6.m", "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5"},
   "E6&E7" -> {"enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304"},
   "p7" -> {"enc-p7.m", "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"},
   "p8" -> {"enc-p8.m", "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291"}|>;
corners = Keys[pins];
chk["V0: the assembled exact and compact files (my local regeneration) have c1-asm's sha256 40a067c1..., 38f9b1b0...",
  hsh[fLoc] === "40a067c1ffcb3c64277533b0cfa165b3ea324983017394d6c1ee9eb000e60e15" && hsh[fLocC] === "38f9b1b0cdb99de5ac0a751a9032e28347d55eb2c89a97e1bd36ac91a23d2b0c"];
chk["V0: the corner table 05571af1... and the group data 4a106673...",
  hsh[fTab] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896" && hsh[fGrp] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
chk["V0: the nine frozen corner files have the pinned sha256", AllTrue[corners, hsh[finD <> pins[#][[1]]] === pins[#][[2]] &]];
A = Global`pkgGet[fLoc]; AC = Global`pkgGet[fLocC]; tab = Global`pkgGet[fTab]; grp = Global`pkgGet[fGrp];
encF = AssociationMap[Global`pkgGet[finD <> pins[#][[1]]] &, corners];
ct[p_] := tab["corners"][p];
lab = AssociationMap[ct[#]["label"] &, corners];
B[p_] := A["bounds"][lab[p]];

(* ---------------- V1 the assembled file against the corner files and the table ---------------- *)
Print[""]; Print["=== V1  the assembled file = the nine corner files + the corner table"];
marks = "marks" /. grp; Cart = "Cart" /. grp; dd = {2, 1, 1, 2, 1, 1, 1, 3};
chk["V1: marks of the group data (2,4,6,5,4,3,2,3) = the table's; d = (2,1,1,2,1,1,1,3) = the table's",
  marks === {2, 4, 6, 5, 4, 3, 2, 3} && tab["conventions"]["marks"] === marks && tab["conventions"]["d"] === dd];
chk["V1: the file's labels, cornerOfLabel and the table's labels agree (9 distinct labels)",
  Sort[A["labels"]] === Sort[Values[lab]] && DuplicateFreeQ[Values[lab]] && AllTrue[corners, A["cornerOfLabel"][lab[#]] === # && B[#]["corner"] === # &]];
chk["V1: for every label, Epoly in the file is EXACTLY the corner file's Epoly (transmitted unchanged)", AllTrue[corners, Expand[B[#]["Epoly"] - encF[#]["Epoly"]] === 0 &]];
chk["V1: level, phaseOverPi, lamstar, logLamStarCan, c, g in the file = the table (exact)",
  AllTrue[corners, Function[p, B[p]["level"] === ct[p]["level"] && B[p]["phaseOverPi"] === ct[p]["phaseOverPi"] && Expand[B[p]["lamstar"] - ct[p]["lambdaStar"]] === 0 &&
     B[p]["logLamStarCan"] === ct[p]["logLambdaStarCanonical"] && Expand[B[p]["c"] - ct[p]["c"]] === 0 && B[p]["g"] === ct[p]["g"]]]];
chk["V1: the varpi_p of the table give L_p = varpi.d and phaseOverPi_p = -varpi.marks/60 (root coordinates; <alpha_k, X(t)> = d_k t - i pi marks_k/60)",
  AllTrue[corners, ct[#]["varpi"] . dd === ct[#]["level"] && -(ct[#]["varpi"] . marks)/60 === ct[#]["phaseOverPi"] &]];
(* my canonical form: logs of positive rationals into prime logs, other Log arguments put over a common denominator *)
plogPos[q_] := Total[(#[[2]] lg[#[[1]]]) & /@ FactorInteger[Numerator[q]]] - Total[(#[[2]] lg[#[[1]]]) & /@ FactorInteger[Denominator[q]]] /. lg[1] -> 0;
myCanon[e_] := Expand[e /. Log[z_] :> If[isRat[z] && z > 0, plogPos[z], LG[Together[z]]]];
QQt[x_] := Table[Qv[k] -> Exp[I Pi marks[[k]]/60 - dd[[k]] x], {k, 8}];
rt[x_] := r -> Exp[I Pi/20 - x/2];
myEll1[p_, x_] := ct[p]["level"] x + I Pi ct[p]["phaseOverPi"] + (ct[p]["logLambdaStarCanonical"] /. rt[x]) + Log[1 + ((ct[p]["c"] /. QQt[x]) /. rt[x])];
encEll1[p_, x_] := Module[{e = encF[p]["ell1"]}, If[Head[e] === Function, e[x], e /. t -> x]];
chk["V1: the file's ell1 Function = L t + i pi phi + log lambda*_can + Log(1 + c(t)) built here from the table (my canonical form; exact, all nine)",
  AllTrue[corners, myCanon[B[#]["ell1"][tau] - myEll1[#, tau]] === 0 &]];
chk["V1: the file's ell1 = the corner file's ell1 (both storage formats; exact, all nine)", AllTrue[corners, myCanon[B[#]["ell1"][tau] - encEll1[#, tau]] === 0 &]];
chk["V1: the exponential of ell1 is kappa lambda* (1 + c): exp(log lambda*_can) = lambda* (exact), and Re(i pi phi) = 0",
  AllTrue[corners, Expand[Exp[ct[#]["logLambdaStarCanonical"]] - ct[#]["lambdaStar"]] === 0 && Im[ct[#]["phaseOverPi"]] === 0 &]];
chk["V1: cAlongPathS in the file = c with Q_k = e^{i pi marks_k/60} s^(2 d_k), r = e^{i pi/20} s (exact)",
  AllTrue[corners, Expand[B[#]["cAlongPathS"] - ((ct[#]["c"] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/60] s^(2 dd[[k]]), {k, 8}]) /. r -> Exp[I Pi/20] s)] === 0 &]];
okEp[ep_, g_] := Module[{cr}, PolynomialQ[ep, s] && Union[Cases[ep, _Symbol, {0, Infinity}]] === {s} && (cr = CoefficientRules[ep, {s}]; AllTrue[cr, isRat[#[[2]]] && #[[2]] >= 0 && #[[1, 1]] >= 2 g &])];
chk["V1: every Epoly is a polynomial in s alone with non-negative rational coefficients and exponents >= 2 g_b (so E_b(t) <= E_b(t1) for t >= t1)",
  AllTrue[corners, okEp[B[#]["Epoly"], ct[#]["g"]] &]];
s0 = 41043/500000; s0Alt = <|21/4 -> 72441/1000000, 11/2 -> 63929/1000000, 23/4 -> 28209/500000, 6 -> 49789/1000000|>;
chk["V1: the file's t0 = 5, s0 = 41043/500000, s0Alt as stated; all nine corner files t0 = 5, s0 = 41043/500000",
  A["t0"] === 5 && A["s0"] === s0 && A["s0Alt"] === s0Alt && AllTrue[corners, encF[#]["t0"] === 5 && encF[#]["s0"] === s0 &]];
Eb = AssociationMap[B[#]["Epoly"] /. s -> s0 &, corners];
chk["V1: Et0 = Epoly(s0), Estar = Et0/s0^(2g), Et[t1] = Epoly(s0(t1)) exactly as stored",
  AllTrue[corners, Function[p, B[p]["Et0"] === Eb[p] && B[p]["Estar"] === Eb[p]/s0^(2 ct[p]["g"]) && B[p]["Et"][5] === Eb[p] &&
     AllTrue[Keys[s0Alt], B[p]["Et"][#] === (B[p]["Epoly"] /. s -> s0Alt[#]) &]]]];
chk["V1: Epoly/s^(2g) has non-negative coefficients and exponents >= 0, so E_b(t) <= Estar_b e^{-g_b t} on t >= 5",
  AllTrue[corners, Function[p, Module[{q = Expand[B[p]["Epoly"]/s^(2 ct[p]["g"])]}, PolynomialQ[q, s] && AllTrue[CoefficientRules[q, {s}], #[[1, 1]] >= 0 && #[[2]] >= 0 &]]]]];

(* ---------------- V2 s0 certificates (own: e from below, integer powers) ---------------- *)
Print[""]; Print["=== V2  s0(t) > e^{-t/2}, by e > sum_{k<=12} 1/k! and e^t > s0^{-2} in integer powers"];
eLo = Sum[1/k!, {k, 0, 12}];
cert[tt_, ss_] := Module[{q = tt, n, m}, n = Numerator[q]; m = Denominator[q]; eLo^n > ss^(-2 m)];   (* e^{n/m} > ss^-2 <=> e^n > ss^(-2m) *)
chk["V2: e^{-5/2} < s0 = 41043/500000 (e^5 > s0^-2)", cert[5, s0]];
chk["V2: e^{-t1/2} < s0(t1) for t1 = 21/4, 11/2, 23/4, 6", AllTrue[Keys[s0Alt], cert[#, s0Alt[#]] &]];

(* ---------------- V3 Step 5, own bounds ---------------- *)
Print[""]; Print["=== V3  Step 5 for the pairs on different levels (own bounds)"];
(* log 2, log(3/2), log(5/4) by 2 artanh x, x = 1/3, 1/5, 1/9, 30 terms, tail 2 x^(2K+3)/((2K+3)(1 - x^2)) *)
atLo[x_, K_] := 2 Sum[x^(2 k + 1)/(2 k + 1), {k, 0, K}]; atHi[x_, K_] := atLo[x, K] + 2 x^(2 K + 3)/((2 K + 3) (1 - x^2));
L2 = {atLo[1/3, 30], atHi[1/3, 30]}; L32 = {atLo[1/5, 30], atHi[1/5, 30]}; L54 = {atLo[1/9, 30], atHi[1/9, 30]};
lgI = <|2 -> L2, 3 -> L2 + L32, 5 -> 2 L2 + L54|>;   (* intervals [lo, hi] for log 2, log 3, log 5 *)
chk["V3: 0.69314 < log 2 < 0.69315, 1.09861 < log 3 < 1.09862, 1.60943 < log 5 < 1.60944 (certified intervals)",
  69314/100000 < lgI[2][[1]] && lgI[2][[2]] < 69315/100000 && 109861/100000 < lgI[3][[1]] && lgI[3][[2]] < 109862/100000 && 160943/100000 < lgI[5][[1]] && lgI[5][[2]] < 160944/100000];
absL[p_] := Abs[ct[p]["lambdaStar"] /. r -> 0];
expo[q_] := Module[{fi = Join[FactorInteger[Numerator[q]], {#[[1]], -#[[2]]} & /@ FactorInteger[Denominator[q]]]}, Select[fi, #[[1]] > 1 &]];
logIv[q_] := If[q === 1, {0, 0}, Total[Module[{e = #[[2]], iv = lgI[#[[1]]]}, If[e > 0, e iv, e Reverse[iv]]] & /@ expo[q]]];
chk["V3: |lambda*_p(r = 0)| is 1 (C), 1/4, 4/27, 27/256, 256/3125, with primes only 2, 3, 5", AllTrue[corners, MemberQ[{1, 1/4, 4/27, 27/256, 256/3125}, absL[#]] &] &&
  AllTrue[corners, SubsetQ[{2, 3, 5}, expo[absL[#]][[All, 1]]] &]];
(* |c_p| along the path from cAlongPathS: sum over terms of |coefficient| s^n (each coefficient = rational x unimodular exponential) *)
majC[ex_] := Module[{e = Expand[ex], terms}, terms = If[Head[e] === Plus, List @@ e, {e}];
   Total[Module[{n = Exponent[#, s], cf}, cf = Abs[Simplify[#/s^n]]; If[! isRat[cf], Print["FAIL  majC: coefficient not reduced to a rational: ", cf]; nF++]; cf s^n] & /@ terms]];
cbr = AssociationMap[majC[B[#]["cAlongPathS"]] &, corners];
chk["V3: the majorants of |c_p| along the path are polynomials in s with positive rational coefficients and positive exponents; |c_p(s0)| < 1/2",
  AllTrue[corners, PolynomialQ[cbr[#], s] && AllTrue[CoefficientRules[cbr[#], {s}], #[[1, 1]] >= 1 && #[[2]] > 0 &] && (cbr[#] /. s -> s0) < 1/2 &]];
logMaj[z_] := z + z^2/(2 (1 - z));           (* >= |Log(1 + w)| for |w| <= z < 1 *)
isCp[p_] := MemberQ[{"C-", "C+"}, p];
chk["V3: at C-+, the canonical log of lambda* is 2 Log(1 -+ r) (|r| = s), so Re ell1 = 199 t + 2 log|1 -+ r| + Re Log(1 + c); elsewhere it is log|lambda*| + i pi k",
  ct["C-"]["logLambdaStarCanonical"] === 2 Log[1 - r] && ct["C+"]["logLambdaStarCanonical"] === 2 Log[1 + r] &&
   AllTrue[Complement[corners, {"C-", "C+"}], FreeQ[ct[#]["logLambdaStarCanonical"], r] && myCanon[ComplexExpand[Re[ct[#]["logLambdaStarCanonical"]]] - Log[absL[#]]] === 0 &]];
dl = AssociationMap[logMaj[cbr[#] /. s -> s0] + If[isCp[#], 2 logMaj[s0], 0] &, corners];   (* >= |Re ell1_p - L_p t - log|lambda*_p|| for all s <= s0 *)
levs = AssociationMap[ct[#]["level"] &, corners];
allPairs = Subsets[corners, {2}];
lvPairs = Select[allPairs, levs[#[[1]]] != levs[#[[2]]] &];
chk["V3: 36 = C(9,2) pairs; exactly one (C-, C+) on a common level (199), 35 on different levels",
  Length[allPairs] == 36 && Length[lvPairs] == 35 && Complement[allPairs, lvPairs] === {{"C-", "C+"}} && levs["C-"] == levs["C+"] == 199];
slackOf[pr_, EE_] := Module[{a, b, U, iv},
   {a, b} = SortBy[pr, levs]; iv = logIv[absL[b]] - Reverse[logIv[absL[a]]]; U = Max[Abs[iv]];
   (levs[b] - levs[a]) 5 - U - dl[a] - dl[b] - EE[a] - EE[b]];
slacks = Association[(# -> slackOf[#, Eb]) & /@ lvPairs];
chk["V3: for all 35 pairs on different levels: (L_b - L_a) 5 - |log|lambda*_b/lambda*_a||_up - delta_a - delta_b - Ebar_a - Ebar_b > 0 (exact), so for every t >= 5 every point of D_b(t) has larger modulus than every point of D_a(t)",
  AllTrue[Values[slacks], isRat[#] && # > 0 &]];
minSl = Min[Values[slacks]]; minPr = First[Keys[MinimalBy[slacks, Identity]]];
Print["  smallest own slack ", nf6[minSl], " at ", minPr, "; c1-asm's 3.42054, v-att's 3.42054, v-ver's 3.428188"];
chk["V3: the statement's 'slack >= 3.42054' holds with my bounds (min own slack >= 342054/100000)", minSl >= 342054/100000];
gap1 = Select[lvPairs, Abs[levs[#[[1]]] - levs[#[[2]]]] == 1 &];
Print["  gap-1 pairs (", Length[gap1], "): ", StringRiffle[(StringRiffle[#, "/"] <> " " <> nf6[slacks[#]]) & /@ gap1, ";  "]];

(* ---------------- V4 the C pair, own bound ---------------- *)
Print[""]; Print["=== V4  the C pair (label 1 = C+, label 6 = C-), own bound with pi < 22/7 and cos x >= 1 - x^2/2"];
chk["V4: C+ and C- have the same level 199 and phase; c_{C+} = r (Q2 + Q4 + Q8) = -c_{C-}",
  ct["C+"]["level"] === ct["C-"]["level"] === 199 && ct["C+"]["phaseOverPi"] === ct["C-"]["phaseOverPi"] &&
   Expand[ct["C+"]["c"] - r (Qv[2] + Qv[4] + Qv[8])] === 0 && Expand[ct["C-"]["c"] + r (Qv[2] + Qv[4] + Qv[8])] === 0];
kLo = 1 - (22/(7 20))^2/2;      (* cos(pi/20) >= 1 - (pi/20)^2/2 > 1 - (22/140)^2/2, pi < 22/7 *)
cbC = s^3 + s^5 + s^7;           (* >= |r (Q2 + Q4 + Q8)| = s |Q2 + Q4 + Q8| <= s (s^2 + s^4 + s^6) *)
chk["V4: |r (Q2 + Q4 + Q8)| <= s^3 + s^5 + s^7 (the majorant of c_{C+-} computed above)", Expand[cbr["C+"] - cbC] === 0 && Expand[cbr["C-"] - cbC] === 0];
(* Re(ell1_1 - ell1_6) = Re 4 artanh r + Re 2 artanh(r y) >= 4 s kLo - (4/3) s^3/(1 - s^2) - 2 (cb + cb^3/(3 (1 - cb^2))) *)
EEc = Expand[(B["C+"]["Epoly"] + B["C-"]["Epoly"])/s];
LBf[x_, EE_] := 4 kLo - (4/3) x^2/(1 - x^2) - 2 ((cbC/s /. s -> x) + (cbC /. s -> x)^3/(3 x (1 - (cbC /. s -> x)^2))) - (EE /. s -> x);
chk["V4: monotonicity: (E_1 + E_6)/s and cb/s are polynomials with non-negative coefficients; cb^3/(3 s (1 - cb^2)) = s^8 (1 + s^2 + s^4)^3/(3 (1 - cb^2)) is non-decreasing; 1 - s0^2 > 0, 1 - cb(s0)^2 > 0",
  PolynomialQ[EEc, s] && AllTrue[CoefficientRules[EEc, {s}], #[[2]] >= 0 && #[[1, 1]] >= 0 &] && Expand[cbC^3/s - s^8 (1 + s^2 + s^4)^3] === 0 && 1 - s0^2 > 0 && 1 - (cbC /. s -> s0)^2 > 0];
LB0 = LBf[s0, EEc];
Print["  own LB(s0) = ", nf6[LB0], " (c1-asm 3.92788 with cos(pi/20) > 0.98768; here cos(pi/20) > ", nf6[kLo], ")"];
chk["V4: for every t >= 5, min log|D_1(t)| - max log|D_6(t)| >= s LB(s) >= s LB(s0) >= (98/25) s > 0 (exact)", LB0 >= 98/25];

(* ---------------- V5 order, 36 pairs, lifts ---------------- *)
Print[""]; Print["=== V5  order by modulus, all 36 pairs, all lifts"];
ordMine = SortBy[corners, {levs[#], If[# === "C-", 0, 1]} &];
chk["V5: the order by modulus implied by V3 and V4 is 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2 and equals the file's orderByModulus (exact and compact file)",
  (lab /@ ordMine) === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"} && A["orderByModulus"] === (lab /@ ordMine) && AC["orderByModulus"] === (lab /@ ordMine)];
chk["V5: consecutive sets in this order are separated (the 8 consecutive pairs are among the 36 decided above), so all 36 pairs are disjoint in Re log; hence all 2 pi i lifts of different labels are disjoint",
  AllTrue[Partition[ordMine, 2, 1], Function[pq, If[Sort[pq] === Sort[{"C-", "C+"}], LB0 >= 98/25,
      Module[{key = Select[lvPairs, Sort[#] === Sort[pq] &]}, Length[key] == 1 && slacks[First[key]] > 0]]]]];
chk["V5: E_b(5) < 3 < pi for every b (lifts of one label are 2 pi apart and the disc radius is < pi), and E_b(5) < 10^-4", AllTrue[Values[Eb], # < 3 && # < 1/10000 &]];

(* ---------------- V6 the root-count numbers from the Cartan matrix ---------------- *)
Print[""]; Print["=== V6  the numbers of the root count, own positive roots from the Cartan matrix"];
chk["V6: the Cartan matrix is the symmetric E8 matrix with chain 1-..-7 and node 8 on 3 (det 1)",
  Cart === Transpose[Cart] && Det[Cart] == 1 && Diagonal[Cart] === ConstantArray[2, 8] && Sort[Flatten[Position[Cart[[8]], -1]]] === {3} &&
   AllTrue[Range[6], Cart[[#, # + 1]] == -1 &]];
simple = IdentityMatrix[8];
prs = Module[{lvl = simple, all = simple, nxt},
   While[lvl =!= {}, nxt = Union[Flatten[Table[If[(b . Cart)[[i]] == -1, {b + simple[[i]]}, {}], {b, lvl}, {i, 8}], 2]];
    nxt = Complement[nxt, all]; all = Join[all, nxt]; lvl = nxt]; all];
twoRho = Total[prs]; fwI = Inverse[Cart];
chk["V6: 120 positive roots (own generation by adding simple roots where (beta, alpha_i) = -1); 2 rho = (92,182,270,220,168,114,58,136) = 2 sum omega_i",
  Length[prs] == 120 && twoRho === {92, 182, 270, 220, 168, 114, 58, 136} && twoRho === 2 Total[fwI]];
chk["V6: (omega_i)_3 = (10,20,30,24,18,12,6,15), all >= 6 and (2 rho)_3 = 270 = 9 (omega_3)_3: only n = 9 e_3 reaches Lambda^9", fwI[[All, 3]] === {10, 20, 30, 24, 18, 12, 6, 15} && 9 fwI[[3, 3]] == twoRho[[3]] && Min[fwI[[All, 3]]] >= 6];
chk["V6: beta . d >= 1 for all 120 positive roots (so D(0; t) = Delta(X(t)) != 0 for t > 0)", AllTrue[prs, # . dd >= 1 &]];
chk["V6: sum of the nine varpi_p = 2 rho, and prod lambda*_p(r = 0) = 1/337500, so the leading coefficient forced by (a) is -337500 = a_9 of the table",
  Total[ct[#]["varpi"] & /@ corners] === twoRho && (Times @@ ((ct[#]["lambdaStar"] /. r -> 0) & /@ corners)) === 1/337500 && tab["conventions"]["a9"] === -337500];

(* ---------------- V7 the stated constants (REPORT section 7) are upward 6-digit roundings ---------------- *)
Print[""]; Print["=== V7  the constants printed in the statement (c1-asm REPORT section 7)"];
labOrd = {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"};
cOf = AssociationThread[labOrd, A["cornerOfLabel"] /@ labOrd];
stEstar = {242149/100000, 242149/100000, 126777/100000, 450132/1000000, 201382/100000, 408562/1000000, 151367/100000, 513902/1000000, 133901/100000};
stE5 = {902459 10^-11, 902459 10^-11, 575592 10^-10, 204370 10^-10, 415119 10^-14, 185496 10^-10, 463067 10^-12, 233323 10^-10, 607938 10^-10};
stE214 = {468861 10^-11, 468861 10^-11, 334167 10^-10, 123173 10^-10, 152484 10^-14, 112038 10^-10, 218260 10^-12, 124751 10^-10, 366370 10^-10};
stE6 = {670757 10^-12, 670757 10^-12, 684252 10^-11, 271692 10^-11, 757151 10^-16, 248374 10^-11, 229210 10^-13, 233635 10^-11, 807726 10^-11};
ulp6[v_] := 10^(Floor[Log10[v]] - 5);
upTight[v_, x_] := v >= x && v - ulp6[v] < x;
exE[k_] := Table[If[k === "star", B[cOf[l]]["Estar"], B[cOf[l]]["Et"][k]], {l, labOrd}];
chk["V7: E*_b (printed, 6 digits) >= the exact Et0/s0^(2g), and rounded up by less than one unit of the 6th digit", And @@ MapThread[upTight, {stEstar, exE["star"]}]];
chk["V7: E_b(5) printed >= the exact E_b(s0), tight to 6 digits", And @@ MapThread[upTight, {stE5, exE[5]}]];
chk["V7: E_b(21/4) printed >= the exact E_b(s0(21/4)), tight to 6 digits", And @@ MapThread[upTight, {stE214, exE[21/4]}]];
chk["V7: E_b(6) printed >= the exact E_b(s0(6)), tight to 6 digits", And @@ MapThread[upTight, {stE6, exE[6]}]];
chk["V7: max_b E_b(5) < 6.08e-5 (the summary's 'E_b(5) <= 6.08e-5 for all nine labels')", Max[Values[Eb]] < 608/10^7];
chk["V7: the file's own rounded fields Et0Up6, EstarUp6, EtUp6 are >= the exact values", AllTrue[corners, Function[p, B[p]["Et0Up6"] >= Eb[p] && B[p]["EstarUp6"] >= B[p]["Estar"] &&
     AllTrue[Keys[B[p]["Et"]], B[p]["EtUp6"][#] >= B[p]["Et"][#] &]]]];
chk["V7: the file's step5 minSlack >= 3.42054 and its C-pair LBats0 >= 98/25, |LBats0 - 3.92788| < 10^-5", A["step5"]["minSlack"] >= 342054/100000 &&
   A["step5"]["cPair"]["LBats0"] >= 98/25 && Abs[A["step5"]["cPair"]["LBats0"] - 392788/100000] < 1/100000];
chk["V7: the statement status recorded in the file is CONDITIONAL on H1(i = 3) and the S3 record is PENDING (no levi-S3 result bound)",
  StringStartsQ[A["statementStatus"], "CONDITIONAL on H1(i = 3)"] && A["S3"]["status"] === "PENDING" && AC["S3status"] === "PENDING"];

(* ---------------- V8 the compact file ---------------- *)
Print[""]; Print["=== V8  the compact file"];
EC = AssociationMap[AC["Epoly"][lab[#]] &, corners];
dom[ec_, ex_] := Module[{ce = CoefficientRules[ec, {s}], cx = CoefficientRules[ex, {s}]}, Sort[ce[[All, 1]]] === Sort[cx[[All, 1]]] && AllTrue[cx, Coefficient[ec, s, #[[1, 1]]] >= #[[2]] &]];
chk["V8: every compact Epoly has the exact Epoly's exponents and coefficientwise >= coefficients (so it dominates for s > 0), and is valid (rational, >= 0, exponents >= 2 g)",
  AllTrue[corners, dom[EC[#], B[#]["Epoly"]] && okEp[EC[#], ct[#]["g"]] &]];
chk["V8: each compact coefficient has at most 8 significant digits and exceeds the exact one by less than one unit of the 8th digit",
  AllTrue[corners, Function[p, AllTrue[CoefficientRules[B[p]["Epoly"], {s}], Function[cr, Module[{v = Coefficient[EC[p], s, cr[[1, 1]]], u},
        u = 10^(Floor[Log10[v]] - 7); IntegerQ[v/u] && v - u < cr[[2]] <= v]]]]]];
EbC = AssociationMap[EC[#] /. s -> s0 &, corners];
chk["V8: Step 5 with the compact polynomials (own bounds): all 35 slacks > 0, and the C pair LB(s0) >= 98/25",
  AllTrue[lvPairs, slackOf[#, EbC] > 0 &] && LBf[s0, Expand[(EC["C+"] + EC["C-"])/s]] >= 98/25];
chk["V8: compact ell1 = exact ell1 (exact), and Et0Up >= compact E_b(s0), EtUp[t1] >= compact E_b(s0(t1))",
  AllTrue[corners, Function[p, myCanon[AC["ell1"][lab[p]][tau] - B[p]["ell1"][tau]] === 0 && AC["Et0Up"][lab[p]] >= EbC[p] &&
     AllTrue[Keys[s0Alt], AC["EtUp"][lab[p]][#] >= (EC[p] /. s -> s0Alt[#]) &]]]];

(* ---------------- V9 local vs bundle ---------------- *)
Print[""]; Print["=== V9  the mode=bundle outputs (relocated copy) against the mode=local outputs"];
Ab = Global`pkgGet[fBun]; ACb = Global`pkgGet[fBunC];
chk["V9: the two exact files are identical except for the field assemblyMode (and the compact files likewise)",
  KeyDrop[A, "assemblyMode"] === KeyDrop[Ab, "assemblyMode"] && KeyDrop[AC, "assemblyMode"] === KeyDrop[ACb, "assemblyMode"] && A["assemblyMode"] =!= Ab["assemblyMode"] &&
   StringStartsQ[Ab["assemblyMode"], "bundle"] && ACb["assemblyMode"] === "bundle"];

(* ---------------- VC controls ---------------- *)
Print[""]; Print["=== VC  controls (each must be rejected)"];
Module[{a = minPr[[1]], EE = Eb}, EE[a] = EE[a] + minSl + 1/10^6; ctrl["Step 5: Ebar of " <> a <> " enlarged by the smallest slack + 1e-6 makes that pair's slack negative", ! (slackOf[minPr, EE] > 0)]];
Module[{lv = levs}, levs["E4&E5"] = 200; ctrl["Step 5: E4&E5 moved to level 200 (that of E2&E1) gives a negative margin for that pair",
   ! (slackOf[{"E2&E1", "E4&E5"}, Eb] > 0)]; levs = lv];
(* run 1 used + 100 s^5 in the SUM, which lowers LB(s0) by only 100 s0^4 = 0.0045 < LB(s0) - 98/25 = 0.0078: an undersized control (the check
   itself passed).  Now each of E_1, E_6 is enlarged by 100 s^5 (as asm8-a's control), lowering LB(s0) by 0.0091 > 0.0078. *)
ctrl["C pair: E_1 and E_6 each enlarged by 100 s^5 violate LB(s0) >= 98/25", ! (LBf[s0, Expand[(B["C+"]["Epoly"] + B["C-"]["Epoly"] + 200 s^5)/s]] >= 98/25)];
ctrl["C pair: the claim cos(pi/20) >= 0.98770 is not supported by my bound (kLo < 0.98770)", ! (kLo >= 98770/100000)];
ctrl["log bound: 0.69313 is not certified as an upper bound of log 2 (my lower bound exceeds it)", ! (lgI[2][[1]] <= 69313/100000)];
ctrl["s0: 82084/10^6 (below e^{-5/2}) is not certified", ! cert[5, 82084/1000000]];
ctrl["s0(6): 49787/10^6 (below e^{-3}) is not certified", ! cert[6, 49787/1000000]];
ctrl["ell1: a 2 pi i shift (E6&E7) is rejected by my canonical comparison", myCanon[B["E6&E7"]["ell1"][tau] + 2 Pi I - myEll1["E6&E7", tau]] =!= 0];
ctrl["ell1: Log(1 - c) in place of Log(1 + c) (p7) is rejected", myCanon[(myEll1["p7", tau] /. Log[z_ /; ! FreeQ[z, tau]] :> Log[2 - z]) - B["p7"]["ell1"][tau]] =!= 0];
ctrl["V7: a printed E_b(5) for p7 rounded DOWN (6.07937e-5) is rejected", ! upTight[607937 10^-10, B["p7"]["Et0"]]];
ctrl["V8: a compact coefficient lowered 1e-9 below the exact one fails dominance (C-, s^5)",
  ! dom[EC["C-"] - (Coefficient[EC["C-"], s, 5] - Coefficient[B["C-"]["Epoly"], s, 5] + 10^-9) s^5, B["C-"]["Epoly"]]];
ctrl["V6: one simple root omitted from the generation gives fewer than 120 roots",
  Module[{lvl = Most[simple], all = Most[simple], nxt}, While[lvl =!= {}, nxt = Union[Flatten[Table[If[(b . Cart)[[i]] == -1 && i < 8, {b + simple[[i]]}, {}], {b, lvl}, {i, 8}], 2]];
     nxt = Complement[nxt, all]; all = Join[all, nxt]; lvl = nxt]; Length[all] != 120]];
ctrl["V6: with lambda*_{p7} = -256/3125 the product is not 1/337500", (Times @@ ((If[# === "p7", -256/3125, ct[#]["lambdaStar"] /. r -> 0]) & /@ corners)) =!= 1/337500];
ctrl["V5: the C pair swapped is not the file's order", A["orderByModulus"] =!= (lab /@ ReplacePart[ordMine, {1 -> "C+", 2 -> "C-"}])];
ctrl["V9: the local and bundle files differ in assemblyMode (so V9's comparison is not of a file with itself)", A["assemblyMode"] =!= Ab["assemblyMode"]];

Print[""]; Print["=== SUMMARY  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCok, " of ", nC, " rejected as required;  ", Round[AbsoluteTime[] - T0, 0.1], " s;  max memory ",
  Round[MaxMemoryUsed[]/2.^20, 0.1], " MB"];
If[nF == 0 && nCok == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
