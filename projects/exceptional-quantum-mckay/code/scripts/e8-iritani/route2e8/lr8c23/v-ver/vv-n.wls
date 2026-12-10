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
(* vv-n.wls -- agent v-ver (E8 lr8c23, verifier round 1, 16 Oct 2026): NUMERICAL consistency of the CERTIFIED lower bounds of BOTH C3
   implementations against an admissible position set (NOT a proof; a test that the certified bounds are not too large).
   The model: theta = 0, i.e. ell_b(t) = ell1_b(t) + 2 pi i N_b exactly (C1's ell1 Functions, 80 digits).  |theta| = 0 <= E_b, so the model
   is one of the position sets that every certified box statement covers: at every t of a certified piece the model's normalised margin
   sign * M/(t^k s^m) must be >= the certified lower bound of that piece.  My own margin code (direct complex arithmetic on the positions,
   from the condition records), not the agents' compiled expressions.
     c3-one: every condition, every piece of cover A ([5, 20] + tail t >= 20) and cover B ([5, 12] + tail t >= 12), from data/s8-cert-*.m
             (lower bounds stored rounded to 12 digits: tolerance 1e-10 relative);
     c3-two: every condition, its relation of record and certifiedMinMargin (valid for all t >= 5; exact rationals rounded down).
   Times: [5, 6] step 1/20, [6, 20] step 1/4, and 21, 23, 25, 30, 40, 60, 100.
   Controls (must be detected): the model with psi omitted; the model with N_6 + 1; flipped expected signs; the far end at log(1/50). *)
$HistoryLength = 0;
t00 = AbsoluteTime[];
myDir = DirectoryName[First[$ScriptCommandLine]];
P = Global`pkgVProj;
LR = (Global`pkgVSP <> "/lr8c23");
fDef = P <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-defdata.m";
fEnc = P <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m";
fOneConds = LR <> "/c3-one/data/s8-conds.m";
fTwo = LR <> "/c3-two/data/stab-two.m";
partF[g_, p_] := LR <> "/c3-one/data/s8-cert-" <> g <> "-p" <> ToString[p] <> "of3.m";
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
npass = 0; nfail = 0; nctl = 0; nctlOK = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, If[info === "", "", "  " <> ToString[info]]],
     nfail++; Print["FAIL  ", name, If[info === "", "", "  " <> ToString[info]]]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlOK++; Print["PASS  CONTROL detected: ", name, If[info === "", "", "  " <> ToString[info]]],
     nfail++; Print["FAIL  CONTROL NOT detected: ", name, If[info === "", "", "  " <> ToString[info]]]]);

chk["inputs bound: defdata cf25a987, C1 file 6afcd0bb, c3-one s8-conds 80fcf8d2 and its six certificate parts (sha256 of REPORT section 9), c3-two stab-two 3109e14d",
  sha[fDef] === "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0" && sha[fEnc] === "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d" &&
   sha[fOneConds] === "80fcf8d280ff0c5b665184c0b8d33097475d7ae7b751ea942edb6521bfa841b5" && sha[fTwo] === "3109e14ddb5a0430274e4742b19f87e398dbecff71b71c772b5b41c93b4f10f3" &&
   Map[sha[partF @@ #] &, {{"A", 1}, {"A", 2}, {"A", 3}, {"B", 1}, {"B", 2}, {"B", 3}}] ===
    {"1c7971691d687d71f424613c2a2cfa022f9979feeb2418eb8993aa2f5b40b880", "61f482efc5978f3fd6fe14f2d15df8a4b0dbcf3c40b3d38072578cfcd168af72",
     "1c4261d7a229d67b876465050717e43cf1b6ffc0f309ac7c0bc49d5d07a02870", "63ac9c7e1ac0d0dccbc23742a54a10188d61f97f0ddbbc7a4e66a25a79591ea9",
     "7f96d102f74e94d4bfab9f44afd4326c013b7e45bf09d8738d491aab29ea745d", "baca3a0bf9cbd4c8133d1e170725c60df78bb0cdcff6cefd56b93ea55675c519"}];
enc = Global`pkgGet[fEnc]; def = Global`pkgGet[fDef];
labs = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
NhyP = {0, 8, 7, 7, 7, 8, 7, 7, 7};
strs = def["strings"];
vidsT[i_] := Join[{{strs[[i, "jo"]], strs[[i, "nStart"]]}}, strs[[i, "canon"]][[All, 1]], {"far"}];
sIdx[lab_] := sIdx[lab] = First[FirstPosition[labs, lab]];
twoPiIN[n_] := twoPiIN[n] = N[2 Pi I n, prec];
prec = 80;
(* model positions at time t; options: psi omitted (theta = -psi), N shift, far-end log *)
modelEll[t_, Nv_, noPsi_] := Table[If[! noPsi, N[enc["bounds"][labs[[j]]]["ell1"][t], prec] + 2 Pi I Nv[[j]],
     Module[{bd = enc["bounds"][labs[[j]]], l0}, l0 = bd["logLamStarCan"] /. Global`r -> 0;
      N[bd["level"] t + l0 + I Pi bd["phaseOverPi"], prec] + 2 Pi I Nv[[j]]]], {j, 9}];
farLog = Log[50];
posOf[ells_, k0_][{j_Integer, n_Integer}] := ells[[j]] + twoPiIN[n];
posOf[ells_, k0_]["far"] := N[farLog, prec] + Re[ells[[2]]] + N[I Pi k0, prec];
imC[x_, y_] := Im[x Conjugate[y]]; reC[x_, y_] := Re[x Conjugate[y]];

(* ---------------- c3-one ---------------- *)
oneD = Global`pkgGet[fOneConds]; oneC = oneD["conds"]; oneW = oneD["weights"];
chk["c3-one: 5368 records with weights", Length[oneC] == 5368 && Length[oneW] == 5368];
mSign1 = Association[Map[#["pair"] -> #["sgn"] &, Select[oneC, #["kind"] === "A" && #["alt"] === "m" &]]];
oneM[c_, ells_] := Module[{i, k0, pf, A, B, O},
   Switch[c["kind"],
    "B1" | "S3", i = sIdx[c["string"]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0]; A = pf[c["A"]]; B = pf[c["B"]]; O = pf[c["O"]];
     Switch[c["alt"], "c", imC[O - A, B - A], "fb", reC[O - A, B - A], "fa", reC[O - B, B - A]],
    "B2", i = sIdx[c["string"]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0];
     Module[{ids = vidsT[i], k = c["bend"]}, imC[pf[ids[[k + 2]]] - pf[ids[[k + 1]]], pf[ids[[k + 1]]] - pf[ids[[k]]]]],
    "A", Module[{a = c["pair"][[1]], b = c["pair"][[2]], m}, m = Im[ells[[a]] - ells[[b]]] - N[2 Pi c["n"], prec];
      If[c["alt"] === "m", m, 2 Pi - mSign1[c["pair"]] m]],
    "B0", Re[ells[[c["pair"][[1]]]] - ells[[c["pair"][[2]]]]],
    "S4", i = sIdx[c["string"]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0]; A = pf[c["A"]]; B = pf[c["B"]];
     Switch[c["alt"], "dir", Re[B - A], "rot", Im[B - A], "nv", Re[(c["signs"][[1]] + I c["signs"][[2]]) (B - A)], "pRe", Re[pf[c["O"]] - A], "pIm", Im[pf[c["O"]] - A]]]];
(* the certified pieces of both covers *)
pieceTab = <||>; tailTab = <||>;
Do[Module[{d = Global`pkgGet[partF[g, p]]},
   Do[Module[{seg = cc["segments"]},
      If[Length[seg] != 1, Print["  multi-segment schedule: ", cc["id"]]];
      pieceTab[{g, cc["idx"]}] = seg[[1, "pieces"]]; tailTab[{g, cc["idx"]}] = seg[[1, "tail", "lb"]]], {cc, d["conditions"]}]], {g, {"A", "B"}}, {p, 3}];
chk["c3-one: every condition has pieces and a tail lower bound in both covers", Length[pieceTab] == 2 5368 && Length[tailTab] == 2 5368];
T1of = <|"A" -> 20, "B" -> 12|>;
tGrid = Join[Range[5, 6, 1/20], Range[25/4, 20, 1/4], {21, 23, 25, 30, 40, 60, 100}];
Print["  times: ", Length[tGrid]];
(* violations of c3-one's bounds for a model *)
viol1[Nv_, noPsi_, flip_] := Module[{bad = {}, nCmp = 0, minRel = <||>},
   Do[Module[{ells = modelEll[t, Nv, noPsi], sv = N[Exp[-t/2], prec]},
      Do[Module[{c = oneC[[i]], w = oneW[[i]], F},
         F = (If[flip, -1, 1] c["sgn"]) oneM[c, ells]/(t^w[[1]] sv^w[[2]]);
         Do[If[t <= T1of[g],
            Do[If[pc[[1]] <= t <= pc[[2]], nCmp++; If[! (F >= pc[[4]] - 10^-10 Abs[pc[[4]]] - 10^-40), AppendTo[bad, {i, g, t, N[F, 8], pc[[4]]}]];
                minRel[{g, i}] = Min[Lookup[minRel, Key[{g, i}], Infinity], F - pc[[4]]]], {pc, pieceTab[{g, i}]}],
            nCmp++; If[! (F >= tailTab[{g, i}] - 10^-10 Abs[tailTab[{g, i}]] - 10^-40), AppendTo[bad, {i, g, t, N[F, 8], tailTab[{g, i}]}]]], {g, {"A", "B"}}]],
       {i, Length[oneC]}]], {t, tGrid}];
   <|"bad" -> bad, "n" -> nCmp, "minRel" -> minRel|>];
tb = AbsoluteTime[];
r1 = viol1[NhyP, False, False];
Print["  c3-one: ", r1["n"], " comparisons in ", Round[AbsoluteTime[] - tb], " s; violations ", Length[r1["bad"]], If[r1["bad"] =!= {}, " e.g. " <> ToString[Take[r1["bad"], UpTo[5]]], ""]];
chk["c3-one: at every grid time the model's normalised margin is >= the certified lower bound of every piece of both covers containing it, and of the tails (" <>
   ToString[r1["n"]] <> " comparisons)", r1["bad"] === {}];
(* how close: the smallest (model - certified) per class over the grid *)
gapCls = GroupBy[Map[{{oneC[[#[[2]], "kind"]], oneC[[#[[2]], "class"]]}, r1["minRel"][#]} &, Keys[r1["minRel"]]], First -> Last, Min];
Print["  c3-one: smallest (model F - certified lb) on the pieces, by class: ", Map[{#, N[gapCls[#], 4]} &, Keys[gapCls]]];

(* ---------------- c3-two ---------------- *)
twoD = Global`pkgGet[fTwo]; twoC = twoD["conditions"];
chk["c3-two: 5497 records", Length[twoC] == 5497];
idT[x_] := If[MatchQ[x, {"far", _}], "far", {sIdx[x[[1]]], x[[2]]}];
mSign2 = Association[Map[#["key"][[2]] -> #["expectedSign"] &, Select[twoC, #["kind"] === "A" && #["key"][[3]] === "m" &]]];
s4Sign2 = Association[Map[{#["key"][[2]], #["key"][[3]]} -> #["expectedSign"] &, Select[twoC, #["kind"] === "S4" && MemberQ[{"dir", "rot"}, #["key"][[3]]] &]]];
twoM[c_, ells_] := Module[{key = c["key"], rel = c["relationOfRecord"], i, k0, pf, A, B, O},
   Switch[c["kind"],
    "B1", i = sIdx[key[[2]]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0]; A = pf[idT[key[[4]]]]; B = pf[idT[key[[5]]]]; O = pf[idT[key[[6]]]];
     Switch[rel, "c", imC[O - A, B - A], "fb", reC[O - A, B - A], "fa", reC[O - B, B - A]],
    "B2", i = sIdx[key[[2]]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0];
     Module[{ids = vidsT[i], k = key[[3]]}, imC[pf[ids[[k + 2]]] - pf[ids[[k + 1]]], pf[ids[[k + 1]]] - pf[ids[[k]]]]],
    "A", Module[{ab = Map[sIdx, key[[2]]], m, n}, n = Round[((enc["bounds"][key[[2, 1]]]["phaseOverPi"] - enc["bounds"][key[[2, 2]]]["phaseOverPi"]) +
          (If[(enc["bounds"][key[[2, 1]]]["lamstar"] /. Global`r -> 0) < 0, 1, 0] - If[(enc["bounds"][key[[2, 2]]]["lamstar"] /. Global`r -> 0) < 0, 1, 0]) + 2 (NhyP[[ab[[1]]]] - NhyP[[ab[[2]]]]))/2];
      m = Im[ells[[ab[[1]]]] - ells[[ab[[2]]]]] - N[2 Pi n, prec];
      If[key[[3]] === "m", m, 2 Pi - mSign2[key[[2]]] m]],
    "B0", Module[{ab = Map[sIdx, key[[2]]]}, Re[ells[[ab[[1]]]] - ells[[ab[[2]]]]]],
    "DIR", i = sIdx[key[[2]]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0];
     Module[{ids = vidsT[i], e = key[[3]]}, Re[pf[ids[[e + 1]]] - pf[ids[[e]]]]],
    "S4", i = sIdx[key[[2]]]; k0 = strs[[i, "k0"]]; pf = posOf[ells, k0];
     Module[{ids = vidsT[i]}, A = pf[ids[[1]]]; B = pf[ids[[2]]];
      Switch[rel, "Re", Re[B - A], "Im", Im[B - A], "V", s4Sign2[{key[[2]], "dir"}] Re[B - A] - s4Sign2[{key[[2]], "rot"}] Im[B - A],
       "RePA", Re[pf[idT[key[[4]]]] - A], "ImPA", Im[pf[idT[key[[4]]]] - A], "c", imC[pf[idT[key[[4]]]] - A, B - A]]]]];
viol2[Nv_, noPsi_, flip_] := Module[{bad = {}, nCmp = 0, minRel = <||>},
   Do[Module[{ells = modelEll[t, Nv, noPsi], sv = N[Exp[-t/2], prec]},
      Do[Module[{c = twoC[[i]], w = twoC[[i, "weightOfRecord"]], F},
         F = (If[flip, -1, 1] c["signOfRecord"]) twoM[c, ells]/(t^w[[1]] sv^w[[2]]); nCmp++;
         minRel[i] = Min[Lookup[minRel, i, Infinity], F - c["certifiedMinMargin"]];
         If[! (F >= c["certifiedMinMargin"] - 10^-40), AppendTo[bad, {i, t, N[F, 8], N[c["certifiedMinMargin"], 8]}]]], {i, Length[twoC]}]], {t, tGrid}];
   <|"bad" -> bad, "n" -> nCmp, "minRel" -> minRel|>];
tb = AbsoluteTime[];
r2 = viol2[NhyP, False, False];
Print["  c3-two: ", r2["n"], " comparisons in ", Round[AbsoluteTime[] - tb], " s; violations ", Length[r2["bad"]], If[r2["bad"] =!= {}, " e.g. " <> ToString[Take[r2["bad"], UpTo[5]]], ""]];
chk["c3-two: at every grid time the model's normalised margin (relation of record) is >= its certifiedMinMargin (valid for all t >= 5) (" <> ToString[r2["n"]] <> " comparisons)", r2["bad"] === {}];
gapCls2 = GroupBy[Map[{{twoC[[#, "kind"]], twoC[[#, "class"]]}, r2["minRel"][#]} &, Keys[r2["minRel"]]], First -> Last, Min];
Print["  c3-two: smallest (model F - certifiedMinMargin) over the grid, by class: ", Map[{#, N[gapCls2[#], 4]} &, Keys[gapCls2]]];
(* the tightest model values at t = 5 *)
Module[{ells = modelEll[5, NhyP, False], sv = N[Exp[-5/2], prec], vals},
  vals = Table[{N[(twoC[[i, "signOfRecord"]]) twoM[twoC[[i]], ells]/(5^twoC[[i, "weightOfRecord", 1]] sv^twoC[[i, "weightOfRecord", 2]]), 6], twoC[[i, "key"]], N[twoC[[i, "certifiedMinMargin"]], 6]}, {i, Length[twoC]}];
  Print["  the 10 smallest model normalised margins at t = 5 (c3-two relation of record; {model, key, certified}): ", Take[SortBy[vals, First], 10]]];

(* ---------------- controls ---------------- *)
Print["=== controls ==="];
Module[{sub1 = Select[Range[Length[oneC]], oneW[[#, 2]] >= 1 &], ells = modelEll[5, NhyP, True], sv = N[Exp[-5/2], prec], nb},
  nb = Count[sub1, _?(Function[i, Module[{F = oneC[[i, "sgn"]] oneM[oneC[[i]], ells]/(5^oneW[[i, 1]] sv^oneW[[i, 2]]), pc = First[pieceTab[{"A", i}]]}, ! (F >= pc[[4]] - 10^-10 Abs[pc[[4]]])]])];
  ctl["c3-one: the model with psi omitted (not admissible) violates the [5, 6] bounds of all " <> ToString[Length[sub1]] <> " conditions of weight s at t = 5", nb == Length[sub1] && Length[sub1] == 231, nb]];
Module[{sub2 = Select[Range[Length[twoC]], twoC[[#, "weightOfRecord", 2]] >= 1 &], ells = modelEll[5, NhyP, True], sv = N[Exp[-5/2], prec], nb},
  nb = Count[sub2, _?(Function[i, ! (twoC[[i, "signOfRecord"]] twoM[twoC[[i]], ells]/(5^twoC[[i, "weightOfRecord", 1]] sv^twoC[[i, "weightOfRecord", 2]]) >= twoC[[i, "certifiedMinMargin"]])])];
  ctl["c3-two: the model with psi omitted violates the bounds of all " <> ToString[Length[sub2]] <> " conditions of weight s at t = 5", nb == Length[sub2] && Length[sub2] == 120, nb]];
Module[{Nb = NhyP, ells, sv = N[Exp[-10/2], prec], n1, n2},
  Nb[[9]] += 1; ells = modelEll[10, Nb, False];
  n1 = Count[Range[Length[oneC]], _?(Function[i, Module[{F = oneC[[i, "sgn"]] oneM[oneC[[i]], ells]/(10^oneW[[i, 1]] sv^oneW[[i, 2]]), pcs = Select[pieceTab[{"A", i}], #[[1]] <= 10 <= #[[2]] &]},
        ! AllTrue[pcs, F >= #[[4]] - 10^-10 Abs[#[[4]]] &]]])];
  n2 = Count[Range[Length[twoC]], _?(Function[i, ! (twoC[[i, "signOfRecord"]] twoM[twoC[[i]], ells]/(10^twoC[[i, "weightOfRecord", 1]] sv^twoC[[i, "weightOfRecord", 2]]) >= twoC[[i, "certifiedMinMargin"]])])];
  ctl["the model with N_6 + 1 (C-) at t = 10 violates bounds of both implementations", n1 > 0 && n2 > 0, {n1, n2}]];
Module[{ells = modelEll[11/2, NhyP, False], sv = N[Exp[-11/4], prec], n1, n2},
  n1 = Count[Range[Length[oneC]], _?(Function[i, Module[{F = -oneC[[i, "sgn"]] oneM[oneC[[i]], ells]/((11/2)^oneW[[i, 1]] sv^oneW[[i, 2]]), pcs = Select[pieceTab[{"A", i}], #[[1]] <= 11/2 <= #[[2]] &]},
        AllTrue[pcs, F >= #[[4]] - 10^-10 Abs[#[[4]]] &]]])];
  n2 = Count[Range[Length[twoC]], _?(Function[i, -twoC[[i, "signOfRecord"]] twoM[twoC[[i]], ells]/((11/2)^twoC[[i, "weightOfRecord", 1]] sv^twoC[[i, "weightOfRecord", 2]]) >= twoC[[i, "certifiedMinMargin"]]])];
  ctl["every expected sign flipped: no condition of either implementation passes its bound at t = 11/2", n1 == 0 && n2 == 0, {n1, n2}]];
Module[{ells = modelEll[8, NhyP, False], sv = N[Exp[-4], prec], n1, n2, lastE1, lastE2},
  farLog = -Log[50];
  lastE1 = Select[Range[Length[oneC]], oneC[[#, "kind"]] === "B1" && oneC[[#, "B"]] === "far" &];
  lastE2 = Select[Range[Length[twoC]], twoC[[#, "kind"]] === "B1" && MatchQ[twoC[[#, "key"]][[5]], {"far", _}] &];
  n1 = Count[lastE1, _?(Function[i, Module[{F = oneC[[i, "sgn"]] oneM[oneC[[i]], ells]/(8^oneW[[i, 1]] sv^oneW[[i, 2]]), pcs = Select[pieceTab[{"A", i}], #[[1]] <= 8 <= #[[2]] &]},
        ! AllTrue[pcs, F >= #[[4]] - 10^-10 Abs[#[[4]]] &]]])];
  n2 = Count[lastE2, _?(Function[i, ! (twoC[[i, "signOfRecord"]] twoM[twoC[[i]], ells]/(8^twoC[[i, "weightOfRecord", 1]] sv^twoC[[i, "weightOfRecord", 2]]) >= twoC[[i, "certifiedMinMargin"]])])];
  farLog = Log[50];
  ctl["the far end at log(1/50) (t = 8): bounds of last-edge pairs of both implementations are violated", n1 > 0 && n2 > 0, {n1, n2}]];

Global`pkgPut[<|"note" -> "agent v-ver vv-n.wls (numerical, not proof): model theta = 0 against the certified lower bounds", "gapClassesOne" -> Map[{#, N[gapCls[#], 8]} &, Keys[gapCls]],
   "gapClassesTwo" -> Map[{#, N[gapCls2[#], 8]} &, Keys[gapCls2]], "nComparisons" -> {r1["n"], r2["n"]}, "violations" -> {r1["bad"], r2["bad"]}|>, myDir <> "data/vv-n.m"];
Print["\nSUMMARY (NUMERICAL, not proof)  checks passed ", npass, ", failed ", nfail, ";  controls detected ", nctlOK, " of ", nctl, ";  ", Round[AbsoluteTime[] - t00], " s;  max memory ", Round[MaxMemoryUsed[]/10.^6], " MB"];
If[nfail == 0 && nctlOK == nctl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
