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
(* band-a.wls -- agent w5-band (E8 large radius, workflow lr8d5): THE EXACT ALGEBRA of the band [203 + 1/2, 204 + 1/2] of the quintic arm
   (identities of rational functions, exact integer/rational computations; no inequality is decided by floating point).
   A0  inputs (sha256, checked): the corner rows of E5&E6, E6&E7, p7 (LR8/a1 e8-corners.m), the corner one-forms (LR8/a2 e8-corner-integrals.m),
       the group data; lambda_E67 = Q6^3 lambda_E56, e^{ell_E67/3} = Q6 e^{ell_E56/3}; |lambda_C| = y delta^-4; the quintic arm in the variables of
       d3-quint (a, b, c, e) and of d3-a3 (al2, al3 = al2^2 k6, al4 = al2^3 K5, bf = al2^4 Bt), Bt = -Q6^3 lambda (1 + q') B1^3/B2^4.
   A1  f1: the mu-map F1 (mu-form of d3-a3's G-map): P(vB) = al2 vB^4 (F1(mu) - mu); at a fixed point P = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4);
       Pn(y) = y^4 - y^3 + A2 y^2 - A3 y + A4 at v = E1 y with the decompositions A2 = X2/(vB mu^2) + Y, A3 = a3 - eta, A4; A2/k6 - 1 (the bound RA);
       the partial derivatives behind Lmu, Fa and the parameter partials.
   A2  f2: the m-map F2 on Pn: Pn(yB) = A2 yB^3 (F2(m) - m); at a fixed point Pn = (y - yB)(cubic); at y = A2 m z the cubic is
       (A2 m)^3 (z^3 - z^2 + al' z - be'); be' = -lambda Wfac; the partials behind Lm, F2a.
   A3  the triple: the cube-root map identity; c_k^3 = be' for c_k = e^{(ell + i pi (2k+1))/3} Gam; f_k = Q7 Q6 e^{(ell + i pi (2k+1))/3} V^(1/3) (1 + r_k);
       the product of the five roots; the logarithmic forms of P1, P2, E_k.
   A4  the forms: c(gamma) on (f1, .., f5) for the 120 positive roots, from LR8/a2 (p7 one-form) AND from the A4 Levi coweights (two derivations);
       sum 0; the band slope -(c1 + c2)/3 = (c3 + c4 + c5)/3; maxima of |c1|, |c2|, N_s; written to data/band-coefficients.m.
   A5  the matching identities: zeta^3 = 1 - eps' (E5&E6); the A2 top and A3 bottom model maps; the ratio M(u)/(A2 m c_j) (E6&E7).
   A6  elementary inequalities (binomial signs; the monotonicity of the heads om3, om3m, phi3, nlr; the lower bound of |r|; arcsin).
   Every identity has a control (a perturbed formula that must fail).  Locates its folder from First[$ScriptCommandLine]. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-lib.wl"}]];
Print["band-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;
pinned = <|
   "corners" -> {lr8Dir <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "integrals" -> {lr8Dir <> "/a2/e8-corner-integrals.m", "50b7501377020c3383458885ccd3e29f33998bd8246ae508cb342065fb12d8f2"},
   "group" -> {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "d3qi-lib.wl" -> {FileNameJoin[{myDir, "d3qi-lib.wl"}], "5401c42b936bd08dab607b607b13dd9210c50c6679774076e3ba4328fbf839ff"},
   (* the Levi forms: read by d3qi-lib.wl when it is loaded (Rpoly) *)
   "e8-levi-1.m" -> {lrDir <> "/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "e8-levi-2.m" -> {lrDir <> "/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "e8-levi-3.m" -> {lrDir <> "/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "e8-levi-4.m" -> {lrDir <> "/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "e8-levi-5.m" -> {lrDir <> "/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "e8-levi-6.m" -> {lrDir <> "/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "e8-levi-7.m" -> {lrDir <> "/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "e8-levi-8.m" -> {lrDir <> "/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"}|>;

section["A0  inputs and corner data"];
KeyValueMap[Function[{k, v}, Module[{h = sha[v[[1]]]}, Print["  ", k, "  ", h]; chk["A0: input " <> k <> " has its pinned sha256 " <> StringTake[v[[2]], 16] <> "...", h === v[[2]]]]], pinned];
Print["  script sha256 band-a.wls ", sha[First[$ScriptCommandLine]]];
corn = Global`pkgGet[pinned["corners"][[1]]]["corners"];
Module[{c56 = corn["E5&E6"], c67 = corn["E6&E7"], c7 = corn["p7"]},
  chk["A0: corner rows (e8-corners.m): E5&E6 level 203, kappa/kappa_C = 1/(Q4 Q5^2), lambda* = 4/27, A2 on f3 = f4; E6&E7 206, 1/(Q4 Q5^2 Q6^3), -27/256, A3 on f2 = f3; p7 210, 1/(Q4 Q5^2 Q6^3 Q7^4), 256/3125, A4",
   c56["level"] == 203 && c56["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2) && c56["lambdaStar"] == 4/27 && c56["cornerArm"] === "f3 = f4" && c56["model"] === "A2" &&
    c67["level"] == 206 && c67["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2 Qv[6]^3) && c67["lambdaStar"] == -27/256 && c67["cornerArm"] === "f2 = f3" && c67["model"] === "A3" &&
    c7["level"] == 210 && c7["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4) && c7["lambdaStar"] == 256/3125 && c7["model"] === "A4"];
  chk["A0: lambda_E67 = Q6^3 lambda_E56 (kappa_E67/kappa_E56 = Q6^-3), and varpi_E67 - varpi_E56 = 3 alpha6: level 206 - 203 = 3 d6 and phase -587/60 + 289/30 = -3/20 = 3 (-2 marks6/120)",
   zeroQ[c56["kappaOverKappaC"]/c67["kappaOverKappaC"] - Qv[6]^3] && c67["varpi"] - c56["varpi"] == 3 UnitVector[8, 6] &&
    c67["level"] - c56["level"] == 3 dd[[6]] && c67["phaseOverPi"] - c56["phaseOverPi"] == 3 (-2 marks[[6]]/120)];
  ctrl["A0: the scale ratio is not Q6^2", ! zeroQ[c56["kappaOverKappaC"]/c67["kappaOverKappaC"] - Qv[6]^2]];
  chk["A0: hence ell_E67 = ell_E56 - 3 x6 (x6 = <alpha6, X> = t - i pi/20, Q6 = e^{-x6}) and e^{(ell_E67 + i pi (2j+1))/3} = Q6 e^{(ell_E56 + i pi (2j+1))/3} (exact)",
   Simplify[Exp[(le - 3 x6 + I Pi (2 jj + 1))/3] == Exp[-x6] Exp[(le + I Pi (2 jj + 1))/3]] && marks[[6]] == 3 && dd[[6]] == 1];
  chk["A0: |lambda_C| = y delta^-4 in the E5&E6 normalisation (level of C: <omega3, d> = 199 = 203 - (d4 + 2 d5)), |Q4| = delta^2, |Q5| = |Q6| = |Q7| = delta",
   fw[[3]] . dd == 199 && dd[[4]] + 2 dd[[5]] == 4 && dd[[{4, 5, 6, 7}]] == {2, 1, 1, 1}];
  chk["A0: the band levels: 210 = 206 + 4 d7 (p7), so e^{-(210 - L)t} = delta^7 y; 206 = 203 + 3 d6, so e^{-(206 - L)t} = delta^3 y and e^{-(206 - L)t/3} = delta y^(1/3); e^{-(L - 203)t/3} = y^(-1/3)",
   c7["level"] - c67["level"] == 4 dd[[7]] && c7["level"] - c56["level"] == 7 && c67["level"] - c56["level"] == 3]];
(* the quintic arm in the variables of d3-quint and d3-a3 *)
Module[{a = Qv[7] B2/B1^2, k6v = Qv[6] B3 B1/B2^2, k5q = Qv[5] B4 B2/B3^2, btq = Qv[4] w3 B3/B4^2, K5v = Qv[6]^2 Qv[5] B4 B1^2/B2^3, Btv = Qv[4] Qv[5]^2 Qv[6]^3 w3 B1^3/B2^4},
  chk["A0: d3-quint's arm coefficients b = k6 a^2, c = k5 k6^2 a^3, e = bt k5^2 k6^3 a^4 equal d3-a3's al3 = al2^2 k6, al4 = al2^3 K5, bf = al2^4 Bt with K5 = Q6^2 Q5 B4 B1^2/B2^3 = k5 k6^2 and Bt = Q4 Q5^2 Q6^3 w3 B1^3/B2^4 = bt k5^2 k6^3",
   zeroQ[k5q k6v^2 - K5v] && zeroQ[btq k5q^2 k6v^3 - Btv]];
  chk["A0: the arm quintic is B1^5 P(mu/B1) = mu^5 - B1 mu^4 + Q7 B2 mu^3 - Q7^2 Q6 B3 mu^2 + Q7^3 Q6^2 Q5 B4 mu - Q7^4 Q6^3 Q5^2 Q4 w3 (LR8/a2 4.1), with P(v) = v^5 - v^4 + al2 v^3 - al2^2 k6 v^2 + al2^3 K5 v - al2^4 Bt",
   zeroQ[B1^5 ((mm/B1)^5 - (mm/B1)^4 + a (mm/B1)^3 - a^2 k6v (mm/B1)^2 + a^3 K5v (mm/B1) - a^4 Btv) -
      (mm^5 - B1 mm^4 + Qv[7] B2 mm^3 - Qv[7]^2 Qv[6] B3 mm^2 + Qv[7]^3 Qv[6]^2 Qv[5] B4 mm - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] w3)]];
  ctrl["A0: with K5 = Q6 Q5 B4 B1^2/B2^3 the arm identity fails", ! zeroQ[B1^5 ((mm/B1)^5 - (mm/B1)^4 + a (mm/B1)^3 - a^2 k6v (mm/B1)^2 + a^3 (K5v/Qv[6]) (mm/B1) - a^4 Btv) -
      (mm^5 - B1 mm^4 + Qv[7] B2 mm^3 - Qv[7]^2 Qv[6] B3 mm^2 + Qv[7]^3 Qv[6]^2 Qv[5] B4 mm - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] w3)]];
  chk["A0: with lambda = Q4 Q5^2 lambda_C and w3 = -lambda_C (1 + q'): Bt = -Q6^3 lambda (1 + q') B1^3/B2^4",
   zeroQ[(Btv + Qv[6]^3 lam (1 + qp) B1^3/B2^4) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5]^2 lC}]];
  ctrl["A0: with lambda = Q4 Q5 lambda_C the relation fails", ! zeroQ[(Btv + Qv[6]^3 lam (1 + qp) B1^3/B2^4) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5] lC}]]];

section["A1  f1: the mu-map and the deflated quartic Pn"];
Module[{vB = 1 - al2 mu, P, F1, E4, E3, E2, E1, kr, A2v, A3v, A4v, X2v, Yv, a3v, etav, Pn, F1g, solBt},
  P[v_] := v^5 - v^4 + al2 v^3 - al2^2 k6 v^2 + al2^3 K5 v - al2^4 Bt;
  F1 = 1/vB - al2 k6/vB^2 + al2^2 K5/vB^3 - al2^3 Bt/vB^4;
  chk["A1: P(vB) = al2 vB^4 (F1(mu) - mu) identically (vB = 1 - al2 mu): vB is a root of P iff mu is a fixed point of F1", zeroQ[P[vB] - al2 vB^4 (F1 - mu)]];
  ctrl["A1: with the Bt term al2^3 Bt/vB^3 in F1 the identity fails", ! zeroQ[P[vB] - al2 vB^4 ((1/vB - al2 k6/vB^2 + al2^2 K5/vB^3 - al2^3 Bt/vB^3) - mu)]];
  (* the deflation (d3-a3 e67-a A2): E4 = bf/vB, E3 = (al4 - E4)/vB, E2 = (al3 - E3)/vB, E1 = 1 - vB *)
  E4 = al2^4 Bt/vB; E3 = (al2^3 K5 - E4)/vB; E2 = (al2^2 k6 - E3)/vB; E1 = 1 - vB;
  solBt = Solve[F1 == mu, Bt][[1, 1]];                                    (* the fixed-point condition, solved for Bt *)
  chk["A1: at a fixed point, P(v) = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4) identically in v, E1 = 1 - vB = al2 mu, E2 = (al3 - E3)/vB, E3 = (al4 - E4)/vB, E4 = bf/vB",
   zeroQ[(P[v] - (v - vB) (v^4 - E1 v^3 + E2 v^2 - E3 v + E4)) /. solBt]];
  ctrl["A1: with E2 = al3/vB (without -E3/vB) the factorisation fails", ! zeroQ[(P[v] - (v - vB) (v^4 - E1 v^3 + (al2^2 k6/vB) v^2 - E3 v + E4)) /. solBt]];
  X2v = k6 - al2 K5/vB; Yv = al2^2 Bt/(vB^3 mu^2); a3v = K5/(vB mu^3); etav = al2 Bt/(vB^2 mu^3);
  A2v = X2v/(vB mu^2) + Yv; A3v = a3v - etav; A4v = Bt/(vB mu^4);
  chk["A1: E2/E1^2 = A2 = X2/(vB mu^2) + Y, E3/E1^3 = A3 = K5/(vB mu^3) - al2 Bt/(vB^2 mu^3), E4/E1^4 = A4 = Bt/(vB mu^4) (E1 = al2 mu; cancellation-free, d3-a3 e67-a A4)",
   zeroQ[E2/E1^2 - A2v] && zeroQ[E3/E1^3 - A3v] && zeroQ[E4/E1^4 - A4v]];
  ctrl["A1: with Y = al2^2 Bt/(vB^2 mu^2) the A2 decomposition fails", ! zeroQ[E2/E1^2 - (X2v/(vB mu^2) + al2^2 Bt/(vB^2 mu^2))]];
  Pn[y_] := y^4 - y^3 + A2v y^2 - A3v y + A4v;
  chk["A1: at v = E1 y, v^4 - E1 v^3 + E2 v^2 - E3 v + E4 = E1^4 Pn(y)", zeroQ[(E1 y)^4 - E1 (E1 y)^3 + E2 (E1 y)^2 - E3 (E1 y) + E4 - E1^4 Pn[y]]];
  chk["A1: A2/k6 - 1 = [1 - al2 K5/(k6 vB) - vB mu^2]/(vB mu^2) + Y/k6, and 1 - vB mu^2 = (1 - vB) mu^2 + (1 - mu)(1 + mu) (the bound RA)",
   zeroQ[A2v/k6 - 1 - ((1 - al2 K5/(k6 vB) - vB mu^2)/(vB mu^2) + Yv/k6)] && zeroQ[1 - vB mu^2 - ((1 - vB) mu^2 + (1 - mu) (1 + mu))]];
  ctrl["A1: with 1 + vB mu^2 in the numerator the RA identity fails", ! zeroQ[A2v/k6 - 1 - ((1 - al2 K5/(k6 vB) + vB mu^2)/(vB mu^2) + Yv/k6)]];
  (* derivatives: Lmu, Fa, the parameter partials *)
  F1g = 1/(1 - aa mu) - aa kk/(1 - aa mu)^2 + aa^2 kK/(1 - aa mu)^3 - aa^3 bb/(1 - aa mu)^4;
  chk["A1: dF1/dmu = -al2 (-1/vB^2 + 2 al2 k6/vB^3 - 3 al2^2 K5/vB^4 + 4 al2^3 Bt/vB^5) (the majorant Lmu)",
   zeroQ[D[F1g, mu] + aa (-1/(1 - aa mu)^2 + 2 aa kk/(1 - aa mu)^3 - 3 aa^2 kK/(1 - aa mu)^4 + 4 aa^3 bb/(1 - aa mu)^5)]];
  ctrl["A1: the coefficient 4 of the Bt term of dF1/dmu is not 3",
   ! zeroQ[D[F1g, mu] + aa (-1/(1 - aa mu)^2 + 2 aa kk/(1 - aa mu)^3 - 3 aa^2 kK/(1 - aa mu)^4 + 3 aa^3 bb/(1 - aa mu)^5)]];
  chk["A1: dF1/dal2 = mu/vB^2 - k6/vB^2 - 2 al2 k6 mu/vB^3 + 2 al2 K5/vB^3 + 3 al2^2 K5 mu/vB^4 - 3 al2^2 Bt/vB^4 - 4 al2^3 Bt mu/vB^5 (the majorant Fa)",
   zeroQ[D[F1g, aa] - (mu/(1 - aa mu)^2 - kk/(1 - aa mu)^2 - 2 aa kk mu/(1 - aa mu)^3 + 2 aa kK/(1 - aa mu)^3 + 3 aa^2 kK mu/(1 - aa mu)^4 -
       3 aa^2 bb/(1 - aa mu)^4 - 4 aa^3 bb mu/(1 - aa mu)^5)]];
  chk["A1: dF1/dk6 = -al2/vB^2, dF1/dK5 = al2^2/vB^3, dF1/dBt = -al2^3/vB^4 (F1 is affine in k6, K5, Bt)",
   zeroQ[D[F1g, kk] + aa/(1 - aa mu)^2] && zeroQ[D[F1g, kK] - aa^2/(1 - aa mu)^3] && zeroQ[D[F1g, bb] + aa^3/(1 - aa mu)^4] && zeroQ[D[F1g, {bb, 2}]]];
  (* the partials of the parameters in the base unknowns *)
  chk["A1: the base partials: d(B2/B1^2) = (1/B1^2, -2 B2/B1^3), d(B3 B1/B2^2) = (B1/B2^2, B3/B2^2, -2 B3 B1/B2^3), d(B4 B1^2/B2^3) = (B1^2/B2^3, 2 B4 B1/B2^3, -3 B4 B1^2/B2^4)",
   zeroQ[D[B2/B1^2, B2] - 1/B1^2] && zeroQ[D[B2/B1^2, B1] + 2 B2/B1^3] && zeroQ[D[B3 B1/B2^2, B3] - B1/B2^2] && zeroQ[D[B3 B1/B2^2, B1] - B3/B2^2] &&
    zeroQ[D[B3 B1/B2^2, B2] + 2 B3 B1/B2^3] && zeroQ[D[B4 B1^2/B2^3, B4] - B1^2/B2^3] && zeroQ[D[B4 B1^2/B2^3, B1] - 2 B4 B1/B2^3] && zeroQ[D[B4 B1^2/B2^3, B2] + 3 B4 B1^2/B2^4]]];

section["A2  f2: the m-map on Pn and the cubic of the triple"];
Module[{yB = 1 - A2 m, Pn, F2, sol, cub, alP, beP, F2g},
  Pn[y_] := y^4 - y^3 + A2 y^2 - A3 y + A4;
  F2 = 1/yB - (A3/A2)/yB^2 + (A4/A2)/yB^3;
  chk["A2: Pn(yB) = A2 yB^3 (F2(m) - m) identically (yB = 1 - A2 m, s3 = A3/A2, s4 = A4/A2): yB is a root of Pn iff m is a fixed point of F2", zeroQ[Pn[yB] - A2 yB^3 (F2 - m)]];
  ctrl["A2: with s4/yB^2 in F2 the identity fails", ! zeroQ[Pn[yB] - A2 yB^3 ((1/yB - (A3/A2)/yB^2 + (A4/A2)/yB^2) - m)]];
  sol = Solve[F2 == m, A4][[1, 1]];
  cub[y_] := y^3 - (1 - yB) y^2 + (A2 - yB (1 - yB)) y - A4/yB;
  chk["A2: at a fixed point, Pn(y) = (y - yB)(y^3 - (1 - yB) y^2 + (A2 - yB (1 - yB)) y - A4/yB) identically in y", zeroQ[(Pn[y] - (y - yB) cub[y]) /. sol]];
  ctrl["A2: with the coefficient A2 + yB (1 - yB) the factorisation fails", ! zeroQ[(Pn[y] - (y - yB) (cub[y] + 2 yB (1 - yB) y)) /. sol]];
  alP = (A3/A2 - (A4/A2)/yB)/(A2 yB m^2); beP = (A4/A2)/(A2^2 yB m^3);
  chk["A2: at a fixed point, cub(A2 m z) = (A2 m)^3 (z^3 - z^2 + al' z - be') with al' = (s3 - s4/yB)/(A2 yB m^2), be' = s4/(A2^2 yB m^3) (1 - yB = A2 m)",
   zeroQ[(cub[A2 m z] - (A2 m)^3 (z^3 - z^2 + alP z - beP)) /. sol]];
  ctrl["A2: with be' = s4/(A2^2 yB m^2) the cubic identity fails", ! zeroQ[(cub[A2 m z] - (A2 m)^3 (z^3 - z^2 + alP z - (A4/A2)/(A2^2 yB m^2))) /. sol]];
  (* be' = -lambda Wfac in the base variables *)
  Module[{vB = 1 - al2 mu, k6v = Qv[6] B3 B1/B2^2, Btv, A4v, A2r, Wfac},
   Btv = -Qv[6]^3 lam (1 + qp) B1^3/B2^4; A4v = Btv/(vB mu^4); A2r = k6v rA;          (* rA := A2/k6 *)
   Wfac = (1 + qp) B2^2/(B3^3 rA^3 vB mu^4 yBs m^3);
   chk["A2: be' = s4/(A2^2 yB m^3) = A4/(A2^3 yB m^3) = -lambda Wfac, Wfac = (1 + q') B2^2/(B3^3 (A2/k6)^3 vB mu^4 yB m^3) (A4 = Bt/(vB mu^4), Bt = -Q6^3 lambda (1 + q') B1^3/B2^4)",
    zeroQ[A4v/(A2r^3 yBs m^3) + lam Wfac]];
   ctrl["A2: with B2^3 in Wfac the identity fails", ! zeroQ[A4v/(A2r^3 yBs m^3) + lam (1 + qp) B2^3/(B3^3 rA^3 vB mu^4 yBs m^3)]]];
  F2g = 1/(1 - A2 m) - s3/(1 - A2 m)^2 + s4/(1 - A2 m)^3;
  chk["A2: dF2/dm = -A2 (-1/yB^2 + 2 s3/yB^3 - 3 s4/yB^4) (Lm); dF2/dA2 = -m (-1/yB^2 + 2 s3/yB^3 - 3 s4/yB^4) (F2a); dF2/ds3 = -1/yB^2, dF2/ds4 = 1/yB^3",
   zeroQ[D[F2g, m] + A2 (-1/(1 - A2 m)^2 + 2 s3/(1 - A2 m)^3 - 3 s4/(1 - A2 m)^4)] && zeroQ[D[F2g, A2] + m (-1/(1 - A2 m)^2 + 2 s3/(1 - A2 m)^3 - 3 s4/(1 - A2 m)^4)] &&
    zeroQ[D[F2g, s3] + 1/(1 - A2 m)^2] && zeroQ[D[F2g, s4] - 1/(1 - A2 m)^3]];
  ctrl["A2: the coefficient 3 of the s4 term of dF2/dm is not 2", ! zeroQ[D[F2g, m] + A2 (-1/(1 - A2 m)^2 + 2 s3/(1 - A2 m)^3 - 2 s4/(1 - A2 m)^4)]]];

section["A3  the triple: the cube-root map, the branch, the primitives"];
Module[{zv = cc (1 + rr1), gg = 1/cc, hh = alq/cc^2},
  chk["A3: c^3 [(1 + r)^3 - 1 - g (1 + r)^2 + h (1 + r)] = z^3 - z^2 + al' z - be' for z = c (1 + r), g = 1/c, h = al'/c^2, be' = c^3",
   zeroQ[cc^3 ((1 + rr1)^3 - 1 - gg (1 + rr1)^2 + hh (1 + rr1)) - (zv^3 - zv^2 + alq zv - cc^3)]];
  ctrl["A3: with h = al'/c the identity fails", ! zeroQ[cc^3 ((1 + rr1)^3 - 1 - gg (1 + rr1)^2 + (alq/cc) (1 + rr1)) - (zv^3 - zv^2 + alq zv - cc^3)]];
  chk["A3: d/dr of w(r) = g (1 + r)^2 - h (1 + r) is 2 g (1 + r) - h (the Lipschitz majorant of T); |1 - omega|^2 = 3 (omega = e^{2 pi i/3})",
   zeroQ[D[gg (1 + rr1)^2 - hh (1 + rr1), rr1] - (2 gg (1 + rr1) - hh)] && Simplify[ComplexExpand[(1 - Exp[2 Pi I/3]) (1 - Exp[-2 Pi I/3])]] == 3]];
Module[{k6v = Qv[6] B3 B1/B2^2, al2v = Qv[7] B2/B1^2, Gam, rel, ck, Wfac, fk},
  (* symbols: EE (EE^3 = -lambda: EE = e^{(ell + i pi (2k+1))/3}), VV (VV^3 = V = (1 + q')/(B2 vB mu yB)), rA = A2/k6 *)
  Gam = (B2/(B3 rA mu m)) VV;
  rel = {EE^3 -> -lam, VV^3 -> (1 + qp)/(B2 vBs mu yBs)};
  Wfac = (1 + qp) B2^2/(B3^3 rA^3 vBs mu^4 yBs m^3);
  ck = EE Gam;
  chk["A3: c_k := e^{(ell + i pi (2k+1))/3} Gam, Gam = [B2/(B3 (A2/k6) mu m)] V^(1/3), V = (1 + q')/(B2 vB mu yB): c_k^3 = -lambda Wfac = be'",
   zeroQ[(Expand[ck^3] /. rel) + lam Wfac]];
  ctrl["A3: with Gam = [B2/(B3 (A2/k6) mu^2 m)] V^(1/3) the branch identity fails", ! zeroQ[(Expand[(EE (B2/(B3 rA mu^2 m)) VV)^3] /. rel) + lam Wfac]];
  fk = B1 (al2v mu) (k6v rA m) ck (1 + rk);                                  (* f = B1 v, v = E1 y, E1 = al2 mu, y = A2 m z, z = c_k (1 + r_k), A2 = k6 rA *)
  chk["A3: f_k = B1 E1 A2 m c_k (1 + r_k) = Q7 Q6 e^{(ell + i pi (2k+1))/3} V^(1/3) (1 + r_k)", zeroQ[fk - Qv[7] Qv[6] EE VV (1 + rk)]];
  ctrl["A3: with E1 = al2 (without mu) the triple-root formula fails", ! zeroQ[B1 al2v (k6v rA m) ck (1 + rk) - Qv[7] Qv[6] EE VV (1 + rk)]];
  chk["A3: f2 = B1 E1 yB = Q7 (B2/B1) mu yB, so log f2 = log Q7 + P2 with P2 = Log B2 - Log B1 + Log mu + Log yB; f1 = B1 vB, P1 = Log B1 + Log vB",
   zeroQ[B1 (al2v mu) yBs - Qv[7] (B2/B1) mu yBs]];
  chk["A3: the product of the five roots f1 f2 f3 f4 f5 = B1^5 (al2^4 Bt) = Q4 Q5^2 Q6^3 Q7^4 w3 = -Q6^3 Q7^4 lambda (1 + q') (Vieta; so sum_i dlog f_i = dell + dLog(1 + q'): the slopes sum to 1)",
   zeroQ[(B1^5 al2v^4 (Qv[4] Qv[5]^2 Qv[6]^3 w3 B1^3/B2^4) + Qv[6]^3 Qv[7]^4 lam (1 + qp)) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5]^2 lC}]];
  chk["A3: the cube roots: prod_k z_k = be' = c^3 for the three roots z_k = c omega^k (1 + r_k) of z^3 - z^2 + al' z - be' (Vieta), so prod_k (1 + r_k) = 1",
   Simplify[Product[Exp[2 Pi I k/3], {k, 0, 2}] == 1]];
  chk["A3: log f_k = const_k + ell/3 + E_k, E_k = (1/3)(Log V - Log V^0) + Log(1 + r_k), from f_k = Q7 Q6 e^{(ell + i pi (2k+1))/3} V^(1/3)(1 + r_k) (symbolic, positive reals)",
   Simplify[Log[Qv[7] Qv[6] Exp[ell/3] V^(1/3) (1 + rk)] == Log[Qv[7] Qv[6]] + ell/3 + (1/3) Log[V] + Log[1 + rk], Qv[7] > 0 && Qv[6] > 0 && V > 0 && rk > -1 && Element[ell, Reals]]]];

section["A4  the forms: the per-root coefficients of the quintic-arm part over the 120 positive roots"];
Module[{cA4, pos, roots, pair, cofA2rep, cofLevi, CA4, CA4inv, ok1, ok2, slopeOK, c1s, c2s, Nss, tab, tropSlopes},
  (* the file's formula is in the symbols aa, bb, cc, dd; dd is a GLOBAL of d3qi-lib.wl (the vector d), so the file is read inside a Block and the
     symbols are renamed to g7, g6, g5, g4 = <gamma, alpha7>, .., <gamma, alpha4> before dd can evaluate *)
  cA4 = Block[{aa, bb, cc, dd}, (Global`pkgGet[pinned["integrals"][[1]]]["A4"]["coeffs"]) /. {aa -> g7, bb -> g6, cc -> g5, dd -> g4}];
  Print["  LR8/a2 A4 one-form coefficients (g7, g6, g5, g4) = (<g,a7>, <g,a6>, <g,a5>, <g,a4>): ", cA4];
  chk["A4: LR8/a2's p7 one-form (e8-corner-integrals.m) is sum_i c_i dlog v_i with c = ((4a+3b+2c+d)/5, (-a+3b+2c+d)/5, (-a-2b+2c+d)/5, (-a-2b-3c+d)/5, -(a+2b+3c+4d)/5)",
   cA4 === {(4 g7 + 3 g6 + 2 g5 + g4)/5, (-g7 + 3 g6 + 2 g5 + g4)/5, (-g7 - 2 g6 + 2 g5 + g4)/5, (-g7 - 2 g6 - 3 g5 + g4)/5, (-g7 - 2 g6 - 3 g5 - 4 g4)/5}];
  ctrl["A4: read WITHOUT the Block (the clash with the global dd = d), the formula is corrupted (its entries are not scalar): the renaming is needed",
   ! AllTrue[(Global`pkgGet[pinned["integrals"][[1]]]["A4"]["coeffs"]) /. {aa -> g7, bb -> g6, cc -> g5}, FreeQ[#, List] &]];
  pos = Select[Tuples[Range[0, #] & /@ marks], (Total[#] > 0 && # . Cart . # == 2) &];
  roots = Join[pos, -pos];
  chk["A4: E8 has 120 positive roots (240 roots); the highest root is the marks (2,4,6,5,4,3,2,3)", Length[pos] == 120 && MemberQ[pos, marks]];
  pair[g_] := Cart . g;                                                       (* <gamma, alpha_k> *)
  cofA2rep[g_] := cA4 /. {g7 -> pair[g][[7]], g6 -> pair[g][[6]], g5 -> pair[g][[5]], g4 -> pair[g][[4]]};
  (* independent derivation: the Levi (A4 on {4,5,6,7}) fundamental coweights; dlog(f1/f2) = d<a7>, dlog(f2/f3) = d<a6>, dlog(f3/f4) = d<a5>, dlog(f4/f5) = d<a4> *)
  CA4 = Cart[[{4, 5, 6, 7}, {4, 5, 6, 7}]]; CA4inv = Inverse[CA4];
  cofLevi[g_] := Module[{p = pair[g][[{4, 5, 6, 7}]], A},
    A = CA4inv . p;                                                           (* A_k = <gamma, varpi^L_k>, k = 4, 5, 6, 7 *)
    {A[[4]], A[[3]] - A[[4]], A[[2]] - A[[3]], A[[1]] - A[[2]], -A[[1]]}];
  ok1 = AllTrue[roots, (cofA2rep[#] == cofLevi[#] && Total[cofA2rep[#]] == 0) &];
  chk["A4: for all 240 roots the coefficients of LR8/a2 equal those of the A4 Levi coweights (A_k = <gamma, varpi^L_k>, c = (A7, A6 - A7, A5 - A6, A4 - A5, -A4)), and sum to 0", ok1];
  ctrl["A4: with the Levi coweights of the chain read in the wrong order (varpi^L_k <-> varpi^L_{11-k}) the derivations disagree",
   ! AllTrue[roots, cofA2rep[#] == Module[{p = pair[#][[{4, 5, 6, 7}]], A}, A = Reverse[CA4inv . p]; {A[[4]], A[[3]] - A[[4]], A[[2]] - A[[3]], A[[1]] - A[[2]], -A[[1]]}] &]];
  chk["A4: alpha7 -> dlog(f1/f2), alpha6 -> dlog(f2/f3), alpha5 -> dlog(f3/f4), alpha4 -> dlog(f4/f5) (the arm part of a simple root of the arm)",
   cofLevi[UnitVector[8, 7]] == {1, -1, 0, 0, 0} && cofLevi[UnitVector[8, 6]] == {0, 1, -1, 0, 0} && cofLevi[UnitVector[8, 5]] == {0, 0, 1, -1, 0} &&
    cofLevi[UnitVector[8, 4]] == {0, 0, 0, 1, -1}];
  (* tropical slopes in the band (203 < L < 206): f1, f2 slope 0; f3, f4, f5 slope 1/3 (the root scales of the band) *)
  tropSlopes = {0, 0, 1/3, 1/3, 1/3};
  slopeOK = AllTrue[roots, Module[{c = cofA2rep[#]}, c . tropSlopes == -(c[[1]] + c[[2]])/3 == (c[[3]] + c[[4]] + c[[5]])/3] &];
  chk["A4: the tropical slope of the quintic-arm part in the band is s_band(gamma) = (c3 + c4 + c5)/3 = -(c1 + c2)/3 = -A6(gamma)/3 for every root", slopeOK &&
    AllTrue[roots, Module[{c = cofA2rep[#], p = pair[#][[{4, 5, 6, 7}]]}, -(c[[1]] + c[[2]])/3 == -((CA4inv . p)[[3]])/3] &]];
  (* the slopes on both sides: above 203 the E5&E6 top (A2 top Puiseux order 1/3 for the triple), below 206 the E6&E7 bottom (A3: bottom orders 1/3 small, 1 big:
     the big root v1 = f2 has slope 0), f1 slope 0 (deflated root of rate 210 - L); the slopes sum to 1 (the product relation of A3) *)
  chk["A4: the slope vector (0, 0, 1/3, 1/3, 1/3) is the tropical one on both sides of the band: E5&E6 Puiseux (bottom, top) = (1/2, 1/3), E6&E7 = (1/3, 1/4) (corner table: top order 1/3 of the A2 triple at 203, bottom order 1/3 of the three small A3 roots at 206), and the slopes sum to 1",
   corn["E5&E6"]["Puiseux"] === "(1/2,1/3)" && corn["E6&E7"]["Puiseux"] === "(1/3,1/4)" && Total[tropSlopes] == 1];
  ctrl["A4: a wrong slope vector (f2 of slope 1/3, i.e. the levels 206 < L < 210) gives a different slope for some root",
   ! AllTrue[roots, Module[{c = cofA2rep[#]}, c . {0, 1/4, 1/4, 1/4, 1/4} == -(c[[1]] + c[[2]])/3] &]];
  c1s = Abs[cofA2rep[#][[1]]] & /@ roots; c2s = Abs[cofA2rep[#][[2]]] & /@ roots; Nss = Total[Abs[cofA2rep[#][[3 ;; 5]]]] & /@ roots;
  Print["  over the 240 roots: max |c1| = ", Max[c1s], ", max |c2| = ", Max[c2s], ", max N_s = |c3| + |c4| + |c5| = ", Max[Nss], ";  distribution of N_s: ", Sort[Tally[Nss]]];
  Print["  distinct (|c1|, |c2|, N_s) triples: ", Length[Union[Transpose[{c1s, c2s, Nss}]]]];
  chk["A4: the maxima over the 240 roots are exact rationals with denominator 5: max |c1|, max |c2|, max N_s", AllTrue[{Max[c1s], Max[c2s], Max[Nss]}, Head[#] === Rational || Head[#] === Integer &]];
  tab = Table[{r, cofA2rep[r], -(cofA2rep[r][[1]] + cofA2rep[r][[2]])/3}, {r, pos}];
  Global`pkgExport[FileNameJoin[{myDir, "data", "band-coefficients.m"}], <|"c1Max" -> Max[c1s], "c2Max" -> Max[c2s], "NsMax" -> Max[Nss],
     "triples" -> Union[Transpose[{c1s, c2s, Nss}]],
     "coefficients" -> "c(gamma) on (f1, .., f5) = ((4a+3b+2c+d)/5, (-a+3b+2c+d)/5, (-a-2b+2c+d)/5, (-a-2b-3c+d)/5, -(a+2b+3c+4d)/5), (a,b,c,d) = (<g,a7>, <g,a6>, <g,a5>, <g,a4>) (LR8/a2 Lemma A4 (e)); band slope -(c1 + c2)/3",
     "table" -> tab, "note" -> "agent w5-band, band-a.wls: per positive root gamma (root coordinates, project labelling) {gamma, c(gamma), s_band(gamma)}; the negative roots have -c and -s"|>];
  Print["  wrote data/band-coefficients.m (sha256 ", sha[FileNameJoin[{myDir, "data", "band-coefficients.m"}]], ")"]];

section["A5  the matching identities"];
Module[{lamExv},
  lamExv = (cpr^2 (1 - 2 cpr) - bep)/spr^3;
  chk["A5 (E5&E6): if ct^3 = -lamEx and lamEx = (c'^2 (1 - 2c') - be')/s'^3 (d3-quint's A2 reduction), then (s' ct)^3 = be' - c'^2 (1 - 2c') = be' (1 - eps'), eps' := c'^2 (1 - 2c')/be'",
   zeroQ[spr^3 (-lamExv) - bep (1 - cpr^2 (1 - 2 cpr)/bep)]];
  chk["A5 (E5&E6): with e^theta = lamEx/lambda, be' = -lambda Wfac and Gam^3 = Wfac, zeta := s' e^{theta/3}/Gam satisfies zeta^3 = 1 - eps' (so s' ct_k = zeta c_k for ct_k = e^{(ell + theta + i pi(2k+1))/3})",
   zeroQ[(spr^3 (lamExv/lam)/Wf) - (1 - cpr^2 (1 - 2 cpr)/bep) /. bep -> -lam Wf]];
  ctrl["A5 (E5&E6): with lamEx = (c'^2 (1 + 2c') - be')/s'^3 the zeta identity fails", ! zeroQ[(spr^3 (((cpr^2 (1 + 2 cpr) - bep)/spr^3)/lam)/Wf) - (1 - cpr^2 (1 - 2 cpr)/bep) /. bep -> -lam Wf]];
  chk["A5 (E5&E6): for y = s' u + c' and u = ct (1 + ru), s' ct = c_k (1 - eps')^(1/3): y/c_k = (1 - eps')^(1/3) (1 + ru) + c'/c_k",
   zeroQ[(spr ct (1 + ru) + cpr)/ck - (z13 (1 + ru) + cpr/ck) /. ct -> ck z13/spr]];
  chk["A5 (A2 top model): u^3 - u^2 + lamEx = 0 iff u = ct (1 - 1/u)^(-1/3)-type: u^3 (1 - 1/u) = -lamEx = ct^3 (u != 0)", zeroQ[(uu^3 - uu^2 + lamE) - (uu^3 (1 - 1/uu) + lamE)]];
  chk["A5 (A3 bottom model): u^4 - u^3 - lam = 0 iff u^3 = -lam/(1 - u) (small roots: u = m (1 - u)^(-1/3), m^3 = -lam) iff u = 1 + lam/u^3 (big root)",
   zeroQ[(uu^4 - uu^3 - lamE) - (-(1 - uu) (uu^3 + lamE/(1 - uu)))] && zeroQ[(uu^4 - uu^3 - lamE) - uu^3 (uu - (1 + lamE/uu^3))]];
  ctrl["A5 (A3 bottom model): u = 1 - lam/u^3 is not the big-root equation", ! zeroQ[(uu^4 - uu^3 - lamE) - uu^3 (uu - (1 - lamE/uu^3))]];
  chk["A5 (E6&E7): M(u) = S (u + c1)/(1 + c2 u) = S u (1 + c1/u)/(1 + c2 u)", zeroQ[Sv (uu + c1v)/(1 + c2v uu) - Sv uu (1 + c1v/uu)/(1 + c2v uu)]];
  Module[{k6v = Qv[6] B3 B1/B2^2, mj, ratio},
   mj = Qv[6] EE eth3 (1 + rup);                                              (* u_{j+2} = m_j (1 + ru'), m_j = Q6 e^{(ell + i pi (2j+1))/3} e^{theta_E67/3} *)
   ratio = (Sv mj (1 + c1u)/(1 + c2u))/((k6v rA) m EE (B2/(B3 rA mu m)) VV);    (* M(u_{j+2})/(A2 m c_j), A2 = k6 rA *)
   chk["A5 (E6&E7): M(u_{j+2})/(A2 m c_j) = S e^{theta_E67/3} (B2 mu/B1) V^(-1/3) (1 + ru')(1 + c1/u)/(1 + c2 u) (exactly)",
    zeroQ[ratio - Sv eth3 (B2 mu/B1) (1/VV) (1 + rup) (1 + c1u)/(1 + c2u)]];
   ctrl["A5 (E6&E7): the ratio is not S e^{theta/3} (B1 mu/B2) V^(-1/3) (..)", ! zeroQ[ratio - Sv eth3 (B1 mu/B2) (1/VV) (1 + rup) (1 + c1u)/(1 + c2u)]]]];

section["A6  elementary inequalities used by the majorants and the new heads"];
Module[{b13, bm13, bm13s, f1, f2, f3, xs},
  b13 = Table[Binomial[1/3, k], {k, 1, 60}]; bm13 = Table[Binomial[-1/3, k] (-1)^k, {k, 1, 60}];
  chk["A6: (-1)^(k-1) binom(1/3, k) >= 0 (k = 1..60; in general the factors (1/3 - j) < 0 for j >= 1), so |(1 + w)^(1/3) - 1| <= 1 - (1 - |w|)^(1/3) = om3(|w|);"
     <> " binom(-1/3, k) (-1)^k > 0, so |(1 + w)^(-1/3) - 1| <= (1 - |w|)^(-1/3) - 1 = om3m(|w|)", AllTrue[Range[60], (-1)^(# - 1) b13[[#]] >= 0 &] && AllTrue[bm13, # > 0 &]];
  ctrl["A6: the coefficients of (1 + z)^(1/3) are not all positive", ! AllTrue[b13, # > 0 &]];
  chk["A6: the heads are non-decreasing: om3'(x) = (1/3)(1 - x)^(-2/3), om3m'(x) = (1/3)(1 - x)^(-4/3), om3'' = (2/9)(1 - x)^(-5/3) >= 0 with om3(0) = 0 (so phi3 = om3/x is non-decreasing),"
     <> " -log(1 - x)/x = sum_k x^(k-1)/k (positive coefficients: nlr non-decreasing)",
   Simplify[D[1 - (1 - x)^(1/3), x] - (1/3) (1 - x)^(-2/3), 0 < x < 1] === 0 && Simplify[D[(1 - x)^(-1/3) - 1, x] - (1/3) (1 - x)^(-4/3), 0 < x < 1] === 0 &&
    Simplify[D[1 - (1 - x)^(1/3), {x, 2}] - (2/9) (1 - x)^(-5/3), 0 < x < 1] === 0 &&
    Normal[Series[-Log[1 - x]/x, {x, 0, 12}]] === Sum[x^(k - 1)/k, {k, 1, 13}]];
  chk["A6: phi3 = om3(x)/x is non-decreasing: d/dx (om3(x)/x) = (x om3'(x) - om3(x))/x^2 and x om3' - om3 has derivative x om3'' >= 0 and value 0 at 0",
   Simplify[D[x (1/3) (1 - x)^(-2/3) - (1 - (1 - x)^(1/3)), x] - x (2/9) (1 - x)^(-5/3), 0 < x < 1] === 0];
  f3 = 1 - (1 - x)^(1/3) - x/3;
  chk["A6: 1 - (1 - x)^(1/3) - x/3 <= x^2/(9 (1 - x)^2) (second-derivative bound: (2/9)(1 - x)^(-5/3) <= (2/9)(1 + 2x)(1 - x)^(-4) as (1 - x)^(7/3) <= 1 <= 1 + 2x; values and slopes 0 at 0;"
     <> " used for the certified LOWER bound |r| >= |w|/3 - |w|^2/(9 (1 - |w|)^2))",
   Simplify[D[f3, {x, 2}] - (2/9) (1 - x)^(-5/3), 0 < x < 1] === 0 && (f3 /. x -> 0) == 0 && (D[f3, x] /. x -> 0) == 0 &&
    Simplify[D[x^2/(9 (1 - x)^2), {x, 2}] - (2/9) (1 + 2 x)/(1 - x)^4, 0 < x < 1] === 0 && Simplify[(1 - x)^(7/3) <= 1, 0 < x < 1] === True];
  chk["A6: arcsin x <= x/(1 - x) on [0, 1) (so |Arg(1 + z)| <= phiF(|z|)): (arcsin)' = 1/sqrt((1 - x)(1 + x)) <= 1/(1 - x) <= 1/(1 - x)^2 = (x/(1 - x))', since (1 - x)(1 + x) - (1 - x)^2 = 2x(1 - x) >= 0",
   Simplify[D[ArcSin[x], x] - 1/Sqrt[1 - x^2], 0 < x < 1] === 0 && Simplify[D[x/(1 - x), x] - 1/(1 - x)^2] === 0 &&
    Simplify[(1 - x) (1 + x) - (1 - x)^2 - 2 x (1 - x)] === 0];
  xs = {1/1000, 1/10, 1/3, 1/2, 9/10};
  chk["A6 (numerical sample, 30 digits): om3 <= x/(3(1 - x)), om3m <= x/(3(1 - x)), the second-order bound, arcsin x <= x/(1 - x), and |(1 + w)^(1/3) - 1| <= om3(|w|) at w = -x, x i",
   AllTrue[xs, (N[1 - (1 - #)^(1/3), 30] <= N[#/(3 (1 - #)), 30] && N[(1 - #)^(-1/3) - 1, 30] <= N[#/(3 (1 - #)), 30] &&
       N[1 - (1 - #)^(1/3) - #/3, 30] <= N[#^2/(9 (1 - #)^2), 30] && N[ArcSin[#], 30] <= N[#/(1 - #), 30] &&
       N[Abs[(1 - #)^(1/3) - 1], 30] <= N[1 - (1 - #)^(1/3), 30] && N[Abs[(1 + I #)^(1/3) - 1], 30] <= N[1 - (1 - #)^(1/3), 30]) &]];
  ctrl["A6: the bound 1 - (1 - x)^(1/3) <= x/3 is false at x = 1/2", N[1 - (1/2)^(1/3), 30] > N[1/6, 30]]];

summaryExit[];
