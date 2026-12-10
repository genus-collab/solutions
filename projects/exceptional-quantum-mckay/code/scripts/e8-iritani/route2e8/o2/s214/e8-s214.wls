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
(* e8-s214.wls [PROJ] : E8 Iritani form, Part A, Route 2, O2 item S2.14 "op-basis" (O2 brief BRIEF-O2.txt, THE ITEMS s214; plan agreed by the user
   on 13 Oct 2026).  The port to E8 of E7's e7-basis-body.wls (P/work/route2e7/rE7), in BALL arithmetic with the pinned vt-arith.wl at 400 bits.
   ASCII only; one kernel; every input read in place, read only, and bound by its full SHA-256 before it is loaded (a mismatch stops the script).
   PROJ = the project folder (default [PROJECT]); F = PROJ/cluster/e8-track-final/e8-track-survey, the copy-back of the S2.11
   CERTIFIED run (anchor = sha256 of F/CODE-SHA256SUMS.txt = 0e43a0cc...).
   WHAT IT CHECKS (a supplementary certified check of a statement proved by hand, lem:E8Inorm = lem:E7Inorm transferred; the proof is the
   structural argument, this script is not the proof).  At t = 1/10000, the end of the certified start piece (s = t/R = 1/2, R = 1/5000), from
   start.m's end balls l_b and the defdata strings (jo, nStart, k0), for every label b:
     P_b = the image in the l-plane, at the height index k0(b), of the horizontal ray rho_b = u_b + (-1)^k0 [0, inf) (the thimble path of the
           decomposition lemma);  S_b = the certified straight string, from A = l_b + 2 pi i nStart(b) to the far end B = log 50 + max_c Re l_c +
           i pi k0(b).  With w := (-1)^k0 u_b (Re w > 0), both are graphs over Re l >= Re l_b inside the band |Im l - pi k0| <= |arg w| <= |Im w|/Re w.
     Every obstacle O = l_c + 2 pi i n in that band, to the right of the start (|u_c| > |u_b|), must lie strictly on the same side of P_b and of S_b:
     relative to P_b, O is above iff Im((-1)^k0 u_c) > Im w (the circle |zeta| = |u_c| in the right half plane meets the line Im zeta = Im w once,
     and arg increases with Im there); relative to S_b (directed A -> B), O is above iff Im[(O - A) conj(B - A)] > 0.
   NEW against E7: (i) each certified side is compared with the sign PREDICTED from the exact slopes, Im((s_c - s_b)/Lambda0) with s_b = V_b(0)
   the exact slopes of start-theory.m (polynomials in zeta120 = FormalZ, evaluated here in ball arithmetic); (ii) every in-band obstacle must be an
   obstacle of b's own cluster at the height index k0 (sigma_c + 2 n = k0), i.e. an obstacle the hand proof covers; (iii) the lifts outside
   nStart +- 3 are excluded from the band by an explicit bound; (iv) the labels with in-band obstacles to the right are printed (non-vacuity);
   (v) the start A of S_b is certified to be the start Log w + i pi k0 of P_b (|Im A - pi k0| <= band < pi/2; exp(A - i pi k0) = w by construction).
   The obstacles l_jo + 2 pi i n (n != nStart) have |u| = |u_b| exactly: they lie on the vertical line through the start, where both graphs
   have only the point A, so they are never to the right (classified exactly, not by balls).
   READING: start.m, start-theory.m, e8-defdata.m and assembly.m through the e8s2 reader (safeGet/safeParse), whose exact lines 166-172 are taken
   from the pinned vtrack-assemble.wls after its SHA-256 check; vt-arith.wl by Get after its SHA-256 check.
   CONTROLS (counted; detected = PASS): the P_b sides flipped; the far end placed past an in-band obstacle (twice its abscissa) one height index
   lower; nStart + 1 on one string; one predicted sign negated; the reader refuses a Global symbol; the pin check refuses a copy of start.m with
   one byte altered; the kernel-message counter counts one deliberate printed message (Block-local count) and not its quieted twin.
   PASS RULE: every check passed, every control detected, the numbers of checks and controls equal the pinned expectation, zero kernel messages
   (printed messages counted by a Message handler).  OUTPUT (fail-closed): data/e8-s214.m only if the pass rule holds, after the last check (read back
   through the e8s2 reader before it is renamed into place), with "verdict" and "script" (the SHA-256 of First[$ScriptCommandLine]); otherwise data/e8-s214.FAILED.m.  Inputs recorded by root + relative path +
   SHA-256 (no absolute paths). *)
(* ROUND 2 (O2 fix round, BRIEF-O2-R2.txt, agreed 14 Oct 2026): the common fix F0 (attack-s214 MINOR-1, MINOR-2).  No check or control
   was removed or weakened; their labels and predicates are those of round 1.
   (a) Before the first check, the outputs of THIS script in data/ (e8-s214.m, e8-s214.FAILED.m, e8-s214.*.tmp, e8-s214-*.tmp; never the
       files of e8-s214b, which shares the folder) are deleted and the deletion is printed; then a provisional failure record
       data/e8-s214.FAILED.m is written (it stays if the kernel is killed); the final record replaces it, a passing run removes it.  The
       temporary files of the pin-check control are now named e8-s214-pincheck-*.tmp, so that (a) covers them.
   (b) Every stage after the definitions runs inside o2guard[stage, ..] = WithCleanup[CheckAbort[..], ..].  An Abort[] (a vt-arith contract
       abort, or any other) is caught by CheckAbort and ends in endRun with the verdict ABORTED: data/e8-s214.FAILED.m, the lines ABORTED
       and SOME CHECKS FAILED, Exit[1].  tc-launch's time and memory limits are NOT caught by CheckAbort (probe b-s214/r2probe, 13.0), but
       WithCleanup's cleanup runs when they fire: it writes the same ABORTED record and prints the same lines, and tc-launch then prints its
       own HARD TIME LIMIT / MEMORY LIMIT line and exits 124 / 125.  endRun runs under AbortProtect (one record, written whole).
   (c) The run stops with endRun after a failed S0 or I check (before vt-arith is loaded and before any ball arithmetic), after a failed B0
       or B1 (before the exact slopes are evaluated in ball arithmetic) and after a failed C0 (before the side tests). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
(* kernel messages: a handler counts every message that is PRINTED (the handler receives Hold[Message[..], printed]; quieted messages arrive
   with printed = False and are not counted; probe b-s214/probe1.log, 13.0) *)
msgCount = 0; msgFirst = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[m[[2]]], msgCount++; If[Length[msgFirst] < 10, AppendTo[msgFirst, ToString[Extract[m, 1, HoldForm], InputForm]]]]]];
(* F0 (b): o2guard[stage, body] evaluates body; an Abort that CheckAbort catches ends the run in endRun (verdict ABORTED, Exit[1]); if the
   evaluation leaves body in any other way before endRun ran (tc-launch's time or memory limit, an Exit of evaluated code), the cleanup writes
   the ABORTED record without calling Exit, so that tc-launch's own exit code (124 / 125) stands.  The stages are not nested (one flag). *)
o2origOut = $Output; o2runEnded = False; o2abortInfo = None; o2fin = False;
o2abortEnd[stage_, how_, exitQ_] := Block[{$Output = o2origOut}, o2abortInfo = <|"stage" -> stage, "how" -> how|>;
   Print[""]; Print["ABORTED in stage ", stage, ": ", how]; endRun["ABORTED", exitQ]];
SetAttributes[o2guard, HoldRest];
o2guard[stage_, body_] := (o2fin = False;
   WithCleanup[CheckAbort[body; o2fin = True, o2abortEnd[stage, "an Abort (caught by CheckAbort, e.g. a vt-arith contract abort)", True]],
    If[! o2fin && ! o2runEnded, o2abortEnd[stage, "the evaluation left this stage before endRun without an Abort that CheckAbort catches (tc-launch's time or memory limit, or an Exit of evaluated code)", False]]]);
expectPass = 37; expectCtrl = 7;     (* the pinned numbers: PASS lines (controls included: 13 + 7 + 4 + 6 checks, 7 controls) and controls *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failLabels, ToString[l]]];
   Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  [" <> ToString[info] <> "]"]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> ToString[l]]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
writeOut[data_, f_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Global`pkgPut[data, tmp];   (* read back through the e8s2 reader once it is defined (the output must be plain data), else by Get *)
   back = If[Length[DownValues[safeGet]] == 1, safeGet[tmp], Quiet[Check[Global`pkgGet[tmp], $Failed]]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
inputsSoFar[] := If[ListQ[hashRes] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
(* endRun[stage] is the only way the script ends ("S0", "I", "B", "C", "F0" at a STOP, "ABORTED" from o2guard, "complete" after the last check
   and control): it freezes the counts, prints the SUMMARY, writes ONE file and exits (exitQ = False only on o2guard's cleanup path, where
   tc-launch's own exit follows).  Round 2: under AbortProtect; the pass rule is unchanged; a passing run removes this run's provisional
   failure record; every other ending writes data/e8-s214.FAILED.m (also when the passing output could not be written) and leaves no
   data/e8-s214.m (F0 (a) removed any earlier one at the start). *)
endRun[stage_, exitQ_: True] := AbortProtect[Module[{pass, verdict, ok = False, okF},
   o2runEnded = True;
   pass = stage === "complete" && nFail == 0 && nCtrlSeen == nCtrl && nPass == expectPass && nCtrl == expectCtrl && msgCount == 0;
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "ABORTED", "ABORTED", stage === "complete", "SOME CHECKS FAILED", True, "STOPPED AT " <> ToString[stage]], "nPass" -> nPass, "nFail" -> nFail,
     "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen, "expectedPass" -> expectPass, "expectedCtrl" -> expectCtrl, "kernelMessages" -> msgCount, "stage" -> stage|>;
   If[stage === "ABORTED", verdict["aborted"] = o2abortInfo];
   section["SUMMARY"];
   Print["  checks: ", nPass, " passed (pinned expectation ", expectPass, "), ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected (pinned expectation ", expectCtrl, ");  kernel messages printed: ", msgCount, ";  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[msgCount > 0, Print["  the first kernel messages: ", msgFirst]];
   If[stage === "complete" && nFail == 0 && nCtrlSeen == nCtrl && ! pass,
    Print["  the pass rule fails: the numbers of checks or controls differ from the pinned expectation, or a kernel message was printed"]];
   If[pass,
    ok = TrueQ[writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF]];
    Print["  ", If[ok, "wrote " <> outF <> " (sha256 " <> sha[outF] <> "): verdict " <> verdict["result"] <> ", script sha256 " <> scriptSha,
      "the output " <> outF <> " could not be written (the read-back of the .tmp file did not return its verdict)"]];
    If[ok,
     If[Global`pkgFileExistsQ[failF], Global`pkgDeleteFile[failF]; Print["  removed this run's provisional failure record ", failF]];
     Print["ALL CHECKS PASSED"]; Exit[0]];
    verdict["result"] = "SOME CHECKS FAILED"; verdict["outputNotWritten"] = True];
   If[Global`pkgFileExistsQ[outF], Global`pkgDeleteFile[outF]; Print["  removed ", outF, " (written by this run before it ended without passing)"]];
   If[Global`pkgFileExistsQ[outF <> ".tmp"], Global`pkgDeleteFile[outF <> ".tmp"]];
   okF = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "script" -> scriptRec, "inputs" -> inputsSoFar[]|>, failF];
   Print["  ", If[TrueQ[okF], "wrote " <> failF <> " (sha256 " <> sha[failF] <> "): verdict " <> verdict["result"] <> ", " <> ToString[Length[failLabels]] <> " FAIL line(s)",
     "the failure record " <> failF <> " could not be written"], ";  data/e8-s214.m NOT written"];
   If[stage === "ABORTED", Print["ABORTED"]];
   Print["SOME CHECKS FAILED"]; If[exitQ, Exit[1]]]];

myArgs = Rest[$ScriptCommandLine];
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
projRoot = slashes[If[Length[myArgs] >= 1, myArgs[[1]], Global`pkgVProj]];
rootDir = <|"PROJ" -> projRoot, "TCWork" -> Global`TCWork|>;
outDir = Global`TCWork <> "/route2e8/o2/s214/data"; outF = outDir <> "/e8-s214.m"; failF = outDir <> "/e8-s214.FAILED.m";
hashRes = None;
Print["e8-s214.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ", the original file)"];
Print["  PROJ = ", projRoot, ";  work tree = ", Global`TCWork];

(* ====================================================================== F0 ====================================================================== *)
o2guard["F0",
section["F0  (BRIEF-O2-R2 R4 (a)) the outputs of THIS script left by an earlier run are deleted before the first check"];
o2own = {"e8-s214.m", "e8-s214.FAILED.m", "e8-s214.*.tmp", "e8-s214-*.tmp"};      (* never e8-s214b's files, which share data/ *)
o2stale = If[Global`pkgDirectoryQ[outDir], Global`pkgFileNames[o2own, outDir], {}];
Scan[DeleteFile, o2stale];
Print["  F0: deleted ", Length[o2stale], " file(s) of this script in ", outDir, ": ", If[o2stale === {}, "none present", StringRiffle[FileNameTake /@ o2stale, ", "]],
  "  (patterns ", StringRiffle[o2own, ", "], ")"];
If[Global`pkgDirectoryQ[outDir] && Global`pkgFileNames[o2own, outDir] =!= {}, Print["  F0: STOP -- these files could not be deleted: ", Global`pkgFileNames[o2own, outDir]]; endRun["F0"]];
o2prov = TrueQ[writeOut[<|"verdict" -> <|"result" -> "SOME CHECKS FAILED", "stage" -> "provisional: the run started; if this record remains, the run did not reach its end (the kernel was stopped)"|>,
     "script" -> scriptRec, "provisional" -> True|>, failF]];
Print["  F0: provisional failure record written: ", o2prov, " (", FileNameTake[failF], "; the final record replaces it, a passing run removes it)"];
];

(* ====================================================================== S0 ====================================================================== *)
o2guard["S0",
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script), the anchor, the e8s2 reader"];
Frel = "cluster/e8-track-final/e8-track-survey";
anchorSha = "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557";
pinSpec = {
   {"anchor", "PROJ", Frel <> "/CODE-SHA256SUMS.txt", anchorSha},
   {"finalAnchor", "PROJ", Frel <> "/results/final-anchor.txt", "c326176082fa7b89a8087464e0eab3ff5b462a2d000aafef4ffeee100a5aa146"},
   {"verdict", "PROJ", Frel <> "/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
   {"assembly", "PROJ", Frel <> "/results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"start", "PROJ", Frel <> "/results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
   {"theory", "PROJ", Frel <> "/results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"defdata", "PROJ", Frel <> "/work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"vtarith", "PROJ", Frel <> "/work/route2e8/cert8/tracker/vt-arith.wl", "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086"},
   {"assembler", "PROJ", Frel <> "/work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"}};
fileOf[name_] := Module[{p = SelectFirst[pinSpec, #[[1]] === name &]}, rootDir[p[[2]]] <> "/" <> p[[3]]];
pinOf[name_] := SelectFirst[pinSpec, #[[1]] === name &][[4]];
hashRes = Table[With[{f = rootDir[p[[2]]] <> "/" <> p[[3]]}, {p[[1]], f, Global`pkgFileExistsQ[f], sha[f]}], {p, pinSpec}];
Do[chk["S0 pin: " <> pinSpec[[i, 1]] <> " = " <> pinSpec[[i, 2]] <> "/" <> pinSpec[[i, 3]] <> " has the pinned SHA-256 " <> StringTake[pinSpec[[i, 4]], 8] <> "...",
   hashRes[[i, 4]] === pinSpec[[i, 4]], If[hashRes[[i, 4]] === pinSpec[[i, 4]], "", "found " <> hashRes[[i, 4]]]], {i, Length[pinSpec]}];
If[nFail > 0, Print["  S0: STOP -- an input is missing or differs from its pin; nothing else is evaluated."]; endRun["S0"]];
readText[f_] := FromCharacterCode[Global`pkgBinaryReadList[f, "Byte"]];
anchorTxt = readText[fileOf["anchor"]];
codeLines = {{pinOf["vtarith"], "./work/route2e8/cert8/tracker/vt-arith.wl"}, {pinOf["defdata"], "./work/route2e8/cert8/tracker/data/e8-defdata.m"},
   {pinOf["assembler"], "./work/route2e8/cert8/tracker/vtrack-assemble.wls"}};
chk["S0: the anchor file CODE-SHA256SUMS.txt lists vt-arith.wl, data/e8-defdata.m and vtrack-assemble.wls with exactly these SHA-256 (code and data bound by the anchor)",
  AllTrue[codeLines, StringContainsQ[anchorTxt, #[[1]] <> " *" <> #[[2]]] &]];
verdictTxt = readText[fileOf["verdict"]];
chk["S0: final-anchor.txt holds the anchor (the SHA-256 of CODE-SHA256SUMS.txt) and VERDICT.txt reads CERTIFIED (0, 6] with that anchor",
  readText[fileOf["finalAnchor"]] === anchorSha <> "\n" && StringStartsQ[verdictTxt, "VERDICT: CERTIFIED (0, 6]"] && StringContainsQ[verdictTxt, "anchor: CODE-SHA256SUMS.txt sha256 " <> anchorSha <> " = ANCHOR"]];
(* the e8s2 reader: the exact lines 166-172 of the pinned vtrack-assemble.wls (hashed above), evaluated as one parenthesised compound expression *)
asmLines = StringSplit[readText[fileOf["assembler"]], "\n", All];
rdLines = If[Length[asmLines] >= 172, asmLines[[166 ;; 172]], {}];
rdShape = Length[rdLines] == 7 && StringStartsQ[rdLines[[1]], "safeAllowed = {"] && StringStartsQ[rdLines[[2]], "safeFull = Map["] &&
   StringStartsQ[rdLines[[3]], "safeParse[s0_] := Module["] && StringStartsQ[rdLines[[7]], "safeGet[f_] := Module["];
If[rdShape, ToExpression["(\n" <> StringRiffle[rdLines, "\n"] <> "\n)"]];
chk["S0: the e8s2 reader (safeAllowed, safeFull, safeCodes, safeParse, safeGet) is the text of lines 166-172 of the pinned vtrack-assemble.wls, evaluated after its SHA-256 check",
  rdShape && Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1 && ListQ[safeFull]];
rdBad = safeParse["<|\"x\" -> Global`o2NotAllowedSymbol|>"]; rdGood = safeParse["<|\"x\" -> {1, 2/3, I}|>"];
ctrl["the reader refuses a data text holding a Global symbol (its twin with data atoms only is accepted)", rdBad === $Failed && rdGood === <|"x" -> {1, 2/3, I}|>];
(* the message counter of the pass rule: one deliberate message, printed in this log, must be counted (a Block-local counter, so the
   run's own count stays as it was); its quieted twin must not be counted *)
o2probe::ctl = "a deliberate message of the counter control (expected here; not counted by the pass rule)";
msgProbe = Block[{msgCount = 0, msgFirst = {}}, Message[o2probe::ctl]; Quiet[Message[o2probe::ctl]]; msgCount];
ctrl["the kernel-message counter of the pass rule counts a printed message (one deliberate message above) and not its quieted twin", msgProbe === 1];
(* the pin check itself: a copy of start.m with one byte altered must not match the pin (its unaltered copy must) *)
Module[{b = Global`pkgBinaryReadList[fileOf["start"], "Byte"], f1 = outDir <> "/e8-s214-pincheck-copy.tmp", f2 = outDir <> "/e8-s214-pincheck-altered.tmp", s1, s2, st0},
  If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
  st0 = Global`pkgOpenWrite[f1, BinaryFormat -> True]; BinaryWrite[st0, b]; Close[st0];
  b[[200]] = If[b[[200]] == 49, 50, 49];
  st0 = Global`pkgOpenWrite[f2, BinaryFormat -> True]; BinaryWrite[st0, b]; Close[st0];
  s1 = sha[f1]; s2 = sha[f2]; Global`pkgDeleteFile[f1]; Global`pkgDeleteFile[f2];
  ctrl["the pin check refuses a copy of start.m with one byte altered (the unaltered copy matches the pin)", s1 === pinOf["start"] && s2 =!= pinOf["start"]]];
st = safeGet[fileOf["start"]]; th = safeGet[fileOf["theory"]]; dd = safeGet[fileOf["defdata"]]; asm = safeGet[fileOf["assembly"]];
chk["S0: start.m, start-theory.m, e8-defdata.m and assembly.m parse through the e8s2 reader to associations (plain data only)", AllTrue[{st, th, dd, asm}, AssociationQ]];
If[nFail > 0, Print["  S0: STOP -- a data file was refused by the reader."]; endRun["S0"]];
];

(* ====================================================================== I ====================================================================== *)
o2guard["I",
section["I  INTEGRITY of the certified data"];
ballOK[b_] := ListQ[b] && Length[b] == 2 && ExactNumberQ[b[[1]]] && MatchQ[b[[2]], _Integer | _Rational] && b[[2]] >= 0;
chk["I1: assembly.m is certified on (0, 6], version tracker-v3-e8, not synthetic, not testOnly, not partial, link None",
  asm["certified"] === True && asm["range"] === {0, 6} && asm["version"] === "tracker-v3-e8" && asm["synthetic"] === False && asm["testOnly"] === False &&
   asm["partial"] === False && Lookup[asm, "link", "absent"] === None];
chk["I2: the assembly records start.m and start-theory.m with exactly the SHA-256 of the files read here",
  AssociationQ[asm["inputs"]] && asm["inputs"]["start"] === pinOf["start"] && asm["inputs"]["theory"] === pinOf["theory"]];
chk["I3: start.m: R = 1/5000, tEnd = 1/10000 (s = t/R, so s = 1/2 is t = 1/10000), ok, checks {74, 0}, version tracker-v3-e8, its manifest records the pinned defdata",
  st["R"] === 1/5000 && st["tEnd"] === 1/10000 && st["ok"] === True && st["checks"] === {74, 0} && st["version"] === "tracker-v3-e8" &&
   AssociationQ[st["manifest"]] && st["manifest"]["defdata"] === pinOf["defdata"]];
ell = st["endBalls"];
chk["I4: start.m holds nine end balls (exact centre, exact radius >= 0), nine slope balls V_b(0), nine integer sigma and nine EMPTY end bend lists (straight strings at t = 1/10000)",
  ListQ[ell] && Length[ell] == 9 && AllTrue[ell, ballOK] && ListQ[st["slopes"]] && Length[st["slopes"]] == 9 && AllTrue[st["slopes"], ballOK] &&
   st["endBends"] === ConstantArray[{}, 9] && ListQ[st["sigma"]] && Length[st["sigma"]] == 9 && AllTrue[st["sigma"], IntegerQ]];
labs = dd["labels"]; clusters = dd["clusters"]; strings = dd["strings"]; sigma = st["sigma"];
chk["I5: start-theory.m: ok, checks {81, 0}, labelsOK, bound to this start.m (startSha), exact slopes keyed by the nine labels",
  th["ok"] === True && th["checks"] === {81, 0} && th["labelsOK"] === True && th["startSha"] === pinOf["start"] && ListQ[th["slopesExact"]] &&
   Sort[Keys[Association[th["slopesExact"]]]] === Sort[labs]];
L0of[b_] := First[Select[clusters, MemberQ[#["labels"], b] &]]["Lambda0"];
clOf[b_] := First[FirstPosition[clusters[[All, "labels"]], b]];
specOK = labs === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Length[clusters] == 2 &&
   Sort[{#["Lambda0"], Sort[#["labels"]], #["k"]} & /@ clusters] === {{-2, {2, 3, 6, 9}, 4}, {2, {1, 4, 5, 7, 8}, 5}} && Length[strings] == 9 &&
   AllTrue[Range[9], strings[[#]]["label"] === labs[[#]] && strings[[#]]["jo"] === # && IntegerQ[strings[[#]]["nStart"]] &&
      strings[[#]]["k0"] === If[L0of[#] == 2, 0, 1] &];
chk["I6: e8-defdata.m: labels 1, 2, 2', 3, 3', 4, 4', 5, 6; clusters {2, 2', 4, 6} over -2 (k = 4) and {1, 3, 3', 4', 5} over +2 (k = 5); string s has label s, jo = s, k0 = 0 over +2, 1 over -2", specOK];
If[! specOK, Print["  STOP -- the string specification is not the expected one; nothing else is evaluated."]; endRun["S0"]];
chk["I7: height indices: sigma_jo + 2 nStart = k0 for every string (sigma from start.m; the certified relation of assemble.log:580)",
  AllTrue[strings, sigma[[#["jo"]]] + 2 #["nStart"] === #["k0"] &], ToString[Table[{s["label"], sigma[[s["jo"]]], s["nStart"], s["k0"]}, {s, strings}]]];
(* F0 (c): the ball arithmetic below relies on every S0 and I check *)
If[nFail > 0, Print["  I: STOP -- a check of S0 or I failed (above); vt-arith is not loaded and no ball arithmetic runs on rejected data."]; endRun["I"]];
];

(* ====================================================================== B ====================================================================== *)
o2guard["B-load",
section["B  BALL ARITHMETIC (pinned vt-arith.wl) and the exact slopes"];
Global`pkgGet[fileOf["vtarith"]];
];
o2guard["B",      (* a separate top-level expression: parsed after the package was loaded, so its symbols resolve to VTArith` *)
chk["B0: vt-arith.wl loaded (pinned, by Get after its SHA-256 check): package VTArith` with 400 significant bits", MemberQ[$Packages, "VTArith`"] && VTArith`$VTBits === 400];
piB = bPi[]; piLow = Re[piB[[1]]] - piB[[2]];
zPow[k_] := zPow[k] = bCis2Pi[k/120];
polyBall[p_] := Module[{cl = CoefficientList[p, \[FormalZ]]}, Fold[bAdd, {0, 0}, Table[If[cl[[k]] === 0, {0, 0}, bScale[zPow[k - 1], cl[[k]]]], {k, Length[cl]}]]];
slopeEx = Association[th["slopesExact"]];
polyOK = AllTrue[labs, PolynomialQ[slopeEx[#], \[FormalZ]] && AllTrue[CoefficientList[slopeEx[#], \[FormalZ]], IntegerQ] && Exponent[slopeEx[#], \[FormalZ]] < 120 &];
chk["B1: the nine exact slopes are polynomials in zeta120 = FormalZ with integer coefficients and degree < 120 (evaluated at exp(2 pi i/120) in ball arithmetic)", polyOK];
If[nFail > 0, Print["  B: STOP -- B0 or B1 failed; the exact slopes are not evaluated in ball arithmetic."]; endRun["B"]];
exB = Table[polyBall[slopeEx[labs[[b]]]], {b, 9}];
Vb0 = st["slopes"];
bindOK = Table[bSubset[exB[[b]], Vb0[[b]]] && AllTrue[Complement[Range[9], {b}], Function[c, bDisjoint[exB[[b]], Vb0[[c]]]]], {b, 9}];
chk["B2: binding of the labels: the exact slope of every label lies INSIDE the certified ball V_b(0) of start.m (true containment) and outside the eight other balls",
  AllTrue[bindOK, TrueQ], ToString[bindOK]];
samePairs = Select[Tuples[Range[9], 2], #[[1]] != #[[2]] && clOf[#[[1]]] == clOf[#[[2]]] &];
predTab = Association[Table[pr -> bSignIm[bScale[bSub[exB[[pr[[2]]]], exB[[pr[[1]]]]], 1/L0of[pr[[1]]]]], {pr, samePairs}]];
pred[b_, c_] := predTab[{b, c}];
chk["B3: the predicted side sign of the obstacle c for the string b, sign Im((s_c - s_b)/Lambda0), is certified nonzero for all 32 ordered same-cluster pairs and antisymmetric",
  Length[samePairs] == 32 && AllTrue[samePairs, pred @@ # != 0 && pred @@ # == -pred @@ Reverse[#] &]];
Print["  predicted signs (string b: obstacle c -> sign Im((s_c - s_b)/Lambda0)):"];
Do[Print["    ", labs[[b]], " (Lambda0 = ", L0of[b], "): ", StringRiffle[Table[labs[[c]] <> " " <> If[pred[b, c] > 0, "+", "-"], {c, Select[Range[9], # != b && clOf[#] == clOf[b] &]}], ", "]], {b, 9}];
];

(* ====================================================================== C ====================================================================== *)
o2guard["C",
section["C  [P_b] = [S_b] AT t = 1/10000: sides of the in-band obstacles (port of e7-basis)"];
uB = bExp /@ ell;
chk["C0: exp of the nine log balls succeeded", FreeQ[uB, $Failed]];
If[nFail > 0, Print["  C: STOP -- C0 failed; the side tests are not run."]; endRun["C"]];
imBall[b_] := {Im[b[[1]]], b[[2]]};
sgnR[b_] := Which[Re[b[[1]]] - b[[2]] > 0, 1, Re[b[[1]]] + b[[2]] < 0, -1, True, 0];   (* certified sign of a real ball *)
maxReLow = Max[Table[Re[e[[1]]] - e[[2]], {e, ell}]]; maxReUp = Max[Table[Re[e[[1]]] + e[[2]], {e, ell}]];
log50 = bLogR[50];
farBall[k0_] := bAdd[bAdd[log50, {(maxReLow + maxReUp)/2, (maxReUp - maxReLow)/2}], bScale[piB, I k0]];   (* encloses log 50 + max_c Re l_c + i pi k0 *)
Mim = Max[Table[Abs[Im[e[[1]]]] + e[[2]], {e, ell}]];   (* |Im l_c| <= Mim for every label *)
(* basisCheck[string, options]: the per-string test.  Options: "flipP" (control: P_b sides flipped), "far" (a far-end ball instead of the
   certified one), "nsShift" (control: nStart + shift), "negPred" ({c, n}: control, that obstacle's predicted sign negated). *)
Options[basisCheck] = {"flipP" -> False, "far" -> Automatic, "nsShift" -> 0, "negPred" -> None};
basisCheck[sp_, OptionsPattern[]] := Module[{b = sp["jo"], ns = sp["nStart"] + OptionValue["nsShift"], k0 = sp["k0"], A, Bf, w, band, rows = {}, okClass = True,
    okSides = True, okPred = True, nRight = 0, wpos, farOK, hA, okStart},
   A = bAdd[ell[[b]], bScale[piB, 2 I ns]];
   Bf = If[OptionValue["far"] === Automatic, farBall[k0], OptionValue["far"]];
   w = bScale[uB[[b]], (-1)^k0];
   wpos = Re[w[[1]]] - w[[2]] > 0;
   band = If[wpos, (Abs[Im[w[[1]]]] + w[[2]])/(Re[w[[1]]] - w[[2]]), Infinity];      (* |arg w| <= |Im w|/Re w *)
   (* the lifts |n - ns| >= 4 never reach the band: |Im O - pi k0| >= 2 pi |n| - Mim - pi k0 *)
   farOK = wpos && (2 (ns + 4) - k0) piLow - Mim > band && (8 - 2 ns + k0) piLow - Mim > band;
   (* the start of S_b is the start of P_b: exp(A - i pi k0) = (-1)^k0 u_b = w holds by construction (l_b is a log of u_b), and
      |Im A - pi k0| <= band < pi/2 makes A - i pi k0 the PRINCIPAL Log w (|arg w| <= |Im w|/Re w <= band); certified on the balls *)
   hA = bSub[imBall[A], bScale[{Re[piB[[1]]], piB[[2]]}, k0]];
   okStart = wpos && Abs[hA[[1]]] + hA[[2]] <= band && band < 3/2;
   Do[If[! (c == b && n == ns), Module[{O, hO, inBand, cand, rel, sP, sS, pr},
       O = bAdd[ell[[c]], bScale[piB, 2 I n]];
       hO = bSub[imBall[O], bScale[{Re[piB[[1]]], piB[[2]]}, k0]];                         (* Im O - pi k0, a real ball *)
       inBand = ! (Abs[hO[[1]]] - hO[[2]] > band);
       If[inBand,
        cand = clOf[c] == clOf[b] && sigma[[c]] + 2 n == k0;                                 (* an obstacle of b's cluster at the height index k0 *)
        rel = Which[c == b, -1,                                                           (* |u_c| = |u_b| exactly: on the vertical through A *)
          bAbsLow[uB[[c]]] > bAbsUp[uB[[b]]], 1, bAbsUp[uB[[c]]] < bAbsLow[uB[[b]]], -1, True, 0];
        Which[! cand, okClass = False; AppendTo[rows, <|"obstacle" -> {labs[[c]], n}, "kind" -> "in the band, NOT an obstacle of the cluster at the height index k0"|>],
         rel == 0, okClass = False; AppendTo[rows, <|"obstacle" -> {labs[[c]], n}, "kind" -> "undecided |u_c| vs |u_b|"|>],
         rel == -1, AppendTo[rows, <|"obstacle" -> {labs[[c]], n}, "kind" -> If[c == b, "same modulus (vertical through the start)", "left of the start"]|>],
         True, nRight++;
         sP = (-1)^k0 sgnR[imBall[bSub[uB[[c]], uB[[b]]]]] If[TrueQ[OptionValue["flipP"]], -1, 1];
         sS = sgnR[imBall[bMul[bSub[O, A], bConj[bSub[Bf, A]]]]];
         pr = If[c == b, 0, pred[b, c]] If[OptionValue["negPred"] === {c, n}, -1, 1];
         AppendTo[rows, <|"obstacle" -> {labs[[c]], n}, "kind" -> "right", "sideP" -> sP, "sideS" -> sS, "pred" -> pr|>];
         If[sP == 0 || sS == 0 || sP != sS, okSides = False];
         If[pr == 0 || sP != pr || sS != pr, okPred = False]]]]], {c, 9}, {n, ns - 3, ns + 3}];
   <|"label" -> sp["label"], "ok" -> (wpos && okStart && farOK && okClass && okSides && okPred), "wpos" -> wpos, "okStart" -> okStart, "farLifts" -> farOK, "okClass" -> okClass, "okSides" -> okSides,
     "okPred" -> okPred, "band" -> N[band, 6], "nRight" -> nRight, "rows" -> rows|>];
res = basisCheck /@ strings;
Do[Print["  string ", r["label"], ": band |Im l - pi k0| <= ", ToString[N[r["band"], 4]], ";  in-band obstacles: ", Length[r["rows"]], ", to the right of the start: ", r["nRight"],
   If[r["rows"] === {}, "", ";  " <> StringRiffle[Table[ToString[x["obstacle"]] <> " " <> If[x["kind"] === "right", "right: P_b " <> ToString[x["sideP"]] <> ", S_b " <> ToString[x["sideS"]] <>
          ", predicted " <> ToString[x["pred"]], x["kind"]], {x, r["rows"]}], "; "]]], {r, res}];
chk["C1: for every string Re w > 0 (w = (-1)^k0 u_b); the start A = l_b + 2 pi i nStart of S_b is the start Log w + i pi k0 of P_b (|Im A - pi k0| <= band < pi/2); the lifts outside nStart +- 3 stay out of the band (2 pi |n| - max|Im l_c| - pi k0 > band)",
  AllTrue[res, #["wpos"] && #["okStart"] && #["farLifts"] &]];
chk["C2: every obstacle in the band (lifts nStart +- 3) is an obstacle of b's own cluster at the height index k0 (sigma_c + 2 n = k0), with |u_c| vs |u_b| decided",
  AllTrue[res, #["okClass"] &]];
chk["C3: for every label, every in-band obstacle to the right of the start lies strictly on the same side of P_b and of S_b (certified): [P_b] = [S_b] at t = 1/10000",
  AllTrue[res, #["okSides"] &]];
chk["C4: NEW: every such certified side equals the sign predicted from the exact slopes, sign Im((s_c - s_b)/Lambda0)", AllTrue[res, #["okPred"] &]];
inBandLabels = Select[res, #["nRight"] > 0 &][[All, "label"]];
chk["C5: the check is not vacuous: some labels have in-band obstacles to the right of their start", Total[res[[All, "nRight"]]] > 0,
  "labels with in-band obstacles to the right: " <> ToString[inBandLabels] <> ";  counts " <> ToString[res[[All, "nRight"]]]];
];

o2guard["K",
section["K  CONTROLS (each must be detected by its targeted condition)"];
ctrl["the sides of P_b flipped: a P_b / S_b mismatch is found", AnyTrue[basisCheck[#, "flipP" -> True] & /@ strings, ! #["okSides"] &]];
rightRows = Flatten[Table[Map[Append[#, "string" -> r["label"]] &, Select[r["rows"], #["kind"] === "right" &]], {r, res}], 1];
(* far end past an in-band obstacle with sides -1 (below the string), at twice its abscissa, one height index lower: the segment passes below
   the obstacle, which stays below P_b, so the S_b side flips (E7's e7-basis control) *)
farCase = SelectFirst[rightRows, #["sideP"] == -1 &, None];
ctrl["the far end placed past an in-band obstacle below the string (twice its abscissa) and one height index lower: a P_b / S_b mismatch is found" <>
   If[AssociationQ[farCase], " (string " <> farCase["string"] <> ", obstacle " <> ToString[farCase["obstacle"]] <> ")", " (NO in-band obstacle with side -1: control not constructible)"],
  AssociationQ[farCase] && Module[{sp = SelectFirst[strings, #["label"] === farCase["string"] &], b, ns, k0, c, n, A, O, r},
    b = sp["jo"]; ns = sp["nStart"]; k0 = sp["k0"]; c = First[FirstPosition[labs, farCase["obstacle"][[1]]]]; n = farCase["obstacle"][[2]];
    A = bAdd[ell[[b]], bScale[piB, 2 I ns]]; O = bAdd[ell[[c]], bScale[piB, 2 I n]];
    r = basisCheck[sp, "far" -> bAdd[{Re[A[[1]]] + 2 (Re[O[[1]]] - Re[A[[1]]]), 0}, bScale[piB, I (k0 - 1)]]];
    ! r["okSides"] && AnyTrue[r["rows"], #["obstacle"] === farCase["obstacle"] && #["kind"] === "right" && #["sideS"] == 1 && #["sideP"] == -1 &]]];
(* nStart + 1 on one string (the first with an in-band obstacle to the right): its start moves 2 pi up, off the start of P_b; the targeted
   condition is okStart (dev run 1: every in-band obstacle to the right lies BELOW both graphs, so the shifted segment, which starts 2 pi higher,
   still has them below: the side test alone cannot see this shift, the start condition does) *)
nsCase = If[rightRows === {}, None, First[rightRows]];
ctrl["nStart + 1 on one string: its start is no longer the start of P_b (|Im A - pi k0| > band): the string is refused" <>
   If[AssociationQ[nsCase], " (string " <> nsCase["string"] <> ")", " (no in-band obstacle: control not constructible)"],
  AssociationQ[nsCase] && Module[{r = basisCheck[SelectFirst[strings, #["label"] === nsCase["string"] &], "nsShift" -> 1]},
    ! r["okStart"] && ! r["ok"]]];
predCase = If[rightRows === {}, None, First[rightRows]];
ctrl["one predicted sign negated: the comparison with the exact prediction finds the mismatch" <>
   If[AssociationQ[predCase], " (string " <> predCase["string"] <> ", obstacle " <> ToString[predCase["obstacle"]] <> ")", " (no in-band obstacle: control not constructible)"],
  AssociationQ[predCase] && Module[{r = basisCheck[SelectFirst[strings, #["label"] === predCase["string"] &], "negPred" -> {First[FirstPosition[labs, predCase["obstacle"][[1]]]], predCase["obstacle"][[2]]}]},
    r["okSides"] && ! r["okPred"]]];
];

(* ====================================================================== OUTPUT ====================================================================== *)
o2guard["OUTPUT",
outData = <|"inputs" -> Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "t" -> 1/10000, "s" -> 1/2,
   "strings" -> res,
   "inBandLabels" -> inBandLabels,
   "predicted" -> Normal[KeyMap[labs[[#]] &, predTab]],
   "controls" -> <|"far" -> farCase, "nStart" -> nsCase, "pred" -> predCase|>,
   "inputRoots" -> <|"PROJ" -> "the project folder (argument 1)", "TCWork" -> "the work/ folder (TCWORK-ROOT.txt) of the tree holding e8-s214.wls"|>,
   "notes" -> {"S2.14 op-basis (E8 Route 2, O2): [P_b] = [S_b] at t = 1/10000 (s = 1/2) in ball arithmetic; a supplementary check of lem:E8Inorm (the proof is the hand argument)",
     "sides: P_b by sign Im((-1)^k0 (u_c - u_b)); S_b by sign Im[(O - A) conj(B - A)], B the ball enclosing log 50 + max_c Re l_c + i pi k0; prediction sign Im((s_c - s_b)/Lambda0) from the exact slopes of start-theory.m",
     "obstacles l_jo + 2 pi i n (n != nStart) have |u| = |u_b| exactly: classified as on the vertical line through the start",
     "inputs: root + path relative to it, with the SHA-256 found at run time (equal to the pinned one, else the script stops)"}|>;
endRun["complete"];
];
