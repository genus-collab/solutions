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
(* steps156-b.wls -- agent c1-pre (lr8c1), stage C1 (E8 large radius): Step 5, the separation of the sets D_b(t) of labels on DIFFERENT levels,
   for all t >= t0, in EXACT RATIONAL arithmetic.  Writes data/e8-steps156.m.  The E8 port of E7's steps156-b.wls.
   Notation: s = e^{-t/2}; ell1_p(t) = L_p t + i pi phaseOverPi_p + log lambda*_can,p + Log(1 + c_p(t)); D_p(t) = exp(ell1_p(t) + closed disc(0, E_p(t))).
   Re ell1_p(t) = L_p t + l_p + v_p(t) + Re Log(1 + c_p(t)),  l_p := log|lambda*_p|_{r=0} (C: 0, A1: -log 4, A2: -log(27/4), A3: -log(256/27),
   A4: -log(3125/256)),  v_p(t) := 2 log|1 -+ r| at C-+ (|v_p| <= 2 s/(1 - s)), 0 otherwise.
   Bounds (for every t >= t0, s = e^{-t/2} <= s0, s0 a certified rational >= e^{-t0/2}):
     |c_p(t)| <= cbar_p(s) := sum |coef| s^(order)  (|Q_k| = s^(2 dd_k), |r| = s; non-negative coefficients, so increasing in s);
     |Log(1 + z)| <= |z|/(1 - |z|) for |z| < 1 (principal branch; series);  delta_p(s) := cbar_p(s)/(1 - cbar_p(s)) [+ 2 s/(1 - s) at C-+].
   For L_a < L_b:  Re ell1_b - Re ell1_a >= (L_b - L_a) t - |l_b - l_a| - delta_a(s) - delta_b(s) >= m_ab := (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0),
     U_ab a certified rational upper bound of |l_b - l_a| = |log y_ab| (y_ab rational): x = U_ab satisfies sum_{k<=60} x^k/k! > max(y, 1/y).
   Points of D_p(t) have log-modulus in [Re ell1_p - E_p(t), Re ell1_p + E_p(t)]; hence D_a(t), D_b(t) are disjoint for all t >= t0 if
     Ebar_a + Ebar_b < m_ab,  Ebar_p := Epoly_p(s0) >= sup_{t >= t0} E_p(t)  (E_p a polynomial in s with non-negative coefficients).
   Proved here for t0 = 5 under the hypothesis Ebar_p <= 1/100 for every corner, and for the fall-back times t0 = 21/4, 11/2, 23/4, 6.
   The C pair (C-, C+: the same level 199) is NOT treated here (c1-node).  The margin computation marginsFor is in c1pre8-lib.wl.
   Controls: an s0 below e^{-t0/2}; a log bound below the logarithm; a wrong (equal) level; t0 = 1; the bound |Log(1 + z)| <= |z|/(1 - |z|) on a
   value where the weaker |z| would be too small. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre8-lib.wl"];
Print["steps156-b.wls   ", DateString[], "   ", $Version];
sS = Global`s;
t0List = {5, 21/4, 11/2, 23/4, 6};

section["B0  the corner data used"];
chk["B0: |lambda*_p| at r = 0 as stored: (1 -+ r)^2 -> 1, |-1/4|, 4/27, |-27/256|, 256/3125", AllTrue[cornerNames, Abs[cor[#]["lambdaStar"] /. Global`r -> 0] == absLam[#] &]];
chk["B0: Re log lambda*_can,p = log|lambda*_p| (r = 0): the canonical logs are i pi - log 4 (A1), log(4/27) (A2), i pi - log(256/27) (A3), log(256/3125) (A4), 2 Log(1 -+ r) (C)",
  AllTrue[cornerNames, Module[{L = cor[#]["logLambdaStarCanonical"] /. Global`r -> 0}, Simplify[ComplexExpand[Re[L]] - Log[absLam[#]]] === 0] &]];
Do[Print["  ", StringPadRight[p, 6], " label ", StringPadRight[labelOf[p], 4], " level ", levTab[p], "   |lambda*| = ", StringPadRight[ToString[absLam[p], InputForm], 9],
   "   c_p = ", StringPadRight[ToString[InputForm[cor[p]["c"]]], 32], "   cbar_p(s) = ", InputForm[cbarTab[p]]], {p, cornerNames}];
chk["B0: every cbar_p is a polynomial in s with non-negative rational coefficients and no constant term (so cbar_p is increasing on s > 0 and cbar_p(0) = 0)",
  AllTrue[cornerNames, PolynomialQ[cbarTab[#], sS] && AllTrue[CoefficientList[cbarTab[#], sS], (# >= 0 && Element[#, Rationals]) &] && (cbarTab[#] /. sS -> 0) == 0 &]];
chk["B0: cbar_p as expected from |Q_k| = s^(2 dd_k), |r| = s: C-+ s^3 + s^5 + s^7, E2&E1 2 s^2 + s^4/2, p1 3 s^4/2, E4&E5 s^2/2 + 2 s^4, E5&E6 13 s^2/6, E6&E7 25 s^2/12, p7 5 s^2/4, p8 2 s^6",
  Expand[Values[cbarTab] - {sS^3 + sS^5 + sS^7, sS^3 + sS^5 + sS^7, 2 sS^2 + sS^4/2, 3 sS^4/2, sS^2/2 + 2 sS^4, 13 sS^2/6, 25 sS^2/12, 5 sS^2/4, 2 sS^6}] === ConstantArray[0, 9]];
chk["B0: the level table is (C-, C+, E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8) -> (199, 199, 200, 204, 201, 203, 206, 210, 202)", Values[levTab] == {199, 199, 200, 204, 201, 203, 206, 210, 202}];
Module[{z = 3/10},
  (* the Log bound used: |Log(1 + z)| <= sum_k |z|^k/k <= |z|/(1 - |z|); a numerical illustration (not a proof step) that the weaker |z| alone would not bound it *)
  chk["B0: |Log(1 + z)| <= sum_{k>=1} |z|^k/k <= |z|/(1 - |z|) for |z| < 1 (termwise, 1/k <= 1; the series of the principal Log converges for |z| < 1) -- the bound is stated, here its two ends at z = -3/10 (exact)",
   -Log[1 - z] < z/(1 - z) && (z/(1 - z) == Sum[z^k, {k, 1, Infinity}])];
  ctrl["B0: the bound |Log(1 + z)| <= |z| alone is FALSE at z = -3/10 (|log(7/10)| = 0.3567 > 3/10): the factor 1/(1 - |z|) is needed", ! (-Log[1 - z] <= z)]];

res = <||>;
Do[Module[{r = marginsFor[t0, levTab, chk], pmin, gap1},
   res[t0] = r;
   section["B2  t0 = " <> ToString[t0, InputForm] <> ": the margins m_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0)"];
   Print["  s0 = ", r["s0"], ";  delta_p(s0): ", Table[p -> N[r["delta"][p], 6], {p, cornerNames}]];
   Print["  pair (lower level -> higher level)             L_a  L_b   y = |lam*_b/lam*_a|   U_ab (>= |log y|)   margin m_ab (rounded down)"];
   Do[Print["  ", StringPadRight[pr["a"] <> " (" <> pr["labelA"] <> ") -> " <> pr["b"] <> " (" <> pr["labelB"] <> ")", 42], pr["La"], "  ", pr["Lb"], "   ", StringPadRight[ToString[InputForm[pr["y"]]], 20],
     StringPadRight[ToString[N[pr["U"], 8]], 20], N[Floor[pr["margin"] 10^6]/10^6, 9]], {pr, SortBy[r["pairs"], #["margin"] &]}];
   pmin = First[MinimalBy[r["pairs"], #["margin"] &]];
   gap1 = Select[r["pairs"], #["Lb"] - #["La"] == 1 &];
   Print["  the gap-1 pairs (five level pairs, six corner pairs):"];
   Do[Print["     ", pr["a"], " (", pr["La"], ") - ", pr["b"], " (", pr["Lb"], "):  margin = ", N[Floor[pr["margin"] 10^8]/10^8, 10], "  = ", pr["Lb"] - pr["La"], " x t0 - ", N[pr["U"], 8], " - ",
     N[pr["deltaA"], 6], " - ", N[pr["deltaB"], 6]], {pr, SortBy[gap1, {#["La"], #["a"]} &]}];
   Print["  smallest margin: ", N[pmin["margin"], 10], " for ", pmin["a"], " -> ", pmin["b"], ";  so the separation holds whenever Ebar_a + Ebar_b < m_ab, in particular for Ebar_p < ", N[pmin["margin"]/2, 8], " for all p"];
   chk["B2 t0 = " <> ToString[t0, InputForm] <> ": there are exactly six corner pairs on adjacent levels (gap 1): C-/E2&E1, C+/E2&E1, E2&E1/E4&E5, E4&E5/p8, p8/E5&E6, E5&E6/p1",
    Sort[Sort[{#["a"], #["b"]}] & /@ gap1] === Sort[Sort /@ {{"C-", "E2&E1"}, {"C+", "E2&E1"}, {"E2&E1", "E4&E5"}, {"E4&E5", "p8"}, {"p8", "E5&E6"}, {"E5&E6", "p1"}}]];
   chk["B2 t0 = " <> ToString[t0, InputForm] <> ": every margin m_ab exceeds 2/100: under the hypothesis Ebar_p <= 1/100 for every corner, the sets D_a(t), D_b(t) of labels on different levels are disjoint for ALL t >= t0",
    AllTrue[r["pairs"], #["margin"] > 2/100 &]];
   chk["B2 t0 = " <> ToString[t0, InputForm] <> ": the margins are exact rationals (no floating point entered a decision)", AllTrue[r["pairs"], Head[#["margin"]] === Rational || IntegerQ[#["margin"]] &]]],
  {t0, t0List}];

section["B3  controls (each must FAIL the corresponding certified check)"];
Module[{t0 = 5, sBad},
  sBad = Floor[N[Exp[-t0/2], 30] 10^6]/10^6;                     (* just below e^{-5/2} *)
  ctrl["B3: s0 = " <> ToString[sBad, InputForm] <> " (below e^{-5/2}) fails the certificate sum (5/2)^k/k! > 1/s0", ! (expLower[t0/2] > 1/sBad)]];
Module[{y = 3125/256, xBad},
  xBad = Floor[N[Log[y], 30] 10^6]/10^6;                           (* just below log(3125/256) *)
  ctrl["B3: the bound x = " <> ToString[N[xBad, 8]] <> " < log(3125/256) fails the certificate sum x^k/k! > 3125/256", ! (expLower[xBad] > y)]];
Module[{levBad = levTab, r},
  levBad["E4&E5"] = 200;                                          (* wrong: E4&E5 on the level of E2&E1 *)
  r = Quiet[marginsFor[5, levBad, (TrueQ[#2] &)]];
  ctrl["B3: with the wrong level 200 for E4&E5 (= the level of E2&E1) the margin of the pair E2&E1, E4&E5 is negative and the separation check fails",
   ! AllTrue[r["pairs"], #["margin"] > 2/100 &] && AnyTrue[r["pairs"], Sort[{#["a"], #["b"]}] === Sort[{"E2&E1", "E4&E5"}] && #["margin"] < 0 &]]];
Module[{r = Quiet[marginsFor[1, levTab, (TrueQ[#2] &)]]},
  ctrl["B3: at t0 = 1 some margin is <= 2/100 (the check is not vacuous: the gap of one level must beat log 4 + ...)", ! AllTrue[r["pairs"], #["margin"] > 2/100 &]];
  Print["  at t0 = 1 the smallest margin is ", N[Min[#["margin"] & /@ r["pairs"]], 6]]];
Module[{r = Quiet[marginsFor[3/2, levTab, (TrueQ[#2] &)]], bad},
  bad = Select[r["pairs"], #["margin"] <= 2/100 &];
  Print["  at t0 = 3/2 the failing pairs: ", {#["a"], #["b"], N[#["margin"], 5]} & /@ bad]];

section["B4  Step 6 constant and the hypothesis"];
chk["B4: under Ebar_p <= 1/100: E_p(t) <= 1/100 < 3 < pi for t >= t0 (pi > 3: the regular hexagon inscribed in the unit circle has perimeter 6 < 2 pi), so |Log rho_p| < pi and Log rho_p is continuous", 1/100 < 3];

section["B5  write data/e8-steps156.m"];
Module[{r5 = res[5], sepCheck, file = c1Dir <> "data/e8-steps156.m", alt, gap1Tab},
  sepCheck = With[{pl = r5["pairs"]}, Function[{ebar}, Module[{bad = Select[pl, (ebar[#["a"]] + ebar[#["b"]] >= #["margin"]) &]},
       <|"ok" -> (bad === {}), "failing" -> ({#["a"], #["b"], #["margin"], ebar[#["a"]] + ebar[#["b"]]} & /@ bad)|>]]];
  alt = Association[Table[t0 -> <|"t0" -> t0, "s0" -> res[t0]["s0"], "delta" -> res[t0]["delta"], "pairs" -> res[t0]["pairs"], "minMargin" -> Min[#["margin"] & /@ res[t0]["pairs"]]|>, {t0, Rest[t0List]}]];
  gap1Tab = KeyTake[#, {"a", "b", "La", "Lb", "y", "U", "deltaA", "deltaB", "margin"}] & /@ Select[r5["pairs"], #["Lb"] - #["La"] == 1 &];
  Global`pkgPut[<|"note" -> "agent c1-pre (lr8c1, E8 large radius, stage C1, steps156-b.wls, 15 Oct 2026): Step 5 of the E8 analogue of lem:E6Iencl, the separation of the sets D_p(t) = exp(ell1_p(t) + closed disc(0, E_p(t))) for corners p on DIFFERENT levels, for all t >= t0. " <>
       "For corners a, b with L_a < L_b and every t >= t0: min log|D_b(t)| - max log|D_a(t)| >= margin_ab - Ebar_a - Ebar_b, where margin_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0) (exact rational), " <>
       "U_ab >= |log|lambda*_b/lambda*_a|| (r = 0) certified by a partial sum of the exponential series, delta_p(s0) = cbar_p(s0)/(1 - cbar_p(s0)) (+ 2 s0/(1 - s0) at C-+) bounds |Re Log(1 + c_p)| (+ |2 log|1 -+ r||), " <>
       "cbar_p(s) = the majorant of c_p with |Q_k| = s^(2 dd_k), |r| = s, and Ebar_p := Epoly_p(s0) >= sup_{t >= t0} E_p(t) (E_p a polynomial in s = e^{-t/2} with non-negative coefficients, s0 >= e^{-t0/2} certified). " <>
       "CONDITION: Ebar_a + Ebar_b < margin_ab for all 35 pairs; it HOLDS under the hypothesis Ebar_p <= 1/100 (smallest margin 3.42 at t0 = 5, the C-+ / E2&E1 pairs). The C pair (C-, C+: labels 6, 1, same level 199) is the node agent's and is NOT covered. " <>
       "sepCheck[ebar] (ebar: Association corner -> rational upper bound of sup_{t>=t0} E_p(t), evaluated at any certified s0' >= e^{-t0/2}) returns ok and the failing pairs (t0 = 5). For t0 = 21/4, 11/2, 23/4, 6 see t0Alt; for other t0 use marginsFor of c1pre8-lib.wl.",
     "t0" -> 5, "s0" -> r5["s0"], "s0Certificate" -> "sum_{k=0}^{60} (t0/2)^k/k! > 1/s0 (exact rationals)",
     "corners" -> cornerNames, "label" -> labelOf, "level" -> levTab, "absLamStar" -> absLam,
     "cbar" -> cbarTab, "deltaFormula" -> "delta_p(s) = cbar_p(s)/(1 - cbar_p(s)) + (2 s/(1 - s) at C-, C+)",
     "delta" -> r5["delta"], "pairs" -> r5["pairs"], "minMargin" -> Min[#["margin"] & /@ r5["pairs"]], "gap1Pairs" -> gap1Tab,
     "condition" -> "for every pair {a, b} on different levels: Ebar_a + Ebar_b < margin_ab", "hypothesis" -> "Ebar_p <= 1/100 for every corner p", "holdsUnderHypothesis" -> AllTrue[r5["pairs"], #["margin"] > 2/100 &],
     "sepCheck" -> sepCheck, "t0Alt" -> alt,
     "cPair" -> "NOT covered here: the two C sets on level 199 (labels 6 = C-, 1 = C+) must be separated by the node agent (c1-node)",
     "step5" -> "If each D_p(t) contains a root of D(.; t) (Steps 3-4 via Step 1), the nine sets are pairwise disjoint (this file for the 35 pairs on different levels + the node agent's C pair), deg_Lambda D <= 9 and D(0; t) = Delta(X(t)) != 0, then each D_p(t) contains exactly one root, it is simple, these are all the roots, deg D = 9, and D(Lambda; t) = a_9 prod_p (Lambda - u_p(t)) (a_9 = -337500; the value is not used).",
     "step1" -> "Step 1 (exact reduction, E8). For t > 0, X = X(t): let (a1, a2, b1, b2, b3, b4, g, w3), w3 != 0, solve the base system (a1, a2, b4, b3, b2, b1, g) = (sigma_1, sigma_2, sigma_4, .., sigma_8) - (R_1, R_2, R_4, .., R_8)(a1, a2, b1, .., b4, g, w3) " <>
       "(R_i of agent lr, P/work/route2e8/s0/lr/data/e8-levi-i.m; sigma_i = S_i(Q, 1)); let (e1, e2, e3), (f1, .., f5), (g1, g2) be the roots, in any order, of mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3, " <>
       "mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3, mu^2 - g mu + Q8 w3; put w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3 f4/(Q7^3 Q6^2 Q5), w5 = f1 f2 f3/(Q7^2 Q6), w6 = f1 f2/Q7, w7 = f1, w8 = g1, " <>
       "and let X' be the torus point with e^{<omega_j, X' - X>} = w_j. Then X' lies in the fibre of u over u(X) - Lambda e_3 with Lambda = e^{<omega_3, X>} (sigma_3 - S_3(Q, w)), and = e^{<omega_3, X>} (sigma_3 - w3 - R_3) GIVEN the Levi identity S_3 = w3 + R_3 (OPEN: Stanage task levi-S3); " <>
       "D(Lambda; t) = Delta(X'); e^{<alpha_j, X'>} = e1/e2, e2/e3, e3 f5 g2/(Q1 ... Q8 w3), f4/f5, f3/f4, f2/f3, f1/f2, g1/g2 (j = 1..8). A multiple root of an arm polynomial, or the node condition e3 f5 g2 = Q1 ... Q8 w3 (equivalently w3^2 = Q3 w2 w4 w8), " <>
       "puts X' on a reflection wall, so Lambda is a root of D(.; t) (lem:E8Icover (a), PL-E8-notes.txt Lemma 1.4). Conversely every point of the fibre arises in this way. Machine-verified identities: steps156-a.wls A1-A4; S_i = s_i + R_i for i != 3: LR8/a1 (bound by sha256 in steps156-a A2); hand: Lemma 0 (characters vs orbit sums).",
     "polynomialD" -> "D(Lambda; t) := Disc(u(X(t)) - Lambda e_3), u the fundamental characters, Disc in Z[y_1..y_8] with Disc(u) = Delta = prod over the 240 roots (1 - e^beta). deg_Lambda D <= 9 and the Lambda^9 coefficient is the constant coefficient c_9 of y_3^9 in Disc (hand: n . omega <= 2 rho and (2 rho)_3 = 270, (omega_i)_3 = 10, 20, 30, 24, 18, 12, 6, 15); " <>
       "c_9 = a_9 = -337500 (exact coefficient file sha256 6d98e6c6..., crt.log:34; also -1/prod_p lambda*_p once C1 holds); D(0; t) = Delta(X(t)) != 0 for t != 0 (<beta, d> >= 1 for beta > 0); the certificate's a_m(t) = sum_{|k| <= K_m} B_{m,k} e^{k t}, K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0) (F's e8-def.wl eb9175cb; balls 28904148 enclose the exact file).",
     "step6" -> "Step 6 (continuity and lifts, by hand). Given (a) for t >= t0 and E_p(t0) < pi: the coefficients of D are continuous in t with a_9 != 0 constant, the root u_p(t1) is simple, and the sets D_c(t) move continuously (Hausdorff) and stay disjoint, so by Rouche the root in D_p(t) is continuous. " <>
       "exp(ell1_p) = kappa_p lambda*_p (1 + c_p) exactly, so u_p = exp(ell1_p + zeta) with |zeta| <= E_p(t) < pi and Log rho_p = zeta; for a continuous logarithm ell_p of u_p, (ell_p - ell1_p - Log rho_p)/(2 pi i) is a continuous integer-valued function on [t0, infinity), hence a constant N_p, and theta_p := Log rho_p satisfies |theta_p(t)| <= E_p(t) <= E_p(t0).",
     "scripts" -> {"steps156-a.wls (exact identities: frame monomials, Vieta, degree of D, a_9, conventions; the Levi identities i != 3 bound by sha256)", "steps156-b.wls (this file: the margins)",
       "c1pre8-lib.wl (marginsFor)", "steps156-d.wls (the exact assembly from the corner agents' files)", "steps156-c.wls (numerical sanity, not a proof)"}|>, file];
  Print["  wrote ", file, "   sha256 ", sha[file]];
  chk["B5: data/e8-steps156.m re-reads, and its sepCheck accepts Ebar_p = 1/100 for all p and rejects Ebar_p = 2 for the corners of the smallest margin",
   Module[{d = Global`pkgGet[file], e1, e2, pm},
    e1 = AssociationThread[cornerNames, ConstantArray[1/100, 9]];
    pm = First[MinimalBy[d["pairs"], #["margin"] &]];
    e2 = ReplacePart[e1, {Key[pm["a"]] -> 2, Key[pm["b"]] -> 2}];
    d["sepCheck"][e1]["ok"] === True && d["sepCheck"][e2]["ok"] === False && Length[d["pairs"]] == 35]]];
summaryExit[];
