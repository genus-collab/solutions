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
(* d8n-b.wls [tD] [c1] [c2] [mode] [relaxed] -- agent d3-node (E8, workflow lr8d4, stage D part 1): CERTIFIED bounds for the base and the
   node chart C-+ of E8, the analogue of lem:E6Ilocal (b) and of the node row of (c), with lem:E6Itails (c).  E8 version of the E7 d3n-b.wls.
   EXACT RATIONAL ARITHMETIC in every decision (N[] only prints, and chooses candidate radii that are then verified exactly).
   Arguments: tD (default 8), c1 (default 1/4), c2 (default 1/16), mode: "out" (write data/local-base.m and data/local-C.m if all checks pass),
   "pilot" (no frontier scans, no output), anything else = no output; fifth argument "relaxed": DIAGNOSTIC constants for tD < 8, never with out.
   Notation: ep = e^{-t/2}, delta = ep^2, |Q_k| = ep^(2 dd_k) exactly along the path (dd = (2,1,1,2,1,1,1,3)); eB a certified rational upper bound
   and eL a rational lower bound of e^{-tD/2}; zz = |w3|, YY an upper bound of 1/|w3|; base unknowns (a1, a2, b4, b3, b2, b1, g) (S-index
   1, 2, 4, 5, 6, 7, 8); rho = 1/100 the radius of the base polydisc.  Every majorant is built from the exact Levi form (d8n-a) by replacing
   coefficients by their moduli; it is capped at ep^40 (d8n-lib.wl capEp, valid for ep <= eB, dominance checked in B0b); every claim "for all
   t >= tD" is reduced to polynomials in ep with non-negative coefficients and exponents (monoEpQ: non-decreasing in ep) evaluated at eB.
   B0   eB, eL; the capped majorants and their dominance.
   B1   the base map Psi(u) = sigma - R(u, 1/w3): self-map of {|u_j - 1| <= rho} and contraction for |w3| >= c1 ep, t >= tD; u(1) inside.
   B2   the node-3 equation: the upper root for |lambda_C| >= Lam0 (the unique root in the chart, |w3 + lambda_C| <= nu(|lambda_C|)), and
        |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| for |lambda_C| >= Lamw.
   B3   the node chart c1 ep <= |w3| <= c2/delta: |Delta_C| <= DeltaBar; the arm fixed points v2 (cubic), v4 (quintic recursion), v8
        (quadratic), v1, v5; |L - L0| <= LBar (L = log(w2 w4 w8), L0 = log(sigma2 sigma4 sigma8)); the A1 parameters of the three bottom pairs.
   B3r  the first correction: |Delta_C(w3) + Q3 y1/w3| <= DeltaBar1(|w3|), y1 = Q2 + Q4 + Q8.
   B4   Cauchy bounds of radius 1/2 in log w3.   B4c  the alpha_3-wall points.   B4d  consistency with the C1 polydiscs (LR8C1 c1-node).
   B5   the tail of the C model (lem:E6Itails (c)).
   B6   the offset ranges (relative to level 199) and the frontiers in c1 and c2.
   B7   exact controls (each must be detected).   B8 output. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d8n-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tD = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
c1 = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 1/4];
c2 = If[Length[argsB] >= 3, ToExpression[argsB[[3]]], 1/16];
modeB = If[Length[argsB] >= 4, argsB[[4]], "none"];
writeOut = modeB === "out"; pilot = modeB === "pilot";
relaxed = Length[argsB] >= 5 && argsB[[5]] === "relaxed";
If[relaxed && writeOut, Print["relaxed mode is diagnostic only: no data are written"]; writeOut = False];
rho = 1/100; Lam0 = 2; nu0 = If[relaxed, 101/100, 1001/1000]; Lamw = 4; LamT = 4; nCap = 40;
lipTarget = If[relaxed, 1/100, 1/1000]; ktTarget = If[relaxed, 11/4, 67/25]; sigTarget = If[relaxed, 1/4, 1/2]; etaFactor = If[relaxed, 1/8, 1/4];
Print["d8n-b.wls   ", DateString[], "   tD = ", tD, "   c1 = ", c1, "   c2 = ", c2, "   rho = ", rho, "   Lam0 = ", Lam0, "   nu0 = ", nu0, "   nCap = ", nCap,
  "   mode: ", modeB, If[relaxed, "   (RELAXED, diagnostic)", ""]];
Print["  constants: Lipschitz target ", lipTarget, ", tail constant ", ktTarget, ", offset target ", sigTarget, ", wall-point control factor ", etaFactor];

(* ================================================================================================================ *)
section["B0  eB >= e^{-tD/2} >= eL, and the capped majorants"];
eB = epZero[tD];
eL = Floor[10^9/expBounds[tD/2][[2]]]/10^9;
Print["  eB = ", eB, " = ", N[eB, 10], ";  eL = ", eL, ";  e^{-tD/2} = ", N[Exp[-tD/2], 12]];
chk["B0: e^{-tD/2} < eB (partial sum of the exponential series exceeds 1/eB, all terms positive)", epCertQ[tD, eB]];
chk["B0: eL <= e^{-tD/2} (eL <= 1/(rational upper enclosure of e^{tD/2})) and eL < eB", eL <= 1/expBounds[tD/2][[2]] && eL < eB];
ctrl["B0: eB - 2/10^6 is not certified (the certificate can fail)", ! epCertQ[tD, eB - 2/10^6]];
cap1[p_] := capEp[p, {}, nCap, eB];
capY[p_] := capEp[p, {YY}, nCap, eB];
capMulY[a_, b_] := capMul[a, b, {YY}, nCap, eB];
(* the sigma tallies *)
sdevU = Table[sigDevPoly[baseIdx[[j]]], {j, 7}];                         (* |sigma_{i_j} - 1| <= sdevU_j(ep), exact tally *)
sdev = cap1 /@ sdevU;
sdev3 = cap1[sigDevPoly[3]]; sdev3p = cap1[Expand[sigDevPoly[3] - ep^2]];   (* |sigma_3 - 1 - Q3|: the order-2 weight is alpha_3 alone (d8n-a A2) *)
hsU = {Expand[sigDevPoly[2] - ep^2], Expand[sigDevPoly[4] - ep^4], Expand[sigDevPoly[8] - ep^6]};   (* |sigma_j - 1 - Q_j|, j = 2, 4, 8 (d8n-a A2) *)
hs = cap1 /@ hsU;
(* the Levi majorants: Mj = sup |R_{i_j}| on the polydisc with |1/w3| <= YY; Lj the Lipschitz rows; M3, M3rest *)
MjU = Table[majCR[crOf[baseIdx[[j]]], rho], {j, 7}];
Mj = capY /@ MjU;
Lj = Table[capY[lipCR[crOf[baseIdx[[j]]], rho]], {j, 7}];
M3U = majCR[crOf[3], rho]; M3 = capY[M3U];
R3rest = Expand[RW[3] - R3g1];
M3restU = majCR[crOfPoly[R3rest], rho]; M3rest = capY[M3restU];
Print["  majorant sizes (terms): Mj ", Length[CoefficientRules[#, {ep, YY}]] & /@ Mj, ", M3 ", Length[CoefficientRules[M3, {ep, YY}]], ", M3rest ", Length[CoefficientRules[M3rest, {ep, YY}]], tmL[]];
chk["B0: all majorants Mj, Lj, M3, M3rest are polynomials in (ep, YY), and sdev, sdev3, sdev3p, hs polynomials in ep, with non-negative rational coefficients",
  AllTrue[Join[Mj, Lj, {M3, M3rest}], nonNegPolyQ[#, {ep, YY}] &] && AllTrue[Join[sdev, {sdev3, sdev3p}, hs], nonNegPolyQ[#, {ep}] &] &&
   AllTrue[Join[sdevU, hsU, {Expand[sigDevPoly[3] - ep^2]}], nonNegPolyQ[#, {ep}] &]];
(* dominance of the caps: for every power of YY, the capped coefficient of ep^nCap is >= sum_{n > nCap} K_n eB^(n - nCap), and the lower
   coefficients are equal; then capped >= uncapped for 0 < ep <= eB term by term *)
capDomQ[u_, c_, oth_] := Module[{cu = CoefficientRules[Expand[u], Join[{ep}, oth]], cc = Association[CoefficientRules[Expand[c], Join[{ep}, oth]]], grp},
   grp = GroupBy[cu, Rest[#[[1]]] &];
   AllTrue[Keys[grp], Function[k, Module[{lo = Select[grp[k], #[[1, 1]] <= nCap &], hi = Select[grp[k], #[[1, 1]] > nCap &]},
       AllTrue[lo, (If[#[[1, 1]] == nCap, Lookup[cc, Key[#[[1]]], 0] >= #[[2]] + Total[(#[[2]] eB^(#[[1, 1]] - nCap)) & /@ hi], Lookup[cc, Key[#[[1]]], 0] == #[[2]]]) &] &&
        (hi === {} || Lookup[cc, Key[Join[{nCap}, k]], 0] >= Total[(#[[2]] eB^(#[[1, 1]] - nCap)) & /@ hi] + Total[Select[lo, #[[1, 1]] == nCap &][[All, 2]]])]]]];
chk["B0b: the capped majorants dominate the uncapped ones on 0 < ep <= eB (exact coefficient comparison: sdev, sdev3, sdev3p, hs, Mj, M3, M3rest)",
  AllTrue[Range[7], capDomQ[sdevU[[#]], sdev[[#]], {}] &] && capDomQ[sigDevPoly[3], sdev3, {}] && capDomQ[Expand[sigDevPoly[3] - ep^2], sdev3p, {}] &&
   AllTrue[Range[3], capDomQ[hsU[[#]], hs[[#]], {}] &] && AllTrue[Range[7], capDomQ[MjU[[#]], Mj[[#]], {YY}] &] && capDomQ[M3U, M3, {YY}] && capDomQ[M3restU, M3rest, {YY}]];
ctrl["B0b: the cap of sigma_3's tally lowered by 10% at ep^nCap fails the dominance test",
  ! capDomQ[sigDevPoly[3], Expand[sdev3 - (1/10) Coefficient[sdev3, ep, nCap] ep^nCap], {}]];

(* ================================================================================================================ *)
section["B1  the base map: self-map and contraction for |w3| >= c1 e^{-t/2}"];
b1Check[cc_] := Module[{inn, lip, mono, vIn, vLip},
   inn = Table[Expand[(sdev[[j]] + Mj[[j]]) /. YY -> 1/(cc ep)], {j, 7}];
   lip = Table[Expand[Lj[[j]] /. YY -> 1/(cc ep)], {j, 7}];
   mono = AllTrue[Join[inn, lip], monoEpQ];
   vIn = inn /. ep -> eB; vLip = lip /. ep -> eB;
   <|"mono" -> mono, "in" -> vIn, "lip" -> vLip, "ok" -> (mono && Max[vIn] < rho && Max[vLip] < 1)|>];
B1 = b1Check[c1];
Print["  sup |Psi_j - 1| on the polydisc, |w3| >= c1 e^{-t/2}, t >= tD (a1, a2, b4, b3, b2, b1, g): ", sci /@ B1["in"]];
Print["  Lipschitz rows (sum_l sup |dR_j/du_l|): ", sci /@ B1["lip"]];
chk["B1: every majorant (|sigma_j - 1| + sup |R_j|, and the Lipschitz rows) at |w3| = c1 ep is a polynomial in ep with non-negative rational coefficients and non-negative exponents (so the values at eB bound all t >= tD and all |w3| >= c1 e^{-t/2})", B1["mono"]];
chk["B1: Psi maps the polydisc {|u_j - 1| <= 1/100} into {|u_j - 1| <= rhoStar}, rhoStar = " <> sci[Max[B1["in"]]] <> " < 1/100, for all |w3| >= c1 e^{-t/2}, t >= tD", Max[B1["in"]] < rho];
LipB1 = Max[B1["lip"]];
chk["B1: Psi is a contraction in the max norm with Lipschitz constant <= " <> sci[LipB1] <> " (< " <> ToString[InputForm[lipTarget]] <> ")", LipB1 < lipTarget];
leviVals1[Qs_] := Module[{e, f, g},
   e = {1, Qs[[1]], Qs[[1]] Qs[[2]]}; f = {1, Qs[[7]], Qs[[7]] Qs[[6]], Qs[[7]] Qs[[6]] Qs[[5]], Qs[[7]] Qs[[6]] Qs[[5]] Qs[[4]]}; g = {1, Qs[[8]]};
   Expand[Together[{Total[e], SymmetricPolynomial[2, e]/Qs[[1]], SymmetricPolynomial[4, f]/(Qs[[7]]^3 Qs[[6]]^2 Qs[[5]]),
      SymmetricPolynomial[3, f]/(Qs[[7]]^2 Qs[[6]]), SymmetricPolynomial[2, f]/Qs[[7]], Total[f], Total[g]}]]];
u1 = leviVals1[QQ];                                                        (* u(1) of d8n-a A2 (the Levi variables at w = 1) *)
u1dev = Table[qMaj[u1[[j]] - 1] /. ep -> eB, {j, 7}];
chk["B1: the base data at X' = X (w3 = 1), u(1), lie in the polydisc: max |u_j(1) - 1| <= " <> sci[Max[u1dev]] <> " < 1/100 (so the fibre's base data along every path in the chart from X' = X are the fixed point u(w3))",
  Max[u1dev] < rho && AllTrue[u1, PolynomialQ[#, QQ] &]];
eJ = Table[sdev[[j]] + Mj[[j]], {j, 7}];                                   (* |u_j - 1| <= eJ_j(ep, YY) *)
Print["  leading forms at fixed |w3| (YY = 1/|w3|): |u_j - sigma_j| <= ", Table[Normal[Series[Mj[[j]] /. YY -> 1/zz, {ep, 0, minEpExp[Mj[[j]] /. YY -> 1]}]], {j, 7}]];

(* ================================================================================================================ *)
section["B2  node 3: the upper root for |lambda_C| >= Lam0, and its derivative"];
nuLow = Expand[1 + sdev3 + (M3 /. YY -> 1/(c1 ep))];
nuOfL[LL_] := 1 + sdev3 + (M3 /. YY -> 1/(LL - nu0));
Zmin = Lam0 - nu0;
nuLowB = nuLow /. ep -> eB;
Module[{n1 = Expand[nuOfL[Lam0]], n2, kap, okR},
  n2 = Expand[1 + sdev3 + (M3 /. YY -> 1/(Lam0 - nuLowB))];
  kap = Expand[2 (M3 /. YY -> 2/Zmin)/Zmin];
  okR = monoEpQ[nuLow - 1] && monoEpQ[n1 - 1] && monoEpQ[n2 - 1] && monoEpQ[kap];
  Print["  nuLow (any chart root) <= ", N[nuLowB, 10], ";  nu(Lam0) <= ", N[n1 /. ep -> eB, 10], ";  refined bound for a chart root at |lambda_C| >= Lam0: ", N[n2 /. ep -> eB, 10],
   ";  contraction constant kappa <= ", sci[kap /. ep -> eB]];
  chk["B2: monotonicity: nuLow - 1, nu(Lam0) - 1, the refined bound - 1 and kappa are polynomials in ep with non-negative coefficients and exponents", okR];
  chk["B2: every root of the node-3 equation in the chart (|w3| >= c1 e^{-t/2}) has |w3 + lambda_C| <= nuLow, and for |lambda_C| >= Lam0 = 2 it lies in the disc D = {|w3 + lambda_C| <= nu0 = " <> ToString[InputForm[nu0]] <> "} (refined bound <= nu0)",
   (n2 /. ep -> eB) <= nu0 && Lam0 - nuLowB > c1 eB];
  chk["B2: the map Z -> sigma_3 - lambda_C - R_3(u(Z), 1/Z) sends D into itself (nu(Lam0) <= nu0) and contracts with kappa = 2 M_3(2/Zmin)/Zmin <= 1/2 (Cauchy on discs of radius |Z|/2 >= Zmin/2 >= c1 e^{-t/2}); so for |lambda_C| >= 2 the node-3 equation has exactly one root in the chart (the upper root)",
   (n1 /. ep -> eB) <= nu0 && (kap /. ep -> eB) <= 1/2 && Zmin/2 >= c1 eB];
  nuAtLam0 = n1 /. ep -> eB; kapB2 = kap /. ep -> eB; nuRefB2 = n2 /. ep -> eB];
pOfL[LL_] := 2 (M3 /. YY -> 2/(LL - nu0))/(LL - nu0);
DwOf[LL_] := Module[{q = nuOfL[LL]/LL, p = pOfL[LL]}, (q + p + q p)/((1 - q) (1 - p))];
Module[{qv = nuOfL[Lamw]/Lamw /. ep -> eB, pv = pOfL[Lamw] /. ep -> eB, Kw},
  Kw = Lamw DwOf[Lamw] /. ep -> eB;
  Print["  at |lambda_C| = Lamw = 4: q = ", N[qv, 8], ", p = ", sci[pv], ";  Kw = Lamw Dw(Lamw) = ", N[Kw, 8]];
  chk["B2: monotonicity of the derivative bound in ep: nu(Lamw) - 1 and p(Lamw) are polynomials in ep with non-negative coefficients and exponents",
   monoEpQ[Expand[nuOfL[Lamw] - 1]] && monoEpQ[Expand[pOfL[Lamw]]]];
  chk["B2: |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| with Kw = " <> ToString[N[rndUp[Kw, 6], 6]] <> " for |lambda_C| >= 4, all t >= tD (q, p < 1)", qv < 1 && pv < 1 && Kw < 2];
  KwB2 = rndUp[Kw, 6]];
nuSym = Expand[1 + sdev3] + (M3 /. YY -> 1/(LL - nu0));
Module[{LLlo = expBounds[tD/2][[1]], v},
  v = nuSym /. {LL -> LLlo, ep -> eB};
  Print["  nu(e^{t/2}) <= ", N[v, 10], " for all t >= tD (E6: 1.00035; E7: 1.000342)"];
  If[! relaxed, chk["B2: for |lambda_C| >= e^{t/2}: |w3 + lambda_C| <= nu(e^{t/2}) <= 1.00035 (the E6 constant), all t >= tD", v <= 100035/100000 && monoEpQ[Expand[(nuSym /. LL -> LLlo) - 1]]]];
  nuHalf = v];
Print["  nu(|lambda_C|) leading: 1 + ", Normal[Series[(nuSym - 1) /. LL -> 1/ii + nu0, {ep, 0, 4}]] /. ii -> 1/(LL - nu0)];

(* ================================================================================================================ *)
section["B3  the node chart: c1 e^{-t/2} <= |w3| <= c2 e^t"];
(* ---- Delta_C (valid for all |w3| >= c1 ep), in YY = 1/|w3| ---- *)
eY = {eJ[[2]], eJ[[3]], eJ[[7]]};                                          (* a2, b4, g *)
s248 = {sdev[[2]], sdev[[3]], sdev[[7]]};
E248Y = capY[Expand[capMulY[capMulY[1 + eY[[1]], 1 + eY[[2]]], 1 + eY[[3]]] - 1]];     (* >= |a2 b4 g - 1| *)
DeltaBarY = capY[Expand[sdev3p + ep^2 YY E248Y + M3rest]];
DeltaBar = DeltaBarY /. YY -> 1/zz;
Module[{dlo = Expand[(DeltaBarY /. YY -> 1/(c1 ep))/ep^3]},
  chk["B3: DeltaBar is a polynomial in (ep, 1/|w3|) with non-negative coefficients (non-increasing in |w3|), and DeltaBar(c1 ep)/ep^3 is a polynomial in ep with non-negative coefficients and exponents: |Delta_C(w3)| <= DeltaBar(|w3|) <= KDelta e^{-3t/2} for all |w3| >= c1 e^{-t/2}, t >= tD",
   nonNegPolyQ[DeltaBarY, {ep, YY}] && monoEpQ[dlo]];
  KDelta = rndUp[dlo /. ep -> eB, 6];
  Print["  KDelta = ", N[KDelta, 6], ";  DeltaBar at |w3| = c1 ep, ep, 1, 1/ep (t = tD, ep = eB): ", sci /@ ({DeltaBar /. zz -> c1 eB, DeltaBar /. zz -> eB, DeltaBar /. zz -> 1, DeltaBar /. zz -> 1/eB} /. ep -> eB)]];
Print["  DeltaBar leading at fixed |w3|: ", Collect[Normal[Series[DeltaBar, {ep, 0, 5}]], ep, Simplify]];
(* ---- the arm maps: coefficient bounds from the bounded symbols (d8n-lib.wl), radii at the top end ---- *)
radiusTop[cfT_] := Module[{g, lo, hi, a, b, m1, m2},
   g[x_?NumericQ] := N[imgG[cfT, x] - x, 40];
   a = 0; b = 499/1000;
   Do[m1 = a + (b - a)/3; m2 = b - (b - a)/3; If[g[m1] < g[m2], b = m2, a = m1], {120}];
   If[g[(a + b)/2] >= 0, Return[1/2]];
   lo = 0; hi = (a + b)/2;
   Do[If[g[(lo + hi)/2] > 0, lo = (lo + hi)/2, hi = (lo + hi)/2], {150}];
   Min[1/2, rndUp[hi (1 + 10^-6), 8]]];
cfOf[phi_, t2_, t4_] := armCoefBounds[phi, armSymBounds[rho, t2, t4]];
cf2 = cfOf[phiV2, 0, 0]; cf4 = cfOf[phiV4, 0, 0]; cf8 = cfOf[phiV8, 0, 0];      (* free of V2, V4 *)
Print["  coefficient bounds: v2 ", cf2, ";  v4 ", cf4, ";  v8 ", cf8];
B2c = cf2[[2]]; B4c = cf4[[2]]; B8c = cf8[[2]];                                   (* the bounds of |beta2|, |beta4|, |beta8| *)
chk["B3: the coefficient bounds of beta2, beta4, beta8 are the majorants of the symbols beta2Sym, beta4Sym, beta8Sym",
  Expand[B2c - majBounded[beta2Sym, armSymBounds[rho, 0, 0]]] === 0 && Expand[B4c - majBounded[beta4Sym, armSymBounds[rho, 0, 0]]] === 0 &&
   Expand[B8c - majBounded[beta8Sym, armSymBounds[rho, 0, 0]]] === 0];
LbBaseY = Sum[ups[Mj[[j]]/(1 - sdev[[j]])], {j, {2, 3, 7}}];                 (* the base part of LBar, in YY = 1/|w3| *)
LbBase = LbBaseY /. YY -> 1/zz;
baseLo = Table[{Expand[Mj[[j]] /. YY -> 1/(c1 ep)], sdev[[j]]}, {j, {2, 3, 7}}];
baseLoVals = Table[(b[[1]]/(1 - b[[2]])) /. ep -> eB, {b, baseLo}];
b3Certify[cc_] := Module[{topC, numT, t2, t4, t8, t1, t5, cf1, cf5, x2, x4, x8, x1, x5, maps, okMaps, rows = {}, LbArm, LBar, argsTop, vals, Lsup,
    xE21, xE45, lamE21, lamE45, lamP8, okA1},
   topC[e_] := Expand[e /. zz -> cc/ep^2];
   numT[e_] := e /. zz -> cc/eB^2 /. ep -> eB;
   t2 = radiusTop[numT /@ cf2]; t4 = radiusTop[numT /@ cf4]; t8 = radiusTop[numT /@ cf8];
   x2 = imgG[cf2, t2]; x4 = imgG[cf4, t4]; x8 = imgG[cf8, t8];
   cf1 = cfOf[phiV1, t2, t4]; cf5 = cfOf[phiV5, t2, t4];
   t1 = radiusTop[numT /@ cf1]; t5 = radiusTop[numT /@ cf5];
   x1 = imgG[cf1, t1]; x5 = imgG[cf5, t5];
   maps = {{"v2", cf2, t2}, {"v4", cf4, t4}, {"v8", cf8, t8}, {"v1", cf1, t1}, {"v5", cf5, t5}};
   okMaps = True;
   Do[Module[{imT = topC[imgG[m[[2]], m[[3]]]], liT = topC[lipG[m[[2]], m[[3]]]], okm},
      okm = monoEpQ[imT] && monoEpQ[liT] && m[[3]] < 1/2 && (imT /. ep -> eB) <= m[[3]] && (liT /. ep -> eB) < 1 &&
        AllTrue[m[[2]], nonNegPolyQ[#, {ep, zz}] &];
      AppendTo[rows, {m[[1]], N[m[[3]], 6], N[(imT /. ep -> eB)/m[[3]], 6], sci[liT /. ep -> eB], okm}];
      okMaps = okMaps && okm], {m, maps}];
   LbArm = {ups[x2], ups[x4], ups[x8]};
   LBar = LbBase + Total[LbArm];
   argsTop = topC /@ {x2, x4, x8};
   vals = Join[baseLoVals, argsTop /. ep -> eB];
   Lsup = rndUp[Total[ups /@ vals], 6];
   xE21 = B2c (1 + x1)/(1 - x2)^2; xE45 = B4c (1 + x5)/(1 - x4)^2;
   lamE21 = xE21/(1 - xE21)^2; lamE45 = xE45/(1 - xE45)^2; lamP8 = B8c;
   okA1 = (topC[xE21] /. ep -> eB) < 1 && (topC[xE45] /. ep -> eB) < 1 && monoEpQ[topC[B2c]] && monoEpQ[topC[B4c]] && monoEpQ[topC[B8c]];
   <|"c2" -> cc, "rows" -> rows, "okMaps" -> okMaps, "tau" -> <|"v1" -> t1, "v2" -> t2, "v4" -> t4, "v5" -> t5, "v8" -> t8|>,
     "x" -> <|"v1" -> x1, "v2" -> x2, "v4" -> x4, "v5" -> x5, "v8" -> x8|>, "cf" -> <|"v1" -> cf1, "v2" -> cf2, "v4" -> cf4, "v5" -> cf5, "v8" -> cf8|>,
     "LbArm" -> LbArm, "LBar" -> LBar,
     "monoL" -> (AllTrue[Flatten[baseLo], monoEpQ] && AllTrue[argsTop, monoEpQ]), "vals" -> vals, "okL" -> (Max[vals] < 1), "Lsup" -> Lsup,
     "A1" -> <|"E2&E1 |e3/e2|" -> xE21, "E2&E1 |lamEx|" -> lamE21, "E4&E5 |f5/f4|" -> xE45, "E4&E5 |lamEx|" -> lamE45, "p8 |lamEx|" -> lamP8|>,
     "A1top" -> {topC[xE21] /. ep -> eB, topC[xE45] /. ep -> eB, topC[lamP8] /. ep -> eB}, "okA1" -> okA1,
     "ok" -> (okMaps && Max[vals] < 1 && AllTrue[Flatten[baseLo], monoEpQ] && AllTrue[argsTop, monoEpQ] && okA1)|>];
B3 = b3Certify[c2];
Print["  {map, radius, image/radius at the top end, Lipschitz, ok}: ", B3["rows"]];
Print["  coefficient bounds: v1 ", B3["cf"]["v1"], ";  v5 ", Short[B3["cf"]["v5"], 5]];
chk["B3: the arm maps for v2 = w2/a2 (cubic), v4 = w4/b4 (quintic recursion), v8 = w8/g (quadratic), and v1 = w1/a1, v5 = w5/b3, map their discs into themselves and contract, for all c1 e^{-t/2} <= |w3| <= c2 e^t, t >= tD (coefficient bounds polynomials in (ep, |w3|) with non-negative coefficients; at |w3| = c2 e^t polynomials in ep with non-negative exponents)", B3["okMaps"]];
chk["B3: LBar monotonicity: the base arguments M_j/(1 - sdev_j) at |w3| = c1 ep and the arm arguments x2, x4, x8 at |w3| = c2 e^t are built from polynomials in ep with non-negative coefficients and exponents (base parts non-increasing, arm parts non-decreasing in |w3|)", B3["monoL"]];
Print["  arguments of ups at the range ends (t = tD): base (a2, b4, g) ", sci /@ B3["vals"][[1 ;; 3]], ", arms (v2, v4, v8) ", sci /@ B3["vals"][[4 ;; 6]]];
chk["B3: validity of the logarithm bounds: every argument of ups is <= 1/2 on the whole range, all t >= tD", Max[B3["vals"]] <= 1/2];
LsupB3 = B3["Lsup"]; LBar = B3["LBar"]; LbArm = B3["LbArm"];
chk["B3: t-independent bound: |L - L0| <= LBar <= LBarSup := " <> ToString[N[LsupB3, 6]] <> " on the whole range c1 e^{-t/2} <= |w3| <= c2 e^t, all t >= tD (base parts at the lower end plus arm parts at the upper end)", LsupB3 < 1/10];
Print["  LBar at |w3| = c1 ep, ep, 1, 10, 1/(16 delta), c2/delta (t = tD): ", sci /@ ((LBar /. ep -> eB /. zz -> #) & /@ {c1 eB, eB, 1, 10, 1/(16 eB^2), c2/eB^2})];
Print["  LBar leading at fixed |w3|: ", Collect[Normal[Series[LBar, {ep, 0, 4}]], ep, Simplify]];
Print["  at the top end (t = tD): |e3/e2| <= ", sci[B3["A1top"][[1]]], ", |f5/f4| <= ", sci[B3["A1top"][[2]]], ", |lamEx_p8| <= ", sci[B3["A1top"][[3]]],
  ";  |lamEx_{E2&E1}| <= ", sci[B3["A1"]["E2&E1 |lamEx|"] /. zz -> c2/eB^2 /. ep -> eB], ", |lamEx_{E4&E5}| <= ", sci[B3["A1"]["E4&E5 |lamEx|"] /. zz -> c2/eB^2 /. ep -> eB]];
chk["B3: the A1 parameters of the three arms at the bottom are bounded on the whole range (|e3/e2| < 1/10, |f5/f4| < 1/10 at the top end; monotone)", B3["okA1"] && Max[B3["A1top"]] < 1/10];
startCheck[res_] := Module[{dv = Table[Module[{m = qMaj[u1[[j]] - 1] /. ep -> eB}, m/(1 - m)], {j, {1, 2, 3, 4, 7}}], tv},
   (* u(1) entries (a1, a2, b4, b3, g) <-> (v1, v2, v4, v5, v8): at X' = X all w_j = 1, so v = 1/u(1) *)
   tv = {res["tau"]["v1"], res["tau"]["v2"], res["tau"]["v4"], res["tau"]["v5"], res["tau"]["v8"]};
   <|"dv" -> dv, "tau" -> tv, "ok" -> And @@ Thread[dv <= tv]|>];
Module[{sc = startCheck[B3]},
  Print["  at X' = X: |v_j(1) - 1| <= ", sci /@ sc["dv"], " against the radii ", sci /@ sc["tau"], "  (v1, v2, v4, v5, v8)"];
  chk["B3: at X' = X the true arm data v_j(1) = 1/u_j(1) lie in their discs (|v_j(1) - 1| <= tau_j, all t >= tD), so the continuation from X' = X identifies the arm data with the fixed points on the whole chart", sc["ok"]]];

(* ================================================================================================================ *)
section["B3r  the first correction of Delta_C: |Delta_C(w3) + Q3 y1/w3| <= DeltaBar1(|w3|), y1 = Q2 + Q4 + Q8"];
(* Delta_C + Q3 y1/w3 = (sigma_3 - 1 - Q3) - Q3 (a2 b4 g - 1 - y1)/w3 - R3rest (d8n-a A3);
   |a2 b4 g - 1 - y1| <= |sigma2 sigma4 sigma8 - 1 - y1| + |a2 b4 g - sigma2 sigma4 sigma8|
     <= [hs2 + hs4 + hs8 + (1+s2)(1+s4)(1+s8) - 1 - s2 - s4 - s8] + [(1+e2)(1+e4)(1+e8) - (1+s2)(1+s4)(1+s8)] *)
(* both cross-term majorants are evaluated from FORMAL polynomials with non-negative coefficients (each monomial a capped product of capped
   majorants, hence an upper bound for ep <= eB):  Csym = (1+S2)(1+S4)(1+S8) - 1 - S2 - S4 - S8,  Dsym = (1+S2+N2)(1+S4+N4)(1+S8+N8) - (1+S2)(1+S4)(1+S8) *)
evalNonNeg[psym_, syms_, vals_, capf_] := Module[{cr = CoefficientRules[Expand[psym], syms]},
   If[! AllTrue[cr[[All, 2]], (IntegerQ[#] && # >= 0) &], Print["evalNonNeg: a negative coefficient"]; Abort[]];
   Total[Map[#[[2]] Fold[capf, 1, Flatten[MapThread[ConstantArray[#1, #2] &, {vals, #[[1]]}], 1]] &, cr]]];
Csym = Expand[(1 + S2f) (1 + S4f) (1 + S8f) - 1 - S2f - S4f - S8f];
Dsym = Expand[(1 + S2f + N2f) (1 + S4f + N4f) (1 + S8f + N8f) - (1 + S2f) (1 + S4f) (1 + S8f)];
rest248 = cap1[Expand[Total[hs] + evalNonNeg[Csym, {S2f, S4f, S8f}, s248, capEp[Expand[#1 #2], {}, nCap, eB] &]]];
diff248Y = capY[evalNonNeg[Dsym, {S2f, S4f, S8f, N2f, N4f, N8f}, Join[s248, {Mj[[2]], Mj[[3]], Mj[[7]]}], capMulY]];
chk["B3r: Csym and Dsym have non-negative integer coefficients (19 monomials in Dsym, each containing an N-factor)",
  AllTrue[CoefficientRules[Csym, {S2f, S4f, S8f}][[All, 2]], # > 0 &] && Length[CoefficientRules[Dsym, {S2f, S4f, S8f, N2f, N4f, N8f}]] == 19 &&
   AllTrue[CoefficientRules[Dsym, {S2f, S4f, S8f, N2f, N4f, N8f}], #[[2]] > 0 && Total[#[[1, 4 ;; 6]]] >= 1 &]];
DeltaBar1Y = capY[Expand[sdev3p + ep^2 YY (rest248 + diff248Y) + M3rest]];
DeltaBar1 = DeltaBar1Y /. YY -> 1/zz;
Module[{d1lo = Expand[(DeltaBar1Y /. YY -> 1/(c1 ep))/ep^4], okNN},
  okNN = nonNegPolyQ[rest248, {ep}] && nonNegPolyQ[DeltaBar1Y, {ep, YY}] && minEpExp[rest248] >= 4;
  (* diff248Y >= 0 coefficientwise is not needed: it is a difference of majorants, bounded below by 0 at every point; check its coefficients *)
  chk["B3r: rest248 (>= |sigma2 sigma4 sigma8 - 1 - y1|) is a polynomial in ep with non-negative coefficients and ep-order >= 4; DeltaBar1 a polynomial in (ep, 1/|w3|) with non-negative coefficients",
   okNN && nonNegPolyQ[diff248Y, {ep, YY}]];
  chk["B3r: DeltaBar1(c1 ep)/ep^4 is a polynomial in ep with non-negative exponents: |Delta_C + Q3 y1/w3| <= DeltaBar1(|w3|) <= K1Delta e^{-2t} for all |w3| >= c1 e^{-t/2}, t >= tD", monoEpQ[d1lo]];
  K1Delta = rndUp[d1lo /. ep -> eB, 6];
  Print["  K1Delta = ", N[K1Delta, 6], ";  DeltaBar1 at |w3| = c1 ep, ep, 1 (t = tD): ", sci /@ ({DeltaBar1 /. zz -> c1 eB, DeltaBar1 /. zz -> eB, DeltaBar1 /. zz -> 1} /. ep -> eB),
   ";  |Q3 y1/w3| <= ", sci[(eB^2 (eB^2 + eB^4 + eB^6))/(c1 eB)], " at |w3| = c1 ep"]];
Print["  DeltaBar1 leading at fixed |w3|: ", Collect[Normal[Series[DeltaBar1, {ep, 0, 6}]], ep, Simplify]];

(* ================================================================================================================ *)
section["B4  Cauchy bounds (radius 1/2 in log w3)"];
chk["B4: e^{1/2} <= 33/20 (rational enclosure), so a disc of radius 1/2 in log w3 about |w3| = z lies in 20 z/33 <= |w'| <= 33 z/20", expBounds[1/2][[2]] <= 33/20];
dDeltaBar = 2 (DeltaBar /. zz -> 20 zz/33);
dLBar = 2 ((LbBase /. zz -> 20 zz/33) + (Total[LbArm] /. zz -> 33 zz/20));
Print["  for (33/20) c1 e^{-t/2} <= |w3| <= (20/33) c2 e^t:  |dDelta_C/dlog w3| <= 2 DeltaBar(20|w3|/33),  |d(L - L0)/dlog w3| <= 2 (LBarBase(20|w3|/33) + LBarArms(33|w3|/20))"];
chk["B4: the Cauchy range is non-empty for all t >= tD", (33/20) c1 eB < (20/33) c2/eB^2];

(* ================================================================================================================ *)
section["B4c  the alpha_3-wall points (the critical points of the node) in the chart"];
(* zeta = w3/r.  The wall of alpha_3: w3^2 = Q3 w2 w4 w8 (d8n-a A5), i.e. zeta^2 = e^L, L = log(w2 w4 w8) = L0 + (L - L0); |L0| <= ups(s248M).
   As E7 (d3n-b B4c): every wall point has 1/2 <= |zeta| <= 2; there |L| <= lCrit, so |zeta^2 - 1| <= eta := e^{lCrit} - 1; on
   D_pm = {|zeta -+ 1| <= eta}, T(zeta) = pm e^{L(r zeta)/2} is a self-map and a contraction (Cauchy bound on discs of radius 1/4 in log w3). *)
s248M = capEp[Expand[(1 + s248[[1]]) (1 + s248[[2]]) (1 + s248[[3]]) - 1], {}, nCap, eB];
Module[{l0, l1, lAll, lCrit, eta, Tp, mono},
  mono = monoEpQ[s248M] && AllTrue[Table[Expand[Mj[[j]] /. YY -> 2/ep], {j, {2, 3, 7}}], monoEpQ] && AllTrue[sdev, monoEpQ] &&
    AllTrue[Expand[# /. zz -> 2 ep] & /@ {B3["x"]["v2"], B3["x"]["v4"], B3["x"]["v8"]}, monoEpQ];
  l0 = rndUp[ups[s248M /. ep -> eB], 10];
  l1 = rndUp[(LbBase /. zz -> eB/2 /. ep -> eB) + (Total[LbArm] /. zz -> 2 eB /. ep -> eB), 10];
  lAll = l0 + LsupB3; lCrit = l0 + l1;
  eta = rndUp[expBounds[lCrit][[2]] - 1, 10];
  Tp = expBounds[lCrit/2][[2]] 4 l1/(2 (1 - eta));
  Print["  |L0| <= ", sci[l0], ";  |L - L0| on 1/2 <= |zeta| <= 2: <= ", sci[l1], ";  on the whole chart |L| <= ", N[lAll, 6], ";  eta = e^{lCrit} - 1 <= ", sci[eta], ";  |T'| <= ", sci[Tp]];
  chk["B4c: monotonicity: |sigma2 sigma4 sigma8 - 1| <= s248M, and the arguments of the L parts at |w3| = ep/2 (base) and |w3| = 2 ep (arms), are polynomials in ep with non-negative coefficients and exponents (ups increasing)", mono];
  chk["B4c: every alpha_3-wall point in the chart has 1/2 <= |zeta| <= 2 (e^{lAll/2} <= 2) and the annulus 1/2 <= |zeta| <= 2 lies in the chart (c1 <= 1/2, 2 e^{-t/2} <= c2 e^t)",
   expBounds[lAll/2][[2]] <= 2 && c1 <= 1/2 && 2 eB <= c2/eB^2];
  chk["B4c: the map T = pm e^{L/2} sends D_pm = {|zeta -+ 1| <= eta} into itself and contracts (|T'| < 1/2): exactly one alpha_3-wall point zeta_pm in each D_pm, none elsewhere in the chart, |zeta_pm -+ 1| <= eta = " <> sci[eta] <> ", all t >= tD",
   expBounds[lCrit/2][[2]] - 1 <= eta && Tp < 1/2 && eta < 1/4 && (1 - eta) >= expBounds[1/4][[2]]/2 && expBounds[1/4][[2]] (1 + eta) <= 2];
  etaCrit = eta; ellCrit = lCrit; l1Crit = l1; l0Crit = l0];
Module[{K0, K1, K, args, mono2, Keta},
  args = Join[Table[Expand[(Mj[[j]] /. YY -> 2/ep)/ep^3], {j, {2, 3, 7}}], Expand[(# /. zz -> 2 ep)/ep^3] & /@ {B3["x"]["v2"], B3["x"]["v4"], B3["x"]["v8"]}];
  mono2 = monoEpQ[Expand[s248M/ep^2]] && AllTrue[args, monoEpQ];
  K0 = (s248M /. ep -> eB)/eB^2; K1 = l1Crit/eB^3;
  K = K0/(1 - K0 eB^2) + K1 eB;
  Keta = rndUp[K expBounds[rndUp[K eB^2, 10]][[2]], 6];
  Print["  K0 = ", N[K0, 6], ", K1 = ", N[K1, 6], ", K = ", N[K, 6], ";  Keta = ", N[Keta, 6]];
  chk["B4c: the wall-point shift scales with delta: |zeta_pm -+ 1| <= Keta e^{-t} with Keta = " <> ToString[N[Keta, 6]] <> " for all t >= tD (monotonicity of s248M/ep^2 and of the l1 arguments/ep^3 checked)",
   mono2 && Keta eL^2 <= etaCrit (1 + 1/10)];
  KetaCrit = Keta];
Print["  (eta/delta at t = tD: ", N[etaCrit/eB^2, 6], ")"];

(* ================================================================================================================ *)
section["B4d  consistency with the C1 polydiscs of the node corners (LR8C1 c1-node, enc-Cminus.m, enc-Cplus.m)"];
(* C1: for every s in (0, s0], s0 = 41043/500000 > e^{-5/2}, the node wall map has a fixed point with |a_j - sigma_j| <= K_j s^n_j, |w2 - 1| <= Ke s^2,
   |w4 - 1| <= Kf s^4, |w8 - 1| <= Kg s^6, |om - sg| <= Kw s^2, w3 = r om, on the wall of alpha_3.  For t >= tD (s <= eB < s0) we check that
   this point lies in the base polydisc, in the chart, and in the discs of the arm maps; by uniqueness of the fixed points it is then the
   chart point at w3 = r om, and om is the wall point zeta_pm of B4c. *)
Module[{fm = lr8c1node <> "/data/enc-Cminus.m", fp = lr8c1node <> "/data/enc-Cplus.m", dm, dp, okSha, pdm, pdp, ok = True, rows = {}},
  okSha = sha[fm] === "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c" && sha[fp] === "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33";
  chk["B4d: the C1 files of record enc-Cminus.m (95fa41bf) and enc-Cplus.m (630d4470) are read with their sha256", okSha];
  dm = Global`pkgGet[fm]; dp = Global`pkgGet[fp];
  chk["B4d: both are CERTIFIED-LOCAL with t0 = 5, s0 = 41043/500000, and s0 > eB (so their radii hold for every t >= tD)",
   dm["status"] === "CERTIFIED-LOCAL" && dp["status"] === "CERTIFIED-LOCAL" && dm["t0"] == 5 && dp["t0"] == 5 && dm["s0"] == 41043/500000 && dp["s0"] == 41043/500000 && eB < 41043/500000];
  Do[Module[{pd = d["polydisc"], kv, a2dev, b4dev, gdev, basedev, v2d, v4d, v8d, omd, zlo, zhi},
     kv[name_] := pd[name][[1]] eB^pd[name][[2]];
     basedev = Table[(sdev[[j]] /. ep -> eB) + kv[{"v_a1", "v_a2", "v_b4", "v_b3", "v_b2", "v_b1", "v_g"}[[j]]], {j, 7}];
     v2d = (kv["w2-1"] + basedev[[2]])/(1 - basedev[[2]]); v4d = (kv["w4-1"] + basedev[[3]])/(1 - basedev[[3]]); v8d = (kv["w8-1"] + basedev[[7]])/(1 - basedev[[7]]);
     omd = kv["om-sg"];
     zlo = eB (1 - omd); zhi = eB (1 + omd);
     AppendTo[rows, {d["corner"], sci[Max[basedev]], sci /@ {v2d, v4d, v8d}, sci[omd]}];
     (* the chart needs c1 s <= s |om| <= c2/s^2 for every s <= eB: |om| >= 1 - omd >= c1, and s |om| <= s (1 + omd) <= c2/s^2 since s^3 (1 + omd) <= eB^3 (1 + omd) *)
     (* om is then a wall point of the chart (om^2 = w2 w4 w8), so by B4c it lies in D_+ or D_-; |om - sg| <= omd < 1 excludes D_{-sg}
        (|om + sg| >= 2 - omd > eta), hence om = zeta_sg *)
     ok = ok && Max[basedev] < rho && v2d <= B3["tau"]["v2"] && v4d <= B3["tau"]["v4"] && v8d <= B3["tau"]["v8"] && 1 - omd >= c1 && eB^3 (1 + omd) <= c2 &&
       omd < 1 && 2 - omd > etaCrit && pd["sg"] == If[d["corner"] === "C-", 1, -1]], {d, {dm, dp}}];
  Print["  {corner, max |a_j - 1|, |v2 - 1|, |v4 - 1|, |v8 - 1| bounds, |om - sg| <= Kw eB^2}: ", rows];
  chk["B4d: for t >= tD the C1 fixed points of C- (sg = +1) and C+ (sg = -1) lie in the base polydisc, in the chart, and in the discs of v2, v4, v8: they are the chart points at w3 = r om, wall points, and om = zeta_sg (|om - sg| < 1 excludes D_{-sg}); so |zeta_sg - sg| <= Kw e^{-t} with C1's Kw as well", ok];
  KwC1 = Max[dm["polydisc"]["om-sg"][[1]], dp["polydisc"]["om-sg"][[1]]];
  Print["  hence |zeta_pm -+ 1| <= min(Keta, Kw(C1)) e^{-t} = ", N[Min[KetaCrit, KwC1], 6], " e^{-t} (Keta = ", N[KetaCrit, 6], ", C1's Kw = ", N[KwC1, 6], ")"]];

(* ================================================================================================================ *)
section["B5  the tail of the C model (lem:E6Itails (c) for E8)"];
Module[{dB = eB^2, num, W0, Kt},
  num = 1 + dB + 2 dB/(LamT - 1 - dB); W0 = LamT - num;
  Kt = LamT 2 (1 + dB + 2 dB/W0)/(W0 - dB/W0);
  Print["  |Q3| <= delta_D = eB^2: num = ", N[num, 8], ", Kt = LamT sup|w_C - 2| = ", N[Kt, 8]];
  chk["B5: for |lambda| >= 4 the upper root of the C model satisfies |w + lambda| <= " <> ToString[N[num, 6]] <> " and |w_C - 2| <= Kt/|lambda| (Kt = " <> ToString[N[Kt, 6]] <> " <= " <> ToString[InputForm[ktTarget]] <> "), all t >= tD", W0 > 0 && Kt <= ktTarget];
  KtB5 = Kt];

(* ================================================================================================================ *)
section["B6  offset ranges relative to level 199, and the frontiers"];
offOK[sig_, cc_] := Module[{hi = expBounds[-(1 - sig) tD][[2]]}, hi + nuLowB eB^2 <= cc];
sigMaxOf[cc_] := Module[{s0 = -1}, Do[If[offOK[k/96, cc], s0 = k/96], {k, 0, 95}]; s0];
sigMax = sigMaxOf[c2]; sigMaxC = sigMaxOf[(20/33) c2];
Print["  C chart: every chart root w3 of the node-3 equation with |lambda_C| <= e^{s t}, s <= sigMax = ", sigMax, " (= ", N[sigMax, 5], "), has |w3| <= c2 e^t, all t >= tD;  with the Cauchy margin: s <= ", sigMaxC, " (= ", N[sigMaxC, 5], ")"];
chk["B6: the C chart offset range (-oo, sigMax] relative to level 199 is certified at tD (and so for all t >= tD), sigMax >= " <> ToString[InputForm[sigTarget]], offOK[sigMax, c2] && sigMax >= sigTarget];
ctrl["B6: the offset end moved past the certified one (sigMax + 1/96) fails", ! offOK[sigMax + 1/96, c2]];
sII = Module[{s0 = 1}, Do[If[expBounds[k tD/96][[1]] >= Lam0, s0 = Min[s0, k/96]], {k, 95, 0, -1}]; s0];
sIIw = Module[{s0 = 1}, Do[If[expBounds[k tD/96][[1]] >= Lamw, s0 = Min[s0, k/96]], {k, 95, 0, -1}]; s0];
Print["  the upper root statement B2 (|lambda_C| >= 2) holds at every offset s >= sII = ", sII, " (= ", N[sII, 4], "), all t >= tD; the derivative bound (|lambda_C| >= 4) at s >= ", sIIw];
chk["B6: the C chart range and the upper-root range overlap: sII < sigMax", sII < sigMax];
ctrl["B6: the upper-root statement at sII - 1/96 does not satisfy |lambda_C| >= 2 at t = tD (a range end moved past the certified one)", ! (expBounds[(sII - 1/96) tD][[1]] >= Lam0)];
If[! pilot,
  c1front = Module[{m0 = 0}, Do[If[b1Check[2^-m]["ok"], m0 = m, Break[]], {m, 0, 40}]; 2^-m0];
  Print["  frontier in c1 (rho = 1/100): B1 holds for c1 = ", c1front, " and fails for c1 = ", c1front/2];
  ctrl["B6: B1 with c1 = (frontier)/2 = 1/" <> ToString[2/c1front] <> " fails (a range end moved past the certified one)", ! b1Check[c1front/2]["ok"]];
  c2grid = Range[25, 100]/400;
  c2res = <||>;
  c2front = Module[{last = None}, Do[Module[{rr = b3Certify[cc]}, c2res[cc] = rr; If[rr["ok"] && startCheck[rr]["ok"], last = cc, Break[]]], {cc, c2grid}]; last];
  Print["  frontier in c2 (grid k/400): the node chart is certified for c2 = ", c2front, " (= ", N[c2front, 5], ") and fails for c2 = ", c2front + 1/400];
  Module[{rr = c2res[c2front], rn = If[KeyExistsQ[c2res, c2front + 1/400], c2res[c2front + 1/400], b3Certify[c2front + 1/400]]},
   Print["    at the frontier: radii ", N[Values[rr["tau"]], 5], ";  LBarSup = ", N[rr["Lsup"], 5], ";  |e3/e2| at the top <= ", N[rr["A1top"][[1]], 5], ";  offset range (-oo, ", sigMaxOf[c2front], "]"];
   Print["    one step beyond: maps ", rn["rows"][[All, {1, 2, 5}]], ", L ok ", rn["okL"], ", A1 ok ", rn["okA1"]];
   ctrl["B6: the node chart with c2 = frontier + 1/400 fails (a range end moved past the certified one)", ! (rn["ok"] && startCheck[rn]["ok"])]];
  ctrl["B6: the node chart with c2 = 1/4 (the collision of the cubic arm, beta2 = 1/4) fails", ! b3Certify[1/4]["ok"]];
  chk["B6: wide variant: at X' = X the true arm data lie in the discs of the frontier chart c2 = " <> ToString[InputForm[c2front]] <> " as well", startCheck[c2res[c2front]]["ok"]];
  wideData = Module[{rr = c2res[c2front]}, <|"c2" -> c2front, "offsetMax" -> sigMaxOf[c2front], "offsetMaxCauchy" -> sigMaxOf[(20/33) c2front],
      "tau" -> rr["tau"], "LBarSup" -> rr["Lsup"], "LBar" -> rr["LBar"], "x" -> rr["x"], "A1" -> rr["A1"], "rows" -> rr["rows"]|>],
  c1front = "not computed (pilot)"; c2front = "not computed (pilot)"; wideData = "not computed (pilot)"];

(* ================================================================================================================ *)
section["B7  exact controls: dropped majorant terms, wrong references, a wrong first correction (each must be detected)"];
(* rigorous lower bounds at t = tD (ep0 = e^{-tD/2} in [eL, eB]), |w3| = c1 ep0 *)
Module[{MZ, D248, lbDelta, dropped, lbY},
  MZ = Table[Mj[[j]] /. YY -> 1/(c1 eL) /. ep -> eB, {j, 7}];
  D248 = (1 + (sdev[[2]] /. ep -> eB) + MZ[[2]]) (1 + (sdev[[3]] /. ep -> eB) + MZ[[3]]) (1 + (sdev[[7]] /. ep -> eB) + MZ[[7]]) -
    (1 + (sdev[[2]] /. ep -> eB)) (1 + (sdev[[3]] /. ep -> eB)) (1 + (sdev[[7]] /. ep -> eB));
  (* |a2 b4 g - 1| >= |sigma2 sigma4 sigma8 - 1| - D248 >= |Q2| - |sigma2 sigma4 sigma8 - 1 - Q2| - D248, |sigma248 - 1 - Q2| <= hs2 + (1 + s2)((1 + s4)(1 + s8) - 1) *)
  lbY = eL^2 - ((hs[[1]] + (1 + s248[[1]]) ((1 + s248[[2]]) (1 + s248[[3]]) - 1)) /. ep -> eB) - D248;
  lbDelta = (eL/c1) lbY - (sdev3p /. ep -> eB) - (M3rest /. YY -> 1/(c1 eL) /. ep -> eB);     (* |Q3|/|w3| = ep0/c1 >= eL/c1 *)
  dropped = (sdev3p + (M3rest /. YY -> 1/zz)) /. zz -> c1 eL /. ep -> eB;
  Print["  at t = tD, |w3| = c1 e^{-tD/2}: |Delta_C| >= ", sci[lbDelta], ";  DeltaBar without the grade-one term <= ", sci[dropped], ";  DeltaBar <= ", sci[DeltaBar /. zz -> c1 eL /. ep -> eB]];
  ctrl["B7: DeltaBar with the grade-one term Q3 (a2 b4 g - 1)/w3 dropped is violated at t = tD, |w3| = c1 e^{-tD/2} (rigorous lower bound of |Delta_C| above it)", lbDelta > dropped];
  chk["B7: and the full DeltaBar is consistent there (lower bound <= DeltaBar)", lbDelta <= (DeltaBar /. zz -> c1 eL /. ep -> eB)]];
(* a WRONG FIRST CORRECTION: with y1' = 2 Q2 + Q4 + Q8 (or -y1, or 0) in place of y1, |Delta_C + Q3 y1'/w3| >= |Q3 (y1' - y1)/w3| - DeltaBar1 *)
Module[{d1 = DeltaBar1 /. zz -> c1 eL /. ep -> eB, q2w = eL^3/c1, q48w = (eB^4 (eB^2 + eB^4))/(c1 eL), lbW, lbS, lb0},
  (* at |w3| = c1 ep0: |Q3 Q2/w3| = ep0^3/c1 >= eL^3/c1;  |Q3 (Q4 + Q8)/w3| <= (eB^6 + eB^8)/(c1 eL) *)
  lbW = q2w - d1; lbS = 2 (q2w - q48w) - d1; lb0 = (q2w - q48w) - d1;
  Print["  at t = tD, |w3| = c1 e^{-tD/2}: DeltaBar1 <= ", sci[d1], ";  |Q3 Q2/w3| >= ", sci[q2w], ";  lower bounds of |Delta_C + Q3 y1'/w3|: y1' = 2 Q2 + Q4 + Q8 ", sci[lbW],
   ", y1' = -y1 ", sci[lbS], ", y1' = 0 ", sci[lb0]];
  chk["B3r: the first correction is resolved by the bound: |Q3 Q2/w3| > DeltaBar1 at t = tD, |w3| = c1 e^{-tD/2}", q2w > d1];
  ctrl["B7: a wrong first correction (2 Q2 + Q4 + Q8 for Q2 + Q4 + Q8) violates DeltaBar1 at t = tD, |w3| = c1 e^{-tD/2}", lbW > d1];
  ctrl["B7: the sign-flipped first correction (-y1) violates DeltaBar1 there", lbS > d1];
  ctrl["B7: no first correction (y1' = 0, i.e. Delta_C itself) violates DeltaBar1 there", lb0 > d1]];
Module[{ylo, yhi, L0lo, Lb},
  ylo = eL^2 - ((hs[[1]] + (1 + s248[[1]]) ((1 + s248[[2]]) (1 + s248[[3]]) - 1)) /. ep -> eB); yhi = s248M /. ep -> eB;
  L0lo = ylo - yhi^2/(1 - yhi);                                              (* |log(1 + y)| >= |y| - |y|^2/(1 - |y|) *)
  Lb = (LbBase /. zz -> eL /. ep -> eB) + (Total[LbArm] /. zz -> eB /. ep -> eB);
  Print["  |L0| = |log(sigma2 sigma4 sigma8)| >= ", sci[L0lo], " at t = tD;  LBar at |w3| = e^{-tD/2} <= ", sci[Lb]];
  ctrl["B7: the reference L0 -> 0 violates the bound at |w3| = e^{-tD/2}, t = tD (|L| >= |L0| - LBar > LBar)", L0lo - Lb > Lb];
  Module[{xlo = (L0lo - l1Crit)/2, xhi = ellCrit/2},
   Print["  |zeta_+ - 1| >= ", sci[xlo - xhi^2], " at t = tD, against eta = ", sci[etaCrit]];
   ctrl["B7: a wall-point radius eta x " <> ToString[InputForm[etaFactor]] <> " (instead of eta) misses the true wall point zeta_+ at t = tD, so eta is not vacuous", xlo - xhi^2 > etaCrit etaFactor && xhi <= 1]]];
Module[{R2rest, lb2, dr2},
  R2rest = capY[majCR[crOfPoly[Expand[RW[2] - R2g1]], rho]];
  lb2 = (eL^3/c1) (1 - rho)^3 - (R2rest /. YY -> 1/(c1 eL) /. ep -> eB);
  dr2 = R2rest /. YY -> 1/(c1 eL) /. ep -> eB;
  Print["  at t = tD, |w3| = c1 e^{-tD/2}: |a2 - sigma2| >= ", sci[lb2], ";  the majorant without the grade-one term: ", sci[dr2]];
  ctrl["B7: the majorant of |a2 - sigma2| with the grade-one term Q2 Q3 a1 b4 g/w3 of R_2 dropped is violated at t = tD, |w3| = c1 e^{-tD/2}", lb2 > dr2]];
Module[{wq = -3, q3 = 1/10^4, lam, D0, wc},
  lam = (1 - wq) (1 - q3/wq); D0 = -wq + q3/wq; wc = 2 lam/D0;
  Print["  C model at w = -3, Q3 = 1/10^4: lambda = ", N[lam, 8], ", |lambda| |w_C - 2| = ", N[Abs[lam] Abs[wc - 2], 8]];
  chk["B7: there Q3 <= delta_D, |lambda| >= 4 and w is the upper root (|w| > |Q3/w|)", q3 <= eL^2 && Abs[lam] >= 4 && Abs[wq] > q3/Abs[wq]];
  ctrl["B7: a tail constant 13/5 below the true value fails (|lambda| |w_C - 2| > 13/5 at that point), so the certified 67/25 is not vacuous", Abs[lam] Abs[wc - 2] > 13/5]];
ctrl["B7: the upper-root statement with Lam0 = 1 fails (Lam0 - nu0 <= c1 e^{-t/2} or nu(Lam0) > nu0)", ! (1 - nu0 > c1 eB && (Expand[1 + sdev3 + (M3 /. YY -> 1/(1 - nu0))] /. ep -> eB) <= nu0)];
ctrl["B7: with nu0 = 1 the disc D does not contain the upper root bound (nu(Lam0) > 1)", ! (nuAtLam0 <= 1)];

(* ================================================================================================================ *)
section["B8  output"];
If[writeOut && nFail == 0 && nCtrlSeen == nCtrl,
  Module[{base, cdat, scr},
   scr = <|"d8n-lib.wl" -> sha[myDir <> "d8n-lib.wl"], "d8n-a.wls" -> sha[myDir <> "d8n-a.wls"], "d8n-b.wls" -> sha[myDir <> "d8n-b.wls"]|>;
   base = <|"corner" -> "base", "tD" -> tD, "eB" -> eB, "eL" -> eL, "rho" -> rho, "c1" -> c1, "nCap" -> nCap,
     "range" -> <|"w3" -> "|w3| >= c1 e^{-t/2}", "c1" -> c1, "c1frontier" -> c1front|>,
     "selfMapBound" -> Max[B1["in"]], "Lipschitz" -> LipB1, "u1devMax" -> Max[u1dev],
     "sdev" -> sdev, "Mmaj" -> Mj, "emaj" -> eJ, "lipRows" -> Lj, "M3" -> M3, "sdev3" -> sdev3,
     "upperRoot" -> <|"Lam0" -> Lam0, "nu0" -> nu0, "nuOf" -> nuSym, "nuAtLam0" -> nuAtLam0, "nuLow" -> nuLow, "nuLowAtTD" -> nuLowB, "nuRefined" -> nuRefB2, "kappa" -> kapB2,
        "Lamw" -> Lamw, "Kw" -> KwB2, "DwNote" -> "Dw(LL) = (q + p + q p)/((1 - q)(1 - p)), q = nuOf(LL)/LL, p = 2 M3(YY -> 2/(LL - nu0))/(LL - nu0); |dlog w3/dlog lambda_C - 1| <= Dw(|lambda_C|) <= Kw/|lambda_C| for |lambda_C| >= Lamw",
        "offsetFrom" -> sII, "offsetFromDerivative" -> sIIw, "nuAtExpHalfT" -> nuHalf|>,
     "validity" -> <|"B1 self-map (max over j at |w3| = c1 e^{-tD/2}, t = tD)" -> {Max[B1["in"]], "<", rho}, "B1 Lipschitz" -> {LipB1, "<", lipTarget},
        "u(1) in the polydisc" -> {Max[u1dev], "<", rho}, "B2 nu(Lam0)" -> {nuAtLam0, "<=", nu0}, "B2 refined" -> {nuRefB2, "<=", nu0}, "B2 kappa" -> {kapB2, "<=", 1/2}|>,
     "symbols" -> "ep = e^{-t/2}; YY = an upper bound of 1/|w3|; LL = |lambda_C|; base order (a1, a2, b4, b3, b2, b1, g) <- S-index (1, 2, 4, 5, 6, 7, 8); majorants capped at ep^nCap (valid for ep <= eB)",
     "scripts" -> scr, "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent d3-node of lr8d4 (E8; d8n-b.wls " <> ToString[tD] <> " " <> ToString[InputForm[c1]] <> " " <> ToString[InputForm[c2]] <> " out): base map contraction (B1) and the upper root of node 3 (B2); all values certified for t >= tD; inputs: the Levi form (proved: LR8/a1, levi-S3), the group data, the corner table"|>;
   cdat = <|"corner" -> "C-+ (node chart)", "tD" -> tD, "eB" -> eB, "nCap" -> nCap,
     "range" -> <|"w3" -> {c1 ep, c2/ep^2}, "c1" -> c1, "c2" -> c2, "offsetMax" -> sigMax, "offsetMaxCauchy" -> sigMaxC,
        "offsetNote" -> "offsets s = L - 199, |lambda_C| = e^{s t}: every chart root with s <= offsetMax has |w3| <= c2 e^t (all t >= tD); the lower end is a condition on the sheet (|w3| >= c1 e^{-t/2}), not on the offset; the upper-root statement (base file) holds for s >= offsetFrom",
        "c2frontier" -> c2front, "c1frontier" -> c1front|>,
     "Theta" -> <|"DeltaBar" -> DeltaBar, "DeltaBar1" -> DeltaBar1, "firstCorrection" -> "Delta_C = -Q3 (Q2 + Q4 + Q8)/w3 + (|.| <= DeltaBar1)",
        "LBar" -> LBar, "LBarBase" -> LbBase, "LBarArms" -> LbArm, "x" -> B3["x"], "tau" -> B3["tau"], "armCoefficientBounds" -> B3["cf"], "armA1parameters" -> B3["A1"]|>,
     "thetaBound" -> <|"LBarSup" -> LsupB3, "KDelta" -> KDelta, "K1Delta" -> K1Delta,
        "note" -> "|L - L0| <= LBarSup, |Delta_C| <= KDelta e^{-3t/2} and |Delta_C + Q3 y1/w3| <= K1Delta e^{-2t} on the whole range, all t >= tD"|>,
     "validity" -> <|"arm maps {name, radius, image/radius at the top end, Lipschitz, ok}" -> B3["rows"], "ups arguments at the range ends" -> B3["vals"],
        "base map" -> {Max[B1["in"]], rho, LipB1}|>,
     "cauchyRadius" -> "1/2 in log w3", "cauchy" -> <|"dDeltaC" -> dDeltaBar, "dL" -> dLBar, "range" -> {(33/20) c1 ep, (20/33) c2/ep^2}|>,
     "tails" -> <|"C model top" -> "for |lambda| >= 4, |w_C - 2| <= (67/25)/|lambda| (w_C = dlog(w^2/Q3)/dlog lambda on the upper root), |Q3| <= e^{-tD}", "Kt" -> KtB5,
        "true node" -> "|dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| for |lambda_C| >= 4 (base file)"|>,
     "wide" -> wideData,
     "criticalPoints" -> <|"eta" -> etaCrit, "Keta" -> KetaCrit, "KwC1" -> KwC1, "note" -> "in the chart the alpha_3-wall (the critical points of the node, zeta^2 = w2 w4 w8, zeta = w3/r) consists of exactly two points zeta_pm with |zeta_pm -+ 1| <= eta (a constant) and <= min(Keta, KwC1) e^{-t}, all t >= tD (B4c, B4d: they are the C1 fixed points of LR8C1 c1-node)"|>,
     "symbols" -> "ep = e^{-t/2}, zz = |w3|",
     "scripts" -> scr, "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent d3-node of lr8d4 (E8; d8n-b.wls " <> ToString[tD] <> " " <> ToString[InputForm[c1]] <> " " <> ToString[InputForm[c2]] <> " out): the node chart C-+ of E8 (three arms: cubic {2,1}, quintic {4,5,6,7} with the quintic recursion for w4, quadratic {8}); level 199"|>;
   (* the main files for (tD, c1, c2) = (8, 1/4, 1/16); a variant (e.g. the wider sheet c1 = 1/16) gets a suffix *)
   suffix = If[{tD, c1, c2} == {8, 1/4, 1/16}, "", "-t" <> ToString[tD] <> "-c1o" <> ToString[1/c1] <> "-c2-" <> ToString[Numerator[c2]] <> "o" <> ToString[Denominator[c2]]];
   Global`pkgPut[base, myDir <> "data/local-base" <> suffix <> ".m"];
   Global`pkgPut[cdat, myDir <> "data/local-C" <> suffix <> ".m"];
   Print["  written data/local-base" <> suffix <> ".m (", sha[myDir <> "data/local-base" <> suffix <> ".m"], ") and data/local-C" <> suffix <> ".m (", sha[myDir <> "data/local-C" <> suffix <> ".m"], ")"]],
  Print["  (no data written)"]];
summaryExit[];
