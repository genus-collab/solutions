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
(* e8-s213.wls [PROJ [TRACK]] -- E8 Iritani form, Part A, Route 2, O2 step S2.13 (op-slopes / V_0), plan of 13 Oct 2026 (O2 brief, item
   s213).  ASCII only; one kernel; every input read in place, read only, and bound by its full SHA-256 before it is loaded.
   PROJ  = the project folder (default [PROJECT]): the S2.11 certified copy-back F = PROJ/cluster/e8-track-final/e8-track-survey
           (results/start.m, results/start-theory.m, results/jobs/assembly.m, the pinned defdata, vt-arith.wl and vtrack-assemble.wls, the anchor
           CODE-SHA256SUMS.txt), op's exact table PROJ/work/route2e8/s0/op/data/e8op-labels.m, the group data PROJ/scripts/data/e8/e8-group-data.m.
   TRACK = the unpack of PROJ/scripts/e8-track.tar.gz (the folder that holds work/route2e8/track/data/e8op-slopes-d.m, op's exact slopes along the
           final d, the defdata's pin); default: the folder inputs/e8-track/e8-track next to the parent of this work tree (the O2 layout).
   WHAT IS CHECKED (statements proved by hand; this script checks them):
   EXACT in Q(zeta120) (polynomials in FormalZ reduced mod Phi_120; complex conjugation = the automorphism zeta -> zeta^-1):
     (E1) op's slopes (e8op-slopes-d.m) = the certified start theory's exact slopes slopesExact (start-theory.m), label by label;
     (E2) the cor:E8crit formula s_b = (Lambda0/2) w^(b) . (M Cinv d) from the group data (wch, Mmat) = the theory's s_b;
     (E3) op's stored gradients (e8op-labels.m, all 60 line points, all 270 walls) equal (Lambda0/2) M^T w^(b) for the wall's label b, and
          grad . (Cinv d) = the theory's s_b: op's gradients give the slopes;
     (E4) every s_b is purely imaginary: s_b + conj(s_b) = 0 (critic C5: not checked exactly anywhere before);
     (E5) within each cluster the s_b are pairwise distinct, hence (E4) their imaginary parts are pairwise distinct (H5 of lem:E8Inorm).
   BALL (the pinned vt-arith.wl, 400 bits): (B1) TRUE CONTAINMENT: the enclosure of the exact s_b lies inside the certified V_b(0) of start.m
     (bSubset; the start theory's LABELS check tested only overlap, critic C1, e8-start-theory.wls:334); (B2) the enclosures of the other
     labels' exact slopes of the cluster are disjoint from V_b(0).
   READING: data files of the certified run and SLOPES through the e8s2 reader (vtrack-assemble.wls lines 166-172, loaded from the pinned file
     after its SHA-256 check); op's file through the same reader with the whitelist extended by exactly Global`qQ; the group data (symbols w, z)
     and vt-arith.wl by Get after their SHA-256 check.
   PASS RULE: every check passed, every control detected, the numbers of checks and controls equal the pinned EXPECTEDCHECKS and
     EXPECTEDCONTROLS, and no kernel message was printed (counted by a Message handler; the counter is tested by one deliberate message at
     the start, which is then excluded from the count).  FAIL-CLOSED OUTPUT: data/e8-s213.m (with "verdict"
     and "script") only on ALL CHECKS PASSED, after the last check; otherwise data/e8-s213.FAILED.m.
   ROUND 2 (O2 fix round, BRIEF-O2-R2.txt; round-1 script, log and output kept in r1/): F0 (combined-s213-orb MINOR-2) only; every check and
     control, its label and its predicate, is unchanged (22 checks, 14 controls).  (a) data/e8-s213.m, data/e8-s213.FAILED.m and
     data/e8-s213*.tmp are removed before the first check; (b) the body runs inside CheckAbort, in TWO blocks (the second block is parsed only
     after the pinned vt-arith.wl is loaded, so that its symbols are not shadowed by Global` ones): any Abort, e.g. a vt-arith contract abort,
     ends in endRun with the verdict ABORTED (data/e8-s213.FAILED.m, SOME CHECKS FAILED, exit 1); (c) a failed check of S0 (inputs) or S1
     (binding) stops the run before the exact and the ball computation.
   ROUND 3 (BRIEF-O2-R3.txt S1, verify2-scripts MINOR-1; round-2 script, log and output kept in r2/): tc-launch's time (or memory) limit
     bypasses CheckAbort on 13.0 and left no failure record.  Now, right after the F0(a) deletion, a PROVISIONAL data/e8-s213.FAILED.m
     (verdict INCOMPLETE, script sha256) is written; only a full pass removes it (after writing data/e8-s213.m), every failing end (endRun,
     also via abortEnd) overwrites it, and any other ending (the launcher's limits, a crash, a kill) leaves it in place.  A pass whose output
     cannot be written or whose provisional record cannot be removed now ends as a failing end (FAILED.m written, no data/e8-s213.m).
     No check or control changed (22 checks, 14 controls). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[N[Round[AbsoluteTime[] - T0, 1/10]]] <> " s]";
EXPECTEDCHECKS = 22; EXPECTEDCONTROLS = 14;
curStage = "set-up";   (* round 2: the stage in progress, set by section[]; recorded when an Abort ends the run *)
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
nMsg = 0; msgNames = {};
Internal`AddHandler["Message", Function[mh, If[Last[mh] === True, nMsg++; If[Length[msgNames] < 20, AppendTo[msgNames, ToString[Extract[mh, {1, 1}, HoldForm], InputForm]]]]]];
chk[l_String, c_] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_String, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (curStage = s; Print[""]; Print["=== ", s, tm[]]);
sfn[x_, n_] := StringReplace[ToString[N[x, n], InputForm], RegularExpression["`[0-9.]*"] -> ""];   (* display only *)
sci[x_] := If[x == 0, "0", Module[{e = Floor[Log10[N[Abs[x]]]]}, ToString[N[Round[N[x]/10^e, 1/100]]] <> "e" <> ToString[e]]];   (* display only *)
sha[f_] :=If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
args = Rest[$ScriptCommandLine];
projRoot = slashes[If[Length[args] >= 1, args[[1]], Global`pkgVProj]];
trackRoot = slashes[If[Length[args] >= 2, args[[2]], slashes[Global`pkgParentDirectory[Global`TCProj]] <> "/inputs/e8-track/e8-track"]];
rootDir = <|"PROJ" -> projRoot, "TRACK" -> trackRoot|>;
outDir = Global`TCWork <> "/route2e8/o2/s213/data"; outF = outDir <> "/e8-s213.m"; failF = outDir <> "/e8-s213.FAILED.m";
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
(* endRun[stage] is the only way the script ends: it freezes the counts, prints the SUMMARY, writes ONE file and exits *)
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
   Print["SUMMARY  e8-s213: checks ", nChkPass, " of ", nChk, " passed (expected ", EXPECTEDCHECKS, "); controls ", nCtrlSeen, " of ", nCtrl, " detected (expected ",
    EXPECTEDCONTROLS, "); FAIL lines ", nFail, "; kernel messages ", nMsg, "; run time ", N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   (* round 3: a full pass writes data/e8-s213.m and only then removes the provisional failure record; if either step fails, the run ends below
      as a failing end (the output just written is deleted again) *)
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF, safeGet];
    If[TrueQ[ok],
     Quiet[Global`pkgDeleteFile[failF]];
     If[! Global`pkgFileExistsQ[failF],
      Print["  wrote ", outF, " (sha256 ", sha[outF], "), read back through the e8s2 reader: verdict ", verdict["result"], ", script sha256 ", scriptSha];
      Print["  removed this run's provisional failure record data/e8-s213.FAILED.m after writing data/e8-s213.m (present: ", Global`pkgFileExistsQ[failF], ")"];
      Print["ALL CHECKS PASSED"]; Exit[0]];
     Quiet[Global`pkgDeleteFile[outF]];
     Print["FAIL  the provisional failure record ", failF, " could not be removed: the output just written is deleted again (fail-closed)"];
     AppendTo[why, "the provisional failure record could not be removed after the output was written"],
     Print["FAIL  the output ", outF, " could not be written or read back"];
     AppendTo[why, "the output could not be written or read back"]];
    verdict["result"] = "OUTPUT NOT WRITTEN"];
   (* every ending that does not pass (round 3: also a pass whose output step failed): no data/e8-s213.m remains, and data/e8-s213.FAILED.m,
      the provisional record of F0, is overwritten by the failure record *)
   Print["  not passed: ", StringRiffle[why, "; "]];
   If[Global`pkgFileExistsQ[outF], Quiet[Global`pkgDeleteFile[outF]]]; If[Global`pkgFileExistsQ[outF <> ".tmp"], Quiet[Global`pkgDeleteFile[outF <> ".tmp"]]];
   ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "why" -> why, "script" -> scriptRec, "inputs" -> inputsSoFar[],
      "stage" -> stage, "stageInProgress" -> during|>, failF, Get];
   Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> ")", "the failure record " <> failF <> " could not be written"],
    ";  data/e8-s213.m NOT written (present: ", Global`pkgFileExistsQ[outF], ")"];
   If[stage === "ABORTED", Print["ABORTED"]];
   Print["SOME CHECKS FAILED"]; Exit[1]];
(* round 2, F0: the earlier outputs of THIS script (only these): data/e8-s213.m, data/e8-s213.FAILED.m, data/e8-s213*.tmp *)
ownOutputs[] := Select[Join[{outF, failF}, If[Global`pkgDirectoryQ[outDir], Global`pkgFileNames["e8-s213*.tmp", outDir], {}]], FileExistsQ];
(* round 2, F0(b): the body below runs inside CheckAbort[block, abortEnd[]] (two blocks, see the header).  ANY Abort (Abort[], a vt-arith
   contract abort, a TimeConstrained or MemoryConstrained abort of the launcher when CheckAbort sees it) ends here: an output of this run and its
   .tmp files are removed (fail-closed), and endRun records the verdict ABORTED in data/e8-s213.FAILED.m, prints SOME CHECKS FAILED and exits 1.
   A second Abort inside this handler still ends with a nonzero exit (2) and no output.  (Round 3: on 13.0 CheckAbort does NOT see the
   launcher's time limit (round-2 demonstration T1); that ending leaves the provisional data/e8-s213.FAILED.m of F0, verdict INCOMPLETE.) *)
abortEnd[] := CheckAbort[
   Print[""]; Print["ABORTED  an Abort ended the evaluation during: ", curStage, "   (F0(b): the run ends in endRun with the verdict ABORTED)"];
   Scan[Quiet[Global`pkgDeleteFile[#]] &, Select[ownOutputs[], # =!= failF &]];
   endRun["ABORTED"],
   Print["ABORTED  a second Abort inside the abort handler: no record written"]; Print["SOME CHECKS FAILED"]; Exit[2]];
(* ===================== THE BODY, BLOCK 1 of 2 (round 2, F0(b): every statement up to the Get of vt-arith.wl runs inside CheckAbort) ===================== *)
CheckAbort[
Print["e8-s213.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ")"];
Print["  PROJ = ", projRoot, ";  TRACK = ", trackRoot, If[Length[args] >= 2, " (argument)", " (default)"], ";  work tree = ", Global`TCWork];
(* round 2, F0(a): after the arguments are parsed and before the first check, remove this script's own earlier outputs (only those) *)
f0Found = ownOutputs[]; Scan[Quiet[Global`pkgDeleteFile[#]] &, f0Found]; f0Left = ownOutputs[];
Print["  F0: before the first check removed ", Length[f0Found], " earlier output file(s) of this script from data/: ",
  If[f0Found === {}, "none present", StringRiffle[FileNameTake /@ f0Found, ", "]], "  (only data/e8-s213.m, data/e8-s213.FAILED.m, data/e8-s213*.tmp are removed)"];
If[f0Left =!= {}, nFail++; AppendTo[failLabels, "F0: an earlier output of this script could not be removed"];
  Print["FAIL  F0: an earlier output of this script could not be removed: ", StringRiffle[FileNameTake /@ f0Left, ", "]]; endRun["F0"]];
(* round 3 (BRIEF-O2-R3 S1): the PROVISIONAL failure record, written right after the F0(a) deletion.  Only a full pass removes it (endRun, after
   writing data/e8-s213.m); every failing end overwrites it; it remains when the run ends in any other way (tc-launch's time or memory limit,
   which CheckAbort does not see on 13.0; a crash; a kill). *)
f0Prov = TrueQ[writeOut[<|"verdict" -> <|"result" -> "INCOMPLETE", "provisional" -> True,
       "note" -> "the provisional failure record of e8-s213.wls (round 3): written at the start of the run; the end of the run replaces it (failure) or removes it (pass); if it remains, the run did not reach its end (time or memory limit of the launcher, crash, kill)"|>,
     "script" -> scriptRec, "started" -> DateString[]|>, failF, Get]];
Print["  F0: provisional failure record data/e8-s213.FAILED.m (verdict INCOMPLETE) written: ", f0Prov, "  (round 3: a full pass removes it, a failing end overwrites it)"];
If[! f0Prov, nFail++; AppendTo[failLabels, "F0: the provisional failure record could not be written"];
  Print["FAIL  F0: the provisional failure record data/e8-s213.FAILED.m could not be written"]; endRun["F0"]];
(* the kernel-message counter of the pass rule, tested: one deliberate printed message must be counted (it is then excluded from the count) *)
s213::selftest = "DELIBERATE test message of the kernel-message counter (expected here; excluded from the count)";
msgTestDelta = Module[{n0 = nMsg, l0 = msgNames, d}, Message[s213::selftest]; d = nMsg - n0; nMsg = n0; msgNames = l0; d];
ctrl["S0: the kernel-message counter of the pass rule counts a printed message (the deliberate test message above; excluded from the count)", msgTestDelta === 1];

(* ================================================================== S0 INPUTS ================================================================== *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script); the readers"];
FR = "cluster/e8-track-final/e8-track-survey/";
pinSpec = {
   {"anchor", "PROJ", FR <> "CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"vtarith", "PROJ", FR <> "work/route2e8/cert8/tracker/vt-arith.wl", "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086"},
   {"assembler", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"start", "PROJ", FR <> "results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
   {"theory", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"assembly", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"defdata", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"groupdata", "PROJ", "scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"op", "PROJ", "work/route2e8/s0/op/data/e8op-labels.m", "d06c07e4a814b2ffa228ff8a0917367785496e7bdd74078742e00154ec4fa4c6"},
   {"slopes", "TRACK", "work/route2e8/track/data/e8op-slopes-d.m", "0dd5db81765eea8d79007d0b023d5689c2c4fa59d15452f12b99e38a6c0064c4"}};
pins = Map[{#[[1]], rootDir[#[[2]]] <> "/" <> #[[3]], #[[4]]} &, pinSpec];
fileOf = AssociationThread[pins[[All, 1]] -> pins[[All, 2]]];
hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];
Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], "  ", r[[2]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
If[! chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256", hashFlags[hashRes[[All, 4]]] === {}],
  Print["  S0: STOP -- an input is missing or differs from its pin; nothing is loaded."]; endRun["S0"]];
(* the detection run on altered CONTENT: one byte of start.m changed, the SHA-256 of the altered bytes must be flagged for that file alone *)
Module[{j = 4, ba, lst, k, hOrig, hAlt, flagged},
  ba = Global`pkgReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  ctrl["S0: the pin detection run on ALTERED CONTENT (start.m with byte " <> ToString[k] <> " of " <> ToString[Length[lst]] <> " xor 1; the unaltered bytes reproduce FileHash) flags exactly start.m",
   hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {"start"}]];
(* the anchor lists the pinned code and data *)
codeSums = Module[{txt = FromCharacterCode[Global`pkgBinaryReadList[fileOf["anchor"], "Byte"]], lns},
   lns = Select[StringSplit[txt, {"\r\n", "\n"}], StringMatchQ[#, RegularExpression["[0-9a-f]{64} \\*\\./.+"]] &];
   Association[Map[StringDrop[StringSplit[#, " ", 2][[2]], 3] -> StringTake[#, 64] &, lns]]];
needSums = {"work/route2e8/cert8/tracker/vt-arith.wl" -> fileOf["vtarith"], "work/route2e8/cert8/tracker/vtrack-assemble.wls" -> fileOf["assembler"],
   "work/route2e8/cert8/tracker/data/e8-defdata.m" -> fileOf["defdata"], "scripts/data/e8/e8-group-data.m" -> fileOf["groupdata"]};
chk["S0: the anchor CODE-SHA256SUMS.txt (sha256 0e43a0cc...) lists 33 files, among them vt-arith.wl, vtrack-assemble.wls, the defdata and the group data with exactly the SHA-256 found here, and e8-start-theory.wls with 854a5d3c...",
  Length[codeSums] == 33 && AllTrue[needSums, Lookup[codeSums, #[[1]], "absent"] === sha[#[[2]]] &] &&
   Lookup[codeSums, "work/route2e8/cert8/tracker/e8-start-theory.wls", "absent"] === "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9"];
(* the e8s2 reader: lines 166-172 of the pinned assembler, evaluated as they stand *)
asmLines = StringSplit[FromCharacterCode[Global`pkgBinaryReadList[fileOf["assembler"], "Byte"]], "\n", All];
readerPrefix = {166 -> "safeAllowed = {\"HoldComplete\", \"List\", \"Association\"", 167 -> "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = Join[{9, 10, 13}, Range[32, 126]];",
   168 -> "safeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]];", 169 -> "   If[! SubsetQ[safeCodes, Union[ToCharacterCode[s]]]",
   170 -> "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]];", 171 -> "   If[! SubsetQ[safeFull, Union[Cases[h, x_Symbol",
   172 -> "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}"};
readerLinesOK = Length[asmLines] > 172 && AllTrue[readerPrefix, StringStartsQ[asmLines[[#[[1]]]], #[[2]]] &];
If[readerLinesOK, Scan[ToExpression, {asmLines[[166]], asmLines[[167]], StringRiffle[asmLines[[168 ;; 171]], "\n"], asmLines[[172]]}]];
chk["S0: the e8s2 reader is lines 166-172 of the pinned vtrack-assemble.wls (each line begins as expected), evaluated as they stand: safeAllowed (18 names), safeCodes, safeParse, safeGet defined",
  readerLinesOK && ListQ[safeFull] && Length[safeFull] == 18 && safeCodes === Join[{9, 10, 13}, Range[32, 126]] && Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1];
If[! readerLinesOK, Print["  S0: STOP -- the reader lines are not the expected ones."]; endRun["S0"]];
(* op's files hold the Global symbol qQ: the same reader with the whitelist extended by EXACTLY Global`qQ, used for op's file only *)
opFull = Append[safeFull, "Global`qQ"];
opSafeParse[s_] := Block[{safeFull = opFull}, safeParse[s]];
opSafeGet[f_] := Module[{b = Quiet[Check[Global`pkgBinaryReadList[f, "Byte"], $Failed]]}, If[ListQ[b], opSafeParse[FromCharacterCode[b]], $Failed]];
chk["S0: op's reader = the e8s2 reader with the whitelist extended by exactly one name, Global`qQ", Complement[opFull, safeFull] === {"Global`qQ"} && Length[opFull] == Length[safeFull] + 1 && SubsetQ[opFull, safeFull]];
opText = FromCharacterCode[Global`pkgBinaryReadList[fileOf["op"], "Byte"]];
ctrl["S0: the unextended e8s2 reader refuses op's e8op-labels.m (it holds Global`qQ)", safeGet[fileOf["op"]] === $Failed];
ctrl["S0: op's reader refuses op's text with ONE qQ replaced by qX (any other Global symbol is refused)", opSafeParse[StringReplace[opText, "qQ" -> "qX", 1]] === $Failed];
ctrl["S0: the e8s2 reader refuses a text that is code (an assignment before the data)", safeParse["nChk = 0; <|\"slopes\" -> {}|>"] === $Failed];
stD = safeGet[fileOf["start"]]; thD = safeGet[fileOf["theory"]]; asmD = safeGet[fileOf["assembly"]]; ddD = safeGet[fileOf["defdata"]];
slD = safeGet[fileOf["slopes"]]; opD = opSafeParse[opText];
If[! chk["S0: start.m, start-theory.m, assembly.m, the defdata and op's slopes (e8s2 reader) and op's e8op-labels.m (op's reader) are read as data (associations)",
   AllTrue[{stD, thD, asmD, ddD, slD, opD}, AssociationQ]], Print["  S0: STOP -- a data file was refused by its reader."]; endRun["S0"]];
gd = Global`pkgGet[fileOf["groupdata"]];   (* pinned above; holds the Global symbols w (zeta120) and z, so it is loaded by Get after its SHA-256 check *)
(* round 2, F0(c): everything below relies on S0 (pins, anchor, readers, data): stop if any S0 line failed *)
If[nFail > 0, Print["  S0: STOP (F0(c)) -- ", nFail, " FAIL line(s) in S0; nothing is computed from the inputs."]; endRun["S0"]];

(* ================================================================== S1 BINDING ================================================================== *)
section["S1  the certified files are bound to each other; labels, clusters, d"];
chk["S1: assembly.m is certified on (0, 6], version tracker-v3-e8, link None, synthetic/testOnly/partial False, and its recorded start and theory are the start.m and start-theory.m read here (sha256)",
  asmD["certified"] === True && asmD["range"] === {0, 6} && asmD["version"] === "tracker-v3-e8" && asmD["link"] === None && asmD["synthetic"] === False &&
   asmD["testOnly"] === False && asmD["partial"] === False && asmD["inputs"]["start"] === sha[fileOf["start"]] && asmD["inputs"]["theory"] === sha[fileOf["theory"]]];
chk["S1: start-theory.m: ok, labelsOK, checks {81, 0}, version tracker-v3-e8, bound to this start.m, its manifest has the pinned vt-arith.wl, defdata, group data and e8-start-theory.wls (854a5d3c...), cluster points X'_2, X'_1",
  thD["ok"] === True && thD["labelsOK"] === True && thD["checks"] === {81, 0} && thD["version"] === "tracker-v3-e8" && thD["startSha"] === sha[fileOf["start"]] &&
   thD["manifest"]["vt-arith.wl"] === sha[fileOf["vtarith"]] && thD["manifest"]["defdata"] === sha[fileOf["defdata"]] && thD["manifest"]["groupData"] === sha[fileOf["groupdata"]] &&
   thD["manifest"]["e8-start-theory.wls"] === "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9" &&
   thD["x0plus"] === {-1/30, 0, -1/10, 0, -1/15, 0, -1/30, 0} && thD["x0minus"] === {0, -1/15, 0, -1/12, 0, -1/20, 0, -1/20}];
ballQ9[b_] := MatchQ[b, {c_, r_} /; ExactNumberQ[c] && MatchQ[r, _Integer | _Rational] && r >= 0];
chk["S1: start.m: tEnd = 1/10000, R = 1/5000, ok, checks {74, 0}, version tracker-v3-e8, nine slope balls V_b(0) {centre, radius} with exact centres and rational radii",
  stD["tEnd"] === 1/10000 && stD["R"] === 1/5000 && stD["ok"] === True && stD["checks"] === {74, 0} && stD["version"] === "tracker-v3-e8" &&
   ListQ[stD["slopes"]] && Length[stD["slopes"]] == 9 && AllTrue[stD["slopes"], ballQ9]];
labels = ddD["labels"]; irrNames = "irrNames" /. gd;
clLabels[L0_] := labels[[First[Select[ddD["clusters"], #["Lambda0"] == L0 &]]["labels"]]];
clPlus = clLabels[2]; clMinus = clLabels[-2];
clusterOf = Association[Join[Thread[clPlus -> 2], Thread[clMinus -> -2]]];
idx = AssociationThread[irrNames -> Range[9]];
chk["S1: the labels {1, 2, 2', 3, 3', 4, 4', 5, 6} are the same in the defdata, the group data, op's slopes and op's columns; clusters (defdata) +2: {1, 3, 3', 4', 5}, -2: {2, 2', 4, 6}, as op's clusterOf in both op files",
  labels === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && irrNames === labels && slD["labels"] === labels && opD["columns"] === labels &&
   Sort[clPlus] === Sort[{"1", "3", "3'", "4'", "5"}] && Sort[clMinus] === Sort[{"2", "2'", "4", "6"}] &&
   KeySort[Association[opD["clusterOf"]]] === KeySort[clusterOf] && KeySort[Association[slD["clusterOf"]]] === KeySort[clusterOf]];
cart = "Cart" /. gd; cinv = Inverse[cart];
dX = {2, 1, 1, 2, 1, 1, 1, 3}; dRoot = cinv . dX;   (* the final d (x-coordinates) and its root coordinates *)
chk["S1: op's slopes are along the final d = (2,1,1,2,1,1,1,3) (x-coordinates) with root coordinates Cinv d = " <> ToString[dRoot] <> " (the group data's Cart is unimodular)",
  slD["d"] === dX && slD["dRoot"] === dRoot && Det[cart] == 1];
(* round 2, F0(c): the exact (S2) and the ball (S3) computation rely on S1 (the binding of the certified files, start.m's balls, labels, clusters, d) *)
If[nFail > 0, Print["  S1: STOP (F0(c)) -- ", nFail, " FAIL line(s) up to S1; the exact and the ball computation are not run."]; endRun["S1"]];

(* ================================================================== S2 EXACT ================================================================== *)
section["S2  EXACT in Q(zeta120)"];
zz = \[FormalZ]; phi = Cyclotomic[120, zz];
redZ[p_] := PolynomialRemainder[Expand[p], phi, zz];
conjZ[p_] := Module[{cl = CoefficientList[redZ[p], zz]}, redZ[Sum[cl[[l + 1]] zz^Mod[-l, 120], {l, 0, Length[cl] - 1}]]];   (* zeta -> zeta^-1 = complex conjugation *)
thS = Association[thD["slopesExact"]]; slS = Association[slD["slopes"]];
swap33p[a_] := Module[{b = a}, b["3"] = a["3'"]; b["3'"] = a["3"]; b];
eqSlopes[a_, b_] := Sort[Keys[a]] === Sort[labels] && Sort[Keys[b]] === Sort[labels] && AllTrue[labels, redZ[a[#] - b[#]] === 0 &];
chk["(E1) op's exact slopes along d (e8op-slopes-d.m) EQUAL the certified start theory's slopesExact (start-theory.m) for all nine labels, exactly in Q(zeta120)", eqSlopes[slS, thS]];
ctrl["(E1) the same comparison with op's slopes of 3 and 3' exchanged", eqSlopes[swap33p[slS], thS] === False];
wsub = Global`w -> zz;
wchZ = Map[redZ, ("wch" /. gd) /. wsub, {2}]; MZ = Map[redZ, ("Mmat" /. gd) /. wsub, {2}]; wTw = wchZ[[All, 2 ;; 9]];
predSlope[b_, L0_] := redZ[(L0/2) (wTw[[idx[b]]] . (MZ . dRoot))];
formulaOK[sg_] := AllTrue[labels, redZ[predSlope[#, sg clusterOf[#]] - thS[#]] === 0 &];
chk["(E2) cor:E8crit: s_b = (Lambda0/2) w^(b) . (M Cinv d) (group data wch, Mmat; Lambda0 = the cluster of b) equals the theory's s_b for all nine labels, exactly", formulaOK[1]];
ctrl["(E2) the formula with the other cluster's Lambda0 (sign flipped)", formulaOK[-1] === False];
predA = Association[Table[b -> (redZ /@ ((clusterOf[b]/2) (Transpose[MZ] . wTw[[idx[b]]]))), {b, labels}]];
opPts = opD["points"];
gradIdOK[pts_] := ListQ[pts] && Length[pts] == 60 && Sort[#["k"] & /@ pts] === Range[0, 59] &&
   AllTrue[pts, Function[p, Module[{ws = p["walls"]}, p["L0"] === 2 (-1)^p["k"] && Length[ws] == If[p["L0"] == 2, 5, 4] &&
       Sort[#["label"] & /@ ws] === Sort[clLabels[p["L0"]]] &&
       AllTrue[ws, Function[wl, clusterOf[wl["label"]] === p["L0"] && AllTrue[redZ /@ (wl["grad"] - predA[wl["label"]]), # === 0 &]]]]]];
gradSlopeOK[pts_] := AllTrue[pts, Function[p, AllTrue[p["walls"], Function[wl, redZ[wl["grad"] . dRoot - thS[wl["label"]]] === 0]]]];
nWalls = Total[Length[#["walls"]] & /@ opPts];
chk["(E3) op's stored gradients: at all 60 line points (Lambda0 = (-1)^k 2; 5 resp. 4 walls whose labels are the cluster's), every one of the " <> ToString[nWalls] <>
   " walls has grad = (Lambda0/2) M^T w^(b) for its label b, exactly", gradIdOK[opPts] && nWalls == 270];
chk["(E3) op's gradients give the slopes: grad . (Cinv d) = the theory's s_b for every one of the 270 walls, exactly", gradSlopeOK[opPts]];
opPtsBad = opPts; opPtsBad[[1, "walls", 1, "grad"]] = opPtsBad[[1, "walls", 1, "grad"]] + UnitVector[8, 1];
ctrl["(E3) one stored gradient + 1 in its first component (line point k = 0, first wall): the gradient identity", gradIdOK[opPtsBad] === False];
ctrl["(E3) the same altered gradient: the slope identity", gradSlopeOK[opPtsBad] === False];
chk["(E4) the conjugation map zeta -> zeta^-1: conj(zeta) zeta = 1, conj(i) = -i (i = zeta^30), and conj(conj(s_b)) = s_b for the nine slopes",
  redZ[zz conjZ[zz]] === 1 && conjZ[zz^30] === redZ[-zz^30] && AllTrue[labels, conjZ[conjZ[thS[#]]] === redZ[thS[#]] &]];
imagOK[s_] := AllTrue[labels, redZ[s[#] + conjZ[s[#]]] === 0 &];
chk["(E4) every exact slope is PURELY IMAGINARY: s_b + conj(s_b) = 0 in Q(zeta120) for all nine labels (critic C5)", imagOK[thS]];
sReal = thS; sReal["5"] = redZ[thS["5"] + 1];
ctrl["(E4) a real part added to one slope (s_5 + 1)", imagOK[sReal] === False];
distinctOK[s_] := AllTrue[{clPlus, clMinus}, Function[cl, AllTrue[Subsets[cl, {2}], redZ[s[#[[1]]] - s[#[[2]]]] =!= 0 &]]];
chk["(E5) within each cluster the slopes are pairwise distinct (10 pairs over +2, 6 over -2), hence, being purely imaginary, their imaginary parts are pairwise distinct", distinctOK[thS]];
sDup = thS; sDup["3'"] = thS["3"];
ctrl["(E5) the cluster +2 with s_3' replaced by s_3", distinctOK[sDup] === False];
imN = Association[Table[b -> Im[N[Sum[CoefficientList[thS[b], zz][[l + 1]] Exp[2 Pi I l/120], {l, 0, Length[CoefficientList[thS[b], zz]] - 1}], 30]], {b, labels}]];
Print["  INFO the slopes s_b = i y_b, y_b (display only): ", Table[b -> sfn[imN[b], 12], {b, labels}]];
gapPlus = Min[Abs[Differences[Sort[imN /@ clPlus]]]]; gapMinus = Min[Abs[Differences[Sort[imN /@ clMinus]]]];
Print["  INFO least gaps of the imaginary parts within a cluster (display only): +2: ", sfn[gapPlus, 8], ";  -2: ", sfn[gapMinus, 8]];

(* ================================================================== S3 BALL ================================================================== *)
section["S3  BALL (pinned vt-arith.wl, 400 bits): true containment of s_b in V_b(0)"];
Global`pkgGet[fileOf["vtarith"]],
abortEnd[]];   (* round 2, F0(b): the end of block 1 *)
(* ===================== THE BODY, BLOCK 2 of 2 (round 2, F0(b)): parsed only after block 1 has loaded the pinned vt-arith.wl, so bAdd, bScale,
   bCis2Pi, bSubset, bDisjoint and $VTBits below are VTArith` symbols, not Global` ones; it runs inside CheckAbort as block 1 ===================== *)
CheckAbort[
VTArith`$VTBits = 400;
toBall[p_] := Module[{cl = CoefficientList[redZ[p], zz]}, Fold[bAdd, {0, 0}, Table[If[cl[[l + 1]] === 0, {0, 0}, bScale[bCis2Pi[l/120], cl[[l + 1]]]], {l, 0, Length[cl] - 1}]]];
Vlist = stD["slopes"]; Vof = AssociationThread[labels -> Vlist];
chk["(B0) the nine certified V_b(0) of start.m are balls of radius < 10^-30 and pairwise disjoint (max radius " <> sci[Max[Vlist[[All, 2]]]] <> ")",
  Max[Vlist[[All, 2]]] < 10^-30 && AllTrue[Subsets[Range[9], {2}], bDisjoint[Vlist[[#[[1]]]], Vlist[[#[[2]]]]] &]];
ballsOf[s_] := Association[Table[b -> toBall[s[b]], {b, labels}]];
containOK[s_] := Module[{B = ballsOf[s]}, AllTrue[labels, bSubset[B[#], Vof[#]] &]];
sepOK[s_] := Module[{B = ballsOf[s]}, AllTrue[labels, Function[b, AllTrue[DeleteCases[clLabels[clusterOf[b]], b], bDisjoint[B[#], Vof[b]] &]]]];
Sb = ballsOf[thS];
Print["  INFO enclosures of the exact slopes: max radius ", sci[Max[Values[Sb][[All, 2]]]]];
chk["(B1) TRUE CONTAINMENT: for every label b the enclosure of the exact s_b lies inside the certified V_b(0) (bSubset), so s_b is in V_b(0)", containOK[thS]];
chk["(B2) for every label b the enclosures of the exact slopes of the other labels of its cluster are disjoint from V_b(0) (20 + 12 ordered pairs)", sepOK[thS]];
thBalls = Association[thD["slopeBalls"]];
chk["(B3) consistency: the enclosure here and the start theory's recorded enclosure of s_b (start-theory.m slopeBalls, 300 bits) intersect for every label",
  Sort[Keys[thBalls]] === Sort[labels] && AllTrue[Values[thBalls], ballQ9] && AllTrue[labels, ! bDisjoint[Sb[#], thBalls[#]] &]];
ctrl["(B1) containment with the slopes of 3 and 3' exchanged", containOK[swap33p[thS]] === False];
ctrl["(B2) separation with the slopes of 3 and 3' exchanged", sepOK[swap33p[thS]] === False];
sMoved = thS; sMoved["1"] = redZ[thS["1"] + 2 Vof["1"][[2]] zz^30];
ctrl["(B1) s_1 moved off its ball by 2 i r(V_1(0)) (still purely imaginary)", containOK[sMoved] === False];
margins = Association[Table[b -> N[(Abs[Sb[b][[1]] - Vof[b][[1]]] + Sb[b][[2]])/Vof[b][[2]], 10], {b, labels}]];
Print["  INFO fraction of r(V_b(0)) used by the enclosure of s_b, (|c_V - c_S| + r_S)/r_V (containment needs <= 1; display only): ",
  Table[b -> sci[margins[b]], {b, labels}], ";  radii r(V_b(0)): ", Table[b -> sci[Vof[b][[2]]], {b, labels}]];
sepMin = Min[Flatten[Table[Module[{c = Sb[cc][[1]], v = Vof[b][[1]]}, N[Abs[c - v], 10]], {b, labels}, {cc, DeleteCases[clLabels[clusterOf[b]], b]}]]];
Print["  INFO least distance from an exact slope to the centre of another label's V_b(0) in its cluster (display only): ", sfn[sepMin, 10]];
chk["S3: every input still has its pinned SHA-256 at the end of the run", Table[sha[p[[2]]], {p, pins}] === pins[[All, 3]]];

(* ================================================================== OUTPUT ================================================================== *)
outData = <|"item" -> "O2 S2.13 op-slopes / V_0 (e8-s213.wls)",
   "inputs" -> Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "inputRoots" -> <|"PROJ" -> "the project folder (argument 1)", "TRACK" -> "the unpack of PROJ/scripts/e8-track.tar.gz (argument 2), holding work/route2e8/track/data/e8op-slopes-d.m"|>,
   "d" -> dX, "dRoot" -> dRoot, "labels" -> labels, "clusters" -> <|"plus2" -> clPlus, "minus2" -> clMinus|>,
   "slopesExact" -> Normal[thS], "purelyImaginary" -> True, "distinctInCluster" -> True,
   "imagPartsDisplay" -> Normal[Map[N[#, 20] &, imN]], "leastGapDisplay" -> {N[gapPlus, 20], N[gapMinus, 20]},
   "containmentUsedFractionDisplay" -> Normal[margins],
   "notes" -> {"EXACT: op's slopes (e8op-slopes-d.m) = the theory's slopesExact = (Lambda0/2) w^(b).(M Cinv d) = op's gradients . Cinv d (270 walls)",
     "EXACT: every slope purely imaginary (s + conj s = 0, conj: zeta -> zeta^-1); pairwise distinct within each cluster, hence distinct imaginary parts",
     "BALL: the enclosure of each exact s_b lies inside the certified V_b(0) of start.m (true containment, vt-arith bSubset at 400 bits); the other labels' exact slopes of the cluster lie outside V_b(0)",
     "display values (imagParts, gaps, margins) are numerical, not used by any check"}|>;
endRun["complete"],
abortEnd[]];   (* round 2, F0(b): the end of block 2 *)
