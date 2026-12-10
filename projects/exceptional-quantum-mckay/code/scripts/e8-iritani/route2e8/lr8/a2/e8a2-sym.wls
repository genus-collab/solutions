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
(* e8a2-sym.wls -- agent a2 of lr8 (E8 large radius, stage A2): the EXACT part (symbolic identities; no quadrature).
   S0  inputs (read only) and their sha256.
   S1  the E8 arms and the LEADING-ORDER local models of the seven isolated corners: root monomials, arm products, the grade-zero orbit
       sums (arm polynomials: cubic {2,1}, quintic {4,5,6,7}, quadratic {8}), the scale weights varpi_p = lamP/2 (e8lg-fix.m), the levels
       along d = (2,1,1,2,1,1,1,3) and the phases; for each corner the scaled arm polynomial = model(v, m_p lambda) + corrections whose
       coefficients are Q-monomials of POSITIVE degree along d (exact polynomial identities; the base-system hypotheses are a1's).
       The A4 model facts used by the proofs: no non-real root on Re v = 0 for real lambda; the invariant 4 Arg v + Arg(v - 1) on the
       gap-0 line; the factorisation at lambda*; the local form lambda - lambda* = -(32/25)(v - 4/5)^2 + ...
   S2  the model one-forms of all 120 positive roots of E8 at the nine corners (anti-invariant parts), from the root monomials.
   S3  closed forms: Beta forms = Laurent polynomial x G (A1, A2 of E6; A3 of E7; A4 new), FullSimplify and 60-digit spot checks; the uniform
       A_n Beta forms for n = 1..4; Laurent integrality; the column factors of A^{-1}_pred (e8lg-k2.m) are G_m/z at the seven corners.
   S4  A4: relations, gap-n passages, hairpins (k = -3..22), passages of a root (n = 0..19, symbolic), relabelling (bijective, period exactly 20);
       A3 (E6&E7) and A1/A2 relations re-derived.
   S5  controls (wrong Gamma factor, wrong relabelling, wrong coefficients, wrong sign) must be detected.
   Inputs (read only): PROJECT/scripts/data/e8/e8-group-data.m (Cart, marks, posRoots), PROJECT/work/eki/data/e8lg-fix.m (pts, lamP, lamC,
   Cinv, arms), PROJECT/work/eki/data/e8lg-k2.m (AinvClosed, LP, wts, ptNames). *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "e8a2-lib.wl"];
proj = Global`pkgVProj;
Print["e8a2-sym.wls   ", DateString[]];
sha[f_] := ToLowerCase[IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64]];
section["S0  inputs"];
inGD = proj <> "/scripts/data/e8/e8-group-data.m"; inFX = proj <> "/work/eki/data/e8lg-fix.m"; inK2 = proj <> "/work/eki/data/e8lg-k2.m";
Do[Print["  ", f, "  sha256 ", sha[f]], {f, {inGD, inFX, inK2}}];
chk["S0: e8-group-data.m 4a106673.., e8lg-fix.m e7a607f6.., e8lg-k2.m 75efd75d.. (the hashes of the brief and of stage 0)",
  StringTake[sha[inGD], 8] == "4a106673" && StringTake[sha[inFX], 8] == "e7a607f6" && StringTake[sha[inK2], 8] == "75efd75d"];
gd = Global`pkgGet[inGD]; fx = Global`pkgGet[inFX]; k2 = Global`pkgGet[inK2];
Cart = "Cart" /. gd; marks = "marks" /. gd; posRoots = "posRoots" /. gd; dd = {2, 1, 1, 2, 1, 1, 1, 3};
Cinv = Inverse[Cart];
omega[i_] := Cinv[[i]];
dyn[r_] := r . Cart;
refl[k_, r_] := r - dyn[r][[k]] UnitVector[8, k];
orbitUnder[gens_, r0_] := FixedPoint[Union[#, Flatten[Table[refl[k, x], {k, gens}, {x, #}], 1]] &, {r0}];

section["S1  the E8 arms, the arm polynomials and the leading-order local models of the seven corners"];
chk["S1a: Cart = the E8 Cartan matrix of the project labelling (chain 1-..-7, node 8 on node 3), marks (2,4,6,5,4,3,2,3), 120 positive roots, Cinv = e8lg-fix.m Cinv",
  Cart == Table[Which[i == j, 2, MemberQ[{{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}, Sort[{i, j}]], -1, True, 0], {i, 8}, {j, 8}] &&
   marks == {2, 4, 6, 5, 4, 3, 2, 3} && Length[posRoots] == 120 && Cinv == ("Cinv" /. fx) && Total[marks Table[UnitVector[8, k], {k, 8}]] . Cart == UnitVector[8, 7]];
rm[k_] := (1/Q[k]) Product[w[j]^Cart[[k, j]], {j, 8}];
ee = {w[1], Q[1] w[2]/w[1], Q[1] Q[2] w[3]/w[2]};
ff = {w[7], Q[7] w[6]/w[7], Q[7] Q[6] w[5]/w[6], Q[7] Q[6] Q[5] w[4]/w[5], Q[7] Q[6] Q[5] Q[4] w[3]/w[4]};
gg = {w[8], Q[8] w[3]/w[8]};
chk["S1b: root monomials: e^<a1,X'> = e1/e2, e^<a2,X'> = e2/e3, e^<a7,X'> = f1/f2, e^<a6,X'> = f2/f3, e^<a5,X'> = f3/f4, e^<a4,X'> = f4/f5, e^<a8,X'> = g1/g2, e^<a3,X'> = w3^2/(Q3 w2 w4 w8)",
  Simplify[{rm[1] - ee[[1]]/ee[[2]], rm[2] - ee[[2]]/ee[[3]], rm[7] - ff[[1]]/ff[[2]], rm[6] - ff[[2]]/ff[[3]], rm[5] - ff[[3]]/ff[[4]], rm[4] - ff[[4]]/ff[[5]],
     rm[8] - gg[[1]]/gg[[2]], rm[3] - w[3]^2/(Q[3] w[2] w[4] w[8])}] === ConstantArray[0, 8]];
chk["S1c: arm products e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3",
  Simplify[{Times @@ ee - Q[1]^2 Q[2] w[3], Times @@ ff - Q[7]^4 Q[6]^3 Q[5]^2 Q[4] w[3], Times @@ gg - Q[8] w[3]}] === {0, 0, 0}];
orbSum[i_, gens_] := Module[{orb = orbitUnder[gens, omega[i]]},
   {Length[orb], Total[(Product[Q[k]^(omega[i] - #)[[k]], {k, 8}] Product[w[j]^dyn[#][[j]], {j, 8}]) & /@ orb],
    AllTrue[orb, (AllTrue[omega[i] - #, IntegerQ[#] && # >= 0 &] && (omega[i] - #)[[3]] == 0) &]}];
oe = {orbSum[1, {1, 2}], orbSum[2, {1, 2}]};
of = {orbSum[7, {4, 5, 6, 7}], orbSum[6, {4, 5, 6, 7}], orbSum[5, {4, 5, 6, 7}], orbSum[4, {4, 5, 6, 7}]};
og = orbSum[8, {8}];
esym[k_, l_] := SymmetricPolynomial[k, l];
Print["  orbit sizes: W(A2) on omega_1, omega_2: ", oe[[All, 1]], ";  W(A4) on omega_7, .., omega_4: ", of[[All, 1]], ";  W(A1) on omega_8: ", og[[1]]];
chk["S1d: grade-zero orbit sums (alpha_3-grade 0, Q-exponents >= 0): S_1 -> e1(e), S_2 -> e2(e)/Q1; S_7 -> e1(f), S_6 -> e2(f)/Q7, S_5 -> e3(f)/(Q7^2 Q6), S_4 -> e4(f)/(Q7^3 Q6^2 Q5); S_8 -> e1(g)",
  oe[[All, 1]] == {3, 3} && of[[All, 1]] == {5, 10, 10, 5} && og[[1]] == 2 && AllTrue[Join[oe, of, {og}], #[[3]] &] &&
   Simplify[{oe[[1, 2]] - esym[1, ee], oe[[2, 2]] - esym[2, ee]/Q[1], of[[1, 2]] - esym[1, ff], of[[2, 2]] - esym[2, ff]/Q[7], of[[3, 2]] - esym[3, ff]/(Q[7]^2 Q[6]),
      of[[4, 2]] - esym[4, ff]/(Q[7]^3 Q[6]^2 Q[5]), og[[2]] - esym[1, gg]}] === ConstantArray[0, 7]];
(* arm polynomials in the normalised symbols (a1, a2; b1..b4; g) *)
Ae[mu_] := mu^3 - a1 mu^2 + Q[1] a2 mu - Q[1]^2 Q[2] w[3];
Af[mu_] := mu^5 - b1 mu^4 + Q[7] b2 mu^3 - Q[7]^2 Q[6] b3 mu^2 + Q[7]^3 Q[6]^2 Q[5] b4 mu - Q[7]^4 Q[6]^3 Q[5]^2 Q[4] w[3];
Ag[mu_] := mu^2 - g mu + Q[8] w[3];
chk["S1e: prod (mu - e_i) = Ae(mu), prod (mu - f_i) = Af(mu), prod (mu - g_i) = Ag(mu) with (a1, a2, b1, .., b4, g) = the grade-zero orbit sums",
  Simplify[{Expand[Times @@ (mu - # & /@ ee)] - (Ae[mu] /. {a1 -> oe[[1, 2]], a2 -> oe[[2, 2]]}),
     Expand[Times @@ (mu - # & /@ ff)] - (Af[mu] /. {b1 -> of[[1, 2]], b2 -> of[[2, 2]], b3 -> of[[3, 2]], b4 -> of[[4, 2]]}),
     Expand[Times @@ (mu - # & /@ gg)] - (Ag[mu] /. g -> og[[2]])}] === {0, 0, 0}];
lamP = "lamP" /. fx; ptN = "pts" /. fx;
varpiP = lamP/2;
Print["  pts: ", ptN[[All, 1]], ";  varpi_p - omega_3 = ", (# - omega[3]) & /@ varpiP];
chk["S1f: varpi_p = lamP/2 and varpi_p - omega_3 = a2, 2a1+a2, a4, a4+2a5, a4+2a5+3a6, a4+2a5+3a6+4a7, a8 for E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8; lamC/2 = omega_3; tangent weights (-2m, 2m+2)",
  ptN[[All, 1]] == {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"} &&
   ((# - omega[3]) & /@ varpiP) == {{0, 1, 0, 0, 0, 0, 0, 0}, {2, 1, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0, 0, 0}, {0, 0, 0, 1, 2, 0, 0, 0},
     {0, 0, 0, 1, 2, 3, 0, 0}, {0, 0, 0, 1, 2, 3, 4, 0}, {0, 0, 0, 0, 0, 0, 0, 1}} && ("lamC" /. fx)/2 == omega[3] &&
   ptN[[All, 3]] == {{-2, 4}, {-4, 6}, {-2, 4}, {-4, 6}, {-6, 8}, {-8, 10}, {-2, 4}}];
levels = varpiP . dd; phases = -(2/120) varpiP . marks;
Print["  levels along d = (2,1,1,2,1,1,1,3): ", levels, " (C: ", omega[3] . dd, ");  phases/pi: ", phases, " (C: ", -(2/120) omega[3] . marks, ")"];
chk["S1g: levels (200, 204, 201, 203, 206, 210, 202), C 199; phases/pi (-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15), C -113/12 (stage 0, lr REPORT 2.3)",
  levels == {200, 204, 201, 203, 206, 210, 202} && omega[3] . dd == 199 && phases == {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15} &&
   -(2/120) omega[3] . marks == -113/12];
(* leading-order local models: Ahat(v) = A(s v)/N;  w3 = -lambdaC theta (theta := w3/(-lambda_C));  lambda = rho_p lambda_C, rho_p = Q^{varpi_p - omega_3} *)
rhoOf[p_] := Product[Q[k]^(varpiP[[p]] - omega[3])[[k]], {k, 8}];
modelPoly[typ_, v_, lam_] := Switch[typ, "A1", v^2 - v - lam, "A2", v^3 - v^2 + lam, "A3", v^4 - v^3 - lam, "A4", v^5 - v^4 + lam];
cornerSpec = {
   (* name, point index, type, arm poly, s_p, N_p (as functions of s), multiplier m_p *)
   {"E2&E1", 1, "A1", Ae, Q[1] a2/a1, -a1 #^2 &, th a1/a2^2},
   {"p1", 2, "A2", Ae, a1, #^3 &, th/a1^3},
   {"E4&E5", 3, "A1", Af, Q[7] Q[6] Q[5] b4/b3, -Q[7]^2 Q[6] b3 #^2 &, th b3/b4^2},
   {"E5&E6", 4, "A2", Af, Q[7] Q[6] b3/b2, Q[7] b2 #^3 &, th b2^2/b3^3},
   {"E6&E7", 5, "A3", Af, Q[7] b2/b1, -b1 #^4 &, th b1^3/b2^4},
   {"p7", 6, "A4", Af, b1, #^5 &, th/b1^5},
   {"p8", 7, "A1", Ag, g, #^2 &, th/g^2}};
locRes = Table[Module[{name = c[[1]], p = c[[2]], typ = c[[3]], A = c[[4]], s = c[[5]], Nf = c[[6]], m = c[[7]], ah, diff, dsub, coefs, degs},
    ah = Expand[A[s vv]/Nf[s]] /. w[3] -> -(lam/rhoOf[p]) th;
    diff = Expand[ah - modelPoly[typ, vv, lam m]];
    dsub = Expand[diff /. Q[k_] :> dl^dd[[k]] Q[k]];
    coefs = DeleteCases[CoefficientList[dsub, vv], 0];
    degs = If[coefs === {}, {Infinity}, Flatten[(Exponent[#, dl, Min] & /@ (Expand[#] & /@ coefs))]];
    {name, typ, Min[degs], diff, Expand[ah /. dl -> 0]}], {c, cornerSpec}];
Do[Print["  ", StringPadRight[r[[1]], 6], " ", r[[2]], ":  A(s v)/N - model(v, m lambda) = ", InputForm[r[[4]]], ";  minimal degree along d of the corrections: ", r[[3]]], {r, locRes}];
chk["S1h: at each of the seven corners the scaled arm polynomial equals model(v, m_p lambda) + corrections, every correction coefficient a Q-monomial of degree >= 1 along d (exact; m_p = theta x ratio of normalised symbols, theta = w3/(-lambda_C))",
  AllTrue[locRes, #[[3]] >= 1 &]];
Print["  multipliers m_p (-> 1 under the hypotheses b_k, a_k, g -> 1 and theta -> 1; a1's base system): ", Table[{c[[1]], InputForm[c[[7]]]}, {c, cornerSpec}]];
(* the A4 model facts *)
Module[{lamA4 = v^4 (1 - v), y, disc},
  chk["S1i: A4: on Re v = 0, v = i y: Im(v^4 (1 - v)) = -y^5, so no non-real root of v^5 - v^4 + lambda (lambda real) lies on the imaginary axis",
   Simplify[ComplexExpand[Im[(I y)^4 (1 - I y)]] + y^5] === 0];
  disc = Discriminant[v^5 - v^4 + lam, v];
  chk["S1j: A4: discriminant = c lam^3 (3125 lam - 256); v^5 - v^4 + 256/3125 = (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125); lambda - lambda* = -(32/25)(v - 4/5)^2 + O((v - 4/5)^3); the other three roots have modulus < 4/5",
   Expand[disc - (disc /. lam -> 1)/(3125 - 256) lam^3 (3125 lam - 256)] === 0 &&
    Expand[v^5 - v^4 + 256/3125 - (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125)] === 0 &&
    Expand[Normal[Series[lamA4 - 256/3125, {v, 4/5, 2}]] + 32/25 (v - 4/5)^2] === 0 &&
    Max[Abs[v /. NSolve[v^3 + 3/5 v^2 + 8/25 v + 16/125 == 0, v, WorkingPrecision -> 40]]] < 4/5];
  chk["S1k: A4 real roots: for lambda = -sigma < 0 exactly one real root, in (1, oo); for 0 < lambda < 256/3125 three real roots, in (-oo, 0), (0, 4/5), (4/5, 1); for lambda > 256/3125 exactly one, in (-oo, 0) (samples; max of v^4 (1-v) on (0,1) is 256/3125)",
   (Sort[v /. NSolve[v^5 - v^4 - 1/7 == 0, v, Reals]] /. {x_} :> (x > 1)) === True &&
    (Sort[v /. NSolve[v^5 - v^4 + 1/20 == 0, v, Reals]] /. {x_, y1_, z_} :> (x < 0 < y1 < 4/5 < z < 1)) === True &&
    (Sort[v /. NSolve[v^5 - v^4 + 1/5 == 0, v, Reals]] /. {x_} :> (x < 0)) === True && MaxValue[{v^4 (1 - v), 0 < v < 1}, v] == 256/3125];
  (* bottom series: v1 = 1 - lambda - 4 lambda^2 + ..; small roots v = mu + mu^2/4 + .. with mu^4 = lambda *)
  chk["S1l: A4 Puiseux: v1 = 1 - lambda - 4 lambda^2 + O(lambda^3); y = mu (1 - y)^{-1/4} = mu + mu^2/4 + (7/32) mu^3 + ..  solves y^4 (1 - y) = mu^4; top: v = 1/5 + nu + O(nu^-1) with nu^5 = -lambda",
   Normal[Series[(1 - lam - 4 lam^2)^4 (1 - (1 - lam - 4 lam^2)) - lam, {lam, 0, 2}]] === 0 &&
    Normal[Series[(mu + mu^2/4 + 7/32 mu^3)^4 (1 - (mu + mu^2/4 + 7/32 mu^3)) - mu^4, {mu, 0, 6}]] === 0 &&
    Expand[Coefficient[Expand[(1/5 + nu)^5 - (1/5 + nu)^4], nu, 4]] === 0]];
Print["  ==> the leading-order local models are those of the corner table (A1: v^2 - v = lambda, A2: v^3 - v^2 + lambda = 0, A3: v^4 - v^3 - lambda = 0, A4: v^5 - v^4 + lambda = 0)."];

section["S2  model one-forms of the 120 positive roots at the nine E8 corners (anti-invariant parts)"];
(* log w in the arm variables: w1 = e1, w2 = e1 e2/Q1; w7 = f1, w6 = f1 f2/Q7, w5 = f1 f2 f3/(Q7^2 Q6), w4 = f1 f2 f3 f4/(Q7^3 Q6^2 Q5); w8 = g1 *)
xCoef[gm_] := Module[{L = dyn[gm]}, <|"e" -> {L[[1]] + L[[2]], L[[2]], 0}, "f" -> {L[[7]] + L[[6]] + L[[5]] + L[[4]], L[[6]] + L[[5]] + L[[4]], L[[5]] + L[[4]], L[[4]], 0},
    "g" -> {L[[8]], 0}|>];
anti[x_] := x - Mean[x];
pair[gm_, k_] := gm . Cart[[All, k]];
chk["S2a: the change of variables: sum_j L_j log w_j = sum_i x_e,i log e_i + sum_i x_f,i log f_i + x_g log g1 + L3 log w3 + (Q-terms), checked as monomial identities for 8 random Dynkin vectors",
  Module[{ok = True}, SeedRandom[151020261];
   Do[Module[{L = RandomInteger[{-5, 5}, 8], x, lhs, rhs, gm},
      gm = L . Inverse[Cart]; x = xCoef[gm];
      lhs = Product[w[j]^L[[j]], {j, 8}];
      rhs = Product[ee[[i]]^x["e"][[i]], {i, 3}] Product[ff[[i]]^x["f"][[i]], {i, 5}] gg[[1]]^x["g"][[1]] w[3]^L[[3]];
      If[! (PowerExpand[Simplify[lhs/rhs]] === Product[Q[k]^Exponent[PowerExpand[Simplify[lhs/rhs]], Q[k]], {k, 8}]), ok = False]], {8}]; ok]];
Module[{okA4 = True, okA3 = True, okA2p1 = True, okA2q = True, okA1 = True},
  Do[Module[{x = xCoef[gm]},
     If[anti[x["f"]] =!= cA4[{pair[gm, 7], pair[gm, 6], pair[gm, 5], pair[gm, 4]}], okA4 = False];
     If[anti[Rest[x["f"]]] =!= cA3[{pair[gm, 6], pair[gm, 5], pair[gm, 4]}], okA3 = False];
     If[anti[x["e"]] =!= cA2[{pair[gm, 1], pair[gm, 2]}], okA2p1 = False];
     If[anti[x["f"][[3 ;; 5]]] =!= cA2[{pair[gm, 5], pair[gm, 4]}], okA2q = False];
     If[{(x["e"][[2]] - x["e"][[3]])/2, (x["f"][[4]] - x["f"][[5]])/2, (x["g"][[1]] - x["g"][[2]])/2} =!= {pair[gm, 2], pair[gm, 4], pair[gm, 8]}/2, okA1 = False]],
   {gm, posRoots}];
  chk["S2b: p7 (A4, (f1,..,f5)): anti-invariant part = sum c_i dlog f_i, c = cA4(<g,a7>,<g,a6>,<g,a5>,<g,a4>) = ((4a+3b+2c+d)/5, (-a+3b+2c+d)/5, (-a-2b+2c+d)/5, (-a-2b-3c+d)/5, -(a+2b+3c+4d)/5), all 120 positive roots", okA4];
  chk["S2c: E6&E7 (A3, (f2,..,f5)): c = cA3(<g,a6>,<g,a5>,<g,a4>) (E7's p6 coefficients), all 120 positive roots", okA3];
  chk["S2d: p1 (A2, (e1,e2,e3)): c = cA2(<g,a1>,<g,a2>); E5&E6 (A2, (f3,f4,f5)): c = cA2(<g,a5>,<g,a4>), all 120 positive roots", okA2p1 && okA2q];
  chk["S2e: E2&E1 (A1, (e2,e3)), E4&E5 (A1, (f4,f5)), p8 (A1, (g1,g2)): coefficient (1/2)<g,beta_p> of dlog(x/y), beta_p = a2, a4, a8 (120 roots)", okA1]];
chk["S2f: node C+-: the s3-anti-invariant part of sum_j L_j log w_j (s3: w3 -> Q3 w2 w4 w8/w3) is (1/2)<g,a3> log(w3^2/(Q3 w2 w4 w8)), all 120 roots",
  AllTrue[posRoots, Function[gm, Module[{L = dyn[gm], f, sf},
     f = Sum[L[[j]] lw[j], {j, 8}]; sf = f /. lw[3] -> lQ3 + lw[2] + lw[4] + lw[8] - lw[3];
     Expand[(f - sf)/2 - (1/2) pair[gm, 3] (2 lw[3] - lQ3 - lw[2] - lw[4] - lw[8])] === 0]]]];
chk["S2g: for gamma = beta_p the A4 one-form is dlog(v1/v2): cA4(<a7,a7>,<a7,a6>,<a7,a5>,<a7,a4>) = (1,-1,0,0,0); c1-c2 = a, .., c4-c5 = d, sum 0 (symbolic)",
  cA4[{2, -1, 0, 0}] == {1, -1, 0, 0, 0} && Simplify[Module[{c = cA4[{aa, bb, cc, dd4}]}, {c[[1]] - c[[2]] - aa, c[[2]] - c[[3]] - bb, c[[3]] - c[[4]] - cc, c[[4]] - c[[5]] - dd4, Total[c]}]] === {0, 0, 0, 0, 0}];
Print["  multiplicities over the 120 positive roots: <g,a7..a4> patterns at p7: ", Length[Union[Table[{pair[gm, 7], pair[gm, 6], pair[gm, 5], pair[gm, 4]}, {gm, posRoots}]]], " distinct (a,b,c,d)"];

section["S3  closed forms: Beta forms = Laurent polynomial x Gamma ratio"];
Module[{ok = True, rnd, ratios},
  Do[Module[{r = FullSimplify[FunctionExpand[cfB[k][hh]/cfL[k][hh]]]}, Print["  ", StringPadRight[k, 7], " Beta form / Laurent form, FullSimplify: ", InputForm[r]];
     If[r =!= 1, ok = False]], {k, Keys[cfL]}];
  Print["  (FullSimplify proves all ", Length[Keys[cfL]], " identities: ", ok, ")"];
  chk["S3a: FullSimplify proves Beta form / Laurent form = 1 for all 22 closed forms (A1, A2 of E6, A3 of E7, A4 new)", ok && Length[Keys[cfL]] == 22];
  SeedRandom[20261015];
  rnd = Table[RandomReal[{-3, 3}, WorkingPrecision -> 60] + I RandomReal[{-2, 2}, WorkingPrecision -> 60], {12}];
  ratios = Flatten[Table[Abs[cfB[k][h0]/cfL[k][h0] - 1], {k, Keys[cfL]}, {h0, rnd}]];
  Print["  max |Beta/Laurent - 1| over 12 random complex h (60 digits): ", sfE[Max[ratios]]];
  chk["S3b: the Beta and Laurent forms agree to 1e-45 at 12 random complex h (all 22)", Max[ratios] < 10^-45]];
Module[{Bt, gen, okn},
  Bt[x_, y_] := Gamma[x] Gamma[y]/Gamma[x + y];
  gen[n_] := Module[{e = Mod[n, 2]}, {qq[hh]^e (qq[hh]^-1 - qq[hh]) Bt[-(n + 1) hh, 1 + hh], qq[hh]^e Bt[n hh, 1 + hh], qq[hh]^(1 - e) Bt[-(n + 1) hh, 1 + hh]}];
  okn = {gen[1][[1]]/cfL["KA1"][hh], gen[1][[2]]/cfL["KA1in"][hh], gen[2][[1]]/cfL["KA2"][hh], gen[2][[2]]/cfL["KA2in"][hh], gen[2][[3]]/cfL["PA2_1"][hh],
     gen[3][[1]]/cfL["KA3"][hh], gen[3][[2]]/cfL["KA3in"][hh], gen[3][[3]]/cfL["PA3_1"][hh], gen[4][[1]]/cfL["KA4"][hh], gen[4][[2]]/cfL["KA4in"][hh], gen[4][[3]]/cfL["PA4_1"][hh]};
  Print["  uniform A_n forms / closed forms (n = 1..4), FullSimplify: ", InputForm[FullSimplify[FunctionExpand[#]] & /@ okn]];
  SeedRandom[15102026];
  Module[{rnd = Table[RandomReal[{-3, 3}, WorkingPrecision -> 60] + I RandomReal[{-2, 2}, WorkingPrecision -> 60], {12}], dev},
   dev = Max[Flatten[Table[Abs[(okn /. hh -> h0) - 1], {h0, rnd}]]];
   Print["  max deviation from 1 over 12 random complex h (60 digits): ", sfE[dev]];
   chk["S3c: the uniform A_n derivation (canonical lift i pi (n mod 2)) reproduces A1, A2 (E6), A3 (E7) and gives the A4 K, K^in, P_0[v1] (12 random h, 1e-45)", dev < 10^-45]]];
laurentZ[p_] := Module[{e = Expand[p q^40]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
lp4 = <|"KA4" -> q^4 - q^-4, "KA4in" -> q^4 + q^2 + 1 + q^-2 + q^-4, "PA4_1" -> -(q^4 + q^2 + 1 + q^-2), "PA4_2" -> q^4, "PA4_3" -> q^2, "PA4_4" -> 1, "PA4_5" -> q^-2|>;
chk["S3d: the seven A4 closed forms are (integer Laurent polynomials in q) x G4, and cfL agrees with these polynomials",
  AllTrue[Values[lp4], laurentZ] && AllTrue[Keys[lp4], Simplify[cfL[#][hh] - (lp4[#] /. q -> qq[hh]) G4[hh]] === 0 &]];
Module[{cf = "AinvClosed" /. k2, LP = "LP" /. k2, wts = "wts" /. k2, pn = "ptNames" /. k2, gm, okc},
  gm = {G1, G2, G1, G2, G3, G4, G1};
  okc = Table[Module[{col = Union[Simplify[(cf[[All, p]]/LP[[p]]) /. zz -> 2/hh]]}, Length[col] == 1 && Simplify[First[col] - gm[[p]][hh]/(2/hh)] === 0 &&
      Simplify[colF[wts[[p]], hh] - gm[[p]][hh] hh/2] === 0], {p, 7}];
  Print["  e8lg-k2.m points ", pn, ", weights ", wts, ":  column / LP = G_m/z ? ", okc];
  chk["S3e: e8lg-k2.m: the column of A^{-1}_pred at each of the seven corners is LP x G_m/z with G_m = G1, G2, G1, G2, G3, G4, G1 (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8); in particular G4/z at p7 and G3/z at E6&E7",
   pn == {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"} && And @@ okc]];

section["S4  A4: relations, gap-n passages, hairpins, passages of a root; A3 (E6&E7) and A1/A2 relations"];
Module[{P0, K = q^4 - q^-4, Kin = q^4 + q^2 + 1 + q^-2 + q^-4, Pn, ok1, ok2, ok3, ok4},
  P0 = {-(q^4 + q^2 + 1 + q^-2), q^4, q^2, 1, q^-2};
  Pn[n_, i_] := q^(2 n) If[i == 1, P0[[1]], P0[[Mod[i - 2 + n, 4] + 2]]];
  chk["S4a: sum_i P0[v_i] = 0;  P0[v1] - P0[v2] = -(K_A4 + K_A4^in) (slide the gap-0 line down to o_0);  P0[v1] - P0[v5] = q^2 (K_A4 - K_A4^in) (slide it up to o_1);  (q^2 - 1) P0[v1] = -q^2 K_A4 (exact in q)",
   Simplify[Total[P0]] === 0 && Simplify[P0[[1]] - P0[[2]] + (K + Kin)] === 0 && Simplify[P0[[1]] - P0[[5]] - q^2 (K - Kin)] === 0 &&
    Simplify[(q^2 - 1) P0[[1]] + q^2 K] === 0];
  ok1 = AllTrue[Flatten[Table[Simplify[((Pn[k, i] - Pn[k - 1, i]) /. q -> Exp[I Pi hh]) - hairpinA4[k, i, hh]/G4[hh]] === 0, {k, -3, 22}, {i, 5}]], TrueQ];
  chk["S4b: hairpins around o_k (k = -3..22): (P_k - P_{k-1})[v1] = -q^{2k} K_A4, (P_k - P_{k-1})[v_{j+2}] = +q^{2k} K_A4 for j = Mod[-k, 4], 0 for the other three small labels", ok1];
  ok2 = AllTrue[Range[0, 19], Function[n, Simplify[(Sum[cA4[{aa, bb, cc, dd4}][[i]] Pn[n, i], {i, 5}] /. q -> Exp[I Pi hh]) - passA4[n, {aa, bb, cc, dd4}, hh]/G4[hh]] === 0]];
  chk["S4c: the passage of a root, n = 0..19: sum_i c_i(gamma) P_n[v_i] = -q^{2n} G4 sum_j m_{j+1} q^{4 - 2 Mod[j+n,4]}, m = (a, a+b, a+b+c, a+b+c+d) (symbolic in a, b, c, d)", ok2];
  ok3 = AllTrue[Range[0, 19], Function[n, Simplify[passA4[n, {2, -1, 0, 0}, hh]/G4[hh] - ((Pn[n, 1] - Pn[n, 2]) /. q -> Exp[I Pi hh])] === 0]];
  chk["S4d: for gamma = alpha_7 = beta_p7 the passage is P_n[v1] - P_n[v2] (n = 0..19)", ok3];
  chk["S4e: P_{n+4}[x] = q^8 P_n[x] for all x and n = 0..15 (the small labels return after four gaps); P_n is not q^{2n} P_0 on the small labels for n = 1, 2, 3",
   AllTrue[Flatten[Table[Simplify[Pn[n + 4, i] - q^8 Pn[n, i]] === 0, {n, 0, 15}, {i, 5}]], TrueQ] &&
    AllTrue[{1, 2, 3}, Function[n, ! AllTrue[Range[2, 5], Simplify[Pn[n, #] - q^(2 n) P0[[#]]] === 0 &]]]];
  Print["  top labels v^(k) reached in the gap n (n = 0..19) by (v1, .., v5): ", Table[topLabelA4[n, i], {n, 0, 19}, {i, 5}]];
  ok4 = AllTrue[Range[0, 19], Sort[Table[topLabelA4[#, i], {i, 5}]] == {0, 1, 2, 3, 4} &] &&
    Table[topLabelA4[n + 20, i], {n, 0, 19}, {i, 5}] == Table[topLabelA4[n, i], {n, 0, 19}, {i, 5}] &&
    AllTrue[{1, 2, 4, 5, 10}, Function[p, Table[topLabelA4[n + p, i], {n, 0, 19}, {i, 5}] =!= Table[topLabelA4[n, i], {n, 0, 19}, {i, 5}]]];
  chk["S4f: the A4 top relabelling is a bijection onto Z/5 in every gap n = 0..19 and has period exactly 20 = lcm(4, 5) in n (no period 1, 2, 4, 5, 10)", ok4];
  chk["S4g: the gap-0 sheet map: the bottom label v_{j+2} of the gap n is the gap-0 sheet v_{Mod[j+n,4]+2} (a bijection of {v2..v5}, period 4 in n)",
   AllTrue[Range[0, 19], Sort[Table[Mod[j + #, 4] + 2, {j, 0, 3}]] == {2, 3, 4, 5} &]]];
(* A3 re-check (E7's lemma, used at E6&E7) and E6's A1/A2 relations *)
Module[{P0 = {-(q^2 + 1 + q^-2), q^2, 1, q^-2}, K = q^4 - q^-2, Kin = q^4 + q^2 + 1 + q^-2, Pn},
  Pn[n_, i_] := q^(2 n) If[i == 1, P0[[1]], P0[[Mod[i - 2 + n, 3] + 2]]];
  chk["S4h: A3 (E6&E7): sum P0 = 0, P0[v1] - P0[v4] = K - Kin, P0[v1] - P0[v2] = -q^-2 (K + Kin), hairpins k = 0..11, passages n = 0..11 (symbolic), relabelling period 12 (E7's Lemma A3.2)",
   Simplify[Total[P0]] === 0 && Simplify[P0[[1]] - P0[[4]] - (K - Kin)] === 0 && Simplify[P0[[1]] - P0[[2]] + q^-2 (K + Kin)] === 0 &&
    AllTrue[Flatten[Table[Simplify[Pn[k + 1, i] - Pn[k, i] - Which[i == 1, -q^(2 k) K, i - 2 == Mod[2 - k, 3], q^(2 k) K, True, 0]] === 0, {k, 0, 11}, {i, 4}]], TrueQ] &&
    AllTrue[Range[0, 11], Function[n, Simplify[(Sum[cA3[{aa, bb, cc}][[i]] Pn[n, i], {i, 4}] /. q -> Exp[I Pi hh]) - passA3[n, {aa, bb, cc}, hh]/G3[hh]] === 0]] &&
    Table[topLabelA3[n + 12, i], {n, 0, 11}, {i, 4}] == Table[topLabelA3[n, i], {n, 0, 11}, {i, 4}]]];
chk["S4i: E6 (d): P0[vL] = K_A1 - K_A1^in, P0[v1] - P0[v2] = -(K_A2 + K_A2^in), sum P0_A2 = 0; E6 (e) passval for A2 from c(gamma) (n even and odd)",
  Simplify[{-2 - ((q^2 - 1) - (q^2 + 1)), -(1 + q^2) - q^2 + ((q^2 - q^-2) + (q^2 + 1 + q^-2)), -(1 + q^2) + q^2 + 1}] === {0, 0, 0} &&
   Simplify[Module[{c = cA2[{aa, bb}]}, {-(1 + q^2) c[[1]] + q^2 c[[2]] + c[[3]] - (-(aa + bb) - aa q^2), -(1 + q^2) c[[1]] + c[[2]] + q^2 c[[3]] - (-aa - (aa + bb) q^2)}]] === {0, 0}];

section["S5  controls"];
Module[{h0 = -3/10 + I/7, per},
  per[f_] := Abs[f[N[h0 + 2, 80]]/f[N[h0, 80]] - 1];
  Print["  |r(h+2)/r(h) - 1| at h = -3/10 + i/7 for r = Beta(K_A4)/G:  G4: ", sfE[per[cfB["KA4"][#]/G4[#] &]], ",  G3: ", sfE[per[cfB["KA4"][#]/G3[#] &]],
   ",  Gamma(4h)Gamma(-5h)/Gamma(-2h): ", sfE[per[cfB["KA4"][#]/(Gamma[4 #] Gamma[-5 #]/Gamma[-2 #]) &]]];
  chk["S5a: Beta(K_A4)/G4, Beta(K_A4^in)/G4 and Beta(P0[v1])/G4 are 2-periodic in h (Laurent in q) to 1e-35",
   per[cfB["KA4"][#]/G4[#] &] < 10^-35 && per[cfB["KA4in"][#]/G4[#] &] < 10^-35 && per[cfB["PA4_1"][#]/G4[#] &] < 10^-35];
  ctrl["wrong Gamma factor: Beta(K_A4)/G3 is not 2-periodic (> 1e-3)", per[cfB["KA4"][#]/G3[#] &] > 10^-3];
  ctrl["wrong Gamma factor: Beta(K_A4)/(Gamma(4h)Gamma(-5h)/Gamma(-2h)) is not 2-periodic (> 1e-3)", per[cfB["KA4"][#]/(Gamma[4 #] Gamma[-5 #]/Gamma[-2 #]) &] > 10^-3];
  ctrl["wrong Gamma factor: Beta(K_A4^in)/(Gamma(3h)Gamma(-5h)/Gamma(-h)) is not 2-periodic (> 1e-3)", per[cfB["KA4in"][#]/(Gamma[3 #] Gamma[-5 #]/Gamma[-#]) &] > 10^-3]];
Module[{P0 = {-(q^4 + q^2 + 1 + q^-2), q^4, q^2, 1, q^-2}, K = q^4 - q^-4, PnWrong, hpOK},
  hpOK[pn_] := AllTrue[Flatten[Table[Simplify[((pn[k, i] - pn[k - 1, i]) /. q -> Exp[I Pi hh]) - hairpinA4[k, i, hh]/G4[hh]] === 0, {k, 1, 4}, {i, 2, 5}]], TrueQ];
  PnWrong[n_, i_] := q^(2 n) P0[[i]];
  ctrl["wrong relabelling (no shift of the small labels): the hairpin relation fails for some k in 1..4", ! hpOK[PnWrong]];
  PnWrong[n_, i_] := q^(2 n) If[i == 1, P0[[1]], P0[[Mod[i - 2 + n, 3] + 2]]];
  ctrl["wrong relabelling (an A3-like period-3 shift of the first three small labels): the hairpin relation fails", ! hpOK[PnWrong]];
  PnWrong[n_, i_] := q^(2 n) If[i == 1, P0[[1]], P0[[Mod[i - 2 - n, 4] + 2]]];
  ctrl["wrong relabelling (the shift in the opposite direction, v_{j+2} -> v_{Mod[j-n,4]+2}): the hairpin relation fails", ! hpOK[PnWrong]];
  ctrl["wrong coefficients (the A3 pattern cA3 on (v1..v4) padded by 0) for gamma = alpha_4, (a,b,c,d) = (0,0,-1,2): sum c_i P0[v_i] differs from the A4 passage of alpha_4 (for gamma = alpha_7 both patterns give dlog(v1/v2): run 1's control was vacuous)",
   Simplify[(Join[cA3[{0, -1, 2}], {0}] . P0 /. q -> Exp[I Pi hh]) - passA4[0, {0, 0, -1, 2}, hh]/G4[hh]] =!= 0 &&
    Simplify[(cA4[{0, 0, -1, 2}] . P0 /. q -> Exp[I Pi hh]) - passA4[0, {0, 0, -1, 2}, hh]/G4[hh]] === 0];
  ctrl["the sign of lambda*: the model v^5 - v^4 - lambda = 0 (lambda = v^4 (v - 1)) has critical value -256/3125, not the derived +256/3125",
   Union[(v^4 (v - 1)) /. Solve[D[v^4 (v - 1), v] == 0, v]] == {-256/3125, 0}];
  ctrl["the leading-order model at p7 with the wrong sign (v^5 - v^4 - m lambda) leaves a degree-0 residual",
   Module[{ah = Expand[Af[b1 vv]/b1^5] /. w[3] -> -(lam/rhoOf[6]) th, diff},
    diff = Expand[(ah - (vv^5 - vv^4 - lam th/b1^5)) /. Q[k_] :> dl^dd[[k]] Q[k]];
    ! FreeQ[Expand[diff /. dl -> 0], lam]]];
  ctrl["the A3 one-form coefficients applied to (f1,..,f4) instead of (f2,..,f5) at E6&E7 fail for some positive root",
   ! AllTrue[posRoots, anti[Most[xCoef[#]["f"]]] === cA3[{pair[#, 6], pair[#, 5], pair[#, 4]}] &]]];
summaryExit[];
