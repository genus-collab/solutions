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
(* jop.wls -- workflow lr8m6 (E8 Iritani form, M6), agent m6-jet, item (3): J^OP to degree 4.
   The Taylor polynomial at tau = 0, of total degree <= 4, of the nine components J^X_c (c = 0, [-1], [4], [3], [6], [5], [5'], [10], [10'])
   of the solution of eq:QDEtau with the E8 constants (SEC15 eq:E8cres, |G| = 120) and the 1-jets of eq:E6IJX for E8:
       J_0(0) = z, d_g J_0(0) = 0, J_c(0) = 0, d_g J_c(0) = delta_gc   (g, c twisted),
   at the fixed z = -10/7 + i/7 (nu = 1, h = 2/z = -140/101 - 14 i/101, Part B's value), in EXACT arithmetic over K = Q(zeta_120)
   (w = e^{2 pi i/120}, i = w^30, so z is in K; elements of K as coefficient vectors in the power basis w^0..w^31, products reduced modulo
   Phi_120).  The recursion is done in the root coordinates x (tau = M x, M = Mmat of e8-group-data.m), where the QDE reads (LR8/p1
   section 2, HAND: d/dtau_g = sum_i Minv_ig D_i, M^T eta M = -C):
       z D_i D_j Phi = c^0_ij Phi/z + sum_k c^k_ij(x) D_k Phi,   c^0 = -120 C,
       c^k_ij(x) = sum_{beta > 0} <a_i,beta><a_j,beta> b_k Theta(q^beta e^{-<beta,x>}),  Theta(Q) = (1+Q)/(1-Q),  q^beta = w^{m_beta}.
   With g_q(s) := Theta(q e^{-s}): g^(0) = (1+q)/(1-q), g^(1) = -2q/(1-q)^2, g^(2) = 2q(1+q)/(1-q)^3, so the x-Taylor coefficients of the
   constants are D^a c^k_ij(0) = sum_beta dyn_i dyn_j b_k dyn^a g^(|a|)(q^beta), dyn = C b (the Dynkin labels of beta).  For a multi-index n,
   |n| >= 2, and a pair (i,j) in n, n' = n - e_i - e_j:
       D^n Phi(0) = (1/z) [ -120 C_ij D^n' Phi(0)/z + sum_k sum_{a <= n'} binom(n',a) D^a c^k_ij(0) D^{n'-a+e_k} Phi(0) ],
   so degree 4 needs the constants to order 2.  A solution is determined by its 1-jet (D_i J_c(0) = M_ci, J_0(0) = z).
   CHECKS: input hashes; Phi_120; the K-arithmetic; the Theta derivatives (symbolic); the x-eikonal at the orbifold point with the nine
   M^T w^(alpha) (constants of order 0; LR8/p1 S5); CONSISTENCY of the recursion: every multi-index of degree 3 and 4 with two different
   pairs is computed both ways and the results must agree EXACTLY; the 1-jet in tau (sum_i Minv_ig D_i J_c(0) = delta_gc, J(0) = z e_0).
   CONTROLS (must fail, detected only by an EXACT nonzero): Theta -> -Theta in the eikonal; one constant of order 0, one of order 1 and one of
   order 2 altered by 1 (the consistency breaks at degree 3, 3, 4); a wrong expected hash.
   NUMERICS (NUM, 160 digits): J^OP at the two points tau1, tau2 of the jet check, per degree; Part B's closed rows B (recipe of e8lg-rays.m
   at Part B's h, compared with its stored "Bclosed"); the predicted sizes s_d = |sum_c B_rc J_c,d(tau)|/|Pi_r(0)| per ray and point, and the
   order-separation criterion that fixes the scales of the points (printed for several scales).
   Writes data/jop.m (status DONE only if every check passes; otherwise data/jop.FAILED.m) and data/jop-exact.m (the exact coefficients).
   Reads (read only): P/scripts/data/e8/e8-group-data.m, P/work/eki/data/e8lg-rays.m.  PASS/FAIL, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 3], InputForm];
PJ = Global`pkgVProj;
ME = StringReplace[First[$ScriptCommandLine], "\\" -> "/"]; BASE = StringReplace[DirectoryName[ME], "\\" -> "/"];
If[! StringEndsQ[BASE, "/"], BASE = BASE <> "/"];
Print["jop.wls   ", DateString[], "   ", $Version, "   base ", BASE];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
outOK = BASE <> "data/jop.m"; outFail = BASE <> "data/jop.FAILED.m"; outExact = BASE <> "data/jop-exact.m";
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  stale output deleted: ", f]], {f, {outOK, outFail, outExact}}];

section["S0  inputs (sha256 bound and checked)"];
fGd = PJ <> "/scripts/data/e8/e8-group-data.m"; fRays = PJ <> "/work/eki/data/e8lg-rays.m";
hGdExp = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
hRaysExp = "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8";
hGd = sha[fGd]; hRays = sha[fRays];
chk["sha256 of e8-group-data.m = 4a106673... (brief 1.8)", hGd === hGdExp];
chk["sha256 of e8lg-rays.m = d7732b22... (brief 1.8)", hRays === hRaysExp];
ctrl["the hash check separates files: e8lg-rays.m does not match the binding of e8-group-data.m", hRays =!= hGdExp];
gd = Global`pkgGet[fGd]; rd = Global`pkgGet[fRays];
{Mm, Minv, Cart, posRoots, marks, mBetaG, PhiG, wchW, classNames, agesG, etaJK} =
  {"Mmat", "Minv", "Cart", "posRoots", "marks", "mBeta", "cyclotomic", "wch", "classNames", "ages", "etaJK"} /. gd;
{chosen, iotaB, hB, zB, Bclosed} = {"chosen", "iotaB", "h", "z", "Bclosed"} /. rd;
chk["the sector order is 1, -1, [4], [3], [6], [5], [5'], [10], [10'] (brief 1.1)", classNames === {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"}];
chk["every twisted sector has age f1 + f2 = 1 (rmk:E6Ihomog applies)", AllTrue[Total /@ agesG[[2 ;; 9]], # == 1 &]];
chk["Part B's nine rays and its z = -10/7 + i/7, h = -140/101 - 14 i/101", chosen === {0, 8, 10, 17, 18, 26, 35, 49, 51} && zB === -10/7 + I/7 && hB === 2/zB];

section["S1  the field K = Q(zeta_120)"];
chk["the cyclotomic polynomial of the group file is Phi_120 (degree 32)", Expand[PhiG - Cyclotomic[120, w]] === 0 && Exponent[PhiG, w] == 32];
PhiW = Cyclotomic[120, w];
redW[e_] := PolynomialRemainder[Expand[e], PhiW, w];
toV[p_] := PadRight[CoefficientList[redW[p], w], 32];
fromV[v_] := v . w^Range[0, 31];
RedMat = Table[toV[w^j], {j, 0, 62}];
conv[a_, b_] := ListConvolve[a, b, {1, -1}, 0];
mulV[a_, b_] := conv[a, b] . RedMat;
invV[a_] := Module[{g = PolynomialExtendedGCD[fromV[a], PhiW, w]}, If[FreeQ[g[[1]], w] && g[[1]] =!= 0, toV[g[[2, 1]]/g[[1]]], $Failed]];
mulMat[a_] := Transpose[Table[mulV[a, UnitVector[32, j]], {j, 32}]];   (* toV[a p] = mulMat[a] . toV[p] *)
SeedRandom[120];
tp = Table[Sum[RandomInteger[{-9, 9}]/RandomInteger[{1, 5}] w^j, {j, 0, 31}], {3}];
chk["K-arithmetic: mulV equals reduced polynomial multiplication on three random pairs, and invV inverts (exact)",
  mulV[toV[tp[[1]]], toV[tp[[2]]]] === toV[tp[[1]] tp[[2]]] && mulV[toV[tp[[2]]], toV[tp[[3]]]] === toV[tp[[2]] tp[[3]]] &&
   mulV[toV[tp[[1]]], invV[toV[tp[[1]]]]] === UnitVector[32, 1]];
chk["i = w^30 squares to -1 in K", mulV[toV[w^30], toV[w^30]] === toV[-1]];
zV = toV[(-10 + w^30)/7]; zinvV = invV[zV];
chk["z = -10/7 + i/7 is (-10 + w^30)/7 in K and z * (1/z) = 1", mulV[zV, zinvV] === UnitVector[32, 1] &&
   Abs[N[fromV[zV] /. w -> Exp[2 Pi I/120], 30] - zB] < 10^-25];
MZ = mulMat[zinvV];

section["S2  the constants c^k_ij and their x-derivatives at the orbifold point, to order 2"];
mB = posRoots . marks;
chk["120 positive roots, m_beta = <beta, marks> as in the group data, 1 <= m_beta <= 119", Length[posRoots] == 120 && mB === mBetaG && Min[mB] >= 1 && Max[mB] <= 119];
dyn = posRoots . Cart;   (* Cart symmetric: the Dynkin labels C b *)
gSym = Table[Together[D[(1 + q Exp[-s])/(1 - q Exp[-s]), {s, n}] /. s -> 0], {n, 0, 2}];
chk["Theta(q e^{-s}) and its first two s-derivatives at 0 are (1+q)/(1-q), -2q/(1-q)^2, 2q(1+q)/(1-q)^3 (symbolic)",
  Together[gSym - {(1 + q)/(1 - q), -2 q/(1 - q)^2, 2 q (1 + q)/(1 - q)^3}] === {0, 0, 0}];
mVals = Union[mB]; nm = Length[mVals]; mIdx = Association[Table[mVals[[i]] -> i, {i, nm}]];
Print["  ", nm, " distinct values of m_beta"];
gV = Table[Module[{qv = toV[w^m], inv1 = invV[toV[1 - w^m]], inv2, inv3},
     inv2 = mulV[inv1, inv1]; inv3 = mulV[inv2, inv1];
     {mulV[toV[1 + w^m], inv1], -2 mulV[qv, inv2], 2 mulV[mulV[qv, toV[1 + w^m]], inv3]}], {m, mVals}];   (* nm x 3 x 32 *)
Gmat = Table[gV[[All, n + 1]], {n, 0, 2}];   (* 3 x nm x 32 *)
Smat = Table[If[mIdx[mB[[r]]] == mi, 1, 0], {r, 120}, {mi, nm}];
Aouter = Table[Flatten[Outer[Times, dyn[[r]], dyn[[r]], posRoots[[r]]]], {r, 120}];   (* 120 x 512 *)
mons[d_] := Select[Tuples[Range[0, d], 8], Total[#] == d &];
aList = Join[mons[0], mons[1], mons[2]];
(* run 1 (logs/jop-1.log) used Times @@ (dyn^a): 0^0 is Indeterminate in Mathematica for the zero Dynkin labels, the constants became
   Indeterminate, the eikonal check failed and the consistency checks passed VACUOUSLY (Indeterminate === Indeterminate).  Now: a safe power,
   and every constant and every Taylor coefficient is checked to be an exact rational number before any comparison. *)
spow[b_, 0] := 1; spow[b_, e_Integer?Positive] := b^e;
monom[v_, n_] := Times @@ MapThread[spow, {v, n}];
exactQ[e_] := VectorQ[Flatten[{e}], (IntegerQ[#] || Head[#] === Rational) &];
cD = Association[];
Do[Module[{wts = Table[monom[dyn[[r]], a], {r, 120}], coef},
   coef = Transpose[Aouter] . (wts Smat);   (* 512 x nm, integers *)
   cD[a] = ArrayReshape[coef . Gmat[[Total[a] + 1]], {8, 8, 8, 32}]], {a, aList}];
Print["  ", Length[aList], " multi-indices a (|a| <= 2): D^a c^k_ij(0) computed in K", tm[]];
cdZ = Association[KeyValueMap[#1 -> Map[# === ConstantArray[0, 32] &, #2, {3}] &, cD]];
chk["every constant D^a c^k_ij(0) (45 x 512 elements of K) is a vector of 32 exact rational numbers (no Indeterminate: the guard added after run 1)",
  AllTrue[Values[cD], exactQ] && Length[Flatten[Values[cD]]] == 45 512 32];
chk["the constants are symmetric in (i, j)", AllTrue[Values[cD], # === Transpose[#, {2, 1, 3, 4}] &]];
Print["  zero constants among the 512 x 45: ", Count[Flatten[Values[cdZ]], True]];
(* the x-eikonal at the orbifold point (LR8/p1 S5): L = M^T w^(alpha) solves L_i L_j = -120 C_ij + sum_k c^k_ij(0) L_k *)
wT = Table[toV[#] & /@ wchW[[al, 2 ;; 9]], {al, 9}];   (* 9 x 8 x 32 *)
MmV = Map[toV, Mm, {2}];
MtW = Table[Table[Sum[mulV[MmV[[c, i]], wT[[al, c]]], {c, 8}], {i, 8}], {al, 9}];
eikRes[cc_, L_] := Flatten[Table[mulV[L[[i]], L[[j]]] + 120 Cart[[i, j]] UnitVector[32, 1] - Sum[mulV[cc[[i, j, k]], L[[k]]], {k, 8}], {i, 8}, {j, 8}]];
chk["the nine vectors M^T w^(alpha) solve the x-eikonal system at the orbifold point with c^0 = -120 C and the order-0 constants (exact)",
  AllTrue[Flatten[Table[eikRes[cD[ConstantArray[0, 8]], MtW[[al]]], {al, 9}]], # === 0 &]];
ctrl["with Theta -> -Theta no M^T w^(alpha) solves the x-eikonal system (an exact nonzero residual for each of the nine)",
  AllTrue[Range[9], ! AllTrue[eikRes[-cD[ConstantArray[0, 8]], MtW[[#]]], # === 0 &] &]];

section["S3  the 1-jets and the recursion to degree 4 (nine solutions at once)"];
e1[i_] := UnitVector[8, i];
Tc = Association[];
Tc[ConstantArray[0, 8]] = Join[{zV}, ConstantArray[0, {8, 32}]];
Do[Tc[e1[i]] = Join[{ConstantArray[0, 32]}, Table[MmV[[c, i]], {c, 8}]], {i, 8}];
pairsOf[n_] := Select[Flatten[Table[{i, j}, {i, 8}, {j, i, 8}], 1], If[#[[1]] == #[[2]], n[[#[[1]]]] >= 2, n[[#[[1]]]] >= 1 && n[[#[[2]]]] >= 1] &];
subIdx[np_] := Tuples[Table[Range[0, np[[l]]], {l, 8}]];
binomV[np_, a_] := Times @@ Table[Binomial[np[[l]], a[[l]]], {l, 8}];
recur[T_, cc_, n_, {i_, j_}] := Module[{np = n - e1[i] - e1[j], acc = ConstantArray[0, {9, 63}], red, t0},
   Do[Module[{bn = binomV[np, a], cv},
      Do[cv = cc[a][[i, j, k]];
        If[cv =!= ConstantArray[0, 32],
         Module[{tg = T[np - a + e1[k]]}, acc += bn Table[conv[cv, tg[[s]]], {s, 9}]]], {k, 8}]], {a, subIdx[np]}];
   red = acc . RedMat;
   t0 = (-120 Cart[[i, j]]) (T[np] . Transpose[MZ]);
   (t0 + red) . Transpose[MZ]];
nDeg = Table[mons[d], {d, 0, 4}];
consist = <|3 -> {0, 0}, 4 -> {0, 0}|>;   (* {compared, agreed} *)
Do[Module[{t1 = AbsoluteTime[]},
   Do[Module[{prs = pairsOf[n], v1, v2},
      v1 = recur[Tc, cD, n, First[prs]]; Tc[n] = v1;
      If[d >= 3 && Length[prs] >= 2,
       v2 = recur[Tc, cD, n, Last[prs]];
       consist[d] = consist[d] + {1, If[exactQ[v1] && exactQ[v2] && v2 === v1, 1, 0]}]], {n, nDeg[[d + 1]]}];
   Print["  degree ", d, ": ", Length[nDeg[[d + 1]]], " multi-indices", If[d >= 3, ", " <> ToString[consist[d][[1]]] <> " computed with two different pairs, agreeing: " <> ToString[consist[d][[2]]], ""], "   [", Round[AbsoluteTime[] - t1, 0.1], " s]"]], {d, 2, 4}];
chk["consistency at degree 3: every multi-index with two different pairs (i, j) gives the same third derivatives for all nine solutions (exact)",
  consist[3][[1]] > 0 && consist[3][[1]] == consist[3][[2]]];
chk["consistency at degree 4: every multi-index with two different pairs (i, j) gives the same fourth derivatives for all nine solutions (exact)",
  consist[4][[1]] > 0 && consist[4][[1]] == consist[4][[2]]];
chk["every Taylor coefficient of degree <= 4 (495 multi-indices x 9 solutions) is a vector of 32 exact rational numbers", Length[Keys[Tc]] == 495 && AllTrue[Values[Tc], exactQ]];
chk["(non-vacuity) the degree-3 and degree-4 Taylor coefficients are not all zero for any of the nine solutions",
  AllTrue[Range[9], Function[s, AnyTrue[Join[nDeg[[4]], nDeg[[5]]], Tc[#][[s]] =!= ConstantArray[0, 32] &]]]];
(* the 1-jet in tau: d/dtau_g = sum_i Minv_ig D_i *)
MinvV = Map[toV, Minv, {2}];
jetTau = Table[Sum[mulV[MinvV[[i, g]], Tc[e1[i]][[s]]], {i, 8}], {s, 9}, {g, 8}];
chk["the 1-jet is that of eq:E6IJX for E8: J(0) = z e_0, d_g J_0(0) = 0, d_g J_c(0) = delta_gc (tau-coordinates, exact in K)",
  Tc[ConstantArray[0, 8]] === Join[{zV}, ConstantArray[0, {8, 32}]] &&
   jetTau === Join[{ConstantArray[0, {8, 32}]}, Table[If[c == g, UnitVector[32, 1], ConstantArray[0, 32]], {c, 8}, {g, 8}]]];

section["S4  controls: one constant altered breaks the consistency (exact nonzero differences)"];
(* order 0: c^1_{12}(0) -> c^1_{12}(0) + 1 (symmetrically): the degree-2 data change; n = e1 + e2 + e3 computed with pairs (1,2) and (2,3) *)
alterC[a0_, {i0_, j0_, k0_}] := Module[{cc = cD, arr = cD[a0]},
   arr[[i0, j0, k0]] = arr[[i0, j0, k0]] + UnitVector[32, 1]; If[i0 != j0, arr[[j0, i0, k0]] = arr[[j0, i0, k0]] + UnitVector[32, 1]];
   cc[a0] = arr; cc];
ctrlCase[a0_, ijk_, n_, pr1_, pr2_] := Module[{cc = alterC[a0, ijk], TT = Tc, v1, v2, dif},
   (* recompute every coefficient of degree 2 .. |n| - 1 with the altered constants, then n with two pairs *)
   Do[Do[TT[m] = recur[TT, cc, m, First[pairsOf[m]]], {m, nDeg[[d + 1]]}], {d, 2, Total[n] - 1}];
   v1 = recur[TT, cc, n, pr1]; v2 = recur[TT, cc, n, pr2]; dif = v1 - v2;
   {exactQ[dif] && AnyTrue[Flatten[dif], # != 0 &], Count[Flatten[dif], x_ /; ExactNumberQ[x] && x != 0]}];
c0r = ctrlCase[ConstantArray[0, 8], {1, 2, 1}, e1[1] + e1[2] + e1[3], {1, 2}, {2, 3}];
ctrl["order-0 constant c^1_{12}(0) altered by 1: at n = e1 + e2 + e3 the pairs (1,2) and (2,3) disagree (" <> ToString[c0r[[2]]] <> " nonzero rational coordinates)", c0r[[1]]];
c1r = ctrlCase[e1[3], {1, 2, 4}, e1[1] + e1[2] + e1[3], {1, 2}, {1, 3}];
ctrl["order-1 constant D_3 c^4_{12}(0) altered by 1: at n = e1 + e2 + e3 the pairs (1,2) and (1,3) disagree (" <> ToString[c1r[[2]]] <> " nonzero rational coordinates)", c1r[[1]]];
c2r = Module[{cc = alterC[e1[3] + e1[5], {1, 2, 6}], n = e1[1] + e1[2] + e1[3] + e1[5], v1, v2, dif},
   v1 = recur[Tc, cc, n, {1, 2}]; v2 = recur[Tc, cc, n, {3, 5}]; dif = v1 - v2;
   {exactQ[dif] && AnyTrue[Flatten[dif], # != 0 &], Count[Flatten[dif], x_ /; ExactNumberQ[x] && x != 0]}];
ctrl["order-2 constant D_3 D_5 c^6_{12}(0) altered by 1: at n = e1 + e2 + e3 + e5 the pairs (1,2) and (3,5) disagree (" <> ToString[c2r[[2]]] <> " nonzero rational coordinates)", c2r[[1]]];
chk["(the unaltered constants) the same three comparisons agree, with exact rational values", Module[{n3 = e1[1] + e1[2] + e1[3], n4 = e1[1] + e1[2] + e1[3] + e1[5], a, b, c, d1, d2},
   a = recur[Tc, cD, n3, {1, 2}]; b = recur[Tc, cD, n3, {2, 3}]; c = recur[Tc, cD, n3, {1, 3}]; d1 = recur[Tc, cD, n4, {1, 2}]; d2 = recur[Tc, cD, n4, {3, 5}];
   exactQ[{a, b, c, d1, d2}] && a === b && a === c && d1 === d2]];

section["S5  numerics (NUM): J^OP at the points, Part B's rows, predicted sizes, the choice of the points"];
prec = 160; wN = N[Exp[2 Pi I/120], prec + 20];
Tnum = Association[KeyValueMap[#1 -> N[#2 . (wN^Range[0, 31]), prec] &, Tc]];
MinvN = N[Minv /. w -> wN, prec];
nfact[n_] := Times @@ (n!);
Jdeg[x_, d_] := Total[Table[Tnum[n] monom[x, n]/nfact[n], {n, nDeg[[d + 1]]}]];   (* 9-vector: the degree-d part at x *)
v1 = {1/3 + I/5, -2/7 + I/4, 1/2 - I/6, -1/5 - I/3, 2/9 + I/7, -1/4 + I/3, 3/8 - I/5, -1/6 + 2 I/7};
v2 = {-1/4 + I/6, 1/3 + I/7, -1/5 - I/4, 2/7 + I/3, -1/2 + I/5, 1/6 - I/3, -1/7 + I/2, 2/5 - I/9};
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
BrowEx[m_, h_, z_] := Join[{Exp[I Pi h m] Gf[-h, 0]/(30 z)}, Table[h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/30] Gf[1 - h, t[[1]]/30], {t, iotaB[[c]]}]/30, {c, 8}]];
Bn = Table[N[BrowEx[m, hB, zB], prec], {m, chosen}];
devB = Max[Table[Max[Abs[Bn[[r]] - Bclosed[[r]]]]/Max[Abs[Bn[[r]]]], {r, 9}]];
Print["  Part B's recipe at 160 digits against its stored Bclosed (40 digits): max relative deviation ", sf[devB]];
chk["the recipe (G(s, b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s))) reproduces Part B's stored Bclosed to 1e-35 relative, all nine rows", devB < 10^-35];
sizesAt[tau_] := Module[{x = MinvN . N[tau, prec], Jd, Pd},
   Jd = Table[Jdeg[x, d], {d, 0, 4}];
   Pd = Table[Bn[[r]] . Jd[[d + 1]], {r, 9}, {d, 0, 4}];
   {Jd, Table[Abs[Pd[[r, d + 1]]/Pd[[r, 1]]], {r, 9}, {d, 1, 4}], Pd}];
chk["the degree-0 part of B_r . J^OP is Pi_r(0) = z B_{r,0} and the degree-1 part is sum_c B_rc tau_c (all rays, at tau = 1e-9 v1; relative 1e-140)",
  Module[{s = sizesAt[10^-9 v1]}, Max[Table[Abs[s[[3, r, 1]] - zB Bn[[r, 1]]]/Abs[zB Bn[[r, 1]]] + Abs[s[[3, r, 2]] - Bn[[r, 2 ;; 9]] . (10^-9 v1)]/Abs[Bn[[r, 2 ;; 9]] . (10^-9 v1)], {r, 9}]] < 10^-140]];
Print["  predicted sizes s_d = |Pi_r,d(tau)|/|Pi_r(0)| (d = 1..4), min and max over the nine rays, and the separation max_r s_{d+1}/s_d:"];
scales = {10^-10, 3 10^-10, 10^-9, 3 10^-9, 10^-8};
sepTab = Table[Module[{s = sizesAt[sc vv][[2]], sepr},
     sepr = Max[Table[s[[r, d + 1]]/s[[r, d]], {r, 9}, {d, 1, 3}]];
     Print["    ", If[vv === v1, "v1", "v2"], " x ", sf[sc], ": s_1 in [", sf[Min[s[[All, 1]]]], ", ", sf[Max[s[[All, 1]]]], "], s_2 in [", sf[Min[s[[All, 2]]]], ", ", sf[Max[s[[All, 2]]]],
      "], s_3 in [", sf[Min[s[[All, 3]]]], ", ", sf[Max[s[[All, 3]]]], "], s_4 in [", sf[Min[s[[All, 4]]]], ", ", sf[Max[s[[All, 4]]]], "];  max s_{d+1}/s_d = ", sf[sepr]];
     {vv, sc, sepr, Min[s[[All, 4]]]}], {vv, {v1, v2}}, {sc, scales}];
(* the rule fixed in advance: tau1 = 3e-10 v1, tau2 = 3e-9 v2, provided the orders separate there by at least 1e4 per degree on every ray and
   the D_4 threshold 1e-3 s_4 lies at least 1e8 above the quadrature floor 1e-58 *)
sc1 = 3 10^-10; sc2 = 3 10^-9;
tau1 = sc1 v1; tau2 = sc2 v2;
sz1 = sizesAt[tau1]; sz2 = sizesAt[tau2];
sep1 = Max[Table[sz1[[2, r, d + 1]]/sz1[[2, r, d]], {r, 9}, {d, 1, 3}]]; sep2 = Max[Table[sz2[[2, r, d + 1]]/sz2[[2, r, d]], {r, 9}, {d, 1, 3}]];
Print["  chosen: tau1 = 3e-10 v1 (|tau1|_max = ", sf[Max[Abs[tau1]]], "), tau2 = 3e-9 v2 (|tau2|_max = ", sf[Max[Abs[tau2]]], ");  separations ", sf[sep1], ", ", sf[sep2]];
chk["the orders separate at both points: s_{d+1}/s_d <= 1e-4 for d = 1, 2, 3 on all nine rays", sep1 <= 10^-4 && sep2 <= 10^-4];
chk["the D_4 threshold 1e-3 s_4 is at least 1e8 above the quadrature floor 1e-58 at both points on all rays", 10^-3 Min[sz1[[2, All, 4]]] > 10^-50 && 10^-3 Min[sz2[[2, All, 4]]] > 10^-50];
Do[Print["  ray ", chosen[[r]], ": s_d at tau1 ", sf /@ sz1[[2, r]], ";  at tau2 ", sf /@ sz2[[2, r]]], {r, 9}];

section["S6  output"];
allOK = (nFail == 0 && nCtrlSeen == nCtrl);
note = "jop.wls (lr8m6/m6-jet): the Taylor polynomial at tau = 0 of total degree <= 4 of J^X = J^OP (nine components c = 0, [-1], [4], [3], [6], [5], [5'], [10], [10'] in this order), " <>
   "the solution of eq:QDEtau with the constants eq:E8cres (|G| = 120) and the 1-jet J(0) = z e_0, d_g J_c(0) = delta_gc, at z = -10/7 + i/7 (nu = 1).  " <>
   "Computed EXACTLY over Q(zeta_120) in the root coordinates x (tau = M x): Tx[n] = {D^n J_c(0)}_c for the multi-indices n of degree <= 4 in x (exact in data/jop-exact.m as " <>
   "coefficient vectors in the power basis w^0..w^31; here numerically at 160 digits).  J_c(tau) = sum_n Tx[n]_c x^n/n! with x = Minv tau.  Consistency of the recursion checked exactly at " <>
   "degrees 3 and 4.  Bn = Part B's rows by its recipe at h = -140/101 - 14 i/101 (tau-columns), 160 digits.  tau1, tau2 = the points of the jet check; Jdeg1, Jdeg2 = the degree-d parts " <>
   "(d = 0..4) of the nine components at tau1, tau2; s1, s2 = |sum_c B_rc J_c,d|/|Pi_r(0)|, d = 1..4, per ray.  NUM where numerical.";
res = <|"status" -> If[allOK, "DONE (exact recursion and consistency; numerics NUM)", "FAILED"], "note" -> note,
   "scripts" -> <|"jop.wls" -> sha[ME]|>, "inputs" -> <|fGd -> hGd, fRays -> hRays|>,
   "z" -> zB, "h" -> hB, "sectors" -> classNames, "multiIndices" -> Flatten[nDeg, 1], "Tx" -> Normal[Tnum], "Minv" -> Minv,
   "rays" -> chosen, "Bn" -> Bn, "v1" -> v1, "v2" -> v2, "tau1" -> tau1, "tau2" -> tau2,
   "Jdeg1" -> sz1[[1]], "Jdeg2" -> sz2[[1]], "s1" -> sz1[[2]], "s2" -> sz2[[2]], "Pdeg1" -> sz1[[3]], "Pdeg2" -> sz2[[3]],
   "consistency" -> Normal[consist], "checks" -> {nPass, nFail, nCtrl, nCtrlSeen}, "seconds" -> Round[AbsoluteTime[] - T0, 0.1]|>;
If[allOK, Global`pkgPut[res, outOK]; Global`pkgPut[<|"note" -> "exact x-Taylor coefficients of J^OP (see data/jop.m): Tx[n] = 9 x 32 rational matrix, row c = coefficient vector of D^n J_c(0) in the basis w^0..w^31 of Q(zeta_120)",
     "Tx" -> Normal[Tc], "status" -> "DONE"|>, outExact];
  Print["  written ", outOK, "  sha256 ", sha[outOK]]; Print["  written ", outExact, "  sha256 ", sha[outExact]],
  Global`pkgPut[res, outFail]; Print["  FAILED: written ", outFail]];

section["SUMMARY"];
Print["  checks: ", nPass, " PASS lines (", nPass - nCtrlSeen, " checks + ", nCtrlSeen, " detected controls), ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  peak memory ", Round[MaxMemoryUsed[]/10^6], " MB"];
If[allOK, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
