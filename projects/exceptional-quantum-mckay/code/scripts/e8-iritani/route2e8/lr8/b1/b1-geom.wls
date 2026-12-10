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
(* b1-geom.wls -- agent b1 (E8 large radius, stage B, workflow lr8), 15 Oct 2026.  Port of E7's lr7/b/b-geom.wls to E8.
   The LARGE-t GEOMETRY of the nine canonical strings of E8 (independent of h), as numerical INPUT for the bookkeeping (to be certified in stage C3).
   Inputs (read only): the certified run's definitions data F/work/route2e8/cert8/tracker/data/e8-defdata.m (cf25a987; labels in tracker order,
   canonical bend lists, start lifts nStart, far-end heights k0, and "ref" = the stage-1 track's continued logs ell_b(t) at 1049 samples, t in [1e-4, 20]);
   a1's corner table LR8/a1/e8-corners.m (05571af1; corner of each label, levels, phases, canonical log lambda*, lift offsets N_b).
   Obstacle j:n = ell_j + 2 pi i n (j = tracker index 1..9 = labels 1, 2, 2', 3, 3', 4, 4', 5, 6).  Far end F = log 50 + max_j Re ell_j + i pi k0.
   G0  corner data; the lift offsets N_j re-derived from the ref table at t = 10, 15, 20 (integers).
   G1  at every ref sample with 6 <= t <= 20: every canonical bend list is TAUT (turn x side > 0, a hairpin counted as pi); the far-end label is
       unique (p7); no obstacle crosses an edge between consecutive samples; the combinatorial fingerprint is the same at all samples.
   G2  the event skeleton at t = 10, 15, 20: start (corner, local lift k = nStart + N, outward/inward, rotation sense), crossings (corner, gap,
       direction) with margins, vertices (C-turn / U-turn / pass, local lift, side); the plateau partners at the C-turns and starts.
   G3  the limit t -> infinity from the asymptotic positions ell_j ~ L_j t + log|lambda*_j| + i (pi phase_j + Im log lambda*_j + 2 pi N_j).
   Gap conventions (a2): A1 and A3 (canonical log lambda* with i pi): gap n between the lifts n-1 and n; A2 and A4 (canonical log real): gap n
   between the lifts n and n+1.
   Writes data/b1-geom.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
f4[x_] := ToString[NumberForm[N[x], {8, 4}]];
ts[x_] := ToString[x, InputForm];
proj = Global`pkgVProj;
me = (Global`pkgVSP <> "/lr8");
Print["b1-geom.wls  ", DateString[], "  ", $Version];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
fDef = proj <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
fA1 = me <> "/a1/e8-corners.m";
chk["input hashes: e8-defdata.m = cf25a987..., a1's e8-corners.m = 05571af1...",
  sha[fDef] === "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0" && sha[fA1] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
dd = Global`pkgGet[fDef];
labs = dd["labels"]; ref = dd["ref"]; strs = dd["strings"];
a1 = Global`pkgGet[fA1];
nJ = 9;
chk["tracker order of the certificate data = a1's tracker order {1, 2, 2', 3, 3', 4, 4', 5, 6}; nine strings, string b starts at obstacle jo = b",
  labs === a1["conventions"]["trackerOrder"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Length[strs] == 9 &&
   AllTrue[Range[9], strs[[#]]["label"] === labs[[#]] && strs[[#]]["jo"] == # &]];
cname = Table[a1["cornerOfLabel"][labs[[j]]], {j, nJ}];
crec = Table[a1["corners"][cname[[j]]], {j, nJ}];
lev = #["level"] & /@ crec; phs = #["phaseOverPi"] & /@ crec; typ = #["model"] & /@ crec; Nj = #["Nb"] & /@ crec;
llsCan = #["logLambdaStarCanonical"] & /@ crec;                            (* contains the symbol r for C+- *)
imLS = Table[If[typ[[j]] === "C", 0, Im[llsCan[[j]]]], {j, nJ}];
reLS = Table[If[typ[[j]] === "C", 0, Re[llsCan[[j]]]], {j, nJ}];
section["G0  corner data (a1) per tracker index"];
Do[Print["  j=", j, "  label ", StringPadRight[labs[[j]], 3], " corner ", StringPadRight[cname[[j]], 6], " model ", typ[[j]], "  level ", lev[[j]], "  phase/pi ", ts[phs[[j]]],
   "  log lambda*_can ", ts[llsCan[[j]]], "  N ", Nj[[j]]], {j, nJ}];
chk["levels {199, 210, 204, 206, 202, 203, 200, 201, 199} and types {C, A4, A2, A3, A1, A2, A1, A1, C} in tracker order (corners C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-)",
  lev === {199, 210, 204, 206, 202, 203, 200, 201, 199} && typ === {"C", "A4", "A2", "A3", "A1", "A2", "A1", "A1", "C"} &&
   cname === {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"}];
rowAt[t_] := SelectFirst[ref, #[[1]] >= t - 10^-9 &];
NjOf[L_, t_] := Table[(Im[L[[j]]] - Pi phs[[j]] - imLS[[j]])/(2 Pi), {j, nJ}];
Module[{dev = {}, ok = True},
  Do[Module[{row = rowAt[tt], v}, v = NjOf[row[[2]], row[[1]]];
     AppendTo[dev, Max[Abs[v - Nj]]];
     If[Round[v] =!= Nj, ok = False]], {tt, {10, 15, 20}}];
  Print["  max |N_j(t) - N_j| at t = 10, 15, 20: ", e2 /@ dev, " (for C the deviation is 2 Im Log(1 -+ r)/(2 pi) = O(e^{-t/2}))"];
  chk["the lift offsets N_j = (Im ell_j - pi phase_j - Im log lambda*_j)/(2 pi) of the ref table are a1's integers (0,8,7,7,7,8,7,7,7) at t = 10, 15, 20 (within 1e-2)",
   ok && Max[dev] < 10^-2 && Nj === {0, 8, 7, 7, 7, 8, 7, 7, 7}]];
ctrl["a wrong lift offset (N of p7 = 7) is rejected by the same test", Module[{v = NjOf[rowAt[20][[2]], 20]}, Round[v] =!= ReplacePart[Nj, 2 -> 7]]];

(* ---------------------------------------------------------------- analysis of one string at one t ---------------------------------------------------------------- *)
jFar = 2;          (* p7, level 210, the highest corner *)
obsPos[L_, {j_, n_}] := L[[j]] + 2 Pi I n;
kOf[{j_, n_}] := n + Nj[[j]];
gapOf[j_, nBelow_] := If[MemberQ[{"A2", "A4"}, typ[[j]]], nBelow + Nj[[j]], nBelow + Nj[[j]] + 1];
analyse[L_, s_, sideOverride_: None, k0Override_: None] := Module[{ids, sides, k0, far, pts, nb, turns, edges, verts, start, minTurn},
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   sides = Join[{0}, If[sideOverride === None, s["canon"][[All, 2]], sideOverride]];
   k0 = If[k0Override === None, s["k0"], k0Override];
   far = Log[50] + Max[Re[L]] + I Pi k0;
   pts = Append[Table[obsPos[L, id], {id, ids}], far];
   nb = Length[ids];
   turns = Table[If[i < nb && ids[[i - 1]] === ids[[i + 1]], Pi, Arg[(pts[[i + 1]] - pts[[i]])/(pts[[i]] - pts[[i - 1]])]], {i, 2, nb}];
   minTurn = If[nb >= 2, Min[turns sides[[2 ;;]]], Infinity];
   edges = Table[Module[{A = pts[[i]], B = pts[[i + 1]], lo, hi, cr = {}, cC = {}},
      lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
      Do[If[lo < Re[L[[j]]] < hi,
         Module[{y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]), f, nB},
          f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f];
          If[typ[[j]] === "C", AppendTo[cC, <|"j" -> j, "nBelow" -> nB|>],
           AppendTo[cr, <|"j" -> j, "level" -> lev[[j]], "nBelow" -> nB, "gap" -> gapOf[j, nB], "margin" -> 2 Pi Min[f - nB, nB + 1 - f], "f" -> f|>]]]], {j, nJ}];
      cr = SortBy[cr, If[Re[B] > Re[A], #["level"], -#["level"]] &];
      <|"edge" -> i, "dir" -> Sign[Re[B] - Re[A]], "cross" -> cr, "Ccross" -> cC|>], {i, Length[pts] - 1}];
   verts = Table[Module[{id = ids[[i]], j, dIn, dOut, ty},
      j = id[[1]]; dIn = edges[[i - 1]]["dir"]; dOut = edges[[i]]["dir"];
      ty = Which[typ[[j]] === "C", "Cturn", dIn =!= dOut, "Uturn", True, "pass"];
      <|"id" -> id, "j" -> j, "corner" -> cname[[j]], "k" -> kOf[id], "side" -> sides[[i]], "dIn" -> dIn, "dOut" -> dOut, "type" -> ty,
        "hairpin" -> (i < nb && ids[[i - 1]] === ids[[i + 1]])|>], {i, 2, nb}];
   start = Module[{th = Arg[pts[[2]] - pts[[1]]], j = ids[[1, 1]]},
      <|"id" -> ids[[1]], "j" -> j, "corner" -> cname[[j]], "k" -> kOf[ids[[1]]], "theta" -> th, "dir" -> If[Abs[th] < Pi/2, "out", "in"],
        "rot" -> Which[Abs[th] < Pi/2, "none", th < 0, "clockwise", True, "counterclockwise"]|>];
   <|"ids" -> ids, "sides" -> Rest[sides], "pts" -> pts, "turns" -> turns, "minTurn" -> minTurn, "edges" -> edges, "verts" -> verts, "start" -> start|>];
fingerprint[a_] := {a["ids"], a["sides"], {#["dir"], {#["j"], #["nBelow"]} & /@ #["cross"], {#["j"], #["nBelow"]} & /@ #["Ccross"]} & /@ a["edges"],
   {#["type"], #["k"], #["side"]} & /@ a["verts"], a["start"]["dir"]};
obsList = Flatten[Table[{j, n}, {j, nJ}, {n, -13, 13}], 1];
sideTable[L_, a_] := Module[{ids = a["ids"], pts = a["pts"], res = <||>, P = N[obsPos[L, #] & /@ obsList]},
   Do[Module[{A = N[pts[[i]]], B = N[pts[[i + 1]]], dv, u, d, ends},
      dv = B - A; u = Re[(P - A) Conjugate[dv]]/Abs[dv]^2; d = Im[(P - A) Conjugate[dv]]/Abs[dv];
      ends = {ids[[i]], If[i + 1 <= Length[ids], ids[[i + 1]], None]};
      Do[If[0 < u[[m]] < 1 && ! MemberQ[ends, obsList[[m]]], res[{i, obsList[[m]]}] = {Sign[d[[m]]], Abs[d[[m]]]}], {m, Length[obsList]}]],
    {i, Length[pts] - 1}];
   res];
(* the C pair partner of a C-level obstacle: same local lift, the other C label (C+ = j 1, C- = j 9) *)
partnerOf[{j_, n_}] := Which[j == 1, {9, n + Nj[[1]] - Nj[[9]]}, j == 9, {1, n + Nj[[9]] - Nj[[1]]}, True, None];
(* every obstacle that a string touches must lie inside the lift window of obsList *)
chk["the lift window -13..13 of the side table contains every obstacle of every bend list (with margin 3)",
  AllTrue[Flatten[Table[Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]], {s, strs}], 1], Abs[#[[2]]] <= 10 &]];

(* ================================================================== G1 ================================================================== *)
section["G1  all ref samples with 6 <= t <= 20: tautness, far-end label, no edge crossings, constant fingerprint"];
samples = Select[ref, 6 - 10^-9 <= #[[1]] <= 20 + 10^-9 &];
Print["  ", Length[samples], " samples, t from ", N[samples[[1, 1]]], " to ", N[samples[[-1, 1]]], " (step ", N[samples[[2, 1]] - samples[[1, 1]]], ")"];
minTurnAll = Table[Infinity, nJ]; farOK = True; flips = {}; fps = Table[{}, nJ]; minClear = Table[Infinity, nJ]; minClearAt = Table[None, nJ]; partnerClear = Table[Infinity, nJ];
prevSides = Table[<||>, nJ]; farGap = Infinity;
Do[Module[{t = smp[[1]], L = smp[[2]]},
   If[Ordering[Re[L], -1] =!= {jFar} || Re[L[[jFar]]] - Max[Delete[Re[L], jFar]] < 1, farOK = False];
   farGap = Min[farGap, Re[L[[jFar]]] - Max[Delete[Re[L], jFar]]];
   Do[Module[{a = analyse[L, strs[[b]]], sd},
      minTurnAll[[b]] = Min[minTurnAll[[b]], a["minTurn"]];
      AppendTo[fps[[b]], fingerprint[a]];
      sd = sideTable[L, a];
      KeyValueMap[Function[{key, val}, Module[{o = key[[2]], pIs},
          pIs = MemberQ[{partnerOf[a["ids"][[key[[1]]]]], If[key[[1]] + 1 <= Length[a["ids"]], partnerOf[a["ids"][[key[[1]] + 1]]], None]}, o];
          If[pIs, partnerClear[[b]] = Min[partnerClear[[b]], val[[2]]],
           If[val[[2]] < minClear[[b]], minClear[[b]] = val[[2]]; minClearAt[[b]] = {N[t], key}]];
          If[KeyExistsQ[prevSides[[b]], key] && prevSides[[b]][key][[1]] =!= val[[1]], AppendTo[flips, {labs[[b]], N[t], key}]]]], sd];
      prevSides[[b]] = sd], {b, nJ}]], {smp, samples}];
Do[Print["  string ", StringPadRight[labs[[b]], 3], ": min turn x side ", f4[minTurnAll[[b]]], ";  min clearance (non-partner obstacles inside an edge) ", e2[minClear[[b]]],
   " at ", minClearAt[[b]], ";  min distance of a C-pair partner inside an edge ", e2[partnerClear[[b]]],
   ";  distinct fingerprints ", Length[Union[fps[[b]]]]], {b, nJ}];
Print["  min over the samples of Re ell_p7 - max of the other Re ell: ", f4[farGap]];
chk["G1a every canonical bend list is taut (turn x side > 0) at all " <> ToString[Length[samples]] <> " samples in [6, 20]", AllTrue[minTurnAll, # > 0 &]];
chk["G1b the far-end label is p7 (j = 2, level 210) at all samples, ahead of the next by more than 1 in Re ell", farOK];
chk["G1c no obstacle changes side relative to an edge (projection inside the edge) between consecutive samples: the classes are constant", flips === {}];
If[flips =!= {}, Print["  flips: ", Take[flips, UpTo[20]]]];
chk["G1d the combinatorial fingerprint (bends, sides, crossing lift intervals, vertex types, start direction) is the same at all samples in [6, 20]",
  AllTrue[fps, Length[Union[#]] == 1 &]];
chk["G1e the non-partner clearance (distance of an obstacle whose projection lies inside an edge, the C-pair partners excluded) stays above 1e-3 at all samples", Min[minClear] > 10^-3];
ctrl["the string with the FIRST BEND FLIPPED is not taut at t = 6, 10, 20 (every label with at least one bend)",
  AllTrue[Flatten[Table[{tt, b}, {tt, {6, 10, 20}}, {b, nJ}], 1], Module[{s = strs[[#[[2]]]], sd},
     sd = s["canon"][[All, 2]]; sd[[1]] = -sd[[1]]; analyse[rowAt[#[[1]]][[2]], s, sd]["minTurn"] < 0] &]];
(* control of the flip detector of G1c: the same loop on string 2 for t in [12, 14], with ell of label 5 (E4&E5, j = 8, level 201) moved up by 2 pi i
   from t = 13 on (an artificial jump of the obstacles of level 201 by one lift): the detector must report flips and the fingerprint must change *)
Module[{prev = <||>, fl = {}, fpc = {}},
  Do[Module[{t = smp[[1]], L = smp[[2]], a, sd},
     If[t >= 13, L[[8]] += 2 Pi I];
     a = analyse[L, strs[[2]]]; AppendTo[fpc, fingerprint[a]]; sd = sideTable[L, a];
     KeyValueMap[Function[{key, val}, If[KeyExistsQ[prev, key] && prev[key][[1]] =!= val[[1]], AppendTo[fl, {N[t], key}]]], sd]; prev = sd],
   {smp, Select[ref, 12 <= #[[1]] <= 14 &]}];
  ctrl["the flip detector of G1c reports flips, and G1d's fingerprint changes, when the obstacles of level 201 jump by one lift at t = 13 (string 2)",
   fl =!= {} && Length[Union[fpc]] > 1]];
ctrl["a mislabelled lift (ell of label 3, E6&E7, shifted by 2 pi i) changes the fingerprint of some string at t = 20",
  Module[{L = rowAt[20][[2]]}, L[[4]] += 2 Pi I; AnyTrue[Range[nJ], fingerprint[analyse[L, strs[[#]]]] =!= Last[fps[[#]]] &]]];

(* ================================================================== G2 ================================================================== *)
section["G2  the event skeleton at t = 10, 15, 20"];
res = Association[Table[{tt, b} -> analyse[rowAt[tt][[2]], strs[[b]]], {tt, {10, 15, 20}}, {b, nJ}]];
Do[Module[{a = res[{20, b}], st},
   st = a["start"];
   Print[""]; Print["  --- string ", labs[[b]], " (t = 20): start ", st["id"], " at ", st["corner"], ", local lift k = ", st["k"], ", ", st["dir"], " (first edge at angle ",
    f4[st["theta"]], ", rotation ", st["rot"], ")"];
   Do[Module[{e = a["edges"][[i]]},
      Print["     edge ", i, " (", If[e["dir"] > 0, "up", "down"], "): ",
       StringRiffle[Table[cname[[c["j"]]] <> "[L" <> ToString[c["level"]] <> "] between " <> ToString[c["j"]] <> ":" <> ToString[c["nBelow"]] <> ",:" <> ToString[c["nBelow"] + 1] <>
          " gap " <> ToString[c["gap"]] <> " (margin " <> f4[c["margin"]] <> ")", {c, e["cross"]}], "; "],
       If[e["Ccross"] =!= {}, "   [crosses the C level of " <> ToString[{#["j"], #["nBelow"]} & /@ e["Ccross"]] <> "]", ""]];
      If[i <= Length[a["verts"]], With[{v = a["verts"][[i]]},
        Print["     vertex ", v["id"], " ", v["corner"], " k = ", v["k"], " side ", v["side"], " (in ", v["dIn"], ", out ", v["dOut"], "): ", v["type"], If[v["hairpin"], " (hairpin)", ""],
         "  turn x side ", f4[a["turns"][[i]] v["side"]]]]]], {i, Length[a["edges"]]}]], {b, nJ}];
fp3 = Table[fingerprint[res[{tt, b}]], {tt, {10, 15, 20}}, {b, nJ}];
chk["G2a the skeleton (fingerprint) is identical at t = 10, 15, 20 for all nine strings", fp3[[1]] === fp3[[2]] === fp3[[3]]];
allCr = Flatten[Table[res[{20, b}]["edges"][[All, "cross"]], {b, nJ}], 2];
Print["  crossings: ", Length[allCr], ";  smallest margins at t = 10, 15, 20: ",
  Table[e2[Min[Flatten[Table[res[{tt, b}]["edges"][[All, "cross"]], {b, nJ}], 2][[All, "margin"]]]], {tt, {10, 15, 20}}]];
cCrossList = Select[Flatten[Table[{labs[[b]], i}, {b, nJ}, {i, Length[res[{20, b}]["edges"]]}], 1],
   res[{20, Position[labs, #[[1]]][[1, 1]]}]["edges"][[#[[2]]]]["Ccross"] =!= {} &];
Print["  edges crossing the level of C (label, edge): ", cCrossList];
chk["G2b no edge crosses the C level, except the first edge of the string of 6 (start at C-), which passes the level of C+ (part of the start)",
  cCrossList === {{"6", 1}}];
chk["G2c every vertex on the level of C is a lift 1:n of u_1 (label 1, C+) with dIn = -1 and dOut = +1 (a C-turn)",
  AllTrue[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]], If[typ[[#["j"]]] === "C", #["j"] == 1 && #["dIn"] == -1 && #["dOut"] == 1, True] &]];
Print["  C-turn sides (label: list of {id, side}): ", Table[labs[[b]] -> ({#["id"], #["side"]} & /@ Select[res[{20, b}]["verts"], #["type"] === "Cturn" &]), {b, nJ}]];
section["G2d  the C-pair partners at the C-turns and at the starts at C (t = 10, 15, 20)"];
plat = {}; platOK = True;
Do[Module[{a = res[{tt, b}], L = rowAt[tt][[2]]},
   Do[Module[{ii, V, P, A, B, uIn, uOut, sIn, sOut, ang},
      ii = Flatten[Position[a["verts"], v]][[1]] + 1;
      V = a["pts"][[ii]]; P = obsPos[L, partnerOf[v["id"]]]; A = a["pts"][[ii - 1]]; B = a["pts"][[ii + 1]];
      uIn = Re[(P - A) Conjugate[V - A]]/Abs[V - A]^2; uOut = Re[(P - V) Conjugate[B - V]]/Abs[B - V]^2;
      sIn = Sign[Im[(P - A) Conjugate[V - A]]]; sOut = Sign[Im[(P - V) Conjugate[B - V]]]; ang = Arg[P - V]/Pi;
      AppendTo[plat, {tt, labs[[b]], v["id"], v["side"], partnerOf[v["id"]], N[Abs[P - V]], N[ang], N[uIn], N[uOut], sIn, sOut}];
      If[! (uIn > 1 && uOut < 0 && Abs[ang + 19/20] < 1/50), platOK = False]],
    {v, Select[a["verts"], #["type"] === "Cturn" &]}]], {tt, {10, 15, 20}}, {b, nJ}];
Print["  {t, label, vertex, side, partner, distance, arg/pi, u_in, u_out, side_in, side_out} at t = 20:"];
Do[Print["    ", p], {p, Select[plat, #[[1]] == 20 &]}];
Print["  partner distance x e^{t/2}/4 (should tend to 1): ", Union[Round[#[[6]] Exp[#[[1]]/2]/4, 10^-3] & /@ plat]];
chk["G2d1 at every C-turn the partner (C-, same local lift) lies at the direction -19 pi/20 (+-0.02 pi) behind the vertex for both legs (u_in > 1, u_out < 0): outside the turn",
  platOK && plat =!= {}];
cStarts = Select[Range[nJ], typ[[strs[[#]]["jo"]]] === "C" &];
startC = Table[Module[{a = res[{tt, b}], L = rowAt[tt][[2]], S, B1, P, uu, sd, ang},
     S = a["pts"][[1]]; B1 = a["pts"][[2]]; P = obsPos[L, partnerOf[a["ids"][[1]]]];
     uu = Re[(P - S) Conjugate[B1 - S]]/Abs[B1 - S]^2; sd = Sign[Im[(P - S) Conjugate[B1 - S]]]; ang = Arg[P - S]/Pi;
     {tt, labs[[b]], a["ids"][[1]], partnerOf[a["ids"][[1]]], N[Abs[P - S]], N[ang], N[a["start"]["theta"]/Pi], N[uu], sd}], {tt, {10, 15, 20}}, {b, cStarts}];
Print["  starts at C {t, label, start, partner, distance, arg/pi of partner, arg/pi of first edge, u, side of the partner w.r.t. the first edge}:"];
Do[Print["    ", s], {s, Flatten[startC, 1]}];
chk["G2d2 the starts at C are exactly those of 1 (C+) and 6 (C-); at the start of 6 (C-) the partner (C+) lies at +pi/20 (+-0.02 pi) and the first edge falls (arg in (-pi/2, 0)): the partner is not in the sector between the edge and the outward ray; at the start of 1 (C+) the partner (C-) lies at -19 pi/20 behind the start (u < 0) and the first edge rises",
  labs[[cStarts]] === {"1", "6"} &&
   AllTrue[Flatten[startC, 1], If[#[[2]] === "6", Abs[#[[6]] - 1/20] < 1/50 && -1/2 < #[[7]] < 0, Abs[#[[6]] + 19/20] < 1/50 && #[[8]] < 0 && #[[7]] > 0] &]];
startTh = Table[{labs[[b]], res[{tt, b}]["start"]["dir"], N[res[{tt, b}]["start"]["theta"]], res[{tt, b}]["start"]["rot"]}, {tt, {10, 15, 20}}, {b, nJ}];
Print["  first-edge angles theta (start dir, theta, rotation) at t = 10, 15, 20: ", startTh];
chk["G2e every first edge is far from vertical (| |theta| - pi/2 | > 1/2 at t = 10, 15, 20): the wedge between it and the horizontal ray of the start contains no obstacle",
  AllTrue[Flatten[startTh, 1], Abs[Abs[#[[3]]] - Pi/2] > 1/2 &]];
Print["  min | |theta| - pi/2 | over the starts and t = 10, 15, 20: ", f4[Min[Abs[Abs[#[[3]]] - Pi/2] & /@ Flatten[startTh, 1]]]];
inLabs = Union[Select[Flatten[startTh, 1], #[[2]] === "in" &][[All, 1]]]; outLabs = Union[Select[Flatten[startTh, 1], #[[2]] === "out" &][[All, 1]]];
Print["  inward starts: ", inLabs, ";  outward starts: ", outLabs];
chk["G2f the start directions are the same at t = 10, 15, 20, and every inward start turns CLOCKWISE from the outward ray (theta in (-pi, -pi/2))",
  Intersection[inLabs, outLabs] === {} && AllTrue[Flatten[startTh, 1], If[#[[2]] === "in", #[[4]] === "clockwise", True] &]];

(* ================================================================== G3 ================================================================== *)
section["G3  the limit t -> infinity (asymptotic positions with the 1/t terms from log|lambda*|)"];
Clear[tt];
imInf[{j_, n_}, sh_] := Pi phs[[j]] + imLS[[j]] + 2 Pi (Nj[[j]] + n) + sh[[j]];
reM[j_] := lev[[j]] tt + reLS[[j]];
modelPred[b_, sh_: ConstantArray[0, 9]] := Module[{s = strs[[b]], ids, pts, out = {}, k0},
   k0 = s["k0"];
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   pts = Append[Table[{reM[id[[1]]], imInf[id, sh], id[[1]]}, {id, ids}], {reM[jFar] + Log[50], Pi k0, 0}];
   Do[Module[{A = pts[[i]], B = pts[[i + 1]], cr = {}},
      Do[Module[{rA = A[[1]] /. tt -> 1000, rB = B[[1]] /. tt -> 1000, rj = reM[j] /. tt -> 1000},
         If[typ[[j]] =!= "C" && Min[rA, rB] < rj < Max[rA, rB],
          Module[{y, f, fI, nI, kap, type, pn},
           y = A[[2]] + (B[[2]] - A[[2]]) (reM[j] - A[[1]])/(B[[1]] - A[[1]]);
           f = (y - (Pi phs[[j]] + imLS[[j]] + 2 Pi Nj[[j]] + sh[[j]]))/(2 Pi);
           fI = Limit[f, tt -> Infinity]; nI = Floor[fI];
           Which[fI != nI, type = "regular"; kap = None; pn = nI,
            True, kap = Limit[tt (f - fI), tt -> Infinity];
            Which[kap < 0, type = "1/t"; pn = nI - 1, kap > 0, type = "1/t"; pn = nI, True,
             If[Simplify[f - fI] === 0, type = "all orders"; pn = None, kap = Limit[tt^2 (f - fI), tt -> Infinity]; type = "1/t^2"; pn = If[kap < 0, nI - 1, nI]]]];
           AppendTo[cr, <|"j" -> j, "n" -> pn, "type" -> type, "fInf" -> fI, "kappa" -> kap|>]]]], {j, nJ}];
      cr = SortBy[cr, If[(B[[1]] /. tt -> 1000) > (A[[1]] /. tt -> 1000), lev[[#["j"]]], -lev[[#["j"]]]] &];
      AppendTo[out, cr]], {i, Length[pts] - 1}];
   out];
pred = Table[modelPred[b], {b, nJ}];
predCross[p_] := Map[{#["j"], #["n"]} &, p, {2}];
obsCross[a_] := ({#["j"], #["nBelow"]} & /@ #["cross"]) & /@ a["edges"];
Do[Print["  string ", labs[[b]], ": per edge {j, n, type, fInf, kappa}: ", Map[{#["j"], #["n"], #["type"], #["fInf"], If[#["kappa"] === None, "-", N[#["kappa"], 4]]} &, pred[[b]], {2}]], {b, nJ}];
degList = Flatten[Table[Select[Flatten[pred[[b]], 1], #["type"] =!= "regular" &] /. x_Association :> Append[x, "label" -> labs[[b]]], {b, nJ}], 1];
Print["  counts: regular ", Count[Flatten[pred, 2], _?(#["type"] === "regular" &)], ", degenerate at order 1/t ", Count[degList, _?(#["type"] === "1/t" &)],
  ", 1/t^2 ", Count[degList, _?(#["type"] === "1/t^2" &)], ", to all orders ", Count[degList, _?(#["type"] === "all orders" &)]];
Print["  degenerate crossings (label, corner, type, kappa): ", {#["label"], cname[[#["j"]]], #["type"], If[#["kappa"] === None, "-", N[#["kappa"], 5]]} & /@ degList];
minFracInf = Min[Flatten[Table[If[#["type"] === "regular", Min[#["fInf"] - Floor[#["fInf"]], Floor[#["fInf"]] + 1 - #["fInf"]], Infinity] & /@ Flatten[pred[[b]], 1], {b, nJ}]]];
Print["  smallest limiting crossing margin (in units of 2 pi) over the regular crossings: ", ts[minFracInf], " = ", f4[minFracInf]];
chk["G3a every crossing that is regular or degenerate at a finite order in 1/t has, at t = 10, 15, 20, exactly the predicted lift interval (all nine strings)",
  AllTrue[Flatten[Table[{tt0, b}, {tt0, {10, 15, 20}}, {b, nJ}], 1], Module[{o = obsCross[res[#]], p = predCross[pred[[#[[2]]]]]},
     Length[o] == Length[p] && And @@ Flatten[Table[Length[o[[e]]] == Length[p[[e]]] && And @@ Table[p[[e, c]] === o[[e, c]] || p[[e, c, 2]] === None && p[[e, c, 1]] == o[[e, c, 1]],
           {c, Length[o[[e]]]}], {e, Length[o]}]]] &]];
chk["G3b no crossing is degenerate to all orders in 1/t (every side is decided by the leading or the 1/t term)", Count[degList, _?(#["type"] === "all orders" &)] == 0];
limTurns = Flatten[Table[Module[{s = strs[[b]], ids, pts, out = {}},
     ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
     pts = Append[Table[{reM[id[[1]]], imInf[id, ConstantArray[0, 9]]}, {id, ids}], {reM[jFar] + Log[50], Pi s["k0"]}];
     Do[If[! (i < Length[ids] && ids[[i - 1]] === ids[[i + 1]]),
        Module[{A = pts[[i - 1]], B = pts[[i]], C = pts[[i + 1]], cr, lead},
         cr = Expand[(C[[2]] - B[[2]]) (B[[1]] - A[[1]]) - (C[[1]] - B[[1]]) (B[[2]] - A[[2]])];
         lead = If[Coefficient[cr, tt] =!= 0, Coefficient[cr, tt], cr /. tt -> 0];
         AppendTo[out, {labs[[b]], ids[[i]], s["canon"][[i - 1, 2]], Sign[N[lead]], N[lead/Pi]}]]], {i, 2, Length[ids]}];
     out], {b, nJ}], 1];
Print["  leading cross products of the non-hairpin bends {label, bend, side, sign, coefficient/pi}: ", limTurns];
chk["G3c every non-hairpin bend is taut in the limit t -> infinity: the leading coefficient of Im((C - B) conj(B - A)) has the sign of the side",
  AllTrue[limTurns, #[[3]] == #[[4]] &]];
ctrl["with the limiting height of p7 (label 2) lowered by pi/2 the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[Range[nJ], predCross[modelPred[#, {0, -Pi/2, 0, 0, 0, 0, 0, 0, 0}]] =!= obsCross[res[{20, #}]] &]];
ctrl["with the limiting height of E5&E6 (label 4) lowered by pi the predicted lift intervals differ from the observed ones for some string",
  AnyTrue[Range[nJ], predCross[modelPred[#, {0, 0, 0, 0, 0, -Pi, 0, 0, 0}]] =!= obsCross[res[{20, #}]] &]];

(* ================================================================== output ================================================================== *)
skeleton = Association[Table[labs[[b]] -> Module[{a = res[{20, b}]},
     <|"start" -> KeyDrop[a["start"], {"theta"}], "edges" -> ({#["dir"], ({#["j"], cname[[#["j"]]], #["gap"], #["nBelow"]} & /@ #["cross"])} & /@ a["edges"]),
       "verts" -> (KeyTake[#, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] & /@ a["verts"]), "ids" -> a["ids"], "sides" -> a["sides"]|>], {b, nJ}]];
counts = <|"starts" -> nJ, "crossings" -> Length[allCr], "vertices" -> Length[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]]],
   "Cturns" -> Count[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]], _?(#["type"] === "Cturn" &)],
   "Uturns" -> Count[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]], _?(#["type"] === "Uturn" &)],
   "passes" -> Count[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]], _?(#["type"] === "pass" &)],
   "hairpins" -> Count[Flatten[Table[res[{20, b}]["verts"], {b, nJ}]], _?(#["hairpin"] &)]|>;
Print["  counts: ", counts];
Global`pkgPut[<|"note" -> "agent b1 (lr8), b1-geom.wls: the large-t event skeleton of the nine canonical strings of E8 (NUMERICAL, from the stage-1 track's continued logs in the ref table of e8-defdata.m cf25a987; the same at all 281 samples in [6, 20]; G3: the t -> infinity limit). Obstacle j:n = ell_j + 2 pi i n, j = tracker index (labels 1, 2, 2', 3, 3', 4, 4', 5, 6 at C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-); local lift k = n + N_j; side +1 = obstacle to the LEFT of the directed string; edge dir +1 = up (Re ell increasing); crossings {j, corner, gap, nBelow}: the edge passes between j:nBelow and j:nBelow+1; gap convention: A1/A3 gap n between the lifts n-1 and n, A2/A4 gap n between the lifts n and n+1. Certification: stage C3.",
   "labels" -> labs, "corners" -> cname, "types" -> typ, "levels" -> lev, "N" -> Nj, "skeleton" -> skeleton, "counts" -> counts,
   "degenerate" -> degList, "minLimitMargin" -> minFracInf, "plateau" -> plat, "startC" -> startC, "minTurn" -> AssociationThread[labs -> minTurnAll],
   "minClear" -> AssociationThread[labs -> minClear], "inputs" -> <|"defdata" -> sha[fDef], "a1corners" -> sha[fA1]|>|>,
  me <> "/b1/data/b1-geom.m"];
Print["  wrote data/b1-geom.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
