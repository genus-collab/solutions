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
(* d8n-c.wls [t] -- agent d3-node (E8): NUMERICAL SANITY of the stored bounds (data/local-C.m, data/local-base.m) against the exact fibre
   at X = X(t).  NOT PART OF THE PROOF (the proof is d8n-a, d8n-b); it tests that the stored expressions bound the true quantities, that the
   bounds are not vacuous, and that controls (a wrong model, a wrong reference, dropped majorant terms, a wrong first correction) are violated.
   The fibre point at a given w3 = W is computed at 60 digits from the exact Levi equations: the base fixed point u = sigma - R(u, 1/W) (seven
   unknowns), then the arm fixed points w2, w1 (cubic), w4 (quintic recursion), w5, w6, w7 (quintic), w8 (quadratic).  For a subset of the
   chart samples it is VERIFIED INDEPENDENTLY by the orbit sums (881760 weights): S_i(Q, w) = sigma_i for i != 3 (relative to the sum of the
   moduli of the terms), and lambda_C = sigma_3 - S_3(Q, w) = sigma_3 - W - R_3(u, 1/W).
   Compared (ratio actual/bound must be <= 1 at every sample; NON-VACUITY, fixed in advance: max ratio >= 1/10 for Delta, Delta1, L, ua2, v2, nu):
     chart samples |W| log-spaced on [c1 ep, c2/delta] (13 values), 4 phases: |u_j - sigma_j| (Mmaj), |Delta_C| (DeltaBar), |Delta_C + Q3 y1/W|
       (DeltaBar1), |L - L0| (LBar), |v_j - 1| (x_j), the A1 parameters of the arms (E2&E1, E4&E5, p8);
     upper root samples |lambda_C| in {2, 3, 4, 10, e^{t/4}, e^{t/2}, e^{3t/4}, e^t, e^{2t}, e^{5t}}, 3 phases: |w3 + lambda_C| <= nu(|lambda_C|),
       |dlog w3/dlog lambda_C - 1| <= Dw(|lambda_C|) and <= Kw/|lambda_C| (|lambda_C| >= 4);
     wall points zeta_pm (iteration zeta -> pm e^{L(r zeta)/2}): |zeta_pm -+ 1| <= eta and <= Keta e^{-t}; dlambda_C/dw3 = 0 there; lambda_C(zeta_pm)
       against (1 -+ r)^2 (1 + c_-+) (residual O(ep^5)) and against the C1 enclosure E_b(t) of LR8C1 c1-node;
     the C model tail: |lambda| |w_C - 2| <= 67/25 for |lambda| >= 4.
   CONTROLS (each must be violated at >= 1 sample): Delta_C of the model without + Q3; L with the reference 0; DeltaBar without the grade-one
   term; the majorant of |a2 - sigma2| without the grade-one term of R_2; DeltaBar1 with the wrong first correction 2 Q2 + Q4 + Q8; |w3 + lambda_C|
   <= 1 (nu0 = 1); at the wall points, the wrong first correction 2 Q2 in c.
   STABILITY: 4 chart samples re-solved at 90 digits; every compared quantity must agree to relative 1e-20. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d8n-lib.wl"];
tt = ToExpression[$ScriptCommandLine[[2]]];
Print["d8n-c.wls   ", DateString[], "   t = ", tt, "   (numerical sanity, not part of the proof)"];
cdat = Global`pkgGet[myDir <> "data/local-C.m"]; bdat = Global`pkgGet[myDir <> "data/local-base.m"];
Print["  bounds from data/local-C.m (", sha[myDir <> "data/local-C.m"], ") and data/local-base.m (", sha[myDir <> "data/local-base.m"], "), tD = ", cdat["tD"]];
c1 = cdat["range"]["c1"]; c2 = cdat["range"]["c2"];
rhoB = bdat["rho"]; nCapB = bdat["nCap"]; eBB = bdat["eB"];
R3rest = Expand[RW[3] - R3g1];
M3restSym = capEp[majCR[crOfPoly[R3rest], rhoB], {YY}, nCapB, eBB];
sdev3pSym = capEp[Expand[sigDevPoly[3] - ep^2], {}, nCapB, eBB];
M2dropSym = capEp[majCR[crOfPoly[Expand[RW[2] - R2g1]], rhoB], {YY}, nCapB, eBB];
encM = Global`pkgGet[lr8c1node <> "/data/enc-Cminus.m"]; encP = Global`pkgGet[lr8c1node <> "/data/enc-Cplus.m"];
Print["  orbits and Levi data loaded", tmL[]];

(* ---------------- numerical context ---------------- *)
prepR[i_, x_] := Module[{cr = crOf[i], E, coef}, E = cr[[All, 1, 1 ;; 8]]; coef = cr[[All, 2]] Exp[-(cr[[All, 1, 9 ;; 16]] . x)];
   <|"E" -> E, "c" -> coef, "max" -> (Max /@ Transpose[E])|>];
evalR[pr_, vals_] := Module[{pw, prod = pr["c"]},
   pw = Table[vals[[j]]^Range[0, pr["max"][[j]]], {j, 8}];
   Do[prod = prod pw[[j]][[pr["E"][[All, j]] + 1]], {j, 8}];
   Total[prod]];
ctx[pr_] := ctx[pr] = Module[{x, Qn, sg},
   x = SetPrecision[-2 Pi I marks8/120 + tt dd8, pr + 20];
   Qn = Exp[-x];
   sg = Table[Total[Exp[-(sigExp[i] . x)]], {i, 8}];
   <|"pr" -> pr, "x" -> x, "Q" -> Qn, "r" -> Exp[-x[[3]]/2], "sig" -> sg, "R" -> Table[prepR[i, x], {i, 8}], "ep" -> N[Exp[-tt/2], pr + 20]|>];
tol[c_] := 10^-(c["pr"] - 8);
fixIt[f_, x0_, c_] := Module[{x = x0, xn, it = 0}, While[it < 500, xn = f[x]; If[Max[Abs[Flatten[{xn - x}]]] < tol[c] Max[1, Max[Abs[Flatten[{x}]]]], x = xn; Break[]]; x = xn; it++]; x];
baseFix[c_, W_] := Module[{sb = c["sig"][[baseIdx]], Rb = c["R"][[baseIdx]], iw = 1/W},
   fixIt[Function[u, sb - Table[evalR[Rb[[j]], Join[u, {iw}]], {j, 7}]], sb, c]];
lamLevi[c_, u_, W_] := c["sig"][[3]] - W - evalR[c["R"][[3]], Join[u, {1/W}]];
armFix[c_, u_, W_] := Module[{a1, a2, b4, b3, b2, b1, g, Q = c["Q"], w1, w2, w4, w5, w6, w7, w8, f4, f5, e1F, e2F, e3F},
   {a1, a2, b4, b3, b2, b1, g} = u;
   w2 = fixIt[Function[v, a2 - Q[[2]] W a1/v + Q[[1]] Q[[2]]^2 W^2/v^2], a2, c];
   w1 = fixIt[Function[v, a1 - Q[[1]] w2/v - Q[[1]] Q[[2]] W/w2], a1, c];
   w4 = fixIt[Function[v, Module[{y = W/v}, b4 - Q[[4]] b3 y + Q[[4]]^2 Q[[5]] b2 y^2 - Q[[4]]^3 Q[[5]]^2 Q[[6]] b1 y^3 + Q[[4]]^4 Q[[5]]^3 Q[[6]]^2 Q[[7]] y^4]], b4, c];
   w5 = fixIt[Function[v, Module[{p = Q[[5]] w4/v, q = Q[[5]] Q[[4]] W/w4},
       b3 - b2 (p + q) + (b1 - Q[[7]] Q[[6]] (p + q)) Q[[6]] (p^2 + p q + q^2) + Q[[7]] Q[[6]]^2 (p + q) p q]], b3, c];
   f4 = Q[[7]] Q[[6]] Q[[5]] w4/w5; f5 = Q[[7]] Q[[6]] Q[[5]] Q[[4]] W/w4;
   e1F = b1 - (f4 + f5); e2F = Q[[7]] b2 - e1F (f4 + f5) - f4 f5; e3F = Q[[7]]^2 Q[[6]] b3 - e2F (f4 + f5) - e1F f4 f5;
   (* F = {f1, f2, f3}: f3 = Q7 Q6 w5/w6, f1 f2 = Q7 w6, f2 = Q7 w6/w7 *)
   w6 = fixIt[Function[v, Module[{f3 = Q[[7]] Q[[6]] w5/v}, (e2F - f3 e1F + f3^2)/Q[[7]]]], b2, c];
   w7 = fixIt[Function[v, e1F - Q[[7]] Q[[6]] w5/w6 - Q[[7]] w6/v], b1, c];
   w8 = fixIt[Function[v, g - Q[[8]] W/v], g, c];
   <|"w" -> {w1, w2, W, w4, w5, w6, w7, w8}, "e3Fcheck" -> Abs[e3F - Q[[7]]^2 Q[[6]] w5]/Abs[e3F]|>];
orbitCheck[c_, w_] := Module[{lw = Log[w], x = c["x"], S},
   S = Table[Module[{terms = Exp[-(sigExp[i] . x) + (orbitOf[i] . Cart8) . lw]}, {Total[terms], Total[Abs[terms]]}], {i, 8}];
   <|"res" -> Max[Table[Abs[S[[i, 1]] - c["sig"][[i]]]/S[[i, 2]], {i, {1, 2, 4, 5, 6, 7, 8}}]], "lamOrb" -> c["sig"][[3]] - S[[3, 1]], "mod3" -> S[[3, 2]]|>];
bnd[e_, c_, z_] := N[e /. {zz -> z, ep -> c["ep"]}, 30];
bndY[e_, c_, Y_] := N[e /. {YY -> Y, ep -> c["ep"]}, 30];
cmp[a_, b_] := {N[Abs[a], 30], b};
xs = cdat["Theta"]["x"]; A1p = cdat["Theta"]["armA1parameters"];
chartSample[c_, W_, doOrbit_] := Module[{u, aw, w, lam, Q = c["Q"], sg = c["sig"], z = Abs[W], out = <||>, Del, Lz, e2, e3, f4, f5, g1, g2, mod, y1n, oc},
   u = baseFix[c, W]; aw = armFix[c, u, W]; w = aw["w"];
   lam = lamLevi[c, u, W];
   out["e3F"] = aw["e3Fcheck"];
   If[doOrbit, oc = orbitCheck[c, w]; out["orbitRes"] = oc["res"]; out["lamAgree"] = Abs[lam - oc["lamOrb"]]/oc["mod3"]];
   Do[out["u" <> baseNames[[j]]] = cmp[u[[j]] - sg[[baseIdx[[j]]]], bndY[bdat["Mmaj"][[j]], c, 1/z]], {j, 7}];
   mod = (1 - W) (1 - Q[[3]]/W);
   Del = lam - mod;
   y1n = Q[[2]] + Q[[4]] + Q[[8]];
   out["Delta"] = cmp[Del, bnd[cdat["Theta"]["DeltaBar"], c, z]];
   out["Delta1"] = cmp[Del + Q[[3]] y1n/W, bnd[cdat["Theta"]["DeltaBar1"], c, z]];
   Lz = Log[w[[2]] w[[4]] w[[8]]/(sg[[2]] sg[[4]] sg[[8]])];
   out["L"] = cmp[Lz, bnd[cdat["Theta"]["LBar"], c, z]];
   out["v1"] = cmp[w[[1]]/u[[1]] - 1, bnd[xs["v1"], c, z]]; out["v2"] = cmp[w[[2]]/u[[2]] - 1, bnd[xs["v2"], c, z]];
   out["v4"] = cmp[w[[4]]/u[[3]] - 1, bnd[xs["v4"], c, z]]; out["v5"] = cmp[w[[5]]/u[[4]] - 1, bnd[xs["v5"], c, z]];
   out["v8"] = cmp[w[[8]]/u[[7]] - 1, bnd[xs["v8"], c, z]];
   e2 = Q[[1]] w[[2]]/w[[1]]; e3 = Q[[1]] Q[[2]] W/w[[2]];
   out["lamE21"] = cmp[-e2 e3/(e2 + e3)^2, bnd[A1p["E2&E1 |lamEx|"], c, z]];
   f4 = Q[[7]] Q[[6]] Q[[5]] w[[4]]/w[[5]]; f5 = Q[[7]] Q[[6]] Q[[5]] Q[[4]] W/w[[4]];
   out["lamE45"] = cmp[-f4 f5/(f4 + f5)^2, bnd[A1p["E4&E5 |lamEx|"], c, z]];
   g1 = w[[8]]; g2 = Q[[8]] W/w[[8]];
   out["lamP8"] = cmp[-g1 g2/(g1 + g2)^2, bnd[A1p["p8 |lamEx|"], c, z]];
   (* controls *)
   out["ctl-model"] = cmp[Del + Q[[3]], bnd[cdat["Theta"]["DeltaBar"], c, z]];
   out["ctl-L0"] = cmp[Lz + Log[sg[[2]] sg[[4]] sg[[8]]], bnd[cdat["Theta"]["LBar"], c, z]];
   out["ctl-DeltaDrop"] = cmp[Del, N[(sdev3pSym + (M3restSym /. YY -> 1/zz)) /. {zz -> z, ep -> c["ep"]}, 30]];
   out["ctl-a2Drop"] = cmp[u[[2]] - sg[[2]], bndY[M2dropSym, c, 1/z]];
   out["ctl-firstCorr"] = cmp[Del + Q[[3]] (y1n + Q[[2]])/W, bnd[cdat["Theta"]["DeltaBar1"], c, z]];
   out];
upperSample[c_, lamC_] := Module[{st, W, u, h = SetPrecision[10^-22, c["pr"]], st1, W1, dl, absL = Abs[lamC], out = <||>, nu, sb = c["sig"][[baseIdx]], Rb = c["R"][[baseIdx]], R3 = c["R"][[3]], jmap},
   jmap[lc_] := Function[sv, Module[{uu = sv[[1 ;; 7]], Z = sv[[8]], vals}, vals = Join[uu, {1/Z}];
       Join[sb - Table[evalR[Rb[[j]], vals], {j, 7}], {c["sig"][[3]] - lc - evalR[R3, vals]}]]];
   st = fixIt[jmap[lamC], Join[sb, {-lamC}], c]; W = st[[8]];
   nu = N[bdat["upperRoot"]["nuOf"] /. {LL -> absL, ep -> c["ep"]}, 30];
   out["nu"] = cmp[W + lamC, nu];
   out["ctl-nu0"] = cmp[W + lamC, 1];
   st1 = fixIt[jmap[lamC (1 + h)], st, c]; W1 = st1[[8]];
   dl = (Log[W1/W])/Log[1 + h];
   If[absL >= 2, Module[{q, p, M3 = bdat["M3"], nu0 = bdat["upperRoot"]["nu0"], Dw},
      q = nu/absL; p = N[2 (M3 /. {YY -> 2/(absL - nu0), ep -> c["ep"]})/(absL - nu0), 30];
      Dw = (q + p + q p)/((1 - q) (1 - p));
      out["Dw"] = cmp[dl - 1, Dw]]];
   If[absL >= 4, out["Kw"] = cmp[dl - 1, bdat["upperRoot"]["Kw"]/absL]];
   out["W"] = W; out];
wallPoint[c_, sgn_] := Module[{zeta, Lof, W, u, lam, h, dlam, rr = c["r"], Q = c["Q"], cc, ccWrong, lamStar, enc, Eb},
   Lof[z0_] := Module[{uu = baseFix[c, rr z0], ww}, ww = armFix[c, uu, rr z0]["w"]; Log[ww[[2]] ww[[4]] ww[[8]]]];
   zeta = fixIt[Function[z0, sgn Exp[Lof[z0]/2]], SetPrecision[sgn, c["pr"] + 10], c];
   W = rr zeta;
   h = SetPrecision[10^-24, c["pr"]] W;
   dlam = (lamLevi[c, baseFix[c, W + h], W + h] - lamLevi[c, baseFix[c, W - h], W - h])/(2 h);
   u = baseFix[c, W]; lam = lamLevi[c, u, W];
   lamStar = (1 - sgn rr)^2;
   cc = -sgn rr (Q[[2]] + Q[[4]] + Q[[8]]); ccWrong = -sgn rr (2 Q[[2]] + Q[[4]] + Q[[8]]);
   enc = If[sgn == 1, encM, encP];
   Eb = N[enc["Epoly"] /. s -> c["ep"], 30];
   <|"zeta" -> zeta, "dist" -> Abs[zeta - sgn], "dlam" -> Abs[dlam], "lam" -> lam, "rel" -> Abs[lam/(lamStar (1 + cc)) - 1], "relWrong" -> Abs[lam/(lamStar (1 + ccWrong)) - 1],
     "logRho" -> Abs[Log[lam/(lamStar (1 + cc))]], "Eb" -> Eb|>];

c0 = ctx[60]; Print["  context at 60 digits", tmL[]];
epv = c0["ep"];
zGrid = Table[c1 epv (c2/(c1 epv^3))^(k/12), {k, 0, 12}];
phases = {Pi/8, 5 Pi/8, 9 Pi/8, -Pi/3};
orbitIdx = {1, 10, 19, 26, 31, 40, 45, 52};                                  (* chart samples verified by the orbit sums *)
T0 = AbsoluteTime[];
chartPts = Flatten[Table[z Exp[I ph], {z, zGrid}, {ph, phases}]];
chart = MapIndexed[chartSample[c0, #1, MemberQ[orbitIdx, First[#2]]] &, chartPts];
Print["  chart samples: ", Length[chart], "   [", Round[AbsoluteTime[] - T0], " s]", tmL[]];
upper = Flatten[Table[upperSample[c0, L Exp[I ph]], {L, {2, 3, 4, 10, Exp[tt/4], Exp[tt/2], Exp[3 tt/4], Exp[tt], Exp[2 tt], Exp[5 tt]}}, {ph, {3/10, 2, -5/2}}]];
Print["  upper-root samples: ", Length[upper], "   [", Round[AbsoluteTime[] - T0], " s]", tmL[]];
walls = {wallPoint[c0, 1], wallPoint[c0, -1]};
Print["  wall points   [", Round[AbsoluteTime[] - T0], " s]", tmL[]];

section["results at t = " <> ToString[tt]];
Module[{orb = Select[chart, KeyExistsQ[#, "orbitRes"] &]},
  Print["  orbit-sum residuals at ", Length[orb], " chart samples (i != 3, relative to the sum of moduli): max ", sci[Max[#["orbitRes"] & /@ orb]],
   ";  lambda_C (Levi) vs (orbit sums), relative to the sum of moduli of S_3: max ", sci[Max[#["lamAgree"] & /@ orb]], ";  e_3(f1,f2,f3) consistency: max ", sci[Max[#["e3F"] & /@ chart]]];
  chk["t = " <> ToString[tt] <> ": the verified chart samples are points of the fibre (orbit-sum residual < 1e-40) and lambda_C agrees with the orbit sums (< 1e-40)",
   Max[#["orbitRes"] & /@ orb] < 10^-40 && Max[#["lamAgree"] & /@ orb] < 10^-40 && Max[#["e3F"] & /@ chart] < 10^-40]];
nonVac = {"Delta", "Delta1", "L", "ua2", "v2"};
Do[Module[{v = Lookup[#, k, Nothing] & /@ chart, ratios, rm, isCtl = StringStartsQ[k, "ctl"]},
   ratios = (#[[1]]/#[[2]]) & /@ v;
   rm = Max[ratios];
   If[isCtl,
    ctrl["t = " <> ToString[tt] <> ": " <> k <> " violates its bound at " <> ToString[Count[ratios, _?(# > 1 &)]] <> " of " <> ToString[Length[v]] <> " chart samples", rm > 1],
    Print["  ", StringPadRight[k, 8], " max actual/bound = ", sci[rm], "  (actual ", sci[Min[v[[All, 1]]]], " .. ", sci[Max[v[[All, 1]]]], ")"];
    chk["t = " <> ToString[tt] <> ": " <> k <> ": actual <= bound at all " <> ToString[Length[v]] <> " chart samples", rm <= 1];
    If[MemberQ[nonVac, k], chk["t = " <> ToString[tt] <> ": " <> k <> ": non-vacuous (max ratio >= 1/10)", rm >= 1/10]]]],
  {k, {"ua1", "ua2", "ub4", "ub3", "ub2", "ub1", "ug", "Delta", "Delta1", "L", "v1", "v2", "v4", "v5", "v8", "lamE21", "lamE45", "lamP8",
    "ctl-model", "ctl-L0", "ctl-DeltaDrop", "ctl-a2Drop", "ctl-firstCorr"}}];
Do[Module[{v = Lookup[#, k, Nothing] & /@ upper, ratios, rm, isCtl = StringStartsQ[k, "ctl"]},
   ratios = (#[[1]]/#[[2]]) & /@ v; rm = Max[ratios];
   If[isCtl,
    ctrl["t = " <> ToString[tt] <> ": " <> k <> " (|w3 + lambda_C| <= 1) is violated at " <> ToString[Count[ratios, _?(# > 1 &)]] <> " of " <> ToString[Length[v]] <> " upper-root samples", rm > 1],
    Print["  ", StringPadRight[k, 8], " max actual/bound = ", sci[rm], "  over ", Length[v], " upper-root samples"];
    chk["t = " <> ToString[tt] <> ": upper root " <> k <> ": actual <= bound at all samples", rm <= 1];
    If[k === "nu", chk["t = " <> ToString[tt] <> ": upper root nu: non-vacuous (max ratio >= 1/10)", rm >= 1/10]]]], {k, {"nu", "Dw", "Kw", "ctl-nu0"}}];
Print["  wall points: |zeta_pm -+ 1| = ", sci /@ (#["dist"] & /@ walls), " (eta = ", sci[cdat["criticalPoints"]["eta"]], ");  |dlambda_C/dw3| there = ", sci /@ (#["dlam"] & /@ walls),
  ";  |lambda_C/((1 -+ r)^2 (1 + c)) - 1| = ", sci /@ (#["rel"] & /@ walls), " (ep^5 = ", sci[epv^5], ");  with the wrong c (2 Q2): ", sci /@ (#["relWrong"] & /@ walls)];
chk["t = " <> ToString[tt] <> ": wall points within eta of pm 1, critical (|dlambda_C/dw3| < 1e-30), and lambda_C(zeta_pm) = (1 -+ r)^2 (1 + c_-+) up to < 10 ep^5",
  AllTrue[walls, #["dist"] <= cdat["criticalPoints"]["eta"] && #["dlam"] < 10^-30 && #["rel"] < 10 epv^5 &]];
ctrl["t = " <> ToString[tt] <> ": with the wrong first correction c = -+ r (2 Q2 + Q4 + Q8) the critical values miss (1 -+ r)^2 (1 + c) by more than 10 ep^5", AllTrue[walls, #["relWrong"] > 10 epv^5 &]];
Print["  wall-point shift / (Keta e^{-t}) = ", N[(#["dist"] & /@ walls)/(cdat["criticalPoints"]["Keta"] epv^2), 6], ";  |Log rho_b| / E_b(t) of C1 = ", N[(#["logRho"]/#["Eb"]) & /@ walls, 6]];
chk["t = " <> ToString[tt] <> ": |zeta_pm -+ 1| <= Keta e^{-t} (ratio >= 1/10: non-vacuous), and the critical values lie in the C1 enclosures (|Log rho_b| <= E_b(t))",
  AllTrue[walls, 1/10 <= #["dist"]/(cdat["criticalPoints"]["Keta"] epv^2) <= 1 && #["logRho"] <= #["Eb"] &]];
Module[{q3 = c0["Q"][[3]], pts, rat},
  pts = Flatten[Table[L Exp[I ph], {L, {4, 5, 8, 20, 100}}, {ph, {0, 1/2, 2, Pi, -1}}]];
  rat = Table[Module[{s1 = 1 + q3 - lam, wr, wv0, D0},
      wr = (s1 + {1, -1} Sqrt[s1^2 - 4 q3])/2; wv0 = First[SortBy[wr, -Abs[#] &]];
      D0 = -wv0 + q3/wv0; Abs[lam] Abs[2 lam/D0 - 2]], {lam, pts}];
  Print["  C model tail: max |lambda| |w_C - 2| over ", Length[pts], " points with |lambda| >= 4: ", N[Max[rat], 8], " (bound 67/25 = 2.68)"];
  chk["t = " <> ToString[tt] <> ": C model tail |lambda| |w_C - 2| <= 67/25 at all sample points, and the max is >= 2.6 (non-vacuous)", Max[rat] <= 67/25 && Max[rat] >= 26/10]];
Module[{idx = {1, 18, 35, 52}, dev = {}, c1x = ctx[90]},
  Do[Module[{s0 = chart[[i]], s1},
     s1 = chartSample[c1x, SetPrecision[chartPts[[i]], 90], False];
     Do[If[ListQ[s0[k]] && s0[k][[1]] > 0, AppendTo[dev, Abs[s0[k][[1]] - s1[k][[1]]]/s0[k][[1]]]], {k, {"Delta", "Delta1", "L", "ua2", "v2", "v4", "lamE21"}}]], {i, idx}];
  Print["  stability (4 samples re-solved at 90 digits): max relative change ", sci[Max[dev]]];
  chk["t = " <> ToString[tt] <> ": stable under +30 digits (relative change < 1e-20)", Max[dev] < 10^-20]];
summaryExit[];
