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
(* e67-b.wls [tD] [mode] -- agent d3-a3 (lr8d4), step B: CERTIFIED local bounds of the A3 chart at E6&E7 (deflation + Hessian-root chart).
   EXACT RATIONAL ARITHMETIC in every decision.  Default tD = 8, mode = "final" ("pilot": B0-B3 and a scan of regions; no data file;
   "nowrite": final without the data file).
   s = ep = e^{-t/2} <= epD; offset o = L - 206; y = |lambda| = e^{o t}; yh = ep^4/y = e^{-(2 + o) t}; yu = ep^4 y = e^{-(2 - o) t}; yh yu = ep^8.
   B0  constants.
   B1  the base system for |lambda| >= ep^6 (o >= -3, levels >= 203), all t >= tD: unknowns (base, nh), nh := lambda/(T3 - lambda); polydisc
       |base_j - sigma_j| <= K_j ep^n_j, |nh + 1| <= q/(1 - q), q := KT ep^14/y; self-map, contraction: a unique fixed point, holomorphic in lambda.
   B2  THE DEFLATION LAYER on DR = {t >= tD, o >= -3, yu <= 2}: the big-root map G(v) = 1 - al2/v + al2^2 k6/v^2 - al2^3 k5/v^3 + al2^4 Bt/v^4 maps
       |v - 1| <= 1/50 into |v - 1| <= vbar and contracts; Rouche on |v| = 1/2 (exactly four small roots inside, the fifth is vB, simple);
       |mu - 1| <= mubar (mu = E1/al2); the cancellation-free coefficients (e67-a A2); a design control (the naive coefficient).
   B3  the chart on a region CR = {t >= tD, yh <= yhD, yu <= yuD}: the arm part (al2, k6, k5, Bt, X2, a2, Y, a3, eta, A2, A3, 1/A4, iota', jota' via the
       decompositions of e67-a A4); theta = log(1 + x) + 3 log b1 - 4 log b2 - log vB - 4 log mu + 3 log(1 + iota') - 2 log(1 - jota');
       THE SHARP FORM |theta - (4/3) Q6 - (3/4) Q7| <= Theta2 (e67-a A10) and THE MAJORANT Theta := (25/12) ep^2 + Theta2 (>= |c| + Theta2);
       the Hessian-root Moebius chart on Pn (E7 d3a3-b B5 with tri-polys, A-disc radius rA = RA0 ep^4 + RAu yu); the Phi terms
       PhiBar = 2 Ups(X1) + 2 Ups(X2), X1 >= |c1|/min|u|, X2 >= |c2| max|u|.
   B4  ranges: Tier S (E6's lem:E6IL conditions: q, |b - 1|, |mu - 1|, |iota'|, |jota'| <= 1/8, |vB - 1| <= 1/50, X1, X2 <= 1/2, the chart
       conditions <= 1/2, Theta <= 1/3) and Tier X (every validity quantity <= 1/2): fixed offset ranges [-2, oHi] (bisection on the grid 1/64),
       threshold forms {yu <= K} (upper) and {yh <= K'} (lower); Theta and PhiBar profiles on sub-ranges.
   B5  WHY NOT LOWER (certified): at o = -2, |theta| >= thetaLo for every t >= tD and every arg lambda; at o = -2 - 1/16, t = 64, |theta| > 1/3.
   B6  WHY NOT HIGHER (certified): for every t >= tD, 1 - jota' has exactly one zero in K1 < delta^2 |lambda| < K2 (K1 < 3/5 < K2): there J(Pn) = 0,
       lamEx = oo, no Moebius chart onto the A3 model; at o = 2 sup |theta| > 1/3 on the circle, for every t.
   B7  multiple roots (exactly one point per t on the range: the critical value, the top pair f2 = f3 of the four small roots), Cauchy bounds.
   B8  consistency with LR8C1/c1-a3 (base radii; the critical value) and C1's |theta_crit| (a control: own-rate terms dropped).
   B9  controls; B10 the data file data/local-E6E7.m. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/e67-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tD = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
mode = If[Length[argsB] >= 2 && MemberQ[{"final", "pilot", "nowrite"}, argsB[[2]]], argsB[[2]], "final"];
Print["e67-b.wls   ", DateString[], "   tD = ", tD, "   mode = ", mode, "   ", $Version];
chk["B0: the inputs have the recorded sha256 (group data, Levi forms 1..8, corner table, C1 file enc-E6E7.m)", inputShaOK];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B0  constants"];
epD = If[tD == 8, 1832/10^5, Ceiling[N[Exp[-tD/2], 30] 10^6 + 1]/10^6];
epLo = If[tD == 8, 1831/10^5, Floor[N[Exp[-tD/2], 30] 10^6 - 1]/10^6];
chk["B0: epD >= e^{-tD/2} (epD times a lower bound of e^{tD/2} is >= 1)", epD expBounds[tD/2][[1]] >= 1];
chk["B0: epLo <= e^{-tD/2} (epLo times an upper bound of e^{tD/2} is <= 1)", epLo expBounds[tD/2][[2]] <= 1];
ctrl["B0: 1830/10^5 is NOT >= e^{-4} (the epD test is not vacuous)", ! ((1830/10^5) expBounds[4][[1]] >= 1)];
KT = If[tD == 8, 1001/1000, rndUpDec[1 + 2 epD^2, 6]];
oB = -3;
Print["  epD = ", epD, ", epLo = ", epLo, ", KT = ", KT, ", base region o >= ", oB];
one = tpConst[1];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B1  the base system on |lambda| >= ep^6 (o >= -3), all t >= tD"];
sdev = Table[Map[rndUpSig, epCap[sigHist[baseIdx[[j]], 0], 60, epD]], {j, 7}];
sdev3 = Map[rndUpSig, epCap[sigHist[3, 0], 60, epD]];
chk["B1: the majorants of sigma_j - 1 are s-polys with non-negative rational coefficients and integer exponents (orbit histograms, capped at s^60, rounded up)",
  AllTrue[Append[sdev, sdev3], epCheck]];
Print["  |sigma - 1| orders (a1, a2, b4, b3, b2, b1, g; sigma3): ", epMin /@ sdev, ", ", epMin[sdev3], tmL[]];
CqB = rndUpSig[1/(1 - KT epD^8)];
KU = CqB;
udevOf[rad_] := Table[epAt[sdev[[j]], epD] + rad[[j, 1]] epD^rad[[j, 2]], {j, 7}];
bndsOf[rad_] := Join[Table[{baseSyms[[j]], 1 + udevOf[rad][[j]], 0}, {j, 7}], {{Ww, KU, 8}}, Qbnd];
baseMaj[rad_] := Module[{b = bndsOf[rad]}, {Table[majRules[RWcr[[baseIdx[[j]]]], b], {j, 7}], majRules[RWcr[[3]], b]}];
radB = ConstantArray[{1/100, 0}, 7];
Do[{Mj, M3} = baseMaj[radB]; radB = Table[{rndUpDec[2 epBound[Mj[[j]], epMin[Mj[[j]]], epD], 8], epMin[Mj[[j]]]}, {j, 7}], {it, 4}];
{Mj, M3} = baseMaj[radB];
Print["  base radii {K_j, n_j} (a1, a2, b4, b3, b2, b1, g): ", radB, tmL[]];
chk["B1: base self-map: |R_j| <= M_j(ep) <= K_j ep^n_j for all ep <= epD (min exponent of M_j >= n_j; M_j(ep)/ep^n_j is non-decreasing)",
  AllTrue[Table[epMin[Mj[[j]]] >= radB[[j, 2]] && epBound[Mj[[j]], radB[[j, 2]], epD] <= radB[[j, 1]], {j, 7}], TrueQ]];
KTval = 1 + epAt[sdev3, epD] + epAt[M3, epD];
chk["B1: |T3| = |M_q| |sigma3 - R3| <= KT ep^14: 1 + |sigma3 - 1| + |R3| <= " <> sci[KTval] <> " <= KT = " <> ToString[KT, InputForm], KTval <= KT];
chk["B1: nh self-map: |F_nh + 1| = |x/(1 + x)| <= q/(1 - q), q = |x| = |T3/lambda| <= KT ep^14/y <= KT epD^8 < 1 (e67-a A7)", KT epD^8 < 1];
chk["B1: domain: |b1 - 1|, |b2 - 1| <= " <> sci[Max[udevOf[radB][[{posB1, posB2}]]]] <> " < 1/10", Max[udevOf[radB][[{posB1, posB2}]]] < 1/10];
Module[{bnds = bndsOf[radB], dB, dU, d3B, d3U, rows, L8, minOrd, lip},
  dB = Table[majRules[dRules[RWcr[[baseIdx[[j]]]], l], bnds], {j, 7}, {l, 7}];
  dU = Table[majRules[dRules[RWcr[[baseIdx[[j]]]], 8], bnds], {j, 7}];
  d3B = Table[majRules[dRules[RWcr[[3]], l], bnds], {l, 7}];
  d3U = majRules[dRules[RWcr[[3]], 8], bnds];
  rows = Table[Fold[epAdd, <||>, Join[Table[If[Length[dB[[j, l]]] == 0, <||>, epMul[dB[[j, l]], <|radB[[l, 2]] - radB[[j, 2]] -> radB[[l, 1]]/radB[[j, 1]]|>]], {l, 7}],
       {If[Length[dU[[j]]] == 0, <||>, epMul[dU[[j]], <|16 - radB[[j, 2]] -> KT CqB/radB[[j, 1]]|>]]}]], {j, 7}];
  L8 = Fold[epAdd, <||>, Join[Table[If[Length[d3B[[l]]] == 0, <||>, epMul[d3B[[l]], <|radB[[l, 2]] -> radB[[l, 1]] CqB/KT|>]], {l, 7}], {epMul[d3U, <|16 -> CqB^2|>]}]];
  rows = Append[rows, L8];
  minOrd = Min[epMin /@ rows];
  lip = If[minOrd >= 0, Max[epBound[#, 0, epD] & /@ rows], $Failed];
  Print["  weighted Lipschitz bound: min exponent ", minOrd, ", value ", If[lip === $Failed, "n/a", sci[lip]], tmL[]];
  baseLip = lip;
  chk["B1: the map (base, nh) -> (sigma - R(base, M_q nh/lambda), lambda/(T3 - lambda)) is a contraction of the polydisc for every |lambda| >= ep^6 and t >= tD (weighted Lipschitz <= value at epD < 1/2; rows: |dF_j/dnh| r_nh <= |dR_j/dUu| KT CqB ep^16, |dF_nh/dbase| r/r_nh <= |dR3/dbase| r CqB/KT, |dF_nh/dnh| <= CqB^2 ep^16 |dR3/dUu|): a UNIQUE fixed point, holomorphic in lambda (the base data of the fibre over Lambda = kappa_p lambda)",
   lip =!= $Failed && lip < 1/2]];
Module[{radW = ReplacePart[radB, 2 -> {radB[[2, 1]]/4, radB[[2, 2]]}], MjW},
  MjW = baseMaj[radW][[1]];
  ctrl["B1: the a2 base radius divided by 4: the base self-map inequality FAILS", ! (epMin[MjW[[2]]] >= radW[[2, 2]] && epBound[MjW[[2]], radW[[2, 2]], epD] <= radW[[2, 1]])]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B2  the deflation layer on DR = {t >= tD, o >= -3, yu <= 2}"];
sCompress[s_Association] := <|epMin[s] -> rndUpSig[epBound[s, epMin[s], epD]]|>;
eB1s = sCompress[epAdd[sdev[[posB1]], <|radB[[posB1, 2]] -> radB[[posB1, 1]]|>]];
eB2s = sCompress[epAdd[sdev[[posB2]], <|radB[[posB2, 2]] -> radB[[posB2, 1]]|>]];
eB3s = sCompress[epAdd[sdev[[posB3]], <|radB[[posB3, 2]] -> radB[[posB3, 1]]|>]];
eB4s = sCompress[epAdd[sdev[[posB4]], <|radB[[posB4, 2]] -> radB[[posB4, 1]]|>]];
chk["B2: the only s-order-2 term of sigma_7 - 1 is Q7 and of sigma_6 - 1 is Q6 (one weight each)", sigHist[7, 0][2] === 1 && sigHist[6, 0][2] === 1 && Expand[sigLow[7, 2] - 1 - Qv[7]] === 0 && Expand[sigLow[6, 2] - 1 - Qv[6]] === 0];
d1s = sCompress[epAdd[KeyDrop[Map[rndUpSig, epCap[sigHist[7, 0], 60, epD]], {2}], <|radB[[posB1, 2]] -> radB[[posB1, 1]]|>]];   (* |b1 - 1 - Q7| <= |sigma7 - 1 - Q7| + |R7| *)
d2s = sCompress[epAdd[KeyDrop[Map[rndUpSig, epCap[sigHist[6, 0], 60, epD]], {2}], <|radB[[posB2, 2]] -> radB[[posB2, 1]]|>]];   (* |b2 - 1 - Q6| <= |sigma6 - 1 - Q6| + |R6| *)
shS[a_] := StringRiffle[KeyValueMap[sci[#2] <> " ep^" <> ToString[#1] &, a], " + "];
Print["  |b1 - 1| <= ", shS[eB1s], ", |b2 - 1| <= ", shS[eB2s], ", |b3 - 1| <= ", shS[eB3s], ", |b4 - 1| <= ", shS[eB4s], ";  |b1 - 1 - Q7| <= ", shS[d1s], ", |b2 - 1 - Q6| <= ", shS[d2s]];
chk["B2: the orders of |b1 - 1|, |b2 - 1|, |b3 - 1|, |b4 - 1|, |b1 - 1 - Q7|, |b2 - 1 - Q6| are 2, 2, 2, 4, 4, 4", Keys /@ {eB1s, eB2s, eB3s, eB4s, d1s, d2s} === {{2}, {2}, {2}, {4}, {4}, {4}}];
eB1 = tpFromS[eB1s]; eB2 = tpFromS[eB2s]; eB3 = tpFromS[eB3s]; eB4 = tpFromS[eB4s]; d1t = tpFromS[d1s]; d2t = tpFromS[d2s];
YUD = 2;
rgE = epD; rgH = 1; rgU = YUD;
CB1 = rndUpSig[1/(1 - st[eB1])]; CB2 = rndUpSig[1/(1 - st[eB2])];
abar = tpScale[tpMul[tpMono[1, 2, 0, 0], tpAdd[one, eB2]], CB1^2];
k6bar = tpScale[tpMul[tpMono[1, 2, 0, 0], tpAdd[one, eB3], tpAdd[one, eB1]], CB2^2];
k5bar = tpScale[tpMul[tpMono[1, 6, 0, 0], tpAdd[one, eB4], tpPow[tpAdd[one, eB1], 2]], CB2^3];
BtD = tpScale[tpMul[tpMono[1, -4, 0, 1], tpAdd[one, tpMono[KT, 8, 0, 0]], tpPow[tpAdd[one, eB1], 3]], CB2^4];
rV = 1/50; CV = 1/(1 - rV);
vMapTerms[cv_] := {tpScale[abar, cv], tpScale[tpMul[tpPow[abar, 2], k6bar], cv^2], tpScale[tpMul[tpPow[abar, 3], k5bar], cv^3], tpScale[tpMul[tpPow[abar, 4], BtD], cv^4]};
lipMap[cv_] := tpAdd[tpScale[abar, cv^2], tpScale[tpMul[tpPow[abar, 2], k6bar], 2 cv^3], tpScale[tpMul[tpPow[abar, 3], k5bar], 3 cv^4], tpScale[tpMul[tpPow[abar, 4], BtD], 4 cv^5]];
Gbar = Fold[tpAdd, <||>, vMapTerms[CV]];
LipG = lipMap[CV];
chk["B2: Gbar, LipG are monotone tri-polys (non-negative coefficients and exponents)", tpMonotone[Gbar] && tpMonotone[LipG]];
Print["  on DR: |al2| <= ", sci[st[abar]], ", |k6| <= ", sci[st[k6bar]], ", |k5| <= ", sci[st[k5bar]], ", |al2^4 Bt| <= ", sci[st[tpMul[tpPow[abar, 4], BtD]]],
  ";  Gbar = ", sci[st[Gbar]], ", LipG = ", sci[st[LipG]]];
chk["B2: the big-root map G maps {|v - 1| <= 1/50} into {|v - 1| <= Gbar} with Gbar <= " <> sci[st[Gbar]] <> " <= 1/50 on DR (all t >= tD), and is a contraction there (|G'| <= " <> sci[st[LipG]] <> " <= 1/2): a unique root vB of P in the disc, holomorphic in lambda",
  st[Gbar] <= rV && st[LipG] <= 1/2];
Module[{gLo = (1/8) (1/2 - st[abar]), gUp = 1/32 + st[tpMul[tpPow[abar, 2], k6bar]]/4 + st[tpMul[tpPow[abar, 3], k5bar]]/2 + st[tpMul[tpPow[abar, 4], BtD]]},
  Print["  separation (Rouche on |v| = 1/2 against -v^3 (v - al2)): |g| >= ", sci[gLo], " > |P - g| <= ", sci[gUp]];
  chk["B2 (D6' (S) on DR): Rouche on |v| = 1/2 against g = -v^3 (v - al2): (1/8)(1/2 - |al2|) > 1/32 + |al3|/4 + |al4|/2 + |bf|, |al2| < 1/2: P has exactly four roots in |v| < 1/2; the disc |v - 1| <= 1/50 lies outside, so vB is the fifth root f1/b1, simple",
   st[abar] < 1/2 && gLo > gUp && 1 - rV > 1/2]];
(* refinement: at the fixed point |vB - 1| <= Gbar <= GbarStar (its value at the corner), so |1/vB| <= CVf := 1/(1 - GbarStar) and |vB - 1| = |G(vB) - 1| <= Gbar computed with CVf *)
CVf = rndUpSig[1/(1 - st[Gbar])];
vbar = Fold[tpAdd, <||>, vMapTerms[CVf]];
chk["B2: refinement at the fixed point: |1/vB| <= CVf = 1/(1 - Gbar*) = " <> sci[CVf] <> ", hence |vB - 1| = |G(vB) - 1| <= vbar := G-bound with CVf <= " <> sci[st[vbar]] <> " (monotone)",
  tpMonotone[vbar] && st[vbar] <= st[Gbar] && CVf < CV];
mubar = tpAdd[tpScale[vbar, CVf], tpScale[tpMul[abar, k6bar], CVf^2], tpScale[tpMul[tpPow[abar, 2], k5bar], CVf^3], tpScale[tpMul[tpPow[abar, 3], BtD], CVf^4]];
chk["B2: mu = E1/al2 = 1/vB - al2 k6/vB^2 + al2^2 k5/vB^3 - al2^3 Bt/vB^4 (e67-a A2): |mu - 1| <= mubar = vbar CVf + .. <= " <> sci[st[mubar]] <> " <= 1/8 on DR",
  tpMonotone[mubar] && st[mubar] <= 1/8];
Module[{naive = tpAdd[abar, tpMul[tpAdd[one, vbar], vbar]], alLo = (1 - st[eB2])/(1 + st[eB1])^2},
  ctrl["B2 (design control): the naive form e2 = al2 + vB (vB - 1) gives only |E2| <= " <> sci[st[naive]] <> " (order ep^2), i.e. |A2| <~ " <> sci[st[naive]/(alLo^2 epLo^4)] <> " >> 1 at t = tD: the cancellation-free form is needed",
   st[naive]/(alLo^2 epLo^4) > 1]];
Module[{rW = st[Gbar]/4, cvW, gW},
  cvW = 1/(1 - rW); gW = Fold[tpAdd, <||>, vMapTerms[cvW]];
  ctrl["B2: the big-root disc radius Gbar*/4: the self-map inequality G-bound <= radius FAILS (the fixed point is at distance ~ |al2| from 1)", ! (st[gW] <= rW)]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B3  the chart on a region CR = {yh <= yhD, yu <= yuD}: arm part, sharp form, Theta, Moebius chart, Phi"];
(* deviation of a product of (1 + u_i)^k_i from 1, without subtraction: dev(U, V) = U + V + U V *)
devMul[u_Association, v_Association] := tpAdd[u, v, tpMul[u, v]];
devPow[u_Association, k_Integer?Positive] := Fold[devMul, u, ConstantArray[u, k - 1]];
armPart[yhD_, yuD_] := Module[{qbar, Cq, Btbar, invBt, CMu, mu1, x2bar, a2bar, Ybar, a3bar, etabar, invA4, pab, pbb, ibLow, ibRest, ibFC, ibar, J1bar, jbar, vals,
    dAl, dB, dMu, dI, dk6, dVM, da2, dJ, brk, Th2, Th, ThU, eYbar},
   rgE = epD; rgH = yhD; rgU = yuD;
   qbar = tpMono[KT, 10, 1, 0];                                                           (* |x| <= KT ep^14/y = KT ep^10 yh *)
   If[st[qbar] >= 1/2, Return[<|"ok" -> False, "why" -> "q"|>]];
   Cq = rndUpSig[1/(1 - st[qbar])];
   Btbar = tpScale[tpMul[tpMono[1, -4, 0, 1], tpAdd[one, qbar], tpPow[tpAdd[one, eB1], 3]], CB2^4];        (* |Bt| = y |1 + x| |b1|^3/|b2|^4, y = ep^-4 yu *)
   invBt = tpScale[tpMul[tpMono[1, -4, 1, 0], tpPow[tpAdd[one, eB2], 4]], CB1^3 Cq];                      (* 1/|Bt| <= |b2|^4/(y (1 - q) |b1|^3), 1/y = ep^-4 yh *)
   CMu = rndUpSig[1/(1 - st[mubar])]; mu1 = tpAdd[one, mubar];
   x2bar = tpAdd[k6bar, tpScale[tpMul[abar, k5bar], CVf]];                                   (* |X2| = |k6 - al2 k5/vB| *)
   a2bar = tpScale[x2bar, CVf CMu^2];
   Ybar = tpScale[tpMul[tpPow[abar, 2], Btbar], CVf^3 CMu^2];
   a3bar = tpScale[k5bar, CVf CMu^3];
   etabar = tpScale[tpMul[abar, Btbar], CVf^2 CMu^3];
   invA4 = tpMul[tpAdd[one, vbar], tpPow[mu1, 4], invBt];                                     (* 1/|A4| = |vB mu^4/Bt| *)
   pab = tpAdd[a2bar, Ybar]; pbb = tpAdd[a3bar, etabar];                                       (* |A2|, |A3| *)
   ibLow = tpScale[tpMul[tpPow[x2bar, 2], invBt], CVf/12];                                    (* |X2^2/(12 vB Bt)| : the lower-end term *)
   ibRest = tpAdd[tpScale[tpMul[a2bar, tpPow[abar, 2], tpPow[mu1, 2]], CVf^2/6], tpScale[tpMul[Ybar, tpPow[abar, 2], tpPow[mu1, 2]], CVf^2/12], tpScale[tpMul[k5bar, mu1, invBt], 1/4]];
   ibFC = tpScale[tpMul[abar, mu1], CVf/4];                                                   (* |al2 mu/(4 vB)| : the first correction Q7/4 *)
   ibar = tpAdd[ibLow, ibRest, ibFC];
   J1bar = tpAdd[
     tpScale[tpAdd[tpMul[a2bar, k5bar, mu1, invBt], tpScale[tpMul[a2bar, abar, mu1], CVf], tpScale[tpMul[tpPow[abar, 2], k5bar], CVf^3 CMu], tpScale[tpMul[Ybar, abar, mu1], CVf]], 1/3],
     tpScale[tpMul[tpPow[k5bar, 2], invBt], CVf CMu^2], tpScale[tpMul[k5bar, abar], 2 CVf^2 CMu^2],
     tpScale[tpAdd[tpScale[tpMul[a2bar, tpPow[x2bar, 2], invBt], CVf], tpScale[tpMul[tpAdd[tpScale[tpPow[a2bar, 2], 3], tpScale[tpMul[a2bar, Ybar], 3], tpPow[Ybar, 2]], tpPow[abar, 2], tpPow[mu1, 2]], CVf^2]], 2/27]];
   jbar = tpAdd[tpScale[a2bar, 8/3], tpScale[Ybar, 5/3], J1bar];
   (* |Y/Y0 - 1|, Y0 = -Q7^2 lambda: Y/Y0 = (1 + x)/D, D = b1 b2^2 vB^3 mu^2 (e67-a A4): |Y/Y0 - 1| <= (q + |D - 1|)/|D| *)
   eYbar = tpScale[tpAdd[qbar, devMul[devMul[eB1, devPow[eB2, 2]], devMul[devPow[vbar, 3], devPow[mubar, 2]]]],
     rndUpSig[1/((1 - st[eB1]) (1 - st[eB2])^2 (1 - st[vbar])^3 (1 - st[mubar])^2)]];
   vals = <|"q" -> st[qbar], "eB1" -> st[eB1], "eB2" -> st[eB2], "vB" -> st[vbar], "mu" -> st[mubar], "iota" -> st[ibar], "jota" -> st[jbar]|>;
   (* the sharp form (e67-a A10) *)
   dAl = tpScale[tpMul[tpMono[1, 2, 0, 0], tpAdd[eB2, tpScale[eB1, 2], tpPow[eB1, 2]]], CB1^2];                      (* |al2 - Q7| = |Q7| |b2 - b1^2|/|b1|^2 *)
   dB = tpAdd[dAl, tpScale[tpMul[abar, vbar], CVf], tpScale[tpMul[tpPow[abar, 2], k6bar], CVf^2], tpScale[tpMul[tpPow[abar, 3], k5bar], CVf^3], tpScale[tpMul[tpPow[abar, 4], Btbar], CVf^4]];
   dMu = tpAdd[dB, tpScale[tpPow[vbar, 2], CVf], tpScale[tpMul[abar, k6bar], CVf^2], tpScale[tpMul[tpPow[abar, 2], k5bar], CVf^3], tpScale[tpMul[tpPow[abar, 3], Btbar], CVf^4]];
   dI = tpAdd[ibLow, ibRest, tpScale[tpAdd[dAl, tpScale[tpMul[abar, tpAdd[mubar, vbar]], CVf]], 1/4]];
   dk6 = tpScale[tpMul[tpMono[1, 2, 0, 0], tpAdd[eB3, eB1, tpMul[eB3, eB1], tpScale[eB2, 2], tpPow[eB2, 2]]], CB2^2];   (* |k6 - Q6| = |Q6| |b3 b1 - b2^2|/|b2|^2 *)
   dVM = tpScale[devMul[vbar, devPow[mubar, 2]], CVf CMu^2];                                                           (* |1/(vB mu^2) - 1| <= |vB mu^2 - 1|/|vB mu^2| *)
   da2 = tpAdd[tpScale[dk6, CVf CMu^2], tpScale[tpMul[abar, k5bar], CVf^2 CMu^2], tpMul[tpMono[1, 2, 0, 0], dVM]];
   dJ = tpAdd[tpScale[da2, 8/3], tpScale[Ybar, 5/3], J1bar];
   brk = <|"x" -> tpUps[qbar], "b1" -> tpScale[tpAdd[d1t, tpLogQuad[eB1]], 3], "b2" -> tpScale[tpAdd[d2t, tpLogQuad[eB2]], 4], "vB" -> tpAdd[dB, tpLogQuad[vbar]],
     "mu" -> tpScale[tpAdd[dMu, tpLogQuad[mubar]], 4]|>;
   If[vals["iota"] < 1, brk["iota"] = tpScale[tpAdd[dI, tpLogQuad[ibar]], 3]];
   If[vals["jota"] < 1, brk["jota"] = tpScale[tpAdd[dJ, tpLogQuad[jbar]], 2]];
   If[vals["iota"] >= 1 || vals["jota"] >= 1, Return[<|"ok" -> False, "why" -> "iota/jota >= 1", "vals" -> vals, "a2bar" -> a2bar, "Ybar" -> Ybar, "J1bar" -> J1bar,
      "ibar" -> ibar, "jbar" -> jbar, "eYbar" -> eYbar, "ibLow" -> ibLow, "ibRest" -> ibRest, "ibFC" -> ibFC, "x2bar" -> x2bar, "invBt" -> invBt, "Btbar" -> Btbar, "qbar" -> qbar,
      "brackets" -> brk, "yhD" -> yhD, "yuD" -> yuD|>]];
   Th2 = Fold[tpAdd, <||>, Values[brk]];
   Th = tpAdd[tpMono[25/12, 2, 0, 0], Th2];                                                   (* |theta| <= |(4/3) Q6 + (3/4) Q7| + Theta2 <= (25/12) ep^2 + Theta2 *)
   ThU = Fold[tpAdd, <||>, {tpUps[qbar], tpScale[tpUps[eB1], 3], tpScale[tpUps[eB2], 4], tpUps[vbar], tpScale[tpUps[mubar], 4], tpScale[tpUps[ibar], 3], tpScale[tpUps[jbar], 2]}];
   <|"ok" -> True, "yhD" -> yhD, "yuD" -> yuD, "qbar" -> qbar, "Cq" -> Cq, "Btbar" -> Btbar, "invBt" -> invBt, "CMu" -> CMu, "mu1" -> mu1, "x2bar" -> x2bar, "a2bar" -> a2bar,
     "Ybar" -> Ybar, "a3bar" -> a3bar, "etabar" -> etabar, "invA4" -> invA4, "pab" -> pab, "pbb" -> pbb, "ibLow" -> ibLow, "ibRest" -> ibRest, "ibFC" -> ibFC,
     "ibar" -> ibar, "J1bar" -> J1bar, "jbar" -> jbar, "eYbar" -> eYbar, "brackets" -> brk, "Theta2" -> Th2, "Theta" -> Th, "ThetaUps" -> ThU,
     "vals" -> Join[vals, <|"Theta" -> st[Th]|>]|>];
(* THE A-DISC: centre A0 := A2/3 + 2 (A2/3)^2 - Y/8 (an explicit holomorphic function of lambda), radius rA = RA0 ep^4 + RAu yu.  On the disc
   |A - A2/3| <= dlb := 2 (|A2|/3)^2 + |Y|/8 + rA, |A| <= Ab := |A2|/3 + dlb, and (e67-a A5b)
     T(A) - A0 = 2 (A^2 - (A2/3)^2) - (p1^2/(8 p0) - Y/8),  p1 = eta - a3 + E', E' = 3A^2 + 4A^3 - 6 dl A,
     p1^2/(8 p0) - Y/8 = [2 eta (E' - a3) + (E' - a3)^2]/(8 p0) - Y E0/(8 p0)   (Y = eta^2/A4, p0 = A4 + E0). *)
moebiusAt[arm_, RA0_, RAu_] := moebiusAtW[arm, RA0, RAu, True];
moebiusAtW[arm_, RA0_, RAu_, withShift_] := Module[{rA, dlb, Ab, Ep, p1b, p2b, E0b, E0F, C0, invP0, SA, sp, LA, E1b, gb, eQ, eQd, CQ, Spb, Splo, Slo, c2b, c1b, sSp, sS},
   rgE = epD; rgH = arm["yhD"]; rgU = arm["yuD"];
   rA = tpAdd[tpMono[RA0, 4, 0, 0], tpMono[RAu, 0, 0, 1]];
   dlb = tpAdd[tpScale[tpPow[arm["pab"], 2], 2/9], If[withShift, tpScale[arm["Ybar"], 1/8], <||>], rA];
   Ab = tpAdd[tpScale[arm["pab"], 1/3], dlb];
   Ep = tpAdd[tpScale[tpPow[Ab, 2], 3], tpScale[tpPow[Ab, 3], 4], tpScale[tpMul[dlb, Ab], 6]];
   p1b = tpAdd[arm["etabar"], arm["a3bar"], Ep];                                                             (* p1 = eta - a3 + E' *)
   p2b = tpAdd[tpScale[tpPow[Ab, 2], 6], tpScale[dlb, 3]];                                                   (* p2 = 6A^2 - 3 dl *)
   E0b = tpAdd[tpPow[Ab, 4], tpPow[Ab, 3], tpMul[arm["pab"], tpPow[Ab, 2]], tpMul[arm["pbb"], Ab]];
   E0F = tpMul[E0b, arm["invA4"]];
   If[! tpMonotone[E0F] || st[E0F] >= 1/2, Return[<|"ok" -> False, "why" -> "E0F"|>]];
   C0 = rndUpSig[1/(1 - st[E0F])];
   invP0 = tpScale[arm["invA4"], C0];
   SA = tpAdd[tpScale[tpMul[dlb, tpAdd[tpScale[arm["pab"], 2/3], dlb]], 2],
     tpScale[tpMul[tpAdd[tpScale[tpMul[arm["etabar"], tpAdd[Ep, arm["a3bar"]]], 2], tpPow[tpAdd[Ep, arm["a3bar"]], 2]], invP0], 1/8],
     tpScale[tpMul[arm["Ybar"], E0b, invP0], 1/8]];                                                          (* |T(A) - A0| *)
   sp = tpSplitScale[SA];
   LA = tpAdd[tpScale[Ab, 4], tpScale[tpMul[p1b, p2b, invP0], 1/2], tpScale[tpMul[tpPow[p1b, 3], tpPow[invP0, 2]], 1/8]];
   E1b = tpAdd[tpScale[tpMul[arm["pab"], dlb], 2], tpScale[tpPow[dlb, 2], 3], tpScale[tpPow[Ab, 3], 4], tpScale[tpMul[dlb, Ab], 6]];
   gb = tpScale[tpAdd[arm["ibar"], tpScale[tpMul[E1b, arm["invA4"]], 1/4]], C0];
   eQ = tpAdd[tpScale[tpMul[Ab, gb], 4], tpMul[p2b, tpPow[gb, 2]], tpScale[tpMul[p1b, tpPow[gb, 3]], 3/4]];
   eQd = tpAdd[tpScale[Ab, 4], tpScale[tpMul[p2b, gb], 2], tpScale[tpMul[p1b, tpPow[gb, 2]], 2]];
   If[! AllTrue[{LA, gb, eQ, eQd}, tpMonotone], Return[<|"ok" -> False, "why" -> "not monotone"|>]];
   If[st[gb] + st[eQ] >= 1/2 || st[eQd] >= 1/2 || st[Ab] st[gb] >= 1/2, Return[<|"ok" -> False, "why" -> "Q/S'", "gb" -> st[gb], "eQ" -> st[eQ], "eQd" -> st[eQd]|>]];
   CQ = rndUpSig[1/(1 - st[gb] - st[eQ])];
   Spb = tpScale[tpAdd[one, eQd], CQ];
   Splo = rndDnSig[(1 - st[eQd])/(1 + st[gb] + st[eQ])];
   Slo = rndDnSig[Splo (1 - st[Ab] st[gb])];
   c2b = tpMul[gb, Spb];
   c1b = tpScale[Ab, rndUpSig[1/Slo]];
   sSp = tpScale[tpAdd[gb, tpScale[Ab, 4], tpScale[tpMul[Ab, gb], 4], tpScale[tpMul[p2b, gb], 2], tpMul[p2b, tpPow[gb, 2]], tpScale[tpMul[p1b, tpPow[gb, 2]], 2],
       tpScale[tpMul[p1b, tpPow[gb, 3]], 3/4]], CQ];
   sS = tpAdd[sSp, tpMul[Spb, Ab, gb]];
   <|"ok" -> True, "RA0" -> RA0, "RAu" -> RAu, "rA" -> rA, "dlb" -> dlb, "Ab" -> Ab, "p1b" -> p1b, "p2b" -> p2b, "E0F" -> E0F, "SA" -> SA, "split" -> sp, "LA" -> LA, "gb" -> gb, "eQ" -> eQ,
     "eQd" -> eQd, "Spb" -> Spb, "Splo" -> Splo, "Slo" -> Slo, "c2b" -> c2b, "c1b" -> c1b, "sSp" -> sSp, "sS" -> sS|>];
(* the radii (RA0, RAu) are PROPOSED by iterating the split bounds with a slack factor 9/8 (rounded up), then VERIFIED (selfMap) *)
moebius[arm_] := Module[{r0 = 1/10^6, ru = 1/10^6, m, it},
   Do[m = moebiusAt[arm, r0, ru];
    If[! TrueQ[m["ok"]] || m["split"] === $Failed, Break[]];
    {r0, ru} = {rndUpDec[(9/8) st[m["split"][[1]]], 6], Max[rndUpDec[(9/8) st[m["split"][[2]]], 6], 1/10^6]}, {it, 8}];
   m = moebiusAt[arm, r0, ru];
   If[! TrueQ[m["ok"]], Return[m]];
   Module[{sm = (m["split"] =!= $Failed && tpMonotone[m["split"][[1]]] && tpMonotone[m["split"][[2]]] && st[m["split"][[1]]] <= r0 && st[m["split"][[2]]] <= ru)},
    Join[m, <|"selfMap" -> sm, "why" -> If[sm, "", "A self-map: G0* = " <> If[m["split"] === $Failed, "n/a", sci[st[m["split"][[1]]]] <> " vs RA0 = " <> sci[r0] <> ", Gu* = " <> sci[st[m["split"][[2]]]] <> " vs RAu = " <> sci[ru]]]|>]]];
phiPart[arm_, mb_, ThStar_] := Module[{eTh = expBounds[ThStar][[2]], KL3, KL4, X1B, X2B, PhiB},
   rgE = epD; rgH = arm["yhD"]; rgU = arm["yuD"];
   KL3 = upPow[2 eTh, 1/3]; KL4 = upPow[eTh, 1/4];
   (* model roots at lam = lamEx, |lam| in [y e^-Theta, y e^Theta]: 1/min|u| <= 1 + (2/|lam|)^(1/3) <= 1 + KL3 y^(-1/3) = 1 + KL3 ep^(-4/3) yh^(1/3);
      max|u| <= 1 + |lam|^(1/4) <= 1 + KL4 y^(1/4) = 1 + KL4 ep^(-1) yu^(1/4)  (e67-c C5) *)
   X1B = tpMul[mb["c1b"], tpAdd[one, tpMono[KL3, -4/3, 1/3, 0]]];
   X2B = tpMul[mb["c2b"], tpAdd[one, tpMono[KL4, -1, 0, 1/4]]];
   If[! (tpMonotone[X1B] && tpMonotone[X2B]) || st[X1B] >= 1/2 || st[X2B] >= 1/2, Return[<|"ok" -> False, "X1" -> If[tpMonotone[X1B], st[X1B], "n/m"], "X2" -> If[tpMonotone[X2B], st[X2B], "n/m"]|>]];
   PhiB = tpAdd[tpScale[tpUps[X1B], 2], tpScale[tpUps[X2B], 2]];
   <|"ok" -> True, "KL3" -> KL3, "KL4" -> KL4, "X1" -> X1B, "X2" -> X2B, "PhiBar" -> PhiB|>];
tierThr = <|
   "S" -> <|"q" -> 1/8, "eB1" -> 1/8, "eB2" -> 1/8, "vB" -> 1/50, "mu" -> 1/8, "iota" -> 1/8, "jota" -> 1/8, "E0F" -> 1/2, "LA" -> 1/2, "gamQ" -> 1/2,
     "eQd" -> 1/2, "Agam" -> 1/2, "X1" -> 1/2, "X2" -> 1/2, "Theta" -> 1/3|>,
   "X" -> <|"q" -> 1/2, "eB1" -> 1/2, "eB2" -> 1/2, "vB" -> 1/50, "mu" -> 1/2, "iota" -> 1/2, "jota" -> 1/2, "E0F" -> 1/2, "LA" -> 1/2, "gamQ" -> 1/2,
     "eQd" -> 1/2, "Agam" -> 1/2, "X1" -> 1/2, "X2" -> 1/2|>|>;
chartAll[yhD_, yuD_, tier_] := Module[{arm, mb, ThStar, ph, val, thr = tierThr[tier], fails},
   arm = armPart[yhD, yuD];
   If[! TrueQ[arm["ok"]], Return[<|"pass" -> False, "why" -> arm["why"], "fails" -> {arm["why"]}, "arm" -> arm|>]];
   ThStar = rndUpDec[st[arm["Theta"]], 8];
   mb = moebius[arm];
   If[! TrueQ[mb["ok"]] || ! TrueQ[mb["selfMap"]], Return[<|"pass" -> False, "why" -> "moebius: " <> ToString[Lookup[mb, "why", "?"]] <>
       If[KeyExistsQ[mb, "eQd"] && NumericQ[mb["eQd"]], " (|gam| " <> sci[mb["gb"]] <> ", eQ " <> sci[mb["eQ"]] <> ", eQd " <> sci[mb["eQd"]] <> ")", ""],
      "fails" -> {"moebius"}, "arm" -> arm, "mb" -> mb|>]];
   ph = phiPart[arm, mb, ThStar];
   If[! TrueQ[ph["ok"]], Return[<|"pass" -> False, "why" -> "phi: X1 " <> If[NumericQ[ph["X1"]], sci[ph["X1"]], ToString[ph["X1"]]] <> ", X2 " <> If[NumericQ[ph["X2"]], sci[ph["X2"]], ToString[ph["X2"]]],
      "fails" -> {"phi"}, "arm" -> arm, "mb" -> mb, "ph" -> ph|>]];
   rgE = epD; rgH = yhD; rgU = yuD;
   val = Join[arm["vals"], <|"E0F" -> st[mb["E0F"]], "LA" -> st[mb["LA"]], "gamQ" -> st[mb["gb"]] + st[mb["eQ"]], "eQd" -> st[mb["eQd"]], "Agam" -> st[mb["Ab"]] st[mb["gb"]],
      "c2" -> st[mb["c2b"]], "c1" -> st[mb["c1b"]], "S-1" -> st[mb["sS"]], "X1" -> st[ph["X1"]], "X2" -> st[ph["X2"]], "PhiBar" -> st[ph["PhiBar"]], "ThetaUps" -> st[arm["ThetaUps"]]|>];
   fails = Select[Keys[thr], ! (val[#] <= thr[#]) &];
   <|"pass" -> (fails === {}), "fails" -> fails, "vals" -> val, "arm" -> arm, "mb" -> mb, "ph" -> ph, "ThStar" -> ThStar, "yhD" -> yhD, "yuD" -> yuD, "tier" -> tier|>];
showVals[c_] := StringRiffle[KeyValueMap[#1 <> " " <> If[NumericQ[#2], sci[#2], ToString[#2]] &, c["vals"]], ", "];
yuOfO[o_] := expBounds[-(2 - o) tD][[2]];     (* for o <= 2, t >= tD: yu = e^{-(2 - o) t} <= e^{-(2 - o) tD} <= yuOfO[o] *)
yhOfO[o_] := expBounds[-(2 + o) tD][[2]];     (* for o >= -2, t >= tD: yh <= yhOfO[o] *)
(* value of a monotone tri-poly at a corner, and its lower-end/upper-end parts (for the validity tables) *)
endVals[g_Association, yhD_, yuD_, yhAtHi_, yuAtLo_] := <|"max" -> tpAtUp[g, epD, yhD, yuD], "lowerEnd" -> tpAtUp[g, epD, yhD, yuAtLo], "upperEnd" -> tpAtUp[g, epD, yhAtHi, yuD]|>;

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
If[mode === "pilot",
  section["PILOT: scan of regions (Tier S and X) at the forced lower end yh <= 1"];
  Module[{t1},
   Do[t1 = AbsoluteTime[];
    Module[{cS = chartAll[1, yuOfO[o], "S"], cX = chartAll[1, yuOfO[o], "X"]},
     Print["  oHi = ", o, " (yuD = ", sci[yuOfO[o]], "): Tier S pass = ", cS["pass"], " fails ", cS["fails"], "; Tier X pass = ", cX["pass"], " fails ", cX["fails"], "  [", ToString[NumberForm[AbsoluteTime[] - t1, {6, 1}]], " s]"];
     If[KeyExistsQ[cX, "vals"], Print["      X vals: ", showVals[cX]], If[KeyExistsQ[cX["arm"], "vals"], Print["      X arm vals: ", N[cX["arm"]["vals"], 5]]]];
     If[KeyExistsQ[cX, "mb"] && TrueQ[cX["mb"]["ok"]], Print["      RA0 = ", N[cX["mb"]["RA0"], 6], ", RAu = ", N[cX["mb"]["RAu"], 6]]]],
    {o, {0, 1, 3/2, 25/16, 13/8, 7/4, 15/8}}]];
  section["PILOT: lower threshold forms yh <= K', yu <= e^{-4}"];
  Do[Module[{cX = chartAll[K, yuOfO[3/2], "X"]}, Print["  K' = ", K, ": Tier X pass = ", cX["pass"], " fails ", cX["fails"], If[KeyExistsQ[cX, "vals"], "  Theta " <> sci[cX["vals"]["Theta"]] <> ", iota " <> sci[cX["vals"]["iota"]], ""]]], {K, {3/2, 2, 3, 4, 5, 6}}];
  section["PILOT DIAGNOSTIC: the components of eQd at yu <= e^{-2} (o = 7/4)"];
  Module[{arm = armPart[1, yuOfO[7/4]], mb, a, b, c},
   mb = moebiusAt[arm, 1/50, 1/20];
   rgE = epD; rgH = 1; rgU = yuOfO[7/4];
   a = tpScale[mb["Ab"], 4]; b = tpScale[tpMul[mb["p2b"], mb["gb"]], 2]; c = tpScale[tpMul[mb["p1b"], tpPow[mb["gb"], 2]], 2];
   Print["  4 Ab = ", sci[st[a]], ", 2 p2 gam = ", sci[st[b]], ", 2 p1 gam^2 = ", sci[st[c]], ", eQd = ", sci[st[mb["eQd"]]]];
   Print["  Ab = ", tpShow[mb["Ab"], 20]];
   Print["  gb = ", tpShow[mb["gb"], 20]];
   Print["  p1b = ", tpShow[mb["p1b"], 20]];
   Print["  2 p1 gam^2 = ", tpShow[c, 30]];
   Print["  pab = ", tpShow[arm["pab"], 20], ";  Ybar = ", tpShow[arm["Ybar"], 10], ";  etabar = ", tpShow[arm["etabar"], 10]]];
  summaryExit[]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B4  the ranges: fixed offset ranges [-2, oHi] (Tier S, Tier X), threshold forms, profiles"];
gridO[j_] := 2 - j/64;
bisect[tier_] := Module[{lo = 0, hi = 128, mid, passQ},
   passQ[j_] := passQ[j] = chartAll[1, yuOfO[gridO[j]], tier]["pass"];
   If[! passQ[hi], Return[$Failed]];
   While[hi - lo > 1, mid = Floor[(lo + hi)/2]; If[passQ[mid], hi = mid, lo = mid]];
   hi];
jS = bisect["S"]; jX = bisect["X"];
oS = gridO[jS]; oX = gridO[jX];
Print["  bisection on the grid 2 - j/64: Tier S upper end oHi = ", oS, " (level ", 206 + oS, "), Tier X oHi = ", oX, " (level ", 206 + oX, ")", tmL[]];
cS = chartAll[1, yuOfO[oS], "S"]; cX = chartAll[1, yuOfO[oX], "X"];
cSnext = chartAll[1, yuOfO[oS + 1/64], "S"]; cXnext = chartAll[1, yuOfO[oX + 1/64], "X"];
printTable[c_, nm_] := Module[{thr = tierThr[c["tier"]]},
   Print["  ", nm, ": region yh <= ", sci[c["yhD"]], ", yu <= ", sci[c["yuD"]], "  (RA0 = ", N[c["mb"]["RA0"], 6], ", RAu = ", N[c["mb"]["RAu"], 6], ")"];
   KeyValueMap[Print["      ", StringPadRight[#1, 9], " max ", StringPadRight[sci[#2], 12], " threshold ", If[KeyExistsQ[thr, #1], ToString[thr[#1], InputForm], "(information)"]] &, c["vals"]]];
printTable[cS, "TIER S [-2, " <> ToString[oS, InputForm] <> "]"];
printTable[cX, "TIER X [-2, " <> ToString[oX, InputForm] <> "]"];
chk["B4: Tier S on [-2, " <> ToString[oS, InputForm] <> "] (levels [204, " <> ToString[206 + oS, InputForm] <> "]): every validity quantity at most its threshold at the region corner (epD, yh = 1, yu = e^{-(2 - oS) tD}), hence for all t >= tD on the range; the A-disc self-map holds; Theta <= 1/3",
  cS["pass"] && TrueQ[cS["mb"]["selfMap"]]];
chk["B4: Tier X on [-2, " <> ToString[oX, InputForm] <> "] (levels [204, " <> ToString[206 + oX, InputForm] <> "]): every validity quantity <= 1/2 (|vB - 1| <= 1/50), the A-disc self-map holds; the t-independent bound Theta <= " <> sci[cX["vals"]["Theta"]],
  cX["pass"] && TrueQ[cX["mb"]["selfMap"]]];
chk["B4: every majorant of the certified regions is a monotone tri-poly (non-negative coefficients and exponents), so its value at the region corner bounds it on the whole region for all t >= tD",
  AllTrue[{cS, cX}, Function[c, AllTrue[Join[{c["arm"]["Theta"], c["arm"]["Theta2"], c["arm"]["ibar"], c["arm"]["jbar"], c["arm"]["qbar"], c["ph"]["PhiBar"], c["ph"]["X1"], c["ph"]["X2"]},
      {c["mb"]["E0F"], c["mb"]["LA"], c["mb"]["gb"], c["mb"]["eQ"], c["mb"]["eQd"], c["mb"]["c2b"], c["mb"]["c1b"], c["mb"]["sS"], c["mb"]["split"][[1]], c["mb"]["split"][[2]]}], tpMonotone]]]];
Print["  one grid step further (oHi + 1/64): Tier S fails ", cSnext["fails"], " ", Lookup[cSnext, "why", ""], If[KeyExistsQ[cSnext, "vals"], " (Theta " <> sci[cSnext["vals"]["Theta"]] <> ")", ""]];
Print["  one grid step further (oHi + 1/64): Tier X fails ", cXnext["fails"], " ", Lookup[cXnext, "why", ""], If[KeyExistsQ[cXnext, "vals"], " (" <> showVals[cXnext] <> ")", ""]];
(* threshold forms, upper: {o >= -2, yu <= K}, Tier X conditions *)
KUlist = {1/100, 1/64, 1/50, 1/40, 1/32, 1/25, 1/20, 1/16, 1/10, 1/8, 3/20, 1/6, 1/5, 9/40, 1/4, 3/10};
thrU = Table[Module[{c = chartAll[1, K, "X"]}, <|"K" -> K, "pass" -> c["pass"], "fails" -> c["fails"], "why" -> Lookup[c, "why", ""], "Theta" -> If[KeyExistsQ[c, "vals"], c["vals"]["Theta"], Missing[]],
     "PhiBar" -> If[KeyExistsQ[c, "vals"], c["vals"]["PhiBar"], Missing[]], "jota" -> If[KeyExistsQ[c, "vals"], c["vals"]["jota"], Missing[]], "vals" -> Lookup[c, "vals", Missing[]]|>], {K, KUlist}];
Do[Print["  upper threshold {yu = delta^2 |lambda| <= ", StringPadRight[ToString[r["K"], InputForm], 6], "}: Tier X ", If[r["pass"], "PASS", "fails " <> ToString[r["fails"]] <> " " <> ToString[r["why"]]],
   If[NumericQ[r["Theta"]], ", Theta <= " <> sci[r["Theta"]] <> ", PhiBar <= " <> sci[r["PhiBar"]] <> ", |jota'| <= " <> sci[r["jota"]], ""]], {r, thrU}];
KUmax = Max[Select[thrU, #["pass"] &][[All, "K"]]];
chk["B4: the upper threshold form {o >= -2, delta^2 |lambda| <= K} is certified (Tier X) for K = " <> ToString[KUmax, InputForm] <> " (levels up to 208 + log(K)/t)", MemberQ[Select[thrU, #["pass"] &][[All, "K"]], KUmax]];
(* threshold forms, lower: {yh <= K', yu <= yuOfO[oS]} *)
KLlist = {1, 5/4, 3/2, 2, 5/2, 3, 4, 5, 6};
thrL = Table[Module[{c = chartAll[K, yuOfO[oS], "X"]}, <|"K" -> K, "pass" -> c["pass"], "fails" -> c["fails"], "why" -> Lookup[c, "why", ""], "Theta" -> If[KeyExistsQ[c, "vals"], c["vals"]["Theta"], Missing[]],
     "PhiBar" -> If[KeyExistsQ[c, "vals"], c["vals"]["PhiBar"], Missing[]], "iota" -> If[KeyExistsQ[c, "vals"], c["vals"]["iota"], Missing[]], "vals" -> Lookup[c, "vals", Missing[]]|>], {K, KLlist}];
Do[Print["  lower threshold {yh = delta^2/|lambda| <= ", StringPadRight[ToString[r["K"], InputForm], 4], ", o <= oS}: Tier X ", If[r["pass"], "PASS", "fails " <> ToString[r["fails"]] <> " " <> ToString[r["why"]]],
   If[NumericQ[r["Theta"]], ", Theta <= " <> sci[r["Theta"]] <> ", PhiBar <= " <> sci[r["PhiBar"]] <> ", |iota'| <= " <> sci[r["iota"]], ""]], {r, thrL}];
KLmax = Max[Select[thrL, #["pass"] &][[All, "K"]]];
chk["B4: the lower threshold form {delta^2/|lambda| <= K', o <= oS} is certified (Tier X) for K' = " <> ToString[KLmax, InputForm] <> " (levels down to 204 - log(K')/t)", MemberQ[Select[thrL, #["pass"] &][[All, "K"]], KLmax]];
(* profiles of Theta, PhiBar on sub-ranges [oLo, oHi] of the Tier X range (the Tier X majorants, valid on the whole Tier X region, at the sub-range corner) *)
profLo = {-2, -31/16, -15/8, -7/4, -3/2, -1, 0}; profHi = Union[{0, 1, 5/4, 3/2, oS, 13/8, 7/4, oX}];
profile = Table[{lo, hi, tpAtUp[cX["arm"]["Theta"], epD, yhOfO[lo], yuOfO[hi]], tpAtUp[cX["ph"]["PhiBar"], epD, yhOfO[lo], yuOfO[hi]]}, {lo, profLo}, {hi, Select[profHi, # <= oX &]}];
Print["  Theta (PhiBar) on sub-ranges [oLo, oHi], all t >= tD (rows oLo = ", profLo, ", columns oHi = ", Select[profHi, # <= oX &], "):"];
Do[Print["     ", StringPadRight[ToString[row[[1, 1]], InputForm], 7], StringRiffle[(sci[#[[3]]] <> " (" <> sci[#[[4]]] <> ")") & /@ row, "  "]], {row, profile}];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B5  why not lower: certified failure below o = -2 (level 204)"];
(* lower bound of |iota'|: |X2^2/(12 vB Bt)| >= yh kI, kI = kap^2/(12 (1 + vbarS) (1 + qS) (1 + eB1S)^3 CB2^4), |X2| >= ep^2 kap, kap = (1 - eB3S)(1 - eB1S)/(1 + eB2S)^2 - (|al2 k5| CVf/ep^2)S (S = value at the corner);
   |iota'| >= yh kI - [ibRest + ibFC] *)
gLow[z_] := z - z^2/(2 (1 - z));        (* |log(1 + w)| >= gLow(|w|) for |w| < 1; gLow increasing on [0, 1/4] *)
lowerIota[arm_, yhPt_] := Module[{kap, kI},
   rgE = epD; rgH = arm["yhD"]; rgU = arm["yuD"];
   kap = (1 - st[eB3]) (1 - st[eB1])/(1 + st[eB2])^2 - st[tpScale[tpShiftE[tpMul[abar, k5bar], -2], CVf]];
   kI = kap^2/(12 (1 + st[vbar]) (1 + st[arm["qbar"]]) (1 + st[eB1])^3 CB2^4);
   <|"kap" -> kap, "kI" -> kI, "lo" -> yhPt kI - st[tpAdd[arm["ibRest"], arm["ibFC"]]], "hi" -> st[arm["ibar"]]|>];
Module[{arm = armPart[1, epD^8], li, restR, thLo, ThNoI},
  li = lowerIota[arm, 1];
  (* theta - 3 log(1 + iota') = (4/3) Q6 + (the six brackets other than iota):  |.| <= (4/3) ep^2 + Theta2 - (iota bracket) *)
  restR = st[tpAdd[tpMono[4/3, 2, 0, 0], Fold[tpAdd, <||>, Values[KeyDrop[arm["brackets"], {"iota"}]]]]];
  thLo = 3 gLow[li["lo"]] - restR;
  Print["  o = -2 (yh = 1, yu <= epD^8), every t >= tD, every arg lambda: |iota'| in [", sci[li["lo"]], ", ", sci[li["hi"]], "] (kI = ", sci[li["kI"]], "),  |theta| >= 3 gLow(|iota'|) - rest >= ", sci[thLo],
   "  (majorant Theta = ", sci[st[arm["Theta"]]], ", ratio ", N[thLo/st[arm["Theta"]], 4], ")"];
  chk["B5: at o = -2 (level 204), for every t >= tD and every arg lambda: |theta| >= thetaLo = " <> sci[thLo] <> " > 1/5 (|iota'| >= yh kI - rest, gLow increasing on [0, 1/4]): theta is O(1) at L = 204 independently of t (zero rate)",
   thLo > 1/5 && li["lo"] <= li["hi"] && li["hi"] <= 1/4 && li["lo"] > 0];
  thetaLoLower = thLo; thetaAtMinus2 = st[arm["Theta"]];
  ThNoI = st[tpAdd[tpMono[25/12, 2, 0, 0], Fold[tpAdd, <||>, Values[KeyDrop[arm["brackets"], {"iota"}]]]]];
  ctrl["B5 (majorant term dropped): Theta without the iota' bracket 3 (dI + LQ(iota')) is " <> sci[ThNoI] <> " < thetaLo at o = -2: it is not a majorant", ThNoI < thLo]];
Module[{eta = 1/16, tt = 64, yhv, arm, li, rest, Z, rhs},
  yhv = expBounds[eta tt][[2]];                                      (* yh = e^{t/16} = e^4 at o = -2 - 1/16, t = 64 *)
  arm = armPart[yhv, epD^8];
  li = lowerIota[arm, expBounds[eta tt][[1]]];
  rest = st[tpAdd[tpMono[4/3, 2, 0, 0], Fold[tpAdd, <||>, Values[KeyDrop[arm["brackets"], {"iota"}]]]]];
  Z = li["lo"] - 1; rhs = expBounds[1/3 + rest][[2]];
  Print["  o = -2 - 1/16, t = 64 (yh = e^4): |iota'| >= ", sci[li["lo"]], ", rest <= ", sci[rest], ";  certified: (|iota'| - 1)^3 = ", sci[Z^3], " > e^(1/3 + rest) <= ", sci[rhs]];
  chk["B5: at o = -2 - 1/16 and t = 64 (and for every t >= 64 at that offset, as yh = e^{t/16} grows): |theta| >= |Re theta| >= 3 log(|iota'| - 1) - rest > 1/3 for every branch: no t-uniform bound below 204",
   Z > 0 && Z^3 > rhs];
  chk["B5: the base and the deflation layer cover these points (o = -2 - 1/16 >= -3, yu tiny)", -2 - eta >= oB];
  ctrl["B5 (range end moved past): on [-2 - 1/16, oS] the Tier S check |iota'| <= 1/8 FAILS at t = 64 (|iota'| >= " <> sci[li["lo"]] <> ")", ! (li["lo"] <= 1/8)];
  ctrl["B5 (range end moved past): the t-independent bound Theta <= 1/3 cannot hold on [-2 - 1/16, oS]: the certified |theta| > 1/3 at t = 64", Z^3 > rhs]];
Print["  For every fixed o in [-3, -2): |Re theta| >= 3 log(kI e^{(-2 - o) t} - rest - 1) - C -> oo as t -> oo (HAND, from the same bounds); at o = -2 exactly |iota'| -> 1/12 for every t."];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B6  why not higher: the J = 0 point below level 208 (certified for every t >= tD)"];
K1 = 59/100; K2 = 61/100;
Module[{armI = armPart[epD^8/K1, K1], armO = armPart[epD^8/K2, K2], jI, outer, eY, a2O, J1O},
  jI = armI["vals"]["jota"];
  rgE = epD; rgH = epD^8/K2; rgU = K2;
  eY = st[armO["eYbar"]]; a2O = st[armO["a2bar"]]; J1O = st[armO["J1bar"]];
  outer = 1 + (5/3) K2 eY + (8/3) a2O + J1O;
  Print["  inner circle delta^2 |lambda| = ", K1, ": |jota'| <= ", sci[jI], ";  outer circle ", K2, ": |1 - (5/3)(Y - Y0) - (8/3) a2 - J1| <= ", sci[outer], " < (5/3) K2 = ", sci[(5/3) K2],
   "  (|Y/Y0 - 1| <= ", sci[eY], ")"];
  chk["B6: on the inner circle |lambda| = K1/delta^2 (K1 = 59/100), |jota'| < 1, so 1 - jota' has winding number 0 about 0 (it stays in the disc |w - 1| < 1)", jI < 1];
  chk["B6: on the outer circle |lambda| = K2/delta^2 (K2 = 61/100), 1 - jota' = -(5/3) Y0 + [1 - (5/3)(Y - Y0) - (8/3) a2 - J1] with |bracket| < (5/3)|Y0| = (5/3) K2 (Y0 = -Q7^2 lambda, e67-a A4): winding number 1",
   outer < (5/3) K2];
  chk["B6: hence (argument principle; 1 - jota' is holomorphic in lambda on a neighbourhood of the closed annulus, which lies in the base region and in DR) for every t >= tD, 1 - jota' has EXACTLY ONE zero lambda_J(t) with 59/100 < delta^2 |lambda_J| < 61/100; there J(Pn) = -27 A4 (1 - jota') = 0 and I(Pn) = 12 A4 (1 + iota') != 0 (|iota'| < 1), so lamEx = -(27/64) I^3/J^2 = oo: no Moebius chart onto u^4 - u^3 - lam (I = -12 lam, J = 27 lam) exists there, and |theta| -> oo at lambda_J",
   jI < 1 && outer < (5/3) K2 && armO["vals"]["iota"] < 1];
  upperK1 = K1; upperK2 = K2];
Print["  Consequence: the chart's singular level is L_J(t) = 208 + log(delta^2 |lambda_J|)/t in (208 + log(0.59)/t, 208 + log(0.61)/t); at t = tD: (", N[208 + Log[59/100]/tD, 7], ", ", N[208 + Log[61/100]/tD, 7], ").  A fixed range needs oHi < 2 + log(0.61)/tD = ", N[2 + Log[61/100]/tD, 6], "; a threshold form needs K < 0.61."];
Module[{arm = armPart[epD^8, 1], eY, a2, J1, jlo, rest, ok},
  rgE = epD; rgH = epD^8; rgU = 1;
  eY = st[arm["eYbar"]]; a2 = st[arm["a2bar"]]; J1 = st[arm["J1bar"]];
  jlo = (5/3) (1 - eY) - (8/3) a2 - J1;
  rest = st[Fold[tpAdd, <||>, {tpUps[arm["qbar"]], tpScale[tpUps[eB1], 3], tpScale[tpUps[eB2], 4], tpUps[vbar], tpScale[tpUps[mubar], 4], tpScale[tpUps[arm["ibar"]], 3]}]];
  ok = (5/3) > (5/3) eY + (8/3) a2 + J1 && expBounds[1/3 + rest][[2]] < (1 + jlo)^2;
  Print["  o = 2 (yu = 1): |jota' - (5/3) Y0| < (5/3)|Y0| on the circle, so jota' winds once about 0 and takes a negative real value somewhere; there |1 - jota'| = 1 + |jota'| >= ", sci[1 + jlo],
   " and |Re theta| >= 2 log(1 + jlo) - rest, rest <= ", sci[rest]];
  chk["B6: at o = 2 (level 208), for every t >= tD, sup over the circle |lambda| = delta^-2 of |theta| > 1/3 ((1 + jlo)^2 > e^{1/3 + rest}): zero rate at 208", ok]];
Print["  For every fixed o in (2, 4): |jota'| >= (5/3) e^{(o - 2) t}(1 - eY) - .. -> oo, so sup |theta| -> oo as t -> oo (HAND, from the same bounds; the deflation layer holds while delta^4 |lambda| = e^{(o - 4) t} is small)."];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B7  multiple roots on the range; Cauchy bounds"];
(* on the Tier X region {o >= -2, yu <= yuX}: J != 0 (|jota'| < 1), A4 != 0, so a multiple root of Pn <=> lamEx = -27/256 <=> lambda e^theta = -27/256;
   the big root is simple and separated (B2), so a multiple root of P is one of Pn. *)
Module[{yA = 1/13, yB, ThA, ThB, ThC, ThStarX = cX["vals"]["Theta"], dA, dB, dC, okA, okB, okC, okD, cCrit},
  yB = Ceiling[(27/256) expBounds[ThStarX][[2]] 2];
  ThA = tpAtUp[cX["arm"]["Theta"], epD, 1, epD^4 yA];
  ThB = tpAtUp[cX["arm"]["Theta"], epD, epD^4/yA, epD^4 yB];
  ThC = tpAtUp[cX["arm"]["Theta"], epD, epD^4/(27/256 - 1/25), epD^4 (27/256 + 1/25)];
  okA = yA expBounds[ThA][[2]] < 27/256;
  okB = yB (expBounds[ThB][[2]] - 1) < 1/25;
  okC = yB expBounds[-ThStarX][[1]] > 27/256 + 1/25;
  okD = (27/256 + 1/25) (expBounds[ThC][[2]] - 1) < 1/25 && 27/256 - 1/25 > epD^4;      (* the zones may overlap; the Rouche disc lies in the chart region |lambda| >= ep^4 *)
  Print["  zones: |lambda| <= ", yA, ": |lambda e^theta| <= ", sci[yA expBounds[ThA][[2]]], " < 27/256;  ", yA, " <= |lambda| <= ", yB, ": e^Theta - 1 <= ", sci[expBounds[ThB][[2]] - 1],
   ";  |lambda| >= ", yB, ": |lambda e^theta| >= ", sci[yB expBounds[-ThStarX][[1]]], ";  on |lambda + 27/256| = 1/25: |lambda| (e^Theta - 1) <= ", sci[(27/256 + 1/25) (expBounds[ThC][[2]] - 1)]];
  chk["B7: for every t >= tD the arm has a multiple root at EXACTLY ONE lambda of the Tier X region (lamEx = -27/256 has one solution: none for |lambda| <= 1/13, none for |lambda| >= yB, none in between outside |lambda + 27/256| < 1/25, exactly one inside by Rouche): the E6&E7 critical value lambda*(t)",
   okA && okB && okC && okD && cX["vals"]["jota"] < 1];
  (* at lambda*: the model roots are 3/4 (double) and (-1 +- i sqrt 2)/4 (modulus sqrt3/4 <= 4331/10000); y = M(u) = S (u + c1)/(1 + c2 u) *)
  Module[{c1v = tpAtUp[cX["mb"]["c1b"], epD, epD^4/(27/256 - 1/25), epD^4 (27/256 + 1/25)], c2v = tpAtUp[cX["mb"]["c2b"], epD, epD^4/(27/256 - 1/25), epD^4 (27/256 + 1/25)], pairLo, othHi},
   pairLo = (3/4) (1 - (4/3) c1v)/(1 + (3/4) c2v); othHi = (4331/10000) (1 + c1v (10000/4331))/(1 - c2v (4331/10000));
   Print["  at lambda*: |c1| <= ", sci[c1v], ", |c2| <= ", sci[c2v], ";  |double root|/|S| >= ", sci[pairLo], " > |other roots|/|S| <= ", sci[othHi]];
   chk["B7: at lambda* the double root of Pn is the image of the model double root 3/4 and has the LARGER modulus of the two moduli of the four small roots: it is the top pair f2 = f3 (below the big root f1): the E6&E7 collision, as in C1",
    pairLo > othHi && (4331/10000)^2 >= 3/16]]];
chk["B7 (Cauchy): for t >= tD a disc of radius 1/2 in log lambda changes the offset by at most 1/(2t) <= 1/(2 tD) and multiplies yh, yu by at most e^{1/2}; so about every point of [-2 + 1/(2 tD), oHi - 1/(2 tD)] (resp. of {yh <= yhD e^{-1/2}, yu <= yuD e^{-1/2}}) it stays in the certified region, where theta, A, c1, c2, S, vB, mu are holomorphic and bounded: |d^k theta/d(log lambda)^k| <= k! 2^k Theta*",
  1/(2 tD) <= 1/16 && expBounds[-1/2][[2]] < 1];
Print["  Phi_ij is holomorphic in lambda on every disc avoiding lambda* (the model roots branch only there); there only |Phi| is used (as E6, E7)."];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B8  consistency with LR8C1/c1-a3 and C1's critical value"];
enc = Global`pkgGet[inputFiles["encE6E7"][[1]]];
Module[{radE = enc["polydisc"]["baseRadii"]},
  Print["  c1-a3 base radii (t >= 5): ", N[radE, 6]];
  chk["B8: the base radii of c1-a3 are <= ours for every ep <= epD (n_c >= n_ours and K_c epD^(n_c - n_ours) <= K_ours): the fibre point of c1-a3's wall map is our fixed point (uniqueness, B1); by B7 its critical value is our lambda*(t)",
   AllTrue[Table[radE[[j, 2]] >= radB[[j, 2]] && radE[[j, 1]] epD^(radE[[j, 2]] - radB[[j, 2]]) <= radB[[j, 1]], {j, 7}], TrueQ]]];
(* |theta_crit| = |Log(1 + c) + Log rho| >= |c| - |c|^2/(2(1 - |c|)) - E_3(tD); |c|^2 = ep^4 (16/9 + 9/16 + 2 cos(pi/60)) *)
Module[{cosLo = 1 - (22/7/60)^2/2, cAbsLo, cAbsHi, E3, thCritLo, ycLo, ycHi, ThNoOwn, ThFull},
  cAbsLo = epLo^2 loPow[16/9 + 9/16 + 2 cosLo, 1/2]; cAbsHi = (25/12) epD^2;
  E3 = enc["Epoly"] /. Global`s -> epD;
  thCritLo = cAbsLo - cAbsHi^2/(2 (1 - cAbsHi)) - E3;
  ycLo = (27/256) (1 - cAbsHi) expBounds[-E3][[1]]; ycHi = (27/256) (1 + cAbsHi) expBounds[E3][[2]];
  ThNoOwn = tpAtUp[tpAdd[tpPartH[cX["arm"]["Theta"]], tpPartU[cX["arm"]["Theta"]]], epD, epD^4/ycLo, epD^4 ycHi];
  ThFull = tpAtUp[cX["arm"]["Theta"], epD, epD^4/ycLo, epD^4 ycHi];
  Print["  C1 at t = tD: |c| >= ", sci[cAbsLo], ", E_3(tD) <= ", sci[E3], ", so |theta_crit| >= ", sci[thCritLo], ";  our Theta there: ", sci[ThFull], " (its yh/yu part ", sci[ThNoOwn], ")"];
  chk["B8: consistency: our Theta at the critical value is >= C1's lower bound of |theta_crit| (theta_crit = -Log(1 + c) - Log rho_3, both in the strip |Im| < pi)", ThFull >= thCritLo && thCritLo > 0];
  ctrl["B8 (own-rate terms dropped): Theta without its pure-ep terms (its yh- and yu-parts only) is below C1's lower bound of |theta_crit| at t = tD: it is not a majorant", ThNoOwn < thCritLo]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B9  controls"];
Module[{Th2y1 = tpAtUp[cS["arm"]["Theta2"], epD, epD^4, epD^4]},
  ctrl["B9 (wrong first correction): with c = -(4/3) Q6 (E7's value) one would need (3/4)|Q7| <= 2 Theta2 at y = 1; but (3/4) epLo^2 = " <> sci[(3/4) epLo^2] <> " > 2 Theta2(epD, y = 1) = " <> sci[2 Th2y1],
   (3/4) epLo^2 > 2 Th2y1];
  ctrl["B9 (wrong first correction): likewise c = -(4/3) Q6 - Q7 is excluded ((1/4)|Q7| > 2 Theta2 at y = 1)", (1/4) epLo^2 > 2 Th2y1]];
(* upper end, Tier S: |theta| >= 2 gLow(|jota'|) - |theta + 2 log(1 - jota')|, theta + 2 log(1 - jota') = -4 Q6 + (3/4) Q7 + (the six other brackets) *)
Module[{yuLo = expBounds[-(2 - oS) tD][[1]], arm = cS["arm"], eY, jlo, restJ, thLoU, ThNoJ},
  rgE = epD; rgH = yhOfO[oS]; rgU = cS["yuD"];
  eY = st[arm["eYbar"]];
  jlo = (5/3) yuLo (1 - eY) - (8/3) st[arm["a2bar"]] - st[arm["J1bar"]];
  restJ = st[tpAdd[tpMono[4 + 3/4, 2, 0, 0], Fold[tpAdd, <||>, Values[KeyDrop[arm["brackets"], {"jota"}]]]]];
  thLoU = 2 gLow[jlo] - restJ;
  ThNoJ = st[tpAdd[tpMono[25/12, 2, 0, 0], Fold[tpAdd, <||>, Values[KeyDrop[arm["brackets"], {"jota"}]]]]];
  Print["  at the Tier S upper end o = oS, t = tD (yu >= ", sci[yuLo], "): |jota'| >= ", sci[jlo], ", |theta| >= ", sci[thLoU], ";  Theta without the jota' bracket there: ", sci[ThNoJ]];
  chk["B9 (set-up): at o = oS, t = tD, |theta| >= 2 gLow(|jota'|) - rest = " <> sci[thLoU] <> " > 0 for every arg lambda (|jota'| <= 1/8)", thLoU > 0 && jlo > 0 && cS["vals"]["jota"] <= 1/8];
  ctrl["B9 (majorant term dropped): Theta without the jota' bracket 2 (dJ + LQ(jota')) is below the certified lower bound of |theta| at the upper end: not a majorant", ThNoJ < thLoU]];
ctrl["B9 (range end moved past, upper, Tier S): one grid step higher (oS + 1/64) the Tier S conditions fail: " <> ToString[cSnext["fails"]], ! cSnext["pass"]];
ctrl["B9 (range end moved past, upper, Tier X): one grid step higher (oX + 1/64) the Tier X conditions fail: " <> ToString[cXnext["fails"]], ! cXnext["pass"]];
ctrl["B9 (range end moved past, upper, threshold): the region {yu <= K2 = 61/100} contains the certified singular point lambda_J (B6), and its validity check |jota'| < 1 fails", ! TrueQ[armPart[epD^8, K2]["ok"]]];
Module[{mb = moebiusAt[cS["arm"], cS["mb"]["RA0"]/4, cS["mb"]["RAu"]/4]},
  ctrl["B9: the A-disc radii divided by 4: the A self-map inequality FAILS", ! (TrueQ[mb["ok"]] && mb["split"] =!= $Failed && st[mb["split"][[1]]] <= cS["mb"]["RA0"]/4 && st[mb["split"][[2]]] <= cS["mb"]["RAu"]/4)]];
Module[{arm = cX["arm"], r0 = 1/10^6, ru = 1/10^6, m, mbd},
  (* radii proposed with the term |Y|/8 (the shift of the centre) dropped from the bound of |A - A2/3|, same slack and iteration; then the full bound *)
  Do[m = moebiusAtW[arm, r0, ru, False]; If[! TrueQ[m["ok"]] || m["split"] === $Failed, Break[]];
   {r0, ru} = {rndUpDec[(9/8) st[m["split"][[1]]], 6], Max[rndUpDec[(9/8) st[m["split"][[2]]], 6], 1/10^6]}, {8}];
  mbd = moebiusAt[arm, r0, ru];
  ctrl["B9 (majorant term dropped): on the Tier X region the A-radii proposed without the term |Y|/8 in |A - A2/3| (RA0 = " <> sci[r0] <> ", RAu = " <> sci[ru] <> ") are too small: the full A-map bound exceeds them",
   ! (TrueQ[mbd["ok"]] && mbd["split"] =!= $Failed && st[mbd["split"][[1]]] <= r0 && st[mbd["split"][[2]]] <= ru)]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B10  the data file"];
If[mode === "final",
  Module[{outFile = e67Root <> "/data/" <> If[tD == 8, "local-E6E7.m", "local-E6E7-t" <> ToString[tD] <> ".m"], valTab, aux, recX, recS, thrRec},
   (* the certified values at the two range ends at t = tD (and, by monotonicity, for all t >= tD there): lower end o = -2: (epD, yh = 1, yu = epD^8);
      upper end o = oHi: (epD, yh = yhOfO[oHi], yu = yuD); "max" = the value at the region corner (epD, 1, yuD), the supremum over the range *)
   valTab[c_] := Module[{yhHi = yhOfO[If[c === cS, oS, oX]], yuLo = epD^8, yuD = c["yuD"], tp, atE},
     tp = <|"q" -> c["arm"]["qbar"], "eB1" -> eB1, "eB2" -> eB2, "vB" -> vbar, "mu" -> mubar, "iota" -> c["arm"]["ibar"], "jota" -> c["arm"]["jbar"], "Theta" -> c["arm"]["Theta"],
       "E0F" -> c["mb"]["E0F"], "LA" -> c["mb"]["LA"], "gamQ" -> tpAdd[c["mb"]["gb"], c["mb"]["eQ"]], "eQd" -> c["mb"]["eQd"], "c2" -> c["mb"]["c2b"], "c1" -> c["mb"]["c1b"],
       "S-1" -> c["mb"]["sS"], "X1" -> c["ph"]["X1"], "X2" -> c["ph"]["X2"], "PhiBar" -> c["ph"]["PhiBar"], "ThetaUps" -> c["arm"]["ThetaUps"]|>;
     atE[nm_, h_, u_] := Which[KeyExistsQ[tp, nm], tpAtUp[tp[nm], epD, h, u], nm === "Agam", tpAtUp[c["mb"]["Ab"], epD, h, u] tpAtUp[c["mb"]["gb"], epD, h, u], True, Missing[]];
     Association[KeyValueMap[#1 -> <|"max" -> #2, "lowerEnd" -> atE[#1, 1, yuLo], "upperEnd" -> atE[#1, yhHi, yuD], "threshold" -> Lookup[tierThr[c["tier"]], #1, "information"]|> &, c["vals"]]]];
   aux = <|"vBminus1" -> tpToYD[vbar], "muMinus1" -> tpToYD[mubar], "logVB" -> "|log vB| <= Ups(vbar), |log mu| <= Ups(mubar) (the rest a7 dlog(f1/(f2 f3 f4 f5)^(1/4)) of workflow 5: f1 = b1 vB, f2 f3 f4 f5 = b1^4 bf/vB)",
     "Y" -> tpToYD[cX["arm"]["Ybar"]], "iota" -> tpToYD[cX["arm"]["ibar"]], "jota" -> tpToYD[cX["arm"]["jbar"]], "x" -> tpToYD[cX["arm"]["qbar"]]|>;
   thrRec[r_] := <|"K" -> r["K"], "pass" -> r["pass"], "Theta" -> r["Theta"], "PhiBar" -> r["PhiBar"]|>;
   Global`pkgPut[<|"corner" -> "E6&E7", "label" -> "3", "level" -> 206, "model" -> "A3: u^4 - u^3 - lam = 0, lambda* = -27/256 (on the normalised deflated quartic Pn)", "tD" -> tD, "epD" -> epD,
     "range" -> <|"pointwise" -> {-2, oX}, "cauchy" -> {-2 + 1/(2 tD), oX - 1/(2 tD)}, "tier" -> "X: every validity quantity <= 1/2", "base" -> {oB, Infinity}, "deflation" -> "{o >= -3, delta^2 |lambda| <= 2}",
       "meaning" -> "offsets o = L - 206; y = |lambda| = |Lambda/kappa_p| = e^{o t}; the bounds hold for all t >= tD with o in the range (equivalently on {yh <= 1, yu <= yuD}, yh = delta^2/y, yu = delta^2 y)"|>,
     "rangeS" -> <|"pointwise" -> {-2, oS}, "cauchy" -> {-2 + 1/(2 tD), oS - 1/(2 tD)}, "tier" -> "S: E6 lem:E6IL conditions (q, |b-1|, |mu-1|, |iota'|, |jota'| <= 1/8; |vB-1| <= 1/50; X1, X2 <= 1/2; chart conditions <= 1/2) and Theta <= 1/3"|>,
     "regionCorners" -> <|"X" -> {epD, 1, cX["yuD"]}, "S" -> {epD, 1, cS["yuD"]}, "meaning" -> "(epD, yhD, yuD): every majorant is a monotone tri-poly in (ep, yh, yu); its value there bounds it on the region"|>,
     "Theta" -> tpToYD[cX["arm"]["Theta"]], "ThetaS" -> tpToYD[cS["arm"]["Theta"]], "ThetaNote" -> "|theta_E6E7| <= Theta(y, delta) := (25/12) delta + Theta2 on the range (Tier X region; ThetaS on the Tier S region)",
     "ThetaSharp" -> tpToYD[cX["arm"]["Theta2"]], "ThetaSharpNote" -> "|theta - (4/3) Q6 - (3/4) Q7| <= ThetaSharp(y, delta) (first correction -c = (4/3) Q6 + (3/4) Q7, own rate delta)",
     "thetaBound" -> rndUpDec[cX["vals"]["Theta"], 8], "thetaBoundS" -> rndUpDec[cS["vals"]["Theta"], 8],
     "PhiBar" -> tpToYD[cX["ph"]["PhiBar"]], "PhiBarS" -> tpToYD[cS["ph"]["PhiBar"]], "phiBound" -> rndUpDec[cX["vals"]["PhiBar"], 8], "phiBoundS" -> rndUpDec[cS["vals"]["PhiBar"], 8],
     "phiNote" -> "|Phi_ij| <= PhiBar for every pair of model roots; Phi_gamma = (a6 - 3a7/4) Phi_12 + (a5 - a7/2) Phi_23 + (a4 - a7/4) Phi_34 (model indices = f2..f5), |Phi_gamma| <= (sum |coefficients|) PhiBar; Phi_12 vanishes at lambda*",
     "validity" -> valTab[cX], "validityS" -> valTab[cS],
     "thresholdUpper" -> (thrRec /@ thrU), "thresholdUpperNote" -> "region {o >= -2, delta^2 |lambda| <= K} (levels up to 208 + log(K)/t), Tier X conditions",
     "thresholdLower" -> (thrRec /@ thrL), "thresholdLowerNote" -> "region {delta^2/|lambda| <= K', o <= oS} (levels down to 204 - log(K')/t), Tier X conditions",
     "profile" -> profile, "profileNote" -> "{oLo, oHi, Theta, PhiBar} on sub-ranges, all t >= tD (Tier X majorants)",
     "chart" -> <|"A" -> "the Hessian root of Pn in |A - A0| <= RA0 delta^2 + RAu delta^2 y, A0 = A2/3 + 2 (A2/3)^2 - Y/8", "RA0" -> cX["mb"]["RA0"], "RAu" -> cX["mb"]["RAu"], "gamma" -> tpToYD[cX["mb"]["gb"]],
       "c2" -> tpToYD[cX["mb"]["c2b"]], "c1" -> tpToYD[cX["mb"]["c1b"]], "Sminus1" -> tpToYD[cX["mb"]["sS"]],
       "formulas" -> "deflation: P(v) = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4), E1 = al2 mu; Pn(y) = y^4 - y^3 + A2 y^2 - A3 y + A4 (v = E1 y); gam = -p1/(4 p0), S' = -Q'(gam)/Q(gam), c2 = gam S', S = S' + A c2, c1 = A/S, lam = -p0/(S'^4 Q(gam)) = lamEx; f_{k+1} = b1 E1 M(u_k), M(u) = S (u + c1)/(1 + c2 u), k = 1..4"|>,
     "aux" -> aux, "lowerBounds" -> <|"thetaAtLowerEnd" -> thetaLoLower, "note" -> "|theta| >= thetaAtLowerEnd at o = -2 for every t >= tD and every arg lambda; |theta| > 1/3 at o = -2 - 1/16 for t >= 64"|>,
     "upperFailure" -> <|"K1" -> upperK1, "K2" -> upperK2, "note" -> "for every t >= tD, 1 - jota' has exactly one zero lambda_J with K1 < delta^2 |lambda_J| < K2: J(Pn) = 0, lamEx = oo; at o = 2 sup|theta| > 1/3"|>,
     "cauchyRadius" -> 1/2, "cauchyNote" -> "on the range shrunk by 1/(2 tD) at both ends (or {yh <= yhD e^{-1/2}, yu <= yuD e^{-1/2}}): |d^k theta/d(log lambda)^k| <= k! 2^k Theta*; same for A, c1, c2, S, vB, mu with their majorants; Phi_ij on discs avoiding lambda*",
     "base" -> <|"radii" -> radB, "KT" -> KT, "KU" -> KU, "lipschitz" -> baseLip, "region" -> "|lambda| >= delta^3 (o >= -3)"|>,
     "rates" -> "Theta: delta^2/y (rate L - 204), delta (own rate 1, -c = (4/3) Q6 + (3/4) Q7), delta^2 y (rate 208 - L); PhiBar: delta^(1/3) (delta^2/y)^(1/3) (rate (L - 203)/3), delta (delta^2/y) (rate L - 204), delta^(1/2) (delta^2 y)^(1/4) (rate (210 - L)/4)",
     "scripts" -> <|"e67-lib.wl" -> sha[e67Dir <> "/e67-lib.wl"], "e67-a.wls" -> sha[e67Dir <> "/e67-a.wls"], "e67-b.wls" -> sha[e67Dir <> "/e67-b.wls"], "e67-c.wls" -> If[Global`pkgFileExistsQ[e67Dir <> "/e67-c.wls"], sha[e67Dir <> "/e67-c.wls"], "n/a"]|>,
     "inputs" -> (sha[#[[1]]] & /@ inputFiles), "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent d3-a3 of lr8d4 (16 Oct 2026): local bounds of the A3 chart at E6&E7 (deflation of the big root f1 with cancellation-free coefficients, then E7's Hessian-root Moebius chart on the normalised deflated quartic). Theta, ThetaSharp, PhiBar and the chart bounds are functions of (y, delta), non-decreasing in delta at fixed offset and monotone in the offset termwise (tri-polys in ep = delta^(1/2), yh = delta^2/y, yu = delta^2 y with non-negative coefficients and exponents). Exact rational coefficients."|>, outFile];
   chk["B10: the data file was written", Global`pkgFileExistsQ[outFile]];
   Print["  wrote ", outFile, "  (", Global`pkgFileByteCount[outFile], " bytes)"]]];

summaryExit[];
