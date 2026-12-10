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
(* d3a4-e.wls -- agent d3-a4 (E8 stage 3, WF4 lr8d4, D3 at the A4 corner p7), step E, ADDED ON RESUME (17 Oct 2026): the TOP DECAY of the
   Phi terms and the model density off the critical value.  These are the two items of the located bound (E7 lr7d5/w5-loc F3, F4; LR8/a4d O4)
   that |theta| <= Theta, max_i |phi_i| <= PhiBar, the Cauchy bounds and the tails do not give: on the last run of B_p7 (to Re ell = +oo) the
   by-parts step needs a bound on |Phi_gamma| that DECAYS as y -> oo, and PhiBar does not decay (it cannot: phi_i -> c = (1/5) Log(1 + eta), a
   common shift of all five roots; it cancels in every traceless combination).  EXACT RATIONAL ARITHMETIC in every decision.
   Input (read only, pinned): data/local-p7.m = the file of record of d3a4-b.wls tD = 8 (sha256 1fc59089...): the arm constants A, B, C, lH
   (|al2| <= A delta, |al3| <= B delta^3, |al4| <= C delta^6, |Log(1 + eta)| <= lH delta), thetaBound, the top SR constant KT (model roots with
   |u| >= RT = 8 carry one true root in |v - u| < KT delta |u|), all certified there for every t >= tD on the certified set {yh <= e^{1/2}}.
   E1  exact identities: the SHIFTED model mt(v) := v^5 - E v^4 + E^5 lam (E = e^c) equals E^5 m_lam(v/E), so its roots are E u_i; if
       1 + eta = E^5 then P(v) - mt(v) = (E - 1) v^4 + al2 v^3 - al3 v^2 + al4 v (the lam (1 + eta) terms cancel); w(u) - 1/5 = -1/(25 (u - 4/5));
       m_lam(u (1 + r)) = u r q, q = u^3 [(5u - 4) + (10u - 6) r + (10u - 4) r^2 + (5u - 1) r^3 + u r^4].
   E2  THE TOP CERTIFICATE: for every t >= tD and every lambda with y = |lambda| >= Y0 = 32, each model root u carries exactly one true root v in
       |v - E u| < kappa |E u|, kappa = Kc delta/|u|, c := (1/5) Log(1 + eta).  Rouche against mt; the condition is monotone in 1/|u| and delta
       (coefficient signs checked) and is checked at (1/R0, deltaD).
   E3  these are the chart's roots (open-closed argument on the connected set {y >= Y0}, anchored where all |u| >= 8 by d3a4-b's top SR disc).
   E4  the bound: phi_i = c + Log(1 + r_i), |phi_i - c| <= Ktop delta y^{-1/5} =: PhiTop(y, delta) for y >= Y0; for every traceless gamma
       |Phi_gamma| <= N(gamma) PhiTop, |Phi_ij| <= 2 PhiTop.  Rate 1 + (L - 210)/5 at level L (the A4 top order 1/5).
   E5  the model density: |w_i - 1/5| = 1/(25 |u_i - 4/5|) exactly; for |lam - lamS| >= 1/400 it is <= 400/419; for |lam - lamS| = |mu| <= 1/400
       the pair has |w - 1/5| <= khi^{1/2}/(25 |mu|^{1/2}) and the other three <= 2/5.  For traceless gamma the corner-form density is
       sum_i c_i w_i = sum_i c_i (w_i - 1/5).
   E6  controls; E7 the data file data/local-p7-top.m (a supplement; the file of record data/local-p7.m is not changed). *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a4-lib.wl"];
Print["d3a4-e.wls   ", DateString[], "   folder ", dDir];
zeroQ[e_] := Simplify[Together[Expand[e]]] === 0;
locFile = agentDir <> "/data/local-p7.m";
locPin = "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88";

(* ================================================================ E0 ================================================================ *)
section["E0  inputs"];
chk["E0: data/local-p7.m (the file of record of d3a4-b.wls tD = 8) has the pinned sha256 " <> StringTake[locPin, 8], sha[locFile] === locPin];
loc = Global`pkgGet[locFile];
AD = loc["arm"]["A"]; BD = loc["arm"]["B"]; CD = loc["arm"]["C"]; lH = loc["arm"]["lH"];
ThD = loc["thetaBound"]; KT = loc["regimes"]["top"]["K"]; RT = loc["regimes"]["top"]["u"][[1]];
sD = loc["sD"]; dD = sD^2; tD = loc["tD"]; phiB = loc["phiBound"];
Print["  A = ", N[AD, 10], ", B = ", N[BD, 10], ", C = ", N[CD, 10], ", lH = ", N[lH, 10], ", thetaBound = ", sci[ThD], ", KT = ", N[KT, 8], ", RT = ", RT,
  ", sD = ", sD, ", phiBound = ", N[phiB, 8]];
chk["E0: the inputs are exact positive rationals; tD = 8, sD = 229/12500 (>= e^{-4}, certified in d3a4-b B0), RT = 8, status CERTIFIED-LOCAL, phiBound < 1/2",
  AllTrue[{AD, BD, CD, lH, ThD, KT, phiB}, (Element[#, Rationals] && # > 0) &] && tD == 8 && sD == 229/12500 && RT == 8 &&
   loc["status"] === "CERTIFIED-LOCAL" && phiB < 1/2];

(* ================================================================ E1 ================================================================ *)
section["E1  exact identities"];
Module[{v, ee, lam, u, a, b, cc, r, mt, P},
  mt = v^5 - ee v^4 + ee^5 lam;
  chk["E1: mt(v) := v^5 - E v^4 + E^5 lam = E^5 m_lam(v/E): the roots of mt are E u_i, u_i the model roots at lam", zeroQ[mt - ee^5 mModel[v/ee, lam]]];
  ctrl["E1: with E^4 v^4 in place of E v^4 the identity fails (the shifted model must scale v by E)", ! zeroQ[(v^5 - ee^4 v^4 + ee^5 lam) - ee^5 mModel[v/ee, lam]]];
  P = v^5 - v^4 + a v^3 - b v^2 + cc v + lam ee^5;
  chk["E1: with lambda' = lam (1 + eta) and 1 + eta = E^5: P(v) - mt(v) = (E - 1) v^4 + al2 v^3 - al3 v^2 + al4 v (the lam (1 + eta) terms cancel exactly)",
   zeroQ[P - mt - ((ee - 1) v^4 + a v^3 - b v^2 + cc v)]];
  ctrl["E1: against the UNSHIFTED model m_lam the residual keeps the term lam eta = lam (E^5 - 1) (it does not cancel)",
   ! zeroQ[(P - mModel[v, lam]) - ((ee - 1) v^4 + a v^3 - b v^2 + cc v)] && zeroQ[(P - mModel[v, lam]) - (lam (ee^5 - 1) + a v^3 - b v^2 + cc v)]];
  chk["E1: on the model curve w(u) - 1/5 = -1/(25 (u - 4/5)) identically, so |w - 1/5| = 1/(25 |u - 4/5|) EXACTLY (w = dlog u/dlog lam)",
   zeroQ[wModel[u] - 1/5 + 1/(25 (u - 4/5))]];
  chk["E1: m_lam(u (1 + r)) = u r q, q = u^3 [(5u - 4) + (10u - 6) r + (10u - 4) r^2 + (5u - 1) r^3 + u r^4], when m_lam(u) = 0 (lam = u^4 - u^5; d3a4-a A4 with v - u = u r)",
   zeroQ[mModel[u (1 + r), u^4 - u^5] - u r u^3 ((5 u - 4) + (10 u - 6) r + (10 u - 4) r^2 + (5 u - 1) r^3 + u r^4)]]];

(* ================================================================ E2 ================================================================ *)
section["E2  the top certificate: Rouche against the shifted model"];
(* For a model root u at lam with |u| = R >= R0 (x := 1/R <= x0), E = e^c, v = E u (1 + r), |r| = kappa:
     |mt(v)| = |E|^5 |m_lam(u (1 + r))| >= |E|^5 kappa |u|^4 Brk(kappa, u),  Brk(k, u) = |5u - 4| - k|10u - 6| - k^2|10u - 4| - k^3|5u - 1| - k^4|u|
                                                                           >= |u| beta(k, x),  beta(k, x) = 5 - 4x - k(10 + 6x) - k^2(10 + 4x) - k^3(5 + x) - k^4;
     |P(v) - mt(v)| <= |E - 1| |v|^4 + A delta |v|^3 + B delta^3 |v|^2 + C delta^6 |v|,  |v| <= |E| |u| (1 + kappa);
   dividing by |E|^5 |u|^4 (|E|^{-1} <= e^{|c|}): Rouche holds if  kappa |u| beta > e^{|c|}|E - 1|(1 + k)^4 + e^{2|c|} A delta (1 + k)^3 x
   + e^{3|c|} B delta^3 (1 + k)^2 x^2 + e^{4|c|} C delta^6 (1 + k) x^3.  With kappa = Kc delta x (kappa |u| = Kc delta), |c| <= cB delta,
   |E - 1| <= cB delta/(1 - cB deltaD) =: upsC delta, e^{|c|} <= eC, after division by delta:  Kc beta(k, x) > G(k, x, delta). *)
Y0 = 32;
cB = rUp[lH/5];
eC = expHi[cB dD];
upsC = rUp[cB/(1 - cB dD)];
z0 = loPow[rDn[Y0 expLo[-ThD]], 1/5];
R0 = rDn[z0 - 1/5]; x0 = rUp[1/R0];
betaF[k_, x_] := 5 - 4 x - k (10 + 6 x) - k^2 (10 + 4 x) - k^3 (5 + x) - k^4;
GF[k_, x_, dl_] := eC upsC (1 + k)^4 + eC^2 AD (1 + k)^3 x + eC^3 BD dl^2 (1 + k)^2 x^2 + eC^4 CD dl^5 (1 + k) x^3;
Kc = rUp[(51/50) GF[0, x0, dD]/betaF[0, x0]];
Do[If[Kc betaF[Kc dD x0, x0] > GF[Kc dD x0, x0, dD], Break[]]; Kc = rUp[Kc 21/20], {30}];
k0 = Kc dD x0;
rouche0 = Kc betaF[k0, x0] - GF[k0, x0, dD];
Print["  Y0 = ", Y0, ";  |c| <= cB delta, cB = ", N[cB, 10], ";  z0 = ", N[z0, 12], " <= (Y0 e^{-Theta})^{1/5};  R0 = ", N[R0, 10], ", x0 = ", N[x0, 10]];
Print["  Kc = ", N[Kc, 10], " (kappa = Kc delta/|u|);  k0 = Kc deltaD x0 = ", sci[k0], ";  Kc beta(k0, x0) - G(k0, x0, deltaD) = ", N[rouche0, 8],
  ";  beta(2 k0, x0) = ", N[betaF[2 k0, x0], 8]];
chk["E2: z0 is a certified lower bound of (Y0 e^{-Theta})^{1/5} (z0^5 <= Y0 expLo[-Theta]) and R0 = z0 - 1/5 > 4/5: for y >= Y0 every model root at lam = lambda e^theta has |u| >= |lam|^{1/5} - 1/5 >= R0 (d3a4-c C1; |lam| >= y e^{-Theta})",
  z0^5 <= Y0 expLo[-ThD] && R0 > 4/5 && R0 <= z0 - 1/5];
chk["E2: monotonicity (exact coefficient signs): beta(k, x) - 5 has only negative coefficients (beta decreasing in k, x >= 0); G(k, x, dl) has only non-negative coefficients (non-decreasing); so the condition at (x0, deltaD, k0) implies it for all x <= x0, delta <= deltaD (kappa = Kc delta x <= k0)",
  Module[{kk, xx, dd}, AllTrue[CoefficientRules[Expand[betaF[kk, xx] - 5], {kk, xx}][[All, 2]], # < 0 &] &&
    AllTrue[CoefficientRules[Expand[GF[kk, xx, dd]], {kk, xx, dd}][[All, 2]], # >= 0 &]]];
chk["E2: Rouche against mt for every t >= tD, every lambda with y >= Y0 and every model root: Kc beta(k0, x0) > G(k0, x0, deltaD); beta(2 k0, x0) > 0 (mt has no other root within 2 kappa |E u|: the five discs are pairwise disjoint); k0 < 1/2.  So P has exactly one root in each disc |v - E u_i| < kappa_i |E u_i|",
  rouche0 > 0 && betaF[2 k0, x0] > 0 && k0 < 1/2];

(* ================================================================ E3 ================================================================ *)
section["E3  the labelling: these are the chart's roots"];
anchorM = upsC + eC Kc/RT;
Print["  anchor: |v' - u| <= |u| delta (upsC + eC Kc x) <= |u| delta ", N[anchorM, 8], " for |u| >= RT = 8, against the top SR disc radius KT delta |u| = ", N[KT, 8], " delta |u|"];
chk["E3: anchor -- where every model root has |u| >= RT = 8 (e.g. |lam| >= (8 + 1/5)^5; such lambda exist in {y >= Y0}), the root v' of E2 lies in d3a4-b's top SR disc |v - u| < KT delta |u|, which holds exactly one true root: v' is the chart's root of u.  (HAND, open-closed: on the connected set {y >= Y0} (no critical disc, no bottom regime there) both rules are continuous selections of the five distinct true roots, so they agree everywhere.)",
  anchorM < KT && (8 + 1/5)^5 expLo[-ThD] > Y0];

(* ================================================================ E4 ================================================================ *)
section["E4  the decaying bound PhiTop"];
eTh5 = expHi[ThD/5];
Ktop = rUp[Kc eTh5/((1 - k0) (1 - 1/(5 z0)))];
logCons = rUp[cB dD + Ups[k0]];
Print["  PhiTop(y, delta) = Ktop delta y^{-1/5},  Ktop = ", N[Ktop, 10], "  (valid for y >= ", Y0, ", every t >= tD);  |c| + Ups(k0) <= ", sci[logCons]];
chk["E4: phi_i = c + Log(1 + r_i) exactly (both are logarithms of v_i/u_i of modulus < 1/2: |phi_i| <= phiBound < 1/2 and |c| + |Log(1 + r_i)| <= cB deltaD + Ups(k0) < 1/2), so |phi_i - c| <= -log(1 - kappa_i) <= kappa_i/(1 - k0) <= Kc delta/(|u_i| (1 - k0))",
  logCons < 1/2 && phiB < 1/2];
chk["E4: 1/|u_i| <= e^{Theta/5} y^{-1/5}/(1 - 1/(5 z0)) for y >= Y0 (|u_i| >= z - 1/5 >= z (1 - 1/(5 z0)), z = |lam|^{1/5} >= (y e^{-Theta})^{1/5} >= z0); hence for every t >= tD, y >= Y0 and every i: |phi_i - c| <= PhiTop(y, delta) = Ktop delta y^{-1/5}; |Phi_ij| <= 2 PhiTop; |Phi_gamma| <= N(gamma) PhiTop for every traceless gamma (sum_i c_i = 0, so Phi_gamma = sum_i c_i (phi_i - c)).  PhiTop is non-decreasing in delta and decreasing in y (rate 1 + (L - 210)/5 at level L)",
  Ktop > 0 && 1 - 1/(5 z0) > 0 && eTh5 >= 1 && Element[Ktop, Rationals]];
chk["E4: the region y >= Y0 = 32 contains the last runs beyond L1 = 210 + 1/2 for every t >= 8 (e^{t/2} >= e^4 > 32): the last-run split of E7's w5-loc (iv) is available",
  expLo[4] > Y0];

(* ================================================================ E5 ================================================================ *)
section["E5  the model density off the critical value (corner-form densities for WF5)"];
r1 = 419/10000; khi = 32/25 + (16/5)/20 + 3/400 + 1/8000; khiHi = sqrtHi[khi];
chk["E5: for |lam - lamS| >= 1/400 every model root has |u - 4/5| >= r1 = 419/10000 (gHi(r1) <= 1/400 and gHi increasing; d3a4-b B4), so |w_i - 1/5| <= 1/(25 r1) = 400/419; for traceless gamma the corner-form density |sum_i c_i w_i| = |sum_i c_i (w_i - 1/5)| <= (400/419) N(gamma)",
  gHi[r1] <= 1/400 && 1/(25 r1) == 400/419];
chk["E5: for |lam - lamS| = |mu| <= 1/400: the pair (|d| < 1/20, d3a4-b B4) has |mu| = |hDev(d)| <= |d|^2 khi, so |w - 1/5| = 1/(25 |d|) <= (khi^{1/2}/25) |mu|^{-1/2} (integrable along every ray from lamS); the other three roots have |d| >= 1/10, so |w - 1/5| <= 2/5",
  khi > 0 && khiHi^2 >= khi && Expand[hDev[dd] - dd^2 (32/25 + (16/5) dd + 3 dd^2 + dd^3)] === 0 && 32/25 + (16/5)/20 + 3/20^2 + 1/20^3 == khi];
ctrl["E5: a density bound half as large (200/419) is FALSE: at the exact model root u = 17/20 (d = 1/20, lam = lamS - hDev(1/20), |lam - lamS| = hDev(1/20) >= 1/400) |w - 1/5| = 4/5 > 200/419",
  Module[{d = 1/20}, hDev[d] >= 1/400 && mModel[4/5 + d, lamStar - hDev[d]] == 0 && Abs[wModel[4/5 + d] - 1/5] == 4/5 && 4/5 > 200/419]];

(* ================================================================ E6 ================================================================ *)
section["E6  controls (must fail for the stated reason)"];
ctrl["E6: Kc halved: the Rouche condition FAILS at (x0, deltaD)", ! ((Kc/2) betaF[Kc dD x0/2, x0] > GF[Kc dD x0/2, x0, dD])];
(* the common shift dropped: against m_lam (d3a4-b's top certificate) the residual N(u) contains u (1 - u) eta, |N|/(delta |u|^2) <= (1 + x) H + ...;
   with the decaying radius kappa = Kc delta x, i.e. K = Kc x in d3a4-b's top condition, that condition fails already at x = 1/1000 *)
Module[{HD = loc["arm"]["H"], x = 1/1000, K, k},
  K = Kc x; k = K dD;
  ctrl["E6: the common shift dropped (Rouche against the UNSHIFTED model, d3a4-b's top condition with kappa = Kc delta/|u|): it FAILS at |u| = 1000, since K (5 - 4x - ..) < (1 + x) H there (no decay without c)",
   ! (K (5 - 4 x - k (10 + 6 x) - k^2 (10 + 4 x) - k^3 (5 + x) - k^4 - AD dD x^2 (3 + 3 k + k^2) - BD dD^3 x^3 (2 + k) - CD dD^6 x^4) >
       ((1 + x) HD + AD x^2 + BD dD^2 x^3 + CD dD^5 x^4))]];
Module[{z, R, x},
  z = loPow[rDn[(1/2) expLo[-ThD]], 1/5]; R = rDn[z - 1/5]; x = rUp[1/R];
  ctrl["E6: range end moved past: Y0 = 1/2 instead of 32 (below the method's limit Y0 ~ e^Theta ~ 1, where R0 -> 4/5 and beta(0, x0) -> 0): the same construction gives R0 < 4/5 and beta(0, x0) < 0, so no Kc satisfies the condition",
   R < 4/5 && betaF[0, x] < 0]];
ctrl["E6: the anchor needs d3a4-b's top SR radius: with KT/2 the containment of E3 FAILS (upsC + eC Kc/8 >= KT/2)", ! (anchorM < KT/2)];

(* ================================================================ E7 ================================================================ *)
section["E7  the data file data/local-p7-top.m"];
scriptsSha = <|"d3a4-lib.wl" -> sha[dDir <> "/d3a4-lib.wl"], "d3a4-e.wls" -> sha[dDir <> "/d3a4-e.wls"]|>;
dataTop = <|
   "note" -> "agent d3-a4 (E8 stage 3, WF4 lr8d4, D3 at p7), d3a4-e.wls (added on resume, 17 Oct 2026): SUPPLEMENT to data/local-p7.m (sha256 " <>
     locPin <> ", not changed).  THE TOP DECAY: for every t >= tD and every lambda with y = |lambda| >= Y0 = 32, with the common shift " <>
     "c := (1/5) Log(1 + eta) (lambda' = lam (1 + eta) = -bf, |c| <= cB delta): |phi_i - c| <= PhiTop(y, delta) = Ktop delta y^(-1/5) for every arm root i " <>
     "(phi_i = Log(v_i/u_i) of the chart of data/local-p7.m), hence |Phi_ij| <= 2 PhiTop and |Phi_gamma| <= N(gamma) PhiTop for every TRACELESS " <>
     "gamma (sum_i c_i(gamma) = 0; the corner form at p7 is traceless).  max_i |phi_i| itself does NOT decay (phi_i -> c).  THE MODEL DENSITY: " <>
     "w = dlog u/dlog lam, |w_i - 1/5| = 1/(25 |u_i - 4/5|) exactly; for |lam - lamS| >= 1/400, |w_i - 1/5| <= 400/419; for |lam - lamS| = |mu| <= 1/400 " <>
     "the pair has |w - 1/5| <= densityPairCoef |mu|^(-1/2), the other three roots <= 2/5; for traceless gamma the corner-form density is " <>
     "sum_i c_i (w_i - 1/5) (top: d3a4-c C1 Dtop).  y = |Lambda/kappa_p|, delta = e^{-t}.",
   "corner" -> "p7", "label" -> "2", "tD" -> tD, "sD" -> sD, "Y0" -> Y0,
   "range" -> <|"y" -> {Y0, Infinity}, "meaning" -> "y = |lambda| >= 32, i.e. offsets o = L - 210 >= log(32)/t (o >= 0.4332 at t = 8); it contains every level >= 210 + 1/2 for every t >= 8"|>,
   "PhiTop" -> Function[{y, delta}, Evaluate[Ktop delta y^(-1/5)]], "Ktop" -> Ktop, "Kc" -> Kc,
   "commonShift" -> <|"c" -> "(1/5) Log(1 + eta), 1 + eta = lambda'/lam = -bf/lam", "cB" -> cB, "bound" -> "|c| <= cB delta"|>,
   "rates" -> "PhiTop = Ktop e^{-(1 + o/5) t}: rate 1 + (L - 210)/5 at level L >= 210 + log(32)/t (the A4 top order 1/5)",
   "density" -> <|"identity" -> "w - 1/5 = -1/(25 (u - 4/5))", "offCritical" -> 400/419, "offCriticalRegion" -> "|lam - lamS| >= 1/400",
     "nearCriticalPairCoef" -> rUp[khiHi/25], "nearCriticalOthers" -> 2/5, "top" -> "|w - 1/5| <= 1/(25 (|lam|^(1/5) - 1)) for |lam| > 1 (d3a4-c C1)"|>,
   "validity" -> <|"Rouche: Kc beta(k0, x0) - G(k0, x0, deltaD)" -> <|"value" -> rouche0, "threshold" -> "> 0"|>,
     "beta(2 k0, x0) (disjoint discs)" -> <|"value" -> betaF[2 k0, x0], "threshold" -> "> 0"|>, "k0 = max kappa" -> <|"value" -> k0, "threshold" -> 1/2|>,
     "anchor upsC + eC Kc/8 vs KT" -> <|"value" -> anchorM, "threshold" -> KT|>, "principal logs |c| + Ups(k0)" -> <|"value" -> logCons, "threshold" -> 1/2|>,
     "R0 (min |u| for y >= Y0)" -> <|"value" -> R0, "threshold" -> "> 4/5"|>|>,
   "scripts" -> <|"sha256" -> scriptsSha, "inputs" -> <|"data/local-p7.m" -> locPin|>|>, "status" -> "CERTIFIED-LOCAL",
   "hypotheses" -> "the certified statements of data/local-p7.m (d3a4-b.wls tD = 8): the arm constants on the certified set, thetaBound, the top SR certificate; through it C1 (LR8C1) and the Levi forms."|>;
If[nFail == 0,
  Global`pkgPut[dataTop, agentDir <> "/data/local-p7-top.m"];
  Print["  written data/local-p7-top.m  sha256 ", sha[agentDir <> "/data/local-p7-top.m"]]];
summaryExit[];
