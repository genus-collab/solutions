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
(* loc-b.wls -- agent w5-loc (E8 large radius, workflow lr8d5, stage D part 2, task D5), 18 Oct 2026.
   THE EXACT INEQUALITIES OF THE PROOF OF THE LOCATED BOUND (exact rational arithmetic; every bound for ALL t >= 8), adapted from the
   E7 role's loc-b.wls:
   B0 certified constants (e^{-4}, e^x and log enclosures by partial sums with remainders);
   B1 the last runs at p7 (levels L >= 210 + 1/2): theta constant with Theta_p7 <= Kth delta; the model variable in the range of the A4
      top tail; the A4 top density |w - 1/5| <= Kw y^{-1/5}; PhiTop applies; the integral of the decaying integrand, uniform in a;
   B2 the C pieces: |w3| <= (16/5) e^{(L - 199) t}, the lowest level Re ell >= 199 t - 1/25, |lambda^ex| >= 24/25, the Delta ratio X,
      the log-length of a leg <= 7 t, the length in ell of a C piece <= 3 t, the critical-point shift;
   B3 the tail constants at the crossings: D(y) <= K y^{-r} (tops) and D(y) <= K y^{r} (bottoms) on the ranges used;
   B4 the strip factors on -1/4 < Re h < 0 and on the identification strip; the strip lies in Omega;
   B5 the lift factor (heights of the representatives);
   B6 data/loc-b.m (the constants, status).  Usage: run-wl-par.sh 300 loc-b.wls [nowrite] *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "loc-lib.wl"}]];
writeData = ! MemberQ[Rest[$ScriptCommandLine], "nowrite"];
lr8d5 = Global`pkgParentDirectory[myDir];
proj = Global`pkgVProj;
lr8d4 = proj <> "/work/route2e8/lr8d4";
Print["loc-b.wls  ", DateString[], "  (w5-loc, D5: the exact inequalities of the located bound)"];

section["B0. inputs (full sha256) and certified constants"];
inFiles = <|
   "local-p7.m" -> {lr8d4 <> "/d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "local-p7-top.m" -> {lr8d4 <> "/d3-a4/data/local-p7-top.m", "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"},
   "local-C.m" -> {lr8d4 <> "/d3-node/data/local-C.m", "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a"},
   "local-base.m" -> {lr8d4 <> "/d3-node/data/local-base.m", "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8"},
   "d12.m" -> {lr8d4 <> "/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   "tails.m" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "tails.m"}], "607d479864fe32b4ae41b94af129cd42a342f100ff0b87db560bbf912ef3785e"},
   "major2.m" -> {FileNameJoin[{lr8d5, "w5-rest", "data", "major2.m"}], "da0e47f87ffe863f9d7813beea08b979f7eabe5a9bb318872eaad293bae2e3c5"},
   "rep.m" -> {FileNameJoin[{lr8d5, "w5-rep", "data", "rep.m"}], "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"}|>;
hashes = Association[KeyValueMap[#1 -> sha256[#2[[1]]] &, inFiles]];
KeyValueMap[Print["  ", StringPadRight[#1, 15], hashes[#1], If[hashes[#1] === inFiles[#1][[2]], "  ok", "  MISMATCH"]] &, inFiles];
chk["every input has its full sha256 of record", AllTrue[Keys[inFiles], hashes[#] === inFiles[#][[2]] &]];
dp7 = Global`pkgGet[inFiles["local-p7.m"][[1]]]; dp7t = Global`pkgGet[inFiles["local-p7-top.m"][[1]]]; dC = Global`pkgGet[inFiles["local-C.m"][[1]]];
base = Global`pkgGet[inFiles["local-base.m"][[1]]]; d12 = Global`pkgGet[inFiles["d12.m"][[1]]]; tails = Global`pkgGet[inFiles["tails.m"][[1]]];
major2 = Global`pkgGet[inFiles["major2.m"][[1]]]; rep = Global`pkgGet[inFiles["rep.m"][[1]]];
chk["the records are certified (LR8D4 chart files CERTIFIED-LOCAL; tails.m, major2.m CERTIFIED; rep.m CERTIFIED)",
  dp7["status"] === "CERTIFIED-LOCAL" && dp7t["status"] === "CERTIFIED-LOCAL" && dC["status"] === "CERTIFIED-LOCAL" &&
   base["status"] === "CERTIFIED-LOCAL" && tails["status"] === "CERTIFIED" && major2["status"] === "CERTIFIED" && StringStartsQ[rep["status"], "CERTIFIED"]];
expLo[x_, n_ : 30] := Sum[x^k/k!, {k, 0, n}];                         (* <= e^x for x >= 0 *)
expHi[x_, n_ : 30] := Sum[x^k/k!, {k, 0, n}] + 3 x^(n + 1)/(n + 1)!;   (* >= e^x for 0 <= x <= 1 *)
(* log x for rational x > 1: 2 atanh(z), z = (x - 1)/(x + 1); partial sums from below, plus the geometric remainder from above *)
logLo[x_, n_ : 40] := Module[{z = (x - 1)/(x + 1)}, 2 Sum[z^(2 k + 1)/(2 k + 1), {k, 0, n}]];
logHi[x_, n_ : 40] := Module[{z = (x - 1)/(x + 1)}, logLo[x, n] + 2 z^(2 n + 3)/((2 n + 3) (1 - z^2))];
(* for large x: log x = k log 2 + log(x/2^k) with 1 <= x/2^k < 2 (both series then converge fast; lower bounds add up) *)
logLoR[x_] := Module[{k = Floor[N[Log[2, x], 30]]}, If[x/2^k < 1, k = k - 1]; If[x/2^k >= 2, k = k + 1]; k logLo[2] + logLo[x/2^k]];
eB = 18317/10^6; dB = eB^2;
chk["eB = 18317/10^6 >= e^{-4} (eB times a lower partial sum of e^4 is >= 1), hence e^{-t/2} <= eB and delta = e^{-t} <= eB^2 for t >= 8",
  eB expLo[4] >= 1];
ctrl["18315/10^6 >= e^{-4} is refuted (18315/10^6 times an upper bound of e^4 is < 1)", 18315/10^6 expHi[1]^4 < 1];
chk["the log enclosures are consistent: logLo(4) <= log 4 <= logHi(4) brackets the interval of rep.m (width < 1e-12)",
  logLo[4] <= rep["bounds"]["constants"]["logBox"]["log4"][[2]] && rep["bounds"]["constants"]["logBox"]["log4"][[1]] <= logHi[4] && logHi[4] - logLo[4] < 10^-12];

section["B1. the last runs at p7 (levels L >= L1 = 210 + 1/2, y = |lambda_p7| >= e^{t/2}), all t >= 8"];
thF = dp7["Theta"][Global`y, Global`delta];
thCoef = CoefficientList[thF, Global`delta];
Print["  Theta_p7 = ", ts[thF]];
chk["Theta_p7 does not depend on y (theta_p7 = log(lambdaS/lambda_c(t)) is constant along the fibre) and is A1 delta + A2 delta^2 + A3 delta^3 with A_i > 0",
  FreeQ[thF, Global`y] && Length[thCoef] == 4 && thCoef[[1]] == 0 && AllTrue[Rest[thCoef], # > 0 &]];
Kth = thCoef[[2]] + thCoef[[3]] dB + thCoef[[4]] dB^2;
thB7 = dp7["thetaBound"];
Print["  Kth = ", nf[Kth], " (Theta_p7 <= Kth delta for t >= 8);  stored thetaBound = ", nf[thB7]];
(* run1 asserted Kth <= 1.2506, a miscalculation of mine (the A2 eB^2 term, 4.4e-4, was forgotten): it failed, correctly; the
   certified constant is Kth = 1.25096, and the claim is now the correct one, Kth <= 1.2510 *)
chk["Theta_p7 <= Kth delta with Kth <= 1.2510 for all t >= 8, and Kth eB^2 <= thetaBound (the stored t-independent bound is the value at t = 8)",
  Kth <= 12510/10000 && Kth dB <= thB7];
ctrl["claim 'Kth <= 1.2509' fails (sharpness: Kth = 1.25096)", ! (Kth <= 12509/10000)];
y4 = expLo[4];
chk["on the last runs y >= e^{t/2} >= e^4 >= 54 and the model variable |lam| = y e^{Re theta} >= y (1 - thetaBound) >= 32, so |lam|^{1/5} >= 2: the A4 top tail of Lemma TAILS applies",
  y4 >= 54 && y4 (1 - thB7) >= 32];
a4top = tails["A4"]["top"]["perRoot"];
chk["Lemma TAILS (tails.m): A4 top |w - 1/5| <= 1/(25 (y^{1/5} - 1)) and, for y >= 32, <= 2/(25 y^{1/5})",
  Simplify[a4top[Global`yy] - 1/(25 (Global`yy^(1/5) - 1))] === 0 && Simplify[tails["A4"]["top"]["y>=32"][Global`yy] - 2/(25 Global`yy^(1/5))] === 0];
Kw = 2/25 expHi[thB7/5];
Print["  Kw = ", nf[Kw], ":  |w(lamEx) - 1/5| <= 2/(25 |lam|^{1/5}) <= Kw y^{-1/5}"];
chk["Kw = (2/25) e^{thetaBound/5} <= 801/10000: on the last runs the model density of the corner form (slope 0 at the A4 top, traceless coefficients) is <= (sum |c'_i|) Kw y^{-1/5}",
  Kw <= 801/10000];
Ktop = dp7t["Ktop"];
chk["PhiTop (local-p7-top.m): |phi_i - c| <= Ktop delta y^{-1/5} for y >= Y0 = 32, Ktop <= 0.73810352; Y0 <= e^4 <= y on the last runs, so the traceless Phi term obeys |Phi_gamma| <= N(gamma) Ktop delta y^{-1/5} there",
  dp7t["Y0"] == 32 && Ktop <= 73810352/10^8 && y4 >= dp7t["Y0"] &&
   Simplify[dp7t["PhiTop"][Global`y, Global`delta] - Ktop Global`delta Global`y^(-1/5)] === 0];
intId = Integrate[Exp[-Global`a Global`x - (Global`x - 210 Global`t)/5], {Global`x, (421/2) Global`t, Infinity},
   Assumptions -> Global`a >= 0 && Global`t > 0];
chk["the integral identity int_{L1 t}^oo e^{-a x} e^{-(x - 210 t)/5} dx = e^{-(a L1 + 1/10) t}/(a + 1/5) (L1 = 421/2), hence <= 5 e^{-(a L1 + 1/10) t} uniformly in a >= 0",
  Simplify[intId - Exp[-(Global`a 421/2 + 1/10) Global`t]/(Global`a + 1/5), Assumptions -> Global`a >= 0 && Global`t > 0] === 0];
ctrl["claim 'the A4 top root bound applies from the level 210 (y >= 1)' fails: there |lam| >= e^{-thetaBound} < 32", ! (1 (1 - thB7) >= 32)];
ctrl["claim 'Kw <= 2/25' fails (sharpness: the factor e^{thetaBound/5} > 1)", ! (Kw <= 2/25)];
ctrl["claim 'Theta_p7 <= (5/4) delta' fails (A1 = 1.2505.. > 5/4)", ! (thCoef[[2]] <= 5/4)];

section["B2. the C pieces (the starts of labels 1, 6 and the 56 C-turns)"];
KDelta = dC["thetaBound"]["KDelta"]; nu = base["upperRoot"]["nuAtLam0"]; kap0 = major2["kap0"];
Print["  KDelta = ", nf[KDelta], " (|Delta_C| <= KDelta e^{-3t/2}, local-C.m);  nu(2) = ", nf[nu], ";  kap0 = ", nf[kap0], " (|lambda*_t - 1| <= kap0, major2.m)"];
chk["the node constants: KDelta = 432307/10^5, nu(|lambda_C| = 2) <= 1.000682 (N2 (b), Lam0 = 2), |zeta| >= 3/4 on every C piece (major2.m rhoMin), Kc = 2 (|zeta_c -+ 1| <= 2 e^{-t})",
  KDelta == 432307/100000 && base["upperRoot"]["Lam0"] == 2 && nu <= 1000682/10^6 && major2["rhoMin"] == 3/4 && major2["criticalPoint"]["Kc"] == 2];
(* (a) |lambda_C| <= 2 on the node sheet with |zeta| >= 3/4: |r| |zeta + 1/zeta| = |1 + r^2 + Delta - lambda_C| <= 3 + |r|^2 + |Delta|,
   |zeta| <= |zeta + 1/zeta| + 4/3, so |w3| = |r| |zeta| <= 3 + eB^2 + KDelta eB^3 + (4/3) eB *)
w3hi = 3 + eB^2 + KDelta eB^3 + 4/3 eB;
Print["  |w3| <= ", nf[w3hi], " where |lambda_C| <= 2"];
chk["|w3| <= 3.025 on the C pieces where |lambda_C| <= 2, and |w3| <= |lambda_C| + nu <= (151/100) |lambda_C| where |lambda_C| >= 2",
  w3hi <= 3025/1000 && 2 + nu <= 151/100 2];
(* (c) the lowest level: on the rays |lambda_C| >= |lambda*_t| >= 1 - kap0; on the circles of radius e^{-t/2}/100 in ell,
   |lambda_C| >= |lambda*_t| e^{-e^{-t/2}/100}; e^{-x} >= 1 - x; e^{-1/25} <= 1 - 1/25 + 1/1250 *)
lamLo = (1 - kap0) (1 - eB/100);
chk["|lambda_C| >= (1 - kap0)(1 - eB/100) >= e^{-1/25} on every C piece, so Re ell >= 199 t - 1/25 (the lowest level of the C pieces)",
  lamLo >= 1 - 1/25 + 1/1250];
chk["hence |w3| <= (16/5) e^{(L - 199) t} on every C piece (3.025 e^{1/25} <= 16/5 and 151/100 <= 16/5) and |w3| >= (3/4) e^{-t/2} (w5-rest M4)",
  w3hi expHi[1/25] <= 16/5 && 151/100 <= 16/5];
lexLo = lamLo - KDelta eB^3;
chk["|lambda^ex| = |lambda_C - Delta_C| >= 24/25 on every C piece", lexLo >= 24/25];
xMax = KDelta eB^3/lexLo; XMax = xMax/(1 - xMax);
Print["  |Delta_C/lambda^ex| <= ", nf[xMax], ",  X = x/(1 - x) <= ", nf[XMax]];
chk["X := |x|/(1 - |x|) <= 3/10^5 for x = Delta_C/lambda^ex, so |(1 + x)^h - 1| <= |h| X e^{|h| X} with X <= 3/10^5 (E7 m3)", XMax <= 3/10^5];
(* (g) the log-length of a leg in zeta: M5 (major2.m length): <= boxes on [s1, Send], <= Kt log(s/Send) beyond, s <= e^{(S0 - 199 + 1/2) t}
   at the S0 end (|lambda_C| = |lambda*| e^x <= e^{(S0 - 199) t}, s <= |lambda*| e^x/ep); S0 <= 199 + 7/12; plus the segment in D_c,
   log-length <= (1/4 + 2 e^{-t})/(3/4) <= 1/2 *)
boxes = major2["length"]["boxes"]; Kt = major2["length"]["Kt"]; Send = major2["length"]["Send"];
legAt8 = boxes + 1/2 + Kt ((7/12 + 1/2) 8 - logLoR[Send]);
Print["  log Send >= ", nf[logLoR[Send]], " (exact lower bound; log Send = ", nf[Log[N[Send, 30]]], ")"];
Print["  boxes = ", nf[boxes], ", Kt = ", nf[Kt], ", Send = ", nf[Send], ";  leg log-length bound at t = 8: ", nf[legAt8], " (slope ", nf[Kt 13/12], ")"];
chk["the log-length in zeta of each leg of a C piece is <= boxes + 1/2 + Kt ((13/12) t - log Send) <= 7 t for all t >= 8 (linear in t: true at t = 8, slope Kt 13/12 <= 7)",
  legAt8 <= 7 8 && Kt 13/12 <= 7 && Send > 1];
(* (h) the length in ell of a C piece: two legs (S0 - 199) t + 1/25 each, the loop 2 pi e^{-t/2}/100, two connectors on S0 of length <= 2 pi each *)
piHi = 3141592653589794/10^15; piLo = 3141592653589793/10^15;
CpieceAt8 = 2 ((7/12) 8 + 1/25) + 2 piHi eB/100 + 4 piHi;
chk["the length in ell of every C piece is <= 3 t for all t >= 8 (true at t = 8: bound 21.98 <= 24; slope 7/6 <= 3)", CpieceAt8 <= 3 8 && 7/6 <= 3];
chk["the critical-point shift: the model form 2 dzeta/zeta on the segment from +-1 to zeta_c (|zeta| >= 3/4) has integral <= 2 Kc e^{-t}/(3/4) = (16/3) e^{-t}",
  2 major2["criticalPoint"]["Kc"]/(3/4) == 16/3];
ctrl["claim '|w3| <= 3.02 where |lambda_C| <= 2' fails (bound 3.0247)", ! (w3hi <= 302/100)];
ctrl["claim '|lambda^ex| >= 0.963 on the C pieces' fails (bound 0.96282)", ! (lexLo >= 963/1000)];
ctrl["claim 'the leg log-length is <= 6 t at t = 8' fails (sharpness of the 7 t)", ! (legAt8 <= 6 8)];

section["B3. the tail constants at the crossings (Lemma TAILS, tails.m): D(y) <= K y^{-r} at the tops, <= K y^{r} at the bottoms"];
yv = Global`yv;
Ttop = <|"C" -> 67/25, "A1" -> 2^(-3/2), "A2" -> 5/9, "A3" -> 1/8|>;
TtopRange = <|"C" -> 4, "A1" -> 1/2, "A2" -> 2, "A3" -> 16|>;
Tbot = <|"A1" -> 25/11, "A2" -> 17/40 + 57/100, "A3" -> 3/5 + 131837/100000, "A4" -> (1408/1170)/16 + 15/92|>;
TbotRange = <|"A1" -> 7/50, "A2" -> 1/16, "A3" -> 1/12, "A4" -> 1/64|>;
chk["the stored tail functions are the ones used: C top (67/25)/y; A1 top (1/2)(4y - 1)^{-1/2}, bottom y/(1 - 4y); A2 top 1/(9 (y^{1/3} - 1)), bottom (1/16) 17y/10 and 57 y^{1/2}/100; A3 top 1/(16 (y^{1/4} - 1)), WIDE bottom (1/12) 3y and 131837 y^{1/3}/100000; A4 bottom (1/64) (1408/1170) y and (15/92) y^{1/4}",
  Simplify[tails["C"]["top"]["D"][yv] - 67/25/yv] === 0 && Simplify[tails["A1"]["top"]["perRoot"][yv] - (1/2) (4 yv - 1)^(-1/2)] === 0 &&
   Simplify[tails["A1"]["bottom"]["perRoot"][yv] - yv/(1 - 4 yv)] === 0 && Simplify[tails["A2"]["top"]["perRoot"][yv] - 1/(9 (yv^(1/3) - 1))] === 0 &&
   Simplify[tails["A2"]["bottomE6"]["bigRoot"][yv] - 17 yv/10] === 0 && Simplify[tails["A2"]["bottomE6"]["smallRoots"][yv] - 57 Sqrt[yv]/100] === 0 &&
   Simplify[tails["A3"]["top"]["perRoot"][yv] - 1/(16 (yv^(1/4) - 1))] === 0 && Simplify[tails["A3"]["bottomWide"]["bigRoot"][yv] - 3 yv] === 0 &&
   Simplify[tails["A3"]["bottomWide"]["smallRoots"][yv] - 131837 yv^(1/3)/100000] === 0 &&
   Simplify[tails["A4"]["bottom"]["bigRoot"][yv] - (1408/1170) yv] === 0 && Simplify[tails["A4"]["bottom"]["smallRoots"][yv] - (15/92) yv^(1/4)] === 0];
chk["C top: the certified C constant 2.66875 <= 67/25, range |lambda| >= 4", tails["C"]["top"]["certifiedConstant"] <= 67/25];
chk["A1 top: 4y - 1 >= 2y for y >= 1/2, so (1/2)(4y - 1)^{-1/2} <= 2^{-3/2} y^{-1/2}", Reduce[yv >= 1/2 && 4 yv - 1 < 2 yv, yv, Reals] === False];
chk["A2 top: 2^{1/3} >= 5/4, so for y >= 2, y^{1/3} - 1 >= y^{1/3}/5 and 1/(9 (y^{1/3} - 1)) <= (5/9) y^{-1/3}", (5/4)^3 <= 2];
chk["A3 top: for y >= 16, y^{1/4} - 1 >= y^{1/4}/2, so 1/(16 (y^{1/4} - 1)) <= (1/8) y^{-1/4}", 16^(1/4) == 2];
chk["A1 bottom: y/(1 - 4y) <= (25/11) y for 0 <= y <= 7/50 (per root; the form twice that)", 1/(1 - 4 7/50) == 25/11];
chk["A2 bottom (y <= 1/16): 17y/10 <= (17/40) y^{1/2} and the small roots (57/100) y^{1/2}: D <= (17/40 + 57/100) y^{1/2}", (1/16)^(1/2) == 1/4];
chk["A3 WIDE bottom (y <= 1/12): y^{2/3} <= 1/5 (12^2 >= 5^3), so 3y <= (3/5) y^{1/3}: D <= (3/5 + 1.31837) y^{1/3}", 12^2 >= 5^3];
chk["A4 bottom (y <= 1/64): y^{3/4} <= 2^{-9/2} <= 1/16, so (1408/1170) y <= (1408/1170)/16 y^{1/4}: D <= ((1408/1170)/16 + 15/92) y^{1/4}", 2^9 >= 16^2];
Print["  top constants (K, range): ", Table[k -> {N[Ttop[k], 6], TtopRange[k]}, {k, Keys[Ttop]}]];
Print["  bottom constants (K, range): ", Table[k -> {N[Tbot[k], 6], TbotRange[k]}, {k, Keys[Tbot]}]];
ctrl["claim 'A1 top: 4y - 1 >= 3y for y >= 1/2' fails", Reduce[yv >= 1/2 && 4 yv - 1 < 3 yv, yv, Reals] =!= False];
ctrl["claim '2^{1/3} >= 13/10' fails", ! ((13/10)^3 <= 2)];
ctrl["claim 'y^{2/3} <= 1/6 for y <= 1/12' fails (12^2 < 6^3)", ! (12^2 >= 6^3)];

section["B4. the strip factors and the strip"];
rTops = {1, 1/2, 1/2, 1/2, 1/3, 1/3, 1/4}; rBots = {1, 1, 1, 1/2, 1/2, 1/3, 1/4};   (* at S0, .., S6: top of the corner below, bottom of the corner above *)
aStarExpected = 17/621;
chk["Puiseux orders at the lines S0..S6 (top of the lower corner, bottom of the upper corner) are those of rep.m's crossings (C 1/1; A1 1/2 / 1; A2 1/3 / 1/2; A3 1/4 / 1/3; A4 -/1/4): min r_top = min r_bot = 1/4",
  Min[rTops] == 1/4 && Min[rBots] == 1/4 &&
   AllTrue[Flatten[Table[Module[{cr = rep["strings"][b]["crossings"]}, Table[{c["puiseuxLowerTop"] == rTops[[c["lineIndex"] + 1]],
        c["puiseuxUpperBottom"] == rBots[[c["lineIndex"] + 1]]}, {c, cr}]], {b, Keys[rep["strings"]]}]], TrueQ]];
chk["on the splitting strip -1/4 < Re h < 0: r_top - Re h >= 1/4 and r_bot + Re h > 0 at every crossing (factor 1/(1/4 - a), locally bounded on the open strip); on the identification strip a < 17/621: r_bot + Re h >= 1/4 - 17/621 = 553/2484",
  1/4 - aStarExpected == 553/2484 && 553/2484 > 0];
pjMax = Max[Select[Join[Table[-k/3, {k, 1, 12}], Table[-k/4, {k, 1, 12}]], # < 0 &]];
chk["the strip -1/4 < Re h < 0 lies in Omega: max of P_J = (Z/3 u Z/4) minus 0 on Re h < 0 is -1/4 (d12 D2 (e))", pjMax == -1/4];
chk["the last run's A4 top order 1/5: 1/(1/5 + a) <= 5 for a >= 0 (no factor 1/a)", 1/(1/5) == 5];
ctrl["claim 'the A4 bottom tail converges at Re h = -3/10' fails (r_bot + Re h = -1/20 < 0)", ! (1/4 - 3/10 > 0)];

section["B5. the lift factor"];
hw = rep["facts"]["heightWindowOverPi"]; phC = rep["corners"]["C"]["phaseOverPi"]; dbarMax = Max[Values[rep["bounds"]["dbar"]]];
HoverPi = Abs[phC] + Max[Abs[hw]] + 12/1000;
Print["  heights (Im ell - phi_C)/pi in ", hw, " + dbar/pi;  phi_C/pi = ", phC, ";  max dbar = ", nf[dbarMax], ";  H/pi = ", ts[HoverPi], " = ", nf[HoverPi]];
chk["|Im ell| <= H := (113/12 + 1007/60 + 12/1000) pi on every representative (heights of w5-rep F6, every deviation dbar/pi + the C-turn circles e^{-t/2}/100 <= 12/1000 pi); lift factor Lambda(h) = e^{|Im h| H}",
  hw == {-11/30, 1007/60} && phC == -113/12 && dbarMax + eB/100 <= 12/1000 piLo];

section["B6. data file data/loc-b.m"];
statusB = If[nFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED", "FAILED"];
locB = <|"agent" -> "w5-loc (E8 workflow lr8d5, D5), 18 Oct 2026", "script" -> "loc-b.wls", "status" -> statusB, "tD" -> 8,
   "lastRunP7" -> <|"L1" -> 421/2, "Kth" -> Kth, "thetaBound" -> thB7, "Kw" -> Kw, "Ktop" -> Ktop, "Y0" -> 32, "integralFactor" -> 5, "extraRate" -> 1/10|>,
   "Cpieces" -> <|"KDelta" -> KDelta, "nu" -> nu, "kap0" -> kap0, "w3hiSmall" -> w3hi, "w3K" -> 16/5, "w3Low" -> "(3/4) e^{-t/2}", "lowestLevelShift" -> 1/25,
     "lamExLow" -> 24/25, "XMax" -> 3/10^5, "legLogLength" -> "7 t", "pieceLengthEll" -> "3 t", "shiftConst" -> 16/3, "Kc" -> 2|>,
   "tails" -> <|"top" -> Ttop, "topRange" -> TtopRange, "bottom" -> Tbot, "bottomRange" -> TbotRange, "rTops" -> rTops, "rBots" -> rBots|>,
   "strip" -> <|"splitting" -> {-1/4, 0}, "factorBot" -> "1/(1/4 - a)", "identificationFactorBot" -> 2484/553, "lastRunFactor" -> 5|>,
   "lift" -> <|"HoverPi" -> HoverPi, "Lambda" -> "e^{|Im h| H}"|>, "inputs" -> hashes,
   "scripts" -> <|"loc-lib.wl" -> sha256[FileNameJoin[{myDir, "loc-lib.wl"}]], "loc-b.wls" -> sha256[FileNameJoin[{myDir, "loc-b.wls"}]]|>,
   "note" -> "constants of the proof of the E8 located bound (REPORT section 5); every inequality certified for all t >= 8 in exact rational arithmetic"|>;
If[writeData, Global`pkgPut[locB, FileNameJoin[{myDir, "data", "loc-b.m"}]]; Print["  written data/loc-b.m (status ", statusB, "), sha256 ", sha256[FileNameJoin[{myDir, "data", "loc-b.m"}]]];
  chk["data/loc-b.m re-read: status and constants", Module[{d = Global`pkgGet[FileNameJoin[{myDir, "data", "loc-b.m"}]]}, d["status"] === statusB && d["lastRunP7"]["Kw"] == Kw && d["Cpieces"]["w3hiSmall"] == w3hi]];
  If[! (nFail == 0 && nCtrlSeen == nCtrl) && statusB === "CERTIFIED",
   Global`pkgPut[Append[locB, "status" -> "FAILED"], FileNameJoin[{myDir, "data", "loc-b.m"}]]; Print["  data/loc-b.m rewritten with status FAILED"]],
  Print["  (nowrite: data/loc-b.m not written)"]];
summaryExit[];
