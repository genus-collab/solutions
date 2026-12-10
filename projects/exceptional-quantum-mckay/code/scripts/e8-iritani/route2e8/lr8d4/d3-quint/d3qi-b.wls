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
(* d3qi-b.wls -- agent d3-quint: the CERTIFIED local bounds at the E8 quintic-arm corners E4&E5 (level 201, A1, f4 = f5) and
   E5&E6 (level 203, A2, f3 = f4) for all t >= tD = 8.  EXACT RATIONAL ARITHMETIC ONLY (the evaluator supB of d3qi-lib.wl; floating
   point only in printing).  Majorants: d3qi-maj.wl (derivations in REPORT.txt section 2); the exact identities behind them: d3qi-a.wls.

   For a certified fixed range R = [lo, hi] of the offset off = log|lambda|/t (lambda = Lambda/kappa_p) the WIDENED range
   R~ = [lo - 1/16, hi + 1/16] is covered by pieces (width 1/64 within 1/4 of its ends, 1/8 in between); on every piece, for all t >= 8,
   all the conditions of the chart hold (box argument).  Since 1/(2t) <= 1/16, a disc of radius 1/2 in log lambda about a point with
   offset in R lies in R~ (Cauchy margin).  On R~ x [8, oo):
     - the base/node map is a self-map and a contraction of D (unique (B, w3), analytic in lambda), and the chart map likewise;
     - every log argument of the theta formula is < 1, the tier thresholds hold, and |theta_p| <= Theta_p(y, delta);
     - the t-independent bound thetaBound := max over the pieces of sup Theta_p;
     - E5&E6: |L_i| = |Log(1 + c'/(s' u_i))| <= PhiBar for the three model roots u_i (every branch);
     - root scales: E4&E5 |v1| > |v2| > |v3| > 2 max(|v4|, |v5|) (the A1 pair is the pair of the two smallest roots, f4 and f5);
       E5&E6 |v1| > 2|v2| > 4 max|triple| (the A2 triple is the three smallest roots f3, f4, f5).
   Tiers: S (q, |W - 1| (E4&E5), |x|, w1, 3|al'| (E5&E6) <= 1/8, xPhi <= 1/2, Theta <= 1/3) and X (1/2; 3|al'| <= 3/4; Theta finite).
   Threshold ends (t-dependent levels): pieces {off <= s0, delta^2/y <= K e^r} below and {off >= s1, delta y <= K e^r} above, s0, s1 the
   widened Tier-X ends; then the Cauchy bounds of radius r hold on {delta^2/y <= K}, resp. {delta y <= K}.
   Controls: every certified end moved outward by 1/64 (fixed ends) or by 1/1000 in K (threshold ends at their largest K) makes a
   condition fail; the evaluator rejects a bound without its decay factor; the majorants with their own-rate terms dropped are refuted
   by the certified C1 enclosure at the critical point; the Tier-S Theta test is not vacuous.
   Argument: "write" (default) writes data/local-E4E5.m and data/local-E5E6.m; "nowrite" does not. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-maj.wl"}]];
writeOut = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nowrite");
Print["d3qi-b.wls  ", DateString[], "   write = ", writeOut, tmL[]];
wid = 1/16;
c1Dir = lr8c1Dir <> "/c1-quint/data";

(* ---------------- the certified ranges (from d3qi-search.wls, logs/d3qi-search.log) ---------------- *)
rng = <|"E45S" -> {-107/64, 43/64}, "E45X" -> {-59/32, 27/32}, "E56S" -> {-59/32, 17/32}, "E56X" -> {-119/64, 45/64}|>;

section["B0  constants and the exact helpers"];
chk["B0: exponential enclosures: expLo(u) <= expUp(u), relative width <= 1e-20, at u = -64, -9/2, -1/4, 1/2, 4, 33/2",
  AllTrue[{-64, -9/2, -1/4, 1/2, 4, 33/2}, (expLo[#] <= expUp[#] && (expUp[#] - expLo[#]) <= 10^-20 expUp[#]) &]];
ctrl["B0: 1830/10^5 >= e^{-4} is refuted by the enclosure (1830/10^5 < expLo[-4])", 1830/10^5 < expLo[-4]];
chk["B0: integer square and cube roots exact on test values (isqrtN, icbrtN), and sqrtUp/sqrtLo/cbrtUp bracket 2, 3, 1/7",
  AllTrue[{0, 1, 2, 15, 16, 17, 10^60 + 12345, 2^201 - 1}, Module[{x = isqrtN[#]}, x^2 <= # < (x + 1)^2] &] &&
   AllTrue[{1, 7, 8, 9, 26, 27, 28, 10^60 + 12345, 3^120 - 1}, Module[{x = icbrtN[#]}, x^3 <= # < (x + 1)^3] &] &&
   AllTrue[{2, 3, 1/7}, (sqrtLo[#]^2 <= # <= sqrtUp[#]^2 && # <= cbrtUp[#]^3) &]];
chk["B0: -log(1 - v) upper bound nlog1mUp(v) >= -log(1 - v), and within 1e-20 of it at v = 1/8, 1/2, 9/10 (series with explicit tail)",
  AllTrue[{1/8, 1/2, 9/10}, (nlog1mUp[#] >= -Log[1 - N[#, 60]] && nlog1mUp[#] - (-Log[1 - N[#, 60]]) < 10^-20) &]];
chk["B0: the Cauchy margin: for t >= 8 a disc of radius 1/2 in log lambda changes the offset by at most 1/(2t) <= 1/16", 1/(2*8) <= wid];
chk["B0: the lumping constant D0 = expUp[-8] >= e^{-8} >= delta for t >= 8 (expLo[-8] <= D0), nCut = 12, Umax = 16", expLo[-8] <= D0 && D0 == expUp[-8]];
chk["B0: the evaluator on a known case: sup over off in [-1, 1], t >= 8 of delta^3 y + delta^2/y is e^{-16} + e^{-8} (to the outward rounding)",
  Module[{v = supB[dl^3 yy + dl^2 yy^-1, regOff[-1, 1]]}, v >= expLo[-16] + expLo[-8] && v <= (expUp[-16] + expUp[-8]) (1 + 10^-20)]];
ctrl["B0: the evaluator rejects a monomial that increases with t on the region (y alone on offsets [0, 1])", supT[yy, regOff[0, 1]] === $Failed];

regsOf[{lo_, hi_}] := regOff @@@ piecesOf[lo - wid, hi + wid, 1/8, 1/64, 1/4];
extUp[{lo_, hi_}] := {regOff[hi + wid, hi + wid + 1/64]};
extDn[{lo_, hi_}] := {regOff[lo - wid - 1/64, lo - wid]};
certFixed[name_, conds_, r_] := Module[{regs = regsOf[r], res, up, dn},
   res = evalRegions[conds, regs];
   Print["  ", name, ": certified range [", r[[1]], ", ", r[[2]], "] = [", N[r[[1]], 6], ", ", N[r[[2]], 6], "], widened [", r[[1]] - wid, ", ", r[[2]] + wid, "], ",
    Length[regs], " pieces; maxima over the pieces:"];
   printRegionRes[res];
   up = evalRegions[conds, extUp[r]]; dn = evalRegions[conds, extDn[r]];
   <|"ok" -> AllTrue[res[[All, 4]], TrueQ], "res" -> res, "regs" -> regs, "thetaBound" -> Last[res][[2]],
     "atEnds" -> <|"lowerEndPiece" -> {First[regs]["lo"][[2]], First[regs]["hi"][[2]]}, "lower" -> recRes[evalConds[conds, First[regs]]],
       "upperEndPiece" -> {Last[regs]["lo"][[2]], Last[regs]["hi"][[2]]}, "upper" -> recRes[evalConds[conds, Last[regs]]]|>,
     "profile" -> Table[{rg["lo"][[2]], rg["hi"][[2]], supT[Last[conds][[2]], rg]}, {rg, regs}],
     "upFails" -> ! AllTrue[up[[All, 4]], TrueQ], "upWhy" -> Select[up, ! TrueQ[#[[4]]] &][[All, 1]],
     "dnFails" -> ! AllTrue[dn[[All, 4]], TrueQ], "dnWhy" -> Select[dn, ! TrueQ[#[[4]]] &][[All, 1]]|>];
certThr[name_, conds_, reg_] := Module[{res = evalConds[conds, reg]},
   Print["  ", name, ":"]; printRegionRes[Append[#, {}] & /@ res];
   <|"ok" -> condsOK[res], "res" -> res, "thetaBound" -> Last[res][[2]], "why" -> failing[res]|>];
auxMax[aux_, regs_] := Association[KeyValueMap[#1 -> supMaxRegions[#2, regs] &, aux]];
recRes[res_] := ({#[[1]], #[[2]], #[[3]]} & /@ res);
kStr[K_] := ToString[K, InputForm];

(* =========================================== E4&E5 =========================================== *)
ex45S = e45Exprs[1/100, 1/100, 1/8]; ex45X = e45Exprs[1/100, 1/100, 1/2];
cond45S = e45Conds[ex45S, 1/8, 1/3]; cond45X = e45Conds[ex45X, 1/2, 100];
section["B1  E4&E5 (label 5, A1, chart in (X2, X3, W)), Tier S"];
c45S = certFixed["E4&E5 S", cond45S, rng["E45S"]];
chk["B1 E4&E5 S: on every piece of the widened range, for all t >= 8: base/node self-map and contraction, (X2, X3, W) self-map and contraction, q <= 1/8, |W - 1| <= 1/8, root scales, Theta <= 1/3",
  c45S["ok"]];
chk["B1 E4&E5: Theta_E45 is non-decreasing in delta at fixed y (every monomial has a non-negative delta-exponent)", dlExpsOK[ex45S["Theta"]] && dlExpsOK[ex45X["Theta"]]];
ctrl["B1 E4&E5 S: the upper end moved up by 1/64 makes a condition fail (" <> ToString[c45S["upWhy"]] <> ")", c45S["upFails"]];
ctrl["B1 E4&E5 S: the lower end moved down by 1/64 makes a condition fail (" <> ToString[c45S["dnWhy"]] <> ")", c45S["dnFails"]];
ctrl["B1 E4&E5 S: the Theta <= 1/3 test is not vacuous (the certified maximum exceeds 1/12)", c45S["thetaBound"] > 1/12];
ctrl["B1 E4&E5: the bound of |bt k5| without its factor delta (y (1 + q)) is rejected by the evaluator on the range (not a bound uniform in t)",
  supT[yy (1 + ex45S["q"]), regOff[rng["E45S"][[1]] - wid, rng["E45S"][[2]] + wid]] === $Failed];

section["B2  E4&E5, Tier X"];
c45X = certFixed["E4&E5 X", cond45X, rng["E45X"]];
chk["B2 E4&E5 X: on every piece of the widened range, for all t >= 8, all conditions hold (q, |W - 1| <= 1/2), with a finite t-independent Theta bound", c45X["ok"]];
ctrl["B2 E4&E5 X: the upper end moved up by 1/64 makes a condition fail (" <> ToString[c45X["upWhy"]] <> ")", c45X["upFails"]];
ctrl["B2 E4&E5 X: the lower end moved down by 1/64 makes a condition fail (" <> ToString[c45X["dnWhy"]] <> ")", c45X["dnFails"]];

section["B3  E4&E5, threshold ends beyond Tier X (Cauchy factor e^{1/2})"];
thr45 = <||>;
ex45T = e45Exprs[1/100, 1/100, 9/10]; ex45U = e45Exprs[1/100, 1/100, 99/100];
Module[{s0 = rng["E45X"][[1]] - wid, s1 = rng["E45X"][[2]] + wid, condLo = e45Conds[ex45X, 9/10, 100], condHi = e45Conds[ex45X, 1/2, 100], condHiT = e45Conds[ex45T, 1/2, 1000], condHiU = e45Conds[ex45U, 1/2, 10^4], condLo99 = e45Conds[ex45X, 99/100, 1000]},
  Do[Module[{c = certThr["lower end {off <= " <> kStr[s0] <> ", delta^2/y <= " <> kStr[K] <> " e^{1/2}}", condLo, regThrLo[2, rUp[K expUp[1/2]], s0]]},
     chk["B3 E4&E5: on {off <= " <> kStr[s0] <> ", delta^2/y <= " <> kStr[K] <> " e^{1/2}} (i.e. |lambda_C| >= " <> kStr[1/K] <> " e^{-1/2}), t >= 8, all conditions hold (q <= 9/10)", c["ok"]];
     thr45["lo" <> kStr[K]] = <|"K" -> K, "side" -> "lower (towards the node)", "region" -> "off <= " <> kStr[s0] <> " and delta^2/|lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta^2/|lambda| <= K (i.e. |lambda_C| >= 1/K), offsets >= the lower Tier-X end region", "thetaBound" -> c["thetaBound"],
       "validity" -> recRes[c["res"]]|>], {K, {1/8, 1/4, 1/3, 1/2, 543/1000}}];
  Module[{c = certThr["moved: lower end with K = 68/125 (from the largest 543/1000)", condLo, regThrLo[2, rUp[(68/125) expUp[1/2]], s0]]},
   ctrl["B3 E4&E5: the lower threshold end moved from its largest K = 543/1000 to 68/125 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Module[{c = certThr["lower end with q <= 99/100, K = 281/500", condLo99, regThrLo[2, rUp[(281/500) expUp[1/2]], s0]]},
   chk["B3 E4&E5: with the q-threshold 99/100 the lower end reaches K = 281/500 (|lambda_C| >= (500/281) e^{-1/2}, t >= 8), all conditions hold", c["ok"]];
   thr45["lo99"] = <|"K" -> 281/500, "side" -> "lower (towards the node), widest (q <= 99/100)", "region" -> "off <= " <> kStr[s0] <> " and delta^2/|lambda| <= K e^(1/2)",
     "cauchyRadius" -> 1/2, "cauchyValidOn" -> "|lambda_C| >= 500/281", "thetaBound" -> c["thetaBound"], "validity" -> recRes[c["res"]]|>;
   Module[{c2 = certThr["moved: lower end (q <= 99/100) with K = 563/1000", condLo99, regThrLo[2, rUp[(563/1000) expUp[1/2]], s0]]},
    ctrl["B3 E4&E5: with q <= 99/100 the lower end moved to K = 563/1000 makes a condition fail (" <> ToString[c2["why"]] <> ")", ! c2["ok"]]]];
  Do[Module[{c = certThr["upper end (rW = 1/2) {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^{1/2}}", condHi, regThrHi[s1, 1, rUp[K expUp[1/2]]]]},
     chk["B3 E4&E5: on {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^{1/2}}, t >= 8, all conditions hold (rW = 1/2)", c["ok"]];
     thr45["hi" <> kStr[K]] = <|"K" -> K, "rW" -> 1/2, "side" -> "upper (towards E5&E6)", "region" -> "off >= " <> kStr[s1] <> " and delta |lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta |lambda| <= K", "thetaBound" -> c["thetaBound"], "validity" -> recRes[c["res"]]|>], {K, {1/8, 1/4, 37/125}}];
  Module[{c = certThr["moved: upper end (rW = 1/2) with K = 297/1000 (from the largest 37/125)", condHi, regThrHi[s1, 1, rUp[(297/1000) expUp[1/2]]]]},
   ctrl["B3 E4&E5: the upper threshold end (rW = 1/2) moved from its largest K = 37/125 to 297/1000 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Do[Module[{c = certThr["upper end (rW = 9/10) {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^{1/2}}", condHiT, regThrHi[s1, 1, rUp[K expUp[1/2]]]]},
     chk["B3 E4&E5: on {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^{1/2}}, t >= 8, all conditions hold (rW = 9/10)", c["ok"]];
     thr45["hiT" <> kStr[K]] = <|"K" -> K, "rW" -> 9/10, "side" -> "upper (towards E5&E6), widest", "region" -> "off >= " <> kStr[s1] <> " and delta |lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta |lambda| <= K", "thetaBound" -> c["thetaBound"], "validity" -> recRes[c["res"]]|>], {K, {1/3, 1/2, 267/500}}];
  Module[{c = certThr["moved: upper end (rW = 9/10) with K = 107/200 (from the largest 267/500)", condHiT, regThrHi[s1, 1, rUp[(107/200) expUp[1/2]]]]},
   ctrl["B3 E4&E5: the upper threshold end (rW = 9/10) moved from its largest K = 267/500 to 107/200 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Module[{c = certThr["upper end (rW = 99/100), K = 587/1000", condHiU, regThrHi[s1, 1, rUp[(587/1000) expUp[1/2]]]]},
   chk["B3 E4&E5: with rW = 99/100 the upper end reaches {delta y <= (587/1000) e^{1/2}}, t >= 8, all conditions hold", c["ok"]];
   thr45["hiU"] = <|"K" -> 587/1000, "rW" -> 99/100, "side" -> "upper (towards E5&E6), widest (rW = 99/100)", "region" -> "off >= " <> kStr[s1] <> " and delta |lambda| <= K e^(1/2)",
     "cauchyRadius" -> 1/2, "cauchyValidOn" -> "delta |lambda| <= 587/1000", "thetaBound" -> c["thetaBound"], "validity" -> recRes[c["res"]]|>;
   Module[{c2 = certThr["moved: upper end (rW = 99/100) with K = 147/250", condHiU, regThrHi[s1, 1, rUp[(147/250) expUp[1/2]]]]},
    ctrl["B3 E4&E5: with rW = 99/100 the upper end moved to K = 147/250 makes a condition fail (" <> ToString[c2["why"]] <> ")", ! c2["ok"]]]]];

(* =========================================== E5&E6 =========================================== *)
ex56 = e56Exprs[1/100, 1/100];
cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3]; cond56X = e56Conds[ex56, 1/2, 1/2, 3/4, 100];
section["B4  E5&E6 (label 4, A2, chart in (p, P)), Tier S"];
c56S = certFixed["E5&E6 S", cond56S, rng["E56S"]];
chk["B4 E5&E6 S: on every piece of the widened range, for all t >= 8: base/node, (p, P) self-map and contraction, 3|al'|, w1, q, |x| <= 1/8, xPhi <= 1/2, root scales, Theta <= 1/3",
  c56S["ok"]];
chk["B4 E5&E6: Theta_E56 and PhiBar are non-decreasing in delta at fixed y", dlExpsOK[ex56["Theta"]] && dlExpsOK[ex56["PhiBar"]]];
phiS = supMaxRegions[ex56["PhiBar"], c56S["regs"]];
Print["  PhiBar on the widened Tier-S range <= ", sci[phiS]];
chk["B4 E5&E6 S: PhiBar (bound of every |L_i|) has a finite t-independent bound on the widened range (<= nlog1m(1/2) < 0.7)", phiS =!= $Failed && phiS < 7/10];
ctrl["B4 E5&E6 S: the upper end moved up by 1/64 makes a condition fail (" <> ToString[c56S["upWhy"]] <> ")", c56S["upFails"]];
ctrl["B4 E5&E6 S: the lower end moved down by 1/64 makes a condition fail (" <> ToString[c56S["dnWhy"]] <> ")", c56S["dnFails"]];
ctrl["B4 E5&E6 S: the Theta <= 1/3 test is not vacuous (the certified maximum exceeds 1/12)", c56S["thetaBound"] > 1/12];
ctrl["B4 E5&E6: the bound of |k6 bh| without its factor delta is rejected by the evaluator on the range",
  supT[yy (1 + ex56["q"]), regOff[rng["E56S"][[1]] - wid, rng["E56S"][[2]] + wid]] === $Failed];

section["B5  E5&E6, Tier X"];
c56X = certFixed["E5&E6 X", cond56X, rng["E56X"]];
chk["B5 E5&E6 X: on every piece of the widened range, for all t >= 8, all conditions hold (q, |x|, w1 <= 1/2, 3|al'| <= 3/4, xPhi <= 1/2), finite Theta bound", c56X["ok"]];
phiX = supMaxRegions[ex56["PhiBar"], c56X["regs"]];
Print["  PhiBar on the widened Tier-X range <= ", sci[phiX]];
ctrl["B5 E5&E6 X: the upper end moved up by 1/64 makes a condition fail (" <> ToString[c56X["upWhy"]] <> ")", c56X["upFails"]];
ctrl["B5 E5&E6 X: the lower end moved down by 1/64 makes a condition fail (" <> ToString[c56X["dnWhy"]] <> ")", c56X["dnFails"]];

section["B6  E5&E6, threshold ends beyond Tier X: upper (towards E6&E7) with Cauchy radius r, lower (towards E4&E5)"];
thr56 = <||>;
kMax56 = <|1/2 -> 199/1000, 1/4 -> 51/200, 1/8 -> 289/1000, 0 -> 41/125|>;      (* the largest K (resolution 1/1000) found by d3qi-search.wls *)
Module[{s0 = rng["E56X"][[1]] - wid, s1 = rng["E56X"][[2]] + wid, condHi = e56Conds[ex56, 1/2, 1, 1, 10^6], condLo = e56Conds[ex56, 1/2, 1/2, 3/4, 100]},
  Do[Module[{K = kr[[1]], r = kr[[2]], c, phib, reg},
     reg = regThrHi[s1, 1, rUp[K expUp[r]]];
     c = certThr["upper end {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^{" <> kStr[r] <> "}}", condHi, reg];
     phib = supT[ex56["PhiBar"], reg];
     chk["B6 E5&E6: on {off >= " <> kStr[s1] <> ", delta y <= " <> kStr[K] <> " e^" <> kStr[r] <> "}, t >= 8, all conditions hold (3|al'| < 1, w1 < 1, |x| <= 1/2, xPhi <= 1/2); Theta <= " <> sci[c["thetaBound"]],
      c["ok"] && phib =!= $Failed];
     thr56["hi" <> kStr[K] <> "r" <> kStr[r]] = <|"K" -> K, "side" -> "upper (towards E6&E7)", "region" -> "off >= " <> kStr[s1] <> " and delta |lambda| <= K e^r",
       "cauchyRadius" -> r, "cauchyValidOn" -> "delta |lambda| <= K (= e^{(L - 204) t} <= K)", "thetaBound" -> c["thetaBound"], "phiBound" -> phib,
       "largestK" -> TrueQ[kMax56[r] == K], "validity" -> recRes[c["res"]]|>],
    {kr, {{1/10, 1/2}, {1/8, 1/2}, {1/6, 1/2}, {199/1000, 1/2}, {1/5, 1/4}, {51/200, 1/4}, {1/4, 1/8}, {289/1000, 1/8}, {3/10, 0}, {41/125, 0}}}];
  Do[Module[{K = kMax56[r] + 1/1000, c},
     c = certThr["moved: upper end with K = " <> kStr[K] <> ", r = " <> kStr[r], condHi, regThrHi[s1, 1, rUp[K expUp[r]]]];
     ctrl["B6 E5&E6: the upper threshold end moved from its largest K = " <> kStr[kMax56[r]] <> " to " <> kStr[K] <> " (r = " <> kStr[r] <> ") makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]],
    {r, {1/2, 1/4, 1/8, 0}}];
  Do[Module[{c = certThr["lower end {off <= " <> kStr[s0] <> ", delta^2/y <= " <> kStr[K] <> " e^{1/2}}", condLo, regThrLo[2, rUp[K expUp[1/2]], s0]], phib},
     phib = supT[ex56["PhiBar"], regThrLo[2, rUp[K expUp[1/2]], s0]];
     chk["B6 E5&E6: on {off <= " <> kStr[s0] <> ", delta^2/y <= " <> kStr[K] <> " e^{1/2}} (i.e. |lambda_{E4&E5}| >= " <> kStr[1/K] <> " e^{-1/2}), t >= 8, all conditions hold", c["ok"] && phib =!= $Failed];
     thr56["lo" <> kStr[K]] = <|"K" -> K, "side" -> "lower (towards E4&E5)", "region" -> "off <= " <> kStr[s0] <> " and delta^2/|lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta^2/|lambda| <= K (= 1/|lambda_{E4&E5}| <= K)", "thetaBound" -> c["thetaBound"], "phiBound" -> phib,
       "validity" -> recRes[c["res"]]|>], {K, {1/8, 1/4, 1/3, 43/125}}];
  Module[{c = certThr["moved: lower end with K = 69/200 (from the largest 43/125)", condLo, regThrLo[2, rUp[(69/200) expUp[1/2]], s0]]},
   ctrl["B6 E5&E6: the lower threshold end moved from its largest K = 43/125 to 69/200 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]]];

section["B7  the handover E4&E5 -> E5&E6 (levels 201 .. 203): the overlap, with margins"];
(* lambda_{E5&E6} = Q5^2 lambda_{E4&E5}, so off_{E5&E6} = off_{E4&E5} - 2 exactly (|Q5| = delta); level = 201 + off_{E4&E5} = 203 + off_{E5&E6} *)
Module[{hi45X = rng["E45X"][[2]], hi45S = rng["E45S"][[2]], lo56X = rng["E56X"][[1]], lo56S = rng["E56S"][[1]], ovX, ovS, sub45, sub56, th45, th56, ph56},
  ovX = {203 + lo56X, 201 + hi45X}; ovS = {203 + lo56S, 201 + hi45S};
  Print["  overlap of the certified Tier-X ranges in levels: [", ovX[[1]], ", ", ovX[[2]], "] = [", N[ovX[[1]], 6], ", ", N[ovX[[2]], 6], "]  (width ", N[ovX[[2]] - ovX[[1]], 4], ")"];
  Print["  overlap of the certified Tier-S ranges in levels: [", ovS[[1]], ", ", ovS[[2]], "] = [", N[ovS[[1]], 6], ", ", N[ovS[[2]], 6], "]  (width ", N[ovS[[2]] - ovS[[1]], 4], ")"];
  chk["B7: the certified fixed ranges overlap, for every t >= 8: Tier X on levels [" <> kStr[ovX[[1]]] <> ", " <> kStr[ovX[[2]]] <> "], Tier S on [" <> kStr[ovS[[1]]] <> ", " <> kStr[ovS[[2]]] <> "] (both of positive width)",
   ovX[[1]] < ovX[[2]] && ovS[[1]] < ovS[[2]]];
  (* the bounds on the levels [201 + 3/16, 201 + 5/8] (inside the Tier-S overlap; E4&E5 offsets [3/16, 5/8], E5&E6 offsets [-29/16, -11/8]), widened by 1/16 *)
  sub45 = regOff @@@ piecesOf[3/16 - wid, 5/8 + wid, 1/64, 1/64, 1/4]; sub56 = regOff @@@ piecesOf[-29/16 - wid, -11/8 + wid, 1/64, 1/64, 1/4];
  th45 = supMaxRegions[ex45S["Theta"], sub45]; th56 = supMaxRegions[ex56["Theta"], sub56]; ph56 = supMaxRegions[ex56["PhiBar"], sub56];
  Print["  on levels [201 + 3/16, 201 + 5/8] (widened by 1/16): Theta_E45 (Tier S) <= ", sci[th45], ", Theta_E56 <= ", sci[th56], ", PhiBar_E56 <= ", sci[ph56]];
  chk["B7: on the levels [201 + 3/16, 201 + 5/8] (inside both Tier-S ranges; widened by 1/16) both charts hold with Theta_E45 <= 1/3, Theta_E56 <= 1/3, PhiBar <= 0.7",
   th45 =!= $Failed && th56 =!= $Failed && ph56 =!= $Failed && th45 <= 1/3 && th56 <= 1/3 && ph56 <= 7/10 &&
    IntervalMemberQ[Interval[{rng["E45S"][[1]], rng["E45S"][[2]]}], Interval[{3/16, 5/8}]] && IntervalMemberQ[Interval[{rng["E56S"][[1]], rng["E56S"][[2]]}], Interval[{-29/16, -11/8}]]];
  ctrl["B7: the same test on the levels [201 + 1/4, 201 + 3/4] fails (it leaves the E4&E5 Tier-S range: Theta_E45 > 1/3 or the containment fails)",
   Module[{s45 = regOff @@@ piecesOf[1/4 - wid, 3/4 + wid, 1/64, 1/64, 1/4], v},
    v = supMaxRegions[ex45S["Theta"], s45]; ! (v =!= $Failed && v <= 1/3 && IntervalMemberQ[Interval[{rng["E45S"][[1]], rng["E45S"][[2]]}], Interval[{1/4, 3/4}]])]];
  (* at the level 201.5 where both arm rates are 1/2 (LR8/a1): the pieces of width 1/32 about offsets 1/2 (E4&E5) and -3/2 (E5&E6) *)
  Print["  at level 201.5 +- 1/64 (t >= 8): Theta_E45 (Tier S) <= ", sci[supT[ex45S["Theta"], regOff[1/2 - 1/64, 1/2 + 1/64]]], ", Theta_E56 <= ",
   sci[supT[ex56["Theta"], regOff[-3/2 - 1/64, -3/2 + 1/64]]], ", PhiBar_E56 <= ", sci[supT[ex56["PhiBar"], regOff[-3/2 - 1/64, -3/2 + 1/64]]],
   "   (leading forms at t = 8: 2 delta y = 2 e^{-4} = 0.0366; delta^2/(4y) = e^{-4}/4 = 0.0046)"];
  (* the threshold forms: {1/|lambda_{E4&E5}| <= K2} (E5&E6 lower) and {delta |lambda_{E4&E5}| <= K1} (E4&E5 upper, rW = 1/2) overlap iff delta <= K1 K2 *)
  chk["B7: the threshold forms overlap for every t >= 8: {1/|lambda_E45| <= 1/3} (E5&E6) and {delta |lambda_E45| <= 1/4} (E4&E5) meet in 3 <= |lambda_E45| <= e^t/4, nonempty as e^8/4 > 3",
   expLo[8]/4 > 3];
  ctrl["B7: the overlap test detects a non-overlap (E4&E5 ending at level 201 + 1/8 against E5&E6 from " <> kStr[203 + lo56X] <> ")", ! (203 + lo56X < 201 + 1/8)]];

section["B8  consistency with C1 at the critical points (t = 8): the majorants with their own-rate terms dropped are refuted"];
(* At the critical point (the unique root u_b of D(.; 8) in D_b(8), LR8C1 c1-quint), lamEx = lambda* and e^{-theta_crit} = (1 + c_b) rho_b with
   |Log rho_b| <= E_b(8) <= Epoly(1832/10^5) (s = e^{-t/2} = e^{-4} <= 1832/10^5); so |theta_crit| >= |Log(1 + c_b)| - E_b(8) >= |c| - |c|^2/(2 (1 - |c|)) - E_b(8)
   with |c| bounded by the triangle inequality (|Q_k| = delta^{d_k}).  The offset of y_crit = |lambda*| |1 + c| |rho| at t = 8 lies in the piece P (checked
   exactly).  A valid majorant M' satisfies M'(y_crit, e^{-8}) >= |theta_crit|; we show sup_P M' < the lower bound for the majorants with a term dropped. *)
Module[{d45 = Global`pkgGet[c1Dir <> "/enc-E4E5.m"], d56 = Global`pkgGet[c1Dir <> "/enc-E5E6.m"], sB = 1832/10^5, dLo = expLo[-8], dHi = expUp[-8]},
  Print["  C1 records: enc-E4E5.m sha256 ", sha[c1Dir <> "/enc-E4E5.m"], ", enc-E5E6.m sha256 ", sha[c1Dir <> "/enc-E5E6.m"]];
  chk["B8: 1832/10^5 >= e^{-4} (so E_b(8) <= Epoly(1832/10^5), Epoly increasing in s)", sB >= expUp[-4]];
  Module[{E = rUp[d45["Epoly"] /. s -> sB], cLo, cHi, Lb, P, ylo, yhi, Mdrop, Mfull},
   chk["B8 E4&E5: the C1 record is the corner E4&E5 with c_b = -2 Q4 - Q5/2 and lambda* = -1/4", d45["corner"] === "E4&E5" && d45["cb"] === -2 Qv[4] - Qv[5]/2 && d45["lamstar"] == -1/4];
   cLo = dLo/2 - 2 dHi^2; cHi = dHi/2 + 2 dHi^2;
   Lb = cLo - cHi^2/(2 (1 - cHi)) - E;
   P = {-174/1000, -173/1000}; ylo = rDown[(1/4) (1 - cHi) expLo[-E]]; yhi = rUp[(1/4) (1 + cHi) expUp[E]];
   chk["B8 E4&E5: y_crit(8) in [" <> sci[ylo] <> ", " <> sci[yhi] <> "] and its offset lies in P = [-174/1000, -173/1000] (e^{8 P} brackets it)", expUp[8 P[[1]]] <= ylo && yhi <= expLo[8 P[[2]]]];
   Mdrop = supT[nlog1m[ex45S["q"]] + nlog1m[ex45S["G"]] + 2 nlog1m[ex45S["eB4"]], regOff @@ P];          (* Theta_E45 without 2 nlog1m(|W - 1|) *)
   Mfull = supT[ex45S["Theta"], regOff @@ P];
   Print["  E4&E5: |theta_crit(8)| >= ", sci[Lb], " (E_b(8) <= ", sci[E], ");  Theta without 2 nlog1m(|W - 1|) <= ", sci[Mdrop], " on P;  full Theta <= ", sci[Mfull], " on P"];
   chk["B8 E4&E5 (consistency): at the critical point Theta_E45 >= 2 |W - 1|-bound >= 2 delta y (every factor of that lmaj term is >= 1) >= 2 e^{-8} y_lo, which exceeds the C1 lower bound of |theta_crit|",
    2 dLo ylo > Lb];
   ctrl["B8 E4&E5: Theta_E45 with its own-rate term 2 nlog1m(|W - 1|) dropped is below the certified lower bound of |theta_crit(8)|: not a majorant", Mdrop =!= $Failed && Mdrop < Lb];
   (* a WRONG first correction c' = -2 Q4 - (3/5) Q5 in place of c_b: then |theta_crit| >= |Log(1 + c')| - E_b(8) would exceed the certified majorant on P *)
   Module[{cwLo = (3/5) dLo - 2 dHi^2, cwHi = (3/5) dHi + 2 dHi^2, LbW},
    LbW = cwLo - cwHi^2/(2 (1 - cwHi)) - E;
    Print["  E4&E5: with the wrong first correction -2 Q4 - (3/5) Q5: |theta_crit| would be >= ", sci[LbW], " > sup_P Theta_E45 = ", sci[Mfull]];
    ctrl["B8 E4&E5: a wrong first correction c = -2 Q4 - (3/5) Q5 is refuted: the certified majorant on P is below the lower bound |Log(1 + c)| - E_b(8) it would force", Mfull =!= $Failed && Mfull < LbW]]];
  Module[{E = rUp[d56["Epoly"] /. s -> sB], cLo, cHi, Lb, P, ylo, yhi, Mdrop, Mfull},
   chk["B8 E5&E6: the C1 record is the corner E5&E6 with c_b = -3 Q5/2 - 2 Q6/3 and lambda* = 4/27", d56["corner"] === "E5&E6" && d56["cb"] === -3 Qv[5]/2 - 2 Qv[6]/3 && d56["lamstar"] == 4/27];
   cLo = (3/2) dLo - (2/3) dHi; cHi = (3/2) dHi + (2/3) dHi;
   Lb = cLo - cHi^2/(2 (1 - cHi)) - E;
   P = {-239/1000, -238/1000}; ylo = rDown[(4/27) (1 - cHi) expLo[-E]]; yhi = rUp[(4/27) (1 + cHi) expUp[E]];
   chk["B8 E5&E6: y_crit(8) in [" <> sci[ylo] <> ", " <> sci[yhi] <> "] and its offset lies in P = [-239/1000, -238/1000]", expUp[8 P[[1]]] <= ylo && yhi <= expLo[8 P[[2]]]];
   Mdrop = supT[2 nlog1m[ex56["BP"]] + 3 nlog1m[ex56["PP"]] + nlog1m[ex56["Px"]], regOff @@ P];   (* Theta_E56 without (3/2) nlog1m(w1) *)
   Mfull = supT[ex56["Theta"], regOff @@ P];
   Print["  E5&E6: |theta_crit(8)| >= ", sci[Lb], " (E_b(8) <= ", sci[E], ");  Theta without (3/2) nlog1m(w1) <= ", sci[Mdrop], " on P;  full Theta <= ", sci[Mfull]];
   chk["B8 E5&E6 (consistency): at the critical point Theta_E56 >= (3/2) w1 >= (3/2) delta (w1 contains the term dl = |Q5|), which exceeds the C1 lower bound of |theta_crit|",
    (3/2) dLo > Lb];
   ctrl["B8 E5&E6: Theta_E56 with its own-rate term (3/2) nlog1m(w1) dropped is below the certified lower bound of |theta_crit(8)|: not a majorant", Mdrop =!= $Failed && Mdrop < Lb];
   (* a WRONG first correction c' = -(3/2) Q5 - Q6: |c'| = |(3/2) e^{i pi/15} + e^{i pi/20}| delta, |.|^2 = 13/4 + 3 cos(pi/60) >= 13/4 + 3 (1 - (22/420)^2/2) (pi <= 22/7, cos x >= 1 - x^2/2) *)
   Module[{k2 = 13/4 + 3 (1 - (22/420)^2/2), cwLo, cwHi, LbW},
    cwLo = sqrtLo[k2] dLo; cwHi = (3/2 + 1) dHi;
    LbW = cwLo - cwHi^2/(2 (1 - cwHi)) - E;
    Print["  E5&E6: with the wrong first correction -(3/2) Q5 - Q6: |theta_crit| would be >= ", sci[LbW], " > sup_P Theta_E56 = ", sci[Mfull]];
    ctrl["B8 E5&E6: a wrong first correction c = -(3/2) Q5 - Q6 is refuted: the certified majorant on P is below the lower bound |Log(1 + c)| - E_b(8) it would force", Mfull =!= $Failed && Mfull < LbW]]]];

(* ---------------- outputs ---------------- *)
nodeTable[e_] := Association[(# -> ndDef[#]) & /@ nodesOf[e]];
langStr = "nd[name] -> nodes[name]; dl = delta = e^{-t}; yy = y = |lambda|; inv1m[e] = 1/(1-e); nlog1m[e] = -log(1-e); phiF[e] = e/(1-e); invSqrt1m[e] = 1/sqrt(1-e); opsInv[e] = 1/(1+sqrt(1-e)); sqrtU = sqrt; cbrtU = cube root; expF = exp; maxF = max; minF = min";
scriptsRec := <|"d3qi-lib.wl" -> sha[FileNameJoin[{myDir, "d3qi-lib.wl"}]], "d3qi-maj.wl" -> sha[FileNameJoin[{myDir, "d3qi-maj.wl"}]],
   "d3qi-a.wls" -> sha[FileNameJoin[{myDir, "d3qi-a.wls"}]], "d3qi-b.wls" -> sha[FileNameJoin[{myDir, "d3qi-b.wls"}]], "run" -> "d3qi-b.wls (logs/d3qi-b.log)"|>;
If[writeOut,
  Module[{fE45 = FileNameJoin[{myDir, "data", "local-E4E5.m"}], fE56 = FileNameJoin[{myDir, "data", "local-E5E6.m"}], aux45S, aux45X, aux56S, aux56X},
   aux45S = auxMax[ex45S["aux"], c45S["regs"]]; aux45X = auxMax[ex45X["aux"], c45X["regs"]];
   aux56S = auxMax[ex56["aux"], c56S["regs"]]; aux56X = auxMax[ex56["aux"], c56X["regs"]];
   Global`pkgPut[<|"corner" -> "E4&E5", "label" -> "5", "level" -> 201, "model" -> "A1 (v^2 - v = lambda, lambda* = -1/4); collision f4 = f5 (the two smallest roots)",
     "chart" -> "P = C(v) (v^2 - p1 v + p2), unknowns (X2, X3, W) (d3qi-maj.wl e45Fmaps)", "tD" -> 8,
     "range" -> rng["E45X"], "rangeWidened" -> rng["E45X"] + {-wid, wid}, "rangeLevels" -> 201 + rng["E45X"], "thetaBound" -> c45X["thetaBound"],
     "validity" -> recRes[c45X["res"]], "validityAtEnds" -> c45X["atEnds"], "thetaProfile" -> c45X["profile"],
     "rangeS" -> rng["E45S"], "rangeSWidened" -> rng["E45S"] + {-wid, wid}, "rangeSLevels" -> 201 + rng["E45S"], "thetaBoundS" -> c45S["thetaBound"],
     "validityS" -> recRes[c45S["res"]], "validityAtEndsS" -> c45S["atEnds"], "thetaProfileS" -> c45S["profile"],
     "thresholdEnds" -> thr45,
     "Theta" -> <|"top" -> ex45X["Theta"], "nodes" -> nodeTable[ex45X["Theta"]]|>, "ThetaS" -> <|"top" -> ex45S["Theta"], "nodes" -> nodeTable[ex45S["Theta"]]|>,
     "ThetaT" -> <|"top" -> ex45T["Theta"], "nodes" -> nodeTable[ex45T["Theta"]], "note" -> "the majorant of the rW = 9/10 threshold ends"|>,
     "ThetaLeading" -> "2 delta y + delta^2 (2 + nuBar/y) + O(delta^2 (1 + y)) (nuBar = 201/200); own rate 1 (at lambda* = -1/4 the term 2 delta y is |Q5|/2 of c = -2 Q4 - Q5/2)",
     "aux" -> nodeTable[Values[ex45X["aux"]]], "auxTop" -> ex45X["aux"], "auxMaxX" -> aux45X, "auxMaxS" -> aux45S,
     "language" -> langStr, "parameters" -> <|"rho" -> rho, "nuBar" -> nuBar, "r2" -> 1/100, "r3" -> 1/100, "rWX" -> 1/2, "rWS" -> 1/8, "rWT" -> 9/10, "nCut" -> nCut, "Umax" -> Umax|>,
     "symbols" -> "lambda = Lambda/kappa_{E4&E5} = Q4 lambda_C; offset = log(y)/t = L - 201",
     "theta" -> "theta = Log(-w3/lambda_C) + Log(B3 X3) - 2 Log B4 - 2 Log W (principal logs); lamEx = lambda e^theta = -bt X3/W^2 = -v4 v5/(v4 + v5)^2 exactly",
     "PhiTerms" -> "none (A1: f4/f5 = u/(1 - u) exactly, u^2 - u = lamEx)",
     "rootScales" -> "|v1| > |v2| > 4 delta^2 > |v3| > 2 max(|v4|, |v5|) on the widened ranges (Rouche on |v| = 4 delta and 4 delta^2): the A1 pair is the pair of the two smallest roots (f4, f5)",
     "cauchyRadius" -> 1/2, "derivativeBound" -> "on the range: |d^k theta/d(log lambda)^k| <= k! 2^k thetaBound (theta holomorphic in lambda on the widened annulus)",
     "scripts" -> scriptsRec, "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent d3-quint (lr8d4), d3qi-b.wls. For every t >= 8 and every point of the widened range (all phases of lambda). Inputs: H1-H6 of REPORT.txt section 0. See REPORT.txt."|>, fE45];
   Global`pkgPut[<|"corner" -> "E5&E6", "label" -> "4", "level" -> 203, "model" -> "A2 (u^3 - u^2 + lambda = 0, lambda* = 4/27); collision f3 = f4 of the triple f3, f4, f5 (the three smallest roots)",
     "chart" -> "P = (v^2 - D1 v + D2)(v^3 - t1 v^2 + t2 v - t3), unknowns (p, P = p q) (d3qi-maj.wl e56Fmaps)", "tD" -> 8,
     "range" -> rng["E56X"], "rangeWidened" -> rng["E56X"] + {-wid, wid}, "rangeLevels" -> 203 + rng["E56X"], "thetaBound" -> c56X["thetaBound"], "phiBound" -> phiX,
     "validity" -> recRes[c56X["res"]], "validityAtEnds" -> c56X["atEnds"], "thetaProfile" -> c56X["profile"],
     "phiProfile" -> Table[{rg["lo"][[2]], rg["hi"][[2]], supT[ex56["PhiBar"], rg]}, {rg, c56X["regs"]}],
     "rangeS" -> rng["E56S"], "rangeSWidened" -> rng["E56S"] + {-wid, wid}, "rangeSLevels" -> 203 + rng["E56S"], "thetaBoundS" -> c56S["thetaBound"], "phiBoundS" -> phiS,
     "validityS" -> recRes[c56S["res"]], "validityAtEndsS" -> c56S["atEnds"], "thetaProfileS" -> c56S["profile"],
     "thresholdEnds" -> thr56, "largestUpperK" -> kMax56,
     "Theta" -> <|"top" -> ex56["Theta"], "nodes" -> nodeTable[ex56["Theta"]]|>, "PhiBar" -> <|"top" -> ex56["PhiBar"], "nodes" -> nodeTable[ex56["PhiBar"]]|>,
     "ThetaLeading" -> "(3/2) delta + (9/2) delta y + delta^2/(4 y) + O(delta^2 (1 + y)); own rate 1 (the true theta: (3/2) Q5 + (9/2) Q6 lambda + ...)",
     "aux" -> nodeTable[Values[ex56["aux"]]], "auxTop" -> ex56["aux"], "auxMaxX" -> aux56X, "auxMaxS" -> aux56S,
     "language" -> langStr, "parameters" -> <|"rho" -> rho, "nuBar" -> nuBar, "rp" -> 1/100, "rP" -> 1/100, "nCut" -> nCut, "Umax" -> Umax|>,
     "symbols" -> "lambda = Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C; offset = log(y)/t = L - 203",
     "theta" -> "theta = 2 Log(B2 p) - 3 Log P - (3/2) Log W + Log(1 + x) (principal logs), W = B3^2 (1 - 3 al'), x = (-w3/lambda_C - 1) + c'^2 (1 - 2c') K'/lambda; lamEx = lambda e^theta = (c'^2 (1 - 2c') - be')/s'^3 exactly",
     "PhiTerms" -> "f_{2+i} = B1 t1 (s' u_i + c'), u_i the roots of u^3 - u^2 + lamEx; f_a/f_b = (u_a/u_b) e^{L_a - L_b}, L_i = Log(1 + c'/(s' u_i)), |L_i| <= PhiBar <= phiBound; Phi_gamma = sum_i c_i(gamma) L_i vanishes at the collision",
     "rootScales" -> "|v1| > 2|v2| > 4 max|triple root| on the widened ranges: the A2 triple is the three smallest roots (f3, f4, f5); at the critical point the double root is the larger pair of the triple (f3 = f4)",
     "cauchyRadius" -> 1/2, "derivativeBound" -> "on the range: |d^k theta/d(log lambda)^k| <= k! 2^k thetaBound; for L_i the same with phiBound at points whose log-distance to the critical value exceeds 1/2",
     "scripts" -> scriptsRec, "status" -> "CERTIFIED-LOCAL",
     "note" -> "agent d3-quint (lr8d4), d3qi-b.wls. For every t >= 8 and every point of the widened range (all phases of lambda). Inputs: H1-H6 of REPORT.txt section 0. See REPORT.txt."|>, fE56];
   Print["  wrote ", fE45, " (sha256 ", sha[fE45], ")"];
   Print["  wrote ", fE56, " (sha256 ", sha[fE56], ")"];
   Print["  E4&E5 aux maxima (Tier X): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux45X]];
   Print["  E4&E5 aux maxima (Tier S): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux45S]];
   Print["  E5&E6 aux maxima (Tier X): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux56X]];
   Print["  E5&E6 aux maxima (Tier S): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux56S]]]];
summaryExit[];
