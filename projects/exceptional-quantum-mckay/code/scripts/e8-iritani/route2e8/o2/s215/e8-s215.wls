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
(* e8-s215.wls [PROJ [CLASSES]] orb=<file> orbsha=<sha256>        (mode full: the default, the run of record)
   e8-s215.wls [PROJ [CLASSES]] mode=oponly                       (R compared with op's table only; writes data/e8-s215-oponly.m)
   : E8 Iritani form, Part A, Route 2, O2 item S2.15 "op-R" (the E8 port of
   E7's work/route2e7/rE7/e7-R-body.wls; plan of 13 Oct 2026, O2/BRIEF-O2.txt, THE ITEMS s215; ROUND 2 of 14 Oct 2026, O2/BRIEF-O2-R2.txt:
   the fixes of verify-s215 M1, M2 and attack-s215 M1, M2, M3, and the common fix F0; see "ROUND 2" below).  EXACT throughout (list bookkeeping,
   integers, rationals, polynomials in q); no floating point.  ASCII only.  One kernel; every input read in place, read only, and bound by its
   FULL SHA-256 before it is loaded (a mismatch stops the script).
   PROJ    = the project folder (default [PROJECT]): the copy-back F = cluster/e8-track-final/e8-track-survey of the S2.11
             CERTIFIED run (anchor 0e43a0cc..., the sha256 of F/CODE-SHA256SUMS.txt), op's exact table work/route2e8/s0/op/data/e8op-labels.m,
             Part B's rays work/eki/data/e8lg-rays.m, and the class copy-back cluster/e8-thim-classes-back.tar.gz (hashed only).
   CLASSES = the unpack of PROJ/cluster/e8-thim-classes-back.tar.gz with --strip-components=1 (the folder holding data/e8thim-classes-inventory.txt
             and work/route2e8/thim/data/classes/, the 17 class files; these are HASHED only, never loaded).  Default: classes-back next to this
             script; if it is absent the script prints how to make it and stops.
   orb=<file> orbsha=<sha256> (REQUIRED in mode full, the default and the mode of the run of record; refused in mode oponly): the output of
             the independent rebuild of op's table (item orb, e8-orb.m; pinned by orbsha before it is read, read by the unextended reader, the
             read checked); two checks: its recorded R (Rcoef q^Rpow) equals the R computed here, and R computed HERE from orb's own table (its
             ray records' m_beta, <beta, v>, labels) with the certified kStart equals it too.
   mode=oponly  the comparison is with op's table only; the mode is printed in the SUMMARY line; the output is data/e8-s215-oponly.m
             (data/e8-s215-oponly.FAILED.m), never data/e8-s215.m.  Arguments are STRICT (round 2, attack M2): at most two positional
             arguments (PROJ, CLASSES); the keys orb, orbsha, mode only, each at most once, with a non-empty value; orb= and orbsha= together
             or not at all; orbsha 64 lowercase hexadecimal digits; mode full or oponly.  Anything else is REFUSED: the check ARGS fails, the
             run stops and writes the FAILED record of the mode asked for (full unless mode=oponly is among the arguments).
   READING.  Every data file of the certified run (assembly.m, start.m, start-theory.m, the 24 job results, the pinned defdata) and op's file are
     read through the e8s2 READER: the exact lines 166-172 of the pinned F/work/route2e8/cert8/tracker/vtrack-assemble.wls (sha256 9f008af4...,
     listed in the anchored CODE-SHA256SUMS.txt) are taken from that file AFTER its sha256 is checked and evaluated here (byte read, text screen,
     inert parse, full-name whitelist of System` data symbols plus FormalZ, FormalV).  Nothing in F is run or written.  op's file holds the
     Global symbol qQ (497 times): for op's file ONLY the whitelist is extended by EXACTLY "Global`qQ" (Block); a control shows that any other
     Global symbol is refused, and a check that the unextended reader refuses op's file.  Part B's rays file is read by the unextended reader.
   (0) INTEGRITY: the anchor (sha256 of CODE-SHA256SUMS.txt) and final-anchor.txt; the anchored list names the pinned reader, defdata, rule-T
     file and tasks.tsv with the hashes pinned here, and the assembly manifest the same code; VERDICT.txt reads CERTIFIED (0, 6] with the anchor
     and link None; assembly.m: certified True, range {0, 6}, version tracker-v3-e8, synthetic, testOnly, partial False, link None; the input
     sha256s recorded in assembly.m equal the files present; results/jobs holds exactly the 24 task directories of tasks.tsv and assembly.m
     (RA2-M1), each task directory exactly ckpt.m and result.m; tasks.tsv's tiling equals the results'; the defdata cf25a987 (labels, real
     classes, canonFrom 3/2, clusters, the string specification) and its 17 class hashes = the class collection's inventory = the class files
     present; start.m (ok, R = 1/5000, tEnd = 1/10000, straight end lists, sigma) and start-theory.m (ok, labelsOK, bound to this start.m).
   (1) HEIGHT INDICES: kStart(b) = sigma_jo(b) + 2 nStart(b) (sigma from the certified start, jo and nStart from the defdata) = k0(b), with k0 = 0
     for 1, 3, 3', 4', 5 (cluster over +2) and 1 for 2, 2', 4, 6 (over -2); the defdata's and op's clusters say the same.
   (2) INDEPENDENT REPLAY (own code, not the assembler's): from the straight strings at t = 1/10000 (the start's end lists) through all 24 pieces in
     order.  It reads ONLY these event fields: type, string, edge, edges, bend, obstacle, side, shift, reversed, bendsBefore, tlo, thi, ends,
     thull (the names were confirmed in the result files; never slo, shi, hullS, memberS, feet, zeroX, kInt, dirX, twoLabel, simultaneous,
     tMembers, rep, members, hairpinAt), the far-switch fields type, from, to, tlo, thi, and the piece fields T1, T2, tReached, mode, status,
     startBends, endBends, events.  An insert of ONE obstacle at edge e, a TWO-LABEL GROUP record (type insert, a list of obstacles at one edge
     e, in their recorded order along the edge), and a RULE-T GROUP (type translateGroup, each obstacle into its own edge) are all applied by
     one edge walk: the new list is, for e = 1 .. nb + 1, the obstacles inserted on edge e (recorded order) followed by bend e; a release deletes
     the bend at position "bend" after checking that it is {obstacle, side}.  Every event's bendsBefore, every piece's start and end lists must
     equal the replayed lists; events of one string are pairwise disjoint in time and inside their piece; no event in a fixed piece.
     TWO-LABEL GROUPS (RA2-M2): accepted only inside the full chain (anchored at the start and at the canonical lists), and tied to the far
     switch: their edge ends and obstacles use exactly the two labels of a certified far switch whose enclosure meets theirs (1 -> 2 near
     t = 0.588); obstacles pairwise distinct, none an end of the edge, the edge not the last one.  RULE-T GROUPS re-checked by own code from the
     ids and the replayed list: k >= 2 members on strictly ascending edges, none the last edge; integer lifts; no degenerate triple; at least
     three labels; every member a 2 pi i-shifted copy of member 1 (the lowest edge) or of its reversal, with the recorded shift and reversal
     flag; sides = side_1, or -side_1 for a reversal; ends = the recomputed edge ends; thull contains [tlo, thi]; COMPLETE (every edge of the
     list that is a shifted copy of member 1's edge or of its reversal, its shifted obstacle not an end, is a member).  RA2-N1: integer lifts
     and sides in every list read; a group presented PRE-SPLIT into single inserts is refused: no single insert whose edge ends and obstacle use
     only a far switch's two labels has an enclosure meeting that switch's (two-label groups), no single insert has an edge of its list that is
     a 2 pi i-translate (or reversed translate) of its own edge with the translated obstacle not an end (rule-T identity: such an insert is a
     member of a group), and the record inventory is pinned (46 inserts = 38 single + 8 two-label group records of 88 obstacles, 5 releases,
     16 rule-T groups of 108 members; 67 same-argument events; 1 far switch).  The end lists equal the canonical lists at canonFrom = 3/2 and
     stay so to t = 6 (the 18 fixed pieces start and end with them).  The assembly's bendsAt and string-event records (checked fields) agree.
   (3) R (EXACT): R[(m), b] = sum over the walls beta of the line point with label b of m_beta sign<beta, v> q^(m - kStart(b)), from op's table
     (the walls' labels and <beta, v> at the 60 line points, the rays' m_beta at the 30 line points of the parity of m), the certified kStart;
     the same row at every line point of the parity (choice independence); equal to op's R (81 entries); det R = -4 q^210; the m = 0 row is
     (2, 0, ..., 0); its support is the 17 (m, label) classes of the defdata.  op's table is checked for its structure (60 points, cluster
     labels, |<beta, v>| = dim b, 270 ray records, m_beta in {-1, 0, 1} for m != 0; at m = 0, m_beta = 0 on every wall but the label-1 wall,
     where m_beta = 2 sign<beta, v> (dev run 1 of 13 Oct: op F7's "{-2, 0} at m = 0", restated in the brief, holds only where the label-1 wall
     has <beta, v> = -1, e.g. at X'_2; where it has <beta, v> = +1 op's own table has m_beta = +2, so the values at m = 0 are {-2, 0, 2}; the
     check states the sharper true form), the sum rule sum m_beta <beta, v> = 2).
   CONTROLS (each must be detected): a side flipped; an insert removed; a two-label group member removed with the later lists adjusted (in its
     piece: refused at the next boundary; through canonFrom: refused by the canonical lists); sigma of labels 1 and 2 swapped; the canonical lists
     of strings 1 and 2 swapped (they differ); m_beta negated; a non-integer lift (2' {2, 0} -> {2, 0.} from its insert to its release, every list
     adjusted: the replay alone accepts it, the integer-lift check refuses it); a two-label group and a rule-T group presented pre-split into
     single inserts with disjoint sub-enclosures and consistent lists (the replay alone accepts them); op's text with another Global symbol; a
     result text carrying code; one byte of a result file changed; a VERDICT with another anchor; an assembly with partial -> True; a rule-T
     member's shift + 1; a rule-T group with its last member removed and its fields recomputed; a two-label group off the far switch; a
     two-label group with a third label; a job listing with an extra directory; a class hash changed; op's labels 3 and 3' exchanged; the
     anchored list with another defdata hash; tasks.tsv with a T2 changed; the defdata with string 1 at level 1; a start ending at 1/20000; the
     start theory bound to another start; a piece's mode changed; the far switch's labels exchanged; the assembly's bendsAt and its string
     records each with one side flipped; R with the m = 0 entry 2 -> 1 (det R); m_beta negated at ONE line point of the ray m = 8 (choice
     independence).  33 controls in round 1.  (Round 1 said "one per remaining check predicate"; that was not true: several check predicates
     had no control, verify-s215 M1 / attack-s215 M3.)
   ROUND 2 CONTROLS (R2-C01 .. R2-C44; the round-1 controls are kept unchanged): every check predicate now has at least one negative control
     that must FAIL for its stated reason, built by calling the check's own predicate on altered data (the mapping check -> controls is in
     O2/reports/fix2-s215-REPORT.txt): the argument parser (R2-C01 .. C10: an unknown key, orbsha= alone, orb= alone, mode full without orb,
     mode oponly with orb, a key twice, a short orbsha, an unknown mode, three positional arguments, an empty value); the S0 pin, reader-line,
     read, CLASSES and orb-read predicates (C11 .. C15); the anchor (C16); the clusters (C17, C18); the start piece (C19); the replay tags
     tiling, tReached, status, mode, unknownType, stringName, eventTime, disjoint, fixedEvent, events (C20 .. C29); group2Why lastedge and
     degenerate (C30, C31); the pinned record inventory and the "8 two-label group records" pin (C32 .. C35: a two-label group pre-split with
     sub-enclosures BEFORE the far switch, one single insert more, an insert/release pair removed with the lists adjusted, a 6 + 6 split of a
     group; each consistent, so the replay itself reports no failure and only the pinned counts refuse it); op's chosen rays, points, mbOK
     (two), the m = 0 row, the support of R (C36 .. C41); the two orb comparisons (C42 .. C44, mode full only).
   ROUND 2, F0 (fail-closed hygiene, verify M2 / attack M1): (a) after the arguments are parsed and before the first check the run deletes
     data/<out>.m, data/<out>.FAILED.m (out = e8-s215 in mode full, e8-s215-oponly in mode oponly) and every data/e8-s215*.tmp, prints what it
     removed, and writes data/<out>.FAILED.m as a START MARKER (verdict INCOMPLETE); the end of the run replaces it (a pass deletes it after
     writing data/<out>.m), so it stays only if the run never reaches its end (the launcher's time limit, which an in-script CheckAbort cannot
     catch on 13.0, probe of 14 Oct 2026; a crash; a kill).  (b) the whole body runs inside CheckAbort: any Abort ends in endRun with the
     verdict ABORTED (FAILED record, "SOME CHECKS FAILED (ABORTED)", exit 1); and inside Catch: a Throw that escapes the body (it would end the
     launcher's Get with exit 0) ends in endRun with the verdict "STOPPED AT UNCAUGHT THROW".  (c) a failed check in S0, (0), (1), (2) or (3) stops the run at the
     end of that section (before the next section's computation), as the S0 checks already did.
   PASS RULE: every check passes, every control is detected, the numbers of checks and controls are the pinned ones of the mode, and no kernel
     message was printed (counted by a message handler).  Then data/<out>.m is written (after the last check, with "verdict" (with the mode) and
     "script"; inputs by root + relative path + sha256) and the start marker removed; otherwise data/<out>.FAILED.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nMsg = 0; msgShown = {};
Internal`AddHandler["Message", Function[mm, If[TrueQ[Last[mm]], nMsg++; If[Length[msgShown] < 20, AppendTo[msgShown, ToString[Extract[mm, 1, HoldForm], InputForm]]]]]];
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {}; ctrlLabels = {};
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, ToString[l]]];
   Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> ToString[info]]]; ok];
ctrl[l_, detected_, info_: ""] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; AppendTo[ctrlLabels, ToString[l]], nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> ToString[l]]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l, If[info === "", "", "  " <> ToString[info]]]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
ifm[x_] := ToString[x, InputForm];
sha[f_] := If[StringQ[f] && Global`pkgFileExistsQ[f] && ! Global`pkgDirectoryQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
shaBytes[b_] := IntegerString[Hash[ByteArray[b], "SHA256"], 16, 64];
readBytes[f_] := Global`pkgBinaryReadList[f, "Byte"];
readText[f_] := FromCharacterCode[Global`pkgBinaryReadList[f, "Byte"]];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];

(* ---------------------------------------- arguments, paths, the fail-closed end ---------------------------------------- *)
(* ROUND 2 (attack M2): the STRICT argument parser.  Returns <|"ok" -> True, "mode", "pos", "orb", "orbsha"|> or <|"ok" -> False, "why"|>.
   The real arguments and the controls R2-C01 .. C10 go through this one function. *)
argKeys = {"orb", "orbsha", "mode"};
parseArgs[a_] := Catch[Module[{pos, kvs, keys, kv, md, orbV, shaV},
    If[! (ListQ[a] && AllTrue[a, StringQ]), Throw[<|"ok" -> False, "why" -> "the arguments are not strings"|>, "pa"]];
    pos = Select[a, ! StringContainsQ[#, "="] &];
    kvs = Map[StringSplit[#, "=", 2] &, Select[a, StringContainsQ[#, "="] &]];
    If[AnyTrue[kvs, Length[#] =!= 2 || MemberQ[#, ""] &], Throw[<|"ok" -> False, "why" -> "a key=value argument with an empty key or an empty value"|>, "pa"]];
    keys = kvs[[All, 1]];
    If[! SubsetQ[argKeys, keys], Throw[<|"ok" -> False, "why" -> "unknown key(s) " <> ToString[Complement[keys, argKeys], InputForm] <> " (the keys are orb, orbsha, mode)"|>, "pa"]];
    If[! DuplicateFreeQ[keys], Throw[<|"ok" -> False, "why" -> "a key given twice"|>, "pa"]];
    If[Length[pos] > 2, Throw[<|"ok" -> False, "why" -> "more than two positional arguments (only PROJ and CLASSES)"|>, "pa"]];
    kv = Association[Map[Rule @@ # &, kvs]];
    md = Lookup[kv, "mode", "full"];
    If[! MemberQ[{"full", "oponly"}, md], Throw[<|"ok" -> False, "why" -> "unknown mode " <> md <> " (full or oponly)"|>, "pa"]];
    orbV = Lookup[kv, "orb", None]; shaV = Lookup[kv, "orbsha", None];
    If[StringQ[orbV] =!= StringQ[shaV], Throw[<|"ok" -> False, "why" -> "orb= and orbsha= must be given together (one of them alone is refused)"|>, "pa"]];
    If[md === "full" && ! StringQ[orbV], Throw[<|"ok" -> False, "why" -> "mode full (the default, the run of record) requires orb= and orbsha= (an op-only run needs the explicit mode=oponly)"|>, "pa"]];
    If[md === "oponly" && StringQ[orbV], Throw[<|"ok" -> False, "why" -> "mode oponly takes no orb= and no orbsha="|>, "pa"]];
    If[StringQ[shaV] && ! StringMatchQ[shaV, RegularExpression["[0-9a-f]{64}"]], Throw[<|"ok" -> False, "why" -> "orbsha= is not 64 lowercase hexadecimal digits"|>, "pa"]];
    <|"ok" -> True, "why" -> "", "mode" -> md, "pos" -> pos, "orb" -> orbV, "orbsha" -> shaV|>], "pa"];
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptDir = slashes[DirectoryName[scriptPath]];
scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
(* the output names of the mode (defaults until the arguments are parsed: mode full) *)
outDir = Global`TCWork <> "/route2e8/o2/s215/data";
mode = "full"; outName = "e8-s215"; outF = outDir <> "/" <> outName <> ".m"; failF = outDir <> "/" <> outName <> ".FAILED.m";
(* the pinned numbers of checks and controls of each mode (the pass rule requires them).  Round 1: 43 checks (+2 with orb), 33 controls.
   Round 2: + the check ARGS (both modes) and the orb-read check (mode full); + the controls R2-C01 .. C44 (C15, C42, C43, C44 need orb). *)
expChecksBy = <|"full" -> 47, "oponly" -> 44|>; expCtrlsBy = <|"full" -> 77, "oponly" -> 73|>;
expChecks = expChecksBy["full"]; expCtrls = expCtrlsBy["full"];
outData = <||>; hashRes = None; pinSpec = None;
inputsSoFar[] := If[ListQ[hashRes], Map[<|"root" -> #[[2]], "path" -> #[[3]], "sha256" -> #[[5]], "pinned" -> #[[4]]|> &, hashRes], "not computed"];
writeOut[data_, f_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Global`pkgPut[data, tmp]; back = Quiet[Check[Global`pkgGet[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
(* the fail-closed end (round 2: the mode in the verdict and the SUMMARY line; ABORTED; the start marker; never a .m beside a failure) *)
endRun[stage_] := Module[{pass, verdict, ok},
   pass = stage === "complete" && nFail == 0 && nCtrlSeen == nCtrl && nChk == expChecks && nCtrl == expCtrls && nMsg == 0;
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "ABORTED", "ABORTED", stage === "complete", "SOME CHECKS FAILED", True, "STOPPED AT " <> ToString[stage]],
     "mode" -> mode, "checks" -> {nChkPass, nChk - nChkPass}, "checksExpected" -> expChecks, "controls" -> {nCtrlSeen, nCtrl}, "controlsExpected" -> expCtrls,
     "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   If[stage === "ABORTED", Print["  ABORTED: the evaluation was aborted (Abort[] or a contract abort) after ", nChk, " checks and ", nCtrl, " controls: the run fails"]];
   If[nMsg > 0, Print["  kernel messages printed: ", nMsg, "  (first ones: ", msgShown, ")"]];
   Print["SUMMARY  mode ", mode, If[mode === "full", " (orb required)", " (op's table only; no orb)"], ";  checks: ", nChkPass, " passed, ", nChk - nChkPass, " failed (", nChk, " run, ", expChecks,
    " expected);  controls: ", nCtrlSeen, " of ", nCtrl, " detected (", expCtrls, " expected);  kernel messages: ", nMsg, ";  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF];
    If[TrueQ[ok],
     If[Global`pkgFileExistsQ[failF], Global`pkgDeleteFile[failF]];
     Print["  wrote data/" <> FileNameTake[outF] <> " (sha256 " <> sha[outF] <> "): verdict " <> verdict["result"] <> ", mode " <> mode <> ", script sha256 " <> scriptSha <>
       ";  the start marker data/" <> FileNameTake[failF] <> " removed (present: " <> ToString[Global`pkgFileExistsQ[failF]] <> ")"];
     Print["ALL CHECKS PASSED"]; exitRequested = 0; Exit[0]];
    Print["FAIL  the output data/" <> FileNameTake[outF] <> " could not be written (the read-back of the .tmp file did not return its verdict)"];
    verdict["result"] = "OUTPUT NOT WRITTEN"];
   If[Global`pkgFileExistsQ[outF], Global`pkgDeleteFile[outF]]; If[Global`pkgFileExistsQ[outF <> ".tmp"], Global`pkgDeleteFile[outF <> ".tmp"]];
   ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "script" -> scriptRec, "inputs" -> inputsSoFar[],
      "argumentsRefused" -> If[AssociationQ[pa] && pa["ok"] === False, pa["why"], None]|>, failF];
   Print["  ", If[TrueQ[ok], "wrote data/" <> FileNameTake[failF] <> " (sha256 " <> sha[failF] <> "): verdict " <> verdict["result"], "the failure record could not be written"],
    ";  data/" <> FileNameTake[outF] <> " NOT written (present: " <> ToString[Global`pkgFileExistsQ[outF]] <> ")"];
   Print[If[stage === "ABORTED", "SOME CHECKS FAILED (ABORTED)", "SOME CHECKS FAILED"]]; exitRequested = 1; Exit[1]];
(* F0 (c): a failed check stops the run at the end of its section, before the next section's computation relies on it *)
gate[s_] := If[nFail > 0, Print["  STOP -- a check failed in ", s, ": the later computation relies on it (F0 (c))"]; endRun[s]];

(* F0 (b): the whole body runs inside CheckAbort; any Abort ends in endRun["ABORTED"] (the launcher's time limit is not caught: the start marker).
   Also inside Catch (any tag) and Catch (untagged): a Throw that escapes the body would otherwise end the launcher's Get with exit 0 (probe of
   14 Oct 2026); it ends in endRun["UNCAUGHT THROW"].  The body itself always ends in endRun (Exit).  wolframscript's Exit is itself a Throw
   (tag "WolframScriptExitCode", dev run 2 of 14 Oct 2026): endRun records its exit code in exitRequested before it calls Exit, and the code after
   the Catches passes that Exit on (whatever its tag); only a Throw with no exit requested ends in endRun["UNCAUGHT THROW"]. *)
thrownTag = "none (an untagged Throw)"; exitRequested = None;
CheckAbort[(Catch[Catch[(
args = Rest[$ScriptCommandLine];
pa = parseArgs[args];
mode = If[TrueQ[pa["ok"]], pa["mode"], If[MemberQ[args, "mode=oponly"], "oponly", "full"]];
useOrb = mode === "full";
outName = If[mode === "oponly", "e8-s215-oponly", "e8-s215"]; outF = outDir <> "/" <> outName <> ".m"; failF = outDir <> "/" <> outName <> ".FAILED.m";
expChecks = expChecksBy[mode]; expCtrls = expCtrlsBy[mode];
posArgs = If[TrueQ[pa["ok"]], pa["pos"], Select[args, ! StringContainsQ[#, "="] &]];
projRoot = slashes[If[Length[posArgs] >= 1, posArgs[[1]], Global`pkgVProj]];
classRoot = slashes[If[Length[posArgs] >= 2, posArgs[[2]], scriptDir <> "/classes-back"]];
orbArg = If[TrueQ[pa["ok"]] && useOrb, pa["orb"], None]; orbShaArg = If[TrueQ[pa["ok"]] && useOrb, pa["orbsha"], None];
orbRoot = If[StringQ[orbArg], slashes[DirectoryName[orbArg]], None]; orbName = If[StringQ[orbArg], FileNameTake[orbArg], None];
(* F0 (a): delete this mode's output, its FAILED record and every e8-s215*.tmp before the first check; then write the START MARKER *)
staleList = Select[DeleteDuplicates[Join[{outF, failF}, If[Global`pkgDirectoryQ[outDir], Map[slashes, Global`pkgFileNames["e8-s215*.tmp", outDir]], {}]]], FileExistsQ];
Scan[DeleteFile, staleList];
markerOK = writeOut[<|"verdict" -> <|"result" -> "INCOMPLETE", "mode" -> mode, "note" -> "the start marker of e8-s215.wls (F0): the end of the run replaces it; it remains only if the run did not reach its end (time limit, crash, kill)"|>,
    "script" -> scriptRec|>, failF];

Print["e8-s215.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  the kernel evaluates ", If[StringQ[$InputFileName] && $InputFileName =!= "", "a temporary copy", "it directly"], ")"];
Print["  mode ", mode, ";  PROJ = ", projRoot, ";  CLASSES = ", classRoot, ";  orb = ", If[StringQ[orbArg], orbArg <> " (pinned by the argument orbsha=" <> orbShaArg <> ")",
   "none: R is compared with op's table only"]];
Print["  F0: removed at the start (this script's stale outputs of mode ", mode, " and every e8-s215*.tmp): ", If[staleList === {}, "none present", ifm[Map[FileNameTake, staleList]]],
  ";  start marker data/", FileNameTake[failF], " (verdict INCOMPLETE) written: ", markerOK, ";  data/", FileNameTake[outF], " present: ", Global`pkgFileExistsQ[outF]];
chk["ARGS [R2-K1]: the arguments are accepted (at most PROJ and CLASSES positional; keys orb, orbsha, mode only, each once, non-empty; orb= and orbsha= together; mode full requires them, mode oponly refuses them; orbsha 64 lowercase hex)",
  TrueQ[pa["ok"]], If[TrueQ[pa["ok"]], "mode " <> mode, "REFUSED: " <> ToString[pa["why"]] <> ";  arguments " <> ifm[args]]];
If[! TrueQ[pa["ok"]], Print["  ARGS: STOP -- the arguments are refused: ", pa["why"]]; endRun["ARGS"]];

(* ============================================================ S0 ============================================================ *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script), the e8s2 reader, the reads"];
FR = "cluster/e8-track-final/e8-track-survey/";
anchor = "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557";
taskNames = Join[Table["ev-" <> IntegerString[i, 10, 2], {i, 0, 5}], Table["fx-" <> IntegerString[i, 10, 2], {i, 0, 17}]];
jobPins = {"b15b0a85adb473b47a1fc5b52fd00fa91baef0ecd870895608961172eaad8737", "adb16653b8ad89f411cb018c5c810c7df02ea14f11e1bb132e97b007b54b1600",
   "3087820ec0d6fd7b5c3b4d38ebe127a910dd4e91eebcdc1333a26d68065d109f", "69172d66150f9f35ca8f6c8fbf4a968e2fbfd2ead6be0b52fba9587161fa3e29",
   "c750f867a8584a85c5686807c12733578b3b17c0e1fe67e06df8ce6292b5dc22", "8036e2047b3156943d814f3555421e0bb8aed8a2830434b97c00bb806844188f",
   "ad651faf740e8a8e75985e2c92c5132eea04e6215def7137da1b5442a7c10657", "46bb9839d7c1e56a632540a53153db12a17c78dca7b0e410b35374157d895019",
   "3f325cabce979dfe51d65c9c7f5c4e06e71f5efa04d74fd0063c15c4f8620ef9", "23591e09a5f495d9b8cd4109eed7dc5f6b51ae4dad240fc48beb3b1b646a3d4d",
   "a821e519b234a424d2ba2fdae6991fb268f489f6d7724a552c1b9cb816d7fbe2", "8100608b92d12f729d09c30058ea6c2bf32026e876c2d29ff7be4e471d5bf889",
   "6a86d9fd1efbcb7bd18509203bfd1b8f7885d663f62d518fb484aa18a2357059", "a85cda53b29bcb451ae5c1e47549588f6a7bfa40806036680ddadba7712aa262",
   "c35d50cfab1cadd379313940e2d30914e1f73a009be897204642aea4aa8c82bb", "a4afe3a371005fd682b2a81b240080404312e1c44a404d01de73065c11501ba6",
   "b567eec04e4f7712df3c9ae56a24a5bde1056c46af8d94ef4a6412645071480c", "fa4b3c7dc79a3a2a2e5ba48725b4b725329a6b6b731a5ac2295593cd0594cf63",
   "ffc85e96a4c2b0d486d500ff1277611f689e6fc5cd0e6f847f64a10a78b0d193", "3a4060e9d1aea4d5acadd628a64718d06b4d9cf92c32bd76a75209065b6d9426",
   "e848e18c2fed29ef0f96ea131aaa50dfc336cf32994efcb8e38e7a0430ad950b", "2ce4afd891a602d4fb3a8863a3b006e4601cf11110223e839a5052e2d2323c53",
   "b0932ee7df9fcd5d0ad8753bac05ef7391c7641e4b1b794dd0189ed788262dc4", "b14d417e0b51cf569ca47efe71c1069be8efcf2112650045133c0855dab8bbff"};
classPins = {{"e8thim-class-1-L0.m", "9f2d14766c703006d439d2c5ff76d2b10e5720e997fda94eb04934ad3d369604"},
   {"e8thim-class-1-L26.m", "42eaff4c4165eaa67ead6f89a7021531a6d3facc0716c6baf45eb9d8a7265576"},
   {"e8thim-class-2-L49.m", "983e60573933f91d854cd5b4c05003366a970d67f006341211616c5676a68fd9"},
   {"e8thim-class-2p-L17.m", "2dcabd4aa4f275c9c95c3af977daa2ac823b37f398d7491a0c9c48e4e0401e2b"},
   {"e8thim-class-2p-L51.m", "d3185280001adafc85c207ea66f881c87cd618683b01f2619e5b874cc25ba484"},
   {"e8thim-class-3-L10.m", "af93d40a61dda9d0bec26a4fb9877c7b154b80aa66a4b36003bfbb70d5a8084d"},
   {"e8thim-class-3-L18.m", "3e50ae8351193f4ac37cb00ebdae8d06b25ef8d7ea737797e7ce6040c3d3db52"},
   {"e8thim-class-3p-L10.m", "22ec76ff1d17b3c8d910e2087fdcf603345323cfcc344393445dfafe2b08fcfb"},
   {"e8thim-class-3p-L26.m", "6a303a80d2a1636010b5ae112f939fb310a56aaca0b20f568dfe27b8e4c8323b"},
   {"e8thim-class-3p-L8.m", "17108aca61364f542100f63e5932b867c19aa601f54ff5eed77950c1d09db1fa"},
   {"e8thim-class-4-L35.m", "acd31ba801638339c6a8d29601266e22192726384240c620e39de19159f6e0b7"},
   {"e8thim-class-4-L51.m", "8241cf88488af9b63ddb907c194b13e628098f6df64fc966f15ca7030352bae2"},
   {"e8thim-class-4p-L10.m", "7c0240b6369543b71281a7ae5a8b8964460d71c9b1934d73820e2d27afda7819"},
   {"e8thim-class-4p-L18.m", "1345d8aea8425e534348d173254050ebfc05e62334d82538b2037f69a7111920"},
   {"e8thim-class-5-L18.m", "82fb8d26e044050ca40bd4658710e40dd00454566e0a3848a4ea1db99f592808"},
   {"e8thim-class-5-L8.m", "7a60e46c775bfaa46cc935008dbf0a5d60e8eb5fa5f2c3031c76be4e51859304"},
   {"e8thim-class-6-L35.m", "ce71a4ec5cdc5d2804eb170fffd5006917232d0e2da3334a760bdbf6f982b398"}};
pinAsm = "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"; pinDef = "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0";
pinRT = "c8b90a13a00a5f60b70e8377f9be9ad3ab01508d5dece1b68b39763f9332b607"; pinTasks = "7c102de1162c9dadde57a4a1e547f7eb0ad9e1d1bc76cfeff4118558c3d31c9d";
pinSpec = Join[{
    {"anchored list CODE-SHA256SUMS.txt (its sha256 = the anchor)", "PROJ", FR <> "CODE-SHA256SUMS.txt", anchor},
    {"results/final-anchor.txt", "PROJ", FR <> "results/final-anchor.txt", "c326176082fa7b89a8087464e0eab3ff5b462a2d000aafef4ffeee100a5aa146"},
    {"results/VERDICT.txt", "PROJ", FR <> "results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
    {"tasks.tsv", "PROJ", FR <> "tasks.tsv", pinTasks},
    {"results/start.m", "PROJ", FR <> "results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
    {"results/start-theory.m", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
    {"results/jobs/assembly.m", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
    {"vtrack-assemble.wls (lines 166-172 = the e8s2 reader)", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", pinAsm},
    {"vt-events-e8.wl (rule T: the field definitions; hashed, not loaded)", "PROJ", FR <> "work/route2e8/cert8/tracker/vt-events-e8.wl", pinRT},
    {"pinned defdata e8-defdata.m", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", pinDef},
    {"op's exact table e8op-labels.m", "PROJ", "work/route2e8/s0/op/data/e8op-labels.m", "d06c07e4a814b2ffa228ff8a0917367785496e7bdd74078742e00154ec4fa4c6"},
    {"Part B rays e8lg-rays.m", "PROJ", "work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
    {"class copy-back tarball (hashed only)", "PROJ", "cluster/e8-thim-classes-back.tar.gz", "cc74ed7cc4167e908f943069d2aaba06c911a05cfc74cf419b00c9f251c216c4"},
    {"class inventory", "CLASSES", "data/e8thim-classes-inventory.txt", "0174449cdff5f8ecebf84b204c39a36e24870341e5c4f1f47114970720ce0d43"}},
   Table[{"job result " <> taskNames[[i]], "PROJ", FR <> "results/jobs/" <> taskNames[[i]] <> "/result.m", jobPins[[i]]}, {i, 24}],
   Map[{"class file " <> #[[1]] <> " (hashed only)", "CLASSES", "work/route2e8/thim/data/classes/" <> #[[1]], #[[2]]} &, classPins],
   If[useOrb, {{"orb's output (pinned by the argument orbsha)", "ORB", orbName, ToLowerCase[orbShaArg]}}, {}]];
rootDir = <|"PROJ" -> projRoot, "CLASSES" -> classRoot, "ORB" -> orbRoot|>;
pathOf[name_] := Module[{r = SelectFirst[pinSpec, #[[1]] === name &]}, rootDir[r[[2]]] <> "/" <> r[[3]]];
If[! Global`pkgDirectoryQ[classRoot],
  chk["S0: the CLASSES folder " <> classRoot <> " exists (the class inventory and the 17 class files, unpacked from PROJ/cluster/e8-thim-classes-back.tar.gz)", False];
  Print["  CLASSES is missing.  Make it (Git Bash; --force-local for a path with a drive letter):"];
  Print["    mkdir -p \"", classRoot, "\" && tar --force-local -xzf \"", projRoot, "/cluster/e8-thim-classes-back.tar.gz\" --strip-components=1 -C \"", classRoot,
   "\" e8-thim-classes/data/e8thim-classes-inventory.txt e8-thim-classes/work/route2e8/thim/data/classes"];
  endRun["S0"]];
chk["S0: the CLASSES folder exists", True, classRoot];
hashRes = Map[Append[#, sha[rootDir[#[[2]]] <> "/" <> #[[3]]]] &, pinSpec];
pinsOKf[hr_] := Select[hr, #[[5]] =!= #[[4]] &] === {};   (* round 2: the predicate of the pin check as a function (control R2-C11) *)
Module[{bad = Select[hashRes, #[[5]] =!= #[[4]] &]},
  Do[Print["  input  ", r[[1]], ":  ", r[[2]], "/", r[[3]], "  sha256 ", r[[5]], If[r[[5]] === r[[4]], "  = pin", "  PIN " <> r[[4]]]], {r, hashRes}];
  chk["S0: every input's SHA-256 equals its pin (" <> ToString[Length[hashRes] - Length[bad]] <> " of " <> ToString[Length[hashRes]] <> ")", pinsOKf[hashRes]];
  If[bad =!= {}, Print["  S0: STOP -- a pinned input differs or is missing: ", bad[[All, 1]]]; endRun["S0"]]];
(* the e8s2 reader: lines 166-172 of the pinned assembler (sha256 checked above), evaluated here *)
asmCodeText = readText[pathOf["vtrack-assemble.wls (lines 166-172 = the e8s2 reader)"]];
asmCodeLines = StringSplit[asmCodeText, "\n", All];
(* round 2: the reader-line predicate as a function of the text (the same conditions; control R2-C12) *)
readerOKf[txt_] := Module[{ls = StringSplit[txt, "\n", All]}, Length[ls] >= 172 && StringFreeQ[txt, "\r"] &&
   StringStartsQ[ls[[166]], "safeAllowed = {\"HoldComplete\", \"List\", \"Association\", \"Rule\""] &&
   StringStartsQ[ls[[167]], "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = "] &&
   StringStartsQ[ls[[168]], "safeParse[s0_] := Module[{s = s0, h}, "] && StringStartsQ[ls[[169]], "   If[! SubsetQ[safeCodes, "] &&
   StringStartsQ[ls[[170]], "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]]; "] &&
   StringStartsQ[ls[[171]], "   If[! SubsetQ[safeFull, "] && StringContainsQ[ls[[171]], "ReleaseHold[h]]"] &&
   StringStartsQ[ls[[172]], "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}, "]];
readerOK = readerOKf[asmCodeText];
chk["S0: lines 166-172 of the pinned vtrack-assemble.wls (9f008af4...) are the e8s2 reader (safeAllowed; safeFull, safeCodes; safeParse; safeGet)", readerOK];
If[! readerOK, Print["  S0: STOP -- the reader lines are not where they were expected"]; endRun["S0"]];
ToExpression[asmCodeLines[[166]]]; ToExpression[asmCodeLines[[167]]]; ToExpression[StringRiffle[asmCodeLines[[168 ;; 171]], "\n"]]; ToExpression[asmCodeLines[[172]]];
chk["S0: the reader is defined and reads a small honest data text (an Association of a list with a rational)",
  Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1 && safeParse["<|\"a\" -> {1, 2/3}, \"b\" -> None|>"] === <|"a" -> {1, 2/3}, "b" -> None|>,
  "whitelist " <> ifm[safeFull]];
ev00Bytes = readBytes[pathOf["job result ev-00"]];
chk["S0: the in-memory SHA-256 of a file's bytes equals its FileHash (so the byte-alteration control below is a real hash test)", shaBytes[ev00Bytes] === jobPins[[1]]];
opFile = pathOf["op's exact table e8op-labels.m"];
rd[name_] := safeGet[pathOf[name]];
asm = rd["results/jobs/assembly.m"]; st = rd["results/start.m"]; th = rd["results/start-theory.m"]; defd = rd["pinned defdata e8-defdata.m"];
raysB = rd["Part B rays e8lg-rays.m"];
jobs = Table[rd["job result " <> nm], {nm, taskNames}];
readsOKf[a_, s_, t_, d_, js_, rb_] := AssociationQ[a] && AssociationQ[s] && AssociationQ[t] && AssociationQ[d] && AllTrue[js, AssociationQ] && MatchQ[rb, {__Rule}];
readOK = readsOKf[asm, st, th, defd, jobs, raysB];   (* round 2: the same predicate as a function (control R2-C13) *)
chk["S0: assembly.m, start.m, start-theory.m, the defdata and the 24 job results read through the reader as Associations; Part B's rays as a list of rules",
  readOK, ifm[{AssociationQ[asm], AssociationQ[st], AssociationQ[th], AssociationQ[defd], Count[jobs, _Association], Head[raysB]}]];
opPlain = safeGet[opFile];
opD = Block[{safeFull = Append[safeFull, "Global`qQ"]}, safeGet[opFile]];
chk["S0: op's file: the unextended reader refuses it (it holds Global`qQ); the reader extended by EXACTLY Global`qQ reads it as an Association",
  opPlain === $Failed && AssociationQ[opD], ifm[{opPlain === $Failed, AssociationQ[opD]}]];
If[! (readOK && AssociationQ[opD]), Print["  S0: STOP -- a file could not be read as data"]; endRun["S0"]];
orbD = None;
If[useOrb, orbD = safeGet[rootDir["ORB"] <> "/" <> orbName]];   (* orb's file holds no Global symbol: the unextended reader *)
If[useOrb,
  chk["S0 [R2-K2]: orb's output " <> orbName <> " (pinned above by orbsha) read through the unextended reader as an Association (mode full: orb is required)", AssociationQ[orbD]];
  If[! AssociationQ[orbD], Print["  S0: STOP -- orb's output could not be read as data"]; endRun["S0"]]];

(* ============================================================ (0) ============================================================ *)
section["(0) INTEGRITY of the certified run"];
labs = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}; nL = 9;
k0exp = {0, 1, 1, 0, 0, 1, 0, 0, 1};
codeSums = Association[Map[Function[l, With[{p = StringSplit[StringTrim[l], " *", 2]}, If[Length[p] == 2, p[[2]] -> p[[1]], Nothing]]],
    StringSplit[readText[pathOf["anchored list CODE-SHA256SUMS.txt (its sha256 = the anchor)"]], "\n"]]];
anchorOKf[txt_] := StringTrim[txt] === anchor;   (* round 2: the same predicate as a function (control R2-C16) *)
chk["(0) the anchor: sha256 of CODE-SHA256SUMS.txt = 0e43a0cc... (pinned above) and results/final-anchor.txt holds it",
  anchorOKf[readText[pathOf["results/final-anchor.txt"]]]];
anchoredOK[cs_, a_] := Lookup[cs, "./tasks.tsv", None] === pinTasks && Lookup[cs, "./work/route2e8/cert8/tracker/data/e8-defdata.m", None] === pinDef &&
   Lookup[cs, "./work/route2e8/cert8/tracker/vtrack-assemble.wls", None] === pinAsm && Lookup[cs, "./work/route2e8/cert8/tracker/vt-events-e8.wl", None] === pinRT &&
   AssociationQ[a] && AssociationQ[a["manifest"]] && a["manifest"]["vtrack-assemble.wls"] === pinAsm && a["manifest"]["defdata"] === pinDef && a["manifest"]["vt-events-e8.wl"] === pinRT;
chk["(0) the anchored list names tasks.tsv, the defdata, vtrack-assemble.wls and vt-events-e8.wl with the hashes pinned here, and the assembly's manifest records the same code and data",
  anchoredOK[codeSums, asm], ToString[Length[codeSums]] <> " lines in the anchored list"];
vText = readText[pathOf["results/VERDICT.txt"]];
verdictOK[v_] := StringQ[v] && StringStartsQ[v, "VERDICT: CERTIFIED (0, 6] -- "] && StringContainsQ[v, "anchor: CODE-SHA256SUMS.txt sha256 " <> anchor <> " = ANCHOR"] &&
   StringContainsQ[v, "link None"] && StringContainsQ[v, "24 task logs RESULT CERTIFIED"];
chk["(0) results/VERDICT.txt: 'VERDICT: CERTIFIED (0, 6]', the anchor 0e43a0cc... = ANCHOR, link None, 24 task logs RESULT CERTIFIED", verdictOK[vText]];
assemblyOK[a_] := AssociationQ[a] && a["certified"] === True && a["range"] === {0, 6} && a["version"] === "tracker-v3-e8" && a["synthetic"] === False &&
   a["testOnly"] === False && a["partial"] === False && a["link"] === None && MatchQ[a["checks"], {_Integer, 0}] && MatchQ[a["controls"], {n_Integer, n_Integer}];
chk["(0) assembly.m: certified True, range {0, 6}, version tracker-v3-e8, synthetic False, testOnly False, partial False, link None, 0 failed checks, every control refused",
  assemblyOK[asm], ifm[Lookup[asm, {"certified", "range", "version", "synthetic", "testOnly", "partial", "link", "checks", "controls"}]]];
shStart = sha[pathOf["results/start.m"]]; shTheory = sha[pathOf["results/start-theory.m"]];
jobPairs = Table[{taskNames[[i]] <> "/result.m", sha[pathOf["job result " <> taskNames[[i]]]]}, {i, 24}];
inputsOK[a_, shS_, shT_, pairs_] := AssociationQ[a] && AssociationQ[a["inputs"]] && a["inputs"]["start"] === shS && a["inputs"]["theory"] === shT &&
   ListQ[a["inputs"]["jobs"]] && Sort[a["inputs"]["jobs"]] === Sort[pairs];
chk["(0) the input sha256s recorded in assembly.m (start, theory, the 24 job results) equal the files present", inputsOK[asm, shStart, shTheory, jobPairs]];
jobsDir = projRoot <> "/" <> FR <> "results/jobs";
entries = Map[FileNameTake, Global`pkgFileNames["*", jobsDir]]; dirsIn = Select[entries, Global`pkgDirectoryQ[jobsDir <> "/" <> #] &];
contents = Association[Map[# -> Map[FileNameTake, Global`pkgFileNames["*", jobsDir <> "/" <> #]] &, dirsIn]];
listingOK[en_, di_, co_] := Sort[en] === Sort[Append[taskNames, "assembly.m"]] && Sort[di] === Sort[taskNames] && AllTrue[taskNames, Sort[Lookup[co, #, {}]] === {"ckpt.m", "result.m"} &];
chk["(0) RA2-M1: results/jobs holds exactly the 24 task directories of tasks.tsv and assembly.m; every task directory exactly ckpt.m (not read) and result.m",
  listingOK[entries, dirsIn, contents], ToString[Length[entries]] <> " entries"];
parseRat[x_String] := Which[StringMatchQ[x, DigitCharacter ..], FromDigits[x], StringMatchQ[x, DigitCharacter .. ~~ "/" ~~ DigitCharacter ..],
   Divide @@ Map[FromDigits, StringSplit[x, "/"]], True, $Failed];
tsvRows = Map[StringSplit[#, "\t"] &, Select[Map[StringTrim, StringSplit[readText[pathOf["tasks.tsv"]], "\n"]], StringLength[#] > 0 && ! StringStartsQ[#, "#"] &]];
tasksOK[rows_, js_] := Length[rows] == 24 && AllTrue[rows, Length[#] >= 4 &] && rows[[All, 2]] === taskNames &&
   AllTrue[Range[24], parseRat[rows[[#, 3]]] === js[[#, "T1"]] && parseRat[rows[[#, 4]]] === js[[#, "T2"]] &] && js[[1, "T1"]] === 1/10000 && js[[24, "T2"]] === 6;
chk["(0) tasks.tsv: 24 tasks in the order of the pinned names; their T1, T2 equal the job results' T1, T2 (tiling [1/10000, 6])", tasksOK[tsvRows, jobs]];
idQ[x_] := MatchQ[x, {_Integer, _}] && 1 <= First[x] <= nL;
liftQ[x_] := MatchQ[x, {_Integer, _Integer}] && 1 <= First[x] <= nL;
sideQ[x_] := x === 1 || x === -1;
bendQ[b_] := MatchQ[b, {_, _}] && idQ[First[b]] && sideQ[Last[b]];
blistQ[l_] := ListQ[l] && AllTrue[l, bendQ];
exQ[x_] := MatchQ[x, _Integer | _Rational];
defOKf[d_] := AssociationQ[d] && d["labels"] === labs && d["synthetic"] === False && d["canonFrom"] === 3/2 && ListQ[d["clusters"]] && AllTrue[d["clusters"], AssociationQ] &&
   Sort[Map[{#["Lambda0"], Sort[#["labels"]]} &, d["clusters"]]] === {{-2, {2, 3, 6, 9}}, {2, {1, 4, 5, 7, 8}}} && ListQ[d["strings"]] && Length[d["strings"]] === nL &&
   AllTrue[d["strings"], AssociationQ] && AllTrue[Range[nL], d["strings"][[#, "label"]] === labs[[#]] && d["strings"][[#, "jo"]] === # && d["strings"][[#, "k0"]] === k0exp[[#]] &&
      IntegerQ[d["strings"][[#, "nStart"]]] && blistQ[d["strings"][[#, "canon"]]] &];
defOK = defOKf[defd];
chk["(0) the defdata (cf25a987): labels 1, 2, 2', 3, 3', 4, 4', 5, 6; real classes (synthetic False); canonFrom 3/2; clusters {2, 2', 4, 6} over -2 and {1, 3, 3', 4', 5} over +2; string s = label s from its own root (jo = s) at k0; canonical lists well formed",
  defOK, If[ListQ[defd["strings"]], ifm[defd["strings"][[All, {"label", "jo", "nStart", "k0"}]]], ""]];
If[! defOK, Print["  STOP -- the defdata is not the expected one"]; endRun["S0"]];
canon = defd["strings"][[All, "canon"]]; canonFrom = defd["canonFrom"];
specs = Table[<|"jo" -> defd["strings"][[s, "jo"]], "nStart" -> defd["strings"][[s, "nStart"]]|>, {s, nL}];
invRows = Map[StringSplit[#, "\t"] &, Select[StringSplit[readText[pathOf["class inventory"]], "\n"], StringLength[StringTrim[#]] > 0 && ! StringStartsQ[#, "#"] &]];
invPairs = Map[{#[[1]], #[[2]]} &, Select[invRows, Length[#] >= 2 &]];
actPairs = Map[{#[[1]], sha[classRoot <> "/work/route2e8/thim/data/classes/" <> #[[1]]]} &, classPins];
defClasses = If[AssociationQ[defd["inputs"]], Lookup[defd["inputs"], "classes", None], None];
classesOK[dc_, inv_, act_] := ListQ[dc] && Length[dc] == 17 && AllTrue[dc, MatchQ[#, {_String, _String}] &] && Sort[dc] === Sort[inv] && Sort[dc] === Sort[act];
chk["(0) the defdata's 17 class hashes = the class collection's inventory = the sha256 of the 17 class files present (CLASSES)", classesOK[defClasses, invPairs, actPairs],
  ToString[Length[invPairs]] <> " inventory rows"];
startOKf[s_] := AssociationQ[s] && s["ok"] === True && s["R"] === 1/5000 && s["tEnd"] === 1/10000 && s["endBends"] === Table[{}, {nL}] && MatchQ[s["sigma"], {__Integer}] &&
   Length[s["sigma"]] === nL;
chk["(0) start.m: ok, R = 1/5000, tEnd = 1/10000, the nine end lists straight (empty), sigma nine integers", startOKf[st], ifm[{st["R"], st["tEnd"], st["sigma"]}]];
theoryOKf[t_, sh_] := AssociationQ[t] && t["ok"] === True && t["labelsOK"] === True && t["startSha"] === sh;
chk["(0) start-theory.m: ok, labelsOK (the exact labels), bound to this start.m by its sha256", theoryOKf[th, shStart]];
piecesOK[a_, js_] := AssociationQ[a] && a["pieces"] === Prepend[Table[{j["T1"], j["T2"], j["mode"]}, {j, js}], {0, 1/10000, "start"}];
chk["(0) the assembly's pieces = the start (0, 1/10000] and the 24 tasks in order with their modes", piecesOK[asm, jobs]];
gate["(0)"];

(* ============================================================ (1) ============================================================ *)
section["(1) HEIGHT INDICES"];
kStartOf[sig_] := Table[sig[[specs[[s, "jo"]]]] + 2 specs[[s, "nStart"]], {s, nL}];
kStartL = kStartOf[st["sigma"]]; kStart = AssociationThread[labs -> kStartL];
chk["(1) kStart(b) = sigma_jo(b) + 2 nStart(b) = k0(b) for all nine strings (k0 = 0 for 1, 3, 3', 4', 5 over +2; 1 for 2, 2', 4, 6 over -2)", kStartL === k0exp,
  "sigma " <> ifm[st["sigma"]] <> ", nStart " <> ifm[specs[[All, "nStart"]]] <> ", kStart " <> ifm[Normal[kStart]]];
opCluster = If[MatchQ[opD["clusterOf"], {__Rule}], Association[opD["clusterOf"]], <||>];
(* round 2: the same predicate as a function of the defdata and op's clusterOf (controls R2-C17, C18) *)
clustersOKf[dd_, oc_] := Table[If[MemberQ[SelectFirst[dd["clusters"], #["Lambda0"] < 0 &]["labels"], s], 1, 0], {s, nL}] === k0exp &&
   Map[If[Lookup[oc, #, 0] < 0, 1, 0] &, labs] === k0exp && Sort[Values[oc]] === Sort[2 (1 - 2 k0exp)];
chk["(1) the defdata's clusters and op's clusterOf give the same height indices (Lambda0 = -2 <-> k0 = 1)", clustersOKf[defd, opCluster]];
gate["(1)"];

(* ============================================================ (2) ============================================================ *)
section["(2) THE INDEPENDENT REPLAY from the straight strings at t = 1/10000 through the 24 pieces"];
stringTypes = {"insert", "release", "translateGroup"}; knownTypes = {"sameArg", "insert", "release", "farSwitch", "translateGroup"};
listTags = {"startList", "bendsBefore", "endList"};
meetQ[{a1_, b1_}, {a2_, b2_}] := TrueQ[a1 <= b2 && a2 <= b1];
(* the edge walk: ins = {{edge, bend}, ...} (edges validated in 1 .. nb + 1); recorded order kept on each edge *)
applyWalk[cur_List, ins_List] := Module[{nb = Length[cur]}, Join @@ Table[Join[Cases[ins, {e, b_} :> b], If[e <= nb, {cur[[e]]}, {}]], {e, 1, nb + 1}]];
verts[spec_, cur_] := Join[{{spec["jo"], spec["nStart"]}}, cur[[All, 1]], {"far"}];
(* relation of a triple {A, B, O} to the representative's: {m, False} a shifted copy, {m, True} a shifted copy of the reversal, else None *)
relOf[{a_, b_, o_}, {a0_, b0_, o0_}] := Module[{cp, rv},
   cp = a[[1]] === a0[[1]] && b[[1]] === b0[[1]] && o[[1]] === o0[[1]] && SameQ[a[[2]] - a0[[2]], b[[2]] - b0[[2]], o[[2]] - o0[[2]]];
   rv = a[[1]] === b0[[1]] && b[[1]] === a0[[1]] && o[[1]] === o0[[1]] && SameQ[a[[2]] - b0[[2]], b[[2]] - a0[[2]], o[[2]] - o0[[2]]];
   Which[cp && ! rv, {o[[2]] - o0[[2]], False}, rv && ! cp, {o[[2]] - o0[[2]], True}, True, None]];
(* the shifts m by which an edge {a, b} is a 2 pi i-translate of {a0, b0} or of its reversal {b0, a0} *)
copyShifts[{a_, b_}, {a0_, b0_}] := Join[If[a[[1]] === a0[[1]] && b[[1]] === b0[[1]] && a[[2]] - a0[[2]] === b[[2]] - b0[[2]], {a[[2]] - a0[[2]]}, {}],
   If[a[[1]] === b0[[1]] && b[[1]] === a0[[1]] && a[[2]] - b0[[2]] === b[[2]] - a0[[2]], {a[[2]] - b0[[2]]}, {}]];
liftPairQ[x_] := MatchQ[x, {_Integer, _Integer}];
(* RULE T, re-checked by own code from the ids and the replayed list cur (the list before the group) *)
ruleTWhy[e_, cur_, spec_] := Catch[Module[{ed, o, s, sh, rv, en, th2, t1, t2, k, nb = Length[cur], V, tri, rel, need},
    {ed, o, s, sh, rv, en, th2} = Lookup[e, {"edges", "obstacle", "side", "shift", "reversed", "ends", "thull"}, None]; {t1, t2} = Lookup[e, {"tlo", "thi"}, None];
    If[! AllTrue[{ed, o, s, sh, rv, en}, ListQ], Throw["fields", "rt"]];
    k = Length[ed]; If[k < 2 || ! AllTrue[{o, s, sh, rv, en}, Length[#] === k &], Throw["lengths", "rt"]];
    If[! (AllTrue[ed, IntegerQ] && AllTrue[Range[k - 1], ed[[#]] < ed[[# + 1]] &] && 1 <= ed[[1]] && ed[[k]] <= nb), Throw["edges", "rt"]];
    V = verts[spec, cur]; tri = Table[{V[[ed[[i]]]], V[[ed[[i]] + 1]], o[[i]]}, {i, k}];
    If[! AllTrue[Flatten[tri, 1], liftQ], Throw["lifts", "rt"]];
    If[! AllTrue[tri, DuplicateFreeQ], Throw["degenerate", "rt"]];
    If[Length[Union[Flatten[tri, 1][[All, 1]]]] < 3, Throw["twolabel", "rt"]];
    rel = Table[relOf[tri[[i]], tri[[1]]], {i, k}];
    If[MemberQ[rel, None], Throw["relation", "rt"]];
    If[rel[[All, 1]] =!= sh || rel[[All, 2]] =!= rv, Throw["recorded", "rt"]];
    If[! (sideQ[s[[1]]] && s === Table[If[rv[[i]], -s[[1]], s[[1]]], {i, k}]), Throw["sides", "rt"]];
    If[en =!= tri[[All, 1 ;; 2]], Throw["ends", "rt"]];
    If[! (ListQ[th2] && Length[th2] == 2 && AllTrue[Join[th2, {t1, t2}], exQ] && TrueQ[th2[[1]] <= t1 <= t2 <= th2[[2]]]), Throw["thull", "rt"]];
    need = Flatten[Table[Map[Function[m, With[{o2 = {tri[[1, 3, 1]], tri[[1, 3, 2]] + m}}, If[MemberQ[{V[[j]], V[[j + 1]]}, o2], Nothing, {j, o2}]]],
        If[liftPairQ[V[[j]]] && liftPairQ[V[[j + 1]]], copyShifts[{V[[j]], V[[j + 1]]}, tri[[1, 1 ;; 2]]], {}]], {j, 1, nb}], 1];
    If[Sort[need] =!= Sort[Transpose[{ed, o}]], Throw["complete", "rt"]];
    "ok"], "rt"];
(* a TWO-LABEL GROUP record (one edge), checked against the replayed list and the certified far switches *)
group2Why[e_, cur_, spec_, farSw_] := Catch[Module[{ed = e["edge"], o = e["obstacle"], nb = Length[cur], V, A, B, lg},
    If[ed > nb, Throw["lastedge", "g2"]];
    V = verts[spec, cur]; A = V[[ed]]; B = V[[ed + 1]];
    If[! AllTrue[Join[{A, B}, o], liftQ], Throw["lifts", "g2"]];
    If[! DuplicateFreeQ[o] || Intersection[o, {A, B}] =!= {}, Throw["degenerate", "g2"]];
    lg = Union[Join[{A, B}, o][[All, 1]]];
    If[Length[lg] =!= 2, Throw["labels", "g2"]];
    If[! AnyTrue[farSw, Sort[{#["from"], #["to"]}] === lg && meetQ[{#["tlo"], #["thi"]}, {e["tlo"], e["thi"]}] &], Throw["tie", "g2"]];
    "ok"], "g2"];
(* RA2-N1 for a SINGLE insert: (a) not a two-label group member presented alone at a far switch; (d) not a member of a rule-T group *)
presplitWhy[e_, cur_, spec_, farSw_] := Module[{ed = e["edge"], o = e["obstacle"], nb = Length[cur], V, endL, why = {}},
   V = verts[spec, cur]; endL = Map[First, Select[{V[[ed]], V[[ed + 1]]}, ListQ]];
   If[AnyTrue[farSw, SubsetQ[Sort[{#["from"], #["to"]}], Union[Append[endL, o[[1]]]]] && meetQ[{#["tlo"], #["thi"]}, {e["tlo"], e["thi"]}] &], AppendTo[why, "presplit-far"]];
   If[ed <= nb && liftPairQ[V[[ed]]] && liftPairQ[V[[ed + 1]]] && liftPairQ[o] &&
     AnyTrue[Complement[Range[nb], {ed}], Function[j, liftPairQ[V[[j]]] && liftPairQ[V[[j + 1]]] &&
        AnyTrue[copyShifts[{V[[j]], V[[j + 1]]}, {V[[ed]], V[[ed + 1]]}], Function[m, ! MemberQ[{V[[j]], V[[j + 1]]}, {o[[1]], o[[2]] + m}]]]]],
    AppendTo[why, "presplit-ruleT"]];
   why];
(* one string event applied to the replayed list l: {kind, new list, tags} or {"invalid", why} *)
stepEvent[l_, e_, spec_, farSw_] := Module[{ty = e["type"], nb = Length[l], o = Lookup[e, "obstacle", None], s = Lookup[e, "side", None], ed, b},
   Which[
    ty === "insert" && idQ[o],
     ed = Lookup[e, "edge", None];
     If[IntegerQ[ed] && 1 <= ed <= nb + 1 && sideQ[s], {"single", applyWalk[l, {{ed, {o, s}}}], presplitWhy[e, l, spec, farSw]}, {"invalid", "single insert"}],
    ty === "insert" && ListQ[o] && Length[o] >= 2 && AllTrue[o, idQ],
     ed = Lookup[e, "edge", None];
     If[IntegerQ[ed] && 1 <= ed <= nb + 1 && ListQ[s] && Length[s] === Length[o] && AllTrue[s, sideQ],
      {"group2", applyWalk[l, Table[{ed, {o[[i]], s[[i]]}}, {i, Length[o]}]], Map["group2:" <> # &, DeleteCases[{group2Why[e, l, spec, farSw]}, "ok"]]}, {"invalid", "two-label group"}],
    ty === "release",
     b = Lookup[e, "bend", None];
     If[IntegerQ[b] && 1 <= b <= nb && idQ[o] && sideQ[s] && l[[b]] === {o, s}, {"release", Delete[l, b], {}}, {"invalid", "release"}],
    ty === "translateGroup",
     ed = Lookup[e, "edges", None];
     If[ListQ[ed] && ListQ[o] && ListQ[s] && Length[ed] >= 2 && SameQ[Length[ed], Length[o], Length[s]] && AllTrue[ed, IntegerQ[#] && 1 <= # <= nb + 1 &] &&
       DuplicateFreeQ[ed] && AllTrue[o, idQ] && AllTrue[s, sideQ],
      {"ruleT", applyWalk[l, Table[{ed[[i]], {o[[i]], s[[i]]}}, {i, Length[ed]}]], Map["ruleT:" <> # &, DeleteCases[{ruleTWhy[e, l, spec]}, "ok"]]}, {"invalid", "rule-T group"}],
    True, {"invalid", "unknown string event"}]];
idsOfList[l_] := If[ListQ[l], Map[If[ListQ[#] && Length[#] == 2, #[[1]], "bad"] &, l], {"bad"}];
sidesOfList[l_] := If[ListQ[l], Map[If[ListQ[#] && Length[#] == 2, #[[2]], "bad"] &, l], {"bad"}];
obsIds[o_] := Which[MatchQ[o, {Except[_List], Except[_List]}], {o}, ListQ[o], o, True, {"bad"}];
nineIds[ll_] := If[ListQ[ll], Flatten[Map[idsOfList, ll], 1], {"bad"}]; nineSides[ll_] := If[ListQ[ll], Flatten[Map[sidesOfList, ll], 1], {"bad"}];
(* THE REPLAY of the whole chain *)
replayChain[jobsIn_, startL_, canonL_] := Module[{cur = startL, fails = {}, addF, farSw, listsAt = <||>, prevT = 1/10000, single = 0, rel = 0, sameArg = 0, nFar = 0,
    g2 = {}, rt = {}, allIds = {}, allSides = {}},
   addF[tag_, info_] := AppendTo[fails, {tag, info}];
   If[! (ListQ[startL] && Length[startL] === nL && AllTrue[startL, blistQ] && ListQ[canonL] && Length[canonL] === nL && AllTrue[canonL, blistQ]),
    Return[<|"fails" -> {{"startLists", "shape"}}, "counts" -> <||>, "listsAt" -> <||>, "end" -> None, "farSw" -> {}, "g2" -> {}, "rt" -> {}|>, Module]];
   listsAt[1/10000] = cur;
   farSw = Select[Flatten[Map[Function[j, If[AssociationQ[j] && ListQ[j["events"]], Select[j["events"], AssociationQ[#] && Lookup[#, "type", None] === "farSwitch" &], {}]], jobsIn]],
     IntegerQ[Lookup[#, "from", None]] && IntegerQ[Lookup[#, "to", None]] && exQ[Lookup[#, "tlo", None]] && exQ[Lookup[#, "thi", None]] &];
   farSw = Map[KeyTake[#, {"from", "to", "tlo", "thi"}] &, farSw];
   allIds = Join[nineIds[startL], nineIds[canonL]]; allSides = Join[nineSides[startL], nineSides[canonL]];
   Do[Module[{j = jobsIn[[jj]], T1, T2, evs, mode, okMode},
      If[! AssociationQ[j], addF["piece", jj],
       {T1, T2} = Lookup[j, {"T1", "T2"}, None]; mode = Lookup[j, "mode", None];
       If[! (exQ[T1] && exQ[T2] && T1 === prevT && TrueQ[T1 < T2]), addF["tiling", {jj, T1, T2}]];
       If[Lookup[j, "tReached", None] =!= T2, addF["tReached", jj]];
       If[Lookup[j, "status", None] =!= "CERTIFIED", addF["status", jj]];
       okMode = Which[TrueQ[T2 <= canonFrom], mode === "evolve", TrueQ[T1 >= canonFrom], mode === "fixed", True, False];
       If[! okMode, addF["mode", jj]];
       prevT = T2;
       If[Lookup[j, "startBends", None] =!= cur, addF["startList", T1]];
       allIds = Join[allIds, nineIds[Lookup[j, "startBends", None]], nineIds[Lookup[j, "endBends", None]]];
       allSides = Join[allSides, nineSides[Lookup[j, "startBends", None]], nineSides[Lookup[j, "endBends", None]]];
       evs = Lookup[j, "events", None];
       If[! (ListQ[evs] && AllTrue[evs, AssociationQ]), addF["events", jj]; evs = {}];
       Do[Module[{ty = Lookup[e, "type", None]},
          Which[! MemberQ[knownTypes, ty], addF["unknownType", {jj, ty}],
           ty === "sameArg", sameArg++,
           ty === "farSwitch", nFar++,
           True,
            If[! MemberQ[labs, Lookup[e, "string", None]], addF["stringName", {jj, Lookup[e, "string", None]}]];
            If[! (exQ[Lookup[e, "tlo", None]] && exQ[Lookup[e, "thi", None]] && TrueQ[T1 <= e["tlo"] <= e["thi"] <= T2]), addF["eventTime", {jj, Lookup[e, "string", None]}]];
            allIds = Join[allIds, idsOfList[Lookup[e, "bendsBefore", None]], obsIds[Lookup[e, "obstacle", None]],
              If[KeyExistsQ[e, "ends"], If[ListQ[e["ends"]], Flatten[e["ends"], 1], {"bad"}], {}]];
            allSides = Join[allSides, sidesOfList[Lookup[e, "bendsBefore", None]], Flatten[{Lookup[e, "side", "bad"]}]]]], {e, evs}];
       Do[Module[{lab = labs[[s]], es},
          es = SortBy[Select[evs, MemberQ[stringTypes, Lookup[#, "type", None]] && Lookup[#, "string", None] === lab && exQ[Lookup[#, "tlo", None]] && exQ[Lookup[#, "thi", None]] &],
            #["tlo"] &];
          If[! AllTrue[Range[Length[es] - 1], TrueQ[es[[#, "thi"]] < es[[# + 1, "tlo"]]] &], addF["disjoint", {T1, lab}]];
          If[mode === "fixed" && es =!= {}, addF["fixedEvent", {T1, lab}]];
          Do[Module[{res},
             If[Lookup[e, "bendsBefore", None] =!= cur[[s]], addF["bendsBefore", {lab, e["tlo"]}]];
             res = stepEvent[cur[[s]], e, specs[[s]], farSw];
             If[res[[1]] === "invalid", addF["invalidEvent", {lab, e["tlo"], res[[2]]}],
              Scan[addF[#, {lab, e["tlo"]}] &, res[[3]]];
              Switch[res[[1]], "single", single++, "release", rel++, "group2", AppendTo[g2, {lab, Length[e["obstacle"]], e["tlo"], e["thi"]}],
               "ruleT", AppendTo[rt, {lab, Length[e["edges"]], e["tlo"]}]];
              cur[[s]] = res[[2]]]], {e, es}]], {s, nL}];
       If[Lookup[j, "endBends", None] =!= cur, addF["endList", T2]];
       listsAt[T2] = cur;
       If[mode === "fixed" && ! (Lookup[j, "startBends", None] === canonL && Lookup[j, "endBends", None] === canonL), addF["fixedCanon", T1]];
       If[T2 === canonFrom && cur =!= canonL, addF["canonFrom", T2]]]], {jj, Length[jobsIn]}];
   If[prevT =!= 6, addF["tilingEnd", prevT]];
   If[! KeyExistsQ[listsAt, canonFrom], addF["canonFromMissing", canonFrom]];
   If[cur =!= canonL, addF["canonAt6", ""]];
   If[! (AllTrue[allIds, liftQ] && AllTrue[allSides, sideQ]), addF["lifts", {Count[allIds, x_ /; ! liftQ[x]], Count[allSides, x_ /; ! sideQ[x]]}]];
   <|"fails" -> fails, "counts" -> <|"single" -> single, "group2" -> Length[g2], "group2Obstacles" -> Total[g2[[All, 2]]], "release" -> rel, "ruleT" -> Length[rt],
      "ruleTMembers" -> Total[rt[[All, 2]]], "sameArg" -> sameArg, "farSwitch" -> nFar, "ids" -> Length[allIds]|>,
    "listsAt" -> listsAt, "end" -> cur, "farSw" -> farSw, "g2" -> g2, "rt" -> rt|>];
tagsOf[r_] := Union[r["fails"][[All, 1]]];
noTag[r_, tags_] := Intersection[tagsOf[r], tags] === {};
startLists = st["endBends"];
rp = replayChain[jobs, startLists, canon];
Print["  replay failure tags: ", tagsOf[rp], If[rp["fails"] =!= {}, "  first: " <> ifm[Take[rp["fails"], UpTo[6]]], ""]];
Print["  record counts: ", ifm[rp["counts"]]];
(* round 2: the predicates of the (2) checks as functions of the start lists, the jobs and a replay result (the same conditions; controls R2-C19 .. C35) *)
startPieceOKf[sl_, js_, s_] := sl === Table[{}, {nL}] && js[[1, "startBends"]] === sl && js[[1, "T1"]] === s["tEnd"];
tilingP[r_] := noTag[r, {"piece", "tiling", "tilingEnd", "tReached", "status", "mode"}];
eventsP[r_] := noTag[r, {"events", "unknownType", "stringName", "eventTime", "disjoint", "invalidEvent", "fixedEvent"}];
g2P[r_] := Length[r["g2"]] == 8 && noTag[r, Map["group2:" <> # &, {"lastedge", "lifts", "degenerate", "labels", "tie"}]] &&
   Sort[r["g2"][[All, 1]]] === Sort[{"2", "2'", "3", "3'", "4", "4'", "5", "6"}];
chk["(2) the start piece ends with the straight strings at t = 1/10000 (its nine end lists empty), and the first piece starts there",
  startPieceOKf[startLists, jobs, st]];
chk["(2) the 24 pieces tile [1/10000, 6] exactly (T1 = the previous T2), tReached = T2, status CERTIFIED, mode evolve up to canonFrom = 3/2 and fixed from it",
  tilingP[rp]];
chk["(2) every event record is of a known type, every string event names one of the nine strings, lies inside its piece, applies to the replayed list, and the events of each string are pairwise disjoint in time",
  eventsP[rp]];
chk["(2) THE REPLAY: the replayed lists equal every piece's start list, every event's bendsBefore and every piece's end list (24 pieces, nine strings)", noTag[rp, listTags]];
chk["(2) RA2-N1: integer lifts and integer sides +-1 in every list read (start lists, canonical lists, every piece's start and end lists, every bendsBefore, obstacle and edge end)",
  noTag[rp, {"lifts"}], ToString[rp["counts"]["ids"]] <> " ids"];
farRec = rp["farSw"];
farAsm = If[ListQ[asm["farSwitch"]], Map[KeyTake[#, {"from", "to", "tlo", "thi"}] &, asm["farSwitch"]], None];
farOK[fr_, fa_] := ListQ[fr] && Length[fr] == 1 && fr[[1, "from"]] === 1 && fr[[1, "to"]] === 2 && TrueQ[588/1000 <= fr[[1, "tlo"]] <= fr[[1, "thi"]] <= 589/1000] &&
   TrueQ[1/2 <= fr[[1, "tlo"]] && fr[[1, "thi"]] <= 1] && fa === fr;
chk["(2) exactly one far-end switch, from label 1 to label 2, its enclosure inside [588/1000, 589/1000] and in the piece [1/2, 1]; the assembly records the same",
  farOK[farRec, farAsm], If[farRec =!= {}, ifm[N[{farRec[[1, "tlo"]], farRec[[1, "thi"]]}, 16]], "none"]];
chk["(2) the 8 two-label group records: edge ends and obstacles of exactly the far switch's two labels {1, 2}, enclosures meeting the switch's, obstacles distinct and no end of the edge, never the last edge (RA2-M2: tied to the far switch 1 -> 2; complete only through the full chain, below)",
  g2P[rp], ifm[rp["g2"][[All, 1 ;; 2]]]];
chk["(2) the 16 rule-T groups re-checked by own code: ascending edges, none the last; integer lifts; no degenerate triple; >= 3 labels; shifted copies of member 1 or of its reversal with the recorded shift and flag; sides; ends; thull; COMPLETE",
  Length[rp["rt"]] == 16 && Select[tagsOf[rp], StringStartsQ[#, "ruleT:"] &] === {}, ifm[rp["rt"][[All, 1 ;; 2]]]];
chk["(2) RA2-N1: no group presented pre-split: no single insert of a far switch's two labels meets its enclosure, no single insert has a 2 pi i-translated copy of its edge in its list (a rule-T member)",
  noTag[rp, {"presplit-far", "presplit-ruleT"}]];
countsExp = <|"single" -> 38, "group2" -> 8, "group2Obstacles" -> 88, "release" -> 5, "ruleT" -> 16, "ruleTMembers" -> 108, "sameArg" -> 67, "farSwitch" -> 1|>;
invP[r_] := KeyTake[r["counts"], Keys[countsExp]] === countsExp && Sort[r["g2"][[All, 2]]] === {10, 10, 10, 10, 12, 12, 12, 12} &&
   Sort[r["rt"][[All, 2]]] === Join[ConstantArray[6, 8], ConstantArray[7, 4], ConstantArray[8, 4]];   (* round 2: as a function (controls R2-C32 .. C35) *)
chk["(2) the record inventory (pinned, assemble.log:318, 326): 46 inserts = 38 single + 8 two-label group records (88 obstacles), 5 releases, 16 rule-T groups (108 members), 67 same-argument events, 1 far switch",
  invP[rp]];
chk["(2) the lists are the canonical lists of the defdata at canonFrom = 3/2 and stay so to t = 6: the 18 fixed pieces carry no string event and start and end with them",
  noTag[rp, {"canonFrom", "canonFromMissing", "fixedCanon", "canonAt6", "fixedEvent"}] && rp["listsAt"][3/2] === canon && rp["end"] === canon];
chk["(2) the whole chain: no failure of any kind (so every two-label group is used only inside the full certified chain, anchored at the start and at canonFrom)", rp["fails"] === {}];
bendsAtOKf[ba_, la_] := ListQ[ba] && Length[ba] == 24 && AllTrue[ba, MatchQ[#, {_, _}] && KeyExistsQ[la, #[[1]]] && la[#[[1]]] === #[[2]] &];
chk["(2) consistency: the assembly's bendsAt (the lists at its 24 boundaries) equal the replayed lists there", bendsAtOKf[asm["bendsAt"], rp["listsAt"]]];
allowedF = {"type", "string", "edge", "edges", "bend", "obstacle", "side", "shift", "reversed", "bendsBefore", "tlo", "thi", "ends", "thull"};
seJobs = Sort[Map[KeyTake[#, allowedF] &, Select[Flatten[Map[#["events"] &, jobs]], MemberQ[stringTypes, Lookup[#, "type", None]] &]]];
seOf[l_] := If[ListQ[l] && AllTrue[l, AssociationQ], Sort[Map[KeyTake[#, allowedF] &, l]], None];
chk["(2) consistency: the assembly's string-event records equal the job files' (the checked fields only)", seOf[asm["strings"]] === seJobs, ToString[Length[seJobs]] <> " records"];
gate["(2)"];

(* ============================================================ (3) ============================================================ *)
section["(3) R (EXACT) from the certified kStart, the labels and op's orbifold table"];
qq = Global`qQ;
chosen = {0, 8, 10, 17, 18, 26, 35, 49, 51};
dimOf = <|"1" -> 1, "2" -> 2, "2'" -> 2, "3" -> 3, "3'" -> 3, "4" -> 4, "4'" -> 4, "5" -> 5, "6" -> 6|>;
clusterPlus = {"1", "3", "3'", "4'", "5"}; clusterMinus = {"2", "2'", "4", "6"};
(* round 2: the (3) predicates as functions (the same conditions; controls R2-C36 .. C44) *)
chosenOKf[o_, rb_] := o["chosen"] === chosen && Lookup[rb, "chosen", None] === chosen && o["columns"] === labs;
chk["(3) op's rows are Part B's chosen rays {0, 8, 10, 17, 18, 26, 35, 49, 51} in order and op's columns the nine labels",
  chosenOKf[opD, raysB]];
pts = opD["points"];
ptsOKf[pp_] := ListQ[pp] && Length[pp] == 60 && AllTrue[pp, AssociationQ] && Sort[pp[[All, "k"]]] === Range[0, 59] &&
   AllTrue[pp, Function[p, p["L0"] === 2 (-1)^p["k"] && ListQ[p["walls"]] && AllTrue[p["walls"], AssociationQ] &&
      Sort[p["walls"][[All, "label"]]] === Sort[If[EvenQ[p["k"]], clusterPlus, clusterMinus]] &&
      AllTrue[p["walls"], IntegerQ[#["bv"]] && #["bv"] =!= 0 && Abs[#["bv"]] === dimOf[#["label"]] &]]];
ptsOK = ptsOKf[pts];
chk["(3) op's table: 60 line points k = 0..59 over Lambda0 = 2 (-1)^k; at each the wall labels are the cluster's (1, 3, 3', 4', 5 over +2; 2, 2', 4, 6 over -2), pairwise distinct, with |<beta, v>| = dim b", ptsOK];
If[! ptsOK, Print["  STOP -- op's points are not as expected"]; endRun["S0"]];
ptOf = Association[Map[#["k"] -> # &, pts]];
rayRecs = If[ListQ[opD["rays"]], Flatten[opD["rays"], 1], {}];
(* m_beta: in {-1, 0, 1} for m != 0; at m = 0 zero on every wall but the label-1 wall, where m_beta = 2 sign<beta, v> (so m_beta sign<beta, v> = 2) *)
mbOK[r_] := If[r["m"] === 0,
   AllTrue[Range[Length[r["mb"]]], If[r["labels"][[#]] === "1", r["mb"][[#]] === 2 Sign[ptOf[r["k"]]["walls"][[#, "bv"]]], r["mb"][[#]] === 0] &],
   SubsetQ[{-1, 0, 1}, Union[r["mb"]]]];
raysOKf[rr_] := Length[rr] == 270 && AllTrue[rr, AssociationQ[#] && IntegerQ[#["m"]] && IntegerQ[#["k"]] && KeyExistsQ[ptOf, #["k"]] &] &&
   AllTrue[chosen, Function[m, Sort[Select[rr, #["m"] === m &][[All, "k"]]] === Select[Range[0, 59], EvenQ[# - m] &]]] &&
   AllTrue[rr, Function[r, r["L0"] === 2 (-1)^r["m"] && r["labels"] === ptOf[r["k"]]["walls"][[All, "label"]] && ListQ[r["mb"]] &&
      Length[r["mb"]] === Length[r["labels"]] && AllTrue[r["mb"], IntegerQ] && mbOK[r]]];
raysOK = raysOKf[rayRecs];
opTable = If[raysOK, Map[Function[r, <|"m" -> r["m"], "k" -> r["k"], "mb" -> r["mb"], "bv" -> ptOf[r["k"]]["walls"][[All, "bv"]], "wl" -> ptOf[r["k"]]["walls"][[All, "label"]]|>], rayRecs], {}];
sumRuleOK[tab_] := tab =!= {} && AllTrue[tab, Total[#["mb"] #["bv"]] === 2 &];
chk["(3) op's rays: 270 records = the 9 rays at the 30 line points of the parity of m, over (-1)^m 2; each ray's labels are its point's walls; m_beta in {-1, 0, 1} for m != 0; at m = 0 zero but on the label-1 wall, where m_beta = 2 sign<beta, v> (values {-2, 0, 2}); the sum rule sum m_beta <beta, v> = 2 at every record",
  raysOK && sumRuleOK[opTable]];
If[! raysOK, Print["  STOP -- op's rays are not as expected"]; endRun["S0"]];
rowOf[r_, kSt_] := Table[Sum[If[r["wl"][[i]] === b, r["mb"][[i]] Sign[r["bv"][[i]]] qq^(r["m"] - kSt[b]), 0], {i, Length[r["wl"]]}], {b, labs}];
Rfrom[tab_, kSt_] := Table[Module[{rows = Union[Map[Expand[rowOf[#, kSt]] &, Select[tab, #["m"] === m &]]]}, If[Length[rows] === 1, First[rows], $Failed]], {m, chosen}];
Rsame[a_, b_] := FreeQ[a, $Failed] && Dimensions[a] === {9, 9} && Expand[a - b] === ConstantArray[0, {9, 9}];
Rcert = Rfrom[opTable, kStart];
chk["(3) R[(m), b] = sum of m_beta sign<beta, v> q^(m - kStart(b)) over the walls of label b: the SAME row at all 30 line points of each ray (choice independence)", FreeQ[Rcert, $Failed]];
Print["  R (qQ = q = e^{i pi h}; rows m = ", chosen, ", columns ", labs, "):"]; Do[Print["    m = ", chosen[[i]], ":  ", ifm[Rcert[[i]]]], {i, Length[Rcert]}];
opR = opD["R"];
chk["(3) R from the certified height indices EQUALS op's R(q) in all 81 entries", Rsame[Rcert, opR]];
detR = If[FreeQ[Rcert, $Failed], Expand[Det[Rcert]], $Failed];
chk["(3) det R = -4 q^210 exactly (op's record: the same)", detR =!= $Failed && Expand[detR + 4 qq^210] === 0 && Expand[opD["detR"] + 4 qq^210] === 0, ifm[detR]];
m0RowOKf[rr_] := FreeQ[rr, $Failed] && rr[[1]] === {2, 0, 0, 0, 0, 0, 0, 0, 0};
chk["(3) the m = 0 row is (2, 0, ..., 0): Pi_0 = 2 T_1 (|m_beta| = 2 at m = 0)", m0RowOKf[Rcert]];
classPair[f_] := StringCases[f, "e8thim-class-" ~~ l : (DigitCharacter ~~ Repeated["p", {0, 1}]) ~~ "-L" ~~ m : (DigitCharacter ..) ~~ ".m" :> {FromDigits[m], StringReplace[l, "p" -> "'"]}];
supp = If[FreeQ[Rcert, $Failed], Sort[Map[{chosen[[#[[1]]]], labs[[#[[2]]]]} &, Position[Rcert, x_ /; x =!= 0, {2}, Heads -> False]]], {}];
classSuppOf[dc_] := Sort[Flatten[Map[classPair[#[[1]]] &, dc], 1]];
classSupp = classSuppOf[defClasses];
suppOKf[s_, cs_] := Length[s] == 17 && s === cs;
chk["(3) the support of R (17 nonzero entries) is the set of the 17 (m, label) classes of the defdata's class files", suppOKf[supp, classSupp], ifm[supp]];
orbStatus = "mode oponly: no orb output; R compared with op's table only";
intMat[x_] := MatchQ[x, {Repeated[{Repeated[_Integer, {9}]}, {9}]}];
orbRecOf[o_] := If[AssociationQ[o] && intMat[o["Rcoef"]] && intMat[o["Rpow"]], o["Rcoef"] qq^o["Rpow"], None];
ok1f[o_] := AssociationQ[o] && AssociationQ[o["verdict"]] && o["verdict"]["result"] === "ALL CHECKS PASSED" && o["chosen"] === chosen && o["columns"] === labs &&
   orbRecOf[o] =!= None && Rsame[Rcert, orbRecOf[o]] && o["detR"] === {-4, 210};
orbTabOf[o_] := Module[{orbRecs = If[AssociationQ[o] && ListQ[o["rays"]], Flatten[o["rays"], 1], {}]},
   If[orbRecs =!= {} && AllTrue[orbRecs, AssociationQ[#] && IntegerQ[#["m"]] && IntegerQ[#["k"]] && ListQ[#["mb"]] && ListQ[#["bv"]] && ListQ[#["labels"]] &&
        SameQ[Length[#["mb"]], Length[#["bv"]], Length[#["labels"]]] && AllTrue[#["mb"], IntegerQ] && AllTrue[#["bv"], IntegerQ] &],
    Map[<|"m" -> #["m"], "k" -> #["k"], "mb" -> #["mb"], "bv" -> #["bv"], "wl" -> #["labels"]|> &, orbRecs], {}]];
ok2f[oTab_] := Length[oTab] == 270 && AllTrue[chosen, Function[m, Sort[Select[oTab, #["m"] === m &][[All, "k"]]] === Select[Range[0, 59], EvenQ[# - m] &]]] &&
   Rsame[Rfrom[oTab, kStart], Rcert];
If[useOrb,
  Module[{ok1, ok2, oTab},
   ok1 = ok1f[orbD];
   chk["(3) orb (" <> orbName <> ", verdict ALL CHECKS PASSED): its rows, columns and recorded R = Rcoef q^Rpow EQUAL the R computed here; its det record {-4, 210}", ok1];
   oTab = orbTabOf[orbD];
   ok2 = ok2f[oTab];
   chk["(3) R from ORB's independently rebuilt table (its 270 ray records: m_beta, <beta, v>, labels at the 30 line points of each parity) and the CERTIFIED kStart: the same row at every line point, EQUAL to the R computed here (= op's R)", ok2,
    ToString[Length[oTab]] <> " orb ray records"];
   orbStatus = "compared with orb's output " <> orbName <> " (sha256 " <> ToLowerCase[orbShaArg] <> "): recorded R " <> If[TrueQ[ok1], "equal", "NOT equal"] <>
     "; R from orb's table with the certified kStart " <> If[TrueQ[ok2], "equal", "NOT equal"]]];
Print["  orb: ", orbStatus];
gate["(3)"];

(* ============================================================ controls ============================================================ *)
section["CONTROLS (each must be detected)"];
evPos[jj_, pred_] := Select[Range[Length[jobs[[jj, "events"]]]], pred[jobs[[jj, "events", #]]] &];
isSingle[e_] := Lookup[e, "type", None] === "insert" && idQ[Lookup[e, "obstacle", None]];
isG2[e_] := Lookup[e, "type", None] === "insert" && ListQ[Lookup[e, "obstacle", None]] && Length[e["obstacle"]] >= 2 && AllTrue[e["obstacle"], idQ];
isRT[e_] := Lookup[e, "type", None] === "translateGroup";
(* C1, C2 *)
Module[{p = First[evPos[1, isSingle]], js = jobs, r},
  js[[1, "events", p, "side"]] = -js[[1, "events", p, "side"]]; r = replayChain[js, startLists, canon];
  ctrl["a side flipped in one single-insert record of the piece [1/10000, 1/10] (string " <> jobs[[1, "events", p, "string"]] <> "): the replay refuses it",
   ! noTag[r, listTags], ifm[tagsOf[r]]];
  js = jobs; js[[1, "events"]] = Delete[js[[1, "events"]], p]; r = replayChain[js, startLists, canon];
  ctrl["one insert record removed (the same record): the replay refuses it", ! noTag[r, listTags], ifm[tagsOf[r]]]];
(* C3a, C3b: a two-label group member removed, every later list of the string (and every later index) adjusted up to piece jmax *)
forgeDrop[jobsIn_, s_, jg_, pg_, mIdx_, jmax_] := Catch[Module[{js = jobsIn, lab = labs[[s]], g, ed, n, Lt, ps, spec = specs[[s]]},
    g = js[[jg, "events", pg]]; ed = g["edge"]; n = Length[g["obstacle"]];
    If[! (1 <= mIdx <= n), Throw[$Failed, "fd"]];
    Lt = applyWalk[g["bendsBefore"], Table[{ed, {g["obstacle"][[i]], g["side"][[i]]}}, {i, n}]]; ps = ed + mIdx - 1;
    js[[jg, "events", pg]] = Join[g, <|"obstacle" -> Delete[g["obstacle"], mIdx], "side" -> Delete[g["side"], mIdx]|>];
    Do[Module[{evs = js[[jj, "events"]], idx},
       If[jj > jg, js[[jj, "startBends", s]] = Delete[Lt, ps]];
       idx = SortBy[Select[Range[Length[evs]], MemberQ[stringTypes, Lookup[evs[[#]], "type", None]] && Lookup[evs[[#]], "string", None] === lab && (jj > jg || TrueQ[evs[[#, "tlo"]] > g["tlo"]]) &],
         evs[[#, "tlo"]] &];
       Do[Module[{e = evs[[p]], ty, Lb = Lt, F, VF, new},
          ty = e["type"]; F = Delete[Lb, ps]; VF = verts[spec, F];
          Which[
           ty === "insert" && idQ[e["obstacle"]],
            Lt = applyWalk[Lb, {{e["edge"], {e["obstacle"], e["side"]}}}]; new = <|"edge" -> If[e["edge"] > ps, e["edge"] - 1, e["edge"]]|>; ps = If[e["edge"] <= ps, ps + 1, ps],
           ty === "insert",
            Lt = applyWalk[Lb, Table[{e["edge"], {e["obstacle"][[i]], e["side"][[i]]}}, {i, Length[e["obstacle"]]}]];
            new = <|"edge" -> If[e["edge"] > ps, e["edge"] - 1, e["edge"]]|>; ps = If[e["edge"] <= ps, ps + Length[e["obstacle"]], ps],
           ty === "release",
            If[e["bend"] === ps, Throw[$Failed, "fd"]];
            Lt = Delete[Lb, e["bend"]]; new = <|"bend" -> If[e["bend"] > ps, e["bend"] - 1, e["bend"]]|>; ps = If[e["bend"] < ps, ps - 1, ps],
           True,
            Lt = applyWalk[Lb, Table[{e["edges"][[i]], {e["obstacle"][[i]], e["side"][[i]]}}, {i, Length[e["edges"]]}]];
            new = <|"edges" -> Map[If[# > ps, # - 1, #] &, e["edges"]]|>; new["ends"] = Map[{VF[[#]], VF[[# + 1]]} &, new["edges"]];
            ps = ps + Count[e["edges"], x_ /; x <= ps]];
          evs[[p]] = Join[e, new, <|"bendsBefore" -> F|>]], {p, idx}];
       js[[jj, "events"]] = evs; js[[jj, "endBends", s]] = Delete[Lt, ps]], {jj, jg, jmax}];
    js], "fd"];
Module[{s = 2, jg = 4, pg, js, r},
  pg = First[evPos[jg, isG2[#] && #["string"] === labs[[s]] &]];
  js = forgeDrop[jobs, s, jg, pg, 12, jg]; r = If[ListQ[js], replayChain[js, startLists, canon], <|"fails" -> {}|>];
  ctrl["a two-label group member removed (string 2, its 12th obstacle at the far switch), every later list and index of the string in its piece [1/2, 1] adjusted: refused inside the full chain (required: the next piece's start list at t = 1 differs)",
   ListQ[js] && MemberQ[r["fails"], {"startList", 1}], ifm[tagsOf[r]]];
  js = forgeDrop[jobs, s, jg, pg, 12, 6]; r = If[ListQ[js], replayChain[js, startLists, canon], <|"fails" -> {}|>];
  ctrl["the same, every later list adjusted through canonFrom = 3/2: refused by the canonical lists at canonFrom", ListQ[js] && MemberQ[tagsOf[r], "canonFrom"], ifm[tagsOf[r]]]];
(* C4: sigma swapped *)
Module[{sg = st["sigma"], ks},
  sg[[{1, 2}]] = sg[[{2, 1}]]; ks = kStartOf[sg];
  ctrl["the sigma of labels 1 and 2 exchanged: some kStart differs from k0 and R differs from op's R", sg =!= st["sigma"] && ks =!= k0exp && ! Rsame[Rfrom[opTable, AssociationThread[labs -> ks]], opR],
   ifm[ks]]];
(* C5: canonical lists of strings 1 and 2 swapped *)
Module[{c2 = canon, r},
  c2[[{1, 2}]] = c2[[{2, 1}]]; r = replayChain[jobs, startLists, c2];
  ctrl["the canonical lists of strings 1 and 2 exchanged (they differ: " <> ToString[Length[canon[[1]]]] <> " and " <> ToString[Length[canon[[2]]]] <> " bends): the lists at canonFrom are refused",
   canon[[1]] =!= canon[[2]] && MemberQ[tagsOf[r], "canonFrom"], ifm[tagsOf[r]]]];
(* C6: m_beta negated *)
ctrl["op's table with every m_beta negated (the omega^+ data): R differs from op's R (and the sum rule fails)",
  ! Rsame[Rfrom[Map[Append[#, "mb" -> -#["mb"]] &, opTable], kStart], opR] && ! sumRuleOK[Map[Append[#, "mb" -> -#["mb"]] &, opTable]]];
(* C7: a non-integer lift *)
liftForge[jobsIn_, s_, id_, newId_, t1_, t2_] := Module[{js = jobsIn, lab = labs[[s]], rep},
   rep[l_] := Map[If[#[[1]] === id, {newId, #[[2]]}, #] &, l];
   Do[Do[With[{e = js[[jj, "events", p]]},
       If[Lookup[e, "string", None] === lab && TrueQ[t1 <= e["tlo"] <= t2] && MemberQ[{"insert", "release"}, e["type"]],
        js[[jj, "events", p]] = Join[e, <|"bendsBefore" -> rep[e["bendsBefore"]], "obstacle" -> If[e["obstacle"] === id, newId, e["obstacle"]]|>]]], {p, Length[js[[jj, "events"]]]}];
     If[TrueQ[t1 < js[[jj, "T1"]] < t2], js[[jj, "startBends", s]] = rep[js[[jj, "startBends", s]]]];
     If[TrueQ[t1 < js[[jj, "T2"]] < t2], js[[jj, "endBends", s]] = rep[js[[jj, "endBends", s]]]], {jj, Length[js]}];
   js];
Module[{s = 3, pi, pr, t1, t2, js, r},
  pi = SelectFirst[evPos[1, isSingle[#] && #["string"] === "2'" && #["obstacle"] === {2, 0} &], IntegerQ, None];
  pr = SelectFirst[evPos[2, Lookup[#, "type", None] === "release" && #["string"] === "2'" && #["obstacle"] === {2, 0} &], IntegerQ, None];
  If[IntegerQ[pi] && IntegerQ[pr],
   t1 = jobs[[1, "events", pi, "tlo"]]; t2 = jobs[[2, "events", pr, "thi"]]; js = liftForge[jobs, s, {2, 0}, {2, 0.}, t1, t2]; r = replayChain[js, startLists, canon];
   ctrl["a non-integer lift: string 2' {2, 0} -> {2, 0.} in its insert, every list up to its release and the release (consistent): the replay comparisons accept it, the integer-lift check alone refuses it",
    tagsOf[r] === {"lifts"}, ifm[tagsOf[r]]],
   ctrl["a non-integer lift (the 2' insert and release of {2, 0} were not found: control not constructed)", False]]];
(* C8, C9: RA2-N1 groups pre-split into single inserts, consistent lists, disjoint sub-enclosures *)
Module[{jg = 4, pg, g, n, js, r, singles, w},
  pg = First[evPos[jg, isG2[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; n = Length[g["obstacle"]]; w = g["thi"] - g["tlo"];
  singles = Table[<|"type" -> "insert", "string" -> g["string"], "edge" -> g["edge"] + i - 1, "obstacle" -> g["obstacle"][[i]], "side" -> g["side"][[i]],
     "bendsBefore" -> applyWalk[g["bendsBefore"], Table[{g["edge"], {g["obstacle"][[q]], g["side"][[q]]}}, {q, i - 1}]],
     "tlo" -> g["tlo"] + (i - 1) w/n, "thi" -> g["tlo"] + (2 i - 1) w/(2 n)|>, {i, n}];
  js = jobs; js[[jg, "events"]] = Join[Take[js[[jg, "events"]], pg - 1], singles, Drop[js[[jg, "events"]], pg]]; r = replayChain[js, startLists, canon];
  ctrl["RA2-N1: string 2's two-label group pre-split into its 12 single inserts (consistent lists, disjoint sub-enclosures): the list replay accepts it, the pre-split rule refuses it",
   noTag[r, listTags] && MemberQ[tagsOf[r], "presplit-far"], ifm[tagsOf[r]] <> ", inserts " <> ToString[r["counts"]["single"]] <> " single"]];
Module[{jg = 4, pg, g, n, js, r, singles, w, ed},
  pg = First[evPos[jg, isRT[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; ed = g["edges"]; n = Length[ed]; w = g["thi"] - g["tlo"];
  singles = Table[<|"type" -> "insert", "string" -> g["string"], "edge" -> ed[[i]] + i - 1, "obstacle" -> g["obstacle"][[i]], "side" -> g["side"][[i]],
     "bendsBefore" -> applyWalk[g["bendsBefore"], Table[{ed[[q]], {g["obstacle"][[q]], g["side"][[q]]}}, {q, i - 1}]],
     "tlo" -> g["tlo"] + (i - 1) w/n, "thi" -> g["tlo"] + (2 i - 1) w/(2 n)|>, {i, n}];
  js = jobs; js[[jg, "events"]] = Join[Take[js[[jg, "events"]], pg - 1], singles, Drop[js[[jg, "events"]], pg]]; r = replayChain[js, startLists, canon];
  ctrl["RA2-N1: string 2's rule-T group at t = 0.9677 pre-split into its 8 single inserts (consistent lists, disjoint sub-enclosures): the list replay accepts it, the translate rule refuses it",
   noTag[r, listTags] && MemberQ[tagsOf[r], "presplit-ruleT"], ifm[tagsOf[r]]]];
(* C10, C11: the reader *)
Module[{txt = readText[opFile], alt},
  alt = StringReplace[txt, "qQ^8" -> "qX^8", 1];
  ctrl["op's text with one qQ renamed to another Global symbol (qX): the reader extended by exactly Global`qQ refuses it",
   alt =!= txt && Block[{safeFull = Append[safeFull, "Global`qQ"]}, safeParse[alt]] === $Failed]];
ctrl["a job-result text carrying code (an assignment before the data of ev-00): the reader refuses it", safeParse["zzInjected = 0; " <> FromCharacterCode[ev00Bytes]] === $Failed];
(* C12 - C14, C19, C20: the integrity predicates *)
Module[{b = ev00Bytes, p, pairs},
  p = First[FirstPosition[b, x_ /; 48 <= x <= 57, {1}, {1}]]; b[[p]] = 48 + Mod[b[[p]] - 48 + 1, 10];
  pairs = ReplacePart[jobPairs, {1, 2} -> shaBytes[b]];
  ctrl["one byte of ev-00/result.m changed (a digit): its sha256 differs from the assembly's record and the input check refuses it", ! inputsOK[asm, shStart, shTheory, pairs]]];
ctrl["a VERDICT naming another anchor: refused", ! verdictOK[StringReplace[vText, anchor -> StringJoin[ConstantArray["0", 64]]]]];
ctrl["an assembly with partial -> True: refused", ! assemblyOK[Join[asm, <|"partial" -> True|>]]];
(* C15, C16: rule T *)
Module[{jg = 4, pg, g, l, k, keep},
  pg = First[evPos[jg, isRT[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; l = g["bendsBefore"]; k = Length[g["edges"]];
  ctrl["a rule-T group (string 2, t = 0.9677) with member 2's recorded shift + 1: refused by the own re-check (recorded)",
   ruleTWhy[g, l, specs[[2]]] === "ok" && ruleTWhy[Join[g, <|"shift" -> MapAt[# + 1 &, g["shift"], 2]|>], l, specs[[2]]] === "recorded"];
  keep = Range[k - 1];
  ctrl["the same group with its last member removed and edges, obstacles, sides, shifts, flags, ends recomputed: refused as INCOMPLETE",
   ruleTWhy[Join[g, <|"edges" -> g["edges"][[keep]], "obstacle" -> g["obstacle"][[keep]], "side" -> g["side"][[keep]], "shift" -> g["shift"][[keep]],
       "reversed" -> g["reversed"][[keep]], "ends" -> g["ends"][[keep]]|>], l, specs[[2]]] === "complete"]];
(* C17, C18: two-label groups *)
Module[{jg = 4, pg, g, l, fs = rp["farSw"]},
  pg = First[evPos[jg, isG2[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; l = g["bendsBefore"];
  ctrl["a two-label group (string 2) moved off the far switch (enclosure after the switch's): refused (tie)",
   group2Why[g, l, specs[[2]], fs] === "ok" && group2Why[Join[g, <|"tlo" -> fs[[1, "thi"]] + 1/10^6, "thi" -> fs[[1, "thi"]] + 2/10^6|>], l, specs[[2]], fs] === "tie"];
  ctrl["the same group with an obstacle of a third label (4:100) appended: refused (labels)",
   group2Why[Join[g, <|"obstacle" -> Append[g["obstacle"], {4, 100}], "side" -> Append[g["side"], 1]|>], l, specs[[2]], fs] === "labels"]];
ctrl["the job listing with an extra directory zz+x (RA2-M1): refused", ! listingOK[Append[entries, "zz+x"], Append[dirsIn, "zz+x"], Append[contents, "zz+x" -> {"result.m"}]]];
ctrl["the defdata's class list with one hash changed: refused", ! classesOK[ReplacePart[defClasses, {1, 2} -> StringJoin[ConstantArray["0", 64]]], invPairs, actPairs]];
(* C21 *)
ctrl["op's table with the labels 3 and 3' exchanged: R differs from op's R",
  ! Rsame[Rfrom[Map[Append[#, "wl" -> Replace[#["wl"], {"3" -> "3'", "3'" -> "3"}, {1}]] &, opTable], kStart], opR]];
(* further controls: each remaining predicate of a check, on altered data (each must refuse) *)
ctrl["the anchored list with another hash for the defdata: refused", ! anchoredOK[Append[codeSums, "./work/route2e8/cert8/tracker/data/e8-defdata.m" -> StringJoin[ConstantArray["0", 64]]], asm]];
ctrl["tasks.tsv with the T2 of task ev-00 changed to 1/20: refused", ! tasksOK[ReplacePart[tsvRows, {1, 4} -> "1/20"], jobs]];
ctrl["the defdata with string 1 at level 1 (k0 0 -> 1; asm-rev P4): refused", Module[{d2 = defd}, d2[["strings", 1, "k0"]] = 1; ! defOKf[d2]]];
ctrl["a start piece ending at 1/20000 (R = 1/10000): refused", ! startOKf[Join[st, <|"R" -> 1/10000, "tEnd" -> 1/20000|>]]];
ctrl["the start theory bound to another start file: refused", ! theoryOKf[Join[th, <|"startSha" -> StringJoin[ConstantArray["0", 64]]|>], shStart]];
ctrl["the assembly's pieces with the mode of [3/2, 7/4] changed to evolve: refused", Module[{a2 = asm}, a2[["pieces", 8, 3]] = "evolve"; a2[["pieces", 8]] === {3/2, 7/4, "evolve"} && ! piecesOK[a2, jobs]]];
ctrl["the far switch with its two labels exchanged (2 -> 1): refused", ! farOK[{Join[farRec[[1]], <|"from" -> 2, "to" -> 1|>]}, farAsm]];
Module[{ba = asm["bendsAt"], i, s},
  i = SelectFirst[Range[Length[ba]], AnyTrue[ba[[#, 2]], # =!= {} &] &, None];
  If[IntegerQ[i], s = SelectFirst[Range[nL], ba[[i, 2, #]] =!= {} &]; ba[[i, 2, s, 1, 2]] = -ba[[i, 2, s, 1, 2]]];
  ctrl["the assembly's bendsAt with the side of one bend flipped (boundary " <> If[IntegerQ[i], ifm[ba[[i, 1]]], "?"] <> "): refused", IntegerQ[i] && ! bendsAtOKf[ba, rp["listsAt"]]]];
Module[{sa = asm["strings"], p},
  p = SelectFirst[Range[Length[sa]], sideQ[Lookup[sa[[#]], "side", None]] &, None];
  If[IntegerQ[p], sa[[p, "side"]] = -sa[[p, "side"]]];
  ctrl["the assembly's string-event records with one side flipped: refused", IntegerQ[p] && seOf[sa] =!= seJobs]];
ctrl["R with the m = 0 entry 2 -> 1: det R is no longer -4 q^210 (and R differs from op's R)",
  Module[{r2 = ReplacePart[Rcert, {1, 1} -> 1]}, Expand[Det[r2] + 4 qq^210] =!= 0 && ! Rsame[r2, opR]]];
ctrl["op's table with m_beta negated at ONE line point of the ray m = 8: the row is no longer the same at all 30 line points (choice independence refuses it)",
  Module[{t2 = opTable, p = First[FirstPosition[opTable, r_ /; r["m"] === 8, {0}, {1}, Heads -> False]]},
   t2[[p, "mb"]] = -t2[[p, "mb"]]; p > 0 && ! FreeQ[Rfrom[t2, kStart], $Failed]]];

(* ======================= ROUND 2 CONTROLS: a negative control for every check predicate that had none (verify-s215 M1, attack-s215 M3) =======================
   Each calls the check's OWN predicate (or parser) on altered data and must find it refused, for the reason stated in its label. *)
section["CONTROLS added in round 2 (R2-C01 .. R2-C44; each must be detected for its stated reason)"];
refusedFor[a_, w_] := With[{p = parseArgs[a]}, AssociationQ[p] && p["ok"] === False && StringContainsQ[p["why"], w]];
hex64 = StringJoin[ConstantArray["a", 64]];
(* the argument parser (attack M2): the parser of the real arguments, on altered argument lists *)
ctrl["R2-C01 arguments: a misspelled key (orb= with orbSha= for orbsha=; round 1 ran op-only in silence, attack orbF): refused as an unknown key",
  refusedFor[{"PROJ", "orb=x/e8-orb.m", "orbSha=" <> hex64}, "unknown key"], parseArgs[{"PROJ", "orb=x/e8-orb.m", "orbSha=" <> hex64}]["why"]];
ctrl["R2-C02 arguments: orbsha= given alone: refused", refusedFor[{"PROJ", "orbsha=" <> hex64}, "together"], parseArgs[{"PROJ", "orbsha=" <> hex64}]["why"]];
ctrl["R2-C03 arguments: orb= given alone: refused", refusedFor[{"PROJ", "orb=x/e8-orb.m"}, "together"], parseArgs[{"PROJ", "orb=x/e8-orb.m"}]["why"]];
ctrl["R2-C04 arguments: mode full (the default) with neither orb= nor orbsha= (round 1's silent op-only run): refused", refusedFor[{"PROJ"}, "requires orb"], parseArgs[{"PROJ"}]["why"]];
ctrl["R2-C05 arguments: mode=oponly together with orb= and orbsha=: refused", refusedFor[{"PROJ", "mode=oponly", "orb=x/e8-orb.m", "orbsha=" <> hex64}, "takes no orb"],
  parseArgs[{"PROJ", "mode=oponly", "orb=x/e8-orb.m", "orbsha=" <> hex64}]["why"]];
ctrl["R2-C06 arguments: a key given twice (orb=): refused", refusedFor[{"PROJ", "orb=x/e8-orb.m", "orbsha=" <> hex64, "orb=y/e8-orb.m"}, "twice"],
  parseArgs[{"PROJ", "orb=x/e8-orb.m", "orbsha=" <> hex64, "orb=y/e8-orb.m"}]["why"]];
ctrl["R2-C07 arguments: an orbsha= of 63 hexadecimal digits: refused", refusedFor[{"PROJ", "orb=x/e8-orb.m", "orbsha=" <> StringDrop[hex64, 1]}, "hexadecimal"],
  parseArgs[{"PROJ", "orb=x/e8-orb.m", "orbsha=" <> StringDrop[hex64, 1]}]["why"]];
ctrl["R2-C08 arguments: an unknown mode (mode=fast): refused", refusedFor[{"PROJ", "mode=fast"}, "unknown mode"], parseArgs[{"PROJ", "mode=fast"}]["why"]];
ctrl["R2-C09 arguments: three positional arguments: refused", refusedFor[{"PROJ", "CLASSES", "extra", "orb=x/e8-orb.m", "orbsha=" <> hex64}, "positional"],
  parseArgs[{"PROJ", "CLASSES", "extra", "orb=x/e8-orb.m", "orbsha=" <> hex64}]["why"]];
ctrl["R2-C10 arguments: an empty value (orb=): refused", refusedFor[{"PROJ", "orb=", "orbsha=" <> hex64}, "empty"], parseArgs[{"PROJ", "orb=", "orbsha=" <> hex64}]["why"]];
(* S0 *)
ctrl["R2-C11 S0 pins: the pin list with the defdata's pin replaced by 64 zeros: the pin check's predicate refuses it",
  Module[{h2 = hashRes, p = First[FirstPosition[hashRes[[All, 1]], "pinned defdata e8-defdata.m"]]}, h2[[p, 4]] = StringJoin[ConstantArray["0", 64]]; pinsOKf[hashRes] && ! pinsOKf[h2]]];
ctrl["R2-C12 S0 reader lines: the assembler text with one line inserted before line 166: the reader-line check refuses it (the reader is taken from lines 166-172 only)",
  readerOKf[asmCodeText] && ! readerOKf["(* one line more *)\n" <> asmCodeText]];
ctrl["R2-C13 S0 reads: ev-00's result text cut short by its last two bytes: the reader returns $Failed and the reads check refuses it",
  Module[{bad = safeParse[FromCharacterCode[Drop[ev00Bytes, -2]]]}, bad === $Failed && readsOKf[asm, st, th, defd, jobs, raysB] && ! readsOKf[asm, st, th, defd, ReplacePart[jobs, 1 -> bad], raysB]]];
ctrl["R2-C14 S0 CLASSES: a CLASSES folder that does not exist (an existence test): refused", Global`pkgDirectoryQ[classRoot] && ! Global`pkgDirectoryQ[classRoot <> "/no-such-folder-r2"]];
If[useOrb, ctrl["R2-C15 S0 orb read: orb's text inside an Association with a Global symbol (zzEvilR2): the unextended reader refuses it (the orb-read check R2-K2 would fail)",
   Module[{t = readText[rootDir["ORB"] <> "/" <> orbName]}, AssociationQ[safeParse[t]] && safeParse["<|\"x\" -> zzEvilR2, \"orb\" -> " <> t <> "|>"] === $Failed]]];
(* (0), (1) *)
ctrl["R2-C16 (0) anchor: results/final-anchor.txt with the first hex digit of the anchor changed: refused",
  Module[{t = readText[pathOf["results/final-anchor.txt"]], t2}, t2 = StringReplace[t, anchor -> "1" <> StringDrop[anchor, 1]]; t2 =!= t && anchorOKf[t] && ! anchorOKf[t2]]];
ctrl["R2-C17 (1) clusters: op's clusterOf with the values of labels 1 and 2 exchanged: refused",
  Module[{oc = opCluster}, oc["1"] = opCluster["2"]; oc["2"] = opCluster["1"]; oc =!= opCluster && clustersOKf[defd, opCluster] && ! clustersOKf[defd, oc]], ifm[Normal[KeyTake[opCluster, {"1", "2"}]]]];
ctrl["R2-C18 (1) clusters: the defdata's clusters with labels 1 and 2 exchanged: refused",
  Module[{d2 = defd}, d2["clusters"] = Map[Append[#, "labels" -> Replace[#["labels"], {1 -> 2, 2 -> 1}, {1}]] &, defd["clusters"]]; d2 =!= defd && ! clustersOKf[d2, opCluster]]];
(* (2) the start piece and the replay tags: the replay on altered pieces; each required tag must appear and the check's predicate must refuse *)
ctrl["R2-C19 (2) start piece: the start's end list of string 1 given one bend {{3, 0}, 1}: the start-piece check refuses it",
  Module[{sl = startLists}, sl[[1]] = {{{3, 0}, 1}}; startPieceOKf[startLists, jobs, st] && ! startPieceOKf[sl, jobs, st]]];
tagCtrl[l_, js_, tag_, pred_] := Module[{r = replayChain[js, startLists, canon]}, ctrl[l, MemberQ[tagsOf[r], tag] && ! pred[r], ifm[tagsOf[r]]]];
Module[{js = jobs}, js[[2, "T1"]] = 1/9; tagCtrl["R2-C20 (2) tiling: ev-01 with T1 = 1/9 (not the previous T2 = 1/10): refused (tag tiling)", js, "tiling", tilingP]];
Module[{js = jobs}, js[[3, "tReached"]] = js[[3, "T1"]]; tagCtrl["R2-C21 (2) tReached: ev-02 with tReached = its T1, not its T2: refused (tag tReached)", js, "tReached", tilingP]];
Module[{js = jobs}, js[[17, "status"]] = "PARTIAL"; tagCtrl["R2-C22 (2) status: fx-10 with status PARTIAL: refused (tag status)", js, "status", tilingP]];
Module[{js = jobs}, js[[7, "mode"]] = "evolve"; tagCtrl["R2-C23 (2) mode: fx-00 (from canonFrom = 3/2) with mode evolve: refused (tag mode)", js, "mode", tilingP]];
Module[{js = jobs}, js[[12, "events"]] = Append[js[[12, "events"]], <|"type" -> "foo", "tlo" -> 13/4, "thi" -> 13/4|>];
  tagCtrl["R2-C24 (2) unknownType: an event of type foo in fx-05: refused (tag unknownType)", js, "unknownType", eventsP]];
Module[{js = jobs}, js[[1, "events"]] = Append[js[[1, "events"]], <|"type" -> "insert", "string" -> "7", "edge" -> 1, "obstacle" -> {3, 0}, "side" -> 1, "bendsBefore" -> {}, "tlo" -> 1/20, "thi" -> 1/20|>];
  tagCtrl["R2-C25 (2) stringName: an insert of ev-00 naming a string 7: refused (tag stringName)", js, "stringName", eventsP]];
Module[{js = jobs, p = First[evPos[1, isSingle]]}, js[[1, "events", p, "tlo"]] = 1/20000;
  tagCtrl["R2-C26 (2) eventTime: a single insert of ev-00 with tlo = 1/20000 < T1: refused (tag eventTime)", js, "eventTime", eventsP]];
Module[{js = jobs, p = evPos[1, isSingle[#] && #["string"] === "2'" &]},
  If[Length[p] >= 2, js[[1, "events", p[[2]], "tlo"]] = js[[1, "events", p[[1]], "thi"]]];
  tagCtrl["R2-C27 (2) disjoint: two single inserts of 2' in ev-00 made to touch (tlo of the second = thi of the first): refused (tag disjoint)", js, "disjoint", eventsP]];
Module[{js = jobs}, js[[8, "events"]] = Append[js[[8, "events"]], <|"type" -> "insert", "string" -> "1", "edge" -> 1, "obstacle" -> {3, 0}, "side" -> 1, "bendsBefore" -> canon[[1]],
     "tlo" -> js[[8, "T1"]] + 1/1000, "thi" -> js[[8, "T1"]] + 2/1000|>];
  tagCtrl["R2-C28 (2) fixedEvent: an insert in the fixed piece fx-01: refused (tag fixedEvent)", js, "fixedEvent", eventsP]];
Module[{js = jobs}, js[[5, "events"]] = "none"; tagCtrl["R2-C29 (2) events: ev-04 with an events field that is not a list: refused (tag events)", js, "events", eventsP]];
(* group2Why lastedge, degenerate (verify D8) *)
Module[{jg = 4, pg, g, l, fs = rp["farSw"], V},
  pg = First[evPos[jg, isG2[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; l = g["bendsBefore"]; V = verts[specs[[2]], l];
  ctrl["R2-C30 (2) a two-label group (string 2) with its edge set past the last edge (edge = nb + 1): refused (lastedge)",
   group2Why[g, l, specs[[2]], fs] === "ok" && group2Why[Join[g, <|"edge" -> Length[l] + 1|>], l, specs[[2]], fs] === "lastedge"];
  ctrl["R2-C31 (2) the same group with its first obstacle replaced by the first end of its edge: refused (degenerate)",
   group2Why[Join[g, <|"obstacle" -> ReplacePart[g["obstacle"], 1 -> V[[g["edge"]]]]|>], l, specs[[2]], fs] === "degenerate"]];
(* the pinned record inventory and the "8 two-label group records" pin: CONSISTENT forgeries that the replay itself accepts (verify D3, attack V2, V4, V5) *)
presplitEarly[lab_] := Module[{jg = 4, pg, g, n, t0, dd, fs = rp["farSw"], singles},
   pg = First[evPos[jg, isG2[#] && #["string"] === lab &]]; g = jobs[[jg, "events", pg]]; n = Length[g["obstacle"]];
   t0 = Max[Join[{jobs[[jg, "T1"]]}, Select[Map[#["thi"] &, Select[jobs[[jg, "events"]], MemberQ[stringTypes, Lookup[#, "type", None]] && #["string"] === lab &]], # < g["tlo"] &]]];
   dd = (fs[[1, "tlo"]] - t0)/(2 n + 2);
   singles = Table[<|"type" -> "insert", "string" -> lab, "edge" -> g["edge"] + i - 1, "obstacle" -> g["obstacle"][[i]], "side" -> g["side"][[i]],
      "bendsBefore" -> applyWalk[g["bendsBefore"], Table[{g["edge"], {g["obstacle"][[q]], g["side"][[q]]}}, {q, i - 1}]],
      "tlo" -> t0 + (2 i - 1) dd, "thi" -> t0 + 2 i dd - dd/2|>, {i, n}];
   {jg, pg, g, singles}];
Module[{js = jobs, jg, pg, g, singles, r},
  {jg, pg, g, singles} = presplitEarly["2'"];
  js[[jg, "events"]] = Join[Take[js[[jg, "events"]], pg - 1], singles, Drop[js[[jg, "events"]], pg]]; r = replayChain[js, startLists, canon];
  ctrl["R2-C32 (2) record inventory: string 2''s two-label group pre-split into its " <> ToString[Length[singles]] <> " single inserts with sub-enclosures BEFORE the far switch (consistent lists; verify D3, attack V4): the replay and both pre-split rules accept it (no failure tag); only the pinned counts refuse it: the inventory (required here) and the 8-record pin (7 records)",
   tagsOf[r] === {} && ! invP[r] && ! g2P[r], ifm[tagsOf[r]] <> ";  single " <> ToString[r["counts"]["single"]] <> ", two-label records " <> ToString[r["counts"]["group2"]] <> ";  8-record pin " <> ToString[g2P[r]] <>
    ";  last sub-enclosure ends " <> ToString[N[singles[[-1, "thi"]], 12]] <> " < switch " <> ToString[N[rp["farSw"][[1, "tlo"]], 12]]]];
Module[{js = jobs, jg, pg, g, singles, gRest, r},
  {jg, pg, g, singles} = presplitEarly["2'"];
  gRest = Join[g, <|"edge" -> g["edge"] + 1, "obstacle" -> Rest[g["obstacle"]], "side" -> Rest[g["side"]],
     "bendsBefore" -> applyWalk[g["bendsBefore"], {{g["edge"], {g["obstacle"][[1]], g["side"][[1]]}}}]|>];
  js[[jg, "events"]] = Join[Take[js[[jg, "events"]], pg - 1], {singles[[1]], gRest}, Drop[js[[jg, "events"]], pg]]; r = replayChain[js, startLists, canon];
  ctrl["R2-C33 (2) record inventory: ONE single insert more (the first obstacle of string 2''s two-label group inserted alone before the far switch, the group record keeping the other " <> ToString[Length[g["obstacle"]] - 1] <> "; consistent lists): no failure tag, the 8-record pin accepts it, the pinned inventory alone refuses it",
   tagsOf[r] === {} && g2P[r] && ! invP[r], ifm[tagsOf[r]] <> ";  single " <> ToString[r["counts"]["single"]] <> ", two-label obstacles " <> ToString[r["counts"]["group2Obstacles"]]]];
Module[{js = jobs, lab = "2'", s = 3, pI, pR, b0, tI, tR, del, r},
  pI = SelectFirst[evPos[1, isSingle[#] && #["string"] === lab && #["obstacle"] === {2, 0} &], IntegerQ, None];
  pR = SelectFirst[evPos[2, Lookup[#, "type", None] === "release" && #["string"] === lab && #["obstacle"] === {2, 0} &], IntegerQ, None];
  If[IntegerQ[pI] && IntegerQ[pR],
   b0 = {{2, 0}, jobs[[1, "events", pI, "side"]]}; tI = jobs[[1, "events", pI, "tlo"]]; tR = jobs[[2, "events", pR, "tlo"]];
   del[l_] := DeleteCases[l, b0, {1}];
   Do[Do[If[Lookup[js[[jj, "events", p]], "string", None] === lab && MemberQ[stringTypes, Lookup[js[[jj, "events", p]], "type", None]] && TrueQ[tI < js[[jj, "events", p, "tlo"]] < tR],
       js[[jj, "events", p, "bendsBefore"]] = del[js[[jj, "events", p, "bendsBefore"]]]], {p, Length[js[[jj, "events"]]]}], {jj, 1, 2}];
   js[[1, "endBends", s]] = del[js[[1, "endBends", s]]]; js[[2, "startBends", s]] = del[js[[2, "startBends", s]]];
   js[[1, "events"]] = Delete[js[[1, "events"]], pI]; js[[2, "events"]] = Delete[js[[2, "events"]], pR];
   r = replayChain[js, startLists, canon];
   ctrl["R2-C34 (2) record inventory: string 2''s transient insert/release pair of {2, 0} (ev-00, ev-01) removed, every list in between adjusted (attack V2): no failure tag, the 8-record pin accepts it, the pinned inventory alone refuses it",
    tagsOf[r] === {} && g2P[r] && ! invP[r], ifm[tagsOf[r]] <> ";  single " <> ToString[r["counts"]["single"]] <> ", release " <> ToString[r["counts"]["release"]]],
   ctrl["R2-C34 (2) record inventory: the 2' insert/release pair of {2, 0} was not found (control not constructed)", False]]];
Module[{js = jobs, jg = 4, pg, g, w, gA, gB, r},
  pg = First[evPos[jg, isG2[#] && #["string"] === "2" &]]; g = jobs[[jg, "events", pg]]; w = g["thi"] - g["tlo"];
  gA = Join[g, <|"obstacle" -> Take[g["obstacle"], 6], "side" -> Take[g["side"], 6], "thi" -> g["tlo"] + w/3|>];
  gB = Join[g, <|"edge" -> g["edge"] + 6, "obstacle" -> Drop[g["obstacle"], 6], "side" -> Drop[g["side"], 6],
     "bendsBefore" -> applyWalk[g["bendsBefore"], Table[{g["edge"], {g["obstacle"][[q]], g["side"][[q]]}}, {q, 6}]], "tlo" -> g["tlo"] + 2 w/3|>];
  js[[jg, "events"]] = Join[Take[js[[jg, "events"]], pg - 1], {gA, gB}, Drop[js[[jg, "events"]], pg]]; r = replayChain[js, startLists, canon];
  ctrl["R2-C35 (2) the 8 two-label group records: string 2's group split into TWO two-label records of 6 obstacles, both meeting the far switch (consistent lists; attack V5): no failure tag (group2Why accepts both halves), the 8-record length/string pin refuses it (and the inventory)",
   tagsOf[r] === {} && ! g2P[r] && ! invP[r], ifm[tagsOf[r]] <> ";  two-label records " <> ToString[r["counts"]["group2"]]]];
(* (3) *)
ctrl["R2-C36 (3) op's rows: op's chosen rays with 8 and 10 exchanged: refused",
  Module[{o2 = opD}, o2["chosen"] = ReplacePart[chosen, {2 -> 10, 3 -> 8}]; chosenOKf[opD, raysB] && ! chosenOKf[o2, raysB]]];
ctrl["R2-C37 (3) op's points: one wall's <beta, v> doubled at one line point: refused (|<beta, v>| = dim b)",
  Module[{p2 = pts}, p2[[1, "walls", 1, "bv"]] = 2 p2[[1, "walls", 1, "bv"]]; ptsOKf[pts] && ! ptsOKf[p2]]];
Module[{p0 = First[FirstPosition[rayRecs, x_ /; x["m"] === 0, {0}, {1}, Heads -> False]], rr2, j1},
  j1 = First[FirstPosition[rayRecs[[p0, "labels"]], "1"]]; rr2 = rayRecs; rr2[[p0, "mb", j1]] = -rr2[[p0, "mb", j1]];
  ctrl["R2-C38 (3) mbOK: the label-1 m_beta negated at one m = 0 record (k = " <> ToString[rayRecs[[p0, "k"]]] <> "): mbOK refuses the record and the rays check refuses the table",
   mbOK[rayRecs[[p0]]] && ! mbOK[rr2[[p0]]] && ! raysOKf[rr2], ifm[{rayRecs[[p0, "mb", j1]], rr2[[p0, "mb", j1]]}]]];
Module[{p8 = First[FirstPosition[rayRecs, x_ /; x["m"] === 8, {0}, {1}, Heads -> False]], rr2},
  rr2 = rayRecs; rr2[[p8, "mb", 1]] = 2;
  ctrl["R2-C39 (3) mbOK: an m = 8 record with one m_beta = 2 (outside {-1, 0, 1}): mbOK refuses the record and the rays check refuses the table",
   mbOK[rayRecs[[p8]]] && ! mbOK[rr2[[p8]]] && ! raysOKf[rr2]]];
ctrl["R2-C40 (3) the m = 0 row: R with its m = 0 entry 2 -> 1: the m = 0 row check refuses it", m0RowOKf[Rcert] && ! m0RowOKf[ReplacePart[Rcert, {1, 1} -> 1]]];
ctrl["R2-C41 (3) support: the defdata's class list with one class removed: the support check refuses it",
  suppOKf[supp, classSuppOf[defClasses]] && ! suppOKf[supp, classSuppOf[Rest[defClasses]]]];
If[useOrb,
  Module[{o2, t2, p},
   o2 = orbD; o2[["Rcoef", 9, 3]] = -o2[["Rcoef", 9, 3]];
   ctrl["R2-C42 (3) orb, the recorded R: orb's Rcoef with one entry negated (row m = 51, column 2'): ok1 refuses it", ok1f[orbD] && o2 =!= orbD && ! ok1f[o2],
    ifm[{orbD[["Rcoef", 9, 3]], o2[["Rcoef", 9, 3]]}]];
   o2 = orbD; o2[["verdict", "result"]] = "SOME CHECKS FAILED";
   ctrl["R2-C43 (3) orb, the recorded R: orb's verdict SOME CHECKS FAILED with the table unchanged (attack orbB): ok1 refuses it, ok2 still accepts the unchanged table",
    ! ok1f[o2] && ok2f[orbTabOf[o2]]];
   t2 = orbTabOf[orbD]; p = First[FirstPosition[t2, x_ /; x["m"] === 51, {0}, {1}, Heads -> False]]; t2[[p, "mb"]] = -t2[[p, "mb"]];
   ctrl["R2-C44 (3) orb, its own table: m_beta negated at one line point of the ray m = 51 (k = " <> ToString[t2[[p, "k"]]] <> "): ok2 refuses it", ok2f[orbTabOf[orbD]] && ! ok2f[t2]]]];

(* ============================================================ output ============================================================ *)
outData = <|"note" -> "e8-s215.wls: R_E8 from the certified files of the final run S2.11 (O2 item S2.15 op-R); exact", "mode" -> mode,
   "inputs" -> Map[<|"root" -> #[[2]], "path" -> #[[3]], "sha256" -> #[[5]]|> &, hashRes],
   "R" -> Rcert, "rows" -> chosen, "columns" -> labs, "detR" -> detR, "kStart" -> kStart, "sigma" -> st["sigma"], "nStart" -> specs[[All, "nStart"]],
   "replay" -> <|"counts" -> rp["counts"], "fails" -> rp["fails"], "farSwitch" -> rp["farSw"], "twoLabelGroups" -> rp["g2"][[All, 1 ;; 2]], "ruleTGroups" -> rp["rt"][[All, 1 ;; 2]],
     "canonicalAtCanonFrom" -> (rp["listsAt"][3/2] === canon), "canonicalAt6" -> (rp["end"] === canon)|>,
   "supportClasses" -> supp, "orb" -> orbStatus, "controls" -> ctrlLabels|>;
endRun["complete"]), _, (thrownTag = #2) &]];
  If[IntegerQ[exitRequested], Exit[exitRequested]];   (* the Exit of endRun, seen by the Catches as a Throw: passed on with its code *)
  Print["  the body ended without reaching endRun: an uncaught Throw (tag ", ifm[thrownTag], "): the run fails"]; endRun["UNCAUGHT THROW"]),
 endRun["ABORTED"]];
