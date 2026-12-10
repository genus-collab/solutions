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
(* ident-b.wls -- agent w5-ident (E8 large radius, workflow lr8d5, task D6), 18 Oct 2026.
   CERTIFICATE FOR THE LABEL IDENTIFICATIONS (I1) AND (I2) OF LR8/b1 SECTION 2, for all t >= 8, Tier S charts only:
     (I1) cubic arm, 200 < L < 204:   the root labelled v+ (v-) by the E2&E1 chart (A1, LR8D4/d3-cub) is the root labelled v2 (v3) by the
          p1 chart (A2, LR8D4/d3-cub);
     (I2) quintic arm, 201 < L < 203: the root labelled v+ (v-) by the E4&E5 chart (A1, LR8D4/d3-quint, unknowns X2, X3, W) is the root
          labelled v2 (v3) by the E5&E6 chart (A2, LR8D4/d3-quint, unknowns p, P).
   Method (the E7 lem:E7Iid12 / E7 w5-ident ident-b, with the E8 charts): on ONE vertical line L = L0 inside the Tier S overlap of the two
   charts, for all heights and all t >= 8, the upper chart's root of label v2 lies in |e/U - 1| <= rB, the lower chart's root of label v-
   in |e/U + 1| <= rA, the other roots outside |e/U| <= 1 + rB; rA + rB < 2 then forces v2 = v+ (and v3 = v-).  On the whole overlap strip
   both labellings are holomorphic and the roots distinct, so the identification extends by continuity (REPORT.txt section 3).
     (I1): L0 = 201 (E2&E1 offset 1, p1 offset -3), U = a1 Q1 e^{ell_E2E1/2}  (e^{ell_p1/2} = Q1 e^{ell_E2E1/2} EXACTLY);
     (I2): L0 = 201 + 1/2 (E4&E5 offset 1/2, E5&E6 offset -3/2), U = B1 p1 e^{ell_E4E5/2}  (e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2} EXACTLY).
   Inputs: the certified data files of LR8D4/d3-cub (local-E2E1.m, local-p1.m: the stored monotone validity forms and aux majorants) and
   the majorant DAG of LR8D4/d3-quint rebuilt by byte copies of its d3qi-lib.wl and d3qi-maj.wl (the code that wrote local-E4E5.m and
   local-E5E6.m).  Evaluation: supB of d3qi-lib.wl (exact rationals, outward rounding; every monomial checked non-increasing in t at the
   offset, so the value at t = 8 bounds every t >= 8).  Writes data/ident-b.m (status CERTIFIED only if every check and control passes). *)
idDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];
Print["ident-b.wls  ", DateString[], "   script sha256 ", idHash[First[$ScriptCommandLine]]];
d4 = idR8 <> "/lr8d4";

(* ======================================================================================================================== *)
(* B0: every input is bound by sha256 BEFORE it is read (the Levi files and the group data are read when d3qi-lib.wl is loaded) *)
inputsB = {
   {"d3qi-lib.wl (byte copy of LR8D4/d3-quint)", FileNameJoin[{idDir, "d3qi-lib.wl"}], "5401c42b936bd08dab607b607b13dd9210c50c6679774076e3ba4328fbf839ff"},
   {"d3qi-maj.wl (byte copy of LR8D4/d3-quint)", FileNameJoin[{idDir, "d3qi-maj.wl"}], "32156f76c1230c7400642582f1fd6a5e3e268daa5d9f1263c33420d46063cce4"},
   {"LR8D4/d3-quint/d3qi-lib.wl (original)", d4 <> "/d3-quint/d3qi-lib.wl", "5401c42b936bd08dab607b607b13dd9210c50c6679774076e3ba4328fbf839ff"},
   {"LR8D4/d3-quint/d3qi-maj.wl (original)", d4 <> "/d3-quint/d3qi-maj.wl", "32156f76c1230c7400642582f1fd6a5e3e268daa5d9f1263c33420d46063cce4"},
   {"e8-levi-1.m", idR8 <> "/s0/lr/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   {"e8-levi-2.m", idR8 <> "/s0/lr/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   {"e8-levi-3.m", idR8 <> "/s0/lr/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   {"e8-levi-4.m", idR8 <> "/s0/lr/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   {"e8-levi-5.m", idR8 <> "/s0/lr/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   {"e8-levi-6.m", idR8 <> "/s0/lr/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   {"e8-levi-7.m", idR8 <> "/s0/lr/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   {"e8-levi-8.m", idR8 <> "/s0/lr/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   {"e8-group-data.m", idProj <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"LR8D4/d3-cub/data/local-E2E1.m", d4 <> "/d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   {"LR8D4/d3-cub/data/local-p1.m", d4 <> "/d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   {"LR8D4/d3-quint/data/local-E4E5.m", d4 <> "/d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   {"LR8D4/d3-quint/data/local-E5E6.m", d4 <> "/d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   {"LR8D4/d3-asm/data/d8asm-a.m", d4 <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   {"LR8/a1/e8-corners.m", idR8 <> "/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   {"LR8D5/w5-rest/data/rest.m", idLR8D5 <> "/w5-rest/data/rest.m", "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc69"}};
hashOK = Table[idHash[in[[2]]] === in[[3]], {in, inputsB}];
If[! AllTrue[hashOK, TrueQ],
  Print["FAIL  B0: input hash mismatch BEFORE reading (fail-closed): ", Pick[inputsB[[All, 1]], hashOK, False]]; Print["SOME CHECKS FAILED"]; Exit[1]];
(* hashes verified: now the libraries may be loaded (d3qi-lib.wl reads the Levi files and the group data) *)
Global`pkgGet[FileNameJoin[{idDir, "d3qi-lib.wl"}]];
Global`pkgGet[FileNameJoin[{idDir, "d3qi-maj.wl"}]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];     (* again: this agent's framework and helpers (counters kept; helpers identical) *)

idSection["B0  inputs (sha256 checked before reading), the libraries, the evaluators, the exact relations of the local logarithms"];
Do[check["B0: sha256 of " <> inputsB[[i, 1]] <> " = " <> StringTake[inputsB[[i, 3]], 8] <> "... (checked before the file was read)", hashOK[[i]]], {i, Length[inputsB]}];
control["B0: a wrong expected hash (last hex digit changed) is refused", idHash[inputsB[[14, 2]]] =!= StringDrop[inputsB[[14, 3]], -1] <> "0"];
e21 = Global`pkgGet[inputsB[[14, 2]]]; p1d = Global`pkgGet[inputsB[[15, 2]]]; e45d = Global`pkgGet[inputsB[[16, 2]]]; e56d = Global`pkgGet[inputsB[[17, 2]]];
asm = Global`pkgGet[inputsB[[18, 2]]]; corners = Global`pkgGet[inputsB[[19, 2]]]; rest = Global`pkgGet[inputsB[[20, 2]]];
check["B0: the four chart files have status CERTIFIED-LOCAL and tD = 8",
  AllTrue[{e21, p1d, e45d, e56d}, #["status"] === "CERTIFIED-LOCAL" && #["tD"] === 8 &]];
check["B0: d3qi-lib's evaluator on a known case: sup over t >= 8 at the offset 1/2 of delta y + y^(-1/2) is e^{-4} + e^{-2} (to the outward rounding)",
  Module[{v = supB[dl yy + yy^(-1/2), regOff[1/2, 1/2]]}, v >= expLo[-4] + expLo[-2] && v <= (expUp[-4] + expUp[-2]) (1 + 10^-20)]];
check["B0: this agent's monomial evaluator supOff agrees with d3qi-lib's supB on 6 test expressions (both exact upper bounds, equal to 1e-20 relative)",
  AllTrue[{{dl yy + yy^(-1/2), dv yv + yv^(-1/2), 1/2}, {3 dl^2 + dl^(1/2) yy^(-1/4), 3 dv^2 + dv^(1/2) yv^(-1/4), -1},
     {dl^4 yy^-1 + 2 dl, dv^4 yv^-1 + 2 dv, -3}, {dl^2 yy, dv^2 yv, 1}, {dl^3 yy^(-1/2), dv^3 yv^(-1/2), -3/2}, {7 dl^(3/2) yy^(1/4), 7 dv^(3/2) yv^(1/4), 1}},
   Module[{a = supB[#[[1]], regOff[#[[3]], #[[3]]]], b = supOff[#[[2]], #[[3]], 8]}, b =!= $Failed && Abs[a - b] <= 10^-20 Max[a, b]] &]];
control["B0: d3qi-lib's evaluator rejects a monomial that increases with t at the offset (y alone at offset 1/2)", supT[yy, regOff[1/2, 1/2]] === $Failed];
control["B0: this agent's evaluator rejects it too (supOff of y at offset 1/2 is $Failed)", supOff[yv, 1/2, 8] === $Failed];
(* <varpi_p - varpi_p', X(t)> from the corner table: the varpi vectors (root coordinates), levels and phases *)
cRow[nm_] := corners["corners"][nm];
vdiff[a_, b_] := cRow[a]["varpi"] - cRow[b]["varpi"];
check["B0: varpi_p1 - varpi_E2E1 = 2 alpha_1 (corner table), levels 204 - 200 = 4 = 2 <alpha_1, d>, phases (-191/20 + 569/60) = -1/15 = 2 (-marks_1/60): e^{ell_p1/2} = Q1 e^{ell_E2E1/2} EXACTLY",
  vdiff["p1", "E2&E1"] === 2 UnitVector[8, 1] && cRow["p1"]["level"] - cRow["E2&E1"]["level"] == 4 && cRow["p1"]["phaseOverPi"] - cRow["E2&E1"]["phaseOverPi"] == -1/15 &&
   2 dd[[1]] == 4 && 2 (-marks[[1]]/60) == -1/15];
check["B0: varpi_E5E6 - varpi_E4E5 = 2 alpha_5, levels 203 - 201 = 2 = 2 <alpha_5, d>, phases (-289/30 + 19/2) = -2/15 = 2 (-marks_5/60): e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2} EXACTLY",
  vdiff["E5&E6", "E4&E5"] === 2 UnitVector[8, 5] && cRow["E5&E6"]["level"] - cRow["E4&E5"]["level"] == 2 &&
   cRow["E5&E6"]["phaseOverPi"] - cRow["E4&E5"]["phaseOverPi"] == -2/15 && 2 dd[[5]] == 2 && 2 (-marks[[5]]/60) == -2/15];
control["B0: the scale relation is sensitive: with varpi_p1 - varpi_E2E1 = alpha_1 the levels would differ by 2, not 4", 2 != cRow["p1"]["level"] - cRow["E2&E1"]["level"]];

(* ======================================================================================================================== *)
(* conversion of the d3-cub monotone language (ep = e^{-t/2}, yP = y, yM = 1/y, Ups, Inv1m) to the d3qi language (dl, yy, phiF, inv1m);
   the heads are replaced as SYMBOLS so that nested occurrences are replaced too (the lesson of E7's ident-b run 1) *)
conv[e_] := (e /. {Power[ep, a_] :> dl^(a/2), ep :> dl^(1/2), Power[yP, b_] :> yy^b, yP :> yy, Power[yM, c_] :> yy^(-c), yM :> yy^(-1)}) /.
   {Ups -> phiF, Inv1m -> inv1m};
valAt[e_, yval_, dval_] := ((e //. {phiF[x_] :> x/(1 - x), inv1m[x_] :> 1/(1 - x)}) /. {dl -> dval, yy -> yval});
validExpr[rec_, k_] := Module[{v = rec["monotone"]["valid"][k]}, If[ListQ[v], First[v], v]];
validThr[rec_, k_] := rec["validity"][k]["threshold"];
oE = 1; oP = -3; L0I1 = 201;            (* (I1): the line L = 201 *)
o45 = 1/2; o56 = -3/2; L0I2 = 201 + 1/2; (* (I2): the line L = 201 + 1/2 *)

idSection["B1  (I1), E2&E1 side: the A1 chart at the offset 1 (level 201), all t >= 8"];
check["B1: the line L = 201 lies in the Tier S usable overlap [200 + 7/64, 201 + 11/16] of E2&E1 and p1 (d8asm-a.m handovers), at the E2&E1 offset 1 and the p1 offset -3",
  asm["handovers"]["cubic E2E1->p1"]["S"] === {12807/64, 3227/16} && 12807/64 <= L0I1 <= 3227/16 && L0I1 - 200 == oE && L0I1 - 204 == oP];
regE = regOff[oE, oE];
keysE = Keys[e21["validity"]];
check["B1: the stored monotone validity forms of local-E2E1.m have the keys of its validity table", Keys[e21["monotone"]["valid"]] === keysE];
resE = Table[Module[{v = supT[conv[validExpr[e21, k]], regE]}, {k, v, validThr[e21, k]}], {k, keysE}];
Do[Print["    ", r[[1]], ": ", If[r[[2]] === $Failed, "SINGULAR", sciI[r[[2]]]], "  (<= ", r[[3]], ")"], {r, resE}];
check["B1: all " <> ToString[Length[keysE]] <> " validity conditions of the E2&E1 chart (base self-map and Lipschitz, q, node, uniq, tau, LipG, beta, Theta, pairSmall) hold at the offset 1 for all t >= 8",
  AllTrue[resE, (#[[2]] =!= $Failed && #[[2]] <= #[[3]]) &]];
ThE = supB[conv[validExpr[e21, "Theta"]], regE];
tauE = supB[conv[validExpr[e21, "tau"]], regE];
betaE = supB[conv[validExpr[e21, "beta"]], regE];
e1E = supB[e21["aux"]["e1"][yy, dl], regE];      (* >= |a1 - 1| *)
e2E = supB[e21["aux"]["e2"][yy, dl], regE];      (* >= |a2 - 1| *)
check["B1: the converted monotone forms equal the stored majorant Functions at the rational test point (y, delta) = (9/4, 1/4096): Theta, tau, beta",
  AllTrue[{"Theta", "tau", "beta"}, valAt[conv[validExpr[e21, #]], 9/4, 1/4096] == e21["validity"][#]["majorant"][9/4, 1/4096] &]];
check["B1: the point values do not exceed the stored maxima over the range (Theta <= thetaBoundCertifiedMax, tau <= its maxOverRange)",
  ThE <= e21["thetaBoundCertifiedMax"] && tauE <= e21["validity"]["tau"]["maxOverRange"]];
Print["    Theta_E2E1 <= ", sciI[ThE], ",  tau <= ", sciI[tauE], ",  beta <= ", sciI[betaE], ",  |a1 - 1| <= ", sciI[e1E], ",  |a2 - 1| <= ", sciI[e2E]];
(* kappa = (1 - vB)/Q1 = (a2/(a1^2 vB)) (1 - be/(al vB))  (exact, from vB^2 (vB - 1) = -al vB + be):  |kappa - 1| <= KkE *)
KkE = rUp[(1 + e2E) rUp[1/(1 - e1E)]^2 rUp[1/(1 - tauE)] (1 + betaE) - 1];
wE = rUp[expUp[ThE] supB[yy^(-1), regE]/4];      (* >= |1/(4 lamEx)| *)
hE = supB[yy^(-1/2), regE];                       (* >= |e^{-ell_E2E1/2}| = y^{-1/2} *)
rA1 = rUp[(1 + KkE) (expUp[rUp[ThE/2]] (1 + wE) + hE/2) - 1];
Print["    |kappa - 1| <= ", sciI[KkE], ",  |1/(4 lamEx)| <= ", sciI[wE], ",  y^{-1/2} <= ", sciI[hE], ",  rA = ", sciI[rA1]];
check["B1: w = e^Theta/(4 y) < 1 (k = (1 + 1/(4 lamEx))^{1/2} principal is holomorphic and |k - 1| <= w), tau < 1/10, beta < 1/2", wE < 1 && tauE < 1/10 && betaE < 1/2];

idSection["B2  (I1), p1 side: the A2 chart at the offset -3 (level 201), all t >= 8"];
regP = regOff[oP, oP];
keysP = Keys[p1d["validity"]];
check["B2: the stored monotone validity forms of local-p1.m have the keys of its validity table", Keys[p1d["monotone"]["valid"]] === keysP];
resP = Table[Module[{v = supT[conv[validExpr[p1d, k]], regP]}, {k, v, validThr[p1d, k]}], {k, keysP}];
Do[Print["    ", r[[1]], ": ", If[r[[2]] === $Failed, "SINGULAR", sciI[r[[2]]]], "  (<= ", r[[3]], ")"], {r, resP}];
check["B2: all " <> ToString[Length[keysP]] <> " validity conditions of the p1 chart (base, q, node, uniq, 3A, Xb, w1, xPhi, Theta, pairLarge) hold at the offset -3 for all t >= 8",
  AllTrue[resP, (#[[2]] =!= $Failed && #[[2]] <= #[[3]]) &]];
ThP = supB[conv[validExpr[p1d, "Theta"]], regP];
e1Pf = p1d["aux"]["e1"][yy, dl]; e2Pf = p1d["aux"]["e2"][yy, dl];
AexP = dl^2 (1 + e2Pf) inv1m[e1Pf]^2;                                   (* >= |al| = |Q1 a2/a1^2|, |Q1| = delta^2 *)
CexP = (1/2) AexP inv1m[(3/2) AexP];                                    (* >= |c|, c = (1 - sA)/3 = al/(1 + sA), |1 + sA| >= 2 - 3|al| *)
CyexP = (1/2) dl^2 yy^(-1/2) (1 + e2Pf) inv1m[e1Pf]^2 inv1m[(3/2) AexP];  (* = C y^{-1/2} >= |c| |e^{-ell_p1/2}| *)
check["B2: my A and C equal the stored aux majorants of local-p1.m, and the converted Theta, Xb equal the stored majorant Functions, at the rational test point (y, delta) = (1/10^6, 1/4096)",
  valAt[AexP, 1/10^6, 1/4096] == p1d["aux"]["A"][1/10^6, 1/4096] && valAt[CexP, 1/10^6, 1/4096] == p1d["aux"]["C"][1/10^6, 1/4096] &&
   AllTrue[{"Theta", "Xb"}, valAt[conv[validExpr[p1d, #]], 1/10^6, 1/4096] == p1d["validity"][#]["majorant"][1/10^6, 1/4096] &]];
e1P = supB[e1Pf, regP]; e2P = supB[e2Pf, regP];
CP = supB[CexP, regP]; CyP = supB[CyexP, regP];
sqP = supB[yy^(1/2), regP];                                             (* >= |e^{ell_p1/2}| = y_p1^{1/2} *)
mP = rUp[expUp[rUp[ThP/2]] sqP];                                        (* >= |m|, m = e^{(ell_p1 + theta_p1)/2}, m^2 = lamEx *)
RP = 2 mP;
rB1 = rUp[(1 + 3 CP) expUp[rUp[ThP/2]] inv2Up[RP] - 1 + CyP];
Print["    Theta_p1 <= ", sciI[ThP], ",  |c| <= ", sciI[CP], ",  |c| y^{-1/2} <= ", sciI[CyP], ",  |m| <= ", sciI[mP], ",  rB = ", sciI[rB1]];
check["B2: |m| <= 1/4, so v -> m (1 - v)^{-1/2} maps |v| <= 2|m| into itself and contracts (constant <= (|m|/2)(1 - 2|m|)^{-3/2} < 1/2): the A2 bottom labels v2, v3 are its fixed points for +m, -m",
  mP <= 1/4 && rUp[(mP/2) inv32Up[2 mP]] < 1/2];

idSection["B3  (I1): v2 (p1) = v+ (E2&E1), v3 (p1) = v- (E2&E1) at L = 201, all heights, all t >= 8; controls"];
check["B3: rA + rB < 2: the p1 root of label v2 (in |e/U - 1| <= rB) is not the E2&E1 root of label v- (in |e/U + 1| <= rA); symmetrically v3 is not v+",
  rA1 + rB1 < 2];
check["B3: the big root e1 = a1 vB is excluded: |e1/U| = |vB| y_p1^{-1/2} >= (1 - tau)/y_p1^{1/2} > 1 + rB", (1 + rB1) sqP < 1 - tauE];
Print["    margins: 2 - (rA + rB) = ", sciI[2 - rA1 - rB1], ",  (1 - tau) - (1 + rB) y_p1^{1/2} = ", sciI[1 - tauE - (1 + rB1) sqP]];
control["B3 (wrong identification): v+ (E2&E1) = v3 (p1) is impossible: it would need |1 - (-1)| = 2 <= rA + rB", ! (2 <= rA1 + rB1)];
control["B3 (wrong identification): v- (E2&E1) = v2 (p1) is impossible (the same discs, exchanged)", ! (2 <= rB1 + rA1)];
control["B3 (wrong identification): v+ (E2&E1) = v1 (p1, the big root e1) is impossible: |e1/U| >= (1 - tau) y_p1^{-1/2} > 1 + rA >= |e2/U|",
  (1 + rA1) sqP < 1 - tauE];
control["B3 (wrong scale): with e^{ell_p1/2} = e^{ell_E2E1/2} (the factor Q1 dropped) the p1 label root would lie in |e/U'| >= (1 - rB) e^{2t} > 1 + rA: the identification is sensitive to the exact scale relation",
  (1 - rB1) expLo[16] > 1 + rA1];
control["B3 (chart beyond its range): the E2&E1 chart is NOT valid at the offset 2 (level 202, beyond its Tier S pointwise range 7/4): some validity condition fails there",
  Module[{r = Table[supT[conv[validExpr[e21, k]], regOff[2, 2]], {k, keysE}]}, AnyTrue[Transpose[{r, validThr[e21, #] & /@ keysE}], (#[[1]] === $Failed || #[[1]] > #[[2]]) &]]];
control["B3: at the p1 offset 0 (level 204) the A2 small-root contraction does not apply (|m| > 1/4 there)",
  Module[{th = supT[conv[validExpr[p1d, "Theta"]], regOff[0, 0]]}, th =!= $Failed && rDown[expLo[-th/2] supB[1, regOff[0, 0]]] > 1/4]];
(* dropped-term controls, certified at t = 8 (one t refutes a claim made for all t >= 8):
   (i) rA without the term y^{-1/2}/2 would be rXa = (1 + Kk) e^{Theta/2} (1 + w) - 1; but at t = 8, |e^{-ell_E2E1/2}| = e^{-4} exactly and
       |e2/U - 1| >= |kappa| e^{-4}/2 - |kappa e^{theta/2} k - 1| >= (1 - Kk) e^{-4}/2 - rXa > rXa;
   (ii) rB without the term |c| y^{-1/2} would be rXb = (1 + 3C) e^{Theta/2} (1 - 2|m|)^{-1/2} - 1; at t = 8, |c| >= |al|/(2 + 3C),
       |al| >= delta^2 (1 - e2)/(1 + e1)^2, y_p1^{-1/2} = e^{12}: |e'2/U - 1| >= |c| e^{12} - rXb > rXb. *)
Module[{rXa = rUp[(1 + KkE) expUp[rUp[ThE/2]] (1 + wE) - 1], lowA},
  lowA = rDown[(1 - KkE) expLo[-4]/2 - rXa];
  Print["    dropped-term (I1, E2&E1): rA without y^{-1/2}/2 = ", sciI[rXa], "; certified lower bound of |e2/U - 1| at t = 8: ", sciI[lowA]];
  control["B3 (majorant term dropped, E2&E1): rA without the term |e^{-ell/2}|/2 is violated at t = 8 at every point of the line (certified lower bound > it)", lowA > rXa]];
Module[{rXb = rUp[(1 + 3 CP) expUp[rUp[ThP/2]] inv2Up[RP] - 1], alLo, cLo, lowB},
  alLo = rDown[expLo[-16] (1 - e2P)/(1 + e1P)^2];
  cLo = rDown[alLo/(2 + 3 CP)];
  lowB = rDown[cLo expLo[12] - rXb];
  Print["    dropped-term (I1, p1): rB without |c| y^{-1/2} = ", sciI[rXb], "; certified lower bound of |e'2/U - 1| at t = 8: ", sciI[lowB]];
  control["B3 (majorant term dropped, p1): rB without the term |c| y_p1^{-1/2} is violated at t = 8 at every point of the line (certified lower bound > it)", lowB > rXb]];

(* ======================================================================================================================== *)
idSection["B4  (I2), E4&E5 side: the A1 chart (unknowns X2, X3, W), Tier S (r2 = r3 = 1/100, rW = 1/8), at the offset 1/2 (level 201 + 1/2), all t >= 8"];
check["B4: the line L = 201 + 1/2 lies in the Tier S usable overlap [201 + 5/32, 201 + 43/64] of E4&E5 and E5&E6 (d8asm-a.m handovers), at the offsets 1/2 and -3/2",
  asm["handovers"]["quintic E4E5->E5E6"]["S"] === {6437/32, 12907/64} && 6437/32 <= L0I2 <= 12907/64 && L0I2 - 201 == o45 && L0I2 - 203 == o56];
check["B4: the Tier S parameters of local-E4E5.m are r2 = r3 = 1/100, rW = 1/8 (thresholds q, |F_W - 1| <= 1/8, Theta <= 1/3)",
  e45d["parameters"]["r2"] === 1/100 && e45d["parameters"]["r3"] === 1/100 && e45d["parameters"]["rWS"] === 1/8];
ex45S = e45Exprs[1/100, 1/100, 1/8]; cond45S = e45Conds[ex45S, 1/8, 1/3];
regF = regOff[o45, o45];
res45 = evalConds[cond45S, regF];
printRegionRes[Append[#, {}] & /@ res45];
check["B4: all " <> ToString[Length[cond45S]] <> " Tier S conditions of the E4&E5 chart hold at the offset 1/2 for all t >= 8 (base, node, (X2, X3, W) self-map and contraction, G, root scales, Theta <= 1/3)",
  condsOK[res45]];
check["B4: the rebuilt Tier S Theta node equals the stored one of local-E4E5.m (the same DAG node name and definitions)",
  e45d["ThetaS"]["top"] === ex45S["Theta"] && Module[{nds = e45d["ThetaS"]["nodes"]}, AllTrue[Keys[nds], (ndDef[#] === nds[#]) &]]];
Th45 = supB[ex45S["Theta"], regF];
{eB4F, eB3F, eB2F, eB1F} = supB[#, regF] & /@ {ex45S["eB4"], ex45S["eB3"], ex45S["eB2"], ex45S["eB1"]};
P3F = supB[ex45S["P"][[2]], regF]; PWF = supB[ex45S["PW"], regF];     (* |X3 - 1|, |W - 1| at the fixed point *)
rat45F = supB[ex45S["ratio45"], regF];                                 (* max(|v4|, |v5|)/|v3| *)
wF = rUp[expUp[Th45] supB[yy^(-1), regF]/4];
hF = supB[yy^(-1/2), regF];
rA2 = rUp[expUp[rUp[Th45/2]] (1 + wF) - 1 + hF/2];
Print["    Theta_E4E5 <= ", sciI[Th45], ",  |B_j - 1| (B4, B3, B2, B1) <= ", sciI /@ {eB4F, eB3F, eB2F, eB1F}, ",  |X3 - 1| <= ", sciI[P3F], ",  |W - 1| <= ", sciI[PWF],
  ",  max(|v4|,|v5|)/|v3| <= ", sciI[rat45F]];
Print["    |1/(4 lamEx)| <= ", sciI[wF], ",  y^{-1/2} <= ", sciI[hF], ",  rA = ", sciI[rA2]];
check["B4: w = e^Theta/(4 y) < 1 (the A1 top labels v+- = 1/2 +- e^{(ell + theta)/2} (1 + 1/(4 lamEx))^{1/2} are holomorphic)", wF < 1];

idSection["B5  (I2), E5&E6 side: the A2 chart (unknowns p, P), Tier S, at the offset -3/2 (level 201 + 1/2), all t >= 8"];
check["B5: the parameters of local-E5E6.m are rp = rP = 1/100", e56d["parameters"]["rp"] === 1/100 && e56d["parameters"]["rP"] === 1/100];
ex56 = e56Exprs[1/100, 1/100]; cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3];
regG = regOff[o56, o56];
res56 = evalConds[cond56S, regG];
printRegionRes[Append[#, {}] & /@ res56];
check["B5: all " <> ToString[Length[cond56S]] <> " Tier S conditions of the E5&E6 chart hold at the offset -3/2 for all t >= 8 (base, node, (p, P) self-map and contraction, 3|al'|, |B2 p - 1|, |W - 1|, |x|, xPhi, root scales, Theta <= 1/3)",
  condsOK[res56]];
check["B5: the rebuilt Theta node equals the stored one of local-E5E6.m",
  e56d["Theta"]["top"] === ex56["Theta"] && Module[{nds = e56d["Theta"]["nodes"]}, AllTrue[Keys[nds], (ndDef[#] === nds[#]) &]]];
Th56 = supB[ex56["Theta"], regG];
KcG = supB[ex56["Kc"], regG];                     (* |c'|, c' = (1 - s')/3: |s' - 1| = 3 |c'| *)
KchG = supB[ex56["Kch"], regG];                   (* |c'| y^{-1/2} = |c'| |e^{-ell_E5E6/2}| *)
qFG = supB[ex56["aux"]["|q - 1|"], regG];         (* |q - 1|, q = P/p *)
sqG = supB[yy^(1/2), regG];
mG = rUp[expUp[rUp[Th56/2]] sqG];
RG = 2 mG;
(* kappa'' := t1 Q5/p1 = q X3 B3^2/(B4 B2 W)  (EXACT: t1 = k6 a q (E5&E6), p1 = k5 k6 a W/X3 (E4&E5), k5 = Q5 B4 B2/B3^2): |kappa'' - 1| <= K2;
   X3, W and the base are those of the same fibre point (the same level 201 + 1/2), read with the E4&E5 bounds of B4 *)
K2 = rUp[(1 + qFG) (1 + P3F) (1 + eB3F)^2 rUp[1/(1 - eB4F)] rUp[1/(1 - eB2F)] rUp[1/(1 - PWF)] - 1];
rB2 = rUp[(1 + K2) ((1 + 3 KcG) expUp[rUp[Th56/2]] inv2Up[RG] + KchG) - 1];
Print["    Theta_E5E6 <= ", sciI[Th56], ",  |c'| <= ", sciI[KcG], ",  |c'| y^{-1/2} <= ", sciI[KchG], ",  |q - 1| <= ", sciI[qFG], ",  |m| <= ", sciI[mG],
  ",  |kappa'' - 1| <= ", sciI[K2], ",  rB = ", sciI[rB2]];
check["B5: |m| <= 1/4 (the A2 small-root contraction applies at the E5&E6 offset -3/2) with contraction constant < 1/2", mG <= 1/4 && rUp[(mG/2) inv32Up[2 mG]] < 1/2];
check["B5: the identity t1 Q5/p1 = q X3 B3^2/(B4 B2 W) (symbolic, from the definitions of t1, p1, k5, k6, a)",
  Module[{k5 = Q5s B4s B2s/B3s^2, k6 = Q6s B3s B1s/B2s^2, a = Q7s B2s/B1s^2}, Simplify[(k6 a qs) Q5s/(k5 k6 a Wv/X3v) - qs X3v B3s^2/(B4s B2s Wv)] === 0]];

idSection["B6  (I2): v2 (E5&E6) = v+ (E4&E5), v3 (E5&E6) = v- (E4&E5) at L = 201 + 1/2, all heights, all t >= 8; controls"];
check["B6: rA + rB < 2: the E5&E6 root of label v2 is not the E4&E5 root of label v- (and v3 is not v+)", rA2 + rB2 < 2];
check["B6: the larger roots f1, f2, f3 of the E4&E5 chart are excluded: |f3/U| >= (1 - rA)/ratio45 > 1 + rB, and |v1| > |v2| > |v3| (the chart's Rouche root scales)",
  (1 + rB2) rat45F < 1 - rA2];
Print["    margins: 2 - (rA + rB) = ", sciI[2 - rA2 - rB2], ",  (1 - rA)/ratio45 - (1 + rB) = ", sciI[(1 - rA2)/rat45F - (1 + rB2)]];
control["B6 (wrong identification): v+ (E4&E5) = v3 (E5&E6) is impossible: it would need 2 <= rA + rB", ! (2 <= rA2 + rB2)];
control["B6 (wrong identification): v- (E4&E5) = v2 (E5&E6) is impossible", ! (2 <= rB2 + rA2)];
control["B6 (wrong identification): v2 (E5&E6) = f3 (the largest root of the triple, E4&E5's v3) is impossible: |f3/U| >= (1 - rA)/ratio45 > 1 + rB",
  (1 + rB2) rat45F < 1 - rA2];
control["B6 (wrong scale): with e^{ell_E5E6/2} = e^{ell_E4E5/2} (the factor Q5 dropped) the E5&E6 label root would lie in |e/U'| >= (1 - rB) e^{t} > 1 + rA",
  (1 - rB2) expLo[8] > 1 + rA2];
control["B6 (chart beyond its range): the E4&E5 Tier S conditions FAIL at the offset 13/16 (beyond its Tier S pointwise range 47/64)", ! condsOK[evalConds[cond45S, regOff[13/16, 13/16]]]];
control["B6 (chart beyond its range): the E5&E6 Tier S conditions FAIL at the offset -2 (below its Tier S pointwise range -61/32)", ! condsOK[evalConds[cond56S, regOff[-2, -2]]]];
control["B6: at the E5&E6 offset 0 (level 203) the A2 small-root contraction does not apply (|m| > 1/4)",
  Module[{th = supT[ex56["Theta"], regOff[0, 0]]}, th =!= $Failed && rDown[expLo[-th/2]] > 1/4]];
(* dropped-term controls, certified at t = 8:
   (i) rA without y^{-1/2}/2: rXa = e^{Theta/2}(1 + w) - 1; at t = 8, |e^{-ell_E4E5/2}| = e^{-2} and |F+/U - 1| >= e^{-2}/2 - rXa > rXa;
   (ii) rB without |c'| y^{-1/2}: rXb = (1 + K'')(1 + 3|c'|) e^{Theta/2} (1 - 2|m|)^{-1/2} - 1; |G2/U - 1| >= (1 - K'') |c'| y^{-1/2} - rXb with
        |c'| >= |al'|/(2 + 3|al'|), al' = (k5 - (1 - t1) k6 bh/p)/(p q^2) (d3qi-maj), |k5| >= delta (1 - eB4)(1 - eB2)/(1 + eB3)^2,
        |k6| <= delta (1 + eB3)(1 + eB1)/(1 - eB2)^2, |bh| <= (y + nuBar delta^4) Kbhn; at t = 8: delta = e^{-8}, y = e^{-12}, y^{-1/2} = e^{6}. *)
Module[{rXa = rUp[expUp[rUp[Th45/2]] (1 + wF) - 1], lowA},
  lowA = rDown[expLo[-2]/2 - rXa];
  Print["    dropped-term (I2, E4&E5): rA without y^{-1/2}/2 = ", sciI[rXa], "; certified lower bound of |F+/U - 1| at t = 8: ", sciI[lowA]];
  control["B6 (majorant term dropped, E4&E5): rA without the term |e^{-ell/2}|/2 is violated at t = 8 at every point of the line", lowA > rXa]];
Module[{rXb, e4 = supB[ex56["eB4"], regG], e3 = supB[ex56["eB3"], regG], e2 = supB[ex56["eB2"], regG], e1 = supB[ex56["eB1"], regG],
   Pp = supB[ex56["Pp"], regG], t1F = supB[ex56["t1F"], regG], Kal = supB[ex56["Kal"], regG], dLo = expLo[-8], dUp = expUp[-8], yUp = expUp[-12], Kbhn, alLo, cLo, lowB},
  rXb = rUp[(1 + K2) (1 + 3 KcG) expUp[rUp[Th56/2]] inv2Up[RG] - 1];
  Kbhn = rUp[(1 + e2)^2 rUp[1/(1 - e3)]^3];
  alLo = rDown[(dLo (1 - e4) (1 - e2)/(1 + e3)^2 - rUp[(1 + t1F) dUp (1 + e3) (1 + e1) rUp[1/(1 - e2)]^2 (yUp + nuBar dUp^4) Kbhn rUp[1/(1 - Pp)]]) /
     ((1 + Pp) (1 + qFG)^2)];
  cLo = rDown[alLo/(2 + 3 Kal)];
  lowB = rDown[(1 - K2) cLo expLo[6] - rXb];
  Print["    dropped-term (I2, E5&E6): rB without |c'| y^{-1/2} = ", sciI[rXb], "; |al'| >= ", sciI[alLo], " at t = 8; certified lower bound of |G2/U - 1|: ", sciI[lowB]];
  control["B6 (majorant term dropped, E5&E6): rB without the term |c'| y^{-1/2} is violated at t = 8 at every point of the line", lowB > rXb]];

(* ======================================================================================================================== *)
idSection["B7  the overlap strips: both labellings are defined and holomorphic there, the arm roots are distinct, and the canonical chart switches inside (all t >= 8)"];
(* (I1): Sigma1 = [200 + 7/64, 201 + 11/16] (the Tier S usable overlap).  E2&E1 offsets [7/64, 27/16] inside its pointwise range [-13/16, 7/4];
   p1 offsets [-249/64, -37/16] inside [-253/64, oo).  |lambda| = e^{s t}: increasing in t for s > 0, decreasing for s < 0. *)
ThEmax = e21["thetaBoundCertifiedMax"]; ThPmax = p1d["thetaBoundCertifiedMax"];
check["B7: (I1) the strip Sigma1 = [200 + 7/64, 201 + 11/16] lies in the pointwise ranges of both charts (E2&E1 [-13/16, 7/4] + 200, p1 [-253/64, oo) + 204), Tier S (Theta <= 1/3 on both)",
  e21["rangeWidened"] == {-13/16, 7/4} && p1d["rangeWidened"] == {-253/64, Infinity} && 200 - 13/16 <= 12807/64 && 3227/16 <= 200 + 7/4 && 204 - 253/64 <= 12807/64 &&
   ThEmax <= 1/3 && ThPmax <= 1/3];
check["B7: (I1) on Sigma1 the E2&E1 top labels are defined: |lamEx| >= e^{(7/64) 8 - Theta_max} > 1/4 at the lower end (t = 8; increasing in t), and lamEx != -1/4 (the chart's only collision e2 = e3)",
  rDown[expLo[7/8 - ThEmax]] > 1/4];
check["B7: (I1) on Sigma1 the p1 bottom labels are defined and no p1 collision occurs: |m| <= e^{Theta_max/2} e^{(-37/16) 4} < 1/4 and |lamEx| <= e^{Theta_max - 37/2} < 4/27 (upper end, t = 8)",
  rUp[expUp[ThPmax/2 - 37/4]] < 1/4 && rUp[expUp[ThPmax - 37/2]] < 4/27];
wstar = rest["admissibleSplits"]["admissible"];
hC = rest["regions"]["chartHandovers"]["cubicAsOtherArm"]; hQ = rest["regions"]["chartHandovers"]["quinticAsOtherArm"];
check["B7: (I1) for every split set S in W* (rest.m: S1 in (200, 201 - 1/4]) the cubic arm changes chart (E2&E1 -> p1) at max(S1, hC), hC = 200 + 7/64 (rest.m), which lies in Sigma1",
  hC === 12807/64 && wstar["S1"][[1 ;; 2]] === {200, 803/4} && 12807/64 <= Max[200, hC] && Max[803/4, hC] <= 3227/16];
control["B7: the claim that the E2&E1 top labels are defined at the offset -1/4 (level 199 + 3/4) is refuted: there, at t = 8, |lamEx| <= e^{-2 + Theta_max} < 1/4",
  rUp[expUp[-2 + ThEmax]] < 1/4];
(* (I2): Sigma2 = [201 + 5/32, 201 + 43/64].  E4&E5 Tier S offsets [5/32, 43/64] inside [-111/64, 47/64]; E5&E6 offsets [-59/32, -85/64] inside [-61/32, 19/32]. *)
Th45max = e45d["thetaBoundS"]; Th56max = e56d["thetaBoundS"];
check["B7: (I2) the strip Sigma2 = [201 + 5/32, 201 + 43/64] lies in the Tier S pointwise ranges of both charts (E4&E5 [-111/64, 47/64] + 201, E5&E6 [-61/32, 19/32] + 203)",
  e45d["rangeSWidened"] == {-111/64, 47/64} && e56d["rangeSWidened"] == {-61/32, 19/32} && 201 - 111/64 <= 6437/32 && 12907/64 <= 201 + 47/64 &&
   203 - 61/32 <= 6437/32 && 12907/64 <= 203 + 19/32 && Th45max <= 1/3 && Th56max <= 1/3];
check["B7: (I2) on Sigma2 the E4&E5 top labels are defined: |lamEx| >= e^{(5/32) 8 - Theta_max} > 1/4 at the lower end (t = 8)", rDown[expLo[5/4 - Th45max]] > 1/4];
check["B7: (I2) on Sigma2 the E5&E6 bottom labels are defined and no E5&E6 collision occurs: |m| <= e^{Theta_max/2} e^{(-85/64) 4} < 1/4, |lamEx| <= e^{Theta_max} e^{(-85/64) 8} < 4/27 (upper end, t = 8)",
  rUp[expUp[Th56max/2 - 85/16]] < 1/4 && rUp[expUp[Th56max - 85/8]] < 4/27];
check["B7: (I2) for every S in W* (S2 in (201, 201 + 43/64]) the quintic arm changes chart (E4&E5 -> E5&E6) at max(S2, hQ), hQ = 201 + 5/32 (rest.m), which lies in Sigma2",
  hQ === 6437/32 && wstar["S2"][[1 ;; 2]] === {201, 12907/64} && 6437/32 <= Max[201, hQ] && Max[12907/64, hQ] <= 12907/64];
control["B7: the claim that the E4&E5 top labels are defined at the offset -1/4 (level 200 + 3/4) is refuted: there, at t = 8, |lamEx| <= e^{-2 + Theta_max} < 1/4",
  rUp[expUp[-2 + Th45max]] < 1/4];

(* ======================================================================================================================== *)
idSection["B8  the record data/ident-b.m"];
recB = <|"agent" -> "w5-ident (E8 workflow lr8d5, D6)", "script" -> "ident-b.wls", "scriptSha256" -> idHash[First[$ScriptCommandLine]], "scripts" -> <|"ident-b.wls" -> idHash[First[$ScriptCommandLine]], "ident-lib.wl" -> idHash[FileNameJoin[{idDir, "ident-lib.wl"}]], "d3qi-lib.wl" -> idHash[FileNameJoin[{idDir, "d3qi-lib.wl"}]], "d3qi-maj.wl" -> idHash[FileNameJoin[{idDir, "d3qi-maj.wl"}]]|>, "tD" -> 8,
   "I1" -> <|"line" -> L0I1, "offsets" -> {oE, oP}, "U" -> "a1 Q1 e^{ell_E2E1/2}", "rA" -> rA1, "rB" -> rB1, "margin" -> 2 - rA1 - rB1,
     "bigRootMargin" -> 1 - tauE - (1 + rB1) sqP, "strip" -> {12807/64, 3227/16}, "values" -> <|"ThetaE2E1" -> ThE, "tau" -> tauE, "beta" -> betaE, "kappa" -> KkE,
       "w" -> wE, "yMinusHalf" -> hE, "ThetaP1" -> ThP, "c" -> CP, "cyMinusHalf" -> CyP, "m" -> mP|>|>,
   "I2" -> <|"line" -> L0I2, "offsets" -> {o45, o56}, "U" -> "B1 p1 e^{ell_E4E5/2}", "rA" -> rA2, "rB" -> rB2, "margin" -> 2 - rA2 - rB2,
     "bigRootMargin" -> (1 - rA2)/rat45F - (1 + rB2), "strip" -> {6437/32, 12907/64}, "values" -> <|"ThetaE4E5" -> Th45, "X3" -> P3F, "W" -> PWF, "ratio45" -> rat45F,
       "w" -> wF, "yMinusHalf" -> hF, "ThetaE5E6" -> Th56, "cprime" -> KcG, "cprimeYMinusHalf" -> KchG, "q" -> qFG, "m" -> mG, "kappa2" -> K2|>|>,
   "inputs" -> Association[(#[[1]] -> #[[3]]) & /@ inputsB],
   "note" -> "(I1), (I2) of LR8/b1 section 2 for all t >= 8, certified on the lines L = 201 and L = 201 + 1/2 and extended to the Tier S overlap strips by continuity (REPORT.txt section 3)"|>;
outB = FileNameJoin[{idDir, "data", "ident-b.m"}];
If[! Global`pkgDirectoryQ[FileNameJoin[{idDir, "data"}]], Global`pkgCreateDirectory[FileNameJoin[{idDir, "data"}]]];
recB["status"] = If[idAllOK[], "CERTIFIED", "FAILED"];
Global`pkgPut[recB, outB];
check["B8: data/ident-b.m written and read back (status " <> recB["status"] <> ", rA, rB of (I1), (I2))",
  Module[{r = Global`pkgGet[outB]}, r["I1"]["rA"] === rA1 && r["I2"]["rB"] === rB2 && r["status"] === recB["status"]]];
If[! idAllOK[], recB["status"] = "FAILED"; Global`pkgPut[recB, outB]];
Print["  wrote ", outB, " (", Global`pkgFileByteCount[outB], " bytes), status ", recB["status"], ", sha256 ", idHash[outB]];
idSummaryExit[];
