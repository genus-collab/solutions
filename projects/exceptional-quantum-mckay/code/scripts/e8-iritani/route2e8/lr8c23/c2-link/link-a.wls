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
(* link-a.wls -- agent c2-link (E8 large radius, stage C2, workflow 3 = lr8c23, 15 Oct 2026): THE CERTIFICATE OF THE LINK.
   The E8 analogue of lem:E6Iencl (c) and of E6's asym-match.wl (decision D-8: a SEPARATE script on the certificate's balls, as E7's
   c2-link, not an assembler link block): the link of the C1 enclosures (LR8C1, post-s3/bind/asm/out/e8-enclosures-t5.m, the C1 file of
   record) with the validated-tracker certificate (cluster/e8-track-final/e8-track-survey, VERDICT CERTIFIED (0, 6]) at t1 = 5, with checks
   at 21/4, 11/2, 23/4, 6; the reconciliation of the lifts N_b with LR8C1/v-kraw2's principal-log lifts.
   Mirrors E7C3/c2-link/link-a.wls (aad86d07...); every E8 change is in the data (nine labels, the E8 files and hashes) or marked "e8".
   Reads the project by absolute path (read only); writes only data/link.m in its own folder.
   Sections:
     A0  inputs: the certificate's ANCHOR (sha256 of CODE-SHA256SUMS.txt) and its 33 pinned files; VERDICT, assembly.m (read as DATA with
         the assembler's own reader), start.m, start-theory.m, the job results fx-13 .. fx-17 (hashes = assembly.m's record), the defdata
         labels, the coefficient files, the C1 file of record, LR8/a1's corner table; the pinned vt-arith.wl is loaded from a byte-identical copy;
     A0b the certificate's boundary lemma H1 re-checked at t = 5, 21/4, 11/2, 23/4 (fx-13 end / fx-14 start, ...);
     A1  ball enclosures of ell1_b(t) at t = 5, 21/4, 11/2, 23/4, 6, twice (the C1 file's Function, and its components), consistent;
     A2  exact bounds of E_b(t);
     A3  THE LINK AT t1 = 5 (the PROOF conditions others and lift, and the consistency conditions own and inside) on fx-14's startBalls;
         the same proof again on fx-13's endBalls (a second certified enclosure of ell^trk_b(5));
     A4  the same at 21/4, 11/2, 23/4 (end and start balls) and 6 (fx-17 end): checks;
     A5  the positions: ell1_b + 2 pi i N_b = L t + l_p + i pi y_b + psi_b (exact identity), the y_b, the pairs with equal y mod 2, the closest pairs;
     A6  the certified order by modulus of the tracker balls at every ball set (= C1's order); the far-end label;
     A7  the reconciliation with LR8C1/v-kraw2's principal-log lifts N^pr_b (at the ball sets of t = 5, 21/4, 11/2, 6, and for every t >= 5);
     A8  controls (each must be refused);
     A9  data/link.m.
   Exact rational / outward-rounded ball arithmetic (the pinned vt-arith.wl) in every decision; floating point only for printing.     *)
t00 = AbsoluteTime[];
here = DirectoryName[First[$ScriptCommandLine]];
proj = Global`pkgVProj;
cert = proj <> "/cluster/e8-track-final/e8-track-survey";
trkDir = cert <> "/work/route2e8/cert8/tracker";
c1file = proj <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m";
c1compact = proj <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m";
lr8corners = proj <> "/work/route2e8/lr8/a1/e8-corners.m";
krawSq = proj <> "/work/route2e8/lr8c1/v-kraw/data/kraw-squares.m";
kraw2 = proj <> "/work/route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m";
crtLog = proj <> "/cluster/e8-run1/e8-coef/logs/crt.log";
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
npass = 0; nfail = 0; nctl = 0; nctlOK = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, accepted_, info_: ""] := (nctl++; If[! TrueQ[accepted], nctlOK++; Print["PASS  CONTROL refused: ", name, "  ", info],
     nfail++; Print["FAIL  CONTROL NOT refused: ", name, "  ", info]]);
stop[why_] := (Print["STOP  ", why]; Print["SOME CHECKS FAILED"]; Exit[1]);

(* ===================================== A0 inputs ===================================== *)
Print["=== A0 inputs ==="];
pinAnchor = "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557";
pinVTArith = "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086";
pinVTCore = "244e714fe8ea8af1e4c4462d5794e6bdd704f39b4d06c17cd1f4a0ec33911d1e";
pinDEF = "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938";
pinDefdata = "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0";
pinCoefBalls = "28904148a9ab99eb275b8da979e90cc535f95e17c3bbf702c2a4e0a3341d7738";
pinCoefExact = "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1";
pinJob = "e110bf2129d5d044eefd26a3d6106c168bcc2c5c8d3bc9df74c99f704e998eb3";
pinEventsE8 = "c8b90a13a00a5f60b70e8377f9be9ad3ab01508d5dece1b68b39763f9332b607";
pinAssembler = "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f";
pinGroup = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
pinAssembly = "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316";   (* results/jobs/assembly.m as read on 15 Oct 2026 *)
pinStart = "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240";
pinTheory = "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b";
pinC1 = "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d";
pinC1compact = "120d2e875323eeb9035d3cbdc3c3d5ba03edf321b32a76b819327764b1e82d62";
pinCorners = "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896";
pinKrawSq = "a8733d32fad15fc379bf34c3df2dad104dc2326b059cfc2059e8ee2d5794cfd3";
pinKraw2 = "73a73cb0f3a4974d1bb112aeca265f962a2af6f25588858aad2efb002a2a2483";
pinCrtLog = "f4720a28268058384973e913015bc639677e55885ecdb47a13ac0ddd5d18a5e0";
chk["A0 the copy lib/vt-arith.wl is the pinned vt-arith.wl of the certified run (sha256 06132762...), and so is the certificate's file",
  sha[here <> "lib/vt-arith.wl"] === pinVTArith && sha[trkDir <> "/vt-arith.wl"] === pinVTArith] || stop["vt-arith"];
Global`pkgGet[here <> "lib/vt-arith.wl"];
Global`pkgGet[here <> "lib/link8-lib.wl"];
VTArith`$VTBits = 400;
(* THE ANCHOR first: the list of pinned files is the reviewed one, then every file on it *)
chk["A0 ANCHOR: CODE-SHA256SUMS.txt of the certificate has sha256 0e43a0cc... (the reviewed list, S2.11)", sha[cert <> "/CODE-SHA256SUMS.txt"] === pinAnchor] || stop["anchor"];
sumsLines = Select[StringSplit[Global`pkgImport[cert <> "/CODE-SHA256SUMS.txt", "Text"], "\n"], StringLength[StringTrim[#]] > 0 &];
sums = Map[Module[{p = StringSplit[StringTrim[#], " "]}, {p[[1]], StringReplace[p[[2]], StartOfString ~~ "*./" -> ""]}] &, sumsLines];
sumsBad = Select[sums, sha[cert <> "/" <> #[[2]]] =!= #[[1]] &];
chk["A0 CODE-SHA256SUMS.txt: all " <> ToString[Length[sums]] <> " pinned files have their listed sha256 (33 expected)", Length[sums] == 33 && sumsBad === {}, ToString[sumsBad]] || stop["pinned files"];
pinOf[path_] := SelectFirst[sums, #[[2]] === path &, {None}][[1]];
tp = "work/route2e8/cert8/tracker/";
chk["A0 the pinned list holds vt-arith 06132762, vt-core 244e714f, e8-def eb9175cb, defdata cf25a987, balls 28904148, exact 6d98e6c6, vtrack-job e110bf21, vt-events-e8 c8b90a13, vtrack-assemble 9f008af4, group data 4a106673",
  pinOf[tp <> "vt-arith.wl"] === pinVTArith && pinOf[tp <> "vt-core.wl"] === pinVTCore && pinOf[tp <> "e8-def.wl"] === pinDEF && pinOf[tp <> "data/e8-defdata.m"] === pinDefdata &&
   pinOf[tp <> "data/e8-coef.m"] === pinCoefBalls && pinOf["work/route2e8/cert8/data/e8-coef.m"] === pinCoefExact && pinOf[tp <> "vtrack-job.wls"] === pinJob &&
   pinOf[tp <> "vt-events-e8.wl"] === pinEventsE8 && pinOf[tp <> "vtrack-assemble.wls"] === pinAssembler && pinOf[tp <> "data/e8-group-data.m"] === pinGroup];
verdict = Global`pkgImport[cert <> "/results/VERDICT.txt", "Text"];
chk["A0 results/VERDICT.txt reads 'VERDICT: CERTIFIED (0, 6] -- assembly.m certified -> True', names the anchor 0e43a0cc... = ANCHOR and all 24 task logs",
  StringStartsQ[verdict, "VERDICT: CERTIFIED (0, 6] -- assembly.m certified -> True"] && StringContainsQ[verdict, "anchor: CODE-SHA256SUMS.txt sha256 " <> pinAnchor <> " = ANCHOR"] &&
   StringContainsQ[verdict, "24 task logs RESULT CERTIFIED (all 24 tasks of tasks.tsv)"] && StringContainsQ[verdict, "code: 33 pinned files match"]];
chk["A0 results/jobs/assembly.m has the sha256 recorded here (8451084f..., read 15 Oct 2026)", sha[cert <> "/results/jobs/assembly.m"] === pinAssembly] || stop["assembly.m"];
asm = lkSafeGet[cert <> "/results/jobs/assembly.m"];
chk["A0 assembly.m is plain DATA (the pinned assembler's reader: printable ASCII, System` data heads only) and an Association", AssociationQ[asm]] || stop["assembly.m not data"];
chk["A0 assembly.m: certified -> True, range {0, 6}, link None, checks {180, 0}, controls {54, 54}, partial/synthetic/testOnly False, version tracker-v3-e8",
  asm["certified"] === True && asm["range"] === {0, 6} && asm["link"] === None && asm["checks"] === {180, 0} && asm["controls"] === {54, 54} &&
   asm["partial"] === False && asm["synthetic"] === False && asm["testOnly"] === False && asm["version"] === "tracker-v3-e8", ToString[{asm["checks"], asm["controls"]}]];
manKeys = <|"vt-arith.wl" -> tp <> "vt-arith.wl", "vt-core.wl" -> tp <> "vt-core.wl", "vt-events.wl" -> tp <> "vt-events.wl", "vt-wall.wl" -> tp <> "vt-wall.wl",
   "DEF" -> tp <> "e8-def.wl", "vtrack-job.wls" -> tp <> "vtrack-job.wls", "vtrack-start.wls" -> tp <> "vtrack-start.wls", "e8-start-theory.wls" -> tp <> "e8-start-theory.wls",
   "coef" -> tp <> "data/e8-coef.m", "groupData" -> tp <> "data/e8-group-data.m", "trackEvents" -> tp <> "data/e8-defdata.m", "defdata" -> tp <> "data/e8-defdata.m",
   "vtrack-assemble.wls" -> tp <> "vtrack-assemble.wls", "vt-events-e8.wl" -> tp <> "vt-events-e8.wl"|>;
manOKasm[a_] := AssociationQ[a["manifest"]] && Sort[Keys[a["manifest"]]] === Sort[Keys[manKeys]] && AllTrue[Keys[manKeys], a["manifest"][#] === pinOf[manKeys[#]] &];
chk["A0 assembly.m manifest: its 14 keys are the pinned files (the certificate was produced by, and bound to, the reviewed files)", manOKasm[asm]];
pcs = asm["pieces"];
jobT = {{19/4, 5}, {5, 21/4}, {21/4, 11/2}, {11/2, 23/4}, {23/4, 6}}; jobNames = {"fx-13", "fx-14", "fx-15", "fx-16", "fx-17"};
chk["A0 assembly.m pieces tile (0, 6] exactly (25 pieces: start, 6 evolve, 18 fixed); [19/4, 5], [5, 21/4], [21/4, 11/2], [11/2, 23/4], [23/4, 6] are fixed pieces",
  Length[pcs] == 25 && pcs[[1]] === {0, 1/10000, "start"} && pcs[[-1, 2]] === 6 && AllTrue[Range[Length[pcs] - 1], pcs[[#, 2]] === pcs[[# + 1, 1]] &] &&
   SubsetQ[pcs, Map[Append[#, "fixed"] &, jobT]], ToString[Length[pcs]] <> " pieces"];
asmJobs = Association[Rule @@@ asm["inputs"]["jobs"]];
chk["A0 assembly.m records the inputs: start.m e3342697..., start-theory.m 1324c1e8..., and 24 job results",
  asm["inputs"]["start"] === pinStart && asm["inputs"]["theory"] === pinTheory && Length[asmJobs] == 24];
(* the branch convention of the continued logarithms: the start regime (0, R/2] (vtrack-start.wls): ell_b = log|Lambda0| + i pi sigma_b + Log(1 + R s V_b/Lambda0),
   i.e. principal as t -> 0+; its labels identified rigorously by the start theory (labelsOK) *)
startRes = lkSafeGet[cert <> "/results/start.m"]; startTh = lkSafeGet[cert <> "/results/start-theory.m"];
chk["A0 start.m and start-theory.m are the files recorded in assembly.m, plain data; start: ok, R = 1/5000, tEnd = 1/10000, straight strings, version tracker-v3-e8; theory: ok, labelsOK, checks {81, 0}, names start.m",
  sha[cert <> "/results/start.m"] === pinStart && sha[cert <> "/results/start-theory.m"] === pinTheory && AssociationQ[startRes] && AssociationQ[startTh] &&
   startRes["ok"] === True && startRes["R"] === 1/5000 && startRes["tEnd"] === 1/10000 && startRes["endBends"] === Table[{}, {9}] && startRes["version"] === "tracker-v3-e8" &&
   startTh["ok"] === True && startTh["labelsOK"] === True && startTh["checks"] === {81, 0} && startTh["startSha"] === pinStart];
sigmaStart = startRes["sigma"];
chk["A0 the start branches: sigma = (0, 1, -1, 0, 0, 1, 0, 0, -1) in tracker order (ell_b -> log 2 + i pi sigma_b as t -> 0+: principal; sigma = 0 over +2, +-1 over -2)",
  sigmaStart === {0, 1, -1, 0, 0, 1, 0, 0, -1}, ToString[sigmaStart]];
jobs = Association[Table[Module[{f = cert <> "/results/jobs/" <> jn <> "/result.m", j},
     chk["A0 " <> jn <> "/result.m: sha256 = the hash recorded in the certified assembly.m", KeyExistsQ[asmJobs, jn <> "/result.m"] && sha[f] === asmJobs[jn <> "/result.m"],
      StringTake[sha[f], 16]];
     j = lkSafeGet[f];
     chk["A0 " <> jn <> "/result.m is plain data (the assembler's reader) and an Association", AssociationQ[j]];
     jn -> j], {jn, jobNames}]];
jobKeys = {"vt-arith.wl", "vt-core.wl", "vt-events.wl", "vt-wall.wl", "DEF", "vtrack-job.wls", "coef", "defdata", "vt-events-e8.wl"};
manOKjob[j_] := AssociationQ[j["manifest"]] && Sort[Keys[j["manifest"]]] === Sort[jobKeys] && AllTrue[jobKeys, j["manifest"][#] === pinOf[manKeys[#]] &];
chainOK[j_] := Module[{sb = j["subs"]}, ListQ[sb] && sb =!= {} && sb[[1, "t"]] === j["T1"] && AllTrue[Range[Length[sb] - 1], sb[[#, "t"]] + sb[[#, "rho"]] === sb[[# + 1, "t"]] &] &&
    sb[[-1, "t"]] + sb[[-1, "rho"]] === j["T2"] && j["tReached"] === j["T2"]];
ballListQ[l_] := ListQ[l] && Length[l] == 9 && AllTrue[l, MatchQ[#, {c_, rr_} /; ExactNumberQ[c] && MatchQ[rr, _Integer | _Rational] && rr >= 0] &];
Do[Module[{jn = jobNames[[k]], j},
   j = jobs[jn];
   chk["A0 " <> jn <> ": status CERTIFIED, [T1, T2] = " <> ToString[InputForm[jobT[[k]]]] <> " = tReached, mode fixed, version tracker-v3-e8, no events, n = 60, bits = 400, no CONTROL option swapAt",
    j["status"] === "CERTIFIED" && {j["T1"], j["T2"]} === jobT[[k]] && j["tReached"] === j["T2"] && j["mode"] === "fixed" && j["version"] === "tracker-v3-e8" && j["events"] === {} &&
     j["params"]["n"] === 60 && j["params"]["bits"] === 400 && j["params"]["swapAt"] === None];
   chk["A0 " <> jn <> ": manifest = the pinned code and data (vt-arith, vt-core, vt-events, vt-wall, vtrack-job, DEF, balls, defdata, vt-events-e8)", manOKjob[j]];
   chk["A0 " <> jn <> ": the certified subintervals chain exactly from T1 to T2 (startBalls at T1, endBalls at T2)", chainOK[j], ToString[Length[j["subs"]]] <> " subintervals"];
   chk["A0 " <> jn <> ": startBalls and endBalls are 9 exact balls each", ballListQ[j["startBalls"]] && ballListQ[j["endBalls"]]]], {k, Length[jobNames]}];
defdataF = trkDir <> "/data/e8-defdata.m";
trk = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
defd = Global`pkgGet[defdataF];
chk["A0 the tracker labels (data/e8-defdata.m, sha256 cf25a987...) are {1, 2, 2', 3, 3', 4, 4', 5, 6}; deg 9; real classes (synthetic -> False)",
  sha[defdataF] === pinDefdata && defd["labels"] === trk && defd["deg"] === 9 && defd["synthetic"] === False];
coefBallsF = trkDir <> "/data/e8-coef.m";
coefB = Global`pkgGet[coefBallsF];
chk["A0 the coefficient balls (sha256 28904148...): deg 9, step 1, K = (1824, ..., 210, 0), B_9 = {{-337500, 0}}; they name the exact coefficient file (sourceHash 6d98e6c6...); the exact file has sha256 6d98e6c6...",
  sha[coefBallsF] === pinCoefBalls && coefB["deg"] === 9 && coefB["step"] === 1 && coefB["K"] === {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0} &&
   coefB["B"][[10]] === {{-337500, 0}} && coefB["sourceHash"] === pinCoefExact && sha[cert <> "/work/route2e8/cert8/data/e8-coef.m"] === pinCoefExact];
Clear[coefB];
chk["A0 the CRT log of the exact coefficients (cluster/e8-run1/e8-coef/logs/crt.log, sha256 f4720a28...): ALL CHECKS PASSED, 'PASS  (3) a_9 = -337500 exactly'",
  sha[crtLog] === pinCrtLog && Module[{tx = Global`pkgImport[crtLog, "Text"]}, StringContainsQ[tx, "PASS  (3) a_9 = -337500 exactly"] && StringContainsQ[tx, "\nALL CHECKS PASSED"]]];
chk["A0 the C1 file of record e8-enclosures-t5.m has sha256 6afcd0bb... (and the compact file 120d2e87..., bound, not used)", sha[c1file] === pinC1 && sha[c1compact] === pinC1compact] || stop["C1 file"];
enc = Global`pkgGet[c1file];
labs = enc["labels"];
corner = enc["cornerOfLabel"];
cornerClaim = <|"1" -> "C+", "2" -> "p7", "2'" -> "p1", "3" -> "E6&E7", "3'" -> "p8", "4" -> "E5&E6", "4'" -> "E2&E1", "5" -> "E4&E5", "6" -> "C-"|>;
chk["A0 C1 file: t0 = 5, s0 = 41043/500000, the nine labels, trackerOrder = the tracker labels, cornerOfLabel = the table of the task, status UNCONDITIONAL, S3 BOUND",
  enc["t0"] === 5 && enc["s0"] === 41043/500000 && Sort[labs] === Sort[trk] && enc["trackerOrder"] === trk && AllTrue[trk, corner[#] === cornerClaim[#] && enc["bounds"][#]["corner"] === cornerClaim[#] &] &&
   StringStartsQ[enc["statementStatus"], "UNCONDITIONAL"] && enc["S3"]["status"] === "BOUND"];
chk["A0 C1 file: the order by modulus 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2, the C-pair constant 98/25", enc["orderByModulus"] === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"} &&
  enc["step5"]["cPair"]["constant"] === 98/25];
Do[Module[{bd = enc["bounds"][lab], ep, cr},
   ep = bd["Epoly"]; cr = CoefficientRules[ep, {Global`s}];
   chk["A0 C1 " <> lab <> " (" <> corner[lab] <> "): Epoly is a nonzero polynomial in s with exact non-negative rational coefficients; ell1 is a Function",
    PolynomialQ[ep, Global`s] && Variables[ep] === {Global`s} && cr =!= {} && AllTrue[cr[[All, 2]], MatchQ[#, _Integer | _Rational] && # >= 0 &] &&
     Head[bd["ell1"]] === Function, ToString[Length[cr]] <> " terms, lowest exponent " <> ToString[Min[cr[[All, 1, 1]]]]]], {lab, trk}];
chk["A0 group data: marks (2,4,6,5,4,3,2,3) as in the pinned e8-group-data.m; d = (2,1,1,2,1,1,1,3) = the C1 convention",
  ("marks" /. Global`pkgGet[trkDir <> "/data/e8-group-data.m"]) === lkMarks && lkDD === {2, 1, 1, 2, 1, 1, 1, 3} &&
   StringContainsQ[enc["conventions"]["path"], "marks = (2,4,6,5,4,3,2,3)"] && StringContainsQ[enc["conventions"]["path"], "d_k = (2,1,1,2,1,1,1,3)"] &&
   StringContainsQ[enc["conventions"]["Q"], "e^{i pi marks_k/60} s^(2 d_k)"] && StringContainsQ[enc["conventions"]["r"], "e^{i pi/20} s"]];
chk["A0 LR8/a1/e8-corners.m has sha256 05571af1...", sha[lr8corners] === pinCorners];
cornTab = Global`pkgGet[lr8corners];
cors = cornTab["corners"];
Do[Module[{bd = enc["bounds"][lab], co = cors[corner[lab]]},
   chk["A0 C1 " <> lab <> " (" <> corner[lab] <> ") = LR8/a1 corner table: label, level, phaseOverPi, lambda*, log lambda*_can, c, g (exact)",
    co["label"] === lab && co["level"] === bd["level"] && co["phaseOverPi"] === bd["phaseOverPi"] && Expand[co["lambdaStar"] - bd["lamstar"]] === 0 &&
     Expand[co["logLambdaStarCanonical"] - bd["logLamStarCan"]] === 0 && Expand[co["c"] - bd["c"]] === 0 && co["g"] === bd["g"]]], {lab, trk}];

(* ===================================== A0b the boundary lemma H1 at 5, 21/4, 11/2, 23/4 ===================================== *)
Print["=== A0b the certificate's boundary lemma H1 re-checked (overlapping, label-disjoint balls) ==="];
bndList = {{5, "fx-13", "fx-14"}, {21/4, "fx-14", "fx-15"}, {11/2, "fx-15", "fx-16"}, {23/4, "fx-16", "fx-17"}};
Do[Module[{bnd = lkBoundary[jobs[b[[2]]]["endBalls"], jobs[b[[3]]]["startBalls"]]},
   chk["A0b boundary t = " <> ToString[InputForm[b[[1]]]] <> ": " <> b[[2]] <> " endBalls and " <> b[[3]] <> " startBalls overlap label by label (radii summing to < 1), exp of different labels' balls disjoint",
    bnd[[1]], If[bnd[[2]] === {}, "", "fails: " <> StringRiffle[bnd[[2]], ", "]]]], {b, bndList}];

(* ===================================== A1 ell1 balls ===================================== *)
Print["=== A1 ball enclosures of ell1_b(t) ==="];
times = {5, 21/4, 11/2, 23/4, 6};
ell1B = <||>; ell1C = <||>;
Do[ell1B[tt] = Association[Table[lab -> lkEll1Fun[enc["bounds"][lab], tt], {lab, trk}]];
  ell1C[tt] = Association[Table[lab -> lkEll1Comp[enc["bounds"][lab], tt], {lab, trk}]], {tt, times}];
chk["A1 the two enclosures of ell1_b(t) (the C1 Function; its components level, phase, log lambda*_can, c with Q_k, r) overlap, 45 cases",
  AllTrue[Flatten[Table[! VTArith`bDisjoint[ell1B[tt][lab], ell1C[tt][lab]], {tt, times}, {lab, trk}]], TrueQ]];
maxRad = Max[Flatten[Table[{ell1B[tt][lab][[2]], ell1C[tt][lab][[2]]}, {tt, times}, {lab, trk}]]];
chk["A1 every enclosure of ell1_b(t) has radius < 2^-300", maxRad < 2^-300, "max radius " <> lkSci[maxRad]];
Print["  ell1_b(5) (centres, 20 digits): ", Table[lab -> N[ell1B[5][lab][[1]], 20], {lab, trk}]];

(* ===================================== A2 E bounds ===================================== *)
Print["=== A2 exact bounds of E_b(t) ==="];
Eup = <||>; Elow = <||>;
Do[Module[{eb = Association[Table[lab -> lkEBounds[enc["bounds"][lab]["Epoly"], tt], {lab, trk}]]},
   Elow[tt] = Map[First, eb]; Eup[tt] = Map[Last, eb]], {tt, times}];
chk["A2 0 < Elow <= Eup at the five times (exact; E_b non-decreasing in s, e^{-t/2} enclosed by the certified exp series)",
  AllTrue[Flatten[Table[0 < Elow[tt][lab] <= Eup[tt][lab], {tt, times}, {lab, trk}]], TrueQ]];
chk["A2 consistency with C1: E_b(5) <= Et0 = E_b(s0), E_b(t) <= Et[t] = E_b(s0(t)) at 21/4, 11/2, 23/4, 6, E_b(5) < 10^-4",
  AllTrue[trk, Eup[5][#] <= enc["bounds"][#]["Et0"] && AllTrue[Rest[times], Function[tt, Eup[tt][#] <= enc["bounds"][#]["Et"][tt]]] && Eup[5][#] < 10^-4 &]];
Print["  E_b(5) <= ", Table[lab -> N[lkUp[Eup[5][lab], 6]], {lab, trk}]];
Print["  E_b(6) <= ", Table[lab -> N[lkUp[Eup[6][lab], 6]], {lab, trk}]];

(* ===================================== A3 the link at t1 = 5 ===================================== *)
Print["=== A3 THE LINK AT t1 = 5 (fx-14 startBalls; again on fx-13 endBalls) ==="];
Nclaim = <|"1" -> 0, "2" -> 8, "2'" -> 7, "3" -> 7, "3'" -> 7, "4" -> 8, "4'" -> 7, "5" -> 7, "6" -> 7|>;
Print["  N_b (claim, tracker order): ", Table[lab -> Nclaim[lab], {lab, trk}]];
t1 = 5;
Do[Module[{src = srcSpec, balls1, res},
   balls1 = jobs[src[[1]]][src[[2]]];
   res = lkLink[balls1, trk, trk, ell1B[t1], Eup[t1], Elow[t1], Nclaim];
   If[src === {"fx-14", "startBalls"}, res1 = res, res1b = res];
   Do[Module[{rw = res["rows"][[j]], lab = trk[[j]]},
     chk["A3 PROOF (others) t1 = 5 [" <> src[[1]] <> " " <> src[[2]] <> "], tracker label " <> lab <> ": the ball misses ell1_c + 2 pi i Z + D(0, E_c) for all 8 labels c != " <> lab <> " (real parts)",
      rw["others"], "min real gap >= " <> ToString[N[lkDown[rw["othersMargin"], 6]]] <> " (nearest " <> rw["nearest"] <> ")"];
     chk["A3 PROOF (lift)   t1 = 5 [" <> src[[1]] <> " " <> src[[2]] <> "], tracker label " <> lab <> ": |Im(z - z')| + rho + rho' + E < pi for the ball of ell1_" <> lab <> " + 2 pi i " <> ToString[Nclaim[lab]],
      rw["lift"], "margin >= " <> ToString[N[lkDown[rw["liftMargin"], 6]]]];
     chk["A3 CONSISTENCY (own, inside) t1 = 5 [" <> src[[1]] <> " " <> src[[2]] <> "], tracker label " <> lab <> ": the ball lies inside ell1_" <> lab <> "(5) + 2 pi i " <> ToString[Nclaim[lab]] <> " + D(0, E_" <> lab <> "(5))",
      rw["own"] && rw["inside"], "sup |theta|/E <= " <> ToString[N[lkUp[rw["thetaRatioUp"], 6]]] <> ", tracker radius " <> lkSci[rw["trkRadius"]] <> ", radius of the ell1 + 2 pi i N ball " <> lkSci[rw["ctrRadius"]]]],
    {j, 9}]], {srcSpec, {{"fx-14", "startBalls"}, {"fx-13", "endBalls"}}}];
chk["A3 the label map is a bijection of the nine tracker labels onto the nine corners", Sort[Map[cornerClaim, trk]] === Sort[Values[corner]] && Length[Union[Map[cornerClaim, trk]]] == 9];
proofAt5 = res1["proof"] && res1["consistent"] && res1b["proof"] && res1b["consistent"];
Print["  LINK AT t1 = 5: ", If[proofAt5, "the hypotheses of the link hold for all nine labels (and the consistency conditions), on both certified ball sets at t = 5", "NOT ESTABLISHED"]];

(* ===================================== A4 checks at the other times ===================================== *)
Print["=== A4 checks at 21/4, 11/2, 23/4 (end and start balls), 6 (fx-17 end) ==="];
ballSets = {{21/4, "fx-14", "endBalls"}, {21/4, "fx-15", "startBalls"}, {11/2, "fx-15", "endBalls"}, {11/2, "fx-16", "startBalls"},
   {23/4, "fx-16", "endBalls"}, {23/4, "fx-17", "startBalls"}, {6, "fx-17", "endBalls"}};
resAll = <|{5, "fx-14", "startBalls"} -> res1, {5, "fx-13", "endBalls"} -> res1b|>;
Do[Module[{tt = bs[[1]], bl = jobs[bs[[2]]][bs[[3]]], rs},
   rs = lkLink[bl, trk, trk, ell1B[tt], Eup[tt], Elow[tt], Nclaim];
   resAll[bs] = rs;
   Do[Module[{rw = rs["rows"][[j]]},
     chk["A4 t = " <> ToString[InputForm[tt]] <> " (" <> bs[[2]] <> " " <> bs[[3]] <> "), label " <> trk[[j]] <> ": others, lift, own, inside",
      rw["others"] && rw["lift"] && rw["own"] && rw["inside"],
      "real gap >= " <> ToString[N[lkDown[rw["othersMargin"], 4]]] <> ", lift margin >= " <> ToString[N[lkDown[rw["liftMargin"], 4]]] <>
       ", |theta|/E <= " <> ToString[N[lkUp[rw["thetaRatioUp"], 6]]]]], {j, 9}]], {bs, ballSets}];
Print["  sup |theta_b|/E_b (upper bounds) by ball set:"];
Do[Print["    t = ", ToString[k[[1]], InputForm], " ", k[[2]], " ", k[[3]], ": ", Table[resAll[k]["rows"][[j]]["label"] -> N[lkUp[resAll[k]["rows"][[j]]["thetaRatioUp"], 6]], {j, 9}]], {k, Keys[resAll]}];
Print["  certified real-part gaps (lower bounds) of the C pair, labels 1 and 6, by ball set: ",
  Table[ToString[k[[1]], InputForm] <> " " <> k[[2]] <> " -> " <> ToString[N[lkDown[Min[resAll[k]["rows"][[1]]["othersMargin"], resAll[k]["rows"][[9]]["othersMargin"]], 6]]], {k, Keys[resAll]}]];
Print["  smallest certified real-part gap of the other labels, by ball set: ",
  Table[ToString[k[[1]], InputForm] <> " " <> k[[2]] <> " -> " <> ToString[N[lkDown[Min[Table[resAll[k]["rows"][[j]]["othersMargin"], {j, 2, 8}]], 6]]], {k, Keys[resAll]}]];

(* ===================================== A5 positions ===================================== *)
Print["=== A5 positions: ell1_b + 2 pi i N_b = L t + l_p + i pi y_b + psi_b(t) ==="];
tsym = Unique["tt"];
subsQ = Join[{Global`r -> E^(I Pi/20 - tsym/2)}, Table[Global`Qv[k] -> E^(I Pi lkMarks[[k]]/60 - lkDD[[k]] tsym), {k, 8}]];
canon[x_] := Expand[x /. Log[y_] :> Log[Expand[y]]];
yb = <||>; lp = <||>; argPi = <||>;
Do[Module[{bd = enc["bounds"][lab], lls0, argOverPi, l0, psi, lhs, rhs},
   lls0 = bd["logLamStarCan"] /. Global`r -> 0;
   argOverPi = Coefficient[Expand[lls0], Pi]/I; l0 = Expand[lls0] /. Pi -> 0;
   yb[lab] = bd["phaseOverPi"] + argOverPi + 2 Nclaim[lab]; lp[lab] = l0; argPi[lab] = argOverPi;
   psi = Log[1 + bd["c"]] + (bd["logLamStarCan"] - lls0);
   lhs = bd["ell1"][tsym] + 2 Pi I Nclaim[lab];
   rhs = bd["level"] tsym + l0 + I Pi yb[lab] + (psi /. subsQ);
   chk["A5 " <> lab <> " (" <> corner[lab] <> "): ell1 + 2 pi i N = L t + l_p + i pi y + psi exactly, l_p = " <> ToString[InputForm[l0]] <> ", y = " <> ToString[InputForm[yb[lab]]] <>
     ", psi = " <> ToString[InputForm[psi]],
    MatchQ[argOverPi, _Integer | _Rational] && FreeQ[l0, I] && canon[lhs - rhs] === 0]], {lab, trk}];
chk["A5 the C1 l_p: 0 at C+-, -log(3125/256) at p7, -log(27/4) at p1, E5&E6, -log(256/27) at E6&E7, -log 4 at p8, E2&E1, E4&E5; arg lambda*_p/pi = 1 at E6&E7, p8, E2&E1, E4&E5, else 0",
  lp["1"] === 0 && lp["6"] === 0 && lp["2"] === -Log[3125/256] && lp["2'"] === -Log[27/4] && lp["4"] === -Log[27/4] && lp["3"] === -Log[256/27] &&
   lp["3'"] === -Log[4] && lp["4'"] === -Log[4] && lp["5"] === -Log[4] && Map[argPi, trk] === {0, 0, 0, 1, 1, 0, 1, 1, 0}];
yClaim = <|"1" -> -113/12, "2" -> 73/12, "2'" -> 89/20, "3" -> 313/60, "3'" -> 83/15, "4" -> 191/30, "4'" -> 331/60, "5" -> 11/2, "6" -> 55/12|>;
chk["A5 y_b = (phi_p + arg lambda*_p)/pi + 2 N_b = (-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12) in tracker order", AllTrue[trk, yb[#] === yClaim[#] &],
  ToString[Table[lab -> yb[lab], {lab, trk}], InputForm]];
yRed = Association[Table[lab -> yb[lab] - 2 Round[yb[lab]/2], {lab, trk}]];   (* the representative in [-1, 1) of y mod 2 (none is an odd integer) *)
chk["A5 y_b mod 2 in tracker order = (7/12, 1/12, 9/20, -47/60, -7/15, 11/30, -29/60, -1/2, 7/12) = LR8/a1's limiting arguments arg u_p/pi (largeTArgOverPi, EXACT)",
  Map[yRed, trk] === {7/12, 1/12, 9/20, -47/60, -7/15, 11/30, -29/60, -1/2, 7/12} && AllTrue[trk, yRed[#] === cors[corner[#]]["largeTArgOverPi"] &], ToString[Map[yRed, trk], InputForm]];
sameMod2 = Select[Subsets[trk, {2}], IntegerQ[(yb[#[[1]]] - yb[#[[2]]])/2] &];
chk["A5 the only pair with the same limiting argument modulo 2 pi (y_a - y_b in 2Z) is the node pair (1, 6) = (C+, C-), with y_1 - y_6 = -14",
  Sort[Map[Sort, sameMod2]] === {{"1", "6"}} && yb["1"] - yb["6"] === -14, ToString[Table[{p, yb[p[[1]]] - yb[p[[2]]]}, {p, sameMod2}]]];
dist2Z[x_] := Abs[x - 2 Round[x/2]];
otherPairs = Select[Subsets[trk, {2}], Sort[#] =!= {"1", "6"} &];
minD = Min[Map[dist2Z[yb[#[[1]]] - yb[#[[2]]]] &, otherPairs]];
closest = Sort[Map[Sort, Select[otherPairs, dist2Z[yb[#[[1]]] - yb[#[[2]]]] === minD &]]];
chk["A5 every other pair differs in limiting argument by >= pi/60, attained exactly by (4', 5) = (E2&E1, E4&E5) and (3', 4') = (p8, E2&E1), the A1 corners at levels 200, 201, 202 (risk R7)",
  minD === 1/60 && closest === {{"3'", "4'"}, {"4'", "5"}}, ToString[closest]];
chk["A5 LR8/a1's numerical lifts Nb (corner table), C1's NbNumerical and the corner table's label agree with the certified N_b and the tracker labels (consistency)",
  AllTrue[trk, cors[corner[#]]["Nb"] === Nclaim[#] && enc["bounds"][#]["NbNumerical"] === Nclaim[#] && cors[corner[#]]["label"] === # &] &&
   cornTab["conventions"]["trackerOrder"] === trk];

(* ===================================== A6 order by modulus, far-end label ===================================== *)
Print["=== A6 the certified order by modulus of the tracker balls; the far-end label ==="];
orderOK[bl_, order_] := Module[{pos = Map[First[FirstPosition[trk, #]] &, order]},
   AllTrue[Range[Length[pos] - 1], Re[bl[[pos[[#]], 1]]] + bl[[pos[[#]], 2]] < Re[bl[[pos[[# + 1]], 1]]] - bl[[pos[[# + 1]], 2]] &]];
Do[Module[{bl = jobs[k[[2]]][k[[3]]]},
   chk["A6 t = " <> ToString[k[[1]], InputForm] <> " (" <> k[[2]] <> " " <> k[[3]] <> "): the real parts of the tracker balls are strictly ordered 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2 (= C1's order by modulus); label 2 (p7) has the largest modulus",
    orderOK[bl, enc["orderByModulus"]]]], {k, Keys[resAll]}];
chk["A6 the certificate's far-end record: exactly one far switch on (0, 6], label 1 -> label 2, in the evolve piece [1/2, 1]; so the far-end label on [3/2, 6] is label 2 (p7), the strictly largest modulus for t >= 5 by C1 (consistent)",
  Length[asm["farSwitch"]] == 1 && asm["farSwitch"][[1, "from"]] === 1 && asm["farSwitch"][[1, "to"]] === 2 && asm["farSwitch"][[1, "job"]] === {1/2, 1} &&
   Last[enc["orderByModulus"]] === "2"];

(* ===================================== A7 reconciliation with v-kraw2 ===================================== *)
Print["=== A7 reconciliation with LR8C1/v-kraw2's principal-log lifts ==="];
chk["A7 v-kraw's squares (kraw-squares.m, sha256 a8733d32...) and v-kraw2's containment file (kr2e8-containment.m, sha256 73a73cb0...)", sha[krawSq] === pinKrawSq && sha[kraw2] === pinKraw2];
ksq = Global`pkgGet[krawSq]; kr2 = Global`pkgGet[kraw2];
chk["A7 the squares were computed on the certificate's balls 28904148 (exact 6d98e6c6) with the pinned vt-arith; kr2: the same times, labels and corners, N per time = N",
  ksq["coefSha256"] === pinCoefBalls && ksq["exactSha256"] === pinCoefExact && StringContainsQ[ksq["arith"], pinVTArith] && ksq["cornerTable"] === pinCorners &&
   kr2["times"] === {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20} && Sort[kr2["labels"]] === Sort[trk] && AllTrue[trk, kr2["cornerOfLabel"][#] === cornerClaim[#] &] &&
   AllTrue[kr2["times"], Function[tt, AllTrue[trk, kr2["results"][tt][#]["N"] === kr2["N"][#] && kr2["results"][tt][#]["contained"] === True &]]]];
Npr = Association[Table[lab -> kr2["N"][lab], {lab, trk}]];
kShift = Association[Table[lab -> Nclaim[lab] - Npr[lab], {lab, trk}]];
Print["  N^pr_b (v-kraw2, principal-log lifts; tracker order): ", Map[Npr, trk], ";  k_b = N_b - N^pr_b: ", Map[kShift, trk]];
chk["A7 k_b = N_b - N^pr_b = round(y_b/2) and |y_b - 2 k_b| < 1 for every label (the continued log exceeds the principal one by 2 pi i k_b), k = (-5, 3, 2, 3, 3, 3, 3, 3, 2)",
  AllTrue[trk, kShift[#] === Round[yb[#]/2] && Abs[yb[#] - 2 kShift[#]] < 1 &] && Map[kShift, trk] === {-5, 3, 2, 3, 3, 3, 3, 3, 2}];
reconSets = Select[Keys[resAll], MemberQ[{5, 21/4, 11/2, 6}, #[[1]]] &];
Do[Module[{tt = k[[1]], bl = jobs[k[[2]]][k[[3]]]},
   Do[Module[{lab = trk[[j]], sq},
     sq = ksq["squares"][tt][cornerClaim[lab]];
     chk["A7 t = " <> ToString[tt, InputForm] <> " (" <> k[[2]] <> " " <> k[[3]] <> "), label " <> lab <> ": [Im z - rho, Im z + rho] - 2 pi k_b lies in (-pi, pi), so Log u_b(t) = ell^trk_b(t) - 2 pi i k_b; the shifted ball meets v-kraw's square of " <>
       cornerClaim[lab] <> " (label and M = N^pr recorded there)",
      lkPrincipalQ[bl[[j]], kShift[lab]] && lkMeetsRect[bl[[j]], kShift[lab], sq["reL"], sq["imL"]] && sq["label"] === lab && sq["M"] === Npr[lab]]], {j, 9}]], {k, reconSets}];
(* for every t >= 5: |Im ell_b(t) - pi y_b| <= |psi_b(t)| + E_b(t) <= cA/(1 - cA) [+ 2 s0/(1 - s0) at C+-] + E_b(s0) < pi (1 - |y_b - 2 k_b|) *)
s0 = enc["s0"];
chk["A7 s0 = 41043/500000 > e^{-5/2} (the certified exp series, upper end), so s = e^{-t/2} <= s0 for every t >= 5", Re[VTArith`bExpR[-5/2][[1]]] + VTArith`bExpR[-5/2][[2]] < s0];
piB = VTArith`bPi[]; piLow = Re[piB[[1]]] - piB[[2]];
reconAll = Association[Table[Module[{bd = enc["bounds"][lab], cA, cAs0, rTerm, eS0, bnd, cap},
     cA = lkCAbs[bd["c"]]; cAs0 = cA /. Global`s -> s0;
     rTerm = If[MemberQ[{"1", "6"}, lab], 2 s0/(1 - s0), 0];
     eS0 = bd["Epoly"] /. Global`s -> s0;
     bnd = cAs0/(1 - cAs0) + rTerm + eS0; cap = piLow (1 - Abs[yb[lab] - 2 kShift[lab]]);
     lab -> <|"cAbs" -> cA, "cAbsMatchesC1cbar" -> (Expand[cA - bd["cbar"]] === 0), "bound" -> bnd, "cap" -> cap, "ok" -> (cAs0 < 1/2 && eS0 <= bd["Et0"] && bnd < cap)|>], {lab, trk}]];
Do[chk["A7 for every t >= 5, label " <> lab <> " (" <> cornerClaim[lab] <> "): |Im ell_b(t) - pi y_b| <= |c|/(1-|c|)" <> If[MemberQ[{"1", "6"}, lab], " + 2 s0/(1-s0)", ""] <> " + E_b(s0) = " <>
    lkSci[lkUp[reconAll[lab]["bound"], 4], 4] <> " < pi (1 - |y_b - 2 k_b|) = " <> ToString[N[lkDown[reconAll[lab]["cap"], 4]]] <> "; so N^pr_b(t) = N_b - k_b = " <> ToString[Npr[lab]] <> " at every t >= 5 (|c| majorant = C1's cbar)",
   reconAll[lab]["ok"] && reconAll[lab]["cAbsMatchesC1cbar"]], {lab, trk}];

(* ===================================== A8 controls ===================================== *)
Print["=== A8 controls (each must be refused) ==="];
(* ctlP: refused iff the PROOF conditions (others and lift, all labels) fail; ctlC: refused iff the CONSISTENCY conditions (own and inside)
   fail; ctlL: refused iff the named condition of the named tracker position fails.  So every control states which test it exercises. *)
ctlP[name_, rs_] := ctl[name <> "  [proof conditions]", rs["proof"], "fails: " <> lkFailed[rs]];
ctlC[name_, rs_] := ctl[name <> "  [consistency conditions]", rs["consistent"], "fails: " <> lkFailed[rs]];
ctlL[name_, rs_, j_, what_] := ctl[name <> "  [" <> what <> " of " <> trk[[j]] <> "]", rs["rows"][[j]][what], "fails: " <> lkFailed[rs]];
balls1 = jobs["fx-14"]["startBalls"];
pos[lab_] := First[FirstPosition[trk, lab]];
(* (K1) wrong N_b: the lift condition of that label must fail *)
Do[Do[Module[{nb = Append[Nclaim, trk[[j]] -> Nclaim[trk[[j]]] + d], rs},
    rs = lkLink[balls1, trk, trk, ell1B[5], Eup[5], Elow[5], nb];
    ctlL["(K1) t1 = 5, N_" <> trk[[j]] <> " = " <> ToString[Nclaim[trk[[j]]] + d] <> " instead of " <> ToString[Nclaim[trk[[j]]]], rs, j, "lift"]], {d, {1, -1}}], {j, 9}];
(* (K2) two labels exchanged (all 36 pairs, among them the C pair (1, 6) and the A1 corners 4', 5, 3' at levels 200, 201, 202): the proof conditions must fail *)
Do[Module[{bl = Permute[balls1, Cycles[{pr}]], rs},
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlP["(K2) t1 = 5, the balls of tracker labels " <> trk[[pr[[1]]]] <> " and " <> trk[[pr[[2]]]] <> " exchanged", rs]],
  {pr, Subsets[Range[9], {2}]}];
ctlP["(K2) t1 = 5, the balls of the three A1 corners rotated (4' -> 5 -> 3' -> 4': levels 200, 201, 202, arguments pi/60 apart)",
  lkLink[Permute[balls1, Cycles[{{pos["4'"], pos["5"], pos["3'"]}}]], trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
(* (K3) perturbed balls *)
Do[Module[{lab = trk[[j]], bl, rs, nearest},
   bl = ReplacePart[balls1, j -> VTArith`bAdd[balls1[[j]], VTArith`bScale[VTArith`bPi[], 2 I]]];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3a) t1 = 5, the ball of " <> lab <> " moved by 2 pi i (another lift)", rs, j, "lift"];
   nearest = res1["rows"][[j]]["nearest"];
   bl = ReplacePart[balls1, j -> {Re[ell1B[5][nearest][[1]]] + I Im[balls1[[j, 1]]], balls1[[j, 2]]}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3b) t1 = 5, the real part of the ball of " <> lab <> " moved to Re ell1 of the nearest other set (" <> nearest <> ")", rs, j, "others"];
   bl = ReplacePart[balls1, j -> {balls1[[j, 1]], 315/100}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3c) t1 = 5, the radius of the ball of " <> lab <> " inflated to 3.15 (> pi)", rs, j, "lift"];
   bl = ReplacePart[balls1, j -> {balls1[[j, 1]] + 10 Eup[5][lab], balls1[[j, 2]]}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3d) t1 = 5, the ball of " <> lab <> " moved by 10 E_" <> lab <> "(5) in the real direction (no longer an enclosure of a root)", rs, j, "own"]], {j, 9}];
(* (K4) wrong time: the balls at t = 5 against ell1 and E at 21/4 (not enclosures of roots of D(.; 21/4)) *)
ctlC["(K4) the balls at t = 5 tested against ell1, E at t = 21/4", lkLink[balls1, trk, trk, ell1B[21/4], Eup[21/4], Elow[21/4], Nclaim]];
(* (K5) the C1 radii too small: E_b/20 (the tracker resolves theta_b).  E7 used E/10; in E8 the smallest sup |theta|/E at t = 5 is 0.0805
   (C-, explore.log), so E/10 is not a violation there (0.805 < 1): E/20 is a violation for every label *)
Do[Module[{lab = trk[[j]], eu, el, rs},
   eu = Append[Eup[5], lab -> Eup[5][lab]/20]; el = Append[Elow[5], lab -> Elow[5][lab]/20];
   rs = lkLink[balls1, trk, trk, ell1B[5], eu, el, Nclaim];
   ctlL["(K5) t1 = 5, E_" <> lab <> "(5) replaced by E_" <> lab <> "(5)/20", rs, j, "own"]], {j, 9}];
(* (K6) the C pair without its separation: the other label's others condition must fail *)
Do[Module[{lab = trk[[jj[[1]]]], eu, el, rs},
   eu = Append[Eup[5], lab -> 1/2]; el = Append[Elow[5], lab -> 1/2];
   rs = lkLink[balls1, trk, trk, ell1B[5], eu, el, Nclaim];
   ctlL["(K6) t1 = 5, E_" <> lab <> " replaced by 1/2 (larger than the C-pair gap 0.326)", rs, jj[[2]], "others"]], {jj, {{1, 9}, {9, 1}}}];
(* (K7) wrong label maps *)
ctlP["(K7) t1 = 5, the label map shifted cyclically (tracker label j -> corner of label j+1)", lkLink[balls1, RotateLeft[trk], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 1 and 6 (the C pair, same argument) exchanged", lkLink[balls1, ReplacePart[trk, {1 -> "6", 9 -> "1"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 4' and 5 (E2&E1, E4&E5: arguments pi/60 apart) exchanged", lkLink[balls1, ReplacePart[trk, {pos["4'"] -> "5", pos["5"] -> "4'"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 4' and 3' (E2&E1, p8: arguments pi/60 apart) exchanged", lkLink[balls1, ReplacePart[trk, {pos["4'"] -> "3'", pos["3'"] -> "4'"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 5 and 3' (E4&E5, p8) exchanged", lkLink[balls1, ReplacePart[trk, {pos["5"] -> "3'", pos["3'"] -> "5"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 2 and 4 (N = 8 both) exchanged", lkLink[balls1, ReplacePart[trk, {pos["2"] -> "4", pos["4"] -> "2"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
(* (K8) controls at t = 6 (the smallest C-pair gap of the five times) *)
balls6 = jobs["fx-17"]["endBalls"];
ctlP["(K8) t = 6, the balls of the C pair (1, 6) exchanged", lkLink[Permute[balls6, Cycles[{{1, 9}}]], trk, trk, ell1B[6], Eup[6], Elow[6], Nclaim]];
ctlP["(K8) t = 6, the balls of the A1 corners 4' and 5 exchanged", lkLink[Permute[balls6, Cycles[{{pos["4'"], pos["5"]}}]], trk, trk, ell1B[6], Eup[6], Elow[6], Nclaim]];
ctlL["(K8) t = 6, N_1 = 1 (C+)", lkLink[balls6, trk, trk, ell1B[6], Eup[6], Elow[6], Append[Nclaim, "1" -> 1]], 1, "lift"];
ctlL["(K8) t = 6, N_6 = 6 (C-)", lkLink[balls6, trk, trk, ell1B[6], Eup[6], Elow[6], Append[Nclaim, "6" -> 6]], 9, "lift"];
(* (K9) input binding *)
ctl["(K9) the binding check with fx-14/result.m against the hash recorded for fx-15/result.m", sha[cert <> "/results/jobs/fx-14/result.m"] === asmJobs["fx-15/result.m"]];
ctl["(K9) a job manifest with vt-core.wl replaced by another hash (23ebd083..., the E7 pre-review vt-core)",
  manOKjob[Append[jobs["fx-14"], "manifest" -> Append[jobs["fx-14"]["manifest"], "vt-core.wl" -> "23ebd083"]]]];
ctl["(K9) a job with its first certified subinterval removed (the start balls would not be at T1)", chainOK[Append[jobs["fx-14"], "subs" -> Rest[jobs["fx-14"]["subs"]]]]];
ctl["(K9) the start theory checked against another start file (the theory file's own hash in place of start.m's)", startTh["startSha"] === sha[cert <> "/results/start-theory.m"]];
ctl["(K9) the anchor test against another list (the sha256 of VERDICT.txt in place of CODE-SHA256SUMS.txt's)", sha[cert <> "/results/VERDICT.txt"] === pinAnchor];
ctl["(K9) the assembly manifest with the DEF key replaced by the coefficient file's hash", manOKasm[Append[asm, "manifest" -> Append[asm["manifest"], "DEF" -> pinCoefBalls]]]];
ctl["(K9) the data reader on a text with linear box syntax (the assembler's attack N3 / e8s2 case) must refuse it",
  AssociationQ[lkSafeParse["<|\"a\" -> \\!\\(\\*RowBox[{\"1\"}]\\)|>"]]];
(* (K10) the position identity with a wrong lift (A5's exact identity must fail) *)
Module[{bd = enc["bounds"]["3'"], lls0, rhs},
  lls0 = bd["logLamStarCan"] /. Global`r -> 0;
  rhs = bd["level"] tsym + lp["3'"] + I Pi (yb["3'"] + 2) + (Log[1 + bd["c"]] /. subsQ);
  ctl["(K10) the exact position identity of 3' with y + 2 (the lift N + 1)", canon[bd["ell1"][tsym] + 2 Pi I Nclaim["3'"] - rhs] === 0]];
(* (K11) the boundary lemma at t = 5 with altered start balls *)
Module[{ea = jobs["fx-13"]["endBalls"], sb = jobs["fx-14"]["startBalls"]},
  ctl["(K11) boundary t = 5: the C pair (1, 6) swapped in fx-14's start balls", lkBoundary[ea, Permute[sb, Cycles[{{1, 9}}]]][[1]]];
  ctl["(K11) boundary t = 5: the A1 corners 4' and 3' swapped in fx-14's start balls", lkBoundary[ea, Permute[sb, Cycles[{{pos["4'"], pos["3'"]}}]]][[1]]];
  ctl["(K11) boundary t = 5: label 2 moved to the lift + 2 pi i in fx-14's start balls", lkBoundary[ea, ReplacePart[sb, 2 -> VTArith`bAdd[sb[[2]], VTArith`bScale[VTArith`bPi[], 2 I]]]][[1]]]];
(* (K12) the reconciliation with a wrong shift *)
Do[Module[{lab = trk[[j]], bl = jobs["fx-14"]["startBalls"], sq},
   sq = ksq["squares"][5][cornerClaim[lab]];
   ctl["(K12) t = 5, label " <> lab <> ": k_b + 1 in place of k_b (the principal-range test and the square test must both refuse)",
    lkPrincipalQ[bl[[j]], kShift[lab] + 1] || lkMeetsRect[bl[[j]], kShift[lab] + 1, sq["reL"], sq["imL"]]]], {j, 9}];
Do[Module[{lab = trk[[j]], cap},
   cap = piLow (1 - Abs[yb[lab] - 2 (kShift[lab] + 1)]);
   ctl["(K12) for every t >= 5, label " <> lab <> ": the bound with k_b + 1 in place of k_b", reconAll[lab]["bound"] < cap]], {j, 9}];
ctl["(K12) the order-by-modulus test with labels 1 and 6 exchanged in the order", orderOK[balls1, ReplacePart[enc["orderByModulus"], {1 -> "1", 2 -> "6"}]]];

(* ===================================== A9 data/link.m ===================================== *)
Print["=== A9 data/link.m ==="];
marginsOf[rs_] := Association[Table[rw["label"] -> <|"othersMarginLow" -> lkDown[rw["othersMargin"], 10], "nearestOther" -> rw["nearest"],
      "liftMarginLow" -> lkDown[rw["liftMargin"], 10], "thetaOverEUp" -> lkUp[rw["thetaRatioUp"], 10], "trackerRadius" -> lkUp[rw["trkRadius"], 6],
      "ell1Radius" -> lkUp[rw["ctrRadius"], 6]|>, {rw, rs["rows"]}]];
linkData = <|"note" -> "agent c2-link (E8 large radius, stage C2, lr8c23, link-a.wls, 15 Oct 2026): the link of the C1 enclosures (the C1 file of record \
e8-enclosures-t5.m, sha256 6afcd0bb...) with the validated-tracker certificate (cluster/e8-track-final/e8-track-survey, VERDICT CERTIFIED (0, 6], anchor 0e43a0cc...) \
at t1 = 5.  For every tracker label j (order 1, 2, 2', 3, 3', 4, 4', 5, 6) the certified ball of ell^trk_j(5) (fx-14 startBalls; also fx-13 endBalls) misses \
ell1_c(5) + 2 pi i Z + closed disc(0, E_c(5)) for every C1 label c != j (real parts) and satisfies |Im(z_j - z'_j)| + rho_j + rho'_j + E_j(5) < pi for the ball \
{z'_j, rho'_j} of ell1_j(5) + 2 pi i N_j.  Hence (with the certificate, the coefficient certificate and the C1 lemma) exp ell^trk_j(t) is the root u_j(t) in \
D_j(t) for t in [5, 6], and the continued logarithm satisfies ell_j(t) = ell1_j(t) + 2 pi i N_j + theta_j(t), |theta_j(t)| <= E_j(t), for every t >= 5.  \
The principal logarithm is Log u_j(t) = ell_j(t) - 2 pi i k_j for every t >= 5 (k = N - N^pr, N^pr = LR8C1/v-kraw2's lifts).  Margins: exact rational bounds \
rounded outward (lower bounds down, upper bounds up) to 10 digits.",
   "t1" -> 5, "trackerOrder" -> trk, "cornerOfTrackerLabel" -> Association[Table[lab -> cornerClaim[lab], {lab, trk}]],
   "convention" -> "ell^trk_b = the continued logarithm of the certified run: on (0, 1/10000] ell_b = log 2 + i pi sigma_b + Log(1 + R s V_b/Lambda0_b) \
(R = 1/5000, s = t/R; principal as t -> 0+), sigma = (0, 1, -1, 0, 0, 1, 0, 0, -1) in tracker order, continued along (0, 6] by the certified pieces \
(continuity at every subinterval and piece boundary: overlapping balls, label-disjoint exponentials, distinct roots); startBalls/endBalls of a piece \
[T1, T2] enclose ell^trk(T1), ell^trk(T2).", "sigmaStart" -> sigmaStart,
   "N" -> Association[Table[lab -> Nclaim[lab], {lab, trk}]], "Nlist" -> Table[Nclaim[lab], {lab, trk}],
   "Nprincipal" -> Npr, "kShift" -> kShift,
   "y" -> Association[Table[lab -> yb[lab], {lab, trk}]], "yMod2" -> yRed, "lp" -> Association[Table[lab -> lp[lab], {lab, trk}]],
   "argLambdaStarOverPi" -> argPi,
   "positions" -> "ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t) = L_p t + l_p + i pi y_b + psi_b(t) + theta_b(t), psi_b = Log(1 + c_p) (+ 2 Log(1 -+ r) at C-+, \
r = e^{i pi/20} s), |theta_b(t)| <= E_b(t), t >= 5 (exact identity checked in A5)",
   "sameArgumentPairs" -> {{"1", "6"}}, "closestOtherPairs" -> <|"pairs" -> closest, "argDifferenceOverPi" -> minD|>,
   "orderByModulus" -> enc["orderByModulus"], "farEndLabel" -> "2",
   "linkAt5" -> <|"balls" -> "fx-14 startBalls", "proof" -> res1["proof"], "consistent" -> res1["consistent"], "margins" -> marginsOf[res1],
     "second" -> <|"balls" -> "fx-13 endBalls", "proof" -> res1b["proof"], "consistent" -> res1b["consistent"], "margins" -> marginsOf[res1b]|>|>,
   "checks" -> Association[Table[ToString[InputForm[k[[1]]]] <> " " <> k[[2]] <> " " <> k[[3]] -> <|"ok" -> resAll[k]["ok"], "margins" -> marginsOf[resAll[k]]|>, {k, Keys[resAll]}]],
   "EUp" -> Association[Table[ToString[InputForm[tt]] -> Association[Table[lab -> lkUp[Eup[tt][lab], 10], {lab, trk}]], {tt, times}]],
   "principalBoundAllT" -> Association[Table[lab -> <|"boundUp" -> lkUp[reconAll[lab]["bound"], 10], "capLow" -> lkDown[reconAll[lab]["cap"], 10]|>, {lab, trk}]],
   "inputs" -> <|"certificate" -> "cluster/e8-track-final/e8-track-survey: VERDICT CERTIFIED (0, 6]; anchor CODE-SHA256SUMS.txt " <> pinAnchor <> " (33 files); assembly.m " <> pinAssembly,
     "jobs" -> Association[Table[jn -> sha[cert <> "/results/jobs/" <> jn <> "/result.m"], {jn, jobNames}]], "start" -> pinStart, "theory" -> pinTheory,
     "vt-arith.wl" -> pinVTArith, "vt-core.wl" -> pinVTCore, "e8-def.wl" -> pinDEF, "defdata" -> pinDefdata, "coefBalls" -> pinCoefBalls, "coefExact" -> pinCoefExact,
     "crtLog" -> pinCrtLog, "C1" -> pinC1, "C1compact" -> pinC1compact, "LR8corners" -> pinCorners, "krawSquares" -> pinKrawSq, "kraw2" -> pinKraw2|>,
   "scripts" -> <|"link-a.wls" -> sha[First[$ScriptCommandLine]], "lib/link8-lib.wl" -> sha[here <> "lib/link8-lib.wl"], "lib/vt-arith.wl" -> pinVTArith|>|>;
If[nfail == 0,
  Global`pkgPut[linkData, here <> "data/link.m"];
  chk["A9 data/link.m written and read back identical", Global`pkgGet[here <> "data/link.m"] === linkData, "sha256 " <> sha[here <> "data/link.m"]],
  Print["NOTE  data/link.m NOT written: a check failed"]];

Print["\nSUMMARY  checks passed ", npass, ", failed ", nfail, ";  controls refused ", nctlOK, " of ", nctl, ";  ", Round[AbsoluteTime[] - t00], " s;  max memory ", Round[MaxMemoryUsed[]/10.^6], " MB"];
If[nfail == 0 && nctlOK == nctl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
