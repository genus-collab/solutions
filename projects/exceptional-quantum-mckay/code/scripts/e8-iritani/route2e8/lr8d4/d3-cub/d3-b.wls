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
(* d3-b.wls [search] -- agent d3-cub (E8 stage D part 1, workflow lr8d4): CERTIFIED local bounds at the corners E2&E1, p1, p8, for all
   t >= tD = 8, the E8 analogue of lem:E6Ilocal (b) (the part used by these charts), (c) and lem:E6IL.  Port of E7 d3-a12/d3-b.wls
   (74f4db2f..) with the E8 data, two tiers and certified collision statements.
   Every inequality that is claimed is decided in exact rational arithmetic (evUp/evLo of d3lib.wl: exact substitution of rational
   bounds, outward rounding); no floating-point number enters a decision.

   TIERS.  Tier S: the E6/E7 thresholds (Theta <= 1/3 as the t-independent bound; all validity conditions as below).  Tier X (E2&E1 and
   p8 only): the same validity conditions with the t-independent bound Theta <= 1 in place of 1/3 (p1: the Phi bound uses Theta <= 1/3,
   and the binding condition at its lower end is xPhi <= 1/2, so its Tier X would equal Tier S).
   B0  constants: eB = 1832/10^5 >= e^{-4}, eBlo = 18315/10^6 <= e^{-4}, K6 >= e^{1/6}, e^{1/2} <= 33/20; the y-enclosures.
   B1  inputs and majorants: sha256; structure of the Levi form; the histogram majorants of sigma_i - 1; the tidied majorants dominate
       the raw ones for delta <= eB^2; first-order parts.
   B2  the monotone grammar (d3lib.wl) of every bound function and validity quantity on the widened range of its chart and tier: proves
       that each is non-increasing in t at fixed offset, non-decreasing in delta at fixed y, and monotone in y term by term.
   B3  the boxes: each widened range is covered by boxes [s1, s2] of width 1/64 (and a last box [sTop, oo) for p1, p8); on every box all
       validity conditions and the Theta bound of the tier are certified at t = 8 (hence for all t >= 8 by B2).  Controls: each finite end
       moved past the certified one by 1/64 fails (certified LOWER bound of the majorant at that point, t = 8, above its threshold).
   B4  the leading form (first correction): theta = thetaLead + O2 with |O2| <= Theta2, Theta2 of second order (exact series check),
       thetaLead(lambdaStar) = -c_p to first order (exact; c_p from LR8/a1, certified in C1).  Controls: wrong first-order parts make
       Theta2 of lower order; a wrong c_p leaves a first-order term; CERTIFIED: a majorant term dropped is refuted at a point.
   B6  the upper sheet: the base map for |w3| >= e^{-t/2}/4, uniqueness of the node root there (on every box via uniq <= 1).
   F1  the colliding pairs along the ranges (C1 review carry-over: v-ver F1, v-att F4), and the link with the C1 fixed points (the C1 file
       of record e8-enclosures-t5.m 6afcd0bb, entries 4', 2', 3' with sources a6d4df1e, c4b69da7, 66daf3b8).
   B5  Cauchy bounds, the t-independent bounds, and the data files data/local-<corner>.m (written LAST, status CERTIFIED-LOCAL only if
       every check and control of the run has passed).
   With the argument "search" the script only searches the range ends (on the 1/64 grid) for both tiers and prints them. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Global`pkgGet[myDir <> "d3charts.wl"];
searchMode = Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "search";
Print["d3-b.wls  ", DateString[], If[searchMode, "   SEARCH MODE (no certification, no data files)", ""]];

tD = 8; eB = 1832/10^5; eBlo = 18315/10^6; mcap = 12; dBt = eB^2; hBox = 1/64;
(* the certified ranges (widened ranges R~ of the pointwise bounds; found by the search mode, fixed here) *)
rangeW = <|"S" -> <|"E2&E1" -> {-13/16, 7/4}, "p1" -> {-253/64, Infinity}, "p8" -> {-45/16, Infinity}|>,
   "X" -> <|"E2&E1" -> {-57/64, 119/64}, "p8" -> {-185/64, Infinity}|>|>;
thetaThr = <|"S" -> 1/3, "X" -> 1|>;
sTop = <|"p1" -> 0, "p8" -> -1|>;
tierNames = <|"S" -> "Tier S (Theta <= 1/3)", "X" -> "Tier X (Theta <= 1)"|>;

(* ================= B0 ================= *)
section["B0  constants"];
chk["eB = 1832/10^5 >= e^{-4} = e^{-tD/2} (eB times a lower bound of e^4 is >= 1)", eB expBounds[4][[1]] >= 1];
ctrl["eB' = 1830/10^5 is not >= e^{-4}", ! (1830/10^5 expBounds[4][[1]] >= 1)];
chk["eBlo = 18315/10^6 <= e^{-4} (eBlo times an upper bound of e^4 is <= 1)", eBlo expBounds[4][[2]] <= 1];
chk["K6 = 11814/10000 >= e^{1/6}", K6 >= expBounds[1/6][[2]]];
ctrl["1181/1000 is not >= e^{1/6}", ! (1181/1000 >= expBounds[1/6][[1]])];
chk["33/20 >= e^{1/2} (the Cauchy discs: y e^{+-1/2})", 33/20 >= expBounds[1/2][[2]]];
Module[{ok = True, b},
  Do[b = yBox[s, tD]; ok = ok && b[[1]] <= b[[2]] && (b[[2]] - b[[1]]) <= 10^-25 b[[2]] &&
      Element[Sqrt[b[[1]]], Rationals] && Element[Sqrt[b[[2]]], Rationals], {s, {-253/64, -45/16, -13/16, 0, 7/4, 2}}];
  chk["y-enclosures: ylo <= e^{8 s} <= yhi with relative width <= 1e-25, both squares of rationals (sample offsets)", ok]];
Module[{b = expBounds[8 (-13/16)], yb = yBox[-13/16, tD]},
  chk["y-enclosure consistency: yBox[s] contains the direct enclosure of e^{8 s} (s = -13/16)", yb[[1]] <= b[[1]] && b[[2]] <= yb[[2]]]];

(* ================= B1 ================= *)
section["B1  inputs and majorants"];
chk["inputs: every input file has the recorded sha256 (group data, Levi forms 1..8, corner table, C1 enclosure file of record)", inputShaOK];
Do[orbitOf[i], {i, 8}];
buildBase[mcap, dBt];
Module[{okInt = True, okQ = True, okQ3 = True, cr},
  Do[cr = CoefficientRules[RW[[i]], majVars];
    okInt = okInt && AllTrue[cr[[All, 2]], IntegerQ];
    okQ = okQ && AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &] && PolynomialQ[RW[[i]], majVars];
    okQ3 = okQ3 && AllTrue[cr[[All, 1]], #[[11]] >= 1 &], {i, 8}];
  chk["H1 structure: every R_i is a polynomial in (a1, a2, b4, b3, b2, b1, g, 1/w3, Q1..Q8) with integer coefficients and non-negative exponents", okInt && okQ];
  chk["H1 structure: every monomial of every R_i contains Q3 (alpha_3-grade >= 1)", okQ3]];
chk["sigma_i - 1: every exponent vector omega_i - omega >= 0, the top weight once (coefficients 1, distinct monomials): the histogram majorants are exact",
  AllTrue[Range[8], AllTrue[Flatten[mExp[#]], NonNegative] && Count[mExp[#], ConstantArray[0, 8]] == 1 && Length[Union[mExp[#]]] == orbitSizes[[#]] &]];
(* tidying dominance: for every raw term K dl^a YY^n, its image K dB^(a - min(a, mcap)) at (min(a, mcap), n), summed, is <= the tidied coefficient *)
tidyDom[raw_, tid_] := Module[{cr = If[Expand[raw] === 0, {}, CoefficientRules[Expand[raw], {dl, YY}]], crt, need},
   crt = Association[If[Expand[tid] === 0, {}, Rule @@@ CoefficientRules[Expand[tid], {dl, YY}]]];
   need = Merge[Map[{Min[#[[1, 1]], mcap], #[[1, 2]]} -> #[[2]] dBt^(#[[1, 1]] - Min[#[[1, 1]], mcap]) &, cr], Total];
   AllTrue[Keys[need], KeyExistsQ[crt, #] && need[#] <= crt[#] &] && AllTrue[Values[crt], # >= 0 &]];
chk["tidied majorants dominate the raw ones for 0 < delta <= eB^2 (S_j, M_j, lip_j, S3, M3, S1', S2', S8')",
  AllTrue[Range[7], tidyDom[rawM["S"][[#]], SjM[[#]]] && tidyDom[rawM["M"][[#]], MjM[[#]]] && tidyDom[rawM["L"][[#]], LjM[[#]]] &] &&
   tidyDom[rawM["S3"], S3M] && tidyDom[rawM["M3"], M3M] && tidyDom[rawM["S1p"], S1pM] && tidyDom[rawM["S2p"], S2pM] && tidyDom[rawM["S8p"], S8pM]];
ctrl["a tidied majorant with its dl^12 coefficient lowered by 1% does not dominate (S3)",
  ! tidyDom[rawM["S3"], S3M - (1/100) Coefficient[S3M, dl, 12] dl^12]];
Print["  delta-orders (raw): S_j ", dlOrder /@ rawM["S"], ", S3 ", dlOrder[rawM["S3"]], ", S1' ", dlOrder[rawM["S1p"]], ", S2' ", dlOrder[rawM["S2p"]],
  ", S8' ", dlOrder[rawM["S8p"]], ";  M_j at Y = 0: ", dlOrder[# /. YY -> 0] & /@ rawM["M"], ", M3 at Y = 0: ", dlOrder[rawM["M3"] /. YY -> 0]];
chk["first-order parts: sigma_1 - 1 - Q1 has delta-order >= 3, sigma_2 - 1 - Q2 >= 2, sigma_8 - 1 - Q8 >= 4 (exact; the orders of |Q1|, |Q2|, |Q8| are 2, 1, 3)",
  dlOrder[rawM["S1p"]] >= 3 && dlOrder[rawM["S2p"]] >= 2 && dlOrder[rawM["S8p"]] >= 4];

(* ================= charts ================= *)
mkCharts[] := Module[{c = <|"E2&E1" -> chartE2E1[], "p1" -> chartP1[], "p8" -> chartP8[]|>},
   (* F1 conditions (colliding pairs), added to the validity lists:
      E2&E1: at a collision e2 = e3 = a1 (1 - vB)/2, so |e2|/|e1| = |1 - vB|/(2 |vB|) <= (1 + e1) tau/(2 (1 - e1)(1 - tau)) =: pairSmall <= 1/2;
      p1:    at lamEx = 4/27 the double root v = 2/3 and the simple root -1/3: |2 sA/3 + c| > |-sA/3 + c| iff |sA| > 6|c| <= 6 C/(1 - 3A) =: pairLarge <= 1/2. *)
   Module[{ch = c["E2&E1"]}, ch["valid"]["pairSmall"] = {(1/2) (1 + ch["aux"]["e1"]) ch["aux"]["tau"] Inv1m[ch["aux"]["e1"]] Inv1m[ch["aux"]["tau"]], 1/2}; c["E2&E1"] = ch];
   Module[{ch = c["p1"]}, ch["valid"]["pairLarge"] = {6 ch["aux"]["C"] Inv1m[3 ch["aux"]["A"]], 1/2}; c["p1"] = ch];
   c];
chs0 = mkCharts[];
(* the chart of a tier: the same validity list, the Theta threshold of the tier *)
chartOf[tier_, nm_] := Module[{ch = chs0[nm]}, ch["valid"]["Theta"] = {ch["valid"]["Theta"][[1]], thetaThr[tier]}; ch];
tierCharts = <|"S" -> Keys[rangeW["S"]], "X" -> Keys[rangeW["X"]]|>;

yBoxM[s_] := yBoxM[s] = yBox[s, tD];
boxRulesUp[s1_, s2_] := {ep -> eB, yP -> If[s2 === Infinity, 0, yBoxM[s2][[2]]], yM -> 1/yBoxM[s1][[1]]};
pointRulesLo[s_] := {ep -> eBlo, yP -> yBoxM[s][[1]], yM -> 1/yBoxM[s][[2]]};
evalBox[ch_, s1_, s2_] := Module[{r = boxRulesUp[s1, s2], out = <||>},
   Do[out[kq] = evUp[ch["valid"][kq][[1]], r], {kq, Keys[ch["valid"]]}];
   out["Theta2"] = evUp[ch["Theta2"], r];
   If[KeyExistsQ[ch, "PhiBar"], out["PhiBar"] = evUp[ch["PhiBar"], r]];
   out];
boxPassQ[ch_, vals_] := AllTrue[Keys[ch["valid"]], (vals[#] =!= Infinity && vals[#] <= ch["valid"][#][[2]]) &];
failNames[ch_, vals_] := Select[Keys[ch["valid"]], ! (vals[#] =!= Infinity && vals[#] <= ch["valid"][#][[2]]) &];
evalPointLo[ch_, s_] := Module[{r = pointRulesLo[s], out = <||>}, Do[out[kq] = evLo[ch["valid"][kq][[1]], r], {kq, Keys[ch["valid"]]}]; out];

If[searchMode,
  section["SEARCH of the range ends (grid 1/64, boxes of width 1/64, t = 8), both tiers"];
  Do[Do[Module[{ch = chartOf[tier, nm], s, last, vals, start},
      start = Switch[nm, "E2&E1", 0, "p1", -3, "p8", -2];
      s = start; last = None;
      While[s > start - 3, vals = evalBox[ch, s, s + hBox]; If[boxPassQ[ch, vals], last = s; s = s - hBox, Break[]]];
      Print["  ", tier, " ", nm, ": lowest passing box [", last, ", ", last + hBox, "] = [", N[last], ", ...]; the box below fails ", failNames[ch, vals],
       "  Theta there ", sci[vals["Theta"]]];
      Print["     point lower bounds at ", last - hBox, ": ", KeyValueMap[#1 -> sci[#2] &, KeyTake[evalPointLo[ch, last - hBox], failNames[ch, vals]]]];
      If[nm === "E2&E1",
       s = 1; last = None;
       While[s < 5/2, vals = evalBox[ch, s - hBox, s]; If[boxPassQ[ch, vals], last = s; s = s + hBox, Break[]]];
       Print["  ", tier, " ", nm, ": highest passing box [", last - hBox, ", ", last, "] = [..., ", N[last], "]; the box above fails ", failNames[ch, vals],
        "  Theta there ", sci[vals["Theta"]]];
       Print["     point lower bounds at ", last + hBox, ": ", KeyValueMap[#1 -> sci[#2] &, KeyTake[evalPointLo[ch, last + hBox], failNames[ch, vals]]]]]],
     {nm, Join[{"E2&E1", "p8"}, If[tier === "S", {"p1"}, {}]]}], {tier, {"S", "X"}}];
  Print[""]; Print["SEARCH DONE"]; Print["max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"]; Exit[0]];

(* ================= B2 ================= *)
section["B2  the monotone grammar of every bound function on its widened range"];
Do[Do[Module[{ch = chartOf[tier, nm], rng = rangeW[tier][nm], exprs, ok},
    exprs = Join[Values[ch["valid"]][[All, 1]], {ch["Theta2"]}, If[KeyExistsQ[ch, "PhiBar"], {ch["PhiBar"]}, {}], Values[ch["aux"]]];
    monoBad = {};
    ok = AllTrue[exprs, monoCheck[#, rng] &];
    chk[tier <> " " <> nm <> ": every bound function and validity quantity is a monotone expression on the widened range " <> ToString[rng, InputForm] <>
      " (" <> ToString[Length[exprs]] <> " expressions): non-increasing in t at fixed offset, non-decreasing in delta at fixed y, monotone in y term by term", ok];
    If[! ok, Print["   offending: ", Short[monoBad, 5]]];
    If[rng[[2]] === Infinity, chk[tier <> " " <> nm <> ": no bound function contains y with a positive exponent (needed for the last box [sTop, oo))", AllTrue[exprs, FreeQ[#, yP] &]]]],
   {nm, tierCharts[tier]}], {tier, {"S", "X"}}];
ctrl["the grammar rejects a bound with a separated factor y^{-1/2} (increasing in t at negative offsets): yM^(1/2) Ups[ep^2] on [-1, 1]",
  ! monoCheck[yM^(1/2) Ups[ep^2], {-1, 1}]];
ctrl["the grammar rejects the E2&E1 Theta on a range reaching offset 2 + 1/8 (the leaf delta^2 y increases in t there)",
  ! monoCheck[chs0["E2&E1"]["Theta"], {-13/16, 17/8}]];
ctrl["the grammar rejects the p1 xPhi on a range reaching below offset -4 (the leaf delta^2 y^{-1/2} increases in t there)",
  ! monoCheck[chs0["p1"]["xPhi"], {-4 - 1/8, Infinity}]];

(* ================= B3 ================= *)
section["B3  the boxes (t = 8; all t >= 8 by B2)"];
boxResults = <||>;
Do[Do[Module[{ch = chartOf[tier, nm], rng = rangeW[tier][nm], boxes, res, allOK, maxima, nB},
    boxes = If[rng[[2]] === Infinity,
      Append[Table[{s, s + hBox}, {s, rng[[1]], sTop[nm] - hBox, hBox}], {sTop[nm], Infinity}],
      Table[{s, s + hBox}, {s, rng[[1]], rng[[2]] - hBox, hBox}]];
    nB = Length[boxes];
    res = Table[evalBox[ch, b[[1]], b[[2]]], {b, boxes}];
    allOK = AllTrue[res, boxPassQ[ch, #] &];
    maxima = Association[Table[k -> Max[Lookup[#, k] & /@ res], {k, Keys[res[[1]]]}]];
    boxResults[{tier, nm}] = <|"boxes" -> boxes, "res" -> res, "max" -> maxima|>;
    chk[tier <> " " <> nm <> ": all " <> ToString[nB] <> " boxes covering the widened range " <> ToString[rng, InputForm] <>
      " satisfy every validity condition and Theta <= " <> ToString[thetaThr[tier], InputForm] <> " (t = 8, exact)", allOK];
    If[! allOK, Print["   failing boxes: ", Select[Transpose[{boxes, res}], ! boxPassQ[ch, #[[2]]] &][[All, 1]]]];
    Print["   max over the boxes: ", KeyValueMap[#1 -> sci[#2] &, maxima]];
    Print["   end boxes: lower ", KeyValueMap[#1 -> sci[#2] &, KeyTake[res[[1]], {"Theta", "q", "uniq", "Xb", "xPhi", "tau", "beta"}]],
     ";  upper ", KeyValueMap[#1 -> sci[#2] &, KeyTake[res[[-1]], {"Theta", "q", "uniq", "Xb", "xPhi", "tau", "beta"}]]];
    Print["   the upper node root on the whole range: |w3 + lambda_C| <= nu <= ", sci[evUp[ch["common"]["nu"], boxRulesUp[rng[[1]], rng[[1]] + hBox]]],
     " (nu decreases in y; lower-end box);  |u_j - 1| <= ", sci /@ Table[evUp[ch["common"]["e"][[j]], boxRulesUp[rng[[1]], rng[[1]] + hBox]], {j, 7}],
     " (a1, a2, b4, b3, b2, b1, g)"];
    (* controls: the finite ends moved past the certified ones by 1/64 fail (certified lower bounds of the majorant at the point, t = 8) *)
    Module[{pt = evalPointLo[ch, rng[[1]] - hBox], fl},
      fl = Select[Keys[ch["valid"]], (pt[#] === Infinity || pt[#] > ch["valid"][#][[2]]) &];
      ctrl[tier <> " " <> nm <> ": the lower end moved past the certified one, to " <> ToString[rng[[1]] - hBox, InputForm] <>
        ", fails at t = 8: " <> ToString[fl] <> " (" <> StringRiffle[(# <> " >= " <> sci[pt[#]]) & /@ fl, ", "] <> ", certified lower bounds)", fl =!= {}]];
    If[rng[[2]] =!= Infinity,
     Module[{pt = evalPointLo[ch, rng[[2]] + hBox], fl},
      fl = Select[Keys[ch["valid"]], (pt[#] === Infinity || pt[#] > ch["valid"][#][[2]]) &];
      ctrl[tier <> " " <> nm <> ": the upper end moved past the certified one, to " <> ToString[rng[[2]] + hBox, InputForm] <>
        ", fails at t = 8: " <> ToString[fl] <> " (" <> StringRiffle[(# <> " >= " <> sci[pt[#]]) & /@ fl, ", "] <> ", certified lower bounds)", fl =!= {}]]]],
   {nm, tierCharts[tier]}], {tier, {"S", "X"}}];

(* ================= B4 ================= *)
section["B4  the leading form of theta_p (first correction) and the second-order majorant Theta2"];
chs = chs0;
Do[Module[{ch = chs[nm], r, ser, ser2, row, lamS, cP, lead},
   r = ch["ownRate"];
   ser = Collect[Expand[Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r + 1}]]], ep, Simplify];
   ser2 = Normal[Series[toAnalytic[ch["Theta2"]], {ep, 0, 2 r + 3}]];
   Print["  ", nm, ": Theta = ", InputForm[ser], " + O(delta^", r + 1, ");  Theta2 = ", InputForm[Collect[Expand[ser2], ep, Simplify]], " + O(delta^", r + 2, ")"];
   chk[nm <> ": Theta2 is of second order at fixed y: its expansion vanishes to order delta^" <> ToString[r] <> " (exact series)",
    Normal[Series[toAnalytic[ch["Theta2"]], {ep, 0, 2 r + 1}]] === 0];
   chk[nm <> ": Theta is of the own rate " <> ToString[r] <> " at fixed y: its expansion vanishes below delta^" <> ToString[r] <> " and not at delta^" <> ToString[r],
    Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r - 1}]] === 0 && ! (Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r}]] === 0)];
   chk[nm <> ": the own rate of the chart equals the corner table's (LR8/a1: lowest delta-order of c_p)", r === cornerRow[nm]["ownRate"]];
   row = cornerRow[nm]; lamS = row["lambdaStar"]; cP = row["c"];
   lead = ch["thetaLead"] /. lam -> lamS;
   (* first-order part (grading Q_k -> eta^dd_k Q_k; "first order" = up to eta^ownRate): must vanish *)
   Module[{fo = Expand[Normal[Series[(lead + cP) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, r}]]]},
    Print["  ", nm, ": thetaLead(lambdaStar) + c_p = ", InputForm[Expand[lead + cP]], "  (c_p = ", InputForm[cP], " from LR8/a1)"];
    chk[nm <> ": the leading form at the model critical value gives the first correction: thetaLead(lambdaStar) = -c_p to first order (exact)", fo === 0]];
   Module[{cW = Switch[nm, "E2&E1", -Qv[1]/2 - Qv[2], "p1", -Qv[1], "p8", -Qv[8]], fo},
    fo = Expand[Normal[Series[(lead + cW) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, r}]]];
    ctrl[nm <> ": a wrong first correction c_p' = " <> ToString[cW, InputForm] <> " leaves the first-order term " <> ToString[fo /. eta -> 1, InputForm], fo =!= 0]];
   ], {nm, Keys[chs]}];
(* control: a wrong first-order part makes Theta2 of the own order (not second) *)
Module[{S1save = S1pM, S2save = S2pM, S8save = S8pM, okE, okP1, okP8},
  S2pM = S2save + (1/2) dl;          (* |sigma_2 - 1 - Q2/2| <= |sigma_2 - 1 - Q2| + |Q2|/2: the wrong first-order part a2 - 1 -> Q2/2 *)
  okE = Normal[Series[toAnalytic[chartE2E1[]["Theta2"]], {ep, 0, 3}]] =!= 0;
  S2pM = S2save;
  S1pM = S1save + (1/2) dl^2;        (* a1 - 1 -> Q1/2 *)
  okP1 = Normal[Series[toAnalytic[chartP1[]["Theta2"]], {ep, 0, 5}]] =!= 0;
  S1pM = S1save;
  S8pM = S8save + dl^3;              (* g - 1 -> 2 Q8 *)
  okP8 = Normal[Series[toAnalytic[chartP8[]["Theta2"]], {ep, 0, 7}]] =!= 0;
  S8pM = S8save;
  ctrl["E2&E1: with the wrong first-order part a2 - 1 -> Q2/2 the remainder majorant Theta2 is of first order (not second)", okE];
  ctrl["p1: with the wrong first-order part a1 - 1 -> Q1/2 the remainder majorant Theta2 is of order delta^2 (not delta^3)", okP1];
  ctrl["p8: with the wrong first-order part g - 1 -> 2 Q8 the remainder majorant Theta2 is of order delta^3 (not delta^4)", okP8]];
(* CERTIFIED controls "a majorant term dropped": at a point lambda = y0 > 0 of the range (t = 8) the true theta satisfies
   |theta| >= |thetaLead(y0)| - Theta2(y0) (certified above), and |thetaLead| is bounded below by the triangle inequality with |Q_k| = delta^dd_k
   exactly (delta = e^{-8} in [eBlo^2, eB^2]); if this lower bound exceeds the truncated majorant, the truncated majorant is false there. *)
Module[{dLo = eBlo^2, dHi = eB^2, cases},
  cases = {
    {"E2&E1", "the node term Ups(q) dropped", chs["E2&E1"]["Theta"] - Ups[chs["E2&E1"]["aux"]["q"]], 1/10, (10 - 2) dLo - (2/10) dHi^2},
    {"E2&E1", "the term 2 Ups(e2) (the base a2) dropped", chs["E2&E1"]["Theta"] - 2 Ups[chs["E2&E1"]["aux"]["e2"]], 1, 3 dLo - 2 dHi^2},
    {"E2&E1", "the term 2 Ups(beta) (the factor (1 - be/(al vB))^-2) dropped", chs["E2&E1"]["Theta"] - 2 Ups[chs["E2&E1"]["aux"]["beta"]], 160000,
     2 dLo^2 160000 - 2 dHi - dHi/160000},
    {"p1", "the term Ups(Xb) dropped", chs["p1"]["Theta"] - Ups[chs["p1"]["aux"]["Xb"]], 7/10^13, dLo^4/(4 (7/10^13)) - (3/2) dHi^2},
    {"p1", "the term (3/2) Ups(w1) dropped", chs["p1"]["Theta"] - (3/2) Ups[chs["p1"]["aux"]["w1"]], 1, (3/2) dLo^2 - dHi^4/4},
    {"p8", "the node term Ups(q) dropped", chs["p8"]["Theta"] - Ups[chs["p8"]["aux"]["q"]], 1, 3 dLo^3},
    {"p8", "the term 2 Ups(e_g) dropped", chs["p8"]["Theta"] - 2 Ups[chs["p8"]["aux"]["eg"]], 10^6, (2 - 10^-6) dLo^3}};
  Do[Module[{nmc = cs[[1]], y0 = cs[[4]], r, lb, th2, trunc, s0},
     r = {ep -> eB, yP -> y0, yM -> 1/y0};
     th2 = evUp[chs[nmc]["Theta2"], r]; trunc = evUp[cs[[3]], r]; lb = cs[[5]] - th2;
     s0 = N[Log[y0]/8, 4];
     ctrl[nmc <> ": " <> cs[[2]] <> ": at lambda = " <> ToString[y0, InputForm] <> " (offset " <> ToString[s0] <> "), t = 8, the certified |theta| >= " <> sci[lb] <>
       " exceeds the truncated majorant <= " <> sci[trunc] <> " (so the truncated majorant is false)",
      rangeW["S"][nmc][[1]] <= Log[y0]/8 && (rangeW["S"][nmc][[2]] === Infinity || Log[y0]/8 <= rangeW["S"][nmc][[2]]) && lb > trunc]], {cs, cases}]];
(* Theta2 at the model critical value and its maximum over the boxes *)
Do[Module[{ch = chs[nm], y0 = Abs[cornerRow[nm]["lambdaStar"]], v},
   v = evUp[ch["Theta2"], {ep -> eB, yP -> y0, yM -> 1/y0}];
   Print["  ", nm, ": |theta(lambda) - thetaLead(lambda)| <= Theta2; at |lambda| = |lambda*| = ", y0, ", t >= 8: Theta2 <= ", sci[v],
    ";  max of Theta2 over the Tier S boxes: ", sci[boxResults[{"S", nm}]["max"]["Theta2"]]];
   chk[nm <> ": Theta2 at |lambda*| is below the size of the first correction at t = 8 (Theta2 < |c_p|/10, |c_p| >= " <>
     Switch[nm, "E2&E1", "2 delta - delta^2/2", "p1", "(3/2) delta^2", "p8", "2 delta^3"] <> ")",
    v < (1/10) Switch[nm, "E2&E1", 2 eBlo^2 - eB^4/2, "p1", (3/2) eBlo^4, "p8", 2 eBlo^6]]], {nm, Keys[chs]}];

(* ================= F1 ================= *)
section["F1  the colliding pairs along the ranges, and the link with the C1 fixed points"];
(* along the ranges: certified in B3 through tau <= 1/10, LipG <= 1/2, pairSmall <= 1/2 (E2&E1) and Theta <= 1/3, pairLarge <= 1/2 (p1) *)
Do[chk[tier <> " E2&E1: on every box tau <= 1/10, LipG <= 1/2 and pairSmall <= 1/2 (so vB is the unique, simple root in |v - 1| <= 1/10, |vB - 1| <= tau; a multiple root of the cubic arm is e2 = e3, the two smallest roots, exactly at lamEx = -1/4)",
   boxResults[{tier, "E2&E1"}]["max"]["tau"] <= 1/10 && boxResults[{tier, "E2&E1"}]["max"]["LipG"] <= 1/2 && boxResults[{tier, "E2&E1"}]["max"]["pairSmall"] <= 1/2],
  {tier, {"S", "X"}}];
chk["p1: on every box Theta <= 1/3 and pairLarge <= 1/2 (so |lamEx| >= y e^{-1/3} > 0; a multiple root of the cubic arm happens exactly at lamEx = 4/27 and is the pair of largest modulus, e1 = e2)",
  boxResults[{"S", "p1"}]["max"]["Theta"] <= 1/3 && boxResults[{"S", "p1"}]["max"]["pairLarge"] <= 1/2];
encR = Global`pkgGet[inputFiles["enc"][[1]]];
c1Link = <||>;
Do[Module[{ent = encR["bounds"][labelOf[nm]], rad, kw, nw, k, ycrit, yLoR, ok0, ok1, ok2, ok3, cbar, Eb, rngC},
   rad = ent["polydisc"]["radii"]; kw = ent["polydisc"]["wallBound"]["Kw"]; nw = ent["polydisc"]["wallBound"]["nw"];
   k = chs[nm]["k"];
   ok0 = ent["source"]["sha256"] === c1Sources[nm] && ent["corner"] === nm && ent["lamstar"] === cornerRow[nm]["lambdaStar"] &&
     Expand[ent["c"] - cornerRow[nm]["c"]] === 0 && Length[rad] == 7 && ent["Et0"] <= ent["Et0Up6"];
   (* (1) C1's base solution lies in P_rho: |u_j - 1| <= S_j(delta) + K_j s^n_j <= rho0 for s <= eB *)
   ok1 = AllTrue[Range[7], ((SjM[[#]] /. dl -> eB^2) + rad[[#, 1]] eB^rad[[#, 2]] <= rho0) &];
   (* (2) its 1/w3 satisfies |1/w3| <= Kw s^nw = Kw delta^k <= Yc = 2 delta^k/y at y = |lambda_crit| <= |lambda*| (1 + cbar) (1 + 2 Eb) *)
   cbar = Total[Abs[CoefficientRules[ent["c"], QQ][[All, 2]]] (eB^2)^(CoefficientRules[ent["c"], QQ][[All, 1]] . ddE)]; Eb = ent["Et0Up6"];
   ycrit = {Abs[ent["lamstar"]] (1 - cbar) (1 - 2 Eb), Abs[ent["lamstar"]] (1 + cbar) (1 + 2 Eb)};
   ok2 = nw == 2 k && kw <= 2/ycrit[[2]];
   (* (3) the offset log|lambda_crit|/t lies in the usable range R = R~ shrunk by 1/16 (Tier S), for all t >= 8 *)
   rngC = rangeW["S"][nm][[1]] + 1/16;
   yLoR = yBoxM[rngC][[2]];
   ok3 = ycrit[[1]] >= yLoR && ycrit[[2]] < 1;
   c1Link[nm] = <|"lambdaCritModulus" -> ycrit, "Kw" -> kw, "nw" -> nw, "cbar" -> cbar, "Eb5" -> Eb|>;
   Print["  ", nm, " (C1 entry ", labelOf[nm], ", source sha256 ", StringTake[ent["source"]["sha256"], 8], "): entry consistent: ", ok0,
    ";  C1 polydisc in P_rho: ", ok1, ";  |1/w3| <= Kw s^nw (Kw = ", sci[kw], ", nw = ", nw, ") <= Yc at |lambda_crit|: ", ok2,
    ";  |lambda_crit| in [", sci[ycrit[[1]]], ", ", sci[ycrit[[2]]], "] inside the usable range for all t >= 8: ", ok3];
   chk[nm <> ": the C1 fixed point (critical value of label " <> labelOf[nm] <> ") is the upper-sheet fibre point of this chart (base in P_rho, |w3| >= e^{-t/2}/4, w3 in D, offset in the usable range), so its multiple root is the colliding pair certified here (" <>
     Switch[nm, "E2&E1", "e2 = e3", "p1", "e1 = e2", "p8", "g1 = g2"] <> ")", ok0 && ok1 && ok2 && ok3];
   ctrl[nm <> ": the inclusion test is not vacuous: in a polydisc of radius 10^-4 (in place of rho0 = 1/100) it fails (|sigma_2 - 1| ~ delta > 10^-4)",
    ! AllTrue[Range[7], ((SjM[[#]] /. dl -> eB^2) + rad[[#, 1]] eB^rad[[#, 2]] <= 10^-4) &]];
   ctrl[nm <> ": with the wall bound Kw multiplied by 4 the bound |1/w3| <= Yc fails", ! (4 kw <= 2/ycrit[[2]])]],
  {nm, {"E2&E1", "p1", "p8"}}];

(* ================= B6: the upper sheet ================= *)
section["B6  the upper sheet: base contraction for |w3| >= e^{-t/2}/4 and uniqueness of the node root there, on the ranges"];
(* (i) base on the region |w3| >= ep/4 (Y = 4/ep): S_j + M_j(rho0, 4/ep) <= rho0 and lip_j(rho0, 4/ep) <= 1/2 for all t >= 8.  A term K dl^m YY^n
   becomes K 4^n ep^(2m - n); every exponent 2m - n must be >= 0 (then the expression increases with ep and its value at eB bounds all t >= 8).
   (ii) uniqueness: if u in P_rho and ep/4 <= |w3| < |lambda_C|/2 solved the node equation, then |w3 + lambda_C| > |lambda_C|/2 >= nu1 >= |sigma_3 - R_3|,
   nu1 := 1 + S_3 + M_3(rho0, 4/ep): impossible.  So for |lambda_C| >= 2 nu1 every such solution has |w3| >= |lambda_C|/2, hence lies in D, where it is unique. *)
Module[{toEp, inEp, lipEp, nu1, expOK, vIn, vLip, vNu1, okLam},
  toEp[m_] := Expand[m /. {dl -> ep^2, YY -> 4/ep}];
  inEp = Table[toEp[SjM[[j]] + MjM[[j]]], {j, 7}]; lipEp = Table[toEp[LjM[[j]]], {j, 7}]; nu1 = 1 + toEp[S3M + M3M];
  expOK = AllTrue[Join[inEp, lipEp, {nu1}], (Exponent[#, ep, Min] >= 0 && PolynomialQ[#, ep]) &];
  chk["B6 (i): after Y = 4/ep (|w3| >= e^{-t/2}/4) every base majorant term and nu1 has a non-negative ep-exponent (2m - n >= 0), so it increases with ep", expOK];
  vIn = (# /. ep -> eB) & /@ inEp; vLip = (# /. ep -> eB) & /@ lipEp; vNu1 = nu1 /. ep -> eB;
  Print["   at |w3| >= e^{-t/2}/4, t >= 8: |sigma - 1| + sup|R| <= ", sci /@ vIn, ";  Lipschitz <= ", sci /@ vLip, ";  nu1 <= ", sci[vNu1]];
  chk["B6 (i): the base map is a self-map of P_rho (rho = 1/100) and a contraction (Lipschitz <= 1/2; certified max " <> sci[Max[vLip]] <>
    ") for all |w3| >= e^{-t/2}/4, t >= 8", Max[vIn] <= rho0 && Max[vLip] <= 1/2];
  ctrl["B6 (i): the self-map test is not vacuous: with radius 10^-4 in place of rho0 = 1/100 it fails (|sigma_2 - 1| ~ delta > 10^-4)", ! (Max[vIn] <= 10^-4)];
  okLam = AllTrue[Flatten[Table[{tier, nm}, {tier, {"S", "X"}}, {nm, tierCharts[tier]}], 1],
    (expBounds[(chs[#[[2]]]["k"] + rangeW[#[[1]]][#[[2]]][[1]]) 8][[1]] >= 2 vNu1) &];
  Print["   min |lambda_C| on the ranges at t = 8: ",
   Table[{tier, nmx} -> sci[expBounds[(chs[nmx]["k"] + rangeW[tier][nmx][[1]]) 8][[1]]], {tier, {"S", "X"}}, {nmx, tierCharts[tier]}], " against 2 nu1 = ", sci[2 vNu1]];
  chk["B6 (ii): on every range |lambda_C| >= 2 nu1 for all t >= 8 (also certified on every box as uniq <= 1), so the node equation has exactly one root with |w3| >= e^{-t/2}/4 (base data in P_rho): the upper root in D", okLam &&
    AllTrue[Keys[boxResults], boxResults[#]["max"]["uniq"] <= 1 &]];
  ctrl["B6 (ii): at the C level (offset -k, |lambda_C| = 1) the uniqueness argument fails (1 < 2 nu1)", ! (1 >= 2 vNu1)]];

(* ================= B5: Cauchy, t-independent bounds; data files (written last) ================= *)
section["B5  Cauchy bounds, t-independent bounds"];
toFun[e_] := Function @@ {{Global`y, Global`delta}, (e /. {ep -> Sqrt[Global`delta], yP -> Global`y, yM -> 1/Global`y}) //. {Ups[x_] :> x/(1 - x), Inv1m[x_] :> 1/(1 - x)}};
rUpNice[x_] := rndUpD[x, 6];
thCMax = <||>;
Do[Do[Module[{ch = chartOf[tier, nm], rng = rangeW[tier][nm], rngC, br = boxResults[{tier, nm}], thMax, cauchyTh},
    rngC = {rng[[1]] + 1/(2 tD), If[rng[[2]] === Infinity, Infinity, rng[[2]] - 1/(2 tD)]};
    thMax = br["max"]["Theta"];
    chk[tier <> " " <> nm <> ": t-independent bound: Theta_p <= " <> sci[thMax] <> " <= " <> ToString[thetaThr[tier], InputForm] <> " on the widened range for all t >= 8",
     thMax <= thetaThr[tier]];
    (* the Cauchy majorant: sup of Theta over the disc |log lambda' - log lambda| <= 1/2 is <= Theta(y -> (33/20) y, 1/y -> (33/20)/y) *)
    cauchyTh = ch["Theta"] /. {yP -> (33/20) yP, yM -> (33/20) yM};
    chk[tier <> " " <> nm <> ": the Cauchy majorant ThetaC(y) = Theta(e^{1/2} y, e^{1/2}/y) is a monotone expression on the usable range " <> ToString[rngC, InputForm],
     monoCheck[cauchyTh, rngC]];
    Module[{boxesC, valsC},
     boxesC = If[rngC[[2]] === Infinity,
       Append[Table[{s, s + hBox}, {s, rngC[[1]], sTop[nm] - hBox, hBox}], {sTop[nm], Infinity}],
       Table[{s, s + hBox}, {s, rngC[[1]], rngC[[2]] - hBox, hBox}]];
     valsC = evUp[cauchyTh, boxRulesUp[#[[1]], #[[2]]]] & /@ boxesC;
     thCMax[{tier, nm}] = Max[valsC];
     chk[tier <> " " <> nm <> ": t-independent Cauchy majorant: ThetaC <= " <> sci[thCMax[{tier, nm}]] <> " <= " <> ToString[thetaThr[tier], InputForm] <> " on all " <>
       ToString[Length[boxesC]] <> " boxes of the usable range, t >= 8 (so |d^k theta/d(log lambda)^k| <= k! 2^k ThetaC there)", thCMax[{tier, nm}] <= thetaThr[tier]]]],
   {nm, tierCharts[tier]}], {tier, {"S", "X"}}];

section["B5  data files (status from the outcome of every check and control above)"];
scriptShas = {#, sha[myDir <> #]} & /@ {"d3lib.wl", "d3charts.wl", "d3-a.wls", "d3-b.wls", "d3-c.wls"};
Print["  scripts: ", scriptShas];
inputShas = KeyValueMap[{#1, FileNameTake[#2[[1]]], #2[[2]]} &, inputFiles];
mkDat[nm_, status_] := Module[{ch = chs[nm], rng = rangeW["S"][nm], rngC, br = boxResults[{"S", nm}], valid, lead, dat, cauchyTh, tierX},
   rngC = {rng[[1]] + 1/(2 tD), If[rng[[2]] === Infinity, Infinity, rng[[2]] - 1/(2 tD)]};
   cauchyTh = ch["Theta"] /. {yP -> (33/20) yP, yM -> (33/20) yM};
   lead = Collect[Expand[Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 ch["ownRate"] + 1}]]] /. {ep -> Sqrt[Global`delta], yy -> Global`y}, Global`delta];
   valid = Association[Table[k -> <|"threshold" -> chartOf["S", nm]["valid"][k][[2]], "maxOverRange" -> rUpNice[br["max"][k]],
        "atLowerEndBox" -> rUpNice[br["res"][[1]][k]], "atUpperEndBox" -> rUpNice[br["res"][[-1]][k]],
        "majorant" -> toFun[ch["valid"][k][[1]]]|>, {k, Keys[ch["valid"]]}]];
   tierX = If[KeyExistsQ[rangeW["X"], nm],
     Module[{rX = rangeW["X"][nm], rXC, bx = boxResults[{"X", nm}]},
      rXC = {rX[[1]] + 1/(2 tD), If[rX[[2]] === Infinity, Infinity, rX[[2]] - 1/(2 tD)]};
      <|"rangeWidened" -> rX, "range" -> rXC,
       "levels" -> {cornerRow[nm]["level"] + rXC[[1]], If[rXC[[2]] === Infinity, Infinity, cornerRow[nm]["level"] + rXC[[2]]]},
       "thetaBound" -> thetaThr["X"], "thetaBoundCertifiedMax" -> rUpNice[bx["max"]["Theta"]], "ThetaCMax" -> rUpNice[thCMax[{"X", nm}]],
       "validityMax" -> Association[Table[k -> rUpNice[bx["max"][k]], {k, Keys[ch["valid"]]}]],
       "atLowerEndBox" -> Association[Table[k -> rUpNice[bx["res"][[1]][k]], {k, Keys[ch["valid"]]}]],
       "atUpperEndBox" -> Association[Table[k -> rUpNice[bx["res"][[-1]][k]], {k, Keys[ch["valid"]]}]],
       "note" -> "Tier X: the same majorant Theta and validity conditions as Tier S, with the t-independent bound Theta <= 1 (in place of 1/3) on the wider range; Cauchy bounds |d^k theta/d(log lambda)^k| <= k! 2^k ThetaC <= k! 2^k ThetaCMax on range."|>],
     <|"note" -> "no Tier X for p1: the Phi bound uses Theta <= 1/3 (K6 >= e^{1/6}) and the lower end is bound by xPhi <= 1/2, a validity condition."|>];
   dat = <|"corner" -> nm, "label" -> cornerRow[nm]["label"], "model" -> cornerRow[nm]["model"], "level" -> cornerRow[nm]["level"],
     "tD" -> tD, "range" -> rngC, "rangeWidened" -> rng,
     "rangeNote" -> "offsets s = log|lambda|/t, lambda = Lambda/kappa_p (|Lambda/kappa_p| = e^{s t}). rangeWidened: |theta_p| <= Theta and all validity conditions hold for all t >= tD (pointwise). range = rangeWidened shrunk by 1/(2 tD) = 1/16 at each finite end: there in addition the Cauchy bounds of radius 1/2 in log lambda hold. Tier S (Theta <= 1/3).",
     "levels" -> {cornerRow[nm]["level"] + rngC[[1]], If[rngC[[2]] === Infinity, Infinity, cornerRow[nm]["level"] + rngC[[2]]]},
     "levelsWidened" -> {cornerRow[nm]["level"] + rng[[1]], If[rng[[2]] === Infinity, Infinity, cornerRow[nm]["level"] + rng[[2]]]},
     "Theta" -> toFun[ch["Theta"]], "ThetaLeading" -> lead,
     "thetaBound" -> 1/3, "thetaBoundCertifiedMax" -> rUpNice[br["max"]["Theta"]],
     "thetaLead" -> (ch["thetaLead"] /. lam -> Global`lambda), "Theta2" -> toFun[ch["Theta2"]],
     "Theta2Note" -> "|theta_p(lambda) - thetaLead(lambda)| <= Theta2(|lambda|, delta) on rangeWidened, t >= tD; Theta2 = O(delta^(ownRate+1)) at fixed y; thetaLead(lambdaStar) = -c_p to first order (path grading).",
     "validity" -> valid,
     "cauchyRadius" -> 1/2,
     "cauchy" -> "for s in range and t >= tD: |d^k theta_p/d(log lambda)^k| <= k! 2^k ThetaC(y, delta) <= k! 2^k ThetaCMax, ThetaC(y, delta) := Theta with y -> (33/20) y in the terms increasing in y and 1/y -> (33/20)/y in the terms decreasing in y (33/20 >= e^{1/2}); theta_p is holomorphic in lambda on the annulus of rangeWidened (single-valued on the upper sheet).",
     "ThetaC" -> toFun[cauchyTh], "ThetaCMax" -> rUpNice[thCMax[{"S", nm}]],
     "tierX" -> tierX,
     "upperSheet" -> "base data u(w3) in P_rho (rho = 1/100), the unique fixed point of the base map for |w3| >= e^{-t/2}/4; w3 the unique node root with |w3| >= e^{-t/2}/4, in D = {|w3 + lambda_C| <= nu} (d3-b B6, uniq <= 1 on every box). That the canonical chart is this sheet at these levels is OPEN here (node/base chart, WF5).",
     "collision" -> Switch[nm,
       "E2&E1", "on rangeWidened (both tiers): the big root e1 = a1 vB with |vB - 1| <= tau <= 1/10 is simple and isolated; a multiple root of the cubic arm occurs iff lamEx = -1/4 and is e2 = e3 (the two smallest roots, |e2| <= pairSmall |e1|).",
       "p1", "on rangeWidened: lamEx != 0; a multiple root of the cubic arm occurs iff lamEx = 4/27 and is the pair of largest modulus (e1 = e2), the third root corresponding to -1/3 (|sA| > 6|c|).",
       "p8", "the quadratic arm has a double root iff lamEx = -1/4 (g1 = g2)."],
     "c1Link" -> c1Link[nm],
     "logs" -> {"logs/d3-a.log", "logs/d3-b.log", "logs/d3-c-" <> StringReplace[nm, "&" -> ""] <> "-t8.log, logs/d3-c-" <> StringReplace[nm, "&" -> ""] <> "-t12-16.log (numerical sanity, d3-c.wls)"},
     "monotone" -> <|"Theta" -> ch["Theta"], "valid" -> (#[[1]] & /@ ch["valid"]), "Theta2" -> ch["Theta2"],
       "note" -> "monotone expressions in ep = e^{-t/2} = delta^{1/2}, yP = y, yM = 1/y; Ups[x] = x/(1 - x), Inv1m[x] = 1/(1 - x); valid for t >= tD (tidied majorants, delta <= (1832/10^5)^2)."|>,
     "aux" -> (toFun /@ ch["aux"]),
     "ownRate" -> ch["ownRate"],
     "scripts" -> scriptShas, "inputs" -> inputShas,
     "status" -> status,
     "note" -> ""|>;
   If[nm === "p1",
    dat["PhiBar"] = toFun[ch["PhiBar"]]; dat["PhiBarMax"] = rUpNice[br["max"]["PhiBar"]];
    dat["PhiNote"] = "Phi_gamma = a12(gamma) (phi_1 - phi_2) + b12(gamma) (phi_2 - phi_3), phi_i = Log(1 + c/(sA v_i)) (e_i = a1 (sA v_i + c), any labelling); |Phi_gamma| <= N(gamma) PhiBar(|lambda|, delta), N(gamma) = (|a12| + |b12 - a12| + |b12|)/2 (N(alpha_1) = N(alpha_2) = 1, N <= 1 on the 120 positive roots), on rangeWidened for all t >= tD; validity xPhi <= 1/2 so PhiBar <= 2. Phi_gamma has a square-root branch point in lambda at lambda* (Phi_alpha1 vanishes there): derivatives of Phi along a path are handled by parts from |Phi|; Cauchy bounds in log lambda hold for theta_p only."];
   dat["note"] = "agent d3-cub (E8 lr8d4, 16 Oct 2026). " <> Switch[nm,
     "E2&E1", "chart (d1) of E7 at E8's E2&E1 (A1, e2 = e3): vB the unique simple root of v^3 - v^2 + al v - be in |v - 1| <= 1/10; lamEx = -be vB^3/(al vB - be)^2 = lambda e^theta, lambda = Lambda/kappa_p = Q2 lambda_C.",
     "p1", "chart (d2) of E7 at E8's p1 (A2, e1 = e2): sA = sqrt(1 - 3 al), c = (1 - sA)/3, e_i = a1 (sA v_i + c), v_i the roots of v^3 - v^2 + lamEx; lamEx = lambda e^theta, lambda = Q1^2 Q2 lambda_C.",
     "p8", "quadratic arm {8}: v = g1/g, v^2 - v = lamEx = -Q8 w3/g^2 = lambda e^theta exactly, lambda = Q8 lambda_C; no Phi term."] <>
     " Status " <> status <> ": set from the outcome of every check and control of the run that wrote this file.";
   dat];
writeAll[status_] := Table[Module[{file = myDir <> "data/local-" <> StringReplace[nm, "&" -> ""] <> ".m"}, Global`pkgPut[mkDat[nm, status], file]; file], {nm, Keys[chs]}];
statusNow = If[allPassedSoFar[], "CERTIFIED-LOCAL", "FAILED"];
files = writeAll[statusNow];
Do[Print["  wrote ", f, "  (sha256 ", sha[f], ")"], {f, files}];
reread = Table[Module[{nm = Keys[chs][[i]], dd = Global`pkgGet[files[[i]]], rng, sm, yv, v1, v2},
    rng = rangeW["S"][nm];
    sm = If[rng[[2]] === Infinity, rng[[1]] + 1/2, (rng[[1]] + rng[[2]])/2];
    yv = yBoxM[sm][[1]];
    v1 = N[dd["Theta"][yv, eB^2], 20]; v2 = N[evNum[chs[nm]["Theta"], {ep -> eB, yP -> yv, yM -> 1/yv}], 20];
    chk[nm <> ": data file re-read: Theta evaluates at an interior point to the exact upper bound (consistency of the stored function); status " <> dd["status"] <>
      "; range " <> ToString[dd["range"], InputForm] <> ", levels " <> ToString[dd["levels"], InputForm],
     Abs[v1 - v2] <= 10^-15 Abs[v2] && dd["status"] === statusNow && dd["corner"] === nm && dd["tD"] === 8]], {i, Length[files]}];
If[! allPassedSoFar[] && statusNow === "CERTIFIED-LOCAL", files = writeAll["FAILED"]; Print["  a check after the writing failed: files rewritten with status FAILED"]];
summaryExit[];
