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
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> True, "allverb" -> False|>;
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
(* steps156-a.wls -- agent c1-pre (lr8c1), stage C1 (E8 large radius): the EXACT identities behind Step 1 (the reduction) and the facts about
   the polynomial D used in Step 5.  Exact symbolic / integer arithmetic only.  The E8 port of E7's steps156-a.wls (lr7c1/c1-pre).
   A0  group data: Cart symmetric, fw = Cart^-1 with positive entries; the eight fundamental orbits (orbitRoot) are closed under the eight
       simple reflections, consist of distinct weights of one norm, and have the orbit sizes (so each is exactly W omega_i); 240 roots.
   A1  the bookkeeping identity e^{<omega, X'>} = e^{<omega_i, X>} Q^(omega_i - omega) w^(Cart . omega)  (so Y_i(X') = e^{<omega_i,X>} S_i(Q, w)),
       and omega_i - omega in Z_{>=0}^8 for all 881760 weights.
   A2  the Levi form S_i = s_i + R_i of agent lr: (a) the structure of R_1..R_8 (recomputed); (b) the identities for i = 1, 2, 4, 5, 6, 7, 8 BOUND
       BY SHA256 to their full-expansion proof in LR8/a1 (a1-levi.wls, logs a1-levi.log, a1-levi-B.log, data a1-levi-*.m); (c) S_3: NOT proved
       here (the Stanage task stanage/levi-S3; its script was validated on S_4 and the others locally, see stanage/levi-S3/README-TASK.txt).
   A3  Vieta: the arm variables are the roots of the three arm polynomials (cubic, quintic, quadratic); the inverse construction of w.
   A4  the frame monomials e^{<alpha_j, X'>}; the 14 positive roots of the Levi subsystem A2 + A4 + A1 <-> the 3 + 10 + 1 pairs of arm variables
       of one arm; the node monomial; each corner's wall (cornerArm, rootBeta of the corner table).
   A5  Lemma 0 data (heights of the omega_i, positivity of Cart^-1).
   A6  the degree of D in Lambda (<= 9, the Lambda^9 coefficient is the constant y_3^9-coefficient of Disc), D(0; t) != 0 for t > 0, the
       certified exact coefficient file (sha256 6d98e6c6, K, a_9 = -337500, D(Lambda; xi)), the ball file of the tracker (28904148, its source
       hash), F's e8-def.wl (eb9175cb), and the consistency a_9 = -1/prod_p lambda*_p with sum_p varpi_p = 2 rho.
   A7  the corner table (LR8/a1/e8-corners.m) against the brief, and its conventions (levels, phases, kappa, canonical logs, models, r).
   Controls: wrong fw; a perturbed R term; a wrong Vieta coefficient; a wrong frame monomial; a non-vacuous alpha_3 bound; a wrong level;
   a wrong lambda*; a wrong varpi; a non-constant row; a wrong A4 critical value. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre8-lib.wl"];
Print["steps156-a.wls   ", DateString[], "   folder ", c1Dir, "   ", $Version];

(* ======================= A0 ======================= *)
section["A0  group data and the fundamental orbits"];
chk["A0: Cart is symmetric, Cart . fw = 1, and every entry of fw = Cart^-1 is positive", Cart === Transpose[Cart] && Cart . fw === IdentityMatrix[8] && AllTrue[Flatten[fw], # > 0 &]];
chk["A0: the Dynkin diagram: node 3 is adjacent to 2, 4, 8; chain 1-2-3-4-5-6-7 (off-diagonal -1 exactly there)",
  Sort[Flatten[Position[Cart[[3]], -1]]] == {2, 4, 8} && Cart[[1, 2]] == -1 && Cart[[4, 5]] == -1 && Cart[[5, 6]] == -1 && Cart[[6, 7]] == -1 && Count[Flatten[Cart], -1] == 14];
reflAll[C_, j_] := C - Outer[Times, (C . Cart)[[All, j]], UnitVector[8, j]];     (* s_j in root coordinates: <c, alpha_j> = (Cart . c)_j *)
orbRes = Table[Module[{C = orbitOf[i], nrm, closed, distinct},
    nrm = Union[Table[C[[k]] . Cart . C[[k]], {k, Length[C]}]];
    distinct = Length[Union[C]] == Length[C];
    closed = AllTrue[Range[8], Function[j, Union[reflAll[C, j]] === Union[C]]];
    {Length[C], distinct, closed, nrm, MemberQ[C, fw[[i]]]}], {i, 8}];
Print["  {size, distinct, closed under s_1..s_8, norms, contains omega_i}: ", orbRes];
chk["A0: each generated orbit contains omega_i, is closed under the eight simple reflections and consists of distinct weights of one norm, with sizes 2160, 69120, 483840, 241920, 60480, 6720, 240, 17280 = |W|/|W_i| (stabilisers D7, A1xA6, A2xA4xA1, A4xA3, D5xA2, E6xA1, E7, A7): so it IS the orbit W omega_i",
  orbRes[[All, 1]] == orbitSizes && And @@ orbRes[[All, 2]] && And @@ orbRes[[All, 3]] && AllTrue[orbRes[[All, 4]], Length[#] == 1 &] && And @@ orbRes[[All, 5]] &&
   696729600/{322560, 10080, 1440, 2880, 11520, 103680, 2903040, 40320} == orbitSizes];
Module[{C = orbitOf[1], bad},
  bad = Join[Most[C], {C[[-1]] + UnitVector[8, 1]}];
  ctrl["A0: the closure test detects a set with one weight moved (orbit of omega_1, last weight + alpha_1)", ! AllTrue[Range[8], Function[j, Union[reflAll[bad, j]] === Union[bad]]]]];
rootsAll = orbitOf[7];
chk["A0: the orbit of omega_7 is the root system: 240 roots = posRoots u -posRoots (120 positive), the highest root marks = (2,4,6,5,4,3,2,3) = omega_7",
  Sort[rootsAll] === Sort[Join[posRoots, -posRoots]] && Length[posRoots] == 120 && marks == {2, 4, 6, 5, 4, 3, 2, 3} && fw[[7]] == marks &&
   AllTrue[posRoots, AllTrue[marks - #, # >= 0 &] &] && dd == {2, 1, 1, 2, 1, 1, 1, 3}];

(* ======================= A1 ======================= *)
section["A1  the orbit-sum bookkeeping identity"];
Module[{c = Array[cc, 8], y = Array[yy, 8]},
  (* <omega, X'> = <omega_i, X> - <omega_i - omega, X> + <omega, X' - X>, and <omega, X' - X> = (Cart . omega) . (fw . (x' - x)) since Cart^T fw = 1 *)
  chk["A1: (Cart . c) . (fw . y) = c . y for symbolic c, y (so e^{<omega, X' - X>} = w^(Cart . omega) with w_j = e^{<omega_j, X' - X>})", Expand[(Cart . c) . (fw . y) - c . y] === 0];
  ctrl["A1: with fw replaced by Transpose[Cart] the identity fails", Expand[(Cart . c) . (Transpose[Cart] . y) - c . y] =!= 0]];
chk["A1: omega_i - omega has non-negative integer root coordinates for every omega in W(omega_i), all 881760 weights (so S_i is a Laurent polynomial in w with coefficients in Z[Q])",
  AllTrue[Range[8], Function[i, Module[{m = ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitOf[i]}, AllTrue[Flatten[m], IntegerQ[#] && # >= 0 &]]]]];

(* ======================= A2 ======================= *)
section["A2  the Levi form: structure of R_i (recomputed); the identities bound by sha256 to LR8/a1; S_3 pending (Stanage)"];
crs = Table[CoefficientRules[Expand[leviR[i] /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]], {i, 8}];
cnt = Length /@ crs;
q3Pos = 7 + 1 + 3; wPos = 8;     (* exponent layout: 7 Levi symbols, wI (= 1/w3), Q_1..Q_8 *)
Print["  numbers of monomials of R_1..R_8: ", cnt, " (total ", Total[cnt], ")"];
chk["A2(a): R_1..R_8 have 61, 1312, 12133, 3854, 944, 158, 15, 311 monomials; each is a polynomial in (a1, a2, b1..b4, g, 1/w3, Q_1..Q_8) with nonzero integer coefficients",
  cnt == {61, 1312, 12133, 3854, 944, 158, 15, 311} && AllTrue[Range[8], PolynomialQ[Expand[leviR[#] /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]] &] &&
   AllTrue[Flatten[crs[[All, All, 2]]], IntegerQ[#] && # != 0 &]];
cCond = Table[Min[2 crs[[i, All, 1, q3Pos]] - crs[[i, All, 1, wPos]]], {i, 8}];
w3Range = Table[MinMax[-crs[[i, All, 1, wPos]]], {i, 8}];
Print["  w3-exponent ranges: ", w3Range, ";  min of 2 (Q3-exponent) + (w3-exponent): ", cCond];
chk["A2(a): every monomial of every R_i contains Q_3; 2 (Q3-exponent) + (w3-exponent) >= 1 (the C-corner condition; minimum 1 for each i); w3-exponents in {0..-2}, {0..-4}, {0..-6}, {0..-5}, {0..-4}, {0..-3}, {0..-2}, {0..-3}",
  AllTrue[Flatten[crs, 1], #[[1, q3Pos]] >= 1 &] && cCond == ConstantArray[1, 8] && w3Range == {{-2, 0}, {-4, 0}, {-6, 0}, {-5, 0}, {-4, 0}, {-3, 0}, {-2, 0}, {-3, 0}}];
Module[{bad = Expand[leviR[5] + Qv[3]^2 aS[1] gS/W3^4], cr},
  cr = CoefficientRules[Expand[bad /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]];
  ctrl["A2(a): R_5 + Q3^2 a1 g/w3^4 violates the C-corner condition (2 x 2 - 4 = 0 < 1): the test detects it", Min[2 cr[[All, 1, q3Pos]] - cr[[All, 1, wPos]]] < 1]];
chk["A2(a): the grade-0 parts of the stored S_i are s = (a1, a2, w3, b4, b3, b2, b1, g), i = 1..8 (so S_i = s_i + R_i with R_i of grade >= 1)",
  Expand[Table[Coefficient[leviS[i], gradeTag, 0], {i, 8}] - sOfI] === Table[0, {8}]];
(* (b) binding to LR8/a1 *)
a1Dir = projDir <> "/work/route2e8/lr8/a1";
bind = {{a1Dir <> "/scripts/a1-levi.wls", "b76da8b55a8c5a00042329a7a8169ce5840149b9a9c78ba3c2708aba27e31882"},
   {a1Dir <> "/scripts/a1-lib.wl", "0e36b587224ad174bbbbe9873b8b8ff4ee1eeadd9514cf3f9bce873e8b28f7f6"},
   {a1Dir <> "/logs/a1-levi.log", "ed5d963425e0299be4684556f0c1e3f47a3b12412f71e9a21437ec15e84b0cec"},
   {a1Dir <> "/logs/a1-levi-B.log", "cb2e01a19cc0748b59824acc0c8eab1eb735fa6a03cc6e24e95a588663036b78"},
   {a1Dir <> "/data/a1-levi-7-1-6-8.m", "dd7b1025445708d0dc8c130cbe255bc1644f24f273a169a55318aa93d9b5c06c"},
   {a1Dir <> "/data/a1-levi-5-2-4.m", "b70a4b0b3dc97e2f420d84a8baef17721a6440e35d1d909ce7fb4e5a621979d8"}};
Do[Print["  ", FileNameTake[b[[1]]], "  sha256 ", sha[b[[1]]]], {b, bind}];
chk["A2(b): LR8/a1's Levi proof files are the files of record (a1/REPORT.txt section 5: a1-levi.wls b76da8b5, a1-lib.wl 0e36b587; the r2 runs' logs and data dd7b1025, b70a4b0b)",
  AllTrue[bind, sha[#[[1]]] === #[[2]] &]];
logOK[txt_, orbs_, shas_] := StringContainsQ[txt, "ALL CHECKS PASSED"] && ! StringContainsQ[txt, RegularExpression["(?m)^FAIL"]] &&
   StringContainsQ[txt, "PASS  L2: S_i(Q, w) = s_i + R_i EXACTLY as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8] for the pilot orbits " <> ToString[orbs]] &&
   AllTrue[Range[8], StringContainsQ[txt, "e8-levi-" <> ToString[#] <> ".m -> " <> StringTake[shas[[#]], 16]] &];
Module[{logA = Global`pkgImport[a1Dir <> "/logs/a1-levi.log", "Text"], logB = Global`pkgImport[a1Dir <> "/logs/a1-levi-B.log", "Text"]},
  chk["A2(b): a1-levi.log (orbits 7, 1, 6, 8) and a1-levi-B.log (orbits 5, 2, 4) end with ALL CHECKS PASSED, contain no FAIL line, read the eight Levi files with the recorded sha256 prefixes, and contain the L2 PASS line of their orbits",
   logOK[logA, {7, 1, 6, 8}, leviSha] && logOK[logB, {5, 2, 4}, leviSha]];
  ctrl["A2(b): the log test with one wrong recorded sha256 (Levi file 3) fails", ! logOK[logA, {7, 1, 6, 8}, ReplacePart[leviSha, 3 -> StringReverse[leviSha[[3]]]]]];
  ctrl["A2(b): the log test asking for orbit 3 in a1-levi-B.log fails (S_3 was not run)", ! logOK[logB, {5, 2, 4, 3}, leviSha]]];
Module[{dA = Global`pkgGet[a1Dir <> "/data/a1-levi-7-1-6-8.m"], dB = Global`pkgGet[a1Dir <> "/data/a1-levi-5-2-4.m"], pil},
  pil = Join[dA["pilot"], dB["pilot"]];
  Print["  a1 data: orbit -> {identity, expanded terms, orbit terms, swell}: ", Table[i -> {pil[i]["identity"], pil[i]["expandedTerms"], pil[i]["orbitTerms"], pil[i]["swell"]}, {i, {1, 2, 4, 5, 6, 7, 8}}]];
  chk["A2(b): a1's data files record identity -> True with expanded terms = orbit terms = orbit size for i = 1, 2, 4, 5, 6, 7, 8 (the seven identities S_i = s_i + R_i, i != 3)",
   Sort[Keys[pil]] == {1, 2, 4, 5, 6, 7, 8} && AllTrue[{1, 2, 4, 5, 6, 7, 8}, pil[#]["identity"] === True && pil[#]["expandedTerms"] == pil[#]["orbitTerms"] == orbitSizes[[#]] &] &&
    ! KeyExistsQ[pil, 3]];
  chk["A2(b): S_3 is NOT among the identities of record (it is OPEN here; Stanage task)", ! KeyExistsQ[pil, 3]]];
Print["  A2(c): S_3 = w3 + R_3 (12134 monomials, 483840 orbit terms, swell 113721769) is OPEN here: Stanage task stanage/levi-S3 (README-TASK.txt)."];

(* ======================= A3 ======================= *)
section["A3  Vieta: the arm polynomials, and the inverse construction"];
Module[{a1w, a2w, b1w, b2w, b3w, b4w, gw, Ep, Fp, Gp},
  {a1w, a2w, b1w, b2w, b3w, b4w, gw} = levSyms /. leviToW;
  Ep = Expand[Times @@ (mu - eW)]; Fp = Expand[Times @@ (mu - fW)]; Gp = Expand[Times @@ (mu - gW)];
  chk["A3: prod (mu - e_i) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 (identity in mu, w, Q)", Expand[Ep - (mu^3 - a1w mu^2 + Qv[1] a2w mu - Qv[1]^2 Qv[2] wv[3])] === 0];
  chk["A3: prod (mu - f_i) = mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3",
   Expand[Fp - (mu^5 - b1w mu^4 + Qv[7] b2w mu^3 - Qv[7]^2 Qv[6] b3w mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] b4w mu - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] wv[3])] === 0];
  chk["A3: prod (mu - g_i) = mu^2 - g mu + Q8 w3", Expand[Gp - (mu^2 - gw mu + Qv[8] wv[3])] === 0];
  ctrl["A3: the quintic with Q7^3 Q6^3 Q5^2 Q4 w3 as constant term is wrong",
   Expand[Fp - (mu^5 - b1w mu^4 + Qv[7] b2w mu^3 - Qv[7]^2 Qv[6] b3w mu^2 + Qv[7]^3 Qv[6]^2 Qv[5] b4w mu - Qv[7]^3 Qv[6]^3 Qv[5]^2 Qv[4] wv[3])] =!= 0]];
(* inverse: arbitrary nonzero roots with the product relations; w from the roots; then the arm monomials of w return the roots *)
e3R = Qv[1]^2 Qv[2] WW/(E1 E2); f5R = Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] WW/(F1 F2 F3 F4); g2R = Qv[8] WW/G1;     (* the constant terms *)
wFromRoots = {wv[1] -> E1, wv[2] -> E1 E2/Qv[1], wv[3] -> WW, wv[4] -> F1 F2 F3 F4/(Qv[7]^3 Qv[6]^2 Qv[5]), wv[5] -> F1 F2 F3/(Qv[7]^2 Qv[6]), wv[6] -> F1 F2/Qv[7],
   wv[7] -> F1, wv[8] -> G1};
armRoots = {{E1, E2, e3R}, {F1, F2, F3, F4, f5R}, {G1, g2R}};
chk["A3: with w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3 f4/(Q7^3 Q6^2 Q5), w5 = f1 f2 f3/(Q7^2 Q6), w6 = f1 f2/Q7, w7 = f1, w8 = g1, w3 = w3, the arm monomials of w are (e1, e2, e3), (f1..f5), (g1, g2) (product relations: Vieta)",
  Together[({eW, fW, gW} /. wFromRoots) - armRoots] === {{0, 0, 0}, {0, 0, 0, 0, 0}, {0, 0}}];

(* ======================= A4 ======================= *)
section["A4  frame monomials and walls"];
frame = Table[(1/Qv[j]) Times @@ (Array[wv, 8]^Cart[[j]]), {j, 8}];      (* e^{<alpha_j, X'>} = (1/Q_j) prod_k w_k^Cart[j,k] *)
frameR = Together[frame /. wFromRoots];
claim = {E1/E2, E2/e3R, e3R f5R g2R/((Times @@ QQ) WW), F4/f5R, F3/F4, F2/F3, F1/F2, G1/g2R};
chk["A4: e^{<alpha_j, X'>} = e1/e2, e2/e3, e3 f5 g2/(Q1 ... Q8 w3), f4/f5, f3/f4, f2/f3, f1/f2, g1/g2 for j = 1..8", Together[frameR - claim] === Table[0, {8}]];
chk["A4: the node monomial is also w3^2/(Q3 w2 w4 w8)", Together[(frame[[3]] - wv[3]^2/(Qv[3] wv[2] wv[4] wv[8]))] === 0];
ctrl["A4: the inner-root node form without Q8 is wrong", Together[frameR[[3]] - e3R f5R g2R/((Times @@ Most[QQ]) WW)] =!= 0];
Module[{levi = Select[posRoots, #[[3]] == 0 &], pairs, mons, matched},
  pairs = Flatten[Table[{a, i, j}, {a, 3}, {i, Length[armRoots[[a]]]}, {j, i + 1, Length[armRoots[[a]]]}], 2];
  mons = Together[Times @@ (frameR^#)] & /@ levi;
  matched = Table[Select[pairs, Together[mons[[k]] - armRoots[[#[[1]], #[[2]]]]/armRoots[[#[[1]], #[[3]]]]] === 0 &], {k, Length[levi]}];
  chk["A4: the 14 positive roots of the Levi subsystem A2 + A4 + A1 (alpha_3-coordinate 0) correspond bijectively to the 3 + 10 + 1 pairs i < j of arm variables of one arm, with e^{<beta, X'>} = x_i/x_j",
   Length[levi] == 14 && AllTrue[matched, Length[#] == 1 &] && Sort[Flatten[matched, 1]] === Sort[pairs]]];
(* each corner's wall: cornerArm (a double root of the arm polynomial, or the node condition) is the wall of rootBeta *)
Module[{wallOf = <|"a1" -> 1, "a2" -> 2, "a3" -> 3, "a4" -> 4, "a5" -> 5, "a6" -> 6, "a7" -> 7, "a8" -> 8|>,
   pairOf = <|"E2&E1" -> {E2, e3R}, "p1" -> {E1, E2}, "E4&E5" -> {F4, f5R}, "E5&E6" -> {F3, F4}, "E6&E7" -> {F2, F3}, "p7" -> {F1, F2}, "p8" -> {G1, g2R}|>,
   armTxt = <|"E2&E1" -> "e2 = e3", "p1" -> "e1 = e2", "E4&E5" -> "f4 = f5", "E5&E6" -> "f3 = f4", "E6&E7" -> "f2 = f3", "p7" -> "f1 = f2", "p8" -> "g1 = g2"|>},
  chk["A4: for the seven arm corners the corner condition (cornerArm of the table) x_i = x_j is e^{<rootBeta, X'>} = x_i/x_j = 1, a reflection wall (E2&E1 a2, p1 a1, E4&E5 a4, E5&E6 a5, E6&E7 a6, p7 a7, p8 a8)",
   AllTrue[Keys[pairOf], cor[#]["cornerArm"] === armTxt[#] && Together[frameR[[wallOf[cor[#]["rootBeta"]]]] - pairOf[#][[1]]/pairOf[#][[2]]] === 0 &]];
  chk["A4: for C-, C+ the corner condition is the node wall alpha_3 (rootBeta a3): e^{<alpha_3, X'>} = 1 iff w3^2 = Q3 w2 w4 w8", cor["C-"]["rootBeta"] === "a3" && cor["C+"]["rootBeta"] === "a3"];
  ctrl["A4: the E4&E5 pair (f4, f5) is NOT the wall of alpha_5", Together[frameR[[5]] - F4/f5R] =!= 0]];

(* ======================= A5 ======================= *)
section["A5  Lemma 0 data (the character family equals the orbit-sum family)"];
Module[{ht = Total /@ fw},
  Print["  heights of omega_1..omega_8: ", ht];
  chk["A5: ht(omega_i) = 46, 91, 135, 110, 84, 57, 29, 68; omega_3 has the largest height, so a dominant weight with a nonzero omega_3-coefficient has height >= 135 > ht(omega_i), i != 3 (fw > 0)",
   ht == {46, 91, 135, 110, 84, 57, 29, 68} && Max[Delete[ht, 3]] < ht[[3]] && AllTrue[Flatten[fw], # > 0 &]]];

(* ======================= A6 ======================= *)
section["A6  the polynomial D: degree, leading coefficient, D(0; t), the certified coefficient files, F's definition"];
twoRho = Total[posRoots];
Print["  2 rho (root coordinates) = ", twoRho, ";  (omega_i)_3 = ", fw[[All, 3]]];
chk["A6: 2 rho = sum of the 120 positive roots = 2 (omega_1 + ... + omega_8) = (92, 182, 270, 220, 168, 114, 58, 136)", twoRho == 2 Total[fw] && twoRho == {92, 182, 270, 220, 168, 114, 58, 136}];
chk["A6: (2 rho)_3 = 270 and (omega_i)_3 = (10, 20, 30, 24, 18, 12, 6, 15) >= 6: every monomial y^n of Disc (n . omega <= 2 rho) has 30 n_3 <= 270, so n_3 <= 9, with n_3 = 9 only for n = 9 e_3",
  twoRho[[3]] == 270 && fw[[All, 3]] == {10, 20, 30, 24, 18, 12, 6, 15} && Min[Delete[fw[[All, 3]], 3]] >= 1 && Quotient[270, fw[[3, 3]]] == 9 && Mod[270, fw[[3, 3]]] == 0];
ctrl["A6: the alpha_3-bound is not vacuous: n = 9 e_3 + e_7 violates it (270 + 6 > 270)", 9 fw[[3, 3]] + fw[[7, 3]] > twoRho[[3]]];
chk["A6: <beta, d> = beta . dd >= 1 for every positive root (so |e^{<beta, X(t)>}| = e^{t beta.dd} != 1 for t != 0 and D(0; t) = Delta(X(t)) != 0)", Min[posRoots . dd] == 1];
chk["A6: <2 rho, d> = 1824 = K_0 = levelsSum of the corner table", twoRho . dd == 1824 && corTab["conventions"]["levelsSum"] == 1824];
coefFile = projDir <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/data/e8-coef.m";
needSha[coefFile, "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1", "exact coefficients of D (F's copy of the e8-coef run 1)"];
cf = Global`pkgGet[coefFile];
chk["A6: K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0): a_m(t) = sum_{|k| <= K_m} b_{m,k} e^{k t}; layout (2 K_m + 1) x 32 integers (power basis zeta120^l, l = 0..31); dd as the path",
  cf["K"] == {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0} && cf["dd"] == dd && cf["mode"] === "FULL" &&
   AllTrue[Range[10], Dimensions[cf["coords"][[#]]] == {2 cf["K"][[#]] + 1, 32} && MatrixQ[cf["coords"][[#]], IntegerQ] &]];
chk["A6: row m = 9 of the exact coefficients is the single coordinate vector -337500 e_1 at k = 0: a_9(t) = -337500 for all t (crt.log:34, re-read here)",
  cf["coords"][[10]] === {UnitVector[32, 1] (-337500)}];
ctrl["A6: row m = 8 is NOT constant in t (some coefficient with k != 0 is nonzero)", Count[cf["coords"][[9]], v_ /; v =!= ConstantArray[0, 32]] > 1];
Module[{atXi = Table[Total[cf["coords"][[m + 1]]], {m, 0, 9}], target},
  (* at t = 0: q = 1, a_m(0) = sum_k b_{m,k}; each must be a rational integer (coordinate vector c e_1) *)
  target = CoefficientList[337500 (2 - lam)^5 (2 + lam)^4, lam];
  chk["A6: D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4: the sum over k of the coordinate vectors of row m is target_m e_1, m = 0..9 (crt.log:38, re-done here)",
   atXi === Table[UnitVector[32, 1] target[[m + 1]], {m, 0, 9}]];
  ctrl["A6: the target with the exponents exchanged, 337500 (2 - Lambda)^4 (2 + Lambda)^5, is not matched", atXi =!= Table[UnitVector[32, 1] CoefficientList[337500 (2 - lam)^4 (2 + lam)^5, lam][[m + 1]], {m, 0, 9}]]];
(* consistency (not used in the proof): K_m (sharp: crt.log check (6)) is the sum of the 9 - m largest levels, as the Newton polygon of
   D(Lambda; t) = a_9 prod (Lambda - u_b(t)) with |u_b| ~ e^{L_b t} requires *)
Module[{lv = Sort[Values[levTab], Greater]},
  chk["A6: K_m = sum of the (9 - m) largest levels of the corner table, m = 0..9 (K_8 = 210, K_7 = 210 + 206, ..., K_0 = 1824)", cf["K"] == Table[Total[Take[lv, 9 - m]], {m, 0, 9}]];
  ctrl["A6: with the level of p1 changed from 204 to 205 the K_m do not match", cf["K"] =!= Table[Total[Take[Sort[ReplacePart[lv, Position[lv, 204][[1]] -> 205], Greater], 9 - m]], {m, 0, 9}]]];
Clear[cf];
(* the CRT log of the coefficient bundle (cited by the brief as crt.log:34) and the hand source of the analogue of lem:E6Isamedisc (a) *)
crtLog = projDir <> "/cluster/e8-run1/e8-coef/logs/crt.log";
plNotes = projDir <> "/work/route2e8/lr8/pl/PL-E8-notes.txt";
needSha[crtLog, "f4720a28268058384973e913015bc639677e55885ecdb47a13ac0ddd5d18a5e0", "CRT log of the bundle e8-coef run 1"];
needSha[plNotes, "7448dfcc86b84e8f5e13830e540e68ed13509e04a6acb48bf037b109167645ea", "E8 PL notes (lem:E8Icover)"];
Module[{lines = StringSplit[Global`pkgImport[crtLog, "Text"], "\n"], pl = Global`pkgImport[plNotes, "Text"]},
  chk["A6: crt.log line 34 reads PASS (3) a_9 = -337500 exactly (k = 0 only, ...), line 38 the D(Lambda; xi) identity; the log ends ALL CHECKS PASSED with 29 checks, 4 of 4 controls",
   StringStartsQ[lines[[34]], "PASS  (3) a_9 = -337500 exactly (k = 0 only"] && StringStartsQ[lines[[38]], "PASS  (5) D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4 exactly"] &&
    StringContainsQ[Last[Select[lines, StringTrim[#] =!= "" &]], "ALL CHECKS PASSED"] && AnyTrue[lines, StringContainsQ[#, "checks: 29 passed, 0 failed;  controls: 4 of 4 detected"] &]];
  chk["A6: PL-E8-notes.txt (7448dfcc) contains LEMMA 1.4 (lem:E8Icover) with part (a) (fibre = one W-orbit, D(Lambda; X) = Delta(X'), Lambda in Crit(X) iff the fibre meets a wall) and 1.2 (the path off the walls)",
   StringContainsQ[pl, "LEMMA 1.4 (lem:E8Icover, the family as a W-covering)"] && StringContainsQ[pl, "D(Lambda; X) = Delta(X') on it; Lambda in Crit(X) iff the fibre meets a wall"] &&
    StringContainsQ[pl, "1.2 The path is off the walls [HAND]"]]];
(* the tracker's ball file and F's definitions file (read as data / text, never run) *)
ballFile = projDir <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-coef.m";
defFile = projDir <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/e8-def.wl";
needSha[ballFile, "28904148a9ab99eb275b8da979e90cc535f95e17c3bbf702c2a4e0a3341d7738", "tracker coefficient balls (F)"];
needSha[defFile, "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938", "tracker definitions e8-def.wl (F; read as text)"];
Module[{bf = Global`pkgGet[ballFile], txt = Global`pkgImport[defFile, "Text"]},
  chk["A6: the ball file has deg 9, step 1, the same K, a_9 = the ball {-337500, 0}, and sourceHash = the exact file 6d98e6c6 (the containment of every exact coefficient in its ball: e8-coefballs.wls, d1 tracker-REPORT section 2, 14 PASS)",
   bf["deg"] == 9 && bf["step"] == 1 && bf["K"] == {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0} && bf["B"][[10]] === {{-337500, 0}} &&
    bf["sourceHash"] === "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1" && Length /@ bf["B"] == bf["K"] + 1];
  chk["A6: F's e8-def.wl defines D(Lambda; t) = -337500 prod_b (Lambda - u_b(t)), a_m(t) = sum_{|k| <= K_m} B_{m,k} e^{k t}, the same K, D(Lambda; 0) = -337500 (Lambda - 2)^5 (Lambda + 2)^4, nine labels",
   StringContainsQ[txt, "D(Lambda; t) = -337500 prod_b (Lambda - u_b(t))"] && StringContainsQ[txt, "a_m(t) = sum_{|k| <= K_m} B_{m,k} e^{k t}"] &&
    StringContainsQ[txt, "K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0)"] && StringContainsQ[txt, "D(Lambda; 0) = -337500 (Lambda - 2)^5 (Lambda + 2)^4"] &&
    StringContainsQ[txt, "{1, 2, 2', 3, 3', 4, 4', 5, 6}"]]];
(* consistency: sum_p varpi_p = 2 rho and a_9 = -1/prod lambda*_p (r = 0); via Steps 3-5 this gives a_9 independently of the certificate *)
Module[{vs = cor[#]["varpi"] & /@ cornerNames, prodLam},
  chk["A6: sum over the nine corners of varpi_p = 2 rho (root coordinates), so prod_p kappa_p = e^{<2 rho, X>}", Total[vs] == twoRho];
  prodLam = Times @@ ((cor[#]["lambdaStar"] & /@ cornerNames) /. Global`r -> 0);
  Print["  prod_p lambda*_p at r = 0: ", prodLam];
  chk["A6: prod_p lambda*_p (r = 0) = 1/337500, so -1/prod lambda* = -337500 = a_9 (Delta(X(t)) = e^{<2 rho, X(t)>} prod_{beta>0} (1 - e^{-<beta, X(t)>})^2, 120 positive roots, and D(0; t) = a_9 (-1)^9 prod_b u_b)",
   prodLam == 1/337500 && -1/prodLam == -337500];
  ctrl["A6: with lambda*_{p7} = -256/3125 the consistency fails", -1/(prodLam (-1)) =!= -337500];
  ctrl["A6: with varpi_{p7} replaced by varpi_{E6&E7} the sum is not 2 rho", Total[ReplacePart[vs, 8 -> cor["E6&E7"]["varpi"]]] =!= twoRho]];

(* ======================= A7 ======================= *)
section["A7  the corner table: entries and conventions"];
rr = Global`r;
brief = <|"C-" -> {"6", "C", 199, (1 - rr)^2, -rr (Qv[2] + Qv[4] + Qv[8]), 5/2},
   "C+" -> {"1", "C", 199, (1 + rr)^2, rr (Qv[2] + Qv[4] + Qv[8]), 5/2},
   "E2&E1" -> {"4'", "A1", 200, -1/4, -Qv[1]/2 - 2 Qv[2], 2}, "p1" -> {"2'", "A2", 204, 4/27, -3 Qv[1]/2, 3},
   "E4&E5" -> {"5", "A1", 201, -1/4, -2 Qv[4] - Qv[5]/2, 2}, "E5&E6" -> {"4", "A2", 203, 4/27, -3 Qv[5]/2 - 2 Qv[6]/3, 2},
   "E6&E7" -> {"3", "A3", 206, -27/256, -4 Qv[6]/3 - 3 Qv[7]/4, 2}, "p7" -> {"2", "A4", 210, 256/3125, -5 Qv[7]/4, 2},
   "p8" -> {"3'", "A1", 202, -1/4, -2 Qv[8], 4}|>;
chk["A7: the corner table of the brief (label, model, L_p, lambda*, c_p, g_p) equals LR8/a1/e8-corners.m in all nine rows",
  AllTrue[cornerNames, Module[{c = cor[#], b = brief[#]}, c["label"] === b[[1]] && c["model"] === b[[2]] && c["level"] === b[[3]] &&
      Expand[c["lambdaStar"] - b[[4]]] === 0 && Expand[c["c"] - b[[5]]] === 0 && c["g"] === b[[6]]] &]];
chk["A7: L_p = <varpi_p, d> = varpi . dd and phaseOverPi = -(varpi . marks)/60, i.e. <varpi_p, X(t)> = L_p t + i pi phaseOverPi exactly",
  AllTrue[cornerNames, cor[#]["level"] == cor[#]["varpi"] . dd && cor[#]["phaseOverPi"] == -(cor[#]["varpi"] . marks)/60 &]];
chk["A7: varpi_p - omega_3 is as stored, with non-negative coordinates, and kappa_p/kappa_C = Q^-(varpi_p - omega_3)",
  AllTrue[cornerNames, cor[#]["varpiMinusOm3"] == cor[#]["varpi"] - fw[[3]] && AllTrue[cor[#]["varpiMinusOm3"], # >= 0 &] &&
      Together[cor[#]["kappaOverKappaC"] - 1/(Times @@ (QQ^cor[#]["varpiMinusOm3"]))] === 0 &]];
chk["A7: exp(logLambdaStarCanonical) = lambda*_p exactly for all nine corners (A1: i pi - log 4, A2: -log(27/4), A3: i pi - log(256/27), A4: -log(3125/256), C: 2 Log(1 -+ r))",
  AllTrue[cornerNames, Together[Exp[cor[#]["logLambdaStarCanonical"]] - cor[#]["lambdaStar"]] === 0 &]];
Module[{lam, v},
  chk["A7: lambda* is the critical value of the model: disc_v of v^2 - v - lam, v^3 - v^2 + lam, v^4 - v^3 - lam, v^5 - v^4 + lam vanishes at -1/4, 4/27, -27/256, 256/3125",
   (Discriminant[v^2 - v - lam, v] /. lam -> -1/4) == 0 && (Discriminant[v^3 - v^2 + lam, v] /. lam -> 4/27) == 0 &&
    (Discriminant[v^4 - v^3 - lam, v] /. lam -> -27/256) == 0 && (Discriminant[v^5 - v^4 + lam, v] /. lam -> 256/3125) == 0];
  chk["A7: A_n critical values (-1)^n n^n/(n+1)^(n+1): -1/4, 4/27, -27/256, 256/3125", Table[(-1)^n n^n/(n + 1)^(n + 1), {n, 4}] == {-1/4, 4/27, -27/256, 256/3125}];
  ctrl["A7: lambda = -256/3125 is not a critical value of v^5 - v^4 + lam", (Discriminant[v^5 - v^4 + lam, v] /. lam -> -256/3125) != 0]];
Module[{W, r0},
  chk["A7: the node model (1 - w3)(1 - Q3/w3) at Q3 = r^2 has the critical points w3 = +-r with values (1 - r)^2 (C-) and (1 + r)^2 (C+)",
   Together[(D[(1 - W) (1 - r0^2/W), W] /. W -> r0)] === 0 && Together[(D[(1 - W) (1 - r0^2/W), W] /. W -> -r0)] === 0 &&
    Expand[((1 - W) (1 - r0^2/W) /. W -> r0) - (1 - r0)^2] === 0 && Expand[((1 - W) (1 - r0^2/W) /. W -> -r0) - (1 + r0)^2] === 0]];
Module[{tt, xk, Qk, r0},
  xk = -2 Pi I marks/120 + dd tt; Qk = Exp[-xk]; r0 = Exp[-xk[[3]]/2];
  chk["A7: x_3 = t - i pi/10, Q_k = e^{i pi marks_k/60} e^{-dd_k t}, |Q_k| = s^(2 dd_k), r = e^{-x_3/2} = e^{i pi/20} e^{-t/2}, r^2 = Q_3 (arg r = pi/20: the node plateau of LR8/a2)",
   Simplify[xk[[3]] - (tt - I Pi/10)] === 0 && Simplify[Qk - Exp[I Pi marks/60] Exp[-dd tt]] === Table[0, {8}] && Simplify[r0 - Exp[I Pi/20] Exp[-tt/2]] === 0 && Simplify[r0^2 - Qk[[3]]] === 0]];
chk["A7: label <-> corner map (cornerOfLabel) is the inverse of the table's labels; tracker order {1, 2, 2', 3, 3', 4, 4', 5, 6}",
  AllTrue[cornerNames, cornerOfLabel[labelOf[#]] === # &] && corTab["conventions"]["trackerOrder"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];
chk["A7: the levels are 199 (C-, C+), 200, 204, 201, 203, 206, 210, 202, pairwise distinct apart from the C pair; FIVE gap-1 level pairs (199,200), (200,201), (201,202), (202,203), (203,204)",
  Values[levTab] == {199, 199, 200, 204, 201, 203, 206, 210, 202} && Length[Union[Values[levTab]]] == 8 &&
   Select[Subsets[Union[Values[levTab]], {2}], Abs[Subtract @@ #] == 1 &] == {{199, 200}, {200, 201}, {201, 202}, {202, 203}, {203, 204}}];
ctrl["A7: with E4&E5 on level 200 the levels are not pairwise distinct off the C pair", Length[Union[Values[ReplacePart[levTab, Key["E4&E5"] -> 200]]]] != 8];
summaryExit[];
