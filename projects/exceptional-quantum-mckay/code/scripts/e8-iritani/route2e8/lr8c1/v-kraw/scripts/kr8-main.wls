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
(* kr8-main.wls -- agent v-kraw (E8 large radius, stage C1, workflow lr8c1), 15 Oct 2026.
   INDEPENDENT CERTIFIED CONFIRMATION AT FIXED TIMES, PART 1 (the E8 analogue of PROJECT/work/route2e7/lr7c1/v-kraw/kr-main.wls and of the
   E6 test PROJECT/work/route2/lr4/verify/verify4-c.wls).

   For t in T = {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20} and each of the nine roots of D(.; t):
   (K) a Krawczyk test in l = log Lambda for f(l) = D(e^l; t) = sum_{m=0}^{9} a_m(t) e^{m l} proves a UNIQUE zero of f in a closed square
       X = [x - rho, x + rho] + i [y - rho, y + rho] (x + i y = an exact dyadic centre from the numerical root, rho the least power of 2
       that is >= 2 eta); the zero is simple and lies within r* = eta/(1 - kappa) of the centre.
       THE TEST.  C = an exact complex dyadic (about 1/f'(xc)).  eta >= |C f(xc)|,  kappa >= |1 - C f'(xc)| + |C| T,
       T = 3 rho sum_{m=1}^{9} m^2 |a_m e^{m xc}|  (>= sup over X of |f'(l) - f'(xc)|: |l - xc| <= sqrt2 rho < 3 rho/2, m |l - xc| <= 27 rho/2
       (run 2: f(xc), f'(xc) and T are enclosed BOTH by power sums sum_m a_m E^m and by Horner in E = e^xc, and eta, kappa are the smaller of
       the two certified upper bounds; Horner is better conditioned at the largest root p7, power sums elsewhere; see kr8-diag.log)
       <= 1/2 needs rho <= 1/27, and e^x - 1 <= x e^x <= 2x for 0 <= x <= 1/2).  If eta + (3/2) rho kappa < rho then N(l) = l - C f(l)
       maps X into its interior and is a contraction (|N'| <= kappa < 2/3 on the convex X): one fixed point = one zero of f in X (C != 0);
       f' != 0 there; |l* - xc| <= eta/(1 - kappa).  Every bound holds for EVERY polynomial whose coefficients lie in the coefficient balls.
   (D) the nine squares have pairwise disjoint Re-intervals (exact comparisons): the nine roots e^{l*} have pairwise distinct moduli, so the
       squares are pairwise disjoint modulo 2 pi i; a_9 = -337500 exactly (degree 9), hence they are ALL the roots of D(.; t), all simple;
       each square lies in -pi < Im l < pi (pi ball): l* = Log u (principal) and exp(X_b) contains exactly one root of D(.; t).
   (L) the corner of each root by its level: Re l in [L t - 3, L t + 1] for exactly one level L of the corner table (windows pairwise
       disjoint for t > 4); the C pair (level 199) ordered by Re l (C+ the larger modulus: |1 + r| > |1 - r|, Re r = s cos(pi/20) > 0);
       certified consistency with the corner table's leading data: |Re l - L t - log|lambda*|| < 1/10 (A corners), |Re l - L t| < 1/4 (C pair),
       Im l - pi (phaseOverPi + [lambda* < 0]) in 2 pi Z + (-1/10, 1/10); and with its FIRST-ORDER LOG (certified, ball arithmetic):
       theta_b(t) := l* - ell1_b(t) - 2 pi i M_b, ell1_b(t) = L_p t + i pi phaseOverPi_p + log lambda*_can,p + Log(1 + c_p) (principal Log,
       series with explicit tail), satisfies |theta_b(t) - R_b(t)| < |R_b(t)|/2 with R_b = the corner table's remainderLead (so the root in
       X_b(t) has the corner's first-order log and a remainder of the corner's order s^(2 g_b)); certified bounds thetaLow <= |theta_b| <= thetaUp.
       M_b: an integer chosen numerically (the statement holds for that integer).  By the run-1 track (NUMERICAL, not part of the certificate).
   HYPOTHESIS H1 (the certificate's input): the coefficient balls contain the exact coefficients of D.  kr8-h1.wls proves H1-exact ==> H1
   (H1-exact: the exact coefficient file F/work/route2e8/cert8/data/e8-coef.m holds the exact coefficients; X1-X3 there); this script checks
   that kr8-h1.wls passed on the same pinned files.
   ARITHMETIC: vt-arith.wl of the certified tracker (sha256 pinned), exact dyadic centres, outward rounding, pi by Machin, exp/cos/sin/log by
   series with explicit remainders.  COEFFICIENTS: the certificate's balls (sha256 pinned): a_m(t) = sum_{k=-K_m}^{K_m} B_{m,k} e^{k t},
   B_{m,-k} = conj B_{m,k} (vt-core.wl convention, step 1), evaluated by Horner in ball arithmetic.
   Output: data/kraw-squares.m.  Run: bash run-wl-par.sh 540 kr8-main.wls *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "vt-arith.wl"}]];
T00 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T00, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
Print["kr8-main.wls  ", DateString[], "  ", $Version, "  $VTBits = ", VTArith`$VTBits];

(* ====================================== A. inputs ====================================== *)
section["A  inputs (pinned files, coefficient structure, H1 reduction, corner table, run-1 track)"];
projDir = Global`pkgVProj;
F = projDir <> "/cluster/e8-track-final/e8-track-survey";
coefFile = F <> "/work/route2e8/cert8/tracker/data/e8-coef.m";
exactFile = F <> "/work/route2e8/cert8/data/e8-coef.m";
sumsFile = F <> "/CODE-SHA256SUMS.txt";
cornerFile = projDir <> "/work/route2e8/lr8/a1/e8-corners.m";
trackFile = projDir <> "/cluster/e8-run1/e8-track/results/state-B.m";
h1File = FileNameJoin[{Global`pkgParentDirectory[myDir], "data", "kr8-h1-result.m"}];
pinCoef = "28904148a9ab99eb275b8da979e90cc535f95e17c3bbf702c2a4e0a3341d7738";
pinExact = "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1";
pinArith = "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086";
pinCore = "244e714fe8ea8af1e4c4462d5794e6bdd704f39b4d06c17cd1f4a0ec33911d1e";
pinDef = "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938";
pinCorner = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
pinTrack = "9a6a63d45fedee4a8649edbc9b934ab58800fa0b752f8c74888448cf7c21cc36";
hashOf[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
sums = Global`pkgImport[sumsFile, "Text"];
chk["the coefficient-ball file has the sha256 pinned in the certified run (CODE-SHA256SUMS.txt): " <> pinCoef,
  hashOf[coefFile] === pinCoef && StringContainsQ[sums, pinCoef <> " *./work/route2e8/cert8/tracker/data/e8-coef.m"]];
chk["the ball arithmetic vt-arith.wl loaded here has the pinned sha256: " <> pinArith,
  hashOf[FileNameJoin[{myDir, "vt-arith.wl"}]] === pinArith && StringContainsQ[sums, pinArith <> " *./work/route2e8/cert8/tracker/vt-arith.wl"]];
chk["vt-core.wl (copied here; used only for the numerical convention check B0) and the certified run's vt-core.wl, e8-def.wl (read, not run) have the pinned sha256",
  hashOf[FileNameJoin[{myDir, "vt-core.wl"}]] === pinCore && hashOf[F <> "/work/route2e8/cert8/tracker/vt-core.wl"] === pinCore &&
   StringContainsQ[sums, pinCore <> " *./work/route2e8/cert8/tracker/vt-core.wl"] &&
   hashOf[F <> "/work/route2e8/cert8/tracker/e8-def.wl"] === pinDef && StringContainsQ[sums, pinDef <> " *./work/route2e8/cert8/tracker/e8-def.wl"]];
cd = Global`pkgGet[coefFile];
Kst = cd["K"]; Bst = cd["B"];
radQ[x_] := MatchQ[x, _Integer | _Rational] && x >= 0;
chk["coefficient structure: deg 9, exponent step 1 (q = e^t), K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0), K_m + 1 balls {exact centre, exact radius >= 0}",
  cd["deg"] == 9 && cd["step"] == 1 && Kst === {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0} && (Length /@ Bst) === Kst + 1 &&
   AllTrue[Flatten[Bst, 1], (Length[#] == 2 && ExactNumberQ[#[[1]]] && radQ[#[[2]]]) &]];
chk["a_9(t) = -337500 exactly (K_9 = 0, the ball {-337500, 0} of radius 0): D(.; t) has degree exactly 9 for every t", Bst[[10]] === {{-337500, 0}}];
Print["  largest coefficient-ball radius ", N[Max[Flatten[Bst[[All, All, 2]]]], 4]];
h1 = Global`pkgGet[h1File];
chk["H1 reduction: kr8-h1.wls passed (X1 exact conjugation symmetry, X2 exact D(Lambda; xi), X3 every exact coefficient in its ball) on the same pinned ball and exact files (data/kr8-h1-result.m)",
  AssociationQ[h1] && h1["allPassed"] === True && h1["X3"] === True && h1["ballSha256"] === pinCoef && h1["exactSha256"] === pinExact &&
   hashOf[exactFile] === pinExact && cd["sourceHash"] === pinExact];

cor = Global`pkgGet[cornerFile];
chk["corner table LR8/a1/e8-corners.m has the sha256 " <> pinCorner, hashOf[cornerFile] === pinCorner];
corners = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
cget[p_, k_] := cor["corners"][p][k];
levelOf = AssociationMap[cget[#, "level"] &, corners];
labelOf = AssociationMap[cget[#, "label"] &, corners];
gOf = AssociationMap[cget[#, "g"] &, corners];
briefC = {-Global`r (Global`Qv[2] + Global`Qv[4] + Global`Qv[8]), Global`r (Global`Qv[2] + Global`Qv[4] + Global`Qv[8]), -Global`Qv[1]/2 - 2 Global`Qv[2],
   -3 Global`Qv[1]/2, -2 Global`Qv[4] - Global`Qv[5]/2, -3 Global`Qv[5]/2 - 2 Global`Qv[6]/3, -4 Global`Qv[6]/3 - 3 Global`Qv[7]/4, -5 Global`Qv[7]/4, -2 Global`Qv[8]};
briefLam = {(1 - Global`r)^2, (1 + Global`r)^2, -1/4, 4/27, -1/4, 4/27, -27/256, 256/3125, -1/4};
chk["corner table = the brief's table: labels (6, 1, 4', 2', 5, 4, 3, 2, 3'), models (C, C, A1, A2, A1, A2, A3, A4, A1), levels (199, 199, 200, 204, 201, 203, 206, 210, 202), g (5/2, 5/2, 2, 3, 2, 2, 2, 2, 4), lambda*, c_p (exact symbolic equality)",
  Values[labelOf] === {"6", "1", "4'", "2'", "5", "4", "3", "2", "3'"} && (cget[#, "model"] & /@ corners) === {"C", "C", "A1", "A2", "A1", "A2", "A3", "A4", "A1"} &&
   Values[levelOf] === {199, 199, 200, 204, 201, 203, 206, 210, 202} && Values[gOf] === {5/2, 5/2, 2, 3, 2, 2, 2, 2, 4} &&
   AllTrue[Range[9], Expand[cget[corners[[#]], "lambdaStar"] - briefLam[[#]]] === 0 &] && AllTrue[Range[9], Expand[cget[corners[[#]], "c"] - briefC[[#]]] === 0 &]];
chk["corner table: arms (node 3, node 3, {2,1}, {2,1}, {4,5,6,7} x 4, {8}), cornerOfLabel the inverse of the label column, conventions d = (2,1,1,2,1,1,1,3), marks (2,4,6,5,4,3,2,3), a9 = -337500, levelsSum = 1824 = K_0",
  (cget[#, "arm"] & /@ corners) === {"node 3", "node 3", {2, 1}, {2, 1}, {4, 5, 6, 7}, {4, 5, 6, 7}, {4, 5, 6, 7}, {4, 5, 6, 7}, {8}} &&
   AllTrue[corners, cor["cornerOfLabel"][labelOf[#]] === # &] && cor["conventions"]["d"] === {2, 1, 1, 2, 1, 1, 1, 3} &&
   cor["conventions"]["marks"] === {2, 4, 6, 5, 4, 3, 2, 3} && cor["conventions"]["a9"] === -337500 && cor["conventions"]["levelsSum"] === 1824 && Total[Values[levelOf]] === 1824 && Kst[[1]] === 1824];
aCorners = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
argShift = Join[<|"C-" -> 0, "C+" -> 0|>, AssociationMap[If[cget[#, "lambdaStar"] < 0, 1, 0] &, aCorners]];
lamAbs = AssociationMap[Abs[cget[#, "lambdaStar"]] &, aCorners];
chk["log lambda*_can: A corners log|lambda*| + i pi [lambda* < 0] (exp and Im exact); C-: 2 Log[1 - r], C+: 2 Log[1 + r]",
  AllTrue[aCorners, (Exp[cget[#, "logLambdaStarCanonical"]] === cget[#, "lambdaStar"] && Im[cget[#, "logLambdaStarCanonical"]] === Pi argShift[#] &&
       Re[cget[#, "logLambdaStarCanonical"]] === Log[lamAbs[#]]) &] &&
   cget["C-", "logLambdaStarCanonical"] === 2 Log[1 - Global`r] && cget["C+", "logLambdaStarCanonical"] === 2 Log[1 + Global`r]];
levelsAll = Union[Values[levelOf]];
levelMult = Sort[Values[levelOf]];
marks = cor["conventions"]["marks"]; ddv = cor["conventions"]["d"];

tr = Global`pkgGet[trackFile];
chk["run-1 track state-B.m has the sha256 " <> pinTrack <> "; its branch order (1, 2, 2', 3, 3', 4, 4', 5, 6) = trackerOrder of the corner table = the certificate's label order",
  hashOf[trackFile] === pinTrack && tr["names"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && tr["names"] === cor["conventions"]["trackerOrder"] &&
   tr["d"] === {2, 1, 1, 2, 1, 1, 1, 3}];
smp = tr["samples"]; trNames = tr["names"];

(* ====================================== B. arithmetic ====================================== *)
coefBalls[t_, B_] := Module[{qb = bExpR[t], qi = bExpR[-t]},
   Table[Module[{Bm = B[[m + 1]], Km = Kst[[m + 1]], acc, acc2},
     acc = Bm[[Km + 1]];
     Do[acc = bAdd[bMul[acc, qb], Bm[[k + 1]]], {k, Km - 1, 0, -1}];
     If[Km >= 1,
      acc2 = bConj[Bm[[Km + 1]]];
      Do[acc2 = bAdd[bMul[acc2, qi], bConj[Bm[[k + 1]]]], {k, Km - 1, 1, -1}];
      acc = bAdd[acc, bMul[acc2, qi]]];
     acc], {m, 0, 9}]];
(* B0 (numerical): the Horner balls follow the certificate's convention: the certificate's own VTCCoefNum (vt-core.wl) lies in them *)
Global`pkgGet[FileNameJoin[{myDir, "vt-core.wl"}]];
VTCore`VTCInit[cd];
Module[{ok = True, worst = 0},
  Do[Module[{A = coefBalls[tq, Bst], cn = VTCore`VTCCoefNum[tq, 450]},
     Do[Module[{d = Abs[N[A[[m + 1, 1]], 450] - cn[[m + 1]]]}, worst = Max[worst, N[d/Abs[cn[[m + 1]]], 5]];
        If[! (d <= N[A[[m + 1, 2]], 450] + 10^-300 Abs[cn[[m + 1]]]), ok = False]], {m, 0, 9}]], {tq, {5, 20}}];
  chk["B0 NUMERICAL convention check: at t = 5 and 20 the certificate's VTCCoefNum (vt-core.wl, 450 digits) lies in the Horner balls a_m(t) (q = e^t, B_{m,-k} = conj B_{m,k}); worst relative difference " <> ToString[N[worst, 3], InputForm], ok]];
(* numerical roots (NOT rigorous: only the centres of the squares come from here) *)
rootLogsNum[A_] := Module[{cN = N[A[[All, 1]], 420], rts},
   rts = xx /. NSolve[cN . xx^Range[0, 9] == 0, xx, WorkingPrecision -> 380];
   SortBy[Log[rts], N[Re[#], 30] &]];
dyadic[l_] := Round[Re[l] 2^400]/2^400 + I Round[Im[l] 2^400]/2^400;
(* the Krawczyk test on the square of centre xc and half-width rho *)
krawTest[A_, xc_, rho_] := Module[{e1, pw, aE, fx, fd, fxH, fdH, fdp, cpre, eta, etaP, etaH, tt, kap, ok, eAbs},
   e1 = bExp[{xc, 0}];
   If[e1 === $Failed, Print["krawTest: bExp failed"]; Abort[]];
   (* power sums *)
   pw = NestList[bMul[#, e1] &, {1, 0}, 9];
   aE = Table[bMul[A[[m + 1]], pw[[m + 1]]], {m, 0, 9}];
   fx = Fold[bAdd, {0, 0}, aE];
   fd = Fold[bAdd, {0, 0}, Table[bScale[aE[[m + 1]], m], {m, 1, 9}]];
   (* Horner in E = e^xc *)
   fxH = A[[10]]; Do[fxH = bAdd[bMul[fxH, e1], A[[m + 1]]], {m, 8, 0, -1}];
   fdp = bScale[A[[10]], 9]; Do[fdp = bAdd[bMul[fdp, e1], bScale[A[[m + 1]], m]], {m, 8, 1, -1}];
   fdH = bMul[fdp, e1];
   cpre = bRound[{1/fd[[1]], 0}][[1]];
   (* each enclosure contains f(xc) resp. f'(xc) for every member of the coefficient balls: the smaller upper bound is valid *)
   etaP = bAbsUp[bMul[{cpre, 0}, fx]]; etaH = bAbsUp[bMul[{cpre, 0}, fxH]]; eta = Min[etaP, etaH];
   eAbs = bAbsUp[e1];
   tt = 3 rho Min[Sum[m^2 bAbsUp[aE[[m + 1]]], {m, 1, 9}], Sum[m^2 bAbsUp[A[[m + 1]]] eAbs^m, {m, 1, 9}]];
   kap = Min[bAbsUp[bSub[{1, 0}, bMul[{cpre, 0}, fd]]], bAbsUp[bSub[{1, 0}, bMul[{cpre, 0}, fdH]]]] + bAbsUp[{cpre, 0}] tt;
   ok = TrueQ[rho > 0 && 27 rho <= 1 && eta + 3/2 rho kap < rho];
   <|"ok" -> ok, "eta" -> eta, "kappa" -> kap, "rstar" -> If[ok, eta/(1 - kap), Infinity], "Kratio" -> (eta + 3/2 rho kap)/rho, "etaScheme" -> If[etaH < etaP, "Horner", "powers"]|>];
rhoFor[eta_] := Module[{k = Ceiling[Log2[N[2 eta, 40]]]}, While[2^k < 2 eta, k++]; While[2^(k - 1) >= 2 eta, k--]; 2^k];
mkSquare[xc_, rho_] := <|"reL" -> {Re[xc] - rho, Re[xc] + rho}, "imL" -> {Im[xc] - rho, Im[xc] + rho}|>;
rDn[x_] := If[x <= 0, 0, Module[{s = 30 - (BitLength[Numerator[x]] - BitLength[Denominator[x]])}, Floor[x 2^s]/2^s]];
(* pi bounds (Machin, vt-arith) *)
piB = bPi[]; piLo = Re[piB[[1]]] - piB[[2]]; piHi = Re[piB[[1]]] + piB[[2]];
chk["pi ball: 314159/100000 < piLo <= pi <= piHi < 314160/100000 and piHi - piLo < 10^-100", 314159/100000 < piLo < piHi < 314160/100000 && piHi - piLo < 10^-100];
iPiB = bMul[{I, 0}, piB];
mulPi[q_] := If[q >= 0, {q piLo, q piHi}, {q piHi, q piLo}];      (* certified bounds of q pi, q rational *)
inStrip[sq_] := sq["imL"][[1]] > -piLo && sq["imL"][[2]] < piLo;     (* -pi < Im l < pi on the whole square *)
levelFind[sq_, t_, levs_] := Select[levs, (# t - 3 <= sq["reL"][[1]] && sq["reL"][[2]] <= # t + 1) &];
offsetOK[p_, sq_, t_, lamA_] := Module[{lo = sq["reL"][[1]] - levelOf[p] t, hi = sq["reL"][[2]] - levelOf[p] t},
   If[MemberQ[{"C-", "C+"}, p], lo > -1/4 && hi < 1/4,
    Module[{lb = bLogR[lamA[p]], lgLo, lgHi}, lgLo = Re[lb[[1]]] - lb[[2]]; lgHi = Re[lb[[1]]] + lb[[2]];
     lo - lgHi > -1/10 && hi - lgLo < 1/10]]];
phaseOK[p_, sq_, shiftA_] := Module[{ph = cget[p, "phaseOverPi"] + shiftA[p], lo = sq["imL"][[1]], hi = sq["imL"][[2]], k, tgt},
   k = Round[N[((lo + hi)/2 - ph Pi)/(2 Pi), 40]];
   tgt = mulPi[ph + 2 k];
   (lo - tgt[[2]] > -1/10) && (hi - tgt[[1]] < 1/10)];
reDisjoint[sqs_] := Module[{iv = SortBy[sqs[[All, "reL"]], First]}, AllTrue[Partition[iv, 2, 1], #[[1, 2]] < #[[2, 1]] &]];
assignCorners[sqs_, t_] := Module[{lv = levelFind[#, t, levelsAll] & /@ sqs, ok, cs},
   ok = AllTrue[lv, Length[#] == 1 &] && Sort[Flatten[lv]] === levelMult;
   If[! ok, Return[<|"ok" -> False, "levels" -> lv|>, Module]];
   cs = Table[Module[{L = lv[[j, 1]]},
      If[L == 199,
       Module[{other = First[Complement[Flatten[Position[lv, {199}]], {j}]]},
        If[sqs[[j]]["reL"][[1]] > sqs[[other]]["reL"][[2]], "C+", If[sqs[[j]]["reL"][[2]] < sqs[[other]]["reL"][[1]], "C-", "undecided"]]],
       First[Select[aCorners, levelOf[#] == L &]]]], {j, Length[sqs]}];
   <|"ok" -> (Sort[cs] === Sort[corners]), "levels" -> Flatten[lv], "corners" -> cs|>];
(* ---- the first-order log in ball arithmetic ---- *)
(* polynomial expressions of the corner table in r and Qv[k] with rational coefficients, evaluated on balls *)
evalB[x_, rB_, QB_] := Which[
   ExactNumberQ[x] && Im[x] == 0, {x, 0},
   x === Global`r, rB,
   MatchQ[x, Global`Qv[_Integer]], QB[[x[[1]]]],
   Head[x] === Plus, Fold[bAdd, evalB[#, rB, QB] & /@ (List @@ x)],
   Head[x] === Times, Fold[bMul, evalB[#, rB, QB] & /@ (List @@ x)],
   MatchQ[x, Power[_, _Integer?Positive]], bPow[evalB[x[[1]], rB, QB], x[[2]]],
   True, (Print["evalB: unsupported ", x]; Abort[])];
(* principal log(1 + z) on a ball z with |z| <= 1/2: partial sum in ball arithmetic plus the tail bound zb^(N+1)/((N+1)(1 - zb)) *)
log1pB[z_] := Module[{zb = bAbsUp[z], nn = 1, pw = z, S = z, tail},
   If[! (zb <= 1/2), Print["log1pB: |z| too large ", N[zb]]; Abort[]];
   While[zb^(nn + 1)/((nn + 1) (1 - zb)) > 2^(-VTArith`$VTBits - 20), nn++];
   Do[pw = bMul[pw, z]; S = bAdd[S, bScale[pw, (-1)^(k + 1)/k]], {k, 2, nn}];
   tail = rUp[zb^(nn + 1)/((nn + 1) (1 - zb))];
   bRound[{S[[1]], S[[2]] + tail}]];
rQB[t_] := {bMul[bCis2Pi[1/40], bExpR[-t/2]], Table[bMul[bCis2Pi[marks[[k]]/120], bExpR[-ddv[[k]] t]], {k, 8}]};
ell1B[p_, t_, opts___] := Module[{rq = rQB[t], rB, QB, cB, llB, dropC = MemberQ[{opts}, "dropC"]},
   {rB, QB} = rq;
   cB = evalB[cget[p, "c"], rB, QB];
   llB = Which[p === "C-", bScale[log1pB[bScale[rB, -1]], 2], p === "C+", bScale[log1pB[rB], 2],
     True, If[cget[p, "lambdaStar"] < 0, bAdd[bLogR[lamAbs[p]], iPiB], bLogR[lamAbs[p]]]];
   bAdd[bAdd[{levelOf[p] t, 0}, bScale[iPiB, cget[p, "phaseOverPi"]]], If[dropC, llB, bAdd[llB, log1pB[cB]]]]];
remB[p_, t_] := Module[{rq = rQB[t]}, evalB[cget[p, "remainderLead"], rq[[1]], rq[[2]]]];
(* the certified theta test of one root: l* in the ball {xc, rstar} *)
thetaTest[p_, t_, rt_, opts___] := Module[{eB = ell1B[p, t, opts], RB = remB[p, t], mM, thB, dev, low},
   mM = Round[N[(Im[rt["xc"]] - Im[eB[[1]]])/(2 Pi), 40]];
   thB = bSub[bSub[{rt["xc"], rUp[rt["rstar"]]}, eB], bScale[iPiB, 2 mM]];
   dev = bAbsUp[bSub[thB, RB]]; low = bAbsLow[RB];
   <|"ok" -> TrueQ[low > 0 && dev < low/2], "M" -> mM, "thetaUp" -> rUp[bAbsUp[thB]], "thetaLow" -> rDn[bAbsLow[thB]],
     "devRel" -> If[low > 0, rUp[dev/low], Infinity], "theta" -> thB, "R" -> RB|>];

(* ====================================== C. the run-1 track (NUMERICAL) ====================================== *)
logsAt[i_] := Log[smp[[i, 2]]];
trackLogs[t_] := Module[{pos = Flatten[Position[smp[[All, 1]], x_ /; x == t]], ts, idx, Ls, unw},
   If[Length[pos] == 1, Return[{"exact", logsAt[pos[[1]]], {smp[[pos[[1]], 1]]}}, Module]];
   ts = N[smp[[All, 1]], 30];
   idx = Sort[Take[Ordering[Abs[ts - t]], 4]];
   Ls = logsAt /@ idx;
   unw = Table[Ls[[j]] + 2 Pi I Round[(Im[Ls[[1]]] - Im[Ls[[j]]])/(2 Pi)], {j, 4}];
   {"interp", Table[InterpolatingPolynomial[Transpose[{SetPrecision[ts[[idx]], 40], unw[[All, b]]}], Global`xx] /. Global`xx -> t, {b, 9}], smp[[idx, 1]]}];
(* match each centre to the track's nine values: exact sample time |dRe| < 1e-30, |dIm| < 1e-25 (mod 2 pi), next Re gap > 1e-6;
   interpolated (4-point Lagrange in t on the four nearest samples; interpolation error measured at t = 6 <= 7e-9): 1e-7, 1e-7, 1e-3 *)
matchTrack[tq_, xcs_] := Module[{tk = trackLogs[tq], tolRe, tolIm, tolGap, lu, au},
   {tolRe, tolIm, tolGap} = If[tk[[1]] === "exact", {10^-30, 10^-25, 10^-6}, {10^-7, 10^-7, 10^-3}];
   lu = Re[tk[[2]]]; au = Im[tk[[2]]];
   Table[Module[{dRe = Abs[N[Re[x], 60] - lu], dIm, good, second},
      dIm = Abs[Mod[N[Im[x], 60] - au + Pi, 2 Pi] - Pi];
      good = Flatten[Position[Transpose[{dRe, dIm}], {a_, b_} /; a < tolRe && b < tolIm]];
      second = Sort[dRe][[2]];
      <|"label" -> If[Length[good] == 1 && second > tolGap, trNames[[good[[1]]]], None], "mode" -> tk[[1]], "from" -> tk[[3]],
        "dRe" -> N[Min[dRe], 3], "dIm" -> N[Min[dIm], 3], "gap" -> N[second, 3]|>], {x, xcs}]];

(* ====================================== D. the certified squares ====================================== *)
section["D  Krawczyk squares at t in {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20}"];
times = {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20};
results = <||>;
Do[Module[{tq = t, A, lg, xcs, roots, asg, mt, relRad, th},
   A = coefBalls[tq, Bst];
   relRad = Max[Table[A[[m + 1, 2]]/bAbsLow[{A[[m + 1, 1]], 0}], {m, 0, 8}]];
   lg = rootLogsNum[A];
   xcs = dyadic /@ lg;
   roots = Table[Module[{xc = xcs[[j]], k0, rho, kr, tries = 0},
       k0 = krawTest[A, xc, 1/2^2000];
       rho = rhoFor[k0["eta"]];
       kr = krawTest[A, xc, rho];
       While[! kr["ok"] && tries < 3, tries++; rho = 4 rho; kr = krawTest[A, xc, rho]];
       Join[<|"xc" -> xc, "rho" -> rho, "tries" -> tries|>, kr, mkSquare[xc, rho]]], {j, 9}];
   asg = assignCorners[roots, tq];
   mt = matchTrack[tq, xcs];
   th = If[TrueQ[asg["ok"]], Table[If[roots[[j]]["ok"], thetaTest[asg["corners"][[j]], tq, roots[[j]]], <|"ok" -> False|>], {j, 9}], ConstantArray[<|"ok" -> False|>, 9]];
   results[tq] = <|"A" -> A, "roots" -> roots, "assign" -> asg, "track" -> mt, "relRad" -> relRad, "theta" -> th|>;
   Print["  t = ", tq, ": coefficient balls relative radius <= ", N[relRad, 3], ";  Krawczyk ", Count[roots, _?(#["ok"] &)], "/9;  levels ", asg["levels"],
     ";  corners ", Lookup[asg, "corners", "-"], ";  track ", mt[[1]]["mode"], " ", N[mt[[1]]["from"], 6], tm[]];
   Do[Module[{rt = roots[[j]], p = Lookup[asg, "corners", ConstantArray["?", 9]][[j]]},
      Print["     ", StringPadRight[p, 6], " label ", StringPadRight[Lookup[labelOf, p, "?"], 3], " track ", StringPadRight[ToString[mt[[j]]["label"]], 4],
        " l = ", N[rt["xc"], 20], "  rho = ", N[rt["rho"], 3], "  eta/rho = ", N[rt["eta"]/rt["rho"], 4], "  kappa = ", N[rt["kappa"], 3],
        "  K/X = ", N[rt["Kratio"], 4], "  |dRe| ", mt[[j]]["dRe"], " |dIm| ", mt[[j]]["dIm"], " next ", mt[[j]]["gap"],
        "  M ", th[[j]]["M"], "  |theta| in [", N[th[[j]]["thetaLow"], 4], ", ", N[th[[j]]["thetaUp"], 4], "]  |theta-R|/|R| <= ", N[th[[j]]["devRel"], 3]]], {j, 9}]],
  {t, times}];

allRoots = Flatten[Table[results[t]["roots"], {t, times}]];
allTheta = Flatten[Table[results[t]["theta"], {t, times}]];
chk["at every tested t and for all nine roots the Krawczyk test passes: f(l) = D(e^l; t) has exactly one zero in X_b(t), simple (90 squares)",
  Length[allRoots] == 90 && AllTrue[allRoots, #["ok"] &]];
Print["  half-widths rho: from ", N[Min[allRoots[[All, "rho"]]], 3], " to ", N[Max[allRoots[[All, "rho"]]], 3], ";  largest K/X ", N[Max[allRoots[[All, "Kratio"]]], 4],
  ";  largest kappa ", N[Max[allRoots[[All, "kappa"]]], 3], ";  largest r* ", N[Max[allRoots[[All, "rstar"]]], 3], ";  retries ", Total[allRoots[[All, "tries"]]]];
chk["at every t the nine Re-intervals are pairwise disjoint (exact): the squares are pairwise disjoint modulo 2 pi i, the nine roots have distinct moduli, hence (degree 9) they are ALL the roots of D(.; t), all simple",
  AllTrue[times, reDisjoint[results[#]["roots"]] &]];
chk["every square lies in -pi < Im l < pi (pi ball): the zero in X_b(t) is the PRINCIPAL log of its root, and exp(X_b(t)) contains exactly one root of D(.; t)",
  AllTrue[allRoots, inStrip]];
chk["every square has half-width rho <= 1/27 (needed for e^x - 1 <= 2x with m <= 9) and the level windows [L t - 3, L t + 1] of the eight levels are pairwise disjoint at every tested t",
  AllTrue[allRoots, #["rho"] <= 1/27 &] && AllTrue[times, Function[tq, AllTrue[Partition[levelsAll, 2, 1], #[[1]] tq + 1 < #[[2]] tq - 3 &]]]];
chk["corner by level: at every t each root lies in exactly one level window, the levels found are {199, 199, 200, 201, 202, 203, 204, 206, 210}, the C pair is ordered by Re l (C+ the larger), and the nine corners are distinct",
  AllTrue[times, results[#]["assign"]["ok"] &]];
cornerAt[tq_] := results[tq]["assign"]["corners"];
chk["corner table consistency (certified): |Re l - L t - log|lambda*|| < 1/10 for the seven A corners and |Re l - L t| < 1/4 for C+-, on every square",
  AllTrue[times, Function[tq, AllTrue[Range[9], offsetOK[cornerAt[tq][[#]], results[tq]["roots"][[#]], tq, lamAbs] &]]]];
chk["corner table consistency (certified, pi ball): Im l - pi (phase_p/pi + [lambda*_p < 0]) lies in 2 pi Z + (-1/10, 1/10) on every square",
  AllTrue[times, Function[tq, AllTrue[Range[9], phaseOK[cornerAt[tq][[#]], results[tq]["roots"][[#]], argShift] &]]]];
chk["FIRST-ORDER LOG (certified, ball arithmetic): for all 90 roots theta_b = l* - ell1_b(t) - 2 pi i M_b satisfies |theta_b - R_b| < |R_b|/2, R_b = remainderLead of the corner table (order s^(2 g_b))",
  Length[allTheta] == 90 && AllTrue[allTheta, #["ok"] &]];
Print["  largest certified |theta - R|/|R|: ", N[Max[allTheta[[All, "devRel"]]], 4], " (", Module[{i = Ordering[allTheta[[All, "devRel"]], -1][[1]]},
   {times[[Quotient[i - 1, 9] + 1]], Flatten[Table[cornerAt[t], {t, times}]][[i]]}], ")"];
chk["the lift integers M_b of the PRINCIPAL logs are the same at all ten times for each corner (numerical choice; the certified statement holds for them)",
  AllTrue[corners, Function[p, Length[Union[Table[results[t]["theta"][[Position[cornerAt[t], p][[1, 1]]]]["M"], {t, times}]]] == 1]]];
chk["NUMERICAL (run-1 track): every root matches exactly one of the track's nine values at the same t (exact samples at t = 5, 6, 7, 8, 10, 12, 15, 20: |dRe| < 1e-30, |dIm| < 1e-25; 4-point interpolation at 21/4, 11/2: 1e-7, 1e-7), and the track's label = the label of the corner found by level",
  AllTrue[times, Function[tq, AllTrue[Range[9], (results[tq]["track"][[#]]["label"] =!= None && results[tq]["track"][[#]]["label"] === labelOf[cornerAt[tq][[#]]]) &]]]];

(* ====================================== E. numerical summary ====================================== *)
section["E  NUMERICAL summary (not part of the certificate): |theta_b|/s^(2 g_b), |R_b|/s^(2 g_b), M_b"];
Do[Module[{rows = Table[Module[{j = Position[cornerAt[t], p][[1, 1]], th, sv = N[Exp[-t/2], 40]}, th = results[t]["theta"][[j]];
       {N[th["thetaUp"]/sv^(2 gOf[p]), 5], N[bAbsUp[th["R"]]/sv^(2 gOf[p]), 5], th["M"]}], {t, times}]},
   Print["  ", StringPadRight[p, 6], " M = ", Union[rows[[All, 3]]], "  |theta|/s^(2g) at t = ", times, ": ", rows[[All, 1]], "   |R|/s^(2g): ", Union[Round[rows[[All, 2]], 10^-4]]]], {p, corners}];

(* ====================================== F. controls ====================================== *)
section["F  controls"];
(* F1: squares shifted off the root by 3 rho (in Re and in Im) fail the Krawczyk test *)
Do[Module[{tq = t, A = results[t]["A"], rs = results[t]["roots"], nRe, nIm},
   nRe = Count[rs, rt_ /; ! krawTest[A, rt["xc"] + 3 rt["rho"], rt["rho"]]["ok"]];
   nIm = Count[rs, rt_ /; ! krawTest[A, rt["xc"] + 3 I rt["rho"], rt["rho"]]["ok"]];
   ctrl["t = " <> ToString[tq] <> ": with the centre moved by 3 rho (Re) the Krawczyk test fails for " <> ToString[nRe] <> " of 9 roots, moved by 3 rho i (Im) for " <> ToString[nIm] <> " of 9",
    nRe == 9 && nIm == 9]], {t, {6, 20}}];
(* F1b: tightness: rho/8 at the same centre fails for every square (eta > rho/4 by the choice of rho) *)
Module[{n8 = Total[Table[Count[results[t]["roots"], rt_ /; ! krawTest[results[t]["A"], rt["xc"], rt["rho"]/8]["ok"]], {t, times}]]},
  Print["  eta from Horner for ", Count[allRoots, rt_ /; rt["etaScheme"] === "Horner"], " of 90 squares (",
   Union[Flatten[Table[Pick[cornerAt[t], results[t]["roots"][[All, "etaScheme"]], "Horner"], {t, times}]]], "), from power sums for the others"];
  ctrl["tightness: with rho/8 at the same centre the Krawczyk test fails for " <> ToString[n8] <> " of 90 squares (the squares are as small as the arithmetic allows, up to the factor < 4 of the power-of-2 choice)", n8 == 90]];
(* F2: a coefficient ball with a MOVED centre (B_{0,1824} + 2^-200; the true value is then outside the ball) makes the stored squares fail *)
topPert[shift_, rad_] := ReplacePart[Bst, {1, Kst[[1]] + 1} -> {Bst[[1, Kst[[1]] + 1, 1]] + shift, rad}];
Print["  B_{0,1824} = ", N[Bst[[1, Kst[[1]] + 1]], 12], " (the top coefficient of a_0)"];
Module[{Bp = topPert[2^-200, Bst[[1, Kst[[1]] + 1, 2]]], Ap, rs = results[6]["roots"], bad},
  Ap = coefBalls[6, Bp];
  bad = Select[Range[9], ! krawTest[Ap, rs[[#]]["xc"], rs[[#]]["rho"]]["ok"] &];
  Print["  moved centre: the stored t = 6 squares fail for the corners ", cornerAt[6][[bad]]];
  ctrl["t = 6: with the centre of the coefficient ball B_{0,1824} moved by 2^-200 (>> its radius) the stored squares fail the Krawczyk test (" <> ToString[Length[bad]] <> " of 9)", Length[bad] >= 1]];
(* F3: the same ball with an INFLATED radius 2^-200 (it still contains the true value) makes the stored squares fail: the radii enter eta *)
Module[{Bp = topPert[0, 2^-200], Ap, rs = results[20]["roots"], bad},
  Ap = coefBalls[20, Bp];
  bad = Select[Range[9], ! krawTest[Ap, rs[[#]]["xc"], rs[[#]]["rho"]]["ok"] &];
  Print["  inflated radius: the stored t = 20 squares fail for the corners ", cornerAt[20][[bad]]];
  ctrl["t = 20: with the radius of B_{0,1824} inflated to 2^-200 the stored squares fail the Krawczyk test (" <> ToString[Length[bad]] <> " of 9)", Length[bad] >= 1]];
(* F4: a coefficient moved by 10^-20: Krawczyk certifies the roots of the WRONG polynomial; the run-1 track (independent of the coefficient file)
   detects it (and kr8-h1.wls's X3 detects the moved ball exactly: its control D2) *)
Module[{Bp = topPert[10^-20, Bst[[1, Kst[[1]] + 1, 2]]], Ap, lg, xcs, okK, mt, nBad},
  Ap = coefBalls[10, Bp]; lg = rootLogsNum[Ap]; xcs = dyadic /@ lg;
  okK = Count[xcs, x_ /; Module[{k0 = krawTest[Ap, x, 1/2^2000]}, krawTest[Ap, x, rhoFor[k0["eta"]]]["ok"]]];
  mt = matchTrack[10, xcs]; nBad = Count[mt, a_ /; a["label"] === None];
  Print["  B_{0,1824} + 10^-20 at t = 10: Krawczyk certifies ", okK, " of 9 roots of the perturbed polynomial; the track matches ", 9 - nBad, " of 9 (|dRe| ", mt[[All, "dRe"]], ")"];
  ctrl["t = 10: the polynomial with B_{0,1824} moved by 10^-20 has certified roots (" <> ToString[okK] <> "/9) that the run-1 track does not match (" <> ToString[nBad] <> " unmatched): the track comparison at 1e-30 tests the coefficient data", nBad >= 1]];
(* F5: disjointness: a duplicated square, and the C+ square widened over the C- square, fail *)
Module[{rs = results[20]["roots"], cs = cornerAt[20], iP, iM, dup, wid, w},
  iP = First[Flatten[Position[cs, "C+"]]]; iM = First[Flatten[Position[cs, "C-"]]];
  dup = ReplacePart[rs, iP -> rs[[iM]]];
  w = 2 Re[rs[[iP]]["xc"] - rs[[iM]]["xc"]];
  wid = ReplacePart[rs, iP -> Join[rs[[iP]], <|"reL" -> {Re[rs[[iP]]["xc"]] - w, Re[rs[[iP]]["xc"]] + w}|>]];
  ctrl["t = 20: the square list with the C+ square replaced by the C- square fails the disjointness test", ! reDisjoint[dup]];
  ctrl["t = 20: the C+ square widened in Re to half-width 2 |Re(l_C+ - l_C-)| (" <> ToString[N[w, 3]] <> ") fails the disjointness test", ! reDisjoint[wid]]];
(* F6: wrong level windows and a wrong level fail the corner assignment *)
ctrl["t = 6: the level windows evaluated at t + 1 = 7 (wrong time) assign no corner set (assignment fails)", ! assignCorners[results[6]["roots"], 7]["ok"]];
Module[{lev2 = levelOf, sv = levelsAll, smv = levelMult, res},
  levelOf["p7"] = 209; levelsAll = Union[Values[levelOf]]; levelMult = Sort[Values[levelOf]];
  res = assignCorners[results[6]["roots"], 6];
  levelOf = lev2; levelsAll = sv; levelMult = smv;
  ctrl["t = 6: with the p7 level replaced by 209 the corner assignment fails", ! res["ok"]]];
chk["levels restored after the control", Values[levelOf] === {199, 199, 200, 204, 201, 203, 206, 210, 202} && levelsAll === {199, 200, 201, 202, 203, 204, 206, 210}];
(* F7: the phase check with the i pi of lambda* < 0 dropped fails for exactly the corners with lambda* < 0; the offset check with wrong |lambda*| *)
Module[{sh = Join[argShift, <|"E2&E1" -> 0, "E4&E5" -> 0, "E6&E7" -> 0, "p8" -> 0|>], bad},
  bad = Select[Range[9], ! phaseOK[cornerAt[8][[#]], results[8]["roots"][[#]], sh] &];
  ctrl["t = 8: with the i pi of lambda* < 0 dropped the phase check fails for " <> ToString[cornerAt[8][[bad]]], Sort[cornerAt[8][[bad]]] === Sort[{"E2&E1", "E4&E5", "E6&E7", "p8"}]]];
Module[{la = Join[lamAbs, <|"p1" -> 1/4, "E5&E6" -> 1/4|>], bad},
  bad = Select[Range[9], ! offsetOK[cornerAt[8][[#]], results[8]["roots"][[#]], 8, la] &];
  ctrl["t = 8: with |lambda*| = 1/4 for the A2 corners the offset check fails for " <> ToString[cornerAt[8][[bad]]], Sort[cornerAt[8][[bad]]] === Sort[{"p1", "E5&E6"}]]];
Module[{la = Join[lamAbs, <|"E6&E7" -> 256/3125, "p7" -> 27/256|>], bad},
  bad = Select[Range[9], ! offsetOK[cornerAt[5][[#]], results[5]["roots"][[#]], 5, la] &];
  ctrl["t = 5: with |lambda*| of the A3 and A4 corners swapped the offset check fails for " <> ToString[cornerAt[5][[bad]]], Sort[cornerAt[5][[bad]]] === Sort[{"E6&E7", "p7"}]]];
(* F8: the track at a wrong time does not match *)
Module[{mt = matchTrack[7, results[6]["roots"][[All, "xc"]]]},
  ctrl["the t = 6 roots against the track's sample at t = 7: no root matches", AllTrue[mt, #["label"] === None &]]];
Module[{mt = matchTrack[11/2, results[21/4]["roots"][[All, "xc"]]]},
  ctrl["the t = 21/4 roots against the track interpolated at t = 11/2: no root matches", AllTrue[mt, #["label"] === None &]]];
(* F9: a square pushed across -pi fails the strip test *)
Module[{rs = results[20]["roots"], cs = cornerAt[20], i0, sq, eps},
  i0 = Ordering[Abs[Im[rs[[All, "xc"]]]], -1][[1]]; sq = rs[[i0]];
  eps = sq["imL"][[1]] + piHi;
  Print["  the square of largest |Im l| at t = 20 is ", cs[[i0]], ": Im l - (-pi) <= ", N[eps, 4]];
  ctrl["t = 20: the " <> cs[[i0]] <> " square moved down by 2 (its lower Im end + piHi) leaves the strip -pi < Im l < pi", ! inStrip[Join[sq, <|"imL" -> sq["imL"] - 2 eps|>]]]];
(* F10: the theta test with the C+ and C- names swapped fails for both; with c_p dropped from ell1 it fails for all nine *)
Module[{rs = results[8]["roots"], cs = cornerAt[8], iP, iM, a, b},
  iP = First[Flatten[Position[cs, "C+"]]]; iM = First[Flatten[Position[cs, "C-"]]];
  a = thetaTest["C-", 8, rs[[iP]]]["ok"]; b = thetaTest["C+", 8, rs[[iM]]]["ok"];
  ctrl["t = 8: the first-order-log test with the C+ and C- squares exchanged fails for both", ! a && ! b]];
Module[{rs = results[8]["roots"], cs = cornerAt[8], bad},
  bad = Select[Range[9], ! thetaTest[cs[[#]], 8, rs[[#]], "dropC"]["ok"] &];
  ctrl["t = 8: the first-order-log test with Log(1 + c_p) dropped from ell1 fails for " <> ToString[Length[bad]] <> " of 9 corners", Length[bad] == 9]];
Module[{rs = results[5]["roots"], cs = cornerAt[5], bad},
  bad = Select[Range[9], ! thetaTest[cs[[#]], 5, Join[rs[[#]], <|"xc" -> rs[[#]]["xc"] + 10^-3|>]]["ok"] &];
  ctrl["t = 5: the first-order-log test on centres moved by 10^-3 (an error far above |theta|) fails for " <> ToString[Length[bad]] <> " of 9 corners", Length[bad] == 9]];

(* ====================================== G. output ====================================== *)
section["G  output data/kraw-squares.m"];
entryOf[t_, j_] := Module[{rt = results[t]["roots"][[j]], p = cornerAt[t][[j]], th = results[t]["theta"][[j]], mt = results[t]["track"][[j]], sv = N[Exp[-t/2], 40]},
   p -> <|"corner" -> p, "label" -> labelOf[p], "level" -> levelOf[p], "reL" -> rt["reL"], "imL" -> rt["imL"], "centre" -> {Re[rt["xc"]], Im[rt["xc"]]},
     "rho" -> rt["rho"], "rstar" -> rUp[rt["rstar"]], "eta" -> rUp[rt["eta"]], "kappa" -> rUp[rt["kappa"]], "krawczyk" -> rt["ok"],
     "M" -> th["M"], "thetaUp" -> th["thetaUp"], "thetaLow" -> th["thetaLow"], "devRelUp" -> th["devRel"], "thetaTest" -> th["ok"],
     "trackLabel" -> mt["label"], "trackMode" -> mt["mode"], "trackFrom" -> mt["from"],
     "thetaOverS2gNum" -> N[th["thetaUp"]/sv^(2 gOf[p]), 6]|>];
outData = <|"note" -> "agent v-kraw (E8 large radius, stage C1, workflow lr8c1; kr8-main.wls, 15 Oct 2026). For t in times and each corner p: the closed square X = [reL] + i [imL] in the plane of l = log Lambda (exact rationals; -pi < Im < pi, certified). CERTIFIED (hypothesis H1: the certificate's coefficient balls contain the exact coefficients of D; kr8-h1.wls proves H1-exact ==> H1): f(l) = D(e^l; t) has exactly one zero l* in X (Krawczyk; simple); |l* - centre| <= rstar; the nine squares at each t have pairwise disjoint Re-intervals, so the nine roots e^{l*} are all the roots of D(.; t) (degree 9), all simple, and the squares are pairwise disjoint modulo 2 pi i; l* = Log u (principal). The corner of each square: by its level (certified windows [L t - 3, L t + 1], the C pair by Re l, C+ the larger modulus), consistent with the corner table's leading modulus and phase (certified), and with its first-order log: theta = l* - ell1_p(t) - 2 pi i M (ell1 = L t + i pi phaseOverPi + log lambda*_can + Log(1 + c_p), r = e^{i pi/20 - t/2}, Q_k = e^{pi i marks_k/60 - d_k t}) satisfies thetaLow <= |theta| <= thetaUp and |theta - R| <= devRelUp |R| < |R|/2, R = remainderLead (certified, ball arithmetic; M chosen numerically, the bounds hold for that M). The run-1 track label (trackLabel; state-B.m samples: exact at t = 5, 6, 7, 8, 10, 12, 15, 20, 4-point interpolation at 21/4, 11/2) is NUMERICAL. eta, kappa, rstar, thetaUp, devRelUp: certified upper bounds rounded UP to 30 significant bits; thetaLow rounded DOWN. thetaOverS2gNum = thetaUp/s^(2 g_p) (numerical).",
   "agent" -> "v-kraw", "script" -> "kr8-main.wls", "date" -> DateString[],
   "coefFile" -> coefFile, "coefSha256" -> pinCoef, "exactSha256" -> pinExact, "h1Result" -> hashOf[h1File], "arith" -> "vt-arith.wl sha256 " <> pinArith <> ", $VTBits = " <> ToString[VTArith`$VTBits],
   "cornerTable" -> pinCorner, "track" -> pinTrack,
   "piBounds" -> {piLo, piHi}, "times" -> times, "corners" -> corners, "labelOf" -> labelOf,
   "squares" -> Association[Table[t -> Association[Table[entryOf[t, j], {j, 9}]], {t, times}]]|>;
outFile = FileNameJoin[{Global`pkgParentDirectory[myDir], "data", "kraw-squares.m"}];
Global`pkgPut[outData, outFile];
chk["data/kraw-squares.m written and read back identical (10 times x 9 corners, exact rational bounds, -pi < Im < pi)",
  Module[{bk = Global`pkgGet[outFile]}, bk === outData && Length[bk["squares"]] == 10 && AllTrue[Values[bk["squares"]], Length[#] == 9 &] &&
    AllTrue[Flatten[Table[Values[bk["squares"][t]], {t, times}]], (AllTrue[Join[#["reL"], #["imL"]], MatchQ[#, _Integer | _Rational] &] && #["imL"][[1]] > -piLo && #["imL"][[2]] < piLo) &]]];
Print["  wrote ", outFile, "  sha256 ", hashOf[outFile]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T00, 0.1], " s"];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
