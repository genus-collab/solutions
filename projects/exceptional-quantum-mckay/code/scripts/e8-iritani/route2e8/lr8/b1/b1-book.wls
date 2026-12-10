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
(* b1-book.wls -- agent b1 (E8 large radius, stage B, workflow lr8), 15 Oct 2026.  THE E8 BOOKKEEPING and the GO/NO-GO identity.
   Inputs: data/b1-geom.m (the event skeleton of the nine canonical strings at large t: NUMERICAL input, certified in stage C3);
   b1-lib.wl (the rules, HAND); R(q) = P/work/route2e8/o2/s215/data/e8-s215.m (83a5311a, with the O2 consumer checks of the brief);
   A^{-1}_pred = P/work/eki/data/e8lg-k2.m (75efd75d: LP, LW, LR, AinvClosed, ptNames); a2's e8-corner-integrals.m (50b75013; transcription
   checks of the A3/A4 rules and the c+- by-product); p3's e8-JZ-leading.m (3f1f791a; column order and levels); e8-group-data.m (4a106673).
   S0  input hashes; the O2 consumer checks; shapes of R, LP, LW, LR, A^{-1}_pred; column orders.
   B1  the passage rules: inverses, roots to roots (240 roots, gaps -10..30, seven corners); periods (A4 exactly 20, A3 12, A2 6); gap-0 passages =
       identity on canonical labels; sheet sums 0; transcription of the A3/A4 rules against a2's closed forms (PnExpr, relabelTopExpr, hairpinExpr,
       the passage of a root); the derived canonical charts.
   B2  eps_b from the tail normalisation (positive tail coefficient dim b/30, lem:E8Inorm): the transported final root has alpha_3-coefficient +-dim b.
   B3  the rows (C_{b,p}, c+_b, c-_b, W_b, R_b) and the event lists.
   B4  GO/NO-GO: R(q) M(h) = A^{-1}_pred(h) in all 81 entries: (i) 81 Laurent identities; (ii) 81 meromorphic entries simplified to 0 exactly;
       (iii) numerical evaluation at five complex h (40 digits) as a control of the simplification, with a negative control.
   B5  chart independence (other top-chart conventions, propagated through the identifications, give the same rows).
   B6  controls: each replaces ONE rule by a plausible wrong one and must change the result.
   Writes data/b1-book.m, e8-M.m, data/b1-events.txt, data/b1-skeleton.txt.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
me = (Global`pkgVSP <> "/lr8");
proj = Global`pkgVProj;
Print["b1-book.wls  ", DateString[], "  ", $Version];
Global`pkgGet[me <> "/b1/b1-lib.wl"];

(* ======================================================= S0 ======================================================= *)
section["S0  inputs, the O2 consumer checks, shapes"];
fR = proj <> "/work/route2e8/o2/s215/data/e8-s215.m"; fRscript = proj <> "/work/route2e8/o2/s215/e8-s215.wls";
fK2 = proj <> "/work/eki/data/e8lg-k2.m"; fA2 = me <> "/a2/e8-corner-integrals.m"; fP3 = me <> "/p3/e8-JZ-leading.m";
fGD = proj <> "/scripts/data/e8/e8-group-data.m"; fGeo = me <> "/b1/data/b1-geom.m"; fA1 = me <> "/a1/e8-corners.m";
hashes = <|"e8-s215.m" -> sha[fR], "e8-s215.wls" -> sha[fRscript], "e8lg-k2.m" -> sha[fK2], "e8-corner-integrals.m" -> sha[fA2],
   "e8-JZ-leading.m" -> sha[fP3], "e8-group-data.m" -> sha[fGD], "b1-geom.m" -> sha[fGeo], "e8-corners.m" -> sha[fA1], "b1-lib.wl" -> sha[me <> "/b1/b1-lib.wl"]|>;
Print["  sha256: ", hashes];
chk["input hashes: e8-s215.m 83a5311a, e8lg-k2.m 75efd75d, e8-corner-integrals.m 50b75013, e8-JZ-leading.m 3f1f791a, e8-group-data.m 4a106673, e8-corners.m 05571af1",
  hashes["e8-s215.m"] === "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a" &&
   hashes["e8lg-k2.m"] === "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f" &&
   hashes["e8-corner-integrals.m"] === "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2" &&
   hashes["e8-JZ-leading.m"] === "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a" &&
   hashes["e8-group-data.m"] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550" &&
   hashes["e8-corners.m"] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
Rdat = Global`pkgGet[fR];
chk["O2 consumer check: e8-s215.m has verdict ALL CHECKS PASSED (47 checks, 0 failed; 77/77 controls; mode full; 0 kernel messages)",
  Rdat["verdict"]["result"] === "ALL CHECKS PASSED" && Rdat["verdict"]["checks"] === {47, 0} && Rdat["verdict"]["controls"] === {77, 77} &&
   Rdat["verdict"]["mode"] === "full" && Rdat["verdict"]["kernelMessages"] === 0];
chk["O2 consumer check: the script e8-s215.wls has sha256 999da24d... and the file records that hash",
  hashes["e8-s215.wls"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034" && Rdat["script"]["sha256"] === hashes["e8-s215.wls"]];
chk["O2 consumer check: the file records orb's sha256 b76d0fc5... (input list and the orb comparison line)",
  MemberQ[Rdat["inputs"], x_ /; AssociationQ[x] && x["sha256"] === "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"] &&
   StringContainsQ[Rdat["orb"], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"]];
chk["O2 consumer check: no e8-s215.FAILED.m beside e8-s215.m", ! Global`pkgFileExistsQ[proj <> "/work/route2e8/o2/s215/data/e8-s215.FAILED.m"]];
Rq = Rdat["R"] /. Global`qQ -> q;
labels = Rdat["columns"];
k2 = Association[Global`pkgGet[fK2]];
LP = k2["LP"]; LW = k2["LW"]; LR = k2["LR"]; Ainv = k2["AinvClosed"];
a2 = Global`pkgGet[fA2]; p3 = Global`pkgGet[fP3]; a1 = Global`pkgGet[fA1];
chk["shapes: R is 9 x 9 with det R = -4 q^210 (and the file's detR); columns = labels {1, 2, 2', 3, 3', 4, 4', 5, 6} = the defdata's labels; LP is 7 x 9, LW and LR have 9 entries, A^{-1}_pred is 9 x 9",
  Dimensions[Rq] == {9, 9} && Expand[Det[Rq] + 4 q^210] === 0 && Expand[(Rdat["detR"] /. Global`qQ -> q) + 4 q^210] === 0 &&
   labels === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Dimensions[LP] == {7, 9} && Length[LW] == 9 && Length[LR] == 9 && Dimensions[Ainv] == {9, 9}];
chk["row orders: O2's rays m = {0, 8, 10, 17, 18, 26, 35, 49, 51} are the rays {30, m} of e8lg-k2.m in the same order",
  Rdat["rows"] === {0, 8, 10, 17, 18, 26, 35, 49, 51} && k2["rays"] === ({30, #} & /@ Rdat["rows"])];
chk["column orders: ptNames of e8lg-k2.m = the point columns of the engine = p3's columnOrder without (1_C, omega_C); p3's levels = a1's levels",
  k2["ptNames"] === bkPointCols && p3["columnOrder"] === Join[bkPointCols, {"1_C", "omega_C"}] &&
   p3["levels"] === Join[a1["corners"][#]["level"] & /@ bkPointCols, {199, 199}]];
geo = Global`pkgGet[fGeo]; sk = geo["skeleton"];
chk["the skeleton file b1-geom.m covers the nine labels (in R's column order) and was made from the pinned defdata (cf25a987) and a1's table",
  Sort[Keys[sk]] === Sort[labels] && geo["inputs"]["defdata"] === "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0" &&
   geo["inputs"]["a1corners"] === hashes["e8-corners.m"]];
cornerOfLabel = a1["cornerOfLabel"];
Print["  corner of each label (a1, NUM): ", cornerOfLabel];
chk["the start corner of every string (skeleton) is a1's corner of its label", AllTrue[labels, sk[#]["start"]["corner"] === cornerOfLabel[#] &]];

(* ======================================================= B1 ======================================================= *)
section["B1  the rules: charts, inverses, roots to roots, periods, transcription"];
Print["  canonical charts (B = bottom labels, T = top labels, in slot order of the corner):"];
Do[Print["    ", StringPadRight[p, 6], " ", bkCornerBase[p]["model"], " arm ", bkCornerBase[p]["arm"], " slots ", bkCornerBase[p]["idx"], ": B = ", bkChart[p][[1]], ", T = ", bkChart[p][[2]]], {p, bkPointCols}];
chk["the derived canonical chart: E2&E1, E4&E5, p8 (vL, vs)/(+, -); p1, E5&E6 (v1, v2, v3)/(t2, t0, t1); E6&E7 (v1, v4, v2, v3)/(t0, t3, t1, t2); p7 (v1, v2, v5, v3, v4)/(t4, t0, t3, t1, t2)",
  bkChart["E2&E1"] === {{"L", "s"}, {"+", "-"}} && bkChart["E4&E5"] === {{"L", "s"}, {"+", "-"}} && bkChart["p8"] === {{"L", "s"}, {"+", "-"}} &&
   bkChart["p1"] === {{1, 2, 3}, {2, 0, 1}} && bkChart["E5&E6"] === {{1, 2, 3}, {2, 0, 1}} && bkChart["E6&E7"] === {{1, 4, 2, 3}, {0, 3, 1, 2}} &&
   bkChart["p7"] === {{1, 2, 5, 3, 4}, {4, 0, 3, 1, 2}}];
Module[{ok = True, bad = {}},
  Do[Do[Do[Module[{up = bkUp[p, n, g], dn},
       dn = Catch[bkDown[p, n, up[[2]]]];
       If[! ListQ[dn] || dn[[2]] =!= g || Expand[dn[[1]] + up[[1]]] =!= 0 || ! MemberQ[bkAll, up[[2]]], ok = False; AppendTo[bad, {p, n, g}]]],
      {g, bkAll}], {n, -10, 30}], {p, bkPointCols}];
  chk["bkDown inverts bkUp (root and value) and bkUp maps roots to roots: all 240 roots, gaps -10..30, the seven arm corners", ok];
  If[! ok, Print["  first failures: ", Take[bad, UpTo[5]]]]];
permPeriodQ[p_, per_] := AllTrue[Range[-25, 25], bkPerm[p, # + per] === bkPerm[p, #] &];
sheetPeriodQ[m_, per_] := AllTrue[Range[-25, 25], Function[n0, AllTrue[Keys[bkP0[m]], bkSheet[m, n0 + per, #] === bkSheet[m, n0, #] &]]];
chk["periods in n: the A4 relabelling (slot map) at p7 has period 20 and not 10 or 4; its sheet map has period 4; A3 (E6&E7) slot map 12, not 6 or 4; A2 slot maps (p1, E5&E6) 6; A1 2",
  permPeriodQ["p7", 20] && ! permPeriodQ["p7", 10] && ! permPeriodQ["p7", 4] && ! permPeriodQ["p7", 5] && sheetPeriodQ["A4", 4] && ! sheetPeriodQ["A4", 2] &&
   permPeriodQ["E6&E7", 12] && ! permPeriodQ["E6&E7", 6] && ! permPeriodQ["E6&E7", 4] && permPeriodQ["p1", 6] && permPeriodQ["E5&E6", 6] &&
   permPeriodQ["E2&E1", 2] && permPeriodQ["E4&E5", 2] && permPeriodQ["p8", 2]];
chk["gap-0 passages are the identity on the canonical labels at every corner (the convention T = rho_0(B))", AllTrue[bkPointCols, bkPerm[#, 0] === Range[Length[bkChart[#][[1]]]] &]];
chk["the passage values sum to 0 over the sheets of each model in every gap -10..30 (sum of the five / four / three / two forms = d ell)",
  AllTrue[Flatten[Table[{m, n}, {m, {"A1", "A2", "A3", "A4"}}, {n, -10, 30}], 1], Function[mn, Expand[Total[Function[x, bkPn[mn[[1]], mn[[2]], x]] /@ Keys[bkP0[mn[[1]]]]]] === 0]]];
(* run 1 had nested pure functions here (#[[1]] inside an inner #-function referred to the inner argument): a bug of the check, fixed *)
(* transcription checks against a2's file (symbols of a2: Global`hh, q, n, i, k, g4) *)
G4 = a2["Gamma"]["G4"]; G3 = a2["Gamma"]["G3"];
Module[{ok4 = True, okR4 = True, ok3 = True, okR3 = True, okH = True},
  Do[Module[{ref = Simplify[(a2["A4"]["PnExpr"] /. {Global`n -> nv, Global`i -> iv})/G4]},
     If[Expand[ref - bkPn["A4", nv, iv]] =!= 0, ok4 = False];
     If[(a2["A4"]["relabelTopExpr"] /. {Global`n -> nv, Global`i -> iv}) =!= bkRho["A4", nv, iv], okR4 = False]], {nv, -25, 45}, {iv, 1, 5}];
  Do[Module[{ref = Simplify[(a2["A3"]["PnExpr"] /. {Global`n -> nv, Global`i -> iv})/G3]},
     If[Expand[ref - bkPn["A3", nv, iv]] =!= 0, ok3 = False];
     If[(a2["A3"]["relabelTopExpr"] /. {Global`n -> nv, Global`i -> iv}) =!= bkRho["A3", nv, iv], okR3 = False]], {nv, -25, 45}, {iv, 1, 4}];
  (* a2's hairpin around o_k (between the gaps k-1 and k): (P_k - P_{k-1})[v_i] *)
  Do[Module[{ref = Expand[a2["A4"]["hairpinExpr"] /. {Global`k -> kv, Global`i -> iv, Global`g4 -> 1}]},
     If[Expand[ref - (bkPn["A4", kv, iv] - bkPn["A4", kv - 1, iv])] =!= 0, okH = False]], {kv, -10, 30}, {iv, 1, 5}];
  chk["transcription: the engine's A4 values P_n[v_i] equal a2's PnExpr/G4 (i = 1..5, n = -25..45)", ok4];
  chk["transcription: the engine's A4 relabelling rho_n(v_i) equals a2's relabelTopExpr (i = 1..5, n = -25..45)", okR4];
  chk["transcription: the engine's A4 hairpins P_k - P_{k-1} equal a2's hairpinExpr (k = -10..30)", okH];
  chk["transcription: the engine's A3 values and relabelling equal a2's A3 PnExpr/G3 and relabelTopExpr (i = 1..4, n = -25..45)", ok3 && okR3]];
(* the passage of a root at p7 in a2's labelling v_i <-> f_i reproduces a2's closed form -q^{2n} sum_j m_{j+1} q^{4 - 2 Mod[j+n,4]} *)
Module[{ok = True},
  Do[Module[{c = bkCoef["p7", g], val, a, b, cc, d, mm, ref},
     val = Sum[c[[s]] bkPn["A4", n, s], {s, 5}];
     {a, b, cc, d} = bkPr[g, bkAl[#]] & /@ {7, 6, 5, 4}; mm = {a, a + b, a + b + cc, a + b + cc + d};
     ref = -q^(2 n) Sum[mm[[j + 1]] q^(4 - 2 Mod[j + n, 4]), {j, 0, 3}];
     If[Expand[val - ref] =!= 0, ok = False]], {g, bkPos}, {n, -5, 24}];
  chk["with a2's labelling v_i <-> f_i the A4 passage values of all 120 positive roots in the gaps -5..24 equal a2's closed form (Lemma A4 (e))", ok]];
(* the A1 and A2 tables against a2's passRoot closed forms *)
Module[{ok = True},
  Do[Module[{c = bkCoef["E4&E5", g], val, ref},
     val = c[[1]] bkPn["A1", n, "L"] + c[[2]] bkPn["A1", n, "s"]; ref = -bkPr[g, bkAl[4]] q^(2 n);
     If[Expand[val - ref] =!= 0, ok = False]], {g, bkPos}, {n, -4, 9}];
  Do[Module[{c = bkCoef["E5&E6", g], val, a, b, ref},
     val = Sum[c[[s]] bkPn["A2", n, s], {s, 3}]; {a, b} = {bkPr[g, bkAl[5]], bkPr[g, bkAl[4]]};
     ref = If[EvenQ[n], q^(2 n) (-a - b - a q^2), q^(2 n) (-a - (a + b) q^2)];
     If[Expand[val - ref] =!= 0, ok = False]], {g, bkPos}, {n, -4, 9}];
  chk["the A1 (E4&E5) and A2 (E5&E6, labelling v_i <-> slot i) passage values of all 120 positive roots equal a2's passRoot, passRootEven, passRootOdd", ok]];

(* ======================================================= B2 ======================================================= *)
section["B2  the sign eps_b from the tail normalisation (positive tail coefficient dim b/30)"];
one = Association[Table[l -> bkRun[sk[l], 1], {l, labels}]];
chk["every string was processed (no 'not a root', no failed inverse)", AllTrue[labels, AssociationQ[one[#]] &]];
If[! AllTrue[labels, AssociationQ[one[#]] &], Print["  failures: ", Select[one, ! AssociationQ[#] &]]];
c3 = Association[Table[l -> one[l]["gEnd"][[3]], {l, labels}]];
epsB = Association[Table[l -> Sign[c3[l]], {l, labels}]];
Do[Print["  T[", l, "]: final root (eps = +1) ", one[l]["gEnd"], ", alpha_3-coefficient ", c3[l], ", dim(b) = ", bkDim[l], "  ->  eps_b = ", epsB[l]], {l, labels}];
chk["|alpha_3-coefficient| of the transported final root = dim(b) for all nine labels (a check of the transport: dim(b) is not an input of the rules)",
  AllTrue[labels, Abs[c3[#]] == bkDim[#] &]];
Print["  eps_b: ", epsB];

(* ======================================================= B3 ======================================================= *)
section["B3  the rows and the event lists (eps derived)"];
der = Association[Table[l -> bkRun[sk[l], epsB[l]], {l, labels}]];
rows = Table[bkRow[der[l]], {l, labels}];
colNames = Join[bkPointCols, {"c+", "c-", "W", "R"}];
Do[Print["  T[", labels[[b]], "]: ", StringRiffle[Table[colNames[[c]] <> " " <> ts[rows[[b, c]]], {c, 11}], " | "]], {b, 9}];
nEv = Total[Length[der[#]["events"]] & /@ labels];
Print["  total events: ", nEv, " (per label ", Length[der[#]["events"]] & /@ labels, ")"];
finalRoots = Association[Table[l -> der[l]["gEnd"], {l, labels}]];
chk["with eps_b the final roots have alpha_3-coefficient +dim(b) (tail coefficient +dim b/30)", AllTrue[labels, finalRoots[#][[3]] == bkDim[#] &]];

(* ======================================================= B4 ======================================================= *)
section["B4  GO/NO-GO: R(q) M(h) = A^{-1}_pred(h)"];
tgtCols = Table[Join[Table[LP[[p, k]], {p, 7}], {LW[[k]], LR[[k]]}], {k, 9}];
target = Map[Factor[Together[#]] &, Inverse[Rq] . tgtCols, {2}];
derived = rows[[All, {1, 2, 3, 4, 5, 6, 7, 10, 11}]];
colNames9 = Join[bkPointCols, {"W", "R"}];
Print["  target rows R(q)^{-1} A^{-1}_pred (columns ", colNames9, "):"];
Do[Print["    ", StringPadRight[labels[[b]], 3], ": ", StringRiffle[ts /@ (Expand /@ target[[b]]), " | "]], {b, 9}];
cmpTab = Table[Simplify[derived[[b, c]] - target[[b, c]]] === 0, {b, 9}, {c, 9}];
Do[Print["  T[", labels[[b]], "]: ", StringRiffle[Table[colNames9[[c]] <> If[cmpTab[[b, c]], " ok", " MISMATCH (" <> ts[derived[[b, c]]] <> " vs " <> ts[Expand[target[[b, c]]]] <> ")"], {c, 9}], "; "]], {b, 9}];
nRowEq = Count[Flatten[cmpTab], True];
chk["the derived rows equal R(q)^{-1} A^{-1}_pred in all 81 entries (the bookkeeping reproduces the prediction label by label)", nRowEq == 81];
lhs = Rq . derived;
lauOK = Table[Expand[lhs[[k, c]] - tgtCols[[k, c]]] === 0, {k, 9}, {c, 9}];
nLau = Count[Flatten[lauOK], True];
Print["  Laurent identities sum_b R_kb (C, W, R)_b = (LP, LW, LR)_k that hold: ", nLau, " of 81"];
chk["(i) the 81 Laurent identities in Z[i][q^+-1] hold", nLau == 81];
Clear[hh, zz];
Gp = {Gamma[hh] Gamma[-2 hh]/Gamma[-hh], Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh], Gamma[hh] Gamma[-2 hh]/Gamma[-hh], Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh],
   Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh], Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh], Gamma[hh] Gamma[-2 hh]/Gamma[-hh]};
chk["the column factors G_p match the tangent weights of e8lg-k2.m (wts: Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h))",
  And @@ Table[Simplify[Gp[[p]] - Gamma[-k2["wts"][[p, 1]] hh/2] Gamma[-k2["wts"][[p, 2]] hh/2]/Gamma[-hh]] === 0, {p, 7}]];
Mfull[rw_] := Table[Join[Table[rw[[b, p]] Gp[[p]]/zz, {p, 7}], {(2 rw[[b, 10]] HarmonicNumber[-1 - hh] + Pi rw[[b, 11]])/zz, rw[[b, 10]]}], {b, 9}];
subsH = {q -> Exp[I Pi hh], zz -> 2/hh};
AinvH = Ainv /. {Global`q -> q, Global`zz -> zz, Global`hh -> hh} /. subsH;
chk["A^{-1}_pred (AinvClosed) has the column structure LP_pk G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k (re-read from its closed form)",
  And @@ Flatten[Table[Simplify[(AinvH[[k, c]] - Join[Table[LP[[p, k]] Gp[[p]]/zz, {p, 7}], {(2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz, LW[[k]]}][[c]]) /. subsH] === 0, {k, 9}, {c, 9}]]];
difH = (Rq /. subsH) . (Mfull[rows] /. subsH) - AinvH;
merOK = Table[Simplify[Expand[difH[[k, c]]]] === 0, {k, 9}, {c, 9}];
nMer = Count[Flatten[merOK], True];
Print["  meromorphic entries of R(q) M(h) - A^{-1}_pred(h) simplified to 0: ", nMer, " of 81"];
chk["(ii) R(q) M(h) = A^{-1}_pred(h) as meromorphic functions of h in all 81 entries (exact simplification)", nMer == 81];
hList = {-1/50 - I, -3/10 + I/5, -37/100 + 81 I/100, -123/100 - 2 I/5, -271/100 + 13 I/10};
relDev[a_, b_] := If[a == 0 && b == 0, 0, Abs[a - b]/(Abs[a] + Abs[b])];
numDev[rw_] := Table[Module[{lhsN, rhsN}, lhsN = N[((Rq /. subsH) . (Mfull[rw] /. subsH)) /. hh -> h0, 40]; rhsN = N[AinvH /. hh -> h0, 40];
     Max[MapThread[relDev, {Flatten[lhsN], Flatten[rhsN]}]]], {h0, hList}];
devGood = numDev[rows];
Print["  max over the 81 entries of |a - b|/(|a| + |b|), a = (R M)_kc, b = (A^{-1}_pred)_kc, at h = ", hList, ": ", e2 /@ devGood];
chk["(iii) numerically, at five complex h with Re h < 0 (40 digits): R(q) M(h) = A^{-1}_pred(h) to relative 1e-30 in every entry", Max[devGood] < 10^-30];
rowsBad = rows; rowsBad[[2]] = rows[[3]]; rowsBad[[3]] = rows[[2]];
ctrl["(iii) the numerical test is not vacuous: with the rows of T_2 and T_2' exchanged the deviation exceeds 1e-3 at every h", Min[numDev[rowsBad]] > 10^-3];
(* consistency with a2's by-product (computed there from the same R and A^{-1}_pred: NOT an independent check of the identity) *)
chk["consistency: the derived c+_b, c-_b equal a2's closedFormPerLabel (c- = q^16 for b = 6 only; c+ = 1, q^2 + q^12, ..)",
  Expand[rows[[All, 8]] - (a2["C"]["closedFormPerLabel"]["cPlus"] /. Global`q -> q)] === ConstantArray[0, 9] &&
   Expand[rows[[All, 9]] - (a2["C"]["closedFormPerLabel"]["cMinus"] /. Global`q -> q)] === ConstantArray[0, 9] &&
   a2["C"]["closedFormPerLabel"]["labels"] === labels];

(* ======================================================= B5 ======================================================= *)
section["B5  chart independence (the canonical labels above a corner are a convention)"];
runWith[o_Association] := Module[{save = bkOpt, r}, bkOpt = Join[bkOpt0, o]; bkRefresh[];
   r = Table[Module[{d = bkRun[sk[l], epsB[l]]}, If[AssociationQ[d], bkRow[d], Table[Indeterminate, 11]]], {l, labels}];
   bkOpt = save; bkRefresh[]; r];
Do[chk["the top chart of " <> p <> " taken as rho_1(B) instead of rho_0(B), with the induced bottom chart of the next corner of its arm, gives the same rows",
   runWith[<|"topAlt" -> {p}|>] === rows], {p, bkPointCols}];
chk["all top charts changed at once (rho_1 conventions on all seven corners) gives the same rows", runWith[<|"topAlt" -> bkPointCols|>] === rows];
(* run 1 used the uniform shift of p7's top labels (v^(k) -> v^(k+1)) as a NEGATIVE control; it was not detected, and cannot be: the canonical top chart
   T = rho_0(B) is built with the same rule, so the slot maps pi_n = T^{-1} rho_n B are unchanged, and no string starts outward at p7.  It is a convention,
   and is now checked as such (positive), together with the fact that made run 1's other vacuous control vacuous: *)
chk["a uniform cyclic renaming of p7's top labels (v^(k) -> v^(k+1), propagated to the top chart) leaves every slot map and every row unchanged (a convention)",
  runWith[<|"A4relabelShift" -> 1|>] === rows];
a4in = Select[Table[{l, sk[l]["start"]}, {l, labels}], #[[2]]["corner"] === "p7" &];
Print["  starts at p7: ", a4in];
chk["the only start at p7 is the INWARD start of T_2 at the lift k = 8 (k = 0 mod 4: its small label is v2, as at the lift 0)",
  Length[a4in] == 1 && a4in[[1, 1]] === "2" && a4in[[1, 2]]["dir"] === "in" && a4in[[1, 2]]["k"] == 8];

(* ======================================================= B6 ======================================================= *)
section["B6  controls (each changes ONE rule; eps as derived)"];
nMis[rw_] := If[! FreeQ[rw, Indeterminate], 81, Count[Flatten[Table[Simplify[rw[[b, {1, 2, 3, 4, 5, 6, 7, 10, 11}]][[c]] - target[[b, c]]] === 0, {b, 9}, {c, 9}]], False]];
ctrlList = {
   {"A1 passages without the (-1)^n relabelling", <|"A1relabel" -> False|>},
   {"A2 passages with the gap-0 relabelling and sheets in every gap", <|"A2mode" -> "gap0"|>},
   {"A3 passages with the gap-0 relabelling and sheets in every gap", <|"A3mode" -> "gap0"|>},
   {"A4 relabelling of the gap 0 in every gap (sheets kept)", <|"A4mode" -> "gap0"|>},
   {"A4 values on the gap-0 sheets in every gap (relabelling kept)", <|"A4sheets" -> "gap0"|>},
   {"A4 relabelling with the shift in n of the wrong sign (v1 -> v^(n-1), v_{j+2} -> v^(Mod[j+n,4] + n))", <|"A4relabelSign" -> True|>},
   {"p7 bottom chart identified naively (v_i <-> f_i), denying the identification (I4) of E6&E7's top labels", <|"naive" -> {"p7"}|>},
   {"E6&E7 bottom chart identified naively (v_i <-> f_{i+1}), denying (I3)", <|"naive" -> {"E6&E7"}|>},
   {"every passage one lift higher (q^{2n} -> q^{2n+2})", <|"liftShift" -> 1|>},
   {"C-turns one lift higher", <|"cturnShift" -> 1|>},
   {"arm U-turns and passes with the two gaps exchanged", <|"uturnSwap" -> True|>},
   {"no frame transport (root frozen at its start value)", <|"transport" -> False|>},
   {"start frames without the lift relabelling", <|"startRelabel" -> False|>},
   {"the A4 inward start with the small label of the next lift (v_{Mod[-k-1,4]+2} instead of v_{Mod[-k,4]+2})", <|"A4inShift" -> True|>}};
ctrlRes = {};
Do[Module[{rw = runWith[c[[2]]], nm}, nm = nMis[rw]; AppendTo[ctrlRes, {c[[1]], nm}];
   Print["  ", c[[1]], ": ", nm, " of 81 entries differ from the target"];
   ctrl[c[[1]] <> " produces mismatches", nm > 0]], {c, ctrlList}];
Module[{rw = rows}, rw[[2]] = -rows[[2]];
  ctrl["the sign eps_2 = -1 (T_2 with tail coefficient -2/30) produces mismatches", nMis[rw] > 0]];

(* ======================================================= output ======================================================= *)
section["output"];
evFmt[e_] := StringRiffle[ToString[#, InputForm] & /@ e, "  "];
Module[{str = Global`pkgOpenWrite[me <> "/b1/data/b1-events.txt"]},
  WriteString[str, "E8 EVENT TABLE (agent b1, b1-book.wls; from data/b1-geom.m and b1-lib.wl).  Per label: events in order {tag, corner, gap n or lift k, direction or unit, root BEFORE (eps included), value, root AFTER}; roots in root coordinates (c1..c8) = sum c_k alpha_k; values are Laurent polynomials in q in units of G_p kappa_p^h (corners) or kappa_C^h K_C+- (KCp, KCm).  Gap conventions: A1/A3 gap n between the lifts n-1 and n, A2/A4 gap n between n and n+1.\n"];
  Do[WriteString[str, "\nlabel ", l, "  (eps = ", epsB[l], ", ", Length[der[l]["events"]], " events; final root ", ts[der[l]["gEnd"]], ", tail coefficient ", ts[der[l]["gEnd"][[3]]/30], " = dim/30)\n"];
   Do[WriteString[str, "  ", i, "  ", evFmt[der[l]["events"][[i]]], "\n"], {i, Length[der[l]["events"]]}], {l, labels}];
  Close[str]];
Module[{str = Global`pkgOpenWrite[me <> "/b1/data/b1-skeleton.txt"]},
  WriteString[str, "E8 STRING SKELETON (agent b1, b1-geom.wls at t = 20, identical at t = 10, 15, 20 and at all 281 samples in [6, 20]; NUMERICAL, certified in C3).  Per string: start (label j, n) corner, local lift k, direction; then per edge: up/dn [corner:gap of each crossing, in order]; per vertex: (j, n) side, corner, local lift k, type.  Tracker index j = 1..9 for labels 1, 2, 2', 3, 3', 4, 4', 5, 6 (corners C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-).  Gaps: A1/A3 gap n between the lifts n-1 and n; A2/A4 gap n between n and n+1.\n\n"];
  Do[Module[{s = sk[l], parts = {}},
     AppendTo[parts, "start " <> ts[s["start"]["id"]] <> " " <> s["start"]["corner"] <> " k=" <> ToString[s["start"]["k"]] <> " " <> s["start"]["dir"]];
     Do[AppendTo[parts, If[s["edges"][[i, 1]] > 0, "up", "dn"] <> " [" <> StringRiffle[(#[[2]] <> ":" <> ToString[#[[3]]]) & /@ s["edges"][[i, 2]], " "] <> "]"];
      If[i <= Length[s["verts"]], With[{v = s["verts"][[i]]},
        AppendTo[parts, ts[v["id"]] <> If[v["side"] > 0, "+", "-"] <> " " <> v["corner"] <> " k=" <> ToString[v["k"]] <> " " <> v["type"] <> If[TrueQ[v["hairpin"]], "(hairpin)", ""]]]],
      {i, Length[s["edges"]]}];
     AppendTo[parts, "far"];
     WriteString[str, l, ": ", StringRiffle[parts, " | "], "\n"]], {l, labels}];
  Close[str]];
Mrows = Mfull[rows];
Global`pkgPut[<|"note" -> "agent b1 (lr8, E8 large radius stage B), b1-book.wls: the matrix M(h) of the bookkeeping along the nine canonical strings, rows = labels in R(q)'s column order {1, 2, 2', 3, 3', 4, 4', 5, 6}, columns (P_1..P_7 = E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) = the columns of A^{-1}_pred (e8lg-k2.m) and of p3's J^Z. M_{b,p} = C_{b,p}(q) G_p(hh)/zz, M_{b,1C} = (2 W_b H_{-1-hh} + Pi R_b)/zz, M_{b,omega} = W_b, with q = e^{i pi hh}, zz = 2/hh, G_p = Gamma(m hh) Gamma(-(m+1) hh)/Gamma(-hh) (m = 1, 2, 1, 2, 3, 4, 1); C, cPlus, cMinus = integer Laurent polynomials in q (units G_p kappa_p^h, kappa_C^h K_C+-), W = -(c+ + c-), R = 2 i c-. STATUS: the rules HAND; the sum and the identity EXACT; the ONLY non-exact input is the large-t combinatorial type of the strings (b1-geom.m, NUMERICAL on [6, 20] + the exact t -> infinity limit; certified in C3); labels and N_b of a1 (NUM, certified in C2); R(q) = op's R (EXACT), R as the ray matrix CONDITIONAL on lem:E8Inorm and PL(b).",
   "labels" -> labels, "columns" -> Join[bkPointCols, {"1_C", "omega_C"}], "C" -> rows[[All, 1 ;; 7]], "cPlus" -> rows[[All, 8]], "cMinus" -> rows[[All, 9]],
   "W" -> rows[[All, 10]], "R" -> rows[[All, 11]], "M" -> Mrows, "symbols" -> "q (= e^{i pi hh} in M), hh, zz = 2/hh",
   "eps" -> epsB, "finalRoots" -> finalRoots, "charts" -> Association[Table[p -> bkChart[p], {p, bkPointCols}]],
   "identityEntriesEqual" -> nMer, "identityTotal" -> 81, "laurentEqual" -> nLau, "rowsEqualTarget" -> nRowEq,
   "inputs" -> hashes|>, me <> "/b1/e8-M.m"];
Global`pkgPut[<|"note" -> "agent b1, b1-book.wls (data): rows, eps, final roots, event lists, target rows R^{-1} A^{-1}_pred, identity flags, controls.",
   "labels" -> labels, "columns" -> colNames, "rows" -> rows, "eps" -> epsB, "finalRoots" -> finalRoots,
   "events" -> Association[Table[l -> der[l]["events"], {l, labels}]], "target" -> target, "laurentOK" -> lauOK, "meromorphicOK" -> merOK,
   "numDev" -> devGood, "controls" -> ctrlRes, "identityEntriesEqual" -> nMer, "identityTotal" -> 81, "nEvents" -> nEv, "inputs" -> hashes|>, me <> "/b1/data/b1-book.m"];
Print["  wrote e8-M.m, data/b1-book.m, data/b1-events.txt, data/b1-skeleton.txt"];
section["SUMMARY"];
Print["  identity entries equal: ", nMer, " of 81 (meromorphic), ", nLau, " of 81 (Laurent), rows = target in ", nRowEq, " of 81"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
