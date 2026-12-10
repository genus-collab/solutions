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
(* e8-s214b.wls [PROJ] : E8 Iritani form, Part A, Route 2, O2 item S2.14b "sliver + far end" (O2 brief BRIEF-O2.txt, THE ITEMS s214b; decisions
   D1 = b and D4 = a; plan agreed by the user on 13 Oct 2026).  BALL / Taylor-model arithmetic (the pinned vt-arith.wl, vt-core.wl at 400 bits).
   ASCII only; one kernel; every input read in place, read only, and bound by its full SHA-256 before it is loaded (a mismatch stops the script).
   PROJ = the project folder (default [PROJECT]); F = PROJ/cluster/e8-track-final/e8-track-survey (S2.11 CERTIFIED run,
   anchor 0e43a0cc...).  s = t/R with R = 1/5000 (the start's own parameter): s in [0, 1/2] is t in [0, 1/10000].
   WHAT IT DOES (computations that check statements proved by hand; the hand step that uses them is in the build report build-s214-REPORT.txt):
   (R) RERUN of the pinned start construction: the pinned files of F (vtrack-start.wls, vt-arith.wl, vt-core.wl, vt-events.wl, vt-wall.wl,
       e8-def.wl, data/e8-defdata.m, data/e8-coef.m, data/e8-group-data.m) are copied into data/startcopy/ of this script's folder (never run in
       F), their SHA-256 checked again, and vtrack-start.wls is evaluated by Get with $ScriptCommandLine = {copy, e8-def.wl, 1/5000, n=60,
       out=data/startcopy/start-rerun.m} (exactly the arguments of F/start.sbatch:22); its own output goes to data/startcopy/vtrack-start-output.txt.
       It must pass its own 74 checks; its manifest must equal start.m's; its V_b(0) balls and end balls are compared with F's start.m: identical,
       or (Mathematica 13.0 here, 13.2.1 on Stanage) overlapping / contained -- the script says which, label by label.
   (P) THE P_b SIDE: from the rerun's TMs F_b(s) = log(1 + x_b(s)), x_b = R s V_b(s)/Lambda0 (vtrack-start keeps the TM of V_b local, so x_b is
       recovered as exp(F_b) - 1, an exact identity enclosed by tmExp), the TM of (V_c(s) - V_b(s))/Lambda0 = (x_c - x_b)/(R s) for the 16
       same-cluster pairs; Im((V_c(s) - V_b(s))/Lambda0) is certified sign-definite on s in [0, 1/2] and its sign is the one predicted from the
       exact slopes of start-theory.m, sign Im((s_c - s_b)/Lambda0).  Consistency: at s = 0 the TM contains the exact value (s_c - s_b)/Lambda0
       and overlaps (V_c(0) - V_b(0))/Lambda0 from start.m's balls.
   (S) THE S_b SIDE: a port of the pinned check (4) of vtrack-start.wls (lines 181-200), with the far-end constant K as a parameter: for every
       string, every obstacle at the lifts nStart +- 3 and every far-end candidate js, c = Im[(O - A) conj(B_K - A)] (divided by s for the
       obstacles of the start's own cluster at its height index) is sign-definite on [0, 1/2], plus the pinned bound for the other lifts.
       K = 50: a regression of the port (all strings pass; the least |c| per string equals the certified start.log:96-120 to 3 digits); and the
       sign of c/s of every cluster obstacle at the height index k0 equals the predicted sign.  K = 1000: the strings are straight and
       obstacle-free with the far-end constant 1000 too.
   (T) THE TRIANGLE (A, B_50, B_1000) holds no obstacle on (0, 1/10000]: for every string, every cluster obstacle at the height index k0 and every
       js, c_50/s and c_1000/s have the same strict sign on [0, 1/2] (so the obstacle is outside the closed triangle; a point of the triangle
       would need opposite signs); every other obstacle is outside the band |Im l - pi k0| <= |Im F_b(s)| that contains the triangle (both far
       ends lie at height pi k0, A at pi k0 + Im F_b): pi - 2 max_c sup_[0,1/2] |Im F_c| > 0, and sigma_c - k0 is odd for c outside b's cluster.
       Also Re((-1)^k0 u_c) = 2 Re(1 + x_c) > 0 on [0, 1/2] for every label, and Re(B_K - A) > 0 for K = 50, 1000.
   READING: start.m, start-theory.m, e8-defdata.m, assembly.m and the rerun's start-rerun.m through the e8s2 reader (lines 166-172 of the pinned
   vtrack-assemble.wls, evaluated after its SHA-256 check).  Pinned code by Get only after its SHA-256 check.
   CONTROLS (counted; detected = PASS): the reader refuses a Global symbol; the pin check refuses a copy with one byte altered; the ball comparator
   refuses an end ball of start.m moved off itself; one pair's sign flipped; a far end one height index lower placed past an in-band obstacle,
   refused by the straight-string port and by the triangle test (the obstacle is then certified INSIDE the triangle at s = 1/2); the
   kernel-message counter counts one deliberate printed message (Block-local count) and not its quieted twin; (round 2) PC1 and PC2, the
   16 pair TMs with b and c exchanged and with the wrong Lambda0 sign, through P3's own pipeline and comparator.
   PASS RULE: every check passed, every control detected, the numbers of checks and controls equal the pinned expectation, zero kernel messages.
   OUTPUT (fail-closed): a provisional data/e8-s214b.FAILED.m is written before the pinned construction runs (if that code stops the kernel, the
   record stays); data/e8-s214b.m only if the pass rule holds, after the last check (read back through the e8s2 reader; the provisional
   record is then removed); otherwise
   data/e8-s214b.FAILED.m.  Inputs recorded by root + relative path + SHA-256.  NAMES: the pinned vtrack-start.wls defines Global symbols (chk,
   sha, st, outF, args, npass, nfail, FTM, FtTM, sig, Vballs0, endBalls, ...); this script uses none of those names for its own objects. *)
(* ROUND 2 (O2 fix round, BRIEF-O2-R2.txt, agreed 14 Oct 2026).  No check or control was removed or weakened; their labels and predicates
   are those of round 1, except the "one pair's sign flipped" control, whose second conjunct is now the full P3 comparator (stronger).
   verify-s214 MINOR-3: P3, its "one pair's sign flipped" control and two NEW pipeline-level controls are built from ONE pipeline p3Rec (the
   TM of (V_c - V_b)/Lambda0 from x = exp(F) - 1, its range and certified sign) and ONE comparator p3OK; PC1: the 16 pair TMs built as
   (x_b - x_c) (b and c exchanged) and PC2: divided by the wrong Lambda0 sign must FAIL P3 for all 16 pairs, each with the sign opposite to
   the predicted one (the signs and ranges are printed).  Expected counts repinned: 55 checks + 9 controls = 64 PASS lines, 9 controls.
   F0 (attack-s214 MINOR-1, MINOR-2):
   (a) before the first check, the outputs of THIS script in data/ (e8-s214b.m, e8-s214b.FAILED.m, e8-s214b.*.tmp, e8-s214b-*.tmp; never
       e8-s214's files) are deleted and the deletion is printed; a provisional failure record data/e8-s214b.FAILED.m is written at once (and
       rewritten, as in round 1, just before the pinned construction runs); the final record replaces it, a passing run removes it.  The
       temporary files of the pin-check control are now named e8-s214b-pincheck-*.tmp, so that (a) covers them.
   (b) every stage after the definitions runs inside o2guard[stage, ..] = WithCleanup[CheckAbort[..], ..]: an Abort[] (a vt-arith contract
       abort in this script or in the pinned code, or any other) is caught by CheckAbort and ends in endRun with the verdict ABORTED
       (data/e8-s214b.FAILED.m, the lines ABORTED and SOME CHECKS FAILED, Exit[1]).  tc-launch's time and memory limits, and an Exit[1] of the
       pinned code (its stopFail), are NOT caught by CheckAbort (probe b-s214/r2probe, 13.0), but WithCleanup's cleanup runs: it writes the
       ABORTED record and prints the same lines, and the kernel then ends with tc-launch's code (124 / 125, with its HARD TIME LIMIT / MEMORY
       LIMIT line) or the pinned code's exit code.  endRun runs under AbortProtect.
   (c) the run stops with endRun after a failed S0 or I check (before the copies and the pinned construction), after a failed R check
       (before any computation on the rerun's TMs), and when the exact slopes are not integer polynomials (P0, before their ball evaluation). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
msgCount = 0; msgFirst = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[m[[2]]], msgCount++; If[Length[msgFirst] < 10, AppendTo[msgFirst, ToString[Extract[m, 1, HoldForm], InputForm]]]]]];
(* F0 (b): o2guard[stage, body] evaluates body; an Abort that CheckAbort catches ends the run in endRun (verdict ABORTED, Exit[1]); if the
   evaluation leaves body in any other way before endRun ran (tc-launch's time or memory limit, the pinned code's Exit), the cleanup writes
   the ABORTED record without calling Exit, so that the kernel's own exit code stands.  The stages are not nested (one flag). *)
o2origOut = $Output; o2runEnded = False; o2abortInfo = None; o2fin = False;
o2abortEnd[stage_, how_, exitQ_] := Block[{$Output = o2origOut}, o2abortInfo = <|"stage" -> stage, "how" -> how|>;
   If[stage === "R-rerun" && Head[capS] === OutputStream && MemberQ[Streams[], capS], Close[capS]];
   Print[""]; Print["ABORTED in stage ", stage, ": ", how];
   If[stage === "R-rerun", Print["  the pinned code's own output (its reason, if it stopped itself) is in ", capF]];
   endRun["ABORTED", exitQ]];
SetAttributes[o2guard, HoldRest];
o2guard[stage_, body_] := (o2fin = False;
   WithCleanup[CheckAbort[body; o2fin = True, o2abortEnd[stage, "an Abort (caught by CheckAbort, e.g. a vt-arith contract abort)", True]],
    If[! o2fin && ! o2runEnded, o2abortEnd[stage, "the evaluation left this stage before endRun without an Abort that CheckAbort catches (tc-launch's time or memory limit, or an Exit of the pinned code)", False]]]);
expectPass = 64; expectCtrl = 9;     (* the pinned numbers: PASS lines (controls included: S0 21 + I 4 + R 6 + P 19 + S 3 + T 2 = 55 checks, 9 controls) and controls; round 1: 62 and 7 (round 2 adds the pipeline controls PC1, PC2) *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {}; provisional = False;
pchk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failLabels, ToString[l]]];
   Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  [" <> ToString[info] <> "]"]]; ok];
pctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> ToString[l]]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha256of[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
writeOut[data_, f_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Global`pkgPut[data, tmp];   (* read back through the e8s2 reader once it is defined (the output must be plain data), else by Get *)
   back = If[Length[DownValues[safeGet]] == 1, safeGet[tmp], Quiet[Check[Global`pkgGet[tmp], $Failed]]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
inputsSoFar[] := If[ListQ[hashRes] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
(* endRun[stage]: the only way the script ends ("S0", "I", "R", "P", "F0", "rerun" at a STOP, "ABORTED" from o2guard, "complete" after the
   last check and control).  Round 2: under AbortProtect; the pass rule is unchanged; a passing run removes this run's provisional failure
   record; every other ending writes data/e8-s214b.FAILED.m (also when the passing output could not be written) and leaves no
   data/e8-s214b.m (F0 (a) removed any earlier one at the start); exitQ = False only on o2guard's cleanup path. *)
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
    ok = TrueQ[writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outFile]];
    Print["  ", If[ok, "wrote " <> outFile <> " (sha256 " <> sha256of[outFile] <> "): verdict " <> verdict["result"] <> ", script sha256 " <> scriptSha,
      "the output " <> outFile <> " could not be written (the read-back of the .tmp file did not return its verdict)"]];
    If[ok,
     If[Global`pkgFileExistsQ[failFile], Global`pkgDeleteFile[failFile]; Print["  removed this run's provisional failure record ", failFile]];   (* F0 (a): any e8-s214b.FAILED.m present now is this run's *)
     Print["ALL CHECKS PASSED"]; Exit[0]];
    verdict["result"] = "SOME CHECKS FAILED"; verdict["outputNotWritten"] = True];
   If[Global`pkgFileExistsQ[outFile], Global`pkgDeleteFile[outFile]; Print["  removed ", outFile, " (written by this run before it ended without passing)"]];
   If[Global`pkgFileExistsQ[outFile <> ".tmp"], Global`pkgDeleteFile[outFile <> ".tmp"]];
   okF = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "script" -> scriptRec, "inputs" -> inputsSoFar[]|>, failFile];
   Print["  ", If[TrueQ[okF], "wrote " <> failFile <> " (sha256 " <> sha256of[failFile] <> "): verdict " <> verdict["result"] <> ", " <> ToString[Length[failLabels]] <> " FAIL line(s)",
     "the failure record " <> failFile <> " could not be written"], ";  data/e8-s214b.m NOT written"];
   If[stage === "ABORTED", Print["ABORTED"]];
   Print["SOME CHECKS FAILED"]; If[exitQ, Exit[1]]]];

myArgs = Rest[$ScriptCommandLine];
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha256of[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
projRoot = slashes[If[Length[myArgs] >= 1, myArgs[[1]], Global`pkgVProj]];
rootDir = <|"PROJ" -> projRoot, "TCWork" -> Global`TCWork|>;
itemDir = Global`TCWork <> "/route2e8/o2/s214"; outDir = itemDir <> "/data"; outFile = outDir <> "/e8-s214b.m"; failFile = outDir <> "/e8-s214b.FAILED.m";
runDir = outDir <> "/startcopy";
hashRes = None;
Print["e8-s214b.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ", the original file)"];
Print["  PROJ = ", projRoot, ";  work tree = ", Global`TCWork, ";  the rerun writes only into ", runDir];

(* ====================================================================== F0 ====================================================================== *)
o2guard["F0",
section["F0  (BRIEF-O2-R2 R4 (a)) the outputs of THIS script left by an earlier run are deleted before the first check"];
o2own = {"e8-s214b.m", "e8-s214b.FAILED.m", "e8-s214b.*.tmp", "e8-s214b-*.tmp"};      (* never e8-s214's files, which share data/ *)
o2stale = If[Global`pkgDirectoryQ[outDir], Global`pkgFileNames[o2own, outDir], {}];
Scan[DeleteFile, o2stale];
Print["  F0: deleted ", Length[o2stale], " file(s) of this script in ", outDir, ": ", If[o2stale === {}, "none present", StringRiffle[FileNameTake /@ o2stale, ", "]],
  "  (patterns ", StringRiffle[o2own, ", "], ")"];
If[Global`pkgDirectoryQ[outDir] && Global`pkgFileNames[o2own, outDir] =!= {}, Print["  F0: STOP -- these files could not be deleted: ", Global`pkgFileNames[o2own, outDir]]; endRun["F0"]];
provisional = TrueQ[writeOut[<|"verdict" -> <|"result" -> "SOME CHECKS FAILED", "stage" -> "provisional: the run started; if this record remains, the run did not reach its end (the kernel was stopped)"|>,
     "script" -> scriptRec, "provisional" -> True|>, failFile]];
Print["  F0: provisional failure record written: ", provisional, " (", FileNameTake[failFile], "; rewritten before the pinned construction runs; the final record replaces it, a passing run removes it)"];
];

(* ====================================================================== S0 ====================================================================== *)
o2guard["S0",
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script), the anchor, the e8s2 reader"];
Frel = "cluster/e8-track-final/e8-track-survey"; Trel = Frel <> "/work/route2e8/cert8/tracker";
anchorSha = "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557";
pinSpec = {
   {"anchor", "PROJ", Frel <> "/CODE-SHA256SUMS.txt", anchorSha},
   {"finalAnchor", "PROJ", Frel <> "/results/final-anchor.txt", "c326176082fa7b89a8087464e0eab3ff5b462a2d000aafef4ffeee100a5aa146"},
   {"verdict", "PROJ", Frel <> "/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
   {"assembly", "PROJ", Frel <> "/results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"start", "PROJ", Frel <> "/results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
   {"theory", "PROJ", Frel <> "/results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"startlog", "PROJ", Frel <> "/logs/start.log", "bc0cad96bcc31c1efffe8e69d49306bacea5db2106dfaf3d002d2567cb49a80a"},
   {"assembler", "PROJ", Trel <> "/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"vtrack-start.wls", "PROJ", Trel <> "/vtrack-start.wls", "15377ee11ed563b0ed7b96713ca3b573f130c7dba59865bc36dae3a0b70d6ef4"},
   {"vt-arith.wl", "PROJ", Trel <> "/vt-arith.wl", "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086"},
   {"vt-core.wl", "PROJ", Trel <> "/vt-core.wl", "244e714fe8ea8af1e4c4462d5794e6bdd704f39b4d06c17cd1f4a0ec33911d1e"},
   {"vt-events.wl", "PROJ", Trel <> "/vt-events.wl", "ee8fb94cb2431af4d3855a7fbc606367e07681993e0576359d671d9eeab404a3"},
   {"vt-wall.wl", "PROJ", Trel <> "/vt-wall.wl", "1caa52197ce60f995820c9a2a89690a9d4c8c36893df3a2ae4f9b10074275e0e"},
   {"e8-def.wl", "PROJ", Trel <> "/e8-def.wl", "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938"},
   {"data/e8-defdata.m", "PROJ", Trel <> "/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"data/e8-coef.m", "PROJ", Trel <> "/data/e8-coef.m", "28904148a9ab99eb275b8da979e90cc535f95e17c3bbf702c2a4e0a3341d7738"},
   {"data/e8-group-data.m", "PROJ", Trel <> "/data/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"}};
copyNames = {"vtrack-start.wls", "vt-arith.wl", "vt-core.wl", "vt-events.wl", "vt-wall.wl", "e8-def.wl", "data/e8-defdata.m", "data/e8-coef.m", "data/e8-group-data.m"};
fileOf[name_] := Module[{p = SelectFirst[pinSpec, #[[1]] === name &]}, rootDir[p[[2]]] <> "/" <> p[[3]]];
pinOf[name_] := SelectFirst[pinSpec, #[[1]] === name &][[4]];
hashRes = Table[With[{f = rootDir[p[[2]]] <> "/" <> p[[3]]}, {p[[1]], f, Global`pkgFileExistsQ[f], sha256of[f]}], {p, pinSpec}];
Do[pchk["S0 pin: " <> pinSpec[[i, 1]] <> " = " <> pinSpec[[i, 2]] <> "/" <> pinSpec[[i, 3]] <> " has the pinned SHA-256 " <> StringTake[pinSpec[[i, 4]], 8] <> "...",
   hashRes[[i, 4]] === pinSpec[[i, 4]], If[hashRes[[i, 4]] === pinSpec[[i, 4]], "", "found " <> hashRes[[i, 4]]]], {i, Length[pinSpec]}];
If[nFail > 0, Print["  S0: STOP -- an input is missing or differs from its pin; nothing else is evaluated."]; endRun["S0"]];
readText[f_] := FromCharacterCode[Global`pkgBinaryReadList[f, "Byte"]];
anchorTxt = readText[fileOf["anchor"]];
pinFromAnchor = Join[{"assembler"}, copyNames];
pchk["S0: the anchor file CODE-SHA256SUMS.txt lists the ten pinned code and data files of the tracker with exactly these SHA-256 (code and data bound by the anchor)",
  AllTrue[pinFromAnchor, StringContainsQ[anchorTxt, pinOf[#] <> " *./work/route2e8/cert8/tracker/" <> If[# === "assembler", "vtrack-assemble.wls", #]] &]];
verdictTxt = readText[fileOf["verdict"]];
pchk["S0: final-anchor.txt holds the anchor (the SHA-256 of CODE-SHA256SUMS.txt) and VERDICT.txt reads CERTIFIED (0, 6] with that anchor",
  readText[fileOf["finalAnchor"]] === anchorSha <> "\n" && StringStartsQ[verdictTxt, "VERDICT: CERTIFIED (0, 6]"] && StringContainsQ[verdictTxt, "anchor: CODE-SHA256SUMS.txt sha256 " <> anchorSha <> " = ANCHOR"]];
asmLines = StringSplit[readText[fileOf["assembler"]], "\n", All];
rdLines = If[Length[asmLines] >= 172, asmLines[[166 ;; 172]], {}];
rdShape = Length[rdLines] == 7 && StringStartsQ[rdLines[[1]], "safeAllowed = {"] && StringStartsQ[rdLines[[2]], "safeFull = Map["] &&
   StringStartsQ[rdLines[[3]], "safeParse[s0_] := Module["] && StringStartsQ[rdLines[[7]], "safeGet[f_] := Module["];
If[rdShape, ToExpression["(\n" <> StringRiffle[rdLines, "\n"] <> "\n)"]];
pchk["S0: the e8s2 reader (safeAllowed, safeFull, safeCodes, safeParse, safeGet) is the text of lines 166-172 of the pinned vtrack-assemble.wls, evaluated after its SHA-256 check",
  rdShape && Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1 && ListQ[safeFull]];
rdBad = safeParse["<|\"x\" -> Global`o2NotAllowedSymbol|>"]; rdGood = safeParse["<|\"x\" -> {1, 2/3, I}|>"];
pctrl["the reader refuses a data text holding a Global symbol (its twin with data atoms only is accepted)", rdBad === $Failed && rdGood === <|"x" -> {1, 2/3, I}|>];
(* the message counter of the pass rule: one deliberate message, printed in this log, must be counted (a Block-local counter, so the
   run's own count stays as it was); its quieted twin must not be counted *)
o2probe::ctl = "a deliberate message of the counter control (expected here; not counted by the pass rule)";
msgProbe = Block[{msgCount = 0, msgFirst = {}}, Message[o2probe::ctl]; Quiet[Message[o2probe::ctl]]; msgCount];
pctrl["the kernel-message counter of the pass rule counts a printed message (one deliberate message above) and not its quieted twin", msgProbe === 1];
Module[{b = Global`pkgBinaryReadList[fileOf["start"], "Byte"], f1 = outDir <> "/e8-s214b-pincheck-copy.tmp", f2 = outDir <> "/e8-s214b-pincheck-altered.tmp", s1, s2, st0},
  If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
  st0 = Global`pkgOpenWrite[f1, BinaryFormat -> True]; BinaryWrite[st0, b]; Close[st0];
  b[[200]] = If[b[[200]] == 49, 50, 49];
  st0 = Global`pkgOpenWrite[f2, BinaryFormat -> True]; BinaryWrite[st0, b]; Close[st0];
  s1 = sha256of[f1]; s2 = sha256of[f2]; Global`pkgDeleteFile[f1]; Global`pkgDeleteFile[f2];
  pctrl["the pin check refuses a copy of start.m with one byte altered (the unaltered copy matches the pin)", s1 === pinOf["start"] && s2 =!= pinOf["start"]]];
startF = safeGet[fileOf["start"]]; thF = safeGet[fileOf["theory"]]; ddF = safeGet[fileOf["data/e8-defdata.m"]]; asmF = safeGet[fileOf["assembly"]];
pchk["S0: start.m, start-theory.m, e8-defdata.m and assembly.m parse through the e8s2 reader to associations (plain data only)", AllTrue[{startF, thF, ddF, asmF}, AssociationQ]];
If[nFail > 0, Print["  S0: STOP -- a data file was refused by the reader."]; endRun["S0"]];
];

(* ====================================================================== I ====================================================================== *)
o2guard["I",
section["I  INTEGRITY of the certified data"];
ballOK[b_] := ListQ[b] && Length[b] == 2 && ExactNumberQ[b[[1]]] && MatchQ[b[[2]], _Integer | _Rational] && b[[2]] >= 0;
pchk["I1: assembly.m is certified on (0, 6], version tracker-v3-e8, not synthetic, not testOnly, not partial, link None; it records start.m and start-theory.m with the SHA-256 of the files read here",
  asmF["certified"] === True && asmF["range"] === {0, 6} && asmF["version"] === "tracker-v3-e8" && asmF["synthetic"] === False && asmF["testOnly"] === False &&
   asmF["partial"] === False && Lookup[asmF, "link", "absent"] === None && AssociationQ[asmF["inputs"]] && asmF["inputs"]["start"] === pinOf["start"] &&
   asmF["inputs"]["theory"] === pinOf["theory"]];
pchk["I2: start.m: R = 1/5000, tEnd = 1/10000, ok, checks {74, 0}, version tracker-v3-e8; nine end balls, nine V_b(0) balls, nine integer sigma, nine empty end bend lists",
  startF["R"] === 1/5000 && startF["tEnd"] === 1/10000 && startF["ok"] === True && startF["checks"] === {74, 0} && startF["version"] === "tracker-v3-e8" &&
   Length[startF["endBalls"]] == 9 && AllTrue[startF["endBalls"], ballOK] && Length[startF["slopes"]] == 9 && AllTrue[startF["slopes"], ballOK] &&
   startF["endBends"] === ConstantArray[{}, 9] && Length[startF["sigma"]] == 9 && AllTrue[startF["sigma"], IntegerQ]];
labs = ddF["labels"]; clusters = ddF["clusters"]; strings = ddF["strings"]; sigmaF = startF["sigma"];
pchk["I3: start-theory.m: ok, checks {81, 0}, labelsOK, bound to this start.m (startSha), exact slopes keyed by the nine labels",
  thF["ok"] === True && thF["checks"] === {81, 0} && thF["labelsOK"] === True && thF["startSha"] === pinOf["start"] && ListQ[thF["slopesExact"]] &&
   Sort[Keys[Association[thF["slopesExact"]]]] === Sort[labs]];
L0of[b_] := First[Select[clusters, MemberQ[#["labels"], b] &]]["Lambda0"];
clOf[b_] := First[FirstPosition[clusters[[All, "labels"]], b]];
specOK = labs === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Length[clusters] == 2 &&
   Sort[{#["Lambda0"], Sort[#["labels"]], #["k"]} & /@ clusters] === {{-2, {2, 3, 6, 9}, 4}, {2, {1, 4, 5, 7, 8}, 5}} && Length[strings] == 9 &&
   AllTrue[Range[9], strings[[#]]["label"] === labs[[#]] && strings[[#]]["jo"] === # && IntegerQ[strings[[#]]["nStart"]] &&
      strings[[#]]["k0"] === If[L0of[#] == 2, 0, 1] &] && AllTrue[strings, sigmaF[[#["jo"]]] + 2 #["nStart"] === #["k0"] &];
pchk["I4: e8-defdata.m: the nine labels, the clusters {2, 2', 4, 6} over -2 and {1, 3, 3', 4', 5} over +2, string s = label s with jo = s, k0 = 0 over +2 and 1 over -2; sigma_jo + 2 nStart = k0 (sigma from start.m)", specOK];
If[! specOK, Print["  STOP -- the string specification is not the expected one; nothing else is evaluated."]; endRun["S0"]];
sameCl[b_, c_] := clOf[b] == clOf[c];
(* F0 (c): the copies, the pinned construction and every ball computation below rely on every S0 and I check *)
If[nFail > 0, Print["  I: STOP -- a check of S0 or I failed (above); the pinned construction is not run and no ball arithmetic runs on rejected data."]; endRun["I"]];
];

(* ====================================================================== R ====================================================================== *)
o2guard["R-copy",
section["R  RERUN of the pinned start construction (copies in data/startcopy; vtrack-start.wls e8-def.wl 1/5000 n=60, as F/start.sbatch:22)"];
If[Global`pkgDirectoryQ[runDir], Global`pkgDeleteDirectory[runDir, DeleteContents -> True]];
Global`pkgCreateDirectory[runDir <> "/data", CreateIntermediateDirectories -> True];
Do[Global`pkgCopyFile[fileOf[nm], runDir <> "/" <> nm], {nm, copyNames}];
copyHash = Table[{nm, sha256of[runDir <> "/" <> nm]}, {nm, copyNames}];
pchk["R0: the nine copies in data/startcopy have the pinned SHA-256 (byte-identical to F)", AllTrue[copyHash, #[[2]] === pinOf[#[[1]]] &]];
If[nFail > 0, Print["  STOP -- a copy differs from its pin; the pinned code is not run."]; endRun["S0"]];
startOut = runDir <> "/start-rerun.m"; capF = runDir <> "/vtrack-start-output.txt";
(* fail-closed: a provisional failure record before the pinned code runs (it calls Exit[1] when one of its own checks fails) *)
provisional = TrueQ[writeOut[<|"verdict" -> <|"result" -> "SOME CHECKS FAILED", "stage" -> "provisional: the pinned start construction was started; if this record remains, the run did not finish"|>,
     "script" -> scriptRec, "provisional" -> True|>, failFile]];
Print["  provisional failure record written: ", provisional, ";  running the pinned vtrack-start.wls (its output: ", capF, ") ...", tm[]];
];
o2guard["R-rerun",
tR0 = AbsoluteTime[];
capS = Global`pkgOpenWrite[capF, FormatType -> OutputForm, PageWidth -> 250];
(* round 2 (F0 (b)): an Abort in the pinned code (a vt-arith contract violation) is caught by this stage's o2guard and ends the run with the
   verdict ABORTED; tc-launch's time limit and the pinned code's own Exit[1] are seen by o2guard's cleanup, which writes the ABORTED record *)
rerunStatus = Block[{$ScriptCommandLine = {Global`pkgReal[runDir] <> "/vtrack-start.wls", "e8-def.wl", "1/5000", "n=60", "out=" <> Global`pkgReal[startOut]}, $Output = {capS}},   (* [pkg] pair s214b-rerun: the real paths in out/e8-iritani of runDir and startOut, for the pinned code *)
     Global`pkgGet[runDir <> "/vtrack-start.wls"]; "returned"];
Close[capS];
tRerun = Round[AbsoluteTime[] - tR0, 0.1];
Print["  the pinned construction ", rerunStatus, " after ", tRerun, " s", tm[]];
];
o2guard["R-check",      (* a separate top-level expression: parsed after the pinned code loaded vt-arith.wl and vt-core.wl, so the ball and TM functions used below (bSubset, tmExp, VTCRange, ...) resolve to their packages *)
rerun = If[Global`pkgFileExistsQ[startOut], safeGet[startOut], $Failed];
capTxt = readText[capF];
pchk["R1: the pinned vtrack-start.wls returned with its own 74 checks passed and none failed (npass = 74, nfail = 0; its output file shows 74 PASS lines and no FAIL line)",
  rerunStatus === "returned" && Global`npass === 74 && Global`nfail === 0 && StringCount[capTxt, "PASS  "] == 74 && StringCount[capTxt, "FAIL  "] == 0,
  "npass " <> ToString[Global`npass] <> ", nfail " <> ToString[Global`nfail]];
If[! AssociationQ[rerun], pchk["R2: the rerun's start-rerun.m exists and parses through the e8s2 reader", False]; endRun["rerun"]];
manKeys = {"vt-arith.wl", "vt-core.wl", "vt-events.wl", "vt-wall.wl", "DEF", "vtrack-start.wls", "coef", "defdata"};
pchk["R2: the rerun's start-rerun.m (read through the e8s2 reader): R = 1/5000, tEnd = 1/10000, ok, checks {74, 0}, version tracker-v3-e8, n = 60, bits = 400, and its manifest equals start.m's (8 code and data hashes)",
  rerun["R"] === 1/5000 && rerun["tEnd"] === 1/10000 && rerun["ok"] === True && rerun["checks"] === {74, 0} && rerun["version"] === "tracker-v3-e8" &&
   rerun["params"]["n"] === 60 && rerun["params"]["bits"] === 400 && KeyTake[rerun["manifest"], manKeys] === KeyTake[startF["manifest"], manKeys] && Length[Keys[rerun["manifest"]]] == 8];
ballRel[a_, b_] := Which[a === b, "identical", bSubset[a, b] && bSubset[b, a], "equal discs", bSubset[a, b], "rerun inside F", bSubset[b, a], "F inside rerun",
   ! bDisjoint[a, b], "overlap only", True, "DISJOINT"];
relEnd = Table[ballRel[rerun["endBalls"][[b]], startF["endBalls"][[b]]], {b, 9}];
relV0 = Table[ballRel[rerun["slopes"][[b]], startF["slopes"][[b]]], {b, 9}];
Print["  end balls at t = 1/10000, rerun vs F's start.m: ", Thread[labs -> relEnd]];
Print["  V_b(0) balls, rerun vs F's start.m: ", Thread[labs -> relV0]];
pchk["R3: the rerun's nine end balls and nine V_b(0) balls equal F's start.m's, or (13.0 here, 13.2.1 on Stanage) overlap them (the relation of each is printed above); sigma and the empty end bend lists are the same",
  FreeQ[Join[relEnd, relV0], "DISJOINT"] && rerun["sigma"] === sigmaF && rerun["endBends"] === startF["endBends"],
  "end balls: " <> ToString[Tally[relEnd]] <> ";  V_b(0): " <> ToString[Tally[relV0]]];
pctrl["the ball comparator refuses an end ball of start.m moved off itself (label 4, centre moved by 4 (r + r') + 2^-1000)",
  Module[{a = rerun["endBalls"][[6]], b = startF["endBalls"][[6]]}, ballRel[a, {b[[1]] + 4 (a[[2]] + b[[2]]) + 2^-1000, b[[2]]}] === "DISJOINT"]];
pchk["R4: the definitions the pinned code loaded (e8-def.wl from the copy) equal the reader's e8-defdata.m (labels, clusters, strings); the TMs F_b, Ft_b of the nine labels exist (degree 60)",
  Global`VTDefLabels === labs && Global`VTDefClusters === clusters && Global`VTDefStrings === (KeyTake[#, {"label", "jo", "nStart", "k0", "canon"}] & /@ strings) &&
   Length[Global`FTM] == 9 && Length[Global`FtTM] == 9 && AllTrue[Global`FTM, Length[#] == 4 && Length[#[[1]]] == 61 &] && AllTrue[Global`FtTM, Length[#] == 4 && Length[#[[1]]] == 61 &]];
FT = Global`FTM; FtT = Global`FtTM; sigR = Global`sig; RRun = rerun["R"]; nDeg = 60;
pchk["R5: the rerun's sigma equals start.m's and the pinned code ran at 400 bits (VTArith`$VTBits)", sigR === sigmaF && VTArith`$VTBits === 400];
(* F0 (c): every computation below works on the rerun's TMs and relies on R0-R5 *)
If[nFail > 0, Print["  R: STOP -- a check of the rerun failed (above); no computation runs on its TMs."]; endRun["R"]];
];

(* ====================================================================== P ====================================================================== *)
o2guard["P",
section["P  THE P_b SIDE: Im((V_c(s) - V_b(s))/Lambda0) on s in [0, 1/2] for the 16 same-cluster pairs"];
piB = bPi[]; piLow = Re[piB[[1]]] - piB[[2]];
zPow[k_] := zPow[k] = bCis2Pi[k/120];
polyBall[p_] := Module[{cl = CoefficientList[p, \[FormalZ]]}, Fold[bAdd, {0, 0}, Table[If[cl[[k]] === 0, {0, 0}, bScale[zPow[k - 1], cl[[k]]]], {k, Length[cl]}]]];
slopeEx = Association[thF["slopesExact"]];
polyOK = AllTrue[labs, PolynomialQ[slopeEx[#], \[FormalZ]] && AllTrue[CoefficientList[slopeEx[#], \[FormalZ]], IntegerQ] && Exponent[slopeEx[#], \[FormalZ]] < 120 &];
p0Label = "P0: the exact slopes (start-theory.m) are integer polynomials in zeta120 of degree < 120; the predicted sign Im((s_c - s_b)/Lambda0) is certified nonzero and antisymmetric for the 32 ordered same-cluster pairs";
(* F0 (c): P0's first part is a type check of the input; when it fails, P0 fails and the run stops before the ball evaluation of the slopes *)
If[! polyOK, Print["  P: STOP -- the exact slopes are not integer polynomials in zeta120 of degree < 120; they are not evaluated in ball arithmetic."]; pchk[p0Label, False]; endRun["P"]];
exB = Table[polyBall[slopeEx[labs[[b]]]], {b, 9}];
samePairs = Select[Tuples[Range[9], 2], #[[1]] != #[[2]] && sameCl @@ # &];
predTab = Association[Table[pr -> bSignIm[bScale[bSub[exB[[pr[[2]]]], exB[[pr[[1]]]]], 1/L0of[pr[[1]]]]], {pr, samePairs}]];
pred[b_, c_] := predTab[{b, c}];
pchk[p0Label,
  polyOK && Length[samePairs] == 32 && AllTrue[samePairs, pred @@ # != 0 && pred @@ # == -pred @@ Reverse[#] &]];
(* x_b = exp(F_b) - 1 (F_b = log(1 + x_b), principal, ||x_b|| <= 15/16 on the unit disc: vtrack-start's tmLog1p) *)
EF = Table[tmExp[FT[[b]]], {b, 9}];
xT = Table[tmSub[EF[[b]], tmConst[{1, 0}, nDeg]], {b, 9}];
reW = Table[VTCRange[VTCReTM[EF[[b]]], 0, 1/2], {b, 9}];
pchk["P1: Re(1 + x_b(s)) > 0 on [0, 1/2] for all nine labels, i.e. Re((-1)^k0 u_b) = 2 Re(1 + x_b) > 0 (w_b in the right half plane), and x_b(0) = 0 lies in the TM at s = 0",
  AllTrue[reW, #[[1]] > 0 &] && AllTrue[xT, bContains[tmEval[#, {0, 0}], 0] &], "min lower bound of Re(1 + x) " <> ToString[N[Min[reW[[All, 1]]], 6]]];
unPairs = Select[samePairs, #[[1]] < #[[2]] &];
(* ONE pipeline and ONE comparator for P3, its "one pair's sign flipped" control and the pipeline-level controls PC1, PC2 (round 2,
   verify-s214 MINOR-3).  p3TM[b, c, ord, lam] = the TM of (V_c - V_b)/lam, with V_c - V_b = Lambda0 (x_c - x_b)/(R s) and x = exp(F) - 1
   from the rerun: Lambda0 (x_ord1 - x_ord2)/(R s)/lam.  The real path: ord = {c, b}, lam = Lambda0 (the factor Lambda0/(R lam) is then
   exactly 1/R = 5000, so the TM is round 1's (x_c - x_b)/(R s)); PC1: ord = {b, c}, i.e. (x_b - x_c), b and c exchanged; PC2: lam = -Lambda0,
   the wrong Lambda0 sign.  p3Rec = the record of one pair (P2's data at s = 0, the range of Im on [0, 1/2], its certified sign, the predicted
   sign); p3OK = the P3 comparator. *)
p3TM[b_, c_, ord_, lam_] := tmScale[tmShiftDivGen[tmSub[xT[[ord[[1]]]], xT[[ord[[2]]]]]], L0of[b]/(RRun lam)];
p3Rec[b_, c_, ord_, lam_] := Module[{tmD = p3TM[b, c, ord, lam], H, rg, d0, exD, vD},
    H = VTCImTM[tmD]; rg = VTCRange[H, 0, 1/2];
    d0 = tmEval[tmD, {0, 0}];
    exD = bScale[bSub[exB[[c]], exB[[b]]], 1/L0of[b]]; vD = bScale[bSub[startF["slopes"][[c]], startF["slopes"][[b]]], 1/L0of[b]];
    <|"pair" -> {labs[[b]], labs[[c]]}, "b" -> b, "c" -> c, "range" -> rg, "sign" -> Which[rg[[1]] > 0, 1, rg[[2]] < 0, -1, True, 0], "pred" -> pred[b, c],
      "exactIn" -> bSubset[exD, d0], "vOverlap" -> ! bDisjoint[vD, d0]|>];
p3OK[r_] := r["sign"] != 0 && r["sign"] == r["pred"];
pairRes = Table[p3Rec[pr[[1]], pr[[2]], {pr[[2]], pr[[1]]}, L0of[pr[[1]]]], {pr, unPairs}];
pchk["P2: consistency of the recovered TMs: at s = 0 the TM of (V_c - V_b)/Lambda0 CONTAINS the exact value (s_c - s_b)/Lambda0 and overlaps (V_c(0) - V_b(0))/Lambda0 from start.m's balls, for all 16 pairs",
  Length[pairRes] == 16 && AllTrue[pairRes, #["exactIn"] && #["vOverlap"] &]];
Do[pchk["P3 pair (" <> r["pair"][[1]] <> ", " <> r["pair"][[2]] <> "), Lambda0 = " <> ToString[L0of[r["b"]]] <> ": Im((V_c(s) - V_b(s))/Lambda0) is sign-definite on s in [0, 1/2] (t in [0, 1/10000]) with the sign predicted by the exact slopes",
   p3OK[r], "range [" <> ToString[N[r["range"][[1]], 6]] <> ", " <> ToString[N[r["range"][[2]], 6]] <> "], predicted " <> ToString[r["pred"]]], {r, pairRes}];
pctrl["one pair's sign flipped: the comparison with the exact prediction finds the mismatch (pair " <> pairRes[[1, "pair"]][[1]] <> ", " <> pairRes[[1, "pair"]][[2]] <> ")",
  Module[{flip = pairRes}, flip[[1, "sign"]] = -flip[[1, "sign"]];
   ! AllTrue[flip, p3OK] && AllTrue[Rest[flip], p3OK]]];
(* PC1, PC2: the same pipeline p3Rec with a wiring error, the same comparator p3OK: every one of the 16 pairs must fail P3, and for the stated
   reason (its certified sign is the opposite of the predicted one; not merely an undecided range) *)
p3Show[rs_] := StringRiffle[Table["(" <> r["pair"][[1]] <> ", " <> r["pair"][[2]] <> ") [" <> ToString[N[r["range"][[1]], 6]] <> ", " <> ToString[N[r["range"][[2]], 6]] <>
     "] sign " <> ToString[r["sign"]] <> " pred " <> ToString[r["pred"]] <> If[p3OK[r], " P3 PASSES", " P3 fails"], {r, rs}], "; "];
p3Swap = Table[p3Rec[pr[[1]], pr[[2]], {pr[[1]], pr[[2]]}, L0of[pr[[1]]]], {pr, unPairs}];
p3NegL = Table[p3Rec[pr[[1]], pr[[2]], {pr[[2]], pr[[1]]}, -L0of[pr[[1]]]], {pr, unPairs}];
Print["  PC1 variant, (x_b - x_c)/(R s) (b and c exchanged): P3 fails for ", Count[p3Swap, r_ /; ! p3OK[r]], " of ", Length[p3Swap], " pairs:  ", p3Show[p3Swap]];
Print["  PC2 variant, divided by -Lambda0 (the wrong Lambda0 sign): P3 fails for ", Count[p3NegL, r_ /; ! p3OK[r]], " of ", Length[p3NegL], " pairs:  ", p3Show[p3NegL]];
pctrl["PC1 (pipeline): the 16 pair TMs built as (x_b - x_c)/(R s), b and c exchanged, through the same pipeline FAIL P3 for all 16 pairs, each with the certified sign opposite to the predicted one",
  Length[p3Swap] == 16 && NoneTrue[p3Swap, p3OK] && AllTrue[p3Swap, #["pred"] != 0 && #["sign"] == -#["pred"] &]];
pctrl["PC2 (pipeline): the 16 pair TMs divided by the wrong Lambda0 sign (-Lambda0) through the same pipeline FAIL P3 for all 16 pairs, each with the certified sign opposite to the predicted one",
  Length[p3NegL] == 16 && NoneTrue[p3NegL, p3OK] && AllTrue[p3NegL, #["pred"] != 0 && #["sign"] == -#["pred"] &]];
];

(* ====================================================================== S ====================================================================== *)
o2guard["S",
section["S  THE S_b SIDE and the far-end constant: a port of the pinned check (4) (vtrack-start.wls:181-200) with the constant K"];
(* portString[sp, K, bmaList]: the pinned check (4) for one string with log K in place of log 50; bmaList = Automatic (the nine far-end
   candidates js: B - A = Re F_js + log K - F_jo) or an explicit list of TMs of B - A (the far-end control). *)
portString[sp_, K_, bmaList_: Automatic] := Module[{jo = sp["jo"], ns = sp["nStart"], k0 = sp["k0"], lK = bLogR[K], ok = True, worst = Infinity, cnt = 0, cand = {}, BmAs, reBA, nBA, nF, level},
   level = k0 - sigR[[jo]] - 2 ns == 0;
   BmAs = If[bmaList === Automatic, Table[tmAdd[tmAddBall[VTCReTM[FT[[js]]], lK], tmNeg[FT[[jo]]]], {js, 9}], bmaList];
   Do[Module[{BmA = BmAs[[q]], conjB = tmConj[BmAs[[q]]]},
      Do[If[{j, n} =!= {jo, ns}, Module[{const = sigR[[j]] - sigR[[jo]] + 2 (n - ns), c, rg, isC},
          cnt++;
          isC = const == 0 && MemberQ[First[Select[clusters, MemberQ[#["labels"], jo] &]]["labels"], j];
          c = If[isC, VTCImTM[tmMul[tmSub[FtT[[j]], FtT[[jo]]], conjB]], VTCImTM[tmMul[tmAddBall[tmSub[FT[[j]], FT[[jo]]], bScale[bPi[], I const]], conjB]]];
          rg = VTCRange[c, 0, 1/2];
          worst = Min[worst, Min[Abs[rg]]];
          If[! (rg[[1]] > 0 || rg[[2]] < 0), ok = False];
          If[isC, AppendTo[cand, <|"j" -> j, "q" -> q, "range" -> rg, "sign" -> Which[rg[[1]] > 0, 1, rg[[2]] < 0, -1, True, 0]|>]]]], {j, 9}, {n, ns - 3, ns + 3}]], {q, Length[BmAs]}];
   reBA = Min[Table[VTCRange[VTCReTM[BmAs[[q]]], 0, 1/2][[1]], {q, Length[BmAs]}]];
   nBA = Max[Table[tmNorm[BmAs[[q]]], {q, Length[BmAs]}]]; nF = Max[Table[tmNorm[tmSub[FT[[j]], FT[[jo]]]], {j, 9}]];
   If[! (5 3 reBA > nF nBA), ok = False];          (* the lifts |n - ns| > 3: |const| >= 5, |c| >= 15 Re(B - A) - |F_j - F_jo| |B - A| > 0 *)
   <|"label" -> sp["label"], "level" -> level, "ok" -> ok && level, "worst" -> worst, "cnt" -> cnt, "cand" -> cand, "reBA" -> reBA|>];
tS0 = AbsoluteTime[];
port50 = portString[#, 50] & /@ strings;
tPort50 = Round[AbsoluteTime[] - tS0, 0.1];
port1000 = portString[#, 1000] & /@ strings;
tPort1000 = Round[AbsoluteTime[] - tS0, 0.1] - tPort50;
Print["  port K = 50 (", tPort50, " s): least |c| per string ", Thread[labs -> (ScientificForm[N[#], 3] & /@ port50[[All, "worst"]])]];
Print["  port K = 1000 (", tPort1000, " s): least |c| per string ", Thread[labs -> (ScientificForm[N[#], 3] & /@ port1000[[All, "worst"]])]];
(* the certified start.log:96-120 (sha256 bc0cad96..., pinned above): min |c| on the segment per string, printed to 3 significant digits *)
logWorst = {1.53, 0.244, 0.0311, 0.088, 0.0204, 0.0362, 0.013, 0.013, 0.0311};
round3[x_, e_] := Abs[N[x] - e] <= 5 10^(Floor[Log10[e]] - 3);
pchk["S1: regression of the port with K = 50: all nine strings pass (straight, obstacle-free, all lifts, nine far-end candidates, 558 obstacle-edge pairs each) and the least |c| per string equals the certified start.log:96-120 to 3 significant digits",
  AllTrue[port50, #["ok"] && #["cnt"] == 558 &] && And @@ MapThread[round3, {port50[[All, "worst"]], logWorst}], ToString[N[port50[[All, "worst"]], 4]]];
pchk["S2: the S_b side: for every string b, every obstacle c of its cluster at its height index k0 and every far-end candidate js, c/s (K = 50) is sign-definite on [0, 1/2] with the predicted sign Im((s_c - s_b)/Lambda0) (32 ordered pairs x 9)",
  AllTrue[port50, Function[r, Length[r["cand"]] == 9 (Length[Select[clusters, MemberQ[#["labels"], First[FirstPosition[labs, r["label"]]]] &][[1, "labels"]]] - 1) &&
      AllTrue[r["cand"], #["sign"] != 0 && #["sign"] == pred[First[FirstPosition[labs, r["label"]]], #["j"]] &]]]];
pchk["S3: the far-end constant 1000: all nine strings are straight and obstacle-free on (0, 1/10000] with B_1000 = log 1000 + max_c Re l_c + i pi k0 (same port, same tests), and Re(B_K - A) > 0 on [0, 1/2] for K = 50, 1000",
  AllTrue[port1000, #["ok"] && #["cnt"] == 558 &] && AllTrue[Join[port50, port1000], #["reBA"] > 0 &], "least Re(B - A): " <> ToString[N[Min[Join[port50, port1000][[All, "reBA"]]], 6]]];
];

(* ====================================================================== T ====================================================================== *)
o2guard["T",
section["T  THE TRIANGLE (A, B_50, B_1000) and the band"];
triOK = AllTrue[Range[9], Function[b, Module[{c50 = port50[[b, "cand"]], c1000 = port1000[[b, "cand"]]},
      Length[c50] == Length[c1000] && AllTrue[Range[Length[c50]], c50[[#, "j"]] == c1000[[#, "j"]] && c50[[#, "q"]] == c1000[[#, "q"]] && c50[[#, "sign"]] != 0 && c50[[#, "sign"]] == c1000[[#, "sign"]] &]]]];
pchk["T1: for every string, every cluster obstacle at the height index k0 and every js, c_50/s and c_1000/s have the same strict sign on [0, 1/2]: the obstacle is outside the closed triangle (A, B_50, B_1000)", triOK];
imF = Table[VTCRange[VTCImTM[FT[[c]]], 0, 1/2], {c, 9}]; maxImF = Max[Abs[Flatten[imF]]];
parityOK = AllTrue[strings, Function[sp, AllTrue[Select[Range[9], ! sameCl[#, sp["jo"]] &], OddQ[sigR[[#]] - sp["k0"]] &]]];
pchk["T2: the band: every other obstacle l_c + 2 pi i n (sigma_c + 2 n != k0, all lifts; sigma_c - k0 is odd for c outside b's cluster) satisfies |Im O - pi k0| >= pi - |Im F_c| > |Im F_b| on [0, 1/2] (pi - 2 max_c sup|Im F_c| > 0), so it lies outside the band containing P_b, S_b and the triangle",
  parityOK && piLow - 2 maxImF > 0, "max_c sup_[0,1/2] |Im F_c| = " <> ToString[N[maxImF, 6]]];

(* far end one height index lower, placed past an in-band obstacle: string b, cluster obstacle c below it (predicted -1), to the right of the
   start and inside the band at s = 1/2 (|Im F_c(1/2)| < |Im F_b(1/2)|, as in e8-s214); B'(s) = Re A + 2 Re(O_c - A) + i pi (k0 - 1), so
   B' - A = 2 Re(F_c - F_b) - i Im F_b - i pi (TMs) *)
endB = rerun["endBalls"]; uEnd = bExp /@ endB;
fHalf = Table[tmEval[FT[[c]], {1/2, 0}], {c, 9}];
inBandHalf[b_, c_] := Abs[Im[fHalf[[c, 1]]]] + fHalf[[c, 2]] < Abs[Im[fHalf[[b, 1]]]] - fHalf[[b, 2]];
lowCands = Flatten[Table[If[sameCl[b, c] && b != c && pred[b, c] == -1 && bAbsLow[uEnd[[c]]] > bAbsUp[uEnd[[b]]] && inBandHalf[b, c], {{b, c}}, {}],
     {b, 9}, {c, 9}], 2];
lowCase = If[lowCands === {}, None, First[lowCands]];     (* dev run 1 had SelectFirst[list, None]: None was taken as the criterion *)
Print["  far-end control case (string, obstacle): ", If[ListQ[lowCase], labs[[lowCase]], "none"]];
If[ListQ[lowCase], Module[{b = lowCase[[1]], c = lowCase[[2]], sp, BpA, r, cS, rgP, rg50, inside, cross, OmA, BmA50, BpmA},
   sp = strings[[b]];
   BpA = tmAdd[tmScale[VTCReTM[tmSub[FT[[c]], FT[[b]]]], 2], tmAddBall[tmScale[VTCImTM[FT[[b]]], -I], bScale[piB, -I]]];
   r = portString[sp, 50, {BpA}];
   pctrl["a far end one height index lower placed past an in-band obstacle (string " <> labs[[b]] <> ", obstacle " <> labs[[c]] <> "): the straight-string port refuses the string at that obstacle (its c/s is not of the predicted strict sign on [0, 1/2])",
    ! r["ok"] && r["level"] && AnyTrue[r["cand"], #["j"] == c && (#["sign"] == 0 || #["sign"] != pred[b, c]) &]];
   cS = VTCImTM[tmMul[tmSub[FtT[[c]], FtT[[b]]], tmConj[BpA]]]; rgP = VTCRange[cS, 0, 1/2];
   rg50 = SelectFirst[port50[[b, "cand"]], #["j"] == c &]["range"];
   cross[u_, v_] := Module[{z = bMul[u, bConj[v]]}, Which[Im[z[[1]]] - z[[2]] > 0, 1, Im[z[[1]]] + z[[2]] < 0, -1, True, 0]];
   OmA = tmEval[tmSub[FT[[c]], FT[[b]]], {1/2, 0}]; BpmA = tmEval[BpA, {1/2, 0}];
   inside = AllTrue[Range[9], Function[js, Module[{bm = tmEval[tmAdd[tmAddBall[VTCReTM[FT[[js]]], bLogR[50]], tmNeg[FT[[b]]]], {1/2, 0}], s1, s2, s3},
        s1 = cross[OmA, bm] != 0 && cross[OmA, bm] == cross[BpmA, bm];
        s2 = cross[OmA, BpmA] != 0 && cross[OmA, BpmA] == cross[bm, BpmA];
        s3 = cross[bSub[OmA, bm], bSub[BpmA, bm]] != 0 && cross[bSub[OmA, bm], bSub[BpmA, bm]] == cross[bNeg[bm], bSub[BpmA, bm]];
        s1 && s2 && s3]]];
   pctrl["the same lowered far end in place of B_1000: the triangle test refuses (c_50/s and c'/s not of one strict sign on [0, 1/2]) and the obstacle is certified INSIDE the triangle (A, B_50(js), B') at s = 1/2 for every js",
    ! ((rgP[[1]] > 0 || rgP[[2]] < 0) && Sign[rgP[[1]]] == Sign[rg50[[1]]]) && inside]],
  pctrl["a far end one height index lower placed past an in-band obstacle: NO cluster obstacle below a string and to its right at s = 1/2 (control not constructible)", False];
  pctrl["the lowered far end in the triangle test: control not constructible", False]];
];

(* ====================================================================== OUTPUT ====================================================================== *)
o2guard["OUTPUT",
outData = <|"inputs" -> Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "sRelation" -> "s = t/R, R = 1/5000: s in [0, 1/2] is t in [0, 1/10000]",
   "rerun" -> <|"seconds" -> tRerun, "status" -> rerunStatus, "endBalls" -> Thread[labs -> relEnd], "V0" -> Thread[labs -> relV0],
     "startRerun" -> <|"root" -> "TCWork", "path" -> "route2e8/o2/s214/data/startcopy/start-rerun.m", "sha256" -> sha256of[startOut]|>,
     "output" -> <|"root" -> "TCWork", "path" -> "route2e8/o2/s214/data/startcopy/vtrack-start-output.txt", "sha256" -> sha256of[capF]|>|>,
   "pairs" -> Table[<|"pair" -> r["pair"], "Lambda0" -> L0of[r["b"]], "rangeImDV" -> N[r["range"], 12], "sign" -> r["sign"], "pred" -> r["pred"]|>, {r, pairRes}],
   "pipelineControls" -> <|"PC1 (x_b - x_c)" -> Table[{r["pair"], r["sign"], r["pred"]}, {r, p3Swap}], "PC2 (-Lambda0)" -> Table[{r["pair"], r["sign"], r["pred"]}, {r, p3NegL}]|>,
   "port50" -> Table[<|"label" -> r["label"], "ok" -> r["ok"], "worst" -> N[r["worst"], 8], "reBA" -> N[r["reBA"], 8]|>, {r, port50}],
   "port1000" -> Table[<|"label" -> r["label"], "ok" -> r["ok"], "worst" -> N[r["worst"], 8], "reBA" -> N[r["reBA"], 8]|>, {r, port1000}],
   "triangle" -> triOK, "maxImF" -> N[maxImF, 10], "farEndControl" -> If[ListQ[lowCase], labs[[lowCase]], None],
   "timing" -> <|"rerun" -> tRerun, "port50" -> tPort50, "port1000" -> tPort1000|>,
   "inputRoots" -> <|"PROJ" -> "the project folder (argument 1)", "TCWork" -> "the work/ folder (TCWORK-ROOT.txt) of the tree holding e8-s214b.wls"|>,
   "notes" -> {"S2.14b (E8 Route 2, O2): computations for the hand step [P_b] = [S_b] on all of (0, 1/10000] (sliver) and the far-end constant 1000 (triangle); the hand step is in build-s214-REPORT.txt",
     "x_b = exp(F_b) - 1 recovered from the rerun's TM F_b = log(1 + x_b) (vtrack-start keeps the TM of V_b local); (V_c - V_b)/Lambda0 = (x_c - x_b)/(R s) by tmShiftDivGen",
     "the S_b side is the pinned check (4) ported with the constant K as a parameter; K = 50 reproduces the certified start.log values",
     "inputs: root + path relative to it, with the SHA-256 found at run time (equal to the pinned one, else the script stops)"}|>;
endRun["complete"];
];
