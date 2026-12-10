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
(* rev6-a.wls -- agent v-rev6 (adversarial rigour review of workflow 6 = lr8m6, E8 = 2I, Iritani form), 18 Oct 2026.
   INDEPENDENT EXACT RE-CHECK of the assembled E8 main theorem, with code written from scratch for this review.  It reads NONE of
   k8-lib.wl, asm-lib.wl, m6-B/data/B.m, m6-K/data/K.m, m6-asm/data/asm.m (only S11, at the very end, compares with B.m, K.m and asm.m).
   RAW INPUTS (read only; full sha256 checked BEFORE a file is read; a mismatch stops the script):
     P/scripts/data/e8/e8-group-data.m                  the character table (Q(zeta_120)), ages, centralisers, nodeChar, Cart, Galois action
     P/work/eki/data/e8lg-rays.m                        Part B: the nine rays and the insertions iotaB on C_30
     P/work/route2e8/o2/s215/data/e8-s215.m             R(q) from the certified run (O2)
     P/work/route2e8/lr8/b2/e8-M.m                      the Laurent table of M (C, W, R) and M; P/work/route2e8/lr8d4/d12/data/d12.m (M, R)
     P/work/eki/data/e8lg-fix.m                         the fixed-point data of K0: weights, lamP, lamC, phiC
     P/cluster/e8-pilots/e8-k1x/.../e8k1x-result.m      the exact M_K and the fibre characters of the R_rho (K1X)
     P/work/eki/data/e8lg-frame.m                       the stored framings and pairings: COMPARED with, never used to build
   FIELD (my own presentation).  Q(sqrt5, i) = Q(theta), theta = i + sqrt5, minimal polynomial th^4 - 8 th^2 + 36; elements are polynomials of
     degree <= 3 in the symbol th (reduction modulo that polynomial); i = (th^3 - 2 th)/12, sqrt5 = (14 th - th^3)/12; the Galois group acts by
     th -> +-th, +-th' with th' = 6/th = (8 th - th^3)/6.  (m6-K used Q(zeta_120)(q^{1/2}), Q(zeta_60)(q) and Q[s5, ii](q); m6-asm Q(zeta_20)(q).)
     No root of unity of order 5 or 10 is used: the insertions are combined into cosines by their symmetry a_n = a_{-n}, and cos(pi r) for r in
     (1/2)Z u (1/3)Z u (1/5)Z is an exact table (verified by RootReduce).
   REDUCTIONS.  The Gamma-reflection reductions are my hand formulas (REPORT section 3); their trigonometric steps are checked as exact Laurent
     identities here, the reflection formulas are classical, and the assembled formulas are checked NUMERICALLY against the Gamma-function
     matrices (80 digits).
   One PASS or FAIL line per check; a control is a false claim that must be refuted by a CERTIFIED nonzero (a reduced numerator different from 0
   over Q(theta)(q), or an exact integer/set inequality) or by a numerical violation stated with its size (> 1e-3).  Checks and controls are
   counted separately.  Exit 0 iff all checks pass and all controls are detected.  Writes nothing.
   Optional argument: the project folder (default [PROJECT]).  The workflow folder is the parent of this script's folder. *)

$HistoryLength = 0;
T00 = AbsoluteTime[];
nChkP = 0; nChkF = 0; nCtl = 0; nCtlD = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nChkP++, nChkF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctl[l_, d_] := Module[{ok = TrueQ[d]}, nCtl++; If[ok, nCtlD++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sec[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T00, 0.1], " s, ", Round[MaxMemoryUsed[]/2.^20], " MB]"]);
nt[x__] := Print["      ", x];
sci[x_] := Module[{y = Abs[N[x]], e}, If[y == 0, "0 (to " <> ToString[Round[Accuracy[x]]] <> " digits)", e = Floor[Log10[y]]; ToString[Round[y/10^e, 0.01]] <> "e" <> ToString[e]]];
me = StringReplace[First[$ScriptCommandLine], "\\" -> "/"];
myDir = StringReplace[DirectoryName[me], "\\" -> "/"]; If[StringEndsQ[myDir, "/"], myDir = StringDrop[myDir, -1]];
wfDir = StringReplace[Global`pkgParentDirectory[myDir], "\\" -> "/"];
PROJ = If[Length[$ScriptCommandLine] >= 2 && StringQ[$ScriptCommandLine[[2]]] && Global`pkgDirectoryQ[$ScriptCommandLine[[2]]],
   StringReplace[$ScriptCommandLine[[2]], "\\" -> "/"], Global`pkgVProj];
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
Print["rev6-a.wls  ", DateString[], "   Mathematica ", $VersionNumber, "   script sha256 ", sha[me]];
Print["  project ", PROJ, ";  workflow folder ", wfDir];

(* ======================================================================================================================== *)
sec["S0  inputs (sha256 checked before reading) and the field Q(theta)"];
inF = {
   {"gd", "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"rays", "/work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   {"s215", "/work/route2e8/o2/s215/data/e8-s215.m", "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"},
   {"Mb2", "/work/route2e8/lr8/b2/e8-M.m", "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d"},
   {"d12", "/work/route2e8/lr8d4/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   {"fix", "/work/eki/data/e8lg-fix.m", "e7a607f613e6d80d3f9bde170ac273e8daec4d2b699a2e4eb4629f6826bd6306"},
   {"k1x", "/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-result.m", "00f05639ee24fe523d21d14a54be79ce2fe1de81d8705d4b246da98410300100"},
   {"frame", "/work/eki/data/e8lg-frame.m", "70b9019197ea7c2ef2a6e9350ed7f3d9381c7cefeabcdbc322e1d6e120388928"}};
hNow = Table[sha[PROJ <> e[[2]]], {e, inF}];
Do[chk["S0: sha256 of P" <> inF[[i, 2]] <> " = " <> StringTake[inF[[i, 3]], 12] <> "... (the file the chain used; checked before reading)", hNow[[i]] === inF[[i, 3]]], {i, Length[inF]}];
If[hNow =!= inF[[All, 3]], Print["FAIL  S0: an input differs from its bound sha256: STOP before reading any input"]; nChkF++;
  Print["SOME CHECKS FAILED"]; Exit[1]];
ctl["S0: the binding is not vacuous: the group data file does not have the sha256 bound to e8lg-rays.m (exact string inequality)", hNow[[1]] =!= inF[[2, 3]]];
inP = Association[Table[e[[1]] -> PROJ <> e[[2]], {e, inF}]];
gd = Association[Global`pkgGet[inP["gd"]]]; rayD = Association[Global`pkgGet[inP["rays"]]]; s215 = Global`pkgGet[inP["s215"]]; mb2 = Global`pkgGet[inP["Mb2"]]; d12 = Global`pkgGet[inP["d12"]];
fix = Association[Global`pkgGet[inP["fix"]]]; k1x = Association[Global`pkgGet[inP["k1x"]]]; fr = Association[Global`pkgGet[inP["frame"]]];

(* the field: th = i + sqrt5 *)
mth = th^4 - 8 th^2 + 36;
fRed[p_] := Expand[PolynomialRemainder[Expand[p], mth, th]];
iiT = (th^3 - 2 th)/12; s5T = (14 th - th^3)/12; thP = (8 th - th^3)/6;
badQ[x_] := ! FreeQ[x, Complex | Pi | E | Gamma | HarmonicNumber | PolyGamma | Sin | Cos | Cot | hh | nu | zz | z | w] ||
   ! FreeQ[x, Power[_Integer | _Rational, _Rational]];
fZeroQ[x_] := Module[{t = Together[x]}, ! badQ[t] && fRed[Numerator[t]] === 0 && fRed[Denominator[t]] =!= 0];
fNonZeroQ[x_] := Module[{t = Together[x]}, ! badQ[t] && fRed[Numerator[t]] =!= 0 && fRed[Denominator[t]] =!= 0];
matZeroQ[m_] := AllTrue[Flatten[m], fZeroQ];
someNZ[m_] := AnyTrue[Flatten[m], fNonZeroQ];
(* the Galois automorphisms, applied to numerator and denominator separately (never a polynomial remainder of a rational function) *)
galS[x_] := Module[{t = Together[x /. th -> -thP]}, fRed[Numerator[t]]/fRed[Denominator[t]]];      (* sigma: sqrt5 -> -sqrt5, i fixed *)
galT[x_] := Module[{t = Together[x /. th -> thP]}, fRed[Numerator[t]]/fRed[Denominator[t]]];       (* tau: i -> -i, sqrt5 fixed *)
(* the canonical Q(q)-form of an element of Q(theta)(q) that lies in Q(q): multiply by the three conjugates of the denominator *)
toQq[x_] := Module[{t = Together[x], n, d, dc, nn, dd},
   If[badQ[t], Return[$Failed, Module]];
   n = fRed[Numerator[t]]; d = fRed[Denominator[t]]; If[d === 0, Return[$Failed, Module]];
   dc = fRed[(d /. th -> -th) (d /. th -> thP) (d /. th -> -thP)];
   nn = fRed[n dc]; dd = fRed[d dc];
   If[FreeQ[{nn, dd}, th] && dd =!= 0, Together[nn/dd], $Failed]];
(* conversion of data in Sqrt[5] and I to Q(theta): a substitution only (the zero tests reduce numerators; no remainder of a rational function) *)
toT[x_] := (x /. Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5T) /. Complex[a_, b_] :> a + b iiT;
thNum = Sqrt[5] + I;
chk["S0: field: th^4 - 8 th^2 + 36 is irreducible over Q; i = (th^3 - 2th)/12 and sqrt5 = (14 th - th^3)/12 satisfy i^2 = -1, sqrt5^2 = 5, i + sqrt5 = th; th = sqrt5 + i is a root (exact)",
  IrreduciblePolynomialQ[mth] && fRed[iiT^2 + 1] === 0 && fRed[s5T^2 - 5] === 0 && fRed[iiT + s5T - th] === 0 && Expand[mth /. th -> thNum] === 0];
(* run 1 compared galS[x] with === against expanded polynomials: galS returns (reduced numerator)/(integer), not expanded, so the
   structural test failed although the values agree; the comparisons are now zero tests (fZeroQ), the statement is unchanged *)
chk["S0: the Galois action: sigma (th -> -th') fixes i and negates sqrt5, tau (th -> th') negates i and fixes sqrt5, th th' = 6 (exact)",
  fZeroQ[galS[iiT] - iiT] && fZeroQ[galS[s5T] + s5T] && fZeroQ[galT[iiT] + iiT] && fZeroQ[galT[s5T] - s5T] && fRed[th thP - 6] === 0];
ctl["S0: the zero test is not vacuous: sqrt5 - 2 and q^2 + i q - 1 - (q + i)^2 are certified nonzero", fNonZeroQ[s5T - 2] && fNonZeroQ[q^2 + iiT q - 1 - (q + iiT)^2]];

(* cos(pi r) exactly, r with denominator 1, 2, 3 or 5 *)
cosQ[r_] := Module[{s = Mod[r, 2]}, If[s > 1, s = 2 - s];
   Which[s == 0, 1, s == 1, -1, s == 1/2, 0, s == 1/3, 1/2, s == 2/3, -1/2, s == 1/5, (1 + s5T)/4, s == 2/5, (s5T - 1)/4,
    s == 3/5, (1 - s5T)/4, s == 4/5, -(1 + s5T)/4, True, $Failed]];
cosTab = {0, 1/5, 1/3, 2/5, 1/2, 3/5, 2/3, 4/5, 1, 6/5, 4/3, 7/5, 3/2, 8/5, 5/3, 9/5};
chk["S0: the cosine table: cos(pi r) for the 16 residues r in (1/2)Z u (1/3)Z u (1/5)Z mod 2 equals the table value (exact, RootReduce with sqrt5 -> Sqrt[5])",
  AllTrue[cosTab, RootReduce[Cos[Pi #] - (cosQ[#] /. th -> thNum)] === 0 &]];
ctl["S0: the cosine table refuses cos(pi/10) (not in Q(sqrt5)) instead of returning a value", cosQ[1/10] === $Failed];

(* ======================================================================================================================== *)
sec["S1  the group data: the character table in Q(sqrt5), orthogonality, chi_V, the McKay graph, the Dynkin diagram, the Galois action"];
{classNames, irrNames, clSize, centOrd, invClass, dims, chiW, ages, nodeChar, cart, galCl, galIrr, cycW} =
  Lookup[gd, {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "nodeChar", "Cart", "galoisClass", "galoisIrrep", "cyclotomic"}];
redW[p_] := PolynomialRemainder[Expand[p], Cyclotomic[120, w], w];
s5W = 1 + 2 (w^24 + w^96);
chk["S1: the group data's cyclotomic polynomial is Phi_120; s5W = 1 + 2 (w^24 + w^96) squares to 5 mod Phi_120 and is the positive root at w = e^{2 pi i/120}",
  Expand[cycW - Cyclotomic[120, w]] === 0 && redW[s5W^2 - 5] === 0 && Re[N[s5W /. w -> Exp[2 Pi I/120], 30]] > 2 && Abs[Im[N[s5W /. w -> Exp[2 Pi I/120], 30]]] < 10^-25];
(* conversion w -> Q(sqrt5): a + b sqrt5 guessed numerically, then verified EXACTLY modulo Phi_120 *)
wToT[v_] := Module[{vn = N[v /. w -> Exp[2 Pi I/120], 40], vg = N[v /. w -> Exp[2 Pi I 7/120], 40], a, b},
   a = Round[Re[vn + vg]]/2; b = Round[Re[(vn - vg)/Sqrt[5]]]/2;
   If[redW[v - a - b s5W] === 0, fRed[a + b s5T], $Failed]];
chiT = Map[wToT, chiW, {2}];          (* rows irreps, columns classes *)
chk["S1: every character value is a + b sqrt5 with a, b in (1/2)Z, verified EXACTLY against the group data modulo Phi_120 (81 values)", FreeQ[chiT, $Failed] && FreeQ[chiT, iiT]];
chk["S1: row orthogonality sum_c |cl_c| chi_a(c) chi_b(c) = 120 delta_ab (the nine characters are the irreducible ones; all real)",
  Table[fRed[Sum[clSize[[c]] chiT[[a, c]] chiT[[b, c]], {c, 9}]], {a, 9}, {b, 9}] === 120 IdentityMatrix[9]];
chk["S1: column orthogonality sum_rho chi_rho(c) chi_rho(d) = |C(g_c)| delta_cd, and |C(g_c)| = 120/|cl_c|",
  Table[fRed[Sum[chiT[[a, c]] chiT[[a, d]], {a, 9}]], {c, 9}, {d, 9}] === DiagonalMatrix[centOrd] && centOrd === 120/clSize];
f1 = ages[[All, 1]]; f2 = ages[[All, 2]];
chiV = Table[If[c == 1, 2, fRed[2 cosQ[2 f1[[c]]]]], {c, 9}];
chk["S1: the age fractions satisfy f1 + f2 = 1 on the eight twisted sectors (all ages 1) and chi_2(g_c) = 2 cos(2 pi f1(c)) at all nine classes: V = 2 is the natural representation",
  ages[[1]] === {0, 0} && AllTrue[Rest[ages], Total[#] == 1 &] && chiT[[2]] === chiV];
ctl["S1: 2' is not the natural representation: chi_2'([5]) - 2 cos(2 pi/5) is certified nonzero", fNonZeroQ[chiT[[3, 6]] - chiV[[6]]]];
mck = Table[fRed[Sum[clSize[[c]] chiV[[c]] chiT[[a, c]] chiT[[b, c]], {c, 9}]/120], {a, 9}, {b, 9}];
affC = ArrayFlatten[{{{{2}}, {-UnitVector[8, 7]}}, {Transpose[{-UnitVector[8, 7]}], cart}}];
ordA = Join[{1}, nodeChar];
chk["S1: the McKay graph of V (mult of sigma in V (x) rho, computed from the characters) is integral and symmetric; in the order (1, nodeChar) it is 2 Id - (affine E8 Cartan matrix): the trivial character is joined only to V = 2 = nodeChar(7)",
  AllTrue[Flatten[mck], IntegerQ[#] && # >= 0 &] && mck === Transpose[mck] && mck[[ordA, ordA]] === 2 IdentityMatrix[9] - affC && mck[[1]] === UnitVector[9, 2] && nodeChar[[7]] == 2];
chk["S1: the nodes E1..E8 carry 2', 4', 6, 5, 4, 3, 2, 3'", irrNames[[nodeChar]] === {"2'", "4'", "6", "5", "4", "3", "2", "3'"}];
autD = Select[Permutations[Range[8]], cart[[#, #]] === cart &];
autM1 = Select[Permutations[Range[2, 9]], Function[pp, mck[[Join[{1}, pp], Join[{1}, pp]]] === mck]];
isoN = Select[Permutations[Range[2, 9]], mck[[#, #]] === 2 IdentityMatrix[8] - cart &];
chk["S1: the E8 Dynkin diagram has only the identity automorphism (8! tested); the McKay graph has none fixing the trivial character but the identity (8! tested); nodeChar is the ONLY isomorphism of the Dynkin graph onto the McKay graph minus 1 (8! tested)",
  autD === {Range[8]} && autM1 === {Range[2, 9]} && isoN === {nodeChar}];
ctl["S1: the automorphism search is not vacuous: the A7 chain (nodes 1..7) has its flip (2 automorphisms; exact count)",
  Length[Select[Permutations[Range[7]], cart[[Range[7], Range[7]]][[#, #]] === cart[[Range[7], Range[7]]] &]] == 2];
chk["S1: every class is self-inverse (invClass = identity), so rho^* = rho for all nine rho", invClass === Range[9]];
chk["S1: the Galois automorphism sigma (sqrt5 -> -sqrt5) permutes the classes by galoisClass and the irreducibles by galoisIrrep: sigma(chi_rho(g_c)) = chi_rho(g_galoisClass(c)) = chi_galoisIrrep(rho)(g_c); it exchanges [5] <-> [5'], [10] <-> [10'], 2 <-> 2', 3 <-> 3' and MOVES V",
  AllTrue[Flatten[Table[fZeroQ[galS[chiT[[r, c]]] - chiT[[r, galCl[[c]]]]] && fZeroQ[galS[chiT[[r, c]]] - chiT[[galIrr[[r]], c]]], {r, 9}, {c, 9}]], TrueQ] &&
   galCl === {1, 2, 3, 4, 5, 7, 6, 9, 8} && galIrr === {1, 3, 2, 5, 4, 6, 7, 8, 9}];

(* ======================================================================================================================== *)
sec["S2  the orbifold side: B in closed form from Part B's insertions (Lemma B2), det Xi, det B"];
rays = {0, 8, 10, 17, 18, 26, 35, 49, 51};
chk["S2: Part B's chosen rays are, in order, 0, 8, 10, 17, 18, 26, 35, 49, 51 (= the rows of R in e8-s215.m)", rayD["chosen"] === rays && s215["rows"] === rays];
iotaB = rayD["iotaB"];
chk["S2: every insertion is symmetric (a_n = a_{-n}) with integer coefficients, iota_[-1] = 1, and every monomial has |n|/30 = 1 - 2 f1(c)",
  iotaB[[1]] === {{0, 1}} && AllTrue[Range[8], Function[c, Sort[iotaB[[c]]] === Sort[{-#[[1]], #[[2]]} & /@ iotaB[[c]]] &&
      AllTrue[iotaB[[c]], IntegerQ[#[[2]]] && Abs[#[[1]]]/30 == 1 - 2 f1[[c + 1]] &]]]];
(* w^[m]_c = (-1)^m iota_c(e^{i pi m/30}) = (-1)^m sum_n a_n cos(pi n m/30) (the sine parts cancel by the symmetry) *)
wF = Table[fRed[(-1)^m Sum[t[[2]] cosQ[t[[1]] m/30], {t, iotaB[[c]]}]], {m, rays}, {c, 8}];
chk["S2: w^[m]_c = (-1)^m iota_c(e^{i pi m/30}) is computed in Q(sqrt5) for the nine rays (no refusal) and equals |C_c| cos(2 pi m f1(c))",
  FreeQ[wF, $Failed] && FreeQ[wF, iiT] && wF === Table[fRed[clSize[[c + 1]] cosQ[2 m f1[[c + 1]]]], {m, rays}, {c, 8}]];
XiB = Table[Prepend[-wF[[r]], 1], {r, 9}];
detXi = fRed[Det[XiB]];
nt["det Xi = ", detXi, " = ", If[IntegerQ[detXi], FactorInteger[detXi], "?"]];
chk["S2: det Xi = -279936000000 = -2^13 3^7 5^6 (Xi = rows (1, -w^[m]), m6-B's convention); det(D_k Xi) = det Xi/60^9 = -1/36000; sum of the m = 214",
  detXi === -279936000000 && detXi === -2^13 3^7 5^6 && detXi/60^9 === -1/36000 && Total[rays] == 214];
zS = 2 nu/hh;
Bsym = Table[With[{m = rays[[r]]}, If[c == 1, q^m Gamma[-hh/2]^2/(60 zS Gamma[-hh]),
     -q^m wF[[r, c - 1]] Gamma[f1[[c]] - hh/2] Gamma[f2[[c]] - hh/2]/(60 Gamma[-hh])]], {r, 9}, {c, 9}];
gG[s_, b_] := Gamma[Expand[(s + b)/2]] Gamma[Expand[(s - b)/2]]/(2 Gamma[Expand[s]]);
chk["S2: G(s, b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)) is even in b (so the roots of unity of the recipe combine into cosines)", gG[1 - hh, 3/10] === gG[1 - hh, -3/10]];
(* Part B's recipe: B_{m,0} = e^{i pi h m} G(-h,0)/(30 z), B_{m,c} = h e^{i pi (h-1) m} sum_n a_n e^{i pi n m/30} G(1-h, n/30)/30, e^{i pi (h-1) m} = (-1)^m q^m *)
recipe = Table[With[{m = rays[[r]]}, If[c == 1, q^m gG[-hh, 0]/(30 zS),
      hh (-1)^m q^m Sum[t[[2]] cosQ[t[[1]] m/30] gG[1 - hh, t[[1]]/30], {t, iotaB[[c - 1]]}]/30]], {r, 9}, {c, 9}] /. Gamma[1 - hh] -> -hh Gamma[-hh];
dRec = Map[fRed[Numerator[Together[#]]] &, recipe - Bsym, {2}];
chk["S2: Part B's Beta-integral recipe = the closed form B_{m,0} = q^m Gamma(rho)^2/(60 z Gamma(-h)), B_{m,c} = -q^m w^[m]_c Gamma(rho+f1) Gamma(rho+f2)/(60 Gamma(-h)) in all 81 entries (Gamma symbols independent; Gamma(1-h) = -h Gamma(-h))",
  dRec === ConstantArray[0, {9, 9}]];
chk["S2: non-vacuity: nonzero entries of B per column (9, 9, 5, 9, 9, 9, 9, 9, 9)", Table[Count[Bsym[[All, c]], x_ /; x =!= 0], {c, 9}] === {9, 9, 5, 9, 9, 9, 9, 9, 9}];
Gdiag = Join[{Gamma[-hh/2]^2/zS}, Table[Gamma[f1[[c]] - hh/2] Gamma[f2[[c]] - hh/2], {c, 2, 9}]];
chk["S2: B = Gamma(-h)^-1 D_q D_k Xi G with D_q = diag(q^m), D_k = (1/60) Id, G = diag(Gamma(rho)^2/z, Gamma(rho+f1) Gamma(rho+f2)) (81 entries)",
  Map[fRed[Numerator[Together[#]]] &, Bsym - (1/Gamma[-hh]) DiagonalMatrix[q^rays] . (IdentityMatrix[9]/60) . XiB . DiagonalMatrix[Gdiag], {2}] === ConstantArray[0, {9, 9}]];
detBclosed = -q^214 Gamma[-hh/2]^2 Product[Gamma[f1[[c]] - hh/2] Gamma[f2[[c]] - hh/2], {c, 2, 9}]/(36000 zS Gamma[-hh]^9);
chk["S2: det B = -q^214 Gamma(rho)^2 prod_c Gamma(rho+f1) Gamma(rho+f2)/(36000 z Gamma(-h)^9) (multilinearity of the factorised form; exact)",
  fRed[Numerator[Together[(1/Gamma[-hh])^9 q^214 detXi/60^9 (Times @@ Gdiag) - detBclosed]]] === 0];
chk["S2: the zero set of det B in Re h < 0 is empty: its factors are a nonzero rational, q^214, 1/z = h/(2 nu), Gamma(f - h/2) with f >= 0 (positive real part of the argument), and 1/Gamma(-h)^9 (Gamma(-h) finite, Re(-h) > 0)",
  Module[{fl = FactorList[detBclosed /. Gamma[x_] :> gA[Expand[x]]]},
   AllTrue[fl[[All, 1]], (NumericQ[#] && # != 0) || MatchQ[#, q | hh | nu | gA[_]] &] &&
    AllTrue[Cases[fl, {gA[x_], e_} :> {x, e}], (#[[2]] > 0 && Coefficient[#[[1]], hh] == -1/2 && (#[[1]] /. hh -> 0) >= 0) || (#[[1]] === -hh && #[[2]] == -9) &] &&
    Cases[fl, {q, e_} :> e] === {214} && Cases[fl, {hh, e_} :> e] === {1} && Cases[fl, {nu, e_} :> e] === {-1}]];

(* ======================================================================================================================== *)
sec["S3  the orbifold-side reduction (B Gamma_X)/F = OP in q (hand formula), its exact trigonometric step, and the numerical check"];
OP = Table[With[{m = rays[[r]]}, (-2 q^(m + 1)/30) If[c == 1, 1, wF[[r, c - 1]]]/(q^2 - chiV[[c]] q + 1)], {r, 9}, {c, 9}];
chk["S3 (exact step of the hand reduction): sin pi(f - h/2) sin pi(f + h/2) = (q^2 - 2 cos(2 pi f) q + 1)/(4q) as a Laurent identity in e = e^{i pi f}, v = q^{1/2}",
  Together[((ee/v - v/ee)/(2 I)) ((ee v - 1/(ee v))/(2 I)) - (v^4 - (ee^2 + ee^-2) v^2 + 1)/(4 v^2)] === 0];
chk["S3 (exact step): the reflection pairs: (f1 - h/2) + (f2 + h/2) = 1 and (f2 - h/2) + (f1 + h/2) = 1 for the eight twisted sectors; at c = 0: Gamma(-h/2) Gamma(1 + h/2) = -pi/sin(pi h/2), sin^2(pi h/2) = -(q - 1)^2/(4q)",
  AllTrue[Rest[ages], Total[#] == 1 &] && Together[((v - 1/v)/(2 I))^2 + (v^2 - 1)^2/(4 v^2)] === 0];
toN[x_] := x /. th -> thNum;
numB[h0_] := N[toN[Bsym] /. {hh -> h0, nu -> 1, q -> Exp[I Pi h0]}, 90];
numGX[h0_] := N[DiagonalMatrix[Join[{Gamma[1 + h0/2]^2}, Table[Gamma[f1[[c]] + h0/2] Gamma[f2[[c]] + h0/2] (h0/2), {c, 2, 9}]]], 90];
numF[h0_] := N[Pi^2 h0/(2 Gamma[-h0]), 90];
rowRel[a_, b_] := Max[Table[Max[Abs[a[[i]] - b[[i]]]]/Max[Abs[b[[i]]]], {i, Length[b]}]];
hT = {-31/100 + 27 I/100, -7/10 - I/5, -3/2 + 3 I/10};
devOP = Table[rowRel[numB[h0] . numGX[h0], numF[h0] N[toN[OP] /. q -> Exp[I Pi h0], 90]], {h0, hT}];
nt["row-relative |B Gamma_X - F OP| at h = ", hT, ": ", sci /@ devOP];
chk["S3: B Gamma_X = F OP numerically (Gamma functions, 90 digits) at three h with Re h < 0: row-relative < 1e-60", Max[devOP] < 10^-60];
ctl["S3: with chi_V(g_c) replaced by -chi_V(g_c) in the denominators the numerical check fails (row-relative > 1e-3)",
  Module[{op2 = Table[(-2 q^(rays[[r]] + 1)/30) If[c == 1, 1, wF[[r, c - 1]]]/(q^2 + chiV[[c]] q + 1), {r, 9}, {c, 9}], d},
   d = rowRel[numB[hT[[1]]] . numGX[hT[[1]]], numF[hT[[1]]] N[toN[op2] /. q -> Exp[I Pi hT[[1]]], 90]]; nt["violation ", sci[d]]; d > 10^-3]];
numRec[h0_] := N[toN[recipe] /. {hh -> h0, nu -> 1, q -> Exp[I Pi h0]}, 90];
chk["S2/S3 (numerical form of the S2 identity): the recipe = the closed form at h1 to 1e-60 (row-relative)", rowRel[numRec[hT[[1]]], numB[hT[[1]]]] < 10^-60];
ctl["S2: the closed form with the rows of the rays 0 and 10 exchanged misses the recipe (row-relative > 1e-3)",
  Module[{d = rowRel[numRec[hT[[1]]], numB[hT[[1]]][[{3, 2, 1, 4, 5, 6, 7, 8, 9}]]]}, nt["violation ", sci[d]]; d > 10^-3]];
ctl["S2: the closed form with the row of the ray 8 replaced by its Galois conjugate (sqrt5 -> -sqrt5) misses the recipe (row-relative > 1e-3)",
  Module[{bs = ReplacePart[Bsym, 2 -> Map[galS, Bsym[[2]]]], d}, d = rowRel[numRec[hT[[1]]], N[toN[bs] /. {hh -> hT[[1]], nu -> 1, q -> Exp[I Pi hT[[1]]]}, 90]];
   nt["violation ", sci[d]]; d > 10^-3]];

(* ======================================================================================================================== *)
sec["S4  the large-radius side: R of O2, M from its Laurent table, and LR = (R M Gamma_Z D)/F in q (hand formula)"];
Rq = s215["R"] /. qQ -> q;
chk["S4: R of e8-s215.m (the certified run, qQ -> q) = R of d12.m (81 entries); det R = -4 q^210; the columns of R are the thimble labels 1, 2, 2', 3, 3', 4, 4', 5, 6",
  Expand[Rq - d12["R"]] === ConstantArray[0, {9, 9}] && Expand[Det[Rq]] === -4 q^210 && s215["columns"] === irrNames];
pts = fix["pts"]; wts = pts[[All, 3]]; jj = -wts[[All, 1]]/2;
chk["S4: the seven isolated fixed points E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8 have tangent weights/nu (-2j, 2j+2), j = 1, 2, 1, 2, 3, 4, 1 (e8lg-fix.m)",
  pts[[All, 1]] === {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"} && jj === {1, 2, 1, 2, 3, 4, 1} && wts === Table[{-2 j, 2 j + 2}, {j, jj}] &&
   fix["weights"] === nu wts];
Cpt = mb2["C"]; Wb = mb2["W"]; Rb = mb2["R"];
chk["S4: the Laurent table of M (LR8/b2): C (9 x 7) and W in Z[q, 1/q], R_b = 0 except R_b(6) = 2i q^16; rows = the thimble labels, columns = the localised basis",
  Dimensions[Cpt] == {9, 7} && AllTrue[Flatten[{Cpt, Wb}], Module[{t = Together[#]}, PolynomialQ[Numerator[t], q] && MatchQ[Denominator[t], 1 | q | q^_Integer] &&
       AllTrue[CoefficientList[Numerator[t], q], IntegerQ]] &] && Rb === {0, 0, 0, 0, 0, 0, 0, 0, 2 I q^16} &&
   mb2["rows"] === irrNames && mb2["columns"] === {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8", "1_C", "omega_C"}];
Mform = Table[Which[c <= 7, Cpt[[b, c]] Gamma[jj[[c]] hh] Gamma[-(jj[[c]] + 1) hh]/(zz Gamma[-hh]), c == 8, (2 Wb[[b]] HarmonicNumber[-1 - hh] + Pi Rb[[b]])/zz, True, Wb[[b]]],
   {b, 9}, {c, 9}];
chk["S4: d12's M = b2's M = the form C_bp G_p/z, (2 W_b H_{-1-h} + pi R_b)/z, W_b built from the Laurent table, G_p = Gamma(j h) Gamma(-(j+1) h)/Gamma(-h) (81 entries, exact)",
  Expand[d12["M"] - Mform] === ConstantArray[0, {9, 9}] && Expand[mb2["M"] - Mform] === ConstantArray[0, {9, 9}]];
RbT = toT /@ Rb;
MGDF = Table[Which[c <= 7, 4 q^(2 jj[[c]] + 1) Cpt[[b, c]]/((q^(2 jj[[c]]) - 1) (q^(2 jj[[c]] + 2) - 1)),
     c == 8, 4 q (q^2 + 1) Wb[[b]]/(q^2 - 1)^2 - 2 iiT q RbT[[b]]/(q^2 - 1), True, -2 iiT q Wb[[b]]/(q^2 - 1)], {b, 9}, {c, 9}];
LR = Rq . MGDF;
chk["S4 (exact steps of the hand reduction): sin(-pi j h) sin(pi (j+1) h) = (q^{2j}-1)(q^{2j+2}-1)/(4 q^{2j+1}) for j = 1..4; cot(pi h) = i(q^2+1)/(q^2-1); -(2 W cot(pi h) + R)/sin(pi h) = 4q(q^2+1)W/(q^2-1)^2 - 2iqR/(q^2-1); -W/sin(pi h) = -2iqW/(q^2-1)",
  Module[{sn, cs, wx, rx}, sn[k_] := (q^k - q^-k)/(2 I); cs[k_] := (q^k + q^-k)/2;
   AllTrue[Range[4], Together[sn[-#] sn[# + 1] - (q^(2 #) - 1) (q^(2 # + 2) - 1)/(4 q^(2 # + 1))] === 0 &] && Together[cs[1]/sn[1] - I (q^2 + 1)/(q^2 - 1)] === 0 &&
    Together[-(2 wx cs[1]/sn[1] + rx)/sn[1] - (4 q (q^2 + 1) wx/(q^2 - 1)^2 - 2 I q rx/(q^2 - 1))] === 0 && Together[-wx/sn[1] + 2 I q wx/(q^2 - 1)] === 0]];
numGZ[h0_] := Module[{g = DiagonalMatrix[Join[Table[Gamma[1 + wts[[p, 1]] h0/2] Gamma[1 + wts[[p, 2]] h0/2], {p, 7}], {Gamma[1 + h0], Gamma[1 + h0]}]]},
   N[ReplacePart[g, {9, 8} -> -h0 HarmonicNumber[h0] Gamma[1 + h0]], 90]];          (* -(2/z) H_h Gamma(1+h), 2/z = h at nu = 1 *)
numD[h0_] := N[DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, 1, Pi h0/2}], 90];
numM[h0_] := N[Mform /. {hh -> h0, zz -> 2/h0, q -> Exp[I Pi h0]}, 90];
numRM[h0_] := N[(Rq /. q -> Exp[I Pi h0]) . numM[h0], 90];
devLR = Table[rowRel[numRM[h0] . numGZ[h0] . numD[h0], numF[h0] N[toN[LR] /. q -> Exp[I Pi h0], 90]], {h0, hT}];
nt["row-relative |R M Gamma_Z D - F LR| at the three h: ", sci /@ devLR];
chk["S4: (R M) Gamma_Z D = F LR numerically at three h: row-relative < 1e-60", Max[devLR] < 10^-60];
GZst = (fr["GammaZ"] /. z -> 2 nu/hh) /. nu -> 1;
chk["S4: my Gamma_Z (with the entry -(2/z) H_h Gamma(1 + h)) equals the stored Gamma_Z of e8lg-frame.m numerically at h1 (nu = 1; 1e-60)",
  rowRel[numGZ[hT[[1]]], N[GZst /. hh -> hT[[1]], 90]] < 10^-60];

(* ======================================================================================================================== *)
sec["S5  ch_Z from the fixed-point data; ch_X from the characters; M_K and its localisation consistency with K1X's fibre characters"];
lamP = fix["lamP"]; lamC = fix["lamC"]; degC = fix["phiC"][[All, 2]];
chk["S5: the degrees on C = E_3 are d_k = delta_k3 (phiC) and lamC = (20, 40, 60, 48, 36, 24, 12, 30), (lamC)_3 = 60", degC === UnitVector[8, 3] && lamC === {20, 40, 60, 48, 36, 24, 12, 30}];
chZq = Join[Table[Append[q^(-#) & /@ lamP[[p]], 1], {p, 7}], {Append[q^(-#) & /@ lamC, 1]}, {Append[Table[2 iiT degC[[k]] q^(-lamC[[k]]), {k, 8}], 0]}];
chZst = ((fr["chZ"] /. z -> 2 nu/hh) /. Power[E, y_] :> q^Together[y/(I Pi hh)]);
Dsym = DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, 1, Pi hh/(2 nu)}];
chk["S5: D chZq (my ch_Z, D = diag(1, ..., 1, pi/z)) = the stored ch_Z of e8lg-frame.m (exact, 81 entries)",
  Together[Dsym . Map[Expand, chZq /. th -> thNum, {2}] - chZst] === ConstantArray[0, {9, 9}]];
chX = Transpose[chiT];       (* (ch_X)_{c, rho} = chi_rho(g_c^-1) = chi_rho(g_c) *)
chk["S5: ch_X = the stored ch_X (chXw) of e8lg-frame.m: each stored entry is verified EXACTLY modulo Phi_120 to be my entry a + b sqrt5 (81 entries)",
  AllTrue[Flatten[Table[wToT[fr["chXw"][[c, r]]] === chX[[c, r]], {c, 9}, {r, 9}]], TrueQ]];
MK = k1x["MK"];
mkCols = Table[If[rr == 1, UnitVector[9, 9], Module[{k = First[FirstPosition[nodeChar, rr]]},
     q^({7, 26, 45, 34, 23, 12, 1, 16}[[k]]) UnitVector[9, k] + ({0, q^-1, q^-7, q^-10 + q^-2, q^-10 + q^-6, q^-11 + q^-9 + q^-3, q^-12 + q^-8 + q^-6,
         q^-12 + q^-10 + q^-8 + q^-4, q^-13 + q^-11 + q^-9 + q^-7 + q^-5}[[rr]]) UnitVector[9, 9]]], {rr, 9}];
chk["S5: M_K of K1X has the stated columns: O_1 -> O_Z, O_rho -> q^{s_rho} O(phi_k(rho)) + (sum of q^{-d_j}) O_Z, with the monomials q^7, q^26, q^45, q^34, q^23, q^12, q, q^16 in the rows O(phi_1..8) at the columns nodeChar (brief 1.5)",
  Together[MK - Transpose[mkCols]] === ConstantArray[0, {9, 9}] && k1x["test"] === False];
chAt = k1x["chAt"]; chRankC = k1x["chRankC"]; chDegC = k1x["chDegC"];
loc = Together[chZq . MK];
chk["S5: LOCALISATION CONSISTENCY of M_K with K1X's cluster data: (ch_Z M_K) at the seven points = the fibre characters chAt of the R_rho, at 1_C = chRankC, at omega_C/(2i) = chDegC (exact)",
  Together[loc[[1 ;; 7]] - chAt] === ConstantArray[0, {7, 9}] && Together[loc[[8]] - chRankC] === ConstantArray[0, 9] &&
   AllTrue[loc[[9]]/(2 iiT) - chDegC, fZeroQ]];
ctl["S5: M_K with the columns 3 and 3' exchanged contradicts the fibre characters (certified nonzero)", someNZ[(chZq . MK[[All, {1, 2, 3, 5, 4, 6, 7, 8, 9}]])[[1 ;; 7]] - chAt]];

(* ======================================================================================================================== *)
sec["S6  THE ASSEMBLED IDENTITY (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X, i.e. LR chZq M_K = OP ch_X, in Q(theta)(q)"];
LRc = Map[Together, LR . chZq, {2}];
lhs = Map[Together, LRc . MK, {2}]; rhs = Map[Together, OP . chX, {2}];
idOK = Table[fZeroQ[lhs[[i, j]] - rhs[[i, j]]], {i, 9}, {j, 9}];
nt["identity entries verified: ", Count[Flatten[idOK], True], " of 81"];
chk["S6: THE IDENTITY holds in all 81 entries (numerators reduced modulo th^4 - 8 th^2 + 36; denominators nonzero)", Count[Flatten[idOK], True] == 81];
chk["S6: non-vacuity: all 81 entries of OP ch_X are certified nonzero", Count[Flatten[Map[fNonZeroQ, rhs, {2}]], True] == 81];
Pq = Map[toQq, LRc, {2}]; Qq = Map[toQq, rhs, {2}];
chk["S6: both sides lie in Q(q) (the conjugate-norm canonical form exists for all 81 entries of P := LR chZq and Q := OP ch_X)", FreeQ[{Pq, Qq}, $Failed]];
chk["S6: OP is in Q(sqrt5)(q) (fixed by tau) and not in Q(q) (an entry of the column [5] is moved by sigma: certified nonzero); LR is in Q(i)(q) (fixed by sigma) and not in Q(q) (moved by tau)",
  AllTrue[Flatten[OP], fZeroQ[# - galT[#]] &] && fNonZeroQ[OP[[2, 6]] - galS[OP[[2, 6]]]] && AllTrue[Flatten[LR], fZeroQ[# - galS[#]] &] && fNonZeroQ[LR[[1, 9]] - galT[LR[[1, 9]]]]];
exV = Factor[Qq[[1, 1]]];
nt["example (ray 0, rho = 1): OP ch_X = ", InputForm[exV]];
chk["S6: the example entry (ray 0, rho = 1) is Molien's -8 q (q^30 + 1)/((q^12 - 1)(q^20 - 1))", Together[Qq[[1, 1]] + 8 q (q^30 + 1)/((q^12 - 1) (q^20 - 1))] === 0];
ctl["S6: M_K with the columns 2 and 2' exchanged breaks the identity (certified nonzero)", someNZ[(LRc . MK[[All, {1, 3, 2, 4, 5, 6, 7, 8, 9}]])[[All, {2, 3}]] - rhs[[All, {2, 3}]]]];
ctl["S6: ch_X with the columns 3 and 3' exchanged breaks the identity (certified nonzero)", someNZ[lhs[[All, {4, 5}]] - (OP . chX[[All, {1, 2, 3, 5, 4, 6, 7, 8, 9}]])[[All, {4, 5}]]]];
ctl["S6: R(1) in place of R(q) breaks the identity (certified nonzero)", someNZ[((Rq /. q -> 1) . MGDF . chZq . MK)[[1 ;; 3]] - rhs[[1 ;; 3]]]];
ctl["S6: one Laurent coefficient of M changed (C_{1, E2&E1} = 1 -> q) breaks the identity (certified nonzero)",
  someNZ[(Rq . ReplacePart[MGDF, {1, 1} -> q MGDF[[1, 1]]] . chZq . MK)[[1]] - rhs[[1]]]];
ctl["S6: chZq with its omega_C entry 2i q^-60 replaced by 2 q^-60 breaks the identity (certified nonzero)",
  someNZ[(LR . ReplacePart[chZq, {9, 3} -> chZq[[9, 3]]/iiT] . MK)[[All, 9]] - rhs[[All, 9]]]];
ctl["S6: the lift of the ray 51 replaced by m = -9 (the same direction mu, q^51 -> q^-9) breaks the identity (certified nonzero)",
  someNZ[lhs[[9]] - (ReplacePart[OP, 9 -> q^-60 OP[[9]]] . chX)[[9]]]];
ctl["S6: the orbifold rows of the rays 0 and 10 exchanged (a ray-order mismatch with R) break the identity (certified nonzero)", someNZ[lhs[[1]] - (OP[[{3, 2, 1, 4, 5, 6, 7, 8, 9}]] . chX)[[1]]]];
ctl["S6: the Galois conjugate sqrt5 -> -sqrt5 applied to the orbifold side alone breaks the identity (certified nonzero)", someNZ[lhs[[2]] - (Map[galS, OP, {2}] . chX)[[2]]]];

(* ======================================================================================================================== *)
sec["S7  U_K computed: V := P^{-1} Q over Q(q); V = M_K; GL_9(Z[q, 1/q]); det q^164; the classical limit"];
detP = Factor[Together[Det[Pq]]];
nt["det P = ", InputForm[detP]];
chk["S7: det P is a nonzero element of Q(q) (P is invertible over Q(q))", detP =!= 0 && FreeQ[detP, th]];
tLS = AbsoluteTime[]; Vm = TimeConstrained[Map[Together, LinearSolve[Pq, Qq], {2}], 240, $Aborted];
nt["LinearSolve over Q(q): ", Round[AbsoluteTime[] - tLS, 0.1], " s"];
chk["S7: U_K = V = LinearSolve(P, Q) equals M_K in all 81 entries", Vm =!= $Aborted && Together[Vm - MK] === ConstantArray[0, {9, 9}]];
chk["S7: P M_K = Q over Q(q) (81 entries)", Together[Pq . MK - Qq] === ConstantArray[0, {9, 9}]];
lpQ[x_] := Module[{t = Together[x]}, PolynomialQ[Numerator[t], q] && MatchQ[Denominator[t], 1 | q | q^_Integer] && AllTrue[CoefficientList[Numerator[t], q], IntegerQ]];
chk["S7: V has integer Laurent polynomial entries, det V = q^164, V^{-1} has integer Laurent polynomial entries: V in GL_9(Z[q, 1/q])",
  Vm =!= $Aborted && AllTrue[Flatten[Vm], lpQ] && Together[Det[Vm]] === q^164 && AllTrue[Flatten[Together[Inverse[Vm]]], lpQ]];
chk["S7: classical limit: V(1) sends O_1 to O_Z and O_rho to O(phi_{k(rho)}) + (dim rho - 1) O_Z (Gonzalez-Sprinberg - Verdier)",
  Vm =!= $Aborted && Module[{v1 = Together[Vm] /. q -> 1}, v1[[All, 1]] === UnitVector[9, 9] &&
    AllTrue[Range[2, 9], v1[[All, #]] === UnitVector[9, First[FirstPosition[nodeChar, #]]] + (dims[[#]] - 1) UnitVector[9, 9] &]]];
posR4 = First[Flatten[Position[Rq[[4]], x_ /; x =!= 0, {1}, Heads -> False]]];
ctl["S7: with one nonzero entry of R (ray 17, column " <> ToString[posR4] <> ") multiplied by q (P' invertible), P' M_K != Q: the solution is not M_K (certified nonzero)",
  Module[{Rp = ReplacePart[Rq, {4, posR4} -> q Rq[[4, posR4]]], Pp}, Pp = Map[toQq, Map[Together, Rp . MGDF . chZq, {2}], {2}];
   FreeQ[Pp, $Failed] && Together[Det[Pp]] =!= 0 && AnyTrue[Flatten[Together[Pp . MK - Qq]], # =!= 0 &]]];

(* ======================================================================================================================== *)
sec["S8  symplecticity, directly: M_K(1/q)^T S_Z M_K(q) = S_X, S = F(-z)^T eta F(z)/c(z), c(z) = -4 pi^2/(z^2 q), my hand formulas"];
lamPx = Append[#, 0] & /@ lamP; lamCx = Append[lamC, 0]; degCx = Append[degC, 0];
pf[j_] := -q^(2 j + 2)/((q^(2 j) - 1) (q^(2 j + 2) - 1));
cTerm[v_, w2_] := q^(lamCx[[v]] - lamCx[[w2]] + 2) ((q^2 + 1) + (degCx[[w2]] - degCx[[v]]) (q^2 - 1))/(q^2 - 1)^2;
SZ = Table[Together[Sum[q^(lamPx[[p, v]] - lamPx[[p, w2]]) pf[jj[[p]]], {p, 7}] + cTerm[v, w2]], {v, 9}, {w2, 9}];
xd = Join[{1/(120 (1 - 1/q)^2)}, Table[1/(centOrd[[c]] (1 - chiV[[c]]/q + 1/q^2)), {c, 2, 9}]];
SX = Map[toQq, Transpose[chX] . DiagonalMatrix[xd] . chX, {2}];
chk["S8: S_Z (my localisation formula: the seven points and the curve C) = the stored chi_Z of e8lg-frame.m (81 entries)", Together[SZ - fr["chiZ"]] === ConstantArray[0, {9, 9}]];
chk["S8: S_X (the class sum, computed in Q(theta), lies in Q(q)) = the stored chi_X of e8lg-frame.m (81 entries)", FreeQ[SX, $Failed] && Together[SX - fr["chiX"]] === ConstantArray[0, {9, 9}]];
symp = Together[Transpose[MK /. q -> 1/q] . SZ . MK - SX];
chk["S8: M_K(1/q)^T S_Z M_K(q) = S_X in all 81 entries; with U = Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1} this IS U(-z)^T eta_Z U(z) = eta_X", symp === ConstantArray[0, {9, 9}]];
ctl["S8: M_K(q)^T in place of M_K(1/q)^T fails (exact nonzero rational function)", AnyTrue[Flatten[Together[Transpose[MK] . SZ . MK - SX]], # =!= 0 &]];
ctl["S8: the C-term without its degree part (the omega_C row of ch_Z dropped) fails (exact nonzero)",
  AnyTrue[Flatten[Together[Transpose[MK /. q -> 1/q] . Table[Sum[q^(lamPx[[p, v]] - lamPx[[p, w2]]) pf[jj[[p]]], {p, 7}] +
         q^(lamCx[[v]] - lamCx[[w2]] + 2) (q^2 + 1)/(q^2 - 1)^2, {v, 9}, {w2, 9}] . MK - SX]], # =!= 0 &]];
ctl["S8: M_K with the columns 2 and 2' exchanged is not an isometry (exact nonzero)",
  Module[{m2 = MK[[All, {1, 3, 2, 4, 5, 6, 7, 8, 9}]]}, AnyTrue[Flatten[Together[Transpose[m2 /. q -> 1/q] . SZ . m2 - SX]], # =!= 0 &]]];
numChZ[h0_] := numD[h0] . N[toN[chZq] /. q -> Exp[I Pi h0], 90];
etaZn = N[fix["etaZ"] /. nu -> 1, 90]; etaXn = N[fr["etaX"] /. nu -> 1, 90];
cN[h0_] := N[-Pi^2 h0^2/Exp[I Pi h0], 90];
devS = With[{h0 = hT[[1]]}, {rowRel[Transpose[numGZ[-h0] . numChZ[-h0]] . etaZn . numGZ[h0] . numChZ[h0], cN[h0] N[SZ /. q -> Exp[I Pi h0], 90]],
    rowRel[Transpose[numGX[-h0] . N[toN[chX], 90]] . etaXn . numGX[h0] . N[toN[chX], 90], cN[h0] N[SX /. q -> Exp[I Pi h0], 90]]}];
nt["row-relative deviations of the two framing pairings from c(z) S at h1: ", sci /@ devS];
chk["S8: the framing pairings F(-z)^T eta F(z) equal c(z) S_Z and c(z) S_X numerically (Gamma functions, 90 digits; < 1e-60)", Max[devS] < 10^-60];

(* ======================================================================================================================== *)
sec["S9  numerical sanity (NOT used): U := (R M)^{-1} B from the closed forms only (M_K not used to build U), nu = 1, 90 digits"];
numU[h0_] := Inverse[numRM[h0]] . numB[h0];
(* run 1 evaluated the closed forms at the EXACT point -2/5 (N::meprec on exact Gamma expressions); the point is now given as a 120-digit
   number, the same point to 120 digits *)
hU = {-31/100 + 27 I/100, -1/5 + I/10^6, -3/5 + I/10^6, N[-2/5, 120]};
Do[Module[{U = numU[hv], UK, dUK, sy, mkn},
   If[! ExactNumberQ[hv],
    nt["h = -2/5 (a non-integral fifth, a pole of both framings): max |U_ij| = ", sci[Max[Abs[Flatten[U]]]]];
    chk["S9: at the non-integral fifth h = -2/5 the matrix U = (R M)^{-1} B is finite (max |U_ij| < 1e3; threshold fixed in advance)", AllTrue[Flatten[U], NumericQ] && Max[Abs[Flatten[U]]] < 10^3],
    UK = Inverse[numChZ[hv]] . Inverse[numGZ[hv]] . U . numGX[hv] . N[toN[chX], 90];
    mkn = N[MK /. q -> Exp[I Pi hv], 90];
    dUK = Max[Abs[Flatten[UK - mkn]]]/Max[Abs[Flatten[mkn]]];
    sy = Max[Abs[Flatten[Transpose[numU[-hv]] . etaZn . U - etaXn]]]/Max[Abs[Flatten[etaXn]]];
    nt["h = ", InputForm[hv], ":  |U_K - M_K|/max|M_K| = ", sci[dUK], ",  |U(-z)^T eta_Z U(z) - eta_X|/max|eta_X| = ", sci[sy], ",  max |Gamma_X| = ", sci[Max[Abs[Flatten[numGX[hv]]]]]];
    chk["S9: at h = " <> ToString[hv, InputForm] <> ": U_K = M_K (relative < 1e-30) and U(-z)^T eta_Z U(z) = eta_X (< 1e-30), U from the closed forms of R M and B",
     dUK < 10^-30 && sy < 10^-30]]], {hv, hU}];

(* ======================================================================================================================== *)
sec["S10  determinants and the exceptional sets (Step 2 and Lemma E8-CONN)"];
cyc[n_] := Cyclotomic[n, q];
PZm = toQq[Det[chZq]/(2 iiT)];
nt["det chZq/(2i) = ", InputForm[Factor[PZm]]];
chk["S10: det ch_Z = (2 pi i/z) PZ with PZ = q^-298 Phi1^7 Phi2^7 Phi4^3 Phi3 Phi6 Phi8 (exact)", PZm =!= $Failed && Together[PZm - q^-298 cyc[1]^7 cyc[2]^7 cyc[4]^3 cyc[3] cyc[6] cyc[8]] === 0];
PAm = toQq[(-4 q^210) Det[Join[Cpt, Transpose[{RbT/(2 iiT), Wb}], 2]]];
nt["det R det[C | R_b/(2i) | W] = ", InputForm[Factor[PAm]]];
chk["S10: det A^{-1}_K = det(R M) = (2 pi i/z) PA prod_p G_p/z^7 with PA = det R det[C | R_b/(2i) | W] = 4 q^320 Phi1^7 Phi2^7 Phi4^3 Phi3 Phi6 Phi8 = 4 q^618 PZ (computed from R and the Laurent table of M, not from e8lg-k2.m)",
  PAm =!= $Failed && Together[PAm - 4 q^320 cyc[1]^7 cyc[2]^7 cyc[4]^3 cyc[3] cyc[6] cyc[8]] === 0 && Together[PAm - 4 q^618 PZm] === 0];
chk["S10: det ch_X = 144000 = 2^7 3^2 5^3, (det ch_X)^2 = prod_c |C(g_c)|; det M_K = q^164", fRed[Det[chX]] === 144000 && 144000^2 == Times @@ centOrd && Together[Det[MK]] === q^164];
ordQ[h_] := Module[{a = Numerator[h], b = Denominator[h]}, 2 b/GCD[a, 2 b]];
win = Range[-360, -1]/60;
gxFac = Join[{{1, 1/2}, {1, 1/2}}, Flatten[Table[{{f1[[c]], 1/2}, {f2[[c]], 1/2}}, {c, 2, 9}], 1]];       (* Gamma(a + b h) factors of Gamma_X *)
gzFac = Join[Flatten[Table[{{1, wts[[p, 1]]/2}, {1, wts[[p, 2]]/2}}, {p, 7}], 1], {{1, 1}, {1, 1}}];       (* of Gamma_Z (Gamma(1+h) twice; H_h has the same poles) *)
polesOf[fl_] := Union[Select[win, Function[h0, AnyTrue[fl, IntegerQ[#[[1]] + #[[2]] h0] && #[[1]] + #[[2]] h0 <= 0 &]]]];
pX = polesOf[gxFac]; pZ = polesOf[gzFac]; zCh = Select[win, MemberQ[{1, 2, 3, 4, 6, 8}, ordQ[#]] &];
SXw = Union[pX, pZ, zCh];
SXcl = Select[win, IntegerQ[4 #] || IntegerQ[3 #] || IntegerQ[5 #] &]; PJw = Select[win, IntegerQ[3 #] || IntegerQ[4 #] &];
chk["S10: on [-6, 0) (step 1/60, which contains every such point): poles of Gamma_X = -((1/2)Z u (1/3)Z u (1/5)Z)_{>0}, of Gamma_Z = -((1/4)Z u (1/3)Z u (1/5)Z)_{>0}, zeros of det ch_Z = P_J^-; S_X = -((1/4)Z u (1/3)Z u (1/5)Z)_{>0}",
  pX === Select[win, IntegerQ[2 #] || IntegerQ[3 #] || IntegerQ[5 #] &] && pZ === SXcl && zCh === PJw && SXw === SXcl];
chk["S10: S_X n Omega = S_X minus P_J = the non-integral fifths {-k/5 : 5 not | k}; max S_X = -1/5, max P_J^- = -1/4",
  Complement[SXw, PJw] === Select[Range[-30, -1]/5, ! IntegerQ[#] &] && Max[SXw] == -1/5 && Max[PJw] == -1/4];
twoSrc = AllTrue[Select[Range[-30, -1]/5, ! IntegerQ[#] &], Function[h0, Module[{sx, sz},
     sx = Select[Range[2, 9], Function[c, IntegerQ[f1[[c]] + h0/2] && f1[[c]] + h0/2 <= 0 || IntegerQ[f2[[c]] + h0/2] && f2[[c]] + h0/2 <= 0]];
     sz = Select[Range[7], Function[p, AnyTrue[wts[[p]], IntegerQ[1 + # h0/2] && 1 + # h0/2 <= 0 &]]];
     Length[sx] == 1 && sz === {6} && ! IntegerQ[1 + h0/2] && ! IntegerQ[h0] && MemberQ[{6, 7, 8, 9}, First[sx]]]]];
chk["S10: every point -k/5 (5 not | k) on [-6, 0) has exactly two sources: the point p7 (Gamma(1 + 5h)) and one sector among [5], [5'], [10], [10']", twoSrc];
ctl["S10: without p7 and the four sectors [5], [5'], [10], [10'] the pole set misses -1/5 (exact set membership)",
  ! MemberQ[Union[polesOf[Join[{{1, 1/2}, {1, 1/2}}, Flatten[Table[{{f1[[c]], 1/2}, {f2[[c]], 1/2}}, {c, 2, 5}], 1]]], polesOf[Delete[gzFac, {{11}, {12}}]], zCh], -1/5]];
chk["S10: A^{-1}_K is invertible at every non-integral fifth: PA(q) has no common factor with Phi_5, Phi_10 (q = e^{-i pi k/5} has order 5 or 10), and Gamma(j h), j = 1..4, Gamma(-(j+1) h) are finite at h = -k/5, k = 1..30, 5 not | k",
  PolynomialGCD[Numerator[Together[PAm]], cyc[5]] === 1 && PolynomialGCD[Numerator[Together[PAm]], cyc[10]] === 1 &&
   AllTrue[Select[Range[30], ! Divisible[#, 5] &], Function[k, AllTrue[Range[4], ! IntegerQ[-# k/5] && (# + 1) k/5 > 0 &]]] &&
   AllTrue[Select[Range[30], ! Divisible[#, 5] &], ! MemberQ[{1, 2, 3, 4, 6, 8}, ordQ[-#/5]] &]];
ctl["S10: the gcd test detects vanishing: Phi_10 times PA has the common factor Phi_10 with Phi_10", PolynomialGCD[cyc[10] Numerator[Together[PAm]], cyc[10]] =!= 1];
chk["S10: the identification strip of THEOREM E8-IDENT: a* = 17/621 solves c_S(a) = 17/96 + 145 a/32 = 11 a; a* < 1/11 (the peeling strip) and -1/5 < -a*, -1/4 < -a* (the strip meets neither S_X nor P_J)",
  17/96 + 145 (17/621)/32 == 11 (17/621) && 17/621 < 1/11 && -1/5 < -17/621 && -1/4 < -17/621 && d12["levels"] === {200, 204, 201, 203, 206, 210, 202, 199, 199} &&
   Max[d12["levels"]] - Min[d12["levels"]] == 11];

(* ======================================================================================================================== *)
sec["S11  cross-checks against the outputs of m6-B, m6-K and m6-asm (read only, bound by sha256; not used above)"];
oF = {{"B", wfDir <> "/m6-B/data/B.m", "2f18d3adcd68f609d599e65e942b383e0b8889856dec534f88ddc1ab964c1066"},
   {"K", wfDir <> "/m6-K/data/K.m", "0cf64f7fe1bcac692d289e7b61779aec568c0f3a659294c67e570b24556c404e"},
   {"asm", wfDir <> "/m6-asm/data/asm.m", "60dae49c47d25259320de229076a89d85d15f2dd38a63a52d6e5d596084d27c6"},
   {"k2", PROJ <> "/work/eki/data/e8lg-k2.m", "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f"}};
oH = Table[sha[o[[2]]], {o, oF}];
chk["S11: B.m, K.m, asm.m and e8lg-k2.m have the sha256 the reports give (checked before reading)", oH === oF[[All, 3]]];
If[oH === oF[[All, 3]],
  B6 = Global`pkgGet[oF[[1, 2]]]; K6 = Association[Global`pkgGet[oF[[2, 2]]]]; A6 = Global`pkgGet[oF[[3, 2]]]; k2 = Association[Global`pkgGet[oF[[4, 2]]]];
  chk["S11: m6-B's Xi (B.m) equals mine (Sqrt[5] -> sqrt5 of Q(theta))", matZeroQ[Map[toT, B6["Xi"], {2}] - XiB]];
  chk["S11: m6-K's OPside equals my OP, and its LRside (computed there from A^{-1}_K) equals my LR (computed here from R and the Laurent table of M): 81 + 81 entries",
   matZeroQ[Map[toT, K6["OPside"], {2}] - OP] && matZeroQ[Map[toT, K6["LRside"], {2}] - LR]];
  chk["S11: m6-K's T and chZq equal mine; m6-K's M_K equals K1X's", matZeroQ[Map[toT, K6["T"], {2}] - rhs] && matZeroQ[Map[toT, K6["chZq"], {2}] - chZq] && Together[K6["MK"] - MK] === ConstantArray[0, {9, 9}]];
  chk["S11: m6-asm's computed U_K (asm.m UKcomputed) equals my V = M_K, and its P, Q equal mine (Q(q)-forms)",
   Together[A6["UKcomputed"] - Vm] === ConstantArray[0, {9, 9}] && Together[A6["P"] - Pq] === ConstantArray[0, {9, 9}] && Together[A6["Q"] - Qq] === ConstantArray[0, {9, 9}]];
  chk["S11: the closed corner form A^{-1}_K of e8lg-k2.m: my LR equals its reduction formula with L = LP^T, W = LW, R = LR (81 entries), i.e. R M = A^{-1}_K after the reduction",
   matZeroQ[LR - Table[Which[c <= 7, 4 q^(2 jj[[c]] + 1) k2["LP"][[c, r]]/((q^(2 jj[[c]]) - 1) (q^(2 jj[[c]] + 2) - 1)),
        c == 8, 4 q (q^2 + 1) k2["LW"][[r]]/(q^2 - 1)^2 - 2 iiT q toT[k2["LR"][[r]]]/(q^2 - 1), True, -2 iiT q k2["LW"][[r]]/(q^2 - 1)], {r, 9}, {c, 9}]]]];

sec["S12  the replay inventory quoted in m6-asm Step 3 (b) against e8-s215.m"];
rc = s215["replay"]["counts"]; fs = First[s215["replay"]["farSwitch"]];
nt["replay counts: ", rc, ";  far-end switch: ", KeyDrop[fs, {}]];
chk["S12: 38 single inserts + 8 two-label group records (88 obstacles), 5 releases, 16 rule-T groups (108 members), 67 same-argument events, one far-end switch 1 -> 2 in [0.588005256267068, 0.588005256267072] (as quoted in m6-asm Step 3 (b))",
  rc["single"] == 38 && rc["group2"] == 8 && rc["group2Obstacles"] == 88 && rc["release"] == 5 && rc["ruleT"] == 16 && rc["ruleTMembers"] == 108 &&
   rc["sameArg"] == 67 && rc["farSwitch"] == 1 && fs["from"] == 1 && fs["to"] == 2 && fs["tlo"] <= fs["thi"] &&
   Abs[N[fs["tlo"], 30] - 0.588005256267068`30] < 10^-14 && Abs[N[fs["thi"], 30] - 0.588005256267072`30] < 10^-14];

sec["SUMMARY"];
Print["  PASS lines: ", nChkP + nCtlD, " = ", nChkP, " checks + ", nCtlD, " controls;  FAIL lines: ", nChkF + nCtl - nCtlD, " (checks ", nChkF, ", controls not detected ",
  nCtl - nCtlD, ");  run time ", Round[AbsoluteTime[] - T00, 0.1], " s;  peak memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
If[nChkF == 0 && nCtlD == nCtl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
