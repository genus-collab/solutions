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
(* st8-a.wls -- agent c3-two (E8 stage C3, the SECOND, INDEPENDENT implementation): certificate of the stability conditions
   (A), (B0), (B1) including every own-start pair, (B2), the edge directions and the start conditions (S4) of the nine canonical
   strings of E8, for ALL t >= 5, under the hypothesis N = (0,8,7,7,7,8,7,7,7) (tracker order) and the C1 enclosure lemma.
   Arguments: T1 (default 12): the cover is the half-unit pieces of [5, T1] (bisected up to 4 times where needed) and the tail box
   of all t >= T1.  Second argument: "full" (default), "noctl" (skips the controls; development only) or "pilot" (certifies every
   condition on the first piece [5, 11/2] and on the tail only, measures, and stops WITHOUT a verdict).
   Inputs (read only): the certified run's defdata (strings), the C1 files of record, LR8/a1's corner table, LR8/b2's skeleton
   (b2-geom.m, b2-skeleton.txt) and event table (b2-events.txt) for the expected signs, C1's 400-digit roots (sanity only).
   Writes data/stab-two-T<T1>.m in this folder. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "st8-lib.wl"}]];
argv = Rest[$ScriptCommandLine];
T1 = If[Length[argv] >= 1, ToExpression[argv[[1]]], 12];
mode = If[Length[argv] >= 2, argv[[2]], "full"];
doCtl = mode === "full";
Print["st8-a.wls  ", DateString[], "  ", $Version, "   T1 = ", T1, "   mode = ", mode];

(* ============================== S0 inputs ============================== *)
section["S0  inputs and their hashes"];
check["defdata is the certified run's pinned file (sha256 cf25a987...) and is listed with this hash in CODE-SHA256SUMS.txt (anchor sha256 0e43a0cc...)",
  sha256[fDef] === shaDef && sha256[fAnchor] === shaAnchor && StringContainsQ[Global`pkgImport[fAnchor, "Text"], shaDef]];
check["C1 files of record: e8-enclosures-t5.m (6afcd0bb...) and e8-enclosures-compact-t5.m (120d2e87...)", sha256[fEnc] === shaEnc && sha256[fEncC] === shaEncC];
check["LR8/a1 corner table e8-corners.m (05571af1...)", sha256[fCor] === shaCor];
check["LR8/b2 skeleton files: b2-geom.m (3b232e18...), b2-skeleton.txt (d29ae57c...), b2-events.txt (89e30c98...)",
  sha256[fGeo] === shaGeo && sha256[fSkel] === shaSkel && sha256[fEv] === shaEv];
check["C1's numerical truth steps156-c-truth.m (4759de43...; sanity only)", sha256[fTruth] === shaTruth];
defd = Global`pkgGet[fDef];
corT = Global`pkgGet[fCor];
geo = Global`pkgGet[fGeo];
check["T1 is an integer or half-integer >= 8", IntegerQ[2 T1] && T1 >= 8];
Print["  C1 statement status: ", encData["statementStatus"]];
check["C1 file of record: status UNCONDITIONAL (S_3 bound), t0 = 5", StringStartsQ[encData["statementStatus"], "UNCONDITIONAL"] && encData["t0"] === 5];

(* ============================== S1 library sanity (numerical, not certificates) ============================== *)
section["S1  library sanity (numerical containment at 100 digits; NOT certificates)"];
check["pi, log 2, log 3, log 5 enclosures contain the 100-digit values, widths < 2^-195",
  inIv[piI, N[Pi, 100]] && inIv[lg2I, N[Log[2], 100]] && inIv[lg3I, N[Log[3], 100]] && inIv[lg5I, N[Log[5], 100]] &&
   Max[Max[#] - Min[#] & /@ {piI, lg2I, lg3I, lg5I}] < 2^-195];
check["phase table: rectangle k contains e^{i pi k/60} (k = 0..119), widths < 2^-190",
  AllTrue[Range[0, 119], inRect[phTab[[# + 1]], N[Exp[I Pi #/60], 100]] &] && Max[Flatten[Map[Max[#] - Min[#] &, phTab, {2}]]] < 2^-190];
check["e^{-x} enclosures contain the 100-digit values (x = 5/2, 11/4, 6, 10, 0)", AllTrue[{5/2, 11/4, 6, 10, 0}, inIv[expNeg[#], N[Exp[-#], 100]] &]];
check["g(z) = Log(1+z)/z enclosure contains the value at z = (3 - 2i)/40", inRect[gRect[cPt[(3 - 2 I)/40]], N[Log[1 + (3 - 2 I)/40]/((3 - 2 I)/40), 100]]];
psiNum[j_, t_] := Module[{sv = Exp[-t/2], c},
   c = cQ[[j]] /. {qq[k_] :> Exp[I Pi marks[[k]]/60] sv^(2 ddv[[k]]), rr -> Exp[I Pi/20] sv};
   N[Log[1 + c] + If[model[[j]] === "C", 2 Log[1 + sigC[[j]] Exp[I Pi/20] sv], 0], 100]];
check["H_j rectangles on the point s = e^{-5} contain psi_j(10)/s^{o_j} for all nine labels",
  AllTrue[Range[9], Function[j, Module[{sI = expNeg[5]}, inRect[Hrect[j, sI], psiNum[j, 10]/N[Exp[-5], 100]^oo[[j]]]]]]];

(* ============================== S2 data ============================== *)
section["S2  data: typed constants against the C1 file and LR8/a1's corner table; the strings"];
bd = encData["bounds"];
check["C1 file: tracker order, labels and corners = mine", encData["trackerOrder"] === labs && (bd[#]["corner"] & /@ labs) === corn &&
   (encData["cornerOfLabel"][#] & /@ labs) === corn];
check["C1 file: levels, phases (phaseOverPi), models = mine", (bd[#]["level"] & /@ labs) === Lv && (bd[#]["phaseOverPi"] & /@ labs) === phq &&
   (bd[#]["model"] & /@ labs) === model];
check["C1 file: log lambda*_can = l_j + i pi arg_j exactly at the arm corners (exp of the real part and the imaginary part), 2 Log(1 +- r) at C+-",
  AllTrue[Range[9], Function[j, Module[{ll = bd[labs[[j]]]["logLamStarCan"]},
     If[model[[j]] === "C", ll === 2 Log[1 + sigC[[j]] Global`r],
      Simplify[Exp[ll - I Pi argq[[j]]] == 2^lvec[[j, 1]] 3^lvec[[j, 2]] 5^lvec[[j, 3]]] && Simplify[Im[ll] == Pi argq[[j]]]]]]]];
check["C1 file: first corrections c_b = mine (Qv -> qq, r -> rr), and g_b = (5/2, 2, 3, 2, 4, 2, 2, 2, 5/2)",
  AllTrue[Range[9], Expand[(bd[labs[[#]]]["c"] /. {Global`Qv -> qq, Global`r -> rr}) - cQ0[[#]]] === 0 &] && (bd[#]["g"] & /@ labs) === gTyped];
check["C1 file: c_b along the path (cAlongPathS) = my terms coef e^{i pi q} s^e", AllTrue[Range[9], Function[j,
    Simplify[ExpToTrig[Expand[bd[labs[[j]]]["cAlongPathS"] - Total[Map[#[[1]] Exp[I Pi #[[2]]] Global`s^#[[3]] &, cTerms[[j]]]]]]] === 0]]];
check["o_j = (1, 2, 4, 2, 6, 2, 2, 2, 1); every E_j has non-negative rational coefficients and exponents >= 2 g_j >= o_j",
  oo === {1, 2, 4, 2, 6, 2, 2, 2, 1} && AllTrue[Range[9], Function[j, AllTrue[epRules[[j]],
      (#[[1, 1]] >= 2 gTyped[[j]] >= oo[[j]] && (Head[#[[2]]] === Integer || Head[#[[2]]] === Rational) && #[[2]] >= 0) &]]]];
check["C1 file: the ell1 Functions agree with my positions at t = 7 (60 digits; sanity of the transcription)",
  AllTrue[Range[9], Function[j, Module[{t = 7, mine},
     mine = Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi (phq[[j]] + argq[[j]]) + psiNum[j, 7];
     Abs[N[bd[labs[[j]]]["ell1"][t] - mine, 60]] < 10^-50]]]];
corC = corT["corners"];
check["LR8/a1 corner table: label (labelOfCorner), level, phaseOverPi, lambda*, c and Nb (= the hypothesis N) agree with my data",
  AllTrue[Range[9], Function[j, Module[{cr = corC[corn[[j]]]},
     cr["label"] === labs[[j]] && corT["labelOfCorner"][corn[[j]]] === labs[[j]] && cr["level"] === Lv[[j]] && cr["phaseOverPi"] === phq[[j]] &&
      cr["Nb"] === hypN[[j]] && Expand[(cr["c"] /. {Global`Qv -> qq, Global`r -> rr}) - cQ0[[j]]] === 0 &&
      If[model[[j]] === "C", Expand[cr["lambdaStar"] - (1 + sigC[[j]] Global`r)^2] === 0, cr["lambdaStar"] === (-1)^argq[[j]] 2^lvec[[j, 1]] 3^lvec[[j, 2]] 5^lvec[[j, 3]]]]]]];
yv0 = Table[yOf[j], {j, 9}];
Print["  y_j = phase + arg + 2 N_j (units of pi): ", Thread[labs -> yv0]];
check["all y_j lie in (1/60) Z", AllTrue[yv0, IntegerQ[60 #] &]];
(* reconciliation with LR8C1/v-kraw2's principal-log lifts: P_b = the integer with (phase + arg)/1 + 2 P_b in (-1, 1] *)
prinLift = Table[Module[{z = phq[[j]] + argq[[j]]}, SelectFirst[Range[-10, 10], -1 < z + 2 # <= 1 &]], {j, 9}];
Print["  principal-log lifts of ell1 at large t (tracker order): ", Thread[labs -> prinLift], ";  N - P = ", Thread[labs -> hypN - prinLift]];
check["the principal-log lifts of ell1 (Im in (-pi, pi]) are 5 for C-, C+, p1, E5&E6, p7 and 4 for E2&E1, E4&E5, E6&E7, p8 (= LR8C1/v-kraw2's numbers); hence ell_b = Log u_b + 2 pi i (N_b - P_b), N - P = (-5, 3, 2, 3, 3, 3, 3, 3, 2)",
  prinLift === {5, 5, 5, 4, 4, 5, 4, 4, 5} && hypN - prinLift === {-5, 3, 2, 3, 3, 3, 3, 3, 2}];
strs = Map[KeyTake[#, {"label", "jo", "nStart", "k0", "canon"}] &, defd["strings"]];
check["defdata: labels = mine; nine strings, in tracker order, jo = index; canonFrom = 3/2; not synthetic",
  defd["labels"] === labs && Length[strs] == 9 && strs[[All, "label"]] === labs && strs[[All, "jo"]] === Range[9] && defd["canonFrom"] === 3/2 &&
   defd["synthetic"] === False];
vids[sr_] := Join[{{sr["jo"], sr["nStart"]}}, sr["canon"][[All, 1]], {{"far", sr["k0"]}}];
Do[Print["  T[", sr["label"], "] k0 = ", sr["k0"], ":  ", StringRiffle[Map[idStr, vids[sr]], " "]], {sr, strs}];
nBends = Total[Length /@ strs[[All, "canon"]]];
check["229 bends, 238 edges", nBends == 229 && Total[Length[vids[#]] - 1 & /@ strs] == 238];
check["C1 order by modulus = {6, 1, 4', 5, 3', 4, 2', 3, 2}", encData["orderByModulus"] === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"}];

(* ============================== S3 the bookkeeping skeleton (LR8/b2) ============================== *)
section["S3  LR8/b2's skeleton (b2-geom.m, b2-skeleton.txt) and event table (b2-events.txt): read and checked against the strings"];
check["b2-geom.m: labels, corners, types, levels and N = mine", geo["labels"] === labs && geo["corners"] === corn && geo["types"] === model &&
   geo["levels"] === Lv && geo["N"] === hypN];
gsk = Table[geo["skeleton"][labs[[i]]], {i, 9}];
locK[{j_Integer, n_Integer}] := n + hypN[[j]];
geoOK[i_] := Module[{g = gsk[[i]], sr = strs[[i]], ids = vids[strs[[i]]]},
   g["start"]["id"] === ids[[1]] && g["start"]["j"] === sr["jo"] && g["start"]["corner"] === corn[[sr["jo"]]] && g["start"]["k"] === locK[ids[[1]]] &&
    g["ids"] === Most[ids] && g["sides"] === sr["canon"][[All, 2]] && Length[g["verts"]] == Length[sr["canon"]] && Length[g["edges"]] == Length[sr["canon"]] + 1 &&
    AllTrue[Range[Length[sr["canon"]]], Function[k, Module[{v = g["verts"][[k]], cn = sr["canon"][[k]]},
       v["id"] === cn[[1]] && v["j"] === cn[[1, 1]] && v["side"] === cn[[2]] && v["corner"] === corn[[cn[[1, 1]]]] && v["k"] === locK[cn[[1]]]]]]];
check["b2-geom skeleton = the canonical strings: starts (id, corner, local lift k = n + N), every vertex (id, side, corner, k), edge counts",
  AllTrue[Range[9], geoOK]];
(* the leading-order geometry: every edge's direction = sign of the leading Re difference; the crossing list = the labels whose leading Re lies
   strictly between, in the order met; the C-level list = the label of the same leading Re as A crossed inside the start (first edge of T_6) *)
cornLevelOrder[a_, b_] := Module[{dir = cmpRe[b, a], js},
   js = Select[Range[9], cmpRe[{#, 0}, a] == dir && cmpRe[{#, 0}, b] == -dir &];
   js = SortBy[js, Function[j, dir {Lv[[j]], N[lvec[[j]] . Log[{2., 3., 5.}]]}]];
   {dir, js}];
edgeGeo = Table[Module[{ids = vids[strs[[i]]]}, Table[cornLevelOrder[ids[[e]], ids[[e + 1]]], {e, Length[ids] - 1}]], {i, 9}];
check["b2-geom: every edge's dir = sign Re(B - A) at leading order (never 0), and its crossing list = the labels strictly between, in order",
  AllTrue[Range[9], Function[i, AllTrue[Range[Length[gsk[[i]]["edges"]]], Function[e,
      gsk[[i]]["edges"][[e, 1]] === edgeGeo[[i, e, 1]] && edgeGeo[[i, e, 1]] != 0 && gsk[[i]]["edges"][[e, 2]][[All, 1]] === edgeGeo[[i, e, 2]] &&
       gsk[[i]]["edges"][[e, 2]][[All, 2]] === corn[[edgeGeo[[i, e, 2]]]]]]]]];
cLevelEdges = Select[Flatten[Table[{i, e, gsk[[i]]["edges"][[e, 3]]}, {i, 9}, {e, Length[gsk[[i]]["edges"]]}], 1], #[[3]] =!= {} &];
check["b2-geom: the only C-level crossing is on the first edge of T[6] (start (9,1) at C-), the C+ line between the lifts (1,7) and (1,8)",
  cLevelEdges === {{9, 1, {{1, 7}}}}];
gapToNB[j_, gap_] := If[MemberQ[{"A1", "A3"}, model[[j]]], gap - 1 - hypN[[j]], gap - hypN[[j]]];
allGeoCross = Flatten[Table[gsk[[i]]["edges"][[e, 2]], {i, 9}, {e, Length[gsk[[i]]["edges"]]}], 2];
check["b2-geom: nBelow = gap - 1 - N_j (A1, A3: gap g between the lifts g-1, g) or gap - N_j (A2, A4: gap g between g, g+1) for all 582 crossings",
  Length[allGeoCross] == 582 && AllTrue[allGeoCross, #[[4]] === gapToNB[#[[1]], #[[3]]] &]];
allV = Flatten[gsk[[All, "verts"]]];
check["b2-geom totals: 229 vertices = 56 C-turns (8 hairpins) + 54 U-turns + 119 passes; every C-turn at a lift (1, k) of C+, side +1, dIn = -1, dOut = +1",
  Length[allV] == 229 && Count[allV, _?(#["type"] === "Cturn" &)] == 56 && Count[allV, _?(#["type"] === "Uturn" &)] == 54 &&
   Count[allV, _?(#["type"] === "pass" &)] == 119 && Count[allV, _?(#["hairpin"] &)] == 8 &&
   AllTrue[Select[allV, #["type"] === "Cturn" &], #["j"] == 1 && #["side"] == 1 && #["dIn"] == -1 && #["dOut"] == 1 &] &&
   AllTrue[Select[allV, #["hairpin"] &], #["type"] === "Cturn" && #["id"] === {1, 1} &]];
check["b2-geom: the vertex directions dIn, dOut = the directions of the adjacent edges",
  AllTrue[Range[9], Function[i, AllTrue[Range[Length[gsk[[i]]["verts"]]], Function[k,
      gsk[[i]]["verts"][[k]]["dIn"] === gsk[[i]]["edges"][[k, 1]] && gsk[[i]]["verts"][[k]]["dOut"] === gsk[[i]]["edges"][[k + 1, 1]]]]]]];
(* the text skeleton *)
skelText = Global`pkgImport[fSkel, "Text"];
parseVtx[tok_] := Module[{m = StringCases[tok, RegularExpression["^\\{(-?\\d+), (-?\\d+)\\}([+-]) (\\S+) k=(-?\\d+) (\\S+)$"] :>
       {ToExpression["$1"], ToExpression["$2"], If["$3" === "+", 1, -1], "$4", ToExpression["$5"], "$6"}]}, If[Length[m] == 1, m[[1]], $Failed]];
parseEdge[tok_] := Module[{m = StringCases[tok, RegularExpression["^(up|dn)((?: \\[[^\\]]*\\])*)$"] :> {"$1", "$2"}], grp, cr, cl},
   If[Length[m] != 1, Return[$Failed]];
   grp = StringCases[m[[1, 2]], RegularExpression["\\[([^\\]]*)\\]"] :> "$1"];
   cl = Select[grp, StringStartsQ[#, "C level "] &]; cr = Select[grp, ! StringStartsQ[#, "C level "] &];
   {If[m[[1, 1]] === "up", 1, -1], If[cr === {}, {}, Map[Module[{pq = StringSplit[#, ":"]}, {pq[[1]], ToExpression[pq[[2]]]}] &, StringSplit[cr[[1]]]]],
    If[cl === {}, {}, ToExpression[StringDrop[cl[[1]], 8]]]}];
parseSkelLine[line_] := Module[{lab, rest, toks, st, m, edges = {}, vtx = {}, ok = True},
   {lab, rest} = StringSplit[line, ": ", 2];
   toks = StringTrim /@ StringSplit[rest, "|"];
   m = StringCases[toks[[1]], RegularExpression["^start \\{(-?\\d+), (-?\\d+)\\} (\\S+) k=(-?\\d+) (in|out)$"] :> {ToExpression["$1"], ToExpression["$2"], "$3", ToExpression["$4"], "$5"}];
   If[Length[m] != 1 || toks[[-1]] =!= "far" || EvenQ[Length[toks]], Return[$Failed]];
   st = m[[1]];
   Do[If[OddQ[i], Module[{v = parseVtx[toks[[i]]]}, If[v === $Failed, ok = False, AppendTo[vtx, v]]],
      Module[{e = parseEdge[toks[[i]]]}, If[e === $Failed, ok = False, AppendTo[edges, e]]]], {i, 2, Length[toks] - 1}];
   If[! ok, Return[$Failed]];
   <|"label" -> lab, "start" -> st, "edges" -> edges, "vtx" -> vtx|>];
skelRaw = Map[parseSkelLine, Select[StringTrim /@ StringSplit[skelText, "\n"], # =!= "" &]];
check["b2-skeleton.txt: nine lines parsed, in tracker order", FreeQ[skelRaw, $Failed] && skelRaw[[All, "label"]] === labs];
txtOK[i_] := Module[{s = skelRaw[[i]], g = gsk[[i]]},
   s["start"] === {g["start"]["id"][[1]], g["start"]["id"][[2]], g["start"]["corner"], g["start"]["k"], g["start"]["dir"]} &&
    s["edges"] === Map[{#[[1]], Map[Function[c, {c[[2]], c[[3]]}], #[[2]]], #[[3]]} &, g["edges"]] &&
    s["vtx"] === Map[{#["id"][[1]], #["id"][[2]], #["side"], #["corner"], #["k"], If[#["hairpin"], #["type"] <> "(hairpin)", #["type"]]} &, g["verts"]]];
check["b2-skeleton.txt = b2-geom.m: starts, every edge (direction, crossing corners and gaps, C-level list), every vertex (id, side, corner, k, type)",
  AllTrue[Range[9], txtOK]];
(* the event table *)
evText = Global`pkgImport[fEv, "Text"];
evRx = RegularExpression["^(\\S+)\\s+(\\d+)\\s+(start\\(out\\)|start\\(in\\)|crossing|pass|Uturn|Cturn)\\s+(\\S+)\\s+([nk])=(-?\\d+)(.*)$"];
evRows = Flatten[Map[Function[ln, StringCases[StringTrim[ln, "\r"], evRx :> Module[{rest = "$7", dr, vt},
        dr = StringCases[rest, RegularExpression["^\\s+(up|down)\\b"] :> "$1"];
        vt = StringCases[rest, RegularExpression["\\{(-?\\d+), (-?\\d+)\\}"] :> {ToExpression["$1"], ToExpression["$2"]}, 1];
        {"$1", ToExpression["$2"], "$3", "$4", ToExpression["$6"], If[dr === {}, None, If[dr[[1]] === "up", 1, -1]], If[vt === {}, None, vt[[1]]]}]]],
     StringSplit[evText, "\n"]], 1];
gapBelow[j_, k_] := If[MemberQ[{"A1", "A3"}, model[[j]]], k, k - 1];
gapAbove[j_, k_] := If[MemberQ[{"A1", "A3"}, model[[j]]], k + 1, k];
expEvents[i_] := Module[{g = gsk[[i]], out = {}},
   AppendTo[out, {"start(" <> g["start"]["dir"] <> ")", g["start"]["corner"], g["start"]["k"], None, g["start"]["id"]}];
   Do[Module[{ed = g["edges"][[e]]},
      Do[AppendTo[out, {"crossing", c[[2]], c[[3]], ed[[1]], None}], {c, ed[[2]]}];
      If[e <= Length[g["verts"]], Module[{v = g["verts"][[e]], j, k, below},
         j = v["j"]; k = v["k"];
         Switch[v["type"],
          "pass", below = (v["side"] v["dIn"] == 1);
           AppendTo[out, {"pass", v["corner"], If[below, gapBelow[j, k], gapAbove[j, k]], v["dIn"], v["id"]}],
          "Uturn", below = (v["side"] v["dIn"] == 1);
           AppendTo[out, {"Uturn", v["corner"], If[below, gapBelow[j, k], gapAbove[j, k]], v["dIn"], v["id"]}];
           AppendTo[out, {"Uturn", v["corner"], If[below, gapAbove[j, k], gapBelow[j, k]], -v["dIn"], v["id"]}],
          "Cturn", AppendTo[out, {"Cturn", "C", k, None, v["id"]}]]]]], {e, Length[g["edges"]]}];
   out];
evOf[lab_] := Map[Drop[#, 2] &, Select[evRows, #[[1]] === lab &]];
check["b2-events.txt: 874 event lines; per string the events (type, corner, gap or lift, direction, vertex) = those derived from the skeleton, in order (pass and U-turn gaps from the side: the string passes below the obstacle iff side x direction = +1)",
  Length[evRows] == 874 && AllTrue[Range[9], evOf[labs[[#]]] === expEvents[#] &]];
evTally = Tally[evRows[[All, 3]]];
Print["  event types: ", evTally];
check["event totals: 9 starts, 582 crossings, 119 passes, 2 x 54 U-turn passages, 56 C-turns", Sort[evTally] ===
   Sort[{{"start(out)", 7}, {"start(in)", 2}, {"crossing", 582}, {"pass", 119}, {"Uturn", 108}, {"Cturn", 56}}]];
(* the start data of the skeleton (numerical in b2; read for the expected signs of (S4)) *)
stTh = geo["startTheta"][[1]];
check["b2-geom startTheta (t = 10): outward starts 1, 2', 3', 4, 4', 5, 6; inward 2, 3 (clockwise); the rotation sense of every start; same as the skeleton's start dir",
  stTh[[All, 1]] === labs && stTh[[All, 2]] === {"out", "in", "out", "in", "out", "out", "out", "out", "out"} &&
   stTh[[All, 4]] === {"counterclockwise", "clockwise", "clockwise", "clockwise", "clockwise", "clockwise", "clockwise", "clockwise", "clockwise"} &&
   AllTrue[Range[9], gsk[[#]]["start"]["dir"] === stTh[[#, 2]] && gsk[[#]]["start"]["rot"] === stTh[[#, 4]] &] && AllTrue[geo["startTheta"], #[[All, 4]] === stTh[[All, 4]] &]];
stC = geo["startC"];
check["b2-geom startC: at the start (1,0) of T[1] the partner (9,-7) lies behind (u < 0, direction -19 pi/20, side -1); at the start (9,1) of T[6] the partner (1,8) lies at +pi/20, to the LEFT of the first edge (side +1)",
  AllTrue[stC, If[#[[2]] === "1", #[[3]] === {1, 0} && #[[4]] === {9, -7} && #[[8]] < 0 && Abs[#[[6]] + 19/20] < 1/50 && #[[9]] == -1,
     #[[2]] === "6" && #[[3]] === {9, 1} && #[[4]] === {1, 8} && Abs[#[[6]] - 1/20] < 1/50 && #[[9]] == 1] &] && Length[stC] == 6];

(* ============================== S4 my enumeration of the conditions ============================== *)
section["S4  enumeration: (B1) pairs in the Im windows (leading Im within 2 pi of the edge's leading Im range), own starts INCLUDED; (B2); (A); (B0); DIR; (S4)"];
Wn = 2;
classify[o_, a_, b_] := Module[{dir = cmpRe[b, a], rA = cmpRe[o, a], rB = cmpRe[o, b]},
   Which[dir == 0, "degenerate edge",
    rA == 0, If[leadY[o] == leadY[a], "plateau@A", "same-level@A"],
    rB == 0, If[leadY[o] == leadY[b], "plateau@B", "same-level@B"],
    rA == dir && rB == -dir, "crossing",
    rA == -dir, "far-behind",
    True, "far-beyond"]];
winLifts[j_, ylo_, yhi_] := Range[Ceiling[(ylo - Wn - yOf[j])/2], Floor[(yhi + Wn - yOf[j])/2]];
enumPairs[] := Flatten[Table[Module[{sr = strs[[i]], ids, st},
     ids = vids[sr]; st = {sr["jo"], sr["nStart"]};
     Table[Module[{a = ids[[e]], b = ids[[e + 1]], ylo, yhi, cands},
       {ylo, yhi} = MinMax[{leadY[a], leadY[b]}];
       cands = Flatten[Table[{j, n}, {j, 9}, {n, winLifts[j, ylo, yhi]}], 1];
       cands = Select[cands, # =!= a && # =!= b &];
       Map[<|"si" -> i, "string" -> sr["label"], "edge" -> e, "A" -> a, "B" -> b, "O" -> #, "start" -> (# === st), "cls" -> classify[#, a, b]|> &, cands]],
      {e, Length[ids] - 1}]], {i, 9}], 2];
pairs = enumPairs[];
Print["  (edge, obstacle) pairs: ", Length[pairs], ";  by class: ", Tally[pairs[[All, "cls"]]]];
startPairs = Select[pairs, #["start"] &];
Print["  pairs whose obstacle is the string's OWN START (edges not ending at it): ", Length[startPairs], ";  by class: ", Tally[startPairs[[All, "cls"]]]];
check["no degenerate edge (A and B of every edge have different leading Re); the own start is never an end point of an edge other than the first",
  FreeQ[pairs[[All, "cls"]], "degenerate edge"] && AllTrue[strs, Function[sr, ! MemberQ[Rest[vids[sr]], {sr["jo"], sr["nStart"]}]]]];
(* expected signs: see the header of the REPORT.  crossing: READ FROM THE SKELETON (b2-geom nBelow of the label of O on this edge: lifts n <= nBelow
   below the edge, sign c = edge dir x (above ? +1 : -1)); the C-level crossing of T[6] edge 1: READ FROM THE SKELETON (its nBelow); plateau pairs
   at C-turns: READ FROM THE SKELETON (vertex type C-turn, (S3): behind on the outgoing leg, beyond on the incoming leg); the partners at the C starts:
   READ FROM THE SKELETON (startC: behind at T[1], side +1 at T[6]); same-level: DERIVED (lift order x skeleton direction); far pairs: DERIVED. *)
gEdge[p_] := gsk[[p["si"]]]["edges"][[p["edge"]]];
gVtxAt[p_, which_] := Module[{g = gsk[[p["si"]]], idx = If[which === "A", p["edge"] - 1, p["edge"]]},
   If[idx == 0, {"start", g["start"]}, If[idx > Length[g["verts"]], {"far"}, {"vtx", g["verts"][[idx]]}]]];
crossSign[p_] := Module[{ed = gEdge[p], j = p["O"][[1]], ent},
   ent = Select[ed[[2]], #[[1]] === j &];
   If[Length[ent] != 1, Return[0]];
   ed[[1]] If[p["O"][[2]] > ent[[1, 4]], 1, -1]];
cLevelSign[p_] := Module[{ed = gEdge[p], j = p["O"][[1]], ent},
   ent = Select[ed[[3]], #[[1]] === j &];
   If[Length[ent] != 1, 0, ed[[1]] If[p["O"][[2]] > ent[[1, 2]], 1, -1]]];
expect[p_] := Module[{cl = p["cls"], ed = gEdge[p], cls0},
   Which[
    cl === "crossing", <|"rel" -> "c", "sg" -> crossSign[p], "src" -> "skeleton (b2-geom nBelow of the crossing)"|>,
    StringStartsQ[cl, "plateau"] || StringStartsQ[cl, "same-level"],
     If[cLevelSign[p] != 0, <|"rel" -> "c", "sg" -> cLevelSign[p], "src" -> "skeleton (b2-geom C-level crossing nBelow, T[6] edge 1)"|>,
      Switch[cl,
       "same-level@A", <|"rel" -> "c", "sg" -> ed[[1]] Sign[leadY[p["O"]] - leadY[p["A"]]], "src" -> "derived (lift order, skeleton direction)"|>,
       "same-level@B", <|"rel" -> "c", "sg" -> ed[[1]] Sign[leadY[p["O"]] - leadY[p["B"]]], "src" -> "derived (lift order, skeleton direction)"|>,
       "plateau@A", Module[{v = gVtxAt[p, "A"]},
        Which[v[[1]] === "vtx" && v[[2]]["type"] === "Cturn", <|"rel" -> "fb", "sg" -> -1, "src" -> "skeleton (C-turn, (S3): behind on the outgoing leg)"|>,
         v[[1]] === "start" && v[[2]]["corner"] === "C+", <|"rel" -> "fb", "sg" -> -1, "src" -> "skeleton (startC of T[1]: u < 0, behind)"|>,
         True, <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]],
       "plateau@B", Module[{v = gVtxAt[p, "B"]},
        If[v[[1]] === "vtx" && v[[2]]["type"] === "Cturn", <|"rel" -> "fa", "sg" -> 1, "src" -> "skeleton (C-turn, (S3): beyond on the incoming leg)"|>,
         <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]]]],
    cl === "far-behind", <|"rel" -> "fb", "sg" -> -1, "src" -> "derived (foot behind)"|>,
    cl === "far-beyond", <|"rel" -> "fa", "sg" -> 1, "src" -> "derived (foot beyond)"|>,
    True, <|"rel" -> "?", "sg" -> 0, "src" -> "none"|>]];
expTab = Association[Map[{#["string"], #["edge"], #["O"]} -> expect[#] &, pairs]];      (* frozen before any control *)
check["every (B1) pair has a definite expected relation and sign", AllTrue[Values[expTab], #["sg"] != 0 && #["rel"] =!= "?" &]];
crossPairs = Select[pairs, #["cls"] === "crossing" &];
check["every crossing pair has exactly one skeleton entry for its label on its edge; every skeleton crossing entry has crossing pairs, among them the two lifts nBelow and nBelow + 1 next to the crossing",
  AllTrue[crossPairs, Length[Select[gEdge[#][[2]], Function[en, en[[1]] === #["O"][[1]]]]] == 1 &] &&
   AllTrue[Range[9], Function[i, AllTrue[Range[Length[gsk[[i]]["edges"]]], Function[e, AllTrue[gsk[[i]]["edges"][[e, 2]], Function[en,
        Module[{lifts = Select[crossPairs, #["si"] == i && #["edge"] == e && #["O"][[1]] == en[[1]] &][[All, "O", 2]]},
         MemberQ[lifts, en[[4]]] && MemberQ[lifts, en[[4]] + 1]]]]]]]]];
cLevPairs = Select[pairs, cLevelSign[#] != 0 &];
check["the C-level pairs (T[6] edge 1, lifts of label 1 in the window) are (1,7), (1,8), (1,9); the skeleton's sides (-, +, +) agree with the derived lift order and with startC's side of the partner (1,8)",
  Sort[cLevPairs[[All, "O"]]] === {{1, 7}, {1, 8}, {1, 9}} && AllTrue[cLevPairs, #["si"] == 9 && #["edge"] == 1 &] &&
   Map[expTab[{"6", 1, #}]["sg"] &, {{1, 7}, {1, 8}, {1, 9}}] === {-1, 1, 1} &&
   Map[gEdge[#][[1]] Sign[leadY[#["O"]] - leadY[#["A"]]] &, Select[cLevPairs, #["O"] =!= {1, 8} &]] === Map[expTab[{"6", 1, #["O"]}]["sg"] &, Select[cLevPairs, #["O"] =!= {1, 8} &]]];
(* comparison with MY leading-order analysis (a check of the reading, not the source of the signs): the t-coefficient of c *)
leadC1[p_] := Module[{a = p["A"], b = p["B"], o = p["O"]},
   (leadY[o] - leadY[a]) (leadRe[b][[1]] - leadRe[a][[1]]) - (leadRe[o][[1]] - leadRe[a][[1]]) (leadY[b] - leadY[a])];
c1zero = Select[crossPairs, leadC1[#] == 0 &];
mismC = Select[crossPairs, Sign[leadC1[#]] != expTab[{#["string"], #["edge"], #["O"]}]["sg"] &];
check["all crossings regular at leading order (t-coefficient C1 != 0), and the skeleton's sides = sign C1 on all " <> ToString[Length[crossPairs]] <> " crossing pairs (mismatches " <> ToString[Length[mismC]] <> ")",
  c1zero === {} && mismC === {}];
If[mismC =!= {}, Print["  MISMATCH: ", Take[{#["string"], #["edge"], idStr[#["O"]], leadC1[#], expTab[{#["string"], #["edge"], #["O"]}]["sg"]} & /@ mismC, UpTo[20]]]];
Print["  smallest |C1|/|dL_BA| over the crossing pairs (limiting distance in units of pi): ", nd[Min[Abs[leadC1[#]]/Abs[leadRe[#["B"]][[1]] - leadRe[#["A"]][[1]]] & /@ crossPairs], 5]];
platPairs = Select[pairs, StringStartsQ[#["cls"], "plateau"] &];
Print["  plateau pairs: ", Length[platPairs], "  ", Tally[Map[{#["cls"], expTab[{#["string"], #["edge"], #["O"]}]["rel"]} &, platPairs]]];
check["plateau pairs = the C partners: 56 C-turn vertices x 2 legs + the starts of T[1] and T[6] = 114, all lifts of the labels {1, 6} (indices 1, 9)",
  Length[platPairs] == 114 && AllTrue[platPairs, MemberQ[{1, 9}, #["O"][[1]]] &]];
Print["  own-start pairs: ", Map[{"T[" <> #["string"] <> "] e" <> ToString[#["edge"]], idStr[#["O"]], #["cls"], expTab[{#["string"], #["edge"], #["O"]}]["sg"]} &, startPairs]];
(* (B2) *)
turns = Flatten[Table[Module[{sr = strs[[i]], ids}, ids = vids[sr];
     Table[If[ids[[k]] =!= ids[[k + 2]], <|"si" -> i, "string" -> sr["label"], "bend" -> k, "P" -> ids[[k]], "V" -> ids[[k + 1]], "W" -> ids[[k + 2]],
        "side" -> gsk[[i]]["verts"][[k]]["side"], "sideCanon" -> sr["canon"][[k, 2]]|>, Nothing], {k, Length[sr["canon"]]}]], {i, 9}], 1];
hairpins = Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[If[ids[[k]] === ids[[k + 2]], {strs[[i]]["label"], k, idStr[ids[[k + 1]]]}, Nothing], {k, Length[strs[[i]]["canon"]]}]], {i, 9}], 1];
Print["  hairpins (structural, turning angle pi): ", hairpins];
check["221 non-hairpin bends, 8 hairpins (all at (1,1) between two visits of (4,-6), in every string but T[1]); skeleton sides = canonical sides",
  Length[turns] == 221 && Length[hairpins] == 8 && Count[hairpins, {_, _, "(1,1)"}] == 8 && ! MemberQ[hairpins[[All, 1]], "1"] &&
   AllTrue[turns, #["side"] === #["sideCanon"] &]];
turnT1[r_] := (leadY[r["W"]] - leadY[r["V"]]) (leadRe[r["V"]][[1]] - leadRe[r["P"]][[1]]) - (leadY[r["V"]] - leadY[r["P"]]) (leadRe[r["W"]][[1]] - leadRe[r["V"]][[1]]);
check["every non-hairpin turn has T1 != 0 (no bounded turn) and sign T1 = the skeleton's side (221 of 221)",
  AllTrue[turns, turnT1[#] != 0 && Sign[turnT1[#]] == #["side"] &]];
Print["  smallest |T1| over the turns: ", Min[Abs[turnT1[#]] & /@ turns], "  (the passes at p1: T1 = -31/30 in units of pi t)"];
(* (A) *)
lead0 = Table[Hrect[j, pI[0]], {j, 9}];      (* H_j(0): rectangles of the leading coefficients *)
Apairs = Flatten[Table[If[a < b, {a, b}, Nothing], {a, 9}, {b, 9}], 1];
Ainfo = Map[Function[ab, Module[{a = ab[[1]], b = ab[[2]], yd, n, mq, sg, src, lim},
     yd = yOf[a] - yOf[b];
     If[Abs[FractionalPart[yd/2]] == 1/2, Print["tie in n_ab"]; Abort[]];
     n = Round[yd/2]; mq = yd - 2 n;
     If[mq != 0, sg = Sign[mq]; src = "derived (leading arguments differ by " <> ToString[mq, InputForm] <> " pi)",
      lim = Which[oo[[a]] < oo[[b]], lead0[[a, 2]], oo[[a]] > oo[[b]], -lead0[[b, 2]], True, lead0[[a, 2]] - lead0[[b, 2]]];
      sg = Which[Min[lim] > 0, 1, Max[lim] < 0, -1, True, 0];
      src = "derived (first corrections: Im of the leading s-term, rigorous interval, " <> nd[(Min[lim] + Max[lim])/2, 6] <> ")"];
     <|"a" -> a, "b" -> b, "n" -> n, "mq" -> mq, "sg" -> sg, "src" -> src|>]], Apairs];
check["(A): 36 pairs, no tie in n_ab, definite expected signs; the only pair with y_a - y_b in 2Z is the node pair (1, 6); the smallest other distance is pi/60 ((4', 5) and (3', 4'))",
  Length[Ainfo] == 36 && AllTrue[Ainfo, #["sg"] != 0 &] && Map[labs[[{#["a"], #["b"]}]] &, Select[Ainfo, #["mq"] == 0 &]] === {{"1", "6"}} &&
   Min[Abs[Select[Ainfo, #["mq"] != 0 &][[All, "mq"]]]] == 1/60 && Sort[Map[labs[[{#["a"], #["b"]}]] &, Select[Ainfo, Abs[#["mq"]] == 1/60 &]]] === Sort[{{"3'", "4'"}, {"4'", "5"}}]];
Print["  (A) node pair: ", Map[{labs[[#["a"]]], labs[[#["b"]]], "n = " <> ToString[#["n"]], "sign " <> ToString[#["sg"]], #["src"]} &, Select[Ainfo, #["mq"] == 0 &]]];
(* (B0): expected signs from C1's certified order by modulus *)
posM = AssociationThread[encData["orderByModulus"] -> Range[9]];
B0info = Map[Function[ab, Module[{a = ab[[1]], b = ab[[2]]}, <|"a" -> a, "b" -> b, "sg" -> Sign[posM[labs[[a]]] - posM[labs[[b]]]]|>]], Apairs];
check["(B0): C1's order by modulus agrees with the leading Re order (levels, then log|lambda*|) on all 35 different-level pairs; the C pair 6 < 1 also by the first corrections (Re(H_1(0) - H_6(0)) > 0)",
  AllTrue[B0info, Lv[[#["a"]]] == Lv[[#["b"]]] || #["sg"] == cmpRe[{#["a"], 0}, {#["b"], 0}] &] &&
   Module[{cp = Select[B0info, Lv[[#["a"]]] == Lv[[#["b"]]] &], lim}, lim = lead0[[1, 1]] - lead0[[9, 1]];
    Length[cp] == 1 && labs[[{cp[[1, "a"]], cp[[1, "b"]]}]] === {"1", "6"} && cp[[1, "sg"]] == 1 && Min[lim] > 0]];
(* edge directions *)
dirEdges = Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[<|"si" -> i, "string" -> labs[[i]], "edge" -> e, "A" -> ids[[e]], "B" -> ids[[e + 1]],
       "dir" -> gsk[[i]]["edges"][[e, 1]]|>, {e, Length[ids] - 1}]], {i, 9}], 1];
(* (S4): the start conditions *)
s4conds0 = Flatten[Table[Module[{ids = vids[strs[[i]]], a, b, sgRe, sgIm, out = {}},
     a = ids[[1]]; b = ids[[2]];
     sgRe = If[gsk[[i]]["start"]["dir"] === "out", 1, -1];
     sgIm = If[gsk[[i]]["start"]["rot"] === "clockwise", -1, 1];
     AppendTo[out, <|"si" -> i, "kindS4" -> "dir", "A" -> a, "B" -> b, "P" -> None, "rel" -> "Re", "sg" -> sgRe, "expr" -> mRe[a, b],
       "src" -> "skeleton (start dir " <> gsk[[i]]["start"]["dir"] <> ")"|>];
     AppendTo[out, <|"si" -> i, "kindS4" -> "rot", "A" -> a, "B" -> b, "P" -> None, "rel" -> "Im", "sg" -> sgIm, "expr" -> mIm[a, b],
       "src" -> "skeleton (start rotation " <> gsk[[i]]["start"]["rot"] <> ")"|>];
     AppendTo[out, <|"si" -> i, "kindS4" -> "vert", "A" -> a, "B" -> b, "P" -> None, "rel" -> "V", "sg" -> 1, "expr" -> sgRe mRe[a, b] - sgIm mIm[a, b],
       "src" -> "skeleton signs; |Re(B-A)| > |Im(B-A)| (angle with the vertical > pi/4)", "sgRe" -> sgRe, "sgIm" -> sgIm|>];
     If[model[[a[[1]]]] === "C", Module[{pl = If[a[[1]] == 1, 9, 1], ylo, yhi},
        {ylo, yhi} = MinMax[{leadY[a], leadY[b]}];
        Do[Module[{P = {pl, n}, rel, sg, expr, src},
           Which[
            a[[1]] == 1, rel = "RePA"; sg = -1; expr = mRe[a, P];
             src = If[leadY[P] == leadY[a], "skeleton (startC of T[1]: the partner behind the start)", "derived (C pair order, (B0))"],
            leadY[P] == leadY[a], rel = "ImPA"; sg = 1; expr = mIm[a, P]; src = "skeleton (startC of T[6]: the partner at +pi/20, above the outward ray)",
            leadY[P] > leadY[a], rel = "ImPA"; sg = 1; expr = mIm[a, P]; src = "derived (lift above the outward ray)",
            True, rel = "c"; sg = -1; expr = mC[P, a, b]; src = "derived (lift below the falling first edge, to its right)"];
           AppendTo[out, <|"si" -> i, "kindS4" -> "wedge", "A" -> a, "B" -> b, "P" -> P, "rel" -> rel, "sg" -> sg, "expr" -> expr, "src" -> src|>]],
         {n, winLifts[pl, ylo, yhi]}]]];
     out], {i, 9}], 1];
check["(S4): 9 starts x {dir, rot, vert} + the wedge lifts at the two C starts: T[1] (9,-8), (9,-7), (9,-6); T[6] (1,7), (1,8), (1,9)",
  Length[s4conds0] == 33 && Sort[Select[s4conds0, #["kindS4"] === "wedge" && #["si"] == 1 &][[All, "P"]]] === {{9, -8}, {9, -7}, {9, -6}} &&
   Sort[Select[s4conds0, #["kindS4"] === "wedge" && #["si"] == 9 &][[All, "P"]]] === {{1, 7}, {1, 8}, {1, 9}}];
check["(S4) T[6]'s first edge falls (expected Im < 0) and T[1]'s rises (Im > 0); the inward starts 2, 3 are expected with Re < 0 and Im < 0",
  Select[s4conds0, #["si"] == 9 && #["kindS4"] === "rot" &][[1, "sg"]] == -1 && Select[s4conds0, #["si"] == 1 && #["kindS4"] === "rot" &][[1, "sg"]] == 1 &&
   AllTrue[Select[s4conds0, MemberQ[{2, 4}, #["si"]] && MemberQ[{"dir", "rot"}, #["kindS4"]] &], #["sg"] == -1 &]];

(* ============================== S5 the conditions, compiled ============================== *)
section["S5  the conditions and their exact normalisation"];
mkAlt[rel_, expr_, sg_] := <|"rel" -> rel, "sg" -> sg, "cm" -> compileM[expr]|>;
b1Alts[p_, ex_] := Module[{o = p["O"], a = p["A"], b = p["B"]},
   Switch[ex["rel"],
    "c", {mkAlt["c", mC[o, a, b], ex["sg"]]},
    "fb", If[StringStartsQ[p["cls"], "far"], {mkAlt["fb", mFb[o, a, b], -1], mkAlt["c", mC[o, a, b], 0], mkAlt["fa", mFa[o, a, b], 1]}, {mkAlt["fb", mFb[o, a, b], -1]}],
    "fa", If[StringStartsQ[p["cls"], "far"], {mkAlt["fa", mFa[o, a, b], 1], mkAlt["c", mC[o, a, b], 0], mkAlt["fb", mFb[o, a, b], -1]}, {mkAlt["fa", mFa[o, a, b], 1]}]]];
buildConds[] := Module[{cs = {}},
   Do[Module[{ex = expTab[{p["string"], p["edge"], p["O"]}]},
      AppendTo[cs, <|"kind" -> "B1", "class" -> p["cls"], "start" -> p["start"],
        "key" -> {"B1", p["string"], p["edge"], idLab[p["A"]], idLab[p["B"]], idLab[p["O"]]},
        "id" -> "T[" <> p["string"] <> "] e" <> ToString[p["edge"]] <> " " <> idStr[p["A"]] <> "->" <> idStr[p["B"]] <> " / " <> idStr[p["O"]],
        "rel" -> ex["rel"], "sg" -> ex["sg"], "src" -> ex["src"], "obj" -> p, "alts" -> b1Alts[p, ex]|>]], {p, pairs}];
   Do[AppendTo[cs, <|"kind" -> "B2", "class" -> "turn", "start" -> False, "key" -> {"B2", r["string"], r["bend"], idLab[r["V"]]},
       "id" -> "T[" <> r["string"] <> "] bend " <> ToString[r["bend"]] <> " at " <> idStr[r["V"]], "rel" -> "T", "sg" -> r["side"], "src" -> "skeleton (side)", "obj" -> r,
       "alts" -> {mkAlt["T", mT[r["P"], r["V"], r["W"]], r["side"]]}|>], {r, turns}];
   Do[Module[{a = ai["a"], b = ai["b"], expr},
      expr = (posP[{a, 0}] - posP[{b, 0}])[[2]] - 2 pp ai["n"];
      AppendTo[cs, <|"kind" -> "A", "class" -> If[ai["mq"] == 0, "node pair (exp-small)", "bounded"], "start" -> False, "key" -> {"A", labs[[{a, b}]], "m"},
        "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (m)", "rel" -> "m", "sg" -> ai["sg"], "src" -> ai["src"], "obj" -> ai, "alts" -> {mkAlt["m", expr, ai["sg"]]}|>];
      AppendTo[cs, <|"kind" -> "A", "class" -> If[ai["mq"] == 0, "node pair (2pi side)", "bounded (2pi side)"], "start" -> False, "key" -> {"A", labs[[{a, b}]], "2pi-|m|"},
        "id" -> "arg " <> labs[[a]] <> "," <> labs[[b]] <> " (2pi - |m|)", "rel" -> "mu", "sg" -> 1, "src" -> ai["src"], "obj" -> ai, "alts" -> {mkAlt["mu", 2 pp - ai["sg"] expr, 1]}|>]], {ai, Ainfo}];
   Do[Module[{a = bi["a"], b = bi["b"]},
      AppendTo[cs, <|"kind" -> "B0", "class" -> If[Lv[[a]] == Lv[[b]], "C pair", "levels"], "start" -> False, "key" -> {"B0", labs[[{a, b}]]},
        "id" -> "Re " <> labs[[a]] <> " - " <> labs[[b]], "rel" -> "Re", "sg" -> bi["sg"], "src" -> "C1 order by modulus", "obj" -> bi,
        "alts" -> {mkAlt["Re", (posP[{a, 0}] - posP[{b, 0}])[[1]], bi["sg"]]}|>]], {bi, B0info}];
   Do[AppendTo[cs, <|"kind" -> "DIR", "class" -> "edge direction", "start" -> False, "key" -> {"DIR", d["string"], d["edge"]},
       "id" -> "T[" <> d["string"] <> "] e" <> ToString[d["edge"]] <> " dir", "rel" -> "Re", "sg" -> d["dir"], "src" -> "skeleton (edge dir)", "obj" -> d,
       "alts" -> {mkAlt["Re", mRe[d["A"], d["B"]], d["dir"]]}|>], {d, dirEdges}];
   Do[AppendTo[cs, <|"kind" -> "S4", "class" -> "S4 " <> s["kindS4"], "start" -> False,
       "key" -> {"S4", labs[[s["si"]]], s["kindS4"], If[s["P"] === None, "", idLab[s["P"]]]},
       "id" -> "S4 T[" <> labs[[s["si"]]] <> "] " <> s["kindS4"] <> If[s["P"] === None, "", " " <> idStr[s["P"]]], "rel" -> s["rel"], "sg" -> s["sg"],
       "src" -> s["src"], "obj" -> s, "alts" -> {mkAlt[s["rel"], s["expr"], s["sg"]]}|>], {s, s4conds0}];
   cs];
tc0 = AbsoluteTime[];
conds = buildConds[];
Print["  ", Length[conds], " conditions built and compiled in ", Round[AbsoluteTime[] - tc0, 0.1], " s:  ", Tally[Map[{#["kind"], #["class"]} &, conds]]];
check["every margin compiles to an exact normalised sum of t^p s^q times polynomials in the atoms (q >= 0, and q = 0 only with p <= 0)",
  AllTrue[Flatten[conds[[All, "alts"]]], #["cm"]["ok"] && AllTrue[#["cm"]["terms"], Function[tm, tm[[2]] > 0 || tm[[1]] <= 0]] &]];
check["(B1) count = pairs, (B2) 221, (A) 72, (B0) 36, DIR 238, (S4) 33; the keys are distinct",
  Count[conds, _?(#["kind"] === "B1" &)] == Length[pairs] && Count[conds, _?(#["kind"] === "B2" &)] == 221 &&
   Count[conds, _?(#["kind"] === "A" &)] == 72 && Count[conds, _?(#["kind"] === "B0" &)] == 36 && Count[conds, _?(#["kind"] === "DIR" &)] == 238 &&
   Count[conds, _?(#["kind"] === "S4" &)] == 33 && DuplicateFreeQ[conds[[All, "key"]]]];
Print["  weights (k, m) of the primary relations: ", Tally[Map[{#["alts"][[1, "cm", "k"]], #["alts"][[1, "cm", "m"]]} &, conds]]];
Print["  largest tail exponent ratio 2p/q (p > 0): ", Max[Append[Flatten[Map[Function[tm, If[tm[[1]] > 0, 2 tm[[1]]/tm[[2]], Nothing]], Flatten[Map[#["cm"]["terms"] &, Flatten[conds[[All, "alts"]]]], 1]]], 0]]];

(* ============================== S6 the window lemma ============================== *)
section["S6  window lemma (certified): obstacles outside the windows are off the edges for all t >= 5"];
bxAll = mkBox[5, Infinity];       (* all t >= 5 *)
dSup = Table[hi[bxAll["shi"]^oo[[j]] cAbsHi[{dx[j], dy[j]} /. bxAll["vals"]]], {j, 9}];
Print["  sup_{t >= 5} |d_j| <= ", Thread[labs -> nd[dSup, 4]]];
minOut = Min[Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[Module[{ylo, yhi},
       {ylo, yhi} = MinMax[{leadY[ids[[e]]], leadY[ids[[e + 1]]]}];
       Table[Module[{ns = winLifts[j, ylo, yhi]},
         Min[ylo - (yOf[j] + 2 (First[ns] - 1)), (yOf[j] + 2 (Last[ns] + 1)) - yhi]], {j, 9}]], {e, Length[ids] - 1}]], {i, 9}]]];
check["every lift outside the windows has leading Im at least " <> ToString[minOut, InputForm] <> " pi (> 2 pi) away from the edge's leading Im range, and " <>
   ToString[minOut, InputForm] <> " pi - 2 max_j sup|d_j| > 0 (certified); the far end has no Im deviation",
  minOut > 2 && Min[piI] minOut - 2 Max[dSup] > 0];
(* (S3), certified constant: the partner of a C+ vertex (1,k) is (9,k-7), at P - V = s (D_9 - D_1) = -4 r (1 + eps) *)
epsS3 = Module[{z = {(dx[9] - dx[1]) /. bxAll["vals"], (dy[9] - dy[1]) /. bxAll["vals"]}}, hi[cAbsHi[cAdd[z, cSc[phR[1/20], 4]]]/4]];
check["(S3) constant: for all t >= 5 the C partner (9, k-7) lies at -4 r (1 + eps) from the C+ vertex (1, k) with |eps| <= " <> nd[epsS3, 4] <> " < 1/10 (certified on the box t >= 5)",
  epsS3 < 1/10];

classKey0[c_] := {c["kind"], c["class"]};
If[mode === "pilot",
  section["PILOT (no verdict): every condition on the first piece [5, 11/2] and on the tail box t >= " <> ToString[T1] <> "; measured"];
  Module[{t0 = AbsoluteTime[], r1, rT, t1, t2, bad1, badT, mem0 = MaxMemoryUsed[]},
   r1 = Table[certBox[c, mkBox[5, 11/2]], {c, conds}]; t1 = AbsoluteTime[] - t0;
   rT = Table[certBox[c, mkBox[T1, Infinity]], {c, conds}]; t2 = AbsoluteTime[] - t0 - t1;
   bad1 = Select[Transpose[{conds, r1}], ! #[[2, "ok"]] &]; badT = Select[Transpose[{conds, rT}], ! #[[2, "ok"]] &];
   Print["  piece [5, 11/2]: ", Round[t1, 0.1], " s for ", Length[conds], " conditions; not certified on the whole piece: ", Length[bad1]];
   Print["  tail t >= ", T1, ": ", Round[t2, 0.1], " s; not certified: ", Length[badT]];
   Print["  not certified on [5, 11/2]: ", Take[Map[{#[[1, "id"]], #[[1, "class"]], nd[#[[2, "lb"]], 4]} &, bad1], UpTo[40]]];
   Print["  not certified on the tail: ", Take[Map[{#[[1, "id"]], #[[1, "class"]], nd[#[[2, "lb"]], 4]} &, badT], UpTo[40]]];
   Print["  relations used on [5, 11/2] by the far pairs: ", Tally[Map[{#[[1, "class"]], #[[2, "rel"]]} &, Select[Transpose[{conds, r1}], Length[#[[1, "alts"]]] > 1 &]]]];
   Print["  min lb by class on [5, 11/2]: ", Map[{#[[1, 1]], nd[Min[#[[All, 2]]], 4]} &, GatherBy[Transpose[{classKey0 /@ conds, r1[[All, "lb"]]}], First]]];
   Print["  min lb by class on the tail: ", Map[{#[[1, 1]], nd[Min[#[[All, 2]]], 4]} &, GatherBy[Transpose[{classKey0 /@ conds, rT[[All, "lb"]]}], First]]];
   Print["  memory: MaxMemoryUsed ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   Print["  projection (assumption: cost per box constant, bisection rare): cover T1 = 12 ~ ", Round[14 t1 + t2], " s; T1 = 20 ~ ", Round[30 t1 + t2], " s of certification"]];
  Print["PILOT ONLY: no verdict"]; Exit[2]];

(* ============================== S7 the cover ============================== *)
section["S7  certification on the half-unit pieces of [5, " <> ToString[T1] <> "] (bisection <= 4) and on the tail box t >= " <> ToString[T1]];
tc0 = AbsoluteTime[];
res = Table[certCover[c, T1, 4], {c, conds}];
Print["  certification time ", Round[AbsoluteTime[] - tc0, 0.1], " s;  boxes built: ", Length[DownValues[mkBox]] - 1];
nFailP = Total[Length /@ res[[All, "fails"]]];
check["every condition is certified on every piece of [5, " <> ToString[T1] <> "] (" <> ToString[Total[Length /@ res[[All, "pieces"]]]] <> " pieces; failed pieces " <> ToString[nFailP] <> ")", nFailP == 0];
If[nFailP > 0, Print["  FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "fails"]], 5]} &, Select[Transpose[{conds, res}], #[[2, "fails"]] =!= {} &]], UpTo[30]]]];
check["for every condition the certified pieces tile [5, " <> ToString[T1] <> "] exactly", AllTrue[res, tilesQ[#["pieces"], 5, T1] &]];
check["every condition is certified on the tail box (all t >= " <> ToString[T1] <> ")", AllTrue[res, #["tail"]["ok"] &]];
If[! AllTrue[res, #["tail"]["ok"] &], Print["  TAIL FAILED: ", Take[Map[{#[[1, "id"]], N[#[[2, "tail", "lb"]], 5]} &, Select[Transpose[{conds, res}], ! #[[2, "tail", "ok"]] &]], UpTo[30]]]];
check["every fixed-sign condition is certified with its expected relation and sign (no fallback; the far pairs may use their alternatives)",
  AllTrue[Transpose[{conds, res}], Function[cr, Length[cr[[1, "alts"]]] > 1 || (AllTrue[cr[[2, "pieces"]], #[[5]] === cr[[1, "rel"]] && #[[6]] == cr[[1, "sg"]] &] &&
       cr[[2, "tail", "rel"]] === cr[[1, "rel"]] && cr[[2, "tail", "sg"]] == cr[[1, "sg"]])]]];
farUse = Tally[Flatten[Map[Join[#[[2, "pieces"]][[All, 5]], {#[[2, "tail", "rel"]]}] &, Select[Transpose[{conds, res}], Length[#[[1, "alts"]]] > 1 &]]]];
Print["  far pairs: relations used on the pieces and tails ", farUse];
farAlt = Select[Transpose[{conds, res}], Length[#[[1, "alts"]]] > 1 && ! AllTrue[Append[#[[2, "pieces"]][[All, 5]], #[[2, "tail", "rel"]]], Function[r, r === #[[1, "rel"]]]] &];
Print["  far pairs certified on some piece by an alternative relation: ", Length[farAlt], "  e.g. ", Take[Map[{#[[1, "id"]], Union[#[[2, "pieces"]][[All, 5]]]} &, farAlt], UpTo[12]]];
Print["  ... by string and relation set: ", Tally[Map[{#[[1, "obj"]]["string"], #[[1, "class"]], Union[Append[#[[2, "pieces"]][[All, 5]], #[[2, "tail", "rel"]]]]} &, farAlt]]];
check["the far pairs certified somewhere by an alternative relation (" <> ToString[Length[farAlt]] <> ") all lie on LAST edges (start or bend of label 2 -> far end: Re(B - A) = log 50, Im(B - A) ~ 6 pi, the foot changes sign at a finite t)",
  AllTrue[farAlt, MatchQ[#[[1, "obj"]]["B"], {"far", _}] &]];
classKey[c_] := Which[c["kind"] === "B1" && c["start"], {"B1", c["class"], "own start"}, True, {c["kind"], c["class"]}];
Print["  per class: number, max depth, min certified lower bound of sign*F over the pieces in [5, 6], over all pieces, and on the tail:"];
classRows = Map[Function[k, Module[{sel = Select[Transpose[{conds, res}], classKey[#[[1]]] === k &], lb56, lbAll, lbT, dep},
     lb56 = Min[Flatten[Map[Select[#[[2, "pieces"]], Function[pc, pc[[2]] <= 6]][[All, 4]] &, sel]]];
     lbAll = Min[Flatten[Map[#[[2, "pieces"]][[All, 4]] &, sel]]];
     lbT = Min[Map[#[[2, "tail", "lb"]] &, sel]];
     dep = Max[Flatten[Map[#[[2, "pieces"]][[All, 3]] &, sel]]];
     Print["    ", StringPadRight[StringRiffle[k, " / "], 46], StringPadLeft[ToString[Length[sel]], 5], "  depth ", dep, "   [5,6] ", nd[lb56, 4], "   all ", nd[lbAll, 4], "   tail ", nd[lbT, 4]];
     <|"class" -> k, "number" -> Length[sel], "depth" -> dep, "lb56" -> Floor[lb56 10^8]/10^8, "lbAll" -> Floor[lbAll 10^8]/10^8, "lbTail" -> Floor[lbT 10^8]/10^8|>]], Union[classKey /@ conds]];
worst = Take[SortBy[Map[{Min[#[[2, "pieces"]][[All, 4]]], #[[1, "id"]], #[[2, "pieces"]][[First[Ordering[#[[2, "pieces"]][[All, 4]], 1]], {1, 2}]], #[[1, "class"]]} &, Transpose[{conds, res}]], First], 12];
Print["  the twelve smallest certified normalised margins: ", Map[{nd[#[[1]], 4], #[[2]], #[[3]], #[[4]]} &, worst]];
(* per piece: the status over all conditions *)
pieceStatus = Module[{grid = Join[Table[{g, g + 1/2}, {g, 5, T1 - 1/2, 1/2}], {{T1, Infinity}}]},
   Map[Function[pc, Module[{lbs = {}, deps = {}, rels = {}, nOK = 0, nBad = 0, minC = None, minV = Infinity},
      Do[Module[{c = conds[[i]], r = res[[i]], sub},
         If[pc[[2]] === Infinity,
          If[r["tail", "ok"], nOK++; AppendTo[rels, r["tail", "rel"]]; If[r["tail", "lb"] < minV, minV = r["tail", "lb"]; minC = c["id"]], nBad++],
          sub = Select[r["pieces"], pc[[1]] <= #[[1]] && #[[2]] <= pc[[2]] &];
          If[sub =!= {} && tilesQ[sub, pc[[1]], pc[[2]]] && ! MemberQ[r["fails"], _?(pc[[1]] <= #[[1]] && #[[2]] <= pc[[2]] &)],
           nOK++; deps = Join[deps, sub[[All, 3]]]; rels = Join[rels, sub[[All, 5]]];
           If[Min[sub[[All, 4]]] < minV, minV = Min[sub[[All, 4]]]; minC = c["id"]], nBad++]]], {i, Length[conds]}];
      <|"piece" -> pc, "certified" -> nOK, "failed" -> nBad, "status" -> If[nBad == 0, "ALL CERTIFIED", "FAILED"], "maxDepth" -> If[deps === {}, 0, Max[deps]],
        "minLB" -> Floor[minV 10^8]/10^8, "minCondition" -> minC, "relationsUsed" -> Tally[rels]|>]], grid]];
Print["  per piece: ", Map[{#["piece"], #["status"], #["certified"], #["maxDepth"], nd[#["minLB"], 4], #["minCondition"]} &, pieceStatus]];
check["per piece: every piece of the cover and the tail has the status ALL CERTIFIED (" <> ToString[Length[pieceStatus]] <> " pieces incl. the tail)",
  AllTrue[pieceStatus, #["status"] === "ALL CERTIFIED" && #["certified"] == Length[conds] &]];
(* information: for the (B1) pairs certified by a foot relation (far pairs, C partners), is the sign of c ALSO certified, constant on every half-unit piece and the tail? *)
(* returns <|sg, minLB|>: the sign of c certified on every half-unit piece and on the tail (0 if not constant) and the minimum over them of the
   certified lower bound of sg * c/(t^k s^m) (the weight of c) *)
cAlsoSign[c_] := Module[{p = c["obj"], alt, rs},
   alt = mkAlt["c", mC[p["O"], p["A"], p["B"]], 0];
   rs = Append[Table[certBox[<|"alts" -> {alt}|>, mkBox[g, g + 1/2]], {g, 5, T1 - 1/2, 1/2}], certBox[<|"alts" -> {alt}|>, mkBox[T1, Infinity]]];
   If[Length[Union[rs[[All, "sg"]]]] == 1 && rs[[1, "sg"]] != 0, <|"sg" -> rs[[1, "sg"]], "minLB" -> Min[rs[[All, "lb"]]], "weight" -> {alt["cm"]["k"], alt["cm"]["m"]}|>,
    <|"sg" -> 0, "minLB" -> Missing["c not of constant sign"], "weight" -> {alt["cm"]["k"], alt["cm"]["m"]}|>]];
cInfo = Table[If[conds[[i, "kind"]] === "B1" && conds[[i, "rel"]] =!= "c", cAlsoSign[conds[[i]]], Missing["c is the relation"]], {i, Length[conds]}];
Print["  foot-relation pairs whose c sign is also certified constant everywhere (+1/-1) or not (0): ",
  Tally[Map[{#[[1, "class"]], #[[2, "sg"]]} &, Select[Transpose[{conds, cInfo}], ! MissingQ[#[[2]]] &]]]];
Print["  min certified c-margin (sg c/t^k s^m, over all pieces and the tail) of the foot-relation pairs, by class: ",
  Map[{#[[1, 1]], nd[Min[#[[All, 2]]], 4]} &, GatherBy[Map[{#[[1, "class"]], #[[2, "minLB"]]} &, Select[Transpose[{conds, cInfo}], ! MissingQ[#[[2]]] && #[[2, "sg"]] != 0 &]], First]]];
check["every far pair (" <> ToString[Count[conds, _?(StringStartsQ[#["class"], "far"] &)]] <> ") has, in addition, a certified CONSTANT sign of c on every piece and on the tail (so c alone excludes it from the edge for all t >= 5)",
  AllTrue[Select[Transpose[{conds, cInfo}], StringStartsQ[#[[1, "class"]], "far"] &], #[[2, "sg"]] != 0 &]];
(* information: the certified lower bound of |Re(B - A)|/|Im(B - A)| of the first edges, over the cover *)
(* ratio = t^(kR - kI) F_R/F_I (both weights have m = 0); on a box with t >= ta and kR >= kI it is >= ta^(kR - kI) min F_R / max F_I *)
vertRatio = Map[Function[s, Module[{cmR = compileM[s["sgRe"] mRe[s["A"], s["B"]]], cmI = compileM[s["sgIm"] mIm[s["A"], s["B"]]], bxs},
     bxs = Join[Table[mkBox[g, g + 1/2], {g, 5, T1 - 1/2, 1/2}], {mkBox[T1, Infinity]}];
     If[! (cmR["m"] == 0 && cmI["m"] == 0 && cmR["k"] >= cmI["k"]), {labs[[s["si"]]], Missing["weights"]},
      {labs[[s["si"]]], Min[Map[Function[bx, Module[{FR = evalCM[cmR, bx], FI = evalCM[cmI, bx]},
           If[Min[FI] > 0 && Min[FR] > 0, bx["ta"]^(cmR["k"] - cmI["k"]) Min[FR]/Max[FI], 0]]], bxs]]}]]], Select[s4conds0, #["kindS4"] === "vert" &]];
Print["  certified lower bounds of |Re(B - A)|/|Im(B - A)| of the first edges, all t >= 5: ", Map[{#[[1]], nd[#[[2]], 4]} &, vertRatio]];

(* ============================== S8 numerical sanity at the truth times ============================== *)
section["S8  numerical sanity (NOT a certificate): C1's 400-digit roots at t = 5, 6, 8, 10, 12, 16, 20"];
truth = Global`pkgGet[fTruth];
tTimes = {5, 6, 8, 10, 12, 16, 20};
trueEll[t_] := Table[Module[{u = truth["u"][t][corn[[j]]], e1 = bd[labs[[j]]]["ell1"][t]}, N[e1 + 2 Pi I hypN[[j]] + Log[u Exp[-e1]], 80]], {j, 9}];
boxAt[t_] := If[t >= T1, mkBox[T1, Infinity], mkBox[Floor[2 t]/2, Floor[2 t]/2 + 1/2]];
relUsedAt[i_, t_] := Module[{hit},
   If[t >= T1, {res[[i, "tail", "rel"]], res[[i, "tail", "sg"]]},
    hit = SelectFirst[res[[i, "pieces"]], #[[1]] <= t <= #[[2]] &]; {hit[[5]], hit[[6]]}]];
directVal[c_, rel_, ells_, posN_] := Module[{o = c["obj"]},
   Switch[c["kind"],
    "B1", Module[{zo = posN[o["O"]], za = posN[o["A"]], zb = posN[o["B"]]},
     Switch[rel, "c", Im[(zo - za) Conjugate[zb - za]], "fb", Re[(zo - za) Conjugate[zb - za]], "fa", Re[(zo - zb) Conjugate[zb - za]]]],
    "B2", Im[(posN[o["W"]] - posN[o["V"]]) Conjugate[posN[o["V"]] - posN[o["P"]]]],
    "A", Module[{m = Im[ells[[o["a"]]] - ells[[o["b"]]]] - 2 Pi o["n"]}, If[rel === "m", m, 2 Pi - o["sg"] m]],
    "B0", Re[ells[[o["a"]]] - ells[[o["b"]]]],
    "DIR", Re[posN[o["B"]] - posN[o["A"]]],
    "S4", Module[{za = posN[o["A"]], zb = posN[o["B"]]},
     Switch[rel, "Re", Re[zb - za], "Im", Im[zb - za], "V", o["sgRe"] Re[zb - za] - o["sgIm"] Im[zb - za], "RePA", Re[posN[o["P"]] - za], "ImPA", Im[posN[o["P"]] - za],
      "c", Im[(posN[o["P"]] - za) Conjugate[zb - za]]]]]];
Module[{bad = {}, nOK = 0, badD = {}, maxRel = 0, nVal = 0},
  Do[Module[{ells = trueEll[t], sv = N[Exp[-t/2], 80], Dn, bx = boxAt[t], posN},
     Dn = Table[(ells[[j]] - (Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi yOf[j]))/sv^oo[[j]], {j, 9}];
     If[! AllTrue[Range[9], inIv[dx[#] /. bx["vals"], Re[Dn[[#]]]] && inIv[dy[#] /. bx["vals"], Im[Dn[[#]]]] &], AppendTo[badD, t]];
     posN[{j_Integer, n_Integer}] := ells[[j]] + 2 Pi I n;
     posN[{"far", k0_Integer}] := Log[50] + Re[ells[[2]]] + I Pi k0;
     Do[Module[{c = conds[[i]], used = relUsedAt[i, t], okI = True},
        Do[Module[{cm = a["cm"], direct, Fv, Fi},
           direct = N[directVal[c, a["rel"], ells, posN]/(t^cm["k"] sv^cm["m"]), 40];
           Fv = N[numCM[cm, t, sv, Dn], 40]; Fi = evalCM[cm, bx]; nVal++;
           maxRel = Max[maxRel, Abs[Fv - direct]/Max[10^-30, Abs[direct]]];
           If[! (inIv[Fi, Fv] && Abs[Fv - direct] <= 10^-30 (1 + Abs[direct])), okI = False];
           If[a["rel"] === used[[1]] && ! (used[[2]] Fv > 0), okI = False]], {a, c["alts"]}];
        If[okI, nOK++, AppendTo[bad, {t, c["id"], used}]]], {i, Length[conds]}]], {t, tTimes}];
  If[doCtl, Module[{t = 10, ells = trueEll[10], sv = N[Exp[-5], 80], Dn, posN, c = conds[[1]], cm, cmBad, d1, d2},
     Dn = Table[(ells[[j]] - (Lv[[j]] t + lvec[[j]] . Log[{2, 3, 5}] + I Pi yOf[j]))/sv^oo[[j]], {j, 9}];
     posN[{j_Integer, n_Integer}] := ells[[j]] + 2 Pi I n; posN[{"far", k0_Integer}] := Log[50] + Re[ells[[2]]] + I Pi k0;
     cm = c["alts"][[1, "cm"]]; cmBad = cm; cmBad["terms"] = MapAt[(1 + 10^-25) # &, cm["terms"], {1, 3}];
     d1 = Abs[N[numCM[cm, t, sv, Dn] - directVal[c, c["alts"][[1, "rel"]], ells, posN]/(t^cm["k"] sv^cm["m"]), 40]];
     d2 = Abs[N[numCM[cmBad, t, sv, Dn] - directVal[c, c["alts"][[1, "rel"]], ells, posN]/(t^cm["k"] sv^cm["m"]), 40]];
     control["the compiled-versus-direct comparison resolves a relative change 10^-25 of one coefficient (" <> c["id"] <> ": deviation " <> nd[d1, 3] <> " -> " <> nd[d2, 3] <> ")",
      d1 <= 10^-30 (1 + Abs[N[numCM[cm, t, sv, Dn], 40]]) && d2 > 10^-30 (1 + Abs[N[numCM[cm, t, sv, Dn], 40]])]]];
  check["the true D_j at t = 5, 6, 8, 10, 12, 16, 20 lie in the box rectangles (D = (ell - L t - l - i pi y)/s^o)", badD === {}];
  check["at t = 5, 6, 8, 10, 12, 16, 20, for all " <> ToString[Length[conds]] <> " conditions (" <> ToString[nVal] <> " relation values): compiled value = direct value (max rel. dev. " <>
     nd[maxRel, 3] <> "), inside the box interval, and the relation used by the certificate there has the certified sign", bad === {}];
  If[bad =!= {}, Print["  BAD: ", Take[bad, UpTo[12]]]]];

(* ============================== S9 controls ============================== *)
If[doCtl,
section["S9  controls (each must be detected)"];
bx1 = mkBox[5, 11/2]; bxT = mkBox[T1, Infinity];
fixedQ[c_] := Length[c["alts"]] == 1 && c["alts"][[1, "sg"]] != 0;
flipC[c_] := Join[c, <|"alts" -> Map[Join[#, <|"sg" -> -#["sg"]|>] &, c["alts"]]|>];
fixedConds = Select[conds, fixedQ];
Module[{n1 = Count[fixedConds, _?(certBox[flipC[#], bx1]["ok"] &)], nT = Count[fixedConds, _?(certBox[flipC[#], bxT]["ok"] &)]},
  control["all " <> ToString[Length[fixedConds]] <> " fixed-sign conditions with the sign FLIPPED are refused on [5, 11/2] (" <> ToString[n1] <> " accepted) and on the tail (" <> ToString[nT] <> " accepted)", n1 == 0 && nT == 0]];
Module[{farC = Select[conds, Length[#["alts"]] > 1 &], prim, n1, nT},
  prim[c_] := <|"alts" -> {Join[c["alts"][[1]], <|"sg" -> -c["alts"][[1, "sg"]]|>]}|>;
  n1 = Count[farC, _?(certBox[prim[#], bx1]["ok"] &)]; nT = Count[farC, _?(certBox[prim[#], bxT]["ok"] &)];
  Print["  (information) far pairs whose REVERSED foot relation is certified on [5, 11/2]: ", n1, " of ", Length[farC]];
  control["all " <> ToString[Length[farC]] <> " far pairs with the foot relation REVERSED (f > 0 behind, f < l beyond; no other alternative) are refused on the tail t >= " <>
    ToString[T1] <> " (" <> ToString[nT] <> " accepted)", Length[farC] > 0 && nT == 0]];
(* the exponentially small margins = the conditions of weight m >= 1: 114 plateau pairs, the node pair (A), the C pair (B0) and the four (S4) wedge
   conditions whose margin is Re(ell_6 - ell_1) (T[1]: (9,-8), (9,-7), (9,-6)) or Im(ell_1 - ell_6) - 14 pi (T[6]: the partner (1,8)) *)
expSmall = Select[conds, #["alts"][[1, "cm", "m"]] >= 1 &];
Print["  exponentially small conditions (weight s): ", Tally[Map[#["class"] &, expSmall]]];
Module[{nOk, bx0},
  noPsi = True; bx0 = mkBoxRaw[5, 11/2]; noPsi = False;
  nOk = Count[expSmall, _?(certBox[#, bx0]["ok"] &)];
  control["with psi omitted (D = enclosure error only) none of the " <> ToString[Length[expSmall]] <> " exponentially small conditions (114 plateau pairs, the node pair (A), the C pair (B0), 4 of (S4)) is certified on [5, 11/2] (" <> ToString[nOk] <> " certified)",
   Length[expSmall] == 120 && Count[expSmall, _?(StringStartsQ[#["class"], "plateau"] &)] == 114 && nOk == 0]];
Module[{bxW, nRef},
  sigC = -sigC;  (* the node data exchanged: 2 Log(1 - r) at C+, 2 Log(1 + r) at C- *)
  bxW = mkBoxRaw[5, 11/2];
  nRef = Count[expSmall, _?(! certBox[#, bxW]["ok"] &)];
  sigC = -sigC;
  control["with the node data exchanged (2 Log(1 - r) at C+, 2 Log(1 + r) at C-) all " <> ToString[Length[expSmall]] <> " exponentially small conditions are refused on [5, 11/2] (" <> ToString[nRef] <> ")",
   Length[expSmall] == 120 && nRef == 120]];
check["node data restored", sigC === {1, 0, 0, 0, 0, 0, 0, 0, -1} && cTerms === Table[cTermsOf[cQ[[j]]], {j, 9}]];
Module[{sub, nRef},
  curN = hypN; curN[[2]] += 1;                                                    (* the lift of 2 (p7) shifted by one *)
  sub = Select[pairs, (#["O"][[1]] === 2 || #["A"][[1]] === 2 || #["B"][[1]] === 2) && ! StringStartsQ[#["cls"], "far"] &];
  nRef = Count[sub, _?(Function[p, Module[{ex = expTab[{p["string"], p["edge"], p["O"]}], cm},
        cm = compileM[Switch[ex["rel"], "c", mC[p["O"], p["A"], p["B"]], "fb", mFb[p["O"], p["A"], p["B"]], "fa", mFa[p["O"], p["A"], p["B"]]]];
        ! (lbOf[evalCM[cm, bx1], ex["sg"]] > 0)]])];
  curN = hypN;
  control["with the lift of 2 shifted by one (N_2 = 9), some of the " <> ToString[Length[sub]] <> " (edge, obstacle) sides involving label 2 are refused with the frozen signs (" <> ToString[nRef] <> " refused)", nRef > 0]];
check["N restored", curN === hypN];
Module[{ents, nRef},
  curN = hypN; curN[[6]] += 1;                                                    (* the lift of 4 (E5&E6) shifted by one: N_4 = 9 *)
  ents = Select[crossPairs, #["O"][[1]] == 6 && #["O"][[2]] == SelectFirst[gEdge[#][[2]], Function[en, en[[1]] == 6]][[4]] &];   (* the lift nBelow of each entry *)
  nRef = Count[ents, _?(Function[p, ! (lbOf[evalCM[compileM[mC[p["O"], p["A"], p["B"]]], bx1], expTab[{p["string"], p["edge"], p["O"]}]["sg"]] > 0)])];
  curN = hypN;
  control["with the lift of 4 (E5&E6) shifted by one (N_4 = 9), the lift nBelow of EVERY one of the " <> ToString[Length[ents]] <> " E5&E6 crossing entries is refused on [5, 11/2] with its frozen side (" <> ToString[nRef] <> " refused)",
   Length[ents] == 117 && nRef == 117]];
check["N restored (2)", curN === hypN];
Module[{saveG = gsk, chg, nRef},
  gsk[[1, "edges", 1, 2, 1, 4]] = gsk[[1, "edges", 1, 2, 1, 4]] + 1;     (* one skeleton entry changed: T[1] edge 1, E2&E1 nBelow -8 -> -7 *)
  chg = Select[crossPairs, crossSign[#] != expTab[{#["string"], #["edge"], #["O"]}]["sg"] &];
  nRef = Count[chg, _?(Function[p, ! (lbOf[evalCM[compileM[mC[p["O"], p["A"], p["B"]]], bx1], crossSign[p]] > 0)])];
  gsk = saveG;
  control["with one skeleton entry changed (T[1] edge 1, E2&E1 nBelow -8 -> -7), the changed expected sides (" <> ToString[Length[chg]] <> ") are all refused on [5, 11/2] (" <> ToString[nRef] <> ")",
   Length[chg] >= 1 && nRef == Length[chg]]];
check["skeleton restored", gsk === Table[geo["skeleton"][labs[[i]]], {i, 9}]];
Module[{sel, nRef},
  sel = Select[conds, MemberQ[{"plateau@A", "plateau@B"}, #["class"]] && MemberQ[{"fa", "fb"}, #["rel"]] && ! #["obj"]["start"] &];
  sel = Select[sel, gVtxAt[#["obj"], If[#["class"] === "plateau@A", "A", "B"]][[1]] === "vtx" &];
  nRef = Count[sel, _?(Function[c, Module[{p = c["obj"], alt},
        alt = If[c["rel"] === "fb", mkAlt["fa", mFa[p["O"], p["A"], p["B"]], 1], mkAlt["fb", mFb[p["O"], p["A"], p["B"]], -1]];
        ! certBox[<|"alts" -> {alt}|>, bx1]["ok"]]])];
  control["the C-turn partner relations swapped (behind <-> beyond) are refused on [5, 11/2] for all " <> ToString[Length[sel]] <> " (" <> ToString[nRef] <> ")", Length[sel] == 112 && nRef == 112]];
Module[{minOut0},
  minOut0 = Min[Flatten[Table[Module[{ids = vids[strs[[i]]]}, Table[Module[{ylo, yhi},
         {ylo, yhi} = MinMax[{leadY[ids[[e]]], leadY[ids[[e + 1]]]}];
         Table[Module[{nlo = Ceiling[(ylo - yOf[j])/2], nhi = Floor[(yhi - yOf[j])/2]},
           Min[ylo - (yOf[j] + 2 (nlo - 1)), (yOf[j] + 2 (nhi + 1)) - yhi]], {j, 9}]], {e, Length[ids] - 1}]], {i, 9}]]];
  control["with windows of width 0 the exclusion inequality is NOT certified (min distance " <> ToString[minOut0, InputForm] <> " pi < 2 max sup|d|)", ! (Min[piI] minOut0 - 2 Max[dSup] > 0)]];
Module[{pc = res[[1, "pieces"]]}, control["the tiling test detects a removed piece", tilesQ[pc, 5, T1] && ! tilesQ[Delete[pc, Ceiling[Length[pc]/2]], 5, T1]]];
Module[{sel = Select[conds, #["kind"] === "S4" && #["class"] === "S4 dir" &], nRef},
  nRef = Count[sel, _?(! certBox[flipC[#], bx1]["ok"] &)];
  control["(S4) with inward and outward exchanged, all nine start directions are refused on [5, 11/2] (" <> ToString[nRef] <> ")", Length[sel] == 9 && nRef == 9]];
Module[{s = SelectFirst[s4conds0, #["si"] == 2 && #["kindS4"] === "vert" &], alt},
  alt = mkAlt["V10", s["sgRe"] mRe[s["A"], s["B"]] - 10 s["sgIm"] mIm[s["A"], s["B"]], 1];
  control["(S4) the vertical criterion is not vacuous: |Re(B - A)| > 10 |Im(B - A)| for the first edge of T[2] is refused on [5, 11/2]", ! certBox[<|"alts" -> {alt}|>, bx1]["ok"]]];
];

(* ============================== S10 the data file ============================== *)
section["S10  data file"];
rd8[x_] := Floor[x 10^8]/10^8;
outF = FileNameJoin[{myDir, "data", "stab-two-T" <> ToString[T1] <> ".m"}];
Global`pkgPut[<|"note" -> "agent c3-two (E8 stage C3, lr8c23, second independent implementation), st8-a.wls: certified stability conditions (A), (B0), (B1) incl. every own-start pair, (B2), the edge directions and the start conditions (S4) for all t >= 5, under N = (0,8,7,7,7,8,7,7,7) (tracker order) and the C1 enclosure lemma (files of record 6afcd0bb / 120d2e87). Cover: half-unit pieces of [5, T1] (bisected up to 4 times) + the tail box t >= T1. Margins normalised by the dominant monomial t^k s^m. lb = certified lower bound of sign*F (rounded down to 1e-8).",
   "T1" -> T1, "hypN" -> Thread[labs -> hypN], "inputs" -> <|"defdata" -> sha256[fDef], "enclosures" -> sha256[fEnc], "enclosuresCompact" -> sha256[fEncC], "corners" -> sha256[fCor],
     "b2geom" -> sha256[fGeo], "b2skeleton" -> sha256[fSkel], "b2events" -> sha256[fEv], "truth" -> sha256[fTruth], "script" -> sha256[FileNameJoin[{myDir, "st8-a.wls"}]],
     "library" -> sha256[FileNameJoin[{myDir, "st8-lib.wl"}]]|>,
   "canonicalForm" -> "B1: {\"B1\", string, edge index (1 = from the start), A, B, obstacle} with ids {label, n} or {\"far\", k0}; B2: {\"B2\", string, bend index, vertex}; A: {\"A\", {a, b} (tracker order), \"m\" | \"2pi-|m|\"}; B0: {\"B0\", {a, b}}; DIR: {\"DIR\", string, edge}; S4: {\"S4\", string, \"dir\" | \"rot\" | \"vert\" | \"wedge\", lift or \"\"}",
   "relations" -> "c = Im[(O-A) conj(B-A)]; fb = Re[(O-A) conj(B-A)] (foot); fa = Re[(O-B) conj(B-A)] (foot minus length); T = Im[(W-V) conj(V-P)]; m = Im(ell_a - ell_b) - 2 pi n_ab; mu = 2 pi - sg m; Re = Re(ell_a - ell_b) (B0) or Re(B - A) (DIR, S4 dir); Im = Im(B - A) (S4 rot); V = sgRe Re(B-A) - sgIm Im(B-A) (S4 vert); RePA = Re(P - A), ImPA = Im(P - A) (S4 wedge). Required: sg * relation > 0.",
   "conditions" -> Table[Module[{c = conds[[i]], r = res[[i]], pcs = res[[i, "pieces"]]},
      <|"key" -> c["key"], "kind" -> c["kind"], "class" -> c["class"], "start" -> c["start"], "relation" -> c["rel"], "expectedSign" -> c["sg"], "signSource" -> c["src"],
        "weight" -> {c["alts"][[1, "cm", "k"]], c["alts"][[1, "cm", "m"]]},
        "minLB" -> rd8[Min[pcs[[All, 4]]]], "minLBpiece" -> pcs[[First[Ordering[pcs[[All, 4]], 1]], {1, 2}]], "minLB56" -> rd8[Min[Select[pcs, #[[2]] <= 6 &][[All, 4]]]],
        "tailLB" -> rd8[r["tail", "lb"]], "maxDepth" -> Max[pcs[[All, 3]]], "relationsUsed" -> Union[Append[pcs[[All, 5]], r["tail", "rel"]]],
        "cSign" -> If[c["kind"] =!= "B1", Missing["not B1"], If[c["rel"] === "c", c["sg"], cInfo[[i, "sg"]]]],
        "cMinLB" -> If[c["kind"] === "B1" && c["rel"] =!= "c", If[NumericQ[cInfo[[i, "minLB"]]], rd8[cInfo[[i, "minLB"]]], cInfo[[i, "minLB"]]], Missing["c is the relation or not B1"]],
        "cWeight" -> If[c["kind"] === "B1" && c["rel"] =!= "c", cInfo[[i, "weight"]], Missing["c is the relation or not B1"]],
        "footPieces" -> If[Length[c["alts"]] > 1, Map[{#[[1]], #[[2]]} &, Select[pcs, #[[5]] === c["rel"] &]], Missing["single relation"]],
        "footOnTail" -> If[Length[c["alts"]] > 1, r["tail", "rel"] === c["rel"], Missing["single relation"]],
        "leadingForm" -> ToString[Total[Map[If[#[[1]] == 0 && #[[2]] == 0, #[[3]], 0] &, c["alts"][[1, "cm", "terms"]]]], InputForm],
        "allPiecesAndTailCertified" -> (r["fails"] === {} && r["tail", "ok"] && tilesQ[pcs, 5, T1])|>], {i, Length[conds]}],
   "pieceStatus" -> pieceStatus, "classes" -> classRows, "dSup" -> Thread[labs -> dSup], "windowMinOut" -> minOut, "epsS3" -> epsS3,
   "vertRatio" -> Map[{#[[1]], rd8[#[[2]]]} &, vertRatio],
   "pairsBySet" -> Map[{#["string"], #["edge"], idLab[#["O"]], #["cls"]} &, pairs]|>, outF];
Print["  wrote ", outF, "  sha256 ", sha256[outF]];
finish[];
