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
(* d12-b.wls SEED1 [SEED2 ...] -- E8 large radius (stage 3), stage D part 1 (lr8d4, agent d12), 16 Oct 2026.
   THE SHEET EQUATION OF D1 THROUGH ORDER 4 IN LAMBDA, over F_p (p = 2^31 - 1) at random points X0 of the torus.  A CHECK (rule 3: degree 4),
   not a proof: D1 rests on LR8/p1 Lemma P1 (c) Step 1 (the E8 sheet lemma, from the cited shift lemma with node 3 and c = 2).
   The sheet lemma says E_gk(<omega, X'(X, Lambda)>) = 0 for X'(X, Lambda) = u^{-1}(u(X) - Lambda e_3), X'(X, 0) = X.  Expanding
   X'(X, Lambda) = sum_n (-Lambda)^n/n! F_n(X), F_n := e^n X, e = d/du_3, the order-n identity is that F_n is twisted of weight -n/2:
        D_i D_j F_n = (n^2/4) c0_ij F_n - (n/2) sum_k c^k_ij D_k F_n      (x-coordinates, c0 = -120 C, c^k_ij of eq:E8cres at lambda = 1),
   for the eight coordinates of X at once (F_n is the vector).  LR8/p1 checked n = 1, 2 exactly at xi and over F_p at three points (p1-shiftp);
   here n = 1, 2, 3, 4 (orders 3, 4 new) from the 6-jets of the eight characters (orders 1..4 need the 6-jet).
   METHOD.  Weights by lowering reflections from the 24 dominant weights (verbatim p1-shiftp.wls, 3207121 weights).  At a point with
   t_l = e^{<omega_l, X0>} in F_p^*, e_v = e^{<v, X0>} = prod_l t_l^{a_l(v)} (a = Dynkin labels).  The moments M_alpha = sum_v e_v a(v)^alpha,
   |alpha| <= 6, are computed per orbit as the 165 x 165 matrix T[beta, gamma] = sum_v (e_v a^beta)(a^gamma), |beta|, |gamma| <= 3, by machine-real
   matrix products of integer matrices (e_v a^beta mod p split into 16-bit halves, so every partial sum is an integer below 2^53: the products
   are exact), and M_alpha = T[beta, gamma] for any split alpha = beta + gamma (ALL splits are compared: an internal exactness check).  Taylor
   coefficients M_alpha/alpha!; jets as vectors over the 3003 monomials of degree <= 6, products by an exact product table (74613 pairs).
   V = J^{-1} e_3 by the Neumann series (exact to the jet degree: J - J0 has no constant term); F_{n+1} = sum_i V_i D_i F_n.
   VALIDATION of the jet machinery (at X0 = 0, t = 1): degree-0 moments = dimensions; odd moments vanish; the degree-2, 4, 6 parts of every
   character are multiples of q, q^2, q^3, q = x^T C x (E8 has no W-invariant of degree 4 or 6 other than q^2, q^3: degrees 2, 8, 12, ...), with
   controls; the product table against symbolic (x^T C x)^3; the derivative table against symbolic derivatives.
   Controls at the first point: n/4 in place of n^2/4 (n = 3, 4); Theta -> -Theta (n = 4); c0 = -60 C (n = 3); d/du_2 in place of d/du_3 (n = 1, 4).
   KIND: identities in F_p at random points = consistency evidence for the cited chain (a false identity of functions would survive only if the
   random point were a root mod p), not a proof.  Reads (read only): P/scripts/data/e8/{e8-orbits.m, e8-group-data.m} (sha256 pinned).
   PASS/FAIL; controls must be detected; exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = Global`pkgVProj;
args = Rest[$ScriptCommandLine]; seeds = If[Length[args] >= 1, ToExpression /@ args, {20261016}];
Print["d12-b.wls   ", DateString[], "   seeds: ", seeds, "   memory in use ", MemoryInUse[]];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
(* run 3 (17 Oct 2026, the run of record; logs/d12-b-3.log): the script's own sha256 is printed (d12-c checks it); the checks are those of run 2 *)
Print["  script sha256 ", sha[First[$ScriptCommandLine]], "  (", First[$ScriptCommandLine], ")"];
fOrb = PJ <> "/scripts/data/e8/e8-orbits.m"; fGd = PJ <> "/scripts/data/e8/e8-group-data.m";
okIn = chk["sha256 e8-orbits.m = f4eb6bb4... and e8-group-data.m = 4a106673... (pinned, checked before reading)",
  sha[fOrb] === "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285" &&
   sha[fGd] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
If[! okIn, Print["SOME CHECKS FAILED (input hashes)"]; Exit[1]];
of = Global`pkgGet[fOrb]; gd = Global`pkgGet[fGd];
{Cart, marks, dominant} = {"Cart", "marks", "dominant"} /. of;
{posRoots, uDims} = {"posRoots", "uDims"} /. gd;
chk["the orbit file's Cart equals the group data's Cart", Cart === ("Cart" /. gd)];
pr = 2^31 - 1;
chk["p = 2^31 - 1 is prime and products of two residues fit in 63 bits", PrimeQ[pr] && (pr - 1)^2 < 2^63];
md[x_Integer] := Mod[x, pr];
md[x_Rational] := Mod[Numerator[x] PowerMod[Denominator[x], -1, pr], pr];
inv[x_] := PowerMod[x, -1, pr];

section["S1  the weights (orbits by lowering reflections, verbatim p1-shiftp.wls)"];
pw = 64^Range[0, 7];
orbitOf[lam_] := Module[{H = Total[lam], bk = <||>, res = {}, h, cur, d, codes, ord, mask, dk, sel, new, vals},
   bk[H] = {{lam}};
   For[h = H, h >= -H, h--,
    If[KeyExistsQ[bk, h],
     cur = Developer`ToPackedArray[Join @@ bk[h]]; bk = KeyDrop[bk, h];
     codes = cur . pw; ord = Ordering[codes]; codes = codes[[ord]]; cur = cur[[ord]];
     mask = Join[{1}, 1 - UnitStep[-Abs[Differences[codes]]]];
     cur = Pick[cur, mask, 1];
     AppendTo[res, cur];
     d = cur . Cart;
     Do[dk = d[[All, k]];
       sel = Flatten[Position[UnitStep[-dk], 0]];
       If[sel =!= {},
        new = cur[[sel]]; new[[All, k]] = new[[All, k]] - dk[[sel]]; vals = dk[[sel]];
        Do[bk[h - v] = Append[Lookup[bk, h - v, {}], Pick[new, vals, v]], {v, Union[vals]}]], {k, 8}]]];
   Join @@ res];
allLam = Union[Flatten[Table[dd[[1]], {i, 8}, {dd, dominant[[i]]}], 1]];
dynOf = Association[Table[lam -> Developer`ToPackedArray[orbitOf[lam] . Cart], {lam, allLam}]];
Print["  ", Length[allLam], " distinct dominant weights, ", Total[Length /@ Values[dynOf]], " weights enumerated; largest orbit ", Max[Length /@ Values[dynOf]], tm[]];
chk["orbit sizes = the file's |W lambda| and sum mult |W lambda| = dim u_i for all eight representations",
  AllTrue[Flatten[Table[Length[dynOf[dd[[1]]]] == dd[[3]], {i, 8}, {dd, dominant[[i]]}]], TrueQ] &&
   Table[Total[Table[dd[[2]] Length[dynOf[dd[[1]]]], {dd, dominant[[i]]}]], {i, 8}] === uDims];
maxA = Max[Abs[Flatten[Values[dynOf]]]];
chk["|Dynkin labels| <= 6 on all weights (power tables t^-6 .. t^6; |a^beta| <= 216 for |beta| <= 3)", maxA <= 6];

section["S2  the jet algebra over F_p: 3003 monomials of degree <= 6 in x_1..x_8, product and derivative tables"];
mons = Join @@ Table[Sort[FrobeniusSolve[ConstantArray[1, 8], d0]], {d0, 0, 6}];
nMon = Length[mons]; idx = AssociationThread[mons -> Range[nMon]]; degs = Total /@ mons;
cum = Table[Count[degs, x_ /; x <= d0], {d0, 0, 6}];
chk["3003 monomials, sorted by degree, with 1, 9, 45, 165, 495, 1287, 3003 of degree <= 0..6", nMon == 3003 && cum == {1, 9, 45, 165, 495, 1287, 3003} && OrderedQ[degs]];
mons3 = mons[[1 ;; 165]];
{PI, PJp, PK} = Module[{li = {}, lj = {}, lk = {}},
   Do[Module[{js = Range[cum[[6 - degs[[i0]] + 1]]]},
     li = {li, ConstantArray[i0, Length[js]]}; lj = {lj, js}; lk = {lk, Lookup[idx, Map[mons[[i0]] + # &, mons[[js]]]]}], {i0, nMon}];
   Developer`ToPackedArray /@ (Flatten /@ {li, lj, lk})];
nProd = Length[PI];
Ssum = SparseArray[Transpose[{PK, Range[nProd]}] -> ConstantArray[1, nProd], {nMon, nProd}];
Print["  product table: ", nProd, " pairs", tm[]];
chk["the product table has 74613 pairs (sum over d1 + d2 <= 6 of N(d1) N(d2)) and no missing product", nProd == 74613 && FreeQ[PK, Missing]];
mulJ[a_, b_] := Mod[Normal[Ssum . Mod[a[[PI]] b[[PJp]], pr]], pr];
dSrc = Table[Table[If[degs[[i0]] <= 5, idx[mons[[i0]] + UnitVector[8, l]], 1], {i0, nMon}], {l, 8}];
dFac = Table[Table[If[degs[[i0]] <= 5, mons[[i0, l]] + 1, 0], {i0, nMon}], {l, 8}];
dJ[f_, l_] := Mod[dFac[[l]] f[[dSrc[[l]]]], pr];
xs = Table[ToExpression["xx" <> ToString[l]], {l, 8}];
toJet[poly_] := Module[{v = ConstantArray[0, nMon], cr = CoefficientRules[Expand[poly], xs]},
   Do[v[[idx[r[[1]]]]] = md[r[[2]]], {r, cr}]; v];
qJ = toJet[xs . Cart . xs];
q2J = mulJ[qJ, qJ]; q3J = mulJ[q2J, qJ];
chk["product table: (x^T C x)^3 by the jet product equals its symbolic expansion mod p (all 3003 coefficients; 1716 of degree 6 checked)",
  q3J === toJet[(xs . Cart . xs)^3] && Count[q3J, x_ /; x != 0] > 100];
Module[{sr = SeedRandom[6061], pol, a1, a2},
  pol = Sum[RandomInteger[{-50, 50}] Times @@ (xs^m0), {m0, RandomSample[mons, 400]}];
  chk["derivative table: D_l of a random polynomial of degree <= 6 (400 terms) equals the symbolic derivative mod p, l = 1..8",
    AllTrue[Range[8], dJ[toJet[pol], #] === toJet[D[pol, xs[[#]]]] &]];
  a1 = RandomInteger[{0, pr - 1}, nMon]; a2 = RandomInteger[{0, pr - 1}, nMon];
  chk["the jet product is commutative and associative on random jets (truncated at degree 6)", mulJ[a1, a2] === mulJ[a2, a1] &&
    mulJ[mulJ[a1, a2], qJ] === mulJ[a1, mulJ[a2, qJ]]]];
ctrl["product table: (x^T C x)^2 is not (x^T C x)^3 (the comparison is sensitive)", q2J =!= toJet[(xs . Cart . xs)^3]];

section["S3  the moments and the character jets at a point (exact over F_p)"];
splitIdx = Table[Module[{ms = Flatten[Table[ConstantArray[l, mons[[k0, l]]], {l, 8}]], b},
     b = Table[Count[Take[ms, Min[3, Length[ms]]], l], {l, 8}];
     {idx[b], idx[mons[[k0]] - b]}], {k0, nMon}];
pairIdx = Table[idx[mons3[[b0]] + mons3[[g0]]], {b0, 165}, {g0, 165}];
invFact = Table[inv[Times @@ (Factorial /@ mons[[k0]])], {k0, nMon}];
chunk = 60000;
(* run 1 (logs/d12-b-1.log) wrote mom[[pairIdx]] with the 165 x 165 MATRIX pairIdx as a Part specification (Part::pkspec1): the split check
   failed as a test artefact; it now reads the flattened index list (the same statement) *)
momOrbit[dy_, tab_] := Module[{n = Length[dy], T = ConstantArray[0, {165, 165}], exact = True, r1, r2, Ac, cols, e, pwr, Gt, Bt, Bl, Bh, Tl, Th},
   Do[r1 = (c0 - 1) chunk + 1; r2 = Min[c0 chunk, n];
    Ac = dy[[r1 ;; r2]]; cols = Transpose[Ac];
    e = ConstantArray[1, r2 - r1 + 1];
    Do[e = Mod[e tab[[l]][[cols[[l]] + 7]], pr], {l, 8}];
    pwr = Table[If[k0 == 0, ConstantArray[1, r2 - r1 + 1], cols[[l]]^k0], {l, 8}, {k0, 0, 3}];
    Gt = Developer`ToPackedArray[Table[Times @@ Table[pwr[[l, mons3[[j, l]] + 1]], {l, 8}], {j, 165}]];
    Bt = Mod[Map[# e &, Gt], pr];
    Bl = Mod[Bt, 65536]; Bh = Quotient[Bt, 65536];
    Tl = N[Bl] . Transpose[N[Gt]]; Th = N[Bh] . Transpose[N[Gt]];
    If[Max[Abs[Tl - Round[Tl]]] != 0 || Max[Abs[Th - Round[Th]]] != 0 || Max[Abs[Tl]] > 2^52 || Max[Abs[Th]] > 2^52, exact = False];
    T = Mod[T + Round[Tl] + 65536 Round[Th], pr], {c0, Ceiling[n/chunk]}];
   {T, exact}];
jetsAt[tt_] := Module[{tab = Table[PowerMod[tt[[l]], a, pr], {l, 8}, {a, -6, 6}], om, splitOK = True, exactOK = True, res},
   om = Association[Table[lam -> Module[{T, ex, mom},
        {T, ex} = momOrbit[dynOf[lam], tab];
        mom = Table[T[[splitIdx[[k0, 1]], splitIdx[[k0, 2]]]], {k0, nMon}];
        If[Partition[mom[[Flatten[pairIdx]]], 165] =!= T, splitOK = False]; If[! ex, exactOK = False];
        mom], {lam, allLam}]];
   res = Table[Mod[Mod[Sum[dd[[2]] om[dd[[1]]], {dd, dominant[[i]]}], pr] invFact, pr], {i, 8}];
   <|"taylor" -> res, "split" -> splitOK, "exact" -> exactOK|>];
degPart[v_, d0_] := Table[If[degs[[k0]] == d0, v[[k0]], 0], {k0, nMon}];
propQ[a_, b_] := Module[{k0 = FirstPosition[b, x_ /; x != 0, {0}, {1}][[1]], c},
   If[k0 == 0, False, c = Mod[a[[k0]] inv[b[[k0]]], pr]; Mod[c b, pr] === a]];
j1 = jetsAt[ConstantArray[1, 8]];
Print["  jets at X0 = 0 (t = 1) computed", tm[], "   memory ", MemoryInUse[]];
chk["X0 = 0: the moments are exact (all 165 x 165 products integral below 2^52) and every split alpha = beta + gamma gives the same moment", j1["split"] && j1["exact"]];
chk["X0 = 0: the constant Taylor coefficients are the dimensions mod p", Table[j1["taylor"][[i, 1]], {i, 8}] === Mod[uDims, pr]];
chk["X0 = 0: all Taylor coefficients of odd degree 1, 3, 5 vanish mod p (the weights are symmetric under -1)",
  AllTrue[Flatten[Table[If[OddQ[degs[[k0]]], j1["taylor"][[i, k0]], 0], {i, 8}, {k0, nMon}]], # == 0 &]];
chk["X0 = 0: W-INVARIANCE: for each of the eight characters the degree-2, 4, 6 parts are nonzero multiples of q, q^2, q^3 (q = x^T C x) mod p",
  AllTrue[Flatten[Table[propQ[degPart[j1["taylor"][[i]], 2 k0], {qJ, q2J, q3J}[[k0]]] && Count[degPart[j1["taylor"][[i]], 2 k0], x_ /; x != 0] > 0, {i, 8}, {k0, 3}]], TrueQ]];
Module[{dyBad = Rest[dynOf[marks]], tab1 = Table[1, {8}, {13}], T, ex, mom},
  {T, ex} = momOrbit[dyBad, tab1];
  mom = Mod[Table[T[[splitIdx[[k0, 1]], splitIdx[[k0, 2]]]], {k0, nMon}] invFact, pr];
  ctrl["one weight removed from an orbit (" <> ToString[Length[dyBad] + 1] <> " weights): the degree-2 or degree-6 part is no multiple of q, q^3",
    ! (propQ[degPart[mom, 2], qJ] && propQ[degPart[mom, 6], q3J])]];
ctrl["the identity matrix in place of C: the degree-6 part of u_1 is no multiple of (x^T x)^3", ! propQ[degPart[j1["taylor"][[1]], 6], toJet[(xs . xs)^3]]];

section["S4  the sheet equation through order 4 at random points of the torus, over F_p"];
dynB = Table[Cart . b, {b, posRoots}];
pairs = Flatten[Table[{i, j}, {i, 8}, {j, i, 8}], 1];
e1 = Table[idx[UnitVector[8, k0]], {k0, 8}];
e2 = Table[idx[UnitVector[8, i] + UnitVector[8, j]], {i, 8}, {j, 8}];
fJets[jets_, node_] := Module[{uJ = jets["taylor"], Jjet, J0, J0inv, Kt, V0, vn, Vs, Fl},
   Jjet = Table[dJ[uJ[[j]], a], {j, 8}, {a, 8}];
   J0 = Jjet[[All, All, 1]];
   If[Det[J0, Modulus -> pr] == 0, Return[$Failed, Module]];
   J0inv = Inverse[J0, Modulus -> pr];
   Kt = Table[Mod[Sum[Mod[J0inv[[a, j]] ReplacePart[Jjet[[j, i]], 1 -> 0], pr], {j, 8}], pr], {a, 8}, {i, 8}];
   V0 = J0inv[[All, node]];
   vn = Table[ReplacePart[ConstantArray[0, nMon], 1 -> V0[[a]]], {a, 8}]; Vs = vn;
   Do[vn = Table[Mod[-Sum[mulJ[Kt[[a, i]], vn[[i]]], {i, 8}], pr], {a, 8}]; Vs = Mod[Vs + vn, pr], {6}];
   Fl = {Vs};
   Do[Module[{Fp = Fl[[-1]]}, AppendTo[Fl, Table[Mod[Sum[mulJ[Vs[[i]], dJ[Fp[[a]], i]], {i, 8}], pr], {a, 8}]]], {3}];
   <|"F" -> Fl, "det" -> Det[J0, Modulus -> pr]|>];
ccAt[tt_, sgn_] := Module[{Qb, th},
   Qb = Table[Mod[Times @@ Table[PowerMod[tt[[l]], -dynB[[r, l]], pr], {l, 8}], pr], {r, 120}];
   th = Table[Mod[sgn (1 + Qb[[r]]) inv[Mod[1 - Qb[[r]], pr]], pr], {r, 120}];
   <|"Qb" -> Qb, "cc" -> Table[Mod[Sum[dynB[[r, i]] dynB[[r, j]] posRoots[[r, kk]] th[[r]], {r, 120}], pr], {i, 8}, {j, 8}, {kk, 8}]|>];
(* the order-n residual: D_i D_j F_n(X0) - coefA c0_ij F_n(X0) + (n/2) sum_k c^k_ij D_k F_n(X0), coefA = n^2/4 (true) *)
twistRes[F_, cc_, n_, coefA_, g0_] := Module[{c0 = Mod[-g0 Cart, pr], cA = md[coefA], ch = md[n/2]},
   Flatten[Table[Module[{i = pp[[1]], j = pp[[2]]},
      Table[Mod[If[i == j, 2, 1] F[[a, e2[[i, j]]]] - cA c0[[i, j]] F[[a, 1]] + ch Sum[cc[[i, j, kk]] F[[a, e1[[kk]]]], {kk, 8}], pr], {a, 8}]], {pp, pairs}]]];
nz2[F_] := Count[Flatten[Table[F[[a, e2[[pp[[1]], pp[[2]]]]]], {pp, pairs}, {a, 8}]], x_ /; x != 0];
Do[Module[{seed = seeds[[ip]], tt, jets, fr, fr2, cP, cM, F},
   section["point " <> ToString[ip] <> " (seed " <> ToString[seed] <> ")"];
   SeedRandom[seed]; tt = RandomInteger[{2, pr - 2}, 8];
   Print["  t = ", tt];
   cP = ccAt[tt, 1]; cM = ccAt[tt, -1];
   If[! chk["point " <> ToString[ip] <> ": off the walls mod p (Q_beta != 1 for the 120 positive roots)", AllTrue[cP["Qb"], # != 1 &]], Continue[]];
   jets = jetsAt[tt];
   Print["  jets computed", tm[], "   memory ", MemoryInUse[]];
   chk["point " <> ToString[ip] <> ": the moments are exact and every split alpha = beta + gamma gives the same moment", jets["split"] && jets["exact"]];
   fr = fJets[jets, 3];
   If[! chk["point " <> ToString[ip] <> ": the Jacobian J = du/dx is invertible mod p at the point", fr =!= $Failed && fr["det"] != 0], Continue[]];
   Print["  F_1..F_4 computed", tm[]];
   Do[F = fr["F"][[n0]];
    chk["point " <> ToString[ip] <> ", n = " <> ToString[n0] <> ": F_n = e^n X is twisted of weight -n/2: D_i D_j F_n = (n^2/4) c0_ij F_n - (n/2) sum_k c^k_ij D_k F_n " <>
       "(36 pairs x 8 components mod p, c0 = -120 C)", AllTrue[twistRes[F, cP["cc"], n0, n0^2/4, 120], # == 0 &]];
    chk["  (non-vacuity) point " <> ToString[ip] <> ", n = " <> ToString[n0] <> ": " <> ToString[nz2[F]] <> " of 288 second derivatives of F_n nonzero, F_n(X0) != 0 in " <>
       ToString[Count[F[[All, 1]], x_ /; x != 0]] <> " of 8 components", nz2[F] > 200 && Count[F[[All, 1]], x_ /; x != 0] > 0], {n0, 1, 4}];
   If[ip == 1,
    Do[ctrl["n = " <> ToString[n0] <> ": the coefficient n/4 in place of n^2/4 fails", ! AllTrue[twistRes[fr["F"][[n0]], cP["cc"], n0, n0/4, 120], # == 0 &]], {n0, {3, 4}}];
    ctrl["n = 4: Theta -> -Theta fails", ! AllTrue[twistRes[fr["F"][[4]], cM["cc"], 4, 4, 120], # == 0 &]];
    ctrl["n = 3: c0 = -60 C fails (F_3(X0) != 0 at a generic point)", ! AllTrue[twistRes[fr["F"][[3]], cP["cc"], 3, 9/4, 60], # == 0 &]];
    fr2 = fJets[jets, 2];
    ctrl["d/du_2 in place of d/du_3 (wrong node): the order-4 identity fails", fr2 =!= $Failed && ! AllTrue[twistRes[fr2["F"][[4]], cP["cc"], 4, 4, 120], # == 0 &]];
    ctrl["d/du_2 in place of d/du_3: the order-1 identity fails", fr2 =!= $Failed && ! AllTrue[twistRes[fr2["F"][[1]], cP["cc"], 1, 1/4, 120], # == 0 &]]];
   Print["  ", tm[], "   memory ", MemoryInUse[], "   max memory ", MaxMemoryUsed[]]], {ip, Length[seeds]}];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[], "   max memory used ", MaxMemoryUsed[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
