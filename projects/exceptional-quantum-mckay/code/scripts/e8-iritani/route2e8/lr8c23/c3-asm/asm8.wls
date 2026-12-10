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
(* asm8.wls : agent c3-asm (E8 large radius, workflow lr8c23, assembly of stages C2 and C3).  ONE script (task item 4).
   It reads only frozen files (sha256-bound) and writes only data/asm8.m in its own folder.
   S0  inputs: the three agent folders (every file of their SHA256SUMS.txt; = the files reviewed by v-ver / v-att), the final logs, the
       reviews, the project files (C1 file, defdata, anchor, pinned vt-events.wl, LR8/b1, b2 skeletons and events, O2's replay record)
   S1  pieces: every piece of the four covers (c3-one A, B; c3-two T1 = 12, 20) with its status CERTIFIED-LOCAL / PENDING-STANAGE / FAILED
       (a missing piece file = PENDING-STANAGE; checks that need it are reported PENDING, the run ends with exit 2, never with a PASS)
   S2  discharge of the hypothesis on N of C3 by the link C2; principal lifts; the far end of the pinned code
   S3  a fourth, own enumeration of the (edge, obstacle) pairs (window), the window lemma with the enumeration's own window
   S4  the condition sets of the two implementations in canonical form; relations; expected signs; every difference and its decision
   S5  both implementations certify every condition on two covers of [5, infinity) (pieces tile exactly, tails, the tail starts at the
       end of the grid in the code of record)
   S6  compilations: weights, leading forms (numerical consistency), exact C1 and T1 from C2's y and C1's levels
   S7  the margin table (analogue of tab:E6Iclasses), the degenerate conditions (analogue of rmk:E6Imargins), constants, partner bound
   S8  the combinatorial type for t >= 5 derived from the certified signs of each implementation; LR8/b1 (S1)-(S5) item by item against
       b1-geom.m, b2-geom.m (the files the two bookkeeping engines read), Appendix A, c3-one's type and the two event tables
   S9  the consequence for the classes on [3/2, infinity)
   NS  numerical sanity (C1's truth roots; NOT part of the proof)
   CONTROLS, data/asm8.m.
   PENDING-STANAGE: neither implementation has a Stanage task (their stanage/ notes, S1).  The mechanism is general: a piece file that is absent
   (a c3-one certificate part, a c3-two cover file) makes its cover PENDING-STANAGE; every check and control that needs it prints PENDING (it is
   never a PASS), the run ends "STATUS: PENDING-STANAGE" with exit 2, and it is rerun UNCHANGED (after the implementation's own assembly s8-d /
   st8-b) when the pieces have returned.  Control K22 exercises it.
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 asm8.wls > logs/asm8.log 2>&1   (about 35 s, one kernel).
   Mathematica 13.0 pitfalls observed: no Module-initialiser cross references; And/Or only over flat lists (AllTrue); never use s, r, t as
   names (the C1 data contain Global`s, Global`r, Global`Qv). *)

$HistoryLength = 0;
asmHere = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
lr = Global`pkgParentDirectory[asmHere];
proj = Global`pkgVProj;
lr8 = proj <> "/work/route2e8/lr8";
lr8c1 = proj <> "/work/route2e8/lr8c1";
fDir = proj <> "/cluster/e8-track-final/e8-track-survey";
Print["asm8.wls  ", DateString[], "  ", $Version];
Print["  LR8C23 = ", lr];

(* ---------------- checks, controls, pending ---------------- *)
nPass = 0; nFail = 0; nCtl = 0; nCtlOk = 0; nPend = 0; failNames = {}; pendNames = {}; pendingQ = False;
check[name_String, cond_] := If[TrueQ[cond], nPass++; Print["PASS  ", name], nFail++; AppendTo[failNames, name]; Print["FAIL  ", name]];
SetAttributes[checkP, HoldRest];
checkP[name_String, cond_] := If[pendingQ, nPend++; AppendTo[pendNames, name]; Print["PENDING  ", name, "   (waits for the PENDING-STANAGE pieces)"],
   check[name, cond]];
control[name_String, detected_] := (nCtl++; If[TrueQ[detected], nCtlOk++; Print["CONTROL detected   ", name],
     AppendTo[failNames, "control: " <> name]; Print["CONTROL NOT DETECTED   ", name]]);
SetAttributes[controlP, HoldRest];
controlP[name_String, detected_] := If[pendingQ, nPend++; AppendTo[pendNames, "control: " <> name]; Print["PENDING  control ", name], control[name, detected]];
section[name_String] := Print["\n=== ", name];
info[x__] := Print["  ", x];
asmT0 = AbsoluteTime[];
finish[] := (Print["\n=== SUMMARY   [", Round[AbsoluteTime[] - asmT0, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/10.^6], " MB]"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed, ", nPend, " pending;  controls: ", nCtlOk, " of ", nCtl, " detected"];
   Which[
    nFail == 0 && nCtlOk == nCtl && nPend == 0, Print["STATUS: CERTIFIED-LOCAL (every piece of every cover is certified locally; nothing is PENDING-STANAGE)"];
     Print["ALL CHECKS PASSED"]; Exit[0],
    nFail == 0 && nCtlOk == nCtl, Print["STATUS: PENDING-STANAGE (", nPend, " checks wait for the pieces listed in S1)"]; Print["PENDING: ", pendNames];
     Print["NOT YET CERTIFIED (rerun unchanged when the pieces have returned)"]; Exit[2],
    True, Print["failed: ", failNames]; Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- hashes, logs ---------------- *)
sha[f_String] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
readSums[f_String] := Module[{lines = Select[StringSplit[StringReplace[Global`pkgImport[f, "Text"], "\r" -> ""], "\n"], StringLength[StringTrim[#]] > 0 &]},
   Association[Map[Function[ln, Module[{p = StringSplit[StringTrim[ln], Whitespace, 2]},
        StringReplace[StringReplace[StringTrim[p[[2]]], StartOfString ~~ "*" -> ""], StartOfString ~~ "./" -> ""] -> p[[1]]]], lines]]];
logOK[text_String, summary_String] := StringContainsQ[text, "ALL CHECKS PASSED"] && StringContainsQ[text, summary] &&
   ! AnyTrue[StringSplit[text, "\n"], StringStartsQ[StringTrim[#], "FAIL"] &];
txt[f_String] := StringReplace[Global`pkgImport[f, "Text"], "\r" -> ""];

(* ---------------- certified rational bounds of constants (alternating / positive series with explicit remainders) ---------------- *)
atanBounds[x_Rational, kmax_Integer] := Module[{terms = Table[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 kmax + 1}]}, {Total[terms], Total[Most[terms]]}];
piBounds = Module[{a5 = atanBounds[1/5, 30], a239 = atanBounds[1/239, 10]}, {16 a5[[1]] - 4 a239[[2]], 16 a5[[2]] - 4 a239[[1]]}];
piLo = piBounds[[1]]; piHi = piBounds[[2]];
atanhLogBounds[y_Rational, kmax_Integer] := Module[{lo = 2 Sum[y^(2 k + 1)/(2 k + 1), {k, 0, kmax}]}, {lo, lo + 2 y^(2 kmax + 3)/((2 kmax + 3) (1 - y^2))}];
log2B = atanhLogBounds[1/3, 60];
log3B = log2B + atanhLogBounds[1/5, 50];
log5B = 2 log2B + atanhLogBounds[1/9, 40];
logComboB[v_List] := Module[{xs = {v[[1]] log2B, v[[2]] log3B, v[[3]] log5B}}, {Total[Min /@ xs], Total[Max /@ xs]}];
rdn[x_, d_: 4] := If[x <= 0, N[x], Module[{e = Floor[Log10[x]] - (d - 1)}, N[Floor[x/10^e] 10^e]]];
rup[x_, d_: 4] := If[x <= 0, N[x], Module[{e = Floor[Log10[x]] - (d - 1)}, N[Ceiling[x/10^e] 10^e]]];
nf[x_, d_: 6] := rdn[x, d];  nfu[x_, d_: 6] := rup[x, d];   (* display only: lower bounds rounded down, upper bounds up *)

(* ================================================================================================ *)
section["S0  inputs (read only; sha256 checked before use)"];
agents = {"c2-link", "c3-one", "c3-two"};
Do[Module[{sums = readSums[lr <> "/" <> ag <> "/SHA256SUMS.txt"], bad},
   bad = Select[Keys[sums], ! Global`pkgFileExistsQ[lr <> "/" <> ag <> "/" <> #] || sha[lr <> "/" <> ag <> "/" <> #] =!= sums[#] &];
   check["S0 every file listed in " <> ag <> "/SHA256SUMS.txt (" <> ToString[Length[sums]] <> " files) has its listed sha256", bad === {}];
   If[bad =!= {}, info["mismatch: ", bad]]], {ag, agents}];
vattSums = readSums[lr <> "/v-att/SHA256SUMS.txt"]; vverSums = readSums[lr <> "/v-ver/SHA256SUMS.txt"];
check["S0 v-att/orig-hashes.txt and v-ver's review files are bound by their folders' SHA256SUMS.txt",
  sha[lr <> "/v-att/orig-hashes.txt"] === vattSums["orig-hashes.txt"] && sha[lr <> "/v-att/REPORT.txt"] === vattSums["REPORT.txt"] &&
   sha[lr <> "/v-att/logs/va-sets.log"] === vattSums["logs/va-sets.log"] &&
   AllTrue[{"REPORT.txt", "logs/vv-a.log", "logs/vv-b.log", "data/vv-a.m", "data/vv-b.m"}, sha[lr <> "/v-ver/" <> #] === vverSums[#] &]];
origReviewed = readSums[lr <> "/v-att/orig-hashes.txt"];
badOrig = Select[Keys[origReviewed], ! Global`pkgFileExistsQ[lr <> "/" <> #] || sha[lr <> "/" <> #] =!= origReviewed[#] &];
check["S0 the files assembled here are exactly the files reviewed: all " <> ToString[Length[origReviewed]] <> " entries of v-att/orig-hashes.txt (= v-ver's, 88 files of c2-link, c3-one, c3-two) match",
  Length[origReviewed] == 88 && badOrig === {}];
check["S0 no fix round ran: the reviews' verdicts are RIGOROUS (no CRITICAL, no MAJOR) and LR8C23 holds no fix folder; the files of record are the agents' frozen files",
  StringContainsQ[txt[lr <> "/v-ver/REPORT.txt"], "0. VERDICT: RIGOROUS"] && StringContainsQ[txt[lr <> "/v-att/REPORT.txt"], "0. VERDICT: RIGOROUS"] &&
   Select[Global`pkgFileNames["*", lr], Global`pkgDirectoryQ[#] && StringStartsQ[FileNameTake[#], "fix"] &] === {}];
c1file = lr8c1 <> "/post-s3/bind/asm/out/e8-enclosures-t5.m";
deffile = fDir <> "/work/route2e8/cert8/tracker/data/e8-defdata.m";
anchorFile = fDir <> "/CODE-SHA256SUMS.txt";
vtEventsFile = fDir <> "/work/route2e8/cert8/tracker/vt-events.wl";
projFiles = {
   {"C1 file of record e8-enclosures-t5.m", c1file, "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d"},
   {"C1 compact file (hash only)", lr8c1 <> "/post-s3/bind/asm/out/e8-enclosures-compact-t5.m", "120d2e875323eeb9035d3cbdc3c3d5ba03edf321b32a76b819327764b1e82d62"},
   {"defdata (canonical strings)", deffile, "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"anchor CODE-SHA256SUMS.txt", anchorFile, "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"pinned vt-events.wl", vtEventsFile, "ee8fb94cb2431af4d3855a7fbc606367e07681993e0576359d671d9eeab404a3"},
   {"certificate VERDICT.txt", fDir <> "/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
   {"LR8/a1 corner table", lr8 <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   {"LR8/b1 b1-geom.m (read by b1-book)", lr8 <> "/b1/data/b1-geom.m", "0c0481a1e83f61d52af498551b9b8277338f8e57fb8060804e0d79c3fa4c433f"},
   {"LR8/b1 b1-skeleton.txt (Appendix A)", lr8 <> "/b1/data/b1-skeleton.txt", "28691ad7f55bd45dbc6b56c0bb336378dacf06fd558fbf233ce6ae5691ea06c0"},
   {"LR8/b1 b1-events.txt", lr8 <> "/b1/data/b1-events.txt", "95b0237c5951dfcd0f30db6560363be3016257447037ec2adfe9ad40bfc36ee6"},
   {"LR8/b2 b2-geom.m (read by b2-book)", lr8 <> "/b2/data/b2-geom.m", "3b232e186c5779a913b6934077a387d52477d73662c74b9f9f91210e558fb7d1"},
   {"LR8/b2 b2-skeleton.txt", lr8 <> "/b2/data/b2-skeleton.txt", "d29ae57ce65c9e3ffccea69c9bc7b49d02a2146bbe977bf2d32859e50d6562cf"},
   {"LR8/b2 b2-events.txt", lr8 <> "/b2/data/b2-events.txt", "89e30c984781f6413f63bb38a9d2a0a08aa81e6c6ab9e74d8d0d79559754036c"},
   {"LR8/b1 engine b1-lib.wl", lr8 <> "/b1/b1-lib.wl", "39384eddb28388216f181c127acf356375636306d7052948ad9bbbb22e64400c"},
   {"LR8/b2 engine b2-lib.wl", lr8 <> "/b2/scripts/b2-lib.wl", "66efd80f7e09b44e0f61db1f4b07b72ff42b7588229a3a3ee4686535b8bfb56e"},
   {"O2 replay record e8-s215.m", proj <> "/work/route2e8/o2/s215/data/e8-s215.m", "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"},
   {"C1 truth roots (numerical sanity only)", lr8c1 <> "/c1-asm/data/steps156-c-truth.m", "4759de4330ba1cc1690568f7a09e1d57c4d56e356659ae951ae5edd861848bb1"}};
projSha = AssociationMap[sha[#[[2]]] &, projFiles];
Do[check["S0 sha256 of the " <> pf[[1]] <> " = " <> StringTake[projSha[pf], 16] <> "... (expected " <> StringTake[pf[[3]], 16] <> "...)", projSha[pf] === pf[[3]]],
  {pf, projFiles}];
anchorSums = readSums[anchorFile];
check["S0 the anchor lists the pinned vt-events.wl and the defdata with these sha256", anchorSums["work/route2e8/cert8/tracker/vt-events.wl"] === projFiles[[5, 3]] &&
   anchorSums["work/route2e8/cert8/tracker/data/e8-defdata.m"] === projFiles[[3, 3]]];
check["S0 VERDICT.txt: 'VERDICT: CERTIFIED (0, 6]'; c2-link's re-derivation from the files (verdict-recheck.txt) gives the same", StringStartsQ[txt[projFiles[[6, 2]]], "VERDICT: CERTIFIED (0, 6]"] &&
   StringContainsQ[txt[lr <> "/c2-link/logs/verdict-recheck.txt"], "VERDICT: CERTIFIED (0, 6]"]];
logSpecs = {
   {"c2-link/logs/link-a.log", "checks passed 297, failed 0;  controls refused 143 of 143"},
   {"c2-link/logs/link-c.log", "checks passed 18, failed 0;  controls refused 4 of 4"},
   {"c3-one/logs/s8-a.log", "checks: 68 passed, 0 failed;  controls: 7 of 7 detected"},
   {"c3-one/logs/s8-b-A-p1of3.log", "checks: 14 passed, 0 failed"}, {"c3-one/logs/s8-b-A-p2of3.log", "checks: 14 passed, 0 failed"},
   {"c3-one/logs/s8-b-A-p3of3.log", "checks: 14 passed, 0 failed"}, {"c3-one/logs/s8-b-B-p1of3.log", "checks: 14 passed, 0 failed"},
   {"c3-one/logs/s8-b-B-p2of3.log", "checks: 14 passed, 0 failed"}, {"c3-one/logs/s8-b-B-p3of3.log", "checks: 14 passed, 0 failed"},
   {"c3-one/logs/s8-c-1.log", "checks: 9 passed, 0 failed;  controls: 4 of 4 detected"}, {"c3-one/logs/s8-c-2.log", "checks: 8 passed, 0 failed;  controls: 2 of 2 detected"},
   {"c3-one/logs/s8-c-3.log", "checks: 10 passed, 0 failed;  controls: 5 of 5 detected"}, {"c3-one/logs/s8-n.log", "checks: 18 passed, 0 failed;  controls: 2 of 2 detected"},
   {"c3-one/logs/s8-d.log", "checks: 29 passed, 0 failed;  controls: 9 of 9 detected"},
   {"c3-two/logs/st8-a-T12.log", "checks: 80 passed, 0 failed;  controls: 13 of 13 detected"},
   {"c3-two/logs/st8-a-T20.log", "checks: 80 passed, 0 failed;  controls: 13 of 13 detected"},
   {"c3-two/logs/st8-b.log", "checks: 14 passed, 0 failed;  controls: 4 of 4 detected"},
   {"v-ver/logs/vv-a.log", "checks passed 41, failed 0;  controls detected 6 of 6"}, {"v-ver/logs/vv-b.log", "checks passed 14, failed 0;  controls detected 6 of 6"},
   {"v-att/logs/va-sets.log", "checks passed 19, failed 0;  controls refused 6 of 6"}};
logText = AssociationMap[txt[lr <> "/" <> #] &, logSpecs[[All, 1]]];
Do[check["S0 final log " <> ls[[1]] <> ": ALL CHECKS PASSED, no FAIL line, '" <> ls[[2]] <> "'", logOK[logText[ls[[1]]], ls[[2]]]], {ls, logSpecs}];

link = Global`pkgGet[lr <> "/c2-link/data/link.m"];
one = Global`pkgGet[lr <> "/c3-one/data/stab-one.m"];
cd1 = Global`pkgGet[lr <> "/c3-one/data/s8-conds.m"];
two = Global`pkgGet[lr <> "/c3-two/data/stab-two.m"];
c1 = Global`pkgGet[c1file]; def = Global`pkgGet[deffile];
g1 = Global`pkgGet[lr8 <> "/b1/data/b1-geom.m"]; g2 = Global`pkgGet[lr8 <> "/b2/data/b2-geom.m"];
s215 = Global`pkgGet[projFiles[[16, 2]]];
vvb = Global`pkgGet[lr <> "/v-ver/data/vv-b.m"];
shaC1 = projFiles[[1, 3]]; shaDef = projFiles[[3, 3]];
check["S0 every implementation and the link name the same C1 file and defdata: link.m inputs, c3-one (stab-one.m hypotheses), c3-two (stab-two.m inputs)",
  link["inputs"]["C1"] === shaC1 && link["inputs"]["defdata"] === shaDef && link["inputs"]["LR8corners"] === projFiles[[7, 3]] &&
   StringContainsQ[one["hypotheses"]["enclosures"], "6afcd0bb"] && StringContainsQ[one["hypotheses"]["strings"], "cf25a987"] &&
   two["inputs"]["enclosures"] === shaC1 && two["inputs"]["defdata"] === shaDef && two["inputs"]["enclosuresCompact"] === projFiles[[2, 3]] &&
   two["inputs"]["b2geom"] === projFiles[[11, 3]] && two["inputs"]["b2skeleton"] === projFiles[[12, 3]] && two["inputs"]["b2events"] === projFiles[[13, 3]]];
check["S0 the bookkeeping skeletons were made from the same defdata and corner table (b1-geom.m inputs); b1-geom and b2-geom have the same labels, corners, types, levels, N",
  g1["inputs"]["defdata"] === shaDef && g1["inputs"]["a1corners"] === projFiles[[7, 3]] &&
   AllTrue[{"labels", "corners", "types", "levels", "N"}, g1[#] === g2[#] &]];
check["S0 the third certification (v-ver vv-b.m): all 5368 conditions of c3-one and all 5497 of c3-two certified for every t >= 5 at once, none refused",
  vvb["oneCertified"] === 5368 && vvb["oneNot"] === {} && vvb["twoCertified"] === 5497 && vvb["twoNot"] === {}];

(* ================================================================================================ *)
section["S1  pieces of the four covers: CERTIFIED-LOCAL / PENDING-STANAGE / FAILED"];
partFile[g_String, p_Integer] := lr <> "/c3-one/data/s8-cert-" <> g <> "-p" <> ToString[p] <> "of3.m";
coverFile[tt_Integer] := lr <> "/c3-two/data/stab-two-T" <> ToString[tt] <> ".m";
partShaRec = one["files"]["certParts"];
stanageNotes = {lr <> "/c3-one/stanage/NO-TASKS.txt", lr <> "/c3-two/stanage/NO-STANAGE-TASK.txt"};
check["S1 neither implementation has a Stanage task: c3-one/stanage holds only NO-TASKS.txt and c3-two/stanage only NO-STANAGE-TASK.txt; both notes say so",
  (FileNameTake /@ Global`pkgFileNames["*", lr <> "/c3-one/stanage"]) === {"NO-TASKS.txt"} && (FileNameTake /@ Global`pkgFileNames["*", lr <> "/c3-two/stanage"]) === {"NO-STANAGE-TASK.txt"} &&
   StringContainsQ[txt[stanageNotes[[1]]], "NO Stanage task"] && StringContainsQ[txt[stanageNotes[[2]]], "NO STANAGE TASK"]];
fileExistsQ[f_String] := Global`pkgFileExistsQ[f];   (* indirection: control K22 simulates a missing piece file *)
partStatus[g_String, p_Integer] := Module[{f = partFile[g, p]},
   Which[! fileExistsQ[f], "PENDING-STANAGE", sha[f] =!= partShaRec[g <> "-p" <> ToString[p]], "FAILED (hash)", True, "CERTIFIED-LOCAL"]];
coverStatus[tt_Integer] := Module[{f = coverFile[tt]},
   Which[! fileExistsQ[f], "PENDING-STANAGE", sha[f] =!= two["sources"]["stab-two-T" <> ToString[tt] <> ".m"], "FAILED (hash)", True, "CERTIFIED-LOCAL"]];
coverStatusOne[g_String] := Module[{st = Table[partStatus[g, p], {p, 3}]}, Which[MemberQ[st, "PENDING-STANAGE"], "PENDING-STANAGE",
    AllTrue[st, # === "CERTIFIED-LOCAL" &], "CERTIFIED-LOCAL", True, "FAILED"]];
statusOneCover = AssociationMap[coverStatusOne, {"A", "B"}];
pieceTable = Join[
   Map[Function[pc, <|"impl" -> "c3-one", "cover" -> pc["cover"], "piece" -> pc["piece"], "recorded" -> pc["status"], "status" -> statusOneCover[pc["cover"]]|>], one["pieces"]],
   Flatten[Table[Map[Function[pc, <|"impl" -> "c3-two", "cover" -> "T1=" <> ToString[tt], "piece" -> pc["piece"], "recorded" -> pc["status"],
        "status" -> coverStatus[tt]|>], two["pieceStatus"]["cover" <> ToString[tt]]], {tt, {12, 20}}]]];
info["pieces by implementation, cover and status: ", Tally[{#["impl"], #["cover"], #["status"]} & /@ pieceTable]];
pendingQ = AnyTrue[pieceTable, #["status"] === "PENDING-STANAGE" &];
check["S1 no piece FAILED; the pieces of record: c3-one A ([5, 20] in 11 pieces + tail t >= 20), B ([5, 12] in 10 pieces + tail t >= 12); c3-two T1 = 12 (14 half-unit pieces + tail), T1 = 20 (30 + tail)",
  NoneTrue[pieceTable, StringStartsQ[#["status"], "FAILED"] &] &&
   (Count[pieceTable, x_ /; x["impl"] === "c3-one" && x["cover"] === #] & /@ {"A", "B"}) === {12, 11} &&
   (Count[pieceTable, x_ /; x["impl"] === "c3-two" && x["cover"] === #] & /@ {"T1=12", "T1=20"}) === {15, 31}];
info["PENDING-STANAGE pieces: ", Select[pieceTable, #["status"] === "PENDING-STANAGE" &][[All, {"impl", "cover", "piece"}]]];
info["status of this run: ", If[pendingQ, "PENDING-STANAGE (the checks that need these pieces are reported PENDING)", "every piece CERTIFIED-LOCAL"]];

(* ================================================================================================ *)
section["S2  discharge of the hypothesis on N; positions; principal lifts; the far end"];
trk = link["trackerOrder"]; idxOf = AssociationThread[trk -> Range[9]];
lbl[{j_Integer, n_Integer}] := {trk[[j]], n};
idx2[{lab_String, n_Integer}] := {idxOf[lab], n};
cornerOf = link["cornerOfTrackerLabel"]; Nof = link["N"]; Nlist = link["Nlist"]; yOf = link["y"];
levOf = AssociationMap[c1["bounds"][#]["level"] &, trk];
modelOf = AssociationMap[c1["bounds"][#]["model"] &, trk];
check["S2 the link certifies N = (0, 8, 7, 7, 7, 8, 7, 7, 7) in tracker order (1, 2, 2', 3, 3', 4, 4', 5, 6) at t1 = 5",
  trk === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && Nlist === {0, 8, 7, 7, 7, 8, 7, 7, 7} && Values[Nof] === Nlist && Keys[Nof] === trk && link["t1"] === 5];
check["S2 the link's proof conditions (others, lift) and consistency conditions hold on fx-14 startBalls and fx-13 endBalls at t1 = 5 and at the seven further ball sets; every margin positive",
  TrueQ[link["linkAt5"]["proof"]] && TrueQ[link["linkAt5"]["consistent"]] && TrueQ[link["linkAt5"]["second"]["proof"]] && TrueQ[link["linkAt5"]["second"]["consistent"]] &&
   Length[link["checks"]] == 9 && AllTrue[Values[link["checks"]], TrueQ[#["ok"]] &] &&
   AllTrue[Flatten[Table[{m["othersMarginLow"], m["liftMarginLow"]}, {m, Join[Values[link["linkAt5"]["margins"]], Values[link["linkAt5"]["second"]["margins"]]]}]], # > 0 &]];
check["S2 one tracker order everywhere: link, C1 file, defdata, c3-one, b1-geom, b2-geom", c1["trackerOrder"] === trk && def["labels"] === trk &&
   one["hypotheses"]["trackerOrder"] === trk && g1["labels"] === trk && g2["labels"] === trk];
check["S2 c3-one's hypothesis NHyp (stab-one.m, s8-conds.m) and c3-two's stated hypothesis (H2) are the link's N; the bookkeeping skeletons use the same N (c3-two's hypN of both covers: S5)",
  one["hypotheses"]["NHyp"] === Nlist && cd1["NHyp"] === Nlist && g1["N"] === Nlist && g2["N"] === Nlist &&
   AnyTrue[two["hypotheses"], StringContainsQ[#, "N = (0,8,7,7,7,8,7,7,7)"] &] && AnyTrue[two["hypotheses"], StringContainsQ[#, "6afcd0bb"] &]];
check["S2 the corner of every tracker label: link = C1 file = b1-geom = b2-geom (1 C+, 2 p7, 2' p1, 3 E6&E7, 3' p8, 4 E5&E6, 4' E2&E1, 5 E4&E5, 6 C-)",
  (cornerOf /@ trk) === (c1["cornerOfLabel"] /@ trk) === g1["corners"] === g2["corners"] === {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"}];
check["S2 the levels of the C1 file (199, 210, 204, 206, 202, 203, 200, 201, 199) and the models (C, A4, A2, A3, A1, A2, A1, A1, C) = the bookkeeping's",
  (levOf /@ trk) === g1["levels"] === {199, 210, 204, 206, 202, 203, 200, 201, 199} && (modelOf /@ trk) === g1["types"]];
lamStar0 = AssociationMap[(c1["bounds"][#]["lamstar"] /. Global`r -> 0) &, trk];
check["S2 lambda*_p at r = 0 is a nonzero rational for every corner", AllTrue[Values[lamStar0], Element[#, Rationals] && # != 0 &]];
yC1[lab_String, nn_Association] := c1["bounds"][lab]["phaseOverPi"] + If[lamStar0[lab] > 0, 0, 1] + 2 nn[lab];
check["S2 y_b = phaseOverPi_p + arg(lambda*_p)/pi + 2 N_b, from the C1 file with the link's N, equals the link's y exactly (-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12)",
  AllTrue[trk, yC1[#, Nof] === yOf[#] &] && (yOf /@ trk) === {-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12}];
lco = <|"1" -> {0, 0, 0}, "2" -> {8, 0, -5}, "2'" -> {2, -3, 0}, "3" -> {-8, 3, 0}, "3'" -> {-2, 0, 0}, "4" -> {2, -3, 0}, "4'" -> {-2, 0, 0}, "5" -> {-2, 0, 0}, "6" -> {0, 0, 0}|>;
check["S2 l_p = log|lambda*_p| = a log 2 + b log 3 + c log 5 with the coefficient vectors used here (exp compared exactly with the link's lp and with |lambda*_p(0)|)",
  AllTrue[trk, Exp[link["lp"][#]] === 2^lco[#][[1]] 3^lco[#][[2]] 5^lco[#][[3]] === Abs[lamStar0[#]] &]];
kSh = AssociationMap[Round[yOf[#]/2] &, trk];
check["S2 principal lifts: k_b = round(y_b/2) = the link's kShift (|y_b - 2 k_b| < 1, never 1), N^pr = N - k = (5, 5, 5, 4, 4, 5, 4, 4, 5) = link Nprincipal = c3-one Mprincipal (= LR8C1/v-kraw2's)",
  AllTrue[trk, kSh[#] === link["kShift"][#] && Abs[yOf[#] - 2 kSh[#]] < 1 &] && (Nlist - (kSh /@ trk)) === {5, 5, 5, 4, 4, 5, 4, 4, 5} === Values[link["Nprincipal"]] === one["Mprincipal"]];
dSup2 = AssociationThread[trk -> (trk /. two["window"]["dSup"])];
dBar1 = AssociationThread[trk -> cd1["dBar"]];
check["S2 sup_{t >= 5} |psi_b + theta_b| (certified exact rationals of both implementations) < pi/2 for every label",
  AllTrue[Join[Values[dSup2], Values[dBar1]], Element[#, Rationals] && 0 < # < piLo/2 &]];
check["S2 (all t >= 5; v-ver V2) Im ell_b stays in (2 pi k_b - pi, 2 pi k_b + pi): sup|Im d_b| < pi (1 - |y_b - 2 k_b|) with the bounds of c3-two, of c3-one and of the link (boundUp < capLow), exact rationals, pi from below",
  AllTrue[trk, dSup2[#] < piLo (1 - Abs[yOf[#] - 2 kSh[#]]) && dBar1[#] < piLo (1 - Abs[yOf[#] - 2 kSh[#]]) &&
     link["principalBoundAllT"][#]["boundUp"] < link["principalBoundAllT"][#]["capLow"] &]];
info["DISCHARGE.  c3-one's (H) and c3-two's (H1)+(H2) are: for t >= 5 the continued logarithms (principal as t -> 0+) satisfy"];
info["  ell_b = ell1_b + 2 pi i N_b + theta_b, |theta_b| <= E_b(t), ell1_b, E_b of the C1 file 6afcd0bb, N = ", Nlist, ".  This is (L2) of the link"];
info["  (c2-link link-a A3 certified at t1 = 5; Step 7 by hand).  The checks above bind the three to the same files, labels, corners and N."];
(* the far end of the pinned code *)
vtText = txt[vtEventsFile];
farCodeOK[text_String] := StringContainsQ[text, "$log50 := $log50 = bLogR[50];"] &&
   StringContainsQ[text, "best = First[Ordering[boxes[[All, 2]], -1]];"] && StringContainsQ[text, "If[! AllTrue[others, boxes[[#, 2]] < boxes[[best, 1]] &], Return[$Failed]];"] &&
   StringContainsQ[text, "tmAddBall[VTCReTM[Ls[[best]]], bAdd[$log50, bScale[bPi[], I k0]]]"] &&
   StringContainsQ[text, "ef = tmAddBall[VTCReTM[Ls[[m]]], bAdd[$log50, bScale[bPi[], I k0]]];"];
check["S2 the far end of the pinned code (vt-events.wl, anchor-bound, lines 91-96, 154): e_f = Re ell_m + log 50 + i pi k0, m the label of maximal Re ell (code text)",
  farCodeOK[vtText]];
s8libText = txt[lr <> "/c3-one/s8-lib.wl"]; st8libText = txt[lr <> "/c3-two/st8-lib.wl"];
check["S2 both implementations use this far end with m = 2 (p7): c3-one s8-lib.wl (farLogVec = {1, 0, 2}, farJ = 2, posSym[\"far\", k0_]), c3-two st8-lib.wl posP[{\"far\", k0_}]",
  StringContainsQ[s8libText, "farLogVec = {1, 0, 2};"] && StringContainsQ[s8libText, "farJ = 2;"] &&
   StringContainsQ[s8libText, "posSym[\"far\", k0_] := levJ[farJ] tt + (avec[farJ] + farLogVec) . {lg2, lg3, lg5} + I pp k0 + xx[farJ];"] &&
   StringContainsQ[st8libText, "posP[{\"far\", k0_Integer}] := {Lv[[2]] tt + (lvec[[2]] + {1, 0, 2}) . lgs + ss^oo[[2]] dx[2], pp k0};"] &&
   lco["2"] + {1, 0, 2} === {9, 0, -3} && 2^1 5^2 == 50];
check["S2 the link's far-end label is 2 (p7) and its order by modulus is C1's (6 < 1 < 4' < 5 < 3' < 4 < 2' < 3 < 2)",
  link["farEndLabel"] === "2" && link["orderByModulus"] === c1["orderByModulus"] === {"6", "1", "4'", "5", "3'", "4", "2'", "3", "2"}];

(* ================================================================================================ *)
section["S3  a fourth enumeration of the (edge, obstacle) pairs (mine), and the window lemma"];
stringOf = AssociationMap[Function[lab, SelectFirst[def["strings"], #["label"] === lab &]], trk];
check["S3 defdata: canonFrom = 3/2; every string has jo = its tracker index; k0 = (0, 1, 1, 0, 0, 1, 0, 0, 1)",
  def["canonFrom"] === 3/2 && AllTrue[trk, stringOf[#]["jo"] === idxOf[#] &] && (stringOf[#]["k0"] & /@ trk) === {0, 1, 1, 0, 0, 1, 0, 0, 1}];
vertsOf[lab_String] := vertsOf[lab] = Join[{lbl[{stringOf[lab]["jo"], stringOf[lab]["nStart"]}]}, lbl /@ stringOf[lab]["canon"][[All, 1]], {"far"}];
sidesOf[lab_String] := stringOf[lab]["canon"][[All, 2]];
nEdges[lab_String] := Length[vertsOf[lab]] - 1;
edgeEnds[lab_String, e_Integer] := vertsOf[lab][[{e, e + 1}]];
k0Of[lab_String] := stringOf[lab]["k0"];
yy[{lab_String, n_Integer}] := yOf[lab] + 2 n;
yv[lab_String, v_] := If[v === "far", k0Of[lab], yy[v]];
reKey[v_] := If[v === "far", {210, lco["2"] + {1, 0, 2}}, {levOf[v[[1]]], lco[v[[1]]]}];
relSign[vec_List] := Sign[2^vec[[1]] 3^vec[[2]] 5^vec[[3]] - 1];
ord[p_, q_] := Module[{a = reKey[p], b = reKey[q]}, If[a[[1]] != b[[1]], Sign[a[[1]] - b[[1]]], relSign[a[[2]] - b[[2]]]]];
classOf[lab_String, e_Integer, o_] := Module[{ab = edgeEnds[lab, e], sA, sB, dBA},
   sA = ord[o, ab[[1]]]; sB = ord[o, ab[[2]]]; dBA = ord[ab[[2]], ab[[1]]];
   Which[sA == 0, If[yy[o] == yv[lab, ab[[1]]], "plateau@A", "same-level@A"], sB == 0, If[yy[o] == yv[lab, ab[[2]]], "plateau@B", "same-level@B"],
    sA dBA > 0 && sB dBA < 0, "crossing", sA dBA < 0, "far-behind", sB dBA > 0, "far-beyond", True, "??"]];
enumPairs[halfWidth_, ownStart_: True] := Flatten[Table[Module[{ab = edgeEnds[lab, e], ylo, yhi},
      ylo = Min[yv[lab, ab[[1]]], yv[lab, ab[[2]]]] - halfWidth; yhi = Max[yv[lab, ab[[1]]], yv[lab, ab[[2]]]] + halfWidth;
      Flatten[Table[Map[{"B1", lab, e, {c, #}} &, Select[Range[Ceiling[(ylo - yOf[c])/2], Floor[(yhi - yOf[c])/2]],
           ! MemberQ[ab, {c, #}] && (ownStart || {c, #} =!= vertsOf[lab][[1]]) &]], {c, trk}], 1]], {lab, trk}, {e, nEdges[lab]}], 2];
myPairs = enumPairs[2];
myClass = AssociationMap[classOf[#[[2]], #[[3]], #[[4]]] &, myPairs];
ownStartQ[k_] := k[[1]] === "B1" && k[[4]] === vertsOf[k[[2]]][[1]];
lastEdgeQ[k_] := k[[3]] === nEdges[k[[2]]];
info["my enumeration: ", Length[myPairs], " pairs; classes ", Sort[Tally[Values[myClass]]], "; own-start ", Count[myPairs, _?ownStartQ],
  "; on the last edges ", Count[myPairs, _?lastEdgeQ]];
check["S3 my enumeration (window half-width 2 pi, all nine labels, all n, the edge's ends excluded, the own start included): 4897 pairs = 1166 crossing + 615 + 570 same-level + 58 + 56 plateau + 1322 far-behind + 1110 far-beyond; 34 own-start pairs; 425 on the nine last edges",
  Length[myPairs] == 4897 && DuplicateFreeQ[myPairs] && Count[myPairs, _?ownStartQ] == 34 && Count[myPairs, _?lastEdgeQ] == 425 &&
   Sort[Tally[Values[myClass]]] === Sort[{{"crossing", 1166}, {"same-level@A", 615}, {"same-level@B", 570}, {"plateau@A", 58}, {"plateau@B", 56},
      {"far-behind", 1322}, {"far-beyond", 1110}}]];
check["S3 238 edges, 229 bends; no edge joins two lifts of one label; no edge joins two labels of equal level; every last edge starts at a lift of 2",
  Total[nEdges /@ trk] == 238 && Total[Length[stringOf[#]["canon"]] & /@ trk] == 229 &&
   AllTrue[Flatten[Table[{lab, e}, {lab, trk}, {e, nEdges[lab] - 1}], 1], Module[{ab = edgeEnds @@ #}, ab[[1, 1]] =!= ab[[2, 1]] && levOf[ab[[1, 1]]] != levOf[ab[[2, 1]]]] &] &&
   AllTrue[trk, edgeEnds[#, nEdges[#]][[1, 1]] === "2" &]];
(* window lemma: exact distance of the nearest lift outside the window *)
minOutOf[halfWidth_] := Min[Flatten[Table[Module[{ab = edgeEnds[lab, e], ya, yb, lo, hi, nLo, nHi},
       ya = Min[yv[lab, ab[[1]]], yv[lab, ab[[2]]]]; yb = Max[yv[lab, ab[[1]]], yv[lab, ab[[2]]]]; lo = ya - halfWidth; hi = yb + halfWidth;
       nLo = Ceiling[(lo - yOf[c])/2] - 1; nHi = Floor[(hi - yOf[c])/2] + 1;
       {ya - (yOf[c] + 2 nLo), (yOf[c] + 2 nHi) - yb}], {lab, trk}, {e, nEdges[lab]}, {c, trk}]]];
minOut = minOutOf[2];
windowLemmaOK[mo_, dsup_Association] := mo piLo > 2 Max[Values[dsup]];
check["S3 window lemma: every lift outside its edge's window lies at least (121/60) pi outside the edge's leading height range (exact, computed from MY window), and (121/60) pi > 2 max_b sup|psi_b + theta_b| for both implementations' bounds; = c3-two's minOut",
  minOut === 121/60 && two["window"]["minOut"] === 121/60 && windowLemmaOK[minOut, dSup2] && windowLemmaOK[minOut, dBar1]];
info["  the far end has no height deviation; an end vertex moves by at most max sup|d| = ", nfu[Max[Values[dSup2]], 5], " (c3-two), ", nfu[Max[Values[dBar1]], 5], " (c3-one)"];
nBends = Total[Length[stringOf[#]["canon"]] & /@ trk];
hairpins = Flatten[Table[With[{vv = vertsOf[lab]}, Map[{lab, # - 1} &, Select[Range[2, Length[vv] - 1], vv[[# - 1]] === vv[[# + 1]] &]]], {lab, trk}], 1];
check["S3 hairpins (V_{i-1} = V_{i+1}): exactly 8, at (1,1) between two visits of (3,-6), one in every string but T[1]",
  Length[hairpins] == 8 && Sort[hairpins[[All, 1]]] === Sort[DeleteCases[trk, "1"]] && AllTrue[hairpins, vertsOf[#[[1]]][[#[[2]] + 1]] === {"1", 1} && vertsOf[#[[1]]][[#[[2]]]] === {"3", -6} &]];

(* ================================================================================================ *)
section["S4  the two condition lists in canonical form; relations, expected signs; differences and decisions"];
condsOne = one["conditions"]; condsTwo = two["conditions"];
relOne[m_String] := Which[StringStartsQ[m, "c = Im"], "c", StringStartsQ[m, "f - |B - A|^2"], "f-l", StringStartsQ[m, "f = Re"], "f",
   StringStartsQ[m, "T = Im"], "T", StringStartsQ[m, "m_ab"], "m", StringStartsQ[m, "2 pi - sign"], "mu", StringStartsQ[m, "Re(ell_a"], "Re",
   m === "Re(B - A)", "Re", m === "Im(B - A)", "Im", StringStartsQ[m, "|Re(B - A)| - |Im(B - A)|"], "V", m === "Re(O - A)", "RePA", m === "Im(O - A)", "ImPA", True, "??" <> m];
relTwo = <|"c" -> "c", "fb" -> "f", "fa" -> "f-l", "T" -> "T", "m" -> "m", "mu" -> "mu", "Re" -> "Re", "Im" -> "Im", "V" -> "V", "RePA" -> "RePA", "ImPA" -> "ImPA"|>;
keyOne[c_Association] := Switch[c["kind"],
   "B1" | "S3", {"B1", c["string"], c["edge"], lbl[c["obstacle"]]},
   "B2", {"B2", c["string"], c["bend"], lbl[c["at"]]},
   "A", {"A", c["pair"], If[StringContainsQ[c["class"], "2pi side"], "2pi-|m|", "m"]},
   "B0", {"B0", c["pair"]},
   "S4", Switch[c["class"], "direction", {"S4", c["string"], "dir", ""}, "rotation", {"S4", c["string"], "rot", ""}, "non-vertical", {"S4", c["string"], "vert", ""},
    "C-start partner", {"S4", c["string"], "wedge", lbl[c["obstacle"]]}, _, {"??"}], _, {"??"}];
keyTwo[c_Association] := Module[{k = c["key"]}, If[k[[1]] === "B1", {"B1", k[[2]], k[[3]], k[[6]]}, k]];
condOne[c_Association] := {keyOne[c], relOne[c["margin"]]};
condTwo[c_Association] := {keyTwo[c], relTwo[c["relation"]]};
ck1 = condOne /@ condsOne; ck2 = condTwo /@ condsTwo;
check["S4 c3-one: 5368 = B1 4897 + S3 113 + B2 221 + A 72 + B0 36 + S4 29 conditions; c3-two: 5497 = B1 4897 + B2 221 + A 72 + B0 36 + DIR 238 + S4 33; no (key, relation) repeats",
  Length[condsOne] == 5368 && (Count[condsOne, x_ /; x["kind"] === #] & /@ {"B1", "S3", "B2", "A", "B0", "S4"}) === {4897, 113, 221, 72, 36, 29} &&
   Length[condsTwo] == 5497 && (Count[condsTwo, x_ /; x["kind"] === #] & /@ {"B1", "B2", "A", "B0", "DIR", "S4"}) === {4897, 221, 72, 36, 238, 33} &&
   DuplicateFreeQ[ck1] && DuplicateFreeQ[ck2] && FreeQ[ck1, "??", Infinity] && FreeQ[ck2, "??", Infinity]];
setEq[a_List, b_List] := DuplicateFreeQ[a] && DuplicateFreeQ[b] && Sort[a] === Sort[b];
b1One = Select[condsOne, #["kind"] === "B1" &]; s3One = Select[condsOne, #["kind"] === "S3" &]; b1Two = Select[condsTwo, #["kind"] === "B1" &];
kB1One = keyOne /@ b1One; kB1Two = keyTwo /@ b1Two;
check["S4 (B1) the 4897 (string, edge, obstacle) triples: c3-one's set = c3-two's set = MY enumeration (a fourth, independent; closes v-att F2 inside the assembly)",
  setEq[kB1One, kB1Two] && setEq[kB1One, myPairs]];
classMapOne = <|"regular" -> {"crossing"}, "same-level" -> {"same-level@A", "same-level@B"}, "last edge" -> {"far-behind"}, "far-behind" -> {"far-behind"},
   "far-beyond" -> {"far-beyond"}, "plateau" -> {"plateau@A", "plateau@B"}|>;
twoB1ByKey = AssociationThread[kB1Two -> b1Two];
check["S4 the classes agree pair by pair: my classes = c3-two's; c3-one's regular = crossing, same-level = same-level@A/@B, plateau = plateau@A/@B, far-behind and 'last edge' = far-behind (the latter exactly the 384 far-behind pairs on the last edges)",
  AllTrue[b1Two, myClass[keyTwo[#]] === #["class"] &] && AllTrue[b1One, MemberQ[classMapOne[#["class"]], myClass[keyOne[#]]] &] &&
   Sort[keyOne /@ Select[b1One, #["class"] === "last edge" &]] === Sort[Select[myPairs, lastEdgeQ[#] && myClass[#] === "far-behind" &]] &&
   Count[b1One, x_ /; x["class"] === "last edge"] == 384];
check["S4 every (B1), (S3) condition of c3-one and every (B1) condition of c3-two has the end points of its edge in the canonical string (far end with the string's k0), and its obstacle is neither end",
  AllTrue[Join[b1One, s3One], {lbl[#["A"]], If[#["B"] === "far", "far", lbl[#["B"]]]} === edgeEnds[#["string"], #["edge"]] && ! MemberQ[edgeEnds[#["string"], #["edge"]], lbl[#["obstacle"]]] &] &&
   AllTrue[b1Two, {#["key"][[4]], If[MatchQ[#["key"][[5]], {"far", _}], "far", #["key"][[5]]]} === edgeEnds[#["key"][[2]], #["key"][[3]]] &&
      If[MatchQ[#["key"][[5]], {"far", _}], #["key"][[5, 2]] === k0Of[#["key"][[2]]], True] &]];
check["S4 own-start pairs: 34 in both (c3-two's flag 'start' = mine)", Count[kB1One, _?ownStartQ] == 34 && Sort[keyTwo /@ Select[b1Two, TrueQ[#["start"]] &]] === Sort[Select[myPairs, ownStartQ]]];
b2One = Select[condsOne, #["kind"] === "B2" &]; b2Two = Select[condsTwo, #["kind"] === "B2" &];
check["S4 (B2): the 221 bends of both = the 229 bends minus the 8 hairpins, at the right vertex, with the canonical sides",
  setEq[keyOne /@ b2One, keyTwo /@ b2Two] && Length[b2One] == 221 &&
   Sort[{#[[2]], #[[3]]} & /@ (keyOne /@ b2One)] === Sort[Complement[Flatten[Table[{lab, i}, {lab, trk}, {i, Length[stringOf[lab]["canon"]]}], 1], hairpins]] &&
   AllTrue[b2One, lbl[#["at"]] === vertsOf[#["string"]][[#["bend"] + 1]] && #["side"] === sidesOf[#["string"]][[#["bend"]]] &] &&
   AllTrue[b2Two, #["key"][[4]] === vertsOf[#["key"][[2]]][[#["key"][[3]] + 1]] && #["expectedSign"] === sidesOf[#["key"][[2]]][[#["key"][[3]]]] &]];
check["S4 (A) 72 and (B0) 36: the same sets of keys (36 pairs in tracker order)",
  setEq[Select[ck1, #[[1, 1]] === "A" &], Select[ck2, #[[1, 1]] === "A" &]] && setEq[Select[ck1, #[[1, 1]] === "B0" &], Select[ck2, #[[1, 1]] === "B0" &]] &&
   Sort[Select[ck1, #[[1, 1]] === "B0" &][[All, 1, 2]]] === Sort[Subsets[trk, {2}]]];
common = Intersection[ck1, ck2]; only1 = Complement[ck1, ck2]; only2 = Complement[ck2, ck1];
info["common ", Length[common], ";  only c3-one ", Length[only1], " ", Sort[Tally[{#[[1, 1]], #[[2]]} & /@ only1]], ";  only c3-two ", Length[only2], " ", Sort[Tally[{#[[1, 1]], #[[2]]} & /@ only2]]];
lastKeys = Select[myPairs, lastEdgeQ[#] && myClass[#] === "far-behind" &];
platKeys = Select[myPairs, StringStartsQ[myClass[#], "plateau"] &];
t6start = {"B1", "6", 1, {"1", 8}};
check["S4 4870 common conditions; c3-one's 498 others are the c-sides of the 384 last-edge pairs, the c-sides of the 113 C-partner pairs (all plateau pairs but the start partner of T[6]) and the Re of the T[6] start partner; c3-two's 627 others are the foot relations of the 384 last-edge pairs, DIR (238) and 5 (S4) wedge conditions",
  Length[common] == 4870 && Sort[only1] === Sort[Join[{#, "c"} & /@ lastKeys, {#, "c"} & /@ DeleteCases[platKeys, t6start], {{{"S4", "6", "wedge", {"1", 8}}, "RePA"}}]] &&
   Sort[only2] === Sort[Join[{#, "f"} & /@ lastKeys, Select[ck2, #[[1, 1]] === "DIR" &],
      {{{"S4", "1", "wedge", {"6", -8}}, "RePA"}, {{"S4", "1", "wedge", {"6", -7}}, "RePA"}, {{"S4", "1", "wedge", {"6", -6}}, "RePA"},
       {{"S4", "6", "wedge", {"1", 9}}, "ImPA"}, {{"S4", "6", "wedge", {"1", 7}}, "c"}}]]];
sgn1 = AssociationThread[ck1 -> (#["expectedSign"] & /@ condsOne)];
sgn2 = AssociationThread[ck2 -> (#["expectedSign"] & /@ condsTwo)];
disagree = Select[common, sgn1[#] =!= sgn2[#] &];
check["S4 the expected signs agree on all 4870 common conditions (each +-1)", disagree === {} && AllTrue[common, MemberQ[{-1, 1}, sgn1[#]] &]];
If[disagree =!= {}, info["disagreements: ", Take[disagree, UpTo[10]]]];
info["common conditions by relation: ", Sort[Tally[#[[2]] & /@ common]]];
check["S4 the 113 C-turn and start-of-T[1] partner conditions: c3-one's (S3) foot relations ARE c3-two's (B1) relations (f - l > 0 on the 56 incoming legs, f < 0 on the 56 outgoing legs and at the start of T[1])",
  SubsetQ[common, condOne /@ s3One] && Count[condOne /@ s3One, x_ /; x[[2]] === "f-l" && sgn1[x] === 1] == 56 && Count[condOne /@ s3One, x_ /; x[[2]] === "f" && sgn1[x] === -1] == 57];
cSign2 = AssociationThread[kB1Two -> (#["cSign"] & /@ b1Two)];
cMin2 = AssociationThread[kB1Two -> ({#["cover12"]["cMinLB"], #["cover20"]["cMinLB"]} & /@ b1Two)];
cCert2Q[k_] := MemberQ[{-1, 1}, cSign2[k]] && Module[{cm = cMin2[k]}, If[AllTrue[cm, MissingQ], twoB1ByKey[k]["relation"] === "c", AllTrue[cm, NumericQ[#] && # > 0 &]]];
check["S4 D1 (the 384 far-behind pairs on the last edges): c3-one certifies c with its expected sign; c3-two certifies the SAME constant sign of c (cSign, cMinLB > 0 on every piece and tail of both covers) and records c as its relation of record for 223 of them (finding F1: f < 0 fails on part of [5, oo) there) and f < 0 for the other 161",
  AllTrue[lastKeys, cCert2Q[#] && cSign2[#] === sgn1[{#, "c"}] &] && Count[lastKeys, k_ /; twoB1ByKey[k]["relationOfRecord"] === "c"] == 223 &&
   Count[lastKeys, k_ /; twoB1ByKey[k]["relationOfRecord"] === "fb"] == 161];
check["S4 D2 (the 113 plateau c-sides): c3-one certifies them as conditions (one segment [5, oo)); c3-two certifies the same constant sign of c (cSign, cMinLB > 0 on both covers): +1 at the 56 incoming legs, -1 at the 56 outgoing legs and at the start of T[1]",
  AllTrue[DeleteCases[platKeys, t6start], cCert2Q[#] && cSign2[#] === sgn1[{#, "c"}] &] &&
   Sort[Tally[sgn1[{#, "c"}] & /@ DeleteCases[platKeys, t6start]]] === {{-1, 57}, {1, 56}}];
check["S4 D2 the far pairs (2432): c3-two certifies a constant sign of c for every one of them (information beyond (B1))",
  AllTrue[Select[myPairs, StringStartsQ[myClass[#], "far"] &], cCert2Q] && Count[myPairs, k_ /; StringStartsQ[myClass[k], "far"]] == 2432];
b0Key[a_String, b_String] := If[idxOf[a] < idxOf[b], {{"B0", {a, b}}, 1}, {{"B0", {b, a}}, -1}];
b0Sgn[i_Integer, a_String, b_String] := Module[{kk = b0Key[a, b]}, kk[[2]] Lookup[If[i == 1, sgn1, sgn2], Key[{kk[[1]], "Re"}], Missing[]]];
dirTwo = Select[condsTwo, #["kind"] === "DIR" &];
check["S4 D3 (DIR, 238, c3-two only): for the 229 edges not ending at the far end Re(B - A) = Re(ell_{label B} - ell_{label A}) EXACTLY (the lift integers are imaginary), so DIR is the (B0) condition of that pair (both certify it, the signs agree); for the 9 last edges Re(B - A) = log 50 exactly (A a lift of 2, the far end log 50 + Re ell_2 + i pi k0), > 0",
  Length[dirTwo] == 238 && AllTrue[dirTwo, Function[c, Module[{ab = edgeEnds[c["key"][[2]], c["key"][[3]]]},
       If[ab[[2]] === "far", ab[[1, 1]] === "2" && c["expectedSign"] === 1 && c["weight"] === {0, 0} &&
         Expand[ToExpression[c["leadingForm"]] - (Global`lg2 + 2 Global`lg5)] === 0,
        c["expectedSign"] === b0Sgn[1, ab[[2, 1]], ab[[1, 1]]] === b0Sgn[2, ab[[2, 1]], ab[[1, 1]]]]]]]];
info["  last-edge DIR leading forms: ", DeleteDuplicates[#["leadingForm"] & /@ Select[dirTwo, edgeEnds[#["key"][[2]], #["key"][[3]]][[2]] === "far" &]]];
mKey16 = {{"A", {"1", "6"}, "m"}, "m"}; cPairKey = {{"B0", {"1", "6"}}, "Re"};
check["S4 D4 ((S4) partner conditions): c3-one's Re((1,8) - (6,1)) = Re(ell_1 - ell_6) and c3-two's Re((6,n) - (1,0)) = -Re(ell_1 - ell_6) are the (B0) C pair exactly; Im((1,8) - (6,1)) = m_16 (n_16 = -7) is the (A) node pair; Im((1,9) - (6,1)) = m_16 + 2 pi; c3-two's wedge c of (1,7) is the (B1) same-level condition of T[6] e1: every sign agrees",
  sgn2[cPairKey] === 1 && sgn1[cPairKey] === 1 && sgn1[{{"S4", "6", "wedge", {"1", 8}}, "RePA"}] === 1 &&
   AllTrue[{-8, -7, -6}, sgn2[{{"S4", "1", "wedge", {"6", #}}, "RePA"}] === -1 &] &&
   sgn1[mKey16] === sgn2[mKey16] === 1 && SelectFirst[condsOne, keyOne[#] === {"A", {"1", "6"}, "m"} &]["n"] === -7 && Round[(yOf["1"] - yOf["6"])/2] === -7 &&
   sgn1[{{"S4", "6", "wedge", {"1", 8}}, "ImPA"}] === sgn2[{{"S4", "6", "wedge", {"1", 8}}, "ImPA"}] === 1 && sgn2[{{"S4", "6", "wedge", {"1", 9}}, "ImPA"}] === 1 &&
   sgn2[{{"S4", "6", "wedge", {"1", 7}}, "c"}] === sgn1[{{"B1", "6", 1, {"1", 7}}, "c"}] === sgn2[{{"B1", "6", 1, {"1", 7}}, "c"}] === -1];
check["S4 D5 (A): n_ab is never a tie (y_a - y_b is never an odd integer); |y_a - y_b - 2 n_ab| >= 1/60 except the node pair (0); the expected sign of the 35 bounded pairs is sign(y_a - y_b - 2 n_ab) in both; the node pair's +1 comes from the first corrections in both (v-att N6)",
  AllTrue[Subsets[trk, {2}], ! (IntegerQ[yOf[#[[1]]] - yOf[#[[2]]]] && OddQ[yOf[#[[1]]] - yOf[#[[2]]]]) &] &&
   AllTrue[DeleteCases[Subsets[trk, {2}], {"1", "6"}], Function[pr, Module[{mq = yOf[pr[[1]]] - yOf[pr[[2]]] - 2 Round[(yOf[pr[[1]]] - yOf[pr[[2]]])/2]},
       Abs[mq] >= 1/60 && sgn1[{{"A", pr, "m"}, "m"}] === Sign[mq] === sgn2[{{"A", pr, "m"}, "m"}]]]] &&
   yOf["1"] - yOf["6"] - 2 Round[(yOf["1"] - yOf["6"])/2] === 0];
check["S4 the (B0) expected signs are the level order for the 35 pairs on different levels (both) and +1 for the C pair (1, 6)",
  AllTrue[DeleteCases[Subsets[trk, {2}], {"1", "6"}], sgn1[{{"B0", #}, "Re"}] === Sign[levOf[#[[1]]] - levOf[#[[2]]]] === sgn2[{{"B0", #}, "Re"}] &]];
check["S4 the (S4) expected signs: starts outward for 1, 2', 3', 4, 4', 5, 6 and inward for 2, 3; rotation +1 for T[1], -1 for the others (the two inward starts clockwise); non-vertical +1 (both)",
  (sgn1[{{"S4", #, "dir", ""}, "Re"}] & /@ trk) === (sgn2[{{"S4", #, "dir", ""}, "Re"}] & /@ trk) === {1, -1, 1, -1, 1, 1, 1, 1, 1} &&
   (sgn1[{{"S4", #, "rot", ""}, "Im"}] & /@ trk) === (sgn2[{{"S4", #, "rot", ""}, "Im"}] & /@ trk) === {1, -1, -1, -1, -1, -1, -1, -1, -1} &&
   AllTrue[trk, sgn1[{{"S4", #, "vert", ""}, "V"}] === sgn2[{{"S4", #, "vert", ""}, "V"}] === 1 &]];
s4signs = AssociationMap[Function[lab, SelectFirst[cd1["conds"], Function[c, c["kind"] === "S4" && c["class"] === "non-vertical" && c["string"] === lab]]["signs"]], trk];
check["S4 the non-vertical margins coincide: c3-one Re((sR + i sI)(B - A)) with (sR, sI) = (its dir sign, its rot sign) and c3-two V = sgRe Re(B - A) - sgIm Im(B - A) are both |Re(B - A)| - |Im(B - A)| when the dir and rot signs hold",
  AllTrue[trk, s4signs[#] === {sgn1[{{"S4", #, "dir", ""}, "Re"}], sgn1[{{"S4", #, "rot", ""}, "Im"}]} &]];

(* ================================================================================================ *)
section["S5  both implementations certify every condition on two covers of [5, infinity)"];
(* c3-one: the six certificate parts *)
shaConds = sha[lr <> "/c3-one/data/s8-conds.m"]; shaLib1 = sha[lr <> "/c3-one/s8-lib.wl"]; shaB1 = sha[lr <> "/c3-one/s8-b.wls"];
check["S5 c3-one: stab-one.m lists the conditions of s8-conds.m in the same order (ids, expected signs = sgn, schedules = sched); every schedule is the single segment {5, infinity, expected sign}; no exception",
  (#["id"] & /@ condsOne) === (#["id"] & /@ cd1["conds"]) && (#["expectedSign"] & /@ condsOne) === (#["sgn"] & /@ cd1["conds"]) &&
   (#["schedule"] & /@ condsOne) === (#["sched"] & /@ cd1["conds"]) && AllTrue[condsOne, #["schedule"] === {{5, Infinity, #["expectedSign"]}} &] &&
   one["exceptions"] === {} && cd1["exceptions"] === {}];
T1of = <|"A" -> 20, "B" -> 12|>; gridOf = <|"A" -> {5, 6, 7, 8, 9, 10, 11, 12, 14, 16, 18, 20}, "B" -> {5, 11/2, 6, 13/2, 7, 15/2, 8, 9, 10, 11, 12}|>;
tilesQ[pcs_, a_, b_] := pcs =!= {} && pcs[[1, 1]] == a && pcs[[-1, 2]] == b && AllTrue[Range[Length[pcs] - 1], pcs[[#, 2]] == pcs[[# + 1, 1]] &];
condOK1[c_Association, g_String] := Module[{segs = c["segments"], sg, pcs},
   Length[segs] == 1 && (sg = segs[[1]]; pcs = SortBy[sg["pieces"], First];
     sg["lo"] === 5 && sg["hi"] === Infinity && sg["sgn"] === c["sched"][[1, 3]] && sg["fails"] === {} &&
      tilesQ[pcs, 5, T1of[g]] && pcs[[All, {1, 2}]] === Partition[gridOf[g], 2, 1] && AllTrue[pcs, #[[3]] === 0 && #[[4]] > 0 &] &&
      AssociationQ[sg["tail"]] && TrueQ[sg["tail"]["ok"]] && sg["tail"]["lb"] > 0)];
partOK1[pt_Association, g_String, p_Integer] := pt["grid"] === g && pt["T1"] === T1of[g] && pt["gridPts"] === gridOf[g] && pt["part"] === p && pt["nParts"] === 3 &&
   pt["verdict"] === "CERTIFIED" && pt["shaConds"] === shaConds && pt["shaLib"] === shaLib1 && pt["shaScript"] === shaB1 && pt["NHyp"] === Nlist &&
   pt["inputs"]["enc"] === shaC1 && pt["inputs"]["def"] === shaDef && pt["nAll"] === 5368;
idsCd = #["id"] & /@ cd1["conds"];
min1 = <||>; cover1Idx = <|"A" -> {}, "B" -> {}|>; okParts = True; okConds = True; okIds = True;
If[! pendingQ, Do[Module[{pt = Global`pkgGet[partFile[g, p]], cs},
     cs = pt["conditions"];
     okParts = okParts && partOK1[pt, g, p] && (cs[[All, "idx"]] === pt["selIdx"]);
     okIds = okIds && AllTrue[cs, idsCd[[#["idx"]]] === #["id"] && cd1["conds"][[#["idx"]]]["sched"] === #["sched"] &];
     okConds = okConds && AllTrue[cs, condOK1[#, g] &];
     cover1Idx[g] = Join[cover1Idx[g], cs[[All, "idx"]]];
     Do[Module[{pcs = c["segments"][[1]]["pieces"], tl = c["segments"][[1]]["tail"]["lb"], prev = Lookup[min1, c["idx"], <||>]},
        min1[c["idx"]] = Join[prev, <|g <> "56" -> Min[Select[pcs, #[[2]] <= 6 &][[All, 4]]], g <> "all" -> Min[Append[pcs[[All, 4]], tl]], g <> "tail" -> tl,
           g <> "pcs" -> Min[pcs[[All, 4]]], g <> "w" -> c["weight"]|>]], {c, cs}];
     ClearAll[pt]], {g, {"A", "B"}}, {p, 3}]];
checkP["S5 c3-one: each of the six parts is bound to this record file, library and script (sha256), has T1 = 20 (A) / 12 (B), the grid of record, 3 parts, verdict CERTIFIED, NHyp = N, the C1 file and defdata",
  okParts];
checkP["S5 c3-one: in each cover the three parts cover the 5368 conditions exactly once; the ids and schedules are the record's", okIds &&
   AllTrue[{"A", "B"}, Sort[cover1Idx[#]] === Range[5368] &]];
checkP["S5 c3-one, cover A ([5, 20] + tail t >= 20) and cover B ([5, 12] + tail t >= 12): for every condition the pieces are the grid pieces, tile [5, T1] exactly, are certified at depth 0 with a positive lower bound, no failure, and the tail box is certified with a positive lower bound",
  okConds];
s8bText = txt[lr <> "/c3-one/s8-b.wls"];
tailCode1OK[tb_String, tl_String] := StringContainsQ[tb, "tailBox = boxTail[T1];"] && StringContainsQ[tb, "First[gridPts] == 5 && Last[gridPts] == T1"] &&
   StringContainsQ[tb, "res = Table[Map[certifySeg[c, #, T1, maxDepth, tailBox, gridPts] &, c[\"sched\"]], {c, conds}];"] &&
   StringContainsQ[tl, "boxTail[T1_] := Module[{s1 = expNegUp[T1/2]}, If[! (T1 >= 5), Abort[]];"] &&
   StringContainsQ[tl, "mkBoxData[{0, upB[1/T1]}, {0, s1}, {0, upB[T1 s1]}, {T1, Infinity}]]"];
tailCode2OK[tl_String] := StringContainsQ[tl, "Do[rec[g, g + 1/2, 0], {g, 5, T1 - 1/2, 1/2}];"] && StringContainsQ[tl, "tail = certBox[cond, mkBox[T1, Infinity]];"] &&
   StringContainsQ[tl, "slo = If[tb === Infinity, 0, Min[expNeg[tb/2]]];"] && StringContainsQ[tl, "shi = Max[expNeg[ta/2]];"];
check["S5 (v-att F3, by the code of record) the tail box starts at the end of the grid: c3-one s8-b.wls (sha256 = the parts' shaScript) builds tailBox = boxTail[T1] with the grid checked to end at T1, and boxTail[T1] is the box of all t >= T1 (u in [0, 1/T1], s in [0, e^{-T1/2}], v in [0, T1 e^{-T1/2}]); c3-two st8-lib.wl (sha256 = the covers' library) certifies the half-unit pieces of [5, T1] and mkBox[T1, Infinity] with s in [0, e^{-T1/2}]",
  tailCode1OK[s8bText, s8libText] && tailCode2OK[st8libText] && sha[lr <> "/c3-two/st8-lib.wl"] === two["inputs"]["library"]];
(* c3-two: the two covers *)
allowedRel2[c_Association] := Union[{c["relation"]}, If[MemberQ[{"far-behind", "far-beyond"}, c["class"]], {"c", "fb", "fa"}, {}]];
condOK2[c_Association] := TrueQ[c["allPiecesAndTailCertified"]] && c["maxDepth"] === 0 && SubsetQ[allowedRel2[c], c["relationsUsed"]] &&
   NumericQ[c["minLB"]] && c["minLB"] > 0 && NumericQ[c["tailLB"]] && c["tailLB"] > 0 &&
   If[c["relationsUsed"] =!= {c["relation"]}, MemberQ[{-1, 1}, c["cSign"]] && NumericQ[c["cMinLB"]] && c["cMinLB"] > 0, True];
pieceStatusOK2[ps_List, tt_Integer] := ps[[All, "piece"]] === Append[Partition[Range[5, tt, 1/2], 2, 1], {tt, Infinity}] &&
   AllTrue[ps, #["certified"] === 5497 && #["failed"] === 0 && #["status"] === "ALL CERTIFIED" && #["maxDepth"] === 0 &];
cov2 = <||>;
If[! pendingQ, Do[Module[{cv = Global`pkgGet[coverFile[tt]]}, cov2[tt] = <|"T1" -> cv["T1"], "inputs" -> cv["inputs"], "hypN" -> cv["hypN"], "keys" -> (#["key"] & /@ cv["conditions"]),
       "rel" -> (#["relation"] & /@ cv["conditions"]), "sgn" -> (#["expectedSign"] & /@ cv["conditions"]), "okc" -> (condOK2 /@ cv["conditions"]),
       "ps" -> cv["pieceStatus"], "cW" -> (#["cWeight"] & /@ cv["conditions"]),
       "sub" -> (KeyTake[#, {"minLB", "minLBpiece", "minLB56", "tailLB", "maxDepth", "relationsUsed", "cMinLB", "footPieces", "footOnTail", "allPiecesAndTailCertified"}] & /@ cv["conditions"])|>;
     ClearAll[cv]], {tt, {12, 20}}]];
checkP["S5 c3-two: both cover files are the T1 = 12 and T1 = 20 runs of the frozen script and library (their sha256 recorded), with the same inputs; their conditions are stab-two.m's in the same order (keys, relations, expected signs)",
  cov2[12]["T1"] === 12 && cov2[20]["T1"] === 20 && cov2[12]["inputs"] === cov2[20]["inputs"] === two["inputs"] &&
   (trk /. cov2[12]["hypN"]) === Nlist && (trk /. cov2[20]["hypN"]) === Nlist &&
   AllTrue[{12, 20}, cov2[#]["keys"] === (#["key"] & /@ condsTwo) && cov2[#]["rel"] === (#["relation"] & /@ condsTwo) && cov2[#]["sgn"] === (#["expectedSign"] & /@ condsTwo) &]];
checkP["S5 c3-two, both covers: every condition certified on every piece and on the tail (allPiecesAndTailCertified, depth 0, positive minima), with its own relation or, for far pairs only, c of a certified constant sign / the other foot relation",
  AllTrue[{12, 20}, AllTrue[cov2[#]["okc"], TrueQ] &]];
checkP["S5 c3-two, both covers: the pieces are exactly the half-unit pieces of [5, T1] plus the tail {T1, infinity}, each with 5497 of 5497 certified, 0 failed, depth 0; stab-two.m's pieceStatus and per-condition cover records are these",
  pieceStatusOK2[cov2[12]["ps"], 12] && pieceStatusOK2[cov2[20]["ps"], 20] && two["pieceStatus"]["cover12"] === cov2[12]["ps"] && two["pieceStatus"]["cover20"] === cov2[20]["ps"] &&
   (#["cover12"] & /@ condsTwo) === cov2[12]["sub"] && (#["cover20"] & /@ condsTwo) === cov2[20]["sub"]];
checkP["S5 c3-two's relation of record: the expected relation everywhere except the 223 last-edge pairs (c, certified constant sign); certifiedMinMargin > 0 for all 5497",
  Sort[keyTwo /@ Select[condsTwo, #["relationOfRecord"] =!= #["relation"] &]] === Sort[Select[lastKeys, twoB1ByKey[#]["relationOfRecord"] === "c" &]] &&
   Length[Select[lastKeys, twoB1ByKey[#]["relationOfRecord"] === "c" &]] == 223 && AllTrue[condsTwo, NumericQ[#["certifiedMinMargin"]] && #["certifiedMinMargin"] > 0 &]];

(* ================================================================================================ *)
section["S6  compilations: weights, leading forms, exact C1 and T1"];
w1 = AssociationThread[idsCd -> cd1["weights"]]; F01 = AssociationThread[idsCd -> cd1["F0"]];
lead1 = AssociationThread[idsCd -> (Lookup[#, "lead", Missing[]] & /@ cd1["conds"])];
one1ByCK = AssociationThread[ck1 -> condsOne]; two2ByCK = AssociationThread[ck2 -> condsTwo];
wDiff = Select[common, w1[one1ByCK[#]["id"]] =!= two2ByCK[#]["weight"] &];
check["S6 the two implementations normalise each of the 4870 common conditions by the same weight t^k s^m", wDiff === {}];
If[wDiff =!= {}, info["weight differences: ", Length[wDiff], " e.g. ", Take[{#, w1[one1ByCK[#]["id"]], two2ByCK[#]["weight"]} & /@ wDiff, UpTo[6]]]];
info["weights of the common conditions: ", Sort[Tally[two2ByCK[#]["weight"] & /@ common]]];
keyIdx2 = AssociationThread[(#["key"] & /@ condsTwo) -> Range[Length[condsTwo]]];
checkP["S6 the 384 last-edge c-sides: c3-one's weight of c = c3-two's cWeight (t), both covers", AllTrue[lastKeys, Module[{i = keyIdx2[twoB1ByKey[#]["key"]]},
     w1[one1ByCK[{#, "c"}]["id"]] === cov2[12]["cW"][[i]] === cov2[20]["cW"][[i]] === {1, 0}] &]];
psiPath[lab_String] := (c1["bounds"][lab]["logLamStarCan"] - (c1["bounds"][lab]["logLamStarCan"] /. Global`r -> 0)) /. Global`r -> Exp[I Pi/20] Global`s;
psiS[lab_String] := psiPath[lab] + Log[1 + c1["bounds"][lab]["cAlongPathS"]];
psiSer = AssociationMap[Normal[Series[psiS[#], {Global`s, 0, 9}]] &, trk];
oOrd = Table[Min[Select[Range[0, 9], Simplify[Coefficient[psiSer[lab], Global`s, #]] =!= 0 &]], {lab, trk}];
check["S6 the s-orders o_b of psi_b along the path (C1 file): (1, 2, 4, 2, 6, 2, 2, 2, 1) in tracker order", oOrd === {1, 2, 4, 2, 6, 2, 2, 2, 1}];
D0 = Table[Simplify[Coefficient[psiSer[trk[[j]]], Global`s, oOrd[[j]]]], {j, 9}];
info["D_b(0) = lim psi_b/s^o_b: ", Thread[trk -> D0]];
lfValue[str_String, dz_List] := N[ToExpression[str] /. {Global`pp -> Pi, Global`lg2 -> Log[2], Global`lg3 -> Log[3], Global`lg5 -> Log[5],
      Global`dx[jj_Integer] :> Re[dz[[jj]]], Global`dy[jj_Integer] :> Im[dz[[jj]]]}, 40];
lfExact[str_String, dz_List] := ToExpression[str] /. {Global`pp -> Pi, Global`lg2 -> Log[2], Global`lg3 -> Log[3], Global`lg5 -> Log[5],
     Global`dx[jj_Integer] :> ComplexExpand[Re[dz[[jj]]]], Global`dy[jj_Integer] :> ComplexExpand[Im[dz[[jj]]]]};
lfCompare[dz_List, f0_Association, cks_List] := Select[cks, Module[{a = f0[one1ByCK[#]["id"]], b = lfValue[two2ByCK[#]["leadingForm"], dz]},
     ! (NumericQ[a] && NumericQ[b] && Abs[a - b] <= 10^-8 (1 + Abs[b]))] &];
lfDiff = lfCompare[D0, F01, common];
check["S6 (numerical consistency) for all 4870 common conditions c3-one's certified leading normalised form F0 equals c3-two's exact t^0 s^0 coefficient evaluated at D_b(0), to 1e-8", lfDiff === {}];
If[lfDiff =!= {}, info["leading-form differences: ", Length[lfDiff], " e.g. ", Take[{#, F01[one1ByCK[#]["id"]], lfValue[two2ByCK[#]["leadingForm"], D0]} & /@ lfDiff, UpTo[5]]]];
check["S6 c3-one's F0 has the expected sign of every one of its 5368 conditions", AllTrue[condsOne, Sign[F01[#["id"]]] == #["expectedSign"] &]];
ptYL[lab_String, v_] := If[v === "far", {k0Of[lab], 210}, {yy[v], levOf[v[[1]]]}];
cross1[lab_String, e_Integer, ob_] := Module[{pa = ptYL[lab, vertsOf[lab][[e]]], pb = ptYL[lab, vertsOf[lab][[e + 1]]], po = {yy[ob], levOf[ob[[1]]]}},
   (po[[1]] - pa[[1]]) (pb[[2]] - pa[[2]]) - (po[[2]] - pa[[2]]) (pb[[1]] - pa[[1]])];
turn1[lab_String, i_Integer] := Module[{pp0 = ptYL[lab, vertsOf[lab][[i]]], pv = ptYL[lab, vertsOf[lab][[i + 1]]], pw = ptYL[lab, vertsOf[lab][[i + 2]]]},
   (pw[[1]] - pv[[1]]) (pv[[2]] - pp0[[2]]) - (pw[[2]] - pv[[2]]) (pv[[1]] - pp0[[1]])];
crossKeys = Select[myPairs, myClass[#] === "crossing" &];
crossC1 = AssociationMap[cross1[#[[2]], #[[3]], #[[4]]] &, crossKeys];
check["S6 the 1166 crossings: the exact leading coefficient C1 = (y_O - y_A)(L_B - L_A) - (L_O - L_A)(y_B - y_A) (C2's y, C1's levels) is nonzero, its sign is the expected sign of both, c3-two's leading form is pi C1 exactly, c3-one's lead C1 equals it",
  Length[crossKeys] == 1166 && AllTrue[crossKeys, crossC1[#] != 0 && Sign[crossC1[#]] === sgn1[{#, "c"}] === sgn2[{#, "c"}] &&
      Simplify[ToExpression[two2ByCK[{#, "c"}]["leadingForm"]] - Global`pp crossC1[#]] === 0 && lead1[one1ByCK[{#, "c"}]["id"]]["C1"] === crossC1[#] &]];
crossRatio = Min[Abs[crossC1[#]]/Abs[levOf[edgeEnds[#[[2]], #[[3]]][[2, 1]]] - levOf[edgeEnds[#[[2]], #[[3]]][[1, 1]]]] & /@ crossKeys];
check["S6 no crossing of order 1/t, none degenerate to all orders: min |C1|/|L_B - L_A| = 23/660 (T[6] e1 at E5&E6: the limiting vertical distance 23 pi/660 = 0.1095 = (23/1320) 2 pi)",
  crossRatio === 23/660];
sameKeys = Select[myPairs, StringStartsQ[myClass[#], "same-level"] && ! lastEdgeQ[#] &];
check["S6 the " <> ToString[Length[sameKeys]] <> " same-level pairs off the last edges: C1 != 0, sign = the expected sign of both, c3-two's leading form = pi C1",
  AllTrue[sameKeys, cross1[#[[2]], #[[3]], #[[4]]] != 0 && Sign[cross1[#[[2]], #[[3]], #[[4]]]] === sgn1[{#, "c"}] === sgn2[{#, "c"}] &&
     Simplify[ToExpression[two2ByCK[{#, "c"}]["leadingForm"]] - Global`pp cross1[#[[2]], #[[3]], #[[4]]]] === 0 &]];
lastC = AssociationMap[-(levOf[#[[4, 1]]] - 210) (k0Of[#[[2]]] - yy[edgeEnds[#[[2]], #[[3]]][[1]]]) &, lastKeys];
check["S6 the 384 last-edge far-behind pairs: the exact leading t-coefficient of c is -(L_O - 210) pi (k0 - y_A) != 0; its sign = c3-one's expected sign = c3-two's cSign; c3-one's F0 = this value",
  AllTrue[lastKeys, lastC[#] != 0 && Sign[lastC[#]] === sgn1[{#, "c"}] === cSign2[#] && Abs[F01[one1ByCK[{#, "c"}]["id"]] - N[Pi lastC[#], 30]] < 10^-8 (1 + Abs[N[Pi lastC[#]]]) &]];
info["  min over the last-edge pairs of |leading c|/t = ", nf[Pi Min[Abs[Values[lastC]]]], " (pi x ", Min[Abs[Values[lastC]]], ")"];
turnT1 = AssociationMap[turn1[#["key"][[2]], #["key"][[3]]] &, b2Two];
check["S6 the 221 turns: T1 = (y_W - y_V)(L_V - L_P) - (L_W - L_V)(y_V - y_P) (far end: y = k0, level 210) is nonzero, sign T1 = the canonical side = the expected sign of both, c3-two's leading form = pi T1, c3-one's lead T1 = T1; min |T1| = 1/5 (the pass at E4&E5 of T[4'])",
  AllTrue[b2Two, turnT1[#] != 0 && Sign[turnT1[#]] === #["expectedSign"] === sgn1[{keyTwo[#], "T"}] && Simplify[ToExpression[#["leadingForm"]] - Global`pp turnT1[#]] === 0 &&
      lead1[one1ByCK[{keyTwo[#], "T"}]["id"]]["T1"] === turnT1[#] &] && Min[Abs[Values[turnT1]]] === 1/5];

(* ================================================================================================ *)
section["S7  the margin table, the degenerate conditions, the constants"];
idxOfId = AssociationThread[idsCd -> Range[Length[idsCd]]];
m1[ck_] := If[pendingQ, Missing[], min1[idxOfId[one1ByCK[ck]["id"]]]];
best1[ck_] := Module[{m = m1[ck]}, Max[m["Aall"], m["Ball"]]];
m2rec[ck_] := two2ByCK[ck];
best2[ck_] := m2rec[ck]["certifiedMinMargin"];
min56of2[ck_] := Min[m2rec[ck]["cover12"]["minLB56"], m2rec[ck]["cover20"]["minLB56"]] ;
tail20of2[ck_] := m2rec[ck]["cover20"]["tailLB"];
cBest2[k_] := Max[cMin2[k]];
uRows = {
   {"(A) y_a - y_b not in 2Z", Select[common, #[[1, 1]] === "A" && #[[2]] === "m" && #[[1, 2]] =!= {"1", "6"} &], "dist(pi (y_a - y_b), 2 pi Z) >= pi/60", "1", 2},
   {"(A) the node pair (1, 6)", {mKey16}, "m_16 = 4 sin(pi/20) s + O(s^3)", "s", 2},
   {"(A) the side 2 pi - |m_ab|", Select[common, #[[1, 1]] === "A" && #[[2]] === "mu" &], "2 pi - |m_ab| > pi", "1", 2},
   {"(B0) different levels", Select[common, #[[1, 1]] === "B0" && #[[1, 2]] =!= {"1", "6"} &], "(L_a - L_b) t + l_a - l_b", "t", 2},
   {"(B0) the C pair (1, 6)", {cPairKey}, "Re(ell_1 - ell_6) = 4 cos(pi/20) s + O(s^3)", "s", 2},
   {"(B1) regular crossings", {#, "c"} & /@ crossKeys, "pi (C1 t + C0), C1 != 0, |C1|/|dL| >= 23/660", "t", 2},
   {"(B1) same-level pairs", {#, "c"} & /@ Select[myPairs, StringStartsQ[myClass[#], "same-level"] &], "pi C1 t, C1 = dy dL (2 pi dn log 50 on the last edges)", "t / 1", 2},
   {"(B1) far-behind on the last edges: c", {#, "c"} & /@ lastKeys, "-(L_O - 210) pi (k0 - y_A) t", "t", 3},
   {"(B1) foot behind the edge: f < 0", Select[common, #[[1, 1]] === "B1" && myClass[#[[1]]] === "far-behind" &], "f/t^2 -> (L_O - L_A)(L_B - L_A) < 0", "t^2", 2},
   {"(B1) foot beyond the edge: f > l", Select[common, #[[1, 1]] === "B1" && myClass[#[[1]]] === "far-beyond" &], "(f - l)/t^2 -> (L_O - L_B)(L_B - L_A) > 0", "t^2", 2},
   {"(B1) C partner behind the vertex: f < 0", Select[common, #[[1, 1]] === "B1" && StringStartsQ[myClass[#[[1]]], "plateau"] && #[[2]] === "f" &], "-f = 4 cos(pi/20) |dL| t s + ...", "t s", 2},
   {"(B1) C partner beyond the vertex: f > l", Select[common, #[[1, 1]] === "B1" && StringStartsQ[myClass[#[[1]]], "plateau"] && #[[2]] === "f-l" &], "f - l = 4 cos(pi/20) |dL| t s + ...", "t s", 2},
   {"(B1) start partner (1,8) of T[6]: c > 0", {{t6start, "c"}}, "c = 4 sin(pi/20) 11 t s + ...", "t s", 2},
   {"(B1) plateau c-sides (constant sign)", {#, "c"} & /@ DeleteCases[platKeys, t6start], "c = -+4 sin(pi/20) |dL| t s + ...", "t s", 3},
   {"(B2) turns", Select[common, #[[1, 1]] === "B2" &], "pi (T1 t + T0), T1 != 0, |T1| >= 1/5", "t", 2},
   {"(S4) start direction", Select[common, #[[1, 1]] === "S4" && #[[1, 3]] === "dir" &], "Re(B - A) = dL t + ...", "t", 2},
   {"(S4) start rotation", Select[common, #[[1, 1]] === "S4" && #[[1, 3]] === "rot" &], "Im(B - A) -> pi dy (min pi/60, T[4'])", "1", 2},
   {"(S4) first edge not vertical", Select[common, #[[1, 1]] === "S4" && #[[1, 3]] === "vert" &], "|Re(B - A)| - |Im(B - A)| = |dL| t + ...", "t", 2}};
(* mode 2: both certify the condition itself; mode 3: c3-one certifies it, c3-two certifies the constant sign of c (cMinLB) *)
rowVals[rw_] := Module[{cks = rw[[2]], os, v1, v2},
   os = Count[cks, x_ /; ownStartQ[x[[1]]]];
   v1 = If[pendingQ, {Missing[], Missing[], Missing[]}, {Min[Max[m1[#]["A56"], m1[#]["B56"]] & /@ cks], Min[best1 /@ cks], Min[m1[#]["Atail"] & /@ cks]}];
   v2 = If[rw[[5]] == 2, {Min[min56of2 /@ cks], Min[best2 /@ cks], Min[tail20of2 /@ cks]}, Module[{c2 = cBest2[#[[1]]] & /@ cks}, {Min[c2], Min[c2], Min[c2]}]];
   <|"class" -> rw[[1]], "number" -> Length[cks], "ownStart" -> os, "lead" -> rw[[3]], "weight" -> rw[[4]], "one" -> v1, "two" -> v2,
     "argmin2" -> If[rw[[5]] == 2, First[MinimalBy[cks, best2]], First[MinimalBy[cks, cBest2[#[[1]]] &]]]|>];
rows = rowVals /@ uRows;
info["THE MARGIN TABLE: certified lower bounds of sign*M/w, rounded down to 4 digits, c3-one / c3-two ([5,6]; all t >= 5 (best cover); tail t >= 20)"];
Do[info[StringPadRight[rw["class"], 46], " n = ", StringPadLeft[ToString[rw["number"]], 4], If[rw["ownStart"] > 0, " (own " <> ToString[rw["ownStart"]] <> ")", "        "],
   "  w ", StringPadRight[rw["weight"], 5], "  [5,6] ", If[pendingQ, "PENDING", rdn[rw["one"][[1]]]], " / ", rdn[rw["two"][[1]]], "   t>=5 ", If[pendingQ, "PENDING", rdn[rw["one"][[2]]]], " / ", rdn[rw["two"][[2]]],
   "   t>=20 ", If[pendingQ, "PENDING", rdn[rw["one"][[3]]]], " / ", rdn[rw["two"][[3]]], "   lead: ", rw["lead"]], {rw, rows}];
info["own-start pairs per row: ", Select[Transpose[{#["class"] & /@ rows, #["ownStart"] & /@ rows}], #[[2]] > 0 &]];
check["S7 the classes partition the conditions: 35 + 1 + 36 + 35 + 1 + 1166 + 1185 + 384 + 938 + 1110 + 57 + 56 + 1 + 113 + 221 + 9 + 9 + 9 = 5366 = 5368 - the 2 (S4) partner conditions of c3-one (identities with (A), (B0)); own-start pairs 34 = 10 crossings + 8 same-level + 8 far-behind + 8 far-beyond",
  (#["number"] & /@ rows) === {35, 1, 36, 35, 1, 1166, 1185, 384, 938, 1110, 57, 56, 1, 113, 221, 9, 9, 9} &&
   (#["ownStart"] & /@ rows)[[{6, 7, 10}]] === {10, 8, 8} && Total[(#["ownStart"] & /@ rows)[[{8, 9}]]] == 8 && Total[#["ownStart"] & /@ rows] == 34 &&
   Sort[Flatten[uRows[[All, 2]], 1]] === Sort[DeleteCases[ck1, {{"S4", "6", "wedge", {"1", 8}}, _}]]];
checkP["S7 every certified lower bound in the table is positive (both implementations, every class)", AllTrue[Flatten[{#["one"], #["two"]} & /@ rows], NumericQ[#] && # > 0 &]];
cmOne = one["classMinima"];
closeQ[x_, y_] := NumericQ[x] && NumericQ[y] && Abs[x - y] <= 10^-9 (1 + Abs[y]);
oneClassCheck = If[pendingQ, {}, KeyValueMap[Function[{key, cm}, Module[{cs = Select[condsOne, {#["kind"], #["class"]} === key &], mm},
       mm[f_String] := Min[min1[idxOfId[#["id"]]][f] & /@ cs];
       {key, Length[cs] == Round[cm["number"]] && closeQ[cm["min56"], mm["A56"]] && closeQ[cm["minCoverA"], mm["Apcs"]] && closeQ[cm["minTail20"], mm["Atail"]] &&
         closeQ[cm["minCoverB"], mm["Bpcs"]] && closeQ[cm["minTail12"], mm["Btail"]]}]], cmOne]];
If[! AllTrue[oneClassCheck, #[[2]] &], info["c3-one class rows not reproduced: ", Select[oneClassCheck, ! #[[2]] &]]];
checkP["S7 c3-one's own class table (19 classes: number; minima on [5, 6], on the pieces of cover A, on its tail t >= 20, on the pieces of cover B, on its tail t >= 12) equals the values recomputed here from its six certificate parts",
  Length[oneClassCheck] == 19 && AllTrue[oneClassCheck, #[[2]] &]];
info["c3-two class rows: ", #["class"] & /@ two["classes"]];
twoClassCheck = Map[Function[cm, Module[{cs = Select[condsTwo, {#["kind"], #["class"]} === cm["class"][[{1, 2}]] && TrueQ[#["start"]] === (Length[cm["class"]] == 3) &], okr},
      okr = AllTrue[cm["byRelation"], Function[br, Module[{sub = Select[cs, #["relationOfRecord"] === br[[1]] &]}, Length[sub] == br[[2]] && Min[#["certifiedMinMargin"] & /@ sub] == br[[3]]]]];
      {cm["class"], Length[cs] == cm["number"] && okr}]], two["classes"]];
check["S7 c3-two's own class table (its classes; number and per relation of record the count and the minimum certified margin) equals the values recomputed from its per-condition data",
  Length[twoClassCheck] >= 19 && AllTrue[twoClassCheck, #[[2]] &]];
If[! AllTrue[twoClassCheck, #[[2]] &], info["c3-two class rows not reproduced: ", Select[twoClassCheck, ! #[[2]] &]]];
(* degenerate conditions *)
check["S7 D_b(0) (exact, C1 file): D_1 = 2 e^{i pi/20} = -D_6 (C+, C-: the first corrections come from 2 Log(1 +- r)), D_2 = -(5/4) e^{i pi/30} (p7)",
  Simplify[D0[[1]] - 2 Exp[I Pi/20]] === 0 && Simplify[D0[[9]] + 2 Exp[I Pi/20]] === 0 && Simplify[D0[[2]] + (5/4) Exp[I Pi/30]] === 0];
check["S7 (a) the node pair: c3-two's exact leading form of e^{t/2} m_16 is Im(D_1 - D_6) = 4 sin(pi/20) = 0.62574 (weight s); the (B0) C pair: Re(D_1 - D_6) = 4 cos(pi/20) = 3.95075 (weight s)",
  Simplify[lfExact[two2ByCK[mKey16]["leadingForm"], D0] - 4 Sin[Pi/20]] === 0 && two2ByCK[mKey16]["weight"] === {0, 1} &&
   Simplify[lfExact[two2ByCK[cPairKey]["leadingForm"], D0] - 4 Cos[Pi/20]] === 0 && two2ByCK[cPairKey]["weight"] === {0, 1}];
dLof[k_] := Module[{ab = edgeEnds[k[[2]], k[[3]]]}, levOf[ab[[2, 1]]] - levOf[ab[[1, 1]]]];
partnerFoot = Select[common, #[[1, 1]] === "B1" && StringStartsQ[myClass[#[[1]]], "plateau"] && MemberQ[{"f", "f-l"}, #[[2]]] &];
check["S7 (c) the 113 C-partner foot relations: exact leading form 4 cos(pi/20) |dL| (normalised by t s, signed as required), |dL| = 7 (E6&E7 legs, start of T[1]) or 5 (p1 legs)",
  Length[partnerFoot] == 113 && AllTrue[partnerFoot, two2ByCK[#]["weight"] === {1, 1} && Simplify[sgn2[#] lfExact[two2ByCK[#]["leadingForm"], D0] - 4 Cos[Pi/20] Abs[dLof[#[[1]]]]] === 0 &] &&
   Sort[DeleteDuplicates[Abs[dLof[#[[1]]]] & /@ partnerFoot]] === {5, 7}];
check["S7 (c) the start partner (1,8) of T[6]: exact leading form of c/(t s) is 4 sin(pi/20) x 11 = 6.883; the 113 plateau c-sides (c3-one): F0 = sign x 4 sin(pi/20) |dL| (dL = 7: 4.380, 5: 3.129)",
  two2ByCK[{t6start, "c"}]["weight"] === {1, 1} && Simplify[lfExact[two2ByCK[{t6start, "c"}]["leadingForm"], D0] - 44 Sin[Pi/20]] === 0 &&
   AllTrue[platKeys, Abs[F01[one1ByCK[{#, "c"}]["id"]] - sgn1[{#, "c"}] N[4 Sin[Pi/20] Abs[dLof[#]], 30]] < 10^-8 &] && w1[one1ByCK[{t6start, "c"}]["id"]] === {1, 1}];
degTwo = Select[ck2, two2ByCK[#]["weight"][[2]] > 0 &];
degOne = Select[ck1, w1[one1ByCK[#]["id"]][[2]] > 0 &];
check["S7 (completeness of the degenerate list) the conditions whose leading t-form vanishes (weight with a power of s) are exactly: c3-two 120 = the node pair, the C pair, the 114 C-partner conditions, 4 (S4) wedge conditions (3 RePA, ImPA of (1,8)); c3-one 231 = the node pair, the C pair, 114 plateau c-sides, 113 (S3), its 2 (S4) partner conditions",
  Length[degTwo] == 120 && Sort[degTwo] === Sort[Join[{mKey16, cPairKey}, partnerFoot, {{t6start, "c"}},
      {{{"S4", "1", "wedge", {"6", -8}}, "RePA"}, {{"S4", "1", "wedge", {"6", -7}}, "RePA"}, {{"S4", "1", "wedge", {"6", -6}}, "RePA"}, {{"S4", "6", "wedge", {"1", 8}}, "ImPA"}}]] &&
   Length[degOne] == 231 && Sort[degOne] === Sort[Join[{mKey16, cPairKey}, {#, "c"} & /@ platKeys, condOne /@ s3One,
      {{{"S4", "6", "wedge", {"1", 8}}, "RePA"}, {{"S4", "6", "wedge", {"1", 8}}, "ImPA"}}]]];
check["S7 (e) every crossing and every turn is normalised by t (weight {1, 0}) in both implementations: no crossing of order 1/t, no bounded turn",
  AllTrue[Join[{#, "c"} & /@ crossKeys, Select[common, #[[1, 1]] === "B2" &]], two2ByCK[#]["weight"] === {1, 0} && w1[one1ByCK[#]["id"]] === {1, 0} &]];
binding = Take[SortBy[ck2, best2], 14];
info["the 14 smallest certified margins (c3-two's relation of record, all t >= 5), with c3-one's where it has the condition:"];
Do[info["   ", StringPadRight[ToString[bd], 62], " ", rdn[best2[bd], 5], If[KeyExistsQ[one1ByCK, bd] && ! pendingQ, "  /  c3-one " <> ToString[rdn[best1[bd], 5]], ""]], {bd, binding}];
check["S7 the binding margins: the (A) pairs (4', 5) and (3', 4') (pi/60 at leading order) and the identical (S4) rotation of T[4']",
  Sort[Take[SortBy[Select[ck2, #[[1, 1]] === "A" &], best2], 2][[All, 1, 2]]] === Sort[{{"3'", "4'"}, {"4'", "5"}}] &&
   First[SortBy[ck2, best2]] === {{"A", {"4'", "5"}, "m"}, "m"} && Abs[best2[{{"S4", "4'", "rot", ""}, "Im"}] - best2[{{"A", {"4'", "5"}, "m"}, "m"}]] < 10^-7];
(* the partner position *)
s0 = c1["s0"];
check["S7 s0 = 41043/500000 >= e^{-5/2} (exact: sum_{k <= 60} (5/2)^k/k! > 1/s0)", s0 === 41043/500000 && Sum[(5/2)^k/k!, {k, 0, 60}] > 1/s0];
cb1 = c1["bounds"]["1"]["cAlongPathS"]; cb6 = c1["bounds"]["6"]["cAlongPathS"];
check["S7 the C1 data of the node: c_{C+} = -c_{C-} along the path, c_{C-} = a sum of unimodular multiples of s^3, s^5, s^7 (= cbar); log lambda*_can = 2 Log(1 + r) at C+, 2 Log(1 - r) at C-; equal levels, lambda*(0) = 1",
  Simplify[cb1 + cb6] === 0 && Sort[Exponent[cb6, Global`s, List]] === {3, 5, 7} && AllTrue[{3, 5, 7}, Simplify[Abs[Coefficient[cb6, Global`s, #]]] === 1 &] &&
   c1["bounds"]["1"]["logLamStarCan"] === 2 Log[1 + Global`r] && c1["bounds"]["6"]["logLamStarCan"] === 2 Log[1 - Global`r] &&
   c1["bounds"]["1"]["cbar"] === c1["bounds"]["6"]["cbar"] === Global`s^3 + Global`s^5 + Global`s^7 && levOf["1"] == levOf["6"] && lamStar0["1"] === lamStar0["6"] === 1];
ePolyOK[lab_String] := Module[{ep = c1["bounds"][lab]["Epoly"]}, AllTrue[CoefficientList[ep, Global`s], # >= 0 &] && Min[Exponent[ep, Global`s, List]] >= 2];
check["S7 E_{C+}, E_{C-} are polynomials in s with non-negative coefficients and exponents >= 2 (so E_b(s)/s is non-decreasing)", ePolyOK["1"] && ePolyOK["6"]];
eAt[lab_String, x_] := c1["bounds"][lab]["Epoly"] /. Global`s -> x;
cbarAt[x_] := x^3 + x^5 + x^7;
epsC = s0^2/(3 (1 - s0^2)) + cbarAt[s0]/(2 s0 (1 - cbarAt[s0]^2)) + (eAt["1", s0] + eAt["6", s0])/(4 s0);
info["epsC = ", nfu[epsC, 10], "  (c3-one's epsC ", nfu[one["epsC"], 10], ", v-ver's ", nfu[vvb["epsC"], 10], ", c3-two's box bound ", nfu[two["epsS3"]], ")"];
check["S7 PARTNER POSITION (exact; all t >= 5, all k): (6, k-7) - (1, k) = -4 r (1 + eps), |eps| <= epsC = 0.0057082... < 1/150; = c3-one's epsC and v-ver's to 1e-12 and below c3-two's 0.0263; so the partner lies at the direction -19 pi/20 within arcsin(epsC) < 0.00571 rad and at the distance 4 e^{-t/2} (1 +- epsC)",
  epsC < 1/150 && Abs[epsC - one["epsC"]] < 10^-12 && Abs[epsC - vvb["epsC"]] < 10^-12 && epsC <= two["epsS3"] && epsC^2/(1 - epsC^2) < (571/100000)^2];
info["Proof of the bound (hand): by the positions, (6, k-7) - (1, k) = ell_6 - ell_1 - 14 pi i = -Delta, Delta = (psi_1 - psi_6) + (theta_1 - theta_6) (y_1 - y_6 = -14, l, L equal),"];
info["  psi_1 - psi_6 = 2 Log(1+r) - 2 Log(1-r) + Log(1+c) - Log(1-c) = 4 artanh(r) + 2 artanh(c) (principal branches, |r|, |c| < 1), c = c_{C+};"];
info["  |artanh z - z| <= |z|^3/(3(1-|z|^2)), |artanh w| <= |w|/(1-|w|^2), |c| <= s^3 + s^5 + s^7, |theta_b| <= E_b(s); dividing by 4|r| = 4s, each of the"];
info["  three terms is non-decreasing in s, so its value at s0 bounds it for every s <= s0, i.e. every t >= 5 (c3-one's hand cancellation, v-ver's re-derivation)."];

info["CONSTANTS OF THE THEOREM (tracker order ", trk, "; corners ", cornerOf /@ trk, "):"];
info["  L = ", levOf /@ trk, ";  l = ", link["lp"] /@ trk];
info["  y = ", yOf /@ trk, ";  N = ", Nlist, ";  N^pr = ", Nlist - (kSh /@ trk), ";  o = ", oOrd];
Do[info["  psi_", lab, " (", cornerOf[lab], ") = ", InputForm[psiS[lab]]], {lab, trk}];
info["  D_b(0) = ", Thread[trk -> D0]];
info["  C1: E_b(5) <= ", Thread[trk -> (nfu[c1["bounds"][#]["Et0"], 4] & /@ trk)]];
info["      g_b = ", Thread[trk -> (c1["bounds"][#]["g"] & /@ trk)], ";  Estar_b = ", Thread[trk -> (nfu[c1["bounds"][#]["Estar"], 4] & /@ trk)], "  (E_b(t) <= Estar_b e^{-g_b t}, t >= 5)"];
info["  sup_{t >= 5} |psi_b + theta_b| <= (c3-two) ", nfu[#, 4] & /@ (dSup2 /@ trk), ";  (c3-one) ", nfu[#, 4] & /@ (dBar1 /@ trk)];
info["  window: lifts outside [y_lo - 2, y_hi + 2] pi lie >= ", minOut, " pi outside the edge's leading height range; epsC = ", nfu[epsC, 6]];

(* ================================================================================================ *)
section["S8  the combinatorial type for t >= 5 from the certified signs; LR8/b1 (S1)-(S5) item by item"];
certSign[1, ck_] := Lookup[sgn1, Key[ck], Missing[]];
certSign[2, ck_] := Lookup[sgn2, Key[ck], If[ck[[2]] === "c" && ck[[1, 1]] === "B1" && cCert2Q[ck[[1]]], cSign2[ck[[1]]], Missing[]]];
twoMaxQ[i_Integer] := AllTrue[DeleteCases[trk, "2"], b0Sgn[i, "2", #] === 1 &];
edgeDirCert[i_Integer, lab_String, e_Integer] := Module[{ab = edgeEnds[lab, e]},
   Which[ab[[2]] === "far", If[ab[[1, 1]] === "2" && twoMaxQ[i], 1, Missing[]], ab[[1, 1]] === ab[[2, 1]], Missing[], True, b0Sgn[i, ab[[2, 1]], ab[[1, 1]]]]];
levOfV[v_] := If[v === "far", Infinity, levOf[v[[1]]]];
windowLifts[lab_String, e_Integer, c_String] := Sort[Select[myPairs, #[[2]] === lab && #[[3]] === e && #[[4, 1]] === c &][[All, 4, 2]]];
(* LR8/b1's gap convention: A1/A3 gap n between the local lifts n-1 and n; A2/A4 gap n between n and n+1 *)
gapOf[c_String, kBelow_Integer] := If[MemberQ[{"A2", "A4"}, modelOf[c]], kBelow, kBelow + 1];
crossDerived[i_Integer, lab_String, e_Integer, dir_] := Module[{ab = edgeEnds[lab, e], la, lb, labs},
   la = levOfV[ab[[1]]]; lb = levOfV[ab[[2]]];
   labs = SortBy[Select[trk, Min[la, lb] < levOf[#] < Max[la, lb] &], dir levOf[#] &];
   Map[Function[c, Module[{ns = windowLifts[lab, e, c], sd, below, above, nB, ok},
       sd = Map[certSign[i, {{"B1", lab, e, {c, #}}, "c"}] dir &, ns];
       below = Pick[ns, sd, -1]; above = Pick[ns, sd, 1];
       ok = Length[below] > 0 && Length[above] > 0 && Length[below] + Length[above] == Length[ns] && below === Range[Min[below], Max[below]] &&
         above === Range[Min[above], Max[above]] && Max[below] + 1 == Min[above];
       nB = If[ok, Max[below], Missing[]];
       <|"j" -> idxOf[c], "corner" -> cornerOf[c], "gap" -> If[ok, gapOf[c, nB + Nof[c]], Missing[]], "nBelow" -> nB, "ok" -> ok, "window" -> ns|>]], labs]];
cLevelDerived[i_Integer, lab_String, e_Integer, dir_] := Module[{ab = edgeEnds[lab, e], other, ns, sd, below, above},
   (* the lines of C+ and C-: an edge with one end on the C- line (only the start of T[6]) and the other end above crosses the C+ line *)
   If[! (ab[[1, 1]] === "6" && ab[[2]] =!= "far"), Return[{}]];
   ns = windowLifts[lab, e, "1"]; sd = Map[certSign[i, {{"B1", lab, e, {"1", #}}, "c"}] dir &, ns];
   below = Pick[ns, sd, -1]; above = Pick[ns, sd, 1];
   If[Length[below] > 0 && Length[above] > 0 && Max[below] + 1 == Min[above] && Length[below] + Length[above] == Length[ns], {{1, Max[below]}}, {{1, Missing[]}}]];
derivedType[i_Integer, lab_String] := Module[{vv = vertsOf[lab], ne = nEdges[lab], dirs, edges, verts, st, rotS},
   dirs = Table[edgeDirCert[i, lab, e], {e, ne}];
   edges = Table[<|"dir" -> dirs[[e]], "crossings" -> crossDerived[i, lab, e, dirs[[e]]], "Clevel" -> cLevelDerived[i, lab, e, dirs[[e]]]|>, {e, ne}];
   verts = Table[Module[{v = vv[[i2 + 1]], dIn = dirs[[i2]], dOut = dirs[[i2 + 1]], typ},
      typ = Which[MemberQ[{"1", "6"}, v[[1]]], "Cturn", dIn =!= dOut, "Uturn", True, "pass"];
      <|"id" -> idx2[v], "j" -> idxOf[v[[1]]], "corner" -> cornerOf[v[[1]]], "k" -> v[[2]] + Nof[v[[1]]], "side" -> sidesOf[lab][[i2]], "dIn" -> dIn, "dOut" -> dOut,
        "type" -> typ, "hairpin" -> (vv[[i2]] === vv[[i2 + 2]])|>], {i2, ne - 1}];
   rotS = certSign[i, {{"S4", lab, "rot", ""}, "Im"}];
   st = <|"id" -> idx2[vv[[1]]], "j" -> idxOf[lab], "corner" -> cornerOf[lab], "k" -> vv[[1, 2]] + Nof[lab],
     "dir" -> Which[dirs[[1]] === 1 && certSign[i, {{"S4", lab, "dir", ""}, "Re"}] === 1, "out", dirs[[1]] === -1 && certSign[i, {{"S4", lab, "dir", ""}, "Re"}] === -1, "in", True, Missing[]],
     "rotSign" -> rotS|>;
   <|"label" -> lab, "start" -> st, "edges" -> edges, "verts" -> verts|>];
typ1 = AssociationMap[derivedType[1, #] &, trk]; typ2 = AssociationMap[derivedType[2, #] &, trk];
allCross[ty_Association] := Flatten[Table[ty[lab]["edges"][[All, "crossings"]], {lab, trk}]];
checkP["S8 T1 both implementations certify every edge direction (238 edges; the 9 last edges +1 because 2 is the certified unique maximum of Re ell)",
  AllTrue[trk, Function[lab, AllTrue[Range[nEdges[lab]], MemberQ[{-1, 1}, typ1[lab]["edges"][[#]]["dir"]] && typ1[lab]["edges"][[#]]["dir"] === typ2[lab]["edges"][[#]]["dir"] &]]] &&
   twoMaxQ[1] && twoMaxQ[2]];
checkP["S8 T1 every crossed corner level (582 crossings) has, inside the window, lifts certified below and lifts certified above the edge, consecutive in n, in BOTH implementations; the lifts outside the window lie above or below the whole edge (window lemma, S3)",
  Length[allCross[typ1]] == 582 && AllTrue[allCross[typ1], TrueQ[#["ok"]] &] && AllTrue[allCross[typ2], TrueQ[#["ok"]] &]];
stripW[a_Association] := KeyDrop[Map[stripW, a], {"window", "ok"}]; stripW[l_List] := Map[stripW, l]; stripW[x_] := x;
checkP["S8 T1 the two implementations give the same type (starts, edge directions, every crossing lift interval, the C-level crossing, vertices)",
  AllTrue[trk, stripW[typ1[#]] === stripW[typ2[#]] &]];
info["window lifts per crossing: ", Sort[Tally[Length[#["window"]] & /@ allCross[typ1]]]];
(* comparison with the bookkeeping's skeleton files *)
cmpGeom[ty_Association, g_Association, b2Q_] := AllTrue[trk, Function[lab, Module[{d = ty[lab], sk = g["skeleton"][lab]},
      KeyDrop[sk["start"], "rot"] === KeyDrop[d["start"], "rotSign"] &&
       sk["start"]["rot"] === If[b2Q, If[d["start"]["rotSign"] === 1, "counterclockwise", "clockwise"], If[d["start"]["dir"] === "in" && d["start"]["rotSign"] === -1, "clockwise", "none"]] &&
       sk["edges"][[All, 1]] === d["edges"][[All, "dir"]] &&
       sk["edges"][[All, 2]] === Map[Function[ed, {#["j"], #["corner"], #["gap"], #["nBelow"]} & /@ ed["crossings"]], d["edges"]] &&
       If[b2Q, sk["edges"][[All, 3]] === d["edges"][[All, "Clevel"]], True] &&
       Map[KeyTake[#, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] &, sk["verts"]] === d["verts"] &&
       MemberQ[{idx2 /@ vertsOf[lab][[2 ;; -2]], idx2 /@ vertsOf[lab][[;; -2]]}, sk["ids"]] && sk["sides"] === sidesOf[lab]]]];
checkP["S8 T2 b1-geom.m's skeleton (READ BY b1-book's engine bkRun) = the certified type: every start (id, j, corner, local lift k, out/in, rotation 'clockwise' for the inward starts / 'none'), every edge direction and crossing {j, corner, gap, nBelow} in order, every vertex {id, j, corner, k, side, dIn, dOut, type, hairpin}, the ids and sides",
  cmpGeom[typ1, g1, False]];
checkP["S8 T3 b2-geom.m's skeleton (READ BY b2-book's engine runStr) = the certified type, incl. its C-level crossing list (T[6] e1 between (1,7) and (1,8)) and its start rotation = the certified sign of Im(B - A)",
  cmpGeom[typ1, g2, True]];
check["S8 T3 code of the two engines: bkRun (b1-lib.wl) and runStr (b2-lib.wl) read start corner/k/dir, edge dir, crossing corner and gap, vertex type/k/corner/side/dIn/dOut (code text; a C-turn's value needs k only)",
  Module[{t1 = txt[lr8 <> "/b1/b1-lib.wl"], t2 = txt[lr8 <> "/b2/scripts/b2-lib.wl"]},
   StringContainsQ[t1, "u = bkStart[st[\"corner\"], st[\"k\"], st[\"dir\"]];"] && StringContainsQ[t1, "Do[doPass[c[[2]], c[[3]], edges[[i, 1]], \"cross\"], {c, edges[[i, 2]]}];"] &&
    StringContainsQ[t1, "Module[{r = bkCturn[v[\"k\"], g]}"] && StringContainsQ[t1, "m = bkCornerBase[v[\"corner\"]][\"model\"]; {above, below} = bkGapsAt[m, v[\"k\"]];"] &&
    StringContainsQ[t2, "st = sk[\"start\"]; u = startEv[st[\"corner\"], st[\"k\"], st[\"dir\"], eps];"] && StringContainsQ[t2, "Do[pass[c[[2]], c[[3]], edges[[i, 1]], \"crossing\", None], {c, edges[[i, 2]]}];"] &&
    StringContainsQ[t2, "Module[{r = cturn[v[\"k\"], g]}"] && StringContainsQ[t2, "cd = cornerTab[][v[\"corner\"]]; {ab, be} = gapsAround[cd[\"model\"], v[\"k\"]];"]]];
(* Appendix A (b1-skeleton.txt) and b2-skeleton.txt *)
cornerFull = <|"E21" -> "E2&E1", "E45" -> "E4&E5", "E56" -> "E5&E6", "E67" -> "E6&E7"|>;
cf[x_String] := Lookup[cornerFull, x, x];
parseSkel[line_String] := Module[{lb, rest, toks, st, eds, vts},
   {lb, rest} = StringSplit[line, ": ", 2]; toks = StringSplit[rest, " | "];
   st = First[StringCases[toks[[1]], RegularExpression["start \\{(\\d+), (-?\\d+)\\} (\\S+) k=(-?\\d+) (out|in)"] :>
        <|"id" -> {ToExpression["$1"], ToExpression["$2"]}, "corner" -> cf["$3"], "k" -> ToExpression["$4"], "dir" -> "$5"|>]];
   eds = Map[Function[tk, <|"dir" -> If[StringStartsQ[tk, "up"], 1, -1],
        "crossings" -> StringCases[tk, RegularExpression["([A-Za-z0-9&+-]+):(-?\\d+)"] :> {cf["$1"], ToExpression["$2"]}],
        "Clevel" -> StringCases[tk, RegularExpression["C level \\{\\{(\\d+), (-?\\d+)\\}\\}"] :> {ToExpression["$1"], ToExpression["$2"]}]|>], toks[[2 ;; -2 ;; 2]]];
   vts = Map[Function[tk, First[StringCases[tk, RegularExpression["\\{(\\d+), (-?\\d+)\\}([+-]) (\\S+) k=(-?\\d+) (\\S+)"] :>
         <|"id" -> {ToExpression["$1"], ToExpression["$2"]}, "side" -> If["$3" === "+", 1, -1], "corner" -> cf["$4"], "k" -> ToExpression["$5"],
          "type" -> StringReplace["$6", "(hairpin)" -> ""], "hairpin" -> StringContainsQ["$6", "hairpin"]|>]]], toks[[3 ;; -2 ;; 2]]];
   <|"label" -> lb, "start" -> st, "edges" -> eds, "verts" -> vts, "far" -> (toks[[-1]] === "far")|>];
skelOf[f_String] := Module[{lines = Select[StringSplit[txt[f], "\n"], StringMatchQ[#, RegularExpression["^[0-9']+: start .*"]] &]},
   AssociationMap[Function[lab, parseSkel[SelectFirst[lines, StringStartsQ[#, lab <> ": "] &]]], trk]];
appA = skelOf[lr8 <> "/b1/data/b1-skeleton.txt"]; skB2 = skelOf[lr8 <> "/b2/data/b2-skeleton.txt"];
cmpText[ty_Association, ap_Association, cQ_] := AllTrue[trk, Function[lab, Module[{d = ty[lab], a = ap[lab]},
      a["far"] && a["start"] === KeyTake[d["start"], {"id", "corner", "k", "dir"}] && a["edges"][[All, "dir"]] === d["edges"][[All, "dir"]] &&
       a["edges"][[All, "crossings"]] === Map[Function[ed, {#["corner"], #["gap"]} & /@ ed["crossings"]], d["edges"]] &&
       If[cQ, a["edges"][[All, "Clevel"]] === d["edges"][[All, "Clevel"]], AllTrue[a["edges"][[All, "Clevel"]], # === {} &]] &&
       a["verts"] === Map[KeyTake[#, {"id", "side", "corner", "k", "type", "hairpin"}] &, d["verts"]]]]];
checkP["S8 T4 Appendix A (b1-skeleton.txt) and b2-skeleton.txt = the certified type (start, every edge's direction and [corner:gap] list, b2's C-level list, every vertex (j, n) side corner k type, hairpin)",
  cmpText[typ1, appA, False] && cmpText[typ1, skB2, True]];
oneTypeOK[ty_Association] := AllTrue[trk, Function[lab, Module[{d = ty[lab], o = one["type"][lab]},
      o["start"]["id"] === d["start"]["id"] && o["start"]["corner"] === d["start"]["corner"] && o["start"]["k"] === d["start"]["k"] && o["start"]["dir"] === d["start"]["dir"] &&
       o["start"]["rotSign"] === d["start"]["rotSign"] && TrueQ[o["start"]["nonVertical"]] &&
       (#["dir"] & /@ o["edges"]) === d["edges"][[All, "dir"]] &&
       Map[Function[ed, {#["j"], #["corner"], #["gap"], #["nBelow"]} & /@ ed["crossings"]], o["edges"]] === Map[Function[ed, {#["j"], #["corner"], #["gap"], #["nBelow"]} & /@ ed["crossings"]], d["edges"]] &&
       Map[KeyTake[#, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}] &, o["verts"]] === d["verts"]]]];
checkP["S8 T4 c3-one's own type (stab-one.m) = the certified type (starts with rotation sign and non-verticality, edges, crossings {j, corner, gap, nBelow}, vertices)", oneTypeOK[typ1]];
(* events *)
gapsAround[m_String, k_Integer] := If[MemberQ[{"A2", "A4"}, m], {k, k - 1}, {k + 1, k}];
modelOfCorner = AssociationThread[(cornerOf /@ trk) -> (modelOf /@ trk)];
updn[d_] := If[d === 1, "up", "down"];
eventsOf[ty_Association, lab_String, uSwap_: False] := Module[{d = ty[lab], ev = {}, ab, be},
   AppendTo[ev, {"start", d["start"]["corner"], d["start"]["k"], d["start"]["dir"]}];
   Do[Do[AppendTo[ev, {"cross", c["corner"], c["gap"], updn[d["edges"][[i]]["dir"]]}], {c, d["edges"][[i]]["crossings"]}];
    If[i <= Length[d["verts"]], Module[{v = d["verts"][[i]]},
      If[v["type"] === "Cturn", AppendTo[ev, {"Cturn", "C", v["k"]}],
       {ab, be} = gapsAround[modelOfCorner[v["corner"]], v["k"]]; If[uSwap && v["dIn"] === -v["dOut"], {ab, be} = {be, ab}];
       Which[
        v["dIn"] === 1 && v["dOut"] === -1, If[v["side"] === -1, AppendTo[ev, {"Uturn", v["corner"], ab, "up"}]; AppendTo[ev, {"Uturn", v["corner"], be, "down"}],
         AppendTo[ev, {"Uturn", v["corner"], be, "up"}]; AppendTo[ev, {"Uturn", v["corner"], ab, "down"}]],
        v["dIn"] === -1 && v["dOut"] === 1, If[v["side"] === 1, AppendTo[ev, {"Uturn", v["corner"], ab, "down"}]; AppendTo[ev, {"Uturn", v["corner"], be, "up"}],
         AppendTo[ev, {"Uturn", v["corner"], be, "down"}]; AppendTo[ev, {"Uturn", v["corner"], ab, "up"}]],
        v["dIn"] === 1 && v["dOut"] === 1, AppendTo[ev, {"pass", v["corner"], If[v["side"] === 1, be, ab], "up"}],
        v["dIn"] === -1 && v["dOut"] === -1, AppendTo[ev, {"pass", v["corner"], If[v["side"] === 1, ab, be], "down"}]]]]], {i, Length[d["edges"]]}];
   ev];
parseEv1[f_String] := Module[{lines = StringSplit[txt[f], "\n"], cur = None, out = <||>},
   Do[Which[StringMatchQ[ln, RegularExpression["^label [0-9']+ .*"]], cur = First[StringCases[ln, RegularExpression["^label ([0-9']+) "] :> "$1"]]; out[cur] = {},
     cur =!= None && StringMatchQ[ln, RegularExpression["^\\s+\\d+\\s+\".*"]],
     Module[{m = First[StringCases[ln, RegularExpression["^\\s+\\d+\\s+\"([^\"]+)\"\\s+\"([^\"]+)\"\\s+(-?\\d+)\\s+\"([^\"]+)\""] :> {"$1", "$2", ToExpression["$3"], "$4"}]]},
      AppendTo[out[cur], Which[StringStartsQ[m[[1]], "start"], {"start", m[[2]], m[[3]], If[m[[1]] === "start(out)", "out", "in"]},
        StringStartsQ[m[[1]], "Cturn"], {"Cturn", "C", m[[3]]}, True, {m[[1]], m[[2]], m[[3]], m[[4]]}]]]], {ln, lines}]; out];
parseEv2[f_String] := Module[{lines = StringSplit[txt[f], "\n"], out = AssociationMap[{} &, trk]},
   Do[Module[{m = StringCases[ln, RegularExpression["^([0-9']+)\\s+\\d+\\s+(\\S+)\\s+(\\S+)\\s+[nk]=(-?\\d+)\\s*(up|down)?"] :> {"$1", "$2", "$3", ToExpression["$4"], "$5"}]},
      If[m =!= {} && KeyExistsQ[out, m[[1, 1]]], Module[{e = m[[1]]},
        AppendTo[out[e[[1]]], Which[StringStartsQ[e[[2]], "start"], {"start", e[[3]], e[[4]], If[e[[2]] === "start(out)", "out", "in"]}, e[[2]] === "Cturn", {"Cturn", "C", e[[4]]},
          True, {If[e[[2]] === "crossing", "cross", e[[2]]], e[[3]], e[[4]], e[[5]]}]]]]], {ln, lines}]; out];
ev1 = parseEv1[lr8 <> "/b1/data/b1-events.txt"]; ev2 = parseEv2[lr8 <> "/b2/data/b2-events.txt"];
myEv = AssociationMap[eventsOf[typ1, #] &, trk];
info["events: mine ", Total[Length /@ Values[myEv]], ", b1-events.txt ", Total[Length /@ Values[ev1]], ", b2-events.txt ", Total[Length /@ Values[ev2]]];
checkP["S8 T5 the event sequences generated from the certified type by the bookkeeping's rules (crossings in their gaps, U-turn and pass gaps from the vertex side, C-turns at the lift k) = b1-events.txt and b2-events.txt event by event (tag, corner, gap or lift, direction): 874 events",
  Total[Length /@ Values[myEv]] == 874 && AllTrue[trk, myEv[#] === ev1[#] === ev2[#] &]];
vAll = Flatten[Table[typ1[lab]["verts"], {lab, trk}]];
totals = <|"starts" -> 9, "crossings" -> Length[allCross[typ1]], "vertices" -> Length[vAll], "Cturns" -> Count[vAll, x_ /; x["type"] === "Cturn"],
   "Cturns ccw" -> Count[vAll, x_ /; x["type"] === "Cturn" && x["side"] === 1], "Cturn hairpins" -> Count[vAll, x_ /; x["type"] === "Cturn" && x["hairpin"]],
   "Uturns" -> Count[vAll, x_ /; x["type"] === "Uturn"], "Uturns at p7" -> Count[vAll, x_ /; x["type"] === "Uturn" && x["corner"] === "p7"],
   "passes" -> Count[vAll, x_ /; x["type"] === "pass"], "passes by corner" -> Sort[Tally[#["corner"] & /@ Select[vAll, #["type"] === "pass" &]]],
   "events" -> Total[Length /@ Values[myEv]]|>;
info["totals: ", totals];
checkP["S8 (S1) totals: 9 starts, 582 crossings, 229 vertices = 56 C-turns (all counterclockwise, 8 hairpins) + 54 U-turns (51 at p7, 3 at E6&E7) + 119 passes (61 at E6&E7, 48 at p1, 9 at p7, 1 at E4&E5); 874 events = 9 + 582 + 2 x 54 + 119 + 56; = b1-geom's and b2-geom's counts",
  totals === <|"starts" -> 9, "crossings" -> 582, "vertices" -> 229, "Cturns" -> 56, "Cturns ccw" -> 56, "Cturn hairpins" -> 8, "Uturns" -> 54, "Uturns at p7" -> 51,
     "passes" -> 119, "passes by corner" -> Sort[{{"E6&E7", 61}, {"p1", 48}, {"p7", 9}, {"E4&E5", 1}}], "events" -> 874|> &&
   KeyTake[g1["counts"], {"starts", "crossings", "vertices", "Cturns", "Uturns", "passes", "hairpins"}] === <|"starts" -> 9, "crossings" -> 582, "vertices" -> 229, "Cturns" -> 56, "Uturns" -> 54, "passes" -> 119, "hairpins" -> 8|> &&
   g2["totals"]["types"] === <|"pass" -> 119, "Cturn" -> 56, "Uturn" -> 54|>];
(* (S2) the level of C *)
check["S8 (S2) the only vertex of label 6 (C-) is the start of T[6]; (B0) certifies Re ell_6 < Re ell_1 < Re ell_c for every c != 1, 6 (both): no edge crosses the C lines except the first edge of T[6]",
  Count[Flatten[Table[Most[vertsOf[lab]], {lab, trk}], 1], x_ /; x[[1]] === "6"] == 1 && vertsOf["6"][[1]] === {"6", 1} &&
   AllTrue[{1, 2}, Function[im, AllTrue[DeleteCases[trk, "6"], b0Sgn[im, "6", #] === -1 &] && AllTrue[DeleteCases[trk, "1" | "6"], b0Sgn[im, "1", #] === -1 &]]]];
checkP["S8 (S2) the first edge of T[6] (up, from (6,1)) passes the C+ line between (1,7) (c < 0) and (1,8) (c > 0, the partner), i.e. between the local lifts 7 and 8, inside the start, in both implementations",
  typ1["6"]["edges"][[1]]["Clevel"] === {{1, 7}} && typ2["6"]["edges"][[1]]["Clevel"] === {{1, 7}} && AllTrue[trk, AllTrue[Rest[typ1[#]["edges"]], Function[ed, ed["Clevel"] === {}]] &] &&
   AllTrue[DeleteCases[trk, "6"], typ1[#]["edges"][[1]]["Clevel"] === {} &]];
(* (S3) *)
cTurns = Flatten[Table[Map[Append[#, "string" -> lab] &, MapIndexed[Append[#1, "bend" -> #2[[1]]] &, typ1[lab]["verts"]]], {lab, trk}]];
cTurns = Select[cTurns, #["type"] === "Cturn" &];
partnerRel[i_Integer, ct_Association] := Module[{lab = ct["string"], b = ct["bend"], pn = {"6", ct["id"][[2]] - 7}},
   {certSign[i, {{"B1", lab, b, pn}, "f-l"}], certSign[i, {{"B1", lab, b + 1, pn}, "f"}], certSign[i, {{"B1", lab, b, pn}, "c"}], certSign[i, {{"B1", lab, b + 1, pn}, "c"}]}];
checkP["S8 (S3) every vertex on the level of C is a lift (1, k) of C+ with both legs to the right (dIn = -1, dOut = +1, from (B0)); its partner (6, k-7) has the same local lift k and lies BEHIND the vertex on both legs (f - l > 0 incoming, f < 0 outgoing) with the plateau sides +1 in, -1 out, certified by both implementations",
  Length[cTurns] == 56 && AllTrue[cTurns, #["id"][[1]] === 1 && #["dIn"] === -1 && #["dOut"] === 1 && (#["id"][[2]] - 7) + Nof["6"] === #["k"] &&
     partnerRel[1, #] === {1, -1, 1, -1} && partnerRel[2, #] === {1, -1, 1, -1} &]];
checkP["S8 (S3) all 56 C-turns are counterclockwise (side +1), certified by (B2) at the 48 non-hairpins in both implementations (the 8 hairpins have turning angle pi, structural)",
  AllTrue[cTurns, #["side"] === 1 &] && AllTrue[Select[cTurns, ! #["hairpin"] &], certSign[1, {{"B2", #["string"], #["bend"], lbl[#["id"]]}, "T"}] === 1 === certSign[2, {{"B2", #["string"], #["bend"], lbl[#["id"]]}, "T"}] &]];
check["S8 (S3) b1-geom's plateau table (168 rows at t = 10, 15, 20) has the certified sides (+1 incoming, -1 outgoing) and its startC rows the certified sides of the two start partners (-1 at T[1], +1 at T[6])",
  Length[g1["plateau"]] == 168 && AllTrue[g1["plateau"], #[[-2 ;;]] === {1, -1} &] &&
   AllTrue[Flatten[g1["startC"], 1], If[#[[2]] === "1", #[[-1]] === -1 === sgn1[{{"B1", "1", 1, {"6", -7}}, "c"}], #[[-1]] === 1 === sgn1[{t6start, "c"}]] &]];
info["Outside the turn (HAND on certified inputs; c3-one section 5, c3-two Step 8; reviewed correct by v-ver and v-att): both legs point into the open right"];
info["  half-plane at (1,k) ((B0)); the partner lies at -4 r (1 + eps) from it, |eps| <= epsC, in the open left half-plane (Re(ell_6 - ell_1) < 0, (B0) C pair);"];
info["  folding the legs onto the horizontal ray Sigma_+ sweeps sectors in the closed right half-plane, and a loop of radius < 4 s (1 - epsC) misses the partner."];
(* (S4) *)
logBound[lab_String] := logComboB[lco[lab]];
startIneq[lab_String, dsup_Association, tanA_] := Module[{a = vertsOf[lab][[1]], b = vertsOf[lab][[2]], dL, dl, dY, dd, reLow, imUp},
   dL = levOf[b[[1]]] - levOf[a[[1]]]; dl = logComboB[lco[b[[1]]] - lco[a[[1]]]]; dY = yy[b] - yy[a]; dd = dsup[a[[1]]] + dsup[b[[1]]];
   reLow = 5 Abs[dL] - Max[Abs[dl]] - dd; imUp = piHi Abs[dY] + dd;
   <|"dirSign" -> Which[5 dL + dl[[1]] - dd > 0 && dL > 0, 1, 5 dL + dl[[2]] + dd < 0 && dL < 0, -1, True, 0], "imSign" -> If[piLo Abs[dY] > dd, Sign[dY], 0],
     "steep" -> (reLow > tanA imUp), "ratioLow" -> reLow/imUp|>];
check["S8 (S4) my own exact bounds (C2's y, C1's levels and l, each implementation's sup|d|; |Re(B - A)| >= 5|dL| - |dl| - dd increasing in t): every start's direction and rotation sign as certified, and |Re(B - A)| > |Im(B - A)| (angle with the vertical > pi/4) for every first edge and t >= 5",
  AllTrue[trk, Function[lab, AllTrue[{dSup2, dBar1}, Function[ds, Module[{si = startIneq[lab, ds, 1]},
        si["dirSign"] === sgn1[{{"S4", lab, "dir", ""}, "Re"}] && si["imSign"] === sgn1[{{"S4", lab, "rot", ""}, "Im"}] && si["steep"]]]]]]];
vr = AssociationThread[two["vertRatio"][[All, 1]] -> two["vertRatio"][[All, 2]]];
info["certified lower bounds of |Re(B - A)|/|Im(B - A)| for t >= 5: c3-two ", nf[#, 5] & /@ (vr /@ trk), "; mine (c3-two's sup|d|) ", nf[startIneq[#, dSup2, 1]["ratioLow"], 5] & /@ trk];
yR = 1/vr["2"];
check["S8 (S4) c3-two's certified ratio >= 7.2508 for T[2] (the smallest) gives | |theta| - pi/2 | >= arctan(7.2508) = pi/2 - arctan(1/7.2508) >= pi/2 - (y - y^3/3 + y^5/5) > 1.4337 > pi/4 > 1/2 (exact, pi from below: both b1's and b2's criteria); b1's 'observed >= 1.5' (|Re| > tan(1.5) |Im| > 14.1 |Im|) is NOT certified for T[2] (and false at t = 5, NS)",
  Min[Values[vr]] === vr["2"] && vr["2"] > 7 && piLo/2 - (yR - yR^3/3 + yR^5/5) > 14337/10000 && ! startIneq["2", dSup2, 141/10]["steep"] && 14337/10000 > piHi/4];
check["S8 (S4) the C-start partners: T[1]: (6,-7) behind the start (f < 0, both) and every lift of 6 left of the start line (Re(ell_6 - ell_1) < 0, (B0)), while the first edge rises into the first quadrant; T[6]: (1,8) in the open first quadrant at the start (Re > 0 (B0) C pair, Im = m_16 > 0 (A) node pair, both), left of the falling first edge (c > 0, both)",
  certSign[1, {{"B1", "1", 1, {"6", -7}}, "f"}] === -1 === certSign[2, {{"B1", "1", 1, {"6", -7}}, "f"}] && b0Sgn[1, "6", "1"] === -1 === b0Sgn[2, "6", "1"] &&
   sgn1[{{"S4", "1", "dir", ""}, "Re"}] === 1 && sgn1[{{"S4", "1", "rot", ""}, "Im"}] === 1 &&
   b0Sgn[1, "1", "6"] === 1 === b0Sgn[2, "1", "6"] && sgn1[mKey16] === 1 === sgn2[mKey16] && certSign[1, {t6start, "c"}] === 1 === certSign[2, {t6start, "c"}] &&
   sgn1[{{"S4", "6", "rot", ""}, "Im"}] === -1];
info["The start wedge out to the nearest other corner level (radius of finding M1) contains no obstacle: HAND on these certified inputs (c3-one section 5, c3-two Step 7),"];
info["  reviewed correct by v-ver (point (6)) and v-att (5.8): the sector has opening < pi/4, meets the start's vertical line only at A; other labels' lines lie"];
info["  outside the strip; at T[1] the partner line lies to the left; at T[6] the partner (1,8) is at arg pi/20 +- 0.0058 > 0 and the sector lies in the edge's Im range."];
(* (S5) *)
check["S8 (S5) the labels of the corners and the lift offsets N_b used by the bookkeeping (b1-geom, b2-geom) are the ones certified by the link C2; the far end is above every obstacle: Re e_f = log 50 + Re ell_2 > Re ell_c for every c (2 the certified unique maximum, both); every string ends with an up edge from a lift of 2",
  g1["N"] === Nlist && g2["N"] === Nlist && g1["corners"] === (cornerOf /@ trk) && twoMaxQ[1] && twoMaxQ[2] && AllTrue[trk, edgeEnds[#, nEdges[#]][[1, 1]] === "2" &] &&
   If[pendingQ, True, AllTrue[trk, typ1[#]["edges"][[-1]]["dir"] === 1 &]]];

(* ================================================================================================ *)
section["S9  the consequence: the classes for t >= 3/2"];
rep =s215 // Function[x, Module[{p = Position[x, _Association?(KeyExistsQ[#, "canonicalAt6"] &)]}, If[p === {}, <||>, Extract[x, First[p]]]]];
check["S9 the certificate's string records replay to the canonical lists at canonFrom = 3/2, unchanged to t = 6 (O2's e8-s215.m: verdict ALL CHECKS PASSED; canonicalAtCanonFrom, canonicalAt6 True)",
  StringContainsQ[ToString[s215["verdict"]], "ALL CHECKS PASSED"] && TrueQ[rep["canonicalAt6"]] && TrueQ[rep["canonicalAtCanonFrom"]]];
check["S9 the canonical strings of the certificate (defdata, canonFrom = 3/2) are the bend lists of both implementations and of the bookkeeping (S3, S4, S8)", def["canonFrom"] === 3/2];
info["(a) t in [3/2, 6]: [S_b](t) = [sigma_b(t)], the class of the canonical bend list (CITED: the certificate F, VERDICT CERTIFIED (0, 6], fixed pieces"];
info["    fx-00..fx-17 without string events; O2 lem:E8IRcert (a) with its human items).  Obstacles ell^trk_c + 2 pi i n, far end log 50 + max Re ell^trk + i pi k0."];
info["(b) on [5, 6] these are the obstacles ell_c + 2 pi i n of C3 (C2 (L1)-(L2): ell^trk_c = ell_c) and the same far end (label 2 is the maximum: C2 (L6), (B0))."];
info["(c) for t >= 5 sigma_b satisfies (B1), (B2) (C3), the roots are simple (C1), the far end moves continuously in Re > max_c Re ell_c: by lem:E6Itaut (a)"];
info["    t -> [sigma_b(t)] is a continuous family of classes on [5, oo).  (d) Two continuous families of classes over the connected [5, oo) agreeing at 5 agree."];
info["Hence [S_b](t) = [sigma_b(t)] for every t >= 3/2 (HAND, on certified inputs)."];

(* ================================================================================================ *)
section["NS  numerical sanity on C1's truth roots (Newton, 400 digits; NOT part of the proof)"];
truth = Global`pkgGet[projFiles[[17, 2]]];
tTimes = Sort[Keys[truth["u"]]];
ellNum[lab_String, tv_] := Module[{e1 = c1["bounds"][lab]["ell1"][tv], u = truth["u"][tv][cornerOf[lab]]}, N[e1 + 2 Pi I Nof[lab] + Log[u Exp[-e1]], 60]];
posNum[tv_, v_, lab_String] := If[v === "far", Re[ellNum["2", tv]] + Log[50] + I Pi k0Of[lab], ellNum[v[[1]], tv] + 2 Pi I v[[2]]];
check["NS the continued logarithms from the truth lie within E_b of ell1_b + 2 pi i N_b at the truth times " <> ToString[tTimes] <> " (the link's N)",
  AllTrue[tTimes, Function[tv, AllTrue[trk, Abs[ellNum[#, tv] - N[c1["bounds"][#]["ell1"][tv] + 2 Pi I Nof[#], 60]] <= N[c1["bounds"][#]["Epoly"] /. Global`s -> Exp[-tv/2], 60] &]]]];
angNum[lab_String, tv_] := Module[{z = posNum[tv, vertsOf[lab][[2]], lab] - posNum[tv, vertsOf[lab][[1]], lab]}, Abs[Abs[Arg[z]] - Pi/2]];
Do[info["  t = ", tv, ": | |theta| - pi/2 | of the first edges ", nf[angNum[#, tv], 5] & /@ trk], {tv, tTimes}];
check["NS every first edge has | |theta| - pi/2 | > pi/4 at all truth times; b1's 'observed >= 1.5' fails at t = 5 for T[2] (value " <> ToString[N[angNum["2", 5], 5]] <> ")",
  AllTrue[tTimes, Function[tv, AllTrue[trk, angNum[#, tv] > Pi/4 &]]] && angNum["2", 5] < 3/2];
epsNum[tv_, ph_] := Module[{z = posNum[tv, {"6", -7}, "1"] - posNum[tv, {"1", 0}, "1"], rr = Exp[I ph] Exp[-tv/2]}, Abs[z + 4 rr]/(4 Exp[-tv/2])];
info["|(6,-7) - (1,0) + 4 r|/(4 s) at the truth times: ", Thread[tTimes -> (nf[epsNum[#, Pi/20], 4] & /@ tTimes)], "  (bound epsC = ", nfu[epsC, 5], ")"];
check["NS the partner-position bound holds at all truth times (ratio <= epsC; 0.005634 at t = 5)", AllTrue[tTimes, epsNum[#, Pi/20] <= epsC &]];
check["NS every certified c3-two minimum is below the true normalised margin of the (B0) C pair and the node pair at t = 5 (spot check)",
  Module[{d16 = ellNum["1", 5] - ellNum["6", 5]}, Re[d16]/Exp[-5/2] >= best2[cPairKey] && (Im[d16] + 14 Pi)/Exp[-5/2] >= best2[mKey16]]];

(* ================================================================================================ *)
section["CONTROLS (each must be detected)"];
control["K1 a wrong listed sha256 (one file of c3-two) is detected by the hash comparison",
  Module[{sums = readSums[lr <> "/c3-two/SHA256SUMS.txt"], k1}, k1 = First[Keys[sums]]; sums[k1] = StringJoin[Table["0", 64]];
   Select[Keys[sums], sha[lr <> "/c3-two/" <> #] =!= sums[#] &] === {k1}]];
control["K2 one (B1) pair removed from c3-two's list: the set comparison fails; a pair listed twice: fails", ! setEq[kB1One, Delete[kB1Two, 777]] && ! setEq[kB1One, Append[Delete[kB1Two, 777], kB1Two[[778]]]]];
control["K3 my enumeration with the window half-width 19/10, or with the own start excluded, differs from both implementations' set (34 fewer for the latter)",
  ! setEq[kB1One, enumPairs[19/10]] && Length[enumPairs[2, False]] == 4897 - 34 && ! setEq[kB1One, enumPairs[2, False]]];
control["K4 the window lemma with a window of half-width 0 (exact distance pi/60) is not certified: (1/60) pi < 2 max sup|d|", minOutOf[0] === 1/60 && ! windowLemmaOK[minOutOf[0], dSup2]];
control["K5 one expected sign of c3-two flipped (a crossing): exactly one disagreement is found",
  Module[{sg = sgn2, kk = SelectFirst[common, myClass[#[[1]]] === "crossing" &]}, sg[kk] = -sg[kk]; Length[Select[common, sgn1[#] =!= sg[#] &]] == 1]];
controlP["K6 c3-one: a middle piece removed, a negative piece bound, a failed tail are each detected by the cover test",
  If[pendingQ, False, Module[{pt = Global`pkgGet[partFile["A", 1]], c, ca, cb, cc}, c = pt["conditions"][[50]];
    ca = c; ca["segments"] = ReplacePart[c["segments"], {1, "pieces"} -> Delete[c["segments"][[1]]["pieces"], 3]];
    cb = c; cb["segments"] = ReplacePart[c["segments"], {1, "pieces", 2, 4} -> -1/1000];
    cc = c; cc["segments"] = ReplacePart[c["segments"], {1, "tail", "ok"} -> False];
    condOK1[c, "A"] && ! condOK1[ca, "A"] && ! condOK1[cb, "A"] && ! condOK1[cc, "A"]]]];
controlP["K7 c3-two: a condition not certified everywhere, a foreign relation, a cover piece with a failure are each detected",
  If[pendingQ, False, Module[{c = Global`pkgGet[coverFile[12]]["conditions"], ps = cov2[12]["ps"], ca, cb, pa},
    ca = c[[300]]; ca["allPiecesAndTailCertified"] = False; cb = c[[300]]; cb["relationsUsed"] = {"T"}; pa = ReplacePart[ps, {3, "failed"} -> 1];
    condOK2[c[[300]]] && ! condOK2[ca] && ! condOK2[cb] && ! pieceStatusOK2[pa, 12]]]];
control["K8 the tail-start code checks refuse a tail box from T1 + 1 (c3-one and c3-two variants of the code text)",
  ! tailCode1OK[StringReplace[s8bText, "tailBox = boxTail[T1];" -> "tailBox = boxTail[T1 + 1];"], s8libText] &&
   ! tailCode2OK[StringReplace[st8libText, "tail = certBox[cond, mkBox[T1, Infinity]];" -> "tail = certBox[cond, mkBox[T1 + 1, Infinity]];"]]];
control["K9 the far-end code check refuses a far end at log(1/50) (code text variant)", ! farCodeOK[StringReplace[vtText, "$log50 := $log50 = bLogR[50];" -> "$log50 := $log50 = -bLogR[50];"]]];
control["K10 the link's N with N_2 + 1: the comparison with c3-one and the skeletons fails; y from the C1 file with N_3' - 1 differs from the link's y",
  Module[{nn = Nlist, na = Nof}, nn[[2]] += 1; na["3'"] -= 1; nn =!= one["hypotheses"]["NHyp"] && nn =!= g1["N"] && ! AllTrue[trk, yC1[#, na] === yOf[#] &]]];
control["K11 the corner map with 4' <-> 5 exchanged (the A1 corners pi/60 apart) is refused",
  Module[{cm = cornerOf, tmp}, tmp = cm["4'"]; cm["4'"] = cm["5"]; cm["5"] = tmp; (cm /@ trk) =!= (c1["cornerOfLabel"] /@ trk)]];
control["K12 one F0 of c3-one perturbed by 1e-6: the leading-form comparison finds exactly that condition; D_b(0) with the conjugate branch e^{-i pi/20} at C+-: the node pair and the T[6] start partner are refused",
  Module[{f0 = F01, ck0 = SelectFirst[common, Abs[F01[one1ByCK[#]["id"]]] < 10 &], id0, dz = D0, dd},
   id0 = one1ByCK[ck0]["id"]; f0[id0] = f0[id0] + 10^-6; dz[[1]] = 2 Exp[-I Pi/20]; dz[[9]] = -2 Exp[-I Pi/20]; dd = lfCompare[dz, F01, common];
   lfCompare[D0, f0, common] === {ck0} && MemberQ[dd, mKey16] && MemberQ[dd, {t6start, "c"}]]];
control["K13 the exact crossing coefficients with y_4 + 2 (the lift N_4 + 1) contradict the expected signs of some crossings",
  Module[{yv = yOf, bad}, Block[{yy}, yy[{lab_String, n_Integer}] := (If[lab === "4", yv[lab] + 2, yv[lab]] + 2 n);
     bad = Count[crossKeys, k_ /; Sign[cross1[k[[2]], k[[3]], k[[4]]]] =!= sgn2[{k, "c"}]]]; info["K13: ", bad, " crossing signs contradicted"]; bad > 0]];
controlP["K14 the type derived with one certified crossing sign flipped (implementation 2, T[2] e2 / (2',0)) no longer matches b1-geom.m",
  If[pendingQ, False, Module[{sg = sgn2, ty, kk = {{"B1", "2", 2, {"2'", 0}}, "c"}}, sg[kk] = -sg[kk]; Block[{sgn2 = sg}, ty = AssociationMap[derivedType[2, #] &, trk]]; ! cmpGeom[ty, g1, False]]]];
controlP["K15 the type derived with N_2 + 1 (wrong lift offset of p7): local lifts and gaps no longer match b1-geom.m",
  If[pendingQ, False, Module[{nn = Nof, ty}, nn["2"] += 1; Block[{Nof = nn}, ty = AssociationMap[derivedType[1, #] &, trk]]; ! cmpGeom[ty, g1, False]]]];
controlP["K16 b1-geom.m with one nBelow changed, Appendix A with one gap changed: the comparisons fail",
  If[pendingQ, False, Module[{gg = g1, ap = appA, okg, oka}, gg[["skeleton", "3", "edges"]] = ReplacePart[g1["skeleton"]["3"]["edges"], {2, 2, 1, 4} -> 5];
    ap["2"] = ReplacePart[appA["2"], {"edges", 2, "crossings", 1, 2} -> appA["2"]["edges"][[2]]["crossings"][[1, 2]] + 1];
    okg = cmpGeom[typ1, gg, False]; oka = cmpText[typ1, ap, False]; ! okg && ! oka]]];
controlP["K17 the event sequences with the U-turn gaps exchanged differ from b1-events.txt (the event comparison is not vacuous)",
  If[pendingQ, False, ! AllTrue[trk, eventsOf[typ1, #, True] === ev1[#] &]]];
control["K18 (S4) my bound is near-sharp: |Re| > 8 |Im| is NOT certified for T[2] (true ratio about 7.25 at t = 5), so the test is not vacuous", ! startIneq["2", dSup2, 8]["steep"]];
control["K19 the partner bound with E7's branch (r = e^{i pi/12} s) is violated at t = 5 (truth)", epsNum[5, Pi/12] > epsC];
control["K20 the degenerate-list check: a crossing given a weight with a power of s enters the list (not vacuous)",
  Module[{w2 = AssociationMap[two2ByCK[#]["weight"] &, ck2], k0x = {First[crossKeys], "c"}}, w2[k0x] = {1, 1}; Length[Select[ck2, w2[#][[2]] > 0 &]] == 121]];
control["K21 the class partition check: one crossing moved to the same-level class breaks the stated numbers",
  Module[{r2 = uRows}, r2[[7, 2]] = Append[r2[[7, 2]], r2[[6, 2, 1]]]; r2[[6, 2]] = Rest[r2[[6, 2]]]; (Length /@ r2[[All, 2]]) =!= (#["number"] & /@ rows)]];
control["K22 the pending mechanism: with one c3-one part file reported missing, the piece table marks its cover PENDING-STANAGE (no PASS is printed for it)",
  Block[{fileExistsQ}, fileExistsQ[f_String] := (f =!= partFile["B", 2]) && Global`pkgFileExistsQ[f]; partStatus["B", 2] === "PENDING-STANAGE" && coverStatusOne["B"] === "PENDING-STANAGE"]];
control["K23 a final log with an added FAIL line is refused by the log test",
  ! logOK[StringReplace[logText["c3-two/logs/st8-b.log"], "ALL CHECKS PASSED" -> "FAIL  inserted\nALL CHECKS PASSED"], "checks: 14 passed, 0 failed;  controls: 4 of 4 detected"]];

controlP["K24 the class-table comparisons are not vacuous: c3-one's recorded minimum of its regular crossings + 1e-6, and c3-two's minimum of its crossings + 1e-6, are refused",
  Module[{cm = cmOne[{"B1", "regular"}], cs = Select[condsOne, {#["kind"], #["class"]} === {"B1", "regular"} &], a, br = First[Select[two["classes"], #["class"] === {"B1", "crossing"} &]], sub},
   a = Min[min1[idxOfId[#["id"]]]["A56"] & /@ cs]; sub = Select[condsTwo, {#["kind"], #["class"]} === {"B1", "crossing"} && ! TrueQ[#["start"]] &];
   ! closeQ[cm["min56"] + 10^-6, a] && Min[#["certifiedMinMargin"] & /@ sub] != br["byRelation"][[1, 3]] + 10^-6]];

(* ================================================================================================ *)
section["data/asm8.m"];
outData = <|"note" -> "agent c3-asm, asm8.wls (E8 large radius, lr8c23): assembly of C2 (the link) and C3 (two stability implementations).  The hypothesis N of C3 discharged by C2; the condition sets of c3-one and c3-two compared in canonical form (keys as in c3-two's stab-two.m; relations c, f, f-l, T, m, mu, Re, Im, V, RePA, ImPA); the margin table (lower bounds of sign*M/w, both implementations); the degenerate conditions; the combinatorial type for t >= 5 derived from the certified signs (equal to b1-geom.m, b2-geom.m, Appendix A, the event tables); the piece table (CERTIFIED-LOCAL / PENDING-STANAGE).",
   "status" -> If[pendingQ, "PENDING-STANAGE", "CERTIFIED-LOCAL"], "pieces" -> pieceTable,
   "N" -> Nlist, "trackerOrder" -> trk, "corners" -> cornerOf, "levels" -> levOf, "l" -> link["lp"], "y" -> yOf, "o" -> AssociationThread[trk -> oOrd],
   "D0" -> AssociationThread[trk -> D0], "Nprincipal" -> link["Nprincipal"], "kShift" -> kSh,
   "dSup" -> <|"c3-two" -> dSup2, "c3-one" -> dBar1|>, "windowMinOut" -> minOut, "epsC" -> epsC,
   "common" -> Length[common], "onlyOne" -> only1, "onlyTwo" -> only2,
   "marginTable" -> Map[KeyDrop[#, "argmin2"] &, rows], "binding" -> Map[{#, best2[#]} &, binding],
   "degenerate" -> <|"c3-two" -> degTwo, "c3-one" -> degOne|>,
   "type" -> If[pendingQ, Missing["pending"], stripW[typ1]], "totals" -> totals,
   "startRatio" -> <|"c3-two certified" -> vr, "mine" -> AssociationMap[startIneq[#, dSup2, 1]["ratioLow"] &, trk]|>,
   "inputs" -> <|"link" -> sha[lr <> "/c2-link/data/link.m"], "stabOne" -> sha[lr <> "/c3-one/data/stab-one.m"], "condsOne" -> shaConds,
     "stabTwo" -> sha[lr <> "/c3-two/data/stab-two.m"], "projectFiles" -> Map[#[[1]] -> projSha[#] &, projFiles]|>,
   "script" -> sha[FileNameJoin[{asmHere, "asm8.wls"}]]|>;
Global`pkgPut[outData, FileNameJoin[{asmHere, "data", "asm8.m"}]];
check["data/asm8.m written and read back identical", Global`pkgGet[FileNameJoin[{asmHere, "data", "asm8.m"}]] === outData];
finish[];
