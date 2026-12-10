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
(* d3-c.wls CHART [quick] -- agent d3-cub (E8): NUMERICAL SANITY (not part of the proof).  CHART = E2E1, p1 or p8.
   The bounds of d3-b.wls against the exact fibre: at sample points (t = 8, 12, 16; offsets across the widened ranges of both tiers; five
   phases of lambda) the upper-sheet fibre point over Lambda = kappa_p lambda is computed at 90 digits by iterating the exact base system
   and node equation (Levi forms of lr, full R_i; sigma_i by the full orbit sums), the arm roots by NSolve, and then, INDEPENDENTLY of the
   chart formulas of d3charts.wl, the exact parameter from the ROOTS:  E2&E1  lamEx = -e2 e3/(e2 + e3)^2 (e1 the root of largest modulus);
   p1  lamEx = -v1 v2 v3 with v_i = (e_i/a1 - c)/s, s = sqrt(1 - 3 Q1 a2/a1^2), c = (1 - s)/3;  p8  lamEx = -g1 g2/(g1 + g2)^2.
   theta = log(lamEx/lambda) (principal).  Checks (each over all resolved samples): |theta| <= Theta;  |theta - thetaLead| <= Theta2;
   p1: max_{i != j} |phi_i - phi_j| <= PhiBar;  the Cauchy bound |d theta/d log lambda| <= 2 ThetaC at t = 8 (central differences);  the
   fibre point satisfies the RAW orbit-sum equations S_i(Q, w) = sigma_i (i != 3), S_3 = sigma_3 - lambda_C (independent of the Levi form)
   at t = 8;  at the critical value (lamEx = lambdaStar) the colliding pair is the certified one and lambda/(lambdaStar (1 + c_p)) lies in
   the C1 enclosure (file of record).  Non-vacuity: max |theta|/Theta >= 1/10.  Controls (each must be violated at >= 1 sample): a
   majorant term dropped; a wrong first correction in thetaLead (against Theta2); for p1 the y^{-1/2} term of PhiBar dropped.
   With the argument "quick" only t = 8 and two phases (pilot). *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Global`pkgGet[myDir <> "d3charts.wl"];
argC = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "E2E1"];
quick = Length[$ScriptCommandLine] >= 3 && $ScriptCommandLine[[3]] === "quick";
nm = Switch[argC, "E2E1", "E2&E1", "p1", "p1", "p8", "p8", _, Print["unknown chart ", argC]; Exit[2]];
Print["d3-c.wls  ", DateString[], "   chart ", nm, "   (numerical sanity; not part of the proof)", If[quick, "   QUICK (pilot)", ""]];
eBt = 1832/10^5;
Do[orbitOf[i], {i, 8}];
buildBase[12, eBt^2];
ch = Switch[nm, "E2&E1", chartE2E1[], "p1", chartP1[], "p8", chartP8[]];
row = cornerRow[nm]; kOff = ch["k"];
prec = 80;
rangeS = <|"E2&E1" -> {-13/16, 7/4}, "p1" -> {-253/64, Infinity}, "p8" -> {-45/16, Infinity}|>[nm];
rangeX = <|"E2&E1" -> {-57/64, 119/64}, "p1" -> {-253/64, Infinity}, "p8" -> {-185/64, Infinity}|>[nm];
offs = Switch[nm, "E2&E1", {-57/64, -13/16, -3/4, -1/2, 0, 1/2, 1, 3/2, 27/16, 7/4, 119/64},
   "p1", {-253/64, -249/64, -15/4, -3, -2, -1, 0, 1, 3}, "p8", {-185/64, -45/16, -11/4, -2, -1, 0, 2}];
phases = If[quick, {0, 7/10}, {0, 7/10, Pi/2, Pi, 3 Pi/2}];
tList = Which[quick, {8}, Length[$ScriptCommandLine] >= 3, ToExpression[StringSplit[$ScriptCommandLine[[3]], ","]], True, {8, 12, 16}];
Print["  offsets ", offs, ";  phases ", phases, ";  t ", tList];

(* ---------- the exact fibre (upper sheet), numerically ---------- *)
RWcr = Table[CoefficientRules[RW[[i]], majVars], {i, 8}];
ocart[i_] := ocart[i] = orbitOf[i] . CartE;
(* sigma_i = sum over the orbit of Q^m, Q^m = e^{2 pi i (m.marks)/120} e^{-t (m.dd)}: grouped by (m.dd, m.marks mod 120) with exact counts *)
sigTal = Table[Tally[Transpose[{ordD[i], Mod[mExp[i] . marksE, 120]}]], {i, 8}];
RnE = Table[RWcr[[i]][[All, 1, 1 ;; 8]], {i, 8}];
RnCols = Table[Transpose[RnE[[i]]] + 1, {i, 8}];
RnMax = Table[Max /@ Transpose[RnE[[i]]], {i, 8}];
setT[t_] := Module[{x = SetPrecision[-2 Pi I marksE/120 + t ddE, prec + 20], om = Exp[2 Pi I SetPrecision[1/120, prec + 20]]},
   xN = x; Qn = Exp[-x];
   sigN = Table[Total[(#[[2]] Exp[-SetPrecision[t, prec + 20] #[[1, 1]]] om^#[[1, 2]]) & /@ sigTal[[i]]], {i, 8}];
   RnC = Table[RWcr[[i]][[All, 2]] Exp[-(RWcr[[i]][[All, 1, 9 ;; 16]] . x)], {i, 8}];
   MpN = (1/row["kappaOverKappaC"]) /. Qv[k_] :> Qn[[k]];];
(* R_i(u, W) = sum_k c_k Q^(m_k) u^(a_k) W^(n_k): the monomials from power tables of the eight values *)
Rval[i_, u_, W_] := Module[{v = Join[u, {W}]},
   RnC[[i]] . (Times @@ Table[(v[[j]]^Range[0, RnMax[[i, j]]])[[RnCols[[i, j]]]], {j, 8}])];
fibre[lamN_] := Module[{lC = lamN/MpN, u, w3, un, w3n, it = 0, err = 1},
   u = sigN[[baseIdx]]; w3 = -lC;
   While[err > 10^-(prec - 8) && it < 300,
    un = sigN[[baseIdx]] - Table[Rval[baseIdx[[j]], u, 1/w3], {j, 7}];
    w3n = sigN[[3]] - lC - Rval[3, un, 1/w3];
    err = Max[Abs[un - u], Abs[w3n - w3]/Max[1, Abs[w3]]]; u = un; w3 = w3n; it++];
   <|"u" -> u, "w3" -> w3, "lC" -> lC, "it" -> it, "err" -> err|>];
cubicRoots[fb_] := Module[{a1 = fb["u"][[1]], a2 = fb["u"][[2]]},
   mu /. NSolve[mu^3 - a1 mu^2 + Qn[[1]] a2 mu - Qn[[1]]^2 Qn[[2]] fb["w3"] == 0, mu, WorkingPrecision -> prec - 5]];
quadRoots[fb_] := Module[{g = fb["u"][[7]], dsc}, dsc = Sqrt[g^2 - 4 Qn[[8]] fb["w3"]]; {(g + dsc)/2, (g - dsc)/2}];
quintRoots[fb_] := Module[{b4 = fb["u"][[3]], b3 = fb["u"][[4]], b2 = fb["u"][[5]], b1 = fb["u"][[6]]},
   mu /. NSolve[mu^5 - b1 mu^4 + Qn[[7]] b2 mu^3 - Qn[[7]]^2 Qn[[6]] b3 mu^2 + Qn[[7]]^3 Qn[[6]]^2 Qn[[5]] b4 mu - Qn[[7]]^4 Qn[[6]]^3 Qn[[5]]^2 Qn[[4]] fb["w3"] == 0,
     mu, WorkingPrecision -> prec - 5]];
(* the exact parameter from the roots, independent of the chart formulas *)
lamExRoots[fb_] := Module[{ee, rest, a1, al, sA, cA, vv},
   Switch[nm,
    "E2&E1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; rest = Rest[ee]; -rest[[1]] rest[[2]]/(rest[[1]] + rest[[2]])^2,
    "p1", ee = cubicRoots[fb]; a1 = fb["u"][[1]]; al = Qn[[1]] fb["u"][[2]]/a1^2; sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3;
      vv = (ee/a1 - cA)/sA; -Times @@ vv,
    "p8", ee = quadRoots[fb]; -ee[[1]] ee[[2]]/(ee[[1]] + ee[[2]])^2]];
phiDiffMax[fb_] := Module[{ee = cubicRoots[fb], a1 = fb["u"][[1]], al, sA, cA, vv, ph},
   al = Qn[[1]] fb["u"][[2]]/a1^2; sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3; vv = (ee/a1 - cA)/sA;
   ph = Log[1 + cA/(sA vv)];
   Max[Abs[ph[[1]] - ph[[2]]], Abs[ph[[2]] - ph[[3]]], Abs[ph[[1]] - ph[[3]]]]];
thetaAt[lamN_] := Module[{fb = fibre[lamN]}, Log[lamExRoots[fb]/lamN]];
(* the exact parameter by the chart formula (well conditioned at the collision; used only for the critical-value iteration, where the
   roots of the colliding pair lose half their digits):  E2&E1 -be vB^3/(al vB - be)^2 (vB the root of v^3 - v^2 + al v - be nearest 1),
   p1 (c^2 (1 - 2c) - be)/s^3,  p8 -Q8 w3/g^2 (identities of d3-a A2) *)
lamExChart[fb_] := Module[{a1 = fb["u"][[1]], a2 = fb["u"][[2]], al, be, vB, sA, cA},
   al = Qn[[1]] a2/a1^2; be = Qn[[1]]^2 Qn[[2]] fb["w3"]/a1^3;
   Switch[nm,
    "E2&E1", vB = First[SortBy[vv /. NSolve[vv^3 - vv^2 + al vv - be == 0, vv, WorkingPrecision -> prec - 5], Abs[# - 1] &]]; -be vB^3/(al vB - be)^2,
    "p1", sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3; (cA^2 (1 - 2 cA) - be)/sA^3,
    "p8", -Qn[[8]] fb["w3"]/fb["u"][[7]]^2]];
(* raw orbit sums at the fibre point (independent of the Levi form): relative defects *)
orbitDefect[fb_] := Module[{ee = SortBy[cubicRoots[fb], -Abs[#] &], ff = SortBy[quintRoots[fb], -Abs[#] &], gg = quadRoots[fb], w, lw, defs},
   w = {ee[[1]], ee[[1]] ee[[2]]/Qn[[1]], fb["w3"], ff[[1]] ff[[2]] ff[[3]] ff[[4]]/(Qn[[7]]^3 Qn[[6]]^2 Qn[[5]]),
     ff[[1]] ff[[2]] ff[[3]]/(Qn[[7]]^2 Qn[[6]]), ff[[1]] ff[[2]]/Qn[[7]], ff[[1]], gg[[1]]};
   lw = Log[w];
   defs = Table[Module[{terms = Exp[-(mExp[i] . xN) + ocart[i] . lw]},
      Abs[Total[terms] - If[i == 3, sigN[[3]] - fb["lC"], sigN[[i]]]]/Total[Abs[terms]]], {i, 8}];
   Max[defs]];

(* ---------- bound functions (numerical values) ---------- *)
bnd[e_, t_, y_] := evNum[e, {ep -> N[Exp[-t/2], prec], yP -> y, yM -> 1/y}];
ThetaDrop = Switch[nm, "E2&E1", {ch["Theta"] - Ups[ch["aux"]["q"]], ch["Theta"] - 2 Ups[ch["aux"]["beta"]], ch["Theta"] - 2 Ups[ch["aux"]["e2"]]},
   "p1", {ch["Theta"] - Ups[ch["aux"]["Xb"]], ch["Theta"] - (3/2) Ups[ch["aux"]["w1"]]}, "p8", {ch["Theta"] - Ups[ch["aux"]["q"]], ch["Theta"] - 2 Ups[ch["aux"]["eg"]]}];
leadWrong = Switch[nm, "E2&E1", -(2 Qv[1] lam + Qv[2] + Qv[2]/lam), "p1", Qv[1] + Qv[1]^2/(4 lam), "p8", -Qv[8] (1 + 1/lam)];
PhiDrop = If[nm === "p1", 2 Ups[(1/2) ch["aux"]["C"] Inv1m[3 ch["aux"]["A"]]], None];

section["samples"];
rows = {};
Do[setT[tt];
  Do[Module[{y = N[Exp[s tt], prec], lamN, fb, lex, th, thL, thLW, rTh, rTh2, rDrop, rW, rPhi, rPhiD, acc},
     lamN = y Exp[I N[ph, prec]];
     fb = fibre[lamN];
     lex = lamExRoots[fb]; th = Log[lex/lamN];
     thL = N[ch["thetaLead"] /. Qv[k_] :> Qn[[k]] /. lam -> lamN, prec];
     thLW = N[leadWrong /. Qv[k_] :> Qn[[k]] /. lam -> lamN, prec];
     acc = Accuracy[th - thL];
     rTh = Abs[th]/bnd[ch["Theta"], tt, y];
     rTh2 = Abs[th - thL]/bnd[ch["Theta2"], tt, y];
     rDrop = (Abs[th]/bnd[#, tt, y]) & /@ ThetaDrop;
     rW = Abs[th - thLW]/bnd[ch["Theta2"], tt, y];
     If[nm === "p1", rPhi = phiDiffMax[fb]/bnd[ch["PhiBar"], tt, y]; rPhiD = phiDiffMax[fb]/bnd[PhiDrop, tt, y], rPhi = 0; rPhiD = 0];
     AppendTo[rows, <|"t" -> tt, "s" -> s, "ph" -> ph, "it" -> fb["it"], "err" -> fb["err"], "acc" -> acc, "theta" -> th, "rTh" -> rTh, "rTh2" -> rTh2,
       "rDrop" -> rDrop, "rW" -> rW, "rPhi" -> rPhi, "rPhiD" -> rPhiD, "boundTh2" -> bnd[ch["Theta2"], tt, y],
       "tier" -> If[rangeS[[1]] <= s && (rangeS[[2]] === Infinity || s <= rangeS[[2]]), "S", "X"]|>]],
   {s, offs}, {ph, phases}];
  Print["  t = ", tt, ": ", Count[rows, r_ /; r["t"] == tt], " samples;  max |theta|/Theta = ", N[Max[Select[rows, #["t"] == tt &][[All, "rTh"]]], 4],
   ";  max |theta - thetaLead|/Theta2 = ", N[Max[Select[rows, #["t"] == tt &][[All, "rTh2"]]], 4],
   If[nm === "p1", ";  max |phi_i - phi_j|/PhiBar = " <> ToString[NumberForm[Max[Select[rows, #["t"] == tt &][[All, "rPhi"]]], 4]], ""],
   ";  iterations <= ", Max[Select[rows, #["t"] == tt &][[All, "it"]]], tmL[]],
  {tt, tList}];
(* resolution: the base iteration converged, and theta - thetaLead is known to at least 6 digits below the Theta2 bound *)
resolved = Select[rows, #["err"] < 10^-60 && #["acc"] > -Log10[#["boundTh2"]] + 6 &];
Print["  ", Length[rows], " samples, ", Length[resolved], " resolved (iteration converged to 1e-60 and theta - thetaLead accurate to 1e-6 of the Theta2 bound)"];
Print["  per offset (t = ", First[tList], "): max |theta|/Theta ", Table[s -> N[Max[Select[resolved, #["t"] == First[tList] && #["s"] == s &][[All, "rTh"]]], 4], {s, offs}]];
chk[nm <> ": at least 90% of the samples are resolved", Length[resolved] >= 0.9 Length[rows]];
chk[nm <> ": |theta| <= Theta at every resolved sample, both tiers (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rTh"]]], 5]] <> ")", Max[resolved[[All, "rTh"]]] <= 1];
chk[nm <> ": non-vacuity: max |theta|/Theta >= 1/10", Max[resolved[[All, "rTh"]]] >= 1/10];
chk[nm <> ": |theta - thetaLead| <= Theta2 at every resolved sample (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rTh2"]]], 5]] <> ")", Max[resolved[[All, "rTh2"]]] <= 1];
Do[ctrl[nm <> ": the majorant with a term dropped (" <> ToString[i] <> ") is violated by the exact theta at " <>
    ToString[Count[resolved, r_ /; r["rDrop"][[i]] > 1]] <> " of " <> ToString[Length[resolved]] <> " samples", Count[resolved, r_ /; r["rDrop"][[i]] > 1] >= 1],
  {i, Length[ThetaDrop]}];
ctrl[nm <> ": a wrong first correction in thetaLead (" <> ToString[leadWrong, InputForm] <> ") violates the second-order bound Theta2 at " <>
   ToString[Count[resolved, r_ /; r["rW"] > 1]] <> " of " <> ToString[Length[resolved]] <> " samples", Count[resolved, r_ /; r["rW"] > 1] >= 1];
If[nm === "p1",
  chk["p1: max_{i != j} |phi_i - phi_j| <= PhiBar at every resolved sample (max ratio " <> ToString[NumberForm[Max[resolved[[All, "rPhi"]]], 5]] <> ")", Max[resolved[[All, "rPhi"]]] <= 1];
  chk["p1: non-vacuity of PhiBar: max ratio >= 1/10", Max[resolved[[All, "rPhi"]]] >= 1/10];
  ctrl["p1: PhiBar with its y^{-1/2} term dropped is violated at " <> ToString[Count[resolved, r_ /; r["rPhiD"] > 1]] <> " samples", Count[resolved, r_ /; r["rPhiD"] > 1] >= 1]];

If[MemberQ[tList, 8],
section["Cauchy bound (t = 8, phase 7/10, central differences)"];
setT[8];
Module[{cr = {}, hstep = 10^-12, sC},
  sC = Select[offs, (# >= rangeX[[1]] + 1/16) && (rangeX[[2]] === Infinity || # <= rangeX[[2]] - 1/16) &];
  Do[Module[{y = N[Exp[8 s], prec], lamN, d1, bC},
     lamN = y Exp[I N[7/10, prec]];
     d1 = (thetaAt[lamN Exp[N[hstep, prec]]] - thetaAt[lamN Exp[-N[hstep, prec]]])/(2 N[hstep, prec]);
     bC = 2 bnd[ch["Theta"] /. {yP -> (33/20) yP, yM -> (33/20) yM}, 8, y];
     AppendTo[cr, {s, Abs[d1], bC}]], {s, sC}];
  Print["  {s, |d theta/d log lambda|, 2 ThetaC}: ", N[cr, 4]];
  chk[nm <> ": |d theta/d log lambda| <= 2 ThetaC at all sampled offsets of the usable ranges (t = 8)", AllTrue[cr, #[[2]] <= #[[3]] &]]];

section["raw orbit sums at the fibre point (t = 8, phase 7/10; independent of the Levi form)"];
Module[{sR = {First[offs], Last[offs]}, defs},
  defs = Table[orbitDefect[fibre[N[Exp[8 s], prec] Exp[I N[7/10, prec]]]], {s, sR}];
  Print["  offsets ", sR, ": relative defects max_i |S_i(Q, w) - target_i|/sum|terms|: ", N[defs, 3], tmL[]];
  chk[nm <> ": the computed fibre points satisfy the raw orbit-sum equations of all eight orbits (881760 weights) to relative 1e-50", Max[defs] < 10^-50]];
, Print["  (t = 8 not in this run: the Cauchy and raw orbit-sum sections run with t = 8)"]];

section["the critical value: lamEx = lambda*, the colliding pair, and the C1 enclosure (file of record)"];
encR = Global`pkgGet[inputFiles["enc"][[1]]]; ent = encR["bounds"][labelOf[nm]];
Do[setT[tt];
  Module[{lamN = N[row["lambdaStar"], prec], fb, lex, th, it = 0, ee, cN, rho, Eb, pairOK, encOK},
   (* lambda = lambdaStar e^{-theta(lambda)} by iteration (theta varies slowly), theta from the chart formula *)
   Module[{thOld = 1}, While[it < 30, fb = fibre[lamN]; th = Log[lamExChart[fb]/lamN]; lamN = N[row["lambdaStar"], prec] Exp[-th]; it++; If[Abs[th - thOld] < 10^-(prec - 10), Break[]]; thOld = th]];
   fb = fibre[lamN]; lex = lamExChart[fb];
   Print["  t = ", tt, ": chart formula against the roots at the critical point: |lamEx(chart) - lamEx(roots)| = ", ScientificForm[N[Abs[lex - lamExRoots[fb]], 3]]];
   cN = N[row["c"] /. Qv[k_] :> Qn[[k]], prec];
   rho = lamN/(row["lambdaStar"] (1 + cN));
   Eb = ent["Epoly"] /. Global`s -> Exp[-tt/2];
   Switch[nm,
    "E2&E1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; pairOK = Abs[ee[[2]] - ee[[3]]] < 10^-30 && Abs[ee[[1]]] > 2 Abs[ee[[2]]],
    "p1", ee = SortBy[cubicRoots[fb], -Abs[#] &]; pairOK = Abs[ee[[1]] - ee[[2]]] < 10^-30 && Abs[ee[[2]]] > 1.5 Abs[ee[[3]]],
    "p8", ee = quadRoots[fb]; pairOK = Abs[ee[[1]] - ee[[2]]] < 10^-30];
   encOK = Abs[Log[rho]] <= N[Eb, 20];
   Print["  t = ", tt, ": lamEx - lambdaStar = ", ScientificForm[N[Abs[lex - row["lambdaStar"]], 5]], ", |root moduli| ", N[Abs[ee], 8],
    ", |Log rho| = ", ScientificForm[N[Abs[Log[rho]], 5]], " vs C1's E_b(t) = ", ScientificForm[N[Eb, 5]], ", ratio ", N[Abs[Log[rho]]/Eb, 5]];
   chk[nm <> ", t = " <> ToString[tt] <> ": at the critical value the colliding pair is the certified one (" <>
     Switch[nm, "E2&E1", "the two smallest roots, e2 = e3", "p1", "the two largest roots, e1 = e2", "p8", "g1 = g2"] <> ")", pairOK];
   chk[nm <> ", t = " <> ToString[tt] <> ": the critical value lambda = lambdaStar e^{-theta} lies in the C1 enclosure |Log(lambda/(lambdaStar (1 + c_p)))| <= E_b(t)", encOK]],
  {tt, tList}];
summaryExit[];
