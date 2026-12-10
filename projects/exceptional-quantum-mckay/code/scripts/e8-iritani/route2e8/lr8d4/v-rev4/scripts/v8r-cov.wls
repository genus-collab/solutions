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
(* v8r-cov.wls -- agent v-rev4 (lr8d4 = E8 workflow 4, final adversarial review), 17 Oct 2026.
   REVIEW ITEM (2): an INDEPENDENT EXACT re-derivation of the coverage, the band 203 -> 206, the handovers and the windows S_0 .. S_6 of
   d3-asm, read DIRECTLY from the chart agents' data files of record (byte copies in v-rev4/copies, pinned by sha256) and the corner table
   (not from d3-asm's normalised table and not with d3-asm's code), and compared with every number d3-asm states (REPORT sections 0, 3, 6,
   and its record data/d8asm-a.m).  Exact rational arithmetic; e^x only through exact rational enclosures (Taylor with remainder, squaring);
   no floating-point number enters a decision.  Every check has a control that must fail.  Writes data/v8r-cov.m in this role's folder. *)
$HistoryLength = 0;
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
vDir = StringReplace[Global`pkgParentDirectory[myDir], "\\" -> "/"] <> "/";
cp = vDir <> "copies/";
proj = (Global`pkgVProj <> "/");
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; t00 = AbsoluteTime[];
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - t00, 0.1], " s]"]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nf[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", NumericQ[x], ToString[NumberForm[N[x, 12], {12, 6}]], True, ToString[x]];
iv[{a_, b_}] := "[" <> ToString[InputForm[a]] <> " (" <> nf[a] <> "), " <> ToString[InputForm[b]] <> " (" <> nf[b] <> ")]";
Print["v8r-cov.wls  ", DateString[], "  ", $Version];
Print["  sha256 of this script ", sha[ExpandFileName[First[$ScriptCommandLine]]]];

(* ---------- exact enclosures of e^x for rational x ---------- *)
rnd[x_, d_ : 60] := {Floor[x 10^d]/10^d, Ceiling[x 10^d]/10^d};
expEnc[x_?(# >= 0 &)] := Module[{m = Max[0, Ceiling[Log[2, Max[x, 1]]] + 1], y, s, n = 45, lo, hi},
   y = x/2^m; s = Sum[y^j/j!, {j, 0, n}];
   lo = rnd[s][[1]]; hi = rnd[s + 3 y^(n + 1)/(n + 1)!][[2]];
   Do[lo = rnd[lo^2][[1]]; hi = rnd[hi^2][[2]], {m}]; {lo, hi}];
expEnc[x_?(# < 0 &)] := Module[{e = expEnc[-x]}, {rnd[1/e[[2]]][[1]], rnd[1/e[[1]]][[2]]}];
expLE[x_, c_] := expEnc[x][[2]] <= c;          (* certified e^x <= c *)
expGT[x_, c_] := expEnc[x][[1]] > c;           (* certified e^x > c *)

(* ---------- inputs: the data files of record (pins = the agents' REPORT/SHA256SUMS values) and the corner table ---------- *)
section["V0  inputs (byte copies of the data files of record; the corner table on P)"];
pins = <|
   "C" -> {"d3-node/data/local-C.m", "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a"},
   "base" -> {"d3-node/data/local-base.m", "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8"},
   "C16" -> {"d3-node/data/local-C-t8-c1o16-c2-1o16.m", "f97c11cb8be9e96e9149c5d0452152ca7e1c527ec2040179a08c5852fc6fb3e1"},
   "E2E1" -> {"d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   "p1" -> {"d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   "p8" -> {"d3-cub/data/local-p8.m", "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b"},
   "E4E5" -> {"d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   "E5E6" -> {"d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "E6E7" -> {"d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "E6E7supp" -> {"d3-a3/data/local-E6E7-supp.m", "eddddeb146bc1179abc08c4c1dac0f6e5041826ec7588373cb865f674c10d434"},
   "p7" -> {"d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "asm" -> {"d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"}|>;
cornersFile = {proj <> "work/route2e8/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"};
shaNow = Association[KeyValueMap[#1 -> sha[cp <> #2[[1]]] &, pins]];
chk["V0: the 12 files read (11 chart files of record + d3-asm's record d8asm-a.m) have the sha256 of their agents", AllTrue[Keys[pins], shaNow[#] === pins[#][[2]] &]];
chk["V0: the corner table has its pin 05571af1", sha[cornersFile[[1]]] === cornersFile[[2]]];
d = Association[KeyValueMap[#1 -> Global`pkgGet[cp <> #2[[1]]] &, pins]];
ct = Global`pkgGet[cornersFile[[1]]]; cor = ct["corners"]; dd = ct["conventions"]["d"];
chk["V0: every chart file is CERTIFIED-LOCAL (the supplement: CERTIFIED-LOCAL (supplement)); none PENDING-STANAGE",
  AllTrue[{"C", "base", "C16", "E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7"}, d[#]["status"] === "CERTIFIED-LOCAL" &] &&
   d["E6E7supp"]["status"] === "CERTIFIED-LOCAL (supplement)"];
ctrl["V0: the pin test is not vacuous (a hash with its last digit changed is rejected)", StringDrop[pins["E5E6"][[2]], -1] <> "1" =!= shaNow["E5E6"]];

(* ---------- V1 levels from the corner table ---------- *)
section["V1  corner levels from the corner table: L_p = 199 + delta-degree of M_p = kappa_C/kappa_p (|Q_k| = delta^{d_k})"];
degQ[m_] := Module[{e = Exponent[m, Qv[#]] & /@ Range[8]}, e . dd];
cname = <|"E2E1" -> "E2&E1", "p1" -> "p1", "p8" -> "p8", "E4E5" -> "E4&E5", "E5E6" -> "E5&E6", "E6E7" -> "E6&E7", "p7" -> "p7"|>;
Lp = Association[(# -> cor[cname[#]]["level"]) & /@ Keys[cname]];
Mp = Association[(# -> 1/cor[cname[#]]["kappaOverKappaC"]) & /@ Keys[cname]];
Print["  levels ", Lp, ";  M_p ", Mp];
chk["V1: the stored level of every isolated corner is 199 + the delta-degree of M_p = 1/kappaOverKappaC (E2&E1 200, p1 204, p8 202, E4&E5 201, E5&E6 203, E6&E7 206, p7 210)",
  AllTrue[Keys[cname], Lp[#] === 199 + degQ[Mp[#]] &] && Values[Lp] === {200, 204, 202, 201, 203, 206, 210} && cor["C-"]["level"] === 199 === cor["C+"]["level"]];
armOf = Association[(# -> cor[cname[#]]["arm"]) & /@ Keys[cname]];
Print["  arms ", armOf];
chk["V1: arms: E2&E1, p1 on the cubic arm {2,1}; E4&E5, E5&E6, E6&E7, p7 on the quintic arm {4,5,6,7}; p8 on the quadratic arm {8}",
  armOf["E2E1"] === {2, 1} && armOf["p1"] === {2, 1} && armOf["p8"] === {8} && AllTrue[{"E4E5", "E5E6", "E6E7", "p7"}, armOf[#] === {4, 5, 6, 7} &]];
ctrl["V1: a wrong scale is detected (Q4 Q5 for E5&E6 would give level 202)", 199 + degQ[Qv[4] Qv[5]] =!= Lp["E5E6"]];

(* ---------- V2 the offsets, read from each agent's own fields ---------- *)
section["V2  the offset ranges as each agent stores them (pointwise R~, usable R = with Cauchy bounds of radius 1/2)"];
inf = Infinity;
off = <||>;
off["E2E1S"] = {d["E2E1"]["rangeWidened"], d["E2E1"]["range"]};
off["E2E1X"] = {d["E2E1"]["tierX"]["rangeWidened"], d["E2E1"]["tierX"]["range"]};
off["p1S"] = {d["p1"]["rangeWidened"], d["p1"]["range"]};
off["p8S"] = {d["p8"]["rangeWidened"], d["p8"]["range"]};
off["p8X"] = {d["p8"]["tierX"]["rangeWidened"], d["p8"]["tierX"]["range"]};
off["E4E5X"] = {d["E4E5"]["rangeWidened"], d["E4E5"]["range"]};
off["E4E5S"] = {d["E4E5"]["rangeSWidened"], d["E4E5"]["rangeS"]};
off["E5E6X"] = {d["E5E6"]["rangeWidened"], d["E5E6"]["range"]};
off["E5E6S"] = {d["E5E6"]["rangeSWidened"], d["E5E6"]["rangeS"]};
off["E6E7X"] = {d["E6E7"]["range"]["pointwise"], d["E6E7"]["range"]["cauchy"]};
off["E6E7S"] = {d["E6E7"]["rangeS"]["pointwise"], d["E6E7"]["rangeS"]["cauchy"]};
supEndS = d["E6E7supp"]["refined"]["tierS"]["end"]; supEndX = d["E6E7supp"]["refined"]["tierX"]["end"];
off["E6E7Sref"] = {{-2, supEndS}, {-2 + 1/16, supEndS - 1/16}};    (* the supplement's refinedNote: Cauchy range [-2 + 1/16, end - 1/16] *)
off["p7"] = {d["p7"]["range"]["pointwise"], d["p7"]["range"]["cauchy"]};
off["node"] = {{-inf, d["C"]["range"]["offsetMax"]}, {-inf, d["C"]["range"]["offsetMaxCauchy"]}};
off["nodeWide"] = {{-inf, d["C"]["wide"]["offsetMax"]}, {-inf, d["C"]["wide"]["offsetMaxCauchy"]}};
off["node16"] = {{-inf, d["C16"]["range"]["offsetMax"]}, {-inf, d["C16"]["range"]["offsetMaxCauchy"]}};
upFrom = d["base"]["upperRoot"]["offsetFrom"]; upFromDer = d["base"]["upperRoot"]["offsetFromDerivative"];
tierCorner = <|"E2E1S" -> "E2E1", "E2E1X" -> "E2E1", "p1S" -> "p1", "p8S" -> "p8", "p8X" -> "p8", "E4E5X" -> "E4E5", "E4E5S" -> "E4E5",
   "E5E6X" -> "E5E6", "E5E6S" -> "E5E6", "E6E7X" -> "E6E7", "E6E7S" -> "E6E7", "E6E7Sref" -> "E6E7", "p7" -> "p7"|>;
Do[Print["  ", StringPadRight[k, 9], " pointwise ", iv[off[k][[1]]], "   usable ", iv[off[k][[2]]]], {k, Keys[off]}];
Print["  upper root from offset ", upFrom, ", its derivative bound from ", upFromDer, ";  supplement: Tier X end ", supEndX, ", Tier S end ", supEndS];
exactQ[x_] := MatchQ[x, _Integer | _Rational | Infinity | -Infinity];
chk["V2: every offset is an exact rational or +-Infinity", AllTrue[Flatten[Values[off]], exactQ] && exactQ[upFrom] && exactQ[upFromDer]];
shrinkOK[{pt_, us_}, m_] := And[If[pt[[1]] === -inf, us[[1]] === -inf, us[[1]] === pt[[1]] + m], If[pt[[2]] === inf, us[[2]] === inf, us[[2]] === pt[[2]] - m]];
k16 = Complement[Keys[off], {"p7", "E6E7Sref"}];
chk["V2: every usable range is its pointwise range shrunk by exactly 1/16 = 1/(2 t_D) at each finite end (" <> ToString[Length[k16]] <> " chart-tiers incl. the node chart and its variants)",
  AllTrue[k16, shrinkOK[off[#], 1/16] &]];
chk["V2: p7: pointwise = usable = [-4, oo) (theta constant; certified set yh <= e^{1/2})", off["p7"] === {{-4, inf}, {-4, inf}}];
chk["V2: the supplement's refined Tier X end equals the record's 115/64; its refined Tier S end 1549/1024 lies beyond the record's 3/2",
  supEndX === off["E6E7X"][[1, 2]] === 115/64 && supEndS === 1549/1024 && supEndS > off["E6E7S"][[1, 2]]];
ctrl["V2: the shrink test is not vacuous (with a margin of 1/32 it fails)", ! AllTrue[k16, shrinkOK[off[#], 1/32] &]];

(* ---------- V3 level intervals and comparison with d3-asm's table (REPORT 3.1) ---------- *)
section["V3  absolute level intervals L = L_p + offset; comparison with d3-asm REPORT 3.1 and A5"];
Lof[k_] := Which[StringStartsQ[k, "node"], 199, True, Lp[tierCorner[k]]];
addL[{a_, b_}, L_] := {If[a === -inf, -inf, L + a], If[b === inf, inf, L + b]};
lev = Association[(# -> {addL[off[#][[1]], Lof[#]], addL[off[#][[2]], Lof[#]]}) & /@ Keys[off]];
Do[Print["  ", StringPadRight[k, 9], " pointwise ", iv[lev[k][[1]]], "   usable ", iv[lev[k][[2]]]], {k, Keys[lev]}];
asmUs = <|"node" -> {-inf, 199 + 7/12}, "nodeWide" -> {-inf, 799/4}, "E2E1S" -> {797/4, 3227/16}, "E2E1X" -> {12747/64, 12915/64},
   "p1S" -> {12807/64, inf}, "p8S" -> {797/4, inf}, "p8X" -> {12747/64, inf}, "E4E5S" -> {12757/64, 12907/64}, "E4E5X" -> {6373/32, 6459/32},
   "E5E6S" -> {6437/32, 6513/32}, "E5E6X" -> {12873/64, 13037/64}, "E6E7S" -> {3265/16, 3319/16}, "E6E7Sref" -> {3265/16, 206 + 1485/1024},
   "E6E7X" -> {3265/16, 13295/64}, "p7" -> {206, inf}|>;
asmPt = <|"node" -> {-inf, 199 + 31/48}, "nodeWide" -> {-inf, 3197/16}, "E2E1S" -> {3187/16, 807/4}, "E2E1X" -> {12743/64, 12919/64},
   "p1S" -> {12803/64, inf}, "p8S" -> {3187/16, inf}, "p8X" -> {12743/64, inf}, "E4E5S" -> {12753/64, 12911/64}, "E4E5X" -> {6371/32, 6461/32},
   "E5E6S" -> {6435/32, 6515/32}, "E5E6X" -> {12869/64, 13041/64}, "E6E7S" -> {204, 415/2}, "E6E7Sref" -> {204, 206 + 1549/1024},
   "E6E7X" -> {204, 13299/64}, "p7" -> {206, inf}|>;
badUs = Select[Keys[asmUs], lev[#][[2]] =!= asmUs[#] &]; badPt = Select[Keys[asmPt], lev[#][[1]] =!= asmPt[#] &];
chk["V3: d3-asm's usable level intervals (REPORT 3.1 / A5) are exactly those of the chart files (15 chart-tiers)" <> If[badUs === {}, "", " MISMATCH " <> ToString[badUs]], badUs === {}];
chk["V3: d3-asm's pointwise level intervals are exactly those of the chart files (15 chart-tiers)" <> If[badPt === {}, "", " MISMATCH " <> ToString[badPt]], badPt === {}];
chk["V3: the upper root holds from level 199 + 3/32 = 6371/32, its derivative bound from 199 + 17/96 = 19121/96 (as d3-asm A5)",
  199 + upFrom === 6371/32 && 199 + upFromDer === 19121/96];
chk["V3: the wider-sheet node variant (c1 = 1/16) has the same offsets as the main node chart", off["node16"] === off["node"]];
ctrl["V3: the comparison is not vacuous (d3-a4's quoted E6&E7 end 207.797 is the POINTWISE, not the usable end)", lev["E6E7X"][[2, 2]] =!= 13299/64 && lev["E6E7X"][[1, 2]] === 13299/64];

(* ---------- V4 coverage of the arms (fixed ranges), exact interval unions ---------- *)
section["V4  coverage of each arm by the usable (fixed) ranges, from the bottom of the arm upwards"];
gaps[ivs_List, from_] := Module[{s = SortBy[ivs, First], cur = from, g = {}},
   Do[If[iv0[[1]] > cur, AppendTo[g, {cur, iv0[[1]]}]]; cur = Max[cur, iv0[[2]]], {iv0, s}];
   If[cur =!= inf, AppendTo[g, {cur, inf}]]; g];
meet[a_, b_] := {Max[a[[1]], b[[1]]], Min[a[[2]], b[[2]]]};
us[k_] := lev[k][[2]]; pt[k_] := lev[k][[1]];
cubS = gaps[{us["E2E1S"], us["p1S"]}, us["E2E1S"][[1]]]; cubX = gaps[{us["E2E1X"], us["p1S"]}, us["E2E1X"][[1]]];
quaS = gaps[{us["p8S"]}, us["p8S"][[1]]]; quaX = gaps[{us["p8X"]}, us["p8X"][[1]]];
quiS = gaps[{us["E4E5S"], us["E5E6S"], us["E6E7S"], us["p7"]}, us["E4E5S"][[1]]];
quiX = gaps[{us["E4E5X"], us["E5E6X"], us["E6E7X"], us["p7"]}, us["E4E5X"][[1]]];
quiPt = gaps[{pt["E4E5X"], pt["E5E6X"], pt["E6E7X"], pt["p7"]}, pt["E4E5X"][[1]]];
Print["  cubic S gaps ", cubS, ", X gaps ", cubX, ";  quadratic S ", quaS, ", X ", quaX];
Print["  quintic gaps: S ", iv /@ quiS, ";  X ", iv /@ quiX, ";  pointwise (X) ", iv /@ quiPt];
chk["V4: the cubic arm is covered without gap from 797/4 = 199.25 (S) and 12747/64 = 199.171875 (X) to +oo", cubS === {} && cubX === {} && us["E2E1S"][[1]] === 797/4 && us["E2E1X"][[1]] === 12747/64];
chk["V4: the quadratic arm (p8 alone) is covered from 199.25 (S) / 199.171875 (X) to +oo", quaS === {} && quaX === {}];
chk["V4 (THE BAND, fixed ranges): the quintic arm has EXACTLY ONE uncovered interval: (6513/32, 3265/16) = (203.53125, 204.0625) Tier S; (13037/64, 3265/16) = (203.703125, 204.0625) Tier X usable; (13041/64, 204) = (203.765625, 204) pointwise -- as d3-asm states",
  quiS === {{6513/32, 3265/16}} && quiX === {{13037/64, 3265/16}} && quiPt === {{13041/64, 204}}];
ovC = {meet[us["E2E1S"], us["p1S"]], meet[us["E2E1X"], us["p1S"]]};
ovQ1 = {meet[us["E4E5X"], us["E5E6X"]], meet[us["E4E5S"], us["E5E6S"]]};
ovQ3 = {meet[us["E6E7X"], us["p7"]], meet[us["E6E7S"], us["p7"]], meet[pt["E6E7X"], pt["p7"]]};
Print["  overlaps: cubic E2E1->p1 ", iv /@ ovC, ";  E4E5->E5E6 ", iv /@ ovQ1, ";  E6E7->p7 ", iv /@ ovQ3];
chk["V4: overlaps as d3-asm: E2&E1 -> p1 [12807/64, 3227/16] (S), [12807/64, 12915/64] (X); E4&E5 -> E5&E6 [12873/64, 6459/32] (X), [6437/32, 12907/64] (S); E6&E7 -> p7 [206, 13295/64] (X usable), [206, 3319/16] (S usable), [206, 13299/64] (pointwise)",
  ovC === {{12807/64, 3227/16}, {12807/64, 12915/64}} && ovQ1 === {{12873/64, 6459/32}, {6437/32, 12907/64}} &&
   ovQ3 === {{206, 13295/64}, {206, 3319/16}, {206, 13299/64}}];
chk["V4: the E6&E7 -> p7 usable overlap has positive length (the 206 -> 210 handover exists); its usable end is 206 + 111/64 = 207.734375, not the pointwise 207.796875 quoted by d3-a4",
  ovQ3[[1, 2]] - ovQ3[[1, 1]] > 0 && ovQ3[[1, 2]] === 206 + 111/64 && ovQ3[[3, 2]] === 13299/64];
ctrl["V4: the gap test is not vacuous: a fictitious E6&E7 chart usable from 203 + 1/2 closes the quintic gap",
  gaps[{us["E4E5X"], us["E5E6X"], {203 + 1/2, us["E6E7X"][[2]]}, us["p7"]}, us["E4E5X"][[1]]] === {}];
ctrl["V4: a gap is detected where there is one (p7 starting at 208 leaves (207.734375, 208) uncovered)",
  gaps[{us["E4E5X"], us["E5E6X"], us["E6E7X"], {208, inf}}, us["E4E5X"][[1]]] === {{13037/64, 3265/16}, {13295/64, 208}}];

(* ---------- V5 the threshold forms at the band (exact; every t >= 8) ---------- *)
section["V5  the threshold forms at the band: E5&E6 upper (X = delta |lambda_E5E6| <= K), E6&E7 lower (yh = delta^2/|lambda_E6E7| <= K')"];
te = d["E5E6"]["thresholdEnds"];
upE56 = Select[Values[te], StringStartsQ[#["side"], "upper"] &];
Print["  E5&E6 upper threshold entries {K, r, largestK}: ", {#["K"], #["cauchyRadius"], #["largestK"]} & /@ upE56];
Kof[r_] := Max[#["K"] & /@ Select[upE56, #["cauchyRadius"] === r &]];
KlargestFlag[r_] := Module[{e = Select[upE56, #["cauchyRadius"] === r && #["K"] === Kof[r] &]}, e =!= {} && TrueQ[First[e]["largestK"]]];
chk["V5: the largest stored E5&E6 upper K per Cauchy radius r is 199/1000 (r = 1/2), 51/200 (1/4), 289/1000 (1/8), 41/125 (r = 0), each flagged largestK",
  {Kof[1/2], Kof[1/4], Kof[1/8], Kof[0]} === {199/1000, 51/200, 289/1000, 41/125} && AllTrue[{1/2, 1/4, 1/8, 0}, KlargestFlag]];
chk["V5: the stored region semantics: pointwise on {off >= 49/64, delta |lambda| <= K e^r}, Cauchy-valid on {delta |lambda| <= K}",
  AllTrue[upE56, StringContainsQ[#["region"], "off >= 49/64"] && StringContainsQ[#["region"], "delta |lambda| <= K e^r"] &&
     (#["cauchyRadius"] === 0 || StringContainsQ[#["cauchyValidOn"], "delta |lambda| <= K"]) &]];
tl = d["E6E7supp"]["refined"]["thresholdLower"]; Kp = tl["end"];
chk["V5: the E6&E7 refined lower threshold is K' = 249/64 on {delta^2/|lambda| <= K', o <= 3/2} (supplement refinedNote), next 125/32 fails",
  Kp === 249/64 && tl["nextFails"] === 125/32 && StringContainsQ[d["E6E7supp"]["refinedNote"], "{delta^2/|lambda| <= end, o <= 3/2}"]];
(* X and yh as functions of the level (exact in the exponent): delta |lambda_E5E6| = e^{(L - L_E5E6 - 1) t}; delta^2/|lambda_E6E7| = e^{(L_E6E7 - 2 - L) t} *)
xExp[L_] := L - Lp["E5E6"] - 1; yhExp[L_] := Lp["E6E7"] - 2 - L;
chk["V5: X = e^{(L - 204) t} and yh(E6&E7) = e^{(204 - L) t}, so X yh = 1 exactly at every level and t (|M_E6E7| = delta^3 |M_E5E6|)",
  Simplify[xExp[LL] + yhExp[LL]] === 0 && xExp[LL] === LL - 204 && degQ[Mp["E6E7"]] - degQ[Mp["E5E6"]] === 3];
ctrl["V5: with the wrong level 202 for E5&E6 the identity X yh = 1 fails", Simplify[(LL - 202 - 1) + yhExp[LL]] =!= 0];
(* the usable band in X, every t >= 8: E5&E6 usable for X <= K(1/2) = 199/1000; E6&E7 usable for yh <= K' e^{-1/2}, i.e. X >= e^{1/2}/K'.
   No other chart is usable there: the fixed E5&E6 X range ends at X = e^{-19 t/64} <= e^{-19/8} < 199/1000; the fixed E6&E7 range starts at
   X = e^{t/16} >= e^{1/2} > e^{1/2}/K'; E4&E5 ends at 201.84375 (X <= e^{-2 t}), p7 starts at 206 (X >= e^{2 t}). *)
chk["V5: the fixed E5&E6 Tier X usable top (offset 45/64) lies at X = e^{-19t/64} <= e^{-19/8} < 199/1000, inside the threshold form's usable set",
  off["E5E6X"][[2, 2]] === 45/64 && expLE[-19/8, 199/1000]];
chk["V5: the fixed E6&E7 Tier X usable bottom (offset -31/16) lies at X = e^{t/16} >= e^{1/2} > e^{1/2}/K', inside the threshold form's usable set",
  off["E6E7X"][[2, 1]] === -31/16 && Kp > 1];
eh = expEnc[1/2];
chk["V5 (THE BAND in X, every t >= 8): the usable sets X <= 199/1000 (E5&E6) and X >= e^{1/2}/K' = (64/249) e^{1/2} in (0.42376, 0.42378) (E6&E7) leave the open interval (0.199, 0.4238) uncovered",
  199/1000 < 64/249 eh[[1]] && 64/249 eh[[1]] > 42376/100000 && 64/249 eh[[2]] < 42378/100000];
chk["V5: pointwise both charts hold on X in [64/249, (199/1000) e^{1/2}] = [0.25703, 0.32810] (also with r = 0: up to 41/125 = 0.328): a pointwise overlap with O(1) bounds only",
  64/249 < 199/1000 eh[[1]] && 199/1000 eh[[2]] < 32810/100000 && 199/1000 eh[[1]] > 32809/100000 && 64/249 < 41/125];
(* t-uniform consequences at fixed levels *)
chk["V5: E5&E6 (K = 199/1000, r = 1/2) is usable at the fixed level 203 + 51/64 for every t >= 8 (e^{-13/8} <= 199/1000) and not at 203 + 52/64 for t = 8 (e^{-3/2} > 199/1000)",
  expLE[8 xExp[203 + 51/64], 199/1000] && expGT[8 xExp[203 + 52/64], 199/1000] && 8 xExp[203 + 51/64] === -13/8];
chk["V5: E6&E7 (K' = 249/64) is usable at every fixed level >= 204 for every t >= 8 (yh <= 1 <= K' e^{-1/2}); at the fixed level 204 - 1/64 it is not usable for t = 64 (yh = e > K' e^{-1/2})",
  1 <= Kp expEnc[-1/2][[1]] && expGT[64 (1/64), Kp expEnc[-1/2][[2]]] && yhExp[204] === 0];
(* the t-uniform fixed-level end of E5&E6: 204 + log(199/1000)/8; certified: log(199/1000) in (-1614451/10^6, -1614450/10^6), i.e. the end in (203.7981936, 203.7981938) *)
chk["V5 (THE BAND at fixed levels, t-uniform): the quintic arm has no usable chart on (204 - log(1000/199)/8, 204) = (203.79819, 204): the end lies in (203.7981936, 203.7981938) (e^{-1.614451} < 199/1000 < e^{-1.614450}); the grid version (203 + 51/64, 204) is consistent (203 + 51/64 <= 204 - log(1000/199)/8 < 203 + 52/64)",
  expEnc[-1614451/10^6][[2]] < 199/1000 < expEnc[-1614450/10^6][[1]] && expLE[8 (51/64 - 1), 199/1000] && expGT[8 (52/64 - 1), 199/1000]];
chk["V5: in levels at time t the usable band is (204 - log(1000/199)/t, 204 - (log(249/64) - 1/2)/t) with log(1000/199) in (1.61445, 1.61446) and log(249/64) - 1/2 in (0.85856, 0.85858) (d3-asm REPORT 0 (2), 6: 1.6145, 0.8586)",
  expEnc[161445/100000][[2]] < 1000/199 < expEnc[161446/100000][[1]] && expEnc[85856/100000 + 1/2][[2]] < 249/64 < expEnc[85858/100000 + 1/2][[1]]];
ctrl["V5: the band test is not vacuous: with K' = 9 the E6&E7 usable set would start at X = e^{1/2}/9 < 199/1000 and close the usable band", 9 > 1000/199 eh[[2]]];
(* the t-independent bounds d3-asm quotes for the threshold forms used in the windows (REPORT 3.1, 3.3, 6) are upper bounds of the stored ones *)
thE56 = First[Select[upE56, #["cauchyRadius"] === 1/2 && #["K"] === 199/1000 &]]["thetaBound"];
upE45 = Select[Values[d["E4E5"]["thresholdEnds"]], StringStartsQ[#["side"], "upper"] &];
thE45of[K_] := First[Select[upE45, #["K"] === K &]]["thetaBound"];
Print["  stored: E5&E6 (199/1000, r = 1/2) Theta ", N[thE56, 8], ";  E6&E7 lower (249/64) Theta ", N[tl["thetaBound"], 8], ";  E4&E5 upper 37/125, 267/500, 587/1000: ",
  N[thE45of /@ {37/125, 267/500, 587/1000}, 8]];
(* the compatibility of the sheets (d3-asm A6): every corner chart's pointwise range lies where the upper root is unique (offset >= 3/32 above 199) *)
lowPt = Association[(# -> pt[#][[1]]) & /@ {"E2E1S", "E2E1X", "p1S", "p8S", "p8X", "E4E5S", "E4E5X", "E5E6S", "E5E6X", "E6E7S", "E6E7X", "p7"}];
chk["V5 (A6): every corner chart's pointwise range lies at levels >= 199 + 3/32 (the upper-root uniqueness statement of d3-node); E4&E5 Tier X reaches 199 + 3/32 exactly",
  AllTrue[Values[lowPt], # >= 199 + upFrom &] && lowPt["E4E5X"] === 199 + upFrom];
chk["V5 (A6): the node chart (usable) overlaps the bottom chart of every arm (E2&E1, p8, E4&E5; both tiers): [lower end, 199 + 7/12] non-empty",
  AllTrue[{"E2E1S", "E2E1X", "p8S", "p8X", "E4E5S", "E4E5X"}, us[#][[1]] < us["node"][[2]] &]];
ctrl["V5 (A6): the sheet test is not vacuous: an E4&E5 Tier X chart one 1/64 lower would leave the uniqueness range", lowPt["E4E5X"] - 1/64 < 199 + upFrom];

(* ---------- V6 the windows S_0 .. S_6 (exact), recomputed from the constraints ---------- *)
section["V6  the windows of the split points S_0 .. S_6 (regions B_C, B_E2E1, B_E4E5, B_p8, B_E5E6, B_p1, B_E6E7, B_p7) and the handovers"];
(* window {lo, hi, loOpen, hiOpen}; a split S_k lies strictly between the two corner levels it separates *)
win[lo_, hi_, lo0_, hi0_] := {lo, hi, lo0, hi0};
nonEmpty[{lo_, hi_, lo0_, hi0_}] := lo < hi || (lo === hi && ! lo0 && ! hi0);
mkWin[cLo_, cHi_, needLo_, needHi_] := (* split strictly between corner levels cLo < S < cHi, with S >= needLo (closed) and S <= needHi (closed) *)
  Module[{lo = Max[cLo, needLo], hi = Min[cHi, needHi]}, {lo, hi, lo === cLo && needLo <= cLo, hi === cHi && needHi >= cHi}];
cover[arms_List, L1_, L2_] := gaps[arms, L1] === {} || (Module[{g = gaps[arms, L1]}, AllTrue[g, #[[1]] >= L2 &]]);  (* [L1, L2] covered *)
(* tier X (the widest fixed ranges) *)
S0X = mkWin[199, 200, Max[199 + upFromDer, us["E2E1X"][[1]], us["E4E5X"][[1]], us["p8X"][[1]]], us["node"][[2]]];
S0S = mkWin[199, 200, Max[199 + upFromDer, us["E2E1S"][[1]], us["E4E5S"][[1]], us["p8S"][[1]]], us["node"][[2]]];
S0W = mkWin[199, 200, Max[199 + upFromDer, us["E2E1X"][[1]], us["E4E5X"][[1]], us["p8X"][[1]]], us["nodeWide"][[2]]];
S1 = mkWin[200, 201, Max[us["E4E5X"][[1]], us["E2E1X"][[1]]], Min[us["E2E1X"][[2]], us["E4E5X"][[2]]]];
S2X = mkWin[201, 202, us["p8X"][[1]], us["E4E5X"][[2]]]; S2S = mkWin[201, 202, us["p8S"][[1]], us["E4E5S"][[2]]];
S3 = mkWin[202, 203, us["E5E6X"][[1]], us["p8X"][[2]]];
S4X = mkWin[203, 204, us["p1S"][[1]], us["E5E6X"][[2]]]; S4S = mkWin[203, 204, us["p1S"][[1]], us["E5E6S"][[2]]];
S4T = mkWin[203, 204, us["p1S"][[1]], 203 + 51/64];            (* the t-uniform grid end of E5&E6's upper threshold form (V5) *)
S5F = mkWin[204, 206, us["E6E7X"][[1]], us["p1S"][[2]]]; S5T = mkWin[204, 206, 204, us["p1S"][[2]]];   (* E6&E7 lower threshold: usable from 204 *)
S6X = mkWin[206, 210, us["p7"][[1]], us["E6E7X"][[2]]]; S6S = mkWin[206, 210, us["p7"][[1]], us["E6E7S"][[2]]];
S6R = mkWin[206, 210, us["p7"][[1]], us["E6E7Sref"][[2]]];
mine = <|"S0" -> <|"X" -> S0X, "S" -> S0S, "wideNode" -> S0W|>, "S1" -> S1, "S2" -> <|"X" -> S2X, "S" -> S2S|>, "S3" -> S3,
   "S4" -> <|"X" -> S4X, "S" -> S4S, "threshold" -> S4T|>, "S5" -> <|"fixed" -> S5F, "threshold" -> S5T|>,
   "S6" -> <|"X" -> S6X, "S" -> S6S, "Sref" -> S6R|>|>;
Print["  my windows {lo, hi, loOpen, hiOpen}: ", mine];
asmW = KeyDrop[d["asm"]["windows"], "note"];
Print["  d3-asm's record (d8asm-a.m windows): ", asmW];
chk["V6: my windows equal d3-asm's record field by field (S_0 X/S/wide node, S_1, S_2 X/S, S_3, S_4 X/S/threshold, S_5 fixed/threshold, S_6 X/S/Sref)", mine === asmW];
allWins = Cases[mine, {_, _, True | False, True | False}, Infinity];
chk["V6: every window is non-empty (" <> ToString[Length[allWins]] <> " windows)", Length[allWins] === 15 && AllTrue[allWins, nonEmpty]];
chk["V6: d3-asm's REPORT 3.3 numbers: S_0 [199 + 17/96, 199 + 7/12] (X), [199 + 21/64, 199 + 7/12] (S), to 199 + 3/4 (wide); S_2 (201, 201 + 27/32] / (201, 201 + 43/64]; S_4 (203, 203 + 45/64] / (203, 203 + 17/32] / (203, 203 + 51/64]; S_5 [204 + 1/16, 206) / (204, 206); S_6 (206, 207 + 47/64] / (206, 207 + 7/16] / (206, 206 + 1549/1024 - 1/16]",
  S0X === {199 + 17/96, 199 + 7/12, False, False} && S0S === {199 + 21/64, 199 + 7/12, False, False} && S0W[[2]] === 199 + 3/4 &&
   S2X === {201, 201 + 27/32, True, False} && S2S === {201, 201 + 43/64, True, False} && S4X === {203, 203 + 45/64, True, False} &&
   S4S === {203, 203 + 17/32, True, False} && S4T === {203, 203 + 51/64, True, False} && S5F === {204 + 1/16, 206, False, True} &&
   S5T === {204, 206, True, True} && S6X === {206, 207 + 47/64, True, False} && S6S === {206, 207 + 7/16, True, False} &&
   S6R === {206, 206 + 1549/1024 - 1/16, True, False} && S1 === {200, 201, True, True} && S3 === {202, 203, True, True}];
(* rest arms in every region, for the extreme admissible splits (coverage is monotone in the region) *)
cubUs = {us["E2E1X"], us["p1S"]}; quaUs = {us["p8X"]}; quiUs = {us["E4E5X"], us["E5E6X"], us["E6E7X"], us["p7"]};
regs = {{"B_E2E1", S0X[[1]], S1[[2]], {"quintic", "quadratic"}}, {"B_E4E5", S1[[1]], S2X[[2]], {"cubic", "quadratic"}},
   {"B_p8", S2X[[1]], S3[[2]], {"cubic", "quintic"}}, {"B_E5E6", S3[[1]], S4X[[2]], {"cubic", "quadratic"}},
   {"B_p1", S4X[[1]], S5F[[2]], {"quadratic", "quintic"}}, {"B_E6E7", S5F[[1]], S6X[[2]], {"cubic", "quadratic"}}, {"B_p7", S6X[[1]], inf, {"cubic", "quadratic"}}};
armUs = <|"cubic" -> cubUs, "quadratic" -> quaUs, "quintic" -> quiUs|>;
restRes = Table[{r[[1]], a, cover[armUs[a], r[[2]], If[r[[3]] === inf, 10^6, r[[3]]]]}, {r, regs}, {a, r[[4]]}] // Flatten[#, 1] &;
Print["  rest-arm coverage over the largest admissible region (region, arm, covered): ", restRes];
chk["V6: in every region the rest arms are covered by usable charts for every admissible split set, EXCEPT the quintic arm in B_p1 (the band)",
  Select[restRes, ! #[[3]] &] === {{"B_p1", "quintic", False}}];
chk["V6 (the band is a REST-arm statement): the corner arm of p1 is the cubic {2,1}; no quintic corner level (201, 203, 206, 210) lies in [S_4, S_5] subset (203, 206)",
  armOf["p1"] === {2, 1} && NoneTrue[{201, 203, 206, 210}, 203 < # < 206 &]];
chk["V6: for every admissible split set the uncovered quintic set lies in the interior of B_p1 = [S_4, S_5]: fixed ranges (13037/64, 3265/16) with S_4 <= 13037/64, S_5 >= 3265/16; threshold forms (204 - log(1000/199)/8, 204) with S_4 <= 203 + 51/64 < 204 - log(1000/199)/8 and S_5 > 204",
  S4X[[2]] <= quiX[[1, 1]] && S5F[[1]] >= quiX[[1, 2]] && S4T[[2]] < 204 && expLE[8 (S4T[[2]] - 204), 199/1000] && S5T[[3]] && S5T[[1]] === 204];
(* handovers: cubic E2&E1 -> p1 must meet [S_1, S_4]; quintic E4&E5 -> E5&E6 must meet [S_2, S_3]; quintic E6&E7 -> p7 at S_6 *)
chk["V6: the cubic handover window [200.109375, 201.6875] (S) meets [S_1, S_4] for every admissible S (S_1 < 201, S_4 > 203)",
  ovC[[1, 1]] < 203 && ovC[[1, 2]] > 201];
chk["V6: the quintic handover E4&E5 -> E5&E6 [201.140625, 201.84375] (X) meets [S_2, S_3] for every admissible S_2 (<= 201 + 27/32) and S_3 (> 202)",
  ovQ1[[1, 2]] >= S2X[[2]] && ovQ1[[1, 1]] < 202];
chk["V6: the quintic handover E6&E7 -> p7 is at S_6 itself (the quintic arm is the corner arm of both B_E6E7 and B_p7), so S_6 in (206, 207 + 47/64]: CONFIRMED",
  S6X === {206, ovQ3[[1, 2]], True, False} && nonEmpty[S6X]];
ctrl["V6: with p7 usable only from 207 + 3/4 the S_6 window would be empty", ! nonEmpty[mkWin[206, 210, 207 + 3/4, us["E6E7X"][[2]]]]];
ctrl["V6: with the node chart usable only up to 199 + 1/8 the S_0 window would be empty", ! nonEmpty[mkWin[199, 200, S0X[[1]], 199 + 1/8]]];
ctrl["V6: d3-a4's quoted end 207.797 is NOT an admissible S_6 (E6&E7's Cauchy bounds end at 207.734375)", ! (S6X[[1]] < 13299/64 <= S6X[[2]])];
ctrl["V6: the window comparison is not vacuous (a window with the pointwise E6&E7 end differs from the record)", mkWin[206, 210, us["p7"][[1]], pt["E6E7X"][[2]]] =!= asmW["S6"]["X"]];

(* ---------- V8 the t-independent bounds as d3-asm's REPORT quotes them (sections 3.1, Table D3, 6) against the stored certified values ---------- *)
section["V8  d3-asm's quoted t-independent bounds against the certified values stored in the data files (a quoted upper bound below the stored one is NOT certified as stated)"];
thrOf[k_, side_, K_, r_ : Automatic] := First[Select[Values[d[k]["thresholdEnds"]], StringStartsQ[#["side"], side] && #["K"] === K && (r === Automatic || #["cauchyRadius"] === r) &]]["thetaBound"];
quoted = {
   {"node LBarSup", 743854/10^7, d["C"]["thetaBound"]["LBarSup"]}, {"node KDelta", 432307/10^5, d["C"]["thetaBound"]["KDelta"]},
   {"node wide LBarSup", 96051/10^5, d["C"]["wide"]["LBarSup"]},
   {"E2&E1 S Theta", 314175/10^6, d["E2E1"]["thetaBoundCertifiedMax"]}, {"E2&E1 S Cauchy", 314456/10^6, d["E2E1"]["ThetaCMax"]},
   {"E2&E1 X Theta", 963947/10^6, d["E2E1"]["tierX"]["thetaBoundCertifiedMax"]}, {"E2&E1 X Cauchy", 965055/10^6, d["E2E1"]["tierX"]["ThetaCMax"]},
   {"p1 Theta", 208455/10^6, d["p1"]["thetaBoundCertifiedMax"]}, {"p1 Cauchy", 208651/10^6, d["p1"]["ThetaCMax"]}, {"p1 PhiBar", 192418/10^5, d["p1"]["PhiBarMax"]},
   {"p8 S Theta", 287928/10^6, d["p8"]["thetaBoundCertifiedMax"]}, {"p8 S Cauchy", 288216/10^6, d["p8"]["ThetaCMax"]},
   {"p8 X Theta", 717383/10^6, d["p8"]["tierX"]["thetaBoundCertifiedMax"]}, {"p8 X Cauchy", 71834/10^5, d["p8"]["tierX"]["ThetaCMax"]},
   {"E4&E5 S Theta", 26028/10^5, d["E4E5"]["thetaBoundS"]}, {"E4&E5 X Theta", 131787/10^5, d["E4E5"]["thetaBound"]},
   {"E5&E6 S Theta", 18685/10^5, d["E5E6"]["thetaBoundS"]}, {"E5&E6 S PhiBar", 59693/10^5, d["E5E6"]["phiBoundS"]},
   {"E5&E6 X Theta", 93045/10^5, d["E5E6"]["thetaBound"]}, {"E5&E6 X PhiBar", 65941/10^5, d["E5E6"]["phiBound"]},
   {"E6&E7 S Theta", 32638654/10^8, d["E6E7"]["thetaBoundS"]}, {"E6&E7 S PhiBar", 30969001/10^8, d["E6E7"]["phiBoundS"]},
   {"E6&E7 S refined Theta", 33318572/10^8, d["E6E7supp"]["refined"]["tierS"]["thetaBound"]}, {"E6&E7 S refined PhiBar", 3128297/10^7, d["E6E7supp"]["refined"]["tierS"]["phiBound"]},
   {"E6&E7 X Theta", 108862295/10^8, d["E6E7"]["thetaBound"]}, {"E6&E7 X PhiBar", 139413941/10^8, d["E6E7"]["phiBound"]},
   {"p7 Theta", 41985/10^8, d["p7"]["thetaBound"]}, {"p7 PhiBar", 45067/10^5, d["p7"]["phiBound"]}, {"p7 PhiBar at 206", 39779/10^5, d["p7"]["phiBoundAt206"]},
   {"E4&E5 lower K = 543/1000", 230/100, thrOf["E4E5", "lower", 543/1000]}, {"E4&E5 upper K = 37/125", 138/100, thrOf["E4E5", "upper", 37/125]},
   {"E4&E5 upper K = 267/500", 459/100, thrOf["E4E5", "upper", 267/500]}, {"E4&E5 upper K = 587/1000", 896/100, thrOf["E4E5", "upper", 587/1000]},
   {"E5&E6 lower K = 43/125", 154/1000, thrOf["E5E6", "lower", 43/125]}, {"E5&E6 upper K = 199/1000 (r = 1/2)", 670/100, thrOf["E5E6", "upper", 199/1000, 1/2]},
   {"E6&E7 lower K' = 249/64", 12795/10^4, d["E6E7supp"]["refined"]["thresholdLower"]["thetaBound"]},
   {"E6&E7 upper K = 63/320", 10885/10^4, d["E6E7supp"]["refined"]["thresholdUpper"]["thetaBound"]}};
okNum = AllTrue[quoted, MatchQ[#[[3]], _Integer | _Rational] &];
Do[Print["  ", StringPadRight[qq[[1]], 38], " quoted ", StringPadRight[ToString[N[qq[[2]], 8]], 12], " stored ", StringPadRight[ToString[N[qq[[3]], 10]], 14],
   If[qq[[2]] >= qq[[3]], "  valid (rounded up or exact)", "  ROUNDED DOWN by " <> ToString[N[qq[[3]] - qq[[2]], 3]]]], {qq, quoted}];
down = Select[quoted, #[[2]] < #[[3]] &][[All, 1]];
chk["V8: all " <> ToString[Length[quoted]] <> " stored values compared are exact rationals (the comparison is exact)", okNum && Length[quoted] === 37];
Print["  FINDING (V8): d3-asm's REPORT quotes " <> ToString[Length[down]] <> " of " <> ToString[Length[quoted]] <> " t-independent bounds rounded DOWN, below the certified stored value: " <> StringRiffle[down, "; "]];
chk["V8: the classification is non-trivial and exact: the quoted bounds rounded down are exactly those listed (" <> ToString[Length[down]] <> "); all others are >= the stored values",
  Length[down] + Length[Select[quoted, #[[2]] >= #[[3]] &]] === Length[quoted]];
ctrl["V8: the comparison is not vacuous (6.70 for the E5&E6 upper threshold 199/1000 is a valid upper bound, 0.26028 for E4&E5 Tier S is not)",
  670/100 >= thrOf["E5E6", "upper", 199/1000, 1/2] && 26028/10^5 < d["E4E5"]["thetaBoundS"]];

(* ---------- V7 record ---------- *)
section["V7  record"];
out = <|"note" -> "v-rev4 (lr8d4): independent exact re-derivation of d3-asm's coverage, band, handovers and windows from the chart files of record (v8r-cov.wls)",
   "levels" -> lev, "gaps" -> <|"quinticS" -> quiS, "quinticX" -> quiX, "quinticPointwise" -> quiPt, "fixedLevelThreshold" -> {"204 - Log[1000/199]/8", 204},
     "inX" -> {199/1000, "(64/249) e^(1/2)"}|>, "overlaps" -> <|"cubic" -> ovC, "E4E5->E5E6" -> ovQ1, "E6E7->p7" -> ovQ3|>, "windows" -> mine,
   "restCoverage" -> restRes, "quotedRoundedDown" -> down|>;
Global`pkgPut[out, vDir <> "data/v8r-cov.m"];
Print["  wrote data/v8r-cov.m  sha256 ", sha[vDir <> "data/v8r-cov.m"]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - t00, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
