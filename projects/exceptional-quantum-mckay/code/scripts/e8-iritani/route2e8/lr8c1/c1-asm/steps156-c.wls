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
(* steps156-c.wls [FOLDER ...] -- agent c1-pre (lr8c1), stage C1 (E8): NUMERICAL SANITY of the enclosures (the E8 analogue of E6's asym-c.wls and
   E7's steps156-c.wls).  NOT PART OF THE PROOF: high-precision numerics without error control.
   FOLDER: an agent folder name under LR8C1 (c1-node, c1-cub, c1-quint, c1-a3, c1-a4; the default is all five), the word mock (= c1-pre/mock), or
   an absolute path; every file FOLDER/data/enc-*.m is read (format of the brief, section 6).  A file with status FAILED (a
   corner agent's record of a failed attempt) is reported and skipped.
   C1  the "truth": the nine critical values u_b(t) at t = 5, 6, 8, 10, 12, 16, 20 as roots of D(Lambda; t) from the CERTIFIED exact coefficient
       file (F/work/route2e8/cert8/data/e8-coef.m, sha256 6d98e6c6...), by Newton at fixed precision 300 and 400 digits, started from the run-1
       track's checkpoint values (P/cluster/e8-run1/e8-track/results/state-B.m 9a6a63d4, "cps", 138-282 digits, tracker order 1, 2, 2', 3, 3',
       4, 4', 5, 6).  Independent of the Levi reduction.  Compared with the checkpoints, with LR8/a1's A1d corner values (data/a1-fibre-10/20,
       Levi corner maps, ~200 digits; t = 10, 20), and the product and the sum of the nine roots against -a_0/a_9 and -a_8/a_9 (so they are all
       the roots).  Writes data/steps156-c-truth.m.
   C1b for all nine corners (no bounds file needed): theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] (principal), |theta_b|/s^(2 g_b);
       theta_b against the leading remainder of LR8/a1 (remainderLead) at t = 16, 20 (relative 1e-2); the lift: (ell_cont - ell1_b - theta_b)/(2 pi i)
       is the integer N_b of LR8/a1 (the corner table's Nb), ell_cont = log|u| + i arg (the track's continued argument, samples entry 5, 20 digits).
   C2  for each bounds file: its fields against the corner table (gb, cb, lamstar, ell1, the exponents of Epoly >= 2 g_b, s0 >= e^{-t0/2}, status);
       theta_b against E_b(t) = Epoly_b(e^{-t/2}); E_b(t) < |c_b(t)|/10 (resolution).
   C3  controls (must fall OUTSIDE the enclosure): c_b omitted; c_b with one wrong coefficient; the C pair swapped; the critical value of the
       wrong model (A1 -> 4/27, A2 -> -1/4, A3 -> +27/256, A4 -> -256/3125, C-+ -> the other (1 -+ r)^2); the lift N_b + 1. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre8-lib.wl"];
lr8c1Dir = StringReplace[Global`pkgParentDirectory[c1Dir], "\\" -> "/"] <> "/";
argsC = Rest[$ScriptCommandLine];
folders = If[argsC === {}, {"c1-node", "c1-cub", "c1-quint", "c1-a3", "c1-a4"}, argsC];
folderPath[f_] := Which[MemberQ[{"mock", "mock2"}, f], c1Dir <> f, StringStartsQ[f, "C:" | "c:" | "/" | "G:"], f, True, lr8c1Dir <> f];
Print["steps156-c.wls   ", DateString[], "   bounds folders ", folders, "   (NUMERICAL SANITY, NOT PART OF THE PROOF)"];
tList = {5, 6, 8, 10, 12, 16, 20};     (* the brief asks for 6, 8, 10, 20; 5 (the target t0), 12, 16 added (checkpoints of the run-1 track) *)
P1 = 300; P2 = 400;

(* ---------------- C1: the truth ---------------- *)
section["C1  the critical values at t = 5, 6, 8, 10, 12, 16, 20: Newton on D(Lambda; t) from the certified exact coefficients"];
coefFile = projDir <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/data/e8-coef.m";
stFile = projDir <> "/cluster/e8-run1/e8-track/results/state-B.m";
needSha[coefFile, "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1", "exact coefficients of D"];
needSha[stFile, "9a6a63d45fedee4a8649edbc9b934ab58800fa0b752f8c74888448cf7c21cc36", "run-1 track state (checkpoints, samples)"];
cf = Global`pkgGet[coefFile]; Kc = cf["K"]; coords = cf["coords"];
coefAt[t_, P_] := Module[{zp = N[Exp[2 Pi I Range[0, 31]/120], P + 40], q = N[Exp[t], P + 40]},
   Table[Module[{km = Kc[[m + 1]]}, (coords[[m + 1]] . zp) . (q^Range[-km, km])], {m, 0, 9}]];
newton[cs0_, u0_, P_] := Block[{$MinPrecision = P, $MaxPrecision = P}, Module[{cs = SetPrecision[cs0, P], dcs, u = SetPrecision[u0, P], du = 1, it = 0},
    dcs = Table[m cs[[m + 1]], {m, 1, 9}];
    While[it < 40 && Abs[du] > 10^(-P + 12), it++; du = (cs . u^Range[0, 9])/(dcs . u^Range[0, 8])/u; u = u (1 - du)];
    {u, it, Abs[du]}]];
st = Global`pkgGet[stFile];
trkNames = st["names"];                                     (* tracker order *)
chk["C1: the track's label order is the corner table's tracker order {1, 2, 2', 3, 3', 4, 4', 5, 6}", trkNames === corTab["conventions"]["trackerOrder"]];
trkCorner = cornerOfLabel /@ trkNames;
a1Fib = <|10 -> Global`pkgGet[projDir <> "/work/route2e8/lr8/a1/data/a1-fibre-10_o1-2-3-4-5-6-7-8.m"], 20 -> Global`pkgGet[projDir <> "/work/route2e8/lr8/a1/data/a1-fibre-20_o1-2-3-4-5-6-7-8.m"]|>;
truth = <||>; argsTrk = <||>; uTrk = <||>;
Do[Module[{cp, j, smp, cs1, cs2, r1, r2, dev12, devTrk, devCp, prodRel, sumRel, sep},
   cp = SelectFirst[st["cps"], #["t"] == t &];
   j = First[Flatten[Position[st["samples"][[All, 1]], x_ /; x == t]]];
   smp = st["samples"][[j]];
   uTrk[t] = smp[[2]]; argsTrk[t] = smp[[5]];
   cs1 = coefAt[t, P1]; cs2 = coefAt[t, P2];
   r1 = Table[newton[cs1, cp["us"][[b]], P1], {b, 9}];
   r2 = Table[newton[cs2, r1[[b, 1]], P2], {b, 9}];
   (* deviations at FIXED precision P2 (lower-precision operands padded by SetPrecision), so that they are actual numbers, not fuzzy zeros *)
   {dev12, devCp, devTrk, sep, prodRel, sumRel} = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Module[{u2 = SetPrecision[r2[[All, 1]], P2], c2 = SetPrecision[cs2, P2]},
      {Max[Abs[SetPrecision[r1[[All, 1]], P2]/u2 - 1]], Max[Abs[u2/SetPrecision[cp["us"], P2] - 1]], Max[Abs[u2/SetPrecision[smp[[2]], P2] - 1]],
       Min[Flatten[Table[Abs[u2[[a]]/u2[[b]] - 1], {a, 9}, {b, a + 1, 9}]]],
       Abs[(Times @@ u2)/(-c2[[1]]/c2[[10]]) - 1], Abs[Total[u2]/(-c2[[9]]/c2[[10]]) - 1]}]];
   Print["  t = ", t, ": Newton iterations ", r1[[All, 2]], " / ", r2[[All, 2]], ";  |u_300/u_400 - 1| <= ", sfE[dev12], ";  |u/u_cp - 1| <= ", sfE[devCp], " (cp precision ", Round[Precision[cp["us"]]],
    ");  |u/u_sample - 1| <= ", sfE[devTrk], ";  min relative separation ", sfE[sep], ";  |prod u/(-a0/a9) - 1| = ", sfE[prodRel], ", |sum u/(-a8/a9) - 1| = ", sfE[sumRel]];
   chk["C1 t = " <> ToString[t] <> ": Newton converged for all nine labels at 300 and 400 digits, agreeing to 1e-250; the nine roots are distinct", AllTrue[r2[[All, 3]], # < 10^-380 &] && dev12 < 10^-250 && sep > 10^-10];
   chk["C1 t = " <> ToString[t] <> ": the roots agree with the track's checkpoint values to 1e-100 and with its 40-digit samples to 1e-35 (relative; label by label)", devCp < 10^-100 && devTrk < 10^-35];
   chk["C1 t = " <> ToString[t] <> ": prod u_b = -a_0/a_9 and sum u_b = -a_8/a_9 to 1e-200 (the nine roots are all the roots)", prodRel < 10^-200 && sumRel < 10^-200];
   If[KeyExistsQ[a1Fib, t], Module[{f3 = a1Fib[t]["results"][t]["F3"], devA},
      devA = Block[{$MinPrecision = P2, $MaxPrecision = P2}, Max[Table[Abs[SetPrecision[r2[[b, 1]], P2]/SetPrecision[f3[trkCorner[[b]]]["u"], P2] - 1], {b, 9}]]];
      Print["    against LR8/a1's A1d corner values (Levi corner maps, full R_i): max relative deviation ", sfE[devA]];
      chk["C1 t = " <> ToString[t] <> ": the roots agree with LR8/a1's corner values (a1-fibre data, F3) to 1e-140, corner by corner", devA < 10^-140]]];
   truth[t] = AssociationThread[trkCorner, r2[[All, 1]]]], {t, tList}];
Global`pkgPut[<|"note" -> "agent c1-pre (lr8c1), steps156-c.wls: the nine critical values u_p(t) (keys: corners of LR8/a1) as roots of D(Lambda; t) from the certified exact coefficient file, Newton at 400 digits (NUMERICAL, not rigorous); labels by continuity from the run-1 track (tracker order).",
   "u" -> truth|>, c1Dir <> "data/steps156-c-truth.m"];

(* ---------------- the first-order logs ---------------- *)
QsAt[t_, P_] := Table[Qv[k] -> N[Exp[I Pi marks[[k]]/60] Exp[-dd[[k]] t], P], {k, 8}];
rAt[t_, P_] := Global`r -> N[Exp[I Pi/20] Exp[-t/2], P];
cAt[p_, t_, P_, cOverride_: Automatic] := (If[cOverride === Automatic, cor[p]["c"], cOverride] /. QsAt[t, P]) /. rAt[t, P];
ell1[p_, t_, P_, cOverride_: Automatic, lamOverride_: Automatic] := Module[{lls},
   lls = If[lamOverride === Automatic, cor[p]["logLambdaStarCanonical"] /. rAt[t, P], Log[lamOverride /. rAt[t, P]]];
   N[cor[p]["level"] t + I Pi cor[p]["phaseOverPi"], P] + lls + Log[1 + cAt[p, t, P, cOverride]]];
thetaOf[u_, p_, t_, P_, cO_: Automatic, lO_: Automatic] := Log[u Exp[-ell1[p, t, P, cO, lO]]];
liftN = AssociationThread[cornerNames, cor[#]["Nb"] & /@ cornerNames];

(* ---------------- C1b: theta_b from the truth, for all nine corners (no bounds file needed) ---------------- *)
section["C1b  theta_b = Log[u_b/(kappa_p lambda*_p (1 + c_p))] from the truth, all corners: size, leading remainder of LR8/a1, lifts"];
Print["  corner  t    |theta_b|      |theta_b|/s^(2g)   |c_b(t)|       |theta_b - R_b(t)|/|R_b(t)|   (R_b = remainderLead of LR8/a1 along the path)"];
thetaTab = <||>;
Do[Module[{c = cor[p], th, sg, Rl, relR, idx, ellC, nB},
   th = thetaOf[truth[t][p], p, t, P2];
   sg = N[Exp[-c["g"] t], 30];                                     (* s^(2 g) *)
   Rl = cAt[p, t, P2, c["remainderLead"]];
   relR = Abs[th - Rl]/Abs[Rl];
   thetaTab[{p, t}] = th;
   Print["  ", StringPadRight[p, 7], StringPadLeft[ToString[t], 3], "   ", StringPadRight[sfE[Abs[th]], 15], StringPadRight[sfE[Abs[th]/sg], 19], StringPadRight[sfE[Abs[cAt[p, t, 40]]], 15], sfE[relR]];
   idx = First[Flatten[Position[trkCorner, p]]];
   ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
   nB = (ellC - ell1[p, t, P2] - th)/(2 Pi I);
   chk["C1b " <> p <> " t = " <> ToString[t] <> ": the continued log (track: log|u| + i arg) has the lift N_b = " <> ToString[liftN[p]] <> " of LR8/a1 (|N - N_b| < 1e-8; arguments at 20 digits)",
    Abs[nB - liftN[p]] < 10^-8];
   If[t >= 16, chk["C1b " <> p <> " t = " <> ToString[t] <> ": theta_b agrees with the leading remainder of LR8/a1 to relative 1e-2 (so c_b and g_b of the table are right, numerically)", relR < 10^-2]]],
  {p, cornerNames}, {t, tList}];
Do[Print["  ", StringPadRight[p, 7], " max over t in ", tList, " of |theta_b|/s^(2 g_b) = ", sfE[Max[Table[Abs[thetaTab[{p, t}]]/N[Exp[-cor[p]["g"] t], 30], {t, tList}]]],
   "   (a certified E_b = K s^(2 g_b) + ... needs K above this)"], {p, cornerNames}];
Module[{p = "E2&E1", t = 20, th},
  th = thetaOf[truth[t][p], p, t, P2, 0];
  ctrl["C1b: with c_b omitted (E2&E1, t = 20) theta is far from the leading remainder (relative deviation > 1)", Abs[th - cAt[p, t, P2, cor[p]["remainderLead"]]]/Abs[cAt[p, t, P2, cor[p]["remainderLead"]]] > 1]];

(* ---------------- C2: the bounds files ---------------- *)
section["C2  the bounds files (every file is checked; several files for one corner, e.g. variants with different t0, are all compared)"];
encFiles = Flatten[Table[Module[{d = folderPath[f] <> "/data/"}, If[Global`pkgDirectoryQ[d], Global`pkgFileNames["enc-*.m", d], {}]], {f, folders}]];
Print["  bounds files found: ", Length[encFiles]];
Do[Print["    ", f, "   sha256 ", sha[f]], {f, encFiles}];
encList = {};
Do[Module[{a = Quiet[Global`pkgGet[f]], p},
   If[! AssociationQ[a], Print["  WARNING: ", f, " is not an Association; skipped"]; Continue[]];
   p = Which[MemberQ[cornerNames, a["corner"]], a["corner"], KeyExistsQ[cornerOfLabel, a["label"]], cornerOfLabel[a["label"]], True, $Failed];
   If[p === $Failed, Print["  NOTE: ", f, ": no recognised corner or label key (an auxiliary file?); skipped"]; Continue[]];
   If[a["status"] === "FAILED", Print["  NOTE: ", f, " (", p, ", t0 = ", a["t0"], ") has status FAILED: the record of a failed attempt, not a bounds file; skipped (never used)"]; Continue[]];
   If[StringContainsQ[ToString[a["note"]], "MOCK"], Print["  NOTE: ", f, " is a MOCK file (not certified)"]];
   AppendTo[encList, Join[a, <|"cornerKey" -> p, "file" -> f, "tag" -> p <> " [" <> FileNameTake[f] <> "]"|>]]], {f, encFiles}];
If[encList === {}, Print["  NO ENCLOSURE FILES FOUND: only the truth (C1, C1b) was checked"]];
userSym[e_] := Union[Cases[e, _Symbol?(! MemberQ[{"System`"}, Context[#]] &), {0, Infinity}, Heads -> False]];
evalAtT[e_, t_, P_] := Which[Head[e] === Function, N[e[t], P], Length[userSym[e]] == 1, N[e /. First[userSym[e]] -> t, P], Length[userSym[e]] == 0, N[e, P], True, $Failed];
EofT[a_, t_] := Module[{sv = userSym[a["Epoly"]]}, If[sv === {}, N[a["Epoly"], 60], N[a["Epoly"] /. First[sv] -> Exp[-t/2], 60]]];
rows = {};
Do[Module[{p = a["cornerKey"], tag = a["tag"], c, Ep, sv, cr, tUse},
   c = cor[p]; Ep = a["Epoly"]; sv = userSym[Ep];
   chk["C2 " <> tag <> ": Epoly is a polynomial in one symbol with non-negative exact rational coefficients and all exponents >= 2 g_b = " <> ToString[2 c["g"]],
    Length[sv] <= 1 && (sv === {} || (PolynomialQ[Ep, First[sv]] && (cr = CoefficientRules[Ep, sv]; AllTrue[cr, (Element[#[[2]], Rationals] && #[[2]] >= 0 && #[[1, 1]] >= 2 c["g"]) &])))];
   chk["C2 " <> tag <> ": gb = " <> ToString[c["g"], InputForm] <> " (the corner table)", a["gb"] === c["g"]];
   chk["C2 " <> tag <> ": t0 = " <> ToString[a["t0"], InputForm] <> " <= 6 and s0 >= e^{-t0/2} (numerical); status is CERTIFIED-LOCAL or PENDING-STANAGE (" <> ToString[a["status"]] <> ")",
    NumericQ[a["t0"]] && a["t0"] <= 6 && NumericQ[a["s0"]] && N[a["s0"], 30] >= N[Exp[-a["t0"]/2], 30] && MemberQ[{"CERTIFIED-LOCAL", "PENDING-STANAGE"}, a["status"]]];
   If[KeyExistsQ[a, "cb"] && FreeQ[a["cb"], x_Symbol /; (Context[x] =!= "System`" && x =!= Global`r && x =!= Global`Qv)],
    chk["C2 " <> tag <> ": cb = c_p of the corner table (symbolic)", Expand[a["cb"] - c["c"]] === 0],
    Print["  (", tag, ": cb not in the symbols Qv[k], r: compared numerically below only through ell1)"]];
   If[KeyExistsQ[a, "lamstar"], chk["C2 " <> tag <> ": lamstar = lambda*_p of the corner table", Expand[a["lamstar"] - c["lambdaStar"]] === 0]];
   tUse = Select[tList, # >= a["t0"] &];
   Do[Module[{u = truth[t][p], th, E, cabs, e1, nB, ellC, idx, e1f},
      e1 = ell1[p, t, P2];
      th = thetaOf[u, p, t, P2];
      E = EofT[a, t];
      cabs = Abs[cAt[p, t, 50]];
      idx = First[Flatten[Position[trkCorner, p]]];
      ellC = Log[Abs[uTrk[t][[idx]]]] + I argsTrk[t][[idx]];
      nB = (ellC - e1 - th)/(2 Pi I);
      e1f = If[KeyExistsQ[a, "ell1"], evalAtT[a["ell1"], t, 60], Missing[]];
      AppendTo[rows, {tag, t, Abs[th], E, cabs, nB}];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the critical value lies in the enclosure, |theta_b| <= E_b(t)  (|theta| = " <> sfE[Abs[th]] <> ", E = " <> sfE[E] <> ")", Abs[th] <= E];
      chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the enclosure resolves the first correction, E_b(t) < |c_b(t)|/10", E < cabs/10];
      If[! MissingQ[e1f] && e1f =!= $Failed,
       chk["C2 " <> tag <> " t = " <> ToString[t] <> ": the file's ell1 equals the corner table's ell1 (1e-40)", Abs[e1f - e1] < 10^-40]];
      (* ---- controls ---- *)
      Module[{thNoC, cWrong, thWrong, lamWrong, thLam},
       thNoC = thetaOf[u, p, t, P2, 0];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": without c_b the value falls outside the enclosure", Abs[thNoC] > E];
       cWrong = Switch[p, "C-", -Global`r (2 Qv[2] + Qv[4] + Qv[8]), "C+", Global`r (2 Qv[2] + Qv[4] + Qv[8]), "E2&E1", -Qv[1]/2 - Qv[2], "p1", -Qv[1],
         "E4&E5", -2 Qv[4] - Qv[5], "E5&E6", -Qv[5] - 2 Qv[6]/3, "E6&E7", -Qv[6] - 3 Qv[7]/4, "p7", -Qv[7], "p8", -Qv[8]];
       thWrong = thetaOf[u, p, t, P2, cWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with a wrong coefficient in c_b (" <> ToString[InputForm[cWrong]] <> ") it falls outside", Abs[thWrong] > E];
       lamWrong = Switch[c["model"], "A1", 4/27, "A2", -1/4, "A3", 27/256, "A4", -256/3125, "C", If[p === "C-", (1 + Global`r)^2, (1 - Global`r)^2]];
       thLam = thetaOf[u, p, t, P2, Automatic, lamWrong];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": with the critical value of the wrong model (" <> ToString[InputForm[lamWrong]] <> ") it falls outside", Abs[thLam] > E];
       ctrl["C3 " <> tag <> " t = " <> ToString[t] <> ": the lift N_b + 1 falls outside (|ell_cont - ell1 - 2 pi i (N_b + 1)| > E_b)", Abs[ellC - e1 - 2 Pi I (liftN[p] + 1)] > E]]],
    {t, tUse}]], {a, encList}];
(* the C pair swapped: every C- file against every C+ file *)
Do[If[am["cornerKey"] === "C-" && ap["cornerKey"] === "C+",
   Do[If[t >= Max[am["t0"], ap["t0"]],
     ctrl["C3 t = " <> ToString[t] <> ": the C pair swapped (u_{C+} against " <> am["tag"] <> ", u_{C-} against " <> ap["tag"] <> ") falls outside",
      Abs[thetaOf[truth[t]["C+"], "C-", t, P2]] > EofT[am, t] && Abs[thetaOf[truth[t]["C-"], "C+", t, P2]] > EofT[ap, t]]], {t, tList}]], {am, encList}, {ap, encList}];

section["C4  table: |theta_b| against E_b(t)"];
Print["  file                                   t    |theta_b|      E_b(t)        |theta|/E_b    |c_b(t)|       lift N (continued log; should be an integer)"];
Do[Print["  ", StringPadRight[r[[1]], 38], StringPadLeft[ToString[r[[2]]], 3], "   ", StringPadRight[sfE[r[[3]]], 15], StringPadRight[sfE[r[[4]]], 14], StringPadRight[sfE[r[[3]]/r[[4]]], 15],
   StringPadRight[sfE[r[[5]]], 15], N[Chop[r[[6]], 10^-12], 12]], {r, rows}];
Do[Module[{sel = Select[rows, #[[1]] == tg &]}, If[sel =!= {}, Print["  ", StringPadRight[tg, 38], " max |theta|/E_b over t = ", sel[[All, 2]], ": ", sfE[Max[sel[[All, 3]]/sel[[All, 4]]]]]]], {tg, Union[rows[[All, 1]]]}];
Print["  bounds files compared: ", Length[encList], ";  corners covered: ", Union[#["cornerKey"] & /@ encList], " of 9"];
summaryExit[];
