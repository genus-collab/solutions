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
(* rep-a.wls -- agent w5-rep (E8 large radius, workflow lr8d5, stage D part 2), 18 Oct 2026.
   THE CANONICAL REPRESENTATIVES Gamma*_b OF THE NINE E8 STRINGS (the E8 analogue of def:E6Irep / def:E7Irep and of the machine-checked facts
   listed after them), built for a SYMBOLIC split set S = (S0, .., S6); the band [203 + 1/2, 204 + 1/2] lies inside B_p1 = [S4, S5] (no region).
   0. Inputs (sha256 bound and CHECKED), the corner data against the corner table, C1, the link and the type.
   1. The event lists: derived here from the CERTIFIED type of LR8C23 (asm8.m), against LR8/b1's and LR8/b2's event tables event by event;
      the roots and values of b1 = b2; a THIRD implementation of the bookkeeping rules (LR8/b1 REPORT 4 (a1)-(a5), with LR8/a2's A3 and A4
      relabellings and the canonical chart of LR8/b1 REPORT 2) reproduces every root and value; the derived transport tables = b1's.
   2. The representatives (rep-lib buildRep): items, pieces, crossings; the facts F1-F12 (REPORT section 2.5).
   3. data/rep-paths.m.
   Exact arithmetic throughout; every check has a control that must fail. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "rep-lib.wl"}]];
Print["rep-a.wls  ", DateString[], "  ", $Version, "  folder ", myDir];
Print["  rep-lib.wl sha256 ", sha[FileNameJoin[{myDir, "rep-lib.wl"}]], "   rep-a.wls sha256 ", sha[FileNameJoin[{myDir, "rep-a.wls"}]]];

(* =========================================================================================== *)
section["0. inputs and corner data"];
inA = {fAsm, fLink, fEnc, fEv1, fEv2, fGeom1, fGeom2, fCorn, fInt, fM1, fM2, fGrp};
okIn = bindInputs[inA];
chk["sha256 of all twelve input files equal the values of record (BRIEF-LR8D5 1.6)", okIn];
If[! okIn, summaryExit[]];
asm = Global`pkgGet[fAsm]; lk = Global`pkgGet[fLink]; enc = Global`pkgGet[fEnc]; bg1 = Global`pkgGet[fGeom1]; bg2 = Global`pkgGet[fGeom2]; cornTab = Global`pkgGet[fCorn]; cint = Global`pkgGet[fInt];
mm1 = Global`pkgGet[fM1]; mm2 = Global`pkgGet[fM2]; grp = loadGroup[]; loadA34[cint];
yOf = lk["y"]; NOf = lk["N"];
encB = enc["bounds"];
chk["the asm8 status is CERTIFIED-LOCAL (LR8C23: the type for t >= 5)", asm["status"] === "CERTIFIED-LOCAL"];
chk["tracker order (1, 2, 2', 3, 3', 4, 4', 5, 6) and N = (0, 8, 7, 7, 7, 8, 7, 7, 7) in asm8, link, b1-geom and b2-geom",
  asm["trackerOrder"] === labels && lk["trackerOrder"] === labels && bg1["labels"] === labels && bg2["labels"] === labels &&
   asm["N"] === {0, 8, 7, 7, 7, 8, 7, 7, 7} && (NOf /@ labels) === asm["N"] && bg1["N"] === asm["N"] && bg2["N"] === asm["N"]];
chk["corners of the labels: asm8 = link = C1 = b1-geom = b2-geom = rep-lib (C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-)",
  AllTrue[labels, asm["corners"][#] === labelCornerRaw[#] && lk["cornerOfTrackerLabel"][#] === labelCornerRaw[#] &&
      enc["cornerOfLabel"][#] === labelCornerRaw[#] &] && bg1["corners"] === (labelCornerRaw /@ labels) && bg2["corners"] === (labelCornerRaw /@ labels)];
chk["levels and phases/pi of the nine labels: C1 = asm8 = rep-lib; the corner table (a1) and the corner integrals (a2) agree for all nine corner entries",
  AllTrue[labels, encB[#]["level"] == cLevel[labelCorner[#]] && asm["levels"][#] == cLevel[labelCorner[#]] && encB[#]["phaseOverPi"] == cPhase[labelCorner[#]] &] &&
   AllTrue[Keys[cornTab["corners"]], cornTab["corners"][#]["level"] == cLevel[cornerOf[#]] && cornTab["corners"][#]["phaseOverPi"] == cPhase[cornerOf[#]] &] &&
   AllTrue[cint["corners"], #["level"] == cLevel[cornerOf[#["corner"]]] && #["phaseOverPi"] == cPhase[cornerOf[#["corner"]]] &]];
chk["model types: rep-lib = b1-geom = b2-geom (tracker order C, A4, A2, A3, A1, A2, A1, A1, C) = the corner table and a2",
  (cType[labelCorner[#]] & /@ labels) === bg1["types"] === bg2["types"] === {"C", "A4", "A2", "A3", "A1", "A2", "A1", "A1", "C"} &&
   AllTrue[Keys[cornTab["corners"]], cornTab["corners"][#]["model"] === cType[cornerOf[#]] &] && AllTrue[cint["corners"], #["model"] === cType[cornerOf[#["corner"]]] &]];
chk["the W_p simple roots in slot order (rep-lib cWp) = a2's cornerRoots for all nine corner entries; Puiseux orders (bottom, top) = the corner table",
  AllTrue[cint["corners"], #["cornerRoots"] === cWp[cornerOf[#["corner"]]] &] &&
   AllTrue[Keys[cornTab["corners"]], ToExpression["{" <> StringReplace[cornTab["corners"][#]["Puiseux"], {"(" -> "", ")" -> ""}] <> "}"] === cPuiseux[cornerOf[#]] &]];
chk["arg(lambda*_p)/pi of the canonical logarithm (C1 logLamStarCan at r = 0): A1, A3 -> 1; A2, A4, C -> 0 (= link argLambdaStarOverPi)",
  AllTrue[labels, Im[encB[#]["logLamStarCan"] /. Global`r -> 0]/Pi == cArg[labelCorner[#]] == lk["argLambdaStarOverPi"][#] &]];
chk["y_b = phase/pi + arg/pi + 2 N_b for all nine labels (link y = asm8 y)", AllTrue[labels, yOf[#] == cPhase[labelCorner[#]] + cArg[labelCorner[#]] + 2 NOf[#] == asm["y"][#] &]];
chk["l_b of the positions (asm8 l = link lp) = log|lambda*_p| at r = 0: 0 (C), -log 4 (A1), -log(27/4) (A2), -log(256/27) (A3), -log(3125/256) (A4)",
  AllTrue[labels, FullSimplify[asm["l"][#] - lExact[#]] === 0 && FullSimplify[lk["lp"][#] - lExact[#]] === 0 &&
      FullSimplify[Re[encB[#]["logLamStarCan"] /. Global`r -> 0] - lExact[#]] === 0 &]];
chk["the E8 Cartan matrix: symmetric, det 1, chain 1-2-3-4-5-6-7 with 8 on 3; 120 positive roots; dims (1,2,2,3,3,4,4,5,6)",
  Cart === Transpose[Cart] && Det[Cart] == 1 && Cart[[3, 8]] == -1 && Cart[[2, 3]] == -1 && Cart[[6, 7]] == -1 && Cart[[3, 4]] == -1 &&
   Length[posRoots] == 120 && dimsIrr === {1, 2, 2, 3, 3, 4, 4, 5, 6} && irrNames === labels];

(* =========================================================================================== *)
section["1. the event lists: the certified type, LR8/b1, LR8/b2, and the rules"];
ev1 = parseB1[fEv1]; p2 = parseB2[fEv2]; ev2 = p2["events"];
Print["  b1 events per label: ", Table[b -> Length[ev1[b]], {b, labels}], "   b2: ", Table[b -> Length[ev2[b]], {b, labels}], "   b2 unparsed lines: ", p2["unparsed"]];
chk["the two event tables parse completely: 874 event lines each, every b1 line has 8 fields, every b2 line matches the format",
  Keys[ev1] === labels && Keys[ev2] === labels && Total[Length /@ Values[ev1]] == 874 && Total[Length /@ Values[ev2]] == 874 &&
   AllTrue[Flatten[Values[ev1]], #["ntok"] == 8 &] && p2["unparsed"] == 0 &&
   AllTrue[labels, (#["i"] & /@ ev1[#]) === Range[Length[ev1[#]]] && (#["i"] & /@ ev2[#]) === Range[Length[ev2[#]]] &]];
evType = Association[Table[b -> evFromType[b, asm["type"]], {b, labels}]];
mism[evs_, ref_, keyF_] := If[Length[evs] != Length[ref], 10^6, Count[MapThread[#1 === #2 &, {myKey /@ evs, keyF /@ ref}], False]];
mm1T = Table[b -> mism[evType[b], ev1[b], b1Key], {b, labels}]; mm2T = Table[b -> mism[evType[b], ev2[b], b2Key], {b, labels}];
Print["  events per string (from the type): ", Table[b -> Length[evType[b]], {b, labels}]];
Print["  mismatches type vs b1: ", mm1T, ";  type vs b2: ", mm2T];
chk["the event lists derived from the CERTIFIED type (start; per edge the crossings in order; per vertex: C-turn, U-turn = two passages, pass) equal LR8/b1's AND LR8/b2's event tables event by event (kind, corner, gap or lift, direction), all nine strings, 874 events",
  AllTrue[mm1T[[All, 2]], # === 0 &] && AllTrue[mm2T[[All, 2]], # === 0 &]];
idsOK = AllTrue[labels, Function[b, AllTrue[Range[Length[evType[b]]], Function[i, With[{e = evType[b][[i]], x = ev2[b][[i]]},
        If[KeyExistsQ[e, "id"] && e["kind"] =!= "cross", x["id"] =!= None && idLab[x["id"]] === e["id"], x["id"] === None]]]]]];
chk["the vertex of every start, pass, U-turn passage and C-turn (type id {label, n}) = LR8/b2's vertex column; crossings carry no vertex", idsOK];
chk["the hairpin flag of the type's C-turns equals LR8/b1's marking Cturn(hairpin) (8 hairpins)",
  AllTrue[labels, Module[{e1 = Select[evType[#], #["kind"] === "cturn" &], e2 = Select[ev1[#], MatchQ[#["tag"], "Cturn" | "Cturn(hairpin)"] &]},
      (TrueQ[#["hairpin"]] & /@ e1) === ((#["tag"] === "Cturn(hairpin)") & /@ e2)] &] && Count[Flatten[Values[ev1]], x_ /; x["tag"] === "Cturn(hairpin)"] == 8];
allEv = Flatten[Values[evType], 1];
cnt[k_] := Count[allEv, e_ /; e["kind"] === k];
tot = <|"events" -> Length[allEv], "starts" -> cnt["start"], "crossings" -> cnt["cross"], "Cturns" -> cnt["cturn"],
   "CturnsCW" -> Count[allEv, e_ /; e["kind"] === "cturn" && TrueQ[e["cw"]]], "CturnHairpins" -> Count[allEv, e_ /; e["kind"] === "cturn" && TrueQ[e["hairpin"]]],
   "Uturns" -> cnt["uturn1"], "UturnPassages" -> cnt["uturn1"] + cnt["uturn2"], "passes" -> cnt["pass"],
   "UturnsByCorner" -> Counts[#["corner"] & /@ Select[allEv, #["kind"] === "uturn1" &]], "passesByCorner" -> Counts[#["corner"] & /@ Select[allEv, #["kind"] === "pass" &]]|>;
Print["  totals: ", tot];
chk["874 events = 9 starts + 582 crossings + 56 C-turns (0 clockwise, 8 hairpins) + 108 U-turn passages (54 U-turns: 51 at p7, 3 at E6&E7) + 119 passes (61 E6&E7, 48 p1, 9 p7, 1 E4&E5); = asm8's totals",
  tot["events"] == 874 && tot["starts"] == 9 && tot["crossings"] == 582 && tot["Cturns"] == 56 && tot["CturnsCW"] == 0 && tot["CturnHairpins"] == 8 &&
   tot["Uturns"] == 54 && tot["UturnPassages"] == 108 && tot["passes"] == 119 && Sort[Normal[tot["UturnsByCorner"]]] === Sort[{"p7" -> 51, "E6&E7" -> 3}] &&
   Sort[Normal[tot["passesByCorner"]]] === Sort[{"E6&E7" -> 61, "p1" -> 48, "p7" -> 9, "E4&E5" -> 1}] &&
   asm["totals"]["events"] == 874 && asm["totals"]["crossings"] == 582 && asm["totals"]["Uturns"] == 54 && asm["totals"]["passes"] == 119 &&
   asm["totals"]["Cturns"] == 56 && asm["totals"]["Cturns ccw"] == 56];
vertsAll = Flatten[Table[asm["type"][b]["verts"], {b, labels}], 1];
chk["every vertex has local lift k = n + N_label; every C-turn is at a lift (1, k) of u_1 (C+), side +1 (counterclockwise), legs to the right (dIn = -1, dOut = +1)",
  AllTrue[vertsAll, #["k"] == #["id"][[2]] + NOf[labelOfJ[#["id"][[1]]]] &] &&
   AllTrue[Select[vertsAll, #["type"] === "Cturn" &], #["id"][[1]] == 1 && #["corner"] === "C+" && #["side"] == 1 && #["dIn"] == -1 && #["dOut"] == 1 &]];
chk["U-turns reverse the direction (dOut = -dIn), passes keep it; all 54 U-turns turn UPWARDS first (dIn = +1); the starts have k = nStart + N_b",
  AllTrue[Select[vertsAll, #["type"] === "Uturn" &], #["dOut"] == -#["dIn"] && #["dIn"] == 1 &] && AllTrue[Select[vertsAll, #["type"] === "pass" &], #["dOut"] == #["dIn"] &] &&
   AllTrue[labels, asm["type"][#]["start"]["k"] == asm["type"][#]["start"]["id"][[2]] + NOf[#] && labelOfJ[asm["type"][#]["start"]["id"][[1]]] === # &]];
(* controls on the derivation *)
flipType = Association[Table[b -> Append[asm["type"][b], "verts" -> Map[If[#["type"] === "Uturn", Append[#, "side" -> -#["side"]], #] &,
       asm["type"][b]["verts"]]], {b, labels}]];
ctrl["the U-turn rule with the first passage on the wrong side of the obstacle is refused (the event lists differ from LR8/b1's)",
  Total[Table[mism[evFromType[b, flipType], ev1[b], b1Key], {b, labels}]] > 0];
shiftType = Association[Table[b -> Append[asm["type"][b], "verts" -> Map[If[#["corner"] === "p7", Append[#, "k" -> #["k"] + 1], #] &,
       asm["type"][b]["verts"]]], {b, labels}]];
ctrl["the lifts of the p7 vertices shifted by one (a wrong N_2) are refused", Total[Table[mism[evFromType[b, shiftType], ev1[b], b1Key], {b, labels}]] > 0];
(* roots and values: b1 = b2 *)
rvOK = AllTrue[labels, Function[b, AllTrue[Range[Length[ev1[b]]], Function[i, With[{x = ev1[b][[i]], y = ev2[b][[i]]},
        x["rootBefore"] === y["rootBefore"] && x["rootAfter"] === y["rootAfter"] && Expand[x["value"] - y["value"]] === 0]]]]];
chk["the roots before and after and the values of all 874 events agree between LR8/b1 and LR8/b2 (two independent engines)", rvOK];
(* the third implementation of the rules *)
rules = Association[Table[b -> runRules[evType[b]], {b, labels}]];
rulesMism = Table[b -> Count[Range[Length[evType[b]]], i_ /; ! (rules[b][[i]]["rootAfter"] === ev1[b][[i]]["rootAfter"] &&
         Expand[rules[b][[i]]["value"] - ev1[b][[i]]["value"]] === 0)], {b, labels}];
Print["  third implementation of the rules: mismatches with LR8/b1 per string ", rulesMism];
chk["THIRD IMPLEMENTATION: the rules (a1)-(a5) of LR8/b1 (A1, A2 of lem:E6Icorner; A3 and A4 relabellings and P_n from LR8/a2's relabelTopExpr and PnExpr; the canonical chart (I1)-(I4); C-turn s3; the starts with the lift relabelling), run along the certified type, reproduce every root after and every value of LR8/b1 (874 events)",
  AllTrue[rulesMism[[All, 2]], # == 0 &]];
piDer = <|"A2" -> Table[piN["p1", nn], {nn, 0, 5}], "A2'" -> Table[piN["E5&E6", nn], {nn, 0, 5}], "A3" -> Table[piN["E6&E7", nn], {nn, 0, 11}],
   "A4" -> Table[piN["p7", nn], {nn, 0, 19}]|>;
chk["the transport tables pi_n derived from a2's relabellings and the canonical chart = LR8/b1's typed tables: A2 (n mod 6, at p1 and at E5&E6), A3 (n mod 12, E6&E7), A4 (n mod 20, p7)",
  piDer["A2"] === piTableB1["A2"] && piDer["A2'"] === piTableB1["A2"] && piDer["A3"] === piTableB1["A3"] && piDer["A4"] === piTableB1["A4"]];
perOK = AllTrue[Range[-30, 30], piN["p7", #] === piN["p7", # + 20] && piN["E6&E7", #] === piN["E6&E7", # + 12] && piN["p1", #] === piN["p1", # + 6] &] &&
   AllTrue[{10, 5, 4}, Function[d, ! AllTrue[Range[0, 19], piN["p7", #] === piN["p7", # + d] &]]] && ! AllTrue[Range[0, 11], piN["E6&E7", #] === piN["E6&E7", # + 6] &];
chk["periods: the A4 transport at p7 has period EXACTLY 20 (not 10, 5, 4), the A3 transport period 12 (not 6), A2 period 6 (gaps -30..30)", perOK];
(* controls of the rules: each alters ONE rule and must break the agreement with LR8/b1 *)
rulesDiff[misF_] := Total[Table[With[{rr = runRules[evType[b]]}, Count[Range[Length[rr]], i_ /; misF[rr[[i]], ev1[b][[i]]]]], {b, labels}]];
rootMis = Function[{x, y}, x["rootAfter"] =!= y["rootAfter"]];
valMis = Function[{x, y}, Expand[x["value"] - y["value"]] =!= 0];
(* (the period-10 version n -> n mod 10 is not a valid control here: the p7 gaps of the strings are 0..8, where n mod 10 = n; development run 1) *)
ctlA4per4 = Block[{piN = Function[{c, nn}, Module[{ss}, Table[First[First[Position[chartT[c], rhoTop[c, chartB[c][[ss]], If[c === "p7", Mod[nn, 4], nn]]]]],
        {ss, Length[chartB[c]]}]]]}, rulesDiff[rootMis]];
ctrl["a WRONG A4 RELABELLING (the transport at p7 with the period 4 of the small bottom labels only, n -> n mod 4) is refused: " <> ToString[ctlA4per4] <> " roots differ from LR8/b1's", ctlA4per4 > 0];
ctlA4per5 = Block[{piN = Function[{c, nn}, Module[{ss}, Table[First[First[Position[chartT[c], rhoTop[c, chartB[c][[ss]], If[c === "p7", Mod[nn, 5], nn]]]]],
        {ss, Length[chartB[c]]}]]]}, rulesDiff[rootMis]];
ctrl["a WRONG A4 RELABELLING (the transport at p7 with the period 5 of the top labels only, n -> n mod 5) is refused: " <> ToString[ctlA4per5] <> " roots differ from LR8/b1's", ctlA4per5 > 0];
ctlA4sign = Block[{piN = Function[{c, nn}, Module[{ss}, Table[First[First[Position[chartT[c], rhoTop[c, chartB[c][[ss]], If[c === "p7", -nn, nn]]]]],
        {ss, Length[chartB[c]]}]]]}, rulesDiff[rootMis]];
ctrl["a WRONG A4 RELABELLING (the p7 relabelling with the shift of the wrong sign, n -> -n) is refused: " <> ToString[ctlA4sign] <> " roots differ", ctlA4sign > 0];
ctlI4 = Block[{chartB = Append[chartB, "p7" -> {"v1", "v2", "v3", "v4", "v5"}]}, rulesDiff[rootMis]];
ctrl["the naive p7 chart (denying (I4): bottom slots (v1, .., v5) in order) is refused: " <> ToString[ctlI4] <> " roots differ", ctlI4 > 0];
ctlI3 = Block[{chartB = Append[chartB, "E6&E7" -> {"v1", "v2", "v3", "v4"}]}, rulesDiff[rootMis]];
ctrl["the naive E6&E7 chart (denying (I3): bottom slots (v1, .., v4) in order) is refused: " <> ToString[ctlI3] <> " roots differ", ctlI3 > 0];
ctlCt = Block[{cTurnRule = Function[{g, k}, <|"value" -> Expand[-pr[g, alpha[3]] Global`q^(2 k + 2)], "rootAfter" -> g - pr[g, alpha[3]] alpha[3]|>]},
   rulesDiff[valMis]];
ctrl["the C-turn value at the wrong lift (q^{2k+2}) is refused: " <> ToString[ctlCt] <> " values differ", ctlCt > 0];
(* the events with roots and values attached (from LR8/b1, now confirmed by b2 and by the rules) *)
attach[evs_, b_] := Table[Module[{e = evs[[i]], x = ev1[b][[i]]},
    Join[e, <|"rootBefore" -> x["rootBefore"], "rootAfter" -> x["rootAfter"], "value" -> x["value"],
      "unit" -> Which[e["kind"] === "cturn", "K_C+ kappa_C^h", e["kind"] === "start" && e["corner"] === "C", If[b === "6", "K_C- kappa_C^h", "K_C+ kappa_C^h"],
        True, "G_p kappa_p^h (" <> e["corner"] <> ")"]|>]], {i, Length[evs]}];
evR = Association[Table[b -> attach[evType[b], b], {b, labels}]];
chk["the roots are continuous between consecutive events, every start root carries eps_b = 1, and the last root is LR8/b1's and LR8/b2's final root (all nine strings)",
  AllTrue[labels, Function[b, Module[{ev = evR[b]}, AllTrue[Range[Length[ev] - 1], Function[i, ev[[i]]["rootAfter"] === ev[[i + 1]]["rootBefore"]]] &&
       ev1[b][[1]]["eps"] == 1 && Last[ev]["rootAfter"] === mm1["finalRoots"][b] === mm2["finalRoots"][b]]]] &&
   mm1["eps"] === AssociationThread[labels, Table[1, {9}]] && mm2["eps"] === AssociationThread[labels, Table[1, {9}]]];

(* =========================================================================================== *)
section["2. the representatives Gamma*_b (symbolic split set S0..S6)"];
reps = Association[Table[b -> buildRep[b, evR[b]], {b, labels}]];
okBuild = AllTrue[Values[reps], MatchQ[#, {__Association}] &];
chk["every string gives a representative: consecutive events are in the same region (only the two passages of a U-turn) or in adjacent regions (F1)", okBuild];
If[! okBuild, Print["  ", Select[Values[reps], ! MatchQ[#, {__Association}] &]]; summaryExit[]];
pieces = Association[Table[b -> piecesOf[reps[b]], {b, labels}]];
crossings = Association[Table[b -> crossingsOf[reps[b]], {b, labels}]];

(* F1 *)
trans = Flatten[Table[Module[{ev = evR[b]}, Table[{b, i, cRegion[ev[[i]]["corner"]], cRegion[ev[[i + 1]]["corner"]]}, {i, Length[ev] - 1}]], {b, labels}], 1];
trClass[{_, _, R1_, R2_}] := Which[R1 == R2, "same region (U-turn)", Abs[R1 - R2] == 1, "adjacent regions", True, "OTHER"];
trCounts = Counts[trClass /@ trans];
Print["  transitions between consecutive events: ", trCounts];
chk["F1: 865 transitions, no transition other than U-turn / adjacent regions; the same-region transitions are exactly the 54 U-turns",
  Length[trans] == 865 && ! KeyExistsQ[trCounts, "OTHER"] && trCounts["same region (U-turn)"] == 54 && trCounts["adjacent regions"] == 811];
dropEv = Delete[evR["2"], 4];   (* T[2] event 4 = the E5&E6 crossing downward (gap 7): p1 next to p8 *)
Print["  control input: T[2] event 4 = ", KeyTake[evR["2"][[4]], {"kind", "corner", "gap", "dir", "rootBefore", "rootAfter", "value"}]];
dropEv[[3]] = Append[dropEv[[3]], "rootAfter" -> dropEv[[4]]["rootBefore"]];      (* keep the roots continuous so that only the adjacency can fail *)
ctrl["an event list with one crossing removed (T[2] event 4, E5&E6) is refused by the construction as non-adjacent", MatchQ[buildRep["2", dropEv], {"non-adjacent events", ___}]];
ctlOrder = Block[{cRegion = Append[cRegion, "p1" -> 4] ~Append~ ("E5&E6" -> 5)}, Count[trClass /@ (Flatten[Table[Module[{ev = evR[b]},
        Table[{b, i, cRegion[ev[[i]]["corner"]], cRegion[ev[[i + 1]]["corner"]]}, {i, Length[ev] - 1}]], {b, labels}], 1]), "OTHER"]];
ctrl["F1 is not vacuous: with the regions of E5&E6 and p1 exchanged (a wrong level order) " <> ToString[ctlOrder] <> " transitions are not adjacent", ctlOrder > 0];

(* F2 *)
chk["F2: every string ends with an upward pass at p7 whose run continues to Re ell = +oo (last piece in B_p7, exit at infinity)",
  AllTrue[labels, Module[{ev = Last[evR[#]], pc = Last[pieces[#]]}, ev["kind"] === "pass" && ev["corner"] === "p7" && ev["dir"] == 1 &&
      pc["region"] == 7 && pc["exit"] === "infinity"] &]];

(* F3: U-turns *)
uts = Flatten[Table[Module[{ev = evR[b]}, Table[With[{e = ev[[i]]}, <|"string" -> b, "event" -> i, "corner" -> e["corner"], "vertex" -> e["id"],
        "firstDir" -> e["dir"], "farLine" -> If[e["dir"] == 1, regionHi[cRegion[e["corner"]]], regionLo[cRegion[e["corner"]]]],
        "gaps" -> {e["gap"], ev[[i + 1]]["gap"]}, "k" -> e["k"]|>], {i, Select[Range[Length[ev]], ev[[#]]["kind"] === "uturn1" &]}]], {b, labels}], 1];
Print["  U-turns: ", Length[uts], " (", Count[uts, u_ /; u["firstDir"] == 1], " upward first); by corner ", Counts[#["corner"] & /@ uts],
  ";  far lines ", Counts[#["farLine"] & /@ uts]];
Print["  the U-turns at E6&E7: ", Select[uts, #["corner"] === "E6&E7" &]];
chk["F3: 54 U-turns (51 at p7, 3 at E6&E7), ALL turning upwards first; the 51 at p7 are joined at Re ell = +oo, the 3 at E6&E7 have their vertical segment on the upper line S6; the two gaps of every U-turn are the two gaps adjacent to its vertex (k-1, k at p7; k, k+1 at E6&E7)",
  Length[uts] == 54 && AllTrue[uts, #["firstDir"] == 1 &] && Count[uts, u_ /; u["corner"] === "p7" && u["farLine"] === Infinity] == 51 &&
   Count[uts, u_ /; u["corner"] === "E6&E7" && u["farLine"] === Global`S6] == 3 &&
   AllTrue[uts, Sort[#["gaps"]] === Sort[{gapBelow[#["corner"], #["k"]], gapAbove[#["corner"], #["k"]]}] &]];
uSegs = Flatten[Table[Select[reps[b], #["item"] === "seg" && (#["kind"] === "atInfinity" || (#["kind"] === "vert" && #["role"] === "U-turn")) &], {b, labels}], 1];
chk["F3: every U-turn segment lies in the region of its corner (on S6 for E6&E7, at +oo for p7), so that every U-turn is a single piece",
  Length[uSegs] == 54 && AllTrue[uSegs, (#["kind"] === "atInfinity" && #["region"] == 7) || (#["kind"] === "vert" && #["region"] == 6 && #["line"] === Global`S6) &] &&
   AllTrue[labels, Module[{ev = evR[#], pc = pieces[#]}, AllTrue[Select[pc, Length[#["events"]] == 2 &],
        ev[[#["events"][[1]]]]["kind"] === "uturn1" && ev[[#["events"][[2]]]]["kind"] === "uturn2" &]] &] &&
   Count[Flatten[Table[Select[pieces[b], Length[#["events"]] == 2 &], {b, labels}], 1], _] == 54];

(* F4: counts *)
pcCount = Table[b -> Length[pieces[b]], {b, labels}]; crCount = Table[b -> Length[crossings[b]], {b, labels}];
crByLine = KeySort[Counts[Flatten[Table[#["lineIndex"] & /@ crossings[b], {b, labels}]]]];
evCount = Table[b -> Length[evR[b]], {b, labels}];
Print["  events per string: ", evCount];
Print["  pieces per string: ", pcCount, "  total ", Total[pcCount[[All, 2]]]];
Print["  crossings per string: ", crCount, "  total ", Total[crCount[[All, 2]]], ";  by line (0..6 = S0..S6): ", crByLine];
chk["F4: per string 8, 105, 108, 104, 108, 109, 110, 109, 113 events (b = 1, 2, 2', 3, 3', 4, 4', 5, 6); pieces = crossings + 1 for every string; every crossing ends exactly two pieces",
  evCount[[All, 2]] === {8, 105, 108, 104, 108, 109, 110, 109, 113} && AllTrue[labels, Length[pieces[#]] == Length[crossings[#]] + 1 &]];

(* F5, F6: vertical moves and heights (deviations dbar_b/pi with dbar_b at s8; certified in rep-b B1) *)
dbarT8 = Association[Table[b -> rUp[dbarAt[encB[b], b, s8], 12], {b, labels}]];
devY[b_] := dbarT8[b]/piLow;
devOf[Y_] := If[Y[[2]] === None, 0, devY[Y[[2]]]];
vMove[sg_] := Abs[sg["Y2"][[1]] - sg["Y1"][[1]]] + devOf[sg["Y1"]] + devOf[sg["Y2"]];
vsegs = Flatten[Table[Select[reps[b], #["item"] === "seg" && MemberQ[{"vert", "atInfinity"}, #["kind"]] &], {b, labels}], 1];
maxV = Max[vMove /@ vsegs]; maxVlead = Max[Abs[#["Y2"][[1]] - #["Y1"][[1]]] & /@ vsegs];
Print["  vertical segments (incl. the 51 joins at +oo): ", Length[vsegs], ";  largest |Delta Y| (units of pi): leading ", maxVlead, ", with the deviations ", nd[maxV, 10],
  ";  attained by ", Counts[{#["kind"], Lookup[#, "role", "-"]} & /@ Select[vsegs, Abs[#["Y2"][[1]] - #["Y1"][[1]]] == maxVlead &]]];
chk["F5: every vertical move is at most 2 pi (|Delta Im ell| <= pi (|Delta lead| + dbar_a/pi + dbar_b/pi), dbar for t >= 8); the maximum 2 pi is attained exactly by the U-turn joins", maxV <= 2 && maxVlead == 2 &&
   AllTrue[Select[vsegs, Abs[#["Y2"][[1]] - #["Y1"][[1]]] == 2 &], #["kind"] === "atInfinity" || #["role"] === "U-turn" &]];
repsShift = Block[{cPhase = Append[cPhase, "p7" -> cPhase["p7"] + 2]}, Association[Table[b -> buildRep[b, evR[b]], {b, labels}]]];
maxVshift = Max[vMove /@ Flatten[Table[Select[repsShift[b], #["item"] === "seg" && #["kind"] === "vert" &], {b, labels}], 1]];
ctrl["F5 is not vacuous: with the gap heights at p7 one lift higher (a wrong N_2) some vertical move exceeds 2 pi (max " <> nd[maxVshift] <> ")", maxVshift > 2];
heightsOf[sg_] := Switch[sg["kind"], "vert" | "atInfinity", {sg["Y1"], sg["Y2"]}, _, {sg["Y"]}];
allY = Flatten[Table[heightsOf /@ Select[reps[b], #["item"] === "seg" &], {b, labels}], 2];
yMin = Min[(#[[1]] - devOf[#]) - cPhase["C"] & /@ allY]; yMax = Max[(#[[1]] + devOf[#]) - cPhase["C"] & /@ allY];
yMinLead = Min[#[[1]] - cPhase["C"] & /@ allY]; yMaxLead = Max[#[[1]] - cPhase["C"] & /@ allY];
devMax = Max[devOf /@ allY];
Print["  heights (Im ell - phi_C)/pi: leading in [", yMinLead, ", ", yMaxLead, "] = [", nd[yMinLead], ", ", nd[yMaxLead], "];  with the deviations in [",
  nd[yMin, 8], ", ", nd[yMax, 8], "];  largest deviation ", nd[devMax, 6]];
chk["F6: all heights lie in the bounded window [lead min - 1/10, lead max + 1/10] (units of pi): every deviation Im(psi + theta)/pi is at most 1/10 for t >= 8",
  devMax <= 1/10 && yMin >= yMinLead - 1/10 && yMax <= yMaxLead + 1/10];

(* F7 *)
zero8 = Table[0, {8}];
restOK = AllTrue[labels, Module[{ev = evR[#]}, AllTrue[ev, Function[e, If[e["kind"] === "start",
         projInv[e["rootAfter"], e["corner"]] === zero8,
         Expand[projInv[e["rootBefore"], e["corner"]] - projInv[e["rootAfter"], e["corner"]]] === zero8]]]] &];
chk["F7: at every event at a corner p the W_p-invariant part of the root is unchanged (the rest is single-valued near the obstacles of p), and at every start it is zero (s_p = 0 at the starts)", restOK];
restCtl = AllTrue[labels, Module[{ev = evR[#]}, AllTrue[Select[ev, #["corner"] === "p7" && #["kind"] =!= "start" &],
       Expand[projInv[#["rootBefore"], "E6&E7"] - projInv[#["rootAfter"], "E6&E7"]] === zero8 &]] &];
ctrl["F7 is not vacuous: with the Weyl group of E6&E7 in place of that of p7 at the p7 events the rest is NOT invariant", ! restCtl];

(* F8 *)
pcOK = AllTrue[labels, Module[{pc = pieces[#], cr = crossings[#], ev = evR[#]},
     AllTrue[pc, IntegerQ[#["region"]] &] &&
      AllTrue[Range[Length[cr]], Function[j, cr[[j]]["lower"] == Min[pc[[j]]["region"], pc[[j + 1]]["region"]] &&
         cr[[j]]["upper"] == Max[pc[[j]]["region"], pc[[j + 1]]["region"]] && Abs[pc[[j]]["region"] - pc[[j + 1]]["region"]] == 1 &&
         cr[[j]]["dir"] == Sign[pc[[j + 1]]["region"] - pc[[j]]["region"]]]] &&
      AllTrue[pc, Function[p, Which[Length[p["events"]] == 1, True,
          Length[p["events"]] == 2, ev[[p["events"][[1]]]]["kind"] === "uturn1", True, False]]]] &];
chk["F8: every piece lies in one region; consecutive pieces are in adjacent regions and meet at their crossing (direction = sign of the region step); a piece holds one event or the two passages of a U-turn",
  pcOK];
rootAtCross = AllTrue[labels, Module[{items = reps[#], ev = evR[#], ok = True, lastRoot = None},
     Do[Which[it["item"] === "seg" && KeyExistsQ[it, "event"], lastRoot = ev[[it["event"]]]["rootAfter"],
        it["item"] === "seg", If[it["root"] =!= lastRoot, ok = False],
        it["item"] === "cross", If[it["root"] =!= lastRoot, ok = False]], {it, items}]; ok] &];
chk["F8: the root carried by every vertical segment, join at +oo and crossing is the root after the preceding event (no root changes off the events)", rootAtCross];

(* F9: tropical slopes *)
finSl = Table[b -> slopeAt[mm1["finalRoots"][b], 211], {b, labels}];
Print["  slopes above 210 of the final roots: ", finSl];
chk["F9: the top slope of the final root is gamma_3/30 = dim(b)/30 = A_0(b) for all nine strings (LR8/b1 4 (b), lem:E8Inorm)",
  AllTrue[labels, slopeAt[mm1["finalRoots"][#], 211] == dimOf[#]/30 == mm1["finalRoots"][#][[3]]/30 &]];
ctrl["F9 is not vacuous: with E7's base normalisation 1/12 the top slopes are not dim(b)/30",
  ! AllTrue[labels, (slopeAt[mm1["finalRoots"][#], 211] - mm1["finalRoots"][#][[3]]/30 + mm1["finalRoots"][#][[3]]/12) == dimOf[#]/30 &]];
armEv = Flatten[Table[Select[evR[b], #["corner"] =!= "C" &], {b, labels}], 1];
restSlopeOK = AllTrue[armEv, Function[e, With[{g = projInv[e["rootAfter"], e["corner"]]}, slopeAt[g, midBelow[e["corner"]]] == slopeAt[g, midAbove[e["corner"]]]]]];
chk["F9: at every arm corner p the slope of the W_p-invariant part (the rest) is the same on both sides of L_p, for the root of every event at p (s_p(gamma) is constant on B_p)",
  restSlopeOK];
restSlopeCtl = AllTrue[armEv, Function[e, slopeAt[e["rootAfter"], midBelow[e["corner"]]] == slopeAt[e["rootAfter"], midAbove[e["corner"]]]]];
ctrl["F9 is not vacuous: the FULL slope (corner part included) changes across L_p for some event", ! restSlopeCtl];
pieceRoots[p_, ev_, cr_, b_] := DeleteDuplicates[Join[{If[p["entry"] === "start", Nothing, cr[[p["entry"]]]["root"]]},
    Flatten[Table[{If[ev[[i]]["rootBefore"] === None, Nothing, ev[[i]]["rootBefore"]], ev[[i]]["rootAfter"]}, {i, p["events"]}], 1],
    {If[p["exit"] === "infinity", mm1["finalRoots"][b], cr[[p["exit"]]]["root"]]}]];
chk["F9: the rest slope at C is 0 for every root carried in B_C (the W_C-invariant part has no dlog w3 term and every arm is at its bottom below 200)",
  AllTrue[labels, Function[b, AllTrue[Select[pieces[b], #["region"] == 0 &], Function[p, AllTrue[pieceRoots[p, evR[b], crossings[b], b], restSlope[#, 0] == 0 &]]]]]];
crSl = Association[Table[b -> (crossingSlope /@ crossings[b]), {b, labels}]];
(* the slope identity at every crossing: the top slope of the model form of the lower region = the bottom slope of that of the upper region (both = the
   slope of the annulus between the two corner levels), because each region contains exactly one corner level *)
slopeId = AllTrue[labels, Function[b, AllTrue[crossings[b], Function[cr, Module[{cl = regionCorner[cr["lower"]], cu = regionCorner[cr["upper"]]},
         slopeAt[cr["root"], midAbove[cl]] == slopeAt[cr["root"], midBelow[cu]] == crossingSlope[cr]]]]]];
chk["F9: at every crossing (811) the slope just above the lower corner level = the slope just below the upper corner level = s_sigma (each region contains exactly one corner level)", slopeId];
slopeIdCtl = AllTrue[labels, Function[b, AllTrue[crossings[b], Function[cr, Module[{cl = regionCorner[cr["lower"]], cu = regionCorner[cr["upper"]]},
         slopeAt[cr["root"], midAbove[cl]] == slopeAt[cr["root"], midAbove[cu]]]]]]];
ctrl["F9 is not vacuous: with the slope taken one annulus too high (just above the UPPER corner level) the crossing identity fails at some crossing (a wrong slope is detected)", ! slopeIdCtl];

(* F10: the values reproduce the rows of table C8 (e8-M.m) *)
colPos = <|"E2&E1" -> 1, "p1" -> 2, "E4&E5" -> 3, "E5&E6" -> 4, "E6&E7" -> 5, "p7" -> 6, "p8" -> 7|>;
rowOf[b_, valFun_] := Module[{ev = evR[b], row = Table[0, {7}], cp = 0, cm = 0},
   Do[Which[e["kind"] === "cturn", cp += valFun[e],
     e["kind"] === "start" && e["corner"] === "C", If[b === "6", cm += valFun[e], cp += valFun[e]],
     True, row[[colPos[e["corner"]]]] += valFun[e]], {e, ev}]; Expand[{row, cp, cm}]];
rowsOK = AllTrue[labels, Function[b, With[{r = rowOf[b, #["value"] &], j = First[First[Position[labels, b]]]},
      Expand[r[[1]] - mm1["C"][[j]]] === Table[0, {7}] && Expand[r[[2]] - mm1["cPlus"][[j]]] === 0 && Expand[r[[3]] - mm1["cMinus"][[j]]] === 0 &&
       Expand[r[[1]] - mm2["C"][[j]]] === Table[0, {7}] && Expand[r[[2]] - mm2["cPlus"][[j]]] === 0 && Expand[r[[3]] - mm2["cMinus"][[j]]] === 0]]];
chk["F10: the event values summed per corner (the seven G_p columns, c+ and c- of K_C+-) reproduce LR8/b1's and LR8/b2's table C8 (e8-M.m) for all nine strings", rowsOK];
ctrl["F10 is not vacuous: one altered event value (q^2 added at the second event of T[2]) changes the row",
  Expand[rowOf["2", If[#["i"] == 2, #["value"] + Global`q^2, #["value"]] &][[1]] - mm1["C"][[2]]] =!= Table[0, {7}]];

(* F11: the region of C *)
seg0 = Flatten[Table[Select[reps[b], #["item"] === "seg" && #["region"] == 0 &], {b, labels}], 1];
chk["F11: in B_C every segment is a start run from u_1 (T[1]) or u_6 (T[6]) (outward, to S0), a run folded onto the ray from a lift (1, k) of u_1 (a C-turn, counterclockwise), or a vertical segment on S0; 2 start runs and 56 folds",
  AllTrue[seg0, Function[sg, Switch[sg["kind"], "startRun", sg["to"] === Global`S0 && sg["dir"] == 1 && MemberQ[{"1", "6"}, sg["Y"][[2]]],
       "fold", sg["Y"][[2]] === "1" && ! TrueQ[sg["cw"]], "vert", sg["line"] === Global`S0, _, False]]] &&
   Count[seg0, sg_ /; sg["kind"] === "startRun"] == 2 && Count[seg0, sg_ /; sg["kind"] === "fold"] == 56];
cLev = Table[b -> Select[MapIndexed[{First[#2], #1["Clevel"]} &, asm["type"][b]["edges"]], #[[2]] =!= {} &], {b, labels}];
Print["  edges crossing the C+ obstacle line (type 'Clevel'): ", Select[cLev, #[[2]] =!= {} &]];
chk["F11: the only edge that crosses the obstacle line of C (the line of u_1) is the first edge of T[6] (from the start (6,1) at C-), between the lifts (1,7) and (1,8); in Gamma*_6 the start run from u_6 crosses that line in the same gap (below the partner (1,8): REPORT 3.1)",
  Select[cLev, #[[2]] =!= {} &] === {"6" -> {{1, {{1, 7}}}}}];
hp = Select[allEv, #["kind"] === "cturn" && TrueQ[#["hairpin"]] &];
chk["F11: the 8 C-turn hairpins are at (1,1) (lift 1), one in every string but T[1]; all 56 C-turns counterclockwise", Length[hp] == 8 && AllTrue[hp, #["id"] === {"1", 1} && #["k"] == 1 &] &&
   Sort[Flatten[Table[If[MemberQ[Select[evR[b], #["kind"] === "cturn" && TrueQ[#["hairpin"]] &], _], b, Nothing], {b, labels}]]] === Sort[DeleteCases[labels, "1"]]];

(* F12: B_p1 and the band *)
pcs5 = Flatten[Table[Select[pieces[b], #["region"] == 5 &], {b, labels}], 1];
ev5 = Flatten[Table[evR[b][[#]] & /@ Flatten[#["events"] & /@ Select[pieces[b], #["region"] == 5 &]], {b, labels}], 1];
evp1 = Select[allEv, #["corner"] === "p1" &];
Print["  B_p1: ", Length[pcs5], " pieces, ", Length[ev5], " events (", Counts[#["kind"] & /@ ev5], ")"];
chk["F12: the events in B_p1 are exactly the events at the level 204 of p1 (" <> ToString[Length[evp1]] <> "), for every S: every event in a B_p1 piece is a p1 event and every p1 event lies in a B_p1 piece; no event of a quintic-arm corner (E4&E5, E5&E6, E6&E7, p7) lies in B_p1",
  Length[ev5] == Length[evp1] && AllTrue[ev5, #["corner"] === "p1" &] && Count[ev5, e_ /; MemberQ[{"E4&E5", "E5&E6", "E6&E7", "p7"}, e["corner"]]] == 0];
roots5 = Union[Flatten[Table[Flatten[pieceRoots[#, evR[b], crossings[b], b] & /@ Select[pieces[b], #["region"] == 5 &], 1], {b, labels}], 1]];
qOK = AllTrue[ev5, quinticCoef[#["rootBefore"] /. None -> #["rootAfter"]] === quinticCoef[#["rootAfter"]] &];
chk["F12: every p1 event fixes the quintic-arm coefficients of the root (W_p1 = <s1, s2> is orthogonal to alpha_4, .., alpha_7), so along every B_p1 piece the quintic-arm part of the form is that of one root; the quintic-arm velocities are constant on (203, 206), which contains B_p1 for every S",
  qOK && velF[203 + 1/100] === velF[206 - 1/100] === velF[bandSa] === velF[bandSb]];
ctrl["F12 is not vacuous: an E5&E6 event (T[2] event 4) does change the quintic-arm coefficients of its root", quinticCoef[evR["2"][[4]]["rootBefore"]] =!= quinticCoef[evR["2"][[4]]["rootAfter"]]];
Print["  roots carried in B_p1: ", Length[roots5], ";  their band slopes (quintic part on 203 < L < 206): ", Union[quinticSlopeBand /@ roots5]];

(* =========================================================================================== *)
section["3. tables and data/rep-paths.m"];
Do[Module[{pc = pieces[b], cr = crossings[b], ev = evR[b]},
   Print["  T[", b, "]: ", Length[ev], " events, ", Length[pc], " pieces, ", Length[cr], " crossings;  piece regions: ",
    StringRiffle[(rName[#["region"]] <> ":" <> StringRiffle[ToString /@ #["events"], ","]) & /@ pc, " "]]], {b, labels}];
pieceKind[p_, ev_] := Which[Length[p["events"]] == 2, "uturn",
   True, With[{e = ev[[p["events"][[1]]]]}, Switch[e["kind"], "start", If[e["corner"] === "C", "startC", If[e["dir"] == 1, "startOut", "startIn"]],
      "cturn", "cturn", "pass", If[p["exit"] === "infinity", "final pass", "pass"], "cross", "crossing", _, e["kind"]]]];
stringsOut = Association[Table[b -> Module[{pc = pieces[b], cr = crossings[b], ev = evR[b]},
      <|"events" -> ev,
       "items" -> reps[b],
       "pieces" -> Table[Join[KeyDrop[p, {"regions"}], <|"kind" -> pieceKind[p, ev], "corner" -> regionCorner[p["region"]],
           "rootIn" -> If[p["entry"] === "start", None, cr[[p["entry"]]]["root"]], "rootOut" -> If[p["exit"] === "infinity", mm1["finalRoots"][b], cr[[p["exit"]]]["root"]],
           "restSlopes" -> Table[{g, restSlope[g, p["region"]]}, {g, pieceRoots[p, ev, cr, b]}],
           "quinticCoef" -> Table[{g, quinticCoef[g]}, {g, pieceRoots[p, ev, cr, b]}]|>],
          {p, pc}],
       "crossings" -> Table[Join[cr[[j]], <|"slope" -> crSl[b][[j]], "puiseuxLowerTop" -> cPuiseux[regionCorner[cr[[j]]["lower"]]][[2]],
           "puiseuxUpperBottom" -> cPuiseux[regionCorner[cr[[j]]["upper"]]][[1]]|>], {j, Length[cr]}],
       "counts" -> <|"events" -> Length[ev], "pieces" -> Length[pc], "crossings" -> Length[cr]|>|>], {b, labels}]];
pkCounts = Counts[Flatten[Table[pieceKind[#, evR[b]] & /@ pieces[b], {b, labels}]]];
Print["  piece kinds (all strings): ", pkCounts];
chk["piece kinds: startC 2 (T[1], T[6]), startOut 5 (T[2'], T[3'], T[4], T[4'], T[5]), startIn 2 (T[2] at p7, T[3] at E6&E7), final pass 9, uturn 54, cturn 56, the rest crossings and passes; total = the number of pieces",
  pkCounts["startC"] == 2 && pkCounts["startOut"] + pkCounts["startIn"] == 7 && pkCounts["uturn"] == 54 && pkCounts["cturn"] == 56 && pkCounts["final pass"] == 9 &&
   Total[Values[pkCounts]] == Total[pcCount[[All, 2]]]];
out = <|"note" -> "agent w5-rep (E8 workflow lr8d5, stage D part 2), rep-a.wls: the canonical representatives Gamma*_b of the nine E8 strings for a SYMBOLIC split set (S0, .., S6); the band [203 + 1/2, 204 + 1/2] lies in B_p1 (no region).  See REPORT.txt section 2 for the definition.",
   "status" -> If[nChkFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED (exact combinatorics on certified inputs; rep-a ALL CHECKS PASSED)", "FAILED"],
   "conventions" -> <|"Y" -> "Y = Im ell/pi; a height {lead, label} is exact if label = None, otherwise the true height is lead + Im(psi_label + theta_label)/pi with |psi + theta| <= dbar_label (t >= 8)",
     "levels" -> "levels L = Re ell/t; S0..S6 symbols (split points); crit = the real part of the critical value of the start or of the C-turn lift",
     "regions" -> "0 C = {L <= S0}, 1 E2&E1 = [S0, S1], 2 E4&E5 = [S1, S2], 3 p8 = [S2, S3], 4 E5&E6 = [S3, S4], 5 p1 = [S4, S5], 6 E6&E7 = [S5, S6], 7 p7 = [S6, oo); the band [203 + 1/2, 204 + 1/2] is inside region 5",
     "lines" -> "line j (j = 0..6) = Sj separates region j (below) and region j + 1 (above)",
     "crossing" -> "the common end on a line of two consecutive pieces; dir +1 upwards (Re ell increasing); its height is that of the run of the piece above; root = the root of the string there; slope = the tropical slope of <root, dX'/d ell> in the annulus between the corner levels of the two regions",
     "vertical" -> "vertical segments on lines: assigned to the lower region (role step) or to the region of the corner (role U-turn, the far line S6 at E6&E7); atInfinity = the join of a p7 U-turn at Re ell = +oo",
     "fold" -> "C-turn: the run folded onto the horizontal ray from the lift (1, k) of u_1, from S0 to the critical value, a counterclockwise circle of radius e^{-t/2}/100 about it, and back to S0",
     "values" -> "event values of LR8/b1 = LR8/b2 = the rules (a1)-(a5) re-run here: Laurent polynomials in q in the unit given (G_p kappa_p^h, K_C+- kappa_C^h)",
     "restSlopes" -> "{root, s_p(root)}: the slope of the W_p-invariant part on the region of p (constant on B_p)",
     "quinticCoef" -> "{root, (c1, .., c5)}: the coefficients of the quintic-arm part of <root, dX'> on (f1, .., f5) (mean removed); slope on 203 < L < 206: (c3 + c4 + c5)/3"|>,
   "inputs" -> Association[Table[f -> sha[f], {f, inA}]],
   "scripts" -> <|"rep-lib.wl" -> sha[FileNameJoin[{myDir, "rep-lib.wl"}]], "rep-a.wls" -> sha[FileNameJoin[{myDir, "rep-a.wls"}]]|>,
   "regionNames" -> regionName, "lines" -> lineSym, "band" -> <|"Sa" -> bandSa, "Sb" -> bandSb, "certified" -> bandCert, "region" -> 5|>,
   "corners" -> Association[Table[c -> <|"level" -> cLevel[c], "type" -> cType[c], "phaseOverPi" -> cPhase[c], "argOverPi" -> cArg[c], "region" -> cRegion[c],
       "labels" -> cLabels[c], "WpSimpleRootsSlotOrder" -> cWp[c], "slots" -> Lookup[cSlots, c, {"w3"}], "arm" -> cArm[c], "puiseuxBottomTop" -> cPuiseux[c]|>, {c, cornerNames}]],
   "labelData" -> Association[Table[b -> <|"corner" -> labelCorner[b], "cornerRaw" -> labelCornerRaw[b], "y" -> yOf[b], "l" -> lExact[b], "N" -> NOf[b],
       "dbarT8" -> dbarT8[b]|>, {b, labels}]],
   "strings" -> stringsOut,
   "totals" -> <|"events" -> tot, "pieces" -> Total[pcCount[[All, 2]]], "crossings" -> Total[crCount[[All, 2]]], "crossingsByLine" -> crByLine,
     "pieceKinds" -> pkCounts, "Uturns" -> uts, "transitions" -> trCounts|>,
   "facts" -> <|"maxVerticalMoveOverPi" -> maxV, "maxVerticalMoveLeadOverPi" -> maxVlead, "heightWindowOverPi" -> {yMin, yMax},
     "heightWindowLeadOverPi" -> {yMinLead, yMaxLead}, "finalSlopes" -> finSl, "rootsInBp1" -> roots5, "eventsInBp1" -> Length[ev5]|>|>;
Global`pkgPut[out, FileNameJoin[{myDir, "data", "rep-paths.m"}]];
Print["  wrote data/rep-paths.m  sha256 ", sha[FileNameJoin[{myDir, "data", "rep-paths.m"}]]];
summaryExit[];
