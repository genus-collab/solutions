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
(* ident-d.wls -- agent w5-ident (E8, workflow lr8d5, D6), 18 Oct 2026.  NUMERICAL SANITY CHECK (NOT PART OF ANY PROOF) of the certificates
   ident-b.wls ((I1), (I2)) and ident-c.wls ((I4)): at TRUE upper-sheet fibre points (base system and node equation iterated at 60 digits by
   the sanity functions of d3qi-lib.wl: sigma_i from the full orbit sums, the Levi remainders R_i), on the lines of the certificates
   (L = 201, 201 + 1/2, 207), t = 8 and 12, four heights each:
     - the arm roots (NSolve of the cubic and the quintic arm polynomials);
     - each chart read exactly from the roots (E2&E1: lamEx = -e2 e3/(e2 + e3)^2; p1: a1 = sum, al = e_2(e)/a1^2, be = e_3(e)/a1^3, sA, c;
       E4&E5: lamEx = -f4 f5/(f4 + f5)^2; E5&E6: the triple's y_i = f/(f3 + f4 + f5), al' = e_2(y), be' = e_3(y); E6&E7: d3-a3's Hessian-root
       Moebius chart of the deflated quartic (as LR8D4/d3-a3/e67-d.wls); p7: lam = lambda lambdaS/lambda_c with the true critical value
       lambda_c (iteration as LR8D4/d3-a4/d3a4-d.wls)), theta = Log(lamEx/lambda) (principal);
     - the labels read as in the certificates; the identified roots coincide; the observed ratios lie inside the certified discs.
   Controls: the wrong (shifted) labels are far apart; on the lift ell + 2 pi i the labels move as they must. *)
idDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];
Print["ident-d.wls  ", DateString[], "   script sha256 ", idHash[First[$ScriptCommandLine]], "   (numerical sanity check, NOT a proof)"];
inputsD = {
   {"d3qi-lib.wl (byte copy of LR8D4/d3-quint)", FileNameJoin[{idDir, "d3qi-lib.wl"}], "5401c42b936bd08dab607b607b13dd9210c50c6679774076e3ba4328fbf839ff"},
   {"e8-levi-1.m", idR8 <> "/s0/lr/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   {"e8-levi-2.m", idR8 <> "/s0/lr/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   {"e8-levi-3.m", idR8 <> "/s0/lr/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   {"e8-levi-4.m", idR8 <> "/s0/lr/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   {"e8-levi-5.m", idR8 <> "/s0/lr/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   {"e8-levi-6.m", idR8 <> "/s0/lr/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   {"e8-levi-7.m", idR8 <> "/s0/lr/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   {"e8-levi-8.m", idR8 <> "/s0/lr/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   {"e8-group-data.m", idProj <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"LR8/a1/e8-corners.m", idR8 <> "/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   {"LR8D4/d3-a4/data/local-p7.m", idR8 <> "/lr8d4/d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"}};
hashOK = Table[idHash[in[[2]]] === in[[3]], {in, inputsD}];
If[! AllTrue[hashOK, TrueQ], Print["FAIL  D0: input hash mismatch BEFORE reading: ", Pick[inputsD[[All, 1]], hashOK, False]]; Print["SOME CHECKS FAILED"]; Exit[1]];
Global`pkgGet[FileNameJoin[{idDir, "d3qi-lib.wl"}]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];
idSection["D0  inputs and the certified radii of ident-b.wls, ident-c.wls"];
Do[check["D0: sha256 of " <> inputsD[[i, 1]] <> " = " <> StringTake[inputsD[[i, 3]], 8] <> "...", hashOK[[i]]], {i, Length[inputsD]}];
recB = Global`pkgGet[FileNameJoin[{idDir, "data", "ident-b.m"}]]; recC = Global`pkgGet[FileNameJoin[{idDir, "data", "ident-c.m"}]];
Print["  data/ident-b.m sha256 ", idHash[FileNameJoin[{idDir, "data", "ident-b.m"}]], " status ", recB["status"], ";  data/ident-c.m sha256 ",
  idHash[FileNameJoin[{idDir, "data", "ident-c.m"}]], " status ", recC["status"]];
check["D0: the records of ident-b and ident-c have status CERTIFIED (the radii compared with below)", recB["status"] === "CERTIFIED" && recC["status"] === "CERTIFIED"];
corners = Global`pkgGet[inputsD[[11, 2]]];
phOf[nm_] := corners["corners"][nm]["phaseOverPi"]; lvOf[nm_] := corners["corners"][nm]["level"];
lamS = 256/3125;
prec = 60;
heights = {0, 3/10, 17/10, -12/5};
fixV2[m_] := Module[{v = m}, Do[v = m (1 - v)^(-1/2), {400}]; v];
relErr[a_, b_] := Abs[a - b]/Max[Abs[b], 10^-200];
ellAt[ell_, nm_, t_] := ell - (lvOf[nm] t + I Pi phOf[nm]);
envs = <||>;
getEnv[t_] := If[KeyExistsQ[envs, t], envs[t], envs[t] = numEnv[t, prec]];

(* ---------------- (I1) at L = 201: E2&E1 (top labels) against p1 (bottom labels) ---------------- *)
caseI1[t_, Y_] := Module[{env = getEnv[t], Q, ell, lC, nb, B, w3, a1, a2, rts, srt, e1, e2, e3, lamE, ellE, thE, vp, Fp, Fm, ellP, al, be, sA, c, lamP, thP, m, v2, v3, G2, G3, U},
   Q = env["Q"]; ell = SetPrecision[201 t + I Pi Y, prec + 20];
   lC = Exp[ellAt[ell, "C+", t]];
   nb = numBaseNode[env, lC]; B = nb["B"]; w3 = nb["w3"]; a1 = B[[1]]; a2 = B[[2]];
   rts = mu /. Quiet[NSolve[mu^3 - a1 mu^2 + Q[[1]] a2 mu - Q[[1]]^2 Q[[2]] w3 == 0, mu, WorkingPrecision -> prec], {NSolve::precw}];
   srt = SortBy[rts, -Abs[#] &]; {e1, e2, e3} = srt;
   ellE = ellAt[ell, "E2&E1", t]; lamE = -e2 e3/(e2 + e3)^2; thE = Log[lamE/Exp[ellE]];
   vp = 1/2 + Exp[(ellE + thE)/2] Sqrt[1 + 1/(4 lamE)]; Fp = (e2 + e3) vp; Fm = (e2 + e3) (1 - vp);
   ellP = ellAt[ell, "p1", t]; al = (e1 e2 + e1 e3 + e2 e3)/(e1 + e2 + e3)^2; be = e1 e2 e3/(e1 + e2 + e3)^3;
   sA = Sqrt[1 - 3 al]; c = (1 - sA)/3; lamP = (c^2 (1 - 2 c) - be)/sA^3; thP = Log[lamP/Exp[ellP]];
   m = Exp[(ellP + thP)/2]; v2 = fixV2[m]; v3 = fixV2[-m];
   G2 = (e1 + e2 + e3) (sA v2 + c); G3 = (e1 + e2 + e3) (sA v3 + c);
   U = a1 Q[[1]] Exp[ellE/2];
   <|"res" -> nb["dev"], "a1sum" -> relErr[e1 + e2 + e3, a1], "FpRoot" -> Min[relErr[Fp, #] & /@ {e2, e3}], "same" -> Max[relErr[G2, Fp], relErr[G3, Fm]],
     "rA" -> Max[Abs[Fp/U - 1], Abs[Fm/U + 1]], "rB" -> Max[Abs[G2/U - 1], Abs[G3/U + 1]], "far" -> Abs[G2 - Fm]/Abs[U], "theta" -> {Abs[thE], Abs[thP]},
     "lift" -> relErr[(e2 + e3) (1/2 + Exp[(ellE + 2 Pi I + thE)/2] Sqrt[1 + 1/(4 lamE)]), Fm]|>];

(* ---------------- (I2) at L = 201 + 1/2: E4&E5 (top labels) against E5&E6 (bottom labels) ---------------- *)
quinticRoots[env_, B_, w3_] := Module[{Q = env["Q"], b1 = B[[6]], b2 = B[[5]], b3 = B[[4]], b4 = B[[3]], a, k6, k5, bt, bq, cq, eq, rts},
   a = Q[[7]] b2/b1^2; k6 = Q[[6]] b3 b1/b2^2; k5 = Q[[5]] b4 b2/b3^2; bt = Q[[4]] w3 b3/b4^2;
   bq = k6 a^2; cq = k5 k6^2 a^3; eq = bt k5^2 k6^3 a^4;
   rts = vq /. Quiet[NSolve[vq^5 - vq^4 + a vq^3 - bq vq^2 + cq vq - eq == 0, vq, WorkingPrecision -> prec], {NSolve::precw}];
   <|"f" -> (b1 SortBy[rts, -Abs[#] &]), "a" -> a, "b" -> bq, "c" -> cq, "e" -> eq, "b1" -> b1, "b2" -> b2|>];
caseI2[t_, Y_] := Module[{env = getEnv[t], Q, ell, lC, nb, qr, f, ell45, lam45, th45, vp, Fp, Fm, tr, yk, alp, bep, sp, cp, ell56, lam56, th56, m, v2, v3, G2, G3, U},
   Q = env["Q"]; ell = SetPrecision[(201 + 1/2) t + I Pi Y, prec + 20];
   lC = Exp[ellAt[ell, "C+", t]];
   nb = numBaseNode[env, lC]; qr = quinticRoots[env, nb["B"], nb["w3"]]; f = qr["f"];
   ell45 = ellAt[ell, "E4&E5", t]; lam45 = -f[[4]] f[[5]]/(f[[4]] + f[[5]])^2; th45 = Log[lam45/Exp[ell45]];
   vp = 1/2 + Exp[(ell45 + th45)/2] Sqrt[1 + 1/(4 lam45)]; Fp = (f[[4]] + f[[5]]) vp; Fm = (f[[4]] + f[[5]]) (1 - vp);
   tr = f[[3]] + f[[4]] + f[[5]]; yk = f[[3 ;; 5]]/tr; alp = SymmetricPolynomial[2, yk]; bep = SymmetricPolynomial[3, yk];
   sp = Sqrt[1 - 3 alp]; cp = (1 - sp)/3; lam56 = (cp^2 (1 - 2 cp) - bep)/sp^3;
   ell56 = ellAt[ell, "E5&E6", t]; th56 = Log[lam56/Exp[ell56]];
   m = Exp[(ell56 + th56)/2]; v2 = fixV2[m]; v3 = fixV2[-m];
   G2 = tr (sp v2 + cp); G3 = tr (sp v3 + cp);
   U = (f[[4]] + f[[5]]) Exp[ell45/2];
   <|"res" -> nb["dev"], "FpRoot" -> Min[relErr[Fp, #] & /@ f[[4 ;; 5]]], "same" -> Max[relErr[G2, Fp], relErr[G3, Fm]],
     "rA" -> Max[Abs[Fp/U - 1], Abs[Fm/U + 1]], "rB" -> Max[Abs[G2/U - 1], Abs[G3/U + 1]], "far" -> Abs[G2 - Fm]/Abs[U], "theta" -> {Abs[th45], Abs[th56]},
     "lift" -> relErr[(f[[4]] + f[[5]]) (1/2 + Exp[(ell45 + 2 Pi I + th45)/2] Sqrt[1 + 1/(4 lam45)]), Fm]|>];

(* ---------------- (I4) at L = 207: E6&E7 (top labels, Moebius chart) against p7 (bottom labels, rescaled chart) ---------------- *)
Mp7[Q_] := Q[[4]] Q[[5]]^2 Q[[6]]^3 Q[[7]]^4;
lamCrit[env_] := Module[{Q = env["Q"], lam, nb, qr, vs},
   lam = N[lamS (1 - (5/4) Q[[7]]), prec];
   Do[nb = numBaseNode[env, lam/Mp7[Q]]; qr = quinticRoots[env, nb["B"], nb["w3"]];
    vs = vv /. Quiet[FindRoot[5 vv^4 - 4 vv^3 + 3 qr["a"] vv^2 - 2 qr["b"] vv + qr["c"] == 0, {vv, 4/5}, WorkingPrecision -> prec - 10], {FindRoot::precw}];
    lam = lam + qr["b1"]^5 (qr["e"] - (vs^5 - vs^4 + qr["a"] vs^3 - qr["b"] vs^2 + qr["c"] vs)), {6}];
   lam];
lcs = <||>;
getLc[t_] := If[KeyExistsQ[lcs, t], lcs[t], lcs[t] = lamCrit[getEnv[t]]];
caseI4[t_, Y_] := Module[{env = getEnv[t], Q, ell, lC, nb, qr, f, b1, vr, vB, sm, E1, yk, A2, A3, A4, al2, mu, Yt, P0, P1, P2, A0, AAr, gam, Qg, Qdg, Sp, c2, S, c1, lamC,
    ell67, th67, um, nu, tk, Fk, lc, thp, ell7, lam7, ur, muk, uk, Gk, Uk, ok = True, rA = 0, rB = 0, same = 0, far = Infinity, matchErr = 0},
   Q = env["Q"]; ell = SetPrecision[207 t + I Pi Y, prec + 20];
   lC = Exp[ellAt[ell, "C+", t]];
   nb = numBaseNode[env, lC]; qr = quinticRoots[env, nb["B"], nb["w3"]]; f = qr["f"]; b1 = qr["b1"];
   vr = f/b1; vB = First[SortBy[vr, Abs[# - 1] &]]; sm = DeleteCases[vr, vB];
   E1 = 1 - vB; yk = sm/E1; A2 = SymmetricPolynomial[2, yk]; A3 = SymmetricPolynomial[3, yk]; A4 = SymmetricPolynomial[4, yk];
   al2 = qr["a"]; mu = E1/al2; Yt = al2^2 (qr["e"]/al2^4)/(vB^3 mu^2);
   P0[x_] := x^4 - x^3 + A2 x^2 - A3 x + A4; P1[x_] := 4 x^3 - 3 x^2 + 2 A2 x - A3; P2[x_] := 6 x^2 - 3 x + A2;
   A0 = A2/3 + 2 (A2/3)^2 - Yt/8;
   AAr = aaX /. Quiet[FindRoot[8 P0[aaX] P2[aaX] - 3 P1[aaX]^2 == 0, {aaX, A0}, WorkingPrecision -> prec - 10, MaxIterations -> 200], {FindRoot::precw}];
   gam = -P1[AAr]/(4 P0[AAr]);
   Qg = P0[AAr] gam^4 + P1[AAr] gam^3 + P2[AAr] gam^2 + (4 AAr - 1) gam + 1; Qdg = 4 P0[AAr] gam^3 + 3 P1[AAr] gam^2 + 2 P2[AAr] gam + (4 AAr - 1);
   Sp = -Qdg/Qg; c2 = gam Sp; S = Sp + AAr c2; c1 = AAr/S; lamC = -P0[AAr]/(Sp^4 Qg);
   ell67 = ellAt[ell, "E6&E7", t]; th67 = Log[lamC/Exp[ell67]];
   um = uuX /. Quiet[NSolve[uuX^4 - uuX^3 - lamC == 0, uuX, WorkingPrecision -> prec - 10], {NSolve::precw}];
   lc = getLc[t]; thp = Log[lamS/lc]; ell7 = ellAt[ell, "p7", t]; lam7 = Exp[ell7] lamS/lc;
   ur = uuY /. Quiet[NSolve[uuY^5 - uuY^4 + lam7 == 0, uuY, WorkingPrecision -> prec - 10], {NSolve::precw}];
   Do[nu = Exp[(ell67 + th67 + 2 Pi I k)/4]; tk = First[SortBy[um, Abs[# - nu] &]];
    Fk = b1 E1 (S tk + AAr)/(1 + c2 tk);
    muk = Exp[(ell7 + thp + 2 Pi I k)/4]; uk = First[SortBy[ur, Abs[# - muk] &]];
    Gk = First[SortBy[f, Abs[Log[#/(b1 uk)]] &]];
    Uk = b1 Q[[7]] Exp[ell67/4] I^k;
    matchErr = Max[matchErr, Min[relErr[Fk, #] & /@ f]];
    same = Max[same, relErr[Fk, Gk]];
    rA = Max[rA, Abs[Fk/Uk - 1]]; rB = Max[rB, Abs[Gk/Uk - 1]];
    far = Min[far, Min[Abs[Fk - First[SortBy[f, Abs[Log[#/(b1 First[SortBy[ur, Abs[# - Exp[(ell7 + thp + 2 Pi I (k + 1))/4]] &]])]] &]]]/Abs[Uk]]], {k, 0, 3}];
   <|"res" -> nb["dev"], "chartLam" -> relErr[lamC, -A4 (1 + (A2^2 - 3 A3)/(12 A4))^3/(1 - ((8/3) A2 + (9 A2 A3 - 27 A3^2 - 2 A2^3)/(27 A4)))^2], "matchErr" -> matchErr,
     "same" -> same, "rA" -> rA, "rB" -> rB, "far" -> far, "theta" -> {Abs[th67], Abs[thp]}, "S1" -> Abs[S - 1], "c1" -> Abs[c1], "c2" -> Abs[c2]|>];

tol = 10^-35;
idSection["D1  (I1) at L = 201: E2&E1 against p1, t = 8 and 12, four heights"];
resI1 = Flatten[Table[caseI1[t, Y], {t, {8, 12}}, {Y, heights}]];
Print["    max base residual ", N[Max[resI1[[All, "res"]]], 3], ";  max |e2/U - 1|, |e3/U + 1| = ", N[Max[resI1[[All, "rA"]]], 6], " (certified rA ", N[recB["I1"]["rA"], 6], ");  max |e'2/U - 1| = ",
  N[Max[resI1[[All, "rB"]]], 6], " (certified rB ", N[recB["I1"]["rB"], 6], ");  max |theta| ", N[Max /@ Transpose[resI1[[All, "theta"]]], 4]];
check["D1 (NUM): the root labelled v+ by E2&E1 is a root of the cubic arm and the p1 roots of labels v2, v3 ARE the E2&E1 roots of labels v+, v- (to 1e-35), at all 8 points",
  Max[resI1[[All, "FpRoot"]]] < tol && Max[resI1[[All, "same"]]] < tol && Max[resI1[[All, "a1sum"]]] < tol];
check["D1 (NUM): the observed ratios lie inside the certified discs of ident-b (rA, rB)", Max[resI1[[All, "rA"]]] <= recB["I1"]["rA"] && Max[resI1[[All, "rB"]]] <= recB["I1"]["rB"]];
control["D1 (NUM): the E2&E1 root of label v- is NOT the p1 root of label v2 (distance >= |U| at all 8 points)", Min[resI1[[All, "far"]]] >= 1];
control["D1 (NUM): on the lift ell + 2 pi i the E2&E1 label v+ gives the root that was v- on ell (to 1e-35): the labels depend on the lift", Max[resI1[[All, "lift"]]] < tol];

idSection["D2  (I2) at L = 201 + 1/2: E4&E5 against E5&E6, t = 8 and 12, four heights"];
resI2 = Flatten[Table[caseI2[t, Y], {t, {8, 12}}, {Y, heights}]];
Print["    max base residual ", N[Max[resI2[[All, "res"]]], 3], ";  max |f/U -+ 1| (E4&E5) = ", N[Max[resI2[[All, "rA"]]], 6], " (certified rA ", N[recB["I2"]["rA"], 6], ");  (E5&E6) = ",
  N[Max[resI2[[All, "rB"]]], 6], " (certified rB ", N[recB["I2"]["rB"], 6], ");  max |theta| ", N[Max /@ Transpose[resI2[[All, "theta"]]], 4]];
check["D2 (NUM): the E5&E6 roots of labels v2, v3 ARE the E4&E5 roots of labels v+, v- (to 1e-35), at all 8 points",
  Max[resI2[[All, "FpRoot"]]] < tol && Max[resI2[[All, "same"]]] < tol];
check["D2 (NUM): the observed ratios lie inside the certified discs of ident-b", Max[resI2[[All, "rA"]]] <= recB["I2"]["rA"] && Max[resI2[[All, "rB"]]] <= recB["I2"]["rB"]];
control["D2 (NUM): the E4&E5 root of label v- is NOT the E5&E6 root of label v2 (distance >= |U|)", Min[resI2[[All, "far"]]] >= 1];
control["D2 (NUM): on the lift ell + 2 pi i the E4&E5 label v+ gives the root that was v- on ell (to 1e-35)", Max[resI2[[All, "lift"]]] < tol];

idSection["D3  (I4) at L = 207: E6&E7 against p7, t = 8 and 12, four heights, k = 0..3"];
Do[Print["    t = ", t, ": the p7 critical value lambda_c = ", N[getLc[t], 12], ",  theta_p7 = Log(lambdaS/lambda_c) = ", N[Log[lamS/getLc[t]], 8]], {t, {8, 12}}];
resI4 = Flatten[Table[caseI4[t, Y], {t, {8, 12}}, {Y, heights}]];
Print["    max base residual ", N[Max[resI4[[All, "res"]]], 3], ";  chart lamEx defect ", N[Max[resI4[[All, "chartLam"]]], 3], ";  max |F_k/U_k - 1| = ", N[Max[resI4[[All, "rA"]]], 6],
  " (certified rA ", N[recC["I4"]["rA"], 6], ", pointwise ", N[recC["I4"]["rApointwise"], 6], ");  max |G_k/U_k - 1| = ", N[Max[resI4[[All, "rB"]]], 6], " (certified rB ", N[recC["I4"]["rB"], 6], ")"];
Print["    max |theta_E67|, |theta_p7| ", N[Max /@ Transpose[resI4[[All, "theta"]]], 4], ";  max |S - 1| ", N[Max[resI4[[All, "S1"]]], 4], ", |c1| ", N[Max[resI4[[All, "c1"]]], 4],
  ", |c2| ", N[Max[resI4[[All, "c2"]]], 4]];
check["D3 (NUM): the Moebius chart reproduces lamEx = -(27/64) I^3/J^2 and each F_k = b1 E1 M(t_k) is an arm root (to 1e-35); the p7 roots of labels v_{k+2} ARE the E6&E7 roots of labels t_k (to 1e-35), k = 0..3, all 8 points",
  Max[resI4[[All, "chartLam"]]] < tol && Max[resI4[[All, "matchErr"]]] < tol && Max[resI4[[All, "same"]]] < tol];
check["D3 (NUM): the observed ratios lie inside the certified discs of ident-c (the pointwise rA and rB)", Max[resI4[[All, "rA"]]] <= recC["I4"]["rApointwise"] && Max[resI4[[All, "rB"]]] <= recC["I4"]["rB"]];
control["D3 (NUM): the E6&E7 root of label t_k is NOT the p7 root of label v_{k+3} (distance >= |U_k|)", Min[resI4[[All, "far"]]] >= 1];
idSummaryExit[];
