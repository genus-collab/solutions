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
(* e8a2-plateau.wls -- agent a2 of lr8: the node plateau for E8 (lem:E6Iplateau / lem:E7Iplateau with the E8 node data), exact in h and in Q3.
   Built by scripts/mk-plateau.py from the E7 script work/route2e7/lr7/a2/a2-plateau.wls (sha256 8875893a...): the node data, the geometry angle,
   the controls and the P5 inputs are E8's; the quadrature engine and the closed forms are unchanged (e8a2-lib.wl).
   E8 node data: C = E_3, neighbours 2, 4, 8 (e^{<a3,X'>} = w3^2/(Q3 w2 w4 w8), e8a2-sym S1b); x3 = <alpha_3, X> = t - i pi/10 (marks_3 = 6, the
   phase -2 pi i 6/120; d_3 = 1), Q3 = e^{-x3} = e^{i pi/10} e^{-t}, r = e^{-x3/2} = e^{i pi/20} e^{-t/2}; kappa_C = e^{<omega_3, X>} (level 199,
   phase -113 pi/12).  Model lambda = (1 - w)(1 - Q3/w).
   P1  the derivation steps (Euler integral, DLMF 15.6.5 form) against the log series, at E8's Q3;
   P2  quadrature of the DEFINITIONS K_C-, K_C+, the loop and the C-level passage at 4 h x t in {20, 8, 5} (1e-30), and t = 6/5 (informational);
   P3  the geometry of lem:E6Iplateau (b) for arg r = pi/20, t >= 5 (the hand bounds of REPORT section 4 and 400 sample radii); leading terms; J-basis;
   P4  the C-turn (c);  P5  A^{-1}_pred (e8lg-k2.m) decomposed into K_C-, K_C+ per ray and per label with R_E8 (O2, e8-s215.m, consumer checks);
   P6  controls.
   The original E7 header follows (its E7 data are replaced as stated above). *)
(* a2-plateau.wls -- agent a2: the node plateau for E7 (lem:E6Iplateau with the E7 node data), exact in h and in Q3.
   E7 node data: C = E_3, neighbours 2, 4, 7 (e^{<a3,X'>} = w3^2/(Q3 w2 w4 w7)); x3 = <alpha_3, X> = t - i pi/6 (marks_3 = 4, d_3 = 1), Q3 = e^{-x3},
   r = e^{-x3/2} = e^{i pi/12} e^{-t/2}; kappa_C = e^{<omega_3, X>} (level 102, phase -67 pi/12).  Model lambda = (1 - w)(1 - Q3/w).
   CLOSED FORMS (as E6, eq:E6IKCp and lem:E6Iplateau (b)): K_C+ = sum_k ((-h)_k/k!)^2 Q3^k [x3 + 2 psi(k+1) - 2 psi(k-h)], K_C- = K_C+ + 2 pi i 2F1(-h,-h;1;Q3).
   P1  the derivation steps (Euler integral on the negative real axis, DLMF 15.6.5 form) against the log series, at E7's Q3;
   P2  quadrature of the DEFINITIONS K_C-, K_C+ (rays from (1 -+ r)^2, upper root) at 4 h x t in {20, 8, 5}, the loop and the passage of
       rmk:E6Iplateauother, against the closed forms (1e-30); and at t = 6/5 (outside the lemma's t >= 5; reported separately);
   P3  the geometry of lem:E6Iplateau (b) for arg r = pi/12, t >= 5; the leading terms at t = 20; the J-basis columns (W, R);
   P4  the C-turn (c): the turn around lambda*_+ exchanges the two roots; the folded outgoing leg on the lower root is -K_C+;
   P5  the closed form A^{-1}_pred (e7lg-k2.m: LW, LR) decomposed into K_C- and K_C+ per ray, and per label with R(q)^{-1} (R-E7-proof.txt);
   P6  controls. *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "e8a2-lib.wl"];
proj = Global`pkgVProj;
Print["e8a2-plateau.wls   ", DateString[]];
hs = {-1/50 - I, -3/10 + I/5, -3/20, -2/5 + 7 I/10};
ts = {20, 8, 5};
x3Of[t_] := t - I Pi/10;             (* x_3 = <alpha_3, xi + t d> = -2 pi i 6/120 + t (E8) *)
Kser = 60;

section["P1  the steps of the derivation at E8's Q3"];
b1 = Table[Module[{x3 = x3Of[t], Q, eul, dl, ser},
     Q = Exp[-x3];
     eul = NIntegrate[y^(-h - 1) (1 + y)^h (y + Q)^h, {y, 0, Abs[Q], 1, 10, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 40, Method -> "DoubleExponential"];
     dl = N[Beta[-h, -h] Hypergeometric2F1[-h, -h, -2 h, 1 - Q], 60];
     ser = N[KCpSer[h, Q, x3], 60];
     {h, t, relErr[eul, ser], relErr[dl, ser]}], {h, hs[[2 ;; 3]]}, {t, {5, 6/5}}];
Do[Print["  h = ", InputForm[r[[1]]], ", t = ", r[[2]], ":  |Euler integral/series - 1| = ", sfE[r[[3]]], ",  |B(-h,-h) 2F1(-h,-h;-2h;1-Q)/series - 1| = ", sfE[r[[4]]]], {r, Flatten[b1, 1]}];
chk["P1: the Euler integral on the negative axis and the DLMF 15.6.5 form both equal the log series K_C+ at E8's Q3 = e^{i pi/10 - t} (to 1e-25)",
  AllTrue[Flatten[b1, 1], #[[3]] < 10^-25 && #[[4]] < 10^-25 &]];

section["P2  quadrature of the definitions"];
kCnum[h_, t_, sgn_, rootPick_: "big"] := Module[{x3 = x3Of[t], Q, r, lamStar, logc, f, pick, ubr, U2 = 8, s2, main, Z2},
   Q = N[Exp[-x3], 80]; r = N[Exp[-x3/2], 80];
   lamStar = (1 + sgn r)^2; logc = 2 Log[1 + sgn r];
   pick = If[rootPick === "big", First[SortBy[#, -Abs[#] &]] &, First[SortBy[#, Abs[#] &]] &];
   f[u_?NumericQ] := Module[{s = 1 + u^2, Z}, Z = pick[rootsC[lamStar s, Q]]; Exp[h (logc + Log[s])] omC[Z, Q] lamStar 2 u];
   ubr = Union[Select[Sqrt[Abs[r]] 2^Range[-4, 12], # < 1 &], {0, 1, 2, 4, U2}];
   main = nint[f, ubr];
   s2 = 1 + U2^2; Z2 = pick[rootsC[N[lamStar s2, wp + 20], Q]];
   main + If[rootPick === "big",
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, 0, s2, Kser],
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, -4, s2, Kser]]];
(* run 1 (logs/a2-plateau-run1.log) used s1 = 1/10 at every t: at t = 6/5 the bottom Puiseux series (radius |lambda*_-| = 0.241 there) converged
   only to ~1e-28 at the junction (ratio 0.41, 60 terms), and the informational t = 6/5 check failed at 3.3e-28 > 1e-30; the junction is now
   s1 = min(1/10, |lambda*_-|/10): 0.085 at t = 5, 0.09999 at t = 20, 0.024 at t = 6/5 (run 2: the passage agrees to < 1e-63 at every t) *)
pCnum[h_, t_] := Module[{x3 = x3Of[t], Q, c = -1, logc = I Pi, f, s1, s2 = 64, bot, mid, Z1, Z2},
   Q = N[Exp[-x3], 80]; s1 = Min[1/10, Rationalize[N[Abs[(1 - Exp[-x3/2])^2]/10, 20], 10^-12]];
   f[s_?NumericQ] := Module[{Z = First[SortBy[rootsC[c s, Q], -Abs[#] &]]}, Exp[h (logc + Log[s])] omC[Z, Q] c];
   Z1 = First[SortBy[rootsC[N[c s1, wp + 20], Q], -Abs[#] &]]; Z2 = First[SortBy[rootsC[N[c s2, wp + 20], Q], -Abs[#] &]];
   bot = bottomFP[h, logc, 1, {{2, 0, Function[{y, mu}, y^2 - (1 + Q - c mu) y + Q], {N[1, 100], Q}, Z1}}, 0, s1, Kser];
   mid = nint[f, Union[{s1, 1/2, 1, 2, 4, 8, 16, 32, s2}, If[s1 < 1/10, {1/10}, {}]]];
   bot + mid + topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + c y - (1 + Q) ee y + Q ee^2], {N[-c, 100], N[0, 100]}, Z2}}, 0, s2, Kser]];
loopNum[h_, t_, N0_: 512] := Module[{x3 = x3Of[t], Q, rho, zs},
   Q = N[Exp[-x3], 80]; rho = Sqrt[Abs[Q]];
   zs = Table[rho Exp[2 Pi I (j + 1/3)/N0], {j, 0, N0 - 1}];
   Total[Exp[h Log[(1 - #) (1 - Q/#)]] & /@ zs] 2 I (2 Pi/N0)];
res = <||>;
runPl[h_, t_] := Module[{t0 = AbsoluteTime[], x3 = x3Of[t], Q, v, cf},
   Q = Exp[-x3];
   v = <|"KCm" -> kCnum[h, t, -1], "KCp" -> kCnum[h, t, 1], "loop" -> loopNum[h, t], "PC" -> pCnum[h, t]|>;
   cf = <|"KCm" -> KCmSer[h, N[Q, 80], x3], "KCp" -> KCpSer[h, N[Q, 80], x3], "loop" -> loopCf[h, N[Q, 80]], "PC" -> PCcf[h, N[Q, 80]]|>;
   res[{h, t}] = <|"num" -> v, "cf" -> cf|>;
   Print["  h = ", InputForm[h], ", t = ", t, " (|Q3| = ", sfE[Abs[N[Q]]], ")   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 5], " quadrature ", s12[v[k]], "   closed form ", s12[cf[k]], "   rel. error ", sfE[relErr[v[k], cf[k]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]];
Do[runPl[h, t], {h, hs}, {t, ts}];
main = Select[Keys[res], MemberQ[ts, #[[2]]] &];
Do[chk["P2: " <> k <> " quadrature = closed form to 1e-30 at all 4 h x t in {20, 8, 5} (tracked precision >= 35)",
   AllTrue[main, relErr[res[#]["num"][k], res[#]["cf"][k]] < 10^-30 && Precision[res[#]["num"][k]] >= 35 &]], {k, {"KCm", "KCp", "loop", "PC"}}];
chk["P2: K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q3) = loop/2 on the quadrature values (1e-30)",
  AllTrue[main, relErr[res[#]["num"]["KCm"] - res[#]["num"]["KCp"], res[#]["num"]["loop"]/2] < 10^-30 &]];
Do[runPl[h, 6/5], {h, hs[[2 ;; 3]]}];
chk["P2 (outside the lemma's range t >= 5, informational): the four closed forms also hold at t = 6/5 (|Q3| = 0.30) to 1e-30 at 2 h",
  AllTrue[Select[Keys[res], #[[2]] == 6/5 &], Function[key, AllTrue[{"KCm", "KCp", "loop", "PC"}, relErr[res[key]["num"][#], res[key]["cf"][#]] < 10^-30 &]]]];

section["P3  geometry (arg r = pi/20), leading terms, J-basis"];
Module[{rho, th = Pi/20, aP, aM, ok, okB},
  (* for r = rho e^{i pi/12}, 0 < rho <= e^{-5/2}: directions of Sigma_+- and of I, and the side of 0 *)
  aP[rho_] := 2 Arg[1 + rho Exp[I th]]; aM[rho_] := 2 Arg[1 - rho Exp[I th]];
  ok = AllTrue[Table[N[Exp[-5/2] k/400, 30], {k, 1, 400}], Function[p, 0 < aP[p] <= 2 p Sin[th] && -2 p Sin[th]/(1 - p) <= aM[p] < 0 && aP[p] < th && aM[p] > th - Pi &&
       Re[(0 - (1 - p Exp[I th])^2) Conjugate[Exp[I th - I Pi/2]]] < 0 && Im[(0 - (1 - p Exp[I th])^2) Exp[-I th]] > 0]];
  (* the hand bounds (REPORT section 4): 0 < arg(1+r) <= |r| sin th, 0 < -arg(1-r) <= |r| sin th/(1 - |r|); at |r| = e^{-5/2}: *)
  okB = N[2 Exp[-5/2] Sin[th], 30] < N[th, 30] && N[2 Exp[-5/2] Sin[th]/(1 - Exp[-5/2]), 30] < N[Pi - th, 30];
  Print["  hand bounds at |r| = e^{-5/2}: 2|r| sin(pi/20) = ", N[2 Exp[-5/2] Sin[th], 6], " < pi/20 = ", N[th, 6], ";  2|r| sin(pi/20)/(1 - |r|) = ", N[2 Exp[-5/2] Sin[th]/(1 - Exp[-5/2]), 6]];
  chk["P3a: for |r| <= e^{-5/2}, arg r = pi/20: Sigma_+ leaves lambda*_+ at an angle in (0, 2|r| sin(pi/20)] (< pi/20, the direction of I), Sigma_- leaves lambda*_- at an angle in [-2|r| sin(pi/20)/(1-|r|), 0), and 0 lies on the counterclockwise side of the line through I (hand bounds; 400 sample radii)", ok && okB]];
Do[Module[{x3 = x3Of[20], rm, rp},
   rm = relErr[res[{h, 20}]["num"]["KCm"], KCmLead[h, x3]]; rp = relErr[res[{h, 20}]["num"]["KCp"], KCpLead[h, x3]];
   res[{"lead", h}] = {rm, rp};
   Print["  t = 20, h = ", InputForm[h], ": |K_C-/(x3 + 2 pi i - 2 H_{-1-h}) - 1| = ", sfE[rm], ",  |K_C+/(x3 - 2 H_{-1-h}) - 1| = ", sfE[rp],
    "   (|Q3 x3| = ", sfE[Abs[N[Exp[-x3] x3]]], ")"]], {h, hs}];
chk["P3b: at t = 20 the leading terms hold to 1e-6 relative (first omitted term ~ h^2 Q3 (x3 + ..), |Q3 x3| = 4e-8)", AllTrue[hs, Max[res[{"lead", #}]] < 10^-6 &]];
Module[{sol, aW, a1, zz, x3, c},
  sol = First[Solve[Thread[CoefficientList[aW (-x3) + a1 zz - (x3 + c), x3] == 0], {aW, a1}]];
  chk["P3c: with J_{1_C} = z kappa_C^h and J_{omega_C} = -x3 kappa_C^h (the E8 analogue of eq:E6Iscale, P3's INPUT): kappa_C^h (x3 + c) = -J_omega + (c/z) J_1C, so kappa^h K_C-+ have (W, z A_1C) = (-1, 2 pi i [C-] - 2 H_{-1-h}): W = -1, R = 2i (C-), 0 (C+) in z A_1C = 2 W H + pi R",
   (aW /. sol) == -1 && Simplify[(zz a1 /. sol) - c] === 0]];

section["P4  the C-turn at lambda*_+ (lem:E6Iplateau (c))"];
Module[{t = 5, Q, r, lp, Zup, path, cur, ok = True, nst = 4000, rad, Zend, other},
  Q = N[Exp[-x3Of[t]], 50]; r = N[Exp[-x3Of[t]/2], 50]; lp = (1 + r)^2;
  (* start on Sigma_+ at lambda = lambda*_+ (1 + eps) on the upper root, go once counterclockwise around lambda*_+ on |lambda - lambda*_+| = eps |lambda*_+| *)
  rad = Abs[r]/10;
  cur = First[SortBy[rootsC[lp + rad, Q], -Abs[#] &]];
  Do[Module[{lam = lp + rad Exp[2 Pi I k/nst], new}, new = rootsC[lam, Q]; cur = First[SortBy[new, Abs[# - cur] &]]], {k, 1, nst}];
  Zend = cur; other = Q/First[SortBy[rootsC[lp + rad, Q], -Abs[#] &]];
  Print["  after one turn around lambda*_+ (radius |r|/10, t = 5): |Z_end - Q3/Z_up| = ", sfE[Abs[Zend - other]], ",  |Z_end - Z_up| = ", sfE[Abs[Zend - Q/other]]];
  chk["P4a: one counterclockwise turn around lambda*_+ alone carries the upper root to the lower root Q3/Z_up", Abs[Zend - other] < 10^-30 && Abs[Zend - Q/other] > 10^-3];
  Module[{h0 = -3/10 + I/5, low, up},
   low = kCnum[h0, t, 1, "small"]; up = res[{h0, 5}]["num"]["KCp"];
   Print["  int over Sigma_+ on the lower root of lambda^h dlog(Z^2/Q3): ", s12[low], ";  -K_C+ = ", s12[-up], ";  rel. ", sfE[relErr[low, -up]]];
   chk["P4b: the folded outgoing leg: int_{Sigma_+} lambda^h dlog(Z_low^2/Q3) = -K_C+ (1e-30), so the C-turn of omega_gamma at lift k is -<gamma, alpha_3> q^{2k} K_C+",
    relErr[low, -up] < 10^-30]]];

section["P5  the closed form A^{-1}_pred decomposed into K_C- and K_C+ (per ray, and per label with R(q)^{-1}, R = R_E8 of O2)"];
k2 = Global`pkgGet[proj <> "/work/eki/data/e8lg-k2.m"];
LW = "LW" /. k2; LR = "LR" /. k2;
Print["  rays ", "rays" /. k2, ";  LW = ", InputForm[LW], ";  LR = ", InputForm[LR]];
cm = Expand[LR/(2 I)]; cp = Expand[-LW - cm];
Print["  per ray: c_- = R/(2i) = ", InputForm[cm], ";   c_+ = -W - c_- = ", InputForm[cp]];
laurentZ[p_] := Module[{e = Expand[p q^200]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
chk["P5a: per ray, c_- = R/(2i) and c_+ = -W - c_- are integer Laurent polynomials in q (so the (omega_C, 1_C) columns are c_- K_C- + c_+ K_C+ in the J-basis)",
  AllTrue[Join[cm, cp], laurentZ]];
sha[f_] := ToLowerCase[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64]];
s215 = proj <> "/work/route2e8/o2/s215/data/e8-s215.m";
d215 = Global`pkgGet[s215];
Print["  e8-s215.m sha256 ", sha[s215], ";  verdict ", d215["verdict"]["result"], ";  script sha256 ", d215["script"]["sha256"]];
chk["P5b: the consumer checks of the brief on O2's R: e8-s215.m has verdict ALL CHECKS PASSED, script sha256 999da24d.., records orb sha256 b76d0fc5.., file sha256 83a5311a.., and no e8-s215.FAILED.m beside it",
  d215["verdict"]["result"] === "ALL CHECKS PASSED" && d215["script"]["sha256"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034" &&
   MemberQ[Lookup[d215["inputs"], "sha256"], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"] &&
   sha[s215] === "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a" && ! Global`pkgFileExistsQ[proj <> "/work/route2e8/o2/s215/data/e8-s215.FAILED.m"]];
labs = d215["columns"]; Rm = d215["R"] /. qQ -> q;
Print["  R_E8 (rows m = ", d215["rows"], "; columns ", labs, "): det = ", Factor[Det[Rm]]];
chk["P5c: R rows = the rays {30, m} of e8lg-k2.m in the same order; det R(q) = -4 q^210",
  d215["rows"] == ("rays" /. k2)[[All, 2]] && ("rays" /. k2)[[All, 1]] == ConstantArray[30, 9] && Simplify[Det[Rm] + 4 q^210] === 0];
cmT = Expand[Simplify[Inverse[Rm] . cm]]; cpT = Expand[Simplify[Inverse[Rm] . cp]];
Do[Print["    label ", StringPadRight[labs[[i]], 4], ": c_-(T) = ", InputForm[cmT[[i]]], ",  c_+(T) = ", InputForm[cpT[[i]]]], {i, 9}];
chk["P5d (observed): per label (T = R^{-1} Pi), c_-(T_b) and c_+(T_b) are integer Laurent polynomials in q", AllTrue[Join[cmT, cpT], laurentZ]];
Print["  (observed, for the bookkeeping agent: the labels with c_-(T_b) != 0 are ", Pick[labs, (# =!= 0) & /@ cmT], "; with c_+(T_b) != 0: ", Pick[labs, (# =!= 0) & /@ cpT], ")"];
res["P5"] = <|"cmRay" -> cm, "cpRay" -> cp, "cmT" -> AssociationThread[labs -> cmT], "cpT" -> AssociationThread[labs -> cpT]|>;

section["P6  controls"];
ctrl["dropping the loop term: the K_C- quadrature against the K_C+ closed form misses by > 1e-20 at all (h, t)",
  AllTrue[main, relErr[res[#]["num"]["KCm"], res[#]["cf"]["KCp"]] > 10^-20 &]];
Module[{bad = Table[relErr[res[{h, 20}]["num"]["KCp"], x3Of[20] - 2 HarmonicNumber[h]], {h, hs}]},
  Print["  K_C+ at t = 20 against x3 - 2 H_h (H_h in place of H_{-1-h}): rel. miss ", sfE /@ bad];
  ctrl["H_h in place of H_{-1-h}: the leading form misses K_C+ at t = 20 by > 1e-6 at every h", AllTrue[bad, # > 10^-6 &]]];
Module[{wl = Table[kCnum[h, 5, -1, "small"], {h, Take[hs, 2]}]},
  ctrl["the other half (|Z| < |r|) gives -K_C- (misses K_C- by > 1e-20, equals -K_C- to 1e-30)",
   AllTrue[Range[2], relErr[wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] > 10^-20 && relErr[-wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] < 10^-30 &]]];
ctrl["the other lift of log lambda (log lambda + 2 pi i, factor q^2) misses by > 1e-20",
  AllTrue[hs, relErr[qq[#]^2 res[{#, 5}]["num"]["KCm"], res[{#, 5}]["cf"]["KCm"]] > 10^-20 &]];
ctrl["E7's node data (x3 = t - i pi/6) in place of E8's misses the E8 quadrature of K_C+ at t = 5 by > 1e-20",
  AllTrue[hs, relErr[res[{#, 5}]["num"]["KCp"], KCpSer[#, N[Exp[-(5 - I Pi/6)], 80], 5 - I Pi/6]] > 10^-20 &]];
Global`pkgPut[<|"note" -> "agent a2 (lr8), e8a2-plateau: the E8 node plateau integrals (quadrature vs closed forms; keys {h, t}; NUM), leading terms, P5 decomposition (EXACT).",
   "hs" -> hs, "ts" -> ts, "res" -> res|>, a2Dir <> "data/e8a2-plateau.m"];
Print["  wrote data/e8a2-plateau.m"];
summaryExit[];
