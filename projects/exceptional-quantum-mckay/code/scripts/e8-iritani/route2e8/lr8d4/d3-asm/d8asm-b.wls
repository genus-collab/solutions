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
(* d8asm-b.wls [t ...] -- agent d3-asm (E8 large radius, workflow 4 = lr8d4): NUMERICAL CROSS-CHART SANITY (NOT part of any proof).
   Purpose (the E8 analogue of E7D4/d3-asm/d3asm-b.wls): check that the chart agents use ONE convention (lambda_p = Lambda/kappa_p = M_p lambda_C
   with M_p from the corner table, the upper node root, base data in the polydisc 1/100) by evaluating ALL their stored majorants at the SAME fibre
   points, at levels across every handover window; and diagnose the band 203 -> 206 of the quintic arm on the TRUE fibre.
   The numerical machinery is the frozen library of the reviewer v-ver (v-ver/scripts/v8lib.wl, read only, sha256 checked against
   v-ver/logs/FROZEN-v8.txt): its own Weyl orbits, its own iteration of the Levi system (the upper sheet), the arm roots, the model parameters from
   the ROOTS only; the majorants are evaluated from the agents' data files of RECORD (the originals, sha256 checked), not from v-ver's copies.
   At each t, level L and phase phi of lambda_C = e^{(L - 199) t + i phi}: ONE fibre point, and for every chart whose pointwise range contains L
   the ratio |theta_p|/Theta_p (and the Phi ratios), and the node chart's |Delta_C|/DeltaBar and |L - L0|/LBar at |w3| of the point.
   Band diagnostics (levels 203.5 .. 204.5): |theta_E5E6|, |theta_E6E7| at the same points, 3 al'(E5&E6) iota'(E6&E7), and the densities
   dlog f_i/dlog lambda of the five TRUE quintic roots by central differences, against the tropical slopes (0, 0, 1/3, 1/3, 1/3) and the
   orientation scale (1/9)(e^{-(L - 203) t/3} + e^{-(206 - L) t/3}).
   Controls: wrong normalisations (E2&E1 with Q4 for Q2; E5&E6 with Q4 Q5 for Q4 Q5^2; E6&E7 without Q6^3) must violate the bounds; the node's
   L with L0 -> 0 must violate LBar somewhere. *)
d8my = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[d8my, "/"], d8my = d8my <> "/"];
d8wf4 = StringReplace[Global`pkgParentDirectory[d8my], "\\" -> "/"] <> "/";
d8tArgs = If[Length[$ScriptCommandLine] >= 2, ToExpression /@ Rest[$ScriptCommandLine], {8, 12}];
d8sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
d8libPath = d8wf4 <> "v-ver/scripts/v8lib.wl";
d8libPin = "b2cacf0025d2ce32cb84241611c97927209bafb1a4a5409536b33b2ab36fcbdb";
If[d8sha[d8libPath] =!= d8libPin, Print["FAIL  v-ver/scripts/v8lib.wl does not have its frozen sha256"]; Print["SOME CHECKS FAILED"]; Exit[1]];
Block[{$ScriptCommandLine = {d8wf4 <> "v-ver/scripts/d8asm-host.wls"}}, Global`pkgGet[d8libPath]];
Print["d8asm-b.wls  ", DateString[], "   t = ", d8tArgs, "   (numerical cross-chart sanity; NOT part of the proof)"];
Print["  sha256 of this script ", d8sha[ExpandFileName[First[$ScriptCommandLine]]], ";  v8lib.wl (v-ver, frozen) ", d8sha[d8libPath]];
chk["inputs: the group data, Levi forms and corner table have their pins (v8lib); v8lib.wl has its frozen sha256 b2cacf00 (v-ver/logs/FROZEN-v8.txt)",
  AllTrue[Values[v8pins], v8sha[#[[1]]] === #[[2]] &] && StringContainsQ[Global`pkgImport[d8wf4 <> "v-ver/logs/FROZEN-v8.txt", "Text"], d8libPin <> " *v8lib.wl"]];
(* the majorants from the agents' data files of RECORD (originals) *)
v8dat = Association[(# -> Global`pkgGet[d8wf4 <> v8dataFiles[#]]) & /@ Keys[v8dataFiles]];
chk["the eleven data files of record (originals) have the pinned sha256", AllTrue[Keys[v8dataFiles], v8sha[d8wf4 <> v8dataFiles[#]] === v8dataPins[#] &]];
chk["v8lib's orbit enumeration: sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 (881760 weights), closed under the simple reflections",
  (Length /@ v8orb) == v8orbitSizes && AllTrue[Range[8], v8closure]];
chk["v8lib's corner scales M_p equal the corner table's kappa_C/kappa_p (E2&E1, p1, p8, E4&E5, E5&E6, E6&E7, p7)",
  AllTrue[Keys[v8Mp], Simplify[v8Mp[#] v8corn[v8cornName[#]]["kappaOverKappaC"] - 1] === 0 && v8corn[v8cornName[#]]["level"] == v8level[#] &]];

(* pointwise ranges (offsets from the corner level) of every chart and tier, read from the data files *)
d8rng = <|
   {"E2E1", "S"} -> v8dat["E2E1"]["rangeWidened"], {"E2E1", "X"} -> v8dat["E2E1"]["tierX"]["rangeWidened"], {"p1", "S"} -> v8dat["p1"]["rangeWidened"],
   {"p8", "S"} -> v8dat["p8"]["rangeWidened"], {"p8", "X"} -> v8dat["p8"]["tierX"]["rangeWidened"],
   {"E4E5", "S"} -> v8dat["E4E5"]["rangeSWidened"], {"E4E5", "X"} -> v8dat["E4E5"]["rangeWidened"],
   {"E5E6", "S"} -> v8dat["E5E6"]["rangeSWidened"], {"E5E6", "X"} -> v8dat["E5E6"]["rangeWidened"],
   {"E6E7", "S"} -> v8dat["E6E7"]["rangeS"]["pointwise"], {"E6E7", "Sref"} -> {-2, v8dat["E6E7supp"]["refined"]["tierS"]["end"]},
   {"E6E7", "X"} -> v8dat["E6E7"]["range"]["pointwise"], {"p7", "X"} -> v8dat["p7"]["range"]["pointwise"]|>;
d8inR[{k_, tr_}, off_] := d8rng[{k, tr}][[1]] <= off && (d8rng[{k, tr}][[2]] === Infinity || off <= d8rng[{k, tr}][[2]]);
d8charts = {"E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7"};
dC = v8dat["C"];
d8DeltaBar[epv_, z_] := N[dC["Theta"]["DeltaBar"] /. {Global`ep -> epv, Global`zz -> z}, 30];
d8LBar[epv_, z_] := N[dC["Theta"]["LBar"] /. {Global`ep -> epv, Global`zz -> z}, 30];

(* ALL charts at ONE fibre point over lambda_C *)
allAt[lC0_, x0_, lamc_] := Module[{fb, rt, e, f, g, out = <||>, lC},
   fb = fibre[lC0, x0]; rt = armRoots[fb]; e = rt["e"]; f = rt["f"]; g = rt["g"]; lC = fb["lC"];
   out["fb"] = fb; out["rt"] = rt; out["baseDev"] = Max[Abs[fb["x"][[1 ;; 7]] - 1]]; out["nodeDev"] = fixP[Abs[v8sigma[[3]] - evalR[3, fb["x"]]]];
   Do[Module[{lamp = MpNum[k] lC, lex, par, pt},
      pt = <|"k" -> k, "y" -> Abs[lamp]|>;
      Switch[k,
       "E2E1", lex = lamA1[e[[2]], e[[3]]],
       "p1", par = a2ParVieta[{fb["x"][[1]], v8Q[[1]] fb["x"][[2]], v8Q[[1]]^2 v8Q[[2]] fb["w3"]}, e]; lex = par["lamEx"]; pt["maxPhi"] = Max[Abs[par["phi"]]],
       "p8", lex = -v8Q[[8]] fb["w3"]/fb["x"][[7]]^2,
         (* p8: -g1 g2/(g1 + g2)^2 = -Q8 w3/g^2 exactly (Vieta for mu^2 - g mu + Q8 w3; d3-cub's chart identity): no cancellation at large
            |lambda|, where g1, g2 ~ (Q8 w3)^(1/2) are huge and their sum g ~ 1 (dev run 1: the root form lost all digits above level 208) *)
       "E4E5", lex = lamA1[f[[4]], f[[5]]],
       "E5E6", par = a2Par[f[[3 ;; 5]]]; lex = par["lamEx"]; pt["maxPhi"] = Max[Abs[par["phi"]]]; pt["al"] = par["al"],
       "E6E7", par = a3Inv[f[[2 ;; 5]]]; lex = par["lamEx"]; pt["iota"] = par["I"]/(12 Times @@ f[[2 ;; 5]]) - 1,
       "p7", lex = lamp (256/3125)/lamc];
      pt["lamEx"] = lex; pt["lamp"] = lamp; pt["theta"] = Log[lex/lamp];
      out[k] = pt], {k, d8charts}];
   out];
(* the chart-specific extras needed by ratios[] (only where the chart applies) *)
addExtras[pt_, k_, ap_, lamc_] := Module[{p = pt, f = ap["rt"]["f"]},
   Switch[k, "E6E7", p["phiA3"] = a3Phi[f[[2 ;; 5]]/Total[f[[2 ;; 5]]], p["lamEx"]], "p7", p["p7"] = p7phi[ap["rt"], p["lamp"], lamc, ap["fb"]["x"][[6]]], _, Null];
   p];

d8levels = {199 + 3/20, 199 + 3/10, 199 + 9/20, 199 + 3/5, 200 + 1/10, 200 + 1/2, 201, 201 + 1/5, 201 + 1/2, 201 + 7/10, 201 + 17/20, 202 + 1/2, 203,
   203 + 1/2, 203 + 7/10, 203 + 3/4, 203 + 4/5, 203 + 17/20, 203 + 9/10, 203 + 19/20, 204, 204 + 1/20, 204 + 1/10, 204 + 1/4, 204 + 1/2, 205, 206,
   206 + 1/4, 206 + 1/2, 207, 207 + 1/2, 207 + 3/5, 207 + 7/10, 207 + 3/4, 208, 210, 211, 214};
d8phis = {2/5, 21/10, -13/10};
d8orbitLevels = {199 + 3/10, 201 + 1/2, 204, 207 + 1/2, 211};
rows = {}; maxR = <||>; cnt = <||>; nodeRows = {}; bandRows = {}; ctrlRows = {}; convOK = True; sheetOK = True; orbitDefs = {};
Do[setT[t0, 40, 1];
  Module[{cr = p7crit[], lamc, x0 = Automatic},
   lamc = cr["lambdaC"];
   Print["  t = ", t0, ": Levi terms kept ", #["n"] & /@ v8Rnum, ";  dropped modulus sum <= ", sf[v8droppedMax], ";  p7 lambda_c/(lambdaS (1 - (5/4) Q7)) - 1 = ",
    sf[lamc/(256/3125 (1 - (5/4) v8Q[[7]])) - 1], tmL[]];
   Do[Module[{lC = N[Exp[(L - 199) t0 + I ph], 60], ap, epv = N[Exp[-t0/2], 40], dl = v8delta[], line = {}},
      ap = allAt[lC, Automatic, lamc];    (* every point from the start (base = 1, w3 = -lambda_C): the upper root *)
      If[! (ap["fb"]["err"] < 10^-35), convOK = False];
      If[! (ap["baseDev"] < 1/100 && ap["nodeDev"] < 101/100), sheetOK = False];
      If[ph == First[d8phis] && MemberQ[d8orbitLevels, L], AppendTo[orbitDefs, {t0, L, rawDefect[wFromRoots[ap["rt"], ap["fb"]["w3"]], ap["fb"]["lC"]]}]];
      Do[Module[{k = kt[[1]], tr = kt[[2]], off = L - v8level[kt[[1]]], pt, rr},
         If[d8inR[kt, off],
          pt = addExtras[ap[k], k, ap, lamc];
          rr = ratios[pt, tr];
          cnt[{k, tr}] = Lookup[cnt, Key[{k, tr}], 0] + 1;
          Do[If[KeyExistsQ[rr, q] && NumericQ[rr[q]], maxR[{k, tr, q}] = Max[Lookup[maxR, Key[{k, tr, q}], 0], rr[q]];
             AppendTo[line, k <> tr <> " " <> q <> " " <> nf[rr[q], 4]]], {q, {"theta", "phi", "top"}}]]], {kt, Keys[d8rng]}];
      (* the node chart at the same point: Delta_C and L - L0 at |w3| *)
      If[3/32 <= L - 199 <= 31/48,
       Module[{w3 = ap["fb"]["w3"], e = ap["rt"]["e"], f = ap["rt"]["f"], g = ap["rt"]["g"], Q = v8Q, DC, LL0, Lz, z},
        DC = ap["fb"]["lC"] - (1 - w3) (1 - Q[[3]]/w3);
        LL0 = Log[(e[[1]] e[[2]]/Q[[1]])/v8sigma[[2]]] + Log[(f[[1]] f[[2]] f[[3]] f[[4]]/(Q[[7]]^3 Q[[6]]^2 Q[[5]]))/v8sigma[[4]]] + Log[g[[1]]/v8sigma[[8]]];
        Lz = Log[(e[[1]] e[[2]]/Q[[1]]) (f[[1]] f[[2]] f[[3]] f[[4]]/(Q[[7]]^3 Q[[6]]^2 Q[[5]])) g[[1]]];
        z = Abs[w3];
        AppendTo[nodeRows, {t0, L, ph, z, Abs[DC]/d8DeltaBar[epv, z], Abs[LL0]/d8LBar[epv, z], Abs[ap["fb"]["lC"] - (1 - w3)]/d8DeltaBar[epv, z]}];
        AppendTo[line, "node Delta " <> nf[Abs[DC]/d8DeltaBar[epv, z], 4] <> " L " <> nf[Abs[LL0]/d8LBar[epv, z], 4]]]];
      (* controls: wrong normalisations, wherever the chart's pointwise range (Tier X) contains L *)
      If[d8inR[{"E2E1", "X"}, L - 200], AppendTo[ctrlRows, {"E2E1/Q4", Abs[Log[ap["E2E1"]["lamEx"]/(v8Q[[4]] ap["fb"]["lC"])]]}]];
      If[d8inR[{"E5E6", "X"}, L - 203], AppendTo[ctrlRows, {"E5E6/Q4Q5", Abs[Log[ap["E5E6"]["lamEx"]/(v8Q[[4]] v8Q[[5]] ap["fb"]["lC"])]]}]];
      If[d8inR[{"E6E7", "X"}, L - 206], AppendTo[ctrlRows, {"E6E7/noQ6^3", Abs[Log[ap["E6E7"]["lamEx"]/(MpNum["E5E6"] ap["fb"]["lC"])]]}]];
      (* band diagnostics *)
      If[203 + 1/2 <= L <= 204 + 1/2,
       AppendTo[bandRows, {t0, L, ph, Abs[ap["E5E6"]["theta"]], Abs[ap["E6E7"]["theta"]], 3 ap["E5E6"]["al"] ap["E6E7"]["iota"]}]];
      AppendTo[rows, {t0, L, ph, line}]],
    {L, d8levels}, {ph, d8phis}]], {t0, d8tArgs}];
section["cross-chart table (t = first argument, phase 2/5): the charts valid at each level and their ratios true/majorant"];
Do[If[r[[1]] == First[d8tArgs] && r[[3]] == First[d8phis], Print["  L = ", StringPadRight[ToString[N[r[[2]], 7]], 9], " ", StringRiffle[r[[4]], ";  "]]], {r, rows}];
section["checks (NUMERICAL)"];
chk["the base/node iteration converged (error < 1e-35) at every sample, and every sample lies on the upper sheet (base within 1/100 of 1, |w3 + lambda_C| < 101/100)",
  convOK && sheetOK];
Print["  raw orbit-sum defects {t, L, defect}: ", {#[[1]], N[#[[2]], 7], sf[#[[3]]]} & /@ orbitDefs];
chk["the fibre points satisfy the RAW orbit-sum equations of all 881760 weights to relative 1e-30 (independent of the Levi form)", AllTrue[orbitDefs[[All, 3]], # < 10^-30 &]];
Print["  maximal ratios {chart, tier, quantity} -> max, and the number of samples per chart and tier:"];
Do[Print["    ", kq, " -> ", nf[maxR[kq], 12]], {kq, SortBy[Keys[maxR], ToString]}];
Print["    samples: ", cnt];
chk["at every common sample point, for every chart and tier whose pointwise range contains the level, every stored majorant holds (all ratios < 1): one convention for all charts",
  AllTrue[Values[maxR], # < 1 &] && Length[Keys[cnt]] == Length[Keys[d8rng]]];
chk["non-vacuity: for every chart and tier the maximal THETA ratio at the common points exceeds 1/10", AllTrue[Keys[d8rng], Lookup[maxR, Key[Append[#, "theta"]], 0] > 1/10 &]];
Print["  node chart at the common points (3/32 <= L - 199 <= 31/48): ", Length[nodeRows], " samples, |w3| from ", nf[Min[nodeRows[[All, 4]]], 4], " to ", nf[Max[nodeRows[[All, 4]]], 4],
  ";  max |Delta_C|/DeltaBar ", nf[Max[nodeRows[[All, 5]]], 6], ", max |L - L0|/LBar ", nf[Max[nodeRows[[All, 6]]], 6]];
chk["node chart: |Delta_C| <= DeltaBar(|w3|) and |L - L0| <= LBar(|w3|) at the upper-sheet points shared with the corner charts", Length[nodeRows] > 0 &&
   Max[nodeRows[[All, 5]]] < 1 && Max[nodeRows[[All, 6]]] < 1 && Max[nodeRows[[All, 5]]] > 1/10];
ctrl["node chart: Delta_C against the model without + Q3 (lambda_C - (1 - w3)) violates DeltaBar at every one of the " <> ToString[Length[nodeRows]] <> " samples (min ratio " <>
   nf[Min[nodeRows[[All, 7]]], 4] <> ")", Min[nodeRows[[All, 7]]] > 1];
Module[{byC = GroupBy[ctrlRows, First -> Last]},
  Print["  wrong normalisations, min |theta| over the samples in range: ", N[Min /@ byC, 5]];
  ctrl["E2&E1 normalised with Q4 instead of Q2: |theta| > 1/3 at every sample of its range", Min[byC["E2E1/Q4"]] > 1/3];
  ctrl["E5&E6 normalised with Q4 Q5 instead of Q4 Q5^2: |theta| > 1 at every sample of its range", Min[byC["E5E6/Q4Q5"]] > 1];
  ctrl["E6&E7 normalised without Q6^3 (the scale of E5&E6): |theta| > 1 at every sample of its range", Min[byC["E6E7/noQ6^3"]] > 1]];
section["the band 203 -> 206 on the TRUE fibre (levels 203.5 .. 204.5; NOT a proof)"];
Do[Print["  t = ", b[[1]], "  L = ", StringPadRight[ToString[N[b[[2]], 6]], 8], " phi = ", StringPadRight[ToString[N[b[[3]], 3]], 5], ":  |theta_E5E6| = ", nf[b[[4]], 4],
   ",  |theta_E6E7| = ", nf[b[[5]], 4], ",  3 al' iota' = ", nf[Re[b[[6]]], 6], " + ", nf[Im[b[[6]]], 3], " i"], {b, bandRows}];
at204 = Select[bandRows, #[[2]] == 204 &];
chk["(sanity) at level 204: 3 al'(E5&E6) iota'(E6&E7) = -1/4 within 1/100 at every sample (LR8/a1 K7: the reciprocal defects of the A2 and A3 charts)",
  Length[at204] > 0 && AllTrue[at204, Abs[#[[6]] + 1/4] < 1/100 &]];
chk["(sanity) at level 204 the E6&E7 chart has |theta| >= 0.23645 (d3-a3's certified lower bound at o = -2) and the E5&E6 chart has |theta| > 1/10: both O(1), rate 0",
  Length[at204] > 0 && AllTrue[at204, #[[5]] >= 23645/100000 && #[[4]] > 1/10 &]];
(* the TRUE quintic arm in the band: densities by central differences in log lambda (h = 10^-12) *)
dens = {};
Do[setT[t0, 40, 1];
  Module[{lamc = p7crit[]["lambdaC"]},
   Do[Module[{lC = N[Exp[(L - 199) t0 + I 2/5], 60], hh = N[10^-12, 60], ap, fp, fm, d, sc, la2, la3, bSmall, bBig},
      ap = allAt[lC, Automatic, lamc]; la2 = Abs[ap["E5E6"]["lamEx"]]; la3 = Abs[ap["E6E7"]["lamEx"]];
      fp = armRoots[fibre[lC Exp[hh]]]["f"]; fm = armRoots[fibre[lC Exp[-hh]]]["f"];
      d = Table[Log[fp[[i]]/First[MinimalBy[fm, Abs[# - fp[[i]]] &]]]/(2 hh), {i, 5}];
      sc = N[(Exp[-(L - 203) t0/3] + Exp[-(206 - L) t0/3])/9, 10];
      (* the certified model tails at the TRUE model parameters: A2 top 1/(9(|lam|^{1/3} - 1)) (|lam| > 1), A3 bottom (2/9)|lam|^{1/3} for the small
         roots and (176/149)|lam| for the big root (|lam| <= 1/64; d3-a3 e67-c) -- the true arm is near both models at once in the band *)
      bSmall = 1/(9 (la2^(1/3) - 1)) + (2/9) la3^(1/3); bBig = (176/149) la3;
      AppendTo[dens, {t0, L, Abs[d[[1]]], Abs[d[[2]]], Max[Abs[d[[3 ;; 5]] - 1/3]], sc, N[Exp[-(206 - L) t0], 10], bSmall, bBig, la2, la3, Min[Abs[d[[3 ;; 5]] - 1/4]]}]],
    {L, {203 + 1/2, 203 + 3/4, 204, 204 + 1/4, 204 + 1/2}}]], {t0, d8tArgs}];
Do[Print["  t = ", d[[1]], "  L = ", N[d[[2]], 6], ":  |lamEx_E5E6| = ", sf[d[[10]]], ", |lamEx_E6E7| = ", sf[d[[11]]], ";  |dlog f1/dlog lambda| = ", sf[d[[3]]],
   ", |dlog f2/dlog lambda| = ", sf[d[[4]]], " (A3 big-root bound ", sf[d[[9]]], "), max_{i = 3,4,5} |dlog f_i/dlog lambda - 1/3| = ", sf[d[[5]]],
   " (A2-top + A3-bottom bound ", sf[d[[8]]], ";  orientation scale (1/9)(e^{-(L-203)t/3} + e^{-(206-L)t/3}) = ", sf[d[[6]]], ")"], {d, dens}];
chk["(sanity) in the band the TRUE quintic arm is in its tail regime: the small roots f3, f4, f5 have density 1/3 within twice the sum of the certified A2-top and A3-bottom model tail bounds at the true parameters; f2 (the A3 big root) density 0 within twice (176/149)|lamEx_E6E7|; f1 density below 10^-10",
  AllTrue[dens, #[[5]] <= 2 #[[8]] && #[[4]] <= 2 #[[9]] && #[[3]] <= 10^-10 && #[[10]] > 1 && #[[11]] <= 1/64 &]];
(* dev run 1: a control "deviation >= bound/10" failed at t = 12, 16 above 204: the model-tail bounds evaluated at the chart parameters from the
   roots are loose far from the chart's corner (there |theta_E5E6| ~ 10).  The scales that the band needs are the TROPICAL ones, in the true
   coordinates |lambda_p| = |Lambda/kappa_p|: two-sided test below (it contains a lower bound, so it cannot pass vacuously). *)
chk["(sanity) the TRUE small roots' density deviation from 1/3 equals the tropical scale (1/9)(e^{-(L-203)t/3} + e^{-(206-L)t/3}) within a factor 2 (both ways), and f2's density equals e^{-(206-L)t} within a factor 2 (both ways), at every band sample: the band rate is min((L - 203)/3, (206 - L)/3) for the triple",
  AllTrue[dens, 1/2 <= #[[5]]/#[[6]] <= 2 && 1/2 <= #[[4]]/#[[7]] <= 2 &]];
(* dev run 2: the control "with the slope 1/4 the small roots miss it by more than 10 scales" was not detected at t = 8, L = 203.5, where the
   scale (0.029) is not small against 1/12; a control must test what the check resolves: the RATES (the exponents of the scales). *)
ctrl["(sanity) the two-sided band test resolves the rates: with every rate raised by 1/3 (scales times e^{-t/3}) both ratios exceed 2 at every band sample",
  AllTrue[dens, #[[5]]/(#[[6]] Exp[-#[[1]]/3]) > 2 && #[[4]]/(#[[7]] Exp[-#[[1]]/3]) > 2 &]];
Print["  (information) min over the three small roots of |dlog f_i/dlog lambda - 1/4| (the A3 top slope): ", {#[[1]], N[#[[2]], 6], sf[#[[12]]]} & /@ dens];
Global`pkgPut[<|"t" -> d8tArgs, "maxRatios" -> maxR, "samples" -> cnt, "node" -> nodeRows, "band" -> bandRows, "densities" -> dens, "orbitDefects" -> orbitDefs,
   "note" -> "d3-asm d8asm-b.wls (NUM, not a proof): cross-chart ratios at common fibre points; band diagnostics"|>,
  d8my <> "data/d8asm-b-t" <> StringRiffle[ToString /@ d8tArgs, "-"] <> ".m"];
summaryExit[];
