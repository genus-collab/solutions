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
(* lr-nodes.wls -- E8 Stage 0, agent lr: (1) the Dynkin node structure in the project labelling, (2) the corner vectors against
   e8lg-fix.m, the product relations of the arm variables, (3) the levels along candidate directions d and the CHOICE of d
   (levels pairwise distinct except the node pair, d regular (path off the walls), <2 rho, d> minimal: exhaustive search with a proof
   of global optimality), (4) the corner-table skeleton (data/e8-corners-skeleton.m).  E7 control: the E7 levels 102..122 and 855.
   Exact integer arithmetic throughout.  PASS/FAIL per check, controls that must fail, SUMMARY, exit 1 on failure. *)
Global`pkgGet[StringReplace[DirectoryName[First[$ScriptCommandLine]], "\\" -> "/"] <> "lr-lib.wl"];
Print["lr-nodes.wls  ", DateString[], "   folder ", lrDir];
g = grp["E8"]; cart = g["Cart"]; rk = 8; fw = g["fw"]; marks = g["marks"]; posR = g["posRoots"];
fx = Global`pkgGet[projDir <> "/work/eki/data/e8lg-fix.m"];
k2 = Global`pkgGet[projDir <> "/work/eki/data/e8lg-k2.m"];
fx7 = Global`pkgGet[projDir <> "/work/eki/data/e7lg-fix.m"];
g7 = grp["E7"];

(* ---------- N1: the node structure ---------- *)
section["N1  the Dynkin node structure in the project labelling"];
offDiag = Select[Flatten[Table[If[i < j && cart[[i, j]] != 0, {i, j}, Nothing], {i, rk}, {j, rk}], 1], # =!= Nothing &];
Print["  edges of the Dynkin diagram (project labelling): ", offDiag];
chk["E8 diagram: the chain 1-2-3-4-5-6-7 with node 8 attached to node 3 (Cart symmetric, -1 exactly on these seven edges)",
  SymmetricMatrixQ[cart] && Sort[offDiag] === Sort[Join[Table[{k, k + 1}, {k, 6}], {{3, 8}}]] && AllTrue[offDiag, cart[[#[[1]], #[[2]]]] == -1 &]];
deg = Table[Count[cart[[k]], -1], {k, rk}];
chk["the trivalent node is node 3 (degree 3; all other nodes have degree <= 2)", deg[[3]] == 3 && Max[Delete[deg, 3]] <= 2];
armComps = ConnectedComponents[Graph[Delete[Range[rk], 3], Select[UndirectedEdge @@@ offDiag, FreeQ[#, 3] &]]];
Print["  components after removing node 3: ", armComps];
chk["the arms beyond the node have lengths 1, 2, 4 (types A1, A2, A4): E8 = T_{2,3,5}", Sort[Length /@ armComps] == {1, 2, 4}];
chk["the arms listed from the node outwards are {2,1}, {4,5,6,7}, {8} (as e8lg-fix.m: arms, cN = 3)",
  ("arms" /. fx) === {{2, 1}, {4, 5, 6, 7}, {8}} && ("cN" /. fx) === 3 && g["arms"] === ("arms" /. fx) &&
   cart[[2, 3]] == -1 && cart[[4, 3]] == -1 && cart[[8, 3]] == -1 && cart[[1, 2]] == -1 && cart[[5, 4]] == -1 && cart[[6, 5]] == -1 && cart[[7, 6]] == -1];
chk["the highest root theta = sum n_k alpha_k, n = marks = (2,4,6,5,4,3,2,3), is omega_7 (Dynkin labels e_7): the affine node attaches to the end node 7 of the A4 arm",
  marks == {2, 4, 6, 5, 4, 3, 2, 3} && (cart . marks) == UnitVector[8, 7]];
ud = g["uDims"]; bo = g["bourbakiOf"]; nc = g["nodeChar"]; irr = g["irrNames"];
Print["  uDims = ", ud, ";  bourbakiOf = ", bo, ";  node characters = ", irr[[nc]]];
chk["u_3 at the trivalent node is the 6899079264-dimensional fundamental representation (Bourbaki omega_4), u_7 = 248 (adjoint), u_8 = 147250 (Bourbaki omega_2)",
  ud[[3]] == 6899079264 && ud[[7]] == 248 && ud[[8]] == 147250 && bo == {1, 3, 4, 5, 6, 7, 8, 2}];
chk["McKay: the node characters are (2', 4', 6, 5, 4, 3, 2, 3') and their degrees are the marks", irr[[nc]] == {"2'", "4'", "6", "5", "4", "3", "2", "3'"} && ({1, 2, 2, 3, 3, 4, 4, 5, 6}[[nc]]) == marks];
chk["Cinv of e8lg-fix.m is the inverse Cartan matrix (integer, det Cart = 1); omega_3 = (10,20,30,24,18,12,6,15) in root coordinates",
  ("Cinv" /. fx) == fw && Det[cart] == 1 && fw[[3]] == {10, 20, 30, 24, 18, 12, 6, 15}];
rho2 = Total[posR];
chk["2 rho = sum of the 120 positive roots = (92,182,270,220,168,114,58,136) in root coordinates, Dynkin labels (2,..,2), = 2 x the column sums of Cinv",
  Length[posR] == 120 && rho2 == {92, 182, 270, 220, 168, 114, 58, 136} && (cart . rho2) == ConstantArray[2, 8] && rho2 == 2 Total[fw]];
ctrl["N1: with node 4 taken as the trivalent node the components after its removal do not have lengths {1,2,4}",
  Sort[Length /@ ConnectedComponents[Graph[Delete[Range[rk], 4], Select[UndirectedEdge @@@ offDiag, FreeQ[#, 4] &]]]] =!= {1, 2, 4}];

(* ---------- N2: the corners, their vectors, the product relations ---------- *)
section["N2  the nine corners: corner vectors varpi_p, e8lg-fix.m, product relations"];
al[k_] := UnitVector[8, k];
om3 = fw[[3]];
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
cornerArm = {"node 3", "node 3", {2, 1}, {2, 1}, {4, 5, 6, 7}, {4, 5, 6, 7}, {4, 5, 6, 7}, {4, 5, 6, 7}, {8}};
cornerPos = {0, 0, 1, 2, 1, 2, 3, 4, 1};        (* position m along the arm: the m-th fixed point from the node; model A_m *)
varpiMinusOm3 = {0 al[1], 0 al[1], al[2], 2 al[1] + al[2], al[4], al[4] + 2 al[5], al[4] + 2 al[5] + 3 al[6], al[4] + 2 al[5] + 3 al[6] + 4 al[7], al[8]};
varpi = om3 + # & /@ varpiMinusOm3;
(* the Dynkin-label form (m+1) omega_j - m omega_{j'} (j the m-th arm node, j' the next outward; top corner: (n+1) omega_end) *)
dynkinForm = {UnitVector[8, 3], UnitVector[8, 3], 2 UnitVector[8, 2] - UnitVector[8, 1], 3 UnitVector[8, 1], 2 UnitVector[8, 4] - UnitVector[8, 5],
   3 UnitVector[8, 5] - 2 UnitVector[8, 6], 4 UnitVector[8, 6] - 3 UnitVector[8, 7], 5 UnitVector[8, 7], 2 UnitVector[8, 8]};
chk["corner vectors: omega_3 + (alpha_2; 2 alpha_1 + alpha_2; alpha_4; alpha_4 + 2 alpha_5; .. + 3 alpha_6; .. + 4 alpha_7; alpha_8) equal 2om2-om1, 3om1, 2om4-om5, 3om5-2om6, 4om6-3om7, 5om7, 2om8",
  Table[cart . varpi[[p]], {p, 9}] == dynkinForm];
ptNames = ("pts" /. fx)[[All, 1]]; ptCurves = ("pts" /. fx)[[All, 2]]; ptWts = ("pts" /. fx)[[All, 3]];
lamP = "lamP" /. fx; lamC = "lamC" /. fx;
Print["  e8lg-fix.m points: ", Transpose[{ptNames, ptCurves, ptWts}]];
chk["e8lg-fix.m: the seven isolated fixed points are E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8 in this order, on the curves {2,1},{1,0},{4,5},{5,6},{6,7},{7,0},{8,0}",
  ptNames == cornerNames[[3 ;; 9]] && ptCurves == {{2, 1}, {1, 0}, {4, 5}, {5, 6}, {6, 7}, {7, 0}, {8, 0}}];
chk["e8lg-fix.m: the tangent weights at the m-th point of an arm are (-2m, 2m+2): (-2,4), (-4,6), (-2,4), (-4,6), (-6,8), (-8,10), (-2,4) (models A1, A2, A1, A2, A3, A4, A1)",
  ptWts == Table[{-2 m, 2 m + 2}, {m, cornerPos[[3 ;; 9]]}] && ("wts" /. k2) == ptWts && ("ptNames" /. k2) == ptNames];
chk["lamP of e8lg-fix.m = 2 varpi_p for the seven isolated points and lamC = 2 omega_3 (root coordinates)", lamP == 2 varpi[[3 ;; 9]] && lamC == 2 om3];
chk["the nine corner vectors add up to 2 rho (so the level sum is <2 rho, d>, the degree of the Weyl denominator along d)", Total[varpi] == rho2];
ctrl["N2: with E5&E6's vector taken as omega_3 + alpha_4 + alpha_5 the comparison with lamP fails", 2 (om3 + al[4] + al[5]) != lamP[[4]]];
ctrl["N2: with the node taken as 4 (vectors omega_4 + ..) the corner vectors do not add up to 2 rho", Total[fw[[4]] + # & /@ varpiMinusOm3] != rho2];
(* product relations: the arm strings through the end weights *)
isRoot[v_] := MemberQ[posR, v] || MemberQ[posR, -v];
armString[A_, iEnd_] := Module[{eps = {fw[[iEnd]]}, cur = fw[[iEnd]]}, Do[cur = cur - al[A[[k]]]; AppendTo[eps, cur], {k, Reverse[Range[Length[A]]]}]; eps];
strA4 = armString[{4, 5, 6, 7}, 7]; strA2 = armString[{2, 1}, 1]; strA1 = armString[{8}, 8];
chk["A4 arm: the five weights omega_7, omega_7 - a7, .. , omega_7 - a7 - a6 - a5 - a4 are roots (the orbit of omega_7 is the 240 roots) and add up to omega_3: f1 f2 f3 f4 f5 = Q4 Q5^2 Q6^3 Q7^4 w3",
  AllTrue[strA4, isRoot] && Total[strA4] == om3 && (5 fw[[7]] - om3) == al[4] + 2 al[5] + 3 al[6] + 4 al[7]];
chk["A2 arm: omega_1, omega_1 - a1, omega_1 - a1 - a2 add up to omega_3 (e1 e2 e3 = Q1^2 Q2 w3); A1 arm: omega_8, omega_8 - a8 add up to omega_3 (g1 g2 = Q8 w3)",
  Total[strA2] == om3 && Total[strA1] == om3 && (3 fw[[1]] - om3) == 2 al[1] + al[2] && (2 fw[[8]] - om3) == al[8]];
(* the arm strings are the W(arm)-orbits of the end weights *)
reflC[c_, k_] := c - (cart . c)[[k]] al[k];
orbArm[v_, A_] := FixedPoint[Union[#, Flatten[Table[reflC[#, k] & /@ #, {k, A}], 1]] &, {v}];
chk["the arm strings are exactly the W(A4)-, W(A2)-, W(A1)-orbits of omega_7, omega_1, omega_8 (sizes 5, 3, 2)",
  Sort[strA4] == orbArm[fw[[7]], {4, 5, 6, 7}] && Sort[strA2] == orbArm[fw[[1]], {1, 2}] && Sort[strA1] == orbArm[fw[[8]], {8}]];
chk["grade-0 W_L-orbits of omega_6, omega_5, omega_4 under W(A4) = <s4,s5,s6,s7> have sizes 10, 10, 5 (the e_2, e_3, e_4 of the five arm variables)",
  (Length[orbArm[fw[[#]], {4, 5, 6, 7}]] & /@ {6, 5, 4}) == {10, 10, 5} && Length[orbArm[fw[[2]], {1, 2}]] == 3];

(* ---------- N3: levels and the choice of d ---------- *)
section["N3  levels <varpi_p, d>, <2 rho, d>, and the choice of d"];
levelsOf[dd_] := varpi . dd;
costOf[dd_] := rho2 . dd;
(* E7 control with the E7 data *)
varpi7 = Join[{("lamC" /. fx7)/2, ("lamC" /. fx7)/2}, ("lamP" /. fx7)/2];
d7 = {1, 1, 1, 2, 3, 4, 5}; rho27 = Total[g7["posRoots"]];
lev7 = varpi7 . d7;
Print["  E7 control: levels along d = ", d7, ": ", lev7, " (C-, C+, E2&E1, p1, E4&E5, E5&E6, p6, p7);  <2 rho, d> = ", rho27 . d7, ";  sum of levels = ", Total[lev7]];
chk["E7 control: the levels along (1,1,1,2,3,4,5) are 102, 102, 103, 105, 104, 110, 122, 107 and <2 rho, d> = 855 = their sum (a1 REPORT, e7-size.log)",
  lev7 == {102, 102, 103, 105, 104, 110, 122, 107} && rho27 . d7 == 855 && Total[lev7] == 855 && Total[varpi7] == rho27];
(* E8 *)
offsetsOf[dd_] := varpiMinusOm3[[3 ;; 9]] . dd;
distinctQ[dd_] := Module[{o = offsetsOf[dd]}, Min[o] >= 1 && DuplicateFreeQ[o]];
minGapOf[dd_] := Module[{o = Sort[Join[{0}, offsetsOf[dd]]]}, Min[Differences[o]]];
regularQ[dd_] := Min[posR . dd] >= 1;
dE7style = {1, 1, 1, 2, 3, 4, 5, 6}; dOnes = ConstantArray[1, 8];
Print["  E7-style d = ", dE7style, ": levels ", levelsOf[dE7style], ", <2 rho, d> = ", costOf[dE7style], ", distinct: ", distinctQ[dE7style], ", min gap ", minGapOf[dE7style], ", spread ", Max[levelsOf[dE7style]] - Min[levelsOf[dE7style]]];
Print["  all-ones d: levels ", levelsOf[dOnes], ", <2 rho, d> = ", costOf[dOnes], ", distinct: ", distinctQ[dOnes]];
ctrl["N3: along d = (1,..,1) the levels coincide (E2&E1 = E4&E5 = p8 and p1 = E5&E6): the distinctness test rejects it", ! distinctQ[dOnes]];
chk["E7-style d = (1,1,1,2,3,4,5,6) has pairwise distinct levels except the node pair (a valid but costly choice)", distinctQ[dE7style] && regularQ[dE7style]];
(* exhaustive search with a proof of optimality *)
dInc = {2, 1, 1, 2, 1, 1, 1, 3};
chk["the incumbent d = (2,1,1,2,1,1,1,3) is admissible (distinct levels, regular)", distinctQ[dInc] && regularQ[dInc]];
base = Total[rho2]; excess = costOf[dInc] - base;
boxMax = 1 + Floor[excess/rho2];
Print["  incumbent cost ", costOf[dInc], " = base ", base, " + excess ", excess, ";  box d_k <= ", boxMax, " (size ", Times @@ boxMax, ")"];
Print["  proof: a d with some d_k > boxMax_k has cost >= base + (2 rho)_k (d_k - 1) > base + excess = the incumbent's cost; so the global minimum over all admissible d lies in the box"];
tup = Tuples[Range /@ boxMax];
offM = tup . Transpose[varpiMinusOm3[[3 ;; 9]]];
pairs = Subsets[Range[7], {2}];
okDist = ConstantArray[1, Length[tup]];
Do[okDist = okDist Unitize[offM[[All, pr[[1]]]] - offM[[All, pr[[2]]]]], {pr, pairs}];   (* 1 where the two offsets differ, 0 where equal *)
okDist = okDist Boole[Thread[(Min /@ offM) >= 1]];
adm = Pick[tup, okDist, 1];
costs = adm . rho2;
cmin = Min[costs]; opt = Pick[adm, costs, cmin];
Print["  admissible d in the box: ", Length[adm], ";  minimal <2 rho, d> = ", cmin, " attained by ", opt];
chk["the minimal <2 rho, d> over all admissible integer directions is 1824, attained by exactly two directions, (1,3,1,2,1,1,1,1) and (2,1,1,2,1,1,1,3)",
  cmin == 1824 && Sort[opt] == Sort[{{1, 3, 1, 2, 1, 1, 1, 1}, dInc}]];
ord = Ordering[costs]; best = Take[ord, Min[12, Length[ord]]];
Print["  the twelve cheapest admissible directions (d, cost, levels C | E2&E1 p1 E4&E5 E5&E6 E6&E7 p7 p8, min gap, spread):"];
Do[Module[{dd = adm[[j]], lv}, lv = levelsOf[dd];
   Print["    ", dd, "  ", costs[[j]], "  ", lv[[1]], " | ", lv[[3 ;; 9]], "  gap ", minGapOf[dd], "  spread ", Max[lv] - Min[lv]]], {j, best}];
(* the cheapest d with all level gaps >= 2 (an option if the gap-1 separations of E7 (t0 = 5 near the limit) are to be avoided):
   a BOUNDED search, d3 = 1 and the other seven coordinates in 1..6 (no optimality proof; the proof box would be too large) *)
tup2 = Insert[#, 1, 3] & /@ Tuples[Range[6], 7]; offM2 = tup2 . Transpose[varpiMinusOm3[[3 ;; 9]]];
ok2 = ConstantArray[1, Length[tup2]];
Do[ok2 = ok2 Boole[Thread[Abs[offM2[[All, pr[[1]]]] - offM2[[All, pr[[2]]]]] >= 2]], {pr, pairs}];
ok2 = ok2 Boole[Thread[(Min /@ offM2) >= 2]];
adm2 = Pick[tup2, ok2, 1]; costs2 = adm2 . rho2; cmin2 = Min[costs2]; opt2 = Pick[adm2, costs2, cmin2];
Print["  with all level gaps >= 2 (bounded search, d3 = 1, other d_k <= 6): cheapest cost ", cmin2, " attained by ", opt2, " (", Length[adm2], " admissible);  levels ", levelsOf[First[opt2]]];
chk["a gap-2 direction exists in the bounded search and costs more than the gap-1 optimum", cmin2 > cmin && Length[opt2] >= 1];
(* properties of the recommended d *)
dRec = dInc; levRec = levelsOf[dRec];
phases = -(varpi . marks)/60;   (* Im <varpi_p, xi>/pi, <alpha_k, xi> = -2 pi i n_k/120 *)
Print["  RECOMMENDED d = ", dRec, ":  levels ", levRec, ";  <2 rho, d> = ", costOf[dRec], ";  spread ", Max[levRec] - Min[levRec], ";  min gap ", minGapOf[dRec]];
Print["    phases/pi = ", InputForm[phases], ";  x3 = t d3 - i pi/10 = t - i pi/10, r = e^{i pi/20} e^{-t/2}, Q3 = e^{i pi/10} e^{-t}"];
Print["    min over the 120 positive roots of <beta, d>: ", Min[posR . dRec], " (the path is off every wall for t > 0)"];
chk["recommended d: nine levels 199, 199, 200, 204, 201, 203, 206, 210, 202 (C-, C+, E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8; pairwise distinct except the node pair), <2 rho, d> = 1824 = their sum, regular",
  levRec == {199, 199, 200, 204, 201, 203, 206, 210, 202} && costOf[dRec] == 1824 && Total[levRec] == 1824 && regularQ[dRec] && distinctQ[dRec]];
Km = Table[Total[Take[Sort[levRec, Greater], 9 - m]], {m, 0, 9}];
Print["    exponent bounds K_m (m = 0..9, the sum of the 9 - m largest levels) = ", Km, ";  number of coefficients sum (2 K_m + 1) = ", Total[2 Km + 1], " (E7: 7897)"];
Print["    DFT size per embedding (E7: 4 K_0 + 1 = 3421 <= 3456 points used): 4 K_0 + 1 = ", 4 Km[[1]] + 1, ";  E7-style d would give ", 4 costOf[dE7style] + 1];
KmE7 = Table[Total[Take[Sort[levelsOf[dE7style], Greater], 9 - m]], {m, 0, 9}];
Print["    E7-style d: K_m = ", KmE7, ", coefficients ", Total[2 KmE7 + 1]];
ctrl["N3: the level of C computed with the wrong Cinv row (omega_4 instead of omega_3) differs from lamC/2 . d", fw[[4]] . dRec != (lamC/2) . dRec];
chk["levels of the recommended d: C = lamC/2 . d and isolated points = lamP/2 . d (e8lg-fix.m)", (lamC/2) . dRec == levRec[[1]] && (lamP/2) . dRec == levRec[[3 ;; 9]]];

(* ---------- N4: the corner-table skeleton ---------- *)
section["N4  the corner-table skeleton (models, vectors, levels, phases; predictions marked)"];
models = {"C", "C", "A1", "A2", "A1", "A2", "A3", "A4", "A1"};
lamStar = {"(1-r)^2", "(1+r)^2", -1/4, 4/27, -1/4, 4/27, -27/256, 256/3125, -1/4};
logLamCan = {"2 Log(1-r)", "2 Log(1+r)", "-log 4 + i pi", "log(4/27)", "-log 4 + i pi", "log(4/27)", "log(27/256) + i pi", "log(256/3125)", "-log 4 + i pi"};
gammaRatio = {"K_C-", "K_C+", "G1", "G2", "G1", "G2", "G3", "G4 = Gamma(4h)Gamma(-5h)/Gamma(-h)", "G1"};
cornerArmColl = {"w3 = +r", "w3 = -r", "e2 = e3", "e1 = e2", "f4 = f5", "f3 = f4", "f2 = f3", "f1 = f2", "g1 = g2"};
rootBeta = {"a3", "a3", "a2", "a1", "a4", "a5", "a6", "a7", "a8"};
modelRoots = {"a3", "a3", "a2", "(a1,a2)", "a4", "(a5,a4)", "(a6,a5,a4)", "(a7,a6,a5,a4)", "a8"};
puiseux = {"(1,1)", "(1,1)", "(1,1/2)", "(1/2,1/3)", "(1,1/2)", "(1/2,1/3)", "(1/3,1/4)", "(1/4,1/5)", "(1,1/2)"};
mckayPattern = {"6 (E3)", "1 (affine node)", "4' (E2)", "2' (E1)", "5 (E4)", "4 (E5)", "3 (E6)", "2 (E7)", "3' (E8)"};
cPattern = {"-+ r (Q2 + Q4 + Q8) [pattern]", "+- r (Q2 + Q4 + Q8) [pattern]", "stage A", "-(3/2) Q1 [pattern]", "stage A", "stage A", "stage A", "-(5/4) Q7 [pattern]", "-2 Q8 [pattern]"};
kappaOverKappaC = Table[Module[{v = varpiMinusOm3[[p]]}, If[v == 0 al[1], "1", "1/(" <> StringRiffle[Table[If[v[[k]] == 0, Nothing, "Q" <> ToString[k] <> If[v[[k]] == 1, "", "^" <> ToString[v[[k]]]]], {k, 8}], " "] <> ")"]], {p, 9}];
Print["  corner      model arm           pos  weights   varpi (Dynkin)              varpi-om3                 kappa/kappaC            level  phase/pi    lambda*     Gamma"];
Do[Print["  ", StringPadRight[cornerNames[[p]], 11], StringPadRight[models[[p]], 6], StringPadRight[ToString[cornerArm[[p]]], 14], StringPadRight[ToString[cornerPos[[p]]], 5],
   StringPadRight[If[cornerPos[[p]] == 0, "(C)", ToString[{-2 cornerPos[[p]], 2 cornerPos[[p]] + 2}]], 10], StringPadRight[ToString[dynkinForm[[p]]], 28], StringPadRight[ToString[varpiMinusOm3[[p]]], 26],
   StringPadRight[kappaOverKappaC[[p]], 24], StringPadRight[ToString[levRec[[p]]], 7], StringPadRight[ToString[phases[[p]], InputForm], 12], StringPadRight[ToString[lamStar[[p]], InputForm], 12], gammaRatio[[p]]], {p, 9}];
skel = <|"note" -> "agent lr (lr-nodes.wls, 9 Oct 2026): the nine corners of the E8 Lambda-projection at large radius along X(t) = xi + t d, project labelling (chain 1-..-7, node 8 on 3, trivalent node 3, arms {2,1} A2, {4,5,6,7} A4, {8} A1). <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3); Q_k = e^{-<alpha_k, X>}; r = e^{-x3/2}; kappa_p = e^{<varpi_p, X>}, <varpi_p, X> = level t + i pi phaseOverPi exactly. Levels for the RECOMMENDED d = (2,1,1,2,1,1,1,3) (minimal <2 rho, d> = 1824 with pairwise distinct levels except the node pair; proof of optimality in the log) and for the E7-style d = (1,1,1,2,3,4,5,6). Models: A1 v^2 - v = lambda (lambda* = -1/4), A2 v^3 - v^2 + lambda = 0 (4/27), A3 v^4 - v^3 - lambda = 0 (-27/256), A4 v^5 - v^4 + lambda = 0 (256/3125; NEW, derived in lr-a4.wls as a prediction for the large-radius stage), C lambda = (1 - w3)(1 - Q3/w3) (lambda* = (1 -+ r)^2). Arm variables: e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; f1 = w7, f2 = Q7 w6/w7, f3 = Q7 Q6 w5/w6, f4 = Q7 Q6 Q5 w4/w5, f5 = Q7 Q6 Q5 Q4 w3/w4; g1 = w8, g2 = Q8 w3/w8. The McKay labels, c_p patterns and Puiseux orders are PREDICTIONS (E6/E7 patterns), not results; the lift integers N_b and the labels need the E8 track (stage 1).",
   "dRecommended" -> dRec, "dE7style" -> dE7style, "levelsRecommended" -> levRec, "levelsE7style" -> levelsOf[dE7style], "cost" -> <|"recommended" -> costOf[dRec], "E7style" -> costOf[dE7style]|>,
   "Km" -> Km, "KmE7style" -> KmE7, "gap2Alternative" -> <|"d" -> First[opt2], "cost" -> cmin2, "levels" -> levelsOf[First[opt2]]|>,
   "cheapestTwelve" -> Table[{adm[[j]], costs[[j]], levelsOf[adm[[j]]]}, {j, best}],
   "corners" -> Table[<|"corner" -> cornerNames[[p]], "model" -> models[[p]], "arm" -> cornerArm[[p]], "position" -> cornerPos[[p]],
       "weights" -> If[cornerPos[[p]] == 0, "C = E_3 pointwise fixed, N_C weight 2 nu", {-2 cornerPos[[p]], 2 cornerPos[[p]] + 2}],
       "varpi" -> varpi[[p]], "varpiDynkin" -> dynkinForm[[p]], "varpiMinusOm3" -> varpiMinusOm3[[p]], "kappaOverKappaC" -> kappaOverKappaC[[p]],
       "level" -> levRec[[p]], "levelE7style" -> levelsOf[dE7style][[p]], "phaseOverPi" -> phases[[p]], "cornerArm" -> cornerArmColl[[p]], "rootBeta" -> rootBeta[[p]],
       "modelRoots" -> modelRoots[[p]], "lambdaStar" -> lamStar[[p]], "logLambdaStarCanonical" -> logLamCan[[p]], "GammaRatio" -> gammaRatio[[p]],
       "Puiseux" -> puiseux[[p]], "cPattern" -> cPattern[[p]], "labelPatternMcKay" -> mckayPattern[[p]]|>, {p, 9}]|>;
Global`pkgPut[skel, lrDir <> "/data/e8-corners-skeleton.m"];
Print["  wrote data/e8-corners-skeleton.m"];
summaryExit[];
