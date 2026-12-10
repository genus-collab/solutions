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
(* vv-asm.wls -- agent v-ver (workflow lr8c1, E8 stage C1, review round 1), 15 Oct 2026.
   An INDEPENDENT exact check of the nine final corner files and of the global Step 5 (all 36 pairs), written from scratch (it shares no
   code with c1-pre's c1pre8-lib.wl / steps156-d.wls or with the corner agents' libraries).  EXACT RATIONAL ARITHMETIC in every decision.
   Inputs (read only): the corner table P/work/route2e8/lr8/a1/e8-corners.m (05571af1...), the nine files LR8C1/<agent>/data/enc-*.m, and
   (for information only) c1-pre's data/e8-steps156.m.
   V0  s0 = 41043/500000 > e^{-5/2}, certified by a DIFFERENT route from the agents' (e > E_lo from 1/k! partial sums, then e^5 > E_lo^5 >
       (1/s0)^2), with a control.
   V1  each file: corner, label, t0 = 5, s0, status, gb, cb, lamstar against the table; Epoly a polynomial in s with non-negative rational
       coefficients and all exponents >= 2 g_b; ell1 equals EXACTLY L t + i pi phaseOverPi + logLamStarCan + Log(1 + c(t)) (canonical forms
       of the logarithms), and exp(ell1) = kappa_p lambda*_p (1 + c_p) along the path.
   V2  Step 5 for the 35 pairs on different levels with my own bounds: |log y| by the artanh series with an explicit tail;
       |Re Log(1 + c)| <= -log(1 - cbar) and |log|1 -+ r|^2| <= -2 log(1 - s) by the log series with an explicit tail.
   V3  the C pair: Re(ell1_C+ - ell1_C-) - E_C+ - E_C- >= B s for all t >= 5 with B > 0, pi < 22/7 (Dalzell's integral, exact) and the
       alternating cosine series.
   V4  Step 6 constants (Ebar < 3 < pi; cbar(s0) < 1/2; s0 < 1/2); the count of pairs (36 = 35 + 1).
   Controls: a file with a 2 pi i-shifted ell1; an Epoly with a term below 2 g_b; an s0 below e^{-5/2}; a wrong level; Ebar = margin/2 on the
   smallest margin; a too small log bound; the C pair with a large E; a wrong pi bound. *)
$HistoryLength = 0;
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
vDir = StringReplace[Global`pkgParentDirectory[myDir], "\\" -> "/"] <> "/";
lr8c1 = StringReplace[Global`pkgParentDirectory[vDir], "\\" -> "/"] <> "/";
projDir = Global`pkgVProj;
nP = 0; nF = 0; nC = 0; nCs = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nC++; If[ok, nCs++; nP++, nF++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0 = AbsoluteTime[];
sec[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nn[x_] := N[x, 8];
Print["vv-asm.wls   ", DateString[], "   ", $Version, "   folder ", vDir];

(* ------------------------------------------------------------------ inputs ------------------------------------------------------------------ *)
cornerFile = projDir <> "/work/route2e8/lr8/a1/e8-corners.m";
chk["input: the corner table is e8-corners.m 05571af1...", sha[cornerFile] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
tab = Global`pkgGet[cornerFile]["corners"];
names = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
files = <|"C-" -> "c1-node/data/enc-Cminus.m", "C+" -> "c1-node/data/enc-Cplus.m", "E2&E1" -> "c1-cub/data/enc-E2E1.m", "p1" -> "c1-cub/data/enc-p1.m",
   "p8" -> "c1-cub/data/enc-p8.m", "E4&E5" -> "c1-quint/data/enc-E4E5.m", "E5&E6" -> "c1-quint/data/enc-E5E6.m", "E6&E7" -> "c1-a3/data/enc-E6E7.m",
   "p7" -> "c1-a4/data/enc-p7.m"|>;
(* the sha256 of the files the agents reported and that my byte-copy reruns regenerated (REPORT section 1) *)
expSha = <|"C-" -> "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c", "C+" -> "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33",
   "E2&E1" -> "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143", "p1" -> "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7",
   "p8" -> "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291", "E4&E5" -> "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683",
   "E5&E6" -> "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5", "E6&E7" -> "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304",
   "p7" -> "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"|>;
Do[Module[{f = lr8c1 <> files[p], g = vDir <> "rep/" <> files[p]},
   chk["input " <> p <> ": " <> files[p] <> " has sha256 " <> StringTake[expSha[p], 8] <> "... and my byte-copy rerun regenerated the same bytes (" <> FileNameTake[g] <> ")",
    sha[f] === expSha[p] && Global`pkgFileExistsQ[g] && sha[g] === expSha[p]]], {p, names}];
enc = Association[Table[p -> Global`pkgGet[lr8c1 <> files[p]], {p, names}]];

(* ------------------------------------------------------------------ V0 ------------------------------------------------------------------ *)
sec["V0  s0 > e^{-5/2} by an independent route"];
s0 = 41043/500000;
eLo = Sum[1/k!, {k, 0, 17}];                                (* e > eLo: partial sum of positive terms *)
cert0[x_] := (x > 0 && eLo^5 > (1/x)^2);                    (* e^5 > eLo^5 > 1/x^2  =>  e^{5/2} > 1/x  =>  e^{-5/2} < x *)
chk["V0: e > eLo = sum_{k<=17} 1/k! (positive terms) and eLo^5 > (1/s0)^2, so e^{-5/2} < s0 = 41043/500000", cert0[s0]];
ctrl["V0: s0 - 2/10^6 = 41042/500000 - .. (below e^{-5/2} = 0.0820849986..) is NOT certified", ! cert0[s0 - 2/10^6]];

(* ------------------------------------------------------------------ V1 ------------------------------------------------------------------ *)
sec["V1  the nine files against the corner table; ell1 exactly"];
marks = {2, 4, 6, 5, 4, 3, 2, 3}; dd = {2, 1, 1, 2, 1, 1, 1, 3};
Qrule[tt_] := Table[Qv[k] -> Exp[I Pi marks[[k]]/60 - dd[[k]] tt], {k, 8}];
rOf[tt_] := Exp[I Pi/20 - tt/2];
(* canonical form: logs of positive rationals into sums of logs of primes; other Log arguments expanded *)
logC[x_] := If[NumericQ[x] && Element[x, Rationals] && x > 0,
   Total[#[[2]] Log[#[[1]]] & /@ FactorInteger[Numerator[x]]] - Total[#[[2]] Log[#[[1]]] & /@ FactorInteger[Denominator[x]]], Log[Expand[x]]];
canon[e_] := Expand[e /. Log[x_] :> logC[x]];
ell1Of[a_, tt_] := If[Head[a["ell1"]] === Function, a["ell1"][tt], a["ell1"] /. Global`t -> tt];
formula[p_, tt_] := Module[{c = tab[p]},
   c["level"] tt + I Pi c["phaseOverPi"] + (c["logLambdaStarCanonical"] /. Global`r -> rOf[tt]) + Log[1 + (c["c"] /. Qrule[tt] /. Global`r -> rOf[tt])]];
ellOK[e_, p_] := Expand[canon[e] - canon[formula[p, tS]]] === 0;
epOK[Ep_, g_] := Module[{cr}, PolynomialQ[Ep, Global`s] && Complement[Variables[Ep], {Global`s}] === {} && (cr = CoefficientRules[Ep, {Global`s}];
     AllTrue[cr, (Head[#[[2]]] === Rational || IntegerQ[#[[2]]]) && #[[2]] >= 0 && #[[1, 1]] >= 2 g &])];
Do[Module[{a = enc[p], c = tab[p], e},
   e = ell1Of[a, tS];
   chk["V1 " <> p <> ": corner, label " <> c["label"] <> ", t0 = 5, s0 = 41043/500000, status CERTIFIED-LOCAL, gb = " <> ToString[c["g"], InputForm] <> ", cb and lamstar = the table's",
    a["corner"] === p && a["label"] === c["label"] && a["t0"] === 5 && a["s0"] === s0 && a["status"] === "CERTIFIED-LOCAL" && a["gb"] == c["g"] &&
     Expand[a["cb"] - c["c"]] === 0 && Expand[a["lamstar"] - c["lambdaStar"]] === 0];
   chk["V1 " <> p <> ": Epoly is a polynomial in s with non-negative exact rational coefficients and all exponents >= 2 g_b = " <> ToString[2 c["g"]], epOK[a["Epoly"], c["g"]]];
   chk["V1 " <> p <> ": ell1(t) = " <> ToString[c["level"]] <> " t + i pi (" <> ToString[c["phaseOverPi"], InputForm] <> ") + " <> ToString[InputForm[c["logLambdaStarCanonical"]]] <>
     " + Log(1 + c(t)) EXACTLY (not only mod 2 pi i: canonical forms of the logarithms agree)", ellOK[e, p]];
   chk["V1 " <> p <> ": exp(ell1(t)) = e^{L t + i pi phi} lambda*_p (1 + c_p(t)) along the path (r = e^{i pi/20} s, Q_k = e^{i pi marks_k/60} s^(2 d_k))",
    Simplify[Exp[e] - Exp[c["level"] tS + I Pi c["phaseOverPi"]] (c["lambdaStar"] /. Global`r -> rOf[tS]) (1 + (c["c"] /. Qrule[tS] /. Global`r -> rOf[tS]))] === 0]],
  {p, names}];
Module[{a = enc["E4&E5"], e},
  e = ell1Of[a, tS] + 2 Pi I;
  ctrl["V1: an ell1 shifted by 2 pi i (E4&E5) is rejected by the exact ell1 test", ! ellOK[e, "E4&E5"]];
  ctrl["V1: an Epoly with an extra term of order 2 g_b - 1 (E4&E5: + s^3) is rejected", ! epOK[a["Epoly"] + Global`s^3, 2]]];

(* ------------------------------------------------------------------ V2 ------------------------------------------------------------------ *)
sec["V2  Step 5 for the 35 pairs on different levels (independent bounds)"];
KK = 40; KL = 300;      (* run 1 used KL = 40: the tail of the artanh series for |z| = 0.848 (y = 3125/256) was 1e-6, above the 1e-30 tightness test *)
(* |log y| for a rational y > 0: 2 |artanh z|, z = (y - 1)/(y + 1), <= 2 (sum_{k<=K} |z|^(2k+1)/(2k+1) + |z|^(2K+3)/((2K+3)(1 - z^2))) *)
logAbsUp[y_] := Module[{z = Abs[(y - 1)/(y + 1)]}, 2 (Sum[z^(2 k + 1)/(2 k + 1), {k, 0, KL}] + z^(2 KL + 3)/((2 KL + 3) (1 - z^2)))];
logAbsLo[y_] := Module[{z = Abs[(y - 1)/(y + 1)]}, 2 Sum[z^(2 k + 1)/(2 k + 1), {k, 0, KL}]];   (* a lower bound of |log y| (positive terms) *)
(* -log(1 - x) for 0 <= x < 1: <= sum_{k<=K} x^k/k + x^(K+1)/((K+1)(1 - x)) (increasing in x) *)
mlogUp[x_] := Sum[x^k/k, {k, 1, KK}] + x^(KK + 1)/((KK + 1) (1 - x));
cbarOf[p_] := Module[{cr = CoefficientRules[Expand[enc[p]["cb"]], Join[Array[Qv, 8], {Global`r}]]}, Total[Abs[#[[2]]] s0^(#[[1]] . Join[2 dd, {1}]) & /@ cr]];
absLam[p_] := Abs[tab[p]["lambdaStar"] /. Global`r -> 0];
isC[p_] := MemberQ[{"C-", "C+"}, p];
cb0 = Association[Table[p -> cbarOf[p], {p, names}]];
chk["V2: cbar_p(s0) < 1/2 for every corner (from the files' cb; |Q_k| = s^(2 d_k), |r| = s exactly) and s0 < 1/2", AllTrue[Values[cb0], # < 1/2 &] && s0 < 1/2];
delta = Association[Table[p -> mlogUp[cb0[p]] + If[isC[p], 2 mlogUp[s0], 0], {p, names}]];
Ebar = Association[Table[p -> (enc[p]["Epoly"] /. Global`s -> s0), {p, names}]];
Print["  Ebar_p = Epoly_p(s0): ", Table[p -> ScientificForm[N[Ebar[p], 6], 4], {p, names}]];
Print["  delta_p(s0) (my bounds): ", Table[p -> nn[delta[p]], {p, names}]];
lev = Association[Table[p -> tab[p]["level"], {p, names}]];
mkPairs[levT_] := Flatten[Table[Module[{a = names[[i]], b = names[[j]]},
     If[levT[a] == levT[b], {}, Module[{lo = If[levT[a] < levT[b], a, b], hi = If[levT[a] < levT[b], b, a], U},
        U = logAbsUp[absLam[hi]/absLam[lo]];
        {<|"a" -> lo, "b" -> hi, "La" -> levT[lo], "Lb" -> levT[hi], "U" -> U, "m" -> (levT[hi] - levT[lo]) 5 - U - delta[lo] - delta[hi]|>}]]], {i, 9}, {j, i + 1, 9}], 2];
pairs = mkPairs[lev];
samePairs = Select[Subsets[names, {2}], lev[#[[1]]] == lev[#[[2]]] &];
chk["V2: 36 pairs of corners: 35 on different levels and exactly one on the same level (the C pair C-, C+ at 199)", Length[pairs] == 35 && samePairs === {{"C-", "C+"}}];
slack = Table[pr["m"] - Ebar[pr["a"]] - Ebar[pr["b"]], {pr, pairs}];
Do[If[pairs[[k]]["Lb"] - pairs[[k]]["La"] == 1, Print["  gap-1 pair ", pairs[[k]]["a"], " (", pairs[[k]]["La"], ") - ", pairs[[k]]["b"], " (", pairs[[k]]["Lb"], "): margin ", nn[pairs[[k]]["m"]],
    ",  Ebar_a + Ebar_b = ", ScientificForm[N[Ebar[pairs[[k]]["a"]] + Ebar[pairs[[k]]["b"]], 5], 4], ",  slack ", nn[slack[[k]]]]], {k, Length[pairs]}];
chk["V2: for each of the 35 pairs a < b (L_a < L_b) and every t >= 5: min log|D_b(t)| - max log|D_a(t)| >= (L_b - L_a) 5 - U_ab - delta_a(s0) - delta_b(s0) - Ebar_a - Ebar_b > 0 (exact); smallest slack " <>
   ToString[nn[Min[slack]]], AllTrue[slack, # > 0 &] && AllTrue[pairs, (Head[#["m"]] === Rational || IntegerQ[#["m"]]) &]];
Module[{prMin = pairs[[First[Ordering[slack, 1]]]]},
  Print["  smallest slack for ", prMin["a"], " (", prMin["La"], ") - ", prMin["b"], " (", prMin["Lb"], ")"]];
chk["V2: the log bounds are certified: U_ab >= the positive-term partial sum (a lower bound of |log y|) and U_ab - (partial sum) <= 10^-30 (tail)",
  AllTrue[pairs, Module[{y = absLam[#["b"]]/absLam[#["a"]]}, #["U"] >= logAbsLo[y] && #["U"] - logAbsLo[y] <= 10^-30] &]];
ctrl["V2: a candidate log(3125/256) bound 2.50 (< log(3125/256) = 2.5020) is below the certified lower bound (positive-term partial sum), so it is rejected", ! (5/2 >= logAbsLo[3125/256])];
Module[{levBad = lev, pb, sb},
  levBad["E4&E5"] = 200;
  pb = mkPairs[levBad];
  sb = Table[pr["m"] - Ebar[pr["a"]] - Ebar[pr["b"]], {pr, pb}];
  ctrl["V2: with E4&E5 put on the level 200 of E2&E1 the pair becomes a same-level pair (not separated by this argument): the pair count and the 35-pair test fail",
   ! (Length[pb] == 35 && AllTrue[sb, # > 0 &])]];
Module[{k = First[Ordering[slack, 1]], pr, Eb},
  pr = pairs[[k]]; Eb = Ebar; Eb[pr["a"]] = pr["m"]/2; Eb[pr["b"]] = pr["m"]/2;
  ctrl["V2: with Ebar = margin/2 on both corners of the smallest margin the strict inequality fails", ! (pr["m"] - Eb[pr["a"]] - Eb[pr["b"]] > 0)]];
Module[{st = Quiet[Global`pkgGet[lr8c1 <> "c1-pre/data/e8-steps156.m"]]},
  If[AssociationQ[st], Print["  information: c1-pre's smallest margin (its bounds) ", nn[st["minMargin"]], ";  mine ", nn[Min[#["m"] & /@ pairs]]]]];

(* ------------------------------------------------------------------ V3 ------------------------------------------------------------------ *)
sec["V3  the C pair (same level 199): an independent lower bound"];
(* pi < 22/7: int_0^1 x^4 (1 - x)^4/(1 + x^2) dx = 22/7 - pi, the integrand is >= 0 on [0, 1] and not identically 0 *)
dalz = Integrate[xx^4 (1 - xx)^4/(1 + xx^2), {xx, 0, 1}];
chk["V3: Dalzell's integral int_0^1 x^4 (1 - x)^4/(1 + x^2) dx = 22/7 - pi exactly (positive integrand), so pi < 22/7", Simplify[dalz - (22/7 - Pi)] === 0];
piHi = 22/7;
cosLoAt[x_] := 1 - x^2/2 + x^4/24 - x^6/720;                (* cos x >= this for 0 <= x <= 3 (alternating series, terms decreasing from k = 1) *)
xh = piHi/20;                                                 (* pi/20 < xh < pi: cos(pi/20) >= cos(xh) (cos decreasing on [0, pi]) *)
cosLo = cosLoAt[xh];
chk["V3: cos(pi/20) >= cos(22/140) >= 1 - x^2/2 + x^4/24 - x^6/720 at x = 22/140 (x^2 < 12, cos decreasing on [0, pi]): cosLo = " <> ToString[nn[cosLo]], 0 < xh < 3 && cosLo > 0];
(* Re(ell1_C+ - ell1_C-) = 4 Re artanh(r) + Re[Log(1 + r y1) - Log(1 - r y1)], y1 = Q2 + Q4 + Q8:
   4 Re artanh r >= 4 s cos(pi/20) - 4 sum_{k>=1} s^(2k+1)/(2k+1) >= 4 s cosLo - (4/3) s^3/(1 - s^2);
   |Log(1 -+ r y1)| <= -log(1 - cb), cb = s^3 + s^5 + s^7 >= |r y1|;  so, divided by s,
   B(s) >= 4 cosLo - (4/3) s^2/(1 - s^2) - 2 (-log(1 - cb))/s - (E_C+(s) + E_C-(s))/s, every subtracted term non-decreasing in s
   (-log(1 - cb)/s = sum_k cb^k/(k s), cb/s = s^2 + s^4 + s^6; E_b has exponents >= 5). *)
Bat[eP_, eM_, cl_] := Module[{cbv = s0^3 + s0^5 + s0^7}, 4 cl - (4/3) s0^2/(1 - s0^2) - 2 mlogUp[cbv]/s0 - (eP + eM)/s0];
chk["V3: the C-node files are the table's C+ (label 1, c = +r y1) and C- (label 6, c = -r y1)",
  Expand[enc["C+"]["cb"] - Global`r (Qv[2] + Qv[4] + Qv[8])] === 0 && Expand[enc["C-"]["cb"] + Global`r (Qv[2] + Qv[4] + Qv[8])] === 0 && enc["C+"]["label"] === "1" && enc["C-"]["label"] === "6"];
chk["V3: the Epoly of both C files have all exponents >= 5 (so E/s is non-decreasing)", epOK[enc["C+"]["Epoly"], 5/2] && epOK[enc["C-"]["Epoly"], 5/2]];
Bv = Bat[Ebar["C+"], Ebar["C-"], cosLo];
Print["  B(s0) lower bound = ", nn[Bv], "  (c1-node: 98/25 = 3.92)"];
chk["V3: Re(ell1_C+(t) - ell1_C-(t)) - E_C+(t) - E_C-(t) >= B s with B = " <> ToString[nn[Bv]] <> " > 0 for all t >= 5 (exact rational at s0); real parts, so every lift by 2 pi i at once: D_1(t), D_6(t) disjoint",
  Bv > 0 && Bv >= 98/25];
ctrl["V3: with E_C+ = E_C- = 2 s0 (instead of the certified ~9e-6) the separation bound is negative", ! (Bat[2 s0, 2 s0, cosLo] > 0)];
ctrl["V3: with the wrong bound pi < 3.2 the cosine lower bound would be below 98768/100000 (the certificate is not slack beyond the needed digits)", ! (cosLoAt[(32/10)/20] >= 98768/100000)];

(* ------------------------------------------------------------------ V4 ------------------------------------------------------------------ *)
sec["V4  Step 6 constants and the root count (HAND, on these exact facts)"];
chk["V4: Ebar_p < 3 < pi for every corner (|Log rho_p| < pi: the lift integer is constant), and Ebar_p <= 1/100 (the brief's design hypothesis)", AllTrue[Values[Ebar], # < 3 && # <= 1/100 &]];
chk["V4: the nine levels and labels of the files are those of the table, the labels are distinct (nine sets for nine labels)", Length[Union[enc[#]["label"] & /@ names]] == 9];
Print["  HAND: nine pairwise disjoint closed sets D_b(t), each containing a root of D(.; t) (the corner agents' Steps 2-4, conditional on S_3), deg D <= 9 and D(0; t) != 0 (c1-pre",
  " section 3): D(.; t) has exactly nine roots, one in each set, all simple; Step 6 (continuity, lifts) as c1-pre section 5."];

Print[""]; Print["=== SUMMARY  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCs, " of ", nC, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  max memory ",
  Round[MaxMemoryUsed[]/2.^20], " MB"];
If[nF == 0 && nCs == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
