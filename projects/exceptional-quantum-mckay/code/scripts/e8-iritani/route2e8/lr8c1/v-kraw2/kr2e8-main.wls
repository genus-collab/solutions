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
(* kr2e8-main.wls -- agent v-kraw2 (E8 large radius, stage C1, workflow lr8c1), 15 Oct 2026.
   INDEPENDENT CERTIFIED CONFIRMATION, PART 2: CONTAINMENT.  The E8 port of the E7 role's kr2-main.wls (P/work/route2e7/lr7c1/v-kraw2).
   For each tested time t in {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20} (all >= t0 = 5) and each of the nine labels b, certify that the
   Krawczyk square X_b(t) of part 1 (v-kraw/data/kraw-squares.m: it contains exactly one zero of D(e^l; t), simple, l = principal log,
   under part 1's H1) lies in
        ell1_b(t) + 2 pi i N + closed disc(0, E_b(t))
   for an integer N, with ell1_b and E_b of the assembly c1-asm/data/e8-enclosures-t5.m.  Then exp(X_b(t)) lies in
   D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))).  Exact rational interval arithmetic only (kr2e8-lib.wl).
   Sections: A inputs; B conventions and ell1 against LR8/a1 (exact); C containment (certified) and the cross-check with part 1's
             certified theta bounds; D controls (must fail); I information (not pass/fail); S numerical sanity (NOT part of the proof);
             O output data/kr2e8-containment.m.
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 kr2e8-main.wls > logs/kr2e8-main.log 2>&1 *)

here = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{here, "kr2e8-lib.wl"}]];
proj = Global`pkgVProj;
inDir = FileNameJoin[{here, "in"}];
outFile = FileNameJoin[{here, "data", "kr2e8-containment.m"}];
clock0 = AbsoluteTime[];
Print["kr2e8-main.wls (agent v-kraw2, E8: containment of the part-1 Krawczyk squares in the C1 enclosures)  ", DateString[]];
Print["folder ", here, ";  rounding grid 2^-", kbits, ";  series truncation <= 2^-", kbits + 20];
Print["sha256 of this script: ", IntegerString[Global`pkgFileHash[First[$ScriptCommandLine], "SHA256"], 16, 64], ";  kr2e8-lib.wl: ",
  IntegerString[Global`pkgFileHash[FileNameJoin[{here, "kr2e8-lib.wl"}], "SHA256"], 16, 64]];

nPass = 0; nFail = 0; nCtrl = 0; nCtrlOK = 0; failList = {};
chk[name_, cond_] := If[TrueQ[cond], nPass++; Print["PASS  ", name], nFail++; AppendTo[failList, name]; Print["FAIL  ", name]];
ctrl[name_, detected_] := (nCtrl++;
   If[TrueQ[detected], nCtrlOK++; Print["CONTROL detected:  ", name],
    nFail++; AppendTo[failList, "control: " <> name]; Print["FAIL  CONTROL NOT DETECTED:  ", name]]);
info[x__] := Print["      ", x];
section[x_] := Print["\n==== ", x];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sf[x_, d_ : 6] := Module[{y = N[Abs[x], d + 12], ex, m},
   If[y == 0, "0", ex = Floor[Log10[y]]; m = y/10^ex;
    StringJoin[If[TrueQ[x < 0], "-", ""], ToString[NumberForm[m, {d, d - 1}]], "e", ToString[ex]]]];
sfix[x_, d_] := If[TrueQ[Abs[N[x]] >= 10^-3], ToString[NumberForm[N[x, d + 12], {d + 3, d}]], sf[x, 4]];
evalEll[expr_] := Catch[evC[expr], kr2fail, Function[{val, tag}, Print["      EVALUATION REFUSED: ", Short[val, 4]]; $Failed]];

(* ======================================================================================================================== *)
section["A  inputs: frozen copies in in/ (sha256 pinned to the producing agents' own lists), LR8/a1 read in place"];
pinned = {
   {"kraw-squares.m", "a8733d32fad15fc379bf34c3df2dad104dc2326b059cfc2059e8ee2d5794cfd3", "v-kraw REPORT section 4"},
   {"e8-enclosures-t5.m", "40a067c1ffcb3c64277533b0cfa165b3ea324983017394d6c1ee9eb000e60e15", "c1-asm SHA256SUMS.txt"},
   {"e8-enclosures-compact-t5.m", "38f9b1b0cdb99de5ac0a751a9032e28347d55eb2c89a97e1bd36ac91a23d2b0c", "c1-asm SHA256SUMS.txt"},
   {"corner/enc-Cminus.m", "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-Cplus.m", "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E2E1.m", "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p1.m", "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E4E5.m", "a9630c0b65120eb33d76e97c2bc8f35a31dc6b1e7c82a673867a52e6b152f683", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E5E6.m", "67e5e9d3087abe731af2190637753071b46807e048c1e862669f04c0fce70eb5", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p7.m", "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p8.m", "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291", "c1-asm final/SHA256-final.txt"},
   {"asm8-c.log", "df3c745caff061f6ac3fb67fe54afee86cef8d1a9514aca5f46adeb772d21ffb", "c1-asm SHA256SUMS.txt (numerical sanity only)"}};
Do[chk["in/" <> pp[[1]] <> " has the pinned sha256 " <> StringTake[pp[[2]], 16] <> "... (" <> pp[[3]] <> ")",
   sha[FileNameJoin[{inDir, pp[[1]]}]] === pp[[2]]], {pp, pinned}];
lr8File = proj <> "/work/route2e8/lr8/a1/e8-corners.m";
lr8LibFile = proj <> "/work/route2e8/lr8/a1/scripts/a1-lib.wl";
lr8CLibFile = proj <> "/work/route2e8/lr8/a1/scripts/a1-corner-lib.wl";
gdFile = proj <> "/scripts/data/e8/e8-group-data.m";
chk["PROJECT/work/route2e8/lr8/a1/e8-corners.m (THE corner table) has the sha256 05571af18a312225... (pinned by the brief, v-kraw and c1-asm)",
  sha[lr8File] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
chk["PROJECT/scripts/data/e8/e8-group-data.m has the sha256 4a1066735fd39e54... (LR8/a1's group data, pinned by c1-asm)",
  sha[gdFile] === "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"];
chk["LR8/a1's libraries read for the conventions have the sha256 recorded at the start of this check: a1-lib.wl 0e36b587..., a1-corner-lib.wl 9eb3695d...",
  sha[lr8LibFile] === "0e36b587224ad174bbbbe9873b8b8ff4ee1eeadd9514cf3f9bce873e8b28f7f6" &&
   sha[lr8CLibFile] === "9eb3695db5870bf8cbca923793d7b69afa3dadce36445cd8198910d71087e978"];
sq = Global`pkgGet[FileNameJoin[{inDir, "kraw-squares.m"}]];
asm = Global`pkgGet[FileNameJoin[{inDir, "e8-enclosures-t5.m"}]];
cmp = Global`pkgGet[FileNameJoin[{inDir, "e8-enclosures-compact-t5.m"}]];
lr8 = Global`pkgGet[lr8File];
gd = Global`pkgGet[gdFile];
lr8c = lr8["corners"];
cornerFileOf = <|"C-" -> "enc-Cminus.m", "C+" -> "enc-Cplus.m", "E2&E1" -> "enc-E2E1.m", "p1" -> "enc-p1.m",
   "E4&E5" -> "enc-E4E5.m", "E5&E6" -> "enc-E5E6.m", "E6&E7" -> "enc-E6E7.m", "p7" -> "enc-p7.m", "p8" -> "enc-p8.m"|>;
cf = Association[Table[cn -> Global`pkgGet[FileNameJoin[{inDir, "corner", cornerFileOf[cn]}]], {cn, Keys[cornerFileOf]}]];
labels = asm["labels"]; cornerOf = asm["cornerOfLabel"]; times = sq["times"]; t0 = asm["t0"]; s0 = asm["s0"];
chk["the assembly: t0 = 5, s0 = 41043/500000, labels {6, 1, 4', 2', 5, 4, 3, 2, 3'}, nine bounds entries",
  t0 === 5 && s0 === 41043/500000 && labels === {"6", "1", "4'", "2'", "5", "4", "3", "2", "3'"} && Sort[Keys[asm["bounds"]]] === Sort[labels]];
chk["the assembly's nine bounds entries name as their source exactly the nine pinned corner files (sha256 equal to the pins above)",
  AllTrue[labels, Function[lb, With[{src = asm["bounds"][lb]["source"], pin = SelectFirst[pinned, #[[1]] === "corner/" <> cornerFileOf[cornerOf[lb]] &]},
      src["sha256"] === pin[[2]] && StringEndsQ[src["file"], cornerFileOf[cornerOf[lb]]]]]]];
info["statement status recorded in the assembly: ", asm["statementStatus"], ";  S_3: ", asm["S3"]["status"]];
info["corner files' status fields (informational; the files are bound by sha256): ",
  StringRiffle[Table[cn <> " " <> ToString[cf[cn]["status"]], {cn, Keys[cornerFileOf]}], ", "]];
chk["no corner is pending: all nine corner files carry status CERTIFIED-LOCAL and all nine labels have an Epoly (none PENDING-STANAGE)",
  AllTrue[Keys[cornerFileOf], cf[#]["status"] === "CERTIFIED-LOCAL" &] && AllTrue[labels, PolynomialQ[asm["bounds"][#]["Epoly"], s] &]];
chk["the tested times of part 1 are {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20}: all >= t0 = 5", times === {5, 21/4, 11/2, 6, 7, 8, 10, 12, 15, 20} && AllTrue[times, # >= t0 &]];
chk["certified: e^{-t/2} <= s0 at every tested t (upper end of the enclosure of e^{-t/2}), so the C1 bounds apply there",
  AllTrue[times, TrueQ[iHi[expRat[-#/2]] <= s0] &]];
chk["the squares file: corners = the nine corners of LR8/a1, labelOf = LR8/a1's labels, and it names the corner table 05571af1",
  Sort[sq["corners"]] === Sort[Keys[lr8c]] && AllTrue[Keys[lr8c], sq["labelOf"][#] === lr8c[#]["label"] &] &&
   sq["cornerTable"] === "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"];
sqOK = Flatten[Table[Module[{en = sq["squares"][tv][cn]},
     {en["corner"] === cn, en["label"] === lr8c[cn]["label"], en["level"] === lr8c[cn]["level"], en["krawczyk"] === True,
      AllTrue[Join[en["reL"], en["imL"]], exactRatQ], TrueQ[en["reL"][[1]] < en["reL"][[2]]], TrueQ[en["imL"][[1]] < en["imL"][[2]]],
      TrueQ[en["imL"][[1]] > -iLo[piIv]], TrueQ[en["imL"][[2]] < iLo[piIv]]}], {tv, times}, {cn, Keys[cornerFileOf]}]];
chk["the 90 squares: corner, label and level as in LR8/a1's table, Krawczyk flag True, exact rational ends with lo < hi, and -pi < Im < pi (certified with this check's own pi enclosure: the stored root is the principal log)",
  Length[sqOK] == 90*9 && AllTrue[sqOK, TrueQ]];
chk["(exact) part 1's pi bounds {piLo, piHi} and this check's Machin enclosure of pi intersect (two independent enclosures of pi)",
  With[{pb = sq["piBounds"]}, exactRatQ[pb[[1]]] && exactRatQ[pb[[2]]] && pb[[1]] <= iHi[piIv] && iLo[piIv] <= pb[[2]]]];

(* ======================================================================================================================== *)
section["B  the ell1_b and the conventions of the assembly against LR8/a1 (exact symbolic checks)"];
chk["labels, cornerOfLabel, trackerOrder: assembly = compact file = LR8/a1 (cornerOfLabel, conventions trackerOrder)",
  Sort[labels] === Sort[Keys[lr8["cornerOfLabel"]]] && asm["cornerOfLabel"] === lr8["cornerOfLabel"] &&
   asm["trackerOrder"] === lr8["conventions"]["trackerOrder"] && cmp["labels"] === labels && cmp["cornerOfLabel"] === lr8["cornerOfLabel"] &&
   cmp["trackerOrder"] === lr8["conventions"]["trackerOrder"] && cmp["orderByModulus"] === asm["orderByModulus"] &&
   AllTrue[Keys[lr8c], lr8["cornerOfLabel"][lr8c[#]["label"]] === # &]];
fieldPairs = {{"corner", "corner"}, {"label", "label"}, {"model", "model"}, {"arm", "arm"}, {"varpi", "varpi"}, {"level", "level"},
   {"phaseOverPi", "phaseOverPi"}, {"lamstar", "lambdaStar"}, {"logLamStarCan", "logLambdaStarCanonical"}, {"c", "c"}, {"g", "g"},
   {"remainderLead", "remainderLead"}};
Do[With[{ab = asm["bounds"][lb], ee = lr8c[cornerOf[lb]]},
   chk["label " <> lb <> " (" <> cornerOf[lb] <> "): the assembly's corner, label, model, arm, varpi, level, phaseOverPi, lamstar, logLamStarCan, c, g, remainderLead are identical (===) to LR8/a1's; so are the compact file's level, phaseOverPi, logLamStarCan, c, g, remainderLead",
    AllTrue[fieldPairs, ab[#[[1]]] === ee[#[[2]]] &] &&
     cmp["level"][lb] === ee["level"] && cmp["phaseOverPi"][lb] === ee["phaseOverPi"] && cmp["logLamStarCan"][lb] === ee["logLambdaStarCanonical"] &&
     cmp["c"][lb] === ee["c"] && cmp["g"][lb] === ee["g"] && cmp["remainderLead"][lb] === ee["remainderLead"]]], {lb, labels}];
Do[With[{ff = cf[cornerOf[lb]], ee = lr8c[cornerOf[lb]]},
   chk["label " <> lb <> ": the corner agent's file (frozen copy) has corner, label, t0 = 5, s0, gb, cb, lamstar, logLamStarCan, level and phaseOverPi identical to LR8/a1's",
    ff["corner"] === cornerOf[lb] && ff["label"] === lb && ff["t0"] === 5 && ff["s0"] === s0 && ff["gb"] === ee["g"] && ff["cb"] === ee["c"] &&
     ff["lamstar"] === ee["lambdaStar"] && ff["logLamStarCan"] === ee["logLambdaStarCanonical"] && ff["level"] === ee["level"] &&
     ff["phaseOverPi"] === ee["phaseOverPi"]]], {lb, labels}];

marks = "marks" /. gd;
dd = {2, 1, 1, 2, 1, 1, 1, 3};
libText = Global`pkgImport[lr8LibFile, "Text"]; clibText = Global`pkgImport[lr8CLibFile, "Text"];
lr8note = StringReplace[lr8["note"], Whitespace -> " "];
chk["LR8/a1's path convention, read from its scripts and its table: marks = (2,4,6,5,4,3,2,3) (scripts/data/e8/e8-group-data.m, read by a1-lib.wl), d = (2,1,1,2,1,1,1,3), x = xi + t d with <alpha_k, xi> = -2 pi i marks_k/120, Q = e^{-x}, r = e^{-x_3/2}, phaseOverPi = -(varpi . marks)/60",
  marks === {2, 4, 6, 5, 4, 3, 2, 3} && lr8["conventions"]["marks"] === marks && lr8["conventions"]["d"] === dd &&
   StringContainsQ[libText, "gd8 = Get[projDir <> \"/scripts/data/e8/e8-group-data.m\"];"] &&
   StringContainsQ[libText, "dd = {2, 1, 1, 2, 1, 1, 1, 3};"] && StringContainsQ[libText, "phaseOverPiOf[nm_] := -(varpiOf[nm] . marks)/60;"] &&
   StringContainsQ[clibText, "xOf[t_, p_] := SetPrecision[-2 Pi I marks/120 + t dd, p + 10];"] &&
   StringContainsQ[clibText, "Qs = Exp[-x]; r = Exp[-x[[3]]/2];"] &&
   StringContainsQ[lr8note, "<alpha_k, xi> = -2 pi i marks_k/120"] &&
   StringContainsQ[lr8note, "Q_k = e^{-<alpha_k, X>} = e^{pi i marks_k/60} e^{-d_k t}"] &&
   StringContainsQ[lr8note, "r = e^{-x_3/2} = e^{i pi/20} e^{-t/2}"] &&
   StringContainsQ[lr8note, "<varpi_p, X(t)> = level t + i pi phaseOverPi EXACTLY"] &&
   StringContainsQ[lr8note, "ell_b = level t + i pi phaseOverPi + logLambdaStarCanonical + Log(1 + c)"]];
xS = -2 Pi I marks/120 + tS dd;
QpathS[k_Integer] := Exp[Expand[-xS[[k]]]];
rPathS = Exp[Expand[-xS[[3]]/2]];
chk["along the path (exact): Q_k = e^{-x_k} = e^{i pi marks_k/60 - d_k t}, r = e^{-x_3/2} = e^{i pi/20 - t/2} (x_3 = t - i pi/10), r^2 = Q_3",
  AllTrue[Range[8], QpathS[#] === Exp[I Pi marks[[#]]/60 - dd[[#]] tS] &] && rPathS === Exp[I Pi/20 - tS/2] &&
   Expand[xS[[3]] - (tS - I Pi/10)] === 0 && Expand[rPathS^2 - QpathS[3]] === 0];
chk["the assembly's stated conventions are LR8/a1's: <alpha_k, xi> = -2 pi i marks_k/120, marks and d, Q_k = e^{i pi marks_k/60} s^(2 d_k), r = e^{-x_3/2} = e^{i pi/20} s (x_3 = t - i pi/10), principal Log, ell1 = L t + i pi phi + log lambda*_can + Log(1 + c)",
  With[{cv = StringReplace[#, Whitespace -> " "] & /@ asm["conventions"]},
   StringContainsQ[cv["Q"], "e^{i pi marks_k/60} s^(2 d_k)"] && StringContainsQ[cv["r"], "r = e^{-x_3/2} = e^{i pi/20} s"] &&
    StringContainsQ[cv["r"], "x_3 = t - i pi/10"] && cv["Log"] === "principal" &&
    StringContainsQ[cv["ell1"], "ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t))"] &&
    StringContainsQ[cv["path"], "<alpha_k, xi> = -2 pi i marks_k/120"] &&
    StringContainsQ[cv["path"], "marks = (2,4,6,5,4,3,2,3)"] && StringContainsQ[cv["path"], "d_k = (2,1,1,2,1,1,1,3)"]]];
Do[With[{ee = lr8c[cn]},
   chk["LR8/a1 corner " <> cn <> ": <varpi, X(t)> = varpi . x = L t + i pi phi exactly (L = varpi . d, phi = -(varpi . marks)/60), and exp(logLambdaStarCanonical) = lambdaStar; so exp(ell1) = kappa lambda* (1 + c), kappa = e^{<varpi, X>}",
    Expand[ee["varpi"] . xS - (ee["level"] tS + I Pi ee["phaseOverPi"])] === 0 && ee["level"] === ee["varpi"] . dd &&
     ee["phaseOverPi"] === -(ee["varpi"] . marks)/60 && FullSimplify[Exp[ee["logLambdaStarCanonical"]] - ee["lambdaStar"]] === 0]],
  {cn, Keys[lr8c]}];
cPathCanon[lb_] := canonPoly[lr8c[cornerOf[lb]]["c"] /. {Qv[k_] :> QpathS[k], r -> rPathS}];
Do[chk["label " <> lb <> ": the assembly's and the compact file's cAlongPathS equal LR8/a1's c with Q_k, r along the path (exact, in Q(e^{i pi/60})[s], reduced mod Phi_120)",
   canonPoly[asm["bounds"][lb]["cAlongPathS"] /. s -> Exp[-tS/2]] === cPathCanon[lb] &&
    canonPoly[cmp["cAlongPathS"][lb] /. s -> Exp[-tS/2]] === cPathCanon[lb]], {lb, labels}];

(* ell1 built here from LR8/a1's table, and the stored forms *)
lr8BodyGen[lb_, cNew_, rr_, qf_] := With[{ee = lr8c[cornerOf[lb]]},
   ee["level"] tS + I Pi ee["phaseOverPi"] + (ee["logLambdaStarCanonical"] /. r -> rr) + Log[1 + (cNew /. {Qv[k_] :> qf[k], r -> rr})]];
lr8Body[lb_] := lr8BodyGen[lb, lr8c[cornerOf[lb]]["c"], rPathS, QpathS];
bodyWithC[lb_, cNew_] := lr8BodyGen[lb, cNew, rPathS, QpathS];
asmBody[lb_] := asm["bounds"][lb]["ell1"][tS];
cmpBody[lb_] := cmp["ell1"][lb][tS];
cfBody[lb_] := With[{f = cf[cornerOf[lb]]["ell1"]}, If[Head[f] === Function, f[tS], f /. Global`t -> tS]];
canonLR8 = Association[Table[lb -> Catch[canonEll1[lr8Body[lb]], kr2fail], {lb, labels}]];
canonOKQ[x_] := ! ListQ[x] && FreeQ[x, Log | E | canonZX | canonPoly] && ! FreeQ[x, LL] && ! FreeQ[x, tS];
Do[info["canonical ell1, label ", lb, " (zz = e^{i pi/60}, XX = e^{-t/2}, lg[p] = log p, LL[P] = Log P): ", InputForm[canonLR8[lb]]], {lb, labels}];
chk["the nine canonical forms of LR8/a1's ell1 were built (no refusal; each is A t + i pi B + sum e_p lg[p] + sum m LL[poly])", AllTrue[labels, canonOKQ[canonLR8[#]] &]];
Do[chk["label " <> lb <> ": the assembly's ell1 (the Function in e8-enclosures-t5.m) is EXACTLY L t + i pi phi + log lambda*_can + Log(1 + c(t)) of LR8/a1 (identical canonical form)",
   canonOKQ[canonLR8[lb]] && Catch[canonEll1[asmBody[lb]], kr2fail] === canonLR8[lb]], {lb, labels}];
Do[chk["label " <> lb <> ": the compact file's ell1 and the corner agent's own ell1 have the same canonical form as LR8/a1's",
   canonOKQ[canonLR8[lb]] && Catch[canonEll1[cmpBody[lb]], kr2fail] === canonLR8[lb] && Catch[canonEll1[cfBody[lb]], kr2fail] === canonLR8[lb]], {lb, labels}];
rejects[expr_, lb_] := With[{cc = Catch[canonEll1[expr], kr2fail]}, canonOKQ[cc] && cc =!= canonLR8[lb]];
ctrl["canonical comparison: ell1 + 2 pi i is rejected (9 of 9 labels)", AllTrue[labels, rejects[lr8Body[#] + 2 Pi I, #] &]];
ctrl["canonical comparison: Log(1 - c) in place of Log(1 + c) is rejected (9 of 9 labels)",
  AllTrue[labels, rejects[bodyWithC[#, -lr8c[cornerOf[#]]["c"]], #] &]];
ctrl["canonical comparison: the other branch of r (r -> -r, i.e. x_3 = t - 21 i pi/10) is rejected (labels 6, 1)",
  AllTrue[{"6", "1"}, rejects[lr8BodyGen[#, lr8c[cornerOf[#]]["c"], -rPathS, QpathS], #] &]];
(* the wrong normalisation <alpha_k, xi> = -2 pi i marks_k/60 (n = 60 in place of 120): Q_k = e^{i pi marks_k/30 - d_k t},
   r = e^{i pi/10 - t/2}; only the Q's and r are changed, so a rejection shows that the canonical form sees the path phases inside the
   Logs (half phases, n = 240, would be refused by canonZX, whose exponents must be multiples of i pi/60) *)
QpathDbl[k_Integer] := Exp[I Pi marks[[k]]/30 - dd[[k]] tS];
ctrl["canonical comparison: the path phases i pi marks_k/30 (n = 60 in place of 120; r = e^{i pi/10 - t/2}) inside the Logs are rejected (9 of 9 labels)",
  AllTrue[labels, rejects[lr8BodyGen[#, lr8c[cornerOf[#]]["c"], Exp[I Pi/10 - tS/2], QpathDbl], #] &]];
ctrl["canonical comparison: the label of the other node corner (C- <-> C+) is rejected", rejects[lr8Body["1"], "6"] && rejects[lr8Body["6"], "1"]];
ctrl["canonical comparison: the i pi of lambda* < 0 dropped is rejected (labels 4', 5, 3, 3')",
  AllTrue[{"4'", "5", "3", "3'"}, rejects[lr8Body[#] - I Pi, #] &]];

(* ======================================================================================================================== *)
section["C  CONTAINMENT (certified): X_b(t) in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), all 10 times x 9 labels"];
epOf[lb_] := asm["bounds"][lb]["Epoly"];
epValid[lb_] := With[{ep = epOf[lb], g = asm["bounds"][lb]["g"]},
   PolynomialQ[ep, s] && Variables[ep] === {s} && AllTrue[CoefficientList[ep, s], exactRatQ[#] && # >= 0 &] &&
    Min[Exponent[ep, s, List]] >= 2 g && ep =!= 0];
chk["each Epoly (assembly) is a nonzero polynomial in s with exact non-negative rational coefficients and exponents >= 2 g_b (so E_b(t) = Epoly(e^{-t/2}) is increasing in s: E_b(t) in [Epoly(s_lo), Epoly(s_hi)]), and equals the corner agent's own Epoly (===)",
  AllTrue[labels, epValid[#] && epOf[#] === cf[cornerOf[#]]["Epoly"] &]];
chk["the compact file's Epoly dominates the exact Epoly coefficient by coefficient, so every containment below also holds for the compact file",
  AllTrue[labels, Function[lb, With[{ce = CoefficientList[cmp["Epoly"][lb], s], ex = CoefficientList[epOf[lb], s]},
      Length[ce] === Length[ex] && AllTrue[Transpose[{ce, ex}], #[[1]] >= #[[2]] &]]]]];

sqOf[tv_, lb_] := With[{en = sq["squares"][tv][cornerOf[lb]]}, {en["reL"], en["imL"]}];
enOf[tv_, lb_] := sq["squares"][tv][cornerOf[lb]];
sIv = Association[Table[tv -> expRat[-tv/2], {tv, times}]];
eiOf[tv_, lb_] := With[{ep = epOf[lb]}, iv[rdn[ep /. s -> iLo[sIv[tv]]], rup[ep /. s -> iHi[sIv[tv]]]]];
ellA = <||>; ellL = <||>; ellF = <||>; eiA = <||>; nA = <||>; r2A = <||>; okA = <||>; okL = <||>; okF = <||>;
Do[Do[Module[{sqr = sqOf[tv, lb], ei = eiOf[tv, lb], ea, el, ef, nn},
     ea = evalEll[asmBody[lb] /. tS -> tv];
     el = evalEll[lr8Body[lb] /. tS -> tv];
     ef = evalEll[cfBody[lb] /. tS -> tv];
     nn = If[cValidQ[ea], nOf[sqr, ea], Missing[]];
     ellA[{tv, lb}] = ea; ellL[{tv, lb}] = el; ellF[{tv, lb}] = ef; eiA[{tv, lb}] = ei; nA[{tv, lb}] = nn;
     okA[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, ea, ei, nn], $Failed];
     okL[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, el, ei, nn], $Failed];
     okF[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, ef, ei, nn], $Failed];
     r2A[{tv, lb}] = If[IntegerQ[nn], ratioSqBounds[sqr, ea, ei, nn], $Failed]], {lb, labels}], {tv, times}];
info["enclosures computed in ", Round[AbsoluteTime[] - clock0], " s; widest ell1 enclosure (Re, Im): ",
  sf[Max[Flatten[Table[{iHi[ellA[k][[1]]] - iLo[ellA[k][[1]]], iHi[ellA[k][[2]]] - iLo[ellA[k][[2]]]}, {k, Keys[ellA]}]]], 3],
  "; widest E_b(t) enclosure (relative): ", sf[Max[Table[(iHi[eiA[k]] - iLo[eiA[k]])/iLo[eiA[k]], {k, Keys[eiA]}]], 3]];
Print["\n  t     label corner  N   E_b(t)        sharpness = sup over the square of |l - ell1_b - 2 pi i N|/E_b (certified bounds)   1 - sharpness   margin E_b (1 - sharpness)"];
Do[Do[With[{k = {tv, lb}},
    Print["  ", StringPadRight[ToString[tv, InputForm], 5], " ", StringPadRight[lb, 5], " ", StringPadRight[cornerOf[lb], 7], " ",
     StringPadRight[ToString[nA[k]], 3], " ", StringPadRight[sf[iLo[eiA[k]], 6], 13], " [",
     sfix[Sqrt[r2A[k][[1]]], 15], ", ", sfix[Sqrt[r2A[k][[2]]], 15], "]   ", sf[1 - Sqrt[r2A[k][[2]]], 4], "   ",
     sf[iLo[eiA[k]] (1 - Sqrt[r2A[k][[2]]]), 3],
     If[okA[k] === True, "", "   <-- NOT CONTAINED"]]], {lb, labels}], {tv, times}];
chk["CONTAINMENT (certified, exact rationals): for all 10 times and all 9 labels the square X_b(t) lies in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), with the assembly's ell1_b and E_b (90 of 90)",
  Length[okA] == 90 && AllTrue[Values[okA], # === True &]];
chk["the same containment with ell1_b built here from LR8/a1's table and with the corner agents' own ell1, same N (90 + 90)",
  Length[okL] == 90 && Length[okF] == 90 && AllTrue[Values[okL], # === True &] && AllTrue[Values[okF], # === True &]];
ivMeetQ[u_iv, v_iv] := TrueQ[iLo[u] <= iHi[v] && iLo[v] <= iHi[u]];
cxMeetQ[u_cx, v_cx] := ivMeetQ[u[[1]], v[[1]]] && ivMeetQ[u[[2]], v[[2]]];
chk["(self-consistency, exact) the three enclosures of ell1_b(t) (assembly's Function, LR8/a1's formula built here, corner agent's own form) are valid rectangles and meet pairwise (90 of 90), as they must for one function",
  AllTrue[Keys[ellA], cValidQ[ellA[#]] && cValidQ[ellL[#]] && cValidQ[ellF[#]] && cxMeetQ[ellA[#], ellL[#]] && cxMeetQ[ellA[#], ellF[#]] && cxMeetQ[ellL[#], ellF[#]] &]];
nByLabel = Association[Table[lb -> Union[Table[nA[{tv, lb}], {tv, times}]], {lb, labels}]];
chk["the integer N is the same at the 10 times for each label (N is unique: E_b(t) < pi, so the lifts are disjoint)",
  AllTrue[labels, Length[nByLabel[#]] == 1 && IntegerQ[First[nByLabel[#]]] &] && AllTrue[Keys[eiA], TrueQ[iHi[eiA[#]] < iLo[piIv]] &]];
info["N (principal log of u_b(t) = ell1_b(t) + 2 pi i N + theta): ", Table[lb <> " (" <> cornerOf[lb] <> ") " <> ToString[First[nByLabel[lb]]], {lb, labels}]];
sharpMax = Association[Table[lb -> Max[Table[r2A[{tv, lb}][[2]], {tv, times}]], {lb, labels}]];
sharpMin = Association[Table[lb -> Min[Table[r2A[{tv, lb}][[1]], {tv, times}]], {lb, labels}]];
Do[info["label ", StringPadRight[lb, 4], StringPadRight[cornerOf[lb], 7], " sharpness over the 10 times in [", sfix[Sqrt[sharpMin[lb]], 12], ", ",
   sfix[Sqrt[sharpMax[lb]], 12], "];  1 - max >= ", sf[1 - Sqrt[sharpMax[lb]], 4]], {lb, labels}];
overall = MaximalBy[Keys[r2A], r2A[#][[2]] &][[1]];
info["LARGEST sharpness: label ", overall[[2]], " at t = ", overall[[1]], ": <= ", sfix[Sqrt[r2A[overall][[2]]], 15],
  ", i.e. 1 - sharpness >= ", sf[1 - Sqrt[r2A[overall][[2]]], 4], "  (E7: 1 - 1.87e-10; E6: 1 - 3.9e-9)"];
minMargin = MinimalBy[Keys[r2A], iLo[eiA[#]] (1 - Sqrt[r2A[#][[2]]]) &][[1]];
info["smallest absolute margin E_b (1 - sharpness): label ", minMargin[[2]], " at t = ", minMargin[[1]], ": ",
  sf[iLo[eiA[minMargin]] (1 - Sqrt[r2A[minMargin][[2]]]), 3], "; largest square half-width: ",
  sf[Max[Table[(enOf @@ k)["rho"], {k, Keys[r2A]}]], 3]];
chk["every sharpness is < 1 with a certified margin (this is the containment, restated)", AllTrue[Values[r2A], TrueQ[#[[2]] < 1] &]];

(* cross-check with part 1's certified theta bounds (two independent certified evaluations of ell1: vt-arith balls built from the corner
   table there, the assembly's Function in this check's interval arithmetic here).  Part 1: l* in X, |l* - c| <= rstar,
   thetaLow <= |l* - ell1 - 2 pi i M| <= thetaUp.  So if N = M, |c - ell1 - 2 pi i N| lies in [thetaLow - rstar, thetaUp + rstar], and this
   check's enclosure [minSq, maxSq] of |c - ell1 - 2 pi i N|^2 must meet [(thetaLow - rstar)^2, (thetaUp + rstar)^2]. *)
xcOf[k_, up_, low_] := Module[{en = enOf @@ k, wc},
   wc = wOf[en["centre"], ellA[k], nA[k]];
   TrueQ[minSq[wc] <= (up + en["rstar"])^2 && (low - en["rstar"] <= 0 || maxSq[wc] >= (low - en["rstar"])^2)]];
chk["N equals part 1's lift M at all 90 (integers; part 1 certified its theta bounds for that M)", AllTrue[Keys[nA], nA[#] === (enOf @@ #)["M"] &]];
xc = Table[With[{en = enOf @@ k}, xcOf[k, en["thetaUp"], en["thetaLow"]]], {k, Keys[nA]}];
chk["(EXACT cross-check of two independent certified computations) at the centre c of every square, this check's enclosure of |c - ell1_b - 2 pi i N|^2 meets part 1's certified [(thetaLow - rstar)^2, (thetaUp + rstar)^2] (90 of 90)",
  Length[xc] == 90 && AllTrue[xc, TrueQ]];
(* run 1 printed 0 here (a 40-digit difference of square roots); now the exact rational (maxSq - minSq)/(2 minSq), which bounds the relative
   width of the enclosure of |c - ell1 - 2 pi i N| to first order *)
relW = Max[Table[With[{wc = wOf[(enOf @@ k)["centre"], ellA[k], nA[k]]}, (maxSq[wc] - minSq[wc])/(2 minSq[wc])], {k, Keys[nA]}]];
info["relative width of this check's enclosure of |c - ell1 - 2 pi i N| (largest over the 90): ", sf[relW, 3],
  "; part 1's (thetaUp - thetaLow)/thetaLow, largest: ", sf[Max[Table[With[{en = enOf @@ k}, N[(en["thetaUp"] - en["thetaLow"])/en["thetaLow"]]], {k, Keys[nA]}]], 3]];
xcC1 = Table[With[{en = enOf @@ k}, xcOf[k, (1 - 10^-6) en["thetaLow"], 0]], {k, Keys[nA]}];
ctrl["(cross-check resolution) thetaUp replaced by (1 - 10^-6) thetaLow fails the cross-check at all 90 (" <> ToString[Count[xcC1, False]] <> " of 90)",
  Length[xcC1] == 90 && AllTrue[xcC1, # === False &]];
xcC2 = Table[With[{en = enOf @@ k}, xcOf[k, 10^6 en["thetaUp"], (1 + 10^-6) en["thetaUp"]]], {k, Keys[nA]}];
ctrl["(cross-check resolution) thetaLow replaced by (1 + 10^-6) thetaUp fails the cross-check at all 90 (" <> ToString[Count[xcC2, False]] <> " of 90)",
  Length[xcC2] == 90 && AllTrue[xcC2, # === False &]];

(* containment by a SECOND route, from part 1's certified theta bounds alone (its ell1 was built from the corner table in vt-arith ball
   arithmetic; section B shows that it is the assembly's ell1, the same function): for v in X, |v - c| <= sqrt2 rho < (3/2) rho,
   |c - l*| <= rstar, |l* - ell1 - 2 pi i M| <= thetaUp, so X lies in ell1 + 2 pi i M + closed disc(0, E) as soon as
   thetaUp + rstar + (3/2) rho <= (lower end of E_b(t)).  Exact comparison. *)
route2Q[k_, fac_] := With[{en = enOf @@ k}, TrueQ[en["thetaUp"] + en["rstar"] + 3/2 en["rho"] <= fac iLo[eiA[k]]]];
route2 = Table[route2Q[k, 1], {k, Keys[eiA]}];
chk["CONTAINMENT, second route (exact, from part 1's certified thetaUp, rstar, rho and the assembly's E_b): thetaUp + rstar + (3/2) rho <= E_b(t) for all 10 times and all 9 labels (" <>
   ToString[Count[route2, True]] <> " of 90), with the lift M = N", Length[route2] == 90 && AllTrue[route2, TrueQ]];
route2half = Table[If[TrueQ[(enOf @@ k)["thetaLow"] > iHi[eiA[k]]/2], route2Q[k, 1/2], Nothing], {k, Keys[eiA]}];
ctrl["(second route) with E_b halved the test fails wherever part 1's thetaLow exceeds E_b/2 (" <> ToString[Count[route2half, False]] <> " of " <>
   ToString[Length[route2half]] <> ")", Length[route2half] > 0 && AllTrue[route2half, # === False &]];

(* disjointness at the tested times: the Re log-intervals [Re ell1 - E, Re ell1 + E] *)
reIvOf[tv_, lb_] := iv[iLo[ellA[{tv, lb}][[1]]] - iHi[eiA[{tv, lb}]], iHi[ellA[{tv, lb}][[1]]] + iHi[eiA[{tv, lb}]]];
orderOK = Table[Module[{ivs = Table[{lb, reIvOf[tv, lb]}, {lb, labels}], srt},
    srt = SortBy[ivs, iLo[#[[2]]] &];
    {srt[[All, 1]] === asm["orderByModulus"], AllTrue[Range[8], TrueQ[iHi[srt[[#, 2]]] < iLo[srt[[# + 1, 2]]]] &]}], {tv, times}];
chk["at each tested t the nine sets D_b(t) are pairwise disjoint: their log-modulus intervals are disjoint and ordered 6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2 (the assembly's certified order); with part 1 (nine disjoint squares = all nine roots, simple) each D_b(t) contains exactly ONE root, the one in X_b(t)",
  AllTrue[Flatten[orderOK], TrueQ]];
info["gap between the C pair's log-modulus intervals (D_6 below D_1) at each t: ",
  Table[ToString[tv, InputForm] <> ": " <> sf[iLo[reIvOf[tv, "1"]] - iHi[reIvOf[tv, "6"]], 4] <> " (= " <>
     sfix[(iLo[reIvOf[tv, "1"]] - iHi[reIvOf[tv, "6"]]) / iHi[sIv[tv]], 4] <> " s)", {tv, times}]];
info["smallest gap between consecutive intervals of different levels at t = 5: ",
  Module[{srt = SortBy[Table[{lb, reIvOf[5, lb]}, {lb, labels}], iLo[#[[2]]] &]},
   sf[Min[Table[iLo[srt[[j + 1, 2]]] - iHi[srt[[j, 2]]], {j, 2, 8}]], 6]]];

(* ======================================================================================================================== *)
section["D  CONTROLS: each must break containment (certified non-containment for EVERY lift N, and the containment test says no)"];
breaks[sqr_, ell_, ei_] := TrueQ[cValidQ[ell] && containQ[sqr, ell, ei, nOf[sqr, ell]] === False && nonContainAllQ[sqr, ell, ei]];
(* D1 wrong c_b *)
cWrongLead = <|"6" -> -r (Qv[2]/2 + Qv[4] + Qv[8]), "1" -> r (Qv[2]/2 + Qv[4] + Qv[8]), "4'" -> -Qv[1]/2 - Qv[2],
   "2'" -> -3 Qv[1]/4, "5" -> -2 Qv[4] - Qv[5]/4, "4" -> -3 Qv[5]/4 - 2 Qv[6]/3, "3" -> -4 Qv[6]/3, "2" -> -4 Qv[7]/3, "3'" -> -Qv[8]|>;
info["wrong c_b (a coefficient below the order 2 g_b changed): ", Table[lb <> ": " <> ToString[InputForm[cWrongLead[lb]]], {lb, labels}]];
diffOrder[lb_] := Exponent[canonPoly[(cWrongLead[lb] - lr8c[cornerOf[lb]]["c"]) /. {Qv[k_] :> QpathS[k], r -> rPathS}], XX, Min];
info["s-order of (wrong c_b - c_b) along the path: ", Table[lb <> ": " <> ToString[diffOrder[lb]] <> " (2 g = " <> ToString[2 lr8c[cornerOf[lb]]["g"]] <> ")", {lb, labels}]];
chk["(control set-up) every wrong c_b differs from the true c_b along the path, at an s-order below 2 g_b (exact)",
  AllTrue[labels, With[{o = diffOrder[#]}, IntegerQ[o] && o < 2 lr8c[cornerOf[#]]["g"]] &]];
d1a = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, 0] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: c_b = 0 (omitted) breaks containment at all 10 times for all 9 labels (" <> ToString[Count[Flatten[d1a], True]] <> " of 90)",
  AllTrue[Flatten[d1a], TrueQ]];
d1b = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, cWrongLead[lb]] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: a coefficient below the order 2 g_b changed (list above) breaks containment at all 10 times for all 9 labels (" <>
   ToString[Count[Flatten[d1b], True]] <> " of 90)", AllTrue[Flatten[d1b], TrueQ]];
d1c = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, -lr8c[cornerOf[lb]]["c"]] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: the sign of c_b flipped breaks containment at all 10 times for all 9 labels (" <> ToString[Count[Flatten[d1c], True]] <> " of 90)",
  AllTrue[Flatten[d1c], TrueQ]];
(* D2 halved E_b where the sharpness exceeds 1/2 (certified lower bound) *)
halfCases = Select[Keys[r2A], TrueQ[r2A[#][[1]] > 1/4] &];
info["(t, label) with certified sharpness > 1/2: ", Length[halfCases], " of 90; labels: ", Union[halfCases[[All, 2]]]];
d2 = Table[breaks[sqOf @@ k, ellA[k], iScale[1/2, eiA[k]]], {k, halfCases}];
ctrl["halved E_b breaks containment wherever the certified sharpness exceeds 1/2 (" <> ToString[Count[d2, True]] <> " of " <> ToString[Length[halfCases]] <> ")",
  Length[halfCases] > 0 && AllTrue[d2, TrueQ]];
smallCases = Select[Keys[r2A], ! MemberQ[halfCases, #] && TrueQ[r2A[#][[1]] > 1/256] &];
info["(t, label) with certified sharpness <= 1/2 (where halving cannot break containment): ", Length[Select[Keys[r2A], ! MemberQ[halfCases, #] &]],
  "; of these, sharpness > 1/16: ", Length[smallCases], "; labels: ", Union[smallCases[[All, 2]]]];
d2b = Table[breaks[sqOf @@ k, ellA[k], iScale[1/16, eiA[k]]], {k, smallCases}];
ctrl["(labels whose sharpness is below 1/2: the node labels 6, 1) E_b/16 breaks containment wherever the certified sharpness exceeds 1/16 (" <>
   ToString[Count[d2b, True]] <> " of " <> ToString[Length[smallCases]] <> "); together with the halved case this covers all 90",
  Length[smallCases] + Length[halfCases] == 90 && AllTrue[d2b, TrueQ]];
(* D3 labels exchanged *)
d3c = Flatten[Table[{breaks[sqOf[tv, "6"], ellA[{tv, "1"}], eiA[{tv, "1"}]], breaks[sqOf[tv, "1"], ellA[{tv, "6"}], eiA[{tv, "6"}]]}, {tv, times}]];
ctrl["labels exchanged, the C pair: the square of C- (label 6) is not in D_1(t) and the square of C+ (label 1) is not in D_6(t), for every lift, at all 10 times (" <>
   ToString[Count[d3c, True]] <> " of 20)", Length[d3c] == 20 && AllTrue[d3c, TrueQ]];
d3a1 = Flatten[Table[Table[breaks[sqOf[tv, pr[[1]]], ellA[{tv, pr[[2]]}], eiA[{tv, pr[[2]]}]], {pr, {{"4'", "5"}, {"5", "4'"}, {"5", "3'"}, {"3'", "5"}, {"4'", "3'"}, {"3'", "4'"}}}], {tv, times}]];
ctrl["labels exchanged, the three A1 corners at levels 200, 201, 202 (large-t arguments within pi/60): each square is not in the other two sets, for every lift, at all 10 times (" <>
   ToString[Count[d3a1, True]] <> " of 60)", Length[d3a1] == 60 && AllTrue[d3a1, TrueQ]];
d3all = Flatten[Table[If[la === lb, Nothing, breaks[sqOf[tv, la], ellA[{tv, lb}], eiA[{tv, lb}]]], {tv, times}, {la, labels}, {lb, labels}]];
ctrl["labels exchanged, all ordered pairs: the square of label a is not in D_b(t) for every lift, a != b, all 10 times (" <>
   ToString[Count[d3all, True]] <> " of 720)", Length[d3all] == 720 && AllTrue[d3all, TrueQ]];
(* D4 wrong lift *)
d4 = Flatten[Table[{containQ[sqOf @@ k, ellA[k], eiA[k], nA[k] + 1], containQ[sqOf @@ k, ellA[k], eiA[k], nA[k] - 1]}, {k, Keys[ellA]}]];
ctrl["the lifts N + 1 and N - 1 are rejected by the containment test (" <> ToString[Count[d4, False]] <> " of 180)", Length[d4] == 180 && AllTrue[d4, # === False &]];
(* D5 a wrong value of pi (an enclosure that misses pi by +-1e-38): the test is sensitive to the constants at the level of the margins.
   Run 1 shifted pi UP only and detected nothing: at p8, t = 20 (margin 2.2e-41) the shift moves l - ell1 - 2 pi i N by about
   (127/15 - 8) 1e-38 i towards the centre of the disc (theta points in the direction -0.85 pi; dev/kr2e8-diag1.log), so only the DOWN
   shift can break containment.  Both signs are now tried; the control counts the cases broken by either. *)
piGood = piIv;
d5of[dl_] := Block[{piIv = iv[iLo[piGood] + dl, iHi[piGood] + dl]},
   Table[With[{ell = evalEll[asmBody[k[[2]]] /. tS -> k[[1]]]}, {k, cValidQ[ell] && containQ[sqOf @@ k, ell, eiA[k], nA[k]] === False}], {k, Keys[ellA]}]];
d5up = d5of[10^-38]; d5dn = d5of[-10^-38];
d5hitsUp = Select[d5up, TrueQ[#[[2]]] &][[All, 1]]; d5hitsDn = Select[d5dn, TrueQ[#[[2]]] &][[All, 1]];
d5hits = Union[d5hitsUp, d5hitsDn];
ctrl["pi replaced by an interval shifted by +1e-38 or by -1e-38 (not containing pi): the containment test fails where the margin E_b (1 - sharpness) is small (up: " <>
   ToString[Length[d5hitsUp]] <> ", down: " <> ToString[Length[d5hitsDn]] <> " of 90: " <>
   StringRiffle[(ToString[#[[1]], InputForm] <> "/" <> #[[2]]) & /@ d5hits, " "] <> ")", Length[d5hits] > 0];
chk["(D5 set-up) the exact pi enclosure was restored after the control", piIv === piGood];

(* ======================================================================================================================== *)
section["I  INFORMATION (not pass/fail): changes of c_b at the order 2 g_b"];
iRows = Table[Module[{rl = lr8c[cornerOf[lb]]["remainderLead"], cc = lr8c[cornerOf[lb]]["c"], resP, resM},
    resP = Table[With[{ell = evalEll[bodyWithC[lb, cc + rl] /. tS -> tv], k = {tv, lb}},
       If[cValidQ[ell], With[{nn = nOf[sqOf @@ k, ell]}, {containQ[sqOf @@ k, ell, eiA[k], nn], Sqrt[ratioSqBounds[sqOf @@ k, ell, eiA[k], nn][[2]]]}], {$Failed, 0}]], {tv, times}];
    resM = Table[With[{ell = evalEll[bodyWithC[lb, cc - rl] /. tS -> tv], k = {tv, lb}},
       If[cValidQ[ell], With[{nn = nOf[sqOf @@ k, ell]}, {containQ[sqOf @@ k, ell, eiA[k], nn], Sqrt[ratioSqBounds[sqOf @@ k, ell, eiA[k], nn][[1]]]}], {$Failed, 0}]], {tv, times}];
    info["label ", StringPadRight[lb, 4], StringPadRight[cornerOf[lb], 7], " c + remainderLead: contained at ", Count[resP[[All, 1]], True], "/10 times, sharpness at t = 5, 20: ",
     sfix[resP[[1, 2]], 6], ", ", sfix[resP[[-1, 2]], 6], ";   c - remainderLead: contained at ", Count[resM[[All, 1]], True],
     "/10 times, sharpness (lower bound) at t = 5, 20: ", sfix[resM[[1, 2]], 6], ", ", sfix[resM[[-1, 2]], 6]];
    {lb, Count[resP[[All, 1]], True], Count[resM[[All, 1]], True]}], {lb, labels}];

(* ======================================================================================================================== *)
section["S  NUMERICAL SANITY (NOT part of the proof)"];
inIv[x_?NumericQ, i_iv] := TrueQ[iLo[i] <= x <= iHi[i]];
(* run 1 also required RELATIVE width < 2^-600 for the exponentials; the grid is ABSOLUTE (2^-640), so e^{-60} (about 2^-86.6) has relative
   width 2^-553.4 by design (dev/kr2e8-diag1.log; all eleven values were contained).  The criterion is now the one the arithmetic is built
   to give, as in E7: absolute width < 2^-600, and in addition relative width < 2^-500; the precision the proof needs is shown in
   section C (widest E_b(t) enclosure relative 6e-159 against 1 - sharpness >= 6e-7, both printed). *)
nums = {{"pi", N[Pi, 400], piIv}, {"log 2", N[Log[2], 400], log2Iv}, {"log 4", N[Log[4], 400], logRat[4]},
   {"log(27/4)", N[Log[27/4], 400], logRat[27/4]}, {"log(256/27)", N[Log[256/27], 400], logRat[256/27]},
   {"log(3125/256)", N[Log[3125/256], 400], logRat[3125/256]}, {"e^{-5/2}", N[Exp[-5/2], 400], expRat[-5/2]},
   {"e^{-21/8}", N[Exp[-21/8], 400], expRat[-21/8]}, {"e^{-60}", N[Exp[-60], 400], expRat[-60]},
   {"cos(pi/20)", N[Cos[Pi/20], 400], cosIv[iScale[1/20, piIv]]}, {"sin(7 pi/60)", N[Sin[7 Pi/60], 400], sinIv[iScale[7/60, piIv]]}};
Do[info[StringPadRight[it[[1]], 14], " contains the 400-digit value: ", inIv[it[[2]], it[[3]]], ";  width 2^", sfix[Log2[N[iHi[it[[3]]] - iLo[it[[3]]], 30]], 1],
   ", relative 2^", sfix[Log2[N[(iHi[it[[3]]] - iLo[it[[3]]])/it[[2]], 30]], 1]], {it, nums}];
chk["(sanity) the enclosures of pi, log 2, log 4, log(27/4), log(256/27), log(3125/256), e^{-5/2}, e^{-21/8}, e^{-60}, cos(pi/20), sin(7 pi/60) contain the 400-digit values, are narrower than 2^-600, and have relative width < 2^-500",
  AllTrue[nums, inIv[#[[2]], #[[3]]] && (iHi[#[[3]]] - iLo[#[[3]]]) < 2^-600 && (iHi[#[[3]]] - iLo[#[[3]]]) < 2^-500 #[[2]] &]];
ctrl["(sanity set-up) the enclosure of e^{-60} shifted by two widths (so that it misses the 400-digit value) is rejected by the containment test of this sanity check",
  With[{e = expRat[-60], w = iHi[expRat[-60]] - iLo[expRat[-60]]}, ! inIv[N[Exp[-60], 400], iv[iLo[e] + 2 w, iHi[e] + 2 w]]]];
chk["(precision actually needed, exact) the widest relative width of an E_b(t) enclosure is below 10^-100, and every certified 1 - sharpness exceeds 10^-7",
  Max[Table[(iHi[eiA[k]] - iLo[eiA[k]])/iLo[eiA[k]], {k, Keys[eiA]}]] < 10^-100 && AllTrue[Values[r2A], TrueQ[#[[2]] < (1 - 10^-7)^2] &]];
chk["(self-consistency, exact) the series enclosure and the binary-power enclosure of e^{-5/2} intersect; cos(pi/2) contains 0; sin(pi/6) and cos(pi/3) contain 1/2",
  Module[{a1 = expRatSeries[-5/2], a2 = quarterPow[10]}, iLo[a1] <= iHi[a2] && iLo[a2] <= iHi[a1]] &&
   iLo[cosIv[iScale[1/2, piIv]]] <= 0 <= iHi[cosIv[iScale[1/2, piIv]]] &&
   iLo[sinIv[iScale[1/6, piIv]]] <= 1/2 <= iHi[sinIv[iScale[1/6, piIv]]] && iLo[cosIv[iScale[1/3, piIv]]] <= 1/2 <= iHi[cosIv[iScale[1/3, piIv]]]];
numEll = Table[Module[{z = N[asmBody[lb] /. tS -> tv, 300]}, inIv[Re[z], ellA[{tv, lb}][[1]]] && inIv[Im[z], ellA[{tv, lb}][[2]]]], {tv, times}, {lb, labels}];
chk["(sanity) every ell1 enclosure contains the 300-digit value of the assembly's ell1 (90 of 90)", AllTrue[Flatten[numEll], TrueQ]];
relDev = Table[With[{k = {tv, lb}, en = sq["squares"][tv][cornerOf[lb]]},
    Abs[N[Sqrt[r2A[k][[2]]], 30] - N[en["thetaUp"], 30]/N[epOf[lb] /. s -> Exp[-tv/2], 30]]/N[Sqrt[r2A[k][[2]]], 30]], {tv, times}, {lb, labels}];
chk["(sanity) the sharpness agrees with part 1's thetaUp/E_b to relative 1e-8 (max deviation " <> sf[Max[relDev], 2] <> ")", Max[relDev] < 10^-8];
(* asm8-c (c1-asm): |theta_b|/E_b(t) from 400-digit Newton roots of the exact coefficient file, 12 digits, exact-file column *)
asmcRows = Module[{lines = StringSplit[Global`pkgImport[FileNameJoin[{inDir, "asm8-c.log"}], "Text"], "\n"], rows},
   rows = Select[StringSplit /@ lines, Length[#] == 7 && MemberQ[labels, #[[1]]] && MemberQ[Keys[cornerFileOf], #[[2]]] && StringMatchQ[#[[3]], DigitCharacter ..] &];
   DeleteDuplicates[Table[{ToExpression[rw[[3]]], rw[[1]], rw[[2]], ToExpression[rw[[6]]]}, {rw, rows}]]];
asmcUse = Select[asmcRows, MemberQ[times, #[[1]]] &];
asmcDev = Table[Abs[N[Sqrt[r2A[{rw[[1]], rw[[2]]}][[2]]], 20] - rw[[4]]]/rw[[4]], {rw, asmcUse}];
chk["(sanity) the sharpness agrees with c1-asm's asm8-c |theta_b|/E_b (Newton roots of the exact coefficients, 12 digits) at t = 5, 6, 8, 10, 12, 20 for all 9 labels (" <>
   ToString[Length[asmcUse]] <> " values; max relative deviation " <> sf[Max[asmcDev], 2] <> ")",
  Length[asmcUse] == 54 && AllTrue[asmcUse, cornerOf[#[[2]]] === #[[3]] &] && Max[asmcDev] < 10^-10];

(* ======================================================================================================================== *)
section["O  output data/kr2e8-containment.m"];
rup256[x_] := Ceiling[x 2^256]/2^256; rdn256[x_] := Floor[x 2^256]/2^256;
out = <|"note" -> "agent v-kraw2 (E8 stage C1, lr8c1, independent confirmation part 2: containment; kr2e8-main.wls, " <> DateString[] <>
     "). CERTIFIED (exact rational interval arithmetic, kr2e8-lib.wl): for each tested t and label b the Krawczyk square X_b(t) of part 1 \
(v-kraw/data/kraw-squares.m, sha256 a8733d32...) lies in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), with ell1_b and E_b of \
c1-asm/data/e8-enclosures-t5.m (sha256 40a067c1...); so exp(X_b(t)) lies in D_b(t) and, with part 1 (under its H1), D_b(t) contains exactly one \
root of D(.; t), namely the one in X_b(t). N: the lift of the PRINCIPAL log of u_b(t) (not the N_b of the continued logarithms, stage C2). \
ratioSq: certified bounds {lo, hi} for (sup over X_b(t) of |l - ell1_b(t) - 2 pi i N|/E_b(t))^2, rounded outward to 2^-256. \
crossCheck: this check's enclosure of |centre - ell1 - 2 pi i N| meets part 1's certified [thetaLow - rstar, thetaUp + rstar]; containedRoute2: thetaUp + rstar + (3/2) rho <= E_b(t) (part 1's bounds).",
   "inputs" -> (#[[1]] -> #[[2]] & /@ pinned), "lr8Corners" -> "work/route2e8/lr8/a1/e8-corners.m sha256 05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896",
   "times" -> times, "labels" -> labels, "cornerOfLabel" -> cornerOf,
   "N" -> Association[Table[lb -> First[nByLabel[lb]], {lb, labels}]],
   "results" -> Association[Table[tv -> Association[Table[lb -> <|"corner" -> cornerOf[lb], "N" -> nA[{tv, lb}], "contained" -> okA[{tv, lb}],
         "containedLR8form" -> okL[{tv, lb}], "containedCornerFileForm" -> okF[{tv, lb}],
         "ratioSq" -> {rdn256[r2A[{tv, lb}][[1]]], rup256[r2A[{tv, lb}][[2]]]}, "sharpness" -> sfix[Sqrt[r2A[{tv, lb}][[2]]], 15],
         "Eb" -> sf[iLo[eiA[{tv, lb}]], 8], "crossCheck" -> xcOf[{tv, lb}, (enOf[tv, lb])["thetaUp"], (enOf[tv, lb])["thetaLow"]],
         "containedRoute2" -> route2Q[{tv, lb}, 1]|>, {lb, labels}]], {tv, times}]],
   "controls" -> <|"cZero" -> Count[Flatten[d1a], True], "cLeadWrong" -> Count[Flatten[d1b], True], "cSignFlipped" -> Count[Flatten[d1c], True],
     "halvedE" -> {Count[d2, True], Length[halfCases]}, "sixteenthE" -> {Count[d2b, True], Length[smallCases]},
     "swapCpair" -> Count[d3c, True], "swapA1triple" -> Count[d3a1, True], "swapAll" -> Count[d3all, True], "liftPm1" -> Count[d4, False],
     "piShiftedUpDown" -> {Length[d5hitsUp], Length[d5hitsDn]}, "crossCheckResolution" -> {Count[xcC1, False], Count[xcC2, False]}|>|>;
Global`pkgPut[out, outFile];
chk["data/kr2e8-containment.m written and re-read identically", Global`pkgGet[outFile] === out];
info["sha256 data/kr2e8-containment.m: ", sha[outFile]];

(* ======================================================================================================================== *)
Print["\nSUMMARY: ", nPass, " checks passed, ", nFail, " failed; controls detected ", nCtrlOK, " of ", nCtrl, ";  ", Round[AbsoluteTime[] - clock0], " s"];
If[nFail == 0, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED: ", failList]; Exit[1]];
