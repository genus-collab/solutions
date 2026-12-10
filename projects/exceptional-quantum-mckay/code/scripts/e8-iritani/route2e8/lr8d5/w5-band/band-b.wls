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
(* band-b.wls -- agent w5-band (E8 large radius, workflow lr8d5): THE CERTIFIED TAIL BOUND OF THE TRUE QUINTIC ARM ON THE BAND
   [203 + 1/2, 204 + 1/2] (certified on [203 + 7/16, 204 + 9/16]), for ALL t >= tD = 8 and all phases of lambda.
   EXACT RATIONAL ARITHMETIC ONLY (the box evaluator supB of d3qi-lib.wl, byte copy of LR8D4/d3-quint, with the heads of band-lang.wl; floating point
   only in printing).  Majorants: band-maj.wl (derivations REPORT.txt section 2); identities behind them: band-a.wls.
   B0  pins of every input (sha256), helpers (enclosures, the evaluator, the new heads, the Cauchy margin, e^{1/6}, e^{1/2}).
   B1  the band: every condition on every piece (width 1/64) of [7/16, 25/16] (offsets from 203), all t >= 8: base/node (the upper-sheet point), the
       mu-map (f1), the m-map (f2), the cube-root map (the triple), the root scales, the normalised comparison constants; structural facts for the
       comparison fibre (U = 0, Bt = 0).
   B2  the constants C1, C2, C3, K(gamma); the profile.
   B3  the matching at the lower end with E5&E6's Tier S chart (levels [203 + 7/16, 203 + 17/32]).
   B4  the matching at the upper end with E6&E7's Tier S chart (levels [204 + 1/16, 204 + 9/16]).
   B5  the maximal band of the method (information) and the band-end controls.
   B6  controls: rate terms dropped; majorant terms dropped (refuted by certified lower bounds of the true quantities at points); every rate raised by
       1/3; wrong root labels; the matching moved past the charts' ranges.
   Writes data/band.m (argument "nowrite" suppresses it); its "status" is CERTIFIED only if the run ends ALL CHECKS PASSED. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3qi-maj.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "band-lang.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "band-maj.wl"}]];
writeOut = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nowrite");
Print["band-b.wls  ", DateString[], "   write = ", writeOut];
d4Dir = projDir <> "/work/route2e8/lr8d4";
pinned = <|
   "d3qi-lib.wl (byte copy of LR8D4/d3-quint)" -> {FileNameJoin[{myDir, "d3qi-lib.wl"}], "5401c42b936bd08dab607b607b13dd9210c50c6679774076e3ba4328fbf839ff"},
   "d3qi-maj.wl (byte copy of LR8D4/d3-quint)" -> {FileNameJoin[{myDir, "d3qi-maj.wl"}], "32156f76c1230c7400642582f1fd6a5e3e268daa5d9f1263c33420d46063cce4"},
   "e8-levi-1.m" -> {lrDir <> "/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "e8-levi-2.m" -> {lrDir <> "/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "e8-levi-3.m" -> {lrDir <> "/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "e8-levi-4.m" -> {lrDir <> "/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "e8-levi-5.m" -> {lrDir <> "/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "e8-levi-6.m" -> {lrDir <> "/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "e8-levi-7.m" -> {lrDir <> "/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "e8-levi-8.m" -> {lrDir <> "/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   "e8-group-data.m" -> {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "local-E6E7.m (d3-a3)" -> {d4Dir <> "/d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "local-E5E6.m (d3-quint)" -> {d4Dir <> "/d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "d8asm-a.m (d3-asm)" -> {d4Dir <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   "band-coefficients.m (band-a)" -> {FileNameJoin[{myDir, "data", "band-coefficients.m"}], "90e2068517323f01a3f4f105bf4e364e41b6e56f1a6671ba8242ee66cbdf875d"}|>;
myCode = {"band-lang.wl", "band-maj.wl", "band-a.wls", "band-b.wls"};
codeHashes = Association[# -> sha[FileNameJoin[{myDir, #}]] & /@ myCode];
rmuB = 1/100; rmB = 1/10; rrB = 1/5;
bx = bandExprs[rmuB, rmB, rrB];
regsBand = regOff @@@ Partition[Range[bandOffW[[1]], bandOffW[[2]], 1/64], 2, 1];
supW[e_] := supMaxRegions[e, regsBand];

(* ================================================================================================================ *)
section["B0  pins and helpers"];
KeyValueMap[Function[{k, v}, Module[{h = sha[v[[1]]]}, chk["B0: input " <> k <> " has its pinned sha256 " <> StringTake[v[[2]], 16] <> "...", h === v[[2]]]]], pinned];
Print["  frozen code (sha256): ", Normal[codeHashes]];
chk["B0: exponential enclosures: expLo(u) <= expUp(u), relative width <= 1e-20, at u = -64, -9/2, 1/6, 1/2, 4, 400",
  AllTrue[{-64, -9/2, 1/6, 1/2, 4, 400}, (expLo[#] <= expUp[#] && (expUp[#] - expLo[#]) <= 10^-20 expUp[#]) &]];
ctrl["B0: 1830/10^5 >= e^{-4} is refuted by the enclosure", 1830/10^5 < expLo[-4]];
chk["B0: the Cauchy margin: for t >= 8 a disc of radius 1/2 in log lambda changes the level by at most 1/(2t) <= 1/16; the certified (widened) band is [7/16, 25/16] in offsets (levels [203 + 7/16, 204 + 9/16])",
  1/(2*8) <= wid && bandOffW == {7/16, 25/16} && bandOff == {1/2, 3/2} && Length[regsBand] == 72];
chk["B0: the evaluator on a known case: sup over s in [1/2, 3/2], t >= 8 of y^(-1/3) + delta y^(1/3) is e^{-4/3} + e^{-4} (to the outward rounding)",
  Module[{v = supB[yy^(-1/3) + dl yy^(1/3), regOff[1/2, 3/2]]}, v >= expLo[-4/3] + expLo[-4] && v <= (expUp[-4/3] + expUp[-4]) (1 + 10^-20)]];
ctrl["B0: the evaluator rejects a monomial that increases with t on the region (y^(1/3) alone on s in [1/2, 3/2])", supT[yy^(1/3), regOff[1/2, 3/2]] === $Failed];
e16 = expUp[1/6]; e12 = expUp[1/2];
chk["B0: e^{1/6} <= " <> sci[e16] <> " and e^{1/2} <= " <> sci[e12] <> " (on a disc of radius 1/2 in log lambda: y^(-1/3), delta y^(1/3) change by at most e^{1/6}; delta^7 y, delta^3 y by e^{1/2})",
  expLo[1/6] <= e16 && e16 - expLo[1/6] < 10^-20 && expLo[1/2] <= e12 && e12 - expLo[1/2] < 10^-20];
Module[{xs = {0, 1/1000, 1/7, 1/2, 9/10}, ok},
  ok = AllTrue[xs, Function[x, Module[{r = regOff[1/2, 1/2], u3 = supB[om3[x], regOff[1/2, 1/2]], u3m = supB[om3m[x], regOff[1/2, 1/2]], p3 = supB[phi3[x], regOff[1/2, 1/2]],
        nl = supB[nlr[x], regOff[1/2, 1/2]], t3, t3m, tp3, tnl},
       t3 = N[1 - (1 - x)^(1/3), 40]; t3m = N[(1 - x)^(-1/3) - 1, 40]; tp3 = If[x == 0, 1/3, N[(1 - (1 - x)^(1/3))/x, 40]]; tnl = If[x == 0, 1, N[-Log[1 - x]/x, 40]];
       u3 >= t3 && u3 - t3 < 10^-25 && u3m >= t3m && u3m - t3m < 10^-25 && p3 >= tp3 && p3 - tp3 < 10^-24 && nl >= tnl && nl - tnl < 10^-20]]];
  chk["B0: the heads om3, om3m, phi3, nlr of band-lang.wl return upper bounds within 1e-20 of the true values at x = 0, 1/1000, 1/7, 1/2, 9/10 (40-digit check of the outward rounding)", ok]];
ctrl["B0: a head whose argument leaves its domain fails (om3m(1), nlr(1), om3(11/10))",
  supT[om3m[1], regOff[1/2, 1/2]] === $Failed && supT[nlr[1], regOff[1/2, 1/2]] === $Failed && supT[om3[11/10], regOff[1/2, 1/2]] === $Failed];

(* ================================================================================================================ *)
section["B1  the band: validity on the certified band, all t >= 8 (" <> ToString[Length[regsBand]] <> " pieces of width 1/64)"];
bnR = bandNormRho[bx, bandOffW];
bnW = bandNormRate[bx, bandOffW];
chk["B1: the normalisations by rho (E_k, P1, P2: every term of the comparison bounds admissible on [7/16, 25/16]) and by the own rates (P1 by delta^7 y, P2 by delta^3 y) exist as monotone expressions",
  bnR =!= $Failed && bnW =!= $Failed];
condsBand = Join[bandConds[bx], bandNormConds[bnR], bandRateConds[bnW]];
resBand = evalRegions[condsBand, regsBand];
printRegionRes[resBand];
chk["B1: on every piece of [7/16, 25/16] (levels [203 + 7/16, 204 + 9/16]), for all t >= 8 and all phases: the base/node map is a self-map and contraction of D (unique fibre point, |q'| <= q),"
   <> " the mu-map of f1 (rmu = 1/100), the m-map of f2 (rm = 1/10) and the cube-root map of the triple (rr = 1/5) are self-maps and contractions, the root scales separate f1 > f2 > triple,"
   <> " |V - 1| <= 1/2, and the normalised constants KE, W1r, W2r (by rho), W1 (by delta^7 y), W2 (by delta^3 y) are finite", AllTrue[resBand[[All, 4]], TrueQ]];
(* the fibre point is d3-node's upper-sheet point: N2(b) applies for |lambda_C| >= 2, and the D-point has |w3| >= |lambda_C| - nuBar >= e^{-t/2}/4 *)
chk["B1: on the certified band |lambda_C| = y delta^-4 = e^{(4 + s) t} >= e^{(4 + 7/16) 8} > 2 + nuBar for all t >= 8 (non-decreasing in t), so the node root of D has |w3| >= |lambda_C| - nuBar > 2 > e^{-t/2}/4:"
   <> " by d3-node N2(b) it is THE upper root, with base data in P_{1/100} (N1): the band describes the upper-sheet point of every LR8D4 chart (d3-asm 2.3)", expLo[(4 + 7/16) 8] > 2 + nuBar];
(* closure (A2): for every admissible split set the quintic arm of B_p1 = [S_4, S_5] is covered by Tier S charts and the band *)
Module[{d8 = Global`pkgGet[pinned["d8asm-a.m (d3-asm)"][[1]]], w4, w5, e56us, e67us, Sa = Lp + bandOff[[1]], Sb = Lp + bandOff[[2]]},
  w4 = d8["windows"]["S4"]["S"]; w5 = d8["windows"]["S5"]["fixed"];
  e56us = 203 + d8["ranges"]["E5E6S"]["us"]; e67us = 206 + d8["ranges"]["E6E7S"]["us"];
  Print["  windows (d8asm-a.m, Tier S): S_4 in ", w4, ", S_5 in ", w5, "; E5&E6 Tier S usable levels ", e56us, ", E6&E7 ", e67us, "; band [S_a, S_b] = ", {Sa, Sb}];
  chk["B1: closure (A2) for EVERY admissible split set (windows of d8asm-a.m): S_4 in (203, 203 + 17/32], S_5 in [204 + 1/16, 206); on B_p1 = [S_4, S_5] the quintic arm is read in E5&E6's Tier S chart on [S_4, max(S_4, S_a)]"
     <> " (usable to 203 + 17/32 >= S_a), in the band on [max(S_4, S_a), min(S_5, S_b)] (inside [203.5, 204.5], where the density bounds hold), in E6&E7's Tier S chart on [min(S_5, S_b), S_5] (usable from 204 + 1/16 to 207 + 7/16)",
   w4[[1]] == 203 && w4[[3]] && ! w4[[4]] && w4[[2]] == 203 + 17/32 && w5[[1]] == 204 + 1/16 && ! w5[[3]] && w5[[2]] == 206 && w5[[4]] &&
    e56us[[1]] <= w4[[1]] && Sa <= e56us[[2]] && w4[[2]] <= e56us[[2]] && Sa <= Sb && w4[[1]] < Sb &&
    e67us[[1]] <= w5[[1]] && e67us[[1]] <= Sb && w5[[2]] <= e67us[[2]] && w5[[1]] > Sa];
  ctrl["B1: closure (A2) would fail with a band ending below E6&E7's usable start (S_b = 204): then [S_b, 204 + 1/16) is covered by no Tier S chart", ! (e67us[[1]] <= 204)]];
(* structural: the comparison fibre (U = 0: base B^0; Bt = 0: mu^0, vB^0; s4 = 0, eta = 0: m^0, yB^0) exists with the same bounds *)
Module[{uu, okM, okL, okPmu, okPm, tgb = bx["tag"]},
  okM = AllTrue[Range[7], Module[{ex = Expand[ndDef["b4/M" <> ToString[#]] /. nd["b4/Ue"] -> uu]}, PolynomialQ[ex, {uu, dl}] && AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &]] &];
  okL = AllTrue[Range[7], Module[{ex = Expand[ndDef["b4/LB" <> ToString[#]] /. nd["b4/Ue"] -> uu]}, PolynomialQ[ex, {uu, dl}] && AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &]] &];
  chk["B1: the base majorants M_j and LB_j are polynomials in Ue and delta with positive coefficients: at U = 0 they are smaller, so the base B^0 of U = 0 exists in the polydisc with |B^0_j - 1| <= e_j and the same Lipschitz bounds",
   okM && okL];
  ctrl["B1: the positivity test is not vacuous: M_1 - Ue is rejected, and M_1 depends on Ue",
   Module[{ex = Expand[(ndDef["b4/M1"] - nd["b4/Ue"]) /. nd["b4/Ue"] -> uu], ex1 = Expand[ndDef["b4/M1"] /. nd["b4/Ue"] -> uu]}, ! AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &] && ! FreeQ[ex1, uu]]];
  (* the mu-map and m-map majorants: Bt enters only through KBtn, s4 only through S4n, eta through S3b, each with positive coefficients *)
  (* positivity of a polynomial in uu whose coefficients are products of nodes (>= 0), monomials (> 0) and rationals: no negative NUMBER may occur
     anywhere in the expanded expression (the nodes and monomials are non-negative by the language) *)
  posPoly[e_] := PolynomialQ[e, uu] && FreeQ[e, _?(NumericQ[#] && Negative[#] &)] && Exponent[e, uu] >= 1;
  okPmu = Module[{kb = nd[tgb <> "KBtn"]}, posPoly[Expand[ndDef[tgb <> "Pmu"] /. kb -> uu]] && posPoly[Expand[ndDef[tgb <> "Lmu"] /. kb -> uu]]];
  okPm = Module[{s4 = nd[tgb <> "S4n"], s3b = nd[tgb <> "S3b"]},
    posPoly[Expand[ndDef[tgb <> "Pm"] /. {s4 -> uu, s3b -> uu}]] && Exponent[Expand[ndDef[tgb <> "Pm"] /. {s4 -> uu, s3b -> uu}], uu] == 1 &&
     posPoly[Expand[ndDef[tgb <> "Lm"] /. {s4 -> uu, s3b -> uu}]]];
  chk["B1: the mu-map majorants Pmu, Lmu are polynomials in KBtn (>= |Bt|/(delta^3 y)) with non-negative coefficients, and Pm (affine), Lm are polynomials in S4n, S3b with"
     <> " non-negative coefficients: at Bt = 0 (and B = B^0) the mu-map and the m-map are self-maps and contractions with the same bounds, so mu^0, vB^0 = 1 - al2^0 mu^0, m^0,"
     <> " yB^0 = 1 - A2^0 m^0 exist (the comparison constants P1^0, P2^0, V^0)", okPmu && okPm];
  ctrl["B1: the positivity test of the deflation majorants is not vacuous: Pmu - KBtn (a negative coefficient) is rejected",
   ! posPoly[Expand[(ndDef[tgb <> "Pmu"] - nd[tgb <> "KBtn"]) /. nd[tgb <> "KBtn"] -> uu]]]];

(* ================================================================================================================ *)
section["B2  the constants (maxima over the 72 pieces)"];
coefData = Global`pkgGet[pinned["band-coefficients.m (band-a)"][[1]]];
mx = Association[# -> supW[bx[#]] & /@ {"R0", "rB", "rho", "G0", "H1", "Hs", "Zf", "zB", "zB2", "rk1", "Lr", "Pmu", "Lmu", "dvF", "RA", "Pm", "Lm", "dyF", "Ibe", "Ube",
     "dV", "ratio2", "ratio3", "KA2u", "iA2n", "S4n"}];
mx = Join[mx, Association[# -> supW[bnR[#]] & /@ {"KE", "DVn", "W1r", "W2r"}], Association[# -> supW[bnW[#]] & /@ {"W1", "W2"}]];
Do[Print["  sup ", k, " = ", sci[mx[k]]], {k, Keys[mx]}];
C1 = rUp[2 e12 mx["W1"]]; C2 = rUp[2 e12 mx["W2"]]; C3 = rUp[2 e16 mx["KE"]];
KFof[{c1_, c2_, ns_}] := rUp[c1 mx["W1r"] + c2 mx["W2r"] + ns mx["KE"]];
KFroots = Max[KFof /@ coefData["triples"]]; Kroots = rUp[2 e16 KFroots];
Print["  C1 = 2 e^{1/2} sup W1 = ", sci[C1], "   |dlog f1/dlog lambda| <= C1 e^{-(210 - L) t}"];
Print["  C2 = 2 e^{1/2} sup W2 = ", sci[C2], "   |dlog f2/dlog lambda| <= C2 e^{-(206 - L) t}"];
Print["  C3 = 2 e^{1/6} sup KE = ", sci[C3], "   |dlog f_k/dlog lambda - 1/3| <= C3 (e^{-(L-203)t/3} + e^{-(206-L)t/3}), k = 3, 4, 5"];
Print["  K(gamma) = 2 e^{1/6} (|c1| W1r + |c2| W2r + N_s KE); over the 240 roots (max |c1| = ", coefData["c1Max"], ", max |c2| = ", coefData["c2Max"], ", max N_s = ", coefData["NsMax"],
  "): K = ", sci[Kroots], ";  primitive constant (|c1| W1r + |c2| W2r + N_s KE) <= ", sci[KFroots]];
chk["B2: the constants are finite positive exact rationals: C1 = " <> sci[C1] <> ", C2 = " <> sci[C2] <> ", C3 = " <> sci[C3] <> ", K = " <> sci[Kroots] <> " (all t >= 8, all phases)",
  AllTrue[{C1, C2, C3, Kroots, KFroots}, (Head[#] === Rational || Head[#] === Integer) && # > 0 &]];
chk["B2: the bounds are sharp to leading order: sup W1 <= 21/20 and sup W2 <= 21/20 (the dominant terms |al2^4 Bt| and |A2 s4| of |vB - vB^0| and |yB - yB^0|), sup R0 <= 3/5",
  mx["W1"] <= 21/20 && mx["W2"] <= 21/20 && mx["R0"] <= 3/5];
chk["B2: the three sector discs are disjoint with margin and each sector root lies within the angle arcsin(rB) <= rB/(1 - rB) <= 1/4 of its centre: 2 rB < sqrt 3 (rB <= " <> sci[mx["rB"]] <> ")",
  4 mx["rB"]^2 < 3 && mx["rB"]/(1 - mx["rB"]) <= 1/4];
profileKeys = {"sLo", "sHi", "KE", "W1", "W2", "R0", "rho", "rB", "zB", "Pm", "W2r"};
profile = Table[{rg["lo"][[2]], rg["hi"][[2]], supT[bnR["KE"], rg], supT[bnW["W1"], rg], supT[bnW["W2"], rg], supT[bx["R0"], rg], supT[bx["rho"], rg], supT[bx["rB"], rg],
    supT[bx["zB"], rg], supT[bx["Pm"], rg], supT[bnR["W2r"], rg]}, {rg, regsBand}];
Print["  profile (s range; KE, W1, W2, R0, rho, rB, zB, Pm, W2r) at selected pieces:"];
Do[Print["    [", N[p[[1]], 6], ", ", N[p[[2]], 6], "]  ", StringRiffle[sci /@ p[[3 ;;]], "  "]], {p, profile[[{1, 2, 4, 8, 16, 32, 48, 64, 71, 72}]]}];

(* ================================================================================================================ *)
section["B3  matching at the lower end with E5&E6's Tier S chart (levels [203 + 7/16, 203 + 17/32])"];
d8a = Global`pkgGet[pinned["d8asm-a.m (d3-asm)"][[1]]];
regsLo = regOff @@@ Partition[Range[loOv[[1]], loOv[[2]], 1/64], 2, 1];
chk["B3: the lower overlap [7/16, 17/32] lies in E5&E6's Tier S pointwise range " <> ToString[d8a["ranges"]["E5E6S"]["pt"], InputForm] <> " and ends at its usable end " <>
   ToString[d8a["ranges"]["E5E6S"]["us"][[2]], InputForm] <> " (d8asm-a.m); it lies in the certified band", d8a["ranges"]["E5E6S"]["pt"][[1]] <= loOv[[1]] && loOv[[2]] <= d8a["ranges"]["E5E6S"]["pt"][[2]] &&
   loOv[[2]] == d8a["ranges"]["E5E6S"]["us"][[2]] && bandOffW[[1]] <= loOv[[1]] && Length[regsLo] == 6];
ex56 = e56Exprs[1/100, 1/100];
cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3];
ml = matchLoExprs[bx, ex56];
res56 = evalRegions[Join[cond56S, matchLoConds[ml]], regsLo];
printRegionRes[res56];
dqrBmax = supMaxRegions[ml["dqrB"], regsLo]; dqMax = supMaxRegions[ml["dq"], regsLo]; euMax = supMaxRegions[ml["eu"], regsLo]; AjMax = supMaxRegions[ml["Aj"], regsLo];
theta56Max = supMaxRegions[ex56["Theta"], regsLo];
chk["B3: on every piece of the lower overlap, for all t >= 8: E5&E6's Tier S chart holds (re-evaluated from the byte copies), its cubic factor is the band's (root scales of both charts),"
   <> " zeta = (1 - eps')^(1/3) (Aj <= " <> sci[AjMax] <> " < pi/3), the A2-model top root u_k = ct_k (1 + ru), |ru| <= eu <= " <> sci[euMax] <> ", and |y(t_k)/c_k - 1| <= dq <= " <> sci[dqMax] <>
   ", dq + rB <= " <> sci[dqrBmax] <> " < sqrt 3: the E5&E6 root with top label t_k is the band root of sector k", AllTrue[res56[[All, 4]], TrueQ]];

(* ================================================================================================================ *)
section["B4  matching at the upper end with E6&E7's Tier S chart (levels [204 + 1/16, 204 + 9/16])"];
p67 = Global`pkgGet[pinned["local-E6E7.m (d3-a3)"][[1]]];
pc = <|"thB" -> p67["thetaBoundS"], "Sm1" -> p67["validityS"]["S-1"]["max"], "X1" -> p67["validityS"]["X1"]["max"], "X2" -> p67["validityS"]["X2"]["max"]|>;
pc["expTh"] = expUp[pc["thB"]]; pc["eTh3m1"] = rUp[expUp[pc["thB"]/3] - 1];
Print["  E6&E7 Tier S constants (t-independent maxima over o in [-2, 3/2], t >= 8): |theta| <= ", sci[pc["thB"]], ", |S - 1| <= ", sci[pc["Sm1"]], ", X1 <= ", sci[pc["X1"]], ", X2 <= ", sci[pc["X2"]]];
chk["B4: local-E6E7.m is CERTIFIED-LOCAL with tD = 8, Tier S pointwise range {-2, 3/2} (o = L - 206); the constants are exact non-negative rationals, thetaBoundS <= 1/3, X1, X2 <= 1/2",
  p67["status"] === "CERTIFIED-LOCAL" && p67["tD"] == 8 && p67["rangeS"]["pointwise"] == {-2, 3/2} &&
   AllTrue[{pc["thB"], pc["Sm1"], pc["X1"], pc["X2"]}, (Head[#] === Rational || Head[#] === Integer) && # >= 0 &] && pc["thB"] <= 1/3 && pc["X1"] <= 1/2 && pc["X2"] <= 1/2];
regsHi = regOff @@@ Partition[Range[hiOv[[1]], hiOv[[2]], 1/64], 2, 1];
chk["B4: the upper overlap [17/16, 25/16] (E6&E7 offsets o = s - 3 in [-31/16, -23/16]) lies in E6&E7's Tier S pointwise range and starts at its usable start " <>
   ToString[d8a["ranges"]["E6E7S"]["us"][[1]], InputForm] <> " (d8asm-a.m)", hiOv - 3 == {-31/16, -23/16} && p67["rangeS"]["pointwise"][[1]] <= hiOv[[1]] - 3 && hiOv[[2]] - 3 <= p67["rangeS"]["pointwise"][[2]] &&
   hiOv[[1]] - 3 == d8a["ranges"]["E6E7S"]["us"][[1]] && hiOv[[2]] <= bandOffW[[2]]];
mh = matchHiExprs[bx, pc];
resHi = evalRegions[matchHiConds[mh], regsHi];
printRegionRes[resHi];
dhirBmax = supMaxRegions[mh["dhirB"], regsHi]; dhiMax = supMaxRegions[mh["dhi"], regsHi]; lamHiMax = supMaxRegions[mh["lamB"], regsHi];
Mlo = rDown[(1 - pc["Sm1"]) (1 - (11/10) lamHiMax) (1 - pc["X1"])/(1 + pc["X2"])];
tripHi = supMaxRegions[dl yy^(1/3) bx["KA2u"] (1 + bx["m1"]) cbrtU[bx["Ube"]] (1 + bx["rB"]), regsHi];
chk["B4: on every piece of the upper overlap, for all t >= 8: |lam_E67| <= " <> sci[lamHiMax] <> " <= 1/64, the A3 bottom labels u_{j+2} = m_j (1 + ru') (contraction), and |M(u_{j+2})/(A2 m c_j) - 1| <= dhi <= " <>
   sci[dhiMax] <> ", dhi + rB <= " <> sci[dhirBmax] <> " < sqrt 3: the E6&E7 root with bottom label v_{j+2} is the band root of sector j", AllTrue[resHi[[All, 4]], TrueQ]];
chk["B4: the E6&E7 big model root u_1 (|u_1 - 1| <= (11/10)|lam|) gives |M(u_1)| >= " <> sci[Mlo] <> " > " <> sci[tripHi] <> " >= |A2 m z_k| (every triple root of Pn): v1 of E6&E7 = yB, i.e. f2",
  Mlo > tripHi];

(* ================================================================================================================ *)
section["B5  the maximal band of the method (information) and the band-end controls"];
condsPt = bandConds[bx];
scanTo[dir_] := Module[{s = If[dir > 0, bandOffW[[2]], bandOffW[[1]]], ok = True, r, why = {}},
   While[ok && 0 <= s <= 3,
    r = evalConds[condsPt, If[dir > 0, regOff[s, s + 1/64], regOff[s - 1/64, s]]];
    ok = condsOK[r];
    If[ok, s = s + dir/64, why = failing[r]]];
   {s, why}];
{sHiW, whyHi} = scanTo[1]; {sLoW, whyLo} = scanTo[-1];
Print["  maximal band of the pointwise conditions (steps of 1/64, parameters rmu = 1/100, rm = 1/10, rr = 1/5): offsets [", sLoW, ", ", sHiW, "] = levels [", N[203 + sLoW, 8], ", ", N[203 + sHiW, 8], "]"];
Print["  failing above: ", whyHi]; Print["  failing below: ", whyLo];
chk["B5: the certified band [7/16, 25/16] lies inside the maximal band of the method", sLoW <= bandOffW[[1]] && sHiW >= bandOffW[[2]]];
Module[{rUpX = evalConds[condsPt, regOff[sHiW, sHiW + 1/64]], rDnX = evalConds[condsPt, regOff[sLoW - 1/64, sLoW]]},
  ctrl["B5: BAND END MOVED PAST the maximal certified upper end (offset " <> ToString[sHiW, InputForm] <> ", level " <> ToString[N[203 + sHiW, 7]] <> ") by 1/64 makes a condition fail: " <> ToString[failing[rUpX]],
   ! condsOK[rUpX]];
  ctrl["B5: BAND END MOVED PAST the maximal certified lower end (offset " <> ToString[sLoW, InputForm] <> ", level " <> ToString[N[203 + sLoW, 7]] <> ") by 1/64 makes a condition fail: " <> ToString[failing[rDnX]],
   ! condsOK[rDnX]]];
(* the rate-normalised constants on the maximal band (information): normalisations rebuilt for that band *)
Module[{bnM = bandNormRho[bx, {sLoW, sHiW}, "max/"], bwM = bandNormRate[bx, {sLoW, sHiW}, "max/"], regsM},
  regsM = regOff @@@ Partition[Range[sLoW, sHiW, 1/64], 2, 1];
  If[bnM =!= $Failed && bwM =!= $Failed,
   Print["  (information) on the maximal band: sup KE = ", sci[supMaxRegions[bnM["KE"], regsM]], ", sup W1 = ", sci[supMaxRegions[bwM["W1"], regsM]], ", sup W2 = ", sci[supMaxRegions[bwM["W2"], regsM]]],
   Print["  (information) a normalisation is not admissible on the maximal band: ", {bnM === $Failed, bwM === $Failed}]]];

(* ================================================================================================================ *)
section["B6  controls: rates, dropped majorant terms, raised rates, wrong labels, ranges"];
(* (a) the rate function with a term dropped *)
ctrl["B6: RATE WITH THE TERM e^{-(206-L)t/3} DROPPED: the al'-part of |h|, delta y^(1/3) H1, normalised by e^{-(L-203)t/3} = y^(-1/3) alone (delta y^(2/3) H1) is not bounded uniformly in t on the top piece [3/2, 25/16]",
  supT[dl yy^(2/3) bx["H1"], regOff[3/2, 25/16]] === $Failed];
ctrl["B6: RATE WITH THE TERM e^{-(L-203)t/3} DROPPED: the g-part y^(-1/3) G0 normalised by e^{-(206-L)t/3} = delta y^(1/3) alone (delta^-1 y^(-2/3) G0) is not bounded uniformly in t on the band",
  supT[dl^(-1) yy^(-2/3) bx["G0"], regOff @@ bandOffW] === $Failed];
(* (b) every rate raised by 1/3: the normalisations by e^{-t/3} rho, e^{-t/3} delta^7 y, e^{-t/3} delta^3 y are not uniformly bounded.  The test is the
   evaluator's own rule (a monomial delta^a y^b is admissible on [s0, s1] iff a - b s >= 0 at both ends; monoValid); the library's monoSup aborts on a
   pure negative delta-power instead of refusing, so the rule is applied to the exponents directly *)
ctrl["B6: EVERY RATE RAISED BY 1/3 (exponent rule of the evaluator): the g-part y^(-1/3) of |w| divided by either term of e^{-t/3} rho = delta^(1/3) y^(-1/3) + delta^(4/3) y^(1/3)"
   <> " is not admissible on the band (delta^(-1/3), delta^(-4/3) y^(-2/3)), and the Bt-term of |P1 - P1^0| (delta^7 y) and the s4-term of |P2 - P2^0| (delta^3 y) are not admissible after division by delta^(22/3) y, delta^(10/3) y",
  ! monoValid[{-1/3, 0}, bandOffW] && ! monoValid[{-4/3, -2/3}, bandOffW] && mtlBadKeys[bx["mtl"]["DP1"], {22/3, 1}, bandOffW] =!= {} &&
   mtlBadKeys[bx["mtl"]["DP2"], {10/3, 1}, bandOffW] =!= {} && mtlBadKeys[bx["mtl"]["DP1"], {7, 1}, bandOffW] === {} && mtlBadKeys[bx["mtl"]["DP2"], {3, 1}, bandOffW] === {}];
(* (c) certified lower bounds of the true quantities at points (t0, s0): every node evaluated on the one-point region {t >= t0, s = s0} is an upper bound
   at t0; lower bounds are built from them with outward (downward) rounding *)
ptReg[t0_, s0_] := <|"tD" -> t0, "lo" -> {"off", s0}, "hi" -> {"off", s0}|>;
pointData[t0_, s0_] := Module[{rg = ptReg[t0, s0], U},
   U[e_] := supB[e, rg];
   <|"t0" -> t0, "s0" -> s0, "dLo" -> expLo[-t0], "dUp" -> expUp[-t0], "yLo" -> expLo[s0 t0], "yUp" -> expUp[s0 t0], "U" -> U,
     "eB1" -> U[eB1], "eB2" -> U[eB2], "eB3" -> U[eB3], "q" -> U[qN], "mu1" -> U[bx["mu1"]], "dvF" -> U[bx["dvF"]], "dv" -> U[bx["dv"]], "m1" -> U[bx["m1"]],
     "dyF" -> U[bx["dyF"]], "dy" -> U[bx["dy"]], "KA2u" -> U[bx["KA2u"]], "iA2n" -> U[bx["iA2n"]], "S3a" -> U[bx["S3a"]], "S3b" -> U[bx["S3b"]], "S4n" -> U[bx["S4n"]],
     "G0" -> U[bx["G0"]], "H1" -> U[bx["H1"]], "Hs" -> U[bx["Hs"]], "Ube" -> U[bx["Ube"]], "zB" -> U[bx["zB2"]], "rB" -> U[bx["rB"]], "Lmu" -> U[bx["Lmu"]], "Lm" -> U[bx["Lm"]],
     "Kan" -> U[bx["Kan"]], "K6n" -> U[bx["K6n"]], "KK5n" -> U[bx["KK5n"]], "Fa" -> U[bx["Fa"]], "F2a" -> U[bx["F2a"]], "idv" -> U[bx["idv"]], "idy" -> U[bx["idy"]], "rho" -> U[bx["rho"]]|>];
mtlAt[m_, pd_] := pd["U"][mtlExpr[m]];
lowerParts[pd_] := Module[{al2Lo, BtLo, A2Up, s4Lo, s3Up, alLo, hLo, gLo, gUp, hUp},
   al2Lo = rDown[pd["dLo"] (1 - pd["eB2"])/(1 + pd["eB1"])^2];                                     (* |al2| = |Q7| |B2|/|B1|^2 *)
   BtLo = rDown[pd["dLo"]^3 pd["yLo"] (1 - pd["q"]) (1 - pd["eB1"])^3/(1 + pd["eB2"])^4];             (* |Bt| >= delta^3 y (1 - q)(1 - eB1)^3/(1 + eB2)^4 *)
   A2Up = rUp[pd["dUp"] pd["KA2u"]];
   s4Lo = rDown[BtLo/((1 + pd["dvF"]) (1 + pd["mu1"])^4 A2Up)];                                       (* |s4| = |A4|/|A2|, |A4| = |Bt|/(|vB||mu|^4) *)
   s3Up = rUp[pd["dUp"]^2 pd["S3a"] + pd["dUp"]^3 pd["yUp"] pd["S3b"]];
   alLo = rDown[(s4Lo/(1 + pd["dyF"]) - s3Up)/(A2Up (1 + pd["dyF"]) (1 + pd["m1"])^2)];             (* |al'| >= (|s4|/|yB| - |s3|)/(|A2| |yB| |m|^2) *)
   hLo = rDown[alLo/cbrtUp[(pd["yUp"] pd["Ube"])^2]];                                                (* |h| = |al'|/|be'|^(2/3) *)
   gLo = rDown[1/cbrtUp[pd["yUp"] pd["Ube"]]];                                                        (* |g| = |be'|^(-1/3) *)
   gUp = rUp[pd["G0"]/cbrtLo[pd["yLo"]]];
   hUp = rUp[pd["Hs"]/cbrtLo[pd["yLo"]] + pd["dUp"] cbrtUp[pd["yUp"]] pd["H1"]];
   <|"al2Lo" -> al2Lo, "BtLo" -> BtLo, "A2Up" -> A2Up, "s4Lo" -> s4Lo, "s3Up" -> s3Up, "alLo" -> alLo, "hLo" -> hLo, "gLo" -> gLo, "gUp" -> gUp, "hUp" -> hUp|>];
rLoOf[w_, zB_] := rDown[w/3 - zB^2/(9 (1 - zB)^2)];                                                 (* |r| >= |w|/3 - |w|^2/(9 (1 - |w|)^2), |w| <= zB (band-a A6) *)
(* (c1) the al' (h) term dropped: at (64, 25/16) *)
Module[{pd = pointData[64, 25/16], lp, wLo, rLo, ubd},
  lp = lowerParts[pd];
  wLo = rDown[lp["hLo"] (1 - pd["rB"]) - lp["gUp"] (1 + pd["rB"])^2];
  rLo = rLoOf[wLo, pd["zB"]];
  ubd = supB[om3[lp["gUp"] (1 + pd["rB"])^2], ptReg[64, 25/16]];
  Print["  (64, 25/16): |h| >= ", sci[lp["hLo"]], ", |g| <= ", sci[lp["gUp"]], ", certified |r_k| >= ", sci[rLo], " > ", sci[ubd], " = the bound with the al'-term dropped"];
  ctrl["B6: MAJORANT TERM DROPPED (the al' term of the cubic, rate (206 - L)/3): at t = 64, level 204 + 9/16 the certified lower bound of |r_k| exceeds om3(|g|(1 + rB)^2)", rLo > ubd]];
(* (c2) the g term dropped: at (8, 1) *)
Module[{pd = pointData[8, 1], lp, wLo, rLo, ubd},
  lp = lowerParts[pd];
  wLo = rDown[lp["gLo"] (1 - pd["rB"])^2 - lp["hUp"] (1 + pd["rB"])];
  rLo = rLoOf[wLo, pd["zB"]];
  ubd = supB[om3[lp["hUp"] (1 + pd["rB"])], ptReg[8, 1]];
  Print["  (8, 1): |g| >= ", sci[lp["gLo"]], ", |h| <= ", sci[lp["hUp"]], ", certified |r_k| >= ", sci[rLo], " > ", sci[ubd], " = the bound with the g-term dropped"];
  ctrl["B6: MAJORANT TERM DROPPED (the g term of the cubic, rate (L - 203)/3): at t = 8, level 204 the certified lower bound of |r_k| exceeds om3(|h|(1 + rB))", rLo > ubd]];
(* lower bounds of |P1 - P1^0| and |P2 - P2^0|.  For a, b in {|z - 1| <= e}: Log a - Log b = Log(1 + w), w = (a - b)/b, |a - b|/(1 + e) <= |w| <= |a - b|/(1 - e),
   and |Log(1 + w)| >= 2|w| + log(1 - |w|) >= |w| (1 - |w|) for |w| <= 1/2 (series; -log(1 - x) <= x + x^2 on [0, 1/2]); upper: |Log a - Log b| <= |a - b|/(1 - e) *)
logLower[dLo_, dUp_, e_] := Module[{wLo = rDown[dLo/(1 + e)], wUp = rUp[dUp/(1 - e)]}, If[! (wUp <= 1/2), Print["logLower: |w| not <= 1/2"]; Abort[]]; rDown[wLo (1 - wUp)]];
P1lower[pd_] := Module[{lp = lowerParts[pd], Dal2U, Dk6U, DK5U, DB6U, DvBU, dFLo, dmuLo, dvBLo},
   Dal2U = mtlAt[bx["mtl"]["Dal2"], pd]; Dk6U = mtlAt[bx["mtl"]["Dk6"], pd]; DK5U = mtlAt[bx["mtl"]["DK5"], pd]; DB6U = mtlAt[DBm[[6]], pd]; DvBU = mtlAt[bx["mtl"]["DvB"], pd];
   dFLo = rDown[lp["al2Lo"]^3 lp["BtLo"]/(1 + pd["dv"])^4 - (pd["Fa"] Dal2U + pd["dUp"] pd["Kan"] pd["idv"]^2 Dk6U + pd["dUp"]^2 pd["Kan"]^2 pd["idv"]^3 DK5U)];
   dmuLo = rDown[dFLo/(1 + pd["Lmu"])];                                                              (* |mu - mu^0| >= |F1(mu^0; p) - F1(mu^0; p^0)|/(1 + Lmu) *)
   dvBLo = rDown[lp["al2Lo"] dmuLo - Dal2U (1 + pd["mu1"])];                                          (* |al2 mu - al2^0 mu^0| *)
   rDown[logLower[dvBLo, DvBU, pd["dvF"]] - DB6U/(1 - pd["eB1"])]];
DP2noS4[] := Module[{m = bx["mtl"], DF2n, Dmn, DyBn},
   DF2n = mtlAdd[mtlScale[m["DA2"], 0, 0, bx["F2a"]], mtlScale[m["Ds3"], 0, 0, bx["idy"]^2]];
   Dmn = mtlScale[DF2n, 0, 0, inv1m[bx["Lm"]]];
   DyBn = mtlAdd[mtlScale[m["DA2"], 0, 0, 1 + bx["m1"]], mtlScale[Dmn, 1, 0, bx["KA2u"]]];
   mtlAdd[mtlScale[DBm[[5]], 0, 0, inv1m[eB2]], mtlScale[DBm[[6]], 0, 0, inv1m[eB1]], mtlScale[m["Dmu"], 0, 0, bx["imu"]], mtlScale[DyBn, 0, 0, bx["idyF"]]]];
P2lower[pd_] := Module[{lp = lowerParts[pd], m = bx["mtl"], DA2U, Ds3U, DyBU, dF2Lo, dmLo, A2Lo, dyBLo, rest},
   DA2U = mtlAt[m["DA2"], pd]; Ds3U = mtlAt[m["Ds3"], pd]; DyBU = mtlAt[m["DyB"], pd];
   dF2Lo = rDown[lp["s4Lo"]/(1 + pd["dy"])^3 - (pd["F2a"] DA2U + pd["idy"]^2 Ds3U)];
   dmLo = rDown[dF2Lo/(1 + pd["Lm"])];                                                               (* |m - m^0| >= |F2(m^0; s) - F2(m^0; s^0)|/(1 + Lm) *)
   A2Lo = rDown[pd["dLo"]/pd["iA2n"]];                                                                (* |A2| >= delta/iA2n *)
   dyBLo = rDown[A2Lo dmLo - DA2U (1 + pd["m1"])];
   rest = rUp[mtlAt[DBm[[5]], pd]/(1 - pd["eB2"]) + mtlAt[DBm[[6]], pd]/(1 - pd["eB1"]) + mtlAt[m["Dmu"], pd]/(1 - pd["mu1"])];
   rDown[logLower[dyBLo, DyBU, pd["dyF"]] - rest]];
(* (c3) the Bt term of f1 dropped: at (8, 25/16) *)
Module[{pd = pointData[8, 25/16], P1Lo, dropped},
  P1Lo = P1lower[pd];
  dropped = pd["U"][mtlExpr[KeySelect[bx["mtl"]["DP1"], #[[2]] < 0 &]]];                              (* DP1 without its Bt-part (only the base terms) *)
  Print["  (8, 25/16): certified |P1 - P1^0| >= ", sci[P1Lo], " > ", sci[dropped], " = DP1 without its Bt-part; delta^7 y = ", sci[pd["dLo"]^7 pd["yLo"]]];
  ctrl["B6: MAJORANT TERM DROPPED (the Bt term of f1, rate 210 - L): at t = 8, level 204 + 9/16 the certified lower bound of |P1 - P1^0| exceeds DP1 without its Bt-part", P1Lo > dropped]];
(* (c4) the s4 term of f2 dropped: at (8, 25/16) *)
Module[{pd = pointData[8, 25/16], P2Lo, dropped},
  P2Lo = P2lower[pd];
  dropped = pd["U"][mtlExpr[DP2noS4[]]];
  Print["  (8, 25/16): certified |P2 - P2^0| >= ", sci[P2Lo], " > ", sci[dropped], " = DP2 with the s4-term dropped; delta^3 y = ", sci[pd["dLo"]^3 pd["yLo"]]];
  ctrl["B6: MAJORANT TERM DROPPED (the s4 term of f2, rate 206 - L): at t = 8, level 204 + 9/16 the certified lower bound of |P2 - P2^0| exceeds DP2 without the s4-term", P2Lo > dropped]];
(* (c5) the dv term of the mu-map image bound dropped: at (8, 1) *)
Module[{pd = pointData[8, 1], lp, muLo, dropped},
  lp = lowerParts[pd];
  muLo = rDown[lp["al2Lo"] (1 - pd["mu1"])/(1 + pd["dvF"]) - pd["U"][dl^2 bx["Kan"] bx["K6n"] bx["idvF"]^2 + dl^5 bx["Kan"]^2 bx["KK5n"] bx["idvF"]^3 + dl^6 yy bx["Kan"]^3 bx["KBtn"] bx["idvF"]^4]];
  dropped = pd["U"][dl^2 bx["Kan"] bx["K6n"] bx["idv"]^2 + dl^5 bx["Kan"]^2 bx["KK5n"] bx["idv"]^3 + dl^6 yy bx["Kan"]^3 bx["KBtn"] bx["idv"]^4];
  Print["  (8, 1): certified |mu - 1| >= ", sci[muLo], " > ", sci[dropped], " = Pmu without its leading term dv/(1 - dv)"];
  ctrl["B6: MAJORANT TERM DROPPED (the leading term 1/vB - 1 ~ al2 of the f1 deflation): the certified lower bound of |mu - 1| exceeds Pmu without it", muLo > dropped]];
(* (c6) the s4 term of the m-map image bound dropped: at (8, 25/16) *)
Module[{pd = pointData[8, 25/16], lp, mLo, dropped},
  lp = lowerParts[pd];
  mLo = rDown[lp["s4Lo"]/(1 + pd["dyF"])^3 - pd["dyF"]/(1 - pd["dyF"]) - lp["s3Up"]/(1 - pd["dyF"])^2];
  dropped = pd["U"][bx["dy"] bx["idy"] + (dl^2 bx["S3a"] + dl^3 yy bx["S3b"]) bx["idy"]^2];
  Print["  (8, 25/16): certified |m - 1| >= ", sci[mLo], " > ", sci[dropped], " = Pm without its s4-term"];
  ctrl["B6: MAJORANT TERM DROPPED (the s4 term of the f2 deflation, the coupling of rate 205 - L): the certified lower bound of |m - 1| exceeds Pm without it", mLo > dropped]];
(* (d) every rate raised by 1/3: certified lower bounds against the bounds with the raised rates and constants 10^6 times ours, at t = 64 *)
Module[{pd = pointData[64, 1], lp, wLo, rLo, raised},
  lp = lowerParts[pd];
  wLo = rDown[lp["gLo"] (1 - pd["rB"])^2 - lp["hUp"] (1 + pd["rB"])];
  rLo = rLoOf[wLo, pd["zB"]];
  raised = rUp[10^6 mx["R0"] expUp[-64/3] pd["rho"]];
  Print["  (64, 1): certified |r_k| >= ", sci[rLo], " > ", sci[raised], " = 10^6 R0 e^{-t/3} rho (every rate of rho raised by 1/3)"];
  ctrl["B6: EVERY RATE RAISED BY 1/3 (the triple): at t = 64, level 204, |r_k| exceeds 10^6 sup R0 e^{-t/3} (e^{-(L-203)t/3} + e^{-(206-L)t/3})", rLo > raised]];
Module[{pd = pointData[64, 25/16], P1Lo, P2Lo, r1, r2},
  P1Lo = P1lower[pd]; P2Lo = P2lower[pd];
  r1 = rUp[10^6 mx["W1"] expUp[-64/3] pd["dUp"]^7 pd["yUp"]]; r2 = rUp[10^6 mx["W2"] expUp[-64/3] pd["dUp"]^3 pd["yUp"]];
  Print["  (64, 25/16): |P1 - P1^0| >= ", sci[P1Lo], " > ", sci[r1], ";  |P2 - P2^0| >= ", sci[P2Lo], " > ", sci[r2], "  (10^6 x the constants, rates raised by 1/3)"];
  ctrl["B6: EVERY RATE RAISED BY 1/3 (f1 and f2): at t = 64, level 204 + 9/16, |P1 - P1^0| > 10^6 sup W1 e^{-t/3} e^{-(210-L)t} and |P2 - P2^0| > 10^6 sup W2 e^{-t/3} e^{-(206-L)t}",
   P1Lo > r1 && P2Lo > r2]];
(* (e) wrong root labels *)
sqrt3Lo = 1732/1000;
chk["B6: sqrt 3 > 1732/1000 (exact: (1732/1000)^2 < 3)", (1732/1000)^2 < 3];
ctrl["B6: WRONG LABEL t_{k+1} <-> sector k is refuted: it would put c_{k+1} = omega c_k within (dq + rB)|c_k| of c_k, but |omega - 1| = sqrt 3 > 1732/1000 > dq + rB = " <> sci[dqrBmax], sqrt3Lo > dqrBmax];
ctrl["B6: WRONG LABEL v_{j+3} <-> sector j is refuted likewise: sqrt 3 > dhi + rB = " <> sci[dhirBmax], sqrt3Lo > dhirBmax];
ctrl["B6: WRONG LABELS f1 <-> f2 and f2 <-> a triple root are refuted by the root scales: |f2|/|f1| <= " <> sci[mx["ratio2"]] <> " < 1 and max|triple|/|f2| <= " <> sci[mx["ratio3"]] <> " < 1",
  mx["ratio2"] < 1 && mx["ratio3"] < 1];
(* (f) the matchings moved past the charts' ranges *)
Module[{rX = evalConds[cond56S, regOff[19/32, 19/32 + 1/64]]},
  ctrl["B6: LOWER MATCHING MOVED PAST E5&E6's Tier S pointwise end 203 + 19/32: on [19/32, 19/32 + 1/64] a Tier S condition of the E5&E6 chart fails: " <> ToString[failing[rX]], ! condsOK[rX]]];
ctrl["B6: UPPER MATCHING MOVED BELOW E6&E7's Tier S range: the offset o = -2 - 1/64 (level 204 - 1/64) is outside the pointwise range {-2, 3/2} of local-E6E7.m (d3-a3: the lower end o = -2 is forced)",
  ! (p67["rangeS"]["pointwise"][[1]] <= -2 - 1/64)];

(* ================================================================================================================ *)
section["B7  summary of the certified statements"];
Print["  THE BAND [203 + 1/2, 204 + 1/2] (certified on [203 + 7/16, 204 + 9/16]); lambda = Q4 Q5^2 lambda_C, y = |lambda| = e^{(L - 203)t}; all t >= 8, all phases:"];
Print["   (i)   f1 = B1 vB, vB = 1 - al2 mu: |mu - 1| <= ", sci[mx["Pmu"]], ", |1 - vB| <= ", sci[mx["dvF"]], "; |P1 - P1^0| <= W1 e^{-(210-L)t}, W1 <= ", sci[mx["W1"]]];
Print["   (ii)  f2 = B1 E1 yB, yB = 1 - A2 m: |m - 1| <= ", sci[mx["Pm"]], ", |1 - yB| <= ", sci[mx["dyF"]], "; |P2 - P2^0| <= W2 e^{-(206-L)t}, W2 <= ", sci[mx["W2"]],
  ";  triple z_k = c_k (1 + r_k), |r_k| <= rB <= R0 rho, R0 <= ", sci[mx["R0"]], ", rB <= ", sci[mx["rB"]]];
Print["   (iii) C1 = ", sci[C1], ", C2 = ", sci[C2], ", C3 = ", sci[C3]];
Print["   (iv)  quintic-arm part of <gamma, dX'> = s_band(gamma) dell + eps dell, s_band = -(c1 + c2)/3, |eps| <= K(gamma) rho, K <= ", sci[Kroots], " over the 240 roots"];
Print["   (v)   lower: dq + rB <= ", sci[dqrBmax], ";  upper: dhi + rB <= ", sci[dhirBmax], ";  sector k = t_k (E5&E6) = v_{k+2} (E6&E7); f3 = sector 2, f4 = sector 0, f5 = sector 1"];
allPassed = (nFail == 0 && nCtrlSeen == nCtrl);
Print["  status of the data file: ", If[allPassed, "CERTIFIED", "FAILED"]];

(* ================================================================================================================ *)
If[writeOut, Module[{file = FileNameJoin[{myDir, "data", "band.m"}], data, topNodes, dag},
   topNodes = {"R0", "rB", "rho", "G0", "H1", "Hs", "Zf", "zB", "zB2", "Pmu", "Lmu", "dvF", "RA", "Pm", "Lm", "dyF", "Ibe", "Ube", "dV", "ratio2", "ratio3"};
   dag = Association[# -> ndDef[#] & /@ nodesOf[Join[bx /@ topNodes, Values[bnR], Values[bnW]]]];
   data = <|
     "agent" -> "w5-band (E8 large radius, workflow lr8d5, stage D part 2)", "date" -> "18 Oct 2026", "tD" -> 8,
     "status" -> If[allPassed, "CERTIFIED", "FAILED"],
     "band" -> <|"levels" -> bandLevels, "offsets" -> bandOff, "certifiedLevels" -> Lp + bandOffW, "certifiedOffsets" -> bandOffW,
        "normalisation" -> "lambda = Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C, ell = ell_E56 = log lambda, y = |lambda| = e^{(L - 203) t}, offset s = L - 203, delta = e^{-t}; pointwise bounds on the certified band, density (Cauchy, radius 1/2 in log lambda) bounds on the band",
        "meaning" -> "the band of the quintic arm {4,5,6,7} inside B_p1 = [S_4, S_5] between the Tier S charts of E5&E6 (usable to 203 + 17/32) and E6&E7 (usable from 204 + 1/16); a rest arm there (closure (A1) of LR8D4/d3-asm section 6)"|>,
     "rate" -> <|"rho" -> Function[{L, t}, Exp[-(L - 203) t/3] + Exp[-(206 - L) t/3]], "rhoYDelta" -> Function[{y, delta}, y^(-1/3) + delta y^(1/3)],
        "f1" -> Function[{L, t}, Exp[-(210 - L) t]], "f1YDelta" -> Function[{y, delta}, delta^7 y], "f2" -> Function[{L, t}, Exp[-(206 - L) t]], "f2YDelta" -> Function[{y, delta}, delta^3 y],
        "rateExponent" -> "rho <= 2 e^{-r t}, r(L) = min((L - 203)/3, (206 - L)/3) (piecewise linear, break point 204.5); r in [1/6, 1/2] on the band, [7/48, 23/48] on the certified band; f1 has rate 210 - L >= 5.4375, f2 rate 206 - L >= 1.4375"|>,
     "constants" -> <|"C1" -> C1, "C2" -> C2, "C3" -> C3, "W1" -> mx["W1"], "W2" -> mx["W2"], "KE" -> mx["KE"], "W1r" -> mx["W1r"], "W2r" -> mx["W2r"], "R0" -> mx["R0"],
        "e16" -> e16, "e12" -> e12, "Kroots" -> Kroots, "KFroots" -> KFroots, "c1Max" -> coefData["c1Max"], "c2Max" -> coefData["c2Max"], "NsMax" -> coefData["NsMax"],
        "Kformula" -> "K(gamma) = 2 e^{1/6} (|c1(gamma)| W1r + |c2(gamma)| W2r + N_s(gamma) KE), N_s = |c3| + |c4| + |c5|, c(gamma) of LR8/a2 Lemma A4 (e) on (f1, .., f5); KFroots = max over the roots of (|c1| W1r + |c2| W2r + N_s KE) bounds the primitive F_q/rho"|>,
     "maxima" -> mx,
     "statements" -> <|
        "i" -> "f1 = B1 vB, vB = 1 - al2 mu, mu the unique fixed point in {|mu - 1| <= 1/100} of F1(mu) = 1/vB - al2 k6/vB^2 + al2^2 K5/vB^3 - al2^3 Bt/vB^4 (the mu-form of d3-a3's G-map; vB is d3-a3's root); |mu - 1| <= sup Pmu, |1 - vB| <= sup dvF; |P1 - P1^0| <= W1 e^{-(210-L)t}",
        "ii" -> "f2 = B1 E1 yB (E1 = al2 mu), yB = 1 - A2 m, m the unique fixed point in {|m - 1| <= 1/10} of F2(m) = 1/yB - s3/yB^2 + s4/yB^3 on the deflated quartic Pn; |P2 - P2^0| <= W2 e^{-(206-L)t}; the triple: z_k = c_k (1 + r_k) the roots of z^3 - z^2 + al' z - be', c_k = e^{(ell + i pi (2k+1))/3} Gam, |r_k| <= rB <= R0 rho (cube-root map, rr = 1/5); f_k = Q7 Q6 e^{(ell + i pi (2k+1))/3} V^(1/3) (1 + r_k), |V - 1| <= dV",
        "iii" -> "|dlog f1/dlog lambda| <= C1 e^{-(210 - L) t}, |dlog f2/dlog lambda| <= C2 e^{-(206 - L) t}, |dlog f_k/dlog lambda - 1/3| <= C3 rho (k = 3, 4, 5), on the band, all t >= 8, all phases, with the base and node corrections included (P1, P2, E_k compare with the constant fibre U = 0, Bt = 0)",
        "iv" -> "for every root gamma, the quintic-arm part sum_i c_i(gamma) dlog f_i of <gamma, dX'> equals s_band(gamma) dell + eps dell, s_band = -(c1 + c2)/3 = (c3 + c4 + c5)/3, |eps| <= K(gamma) rho; the primitive F_q = c1 (P1 - P1^0) + c2 (P2 - P2^0) + sum_{i>=3} c_i E_(i) is holomorphic on the certified band with |F_q| <= (|c1| W1r + |c2| W2r + N_s KE) rho, so |d^m F_q/dell^m| <= m! 2^m e^{1/6} (..) rho on the band (Cauchy, radius 1/2)",
        "v" -> "labels: at every point of [203 + 7/16, 203 + 17/32] the E5&E6 Tier S root with A2 top label t_k is the band root of sector k (|y(t_k)/c_k - 1| <= dq, dq + rB < sqrt 3), and f1, f2 are E5&E6's two largest roots; at every point of [204 + 1/16, 204 + 9/16] the E6&E7 Tier S root with A3 bottom label v_{k+2} is the band root of sector k (|M(u)/(A2 m c_k) - 1| <= dhi, dhi + rB < sqrt 3) and v1 of E6&E7 is f2; hence (I3) t_k of E5&E6 = v_{k+2} of E6&E7 for all t >= 8, and in the canonical chart f3 = sector 2 (t2, v4), f4 = sector 0 (t0, v2), f5 = sector 1 (t1, v3)"|>,
     "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ resBand),
     "profile" -> profile, "profileKeys" -> profileKeys,
     "matching" -> <|
        "lower" -> <|"overlapOffsets" -> loOv, "overlapLevels" -> Lp + loOv, "dqMax" -> dqMax, "dqrBMax" -> dqrBmax, "euMax" -> euMax, "AjMax" -> AjMax, "thetaE56Max" -> theta56Max,
           "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ res56), "I3error" -> "|y(t_k)/c_k - 1| <= dq and |z_k/c_k - 1| <= rB at every point; margin sqrt 3 - (dq + rB) > 0"|>,
        "upper" -> <|"overlapOffsets" -> hiOv, "overlapLevels" -> Lp + hiOv, "dhiMax" -> dhiMax, "dhirBMax" -> dhirBmax, "lamMax" -> lamHiMax, "MbigLower" -> Mlo, "tripleUpper" -> tripHi,
           "E6E7constants" -> pc, "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ resHi), "I3error" -> "|M(u_{k+2})/(A2 m c_k) - 1| <= dhi and |z_k/c_k - 1| <= rB at every point; margin sqrt 3 - (dhi + rB) > 0"|>|>,
     "labels" -> <|"f1" -> "B1 vB (largest root)", "f2" -> "B1 E1 yB (second largest; = E5&E6's v2 of Qd, = v1 of E6&E7)",
        "sector" -> "sector k (k = 0, 1, 2): f = Q7 Q6 e^{(ell_E56 + i pi (2k+1))/3} V^(1/3) (1 + r_k) = Q7 e^{(ell_E67 + i pi (2k+1))/3} V^(1/3) (1 + r_k)",
        "E5E6" -> "sector k = t_k (A2 top label)", "E6E7" -> "sector k = v_{k+2} (A3 bottom label)", "canonical" -> "f3 = sector 2 (t2, v4), f4 = sector 0 (t0, v2), f5 = sector 1 (t1, v3)"|>,
     "maximalBand" -> <|"offsets" -> {sLoW, sHiW}, "levels" -> Lp + {sLoW, sHiW}, "failAbove" -> whyHi, "failBelow" -> whyLo,
        "note" -> "pointwise conditions at fixed parameters (rmu, rm, rr) = (1/100, 1/10, 1/5), steps of 1/64"|>,
     "majorants" -> <|"top" -> (bx /@ topNodes), "names" -> topNodes, "normRho" -> bnR, "normRate" -> bnW, "nodes" -> dag,
        "language" -> "d3qi-lib.wl (d3-quint): inv1m, phiF, invSqrt1m, opsInv, sqrtU, cbrtU, maxF, minF, expF, nlog1m; band-lang.wl: om3 = 1 - (1 - x)^(1/3), om3m = (1 - x)^(-1/3) - 1, phi3 = om3/x, nlr = -log(1 - x)/x; dl = delta, yy = y"|>,
     "parameters" -> <|"rmu" -> rmuB, "rm" -> rmB, "rr" -> rrB, "polydisc" -> rho, "nuBar" -> nuBar, "epsU" -> epsU, "pieces" -> "width 1/64"|>,
     "inputs" -> Association[KeyValueMap[#1 -> #2[[2]] &, pinned]],
     "scripts" -> codeHashes,
     "note" -> "agent w5-band, workflow lr8d5 (18 Oct 2026): certified tail bound of the true quintic arm on the band [203 + 1/2, 204 + 1/2] for all t >= 8; exact rationals rounded outward, the box method with proved monotonicity in t; Tier S charts only (no Tier X range, no threshold form)"|>;
   Global`pkgPut[data, file];
   Print["  wrote ", file, "  (sha256 ", sha[file], ", status ", data["status"], ")"]]];

summaryExit[];
