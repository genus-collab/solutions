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
(* m6B-exact.wls -- workflow 6 (E8 Iritani form, the main theorem), agent m6-B: THE MATRIX B FOR E8 (the E8 analogue of prop:E6IB and of
   prop:E7IB with eq:E7IBentries, eq:E7IBfact, eq:E7IdetB).  EXACT CHECKS; the only numerics are none (the numerical confirmations are in
   m6B-num.wls).
   B is the 9 x 9 matrix with rows the nine Part B rays m (mu = e^{i pi m/30} e^u on C_30), in the order {0, 8, 10, 17, 18, 26, 35, 49, 51}
   (e8lg-rays.m "chosen" = the rows of R in O2), and columns the sector basis (1, -1, [4], [3], [6], [5], [5'], [10], [10']) of H(X),
   X = [C^2/2I]:  B_{m,0} = Pi_m(0)/z,  B_{m,c} = d Pi_m/d tau_c (0),  tau = M x.
   Arithmetic: Q(zeta_120), w = e^{2 pi i/120}, reduced modulo Phi_120(w) (the "cyclotomic" entry of the group data).  Hand tables use the
   symbol SQ5 for sqrt5 (reduced modulo SQ5^2 - 5), or the group data's sqrt5 = -1 + 2 w^8 + 2 w^12 - 2 w^28.  Formal Gamma symbols
   GG[a, d] = Gamma(a + d hb), 0 <= a < 1, after the exact shifts Gamma(x + 1) = x Gamma(x); an argument not of the form c + d hb with
   rational c, d is REFUSED (reported, never dropped).  q = e^{i pi hb} is a separate symbol (identities hold as identities in (hb, q, z)).
   S0  inputs bound by sha256 (checked here, with a control); the group data (Phi_120, sqrt5, sector basis, ages: all ages 1, self-inverse
       classes, V = 2, M M^-1 = 1); Part B's ray order = the rows of R (O2 e8-s215.m, consumer checks) = d12's ray order; Part B's recipe in
       the code of e8lg-rays.wls and eklg-k2.wls (text).
   S1  u(xi), du/dx from the orbit data; L_W = Lx M^-1; C_30 is a component of the curve at tau = 0; the insertions iota_c = d Lambda/d tau_c
       on C_30 recomputed from the curve (curveE8-op.m Pe, e8-prep.m D1, L_W) as exact quotients: Laurent polynomials a_c (mu^n + mu^-n),
       n = 30 (1 - 2 f1(c)), 2 a_c = class size; = e8lg-ins.m = Part B's iotaB; none vanishes; the special points of C_30 exactly.
   S2  the read-off vectors w^[m] = (-1)^m iota(e^{i pi m/30}) = |C_c| cos(2 pi m f1(c)) for all sixty m; the clean read-offs; the constant
       matrix Xi (rows (1, -w^[m])) against the hand table in Z[phi]; the hand computation of det Xi = -2^13 3^7 5^6 step by step (the cosine
       form, the parity change of basis T, the even and odd blocks); D_k = 1/60, det(D_k Xi) = -1/36000; det D_q = q^214; Xi^-1.
   S3  the closed forms as identities in h: Part B's Beta-integral recipe = the entrywise closed forms = the factorised form
       B = Gamma(-h)^-1 D_q D_k Xi G in all 81 entries; Euler's Beta integral (Integrate).
   S4  det B in closed form, exactly (multilinearity on the recipe's own row/column structure; the determinant of the canonical recipe matrix).
   S5  holomorphy data and the zero set of det B in {Re h < 0} (data for the hand argument).
   OUT data/B.m (fail-closed: data/B.FAILED.m unless ALL CHECKS PASSED; stale outputs deleted at the start).
   Controls count as detected only through a CERTIFIED nonzero: an exact nonzero element (strings, integers, Q(zeta_120)), or a difference
   that is ONE Gamma monomial times an exact nonzero element of Q(zeta_120)(hb, q) with z = 2/hb (a nonzero function: Gamma has no zeros,
   hb and e^{i pi hb} are algebraically independent), or two single-monomial expressions with DIFFERENT orders at an exact point h0 (Gamma has
   simple poles exactly at the nonpositive integers and no zeros).  Reducer refusals are counted separately and never count as detection.
   PASS lines = checks + controls; the summary gives both.  Arguments: [project root] (default [PROJECT]).  Exit 1 on
   failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; nRef = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = (d === True)}, nCtrl++; If[d === "REFUSED", nRef++]; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[Which[ok, "PASS  CONTROL detected (certified): ", d === "REFUSED", "FAIL  CONTROL NOT detected (reducer REFUSED): ",
     True, "FAIL  CONTROL NOT detected (" <> ToString[d] <> "): "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
scriptPath = First[$ScriptCommandLine];
spDir = Module[{d = DirectoryName[scriptPath]}, If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]];
args = Rest[$ScriptCommandLine];
PJ = If[Length[args] >= 1 && StringQ[args[[1]]] && StringLength[args[[1]]] > 0, args[[1]], Global`pkgVProj];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
outOK = dataDir <> "/B.m"; outFail = dataDir <> "/B.FAILED.m";
Print["m6B-exact.wls   ", DateString[], "   ", $Version];
Print["  script ", scriptPath, "   sha256 ", sha[scriptPath]];
Print["  project root (read only) ", PJ];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  deleted stale output ", f]], {f, {outOK, outFail}}];

(* ============================== S0 ============================== *)
section["S0  INPUTS (read only), bound by sha256 and checked here"];
inputs = {
   {"group data", "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"orbit data", "/scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   {"insertions", "/scripts/data/e8/e8lg-ins.m", "6ca0ff86a14d46743efb125bb191b7b6478d14fd4fb00a03cb2c147f7db061a1"},
   {"Taylor data", "/scripts/data/e8/e8-prep.m", "9cad2e38d74930de6fb8f613c01bdd96abeac48d9570ea429d3a04ec4bb76429"},
   {"curve at tau = 0", "/scripts/data/e8/curveE8-op.m", "e2a7413da3863472a890e6ae7506c9294edd2da6f81347989f6943fd57f94f93"},
   {"Part B data", "/work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   {"Part B script", "/work/eki/e8lg-rays.wls", "cab5ae097d3ab6a8b164620f71361c42dc080e02e37e319c54bfad65f9cf2911"},
   {"Part B tail", "/work/eki/e8rays-tail3.wl", "eb216bfe7101a2f0fb1dc72d68580cb90302d6df119f52208d82b626f90390c8"},
   {"Part K script", "/work/eki/eklg-k2.wls", "fe021b9cc1b4c86afac189a252c86deeed06cc0c35780a3e0aaef315d13873b2"},
   {"O2 R_E8", "/work/route2e8/o2/s215/data/e8-s215.m", "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"},
   {"LR8D4 d12", "/work/route2e8/lr8d4/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   {"LR8 p1 REPORT", "/work/route2e8/lr8/p1/REPORT.txt", "80328faeea59476ef7dbe99071a3a5c05086938224bb25e44d4786a28ecb619c"},
   {"LR8D4 d12 REPORT", "/work/route2e8/lr8d4/d12/REPORT.txt", "2bed714e5480dbf53ff8df91ff70c7d1f73f1ca51b0241d70b02991cb092e787"}};
inputHash = Association[];
Do[Module[{f = PJ <> e[[2]], hs}, hs = If[Global`pkgFileExistsQ[f], sha[f], "MISSING"]; inputHash[e[[2]]] = hs;
    chk["input " <> e[[1]] <> " (" <> e[[2]] <> ") has the sha256 of record " <> StringTake[e[[3]], 16] <> "...", hs === e[[3]]]], {e, inputs}];
ctrl["a wrong binding is detected: e8lg-ins.m does not carry the sha256 of record of e8-prep.m (exact string inequality)",
  inputHash["/scripts/data/e8/e8lg-ins.m"] =!= inputs[[4, 3]]];
gd = Global`pkgGet[PJ <> "/scripts/data/e8/e8-group-data.m"];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, Mmat, Minv, LWgd, Lxgd, cfptgd, cyc, wch, fieldGens, etaJK} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "Mmat", "Minv", "LW", "Lx", "cfpt", "cyclotomic", "wch",
    "fieldGens", "etaJK"} /. gd;
red[e_List] := red /@ e;
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
rs5[e_List] := rs5 /@ e;
rs5[e_] := PolynomialRemainder[Expand[e], SQ5^2 - 5, SQ5];
chk["the cyclotomic polynomial of the group data is Phi_120(w) (degree 32)", Expand[cyc - Cyclotomic[120, w]] === 0 && Exponent[cyc, w] == 32];
sq5w = red["sqrt5" /. fieldGens]; phiw = red["phi" /. fieldGens];
chk["sqrt5 = -1 + 2 w^8 + 2 w^12 - 2 w^28 (group data): its square is 5, it equals 1 + 4 cos(2 pi/5) = 1 + 2 (w^24 + w^96) (the positive root), and phi = (1 + sqrt5)/2",
  red[sq5w^2] === 5 && red[sq5w - 1 - 2 w^24 - 2 w^96] === 0 && red[2 phiw - 1 - sq5w] === 0];
ctrl["the negative root is excluded: -sqrt5 - 1 - 2 (w^24 + w^96) is an exact nonzero element of Q(zeta_120)", red[-sq5w - 1 - 2 w^24 - 2 w^96] =!= 0];
toW[e_] := red[e /. SQ5 -> sq5w];
toN5[e_] := e /. SQ5 -> Sqrt[5];
chk["the sector basis is (1, -1, [4], [3], [6], [5], [5'], [10], [10']) (group data classNames)",
  classNames === {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"}];
f1 = ages[[2 ;; 9, 1]]; f2 = ages[[2 ;; 9, 2]];
Print["  age fractions (f1, f2): ", Transpose[{f1, f2}]];
chk["age fractions (1/2,1/2), (1/4,3/4), (1/3,2/3), (1/6,5/6), (1/5,4/5), (2/5,3/5), (1/10,9/10), (3/10,7/10): f1 + f2 = 1 and 0 < f1 <= f2 < 1 in all eight twisted sectors (every twisted sector has age 1: rmk:E6Ihomog applies)",
  Transpose[{f1, f2}] === {{1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/6, 5/6}, {1/5, 4/5}, {2/5, 3/5}, {1/10, 9/10}, {3/10, 7/10}} &&
   f1 + f2 === ConstantArray[1, 8] && AllTrue[Range[8], 0 < f1[[#]] <= f2[[#]] < 1 &]];
chk["centraliser orders (120,120,4,6,6,10,10,10,10) and class sizes 120/|C(g)| = (1,1,30,20,20,12,12,12,12); every class is self-inverse (invClass = identity, so eta_X is diagonal)",
  centOrd === {120, 120, 4, 6, 6, 10, 10, 10, 10} && clSize === 120/centOrd && invClass === Range[9]];
chk["eta_X = diag(1/|C(g)|) (etaJK; eta(1_0,1_0) = 1/120 at nu = 1)", etaJK === DiagonalMatrix[1/centOrd]];
chk["irreps (1, 2, 2', 3, 3', 4, 4', 5, 6) of dimensions (1, 2, 2, 3, 3, 4, 4, 5, 6)", irrNames === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && dims === {1, 2, 2, 3, 3, 4, 4, 5, 6}];
twoCos[af_] := w^Mod[120 af, 120] + w^Mod[-120 af, 120];
chk["V = 2 is the natural representation: chi_2(g_c) = w^(120 f1) + w^(-120 f1) = 2 cos 2 pi f1(c) exactly at all nine classes (the eigenvalues of g_c on V are e^(+-2 pi i f1(c)))",
  red[chi[[2]] - (twoCos /@ ages[[All, 1]])] === ConstantArray[0, 9]];
ctrl["the Galois conjugate 2' is not: chi_2'([5]) - 2 cos(2 pi/5) is an exact nonzero element", red[chi[[3, 6]] - twoCos[1/5]] =!= 0];
chk["M M^-1 = 1 exactly (the dictionary tau = M x of the group data)", red[Mmat . Minv] === IdentityMatrix[8]];
rays = {0, 8, 10, 17, 18, 26, 35, 49, 51};
rd = Global`pkgGet[PJ <> "/work/eki/data/e8lg-rays.m"];
{rdChosen, rdClean, rdSpecial, rdIota, rdRecipe, rdNote} = {"chosen", "clean", "special", "iotaB", "recipe", "note"} /. rd;
chk["the nine rays in the order {0,8,10,17,18,26,35,49,51} are Part B's chosen rays (e8lg-rays.m)", rays === rdChosen];
s215 = Association[Global`pkgGet[PJ <> "/work/route2e8/o2/s215/data/e8-s215.m"]];
chk["O2 consumer checks on e8-s215.m: verdict result ALL CHECKS PASSED, script sha256 999da24d..., the orb sha256 b76d0fc5... recorded in it, no e8-s215.FAILED.m beside it",
  s215["verdict"]["result"] === "ALL CHECKS PASSED" && s215["script"]["sha256"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034" &&
   StringContainsQ[ToString[s215["orb"]], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"] &&
   ! Global`pkgFileExistsQ[PJ <> "/work/route2e8/o2/s215/data/e8-s215.FAILED.m"]];
chk["the rows of R in O2 (e8-s215.m rows) are the nine rays in the same order", s215["rows"] === rays];
d12 = Global`pkgGet[PJ <> "/work/route2e8/lr8d4/d12/data/d12.m"];
chk["the ray order of LR8D4/d12 (rows of R and of A^-1) is the same: {30, m}, m in the order above", d12["rayOrder"] === ({30, #} & /@ rays)];
txtR = Global`pkgImport[PJ <> "/work/eki/e8lg-rays.wls", "Text"]; txtK = Global`pkgImport[PJ <> "/work/eki/eklg-k2.wls", "Text"];
gfDef = "Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);";
chk["Part B's recipe in its code (e8lg-rays.wls): Gf[s, b] = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)), Pi_m(0) = e^{i pi h m} Gf(-h, 0)/30, d_c Pi_m(0) = h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} Gf(1-h, n/30)/30, row = {Pi(0)/z, the eight derivatives}",
  StringContainsQ[txtR, gfDef] && StringContainsQ[txtR, "P0cf[m_, h_] := Exp[I Pi h m] Gf[-h, 0]/30;"] &&
   StringContainsQ[txtR, "dPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/30] Gf[1 - h, t[[1]]/30], {t, iotaB[[c]]}]/30;"] &&
   StringContainsQ[txtR, "Brow[m_, h_, z_] := N[Join[{P0cf[m, h]/z}, Table[dPi[m, c, h], {c, 8}]], 40];"]];
chk["Part K's B (eklg-k2.wls, E8 branch: rows {30, m, iotaB} for the chosen m) uses the same recipe with k = 30",
  StringContainsQ[txtK, gfDef] && StringContainsQ[txtK, "8, Module[{rd = Get[dataDir <> \"/e8lg-rays.m\"]}, Table[{30, m, \"iotaB\" /. rd}, {m, \"chosen\" /. rd}]]"] &&
   StringContainsQ[txtK, "Brow[{k_, m_, ib_}, h_, z0_] := Join[{Exp[I Pi h m] Gf[-h, 0]/(k z0)}, Table[h Exp[I Pi (h - 1) m] Sum[toC[t[[2]]] Exp[I Pi t[[1]] m/k] Gf[1 - h, t[[1]]/k], {t, ib[[c]]}]/k, {c, nsec}]];"]];
chk["Part B's paths and branch in its code (e8lg-rays.wls): clean rays along the real axis, special rays along (-oo, -1/25] + the upper half-circle |u| = 1/25 (phi from pi to 0) + [1/25, oo); integrand e^{i pi h m} exp(h Log((-1)^m Lambda)) (written as log 2cosh(30u) + Log((-1)^m Lambda/(2 cosh 30u)))",
  StringContainsQ[txtR, "rDet = 1/25;"] && StringContainsQ[txtR, "PiRay[m_, cf_, h_, side_: 1] := Module[{f = integrand[m, cf, h]}, If[! special[[m + 1]],"] &&
   StringContainsQ[txtR, "NIntegrate[f[x], {x, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]],"] &&
   StringContainsQ[txtR, "NIntegrate[f[rDet Exp[I side ph]] I side rDet Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]"] &&
   StringContainsQ[txtR, "Exp[I Pi h m] Exp[h (lgB[u1] + Log[(-1)^m L/(2 Cosh[30 u1])])]"]];
Print["  e8lg-rays.m recipe: ", rdRecipe];

(* ============================== S1 ============================== *)
section["S1  u(xi), du/dx and L_W from the orbit data; the insertions on C_30 recomputed from the curve"];
od = Global`pkgGet[PJ <> "/scripts/data/e8/e8-orbits.m"];
{CNT, ACC, cfptOr, LWor} = {"CNT", "ACC", "cfpt", "LW"} /. od;
uXi = red[Table[Sum[CNT[[i, p + 1]] w^p, {p, 0, 119}], {i, 8}]];
LxCalc[sg_] := red[Table[Sum[ACC[[i, p + 1, l]] w^Mod[sg p, 120], {p, 0, 119}], {i, 8}, {l, 8}]];
Lx1 = LxCalc[1];
Print["  u(xi) = ", uXi];
chk["u(xi) = sum_p CNT w^p = (1, 3, 0, 3, -3, 3, -2, -2) = cfpt of the group and orbit data (eq:E8cfpt)", uXi === {1, 3, 0, 3, -3, 3, -2, -2} && uXi === cfptgd && uXi === cfptOr];
chk["du/dx at xi = sum_p w^p ACC = Lx of the group data, exactly", Lx1 === red[Lxgd]];
chk["L_W = du/dtau at xi = Lx M^-1 is the integer matrix of the group and orbit data, det L_W = 1", red[Lx1 . Minv] === LWgd && LWgd === LWor && Det[LWgd] === 1 && AllTrue[Flatten[LWgd], IntegerQ]];
ctrl["at the point -xi (phases w^-p) the linear parts Lx M^-1 differ from L_W by an exact nonzero matrix", red[LxCalc[-1] . Minv - LWgd] =!= ConstantArray[0, {8, 8}]];
cd0 = Global`pkgGet[PJ <> "/scripts/data/e8/curveE8-op.m"]; {Pe, dPe, dPeVars} = {"Pe", "dPe", "dPeVars"} /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];
chk["the curve at tau = 0 (curveE8-op.m, Lambda = -lambda): degree 9 in Lambda and 240 in mu", Exponent[P0L, Lam] == 9 && Exponent[P0L, mu] == 240];
prep = Global`pkgGet[PJ <> "/scripts/data/e8/e8-prep.m"]; D1 = "D1" /. prep; Clear[prep];
chk["the Taylor data D1 = {i, d_{u_i} P at u(xi)} for i in {1,2,4,5,6,7,8} (d/du_3 = -d/dLambda), of degree <= 8 in Lambda",
  D1[[All, 1]] === {1, 2, 4, 5, 6, 7, 8} && AllTrue[D1[[All, 2]], Exponent[#, Lam] <= 8 &]];
chk["the two data files agree on d_u P: D1_i = sum_e (-Lambda)^e dPe[[i, e+1]] (curveE8-op.m) for all seven i",
  dPeVars === D1[[All, 1]] && And @@ Table[Expand[D1[[k, 2]] - Sum[(-Lam)^(e - 1) dPe[[k, e]], {e, Length[dPe[[k]]]}]] === 0, {k, 7}]];
onC[F_, k_] := Module[{cl = CoefficientList[F, Lam]}, Expand[Sum[cl[[e + 1]] mu^(k (9 - e)) (mu^(2 k) + 1)^e, {e, 0, Length[cl] - 1}]]];
chk["C_30 : Lambda = mu^30 + mu^-30 is a component of the curve at tau = 0: mu^270 P(mu, mu^30 + mu^-30; u(xi)) = 0 exactly", onC[P0L, 30] === 0];
ctrl["with the notebook sign lambda = +Lambda the same sheet is not a component (exact nonzero remainder)", onC[Expand[Sum[Lam^(e - 1) Pe[[e]], {e, Length[Pe]}]], 30] =!= 0];
dPL30 = onC[D[P0L, Lam], 30];
chk["d P/d Lambda restricted to C_30 is not identically zero", dPL30 =!= 0];
D1on = Association[Table[t[[1]] -> onC[t[[2]], 30], {t, D1}]];
insFor[LWm_] := Table[Module[{Nc, qr}, Nc = Expand[Sum[LWm[[i, c]] D1on[i], {i, {1, 2, 4, 5, 6, 7, 8}}] - LWm[[3, c]] dPL30];
     qr = PolynomialQuotientRemainder[Expand[-mu^60 Nc], dPL30, mu]; {Expand[qr[[1]]/mu^60], Expand[qr[[2]]] === 0}], {c, 8}];
insRes = insFor[LWgd];
iota = insRes[[All, 1]];
toList[e_] := Module[{x = Expand[e mu^60]}, Select[Table[{n, Coefficient[x, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]];
iotaL = toList /@ iota;
secN = classNames[[2 ;; 9]];
Do[Print["  iota_", secN[[c]], " on C_30 = ", iota[[c]]], {c, 8}];
chk["each insertion iota_c = -(d_{tau_c} P)/(d_Lambda P) on C_30 (d_{tau_c} = sum_i (L_W)_{ic} d_{u_i}, d_{u_3} = -d_Lambda) is an exact quotient: the remainder vanishes in all eight sectors, so iota_c is a Laurent polynomial",
  And @@ insRes[[All, 2]]];
chk["iota_[-1] = 1, and for the seven other sectors iota_c = a_c (mu^n_c + mu^-n_c) exactly (two monomials, equal coefficients), with n_c = 30 (1 - 2 f1(c)) = (15, 10, 20, 18, 6, 24, 12)",
  iota[[1]] === 1 && And @@ Table[iotaL[[c]] === {{-30 (1 - 2 f1[[c]]), iotaL[[c, 1, 2]]}, {30 (1 - 2 f1[[c]]), iotaL[[c, 1, 2]]}}, {c, 2, 8}]];
aC = Table[iotaL[[c, 1, 2]], {c, 2, 8}];
chk["the coefficients are a_c = (15, 10, 10, 6, 6, 6, 6) = |class c|/2 for c = [4], [3], [6], [5], [5'], [10], [10'] (lem:E8ins), and iota_[-1] = 1 = |class [-1]|",
  aC === {15, 10, 10, 6, 6, 6, 6} && aC === clSize[[3 ;; 9]]/2 && clSize[[2]] === 1];
chk["every monomial mu^n of every insertion has |n| = 30 (1 - 2 f1(c)) (also n = 0 for [-1], f1 = 1/2)",
  And @@ Table[Union[Abs[iotaL[[c, All, 1]]]] === {30 (1 - 2 f1[[c]])}, {c, 8}]];
insData = "insertions" /. Global`pkgGet[PJ <> "/scripts/data/e8/e8lg-ins.m"]; c30e = First[Select[insData, #[[1]] === "C30" &]];
chk["the recomputed insertions equal those of e8lg-ins.m on C_30 (lem:E8ins, eq:E8insertions) as Laurent polynomials",
  c30e[[2]] === 30 && Expand[c30e[[4]] /. c30e[[3]] -> mu] === Expand[mu^30 + mu^-30] && Expand[(c30e[[6]] /. c30e[[3]] -> mu) - iota] === ConstantArray[0, 8]];
chk["the recomputed insertions equal Part B's iotaB (e8lg-rays.m) as lists {n, a}", iotaL === rdIota];
chk["zero pattern: NO insertion vanishes identically on C_30 (all eight sectors are reached by every ray of C_30)", AllTrue[iotaL, Length[#] > 0 &]];
ctrl["wrong sector: with the L_W columns of [5] and [5'] exchanged the insertions differ from Part B's iotaB (exact)",
  Module[{r2 = insFor[LWgd[[All, {1, 2, 3, 4, 6, 5, 7, 8}]]]}, (toList /@ r2[[All, 1]]) =!= rdIota]];
valAt[poly_, j_] := Module[{cl = CoefficientList[poly, mu]}, red[Sum[cl[[k + 1]] w^Mod[j k, 120], {k, 0, Length[cl] - 1}]]];
specialExact = Table[valAt[dPL30, 2 m] === 0, {m, 0, 59}];
Print["  exact special points of C_30 (d_Lambda P = 0 at mu = e^{i pi m/30}): m = ", Flatten[Position[specialExact, True]] - 1];
chk["the critical points mu = e^{i pi m/30} of C_30 at which d_Lambda P vanishes (collisions with another sheet or a vertical line) are exactly Part B's special list; the other sixteen are Part B's clean rays (odd m)",
  specialExact === rdSpecial && Sort[Flatten[Position[specialExact, False]] - 1] === rdClean && AllTrue[rdClean, OddQ]];
chk["of the nine rays, seven are special (detoured: 0, 8, 10, 18, 26, 35, 51) and two clean (17, 49)",
  Select[rays, specialExact[[# + 1]] &] === {0, 8, 10, 18, 26, 35, 51} && Select[rays, ! specialExact[[# + 1]] &] === {17, 49}];

(* ============================== S2 ============================== *)
section["S2  the read-off vectors w^[m] = (-1)^m iota(e^{i pi m/30}) and the constant matrix Xi"];
wRead[m_] := red[Table[(-1)^m Sum[t[[2]] w^Mod[2 t[[1]] m, 120], {t, iotaL[[c]]}], {c, 8}]];
wHandW[m_] := red[Table[clSize[[c + 1]]/2 twoCos[m f1[[c]]], {c, 8}]];
chk["for all sixty critical points m = 0..59 of C_30: w^[m]_c = (-1)^m iota_c(e^{i pi m/30}) = |C_c| cos(2 pi m f1(c)), exactly in Q(zeta_120) (= (|C_c|/2) chi_V(g_c^m) by hand: g_c^m has the eigenvalues e^(+-2 pi i m f1(c)) on V)",
  And @@ Table[wRead[m] === wHandW[m], {m, 0, 59}]];
wchT = red[wch[[All, 2 ;; 9]]];
chk["read-offs at the clean points: w^[m] = w^(2) for m in {1,11,19,29,31,41,49,59} and w^(2') for m in {7,13,17,23,37,43,47,53} (lem:E8OP(a)); so ray 17 reads w^(2') and ray 49 reads w^(2)",
  AllTrue[{1, 11, 19, 29, 31, 41, 49, 59}, wRead[#] === wchT[[2]] &] && AllTrue[{7, 13, 17, 23, 37, 43, 47, 53}, wRead[#] === wchT[[3]] &]];
chk["at mu = 1 (ray 0) the read-off is w^(1) = (1, 30, 20, 20, 12, 12, 12, 12), the central character of the trivial representation (not used)", wRead[0] === wchT[[1]]];
ctrl["Galois: ray 17 does not read w^(2) (exact nonzero difference)", red[wRead[17] - wchT[[2]]] =!= ConstantArray[0, 8]];
XiCalc = Table[Join[{1}, -wRead[m]], {m, rays}];
XiHand = {
   {1, -1, -30, -20, -20, -12, -12, -12, -12},
   {1, -1, -30, 10, 10, 3 + 3 SQ5, 3 - 3 SQ5, 3 - 3 SQ5, 3 + 3 SQ5},
   {1, -1, 30, 10, 10, -12, -12, -12, -12},
   {1, 1, 0, 10, -10, 3 + 3 SQ5, 3 - 3 SQ5, -3 + 3 SQ5, -3 - 3 SQ5},
   {1, -1, 30, -20, -20, 3 + 3 SQ5, 3 - 3 SQ5, 3 - 3 SQ5, 3 + 3 SQ5},
   {1, -1, 30, 10, 10, 3 - 3 SQ5, 3 + 3 SQ5, 3 + 3 SQ5, 3 - 3 SQ5},
   {1, 1, 0, 10, -10, -12, -12, 12, 12},
   {1, 1, 0, 10, -10, 3 - 3 SQ5, 3 + 3 SQ5, -3 - 3 SQ5, -3 + 3 SQ5},
   {1, 1, 0, -20, 20, 3 - 3 SQ5, 3 + 3 SQ5, -3 - 3 SQ5, -3 + 3 SQ5}};
Print["  w^[m] (columns [-1],[4],[3],[6],[5],[5'],[10],[10']), with sqrt5:"];
Do[Print["    m = ", rays[[i]], ": ", toN5[-XiHand[[i, 2 ;; 9]]]], {i, 9}];
chk["Xi computed from the insertions (rows (1, -w^[m])) equals the hand table (entries in Z[phi]: 6 phi = 3 + 3 sqrt5, 6/phi = -3 + 3 sqrt5), exactly in Q(zeta_120)",
  XiCalc === toW[XiHand]];
chk["the hand table has entries in Z[phi]: every entry is an integer or one of 3 + 3 sqrt5 = 6 phi, 3 - 3 sqrt5 = -6/phi, -3 + 3 sqrt5 = 6/phi, -3 - 3 sqrt5 = -6 phi",
  AllTrue[Flatten[XiHand], IntegerQ[#] || MemberQ[{3 + 3 SQ5, 3 - 3 SQ5, -3 + 3 SQ5, -3 - 3 SQ5}, #] &]];
(* the hand computation of det Xi *)
Cmat = red[Table[If[c == 0, 1, twoCos[m f1[[c]]]/2], {m, rays}, {c, 0, 8}]];
chk["cosine form: Xi = C diag(1, -1, -30, -20, -20, -12, -12, -12, -12) with C_{m,c} = cos(2 pi m f1(c)) (C_{m,0} = 1), exactly; det of the diagonal = 2^13 3^5 5^3 = 248832000",
  red[XiCalc - Cmat . DiagonalMatrix[{1, -1, -30, -20, -20, -12, -12, -12, -12}]] === ConstantArray[0, {9, 9}] &&
   Det[DiagonalMatrix[{1, -1, -30, -20, -20, -12, -12, -12, -12}]] === 248832000 === 2^13 3^5 5^3];
chk["column relations on the nine rays: cos(pi m/3) = (-1)^m cos(2 pi m/3), cos(pi m/5) = (-1)^m cos(4 pi m/5), cos(3 pi m/5) = (-1)^m cos(2 pi m/5), i.e. C[6] = s C[3], C[10] = s C[5'], C[10'] = s C[5] with s = C[-1] = (-1)^m",
  red[Cmat[[All, 5]] - Cmat[[All, 2]] Cmat[[All, 4]]] === ConstantArray[0, 9] && red[Cmat[[All, 8]] - Cmat[[All, 2]] Cmat[[All, 7]]] === ConstantArray[0, 9] &&
   red[Cmat[[All, 9]] - Cmat[[All, 2]] Cmat[[All, 6]]] === ConstantArray[0, 9] && Cmat[[All, 2]] === (-1)^rays];
al = (SQ5 - 1)/4; be = -(SQ5 + 1)/4;
chk["alpha = cos(2 pi/5) = (sqrt5 - 1)/4 = (w^24 + w^96)/2 and beta = cos(4 pi/5) = -(sqrt5 + 1)/4 = (w^48 + w^72)/2; alpha + beta = -1/2, beta - alpha = -sqrt5/2",
  toW[al] === red[(w^24 + w^96)/2] && toW[be] === red[(w^48 + w^72)/2] && rs5[al + be] === -1/2 && rs5[be - al] === -SQ5/2];
sgnCol = (-1)^rays; c4Col = Cos[Pi rays/2]; tCol = Cos[2 Pi rays/3];
pCol = Table[Which[Mod[m, 5] == 0, 1, MemberQ[{1, 4}, Mod[m, 5]], al, True, be], {m, rays}];
pqCol = Table[Which[Mod[m, 5] == 0, 1, MemberQ[{1, 4}, Mod[m, 5]], be, True, al], {m, rays}];
CHand = Transpose[{ConstantArray[1, 9], sgnCol, c4Col, tCol, sgnCol tCol, pCol, pqCol, sgnCol pqCol, sgnCol pCol}];
Print["  C (columns 1, s, c4, t, st, p, p', sp', sp; alpha = cos 2pi/5, beta = cos 4pi/5):"];
Do[Print["    m = ", rays[[i]], ": ", CHand[[i]] /. {SQ5 -> Sqrt[5]}], {i, 9}];
chk["C in the hand notation (s = (-1)^m, c4 = cos(pi m/2), t = cos(2 pi m/3), p = cos(2 pi m/5), p' = cos(4 pi m/5)) equals the cosine matrix exactly", toW[CHand] === red[Cmat]];
Tm = ConstantArray[0, {9, 9}];
Do[Tm[[pr[[1]], pr[[1]]]] = 1/2; Tm[[pr[[2]], pr[[1]]]] = 1/2; Tm[[pr[[1]], pr[[2]]]] = 1/2; Tm[[pr[[2]], pr[[2]]]] = -1/2, {pr, {{1, 2}, {4, 5}, {6, 9}, {7, 8}}}];
Tm[[3, 3]] = 1;
Cp = rs5[CHand . Tm];
evR = {1, 2, 3, 5, 6}; odR = {4, 7, 8, 9}; evC = {1, 3, 4, 6, 7}; odC = {2, 5, 8, 9};
chk["the parity change of basis T ((1,s) -> (E,O) = ((1+s)/2, (1-s)/2), and likewise for (t, st), (p, sp), (p', sp')) has det T = (-1/2)^4 = 1/16; C' = C T is block diagonal: the even rays (0, 8, 10, 18, 26) vanish in the odd columns (O, tO, p'O, pO) and the odd rays (17, 35, 49, 51) in the even columns (E, c4, tE, pE, p'E)",
  Det[Tm] === 1/16 && Union[Flatten[Cp[[evR, odC]]]] === {0} && Union[Flatten[Cp[[odR, evC]]]] === {0}];
EvenHand = {{1, 1, 1, 1, 1}, {1, 1, -1/2, be, al}, {1, -1, -1/2, 1, 1}, {1, -1, 1, be, al}, {1, -1, -1/2, al, be}};
OddHand = {{1, -1/2, al, be}, {1, -1/2, 1, 1}, {1, -1/2, be, al}, {1, 1, be, al}};
chk["the even block (rays 0, 8, 10, 18, 26; columns E, c4, tE, pE, p'E) and the odd block (rays 17, 35, 49, 51; columns O, tO, p'O, pO) are the hand matrices",
  rs5[Cp[[evR, evC]] - EvenHand] === ConstantArray[0, {5, 5}] && rs5[Cp[[odR, odC]] - OddHand] === ConstantArray[0, {4, 4}]];
m3 = {{1, be, al}, {1, 1, 1}, {1, al, be}};
chk["even block by hand: R0 - R10 = (0, 2, 3/2, 0, 0), R18 - R8 = (0, -2, 3/2, 0, 0); the 2 x 2 minor on the columns c4, tE is 6, the Laplace sign is (-1)^(1+4+2+3) = +1, the complementary 3 x 3 minor (rows 8, 10, 26; columns E, pE, p'E) is (beta - alpha)(2 - (alpha + beta)) = -5 sqrt5/4; det = -15 sqrt5/2",
  EvenHand[[1]] - EvenHand[[3]] === {0, 2, 3/2, 0, 0} && rs5[EvenHand[[4]] - EvenHand[[2]]] === {0, -2, 3/2, 0, 0} && Det[{{2, 3/2}, {-2, 3/2}}] === 6 &&
   rs5[EvenHand[[{2, 3, 5}, {1, 4, 5}]] - m3] === ConstantArray[0, {3, 3}] && rs5[Det[m3] - (be - al) (2 - (al + be))] === 0 && rs5[Det[m3]] === -5 SQ5/4 &&
   rs5[Det[EvenHand]] === -15 SQ5/2 && rs5[6 Det[m3]] === -15 SQ5/2];
m3o = {{1, al, be}, {1, 1, 1}, {1, be, al}};
chk["odd block by hand: R51 - R49 = (0, 3/2, 0, 0); expanding along it (sign +1), the minor (rows 17, 35, 49; columns O, p'O, pO) is (alpha - beta)(2 - (alpha + beta)) = 5 sqrt5/4; det = 15 sqrt5/8",
  rs5[OddHand[[4]] - OddHand[[3]]] === {0, 3/2, 0, 0} && rs5[OddHand[[{1, 2, 3}, {1, 3, 4}]] - m3o] === ConstantArray[0, {3, 3}] && rs5[Det[m3o]] === 5 SQ5/4 &&
   rs5[Det[OddHand]] === 15 SQ5/8];
chk["the permutations to the block form have even signs (rows (1,2,3,5,6,4,7,8,9): 2 inversions; columns (1,3,4,6,7,2,5,8,9): 6 inversions), so det C' = det(even) det(odd) = -1125/16 = Det[C'] directly",
  Signature[{1, 2, 3, 5, 6, 4, 7, 8, 9}] === 1 && Signature[{1, 3, 4, 6, 7, 2, 5, 8, 9}] === 1 && rs5[(-15 SQ5/2) (15 SQ5/8)] === -1125/16 && rs5[Det[Cp]] === -1125/16];
dCv = rs5[Det[CHand]]; dXiH = rs5[Det[XiHand]];
chk["det C = det C'/det T = -1125, and det Xi = 248832000 (-1125) = -279936000000 = -2^13 3^7 5^6 (from the hand table over Q(sqrt5))",
  dCv === -1125 && dXiH === -279936000000 && dXiH === -2^13 3^7 5^6 && dXiH === 248832000 dCv];
dXiW = TimeConstrained[red[Det[XiCalc]], 200, $Aborted];
chk["det Xi = -2^13 3^7 5^6 also over Q(zeta_120) from the computed matrix", dXiW === -279936000000];
Dk = IdentityMatrix[9]/60;
chk["D_k = diag(1/(2k)) = (1/60) I (all nine rays on C_30, k = 30), det D_k = 60^-9, det(D_k Xi) = -2^13 3^7 5^6/60^9 = -1/36000",
  Det[Dk] === 60^-9 && Det[Dk] dXiH === -1/36000];
chk["det D_q = q^(sum of m) = q^214", Total[rays] === 214];
ctrl["a sign flipped in Xi: with Xi_{8,[5]} = 3 + 3 sqrt5 replaced by -(3 + 3 sqrt5) the determinant changes (exact nonzero difference in Q(sqrt5))",
  rs5[Det[ReplacePart[XiHand, {2, 6} -> -(3 + 3 SQ5)]] - dXiH] =!= 0];
ctrl["a wrong ray order: with the rows of the rays 8 and 10 exchanged det Xi changes sign (exact nonzero difference 2 det Xi)",
  rs5[Det[XiHand[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]]] - dXiH] =!= 0];
ratQ5[e_] := Module[{t = Together[e], n, d, dc}, n = Numerator[t]; d = Denominator[t]; dc = d /. SQ5 -> -SQ5; rs5[rs5[n dc]/rs5[d dc]]];
XiInvS = Map[ratQ5, Inverse[XiHand], {2}];
chk["Xi^-1 exactly: Xi Xi^-1 = Xi^-1 Xi = 1 (entries a + b sqrt5 with a, b rational, reduced modulo SQ5^2 - 5)",
  rs5[XiHand . XiInvS] === IdentityMatrix[9] && rs5[XiInvS . XiHand] === IdentityMatrix[9] && AllTrue[Flatten[XiInvS], PolynomialQ[#, SQ5] && Exponent[#, SQ5] <= 1 &]];
Print["  Xi^-1 (rows = sectors 1, -1, [4], [3], [6], [5], [5'], [10], [10']; columns = rays in the ray order):"];
Do[Print["    ", classNames[[j]], ": ", toN5[XiInvS[[j]]]], {j, 9}];

(* ============================== S3 ============================== *)
section["S3  the closed forms as identities in h (formal Gamma symbols)"];
betaInt = TimeConstrained[Integrate[x^(pp - 1) (1 + x)^(-pp - qq), {x, 0, Infinity}, Assumptions -> Re[pp] > 0 && Re[qq] > 0], 120, $Failed];
Print["  Integrate[x^(p-1) (1+x)^(-p-q), {x, 0, oo}] = ", InputForm[betaInt]];
chk["Euler's Beta integral int_0^oo x^(p-1) (1+x)^(-p-q) dx = Gamma(p) Gamma(q)/Gamma(p+q) for Re p, Re q > 0 (Mathematica Integrate); with x = e^{2 sigma} it gives G(s, b) = int_R (2 cosh sigma)^-s e^{b sigma} d sigma = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)), Re s > |Re b| (by hand)",
  betaInt =!= $Failed && FullSimplify[FunctionExpand[betaInt /. ConditionalExpression[e_, _] :> e] - Gamma[pp] Gamma[qq]/Gamma[pp + qq]] === 0];
gCan[x_] := Module[{xx = Expand[x], d, c, n, a}, d = Coefficient[xx, hb]; c = Expand[xx - d hb];
   If[! FreeQ[c, hb] || ! (IntegerQ[c] || Head[c] === Rational) || ! (IntegerQ[d] || Head[d] === Rational), Return[$Failed]];
   n = Floor[c]; a = c - n;
   If[n >= 0, GG[a, d] Product[a + jj + d hb, {jj, 0, n - 1}], GG[a, d]/Product[c + jj + d hb, {jj, 0, -n - 1}]]];
gc[e_] := e /. Gamma[x_] :> gCan[x];
zeroQ[e_] := Module[{t = Together[gc[e]]}, Which[! FreeQ[t, $Failed], "REFUSED", red[Numerator[t]] === 0, True, True, False]];
(* certified nonzero of a difference d that is ONE Gamma monomial (that of mono) times a coefficient in Q(zeta_120)(hb, q), z = 2/hb *)
certSingle[d_, mono_] := Module[{t = gc[d], g = gc[mono], r}, If[! FreeQ[t, $Failed] || ! FreeQ[g, $Failed], Return["REFUSED"]];
   r = Together[(t/g) /. z -> 2/hb]; If[! FreeQ[r, GG], Return["NOT-SINGLE"]];
   If[red[Numerator[r]] =!= 0 && red[Denominator[r]] =!= 0, True, False]];
(* the order at an exact point h0 (60 h0 an integer, q0 = w^(60 h0)) of a single-monomial expression; "REFUSED" if not decidable here *)
ordAt[e_, h0_] := Module[{t = Together[gc[e] /. z -> 2/hb], num, den, ggs, ex, coef, cn, cd, q0 = w^Mod[60 h0, 120]},
   If[! FreeQ[t, $Failed] || ! IntegerQ[60 h0], Return["REFUSED"]];
   num = Numerator[t]; den = Denominator[t]; ggs = Union[Cases[{num, den}, _GG, Infinity]];
   ex = Table[Exponent[num, g] - Exponent[den, g], {g, ggs}];
   coef = Together[t/Product[ggs[[k]]^ex[[k]], {k, Length[ggs]}]]; If[! FreeQ[coef, GG], Return["NOT-SINGLE"]];
   cn = red[Numerator[coef] /. {hb -> h0, q -> q0}]; cd = red[Denominator[coef] /. {hb -> h0, q -> q0}];
   If[cn === 0 || cd === 0, Return["REFUSED"]];
   -Sum[ex[[k]] Boole[IntegerQ[ggs[[k, 1]] + ggs[[k, 2]] h0] && ggs[[k, 1]] + ggs[[k, 2]] h0 <= 0], {k, Length[ggs]}]];
distinctByOrder[x_, y_, h0_] := Module[{ox = ordAt[x, h0], oy = ordAt[y, h0]}, Print["     orders at h0 = ", h0, ": ", ox, ", ", oy];
   Which[! IntegerQ[ox] || ! IntegerQ[oy], "REFUSED", ox =!= oy, True, True, False]];
chk["the shift rule of the formal Gamma symbols is consistent: Gamma(1-h) = -h Gamma(-h), Gamma(3/2 - h/2) = (1/2 - h/2) Gamma(1/2 - h/2), Gamma(-1/2 - h/2) = Gamma(1/2 - h/2)/(-1/2 - h/2)",
  zeroQ[Gamma[1 - hb] + hb Gamma[-hb]] === True && zeroQ[Gamma[3/2 - hb/2] - (1/2 - hb/2) Gamma[1/2 - hb/2]] === True && zeroQ[Gamma[-1/2 - hb/2] (-1/2 - hb/2) - Gamma[1/2 - hb/2]] === True];
ctrl["the formal symbols separate different functions: Gamma(1/5 - h/2) Gamma(4/5 - h/2) and Gamma(2/5 - h/2) Gamma(3/5 - h/2) have different orders (-1 and 0) at h0 = 2/5",
  distinctByOrder[Gamma[1/5 - hb/2] Gamma[4/5 - hb/2], Gamma[2/5 - hb/2] Gamma[3/5 - hb/2], 2/5]];
chk["for every monomial of every insertion the arguments of G(1-h, n/30) are {rho + f1(c), rho + f2(c)} (rho = -h/2), as polynomials in h",
  And @@ Flatten[Table[Module[{n = t[[1]]}, Sort[{Expand[(1 - hb + n/30)/2], Expand[(1 - hb - n/30)/2]}] === Sort[{Expand[f1[[c]] - hb/2], Expand[f2[[c]] - hb/2]}]],
      {c, 8}, {t, iotaL[[c]]}]]];
chk["the detours are invisible at tau = 0: 1/25 < pi/60 and 30/25 = 6/5 < pi/2, so the closed upper half-disc |u| <= 1/25 lies in the strip |Im u| < pi/60 on which Re((-1)^m Lambda_B) = 2 cosh(30 Re u) cos(30 Im u) > 0 (Part B's clean paths are the real axis itself)",
  1/25 < Pi/60 && 30/25 < Pi/2];
chk["the derivative integrals converge absolutely for Re h < 0: every monomial has |n|/30 = 1 - 2 f1(c) <= 24/30 < 1 < Re(1 - h) (Euler's condition Re s' > |Re b| with s' = 1 - h, b = n/30), and Pi(0) needs Re(-h) > 0",
  Max[Abs[Flatten[iotaL[[All, All, 1]]]]] === 24 && 24/30 < 1];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
rowRecipe[m_, il_, br_] := Join[{q^(br m) Gf[-hb, 0]/(30 z)},
   Table[hb q^(br m) (-1)^m Sum[t[[2]] w^Mod[2 t[[1]] m, 120] Gf[1 - hb, t[[1]]/30], {t, il[[c]]}]/30, {c, 8}]];
Brecipe = Table[rowRecipe[m, rdIota, 1], {m, rays}];
Gd[ff1_, ff2_] := Join[{Gamma[-hb/2]^2/z}, Table[Gamma[ff1[[c]] - hb/2] Gamma[ff2[[c]] - hb/2], {c, 8}]];
Bentry = Table[Module[{m = rays[[i]], wv = wHandW[rays[[i]]]}, Join[{q^m Gamma[-hb/2]^2/(60 z Gamma[-hb])},
      Table[-q^m wv[[c]] Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2]/(60 Gamma[-hb]), {c, 8}]]], {i, 9}];
Dq = DiagonalMatrix[q^rays];
Bfact[Xm_, ff1_, ff2_] := (1/Gamma[-hb]) Dq . Dk . Xm . DiagonalMatrix[Gd[ff1, ff2]];
Bf = Bfact[toW[XiHand], f1, f2];
cmp[A_, B_] := Table[zeroQ[A[[i, j]] - B[[i, j]]], {i, 9}, {j, 9}];
tally[r_] := {Count[Flatten[r], True], Count[Flatten[r], False], Count[Flatten[r], "REFUSED"]};
e1 = cmp[Brecipe, Bentry]; e2 = cmp[Bentry, Bf]; e3 = cmp[Brecipe, Bf];
Print["  recipe = entrywise closed form: {true, false, refused} = ", tally[e1], ";  closed = factorised: ", tally[e2], ";  recipe = factorised: ", tally[e3], tm[]];
chk["Lemma B2 / eq:E7Ijet for E8: Part B's Beta-integral recipe equals the entrywise closed forms B_{m,0} = q^m Gamma(rho)^2/(60 z Gamma(-h)), B_{m,c} = -q^m w^[m]_c Gamma(rho+f1(c)) Gamma(rho+f2(c))/(60 Gamma(-h)), w^[m]_c = |C_c| cos(2 pi m f1(c)), in all 81 entries, exactly as functions of h",
  tally[e1] === {81, 0, 0}];
chk["eq:E7IBfact for E8: the entrywise closed forms equal B = Gamma(-h)^-1 D_q D_k Xi G (D_q = diag(q^m), D_k = 1/60, Xi the hand table, G = diag(Gamma(rho)^2/z, Gamma(rho+f1) Gamma(rho+f2))) in all 81 entries", tally[e2] === {81, 0, 0}];
chk["hence (and directly) Part B's recipe equals the factorised form in all 81 entries", tally[e3] === {81, 0, 0}];
nzCols = Table[Count[XiHand[[All, j]], x_ /; x =!= 0], {j, 9}];
chk["non-vacuity: every entry of Xi is nonzero except the column [4] on the four odd rays 17, 35, 49, 51 (nonzero entries per column " <> ToString[nzCols] <> ")",
  nzCols === {9, 9, 5, 9, 9, 9, 9, 9, 9} && Flatten[Position[XiHand[[All, 3]], 0]] === {4, 7, 8, 9}];
monoOf[c_] := If[c == 0, Gamma[-hb/2]^2/Gamma[-hb], Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2]/Gamma[-hb]];
ctrl["wrong ray order: with the rows of the rays 8 and 10 exchanged in the factorised form only, entry (8, 1) differs from the recipe by one Gamma monomial times an exact nonzero coefficient",
  Module[{B5 = (1/Gamma[-hb]) DiagonalMatrix[q^rays[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]]] . Dk . toW[XiHand[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]]] . DiagonalMatrix[Gd[f1, f2]]},
   certSingle[Brecipe[[2, 1]] - B5[[2, 1]], monoOf[0]]]];
ctrl["two sectors exchanged ([5] <-> [5'] in the factorised form): entry (0, [5]) of the recipe has order -1 at h0 = 2/5 (the pole of Gamma(1/5 - h/2)) and the exchanged entry order 0, so they differ",
  Module[{Bs = Bfact[toW[XiHand[[All, {1, 2, 3, 4, 5, 7, 6, 8, 9}]]], f1[[{1, 2, 3, 4, 6, 5, 7, 8}]], f2[[{1, 2, 3, 4, 6, 5, 7, 8}]]]},
   distinctByOrder[Brecipe[[1, 6]], Bs[[1, 6]], 2/5]]];
ctrl["two sectors exchanged ([10] <-> [10'] in the factorised form): entry (0, [10]) of the recipe has order -1 at h0 = 1/5 and the exchanged entry order 0",
  Module[{Bs = Bfact[toW[XiHand[[All, {1, 2, 3, 4, 5, 6, 7, 9, 8}]]], f1[[{1, 2, 3, 4, 5, 6, 8, 7}]], f2[[{1, 2, 3, 4, 5, 6, 8, 7}]]]},
   distinctByOrder[Brecipe[[1, 8]], Bs[[1, 8]], 1/5]]];
ctrl["wrong insertion: with the insertion of [5'] used for the column [5] in the recipe, entry (0, [5]) has order 0 at h0 = 2/5 against -1 for the factorised form",
  Module[{il2 = ReplacePart[rdIota, 5 -> rdIota[[6]]]}, distinctByOrder[rowRecipe[0, il2, 1][[6]], Bf[[1, 6]], 2/5]]];
ctrl["a sign flipped in Xi: with Xi_{17,[3]} = 10 replaced by -10 the factorised entry (17, [3]) differs from the recipe by one Gamma monomial times an exact nonzero coefficient",
  Module[{B4 = Bfact[toW[ReplacePart[XiHand, {4, 4} -> -10]], f1, f2]}, certSingle[Brecipe[[4, 4]] - B4[[4, 4]], monoOf[3]]]];
ctrl["the opposite branch e^{-i pi h m} in the recipe: entry (8, 1) differs from the factorised form by one Gamma monomial times the exact nonzero (q^-8 - q^8)/(60 z)",
  certSingle[rowRecipe[8, rdIota, -1][[1]] - Bf[[2, 1]], monoOf[0]]];
chk["the opposite branch is invisible on the ray m = 0 only (q^0 = 1): row 0 of the recipe with e^{-i pi h m} equals the factorised row (exact)",
  AllTrue[Table[zeroQ[rowRecipe[0, rdIota, -1][[j]] - Bf[[1, j]]], {j, 9}], # === True &]];

(* ============================== S4 ============================== *)
section["S4  det B in closed form, exactly"];
detClosed = -q^214 Gamma[-hb/2]^2 Product[Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2], {c, 8}]/(36000 z Gamma[-hb]^9);
rF = q^rays/30; sF = Join[{Gf[-hb, 0]/z}, Table[hb Gf[1 - hb, iotaL[[c, 1, 1]]/30], {c, 8}]];
kap = Table[If[j == 1, 1, (-1)^rays[[i]] Sum[t[[2]] w^Mod[2 t[[1]] rays[[i]], 120], {t, rdIota[[j - 1]]}]], {i, 9}, {j, 9}];
eS = Table[zeroQ[Brecipe[[i, j]] - rF[[i]] kap[[i, j]] sF[[j]]], {i, 9}, {j, 9}];
chk["the recipe matrix has the row/column structure R = diag(q^m/30) kappa diag(s_j) exactly (81/81), with s_0 = G(-h,0)/z, s_c = h G(1-h, n_c/30) and kappa constant in Q(zeta_120) (kappa_{m,0} = 1, kappa_{m,c} = (-1)^m iota_c(e^{i pi m/30}))",
  tally[eS] === {81, 0, 0}];
dKap = red[Det[kap]];
Print["  det kappa = ", dKap, tm[]];
chk["det kappa = det Xi (exactly in Q(zeta_120)): kappa = [1 | w^[m]] differs from Xi = [1 | -w^[m]] by the sign of eight columns", dKap === -279936000000];
detMult = (Times @@ rF) (Times @@ sF) dKap;
chk["eq:E7IdetB for E8: det B = (prod_m q^m/30)(prod_j s_j) det kappa = -q^214 Gamma(rho)^2 prod_c Gamma(rho+f1(c)) Gamma(rho+f2(c))/(36000 z Gamma(-h)^9), exactly (multilinearity on the recipe's own structure)",
  zeroQ[detMult - detClosed] === True];
chk["the same from the factorisation: det B = Gamma(-h)^-9 det D_q det D_k det Xi det G", zeroQ[(1/Gamma[-hb])^9 q^214 Det[Dk] dXiH (Times @@ Gd[f1, f2]) - detClosed] === True];
gR = gc[Brecipe];
tB0 = AbsoluteTime[]; dBrute = TimeConstrained[Together[Det[gR]], 120, $Aborted];
Print["  determinant of the canonical recipe matrix: ", If[dBrute === $Aborted, "NOT COMPLETED within 120 s", "computed"], " in ", Round[AbsoluteTime[] - tB0, 0.1], " s", tm[]];
chk["the determinant of the canonical recipe matrix (formal Gamma symbols, computed directly) equals the closed form identically",
  dBrute =!= $Aborted && Module[{t = Together[dBrute - gc[detClosed]]}, FreeQ[t, $Failed] && red[Numerator[t]] === 0]];
monoDet = Gamma[-hb/2]^2 Product[Gamma[f1[[c]] - hb/2] Gamma[f2[[c]] - hb/2], {c, 8}]/Gamma[-hb]^9;
ctrl["wrong ray order: with the rows of the rays 8 and 10 of the recipe exchanged the stated closed form fails (difference: one Gamma monomial times an exact nonzero coefficient)",
  certSingle[(Times @@ rF) (Times @@ sF) red[Det[kap[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]]]] - detClosed, monoDet]];
ctrl["a sign flipped in Xi (Xi_{8,[5]}): the determinant of the factorised form differs from the stated closed form (one Gamma monomial, exact nonzero coefficient)",
  certSingle[(1/Gamma[-hb])^9 q^214 Det[Dk] toW[Det[ReplacePart[XiHand, {2, 6} -> -(3 + 3 SQ5)]]] (Times @@ Gd[f1, f2]) - detClosed, monoDet]];
ctrl["a wrong q-exponent: q^213 in place of q^214 fails (exact nonzero coefficient)", certSingle[detMult - detClosed/q, monoDet]];
ctrl["the opposite branch e^{-i pi h m}: the determinant of that recipe carries q^-214 and fails (exact nonzero coefficient)",
  certSingle[(Times @@ (q^-rays/30)) (Times @@ sF) dKap - detClosed, monoDet]];

(* ============================== S5 ============================== *)
section["S5  holomorphy on Re h < 0 and the zero set of det B (data for the hand argument)"];
numArgs = Union[Cases[Bf, Gamma[x_] :> Expand[x], Infinity]];
Print["  Gamma arguments in the factorised B: ", numArgs];
fset = {0, 1/2, 1/4, 3/4, 1/3, 2/3, 1/6, 5/6, 1/5, 4/5, 2/5, 3/5, 1/10, 9/10, 3/10, 7/10};
chk["in the factorised form every Gamma argument is f - h/2 with f in {0, 1/2, 1/4, 3/4, 1/3, 2/3, 1/6, 5/6, 1/5, 4/5, 2/5, 3/5, 1/10, 9/10, 3/10, 7/10} or -h",
  Sort[numArgs] === Sort[Join[{-hb}, Table[Expand[f - hb/2], {f, fset}]]]];
posArgs = Union[Cases[Bf /. Power[Gamma[_], _?Negative] -> 1, Gamma[x_] :> Expand[x], Infinity]];
negArgs = Union[Cases[Bf, Power[Gamma[x_], _?Negative] :> Expand[x], Infinity]];
Print["  Gamma arguments in numerators: ", posArgs, ";  in denominators: ", negArgs];
chk["every Gamma(f - h/2) (f >= 0) occurs only in numerators (real part -Re(h)/2 + f > 0 for Re h < 0), and Gamma(-h) only in denominators",
  negArgs === {-hb} && AllTrue[posArgs, Coefficient[#, hb] === -1/2 && (# /. hb -> 0) >= 0 &]];
fl = FactorList[detClosed /. {Gamma[x_] :> GA[Expand[x]]}];
Print["  factors of det B: ", fl];
chk["the closed form of det B has no factor other than a nonzero constant, q^214, 1/z, Gamma(f - h/2) (f >= 0) and Gamma(-h)^-9",
  AllTrue[fl[[All, 1]], (NumericQ[#] && # != 0) || MatchQ[#, q | z | GA[_]] &] &&
   AllTrue[Cases[fl[[All, 1]], GA[x_] :> x], (# === -hb) || (Coefficient[#, hb] === -1/2 && (# /. hb -> 0) >= 0) &] &&
   Cases[fl, {GA[-hb], e_} :> e] === {-9} && Cases[fl, {q, e_} :> e] === {214} && Cases[fl, {z, e_} :> e] === {-1}];

(* ============================== OUTPUT ============================== *)
section["data/B.m"];
XiOut = toN5[XiHand]; wOut = toN5[-XiHand[[All, 2 ;; 9]]]; XiInvOut = toN5[XiInvS];
BhExpr = Table[If[c == 1, Exp[I Pi hbar rays[[i]]] Gamma[-hbar/2]^2/(60 z Gamma[-hbar]),
     -Exp[I Pi hbar rays[[i]]] wOut[[i, c - 1]] Gamma[f1[[c - 1]] - hbar/2] Gamma[f2[[c - 1]] - hbar/2]/(60 Gamma[-hbar])], {i, 9}, {c, 9}];
GdOut = Gd[f1, f2] /. hb -> hbar;
BinvExpr = Gamma[-hbar] DiagonalMatrix[1/GdOut] . XiInvOut . (60 IdentityMatrix[9]) . DiagonalMatrix[Exp[-I Pi hbar rays]];
detOut = (detClosed /. hb -> hbar) /. q -> Exp[I Pi hbar];
back[e_] := ((e /. {Power[5, r_Rational] /; Denominator[r] == 2 :> 5^((Numerator[r] - 1)/2) SQ5}) /. Power[E, x_] :> q^Simplify[x/(I Pi hbar)]) /. hbar -> hb;
toWx[e_] := e /. SQ5 -> sq5w;
chk["the exported B(hbar, z) (Gamma heads, q = E^(I Pi hbar), sqrt5 = Sqrt[5]) equals the factorised form exactly in all 81 entries",
  tally[Table[zeroQ[toWx[back[BhExpr[[i, j]]]] - Bf[[i, j]]], {i, 9}, {j, 9}]] === {81, 0, 0}];
chk["the exported B^-1 = Gamma(-hbar) G^-1 Xi^-1 D_k^-1 D_q^-1 inverts B exactly: B^-1 B = 1 in all 81 entries",
  Module[{Bi = Map[toWx[back[#]] &, BinvExpr, {2}], Pm}, Pm = Bi . Bf; tally[Table[zeroQ[Pm[[i, j]] - If[i == j, 1, 0]], {i, 9}, {j, 9}]] === {81, 0, 0}]];
chk["the exported det B equals the closed form exactly", zeroQ[toWx[back[detOut]] - detClosed] === True];
statusOK = (nFail == 0 && nCtrlSeen == nCtrl && nRef == 0);
Print["  status before writing: ", If[statusOK, "ALL CHECKS PASSED so far", "FAILURES present"]];
res = <|"status" -> If[statusOK, "CERTIFIED: written by m6B-exact.wls after ALL CHECKS PASSED (exact identities in h; see REPORT.txt)", "FAILED"],
   "scripts" -> <|"m6B-exact.wls" -> sha[scriptPath]|>,
   "inputs" -> Association[Table[e[[2]] -> inputHash[e[[2]]], {e, inputs}]],
   "rays" -> rays, "rayOrder" -> "rows = the nine Part B rays m (mu = e^{i pi m/30} e^u on C_30) in the order of e8lg-rays.m chosen = the rows of R (O2 e8-s215.m) = d12 rayOrder",
   "special" -> {0, 8, 10, 18, 26, 35, 51}, "clean" -> {17, 49},
   "sectors" -> classNames, "sectorOrder" -> "columns = tau-columns d/d tau_c, tau = M x (Mmat of e8-group-data.m), sector basis of H(X)",
   "ages" -> ages, "kOfRay" -> ConstantArray[30, 9], "qExp" -> rays,
   "insertions" -> iota, "insertionsList" -> iotaL, "insertionsVariable" -> mu,
   "w" -> wOut, "Xi" -> XiOut, "XiConvention" -> "Xi rows (1, -w^[m]) (E7 m6-B convention, the ONLY one used): Xi_{m,0} = 1, Xi_{m,c} = -w^[m]_c = -|C_c| cos(2 pi m f1(c))",
   "XiInv" -> XiInvOut, "detXi" -> -2^13 3^7 5^6, "Dk" -> Dk, "detDk" -> 60^-9, "detDkXi" -> -1/36000,
   "DqOfHbar" -> DiagonalMatrix[Exp[I Pi hbar rays]], "detDq" -> Exp[214 I Pi hbar],
   "Gdiag" -> GdOut,
   "BofHbarZ" -> BhExpr, "BofNuZ" -> (BhExpr /. hbar -> 2 nu/z), "BinvOfHbarZ" -> BinvExpr,
   "detB" -> detOut, "detBofNuZ" -> (detOut /. hbar -> 2 nu/z),
   "BformalGG" -> (gc[Bf] /. hb -> hbar), "detBformalGG" -> (gc[detClosed] /. hb -> hbar),
   "gammaForm" -> "BofHbarZ, BofNuZ, detB use Mathematica's Gamma[...] with symbolic hbar (or nu, z; hbar = 2 nu/z), q = E^(I Pi hbar), sqrt5 = Sqrt[5]. BformalGG: GG[a, d] = Gamma[a + d hbar], 0 <= a < 1, after the exact shifts Gamma(x+1) = x Gamma(x); q is the symbol q = e^{i pi hbar}, w = e^{2 pi i/120} reduced modulo Phi_120; z kept as a symbol.",
   "zeroSetDetB" -> "empty in {Re hbar < 0}; det B != 0 and B holomorphic on C minus [0, oo)",
   "statementLemmaB1" -> "At tau = 0, on C_30 (Lambda = mu^30 + mu^-30), d Lambda/d tau_c at fixed mu is the Laurent polynomial iota_[-1] = 1, iota_c = a_c (mu^n_c + mu^-n_c), n_c = 30 (1 - 2 f1(c)) = (15, 10, 20, 18, 6, 24, 12), a_c = |C_c|/2 = (15, 10, 10, 6, 6, 6, 6) for c = [4], [3], [6], [5], [5'], [10], [10']; no insertion vanishes on C_30. Hence w^[m]_c := (-1)^m iota_c(e^{i pi m/30}) = |C_c| cos(2 pi m f1(c)).",
   "statementLemmaB2" -> "For each of the nine rays m and Re hbar < 0: Pi_m(0) = q^m Gamma(rho)^2/(60 Gamma(-hbar)), d_c Pi_m(0) = -q^m w^[m]_c Gamma(rho + f1(c)) Gamma(rho + f2(c))/(60 Gamma(-hbar)), rho = -hbar/2, q = e^{i pi hbar}.",
   "statementPropB" -> "(i) Pi_m = sum_c B_mc J^X_c near tau = 0 and on the tube W (HAND, from LR8/p1 Lemma P1, thm:E8main with Tseng, all ages 1, D2 (a)). (ii) B = Gamma(-hbar)^-1 D_q D_k Xi G (EXACT, 81/81). (iii) det B = -q^214 Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(36000 z Gamma(-hbar)^9), det Xi = -2^13 3^7 5^6; no zero in Re hbar < 0 (EXACT + HAND). (iv) B holomorphic and invertible on C minus [0, oo).",
   "checks" -> <|"passed" -> nPass, "failed" -> nFail, "controls" -> nCtrl, "controlsDetected" -> nCtrlSeen, "refusals" -> nRef|>,
   "note" -> "E8 matrix B (agent m6-B, workflow 6 = lr8m6, 18 Oct 2026). B = Gamma(-hbar)^-1 D_q D_k Xi G, D_q = diag(q^m), q = e^{i pi hbar}, D_k = (1/60) I, Xi rows (1, -w^[m]), w^[m]_c = (-1)^m iota_c(e^{i pi m/30}) = |C_c| cos(2 pi m f1(c)), G = diag(Gamma(rho)^2/z, Gamma(rho+f1) Gamma(rho+f2)), rho = -hbar/2. Entrywise: B_{m,0} = q^m Gamma(rho)^2/(60 z Gamma(-hbar)), B_{m,c} = -q^m w^[m]_c Gamma(rho+f1(c)) Gamma(rho+f2(c))/(60 Gamma(-hbar)). det Xi = -2^13 3^7 5^6, det(D_k Xi) = -1/36000, det B = -q^214 Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(36000 z Gamma(-hbar)^9), nonzero for Re hbar < 0 (indeed off [0, oo)). The insertions on C_30: iota_[-1] = 1, iota_c = (|C_c|/2)(mu^n + mu^-n), n = 30 (1 - 2 f1(c)). Checked exactly by m6B-exact.wls; numerical confirmations (not used) in m6B-num.wls."|>;
Global`pkgPut[res, If[statusOK, outOK, outFail]];
Print["  written ", If[statusOK, outOK, outFail], "   sha256 ", sha[If[statusOK, outOK, outFail]]];

section["SUMMARY"];
Print["  PASS lines ", nPass, " (checks ", nPass - nCtrlSeen, " + controls detected ", nCtrlSeen, "), FAIL lines ", nFail, ";  controls: ", nCtrlSeen, " of ", nCtrl,
  " detected;  reducer refusals ", nRef, ";  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  MaxMemoryUsed ", Round[MaxMemoryUsed[]/10.^6], " MB"];
If[nFail == 0 && nCtrlSeen == nCtrl && nRef == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
