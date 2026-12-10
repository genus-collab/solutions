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
(* rep-b.wls -- agent w5-rep (E8 large radius, workflow lr8d5, stage D part 2), 18 Oct 2026.
   THE CERTIFIED INEQUALITIES OF STEP 1 OF THE SPLITTING (the homotopy) AND OF THE CANONICAL-SHEET LEMMA, for every t >= 8 and every split set in
   the window W* (REPORT 2.1).  Exact rational arithmetic, outward rounding; every decision exact.
   B0. elementary constants: s8 = 18317/10^6 >= e^{-4}; pi, log 2, log 3, log 5, sin(pi/20), cos(pi/20) enclosures.
   B1. dbar_b >= sup_{t >= 8} |psi_b + theta_b| from the C1 enclosure polynomials (monotone in s = e^{-t/2}).
   B2. the distances of all obstacles from all split lines bounding their region: lower bounds linear in (S, t); positivity on W* for all t >= 8;
       the exact thresholds; the necessity of the cuts (controls).  B2b: chart coverage of every region by its corner's Tier S chart.
       B2c: the band facts (B_p1, the quintic arm).
   B3. the vertical clearance of the runs; the C-region margins (cited from LR8C23, read from asm8.m).
   B4. the canonical sheet: (a) |lambda_C| >= 2 on and above S0; (b) the constants of the C-ray argument (REPORT section 4).
   B5. data/rep.m = data/rep-paths.m (rep-a) + the certified bounds. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "rep-lib.wl"}]];
Print["rep-b.wls  ", DateString[], "  ", $Version];
Print["  rep-lib.wl sha256 ", sha[FileNameJoin[{myDir, "rep-lib.wl"}]], "   rep-b.wls sha256 ", sha[FileNameJoin[{myDir, "rep-b.wls"}]]];
fPaths = FileNameJoin[{myDir, "data", "rep-paths.m"}];
inB = {fEnc, fLink, fAsm, fLocC, fLocB, fD8, fGrp};
okIn = bindInputs[inB];
chk["sha256 of the seven input files equal the values of record (BRIEF-LR8D5 1.6)", okIn];
If[! okIn, summaryExit[]];
paths = Global`pkgGet[fPaths];
Print["  data/rep-paths.m sha256 ", sha[fPaths], ";  its status: ", paths["status"]];
chk["data/rep-paths.m was written by a passing rep-a run (status CERTIFIED)", StringStartsQ[paths["status"], "CERTIFIED"]];
enc = Global`pkgGet[fEnc]; lk = Global`pkgGet[fLink]; asm = Global`pkgGet[fAsm]; locC = Global`pkgGet[fLocC]; locB = Global`pkgGet[fLocB]; d8 = Global`pkgGet[fD8]; loadGroup[];
encB = enc["bounds"]; yOf = lk["y"]; NOf = lk["N"];
bounds = <||>;

(* =========================================================================================== *)
section["B0. elementary constants"];
chk["s8 = 18317/10^6 >= e^{-4}: s8 * sum_{k<=40} 4^k/k! >= 1 (positive terms, a lower bound of e^4)", s8 expLow[4, 40] >= 1];
ctrl["18315/10^6 is NOT certified >= e^{-4} (18315/10^6 times an upper bound of e^4 is < 1)", (18315/10^6) eUp[4, 40] < 1];
chk["pi enclosed by Machin's formula with alternating arctan series: piLow < piUp, width < 10^-14", piLow < piUp && piUp - piLow < 10^-14];
chk["log 2, log(3/2), log(5/4) enclosed by atanh series with remainders: widths < 10^-14; the boxes of log 4, log(27/4), log(256/27), log(3125/256) have widths < 10^-13",
  log2Up - log2Low < 10^-14 && log32Up - log32Low < 10^-14 && log54Up - log54Low < 10^-14 && AllTrue[Values[logBox], #[[2]] - #[[1]] < 10^-13 && #[[1]] > 0 &]];
chk["sin(pi/20) and cos(pi/20) enclosed by the alternating Taylor series at the pi enclosure: 0.15643 < sin20Low <= sin20Up < 0.15644, cos20Low > 0.98768",
  15643/100000 < sin20Low <= sin20Up < 15644/100000 && cos20Low > 98768/100000 && cos20Low <= cos20Up];
Print["  numerical sanity only (not a decision): pi ", piLow <= N[Pi, 30] <= piUp, ";  log 5 ", log5Low <= N[Log[5], 30] <= log5Up,
  ";  log(3125/256) ", logBox["log3125/256"][[1]] <= N[Log[3125/256], 30] <= logBox["log3125/256"][[2]], ";  sin(pi/20) ", sin20Low <= N[Sin[Pi/20], 30] <= sin20Up,
  ";  cos(pi/20) ", cos20Low <= N[Cos[Pi/20], 30] <= cos20Up];
bounds["constants"] = <|"s8" -> s8, "piLow" -> piLow, "piUp" -> piUp, "log2" -> {log2Low, log2Up}, "log3" -> {log3Low, log3Up}, "log5" -> {log5Low, log5Up},
   "logBox" -> logBox, "sin20" -> {sin20Low, sin20Up}, "cos20" -> {cos20Low, cos20Up}|>;

(* =========================================================================================== *)
section["B1. dbar_b >= sup_{t >= 8} |psi_b + theta_b|"];
nonNegPoly[p_] := AllTrue[CoefficientList[Expand[p], Global`s], NonNegative] && AllTrue[CoefficientList[Expand[p], Global`s], Element[#, Rationals] &];
chk["the stored majorant cbar_b (C1 file) equals the term-by-term majorant of c_b along the path (moduli of the exact coefficients), for all nine labels",
  AllTrue[labels, Expand[encB[#]["cbar"] - cbarTermwise[encB[#]["cAlongPathS"]]] === 0 &]];
chk["the majorants cbar_b(s) and E_b(s) (C1, Epoly) are polynomials in s with non-negative rational coefficients, hence non-decreasing in s; Epoly(s0) = E_b(5) as stored (Et0)",
  AllTrue[labels, nonNegPoly[encB[#]["cbar"]] && nonNegPoly[encB[#]["Epoly"]] && (encB[#]["Epoly"] /. Global`s -> enc["s0"]) == encB[#]["Et0"] &]];
chk["the arguments of Ups are < 1/2 (cbar_b(s8) and s8), so |Log(1 + z)| <= |z|/(1 - |z|) applies", AllTrue[labels, (encB[#]["cbar"] /. Global`s -> s8) < 1/2 &] && s8 < 1/2];
dbarTab = Association[Table[b -> rUp[dbarAt[encB[b], b, s8], 12], {b, labels}]];
dSup5 = Association[asm["dSup"]["c3-two"]];
Do[Print["  ", b, " (", labelCorner[b], "):  cbar = ", encB[b]["cbar"], ";  E_b(s8) <= ", sci[encB[b]["Epoly"] /. Global`s -> s8], ";  dbar(t >= 8) = ", sci[dbarTab[b]],
   ";  for comparison LR8C23's sup_{t >= 5} = ", sci[dSup5[b]]], {b, labels}];
chk["dbar_b <= 1/25 for every label (C+-: 2 Ups(s) + Ups(s^3 + s^5 + s^7) + E_C; others: Ups(cbar) + E_b); dbar_b(t >= 8) <= LR8C23's sup over t >= 5 for every label",
  AllTrue[labels, dbarTab[#] <= 1/25 && dbarTab[#] <= dSup5[#] &]];
lowLog[z_] := z - z^2/(2 (1 - z));          (* |Log(1 + w)| >= |w| - |w|^2/(2 (1 - |w|)) for |w| = z < 1 *)
ctrl["the C term 2 Log(1 +- r) of psi_C is essential: 2 (|r| - |r|^2/(2(1 - |r|))) at s8 exceeds the bound without it (Ups(cbar_C) + E_C)",
  2 lowLog[s8] > Ups[encB["1"]["cbar"] /. Global`s -> s8] + (encB["1"]["Epoly"] /. Global`s -> s8)];
bounds["dbar"] = dbarTab;
Print["  largest dbar: ", sci[Max[Values[dbarTab]]], " (C+-);  in units of pi: ", sci[Max[Values[dbarTab]]/piLow]];

(* =========================================================================================== *)
section["B2. distances of the obstacles from the split lines; the window W*"];
winS = loadWindows[d8];
Print["  Tier S windows (d8asm-a.m, {lo, hi, loOpen, hiOpen}): ", winS];
chk["the Tier S windows as stored: S0 [199 + 21/64, 199 + 7/12], S1 (200, 201), S2 (201, 201 + 43/64], S3 (202, 203), S4 (203, 203 + 17/32], S5 [204 + 1/16, 206), S6 (206, 207 + 7/16]",
  winS === <|Global`S0 -> {199 + 21/64, 199 + 7/12, False, False}, Global`S1 -> {200, 201, True, True}, Global`S2 -> {201, 201 + 43/64, True, False},
     Global`S3 -> {202, 203, True, True}, Global`S4 -> {203, 203 + 17/32, True, False}, Global`S5 -> {204 + 1/16, 206, False, True},
     Global`S6 -> {206, 207 + 7/16, True, False}|>];
(* W*: the Tier S windows with the three cuts S1 <= 201 - 1/4, S3 <= 203 - 1/4, S5 <= 206 - 5/16 (necessary at t = 8, see the controls) *)
Wstar = <|Global`S0 -> {199 + 21/64, 199 + 7/12}, Global`S1 -> {200, 201 - 1/4}, Global`S2 -> {201, 201 + 43/64}, Global`S3 -> {202, 203 - 1/4},
   Global`S4 -> {203, 203 + 17/32}, Global`S5 -> {204 + 1/16, 206 - 5/16}, Global`S6 -> {206, 207 + 7/16}|>;
WstarOpen = <|Global`S0 -> {False, False}, Global`S1 -> {True, False}, Global`S2 -> {True, False}, Global`S3 -> {True, False}, Global`S4 -> {True, False},
   Global`S5 -> {False, False}, Global`S6 -> {True, False}|>;
Print["  W*: S0 in [199 + 21/64, 199 + 7/12], S1 in (200, 201 - 1/4], S2 in (201, 201 + 43/64], S3 in (202, 203 - 1/4], S4 in (203, 203 + 17/32], S5 in [204 + 1/16, 206 - 5/16], S6 in (206, 207 + 7/16]"];
chk["W* lies inside the Tier S windows (the same lower ends; upper ends <= the windows' upper ends)",
  AllTrue[Keys[Wstar], Wstar[#][[1]] == winS[#][[1]] && Wstar[#][[2]] <= winS[#][[2]] &]];
(* each region contains the level of exactly one corner, its own, for every S in the Tier S windows: L_p strictly between the bounding lines, the
   other corner levels outside (the window ends are compared with their open/closed flags) *)
belowAll[x_, L_] := L < winS[x][[1]] || (winS[x][[3]] && L == winS[x][[1]]);      (* L < every S_x of its window *)
aboveAll[x_, L_] := L > winS[x][[2]] || (winS[x][[4]] && L == winS[x][[2]]);      (* L > every S_x of its window *)
oneCorner = AllTrue[cornerNames, Function[c, Module[{R = cRegion[c], lo, hi},
     lo = regionLo[R]; hi = regionHi[R];
     (lo === -Infinity || aboveAll[lo, cLevel[c]]) && (hi === Infinity || belowAll[hi, cLevel[c]]) &&
      AllTrue[DeleteCases[cornerNames, c], Function[c2, (lo =!= -Infinity && belowAll[lo, cLevel[c2]]) || (hi =!= Infinity && aboveAll[hi, cLevel[c2]])]]]]];
ctrl["the one-corner check is not vacuous: with the S4 window extended to (203, 204] the level 204 of p1 could lie in B_E5&E6",
  Block[{winS = Append[winS, Global`S4 -> {203, 204, True, False}]}, ! (aboveAll[Global`S4, 204])]];
chk["for EVERY S in the Tier S windows each of the eight regions contains the level of exactly one corner, its own (199 < S0 < 200 < S1 < 201 < S2 < 202 < S3 < 203 < S4 < 204 < S5 < 206 < S6 < 210); the band [203 + 1/2, 204 + 1/2] contains no corner level but 204 and lies in no other region than B_p1 at the levels (203 + 17/32, 204 + 1/16)",
  oneCorner && Count[cLevel /@ cornerNames, x_ /; bandSa <= x <= bandSb] == 1];
dt = distanceTable[dbarTab];
(* linear in t with slope |L_p - S| > 0 on W*, so its minimum over t >= 8 is at t = 8; linear in S, so its minimum over the window is at an end
   (an open end gives the infimum, still positive, see below) *)
minOver[row_] := Module[{ln = row["line"], f = row["bound"] /. Global`t -> 8}, Min[f /. ln -> Wstar[ln][[1]], f /. ln -> Wstar[ln][[2]]]];
slopeT[row_] := Module[{ln = row["line"], c = Coefficient[row["bound"], Global`t]}, Min[c /. ln -> Wstar[ln][[1]], c /. ln -> Wstar[ln][[2]]]];
distRows = Table[Join[r, <|"minT8OnWstar" -> minOver[r], "tCoefficientMin" -> slopeT[r]|>], {r, dt}];
Do[Print["  ", r["corner"], " (", r["label"], ") ", r["side"], " line ", r["line"], ":  bound ", r["bound"] /. {Global`t -> "t"},
   "  ->  min over W* at t = 8: ", nd[r["minT8OnWstar"], 6], ";  t-coefficient >= ", r["tCoefficientMin"]], {r, distRows}];
chk["the distance table has 15 rows: the two C labels against S0, every arm label against the one or two lines bounding the region of its corner (p7 against S6 only)",
  Length[distRows] == 15 && Count[distRows, r_ /; r["corner"] === "C"] == 2 && Count[distRows, r_ /; r["corner"] === "p7"] == 1];
chk["the t-coefficient of every distance bound is >= 0 on W* (on the closed window), so t = 8 is the worst case for all t >= 8",
  AllTrue[distRows, #["tCoefficientMin"] >= 0 &]];
chk["every obstacle lies at distance > 0 from every split line bounding the region of its corner, for every t >= 8 and every S in the CLOSURE of W* (minimum " <>
   nd[Min[#["minT8OnWstar"] & /@ distRows]] <> " at t = 8)", AllTrue[distRows, #["minT8OnWstar"] > 0 &]];
(* the binding cuts: the exact sufficient upper ends at t = 8 (rational lower bounds of the thresholds) for the seven lower lines *)
thr = Association[Table[Module[{c = cornerNames[[R + 1]], b}, b = First[cLabels[c]];
     lineOf[R - 1] -> rDown[cLevel[c] - (lAbsBox[b][[2]] + dbarTab[b])/8, 6]], {R, 1, 7}]];
Print["  sufficient upper ends at t = 8 (rounded down; the obstacles of the corner above the line lie right of S t for every t >= 8): ",
  Table[k -> nd[thr[k], 9], {k, Keys[thr]}]];
chk["the W* upper ends lie below these thresholds for all seven lines (S0 199.583 < 199.826, S1 200.75 < 200.826, S2 201.672 < 201.826, S3 202.75 < 202.761, S4 203.531 < 203.761, S5 205.6875 < 205.718, S6 207.4375 < 209.687)",
  AllTrue[Keys[thr], Wstar[#][[2]] < thr[#] &]];
chk["the thresholds cut only S1, S3, S5 inside the Tier S windows (S1 < 200.82669, S3 < 202.76121, S5 < 205.71874); the Tier S windows of S0, S2, S4, S6 are admissible as they stand",
  thr[Global`S1] < winS[Global`S1][[2]] && thr[Global`S3] < winS[Global`S3][[2]] && thr[Global`S5] < winS[Global`S5][[2]] &&
   AllTrue[{Global`S0, Global`S2, Global`S4, Global`S6}, winS[#][[2]] < thr[#] &]];
(* the cuts are NECESSARY at t = 8, not a weakness of the bound *)
reUpper[b_] := cLevel[labelCorner[b]] 8 - lAbsBox[b][[1]] + dbarTab[b];      (* Re ell_b <= L_p t - |l_b|low + dbar_b at t = 8 *)
ctrl["with S1 = 201 - 1/8 at t = 8 the obstacles of E4&E5 lie LEFT of the line S1 t (Re ell_5 <= 201 t - log 4 + dbar < S1 t): the region of E4&E5 would not contain its corner's obstacles",
  reUpper["5"] < (201 - 1/8) 8];
ctrl["the same for E5&E6 with S3 = 203 - 1/5 and for E6&E7 with S5 = 206 - 1/4 at t = 8 (log(27/4) > 8/5, log(256/27) > 2)",
  reUpper["4"] < (203 - 1/5) 8 && reUpper["3"] < (206 - 1/4) 8];
(* the open lower ends: at S -> L_p+ the upper-line bound tends to |l_b|low - dbar_b > 0 *)
chk["at the open lower window ends (S1 -> 200+, S2 -> 201+, S3 -> 202+, S4 -> 203+, S6 -> 206+) the obstacles of the corner below keep the distance |l_b| - dbar_b >= 1.385 from the line",
  AllTrue[{"4'", "5", "3'", "4", "3"}, lAbsBox[#][[1]] - dbarTab[#] > 1385/1000 &]];
chk["the region of C holds exactly the lifts of u_1 and u_6 (both against S0: (S0 - 199) t - dbar_C >= 21/8 - dbar_C > 2.5) and the lifts of every other label lie strictly inside the region of its own corner",
  AllTrue[Select[distRows, #["corner"] === "C" &], #["minT8OnWstar"] > 5/2 &]];
bounds["Wstar"] = Wstar; bounds["WstarOpenEnds"] = WstarOpen; bounds["windowsTierS"] = winS; bounds["distances"] = distRows; bounds["thresholdsT8"] = thr;

(* B2b: every region lies in the usable range of its corner's Tier S chart (pointwise and Cauchy bounds of radius 1/2), d8asm-a.m "ranges" *)
rg = d8["ranges"];
usable = <|"C" -> rg["node"]["us"], "E2&E1" -> rg["E2E1S"]["us"], "E4&E5" -> rg["E4E5S"]["us"], "p8" -> rg["p8S"]["us"], "E5&E6" -> rg["E5E6S"]["us"],
   "p1" -> rg["p1S"]["us"], "E6&E7" -> rg["E6E7S"]["us"], "p7" -> rg["p7"]["us"]|>;
chk["the Tier S usable ranges read from d8asm-a.m (offsets): node (-oo, 7/12], E2&E1 [-3/4, 27/16], E4&E5 [-107/64, 43/64], p8 [-11/4, oo), E5&E6 [-59/32, 17/32], p1 [-249/64, oo), E6&E7 [-31/16, 23/16], p7 [-4, oo); their t-independent bounds Theta <= 1/3",
  usable === <|"C" -> {-Infinity, 7/12}, "E2&E1" -> {-3/4, 27/16}, "E4&E5" -> {-107/64, 43/64}, "p8" -> {-11/4, Infinity}, "E5&E6" -> {-59/32, 17/32},
     "p1" -> {-249/64, Infinity}, "E6&E7" -> {-31/16, 23/16}, "p7" -> {-4, Infinity}|> &&
   AllTrue[{rg["node"], rg["E2E1S"], rg["E4E5S"], rg["p8S"], rg["E5E6S"], rg["p1S"], rg["E6E7S"], rg["p7"]}, #["Th"] <= 1/3 &]];
wsLo[x_] := Wstar[x][[1]]; wsHi[x_] := Wstar[x][[2]];
cover = Table[Module[{R = cRegion[c], lo, hi, offLo, offHi},
    lo = regionLo[R]; hi = regionHi[R];
    offLo = If[lo === -Infinity, -Infinity, wsLo[lo] - cLevel[c]]; offHi = If[hi === Infinity, Infinity, wsHi[hi] - cLevel[c]];
    <|"corner" -> c, "offsets" -> {offLo, offHi}, "usable" -> usable[c], "ok" -> (usable[c][[1]] <= offLo && offHi <= usable[c][[2]])|>], {c, cornerNames}];
Do[Print["  ", r["corner"], ": offsets of its region over W* in ", r["offsets"], ", usable Tier S range ", r["usable"], "  ", r["ok"]], {r, cover}];
chk["for every split set in W* the region of every corner lies in the usable Tier S range of its chart (the corner part with Cauchy bounds of radius 1/2)",
  AllTrue[cover, TrueQ[#["ok"]] &]];
ctrl["the coverage check is not vacuous: with S0 = 199 + 1/8 the region of E2&E1 would leave the usable range of its chart (offset -7/8 < -3/4), and with S0 = 199 + 5/8 B_C would leave the node chart (5/8 > 7/12)",
  ! (usable["E2&E1"][[1]] <= (199 + 1/8) - 200) && ! ((199 + 5/8) - 199 <= usable["C"][[2]])];
coverTS = Table[Module[{R = cRegion[c], lo, hi, offLo, offHi},
    lo = regionLo[R]; hi = regionHi[R];
    offLo = If[lo === -Infinity, -Infinity, winS[lo][[1]] - cLevel[c]]; offHi = If[hi === Infinity, Infinity, winS[hi][[2]] - cLevel[c]];
    <|"corner" -> c, "offsets" -> {offLo, offHi}, "ok" -> (usable[c][[1]] <= offLo && offHi <= usable[c][[2]])|>], {c, cornerNames}];
chk["the corner-chart coverage holds on the whole closed Tier S windows as well (the cuts of W* do not concern the charts)", AllTrue[coverTS, TrueQ[#["ok"]] &]];
offsetsS = Association[Table[c -> {regionLo[cRegion[c]] - cLevel[c], regionHi[cRegion[c]] - cLevel[c]}, {c, cornerNames}]];
Print["  offsets s = L - L_p of the regions, as functions of S: ", offsetsS];
bounds["chartCoverage"] = cover; bounds["chartCoverageTierS"] = coverTS; bounds["offsets"] = offsetsS;

(* B2c: the band of the quintic arm in B_p1 *)
Print["  the band [S_a, S_b] = [", bandSa, ", ", bandSb, "], certified (w5-band) on ", bandCert];
chk["(band i) for every S in W* the uncovered quintic interval (203 + 17/32, 204 + 1/16) of LR8D4 lies in the interior of B_p1 = [S4, S5] (S4 <= 203 + 17/32, S5 >= 204 + 1/16)",
  wsHi[Global`S4] <= 203 + 17/32 && wsLo[Global`S5] >= 204 + 1/16];
chk["(band ii) for every S in W* the band is used on [max(S4, S_a), min(S5, S_b)], a non-empty sub-interval of the certified band levels [203 + 7/16, 204 + 9/16] and of B_p1",
  Max[wsHi[Global`S4], bandSa] < Min[wsLo[Global`S5], bandSb] && bandCert[[1]] <= bandSa && bandSb <= bandCert[[2]]];
chk["(band iii) E5&E6's Tier S chart covers [S4, max(S4, S_a)] (usable up to 203 + 17/32 >= max(S4, S_a)), E6&E7's covers [min(S5, S_b), S5] (usable from 204 + 1/16 <= min(S5, S_b), up to 207 + 7/16 >= S5)",
  203 + usable["E5&E6"][[2]] >= Max[wsHi[Global`S4], bandSa] && 203 + usable["E5&E6"][[1]] <= wsLo[Global`S4] &&
   206 + usable["E6&E7"][[1]] <= Min[wsLo[Global`S5], bandSb] && 206 + usable["E6&E7"][[2]] >= wsHi[Global`S5]];
(* the obstacles of the quintic-arm corners (labels 5, 4, 3, 2) lie outside the certified band levels for every t >= 8 *)
bandQ = {(203 + 7/16 - 203) 8 + lAbsBox["4"][[1]] - dbarTab["4"], (206 - (204 + 9/16)) 8 - lAbsBox["3"][[2]] - dbarTab["3"],
   (203 + 7/16 - 201) 8 + lAbsBox["5"][[1]] - dbarTab["5"], (210 - (204 + 9/16)) 8 - lAbsBox["2"][[2]] - dbarTab["2"]};
chk["(band iv) no obstacle of a quintic-arm corner lies at a level of the certified band [203 + 7/16, 204 + 9/16], for every t >= 8 (E5&E6 below by >= " <> nd[bandQ[[1]]] <>
   ", E6&E7 above by >= " <> nd[bandQ[[2]]] <> ", E4&E5 and p7 further; linear in t with positive slope): in B_p1 the quintic arm is a rest arm with no collision of its own corners",
  AllTrue[bandQ, # > 0 &]];
chk["(band v) the only obstacles in B_p1 are the lifts of u_2' (p1, its corner): they lie at the levels 204 - (log(27/4) -+ dbar)/t in [203.76, 204) for t >= 8, inside the band levels -- they belong to the cubic arm's corner p1, not to the quintic arm",
  (204 - (lAbsBox["2'"][[2]] + dbarTab["2'"])/8) > 203 + 3/4 && lAbsBox["2'"][[1]] - dbarTab["2'"] > 0];
bounds["band"] = <|"Sa" -> bandSa, "Sb" -> bandSb, "certified" -> bandCert, "usedOn" -> "[max(S4, S_a), min(S5, S_b)] inside B_p1",
   "E5E6chartOn" -> "[S4, max(S4, S_a)]", "E6E7chartOn" -> "[min(S5, S_b), S5]", "quinticObstacleMarginsT8" -> bandQ|>;

(* =========================================================================================== *)
section["B3. vertical clearance of the runs; the C-region margins"];
(* a run on the centre line of a gap of the corner p passes the vertical line of the obstacles of p at height exactly pi away from the leading
   heights of the two adjacent obstacles; the true heights deviate by at most dbar_b *)
armLabels = Complement[labels, {"1", "6"}];
clear = Association[Table[b -> piLow - dbarTab[b], {b, armLabels}]];
chk["every run on a gap centre line passes every obstacle of its corner at vertical distance >= pi - dbar_b > 3.12 (all t >= 8; the seven arm labels)", AllTrue[Values[clear], # > 312/100 &]];
Print["  vertical clearances pi - dbar_b: ", Table[b -> nd[clear[b]], {b, armLabels}]];
mt = asm["marginTable"];
mNode = SelectFirst[mt, StringStartsQ[#["class"], "(A) the node pair"] &]; mCpair = SelectFirst[mt, StringStartsQ[#["class"], "(B0) the C pair"] &];
mPart = SelectFirst[mt, StringStartsQ[#["class"], "(B1) C partner behind"] &];
Print["  LR8C23 certified margins (t >= 5; [5,6] / t >= 5 / t >= 20; c3-one and c3-two): node pair e^{t/2} m_16 ", N[mNode["one"], 6], " / ", N[mNode["two"], 6],
  ";  C pair e^{t/2} Re(ell_1 - ell_6) ", N[mCpair["one"], 6], " / ", N[mCpair["two"], 6], ";  partner behind ", N[mPart["one"], 6], ";  epsC ", N[asm["epsC"], 8]];
chk["(cited, LR8C23 asm8.m) the node-pair margin e^{t/2} m_16 >= 0.6236 and the C-pair margin e^{t/2} Re(ell_1 - ell_6) >= 3.943 for every t >= 5 (both implementations, positive); the partner constant epsC < 0.0058",
  Min[mNode["one"][[2]], mNode["two"][[2]]] > 6236/10000 && Min[mCpair["one"][[2]], mCpair["two"][[2]]] > 3943/1000 && asm["epsC"] < 58/10000];
bounds["verticalClearance"] = clear;
bounds["Cmargins"] = <|"nodePair_m16_times_et2" -> Min[mNode["one"][[2]], mNode["two"][[2]]], "Cpair_Re_times_et2" -> Min[mCpair["one"][[2]], mCpair["two"][[2]]],
   "epsC" -> asm["epsC"], "note" -> "certified by LR8C23 (C3, both implementations) for t >= 5: (1,8) - (6,1) = 4r(1 + eps) up to the lift shift; the start run of T[6] passes below (1,8) at vertical distance m_16 >= 0.6236 e^{-t/2}; every C-turn partner (6, k-7) lies at -4r(1 + eps), |eps| <= epsC, behind the vertex"|>;

(* =========================================================================================== *)
section["B4. the canonical sheet"];
(* (a) on and above S0 *)
chk["(a) S0 >= 199 + 21/64 and t >= 8 give |lambda_C| = e^{(L - 199) t} >= e^{21/8} >= sum_{k<=12} (21/8)^k/k! > 13 > 2 at every point of level L >= S0",
  expLow[21/8, 12] > 13];
ctrl["(a) is not vacuous: with S0 = 199 + 1/16 the bound e^{8/16} = e^{1/2} < 2 (upper bound of e^{1/2})", eUp[1/2, 20] < 2];
chk["(a) the node chart covers B_C: S0 - 199 <= 7/12 < 31/48 (d3-node N3: every chart root with offset <= 31/48 has |w3| <= e^t/16; Cauchy margin 7/12); the upper-root statement starts at offset 3/32 < 21/64",
  locC["range"]["offsetMax"] == 31/48 && locC["range"]["offsetMaxCauchy"] == 7/12 && 7/12 < 31/48 && locB["upperRoot"]["offsetFrom"] == 3/32 && 3/32 < 21/64];
chk["(a) the upper root of N2(b): Lam0 = 2, nu0 = 1001/1000 (local-base.m), so |w3| >= e^{21/8} - 1001/1000 > 12 > e^{-t/2}/4 on and above S0; the base polydisc radius 1/100 and c1 = 1/4 (local-base.m)",
  locB["upperRoot"]["Lam0"] == 2 && locB["upperRoot"]["nu0"] == 1001/1000 && expLow[21/8, 12] - 1001/1000 > 12 && locB["rho"] == 1/100 && locB["c1"] == 1/4];
(* the start points: the base data of the nine critical points lie in P = {|a_j - 1| <= 1/100}: |a_j - 1| <= |sigma_j - 1| + |a_j - sigma_j| <=
   sdev_j(s) + K_j s^{n_j} (d3-node's tallies; LR8C1's polydiscs of the critical points, valid for s <= s0), both non-decreasing in s *)
baseRad[b_] := Module[{pd = encB[b]["polydisc"]}, Which[
    MemberQ[{"1", "6"}, b], pd /@ {"v_a1", "v_a2", "v_b4", "v_b3", "v_b2", "v_b1", "v_g"},
    AssociationQ[pd] && KeyExistsQ[pd, "radii"], pd["radii"],
    AssociationQ[pd] && KeyExistsQ[pd, "baseRadii"], pd["baseRadii"],
    ListQ[pd], pd[[1 ;; 7, {2, 3}]],
    True, $Failed]];
sdevB = locB["sdev"];
chk["the tallies sdev_j(ep) >= |sigma_j - 1| (d3-node local-base.m, order a1, a2, b4, b3, b2, b1, g) are polynomials in ep with non-negative rational coefficients; the C1 radii are {K, n} with rational K > 0 and n >= 3",
  AllTrue[sdevB, AllTrue[CoefficientList[Expand[#], Global`ep], NonNegative[#] && Element[#, Rationals] &] &] &&
   AllTrue[labels, MatchQ[baseRad[#], {{_?(# > 0 &), _Integer?(# >= 3 &)} ..}] && Length[baseRad[#]] == 7 &]];
startBase = Table[b -> Max[(sdevB /. Global`ep -> s8) + (#[[1]] s8^#[[2]] & /@ baseRad[b])], {b, labels}];
Print["  base data at the nine critical points: max_j |a_j - 1| <= ", Table[startBase[[i, 1]] -> sci[startBase[[i, 2]]], {i, 9}]];
chk["the base data of the nine critical points (the starts of the strings) lie in P = {|a_j - 1| <= 1/100} for every t >= 8 (largest " <> sci[Max[startBase[[All, 2]]]] <>
   "), so N1's continuation applies along every representative from its start", AllTrue[startBase[[All, 2]], # < 1/100 &] && s8 < enc["s0"]];
bounds["startBase"] = Association[startBase];
(* (b) the C rays *)
KD = locC["thetaBound"]["KDelta"]; Ke = locC["criticalPoints"]["Keta"];
chk["KDelta = 432307/100000 (|Delta_C| <= KDelta e^{-3t/2} on the whole node chart |w3| >= e^{-t/2}/4, N3 (a)) and Keta = 53987/50000 (|zeta_pm -+ 1| <= Keta e^{-t}, N5) as stored by d3-node; status CERTIFIED-LOCAL",
  KD == 432307/100000 && Ke == 53987/50000 && locC["status"] === "CERTIFIED-LOCAL" && locB["status"] === "CERTIFIED-LOCAL"];
rho2 = 1/25; rB = 3/10;
m8 = maj1[s8, KD, Ke, rho2, rB];
Print["  constants at s8: eta = ", sci[m8["eta"]], ", j0 = ", sci[m8["j0"]], ", e0 = ", sci[m8["e0"]], ", a0 = ", sci[m8["a0"]], ", |Im lambda*| <= ", sci[m8["imB"]],
  ", Re lambda* >= ", nd[m8["reB"]], ", phiMax = ", sci[m8["phiMax"]], ", sinLow = ", nd[m8["sinLow"]], ", rho1 = ", sci[m8["rho1"]], ", rho2 = ", rho2,
  ", e1 = ", sci[m8["e1"]], ", 2(e1 + eta) = ", sci[m8["d1sq"]], ", rB = ", rB];
Do[Print["  ", k, ": ", m8[k]], {k, maj1CondNames}];
chk["(b) all conditions of the C-ray argument hold at s = s8, hence (each quantity monotone in s: REPORT 4.3) for every t >= 8: a0 <= 1/2; Re lambda* > 0; sin(pi/20) - phiMax > 0; rho1 <= rho2 = 1/25; the outer circle; rho(x2) >= rho2; e1 + eta < 1/2; 2(e1 + eta) <= rB^2; the Rouche inequalities on |zeta - sigma| = rB for F - lambda and F'; the Cauchy discs inside the chart; the model root inside |zeta| < R; the loop of radius e^{-t/2}/100",
  AllTrue[maj1CondNames, TrueQ[m8[#]] &]];
mBad = maj1[s8, 100 KD, Ke, rho2, rB];
ctrl["(b) is not vacuous: with |Delta_C| 100 times larger some condition fails (" <> StringRiffle[Select[maj1CondNames, ! TrueQ[mBad[#]] &], ", "] <> ")",
  ! AllTrue[maj1CondNames, TrueQ[mBad[#]] &]];
mBad2 = maj1[s8, KD, Ke, rho2, 1/10];
ctrl["(b) the radius rB = 3/10 is not arbitrary: with rB = 1/10 the disc condition fails (" <> StringRiffle[Select[maj1CondNames, ! TrueQ[mBad2[#]] &], ", "] <> ")",
  ! TrueQ[mBad2["condDisc"]]];
(* E7's argument bound |arg lambda*| <= (2 pi/3) a0 is too crude for E8 (arg r = pi/20 instead of pi/12): with it the disc condition fails *)
mE7 = Module[{m = maj1[s8, KD, Ke, rho2, rB], phiE7, sinE7, rho1E7, e1E7}, phiE7 = 2 (22/7)/3 m["a0"]; sinE7 = sin20Low - phiE7;
   rho1E7 = 2 (m["e0"] + m["eta"])/sinE7; e1E7 = m["e0"] + Max[rho1E7, rho2]; <|"phi" -> phiE7, "rho1" -> rho1E7, "d1sq" -> 2 (e1E7 + m["eta"])|>];
ctrl["(b) the sharper bound of arg lambda*_sigma (|Im|/Re) is needed for E8: with E7's bound (2 pi/3) a0 = " <> sci[mE7["phi"]] <> " the radius rho1 = " <> sci[mE7["rho1"]] <>
   " exceeds rho2 and 2(e1 + eta) = " <> sci[mE7["d1sq"]] <> " > (3/10)^2", mE7["rho1"] > rho2 && mE7["d1sq"] > rB^2];
chk["(b) consequence: along both C rays the canonical node root Z satisfies |Z| > 1 where rho >= rho1 and |Z - sigma| < 3/10 where rho <= rho2 (and on the loops), so |w3| = e^{-t/2}|Z| >= (7/10) e^{-t/2} > e^{-t/2}/4; the d3-node Cauchy bounds hold at every such point (7/10 >= (33/20)/4)",
  1 - rB == 7/10 && 7/10 > 1/4 && 7/10 >= (33/20)/4];
(* the wider-sheet variant c1 = 1/16 is not needed (|w3| >= 7/10 e^{-t/2}); its constants are recorded for reference *)
locC16 = Global`pkgGet[fLocC16]; locB16 = Global`pkgGet[fLocB16];
Print["  wider sheet c1 = 1/16 (not used): KDelta ", N[locC16["thetaBound"]["KDelta"], 6], ", Keta ", N[locC16["criticalPoints"]["Keta"], 6], ", nu0 ",
  locB16["upperRoot"]["nu0"], ", c1 ", locB16["c1"], "   [sha256 ", sha[fLocC16], ", ", sha[fLocB16], "]"];
chk["the wider-sheet files (c1 = 1/16, recorded for reference only) are the files of record", sha[fLocC16] === shaOfRecord[fLocC16] && sha[fLocB16] === shaOfRecord[fLocB16]];
bounds["canonicalSheet"] = <|"statement" -> "see REPORT.txt section 4",
   "aboveS0" -> <|"S0min" -> 199 + 21/64, "lambdaCmin" -> "e^{21/8} > 13", "N2b" -> "unique chart root (the upper root), |w3 + lambda_C| <= 1001/1000", "w3min" -> 12|>,
   "Crays" -> KeyDrop[m8, maj1CondNames], "conditions" -> KeyTake[m8, maj1CondNames], "KDelta" -> KD, "Keta" -> Ke, "rho2" -> rho2, "rB" -> rB,
   "loopRadius" -> "e^{-t/2}/100 in ell", "w3Low" -> "(7/10) e^{-t/2}"|>;

(* =========================================================================================== *)
section["B5. data/rep.m"];
st = If[nChkFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED (rep-a and rep-b ALL CHECKS PASSED)", "FAILED"];
rep = Join[paths, <|"note" -> "agent w5-rep (E8 workflow lr8d5, stage D part 2): the canonical representatives Gamma*_b of the nine E8 strings (rep-a.wls, data/rep-paths.m) and the certified bounds (rep-b.wls): dbar_b (t >= 8), the obstacle distances from the split lines as functions of (S, t) on the window W*, the thresholds, the chart coverage, the band facts, the vertical clearance, the constants of the canonical-sheet lemma.  Definitions and statements: REPORT.txt.",
    "status" -> st,
    "pathsFile" -> <|"file" -> "data/rep-paths.m", "sha256" -> sha[fPaths], "status" -> paths["status"]|>,
    "inputsB" -> Association[Table[f -> sha[f], {f, inB}]],
    "scripts" -> Join[paths["scripts"], <|"rep-b.wls" -> sha[FileNameJoin[{myDir, "rep-b.wls"}]]|>],
    "bounds" -> bounds|>];
Global`pkgPut[rep, FileNameJoin[{myDir, "data", "rep.m"}]];
Print["  wrote data/rep.m (status ", st, ")  sha256 ", sha[FileNameJoin[{myDir, "data", "rep.m"}]]];
summaryExit[];
