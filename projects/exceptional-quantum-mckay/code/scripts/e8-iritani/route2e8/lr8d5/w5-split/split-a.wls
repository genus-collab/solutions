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
(* split-a.wls -- agent w5-split (E8 large radius, workflow lr8d5, stage D part 2, task D4), 18 Oct 2026.
   STEPS 2-4 OF THE EXACT SPLITTING (the E8 analogue of lem:E6Isplit of sec16-08-bounds.tex and of lem:E7Isplit of sec17-08-bounds.tex),
   machine-checked on the E8 data:
     A   inputs (sha256 checked BEFORE reading) and the corner table;
     B   the engines: tropical slopes from the Newton polygons of the arm polynomials, the split form, corner part and rest (projections);
         B3 the band: in B_p1 the quintic arm is a rest arm with a constant tropical slope (no crossing term from the band);
     C   Step 2 (one piece): the regions for every S in W*, the partition into pieces, the piece kinds, the run heights, the vertical
         segments (all on upper lines), the slope part, the event values recomputed from LR8/a2 (A1, A2, A3, A4 with the A4 relabelling of
         period 20), the monodromy of the relabellings, the U-turns in Picard-Lefschetz form;
     D   Step 3 (assembly): sum_P V_P = V_b = sum_c M_bc J_c + r^J_b (table C8 and M of LR8/b1 AND LR8/b2, the E8 plateau, the J_c of LR8/p3);
     E   Step 4 (telescoping): crossings, the four-way slope identity at all 811 crossings, the convergence orders and the ranges of Lemma
         TAILS, the symbolic identity Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b for every row, with controls;
     F   data/split.m (argument "nowrite" suppresses it).
   Exact arithmetic only; no floating-point number decides anything.  Iterators and locals avoid the symbols of the data files. *)

here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{here, "split-lib.wl"}]];
argNoWrite = MemberQ[Rest[$ScriptCommandLine], "nowrite"];
colsP = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};          (* point columns of LR8/b1, b2 e8-M.m and LR8/p3 *)

(* ============================================================================================================================== *)
section["A. INPUTS (sha256 checked before reading) AND THE CORNER TABLE"];
bindInputs[];
loadInputs[]; setupA2[];
ctab = cornTab["corners"];
cornKey = <|"C" -> {"C+", "C-"}, "E2&E1" -> {"E2&E1"}, "E4&E5" -> {"E4&E5"}, "p8" -> {"p8"}, "E5&E6" -> {"E5&E6"}, "p1" -> {"p1"},
   "E6&E7" -> {"E6&E7"}, "p7" -> {"p7"}|>;
parsePuiseux[x_String] := ToExpression["{" <> StringTake[x, {2, -2}] <> "}"];
parseRoots[x_String] := ToExpression /@ StringCases[x, "a" ~~ dg : DigitCharacter :> dg];
cornCmp[levTab_] := Table[Module[{ee = ctab[ky]}, {ee["level"] == levTab[cr], ee["phaseOverPi"] == cPhase[cr], ee["model"] === cType[cr],
     parsePuiseux[ee["Puiseux"]] == cPuiseux[cr], parseRoots[ee["modelRoots"]] == cWp[cr]}], {cr, cornerNames}, {ky, cornKey[cr]}];
okCorn = cornCmp[cLevel];
If[! allTrue[okCorn], Print["  e8-corners.m: ", InputForm[Table[{ky, ctab[ky]["level"], ctab[ky]["phaseOverPi"], ctab[ky]["model"],
      ctab[ky]["Puiseux"], ctab[ky]["modelRoots"]}, {ky, Keys[ctab]}]]]];
chk["my corner table = LR8/a1 e8-corners.m (levels, phases, models, Puiseux orders, model roots in slot order) at the 9 corners", allTrue[okCorn]];
ctrl["a corner table with the levels of E5&E6 and p1 exchanged (203 <-> 204) is refused by the comparison with e8-corners.m",
  ! allTrue[cornCmp[Join[cLevel, <|"E5&E6" -> 204, "p1" -> 203|>]]]];
ctrl["a record hash altered in its last hex digit is refused (rep.m)", Module[{hv = sha[inputTable["rep"][[1]]], alt},
   alt = StringDrop[inputTable["rep"][[2]], -1] <> If[StringTake[inputTable["rep"][[2]], -1] === "0", "1", "0"]; hv =!= alt]];
ciCorn = Association[Table[cx["corner"] -> cx, {cx, ci["corners"]}]];
okCiCorn = Table[Module[{ee = ciCorn[ky]}, {ee["level"] == cLevel[cr], ee["phaseOverPi"] == cPhase[cr], ee["model"] === cType[cr],
     ee["cornerRoots"] == cWp[cr]}], {cr, cornerNames}, {ky, cornKey[cr]}];
chk["my corner table = LR8/a2 e8-corner-integrals.m corners (level, phase, model, corner roots in slot order)", allTrue[okCiCorn]];
okRepCorn = Table[Module[{ee = rep["corners"][cr]}, {ee["level"] == cLevel[cr], ee["type"] === cType[cr], ee["phaseOverPi"] == cPhase[cr],
     ee["argOverPi"] == cArgOver[cr], ee["WpSimpleRootsSlotOrder"] == cWp[cr], ee["puiseuxBottomTop"] == cPuiseux[cr], ee["region"] == cRegion[cr]}],
   {cr, cornerNames}];
chk["my corner table = w5-rep rep.m corners (level, type, phase, arg lambda*, W_p in slot order, Puiseux, region)", allTrue[okRepCorn]];
okTailCorn = Table[tailsDat["puiseux"][ky] == cPuiseux[cr], {cr, cornerNames}, {ky, cornKey[cr]}];
chk["Puiseux orders = w5-rest tails.m (Lemma TAILS)", allTrue[okTailCorn]];
chk["regions and lines = rep.m (regionNames, lines S0..S6)", rep["regionNames"] === cornerNames && rep["lines"] === lineSym];
Print["  rep.m Wstar: ", InputForm[rep["bounds"]["Wstar"]], "  open ends: ", InputForm[rep["bounds"]["WstarOpenEnds"]]];
repW = Association[Table[ToString[ky] -> Join[rep["bounds"]["Wstar"][ky], rep["bounds"]["WstarOpenEnds"][ky]], {ky, Keys[rep["bounds"]["Wstar"]]}]];
chk["the split windows W* = rep.m bounds Wstar with its open ends (keys by name, values exactly)", repW === WstarTab];
restW = restDat["admissibleSplits"]["admissible"];
chk["W* = w5-rest rest.m admissibleSplits (end points exactly; 'closed' / 'left-open')",
  Sort[Keys[restW]] === Sort[Keys[WstarTab]] && allTrue[Table[restW[ky][[1]] == WstarTab[ky][[1]] && restW[ky][[2]] == WstarTab[ky][[2]] &&
       restW[ky][[3]] === If[WstarTab[ky][[3]], "left-open", "closed"] && ! WstarTab[ky][[4]], {ky, Keys[WstarTab]}]]];
tierS = Quiet[Check[<|"S0" -> d8["windows"]["S0"]["S"], "S1" -> d8["windows"]["S1"], "S2" -> d8["windows"]["S2"]["S"], "S3" -> d8["windows"]["S3"],
     "S4" -> d8["windows"]["S4"]["S"], "S5" -> d8["windows"]["S5"]["fixed"], "S6" -> d8["windows"]["S6"]["S"]|>, $Failed]];
Print["  Tier S windows (d8asm-a.m): ", InputForm[tierS]];
inside[wv_, tv_] := (wv[[1]] > tv[[1]] || (wv[[1]] == tv[[1]] && (wv[[3]] || ! tv[[3]]))) && (wv[[2]] < tv[[2]] || (wv[[2]] == tv[[2]] && (wv[[4]] || ! tv[[4]])));
chk["the Tier S windows of LR8D4/d3-asm (d8asm-a.m) = rep.m windowsTierS, and W* lies inside them (the user's decision: Tier S only)",
  AssociationQ[tierS] && KeyMap[ToString, rep["bounds"]["windowsTierS"]] === tierS && allTrue[Table[inside[WstarTab[ky], tierS[ky]], {ky, Keys[WstarTab]}]]];
chk["the band [203 + 1/2, 204 + 1/2], certified on [203 + 7/16, 204 + 9/16]: = rep.m band = w5-band band.m (CERTIFIED, t_band = 8) = rest.m band",
  rep["band"]["Sa"] == bandSa && rep["band"]["Sb"] == bandSb && rep["band"]["certified"] == bandCert && rep["band"]["region"] == 5 &&
   bandDat["band"]["levels"] == {bandSa, bandSb} && bandDat["band"]["certifiedLevels"] == bandCert && bandDat["status"] === "CERTIFIED" &&
   bandDat["tD"] == 8 && restDat["band"]["range"] == {bandSa, bandSb} && restDat["band"]["certified"] == bandCert];
chk["statuses of the sibling records: rep.m, tails.m, rest.m CERTIFIED", StringStartsQ[rep["status"], "CERTIFIED"] &&
   tailsDat["status"] === "CERTIFIED" && restDat["status"] === "CERTIFIED"];
chk["labels and dims: (1, 2, 2', 3, 3', 4, 4', 5, 6) with dims (1, 2, 2, 3, 3, 4, 4, 5, 6)", Keys[strs] === labels &&
   (dimOf /@ labels) === {1, 2, 2, 3, 3, 4, 4, 5, 6}];

(* ============================================================================================================================== *)
section["B1. TROPICAL SLOPES FROM THE NEWTON POLYGONS OF THE ARM POLYNOMIALS (independent of w5-rep and w5-rest)"];
Do[Print["  L = ", lv, ":  e ", sE[lv], "  f ", sF[lv], "  g ", sG[lv], "  w3 ", sW3[lv], "  s_w ", sW[lv]], {lv, annulusMids}];
(* the canonical chart of LR8/b1 REPORT section 2, read as slopes: cubic (e1, e2, e3), quintic (f1, .., f5), quadratic (g1, g2) *)
expTab = {{{0, 0, 1}, {0, 0, 0, 0, 1}, {0, 1}}, {{0, 1/2, 1/2}, {0, 0, 0, 0, 1}, {0, 1}}, {{0, 1/2, 1/2}, {0, 0, 0, 1/2, 1/2}, {0, 1}},
   {{0, 1/2, 1/2}, {0, 0, 0, 1/2, 1/2}, {1/2, 1/2}}, {{0, 1/2, 1/2}, {0, 0, 1/3, 1/3, 1/3}, {1/2, 1/2}},
   {{1/3, 1/3, 1/3}, {0, 0, 1/3, 1/3, 1/3}, {1/2, 1/2}}, {{1/3, 1/3, 1/3}, {0, 1/4, 1/4, 1/4, 1/4}, {1/2, 1/2}},
   {{1/3, 1/3, 1/3}, {1/5, 1/5, 1/5, 1/5, 1/5}, {1/2, 1/2}}};
chk["derived per-label slopes = the canonical chart of LR8/b1 section 2 (cubic, quintic, quadratic) on the 8 annuli above 199",
  Table[{sE[annulusMids[[kx]]], sF[annulusMids[[kx]]], sG[annulusMids[[kx]]]}, {kx, 8}] === expTab];
chk["product relations: each arm's slopes sum to the slope of w3 (= 1) on every annulus above 199",
  allTrue[Table[{Total[sE[lv]] == sW3[lv], Total[sF[lv]] == sW3[lv], Total[sG[lv]] == sW3[lv], sW3[lv] == 1}, {lv, annulusMids}]]];
chk["slopes constant on each annulus (mid - 1/4, mid, mid + 1/4)", allTrue[Table[sW[lv - 1/4] == sW[lv] == sW[lv + 1/4], {lv, annulusMids}]]];
chk["below 199 every velocity vanishes (L = 198, 397/2) and w3 changes slope only at 199",
  sW[198] == ConstantArray[0, 8] && sW[397/2] == ConstantArray[0, 8] && sW3[397/2] == 0 && allTrue[Table[sW3[lv] == 1, {lv, annulusMids}]]];
armChange = Table[{sE[annulusMids[[kx]]] =!= sE[annulusMids[[kx + 1]]], sF[annulusMids[[kx]]] =!= sF[annulusMids[[kx + 1]]],
    sG[annulusMids[[kx]]] =!= sG[annulusMids[[kx + 1]]]}, {kx, 7}];
Print["  arm slope changes at 200, 201, 202, 203, 204, 206, 210 (cubic, quintic, quadratic): ", armChange];
chk["each arm changes slope exactly at its own corner levels (cubic 200, 204; quintic 201, 203, 206, 210; quadratic 202)",
  armChange === {{True, False, False}, {False, True, False}, {False, False, True}, {False, True, False}, {True, False, False},
    {False, True, False}, {False, True, False}}];
chk["top slope: TS(gamma, L > 210) = gamma_3/30 for all 240 roots", allTrue[Table[TS[rt, 211] == rt[[3]]/30, {rt, allRoots}]]];
chk["bottom annulus: TS(gamma, 199 < L < 200) = <gamma, alpha3> for all 240 roots", allTrue[Table[TS[rt, 399/2] == pr[rt, alpha[3]], {rt, allRoots}]]];
chk["the split form: base coefficient Cart . (1/3, 2/3, 1, 4/5, 3/5, 2/5, 1/5, 1/2) = (0, 0, 1/30, 0, .., 0)",
  Cart . {1/3, 2/3, 1, 4/5, 3/5, 2/5, 1/5, 1/2} == {0, 0, 1/30, 0, 0, 0, 0, 0}];
chk["the arm coefficients of the split form are traceless (cubic, quintic, quadratic) for all 240 roots",
  allTrue[Table[{Total[cubicCoef[rt]] == 0, Total[quinticCoef[rt]] == 0, Total[quadCoef[rt]] == 0}, {rt, allRoots}]]];
chk["root-coordinate slope = slope through the split form (base 1/30), all 240 roots x 8 annuli",
  allTrue[Table[TS[rt, lv] == TSsplit[rt, lv], {rt, allRoots}, {lv, annulusMids}]]];
ctrl["the split form with E7's base coefficient 1/12 disagrees with the root-coordinate slope",
  ! allTrue[Table[TS[rt, lv] == TSsplit[rt, lv, 1/12], {rt, allRoots}, {lv, annulusMids}]]];
wrongQuinticVals[lev_] := {0, 0, valQ[{0, 0, 0, 0, 0, 0, 1, 0}], valQ[{0, 0, 0, 0, 0, 2, 2, 0}], valQ[{0, 0, 0, 0, 1, 2, 3, 0}],
   valQ[{0, 0, 0, 1, 2, 3, 4, 0}] + valW3[lev]};
ctrl["a wrong Newton polygon (quintic mu^2 coefficient Q7^2 Q6^2 instead of Q7^2 Q6) changes the quintic slopes",
  Table[slopeVec[wrongQuinticVals, annulusMids[[kx]]], {kx, 8}] =!= expTab[[All, 2]]];

section["B2. CORNER PART AND REST (orthogonal projections): end slopes by two routes, rest slopes constant on the regions"];
okPerp = Table[Table[pr[projPerp[rt, cr], alpha[kx]] == 0, {kx, cWp[cr]}], {cr, cornerNames}, {rt, allRoots}];
chk["the rest root gamma - proj_V(gamma) is orthogonal to the roots of W_p (8 corners x 240 roots)", allTrue[okPerp]];
okConst = Table[restSlopeBelow[cr, rt] == restSlopeAbove[cr, rt], {cr, cornerNames}, {rt, allRoots}];
chk["rest slope s_p(gamma) is the same just below and just above L_p (8 corners x 240 roots)", allTrue[okConst]];
chk["rest slope at C is 0 for every root (the W_C-invariant part has slope 0 on B_C)", allTrue[Table[restSlope["C", rt] == 0, {rt, allRoots}]]];
okTopZero = Table[modelTopA[cr, rt] == 0, {cr, armCorners}, {rt, allRoots}];
chk["the corner part of every arm corner has slope 0 above its corner level (its slot coefficients sum to 0)", allTrue[okTopZero]];
okAB = Table[{If[cr === "C", True, modelBottomA[cr, rt] == modelBottomB[cr, rt]], modelTopA[cr, rt] == modelTopB[cr, rt]},
   {cr, cornerNames}, {rt, allRoots}];
chk["end slopes of the corner part: projection route = LR8/a2 model one-forms with the model label slopes on LR8/b1's charts (8 corners)",
  allTrue[okAB]];
okCoefA2 = Table[coefOf[cr, rt] == modelCoefB[cr, rt], {cr, armCorners}, {rt, allRoots}];
chk["coefficients of the projection on the canonical positions = LR8/a2's one-form coefficients (A1, A2, A3, A4; 240 roots)", allTrue[okCoefA2]];
ctrl["route B with the top label slopes at the bottom of the A2 corners disagrees",
  Block[{bottomChartSlopes = Function[cr, Switch[cType[cr], "A1", {0, 1}, "A2", {1/3, 1/3, 1/3}, "A3", {0, 1/3, 1/3, 1/3},
       "A4", {0, 1/4, 1/4, 1/4, 1/4}, "C", {Missing[]}]]},
   ! allTrue[Table[modelBottomA[cr, rt] == modelBottomB[cr, rt], {cr, {"p1", "E5&E6"}}, {rt, allRoots}]]]];
ctrl["route B with the A1-type slopes (0, 1, 0, 0, 0) on the p7 bottom chart disagrees",
  Block[{bottomChartSlopes = Function[cr, Switch[cType[cr], "A1", {0, 1}, "A2", {0, 1/2, 1/2}, "A3", {0, 1/3, 1/3, 1/3},
       "A4", {0, 1, 0, 0, 0}, "C", {Missing[]}]]},
   ! allTrue[Table[modelBottomA["p7", rt] == modelBottomB["p7", rt], {rt, allRoots}]]]];
repPairs = Flatten[Table[Module[{pc = pcx}, Table[{b, pc["index"], pc["region"], rs[[1]], rs[[2]]}, {rs, pc["restSlopes"]}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 2];
okRepRest = (#[[5]] == restSlope[regionCorner[#[[3]]], #[[4]]]) & /@ repPairs;
Print["  (piece, root) pairs with a stored rest slope: ", Length[repPairs]];
chk["my rest slopes = w5-rep's stored rest slopes on all " <> ToString[Length[repPairs]] <> " (piece, root) pairs",
  Length[repPairs] == 1210 && allTrue[okRepRest]];
ctrl["the rest slopes taken with the corner of the next region disagree with rep.m's on some pair",
  ! allTrue[(#[[5]] == restSlope[regionCorner[Min[#[[3]] + 1, 7]], #[[4]]]) & /@ repPairs]];

section["B3. THE BAND: IN B_p1 THE QUINTIC ARM IS A REST ARM WITH A CONSTANT TROPICAL SLOPE (no crossing term from the band)"];
bp1Pieces = Flatten[Table[Module[{pc = pcx}, If[pc["region"] == 5, {{b, pc}}, {}]], {b, labels}, {pcx, strs[b]["pieces"]}], 2];
bp1Events = Flatten[Table[strs[pc[[1]]]["events"][[ix]], {pc, bp1Pieces}, {ix, pc[[2]]["events"]}], 1];
bp1Roots = Union[Flatten[Table[Join[{pc[[2]]["rootIn"], pc[[2]]["rootOut"]}, Flatten[{#["rootBefore"], #["rootAfter"]} & /@
        (strs[pc[[1]]]["events"][[#]] & /@ pc[[2]]["events"]), 1]], {pc, bp1Pieces}], 1]];
bp1Roots = DeleteCases[bp1Roots, None];
Print["  B_p1 pieces: ", Length[bp1Pieces], ";  their events: ", Length[bp1Events], " (corners ", Union[#["corner"] & /@ bp1Events],
  ");  roots carried: ", Length[bp1Roots]];
chk["the roots carried in B_p1 (77) = rep.m facts rootsInBp1; the events in B_p1 pieces are exactly the 119 p1 events (no event of a " <>
   "quintic-arm corner lies in B_p1)", Sort[bp1Roots] === Sort[rep["facts"]["rootsInBp1"]] && Length[bp1Roots] == 77 &&
   Length[bp1Events] == 119 && Union[#["corner"] & /@ bp1Events] === {"p1"} &&
   Count[Flatten[Table[#["corner"] & /@ strs[b]["events"], {b, labels}]], "p1"] == 119];
bandLevels = {203 + 1/64, bandSa - 1/64, bandSa + 1/64, 204 - 1/64, 204 + 1/64, bandSb - 1/64, bandSb + 1/64, 206 - 1/64};
chk["the rest slope of p1, s_p1(gamma) = TS(gamma - proj_V(gamma)), is the same at the levels 203 + 1/64, S_a -+ 1/64, 204 -+ 1/64, " <>
   "S_b -+ 1/64, 206 - 1/64 for all 240 roots (constant on (203, 206), the band and its ends included)",
  allTrue[Table[Equal @@ Table[TS[projPerp[rt, "p1"], lv], {lv, bandLevels}], {rt, allRoots}]]];
chk["s_p1(gamma) = gamma_3/30 + s_band(gamma), s_band = (c3 + c4 + c5)/3 = -(c1 + c2)/3 the quintic slope on (203, 206) (240 roots): " <>
   "the rest in B_p1 is the base, the quintic arm (the band's arm) and the quadratic arm (slope 0 there)",
  allTrue[Table[With[{cq = quinticCoef[rt]}, {restSlope["p1", rt] == rt[[3]]/30 + bandSlope[rt], bandSlope[rt] == (cq[[3]] + cq[[4]] + cq[[5]])/3,
      bandSlope[rt] == -(cq[[1]] + cq[[2]])/3, quadCoef[rt] . sG[205] == 0}], {rt, allRoots}]]];
chk["W_p1 acts on the cubic arm only: the quintic coefficients of gamma - proj_V(gamma) at p1 are those of gamma (240 roots); the quintic " <>
   "coefficients = the slot coefficients at p7 (two routes)",
  allTrue[Table[{quinticCoef[projPerp[rt, "p1"]] == quinticCoef[rt], quinticCoef[rt] == coefOf["p7", rt]}, {rt, allRoots}]]];
bcTab = bandCoef["table"];
bcAssoc = Association[Join[Table[row[[1]] -> {row[[2]], row[[3]]}, {row, bcTab}], Table[-row[[1]] -> {-row[[2]], -row[[3]]}, {row, bcTab}]]];
chk["the quintic coefficients and band slopes = w5-band band-coefficients.m (120 positive roots; the negative roots with -c, -s)",
  Length[bcTab] == 120 && allTrue[Table[bcAssoc[rt] === {quinticCoef[rt], bandSlope[rt]}, {rt, allRoots}]]];
ctrl["the band slopes taken with the quintic velocities of (206, 210) disagree with band-coefficients.m",
  ! allTrue[Table[bcAssoc[rt][[2]] == quinticCoef[rt] . sF[208], {rt, allRoots}]]];
repQ = Flatten[Table[Module[{pc = pcx}, Table[{qc[[1]], qc[[2]]}, {qc, pc["quinticCoef"]}]], {b, labels}, {pcx, strs[b]["pieces"]}], 2];
chk["rep.m's stored quintic coefficients (all pieces) = mine", Length[repQ] == 1210 && allTrue[(quinticCoef[#[[1]]] == #[[2]]) & /@ repQ]];
p1Evs = Flatten[Table[Select[strs[b]["events"], #["corner"] === "p1" &], {b, labels}], 1];
chk["every p1 event (119) leaves the quintic coefficients unchanged (W_p1 is orthogonal to alpha_4 .. alpha_7): along every B_p1 piece " <>
   "the quintic part of the integrand is that of one root", Length[p1Evs] == 119 &&
   allTrue[Table[If[ev["kind"] === "start", True, quinticCoef[ev["rootBefore"]] == quinticCoef[ev["rootAfter"]]], {ev, p1Evs}]]];
chk["B_p1 = [S4, S5] lies in (203, 206) for every S in W* (S4 > 203 open, S5 <= 206 - 5/16); the band is used on [max(S4, S_a), " <>
   "min(S5, S_b)], a non-empty part of the certified levels; the uncovered quintic interval (203 + 17/32, 204 + 1/16) lies in B_p1",
  WstarTab["S4"][[1]] == 203 && WstarTab["S4"][[3]] && WstarTab["S5"][[2]] < 206 && Max[WstarTab["S4"][[2]], bandSa] < Min[WstarTab["S5"][[1]], bandSb] &&
   bandCert[[1]] <= bandSa && bandSb <= bandCert[[2]] && WstarTab["S4"][[2]] <= 203 + 17/32 && 204 + 1/16 <= WstarTab["S5"][[1]]];
allCrossLines = Union[Flatten[Table[#["line"] & /@ strs[b]["crossings"], {b, labels}]]];
chk["no crossing of any representative lies on a band end: the lines of the 811 crossings are S0 .. S6 only (the band is not a region)",
  allCrossLines === Sort[lineSym] && FreeQ[allCrossLines, bandSa] && FreeQ[allCrossLines, bandSb]];
ctrl["the rest slope of p1 is NOT constant across the quintic corner levels: with the velocities of (202, 203) or of (206, 210) some B_p1 " <>
   "root has another rest slope (so a region containing 203 or 206 would need a crossing term)",
  ! allTrue[Table[TS[projPerp[rt, "p1"], 405/2] == restSlope["p1", rt], {rt, bp1Roots}]] &&
   ! allTrue[Table[TS[projPerp[rt, "p1"], 208] == restSlope["p1", rt], {rt, bp1Roots}]]];
e56Evs = Flatten[Table[Select[strs[b]["events"], #["corner"] === "E5&E6" && #["kind"] =!= "start" &], {b, labels}], 1];
ctrl["the quintic-coefficient test is not vacuous: some E5&E6 event changes the quintic coefficients",
  ! allTrue[Table[quinticCoef[ev["rootBefore"]] == quinticCoef[ev["rootAfter"]], {ev, e56Evs}]]];

(* ============================================================================================================================== *)
section["C0. THE REGIONS FOR EVERY SPLIT SET IN W* (exact)"];
winOf[sx_] := WstarTab[SymbolName[sx]];
regionCheck[verbose_] := Table[Module[{lo = regionLo[rg], hi = regionHi[rg], cr = regionCorner[rg], wl, wh, insideOK, otherOK, lvls},
    wl = If[lo === -Infinity, {-Infinity, -Infinity, False, False}, winOf[lo]];
    wh = If[hi === Infinity, {Infinity, Infinity, False, False}, winOf[hi]];
    (* the union over W* of the region: from wl[[1]] (excluded if that window is open below) to wh[[2]] *)
    lvls = Select[cornerLevelsList, (If[wl[[3]], # > wl[[1]], # >= wl[[1]]] && # <= wh[[2]]) &];
    insideOK = (wl[[2]] < cLevel[cr]) && (cLevel[cr] < wh[[1]] || (cLevel[cr] == wh[[1]] && wh[[3]]));
    otherOK = lvls === {cLevel[cr]};
    If[verbose, Print["  region ", rg, " (", cr, "): corner levels in the union over W*: ", lvls]];
    insideOK && otherOK], {rg, 0, 7}];
regionOK = regionCheck[True];
chk["for every S in W* each region contains exactly one corner level, its own, strictly inside (no band region)", allTrue[regionOK]];
ctrl["with the window of S4 extended to 204 (closed) B_E5&E6 could contain the level 204 of p1: refused",
  Block[{WstarTab = Join[WstarTab, <|"S4" -> {203, 204, True, False}|>]}, ! allTrue[regionCheck[False]]]];
(* the model obstacles of p lie at |lambda| = |lambda*_p| < 1 (A1 1/4, A2 4/27, A3 27/256, A4 256/3125), the upper line at
   |lambda| = e^{(S_up - L_p) t} > 1; at C |lambda*_+-| = |1 -+ r|^2 <= (1 + e^{-4})^2 <= (1 + 1/50)^2 < 2 < e^{21/8} <= |lambda_C| on S0 *)
chk["no model obstacle beyond the upper line of its region (A_n: |lambda*| < 1 < |lambda| there; C: (1 + 1/50)^2 < 2 < e^{21/8})",
  1/4 < 1 && 4/27 < 1 && 27/256 < 1 && 256/3125 < 1 && expLow[4, 8] >= 50 && (1 + 1/50)^2 < 2 && expLow[21/8, 2] >= 2 &&
   8 (WstarTab["S0"][[1]] - 199) == 21/8 && allTrue[Table[cLevel[regionCorner[rg]] < winOf[regionHi[rg]][[1]] ||
      (cLevel[regionCorner[rg]] == winOf[regionHi[rg]][[1]] && winOf[regionHi[rg]][[3]]), {rg, 1, 6}]]];

(* ============================================================================================================================== *)
section["C1-C2. STEP 2: THE PIECES (partition of the events, path continuity, kinds)"];
okPart = Table[Module[{pcs = strs[b]["pieces"], ne = Length[strs[b]["events"]]},
    {Flatten[#["events"] & /@ pcs] === Range[ne], (#["index"] & /@ pcs) === Range[Length[pcs]],
     pcs[[1]]["entry"] === "start", pcs[[-1]]["exit"] === "infinity",
     allTrue[Table[pcs[[jx]]["entry"] === jx - 1, {jx, 2, Length[pcs]}]], allTrue[Table[pcs[[jx]]["exit"] === jx, {jx, 1, Length[pcs] - 1}]],
     Length[strs[b]["crossings"]] == Length[pcs] - 1, allTrue[Table[strs[b]["crossings"][[jx]]["index"] == jx, {jx, Length[pcs] - 1}]]}],
   {b, labels}];
chk["every event lies in exactly one piece, in order; piece j has entry j - 1 and exit j; first entry = start, last exit = infinity; " <>
   "crossings = pieces - 1 per string", allTrue[okPart]];
segStart[sg_] := Switch[sg["kind"], "run" | "startRun", {sg["from"], sg["Y"]}, "vert", {sg["line"], sg["Y1"]},
   "fold", {sg["from"], sg["Y"]}, "atInfinity", {Infinity, sg["Y1"]}, _, {"?"}];
segEnd[sg_] := Switch[sg["kind"], "run" | "startRun", {sg["to"], sg["Y"]}, "vert", {sg["line"], sg["Y2"]},
   "fold", {sg["from"], sg["Y"]}, "atInfinity", {Infinity, sg["Y2"]}, _, {"?"}];
okCont = Table[Module[{its = strs[b]["items"], segsP, segsI, crI, ok1, ok2, ok3},
    segsP = Flatten[#["segments"] & /@ strs[b]["pieces"], 1];
    segsI = Select[its, #["item"] === "seg" &]; crI = Select[its, #["item"] === "cross" &];
    ok1 = (segsP === segsI) && (Length[crI] == Length[strs[b]["crossings"]]) &&
      allTrue[Table[KeyDrop[strs[b]["crossings"][[jx]], {"index", "slope", "puiseuxLowerTop", "puiseuxUpperBottom"}] === crI[[jx]], {jx, Length[crI]}]];
    ok2 = allTrue[Table[segEnd[segsI[[jx]]] === segStart[segsI[[jx + 1]]], {jx, Length[segsI] - 1}]];
    ok3 = allTrue[Table[Module[{pos = First[FirstPosition[its, crI[[jx]]]], prev, next},
        prev = its[[pos - 1]]; next = its[[pos + 1]];
        segEnd[prev] === {crI[[jx]]["line"], crI[[jx]]["Y"]} && segStart[next] === {crI[[jx]]["line"], crI[[jx]]["Y"]}], {jx, Length[crI]}]];
    {ok1, ok2, ok3, segStart[First[segsI]][[1]] === "crit", segEnd[Last[segsI]][[1]] === Infinity}], {b, labels}];
Print["  path continuity per string {pieces = items, consecutive segments join, crossings at the joins, start at crit, end at +oo}: ", okCont];
chk["the pieces cover Gamma*_b exactly and the path is continuous (each segment starts where the previous ends; each crossing sits " <>
   "at the join of its two segments; the path starts at the critical value and ends at Re ell = +oo), so T_b = sum_P int_P", allTrue[okCont]];
ctrl["a vertical step with a wrong end height (T[1] second segment ending 2 higher) breaks the continuity",
  Module[{its = strs["1"]["items"], segsI}, segsI = Select[its, #["item"] === "seg" &];
   segsI[[2]] = Append[segsI[[2]], "Y2" -> {segsI[[2]]["Y2"][[1]] + 2, None}];
   ! allTrue[Table[segEnd[segsI[[jx]]] === segStart[segsI[[jx + 1]]], {jx, Length[segsI] - 1}]]]];
evOf[b_, ix_] := strs[b]["events"][[ix]];
kindOK[b_, pc_] := Module[{pe = pc["events"], kinds, rg = pc["region"], e1, e2},
   kinds = (evOf[b, #]["kind"]) & /@ pe;
   Switch[pc["kind"],
    "startC", rg == 0 && kinds === {"start"} && evOf[b, pe[[1]]]["corner"] === "C",
    "startOut", kinds === {"start"} && evOf[b, pe[[1]]]["dir"] == 1 && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "startIn", kinds === {"start"} && evOf[b, pe[[1]]]["dir"] == -1 && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "crossing", kinds === {"cross"} && rg == cRegion[evOf[b, pe[[1]]]["corner"]],
    "pass", kinds === {"pass"} && rg == cRegion[evOf[b, pe[[1]]]["corner"]] && pc["exit"] =!= "infinity",
    "final pass", kinds === {"pass"} && evOf[b, pe[[1]]]["corner"] === "p7" && evOf[b, pe[[1]]]["dir"] == 1 && pc["exit"] === "infinity",
    "uturn", (e1 = evOf[b, pe[[1]]]; e2 = evOf[b, pe[[2]]];
      kinds === {"uturn1", "uturn2"} && e1["id"] === e2["id"] && Abs[e1["gap"] - e2["gap"]] == 1 && e1["dir"] == -e2["dir"] &&
       e1["corner"] === e2["corner"] && rg == cRegion[e1["corner"]]),
    "cturn", kinds === {"cturn"} && rg == 0,
    _, False]];
okKinds = Table[kindOK[b, pc], {b, labels}, {pc, strs[b]["pieces"]}];
kindCount = Counts[Flatten[Table[pc["kind"], {b, labels}, {pc, strs[b]["pieces"]}]]];
Print["  piece kinds: ", kindCount];
chk["every piece's kind matches its events (start, crossing, pass, final pass, U-turn = two passages at one vertex in adjacent gaps " <>
   "and opposite directions, C-turn)", allTrue[okKinds]];
chk["counts: 820 pieces = startC 2 + startOut 5 + startIn 2 + crossing 582 + pass 110 + final pass 9 + uturn 54 + cturn 56; no band piece",
  Total[kindCount] == 820 && KeySort[kindCount] === KeySort[<|"startC" -> 2, "startOut" -> 5, "startIn" -> 2, "crossing" -> 582, "pass" -> 110,
     "final pass" -> 9, "uturn" -> 54, "cturn" -> 56|>]];
chk["every piece lies in one region (all its segments) and holds at most two events; 874 events in all",
  allTrue[Table[{Length[Union[#["region"] & /@ pc["segments"]]] == 1, First[Union[#["region"] & /@ pc["segments"]]] == pc["region"],
     Length[pc["events"]] <= 2}, {b, labels}, {pc, strs[b]["pieces"]}]] && Total[Length[strs[#]["events"]] & /@ labels] == 874];

section["C3-C5. STEP 2: THE MODEL PATHS (run heights, vertical segments, U-turns)"];
gapCentre[cr_, gp_] := cPhase[cr] + 2 gp + If[MemberQ[{"A2", "A4"}, cType[cr]], 1, 0];
segOK[b_, sg_] := Module[{rg = sg["region"], ee},
   Switch[sg["kind"],
    "run", ee = evOf[b, sg["event"]];
     MemberQ[{"cross", "uturn1", "uturn2", "pass"}, ee["kind"]] && rg == cRegion[ee["corner"]] &&
      sg["Y"] === {gapCentre[ee["corner"], ee["gap"]], None} && sg["dir"] == ee["dir"] &&
      sg["from"] === If[ee["dir"] == 1, regionLo[rg], regionHi[rg]] && sg["to"] === If[ee["dir"] == 1, regionHi[rg], regionLo[rg]],
    "startRun", ee = evOf[b, sg["event"]];
     ee["kind"] === "start" && rg == cRegion[ee["corner"]] && sg["from"] === "crit" &&
      sg["to"] === If[ee["dir"] == 1, regionHi[rg], regionLo[rg]] && sg["Y"][[2]] === ee["id"][[1]] &&
      sg["Y"][[1]] == cPhase[ee["corner"]] + cArgOver[ee["corner"]] + 2 ee["k"],
    "fold", ee = evOf[b, sg["event"]];
     ee["kind"] === "cturn" && rg == 0 && sg["from"] === lineOf[0] && sg["to"] === "crit" && sg["Y"][[2]] === "1" &&
      sg["Y"][[1]] == cPhase["C"] + cArgOver["C"] + 2 ee["k"] && sg["cw"] === False,
    "vert", MemberQ[{"step", "U-turn"}, sg["role"]],
    "atInfinity", rg == 7,
    _, False]];
okSegs = Table[segOK[b, sg], {b, labels}, {pc, strs[b]["pieces"]}, {sg, pc["segments"]}];
chk["every run lies on the centre line of the gap of its event (A1, A3: phase + 2n; A2, A4: phase + 2n + 1) and spans its region in its " <>
   "direction (an upward run at p7 to +oo); start runs begin at the critical value at the height of the local lift k; C-turn folds " <>
   "(counterclockwise) at the lift (1, k)", allTrue[okSegs]];
ctrlSegs = Module[{pc = strs["2'"]["pieces"][[5]], sg2}, sg2 = SelectFirst[pc["segments"], #["kind"] === "run" &];
   ! segOK["2'", Append[sg2, "Y" -> {sg2["Y"][[1]] + 2, None}]]];
ctrl["a run moved by one gap (Y + 2) is refused", ctrlSegs];
vertList = Flatten[Table[Module[{pc = pcx}, Table[{b, pc["index"], pc["region"], sg}, {sg, Select[pc["segments"], #["kind"] === "vert" &]}]],
    {b, labels}, {pcx, strs[b]["pieces"]}], 2];
vertUpper = Select[vertList, #[[4]]["line"] === regionHi[#[[3]]] &];
Print["  vertical segments: ", Length[vertList], " (steps ", Count[vertList, v_ /; v[[4]]["role"] === "step"], ", U-turn ",
  Count[vertList, v_ /; v[[4]]["role"] === "U-turn"], "), on the upper line of their region: ", Length[vertUpper]];
chk["ALL 814 vertical segments (811 steps + 3 U-turn segments) lie on the UPPER line of their region (E8 has no downward-first U-turn)",
  Length[vertList] == 814 && Length[vertUpper] == 814 && Count[vertList, v_ /; v[[4]]["role"] === "step"] == 811];
ctrl["a vertical segment moved to the lower line of its region (the first one of T[2], in B_E6&E7) is refused by the upper-line test",
  Module[{vx = SelectFirst[vertList, #[[1]] === "2" && #[[3]] > 0 &]}, ! (regionLo[vx[[3]]] === regionHi[vx[[3]]])]];
uturnInfo = Flatten[Table[Module[{pc = pcx, e1, e2, far},
     If[pc["kind"] =!= "uturn", Nothing,
      e1 = evOf[b, pc["events"][[1]]]; e2 = evOf[b, pc["events"][[2]]]; far = If[e1["dir"] == 1, regionHi[pc["region"]], regionLo[pc["region"]]];
      <|"b" -> b, "piece" -> pc["index"], "corner" -> e1["corner"], "k" -> e1["k"], "g1" -> e1["gap"], "g2" -> e2["gap"], "dir1" -> e1["dir"],
       "far" -> far, "farOK" -> If[far === Infinity, Count[pc["segments"], sx_ /; sx["kind"] === "atInfinity"] == 1,
         Count[pc["segments"], sx_ /; sx["kind"] === "vert" && sx["role"] === "U-turn" && sx["line"] === far] == 1],
       "gapsOK" -> (Sort[{e1["gap"], e2["gap"]}] === If[MemberQ[{"A2", "A4"}, cType[e1["corner"]]], {e1["k"] - 1, e1["k"]}, {e1["k"], e1["k"] + 1}] &&
          e2["k"] == e1["k"])|>]], {b, labels}, {pcx, strs[b]["pieces"]}], 1];
chk["all 54 U-turns turn upwards first; the connecting segment lies on the far line in that direction: 51 at p7 joined at Re ell = +oo, " <>
   "3 at E6&E7 on S6 (the upper line of B_E6&E7)", Length[uturnInfo] == 54 && allTrue[(#["dir1"] == 1) & /@ uturnInfo] &&
   allTrue[uturnInfo[[All, "farOK"]]] && Count[uturnInfo, u_ /; u["far"] === Infinity && u["corner"] === "p7"] == 51 &&
   Count[uturnInfo, u_ /; u["far"] === Global`S6 && u["corner"] === "E6&E7"] == 3];
chk["the two passages of every U-turn lie in the two gaps adjacent to its vertex obstacle o_k ({k - 1, k} at p7 (A4), {k, k + 1} at " <>
   "E6&E7 (A3))", Length[uturnInfo] == 54 && allTrue[uturnInfo[[All, "gapsOK"]]]];

section["C6. STEP 2: THE SLOPE PART CONTRIBUTES NOTHING TO V_P"];
startEvs = Flatten[Table[Module[{ee = ex}, If[ee["kind"] === "start", {{b, ee}}, {}]], {b, labels}, {ex, strs[b]["events"]}], 2];
Print["  starts: ", {#[[1]], #[[2]]["cornerRaw"], #[[2]]["k"], #[[2]]["dir"], #[[2]]["rootAfter"]} & /@ startEvs];
chk["at every start the root lies in span(roots of W_p): its W_p-invariant part is 0, so s_p = 0 and the rest vanishes (9 starts)",
  Length[startEvs] == 9 && allTrue[Table[{projPerp[se[[2]]["rootAfter"], se[[2]]["corner"]] == ConstantArray[0, 8],
      restSlope[se[[2]]["corner"], se[[2]]["rootAfter"]] == 0}, {se, startEvs}]]];
ctrl["a start root with a non-zero invariant part (alpha3 at p7) has s_p = 1/30 != 0", restSlope["p7", alpha[3]] == 1/30];
cturnEvs = Flatten[Table[Module[{ee = ex}, If[ee["kind"] === "cturn", {{b, ee}}, {}]], {b, labels}, {ex, strs[b]["events"]}], 2];
chk["at every C-turn the two legs carry the same rest: proj_perp(s3 gamma) = proj_perp(gamma) (56 C-turns); the rest slope there is 0",
  Length[cturnEvs] == 56 && allTrue[Table[{projPerp[ce[[2]]["rootAfter"], "C"] == projPerp[ce[[2]]["rootBefore"], "C"],
      ce[[2]]["rootAfter"] == refl[ce[[2]]["rootBefore"], 3], restSlope["C", ce[[2]]["rootBefore"]] == 0}, {ce, cturnEvs}]]];
ctrl["with s2 in place of s3 the two legs of some C-turn would carry different rests",
  ! allTrue[Table[projPerp[refl[ce[[2]]["rootBefore"], 2], "C"] == projPerp[ce[[2]]["rootBefore"], "C"], {ce, cturnEvs}]]];
endsInf = Table[Module[{pc = pcx}, {pc["entry"] === "start", MemberQ[{"startC", "startOut", "startIn"}, pc["kind"]]}], {b, labels},
   {pcx, strs[b]["pieces"]}];
chk["the extended model path of every piece except the 9 start pieces runs from an end at infinity to an end at infinity (FP of the " <>
   "slope part 0); the start pieces are exactly the pieces whose entry is a start", allTrue[Map[(#[[1]] == #[[2]]) &, endsInf, {2}]] &&
   Count[Flatten[endsInf[[All, All, 1]]], True] == 9];
fpTop = Integrate[Exp[Global`hx Global`xx], {Global`xx, Global`x0, Infinity}, Assumptions -> Re[Global`hx] < 0];
fpBot = Integrate[Exp[Global`hx Global`xx], {Global`xx, -Infinity, Global`x0}, Assumptions -> Re[Global`hx] > 0];
Print["  FP int_{x0}^{oo} e^{h x} dx = ", InputForm[fpTop], " (Re h < 0);  FP int_{-oo}^{x0} e^{h x} dx = ", InputForm[fpBot], " (Re h > 0)"];
chk["the two half-line finite parts of e^{h ell} cancel: -e^{h x0}/h + e^{h x0}/h = 0", Simplify[fpTop + fpBot] === 0 &&
   Simplify[fpTop + Exp[Global`hx Global`x0]/Global`hx] === 0];

section["C7. STEP 2: THE EVENT VALUES RECOMPUTED FROM LR8/a2 (independent implementation) AND V_P"];
chk["A1: per-label P_0 from the form value: P_0[vL] = -G1, P_0[vs] = G1 (LR8/a2 P0note); the form value of vs = -(form value of vL)",
  P0A1L === -1 && P0A1s === 1 && lau[ci["A1"]["P0"]["vs"]/G1] === -P0A1form && StringContainsQ[ci["A1"]["P0note"], "P0[vL] = -G1, P0[vs] = G1"]];
chk["A2: P_0 = (-(1 + q^2), q^2, 1) G2 with sum 0; A3 and A4: P_n sums to 0 over the labels (n = 0..19)",
  P0A2 === {-1 - qS^2, qS^2, 1} && Expand[Total[P0A2]] === 0 && allTrue[Table[Expand[Sum[PnLabel["A3", lb, gp], {lb, 4}]] === 0, {gp, 0, 19}]] &&
   allTrue[Table[Expand[Sum[PnLabel["A4", lb, gp], {lb, 5}]] === 0, {gp, 0, 19}]]];
chk["the A1 and A2 relabellings transcribed here are LR8/a2's relabelTop statements (lem:E6Icorner)",
  ci["A1"]["relabelTop"] === "vL -> v+, vs -> v- (n even); vL -> v-, vs -> v+ (n odd)" &&
   ci["A2"]["relabelTop"] === "v1 -> v^(2-n); (v2, v3) -> (v^(-n), v^(1-n)) (n even), (v^(1-n), v^(-n)) (n odd)"];
b1A4 = {{1, 2, 3, 4, 5}, {3, 2, 1, 4, 5}, {5, 2, 1, 4, 3}, {4, 2, 1, 5, 3}, {2, 4, 1, 5, 3}, {1, 4, 2, 5, 3}, {3, 4, 2, 5, 1}, {5, 4, 2, 3, 1},
   {4, 5, 2, 3, 1}, {2, 5, 4, 3, 1}, {1, 5, 4, 3, 2}, {3, 5, 4, 1, 2}, {5, 3, 4, 1, 2}, {4, 3, 5, 1, 2}, {2, 3, 5, 1, 4}, {1, 3, 5, 2, 4},
   {3, 1, 5, 2, 4}, {5, 1, 3, 2, 4}, {4, 1, 3, 2, 5}, {2, 1, 3, 4, 5}};
b1A3 = {{1, 2, 3, 4}, {2, 1, 3, 4}, {4, 1, 3, 2}, {3, 1, 4, 2}, {1, 3, 4, 2}, {2, 3, 4, 1}, {4, 3, 2, 1}, {3, 4, 2, 1}, {1, 4, 2, 3}, {2, 4, 1, 3},
   {4, 2, 1, 3}, {3, 2, 1, 4}};
b1A2 = {{1, 2, 3}, {3, 2, 1}, {2, 3, 1}, {1, 3, 2}, {3, 1, 2}, {2, 1, 3}};
periodOf[typ_] := Min[Select[Range[40], Function[pp, allTrue[Table[piGap[typ, gp] === piGap[typ, gp + pp], {gp, 0, 39}]]]]];
Print["  transport periods: A1 ", periodOf["A1"], ", A2 ", periodOf["A2"], ", A3 ", periodOf["A3"], ", A4 ", periodOf["A4"]];
chk["transport tables: A4 pi_n has period EXACTLY 20 and is LR8/b1's table (a2''); A3 period 12 = LR8/b1 (a2') (= E7's p6); A2 period 6 " <>
   "= LR8/b1 (a2); A1 period 2 (swap for odd n); pi_0 = id for all four",
  periodOf["A4"] == 20 && (piGap["A4", #] & /@ Range[0, 19]) === b1A4 && periodOf["A3"] == 12 && (piGap["A3", #] & /@ Range[0, 11]) === b1A3 &&
   periodOf["A2"] == 6 && (piGap["A2", #] & /@ Range[0, 5]) === b1A2 && periodOf["A1"] == 2 && piGap["A1", 1] === {2, 1} &&
   allTrue[Table[piGap[typ, 0] === Range[nTop[typ]], {typ, {"A1", "A2", "A3", "A4"}}]]];
(* the canonical chart transcribed here = LR8/b1 e8-M.m "charts" (bottom labels, top labels per corner; A1: (L, s) / (+, -)) *)
b1Charts = mat1["charts"];
chk["my canonical charts (bottom and top labels of the canonical positions) = LR8/b1 e8-M.m charts at the 7 arm corners",
  allTrue[Table[If[cType[cr] === "A1", b1Charts[cr] === {{"L", "s"}, {"+", "-"}},
      b1Charts[cr] === {bottomChart[cType[cr]], topChart[cType[cr]]}], {cr, armCorners}]]];
(* the identifications of the canonical chart (LR8/b1 section 2, uniformly: the top label t_k of the lower corner = the bottom label v_{k+2}
   of the upper corner on the shared positions; A1 top labels v+ = t_0, v- = t_1); (I3) is certified by w5-band (band.m labels "canonical") *)
topIndex[typ_] := If[typ === "A1", {0, 1}, topChart[typ]];
identOK = {topIndex["A1"] + 2 == bottomChart["A2"][[{2, 3}]], topIndex["A1"] + 2 == bottomChart["A2"][[{2, 3}]],
   topIndex["A2"] + 2 == bottomChart["A3"][[{2, 3, 4}]], topIndex["A3"] + 2 == bottomChart["A4"][[{2, 3, 4, 5}]]};
Print["  (I1) E2&E1 -> p1 on (e2, e3), (I2) E4&E5 -> E5&E6 on (f4, f5), (I3) E5&E6 -> E6&E7 on (f3, f4, f5), (I4) E6&E7 -> p7 on (f2, .., f5): ",
  identOK];
chk["the charts encode (I1)-(I4) (top label t_k of the lower corner = bottom label v_{k+2} of the upper one on the shared positions); " <>
   "(I3) is w5-band's certified matching: f3 = (t2, v4), f4 = (t0, v2), f5 = (t1, v3)", allTrue[identOK] &&
   bandDat["labels"]["canonical"] === "f3 = sector 2 (t2, v4), f4 = sector 0 (t0, v2), f5 = sector 1 (t1, v3)"];
ctrl["the naive E6&E7 bottom chart (v1, v2, v3, v4) and the naive p7 bottom chart (v1, .., v5) violate the (I3) and (I4) patterns",
  Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 2, 3, 4}, "A4", {1, 2, 3, 4, 5}]]},
   ! (topIndex["A2"] + 2 == bottomChart["A3"][[{2, 3, 4}]]) && ! (topIndex["A3"] + 2 == bottomChart["A4"][[{2, 3, 4, 5}]])]];
(* the monodromy of the relabelling around the obstacle o_k (U-turn gaps: A2, A4 {k-1, k}; A1, A3 {k, k+1}) is the transposition of the
   pair that collides at o_k = the pair joined by the inward half-thimble at the lift k (rule (a5)) = the support of LR8/a2's hairpins *)
monodromy[typ_, cr_, kv_] := Module[{g1 = If[MemberQ[{"A2", "A4"}, typ], kv, kv], g2 = If[MemberQ[{"A2", "A4"}, typ], kv - 1, kv + 1], pa, pb},
   pa = piGap[typ, g1]; pb = piGap[typ, g2];
   Table[First[FirstPosition[pb, pa[[ss]]]], {ss, Length[pa]}]];
transpositionOf[nn_, pq_] := ReplacePart[Range[nn], {pq[[1]] -> pq[[2]], pq[[2]] -> pq[[1]]}];
monoOK = Table[{cr, kv} -> (monodromy[cType[cr], cr, kv] === transpositionOf[nTop[cType[cr]], startPair[cr, kv, -1]]),
   {cr, {"E2&E1", "p1", "E6&E7", "p7"}}, {kv, 0, 19}];
hairA4 = ci["A4"]["hairpinExpr"];
hairSupport[kv_] := Sort[Select[Range[5], (hairA4 /. {Global`i -> #, Global`k -> kv}) =!= 0 &]];
chk["monodromy of the relabellings around o_k = the transposition of the pair of the inward half-thimble at the lift k (A1, A2, A3, A4; " <>
   "k = 0..19); for A4 this pair is the support of LR8/a2's hairpinExpr (v1 and v_{Mod[-k,4]+2}); for A3 the hairpin statement names " <>
   "j = Mod[2-k, 3]", allTrue[Values[Flatten[monoOK]]] &&
   allTrue[Table[hairSupport[kv] === Sort[bottomChart["A4"][[#]] & /@ startPair["p7", kv, -1]], {kv, 0, 19}]] &&
   StringContainsQ[ci["A3"]["hairpin"], "j = Mod[2-k, 3]"]];
chk["A1 and A2 passage values = LR8/a2's closed forms passRoot, passRootEven/Odd at the five A1/A2 corners (240 roots, gaps 0..11)",
  allTrue[Table[{
     Table[valueUp[cr, rt, gp] === Expand[ci["A1"]["passRoot"]/G1 /. {Global`bb -> pr[rt, alpha[cWp[cr][[1]]]], Global`n -> gp}],
      {cr, {"E2&E1", "E4&E5", "p8"}}],
     Table[valueUp[cr, rt, gp] === Expand[If[EvenQ[gp], ci["A2"]["passRootEven"], ci["A2"]["passRootOdd"]]/G2 /.
         {Global`aa -> pr[rt, alpha[cWp[cr][[1]]]], Global`bb -> pr[rt, alpha[cWp[cr][[2]]]], Global`n -> gp}], {cr, {"p1", "E5&E6"}}]},
    {rt, allRoots}, {gp, 0, 11}]]];
chk["A3 transcription: with the labelling v_i <-> f_i my passage values equal LR8/a2's passRootMod3 (240 roots, gaps 0..11)",
  Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 2, 3, 4}, "A4", {1, 2, 5, 3, 4}]]},
   allTrue[Table[valueUp["E6&E7", rt, gp] === Expand[ci["A3"]["passRootMod3"][[Mod[gp, 3] + 1]]/G3 /.
        {Global`aa -> pr[rt, alpha[6]], Global`bb -> pr[rt, alpha[5]], Global`cc -> pr[rt, alpha[4]], Global`n -> gp}], {rt, allRoots}, {gp, 0, 11}]]]];
a3book[gm_, gp_] := Module[{av = pr[gm, alpha[6]], bv = pr[gm, alpha[5]], cv = pr[gm, alpha[4]]},
   Expand[-qS^(2 gp) Switch[Mod[gp, 3], 0, av qS^-2 + (av + bv) qS^2 + (av + bv + cv), 1, av qS^2 + (av + bv) + (av + bv + cv) qS^-2,
      2, av + (av + bv) qS^-2 + (av + bv + cv) qS^2]]];
chk["A3 passage values on the canonical chart (v1, v4, v2, v3) of E6&E7 = LR8/b1 (a2') for all 240 roots, gaps 0..11",
  allTrue[Table[valueUp["E6&E7", rt, gp] === a3book[rt, gp], {rt, allRoots}, {gp, 0, 11}]]];
chk["A4 transcription: with the labelling v_i <-> f_i my passage values equal LR8/a2's A4 passRoot (240 roots, gaps 0..19)",
  Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 4, 2, 3}, "A4", {1, 2, 3, 4, 5}]]},
   allTrue[Table[valueUp["p7", rt, gp] === Expand[ci["A4"]["passRoot"]/G4 /.
        {Global`aa -> pr[rt, alpha[7]], Global`bb -> pr[rt, alpha[6]], Global`cc -> pr[rt, alpha[5]], Global`dd -> pr[rt, alpha[4]], Global`n -> gp}],
     {rt, allRoots}, {gp, 0, 19}]]]];
a4book[gm_, gp_] := Module[{av = pr[gm, alpha[7]], bv = pr[gm, alpha[6]], cv = pr[gm, alpha[5]], dv = pr[gm, alpha[4]]},
   Expand[-qS^(2 gp) Switch[Mod[gp, 4],
      0, av qS^4 + (av + bv) qS^-2 + (av + bv + cv) qS^2 + (av + bv + cv + dv),
      1, av qS^2 + (av + bv) qS^4 + (av + bv + cv) + (av + bv + cv + dv) qS^-2,
      2, av + (av + bv) qS^2 + (av + bv + cv) qS^-2 + (av + bv + cv + dv) qS^4,
      3, av qS^-2 + (av + bv) + (av + bv + cv) qS^4 + (av + bv + cv + dv) qS^2]]];
chk["A4 passage values on the canonical chart (v1, v2, v5, v3, v4) of p7 = LR8/b1 (a2'') for all 240 roots, gaps 0..19",
  allTrue[Table[valueUp["p7", rt, gp] === a4book[rt, gp], {rt, allRoots}, {gp, 0, 19}]]];
chk["every passage transport maps roots to roots and is inverted by the downward transport (7 arm corners x 240 roots x gaps 0..19)",
  allTrue[Table[With[{gu = transportUp[cr, rt, gp]}, isRoot[gu] && transportDown[cr, gu, gp] == rt], {cr, armCorners}, {rt, allRoots}, {gp, 0, 19}]]];
rec = AssociationMap[recomputeEach, labels];
nOkV = Total[Table[Count[rec[b][[All, "okValue"]], True], {b, labels}]];
nOkR = Total[Table[Count[rec[b][[All, "okRoot"]], True], {b, labels}]];
nOkC = Total[Table[Count[rec[b][[All, "okCont"]], True], {b, labels}]];
Print["  recomputed values equal rep.m's: ", nOkV, " of 874;  roots after: ", nOkR, " of 874;  root continuity: ", nOkC, " of 874"];
chk["the 874 event values (starts, A1/A2/A3/A4 passages up and down, U-turn passages, passes, C-turns) recomputed from LR8/a2's closed " <>
   "forms equal those of rep.m (= LR8/b1 = LR8/b2), and so do the roots after the events", nOkV == 874 && nOkR == 874 && nOkC == 874];
chain = AssociationMap[runChain, labels];
chainOK = Table[allTrue[Table[chain[b][[ix]]["rootAfter"] === strs[b]["events"][[ix]]["rootAfter"] &&
      Expand[chain[b][[ix]]["value"] - strs[b]["events"][[ix]]["value"]] === 0, {ix, Length[chain[b]]}]], {b, labels}];
chk["the rules run along each event list from its start (chained: every root is the rules' own) reproduce all 874 roots and values",
  allTrue[chainOK]];
unitOf[ee_] := Which[ee["kind"] === "start" && ee["cornerRaw"] === "C-", "K_C- kappa_C^h", ee["corner"] === "C", "K_C+ kappa_C^h",
   True, "G_p kappa_p^h (" <> ee["corner"] <> ")"];
chk["the unit of every event (G_p kappa_p^h at its corner; K_C+ kappa_C^h; K_C- kappa_C^h only at the start of T[6]) = rep.m's",
  allTrue[Table[unitOf[ee] === ee["unit"], {b, labels}, {ee, strs[b]["events"]}]] &&
   Count[Flatten[Table[ee["unit"], {b, labels}, {ee, strs[b]["events"]}]], "K_C- kappa_C^h"] == 1];
chk["final roots: alpha3-coefficient = dim(b) and top slope TS(final root) = dim(b)/30 = A_0(b) for the 9 strings; = finalRoots of " <>
   "LR8/b1 and LR8/b2 e8-M.m (eps_b = +1)", allTrue[Table[With[{gf = chain[b][[-1]]["rootAfter"]}, gf[[3]] == dimOf[b] && TS[gf, 211] == dimOf[b]/30 &&
       gf === mat1["finalRoots"][b] && gf === mat2["finalRoots"][b] && mat1["eps"][b] == 1 && mat2["eps"][b] == 1], {b, labels}]]];
(* the U-turns in Picard-Lefschetz form (REPORT 4.2 (e)): beta = the inward half-thimble root at the vertex lift k *)
uPL = Table[Module[{e1 = evOf[u["b"], strs[u["b"]]["pieces"][[u["piece"]]]["events"][[1]]],
     e2 = evOf[u["b"], strs[u["b"]]["pieces"][[u["piece"]]]["events"][[2]]], gm, be},
    gm = e1["rootBefore"]; be = vanishingRoot[u["corner"], u["k"]];
    {e2["rootAfter"] === reflRoot[gm, be], Expand[rec[u["b"]][[e1["i"]]]["value"] + rec[u["b"]][[e2["i"]]]["value"] +
        pr[gm, be] qS^(2 u["k"]) KinA[cType[u["corner"]]]] === 0, pr[gm, be] != 0}], {u, uturnInfo}];
Print["  U-turns with <gamma, beta_k> != 0: ", Count[uPL[[All, 3]], True], " of ", Length[uPL]];
chk["every U-turn (54) is a Picard-Lefschetz hairpin around o_k: root after = s_beta(root before) and V_P = -<gamma, beta> q^{2k} K^in_p " <>
   "(beta = the inward half-thimble root at the lift k; K^in of A3 at E6&E7, of A4 at p7)",
  Length[uPL] == 54 && allTrue[uPL[[All, 1]]] && allTrue[uPL[[All, 2]]] && Count[uPL[[All, 3]], True] > 0];
countMis[] := Total[Table[Count[recomputeEach[b][[All, "okValue"]], False] + Count[recomputeEach[b][[All, "okRoot"]], False], {b, labels}]];
wrongA4per4 = Function[{typ, lb, gp}, Switch[typ, "A4", If[lb == 1, 4, Mod[Mod[lb - 2 + gp, 4], 5]], _, relabelCore[typ, lb, gp]]];
wrongA4per5 = Function[{typ, lb, gp}, Switch[typ, "A4", If[lb == 1, Mod[-gp - 1, 5], Mod[lb - 2 - gp, 5]], _, relabelCore[typ, lb, gp]]];
wrongA4sign = Function[{typ, lb, gp}, Switch[typ, "A4", If[lb == 1, Mod[gp - 1, 5], Mod[Mod[lb - 2 - gp, 4] + gp, 5]], _, relabelCore[typ, lb, gp]]];
mis1 = Block[{relabel = wrongA4per4}, countMis[]];
ctrl["A4 relabelling with the period 4 of the small labels only: " <> ToString[mis1] <> " mismatches", mis1 > 0];
mis2 = Block[{relabel = wrongA4per5}, countMis[]];
ctrl["A4 relabelling with the period 5 of the top labels only: " <> ToString[mis2] <> " mismatches", mis2 > 0];
mis3 = Block[{relabel = wrongA4sign}, countMis[]];
ctrl["A4 relabelling with the shift of the wrong sign: " <> ToString[mis3] <> " mismatches", mis3 > 0];
mis4 = Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 4, 2, 3}, "A4", {1, 2, 3, 4, 5}]]}, countMis[]];
ctrl["the naive p7 bottom chart (v1, .., v5) <-> (f1, .., f5), i.e. denying (I4): " <> ToString[mis4] <> " mismatches", mis4 > 0];
mis5 = Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 2, 3, 4}, "A4", {1, 2, 5, 3, 4}]]}, countMis[]];
ctrl["the naive E6&E7 bottom chart (v1, .., v4) <-> (f2, .., f5), i.e. denying (I3): " <> ToString[mis5] <> " mismatches", mis5 > 0];
mis6 = Block[{relabel = Function[{typ, lb, gp}, If[typ === "A3", relabelCore[typ, lb, 0], relabelCore[typ, lb, gp]]]}, countMis[]];
ctrl["A3 passages with the gap-0 relabelling in every gap: " <> ToString[mis6] <> " mismatches", mis6 > 0];
mis7 = Block[{PnLabel = Function[{typ, lb, gp}, Switch[typ, "A1", qS^(2 gp) If[lb == 1, P0A1L, P0A1s], "A2", qS^(2 gp) P0A2[[lb]],
        "A3", lau[PnA3fun[lb, gp]/G3], "A4", lau[PnA4fun[lb, gp]/G4]]]}, countMis[]];
ctrl["A2 passages without the odd-gap sheet exchange: " <> ToString[mis7] <> " mismatches", mis7 > 0];
mis8 = Block[{cturnValue = Function[{gm, kc}, -pr[gm, alpha[3]] qS^(2 kc + 2)]}, countMis[]];
ctrl["C-turns one lift higher: " <> ToString[mis8] <> " mismatches", mis8 > 0];
ctrl["the Picard-Lefschetz test is not vacuous: with K (outward) in place of K^in some U-turn value is refused",
  ! allTrue[Table[Module[{e1 = evOf[u["b"], strs[u["b"]]["pieces"][[u["piece"]]]["events"][[1]]],
       e2 = evOf[u["b"], strs[u["b"]]["pieces"][[u["piece"]]]["events"][[2]]], gm, be},
      gm = e1["rootBefore"]; be = vanishingRoot[u["corner"], u["k"]];
      Expand[e1["value"] + e2["value"] + pr[gm, be] qS^(2 u["k"]) KA[cType[u["corner"]]]] === 0], {u, uturnInfo}]]];
ctrl["the monodromy test is not vacuous: the period-4 A4 relabelling fails it at some lift",
  Block[{relabel = wrongA4per4}, ! allTrue[Table[monodromy["A4", "p7", kv] === transpositionOf[5, startPair["p7", kv, -1]], {kv, 0, 19}]]]];
(* V_P per piece, in the units of its corner (G_p kappa_p^h; K_C+ kappa_C^h; K_C- kappa_C^h) *)
VPof[b_, pc_] := Total[(rec[b][[#]]["value"]) & /@ pc["events"]];
unitPiece[b_, pc_] := If[pc["region"] == 0, If[pc["kind"] === "startC" && evOf[b, pc["events"][[1]]]["cornerRaw"] === "C-",
    "K_C- kappa_C^h", "K_C+ kappa_C^h"], "G_p kappa_p^h (" <> regionCorner[pc["region"]] <> ")"];
VPtab = Table[<|"string" -> b, "piece" -> pc["index"], "region" -> pc["region"], "corner" -> regionCorner[pc["region"]], "kind" -> pc["kind"],
     "events" -> pc["events"], "VP" -> Expand[VPof[b, pc]], "unit" -> unitPiece[b, pc], "entry" -> pc["entry"], "exit" -> pc["exit"],
     "restSlopes" -> Table[{rt, restSlope[regionCorner[pc["region"]], rt]}, {rt, DeleteCases[Union[{pc["rootIn"], pc["rootOut"]}], None]}],
     "band" -> If[pc["region"] == 5, "B_p1: the quintic arm is a rest arm (constant slope s_band); band on [max(S4, S_a), min(S5, S_b)]", None]|>,
    {b, labels}, {pc, strs[b]["pieces"]}];
chk["the unit of every piece = the unit of each of its events", allTrue[Table[allTrue[(unitOf[evOf[b, #]] === unitPiece[b, pc]) & /@ pc["events"]],
    {b, labels}, {pc, strs[b]["pieces"]}]]];

(* ============================================================================================================================== *)
section["D. STEP 3: sum_P V_P = V_b = sum_c M_bc J_c + r^J_b (table C8 and M of LR8/b1 AND LR8/b2)"];
rowFromPiecesGen[b_, vpFun_] := Module[{acc = AssociationThread[colsP -> 0], cp = 0, cm = 0},
   Do[Module[{pc = pcx, v}, v = vpFun[b, pc];
     Which[pc["region"] == 0, If[pc["kind"] === "startC" && evOf[b, pc["events"][[1]]]["cornerRaw"] === "C-", cm += v, cp += v],
      True, acc[regionCorner[pc["region"]]] += v]], {pcx, strs[b]["pieces"]}];
   Expand[Join[Values[acc], {cp, cm, -(cp + cm), 2 I cm}]]];
rowFromPieces[b_] := rowFromPiecesGen[b, VPof];
chk["e8-M.m (b1 and b2): rows = labels in R(q)'s order, columns (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) = LR8/p3's order",
  mat1["labels"] === labels && mat2["rows"] === labels && mat1["columns"] === Join[colsP, {"1_C", "omega_C"}] && mat2["columns"] === mat1["columns"] &&
   jz["columnOrder"] === mat1["columns"]];
bookRow[mt_, b_] := Module[{ix = First[FirstPosition[labels, b]]}, Expand[Join[mt["C"][[ix]], {mt["cPlus"][[ix]], mt["cMinus"][[ix]], mt["W"][[ix]], mt["R"][[ix]]}]]];
bookRows = AssociationMap[bookRow[mat1, #] &, labels];
okRows1 = Table[Expand[rowFromPieces[b] - bookRow[mat1, b]] === ConstantArray[0, 11], {b, labels}];
okRows2 = Table[Expand[rowFromPieces[b] - bookRow[mat2, b]] === ConstantArray[0, 11], {b, labels}];
chk["the per-piece model values add up, per corner, to table C8 of LR8/b1 (C, c+, c-, W, R: 9 rows x 11 entries)", allTrue[okRows1]];
chk["... and to table C8 of LR8/b2 (the second implementation; 9 rows x 11 entries)", allTrue[okRows2]];
chk["table C8: W_b = -(c+_b + c-_b) and R_b = 2 i c-_b in every row; K_C- only in T[6] (c- = q^16)",
  allTrue[Table[Expand[bookRows[b][[10]] + bookRows[b][[8]] + bookRows[b][[9]]] === 0 && Expand[bookRows[b][[11]] - 2 I bookRows[b][[9]]] === 0,
    {b, labels}]] && (bookRows[#][[9]] & /@ labels) === {0, 0, 0, 0, 0, 0, 0, 0, qS^16}];
Gcol = AssociationThread[colsP -> (Gtype[cType[#]] & /@ colsP)];
Mrebuilt[row_] := Join[Table[row[[jx]] Gcol[colsP[[jx]]]/Global`zz, {jx, 7}],
   {(2 row[[10]] HarmonicNumber[-1 - Global`hh] + Pi row[[11]])/Global`zz, row[[10]]}];
okM1 = Table[Together[Mrebuilt[rowFromPieces[labels[[ix]]]][[jx]] - mat1["M"][[ix, jx]]] === 0, {ix, 9}, {jx, 9}];
okM2 = Table[Together[Mrebuilt[rowFromPieces[labels[[ix]]]][[jx]] - mat2["M"][[ix, jx]]] === 0, {ix, 9}, {jx, 9}];
Print["  M rebuilt from the pieces = M of LR8/b1: ", Count[Flatten[okM1], True], " of 81;  = M of LR8/b2: ", Count[Flatten[okM2], True], " of 81"];
chk["the matrix M(h) rebuilt from the pieces (M_bp = C_bp G_p/z, M_b1C = (2 W_b H_{-1-h} + pi R_b)/z, M_b,omega = W_b) = M of LR8/b1 " <>
   "e8-M.m (81 of 81) and = M of LR8/b2 e8-M.m (81 of 81)", Count[Flatten[okM1], True] == 81 && Count[Flatten[okM2], True] == 81];
ctrl["M rebuilt with G1 in place of G4 in the p7 column disagrees with M of LR8/b1 (in every row)",
  Block[{Gcol = Join[Gcol, <|"p7" -> G1|>]}, allTrue[Table[Together[Mrebuilt[rowFromPieces[labels[[ix]]]][[6]] - mat1["M"][[ix, 6]]] =!= 0, {ix, 9}]]]];
ctrlRow1 = Block[{VPof = Function[{bx, pc}, Total[(rec[bx][[#]]["value"]) & /@ pc["events"]] + If[bx === "2'" && pc["index"] == 3, qS^2, 0]]},
   Expand[rowFromPieces["2'"] - bookRows["2'"]] =!= ConstantArray[0, 11]];
ctrl["one event value altered (T[2'] piece 3 + q^2) breaks the row identity", ctrlRow1];
(* run 1 dropped T[2] piece 10, whose V_P is 0 (an E4&E5 crossing of alpha6 + alpha7, orthogonal to alpha4): an ill-posed control, since
   35 of the 99 pieces of T[2] have V_P = 0.  The control now drops the first non-start piece of T[2] with V_P != 0 and asserts V_P != 0. *)
nZeroT2 = Count[strs["2"]["pieces"], pc_ /; Expand[VPof["2", pc]] === 0];
dropIdx = First[Select[Range[2, Length[strs["2"]["pieces"]]], Expand[VPof["2", strs["2"]["pieces"][[#]]]] =!= 0 &]];
Print["  T[2]: ", nZeroT2, " of ", Length[strs["2"]["pieces"]], " pieces have V_P = 0 (piece 10: V_P = ", VPof["2", strs["2"]["pieces"][[10]]],
  "); dropped for the control: piece ", dropIdx, " (", strs["2"]["pieces"][[dropIdx]]["kind"], " at ", strs["2"]["pieces"][[dropIdx]]["corner"],
  ", V_P = ", VPof["2", strs["2"]["pieces"][[dropIdx]]], ")"];
strsDrop = strs; strsDrop["2"] = Append[strs["2"], "pieces" -> Delete[strs["2"]["pieces"], dropIdx]];
ctrlRow2 = Expand[VPof["2", strs["2"]["pieces"][[dropIdx]]]] =!= 0 &&
   Block[{strs = strsDrop}, Expand[rowFromPieces["2"] - bookRows["2"]] =!= ConstantArray[0, 11]];
ctrl["one piece with V_P != 0 dropped (T[2] piece " <> ToString[dropIdx] <> ") breaks the row identity", ctrlRow2];
(* chained runs with ONE wrong rule: V_P from the rules' own roots *)
chainVP[chn_] := Function[{bx, pc}, Total[(chn[bx][[#]]["value"]) & /@ pc["events"]]];
wrongChainA4 = Block[{relabel = wrongA4per4}, AssociationMap[runChain, labels]];
rowsWrongA4 = Table[Count[Expand[rowFromPiecesGen[b, chainVP[wrongChainA4]] - bookRows[b]], xx_ /; xx =!= 0], {b, labels}];
ctrl["the period-4 A4 relabelling, run along the strings, changes the rows (entries that differ per row: " <> ToString[rowsWrongA4] <> ")",
  Total[rowsWrongA4] > 0];
wrongChainI4 = Block[{bottomChart = Function[typ, Switch[typ, "A1", {1, 2}, "A2", {1, 2, 3}, "A3", {1, 4, 2, 3}, "A4", {1, 2, 3, 4, 5}]]},
   AssociationMap[runChain, labels]];
rowsWrongI4 = Table[Count[Expand[rowFromPiecesGen[b, chainVP[wrongChainI4]] - bookRows[b]], xx_ /; xx =!= 0], {b, labels}];
ctrl["denying (I4) (naive p7 bottom chart), run along the strings, changes the rows (" <> ToString[rowsWrongI4] <> ")", Total[rowsWrongI4] > 0];
jcols = jz["columns"]; tt = Global`tt; hhS = Global`hh;
jOK = Table[Module[{cx = jcols[[kx]], nm = jcols[[kx]]["name"], lvl, ph},
    {lvl, ph} = If[MemberQ[colsP, nm], {cLevel[nm], cPhase[nm]}, {199, -113/12}];
    Simplify[cx["leadingTermPath"] - If[nm === "omega_C", -(tt - I Pi/10) Exp[hhS (lvl tt + I Pi ph)], (2/hhS) Exp[hhS (lvl tt + I Pi ph)]]] === 0],
   {kx, 9}];
Print["  J leading terms along the path = z kappa_c^h (points, 1_C), -x3 kappa_C^h with x3 = t - i pi/10 (omega_C): ", jOK];
chk["J_c of LR8/p3 along X(t): J_p = z kappa_p^h, J_1C = z kappa_C^h, J_omega = -x3 kappa_C^h, kappa_c^h = e^{h (L_c t + i pi phase_c)}, " <>
   "x3 = t - i pi/10 (p3 path x3OnPath)", allTrue[jOK] && (#["name"] & /@ jcols) === jz["columnOrder"] &&
   Simplify[jz["path"]["x3OnPath"] - (tt - I Pi/10)] === 0];
ctrl["J_omega with E7's node phase (x3 = t - i pi/6) is refused",
  Simplify[jcols[[9]]["leadingTermPath"] - (-(tt - I Pi/6) Exp[hhS (199 tt + I Pi (-113/12))])] =!= 0 && jcols[[9]]["name"] === "omega_C"];
(* symbolic identity: V_b = sum_c M_bc J_c + kappa_C^h (c+ rho_+ + c- rho_-), K_C+ = x3 - 2H + rho_+, K_C- = x3 + 2 pi i - 2H + rho_- *)
spZ = 2/spH;
Vsym[row_] := Sum[row[[jx]] spG[colsP[[jx]]] spKap[colsP[[jx]]], {jx, 7}] +
   spKapC (row[[8]] (spX3 - 2 spHH + spRhoP) + row[[9]] (spX3 + 2 Pi I - 2 spHH + spRhoM));
MJsym[row_, withR_: True] := Sum[(row[[jx]] spG[colsP[[jx]]]/spZ) (spZ spKap[colsP[[jx]]]), {jx, 7}] +
   ((2 row[[10]] spHH + If[withR, Pi row[[11]], 0])/spZ) (spZ spKapC) + row[[10]] (-spX3 spKapC);
rJsym[row_] := spKapC (row[[8]] spRhoP + row[[9]] spRhoM);
okMJ = Table[Expand[Vsym[bookRows[b]] - MJsym[bookRows[b]] - rJsym[bookRows[b]]] === 0, {b, labels}];
chk["V_b = sum_c M_bc J_c + r^J_b exactly for the 9 rows (M_bp = C_bp G_p/z, M_b1C = (2 W_b H_{-1-h} + pi R_b)/z, M_b,omega = W_b; " <>
   "r^J_b = kappa_C^h (c+_b rho_+ + c-_b rho_-))", allTrue[okMJ]];
ctrl["without the term pi R_b of M_b,1C the identity fails (row 6, the only start at C-)",
  ! allTrue[Table[Expand[Vsym[bookRows[b]] - MJsym[bookRows[b], False] - rJsym[bookRows[b]]] === 0, {b, labels}]]];
kcp0 = ci["C"]["KCpTerm"] /. Global`kk -> 0;
chk["E8 plateau (LR8/a2 5): the k = 0 term of the series of K_C+ is x3 - 2 H_{-1-h}, so rho_+ = sum_{k >= 1} (terms) = O(Q3)",
  FullSimplify[kcp0 - (Global`x3 - 2 HarmonicNumber[-1 - Global`hh])] === 0];
ctrl["the k = 0 term with H_h in place of H_{-1-h} is refused", FullSimplify[kcp0 - (Global`x3 - 2 HarmonicNumber[Global`hh])] =!= 0];
chk["E8 plateau: K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q3) with 2F1 = 1 + O(Q3), so rho_- = rho_+ + 2 pi i (2F1 - 1) = O(Q3); a2's leading terms; " <>
   "the node data x3 = t - i pi/10", SeriesCoefficient[ci["C"]["F"], {Global`Q3, 0, 0}] === 1 &&
   Simplify[ci["C"]["leading"]["KCm"] - ci["C"]["leading"]["KCp"] - 2 Pi I] === 0 &&
   Simplify[ci["C"]["leading"]["KCp"] - (Global`x3 - 2 HarmonicNumber[-1 - Global`hh])] === 0 && ci["C"]["KCm"] === "K_C+ + 2 pi i F" &&
   StringContainsQ[ci["C"]["nodeData"], "x3 = <alpha3, X> = t - i pi/10"]];

(* ============================================================================================================================== *)
section["E1. STEP 4: EVERY CROSSING IS THE COMMON END OF TWO CONSECUTIVE PIECES IN ADJACENT REGIONS, WITH THE SAME ROOT AND POINT"];
crossInfo[b_, cx_] := Module[{pcs = strs[b]["pieces"], c = cx["index"], jl = cx["lineIndex"], pex, pen, plow, pup, endLow, endUp,
    dirv = cx["dir"]},
   pex = SelectFirst[pcs, #["exit"] === c &]; pen = SelectFirst[pcs, #["entry"] === c &];
   {plow, pup} = If[dirv == 1, {pex, pen}, {pen, pex}];
   endLow = If[dirv == 1, Last[plow["segments"]], First[plow["segments"]]];
   endUp = If[dirv == 1, First[pup["segments"]], Last[pup["segments"]]];
   <|"b" -> b, "c" -> c, "line" -> jl, "dir" -> dirv, "root" -> cx["root"], "Y" -> cx["Y"], "slope" -> cx["slope"],
    "rTopStored" -> cx["puiseuxLowerTop"], "rBotStored" -> cx["puiseuxUpperBottom"],
    "plow" -> plow["index"], "pup" -> pup["index"], "rlow" -> plow["region"], "rup" -> pup["region"],
    "okRegions" -> (plow["region"] == jl && pup["region"] == jl + 1 && cx["lower"] == jl && cx["upper"] == jl + 1 && lineOf[jl] === cx["line"]),
    "okConsec" -> (pex["index"] == c && pen["index"] == c + 1),
    "okRoot" -> (pex["rootOut"] === cx["root"] && pen["rootIn"] === cx["root"]),
    "okPointUp" -> (MemberQ[{"run", "startRun"}, endUp["kind"]] && endUp["Y"] === cx["Y"] &&
        If[dirv == 1, endUp["from"] === lineOf[jl], endUp["to"] === lineOf[jl]]),
    "okPointLow" -> Which[endLow["kind"] === "vert", endLow["line"] === lineOf[jl] && If[dirv == 1, endLow["Y2"], endLow["Y1"]] === cx["Y"],
       MemberQ[{"run", "startRun"}, endLow["kind"]], endLow["Y"] === cx["Y"] && If[dirv == 1, endLow["to"] === lineOf[jl], endLow["from"] === lineOf[jl]],
       True, False]|>];
crs = Flatten[Table[crossInfo[b, cx], {b, labels}, {cx, strs[b]["crossings"]}], 1];
crsAssoc = Association[Table[{cx["b"], cx["c"]} -> cx, {cx, crs}]];
Print["  crossings: ", Length[crs], "  per line: ", KeySort[Counts[crs[[All, "line"]]]]];
chk["811 crossings: each joins the pieces j and j + 1 of its string, lying in the regions below and above its line, in the direction eps",
  Length[crs] == 811 && allTrue[crs[[All, "okRegions"]]] && allTrue[crs[[All, "okConsec"]]]];
chk["at every crossing the two pieces carry the same root (exit root of the one = entry root of the other = the crossing root)",
  allTrue[crs[[All, "okRoot"]]]];
ctrl["a crossing root replaced by s3(root) (T[1] crossing 1, root alpha3) breaks the same-root test",
  Module[{cx = strs["1"]["crossings"][[1]]}, ! crossInfo["1", Append[cx, "root" -> refl[cx["root"], 3]]]["okRoot"]]];
chk["at every crossing the two pieces end at the same point (same line, same height): the extension rays are the two halves of " <>
   "the horizontal line through ell_sigma", allTrue[crs[[All, "okPointUp"]]] && allTrue[crs[[All, "okPointLow"]]]];
chk["per line: 114, 115, 116, 117, 118, 119, 112 crossings on S0, .., S6",
  KeySort[Counts[crs[[All, "line"]]]] === <|0 -> 114, 1 -> 115, 2 -> 116, 3 -> 117, 4 -> 118, 5 -> 119, 6 -> 112|>];

section["E2. STEP 4: AT EVERY CROSSING THE TOP SLOPE OF THE LOWER FORM = THE BOTTOM SLOPE OF THE UPPER FORM = THE TROPICAL SLOPE"];
slopeQuad[cr_] := Module[{gm = cr["root"], jl = cr["line"]},
   {formTop[jl, gm], formBottom[jl + 1, gm], TS[gm, (levelBelowLine[jl] + levelAboveLine[jl])/2], cr["slope"]}];
quads = slopeQuad /@ crs;
okQuad = (Equal @@ #) & /@ quads;
Print["  crossing slopes by line (distinct values): ", Table[jl -> Union[Pick[crs[[All, "slope"]], crs[[All, "line"]], jl]], {jl, 0, 6}]];
chk["four-way slope identity at all 811 crossings of the 9 strings: top slope of the lower model form (rest included) = bottom slope of " <>
   "the upper model form = tropical slope of <gamma, dX'/d ell> between the two corner levels = the stored s_sigma", allTrue[okQuad] &&
   Length[okQuad] == 811];
chk["the crossings at S4 and S5 (the lines of B_p1) are covered: 118 + 119 crossings, slopes on (203, 204) and (204, 206)",
  Count[crs, cx_ /; cx["line"] == 4] == 118 && Count[crs, cx_ /; cx["line"] == 5] == 119 &&
   allTrue[Pick[okQuad, (MemberQ[{4, 5}, #] & /@ crs[[All, "line"]])]]];
ctrl["a stored crossing slope altered by 1/30 (T[1] crossing 7 on S6) is detected",
  crs[[7]]["b"] === "1" && crs[[7]]["c"] == 7 && ! (Equal @@ ReplacePart[slopeQuad[crs[[7]]], 4 -> crs[[7]]["slope"] + 1/30])];
ctrl["the slope of the wrong end (the top slope of the upper form in place of its bottom slope) fails at some crossing",
  ! allTrue[Table[formTop[crx["line"], crx["root"]] == formTop[crx["line"] + 1, crx["root"]], {crx, Select[crs, #["line"] < 6 &]}]]];
ctrl["the tropical slope taken one annulus too high fails at some crossing",
  ! allTrue[Table[TS[crx["root"], (levelBelowLine[crx["line"]] + levelAboveLine[crx["line"]])/2] ==
      TS[crx["root"], annulusMids[[crx["line"] + 2]]], {crx, crs}]]];

section["E3. STEP 4: ABSOLUTE CONVERGENCE OF tau_sigma (Puiseux orders, the ranges of Lemma TAILS, the poles)"];
rTopOf[jl_] := cPuiseux[regionCorner[jl]][[2]];        (* the lower form's top order *)
rBotOf[jl_] := cPuiseux[regionCorner[jl + 1]][[1]];    (* the upper form's bottom order *)
ordTab = Table[{jl, rTopOf[jl], rBotOf[jl]}, {jl, 0, 6}];
Print["  per line {line, r_top of the lower form, r_bot of the upper form}: ", ordTab];
chk["the Puiseux orders stored at the 811 crossings (rep.m) = mine", allTrue[Table[cx["rTopStored"] == rTopOf[cx["line"]] &&
     cx["rBotStored"] == rBotOf[cx["line"]], {cx, crs}]]];
ctrl["with E7's A3 orders (1/3, 1/4) at p7 in place of the A4 orders (1/4, 1/5) the stored bottom orders at S6 disagree",
  Block[{cPuiseux = Join[cPuiseux, <|"p7" -> {1/3, 1/4}|>]}, ! allTrue[Table[cx["rBotStored"] == rBotOf[cx["line"]], {cx, crs}]]]];
minTop = Min[rTopOf /@ crs[[All, "line"]]]; minBot = Min[rBotOf /@ crs[[All, "line"]]];
Print["  over the 811 crossings: tau_sigma converges absolutely for -", minBot, " < Re h < ", minTop];
chk["every tau_sigma converges absolutely on -1/4 < Re h < 1/4 (the orders 1/4 occur only at S6: the A3 top of E6&E7 and the A4 bottom " <>
   "of p7), which contains the splitting strip -1/4 < Re h < 0",
  minBot == 1/4 && minTop == 1/4 && Union[Select[crs, rBotOf[#["line"]] == 1/4 &][[All, "line"]]] === {6} &&
   Union[Select[crs, rTopOf[#["line"]] == 1/4 &][[All, "line"]]] === {6}];
chk["Lemma TAILS (w5-rest tails.m): splitting strip {-1/4, 0}; all tails {-1/4, 1/5} (the top order 1/5 of p7 enters only the last run, " <>
   "never a tau_sigma: no line lies above p7)", tailsDat["splittingStrip"] === {-1/4, 0} && tailsDat["strip"] === {-1/4, 1/5} &&
   FreeQ[ordTab, 1/5]];
(* the ranges of the density bounds of Lemma TAILS on the extension rays, every S in W* and t >= 8: at the split end |lambda| = e^{(S - L_p) t},
   increasing in t for a top ray (S > L_p), decreasing for a bottom ray (S < L_p+): t = 8 at the worst window end is the worst case *)
Wlo[ky_] := WstarTab[ky][[1]]; Whi[ky_] := WstarTab[ky][[2]];
rangeOK = {
   "C top at S0: |lambda_C| >= e^{21/8} >= 4 (C range |lambda| >= 4, |Q3| = e^{-t} <= e^{-8})" -> (8 (Wlo["S0"] - 199) == 21/8 && expLow[21/8, 3] >= 4 &&
      StringContainsQ[tailsDat["C"]["top"]["range"], ">= 4"]),
   "A1 tops (E2&E1 at S1, E4&E5 at S2, p8 at S3): |lambda| > 1 > 1/4 (windows open at the corner level)" -> (Wlo["S1"] == 200 && WstarTab["S1"][[3]] &&
      Wlo["S2"] == 201 && WstarTab["S2"][[3]] && Wlo["S3"] == 202 && WstarTab["S3"][[3]] && StringContainsQ[tailsDat["A1"]["top"]["range"], "> 1/4"]),
   "A2 top E5&E6 at S4: |lambda| > 1 > 4/27 (WIDE top range)" -> (Wlo["S4"] == 203 && WstarTab["S4"][[3]] && StringContainsQ[tailsDat["A2"]["topWide"]["range"], "> 4/27"]),
   "A2 top p1 at S5: |lambda| >= e^{1/2} > 1 (top range |lambda| > 1)" -> (8 (Wlo["S5"] - 204) == 1/2 && StringContainsQ[tailsDat["A2"]["top"]["range"], "> 1"]),
   "A3 top E6&E7 at S6: |lambda| > 1 > 27/256 (WIDE top range)" -> (Wlo["S6"] == 206 && WstarTab["S6"][[3]] && StringContainsQ[tailsDat["A3"]["topWide"]["range"], "> 27/256"]),
   "A1 bottom E2&E1 at S0: |lambda| <= e^{-10/3} < 1/4" -> (8 (Whi["S0"] - 200) == -10/3 && expLow[10/3, 2] > 4 && StringContainsQ[tailsDat["A1"]["bottom"]["range"], "< 1/4"]),
   "A1 bottom E4&E5 at S1: |lambda| <= e^{-2} < 1/4" -> (8 (Whi["S1"] - 201) == -2 && expLow[2, 2] > 4),
   "A1 bottom p8 at S2: |lambda| <= e^{-21/8} < 1/4" -> (8 (Whi["S2"] - 202) == -21/8 && expLow[21/8, 2] > 4),
   "A2 bottom E5&E6 at S3: |lambda| <= e^{-2} <= 7/50 (WIDE2)" -> (8 (Whi["S3"] - 203) == -2 && expLow[2, 6] >= 50/7 && StringContainsQ[tailsDat["A2"]["bottomWide2"]["range"], "<= 7/50"]),
   "A2 bottom p1 at S4: |lambda| <= e^{-15/4} <= 1/16 (bottomE6)" -> (8 (Whi["S4"] - 204) == -15/4 && expLow[15/4, 4] >= 16 && StringContainsQ[tailsDat["A2"]["bottomE6"]["range"], "<= 1/16"]),
   "A3 bottom E6&E7 at S5: |lambda| <= e^{-5/2} <= 1/12 (WIDE bottom)" -> (8 (Whi["S5"] - 206) == -5/2 && expLow[5/2, 10] >= 12 && StringContainsQ[tailsDat["A3"]["bottomWide"]["range"], "<= 1/12"]),
   "A4 bottom p7 at S6: |lambda| <= e^{-41/2} <= 1/64" -> (8 (Whi["S6"] - 210) == -41/2 && expLow[41/2, 2] >= 64 && StringContainsQ[tailsDat["A4"]["bottom"]["range"], "<= 1/64"])};
Do[Print["    ", rr0[[1]], ": ", rr0[[2]]], {rr0, rangeOK}];
chk["on every extension ray the model parameter stays in the range of the density bound of Lemma TAILS (all S in W*, all t >= 8)",
  allTrue[Values[rangeOK]] && Length[rangeOK] == 12];
ctrl["with the A2 bottom range |lambda| <= 1/8 (instead of WIDE2) the E5&E6 bottom ray at S3 = 203 - 1/4 is not covered (e^2 < 8)", expUp[2, 10] < 8];
ctrl["with the A3 bottom range |lambda| <= 1/64 (instead of WIDE) the E6&E7 bottom ray at S5 = 206 - 5/16 is not covered (e^{5/2} < 64)",
  expUp[5/2, 12] < 64];
(* the poles: Gamma(m h) (m = 1..4) at h = -j/m, Gamma(-(m+1) h) at h = j/(m+1) >= 0, 1/Gamma(-h) entire, H_{-1-h} at h = 0, 1, 2, .. *)
polesNeg = Union[Flatten[Table[-jj/mm, {mm, 1, 4}, {jj, 1, 8}]]];
resG4 = Residue[Gamma[4 Global`hh], {Global`hh, -1/4}];
Print["  largest negative pole of the Gamma(m h), m = 1..4: ", Max[polesNeg], ";  residue of Gamma(4h) there: ", resG4];
chk["no pole of G1..G4, H_{-1-h}, 1/z or of the entries of M lies in the open strip -1/4 < Re h < 0: the poles of Gamma(m h) in " <>
   "Re h < 0 are -j/m, the largest is -1/4 (Gamma(4h), a simple pole: residue -1/4); Gamma(-(m+1)h) and H_{-1-h} have their poles in " <>
   "Re h >= 0; P_J = (Z/3 u Z/4) minus 0 has no point there",
  Max[polesNeg] == -1/4 && resG4 === -1/4 && Select[Union[Table[jj/3, {jj, -6, 6}], Table[jj/4, {jj, -8, 8}]], -1/4 < # < 0 &] === {}];

section["E4. STEP 4: THE TELESCOPING IDENTITY Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b (symbolic, every row)"];
(* For each piece P and each of its ends at a crossing c on the line jl:  top end (jl = region of P): extension ray [ell_c, +oo);
   bottom end (jl = region of P - 1): ray (-oo, ell_c].  With TT, TB the tails of the piece's model form (relative to its own end
   slope), FP int_{ell_c}^{oo} e^{h ell} d ell = -ex/h and FP int_{-oo}^{ell_c} e^{h ell} d ell = ex/h (ex = e^{h ell_c}):
     top exit +(TT - sTop ex/h);  top entry -(TT - sTop ex/h);  bottom entry +(TB + sBot ex/h);  bottom exit -(TB + sBot ex/h)
   (split-b.wls checks these rules by exact integration).  N_P = V_P - (entry ray + exit ray), int_P = E_P + N_P, T_b = sum_P int_P;
   tau_c = TT[lower piece] + TB[upper piece]. *)
rayTerm[b_, pc_, c_, role_, slopeShift_, rootFun_] := Module[{crx = crsAssoc[{b, c}], rg = pc["region"], side, gm},
   gm = rootFun[b, c];
   side = Which[crx["line"] == rg, "top", crx["line"] == rg - 1, "bot", True, "INCONSISTENT"];
   Switch[{side, role},
    {"top", "exit"}, spTT[b, pc["index"], c] - formTop[rg, gm] spEx[b, c]/spH,
    {"top", "entry"}, -(spTT[b, pc["index"], c] - formTop[rg, gm] spEx[b, c]/spH),
    {"bot", "entry"}, spTB[b, pc["index"], c] + (formBottom[rg, gm] + slopeShift) spEx[b, c]/spH,
    {"bot", "exit"}, -(spTB[b, pc["index"], c] + (formBottom[rg, gm] + slopeShift) spEx[b, c]/spH),
    _, Indeterminate]];
raysOf[b_, pc_, shiftAt_, rootFun_] := (If[IntegerQ[pc["entry"]], rayTerm[b, pc, pc["entry"], "entry", If[shiftAt === pc["entry"], 1/30, 0], rootFun], 0] +
    If[IntegerQ[pc["exit"]], rayTerm[b, pc, pc["exit"], "exit", If[shiftAt === pc["exit"], 1/30, 0], rootFun], 0]);
tauOf[b_, crx_] := spTT[b, crx["plow"], crx["c"]] + spTB[b, crx["pup"], crx["c"]];
unitSym[b_, pc_] := If[pc["region"] == 0,
   If[pc["kind"] === "startC" && evOf[b, pc["events"][[1]]]["cornerRaw"] === "C-", spKapC (spX3 + 2 Pi I - 2 spHH + spRhoM), spKapC (spX3 - 2 spHH + spRhoP)],
   spG[regionCorner[pc["region"]]] spKap[regionCorner[pc["region"]]]];
rootStored[b_, c_] := crsAssoc[{b, c}]["root"];
telescopeGen[b_, vpFun_, rootFun_, dropC_, flipC_, shiftC_] := Module[{pcs = strs[b]["pieces"], crb = Select[crs, #["b"] === b &], Tb, Rem, rhs},
   Tb = Total[(spEP[b, #["index"]] + vpFun[b, #] unitSym[b, #] - raysOf[b, #, shiftC, rootFun]) & /@ pcs];
   Rem = Tb - MJsym[bookRows[b]];
   rhs = Total[spEP[b, #["index"]] & /@ pcs] -
     Total[(If[#["c"] === flipC, -1, 1] #["dir"] tauOf[b, #]) & /@ Select[crb, #["c"] =!= dropC &]] + rJsym[bookRows[b]];
   Expand[Rem - rhs]];
telescope[b_, dropC_: None, flipC_: None, shiftC_: None] := telescopeGen[b, VPof, rootStored, dropC, flipC, shiftC];
resid = AssociationMap[telescope, labels];
Print["  residuals Rem_b - (sum E_P - sum eps tau + r^J_b): ", Values[resid]];
chk["for every row b the identity Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b holds symbolically (Steps 2-4 chained: " <>
   "820 pieces, their rays, 811 crossings, the slopes, V_b = M J + r^J)", allTrue[(# === 0) & /@ Values[resid]] && Length[resid] == 9];
ctrl["a missing crossing (T[1] crossing 7, on S6, left out of the sum over sigma) breaks the identity", telescope["1", 7] =!= 0];
ctrl["one crossing with the wrong sign eps (T[2'] crossing 20) breaks the identity", telescope["2'", None, 20] =!= 0];
ctrl["a wrong slope at one crossing (the bottom slope of the upper form at T[4] crossing 30 shifted by 1/30) breaks the identity",
  Module[{r0 = telescope["4", None, None, 30]}, Print["    residual: ", r0]; r0 =!= 0]];
ctrl["a wrong event value (T[3] piece 7 + q^2) breaks the identity",
  Block[{VPof = Function[{bx, pc}, Total[(rec[bx][[#]]["value"]) & /@ pc["events"]] + If[bx === "3" && pc["index"] == 7, qS^2, 0]]},
   telescope["3"] =!= 0]];
lastEvOfPiece[b_, c_] := Last[strs[b]["pieces"][[c]]["events"]];
rootChain[chn_] := Function[{bx, c}, chn[bx][[lastEvOfPiece[bx, c]]]["rootAfter"]];
residWrongA4 = Table[telescopeGen[b, chainVP[wrongChainA4], rootChain[wrongChainA4], None, None, None], {b, labels}];
ctrl["a wrong A4 relabelling (period 4), run along the strings with its own roots at the crossings, breaks the identity (rows with a " <>
   "non-zero residual: " <> ToString[Count[residWrongA4, xx_ /; xx =!= 0]] <> ")", Count[residWrongA4, xx_ /; xx =!= 0] > 0];
residRightChain = Table[telescopeGen[b, chainVP[chain], rootChain[chain], None, None, None], {b, labels}];
chk["with the rules' own roots at the crossings (the chained run) the identity holds for every row (residual 0)",
  allTrue[(# === 0) & /@ residRightChain]];

section["E5. STEP 4: NO UNPAIRED BOUNDARY TERM"];
chk["the first piece of every string is its start piece (model path from the model critical value), the last piece its final pass to " <>
   "Re ell = +oo (no extension ray), all other piece ends are crossings",
  allTrue[Table[{MemberQ[{"startC", "startOut", "startIn"}, strs[b]["pieces"][[1]]["kind"]], strs[b]["pieces"][[-1]]["kind"] === "final pass",
     Count[Flatten[{#["entry"], #["exit"]} & /@ strs[b]["pieces"]], "start"] == 1,
     Count[Flatten[{#["entry"], #["exit"]} & /@ strs[b]["pieces"]], "infinity"] == 1}, {b, labels}]]];
chk["the 9 starts are at C+ (1), p7 (2, inward), p1 (2'), E6&E7 (3, inward), p8 (3'), E5&E6 (4), E2&E1 (4'), E4&E5 (5), C- (6): the true " <>
   "critical value of an arm corner corresponds exactly to lambda*_p (LR8D4 Lemma D3 (a)); at C the critical-point shift is part of E_P",
  (#[[2]]["cornerRaw"] & /@ startEvs) === {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"} &&
   (#[[2]]["dir"] & /@ startEvs) === {1, -1, 1, -1, 1, 1, 1, 1, 1}];

(* ============================================================================================================================== *)
section["F. DATA FILE"];
crossOut = Table[<|"string" -> crx["b"], "crossing" -> crx["c"], "line" -> lineOf[crx["line"]], "eps" -> crx["dir"], "root" -> crx["root"],
    "Y" -> crx["Y"], "sSigma" -> crx["slope"], "lowerPiece" -> crx["plow"], "upperPiece" -> crx["pup"], "regions" -> {crx["rlow"], crx["rup"]},
    "rTopLower" -> rTopOf[crx["line"]], "rBotUpper" -> rBotOf[crx["line"]],
    "tau" -> "top tail of the " <> regionCorner[crx["line"]] <> " model (order " <> ToString[rTopOf[crx["line"]], InputForm] <>
      ") + bottom tail of the " <> regionCorner[crx["line"] + 1] <> " model (order " <> ToString[rBotOf[crx["line"]], InputForm] <> ")"|>, {crx, crs}];
scriptSha = <|"split-lib.wl" -> sha[FileNameJoin[{here, "split-lib.wl"}]], "split-a.wls" -> sha[FileNameJoin[{here, "split-a.wls"}]]|>;
mkOut[status_] := <|"status" -> status,
   "note" -> "agent w5-split (E8 workflow lr8d5, stage D part 2, task D4), 18 Oct 2026: Steps 2-4 of the exact splitting (the E8 lem:E6Isplit = " <>
     "lem:E7Isplit).  For t >= 8, S in W* and -1/4 < Re h < 0: Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b for every row b " <>
     "(REPORT.txt).  pieces: V_P (Laurent polynomial in q) in the unit given, rest slopes s_p; crossings: eps, root, s_sigma, the two pieces, " <>
     "the Puiseux orders of the two tails.  The band [203 + 1/2, 204 + 1/2] is not a region: in B_p1 the quintic arm is a rest arm with the " <>
     "constant slope s_band, so the band enters only E_P (through the rest) and adds no crossing term.",
   "tD" -> 8, "Wstar" -> WstarTab, "band" -> <|"levels" -> {bandSa, bandSb}, "certified" -> bandCert, "region" -> 5,
     "restSlopeP1" -> "s_p1(gamma) = gamma_3/30 + s_band(gamma), s_band = (c3 + c4 + c5)/3, constant on (203, 206)", "crossingLines" -> "S0 .. S6 only"|>,
   "inputs" -> Association[Table[inputRecordName[ky] -> inputTable[ky][[2]], {ky, Keys[inputTable]}]],
   "scripts" -> scriptSha,
   "pieces" -> Flatten[VPtab, 1], "crossings" -> crossOut,
   "strip" -> <|"tauAbsolutelyConvergent" -> {-minBot, minTop}, "splitting" -> {-1/4, 0}|>,
   "rowsFromPieces" -> AssociationMap[rowFromPieces, labels], "rowColumns" -> Join[colsP, {"c+", "c-", "W", "R"}],
   "uTurnFormula" -> "V_P = -<gamma, beta> q^{2k} K^in_p, root after = s_beta(root before), beta = startRoot(p, k, inward) (54 U-turns)",
   "residuals" -> resid|>;
If[! argNoWrite,
  Module[{fo = FileNameJoin[{here, "data", "split.m"}], out, ok},
   out = mkOut[If[allPassedSoFar[], "CERTIFIED (split-a ALL CHECKS PASSED)", "FAILED (split-a: some check or control failed before the write)"]];
   Global`pkgExport[fo, out, "Package"]; Print["  wrote data/split.m with status ", out["status"]];
   ok = chk["data/split.m re-read equals what was written", Global`pkgGet[fo] === out];
   If[! ok, Global`pkgExport[fo, mkOut["FAILED (split-a: the re-read check failed)"], "Package"]]]];

summaryExit[];
