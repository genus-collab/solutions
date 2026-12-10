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
(* d3qi-a.wls -- agent d3-quint: the EXACT ALGEBRA behind the local bounds at the E8 quintic-arm corners E4&E5 (A1, f4 = f5, level 201)
   and E5&E6 (A2, f3 = f4, level 203): identities of rational functions, checked symbolically (Together/Expand == 0).  The chart maps
   tested here are the very expressions e45Fmaps, e56Fmaps, e56alp of d3qi-maj.wl from which the majorants are built.
   A0 inputs; A1 the normalised quintic; A2 E4&E5; A3 E5&E6; A4 elementary lemmas and the majorant tool lmaj (sanity).
   Every check has a control (the same check code on altered input) that must fail. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-maj.wl"}]];
Print["d3qi-a.wls  ", DateString[], tmL[]];
zeroQ[x_] := TrueQ[Together[Expand[x]] === 0];

section["A0  inputs (sha256), the Levi data, sigma, the corner table"];
inFiles = Join[Table[leviFile[i], {i, 8}], {projDir <> "/scripts/data/e8/e8-group-data.m", lr8Dir <> "/a1/e8-corners.m",
    lr8c1Dir <> "/c1-quint/data/enc-E4E5.m", lr8c1Dir <> "/c1-quint/data/enc-E5E6.m"}];
expectSha = {"9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea",
   "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896",
   "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683", "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5"};
Do[Print["  ", inFiles[[k]], "  ", sha[inFiles[[k]]]], {k, Length[inFiles]}];
chk["A0: the twelve inputs have the sha256 of record (Levi forms = LR8/a1's, group data, corner table 05571af1, C1 records of c1-quint)",
  (sha /@ inFiles) === expectSha];
ctrl["A0: the sha256 test detects a changed byte string (hash of the corner table with one appended space)",
  IntegerString[Hash[Global`pkgReadString[inFiles[[10]]] <> " ", "SHA256"], 16, 64] =!= expectSha[[10]]];
chk["A0: R_1..R_8 are polynomials in the base symbols, Uu = 1/w3 and Q_1..Q_8, with 61, 1312, 12133, 3854, 944, 158, 15, 311 monomials",
  AllTrue[Range[8], PolynomialQ[Rpoly[[#]], allV] &] && (Length /@ rRules) === {61, 1312, 12133, 3854, 944, 158, 15, 311}];
cCorner[rules_] := AllTrue[rules, (#[[1, 11]] >= 1 && 2 #[[1, 11]] - #[[1, 8]] >= 1) &];   (* Q3-exponent >= 1, 2 (Q3-exp) - (Uu-exp) >= 1 *)
chk["A0: every monomial of every R_i contains Q3 and satisfies 2 (Q3-exponent) - (Uu-exponent) >= 1 (the C-corner condition, LR8/a1 L0)",
  AllTrue[rRules, cCorner]];
ctrl["A0: the C-corner test detects R_3 + Q3 Uu^2 (2 - 2 = 0)", ! cCorner[CoefficientRules[Rpoly[[3]] + Qv[3] Uu^2, allV]]];
chk["A0: the sigma histograms count every orbit weight but the highest once: sum of the coefficients of sigMaj[i] = |orbit| - 1, i = 1..8",
  Table[sigMaj[i] /. dl -> 1, {i, 8}] === orbitSizes - 1];
chk["A0: the only delta-order-1 terms of sigma_5 - 1 and sigma_6 - 1 are Q5 and Q6 (so sig5p, sig6p majorise sigma_5 - 1 - Q5, sigma_6 - 1 - Q6)",
  sigOrder1[5] === {UnitVector[8, 5]} && sigOrder1[6] === {UnitVector[8, 6]} && Coefficient[sigMaj[5], dl, 1] == 1 && Coefficient[sigMaj[6], dl, 1] == 1];
ctrl["A0: the same test fails for sigma_4 and Q4 (sigma_4 - 1 has no order-1 term: |Q4| = delta^2)", ! (sigOrder1[4] === {UnitVector[8, 4]})];
chk["A0: lumping: lumpPoly[p] >= p termwise in the sense that p - (terms of order <= 12) <= dl^12 Ctail at dl <= D0 (checked at dl = D0 for sigma_3)",
  Module[{p = sigMaj[3], lo, tl}, lo = Total[Select[CoefficientRules[p, dl], #[[1, 1]] <= nCut &] /. (({n_} -> c_) :> c dl^n)];
   tl = lumpPoly[p] - lo; (p - lo /. dl -> D0) <= (tl /. dl -> D0) && D0 >= Exp[-8.] && D0 < 34/100000]];
ctrl["A0: the lumping test detects a tail bound divided by 2", Module[{p = sigMaj[3], lo, tl},
   lo = Total[Select[CoefficientRules[p, dl], #[[1, 1]] <= nCut &] /. (({n_} -> c_) :> c dl^n)]; tl = (lumpPoly[p] - lo)/2;
   ! ((p - lo /. dl -> D0) <= (tl /. dl -> D0))]];
corners = Global`pkgGet[lr8Dir <> "/a1/e8-corners.m"]["corners"];
c45 = corners["E4&E5"]; c56 = corners["E5&E6"];
chk["A0: corner table: E4&E5 = level 201, model A1, cornerArm f4 = f5, kappa/kappa_C = 1/Q4, lambda* = -1/4, c = -2 Q4 - Q5/2, g = 2, label 5",
  c45["level"] == 201 && c45["model"] === "A1" && c45["cornerArm"] === "f4 = f5" && c45["kappaOverKappaC"] === 1/Qv[4] && c45["lambdaStar"] == -1/4 &&
   c45["c"] === -2 Qv[4] - Qv[5]/2 && c45["g"] == 2 && c45["label"] === "5"];
chk["A0: corner table: E5&E6 = level 203, model A2, cornerArm f3 = f4, kappa/kappa_C = 1/(Q4 Q5^2), lambda* = 4/27, c = -3 Q5/2 - 2 Q6/3, g = 2, label 4",
  c56["level"] == 203 && c56["model"] === "A2" && c56["cornerArm"] === "f3 = f4" && c56["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2) && c56["lambdaStar"] == 4/27 &&
   c56["c"] === -3 Qv[5]/2 - 2 Qv[6]/3 && c56["g"] == 2 && c56["label"] === "4"];
ctrl["A0: the corner-table test detects a wrong scale (kappa/kappa_C = 1/(Q4 Q5) at E5&E6)", ! (c56["kappaOverKappaC"] === 1/(Qv[4] Qv[5]))];
chk["A0: |Q_k| = delta^{d_k} along the path: d = (2,1,1,2,1,1,1,3) is the table's, the phases e^{pi i marks_k/60} have modulus 1",
  Global`pkgGet[lr8Dir <> "/a1/e8-corners.m"]["conventions"]["d"] === dd && Global`pkgGet[lr8Dir <> "/a1/e8-corners.m"]["conventions"]["marks"] === marks];

section["A1  the normalised quintic of the arm {4,5,6,7}"];
(* lr's arm variables (e8-levi note): f1 = w7, f2 = Q7 w6/w7, f3 = Q7 Q6 w5/w6, f4 = Q7 Q6 Q5 w4/w5, f5 = Q7 Q6 Q5 Q4 w3/w4;
   b1 = e1(f), b2 = e2(f)/Q7, b3 = e3(f)/(Q7^2 Q6), b4 = e4(f)/(Q7^3 Q6^2 Q5) *)
fW = {ww[7], Qv[7] ww[6]/ww[7], Qv[7] Qv[6] ww[5]/ww[6], Qv[7] Qv[6] Qv[5] ww[4]/ww[5], Qv[7] Qv[6] Qv[5] Qv[4] ww[3]/ww[4]};
esym[k_, xs_] := Total[Times @@@ Subsets[xs, {k}]];
chk["A1: e5(f) = f1 f2 f3 f4 f5 = Q7^4 Q6^3 Q5^2 Q4 w3 (so the quintic is mu^5 - B1 mu^4 + Q7 B2 mu^3 - Q7^2 Q6 B3 mu^2 + Q7^3 Q6^2 Q5 B4 mu - Q7^4 Q6^3 Q5^2 Q4 w3)",
  zeroQ[esym[5, fW] - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] ww[3]]];
quinMu = mu^5 - bS[1] mu^4 + Qv[7] bS[2] mu^3 - Qv[7]^2 Qv[6] bS[3] mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] bS[4] mu - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] w3;
k5E = Qv[5] bS[4] bS[2]/bS[3]^2; k6E = Qv[6] bS[3] bS[1]/bS[2]^2; aE = Qv[7] bS[2]/bS[1]^2; btE = Qv[4] w3 bS[3]/bS[4]^2; bhE = Qv[4] Qv[5]^2 w3 bS[2]^2/bS[3]^3;
Pq[a_, b_, c_, e_] := v^5 - v^4 + a v^3 - b v^2 + c v - e;
PqE = Pq[aE, k6E aE^2, k5E k6E^2 aE^3, btE k5E^2 k6E^3 aE^4];
chk["A1: quintic(B1 v) = B1^5 P(v), P = v^5 - v^4 + a v^3 - b v^2 + c v - e with a = Q7 B2/B1^2, b = k6 a^2, c = k5 k6^2 a^3, e = bt k5^2 k6^3 a^4, k6 = Q6 B3 B1/B2^2, k5 = Q5 B4 B2/B3^2, bt = Q4 w3 B3/B4^2",
  zeroQ[(quinMu /. mu -> bS[1] v) - bS[1]^5 PqE]];
ctrl["A1: the same identity fails with k5 = Q5 B4 B2/B3 (wrong B3 power)", ! zeroQ[(quinMu /. mu -> bS[1] v) - bS[1]^5 Pq[aE, k6E aE^2, (k5E bS[3]) k6E^2 aE^3, btE (k5E bS[3])^2 k6E^3 aE^4]]];
chk["A1: bh := bt k5^2 = Q4 Q5^2 w3 B2^2/B3^3, and lambda = (kappa_C/kappa_p) lambda_C = Q4 lambda_C (E4&E5), Q4 Q5^2 lambda_C (E5&E6)",
  zeroQ[btE k5E^2 - bhE] && 1/c45["kappaOverKappaC"] === Qv[4] && 1/c56["kappaOverKappaC"] === Qv[4] Qv[5]^2];

section["A2  E4&E5: the chart in (X2, X3, W) (A1 model for the two smallest roots f4, f5)"];
subs45 = {k5s -> k5E, k6s -> k6E, as -> aE, bts -> btE};
p1E = k5s k6s as Ws/X3s; p2E = bts k5s^2 k6s^2 as^2/X3s;
Ccub = v^3 - (1 - p1E) v^2 + as X2s v - k6s as^2 X3s; Qd45 = v^2 - p1E v + p2E;
PqS = Pq[as, k6s as^2, k5s k6s^2 as^3, bts k5s^2 k6s^3 as^4];
idt45[F_] := Expand[Together[(PqS - Ccub Qd45) - (as (F[[1]] - X2s) v^3 - k6s as^2 (F[[2]] - X3s) v^2 + k5s k6s^2 as^3 (F[[3]] - Ws) v)]];
chk["A2: P - C Qd = a (F_X2 - X2) v^3 - k6 a^2 (F_X3 - X3) v^2 + k5 k6^2 a^3 (F_W - W) v identically (the maps of d3qi-maj.wl); so at a fixed point P = C Qd",
  idt45[e45Fmaps] === 0];
ctrl["A2: the identity fails for F_X3 with W^2 in place of W", idt45[{e45Fmaps[[1]], e45Fmaps[[2]] - X2s k5s Ws/X3s + X2s k5s Ws^2/X3s, e45Fmaps[[3]]}] =!= 0];
ctrl["A2: the identity fails for F_W with X3^2 in the denominator", idt45[{e45Fmaps[[1]], e45Fmaps[[2]], 1 - X2s bts k5s/X3s^2}] =!= 0];
chk["A2: every term of F_i - 1 contains a parameter (k5, k6, a, bt), and the F_i have monomial denominators in X3 only",
  AllTrue[e45Fmaps, Function[F, AllTrue[lmTerms[F - 1, {X2s, X3s, Ws, k5s, k6s, as, bts}], Total[#[[2, 4 ;; 7]]] >= 1 &]]] &&
   AllTrue[e45Fmaps, PolynomialQ[Expand[# X3s^3], {X2s, X3s, Ws, k5s, k6s, as, bts}] &]];
lamEx45 = -p2E/p1E^2;
chk["A2: lamEx := -p2/p1^2 = -bt X3/W^2, and lamEx/lambda = (-w3/lambda_C)(B3 X3)/(B4^2 W^2) for lambda = Q4 lambda_C (theta = Log(-w3/lambda_C) + Log(B3 X3) - 2 Log B4 - 2 Log W)",
  zeroQ[lamEx45 + bts X3s/Ws^2] && zeroQ[(lamEx45/(Qv[4] lamC) /. subs45) - (-w3/lamC) (bS[3] X3s)/(bS[4]^2 Ws^2)]];
ctrl["A2: the theta identity fails with W^1 in place of W^2", ! zeroQ[(lamEx45/(Qv[4] lamC) /. subs45) - (-w3/lamC) (bS[3] X3s)/(bS[4]^2 Ws)]];
chk["A2: Qd(p1 u) = p1^2 (u^2 - u - lamEx) (the A1 model u^2 - u = lamEx for the small pair v = p1 u, p1 (1 - u); f4/f5 = u/(1 - u)); its double root iff lamEx = -1/4",
  zeroQ[(Qd45 /. v -> p1E u) - p1E^2 (u^2 - u - lamEx45)] && zeroQ[Discriminant[u^2 - u - lam, u] - (1 + 4 lam)]];
ctrl["A2: the A1 reduction fails with lamEx = +p2/p1^2", ! zeroQ[(Qd45 /. v -> p1E u) - p1E^2 (u^2 - u + lamEx45)]];
d5E = bS[3] - 1 - Qv[5];
gId[F3_, Qx_] := zeroQ[((bS[3] F3 - 1) - (d5E + Qx (1 - bS[4] bS[2] X2s Ws/(bS[3] X3s)) - bS[3] (1 - p1E) bts k5s^2 k6s/X3s)) /. subs45];
chk["A2: B3 F_X3 - 1 = d5 + Q5 (1 - B4 B2 X2 W/(B3 X3)) - B3 (1 - p1) bt k5^2 k6/X3, d5 := B3 - 1 - Q5 (so at the fixed point |B3 X3 - 1| <= G)", gId[e45Fmaps[[2]], Qv[5]]];
ctrl["A2: the identity fails with Q6 in place of Q5", ! gId[e45Fmaps[[2]], Qv[6]]];
chk["A2: the cubic factor C = v^3 - T1 v^2 + T2 v - T3 has T1 = 1 - p1, T2 = a X2, T3 = k6 a^2 X3, and T3 p2 = e (the constant term)",
  zeroQ[Coefficient[Ccub, v, 2] + (1 - p1E)] && zeroQ[Coefficient[Ccub, v, 1] - as X2s] && zeroQ[Coefficient[Ccub, v, 0] + k6s as^2 X3s] &&
   zeroQ[k6s as^2 X3s p2E - bts k5s^2 k6s^3 as^4]];

section["A3  E5&E6: the chart in (p, P = p q) (A2 model for the three smallest roots f3, f4, f5)"];
subs56 = {k5s -> k5E, k6s -> k6E, as -> aE, bhs -> bhE};
qE = Ps/ps; t1E = k6s as Ps/ps; bepE = bhs ps^2/Ps^3;
Qd56 = v^2 - (1 - t1E) v + as ps; Cu56[al_] := v^3 - t1E v^2 + t1E^2 al v - t1E^3 bepE;
PqS56 = Pq[as, k6s as^2, k5s k6s^2 as^3, bhs k6s^3 as^4];   (* e = bt k5^2 k6^3 a^4 = bh k6^3 a^4 *)
idt56[F_, al_] := Expand[Together[(PqS56 - Qd56 Cu56[al]) - (as (F[[1]] - ps) v^3 + k6s as^2 (Ps - F[[2]]) v^2)]];
chk["A3: P - Qd Cu = a (F_p - p) v^3 + k6 a^2 (P - F_P) v^2 identically, Qd = v^2 - (1 - t1) v + a p, Cu = v^3 - t1 v^2 + t1^2 al' v - t1^3 be', t1 = k6 a P/p, be' = bh p^2/P^3, al' = e56alp",
  idt56[e56Fmaps, e56alp] === 0];
ctrl["A3: the identity fails for al' with the sign of its k6 bh/P^2 term flipped", idt56[e56Fmaps, e56alp + 2 k6s bhs/Ps^2] =!= 0];
ctrl["A3: the identity fails for F_P with k6^2 a bh/p replaced by k6 a bh/p", idt56[{e56Fmaps[[1]], e56Fmaps[[2]] + k6s^2 as bhs/ps - k6s as bhs/ps}, e56alp] =!= 0];
chk["A3: al' = (k5 - (1 - t1) k6 bh/p)/(p q^2) with q = P/p (the v^1 equation), and every term of F_p - 1, F_P - 1 contains a parameter",
  zeroQ[e56alp - (k5s - (1 - t1E) k6s bhs/ps)/(ps qE^2)] &&
   AllTrue[e56Fmaps, Function[F, AllTrue[lmTerms[F - 1, {ps, Ps, k5s, k6s, as, bhs}], Total[#[[2, 3 ;; 6]]] >= 1 &]]]];
chk["A3: Cu(t1 y) = t1^3 (y^3 - y^2 + al' y - be')", zeroQ[(Cu56[al] /. v -> t1E yv) - t1E^3 (yv^3 - yv^2 + al yv - bepE)]];
(* the A2 reduction: al' = (1 - s^2)/3, c = (1 - s)/3, y = s u + c *)
lamEx56[s_, be_] := (((1 - s)/3)^2 (1 - 2 (1 - s)/3) - be)/s^3;
chk["A3: with s^2 = 1 - 3 al', c = (1 - s)/3: y^3 - y^2 + al' y - be' = s^3 (u^3 - u^2 + lamEx) at y = s u + c, lamEx = (c^2 (1 - 2c) - be')/s^3; and c = al'/(1 + s)",
  zeroQ[((yv^3 - yv^2 + ((1 - s^2)/3) yv - be) /. yv -> s u + (1 - s)/3) - s^3 (u^3 - u^2 + lamEx56[s, be])] && zeroQ[(1 - s)/3 - ((1 - s^2)/3)/(1 + s)]];
ctrl["A3: the A2 reduction fails with c = (1 + s)/3", ! zeroQ[((yv^3 - yv^2 + ((1 - s^2)/3) yv - be) /. yv -> s u + (1 + s)/3) - s^3 (u^3 - u^2 + (((1 + s)/3)^2 (1 - 2 (1 + s)/3) - be)/s^3)]];
chk["A3: the A2 model u^3 - u^2 + lam has a double root iff lam (27 lam - 4) = 0; at lam = 4/27 it is (u - 2/3)^2 (u + 1/3)",
  zeroQ[Discriminant[u^3 - u^2 + lam, u] + lam (27 lam - 4)] && zeroQ[(u^3 - u^2 + 4/27) - (u - 2/3)^2 (u + 1/3)]];
(* theta: lamEx/lambda = (1 + x) (B2 p)^2/(P^3 B3^3 s^3), x = (-w3/lambda_C - 1) + c^2 (1 - 2c) K'/lambda, K' = P^3 B3^3/(p^2 B2^2), lambda = Q4 Q5^2 lambda_C *)
thId[Kp_] := Module[{lamv = Qv[4] Qv[5]^2 lamC, cc = (1 - s)/3, xx},
   xx = (-w3/lamC - 1) + cc^2 (1 - 2 cc) Kp/lamv;
   zeroQ[((lamEx56[s, bepE]/lamv) /. subs56) - (1 + xx) (bS[2] ps)^2/(Ps^3 bS[3]^3 s^3)]];
chk["A3: lamEx/lambda = (1 + x) (B2 p)^2/(P^3 W^(3/2)) with W^(3/2) = B3^3 s'^3, x = (-w3/lambda_C - 1) + c'^2 (1 - 2c') K'/lambda, K' = P^3 B3^3/(p^2 B2^2) (theta = 2 Log(B2 p) - 3 Log P - (3/2) Log W + Log(1 + x))",
  thId[Ps^3 bS[3]^3/(ps^2 bS[2]^2)]];
ctrl["A3: the theta identity fails with K' = P^3 B3^3/(p^2 B2^3)", ! thId[Ps^3 bS[3]^3/(ps^2 bS[2]^3)]];
d6E = bS[2] - 1 - Qv[6];
wId[Qx_] := zeroQ[((bS[3]^2 (1 - 3 e56alp) - 1) - (Qx + 2 d5E + (bS[3] - 1)^2 + 3 Qv[5] (1 - bS[4] bS[2] ps/Ps^2) + 3 bS[3]^2 (1 - t1E) k6s bhs/Ps^2)) /. subs56];
chk["A3: W - 1 = -Q5 + 2 d5 + (B3 - 1)^2 + 3 Q5 (1 - B4 B2 p/P^2) + 3 B3^2 (1 - t1) k6 bh/P^2, W := B3^2 (1 - 3 al') (the Q5 terms cancel to -Q5)", wId[-Qv[5]]];
ctrl["A3: the W identity fails with +Q5", ! wId[Qv[5]]];
bpId[Fp_] := zeroQ[((bS[2] Fp - 1) - (Qv[6] (1 - (1 - t1E) qE bS[3] bS[1]/bS[2]) + d6E - bS[2] k6s^2 as qE^2 e56alp)) /. subs56];
chk["A3: B2 F_p - 1 = Q6 (1 - (1 - t1) q B3 B1/B2) + d6 - B2 k6^2 a q^2 al', d6 := B2 - 1 - Q6 (so at the fixed point |B2 p - 1| <= BP)", bpId[e56Fmaps[[1]]]];
ctrl["A3: the BP identity fails for F_p with (1 + t1) in place of (1 - t1)", ! bpId[1 - (1 + t1E) k6s qE - k6s^2 as qE^2 e56alp]];
chk["A3: F_P - 1 = -(1 - t1) k6 q^2 al' - k6^2 a bh/p (so |P - 1| <= PP is the -3 Log P term), and the triple roots are t1 (s' u_i + c') = t1 s' u_i (1 + c'/(s' u_i))",
  zeroQ[e56Fmaps[[2]] - 1 + (1 - t1E) k6s qE^2 e56alp + k6s^2 as bhs/ps] && zeroQ[t1E (s uu + cc) - t1E s uu (1 + cc/(s uu))]];

section["A4  elementary lemmas; the Laurent majorant tool"];
chk["A4: Log(1 + z) = sum (-1)^(k+1) z^k/k and -log(1 - r) = sum r^k/k (Taylor coefficients to order 30): |Log(1 + z)| <= -log(1 - |z|) for |z| < 1",
  Module[{a = CoefficientList[Normal[Series[Log[1 + z], {z, 0, 30}]], z], b = CoefficientList[Normal[Series[-Log[1 - z], {z, 0, 30}]], z]}, Length[a] == Length[b] && AllTrue[Abs[a] - b, # == 0 &]]];
chk["A4: the rational constants of the Phi bound: (1225/1000)^2 >= 3/2, (1415/1000)^2 >= 2, (126/100)^3 >= 2", (1225/1000)^2 >= 3/2 && (1415/1000)^2 >= 2 && (126/100)^3 >= 2];
ctrl["A4: the constants are not slack beyond the third digit: (1224/1000)^2 < 3/2", (1224/1000)^2 < 3/2];
chk["A4: the cubic root bound: |y| >= 2, |y|^3 >= 8|b|, |a| <= 1/3 give |y^2| + |a y| + |b| <= (1/2 + 1/12 + 1/8)|y|^3 = (17/24)|y|^3 < |y|^3", 1/2 + 1/12 + 1/8 == 17/24 < 1];
chk["A4: the big pair of E5&E6: v1,2 = D1 (1 +- sq)/2, sq^2 = 1 - x, x = 4 D2/D1^2: v2/v1 = x/(1 + sq)^2 and v2 = D1 x/(2 (1 + sq))",
  zeroQ[(1 - sq)/(1 + sq) - (1 - sq^2)/(1 + sq)^2] && zeroQ[D1 (1 - sq)/2 - D1 (1 - sq^2)/(2 (1 + sq))]];
chk["A4: prodm1[{x1, x2, x3, x4}] = (1 + x1)(1 + x2)(1 + x3)(1 + x4) - 1 (a sum of products, non-decreasing)",
  zeroQ[prodm1[{x1, x2, x3, x4}] - ((1 + x1) (1 + x2) (1 + x3) (1 + x4) - 1)]];
(* lmaj on a single term is attained: -k5 k6 W/X3 at k5 = dl K5, k6 = dl K6, W = 1 + rW, X3 = 1 - r3 *)
Module[{par = {{k5s, dl, 102/100}, {k6s, dl, 103/100}}, unk = {{X3s, 1/100}, {Ws, 1/2}}, m, val},
  m = lmaj[-k5s k6s Ws/X3s, unk, par];
  val = Abs[-k5s k6s Ws/X3s /. {k5s -> dl 102/100, k6s -> dl 103/100, Ws -> 3/2, X3s -> 99/100}];
  chk["A4: lmaj of the single term -k5 k6 W/X3 is dl^2 (102/100)(103/100)(3/2)(100/99), attained at the extreme point", ((m //. numRules) /. dl -> 1/1000) == (val /. dl -> 1/1000)];
  ctrl["A4: a bound without the factor (1 + rW) is exceeded at that point", (val /. dl -> 1/1000) > (dl^2 (102/100) (103/100) (100/99) /. dl -> 1/1000)]];
(* sanity of lmaj/lmajD on the full maps: random points of the polydisc and parameters within their majorants (numerical, 30 digits) *)
SeedRandom[20261016];
lmTest[F_, unk_, par_, parM_, d0_, y0_, nS_] := Module[{dF = Table[D[F, unk[[j, 1]]], {j, Length[unk]}], m = (lmaj[F - 1, unk, parM] /. {dl -> d0, yy -> y0}) //. numRules, md, worst = 0, worstD = 0},
   md = Table[(lmajD[F, unk, parM, j] /. {dl -> d0, yy -> y0}) //. numRules, {j, Length[unk]}];
   Do[Module[{pv, uv, rules, f1, dv},
      pv = Table[RandomReal[{0, 1}, WorkingPrecision -> 30] (par[[i, 2]] /. {dl -> d0, yy -> y0}) par[[i, 3]] Exp[2 Pi I RandomReal[WorkingPrecision -> 30]], {i, Length[par]}];
      uv = Table[1 + RandomReal[{0, 1}, WorkingPrecision -> 30] unk[[j, 2]] Exp[2 Pi I RandomReal[WorkingPrecision -> 30]], {j, Length[unk]}];
      rules = Join[Thread[par[[All, 1]] -> pv], Thread[unk[[All, 1]] -> uv]];
      f1 = Abs[(F - 1) /. rules]; worst = Max[worst, f1/m];
      dv = Table[Abs[dF[[j]] /. rules], {j, Length[unk]}];
      worstD = Max[worstD, Max[Table[If[md[[j]] == 0, If[dv[[j]] == 0, 0, Infinity], dv[[j]]/md[[j]]], {j, Length[unk]}]]]], {nS}];
   {worst, worstD}];
Module[{par45 = {{k5s, dl, 102/100}, {k6s, dl, 103/100}, {as, dl, 101/100}, {bts, yy + nuBar dl^2, 105/100}}, unk45 = {{X2s, 1/100}, {X3s, 1/100}, {Ws, 1/2}},
   par56 = {{k5s, dl, 102/100}, {k6s, dl, 103/100}, {as, dl, 101/100}, {bhs, yy + nuBar dl^4, 105/100}}, unk56 = {{ps, 1/100}, {Ps, 1/100}}, w45, w56},
  w45 = Table[lmTest[e45Fmaps[[i]], unk45, par45, par45, 1/50, 20, 300], {i, 3}];
  w56 = Table[lmTest[e56Fmaps[[i]], unk56, par56, par56, 1/50, 5, 300], {i, 2}];
  Print["  max |F - 1|/lmaj and max |dF/du_j|/lmajD over 300 random points (delta = 1/50): E4&E5 ", N[w45, 4], ", E5&E6 ", N[w56, 4]];
  chk["A4 (sanity, numerical): lmaj and lmajD dominate |F - 1| and |dF/du_j| at 300 random points of the polydisc for each of the five chart maps", Max[w45, w56] <= 1];
  ctrl["A4 (sanity): the majorant of F_W - 1 halved is exceeded at some of 300 random points (lmaj is not slack by a factor 2)",
   Module[{par = par45, unk = unk45}, First[lmTest[e45Fmaps[[3]], unk, par, MapAt[#/2 &, par, {4, 3}], 1/50, 20, 300]] > 1]]];
summaryExit[];
