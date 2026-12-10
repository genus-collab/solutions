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
(* ident-c.wls -- agent w5-ident (E8 large radius, workflow lr8d5, task D6), 18 Oct 2026.
   CERTIFICATE FOR THE LABEL IDENTIFICATION (I4) OF LR8/b1 SECTION 2, for all t >= 8 (Tier S), and the CHECK of (I3) (w5-band's end matching):
     (I4) quintic arm, 206 < L < 210: the root labelled t_k by the E6&E7 chart (A3, LR8D4/d3-a3: deflation + Hessian-root Moebius chart,
          f_{k+1} = b1 E1 M(u_k), M(u) = S (u + c1)/(1 + c2 u), u_k the roots of u^4 - u^3 - lamEx) is the root labelled v_{k+2} by the p7 chart
          (A4, LR8D4/d3-a4: the critical-value-rescaled model u^5 - u^4 + lam, true roots v_i = u_i e^{phi_i}), k = 0..3.
     Labels (LR8/a2, LR8/b1): A3 top t_k = the root of u^4 - u^3 = lamEx near nu_k = e^{(log lamEx + 2 pi i k)/4} (|lamEx| > 27/256);
     A4 bottom v_{j+2} = y(mu_j), the root of u^4 (1 - u) = lam near mu_j = e^{(log lam + 2 pi i j)/4} (|lam| < 256/3125); log lamEx = ell_E67 +
     theta_E67, log lam = ell_p7 + theta_p7 (the exact charts).
   Method: on the line L = 207 (E6&E7 offset 1, p7 offset -3), U_k := b1 Q7 e^{ell_E67/4} i^k (e^{ell_p7/4} = Q7 e^{ell_E67/4} EXACTLY):
     F_k/U_k = (b2/b1^2) mu S e^{theta_E67/4} (u_k/nu_k) (1 + c1/u_k)/(1 + c2 u_k),   G_k/U_k = (y(mu_k)/mu_k) e^{theta_p7/4} e^{phi},
   so |F_k/U_k - 1| <= rA, |G_j/U_k - i^{j-k}| <= rB, and rA + rB < sqrt 2 forces G_k = F_k; the p7 big root is excluded by its modulus.  The
   identification extends to the strip [206, 207 + 7/16] by continuity (REPORT.txt section 3).  Inputs: the stored certified data of
   LR8D4/d3-a3 (Tier S maxima over the Tier S region; Tier X majorant Functions for the sharper pointwise variant) and LR8D4/d3-a4 (Theta and
   PhiBar Functions); this agent's monomial evaluator supOff (cross-checked against d3qi-lib's supB in ident-b.wls).
   (I3): band.m (w5-band, CERTIFIED) re-read and checked: the two end matchings, their margins, ranges, labels and the switch levels.
   Writes data/ident-c.m (status CERTIFIED only if every check and control passes). *)
idDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];
Print["ident-c.wls  ", DateString[], "   script sha256 ", idHash[First[$ScriptCommandLine]]];
d4 = idR8 <> "/lr8d4";

inputsC = {
   {"LR8D4/d3-a3/data/local-E6E7.m", d4 <> "/d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   {"LR8D4/d3-a4/data/local-p7.m", d4 <> "/d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   {"LR8D4/d3-asm/data/d8asm-a.m", d4 <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   {"LR8/a1/e8-corners.m", idR8 <> "/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   {"LR8/b1/e8-M.m (the canonical chart)", idR8 <> "/lr8/b1/e8-M.m", "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d"},
   {"LR8D5/w5-band/data/band.m", idLR8D5 <> "/w5-band/data/band.m", "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"},
   {"LR8D5/w5-rest/data/rest.m", idLR8D5 <> "/w5-rest/data/rest.m", "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc69"},
   {"LR8D4/d3-quint/data/local-E5E6.m", d4 <> "/d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   {"P/scripts/data/e8/e8-group-data.m", idProj <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"}};
hashOK = Table[idHash[in[[2]]] === in[[3]], {in, inputsC}];
If[! AllTrue[hashOK, TrueQ], Print["FAIL  C0: input hash mismatch BEFORE reading (fail-closed): ", Pick[inputsC[[All, 1]], hashOK, False]]; Print["SOME CHECKS FAILED"]; Exit[1]];

idSection["C0  inputs (sha256 checked before reading), statuses, the exact scale relation"];
Do[check["C0: sha256 of " <> inputsC[[i, 1]] <> " = " <> StringTake[inputsC[[i, 3]], 8] <> "... (checked before the file was read)", hashOK[[i]]], {i, Length[inputsC]}];
control["C0: a wrong expected hash (last hex digit changed) is refused", idHash[inputsC[[1, 2]]] =!= StringDrop[inputsC[[1, 3]], -1] <> "0"];
e67 = Global`pkgGet[inputsC[[1, 2]]]; p7 = Global`pkgGet[inputsC[[2, 2]]]; asm = Global`pkgGet[inputsC[[3, 2]]]; corners = Global`pkgGet[inputsC[[4, 2]]]; bM = Global`pkgGet[inputsC[[5, 2]]];
band = Global`pkgGet[inputsC[[6, 2]]]; rest = Global`pkgGet[inputsC[[7, 2]]]; e56d = Global`pkgGet[inputsC[[8, 2]]]; gd8 = Global`pkgGet[inputsC[[9, 2]]];
marks = "marks" /. gd8; ddE8 = {2, 1, 1, 2, 1, 1, 1, 3};
check["C0: local-E6E7.m and local-p7.m have status CERTIFIED-LOCAL and tD = 8; band.m and rest.m have status CERTIFIED and tD = 8",
  e67["status"] === "CERTIFIED-LOCAL" && e67["tD"] === 8 && p7["status"] === "CERTIFIED-LOCAL" && p7["tD"] === 8 &&
   band["status"] === "CERTIFIED" && band["tD"] === 8 && rest["status"] === "CERTIFIED" && rest["tD"] === 8];
cRow[nm_] := corners["corners"][nm];
check["C0: varpi_p7 - varpi_E6E7 = 4 alpha_7 (corner table), levels 210 - 206 = 4 = 4 <alpha_7, d>, phases (-119/12 + 587/60) = -2/15 = 4 (-marks_7/60): e^{ell_p7/4} = Q7 e^{ell_E6E7/4} EXACTLY",
  cRow["p7"]["varpi"] - cRow["E6&E7"]["varpi"] === 4 UnitVector[8, 7] && cRow["p7"]["level"] - cRow["E6&E7"]["level"] == 4 &&
   cRow["p7"]["phaseOverPi"] - cRow["E6&E7"]["phaseOverPi"] == -2/15 && 4 ddE8[[7]] == 4 && 4 (-marks[[7]]/60) == -2/15];
check["C0: varpi_E6E7 - varpi_E5E6 = 3 alpha_6, levels 206 - 203 = 3, phases -3/20 = 3 (-marks_6/60) (the scale relation of (I3), e^{ell_E6E7/3} = Q6 e^{ell_E5E6/3})",
  cRow["E6&E7"]["varpi"] - cRow["E5&E6"]["varpi"] === 3 UnitVector[8, 6] && cRow["E6&E7"]["level"] - cRow["E5&E6"]["level"] == 3 &&
   cRow["E6&E7"]["phaseOverPi"] - cRow["E5&E6"]["phaseOverPi"] == -3/20 && 3 (-marks[[6]]/60) == -3/20];
check["C0: the model data: A3 at E6&E7 (lambda* = -27/256), A4 at p7 (lambda* = 256/3125); the A3 discriminant Disc_u(u^4 - u^3 - lam) vanishes only at lam = 0, -27/256, the A4 Disc_u(u^5 - u^4 + lam) only at lam = 0, 256/3125",
  Factor[Discriminant[uu^4 - uu^3 - lm, uu]] === Factor[-lm^2 (256 lm + 27)] && Factor[Discriminant[uu^5 - uu^4 + lm, uu]] === Factor[lm^3 (3125 lm - 256)]];

(* ======================================================================================================================== *)
oE67 = 1; oP7 = -3; L0I4 = 207;
idSection["C1  (I4), E6&E7 side: the A3 chart, Tier S, at the offset 1 (level 207), all t >= 8"];
check["C1: the line L = 207 lies in the Tier S usable overlap [206, 207 + 7/16] of E6&E7 and p7 (d8asm-a.m handovers), at the E6&E7 offset 1 and the p7 offset -3",
  asm["handovers"]["quintic E6E7->p7"]["S"] === {206, 3319/16} && 206 <= L0I4 <= 3319/16 && L0I4 - 206 == oE67 && L0I4 - 210 == oP7];
check["C1: the Tier S region of local-E6E7.m: pointwise offsets [-2, 3/2]; its corner (epD, yh = 1, yu = yuD) dominates every point of the offsets [0, 23/16] (the strip) for t >= 8: ep <= e^{-4} <= epD = 229/12500, yh <= 1, yu = e^{-(2 - o) t} <= e^{-9/2} <= yuD",
  e67["rangeS"]["pointwise"] === {-2, 3/2} && e67["regionCorners"]["S"][[1]] === 229/12500 && 229/12500 >= expUp[-4] && e67["regionCorners"]["S"][[2]] === 1 &&
   e67["regionCorners"]["S"][[3]] >= expUp[-9/2]];
vS = e67["validityS"];
mx[k_] := vS[k]["max"];
check["C1: the Tier S maxima (valid at every point of the Tier S region, all t >= 8) satisfy the Tier S thresholds: |b1 - 1|, |b2 - 1|, |mu - 1| <= 1/8, X1, X2 <= 1/2, Theta <= 1/3, and thetaBoundS >= the Theta maximum",
  mx["eB1"] <= 1/8 && mx["eB2"] <= 1/8 && mx["mu"] <= 1/8 && mx["X1"] <= 1/2 && mx["X2"] <= 1/2 && mx["Theta"] <= 1/3 && e67["thetaBoundS"] >= mx["Theta"] &&
   vS["eB1"]["threshold"] === 1/8 && vS["X1"]["threshold"] === 1/2 && vS["Theta"]["threshold"] === 1/3];
ThS = e67["thetaBoundS"];
eB1M = mx["eB1"]; eB2M = mx["eB2"]; muM = mx["mu"]; SM = mx["S-1"]; X1M = mx["X1"]; X2M = mx["X2"];
(* the A3 top label: u = nu (1 - 1/u)^(-1/4) on D = {|u/nu - 1| <= eps}; |nu| = |lamEx|^(1/4) >= (y e^{-Theta})^(1/4) >= e^{(8 o - Theta)/4} *)
epsT0 = 1/20;
nuLo = root4Lo[expLo[8 oE67 - ThS]];
zT = rUp[1/(nuLo (1 - epsT0))];
epsT = rUp[inv4Up[zT] - 1];
lipT = rUp[(zT/(4 (1 - epsT0))) inv54Up[zT]];
Print["    |nu| >= ", sciI[nuLo], ",  |1/u| <= ", sciI[zT], " on D,  image |u/nu - 1| <= ", sciI[epsT], ",  Lipschitz <= ", sciI[lipT]];
check["C1: for every t >= 8 and every point of the line, T(u) = nu (1 - 1/u)^(-1/4) maps {|u/nu - 1| <= 1/20} into {|u/nu - 1| <= epsT} (epsT <= 1/20) and is a contraction: the A3 top label t_k is its fixed point for nu = nu_k",
  zT < 1 && epsT <= epsT0 && lipT < 1];
dB = rUp[(1 + eB2M) rUp[1/(1 - eB1M)]^2 - 1];                 (* >= |b2/b1^2 - 1| *)
rA4 = rUp[(1 + dB) (1 + muM) (1 + SM) expUp[rUp[ThS/4]] (1 + epsT) (1 + X1M) rUp[1/(1 - X2M)] - 1];
Print["    Tier S maxima: |b1 - 1| <= ", sciI[eB1M], ", |b2 - 1| <= ", sciI[eB2M], ", |mu - 1| <= ", sciI[muM], ", |S - 1| <= ", sciI[SM], ", X1 <= ", sciI[X1M], ", X2 <= ", sciI[X2M],
  ", Theta <= ", sciI[ThS]];
Print["    rA (from the Tier S maxima) = ", sciI[rA4]];
(* the sharper pointwise variant: the Tier X majorant Functions of local-E6E7.m (tri-polys, valid on the Tier X region, which contains every
   point of offset 1 for t >= 8) evaluated at the offset 1 for all t >= 8 by supOff *)
fS1 = e67["chart"]["Sminus1"]; fc1 = e67["chart"]["c1"]; fc2 = e67["chart"]["c2"]; fmu = e67["aux"]["muMinus1"]; fThS = e67["ThetaS"];
SmP = supOff[fnYD[fS1], oE67, 8]; muP = supOff[fnYD[fmu], oE67, 8]; ThSP = supOff[fnYD[fThS], oE67, 8];
c1yP = supOff[fnYD[fc1] yv^(-1/4), oE67, 8];                 (* >= |c1| y^{-1/4} *)
c2yP = supOff[fnYD[fc2] yv^(1/4), oE67, 8];                  (* >= |c2| y^{1/4} *)
check["C1: the pointwise evaluations at the offset 1 are admissible (every monomial non-increasing in t there) and below the Tier S maxima: |S - 1|, |mu - 1|, Theta",
  FreeQ[{SmP, muP, ThSP, c1yP, c2yP}, $Failed] && SmP <= SM && muP <= muM && ThSP <= ThS];
X1P = rUp[c1yP expUp[rUp[ThSP/4]]/(1 - epsT)];               (* >= |c1/u_k|: |u_k| >= |nu|(1 - epsT), |nu| >= y^{1/4} e^{-Theta/4} *)
X2P = rUp[c2yP expUp[rUp[ThSP/4]] (1 + epsT)];               (* >= |c2 u_k|: |u_k| <= |nu|(1 + epsT), |nu| <= y^{1/4} e^{Theta/4} *)
rA4p = If[FreeQ[{SmP, muP, ThSP, X1P, X2P}, $Failed] && X2P < 1,
   rUp[(1 + dB) (1 + muP) (1 + SmP) expUp[rUp[ThSP/4]] (1 + epsT) (1 + X1P) rUp[1/(1 - X2P)] - 1], $Failed];
Print["    pointwise at the offset 1: |S - 1| <= ", sciI[SmP], ", |mu - 1| <= ", sciI[muP], ", Theta <= ", sciI[ThSP], ", |c1/u| <= ", sciI[X1P], ", |c2 u| <= ", sciI[X2P],
  ";  rA (pointwise) = ", If[rA4p === $Failed, "FAILED", sciI[rA4p]]];
check["C1: the pointwise radius is finite and not larger than the radius from the maxima", rA4p =!= $Failed && rA4p <= rA4];

idSection["C2  (I4), p7 side: the A4 chart (theta constant along the fibre), at the offset -3 (level 207), all t >= 8"];
check["C2: the certified set of local-p7.m contains the offset -3 and the strip offsets [-4, -41/16] (pointwise range [-4, oo), all t >= 8)",
  p7["range"]["pointwise"] === {-4, Infinity} && -4 <= oP7 && -41/16 <= Infinity];
ThP7 = supOff[fnYD[p7["Theta"]], oP7, 8];
PhB = supOff[fnYD[p7["PhiBar"]], oP7, 8];
check["C2: Theta_p7 and PhiBar_p7 evaluated at the offset -3 for all t >= 8 (admissible: every monomial non-increasing in t; PhiBar has the terms delta, (delta^4/y)^(1/4), ...), below the stored t-independent bounds",
  ThP7 =!= $Failed && PhB =!= $Failed && ThP7 <= p7["thetaBound"] && PhB <= p7["phiBound"]];
check["C2: the offset -3 lies in the certified set yh = delta^4/y <= e^{1/2} for all t >= 8 (yh = e^{-(4 + o) t} = e^{-t})", 4 + oP7 > 0];
(* the A4 bottom label: u = mu (1 - u)^(-1/4) on {|u/mu - 1| <= epsB}; |mu| = |lam|^(1/4) <= (y e^{Theta})^(1/4) <= e^{(8 o + Theta)/4} *)
epsB0 = 1/100;
muUp = root4Up[expUp[8 oP7 + ThP7]];
zB = rUp[muUp (1 + epsB0)];
epsB = rUp[inv4Up[zB] - 1];
lipB = rUp[(muUp/4) inv54Up[zB]];
lamUp = rUp[expUp[8 oP7 + ThP7]];
Print["    Theta_p7 <= ", sciI[ThP7], ",  PhiBar <= ", sciI[PhB], ",  |mu| <= ", sciI[muUp], ",  image |u/mu - 1| <= ", sciI[epsB], ",  Lipschitz <= ", sciI[lipB]];
check["C2: for every t >= 8, u -> mu (1 - u)^(-1/4) maps {|u/mu - 1| <= 1/100} into {|u/mu - 1| <= epsB} and contracts: the A4 bottom label v_{j+2} = y(mu_j) is its fixed point for mu = mu_j",
  zB < 1 && epsB <= epsB0 && lipB < 1];
rB4 = rUp[(1 + epsB) expUp[rUp[ThP7/4]] expUp[PhB] - 1];
Print["    rB = ", sciI[rB4]];
(* the big model root u1 of u^5 - u^4 + lam: u = 1 - lam/u^4 maps |u - 1| <= 2|lam| into itself if (1 - 2|lam|)^4 >= 1/2; it is the model
   root of the p7 label v1 (the largest root) *)
check["C2: the big model root lies in |u - 1| <= 2|lam| (|lam| <= " <> sciI[lamUp] <> ", (1 - 2|lam|)^4 >= 1/2, contraction 4|lam|/(1 - 2|lam|)^5 < 1)",
  (1 - 2 lamUp)^4 >= 1/2 && 4 lamUp/(1 - 2 lamUp)^5 < 1];

idSection["C3  (I4): t_k (E6&E7) = v_{k+2} (p7), k = 0..3, at L = 207, all heights, all t >= 8; controls"];
check["C3: rA + rB < sqrt 2 = min |i^m - 1| (m = 1, 2, 3): the p7 root of label v_{j+2}, j != k, lies in |e/U_k - i^{j-k}| <= rB, disjoint from |e/U_k - 1| <= rA",
  (rA4 + rB4)^2 < 2];
bigLow = rDown[(1 - 2 lamUp) expLo[-PhB] expLo[6]];         (* |G_big/U_k| >= |u1| e^{-PhiBar}/|Q7 e^{ell_E67/4}|, |Q7 e^{ell_E67/4}| = e^{-3t/4} <= e^{-6} *)
check["C3: the p7 big root (label v1) is excluded: |G_big/U| >= (1 - 2|lam|) e^{-PhiBar} e^{6} > 1 + rA (|Q7 e^{ell_E67/4}| = e^{-t + t/4} at the offset 1)", bigLow > 1 + rA4];
check["C3: with the pointwise radius the margin is larger: rA (pointwise) + rB < sqrt 2", rA4p =!= $Failed && (rA4p + rB4)^2 < 2];
Print["    margins: sqrt 2 - (rA + rB) = ", sciI[N[Sqrt[2], 30] - rA4 - rB4], " (maxima), ", If[rA4p === $Failed, "-", sciI[N[Sqrt[2], 30] - rA4p - rB4]], " (pointwise);  |G_big/U| >= ", sciI[bigLow]];
control["C3 (wrong identification): t_k = v_{k+3} (labels shifted by one) is impossible: it would need |i - 1| = sqrt 2 <= rA + rB", ! (2 <= (rA4 + rB4)^2)];
control["C3 (wrong identification): t_k = v_{k+4} (shifted by two) is impossible: it would need |-1 - 1| = 2 <= rA + rB", ! (2 <= rA4 + rB4)];
control["C3 (wrong identification): t_k = v_{k+5} (shifted by three) is impossible: |-i - 1| = sqrt 2 <= rA + rB is false", ! (2 <= (rA4 + rB4)^2)];
control["C3 (wrong identification): t_k = v1 (the p7 big root) is impossible: |G_big/U| > 1 + rA", bigLow > 1 + rA4];
control["C3 (wrong scale): with e^{ell_p7/4} = e^{ell_E67/4} (the factor Q7 dropped) the p7 label root would lie in |e/U'| >= (1 - rB) e^{t} > 1 + rA",
  (1 - rB4) expLo[8] > 1 + rA4];
control["C3: the claim that the A3 top-label contraction applies at the E6&E7 offset -1/4 (level 205.75) for t = 8 is refuted: there |nu| <= e^{(-2 + Theta)/4} and 1/(|nu|(1 - 1/20)) > 1",
  rDown[1/(root4Up[expUp[-2 + ThS]] (1 - epsT0))] > 1];
control["C3: the claim that the A4 bottom-label contraction applies at the p7 offset 0 (level 210) is refuted: there |mu| >= e^{-Theta/4} and |mu| (1 + 1/100) >= 1",
  rDown[root4Lo[expLo[-ThP7]] (1 + epsB0)] >= 1];
(* a dropped-factor control: without the factor (1 + epsT) of the model correction u_k/nu_k the radius would be smaller than the
   certified LOWER bound of |u_k/nu_k - 1| itself: |u/nu - 1| = |(1 - 1/u)^(-1/4) - 1| >= (1/4)|1/u| - (5/32)|1/u|^2 (1 - |1/u|)^(-9/4) > 0, and
   |1/u| >= 1/(|nu| (1 + epsT)) with |nu| <= e^{(8 + Theta)/4} at t = 8: the model correction is a genuine term of rA (NUM-free) *)
Module[{uInvLo = rDown[1/(root4Up[expUp[8 oE67 + ThS]] (1 + epsT))], lowCorr},
  lowCorr = rDown[uInvLo/4 - (5/32) zT^2 rUp[1/root4Lo[1 - zT]]^9];
  Print["    the model correction at t = 8: |u_k/nu_k - 1| >= ", sciI[lowCorr], " (> 0), against epsT = ", sciI[epsT]];
  control["C3 (model term needed): the claim u_k = nu_k exactly (no model correction, |u_k/nu_k - 1| = 0) is refuted at t = 8: |u_k/nu_k - 1| >= " <> sciI[lowCorr], lowCorr > 0]];

idSection["C4  the strip [206, 207 + 7/16]: both labellings defined and holomorphic, the arm roots distinct, the canonical chart switches inside (all t >= 8)"];
check["C4: the strip [206, 207 + 7/16] = the Tier S usable overlap: E6&E7 offsets [0, 23/16] inside its Tier S pointwise range [-2, 3/2] (usable end 23/16), p7 offsets [-4, -41/16] inside [-4, oo)",
  e67["rangeS"]["cauchy"] === {-31/16, 23/16} && 0 >= -2 && 23/16 <= 3/2 && p7["range"]["pointwise"][[1]] === -4];
check["C4: on the strip the E6&E7 top labels are defined: |lamEx| >= y e^{-Theta} >= e^{-Theta_S} > 27/256 (offset >= 0), so the four A3 top branches t_k are holomorphic in log lamEx and pairwise distinct (the A3 model's only finite branch points are lam = 0, -27/256)",
  rDown[expLo[-ThS]] > 27/256];
check["C4: on the strip the p7 bottom labels are defined: |lam| <= e^{-(41/16) 8 + Theta_p7} < 256/3125 at the upper end (t = 8; decreasing in t), so the four bottom branches y(mu_j) are holomorphic in log lam (|mu| < (256/3125)^(1/4)); also |lam| < 10^-8 (d3-a4's bottom piece)",
  rUp[expUp[-41/2 + ThP7]] < 256/3125 && rUp[expUp[-41/2 + ThP7]] < 10^-8];
check["C4: no collision of the quintic arm on the strip: E6&E7's only collision f2 = f3 is at lamEx = -27/256 (excluded: |lamEx| > 27/256), p7's only collision f1 = f2 at lambda_c (|lam| = 256/3125, excluded)",
  rDown[expLo[-ThS]] > 27/256 && rUp[expUp[-41/2 + ThP7]] < 256/3125];
wstar = rest["admissibleSplits"]["admissible"];
check["C4: for every S in W* (rest.m: S6 in (206, 207 + 7/16]) the quintic arm changes chart (E6&E7 -> p7) at S6, which lies in the strip",
  wstar["S6"][[1 ;; 2]] === {206, 3319/16} && 206 <= 206 && 3319/16 <= 3319/16];
check["C4: (I4) is the statement of LR8/b1's canonical chart: E6&E7 top (t0, t3, t1, t2) at (f2, f3, f4, f5) and p7 bottom (v1, v2, v5, v3, v4) at (f1, .., f5) give t_k <-> v_{k+2} for k = 0..3 (e8-M.m charts)",
  Module[{tE = bM["charts"]["E6&E7"][[2]], bP = bM["charts"]["p7"][[1]]}, tE === {0, 3, 1, 2} && bP === {1, 2, 5, 3, 4} &&
    AllTrue[Range[4], bP[[# + 1]] == tE[[#]] + 2 &]]];
control["C4: the claim that the strip extends down to the level 204 (E6&E7 offset -2) is refuted: there |lamEx| <= e^{-16 + Theta_S} < 27/256 at t = 8, outside the top labels' domain",
  rUp[expUp[-16 + ThS]] < 27/256];

(* ======================================================================================================================== *)
idSection["C5  (I3): the check of w5-band's end matching (band.m)"];
bm = band["matching"]; bmx = band["maxima"];
check["C5: band.m: the band [203 + 1/2, 204 + 1/2], certified on [203 + 7/16, 204 + 9/16] for all t >= 8 (t_band = 8), normalisation lambda = Lambda/kappa_E5E6",
  band["band"]["levels"] === {407/2, 409/2} && band["band"]["certifiedLevels"] === {3255/16, 3273/16} && band["tD"] === 8];
check["C5: band.m was written by band-b.wls of the frozen code (scripts: band-b.wls 9bdb2576...) and the run log of record passes the audit (ALL CHECKS PASSED, no FAIL line)",
  band["scripts"]["band-b.wls"] === idHash[idLR8D5 <> "/w5-band/band-b.wls"] === "9bdb25761cecc24d652dfb871a5e744c8fb62a0190e09b3c9f4bc8adcf72d23d" &&
   idLogOK[idLR8D5 <> "/w5-band/logs/band-b.log"]];
check["C5: the lower matching levels [203 + 7/16, 203 + 17/32] lie in E5&E6's Tier S pointwise range [203 - 61/32, 203 + 19/32] and end at its usable end 203 + 17/32; the upper matching levels [204 + 1/16, 204 + 9/16] lie in E6&E7's Tier S pointwise range [204, 207 + 1/2] and start at its usable start 204 + 1/16",
  bm["lower"]["overlapLevels"] === {3255/16, 6513/32} && e56d["rangeSWidened"] === {-61/32, 19/32} && 203 - 61/32 <= 3255/16 && 6513/32 <= 203 + 19/32 &&
   e56d["rangeS"][[2]] + 203 === 6513/32 && bm["upper"]["overlapLevels"] === {3265/16, 3273/16} && 206 + e67["rangeS"]["pointwise"][[1]] <= 3265/16 &&
   3273/16 <= 206 + e67["rangeS"]["pointwise"][[2]] && 206 + e67["rangeS"]["cauchy"][[1]] === 3265/16];
check["C5: the margins: dq + rB < sqrt 3 (lower) and dhi + rB < sqrt 3 (upper) as stored; independently from the separate maxima: (dqMax + rBmax)^2 < 3, (dhiMax + rBmax)^2 < 3",
  bm["lower"]["dqrBMax"]^2 < 3 && bm["upper"]["dhirBMax"]^2 < 3 && (bm["lower"]["dqMax"] + bmx["rB"])^2 < 3 && (bm["upper"]["dhiMax"] + bmx["rB"])^2 < 3];
check["C5: v1 of E6&E7 is f2 (|M(u1)| >= MbigLower > tripleUpper >= every triple root of Pn)", bm["upper"]["MbigLower"] > bm["upper"]["tripleUpper"]];
check["C5: the E6&E7 Tier S constants used by the band (Theta, |S - 1|, X1, X2) are those of local-E6E7.m (cross-file consistency)",
  bm["upper"]["E6E7constants"]["thB"] === e67["thetaBoundS"] && bm["upper"]["E6E7constants"]["Sm1"] === mx["S-1"] && bm["upper"]["E6E7constants"]["X1"] === mx["X1"] &&
   bm["upper"]["E6E7constants"]["X2"] === mx["X2"]];
check["C5: the switch levels of the quintic arm in B_p1 lie in the matching intervals for every S in W*: E5&E6 -> band at max(S4, 203 + 1/2) in [203 + 1/2, 203 + 17/32] (S4 in (203, 203 + 17/32]), band -> E6&E7 at min(S5, 204 + 1/2) in [204 + 1/16, 204 + 1/2] (S5 in [204 + 1/16, 206 - 5/16])",
  wstar["S4"][[1 ;; 2]] === {203, 6513/32} && wstar["S5"][[1 ;; 2]] === {3265/16, 3291/16} && 3255/16 <= 407/2 && 6513/32 <= 6513/32 && 3265/16 <= 3265/16 && 409/2 <= 3273/16];
check["C5: the band's labels: E5&E6's top label t_k = sector k, E6&E7's bottom label v_{k+2} = sector k, hence (I3) t_k = v_{k+2}; and LR8/b1's canonical chart for 203 < L < 206 (E5&E6 top (t2, t0, t1) at (f3, f4, f5), E6&E7 bottom (v1, v4, v2, v3) at (f2, .., f5)) gives t_k <-> v_{k+2}",
  StringContainsQ[band["labels"]["E5E6"], "sector k = t_k"] && StringContainsQ[band["labels"]["E6E7"], "sector k = v_{k+2}"] &&
   Module[{tA = bM["charts"]["E5&E6"][[2]], bB = bM["charts"]["E6&E7"][[1]]}, tA === {2, 0, 1} && bB === {1, 4, 2, 3} && AllTrue[Range[3], bB[[# + 1]] == tA[[#]] + 2 &]]];
check["C5: the band strip [203 + 7/16, 204 + 9/16] (one interval: connected) contains both matching intervals, on which the sector roots are holomorphic (band.m statement v)",
  3255/16 <= 3255/16 && 6513/32 <= 3273/16 && 3265/16 >= 3255/16 && 3273/16 <= 3273/16 && StringContainsQ[band["statements"]["v"], "(I3)"]];
control["C5 (wrong identification across the band): t_k = v_{k+3} would need sqrt 3 <= dq + rB at the lower end or sqrt 3 <= dhi + rB at the upper end: refuted",
  ! (3 <= bm["lower"]["dqrBMax"]^2) && ! (3 <= bm["upper"]["dhirBMax"]^2)];
control["C5: the claim that the lower matching would also cover a split S4 = 203 + 9/16 (beyond E5&E6's usable end) is refuted: 203 + 9/16 > 203 + 17/32", 203 + 9/16 > 6513/32];

(* ======================================================================================================================== *)
idSection["C6  the record data/ident-c.m"];
recC = <|"agent" -> "w5-ident (E8 workflow lr8d5, D6)", "script" -> "ident-c.wls", "scriptSha256" -> idHash[First[$ScriptCommandLine]], "scripts" -> <|"ident-c.wls" -> idHash[First[$ScriptCommandLine]], "ident-lib.wl" -> idHash[FileNameJoin[{idDir, "ident-lib.wl"}]]|>, "tD" -> 8,
   "I4" -> <|"line" -> L0I4, "offsets" -> {oE67, oP7}, "U" -> "b1 Q7 e^{ell_E67/4} i^k", "rA" -> rA4, "rApointwise" -> rA4p, "rB" -> rB4, "marginSqrt2" -> N[Sqrt[2], 20] - rA4 - rB4,
     "bigRootLowerBound" -> bigLow, "strip" -> {206, 3319/16}, "values" -> <|"ThetaS" -> ThS, "eB1" -> eB1M, "eB2" -> eB2M, "mu" -> muM, "Sminus1" -> SM, "X1" -> X1M, "X2" -> X2M,
       "nuLower" -> nuLo, "epsTop" -> epsT, "pointwise" -> <|"Sminus1" -> SmP, "mu" -> muP, "ThetaS" -> ThSP, "c1OverU" -> X1P, "c2U" -> X2P|>,
       "ThetaP7" -> ThP7, "PhiBarP7" -> PhB, "muUpper" -> muUp, "epsBottom" -> epsB|>|>,
   "I3check" -> <|"band" -> "w5-band band.m 27c63c4c (CERTIFIED)", "lower" -> bm["lower"]["overlapLevels"], "upper" -> bm["upper"]["overlapLevels"],
     "dqrB" -> bm["lower"]["dqrBMax"], "dhirB" -> bm["upper"]["dhirBMax"], "labels" -> "t_k (E5&E6) = sector k = v_{k+2} (E6&E7)"|>,
   "inputs" -> Association[(#[[1]] -> #[[3]]) & /@ inputsC],
   "note" -> "(I4) of LR8/b1 section 2 for all t >= 8 on the line L = 207 and by continuity on [206, 207 + 7/16]; (I3) = w5-band's certified end matching, checked here (REPORT.txt section 3)"|>;
outC = FileNameJoin[{idDir, "data", "ident-c.m"}];
If[! Global`pkgDirectoryQ[FileNameJoin[{idDir, "data"}]], Global`pkgCreateDirectory[FileNameJoin[{idDir, "data"}]]];
recC["status"] = If[idAllOK[], "CERTIFIED", "FAILED"];
Global`pkgPut[recC, outC];
check["C6: data/ident-c.m written and read back (status " <> recC["status"] <> ")", Module[{r = Global`pkgGet[outC]}, r["I4"]["rA"] === rA4 && r["status"] === recC["status"]]];
If[! idAllOK[], recC["status"] = "FAILED"; Global`pkgPut[recC, outC]];
Print["  wrote ", outC, " (", Global`pkgFileByteCount[outC], " bytes), status ", recC["status"], ", sha256 ", idHash[outC]];
idSummaryExit[];
