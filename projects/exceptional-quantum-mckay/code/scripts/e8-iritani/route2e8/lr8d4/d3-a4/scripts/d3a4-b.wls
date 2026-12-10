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
(* d3a4-b.wls [tD] [mode] -- agent d3-a4 (E8 stage 3, WF4 lr8d4, D3 at the A4 corner p7), step B: CERTIFIED local bounds of the
   critical-value-rescaled A4 chart at p7, EXACT RATIONAL ARITHMETIC in every decision (numbers are printed with N[] only).
   Default tD = 8, mode = "full" ("pilot" stops after B4).  s = e^{-t/2} <= sD (certified), delta = s^2, offset o = L - 210, y = |lambda| = e^{o t},
   yh = delta^4/y = e^{-(4 + o) t}.
   THE CHART.  lam := lambda lambdaS/lambda_c(t), lambda_c(t) := u_2(t)/kappa_p the p7 critical value of C1 (LR8C1, label 2); model u^5 - u^4 + lam = 0;
   theta := log(lam/lambda) = log(lambdaS/lambda_c) is CONSTANT along the fibre; the true arm roots v_i = f_i/b1 (roots of P) are labelled by the
   model roots u_i (certified localisation below) and phi_i := Log(v_i/u_i), Phi_ij := phi_i - phi_j, Phi_gamma := sum_i c_i(gamma) phi_i.
   B0  constants and inputs (sha256 pins; the C1 data E_2, ell1_2, c_2; the corner table row p7).
   B1  the base system along the fibre for |lambda| >= s^10 (o >= -5), all t >= tD: unknowns (base, nh), nh = lambda/(T3 - lambda), Uu = M_p nh/lambda;
       self-map and contraction of a polydisc (a unique fixed point, holomorphic in lambda); consistency with the C1 polydisc (the fibre point at lambda_c
       is C1's fixed point, so P has its top double root there).
   B2  the arm constants: |al2| <= A delta, |al3| <= B delta^3, |al4| <= C delta^6, |x| <= XB s^14, |log(1 + eta)| <= lH delta with
       lambda' := -bf = lam (1 + eta); theta: |theta| <= Theta(delta) = Ups(5 delta/4) + E_2; the sharp form |theta - (5/4) Q7| <= Theta2.
   B3  the tuned residual Z := lambdaS eta + E(4/5) (E(v) = al2 v^3 - al3 v^2 + al4 v): |Z| <= Z delta^2 (from the double root at lambda_c).
   B4  model facts: the critical disc |lam - lambdaS| <= 1/400 (two roots in |v - 4/5| < 3/50, the pair separation on the boundary), the bottom
       |lam| <= 10^-8 (four small roots in |u| <= 101/10000, sectors; the big root near 1), lower bounds of root moduli.
   B5  single-root Rouche certificates (SR) on cells of (|u|, |u - 4/5|) covering every model root with |u| >= 9/1000 and |u - 4/5| >= r1, and on
       |u| >= RT: P has exactly one root in |v - u| < kappa |u|, kappa explicit; the discs are pairwise disjoint.
   B6  the critical piece: Rouche for the pair on |v - 4/5| = 3/50; the zero count of the pair discriminant; the maximum principle for
       Log(v1 v2) - Log(u1 u2) and (Phi_12)^2: |phi_1|, |phi_2| <= 2 max over the boundary.
   B7  the bottom (small roots): v = u' X, u' the model root at lambda'; zero-free boundary of the X-equation on |log X| = 1/2 for a parameter
       polydisc; Schwarz lemma: |log X| <= R_X (|al'|/R_al + |be'|/R_be + |ga'|/R_ga).
   B8  assembly: PhiBar(y, delta), validity table at the range ends (t = tD), t-independent bounds, Cauchy bounds, ranges.
   B9  certified LOWER bounds: max_i |phi_i| >= 0.11 at L = 206 for every t (rate 0 there) and -> oo for every fixed L < 206 (Vieta e_2).
   B10 controls; B11 data file data/local-p7.m. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a4-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tD = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
mode = If[Length[argsB] >= 2, argsB[[2]], "full"];
Print["d3a4-b.wls   ", DateString[], "   tD = ", tD, "   mode = ", mode, "   folder ", dDir];

(* ================================================================ B0 ================================================================ *)
section["B0  constants and inputs"];
sD = Ceiling[N[Exp[-tD/2], 30] 10^5]/10^5; sLo = Floor[N[Exp[-tD/2], 30] 10^5]/10^5;
dD = sD^2; dLo = sLo^2;
Print["  sD = ", sD, ", sLo = ", sLo, " (e^{-tD/2} = ", N[Exp[-tD/2], 12], ");  deltaD = sD^2 = ", sci[dD]];
chk["B0: sD >= e^{-tD/2} (sD times a certified lower bound of e^{tD/2} is >= 1)", sD expLo[tD/2] >= 1];
chk["B0: sLo <= e^{-tD/2} (sLo times a certified upper bound of e^{tD/2} is <= 1)", sLo expHi[tD/2] <= 1];
ctrl["B0: sD - 1/10^5 is NOT >= e^{-tD/2} (the test is not vacuous)", ! ((sD - 1/10^5) expLo[tD/2] >= 1)];
shaOK = AllTrue[Keys[pinned], sha[inputFiles[#]] === pinned[#] &];
Print["  inputs: ", Table[k <> " " <> StringTake[sha[inputFiles[k]], 8], {k, Keys[pinned]}]];
chk["B0: all twelve inputs (Levi forms 1-8, group data, corner table, C1 compact file of record, C1 p7 file) have the pinned sha256", shaOK];
c1c = Global`pkgGet[c1CompactFile];
E2expr = c1c["Epoly"]["2"];
E2s = Association[(#[[1, 1]] -> #[[2]]) & /@ CoefficientRules[E2expr, {Global`s}]];
c4 = E2s[4]; c6 = E2s[6];
Print["  C1 (file of record, compact): E_2(t) = ", E2expr, " for t >= t0 = ", c1c["t0"], ";  c_2 = ", c1c["c"]["2"], ";  status: ", StringTake[c1c["statementStatus"], 13]];
chk["B0: C1 label 2 = p7: E_2 = c4 s^4 + c6 s^6 with c4, c6 > 0 rational; t0 = 5 <= tD; c_2 = -(5/4) Q7; level 210; phase -119/12; log lambdaS = -log(3125/256); UNCONDITIONAL",
  Sort[Keys[E2s]] === {4, 6} && Element[c4, Rationals] && Element[c6, Rationals] && c4 > 0 && c6 > 0 && c1c["t0"] <= tD && c1c["c"]["2"] === -(5/4) Qv[7] &&
   c1c["level"]["2"] == 210 && c1c["phaseOverPi"]["2"] == -119/12 && c1c["logLamStarCan"]["2"] === -Log[3125/256] && c1c["cornerOfLabel"]["2"] === "p7" &&
   StringStartsQ[c1c["statementStatus"], "UNCONDITIONAL"] && c1c["s0"] >= sD];
ctp7 = Global`pkgGet[cornersFile]["corners"]["p7"];
chk["B0: the corner table row p7: model A4, arm {4,5,6,7}, collision f1 = f2, lambdaS = 256/3125, level 210, c = -(5/4) Q7, kappa_p/kappa_C = 1/M_p, Puiseux (1/4, 1/5), own rate 1",
  ctp7["model"] === "A4" && ctp7["arm"] === {4, 5, 6, 7} && ctp7["cornerArm"] === "f1 = f2" && ctp7["lambdaStar"] === 256/3125 && ctp7["level"] === 210 &&
   ctp7["c"] === -(5/4) Qv[7] && Simplify[ctp7["kappaOverKappaC"] MpP7] === 1 && ctp7["Puiseux"] === "(1/4,1/5)" && ctp7["ownRate"] === 1];
encP7 = Global`pkgGet[c1P7File];
c1BaseRad = encP7["polydisc"]["baseRadii"];
rhoV0 = encP7["region"]["rhoD1"];
chk["B0: the C1 p7 file: status CERTIFIED-LOCAL, t0 = 5, seven base radii {K, n} (centre sigma), region rho(D1) < 1/100 (|vS - 4/5| <= rho for the double root at the C1 fixed point)",
  encP7["status"] === "CERTIFIED-LOCAL" && encP7["t0"] == 5 && Length[c1BaseRad] == 7 && rhoV0 < 1/100];
rhoV0 = 1/100;                                   (* the a priori bound used below: |vS - 4/5| <= 1/100 *)

(* ================================================================ B1 ================================================================ *)
section["B1  orbit sums; the base system along the fibre for |lambda| >= s^10 (o >= -5), all t >= tD"];
sigDev = Table[epCompress[sigDevMajRaw[i], 60, sD], {i, 8}];
chk["B1: the majorants of |sigma_i - 1| are s-polys with non-negative rational coefficients and lowest exponents 2 d_i (compressed above s^60, valid on (0, sD])",
  AllTrue[sigDev, epCheck] && Table[epMin[sigDev[[i]]], {i, 8}] === 2 dE8];
Print["  |sigma_i - 1| at sD: ", sci /@ Table[epAt[sigDev[[i]], sD], {i, 8}]];
tSk = AbsoluteTime[];
crR = Table[CoefficientRules[RU[i], allVars], {i, 8}];
skR = Table[skelOf[crR[[i]]], {i, 8}];
skD = Table[skelOf[CoefficientRules[D[RU[i], allVars[[l]]], allVars]], {i, 8}, {l, 8}];
Print["  Levi skeletons of R_i and of their 64 first derivatives: ", Round[AbsoluteTime[] - tSk, 0.1], " s"];
Module[{bt = Join[Table[{baseSyms[[j]], 1 + j/1000, 0}, {j, 7}], {{Uu, 13/10, 12}}, Qbnd]},
  chk["B1: the regrouped (skeleton) majorant equals the monomial-by-monomial majorant exactly (R_1, R_3, R_7, R_8 and dR_8/dB1, dR_3/dUu; test bounds)",
   AllTrue[{1, 3, 7, 8}, majSkel[skR[[#]], bt[[1 ;; 8, 2]], 12] === majRules[crR[[#]], bt] &] &&
    majSkel[skD[[8, posB1]], bt[[1 ;; 8, 2]], 12] === majRules[CoefficientRules[D[RU[8], bS[1]], allVars], bt] &&
    majSkel[skD[[3, 8]], bt[[1 ;; 8, 2]], 12] === majRules[CoefficientRules[D[RU[3], Uu], allVars], bt]];
  ctrl["B1: the skeleton comparison on altered input (R_8 skeleton with one coefficient doubled) fails",
   majSkel[MapAt[2 # &, skR[[8]], {1}], bt[[1 ;; 8, 2]], 12] =!= majRules[crR[[8]], bt]]];
KT0 = 101/100;                                  (* claim: |T3| <= KT0 s^22 on the polydisc (verified below) *)
qD = KT0 sD^(22 - 10);                          (* q := |T3/lambda| <= KT0 s^22/y <= KT0 s^12 for y >= s^10 *)
CqB = rUp[1/(1 - qD)]; KU = CqB;                (* |Uu| = |M_p nh/lambda| <= s^22 (1 + r_nh)/y <= s^22/(y (1 - q)) <= CqB s^12 *)
nU = 12;                                        (* |Uu| <= KU s^12 on o >= -5 *)
udevOf[rad_] := Table[rUp[epAt[sigDev[[baseIdx[[j]]]], sD] + rad[[j, 1]] sD^rad[[j, 2]]], {j, 7}];
KbOf[rad_] := Append[1 + udevOf[rad], KU];
Mof[rad_] := Table[epRound[majSkel[skR[[baseIdx[[j]]]], KbOf[rad], nU]], {j, 7}];
radB = Table[{1/100, 0}, {7}];
Do[Module[{M = Mof[radB]}, radB = Table[{rUp[2 epBound[M[[j]], epMin[M[[j]]], sD]], epMin[M[[j]]]}, {j, 7}]], {5}];
Mfin = Mof[radB]; M3 = epRound[majSkel[skR[[3]], KbOf[radB], nU]];
Print["  base radii {K_j, n_j} (A1, A2, B4, B3, B2, B1, G): ", N[radB, 8]];
chk["B1: base self-map: |F_j - sigma_j| = |R_j(base, Uu)| <= M_j(s) <= K_j s^n_j / 1.9 for all s <= sD (min exponent of M_j >= n_j; M_j(s)/s^n_j non-decreasing)",
  AllTrue[Table[epMin[Mfin[[j]]] >= radB[[j, 2]] && 19 epBound[Mfin[[j]], radB[[j, 2]], sD] <= 10 radB[[j, 1]], {j, 7}], TrueQ]];
KTval = 1 + epAt[sigDev[[3]], sD] + epAt[M3, sD];
chk["B1: |T3| = |M_p| |sigma_3 - R_3| <= KT0 s^22: 1 + |sigma_3 - 1| + |R_3| <= " <> sci[KTval] <> " <= KT0 = 101/100 (majorants non-decreasing in s)", KTval <= KT0];
chk["B1: nh row: |F_nh + 1| = |T3/lambda|/|1 - T3/lambda| <= q/(1 - q) =: r_nh with q = KT0 s^22/y <= KT0 sD^12 < 1 (self-map of the nh disc)", qD < 1];
chk["B1: domain: |B1 - 1| <= " <> sci[udevOf[radB][[posB1]]] <> " < 1/10 (b1 != 0)", udevOf[radB][[posB1]] < 1/10];
(* contraction in the weighted max norm, weights r_j = K_j s^n_j (base), r_nh = q/(1 - q):
   base row j:  sum_l |dR_j/dbase_l| r_l/r_j + |dR_j/dUu| |dUu/dnh| r_nh/r_j,  |dUu/dnh| r_nh <= (s^22/y) KT0 s^22/(y (1 - q)) <= KT0 CqB s^24;
   nh row:      sum_l |dF_nh/dbase_l| r_l/r_nh <= sum_l |dR_3/dbase_l| r_l CqB/KT0,   |dF_nh/dnh| <= s^44 |dR_3/dUu|/(y^2 (1 - q)^2) <= CqB^2 s^24 |dR_3/dUu| *)
baseLip = Module[{Kb = KbOf[radB], dmaj, rows, rowNh, minOrd},
   dmaj[i_, l_] := epRound[majSkel[skD[[i, l]], Kb, nU]];
   rows = Table[Fold[epAdd, <||>, Join[
        Table[epMul[dmaj[baseIdx[[j]], l], <|radB[[l, 2]] - radB[[j, 2]] -> radB[[l, 1]]/radB[[j, 1]]|>], {l, 7}],
        {epMul[dmaj[baseIdx[[j]], 8], <|24 - radB[[j, 2]] -> KT0 CqB/radB[[j, 1]]|>]}]], {j, 7}];
   rowNh = Fold[epAdd, <||>, Join[Table[epMul[dmaj[3, l], <|radB[[l, 2]] -> radB[[l, 1]] CqB/KT0|>], {l, 7}], {epMul[dmaj[3, 8], <|24 -> CqB^2|>]}]];
   rows = Append[rows, rowNh];
   minOrd = Min[epMin /@ rows];
   Print["  weighted Lipschitz rows: min exponent ", minOrd, "; values at sD: ", sci /@ (epBound[#, 0, sD] & /@ rows)];
   If[minOrd >= 0, Max[epBound[#, 0, sD] & /@ rows], $Failed]];
chk["B1: the fibre map (base, nh) -> (sigma - R(base, M_p nh/lambda), lambda/(T3 - lambda)) is a contraction of the polydisc for every |lambda| >= s^10 and t >= tD (weighted Lipschitz <= " <> If[baseLip === $Failed, "n/a", sci[baseLip]] <> " < 1/2, all row exponents >= 0): a UNIQUE fixed point, holomorphic in lambda",
  baseLip =!= $Failed && baseLip < 1/2];
(* consistency with C1: our polydisc contains C1's base polydisc for all s <= sD; C1's fixed point (baseS, nuS) gives nhS = nuS lambda_c, a fixed point of our map *)
c1Inside = Table[radB[[j, 2]] <= c1BaseRad[[j, 2]] && radB[[j, 1]] >= c1BaseRad[[j, 1]] sD^(c1BaseRad[[j, 2]] - radB[[j, 2]]), {j, 7}];
chk["B1: consistency with C1 (c1-a4): K_j s^n_j >= K_j^C1 s^(n_j^C1) for all s <= sD and j = 1..7 (same centre sigma); C1's |Uu| <= 13.30 s^22 <= KU s^12; so the C1 fixed point at lambda = lambda_c lies in our polydisc and IS our fibre point there (uniqueness): P has the top double root vS at lambda_c (C1 Prop. P7 (iii))",
  And @@ c1Inside && 1330/100 sD^10 <= KU];
eB1s = epAdd[sigDev[[7]], <|radB[[posB1, 2]] -> radB[[posB1, 1]]|>];     (* |b1 - 1| <= |sigma_7 - 1| + r_B1 *)
eB2s = epAdd[sigDev[[6]], <|radB[[posB2, 2]] -> radB[[posB2, 1]]|>];
eB3s = epAdd[sigDev[[5]], <|radB[[posB3, 2]] -> radB[[posB3, 1]]|>];
eB4s = epAdd[sigDev[[4]], <|radB[[posB4, 2]] -> radB[[posB4, 1]]|>];
{eB1D, eB2D, eB3D, eB4D} = rUp[epAt[#, sD]] & /@ {eB1s, eB2s, eB3s, eB4s};
Print["  |b1 - 1|, |b2 - 1|, |b3 - 1|, |b4 - 1| at sD: ", sci /@ {eB1D, eB2D, eB3D, eB4D}, ";  orders ", epMin /@ {eB1s, eB2s, eB3s, eB4s}];

(* ================================================================ B2 ================================================================ *)
section["B2  the arm constants and theta"];
AD = rUp[(1 + eB2D)/(1 - eB1D)^2]; ALo = rDn[(1 - eB2D)/(1 + eB1D)^2];
BD = rUp[(1 + eB3D)/(1 - eB1D)^3]; CD = rUp[(1 + eB4D)/(1 - eB1D)^4];
YendHi = expHi[1/2];                             (* >= e^{1/2}: the chart is certified for yh <= e^{1/2} *)
XB = rUp[KT0 YendHi];                            (* |x| = |T3/lambda| <= KT0 s^22/y = KT0 s^14 yh <= XB s^14 *)
ThetaS = <|2 -> rUp[(5/4)/(1 - (5/4) dD)], 4 -> c4, 6 -> c6|>;   (* |theta| <= |Log(1 + c)| + |theta_C1| <= (5/4) s^2/(1 - (5/4) sD^2) + E_2 *)
ThetaD = rUp[epAt[ThetaS, sD]];
Theta2S = epAdd[<|4 -> rUp[(25/32)/(1 - (5/4) dD)]|>, <|4 -> c4, 6 -> c6|>];   (* |theta - (5/4) Q7| <= |Log(1 + c) - c| + E_2, |Log(1+c) - c| <= |c|^2/(2 (1 - |c|)) *)
lEtaS = epAdd[<|14 -> rUp[XB/(1 - XB sD^14)]|>, epScale[eB1s, rUp[5/(1 - eB1D)]], ThetaS];   (* |Log(1 + eta)| <= Ups(|x|) + 5 Ups(|b1 - 1|) + |theta| *)
lH = rUp[epBound[lEtaS, 2, sD]];                 (* |Log(1 + eta)| <= lH delta *)
HD = rUp[lH/(1 - lH dD)];                        (* |eta| <= e^{lH delta} - 1 <= lH delta/(1 - lH delta) <= HD delta *)
LD = rDn[(1 - XB sD^14)/(1 + eB1D)^5];           (* |lambda'| = |lambda| |1 + x|/|b1|^5 >= y LD *)
Print["  |al2| <= A delta, A = ", N[AD, 10], " (>= ", N[ALo, 10], " delta);  |al3| <= B delta^3, B = ", N[BD, 10], ";  |al4| <= C delta^6, C = ", N[CD, 10]];
Print["  |x| <= XB s^14 = ", sci[XB sD^14], " at sD;  Theta(deltaD) = ", sci[ThetaD], " (= ", N[ThetaD/dD, 8], " delta);  |Log(1 + eta)| <= lH delta, lH = ", N[lH, 10],
  ";  |eta| <= H delta, H = ", N[HD, 10]];
chk["B2: the majorants: A, B, C, XB, lH, H are exact rationals; eB1 increasing s-poly (so |al2| <= A s^2 etc. for every s <= sD); |x| <= 1/8, |b1 - 1| <= 1/8, Theta <= 1/3, lH deltaD <= 1/8 (principal logs valid)",
  AllTrue[{AD, BD, CD, XB, lH, HD, LD}, Element[#, Rationals] && # > 0 &] && epCheck[eB1s] && XB sD^14 <= 1/8 && eB1D <= 1/8 && ThetaD <= 1/3 && lH dD <= 1/8];
chk["B2: theta (constant along the fibre): |theta| <= Theta(delta) := (5/4) delta/(1 - (5/4) deltaD) + c4 delta^2 + c6 delta^3, a polynomial in delta with non-negative coefficients (increasing); t-independent bound Theta(deltaD) = " <> sci[ThetaD] <> " <= 1/3",
  epCheck[ThetaS] && epMin[ThetaS] == 2 && ThetaD <= 1/3];
Theta2D = rUp[epAt[Theta2S, sD]];
chk["B2: the first correction: |theta - (5/4) Q7| <= Theta2(delta) = (25/32) delta^2/(1 - (5/4) deltaD) + c4 delta^2 + c6 delta^3 (own rate 1, remainder delta^2), Theta2(deltaD) = " <> sci[Theta2D],
  epMin[Theta2S] == 4 && epCheck[Theta2S]];
ctrl["B2: the wrong first correction (4/3) Q7 (the A3 pattern) is REJECTED at t = tD: |(4/3 - 5/4) Q7| = delta/12 >= deltaLo/12 > 2 Theta2(deltaD), so |theta - (4/3) Q7| > Theta2",
  dLo/12 > 2 Theta2D];
If[mode === "pilot0", summaryExit[]];

(* ================================================================ B3 ================================================================ *)
section["B3  the tuned residual Z = lambdaS eta + E(4/5)"];
(* identity (d3a4-a A6): at lambda_c, P_c(vS) = m_{lamS}(vS) + lamS eta_c + E_c(vS) = 0, so
   Z(lambda) = lamS (eta - eta_c) + (E_lambda(4/5) - E_c(4/5)) - (vS - 4/5)^2 mCub(vS) - (vS - 4/5) Et_c(vS),  Et(v) = (E(v) - E(4/5))/(v - 4/5)
             = al2 (v^2 + (4/5) v + 16/25) - al3 (v + 4/5) + al4.
   |vS - 4/5| <= rhoS from P_c'(vS) = 0:  vS^3 (5 vS - 4) = -(3 al2 vS^2 - 2 al3 vS + al4). *)
rhoSof[r0_] := <|2 -> rUp[3 AD (4/5 + r0)^2/(5 (4/5 - r0)^3)], 6 -> rUp[2 BD (4/5 + r0)/(5 (4/5 - r0)^3)], 12 -> rUp[CD/(5 (4/5 - r0)^3)]|>;
rhoS1 = rhoSof[rhoV0]; rho1D = rUp[epAt[rhoS1, sD]];
rhoS2 = rhoSof[rho1D]; rhoVD = rUp[epAt[rhoS2, sD]];
Print["  |vS - 4/5| <= rho* = ", N[epBound[rhoS2, 2, sD], 8], " delta = ", sci[rhoVD], " at sD"];
rV = 4/5 + rhoVD;
EtcS = <|2 -> rUp[AD (rV^2 + 4/5 rV + 16/25)], 6 -> rUp[BD (rV + 4/5)], 12 -> CD|>;   (* |Et_c(vS)| *)
mCbnd = rUp[32/25 + (3 rV^2 + 6/5 rV + 8/25) rhoVD];                                  (* |mCub(vS)| <= mCub(4/5) + sup|mCub'| |vS - 4/5| *)
(* base variation between lambda and lambda_c: |b_k - b_k,c| <= 2 r_Bk (both points in the base polydisc around sigma) *)
rB1 = <|radB[[posB1, 2]] -> 2 radB[[posB1, 1]]|>; rB2 = <|radB[[posB2, 2]] -> 2 radB[[posB2, 1]]|>;
rB3 = <|radB[[posB3, 2]] -> 2 radB[[posB3, 1]]|>; rB4 = <|radB[[posB4, 2]] -> 2 radB[[posB4, 1]]|>;
ib = rUp[1/(1 - eB1D)];
etaVarS = epScale[epAdd[<|14 -> rUp[2 XB ib^5]|>, epScale[rB1, rUp[(1 + XB sD^14) 5 ib^6]]], expHi[ThetaD]];
dEVarS = epAdd[epScale[epMul[<|2 -> 1|>, epAdd[epScale[rB2, ib^2], epScale[rB1, rUp[(1 + eB2D) 2 ib^3]]]], (4/5)^3],
   epScale[epMul[<|6 -> 1|>, epAdd[epScale[rB3, ib^3], epScale[rB1, rUp[(1 + eB3D) 3 ib^4]]]], (4/5)^2],
   epScale[epMul[<|12 -> 1|>, epAdd[epScale[rB4, ib^4], epScale[rB1, rUp[(1 + eB4D) 4 ib^5]]]], 4/5]];
ZS = epRound[epAdd[epScale[etaVarS, lamStar], dEVarS, epScale[epMul[rhoS2, rhoS2], mCbnd], epMul[rhoS2, EtcS]]];
ZD = rUp[epBound[ZS, 4, sD]];
Print["  |Z| <= Z delta^2, Z = ", N[ZD, 10], "  (terms: rho*^2 |mC| + rho* |Et| dominate; base variation of order ", Min[epMin[etaVarS], epMin[dEVarS]], " in s)"];
chk["B3: |Z| <= Z delta^2 for every s <= sD and every lambda in the base region: an s-poly with non-negative coefficients and exponents >= 4 (the cancellation N(4/5) = (125/64) Z = O(delta^2))",
  epCheck[ZS] && epMin[ZS] >= 4 && rhoVD < rhoV0];

(* ================================================================ B4 ================================================================ *)
section["B4  model facts (exact rational arithmetic, the model u^5 - u^4 + lam only)"];
rLam = 1/400; RCc = 3/50; RCo = 1/10; r1 = 419/10000; r2 = 1/20;
gLo[r_] := (32/25) r^2 - (16/5) r^3 - 3 r^4 - r^5;
chk["B4: mCub has no zero in |v - 4/5| <= 3/10 (mCub(4/5 + e) = 32/25 + (16/5) e + 3 e^2 + e^3 and 32/25 - (16/5)(3/10) - 3 (3/10)^2 - (3/10)^3 > 0): m_{lamS} = (v - 4/5)^2 mCub has exactly the double zero 4/5 in |v - 4/5| <= 3/10",
  32/25 - (16/5) (3/10) - 3 (3/10)^2 - (3/10)^3 > 0 && Expand[mCub[4/5 + ee] - (32/25 + (16/5) ee + 3 ee^2 + ee^3)] === 0];
chk["B4: gLo is increasing on [0, 1/5] (gLo'(r)/r = 64/25 - (48/5) r - 12 r^2 - 5 r^3 >= 64/25 - 48/25 - 12/25 - 1/25 > 0) and |hDev(d)| >= gLo(|d|), |hDev(d)| <= gHi(|d|)",
  64/25 - (48/5) (1/5) - 12 (1/5)^2 - 5 (1/5)^3 > 0];
chk["B4: r1 = 419/10000: gHi(r1) <= 1/400: for |lam - lamS| >= 1/400 no model root has |u - 4/5| < r1; on |lam - lamS| = 1/400 the pair has |d| >= r1", gHi[r1] <= rLam];
ctrl["B4: r1 + 1/10000 violates gHi(r) <= 1/400 (r1 is the grid optimum)", gHi[r1 + 1/10000] > rLam];
chk["B4: gLo(r2) > 1/400 with r2 = 1/20 and gLo increasing on [r2, 1/10]: for |lam - lamS| <= 1/400 the two roots in |v - 4/5| < 1/10 have |d| < r2", gLo[r2] > rLam];
chk["B4: Rouche counts for every lam with |lam - lamS| <= 1/400: on |v - 4/5| = 3/50 and = 1/10, |m_lam - m_{lamS}| = |lam - lamS| <= 1/400 < gLo(R) <= |m_{lamS}|: exactly two roots (the pair u1, u2) in |v - 4/5| < 3/50, the other three have |u - 4/5| >= 1/10",
  gLo[RCc] > rLam && gLo[RCo] > rLam];
(* the pair separation on |lam - lamS| = 1/400: s+ = d1 + d2, p = d1 d2, |d_i| in [r1, r2]: from hDev(d1) = hDev(d2), d1 != d2:
   (32/25) s+ = -(16/5)(s+^2 - p) - 3 s+ (s+^2 - 2 p) - (s+^4 - 3 s+^2 p + p^2)  [d3a4-a A8] *)
sPlusIt[sp_] := (25/32) ((16/5) (sp^2 + r2^2) + 3 sp (sp^2 + 2 r2^2) + sp^4 + 3 sp^2 r2^2 + r2^4);
sPlus = 2 r2; Do[sPlus = Min[sPlus, rUp[sPlusIt[sPlus]]], {12}];
DeltaMin = rDn[2 r1 - sPlus];
Print["  pair on |lam - lamS| = 1/400: |d1 + d2| <= ", N[sPlus, 8], ", |u1 - u2| >= ", N[DeltaMin, 8]];
chk["B4: on |lam - lamS| = 1/400: |d1 + d2| <= sPlus (the bound map sends [0, sPlus] into itself: sPlusIt(sPlus) <= sPlus), |u1 - u2| >= 2 r1 - sPlus = DeltaMin > 0",
  sPlusIt[sPlus] <= sPlus && DeltaMin > 0];
lamCritLo = lamStar - rLam;
rhoC3 = 9/20;
chk["B4: for |lam - lamS| <= 1/400 every model root has 9/20 <= |u| < 11/10 (|lam| <= |u|^4 (1 + |u|) and (9/20)^4 (29/20) < lamS - 1/400; |lam| >= |u|^4 (|u| - 1) and (11/10)^4/10 > lamS + 1/400)",
  (9/20)^4 (29/20) < lamCritLo && (11/10)^4/10 > lamStar + rLam];
(* the bottom: |lam| <= yB (and the model at lambda' = lam (1 + eta), |lambda'| <= yB (1 + H deltaD)) *)
yB = 1/10^8; rhoS = 101/10000; yBp = yB (1 + HD dD);
chk["B4: bottom, |mu| <= yB (1 + H deltaD) (mu = lam or lambda'): the map u -> omega mu^{1/4} (1 - u)^{-1/4} (omega^4 = 1, principal branch) maps |u| <= rhoS = 101/10000 into itself (|mu|/(1 - rhoS) <= rhoS^4) and contracts (Lipschitz rhoS/(4 (1 - rhoS)) < 1): four small roots, one per omega, in sectors of half-width <= arcsin(rhoS)/4 <= rhoS/3 about arg(omega mu^{1/4}); v -> 1 - mu/v^4 maps |v - 1| <= (11/10)|mu| into itself (contraction): the big root",
  yBp/(1 - rhoS) <= rhoS^4 && rhoS/(4 (1 - rhoS)) < 1 && (1 - (11/10) yBp)^4 >= 10/11 && 4 yBp/(1 - (11/10) yBp)^5 < 1 && (3/4)^2 <= 1 - rhoS^2];
rhoML = 9/1000;
chk["B4: for |lam| >= yB every model root has |u| >= rhoML = 9/1000 (|lam| <= |u|^4 (1 + |u|) and rhoML^4 (1 + rhoML) < yB e^{-Theta} (1 - ...))", rhoML^4 (1 + rhoML) < yB expLo[-ThetaD]];
If[mode === "pilot", summaryExit[]];

(* ================================================================ B5 ================================================================ *)
section["B5  single-root Rouche certificates (SR) on cells; the top"];
(* SR' (d3a4-a A4, A5): u a model root, v = u (1 + r), |r| = kappa:
     m(v) = (v - u) q(v),  |q(v)| >= |u|^3 Brk(kappa, u),  Brk(k, u) = |5u - 4| - k|10u - 6| - k^2 |10u - 4| - k^3 |5u - 1| - k^4 |u|;
     pert(v) := P(v) - m(v) = lam eta + E(v) = u^3 [N(u) + al2 ((1+r)^3 - 1) - (al3/u)((1+r)^2 - 1) + (al4/u^2) r],
     N(u) := u (1 - u) eta + al2 - al3/u + al4/u^2 = (125/64) Z + (u - 4/5) [-(u - 1/5) eta + 5 al3/(4u) - 25 al4 (u + 4/5)/(16 u^2)].
   If kappa (|u| Brk(kappa) - A delta (3 + 3 kappa + kappa^2) - (B delta^3/|u|)(2 + kappa) - C delta^6/|u|^2) > Nbar >= |N(u)| and Brk(2 kappa) > 0, then P has
   exactly one root in |v - u| < kappa |u| and m has no other root in |v - u| <= 2 kappa |u|; such discs of distinct model roots are disjoint. *)
(* exact plane geometry: for real c and a model root u with |u| = R, |u - 4/5| = d:  Re u = (5/8)(R^2 - d^2 + 16/25), so
   |u - c|^2 = (1 - 5c/4) R^2 + (5c/4) d^2 - (4/5) c + c^2  (d3a4-a A10).  On a cell [Rlo, Rhi] x [dlo, dhi] its maximum is at the corner chosen by the signs. *)
dist2UB[c_, Rlo_, Rhi_, dlo_, dhi_] := (1 - 5 c/4) If[1 - 5 c/4 >= 0, Rhi^2, Rlo^2] + (5 c/4) If[c >= 0, dhi^2, dlo^2] - (4/5) c + c^2;
distUB[c_, Rlo_, Rhi_, dlo_, dhi_] := sqrtHi[Max[0, dist2UB[c, Rlo, Rhi, dlo, dhi]]];
geo[Rlo_, Rhi_, dlo_, dhi_] := <|"m35" -> Min[distUB[3/5, Rlo, Rhi, dlo, dhi], Rhi + 3/5, dhi + 1/5], "m25" -> Min[distUB[2/5, Rlo, Rhi, dlo, dhi], Rhi + 2/5, dhi + 2/5],
    "m15" -> Min[distUB[1/5, Rlo, Rhi, dlo, dhi], Rhi + 1/5, dhi + 3/5], "m1" -> Min[distUB[1, Rlo, Rhi, dlo, dhi], Rhi + 1, dhi + 1/5],
    "p45" -> Min[distUB[-4/5, Rlo, Rhi, dlo, dhi], Rhi + 4/5]|>;
(* Brk(k, u) >= 5 d - 10 k |u - 3/5| - 10 k^2 |u - 2/5| - 5 k^3 |u - 1/5| - k^4 |u| *)
brkLoG[k_, g_, Rhi_, dlo_] := 5 dlo - 10 k g["m35"] - 10 k^2 g["m25"] - 5 k^3 g["m15"] - k^4 Rhi;
kList = {51/50, 21/20, 11/10, 6/5, 3/2, 2, 3};
effCell[{Rlo_, Rhi_}, {dlo0_, dhi0_}] := {Max[dlo0, 4/5 - Rhi, Rlo - 4/5], Min[dhi0, Rhi + 4/5]};
(* ML cells: |u| in [Rlo, Rhi] subset [rhoML, Rcut]: zeta-form, kappa = (k/D0) S(delta, zeta), S = w1 H delta + A zeta + B delta zeta^2 + C delta^3 zeta^3,
   zeta = delta/|u| <= deltaD/Rlo; w1 >= |1 - u|; condition (SR' divided by |u|): kappa (Brk - A zeta (3 + 3 kappa + kappa^2) - B delta zeta^2 (2 + kappa) - C delta^3 zeta^3) > S *)
srMLcond[Rlo_, Rhi_, dlo_, dhi_, kk_] := Module[{g = geo[Rlo, Rhi, dlo, dhi], D0 = 5 dlo, w1, zm, Smax, km, br},
   w1 = g["m1"]; zm = dD/Rlo; Smax = w1 HD dD + AD zm + BD dD zm^2 + CD dD^3 zm^3; km = kk Smax/D0;
   br = brkLoG[km, g, Rhi, dlo] - AD zm (3 + 3 km + km^2) - BD dD zm^2 (2 + km) - CD dD^3 zm^3;
   <|"ok" -> (kk br > D0 && brkLoG[2 km, g, Rhi, dlo] > 0 && km < 1/2), "km" -> km, "coef" -> (kk/D0) {w1 HD, AD, BD, CD}, "slack" -> kk br/D0 - 1|>];
cellML[ri_, di_] := Module[{dlo, dhi, r = <|"ok" -> False|>},
   {dlo, dhi} = effCell[ri, di];
   If[dlo > dhi, Return[<|"feasible" -> False|>]];
   Do[r = srMLcond[ri[[1]], ri[[2]], dlo, dhi, kk]; If[r["ok"], r["k"] = kk; Break[]], {kk, kList}];
   <|"feasible" -> True, "ok" -> r["ok"], "kmax" -> r["km"], "coef" -> r["coef"], "slack" -> r["slack"], "R" -> ri, "d" -> {dlo, dhi}|>];
(* MH cells: |u| in [Rlo, Rhi] subset [Rcut, RT]: delta-form kappa = K delta;  N/(|u| delta) <= min(untuned, tuned):
   untuned  |1 - u| H + A/|u| + B delta^2/|u|^2 + C delta^5/|u|^3;
   tuned    [(125/64) Z delta + d (|u - 1/5| H + (5/4) B delta^2/|u| + (25/16) C delta^5 |u + 4/5|/|u|^2)]/|u|   (N = (125/64) Z + (u - 4/5) Nt) *)
nbMH[Rlo_, Rhi_, dlo_, dhi_, g_] := Module[{nUt, nTu},
   nUt = g["m1"] HD + AD/Rlo + BD dD^2/Rlo^2 + CD dD^5/Rlo^3;
   nTu = ((125/64) ZD dD + dhi (g["m15"] HD + (5/4) BD dD^2/Rlo + (25/16) CD dD^5 g["p45"]/Rlo^2))/Rlo;
   {Min[nUt, nTu], If[nTu < nUt, "tuned", "untuned"], nUt}];
srMHcond[Rlo_, Rhi_, dlo_, dhi_, K_, useUntunedOnly_ : False] := Module[{g = geo[Rlo, Rhi, dlo, dhi], nb, km, br},
   nb = nbMH[Rlo, Rhi, dlo, dhi, g]; If[useUntunedOnly, nb = {nb[[3]], "untuned", nb[[3]]}];
   km = K dD;
   br = brkLoG[km, g, Rhi, dlo] - AD (dD/Rlo) (3 + 3 km + km^2) - BD (dD^3/Rlo^2) (2 + km) - CD dD^6/Rlo^3;
   <|"ok" -> (K br > nb[[1]] && brkLoG[2 km, g, Rhi, dlo] > 0 && km < 1/2), "km" -> km, "nb" -> nb[[1]], "which" -> nb[[2]], "slack" -> K br/nb[[1]] - 1|>];
cellMH[ri_, di_] := Module[{dlo, dhi, g, nb, r = <|"ok" -> False|>, KF = 0},
   {dlo, dhi} = effCell[ri, di];
   If[dlo > dhi, Return[<|"feasible" -> False|>]];
   g = geo[ri[[1]], ri[[2]], dlo, dhi]; nb = nbMH[ri[[1]], ri[[2]], dlo, dhi, g];
   Do[KF = rUp[kk nb[[1]]/(5 dlo)]; r = srMHcond[ri[[1]], ri[[2]], dlo, dhi, KF]; If[r["ok"], Break[]], {kk, kList}];
   <|"feasible" -> True, "ok" -> r["ok"], "K" -> KF, "kmax" -> r["km"], "which" -> r["which"], "slack" -> r["slack"], "R" -> ri, "d" -> {dlo, dhi}|>];
Rcut = 1/4; RT = 8;
gridR = Union[{rhoML, 1/50, 1/20, 1/10, 3/20, 1/5, 1/4, 3/10, 7/20, 2/5, 9/20, 1/2}, Range[1/2, 3/2, 1/40], Range[3/2, 3, 1/10], Range[3, RT, 1/4]];
gridD = Union[{r1}, Range[1/20, 3/10, 1/200], Range[3/10, 3/2, 1/40], Range[3/2, 3, 1/10], Range[3, RT + 1, 1/4]];
pairsOf[g_] := Partition[g, 2, 1];
tCells = AbsoluteTime[];
cellsML = Select[Flatten[Table[cellML[ri, di], {ri, Select[pairsOf[gridR], #[[2]] <= Rcut &]}, {di, pairsOf[gridD]}]], #["feasible"] &];
cellsMH = Select[Flatten[Table[cellMH[ri, di], {ri, Select[pairsOf[gridR], #[[1]] >= Rcut &]}, {di, pairsOf[gridD]}]], #["feasible"] &];
Print["  cells: ML ", Length[cellsML], " (|u| in [", rhoML, ", ", Rcut, "]), MH ", Length[cellsMH], " (|u| in [", Rcut, ", ", RT, "], |u - 4/5| >= r1);  ",
  Round[AbsoluteTime[] - tCells, 0.1], " s"];
okML = AllTrue[cellsML, #["ok"] &]; okMH = AllTrue[cellsMH, #["ok"] &];
If[! (okML && okMH), Print["  FAILING cells: ", Select[Join[cellsML, cellsMH], ! #["ok"] &][[1 ;; UpTo[5]]]]];
coefML = Table[Max[#["coef"][[j]] & /@ cellsML], {j, 4}];
KMH = Max[#["K"] & /@ cellsMH];
Print["  ML: kappa <= c0 delta + c1 zeta + c2 delta zeta^2 + c3 delta^3 zeta^3, c = ", N[coefML, 6], ";  min slack ", N[Min[#["slack"] & /@ cellsML], 4]];
Print["  MH: kappa <= K delta, max K = ", N[KMH, 6], " (cell ", Select[cellsMH, #["K"] == KMH &][[1, {"R", "d", "which"}]] // N, ");  min slack ", N[Min[#["slack"] & /@ cellsMH], 4],
  ";  tuned cells ", Count[cellsMH, _?(#["which"] === "tuned" &)]];
chk["B5: every ML cell certifies SR (Rouche on |v - u| = kappa |u| with kappa = (k/D0) S(delta, zeta), zeta = delta/|u|, for every delta <= deltaD) with kappa_max < 1/2",
  okML && Length[cellsML] > 0];
chk["B5: every MH cell certifies SR with kappa = K delta for every delta <= deltaD (tuned or untuned residual bound), kappa_max < 1/2", okMH && Length[cellsMH] > 0];
(* coverage: the grid rectangles cover [rhoML, RT] x [r1, RT + 1]; a model root u with |u| in [rhoML, RT] and |u - 4/5| >= r1 has |u - 4/5| <= |u| + 4/5 <= RT + 4/5 *)
chk["B5: coverage: gridR covers [rhoML, RT] with Rcut a break point, gridD covers [r1, RT + 1] (every model root with rhoML <= |u| <= RT, |u - 4/5| >= r1 lies in a feasible cell)",
  Min[gridR] == rhoML && Max[gridR] == RT && MemberQ[gridR, Rcut] && Min[gridD] == r1 && Max[gridD] >= RT + 4/5];
(* the top |u| >= RT: kappa = KT delta; condition divided by delta |u|, monotone in x = 1/|u| <= 1/RT and in delta *)
topCond[K_, x_, dl_] := Module[{k = K dl},
   K (5 - 4 x - k (10 + 6 x) - k^2 (10 + 4 x) - k^3 (5 + x) - k^4 - AD dl x^2 (3 + 3 k + k^2) - BD dl^3 x^3 (2 + k) - CD dl^6 x^4) -
    ((1 + x) HD + AD x^2 + BD dl^2 x^3 + CD dl^5 x^4)];
KT = rUp[(51/50) ((1 + 1/RT) HD + AD/RT^2 + BD dD^2/RT^3 + CD dD^5/RT^4)/(5 - 4/RT)];
Do[If[topCond[KT, 1/RT, dD] > 0, Break[]]; KT = rUp[KT 21/20], {20}];
chk["B5: the top |u| >= RT = 8: SR with kappa = KT delta, KT = " <> ToString[N[KT, 6]] <> " (the condition is monotone in 1/|u| and delta: checked at (1/RT, deltaD)); Brk(2 kappa) > 0",
  topCond[KT, 1/RT, dD] > 0 && 5 - 4/RT - 2 KT dD (10 + 6/RT) - 4 (KT dD)^2 (10 + 4/RT) - 8 (KT dD)^3 (5 + 1/RT) - 16 (KT dD)^4 > 0];
kapMaxSR = Max[Join[#["kmax"] & /@ cellsML, #["kmax"] & /@ cellsMH, {KT dD}]];
Print["  max kappa over all SR certificates at deltaD: ", sci[kapMaxSR]];
(* ML cells with |u| >= Rcut do not exist (Rcut is the ML/MH border); for the majorant, zeta <= Zfac yh^{1/4} for roots with |u| <= Rcut *)

(* ================================================================ B6 ================================================================ *)
section["B6  the critical piece |lam - lamS| <= 1/400"];
(* (a) Rouche for the true pair on |v - 4/5| = 3/50: |pert(v)| <= |lam| |eta| + |E(v)| < |m_lam(v)| for every lam in the disc *)
pertC = rUp[(lamStar + rLam) HD dD + AD dD (4/5 + RCc)^3 + BD dD^3 (4/5 + RCc)^2 + CD dD^6 (4/5 + RCc)];
chk["B6: Rouche on |v - 4/5| = 3/50 for every lam in the disc and every t >= tD: |pert| <= " <> sci[pertC] <> " < gLo(3/50) - 1/400 = " <> sci[gLo[RCc] - rLam] <> " <= |m_lam|: P has exactly two roots (the true pair v1, v2) in |v - 4/5| < 3/50",
  pertC < gLo[RCc] - rLam];
(* (b) on the boundary circle the pair roots have |d| in [r1, r2], |u| in [3/4, 17/20]: covered by MH cells; Kb = max K over those cells *)
cellsB = Select[cellsMH, #["d"][[1]] <= r2 && #["d"][[2]] >= r1 && #["R"][[1]] <= 4/5 + r2 && #["R"][[2]] >= 4/5 - r2 &];
Kb = Max[#["K"] & /@ cellsB];
Print["  boundary: ", Length[cellsB], " MH cells meet |d| in [r1, r2], |u| in [3/4, 17/20]; Kb = ", N[Kb, 6], " (kappa <= Kb delta there)"];
EB = rUp[2 (4/5 + r2) Kb dD];
chk["B6: zero count of D_v = (v1 - v2)^2 in the disc: on the boundary |v_i - u_i| <= kappa_i |u_i|, so |D_v - D_u| <= E (2 Delta + E) < Delta^2 = |D_u| with E <= 2 (4/5 + r2) Kb deltaD = " <> sci[EB] <> " < (sqrt2 - 1) DeltaMin: D_v has exactly one zero, as D_u (the model pair collides only at lamS); at lam = lamS (lambda = lambda_c) D_v = 0 (B1 consistency, C1 (iii)): it is the only zero",
  EB (2 DeltaMin + EB) < DeltaMin^2];
chk["B6: the other three model roots (|u - 4/5| >= 1/10, 9/20 <= |u| < 11/10) are SR-certified (ML/MH cells, |u| >= 9/20 >= rhoML) and their discs (radius <= kappa_max |u| <= " <> sci[kapMaxSR 11/10] <> ") avoid |v - 4/5| < 3/50: the five true roots are v1, v2 (in the pair disc) and three SR roots",
  kapMaxSR (11/10) < RCo - RCc && 9/20 >= rhoML];
(* (c) maximum principle: Sigma := Log(v1 v2) - Log(u1 u2) and Phi12^2 holomorphic in the disc (Re v_i, Re u_i > 0); |phi_i| <= (max|Sigma| + max|Phi12|)/2 <= 2 max_bdry -log(1 - kappa) *)
PhiCritK = rUp[2 Kb/(1 - Kb dD)];
chk["B6: inside the disc |phi_1|, |phi_2| <= (max_bdry |phi_1 + phi_2| + max_bdry |phi_1 - phi_2|)/2 <= 2 Ups(Kb delta) <= PhiCritK delta, PhiCritK = " <> ToString[N[PhiCritK, 6]] <> "; Phi_12 = 0 at the critical value (v1 = v2, u1 = u2)",
  PhiCritK > 0 && Kb dD < 1/2 && RCc < 4/5];

(* ================================================================ B7 ================================================================ *)
section["B7  the bottom |lam| <= 10^-8: the four small roots (zero-free boundary + Schwarz)"];
RX = 1/2; Rw = rUp[rhoS/(1 - rhoS)]; Rbe = 1/100; Rga = 1/10^6;
eRX = expHi[RX]; eRXlo = expLo[-RX];
PtS = rUp[Rw eRX (eRX - 1) + Rbe eRX + Rga eRX^2];          (* sup on |log X| = RX of Rw |X| |X - 1| + Rbe/|X| + Rga/|X|^2 *)
LipS = rUp[eRX + 3 eRX^3];                                   (* |d/dz (e^z - e^{-3z})| <= e^R + 3 e^{3R} on |z| = R *)
nS = 600;
tS = AbsoluteTime[];
(* |e^z - e^{-3z}|^2 = e^{2x} + e^{-6x} - 2 e^{-2x} cos(4y), z = x + i y on the circle |z| = RX (exact rational points) *)
lbAbs2[x_, y_] := Module[{cb = cosBounds[4 y], e2x = expBounds[2 x], e6 = expBounds[-6 x], em2 = expBounds[-2 x], upc},
   upc = If[cb[[2]] >= 0, em2[[2]] cb[[2]], em2[[1]] cb[[2]]];
   e2x[[1]] + e6[[1]] - 2 upc];
zPts = Join[#, -#] &[Table[RX {(1 - u^2)/(1 + u^2), 2 u/(1 + u^2)}, {u, Range[-nS, nS]/nS}]];
minLB = Min[lbAbs2 @@@ zPts];
Print["  zero-free boundary: ", Length[zPts], " exact points on |z| = 1/2: min |e^z - e^{-3z}|^2 >= ", N[minLB, 10], " (|.| >= ", N[Sqrt[minLB], 8], ");  ",
  Round[AbsoluteTime[] - tS, 0.1], " s;  sup perturbation ", N[PtS, 6], ", arc loss ", N[LipS RX/nS, 6]];
Ral = rDn[sqrtLo[minLB] - PtS - LipS RX/nS - 1/1000];
chk["B7: F(X) = X^4 - w X^4 (X - 1) - al X^3 + be X^2 - ga X - 1 has NO zero on |log X| = 1/2 for every |al| <= R_al = " <> ToString[N[Ral, 8]] <> ", |be| <= 1/100, |ga| <= 10^-6, |w| <= Rw: (R_al + sup pert + arc loss)^2 < min over the samples of |X - X^{-3}|^2 (certified enclosures of exp and cos)",
  (Ral + PtS + LipS RX/nS)^2 < minLB && Ral > 1];
chk["B7: hence F has exactly one zero X in D_X = exp({|z| <= 1/2}) for all parameters of the polydisc (constant count; X = 1 at al = be = ga = 0 for every w: the other roots +-i, -1 of X^4 - 1 have |log| >= pi/2 > 1/2); X is holomorphic in (al, be, ga), |log X| < 1/2; Schwarz: |log X| <= (1/2) max(|al|/R_al, |be|/R_be, |ga|/R_ga)",
  RX < Pi/2];
KzS = rUp[((1 + rhoS)/LD)];                  (* (delta/|u'|)^4 <= Kz yh, since |u'|^4 >= |lambda'|/(1 + rhoS) >= y LD/(1 + rhoS) *)
Kal = rUp[AD upPow[KzS, 1/4]/(1 - rhoS)]; Kbe = rUp[BD upPow[KzS, 1/2]/(1 - rhoS)]; Kga = rUp[CD upPow[KzS, 3/4]/(1 - rhoS)];
wBar = rUp[(1 + rhoS)/(4 - 5 rhoS)];
Print["  |al'| <= ", N[Kal, 8], " yh^{1/4}, |be'| <= ", N[Kbe, 8], " delta yh^{1/2}, |ga'| <= ", N[Kga, 8], " delta^3 yh^{3/4};  sup |w| on |u| <= rhoS: ", N[wBar, 8]];
chk["B7: the parameters lie in the polydisc for yh <= e^{1/2} (o >= -4 - 1/(2t)) and t >= tD: Kal e^{1/8} < R_al, Kbe deltaD e^{1/4} < 1/100, Kga deltaD^3 e^{3/8} < 10^-6, |w'| = |u'/(1 - u')| <= Rw",
  Kal upPow[YendHi, 1/4] < Ral && Kbe dD upPow[YendHi, 1/2] < Rbe && Kga dD^3 upPow[YendHi, 3/4] < Rga];
chk["B7: the four regions u'_k D_X are pairwise disjoint (|arg X| <= 1/2 and the small roots lie in sectors of half-width rhoS/3 about four directions pi/2 apart: 2 (1/2) + 2 rhoS/3 < pi/2) and disjoint from the big-root SR disc (|v| <= rhoS e^{1/2} < 1/2): bijection for |lam| <= 10^-8",
  2 RX + 2 rhoS/3 < Pi/2 && rhoS eRX < 1/2];
chk["B7: the model shift: |Log(u'/u)| <= sup|w| |Log(1 + eta)| <= wBar lH delta (the small root continued along lam (1 + eta)^s, s in [0, 1], stays in |u| <= rhoS; w = (u - 1)/(5u - 4))",
  wBar < 1/3];
ratBe = rUp[Kbe dD upPow[YendHi, 1/4]/Rbe]; ratGa = rUp[Kga dD^3 upPow[YendHi, 1/2]/Rga]; ratAl = rUp[Kal/Ral];
chk["B7: on the certified set (yh <= e^{1/2}, delta <= deltaD): mu := max(|al'|/R_al, |be'|/R_be, |ga'|/R_ga) <= yh^{1/4} max(Kal/R_al, Kbe deltaD e^{1/8}/R_be, Kga deltaD^3 e^{1/4}/R_ga) = (Kal/R_al) yh^{1/4}, so the bottom bound is |phi| <= wBar lH delta + (1/2)(Kal/R_al) yh^{1/4}",
  ratBe <= ratAl && ratGa <= ratAl];
chk["B7: at |lam| = 10^-8 both certificates apply (SR for |lam| >= 10^-8, the bottom for |lam| <= 10^-8) and select the same true root: the SR disc |v - u| < kappa |u| lies in u' D_X (-log(1 - kappa_max) + wBar lH deltaD <= Ups(kappa_max) + wBar lH deltaD < 1/2): the labelling is continuous across the regimes",
  Ups[kapMaxSR] + wBar lH dD < RX];

(* ================================================================ B8 ================================================================ *)
section["B8  assembly: PhiBar(y, delta), validity, t-independent bounds, Cauchy bounds"];
Zfac = rUp[upPow[rUp[(1 + Rcut) expHi[ThetaD]], 1/4]];     (* zeta = delta/|u| <= Zfac yh^{1/4} for model roots with |u| <= Rcut *)
upsF = rUp[1/(1 - kapMaxSR)];                              (* -log(1 - kappa) <= kappa/(1 - kappa_max) *)
(* the MH and top contributions are delta-terms; ML: c0 delta + c1 zeta + c2 delta zeta^2 + c3 delta^3 zeta^3 *)
p0 = Max[upsF coefML[[1]], upsF KMH, upsF KT, PhiCritK, rUp[wBar lH]];
p1 = Max[upsF coefML[[2]] Zfac, rUp[RX ratAl]];
p2 = upsF coefML[[3]] Zfac^2;
p3 = upsF coefML[[4]] Zfac^3;
{p0, p1, p2, p3} = rUp /@ {p0, p1, p2, p3};
PhiBarB = <|{2, 0} -> p0, {0, 1/4} -> p1, {2, 1/2} -> p2, {6, 3/4} -> p3|>;      (* b-poly in (s, yh): s^2 = delta *)
Print["  PhiBar(y, delta) = ", N[p0, 6], " delta + ", N[p1, 6], " yh^{1/4} + ", N[p2, 6], " delta yh^{1/2} + ", N[p3, 6], " delta^3 yh^{3/4},  yh = delta^4/y"];
Print["     contributions: delta: ML ", N[upsF coefML[[1]], 5], ", MH ", N[upsF KMH, 5], ", top ", N[upsF KT, 5], ", critical ", N[PhiCritK, 5], ", bottom shift ", N[wBar lH, 5],
  ";  yh^{1/4}: ML ", N[upsF coefML[[2]] Zfac, 5], ", bottom Schwarz ", N[RX ratAl, 5]];
chk["B8: PhiBar is a b-poly with non-negative coefficients and exponents (non-decreasing in s and yh: non-increasing in t at fixed offset and in the offset at fixed t), and dominates every regime's bound (SR: -log(1 - kappa) <= kappa/(1 - kappa_max); critical; bottom)",
  bMonotone[PhiBarB] && p0 >= upsF coefML[[1]] && p0 >= upsF KMH && p0 >= upsF KT && p0 >= PhiCritK && p0 >= wBar lH && p1 >= RX ratAl && p1 >= upsF coefML[[2]] Zfac &&
   p2 >= upsF coefML[[3]] Zfac^2 && p3 >= upsF coefML[[4]] Zfac^3];
PhiLow = bAtUp[PhiBarB, sD, YendHi]; PhiAt1 = bAtUp[PhiBarB, sD, 1]; PhiUp = bAtUp[PhiBarB, sD, 0];
Print["  PhiBar at t = tD: lower end of the certified set (yh = e^{1/2}) ", sci[PhiLow], ";  at L = 206 (yh = 1) ", sci[PhiAt1], ";  upper end (yh -> 0) ", sci[PhiUp]];
chk["B8: t-independent bound: PhiBar <= PhiBar(sD, e^{1/2}) = " <> sci[PhiLow] <> " < 1/2 on the whole range (o >= -4 - 1/(2t)); Theta <= " <> sci[ThetaD] <> " <= 1/3", PhiLow < 1/2 && ThetaD <= 1/3];
validity = {
   {"base contraction (weighted Lipschitz)", baseLip, baseLip, 1/2},
   {"|T3|/s^22", KTval, KTval, KT0},
   {"|x| = |T3/lambda|", XB sD^14, 0, 1/8},
   {"|b1 - 1|", eB1D, eB1D, 1/8},
   {"Theta (|theta|)", ThetaD, ThetaD, 1/3},
   {"SR kappa_max (all cells and the top)", kapMaxSR, kapMaxSR, 1/2},
   {"critical: |pert| + 1/400 vs gLo(3/50)", pertC + rLam, pertC + rLam, gLo[RCc]},
   {"critical: E (2 Delta + E)/Delta^2", EB (2 DeltaMin + EB)/DeltaMin^2, EB (2 DeltaMin + EB)/DeltaMin^2, 1},
   {"bottom: |al'|/R_al", Kal upPow[YendHi, 1/4]/Ral, 0, 1},
   {"bottom: |be'|/R_be", Kbe dD upPow[YendHi, 1/2]/Rbe, 0, 1},
   {"bottom: |ga'|/R_ga", Kga dD^3 upPow[YendHi, 3/4]/Rga, 0, 1},
   {"PhiBar", PhiLow, PhiUp, 1/2}};
Print["  VALIDITY TABLE (t = tD; lower end yh = e^{1/2} | upper end yh -> 0 | threshold):"];
Do[Print["     ", StringPadRight[v[[1]], 44], sci[v[[2]]], "  |  ", sci[v[[3]]], "  |  ", N[v[[4]], 6]], {v, validity}];
chk["B8: every validity quantity is below its threshold at both range ends (each is a monotone b-poly or constant in (s, yh), so this holds on the whole range for all t >= tD)",
  AllTrue[validity, #[[2]] < #[[4]] && #[[3]] < #[[4]] &]];
(* Cauchy bounds: theta is constant (all derivatives along the fibre vanish).  Phi_gamma is holomorphic in ell = log Lambda on every disc of radius 1/2 avoiding the
   lifts of log lambda_c (roots simple there); a disc about a point with o >= -4 has yh <= e^{1/2} (t >= 1), so |d^k Phi/d ell^k| <= k! 2^k N(gamma) PhiBar(y e^{-1/2}, delta). *)
chk["B8: Cauchy range = pointwise range [-4, oo): a disc of radius 1/2 in log lambda about a point with o >= -4 stays in yh <= e^{1/2}, where PhiBar holds (PhiBar(y e^{-1/2}) <= PhiBar(sD, e^{1/2}) at the worst point)",
  YendHi >= expLo[1/2]];
If[mode === "pilot2", summaryExit[]];

(* ================================================================ B9 ================================================================ *)
section["B9  certified lower bounds: why the range cannot start below L = 206"];
(* Vieta (d3a4-a A9): sum_{i<j} v_i v_j = al2, sum_{i<j} u_i u_j = 0, v_i = u_i e^{phi_i} for ANY bijection, so al2 = sum_{i<j} u_i u_j (e^{phi_i + phi_j} - 1) and
   max_i |phi_i| >= (1/2) log(1 + |al2|/sum_{i<j} |u_i||u_j|).  At the bottom (|lam| <= yB): |u_B| <= 1 + (11/10) yB, |u_k| <= rs := (|lam|/(1 - rhoS))^{1/4},
   sum_{i<j} |u_i||u_j| <= 4 |u_B| rs + 6 rs^2; |lam| <= y e^Theta, y = delta^4/yh: rs <= delta (e^Theta/(1 - rhoS))^{1/4} yh^{-1/4}. *)
lowerZ[yhv_] := Module[{kr = upPow[rUp[expHi[ThetaD]/(1 - rhoS)], 1/4], rsOverD, z},
   rsOverD = kr/loPow[yhv, 1/4];                                        (* rs/delta <= kr yh^{-1/4} *)
   z = ALo/(4 (1 + (11/10) yB) rsOverD + 6 dD rsOverD^2);             (* |al2|/sum >= z, delta-free up to the dD term (worst at deltaD) *)
   z];
logLo[z_] := z - z^2/2;                                                 (* log(1 + z) >= z - z^2/2, z >= 0 *)
z1 = lowerZ[1]; phiLo1 = rDn[logLo[z1]/2];
chk["B9: at L = 206 (yh = 1, |lam| <= delta^4 e^Theta <= yB) for EVERY t >= tD and every arg lambda: max_i |phi_i| >= (1/2) log(1 + z) >= " <> ToString[N[phiLo1, 6]] <> " (z = " <> ToString[N[z1, 6]] <> "): Phi does not decay at 206 (rate 0); the majorant is consistent: PhiBar(sD, 1) = " <> sci[PhiAt1] <> " >= it",
  phiLo1 > 1/10 && PhiAt1 >= phiLo1 && dD^4 expHi[ThetaD] <= yB];
(* for a fixed offset o = -4 - eps, yh = e^{eps t} -> oo: z ~ (ALo/4) e^{eps t/4} -> oo *)
zAt = lowerZ[expLo[4]]; phiLoE = rDn[logLo[Min[zAt, 1]]/2];
chk["B9: at o = -4 - 1/16, t = 64 (yh = e^4, inside the base region o >= -5): max_i |phi_i| >= " <> ToString[N[phiLoE, 6]] <> " (larger than at L = 206: growth); and for every fixed o < -4, max_i |phi_i| >= (1/2) log(1 + (ALo/4.01) e^{(-4 - o) t/4}) -> oo as t -> oo: no t-uniform bound below L = 206 for ANY A4 chart (the identity holds for every parameter and labelling)",
  zAt > z1 && phiLoE > phiLo1];

(* ================================================================ B10 ================================================================ *)
section["B10  controls (must fail for the stated reason)"];
ctrl["B10: majorant term dropped: PhiBar without the yh^{1/4} term is BELOW the certified lower bound at L = 206 (it would be violated)",
  bAtUp[KeyDrop[PhiBarB, {{0, 1/4}}], sD, 1] < phiLo1];
ctrl["B10: range end moved past: lower end o = -4 - 1/16: at t = 64 (yh = e^4) the bottom parameter condition |al'| <= R_al FAILS (Kal e^{1} > R_al: the zero-free polydisc does not contain the parameters)",
  ! (Kal loPow[expLo[4], 1/4] < Ral)];
Module[{c = cellsMH[[Position[#["K"] & /@ cellsMH, KMH][[1, 1]]]]},
  ctrl["B10: SR radius halved in the binding MH cell: the Rouche condition fails (K/2 instead of K)",
   ! srMHcond[c["R"][[1]], c["R"][[2]], c["d"][[1]], c["d"][[2]], c["K"]/2]["ok"]]];
ctrl["B10: the UNTUNED residual bound alone in a boundary cell of the critical disc (|u| in [3/4, 31/40], |u - 4/5| in [r1, 1/20]) does not certify K = 2 Kb (the tuning is essential near the critical point)",
  ! srMHcond[3/4, 31/40, r1, 1/20, 2 Kb, True]["ok"]];
ctrl["B10: the critical disc radius 1/100 (instead of 1/400) breaks the analytic pair count: gLo(3/50) <= 1/100", gLo[RCc] <= 1/100];
ctrl["B10: the zero-free boundary at |log X| = 1/2 fails for R_al = 3/2 (> min |X - X^{-3}|)", ! ((3/2 + PtS + LipS RX/nS)^2 < minLB)];
ctrl["B10: theta's first correction dropped (Theta2 with the delta-term (5/4) delta added back) is not of order delta^2", epMin[epAdd[Theta2S, <|2 -> 5/4|>]] < 4];

(* ================================================================ B11 ================================================================ *)
section["B11  the data file data/local-p7.m"];
scriptsSha = <|"d3a4-lib.wl" -> sha[dDir <> "/d3a4-lib.wl"], "d3a4-b.wls" -> sha[dDir <> "/d3a4-b.wls"]|>;
dataOut = <|
   "note" -> "agent d3-a4 (E8 stage 3, WF4 lr8d4, D3 at the A4 corner p7), d3a4-b.wls: the critical-value-rescaled A4 chart at p7.  lam := lambda lambdaS/lambda_c(t), " <>
     "lambda_c = u_2(t)/kappa_p (C1 label 2), model u^5 - u^4 + lam = 0, lambdaS = 256/3125.  theta := log(lam/lambda) = log(lambdaS/lambda_c) is CONSTANT along the fibre " <>
     "(d theta = 0; Cauchy bounds trivial).  The true arm roots v_i = f_i/b1 are labelled by the model roots u_i (certified localisation); phi_i := Log(v_i/u_i) (principal), " <>
     "Phi_ij := phi_i - phi_j, Phi_gamma := sum_i c_i(gamma) phi_i (c_i: the coefficients of the corner form in dlog f_i, traceless).  EXACT: f_i/f_j = (u_i/u_j) e^{Phi_ij}; " <>
     "at the critical value v1 = v2, u1 = u2, Phi_12 = 0.  BOUNDS for all t >= tD and offsets o = L - 210 >= -4 (in fact for yh = delta^4/y <= e^{1/2}): |theta| <= Theta(delta), " <>
     "max_i |phi_i| <= PhiBar(y, delta), |Phi_ij| <= 2 PhiBar, |Phi_gamma| <= N(gamma) PhiBar with N(gamma) = sum_i |c_i(gamma)|.  y = |lambda| = |Lambda/kappa_p|, delta = e^{-t}.",
   "corner" -> "p7", "label" -> "2", "model" -> "A4: u^5 - u^4 + lam = 0, lambdaS = 256/3125, double root 4/5 (f1 = f2)", "tD" -> tD, "sD" -> sD,
   "range" -> <|"pointwise" -> {-4, Infinity}, "cauchy" -> {-4, Infinity}, "certifiedSet" -> "yh = delta^4/y <= e^{1/2}, i.e. o >= -4 - 1/(2t), for every t >= tD",
     "base" -> {-5, Infinity}, "levels" -> {206, Infinity}, "meaning" -> "offsets o = L - 210; the t-uniform lower end is o = -4 (L = 206, rate 0 there)"|>,
   "Theta" -> Function[{y, delta}, Evaluate[ThetaS[2] delta + c4 delta^2 + c6 delta^3]],
   "ThetaSharp" -> Function[{y, delta}, Evaluate[Theta2S[4] delta^2 + Lookup[Theta2S, 6, 0] delta^3]], "thetaFirstCorrection" -> (5/4) Qv[7],
   "thetaBound" -> ThetaD,
   "PhiBar" -> Function[{y, delta}, Evaluate[p0 delta + p1 (delta^4/y)^(1/4) + p2 delta (delta^4/y)^(1/2) + p3 delta^3 (delta^4/y)^(3/4)]],
   "PhiBarCoefficients" -> <|"delta" -> p0, "yh^(1/4)" -> p1, "delta yh^(1/2)" -> p2, "delta^3 yh^(3/4)" -> p3, "yh" -> "delta^4/y"|>,
   "handover" -> "the chart reaches L = 206 (o = -4) t-uniformly; its rate at level L is min((L - 206)/4, 1); with the E6&E7 chart (a4d NUM: rate 208 - L near 208) the best split is about 207.6 (rate 0.4): the overlap 206 -> 210 exists on (206, 208) if the E6&E7 chart is certified there",
   "phiBound" -> PhiLow, "phiBoundAt206" -> PhiAt1, "PhiPairBar" -> "2 PhiBar (for Phi_ij)",
   "rates" -> "PhiBar: delta (own rate 1); yh^{1/4} = e^{-(L - 206) t/4} (rate (L - 206)/4); delta yh^{1/2} (rate 1 + (L - 206)/2); delta^3 yh^{3/4} (rate 3 + 3 (L - 206)/4). Theta: rate 1.",
   "validity" -> Association[Table[v[[1]] -> <|"lowerEnd" -> v[[2]], "upperEnd" -> v[[3]], "threshold" -> v[[4]]|>, {v, validity}]],
   "lowerBounds" -> <|"phiAt206" -> phiLo1, "meaning" -> "max_i |phi_i| >= phiAt206 at L = 206 for every t >= tD (Vieta e_2); -> oo for every fixed L < 206"|>,
   "cauchyRadius" -> 1/2,
   "cauchyNote" -> "theta is constant along the fibre: all its derivatives vanish.  Phi_gamma is holomorphic in ell on discs of radius 1/2 avoiding the lifts of log lambda_c: |d^k Phi_gamma/d ell^k| <= k! 2^k N(gamma) PhiBar(y e^{-1/2}, delta) for o >= -4.  Near lambda_c only |Phi| is used (Phi_gamma has a square-root branch point there; Phi_12^2 and phi_1 + phi_2 are holomorphic).",
   "critical" -> <|"lamDisc" -> rLam, "pairCircle" -> RCc, "Kb" -> Kb, "PhiCritK" -> PhiCritK, "DeltaMin" -> DeltaMin|>,
   "regimes" -> <|"ML" -> <|"coef" -> coefML, "u" -> {rhoML, Rcut}|>, "MH" -> <|"K" -> KMH, "u" -> {Rcut, RT}|>, "top" -> <|"K" -> KT, "u" -> {RT, Infinity}|>,
     "bottom" -> <|"lam" -> {0, yB}, "RX" -> RX, "Ral" -> Ral, "Kal" -> Kal, "Kbe" -> Kbe, "Kga" -> Kga, "wBar" -> wBar|>|>,
   "arm" -> <|"A" -> AD, "ALo" -> ALo, "B" -> BD, "C" -> CD, "H" -> HD, "lH" -> lH, "Z" -> ZD, "XB" -> XB|>,
   "base" -> <|"radii" -> radB, "KT" -> KT0, "KU" -> KU, "nU" -> nU, "lipschitz" -> baseLip, "region" -> "|lambda| >= s^10 (o >= -5)"|>,
   "scripts" -> <|"sha256" -> scriptsSha, "inputs" -> pinned|>, "status" -> "CERTIFIED-LOCAL",
   "hypotheses" -> "C1 (LR8C1, UNCONDITIONAL given I1-I4): u_2(t) in D_2(t) for t >= 5, the fixed point of the p7 wall map with the top double root; the Levi forms and the group data (inputs pinned)."|>;
If[mode === "full" && nFail == 0,
  Global`pkgPut[dataOut, agentDir <> "/data/local-p7" <> If[tD == 8, "", "-t" <> ToString[tD]] <> ".m"];
  Print["  written data/local-p7", If[tD == 8, "", "-t" <> ToString[tD]], ".m  sha256 ", sha[agentDir <> "/data/local-p7" <> If[tD == 8, "", "-t" <> ToString[tD]] <> ".m"]]];
summaryExit[];
