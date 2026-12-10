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
(* e67-a.wls -- agent d3-a3 (lr8d4), step A: EXACT IDENTITIES of the A3 chart at E6&E7 (symbolic; no numerics).
   A0  inputs (sha256) and the corner row E6&E7 of LR8/a1 e8-corners.m (level 206, M_q, lambda*, c, g, own rate).
   A1  the quintic arm (LR8/a1, LR8C1/c1-a3 A2): Vieta in the arm variables, b1^5 P(mu/b1), the z-normalisation al3 = al2^2 k6,
       al4 = al2^3 k5, bf = al2^4 Bt, and Bt = M_q w3 b1^3/b2^4 = -lambda (1 + x) b1^3/b2^4.
   A2  THE DEFLATION (cancellation-free): if P(vB) = 0 then P(v) = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4) with
          E4 = bf/vB, E3 = (al4 - bf/vB)/vB, E2 = (al3 - al4/vB + bf/vB^2)/vB, E1 = al2/vB - al3/vB^2 + al4/vB^3 - bf/vB^4 (= 1 - vB);
       P(v) = v^4 (v - G(v)), G(v) = 1 - al2/v + al3/v^2 - al4/v^3 + bf/v^4 (the big-root map); in z-units E1 = al2 mu,
       E2 = al2^2 e2z, E3 = al2^3 e1z, E4 = al2^4 d0 with mu = 1/vB - al2 k6/vB^2 + al2^2 k5/vB^3 - al2^3 Bt/vB^4,
       e2z = (k6 - al2 k5/vB + al2^2 Bt/vB^2)/vB, e1z = (k5 - al2 Bt/vB)/vB, d0 = Bt/vB: every term of each has a definite order (no cancellation).
   A3  the normalised deflated quartic Pn(y) = y^4 - y^3 + A2 y^2 - A3 y + A4 (v = E1 y; A2 = e2z/mu^2, A3 = e1z/mu^3, A4 = d0/mu^4) and its
       invariants (E7 A1 verbatim): lamEx = -(27/64) I^3/J^2 = -A4 (1 + iota')^3/(1 - jota')^2, 27 disc = 4 I^3 - J^2, GL2 covariance.
   A4  THE DECOMPOSITIONS USED BY THE MAJORANTS (identities of rational functions in al2, k6, k5, Bt, vB, mu):
          A2 = a2 + Y, A3 = a3 - eta,  a2 = X2/(vB mu^2), X2 = k6 - al2 k5/vB, Y = al2^2 Bt/(vB^3 mu^2), a3 = k5/(vB mu^3), eta = al2 Bt/(vB^2 mu^3);
          iota' = X2^2/(12 vB Bt) + (1/6) a2 al2^2 mu^2/vB^2 + (1/12) Y al2^2 mu^2/vB^2 - k5 mu/(4 Bt) + al2 mu/(4 vB);
          jota' = (8/3) a2 + (5/3) Y + J1 (J1 below: no term ~ yu, the cancellation 8/3 - 1 = 5/3 of the Y-terms is exact);
          Y = -Q7^2 lambda (1 + x)/(b1 b2^2 vB^3 mu^2).
   A5  E7's Hessian-root Moebius chart (lr7d4/d3-a3 d3a3-a A2, verbatim) applied to Pn.
   A6  the Phi identity; the E8 corner part on the quintic arm: a7 dlog(f1/f2) + a6 dlog(f2/f3) + a5 dlog(f3/f4) + a4 dlog(f4/f5)
       = a7 dlog(f1/(f2 f3 f4 f5)^(1/4)) [W_p-invariant: the rest] + (a6 - 3a7/4) dlog(f2/f3) + (a5 - a7/2) dlog(f3/f4) + (a4 - a7/4) dlog(f4/f5).
   A7  theta: lamEx/lambda = (1 + x) b1^3 b2^-4 vB^-1 mu^-4 (1 + iota')^3 (1 - jota')^-2; T3, nh relations (E7 A4 with M_q).
   A8  the A3 model v^4 - v^3 = lambda (E7 A5 verbatim).
   A9  the first correction and the two end defects (grading, lambda fixed): theta = -c + et^2 (-Q6^2/(4 lambda) - (10/3) Q7^2 lambda + const) + ..,
       -c = (4/3) Q6 + (3/4) Q7 (the corner table's c).
   A10 the identities of the sharp form (vB - 1 + Q7, mu - 1 - Q7, iota' - Q7/4, a2 - Q6).
   Controls: wrong deflation coefficient, wrong Y coefficient (8/3 instead of 5/3), wrong Hessian condition, wrong gamma, wrong critical value,
   wrong first correction (E7's -(4/3) Q6), wrong corner-part coefficient. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/e67-lib.wl"];
Print["e67-a.wls   ", DateString[], "   ", $Version];
zeroQ[e_] := Together[e] === 0;

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A0  inputs and the corner row E6&E7"];
chk["A0: the inputs have the recorded sha256 (group data, Levi forms 1..8, corner table 05571af1, C1 file enc-E6E7.m 71a3cd7a)", inputShaOK];
Module[{row = cornersE8["corners"]["E6&E7"]},
  Print["  row: level ", row["level"], ", model ", row["model"], ", kappaOverKappaC ", row["kappaOverKappaC"], ", lambdaStar ", row["lambdaStar"], ", c ", row["c"],
   ", g ", row["g"], ", ownRate ", row["ownRate"], ", cornerArm ", row["cornerArm"], ", chartRegion ", row["chartRegion"], ", armRateOfLevel ", row["armRateOfLevel"]];
  chk["A0: corner E6&E7: level 206, model A3, arm {4,5,6,7}, collision f2 = f3, kappa_p = kappa_C/M_q with M_q = Q4 Q5^2 Q6^3, lambda* = -27/256, c = -(4/3) Q6 - (3/4) Q7, g = 2, own rate 1",
   row["level"] === 206 && row["model"] === "A3" && row["arm"] === {4, 5, 6, 7} && row["cornerArm"] === "f2 = f3" && Together[row["kappaOverKappaC"] MqE] === 1 &&
    row["lambdaStar"] === -27/256 && Expand[row["c"] - cE] === 0 && row["g"] === 2 && row["ownRate"] === 1];
  chk["A0: |M_q| = s^14 along the path (2 (d4 + 2 d5 + 3 d6) = 14); |Q7| = |Q6| = |Q5| = s^2, |Q4| = s^4", 2 (dd[[4]] + 2 dd[[5]] + 3 dd[[6]]) == 14 && 2 dd[[{4, 5, 6, 7}]] == {4, 2, 2, 2}]];
chk["A0: the grade-0 part of lr's S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i; every R_i is a polynomial in (base, 1/w3, Q) with integer coefficients (monomial counts 61, 1312, 12133, 3854, 944, 158, 15, 311), every monomial contains Q3",
  AllTrue[Range[8], Expand[Coefficient[leviS[#], gradeTag, 0] - sOfI[[#]]] === 0 &] && (Length /@ RWcr) == {61, 1312, 12133, 3854, 944, 158, 15, 311} &&
   AllTrue[Range[8], AllTrue[RWcr[[#, All, 1]], Function[ex, ex[[8 + 3]] >= 1 && AllTrue[ex, NonNegative]]] && AllTrue[RWcr[[#, All, 2]], IntegerQ] &]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A1  the quintic arm and its z-normalisation"];
al2E = Qv[7] bS[2]/bS[1]^2; al3E = Qv[7]^2 Qv[6] bS[3]/bS[1]^3; al4E = Qv[7]^3 Qv[6]^2 Qv[5] bS[4]/bS[1]^4; bfE = Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 W3/bS[1]^5;
k6E = Qv[6] bS[3] bS[1]/bS[2]^2; k5E = Qv[6]^2 Qv[5] bS[4] bS[1]^2/bS[2]^3; BtE = MqE W3 bS[1]^3/bS[2]^4;
PvF[v_, a2_, a3_, a4_, bf_] := v^5 - v^4 + a2 v^3 - a3 v^2 + a4 v - bf;
Module[{wl = Array[wv, 8], f, ruleW},
  f = {wv[7], Qv[7] wv[6]/wv[7], Qv[7] Qv[6] wv[5]/wv[6], Qv[7] Qv[6] Qv[5] wv[4]/wv[5], Qv[7] Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
  ruleW = {W3 -> wv[3], bS[1] -> Total[f], bS[2] -> SymmetricPolynomial[2, f]/Qv[7], bS[3] -> SymmetricPolynomial[3, f]/(Qv[7]^2 Qv[6]),
    bS[4] -> SymmetricPolynomial[4, f]/(Qv[7]^3 Qv[6]^2 Qv[5])};
  chk["A1 (H2): prod (mu - f_j) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q4 Q5^2 Q6^3 Q7^4 w3 (arm variables of LR8/a1: f1 = w7, .., f5 = Q7 Q6 Q5 Q4 w3/w4)",
   Together[Times @@ (mm - f) - ((mm^5 - bS[1] mm^4 + Qv[7] bS[2] mm^3 - Qv[7]^2 Qv[6] bS[3] mm^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mm - Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 W3) /. ruleW)] === 0];
  chk["A1 (H3): f1/f2, f2/f3, f3/f4, f4/f5 = e^{<alpha_7, X'>}, e^{<alpha_6, X'>}, e^{<alpha_5, X'>}, e^{<alpha_4, X'>} (w^{Cart_k}/Q_k): f2 = f3 is the alpha_6 wall",
   Together[f[[1]]/f[[2]] - (Times @@ (wl^Cart[[7]]))/Qv[7]] === 0 && Together[f[[2]]/f[[3]] - (Times @@ (wl^Cart[[6]]))/Qv[6]] === 0 &&
    Together[f[[3]]/f[[4]] - (Times @@ (wl^Cart[[5]]))/Qv[5]] === 0 && Together[f[[4]]/f[[5]] - (Times @@ (wl^Cart[[4]]))/Qv[4]] === 0]];
chk["A1: the arm polynomial in mu equals b1^5 P(mu/b1), P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf",
  Together[(mm^5 - bS[1] mm^4 + Qv[7] bS[2] mm^3 - Qv[7]^2 Qv[6] bS[3] mm^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mm - MqE Qv[7]^4 W3) - bS[1]^5 PvF[mm/bS[1], al2E, al3E, al4E, bfE]] === 0];
chk["A1: al3 = al2^2 k6, al4 = al2^3 k5, bf = al2^4 Bt with k6 = Q6 b3 b1/b2^2, k5 = Q6^2 Q5 b4 b1^2/b2^3, Bt = M_q w3 b1^3/b2^4",
  zeroQ[al3E - al2E^2 k6E] && zeroQ[al4E - al2E^3 k5E] && zeroQ[bfE - al2E^4 BtE]];
Module[{T3 = MqE (sg3 - R3s), w3, x},
  w3 = (T3 - lmb)/MqE; x = -T3/lmb;
  chk["A1: with T3 := M_q (sigma3 - R3) and w3 := (T3 - lambda)/M_q the node equation lambda/M_q = sigma3 - w3 - R3 holds, and Bt = -lambda (1 + x) b1^3/b2^4 with x = -T3/lambda",
   zeroQ[lmb/MqE - (sg3 - w3 - R3s)] && zeroQ[(BtE /. W3 -> w3) + lmb (1 + x) bS[1]^3/bS[2]^4]]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A2  the deflation of the big root, cancellation-free"];
GmapF[v_, a2_, k6_, k5_, bt_] := 1 - a2/v + a2^2 k6/v^2 - a2^3 k5/v^3 + a2^4 bt/v^4;
Module[{bf0, E1, E2, E3, E4, quart},
  bf0 = vB^5 - vB^4 + pa2 vB^3 - pa3 vB^2 + pa4 vB;                 (* P(vB) = 0 solved for bf *)
  E4 = bf0/vB; E3 = (pa4 - bf0/vB)/vB; E2 = (pa3 - pa4/vB + bf0/vB^2)/vB; E1 = pa2/vB - pa3/vB^2 + pa4/vB^3 - bf0/vB^4;
  quart = vv^4 - E1 vv^3 + E2 vv^2 - E3 vv + E4;
  chk["A2: if P(vB) = 0 then P(v) = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4) with the cancellation-free E1..E4 (and E1 = 1 - vB)",
   zeroQ[PvF[vv, pa2, pa3, pa4, bf0] - (vv - vB) quart] && zeroQ[E1 - (1 - vB)]];
  ctrl["A2: a wrong deflation coefficient (E2 without the term bf/vB^2) breaks the factorisation",
   ! zeroQ[PvF[vv, pa2, pa3, pa4, bf0] - (vv - vB) (vv^4 - E1 vv^3 + (pa3 - pa4/vB)/vB vv^2 - E3 vv + E4)]]];
chk["A2: P(v) = v^4 (v - G(v)), G(v) = 1 - al2/v + al3/v^2 - al4/v^3 + bf/v^4 = 1 - al2/v + al2^2 k6/v^2 - al2^3 k5/v^3 + al2^4 Bt/v^4: the big root is a fixed point of G",
  zeroQ[PvF[vv, pa2, pa2^2 kk6, pa2^3 kk5, pa2^4 bbt] - vv^4 (vv - GmapF[vv, pa2, kk6, kk5, bbt])]];
Module[{al3 = pa2^2 kk6, al4 = pa2^3 kk5, bf = pa2^4 bbt, muZ, e2z, e1z, d0},
  muZ = 1/vB - pa2 kk6/vB^2 + pa2^2 kk5/vB^3 - pa2^3 bbt/vB^4;
  e2z = (kk6 - pa2 kk5/vB + pa2^2 bbt/vB^2)/vB; e1z = (kk5 - pa2 bbt/vB)/vB; d0 = bbt/vB;
  chk["A2: z-units: E1 = al2 mu, E2 = al2^2 e2z, E3 = al2^3 e1z, E4 = al2^4 d0 (mu, e2z, e1z, d0 as in the header)",
   zeroQ[(pa2/vB - al3/vB^2 + al4/vB^3 - bf/vB^4) - pa2 muZ] && zeroQ[(al3 - al4/vB + bf/vB^2)/vB - pa2^2 e2z] && zeroQ[(al4 - bf/vB)/vB - pa2^3 e1z] && zeroQ[bf/vB - pa2^4 d0]];
  chk["A2: the deflated quartic in y = v/E1: v^4 - E1 v^3 + E2 v^2 - E3 v + E4 = E1^4 Pn(y), Pn(y) = y^4 - y^3 + A2 y^2 - A3 y + A4, A2 = e2z/mu^2, A3 = e1z/mu^3, A4 = d0/mu^4",
   zeroQ[((vv^4 - pa2 muZ vv^3 + pa2^2 e2z vv^2 - pa2^3 e1z vv + pa2^4 d0) /. vv -> pa2 muZ yy) - (pa2 muZ)^4 (yy^4 - yy^3 + (e2z/muZ^2) yy^2 - (e1z/muZ^3) yy + d0/muZ^4)]]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A3  the invariants of Pn (E7 d3a3-a A1 verbatim, pa = A2, pb = A3, pf = A4)"];
Iinv[{a0_, b0_, c0_, d0_, e0_}] := 12 a0 e0 - 3 b0 d0 + c0^2;
Jinv[{a0_, b0_, c0_, d0_, e0_}] := 72 a0 c0 e0 + 9 b0 c0 d0 - 27 a0 d0^2 - 27 e0 b0^2 - 2 c0^3;
Pq[v_] := v^4 - v^3 + pa v^2 - pb v + pf;
cfP = {1, -1, pa, -pb, pf};
IP = Iinv[cfP]; JP = Jinv[cfP];
iotaS = (pa^2 - 3 pb)/(12 pf); jotaS = (8/3) pa + (9 pa pb - 27 pb^2 - 2 pa^3)/(27 pf);
chk["A3: I(Pn) = 12 A4 (1 + iota'), J(Pn) = -27 A4 (1 - jota') (iota', jota' of LR8/a1 2.2.1)", zeroQ[IP - 12 pf (1 + iotaS)] && zeroQ[JP + 27 pf (1 - jotaS)]];
chk["A3: lamEx := -(27/64) I^3/J^2 = -A4 (1 + iota')^3/(1 - jota')^2", zeroQ[-(27/64) IP^3/JP^2 + pf (1 + iotaS)^3/(1 - jotaS)^2]];
chk["A3: 27 disc Pn = 4 I^3 - J^2 = -(J^2/27)(256 lamEx + 27): for J != 0, Pn has a multiple root iff lamEx = -27/256",
  Expand[27 Discriminant[Pq[vv], vv] - (4 IP^3 - JP^2)] === 0 && zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (256 (-(27/64) IP^3/JP^2) + 27)]];
Module[{F, G, cG, dt, Ig, Jg},
  F = qa X^4 + qb X^3 Y + qc X^2 Y^2 + qd X Y^3 + qe Y^4;
  G = Expand[F /. {X -> ma X + mb Y, Y -> mc X + md Y}];
  cG = Table[Coefficient[Coefficient[G, X, 4 - k], Y, k], {k, 0, 4}];
  dt = ma md - mb mc;
  Ig = Expand[Iinv[cG] - dt^4 Iinv[{qa, qb, qc, qd, qe}]]; Jg = Expand[Jinv[cG] - dt^6 Jinv[{qa, qb, qc, qd, qe}]];
  chk["A3: GL2 covariance: a linear substitution multiplies I by det^4 and J by det^6 (generic binary quartic): lamEx is a Moebius invariant of the four roots", Ig === 0 && Jg === 0]];
chk["A3: I, J homogeneous of degrees 2, 3; the model form X^4 - X^3 Y - lam Y^4 has I = -12 lam, J = 27 lam (so lamEx(model) = lam)",
  Expand[Iinv[kk cfP] - kk^2 IP] === 0 && Expand[Jinv[kk cfP] - kk^3 JP] === 0 && Expand[Iinv[{1, -1, 0, 0, -lam}] + 12 lam] === 0 && Expand[Jinv[{1, -1, 0, 0, -lam}] - 27 lam] === 0];
ctrl["A3: with 255 in place of 256 the discriminant identity fails", ! zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (255 (-(27/64) IP^3/JP^2) + 27)]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A4  the decompositions of A2, A3, iota', jota' used by the majorants"];
Module[{e2z, e1z, d0, A2x, A3x, A4x, X2, a2, Y, a3, eta, iotaX, jotaX, iotaD, J1, jotaD},
  e2z = (kk6 - pa2 kk5/vB + pa2^2 bbt/vB^2)/vB; e1z = (kk5 - pa2 bbt/vB)/vB; d0 = bbt/vB;
  A2x = e2z/mu^2; A3x = e1z/mu^3; A4x = d0/mu^4;
  X2 = kk6 - pa2 kk5/vB; a2 = X2/(vB mu^2); Y = pa2^2 bbt/(vB^3 mu^2); a3 = kk5/(vB mu^3); eta = pa2 bbt/(vB^2 mu^3);
  chk["A4: A2 = a2 + Y, A3 = a3 - eta, A4 = Bt/(vB mu^4) (mu a free symbol: the identities do not use the value of mu)", zeroQ[A2x - (a2 + Y)] && zeroQ[A3x - (a3 - eta)] && zeroQ[A4x - bbt/(vB mu^4)]];
  chk["A4: eta/A4 = al2 mu/vB, Y/A4 = al2^2 mu^2/vB^2, eta^2/A4 = Y, a3/A4 = k5 mu/Bt, a2^2/A4 = X2^2/(vB Bt) (no 1/Bt except in the lower-end terms)",
   zeroQ[eta/A4x - pa2 mu/vB] && zeroQ[Y/A4x - pa2^2 mu^2/vB^2] && zeroQ[eta^2/A4x - Y] && zeroQ[a3/A4x - kk5 mu/bbt] && zeroQ[a2^2/A4x - X2^2/(vB bbt)]];
  iotaX = (A2x^2 - 3 A3x)/(12 A4x); jotaX = (8/3) A2x + (9 A2x A3x - 27 A3x^2 - 2 A2x^3)/(27 A4x);
  iotaD = X2^2/(12 vB bbt) + (1/6) a2 pa2^2 mu^2/vB^2 + (1/12) Y pa2^2 mu^2/vB^2 - kk5 mu/(4 bbt) + pa2 mu/(4 vB);
  chk["A4: iota' = X2^2/(12 vB Bt) + (1/6) a2 al2^2 mu^2/vB^2 + (1/12) Y al2^2 mu^2/vB^2 - k5 mu/(4 Bt) + al2 mu/(4 vB)", zeroQ[iotaX - iotaD]];
  J1 = (1/3) (a2 kk5 mu/bbt - a2 pa2 mu/vB + pa2^2 kk5/(vB^3 mu) - Y pa2 mu/vB) - kk5^2/(vB mu^2 bbt) + 2 kk5 pa2/(vB^2 mu^2) -
    (2/27) (a2 X2^2/(vB bbt) + (3 a2^2 + 3 a2 Y + Y^2) pa2^2 mu^2/vB^2);
  jotaD = (8/3) a2 + (5/3) Y + J1;
  chk["A4: jota' = (8/3) a2 + (5/3) Y + J1, J1 = (1/3)[a2 k5 mu/Bt - a2 al2 mu/vB + al2^2 k5/(vB^3 mu) - Y al2 mu/vB] - k5^2/(vB mu^2 Bt) + 2 k5 al2/(vB^2 mu^2) - (2/27)[a2 X2^2/(vB Bt) + (3 a2^2 + 3 a2 Y + Y^2) al2^2 mu^2/vB^2]",
   zeroQ[jotaX - jotaD]];
  ctrl["A4: with the Y-coefficient 8/3 (no cancellation against -eta^2/A4) the jota' identity fails", ! zeroQ[jotaX - ((8/3) a2 + (8/3) Y + J1)]];
  (* Y in the Levi variables *)
  Module[{rl = {pa2 -> al2E, kk6 -> k6E, kk5 -> k5E, bbt -> -lmb (1 + xx) bS[1]^3/bS[2]^4}},
   chk["A4: Y = al2^2 Bt/(vB^3 mu^2) = -Q7^2 lambda (1 + x)/(b1 b2^2 vB^3 mu^2) (so |Y| = delta^2 |lambda| (1 + O(delta)) = yu (1 + O(delta)))",
    zeroQ[(Y /. rl) + Qv[7]^2 lmb (1 + xx)/(bS[1] bS[2]^2 vB^3 mu^2)]]]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A5  the Moebius chart from a Hessian root (E7 d3a3-a A2 verbatim, applied to Pn)"];
pk = {Pq[AA], D[Pq[vv], vv] /. vv -> AA, (D[Pq[vv], {vv, 2}] /. vv -> AA)/2, (D[Pq[vv], {vv, 3}] /. vv -> AA)/6};
{p0A, p1A, p2A, p3A} = pk;
chk["A5: Pn(V + A) = V^4 + p3 V^3 + p2 V^2 + p1 V + p0 with p0 = A^4 - A^3 + pa A^2 - pb A + pf, p1 = 4A^3 - 3A^2 + 2 pa A - pb, p2 = 6A^2 - 3A + pa, p3 = 4A - 1",
  Expand[Pq[VV + AA] - (VV^4 + p3A VV^3 + p2A VV^2 + p1A VV + p0A)] === 0 &&
   Expand[{p0A, p1A, p2A, p3A} - {AA^4 - AA^3 + pa AA^2 - pb AA + pf, 4 AA^3 - 3 AA^2 + 2 pa AA - pb, 6 AA^2 - 3 AA + pa, 4 AA - 1}] === {0, 0, 0, 0}];
hA = Expand[8 p0A p2A - 3 p1A^2];
Module[{a0 = 1, b0 = -1/4, c0 = pa/6, d0 = -pb/4, e0 = pf, H},
  H = (a0 c0 - b0^2) x^4 + 2 (a0 d0 - b0 c0) x^3 y + (a0 e0 + 2 b0 d0 - 3 c0^2) x^2 y^2 + 2 (b0 e0 - c0 d0) x y^3 + (c0 e0 - d0^2) y^4;
  chk["A5: h(A) := 8 p0 p2 - 3 p1^2 = 48 H(A, 1), H the Hessian covariant of Pn (degree 4 in A)", Expand[hA - 48 (H /. {x -> AA, y -> 1})] === 0 && Exponent[hA, AA] == 4]];
TA = pa/3 + 2 AA^2 - p1A^2/(8 p0A);
chk["A5: T(A) := pa/3 + 2A^2 - p1^2/(8 p0) has T(A) - A = h(A)/(24 p0), and T'(A) = 4A - p1 p2/(2 p0) + p1^3/(8 p0^2)",
  zeroQ[TA - AA - hA/(24 p0A)] && Expand[D[p0A, AA] - p1A] === 0 && Expand[D[p1A, AA] - 2 p2A] === 0 && zeroQ[D[TA, AA] - (4 AA - p1A p2A/(2 p0A) + p1A^3/(8 p0A^2))]];
Module[{q2 = 3 q1^2/(8 q0), gm, Qz, Qg, Qdg, Sp, c2, S, lam, Nv, lhs},
  gm = -q1/(4 q0);
  Qz = q0 z^4 + q1 z^3 + q2 z^2 + q3 z + 1;
  Qg = Qz /. z -> gm; Qdg = D[Qz, z] /. z -> gm;
  Sp = -Qdg/Qg; c2 = gm Sp; S = Sp + AA c2; lam = -q0/(Sp^4 Qg);
  Nv = (vv - AA)^4 - (vv - AA)^3 (S - c2 vv) - lam (S - c2 vv)^4;
  lhs = (vv - AA)^4 + q3 (vv - AA)^3 + q2 (vv - AA)^2 + q1 (vv - AA) + q0;
  chk["A5: THE CHART IDENTITY: with q2 = 3 q1^2/(8 q0) (A a Hessian root), gam = -q1/(4 q0), S' = -Q'(gam)/Q(gam), c2 = gam S', S = S' + A c2, lam = -q0/(S'^4 Q(gam)): sum_k q_k (v - A)^k = Q(gam) [(v - A)^4 - (v - A)^3 (S - c2 v) - lam (S - c2 v)^4]",
   zeroQ[lhs - Qg Nv]];
  chk["A5: det g = S - A c2 = S'; Q(gam) = 1 + q3 gam + q2 gam^2 + (3/4) q1 gam^3, Q'(gam) = q3 + 2 q2 gam + 2 q1 gam^2",
   zeroQ[(S - AA c2) - Sp] && zeroQ[Qg - (1 + q3 gm + q2 gm^2 + (3/4) q1 gm^3)] && zeroQ[Qdg - (q3 + 2 q2 gm + 2 q1 gm^2)]];
  chk["A5: lam = lamEx: -(27/64) I^3/J^2 of V^4 + q3 V^3 + q2 V^2 + q1 V + q0 equals -q0/(S'^4 Q(gam)) identically (I, J translation invariant)",
   zeroQ[-(27/64) Iinv[{1, q3, q2, q1, q0}]^3/Jinv[{1, q3, q2, q1, q0}]^2 - lam] &&
    Expand[Iinv[CoefficientList[Expand[(vv - AA)^4 + q3 (vv - AA)^3 + q2 (vv - AA)^2 + q1 (vv - AA) + q0], vv] // Reverse] - Iinv[{1, q3, q2, q1, q0}]] === 0];
  Module[{q2w = q1^2/(8 q0), Qzw, Qgw, Qdgw, Spw, c2w, Sw, lamw, Nvw, lhsw},
   Qzw = q0 z^4 + q1 z^3 + q2w z^2 + q3 z + 1; Qgw = Qzw /. z -> gm; Qdgw = D[Qzw, z] /. z -> gm;
   Spw = -Qdgw/Qgw; c2w = gm Spw; Sw = Spw + AA c2w; lamw = -q0/(Spw^4 Qgw);
   Nvw = (vv - AA)^4 - (vv - AA)^3 (Sw - c2w vv) - lamw (Sw - c2w vv)^4;
   lhsw = (vv - AA)^4 + q3 (vv - AA)^3 + q2w (vv - AA)^2 + q1 (vv - AA) + q0;
   ctrl["A5: a wrong Hessian condition (q2 = q1^2/(8 q0)) breaks the chart identity", ! zeroQ[lhsw - Qgw Nvw]]];
  Module[{gmw = -q1/(3 q0), Qgw, Qdgw, Spw, c2w, Sw, lamw, Nvw},
   Qgw = Qz /. z -> gmw; Qdgw = D[Qz, z] /. z -> gmw; Spw = -Qdgw/Qgw; c2w = gmw Spw; Sw = Spw + AA c2w; lamw = -q0/(Spw^4 Qgw);
   Nvw = (vv - AA)^4 - (vv - AA)^3 (Sw - c2w vv) - lamw (Sw - c2w vv)^4;
   ctrl["A5: a wrong gamma (-q1/(3 q0)) breaks the chart identity", ! zeroQ[lhs - Qgw Nvw]]]];
Module[{dl = AA - pa/3, E1, E0},
  E1 = 2 pa dl + 3 dl^2 + 4 AA^3 - 6 dl AA; E0 = AA^4 - AA^3 + pa AA^2 - pb AA;
  chk["A5: p1 = 4 pf iota' + E1, E1 = 2 pa dl + 3 dl^2 + 4 A^3 - 6 dl A (dl = A - pa/3); p1 = 4A^3 + 3A^2 - 6 dl A - pb; p2 = 6 A^2 - 3 dl; p0 = pf + E0, E0 = A^4 - A^3 + pa A^2 - pb A",
   zeroQ[p1A - (4 pf iotaS + E1)] && Expand[p1A - (4 AA^3 + 3 AA^2 - 6 dl AA - pb)] === 0 && Expand[p2A - (6 AA^2 - 3 dl)] === 0 && Expand[p0A - (pf + E0)] === 0];
  chk["A5: gam = -p1/(4 p0) = -(iota' + E1/(4 pf))/(1 + E0/pf); T(A) - pa/3 = 2 A^2 - p1^2/(8 p0)",
   zeroQ[-p1A/(4 p0A) + (iotaS + E1/(4 pf))/(1 + E0/pf)] && zeroQ[(TA - pa/3) - (2 AA^2 - p1A^2/(8 p0A))]]];
(* A5b: the recentred A-disc of e67-b (centre A0 = pa/3 + 2 (pa/3)^2 - Y/8), with pb = A3 = a3 - eta, pf = A4 = eta^2/Y (e67-a A4: eta^2/A4 = Y) *)
Module[{pbX = a3s - eta, pfX = eta^2/Yv, dlX = AA - pa/3, EpX, E0X, p0X, p1X, TX, A0X},
  EpX = 3 AA^2 + 4 AA^3 - 6 dlX AA;
  E0X = AA^4 - AA^3 + pa AA^2 - pbX AA; p0X = pfX + E0X; p1X = 4 AA^3 - 3 AA^2 + 2 pa AA - pbX;
  TX = pa/3 + 2 AA^2 - p1X^2/(8 p0X); A0X = pa/3 + 2 (pa/3)^2 - Yv/8;
  chk["A5b: with pb = a3 - eta: p1 = eta - a3 + E', E' = 3A^2 + 4A^3 - 6 dl A (dl = A - pa/3)", zeroQ[p1X - (eta - a3s + EpX)]];
  chk["A5b: with pf = eta^2/Y and p0 = pf + E0: p1^2/(8 p0) - Y/8 = [2 eta (E' - a3) + (E' - a3)^2]/(8 p0) - Y E0/(8 p0)",
   zeroQ[p1X^2/(8 p0X) - Yv/8 - ((2 eta (EpX - a3s) + (EpX - a3s)^2)/(8 p0X) - Yv E0X/(8 p0X))]];
  chk["A5b: T(A) - A0 = 2 (A^2 - (pa/3)^2) - (p1^2/(8 p0) - Y/8) with A0 = pa/3 + 2 (pa/3)^2 - Y/8 (so on |A - A0| <= rA: |A - pa/3| <= 2 |pa/3|^2 + |Y|/8 + rA)",
   zeroQ[TX - A0X - (2 (AA^2 - (pa/3)^2) - (p1X^2/(8 p0X) - Yv/8))]];
  ctrl["A5b: the centre without the shift -Y/8 (A0 = pa/3 + 2 (pa/3)^2) leaves the first-order term -Y/8 in T(A) - A0", ! zeroQ[TX - (pa/3 + 2 (pa/3)^2) - (2 (AA^2 - (pa/3)^2) - (p1X^2/(8 p0X) - Yv/8))]]];
Module[{gm = gg, q3 = 4 AA - 1, Qg, Qdg},
  Qg = 1 + q3 gm + p2s gm^2 + (3/4) p1s gm^3; Qdg = q3 + 2 p2s gm + 2 p1s gm^2;
  chk["A5: Q(gam) - 1 + gam = 4A gam + p2 gam^2 + (3/4) p1 gam^3; Q'(gam) + 1 = 4A + 2 p2 gam + 2 p1 gam^2; -Q'(gam) - Q(gam) = gam - 4A - 4A gam - 2 p2 gam - p2 gam^2 - 2 p1 gam^2 - (3/4) p1 gam^3",
   Expand[Qg - 1 + gm - (4 AA gm + p2s gm^2 + (3/4) p1s gm^3)] === 0 && Expand[Qdg + 1 - (4 AA + 2 p2s gm + 2 p1s gm^2)] === 0 &&
    Expand[(-Qdg - Qg) - (gm - 4 AA - 4 AA gm - 2 p2s gm - p2s gm^2 - 2 p1s gm^2 - (3/4) p1s gm^3)] === 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A6  the Phi identity and the E8 corner part on the quintic arm"];
Module[{M, S = SS, A = AAm, c2 = cc2},
  M[u_] := (S u + A)/(1 + c2 u);
  chk["A6: M(u) = (S u + A)/(1 + c2 u) = S (u + c1)/(1 + c2 u), c1 = A/S; M(u_i)/M(u_j) = (u_i/u_j) (1 + c1/u_i)/(1 + c1/u_j) (1 + c2 u_j)/(1 + c2 u_i)",
   zeroQ[M[uu] - S (uu + A/S)/(1 + c2 uu)] && zeroQ[M[ui]/M[uj] - (ui/uj) (1 + (A/S)/ui)/(1 + (A/S)/uj) (1 + c2 uj)/(1 + c2 ui)]]];
Module[{L = Array[Lf, 5], form, rest, cor, perm},
  form = a7 (L[[1]] - L[[2]]) + a6 (L[[2]] - L[[3]]) + a5 (L[[3]] - L[[4]]) + a4 (L[[4]] - L[[5]]);
  rest = a7 (L[[1]] - (L[[2]] + L[[3]] + L[[4]] + L[[5]])/4);
  cor = (a6 - 3 a7/4) (L[[2]] - L[[3]]) + (a5 - a7/2) (L[[3]] - L[[4]]) + (a4 - a7/4) (L[[4]] - L[[5]]);
  chk["A6: arm part (Lf_k = dlog f_k) = a7 dlog(f1/(f2 f3 f4 f5)^(1/4)) + (a6 - 3a7/4) dlog(f2/f3) + (a5 - a7/2) dlog(f3/f4) + (a4 - a7/4) dlog(f4/f5)",
   Expand[form - rest - cor] === 0];
  chk["A6: the first part is invariant under W_p = S_4 permuting f2..f5 (the rest); the second has coefficient sum 0 on f2..f5 (the corner part, in the span of the roots of W_p)",
   AllTrue[Permutations[{2, 3, 4, 5}], Expand[(rest /. Thread[L[[{2, 3, 4, 5}]] -> L[[#]]]) - rest] === 0 &] && Expand[Total[Coefficient[cor, #] & /@ L]] === 0 && Coefficient[cor, L[[1]]] === 0];
  ctrl["A6: with the coefficient a6 - a7/2 in place of a6 - 3a7/4 the decomposition fails", Expand[form - rest - (cor + (a7/4) (L[[2]] - L[[3]]))] =!= 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A7  theta and the base map in nh"];
Module[{A4x = bbt/(vB mu^4), lamEx},
  lamEx = -A4x (1 + io)^3/(1 - jo)^2;
  chk["A7: with Bt = -lambda (1 + x) b1^3/b2^4: lamEx/lambda = (1 + x) b1^3 b2^-4 vB^-1 mu^-4 (1 + iota')^3 (1 - jota')^-2, so theta := log(1 + x) + 3 log b1 - 4 log b2 - log vB - 4 log mu + 3 log(1 + iota') - 2 log(1 - jota') satisfies lamEx = lambda e^theta",
   zeroQ[(lamEx /. bbt -> -lmb (1 + xx) bS[1]^3/bS[2]^4)/lmb - (1 + xx) bS[1]^3 bS[2]^-4 vB^-1 mu^-4 (1 + io)^3 (1 - jo)^-2]]];
Module[{T3 = MqE (sg3 - R3s), w3, x, nh},
  w3 = (T3 - lmb)/MqE; x = -T3/lmb; nh = lmb/(T3 - lmb);
  chk["A7: -M_q w3/lambda = 1 + x; nh := lambda/(T3 - lambda) = -1/(1 + x); 1/w3 = M_q nh/lambda; F_nh + 1 = x/(1 + x)",
   zeroQ[-MqE w3/lmb - (1 + x)] && zeroQ[nh + 1/(1 + x)] && zeroQ[1/w3 - MqE nh/lmb] && zeroQ[nh + 1 - x/(1 + x)]]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A8  the A3 model v^4 - v^3 = lambda (E7 A5 verbatim)"];
Module[{lam = vm^4 - vm^3, w},
  w = lam/(vm D[lam, vm]);
  chk["A8: dlog v/dlog lambda = (v - 1)/(4v - 3); w - 1/4 = -1/(4 (4v - 3)), w - 1/3 = -v/(3 (4v - 3))",
   zeroQ[w - (vm - 1)/(4 vm - 3)] && zeroQ[(vm - 1)/(4 vm - 3) - 1/4 + 1/(4 (4 vm - 3))] && zeroQ[(vm - 1)/(4 vm - 3) - 1/3 + vm/(3 (4 vm - 3))]];
  chk["A8: critical points 0 and 3/4, value -27/256; u^4 - u^3 + 27/256 = (u - 3/4)^2 (u^2 + u/2 + 3/16): the double root 3/4 has the largest modulus (others sqrt3/4)",
   Sort[vm /. Solve[D[lam, vm] == 0, vm]] === {0, 0, 3/4} && (lam /. vm -> 3/4) == -27/256 && Expand[uu^4 - uu^3 + 27/256 - (uu - 3/4)^2 (uu^2 + uu/2 + 3/16)] === 0 && 3/16 < 9/16];
  ctrl["A8: the A2 critical value 4/27 is not a critical value of the A3 model", Discriminant[uu^4 - uu^3 - 4/27, uu] != 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A9  the first correction and the two end defects (grading Q_k -> et^{d_k} Q_k; lambda fixed)"];
(* b_k = 1 + (the linear Q-part of sigma) + et^2 beta_k (free symbols for everything of grade >= 2: higher orbit terms and R, which is of high
   order here); x = O(s^14) = et^7 xi.  vB from its fixed-point equation as a series. *)
Module[{gr, b1, b2, b3, b4, al2, k6, k5, Bt, x, vBs, mus, A2s, A3s, A4s, ios, jos, th, ser, c0, c1, c2, cLam},
  gr = {Qv[5] -> et Qv[5], Qv[6] -> et Qv[6], Qv[7] -> et Qv[7], Qv[4] -> et^2 Qv[4]};
  Print["  sigma_7, sigma_6, sigma_5, sigma_4 to s-order 2 (4 for sigma_4): ", {sigLow[7, 2], sigLow[6, 2], sigLow[5, 2], sigLow[4, 4]}];
  chk["A9: the linear parts: sigma_7 = 1 + Q7, sigma_6 = 1 + Q6, sigma_5 = 1 + Q5 to s-order 2; sigma_4 = 1 + Q4 to s-order 4",
   Expand[sigLow[7, 2] - 1 - Qv[7]] === 0 && Expand[sigLow[6, 2] - 1 - Qv[6]] === 0 && Expand[sigLow[5, 2] - 1 - Qv[5]] === 0 && Expand[sigLow[4, 4] - 1 - Qv[4]] === 0];
  b1 = 1 + et Qv[7] + et^2 be[1]; b2 = 1 + et Qv[6] + et^2 be[2]; b3 = 1 + et Qv[5] + et^2 be[3]; b4 = 1 + et^2 Qv[4] + et^3 be[4];
  al2 = (Qv[7] /. gr) b2/b1^2; k6 = (Qv[6] /. gr) b3 b1/b2^2; k5 = ((Qv[6]^2 Qv[5]) /. gr) b4 b1^2/b2^3; x = et^7 xi; Bt = -lmb (1 + x) b1^3/b2^4;
  vBs = 1; Do[vBs = Normal[Series[GmapF[vBs, al2, k6, k5, Bt], {et, 0, 3}]], {5}];
  chk["A9: the series of vB is stable (one more iteration changes nothing to et^3) and vB = 1 - Q7 et + O(et^2)",
   Expand[Normal[Series[GmapF[vBs, al2, k6, k5, Bt], {et, 0, 3}]] - vBs] === 0 && Expand[Normal[Series[vBs, {et, 0, 1}]] - (1 - et Qv[7])] === 0];
  mus = 1/vBs - al2 k6/vBs^2 + al2^2 k5/vBs^3 - al2^3 Bt/vBs^4;
  A2s = ((k6 - al2 k5/vBs + al2^2 Bt/vBs^2)/vBs)/mus^2; A3s = ((k5 - al2 Bt/vBs)/vBs)/mus^3; A4s = (Bt/vBs)/mus^4;
  ios = (A2s^2 - 3 A3s)/(12 A4s); jos = (8/3) A2s + (9 A2s A3s - 27 A3s^2 - 2 A2s^3)/(27 A4s);
  th = Log[1 + x] + 3 Log[b1] - 4 Log[b2] - Log[vBs] - 4 Log[mus] + 3 Log[1 + ios] - 2 Log[1 - jos];
  ser = Series[th, {et, 0, 2}];
  c0 = Simplify[SeriesCoefficient[ser, 0]]; c1 = Simplify[SeriesCoefficient[ser, 1]]; c2 = Expand[Simplify[SeriesCoefficient[ser, 2]]];
  Print["  theta = ", c0, " + et (", c1, ") + et^2 (", Short[c2, 4], ") + O(et^3)"];
  chk["A9: theta has no grade-0 term and its grade-1 part is (4/3) Q6 + (3/4) Q7 = -c (the corner table's c), independent of lambda: the first correction",
   c0 === 0 && Expand[c1 - (-cE)] === 0];
  cLam = {Coefficient[c2, lmb, -1], Coefficient[c2, lmb, 1], Coefficient[c2, lmb, 2], Coefficient[c2, lmb, -2]};
  chk["A9: the grade-2 part is const - Q6^2/(4 lambda) - (10/3) Q7^2 lambda (no other powers of lambda): the two end defects (lower: 3 iota' ~ -Q6^2/(4 lambda), level 204; upper: -2 log(1 - jota') ~ (10/3) Y ~ -(10/3) Q7^2 lambda, level 208)",
   Expand[cLam[[1]] + Qv[6]^2/4] === 0 && Expand[cLam[[2]] + (10/3) Qv[7]^2] === 0 && cLam[[3]] === 0 && cLam[[4]] === 0 && Exponent[c2, lmb] == 1 && Exponent[c2, lmb, Min] == -1];
  ctrl["A9: the wrong first correction c = -(4/3) Q6 (E7's p6 value, without the big root's term) does not match", Expand[c1 - (4/3) Qv[6]] =!= 0];
  ctrl["A9: without the cancellation (Y-coefficient 8/3) the upper defect would be -(16/3) Q7^2 lambda, which is not the coefficient", Expand[cLam[[2]] + (16/3) Qv[7]^2] =!= 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A10  identities of the sharp form"];
Module[{G = GmapF[vB, pa2, kk6, kk5, bbt], muZ, X2, a2, Y, iotaD},
  chk["A10: vB = G(vB) gives vB - 1 + al2 = al2 (1 - 1/vB) + al2^2 k6/vB^2 - al2^3 k5/vB^3 + al2^4 Bt/vB^4 (G(vB) - 1 + al2 is this expression)",
   zeroQ[(G - 1 + pa2) - (pa2 (1 - 1/vB) + pa2^2 kk6/vB^2 - pa2^3 kk5/vB^3 + pa2^4 bbt/vB^4)]];
  muZ = 1/vB - pa2 kk6/vB^2 + pa2^2 kk5/vB^3 - pa2^3 bbt/vB^4;
  chk["A10: mu - 1 - Q7 = (1 - vB - Q7) + (1 - vB)(1/vB - 1) - al2 k6/vB^2 + al2^2 k5/vB^3 - al2^3 Bt/vB^4",
   zeroQ[(muZ - 1 - qq7) - ((1 - vB - qq7) + (1 - vB) (1/vB - 1) - pa2 kk6/vB^2 + pa2^2 kk5/vB^3 - pa2^3 bbt/vB^4)]];
  chk["A10: al2 mu = 1 - G(vB) identically, so at a fixed point vB = G(vB): mu = (1 - vB)/al2 (= E1/al2)", zeroQ[pa2 muZ - (1 - G)]];
  X2 = kk6 - pa2 kk5/vB; a2 = X2/(vB mu^2); Y = pa2^2 bbt/(vB^3 mu^2);
  chk["A10: iota' - Q7/4 = X2^2/(12 vB Bt) + (1/6) a2 al2^2 mu^2/vB^2 + (1/12) Y al2^2 mu^2/vB^2 - k5 mu/(4 Bt) + [(al2 - Q7) + al2 (mu - vB)/vB]/4",
   zeroQ[(X2^2/(12 vB bbt) + (1/6) a2 pa2^2 mu^2/vB^2 + (1/12) Y pa2^2 mu^2/vB^2 - kk5 mu/(4 bbt) + pa2 mu/(4 vB) - qq7/4) -
     (X2^2/(12 vB bbt) + (1/6) a2 pa2^2 mu^2/vB^2 + (1/12) Y pa2^2 mu^2/vB^2 - kk5 mu/(4 bbt) + ((pa2 - qq7) + pa2 (mu - vB)/vB)/4)]];
  chk["A10: a2 - Q6 = (k6 - Q6)/(vB mu^2) - al2 k5/(vB^2 mu^2) + Q6 (1/(vB mu^2) - 1); 1 - vB mu^2 = (1 - vB) + vB (1 - mu^2)",
   zeroQ[(a2 - qq6) - ((kk6 - qq6)/(vB mu^2) - pa2 kk5/(vB^2 mu^2) + qq6 (1/(vB mu^2) - 1))] && Expand[(1 - vB mu^2) - ((1 - vB) + vB (1 - mu^2))] === 0];
  chk["A10: Levi forms of the first-order deviations: al2 - Q7 = Q7 (b2 - b1^2)/b1^2, k6 - Q6 = Q6 (b3 b1 - b2^2)/b2^2",
   zeroQ[al2E - Qv[7] - Qv[7] (bS[2] - bS[1]^2)/bS[1]^2] && zeroQ[k6E - Qv[6] - Qv[6] (bS[3] bS[1] - bS[2]^2)/bS[2]^2]]];

summaryExit[];
