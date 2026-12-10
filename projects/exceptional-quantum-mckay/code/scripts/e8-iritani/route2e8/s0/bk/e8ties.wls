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
(* [pkg] location block d23abb96, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [bk] this private copy lives outside the work/ tree: the project paths are set explicitly (read only) *)
Global`TCWork = (Global`pkgVProj <> "/work"); Global`TCProj = Global`pkgVProj;
(* [pkg] location block d23abb96, line 2 of 2 was removed by the packer *)
(* e8lg-rays.wls (v2: the nine rays chosen greedily among all sixty, special ones detoured; see S2) : Part B for E8 -- the orbifold-point Jacobian of nine ray periods on the top sheet C_30 of the E8 curve.
   The curve (eq:E8P): P(mu, Lambda; u) = P_0(mu; u - Lambda e_3), degree 9 in Lambda, 240 in mu; C_30: Lambda = mu^30 + mu^-30 at tau = 0.
   Rays R_m = {mu = e^{i pi m/30} e^u}, m = 0..59, on C_30 (Lambda = (-1)^m 2 cosh 30u), branch Lambda^h := e^{i pi h m} ((-1)^m Lambda)^h.
   The insertions on C_30 are those of lem:E8ins (data/e8/e8lg-ins.m): iota_[-1] = 1, iota_c = a_c (mu^{n_c} + mu^{-n_c}), n_c = 30 (1 - 2 f_1(c)).
   The sixteen clean points of lem:E8OP(a) are at odd m; on odd rays mu^15 = +-i e^{15u}, so iota_[4] = 15 (mu^15 + mu^-15) is odd in u and the
   [4]-column of B vanishes on every clean ray: at least one EVEN ray is needed.  The even ray used is a tacnode ray Q & C_30 (lem:E8OP(b),
   Lambda_0 = 2), detoured at u = 0 along the semicircle of radius r = 1/25 (the zeros of Lambda_{C_30} nearest to u = 0 are at u = +-i pi/60 = +-0.052 i,
   outside the semicircle, so the tau = 0 integrand h Lambda^{h-1} iota is analytic inside and the detour is invisible in the closed form).
   S1  the insertions and the read-offs at the sixteen clean points (w^(2), w^(2')); the insertion structure.
   S2  closed forms Pi_m(0) = e^{i pi h m} G(-h, 0)/30, d_{tau_c} Pi_m(0) = h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30; the rank of the
       clean rows (8, the [4]-column being zero) and the best-conditioned choice of eight clean rays plus one tacnode ray.
   S3  numerics at (nu, z) = (1, -10/7 + i/7) with the EXACT third-order Taylor polynomial of P at u(xi) (data/e8/curveE8-op.m, e8-prep.m):
       P(mu, Lambda; cfpt + du) = P(mu, Lambda - du_3; cfpt + du'), expanded to order 3 in du' (du'_3 = 0); Pi_m(0) for the clean rays and the
       tacnode ray against the closed form; central differences in du = +- eps L_W e_c for the nine chosen rays (both detour sides for the
       tacnode ray).  Writes data/e8lg-rays.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; pkgData = (Global`TCProj <> "/scripts/data/e8");
args = Rest[$ScriptCommandLine];
nuV = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7]; hV = 2 nuV/zV;
Print["e8lg-rays.wls   ", DateString[], "   nu = ", nuV, ", z = ", zV, ", h = ", N[hV, 6]];
gd = Global`pkgGet[pkgData <> "/e8-group-data.m"];
{irrNames, ages, wch, M, LW, cfpt} = {"irrNames", "ages", "wch", "Mmat", "LW", "cfpt"} /. gd;
wN = Exp[2 Pi I/120]; toC[e_] := Expand[e /. w -> wN];
fage = ages[[2 ;; 9, 1]];
insData = "insertions" /. Global`pkgGet[pkgData <> "/e8lg-ins.m"];
c30 = First[Select[insData, #[[1]] === "C30" &]];
ins30 = c30[[6]] /. c30[[3]] -> mu;
iotaB = Table[Module[{e = Expand[ins30[[c]]]}, Select[Table[{n, Coefficient[e mu^60, mu, n + 60]}, {n, -60, 60}], #[[2]] =!= 0 &]], {c, 8}];
secNames = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
Do[Print["  iota_", secNames[[c]], " (f1 = ", fage[[c]], ") on C_30 = ", Expand[ins30[[c]]]], {c, 8}];
chk["the insertions on C_30: iota_[-1] = 1 and |n| = 30 (1 - 2 f_1(c)) in every other sector", Expand[ins30[[1]]] === 1 &&
   And @@ Table[Union[Abs[iotaB[[c, All, 1]]]] === {30 (1 - 2 fage[[c]])}, {c, 2, 8}]];

(* ============================== S1  read-offs ============================== *)
section["S1  the read-offs at the sixteen clean points of lem:E8OP(a)"];
clean2 = {1, 11, 19, 29, 31, 41, 49, 59}; clean2p = {7, 13, 17, 23, 37, 43, 47, 53}; clean = Sort[Join[clean2, clean2p]];
tacQ = {4, 8, 16, 28, 32, 44, 52, 56};
wchN = N[toC[wch], 30];
readoff[m_] := Module[{m0 = Exp[I Pi m/30], L0 = (-1)^m 2}, Table[N[2 (ins30[[c]] /. mu -> m0)/L0, 30], {c, 8}]];
matchB[m_] := Select[Range[9], Max[Abs[readoff[m] - wchN[[#, 2 ;; 9]]]] < 10^-20 &];
Print["  branches read off: m in ", clean2, " -> ", irrNames[[Flatten[matchB /@ clean2]]], ";  m in ", clean2p, " -> ", irrNames[[Flatten[matchB /@ clean2p]]]];
chk["the read-offs at the sixteen clean points are w^(2) (first eight) and w^(2') (other eight), in all eight sectors",
  Flatten[matchB /@ clean2] === ConstantArray[First[Flatten[Position[irrNames, "2"]]], 8] && Flatten[matchB /@ clean2p] === ConstantArray[First[Flatten[Position[irrNames, "2'"]]], 8]];


(* ============================== S2  closed forms, census, and the choice (v2) ============================== *)
section["S2  closed forms, the census of the sixty critical points of C_30, and the choice of nine rays"];
(* v2: a CLEAN ray's row of B is its value times a vector fixed by its branch (master identity), so the sixteen clean rays span only two directions
   (branches 2, 2'); the nine rays are chosen greedily among all sixty rays, special ones detoured along |u| = 1/25 *)
cd0 = Global`pkgGet[pkgData <> "/curveE8-op.m"]; Pe = "Pe" /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];                        (* the notebook lambda = -Lambda *)
chk["at tau = 0 the curve contains the component C_30: P(mu, mu^30 + mu^-30) = 0", Expand[(P0L /. Lam -> mu^30 + mu^-30) mu^300] === 0];
cof30 = Together[P0L/(1 - Lam mu^30 + mu^60)];
chk["C_30 divides P at tau = 0 exactly (the cofactor is a polynomial)", PolynomialQ[cof30, {mu, Lam}]];
special = Table[Chop[N[cof30 /. {mu -> Exp[I Pi m/30], Lam -> (-1)^m 2}, 50], 10^-30] == 0, {m, 0, 59}];
Print["  special (collision) rays m = ", Flatten[Position[special, True]] - 1];
chk["the clean rays of lem:E8OP(a) are exactly the sixteen non-collision critical points of C_30", Sort[Flatten[Position[special, False]] - 1] === clean];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[m_, h_] := Exp[I Pi h m] Gf[-h, 0]/30;
dPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/30] Gf[1 - h, t[[1]]/30], {t, iotaB[[c]]}]/30;
Brow[m_, h_, z_] := N[Join[{P0cf[m, h]/z}, Table[dPi[m, c, h], {c, 8}]], 40];
rowN = Association[Table[m -> N[Brow[m, hV, zV]], {m, 0, 59}]];
chk["the [4]-column vanishes exactly on every clean (odd) ray", Max[Abs[Table[rowN[m][[3]], {m, clean}]]] < 10^-12];
rkClean = MatrixRank[Table[rowN[m], {m, clean}], Tolerance -> 10^-10]; rkAll = MatrixRank[Values[rowN], Tolerance -> 10^-10];
Print["  rank of the sixteen clean rows ", rkClean, " (the branches 2, 2'); rank of all sixty rows ", rkAll];
chk["the clean rows span exactly the two branch directions, all sixty rays span the nine dimensions", rkClean == 2 && rkAll == 9];
normRow[v_] := v/Norm[v];
chosen = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, Module[{sv = SingularValueList[normRow /@ Table[rowN[r], {r, Append[sel, #]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]] &]];
    AppendTo[sel, best]; rest = DeleteCases[rest, best], {9}]; Sort[sel]];

(* ---- bk diagnostic (Stage 0 of the E8 Iritani form, 9 Oct 2026; NOT part of any package).  e8ties.wls = the first 78 lines of
   PROJECT/work/eki/e8lg-rays.wls (through the original greedy choice, lines 77-78: `chosen = ... Sort[sel]`, so the ORDER of the greedy
   sequence is not recorded in data/e8lg-rays.m) with Global`TCProj/TCWork set explicitly, followed by this tail: the E8 analogue of
   PROJECT/work/e7pk/pkg-tie/diag-ties.wl and PROJECT/work/e7pk/adv-rev/diag-tail.wl.
   T0  the certified set (data/e8lg-rays.m) and the original machine-precision rule replayed on this machine (sequence and set);
   T1  the 40-digit rows of all sixty rays and the 40-digit score (smallest singular value of the normalised rows);
   T2  every ORDERING of the certified set that is a greedy choice up to exact ties (relative tolerance tol on the 40-digit scores), by a
       depth-first search: at each step the next ray must be a certified ray whose score ties the best score of ALL remaining rays;
       if none exists at 10^-30 the search is repeated at looser tolerances;
   T3  along the primary admissible sequence: machine max and argmax, the tie class, the 40-digit scores within the class, the margin
       to the best ray outside the class, the tolerance at which the admissibility check would start to fail;
   T4  the DRAFT pinning pair (not applied): pinRays = the primary sequence; chosen = Sort of the pinned sequence, built through
       MaximalBy as in the original line so that it is the same expression.
   Controls: the worst remaining ray at the last step is not a greedy choice; the certified set with its last ray replaced has no
   admissible ordering.  Writes data/e8ties.m and rays-pin-e8-DRAFT.txt next to the script. *)
Print["$Version ", $Version, ";  $SystemID ", $SystemID, ";  $ProcessorCount ", $ProcessorCount];
section["T0  the certified set and the original rule on this machine"];
certSet = {0, 8, 10, 17, 18, 26, 35, 49, 51};
certFile = "chosen" /. Global`pkgGet[Global`TCWork <> "/eki/data/e8lg-rays.m"];
chk["the certified list of work/eki/data/e8lg-rays.m is the sorted set {0, 8, 10, 17, 18, 26, 35, 49, 51}", certFile === certSet];
cands = Range[0, 59];
score[sel_, r_, rows_] := Module[{sv = SingularValueList[normRow /@ Table[rows[x], {x, Append[sel, r]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]];
seqM = Module[{sel = {}, rest = cands, best}, Do[best = First[MaximalBy[rest, score[sel, #, rowN] &]]; AppendTo[sel, best]; rest = DeleteCases[rest, best], {9}]; sel];
Print["INFO  the original rule (machine precision, First[MaximalBy]) on this machine: sequence ", seqM, ";  set ", Sort[seqM],
  ";  equals the certified set: ", Sort[seqM] === certSet, ";  equals `chosen` of this run (line 77): ", Sort[seqM] === chosen, tm[]];
Print["INFO  `chosen` of this run (line 77, sorted): ", chosen, ";  equals the certified set: ", chosen === certSet];

section["T1  the 40-digit rows and scores"];
row40 = Association[Table[m -> Brow[m, hV, zV], {m, cands}]];
precRows = Union[Precision /@ Values[row40]];
Print["  precision of the 40-digit rows: ", precRows, tm[]];
chk["the 40-digit rows carry at least 38 digits (so that a relative tie tolerance of 10^-30 is meaningful)", Min[precRows] >= 38];
score40[sel_, r_] := score[sel, r, row40];
tol = 10^-30;

section["T2  the orderings of the certified set that are greedy up to exact ties (depth-first search)"];
nodeCap = 20000;
dfsSearch[set_, tolv_] := Module[{adm = {}, nodes = 0, cap = False, rec},
   rec[sel_] := Module[{rest, sc, mx, tieAll, tieSet},
     If[Length[sel] == 9, AppendTo[adm, sel]; Return[]];
     If[nodes >= nodeCap, cap = True; Return[]]; nodes++;
     rest = Complement[cands, sel];
     sc = Association[Table[r -> score40[sel, r], {r, rest}]]; mx = Max[Values[sc]];
     tieAll = Select[rest, sc[#] >= (1 - tolv) mx &];
     tieSet = Select[tieAll, MemberQ[set, #] &];
     Scan[rec[Append[sel, #]] &, tieSet]];
   rec[{}]; {adm, nodes, cap}];
tolUsed = tol; {admissible, nodesUsed, capHit} = dfsSearch[certSet, tol];
Print["  tolerance 10^-30: DFS nodes ", nodesUsed, If[capHit, " (CAP HIT: the search is incomplete)", ""], ";  admissible orderings of the certified set: ", Length[admissible], tm[]];
If[Length[admissible] == 0 && ! capHit,
  Do[{admissible, nodesUsed, capHit} = dfsSearch[certSet, 10^-kk];
     Print["  tolerance 10^-", kk, ": DFS nodes ", nodesUsed, If[capHit, " (CAP HIT)", ""], ";  admissible orderings: ", Length[admissible]];
     If[Length[admissible] > 0, tolUsed = 10^-kk; Break[]], {kk, {25, 20, 15, 12, 10}}]];
Scan[Print["    ", #] &, Take[admissible, UpTo[40]]];
chk["the certified list is a greedy choice up to exact ties: at least one ordering of it passes the step-by-step tie test on the 40-digit rows at the relative tolerance 10^-30",
  Length[admissible] >= 1 && tolUsed == tol];
chk["the depth-first search completed (node cap " <> ToString[nodeCap] <> " not hit)", ! capHit];
primary = Which[admissible === {}, seqM, MemberQ[admissible, seqM], seqM, True, First[admissible]];
Print["  primary sequence: ", primary, If[MemberQ[admissible, seqM], " (= the machine sequence of this run)", " (the machine sequence of this run is NOT admissible; the first admissible ordering is used)"]];

section["T3  the scores along the primary sequence"];
worstGap = 0; bestMargin = 1; tieSteps = {}; stepInfo = {};
Do[Module[{sel = Take[primary, i - 1], rest, scM, mxM, argM, sc, mx, pin, tie, outside, gapPin, margin, bestOut},
   rest = Complement[cands, sel];
   scM = Association[Table[r -> score[sel, r, rowN], {r, rest}]]; mxM = Max[Values[scM]]; argM = Select[rest, scM[#] == mxM &];
   sc = Association[Table[r -> score40[sel, r], {r, rest}]]; mx = Max[Values[sc]]; pin = sc[primary[[i]]];
   tie = Select[rest, sc[#] >= (1 - tol) mx &]; outside = Select[rest, sc[#] < (1 - tol) mx &];
   gapPin = N[(mx - pin)/mx, 6]; worstGap = Max[worstGap, Abs[gapPin]];
   bestOut = If[outside === {}, "none", First[MaximalBy[outside, sc]]];
   margin = If[outside === {}, "none", N[(mx - Max[sc /@ outside])/mx, 6]]; If[outside =!= {}, bestMargin = Min[bestMargin, margin]];
   If[Length[tie] > 1, AppendTo[tieSteps, {i, tie}]];
   Print["step ", i, ": ray ", primary[[i]], ";  score40 ", N[pin, 20], " (precision ", N[Precision[pin], 4], ");  best40 ", N[mx, 20], ";  relative gap ", gapPin,
     ";  tie class (rel 1e-30, list order) ", tie, ";  best outside the class ", bestOut, " with relative margin ", margin,
     ";  machine: score of the ray ", InputForm[scM[primary[[i]]]], ", max ", InputForm[mxM], " at ", argM];
   Scan[Print["      ", #, "  machine ", InputForm[scM[#]], "  40-digit ", N[sc[#], 45]] &, tie];
   AppendTo[stepInfo, {i, primary[[i]], pin, mx, tie, bestOut, margin, argM}]], {i, 9}];
Print["  steps with exact ties (more than one ray in the tie class): ", tieSteps[[All, 1]], " with the classes ", tieSteps[[All, 2]]];
Print["  largest relative gap primary-to-best over the 9 steps: ", worstGap, "  (the admissibility check requires <= 1e-30)"];
Print["  smallest relative margin of a ray outside the tie class over the 9 steps: ", bestMargin, "  (must be >> 1e-30 for the check to discriminate)"];
tolTable = Table[{kk, And @@ Table[Module[{sel = Take[primary, i - 1]}, score40[sel, primary[[i]]] >= (1 - 10^-kk) Max[score40[sel, #] & /@ Complement[cands, sel]]], {i, 9}]}, {kk, {15, 20, 25, 30, 33, 36, 38, 39, 40, 42}}];
Print["  the admissibility check along the primary sequence at tolerances 10^-k: ", tolTable];
chk["the margin of the best ray outside the tie class exceeds 10^-20 at every step (the tie classes are separated from the rest by far more than the tolerance)", bestMargin > 10^-20];

section["T4  the draft pinning pair and the controls"];
pinRays = primary;
chosenPin = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, If[# === pinRays[[i]], 1, 0] &]]; AppendTo[sel, best]; rest = DeleteCases[rest, best], {i, 9}]; Sort[sel]];
chk["chosen by the pinned rule (Sort of the pinned sequence through MaximalBy) is the certified set", chosenPin === certSet];
chk["ToString[InputForm] of the pinned-rule chosen equals that of the plain list {0, 8, 10, 17, 18, 26, 35, 49, 51} (the byte form Put writes into data/e8lg-rays.m)", ToString[InputForm[chosenPin]] === ToString[InputForm[certSet]]];
Print["INFO  ToString[InputForm] of the pinned-rule chosen equals that of the original-rule chosen of THIS run: ", ToString[InputForm[chosenPin]] === ToString[InputForm[chosen]], " (False whenever this machine breaks the ties differently)"];
Print["  packed-array status: pinned-rule chosen ", Developer`PackedArrayQ[chosenPin], ", elements ", Union[Developer`PackedArrayQ /@ chosenPin], ";  original-rule chosen (this run) ", Developer`PackedArrayQ[chosen]];
sel8 = Take[primary, 8]; rest8 = Complement[cands, sel8]; sc8 = Association[Table[r -> score40[sel8, r], {r, rest8}]]; mx8 = Max[Values[sc8]];
worst8 = First[MinimalBy[rest8, sc8]];
ctrl["the ray " <> ToString[worst8] <> " in place of the ninth ray is not a greedy choice (score " <> ToString[N[sc8[worst8], 6]] <> " against the best " <> ToString[N[mx8, 6]] <> ", relative 10^-30)",
  sc8[worst8] < (1 - tol) mx8];
bestOut8 = First[MaximalBy[Select[rest8, sc8[#] < (1 - tol) mx8 &], sc8]];
ctrl["the best ray OUTSIDE the tie class at the ninth step, " <> ToString[bestOut8] <> " (score " <> ToString[N[sc8[bestOut8], 8]] <> " against the best " <> ToString[N[mx8, 8]] <> ", relative margin " <> ToString[N[(mx8 - sc8[bestOut8])/mx8, 4]] <> "), is not a greedy choice at the relative tolerance 10^-30", sc8[bestOut8] < (1 - tol) mx8];
wrongSet = Sort[Append[sel8, worst8]];
{admW, nodesW, capW} = dfsSearch[wrongSet, tol];
ctrl["the set " <> ToString[wrongSet] <> " (the ninth certified ray replaced by " <> ToString[worst8] <> ") has no ordering that is greedy up to exact ties (DFS nodes " <> ToString[nodesW] <> ")",
  Length[admW] == 0 && ! capW];
Global`pkgPut[{"certSet" -> certSet, "machineSequenceThisRun" -> seqM, "chosenThisRun" -> chosen, "admissible" -> admissible, "tolUsed" -> tolUsed, "primary" -> primary,
   "stepInfo" -> stepInfo, "tieSteps" -> tieSteps, "worstGap" -> worstGap, "bestMargin" -> bestMargin, "tolTable" -> tolTable, "precRows" -> precRows,
   "note" -> "bk Stage-0 diagnostic e8ties.wls (9 Oct 2026): the E8 ray ties; stepInfo rows {step, ray, score40, best40, tie class, best outside, margin, machine argmax}"},
  dataDir <> "/e8ties.m"];
pinText = StringJoin[
  "@@@ OLD rays-pin-e8 (DRAFT, not applied; bk Stage 0, 9 Oct 2026): the nine rays of the certified list are pinned\n",
  "chosen = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, Module[{sv = SingularValueList[normRow /@ Table[rowN[r], {r, Append[sel, #]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]] &]];\n",
  "    AppendTo[sel, best]; rest = DeleteCases[rest, best], {9}]; Sort[sel]];\n",
  "@@@ NEW\n",
  "(* [pkg] pair rays-pin-e8 (DRAFT): the greedy choice of the original line meets exact ties (see the tie steps of E8S0/bk/logs/e8ties.log),\n",
  "   which machine rounding breaks.  The nine rays of the certified list are pinned in the greedy order (taken from Range[0, 59] through\n",
  "   MaximalBy as before, then sorted as before, so that chosen is the same expression), and a check at the end of the script (pair\n",
  "   rays-pin-e8-check) verifies from the 40-digit rows that they are a greedy choice up to exact ties.  The original line chose greedily,\n",
  "   at each of the 9 steps, First[MaximalBy[remaining rays, smallest singular value of the normalised machine-precision rows]]. *)\n",
  "pinRays = ", ToString[InputForm[pinRays]], ";\n",
  "chosen = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, If[# === pinRays[[i]], 1, 0] &]];\n",
  "    AppendTo[sel, best]; rest = DeleteCases[rest, best], {i, 9}]; Sort[sel]];\n",
  "@@@ END\n",
  "@@@ OLD rays-pin-e8-check: the admissibility check of the pinned rays, placed after every output is written (40-digit evaluations earlier in the run change trailing digits of the stored rows)\n",
  "section[\"SUMMARY\"];\n",
  "@@@ NEW\n",
  "(* [pkg] pair rays-pin-e8-check: the pinned rays are a greedy choice up to exact ties (placed here, after every output is written) *)\n",
  "row40 = Association[Table[m -> Brow[m, hV, zV], {m, Range[0, 59]}]];\n",
  "score40[sel_, r_] := Module[{sv = SingularValueList[normRow /@ Table[row40[x], {x, Append[sel, r]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]];\n",
  "adm40 = Table[Module[{sel = Take[pinRays, i - 1]}, {score40[sel, pinRays[[i]]], Max[score40[sel, #] & /@ Complement[Range[0, 59], sel]]}], {i, 9}];\n",
  "chk[\"[pkg] the pinned rays are a greedy choice up to exact ties: at each of the 9 steps the score of the pinned ray equals the best score of the remaining rays to a relative 10^-30 (40-digit rows)\",\n",
  "  And @@ Table[adm40[[i, 1]] >= (1 - 10^-30) adm40[[i, 2]], {i, 9}]];\n",
  "ctrl[\"[pkg] the ray ", ToString[worst8], " in place of the ninth pinned ray is not a greedy choice (its score falls short of the best by more than a relative 10^-30)\",\n",
  "  score40[Take[pinRays, 8], ", ToString[worst8], "] < (1 - 10^-30) adm40[[9, 2]]];\n",
  "chk[\"[pkg] chosen is the sorted pinned list\", chosen === Sort[pinRays]];\n",
  "section[\"SUMMARY\"];\n",
  "@@@ END\n"];
Global`pkgExport[spDir <> "/rays-pin-e8-DRAFT.txt", pinText, "Text"];
Print["  draft pinning pair written: ", spDir <> "/rays-pin-e8-DRAFT.txt"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
