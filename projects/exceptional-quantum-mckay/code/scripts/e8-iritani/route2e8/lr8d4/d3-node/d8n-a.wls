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
(* d8n-a.wls -- agent d3-node (E8, workflow lr8d4, stage D part 1): the EXACT structure behind the node and base bounds (symbolic identities;
   no numerics except random points modulo a prime).  E8 analogue of the E7 d3n-a.wls (lr7d4/d3-node).
   A0  inputs bound by sha256; orbits; Cartan matrix and marks; the Levi form (s_i, counts, integer coefficients, alpha_3 grade = Q3-exponent >= 1,
       2 m3 - k >= 1, the w3-exponent ranges, the grade-one parts, R3rest of grade >= 2 and node order >= 9); the arm conventions of the Levi file;
       a spot check of S_i(Q, w) = s_i + R_i at one random point modulo p = 2^61 - 1 for all eight orbits (a transcription check of how the form
       is READ here: the identities themselves are PROVED, i != 3 by LR8/a1, i = 3 by the Stanage task levi-S3).
   A2  sigma_i = S_i(Q, 1): non-negative integer coefficients, constant term 1; the leading monomials Q2, Q3, Q4, Q8 of sigma_2, sigma_3, sigma_4,
       sigma_8 (single weights, so the tallies minus one bound |sigma_j - 1 - Q_j|); sigma_3 - 1 - Q3 of ep-order 4 (= Q2 Q3);
       the base data at X' = X: u(1) = the Levi variables at w = 1 (explicit polynomials in Q), solving the base system at w3 = 1 with
       lambda_C = 0 (mod p at two random Q; a corollary of the proved Levi identity).
   A3  the node chart: sigma_3 - w3 - R_3 = (1 - w3)(1 - Q3/w3) + Delta_C, Delta_C = (sigma_3 - 1 - Q3) - Q3 (a2 b4 g - 1)/w3 - R3rest;
       the first correction: Delta_C + Q3 y1/w3 = (sigma_3 - 1 - Q3) - Q3 (a2 b4 g - 1 - y1)/w3 - R3rest, y1 = Q2 + Q4 + Q8, and
       sigma_2 sigma_4 sigma_8 - 1 - y1 has ep-order >= 4.
   A4  the arm maps of d8n-lib.wl (phiV2, phiV4, phiV8, phiV1, phiV5) are exact identities for the arm variables of the Levi form; the
       original forms (w2, w1, w4 = the quintic recursion = C1's Phi4, w8, w5 = e_3(f1,f2,f3)/(Q7^2 Q6)); the A1 parameters of the bottom pairs.
   A5  the integrand: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w8) (row 3 of the E8 Cartan matrix), <alpha_3, dX'> = dlog(w3^2/Q3) - dL, L = log(w2 w4 w8).
   A6  the C model and the node-3 derivative.
   Controls (each must be detected): a perturbed R_3 and a wrong b4 normalisation fail the spot check; wrong base data at X' = X fail the base
   system; the model without + Q3 fails A3; a wrong first correction (2 Q2 for Q2) leaves a term of order 3; the v4 map with the y^4 sign flipped,
   the E7-type w4 recursion, the w2 identity without its last term, the v5 map with its cubic term dropped fail A4; the E7-type Cartan row fails A5. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d8n-lib.wl"];
Print["d8n-a.wls   ", DateString[]];

(* ================================================================================================================ *)
section["A0  inputs"];
inputsExpected = {
   {lrData <> "/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   {lrData <> "/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   {lrData <> "/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   {lrData <> "/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   {lrData <> "/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   {lrData <> "/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   {lrData <> "/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   {lrData <> "/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {lr8a1 <> "/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"}};
chk["A0: the ten input files have the expected sha256 (the Levi form proved by LR8/a1 and levi-S3, the group data, the corner table 05571af1)",
  AllTrue[inputsExpected, sha[#[[1]]] === #[[2]] &]];
chk["A0: Cartan matrix of E8 (chain 1-2-3-4-5-6-7, node 8 on 3), marks (2,4,6,5,4,3,2,3), Cart . fw = 1, omega_3 = (10,20,30,24,18,12,6,15)",
  Cart8 == {{2, -1, 0, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0, 0}, {0, 0, 0, -1, 2, -1, 0, 0},
    {0, 0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 0, 2}} && marks8 == {2, 4, 6, 5, 4, 3, 2, 3} && Cart8 . fw8 == IdentityMatrix[8] &&
   fw8[[3]] == {10, 20, 30, 24, 18, 12, 6, 15}];
chk["A0: orbit sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 (|W(E8)|/|W_i|), omega_i in W(omega_i), each orbit duplicate-free and closed under the 8 simple reflections",
  (Length /@ Table[orbitOf[i], {i, 8}]) == orbitSizes8 && AllTrue[Range[8], MemberQ[orbitOf[#], fw8[[#]]] &] &&
   AllTrue[Range[8], Length[Union[orbitOf[#]]] == orbitSizes8[[#]] &] &&
   AllTrue[Range[8], Function[i, Module[{O = orbitOf[i], set}, set = Union[O];
      AllTrue[Range[8], Function[k, Union[O - Outer[Times, (O . Cart8)[[All, k]], UnitVector[8, k]]] === set]]]]]];
chk["A0: the grade-0 part of S_i is s_i = (a1, a2, w3, b4, b3, b2, b1, g)_i, and R_i := S_i(gradeTag -> 1) - s_i has no gradeTag left",
  Table[leviS0[i], {i, 8}] === sOfI && AllTrue[Range[8], FreeQ[leviR[#], gradeTag] &]];
Module[{crs = Table[crOf[i], {i, 8}], kr},
  kr = Table[MinMax[crs[[i, All, 1, posWv]]], {i, 8}];
  Print["  monomial counts ", Length /@ crs, ";  ranges of k = -(w3-exponent): ", kr];
  chk["A0: R_i (W3 -> 1/wv) are polynomials in (a1, a2, b4, b3, b2, b1, g, 1/w3, Q1..Q8) with integer coefficients; 61, 1312, 12133, 3854, 944, 158, 15, 311 monomials",
   AllTrue[Range[8], PolynomialQ[RW[#], RWvars] &] && (Length /@ crs) == {61, 1312, 12133, 3854, 944, 158, 15, 311} && AllTrue[Flatten[crs[[All, All, 2]]], IntegerQ]];
  chk["A0: the w3-exponents of R_1..R_8 lie in {0..-2}, {0..-4}, {0..-6}, {0..-5}, {0..-4}, {0..-3}, {0..-2}, {0..-3} (LR8/a1 L0) and every Q-exponent is >= 0",
   AllTrue[Range[8], kr[[#, 1]] >= 0 && kr[[#, 2]] <= {2, 4, 6, 5, 4, 3, 2, 3}[[#]] &] && AllTrue[Flatten[crs[[All, All, 1, 9 ;; 16]]], # >= 0 &]];
  chk["A0: every monomial of every R_i contains Q3 (m3 >= 1), its Q3-exponent equals its gradeTag-exponent (the alpha_3 grade), and 2 m3 - k >= 1",
   AllTrue[Flatten[crs, 1], #[[1, posQ3]] >= 1 && 2 #[[1, posQ3]] - #[[1, posWv]] >= 1 &] &&
    AllTrue[Range[8], Function[i, Module[{ex = Expand[leviS[i] - leviS0[i]], ml}, ml = If[Head[ex] === Plus, List @@ ex, {ex}];
       AllTrue[ml, Exponent[#, gradeTag] == Exponent[#, Qv[3]] &]]]]];
  chk["A0: grade-one parts: R2 = Q2 Q3 a1 b4 g/w3 + (grade >= 2), R3 = Q3 a2 b4 g/w3 + (grade >= 2) (the symbols R2g1, R3g1 of the library), and the other six as LR8/a1",
   Table[Expand[Total[Select[MonomialList[leviR[i], QQ], Exponent[#, Qv[3]] == 1 &]]], {i, 8}] ===
    Expand[{Qv[1] Qv[2] Qv[3] bS[4] gS/W3, R2g1 /. wv -> 1/W3, R3g1 /. wv -> 1/W3, Qv[3] Qv[4] aS[2] bS[3] gS/W3,
      Qv[3] Qv[4] Qv[5] aS[2] bS[2] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] aS[2] bS[1] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] Qv[7] aS[2] gS/W3, Qv[3] Qv[8] aS[2] bS[4]/W3}] &&
    Table[leviDat[i]["grade1"], {i, 8}] === Table[Expand[Total[Select[MonomialList[leviR[i], QQ], Exponent[#, Qv[3]] == 1 &]]], {i, 8}]];
  chk["A0: ep-orders at |w3| ~ ep (|Q_k| = ep^(2 d_k)): min orders of R_1, R_2, R_4, .., R_8 = 7, 3, 5, 7, 9, 11, 7; R_3 min order 1 (its grade-one term only)",
   Table[Min[monoOrd /@ crs[[i, All, 1]]], {i, {1, 2, 4, 5, 6, 7, 8}}] == {7, 3, 5, 7, 9, 11, 7} && Min[monoOrd /@ crs[[3, All, 1]]] == 1 &&
    Count[monoOrd /@ crs[[3, All, 1]], 1] == 1]];
R3rest = Expand[RW[3] - R3g1];
Module[{cr = crOfPoly[R3rest], o},
  o = monoOrd /@ cr[[All, 1]];
  chk["A0: R3rest := R_3 - Q3 a2 b4 g/w3 has alpha_3 grade >= 2 in every monomial and ep-order >= 9 at |w3| ~ ep (12132 monomials)",
   AllTrue[cr, #[[1, posQ3]] >= 2 &] && Min[o] == 9 && Length[cr] == 12132]];
chk["A0: the arm conventions of the Levi file are those used here: e = (w1, Q1 w2/w1, Q1 Q2 w3/w2), f = (w7, Q7 w6/w7, Q7 Q6 w5/w6, Q7 Q6 Q5 w4/w5, Q7 Q6 Q5 Q4 w3/w4), g = (w8, Q8 w3/w8), b4 = e_4(f)/(Q7^3 Q6^2 Q5)",
  StringContainsQ[leviDat[1]["note"], "e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2"] && StringContainsQ[leviDat[1]["note"], "f5 = Q7 Q6 Q5 Q4 w3/w4"] &&
   StringContainsQ[leviDat[1]["note"], "g1 = w8, g2 = Q8 w3/w8"] && StringContainsQ[leviDat[1]["note"], "b4 = e_4(f)/(Q7^3 Q6^2 Q5)"] &&
   StringContainsQ[leviDat[1]["note"], "b3 = e_3(f)/(Q7^2 Q6)"] && StringContainsQ[leviDat[1]["note"], "a2 = e_2(e)/Q1"]];
(* spot check modulo p (as LR8C1 c8n-a A0) *)
pSpot = 2305843009213693951;
inv[a_] := PowerMod[a, -1, pSpot];
leviArmMod[Qs_, ws_] := Module[{e, f, g},
   e = {ws[[1]], Mod[Qs[[1]] ws[[2]] inv[ws[[1]]], pSpot], Mod[Qs[[1]] Qs[[2]] ws[[3]] inv[ws[[2]]], pSpot]};
   f = {ws[[7]], Mod[Qs[[7]] ws[[6]] inv[ws[[7]]], pSpot], Mod[Qs[[7]] Qs[[6]] ws[[5]] inv[ws[[6]]], pSpot], Mod[Qs[[7]] Qs[[6]] Qs[[5]] ws[[4]] inv[ws[[5]]], pSpot],
     Mod[Qs[[7]] Qs[[6]] Qs[[5]] Qs[[4]] ws[[3]] inv[ws[[4]]], pSpot]};
   g = {ws[[8]], Mod[Qs[[8]] ws[[3]] inv[ws[[8]]], pSpot]};
   {aS[1] -> Mod[Total[e], pSpot], aS[2] -> Mod[SymmetricPolynomial[2, e] inv[Qs[[1]]], pSpot],
    bS[1] -> Mod[Total[f], pSpot], bS[2] -> Mod[SymmetricPolynomial[2, f] inv[Qs[[7]]], pSpot], bS[3] -> Mod[SymmetricPolynomial[3, f] inv[Qs[[7]]^2 Qs[[6]]], pSpot],
    bS[4] -> Mod[SymmetricPolynomial[4, f] inv[Qs[[7]]^3 Qs[[6]]^2 Qs[[5]]], pSpot], gS -> Mod[Total[g], pSpot], W3 -> ws[[3]]}];
SofQwMod[i_, Qs_, ws_] := Module[{m = sigExp[i], lam = orbitOf[i] . Cart8, a, b},
   a = Mod[Times @@ Table[PowerMod[Qs[[k]], m[[All, k]], pSpot], {k, 8}], pSpot];
   b = Mod[Times @@ Table[PowerMod[ws[[k]], lam[[All, k]], pSpot], {k, 8}], pSpot];
   Mod[Total[Mod[a b, pSpot]], pSpot]];
sigMod[i_, Qs_] := Module[{m = sigExp[i]}, Mod[Total[Mod[Times @@ Table[PowerMod[Qs[[k]], m[[All, k]], pSpot], {k, 8}], pSpot]], pSpot]];
evalCRMod[cr_, vals_] := Mod[Total[Map[Mod[#[[2]] Times @@ MapThread[PowerMod[#1, #2, pSpot] &, {vals, #[[1]]}], pSpot] &, cr]], pSpot];
evalRMod[poly_, rules_] := evalCRMod[crOfPoly[poly /. W3 -> 1/wv], Join[baseSyms /. rules, {inv[W3 /. rules]}, QQ /. rules]];
SeedRandom[16102026];
Module[{Qs, ws, rules, d},
  Qs = RandomInteger[{2, pSpot - 1}, 8]; ws = RandomInteger[{2, pSpot - 1}, 8];
  rules = Join[leviArmMod[Qs, ws], Thread[QQ -> Qs]];
  d = Table[Mod[SofQwMod[i, Qs, ws] - (Mod[(sOfI[[i]] /. rules), pSpot] + evalCRMod[crOf[i], Join[baseSyms /. rules, {inv[W3 /. rules]}, QQ /. rules]]), pSpot], {i, 8}];
  Print["  S_i(Q, w) - (s_i + R_i) mod p at a random point: ", d];
  chk["A0: spot check (one random point mod p = 2^61 - 1, all eight orbits, 881760 weights): S_i(Q, w) = s_i + R_i with the arm variables of LR8/a1 (transcription check; the identities are proved elsewhere)", d === Table[0, {8}]];
  ctrl["A0: a perturbed R_3 (Q3 a2/w3^2 added) fails the spot check", Mod[SofQwMod[3, Qs, ws] - (Mod[(W3 /. rules), pSpot] + evalRMod[leviR[3] + Qv[3] aS[2]/W3^2, rules]), pSpot] =!= 0];
  ctrl["A0: the E7-type normalisation b4 = e_4(f)/(Q7^3 Q6^2) (Q5 dropped) fails the spot check for S_4",
   Module[{r2 = rules /. (bS[4] -> v_) :> (bS[4] -> Mod[v Qs[[5]], pSpot])}, Mod[SofQwMod[4, Qs, ws] - (Mod[(bS[4] /. r2), pSpot] + evalCRMod[crOf[4], Join[baseSyms /. r2, {inv[W3 /. r2]}, QQ /. r2]]), pSpot] =!= 0]]];

(* ================================================================================================================ *)
section["A2  sigma_i and the base data at X' = X"];
chk["A2: every exponent vector omega_i - omega is a non-negative integer vector, zero only for omega = omega_i (sigma_i - 1: non-negative integer coefficients, no constant term; the tally bounds |sigma_i - 1| along the path)",
  AllTrue[Range[8], Min[sigExp[#]] >= 0 && Count[sigOrd[#], 0] == 1 &]];
Module[{lead},
  lead[i_] := Module[{o = DeleteCases[sigOrd[i], 0], mn, pos}, mn = Min[o]; pos = Flatten[Position[sigOrd[i], mn]]; {mn, sigExp[i][[pos]]}];
  Print["  leading orders and exponent vectors: sigma_2 ", lead[2], ", sigma_3 ", lead[3], ", sigma_4 ", lead[4], ", sigma_8 ", lead[8]];
  chk["A2: the leading monomial of sigma_j - 1 is the single monomial Q_j for j = 2, 3, 4, 8 (orders 2, 2, 4, 6), so |sigma_j - 1 - Q_j| <= (tally - ep^ord)",
   lead[2] === {2, {UnitVector[8, 2]}} && lead[3] === {2, {UnitVector[8, 3]}} && lead[4] === {4, {UnitVector[8, 4]}} && lead[8] === {6, {UnitVector[8, 8]}}];
  Print["  low parts (ep-order <= 6): sigma_2 = ", sigLow[2, 6], ", sigma_3 = ", sigLow[3, 6], ", sigma_4 = ", sigLow[4, 6], ", sigma_8 = ", sigLow[8, 6]]];
chk["A2: sigma_3 - 1 - Q3 has ep-order 4 along the path, its order-4 part being Q2 Q3 exactly (delta-order 2)",
  Min[DeleteCases[sigOrd[3], 0 | 2]] == 4 && Expand[sigLow[3, 4] - 1 - Qv[3] - Qv[2] Qv[3]] === 0 && Count[sigOrd[3], 2] == 1];
(* u(1): the Levi variables at w = 1 *)
leviVals[Qs_, ws_] := Module[{e, f, g},
   e = {ws[[1]], Qs[[1]] ws[[2]]/ws[[1]], Qs[[1]] Qs[[2]] ws[[3]]/ws[[2]]};
   f = {ws[[7]], Qs[[7]] ws[[6]]/ws[[7]], Qs[[7]] Qs[[6]] ws[[5]]/ws[[6]], Qs[[7]] Qs[[6]] Qs[[5]] ws[[4]]/ws[[5]], Qs[[7]] Qs[[6]] Qs[[5]] Qs[[4]] ws[[3]]/ws[[4]]};
   g = {ws[[8]], Qs[[8]] ws[[3]]/ws[[8]]};
   {aS[1] -> Total[e], aS[2] -> SymmetricPolynomial[2, e]/Qs[[1]], bS[4] -> SymmetricPolynomial[4, f]/(Qs[[7]]^3 Qs[[6]]^2 Qs[[5]]),
    bS[3] -> SymmetricPolynomial[3, f]/(Qs[[7]]^2 Qs[[6]]), bS[2] -> SymmetricPolynomial[2, f]/Qs[[7]], bS[1] -> Total[f], gS -> Total[g]}];
u1 = Expand[Together[baseSyms /. leviVals[QQ, ConstantArray[1, 8]]]];
Print["  u(1) (a1, a2, b4, b3, b2, b1, g) = ", u1];
chk["A2: u(1) is a vector of polynomials in Q with non-negative integer coefficients and constant term 1: a1 = 1 + Q1 + Q1 Q2, a2 = 1 + Q2 + Q1 Q2, b4 = 1 + Q4 + Q4 Q5 + Q4 Q5 Q6 + Q4 Q5 Q6 Q7, b1 = 1 + Q7 + Q6 Q7 + Q5 Q6 Q7 + Q4 Q5 Q6 Q7, g = 1 + Q8",
  AllTrue[u1, PolynomialQ[#, QQ] && AllTrue[CoefficientRules[#, QQ][[All, 2]], IntegerQ[#] && # > 0 &] && (# /. Thread[QQ -> 0]) == 1 &] &&
   Expand[u1[[1]] - (1 + Qv[1] + Qv[1] Qv[2])] === 0 && Expand[u1[[2]] - (1 + Qv[2] + Qv[1] Qv[2])] === 0 &&
   Expand[u1[[3]] - (1 + Qv[4] + Qv[4] Qv[5] + Qv[4] Qv[5] Qv[6] + Qv[4] Qv[5] Qv[6] Qv[7])] === 0 &&
   Expand[u1[[6]] - (1 + Qv[7] + Qv[6] Qv[7] + Qv[5] Qv[6] Qv[7] + Qv[4] Qv[5] Qv[6] Qv[7])] === 0 && Expand[u1[[7]] - (1 + Qv[8])] === 0];
Module[{ok = True, okL = True, Qs, vals, d, bad},
  Do[Qs = RandomInteger[{2, pSpot - 1}, 8];
   vals = Mod[u1 /. Thread[QQ -> Qs], pSpot];
   d = Table[Mod[vals[[j]] + evalCRMod[crOf[baseIdx[[j]]], Join[vals, {1}, Qs]] - sigMod[baseIdx[[j]], Qs], pSpot], {j, 7}];
   If[d =!= Table[0, {7}], ok = False];
   If[Mod[sigMod[3, Qs] - 1 - evalCRMod[crOf[3], Join[vals, {1}, Qs]], pSpot] =!= 0, okL = False], {2}];
  chk["A2: u(1) solves the base system at w3 = 1: u_j(1) + R_{i_j}(u(1), 1) = sigma_{i_j}, j = 1..7 (two random Q mod p; a corollary of the proved Levi identity at w = 1)", ok];
  chk["A2: and lambda_C = sigma_3 - 1 - R_3(u(1), 1) = 0 at X' = X (two random Q mod p)", okL];
  Qs = RandomInteger[{2, pSpot - 1}, 8];
  bad = Mod[(ReplacePart[u1, 1 -> 1 + Qv[1]]) /. Thread[QQ -> Qs], pSpot];
  ctrl["A2: the wrong base data (Q1 Q2 dropped from a1) do not solve the base system", Mod[bad[[1]] + evalCRMod[crOf[1], Join[bad, {1}, Qs]] - sigMod[1, Qs], pSpot] =!= 0]];

(* ================================================================================================================ *)
section["A3  the node chart and its first correction"];
y1 = Qv[2] + Qv[4] + Qv[8];
Module[{lhs, rhs, DeltaC, DeltaC1},
  DeltaC = (s3S - 1 - Qv[3]) - Qv[3] (aS[2] bS[4] gS - 1) wv - R3rest;
  lhs = s3S - 1/wv - RW[3]; rhs = (1 - 1/wv) (1 - Qv[3] wv) + DeltaC;
  chk["A3: sigma_3 - w3 - R_3 = (1 - w3)(1 - Q3/w3) + Delta_C with Delta_C = (sigma_3 - 1 - Q3) - Q3 (a2 b4 g - 1)/w3 - R3rest (identity, sigma_3 a symbol)", Expand[lhs - rhs] === 0];
  chk["A3: Delta_C = (sigma_3 - 1 - Q3) - (R_3 - Q3/w3) (LR8/a1's form)", Expand[DeltaC - ((s3S - 1 - Qv[3]) - (RW[3] - Qv[3] wv))] === 0];
  ctrl["A3: the model (1 - w3) - Q3/w3 (without + Q3) does not give the same identity", Expand[lhs - ((1 - 1/wv) - Qv[3] wv + DeltaC)] =!= 0];
  DeltaC1 = (s3S - 1 - Qv[3]) - Qv[3] (aS[2] bS[4] gS - 1 - y1) wv - R3rest;
  chk["A3: first correction: Delta_C + Q3 y1/w3 = (sigma_3 - 1 - Q3) - Q3 (a2 b4 g - 1 - y1)/w3 - R3rest, y1 = Q2 + Q4 + Q8 (identity)", Expand[DeltaC + Qv[3] y1 wv - DeltaC1] === 0];
  (* at the base point sigma: a2 b4 g - 1 - y1 = sigma_2 sigma_4 sigma_8 - 1 - y1 + (a2 b4 g - sigma_2 sigma_4 sigma_8); the first part has ep-order >= 4 *)
  Module[{low = Expand[sigLow[2, 6] sigLow[4, 6] sigLow[8, 6] - 1 - y1], ordsLow, wrong},
   ordsLow = Map[2 #[[1]] . dd8 &, CoefficientRules[low, QQ]];
   Print["  sigma_2 sigma_4 sigma_8 - 1 - y1 through order 6: ", Select[low, (2 Exponent[#, QQ] . dd8 <= 6) &]];
   chk["A3: sigma_2 sigma_4 sigma_8 - 1 - y1 has ep-order >= 4 (low parts to order 6 exact; the remainders of sigma_2, sigma_4, sigma_8 have orders >= 4, 6, 8)",
    Min[ordsLow] >= 4 && Min[DeleteCases[sigOrd[2], 0 | 2]] >= 4 && Min[DeleteCases[sigOrd[4], 0 | 4]] >= 6 && Min[DeleteCases[sigOrd[8], 0 | 6]] >= 8];
   wrong = Expand[sigLow[2, 6] sigLow[4, 6] sigLow[8, 6] - 1 - (2 Qv[2] + Qv[4] + Qv[8])];
   ctrl["A3: with the wrong first correction 2 Q2 + Q4 + Q8 the difference keeps a term of ep-order 2 (-Q2)", Min[Map[2 #[[1]] . dd8 &, CoefficientRules[wrong, QQ]]] == 2]];
  chk["A3: the first correction at the critical points: -Q3 y1/w3 at w3 = +-r (Q3 = r^2) is -+ r y1 = (the C1 / corner-table c of C-, C+), and the model value there is (1 -+ r)^2",
   Expand[(-Qv[3] y1/W3 /. {W3 -> rS, Qv[3] -> rS^2}) - (cornC["C-"]["c"] /. r -> rS)] === 0 && Expand[(-Qv[3] y1/W3 /. {W3 -> -rS, Qv[3] -> rS^2}) - (cornC["C+"]["c"] /. r -> rS)] === 0 &&
    Expand[((1 - W3) (1 - Qv[3]/W3) /. {W3 -> rS, Qv[3] -> rS^2}) - (1 - rS)^2] === 0]];

(* ================================================================================================================ *)
section["A4  the arm identities"];
wsym = {w1s, w2s, Ws, w4s, w5s, w6s, w7s, w8s};
lvA = leviVals[QQ, wsym];
{a1E, a2E, b4E, b3E, b2E, b1E, gE} = baseSyms /. lvA;
eV = {w1s, Qv[1] w2s/w1s, Qv[1] Qv[2] Ws/w2s};
fV = {w7s, Qv[7] w6s/w7s, Qv[7] Qv[6] w5s/w6s, Qv[7] Qv[6] Qv[5] w4s/w5s, Qv[7] Qv[6] Qv[5] Qv[4] Ws/w4s};
gV = {w8s, Qv[8] Ws/w8s};
zeroQ[x_] := Together[x] === 0;
subsBase = {aS[1] -> a1E, aS[2] -> a2E, bS[1] -> b1E, bS[2] -> b2E, bS[3] -> b3E, bS[4] -> b4E, gS -> gE,
   ia1 -> 1/a1E, ia2 -> 1/a2E, ib3 -> 1/b3E, ib4 -> 1/b4E, ig -> 1/gE, W3 -> Ws, V2 -> w2s/a2E, iV2 -> a2E/w2s, V4 -> w4s/b4E, iV4 -> b4E/w4s};
chk["A4: v2 = w2/a2 satisfies v2 = phiV2(v2) = 1 - beta2/v2 + gamma2/v2^2, beta2 = Q2 w3 a1/a2^2, gamma2 = Q1 Q2^2 w3^2/a2^3 (the cubic arm w2 = a2 - Q2 w3 a1/w2 + Q1 Q2^2 w3^2/w2^2)",
  zeroQ[(phiV2 /. subsBase /. vinv -> a2E/w2s) - w2s/a2E] && zeroQ[w2s - (a2E - Qv[2] Ws a1E/w2s + Qv[1] Qv[2]^2 Ws^2/w2s^2)]];
ctrl["A4: with the Q1 Q2^2 w3^2/w2^2 term dropped the w2 identity fails", ! zeroQ[w2s - (a2E - Qv[2] Ws a1E/w2s)]];
chk["A4: v4 = w4/b4 satisfies v4 = phiV4(v4) (the quintic recursion w4 = b4 - Q4 b3 y + Q4^2 Q5 b2 y^2 - Q4^3 Q5^2 Q6 b1 y^3 + Q4^4 Q5^3 Q6^2 Q7 y^4, y = w3/w4)",
  zeroQ[(phiV4 /. subsBase /. vinv -> b4E/w4s) - w4s/b4E] &&
   zeroQ[w4s - (b4E - Qv[4] b3E (Ws/w4s) + Qv[4]^2 Qv[5] b2E (Ws/w4s)^2 - Qv[4]^3 Qv[5]^2 Qv[6] b1E (Ws/w4s)^3 + Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] (Ws/w4s)^4)]];
chk["A4: phiV4 is LR8C1's node wall map Phi4 divided by b4 (the same recursion as C1's fixed point)",
  Module[{y = W3/w4x}, Together[(bS[4] - Qv[4] bS[3] y + Qv[4]^2 Qv[5] bS[2] y^2 - Qv[4]^3 Qv[5]^2 Qv[6] bS[1] y^3 + Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] y^4)/bS[4] -
      (phiV4 /. {ib4 -> 1/bS[4], vinv -> bS[4]/w4x})] === 0]];
ctrl["A4: the v4 map with the sign of the y^4 term flipped is not an identity", ! zeroQ[((phiV4 - 2 Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] W3^4 ib4^5 vinv^4) /. subsBase /. vinv -> b4E/w4s) - w4s/b4E]];
ctrl["A4: the E7-type w4 recursion (b4 - Q4 b3 y + Q4^2 Q5 b2 y^2 - Q4^3 Q5^2 Q6 y^3) is not an identity",
  ! zeroQ[w4s - (b4E - Qv[4] b3E (Ws/w4s) + Qv[4]^2 Qv[5] b2E (Ws/w4s)^2 - Qv[4]^3 Qv[5]^2 Qv[6] (Ws/w4s)^3)]];
chk["A4: v8 = w8/g satisfies v8 = phiV8(v8) = 1 - beta8/v8, beta8 = Q8 w3/g^2 (w8 = g - Q8 w3/w8)",
  zeroQ[(phiV8 /. subsBase /. vinv -> gE/w8s) - w8s/gE] && zeroQ[w8s - (gE - Qv[8] Ws/w8s)]];
chk["A4: v1 = w1/a1 satisfies v1 = phiV1(v1) = 1 - (Q1 a2 v2/a1^2)/v1 - Q1 Q2 w3/(a1 a2 v2) (w1 = a1 - Q1 w2/w1 - Q1 Q2 w3/w2)",
  zeroQ[(phiV1 /. subsBase /. vinv -> a1E/w1s) - w1s/a1E] && zeroQ[w1s - (a1E - Qv[1] w2s/w1s - Qv[1] Qv[2] Ws/w2s)]];
Module[{N3 = Qv[7]^2 Qv[6], F3, e3F, pp = Qv[5] w4s/w5s, qq = Qv[5] Qv[4] Ws/w4s},
  F3 = Take[fV, 3]; e3F = Times @@ F3;
  chk["A4: w5 = e_3(f1, f2, f3)/(Q7^2 Q6) and p := Q5 w4/w5 = f4/(Q7 Q6), q := Q5 Q4 w3/w4 = f5/(Q7 Q6)",
   zeroQ[e3F/N3 - w5s] && zeroQ[pp - fV[[4]]/(Qv[7] Qv[6])] && zeroQ[qq - fV[[5]]/(Qv[7] Qv[6])]];
  chk["A4: w5 = b3 - b2 (p + q) + (b1 - Q7 Q6 (p + q)) Q6 (p^2 + p q + q^2) + Q7 Q6^2 (p + q) p q (exact)",
   zeroQ[w5s - (b3E - b2E (pp + qq) + (b1E - Qv[7] Qv[6] (pp + qq)) Qv[6] (pp^2 + pp qq + qq^2) + Qv[7] Qv[6]^2 (pp + qq) pp qq)]];
  chk["A4: v5 = w5/b3 satisfies v5 = phiV5(v5)", zeroQ[(phiV5 /. subsBase /. vinv -> b3E/w5s) - w5s/b3E]];
  ctrl["A4: the v5 map with its cubic term Q7 Q6^2 (p + q) p q/b3 dropped is not an identity",
   ! zeroQ[((phiV5 - Expand[Qv[7] Qv[6]^2 ib3 (Qv[5] bS[4] V4 ib3 vinv + Qv[5] Qv[4] W3 ib4 iV4) (Qv[5] bS[4] V4 ib3 vinv) (Qv[5] Qv[4] W3 ib4 iV4)]) /. subsBase /. vinv -> b3E/w5s) - w5s/b3E]]];
chk["A4: the arm products e1 e2 e3 = Q1^2 Q2 w3, f1 .. f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3",
  zeroQ[Times @@ eV - Qv[1]^2 Qv[2] Ws] && zeroQ[Times @@ fV - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] Ws] && zeroQ[Times @@ gV - Qv[8] Ws]];
Module[{x2 = eV[[3]]/eV[[2]], x4 = fV[[5]]/fV[[4]], sb = subsBase},
  chk["A4: E2&E1: x = e3/e2 = Q2 w3 w1/w2^2 = beta2 v1/v2^2, and -e2 e3/(e2 + e3)^2 = -x/(1 + x)^2",
   zeroQ[x2 - Qv[2] Ws w1s/w2s^2] && zeroQ[x2 - (beta2Sym /. sb) (w1s/a1E)/(w2s/a2E)^2] && zeroQ[-eV[[2]] eV[[3]]/(eV[[2]] + eV[[3]])^2 + x2/(1 + x2)^2]];
  chk["A4: E4&E5: x = f5/f4 = Q4 w3 w5/w4^2 = beta4 v5/v4^2, and -f4 f5/(f4 + f5)^2 = -x/(1 + x)^2",
   zeroQ[x4 - Qv[4] Ws w5s/w4s^2] && zeroQ[x4 - (beta4Sym /. sb) (w5s/b3E)/(w4s/b4E)^2] && zeroQ[-fV[[4]] fV[[5]]/(fV[[4]] + fV[[5]])^2 + x4/(1 + x4)^2]];
  chk["A4: p8: -g1 g2/(g1 + g2)^2 = -Q8 w3/g^2 = -beta8", zeroQ[-gV[[1]] gV[[2]]/(gV[[1]] + gV[[2]])^2 + (beta8Sym /. sb)]]];
chk["A4: the map coefficients are polynomials in the bounded symbols with the stated powers of vinv (v2: 1..2, v4: 1..4, v8: 1, v1: 0..1, v5: 0..3)",
  AllTrue[{phiV2, phiV4, phiV8, phiV1, phiV5}, PolynomialQ[Expand[#], Join[armSyms, {vinv}]] &] &&
   (Exponent[Expand[# - 1], vinv] & /@ {phiV2, phiV4, phiV8, phiV1, phiV5}) == {2, 4, 1, 1, 3} &&
   (Exponent[Expand[# - 1], vinv, Min] & /@ {phiV2, phiV4, phiV8, phiV1, phiV5}) == {1, 1, 1, 0, 0}];

(* ================================================================================================================ *)
section["A5  the integrand"];
Module[{row3 = Cart8[[3]], w = Array[ww, 8], mon},
  mon = (1/Qv[3]) Times @@ (w^row3);
  chk["A5: row 3 of the E8 Cartan matrix is (0, -1, 2, -1, 0, 0, 0, -1): e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w8), so <alpha_3, dX'> = dlog(w3^2/Q3) - dL, L = log(w2 w4 w8)",
   row3 === {0, -1, 2, -1, 0, 0, 0, -1} && Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[8])] === 0];
  ctrl["A5: the E7-type monomial (w7 in place of w8) is not e^{<alpha_3, X'>} for E8", Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[7])] =!= 0]];

(* ================================================================================================================ *)
section["A6  the C model and the node-3 derivative"];
Module[{lam = (1 - w) (1 - Qv[3]/w), dd0},
  dd0 = w D[lam, w];
  chk["A6: w dlambda/dw = -w + Q3/w for lambda = (1 - w)(1 - Q3/w)", Together[dd0 - (-w + Qv[3]/w)] === 0];
  chk["A6: lambda = 1 + Q3 + D - 2 Q3/w (D := w dlambda/dw)", Together[lam - (1 + Qv[3] + dd0 - 2 Qv[3]/w)] === 0];
  chk["A6: dlog(w^2/Q3)/dlog lambda = 2 lambda/D", Together[(2/w)/(D[lam, w]/lam) - 2 lam/dd0] === 0];
  chk["A6: the critical points are w = +-r (r^2 = Q3) with values (1 -+ r)^2", Together[(dd0 /. {w -> rr, Qv[3] -> rr^2})] === 0 &&
    Together[(dd0 /. {w -> -rr, Qv[3] -> rr^2})] === 0 && Expand[(lam /. {w -> rr, Qv[3] -> rr^2}) - (1 - rr)^2] === 0 && Expand[(lam /. {w -> -rr, Qv[3] -> rr^2}) - (1 + rr)^2] === 0];
  chk["A6: in zeta = w/r the model is lambda = 1 + r^2 - r (zeta + 1/zeta)", Together[(lam /. {w -> rr zt, Qv[3] -> rr^2}) - (1 + rr^2 - rr (zt + 1/zt))] === 0]];
Module[{lc = s3 - w - rho3[w], dw},
  dw = 1/D[lc, w];
  chk["A6: for lambda_C = sigma_3 - w3 - rho3(w3): dlog w3/dlog lambda_C = -lambda_C/(w3 (1 + rho3'))", Together[(lc/w) dw - (-lc/(w (1 + rho3'[w])))] === 0]];
summaryExit[];
