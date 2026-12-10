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
(* bind-s3.wls -- agent bind (lr8c1/post-s3), 15 Oct 2026.  STEP (4) OF THE TASK bind: THE S_3 BINDING OF RECORD, closing v-final's F2.
   v-final F2 (NOTE): asm8-a.wls's S_3 log binder (A0s) requires the S_3-specific lines but NOT (i) the log's own "script ... sha256" line,
   (ii) its "PASS  input e8-levi-3.m" line, (iii) that the log and the result come from the same run; v-final's MOCK (S_4 header lines with
   the S_3 L2 lines) was accepted.  This script checks those ties itself, for the copy-back P/cluster/e8-lr-c1 of the Stanage run:
     P   the frozen pins: levi-S3.wls cbd952ba, e8-levi-3.m f28d8e18, e8-group-data.m 4a106673 are the pins written in the pinned scripts
         (levi-S3.wls itself, asm8-a.wls 90703e53, check-c1.wls ea41b5a2) and in LR8/a1 REPORT; the project originals and the bundle's
         shipped copies have them.
     R   the result record levi-S3-result.m: identity True, control none, the counts, the three sha256, no earlier runs.
     L1  the log's script line: sha256 = the pin = the result's scriptSha; the path is the bundle's tasks/levi-S3/levi-S3.wls.
     L2  the log's input lines: "PASS  input e8-levi-3.m ... (sha256 f28d8e189a2640ed...)" and "PASS  input e8-group-data.m ... (4a1066735fd39e54...)",
         = the result's leviSha/groupSha and the pins (16-hex prefixes as printed; the pinned script compares the FULL sha256 with its embedded
         pins, checked in P, and exits 2 otherwise), and no input line of another orbit.
     L3  the Levi-file lines (key i = 3; 12134 monomials).  L4  the orbit line, "difference: 0", the two "PASS  L2:" lines, exactly once each.
     L5  exactly one "wrote" line, = the log's outdir + "/levi-S3-result.m", the outdir and datadir being the bundle's results/levi-S3/out and
         tasks/levi-S3/data under the same bundle root as the script; this is the relative path of the copied-back result.
     L6  7 PASS lines, no FAIL line, SUMMARY "7 passed, 0 failed", last line ALL CHECKS PASSED; no resume / stop / pilot / budget / control /
         launcher-limit line; "no valid checkpoint: starting from block 1"; the launcher and args lines: orbit 3, no control/limit/stopAfter.
     T1-T8  the log and the result come from ONE run: the monomial-list hash; the five checkpoint records (block, terms, MB exact; seconds
         within 0.02); the last block line; the expansion, orbit-sum and comparison seconds (log = the result's value rounded to 0.1); the run
         time and memory of the SUMMARY; the header's machine and version; header date + secondsThisRun = the result's date (within 2 s);
         the start marker logs/levi-S3.log.started.
     V1-V5  VERDICT.txt (VERIFIED; its two sha256 = the files' sha256 = the pins cd790280, 66eea9aa), the DONE marker, OUTPUT-SHA256SUMS.txt,
         the cluster's and the desktop rerun's check-c1.m, and the new e8-enclosures-t5.m / -compact-t5.m (S3 BOUND with the same sha256).
   CONTROLS (altered copies written to bind/controls/, and the real control runs): each must be rejected by the targeted test.  v-final's MOCK
   must be REJECTED here, while asm8-a's own predicates (copied verbatim) accept it (F2 reproduced).
   Writes only into bind/controls/.  Reads P and LR8C1 (read only).  Paths: this script's folder is bind/scripts. *)
$HistoryLength = 0;
T0 = AbsoluteTime[];
here = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"]; If[! StringEndsQ[here, "/"], here = here <> "/"];
bindDir = StringReplace[Global`pkgParentDirectory[here], "\\" -> "/"] <> "/";
lr8c1Dir = StringReplace[Global`pkgParentDirectory[Global`pkgParentDirectory[bindDir]], "\\" -> "/"] <> "/";
projDir = (Global`pkgVProj <> "/");
cpDir = projDir <> "cluster/e8-lr-c1/";
ctlDir = bindDir <> "controls/";
If[! Global`pkgDirectoryQ[ctlDir], Global`pkgCreateDirectory[ctlDir, CreateIntermediateDirectories -> True]];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
hex[f_] := If[StringQ[f] && Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
logLines[f_] := If[StringQ[f] && Global`pkgFileExistsQ[f], StringSplit[StringReplace[Global`pkgReadString[f], "\r" -> ""], "\n"], {}];
firstOr[l_, d_] := If[ListQ[l] && Length[l] > 0, l[[1]], d];
writeRaw[f_, str_String] :=Module[{st = Global`pkgOpenWrite[f, BinaryFormat -> True]}, BinaryWrite[st, ToCharacterCode[str, "ISO8859-1"]]; Close[st]; f];
Print["bind-s3.wls   ", DateString[], "   ", $Version];
Print["  sha256 of this script: ", hex[here <> "bind-s3.wls"]];
Print["  copy-back ", cpDir, ";  bind ", bindDir, ";  LR8C1 ", lr8c1Dir];

(* ---------------- the frozen pins ---------------- *)
scriptPin = "cbd952bac8a7c3544bf65908db654034787fbb5dc13df27138bc7374001ba13a";
leviPin3 = "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a";
leviPin4 = "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0";
groupPin = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
resPin = "cd7902805ae1fd424b6b58b663323c8d8d4d915c8280c49be0006f8c1ee1cd93";   (* the task brief's sha256 of levi-S3-result.m *)
logPin = "66eea9aa6321747fe4ec94113ea7e233e14309195da743b98ef026cdfbc126ac";   (* the task brief's sha256 of logs/levi-S3.log *)
asmPin = "90703e53970125e9f82d42ac734e935c078f1556ec4c19c3e6ca9aef0362e2ea"; checkPin = "ea41b5a2682e72d7871989424311d8116ee6c83897b1364fd3c0bf1b884834ea";

Print[""]; Print["=== P  the frozen pins and where they are written"];
fTask = cpDir <> "tasks/levi-S3/levi-S3.wls"; fAsm = bindDir <> "asm/asm8-a.wls"; fChk = bindDir <> "scripts/check-c1.wls";
chk["P: the copy-back's task script tasks/levi-S3/levi-S3.wls has the pin cbd952ba...; c1-pre's original (LR8C1) and the archived copy (P/work/route2e8/lr8c1) too",
  hex[fTask] === scriptPin && hex[lr8c1Dir <> "c1-pre/stanage/levi-S3/levi-S3.wls"] === scriptPin && hex[projDir <> "work/route2e8/lr8c1/c1-pre/stanage/levi-S3/levi-S3.wls"] === scriptPin];
chk["P: the byte copies of asm8-a.wls (90703e53) and check-c1.wls (ea41b5a2) used here have their pinned sha256", hex[fAsm] === asmPin && hex[fChk] === checkPin];
Module[{tx = Global`pkgReadString[fTask], ls, gs},
  ls = StringCases[firstOr[StringCases[tx, RegularExpression["leviSha = \\{[^}]*\\};"]], ""], RegularExpression["\"([0-9a-f]{64})\""] :> "$1"];
  gs = StringCases[tx, RegularExpression["groupSha = \"([0-9a-f]{64})\";"] :> "$1"];
  chk["P: levi-S3.wls (cbd952ba) embeds the eight Levi pins with e8-levi-3.m = f28d8e18..., e8-levi-4.m = f87586e3..., and groupSha = 4a106673... (the FULL sha256 its 'PASS  input' lines compare)",
   Length[ls] == 8 && ls[[3]] === leviPin3 && ls[[4]] === leviPin4 && gs === {groupPin}];
  chk["P: levi-S3.wls prints 'PASS  input e8-levi-<i>.m' only if the full sha256 equals the pin (sha[leviFile] === leviSha[[orbit]], else Exit[2]); likewise the group file",
   StringContainsQ[tx, "If[! chk[\"input e8-levi-\" <> ToString[orbit] <> \".m is agent lr's file (sha256 \" <> StringTake[leviSha[[orbit]], 16] <> \"...)\", sha[leviFile] === leviSha[[orbit]]], Exit[2]];"] &&
    StringContainsQ[tx, "If[! chk[\"input e8-group-data.m is the project's file (sha256 4a1066735fd39e54...)\", sha[groupFile] === groupSha], Exit[2]];"] &&
    StringContainsQ[tx, "\"scriptSha\" -> sha[scriptPath]"] && StringContainsQ[tx, "Print[\"  script \", scriptPath, \"   sha256 \", sha[scriptPath]];"] &&
    StringContainsQ[tx, "sha[f_] := IntegerString[FileHash[f, \"SHA256\"], 16, 64];"]]];
Module[{tx = Global`pkgReadString[fAsm], lp},
  lp = StringCases[firstOr[StringCases[tx, RegularExpression["leviPins = \\{[^}]*\\};"]], ""], RegularExpression["\"([0-9a-f]{64})\""] :> "$1"];
  chk["P: asm8-a.wls (90703e53) pins the same: levi3TaskPin = cbd952ba..., leviPins[[3]] = f28d8e18..., groupPin = 4a106673...",
   Length[lp] == 8 && lp[[3]] === leviPin3 && StringContainsQ[tx, "levi3TaskPin = \"" <> scriptPin <> "\";"] && StringContainsQ[tx, "groupPin = \"" <> groupPin <> "\";"]]];
Module[{tx = Global`pkgReadString[fChk]},
  chk["P: check-c1.wls (ea41b5a2) pins the same: scriptShaX, groupShaX, leviShaX 3 -> f28d8e18..., 4 -> f87586e3...",
   StringContainsQ[tx, "scriptShaX = \"" <> scriptPin <> "\";"] && StringContainsQ[tx, "groupShaX = \"" <> groupPin <> "\";"] &&
    StringContainsQ[tx, "leviShaX = <|3 -> \"" <> leviPin3 <> "\", 4 -> \"" <> leviPin4 <> "\"|>;"]]];
chk["P: the originals have the pins: agent lr's P/work/route2e8/s0/lr/data/e8-levi-3.m (f28d8e18), e8-levi-4.m (f87586e3), the project's P/scripts/data/e8/e8-group-data.m (4a106673)",
  hex[projDir <> "work/route2e8/s0/lr/data/e8-levi-3.m"] === leviPin3 && hex[projDir <> "work/route2e8/s0/lr/data/e8-levi-4.m"] === leviPin4 && hex[projDir <> "scripts/data/e8/e8-group-data.m"] === groupPin];
chk["P: the bundle's shipped copies in the copy-back have the pins (tasks/levi-S3/data/e8-levi-3.m, e8-levi-4.m, e8-group-data.m)",
  hex[cpDir <> "tasks/levi-S3/data/e8-levi-3.m"] === leviPin3 && hex[cpDir <> "tasks/levi-S3/data/e8-levi-4.m"] === leviPin4 && hex[cpDir <> "tasks/levi-S3/data/e8-group-data.m"] === groupPin];
chk["P: LR8/a1 REPORT (P/work/route2e8/lr8/a1/REPORT.txt, the record of the Levi forms and the group data) writes the full f28d8e18... and 4a106673...",
  Module[{tx = Global`pkgReadString[projDir <> "work/route2e8/lr8/a1/REPORT.txt"]}, StringContainsQ[tx, leviPin3] && StringContainsQ[tx, groupPin]]];

(* ---------------- the binder ---------------- *)
months = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};
tsec[str_String] := Quiet[Check[Module[{p = StringSplit[str], hms}, hms = ToExpression /@ StringSplit[p[[5]], ":"];
     AbsoluteTime[{ToExpression[p[[4]]], First[Flatten[Position[months, p[[3]]]]], ToExpression[p[[2]]], hms[[1]], hms[[2]], hms[[3]]}]], $Failed]];
tsec[_] := $Failed;
num[x_String] := Quiet[Check[ToExpression[x], $Failed]];
one[ls_, rx_, f_] := Module[{m = Flatten[StringCases[#, RegularExpression[rx] :> f] & /@ ls, 1]}, If[Length[m] == 1, First[m], $Failed]];   (* f: the strings "$1", ... only *)
numL[x_] := If[ListQ[x], num /@ x, If[StringQ[x], num[x], $Failed]];
cnt[ls_, pre_] := Count[ls, x_String /; StringStartsQ[x, pre]];
l2a = "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)";
l2b = "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)";
lOrb = "PASS  the orbit of omega_3 has the orbit size 483840 and distinct weights";
lIn3 = "PASS  input e8-levi-3.m is agent lr's file (sha256 " <> StringTake[leviPin3, 16] <> "...)";
lInG = "PASS  input e8-group-data.m is the project's file (sha256 " <> StringTake[groupPin, 16] <> "...)";
(* F = <|res, log, verdict, done, sums, started, enc, encC|> (file paths) -> an Association of named tests *)
bindS3[F_] := Module[{r = If[Global`pkgFileExistsQ[F["res"]], Quiet[Global`pkgGet[F["res"]]], $Failed], ls = logLines[F["log"]], nonEmpty, R, L1, L2, L3, L4, L5, L6, T1, T2, T3, T4, T5, T6, T7, T8,
    V1, V2, V3, V4, V5, scr, dirs, root, hdr, s3l, ckL, exL, orL, dfL, smL, tcL, argL, ver, vtx, vr, vl, dn, sums, enc, encC, ccl, ccr, st, hR, hL},
   If[! AssociationQ[r], r = <||>];
   nonEmpty = Select[ls, StringTrim[#] =!= "" &];
   hR = hex[F["res"]]; hL = hex[F["log"]];
   R = TrueQ[r["orbit"] === 3 && r["identity"] === True && r["control"] === "none" && r["monomials"] === 12134 && r["orbitTerms"] === 483840 &&
      r["expandedTerms"] === 483840 && r["peakPartialTerms"] === 483840 && r["swell"] === 59082082 && r["block"] === 500 && r["maxSwell"] === 200000 && r["merge"] === 10 &&
      r["leviSha"] === leviPin3 && r["groupSha"] === groupPin && r["scriptSha"] === scriptPin && r["secondsEarlierRuns"] === 0];
   scr = one[ls, "^  script (.+)   sha256 ([0-9a-f]{64})$", {"$1", "$2"}];
   dirs = one[ls, "^  datadir (.+);  outdir (.+);  ckptdir (.+)$", {"$1", "$2", "$3"}];
   root = If[ListQ[dirs] && StringEndsQ[dirs[[2]], "/results/levi-S3/out"], StringDrop[dirs[[2]], -StringLength["/results/levi-S3/out"]], $Failed];
   L1 = TrueQ[ListQ[scr] && scr[[2]] === scriptPin && scr[[2]] === r["scriptSha"] && StringQ[root] && scr[[1]] === root <> "/tasks/levi-S3/levi-S3.wls" &&
      StringEndsQ[root, "/e8-lr-c1"] && cnt[ls, "  script "] == 1];
   L2 = TrueQ[Count[ls, lIn3] == 1 && Count[ls, lInG] == 1 && StringTake[r["leviSha"], 16] === StringTake[leviPin3, 16] && StringTake[r["groupSha"], 16] === StringTake[groupPin, 16] &&
      cnt[ls, "PASS  input e8-levi-"] == 1 && cnt[ls, "PASS  input "] == 2 && cnt[ls, "FAIL  input"] == 0];
   L3 = TrueQ[Count[ls, "PASS  the Levi file is the form of S_3 (key i)"] == 1 &&
      Count[ls, "PASS  the 12134 terms of the expanded s_3 + R_3 are monomials (free of Plus) and sum to it"] == 1];
   L4 = TrueQ[Count[ls, lOrb] == 1 && Count[ls, l2a] == 1 && Count[ls, l2b] == 1 && cnt[ls, "  difference: "] == 1 && cnt[ls, "  difference: 0  ("] == 1];
   L5 = TrueQ[StringQ[root] && cnt[ls, "  wrote "] == 1 && MemberQ[ls, "  wrote " <> dirs[[2]] <> "/levi-S3-result.m"] && dirs[[1]] === root <> "/tasks/levi-S3/data" &&
      dirs[[3]] === root <> "/results/levi-S3/ckpt" && StringEndsQ[F["res"], "/results/levi-S3/out/levi-S3-result.m"]];
   tcL = one[ls, "^\\[tc-launch\\] running levi-S3\\.wls with args \\{(.*)\\} under a hard limit of (\\d+) s$", "$1"];
   argL = one[ls, "^  args <\\|.*\\|>;  (orbit .*)$", "$1"];
   L6 = TrueQ[cnt[ls, "PASS  "] == 7 && cnt[ls, "FAIL"] == 0 && Count[ls, "SOME CHECKS FAILED"] == 0 && nonEmpty =!= {} && Last[nonEmpty] === "ALL CHECKS PASSED" &&
      Count[ls, "ALL CHECKS PASSED"] == 1 && cnt[ls, "=== SUMMARY  checks: 7 passed, 0 failed;"] == 1 &&
      ! AnyTrue[ls, StringStartsQ[#, "  RESUMED" | "TEST STOP" | "PILOT DONE" | "BUDGET REACHED" | "  CONTROL:" | "[tc-launch] HARD TIME LIMIT" | "[tc-launch] MEMORY LIMIT" | "[tc-launch] ABNORMAL END"] &] &&
      Count[ls, "  no valid checkpoint: starting from block 1"] == 1 &&
      StringQ[tcL] && StringContainsQ[tcL, "orbit=3,"] && ! StringContainsQ[tcL, "control=" | "limit=" | "stopAfter=" | "resume="] &&
      StringQ[argL] && StringStartsQ[argL, "orbit 3, block 500, maxswell 200000, merge 10, "] && StringEndsQ[argL, ", stopAfter Infinity, limit Infinity, control none, resume True"]];
   s3l = one[ls, "^  S_3: (\\d+) monomials \\(s_i \\+ R_i\\), total swell (\\d+) generated terms; monomial-list hash ([0-9a-f]{64})", {"$1", "$2", "$3"}];
   T1 = TrueQ[ListQ[s3l] && num[s3l[[1]]] === r["monomials"] && num[s3l[[2]]] === r["swell"] && s3l[[3]] === r["monHash"]];
   ckL = Flatten[StringCases[#, RegularExpression["^  checkpoint after block (\\d+) \\((\\d+) monomials\\): (\\d+) terms, ([0-9.]+) MB, written in ([0-9.]+) s"] :>
          {num["$1"], num["$2"], num["$3"], num["$4"], num["$5"]}] & /@ ls, 1];
   T2 = TrueQ[ListQ[r["checkpoints"]] && Length[ckL] == Length[r["checkpoints"]] == 5 &&
      AllTrue[Range[Length[ckL]], Function[k, Module[{a = ckL[[k]], b = r["checkpoints"][[k]]}, a[[1]] === b[[1]] && a[[3]] === b[[3]] && Abs[a[[4]] - b[[4]]] < 10^-9 &&
          Abs[a[[5]] - b[[2]]] <= 0.02 + 10^-9]]]];
   T3 = TrueQ[cnt[ls, "  block 304/304: monomials ..12134, partial sum 483840 terms (+ 0 pending), swell done 59082082,"] == 1 &&
      Count[ls, "  304 blocks (at most 500 monomials and 200000 generated terms each); the block results are summed in groups of 10 before they are added to the partial sum; checkpoint every >= 2000 monomials"] == 1];
   exL = one[ls, "^  expansion of blocks 1\\.\\.304 in this run: ([0-9.]+) s for (\\d+) generated terms .*; partial sum (\\d+) terms, largest (\\d+)", {"$1", "$2", "$3", "$4"}]; exL = numL[exL];
   orL = numL[one[ls, "^  orbit of omega_3: (\\d+) weights, orbit sum (\\d+) terms, ([0-9.]+) s", {"$1", "$2", "$3"}]];
   dfL = numL[one[ls, "^  difference: 0  \\(([0-9.]+) s\\)$", "$1"]];
   T4 = TrueQ[ListQ[exL] && ListQ[orL] && NumberQ[dfL] && Abs[exL[[1]] - r["expansionSecondsThisRun"]] <= 0.051 && exL[[2]] === r["swell"] && exL[[3]] === r["expandedTerms"] &&
      exL[[4]] === r["peakPartialTerms"] && orL[[1]] === 483840 && orL[[2]] === r["orbitTerms"] && Abs[orL[[3]] - r["orbitSumSeconds"]] <= 0.051 && Abs[dfL - r["compareSeconds"]] <= 0.051];
   smL = one[ls, "^=== SUMMARY  checks: (\\d+) passed, (\\d+) failed;  run time ([0-9.]+) s \\(earlier runs ([0-9.]+) s\\);  max memory ([0-9.]+) MB$", {"$3", "$4", "$5"}]; smL = numL[smL];
   T5 = TrueQ[ListQ[smL] && -0.051 <= smL[[1]] - r["secondsThisRun"] <= 1 && smL[[2]] == 0 && Abs[smL[[3]] - r["maxMemMB"]] <= 1];
   hdr = one[ls, "^levi-S3\\.wls   (.+?)   (.+)   machine (\\S+)   processors (\\d+)$", {"$1", "$2", "$3"}];
   T6 = TrueQ[ListQ[hdr] && hdr[[2]] === r["version"] && hdr[[3]] === r["machine"]];
   T7 = TrueQ[ListQ[hdr] && NumberQ[tsec[hdr[[1]]]] && NumberQ[tsec[r["date"]]] && Abs[(tsec[r["date"]] - tsec[hdr[[1]]]) - r["secondsThisRun"]] <= 2];
   st = logLines[F["started"]];
   T8 = TrueQ[ListQ[hdr] && Length[st] >= 1 && st[[1]] === "started " <> hdr[[1]] <> " on " <> r["machine"] <> ", Wolfram " <> r["version"]];
   vtx = logLines[F["verdict"]]; vtx = Select[vtx, StringTrim[#] =!= "" &];
   vr = If[Length[vtx] == 1, StringCases[vtx[[1]], RegularExpression["levi-S3-result\\.m sha256 ([0-9a-f]{64})"] :> "$1"], {}];
   vl = If[Length[vtx] == 1, StringCases[vtx[[1]], RegularExpression["logs/levi-S3\\.log sha256 ([0-9a-f]{64})"] :> "$1"], {}];
   V1 = TrueQ[Length[vtx] == 1 && StringStartsQ[vtx[[1]], "VERIFIED  e8-lr-c1: S_3(Q, w) = w3 + R_3 PROVED by full expansion"] && vr === {hR} && vl === {hL} &&
      hR === resPin && hL === logPin && StringEndsQ[vtx[[1]], "Tasks: levi-S3 PASSED; levi-S4 PASSED; levi-S4-ctl FAILED AS REQUIRED; levi-S3-ctl FAILED AS REQUIRED"]];
   dn = logLines[F["done"]];
   V2 = TrueQ[Length[dn] >= 3 && StringStartsQ[dn[[1]], "PASSED "] && StringContainsQ[dn[[1]], "host " <> r["machine"] <> "."] && StringEndsQ[dn[[1]], "exit 0"] &&
      dn[[2]] === hR <> "  results/levi-S3/out/levi-S3-result.m" && dn[[3]] === hL <> "  logs/levi-S3.log"];
   sums = logLines[F["sums"]];
   V3 = TrueQ[MemberQ[sums, hR <> "  results/levi-S3/out/levi-S3-result.m"] && MemberQ[sums, hL <> "  logs/levi-S3.log"] &&
      MemberQ[sums, hex[F["verdict"]] <> "  results/VERDICT.txt"] && MemberQ[sums, hex[F["done"]] <> "  results/levi-S3/DONE"]];
   ccl = Quiet[Global`pkgGet[cpDir <> "results/check-c1.m"]]; ccr = Quiet[Global`pkgGet[bindDir <> "check-rerun/check-c1.m"]];
   V4 = TrueQ[AssociationQ[ccl] && AssociationQ[ccr] && AllTrue[{ccl, ccr}, Function[cc, cc["verified"] === True && cc["s3IdentityProved"] === True &&
         cc["tasks"]["levi-S3"]["resultSha"] === hR && cc["tasks"]["levi-S3"]["logSha"] === hL && cc["tasks"]["levi-S3"]["status"] === "PASSED" && cc["checks"]["failed"] === 0]]];
   enc = Quiet[Global`pkgGet[F["enc"]]]; encC = Quiet[Global`pkgGet[F["encC"]]];
   V5 = TrueQ[AssociationQ[enc] && AssociationQ[encC] && enc["S3"]["status"] === "BOUND" && enc["S3"]["resultSha256"] === hR && enc["S3"]["logSha256"] === hL &&
      vr === {enc["S3"]["resultSha256"]} && vl === {enc["S3"]["logSha256"]} && StringStartsQ[enc["statementStatus"], "UNCONDITIONAL"] &&
      encC["S3status"] === "BOUND" && StringStartsQ[encC["statementStatus"], "UNCONDITIONAL"]];
   <|"R" -> R, "L1" -> L1, "L2" -> L2, "L3" -> L3, "L4" -> L4, "L5" -> L5, "L6" -> L6, "T1" -> T1, "T2" -> T2, "T3" -> T3, "T4" -> T4, "T5" -> T5, "T6" -> T6, "T7" -> T7, "T8" -> T8,
    "V1" -> V1, "V2" -> V2, "V3" -> V3, "V4" -> V4, "V5" -> V5|>];
accepted[a_] := AllTrue[Values[a], TrueQ];
desc = <|"R" -> "the result record: orbit 3, identity True, control none, 12134 monomials, orbitTerms = expandedTerms = peakPartialTerms = 483840, swell 59082082, block 500 / maxSwell 200000 / merge 10, leviSha f28d8e18..., groupSha 4a106673..., scriptSha cbd952ba..., secondsEarlierRuns 0",
   "L1" -> "the log's script line: sha256 cbd952ba... (full) = the pin = the result's scriptSha; path = <bundle root>/tasks/levi-S3/levi-S3.wls, root .../e8-lr-c1",
   "L2" -> "the log's input lines 'PASS  input e8-levi-3.m ... (sha256 f28d8e189a2640ed...)' and 'PASS  input e8-group-data.m ... (4a1066735fd39e54...)', exactly once, = the result's leviSha/groupSha and the pins; no other input line",
   "L3" -> "the log's Levi-file lines (the form of S_3, key i; 12134 terms)",
   "L4" -> "the log's orbit line, 'difference: 0' (the only difference line) and the two 'PASS  L2:' lines for S_3, exactly once each",
   "L5" -> "the log's single 'wrote' line = its outdir + /levi-S3-result.m; outdir, datadir, ckptdir = the bundle's results/levi-S3/out, tasks/levi-S3/data, results/levi-S3/ckpt; = the copied-back file's relative path",
   "L6" -> "the log's end and mode: 7 PASS, no FAIL, SUMMARY 7 passed 0 failed, last line ALL CHECKS PASSED; no RESUMED/TEST STOP/PILOT/BUDGET/CONTROL/launcher-limit line; started from block 1; launcher and args lines: orbit 3, no control/limit/stopAfter",
   "T1" -> "same run: the log's 'S_3: 12134 monomials ... total swell 59082082 ... monomial-list hash' = the result's monomials, swell, monHash",
   "T2" -> "same run: the log's five checkpoint lines = the result's checkpoints (block, terms, MB exactly; write seconds within 0.02)",
   "T3" -> "same run: the log's block plan (304 blocks) and last block line (..12134, partial sum 483840, swell done 59082082)",
   "T4" -> "same run: the log's expansion / orbit-sum / comparison seconds = the result's values rounded to 0.1; swell, expanded and peak terms, orbit terms equal",
   "T5" -> "same run: the log's SUMMARY run time (>= the result's secondsThisRun - 0.05, within 1 s), earlier runs 0, max memory (within 1 MB)",
   "T6" -> "same run: the log header's machine and version = the result's machine and version",
   "T7" -> "same run: the log header's start time + the result's secondsThisRun = the result's date (within 2 s)",
   "T8" -> "same run: the start marker logs/levi-S3.log.started names the header's start time, the result's machine and version",
   "V1" -> "VERDICT.txt: one line VERIFIED ...; its levi-S3-result.m and logs/levi-S3.log sha256 = the files' sha256 = cd790280..., 66eea9aa...; all four tasks as expected",
   "V2" -> "the DONE marker results/levi-S3/DONE: PASSED on the result's machine, exit 0, with the files' two sha256",
   "V3" -> "results/OUTPUT-SHA256SUMS.txt lists the two files, VERDICT.txt and DONE with their sha256",
   "V4" -> "the cluster's results/check-c1.m and the desktop rerun's bind/check-rerun/check-c1.m: verified, levi-S3 PASSED with the files' two sha256, 0 failed",
   "V5" -> "the new assembly files (bind/asm/out): S3 BOUND with the same two sha256 as VERDICT.txt, statementStatus UNCONDITIONAL (exact and compact)"|>;

real = <|"res" -> cpDir <> "results/levi-S3/out/levi-S3-result.m", "log" -> cpDir <> "logs/levi-S3.log", "verdict" -> cpDir <> "results/VERDICT.txt",
   "done" -> cpDir <> "results/levi-S3/DONE", "sums" -> cpDir <> "results/OUTPUT-SHA256SUMS.txt", "started" -> cpDir <> "logs/levi-S3.log.started",
   "enc" -> bindDir <> "asm/out/e8-enclosures-t5.m", "encC" -> bindDir <> "asm/out/e8-enclosures-compact-t5.m"|>;

Print[""]; Print["=== B  the binding of the real Stanage outputs"];
Print["  result ", real["res"], "   sha256 ", hex[real["res"]]];
Print["  log    ", real["log"], "   sha256 ", hex[real["log"]]];
bR = bindS3[real];
KeyValueMap[chk["B " <> #1 <> ": " <> desc[#1], #2] &, bR];
chk["B: the S_3 binding is ACCEPTED (all " <> ToString[Length[bR]] <> " tests)", accepted[bR]];
Module[{ls = logLines[real["log"]]},
  Print["  INFO  lines before the launcher line in the log (wolframscript on Stanage, before the kernel starts): ",
   Select[TakeWhile[ls, ! StringStartsQ[#, "[tc-launch]"] &], StringTrim[#] =!= "" &]]];

(* asm8-a.wls's S_3 predicates, VERBATIM (lines 126 and 137-145 of asm8-a.wls 90703e53; leviPins[[3]] -> leviPin3, levi3TaskPin -> scriptPin) *)
asmLogLines[f_] := StringSplit[StringReplace[Global`pkgReadString[f], "\r" -> ""], "\n"];
s3Expected = <|"orbit" -> 3, "identity" -> True, "control" -> "none", "monomials" -> 12134, "orbitTerms" -> 483840, "expandedTerms" -> 483840, "swell" -> 59082082,
   "leviSha" -> leviPin3, "groupSha" -> groupPin, "scriptSha" -> scriptPin|>;
s3LinesNeeded = {"PASS  the orbit of omega_3 has the orbit size 483840 and distinct weights",
   "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all 12134 monomials)",
   "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)", "ALL CHECKS PASSED"};
s3ResultOK[res_] := AssociationQ[res] && AllTrue[Keys[s3Expected], KeyExistsQ[res, #] && res[#] === s3Expected[#] &];
s3LogOK[ls_] := ListQ[ls] && AllTrue[s3LinesNeeded, MemberQ[ls, #] &] && ! AnyTrue[ls, StringStartsQ[#, "FAIL"] &] && ! MemberQ[ls, "SOME CHECKS FAILED"] &&
   ! AnyTrue[ls, StringContainsQ[#, "HARD TIME LIMIT"] &] && AnyTrue[ls, StringStartsQ[StringTrim[#], "difference: 0  ("] &] &&
   AnyTrue[ls, StringStartsQ[StringTrim[#], "wrote "] && StringEndsQ[StringTrim[#], "levi-S3-result.m"] &];
asmAccepts[F_] := TrueQ[s3ResultOK[Quiet[Global`pkgGet[F["res"]]]] && s3LogOK[asmLogLines[F["log"]]]];
chk["B: (consistency) asm8-a's S_3 predicates, copied verbatim, accept the real pair, as in the run of record logs/asm8-a-bundle-S3.log", asmAccepts[real]];

Print[""]; Print["=== K  controls: altered copies (bind/controls) and the real control runs; each must be rejected by the targeted test"];
realLog = StringReplace[Global`pkgReadString[real["log"]], "\r" -> ""];
mkLog[name_, rules_] := Module[{tx = StringReplace[realLog, rules]}, If[tx === realLog, Print["  WARNING  control ", name, ": the replacement did not change the log"]];
   writeRaw[ctlDir <> name <> ".log", tx]];
dropLine[name_, line_] := Module[{ls = StringSplit[realLog, "\n"], ls2}, ls2 = DeleteCases[ls, line];
   If[Length[ls2] == Length[ls], Print["  WARNING  control ", name, ": the line to drop was not found"]]; writeRaw[ctlDir <> name <> ".log", StringRiffle[ls2, "\n"] <> "\n"]];
realRes = Global`pkgGet[real["res"]];
mkRes[name_, assoc_] := (Global`pkgPut[assoc, ctlDir <> name <> ".m"]; ctlDir <> name <> ".m");
(* an altered RESULT copy sits at the copy-back's relative path below its own control folder, so that L5's location test sees the same path *)
resAt[name_] := Module[{d = ctlDir <> name <> "/results/levi-S3/out/"}, If[! Global`pkgDirectoryQ[d], Global`pkgCreateDirectory[d, CreateIntermediateDirectories -> True]]; d <> "levi-S3-result.m"];
mkResAt[name_, assoc_] := Module[{f = resAt[name]}, Global`pkgPut[assoc, f]; f];
tgt[label_, F_, keys_List] := Module[{b = bindS3[Join[real, F]]},
   ctrl[label <> "  [rejected by " <> StringRiffle[Select[Keys[b], ! TrueQ[b[#]] &], ", "] <> "; targeted " <> StringRiffle[keys, ", "] <> "]",
    ! accepted[b] && AllTrue[keys, ! TrueQ[b[#]] &]]; b];
oneByte[f1_, f2_] := Module[{a = Normal[Global`pkgReadByteArray[f1]], c = Normal[Global`pkgReadByteArray[f2]]}, Length[a] == Length[c] && Count[a - c, x_ /; x != 0] == 1];
lineTests = {"R", "L1", "L2", "L3", "L4", "L5", "L6", "T1", "T2", "T3", "T4", "T5", "T6", "T7", "T8"};
(* log alterations *)
tgt["K01: the log's script sha256 replaced by another sha256 (the S_4 Levi pin)", <|"log" -> mkLog["K01-script-sha", "sha256 " <> scriptPin -> "sha256 " <> leviPin4]|>, {"L1"}];
tgt["K02: the log's e8-levi-3.m input line replaced by the e8-levi-4.m line (as in v-final's MOCK)", <|"log" -> mkLog["K02-input-levi4", lIn3 -> "PASS  input e8-levi-4.m is agent lr's file (sha256 " <> StringTake[leviPin4, 16] <> "...)"]|>, {"L2"}];
tgt["K03: the log's group-data input line removed", <|"log" -> dropLine["K03-no-group-line", lInG]|>, {"L2"}];
tgt["K04: the first PASS L2 line turned into FAIL", <|"log" -> mkLog["K04-L2a-FAIL", l2a -> StringReplace[l2a, "PASS  " -> "FAIL  "]]|>, {"L4", "L6"}];
tgt["K05: the second PASS L2 line removed", <|"log" -> dropLine["K05-no-L2b", l2b]|>, {"L4", "L6"}];
tgt["K06: the 'wrote' line naming the S_3 CONTROL result (results/levi-S3-ctl/out/levi-S3-result-CONTROL.m)",
  <|"log" -> mkLog["K06-wrote-ctl", "e8-lr-c1/results/levi-S3/out/levi-S3-result.m" -> "e8-lr-c1/results/levi-S3-ctl/out/levi-S3-result-CONTROL.m"]|>, {"L5"}];
tgt["K07: the 'wrote' line removed", <|"log" -> dropLine["K07-no-wrote", "  wrote /users/<user>/TypeECRC/scripts/e8-lr-c1/results/levi-S3/out/levi-S3-result.m"]|>, {"L5"}];
tgt["K08: a RESUMED line inserted (a resumed run would carry checkpoint data of an earlier run)",
  <|"log" -> mkLog["K08-resumed", "  no valid checkpoint: starting from block 1" -> "  RESUMED from x.mx: blocks 1..32 done (2003 monomials), partial sum 166075 terms, 137.5 s of earlier runs   [5. s]"]|>, {"L6"}];
tgt["K09: one checkpoint line's term count changed (166075 -> 166076)", <|"log" -> mkLog["K09-ckpt-terms", "(2003 monomials): 166075 terms" -> "(2003 monomials): 166076 terms"]|>, {"T2"}];
tgt["K10: the log header's machine changed (node140 -> node144)", <|"log" -> mkLog["K10-machine", "   machine node140   processors" -> "   machine node144   processors"]|>, {"T6"}];
tgt["K11: the log's monomial-list hash changed in one hex digit", <|"log" -> mkLog["K11-monhash", "monomial-list hash af0e4642" -> "monomial-list hash af0e4643"]|>, {"T1"}];
tgt["K12: the log's expansion seconds changed (1495.6 -> 1499.6)", <|"log" -> mkLog["K12-exp-seconds", "in this run: 1495.6000000000001 s" -> "in this run: 1499.6000000000001 s"]|>, {"T4"}];
Module[{f = mkLog["K13-one-byte", "block 10/304: monomials ..944," -> "block 10/304: monomials ..945,"], b},
  chk["K13 (setup): the log copy differs from logs/levi-S3.log in exactly one byte", oneByte[f, real["log"]]];
  b = tgt["K13: a log copy with ONE byte changed in a progress line (only the sha256 binding can see it)", <|"log" -> f|>, {"V1", "V2", "V3", "V4", "V5"}];
  chk["K13 (setup): on that copy every record, line and same-run test (R, L1-L6, T1-T8) still holds", AllTrue[lineTests, TrueQ[b[#]] &]]];
(* result alterations *)
tgt["K14: the result's secondsThisRun + 30 s", <|"res" -> mkResAt["K14-res-seconds", Append[realRes, "secondsThisRun" -> realRes["secondsThisRun"] + 30]]|>, {"T5", "T7"}];
tgt["K15: the result's first checkpoint write time 1.31 -> 1.38 s", <|"res" -> mkResAt["K15-res-ckpt", Append[realRes, "checkpoints" -> ReplacePart[realRes["checkpoints"], {1, 2} -> 1.38]]]|>, {"T2"}];
tgt["K16: the result's machine node140 -> node144", <|"res" -> mkResAt["K16-res-machine", Append[realRes, "machine" -> "node144"]]|>, {"T6", "T8", "V2"}];
tgt["K17: the result's leviSha set to the S_4 Levi pin", <|"res" -> mkResAt["K17-res-levisha", Append[realRes, "leviSha" -> leviPin4]]|>, {"R", "L2"}];
Module[{tx = Global`pkgReadString[real["res"]], p, f, b},
  p = StringPosition[tx, "is the proof"];
  f = writeRaw[resAt["K18-res-one-byte"], If[Length[p] == 1, StringReplacePart[tx, "P", {p[[1, 1]] + 7, p[[1, 1]] + 7}], tx]];
  chk["K18 (setup): the result copy differs from levi-S3-result.m in exactly one byte (the p of 'proof' in its note), and every field but the note is the same",
   oneByte[f, real["res"]] && KeyDrop[Global`pkgGet[f], "note"] === KeyDrop[realRes, "note"]];
  b = tgt["K18: the result rewritten with ONE byte changed in its note (only the sha256 binding can see it)", <|"res" -> f|>, {"V1", "V2", "V3", "V4", "V5"}];
  chk["K18 (setup): on that copy every record, line and same-run test (R, L1-L6, T1-T8) still holds", AllTrue[lineTests, TrueQ[b[#]] &]]];
(* the real control runs and the other genuine pair *)
tgt["K19: the real S_3 CONTROL log (levi-S3-ctl.log) with the real S_3 result", <|"log" -> cpDir <> "logs/levi-S3-ctl.log"|>, {"L4", "L6", "T2"}];
tgt["K20: the real S_3 log with the real S_3 CONTROL result", <|"res" -> cpDir <> "results/levi-S3-ctl/out/levi-S3-result-CONTROL.m"|>, {"R", "T2"}];
tgt["K21: the real levi-S4 log and result (a genuine passing pair of the same script, orbit 4)",
  <|"res" -> cpDir <> "results/levi-S4/out/levi-S4-result.m", "log" -> cpDir <> "logs/levi-S4.log"|>, {"R", "L2", "L4", "T1"}];
Module[{mock = <|"res" -> lr8c1Dir <> "v-final/mock/MOCK-NOT-A-RESULT/levi-S3-result.m", "log" -> lr8c1Dir <> "v-final/mock/MOCK-NOT-A-RESULT/levi-S3.log"|>},
  Print["  v-final's MOCK: ", mock["res"], " (", StringTake[hex[mock["res"]], 16], "...), ", mock["log"], " (", StringTake[hex[mock["log"]], 16], "...)"];
  chk["K22 (F2 reproduced): asm8-a's S_3 predicates (verbatim) ACCEPT v-final's MOCK (S_4 header and input lines with the S_3 L2 lines)", asmAccepts[mock]];
  tgt["K22: v-final's MOCK is REJECTED by this binder (F2 closed)", mock, {"L2", "T1", "T2"}]];
(* VERDICT, DONE and assembly-file alterations *)
Module[{v = StringReplace[Global`pkgReadString[real["verdict"]], "\r" -> ""]},
  tgt["K23: VERDICT.txt with the result sha256's last hex digit changed", <|"verdict" -> writeRaw[ctlDir <> "K23-VERDICT.txt", StringReplace[v, resPin -> StringDrop[resPin, -1] <> "4"]]|>, {"V1"}];
  tgt["K24: VERDICT.txt with the log sha256 replaced by that of levi-S3-ctl.log", <|"verdict" -> writeRaw[ctlDir <> "K24-VERDICT.txt", StringReplace[v, logPin -> hex[cpDir <> "logs/levi-S3-ctl.log"]]]|>, {"V1"}];
  tgt["K25: VERDICT.txt saying NOT VERIFIED", <|"verdict" -> writeRaw[ctlDir <> "K25-VERDICT.txt", StringReplace[v, "VERIFIED  e8-lr-c1:" -> "NOT VERIFIED  e8-lr-c1:"]]|>, {"V1"}]];
Module[{d = StringReplace[Global`pkgReadString[real["done"]], "\r" -> ""]},
  tgt["K26: the DONE marker saying FAILED", <|"done" -> writeRaw[ctlDir <> "K26-DONE", StringReplace[d, StartOfString ~~ "PASSED " -> "FAILED "]]|>, {"V2"}]];
Module[{e = Global`pkgGet[real["enc"]]},
  tgt["K27: the assembly file with the S3 record's resultSha256 of the CONTROL result", <|"enc" -> mkRes["K27-enc", Append[e, "S3" -> Append[e["S3"], "resultSha256" -> hex[cpDir <> "results/levi-S3-ctl/out/levi-S3-result-CONTROL.m"]]]]|>, {"V5"}];
  tgt["K28: the assembly file with the S3 status PENDING (the local file of record)", <|"enc" -> lr8c1Dir <> "c1-asm/data/e8-enclosures-t5.m", "encC" -> lr8c1Dir <> "c1-asm/data/e8-enclosures-compact-t5.m"|>, {"V5"}]];
Print["  control files: ", Length[Global`pkgFileNames["*", ctlDir]], " in ", ctlDir];

Print[""]; Print["=== SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["S_3 BINDING ESTABLISHED: H1(i = 3) DISCHARGED (levi-S3-result.m ", hex[real["res"]], ", logs/levi-S3.log ", hex[real["log"]], ")"]; Print["ALL CHECKS PASSED"]; Exit[0],
  Print["SOME CHECKS FAILED"]; Exit[1]];
