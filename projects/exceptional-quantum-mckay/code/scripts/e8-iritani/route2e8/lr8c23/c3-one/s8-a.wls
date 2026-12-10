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
(* s8-a.wls -- agent c3-one (E8 stage C3), step A: the inputs, the exact form of the positions, the reconciliation of the lift conventions,
   the window lemma (Step 5), the C-partner direction bound, the COMPLETE list of conditions with their exact leading forms and expected signs,
   the combinatorial type at t = infinity compared with LR8/b1, and a first timing.  Writes data/s8-conds.m.  (The numerical sanity on the
   400-digit critical values is s8-n.wls.)
   A0  input files and their sha256
   A1  the exact form of the positions: ell1_b + 2 pi i N_b = L_b t + l_b + i pi y_b + psi_b (exact identity with C1's ell1), the corner
       table LR8/a1/e8-corners.m, the orders o_b, y_b in (1/60) Z, the pairs with equal or close limiting argument
   A2  interval library self-tests (numerical containment, sanity)
   A3  H_b(s) encloses psi_b/s^o_b at t = 5, 10, 20 (numerical sanity)
   A4  the window lemma (certified): sup_{t >= 5} |psi_b + theta_b| < pi/2; the principal-log lifts M_b of LR8C1/v-kraw2 for all t >= 5
       (certified) and their relation to N_b; the direction and distance of the C partners (certified)
   A5  the conditions: enumeration, exact classification, exact decomposition of every margin, the leading normalised forms F0 (certified
       interval sign at t = infinity), expected signs, degenerate margins, (A) second margins, (S3), (S4)
   A5b the large-t forms on [5, infinity): certified constant sign, or a sign schedule
   A6  the combinatorial type at t = infinity against LR8/b1 (b1-geom.m): crossing lift intervals, vertex lifts and types, plateau sides, starts
   A8  first evaluation on [5, 6] and on the tail box [20, infinity) (timing)
   Arguments: none. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s8-lib.wl"}]];
Print["s8-a.wls  ", DateString[], "  ", $Version, "  myDir = ", myDir];
Print["  s8-lib.wl sha256 ", sha256Hex[FileNameJoin[{myDir, "s8-lib.wl"}]]];

section["A0  input files"];
Do[chk["sha256 of " <> f <> " = " <> StringTake[shaExpected[f], 16] <> "...", sha256Hex[f] === shaExpected[f]], {f, Keys[shaExpected]}];

section["A1  the exact form of the positions"];
crn = Global`pkgGet[cornFile];
Print["  tracker order: ", labT, ";  corners: ", cornerJ /@ Range[nL], ";  models: ", modelJ /@ Range[nL]];
chk["the C1 file lists the tracker order (1, 2, 2', 3, 3', 4, 4', 5, 6) and the order by modulus 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2",
  enc["trackerOrder"] === labT && enc["orderByModulus"] === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"}];
chk["t0 = 5 and s0 = 41043/500000 in the C1 file; its status is UNCONDITIONAL (the S_3 Levi identity bound)",
  enc["t0"] == 5 && enc["s0"] == 41043/500000 && StringStartsQ[enc["statementStatus"], "UNCONDITIONAL"]];
chk["corners and levels in tracker order: (C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-), (199, 210, 204, 206, 202, 203, 200, 201, 199)",
  (cornerJ /@ Range[nL]) === {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"} && (levJ /@ Range[nL]) === {199, 210, 204, 206, 202, 203, 200, 201, 199}];
Module[{ok = True},
  Do[Module[{p = cornerJ[j], cr},
     cr = crn["corners"][p];
     If[! (cr["label"] === labT[[j]] && cr["level"] == levJ[j] && cr["phaseOverPi"] == bnd[j]["phaseOverPi"] && cr["model"] === modelJ[j] &&
          Simplify[cr["lambdaStar"] - bnd[j]["lamstar"]] === 0 && cr["logLambdaStarCanonical"] === bnd[j]["logLamStarCan"] && Expand[cr["c"] - bnd[j]["c"]] === 0 && cr["g"] == bnd[j]["g"]),
      ok = False; Print["  MISMATCH at ", p]]], {j, nL}];
  chk["LR8/a1's corner table (e8-corners.m) agrees with the C1 bounds file in label, level, phase, model, lambda*, log lambda*_can, c_p, g_p for all nine corners", ok]];
chk["LR8/a1's numerical lifts N_b (and the C1 file's NbNumerical) equal the hypothesis N = (0, 8, 7, 7, 7, 8, 7, 7, 7) in tracker order",
  Table[crn["corners"][cornerJ[j]]["Nb"], {j, nL}] === NHyp && Table[bnd[j]["NbNumerical"], {j, nL}] === NHyp];
(* exact decomposition ell1_b + 2 pi i N_b = L_b t + l_b + i pi y_b + psi_b *)
canonL[e_] := Expand[e /. {Log[q_?(Element[#, Rationals] && # > 0 &)] :> (logVecOf[q] . {Log[2], Log[3], Log[5]}), Log[x_] :> Log[Expand[x]]}];
qRules[tv_] := Join[Table[Global`Qv[k] -> Exp[I Pi marks8[[k]]/60 - dd8[[k]] tv], {k, 8}], {Global`r -> Exp[I Pi/20 - tv/2]}];
psiExact[j_, tv_] := Log[1 + (cExprV[[j]] /. qRules[tv])] + If[isC[j], 2 Log[1 + sigCV[[j]] Exp[I Pi/20 - tv/2]], 0];
recon[j_, tv_] := levJ[j] tv + avec[j] . {Log[2], Log[3], Log[5]} + I Pi (yJ[j] - 2 NV[[j]]) + psiExact[j, tv];
chk["EXACT: ell1_b(t) (C1's Function) = L_b t + l_b + i pi (y_b - 2 N_b) + psi_b(t) for all nine labels, l_b = log|lambda*_b| (0 at C), psi_b = Log(1 + c_b) (+ 2 Log(1 -+ r) at C-+)",
  AllTrue[Range[nL], canonL[bnd[#]["ell1"][tsym] - recon[#, tsym]] === 0 &]];
chk["the same identity numerically at t = 5, 37/5, 20 (sanity; 60 digits)", AllTrue[Flatten[Table[Abs[N[bnd[j]["ell1"][tv], 60] - N[recon[j, tv], 60]] < 10^-50, {j, nL}, {tv, {5, 37/5, 20}}]], TrueQ]];
Print["  L = ", levJ /@ Range[nL], ";  l (log-vectors of |lambda*|) = ", avec /@ Range[nL], ";  y = ", yJ /@ Range[nL]];
Print["  psi orders o = ", oS /@ Range[nL], ";  c orders ", cOrd /@ Range[nL], ";  E orders ", Eord /@ Range[nL]];
chk["the c-term expansion reproduces C1's cAlongPathS exactly (Q_k = e^{i pi marks_k/60} s^{2 dd_k}, r = e^{i pi/20} s)",
  AllTrue[Range[nL], Expand[Total[Map[#[[2]] Exp[I Pi #[[3]]] Global`s^#[[1]] &, cTerms[#]]] - bnd[#]["cAlongPathS"]] === 0 &]];
chk["y_b = phase_b + arg(lambda*_b)/pi + 2 N_b = (-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12)",
  (yJ /@ Range[nL]) === {-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12}];
chk["the psi orders are o = (1, 2, 4, 2, 6, 2, 2, 2, 1) and every E_b has order > o_b (theta is smaller than psi)",
  (oS /@ Range[nL]) === {1, 2, 4, 2, 6, 2, 2, 2, 1} && AllTrue[Range[nL], Eord[#] > oS[#] &]];
chk["every y_b lies in (1/60) Z and every far-end height k0 is an integer (so leading heights differ by multiples of pi/60)",
  AllTrue[yJ /@ Range[nL], IntegerQ[60 #] &] && AllTrue[stringsS[[All, "k0"]], IntegerQ]];
chk["the E polynomials have non-negative rational coefficients", AllTrue[Flatten[Table[Values[Ecoef[j]], {j, nL}]], Element[#, Rationals] && # >= 0 &]];
samePairs = Select[Subsets[Range[nL], {2}], IntegerQ[(yJ[#[[1]]] - yJ[#[[2]]])/2] &];
Print["  pairs with y_a - y_b in 2 Z: ", Map[labT[[#]] &, samePairs], " with y_a - y_b = ", Map[yJ[#[[1]]] - yJ[#[[2]]] &, samePairs]];
chk["exactly one pair has the same limiting argument mod 2 pi: the node pair (1, 6) = (C+, C-), y_1 - y_6 = -14 (LR8/a1 2.4 (iii))", samePairs === {{1, 9}}];
distQ[x_] := Abs[x - 2 Round[x/2]];
otherD = Map[{#, distQ[yJ[#[[1]]] - yJ[#[[2]]]]} &, Complement[Subsets[Range[nL], {2}], samePairs]];
closest = Select[otherD, #[[2]] == Min[otherD[[All, 2]]] &];
Print["  closest other pairs: ", Map[{labT[[#[[1]]]], #[[2]]} &, closest]];
chk["the closest other pairs differ by pi/60 in limiting argument: exactly (4', 5) = (E2&E1, E4&E5) and (3', 4') = (p8, E2&E1) (risk R7)",
  Min[otherD[[All, 2]]] == 1/60 && Sort[closest[[All, 1]]] === Sort[{{5, 7}, {7, 8}}]];
Print["  the strings (defdata): ", Map[{#["label"], idStr[{#["jo"], #["nStart"]}], #["k0"], Length[#["canon"]]} &, stringsS]];
chk["the nine strings of the defdata are in tracker order, jo = tracker index; canonFrom = 3/2", stringsS[[All, "label"]] === labT && stringsS[[All, "jo"]] === Range[nL] && defData["canonFrom"] == 3/2];

section["A2  library self-tests (numerical sanity: containment of 100-digit values)"];
inQ[{a_, b_}, x_] := a <= x <= b;
cInQ[{re_, im_}, z_] := inQ[re, Re[z]] && inQ[im, Im[z]];
chk["pi, log 2, log 3, log 5 enclosed, widths < 2^-240",
  inQ[ivPi, N[Pi, 120]] && inQ[ivLog2, N[Log[2], 120]] && inQ[ivLog3, N[Log[3], 120]] && inQ[ivLog5, N[Log[5], 120]] &&
   Max[ivPi[[2]] - ivPi[[1]], ivLog2[[2]] - ivLog2[[1]], ivLog3[[2]] - ivLog3[[1]], ivLog5[[2]] - ivLog5[[1]]] < 2^-240];
qTest = {0, 1/60, 1/30, 1/20, 1/15, 1/12, 7/60, 2/15, 1/10, 1/4, 7/12, 3/4, 1, 19/20, -19/20, 23/12, -1/20, 119/60};
chk["e^{i pi q} enclosed for q in " <> ToString[qTest], AllTrue[qTest, cInQ[cExpIPi[#], N[Exp[I Pi #], 120]] &]];
chk["e^{-x} enclosed for x in {0, 1/7, 5/2, 3, 10, 81/4, 40, 80}", AllTrue[{0, 1/7, 5/2, 3, 10, 81/4, 40, 80}, inQ[expNegBr[#], N[Exp[-#], 150]] &]];
chk["g(z) = Log(1+z)/z enclosed at z = 1/20 + 3i/100, -2/25 + i/30, 10^-9 i", AllTrue[{1/20 + 3 I/100, -2/25 + I/30, 10^-9 I}, cInQ[gFun[cP[#]], N[Log[1 + #]/#, 120]] &]];

section["A3  H_b(s) encloses psi_b/s^o_b (numerical sanity)"];
Do[Module[{sI = {expNegLo[tv/2], expNegUp[tv/2]}, okAll},
   okAll = AllTrue[Range[nL], Function[j, cInQ[Hfun[j, sI], N[psiExact[j, tv]/Exp[-tv/2]^oS[j], 100]]]];
   chk["t = " <> ToString[tv] <> ": the interval H_b(s) contains psi_b/s^o_b for all nine labels", okAll]], {tv, {5, 10, 20}}];
Print["  H_b(0) (leading coefficients): ", Table[labT[[j]] -> N[Hfun[j, {0, 0}][[All, 1]], 8], {j, nL}]];

section["A4  the window lemma (Step 5), the principal-log lifts, the C partners (certified, all t >= 5)"];
(* all t >= 5: s in [0, s0], s0 = 41043/500000 >= e^{-5/2} (C1); |psi_b| <= |H_b(s)| s^o_b, |theta_b| <= E_b(s0) *)
s0 = enc["s0"];
chk["s0 = 41043/500000 >= e^{-5/2} (certified here by the alternating series of e^{-5/2})", expNegUp[5/2] <= s0];
bxAll = mkBoxData[{0, 1/5}, {0, s0}, {0, s0 5}, {5, Infinity}];
dBar = Table[upB[cAbsUp[psiHat[bxAll, j, 0]] + ehat[bxAll, j, 0]], {j, nL}];
Print["  sup_{t>=5} |d_b| <= ", Table[labT[[j]] -> sci[dBar[[j]]], {j, nL}]];
chk["every |d_b| = |psi_b + theta_b| < pi/2 for all t >= 5", Max[dBar] < ivPi[[1]]/2];
chk["hence an obstacle whose leading height lies more than 2 pi outside the leading height range of an edge (so at least (2 + 1/60) pi outside) stays off the edge for all t >= 5: (2 + 1/60) pi > 2 max|d|",
  (2 + 1/60) ivPi[[1]] > 2 Max[dBar]];
(* the lift conventions.  The principal logarithm Log u_b has Im in (-pi, pi]; with Log u_b = ell1_b + 2 pi i M_b + theta_b and
   Im ell1_b = pi (phase_b + argQ_b) + Im psi_b, M_b is the unique integer with |phase_b + argQ_b + 2 M_b| < 1 PROVIDED
   pi |phase_b + argQ_b + 2 M_b| + sup|d_b| < pi for all t >= 5 (then no other integer is possible: |Im| < pi).  The continued logarithm is
   ell_b = ell1_b + 2 pi i N_b + theta_b (C1 (b)); so ell_b = Log u_b + 2 pi i (N_b - M_b) for all t >= 5. *)
Mprin = Table[Module[{x = bnd[j]["phaseOverPi"] + argQ[j]}, -Round[x/2]], {j, nL}];
kr2 = Global`pkgGet[kr2File];
Print["  principal lifts M_b (tracker order) = ", Mprin, ";  v-kraw2's N (by label) = ", kr2["N"], ";  K_b = N_b - M_b = ", NHyp - Mprin];
chk["CERTIFIED for every t >= 5: pi |phase_b + argQ_b + 2 M_b| + sup|d_b| < pi, so Log u_b = ell1_b + 2 pi i M_b + theta_b (principal) with M_b = (5, 5, 5, 4, 4, 5, 4, 4, 5) in tracker order",
  AllTrue[Range[nL], Abs[bnd[#]["phaseOverPi"] + argQ[#] + 2 Mprin[[#]]] ivPi[[2]] + dBar[[#]] < ivPi[[1]] &] && Mprin === {5, 5, 5, 4, 4, 5, 4, 4, 5}];
chk["these M_b are exactly LR8C1/v-kraw2's principal-log lifts (5 for C-, C+, p1, E5&E6, p7; 4 for E2&E1, E4&E5, E6&E7, p8) and LR8/a1's largeTArgOverPi = phase + argQ + 2 M_b",
  AllTrue[Range[nL], kr2["N"][labT[[#]]] == Mprin[[#]] && crn["corners"][cornerJ[#]]["largeTArgOverPi"] == bnd[#]["phaseOverPi"] + argQ[#] + 2 Mprin[[#]] &]];
chk["RECONCILED: the two conventions are consistent: for t >= 5 the continued logarithm is ell_b = Log u_b + 2 pi i K_b with the integers K = N - M = (-5, 3, 2, 3, 3, 3, 3, 3, 2) (tracker order), the winding of ell_b on (0, 5] relative to the principal branch",
  NHyp - Mprin === {-5, 3, 2, 3, 3, 3, 3, 3, 2}];
(* the C partners: V = (1, k), O = (9, k - 7); |(V - O)/(4 r) - 1| <= epsC for all t >= 5 *)
epsC = partnerEpsHand[s0];
epsBox = partnerEpsBox[bxAll];
Print["  C partners: |(V - O)/(4 r) - 1| <= epsC = ", sci[epsC], " for all t >= 5 (exact series bound; the plain interval evaluation on the one box s in [0, s0] gives the weaker ",
  sci[epsBox], ", without the cancellation of the odd terms);  so O - V = -4 r (1 + eps), |eps| <= epsC: direction -19 pi/20 within arcsin(epsC) = ", sci[ArcSin[N[epsC]]], " rad"];
chk["the structure used by the bound: c_{C+-} = +- r (Q2 + Q4 + Q8), lambda*_{C+-} = (1 +- r)^2, arg r = pi/20, |Q2|, |Q4|, |Q8| = s^2, s^4, s^6, E_1, E_6 of order >= 2; N_6 - N_1 = 7, y_1 - y_6 = -14",
  partnerStructureQ[] && NHyp[[cMinusJ]] - NHyp[[cPlusJ]] == 7 && yJ[cPlusJ] - yJ[cMinusJ] == -14];
chk["CERTIFIED for every t >= 5 and every k: the partner (6, k - 7) of (1, k) is O = V - 4 r (1 + eps) with |eps| <= epsC < 1/100 (distance 4 s (1 +- epsC), direction -19 pi/20 +- arcsin(epsC)); the interval bound agrees (epsC <= epsBox)",
  epsC < 1/100 && epsC <= epsBox];

section["A5  the conditions"];
tb = AbsoluteTime[];
b1list = enumB1[];
Print["  (edge, obstacle) pairs inside the Im windows: ", Length[b1list], ";  edges: ", Total[Length[#["canon"]] + 1 & /@ stringsS], ";  bends: ", Total[Length[#["canon"]] & /@ stringsS]];
chk["the enumeration has no duplicates", DuplicateFreeQ[b1list]];
ownStart = Select[b1list, #[[5]] === {stringOf[#[[1]]]["jo"], stringOf[#[[1]]]["nStart"]} &];
Print["  own-start pairs (the start of the string as an obstacle of a later edge): ", Length[ownStart]];
specs0 = buildSpecs[];
conds0 = Map[compileCond, specs0];
Print["  built ", Length[conds0], " conditions in ", Round[AbsoluteTime[] - tb, 0.1], " s"];
chk["every margin decomposes EXACTLY as M00 + t A + B + Q with an admissible weight", AllTrue[conds0, #["nm"]["ok"] &]];
If[! AllTrue[conds0, #["nm"]["ok"] &], Print["  not ok: ", Take[Map[{#["id"], #["nm"]["why"]} &, Select[conds0, ! #["nm"]["ok"] &]], UpTo[8]]]];
chk["no obstacle lies on the level of an edge end with another l (class same-level-other does not occur)", FreeQ[conds0[[All, "class"]], "same-level-other"]];
chk["every crossing pair is regular: no crossing of order 1/t (C1 = 0, C0 != 0) and none degenerate to all orders in 1/t (C1 = C0 = 0), unlike E6 (20 and 1); and every turn grows like t (T1 != 0)",
  FreeQ[conds0[[All, "class"]], "1/t" | "all orders" | "turn bounded"]];
Print["  classes: ", Tally[{#["kind"], #["class"]} & /@ conds0]];
lastEdgeQ[c_] := c["kind"] === "B1" && c["B"] === "far";
chk["the class 'last edge' consists exactly of the (edge, obstacle) pairs of the nine last edges (lift of 2) -> far end whose obstacle is not a lift of 2",
  Select[conds0, #["class"] === "last edge" &] === Select[conds0, lastEdgeQ[#] && #["O"][[1]] != farJ &] &&
   AllTrue[stringsS, vertIds[#][[-2, 1]] == farJ &]];
(* the leading normalised form F0 = F at t = infinity (explicit part on the box (u, s, v) = (0, 0, 0)), certified interval *)
bInf = boxInf;
F0of[c_] := evalFp[c["nm"], bInf][[1]];
F0s = F0of /@ conds0;
zeroF0 = Pick[conds0, (#[[1]] <= 0 <= #[[2]]) & /@ F0s];
Print["  conditions whose leading normalised form F0 is not certified nonzero: ", Length[zeroF0], If[zeroF0 =!= {}, " " <> ToString[Take[zeroF0[[All, "id"]], UpTo[10]]], ""]];
chk["every condition has a certified nonzero leading normalised form F0 (the t -> infinity limit of M/(t^k s^m)): no margin is degenerate to all orders", zeroF0 === {}];
F0sign = Map[Which[#[[1]] > 0, 1, #[[2]] < 0, -1, True, 0] &, F0s];
conds1 = MapThread[Function[{c, sg}, If[c["sgn"] == 0, Join[c, <|"sgn" -> sg|>], c]], {conds0, F0sign}];
mismatch = Select[Transpose[{conds1, F0sign}], #[[1, "sgn"]] != #[[2]] &];
Print["  fixed expected signs that disagree with F0: ", Length[mismatch], If[mismatch =!= {}, " " <> ToString[Take[Map[{#[[1, "id"]], #[[1, "sgn"]], #[[2]]} &, mismatch], UpTo[10]]], ""]];
chk["(B2) every non-hairpin bend has side x F0 > 0 (the leading turn has the sign of the side); (B1) far-behind F0 < 0, far-beyond F0 > 0", mismatch === {}];
okLead = AllTrue[Transpose[{conds1, F0sign}], Function[x, Module[{c = x[[1]], sg = x[[2]]},
      Switch[{c["kind"], c["class"]},
       {"B1", "regular"}, sg == Sign[c["lead"]["C1"]],
       {"B1", "1/t"}, sg == logSign[c["lead"]["C0vec"]],
       {"B1", "last edge"}, sg == Sign[-(ptLead[c["O"], 0]["L"] - levJ[farJ]) (stringOf[c["string"]]["k0"] - yLead[c["A"], 0])],
       {"B2", "turn ~t"}, sg == Sign[c["lead"]["T1"]],
       {"B2", "turn bounded"}, sg == logSign[c["lead"]["T0vec"]],
       {"A", "bounded"}, sg == Sign[c["mq"]],
       {"B0", "levels"}, sg == Sign[levJ[c["pair"][[1]]] - levJ[c["pair"][[2]]]],
       _, True]]]];
chk["the certified F0 signs equal the exact leading forms: sign(C1) of every regular crossing, sign(-(L_O - 210) dy_edge) of every last-edge pair, sign(T1) of every turn ~t, sign(pi m_q) of every bounded (A) pair, sign(L_a - L_b) of every level pair", okLead];
Print["  degenerate classes (M00 = 0 or a vanishing t-coefficient), weights and F0:"];
Do[Module[{sel = Select[Transpose[{conds1, F0s}], {#[[1, "kind"]], #[[1, "class"]]} === kc &]},
   If[sel =!= {}, Print["    ", kc, ": ", Length[sel], " conditions, weights (k, m) ", Union[{#[[1, "nm", "k"]], #[[1, "nm", "m"]]} & /@ sel],
     ", F0 in [", sci[Min[sel[[All, 2, 1]]]], ", ", sci[Max[sel[[All, 2, 2]]]], "]"]]],
  {kc, {{"A", "same limiting argument"}, {"B0", "C pair"}, {"B1", "plateau"}, {"B1", "1/t"}, {"B1", "all orders"}, {"B2", "turn bounded"}}}];
Do[Module[{c = conds1[[i]]}, If[c["class"] === "same limiting argument" || c["class"] === "C pair",
    Print["    ", c["id"], ": weight t^", c["nm"]["k"], " s^", c["nm"]["m"], ",  F0 = ", N[Mean[F0s[[i]]], 12], ",  expected sign ", c["sgn"]]]], {i, Length[conds1]}];
chk["the node pair: m_16 = 4 sin(pi/20) s + O(s^3) > 0 and Re(ell_1 - ell_6) = 4 cos(pi/20) s + O(s^3) > 0 (F0 equals 4 sin(pi/20), 4 cos(pi/20) to 1e-60)",
  Module[{cm = SelectFirst[Transpose[{conds1, F0s}], #[[1, "id"]] === "arg 1,6 (m)" &], cb = SelectFirst[Transpose[{conds1, F0s}], #[[1, "id"]] === "Re 1 - 6" &]},
   cm[[1, "nm", "m"]] == 1 && cb[[1, "nm", "m"]] == 1 && Abs[N[Mean[cm[[2]]], 150] - N[4 Sin[Pi/20], 150]] < 10^-60 && Abs[N[Mean[cb[[2]]], 150] - N[4 Cos[Pi/20], 150]] < 10^-60 &&
    cm[[1, "sgn"]] == 1 && cb[[1, "sgn"]] == 1]];
(* the second (A) margins 2 pi - sg m, the (S3) partner conditions and the (S4) start conditions *)
condsA2 = Map[compileCond[mkSecondA[#, #["sgn"]]] &, Select[conds1, #["kind"] === "A" &]];
platC = Select[conds1, #["kind"] === "B1" && #["class"] === "plateau" &];
condsS3 = Map[compileCond[mkS3[#]] &, s3Select[conds1]];
condsS4 = Map[compileCond, buildS4[]];
Print["  plateau pairs: ", Length[platC], " (at the C-turn vertices and at the starts of 1 and 6);  (S3) partner conditions: ", Length[condsS3], ";  (S4) start conditions: ", Length[condsS4]];
condsAll = Join[conds1, condsA2, condsS3, condsS4];
F0all = F0of /@ condsAll;
chk["the (A) second margins 2 pi - |m|, the (S3) partner conditions and the (S4) start conditions have certified F0 of the expected sign (S4: direction = sign(L_B - L_A), rotation = sign(y_B - y_A), non-vertical +, C- start partner +)",
  AllTrue[Transpose[{Join[condsA2, condsS3, condsS4], Drop[F0all, Length[conds1]]}], lbSigned[#[[2]], #[[1, "sgn"]]] > 0 &]];
Print["  ALL CONDITIONS: ", Length[condsAll], ";  by kind/class: ", Tally[{#["kind"], #["class"]} & /@ condsAll]];
nonHairpin = Total[Map[Function[st, Count[Range[Length[st["canon"]]], _?(vertIds[st][[#]] =!= vertIds[st][[# + 2]] &)]], stringsS]];
chk["the same-argument conditions: 36 pairs, 72 margins; level order: 36 pairs; the turns: the " <> ToString[nonHairpin] <> " non-hairpin bends; (S3): 2 x 56 C-turns + the start of T[1] = 113; (S4): 3 x 9 + 2 = 29",
  Count[condsAll, _?(#["kind"] === "A" &)] == 72 && Count[condsAll, _?(#["kind"] === "B0" &)] == 36 &&
   Count[condsAll, _?(#["kind"] === "B2" &)] == nonHairpin && Count[condsAll, _?(#["kind"] === "S3" &)] == 113 && Count[condsAll, _?(#["kind"] === "S4" &)] == 29];
hairpins = Flatten[Map[Function[st, Map[{st["label"], #, vertIds[st][[# + 1]]} &, Select[Range[Length[st["canon"]]], vertIds[st][[#]] === vertIds[st][[# + 2]] &]]], stringsS], 1];
Print["  hairpins (string, bend, vertex): ", Map[{#[[1]], #[[2]], idStr[#[[3]]]} &, hairpins]];
chk["the hairpins are the eight bends at (1,1) between two visits of (3,-6) (E6&E7, tracker index 4), one in each string except T[1]; 229 bends, 221 non-hairpin",
  Length[hairpins] == 8 && AllTrue[hairpins, #[[3]] === {1, 1} && vertIds[stringOf[#[[1]]]][[#[[2]]]] === {4, -6} &] && Sort[hairpins[[All, 1]]] === Sort[Rest[labT]] &&
   Total[Length[#["canon"]] & /@ stringsS] == 229 && nonHairpin == 221];

section["A5b  the large-t forms on [5, infinity): sign changes of F_lead(u), u = 1/t in [0, 1/5]"];
(* F_lead = the explicit part of F at s = 0 (the exponentially small terms dropped; psi_j -> s^o_j H_j(0), theta = 0), a polynomial of
   degree <= k in u.  Certified: its sign equals sgn(F0) for all u in [0, 1/5] (bisection in u, depth <= 14).  The exceptions are the
   conditions whose large-t form changes sign at some t >= 5; the certificate (s8-b) then decides the actual sign piece by piece. *)
tb = AbsoluteTime[];
leadOK = Map[leadCertify[#["nm"], #["sgn"], 0, 1/5, 14] &, condsAll];
exc = Pick[condsAll, leadOK, False];
Print["  large-t forms certified of constant sign on [5, infinity): ", Count[leadOK, True], " of ", Length[condsAll], " (", Round[AbsoluteTime[] - tb, 0.1], " s);  exceptions: ", Length[exc]];
leadZero[c_] := Module[{f = leadPoint[c["nm"], #] &, lo = 5, hi = 2000, mid},
   If[Sign[f[lo]] == Sign[f[hi]], Return[None, Module]];
   Do[mid = (lo + hi)/2; If[Sign[f[mid]] == Sign[f[lo]], lo = mid, hi = mid], {60}]; N[(lo + hi)/2, 15]];
excZ = Map[{#, leadZero[#]} &, exc];
Do[Print["    ", x[[1, "id"]], " (", x[[1, "kind"]], ", ", x[[1, "class"]], "): sign ", -x[[1, "sgn"]], " for t < t*, ", x[[1, "sgn"]], " for t > t*, t* = ", x[[2]],
   " (zero of the large-t form)"], {x, excZ}];
chk["every exception has a single zero t* of its large-t form in [5, 2000] (a two-segment sign schedule), or there is no exception", AllTrue[excZ, NumberQ[#[[2]]] &]];
schedOf[c_] := Module[{z = SelectFirst[excZ, #[[1, "id"]] === c["id"] &, None]},
   If[z === None, {{5, Infinity, c["sgn"]}}, Module[{a = Floor[(z[[2]] - 1/20) 100]/100, b = Ceiling[(z[[2]] + 1/20) 100]/100}, {{5, a, -c["sgn"]}, {b, Infinity, c["sgn"]}}]]];
condsAll = Map[Join[#, <|"sched" -> schedOf[#]|>] &, condsAll];
schedSign[c_, tv_] := Module[{sg = Select[c["sched"], #[[1]] <= tv <= #[[2]] &]}, If[sg === {}, 0, sg[[1, 3]]]];
Print["  sign schedules with more than one segment: ", Map[{#["id"], #["sched"]} &, Select[condsAll, Length[#["sched"]] > 1 &]]];
chk["no crossing pair (regular) and no (S3), (S4), (A), (B0) or (B2) condition has a large-t form that changes sign on [5, infinity)",
  FreeQ[Map[{#["kind"], #["class"]} &, exc], {"B1", "regular"} | {"S3", _} | {"S4", _} | {"A", _} | {"B0", _} | {"B2", _}]];

section["A6  the combinatorial type against LR8/b1 (b1-geom.m: numerical skeleton on [6, 20] and its t -> infinity limit)"];
bg = Global`pkgGet[bgeomFile];
chk["b1-geom.m: labels, levels, corners and N as here", bg["labels"] === labT && bg["levels"] === (levJ /@ Range[nL]) && bg["N"] === NHyp && bg["corners"] === (cornerJ /@ Range[nL])];
condBy = GroupBy[Select[condsAll, #["kind"] === "B1" &], {#["string"], #["edge"]} &];
gapOf[j_, nBelow_] := If[MemberQ[{"A2", "A4"}, modelJ[j]], nBelow + NV[[j]], nBelow + NV[[j]] + 1];
(* crossing lift intervals: for every edge and every label whose level lies strictly between the end levels, the lifts below the line are
   those with (sign of c) x (edge direction) < 0; nBelow = the largest of them *)
crossOf[st_, e_] := Module[{ids = vertIds[st], k0 = st["k0"], A, B, LA, LB, dir, rows, js},
   A = ids[[e]]; B = ids[[e + 1]]; LA = ptLead[A, k0]["L"]; LB = ptLead[B, k0]["L"];
   dir = If[B === "far", 1, Sign[LB - LA]];
   rows = Select[condBy[{st["label"], e}], MemberQ[{"regular", "1/t", "all orders"}, #["class"]] &];
   js = Union[#["O"][[1]] & /@ rows];
   {dir, Table[Module[{rj = Select[rows, #["O"][[1]] == j &], below, above},
       below = Select[rj, schedSign[#, 5] dir < 0 &][[All, "O", 2]]; above = Select[rj, schedSign[#, 5] dir > 0 &][[All, "O", 2]];
       If[below === {} || above === {} || Max[below] + 1 != Min[above] || Length[rj] != Length[below] + Length[above],
        Print["  BAD crossing lift interval: ", st["label"], " e", e, " ", labT[[j]], " below ", below, " above ", above]];
       {j, cornerJ[j], gapOf[j, Max[below]], Max[below]}], {j, js}]}];
okCross = True; nCrossInt = 0;
Do[Module[{sk = bg["skeleton"][st["label"]], nb = Length[st["canon"]]},
   If[! (sk["ids"] === Most[vertIds[st]] && sk["sides"] === st["canon"][[All, 2]]), okCross = False; Print["  ids/sides MISMATCH T[", st["label"], "]"]];
   Do[Module[{mine = crossOf[st, e], theirs = sk["edges"][[e]]},
      nCrossInt += Length[mine[[2]]];
      If[! (mine[[1]] == theirs[[1]] && Sort[mine[[2]]] === Sort[theirs[[2]]]),
       okCross = False; Print["  MISMATCH T[", st["label"], "] e", e, ": mine ", mine, "  b1-geom ", theirs]]], {e, nb + 1}]], {st, stringsS}];
chk["every string: b1-geom's vertex ids and sides equal the canonical bend list; every edge: direction and crossing lift intervals {label, corner, gap, nBelow} (expected signs) equal b1-geom's skeleton (" <> ToString[nCrossInt] <> " crossing lift intervals)", okCross];
chk["the number of crossing lift intervals is 582 (LR8/b1 (S1)); no crossing pair is an exception (constant large-t sign)",
  nCrossInt == 582 && FreeQ[exc[[All, "class"]], "regular" | "1/t" | "all orders"]];
vtype[st_, k_] := Module[{ids = vertIds[st], k0 = st["k0"], LP, LV, LN, dIn, dOut},
   LP = ptLead[ids[[k]], k0]["L"]; LV = ptLead[ids[[k + 1]], k0]["L"]; LN = ptLead[ids[[k + 2]], k0]["L"];
   dIn = Sign[LV - LP]; dOut = If[ids[[k + 2]] === "far", 1, Sign[LN - LV]];
   {dIn, dOut, Which[isC[ids[[k + 1]][[1]]], "Cturn", dIn != dOut, "Uturn", True, "pass"]}];
s4Of[st_, cl_] := SelectFirst[condsAll, #["kind"] === "S4" && #["string"] === st["label"] && #["class"] === cl &];
startOf[st_] := Module[{dirS = schedSign[s4Of[st, "direction"], 5], rotS = schedSign[s4Of[st, "rotation"], 5]},
   <|"id" -> vertIds[st][[1]], "j" -> vertIds[st][[1, 1]], "corner" -> cornerJ[vertIds[st][[1, 1]]], "k" -> vertIds[st][[1, 2]] + NV[[vertIds[st][[1, 1]]]],
     "dir" -> If[dirS == 1, "out", "in"], "rot" -> If[dirS == 1, "none", If[rotS == -1, "clockwise", "counterclockwise"]]|>];
okV = AllTrue[stringsS, Function[st, Module[{sk = bg["skeleton"][st["label"]]},
     AllTrue[Range[Length[st["canon"]]], Function[k, Module[{v = sk["verts"][[k]], id = vertIds[st][[k + 1]], ty = vtype[st, k]},
        v["id"] === id && v["j"] == id[[1]] && v["corner"] === cornerJ[id[[1]]] && v["k"] == id[[2]] + NV[[id[[1]]]] && v["side"] == st["canon"][[k, 2]] && v["dIn"] == ty[[1]] &&
         v["dOut"] == ty[[2]] && v["type"] === ty[[3]] && v["hairpin"] === (vertIds[st][[k]] === vertIds[st][[k + 2]])]]] &&
      sk["start"] === startOf[st]]]];
chk["every vertex: id, corner, local lift k = n + N_c, side, dIn, dOut, type (C-turn / U-turn / pass), hairpin; every start: id, corner, local lift, out/in, rotation (from the (S4) signs) -- equal b1-geom's skeleton", okV];
starts = Map[startOf, stringsS];
Print["  starts (label, corner, k, dir, rot): ", Map[{labT[[#["j"]]], #["corner"], #["k"], #["dir"], #["rot"]} &, starts]];
chk["(S4) the starts: outward for 1 (C+, k = 0), 2' (p1, 8), 3' (p8, 7), 4 (E5&E6, 8), 4' (E2&E1, 7), 5 (E4&E5, 7), 6 (C-, 8); inward for 2 (p7, 8) and 3 (E6&E7, 7), both clockwise (first edge in (-pi, -pi/2))",
  Map[{labT[[#["j"]]], #["k"], #["dir"], #["rot"]} &, starts] === {{"1", 0, "out", "none"}, {"2", 8, "in", "clockwise"}, {"2'", 8, "out", "none"}, {"3", 7, "in", "clockwise"},
    {"3'", 7, "out", "none"}, {"4", 8, "out", "none"}, {"4'", 7, "out", "none"}, {"5", 7, "out", "none"}, {"6", 8, "out", "none"}}];
vt = Flatten[Table[vtype[st, k][[3]], {st, stringsS}, {k, Length[st["canon"]]}]];
chk["229 vertices = 56 C-turns + 54 U-turns + 119 passes (LR8/b1 (S1)); 8 hairpins", Length[vt] == 229 && Count[vt, "Cturn"] == 56 && Count[vt, "Uturn"] == 54 && Count[vt, "pass"] == 119];
chk["all 56 C-turns are at lifts (1, k) of C+ with dIn = -1, dOut = +1 and side +1 (counterclockwise)",
  AllTrue[Flatten[Table[If[vtype[st, k][[3]] === "Cturn", {vertIds[st][[k + 1, 1]] == cPlusJ && vtype[st, k][[1]] == -1 && vtype[st, k][[2]] == 1 && st["canon"][[k, 2]] == 1}, {}], {st, stringsS}, {k, Length[st["canon"]]}]], TrueQ]];
(* plateau sides against b1-geom's plateau list at t = 10, 15, 20 (sIn = side of the partner w.r.t. the incoming edge, sOut w.r.t. the outgoing) *)
okP = True; nP = 0;
Do[Module[{st = stringOf[p[[2]]], ids, kk, cin, cout},
    ids = vertIds[st];
    kk = Select[Range[Length[st["canon"]]], ids[[# + 1]] === p[[3]] && st["canon"][[#, 2]] == p[[4]] &];
    If[Length[kk] != 1, okP = False; Print["  plateau row not located: ", p],
     cin = SelectFirst[condBy[{st["label"], kk[[1]]}], #["class"] === "plateau" &];
     cout = SelectFirst[condBy[{st["label"], kk[[1]] + 1}], #["class"] === "plateau" &]; nP++;
     If[! (cin["O"] === p[[5]] && cout["O"] === p[[5]] && schedSign[cin, p[[1]]] == p[[10]] && schedSign[cout, p[[1]]] == p[[11]]), okP = False;
      Print["  PLATEAU MISMATCH ", p, "  mine ", {schedSign[cin, p[[1]]], schedSign[cout, p[[1]]]}]]]],
  {p, bg["plateau"]}];
chk["every C-turn at t = 10, 15, 20: the partner and its sides w.r.t. the incoming and outgoing edges (scheduled signs) equal b1-geom's plateau list (" <> ToString[nP] <> " rows)", okP && nP == 168];
okSC = AllTrue[Flatten[bg["startC"], 1], Function[p, Module[{st = stringOf[p[[2]]], c1},
     c1 = SelectFirst[condBy[{st["label"], 1}], #["class"] === "plateau" &]; c1["O"] === p[[4]] && schedSign[c1, p[[1]]] == p[[9]]]]];
chk["the starts at C (strings 1 and 6, t = 10, 15, 20): the partner and its side w.r.t. the first edge equal b1-geom's startC", okSC && Length[Flatten[bg["startC"], 1]] == 6];
chk["(S3) at every C-turn the partner lies behind the vertex on both legs, and behind the start of T[1]: certified large-t forms of constant sign on [5, infinity) (u_in > 1, u_out < 0)",
  AllTrue[Select[condsAll, #["kind"] === "S3" &], leadCertify[#["nm"], #["sgn"], 0, 1/5, 14] &]];

section["A8  first evaluation: the piece [5, 6] and the tail box [20, infinity) (timing only)"];
tb = AbsoluteTime[]; bx56 = boxPiece[5, 6]; bxT = boxTail[20];
Print["  boxes built in ", Round[AbsoluteTime[] - tb, 0.01], " s"];
tb = AbsoluteTime[];
r56 = Map[certOnBoxS[#, bx56, #["sched"][[1, 3]]] &, condsAll];
t56 = AbsoluteTime[] - tb;
Print["  [5, 6] with the sign of the first segment: ", Count[r56, _?(#["ok"] &)], " of ", Length[condsAll], " certified on the single piece (", Round[t56, 0.1], " s = ",
  Round[1000 t56/Length[condsAll], 0.01], " ms per condition);  not: ", Map[#["id"] &, Pick[condsAll, ! #["ok"] & /@ r56]]];
tb = AbsoluteTime[];
rT = Map[certOnBoxS[#, bxT, #["sched"][[-1, 3]]] &, condsAll];
Print["  tail [20, oo) with the sign of the last segment: ", Count[rT, _?(#["ok"] &)], " of ", Length[condsAll], " certified (", Round[AbsoluteTime[] - tb, 0.1], " s);  not: ",
  Map[#["id"] &, Pick[condsAll, ! #["ok"] & /@ rT]]];
Print["  smallest lower bounds on [5, 6] by class: ", Table[kc -> sci[Min[Pick[r56[[All, "lb"]], ({#["kind"], #["class"]} & /@ condsAll), kc]]], {kc, Union[{#["kind"], #["class"]} & /@ condsAll]}]];
Print["  smallest lower bounds on the tail by class: ", Table[kc -> sci[Min[Pick[rT[[All, "lb"]], ({#["kind"], #["class"]} & /@ condsAll), kc]]], {kc, Union[{#["kind"], #["class"]} & /@ condsAll]}]];
Print["  the 12 smallest on [5, 6]: ", Map[{sci[#[[1]]], #[[2]]} &, Take[SortBy[Transpose[{r56[[All, "lb"]], condsAll[[All, "id"]]}], First], 12]]];

section["A10  controls of the statements of this script (each must be detected)"];
(* (the identity of A1 does not depend on N: y_b contains 2 N_b and the reconstruction subtracts it; its controls alter the canonical log) *)
ctrl["the exact position identity detects a wrong canonical log lambda*: without the i pi of lambda* < 0 at E6&E7 (label 3), and with |lambda*| inverted at p7 (label 2), ell1 - recon is not 0",
  canonL[bnd[4]["ell1"][tsym] - (levJ[4] tsym + avec[4] . {Log[2], Log[3], Log[5]} + I Pi bnd[4]["phaseOverPi"] + psiExact[4, tsym])] =!= 0 &&
   canonL[bnd[2]["ell1"][tsym] - (levJ[2] tsym - avec[2] . {Log[2], Log[3], Log[5]} + I Pi (yJ[2] - 2 NV[[2]]) + psiExact[2, tsym])] =!= 0];
ctrl["the principal-lift bound detects a wrong principal lift: with M_2 + 1, pi |phase + argQ + 2 M| + sup|d| < pi fails",
  ! (Abs[bnd[2]["phaseOverPi"] + argQ[2] + 2 (Mprin[[2]] + 1)] ivPi[[2]] + dBar[[2]] < ivPi[[1]])];
ctrl["the structure check of the partner bound detects exchanged C corrections (sigma -> -sigma)", Module[{sv = sigCV, q}, sigCV = -sigCV; q = partnerStructureQ[]; sigCV = sv; ! q]];
ctrl["the comparison of the certified F0 signs with the bend sides detects one flipped side (the first bend of T[2])",
  Module[{c = SelectFirst[conds1, #["kind"] === "B2" && #["string"] === "2" && #["bend"] == 1 &], i},
   i = Position[conds1[[All, "id"]], c["id"]][[1, 1]]; -c["sgn"] != F0sign[[i]]]];
ctrl["the type comparison detects a shifted crossing lift interval (one nBelow of the first edge of T[6] moved by one)",
  Module[{mine = crossOf[stringOf["6"], 1], theirs = bg["skeleton"]["6"]["edges"][[1]], alt},
   alt = ReplacePart[mine, {2, 1, 4} -> mine[[2, 1, 4]] + 1]; Sort[mine[[2]]] === Sort[theirs[[2]]] && Sort[alt[[2]]] =!= Sort[theirs[[2]]]]];
ctrl["the large-t test detects a sign change on [5, infinity): the synthetic margin Re(t - 6) (F_lead = 1 - 6u, zero at t = 6) is not certified of constant sign; Re(t - 4) is",
  Module[{nm6 = mkMargin["Re", tt - 6, 0, 0], nm4 = mkMargin["Re", tt - 4, 0, 0]}, ! leadCertify[nm6, 1, 0, 1/5, 14] && leadCertify[nm4, 1, 0, 1/5, 14]]];
ctrl["the window inequality detects a window that is too small: with half-width 0 (the edge's own height range) (0 + 1/60) pi > 2 max|d| fails", ! ((0 + 1/60) ivPi[[1]] > 2 Max[dBar])];

section["A9  data"];
condRec[c_] := KeyDrop[c, {"nm", "ms"}];
Global`pkgPut[<|"note" -> "agent c3-one (E8, lr8c23), s8-a.wls: the complete condition list of the E8 stability theorem.  sgn = the sign at t = infinity (certified leading normalised form F0; the bend side for (B2); f < 0 / f > |B - A|^2 for far pairs and (S3); the leading signs for (S4)); sched = the sign schedule {lo, hi, sign} to be certified by s8-b (one segment [5, infinity) unless the large-t form changes sign at some t* >= 5).",
   "NHyp" -> NHyp, "conds" -> Map[condRec, condsAll], "F0" -> Map[N[Mean[#], 12] &, F0of /@ condsAll],
   "weights" -> Map[{#["nm"]["k"], #["nm"]["m"]} &, condsAll], "dBar" -> dBar, "epsC" -> epsC, "Mprincipal" -> Mprin,
   "exceptions" -> Map[{#[[1, "id"]], #[[2]]} &, excZ], "libSha" -> sha256Hex[FileNameJoin[{myDir, "s8-lib.wl"}]]|>, FileNameJoin[{myDir, "data", "s8-conds.m"}]];
Print["  wrote data/s8-conds.m (", Length[condsAll], " conditions), sha256 ", sha256Hex[FileNameJoin[{myDir, "data", "s8-conds.m"}]]];
summaryExit[];
