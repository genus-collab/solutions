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
Global`pkgDepth = 5;
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt"};
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> True, "allverb" -> False|>;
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
(* asm8-a.wls [mode=local|bundle] [root=DIR] [out=DIR] [leviS3=FILE leviS3log=FILE] [nowrite] -- agent c1-asm (lr8c1), 15 Oct 2026.
   THE EXACT ASSEMBLY OF STAGE C1 FOR E8 (the E8 analogue of lem:E6Iencl (a), (b)) from the nine FROZEN corner files.  The E8 port of
   E7's lr7c1/c1-asm/asm-a.wls.  Every decision is made in exact rational arithmetic; transcendental constants enter only through certified
   rational bounds (partial sums of the exponential series with positive terms; the squaring certificate of cos(pi/20)).  Floating point only
   PROPOSES a rational that is then certified exactly, prints, and appears in lines marked NUMERICAL SANITY.
   ONE SCRIPT FOR BOTH PLACES: run locally (mode=local, the default: the provenance checks against the agents' folders and the project are
   REQUIRED) or by the Stanage bundle's dependent job (mode=bundle: those provenance checks are reported as not available; everything else is
   identical).  All inputs are read from ROOT/final/ (default ROOT = this script's folder): the nine corner files final/data/enc-*.m, the
   corner table, the group data and c1-pre's Step-5 table in final/inputs/, the agents' frozen scripts in final/scripts/, their logs of record in
   final/logs/, the reviewers' regeneration logs in final/logs/rerun-*/, and the control inputs in final/controls/.  Every file is bound by a
   sha256 pinned below (the pins are those recorded by the agents and by the reviewers v-ver and v-att).  Nothing else is read (mode=local also
   reads the originals for comparison).
   leviS3=FILE leviS3log=FILE: the result levi-S3-result.m and the final log of the Stanage task levi-S3 (c1-pre/stanage/levi-S3, script
   cbd952ba).  If given, they are bound (identity True, the counts, the script/Levi/group sha256, the two PASS L2 lines, ALL CHECKS PASSED, no
   FAIL line) and the statement is UNCONDITIONAL (given the cited inputs I1-I4); if not given, the statement is CONDITIONAL on H1(i = 3).
   A0  binding: the nine files (pins), inputs, recorded inputs and scripts, logs of record, regenerations; S_3 (A0s).
   A1  each file against the corner table; conventions (s, Q, r, kappa, branches); ell1 EXACT.
   A2  constants E_b(t0), Estar_b, E_b at t = 21/4, 11/2, 23/4, 6.
   A3  Step 5 (all 36 pairs, all lifts), the order by modulus, the Step 6 constants, the numbers of the root count.
   A4  the combined exact file OUT/e8-enclosures-t5.m.   A5  the compact file OUT/e8-enclosures-compact-t5.m (rounded up, dominance).
   A6  controls (each must fail the check it targets).
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 asm8-a.wls > logs/asm8-a.log 2>&1   (one kernel; seconds) *)

$HistoryLength = 0;
asmDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[asmDir, "/"], asmDir = asmDir <> "/"];
If[! Global`pkgFileExistsQ[asmDir <> "asm8-a.wls"], Print["FAIL  cannot locate the script folder (", asmDir, ")"]; Exit[3]];
argsA = Rest[$ScriptCommandLine];
getArg[k_, def_] := Module[{m = Select[argsA, StringStartsQ[#, k <> "="] &]}, If[m === {}, def, StringDrop[First[m], StringLength[k] + 1]]];
slashEnd[d_] := Module[{x = StringReplace[d, "\\" -> "/"]}, If[StringEndsQ[x, "/"], x, x <> "/"]];
runMode = getArg["mode", "local"];
rootDir = slashEnd[getArg["root", asmDir]];
finDir = rootDir <> "final/";
outDir = slashEnd[getArg["out", rootDir <> "data/"]];
writeFiles = ! MemberQ[argsA, "nowrite"];
leviS3File = getArg["leviS3", None]; leviS3Log = getArg["leviS3log", None];
projDir = (Global`pkgVProj <> "/");
lr8c1Dir = slashEnd[StringReplace[Global`pkgParentDirectory[asmDir], "\\" -> "/"]];
If[! MemberQ[{"local", "bundle"}, runMode], Print["FAIL  mode must be local or bundle"]; Exit[3]];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0abs = AbsoluteTime[];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0abs, 0.1], " s]"]);
sfE[x_] := If[TrueQ[x == 0], "0", ToString[NumberForm[N[x, 12], 6, ExponentFunction -> (If[-3 <= # <= 3, Null, #] &), NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
upR[x_, nd_] := If[x == 0, 0, Module[{ex = Floor[Log10[x]] - (nd - 1)}, Ceiling[x/10^ex] 10^ex]];      (* an exact rational >= x with nd significant digits *)
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0abs, 0.1],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20, 0.1], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
hex[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
ratQ[x_] := IntegerQ[x] || Head[x] === Rational;
Print["asm8-a.wls   ", DateString[], "   exact assembly of stage C1 (E8)   mode = ", runMode, "   root = ", rootDir, "   out = ", outDir, "   write files: ", writeFiles,
  "   leviS3 = ", leviS3File, "   ", $Version];
Print["  sha256 of this script: ", hex[asmDir <> "asm8-a.wls"]];

(* ---------------- the pins ---------------- *)
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
(* corner -> {agent, file, sha256}: the nine final files (pinned by v-ver F2 and v-att 1b; regenerated byte for byte by both) *)
pinData = <|
   "C-" -> {"c1-node", "enc-Cminus.m", "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c"},
   "C+" -> {"c1-node", "enc-Cplus.m", "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33"},
   "E2&E1" -> {"c1-cub", "enc-E2E1.m", "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143"},
   "p1" -> {"c1-cub", "enc-p1.m", "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7"},
   "E4&E5" -> {"c1-quint", "enc-E4E5.m", "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683"},
   "E5&E6" -> {"c1-quint", "enc-E5E6.m", "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5"},
   "E6&E7" -> {"c1-a3", "enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304"},
   "p7" -> {"c1-a4", "enc-p7.m", "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"},
   "p8" -> {"c1-cub", "enc-p8.m", "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291"}|>;
cornerPin = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
groupPin = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
stepsPin = "4f80d456378ba54823730b8608ab9ba0de368f9a3d68119728324e19772821cd";
leviPins = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"};
expectedInputs = KeySort[Join[Association[Table["e8-levi-" <> ToString[i] <> ".m" -> leviPins[[i]], {i, 8}]], <|"e8-group-data.m" -> groupPin, "e8-corners.m" -> cornerPin|>]];
(* the agents' frozen scripts (sha256 recorded in the corner files; re-hashed by v-ver section 1) *)
pinScripts = <|
   "c1-node" -> <|"c8n-lib.wl" -> "b3ddaa0a79fccc21487a9e293efbea3cc69a90348d33bffb3c967e7183030bd2", "c8n-a.wls" -> "051a442e3498f963ea57f714182beb60d635fc2ffc95e6561c16707a6ec63fac",
     "c8n-b.wls" -> "bd03e40539190ead648740415cc4c354bfdc0e415f2ba24023eea8bb2ff11ffb"|>,
   "c1-cub" -> <|"cub-lib.wl" -> "669e8647b040965f96063d5db98f3bb3961848b8201fff0fcc964a088d4b3515", "cub-corner.wl" -> "5f4ba12bf5f200a1014b4a259142e4daef4c66e4b647a120841a847639160369",
     "cub-a.wls" -> "baa7fcc0a1a3da3396e9e01ceffdb4b3ade26a2e7cd4416dd9bb5b39794b96e6", "cub-b.wls" -> "de1fcdb1cd598e1e54fcb03cdbd7dca55ce447459a76eeddcdfa869721de323a"|>,
   "c1-quint" -> <|"c1qi-lib.wl" -> "05277ec480519a66c191a7191c6353fe3728872799d395fe360bac665b05f1f8", "c1qi-a.wls" -> "deca6bbb4b8988a636d940c630090266c84be87c4c4efd122437db8986cc8b99",
     "c1qi-b.wls" -> "aa5ffc90e3e58b01579cd89bb643e358b30036f5b95a0a51524cc748893eaa09"|>,
   "c1-a3" -> <|"a3-lib.wl" -> "141283f7ec1f9f29df8139150b52bb104c93056a024f687e9dfa1780d83ba6e4", "a3-a.wls" -> "2778e5036b1dfae9744f9c3125578f6dfdc3987074aa7afa68ad6027de2d24d3",
     "a3-b.wls" -> "d0fda5620123152f71c3775f3f063b29e561975348cebfc8082d45fe720658c0"|>,
   "c1-a4" -> <|"c1a4-lib.wl" -> "65c4d25fd080a4d5569b9de37004137e5c60476e6ab00741e704e0d9995f4b5e", "c1a4-b.wls" -> "a91114c7edb9512774b5fb5809dda5597d84aa37edbcb84f7121f21dbccfb4a3",
     "c1a4-a.wls" -> "6f67a64119de0a0baa5fc673cc6500a9a6972ada2cddc2bae669f09f847f82d1", "c1a4-c.wls" -> "90aee6b83093dfcb516462d712c28d8080319aece6a5210ea0afb2c05f20064e"|>|>;
pinExtraScripts = <|"c1-a3/a3-d.wls" -> "83857be9e295f28988df66273f087499bdac8239136c4631f8fa3d770f87e5d0",
   "c1-pre/c1pre8-lib.wl" -> "28ebb81a9919369c17d375e51f1b97fd38f173c0699a6ff5fed3d0aea71d53f6", "c1-pre/steps156-a.wls" -> "be529ee8444e54e91172439a3b9e945981749f1e0ba989bdb10e3a1151432c8b",
   "c1-pre/steps156-b.wls" -> "01880fa146b106628811740da3b739b1d7df998163b42524ff4a238b88a6327f"|>;
(* logs of record: {agent, file, sha256, script, second-line markers, role} *)
pinLogs = {
   {"c1-node", "c8n-a.log", "21ba5f0a49e0261f2c69a98758d70e379c96107fa8b93b17d7ab3d6b90eaa182", "c8n-a.wls", {}, "Step 2/4 identities (node)"},
   {"c1-node", "c8n-b.log", "53b4308d3ca3767659dfc5d490173aa5407f82c03aa28a66ae7d04eacf00ea37", "c8n-b.wls", {"t0 = 5", "slack = 11/10", "write data files: True"}, "Steps 3-4 certified run (C-, C+), writes the files"},
   {"c1-cub", "cub-a.log", "58c9795f98f5e091433908acb1318202ea60d73f2e16caebe55f5bc765910d9c", "cub-a.wls", {}, "Step 2/4 identities (E2&E1, p1, p8)"},
   {"c1-cub", "cub-b-t5.log", "8c2795f233e5ca5a54f01cfafa299327d8c635b6eafcfafdd0843b4e9fa178e7", "cub-b.wls", {"t0 = 5", "mode = final", "write = True"}, "Steps 3-4 certified run (E2&E1, p1, p8), writes the files"},
   {"c1-quint", "c1qi-a.log", "d73e1afceb4bfa9b9dec3578476a6134790f6dec554f586c6abe8c4a712ff6ea", "c1qi-a.wls", {}, "Step 2/4 identities (E4&E5, E5&E6)"},
   {"c1-quint", "c1qi-b-t5.log", "04193e1a5d4023244a02876eaf49e98bfd5d8bd5e66c84cdec8fd8ed22ac4785", "c1qi-b.wls", {"t0 = 5", "write = True"}, "Steps 3-4 certified run (E4&E5, E5&E6), writes the files"},
   {"c1-a3", "a3-a.log", "4b27aacf32acf14976095985b561a466f1fc7c2eb552abbe615b7f4df676e86d", "a3-a.wls", {}, "Step 2/4 identities (E6&E7)"},
   {"c1-a3", "a3-b-t5.log", "f846f3187fd483aa5e8eb87cb57dad47ce5cfa6969b6e421381c6907c9d56a9f", "a3-b.wls", {"t0 = 5", "mode = final", "write = True"}, "Steps 3-4 certified run (E6&E7), writes the file"},
   {"c1-a3", "a3-d.log", "ce3b3e35c05186f9ab04a545eae96dc516be505283885fa43c29f13cd61c1e83", "a3-d.wls", {}, "exact cross-check with LR8/a1's series (E6&E7)"},
   {"c1-a4", "c1a4-a.log", "032a599299f5788ffaa464b9a699ea34db907da1c9b296f2c6609d34a40e822c", "c1a4-a.wls", {}, "Step 2/4 identities (p7)"},
   {"c1-a4", "c1a4-b.log", "81e0f5beda11f3491a60d304c88a7ff13dc1b28d2ce6dd8e4e868bf54388d8ab", "c1a4-b.wls", {"t0 = 5", "nmax = 6"}, "Steps 3-4 certified run (p7), writes the file"},
   {"c1-pre", "steps156-a.log", "a7d07752464aefc619abdbd6c91eb25d88f0f4f27019d66cf541bd214075edb7", "steps156-a.wls", {}, "Step 1 identities, the facts on D"},
   {"c1-pre", "steps156-b.log", "7d30e9ba57ecb1f31750d14e73ee459d7c996af9d2ac2d813f073b22d3eac1ee", "steps156-b.wls", {}, "Step 5 margins, writes e8-steps156.m"}};
(* the regenerations by the reviewers (byte-identical files): {reviewer, agent, log, sha256, script} *)
pinRerun = {
   {"v-ver", "c1-node", "c8n-b.log", "d7447d4b6a9cdd481e0c6b2e0cca3f9728dfe26a5faa40aa71dcc16bfe248726", "c8n-b.wls"},
   {"v-ver", "c1-cub", "cub-b-t5.log", "4c7e6cb44fee61c44cc3a3a0bc592086762fb1a59055639d3c969c264d9fbd2d", "cub-b.wls"},
   {"v-ver", "c1-quint", "c1qi-b-t5.log", "fdc27e9855c4f9cfd55090e83c460d5367fe1eab3044dad69f83c00e950275e7", "c1qi-b.wls"},
   {"v-ver", "c1-a3", "a3-b-t5.log", "e2e3c73a584c319b4da7bdc78007daffc91e96f817c9e726d863ba07b288bcdb", "a3-b.wls"},
   {"v-ver", "c1-a4", "c1a4-b.log", "cfa5642d05c6a7e6298d9c87e88774173deb9da252967b05ebb36f3ce4e16775", "c1a4-b.wls"},
   {"v-att", "c1-node", "c8n-b-rerun.log", "14faf7daaa29f2f0354b0083845da777a0434715af593dd48b260ab425421f56", "c8n-b.wls"},
   {"v-att", "c1-cub", "cub-b-rerun.log", "55f145ed744dac7c87954c2c26756fca7280b80b6278d4d136f748ba4d43244d", "cub-b.wls"},
   {"v-att", "c1-quint", "c1qi-b-rerun.log", "7c6b18744ca0f057ccd6a913c7efebe11e8e5fdbc236a43c034991bd48fe88a2", "c1qi-b.wls"},
   {"v-att", "c1-a3", "a3-b-rerun.log", "39ff27184d95a96838d3456efb4200ba7b3754292a92dde954004b8cc11d3c81", "a3-b.wls"},
   {"v-att", "c1-a4", "c1a4-b-rerun.log", "3e1673b793e6153697cc4b6b60d38f0dfca5c82525e9202e966fa7f43062a693", "c1a4-b.wls"}};
levi3TaskPin = "cbd952bac8a7c3544bf65908db654034787fbb5dc13df27138bc7374001ba13a";

(* ---------------- log reading ---------------- *)
logLines[f_] := StringSplit[StringReplace[Global`pkgReadString[f], "\r" -> ""], "\n"];
summaryOK[ls_] := Module[{m = StringCases[StringJoin[Riffle[Select[ls, StringContainsQ[#, "checks: "] &], "\n"]],
      RegularExpression["checks: (\\d+) passed, (\\d+) failed;\\s+controls: (\\d+) of (\\d+) detected"] :> {"$1", "$2", "$3", "$4"}]},
   Length[m] >= 1 && ToExpression[Last[m][[2]]] == 0 && ToExpression[Last[m][[3]]] == ToExpression[Last[m][[4]]] && ToExpression[Last[m][[1]]] > 0];
(* a passing log of record: the launcher header names the script, no FAIL line, the summary has 0 failed and all controls, the last line is ALL CHECKS PASSED *)
logPasses[f_, script_, markers_] := Module[{ls = logLines[f], nonEmpty},
   nonEmpty = Select[ls, StringTrim[#] =!= "" &];
   Length[ls] > 2 && StringStartsQ[ls[[1]], "[tc-launch] running " <> script <> " with args"] && (markers === {} || AllTrue[markers, StringContainsQ[ls[[2]], #] &]) &&
    ! AnyTrue[ls, StringStartsQ[#, "FAIL"] &] && ! MemberQ[ls, "SOME CHECKS FAILED"] && ! AnyTrue[ls, StringContainsQ[#, "HARD TIME LIMIT"] &] &&
    summaryOK[ls] && Last[nonEmpty] === "ALL CHECKS PASSED"];
(* the S_3 Stanage task: the result record and the final log *)
s3Expected = <|"orbit" -> 3, "identity" -> True, "control" -> "none", "monomials" -> 12134, "orbitTerms" -> 483840, "expandedTerms" -> 483840, "swell" -> 59082082,
   "leviSha" -> leviPins[[3]], "groupSha" -> groupPin, "scriptSha" -> levi3TaskPin|>;
s3LinesNeeded = {"PASS  the orbit of omega_3 has the orbit size 483840 and distinct weights",
   "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)",
   "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)", "ALL CHECKS PASSED"};
s3ResultOK[res_] := AssociationQ[res] && AllTrue[Keys[s3Expected], KeyExistsQ[res, #] && res[#] === s3Expected[#] &];
s3LogOK[ls_] := ListQ[ls] && AllTrue[s3LinesNeeded, MemberQ[ls, #] &] && ! AnyTrue[ls, StringStartsQ[#, "FAIL"] &] && ! MemberQ[ls, "SOME CHECKS FAILED"] &&
   ! AnyTrue[ls, StringContainsQ[#, "HARD TIME LIMIT"] &] && AnyTrue[ls, StringStartsQ[StringTrim[#], "difference: 0  ("] &] &&
   AnyTrue[ls, StringStartsQ[StringTrim[#], "wrote "] && StringEndsQ[StringTrim[#], "levi-S3-result.m"] &];

(* ================================================================================================================================ *)
section["A0  binding of the inputs (pins), the recorded inputs and scripts, the logs of record, the regenerations"];
encFound = Sort[FileNameTake /@ Global`pkgFileNames["enc-*.m", finDir <> "data"]];
chk["A0: final/data holds exactly the nine pinned corner files (selected explicitly, not by status or by the smallest Ebar; v-att F1, F3)",
  encFound === Sort[pinData[#][[2]] & /@ cornerNames]];
enc = <||>;
Do[Module[{pd = pinData[p], cp, aa},
   cp = finDir <> "data/" <> pd[[2]];
   chk["A0 " <> p <> ": the frozen file final/data/" <> pd[[2]] <> " has the pinned sha256 " <> StringTake[pd[[3]], 16] <> "...", Global`pkgFileExistsQ[cp] && hex[cp] === pd[[3]]];
   aa = Global`pkgGet[cp];
   If[! AssociationQ[aa], Print["FAIL  A0 ", p, ": the file is not an Association; stop"]; nFail++; summaryExit[]];
   enc[p] = aa], {p, cornerNames}];
inFile = <|"corners" -> finDir <> "inputs/e8-corners.m", "group" -> finDir <> "inputs/e8-group-data.m", "steps" -> finDir <> "inputs/e8-steps156.m"|>;
chk["A0: the frozen inputs have the pinned sha256: corner table LR8/a1/e8-corners.m 05571af1, group data e8-group-data.m 4a106673, c1-pre's data/e8-steps156.m 4f80d456",
  hex[inFile["corners"]] === cornerPin && hex[inFile["group"]] === groupPin && hex[inFile["steps"]] === stepsPin];
normInputs[a_] := Module[{raw = Which[KeyExistsQ[a, "inputs"], a["inputs"], AssociationQ[a["scripts"]] && KeyExistsQ[a["scripts"], "inputs"], a["scripts"]["inputs"], True, Missing[]]},
   Which[AssociationQ[raw], KeySort[Association[KeyValueMap[(FileNameTake[#1] -> #2) &, raw]]],
    ListQ[raw] && AllTrue[raw, ListQ[#] && Length[#] == 3 &], KeySort[Association[(#[[2]] -> #[[3]]) & /@ raw]], True, $Failed]];
normScripts[a_] := Module[{raw = a["scripts"]},
   Which[AssociationQ[raw], KeySort[Select[KeySelect[raw, StringQ[#] && StringEndsQ[#, ".wl" | ".wls"] &], StringQ]],
    ListQ[raw] && AllTrue[raw, ListQ[#] && Length[#] == 2 &], KeySort[Association[(#[[1]] -> #[[2]]) & /@ raw]], True, $Failed]];
Do[Module[{pd = pinData[p], aa = enc[p], ri, rs, ag},
   ag = pd[[1]]; ri = normInputs[aa]; rs = normScripts[aa];
   chk["A0 " <> p <> ": the inputs recorded in the file are exactly LR8/a1's ten (e8-levi-1..8.m, e8-group-data.m, e8-corners.m) with their pinned sha256 (v-att F2)", ri === expectedInputs];
   chk["A0 " <> p <> ": the scripts recorded in the file are exactly the frozen scripts of " <> ag <> " (" <> StringRiffle[Keys[pinScripts[ag]], ", "] <> ") with their pinned sha256",
    rs === KeySort[pinScripts[ag]]]], {p, cornerNames}];
Do[Module[{ok = AllTrue[Keys[pinScripts[ag]], Function[nm, Global`pkgFileExistsQ[finDir <> "scripts/" <> ag <> "/" <> nm] && hex[finDir <> "scripts/" <> ag <> "/" <> nm] === pinScripts[ag][nm]]]},
   chk["A0 " <> ag <> ": the frozen copies final/scripts/" <> ag <> "/* have the pinned sha256 (" <> ToString[Length[pinScripts[ag]]] <> " files)", ok]], {ag, Keys[pinScripts]}];
chk["A0: the frozen copies of a3-d.wls, c1pre8-lib.wl, steps156-a.wls, steps156-b.wls have the pinned sha256",
  AllTrue[Keys[pinExtraScripts], Global`pkgFileExistsQ[finDir <> "scripts/" <> #] && hex[finDir <> "scripts/" <> #] === pinExtraScripts[#] &]];
Do[Module[{f = finDir <> "logs/" <> row[[1]] <> "/" <> row[[2]]},
   chk["A0 log of record " <> row[[1]] <> "/" <> row[[2]] <> " (" <> row[[6]] <> "): pinned sha256 " <> StringTake[row[[3]], 16] <> "..., header names " <> row[[4]] <>
     If[row[[5]] === {}, "", " with " <> StringRiffle[row[[5]], ", "]] <> ", no FAIL line, summary 0 failed with all controls detected, last line ALL CHECKS PASSED",
    Global`pkgFileExistsQ[f] && hex[f] === row[[3]] && logPasses[f, row[[4]], row[[5]]]]], {row, pinLogs}];
(* what the logs of record print about the files and scripts *)
Module[{ls = logLines[finDir <> "logs/c1-node/c8n-b.log"]},
  chk["A0 c8n-b.log prints the three pinned script sha256 and 'written data/enc-Cminus.m', 'written data/enc-Cplus.m'",
   AllTrue[Values[pinScripts["c1-node"]], Function[h, AnyTrue[ls, StringContainsQ[#, h] &]]] && MemberQ[StringTrim /@ ls, "written data/enc-Cminus.m"] && MemberQ[StringTrim /@ ls, "written data/enc-Cplus.m"]]];
Module[{ls = logLines[finDir <> "logs/c1-quint/c1qi-b-t5.log"]},
  chk["A0 c1qi-b-t5.log prints the three pinned script sha256 and the pinned sha256 of the two files it wrote",
   AllTrue[Values[pinScripts["c1-quint"]], Function[h, AnyTrue[ls, StringContainsQ[#, h] &]]] &&
    AnyTrue[ls, StringContainsQ[#, "written data/enc-E4E5.m  sha256 " <> pinData["E4&E5"][[3]]] &] && AnyTrue[ls, StringContainsQ[#, "written data/enc-E5E6.m  sha256 " <> pinData["E5&E6"][[3]]] &]]];
Module[{lc = logLines[finDir <> "logs/c1-cub/cub-b-t5.log"], la = logLines[finDir <> "logs/c1-a3/a3-b-t5.log"], l4 = logLines[finDir <> "logs/c1-a4/c1a4-b.log"]},
  chk["A0 cub-b-t5.log, a3-b-t5.log, c1a4-b.log name the files they wrote (enc-E2E1.m, enc-p1.m, enc-p8.m; enc-E6E7.m; enc-p7.m) and check their inputs' sha256 (cub-b, a3-b: 'B0: the inputs have the sha256 recorded by LR8/a1')",
   AllTrue[{"enc-E2E1.m", "enc-p1.m", "enc-p8.m"}, Function[nm, AnyTrue[lc, StringStartsQ[StringTrim[#], "wrote data/" <> nm] &]]] &&
    AnyTrue[la, StringStartsQ[StringTrim[#], "wrote "] && StringContainsQ[#, "enc-E6E7.m"] &] && AnyTrue[l4, StringStartsQ[StringTrim[#], "written "] && StringContainsQ[#, "enc-p7.m"] &] &&
    MemberQ[lc, "PASS  B0: the inputs have the sha256 recorded by LR8/a1 (group data, Levi forms 1..8, corner table)"] &&
    MemberQ[la, "PASS  B0: the inputs have the sha256 recorded by LR8/a1 (group data, Levi forms 1..8, corner table)"]]];
Do[Module[{f = finDir <> "logs/rerun-" <> row[[1]] <> "/" <> row[[2]] <> "/" <> row[[3]]},
   chk["A0 regeneration by " <> row[[1]] <> " (" <> row[[2]] <> ", " <> row[[5]] <> " from byte copies of the frozen scripts): its log is pinned (" <> StringTake[row[[4]], 16] <> "...) and passes",
    Global`pkgFileExistsQ[f] && hex[f] === row[[4]] && logPasses[f, row[[5]], {"t0 = 5"}]]], {row, pinRerun}];
(* provenance against the originals: REQUIRED in mode=local, not available in mode=bundle *)
If[runMode === "local",
  Do[Module[{pd = pinData[p], org},
     org = lr8c1Dir <> pd[[1]] <> "/data/" <> pd[[2]];
     chk["A0 local " <> p <> ": the agent's own file " <> pd[[1]] <> "/data/" <> pd[[2]] <> " is byte-identical to the frozen copy (pinned sha256)", Global`pkgFileExistsQ[org] && hex[org] === pd[[3]]];
     chk["A0 local " <> p <> ": the regenerated copies v-ver/rep/" <> pd[[1]] <> "/data/" <> pd[[2]] <> " and v-att/rep/" <> pd[[1]] <> "/data/" <> pd[[2]] <> " have the pinned sha256 (byte-identical regeneration)",
      AllTrue[{"v-ver", "v-att"}, Function[v, Module[{g = lr8c1Dir <> v <> "/rep/" <> pd[[1]] <> "/data/" <> pd[[2]]}, Global`pkgFileExistsQ[g] && hex[g] === pd[[3]]]]]]], {p, cornerNames}];
  chk["A0 local: the agents' current scripts are the frozen ones (every pinned script in c1-node, c1-cub, c1-quint, c1-a3, c1-a4 scripts/ and c1-pre)",
   AllTrue[Keys[pinScripts], Function[ag, AllTrue[Keys[pinScripts[ag]], Function[nm, Module[{g = lr8c1Dir <> ag <> "/scripts/" <> nm}, Global`pkgFileExistsQ[g] && hex[g] === pinScripts[ag][nm]]]]]] &&
    AllTrue[Keys[pinExtraScripts], Function[k, Module[{g = lr8c1Dir <> StringReplace[k, {"c1-a3/" -> "c1-a3/scripts/", "c1-pre/" -> "c1-pre/"}]}, Global`pkgFileExistsQ[g] && hex[g] === pinExtraScripts[k]]]]];
  chk["A0 local: the agents' logs of record are byte-identical to the frozen copies", AllTrue[pinLogs, Function[row, Module[{g = lr8c1Dir <> row[[1]] <> "/logs/" <> row[[2]]}, Global`pkgFileExistsQ[g] && hex[g] === row[[3]]]]]];
  chk["A0 local: the project's originals have the pinned sha256: P/work/route2e8/lr8/a1/e8-corners.m, P/scripts/data/e8/e8-group-data.m, c1-pre/data/e8-steps156.m, and the eight Levi forms P/work/route2e8/s0/lr/data/e8-levi-1..8.m",
   hex[projDir <> "work/route2e8/lr8/a1/e8-corners.m"] === cornerPin && hex[projDir <> "scripts/data/e8/e8-group-data.m"] === groupPin && hex[lr8c1Dir <> "c1-pre/data/e8-steps156.m"] === stepsPin &&
    AllTrue[Range[8], hex[projDir <> "work/route2e8/s0/lr/data/e8-levi-" <> ToString[#] <> ".m"] === leviPins[[#]] &]];
  chk["A0 local: the S_3 Stanage task script c1-pre/stanage/levi-S3/levi-S3.wls and its two inputs have the pinned sha256 (cbd952ba; e8-levi-3.m f28d8e18, e8-group-data.m 4a106673)",
   hex[lr8c1Dir <> "c1-pre/stanage/levi-S3/levi-S3.wls"] === levi3TaskPin && hex[lr8c1Dir <> "c1-pre/stanage/levi-S3/data/e8-levi-3.m"] === leviPins[[3]] &&
    hex[lr8c1Dir <> "c1-pre/stanage/levi-S3/data/e8-group-data.m"] === groupPin],
  Print["  mode=bundle: the provenance checks against the agents' folders, the reviewers' regenerated files and the project originals are NOT AVAILABLE here;",
   " they were made in the local run of record (logs/asm8-a.log of c1-asm).  The pins above bind every file used."]];

(* ---------------- A0s: the S_3 Levi identity (Stanage task levi-S3) ---------------- *)
section["A0s  the S_3 Levi identity S_3 = w3 + R_3 (hypothesis H1 for i = 3; c1-pre's Stanage task levi-S3)"];
s3Bound = False; s3Record = <|"status" -> "PENDING", "task" -> "c1-pre/stanage/levi-S3 (levi-S3.wls sha256 " <> levi3TaskPin <> "; inputs e8-levi-3.m " <> leviPins[[3]] <> ", e8-group-data.m " <> groupPin <> ")"|>;
chk["A0s: binder self-test (synthetic record and log, NOT a proof): the binder accepts a record with the expected fields and a log with the expected lines",
  s3ResultOK[Join[s3Expected, <|"date" -> "synthetic"|>]] && s3LogOK[Join[{"[tc-launch] synthetic", "  difference: 0  (1 s)", "  wrote OUT/levi-S3-result.m"}, s3LinesNeeded]]];
If[leviS3File =!= None,
  Module[{res = If[Global`pkgFileExistsQ[leviS3File], Global`pkgGet[leviS3File], $Failed], ls = If[leviS3Log =!= None && Global`pkgFileExistsQ[leviS3Log], logLines[leviS3Log], $Failed], okR, okL},
   okR = chk["A0s: the S_3 result " <> leviS3File <> " has identity -> True, control none, 12134 monomials, 483840 orbit and expanded terms, swell 59082082, leviSha f28d8e18..., groupSha 4a106673..., scriptSha cbd952ba...",
     s3ResultOK[res]];
   okL = chk["A0s: its log " <> ToString[leviS3Log] <> " has the orbit line, 'difference: 0', both PASS L2 lines for S_3, the line naming the written levi-S3-result.m, ALL CHECKS PASSED, and no FAIL line, no SOME CHECKS FAILED, no HARD TIME LIMIT", s3LogOK[ls]];
   If[okR && okL, s3Bound = True;
    s3Record = <|"status" -> "BOUND", "task" -> s3Record["task"], "resultFile" -> leviS3File, "resultSha256" -> hex[leviS3File], "logFile" -> leviS3Log, "logSha256" -> hex[leviS3Log],
      "date" -> res["date"], "machine" -> res["machine"], "version" -> res["version"]|>]],
  Print["  S_3: no levi-S3 result given (leviS3=...): H1 for i = 3 is PENDING; every corner's statement 'D_b(t) contains a root of D(.; t)' is CONDITIONAL on it."]];
statementStatus = If[s3Bound, "UNCONDITIONAL, given the cited inputs I1-I4 (the S_3 Levi identity is bound: the Stanage task levi-S3 passed)",
   "CONDITIONAL on H1(i = 3), the Levi identity S_3 = w3 + R_3 (Stanage task levi-S3, prepared, not yet run), and on the cited inputs I1-I4"];
Print["  C1 STATEMENT STATUS: ", statementStatus];

(* ================================================================================================================================ *)
section["A1  each corner file against the corner table; conventions; the first-order logs ell1 (exact)"];
corTab = Global`pkgGet[inFile["corners"]];
gd8 = Global`pkgGet[inFile["group"]];
stepsData = Global`pkgGet[inFile["steps"]];
cor[p_] := corTab["corners"][p];
marks = "marks" /. gd8; Cart = "Cart" /. gd8; posRoots = "posRoots" /. gd8;
dd = {2, 1, 1, 2, 1, 1, 1, 3};
chk["A1: marks = (2,4,6,5,4,3,2,3) in the group data and in the corner table; d = (2,1,1,2,1,1,1,3) in the table (the brief's path)",
  marks === {2, 4, 6, 5, 4, 3, 2, 3} && corTab["conventions"]["marks"] === marks && corTab["conventions"]["d"] === dd];
labelOf = AssociationThread[cornerNames, cor[#]["label"] & /@ cornerNames];
lev = AssociationThread[cornerNames, cor[#]["level"] & /@ cornerNames];
chk["A1: the corner table has exactly the nine corners, with labels 6, 1, 4', 2', 5, 4, 3, 2, 3' (distinct), and cornerOfLabel is its inverse",
  Sort[Keys[corTab["corners"]]] === Sort[cornerNames] && Values[labelOf] === {"6", "1", "4'", "2'", "5", "4", "3", "2", "3'"} && DuplicateFreeQ[Values[labelOf]] &&
   AllTrue[cornerNames, corTab["cornerOfLabel"][labelOf[#]] === # &]];
briefTab = <|"C-" -> {"6", "C", 199, (1 - r)^2, -r (Qv[2] + Qv[4] + Qv[8]), 5/2}, "C+" -> {"1", "C", 199, (1 + r)^2, r (Qv[2] + Qv[4] + Qv[8]), 5/2},
   "E2&E1" -> {"4'", "A1", 200, -1/4, -Qv[1]/2 - 2 Qv[2], 2}, "p1" -> {"2'", "A2", 204, 4/27, -3 Qv[1]/2, 3}, "E4&E5" -> {"5", "A1", 201, -1/4, -2 Qv[4] - Qv[5]/2, 2},
   "E5&E6" -> {"4", "A2", 203, 4/27, -3 Qv[5]/2 - 2 Qv[6]/3, 2}, "E6&E7" -> {"3", "A3", 206, -27/256, -4 Qv[6]/3 - 3 Qv[7]/4, 2},
   "p7" -> {"2", "A4", 210, 256/3125, -5 Qv[7]/4, 2}, "p8" -> {"3'", "A1", 202, -1/4, -2 Qv[8], 4}|>;
chk["A1: the corner table agrees with the brief's table (label, model, L_p, lambda*_p, c_p, g_p) in all nine rows",
  AllTrue[cornerNames, Function[p, Module[{bt = briefTab[p], ct = cor[p]}, ct["label"] === bt[[1]] && ct["model"] === bt[[2]] && ct["level"] === bt[[3]] &&
       Expand[ct["lambdaStar"] - bt[[4]]] === 0 && Expand[ct["c"] - bt[[5]]] === 0 && ct["g"] === bt[[6]]]]]];
chk["A1: the table: L_p = varpi_p . d and phaseOverPi_p = -(varpi_p . marks)/60 for all nine corners (so <varpi_p, X(t)> = L_p t + i pi phaseOverPi_p exactly, <alpha_k, xi> = -2 pi i marks_k/120)",
  AllTrue[cornerNames, cor[#]["varpi"] . dd === cor[#]["level"] && -(cor[#]["varpi"] . marks)/60 === cor[#]["phaseOverPi"] &]];
chk["A1: the table: exp(logLambdaStarCanonical_p) = lambda*_p exactly for all nine corners", AllTrue[cornerNames, Expand[Exp[cor[#]["logLambdaStarCanonical"]] - cor[#]["lambdaStar"]] === 0 &]];
chk["A1: the branch of r: x_3 = <alpha_3, X(t)> = d_3 t - 2 pi i marks_3/120 = t - i pi/10, r = e^{-x_3/2} = e^{i pi/20 - t/2}, and r^2 = e^{-x_3} = Q_3 = e^{i pi marks_3/60 - d_3 t}",
  Expand[-(dd[[3]] tt - 2 Pi I marks[[3]]/120)/2 - (I Pi/20 - tt/2)] === 0 && Expand[2 (I Pi/20 - tt/2) - (I Pi marks[[3]]/60 - dd[[3]] tt)] === 0];
chk["A1: the table's tracker order is {1, 2, 2', 3, 3', 4, 4', 5, 6} (the certificate's order) and a9 = -337500", corTab["conventions"]["trackerOrder"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} &&
   corTab["conventions"]["a9"] === -337500];
QP[x_] := Table[Qv[k] -> Exp[I Pi marks[[k]]/60 - dd[[k]] x], {k, 8}];
rP[x_] := r -> Exp[I Pi/20 - x/2];
ell1Canon[p_, x_] := cor[p]["level"] x + I Pi cor[p]["phaseOverPi"] + (cor[p]["logLambdaStarCanonical"] /. rP[x]) + Log[1 + ((cor[p]["c"] /. QP[x]) /. rP[x])];
userSym[e_] := Union[Cases[e, _Symbol?(Context[#] =!= "System`" &), {0, Infinity}, Heads -> False]];
fileEll1[aa_, x_] := Module[{e = aa["ell1"]}, Which[Head[e] === Function, e[x], userSym[e] === {t}, e /. t -> x, True, $Failed]];
primeLogs[n_Integer?Positive] := If[n == 1, 0, Total[(#[[2]] LL[#[[1]]]) & /@ FactorInteger[n]]];
canonForm[e_] := Expand[e /. Log[z_] :> If[ratQ[z] && z > 0, primeLogs[Numerator[z]] - primeLogs[Denominator[z]], LL[Expand[z]]]];
cAlongS[p_] := Expand[(cor[p]["c"] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/60] s^(2 dd[[k]]), {k, 8}]) /. r -> Exp[I Pi/20] s];
validEpoly[Ep_, g_] := Module[{sv = userSym[Ep], cr},
   sv === {s} && PolynomialQ[Ep, s] && Ep =!= 0 && (cr = CoefficientRules[Ep, {s}]; AllTrue[cr, ratQ[#[[2]]] && #[[2]] >= 0 && IntegerQ[#[[1, 1]]] && #[[1, 1]] >= 2 g &])];
s0cert[tt0_, ss0_] := ratQ[ss0] && 0 < ss0 < 1 && Sum[(tt0/2)^k/k!, {k, 0, 60}] > 1/ss0;
t0 = 5; s0 = 41043/500000;
chk["A1: s0 = 41043/500000 >= e^{-5/2}: sum_{k<=60} (5/2)^k/k! > 1/s0 (exact; positive terms, so the partial sum is a lower bound of e^{5/2})", s0cert[5, s0]];
Do[Module[{aa = enc[p], ct = cor[p], tg, dEll, numDev},
   tg = p <> " (label " <> ct["label"] <> ")";
   chk["A1 " <> tg <> ": corner and label as in the table", aa["corner"] === p && aa["label"] === ct["label"]];
   chk["A1 " <> tg <> ": t0 = 5 and s0 = 41043/500000 (the common certified s0)", aa["t0"] === 5 && aa["s0"] === s0];
   chk["A1 " <> tg <> ": Epoly is a nonzero polynomial in the one symbol s with exact non-negative rational coefficients and all exponents >= 2 g_b = " <> ToString[2 ct["g"]],
    validEpoly[aa["Epoly"], ct["g"]]];
   chk["A1 " <> tg <> ": gb = " <> ToString[ct["g"], InputForm] <> ", cb = c_p (" <> ToString[ct["c"], InputForm] <> ") and lamstar = lambda*_p (" <> ToString[ct["lambdaStar"], InputForm] <> ") exactly as in the table",
    aa["gb"] === ct["g"] && Expand[aa["cb"] - ct["c"]] === 0 && Expand[aa["lamstar"] - ct["lambdaStar"]] === 0];
   If[KeyExistsQ[aa, "logLamStarCan"], chk["A1 " <> tg <> ": logLamStarCan = the table's canonical log of lambda* (" <> ToString[ct["logLambdaStarCanonical"], InputForm] <> ")",
      canonForm[aa["logLamStarCan"] - ct["logLambdaStarCanonical"]] === 0]];
   If[KeyExistsQ[aa, "level"], chk["A1 " <> tg <> ": level = " <> ToString[ct["level"]], aa["level"] === ct["level"]]];
   If[KeyExistsQ[aa, "phaseOverPi"], chk["A1 " <> tg <> ": phaseOverPi = " <> ToString[ct["phaseOverPi"], InputForm], aa["phaseOverPi"] === ct["phaseOverPi"]]];
   If[KeyExistsQ[aa, "QalongPath"], chk["A1 " <> tg <> ": QalongPath is Q_k = e^{i pi marks_k/60 - d_k t}",
      Expand[((Qv /@ Range[8]) /. aa["QalongPath"] /. t -> tt) - ((Qv /@ Range[8]) /. QP[tt])] === ConstantArray[0, 8]]];
   If[KeyExistsQ[aa, "rAlongPath"], chk["A1 " <> tg <> ": rAlongPath is r = e^{i pi/20 - t/2}", Expand[(r /. aa["rAlongPath"] /. t -> tt) - (r /. rP[tt])] === 0]];
   If[KeyExistsQ[aa, "cbAlongPath"], chk["A1 " <> tg <> ": cbAlongPath is c_p with Q_k = e^{i pi marks_k/60} s^(2 d_k)", Expand[aa["cbAlongPath"] - cAlongS[p]] === 0]];
   If[KeyExistsQ[aa, "kappaLog"], chk["A1 " <> tg <> ": kappaLog(t) = L_p t + i pi phaseOverPi_p", Expand[aa["kappaLog"][tt] - (ct["level"] tt + I Pi ct["phaseOverPi"])] === 0]];
   dEll = canonForm[fileEll1[aa, tt] - ell1Canon[p, tt]];
   chk["A1 " <> tg <> ": the file's ell1 (" <> If[Head[aa["ell1"]] === Function, "a Function", "an expression in t"] <>
     ") is EXACTLY L t + i pi phaseOverPi + logLambdaStarCanonical + Log(1 + c_p(t)) of the table (same Q, r, branches, principal Log, the same 2 pi i branch)", dEll === 0];
   numDev = Max[Table[Abs[N[fileEll1[aa, x], 60] - N[ell1Canon[p, x], 60]], {x, {5, 6, 10, 20}}]];
   chk["A1 " <> tg <> ": NUMERICAL SANITY (not part of the proof): the same at t = 5, 6, 10, 20 to 1e-50 (each side at 60 digits)", numDev < 10^-50]],
  {p, cornerNames}];
t0Asm = Max[enc[#]["t0"] & /@ cornerNames];
chk["A1: t0 := the largest corner t0 = " <> ToString[t0Asm] <> " <= 6 (all nine corners have t0 = 5, s0 = 41043/500000)", t0Asm === 5 && t0Asm <= 6 && AllTrue[cornerNames, enc[#]["t0"] === 5 &]];
Do[If[enc[p]["status"] =!= "CERTIFIED-LOCAL", Print["  NOTE: ", p, " has status ", enc[p]["status"]]], {p, cornerNames}];
Print["  status fields of the nine files (NOT used for the binding, v-att F1): ", Union[enc[#]["status"] & /@ cornerNames]];

(* ================================================================================================================================ *)
section["A2  constants: E_b(t0), Estar_b (E_b(t) <= Estar_b e^{-g_b t}), E_b at t = 21/4, 11/2, 23/4, 6"];
tAlt = {21/4, 11/2, 23/4, 6};
s0Alt = <|21/4 -> 72441/1000000, 11/2 -> 63929/1000000, 23/4 -> 28209/500000, 6 -> 49789/1000000|>;
chk["A2: s0(t) >= e^{-t/2} certified for t = 21/4, 11/2, 23/4, 6 (s0 = 72441/10^6, 63929/10^6, 28209/(5 10^5), 49789/10^6; partial sums of e^{t/2})", AllTrue[tAlt, s0cert[#, s0Alt[#]] &]];
Ebar = <||>; Estar = <||>; Ealt = <||>;
Do[Module[{Ep = enc[p]["Epoly"], g = cor[p]["g"], qq},
   Ebar[p] = Ep /. s -> s0;
   qq = Expand[Ep/s^(2 g)];
   chk["A2 " <> p <> ": E_b/s^(2 g_b) is a polynomial in s with non-negative coefficients and exponents >= 0, so E_b(s) <= (E_b(s0)/s0^(2 g_b)) s^(2 g_b) on (0, s0]",
    PolynomialQ[qq, s] && AllTrue[CoefficientRules[qq, {s}], #[[1, 1]] >= 0 && #[[2]] >= 0 &]];
   Estar[p] = Ebar[p]/s0^(2 g);
   Ealt[p] = Association[Table[x -> (Ep /. s -> s0Alt[x]), {x, tAlt}]]], {p, cornerNames}];
chk["A2: all values Ebar_b, Estar_b, E_b(s0(t)) are exact non-negative rationals", AllTrue[Join[Values[Ebar], Values[Estar], Flatten[Values /@ Values[Ealt]]], ratQ[#] && # >= 0 &]];
Print["  label  corner  g_b   lead coeff E_{b,2g}    E_b(5) <= (6 digits up)  Estar_b <= (6 up)   E_b(21/4) <=       E_b(6) <="];
Do[Print["  ", StringPadRight[labelOf[p], 6], " ", StringPadRight[p, 7], StringPadRight[ToString[cor[p]["g"], InputForm], 6],
   StringPadRight[sfE[Coefficient[enc[p]["Epoly"], s, 2 cor[p]["g"]]], 23], StringPadRight[sfE[upR[Ebar[p], 6]], 25], StringPadRight[sfE[upR[Estar[p], 6]], 20],
   StringPadRight[sfE[upR[Ealt[p][21/4], 6]], 19], sfE[upR[Ealt[p][6], 6]]], {p, cornerNames}];
(* the corner files' own stated constants (NOTE lines: not used by the assembly, compared for consistency only) *)
statedTab = {{"C-", "Et0up", "t0"}, {"C-", "Kbup", "star"}, {"C+", "Et0up", "t0"}, {"C+", "Kbup", "star"}, {"E2&E1", "EbAtT0Upper", "t0"}, {"E2&E1", "K", "star"},
   {"p1", "EbAtT0Upper", "t0"}, {"p1", "K", "star"}, {"p8", "EbAtT0Upper", "t0"}, {"p8", "K", "star"}, {"E4&E5", "Et0", "t0"}, {"E4&E5", "K", "star"}, {"E5&E6", "Et0", "t0"},
   {"E5&E6", "K", "star"}, {"E6&E7", "EbAtT0Upper", "t0"}, {"E6&E7", "K", "star"}, {"p7", "E0", "t0"}, {"p7", "Estar", "star"}};
Do[Module[{p = row[[1]], key = row[[2]], v, mine},
   v = enc[p][key]; mine = If[row[[3]] === "t0", Ebar[p], Estar[p]];
   Print["  NOTE (a stated constant, not a check): ", StringPadRight[p, 6], " ", StringPadRight[key, 12], If[row[[3]] === "t0", "(E_b(t0) bound)  ", "(E_b <= K s^(2g)) "], sfE[v],
    If[v >= mine, "  >= ", "  < "], sfE[mine], " (the value for the stored Epoly)", If[v >= mine, "", "   *** BELOW the value of the stored Epoly ***"]]], {row, statedTab}];

(* ================================================================================================================================ *)
section["A3  Step 5: pairwise disjointness of the nine sets D_b(t), t >= 5 (all 36 pairs; real parts, hence all lifts); Step 6 constants; root count"];
isC[p_] := MemberQ[{"C-", "C+"}, p];
absLam = <|"C-" -> 1, "C+" -> 1, "E2&E1" -> 1/4, "p1" -> 4/27, "E4&E5" -> 1/4, "E5&E6" -> 4/27, "E6&E7" -> 27/256, "p7" -> 256/3125, "p8" -> 1/4|>;
chk["A3: |lambda*_p| at r = 0 is 1 (C+-), 1/4 (A1), 4/27 (A2), 27/256 (A3), 256/3125 (A4); Re logLambdaStarCanonical = log|lambda*_p| at A1..A4 and 2 log|1 -+ r| at C+-",
  AllTrue[cornerNames, Abs[cor[#]["lambdaStar"] /. r -> 0] === absLam[#] &] &&
   AllTrue[Complement[cornerNames, {"C-", "C+"}], canonForm[ComplexExpand[Re[cor[#]["logLambdaStarCanonical"]]] - Log[absLam[#]]] === 0 &] &&
   cor["C-"]["logLambdaStarCanonical"] === 2 Log[1 - r] && cor["C+"]["logLambdaStarCanonical"] === 2 Log[1 + r]];
majS[pp_] := Module[{ex = Expand[pp], cr}, If[ex === 0, 0, cr = CoefficientRules[ex, Join[Array[Qv, 8], {r}]]; Total[Abs[#[[2]]] s^(#[[1]] . Join[2 dd, {1}]) & /@ cr]]];
cbar = AssociationThread[cornerNames, majS[cor[#]["c"]] & /@ cornerNames];
cb0 = Map[(# /. s -> s0) &, cbar];
chk["A3: cbar_p (|Q_k| = s^(2 d_k), |r| = s exactly along the path) is a polynomial in s with non-negative rational coefficients and positive exponents: C+- s^3 + s^5 + s^7, E2&E1 2 s^2 + s^4/2, p1 3 s^4/2, E4&E5 s^2/2 + 2 s^4, E5&E6 13 s^2/6, E6&E7 25 s^2/12, p7 5 s^2/4, p8 2 s^6; cbar_p(s0) < 1/2 and s0 < 1/2",
  AllTrue[Values[cbar], PolynomialQ[#, s] && AllTrue[CoefficientRules[#, {s}], #[[1, 1]] >= 1 && #[[2]] >= 0 &] &] &&
   Expand[{cbar["C-"], cbar["C+"], cbar["E2&E1"], cbar["p1"], cbar["E4&E5"], cbar["E5&E6"], cbar["E6&E7"], cbar["p7"], cbar["p8"]} -
      {s^3 + s^5 + s^7, s^3 + s^5 + s^7, 2 s^2 + s^4/2, 3 s^4/2, s^2/2 + 2 s^4, 13 s^2/6, 25 s^2/12, 5 s^2/4, 2 s^6}] === ConstantArray[0, 9] &&
   AllTrue[Values[cb0], # < 1/2 &] && s0 < 1/2];
delta = Association[Table[p -> cb0[p]/(1 - cb0[p]) + If[isC[p], 2 s0/(1 - s0), 0], {p, cornerNames}]];
expLower[x_] := Sum[x^k/k!, {k, 0, 60}];
logUpper[y_] := If[y == 1, 0, Module[{x = Ceiling[N[Log[y], 30] 10^6 + 1]/10^6}, If[! (expLower[x] > y), Print["FAIL  logUpper: certificate failed for ", y]; nFail++]; x]];
mkPairs[levT_] := Flatten[Table[If[Sort[{cornerNames[[i]], cornerNames[[j]]}] =!= Sort[{"C-", "C+"}],
      Module[{pa, pb, y, uu},
       {pa, pb} = SortBy[{cornerNames[[i]], cornerNames[[j]]}, levT];
       y = absLam[pb]/absLam[pa]; uu = logUpper[Max[y, 1/y]];
       {<|"a" -> pa, "b" -> pb, "La" -> levT[pa], "Lb" -> levT[pb], "y" -> y, "U" -> uu, "deltaA" -> delta[pa], "deltaB" -> delta[pb],
         "margin" -> (levT[pb] - levT[pa]) t0 - uu - delta[pa] - delta[pb]|>}], {}], {i, 9}, {j, i + 1, 9}], 2];
pairs = mkPairs[lev];
chk["A3: 36 pairs of corners: exactly one on a common level (the C pair, level 199) and 35 on different levels; each U_ab certified (U = 0 if y = 1, else sum_{k<=60} U^k/k! > max(y, 1/y))",
  Length[pairs] == 35 && AllTrue[pairs, #["La"] < #["Lb"] &] && AllTrue[pairs, If[#["y"] == 1, #["U"] == 0, expLower[#["U"]] > Max[#["y"], 1/#["y"]]] &] &&
   Count[Flatten[Table[lev[cornerNames[[i]]] == lev[cornerNames[[j]]], {i, 9}, {j, i + 1, 9}]], True] == 1 && lev["C-"] == lev["C+"] == 199];
chk["A3: the 35 margins m_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0) (and U, delta_a, delta_b) equal those of c1-pre's data/e8-steps156.m EXACTLY, and every stored U is certified",
  stepsData["t0"] === 5 && stepsData["s0"] === s0 && Length[stepsData["pairs"]] == 35 &&
   AllTrue[pairs, Function[pr, Module[{mm = Select[stepsData["pairs"], (#["a"] === pr["a"] && #["b"] === pr["b"]) &]},
      Length[mm] == 1 && mm[[1]]["margin"] === pr["margin"] && mm[[1]]["U"] === pr["U"] && mm[[1]]["deltaA"] === pr["deltaA"] && mm[[1]]["deltaB"] === pr["deltaB"]]]] &&
   AllTrue[stepsData["pairs"], If[#["y"] == 1, #["U"] == 0, expLower[#["U"]] > Max[#["y"], 1/#["y"]]] &]];
Print["  pair (lower -> higher level)        L_a  L_b   margin m_ab    Ebar_a + Ebar_b   slack m_ab - Ebar_a - Ebar_b"];
slackTab = {};
Do[Module[{ss = Ebar[pr["a"]] + Ebar[pr["b"]], sl},
   sl = pr["margin"] - ss; AppendTo[slackTab, sl];
   Print["  ", StringPadRight[pr["a"] <> " (" <> labelOf[pr["a"]] <> ") -> " <> pr["b"] <> " (" <> labelOf[pr["b"]] <> ")", 34], StringPadRight[ToString[pr["La"]], 5], StringPadRight[ToString[pr["Lb"]], 6],
    StringPadRight[sfE[pr["margin"]], 15], StringPadRight[sfE[ss], 18], sfE[sl]];
   chk["A3 level pair " <> pr["a"] <> " / " <> pr["b"] <> ": Ebar_a + Ebar_b < m_ab (exact), so every point of D_b(t) has larger modulus than every point of D_a(t), for all t >= 5", ss < pr["margin"]]],
  {pr, SortBy[pairs, #["margin"] &]}];
Print["  smallest slack over the 35 level pairs: ", sfE[Min[slackTab]], ";  largest Ebar_a + Ebar_b: ", sfE[Max[Ebar[#["a"]] + Ebar[#["b"]] & /@ pairs]]];
(* the C pair: c1-node's bound, re-done here on the frozen files *)
kc = 98768/100000;
cosCert[k_] := Module[{u = 2 k^2 - 1, v}, v = 8 u^2 - 5; k > 0 && u > 0 && v > 0 && v^2 < 5];
chk["A3 C pair: cos(pi/20) > k = 98768/100000, certified by squaring: cos^2(pi/20) = (1 + cos(pi/10))/2, cos^2(pi/10) = (5 + sqrt 5)/8; so k < cos(pi/20) <=> u = 2k^2 - 1 < cos(pi/10) <=> v = 8u^2 - 5 < sqrt 5 (u, v > 0), and v^2 < 5 (exact)",
  cosCert[kc]];
EEc = Expand[(enc["C+"]["Epoly"] + enc["C-"]["Epoly"])/s];
cbC[x_] := x^3 + x^5 + x^7;
chk["A3 C pair: cbar_{C-} = cbar_{C+} = s^3 + s^5 + s^7 = s (s^2 + s^4 + s^6) >= |r (Q2 + Q4 + Q8)|; (E_1 + E_6)/s is a polynomial in s with non-negative coefficients and exponents >= 4 (non-decreasing on (0, s0])",
  Expand[cbar["C-"] - cbC[s]] === 0 && Expand[cbar["C+"] - cbC[s]] === 0 && PolynomialQ[EEc, s] && AllTrue[CoefficientRules[EEc, {s}], #[[2]] >= 0 && #[[1, 1]] >= 4 &]];
LBat[x_, ee_, k_] := 4 k - (4/3) x^2/(1 - x^2) - 2 (x^2 + x^4 + x^6)/(1 - cbC[x]) - (ee /. s -> x);
chk["A3 C pair: 1 - s0^2 > 0 and 1 - cb(s0) > 0, so each subtracted term of LB(s) is a non-decreasing positive function of s on (0, s0] and LB(s) >= LB(s0)", 1 - s0^2 > 0 && 1 - cbC[s0] > 0];
LB0 = LBat[s0, EEc, kc];
Print["  C pair: Re(ell1_1 - ell1_6) = Re[2 Log(1 + r) - 2 Log(1 - r)] + Re[Log(1 + r y) - Log(1 - r y)], y = Q2 + Q4 + Q8; 2 Log(1 + r) - 2 Log(1 - r) = 4 sum_j r^(2j+1)/(2j+1) (|r| = s < 1)"];
Print["          >= 4 s cos(pi/20) - (4/3) s^3/(1 - s^2) - 2 cb/(1 - cb);  LB(s0) = 4 k - (4/3) s0^2/(1 - s0^2) - 2 (s0^2 + s0^4 + s0^6)/(1 - cb(s0)) - (E_1 + E_6)(s0)/s0 = ", sfE[LB0], " (exact rational)"];
chk["A3 C pair: Re(ell1_1(t) - ell1_6(t)) - E_1(t) - E_6(t) >= LB(s0) s >= (98/25) s > 0 for every t >= 5 (LB(s0) >= 98/25, exact): D_1(t) (C+) lies strictly outside the modulus range of D_6(t) (C-)",
  LB0 >= 98/25];
chk["A3 C pair: the node agent's stored separation constant is 98/25 in both node files (c8n-b B3; consistent with LB(s0) here)", enc["C-"]["separationC"] === 98/25 && enc["C+"]["separationC"] === 98/25];
(* the order by modulus *)
order = SortBy[cornerNames, {lev[#], If[# === "C-", 0, 1]} &];
Print["  order of the nine sets by modulus (increasing), for every t >= 5: ", StringRiffle[(# <> " (" <> labelOf[#] <> ", L " <> ToString[lev[#]] <> ")") & /@ order, " < "]];
chk["A3: the certified order by modulus of the labels is 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2 (C- < C+ < E2&E1 < E4&E5 < p8 < E5&E6 < p1 < E6&E7 < p7)",
  (labelOf /@ order) === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"}];
chk["A3: all 36 pairs are separated in modulus (35 by levels, the C pair by the node bound): the sets D_b(t), and in the log-plane the sets ell1_b(t) + 2 pi i Z + closed disc(0, E_b(t)), are pairwise disjoint for all t >= 5",
  Length[pairs] + 1 == 36 && AllTrue[pairs, Ebar[#["a"]] + Ebar[#["b"]] < #["margin"] &] && LB0 >= 98/25];
chk["A3 Step 6 constants: E_b(t) <= E_b(5) < 3 < pi for every b (pi > 3: the inscribed regular hexagon has perimeter 6 < 2 pi), so the discs of one label at different lifts are disjoint and Log rho_b is principal",
  AllTrue[Values[Ebar], # < 3 &]];
chk["A3: E_b(5) < 10^-3 for every b (the E6 design criterion); indeed E_b(5) < 10^-4 for every b", AllTrue[Values[Ebar], # < 1/1000 &] && AllTrue[Values[Ebar], # < 1/10000 &]];
(* the numbers of the root count (the hand argument: c1-pre REPORT section 3; these are its exact inputs, re-derived from the group data here) *)
fw = Inverse[Cart]; twoRho = Total[posRoots];
chk["A3 root count: 2 rho = sum of the 120 positive roots = (92, 182, 270, 220, 168, 114, 58, 136) (root coordinates) and 2 rho = 2 (omega_1 + ... + omega_8)",
  Length[posRoots] == 120 && twoRho === {92, 182, 270, 220, 168, 114, 58, 136} && twoRho === 2 Total[fw]];
chk["A3 root count: (omega_i)_3 = (10, 20, 30, 24, 18, 12, 6, 15) and (2 rho)_3 = 270, so every monomial y^n of Disc (n . omega <= 2 rho) has 30 n_3 <= 270 - sum_{i != 3} n_i (omega_i)_3: deg_Lambda D <= 9, with n_3 = 9 only for n = 9 e_3 (all (omega_i)_3 >= 6 > 0), and the Lambda^9 coefficient (-1)^9 c_{9 e_3} is constant",
  fw[[All, 3]] === {10, 20, 30, 24, 18, 12, 6, 15} && twoRho[[3]] == 270 && 9 fw[[3, 3]] == 270 && Min[Delete[fw[[All, 3]], 3]] == 6];
chk["A3 root count: beta . d >= 1 for every positive root beta, so |e^{<beta, X(t)>}| = e^{t beta.d} != 1 for t > 0 and D(0; t) = Delta(X(t)) != 0", AllTrue[posRoots, # . dd >= 1 &]];
chk["A3 root count: sum over the nine corners of varpi_p = 2 rho, and prod_p lambda*_p (r = 0) = 1/337500, so the leading coefficient forced by (a) is -1/prod lambda* = -337500 = a_9 of the certified exact coefficient file (c1-pre A6, crt.log:34)",
  Total[cor[#]["varpi"] & /@ cornerNames] === twoRho && (Times @@ ((cor[#]["lambdaStar"] /. r -> 0) & /@ cornerNames)) === 1/337500];

(* ================================================================================================================================ *)
section["A4  the combined exact file e8-enclosures-t5.m"];
ell1Fun[p_] := Function @@ {t, ell1Canon[p, t]};
labelsOrder = labelOf /@ cornerNames;
statementText = StringJoin[
   "Let s = e^{-t/2}, X(t) = xi + t d, Q_k = e^{-<alpha_k, X(t)>} = e^{i pi marks_k/60} s^(2 d_k), r = e^{i pi/20} s (r^2 = Q_3), D(Lambda; t) := Disc(u(X(t)) - Lambda e_3) ",
   "(the polynomial whose roots the validated tracker follows: the certified coefficient files 6d98e6c6 / 28904148; cited input I4).  For every t >= t0 = 5 ",
   "(s <= s0 = 41043/500000, certified >= e^{-5/2}): (a) the nine closed sets D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))) are pairwise disjoint and each contains ",
   "exactly one root of D(.; t); these nine roots are all the roots, they are simple, and D(Lambda; t) = -337500 prod_b (Lambda - u_b(t)); the sets are ordered by modulus ",
   "6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2.  (b) The root u_b(t) in D_b(t) depends continuously on t in [5, infinity), and for every continuous logarithm ell_b of u_b on ",
   "[5, infinity) there is an integer N_b with ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t), |theta_b(t)| <= E_b(t) <= E_b(5) < 10^-4; E_b(t) <= Estar_b e^{-g_b t}.  ",
   "ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t)) (principal Log).  STATUS: ", statementStatus, ".  The values of N_b are stage C2."];
encOut = <|
   "note" -> StringJoin["agent c1-asm (E8 large radius, stage C1, lr8c1, asm8-a.wls): the COMBINED EXACT enclosure data of the nine critical values for t >= t0 = 5, ",
     "assembled from the nine frozen corner files (c1-asm/final/data, sha256 under each label's source; bound to their passing logs of record and to the byte-identical ",
     "regenerations by v-ver and v-att).  Exact rationals throughout.  Epoly: E_b as a polynomial in s = e^{-t/2} (the corner agent's certified polynomial, unchanged).  ",
     "Et0 = E_b(s0) >= E_b(t) for t >= 5; Estar = Et0/s0^(2 g): E_b(t) <= Estar e^{-g t}; Et[t1] = E_b(s0(t1)) >= E_b(t) for t >= t1 (s0(t1) certified >= e^{-t1/2}).  ",
     "ell1: the first-order log as a Function of t.  step5: the 35 level pairs (exact margins, slack) and the C pair (LB(s0) s >= (98/25) s).  The statement: ", statementText],
   "t0" -> 5, "s0" -> s0, "s0Certificate" -> "sum_{k=0}^{60} (5/2)^k/k! > 1/s0 (exact rationals, positive terms): e^{-5/2} < s0",
   "s0Alt" -> s0Alt, "s0AltCertificate" -> "sum_{k=0}^{60} (t1/2)^k/k! > 1/s0(t1): e^{-t1/2} < s0(t1)",
   "statementStatus" -> statementStatus, "S3" -> s3Record,
   "assemblyMode" -> runMode <> If[runMode === "local", " (provenance checks against the agents' folders, the reviewers' regenerated files and the project originals were made)",
      " (provenance checks against the originals not available here; they were made in the local run of record)"],
   "conventions" -> <|"s" -> "s = e^{-t/2}", "path" -> "X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3), <alpha_k, d> = d_k = (2,1,1,2,1,1,1,3)",
     "Q" -> "Q_k = e^{-<alpha_k, X(t)>} = e^{i pi marks_k/60} s^(2 d_k)", "r" -> "r = e^{-x_3/2} = e^{i pi/20} s, r^2 = Q_3 (x_3 = t - i pi/10)",
     "kappa" -> "kappa_b = e^{<varpi_b, X(t)>} = e^{L_b t + i pi phaseOverPi_b} exactly", "Log" -> "principal",
     "ell1" -> "ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t)); exp(ell1_b) = kappa_b lambda*_b (1 + c_b)",
     "rho" -> "rho_b = u_b/(kappa_b lambda*_b (1 + c_b)), theta_b = Log rho_b, |theta_b| <= E_b(t)",
     "D" -> "D(Lambda; t) = Disc(u(X(t)) - Lambda e_3), degree 9, leading coefficient a_9 = -337500 (constant); D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t)))"|>,
   "labels" -> labelsOrder, "cornerOfLabel" -> AssociationThread[labelsOrder, cornerNames], "trackerOrder" -> corTab["conventions"]["trackerOrder"],
   "orderByModulus" -> (labelOf /@ order),
   "bounds" -> Association[Table[labelOf[p] -> <|"corner" -> p, "label" -> labelOf[p], "model" -> cor[p]["model"], "arm" -> cor[p]["arm"], "varpi" -> cor[p]["varpi"],
        "level" -> cor[p]["level"], "phaseOverPi" -> cor[p]["phaseOverPi"], "lamstar" -> cor[p]["lambdaStar"], "logLamStarCan" -> cor[p]["logLambdaStarCanonical"],
        "c" -> cor[p]["c"], "cAlongPathS" -> cAlongS[p], "cbar" -> cbar[p], "g" -> cor[p]["g"], "remainderLead" -> cor[p]["remainderLead"],
        "NbNumerical" -> cor[p]["Nb"], "Epoly" -> enc[p]["Epoly"], "Et0" -> Ebar[p], "Estar" -> Estar[p], "Et" -> Join[<|5 -> Ebar[p]|>, Ealt[p]],
        "Et0Up6" -> upR[Ebar[p], 6], "EstarUp6" -> upR[Estar[p], 6], "EtUp6" -> Map[upR[#, 6] &, Join[<|5 -> Ebar[p]|>, Ealt[p]]],
        "ell1" -> ell1Fun[p], "polydisc" -> enc[p]["polydisc"],
        "source" -> <|"agent" -> pinData[p][[1]], "file" -> pinData[p][[1]] <> "/data/" <> pinData[p][[2]], "sha256" -> pinData[p][[3]], "frozenCopy" -> "c1-asm/final/data/" <> pinData[p][[2]]|>|>,
       {p, cornerNames}]],
   "step5" -> <|"levelPairs" -> Table[Join[KeyTake[pr, {"a", "b", "La", "Lb", "y", "U", "deltaA", "deltaB", "margin"}], <|"labelA" -> labelOf[pr["a"]], "labelB" -> labelOf[pr["b"]],
        "EbarSum" -> Ebar[pr["a"]] + Ebar[pr["b"]], "slack" -> pr["margin"] - Ebar[pr["a"]] - Ebar[pr["b"]]|>], {pr, pairs}],
     "delta" -> delta, "cbar" -> cbar, "minSlack" -> Min[slackTab],
     "cPair" -> <|"k" -> kc, "kCertificate" -> "u = 2k^2 - 1 > 0, v = 8u^2 - 5 > 0, v^2 < 5; cos^2(pi/20) = (1 + cos(pi/10))/2, cos^2(pi/10) = (5 + sqrt 5)/8", "LBats0" -> LB0,
       "constant" -> 98/25, "statement" -> "Re(ell1_1(t) - ell1_6(t)) - E_1(t) - E_6(t) >= LB(s0) s >= (98/25) s for all t >= 5 (label 1 = C+, label 6 = C-)"|>|>,
   "rootCount" -> <|"degree" -> "deg_Lambda D <= 9 with a constant Lambda^9 coefficient (HAND, c1-pre REPORT section 3; (2 rho)_3 = 270, (omega_i)_3 = (10,20,30,24,18,12,6,15))",
     "D0" -> "D(0; t) = Delta(X(t)) != 0 for t > 0 (beta . d >= 1)", "a9" -> -337500,
     "a9Sources" -> "the certified exact coefficient file 6d98e6c6 (row 9; crt.log:34; c1-pre steps156-a A6) and, independently, -1/prod lambda*_p(r = 0) forced by (a)"|>,
   "hypotheses" -> {"H1(i = 3): the Levi identity S_3 = w3 + R_3 (Stanage task levi-S3): " <> s3Record["status"],
     "I1 Lemma 0 of LR8/a1 (F0, HAND; the unitriangularity of the tracker's u_i over the orbit sums, USTRUCT (A2))",
     "I2 Disc in Z[y_1..y_8] with Disc(u(X')) = Delta(X') = prod over the 240 roots (1 - e^{<beta, X'>}) (Bourbaki VI.3.4); lem:E8Icover (a) (LR8/pl PL-E8-notes 1.4, reviewed)",
     "I3 the group data, LR8/a1's Levi forms S_i = s_i + R_i for i != 3 (full expansion, bound by sha256), the corner table e8-corners.m 05571af1",
     "I4 for the identification of D with the certificate's polynomial and for the value a_9 only: the certified coefficient files (exact 6d98e6c6 via CRT on the user's T_k data; balls 28904148)"},
   "statement" -> statementText,
   "inputs" -> <|"cornerTable" -> cornerPin, "groupData" -> groupPin, "steps156" -> stepsPin, "levi" -> leviPins, "leviS3Task" -> levi3TaskPin|>,
   "scripts" -> <|"asm8-a.wls" -> hex[asmDir <> "asm8-a.wls"], "corners" -> pinScripts, "other" -> pinExtraScripts,
     "logsOfRecord" -> Association[Table[row[[1]] <> "/" <> row[[2]] -> row[[3]], {row, pinLogs}]]|>|>;
If[writeFiles,
  Global`pkgPut[encOut, outDir <> "e8-enclosures-t5.m"];
  Module[{rb = Global`pkgGet[outDir <> "e8-enclosures-t5.m"]},
   chk["A4: e8-enclosures-t5.m written and re-read: the nine Epoly, Et0, Estar, c, lamstar, ell1 agree exactly with the assembly",
    AssociationQ[rb] && AllTrue[cornerNames, Function[p, Module[{bb = rb["bounds"][labelOf[p]]}, Expand[bb["Epoly"] - enc[p]["Epoly"]] === 0 && bb["Et0"] === Ebar[p] &&
          bb["Estar"] === Estar[p] && Expand[bb["c"] - cor[p]["c"]] === 0 && Expand[bb["lamstar"] - cor[p]["lambdaStar"]] === 0 &&
          canonForm[bb["ell1"][tt] - ell1Canon[p, tt]] === 0]]]]];
  Print["  sha256 of e8-enclosures-t5.m: ", hex[outDir <> "e8-enclosures-t5.m"]],
  Print["  (nowrite: e8-enclosures-t5.m not written)"]];

(* ================================================================================================================================ *)
section["A5  the compact file: coefficients rounded UP to 8 significant digits, dominance, Step 5 again"];
ndC = 8;
Ecomp = Association[Table[p -> Total[(upR[#[[2]], ndC] s^#[[1, 1]]) & /@ CoefficientRules[enc[p]["Epoly"], {s}]], {p, cornerNames}]];
domOK[Ec_, Ex_] := Module[{rc = CoefficientRules[Ec, {s}], rx = CoefficientRules[Ex, {s}]},
   Sort[rc[[All, 1]]] === Sort[rx[[All, 1]]] && AllTrue[rx, Function[rr, Coefficient[Ec, s, rr[[1, 1]]] >= rr[[2]]]]];
Do[chk["A5 " <> p <> ": the compact E_b has the same exponents and every coefficient >= the exact one (so it dominates E_b for all s > 0), non-negative rationals, exponents >= 2 g_b",
   domOK[Ecomp[p], enc[p]["Epoly"]] && validEpoly[Ecomp[p], cor[p]["g"]]], {p, cornerNames}];
EbarC = Map[(# /. s -> s0) &, Ecomp];
EstarC = Association[Table[p -> EbarC[p]/s0^(2 cor[p]["g"]), {p, cornerNames}]];
chk["A5: with the compact polynomials all 35 level pairs still satisfy Ebar_a + Ebar_b < m_ab (exact)", AllTrue[pairs, EbarC[#["a"]] + EbarC[#["b"]] < #["margin"] &]];
chk["A5: with the compact polynomials the C pair still satisfies LB(s0) >= 98/25 (exact)", LBat[s0, Expand[(Ecomp["C+"] + Ecomp["C-"])/s], kc] >= 98/25];
chk["A5: with the compact polynomials E_b(5) < 10^-4 for every b", AllTrue[Values[EbarC], # < 1/10000 &]];
compOut = <|
   "note" -> StringJoin["agent c1-asm (E8 stage C1, lr8c1, asm8-a.wls): COMPACT enclosure data, the E8 analogue of E6's asym-enclosures.m.  ",
     "Every coefficient of the certified E_b (e8-enclosures-t5.m) is rounded UP to 8 significant digits (same exponents; dominance checked exactly, ",
     "so these E_b are valid enclosure radii as well).  For every label b and every t >= t0 = 5: ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t), ",
     "|theta_b(t)| <= E_b(t) <= Et0Up < 10^-4, E_b(t) <= EstarUp e^{-g t}; E_b(t) <= EtUp[t1] for t >= t1; E_b(t) = Epoly with s = e^{-t/2}.  ",
     "ell1_b(t) = level t + i pi phaseOverPi + logLamStarCan + Log(1 + c_b(t)) (principal Log), Q_k = e^{i pi marks_k/60} e^{-d_k t}, marks = (2,4,6,5,4,3,2,3), ",
     "d = (2,1,1,2,1,1,1,3), r = e^{i pi/20} e^{-t/2} (Q_3 = r^2).  The nine sets exp(ell1_b + closed disc(0, E_b)) are pairwise disjoint (by modulus), each contains ",
     "exactly one root of D(.; t) = Disc(u(X(t)) - Lambda e_3), these are all the roots and they are simple.  STATUS: ", statementStatus,
     ".  N_b for the continued logarithms: stage C2 (not in this file)."],
   "t0" -> 5, "s0" -> s0, "s0Alt" -> s0Alt, "roundedTo" -> "8 significant digits, upward", "statementStatus" -> statementStatus, "S3status" -> s3Record["status"], "assemblyMode" -> runMode,
   "labels" -> labelsOrder, "cornerOfLabel" -> AssociationThread[labelsOrder, cornerNames],
   "trackerOrder" -> corTab["conventions"]["trackerOrder"], "orderByModulus" -> (labelOf /@ order),
   "level" -> Association[Table[labelOf[p] -> cor[p]["level"], {p, cornerNames}]],
   "phaseOverPi" -> Association[Table[labelOf[p] -> cor[p]["phaseOverPi"], {p, cornerNames}]],
   "logLamStarCan" -> Association[Table[labelOf[p] -> cor[p]["logLambdaStarCanonical"], {p, cornerNames}]],
   "c" -> Association[Table[labelOf[p] -> cor[p]["c"], {p, cornerNames}]],
   "cAlongPathS" -> Association[Table[labelOf[p] -> cAlongS[p], {p, cornerNames}]],
   "g" -> Association[Table[labelOf[p] -> cor[p]["g"], {p, cornerNames}]],
   "remainderLead" -> Association[Table[labelOf[p] -> cor[p]["remainderLead"], {p, cornerNames}]],
   "ell1" -> Association[Table[labelOf[p] -> ell1Fun[p], {p, cornerNames}]],
   "Epoly" -> Association[Table[labelOf[p] -> Ecomp[p], {p, cornerNames}]],
   "Et0Up" -> Association[Table[labelOf[p] -> upR[EbarC[p], 6], {p, cornerNames}]],
   "EstarUp" -> Association[Table[labelOf[p] -> upR[EstarC[p], 6], {p, cornerNames}]],
   "EtUp" -> Association[Table[labelOf[p] -> Association[Table[x -> upR[Ecomp[p] /. s -> If[x === 5, s0, s0Alt[x]], 6], {x, Join[{5}, tAlt]}]], {p, cornerNames}]],
   "cPairConstant" -> 98/25, "source" -> "c1-asm/data/e8-enclosures-t5.m"|>;
If[writeFiles,
  Global`pkgPut[compOut, outDir <> "e8-enclosures-compact-t5.m"];
  Module[{rb = Global`pkgGet[outDir <> "e8-enclosures-compact-t5.m"]},
   chk["A5: e8-enclosures-compact-t5.m written and re-read: its Epoly dominate the exact ones, and Et0Up >= E_b(s0), EstarUp >= E_b(s0)/s0^(2 g), EtUp[t1] >= E_b(s0(t1)) for the compact Epoly",
    AssociationQ[rb] && AllTrue[cornerNames, Function[p, Module[{ec = rb["Epoly"][labelOf[p]]}, domOK[ec, enc[p]["Epoly"]] &&
          rb["Et0Up"][labelOf[p]] >= (ec /. s -> s0) && rb["EstarUp"][labelOf[p]] >= (ec /. s -> s0)/s0^(2 cor[p]["g"]) &&
          AllTrue[tAlt, rb["EtUp"][labelOf[p]][#] >= (ec /. s -> s0Alt[#]) &]]]]]];
  Print["  sha256 of e8-enclosures-compact-t5.m: ", hex[outDir <> "e8-enclosures-compact-t5.m"]],
  Print["  (nowrite: the compact file not written)"]];
Print["  label  corner  compact E_b (8 digits, up)"];
Do[Print["  ", StringPadRight[labelOf[p], 6], " ", StringPadRight[p, 7],
   StringRiffle[(sfE[#[[2]]] <> " s^" <> ToString[#[[1, 1]]]) & /@ SortBy[CoefficientRules[Ecomp[p], {s}], #[[1, 1]] &], " + "]], {p, cornerNames}];
Print["  label  corner  E_b(5) <= (compact, 6 up)   Estar_b <= (compact, 6 up)   E_b(6) <= (compact, 6 up)"];
Do[Print["  ", StringPadRight[labelOf[p], 6], " ", StringPadRight[p, 7], StringPadRight[sfE[compOut["Et0Up"][labelOf[p]]], 28], StringPadRight[sfE[compOut["EstarUp"][labelOf[p]]], 29],
   sfE[compOut["EtUp"][labelOf[p]][6]]], {p, cornerNames}];

(* ================================================================================================================================ *)
section["A6  controls (each must fail the check it targets)"];
(* binding *)
Module[{ba = Global`pkgReadByteArray[finDir <> "data/enc-E2E1.m"], bl, b2, h2},
  bl = Normal[ba]; b2 = ReplacePart[bl, 200 -> If[bl[[200]] == 49, 50, 49]];
  h2 = IntegerString[Hash[ByteArray[b2], "SHA256"], 16, 64];
  chk["A6 (setup): Hash of the byte array equals FileHash for the unmodified file (so the next control measures the bytes)", IntegerString[Hash[ba, "SHA256"], 16, 64] === pinData["E2&E1"][[3]]];
  ctrl["A6: a copy of enc-E2E1.m with ONE byte changed is rejected by the pin (its sha256 differs)", h2 =!= pinData["E2&E1"][[3]]]];
ctrl["A6: c1-a4's information files enc-p7-info-t19o4-n6.m (status CERTIFIED-LOCAL, t0 = 19/4) and enc-p7-info-t9o2-n6.m (status FAILED) are rejected by the pin (v-att F3)",
  hex[finDir <> "controls/enc-p7-info-t19o4-n6.m"] =!= pinData["p7"][[3]] && hex[finDir <> "controls/enc-p7-info-t9o2-n6.m"] =!= pinData["p7"][[3]] &&
   Global`pkgGet[finDir <> "controls/enc-p7-info-t19o4-n6.m"]["status"] === "CERTIFIED-LOCAL"];
ctrl["A6: v-att's TA7 file (status CERTIFIED-LOCAL, written by a run that ended SOME CHECKS FAILED) is rejected by the pin, and its log is rejected by the log check (v-att F1)",
  Global`pkgGet[finDir <> "controls/TA7-enc-E2E1.m"]["status"] === "CERTIFIED-LOCAL" && hex[finDir <> "controls/TA7-enc-E2E1.m"] =!= pinData["E2&E1"][[3]] &&
   ! logPasses[finDir <> "controls/TA7-cub-b.log", "cub-b.wls", {"t0 = 5"}]];
ctrl["A6: v-att's TA2 file (a tampered R_3 term, from a run that PASSED) is rejected by the recorded-input check (its e8-levi-3.m sha256 is not LR8/a1's) and by the pin (v-att F2)",
  normInputs[Global`pkgGet[finDir <> "controls/TA2-enc-Cminus.m"]] =!= expectedInputs && hex[finDir <> "controls/TA2-enc-Cminus.m"] =!= pinData["C-"][[3]] &&
   logPasses[finDir <> "controls/TA2-c8n-b.log", "c8n-b.wls", {"t0 = 5"}]];
ctrl["A6: a log whose header names another script is rejected (c8n-b.log presented as the log of cub-b.wls)", ! logPasses[finDir <> "logs/c1-node/c8n-b.log", "cub-b.wls", {}]];
(* the S_3 binder *)
ctrl["A6 S_3: the S_4 result of the same task script (identity True, orbit 4, Levi sha f87586e3) is rejected", ! s3ResultOK[Global`pkgGet[finDir <> "controls/levi-S4-result.m"]]];
ctrl["A6 S_3: the S_4 CONTROL result (identity False) is rejected", ! s3ResultOK[Global`pkgGet[finDir <> "controls/levi-S4-result-CONTROL.m"]]];
ctrl["A6 S_3: the S_3 PILOT record (first 3000 monomials, no identity) is rejected", ! s3ResultOK[Global`pkgGet[finDir <> "controls/levi-S3-pilot-3000.m"]]];
ctrl["A6 S_3: the passing S_4 log (PASS L2 for S_4, ALL CHECKS PASSED) is rejected as the S_3 log", ! s3LogOK[logLines[finDir <> "controls/levi-S4-part2-resume.log"]]];
ctrl["A6 S_3: the S_4 control log (FAIL lines, SOME CHECKS FAILED) is rejected", ! s3LogOK[logLines[finDir <> "controls/levi-S4-control-skip.log"]]];
ctrl["A6 S_3: a synthetic S_3 record with scriptSha of another script is rejected", ! s3ResultOK[Join[s3Expected, <|"scriptSha" -> leviPins[[3]]|>]]];
ctrl["A6 S_3: a synthetic S_3 log with every PASS line but without the comparison line 'difference: 0' is rejected",
  ! s3LogOK[Join[{"[tc-launch] synthetic", "  wrote OUT/levi-S3-result.m"}, s3LinesNeeded]]];
(* conventions *)
ctrl["A6: a wrong first correction (C-: c = +r (Q2 + Q4 + Q8), the C+ one) is rejected by the cb check", Expand[(r (Qv[2] + Qv[4] + Qv[8])) - cor["C-"]["c"]] =!= 0];
ctrl["A6: a wrong critical value (E2&E1: lambda* = +1/4) is rejected by the lamstar check", Expand[1/4 - cor["E2&E1"]["lambdaStar"]] =!= 0];
ctrl["A6: an ell1 shifted by 2 pi i (another branch, E6&E7) is rejected by the exact ell1 check", canonForm[(fileEll1[enc["E6&E7"], tt] + 2 Pi I) - ell1Canon["E6&E7", tt]] =!= 0];
ctrl["A6: an ell1 with Log(1 - c) in place of Log(1 + c) (E4&E5, the expression form) is rejected by the exact ell1 check",
  canonForm[(fileEll1[enc["E4&E5"], tt] /. Log[z_ /; ! FreeQ[z, tt]] :> Log[2 - z]) - ell1Canon["E4&E5", tt]] =!= 0];
ctrl["A6: an ell1 with the phase convention Q_k = e^{i pi marks_k/120 - d_k t} (half the phase) is rejected (p7)",
  canonForm[(cor["p7"]["level"] tt + I Pi cor["p7"]["phaseOverPi"] + cor["p7"]["logLambdaStarCanonical"] + Log[1 + (cor["p7"]["c"] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/120 - dd[[k]] tt], {k, 8}])]) - ell1Canon["p7", tt]] =!= 0];
ctrl["A6: an ell1 with log(256/27) replaced by its E7 neighbour log(27/4) (E6&E7) is rejected (the prime-log canonical form separates them)",
  canonForm[(fileEll1[enc["E6&E7"], tt] /. Log[256/27] -> Log[27/4]) - ell1Canon["E6&E7", tt]] =!= 0];
ctrl["A6: an Epoly with an extra term of order 2 g_b - 1 (E4&E5: + s^3) is rejected", ! validEpoly[enc["E4&E5"]["Epoly"] + s^3, cor["E4&E5"]["g"]]];
ctrl["A6: an Epoly with a negative coefficient (p7: - s^7) is rejected", ! validEpoly[enc["p7"]["Epoly"] - s^7, cor["p7"]["g"]]];
ctrl["A6: s0 = 82084/1000000 (below e^{-5/2}) is not certified for t0 = 5", ! s0cert[5, 82084/1000000]];
ctrl["A6: s0(6) = 49787/1000000 (below e^{-3}) is not certified for t = 6", ! s0cert[6, 49787/1000000]];
(* Step 5 *)
Module[{pm = First[MinimalBy[pairs, #["margin"] &]]},
  ctrl["A6: with Ebar = m_ab/2 on both corners of the smallest margin (" <> pm["a"] <> ", " <> pm["b"] <> ") the strict separation inequality fails", ! (pm["margin"]/2 + pm["margin"]/2 < pm["margin"])]];
Module[{lev2 = lev, pr2},
  lev2["E4&E5"] = 200; pr2 = SelectFirst[mkPairs[lev2], Sort[{#["a"], #["b"]}] === Sort[{"E2&E1", "E4&E5"}] &];
  ctrl["A6: with E4&E5 put on the level 200 of E2&E1 their margin is negative (the level separation is what separates them)", pr2["margin"] < 0]];
ctrl["A6: the false bound cos(pi/20) > 98770/100000 is rejected by the squaring certificate", ! cosCert[98770/100000]];
ctrl["A6: with E_1, E_6 both enlarged by 100 s^5 the C-pair inequality LB(s0) >= 98/25 fails (the check is not vacuous)",
  ! (LBat[s0, Expand[(enc["C+"]["Epoly"] + enc["C-"]["Epoly"] + 200 s^5)/s], kc] >= 98/25)];
ctrl["A6: the root-count numbers: n = 9 e_3 + e_7 violates the alpha_3 bound (270 + 6 > 270), and with lambda*_{p7} = -256/3125 the product is not 1/337500",
  9 fw[[3, 3]] + fw[[7, 3]] > twoRho[[3]] && (Times @@ ((If[# === "p7", -256/3125, cor[#]["lambdaStar"] /. r -> 0]) & /@ cornerNames)) =!= 1/337500];
ctrl["A6: a compact E_b whose leading coefficient is rounded DOWN (C-: the exact coefficient minus 10^-9) fails the dominance check",
  ! domOK[Ecomp["C-"] - (Coefficient[Ecomp["C-"], s, 5] - (Coefficient[enc["C-"]["Epoly"], s, 5] - 1/10^9)) s^5, enc["C-"]["Epoly"]]];
ctrl["A6: the label/corner check rejects a swapped C pair (the C+ file read as C-)", ! (enc["C+"]["corner"] === "C-" && enc["C+"]["label"] === cor["C-"]["label"])];

summaryExit[];
