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
(* loc-a.wls -- agent w5-loc (E8 large radius, workflow lr8d5, stage D part 2, task D5), 18 Oct 2026.
   THE RATE FUNCTION rho_S, c_S(a), a*(S), THE OPTIMAL SPLIT SETS (exact rational PL arithmetic), adapted from the E7 role's loc-a.wls.
   A0 inputs and their full sha256 (checked), the statuses of the records; A1 corner data, S_opt, W*, the Tier S windows, chart coverage,
   the band, the handovers; A2 the rates of the FULL stored majorants of LR8D4 (structural rate engine of loc-lib.wl) on the regions of
   S_opt, on the maximal intervals and on the usable ranges, against the leading-form rates; A3 the tail rates and the rest rates of
   w5-rest re-derived, the extra terms re-verified dominated; A4 the region terms (independent of S), rho_S for S_opt (regions, split
   values, binding terms); A5 a*(S_opt), the values of rho_S, c_S(a), c_S(a) > 11a iff a < a*; A6 optimality over the Tier S windows and
   the box B* of the split sets in W* with a*(S) = a*; A7 the crossing-tail ranges, the obstacle distances, condition (D') and the region
   widths on B*, all t >= 8; A8 controls; A9 data/loc.m (with the constants of data/loc-b.m, which loc-b.wls writes first).
   Usage: run-wl-par.sh 540 loc-a.wls [nowrite] *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "loc-lib.wl"}]];
writeData = ! MemberQ[Rest[$ScriptCommandLine], "nowrite"];
lr8d5 = Global`pkgParentDirectory[myDir];
proj = Global`pkgVProj;
lr8d4 = proj <> "/work/route2e8/lr8d4";
lr8 = proj <> "/work/route2e8/lr8";
Lsym = Global`L; xs = Global`xx;
Print["loc-a.wls  ", DateString[], "  (w5-loc, D5: rate function, a*, optimal split sets)"];

(* ======================================================================================================== *)
section["A0. inputs (read only) and their full sha256"];
inFiles = <|
   "rest.m" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "rest.m"}], "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc69"},
   "tails.m" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "tails.m"}], "607d479864fe32b4ae41b94af129cd42a342f100ff0b87db560bbf912ef3785e"},
   "band.m" -> {FileNameJoin[{lr8d5, "w5-band", "data", "band.m"}], "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"},
   "rep.m" -> {FileNameJoin[{lr8d5, "w5-rep", "data", "rep.m"}], "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"},
   "split.m" -> {FileNameJoin[{lr8d5, "w5-split", "data", "split.m"}], "a0b7132365d86bced95b58198cbe59e1eb7743b7f90d627ea857e37f2492ee54"},
   "local-E2E1.m" -> {lr8d4 <> "/d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   "local-p1.m" -> {lr8d4 <> "/d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   "local-p8.m" -> {lr8d4 <> "/d3-cub/data/local-p8.m", "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b"},
   "local-E4E5.m" -> {lr8d4 <> "/d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   "local-E5E6.m" -> {lr8d4 <> "/d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "local-E6E7.m" -> {lr8d4 <> "/d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "local-p7.m" -> {lr8d4 <> "/d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "local-p7-top.m" -> {lr8d4 <> "/d3-a4/data/local-p7-top.m", "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"},
   "local-C.m" -> {lr8d4 <> "/d3-node/data/local-C.m", "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a"},
   "d8asm-a.m" -> {lr8d4 <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   "e8-corners.m" -> {lr8 <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"}|>;
hashes = Association[KeyValueMap[#1 -> sha256[#2[[1]]] &, inFiles]];
KeyValueMap[Print["  ", StringPadRight[#1, 15], hashes[#1], If[hashes[#1] === inFiles[#1][[2]], "  ok", "  MISMATCH"]] &, inFiles];
chk["every input has its full sha256 of record (BRIEF-LR8D5 1.6; the sibling records as their agents report them)",
  AllTrue[Keys[inFiles], hashes[#] === inFiles[#][[2]] &]];
rest = Global`pkgGet[inFiles["rest.m"][[1]]]; tailsRec = Global`pkgGet[inFiles["tails.m"][[1]]]; band = Global`pkgGet[inFiles["band.m"][[1]]]; rep = Global`pkgGet[inFiles["rep.m"][[1]]];
split = Global`pkgGet[inFiles["split.m"][[1]]];
chk["w5-split's record of the exact splitting (LEMMA SPLIT-E8: Rem_b = sum_P E_P - sum eps tau + r^J_b, the hypothesis H-split) is CERTIFIED, tD = 8",
  StringStartsQ[split["status"], "CERTIFIED"] && split["tD"] == 8];
dE21 = Global`pkgGet[inFiles["local-E2E1.m"][[1]]]; dp1 = Global`pkgGet[inFiles["local-p1.m"][[1]]]; dp8 = Global`pkgGet[inFiles["local-p8.m"][[1]]];
dE45 = Global`pkgGet[inFiles["local-E4E5.m"][[1]]]; dE56 = Global`pkgGet[inFiles["local-E5E6.m"][[1]]]; dE67 = Global`pkgGet[inFiles["local-E6E7.m"][[1]]];
dp7 = Global`pkgGet[inFiles["local-p7.m"][[1]]]; dp7t = Global`pkgGet[inFiles["local-p7-top.m"][[1]]]; dC = Global`pkgGet[inFiles["local-C.m"][[1]]];
asm = Global`pkgGet[inFiles["d8asm-a.m"][[1]]]; corn = Global`pkgGet[inFiles["e8-corners.m"][[1]]];
chk["the records are certified: rest.m, tails.m, band.m CERTIFIED with tD = 8, rep.m CERTIFIED, the nine LR8D4 chart files CERTIFIED-LOCAL",
  rest["status"] === "CERTIFIED" && tailsRec["status"] === "CERTIFIED" && band["status"] === "CERTIFIED" && StringStartsQ[rep["status"], "CERTIFIED"] &&
   rest["tD"] == 8 && band["tD"] == 8 && AllTrue[{dE21, dp1, dp8, dE45, dE56, dE67, dp7, dp7t, dC}, #["status"] === "CERTIFIED-LOCAL" &]];
locBfile = FileNameJoin[{myDir, "data", "loc-b.m"}];
locB = If[Global`pkgFileExistsQ[locBfile], Global`pkgGet[locBfile], <|"status" -> "MISSING"|>];
chk["data/loc-b.m (the constants of the proof, written by loc-b.wls) exists and is CERTIFIED", locB["status"] === "CERTIFIED"];
hashes["loc-b.m"] = If[Global`pkgFileExistsQ[locBfile], sha256[locBfile], "missing"];
Print["  data/loc-b.m ", hashes["loc-b.m"]];

(* ======================================================================================================== *)
section["A1. corner data, the split set S_opt, W*, the Tier S windows, chart coverage, the band, the handovers"];
cc = corn["corners"];
names = {"E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"};
regOrder = {"C", "E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"};
lev = <|"C" -> 199, "E2&E1" -> 200, "E4&E5" -> 201, "p8" -> 202, "E5&E6" -> 203, "p1" -> 204, "E6&E7" -> 206, "p7" -> 210|>;
own = <|"C" -> 3/2, "E2&E1" -> 1, "E4&E5" -> 1, "p8" -> 3, "E5&E6" -> 1, "p1" -> 2, "E6&E7" -> 1, "p7" -> 1|>;
pui = <|"C" -> {1, 1}, "E2&E1" -> {1, 1/2}, "E4&E5" -> {1, 1/2}, "p8" -> {1, 1/2}, "E5&E6" -> {1/2, 1/3}, "p1" -> {1/2, 1/3}, "E6&E7" -> {1/3, 1/4}, "p7" -> {1/4, 1/5}|>;
model = <|"C" -> "C", "E2&E1" -> "A1", "E4&E5" -> "A1", "p8" -> "A1", "E5&E6" -> "A2", "p1" -> "A2", "E6&E7" -> "A3", "p7" -> "A4"|>;
parsePui[s_String] := ToExpression["{" <> StringReplace[s, {"(" -> "", ")" -> ""}] <> "}"];
chk["levels, own rates and Puiseux orders (bottom, top) agree with LR8/a1 e8-corners.m (C+ and C- at 199 with own rate 3/2 and orders (1, 1))",
  AllTrue[names, (cc[#]["level"] == lev[#] && cc[#]["ownRate"] == own[#] && parsePui[cc[#]["Puiseux"]] == pui[#]) &] &&
   AllTrue[{"C+", "C-"}, (cc[#]["level"] == 199 && cc[#]["ownRate"] == 3/2 && parsePui[cc[#]["Puiseux"]] == {1, 1}) &]];
chk["the same levels and orders in w5-rep's rep.m (all eight corners) and in w5-rest's tails.m (Puiseux table)",
  AllTrue[regOrder, (rep["corners"][#]["level"] == lev[#] && rep["corners"][#]["puiseuxBottomTop"] == pui[#]) &] &&
   AllTrue[names, tailsRec["puiseux"][#] == pui[#] &] && rep["regionNames"] == regOrder];
Sopt = {399/2, 602/3, 605/3, 405/2, 6513/32, 205, 3319/16};
Ssym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4, Global`S5, Global`S6};
Wst = rep["bounds"]["Wstar"]; WstOpen = rep["bounds"]["WstarOpenEnds"];
inIv[x_, {lo_, hi_}, {lop_, hip_}] := TrueQ[(If[lop, lo < x, lo <= x]) && (If[hip, x < hi, x <= hi])];
inW[S_] := AllTrue[Range[7], inIv[S[[#]], Wst[Ssym[[#]]], WstOpen[Ssym[[#]]]] &];
win = asm["windows"];
tierS = {win["S0"]["S"], win["S1"], win["S2"]["S"], win["S3"], win["S4"]["S"], win["S5"]["fixed"], win["S6"]["S"]};
inTierS[S_] := AllTrue[Range[7], inIv[S[[#]], tierS[[#, 1 ;; 2]], tierS[[#, 3 ;; 4]]] &];
Print["  Tier S windows (d8asm-a.m; {lo, hi, loOpen, hiOpen}): ", tierS];
Print["  W* (rep.m): ", Table[{Wst[Ssym[[i]]], WstOpen[Ssym[[i]]]}, {i, 7}]];
Print["  S_opt = ", Sopt, " = ", N[Sopt, 8]];
chk["S_opt lies in W* (rep.m; = w5-rest's admissible set) and in the Tier S windows; rest.m's W* = rep.m's W* (ends and open/closed flags)",
  inW[Sopt] && inTierS[Sopt] && AllTrue[Range[7], Module[{ad = rest["admissibleSplits"]["admissible"]["S" <> ToString[# - 1]]},
      ad[[1 ;; 2]] == Wst[Ssym[[#]]] && (ad[[3]] === "closed") === (WstOpen[Ssym[[#]]] === {False, False})] &]];
rg = asm["ranges"];
usable = <|"E2&E1" -> 200 + rg["E2E1S"]["us"], "E4&E5" -> 201 + rg["E4E5S"]["us"], "p8" -> 202 + rg["p8S"]["us"], "E5&E6" -> 203 + rg["E5E6S"]["us"],
   "p1" -> 204 + rg["p1S"]["us"], "E6&E7" -> 206 + rg["E6E7S"]["us"], "p7" -> 210 + rg["p7"]["us"], "C" -> {-Infinity, 199 + rg["node"]["us"][[2]]}|>;
thB = <|"E2&E1" -> rg["E2E1S"]["Th"], "E4&E5" -> rg["E4E5S"]["Th"], "p8" -> rg["p8S"]["Th"], "E5&E6" -> rg["E5E6S"]["Th"], "p1" -> rg["p1S"]["Th"],
   "E6&E7" -> rg["E6E7S"]["Th"], "p7" -> rg["p7"]["Th"], "C" -> 1/100|>;
Print["  usable Tier S ranges (levels): ", Normal[N[usable, 8]]];
Print["  Tier S theta bounds: ", Normal[N[thB, 6]]];
chk["every Tier S theta bound is <= 1/3 (Tier S only, the user's decision; the E6 steps with |theta| <= 1/3 carry over)", AllTrue[Values[thB], # <= 1/3 &]];
regIv[S_] := <|"C" -> {199, S[[1]]}, "E2&E1" -> {S[[1]], S[[2]]}, "E4&E5" -> {S[[2]], S[[3]]}, "p8" -> {S[[3]], S[[4]]}, "E5&E6" -> {S[[4]], S[[5]]},
   "p1" -> {S[[5]], S[[6]]}, "E6&E7" -> {S[[6]], S[[7]]}, "p7" -> {S[[7]], Infinity}|>;
covered[S_] := AllTrue[names, Module[{u = usable[#], r = regIv[S][#]}, u[[1]] <= r[[1]] && (u[[2]] === Infinity || (r[[2]] =!= Infinity && r[[2]] <= u[[2]]))] &] &&
   S[[1]] <= usable["C"][[2]];
RI = regIv[Sopt];
chk["every corner region of S_opt lies in the usable Tier S range (pointwise and Cauchy bounds) of its corner chart, and B_C in the node chart (S0 <= 199 + 7/12)", covered[Sopt]];
Sa = 407/2; Sb = 409/2;
chk["the band [203 + 1/2, 204 + 1/2] (certified on [203 + 7/16, 204 + 9/16], tD = 8) is the same in band.m, rest.m and rep.m; for S_opt it is used on [max(S4, Sa), min(S5, Sb)] = [S4, Sb], inside B_p1 and inside [Sa, Sb] (where its density bounds hold)",
  band["band"]["levels"] == {Sa, Sb} && band["band"]["certifiedLevels"] == {3255/16, 3273/16} && rest["band"]["range"] == {Sa, Sb} &&
   rep["band"]["Sa"] == Sa && rep["band"]["Sb"] == Sb && Sa <= Max[Sopt[[5]], Sa] < Min[Sopt[[6]], Sb] <= Sb && Max[Sopt[[5]], Sa] == Sopt[[5]] && Min[Sopt[[6]], Sb] == Sb];
hC = rest["regions"]["chartHandovers"]["cubicAsOtherArm"]; hQ = rest["regions"]["chartHandovers"]["quinticAsOtherArm"];
chk["w5-rest's handovers hC = 200 + 7/64 (cubic, E2&E1 -> p1) and hQ = 201 + 5/32 (quintic, E4&E5 -> E5&E6) are the Tier S usable starts of p1 and E5&E6 (d8asm-a.m); the band record is {Sa, Sb}",
  hC == 12807/64 && hQ == 6437/32 && usable["p1"][[1]] == hC && usable["E5&E6"][[1]] == hQ && rest["regions"]["chartHandovers"]["quinticBand"] == {Sa, Sb}];
MI = Join[<|"C" -> {199, usable["C"][[2]]}|>, rest["regions"]["maximalIntervals"]];
Print["  maximal intervals over W* (rest.m; B_C from the level 199): ", Normal[MI]];
chk["every maximal interval (over W*) of a corner region lies in the usable Tier S range of its corner chart (so the region terms below are certified bounds on them)",
  AllTrue[names, Module[{u = usable[#], m = MI[#]}, u[[1]] <= m[[1]] && (u[[2]] === Infinity || (m[[2]] =!= Infinity && m[[2]] <= u[[2]]))] &]];

(* ======================================================================================================== *)
section["A2. the rates of the FULL stored majorants (structural rate engine) on the regions of S_opt, the maximal intervals and the usable ranges"];
maj = <|
   {"E2&E1", "Theta"} -> {dE21["monotone"]["Theta"], <||>}, {"p1", "Theta"} -> {dp1["monotone"]["Theta"], <||>},
   {"p1", "PhiBar"} -> {dp1["PhiBar"][Global`y, Global`delta], <||>}, {"p8", "Theta"} -> {dp8["monotone"]["Theta"], <||>},
   {"E4&E5", "Theta"} -> {dE45["ThetaS"]["top"], dE45["ThetaS"]["nodes"]},
   {"E5&E6", "Theta"} -> {dE56["Theta"]["top"], dE56["Theta"]["nodes"]}, {"E5&E6", "PhiBar"} -> {dE56["PhiBar"]["top"], dE56["PhiBar"]["nodes"]},
   {"E6&E7", "Theta"} -> {dE67["ThetaS"][Global`y, Global`delta], <||>}, {"E6&E7", "PhiBar"} -> {dE67["PhiBarS"][Global`y, Global`delta], <||>},
   {"p7", "Theta"} -> {dp7["Theta"][Global`y, Global`delta], <||>}, {"p7", "PhiBar"} -> {dp7["PhiBar"][Global`y, Global`delta], <||>},
   {"p7", "PhiTop"} -> {dp7t["PhiTop"][Global`y, Global`delta], <||>},
   {"C", "DeltaBar"} -> {dC["Theta"]["DeltaBar"], <||>}, {"C", "LBar"} -> {dC["Theta"]["LBar"], <||>}|>;
majRate[key_, iv_] := (rateMemo = <||>; rateOf[maj[key][[1]], mkCtx[StringRiffle[key, "/"] <> ts[iv], iv[[1]], iv[[2]], lev[key[[1]]], maj[key][[2]]]]);
lfRate = <|
   {"E2&E1", "Theta"} -> Min[1, Lsym - 199, 202 - Lsym], {"p1", "Theta"} -> Min[2, Lsym - 200], {"p1", "PhiBar"} -> Min[2, (Lsym - 200)/2],
   {"p8", "Theta"} -> Min[3, Lsym - 199], {"E4&E5", "Theta"} -> Min[2, Lsym - 199, 202 - Lsym], {"E5&E6", "Theta"} -> Min[1, Lsym - 201, 204 - Lsym],
   {"E5&E6", "PhiBar"} -> Piecewise[{{(Lsym - 201)/2, Lsym <= 203}}, (409 - 2 Lsym)/3],
   {"E6&E7", "Theta"} -> Min[1, Lsym - 204, 208 - Lsym], {"E6&E7", "PhiBar"} -> Min[(Lsym - 203)/3, Lsym - 204, (210 - Lsym)/4, 208 - Lsym],
   {"p7", "Theta"} -> 1, {"p7", "PhiBar"} -> Min[1, (Lsym - 206)/4], {"p7", "PhiTop"} -> 1 + (Lsym - 210)/5,
   {"C", "DeltaBar"} -> 3/2, {"C", "LBar"} -> 200 - Lsym|>;
lfNote = <|
   {"E2&E1", "Theta"} -> "delta (2 + 1/y) (Table D3) + delta^2 y (the brief's term, rate 202 - L)",
   {"p1", "Theta"} -> "(3/2) delta^2 + delta^4/(4y) (rate L - 200)",
   {"p1", "PhiBar"} -> "2 Ups(C/min|v|), C ~ delta^2, min|v| ~ y^{1/2} below 204 and >= const above",
   {"p8", "Theta"} -> "delta^3 (2 + 1/y)", {"E4&E5", "Theta"} -> "2 delta y + delta^2 (2 + nuBar/y) + ..",
   {"E5&E6", "Theta"} -> "(3/2) delta + (9/2) delta y + delta^2/(4y)",
   {"E5&E6", "PhiBar"} -> "nlog1m(xPhi), xPhi ~ Kc/|u|, Kc ~ delta (1 + y), |u| ~ y^{1/2} below 203, y^{1/3} above",
   {"E6&E7", "Theta"} -> "(25/12) delta + (1/4) delta^2/y + (10/3) delta^2 y",
   {"E6&E7", "PhiBar"} -> "delta^{1/3} (delta^2/y)^{1/3} + delta (delta^2/y) + delta^{1/2} (delta^2 y)^{1/4} + delta^2 y (the last term not in local-E6E7.m's rates note)",
   {"p7", "Theta"} -> "1.2505 delta + .. (constant along the fibre)", {"p7", "PhiBar"} -> "2.42 delta + 0.397 delta y^{-1/4} + ..",
   {"p7", "PhiTop"} -> "Ktop delta y^{-1/5} (y >= 32)", {"C", "DeltaBar"} -> "delta^2 (1 + 1/|w3|), |w3| >= (3/4) e^{-t/2}",
   {"C", "LBar"} -> "1.107 delta |w3| + .., |w3| <= (16/5) e^{(L - 199) t}"|>;
ivOfKey[key_, S_] := Which[key === {"p7", "PhiTop"}, {421/2, Infinity}, True, regIv[S][key[[1]]]];
miOfKey[key_] := If[key === {"p7", "PhiTop"}, {421/2, Infinity}, MI[key[[1]]]];
usOfKey[key_] := Which[key === {"p7", "PhiTop"}, {421/2, Infinity}, key[[1]] === "C", {199, usable["C"][[2]]}, True, usable[key[[1]]]];
fullRate = <||>; maxRate = <||>; usableRate = <||>; rateRecord = {};
Do[Module[{iv = ivOfKey[key, Sopt], f, fm, fu, g},
   f = majRate[key, iv]; fm = majRate[key, miOfKey[key]]; fu = majRate[key, usOfKey[key]];
   fullRate[key] = f; maxRate[key] = fm; usableRate[key] = fu;
   g = plFromExpr[lfRate[key], Lsym, iv[[1]], iv[[2]]];
   Print["  ", StringPadRight[StringRiffle[key, " "], 15], " on ", ts[iv], ":  ", plShow[f]];
   Print["      maximal interval ", ts[miOfKey[key]], ": ", plShow[fm]];
   Print["      usable range ", ts[usOfKey[key]], ": ", plShow[fu]];
   Print["      leading form: ", lfNote[key]];
   chk["rate of the full majorant " <> StringRiffle[key, " "] <> " = the leading-form rate on the region of S_opt, and = the restriction of its rate on the maximal interval",
    plEqual[f, g] && plEqual[plRestrict[fm, iv[[1]], iv[[2]]], f] && plEqual[plRestrict[fu, miOfKey[key][[1]], miOfKey[key][[2]]], fm]]], {key, Keys[maj]}];
(* d3-cub stores Theta both as the certified Function[{y, delta}] and as a tidied 'monotone' expression (used above, as E7 did):
   both give the same rate on the usable range *)
cubTheta = <|"E2&E1" -> dE21, "p1" -> dp1, "p8" -> dp8|>;
cubSame = AllTrue[Keys[cubTheta], Function[p, Module[{u = usable[p], f},
     rateMemo = <||>; f = rateOfFunction[cubTheta[p]["Theta"], p <> "/ThetaFunction", u[[1]], u[[2]], lev[p]];
     Print["  ", p, " Theta (Function form) on the usable range: ", plShow[f]]; plEqual[f, usableRate[{p, "Theta"}]]]]];
chk["for E2&E1, p1, p8 the certified Function form of Theta and the tidied monotone form have the same rate on the usable range", cubSame];
chk["every bounded head and denominator of the majorants has an argument of rate >= 0 (decaying or bounded) on its interval",
  AllTrue[rateRecord, (#[[3]] === Infinity || #[[3]] >= 0) &]];
Print["  bounded heads/denominators recorded: ", Length[rateRecord], ";  min rate of their arguments: ", Min[Select[rateRecord[[All, 3]], NumericQ]]];
noteRate67 = plFromExpr[Min[(Lsym - 203)/3, Lsym - 204, (210 - Lsym)/4], Lsym, RI["E6&E7"][[1]], RI["E6&E7"][[2]]];
Print["  local-E6E7.m 'rates' note: ", dE67["rates"]];
ctrl["claim 'the rates note of local-E6E7.m (delta^{1/3}(delta^2/y)^{1/3}, delta (delta^2/y), delta^{1/2}(delta^2 y)^{1/4}) gives the rate of the full PhiBarS on B_E6&E7 of S_opt' fails: the full majorant has a delta^2 y term (rate 208 - L), the minimum on [622/3, S6]",
  ! plEqual[noteRate67, fullRate[{"E6&E7", "PhiBar"}]] && plGeq[noteRate67, fullRate[{"E6&E7", "PhiBar"}]]];

(* ======================================================================================================== *)
section["A3. the tail rates and the rest rates (w5-rest) re-derived; the extra terms re-verified dominated"];
tr = rest["tailRates"]; arms = {"base", "cubic", "quintic", "quadratic"};
trPL[A_, lo_, hi_] := plFromFunction[tr[A], lo, hi];
trFull = Association[Table[A -> trPL[A, 199, 240], {A, arms}]];
armCorners = <|"base" -> {"C"}, "cubic" -> {"E2&E1", "p1"}, "quintic" -> {"E4&E5", "E5&E6", "E6&E7", "p7"}, "quadratic" -> {"p8"}|>;
indepTail[A_, lo_, hi_] := Module[{csl = armCorners[A], lsl, expr},
   lsl = lev /@ csl;
   expr = Piecewise[Join[If[A === "base", {}, {{pui[csl[[1]]][[1]] (lsl[[1]] - xs), xs <= lsl[[1]]}}],
      Table[{Min[pui[csl[[k]]][[2]] (xs - lsl[[k]]), pui[csl[[k + 1]]][[1]] (lsl[[k + 1]] - xs)], xs <= lsl[[k + 1]]}, {k, Length[csl] - 1}]],
     pui[Last[csl]][[2]] (xs - Last[lsl])];
   plFromExpr[expr, xs, lo, hi]];
Do[Print["  ", StringPadRight[A, 10], plShow[trFull[A]]], {A, arms}];
chk["tail rates (rest.m) = the Puiseux order at the adjacent end times the distance to the adjacent corner level of the arm (independent construction from the corner table), on [199, 240]",
  AllTrue[arms, plEqual[trFull[#], indepTail[#, 199, 240]] &]];
others = rest["regions"]["otherArms"];
restPL[R_, lo_, hi_] := plFromFunction[rest["regions"]["restRate"][R], lo, hi];
restCheck = AllTrue[names, Function[R, Module[{m = MI[R]}, plEqual[restPL[R, m[[1]], m[[2]]], plMin[Table[trPL[A, m[[1]], m[[2]]], {A, others[R]}]]]]]];
chk["w5-rest's rest rate of every region = the minimum of the tail rates of the base and of the arms other than the corner arm, on the maximal interval",
  restCheck];
clip[iv_, mi_] := {Max[iv[[1]], mi[[1]]], Which[iv[[2]] === Infinity, mi[[2]], mi[[2]] === Infinity, iv[[2]], True, Min[iv[[2]], mi[[2]]]]};
nonEmpty[iv_] := iv[[2]] === Infinity || iv[[1]] < iv[[2]];
ext = rest["regions"]["extraTerms"];
domMI = True; nExt = 0; domS = True; nExtS = 0;
Do[Do[Module[{ivm = clip[et[[3]], MI[R]], ivs = clip[et[[3]], RI[R]]},
     If[nonEmpty[ivm], nExt++; If[! plGeq[plFromFunction[et[[2]], ivm[[1]], ivm[[2]]], restPL[R, ivm[[1]], ivm[[2]]]], domMI = False; Print["   NOT dominated on MI: ", R, " ", et[[1]]]]];
     If[nonEmpty[ivs], nExtS++; If[! plGeq[plFromFunction[et[[2]], ivs[[1]], ivs[[2]]], restPL[R, ivs[[1]], ivs[[2]]]], domS = False; Print["   NOT dominated on S_opt: ", R, " ", et[[1]]]]]], {et, ext[R]}], {R, names}];
Print["  extra terms of w5-rest: ", Total[Length /@ Values[ext]], " in all, ", nExt, " meeting the maximal intervals, ", nExtS, " meeting the regions of S_opt"];
chk["every extra term of w5-rest (invariant roots of the corner arm, chart terms of the other arms, base data) is >= the rest rate of its region, on the maximal intervals and on the regions of S_opt",
  domMI && domS && Total[Length /@ Values[ext]] == 51];
bandRate = <|"rho" -> rateOfFunction[band["rate"]["rhoYDelta"], "band/rho", Sa, Sb, 203], "f1" -> rateOfFunction[band["rate"]["f1YDelta"], "band/f1", Sa, Sb, 203],
   "f2" -> rateOfFunction[band["rate"]["f2YDelta"], "band/f2", Sa, Sb, 203]|>;
Print["  band rates on [Sa, Sb]: rho ", plShow[bandRate["rho"]], ";  f1 ", plShow[bandRate["f1"]], ";  f2 ", plShow[bandRate["f2"]]];
chk["the band rates (band.m: rho = y^{-1/3} + delta y^{1/3}, f1 ~ delta^7 y, f2 ~ delta^3 y, y = e^{(L - 203) t}): rho has the quintic tail rate min((L - 203)/3, (206 - L)/3), and the f1, f2 rates 210 - L, 206 - L are >= it, on [Sa, Sb]",
  plEqual[bandRate["rho"], trPL["quintic", Sa, Sb]] && plEqual[bandRate["f1"], plLine[210, -1, Sa, Sb]] && plEqual[bandRate["f2"], plLine[206, -1, Sa, Sb]] &&
   plGeq[bandRate["f2"], bandRate["rho"]] && plGeq[bandRate["f1"], bandRate["rho"]]];

(* ======================================================================================================== *)
section["A4. the region terms (independent of S) and rho_S for S_opt: regions, split values, binding terms"];
mkTerm[n_, iv_, pl_] := <|"name" -> n, "iv" -> iv, "pl" -> pl|>;
termsR = Association[Table[R -> Module[{mi = MI[R], tl = {}, k = 0},
      If[R === "C",
       tl = {mkTerm["critical-point shift and r^J (rate 1, at the level 199)", mi, plConst[1, mi[[1]], mi[[2]]]],
         mkTerm["C L-term (LBar, by parts)", mi, maxRate[{"C", "LBar"}]], mkTerm["C Delta-term (DeltaBar, own rate 3/2)", mi, maxRate[{"C", "DeltaBar"}]],
         mkTerm["cubic tail", mi, trPL["cubic", mi[[1]], mi[[2]]]], mkTerm["quintic tail", mi, trPL["quintic", mi[[1]], mi[[2]]]],
         mkTerm["quadratic tail", mi, trPL["quadratic", mi[[1]], mi[[2]]]]},
       tl = {mkTerm["rest (base and other arms)", mi, restPL[R, mi[[1]], mi[[2]]]], mkTerm["own rate " <> ts[own[R]], mi, plConst[own[R], mi[[1]], mi[[2]]]],
         mkTerm["Theta_" <> R, mi, maxRate[{R, "Theta"}]]};
       If[MemberQ[{"E5&E6", "p1", "E6&E7", "p7"}, R], AppendTo[tl, mkTerm["PhiBar_" <> R, mi, maxRate[{R, "PhiBar"}]]]];
       Do[Module[{iv = clip[et[[3]], mi]}, k++; If[nonEmpty[iv], AppendTo[tl, mkTerm["extra " <> ToString[k] <> ": " <> et[[1]], iv, plFromFunction[et[[2]], iv[[1]], iv[[2]]]]]]], {et, ext[R]}];
       If[R === "p1", tl = Join[tl, {mkTerm["band: the true quintic arm (rho)", {Sa, Sb}, bandRate["rho"]], mkTerm["band: f1", {Sa, Sb}, bandRate["f1"]],
           mkTerm["band: f2", {Sa, Sb}, bandRate["f2"]]}]]];
      tl], {R, regOrder}]];
Print["  number of terms per region: ", Table[R -> Length[termsR[R]], {R, regOrder}]];
inTermQ[t_, x_] := t["iv"][[1]] <= x && (t["iv"][[2]] === Infinity || x <= t["iv"][[2]]);
activeAt[terms_, x_] := Select[terms, inTermQ[#, x] &];
valAt[terms_, x_] := Min[plEval[#["pl"], x] & /@ activeAt[terms, x]];
bindAt[terms_, x_] := Module[{v = valAt[terms, x]}, #["name"] & /@ Select[activeAt[terms, x], plEval[#["pl"], x] == v &]];
termBreaks[terms_, lo_, hi_] := Union[Select[Flatten[Join[If[#["pl"] === plINF, {}, #["pl"]["x"]] & /@ terms, #["iv"] & /@ terms]],
    (NumericQ[#] && lo < # && (hi === Infinity || # < hi)) &]];
regionPL[terms_, lo_, hi_] := Module[{pts, segs},
   pts = Join[Union[Join[{lo}, termBreaks[terms, lo, hi]]], {hi}];
   segs = Table[Module[{u = pts[[k]], v = pts[[k + 1]], act},
      act = Select[terms, (#["iv"][[1]] <= u && (#["iv"][[2]] === Infinity || (v =!= Infinity && v <= #["iv"][[2]]))) &];
      plMin[plRestrict[#["pl"], u, v] & /@ act]], {k, Length[pts] - 1}];
   plConcat[segs]];
pairs = Partition[regOrder, 2, 1];
crossTailList[i_, x_] := Module[{p = pairs[[i, 1]], q = pairs[[i, 2]]},
   {{p <> " top tail (order " <> ts[pui[p][[2]]] <> ")", pui[p][[2]] (x - lev[p])}, {q <> " bottom tail (order " <> ts[pui[q][[1]]] <> ")", pui[q][[1]] (lev[q] - x)}}];
splitAllAt[i_, x_] := Join[
   ({"below: " <> #["name"], plEval[#["pl"], x]} & /@ activeAt[termsR[pairs[[i, 1]]], x]),
   ({"above: " <> #["name"], plEval[#["pl"], x]} & /@ activeAt[termsR[pairs[[i, 2]]], x]),
   Table[{"tail rate " <> A, plEval[trFull[A], x]}, {A, arms}], crossTailList[i, x]];
splitValAt[i_, x_] := Min[splitAllAt[i, x][[All, 2]]];
splitBindAt[i_, x_] := Module[{al = splitAllAt[i, x], v}, v = Min[al[[All, 2]]]; Select[al, #[[2]] == v &][[All, 1]]];
RS = Association[Table[R -> regionPL[termsR[R], RI[R][[1]], RI[R][[2]]], {R, regOrder}]];
Do[Print["  ", StringPadRight[R, 6], ts[RI[R]], ": ", plShow[RS[R]]], {R, regOrder}];
SV = Table[<|"line" -> Sopt[[i]], "name" -> "S" <> ToString[i - 1], "value" -> splitValAt[i, Sopt[[i]]], "binding" -> splitBindAt[i, Sopt[[i]]]|>, {i, 7}];
Do[Print["  split ", sv["name"], " = ", StringPadRight[ts[sv["line"]], 8], " rho = ", StringPadRight[ts[sv["value"]], 7], " binding: ", sv["binding"]], {sv, SV}];
chk["lower semicontinuity: every split value is <= the values of both adjacent region functions at the line",
  AllTrue[Range[7], (SV[[#]]["value"] <= valAt[termsR[pairs[[#, 1]]], Sopt[[#]]] && SV[[#]]["value"] <= valAt[termsR[pairs[[#, 2]]], Sopt[[#]]]) &]];
candsOf[S_] := Module[{ri = regIv[S], cs = {}},
   AppendTo[cs, {199, valAt[termsR["C"], 199], "level 199 (left end of B_C)"}];
   Do[Module[{lo = ri[R][[1]], hi = ri[R][[2]], pts},
      pts = Union[termBreaks[termsR[R], lo, hi], Select[{210}, (lo < # && (hi === Infinity || # < hi)) &]];
      cs = Join[cs, ({#, valAt[termsR[R], #], "interior of B_" <> R} & /@ pts)]], {R, regOrder}];
   cs = Join[cs, Table[{S[[i]], splitValAt[i, S[[i]]], "split S" <> ToString[i - 1]}, {i, 7}]];
   SortBy[cs, First]];
CS = candsOf[Sopt];
chk["rho_S > 0 for S_opt: every candidate value is positive, and on each sub-interval between candidates rho_S is the minimum of positive linear functions (concave), hence positive",
  AllTrue[CS[[All, 2]], # > 0 &]];
lastSlopesOK = AllTrue[Select[termsR["p7"], #["iv"][[2]] === Infinity &], Last[#["pl"]["c"]][[2]] >= 0 &];
chk["on the unbounded region B_p7 every term has a last piece of slope >= 0 (so the infima defining c_S(a) are attained at finite candidates); rho_S = 1 on [210, oo)",
  lastSlopesOK && plEval[RS["p7"], 210] == 1 && Last[RS["p7"]["c"]] == {1, 0} && RS["p7"]["x"][[-2]] == 210];

(* ======================================================================================================== *)
section["A5. a*(S_opt), the values of rho_S, c_S(a), and c_S(a) > 11a iff a < a*"];
Print["  candidate points (level, rho_S, kind): ", Length[CS]];
Do[Print["     ", StringPadRight[ts[c[[1]]], 9], " = ", StringPadRight[nf[c[[1]]], 9], " rho = ", StringPadRight[ts[c[[2]]], 8], "  ratio ", StringPadRight[If[c[[1]] < 210, nf[c[[2]]/(210 - c[[1]])], "-"], 10], c[[3]]], {c, CS}];
aStarOf[cs_] := Min[Table[c[[2]]/(210 - c[[1]]), {c, Select[cs, #[[1]] < 210 &]}]];
aStar = aStarOf[CS];
argA = Select[CS, #[[1]] < 210 && #[[2]]/(210 - #[[1]]) == aStar &];
rhoMin = Min[CS[[All, 2]]];
Print["  a*(S_opt) = ", ts[aStar], " = ", nf[aStar], " (1/", nf[1/aStar], "), attained at ", argA];
Print["  min rho_S = ", ts[rhoMin], " at ", Select[CS, #[[2]] == rhoMin &][[All, 1]]];
chk["a*(S_opt) = 17/621, attained only at the split S4 = 203 + 17/32", aStar == 17/621 && argA[[All, 1]] == {6513/32} && argA[[1, 3]] === "split S4"];
chk["min rho_S = 17/96, attained only at S4 = 203 + 17/32", rhoMin == 17/96 && Select[CS, #[[2]] == rhoMin &][[All, 1]] == {6513/32}];
sv4 = SV[[5]];
Print["  the terms at S4 with rate 17/96: ", sv4["binding"]];
chk["the binding terms at S4: the E5&E6 A2 top tail (S4 - 203)/3 (crossing term), the rest of B_p1 (the quintic arm, read through the band), the band rate and the quintic tail, each 17/96",
  SubsetQ[sv4["binding"], {"E5&E6 top tail (order 1/3)", "above: rest (base and other arms)", "above: band: the true quintic arm (rho)", "tail rate quintic"}] &&
   ! MemberQ[sv4["binding"], "p1 bottom tail (order 1/2)"]];
rhoAt[x_] := Module[{s = SelectFirst[SV, #["line"] == x &, None]}, If[s =!= None, s["value"],
    valAt[termsR[SelectFirst[regOrder, (RI[#][[1]] <= x && (RI[#][[2]] === Infinity || x <= RI[#][[2]])) &]], x]]];
lvls = {199, 200, 201, 202, 203, 204, 206, 210};
Print["  rho_S at the lines S0..S6: ", rhoAt /@ Sopt];
Print["  rho_S at the corner levels ", lvls, ": ", rhoAt /@ lvls];
chk["rho_S at the lines (S0, .., S6) = (1/2, 1/3, 1/3, 1/4, 17/96, 1/3, 23/64) and at the corner levels (199, 200, 201, 202, 203, 204, 206, 210) = (1, 1, 1/2, 1/2, 1/2, 1/3, 2/3, 1)",
  (rhoAt /@ Sopt) == {1/2, 1/3, 1/3, 1/4, 17/96, 1/3, 23/64} && (rhoAt /@ lvls) == {1, 1, 1/2, 1/2, 1/2, 1/3, 2/3, 1}];
cSlines = Table[{c[[2]], c[[1]] - 199}, {c, CS}];
cS[a_] := Min[Table[l[[1]] + l[[2]] a, {l, cSlines}]];
cSPL = plMin[Table[plLine[l[[1]], l[[2]], 0, 1/4], {l, cSlines}]];
Print["  c_S(a) on [0, 1/4] (variable a): ", StringReplace[plShow[cSPL], "L" -> "a"]];
Print["  c_S(a) at a = 0, 1/200, 1/100, a*: ", cS /@ {0, 1/200, 1/100, aStar}];
chk["c_S(a) > 11 a at a = 0, 1/1000, 1/100, 1/40 and c_S(a*) = 11 a* (equality at a* = 17/621)",
  cS[0] > 0 && cS[1/1000] > 11/1000 && cS[1/100] > 11/100 && cS[1/40] > 11/40 && cS[aStar] == 11 aStar];
gPL = plBin[cSPL, plLine[0, -11, 0, 1/4], Plus];
chk["c_S(a) - 11 a = min over the candidates of (rho(x) - a (210 - x)) is an exact PL function of a, positive on [0, a*) and 0 at a*, negative beyond: c_S(a) > 11 a iff a < a*",
  plEval[gPL, aStar] == 0 && plMinValue[plRestrict[gPL, 0, aStar]] == 0 && plArgMin[plRestrict[gPL, 0, aStar]] == {aStar} && plEval[gPL, 0] > 0 &&
   plEval[gPL, aStar + 1/10^4] < 0];
chk["c_S(a) >= min rho_S = 17/96 for all a in [0, 1/4], and c_S(a) = 17/96 + (145/32) a on [0, a*] (the S4 line)",
  plMinValue[cSPL] == 17/96 && plEqual[plRestrict[cSPL, 0, aStar], plLine[17/96, 145/32, 0, aStar]]];

(* ======================================================================================================== *)
section["A6. optimality: no split set in the Tier S windows does better; the box B* of the split sets in W* with a*(S) = a*"];
chk["for every S in the Tier S windows: the E5&E6 top tail (S4 - 203)/3 is a term of rho_S(S4), so a*(S) <= (S4 - 203)/(3 (210 - S4)); and (x - 203)/3 <= (17/621)(210 - x) iff x <= 203 + 17/32, the closed upper end of the S4 window: a*(S) <= 17/621, with equality only if S4 = 203 + 17/32",
  Reduce[(Lsym - 203)/3 <= (17/621) (210 - Lsym), Lsym, Reals] === (Lsym <= 6513/32) && tierS[[5]] == {203, 6513/32, True, False} &&
   Wst[Global`S4] == {203, 6513/32} && WstOpen[Global`S4] == {True, False} &&
   AllTrue[{2033/10, 20345/100, 6513/32}, MemberQ[splitAllAt[5, #], {"E5&E6 top tail (order 1/3)", (# - 203)/3}] &]];
winBox[i_] := Module[{iv = Wst[Ssym[[i]]], op = WstOpen[Ssym[[i]]]}, {If[op[[1]], iv[[1]] + 1/10^6, iv[[1]]], If[op[[2]], iv[[2]] - 1/10^6, iv[[2]]]}];
exactGood[i_] := Module[{lo, hi, terms, pts, cands = {}, good, g},
   {lo, hi} = winBox[i];
   terms = Join[termsR[pairs[[i, 1]]], termsR[pairs[[i, 2]]]];
   pts = Union[Join[{lo, hi}, Select[Flatten[Join[If[#["pl"] === plINF, {}, #["pl"]["x"]] & /@ terms, #["iv"] & /@ terms, Table[trFull[A]["x"], {A, arms}]]],
       (NumericQ[#] && lo < # < hi) &]]];
   Do[Module[{u = pts[[k]], v = pts[[k + 1]], act, fs, f, h},
      act = Select[terms, (#["iv"][[1]] <= u && (#["iv"][[2]] === Infinity || v <= #["iv"][[2]])) &];
      fs = Join[plRestrict[#["pl"], u, v] & /@ act, Table[plRestrict[trFull[A], u, v], {A, arms}], plFromExpr[#[[2]], xs, u, v] & /@ crossTailList[i, xs]];
      f = plMin[fs];
      h = plBin[f, plLine[-210 aStar, aStar, u, v], Plus];
      cands = Join[cands, {u, v}, Flatten[Table[Module[{a0 = h["c"][[j, 1]], b0 = h["c"][[j, 2]]},
           If[b0 != 0 && h["x"][[j]] <= -a0/b0 <= h["x"][[j + 1]], {-a0/b0}, {}]], {j, Length[h["c"]]}]]]], {k, Length[pts] - 1}];
   cands = Union[cands];
   g[x_] := splitValAt[i, x] - aStar (210 - x);
   good = Select[cands, g[#] >= 0 &];
   If[good === {}, {None, None, False}, {Min[good], Max[good], AllTrue[Select[cands, Min[good] <= # <= Max[good] &], g[#] >= 0 &]}]];
EB = Association[Table[i -> exactGood[i], {i, {1, 2, 3, 4, 6, 7}}]];
Do[Print["  split S", i - 1, ": W* window ", ts[winBox[i]], ";  {x : rho(x) >= a* (210 - x)} = ", ts[EB[i][[1 ;; 2]]], " = ", N[EB[i][[1 ;; 2]], 8], ", contiguous ", EB[i][[3]]], {i, Keys[EB]}];
boxLo = Table[If[i == 5, 6513/32, EB[i][[1]]], {i, 7}]; boxHi = Table[If[i == 5, 6513/32, EB[i][[2]]], {i, 7}];
chk["for each split S_i (i != 4) the set {x in the W* window : rho(x) >= a* (210 - x)} is one closed interval, and it contains the coordinate of S_opt",
  AllTrue[Keys[EB], (EB[#][[3]] && EB[#][[1]] <= Sopt[[#]] <= EB[#][[2]]) &]];
IR = <|"C" -> {199, boxHi[[1]]}, "E2&E1" -> {boxLo[[1]], boxHi[[2]]}, "E4&E5" -> {boxLo[[2]], boxHi[[3]]}, "p8" -> {boxLo[[3]], boxHi[[4]]},
   "E5&E6" -> {boxLo[[4]], boxHi[[5]]}, "p1" -> {boxLo[[5]], boxHi[[6]]}, "E6&E7" -> {boxLo[[6]], boxHi[[7]]}, "p7" -> {boxLo[[7]], Infinity}|>;
interiorRatios = Association[Table[R -> Module[{pts = Union[termBreaks[termsR[R], IR[R][[1]], IR[R][[2]]], Select[{210}, (IR[R][[1]] < # && (IR[R][[2]] === Infinity || # < IR[R][[2]])) &]]},
      Select[Table[{x, valAt[termsR[R], x]/(210 - x)}, {x, Select[pts, # < 210 &]}], True &]], {R, regOrder}]];
Do[Print["  region ", StringPadRight[R, 6], " box interval ", ts[IR[R]], ": min ratio at interior break points ", If[interiorRatios[R] === {}, "-", nf[Min[interiorRatios[R][[All, 2]]]]]], {R, regOrder}];
chk["the region functions on the box intervals (the union of the regions over B*) have rho/(210 - L) >= a* at every interior break point, and rho(199)/11 >= a* (B_C's left end): so for S in B*, a*(S) = a* exactly (attained at S4)",
  AllTrue[regOrder, AllTrue[interiorRatios[#][[All, 2]], Function[r, r >= aStar]] &] && valAt[termsR["C"], 199]/11 >= aStar];
aStarS[S_] := aStarOf[candsOf[S]];
corners = Table[Module[{k = 0}, Table[If[i == 5, 6513/32, k++; If[bits[[k]] == 0, boxLo[[i]], boxHi[[i]]]], {i, 7}]], {bits, Tuples[{0, 1}, 6]}];
cornerA = aStarS /@ corners;
Print["  a*(S) at the 64 corners of B*: ", Union[cornerA]];
chk["a*(S) = 17/621 at all 64 corners of B* (each corner in W*, and every region of every corner in the usable range of its corner chart)",
  Union[cornerA] == {17/621} && AllTrue[corners, inW] && AllTrue[corners, covered]];
Print["  B* = ", Table[{Ssym[[i]], boxLo[[i]], boxHi[[i]]}, {i, 7}]];
Print["  B* ~ ", N[Table[{boxLo[[i]], boxHi[[i]]}, {i, 7}], 8]];
Shalf = {399/2, 401/2, 403/2, 405/2, 407/2, 205, 207};
aHalf = aStarS[Shalf];
Print["  a* for the halfway splits ", Shalf, ": ", ts[aHalf], " = 1/", nf[1/aHalf]];

(* ======================================================================================================== *)
section["A7. the crossing-tail ranges, the obstacle distances, condition (D') and the region widths on B*, all t >= 8"];
expLo[x_, n_ : 40] := Sum[x^k/k!, {k, 0, n}];   (* <= e^x for x >= 0 *)
TtopRange = locB["tails"]["topRange"]; TbotRange = locB["tails"]["bottomRange"];
(* the model variable at a crossing on the line S: the corner p below has y = e^{(S - L_p) t} >= e^{8 (S - L_p)} (a top), the corner q
   above has y = e^{-(L_q - S) t} <= e^{-8 (L_q - S)} (a bottom); worst cases over B*: the smallest S for the top, the largest for the bottom *)
tailRows = Table[Module[{p = pairs[[i, 1]], q = pairs[[i, 2]], cT, cB, okT, okB},
    cT = boxLo[[i]] - lev[p]; cB = lev[q] - boxHi[[i]];
    okT = cT > 0 && expLo[8 cT] >= TtopRange[model[p]];
    okB = cB > 0 && 1/expLo[8 cB] <= TbotRange[model[q]];
    {"S" <> ToString[i - 1], p <> " top (" <> model[p] <> ", y >= " <> ts[TtopRange[model[p]]] <> ")", N[cT, 6], okT,
     q <> " bottom (" <> model[q] <> ", y <= " <> ts[TbotRange[model[q]]] <> ")", N[cB, 6], okB}], {i, 7}];
Do[Print["  ", r], {r, tailRows}];
chk["every crossing-tail bound of Lemma TAILS applies on the whole box B* for every t >= 8 (tops: C y >= 4, A1 >= 1/2, A2 >= 2, A3 >= 16; bottoms: A1 <= 7/50, A2 <= 1/16, A3 <= 1/12 (WIDE), A4 <= 1/64)",
  AllTrue[tailRows, (#[[4]] && #[[7]]) &]];
ctrl["claim 'the A1 bottom range 1/8 suffices at the S1 end of B*' fails (E4&E5 bottom: e^{-8 (201 - S1)} > 1/8 there)", ! (1/expLo[8 (201 - boxHi[[2]])] <= 1/8)];
ctrl["claim 'the A3 bottom range 1/64 suffices at the S5 end of B*' fails (the WIDE range 1/12 is needed)", ! (1/expLo[8 (206 - boxHi[[6]])] <= 1/64)];
(* obstacle distances (w5-rep's formulas, linear in (S, t)): positive at every corner of B* at t = 8, with positive t-coefficients *)
dists = rep["bounds"]["distances"];
distMin = Min[Flatten[Table[d["bound"] /. Thread[Ssym -> S] /. Global`t -> 8, {d, dists}, {S, corners}]]];
tCoefMin = Min[Flatten[Table[Coefficient[d["bound"], Global`t] /. Thread[Ssym -> S], {d, dists}, {S, corners}]]];
Print["  obstacle distances from the split lines over the corners of B* at t = 8: min ", nf[distMin], ";  min t-coefficient ", nf[tCoefMin]];
chk["every obstacle lies strictly inside the region of its corner on the whole box B* for all t >= 8 (w5-rep's distances > 0 at the corners of B* at t = 8, increasing in t; B* is in W*)",
  distMin > 0 && tCoefMin > 0];
(* condition (D'): in the model plane of p the critical values lie exactly at Re log lamEx = log|lambda*_p|; a point at level S (a split line
   or a connector end) has Re log lamEx = (S - L_p) t + Re theta_p, so its horizontal distance from them is >= |(S - L_p) t - log|lambda*_p|| - Theta_p *)
lb = rep["bounds"]["constants"]["logBox"];
lAbs = <|"A1" -> lb["log4"], "A2" -> lb["log27/4"], "A3" -> lb["log256/27"], "A4" -> lb["log3125/256"], "C" -> {0, 1/25}|>;
dRows = Flatten[Table[Module[{p = regOrder[[k]], below, above, rows = {}},
     below = If[k == 1, None, boxHi[[k - 1]]]; above = If[k == 8, None, boxLo[[k]]];
     If[below =!= None, AppendTo[rows, {p, "below", N[below, 8], (lev[p] - below) 8 - lAbs[model[p]][[2]] - thB[p]}]];
     If[above =!= None, AppendTo[rows, {p, "above", N[above, 8], (above - lev[p]) 8 + lAbs[model[p]][[1]] - thB[p] - If[p === "C", 1/25, 0]}]];
     rows], {k, 8}], 1];
Do[Print["  (D') ", r[[1]], " vs the line ", r[[2]], " (worst ", r[[3]], "): horizontal model-plane distance >= ", nf[r[[4]]]], {r, dRows}];
dMin = Min[dRows[[All, 4]]];
chk["condition (D') on the whole box B* for all t >= 8: the horizontal distance in the model plane of every corner from its model critical values, at every point of the split lines bounding its region, is >= 1/10 (linear in t with positive slope)",
  dMin >= 1/10];
dE7 = (206 - boxHi[[6]]) 8 - lAbs["A3"][[2]] - rep["bounds"]["dbar"]["3"] - 2 thB["E6&E7"];
ctrl["claim 'E7's form of (D), obstacle distance > 2 thetaBound, holds on B*' fails (E6&E7 against S5: " <> nf[dE7] <> " < 0); the direct model-plane form (D') is used", dE7 < 0];
widths = <|"C" -> boxHi[[1]] - 199 + 1/(25 8), "E2&E1" -> boxHi[[2]] - boxLo[[1]], "E4&E5" -> boxHi[[3]] - boxLo[[2]], "p8" -> boxHi[[4]] - boxLo[[3]],
   "E5&E6" -> boxHi[[5]] - boxLo[[4]], "p1" -> boxHi[[6]] - boxLo[[5]], "E6&E7" -> boxHi[[7]] - boxLo[[6]], "p7 up to 210 + 1/2" -> 421/2 - boxLo[[7]]|>;
Print["  maximal widths over B* (levels): ", Normal[N[widths, 6]]];
allP = Flatten[Table[rep["strings"][b]["pieces"], {b, Keys[rep["strings"]]}], 1];
cntRuns[p_] := Count[p["segments"], s_ /; MemberQ[{"run", "startRun"}, s["kind"]]];
cntVert[p_] := Count[p["segments"], s_ /; s["kind"] === "vert"];
cntFold[p_] := Count[p["segments"], s_ /; s["kind"] === "fold"];
infQ[p_] := p["exit"] === "infinity" || MemberQ[#["kind"] & /@ p["segments"], "atInfinity"];
nonC = Select[allP, #["region"] =!= 0 &]; Cp = Select[allP, #["region"] === 0 &];
Print["  pieces: ", Length[allP], " (", Length[Cp], " in B_C);  (region, kind, #runs, #vertical, #fold, to +oo) tally: ",
  Tally[{#["region"], #["kind"], cntRuns[#], cntVert[#], cntFold[#], infQ[#]} & /@ allP]];
pieceOK = Length[allP] == 820 && AllTrue[nonC, (cntRuns[#] <= 2 && cntVert[#] <= 1 && cntFold[#] == 0) &] &&
   AllTrue[Select[nonC, infQ], #["region"] == 7 &] && Length[Select[nonC, infQ]] == 60 &&
   AllTrue[Cp, ((#["kind"] === "cturn" && cntFold[#] == 1 && cntVert[#] == 2 && cntRuns[#] == 0) ||
       (#["kind"] === "startC" && cntRuns[#] == 1 && cntVert[#] == 1 && cntFold[#] == 0)) &] &&
   Length[Select[Cp, #["kind"] === "cturn" &]] == 56 && Length[Select[Cp, #["kind"] === "startC" &]] == 2 && rep["facts"]["maxVerticalMoveOverPi"] == 2;
chk["exhaustively on rep.m's 820 pieces: every piece outside B_C has at most two runs and at most one vertical segment (of length <= 2 pi, F5); the 60 pieces running to +oo (9 final passes, 51 U-turns joined at +oo) lie in B_p7; B_C holds the 56 C-turns (one fold, two segments on S0) and the 2 C starts (one run, one segment).  With the widths on B* (every bounded region <= 3, B_p7 up to 210 + 1/2 <= 9/2): every bounded piece outside B_C has length <= 6 t + 2 pi <= 7 t, and the part of an infinite piece below the level 210 + 1/2 has length <= 9 t + 2 pi <= 10 t, for t >= 8",
  pieceOK && Max[Values[KeyDrop[widths, "p7 up to 210 + 1/2"]]] <= 3 && widths["p7 up to 210 + 1/2"] <= 9/2 && 2 3142/1000 <= 8];
ctrl["claim 'every piece outside B_C has at most one run' fails (the 54 U-turns have two)", ! AllTrue[nonC, cntRuns[#] <= 1 &] && Count[cntRuns /@ nonC, 2] == 54];
(* the splitting's structure that the located bound uses (w5-split, split.m): the strip, the counts, W*, the two tails of every crossing *)
spCross = split["crossings"];
spOK = split["strip"]["splitting"] == {-1/4, 0} && split["strip"]["tauAbsolutelyConvergent"] == {-1/4, 1/4} && Length[split["pieces"]] == 820 &&
   Length[spCross] == 811 && AllTrue[Range[7], (split["Wstar"]["S" <> ToString[# - 1]] == Join[Wst[Ssym[[#]]], WstOpen[Ssym[[#]]]]) &] &&
   AllTrue[spCross, Function[c, Module[{i = First[First[Position[Ssym, c["line"]]]]},
      c["regions"] == {i - 1, i} && c["rTopLower"] == pui[pairs[[i, 1]]][[2]] && c["rBotUpper"] == pui[pairs[[i, 2]]][[1]]]]];
chk["the splitting of w5-split: strip -1/4 < Re h < 0 (tau absolutely convergent on -1/4 < Re h < 1/4), 820 pieces, 811 crossings, the same W*; at every crossing on S_j the two tails are the top tail of the corner below and the bottom tail of the corner above, with the Puiseux orders used in rho_S (S0 1/1, S1 1/2/1, S2 1/2/1, S3 1/2/1/2, S4 1/3/1/2, S5 1/3/1/3, S6 1/4/1/4)",
  spOK];
ctrl["claim 'the crossings on S6 carry the A4 bottom order 1/5 (the top order of p7)' fails (split.m: 1/4 at all 112)",
  ! AllTrue[Select[spCross, #["line"] === Global`S6 &], #["rBotUpper"] == 1/5 &] && Length[Select[spCross, #["line"] === Global`S6 &]] == 112];
ctrl["claim 'only the 9 final passes run to +oo' fails (the 51 U-turns at p7 are joined at +oo)", Length[Select[nonC, infQ]] != 9];

(* ======================================================================================================== *)
section["A8. controls (each must fail)"];
ctrl["a majorant with an added term delta y^2 does NOT keep the E2&E1 rate on the region of S_opt",
  ! plEqual[(rateMemo = <||>; rateOf[dE21["monotone"]["Theta"] + Global`ep^2 Global`yP^2, mkCtx["ctrl1", RI["E2&E1"][[1]], RI["E2&E1"][[2]], 200]]), fullRate[{"E2&E1", "Theta"}]]];
ctrl["the rate engine refuses a majorant with a negative coefficient (it aborts)", CheckAbort[rateOf[Global`delta - Global`delta^2/Global`y, mkCtx["ctrl2", 201, 202, 201]]; False, True]];
ctrl["the rate engine refuses an unbounded denominator 1/(1 - y) on a range where y grows (it aborts)", CheckAbort[rateOf[Global`delta/(1 - Global`y), mkCtx["ctrl3", 201, 202, 201]]; False, True]];
ctrl["claim 'a*(S) = 17/621 also for S4 = 203 + 1/2' fails (a* < 17/621 below the window end)", aStarS[ReplacePart[Sopt, 5 -> 407/2]] < 17/621];
ctrl["claim 'the halfway splits reach a* = 17/621' fails (S4 = 203 + 1/2 binds: 1/39)", aHalf < 17/621 && aHalf == 1/39];
ctrl["claim 'c_S(a) > 11 a at a = a* = 17/621' fails (equality)", ! (cS[aStar] > 11 aStar)];
ctrl["claim 'with the A2 top order 1/2 at E5&E6 the quintic tail rate is unchanged' fails", Module[{save = pui["E5&E6"], r},
   pui["E5&E6"] = {1/2, 1/2}; r = indepTail["quintic", 199, 240]; pui["E5&E6"] = save; ! plEqual[r, trFull["quintic"]]]];
ctrl["claim 'a PL function with a decreasing last piece on [S6, oo) is >= a constant' fails (plGeq)", ! plGeq[plLine[210, -1, Sopt[[7]], Infinity], plConst[1, Sopt[[7]], Infinity]]];
ctrl["claim 'the infimum is attained' fails for a region term of slope -1 on [S6, oo) (plMinValue = -oo)", plMinValue[plMin[{RS["p7"], plLine[220, -1, Sopt[[7]], Infinity]}]] === -Infinity];
ctrl["claim 'S1 = 200.8 is in W*' fails (the cut S1 <= 201 - 1/4)", ! inW[ReplacePart[Sopt, 2 -> 1004/5]]];
ctrl["claim 'S5 = 205.7 is in W*' fails (the cut S5 <= 206 - 5/16)", ! inW[ReplacePart[Sopt, 6 -> 2057/10]]];
ctrl["claim 'adding ep^2 zz^2 to LBar keeps the L-term rate 200 - L' fails (1 + 2 (199 - L) < 200 - L above 199)",
  ! plEqual[(rateMemo = <||>; rateOf[dC["Theta"]["LBar"] + Global`ep^2 Global`zz^2, mkCtx["ctrl4", 199, Sopt[[1]], 199]]), fullRate[{"C", "LBar"}]]];
ctrl["claim 'a* = 17/621 without the binding term at S4' fails (with the S4 value replaced by 1, a* > 17/621: S4 is what binds)",
  aStarOf[CS /. {6513/32, 17/96, "split S4"} -> {6513/32, 1, "split S4"}] > 17/621];
ctrl["claim 'a wrong input hash is accepted' fails", ! (hashes["rest.m"] === "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc68")];
ctrl["claim 'the own rate of p7 is 2 in e8-corners.m' fails", ! (cc["p7"]["ownRate"] == 2)];
ctrl["claim 'B_E5&E6 = [S3, 203.6] lies in the usable Tier S range of the E5&E6 chart' fails (usable up to 203 + 17/32)", ! (2036/10 <= usable["E5&E6"][[2]])];
Do[If[boxLo[[i]] > winBox[i][[1]],
   ctrl["claim 'S" <> ToString[i - 1] <> " just below B* (" <> nf[boxLo[[i]] - 1/1000] <> ") keeps a* = 17/621' fails", aStarS[ReplacePart[Sopt, i -> boxLo[[i]] - 1/1000]] < 17/621]];
  If[boxHi[[i]] < winBox[i][[2]],
   ctrl["claim 'S" <> ToString[i - 1] <> " just above B* (" <> nf[boxHi[[i]] + 1/1000] <> ") keeps a* = 17/621' fails", aStarS[ReplacePart[Sopt, i -> boxHi[[i]] + 1/1000]] < 17/621]], {i, {1, 2, 3, 4, 6, 7}}];
ctrl["claim 'the E5&E6 chart term 204 - L in B_p1 up to 203 + 15/16 is dominated by the rest' fails (the band must start at or below 203 + 3/4)",
  ! plGeq[plFromExpr[204 - Lsym, Lsym, 407/2, 3263/16], restPL["p1", 407/2, 3263/16]]];
ctrl["claim 'the lower semicontinuity check accepts a split value above a side limit' fails", ! (SV[[5]]["value"] + 1 <= valAt[termsR["E5&E6"], Sopt[[5]]])];

(* ======================================================================================================== *)
section["A9. data file data/loc.m"];
plDump[f_] := If[f === plINF, "Infinity", <|"x" -> f["x"], "c" -> f["c"], "show" -> plShow[f]|>];
statusA = If[nFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED", "FAILED"];
locData = <|"agent" -> "w5-loc (E8 workflow lr8d5, stage D part 2, D5), 18 Oct 2026", "script" -> "loc-a.wls", "status" -> statusA, "tD" -> 8,
   "Sopt" -> Sopt, "regions" -> RI, "regionOrder" -> regOrder, "lines" -> Sopt, "maximalIntervals" -> MI,
   "terms" -> Association[Table[R -> ({#["name"], #["iv"], plShow[#["pl"]]} & /@ termsR[R]), {R, regOrder}]],
   "termsPL" -> Association[Table[R -> ({#["name"], #["iv"], plDump[#["pl"]]} & /@ termsR[R]), {R, regOrder}]],
   "rhoRegionPL" -> Association[Table[R -> plDump[RS[R]], {R, regOrder}]],
   "splitValues" -> SV, "splitAll" -> Table[splitAllAt[i, Sopt[[i]]], {i, 7}], "candidates" -> CS, "aStar" -> aStar, "aStarArg" -> argA, "rhoMin" -> rhoMin,
   "rhoAtLines" -> (rhoAt /@ Sopt), "rhoAtLevels" -> Thread[lvls -> (rhoAt /@ lvls)],
   "cS" -> <|"lines" -> cSlines, "PL" -> plDump[cSPL], "values" -> {{0, cS[0]}, {1/200, cS[1/200]}, {1/100, cS[1/100]}, {aStar, cS[aStar]}},
     "onStrip" -> "c_S(a) = 17/96 + (145/32) a on [0, a*]; c_S(a) > 11 a iff a < a*"|>,
   "majorantRates" -> Association[KeyValueMap[StringRiffle[#1, " "] -> <|"regionOfSopt" -> plShow[#2], "maximal" -> plShow[maxRate[#1]], "usable" -> plShow[usableRate[#1]], "leadingForm" -> lfNote[#1]|> &, fullRate]],
   "box" -> <|"lo" -> boxLo, "hi" -> boxHi, "S4" -> 6513/32, "regionIntervals" -> IR, "aStarAtCorners" -> Union[cornerA], "interiorRatioMin" -> Min[Cases[Flatten[Values[interiorRatios], 1], {_, r_} :> r]]|>,
   "aStarHalfway" -> <|"S" -> Shalf, "aStar" -> aHalf|>, "tailRangesBox" -> tailRows, "conditionDprime" -> <|"rows" -> dRows, "min" -> dMin|>,
   "obstacleDistancesBox" -> <|"minT8" -> distMin, "minTCoefficient" -> tCoefMin|>, "widths" -> widths,
   "constants" -> locB, "inputs" -> hashes,
   "scripts" -> <|"loc-lib.wl" -> sha256[FileNameJoin[{myDir, "loc-lib.wl"}]], "loc-a.wls" -> sha256[FileNameJoin[{myDir, "loc-a.wls"}]],
     "loc-b.wls" -> sha256[FileNameJoin[{myDir, "loc-b.wls"}]]|>,
   "note" -> "rho_S per region = the minimum of the listed terms (rates of e^{-r t}), each on its interval; at a split line the minimum over both adjacent regions, all four tail rates and the two crossing tails. PL functions: <|x -> break points, c -> {a, b} meaning a + b L|>. a*(S) = min over 199 <= L < 210 of rho_S(L)/(210 - L); c_S(a) = min over L >= 199 of rho_S(L) + a (L - 199). The constants of the proof are those of data/loc-b.m (loc-b.wls)."|>;
If[writeData, Global`pkgPut[locData, FileNameJoin[{myDir, "data", "loc.m"}]]; Print["  written data/loc.m (status ", statusA, "), sha256 ", sha256[FileNameJoin[{myDir, "data", "loc.m"}]]];
  chk["data/loc.m re-read: a*, the split values and the box", Module[{d = Global`pkgGet[FileNameJoin[{myDir, "data", "loc.m"}]]},
    d["aStar"] == 17/621 && (#["value"] & /@ d["splitValues"]) == (#["value"] & /@ SV) && d["box"]["lo"] == boxLo && d["status"] === statusA]];
  If[! (nFail == 0 && nCtrlSeen == nCtrl) && statusA === "CERTIFIED",
   Global`pkgPut[Append[locData, "status" -> "FAILED"], FileNameJoin[{myDir, "data", "loc.m"}]]; Print["  data/loc.m rewritten with status FAILED"]],
  Print["  (nowrite: data/loc.m not written)"]];
summaryExit[];
