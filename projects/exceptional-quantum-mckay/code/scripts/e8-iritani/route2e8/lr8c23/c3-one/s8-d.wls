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
(* s8-d.wls -- agent c3-one (E8 stage C3), step D: ASSEMBLY.  Reads data/s8-conds.m (s8-a) and the six certificate parts
   data/s8-cert-{A,B}-p{1,2,3}of3.m (s8-b), binds them by sha256 (record file, library, script), checks that every condition is certified on
   [5, infinity) with its schedule on BOTH covers (A: [5, 20] + tail t >= 20; B: [5, 12] + tail t >= 12), extracts the certified minimal
   normalised margins per class and the combinatorial type (vertex lifts, crossing lift intervals, plateau sides, (S3), (S4)), compares the
   type with LR8/b1's skeleton (b1-geom.m), and writes data/stab-one.m and data/stab-one-type.txt. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s8-lib.wl"}]];
Print["s8-d.wls  ", DateString[], "  ", $Version];
condFile = FileNameJoin[{myDir, "data", "s8-conds.m"}];
shaConds = sha256Hex[condFile]; shaLib = sha256Hex[FileNameJoin[{myDir, "s8-lib.wl"}]]; shaB = sha256Hex[FileNameJoin[{myDir, "s8-b.wls"}]];
Print["  sha256: s8-conds.m ", shaConds, ", s8-lib.wl ", shaLib, ", s8-b.wls ", shaB, ", s8-d.wls ", sha256Hex[FileNameJoin[{myDir, "s8-d.wls"}]]];

section["D0  inputs: the record and the six certificate parts"];
cd = Global`pkgGet[condFile]; recs = cd["conds"]; nAll = Length[recs];
chk["the record holds " <> ToString[nAll] <> " conditions with distinct ids and NHyp = (0, 8, 7, 7, 7, 8, 7, 7, 7)", DuplicateFreeQ[recs[[All, "id"]]] && cd["NHyp"] === NHyp];
grids = {"A", "B"}; T1of = <|"A" -> 20, "B" -> 12|>;
partFile[g_, p_] := FileNameJoin[{myDir, "data", "s8-cert-" <> g <> "-p" <> ToString[p] <> "of3.m"}];
certs = Association[Table[{g, p} -> Global`pkgGet[partFile[g, p]], {g, grids}, {p, 3}]];
partSha = Association[Table[{g, p} -> sha256Hex[partFile[g, p]], {g, grids}, {p, 3}]];
(* the checks of the binding, as functions (the controls of D4 apply them to tampered copies) *)
bindOK[cs_, g_] := AllTrue[cs, #["shaConds"] === shaConds && #["shaLib"] === shaLib && #["shaScript"] === shaB && #["T1"] == T1of[g] && #["nParts"] == 3 && #["grid"] === g &&
      #["verdict"] === "CERTIFIED" && #["NHyp"] === NHyp && #["inputs"]["enc"] === shaExpected[encFile] && #["inputs"]["def"] === shaExpected[defFile] &] && cs[[All, "part"]] === {1, 2, 3};
coverOK[cs_] := Module[{idx = Flatten[cs[[All, "selIdx"]]]}, Sort[idx] === Range[nAll] && DuplicateFreeQ[idx] &&
     Sort[Flatten[cs[[All, "conditions", All, "idx"]]]] === Range[nAll]];
matchOK[all_] := all[[All, "id"]] === recs[[All, "id"]] && all[[All, "sched"]] === recs[[All, "sched"]] && all[[All, "kind"]] === recs[[All, "kind"]] && all[[All, "class"]] === recs[[All, "class"]];
segOK[all_, g_] := AllTrue[all, Function[c, AllTrue[c["segments"], #["fails"] === {} && tilesQ[#["pieces"], #["lo"], Min[#["hi"], T1of[g]]] &] && c["segments"][[-1, "tail"]]["ok"] === True &&
      c["segments"][[All, "sgn"]] === c["sched"][[All, 3]] && c["segments"][[All, "lo"]] === c["sched"][[All, 1]] && c["segments"][[All, "hi"]] === c["sched"][[All, 2]]]];
Do[Module[{cs = Table[certs[{g, p}], {p, 3}], all},
   chk["cover " <> g <> ": the three parts were made from this record, library and script (sha256), with T1 = " <> ToString[T1of[g]] <> ", 3 parts, verdict CERTIFIED", bindOK[cs, g]];
   chk["cover " <> g <> ": the parts are disjoint and together select every condition exactly once", coverOK[cs]];
   all = SortBy[Flatten[cs[[All, "conditions"]], 1], #["idx"] &];
   chk["cover " <> g <> ": every condition record matches the record file (id, kind, class, schedule) in its position", matchOK[all]];
   chk["cover " <> g <> ": every segment of every condition is certified on every piece (no failed piece), its pieces tile [lo, min(hi, " <> ToString[T1of[g]] <> ")] exactly, the tail box [" <> ToString[T1of[g]] <> ", infinity) is certified, and every segment's sign is its scheduled sign",
    segOK[all, g]];
   certAll[g] = all], {g, grids}];
chk["every schedule is the single segment {5, infinity, sign}: no condition changes sign on [5, infinity)", AllTrue[recs, Length[#["sched"]] == 1 && #["sched"][[1, 1 ;; 2]] === {5, Infinity} &]];
kc[c_] := {c["kind"], c["class"]};

section["D1  the certified minimal normalised margins per class (lower bounds of sign * M/(t^k s^m))"];
classMin = Association[Table[Module[{idx = Flatten[Position[kc /@ recs, k]], cA = certAll["A"], cB = certAll["B"], pcsA, pcsB, p56, tlA, tlB, w},
     pcsA = Flatten[Table[Map[Append[#, cA[[i, "id"]]] &, Flatten[cA[[i, "segments", All, "pieces"]], 1]], {i, idx}], 1];
     pcsB = Flatten[Table[Map[Append[#, cB[[i, "id"]]] &, Flatten[cB[[i, "segments", All, "pieces"]], 1]], {i, idx}], 1];
     p56 = Select[pcsA, #[[2]] <= 6 &];
     tlA = Min[Table[cA[[i, "segments", -1, "tail", "lb"]], {i, idx}]]; tlB = Min[Table[cB[[i, "segments", -1, "tail", "lb"]], {i, idx}]];
     w = First[SortBy[pcsA, #[[4]] &]];
     k -> <|"number" -> Length[idx], "weights" -> Union[Table[cA[[i, "weight"]], {i, idx}]], "min56" -> Min[p56[[All, 4]]], "minCoverA" -> w[[4]], "argminA" -> {w[[6]], w[[1]], w[[2]]},
       "minTail20" -> tlA, "minCoverB" -> Min[pcsB[[All, 4]]], "minTail12" -> tlB, "maxRatio" -> Max[Join[pcsA[[All, 5]], pcsB[[All, 5]]]],
       "maxDepth" -> Max[Join[pcsA[[All, 3]], pcsB[[All, 3]]]]|>], {k, Union[kc /@ recs]}]];
Print["  class                                      number  weights        [5,6]      [5,20]     t>=20      [5,12]     t>=12      max R/expl  depth"];
Do[Module[{m = classMin[k]}, Print["  ", StringPadRight[StringRiffle[k, " "], 42], StringPadLeft[ToString[m["number"]], 6], "  ", StringPadRight[ToString[m["weights"]], 14],
    StringPadRight[sci[m["min56"]], 11], StringPadRight[sci[m["minCoverA"]], 11], StringPadRight[sci[m["minTail20"]], 11], StringPadRight[sci[m["minCoverB"]], 11],
    StringPadRight[sci[m["minTail12"]], 11], StringPadRight[sci[m["maxRatio"]], 12], m["maxDepth"]]], {k, Keys[classMin]}];
Print["  binding conditions (smallest certified lower bound on cover A): ", Map[{#[[1]], sci[#[[2]]], #[[3]]} &,
   Take[SortBy[Map[{#, classMin[#]["minCoverA"], classMin[#]["argminA"]} &, Keys[classMin]], #[[2]] &], 5]]];
chk["every class has a positive certified minimum on [5, 20], on the tail t >= 20, on [5, 12] and on the tail t >= 12; no piece needed bisection",
  AllTrue[Values[classMin], #["minCoverA"] > 0 && #["minTail20"] > 0 && #["minCoverB"] > 0 && #["minTail12"] > 0 &] && Max[Values[classMin][[All, "maxDepth"]]] == 0];

section["D1b  the degenerate and the tight margins (certified lower bounds on cover A, leading values F0 of s8-a)"];
F0r = cd["F0"];
minA[i_] := Min[Flatten[certAll["A"][[i, "segments", All, "pieces"]], 1][[All, 4]]];
minA56[i_] := Min[Select[Flatten[certAll["A"][[i, "segments", All, "pieces"]], 1], #[[2]] <= 6 &][[All, 4]]];
tailA[i_] := certAll["A"][[i, "segments", -1, "tail", "lb"]];
posOf[id_] := First[Flatten[Position[recs[[All, "id"]], id]]];
Do[Module[{i = posOf[x[[1]]]}, Print["  ", StringPadRight[x[[1]], 44], " weight t^", cd["weights"][[i, 1]], " s^", cd["weights"][[i, 2]], ":  certified sgn F >= ", sci[minA56[i]], " on [5, 6], ",
     sci[minA[i]], " on [5, 20], ", sci[tailA[i]], " for t >= 20;  F0 = ", N[F0r[[i]], 8], "  (", x[[2]], ")"]],
  {x, {{"arg 1,6 (m)", "node pair: 4 sin(pi/20) = 0.62573786"}, {"Re 1 - 6", "C pair: 4 cos(pi/20) = 3.95075336"}, {"T[6] start (6,1) partner (1,8) (Im)", "= m_16"},
    {"T[6] start (6,1) partner (1,8) (Re)", "= Re(ell_1 - ell_6)"}, {"arg 4',5 (m)", "pi/60 = 0.05235988"}, {"arg 3',4' (m)", "-pi/60"}, {"T[4'] start (4',0)->(5,0) (rotation)", "= Im(ell_5 - ell_4')"}}}];
Module[{pl = Select[Range[nAll], recs[[#, "class"]] === "plateau" &], gr},
  gr = GroupBy[pl, {recs[[#, "at"]], N[recs[[#, "sgn"]] F0r[[#]], 6]} &];
  Print["  plateau pairs (114): groups {at, sgn F0}: ", KeyValueMap[{#1, Length[#2], sci[Min[minA /@ #2]]} &, gr], "  ({group, number, certified min on [5, 20]})"]];
Module[{rg = Select[Range[nAll], recs[[#, "class"]] === "regular" &], sm},
  sm = Take[SortBy[rg, recs[[#, "sgn"]] F0r[[#]] &], 4];
  Print["  regular crossings (1166): the smallest leading values sgn F0 = pi |C1| (vertical distance pi |C1|/|dL| at the crossing level): ",
   Map[{recs[[#, "id"]], "C1 = " <> ToString[recs[[#, "lead", "C1"]], InputForm], N[recs[[#, "sgn"]] F0r[[#]], 6], "dist " <> ToString[N[Pi Abs[recs[[#, "lead", "C1"]]]/Abs[ptLead[recs[[#, "B"]], 0]["L"] - ptLead[recs[[#, "A"]], 0]["L"]], 6]], "certified >= " <> sci[minA[#]]} &, sm]]];
Module[{tu = Select[Range[nAll], recs[[#, "kind"]] === "B2" &], gr},
  gr = GroupBy[tu, Module[{st = stringOf[recs[[#, "string"]]], k = recs[[#, "bend"]], ids}, ids = vertIds[st];
       {cornerJ[ids[[k + 1, 1]]], Which[isC[ids[[k + 1, 1]]], "Cturn", Sign[ptLead[ids[[k + 1]], 0]["L"] - ptLead[ids[[k]], 0]["L"]] != If[ids[[k + 2]] === "far", 1, Sign[ptLead[ids[[k + 2]], 0]["L"] - ptLead[ids[[k + 1]], 0]["L"]]], "Uturn", True, "pass"]}] &];
  Print["  turns (221) by vertex corner and type: {corner, type, number, leading T1 values, certified min of side*T/t on [5, 20]}:"];
  KeyValueMap[Print["    ", #1, "  ", Length[#2], "  T1 in ", Union[recs[[#2, "lead", "T1"]]], "  min ", sci[Min[minA /@ #2]]] &, gr]];

section["D2  the combinatorial type (certified for all t >= 5)"];
bg = Global`pkgGet[bgeomFile];
chk["sha256 of b1-geom.m", sha256Hex[bgeomFile] === shaExpected[bgeomFile]];
gapOf[j_, nBelow_] := If[MemberQ[{"A2", "A4"}, modelJ[j]], nBelow + NV[[j]], nBelow + NV[[j]] + 1];
cornerShort[j_] := StringReplace[cornerJ[j], {"E2&E1" -> "E21", "E4&E5" -> "E45", "E5&E6" -> "E56", "E6&E7" -> "E67"}];
recBy = GroupBy[Select[recs, #["kind"] === "B1" &], {#["string"], #["edge"]} &];
sideRec[r_] := If[Length[r["sched"]] == 1, r["sched"][[1, 3]], r["sched"]];
s4Rec[lab_, cl_] := Select[recs, #["kind"] === "S4" && #["string"] === lab && #["class"] === cl &];
typeOf[st_] := Module[{ids = vertIds[st], k0 = st["k0"], nb = Length[st["canon"]], edges, verts, start, dirS, rotS, cC},
   dirS = sideRec[First[s4Rec[st["label"], "direction"]]]; rotS = sideRec[First[s4Rec[st["label"], "rotation"]]];
   start = <|"id" -> ids[[1]], "j" -> ids[[1, 1]], "corner" -> cornerJ[ids[[1, 1]]], "k" -> ids[[1, 2]] + NV[[ids[[1, 1]]]],
     "dir" -> If[dirS == 1, "out", "in"], "rot" -> If[dirS == 1, "none", If[rotS == -1, "clockwise", "counterclockwise"]], "rotSign" -> rotS,
     "nonVertical" -> (sideRec[First[s4Rec[st["label"], "non-vertical"]]] == 1),
     "partner" -> Module[{p = SelectFirst[recBy[{st["label"], 1}], #["class"] === "plateau" && #["at"] === "A" &, None]}, If[p === None, None, {p["O"], sideRec[p]}]]|>;
   edges = Table[Module[{A = ids[[e]], B = ids[[e + 1]], dir, rows, js},
      dir = If[B === "far", 1, Sign[ptLead[B, k0]["L"] - ptLead[A, k0]["L"]]];
      rows = Select[recBy[{st["label"], e}], #["class"] === "regular" &];
      js = SortBy[Union[#["O"][[1]] & /@ rows], dir levJ[#] &];
      (* the lifts of a C label whose vertical line the edge crosses (only the first edge of T[6]: the C+ line at the start): the sides of the
         same-level and plateau pairs of that label *)
      (* an edge from a C- vertex upward crosses the C+ line, which lies to the right of the C- line (Re ell_1 > Re ell_6: the certified C pair
         of (B0)); an edge at C+ never crosses the C- line (it lies behind, to the left) *)
      cC = If[A =!= "far" && A[[1]] == cMinusJ && dir == 1, Module[{rc},
          rc = Select[recBy[{st["label"], e}], #["O"][[1]] == cPlusJ && MemberQ[{"same-level", "plateau"}, #["class"]] &];
          <|"label" -> labT[[cPlusJ]], "nBelow" -> Max[Select[rc, sideRec[#] dir < 0 &][[All, "O", 2]]], "nAbove" -> Min[Select[rc, sideRec[#] dir > 0 &][[All, "O", 2]]]|>], None];
      <|"edge" -> e, "A" -> A, "B" -> B, "dir" -> dir, "Ccross" -> cC,
        "crossings" -> Table[Module[{rj = Select[rows, #["O"][[1]] == j &], nBelow},
           nBelow = Max[Select[rj, sideRec[#] dir < 0 &][[All, "O", 2]]];
           <|"label" -> labT[[j]], "j" -> j, "corner" -> cornerJ[j], "nBelow" -> nBelow, "gap" -> gapOf[j, nBelow],
             "consistent" -> (AllTrue[rj, (sideRec[#] dir < 0) == (#["O"][[2]] <= nBelow) &])|>], {j, js}]|>], {e, nb + 1}];
   verts = Table[Module[{V = ids[[k + 1]], P = ids[[k]], Nx = ids[[k + 2]], dIn, dOut, ty, pin, pout, s3in, s3out},
      dIn = Sign[ptLead[V, k0]["L"] - ptLead[P, k0]["L"]]; dOut = If[Nx === "far", 1, Sign[ptLead[Nx, k0]["L"] - ptLead[V, k0]["L"]]];
      ty = Which[isC[V[[1]]], "Cturn", dIn != dOut, "Uturn", True, "pass"];
      If[ty === "Cturn",
       pin = SelectFirst[recBy[{st["label"], k}], #["class"] === "plateau" && #["at"] === "B" &];
       pout = SelectFirst[recBy[{st["label"], k + 1}], #["class"] === "plateau" && #["at"] === "A" &];
       s3in = SelectFirst[recs, #["kind"] === "S3" && #["id"] === pin["id"] <> " (beyond)" &, None];
       s3out = SelectFirst[recs, #["kind"] === "S3" && #["id"] === pout["id"] <> " (behind)" &, None]];
      <|"bend" -> k, "id" -> V, "j" -> V[[1]], "side" -> st["canon"][[k, 2]], "corner" -> cornerJ[V[[1]]], "k" -> V[[2]] + NV[[V[[1]]]], "dIn" -> dIn, "dOut" -> dOut, "type" -> ty,
        "hairpin" -> (P === Nx),
        "plateau" -> If[ty === "Cturn", <|"partner" -> pin["O"], "sideIn" -> sideRec[pin], "sideOut" -> sideRec[pout],
            "behindBoth" -> (s3in =!= None && s3out =!= None && s3in["sched"] === {{5, Infinity, 1}} && s3out["sched"] === {{5, Infinity, -1}})|>, None]|>], {k, nb}];
   <|"label" -> st["label"], "k0" -> k0, "start" -> start, "edges" -> edges, "verts" -> verts|>];
types = Association[Map[#["label"] -> typeOf[#] &, stringsS]];
chk["every crossing lift interval is consistent (the lifts below the line are exactly those n <= nBelow, inside the window)",
  AllTrue[Flatten[Values[types][[All, "edges", All, "crossings"]]], #["consistent"] &]];
chk["every C-turn has its partner behind the vertex on both legs, certified on [5, infinity) ((S3): f > |B - A|^2 on the incoming edge, f < 0 on the outgoing)",
  AllTrue[Select[Flatten[Values[types][[All, "verts"]]], #["type"] === "Cturn" &], #["plateau"]["behindBoth"] &]];
typeMatch[types_, skel_] := AllTrue[stringsS, Function[st, Module[{ty = types[st["label"]], sk = skel[st["label"]]},
     KeyTake[ty["start"], {"id", "j", "corner", "k", "dir", "rot"}] === sk["start"] &&
      AllTrue[Range[Length[ty["edges"]]], Function[e, ty["edges"][[e, "dir"]] == sk["edges"][[e, 1]] &&
          Sort[Map[{#["j"], #["corner"], #["gap"], #["nBelow"]} &, ty["edges"][[e, "crossings"]]]] === Sort[sk["edges"][[e, 2]]]]] &&
      AllTrue[Range[Length[ty["verts"]]], Function[k, Module[{v = ty["verts"][[k]], w = sk["verts"][[k]]},
          KeyTake[v, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] === w]]]]]];
chk["the certified combinatorial type equals LR8/b1's skeleton (b1-geom.m) field by field: every start (id, label, corner, local lift, out/in, rotation), every edge (direction; crossing lift intervals {label, corner, gap, nBelow}), every vertex (id, label, corner, local lift, side, dIn, dOut, type, hairpin)",
  typeMatch[types, bg["skeleton"]]];
counts = <|"starts" -> Length[types], "crossings" -> Length[Flatten[Values[types][[All, "edges", All, "crossings"]]]],
   "vertices" -> Length[Flatten[Values[types][[All, "verts"]]]], "Cturns" -> Count[Flatten[Values[types][[All, "verts"]]], _?(#["type"] === "Cturn" &)],
   "Uturns" -> Count[Flatten[Values[types][[All, "verts"]]], _?(#["type"] === "Uturn" &)], "passes" -> Count[Flatten[Values[types][[All, "verts"]]], _?(#["type"] === "pass" &)],
   "hairpins" -> Count[Flatten[Values[types][[All, "verts"]]], _?(#["hairpin"] &)]|>;
Print["  counts: ", counts, ";  b1-geom: ", bg["counts"]];
chk["counts: 9 starts, 582 crossing lift intervals, 229 vertices = 56 C-turns + 54 U-turns + 119 passes, 8 hairpins (= b1-geom's counts); 874 events = 9 + 582 + 2 x 54 + 119 + 56",
  Sort[Normal[counts]] === Sort[Normal[bg["counts"]]] && counts["starts"] + counts["crossings"] + 2 counts["Uturns"] + counts["passes"] + counts["Cturns"] == 874];
platRowsOf[types_] := Flatten[Table[Map[{st["label"], #["bend"], #["id"], #["side"], #["plateau"]} &, Select[types[st["label"]]["verts"], #["type"] === "Cturn" &]], {st, stringsS}], 1];
platConstQ[rows_] := Length[rows] == 56 && AllTrue[rows, #[[5, "sideIn"]] === 1 && #[[5, "sideOut"]] === -1 &];
platRows = platRowsOf[types];
Print["  plateau sides (sideIn, sideOut) at the 56 C-turns: ", Tally[Map[{#[[5, "sideIn"]], #[[5, "sideOut"]]} &, platRows]]];
chk["the plateau sides are constant on [5, infinity) at all 56 C-turns: +1 w.r.t. the incoming edge, -1 w.r.t. the outgoing edge (the partner lies to the left of the incoming leg and to the right of the outgoing leg)",
  platConstQ[platRows]];
startPartners = Map[{#["label"], #["start"]["id"], #["start"]["partner"]} &, Values[types]];
Print["  partners at the starts at C: ", Select[startPartners, #[[3]] =!= None &]];
chk["the starts at C: the partner (9,-7) of the start (1,0) of T[1] lies on the side -1 of the first edge (and behind the start, (S3)); the partner (1,8) of the start (9,1) of T[6] on the side +1 (and in the open first quadrant at the start, (S4)), both for all t >= 5",
  Select[startPartners, #[[3]] =!= None &] === {{"1", {1, 0}, {{9, -7}, -1}}, {"6", {9, 1}, {{1, 8}, 1}}} &&
   AllTrue[Select[recs, #["kind"] === "S4" && #["class"] === "C-start partner" &], #["sched"] === {{5, Infinity, 1}} &]];
cc6 = types["6"]["edges"][[1, "Ccross"]];
Print["  the first edge of T[6] crosses the vertical line of C+ between the lifts (1, ", cc6["nBelow"], ") and (1, ", cc6["nAbove"], ")"];
chk["(S2) the only edge that crosses the line of a C label is the first edge of T[6], which crosses the C+ line inside the start, between (1,7) and (1,8) (local lifts 7 and 8)",
  cc6["nBelow"] == 7 && cc6["nAbove"] == 8 && Count[Flatten[Values[types][[All, "edges"]]], _?(#["Ccross"] =!= None &)] == 1];
chk["(S4) every first edge is non-vertical, | |theta| - pi/2 | > pi/4 for all t >= 5 (so b1's > 1/2 and b2's > pi/4 hold); the inward starts 2 and 3 turn clockwise",
  AllTrue[Values[types], #["start"]["nonVertical"] &] && Map[{#["label"], #["start"]["dir"], #["start"]["rot"]} &, Select[Values[types], #["start"]["dir"] === "in" &]] === {{"2", "in", "clockwise"}, {"3", "in", "clockwise"}}];

section["D4  controls of the assembly (tampered copies, in memory; each must be detected)"];
Module[{cs = Table[certs[{"A", p}], {p, 3}], cs2},
  cs2 = ReplacePart[cs, {2, "shaConds"} -> StringReplace[cs[[2, "shaConds"]], "8" -> "9"]];
  ctrl["the binding detects a part made from another record file (shaConds of part 2 of cover A altered)", bindOK[cs, "A"] && ! bindOK[cs2, "A"]];
  cs2 = ReplacePart[cs, {3, "verdict"} -> "FAILED"];
  ctrl["the binding detects a part whose run did not certify (verdict of part 3 of cover A set to FAILED)", ! bindOK[cs2, "A"]];
  cs2 = ReplacePart[cs, {3, "selIdx"} -> Most[cs[[3, "selIdx"]]]];
  cs2 = ReplacePart[cs2, {3, "conditions"} -> Most[cs[[3, "conditions"]]]];
  ctrl["the coverage test detects a missing condition (the last condition of part 3 of cover A dropped)", coverOK[cs] && ! coverOK[cs2]]];
Module[{all = certAll["A"], a2},
  a2 = ReplacePart[all, {1, "segments", 1, "tail", "ok"} -> False];
  ctrl["the segment test detects a tail box that was not certified (cover A, first condition)", segOK[all, "A"] && ! segOK[a2, "A"]];
  a2 = ReplacePart[all, {17, "segments", 1, "pieces"} -> Delete[all[[17, "segments", 1, "pieces"]], 3]];
  ctrl["the segment test detects a gap in a cover (cover A, condition 17, third piece removed)", ! segOK[a2, "A"]];
  a2 = ReplacePart[all, {5, "segments", 1, "sgn"} -> -all[[5, "segments", 1, "sgn"]]];
  ctrl["the segment test detects a segment certified with the wrong sign (cover A, condition 5)", ! segOK[a2, "A"]]];
Module[{sk2 = bg["skeleton"]},
  sk2["2"] = ReplacePart[sk2["2"], {"verts", 3, "k"} -> sk2["2"]["verts"][[3]]["k"] + 1];
  ctrl["the type comparison detects a wrong vertex lift in the skeleton (string 2, vertex 3, k + 1)", ! typeMatch[types, sk2]]];
Module[{sk2 = bg["skeleton"]},
  sk2["4"] = ReplacePart[sk2["4"], {"edges", 1, 2, 1, 3} -> sk2["4"]["edges"][[1, 2, 1, 3]] + 1];
  ctrl["the type comparison detects a wrong gap of a crossing in the skeleton (string 4, edge 1, first crossing, gap + 1)", ! typeMatch[types, sk2]]];
Module[{rows2 = ReplacePart[platRows, {7, 5, "sideIn"} -> {{5, 6, -1}, {13/2, Infinity, 1}}]},
  ctrl["the plateau-constancy test detects a side that changes (a two-segment schedule at the seventh C-turn)", ! platConstQ[rows2]]];

section["D3  data/stab-one.m and data/stab-one-type.txt"];
canon[r_] := Module[{base = <|"kind" -> r["kind"], "class" -> r["class"], "id" -> r["id"], "expectedSign" -> r["sgn"], "schedule" -> r["sched"]|>},
   Join[base, Switch[r["kind"],
     "B1" | "S3", <|"string" -> r["string"], "edge" -> r["edge"], "A" -> r["A"], "B" -> r["B"], "obstacle" -> r["O"],
       "margin" -> Switch[r["alt"], "c", "c = Im[(O - A) conj(B - A)]", "fb", "f = Re[(O - A) conj(B - A)]", "fa", "f - |B - A|^2 = Re[(O - B) conj(B - A)]"]|>,
     "B2", <|"string" -> r["string"], "bend" -> r["bend"], "at" -> r["at"], "side" -> r["side"], "margin" -> "T = Im[(V_{k+1} - V_k) conj(V_k - V_{k-1})]"|>,
     "A", <|"pair" -> labT[[r["pair"]]], "n" -> r["n"], "margin" -> If[r["alt"] === "m", "m_ab = Im(ell_a - ell_b) - 2 pi n_ab", "2 pi - sign * m_ab"]|>,
     "B0", <|"pair" -> labT[[r["pair"]]], "margin" -> "Re(ell_a - ell_b)"|>,
     "S4", <|"string" -> r["string"], "edge" -> 1, "A" -> r["A"], "B" -> r["B"], "obstacle" -> Lookup[r, "O", None],
       "margin" -> Switch[r["alt"], "dir", "Re(B - A)", "rot", "Im(B - A)", "nv", "|Re(B - A)| - |Im(B - A)| = Re((sR + i sI)(B - A))", "pRe", "Re(O - A)", "pIm", "Im(O - A)"]|>]]];
sideStr[x_] := If[IntegerQ[x], ToString[x], StringRiffle[Map[ToString[#[[3]]] <> " on [" <> ToString[#[[1]], InputForm] <> ", " <> If[#[[2]] === Infinity, "oo", ToString[#[[2]], InputForm]] <> "]" &, x], " / "]];
typeText = StringRiffle[Map[Function[ty, ty["label"] <> ": start " <> idStr[ty["start"]["id"]] <> " " <> ty["start"]["corner"] <> " k=" <> ToString[ty["start"]["k"]] <> " " <> ty["start"]["dir"] <>
      If[ty["start"]["dir"] === "in", " " <> ty["start"]["rot"], ""] <>
      If[ty["start"]["partner"] === None, "", " [partner " <> idStr[ty["start"]["partner"][[1]]] <> " side " <> ToString[ty["start"]["partner"][[2]]] <> "]"] <>
      StringJoin[Table[" | " <> If[ty["edges"][[e, "dir"]] == 1, "up", "dn"] <> If[ty["edges"][[e, "crossings"]] === {}, "", " [" <> StringRiffle[Map[cornerShort[#["j"]] <> ":" <> ToString[#["gap"]] &, ty["edges"][[e, "crossings"]]], " "] <> "]"] <>
         If[ty["edges"][[e, "Ccross"]] =!= None, " [C+ line between (1," <> ToString[ty["edges"][[e, "Ccross"]]["nBelow"]] <> ") and (1," <> ToString[ty["edges"][[e, "Ccross"]]["nAbove"]] <> ")]", ""] <>
         If[e <= Length[ty["verts"]], Module[{v = ty["verts"][[e]]}, " | " <> idStr[v["id"]] <> If[v["side"] == 1, "+", "-"] <> " " <> v["corner"] <> " k=" <> ToString[v["k"]] <> " " <> v["type"] <>
            If[v["hairpin"], "(hairpin)", ""] <> If[v["type"] === "Cturn", " [partner " <> idStr[v["plateau"]["partner"]] <> " in " <> sideStr[v["plateau"]["sideIn"]] <> " out " <> sideStr[v["plateau"]["sideOut"]] <> " behind]", ""]], " | far"],
        {e, Length[ty["edges"]]}]]], Values[types]], "\n"];
Global`pkgExport[FileNameJoin[{myDir, "data", "stab-one-type.txt"}], "E8 (lr8c23, c3-one): the combinatorial type of the nine canonical strings, CERTIFIED for every t >= 5 (given the hypothesis N = (0, 8, 7, 7, 7, 8, 7, 7, 7) and C1's enclosures).  Labels as in the tracker: (j, n) printed with the label of j; corners E21 = E2&E1, E45 = E4&E5, E56 = E5&E6, E67 = E6&E7; per edge up/dn [corner:gap of each crossing in order]; per vertex (label,n)side corner k type [C partner, its side w.r.t. the incoming and outgoing edge, behind both legs]; gap convention of LR8/b1: A1/A3 gap n between the lifts n-1 and n, A2/A4 gap n between n and n+1.\n\n" <> typeText <> "\n", "Text"];
pieceStatus = Flatten[Table[Module[{gp = certs[{g, 1}]["gridPts"]},
     Join[Table[<|"cover" -> g, "piece" -> {gp[[i]], gp[[i + 1]]}, "status" -> "CERTIFIED-LOCAL", "parts" -> Table["s8-cert-" <> g <> "-p" <> ToString[p] <> "of3.m (sha256 " <> partSha[{g, p}] <> ")", {p, 3}]|>, {i, Length[gp] - 1}],
      {<|"cover" -> g, "piece" -> {T1of[g], Infinity}, "status" -> "CERTIFIED-LOCAL", "parts" -> Table["s8-cert-" <> g <> "-p" <> ToString[p] <> "of3.m (sha256 " <> partSha[{g, p}] <> ")", {p, 3}]|>}]], {g, grids}], 1];
Global`pkgPut[<|"note" -> "agent c3-one (E8 stage C3, workflow lr8c23, first implementation, 16 Oct 2026): the E8 analogue of thm:E6Istab for every t >= 5 under the hypothesis N = NHyp (tracker order 1, 2, 2', 3, 3', 4, 4', 5, 6) and C1's enclosures (files of record e8-enclosures-t5.m 6afcd0bb).  conditions: every condition in canonical form (kind, class, id, string, edge, A, B, obstacle (c, n) as tracker index and lift, or pair, or bend; the margin) with its expected sign (the sign at t = infinity) and its certified sign schedule {lo, hi, sign} (every schedule is the single segment [5, infinity)); classMinima: certified lower bounds of sign * M/(t^k s^m) per class (on [5, 6], on [5, 20], on the tail t >= 20, on [5, 12], on the tail t >= 12) and the largest error-to-margin ratio; type: the combinatorial type (starts with direction, rotation, non-verticality and the C partners, edges with crossing lift intervals {label, corner, nBelow, gap} and the C+ line crossing of the first edge of T[6], vertices with local lifts, sides, types, plateau sides and the (S3) property), certified for all t >= 5, equal to LR8/b1's skeleton; pieces: the status of every piece of the two covers (all CERTIFIED-LOCAL); epsC: |(V - O)/(4 r) - 1| <= epsC for every C partner and every t >= 5.",
   "hypotheses" -> <|"NHyp" -> NHyp, "trackerOrder" -> labT, "enclosures" -> "LR8C1/post-s3/bind/asm/out/e8-enclosures-t5.m (sha256 6afcd0bb...)", "strings" -> "F e8-defdata.m (sha256 cf25a987...)"|>,
   "conditions" -> Map[canon, recs], "classMinima" -> Map[Map[If[NumericQ[#], N[#, 10], #] &, #] &, classMin], "type" -> types, "counts" -> counts,
   "pieces" -> pieceStatus, "exceptions" -> {}, "epsC" -> cd["epsC"], "Mprincipal" -> cd["Mprincipal"], "dBar" -> N[cd["dBar"], 10],
   "conditionCounts" -> Tally[kc /@ recs],
   "files" -> <|"s8-conds.m" -> shaConds, "s8-lib.wl" -> shaLib, "s8-b.wls" -> shaB, "certParts" -> KeyMap[StringRiffle[{#[[1]], ToString[#[[2]]]}, "-p"] &, partSha]|>,
   "scripts" -> {"s8-lib.wl", "s8-a.wls", "s8-b.wls (covers A and B, 3 parts each)", "s8-c.wls (controls, 3 parts)", "s8-n.wls (numerical sanity)", "s8-d.wls (this assembly)"}|>,
  FileNameJoin[{myDir, "data", "stab-one.m"}]];
Print["  wrote data/stab-one.m (sha256 ", sha256Hex[FileNameJoin[{myDir, "data", "stab-one.m"}]], ") and data/stab-one-type.txt (sha256 ", sha256Hex[FileNameJoin[{myDir, "data", "stab-one-type.txt"}]], ")"];
Print[typeText];
summaryExit[];
