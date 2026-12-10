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
(* d12-a.wls -- E8 large radius (stage 3), stage D part 1 (workflow 4 = lr8d4, agent d12), 16 Oct 2026.
   EXACT CHECKS of the E8-specific identities that enter D1 (the E8 analogue of lem:E6Iqde: the quantum differential equation for
   Lambda-plane integrals) and D2 (the E8 analogue of prop:E6Iexact: the exact relation).  Port of P/work/route2e7/lr7d4/d12/d12-a.wls.
   S0  inputs bound by sha256 BEFORE they are read (pinned values; a mismatch is a FAIL and stops the run).
   S1  the QDE of the resolution (eq:QDEtau for 2I): Cartan data, the 120 positive roots, ages, the pairing, M^T eta M = -C over Q(zeta_120),
       so that C^0 = 120 eta in the tau-coordinates is c0 = -120 C in the x-coordinates.
   S2  flatness on the tube: potentiality and commutativity identically (symbolic in the 120 values Theta(Q^g) and their derivatives); the
       blocks of [Cal_a, Cal_b] with an index 0 vanish identically; THE ASSOCIATIVITY (WDVV) BLOCK, cited (Bryan-Gholampour's product is a
       quantum product), is here PROVED as an identity of functions off the walls by the exact reduction to the 1120 A2 planes of E8 (the
       addition formula of Theta), with controls.
   S3  the tube W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/120 for all beta in R+}: 2 <= m_beta <= 119, <beta, d> >= 1, wall-freeness.
   S4  the nine columns: levels, phases, x_3 on the path; the leading terms solve the Q = 0 system (eikonal and Jordan identities); det W0.
   S5  the resonance set P_J = (Z/3 u Z/4) \ {0} from the fixed-point weights (the 56 ordered pairs).
   S6  R(q) (O2's e8-s215.m under its read rule): det R = -4 q^210, R^{-1} has Laurent-polynomial entries (entire in h); R(q) M(h) = A^{-1}_pred(h)
       in all 81 entries (Laurent identities and closed meromorphic forms), M from lr8/b2 AND lr8/b1 (equal), with controls.
   S7  the poles of M(h) and A^{-1}_pred(h) in Re h < 0 lie in P_J (structure of the Gamma and harmonic-number factors).
   S8  the 240 roots span the weight lattice (= the root lattice, det C = 1); the tail coefficients A_0(b) = dim(b)/30 > 0 (final roots of lr8/b1, b2).
   S9  the integration by parts of D1 with the E8 normalisation, symbolically for a generic f(ell, tau_1..tau_8); the Lambda-form of the sheet
       operator (LR8/p1 Step 1) equals its ell-form.
   S10 the discriminant D(Lambda; X): deg <= 9 with constant leading coefficient (the dominance bound of lr8c1/c1-pre section 3, re-checked
       exactly), a_9 = -337500 = -1/prod lambda*_p, sum of the nine corner vectors = 2 rho; the certified value of a_9 read from crt.log.
   Writes data/d12-a.m (the exact data of S4-S8 for data/d12.m).
   PASS/FAIL per check; every control must be detected; exit 1 on any failure.  ASCII only.  One kernel, run through work/e6i/run-wl-par.sh. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allZero[lst_] := AllTrue[Flatten[{lst}], # === 0 &];
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
PJ = Global`pkgVProj;
Print["d12-a.wls   ", DateString[], "   folder ", myDir];

(* ================================================================ S0 ================================================================ *)
section["S0  inputs (read only) bound by sha256 before reading"];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
(* run 3 (17 Oct 2026, the run of record): the script's own sha256 is printed, so that the log binds the frozen script (d12-c checks it) *)
Print["  script sha256 ", sha[First[$ScriptCommandLine]], "  (", First[$ScriptCommandLine], ")"];
pins = {
   {"GD", PJ <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"OR", PJ <> "/scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   {"FX", PJ <> "/work/eki/data/e8lg-fix.m", "e7a607f613e6d80d3f9bde170ac273e8daec4d2b699a2e4eb4629f6826bd6306"},
   {"K2", PJ <> "/work/eki/data/e8lg-k2.m", "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f"},
   {"RR", PJ <> "/work/route2e8/o2/s215/data/e8-s215.m", "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"},
   {"MB2", PJ <> "/work/route2e8/lr8/b2/e8-M.m", "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d"},
   {"MB1", PJ <> "/work/route2e8/lr8/b1/e8-M.m", "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d"},
   {"JZ", PJ <> "/work/route2e8/lr8/p3/e8-JZ-leading.m", "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"},
   {"CRT", PJ <> "/cluster/e8-run1/e8-coef/logs/crt.log", "f4720a28268058384973e913015bc639677e55885ecdb47a13ac0ddd5d18a5e0"}};
inHashes = Table[p[[1]] -> {p[[2]], sha[p[[2]]]}, {p, pins}];
Do[Print["  input ", p[[2]], "  sha256 ", sha[p[[2]]]], {p, pins}];
pinOK = AllTrue[pins, sha[#[[2]]] === #[[3]] &];
chk["the nine inputs have the pinned sha256 (crt.log f4720a28, group data 4a106673, orbits f4eb6bb4, fix e7a607f6, k2 75efd75d, s215 83a5311a, b2/e8-M 6282605e, b1/e8-M 92263c06, JZ 3f1f791a)", pinOK];
If[! pinOK, Print["SOME CHECKS FAILED (input hashes)"]; Exit[1]];
gd = Global`pkgGet[pins[[1, 2]]]; orf = Global`pkgGet[pins[[2, 2]]]; fx = Global`pkgGet[pins[[3, 2]]]; k2 = Global`pkgGet[pins[[4, 2]]]; rrD = Global`pkgGet[pins[[5, 2]]];
mb2 = Global`pkgGet[pins[[6, 2]]]; mb1 = Global`pkgGet[pins[[7, 2]]]; jz = Global`pkgGet[pins[[8, 2]]];

(* ================================================================ S1 ================================================================ *)
section["S1  the quantum differential equation of the resolution (eq:QDEtau for 2I)"];
{Cart, marks, posRoots, mBeta, Mmat, etaJK, cyc, nG, ages, centOrd, clSize, dims, irrNames, classNames} =
  {"Cart", "marks", "posRoots", "mBeta", "Mmat", "etaJK", "cyclotomic", "nG", "ages", "centOrd", "clSize", "dims", "irrNames", "classNames"} /. gd;
dd = {2, 1, 1, 2, 1, 1, 1, 3};
red[p_] := PolynomialRemainder[Expand[p], cyc, w];
chk["Cart is symmetric, positive definite, det 1 (E8; chain 1-2-3-4-5-6-7 with 8 on the trivalent node 3)",
  SymmetricMatrixQ[Cart] && PositiveDefiniteMatrixQ[Cart] && Det[Cart] == 1 && Cart[[3, 8]] == -1 && Count[Cart[[3]], -1] == 3 &&
   Count[Flatten[Cart], -1] == 14];
chk["120 distinct positive roots: non-negative integer coordinates and <beta, beta> = 2 (hence all positive roots of E8)",
  Length[posRoots] == 120 && DuplicateFreeQ[posRoots] && AllTrue[Flatten[posRoots], IntegerQ[#] && # >= 0 &] && AllTrue[posRoots, # . Cart . # == 2 &]];
chk["the highest root is marks = (2,4,6,5,4,3,2,3) and dominates every positive root", marks == {2, 4, 6, 5, 4, 3, 2, 3} && MemberQ[posRoots, marks] &&
   AllTrue[posRoots, AllTrue[marks - #, NonNegative] &]];
chk["mBeta = posRoots . marks", mBeta == posRoots . marks];
chk["cyclotomic = Phi_120(w) (Q(zeta_120), w = e^{2 pi i/120}: i = w^30)", Expand[cyc - Cyclotomic[120, w]] === 0 && red[w^60] === -1 && red[w^30 w^30] === -1];
chk["|G| = 120 = 1 + sum marks^2 = sum of the class sizes; centraliser orders 120/clSize; every class self-inverse",
  nG == 120 && 1 + Total[marks^2] == 120 && Total[clSize] == 120 && centOrd == 120/clSize && ("invClass" /. gd) == Range[9]];
chk["all eight twisted sectors have age 1 (f1 + f2 = 1): the QDE at lambda = nu is the QDE at lambda = 1 with z -> z/nu (rmk:E6Ihomog)",
  AllTrue[Rest[ages], Total[#] == 1 &] && First[ages] == {0, 0} && Length[ages] == 9];
etaT = etaJK[[2 ;; 9, 2 ;; 9]];
chk["the pairing on the twisted sectors is diag(1/|C(g)|) = diag(1/120, 1/4, 1/6, 1/6, 1/10, 1/10, 1/10, 1/10)",
  etaT == DiagonalMatrix[1/centOrd[[2 ;; 9]]] && centOrd[[2 ;; 9]] == {120, 4, 6, 6, 10, 10, 10, 10}];
MtEM = Map[red, Transpose[Mmat] . etaT . Mmat, {2}];
chk["M^T eta M = -C exactly in Q(zeta_120) (lem:E6dict(ii) for 2I); hence C^0_gk = 120 eta_gk is c0_ij = (M^T C^0 M)_ij = -120 C_ij in x-coordinates",
  MtEM === -Cart && Map[red, Transpose[Mmat] . (120 etaT) . Mmat, {2}] === -120 Cart];
Module[{etaBad = etaT},
  etaBad[[2, 2]] = etaT[[3, 3]]; etaBad[[3, 3]] = etaT[[2, 2]];
  ctrl["the pairing with the [4] and [3] entries exchanged: M^T eta M != -C", Map[red, Transpose[Mmat] . etaBad . Mmat, {2}] =!= -Cart]];
ctrl["the identity matrix in place of eta: M^T M != -C", Map[red, Transpose[Mmat] . Mmat, {2}] =!= -Cart];
Print["  the QDE in x-coordinates (X = xi + sum_a y_a alpha_a, d_a = d/dy_a): z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab(Q) d_c Phi, c0 = -120 C,"];
Print["  c^c_ab = sum_{g in R+} <alpha_a,g><alpha_b,g> g_c Theta(Q^g), Theta(Q) = (1+Q)/(1-Q), Q^g = e^{-<g,X>}"];

(* ================================================================ S2 ================================================================ *)
section["S2  flatness on the tube: potentiality and commutativity identically; associativity (cited) PROVED by reduction to the 1120 A2 planes"];
nR = 120;
Gm = Table[(Cart . posRoots[[r0]])[[a0]], {a0, 8}, {r0, nR}];   (* Gm[[a, r]] = <alpha_a, g_r> *)
c0x = -120 Cart;
cS[a_, b_, c_] := cS[a, b, c] = Sum[Gm[[a, r0]] Gm[[b, r0]] posRoots[[r0, c]] TT[r0], {r0, nR}];
derivLin[ex_, d_] := Sum[Coefficient[ex, TT[r0]] (-Gm[[d, r0]]) DT[r0], {r0, nR}];   (* d/dy_d of a linear form in the TT: d_d Q^g = -<alpha_d, g> Q^g *)
potOK = AllTrue[Flatten[Table[Expand[derivLin[cS[a, b, c], d] - derivLin[cS[d, b, c], a]], {a, 8}, {d, a + 1, 8}, {b, 8}, {c, 8}]], # === 0 &];
chk["potentiality: d_d c^c_ab = d_a c^c_db identically (all a, d, b, c), i.e. d_d Cal_a = d_a Cal_d", potOK];
Module[{cBad, bad},
  cBad[a_, b_, c_] := Sum[posRoots[[r0, a]] Gm[[b, r0]] posRoots[[r0, c]] TT[r0], {r0, nR}];
  bad = Table[Expand[derivLin[cBad[a, b, c], d] - derivLin[cBad[d, b, c], a]], {a, 1, 2}, {d, a + 1, 8}, {b, 8}, {c, 8}];
  ctrl["the coefficient g_a (root coordinate) in place of <alpha_a, g>: potentiality fails", ! allZero[bad]]];
chk["commutativity: c^c_ab = c^c_ba identically", allZero[Table[Expand[cS[a, b, c] - cS[b, a, c]], {a, 8}, {b, a + 1, 8}, {c, 8}]]];
CalS[a_, c0m_] := Table[Which[i0 == 1 && j0 == 1, 0, i0 == 1, If[j0 - 1 == a, 1, 0], j0 == 1, c0m[[a, i0 - 1]], True, cS[a, i0 - 1, j0 - 1]], {i0, 9}, {j0, 9}];
unitBlocks[c0m_] := Flatten[Table[Module[{A = CalS[a, c0m], B = CalS[b, c0m]},
     {Expand[A[[1]] . B - B[[1]] . A], Expand[A . B[[All, 1]] - B . A[[All, 1]]]}], {a, 8}, {b, a + 1, 8}]];
chk["the row and the column of index 0 of [Cal_a, Cal_b] vanish identically (unit axiom, and sum_e c^e_ad c0_eb totally symmetric)", allZero[unitBlocks[c0x]]];
ctrl["c0 = -120 Id in place of -120 C: the column of index 0 of some [Cal_a, Cal_b] is nonzero", ! allZero[unitBlocks[-120 IdentityMatrix[8]]]];
Print["  potentiality, commutativity, unit blocks done", tm[]];
(* THE ASSOCIATIVITY BLOCK, as an identity of functions on the complement of the walls (an exact proof by reduction to A2 planes).
   The (d,c) entry of [Cal_a, Cal_b] is c0_ad delta_bc - c0_bd delta_ac + sum_e (c^e_ad c^c_be - c^e_bd c^c_ae), and
   sum_e c^e_ad c^c_be = sum_{r,s} <a_a,g_r><a_d,g_r><a_b,g_s> (g_s)_c <g_r,g_s> Th_r Th_s  (as sum_e (g_r)_e <alpha_e, g_s> = <g_r, g_s>).
   So the coefficient of the monomial Th_r Th_s (r != s) is K_rs(a,b,d,c) = <g_r,g_s> (G_ar G_bs - G_br G_as)((g_s)_c G_dr - (g_r)_c G_ds), and
   r = s contributes nothing.  Two distinct positive roots with <g_r,g_s> != 0 span an A2 plane with positive roots al, be, ga = al + be;
   Th_g = Theta(Q^g) = coth(<g,X>/2) and Theta(xy)(Theta(x) + Theta(y)) = Theta(x) Theta(y) + 1 give Th_al Th_be - Th_al Th_ga - Th_be Th_ga = -1.
   If K_alga = K_bega = -K_albe on every plane, the quadratic part is the constant -sum_planes K_albe, and associativity is the vanishing of
   c0_ad delta_bc - c0_bd delta_ac - sum_planes K_albe(a,b,d,c) for all a, b, d, c. *)
chk["Theta(xy)(Theta(x) + Theta(y)) = Theta(x) Theta(y) + 1 identically (Theta(x) = (1+x)/(1-x)); with Q^{al+be} = Q^al Q^be this is Th_al Th_be - Th_al Th_ga - Th_be Th_ga = -1",
  Together[((1 + xs ys)/(1 - xs ys)) ((1 + xs)/(1 - xs) + (1 + ys)/(1 - ys)) - ((1 + xs)/(1 - xs)) ((1 + ys)/(1 - ys)) - 1] === 0];
ctrl["the same identity with Theta(x) = (1+x)/(1-x)^2 fails", Together[((1 + xs ys)/(1 - xs ys)^2) ((1 + xs)/(1 - xs)^2 + (1 + ys)/(1 - ys)^2) -
     ((1 + xs)/(1 - xs)^2) ((1 + ys)/(1 - ys)^2) - 1] =!= 0];
ipM = Table[posRoots[[r0]] . Cart . posRoots[[s0]], {r0, nR}, {s0, nR}];
Kpair[r_, s_, ipf_] := ipf[ipM[[r, s]]] Outer[Times, Table[Gm[[a, r]] Gm[[b, s]] - Gm[[b, r]] Gm[[a, s]], {a, 8}, {b, 8}],
    Table[posRoots[[s, c]] Gm[[d, r]] - posRoots[[r, c]] Gm[[d, s]], {d, 8}, {c, 8}]];
(* the pair-coefficient formula against the direct matrix commutator at random independent rational values of the 120 Th (no relations imposed) *)
Module[{thR, calR, direct, viaK, sr},
  sr = SeedRandom[20261016];
  thR = Table[RandomInteger[{-40, 40}]/RandomInteger[{1, 9}], {nR}];
  calR = Table[CalS[a, c0x] /. TT[r0_] :> thR[[r0]], {a, 8}];
  direct = Table[(calR[[a]] . calR[[b]] - calR[[b]] . calR[[a]])[[2 ;; 9, 2 ;; 9]], {a, 8}, {b, 8}];
  viaK = Table[c0x[[a, d]] KroneckerDelta[b, c] - c0x[[b, d]] KroneckerDelta[a, c], {a, 8}, {b, 8}, {d, 8}, {c, 8}] +
    Sum[If[ipM[[r0, s0]] != 0, Kpair[r0, s0, Identity] thR[[r0]] thR[[s0]], 0], {r0, nR}, {s0, r0 + 1, nR}];
  chk["the pair-coefficient formula K_rs reproduces the direct commutator [Cal_a, Cal_b] (d,c)-blocks at random independent values of the 120 Theta's",
    viaK === direct];
  chk["  (non-vacuity) at such values the commutator is NOT zero: the identities between the Theta's are needed", ! allZero[direct]]];
Print["  random-value comparison done", tm[]];
(* the same comparison EXACTLY, coefficient by coefficient, as a polynomial identity in the 120 independent symbols Th_r: for fixed (a, b, d, c) the
   ordered-pair coefficients of sum_e (c^e_ad c^c_be - c^e_bd c^c_ae) form the 120 x 120 integer matrix Qm = P(a,d,b,c) - P(b,d,a,c),
   P(a,d,b,c)[r,s] = sum_e vv[a,d,e,r] vv[b,e,c,s], vv[a,d,e,r] = G_ar G_dr (g_r)_e (the coefficient of Th_r in c^e_ad); the monomial Th_r Th_s has
   coefficient (Qm + Qm^T)[r,s] for r < s and Qm[r,r] for r = s; the formula's is K_rs for r < s and 0 for r = s.  Both are captured by
   Qm + Qm^T = Kmat (Kmat symmetric with zero diagonal). *)
Module[{vv, gcol, okAll = True, nCmp = 0, nBad = 0, Kmat, Kbad, Qm, Pm},
  vv = Table[Gm[[a, r0]] Gm[[d, r0]] posRoots[[r0, e]], {a, 8}, {d, 8}, {e, 8}, {r0, nR}];
  gcol = Table[posRoots[[r0, c]], {c, 8}, {r0, nR}];
  Pm[a_, d_, b_, c_] := Transpose[vv[[a, d]]] . vv[[b, All, c]];
  Do[Qm = Pm[a, d, b, c] - Pm[b, d, a, c];
   Kmat = ipM (Outer[Times, Gm[[a]], Gm[[b]]] - Outer[Times, Gm[[b]], Gm[[a]]]) (Outer[Times, Gm[[d]], gcol[[c]]] - Outer[Times, gcol[[c]], Gm[[d]]]);
   Kbad = ipM (Outer[Times, Gm[[a]], Gm[[b]]] - Outer[Times, Gm[[b]], Gm[[a]]]) (Outer[Times, Gm[[d]], gcol[[c]]] + Outer[Times, gcol[[c]], Gm[[d]]]);
   nCmp++; If[Qm + Transpose[Qm] =!= Kmat, okAll = False]; If[Qm + Transpose[Qm] =!= Kbad, nBad++], {a, 8}, {b, a + 1, 8}, {d, 8}, {c, 8}];
  chk["EXACT: for all 1792 index tuples (a < b, d, c) the quadratic part of [Cal_a, Cal_b]_(d,c) equals sum_{r<s} K_rs Th_r Th_s coefficient by coefficient " <>
     "(120 x 120 integer matrices; the Th_r^2 coefficients vanish)", okAll && nCmp == 1792];
  Print["  control: tuples on which the wrong-sign formula differs from the commutator: ", nBad, " of ", nCmp];
  ctrl["the formula with (g_s)_c G_dr + (g_r)_c G_ds (wrong sign) differs from the commutator's coefficients", nBad > 0]];
Print["  coefficient-by-coefficient comparison done", tm[]];
planes = Select[Flatten[Table[{r0, s0, FirstPosition[posRoots, posRoots[[r0]] + posRoots[[s0]], {0}][[1]]}, {r0, nR}, {s0, r0 + 1, nR}], 1], #[[3]] > 0 &];
pairsNZ = Select[Flatten[Table[{r0, s0}, {r0, nR}, {s0, r0 + 1, nR}], 1], ipM[[#[[1]], #[[2]]]] != 0 &];
Print["  A2 planes (positive triples al, be, al+be): ", Length[planes], ";  unordered pairs of positive roots with <g_r, g_s> != 0: ", Length[pairsNZ]];
chk["every non-orthogonal pair of distinct positive roots lies in exactly one A2 triple (1120 planes, 3360 pairs)",
  Length[planes] == 1120 && Length[pairsNZ] == 3360 && Sort[Flatten[Table[Sort /@ {{p[[1]], p[[2]]}, {p[[1]], p[[3]]}, {p[[2]], p[[3]]}}, {p, planes}], 1]] == Sort[pairsNZ]];
wdvv[c0m_, ipf_] := Module[{patOK = True, const},
   const = Table[c0m[[a, d]] KroneckerDelta[b, c] - c0m[[b, d]] KroneckerDelta[a, c], {a, 8}, {b, 8}, {d, 8}, {c, 8}];
   Do[Module[{kab = Kpair[p[[1]], p[[2]], ipf], kag = Kpair[p[[1]], p[[3]], ipf], kbg = Kpair[p[[2]], p[[3]], ipf]},
      If[! (kag === -kab && kbg === -kab), patOK = False];
      const = const - kab], {p, planes}];
   <|"pattern" -> patOK, "constZero" -> allZero[const], "nonzeroConst" -> Count[Flatten[const], x_ /; x =!= 0]|>];
wd = wdvv[c0x, Identity];
Print["  plane pattern K_alga = K_bega = -K_albe on all planes: ", wd["pattern"], ";  nonzero entries of the constant: ", wd["nonzeroConst"], tm[]];
chk["ASSOCIATIVITY (WDVV) PROVED as an identity of functions off the walls: on all 1120 A2 planes K_alga = K_bega = -K_albe, and the remaining constant " <>
   "c0_ad delta_bc - c0_bd delta_ac - sum_planes K_albe vanishes for all a, b, d, c (c0 = -120 C)", wd["pattern"] && wd["constZero"]];
Module[{w1 = wdvv[-60 Cart, Identity], w2 = wdvv[120 Cart, Identity], w3 = wdvv[c0x, Abs], w4 = wdvv[-48 Cart, Identity]},
  ctrl["|G| = 60 (c0 = -60 C): the constant does not vanish", w1["pattern"] && ! w1["constZero"]];
  ctrl["c0 = +120 C: the constant does not vanish", w2["pattern"] && ! w2["constZero"]];
  ctrl["|<g_r, g_s>| in place of <g_r, g_s>: the plane pattern fails", ! w3["pattern"]];
  ctrl["|G| = 48 (the E7 value, c0 = -48 C): the constant does not vanish", w4["pattern"] && ! w4["constZero"]]];
Print["  WDVV done", tm[]];

(* ================================================================ S3 ================================================================ *)
section["S3  the tube W around the path X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/120, <alpha_j, d> = (2,1,1,2,1,1,1,3))"];
chk["2 <= m_beta <= 119 for all 120 positive roots (Im <beta, X(t)> = -2 pi m_beta/120 is constant along the path); min 2 at alpha_1, alpha_7",
  AllTrue[mBeta, 2 <= # <= 119 &] && Sort[Select[posRoots, # . marks == 2 &]] == Sort[IdentityMatrix[8][[{1, 7}]]]];
chk["<beta, d> = beta . (2,1,1,2,1,1,1,3) >= 1 for all 120 positive roots, with equality exactly for alpha_2, alpha_3, alpha_5, alpha_6, alpha_7 (so |Q_beta(X(t))| <= e^{-t})",
  AllTrue[posRoots . dd, # >= 1 &] && Sort[Select[posRoots, # . dd == 1 &]] == Sort[IdentityMatrix[8][[{2, 3, 5, 6, 7}]]]];
wallFree[mlist_] := AllTrue[mlist, Function[m0, Select[Range[-400, 400], -(m0 + 1) < 120 # < -(m0 - 1) &] === {}]];
chk["wall-freeness of W: for |<beta, Y>| < 2 pi/120 the number Im <beta, X(t) + Y>/(2 pi/120) lies in (-(m_beta+1), -(m_beta-1)), which contains no multiple of 120",
  wallFree[mBeta]];
ctrl["marks raised so that the highest root has m = 120: its interval contains -120 (a wall)", ! wallFree[ReplacePart[mBeta, Position[posRoots, marks][[1, 1]] -> 120]]];
ctrl["the direction d' = (2,1,1,2,1,1,1,-3): some positive root has <beta, d'> <= 0 (no large-radius limit)", ! AllTrue[posRoots . {2, 1, 1, 2, 1, 1, 1, -3}, # >= 1 &]];
Print["  hence W is convex (Minkowski sum of a half-line and a convex symmetric open set), open, wall-free, contains a neighbourhood of xi,"];
Print["  and |Q_k| <= e^{-t + 2 pi/120} on its slice through X(t)."];

(* ================================================================ S4 ================================================================ *)
section["S4  the nine columns (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C): levels, phases, leading terms"];
{lamP, lamC} = {"lamP", "lamC"} /. fx;
colNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8", "1_C", "omega_C"};
chk["column order of e8lg-fix.m (pts), e8lg-k2.m (ptNames), e8-JZ-leading.m and lr8/b1, b2 e8-M.m agree with (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C)",
  (("pts" /. fx)[[All, 1]]) == colNames[[1 ;; 7]] && jz["columnOrder"] == colNames && ("ptNames" /. k2) == colNames[[1 ;; 7]] &&
   mb1["columns"] == colNames && mb2["columns"] == colNames];
vpw = Join[lamP, {lamC, lamC}]/2;
levels = vpw . dd; phasesOverPi = -(vpw . marks)/60;
Print["  levels ", levels, ";  phases/pi ", phasesOverPi];
chk["levels <varpi_c, d> = (200, 204, 201, 203, 206, 210, 202; 199, 199)", levels == {200, 204, 201, 203, 206, 210, 202, 199, 199}];
chk["phases Im<varpi_c, xi>/pi = (-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15; -113/12, -113/12)",
  phasesOverPi == {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15, -113/12, -113/12}];
chk["levels and phases equal those of e8-JZ-leading.m (per column and the summary keys)", levels == (#["level"] & /@ jz["columns"]) &&
   phasesOverPi == (#["phaseOverPi"] & /@ jz["columns"]) && levels == jz["levels"] && phasesOverPi == jz["phasesOverPi"]];
chk["x_3 = <alpha_3, X(t)> = t - i pi/10 (marks_3 = 6, dd_3 = 1)", Simplify[-2 Pi I marks[[3]]/120 + dd[[3]] tvar - (tvar - I Pi/10)] === 0];
chk["the seven point levels are pairwise distinct integers > 199; differences to 199: (1, 5, 2, 4, 7, 11, 3); largest gap 11 (p7)",
  DuplicateFreeQ[levels[[1 ;; 7]]] && AllTrue[levels, IntegerQ] && AllTrue[levels[[1 ;; 7]], # > 199 &] && levels[[1 ;; 7]] - 199 == {1, 5, 2, 4, 7, 11, 3}];
(* the Q = 0 system: Dynkin labels D_F = C lambda_F solve the eikonal system D_a D_b = c0_ab + sum_c c^c_ab(0) D_c; Jordan identity at C *)
c0S = Table[Sum[Gm[[a, r0]] Gm[[b, r0]] posRoots[[r0, c]], {r0, nR}], {a, 8}, {b, 8}, {c, 8}];   (* c^c_ab(0): Theta(0) = 1 *)
eik[Dv_] := Flatten[Table[Dv[[a]] Dv[[b]] - c0x[[a, b]] - Sum[c0S[[a, b, c]] Dv[[c]], {c, 8}], {a, 8}, {b, 8}]];
DF = Table[Cart . lam, {lam, Join[lamP, {lamC}]}];
chk["the eight Dynkin vectors D_F = C lambda_F solve the Q = 0 eikonal system exactly (v(J_F) = kappa_F (1, D_F) solves the Q = 0 QDE)", AllTrue[DF, allZero[eik[#]] &]];
ctrl["lambda_p1 + 2 alpha_1 in place of lambda_p1: the eikonal system fails", ! allZero[eik[Cart . (lamP[[2]] + {2, 0, 0, 0, 0, 0, 0, 0})]]];
jordan[Dv_] := Flatten[Table[Sum[c0S[[a, b, c]] Cart[[3, c]], {c, 8}] - Cart[[3, a]] Dv[[b]] - Cart[[3, b]] Dv[[a]], {a, 8}, {b, 8}]];
chk["Jordan identity sum_c c^c_ab(0) C_3c = C_3a D_C,b + C_3b D_C,a (J_omega = -x_3 kappa_C^h solves the Q = 0 QDE)", allZero[jordan[DF[[8]]]]];
ctrl["the Jordan identity with D_p1 in place of D_C fails", ! allZero[jordan[DF[[2]]]]];
W0 = Transpose[Join[Table[Prepend[DF[[F]], 1], {F, 8}], {Prepend[-Cart[[3]], 0]}]];
detW0 = Det[W0]; Print["  det W0 = ", detW0];
chk["det W0 = +-6144 != 0 (columns (1, D_F) for the 7 points and C, and (0, -C_3.) for omega_C): the nine v(J_e) are independent at every X", Abs[detW0] == 6144];

(* ================================================================ S5 ================================================================ *)
section["S5  the resonance set P_J"];
comps = Join[lamP, {lamC}]; compNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8", "C"};
pjAnalysis[cmp_] := Module[{op = Select[Tuples[Range[8], 2], #[[1]] != #[[2]] &], uu, nn, np, mx},
   uu[pr_] := (cmp[[pr[[1]]]] - cmp[[pr[[2]]]])/2;
   nn = Select[op, AllTrue[uu[#], NonNegative] && ! allZero[uu[#]] &];
   np = Select[op, AllTrue[uu[#], NonPositive] && ! allZero[uu[#]] &];
   mx = Complement[op, nn, np];
   <|"op" -> op, "nonneg" -> nn, "nonpos" -> np, "mixed" -> mx, "integral" -> AllTrue[Flatten[uu /@ op], IntegerQ],
     "gcds" -> (GCD @@ uu[#] & /@ nn), "u" -> (uu /@ nn)|>];
(* P_J by its definition: h != 0 with h (lambda_F - lambda_F')/2 in N^8 \ 0 for some ordered pair; all 56 ordered pairs are tested *)
pjWindow[cmp_] := Module[{cand = Select[Range[-72, 72]/12, # != 0 &], op = Select[Tuples[Range[8], 2], #[[1]] != #[[2]] &]},
   Select[cand, Function[hv, AnyTrue[op, Function[pr, Module[{uv = hv (cmp[[pr[[1]]]] - cmp[[pr[[2]]]])/2},
       AllTrue[uv, IntegerQ[#] && # >= 0 &] && ! allZero[uv]]]]]]];
pja = pjAnalysis[comps];
Print["  ordered pairs (F, F') with u = (lambda_F - lambda_F')/2 in N^8 \\ 0:"];
Do[Print["    ", compNames[[pja["nonneg"][[i0, 1]]]], " over ", compNames[[pja["nonneg"][[i0, 2]]]], ":  u = ", pja["u"][[i0]], "  gcd ", pja["gcds"][[i0]]], {i0, Length[pja["nonneg"]]}];
chk["56 ordered pairs: 14 with u in N^8 \\ 0, their 14 reverses with u in -N^8, 28 with coordinates of both signs; u integral for all 56",
  Length[pja["op"]] == 56 && Length[pja["nonneg"]] == 14 && Length[pja["nonpos"]] == 14 && Length[pja["mixed"]] == 28 &&
   Sort[Reverse /@ pja["nonneg"]] == Sort[pja["nonpos"]] && pja["integral"]];
chk["the 14 u are a2, 2a1+a2, a4, a4+2a5, a4+2a5+3a6, a4+2a5+3a6+4a7, a8 (C to the points), 2a1 (p1/E2&E1), 2a5 (E5&E6/E4&E5), 2a5+3a6 (E6&E7/E4&E5), " <>
   "2a5+3a6+4a7 (p7/E4&E5), 3a6 (E6&E7/E5&E6), 3a6+4a7 (p7/E5&E6), 4a7 (p7/E6&E7); gcds 1 (x10), 2 (x2), 3, 4",
  Sort[pja["u"]] == Sort[{{0, 1, 0, 0, 0, 0, 0, 0}, {2, 1, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0, 0, 0}, {0, 0, 0, 1, 2, 0, 0, 0}, {0, 0, 0, 1, 2, 3, 0, 0},
     {0, 0, 0, 1, 2, 3, 4, 0}, {0, 0, 0, 0, 0, 0, 0, 1}, {2, 0, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 0, 2, 0, 0, 0}, {0, 0, 0, 0, 2, 3, 0, 0},
     {0, 0, 0, 0, 2, 3, 4, 0}, {0, 0, 0, 0, 0, 3, 0, 0}, {0, 0, 0, 0, 0, 3, 4, 0}, {0, 0, 0, 0, 0, 0, 4, 0}}] && Sort[pja["gcds"]] == Sort[Join[ConstantArray[1, 10], {2, 2, 3, 4}]]];
(* h u in N^8 \ 0 with u = g u', u' primitive  <=>  h in (1/g) Z_{>0}; reversed pair: (1/g) Z_{<0}; mixed signs: never.
   So P_J is contained in (1/12) Z, and the window [-6, 6] of (1/12) Z decides it. *)
pjW = pjWindow[comps];
target = Select[Range[-72, 72]/12, # != 0 && (IntegerQ[3 #] || IntegerQ[4 #]) &];
chk["P_J n [-6, 6] = ((Z/3 u Z/4) \\ {0}) n [-6, 6] (and P_J is contained in (1/12) Z by the gcd argument, so P_J = (Z/3 u Z/4) \\ {0})", pjW == target];
chk["P_J n {Re h < 0} n [-1, 0) = {-1, -3/4, -2/3, -1/2, -1/3, -1/4}; min |h| over P_J is 1/4",
  Select[pjW, -1 <= # < 0 &] == {-1, -3/4, -2/3, -1/2, -1/3, -1/4} && Min[Abs[pjW]] == 1/4];
Module[{cBad = comps},
  cBad[[6]] = cBad[[6]] + {0, 0, 0, 0, 0, 0, 2, 0};
  ctrl["lambda_p7 + 2 alpha_7 in place of lambda_p7: the resonance set changes", pjWindow[cBad] =!= target]];

(* ================================================================ S6 ================================================================ *)
section["S6  R(q), det R, and the identity R(q) M(h) = A^{-1}_pred(h)"];
(* O2's read rule (P/work/route2e8/o2/README.txt section 3): verdict ALL CHECKS PASSED, script = the script of record 999da24d, orb's output b76d0fc5 recorded *)
chk["e8-s215.m read rule: verdict ALL CHECKS PASSED (47 checks, 0 failed, 77/77 controls, 0 kernel messages), script sha256 999da24d..., orb's output b76d0fc5 among its inputs",
  rrD["verdict"]["result"] === "ALL CHECKS PASSED" && rrD["verdict"]["checks"] === {47, 0} && rrD["verdict"]["controls"] === {77, 77} &&
   rrD["verdict"]["kernelMessages"] === 0 && rrD["script"]["sha256"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034" &&
   AnyTrue[rrD["inputs"], AssociationQ[#] && #["root"] === "ORB" && #["sha256"] === "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280" &]];
Rq = rrD["R"] /. qQ -> q;
Print["  R(q) (rows = rays {30, m}, m = 0, 8, 10, 17, 18, 26, 35, 49, 51; columns = labels 1, 2, 2', 3, 3', 4, 4', 5, 6):"];
Do[Print["    ", Rq[[i0]]], {i0, 9}];
chk["rows of A^{-1}_pred are the rays {30, m}, m = R's rows (0, 8, 10, 17, 18, 26, 35, 49, 51)", ("rays" /. k2) == Table[{30, m0}, {m0, rrD["rows"]}] &&
   rrD["rows"] == {0, 8, 10, 17, 18, 26, 35, 49, 51}];
chk["R's columns = the labels of lr8/b1 and b2 (rows of M) = irrNames = (1, 2, 2', 3, 3', 4, 4', 5, 6)",
  rrD["columns"] == mb1["labels"] == mb2["rows"] == irrNames == {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];
detR = Factor[Det[Rq]];
chk["det R(q) = -4 q^210 (nonzero for every h), equal to e8-s215.m's detR", Expand[detR + 4 q^210] === 0 && Expand[(rrD["detR"] /. qQ -> q) + 4 q^210] === 0];
Rinv = Together[Inverse[Rq]];
chk["R(q)^{-1} has Laurent-polynomial entries with rational coefficients (denominators 2^k q^m): R and R^{-1} are entire in h",
  AllTrue[Flatten[Rinv], Function[e0, Module[{dn = Denominator[Together[e0]]}, PolynomialQ[Numerator[Together[e0]], q] &&
       MatchQ[Factor[dn], (_Integer | (q^_.) | (_Integer q^_.))] && IntegerQ[Log[2, Abs[dn /. q -> 1]]]]]]];
chk["lr8/b1 and lr8/b2 give the same M: fields C, cPlus, cMinus, W, R and M are equal (exact)",
  allZero[Expand[mb1["C"] - mb2["C"]]] && allZero[Expand[mb1["cPlus"] - mb2["cPlus"]]] && allZero[Expand[mb1["cMinus"] - mb2["cMinus"]]] &&
   allZero[Expand[mb1["W"] - mb2["W"]]] && allZero[Expand[mb1["R"] - mb2["R"]]] && allZero[Expand[mb1["M"] - mb2["M"]]]];
Cpts = mb2["C"]; cPl = mb2["cPlus"]; cMi = mb2["cMinus"]; Wb = mb2["W"]; Rb = mb2["R"];
chk["table C8: W_b = -(c+_b + c-_b) and R_b = 2 i c-_b for all nine labels", allZero[Expand[Wb + cPl + cMi]] && allZero[Expand[Rb - 2 I cMi]]];
{LP, LW, LR, AinvC, wtsK} = {"LP", "LW", "LR", "AinvClosed", "wts"} /. k2;
Gp = Table[Gamma[-wtsK[[p0, 1]] hh/2] Gamma[-wtsK[[p0, 2]] hh/2]/Gamma[-hh], {p0, 7}];
chk["the Gamma factors G_m = G(m h)G(-(m+1)h)/G(-h), m = (1, 2, 1, 2, 3, 4, 1) for (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8)",
  Gp == Table[Gamma[m0 hh] Gamma[-(m0 + 1) hh]/Gamma[-hh], {m0, {1, 2, 1, 2, 3, 4, 1}}] && Gp == (#["GammaFactor"] & /@ jz["columns"][[1 ;; 7]])];
AinvBuilt = Table[Join[Table[LP[[p0, k0]] Gp[[p0]]/zz, {p0, 7}], {(2 LW[[k0]] HarmonicNumber[-1 - hh] + Pi LR[[k0]])/zz, LW[[k0]]}], {k0, 9}];
chk["A^{-1}_pred (AinvClosed of e8lg-k2.m) has the stated column form: LP[[p,k]] G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k", allZero[Expand[AinvC - AinvBuilt]]];
Mclosed[cp_, wv_, rv_] := Table[Join[Table[cp[[b0, p0]] Gp[[p0]]/zz, {p0, 7}], {(2 wv[[b0]] HarmonicNumber[-1 - hh] + Pi rv[[b0]])/zz, wv[[b0]]}], {b0, 9}];
Mh = Mclosed[Cpts, Wb, Rb];
chk["M of lr8/b2 (key M) has the stated column form C_bp G_p/z, (2 W_b H_{-1-h} + pi R_b)/z, W_b", allZero[Expand[mb2["M"] - Mh]]];
lauRes[Rm_, cp_, wv_, rv_] := Join[Flatten[Table[Expand[Sum[Rm[[k0, b0]] cp[[b0, p0]], {b0, 9}] - LP[[p0, k0]]], {p0, 7}, {k0, 9}]],
   Table[Expand[Sum[Rm[[k0, b0]] wv[[b0]], {b0, 9}] - LW[[k0]]], {k0, 9}], Table[Expand[Sum[Rm[[k0, b0]] rv[[b0]], {b0, 9}] - LR[[k0]]], {k0, 9}]];
lr0 = lauRes[Rq, Cpts, Wb, Rb];
chk["the 81 Laurent identities sum_b R_kb C_bp = LP_pk (63), sum_b R_kb W_b = LW_k (9), sum_b R_kb R_b = LR_k (9) hold in Z[i][q, 1/q]", Length[lr0] == 81 && allZero[lr0]];
merRes = Expand[Rq . Mh - AinvC];
chk["R(q) M(h) - A^{-1}_pred(h) = 0 in all 81 entries as expressions in q, z, Gamma(c h), H_{-1-h} (hence as meromorphic functions of h, q = e^{i pi h}, z = 2/h)",
  Dimensions[merRes] == {9, 9} && allZero[merRes]];
Module[{perm = {1, 3, 2, 4, 5, 6, 7, 8, 9}},
  ctrl["the rows of T_2 and T_2' exchanged in M: some of the 81 identities fail", ! allZero[lauRes[Rq, Cpts[[perm]], Wb[[perm]], Rb[[perm]]]]]];
Module[{cB = Cpts}, cB[[2, 6]] = q^2 + q^12;
  ctrl["C_{2, p7} = q^2 + q^12 in place of q^2 + q^20: some identity fails", ! allZero[lauRes[Rq, cB, Wb, Rb]]]];
Module[{RB = Rq}, RB[[8, 2]] = q^50;
  ctrl["R_{{30,49}, 2} = q^50 in place of q^48: some identity fails", ! allZero[lauRes[RB, Cpts, Wb, Rb]]]];
Print["  consequence (logic): A^{-1} = R N and A^{-1}_pred = R M with R invertible for every h, so A^{-1} = A^{-1}_pred  <=>  N = M."];

(* ================================================================ S7 ================================================================ *)
section["S7  the poles of M(h) and A^{-1}_pred(h) in Re h < 0"];
gArgs = Union[Cases[{AinvC, Mh}, Gamma[a_] :> a, Infinity]];
hArgs = Union[Cases[{AinvC, Mh}, HarmonicNumber[a_] :> a, Infinity]];
(* numeric constants (e.g. 2 I = Complex[0, 2]) are excluded by NumericQ: they are not functions of h (E7 d12-a run 1 lesson) *)
otherHeads = Complement[Union[Cases[{AinvC, Mh} /. {Gamma[_] -> 1, HarmonicNumber[_] -> 1}, ex_ /; ! AtomQ[ex] && ! NumericQ[ex] :> Head[ex], {0, Infinity}]],
   {Plus, Times, Power, List}];
Print["  Gamma arguments ", gArgs, ";  harmonic-number arguments ", hArgs, ";  other heads ", otherHeads];
chk["the only special functions are Gamma(c h), c in {-5,-4,-3,-2,-1,1,2,3,4}, and H_{-1-h}; no other function of h occurs (q, z, pi are entire or constant)",
  Sort[gArgs] == Sort[{-5 hh, -4 hh, -3 hh, -2 hh, -hh, hh, 2 hh, 3 hh, 4 hh}] && hArgs == {-1 - hh} && otherHeads === {}];
Module[{gg, sub, ent, okPos},
  sub = {Gamma[cc_. hh] :> gg[cc]};
  ent = Flatten[{AinvC, Mh}] /. sub;
  okPos = AllTrue[ent, Function[e0, Exponent[e0, gg[-1], Min] >= -1 && Exponent[e0, gg[-1]] <= 0 &&
       AllTrue[{gg[1], gg[2], gg[3], gg[4], gg[-2], gg[-3], gg[-4], gg[-5]}, Exponent[e0, #, Min] >= 0 &]]];
  chk["Gamma(-h) occurs only in denominators and the other Gamma factors only in numerators", okPos]];
Print["  Hence, in Re h < 0: Gamma(c h), c = 1, 2, 3, 4, has its poles at (1/c) Z_{<0}; Gamma(-c h), c = 2, 3, 4, 5, has none (poles at (1/c) Z_{>=0});"];
Print["  1/Gamma(-h) is entire; H_{-1-h} = psi(-h) + gamma has its poles at h in Z_{>=0}; 1/z = h/2 and q = e^{i pi h} are entire."];
polesLeft = Union[Flatten[Table[Range[-6 c0, -1]/c0, {c0, {1, 2, 3, 4}}]]];
chk["the possible poles of M and A^{-1}_pred in Re h < 0, (Z u Z/2 u Z/3 u Z/4)_{<0}, are exactly P_J n {Re h < 0} (window [-6, 0), against the P_J of S5)",
  SubsetQ[pjW, polesLeft] && Sort[polesLeft] == Sort[Select[pjW, # < 0 &]]];
Print["  So M and A^{-1}_pred are holomorphic on Omega = {Re h < 0} \\ P_J."];

(* ================================================================ S8 ================================================================ *)
section["S8  the 240 roots (the sheets of the curve); the tail coefficients"];
roots240 = "roots" /. orf;
chk["e8-orbits.m: 240 roots = +- the 120 positive roots; they span the lattice (rank 8) and Cart is unimodular, so the root lattice is the weight lattice (Q = P)",
  Length[roots240] == 240 && Sort[roots240] == Sort[Join[posRoots, -posRoots]] && MatrixRank[roots240] == 8 && Det[Cart] == 1 &&
   AllTrue[Flatten[Inverse[Cart]], IntegerQ]];
chk["the roots are self-dual (R = -R) and integral weights (Dynkin labels C beta integral)", Sort[roots240] == Sort[-roots240] && AllTrue[Flatten[roots240 . Cart], IntegerQ]];
frChk[mbx_] := Module[{fr = mbx["finalRoots"]}, Table[fr[lb][[3]], {lb, irrNames}] == dims && AllTrue[Values[fr], MemberQ[posRoots, #] &]];
chk["final roots of the nine canonical strings (lr8/b1 and b2, equal): alpha_3-coefficient = dim(b), so A_0(b) = dim(b)/30 = (1,2,2,3,3,4,4,5,6)/30 > 0; eps_b = +1",
  frChk[mb1] && frChk[mb2] && mb1["finalRoots"] === mb2["finalRoots"] && dims == {1, 2, 2, 3, 3, 4, 4, 5, 6} && AllTrue[Values[mb2["eps"]], # == 1 &]];
chk["the tail coefficient of a lift along the family line: <beta, v>/30 with <v, v> = 30, v = -(a1 + 3 a3 + 2 a5 + a7) (PL-E8-notes 2.1(i)); |<beta, v>| <= 6 = max dim",
  Module[{v = -{1, 0, 3, 0, 2, 0, 1, 0}}, v . Cart . v == 30 && Max[Abs[posRoots . Cart . v]] == 6]];
Print["  (the tail coefficient lies in (1/n) Z, n the ramification order at the far end; A_0(1) = 1/30 gives 30 | n)"];

(* ================================================================ S9 ================================================================ *)
section["S9  the integration by parts of D1 (symbolic, generic f(ell, tau_1..tau_8), z h = 2); the Lambda-form of the sheet operator"];
tvs = Table[ToExpression["tv" <> ToString[i0]], {i0, 8}];
ibp[cA_, cB_, zv_, hv_] := Module[{f0, Eg, Bd, lhs, gI = 1, kI = 2},
   f0 = ff[ell, Sequence @@ tvs];
   Eg = D[f0, tvs[[gI]], tvs[[kI]]] - cA C0s D[f0, {ell, 2}] + cB Sum[Cms[m0] D[f0, tvs[[m0]], ell], {m0, 8}];
   Bd = zv (cA C0s (Exp[hv ell] D[f0, {ell, 2}] - hv Exp[hv ell] D[f0, ell]) - cB Sum[Cms[m0] Exp[hv ell] D[f0, ell, tvs[[m0]]], {m0, 8}]);
   lhs = zv Exp[hv ell] D[D[f0, tvs[[gI]], tvs[[kI]]], ell] - (C0s Exp[hv ell] D[f0, ell]/zv + Sum[Cms[m0] Exp[hv ell] D[D[f0, tvs[[m0]]], ell], {m0, 8}]);
   Simplify[lhs - zv Exp[hv ell] D[Eg, ell] - D[Bd, ell]]];
chk["z e^{h l} d_l(d_g d_k f) = C^0 e^{h l} d_l f/z + sum_m C^m e^{h l} d_l(d_m f) + z e^{h l} d_l E_gk(f) + d_l B_gk, with E_gk = d_g d_k - (1/4) C^0 d_l^2 + (1/2) sum_m C^m d_m d_l and z = 2/h (eight tau directions)",
  ibp[1/4, 1/2, 2/hs, hs] === 0];
ctrl["with 1/2 in place of 1/4 in E_gk (and in B): the identity fails (the C^0 coefficient becomes 2/z)", ibp[1/2, 1/2, 2/hs, hs] =!= 0];
ctrl["with z h = 1 in place of 2: the identity fails", ibp[1/4, 1/2, 1/hs, hs] =!= 0];
(* the operator of LR8/p1 Lemma P1 (c) Step 1 in the variable Lambda against the ell-form used in D1 (Lambda = e^ell, d_g at fixed Lambda) *)
lamForm[cA_] := Module[{g0 = gg0[Log[Lam], Sequence @@ tvs]},
   Simplify[(D[g0, tvs[[1]], tvs[[2]]] - cA Lam C0s D[Lam D[g0, Lam], Lam] + (1/2) Lam Sum[Cms[m0] D[g0, tvs[[m0]], Lam], {m0, 8}]) -
     ((D[gg0[ell, Sequence @@ tvs], tvs[[1]], tvs[[2]]] - (1/4) C0s D[gg0[ell, Sequence @@ tvs], {ell, 2}] +
         (1/2) Sum[Cms[m0] D[gg0[ell, Sequence @@ tvs], tvs[[m0]], ell], {m0, 8}]) /. ell -> Log[Lam]), Lam > 0]];
chk["LR8/p1's E_gk = d_g d_k - (Lambda/4) C^0 d_Lambda(Lambda d_Lambda) + (Lambda/2) sum_m C^m d_m d_Lambda is the ell-form d_g d_k - (1/4) C^0 d_l^2 + (1/2) sum_m C^m d_m d_l (Lambda = e^l)",
  lamForm[1/4] === 0];
ctrl["with Lambda/2 in place of Lambda/4 in the Lambda-form: the two forms differ", lamForm[1/2] =!= 0];
Print["  So, if E_gk(f) = 0 along Gamma and the boundary terms B_gk vanish at both ends, z d_g d_k I = C^0_gk I/z + sum_m C^m_gk d_m I (eq:QDEtau)."];

(* ================================================================ S10 ================================================================ *)
section["S10  the discriminant D(Lambda; X) = Disc(u(X) - Lambda e_3): degree, leading coefficient"];
omega3col = Inverse[Cart][[All, 3]];   (* (omega_i)_3: the alpha_3-coordinate of the fundamental weight omega_i (Cart symmetric) *)
twoRho = Total[posRoots];
Print["  (omega_i)_3 = ", omega3col, ";  2 rho = ", twoRho];
chk["(omega_i)_3 = (10, 20, 30, 24, 18, 12, 6, 15), all >= 6 > 0, and (2 rho)_3 = 270 = 9 (omega_3)_3", omega3col == {10, 20, 30, 24, 18, 12, 6, 15} && twoRho[[3]] == 270 &&
   AllTrue[omega3col, # >= 6 &]];
(* the dominance bound of lr8c1/c1-pre section 3: a monomial y^n of Disc with c_n != 0 has n.omega <= 2 rho; in the alpha_3 coordinate
   sum_i n_i (omega_i)_3 <= 270, so n_3 <= 9, and n_3 = 9 forces n = 9 e_3; hence deg_Lambda D <= 9 with Lambda^9-coefficient (-1)^9 c_{9 e_3}, constant *)
chk["the integer points n >= 0 with sum_i n_i (omega_i)_3 <= 270 have n_3 <= 9, and the only one with n_3 = 9 is 9 e_3",
  Floor[twoRho[[3]]/omega3col[[3]]] == 9 && twoRho[[3]] - 9 omega3col[[3]] == 0 && AllTrue[Delete[omega3col, 3], # > 0 &]];
ctrl["with (2 rho)_3 replaced by 300 the bound allows n_3 = 10", Floor[300/omega3col[[3]]] == 10];
lamStar = <|"C-" -> 1, "C+" -> 1, "E2&E1" -> -1/4, "E4&E5" -> -1/4, "p8" -> -1/4, "p1" -> 4/27, "E5&E6" -> 4/27, "E6&E7" -> -27/256, "p7" -> 256/3125|>;
chk["-1/prod_p lambda*_p = -337500 (A1 three times, A2 twice, A3 once, A4 once, the node pair 1): the value C1 forces for a_9 (lr8c1/c1-pre section 3)",
  -1/(Times @@ Values[lamStar]) == -337500];
ctrl["with the A4 constant -256/3125 the product gives +337500", -1/(Times @@ Values[ReplacePart[lamStar, "p7" -> -256/3125]]) == 337500];
chk["the nine corner vectors (seven points, C twice) sum to 2 rho = (92, 182, 270, 220, 168, 114, 58, 136), the levels to <2 rho, d> = 1824",
  Total[vpw] == twoRho && twoRho == {92, 182, 270, 220, 168, 114, 58, 136} && Total[levels] == 1824 && twoRho . dd == 1824];
crtTx = Global`pkgImport[pins[[9, 2]], "Text"];
chk["the certified coefficient file's log (P/cluster/e8-run1/e8-coef/logs/crt.log) states a_9 = -337500 exactly and D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4",
  StringContainsQ[crtTx, "PASS  (3) a_9 = -337500 exactly"] && StringContainsQ[crtTx, "PASS  (5) D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4 exactly"]];
Print["  So D(.; X) has degree 9 for every X with the constant leading coefficient a_9 = -337500 != 0: its roots depend continuously on X and stay bounded."];

(* ================================================================ output ================================================================ *)
section["output data/d12-a.m"];
Module[{out, fn = FileNameJoin[{myDir, "data", "d12-a.m"}]},
  out = <|"note" -> "d12-a.wls (agent d12, lr8d4 = E8 stage D part 1, 16 Oct 2026): exact data checked in d12-a.wls; see d12/REPORT.txt",
    "inputs" -> inHashes, "columnOrder" -> colNames, "rowOrderLabels" -> irrNames, "rayOrder" -> ("rays" /. k2),
    "levels" -> levels, "phasesOverPi" -> phasesOverPi, "x3Path" -> (tt - I Pi/10),
    "leadingTermsPath" -> Join[Table[(2/hh) Exp[hh (levels[[c0]] tt + I Pi phasesOverPi[[c0]])], {c0, 8}], {-(tt - I Pi/10) Exp[hh (199 tt + I Pi (-113/12))]}],
    "R" -> Rq, "detR" -> detR, "Rinv" -> Rinv, "Mlaurent" -> <|"Cpoints" -> Cpts, "cPlus" -> cPl, "cMinus" -> cMi, "W" -> Wb, "R" -> Rb|>, "M" -> Mh, "AinvPred" -> AinvC,
    "GammaFactors" -> Gp, "PJwindow" -> pjW, "PJ" -> "(Z/3 u Z/4) \\ {0}", "resonancePairs" -> Transpose[{Map[compNames[[#]] &, pja["nonneg"], {2}], pja["u"], pja["gcds"]}],
    "detW0" -> detW0, "tailCoefficients" -> AssociationThread[irrNames, dims/30], "finalRoots" -> mb2["finalRoots"],
    "tube" -> "W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/120 for all 120 positive roots beta}; |Q_k| <= e^{-t + 2 pi/120} on its slice through X(t)",
    "a9" -> -337500, "planes" -> Length[planes], "checks" -> {nPass, nFail, nCtrlSeen, nCtrl}|>;
  If[nFail == 0 && nCtrlSeen == nCtrl, Global`pkgPut[out, fn]; Print["  written ", fn, "  sha256 ", sha[fn]], Print["  NOT written (failures)"]]];

(* run 2 adds the peak-memory line (run 1, logs/d12-a-1.log, had the same 84 checks and 23 controls and wrote the same data/d12-a.m);
   run 3 (logs/d12-a-3.log, the run of record) adds only the script-sha256 line of S0; the checks are those of runs 1 and 2 *)
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[], "   max memory used ", MaxMemoryUsed[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
