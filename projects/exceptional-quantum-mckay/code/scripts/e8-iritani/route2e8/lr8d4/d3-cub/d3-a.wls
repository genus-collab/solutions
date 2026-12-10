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
(* d3-a.wls -- agent d3-cub (E8): the EXACT part of the local bounds at E2&E1, p1, p8 (identities of rational functions, exact
   modular arithmetic, exact orbit data; no floating-point number in a decision).  The E8 analogue of lem:E6Ilocal (a) for these charts,
   and the algebraic identities behind every majorant of d3charts.wl.  Port of E7 d3-a12/d3-a.wls (ba0ec1cb..).
   A0  corner data (LR8/a1/e8-corners.m 05571af1): levels, scales lambda = M_p lambda_C, |M_p| = delta^k, model critical values, c_p.
   A1  inputs: sha256 of every input; the orbits (closed, distinct, sizes, exponent vectors >= 0: the histogram majorant of sigma_i - 1
       is exact); the Levi structure (grade-0 parts, integer coefficients, Q3 in every monomial of R_i); the Levi form S_i = s_i + R_i
       against the orbit sum S_i(Q, w) at a random point modulo p = 2^61 - 1 (CONSISTENCY of the conventions used here with the identities
       PROVED by full expansion in LR8/a1 and the Stanage task levi-S3; not itself the proof).
   A2  the charts: E7's (d1) at E2&E1 with the root map G, (d2) at p1, the quadratic arm at p8; the arm polynomials and the walls; the
       theta formulas; the model facts (critical values, discriminants, which roots collide); the root lower bound used for Phi.
   A3  the split form, the Phi terms and N(gamma) for the 120 positive roots of E8; the A1 corner parts.
   A4  the identities behind the second-order majorants (first-order parts x^(1)); the logarithm and square-root inequalities.
   Controls: perturbed identities, a perturbed Levi term, a wrong scale and wrong first-order parts are detected. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Print["d3-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;
SeedRandom[81016];

(* ================= A0 ================= *)
section["A0  corner data"];
Module[{rowE = cornerRow["E2&E1"], rowP = cornerRow["p1"], row8 = cornerRow["p8"], ok, degM},
  Do[Print["  ", nm, ": level ", cornerRow[nm]["level"], ", kappa/kappaC ", cornerRow[nm]["kappaOverKappaC"], ", lambda* ", cornerRow[nm]["lambdaStar"],
    ", model ", cornerRow[nm]["model"], ", corner arm ", cornerRow[nm]["cornerArm"], ", c ", cornerRow[nm]["c"], ", own rate ", cornerRow[nm]["ownRate"]],
   {nm, {"E2&E1", "p1", "p8"}}];
  ok = rowE["kappaOverKappaC"] === 1/Qv[2] && rowP["kappaOverKappaC"] === 1/(Qv[1]^2 Qv[2]) && row8["kappaOverKappaC"] === 1/Qv[8] &&
    {rowE["level"], rowP["level"], row8["level"]} === {200, 204, 202} && cornerRow["C-"]["level"] === 199 && cornerRow["C+"]["level"] === 199 &&
    rowE["lambdaStar"] === -1/4 && rowP["lambdaStar"] === 4/27 && row8["lambdaStar"] === -1/4 &&
    {rowE["model"], rowP["model"], row8["model"]} === {"A1", "A2", "A1"} &&
    {rowE["cornerArm"], rowP["cornerArm"], row8["cornerArm"]} === {"e2 = e3", "e1 = e2", "g1 = g2"};
  chk["A0: lambda = Lambda/kappa_p = M_p lambda_C with M_p = Q2, Q1^2 Q2, Q8; levels 200, 204, 202 over L_C = 199; lambda* = -1/4, 4/27, -1/4; models A1, A2, A1; corner arms e2 = e3, e1 = e2, g1 = g2 (LR8/a1 corner table)", ok];
  degM[row_] := Exponent[(1/row["kappaOverKappaC"]) /. Qv[j_] :> dlt^ddE[[j]], dlt];
  chk["A0: k = level offset from C equals the delta-degree of M_p (dd = (2,1,1,2,1,1,1,3)): k = 1, 5, 3",
   {degM[rowE], degM[rowP], degM[row8]} === {1, 5, 3} && {rowE["level"], rowP["level"], row8["level"]} - 199 === {1, 5, 3}];
  chk["A0: the first corrections of the table: c = -Q1/2 - 2 Q2 (E2&E1), -3 Q1/2 (p1), -2 Q8 (p8); own rates 1, 2, 3",
   Expand[rowE["c"] - (-Qv[1]/2 - 2 Qv[2])] === 0 && Expand[rowP["c"] - (-3 Qv[1]/2)] === 0 && Expand[row8["c"] - (-2 Qv[8])] === 0 &&
    {rowE["ownRate"], rowP["ownRate"], row8["ownRate"]} === {1, 2, 3}];
  chk["A0: the Cartan matrix is E8 in the project labelling (chain 1-..-7, node 8 on 3), omega_3 = (10,20,30,24,18,12,6,15) in root coordinates",
   CartE == Table[Which[i == j, 2, MemberQ[{{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {3, 8}}, Sort[{i, j}]], -1, True, 0], {i, 8}, {j, 8}] &&
    fwE[[3]] == {10, 20, 30, 24, 18, 12, 6, 15} && AllTrue[Flatten[fwE], IntegerQ] && Length[posRootsE] == 120]];

(* ================= A1 ================= *)
section["A1  inputs, orbits, Levi structure and consistency"];
chk["A1: every input file has the recorded sha256 (group data, the eight Levi forms, the corner table, the C1 enclosure file of record)", inputShaOK];
Do[orbitOf[i], {i, 8}];
Module[{okS, okC, okD, okE, okTop},
  okS = Table[Length[orbitOf[i]] == orbitSizes[[i]], {i, 8}];
  okC = Table[Module[{O = orbitOf[i], S = Union[orbitOf[i]]},
     AllTrue[Range[8], Function[k, Union[O - Outer[Times, (O . CartE)[[All, k]], UnitVector[8, k]]] === S]]], {i, 8}];
  okD = Table[Length[Union[orbitOf[i]]] == orbitSizes[[i]], {i, 8}];
  okE = Table[AllTrue[Flatten[mExp[i]], NonNegative], {i, 8}];
  okTop = Table[Count[mExp[i], ConstantArray[0, 8]] == 1, {i, 8}];
  chk["A1 orbits: the eight BFS orbits have the sizes |W(E8)|/|W_stab| (2160, 69120, 483840, 241920, 60480, 6720, 240, 17280), distinct elements, and are closed under the eight simple reflections",
   And @@ Flatten[{okS, okC, okD}]];
  chk["A1 orbits: every exponent vector omega_i - omega is >= 0 and only omega_i itself gives 0; so sigma_i - 1 = sum over the other weights of Q^(omega_i - omega) with coefficient 1, and |sigma_i - 1| <= sum delta^((omega_i - omega).dd) exactly (the histogram majorant)",
   And @@ Flatten[{okE, okTop}]]];
Module[{O = orbitOf[3], Sp},
  Sp = Union[Drop[O, -1]];
  ctrl["A1 orbits: the omega_3 orbit with one weight removed is not closed under the reflections",
   ! AllTrue[Range[8], Function[k, Union[Drop[O, -1] - Outer[Times, (Drop[O, -1] . CartE)[[All, k]], UnitVector[8, k]]] === Sp]]]];
Module[{okInt = True, okQ = True, okQ3 = True, ok0},
  Do[Module[{cr = CoefficientRules[RW[[i]], majVars]},
    okInt = okInt && AllTrue[cr[[All, 2]], IntegerQ];
    okQ = okQ && AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &] && PolynomialQ[RW[[i]], majVars];
    okQ3 = okQ3 && AllTrue[cr[[All, 1]], #[[11]] >= 1 &]], {i, 8}];
  ok0 = Table[leviS0[i] === sOfI[[i]], {i, 8}];
  chk["A1 Levi structure: the grade-0 part of S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i", And @@ ok0];
  chk["A1 Levi structure: every R_i is a polynomial in (a1, a2, b4, b3, b2, b1, g, 1/w3, Q1..Q8) with integer coefficients and non-negative exponents", okInt && okQ];
  chk["A1 Levi structure: every monomial of every R_i contains Q3 (alpha_3-grade >= 1)", okQ3];
  Print["  monomials of R_1..R_8: ", Length[CoefficientRules[RW[[#]], majVars]] & /@ Range[8]]];
(* modular consistency at a random point: Q_k = gq^qe_k, w_j = gq^we_j modulo pp *)
Module[{pp = 2^61 - 1, gq = 3, qe, we, qv, wv, inv, e1, e2, e3, f1, f2, f3, f4, f5, g1, g2, esym, fsym, vals, leviMod, orbMod, okAll, bad},
  qe = RandomInteger[{1, 10^15}, 8]; we = RandomInteger[{1, 10^15}, 8];
  qv = PowerMod[gq, qe, pp]; wv = PowerMod[gq, we, pp];
  inv[x_] := PowerMod[x, -1, pp];
  e1 = wv[[1]]; e2 = Mod[qv[[1]] wv[[2]] inv[wv[[1]]], pp]; e3 = Mod[qv[[1]] qv[[2]] wv[[3]] inv[wv[[2]]], pp];
  f1 = wv[[7]]; f2 = Mod[qv[[7]] wv[[6]] inv[wv[[7]]], pp]; f3 = Mod[qv[[7]] qv[[6]] wv[[5]] inv[wv[[6]]], pp];
  f4 = Mod[qv[[7]] qv[[6]] qv[[5]] wv[[4]] inv[wv[[5]]], pp]; f5 = Mod[qv[[7]] qv[[6]] qv[[5]] qv[[4]] wv[[3]] inv[wv[[4]]], pp];
  g1 = wv[[8]]; g2 = Mod[qv[[8]] wv[[3]] inv[wv[[8]]], pp];
  esym[k_] := Mod[SymmetricPolynomial[k, {e1, e2, e3}], pp]; fsym[k_] := Mod[SymmetricPolynomial[k, {f1, f2, f3, f4, f5}], pp];
  (* values of (a1, a2, b4, b3, b2, b1, g, Ww, Q1..Q8): a1 = e_1(e), a2 = e_2(e)/Q1, b1 = e_1(f), b2 = e_2(f)/Q7, b3 = e_3(f)/(Q7^2 Q6),
     b4 = e_4(f)/(Q7^3 Q6^2 Q5), g = g1 + g2, Ww = 1/w3 (the Levi file's note) *)
  vals = Join[{esym[1], Mod[esym[2] inv[qv[[1]]], pp], Mod[fsym[4] inv[Mod[qv[[7]]^3 qv[[6]]^2 qv[[5]], pp]], pp],
     Mod[fsym[3] inv[Mod[qv[[7]]^2 qv[[6]], pp]], pp], Mod[fsym[2] inv[qv[[7]]], pp], fsym[1], Mod[g1 + g2, pp], inv[wv[[3]]]}, qv];
  leviMod[i_, extra_] := Module[{cr = CoefficientRules[RW[[i]] + extra, majVars], s0},
    s0 = (sOfI[[i]] /. {aS[1] -> vals[[1]], aS[2] -> vals[[2]], bS[4] -> vals[[3]], bS[3] -> vals[[4]], bS[2] -> vals[[5]], bS[1] -> vals[[6]],
        gS -> vals[[7]], W3 -> wv[[3]]});
    Mod[s0 + Total[Mod[#[[2]] Times @@ PowerMod[vals, #[[1]], pp], pp] & /@ cr], pp]];
  orbMod = Table[orbitSumMod[i, qe, we, gq, pp], {i, 8}];
  okAll = Table[leviMod[i, 0] === orbMod[[i]], {i, 8}];
  Print["  modular test (p = 2^61 - 1): S_i(Q, w) = (s_i + R_i)(arm variables) for i = 1..8: ", okAll];
  chk["A1 consistency: s_i + R_i, with a1 = e_1(e), a2 = e_2(e)/Q1, b_k = e_k(f)/N_k, g = g1 + g2, Ww = 1/w3, equals the orbit sum S_i(Q, w) at a random point modulo 2^61 - 1, i = 1..8 (the conventions of the PROVED identities; consistency, not the proof)",
   And @@ okAll];
  bad = leviMod[3, Qv[2] Qv[3] Ww^2];
  ctrl["A1 consistency: a perturbed Levi term (Q2 Q3/w3^2 added to R_3) is detected modulo p", bad =!= orbMod[[3]]]];

(* ================= A2 ================= *)
section["A2  the arm polynomials, the walls, the charts and the theta formulas"];
Module[{w = Array[ww, 8], e, f, gg, a1v, a2v, b, prodE, prodG},
  e = {w[[1]], Qv[1] w[[2]]/w[[1]], Qv[1] Qv[2] w[[3]]/w[[2]]};
  gg = {w[[8]], Qv[8] w[[3]]/w[[8]]};
  a1v = Total[e]; a2v = SymmetricPolynomial[2, e]/Qv[1];
  chk["A2: the cubic arm: prod (mu - e_j) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 (a1 = e1 + e2 + e3, a2 = e_2(e)/Q1); the quadratic arm: (mu - g1)(mu - g2) = mu^2 - g mu + Q8 w3",
   zeroQ[Expand[Times @@ (mu - e)] - (mu^3 - a1v mu^2 + Qv[1] a2v mu - Qv[1]^2 Qv[2] w[[3]])] && zeroQ[Expand[Times @@ (mu - gg)] - (mu^2 - Total[gg] mu + Qv[8] w[[3]])]];
  chk["A2: walls: e1/e2 = w^(Cart_1)/Q1, e2/e3 = w^(Cart_2)/Q2, g1/g2 = w^(Cart_8)/Q8, i.e. e^{<alpha_1, X'>}, e^{<alpha_2, X'>}, e^{<alpha_8, X'>} (w_j = e^{<omega_j, X' - X>}, Q_k = e^{-<alpha_k, X>}): a double root e2 = e3, e1 = e2 or g1 = g2 puts X' on a reflection wall",
   zeroQ[e[[1]]/e[[2]] - (Times @@ (w^CartE[[1]]))/Qv[1]] && zeroQ[e[[2]]/e[[3]] - (Times @@ (w^CartE[[2]]))/Qv[2]] && zeroQ[gg[[1]]/gg[[2]] - (Times @@ (w^CartE[[8]]))/Qv[8]]]];
Cc[v_] := v^3 - v^2 + al v - be;
beOfVB = vB^3 - vB^2 + al vB;                 (* C(vB) = 0 *)
chk["A2: with mu = a1 v the cubic arm is a1^3 C(v), C(v) = v^3 - v^2 + al v - be, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3",
  zeroQ[((a1 v)^3 - a1 (a1 v)^2 + Qv[1] a2 (a1 v) - Qv[1]^2 Qv[2] w3) - a1^3 Cc[v] /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
(* (d1) at E2&E1 *)
chk["(d1): C(v) = (v - vB)(v^2 - (1 - vB) v + be/vB) on the curve C(vB) = 0; the quadratic at v = (1 - vB) x is (1 - vB)^2 (x^2 - x - lamEx), lamEx = -be/(vB (1 - vB)^2)",
  zeroQ[(Cc[v] - (v - vB) (v^2 - (1 - vB) v + be/vB)) /. be -> beOfVB] && zeroQ[(((1 - vB) x)^2 - (1 - vB)^2 x + be/vB) - (1 - vB)^2 (x^2 - x + be/(vB (1 - vB)^2))]];
chk["(d1): lamEx = -be vB^3/(al vB - be)^2 on the curve (the form used, free of the factor 1 - vB)",
  zeroQ[(-be/(vB (1 - vB)^2) - (-be vB^3/(al vB - be)^2)) /. be -> beOfVB]];
chk["(d1): e2 = a1 (1 - vB) v, e3 = a1 (1 - vB)(1 - v) with v^2 - v = lamEx give e2 + e3 = a1 (1 - vB), e2 e3 = a1^2 be/vB, lamEx = -e2 e3/(e2 + e3)^2, e2/e3 = v/(1 - v)",
  zeroQ[(a1 (1 - vB) v + a1 (1 - vB) (1 - v)) - a1 (1 - vB)] && zeroQ[Expand[(a1 (1 - vB) v) (a1 (1 - vB) (1 - v)) - a1^2 be/vB] /. v^2 -> v + (-be/(vB (1 - vB)^2))] &&
   zeroQ[(-(a1 (1 - vB) v) (a1 (1 - vB) (1 - v))/(a1 (1 - vB))^2) - (v^2 - v)]];
chk["(e) E2&E1: lamEx/lambda = (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2 for lambda = Q2 lC, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3 (theta = log(-w3/lC) + log a1 - 2 log a2 + log vB - 2 log(1 - be/(al vB)))",
  zeroQ[((-be vB^3/(al vB - be)^2)/(Qv[2] lC) - (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
ctrl["(e) E2&E1: with lambda = Q1 lC (a wrong scale) the theta identity fails",
  ! zeroQ[((-be vB^3/(al vB - be)^2)/(Qv[1] lC) - (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
Gm[v_] := 1 - al/v + be/v^2;
chk["(d1) root map: C(v) = v^2 (v - G(v)) with G(v) = 1 - al/v + be/v^2, and C'(v) = 2 v (v - G(v)) + v^2 (1 - G'(v)); so at a root C'(vB) = vB^2 (1 - G'(vB)) != 0 when |G'| < 1 (vB simple)",
  zeroQ[Cc[v] - v^2 (v - Gm[v])] && zeroQ[D[Cc[v], v] - (2 v (v - Gm[v]) + v^2 (1 - D[Gm[v], v]))]];
chk["(d1) root map: at a fixed point vB = G(vB): vB - 1 + al = G(vB) - 1 + al = al (vB - 1)/vB + be/vB^2 (the second-order bound of log vB)",
  zeroQ[(Gm[vB] - 1 + al) - (al (vB - 1)/vB + be/vB^2)]];
ctrl["(d1) root map: the same identity with be/vB (in place of be/vB^2) fails", ! zeroQ[(Gm[vB] - 1 + al) - (al (vB - 1)/vB + be/vB)]];
chk["(d1) root map bounds: for |v - 1| <= 1/10, |G(v) - 1| <= (10/9)|al| + (100/81)|be| <= (100/81)(|al| + |be|) and |G'(v)| = |al/v^2 - 2 be/v^3| <= (100/81)|al| + 2 (1000/729)|be|",
  zeroQ[D[Gm[v], v] - (al/v^2 - 2 be/v^3)] && 1/(9/10) == 10/9 && 1/(9/10)^2 == 100/81 && 1/(9/10)^3 == 1000/729 && 10/9 <= 100/81];
(* (d2) at p1 *)
sub2 = {al -> (1 - sS^2)/3, cC -> (1 - sS)/3};
chk["(d2): C(s v + c) = s^3 (v^3 - v^2 + lamEx), s^2 = 1 - 3 al, c = (1 - s)/3, lamEx = (c^2 (1 - 2c) - be)/s^3 (c^3 - c^2 + al c = c^2 (1 - 2c))",
  zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^2 (1 - 2 cC) - be)/sS^3)) /. sub2]];
chk["(d2): c = al/(1 + s) and c (2 - 3c) = al (so c = al/2 + 3c^2/2)", zeroQ[(cC - al/(1 + sS)) /. sub2] && zeroQ[(cC (2 - 3 cC) - al) /. sub2]];
chk["(e) p1: lamEx/lambda = ((-w3/lC) + c^2 (1 - 2c) a1^3/lambda)/(a1 s)^3 for lambda = Q1^2 Q2 lC (theta = log(-w3/lC + c^2 (1 - 2c) a1^3/lambda) - 3 log(a1 s))",
  zeroQ[((cC^2 (1 - 2 cC) - be)/sS^3/lam - ((-w3/lC) + cC^2 (1 - 2 cC) a1^3/lam)/(a1 sS)^3) /. be -> Qv[1]^2 Qv[2] w3/a1^3 /. lam -> Qv[1]^2 Qv[2] lC]];
ctrl["(e) p1: with lambda = Q1 Q2 lC (the E7-type scale with one Q1, wrong for E8's p1 at level 204) the identity fails",
  ! zeroQ[((cC^2 (1 - 2 cC) - be)/sS^3/lam - ((-w3/lC) + cC^2 (1 - 2 cC) a1^3/lam)/(a1 sS)^3) /. be -> Qv[1]^2 Qv[2] w3/a1^3 /. lam -> Qv[1] Qv[2] lC]];
chk["(e) p1: (a1 s)^2 = a1^2 - 3 Q1 a2 (so -3 log(a1 s) = -(3/2) log(1 + W), W = a1^2 - 3 Q1 a2 - 1, principal branches near 1)",
  zeroQ[((a1 sS)^2 - (a1^2 - 3 Qv[1] a2)) /. sS -> Sqrt[1 - 3 Qv[1] a2/a1^2]]];
chk["(d2): e_i/e_j = (s v_i + c)/(s v_j + c) = (v_i/v_j)(1 + c/(s v_i))/(1 + c/(s v_j))", zeroQ[(sS vi + cC)/(sS vj + cC) - (vi/vj) (1 + cC/(sS vi))/(1 + cC/(sS vj))]];
ctrl["(d2): c = (1 + s)/3 does not give s^3 (v^3 - v^2 + .)", ! zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^2 (1 - 2 cC) - be)/sS^3)) /. {al -> (1 - sS^2)/3, cC -> (1 + sS)/3}]];
(* p8 *)
chk["p8: v = g1/g satisfies v^2 - v = -g1 g2/(g1 + g2)^2 = -Q8 w3/g^2 (g1 g2 = Q8 w3), g1/g2 = v/(1 - v); lamEx/lambda = (-w3/lC) g^-2 for lambda = Q8 lC",
  zeroQ[((g1/(g1 + g2))^2 - g1/(g1 + g2)) + g1 g2/(g1 + g2)^2] && zeroQ[(-Qv[8] w3/gg^2 /. w3 -> g1 g2/Qv[8] /. gg -> g1 + g2) + g1 g2/(g1 + g2)^2] &&
   zeroQ[(-Qv[8] w3/gg^2)/(Qv[8] lC) - (-w3/lC) gg^-2] && zeroQ[(g1/(g1 + g2))/(1 - g1/(g1 + g2)) - g1/g2]];
(* the models: critical values and which roots collide *)
chk["A1 model v^2 - v = lam: discriminant 1 + 4 lam; double root only at lam = -1/4, v = 1/2 (so e2 = e3 iff lamEx = -1/4 in (d1), g1 = g2 iff lamEx = -1/4 at p8)",
  Expand[Discriminant[v^2 - v - lam, v] - (1 + 4 lam)] === 0 && Expand[(v^2 - v + 1/4) - (v - 1/2)^2] === 0];
chk["A2 model v^3 - v^2 + lam: discriminant -lam (27 lam - 4); at lam = 4/27 it is (v - 2/3)^2 (v + 1/3), at lam = 0 it is v^2 (v - 1)",
  Expand[Discriminant[v^3 - v^2 + lam, v] + lam (27 lam - 4)] === 0 && Expand[(v^3 - v^2 + 4/27) - (v - 2/3)^2 (v + 1/3)] === 0 && Expand[(v^3 - v^2) - v^2 (v - 1)] === 0];
chk["A2: at lam = 4/27 the double root 2/3 has the larger modulus: with e = a1 (s v + c), |2s/3 + c| >= 2|s|/3 - |c| > |s|/3 + |c| >= |-s/3 + c| when |s| > 6 |c| (sa = |s|, cc = |c|)",
  Simplify[(2 sa/3 - cc) - (sa/3 + cc) > 0, sa > 6 cc && cc >= 0] === True];
ctrl["A2 model: lam = -4/27 is not a critical value (the discriminant is non-zero there)", (Discriminant[v^3 - v^2 + lam, v] /. lam -> -4/27) != 0];
chk["A2 model: for 0 < lam < 4/27 the three roots are real and v1 in (2/3, 1), v2 in (0, 2/3), v3 in (-1/3, 0): P = v^3 - v^2 + lam has P(-1/3) = P(2/3) = lam - 4/27 < 0 and P(0) = P(1) = lam > 0 (signs for all such lam), and the discriminant lam (4 - 27 lam) > 0 there; at lam = 4/27 the merging pair is v1, v2 (at 2/3) and v3 = -1/3",
  Module[{P = v^3 - v^2 + lam}, Expand[(P /. v -> -1/3) - (lam - 4/27)] === 0 && Expand[(P /. v -> 2/3) - (lam - 4/27)] === 0 &&
     Expand[(P /. v -> 0) - lam] === 0 && Expand[(P /. v -> 1) - lam] === 0] &&
   Reduce[-lam (27 lam - 4) <= 0 && 0 < lam < 4/27, lam] === False];
(* the root lower bound: every root of v^3 - v^2 + lamEx has |v| >= rs(L), rs^2 (1 + rs) = L = |lamEx|, and 1/rs(L) <= L^(-1/2) + 1/2 *)
Module[{xs, r0, num},
  r0 = xs/(1 + xs/2);
  num = Together[(1 + xs/2)^2 - (1 + r0)];
  chk["root bound: with r0 = sqrt(L)/(1 + sqrt(L)/2) (x = sqrt L > 0): (1 + x/2)^2 - (1 + r0) = x^2 (6 + x)/(8 (1 + x/2)) > 0, hence r0^2 (1 + r0) <= L, rs(L) >= r0, 1/rs(L) <= L^(-1/2) + 1/2",
   zeroQ[num - xs^2 (6 + xs)/(8 (1 + xs/2))] && zeroQ[(1/r0) - (1/xs + 1/2)] && zeroQ[r0^2 (1 + r0) - xs^2 (1 + r0)/(1 + xs/2)^2]]];
chk["root bound: |lamEx| = |v|^2 |1 - v| <= |v|^2 (1 + |v|) for a root v (since lamEx = v^2 - v^3 = v^2 (1 - v)) and r -> r^2 (1 + r) is increasing on r >= 0",
  zeroQ[(v^2 - v^3) - v^2 (1 - v)] && Simplify[D[r^2 (1 + r), r] > 0, r > 0]];

(* ================= A3 ================= *)
section["A3  the split form, the Phi terms, N(gamma) (120 positive roots of E8)"];
pairC[c1_, c2_] := c1 . CartE . c2;
u8[k_] := UnitVector[8, k];
a12[g_] := pairC[g, (2 u8[1] + u8[2])/3]; b12[g_] := pairC[g, (u8[1] + 2 u8[2])/3]; c8[g_] := pairC[g, u8[8]]/2;
chk["A3: the A2 Levi part of a root gamma on the arm {2,1}: gamma = a12 alpha_1 + b12 alpha_2 + (orthogonal), a12 = <gamma, (2 alpha_1 + alpha_2)/3>, b12 = <gamma, (alpha_1 + 2 alpha_2)/3>; (a12, b12) = (1, 0), (0, 1) for alpha_1, alpha_2, (-1/3, -2/3) for alpha_3, (0, 0) for alpha_4..alpha_8; c8(alpha_8) = 1",
  {a12[u8[1]], b12[u8[1]]} === {1, 0} && {a12[u8[2]], b12[u8[2]]} === {0, 1} && {a12[u8[3]], b12[u8[3]]} === {-1/3, -2/3} &&
   AllTrue[Range[4, 8], {a12[u8[#]], b12[u8[#]]} === {0, 0} &] && c8[u8[8]] === 1 &&
   AllTrue[posRootsE, Function[g, Module[{r = g - a12[g] u8[1] - b12[g] u8[2]}, pairC[r, u8[1]] == 0 && pairC[r, u8[2]] == 0]]]];
chk["A3: e1/e2 = (v1/v2) (1 + c/(s v1))/(1 + c/(s v2)) and e2/e3 = (v2/v3) (1 + c/(s v2))/(1 + c/(s v3)) for e_i = a1 (s v_i + c)",
  zeroQ[(aa1 (sS vv[1] + cC))/(aa1 (sS vv[2] + cC)) - (vv[1]/vv[2]) (1 + cC/(sS vv[1]))/(1 + cC/(sS vv[2]))] &&
   zeroQ[(aa1 (sS vv[2] + cC))/(aa1 (sS vv[3] + cC)) - (vv[2]/vv[3]) (1 + cC/(sS vv[2]))/(1 + cC/(sS vv[3]))]];
Module[{Ns = Table[{g, (Abs[a12[g]] + Abs[b12[g] - a12[g]] + Abs[b12[g]])/2}, {g, posRootsE}], Nof},
  Nof[g_] := (Abs[a12[g]] + Abs[b12[g] - a12[g]] + Abs[b12[g]])/2;
  Print["  N(gamma) over the 120 positive roots: values ", Union[Ns[[All, 2]]], " (counts ", Tally[Ns[[All, 2]]], ");  N(alpha_1) = ", Nof[u8[1]], ", N(alpha_2) = ", Nof[u8[2]]];
  chk["A3: Phi_gamma = a12 phi1 + (b12 - a12) phi2 - b12 phi3, so |Phi_gamma| <= N(gamma) PhiBar with N = (|a12| + |b12 - a12| + |b12|)/2 and PhiBar = 2 Ups(xPhi); N(alpha_1) = N(alpha_2) = 1; N <= 1 on all 120 positive roots",
   Expand[A12 (p1 - p2) + B12 (p2 - p3) - (A12 p1 + (B12 - A12) p2 - B12 p3)] === 0 && Max[Ns[[All, 2]]] <= 1 && Nof[u8[1]] == 1 && Nof[u8[2]] == 1 &&
    Length[posRootsE] == 120]];
chk["A3: the A1 corner part at E2&E1: a12 log(e1/e2) + b12 log(e2/e3) = (b12 - a12/2) log(e2/e3) + (3 a12/2) log e1 - (a12/2) log(e1 e2 e3) (anti-invariant part under e2 <-> e3: (b12 - a12/2) log(v/(1 - v)))",
  Expand[(A12 (l1 - l2) + B12 (l2 - l3)) - ((B12 - A12/2) (l2 - l3) + (3 A12/2) l1 - (A12/2) (l1 + l2 + l3))] === 0];

(* ================= A4 ================= *)
section["A4  the first-order parts and the identities behind the second-order majorants"];
chk["A4 E2&E1: -be/(al vB) - Q1 lambda = Q1 Q2 lC ((-w3/lC)/(a1 a2 vB) - 1) for lambda = Q2 lC (|Q1 Q2 lC| = delta^3 y/delta = delta^2 y)",
  zeroQ[((-be/(al vB)) - Qv[1] Qv[2] lC) - Qv[1] Qv[2] lC ((-w3/lC)/(a1 a2 vB) - 1) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
chk["A4 E2&E1: (1 + x)/((1 + a)(1 + b)(1 + c)) - 1 = (x - a - b - c - ab - ac - bc - abc)/((1 + a)(1 + b)(1 + c)) (the bound of (-w3/lC)/(a1 a2 vB) - 1)",
  zeroQ[(1 + xq)/((1 + aq) (1 + bq) (1 + cq)) - 1 - (xq - aq - bq - cq - aq bq - aq cq - bq cq - aq bq cq)/((1 + aq) (1 + bq) (1 + cq))]];
chk["A4 E2&E1: al - Q1 = Q1 (a2 - a1^2)/a1^2 and a2 - a1^2 = (a2 - 1) - (2 (a1 - 1) + (a1 - 1)^2)", zeroQ[(Qv[1] a2/a1^2 - Qv[1]) - Qv[1] (a2 - a1^2)/a1^2] &&
  zeroQ[(a2 - a1^2) - ((a2 - 1) - (2 (a1 - 1) + (a1 - 1)^2))]];
chk["A4 E2&E1: x1 = -w3/lC - 1 = -(sigma_3 - R_3)/lC, so x1 - (-1/lC) = -(sigma_3 - 1 - R_3)/lC, and -1/lC = -Q2/lambda (lambda = Q2 lC)",
  zeroQ[((-w3/lC - 1) - (-(sig3 - R3)/lC)) /. w3 -> sig3 - lC - R3] && zeroQ[(-1/lC) - (-Qv[2]/lam) /. lam -> Qv[2] lC]];
chk["A4 p1: with a1 = 1 + Q1 + z: W = a1^2 - 3 Q1 a2 - 1 = -Q1 + 2 z + (Q1 + z)^2 - 3 Q1 (a2 - 1)",
  Expand[((1 + Qv[1] + z)^2 - 3 Qv[1] a2 - 1) - (-Qv[1] + 2 z + (Qv[1] + z)^2 - 3 Qv[1] (a2 - 1))] === 0];
chk["A4 p1: with c = Q1/2 + eta and F = (1 - 2c) a1^3: c^2 (1 - 2c) a1^3 - Q1^2/4 = (Q1^2/4)(F - 1) + (Q1 eta + eta^2) F; and c - Q1/2 = (al - Q1)/2 + (3/2) c^2 when c (2 - 3c) = al",
  Expand[((Qv[1]/2 + eta)^2 (1 - 2 (Qv[1]/2 + eta)) a1^3 - Qv[1]^2/4) - ((Qv[1]^2/4) ((1 - 2 (Qv[1]/2 + eta)) a1^3 - 1) + (Qv[1] eta + eta^2) (1 - 2 (Qv[1]/2 + eta)) a1^3)] === 0 &&
   zeroQ[(cC - Qv[1]/2) - ((cC (2 - 3 cC) - Qv[1])/2 + (3/2) cC^2)]];
chk["A4 p1: (1 + 2C)(1 + e)^3 - 1 = 2C + (1 + 2C)(3 e + 3 e^2 + e^3) (the bound of |F - 1|)", Expand[((1 + 2 CC) (1 + ee)^3 - 1) - (2 CC + (1 + 2 CC) (3 ee + 3 ee^2 + ee^3))] === 0];
chk["A4 p1: X^(1) = Q1^2/(4 lambda): the leading part of c^2 (1 - 2c) a1^3/lambda (c = al/2 + O(al^2), al = Q1 + O(Q1 delta))",
  Normal[Series[((cC^2 (1 - 2 cC)) /. cC -> (1 - Sqrt[1 - 3 alx])/3), {alx, 0, 2}]] === alx^2/4];
chk["A4 p8: x1 = -w3/lC - 1 -> -1/lC = -Q8/lambda (lambda = Q8 lC); g - 1 -> Q8 (the Q8 term of sigma_8; S8' bounds |sigma_8 - 1 - Q8|)", zeroQ[(-1/lC) - (-Qv[8]/lam) /. lam -> Qv[8] lC]];
(* the leading forms at the model critical value against the first corrections c_p of the table (certified in C1, c1-cub (iv)) *)
Module[{lead = <|"E2&E1" -> -(2 Qv[1] lam + 2 Qv[2] + Qv[2]/lam), "p1" -> (3/2) Qv[1] + Qv[1]^2/(4 lam), "p8" -> -Qv[8] (2 + 1/lam)|>, ok = True, fo},
  Do[fo = Expand[Normal[Series[((lead[nm] /. lam -> cornerRow[nm]["lambdaStar"]) + cornerRow[nm]["c"]) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, cornerRow[nm]["ownRate"]}]]];
   Print["  ", nm, ": thetaLead(lambda*) + c_p = ", InputForm[Expand[(lead[nm] /. lam -> cornerRow[nm]["lambdaStar"]) + cornerRow[nm]["c"]]], ";  to the own order ", fo];
   ok = ok && fo === 0, {nm, {"E2&E1", "p1", "p8"}}];
  chk["A4: the leading forms thetaLead used here satisfy thetaLead(lambda*) = -c_p to the own order (c_p of the corner table, certified by C1 c1-cub (iv))", ok];
  ctrl["A4: a wrong leading form at E2&E1 (2 Q2 -> Q2) is detected against c_p",
   Expand[Normal[Series[((-(2 Qv[1] lam + Qv[2] + Qv[2]/lam)) /. lam -> -1/4) + cornerRow["E2&E1"]["c"] /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, 1}]]] =!= 0]];
(* the logarithm inequalities (hand proofs in REPORT section 3; here the exact series identities) *)
chk["A4: log(1 + z) - z = sum_{n >= 2} (-1)^(n+1) z^n/n (so |log(1 + z) - z| <= |z|^2/(2(1 - |z|)), |log(1 + z)| <= |z|/(1 - |z|) for |z| < 1)",
  Normal[Series[Log[1 + z] - z, {z, 0, 8}]] === Sum[(-1)^(n + 1) z^n/n, {n, 2, 8}]];
chk["A4: sqrt(1 - z) = 1 - sum_{k >= 1} c_k z^k with c_k > 0 (k = 1..30), hence Re sqrt(1 - z) >= sqrt(1 - |z|) >= 1 - |z| for |z| < 1",
  AllTrue[CoefficientList[Normal[Series[Sqrt[1 - z], {z, 0, 30}]], z][[2 ;;]], # < 0 &] &&
   AllTrue[Range[1, 30], (Binomial[1/2, #] (-1)^# < 0) &]];
summaryExit[];
