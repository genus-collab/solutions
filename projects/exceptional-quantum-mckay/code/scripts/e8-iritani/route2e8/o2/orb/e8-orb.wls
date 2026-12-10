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
(* [pkg] location block 51a9dedd, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] location block 51a9dedd, line 2 of 2 was removed by the packer *)
(* e8-orb.wls [PROJ] -- E8 Iritani form, Part A, Route 2, O2 item orb (= S1.15 op-rev; decision D2 = b): an INDEPENDENT rebuild of op's
   orbifold table, written from the definitions, NOT using op's code (e8op-lib.wl, e8op-*.wls); op's data file is read only for the final
   comparisons.  E7 precedents: e7-orb-body.wls (Step 1) and check/e7rev-B1.wls (labels by W-transport).  ASCII only; one kernel; every input
   read in place, read only, and bound by its full SHA-256 before it is loaded.
   PROJ = the project folder (default [PROJECT]).
   CONVENTIONS: roots and weights in root coordinates; <a, b> = a.Cart.b; q-coordinates q_l = <alpha_l, X>/(2 pi i) of a torus point, so
     e^{<c, X>} = zeta^(120 c.q), zeta = zeta120 = FormalZ (Q(zeta120) = polynomials mod Phi_120); the torus is q ~ q + Z^8 (Cart unimodular);
     xi: q = -marks/120; v = -(alpha_1 + 3 alpha_3 + 2 alpha_5 + alpha_7), x-coordinates vx = Cart.v = (-2,4,-6,5,-4,3,-2,3); the line points
     X'_k = xi + 2 pi i t_k v, t_k = (2k - 3)/120, q(X'_k) = -marks/120 + (2k - 3) vx/120 (k = 0..59); X'_2 = x0(+2), X'_1 = x0(-2) (the
     certified start theory's cluster points).  s_beta acts on roots by x -> x - <x, beta> beta and on q by q -> q - (beta.q) Cart.beta.
   (W) WEIGHTS from scripts/data/e8/e8-orbits.m (never roots/): the W-orbits of its dominant weights (own breadth-first code), with its Freudenthal
       multiplicities: the 248 (the 240 roots + 8 zero weights), the 3875, the 147250.
   (L) THE FAMILY LINE, exactly: with the E8Char.nb formulas u = F(p_1..p_5(248), p_1, p_2(3875), p_1(147250)) (E8TrFundFormulas, taken from the
       pinned certified e8-start-theory.wls lines 132-143), as Laurent polynomials in E = e^s over Z[zeta120]: u_i(xi + s v) = u_i(xi) (i != 3),
       u(xi) = (1,3,0,3,-3,3,-2,-2), Lambda(s) = u_3(xi) - u_3(xi + s v) = c E^30 + c' E^-30 with c = -i, c' = i, c c' = 1; the 60 line points lie
       over Lambda0 = (-1)^k 2 and Lambda(X'_k + s v) = (-1)^k 2 cosh 30 s identically.
   (P) AT EVERY LINE POINT: Phi_* = {beta : beta.q in Z} = +-Phi_*^+, five (k even) or four (k odd) mutually orthogonal positive roots, <beta, v>
       != 0, g = prod s_beta maps v to -v and fixes X'_k, sum <beta, v>^2/2 = 30.
   (T) LABELS BY W-TRANSPORT: the wall labels at x0(+2) = X'_2 and x0(-2) = X'_1 are those the certified start theory fixes EXACTLY (its check (B),
       on the defdata walls; start-theory.m bound to the certified assembly); a line point of the parity of k is moved to the closed fundamental
       alcove by simple reflections and s_0 (exact), with the linear parts tracked; it lies in the W_aff-orbit of its cluster point iff the
       alcove points agree, and w = M_k^-1 M_0 maps the walls at x0 onto Phi_*(X'_k); the label of a wall beta at X'_k is that of w^-1 beta at
       x0 (u is W-invariant).  |<beta, v>| = dim b(beta) everywhere (tail coefficient dim b/30).
   (R) THE RAYS m in Part B's chosen {0, 8, 10, 17, 18, 26, 35, 49, 51}, mu_* = zeta^(2m), at all 30 line points of the parity of m: the unique
       beta^- with <beta, v> = -1 and e^{<beta, X'_k>} = mu_*, the unique beta^+ (+1), beta^+ = g beta^-; m_beta = -<beta^-, beta> in {-2,...,2}
       (finer: {-1, 0, 1} for m != 0; at m = 0 one wall, that of label 1, with m_beta = +-2 and m_beta sign<beta, v> = 2 -- op REPORT F7's
       "{-2, 0} at m = 0" is corrected: m_beta = +2 at 15 of the 30 points, in op's own table too); sum m_beta <beta, v> = 2; sum m_beta sign<beta, v> dim b = 2;
       R[(m), b] = m_beta sign<beta, v> q^(m - k0(b)) (k0 = 0 over +2, 1 over -2), the same row at all 30 points; R = op's R in all 81
       entries; det R = -4 q^210; the m = 0 row is (2, 0, ..., 0).
   READING: the certified files and Part B's rays through the e8s2 reader (pinned vtrack-assemble.wls lines 166-172); op's e8op-labels.m through
     the same reader with the whitelist extended by exactly Global`qQ; the group data and the orbits (Global symbols w, z) by Get after their
     SHA-256 check; the formulas from the pinned e8-start-theory.wls text.
   PASS RULE (the message counter is itself tested by one deliberate message, then excluded) and FAIL-CLOSED OUTPUT as e8-s213.wls: data/e8-orb.m (R as integer matrices Rcoef, Rpow, so that the e8s2 reader reads it without
     an extension; the per-point and per-ray table) only on ALL CHECKS PASSED with the pinned numbers of checks and controls and no kernel
     message; otherwise data/e8-orb.FAILED.m.
   ROUND 2 (O2 fix round, BRIEF-O2-R2.txt; round-1 script, log and output kept in r1/):
     MINOR-1 (combined-s213-orb): control 13 (wrong-parity point) also runs rayData WITHOUT the parity guard (a flag for the control only; the
       guard stays in the real path) and requires that no unique beta^- and no unique beta^+ exists at the wrong-parity points (E7's rayAt
       control); a new check shows the guard is not load-bearing at the right-parity points, with its own control (both placed after the
       end-of-run pin check, so the round-1 numbers 1-36 of the checks and 1-15 of the controls are kept).
     F0 (common fix): (a) data/e8-orb.m, data/e8-orb.FAILED.m and data/e8-orb*.tmp are removed before the first check; (b) the body runs inside
       CheckAbort: any Abort ends in endRun with the verdict ABORTED (data/e8-orb.FAILED.m, SOME CHECKS FAILED, exit 1); (c) a failed check of
       S0 (inputs), S1 (binding) or S2 (the weight systems) stops the run before the exact computation.
   ROUND 3 (BRIEF-O2-R3.txt S1, verify2-scripts MINOR-1; round-2 script, log and output kept in r2/): tc-launch's time (or memory) limit
     bypasses CheckAbort on 13.0 and left no failure record.  Now, right after the F0(a) deletion, a PROVISIONAL data/e8-orb.FAILED.m
     (verdict INCOMPLETE, script sha256) is written; only a full pass removes it (after writing data/e8-orb.m), every failing end (endRun,
     also via abortEnd) overwrites it, and any other ending (the launcher's limits, a crash, a kill) leaves it in place.  A pass whose output
     cannot be written or whose provisional record cannot be removed now ends as a failing end (FAILED.m written, no data/e8-orb.m).
     No check or control changed (37 checks, 16 controls). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[N[Round[AbsoluteTime[] - T0, 1/10]]] <> " s]";
EXPECTEDCHECKS = 37; EXPECTEDCONTROLS = 16;   (* round 1: 36, 15; round 2 adds one check and one control (MINOR-1) *)
curStage = "set-up";   (* round 2: the stage in progress, set by section[]; recorded when an Abort ends the run *)
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
nMsg = 0; msgNames = {};
Internal`AddHandler["Message", Function[mh, If[Last[mh] === True, nMsg++; If[Length[msgNames] < 20, AppendTo[msgNames, ToString[Extract[mh, {1, 1}, HoldForm], InputForm]]]]]];
chk[l_String, c_] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_String, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (curStage = s; Print[""]; Print["=== ", s, tm[]]);
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
args = Rest[$ScriptCommandLine];
projRoot = slashes[If[Length[args] >= 1, args[[1]], Global`pkgVProj]];
rootDir = <|"PROJ" -> projRoot|>;
outDir = Global`TCWork <> "/route2e8/o2/orb/data"; outF = outDir <> "/e8-orb.m"; failF = outDir <> "/e8-orb.FAILED.m";
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
hashRes = None; pinSpec = None;
inputsSoFar[] := If[ListQ[hashRes] && ListQ[pinSpec] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
writeOut[data_, f_, reader_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Block[{$CharacterEncoding = "PrintableASCII"}, Global`pkgPut[data, tmp]];
   back = Quiet[Check[reader[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
outData = <||>;
endRun[stage_] := Module[{pass, verdict, ok, why = {}, during = curStage},
   Which[stage === "ABORTED", AppendTo[why, "an Abort ended the evaluation during " <> ToString[during]], stage =!= "complete", AppendTo[why, "the run stopped at " <> stage]];
   If[nFail > 0, AppendTo[why, ToString[nFail] <> " FAIL line(s)"]];
   If[nCtrlSeen != nCtrl, AppendTo[why, "a control was not detected"]];
   If[nChk != EXPECTEDCHECKS, AppendTo[why, "checks run " <> ToString[nChk] <> " != expected " <> ToString[EXPECTEDCHECKS]]];
   If[nCtrl != EXPECTEDCONTROLS, AppendTo[why, "controls run " <> ToString[nCtrl] <> " != expected " <> ToString[EXPECTEDCONTROLS]]];
   If[nMsg != 0, AppendTo[why, ToString[nMsg] <> " kernel message(s): " <> StringRiffle[msgNames, ", "]]];
   pass = why === {};
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "ABORTED", "ABORTED", stage =!= "complete", "STOPPED AT " <> ToString[stage], True, "SOME CHECKS FAILED"], "nChecks" -> nChk, "nChecksPassed" -> nChkPass,
     "nChecksExpected" -> EXPECTEDCHECKS, "nFail" -> nFail, "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen, "nCtrlExpected" -> EXPECTEDCONTROLS, "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   Print["SUMMARY  e8-orb: checks ", nChkPass, " of ", nChk, " passed (expected ", EXPECTEDCHECKS, "); controls ", nCtrlSeen, " of ", nCtrl, " detected (expected ",
    EXPECTEDCONTROLS, "); FAIL lines ", nFail, "; kernel messages ", nMsg, "; run time ", N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   (* round 3: a full pass writes data/e8-orb.m and only then removes the provisional failure record; if either step fails, the run ends below
      as a failing end (the output just written is deleted again) *)
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF, safeGet];
    If[TrueQ[ok],
     Quiet[Global`pkgDeleteFile[failF]];
     If[! Global`pkgFileExistsQ[failF],
      Print["  wrote ", outF, " (sha256 ", sha[outF], "), read back through the e8s2 reader: verdict ", verdict["result"], ", script sha256 ", scriptSha];
      Print["  removed this run's provisional failure record data/e8-orb.FAILED.m after writing data/e8-orb.m (present: ", Global`pkgFileExistsQ[failF], ")"];
      Print["ALL CHECKS PASSED"]; Exit[0]];
     Quiet[Global`pkgDeleteFile[outF]];
     Print["FAIL  the provisional failure record ", failF, " could not be removed: the output just written is deleted again (fail-closed)"];
     AppendTo[why, "the provisional failure record could not be removed after the output was written"],
     Print["FAIL  the output ", outF, " could not be written or read back"];
     AppendTo[why, "the output could not be written or read back"]];
    verdict["result"] = "OUTPUT NOT WRITTEN"];
   (* every ending that does not pass (round 3: also a pass whose output step failed): no data/e8-orb.m remains, and data/e8-orb.FAILED.m,
      the provisional record of F0, is overwritten by the failure record *)
   Print["  not passed: ", StringRiffle[why, "; "]];
   If[Global`pkgFileExistsQ[outF], Quiet[Global`pkgDeleteFile[outF]]]; If[Global`pkgFileExistsQ[outF <> ".tmp"], Quiet[Global`pkgDeleteFile[outF <> ".tmp"]]];
   ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "why" -> why, "script" -> scriptRec, "inputs" -> inputsSoFar[],
      "stage" -> stage, "stageInProgress" -> during|>, failF, Get];
   Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> ")", "the failure record " <> failF <> " could not be written"],
    ";  data/e8-orb.m NOT written (present: ", Global`pkgFileExistsQ[outF], ")"];
   If[stage === "ABORTED", Print["ABORTED"]];
   Print["SOME CHECKS FAILED"]; Exit[1]];
(* round 2, F0: the earlier outputs of THIS script (only these): data/e8-orb.m, data/e8-orb.FAILED.m, data/e8-orb*.tmp *)
ownOutputs[] := Select[Join[{outF, failF}, If[Global`pkgDirectoryQ[outDir], Global`pkgFileNames["e8-orb*.tmp", outDir], {}]], FileExistsQ];
(* round 2, F0(b): the body below runs inside CheckAbort[body, abortEnd[]].  ANY Abort (Abort[], a contract abort, a TimeConstrained or
   MemoryConstrained abort of the launcher when CheckAbort sees it) ends here: an output of this run and its .tmp files are removed (fail-closed),
   and endRun records the verdict ABORTED in data/e8-orb.FAILED.m, prints SOME CHECKS FAILED and exits 1.  A second Abort inside this handler
   still ends with a nonzero exit (2) and no output.  (Round 3: on 13.0 CheckAbort does NOT see the launcher's time limit (round-2
   demonstration T1 of e8-s213); that ending leaves the provisional data/e8-orb.FAILED.m of F0, verdict INCOMPLETE.) *)
abortEnd[] := CheckAbort[
   Print[""]; Print["ABORTED  an Abort ended the evaluation during: ", curStage, "   (F0(b): the run ends in endRun with the verdict ABORTED)"];
   Scan[Quiet[Global`pkgDeleteFile[#]] &, Select[ownOutputs[], # =!= failF &]];
   endRun["ABORTED"],
   Print["ABORTED  a second Abort inside the abort handler: no record written"]; Print["SOME CHECKS FAILED"]; Exit[2]];
(* ============================== THE BODY (round 2, F0(b): every statement up to endRun["complete"] runs inside CheckAbort) ============================== *)
CheckAbort[
Print["e8-orb.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ")"];
Print["  PROJ = ", projRoot, ";  work tree = ", Global`TCWork];
(* round 2, F0(a): after the arguments are parsed and before the first check, remove this script's own earlier outputs (only those) *)
f0Found = ownOutputs[]; Scan[Quiet[Global`pkgDeleteFile[#]] &, f0Found]; f0Left = ownOutputs[];
Print["  F0: before the first check removed ", Length[f0Found], " earlier output file(s) of this script from data/: ",
  If[f0Found === {}, "none present", StringRiffle[FileNameTake /@ f0Found, ", "]], "  (only data/e8-orb.m, data/e8-orb.FAILED.m, data/e8-orb*.tmp are removed)"];
If[f0Left =!= {}, nFail++; AppendTo[failLabels, "F0: an earlier output of this script could not be removed"];
  Print["FAIL  F0: an earlier output of this script could not be removed: ", StringRiffle[FileNameTake /@ f0Left, ", "]]; endRun["F0"]];
(* round 3 (BRIEF-O2-R3 S1): the PROVISIONAL failure record, written right after the F0(a) deletion.  Only a full pass removes it (endRun, after
   writing data/e8-orb.m); every failing end overwrites it; it remains when the run ends in any other way (tc-launch's time or memory limit,
   which CheckAbort does not see on 13.0; a crash; a kill). *)
f0Prov = TrueQ[writeOut[<|"verdict" -> <|"result" -> "INCOMPLETE", "provisional" -> True,
       "note" -> "the provisional failure record of e8-orb.wls (round 3): written at the start of the run; the end of the run replaces it (failure) or removes it (pass); if it remains, the run did not reach its end (time or memory limit of the launcher, crash, kill)"|>,
     "script" -> scriptRec, "started" -> DateString[]|>, failF, Get]];
Print["  F0: provisional failure record data/e8-orb.FAILED.m (verdict INCOMPLETE) written: ", f0Prov, "  (round 3: a full pass removes it, a failing end overwrites it)"];
If[! f0Prov, nFail++; AppendTo[failLabels, "F0: the provisional failure record could not be written"];
  Print["FAIL  F0: the provisional failure record data/e8-orb.FAILED.m could not be written"]; endRun["F0"]];
(* the kernel-message counter of the pass rule, tested: one deliberate printed message must be counted (it is then excluded from the count) *)
e8orb::selftest = "DELIBERATE test message of the kernel-message counter (expected here; excluded from the count)";
msgTestDelta = Module[{n0 = nMsg, l0 = msgNames, d}, Message[e8orb::selftest]; d = nMsg - n0; nMsg = n0; msgNames = l0; d];
ctrl["S0: the kernel-message counter of the pass rule counts a printed message (the deliberate test message above; excluded from the count)", msgTestDelta === 1];

(* ================================================================== S0 INPUTS ================================================================== *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script); the readers; the formulas"];
FR = "cluster/e8-track-final/e8-track-survey/";
pinSpec = {
   {"anchor", "PROJ", FR <> "CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"assembler", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"theoryCode", "PROJ", FR <> "work/route2e8/cert8/tracker/e8-start-theory.wls", "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9"},
   {"theory", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"assembly", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"defdata", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"groupdata", "PROJ", "scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"orbits", "PROJ", "scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   {"partB", "PROJ", "work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   {"op", "PROJ", "work/route2e8/s0/op/data/e8op-labels.m", "d06c07e4a814b2ffa228ff8a0917367785496e7bdd74078742e00154ec4fa4c6"}};
pins = Map[{#[[1]], rootDir[#[[2]]] <> "/" <> #[[3]], #[[4]]} &, pinSpec];
fileOf = AssociationThread[pins[[All, 1]] -> pins[[All, 2]]];
hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];
Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], "  ", r[[2]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
If[! chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256", hashFlags[hashRes[[All, 4]]] === {}],
  Print["  S0: STOP -- an input is missing or differs from its pin; nothing is loaded."]; endRun["S0"]];
Module[{j = 8, ba, lst, k, hOrig, hAlt, flagged},
  ba = Global`pkgReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  ctrl["S0: the pin detection run on ALTERED CONTENT (e8-orbits.m with byte " <> ToString[k] <> " of " <> ToString[Length[lst]] <> " xor 1; the unaltered bytes reproduce FileHash) flags exactly e8-orbits.m",
   hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {"orbits"}]];
codeSums = Module[{txt = FromCharacterCode[Global`pkgBinaryReadList[fileOf["anchor"], "Byte"]], lns},
   lns = Select[StringSplit[txt, {"\r\n", "\n"}], StringMatchQ[#, RegularExpression["[0-9a-f]{64} \\*\\./.+"]] &];
   Association[Map[StringDrop[StringSplit[#, " ", 2][[2]], 3] -> StringTake[#, 64] &, lns]]];
needSums = {"work/route2e8/cert8/tracker/vtrack-assemble.wls" -> fileOf["assembler"], "work/route2e8/cert8/tracker/e8-start-theory.wls" -> fileOf["theoryCode"],
   "work/route2e8/cert8/tracker/data/e8-defdata.m" -> fileOf["defdata"], "scripts/data/e8/e8-group-data.m" -> fileOf["groupdata"], "scripts/data/e8/e8-orbits.m" -> fileOf["orbits"]};
chk["S0: the anchor CODE-SHA256SUMS.txt (sha256 0e43a0cc...) lists 33 files, among them vtrack-assemble.wls, e8-start-theory.wls, the defdata, the group data and the orbits with exactly the SHA-256 found here",
  Length[codeSums] == 33 && AllTrue[needSums, Lookup[codeSums, #[[1]], "absent"] === sha[#[[2]]] &]];
asmLines = StringSplit[FromCharacterCode[Global`pkgBinaryReadList[fileOf["assembler"], "Byte"]], "\n", All];
readerPrefix = {166 -> "safeAllowed = {\"HoldComplete\", \"List\", \"Association\"", 167 -> "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = Join[{9, 10, 13}, Range[32, 126]];",
   168 -> "safeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]];", 169 -> "   If[! SubsetQ[safeCodes, Union[ToCharacterCode[s]]]",
   170 -> "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]];", 171 -> "   If[! SubsetQ[safeFull, Union[Cases[h, x_Symbol",
   172 -> "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}"};
readerLinesOK = Length[asmLines] > 172 && AllTrue[readerPrefix, StringStartsQ[asmLines[[#[[1]]]], #[[2]]] &];
If[readerLinesOK, Scan[ToExpression, {asmLines[[166]], asmLines[[167]], StringRiffle[asmLines[[168 ;; 171]], "\n"], asmLines[[172]]}]];
chk["S0: the e8s2 reader is lines 166-172 of the pinned vtrack-assemble.wls (each line begins as expected), evaluated as they stand",
  readerLinesOK && ListQ[safeFull] && Length[safeFull] == 18 && safeCodes === Join[{9, 10, 13}, Range[32, 126]] && Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1];
If[! readerLinesOK, Print["  S0: STOP -- the reader lines are not the expected ones."]; endRun["S0"]];
opFull = Append[safeFull, "Global`qQ"];
opSafeParse[s_] := Block[{safeFull = opFull}, safeParse[s]];
opText = FromCharacterCode[Global`pkgBinaryReadList[fileOf["op"], "Byte"]];
ctrl["S0: the unextended e8s2 reader refuses op's e8op-labels.m (it holds Global`qQ)", safeGet[fileOf["op"]] === $Failed];
ctrl["S0: op's reader (whitelist + exactly Global`qQ) refuses op's text with ONE qQ replaced by qX", opSafeParse[StringReplace[opText, "qQ" -> "qX", 1]] === $Failed];
thD = safeGet[fileOf["theory"]]; asmD = safeGet[fileOf["assembly"]]; ddD = safeGet[fileOf["defdata"]]; pbD = safeGet[fileOf["partB"]]; opD = opSafeParse[opText];
If[! chk["S0: start-theory.m, assembly.m, the defdata and Part B's rays (e8s2 reader) and op's e8op-labels.m (op's reader, whitelist + exactly Global`qQ) are read as data",
   AssociationQ[thD] && AssociationQ[asmD] && AssociationQ[ddD] && ListQ[pbD] && AssociationQ[opD] && Complement[opFull, safeFull] === {"Global`qQ"}],
  Print["  S0: STOP -- a data file was refused by its reader."]; endRun["S0"]];
gd = Global`pkgGet[fileOf["groupdata"]]; orbF = Global`pkgGet[fileOf["orbits"]];   (* pinned above; they hold the Global symbols w (zeta120), z: loaded by Get after the SHA-256 check *)
(* the E8Char.nb formulas: lines 132-143 of the pinned certified e8-start-theory.wls, evaluated as they stand *)
thLines = StringSplit[FromCharacterCode[Global`pkgBinaryReadList[fileOf["theoryCode"], "Byte"]], "\n", All];
fmlOK = Length[thLines] > 143 && thLines[[132]] === "E8TrFundFormulas[trp_] := {" && thLines[[133]] === "   trp[1, 1]," && thLines[[143]] === "   trp[8, 1]};";
If[fmlOK, ToExpression[StringRiffle[thLines[[132 ;; 143]], "\n"]]];
fPoly = If[fmlOK, E8TrFundFormulas[trpS], {}];
trpVars = {trpS[7, 1], trpS[7, 2], trpS[7, 3], trpS[7, 4], trpS[7, 5], trpS[1, 1], trpS[1, 2], trpS[8, 1]};
chk["S0: the formulas u = F(p) are lines 132-143 of the pinned e8-start-theory.wls (E8TrFundFormulas, the E8Char.nb polynomials): eight polynomials in p_1..p_5(248), p_1, p_2(3875), p_1(147250)",
  fmlOK && Length[fPoly] == 8 && AllTrue[fPoly, PolynomialQ[#, trpVars] &] && Complement[Variables[fPoly], trpVars] === {}];
If[! fmlOK, Print["  S0: STOP -- the formula lines are not the expected ones."]; endRun["S0"]];
(* round 2, F0(c): everything below relies on S0 (pins, anchor, readers, data, formulas): stop if any S0 line failed *)
If[nFail > 0, Print["  S0: STOP (F0(c)) -- ", nFail, " FAIL line(s) in S0; nothing is computed from the inputs."]; endRun["S0"]];

(* ================================================================== S1 BINDING ================================================================== *)
section["S1  the certified cluster labels; Part B's rays; group data"];
chk["S1: assembly.m is certified on (0, 6] (version tracker-v3-e8, link None, synthetic/testOnly/partial False) and records this start-theory.m (sha256); the theory is ok (checks {81, 0}, labelsOK), bound to the start the assembly records, to the pinned defdata, group data and orbits, with cluster points X'_2, X'_1",
  asmD["certified"] === True && asmD["range"] === {0, 6} && asmD["version"] === "tracker-v3-e8" && asmD["link"] === None && asmD["synthetic"] === False &&
   asmD["testOnly"] === False && asmD["partial"] === False && asmD["inputs"]["theory"] === sha[fileOf["theory"]] &&
   thD["ok"] === True && thD["labelsOK"] === True && thD["checks"] === {81, 0} && thD["version"] === "tracker-v3-e8" && thD["startSha"] === asmD["inputs"]["start"] &&
   thD["manifest"]["defdata"] === sha[fileOf["defdata"]] && thD["manifest"]["groupData"] === sha[fileOf["groupdata"]] && thD["manifest"]["orbits"] === sha[fileOf["orbits"]] &&
   thD["manifest"]["e8-start-theory.wls"] === sha[fileOf["theoryCode"]] &&
   thD["x0plus"] === {-1/30, 0, -1/10, 0, -1/15, 0, -1/30, 0} && thD["x0minus"] === {0, -1/15, 0, -1/12, 0, -1/20, 0, -1/20}];
cart = "Cart" /. gd; marks = "marks" /. gd; posFile = "posRoots" /. gd; irrNames = "irrNames" /. gd; dims = "dims" /. gd; uDims = "uDims" /. gd; cfpt = "cfpt" /. gd;
labels = ddD["labels"]; dimOf = AssociationThread[irrNames -> dims];
clLabels[L0_] := labels[[First[Select[ddD["clusters"], #["Lambda0"] == L0 &]]["labels"]]];
clPlus = clLabels[2]; clMinus = clLabels[-2];
clusterOf = Association[Join[Thread[clPlus -> 2], Thread[clMinus -> -2]]];
k0 = Association[Table[b -> If[clusterOf[b] == 2, 0, 1], {b, labels}]];
chosen = "chosen" /. pbD;
chk["S1: labels {1, 2, 2', 3, 3', 4, 4', 5, 6} (defdata = group data = op's columns); clusters +2: {1, 3, 3', 4', 5} (k0 = 0), -2: {2, 2', 4, 6} (k0 = 1); Part B's chosen rays {0, 8, 10, 17, 18, 26, 35, 49, 51} = op's",
  labels === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && irrNames === labels && opD["columns"] === labels &&
   Sort[clPlus] === Sort[{"1", "3", "3'", "4'", "5"}] && Sort[clMinus] === Sort[{"2", "2'", "4", "6"}] &&
   chosen === {0, 8, 10, 17, 18, 26, 35, 49, 51} && opD["chosen"] === chosen];
chk["S1: the orbits file and the group data agree (Cart, marks, cfpt); Cart is symmetric, positive definite and unimodular; dims {1,2,2,3,3,4,4,5,6}",
  ("Cart" /. orbF) === cart && ("marks" /. orbF) === marks && ("cfpt" /. orbF) === cfpt && cart === Transpose[cart] && Det[cart] == 1 &&
   AllTrue[Eigenvalues[N[cart]], # > 0 &] && dims === {1, 2, 2, 3, 3, 4, 4, 5, 6}];
(* round 2, F0(c): the weights, the line, the labels and R rely on S1 (binding, labels, clusters, Part B's rays, group data) *)
If[nFail > 0, Print["  S1: STOP (F0(c)) -- ", nFail, " FAIL line(s) up to S1; the weights, the line, the labels and R are not computed."]; endRun["S1"]];

(* ================================================================== S2 WEIGHTS ================================================================== *)
section["S2  (W) the weight systems from e8-orbits.m (own W-orbit code)"];
id8 = IdentityMatrix[8];
reflMat[b_] := id8 - Outer[Times, b, cart . b];
orbitOf[x0_] := Module[{seen = <|x0 -> True|>, fr = {x0}, nw},
   While[fr =!= {},
    nw = Reap[Do[Module[{y = x - (cart[[j]] . x) id8[[j]]}, If[! KeyExistsQ[seen, y], seen[y] = True; Sow[y]]], {x, fr}, {j, 8}]][[2]];
    fr = If[nw === {}, {}, First[nw]]];
   Keys[seen]];
theta = marks;
rootsMine = orbitOf[theta];
posMine = Select[rootsMine, AllTrue[#, # >= 0 &] &];
chk["(W) the W-orbit of theta = marks (own code) has 240 elements of norm 2, 120 positive; it equals e8-orbits.m's roots and the group data's +-posRoots (as sets)",
  Length[rootsMine] == 240 && AllTrue[rootsMine, # . cart . # == 2 &] && Length[posMine] == 120 && Sort[rootsMine] === Sort["roots" /. orbF] &&
   Sort[rootsMine] === Sort[Join[posFile, -posFile]]];
dom = "dominant" /. orbF;
repOf[i_] := Module[{nz = Select[dom[[i]], #[[1]] =!= ConstantArray[0, 8] &], z0, orbs},
   z0 = Total[Select[dom[[i]], #[[1]] === ConstantArray[0, 8] &][[All, 2]]];
   orbs = Table[orbitOf[d[[1]]], {d, nz}];
   <|"W" -> Join @@ orbs, "m" -> Join @@ Table[ConstantArray[nz[[j, 2]], Length[orbs[[j]]]], {j, Length[nz]}], "z0" -> z0,
     "sizesOK" -> (Length /@ orbs) === nz[[All, 3]], "dim" -> Total[Length /@ orbs nz[[All, 2]]] + z0|>];
rep = <|248 -> repOf[7], 3875 -> repOf[1], 147250 -> repOf[8]|>;
chk["(W) the 248, 3875, 147250 (dominant data of u_7, u_1, u_8): 240, 2400, 26400 distinct nonzero weights; orbit sizes = the recorded |W lambda|; dimensions with the Freudenthal multiplicities = 248, 3875, 147250 = uDims; the 248's nonzero weights are the roots",
  Length[rep[248]["W"]] == 240 && Length[rep[3875]["W"]] == 2400 && Length[rep[147250]["W"]] == 26400 && AllTrue[Values[rep], DuplicateFreeQ[#["W"]] && TrueQ[#["sizesOK"]] &] &&
   rep[248]["dim"] == 248 && rep[3875]["dim"] == 3875 && rep[147250]["dim"] == 147250 && uDims[[{7, 1, 8}]] === {248, 3875, 147250} && Sort[rep[248]["W"]] === Sort[rootsMine]];
(* round 2, F0(c): the exact line computation and everything after it rely on the weight systems of e8-orbits.m *)
If[nFail > 0, Print["  S2: STOP (F0(c)) -- ", nFail, " FAIL line(s) up to S2; the exact line computation is not run."]; endRun["S2"]];

(* ================================================================== S3 THE LINE ================================================================== *)
section["S3  (L) the family line, exactly (Laurent polynomials in E = e^s over Z[zeta120])"];
zz = \[FormalZ]; phi = Cyclotomic[120, zz]; NC = 120;
redZ[p_] := PolynomialRemainder[Expand[p], phi, zz];
zv = Table[PadRight[CoefficientList[PolynomialRemainder[zz^a, phi, zz], zz], 32], {a, 0, 2 NC}];   (* zv[[a + 1]] = the coordinates of zeta^a in the basis 1, zeta, .., zeta^31 *)
redRows = zv[[33 ;; 63]];
mulZv[a_, b_] := Module[{c = ListConvolve[a, b, {1, -1}, 0]}, c[[1 ;; 32]] + c[[33 ;; 63]] . redRows];
(* a Laurent polynomial = {emin, matrix}: row r holds the coordinates (in Q(zeta120)) of the coefficient of E^(emin + r - 1) *)
lMul[{e1_, A_}, {e2_, B_}] := Module[{c = ListConvolve[A, B, {1, -1}, 0]}, {e1 + e2, c[[All, 1 ;; 32]] + c[[All, 33 ;; 63]] . redRows}];
lAdd[{e1_, A_}, {e2_, B_}] := Module[{e = Min[e1, e2], top}, top = Max[e1 + Length[A], e2 + Length[B]];
   {e, PadRight[PadLeft[A, {e1 - e + Length[A], 32}], {top - e, 32}] + PadRight[PadLeft[B, {e2 - e + Length[B], 32}], {top - e, 32}]}];
lScale[{e_, A_}, c_] := {e, c A};
lConst[c_] := {0, {c zv[[1]]}};
lRow[{e_, A_}, n_] := If[e <= n < e + Length[A], A[[n - e + 1]], ConstantArray[0, 32]];
lSupport[{e_, A_}] := Select[Range[e, e + Length[A] - 1], AnyTrue[A[[# - e + 1]], # =!= 0 &] &];
toPolyL[{e_, A_}] := Sum[\[FormalE]^(e + r - 1) (A[[r]] . zz^Range[0, 31]), {r, Length[A]}];
(* p_n of a weight system along the line X = (point q) + s V (x-coordinates vxv): sum m e^{n <mu, X>} = sum m zeta^(120 n mu.q) E^(n mu.vxv) *)
powerSum[d_, n_, q_, vxv_] := Module[{W = rep[d]["W"], m = rep[d]["m"], ex, a, g, e0, M},
   ex = n (W . vxv); a = n NC (W . q);
   If[! VectorQ[a, IntegerQ], Print["  FAIL non-integral exponents"]; Return[$Failed, Module]];
   a = Mod[a, NC]; e0 = Min[ex];
   g = GroupBy[Transpose[{ex, a, m}], Most -> Last, Total];
   M = ConstantArray[0, {Max[ex] - e0 + 1, 32}];
   KeyValueMap[Function[{key, tot}, M[[key[[1]] - e0 + 1]] += tot zv[[key[[2]] + 1]]], g];
   lAdd[{e0, M}, lConst[rep[d]["z0"]]]];
sumsAlong[q_, vxv_] := {powerSum[248, 1, q, vxv], powerSum[248, 2, q, vxv], powerSum[248, 3, q, vxv], powerSum[248, 4, q, vxv], powerSum[248, 5, q, vxv],
   powerSum[3875, 1, q, vxv], powerSum[3875, 2, q, vxv], powerSum[147250, 1, q, vxv]};
evalF[poly_, S_] := Module[{rules = CoefficientRules[poly, trpVars], maxe, pw},
   maxe = Max /@ Transpose[rules[[All, 1]]];
   pw = Table[NestList[lMul[#, S[[j]]] &, lConst[1], maxe[[j]]], {j, 8}];
   Fold[lAdd, lConst[0], Table[lScale[Fold[lMul, lConst[1], Table[pw[[j, r[[1, j]] + 1]], {j, 8}]], r[[2]]], {r, rules}]]];
qxi = -marks/120;
vR = {-1, 0, -3, 0, -2, 0, -1, 0}; vx = cart . vR;
chk["(L) v = -(alpha_1 + 3 alpha_3 + 2 alpha_5 + alpha_7) has x-coordinates (-2, 4, -6, 5, -4, 3, -2, 3) and <v, v> = 30; xi is off the walls (beta.q(xi) not an integer for every root)",
  vx === {-2, 4, -6, 5, -4, 3, -2, 3} && vR . cart . vR == 30 && AllTrue[rootsMine, ! IntegerQ[# . qxi] &]];
chk["(L) the formulas at X = 0 (every p_n = the dimension) give u(0) = uDims = (3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250)",
  (fPoly /. Thread[trpVars -> {248, 248, 248, 248, 248, 3875, 3875, 147250}]) === uDims];
Sline = sumsAlong[qxi, vx];
lmTest = toPolyL[lMul[Sline[[1]], Sline[[2]]]];
chk["(L) the array product of Laurent polynomials agrees with the polynomial product (self-test on p_1(248) p_2(248) along the line)",
  Collect[Expand[lmTest - toPolyL[Sline[[1]]] toPolyL[Sline[[2]]]], \[FormalE], redZ] === 0];
uLine = Table[evalF[fPoly[[i]], Sline], {i, 8}];
uXi = Table[Total[uLine[[i, 2]]], {i, 8}];   (* E = 1: s = 0 *)
chk["(L) u(xi) = (1, 3, 0, 3, -3, 3, -2, -2) exactly (= the group data's cfpt)", uXi === Table[cfpt[[i]] zv[[1]], {i, 8}]];
chk["(L) u_i(xi + s v) = u_i(xi) for i != 3 identically in s (exact Laurent polynomials in e^s over Z[zeta120])",
  AllTrue[{1, 2, 4, 5, 6, 7, 8}, lSupport[lAdd[uLine[[#]], lConst[-cfpt[[#]]]]] === {} &]];
lam = lAdd[lConst[cfpt[[3]]], lScale[uLine[[3]], -1]];
cP = lRow[lam, 30]; cM = lRow[lam, -30];
chk["(L) Lambda(s) = u_3(xi) - u_3(xi + s v) = c e^{30 s} + c' e^{-30 s} exactly, with c = -i, c' = i (i = zeta^30), c c' = 1",
  lSupport[lam] === {-30, 30} && cP === -zv[[31]] && cM === zv[[31]] && mulZv[cP, cM] === zv[[1]]];
lineOK[k_, sg_] := mulZv[cP, zv[[Mod[30 (2 k - 3), NC] + 1]]] === sg zv[[1]] && mulZv[cM, zv[[Mod[-30 (2 k - 3), NC] + 1]]] === sg zv[[1]];
chk["(L) the 60 line points X'_k = xi + 2 pi i (2k - 3)/120 v lie over Lambda0 = (-1)^k 2, and Lambda(X'_k + s v) = (-1)^k 2 cosh 30 s identically in s",
  AllTrue[Range[0, 59], lineOK[#, (-1)^#] &]];
ctrl["(L) the line point X'_0 is NOT over -2 (the parity test is not vacuous)", lineOK[0, -1] === False];
ctrl["(L) v + alpha_1 is not a family line: u_1 = p_1(3875) along xi + s (v + alpha_1) is not constant",
  lSupport[lAdd[powerSum[3875, 1, qxi, cart . (vR + id8[[1]])], lConst[-cfpt[[1]]]]] =!= {}];

(* ================================================================== S4 POINTS ================================================================== *)
section["S4  (P) the walls at the 60 line points; (T) labels by W-transport from the certified cluster points"];
qk[k_] := qxi + (2 k - 3) vx/120;
x0Of = <|2 -> qk[2], -2 -> qk[1]|>;
chk["(P) X'_2 and X'_1 are the certified start theory's cluster points x0(+2), x0(-2)", qk[2] === thD["x0plus"] && qk[1] === thD["x0minus"]];
phiAt[q_] := Select[rootsMine, IntegerQ[# . q] &];
posPart[l_] := Select[l, AllTrue[#, # >= 0 &] &];
qAct[beta_][q_] := q - (beta . q) (cart . beta);
pts = Table[Module[{q = qk[k], ph, pp, bv, g, gq},
    ph = phiAt[q]; pp = posPart[ph]; bv = pp . vx;
    g = Fold[#2 . #1 &, id8, reflMat /@ pp]; gq = Fold[qAct[#2][#1] &, q, pp];
    <|"k" -> k, "q" -> q, "L0" -> 2 (-1)^k, "phi" -> ph, "pos" -> pp, "bv" -> bv, "orth" -> AllTrue[Subsets[pp, {2}], #[[1]] . cart . #[[2]] == 0 &],
     "gv" -> (g . vR === -vR), "gq" -> VectorQ[gq - q, IntegerQ], "g" -> g|>], {k, 0, 59}];
chk["(P) at all 60 line points Phi_* = +-Phi_*^+ with five (k even, over +2) or four (k odd, over -2) mutually orthogonal positive roots, <beta, v> != 0, g = prod s_beta: g v = -v, g X'_k = X'_k (mod the lattice), sum <beta, v>^2/2 = 30; |<beta, v>| = {1,3,3,4,5} resp. {2,2,4,6}",
  AllTrue[pts, Sort[#["phi"]] === Sort[Join[#["pos"], -#["pos"]]] && Length[#["pos"]] == If[EvenQ[#["k"]], 5, 4] && TrueQ[#["orth"]] && FreeQ[#["bv"], 0] &&
     TrueQ[#["gv"]] && TrueQ[#["gq"]] && Total[#["bv"]^2]/2 == 30 && Sort[Abs[#["bv"]]] === If[EvenQ[#["k"]], {1, 3, 3, 4, 5}, {2, 2, 4, 6}] &]];
(* the certified label table at the cluster points: the defdata walls, which the start theory's check (B) labelled exactly *)
wallOf = AssociationThread[labels -> ddD["walls"][[All, 1]]];
lab0 = <|2 -> AssociationThread[(wallOf /@ clPlus) -> clPlus], -2 -> AssociationThread[(wallOf /@ clMinus) -> clMinus]|>;
chk["(T) Phi_*^+ at x0(+2) is exactly the defdata walls of the +2 labels and at x0(-2) those of the -2 labels; each wall carries its m = beta.q(x0) (VTDefWalls)",
  Sort[pts[[3, "pos"]]] === Sort[Keys[lab0[2]]] && Sort[pts[[2, "pos"]]] === Sort[Keys[lab0[-2]]] &&
   AllTrue[labels, (wallOf[#] . x0Of[clusterOf[#]]) === ddD["walls"][[First[First[Position[labels, #]]], 2]] &]];
alcove[q0_] := Module[{q = q0, M = id8, it = 0, j, c},
   While[True, it++; If[it > 100000, Return[$Failed, Module]];
    j = SelectFirst[Range[8], q[[#]] < 0 &, 0];
    If[j > 0, q = q - q[[j]] cart[[j]]; M = reflMat[id8[[j]]] . M; Continue[]];
    c = theta . q;
    If[c > 1, q = q - (c - 1) (cart . theta); M = reflMat[theta] . M; Continue[]];
    Break[]];
   {q, M}];
alc0 = <|2 -> alcove[x0Of[2]], -2 -> alcove[x0Of[-2]]|>;
chk["(T) the alcove points of x0(+2), x0(-2) are -x0(+2), -x0(-2) (as the start theory's (A3)) and differ; the alcove reduction maps Phi(x0) onto Phi(alcove point) by its tracked linear part",
  alc0[2][[1]] === -x0Of[2] && alc0[-2][[1]] === -x0Of[-2] && alc0[2][[1]] =!= alc0[-2][[1]] &&
   AllTrue[{2, -2}, Function[L0, Sort[(alc0[L0][[2]] . #) & /@ phiAt[x0Of[L0]]] === Sort[phiAt[alc0[L0][[1]]]]]]];
posNorm[b_] := If[AllTrue[b, # >= 0 &], b, -b];
transport[q_, L0_, tab_] := Module[{al = alcove[q], w, wi, ph = posPart[phiAt[q]], labs},
   If[al === $Failed || al[[1]] =!= alc0[L0][[1]], Return[$Failed, Module]];
   w = Inverse[al[[2]]] . alc0[L0][[2]]; wi = Inverse[w];
   labs = Table[Module[{b0 = wi . beta}, Which[KeyExistsQ[tab[L0], b0], tab[L0][b0], KeyExistsQ[tab[L0], -b0], tab[L0][-b0], True, $Failed]], {beta, ph}];
   <|"pos" -> ph, "labels" -> labs, "wPhi" -> (Sort[posNorm[w . #] & /@ Keys[tab[L0]]] === Sort[ph]),
     "phiMap" -> (Sort[al[[2]] . # & /@ phiAt[q]] === Sort[phiAt[al[[1]]]])|>];
trs = Table[transport[pts[[k + 1, "q"]], pts[[k + 1, "L0"]], lab0], {k, 0, 59}];
chk["(T) W-TRANSPORT: every line point lies in the W_aff-orbit of its cluster point (same alcove point), the tracked linear parts map Phi_* correctly, w maps the walls at x0 onto Phi_*^+(X'_k), and every wall gets a label of the right cluster, pairwise distinct at each point",
  AllTrue[Range[60], Function[i, trs[[i]] =!= $Failed && TrueQ[trs[[i, "wPhi"]]] && TrueQ[trs[[i, "phiMap"]]] && trs[[i, "pos"]] === pts[[i, "pos"]] &&
     AllTrue[trs[[i, "labels"]], StringQ] && DuplicateFreeQ[trs[[i, "labels"]]] && AllTrue[trs[[i, "labels"]], clusterOf[#] == pts[[i, "L0"]] &]]]];
chk["(T) at the cluster points themselves the transported labels are the certified ones (w fixes the table)",
  AllTrue[{{3, 2}, {2, -2}}, Function[ii, trs[[ii[[1]], "labels"]] === (lab0[ii[[2]]] /@ trs[[ii[[1]], "pos"]])]]];
chk["(T) TAIL COEFFICIENT: |<beta, v>| = dim b(beta) for every wall at every line point, so |<beta, v>|/30 = dim b/30 depends on the label only",
  AllTrue[Range[60], Abs[pts[[#, "bv"]]] === (dimOf /@ trs[[#, "labels"]]) &]];
ctrl["(T) a line point of the wrong parity is not in the W_aff-orbit of the other cluster point (transport of X'_1 with x0(+2) and of X'_2 with x0(-2) fails)",
  transport[qk[1], 2, lab0] === $Failed && transport[qk[2], -2, lab0] === $Failed];
opPtsByK = Association[Table[p["k"] -> p, {p, opD["points"]}]];
chk["(T) COMPARISON with op's table (e8op-labels.m points): at all 60 line points op's q is ours modulo Z^8, Lambda0 agrees, and op's walls (beta, <beta, v>, label) are ours with the transported labels",
  Sort[Keys[opPtsByK]] === Range[0, 59] && AllTrue[Range[0, 59], Function[k, Module[{o = opPtsByK[k]},
      VectorQ[o["q"] - qk[k], IntegerQ] && o["L0"] === pts[[k + 1, "L0"]] &&
       Sort[{#["beta"], #["bv"], #["label"]} & /@ o["walls"]] === Sort[Transpose[{pts[[k + 1, "pos"]], pts[[k + 1, "bv"]], trs[[k + 1, "labels"]]}]]]]]];

(* ================================================================== S5 RAYS AND R ================================================================== *)
section["S5  (R) the nine rays at the 30 line points of their parity; R(q); det R"];
(* the polynomial variable is op's Global`qQ = q = e^{i pi h} (this script runs in the Global` context) *)
(* round 2 (MINOR-1): the 7th argument guard -> False skips the parity guard; it is used ONLY by control 13 and by the round-2 guard-independence
   check and its control; every other call (the real path) keeps the default guard -> True *)
rayData[m_, k_, useMinus_: True, sgn_: -1, tab_: Automatic, k0f_: Automatic, guard_: True] := Module[{p = pts[[k + 1]], q, ws, bvs, labs, wm, wp, w0, mb, eps, rowC, tr},
   q = p["q"]; ws = p["pos"]; bvs = p["bv"];
   If[guard =!= False && 2 (-1)^m =!= p["L0"], Return[<|"ok" -> False, "why" -> "parity"|>, Module]];
   labs = If[tab === Automatic, trs[[k + 1, "labels"]], Module[{t = transport[q, p["L0"], tab]}, If[t === $Failed, $Failed, t["labels"]]]];
   If[labs === $Failed, Return[<|"ok" -> False, "why" -> "transport"|>, Module]];
   wm = Select[rootsMine, # . vx == -1 && Mod[NC (# . q) - 2 m, NC] == 0 &];
   wp = Select[rootsMine, # . vx == 1 && Mod[NC (# . q) - 2 m, NC] == 0 &];
   If[Length[wm] != 1 || Length[wp] != 1, Return[<|"ok" -> False, "why" -> {Length[wm], Length[wp]}|>, Module]];
   w0 = If[useMinus, wm[[1]], wp[[1]]];
   mb = sgn (w0 . cart . #) & /@ ws;
   eps = mb Sign[bvs];
   rowC = AssociationThread[labels -> ConstantArray[0, 9]];
   Do[rowC[labs[[i]]] += eps[[i]], {i, Length[ws]}];
   <|"ok" -> True, "m" -> m, "k" -> k, "betaMinus" -> wm[[1]], "betaPlus" -> wp[[1]], "gw" -> (p["g"] . wm[[1]] === wp[[1]]), "walls" -> ws, "bv" -> bvs, "labels" -> labs,
     "mb" -> mb, "sumRule" -> mb . bvs, "dimRule" -> eps . (dimOf /@ labs), "rowCoef" -> Values[rowC],
     "rowPow" -> Table[If[rowC[b] =!= 0, m - If[k0f === Automatic, k0[b], k0f[b]], 0], {b, labels}]|>];
kParity[m_] := Select[Range[0, 59], EvenQ[# - m] &];
rays = Table[rayData[m, k], {m, chosen}, {k, kParity[m]}];
flatR = Flatten[rays];
chk["(R) at every one of the 9 x 30 (ray, line point) pairs there is a UNIQUE beta^- (<beta, v> = -1, e^{<beta, X'_k>} = mu_* = zeta^(2m)) and a unique beta^+ (+1), and beta^+ = g beta^-",
  Length[flatR] == 270 && AllTrue[flatR, TrueQ[#["ok"]] && TrueQ[#["gw"]] &]];
chk["(R) m_beta = -<beta^-, beta> lies in {-2, ..., 2} at every pair (the E7 range {-1, 0, 1} does not hold for E8)", AllTrue[flatR, SubsetQ[Range[-2, 2], #["mb"]] &]];
(* dev run 1 (logs/e8-orb-dev1.log) tested op REPORT F7's wording "m_beta in {-2, 0} at m = 0" and FAILED: op's own table (e8op-labels.m rays,
   m = 0) has m_beta = +2 at 15 of the 30 points (e.g. k = 0, the wall (2,4,6,5,4,3,1,3) with <beta, v> = +1) and -2 at the other 15.  The
   statement checked here is the correct finer one: at m = 0 exactly one wall has m_beta != 0, it is the wall of label 1, |m_beta| = 2 and the
   entry m_beta sign<beta, v> = 2; for m != 0, m_beta in {-1, 0, 1}. *)
m0Signs = Tally[Flatten[Map[Select[#["mb"], # != 0 &] &, Select[flatR, #["m"] == 0 &]]]];
Print["  INFO ray m = 0: the nonzero m_beta over the 30 line points (value, count): ", m0Signs];
chk["(R) the finer statement: m_beta in {-1, 0, 1} for m != 0; at m = 0 exactly one wall has m_beta != 0, the wall of label 1, with |m_beta| = 2 and m_beta sign<beta, v> = 2 (m_beta = +2 or -2 by the sign of <beta, v>; op REPORT F7's '{-2, 0}' is corrected)",
  AllTrue[flatR, If[#["m"] == 0, Count[#["mb"], 0] == Length[#["mb"]] - 1 && Module[{i = First[First[Position[#["mb"], _?(# != 0 &), {1}, Heads -> False]]]},
       Abs[#["mb"][[i]]] == 2 && #["labels"][[i]] === "1" && #["mb"][[i]] Sign[#["bv"][[i]]] == 2], SubsetQ[{-1, 0, 1}, #["mb"]]] &]];
chk["(R) the sum rules at every pair: sum m_beta <beta, v> = 2 and sum m_beta sign<beta, v> dim b(beta) = 2", AllTrue[flatR, #["sumRule"] == 2 && #["dimRule"] == 2 &]];
chk["(R) CHOICE INDEPENDENCE: for each ray the row (coefficients and powers) is the same at all 30 line points of its parity",
  AllTrue[rays, Length[Union[Map[{#["rowCoef"], #["rowPow"]} &, #]]] == 1 &]];
Rcoef = Table[r[[1, "rowCoef"]], {r, rays}]; Rpow = Table[r[[1, "rowPow"]], {r, rays}];
chk["(R) every nonzero entry has an even power m - k0(b) >= 0 (the ray's parity is its cluster's)", AllTrue[Flatten[Table[If[Rcoef[[i, j]] =!= 0, EvenQ[Rpow[[i, j]]] && Rpow[[i, j]] >= 0, True], {i, 9}, {j, 9}]], TrueQ]];
Rq = Rcoef qQ^Rpow;
detR = Factor[Det[Rq]];
Print["  R(q) (rows m = ", chosen, "; columns ", labels, "):"]; Do[Print["    m = ", chosen[[i]], ":  ", InputForm[Rq[[i]]]], {i, 9}];
Print["  det R = ", InputForm[detR]];
chk["(R) R EQUALS op's R in all 81 entries (op's columns = the labels in the same order)", opD["columns"] === labels && Expand[Rq - opD["R"]] === ConstantArray[0, {9, 9}]];
chk["(R) det R = -4 q^210 (R invertible for every h), = op's detR", Expand[detR + 4 qQ^210] === 0 && Expand[opD["detR"] + 4 qQ^210] === 0];
chk["(R) the m = 0 row is (2, 0, ..., 0): Pi_0 = 2 T_1", chosen[[1]] == 0 && Rq[[1]] === {2, 0, 0, 0, 0, 0, 0, 0, 0}];
opRays = Flatten[opD["rays"]];
opRayAt = Association[Table[{o["m"], o["k"]} -> o, {o, opRays}]];
chk["(R) COMPARISON with op's ray table at all 270 pairs: the same beta^-, beta^+, the same (label, m_beta) pairs and the same row",
  Length[opRayAt] == 270 && AllTrue[flatR, Function[r, Module[{o = Lookup[opRayAt, Key[{r["m"], r["k"]}], None]},
      AssociationQ[o] && o["wm"] === r["betaMinus"] && o["wp"] === r["betaPlus"] && Sort[Transpose[{o["labels"], o["mb"]}]] === Sort[Transpose[{r["labels"], r["mb"]}]] &&
       Expand[o["row"] - r["rowCoef"] qQ^r["rowPow"]] === ConstantArray[0, 9]]]]];
(* ---------------- controls ---------------- *)
Rwith[f_] := Table[Module[{r = f[m, First[kParity[m]]]}, If[TrueQ[r["ok"]], r["rowCoef"] qQ^r["rowPow"], ConstantArray[Indeterminate, 9]]], {m, chosen}];
changesR[R2_] := Expand[R2 - opD["R"]] =!= ConstantArray[0, {9, 9}];
ctrl["(R) beta^+ in place of beta^- changes R", changesR[Rwith[rayData[#1, #2, False] &]]];
ctrl["(R) m_beta with the opposite sign (+<beta^-, beta>) changes R", changesR[Rwith[rayData[#1, #2, True, +1] &]]];
swapTab[a_, b_] := Map[Function[t, t /. {a -> b, b -> a}], lab0];
ctrl["(R) the certified labels 3 and 3' exchanged at x0(+2) change R", changesR[Rwith[rayData[#1, #2, True, -1, swapTab["3", "3'"]] &]]];
ctrl["(R) the certified labels 2 and 2' exchanged at x0(-2) change R", changesR[Rwith[rayData[#1, #2, True, -1, swapTab["2", "2'"]] &]]];
ctrl["(R) k0 = 0 for every label (no height shift for the -2 cluster) changes R", changesR[Rwith[rayData[#1, #2, True, -1, Automatic, Function[b, 0]] &]]];
(* round 2, MINOR-1 (combined-s213-orb): in round 1 this control was vacuous by construction (the parity guard refused before any root was
   examined).  It now ALSO runs rayData WITHOUT the guard and requires, as E7's rayAt control (rE7/e7-orb-body.wls:127-140, :177), that the
   mathematics refuses: at the two named pairs and at every one of the 270 wrong-parity (ray, point) pairs there is NO unique beta^- and NO
   unique beta^+ (the uniqueness test returns the candidate counts {#beta^-, #beta^+}, both != 1).  The round-1 predicate (refused with the
   guard) is kept as the first conjunct, so the predicate is stronger; the guard stays in the real path. *)
wrongPairs = Flatten[Table[{m, k}, {m, chosen}, {k, Complement[Range[0, 59], kParity[m]]}], 1];
noGuard[m_, k_] := rayData[m, k, True, -1, Automatic, Automatic, False];
noUnique[r_] := AssociationQ[r] && r["ok"] === False && MatchQ[r["why"], {_Integer, _Integer}] && r["why"][[1]] != 1 && r["why"][[2]] != 1;
wrongNG = Table[noGuard[pr[[1]], pr[[2]]], {pr, wrongPairs}];
Print["  INFO control 13: WITH the guard (m, k) = (0, 1), (17, 0) are refused with why = ", {rayData[0, 1]["why"], rayData[17, 0]["why"]},
  ";  WITHOUT the guard why = {#beta^- candidates, #beta^+ candidates} = ", {noGuard[0, 1]["why"], noGuard[17, 0]["why"]},
  ";  all ", Length[wrongPairs], " wrong-parity pairs WITHOUT the guard, (ok, why) tallied: ", Tally[Map[{#["ok"], #["why"]} &, wrongNG]]];
ctrl["(R) a line point of the wrong parity gives no data for the ray m = 0 (k = 1) and m = 17 (k = 0)" <>
   " -- round 2 (MINOR-1): refused WITH the parity guard, AND WITHOUT it: there and at all 270 wrong-parity (ray, point) pairs no unique beta^- and no unique beta^+ exists (the uniqueness test refuses, not the guard)",
  ! TrueQ[rayData[0, 1]["ok"]] && ! TrueQ[rayData[17, 0]["ok"]] &&
   Length[wrongPairs] == 270 && MemberQ[wrongPairs, {0, 1}] && MemberQ[wrongPairs, {17, 0}] && noUnique[noGuard[0, 1]] && noUnique[noGuard[17, 0]] && AllTrue[wrongNG, noUnique]];
R1 = ReplacePart[Rq, {1, 1} -> 1];
ctrl["(R) the m = 0 entry 2 -> 1 breaks det R = -4 q^210", Expand[Factor[Det[R1]] + 4 qQ^210] =!= 0];
ctrl["(R) the m = 0 entry 2 -> 1 is not op's R (the 81-entry comparison sees it)", changesR[R1]];
chk["S5: every input still has its pinned SHA-256 at the end of the run", Table[sha[p[[2]]], {p, pins}] === pins[[All, 3]]];
(* round 2, new (MINOR-1): the parity guard is not load-bearing where the parity is right, so control 13's refusal WITHOUT the guard comes from the
   mathematics and not from a changed code path: rayData without the guard returns exactly the guarded data at all 270 right-parity pairs.  The
   check and its control use ONE comparator, sameAsGuarded.  Both stand after the end-of-run pin check so that the round-1 numbers of all checks
   (1-36) and controls (1-15) are kept; they read no file. *)
sameAsGuarded[f_] := Length[flatR] == 270 && AllTrue[flatR, Function[r, f[r["m"], r["k"]] === r]];
chk["(R) [round 2, new] the parity guard is not load-bearing where the parity is right: rayData WITHOUT the guard returns exactly the guarded data (beta^-, beta^+, walls, labels, m_beta, row) at all 270 (ray, point) pairs of the right parity",
  sameAsGuarded[noGuard]];
plusNG = rayData[#1, #2, False, -1, Automatic, Automatic, False] &;
Module[{d = Select[flatR, plusNG[#["m"], #["k"]] =!= # &]},
  Print["  INFO round-2 control: beta^+ for beta^- without the guard differs from the guarded data at ", Length[d], " of ", Length[flatR], " pairs; keys that differ at (m, k) = ",
   {flatR[[1, "m"]], flatR[[1, "k"]]}, ": ", Module[{a = plusNG[flatR[[1, "m"]], flatR[[1, "k"]]]}, Select[Keys[flatR[[1]]], a[#] =!= flatR[[1]][#] &]]]];
ctrl["(R) [round 2, new] the comparator of the guard-independence check sees a change: rayData WITHOUT the guard and with beta^+ in place of beta^- is not the guarded data",
  sameAsGuarded[plusNG] === False];
Do[Module[{r = rays[[i, 1]]}, Print["  ray m = ", r["m"], " at X'_", r["k"], ": beta^- = ", r["betaMinus"], ", beta^+ = ", r["betaPlus"], ";  (beta, label, m_beta, <beta, v>): ",
    Transpose[{r["walls"], r["labels"], r["mb"], r["bv"]}]]], {i, 9}];

(* ================================================================== OUTPUT ================================================================== *)
outData = <|"item" -> "O2 orb (= S1.15 op-rev; e8-orb.wls): the orbifold table rebuilt independently of op's code",
   "inputs" -> Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "inputRoots" -> <|"PROJ" -> "the project folder (argument 1)"|>,
   "chosen" -> chosen, "columns" -> labels, "k0" -> Normal[k0], "Rcoef" -> Rcoef, "Rpow" -> Rpow, "detR" -> {-4, 210},
   "Rnote" -> "R[[i, j]] = Rcoef[[i, j]] q^Rpow[[i, j]], q = e^{i pi h}; rows m = chosen, columns = labels; Rpow = 0 where Rcoef = 0",
   "lineCoef" -> {redZ[cP . zz^Range[0, 31]], redZ[cM . zz^Range[0, 31]]}, "v" -> vR, "vx" -> vx,
   "clusterWalls" -> Normal[wallOf], "clusterPoints" -> <|"plus2" -> x0Of[2], "minus2" -> x0Of[-2]|>,
   "points" -> Table[<|"k" -> pts[[i, "k"]], "q" -> pts[[i, "q"]], "L0" -> pts[[i, "L0"]], "walls" -> pts[[i, "pos"]], "bv" -> pts[[i, "bv"]], "labels" -> trs[[i, "labels"]]|>, {i, 60}],
   "rays" -> Map[KeyTake[#, {"m", "k", "betaMinus", "betaPlus", "walls", "bv", "labels", "mb", "rowCoef", "rowPow"}] &, rays, {2}],
   "notes" -> {"labels by W-transport (affine Weyl group reduction to the fundamental alcove) from the cluster points X'_2, X'_1, whose wall labels the certified start theory fixes exactly (defdata walls, start-theory check (B))",
     "weights from scripts/data/e8/e8-orbits.m (dominant weights and Freudenthal multiplicities; own orbit code); the formulas E8TrFundFormulas from the pinned e8-start-theory.wls lines 132-143",
     "R equals op's R in all 81 entries; det R = -4 q^210; the m = 0 row is (2, 0, ..., 0); op's per-point labels and per-ray data agree at all 60 points and 270 pairs"}|>;
endRun["complete"],
abortEnd[]];   (* round 2, F0(b): the end of CheckAbort[body, abortEnd[]] *)
