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
Global`pkgDepth = 3;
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
(* e8a2-out.wls -- agent a2 of lr8: assemble the deliverable e8-corner-integrals.m (closed forms of the E8 corner integrals, exact in h, with
   a note) for the bookkeeping agents, and cross-check every entry against the library e8a2-lib.wl (whose closed forms were verified by
   e8a2-sym, e8a2-quad-a4, e8a2-quad-a12, e8a2-quad-a3, e8a2-gapn, e8a2-plateau).  Modelled on E7's a2-out.wls.
   Symbols in the file: hh (the exponent h), q (= e^{i pi hh} in every Laurent polynomial), zz (= 2/hh), Q3, x3, rr (node data), Qsym[k] = Q_k,
   n (gap), k (lift), i (label index), aa, bb, cc, dd (= <gamma, .> as in oneForm), kk (series index).
   If data/e8a2-plateau.m is absent the per-label node data are written as "pending" (early version of the file). *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "e8a2-lib.wl"];
proj = Global`pkgVProj;
Print["e8a2-out.wls   ", DateString[]];
fx = Global`pkgGet[proj <> "/work/eki/data/e8lg-fix.m"];
Cinv = "Cinv" /. fx; lamP = "lamP" /. fx; om3 = Cinv[[3]];
g1 = Gamma[hh] Gamma[-2 hh]/Gamma[-hh]; g2 = Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh]; g3 = Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh]; g4 = Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh];
toH[e_] := e /. q -> Exp[I Pi hh];
dd8 = {2, 1, 1, 2, 1, 1, 1, 3}; marks = {2, 4, 6, 5, 4, 3, 2, 3};
Qs = Array[Qsym, 8];
cornerRow[name_, model_, arm_, wts_, varpi_, beta_, pairText_, roots_, lst_, lcan_, labelPred_] := <|"corner" -> name, "model" -> model, "arm" -> arm,
   "tangentWeights" -> wts, "gammaFactor" -> Switch[wts, {-2, 4}, "G1", {-4, 6}, "G2", {-6, 8}, "G3", {-8, 10}, "G4", _, "none (fixed curve C)"],
   "varpi" -> varpi, "varpiMinusOmega3" -> varpi - om3, "kappaOverKappaC" -> Times @@ (Qs^(-(varpi - om3))),
   "level" -> varpi . dd8, "phaseOverPi" -> -(2/120) varpi . marks, "betaP" -> beta, "collidingPair" -> pairText, "cornerRoots" -> roots,
   "lambdaStar" -> lst, "logLambdaStarCan" -> lcan, "labelPredictedStage0" -> labelPred|>;
u8[k_] := UnitVector[8, k];
corners = {
   cornerRow["C-", "C", "node 3", "fixed curve", om3, u8[3], "w3 = +r (node root)", {3}, (1 - rr)^2, "2 Log[1 - r]", "6 (E3) [p]"],
   cornerRow["C+", "C", "node 3", "fixed curve", om3, u8[3], "w3 = -r (node root)", {3}, (1 + rr)^2, "2 Log[1 + r]", "1 (affine) [p]"],
   cornerRow["E2&E1", "A1", "{2,1}", {-2, 4}, lamP[[1]]/2, u8[2], "e2 = e3", {2}, -1/4, -Log[4] + I Pi, "4' (E2) [p]"],
   cornerRow["p1", "A2", "{2,1}", {-4, 6}, lamP[[2]]/2, u8[1], "e1 = e2", {1, 2}, 4/27, Log[4/27], "2' (E1) [p]"],
   cornerRow["E4&E5", "A1", "{4,5,6,7}", {-2, 4}, lamP[[3]]/2, u8[4], "f4 = f5", {4}, -1/4, -Log[4] + I Pi, "5 (E4) [p]"],
   cornerRow["E5&E6", "A2", "{4,5,6,7}", {-4, 6}, lamP[[4]]/2, u8[5], "f3 = f4", {5, 4}, 4/27, Log[4/27], "4 (E5) [p]"],
   cornerRow["E6&E7", "A3", "{4,5,6,7}", {-6, 8}, lamP[[5]]/2, u8[6], "f2 = f3", {6, 5, 4}, -27/256, Log[27/256] + I Pi, "3 (E6) [p]"],
   cornerRow["p7", "A4", "{4,5,6,7}", {-8, 10}, lamP[[6]]/2, u8[7], "f1 = f2", {7, 6, 5, 4}, 256/3125, Log[256/3125], "2 (E7) [p]"],
   cornerRow["p8", "A1", "{8}", {-2, 4}, lamP[[7]]/2, u8[8], "g1 = g2", {8}, -1/4, -Log[4] + I Pi, "3' (E8) [p]"]};
Print["  corners (level, phase/pi, kappa/kappa_C):"];
Do[Print["    ", StringPadRight[c["corner"], 6], c["model"], "  level ", c["level"], "  phase/pi ", c["phaseOverPi"], "  kappa/kappa_C = ", InputForm[c["kappaOverKappaC"]],
   "  lambda* = ", InputForm[c["lambdaStar"]]], {c, corners}];
chk["O1: the levels of the nine corners along d = (2,1,1,2,1,1,1,3) are C+- 199, E2&E1 200, p1 204, E4&E5 201, E5&E6 203, E6&E7 206, p7 210, p8 202 (stage 0) and the scale weights are lamP/2 of e8lg-fix.m",
  (#["level"] & /@ corners) == {199, 199, 200, 204, 201, 203, 206, 210, 202} && ("pts" /. fx)[[All, 1]] == {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"}];
chk["O2: varpi - omega_3 = a2, 2a1+a2, a4, a4+2a5, a4+2a5+3a6, a4+2a5+3a6+4a7, a8 for E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8",
  (#["varpiMinusOmega3"] & /@ corners[[3 ;; 9]]) == {u8[2], 2 u8[1] + u8[2], u8[4], u8[4] + 2 u8[5], u8[4] + 2 u8[5] + 3 u8[6], u8[4] + 2 u8[5] + 3 u8[6] + 4 u8[7], u8[8]}];

a1 = <|"corners" -> {"E2&E1 (beta = alpha2, pair (e2, e3))", "E4&E5 (beta = alpha4, pair (f4, f5))", "p8 (beta = alpha8, pair (g1, g2))"},
   "model" -> "v^2 - v = lambda  (lambda = v (v - 1)); lambda* = -1/4 at v = 1/2",
   "gaps" -> "gap n = strip between o_{n-1} and o_n (o_k = log(1/4) + i pi (2k+1)), centre line Im ell_p = 2 pi n, lambda > 0 there, lambda^hh = q^{2n} |lambda|^hh",
   "labels" -> "bottom: vL = 1 + lambda + .., vs = 1 - vL (functions of lambda); top: v+- = 1/2 +- e^{ell_p/2}(1 + e^{-ell_p}/4)^{1/2}",
   "oneForm" -> "(1/2)<gamma, beta_p> dlog(v/(1-v)) on the sheet vL",
   "K" -> (q^2 - 1) g1, "Kin" -> (q^2 + 1) g1,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(v/(1-v)), lambda = -s/4, log lambda = log(s/4) + i pi, v = 1/2 + (i/2) sqrt(s-1); Kin: FP int_{s=1}^{0}, v = 1/2 + sqrt(1-s)/2",
   "P0" -> <|"vL" -> -2 g1, "vs" -> 2 g1|>, "P0note" -> "with the form dlog(v/(1-v)); with dlog v alone: P0[vL] = -G1, P0[vs] = G1",
   "Pn" -> "P_n[x] = q^{2n} P_0[x] (x = vL, vs)",
   "relabelTop" -> "vL -> v+, vs -> v- (n even); vL -> v-, vs -> v+ (n odd)",
   "passRoot" -> -bb q^(2 n) g1, "passRootNote" -> "bb = <gamma, beta_p>; passage of (1/2)<gamma,beta_p> dlog(v/(1-v)) on vL in the gap n, bottom to top",
   "relations" -> {"P0[vL] = K - Kin", "(q^2 - 1) P0[vL] = -2 K (hairpin around o_0 on vL)"}, "source" -> "E6 lem:E6Icorner (sec16-06-corners.tex), unchanged"|>;
a2 = <|"corners" -> {"p1 ((a, b) = (<gamma,alpha1>, <gamma,alpha2>) on (e1, e2, e3))", "E5&E6 ((a, b) = (<gamma,alpha5>, <gamma,alpha4>) on (f3, f4, f5))"},
   "model" -> "v^3 - v^2 + lambda = 0  (lambda = v^2 (1 - v)); lambda* = 4/27 at v = 2/3",
   "gaps" -> "gap n = strip between o_n and o_{n+1} (o_k = log(4/27) + 2 pi i k), centre line Im ell_p = pi (2n+1), lambda < 0 there, lambda^hh = q^{2n+1} |lambda|^hh",
   "labels" -> "bottom: v1 = 1 - lambda + .., v2, v3 = +-e^{ell_p/2} + O(lambda); top: v^(k) = 1/3 + e^{(ell_p + i pi (2k+1))/3}(1 + ..), k in Z/3",
   "oneForm" -> "sum_i c_i dlog v_i, c = ((2a+b)/3, (b-a)/3, -(a+2b)/3)",
   "K" -> (q^2 - q^-2) g2, "Kin" -> (q^2 + 1 + q^-2) g2,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(va/vb), lambda = 4s/27 (real log), Im va > 0, vb = conj va; Kin: FP int_{s=1}^{0}, va in (2/3, 1), vb in (0, 2/3)",
   "P0" -> <|"v1" -> -(q^2 + 1) g2, "v2" -> q^2 g2, "v3" -> g2|>,
   "Pn" -> "P_n[v1] = q^{2n} P_0[v1]; P_n[v2] = q^{2n} P_0[v2], P_n[v3] = q^{2n} P_0[v3] (n even); P_n[v2] = q^{2n} P_0[v3], P_n[v3] = q^{2n} P_0[v2] (n odd)",
   "relabelTop" -> "v1 -> v^(2-n); (v2, v3) -> (v^(-n), v^(1-n)) (n even), (v^(1-n), v^(-n)) (n odd)",
   "passRootEven" -> q^(2 n) (-(aa + bb) - aa q^2) g2, "passRootOdd" -> q^(2 n) (-aa - (aa + bb) q^2) g2,
   "passRootNote" -> "aa, bb = a, b of oneForm; passage in the gap n (n even, resp. odd), bottom to top, on the sheet whose bottom labels (v1, v2, v3) carry (c1, c2, c3); top to bottom: minus this",
   "relations" -> {"P0[v1] - P0[v2] = -(K + Kin)", "P0[v1] + P0[v2] + P0[v3] = 0"}, "source" -> "E6 lem:E6Icorner, unchanged"|>;
a3 = <|"corners" -> {"E6&E7 ((a, b, c) = (<gamma,alpha6>, <gamma,alpha5>, <gamma,alpha4>) on (f2, f3, f4, f5), INSIDE the quintic arm: f1 is the large root, deflated at leading order (e8a2-sym S1h)"},
   "model" -> "v^4 - v^3 - lambda = 0  (lambda = v^3 (v - 1)); lambda* = -27/256 at the double root v = 3/4; v^4 - v^3 + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16)",
   "gaps" -> "gap n = strip between o_{n-1} and o_n (o_k = log(27/256) + i pi (2k+1)), centre line Im ell_p = 2 pi n, lambda > 0 there, lambda^hh = q^{2n} |lambda|^hh",
   "labels" -> "bottom (|lambda| < 27/256): v1 = 1 + lambda + O(lambda^2); v_{j+2} = y(mu_j), mu_j = e^{(ell_p + i pi (2j+1))/3}, y = mu (1 - y)^{-1/3}, j = 0, 1, 2 (gap-0 line: v2 upper, v3 negative real, v4 lower). top: v^(k) = 1/4 + nu_k (1 + (3/32) nu_k^-2 + ..), nu_k = e^{(ell_p + 2 pi i k)/4}, k in Z/4",
   "oneForm" -> "sum_i c_i dlog v_i with v_i <-> (f2, f3, f4, f5), c = ((3a+2b+c)/4, (-a+2b+c)/4, (-a-2b+c)/4, -(a+2b+3c)/4); for gamma = alpha6: dlog(v1/v2)",
   "K" -> (q^4 - q^-2) g3, "Kin" -> (q^4 + q^2 + 1 + q^-2) g3,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(va/vb), lambda = -27 s/256, log lambda = log(27 s/256) + i pi (lift 0), va = the root continued from 3/4 with Im va > 0 (Re va > 1/4), vb = conj va; converges for Re hh < 1/4. Kin: FP int_{s=1}^{0}, va in (3/4, 1) (-> v1), vb in (0, 3/4) (-> v4 at lift 0)",
   "KBeta" -> <|"K" -> q (q^-1 - q) Gamma[-4 hh] Gamma[1 + hh]/Gamma[1 - 3 hh], "Kin" -> q Gamma[3 hh] Gamma[1 + hh]/Gamma[1 + 4 hh]|>,
   "P0" -> <|"v1" -> -(q^2 + 1 + q^-2) g3, "v2" -> q^2 g3, "v3" -> g3, "v4" -> q^-2 g3|>,
   "Pn" -> "P_n[v1] = q^{2n} P_0[v1];  P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,3]+2}] = q^{2n + 2 - 2 Mod[j+n,3]} G3  (j = 0, 1, 2)",
   "PnExpr" -> q^(2 n) If[i == 1, -(q^2 + 1 + q^-2), q^(2 - 2 Mod[i - 2 + n, 3])] g3,
   "gapSheet" -> "the bottom label v_{j+2} of the gap n lies on the gap-0 sheet v_{Mod[j+n,3]+2}; v1 on v1",
   "relabelTop" -> "v1 -> v^(Mod[-n,4]);  v_{j+2} -> v^(Mod[Mod[j+n,3] + 1 - n, 4])  (j = 0, 1, 2; period 12 in n)",
   "relabelTopExpr" -> If[i == 1, Mod[-n, 4], Mod[Mod[i - 2 + n, 3] + 1 - n, 4]],
   "hairpin" -> "(P_{k+1} - P_k)[v1] = -q^{2k} K;  (P_{k+1} - P_k)[v_{j+2}] = +q^{2k} K for j = Mod[2-k, 3], 0 for the other two small labels",
   "relations" -> {"P0[v1] + P0[v2] + P0[v3] + P0[v4] = 0", "P0[v1] - P0[v4] = K - Kin (slide the gap-0 line up to o_0)",
     "P0[v1] - P0[v2] = -q^-2 (K + Kin) (slide it down to o_-1)", "(q^2 - 1) P0[v1] = -K (hairpin around o_0 on v1)"},
   "passRootMod3" -> {q^(2 n) (-aa q^2 - (aa + bb) - (aa + bb + cc) q^-2) g3, q^(2 n) (-aa - (aa + bb) q^-2 - (aa + bb + cc) q^2) g3,
     q^(2 n) (-aa q^-2 - (aa + bb) q^2 - (aa + bb + cc)) g3},
   "passRootNote" -> "entry m+1 for n = m mod 3; passage in the gap n (bottom to top) on the sheet whose bottom labels (v1, .., v4) carry (c1, .., c4); top to bottom: minus this; = -q^{2n} G3 sum_{j=0}^{2} m_{j+1} q^{2 - 2 Mod[j+n,3]}, m = (a, a+b, a+b+c)",
   "coeffs" -> {(3 aa + 2 bb + cc)/4, (-aa + 2 bb + cc)/4, (-aa - 2 bb + cc)/4, -(aa + 2 bb + 3 cc)/4},
   "source" -> "E7 Lemma A3.2 (work/route2e7/lr7/a2/REPORT.txt section 4; lem:E7IA3), unchanged as model integrals; used at E6&E7 with the E8 roots"|>;
a4 = <|"corners" -> {"p7 ((a, b, c, d) = (<gamma,alpha7>, <gamma,alpha6>, <gamma,alpha5>, <gamma,alpha4>) on (f1, .., f5); tangent weights (-8,10); the top corner of the quintic arm"},
   "model" -> "v^5 - v^4 + lambda = 0  (lambda = v^4 (1 - v)); lambda* = 256/3125 at the double root v = 4/5; v^5 - v^4 + 256/3125 = (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125); lambda - lambda* = -(32/25)(v - 4/5)^2 + ..",
   "gaps" -> "canonical log lambda* real (lift 0); obstacles o_k = log(256/3125) + 2 pi i k (Im ell_p = 2 pi k); gap n = strip between o_n and o_{n+1} (as A2), centre line Im ell_p = pi (2n+1), lambda = -sigma < 0 there, lambda^hh = q^{2n+1} sigma^hh",
   "labels" -> "bottom (|lambda| < 256/3125): v1 = 1 - lambda - 4 lambda^2 + .. (a function of lambda); v_{j+2} = y(mu_j), mu_j = e^{(ell_p + 2 pi i j)/4}, y = mu (1 - y)^{-1/4} = mu + mu^2/4 + (7/32) mu^3 + .., j = 0..3 (gap-0 line: v2 arg pi/4, v3 3pi/4, v4 5pi/4, v5 7pi/4; classes v2: Im > 0, Re > 0; v3: Im > 0, Re < 0; v4: Im < 0, Re < 0; v5: Im < 0, Re > 0; v1 real > 1). top (|lambda| > 256/3125): v^(k) = 1/5 + nu_k (1 + O(nu_k^-2)), nu_k = e^{(ell_p + i pi (2k+1))/5}, k in Z/5. Puiseux orders: bottom 1 (v1), 1/4 (small); top 1/5",
   "oneForm" -> "sum_i c_i dlog v_i with v_i <-> f_i, c = ((4a+3b+2c+d)/5, (-a+3b+2c+d)/5, (-a-2b+2c+d)/5, (-a-2b-3c+d)/5, -(a+2b+3c+4d)/5), c1-c2 = a, .., c4-c5 = d, sum 0; for gamma = alpha7: dlog(v1/v2)",
   "K" -> (q^4 - q^-4) g4, "Kin" -> (q^4 + q^2 + 1 + q^-2 + q^-4) g4,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(va/vb), lambda = 256 s/3125, log lambda = log(256 s/3125) REAL (lift 0), va = the root continued from 4/5 with Im va > 0; selection: Im va > 0 and Re va > 0 (no non-real root of v^5 - v^4 + lambda, lambda real, lies on Re v = 0: Im((iy)^4 (1 - iy)) = -y^5), vb = conj va; converges for Re hh < 1/5. Kin: FP int_{s=1}^{0}, same branch, va in (4/5, 1) (-> v1), vb in (0, 4/5) (-> v2 at lift 0: mu_0 real positive); Kin is reached from K by rotating lambda - lambda* clockwise through pi",
   "KBeta" -> <|"K" -> (q^-1 - q) Gamma[-5 hh] Gamma[1 + hh]/Gamma[1 - 4 hh], "Kin" -> Gamma[4 hh] Gamma[1 + hh]/Gamma[1 + 5 hh]|>,
   "canonicalThimbleEnds" -> "at lift 0 the outward half (va, vb) ends on the top labels (v^(0), v^(4)) (directions e^{+-i pi/5}); the inward half (va, vb) ends on the bottom labels (v1, v2) [NUM tracking, e8a2-gapn G1d; HAND: 4 Arg v + Arg(1 - v) = 0 on va]",
   "P0" -> <|"v1" -> -(q^4 + q^2 + 1 + q^-2) g4, "v2" -> q^4 g4, "v3" -> q^2 g4, "v4" -> g4, "v5" -> q^-2 g4|>,
   "P0Beta" -> <|"v1" -> q Gamma[-5 hh] Gamma[1 + hh]/Gamma[1 - 4 hh], "v2" -> q^4 Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh], "v3" -> q^2 Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh],
     "v4" -> Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh], "v5" -> q^-2 Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh]|>,
   "Pn" -> "P_n[v1] = q^{2n} P_0[v1];  P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,4]+2}] = q^{2n + 4 - 2 Mod[j+n,4]} G4  (j = 0..3)",
   "PnExpr" -> q^(2 n) If[i == 1, -(q^4 + q^2 + 1 + q^-2), q^(4 - 2 Mod[i - 2 + n, 4])] g4,
   "gapSheet" -> "the bottom label v_{j+2} of the gap n lies on the gap-0 sheet v_{Mod[j+n,4]+2} (period 4); v1 on v1",
   "relabelTop" -> "v1 -> v^(Mod[-n-1,5]);  v_{j+2} -> v^(Mod[Mod[j+n,4] - n, 5])  (j = 0..3; period exactly 20 = lcm(4,5) in n)",
   "relabelTopExpr" -> If[i == 1, Mod[-n - 1, 5], Mod[Mod[i - 2 + n, 4] - n, 5]],
   "hairpin" -> "around o_k (between the gaps k-1 and k): (P_k - P_{k-1})[v1] = -q^{2k} K;  (P_k - P_{k-1})[v_{j+2}] = +q^{2k} K for j = Mod[-k, 4], 0 for the other three small labels",
   "hairpinExpr" -> If[i == 1, -q^(2 k) (q^4 - q^-4) g4, If[Mod[i - 2 + k, 4] == 0, q^(2 k) (q^4 - q^-4) g4, 0]],
   "relations" -> {"P0[v1] + P0[v2] + P0[v3] + P0[v4] + P0[v5] = 0 (v1 .. v5 = -lambda)", "P0[v1] - P0[v2] = -(K + Kin) (slide the gap-0 line down to o_0: v1 continues to vb)",
     "P0[v1] - P0[v5] = q^2 (K - Kin) (slide it up to o_1)", "(q^2 - 1) P0[v1] = -q^2 K (hairpin around o_1 on v1)", "P_{n+4}[x] = q^8 P_n[x]"},
   "passRoot" -> -q^(2 n) g4 (aa q^(4 - 2 Mod[n, 4]) + (aa + bb) q^(4 - 2 Mod[n + 1, 4]) + (aa + bb + cc) q^(4 - 2 Mod[n + 2, 4]) + (aa + bb + cc + dd) q^(4 - 2 Mod[n + 3, 4])),
   "passRootNote" -> "passage in the gap n, bottom to top, on the sheet whose bottom labels (v1, .., v5) carry (c1, .., c5) of oneForm: -q^{2n} G4 sum_{j=0}^{3} m_{j+1} q^{4 - 2 Mod[j+n,4]}, m = (a, a+b, a+b+c, a+b+c+d) = (c1-c2, .., c1-c5); top to bottom: minus this; for another assignment of (f2..f5) to the small labels use sum_i c_i PnExpr[i]",
   "coeffs" -> {(4 aa + 3 bb + 2 cc + dd)/5, (-aa + 3 bb + 2 cc + dd)/5, (-aa - 2 bb + 2 cc + dd)/5, (-aa - 2 bb - 3 cc + dd)/5, -(aa + 2 bb + 3 cc + 4 dd)/5},
   "source" -> "NEW (this agent): REPORT.txt section 3 (HAND), e8a2-sym (EXACT), e8a2-quad-a4 and e8a2-gapn (NUM)"|>;
cnode = <|"model" -> "lambda = lambda_C = (1 - w)(1 - Q3/w), w = w3; critical points w = +-r, values (1 -+ r)^2; upper root |w| > |r|, lower root Q3/w_up",
   "nodeData" -> "E8: x3 = <alpha3, X> = t - i pi/10, Q3 = e^{-x3} = e^{i pi/10} e^{-t}, r = e^{-x3/2} = e^{i pi/20} e^{-t/2}; s3 acts by w3 -> Q3 w2 w4 w8/w3; kappa_C = e^{<omega3, X>} (level 199, phase -113 pi/12); lemma for t >= 5",
   "KCdef" -> "K_C+- := int over Sigma_+- = lambda*_+- [1, inf) of lambda^hh dlog(w_up^2/Q3), log lambda = 2 Log(1 +- r) + log s at lambda = lambda*_+- s",
   "KCpTerm" -> (Pochhammer[-hh, kk]/kk!)^2 Q3^kk (x3 + 2 PolyGamma[kk + 1] - 2 PolyGamma[kk - hh]),
   "KCp" -> "sum over kk = 0, 1, 2, .. of KCpTerm (convergent for |Q3| < 1)",
   "KCpIntegral" -> "int_0^inf y^{-hh-1} (1+y)^hh (y + Q3)^hh dy = (Gamma(-hh)^2/Gamma(-2hh)) 2F1(-hh,-hh;-2hh;1-Q3)",
   "F" -> Hypergeometric2F1[-hh, -hh, 1, Q3],
   "KCm" -> "K_C+ + 2 pi i F",
   "leading" -> <|"KCp" -> x3 - 2 HarmonicNumber[-1 - hh], "KCm" -> x3 + 2 Pi I - 2 HarmonicNumber[-1 - hh], "remainder" -> "O(|Q3| (1 + |x3|)), locally uniformly in hh off the poles"|>,
   "turn" -> "C-turn at lambda*_+ at the lift k: -<gamma, alpha3> q^{2k} K_C+; the carried root changes from the upper to the lower root (one-form of s3 gamma)",
   "loop" -> "counterclockwise loop around both lambda*_+- at lift k on the upper root: 4 pi i q^{2k} F = 2 q^{2k} (K_C- - K_C+)",
   "passage" -> "passage through the level of C in the gap k (Im ell_C = pi(2k+1)), sheet w ~ 1 - lambda at the bottom: 2 q^{2k+1} Gamma(-hh) Gamma(1+hh) F = -4 pi i q^{2k+2} F/(q^2 - 1) (not a Laurent polynomial times F)",
   "Jbasis" -> "with J_1C = zz kappa_C^hh and J_omegaC = -x3 kappa_C^hh (the E8 analogue of eq:E6Iscale: INPUT from p3): kappa_C^hh K_C+ = -J_omegaC - (2 H_{-1-hh}/zz) J_1C + kappa_C^hh rho_+, kappa_C^hh K_C- = -J_omegaC + ((2 pi i - 2 H_{-1-hh})/zz) J_1C + kappa_C^hh rho_-; i.e. (W, R) = (-1, 0) for K_C+ and (-1, 2i) for K_C- in A_omega = W, zz A_1C = 2 W H_{-1-hh} + pi R"|>;
plFile = a2Dir <> "data/e8a2-plateau.m";
If[Global`pkgFileExistsQ[plFile],
  Module[{pl = Global`pkgGet[plFile]["res"]["P5"]},
   cnode["closedFormPerRay"] = <|"rays" -> {{30, 0}, {30, 8}, {30, 10}, {30, 17}, {30, 18}, {30, 26}, {30, 35}, {30, 49}, {30, 51}}, "cMinus" -> pl["cmRay"], "cPlus" -> pl["cpRay"],
     "note" -> "A^{-1}_pred (e8lg-k2.m) columns (omega_C, 1_C) of ray k = c_-(k) K_C- + c_+(k) K_C+ in the J-basis: c_- = LR/(2i), c_+ = -LW - c_-"|>;
   cnode["closedFormPerLabel"] = <|"labels" -> Keys[pl["cmT"]], "cMinus" -> Values[pl["cmT"]], "cPlus" -> Values[pl["cpT"]],
     "note" -> "per label, T = R(q)^{-1} Pi with R = R_E8 of O2 (work/route2e8/o2/s215/data/e8-s215.m, 83a5311a; R = op's R EXACT, R as the ray matrix CONDITIONAL on lem:E8Inorm and PL(b)); an exact consequence of A^{-1}_pred, i.e. what the bookkeeping must reproduce"|>],
  cnode["closedFormPerRay"] = "pending (e8a2-plateau not yet run)"; cnode["closedFormPerLabel"] = "pending (e8a2-plateau not yet run)"];

section["cross-checks of the file entries against the verified library"];
chk["O3: A1/A2/A3/A4 K, Kin, P0 entries = the verified closed forms cfL (symbolic)",
  Simplify[toH[{a1["K"], a1["Kin"], a1["P0"]["vL"], a1["P0"]["vs"], a2["K"], a2["Kin"], a2["P0"]["v1"], a2["P0"]["v2"], a2["P0"]["v3"],
       a3["K"], a3["Kin"], a3["P0"]["v1"], a3["P0"]["v2"], a3["P0"]["v3"], a3["P0"]["v4"],
       a4["K"], a4["Kin"], a4["P0"]["v1"], a4["P0"]["v2"], a4["P0"]["v3"], a4["P0"]["v4"], a4["P0"]["v5"]}] -
     (#[hh] & /@ {cfL["KA1"], cfL["KA1in"], cfL["PA1L"], cfL["PA1s"], cfL["KA2"], cfL["KA2in"], cfL["PA2_1"], cfL["PA2_2"], cfL["PA2_3"],
        cfL["KA3"], cfL["KA3in"], cfL["PA3_1"], cfL["PA3_2"], cfL["PA3_3"], cfL["PA3_4"],
        cfL["KA4"], cfL["KA4in"], cfL["PA4_1"], cfL["PA4_2"], cfL["PA4_3"], cfL["PA4_4"], cfL["PA4_5"]})] === ConstantArray[0, 22]];
chk["O4: A3 and A4 Beta forms in the file = cfB (the forms the derivations give)",
  Simplify[toH[{a3["KBeta"]["K"], a3["KBeta"]["Kin"], a4["KBeta"]["K"], a4["KBeta"]["Kin"], a4["P0Beta"]["v1"], a4["P0Beta"]["v2"], a4["P0Beta"]["v3"], a4["P0Beta"]["v4"], a4["P0Beta"]["v5"]}] -
     (#[hh] & /@ {cfB["KA3"], cfB["KA3in"], cfB["KA4"], cfB["KA4in"], cfB["PA4_1"], cfB["PA4_2"], cfB["PA4_3"], cfB["PA4_4"], cfB["PA4_5"]})] === ConstantArray[0, 9]];
chk["O5: A4 PnExpr, relabelTopExpr, hairpinExpr, passRoot, coeffs = PA4gapn, topLabelA4, hairpinA4, passA4, cA4 (n = 0..19, i = 1..5, k = -2..21, symbolic a, b, c, d)",
  AllTrue[Flatten[Table[Simplify[toH[a4["PnExpr"] /. {n -> nn, i -> ii}] - PA4gapn[nn, ii, hh]] === 0 && (a4["relabelTopExpr"] /. {n -> nn, i -> ii}) == topLabelA4[nn, ii],
      {nn, 0, 19}, {ii, 1, 5}]], TrueQ] &&
   AllTrue[Flatten[Table[Simplify[toH[a4["hairpinExpr"] /. {k -> kk0, i -> ii}] - hairpinA4[kk0, ii, hh]] === 0, {kk0, -2, 21}, {ii, 1, 5}]], TrueQ] &&
   AllTrue[Range[0, 19], Simplify[toH[a4["passRoot"] /. n -> #] - passA4[#, {aa, bb, cc, dd}, hh]] === 0 &] && a4["coeffs"] === cA4[{aa, bb, cc, dd}]];
chk["O6: A3 PnExpr, relabelTopExpr, passRootMod3, coeffs = PA3gapn, topLabelA3, passA3, cA3 (n = 0..11)",
  AllTrue[Flatten[Table[Simplify[toH[a3["PnExpr"] /. {n -> nn, i -> ii}] - PA3gapn[nn, ii, hh]] === 0 && (a3["relabelTopExpr"] /. {n -> nn, i -> ii}) == topLabelA3[nn, ii],
      {nn, 0, 11}, {ii, 1, 4}]], TrueQ] &&
   AllTrue[Range[0, 11], Simplify[toH[a3["passRootMod3"][[Mod[#, 3] + 1]] /. n -> #] - passA3[#, {aa, bb, cc}, hh]] === 0 &] && a3["coeffs"] === cA3[{aa, bb, cc}]];
chk["O7: the A2 passRootEven/Odd entries reproduce eq:E6Ipassval and the A1 entry is (bb/2) P_n[vL] (n = 0..5)",
  AllTrue[Range[0, 5], Simplify[toH[(If[EvenQ[#], a2["passRootEven"], a2["passRootOdd"]] /. n -> #) -
         q^(2 #) (cA2[{aa, bb}] . {-(q^2 + 1), If[EvenQ[#], q^2, 1], If[EvenQ[#], 1, q^2]}) g2]] === 0 &] &&
   AllTrue[Range[0, 5], Simplify[toH[(a1["passRoot"] /. n -> #) - (bb/2) q^(2 #) (-2 g1)]] === 0 &]];
chk["O8: the node entries: leading terms = KCpLead, KCmLead; the series of KCpTerm (truncated at 400) = KCpSer at an E8 sample point (1e-40)",
  Simplify[cnode["leading"]["KCp"] - KCpLead[hh, x3]] === 0 && Simplify[cnode["leading"]["KCm"] - KCmLead[hh, x3]] === 0 &&
   Module[{h0 = -3/10 + I/5, Q0 = N[Exp[-(5 - I Pi/10)], 60], x0 = N[5 - I Pi/10, 60]},
    Abs[Sum[cnode["KCpTerm"] /. {hh -> h0, Q3 -> Q0, x3 -> x0, kk -> k0}, {k0, 0, 400}] - KCpSer[h0, Q0, x0]] < 10^-40]];
ctrl["a wrong entry is detected: A4 K with the A3 polynomial (q^4 - q^-2) G4 differs from cfL KA4", Simplify[toH[(q^4 - q^-2) g4] - cfL["KA4"][hh]] =!= 0];

out = <|"note" -> StringJoin[
     "agent a2 of lr8 (E8 large radius, stage A2), 15 Oct 2026: the corner integrals of E8 EXACTLY in hh, as Laurent polynomials in q = e^{i pi hh} times ",
     "G1 = Gamma(hh)Gamma(-2hh)/Gamma(-hh) [weights (-2,4)], G2 = Gamma(2hh)Gamma(-3hh)/Gamma(-hh) [(-4,6)], G3 = Gamma(3hh)Gamma(-4hh)/Gamma(-hh) [(-6,8)], ",
     "G4 = Gamma(4hh)Gamma(-5hh)/Gamma(-hh) [(-8,10)]. Local variable lambda = Lambda/kappa_p, kappa_p = e^{<varpi_p, X>}, varpi_p = lamP/2 (e8lg-fix.m); ",
     "the only branch rule: Lambda^hh = kappa_p^hh e^{hh ell_p}, ell_p = ell - <varpi_p, X>; lift k of an obstacle o_k = log lambda*_can + 2 pi i k gives q^{2k}. ",
     "A1, A2 = E6's lem:E6Icorner; A3 = E7's Lemma A3.2 (used at E6&E7, inside the quintic arm, on (f2..f5)); A4 NEW (corner p7, model v^5 - v^4 + lambda = 0, ",
     "lambda* = 256/3125, four small bottom labels, top relabelling of period 20); C = lem:E6Iplateau with E8's node data (x3 = t - i pi/10, arg r = pi/20). ",
     "The MODELS are leading-order local equations (e8a2-sym S1h: exact identities with corrections of degree >= 1 along d; the base-system hypotheses ",
     "b_k, a_k, g -> 1 and theta = w3/(-lambda_C) -> 1 are a1's, the remainders and regions of validity stage C/D). ",
     "The INTEGRALS are exact identities of meromorphic functions of hh (HAND proofs in REPORT.txt; FullSimplify in e8a2-sym; 60-digit quadrature of the ",
     "definitions = NUM confirmation in e8a2-quad-a4/-a3/-a12, e8a2-gapn, e8a2-plateau). FP = finite part (lem:E6IFP): top continued from Re hh < 0, bottom from Re hh > 0. ",
     "labelPredictedStage0 = the McKay label of stage 0's pattern [p], a PREDICTION, not certified (C2). Which integrals the nine strings use is for b."],
   "symbols" -> "hh = h (Re hh < 0); q = e^{i pi hh}; zz = 2/hh; Q3, x3 = node data; Qsym[k] = Q_k = e^{-<alpha_k, X>}; rr = r = e^{-x3/2}; aa, bb, cc, dd = <gamma, .> as in oneForm; n = gap index, i = label index, k = lift, kk = series index",
   "Gamma" -> <|"G1" -> g1, "G2" -> g2, "G3" -> g3, "G4" -> g4, "columnFactor" -> "G_p/zz is the column factor of A^{-1}_pred (e8lg-k2.m) for the fixed point p with tangent weights (-2,4), (-4,6), (-6,8), (-8,10) (e8a2-sym S3e)"|>,
   "corners" -> corners, "A1" -> a1, "A2" -> a2, "A3" -> a3, "A4" -> a4, "C" -> cnode,
   "verification" -> {"logs/e8a2-sym.log", "logs/e8a2-quad-a4-set1.log", "logs/e8a2-quad-a4-set2.log", "logs/e8a2-quad-a4-set3.log", "logs/e8a2-quad-a12-set1.log",
     "logs/e8a2-quad-a3-set1.log", "logs/e8a2-gapn.log", "logs/e8a2-plateau.log", "logs/e8a2-out.log"}|>;
Global`pkgPut[out, a2Dir <> "e8-corner-integrals.m"];
Print["  wrote e8-corner-integrals.m (", Global`pkgFileByteCount[a2Dir <> "e8-corner-integrals.m"], " bytes)", If[Global`pkgFileExistsQ[plFile], "", "  [EARLY VERSION: node per-label data pending]"]];
chk["O9: the written file reads back identical", Global`pkgGet[a2Dir <> "e8-corner-integrals.m"] === out];
summaryExit[];
