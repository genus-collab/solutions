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
(* vr8-b.wls [SELECTION] -- agent v-rev3 (E8 large radius, workflow lr8c23, stage C4): THE THIRD CERTIFICATION of C3, with my own
   code (vr8-lib.wl), constants, enumeration, expected signs, cover of [5, oo) and tail argument; plus the link inequalities of C2 at
   t = 5 and 6 with the same enclosures.  It shares no code with c3-one, c3-two or v-ver.
   SELECTION = "all" (default): every condition of my enumeration; "tight": the tightest classes and the random sample only.
   Sections: S0 inputs (sha256) | S1 constants (exact identities) | S2 the C1 data read into my representation (exact checks) |
   S3 the link at t = 5 (fx-14 startBalls, fx-13 endBalls) and t = 6 (fx-17 endBalls) | S4 my enumeration, the window lemma, comparison
   of the sets with both implementations | S5 my expected signs (t -> infinity) and their comparison with both implementations |
   S6 THE CERTIFICATION on my cover: [5, 6] by 1/8, [6, 8] by 1/4, [8, 12] by 1/2, [12, 16] by 1, and the tail box of all t >= 16 |
   S7 numerical sanity (theta = 0 model; NOT proof) | S8 controls (each must be refused) | S9 data file.
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 vr8-b.wls all > logs/vr8-b.log 2>&1 *)
$HistoryLength = 0;
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
argv = Rest[$ScriptCommandLine];
selMode = If[Length[argv] >= 1, argv[[1]], "all"];
Global`pkgGet[FileNameJoin[{here, "vr8-lib.wl"}]];
proj = Global`pkgVProj;
lrDir = Global`pkgParentDirectory[here];
fDir = proj <> "/cluster/e8-track-final/e8-track-survey";
t00 = AbsoluteTime[];
Print["vr8-b.wls  ", DateString[], "  ", $Version, "  selection ", selMode, "  here ", here];

nPass = 0; nFail = 0; nCtl = 0; nCtlOk = 0; failNames = {};
chk[name_String, cond_] := If[TrueQ[cond], nPass++; Print["PASS  ", name], nFail++; AppendTo[failNames, name]; Print["FAIL  ", name]];
ctl[name_String, refused_] := (nCtl++; If[TrueQ[refused], nCtlOk++; Print["CONTROL refused  ", name],
     AppendTo[failNames, "control: " <> name]; Print["CONTROL NOT REFUSED  ", name]]);
section[x_] := Print["\n=== ", x, "   [", Round[AbsoluteTime[] - t00, 0.1], " s]"];
info[x__] := Print["  ", x];
sha[f_String] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nf[x_, d_: 6] := If[x === Infinity || x === -Infinity, x, N[Floor[x 10^d]/10^d]];

(* ================================================================================================ *)
section["S0  inputs (read only; sha256 checked before use)"];
c1File = proj <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m";
defFile = fDir <> "/work/route2e8/cert8/tracker/data/e8-defdata.m";
anchorFile = fDir <> "/CODE-SHA256SUMS.txt";
vtEvFile = fDir <> "/work/route2e8/cert8/tracker/vt-events.wl";
asmFile = fDir <> "/results/jobs/assembly.m";
jobFile[nm_] := fDir <> "/results/jobs/" <> nm <> "/result.m";
oneFile = lrDir <> "/c3-one/data/stab-one.m";
twoFile = lrDir <> "/c3-two/data/stab-two.m";
linkFile = lrDir <> "/c2-link/data/link.m";
b1File = proj <> "/work/route2e8/lr8/b1/data/b1-geom.m"; b2File = proj <> "/work/route2e8/lr8/b2/data/b2-geom.m";
pins = {{"C1 file of record e8-enclosures-t5.m", c1File, "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d"},
   {"defdata e8-defdata.m (canonical strings)", defFile, "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"anchor CODE-SHA256SUMS.txt", anchorFile, "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"pinned vt-events.wl", vtEvFile, "ee8fb94cb2431af4d3855a7fbc606367e07681993e0576359d671d9eeab404a3"},
   {"certificate VERDICT.txt", fDir <> "/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
   {"certificate assembly.m", asmFile, "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"c3-one data/stab-one.m (comparison only)", oneFile, "32c4be4ce4395756270720aa8c71eb732d8758e4ec19d44d750a176cd057faf7"},
   {"c3-two data/stab-two.m (comparison only)", twoFile, "3109e14ddb5a0430274e4742b19f87e398dbecff71b71c772b5b41c93b4f10f3"},
   {"c2-link data/link.m (comparison only)", linkFile, "744b05d79c57d1651deecee9125ac80439344f9b13ff05c960a789cb8464315c"},
   {"LR8/b1 b1-geom.m (the skeleton read by b1-book)", b1File, "0c0481a1e83f61d52af498551b9b8277338f8e57fb8060804e0d79c3fa4c433f"},
   {"LR8/b2 b2-geom.m (the skeleton read by b2-book)", b2File, "3b232e186c5779a913b6934077a387d52477d73662c74b9f9f91210e558fb7d1"}};
Do[chk["S0 sha256 of the " <> pp[[1]] <> " = " <> StringTake[pp[[3]], 16] <> "...", sha[pp[[2]]] === pp[[3]]], {pp, pins}];
anchorTxt = StringReplace[Global`pkgImport[anchorFile, "Text"], "\r" -> ""];
chk["S0 the anchor lists the defdata (cf25a987...) and vt-events.wl (ee8fb94c...) with these sha256",
  StringContainsQ[anchorTxt, pins[[2, 3]] <> " *./work/route2e8/cert8/tracker/data/e8-defdata.m"] &&
   StringContainsQ[anchorTxt, pins[[4, 3]] <> " *./work/route2e8/cert8/tracker/vt-events.wl"]];
vtTxt = Global`pkgImport[vtEvFile, "Text"];
chk["S0 the far end of the pinned code (vt-events.wl): $log50 = bLogR[50] and ef = Re L_m + log 50 + i pi k0 (VTEFarEnd and stringPart), vertices start, bends, far",
  StringContainsQ[vtTxt, "$log50 := $log50 = bLogR[50];"] && StringContainsQ[vtTxt, "ef = tmAddBall[VTCReTM[Ls[[m]]], bAdd[$log50, bScale[bPi[], I k0]]];"] &&
   StringContainsQ[vtTxt, "tmAddBall[VTCReTM[Ls[[best]]], bAdd[$log50, bScale[bPi[], I k0]]]]"] &&
   StringContainsQ[vtTxt, "vIds = Join[{{jo, ns}}, bends[[All, 1]], {\"far\"}];"]];
chk["S0 VERDICT.txt begins 'VERDICT: CERTIFIED (0, 6]'", StringStartsQ[Global`pkgImport[pins[[5, 2]], "Text"], "VERDICT: CERTIFIED (0, 6]"]];
asmD = Global`pkgGet[asmFile];
jobsRec = Association[Rule @@@ asmD["inputs"]["jobs"]];
chk["S0 assembly.m: certified -> True, range {0, 6}, and it records the sha256 of fx-13, fx-14, fx-17 equal to the files read here",
  asmD["certified"] === True && asmD["range"] === {0, 6} && AllTrue[{"fx-13", "fx-14", "fx-17"}, jobsRec[# <> "/result.m"] === sha[jobFile[#]] &]];

(* ================================================================================================ *)
section["S1  constants (exact identities behind my series; brackets)"];
gauss = (57 + I)^44 (239 + I)^7 (682 - I)^12 (12943 + I)^24;
chk["S1 Stormer's identity: (57+i)^44 (239+i)^7 (682-i)^12 (12943+i)^24 = c (1 + i) with c > 0 EXACTLY (so 44 atan(1/57) + 7 atan(1/239) - 12 atan(1/682) + 24 atan(1/12943) = pi/4 + 2 pi k; the sum lies in (-12/682, 44/57 + 7/239 + 24/12943) subset (-1/4, 1), so k = 0)",
  Re[gauss] == Im[gauss] && Re[gauss] > 0];
logIdent = AllTrue[{{2, 4}, {3, 9}, {5, 25}}, Function[pq, Times @@ MapThread[((#1 + 1)/(#1 - 1))^#2 &, {logN, logC[pq[[1]]]}] == pq[[2]]]];
chk["S1 the arcoth formulas: prod ((n+1)/(n-1))^c_n = 4, 9, 25 EXACTLY for log 2, log 3, log 5 (n = 251, 449, 4801, 8749; 2 arcoth n = log((n+1)/(n-1)))", logIdent];
chk["S1 brackets: pi, log 2, log 3, log 5 enclosed with width < 2^-170 and lo < hi; pi in (3, 4)",
  vPi[[2]] - vPi[[1]] < 2^-170 && AllTrue[{2, 3, 5}, 0 < vLog[#][[2]] - vLog[#][[1]] < 2^-170 &] && 3 < vPi[[1]] < vPi[[2]] < 4];
info["NUM sanity: pi, logs inside their brackets (60 digits): ", And[vPi[[1]] < N[Pi, 60] < vPi[[2]], AllTrue[{2, 3, 5}, vLog[#][[1]] < N[Log[#], 60] < vLog[#][[2]] &]]];
chk["S1 the phases: e^{i pi k/60} = w^k with w enclosed by Taylor; w^60 contains -1, w^120 contains 1, |w|^2 contains 1; widths < 2^-160",
  Module[{w60 = vPhTab[[61]], w120 = cMul[vPhTab[[120]], vW], n2 = iAdd[iMul[vW[[1]], vW[[1]]], iMul[vW[[2]], vW[[2]]]]},
   w60[[1, 1]] <= -1 <= w60[[1, 2]] && w60[[2, 1]] <= 0 <= w60[[2, 2]] && w120[[1, 1]] <= 1 <= w120[[1, 2]] && n2[[1]] <= 1 <= n2[[2]] &&
    Max[Map[#[[1, 2]] - #[[1, 1]] &, vPhTab]] < 2^-160]];
c1 = Global`pkgGet[c1File];
chk["S1 s = e^{-t/2}: my enclosure at t = 5 lies below C1's s0 = 41043/500000, contains the 60-digit value, and s(16) < 1/2900",
  vS[5][[2]] <= c1["s0"] && vS[5][[1]] < N[Exp[-5/2], 60] < vS[5][[2]] && vS[16][[2]] < 1/2900];

(* ================================================================================================ *)
section["S2  the C1 data read into my representation (exact checks)"];
def = Global`pkgGet[defFile];
trk = c1["trackerOrder"];
Nlift = {0, 8, 7, 7, 7, 8, 7, 7, 7};
cornerExp = {"C+", "p7", "p1", "E6&E7", "p8", "E5&E6", "E2&E1", "E4&E5", "C-"};
chk["S2 tracker order {1, 2, 2', 3, 3', 4, 4', 5, 6} = defdata labels = C1 trackerOrder; corners (C+, p7, p1, E6&E7, p8, E5&E6, E2&E1, E4&E5, C-)",
  trk === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && def["labels"] === trk && (c1["cornerOfLabel"] /@ trk) === cornerExp &&
   (c1["bounds"][#]["corner"] & /@ trk) === cornerExp];
bnd = c1["bounds"] /@ trk;
symS = vSym["s"]; symR = vSym["r"]; symQ = vSym["Qv"];
marks = {2, 4, 6, 5, 4, 3, 2, 3}; dQ = {2, 1, 1, 2, 1, 1, 1, 3};
vL = bnd[[All, "level"]];
lam0 = Table[bnd[[j]]["lamstar"] /. symR -> 0, {j, 9}];
vCsign = Table[Which[bnd[[j]]["lamstar"] === (1 + symR)^2, 1, bnd[[j]]["lamstar"] === (1 - symR)^2, -1, True, 0], {j, 9}];
chk["S2 levels (199, 210, 204, 206, 202, 203, 200, 201, 199); lambda*(0) rational and non-zero; lambda* = (1 + r)^2 at C+ and (1 - r)^2 at C-, constant elsewhere",
  vL === {199, 210, 204, 206, 202, 203, 200, 201, 199} && AllTrue[lam0, Element[#, Rationals] && # != 0 &] && vCsign === {1, 0, 0, 0, 0, 0, 0, 0, -1} &&
   AllTrue[Range[2, 8], FreeQ[bnd[[#]]["lamstar"], symR] &]];
vRatio = Abs[lam0]; vLv = logVec /@ vRatio; argOverPi = If[# > 0, 0, 1] & /@ lam0;
chk["S2 logLamStarCan = log|lambda*| + i pi arg/pi exactly (non-C corners) and 2 Log(1 +- r) at C+-; |lambda*| = 2^a 3^b 5^c",
  AllTrue[Range[2, 8], Simplify[bnd[[#]]["logLamStarCan"] - (Log[vRatio[[#]]] + I Pi argOverPi[[#]])] === 0 &] &&
   bnd[[1]]["logLamStarCan"] === 2 Log[1 + symR] && bnd[[9]]["logLamStarCan"] === 2 Log[1 - symR] &&
   AllTrue[Range[9], Times @@ ({2, 3, 5}^vLv[[#]]) == vRatio[[#]] &]];
qSub = {symQ[k_] :> Exp[I Pi marks[[k]]/60] symS^(2 dQ[[k]]), symR -> Exp[I Pi/20] symS};
chk["S2 cAlongPathS = c with Q_k = e^{i pi marks_k/60} s^(2 d_k), r = e^{i pi/20} s (my own substitution, exact), for all nine labels; c(C-) = -c(C+)",
  AllTrue[Range[9], Simplify[ExpToTrig[Expand[(bnd[[#]]["c"] /. qSub) - bnd[[#]]["cAlongPathS"]]]] === 0 &] &&
   Simplify[bnd[[1]]["c"] + bnd[[9]]["c"]] === 0];
vCoef = vTerms /@ bnd[[All, "cAlongPathS"]];
chk["S2 the psi polynomials: every term a e^{i pi q} s^e with a rational, q in Z/60, e >= 2; max over labels of sum|a| s0^e < 1/50",
  AllTrue[Flatten[vCoef, 1], Element[#[[1]], Rationals] && IntegerQ[60 #[[2]]] && IntegerQ[#[[3]]] && #[[3]] >= 2 &] &&
   Max[Table[Total[Abs[#[[1]]] c1["s0"]^#[[3]] & /@ vCoef[[j]]], {j, 9}]] < 1/50];
vEpoly = Table[Association[Map[#[[1, 1]] -> #[[2]] &, CoefficientRules[bnd[[j]]["Epoly"], {symS}]]], {j, 9}];
chk["S2 E_b = Epoly(s): a polynomial in s with non-negative rational coefficients and exponents >= 4 (so E_b and E_b/s are non-decreasing in s)",
  AllTrue[Range[9], PolynomialQ[bnd[[#]]["Epoly"], symS] && AllTrue[Values[vEpoly[[#]]], Element[#1, Rationals] && #1 >= 0 &] && Min[Keys[vEpoly[[#]]]] >= 4 &]];
vY = Table[bnd[[j]]["phaseOverPi"] + argOverPi[[j]] + 2 Nlift[[j]], {j, 9}];
yExp = {-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12};
chk["S2 y_b = phaseOverPi_b + arg(lambda*_b)/pi + 2 N_b = (-113/12, 73/12, 89/20, 313/60, 83/15, 191/30, 331/60, 11/2, 55/12) (c2-link's table); all in Z/60",
  vY === yExp && AllTrue[vY, IntegerQ[60 #] &]];
(* the exact form of the positions: ell1_b(t) + 2 pi i N_b = L t + l + i pi y + psi_b(t), psi_b = Log(1 + c) (+ 2 Log(1 +- r)) *)
reconEll[j_, tt_] := vL[[j]] tt + Log[vRatio[[j]]] + I Pi (vY[[j]] - 2 Nlift[[j]]) +
   If[vCsign[[j]] != 0, 2 Log[1 + vCsign[[j]] Exp[I Pi/20 - tt/2]], 0] + Log[1 + (bnd[[j]]["cAlongPathS"] /. symS -> Exp[-tt/2])];
identSym = Table[Module[{tv = Unique["tv"], dd}, dd = bnd[[j]]["ell1"][tv] - reconEll[j, tv];
     TrueQ[Simplify[dd] === 0] || TrueQ[Simplify[ExpToTrig[dd]] === 0]], {j, 9}];
identNum = Table[Max[Table[Abs[N[bnd[[j]]["ell1"][tt] - reconEll[j, tt], 60]], {tt, {5, 15/2, 13, 40}}]], {j, 9}];
chk["S2 the position identity ell1_b(t) = L_b t + log|lambda*_b| + i pi (y_b - 2 N_b) + psi_b(t) holds for the C1 Functions: symbolically (Simplify = 0) for all nine labels",
  AllTrue[identSym, TrueQ]];
info["   numerically (60 digits, t = 5, 15/2, 13, 40): max deviation ", ScientificForm[Max[identNum], 3]];
pairsAll = Subsets[Range[9], {2}];
nAB[a_, b_] := Round[(vY[[a]] - vY[[b]])/2];
chk["S2 same limiting argument (y_a - y_b in 2Z) ONLY for the node pair (1, 6); no tie in n_ab; the closest other pairs are pi/60 apart, exactly (3', 4') and (4', 5)",
  Select[pairsAll, IntegerQ[(vY[[#[[1]]]] - vY[[#[[2]]]])/2] &] === {{1, 9}} && NoneTrue[pairsAll, IntegerQ[vY[[#[[1]]]] - vY[[#[[2]]]]] && OddQ[vY[[#[[1]]]] - vY[[#[[2]]]]] &] &&
   Module[{dd = Map[{#, Abs[vY[[#[[1]]]] - vY[[#[[2]]]] - 2 nAB @@ #]} &, DeleteCases[pairsAll, {1, 9}]]}, Min[dd[[All, 2]]] == 1/60 &&
     Sort[Select[dd, #[[2]] == 1/60 &][[All, 1]]] === {{5, 7}, {7, 8}}]];
linkD = Global`pkgGet[linkFile]; oneD = Global`pkgGet[oneFile]; twoD = Global`pkgGet[twoFile];
chk["S2 the hypothesis N = (0, 8, 7, 7, 7, 8, 7, 7, 7) is the N of the link (c2-link data/link.m) and of both implementations",
  (linkD["N"] /. a_Association :> Values[a]) === Nlift || Values[linkD["N"]] === Nlift];
info["   link.m N: ", linkD["N"], "  c3-one hypotheses: ", Short[oneD["hypotheses"], 2]];
(* the principal lifts for every t >= 5 (reconciliation with v-kraw2): |Im d_b| < pi (1 - |y_b - 2 k_b|), k_b = round(y_b/2) *)
boxAll5 = vBox[5, Infinity];
kPr = Round[vY/2];
chk["S2 principal lifts (all t >= 5): with k = round(y/2) = (-5, 3, 2, 3, 3, 3, 3, 3, 2), sup |Im d_b| < pi (1 - |y_b - 2 k_b|) on the box of all t >= 5, so Log u_b = ell_b - 2 pi i k_b and N - k = (5, 5, 5, 4, 4, 5, 4, 4, 5)",
  kPr === {-5, 3, 2, 3, 3, 3, 3, 3, 2} && Nlift - kPr === {5, 5, 5, 4, 4, 5, 4, 4, 5} &&
   AllTrue[Range[9], iAbsUp[boxAll5["dev"][[#, 2]]] < vPi[[1]] (1 - Abs[vY[[#]] - 2 kPr[[#]]]) &]];
dSup = Table[cAbsUp[boxAll5["dev"][[j]]], {j, 9}];
info["   sup_{t>=5} |d_b| <= ", N[dSup, 4]];

(* ================================================================================================ *)
section["S3  the link at t1 = 5 (and at 6) with my own enclosures of ell1 and E"];
linkTest[balls_, tt_, nl_] := Module[{bx = vBox[tt, tt], reI, others, lift},
   reI = Table[iAdd[iAdd[iPt[tt vL[[c]]], iSum[MapThread[iScal[#1, #2] &, {vLv[[c]], {vLog[2], vLog[3], vLog[5]}}]]], bx["dev"][[c, 1]]], {c, 9}];
   others = Table[Module[{z = balls[[b, 1]], rho = balls[[b, 2]], lo, hi},
      lo = vDn[Re[z] - rho]; hi = vUp[Re[z] + rho];
      AllTrue[DeleteCases[Range[9], b], hi < reI[[#, 1]] || lo > reI[[#, 2]] &]], {b, 9}];
   lift = Table[Module[{z = balls[[b, 1]], rho = balls[[b, 2]], iy},
      iy = iAdd[iScal[vY[[b]] - 2 Nlift[[b]] + 2 nl[[b]], vPi], bx["dev"][[b, 2]]];
      vUp[Max[Abs[Im[z] - iy[[1]]], Abs[Im[z] - iy[[2]]]] + rho] < vPi[[1]]], {b, 9}];
   <|"others" -> others, "lift" -> lift|>];
fx13 = Global`pkgGet[jobFile["fx-13"]]; fx14 = Global`pkgGet[jobFile["fx-14"]]; fx17 = Global`pkgGet[jobFile["fx-17"]];
chk["S3 the ball sets: fx-14 [T1, T2] = [5, 21/4] (startBalls at T1 = 5), fx-13 [19/4, 5] (endBalls at T2 = 5), fx-17 [23/4, 6] (endBalls at 6); all CERTIFIED, fixed; 9 exact balls each (rational centres and radii)",
  fx14["T1"] == 5 && fx13["T2"] == 5 && fx17["T2"] == 6 && AllTrue[{fx13, fx14, fx17}, #["status"] === "CERTIFIED" && #["mode"] === "fixed" &] &&
   AllTrue[Join[fx14["startBalls"], fx13["endBalls"], fx17["endBalls"]], Element[Re[#[[1]]], Rationals] && Element[Im[#[[1]]], Rationals] && Element[#[[2]], Rationals] && #[[2]] >= 0 &] &&
   Length[fx14["startBalls"]] == 9 && Length[fx13["endBalls"]] == 9 && Length[fx17["endBalls"]] == 9];
lt1 = linkTest[fx14["startBalls"], 5, Nlift]; lt2 = linkTest[fx13["endBalls"], 5, Nlift]; lt3 = linkTest[fx17["endBalls"], 6, Nlift];
chk["S3 (others) at t = 5 on fx-14 startBalls AND fx-13 endBalls: each tracker ball misses ell1_c(5) + 2 pi i Z + closed disc(0, E_c(5)) for every c != b (real parts)",
  AllTrue[Join[lt1["others"], lt2["others"]], TrueQ]];
chk["S3 (lift) at t = 5 on both ball sets: |Im z_b - Im(ell1_b + 2 pi i N_b)| + rho_b + E_b(5) < pi with N = (0, 8, 7, 7, 7, 8, 7, 7, 7)",
  AllTrue[Join[lt1["lift"], lt2["lift"]], TrueQ]];
chk["S3 at t = 6 (fx-17 endBalls, the smallest C-pair gap): (others) and (lift) with the same N and map", AllTrue[Join[lt3["others"], lt3["lift"]], TrueQ]];
cGap = Module[{bx = vBox[5, 5], z1 = fx14["startBalls"][[1]], z6 = fx14["startBalls"][[9]]},
   {vDn[Re[z1[[1]]] - z1[[2]] - (5 199 + bx["dev"][[9, 1, 2]])], vDn[(5 199 + bx["dev"][[1, 1, 1]]) - (Re[z6[[1]]] + z6[[2]])]}];
info["   C-pair real gaps at t = 5 (ball 1 vs set 6, set 1 vs ball 6): ", nf /@ cGap, "  (c2-link 0.325986)"];

(* ================================================================================================ *)
section["S4  my enumeration of the (edge, obstacle) pairs; the window lemma; the sets of both implementations"];
yv[{j_Integer, n_Integer}] := vY[[j]] + 2 n; yv[{"far", k0_}] := k0;
reKey[{j_Integer, _}] := {vL[[j]], vRatio[[j]]}; reKey[{"far", _}] := {vL[[2]], 50 vRatio[[2]]};
cmpRe[k1_, k2_] := If[k1[[1]] != k2[[1]], Sign[k1[[1]] - k2[[1]]], Sign[k1[[2]] - k2[[2]]]];
strs = def["strings"];
strData = Table[Module[{verts = Join[{{st["jo"], st["nStart"]}}, st["canon"][[All, 1]], {{"far", st["k0"]}}]},
    <|"label" -> st["label"], "verts" -> verts, "sides" -> st["canon"][[All, 2]], "k0" -> st["k0"]|>], {st, strs}];
nEdges = Total[Length[#["verts"]] - 1 & /@ strData]; nBends = Total[Length[#["sides"]] & /@ strData];
hairQ[sd_, k_] := sd["verts"][[k]] === sd["verts"][[k + 2]];
nHair = Total[Table[Count[Range[Length[sd["sides"]]], k_ /; hairQ[sd, k]], {sd, strData}]];
chk["S4 the nine canonical strings: 229 bends, 238 edges (the first edge from the start, the last to the far end), 8 hairpins (V_{k-1} = V_{k+1}), 221 turns",
  nBends == 229 && nEdges == 238 && nHair == 8];
winHalf = 2;
enumEdge[a_, b_, wh_] := Module[{lo = Min[yv[a], yv[b]] - wh, hi = Max[yv[a], yv[b]] + wh},
   Flatten[Table[Map[{j, #} &, Range[Ceiling[(lo - vY[[j]])/2], Floor[(hi - vY[[j]])/2]]], {j, 9}], 1] // DeleteCases[#, a | b] &];
classify[a_, b_, o_] := Module[{cOA = cmpRe[reKey[o], reKey[a]], cOB = cmpRe[reKey[o], reKey[b]], cBA = cmpRe[reKey[b], reKey[a]]},
   If[cBA == 0, Abort[]];
   Which[cOA == 0, If[yv[o] == yv[a], "plateau@A", "same@A"], cOB == 0, If[yv[o] == yv[b], "plateau@B", "same@B"],
    cOA == cBA && cOB == -cBA, "crossing", cOA == -cBA, If[b[[1]] === "far", "last", "behind"], cOB == cBA, "beyond", True, Abort[]]];
pairs = Flatten[Table[Module[{sd = strData[[i]]}, Flatten[Table[Map[<|"str" -> i, "e" -> e, "A" -> sd["verts"][[e]], "B" -> sd["verts"][[e + 1]], "O" -> #,
         "cls" -> classify[sd["verts"][[e]], sd["verts"][[e + 1]], #], "own" -> (# === sd["verts"][[1]])|> &,
        enumEdge[sd["verts"][[e]], sd["verts"][[e + 1]], winHalf]], {e, Length[sd["verts"]] - 1}], 1]], {i, 9}], 1];
clsT = Association[Rule @@@ Tally[pairs[[All, "cls"]]]];
info["   classes: ", clsT, ";  own-start pairs ", Count[pairs, x_ /; x["own"]], ";  on the last edges ", Count[pairs, x_ /; x["B"][[1]] === "far"]];
chk["S4 my enumeration: 4897 pairs = 1166 crossing + 1185 same-level (615 at A, 570 at B) + 114 plateau (58 + 56) + 1322 far-behind (938 + 384 on the last edges) + 1110 far-beyond; 34 own-start pairs; 425 on the last edges",
  Length[pairs] == 4897 && clsT["crossing"] == 1166 && clsT["same@A"] == 615 && clsT["same@B"] == 570 && clsT["plateau@A"] == 58 && clsT["plateau@B"] == 56 &&
   clsT["behind"] == 938 && clsT["last"] == 384 && clsT["beyond"] == 1110 && Count[pairs, x_ /; x["own"]] == 34 && Count[pairs, x_ /; x["B"][[1]] === "far"] == 425];
(* window lemma: the exact minimum distance of a lift outside a window from the edge's leading height range *)
minOut[wh_] := Min[Flatten[Table[Module[{sd = strData[[i]], a, b, lo, hi},
       Table[a = sd["verts"][[e]]; b = sd["verts"][[e + 1]]; lo = Min[yv[a], yv[b]]; hi = Max[yv[a], yv[b]];
        Table[Module[{nUp = Floor[(hi + wh - vY[[j]])/2] + 1, nDn = Ceiling[(lo - wh - vY[[j]])/2] - 1}, Min[vY[[j]] + 2 nUp - hi, lo - (vY[[j]] + 2 nDn)]], {j, 9}],
        {e, Length[sd["verts"]] - 1}]], {i, 9}]]];
mo = minOut[winHalf];
imSup = Max[Table[iAbsUp[boxAll5["dev"][[j, 2]]], {j, 9}]];
chk["S4 window lemma: every lift outside a window is at least (121/60) pi from the edge's leading height range (exact minimum), and (121/60) pi > 2 sup_{t>=5} max_b |Im d_b| (my bound); the far end has no height deviation",
  mo == 121/60 && mo vPi[[1]] > 2 imSup];
info["   2 max sup|Im d_b| = ", nf[2 imSup], " < ", nf[mo vPi[[1]]]];
(* the sets of the implementations *)
lab = trk;
keyOf[{j_Integer, n_Integer}] := {lab[[j]], n}; keyOf[{"far", k0_}] := {"far", k0};
myB1Keys = Map[{"B1", strData[[#["str"]]]["label"], #["e"], keyOf[#["A"]], keyOf[#["B"]], keyOf[#["O"]]} &, pairs];
twoConds = twoD["conditions"]; twoByKey = GroupBy[twoConds, #["key"] &];
twoB1Keys = Select[Keys[twoByKey], First[#] === "B1" &];
oneConds = oneD["conditions"];
oneB1 = Select[oneConds, #["kind"] === "B1" &];
oneKeyOf[x_] := {"B1", x["string"], x["edge"], keyOf[x["A"]], If[x["B"] === "far", {"far", strData[[First[Flatten[Position[strData[[All, "label"]], x["string"]]]]]]["k0"]}, keyOf[x["B"]]], keyOf[x["obstacle"]]};
oneB1Keys = oneKeyOf /@ oneB1;
chk["S4 my 4897 (string, edge, obstacle) pairs = c3-one's 4897 B1 rows = c3-two's 4897 B1 keys, as sets (no duplicates)",
  Length[Union[myB1Keys]] == 4897 && Sort[myB1Keys] === Sort[twoB1Keys] && Sort[oneB1Keys] === Sort[myB1Keys]];
twoCls = Association[Map[#["key"] -> #["class"] &, Select[twoConds, #["kind"] === "B1" &]]];
myClsTwo = Association[MapThread[#1 -> Switch[#2["cls"], "crossing", "crossing", "same@A", "same-level@A", "same@B", "same-level@B", "plateau@A", "plateau@A",
       "plateau@B", "plateau@B", "behind", "far-behind", "last", "far-behind", "beyond", "far-beyond"] &, {myB1Keys, pairs}]];
chk["S4 my classes = c3-two's classes pair by pair (my 'last' = c3-two's far-behind on the last edges); own-start flags = c3-two's 'start'",
  AllTrue[myB1Keys, myClsTwo[#] === twoCls[#] &] && AllTrue[MapThread[{#1, #2["own"]} &, {myB1Keys, pairs}], twoByKey[#[[1]]][[1]]["start"] === #[[2]] &]];

(* ================================================================================================ *)
section["S5  my conditions and expected signs (derived at t -> infinity from the leading data), compared with both implementations"];
sigmaEnd[e_] := If[e[[1]] === 1, -1, If[e[[1]] === 9, 1, Abort[]]];   (* O - E ~ sigma 4 r at a C end *)
ldRe[x_] := If[x["x1"] != 0, Sign[x["x1"]], Sign[N[x["lv"] . Log[{2, 3, 5}], 30]]];
conds = {};
addC[rec_] := AppendTo[conds, rec];
Do[Module[{p = pairs[[ip]], a, b, o, X, Y, cBA, cls, key = myB1Keys[[ip]], c1v},
   a = p["A"]; b = p["B"]; o = p["O"]; cls = p["cls"]; cBA = cmpRe[reKey[b], reKey[a]];
   Y = linSub[posLin[b], posLin[a]];
   Switch[cls,
    "crossing", c1v = (yv[o] - yv[a]) (reKey[b][[1]] - reKey[a][[1]]) - (reKey[o][[1]] - reKey[a][[1]]) (yv[b] - yv[a]);
     If[c1v == 0, Abort[]];
     addC[<|"key" -> key, "rel" -> "c", "cls" -> "crossing", "sg" -> Sign[c1v], "mg" -> {"ImP", linSub[posLin[o], posLin[a]], Y}, "C1" -> c1v/(reKey[b][[1]] - reKey[a][[1]]), "own" -> p["own"]|>],
    "same@A", addC[<|"key" -> key, "rel" -> "c", "cls" -> "same-level", "sg" -> Sign[(yv[o] - yv[a]) cBA], "mg" -> {"ImP", linSub[posLin[o], posLin[a]], Y}, "own" -> p["own"]|>],
    "same@B", addC[<|"key" -> key, "rel" -> "c", "cls" -> "same-level", "sg" -> Sign[(yv[o] - yv[b]) cBA], "mg" -> {"ImP", linSub[posLin[o], posLin[b]], Y}, "own" -> p["own"]|>],
    "plateau@A", Module[{sgm = sigmaEnd[a]},
      addC[<|"key" -> key, "rel" -> "c", "cls" -> "plateau c", "sg" -> sgm cBA, "mg" -> {"ImP", linSub[posLin[o], posLin[a]], Y}, "own" -> p["own"]|>];
      If[sgm cBA < 0, addC[<|"key" -> key, "rel" -> "fb", "cls" -> "plateau foot (behind A)", "sg" -> -1, "mg" -> {"ReP", linSub[posLin[o], posLin[a]], Y}, "own" -> p["own"]|>]]],
    "plateau@B", Module[{sgm = sigmaEnd[b]},
      addC[<|"key" -> key, "rel" -> "c", "cls" -> "plateau c", "sg" -> sgm cBA, "mg" -> {"ImP", linSub[posLin[o], posLin[b]], Y}, "own" -> p["own"]|>];
      If[sgm cBA > 0, addC[<|"key" -> key, "rel" -> "fa", "cls" -> "plateau foot (beyond B)", "sg" -> 1, "mg" -> {"ReP", linSub[posLin[o], posLin[b]], Y}, "own" -> p["own"]|>]]],
    "behind", addC[<|"key" -> key, "rel" -> "fb", "cls" -> "far-behind", "sg" -> -1, "mg" -> {"ReP", linSub[posLin[o], posLin[a]], Y}, "own" -> p["own"]|>],
    "last", addC[<|"key" -> key, "rel" -> "c", "cls" -> "last edge", "sg" -> Sign[-(reKey[o][[1]] - reKey[a][[1]]) (b[[2]] - yv[a])], "mg" -> {"ImP", linSub[posLin[o], posLin[a]], Y}, "own" -> p["own"]|>],
    "beyond", addC[<|"key" -> key, "rel" -> "fa", "cls" -> "far-beyond", "sg" -> 1, "mg" -> {"ReP", linSub[posLin[o], posLin[b]], Y}, "own" -> p["own"]|>]]], {ip, Length[pairs]}];
(* (B2) turns *)
Do[Module[{sd = strData[[i]]}, Do[If[! hairQ[sd, k], Module[{v0 = sd["verts"][[k]], v1 = sd["verts"][[k + 1]], v2 = sd["verts"][[k + 2]], X, Y, t1},
      X = linSub[posLin[v2], posLin[v1]]; Y = linSub[posLin[v1], posLin[v0]];
      t1 = X["py"] Y["x1"] - X["x1"] Y["py"];
      addC[<|"key" -> {"B2", sd["label"], k, keyOf[v1]}, "rel" -> "T", "cls" -> If[v1[[1]] === 3, "turn (p1 pass)", "turn"], "sg" -> sd["sides"][[k]],
        "mg" -> {"ImP", X, Y}, "T1" -> t1, "own" -> False|>]]], {k, Length[sd["sides"]]}]], {i, 9}];
(* (A), (B0) *)
nodeH = Module[{bx0 = vBox[5, Infinity]}, cSub[bx0["devH"][[1]], bx0["devH"][[9]]]];
Do[Module[{a = pr[[1]], b = pr[[2]], X, sg},
   X = linSub[posLin[{a, 0}], posLin[{b, nAB[a, b]}]];
   sg = If[X["py"] != 0, Sign[X["py"]], If[nodeH[[2, 1]] > 0, 1, If[nodeH[[2, 2]] < 0, -1, Abort[]]]];
   addC[<|"key" -> {"A", {lab[[a]], lab[[b]]}, "m"}, "rel" -> "m", "cls" -> Which[pr === {1, 9}, "(A) node pair", MemberQ[{{5, 7}, {7, 8}, {5, 8}}, pr], "(A) A1 corners", True, "(A) bounded"],
     "sg" -> sg, "mg" -> {"Im", X}, "own" -> False|>];
   addC[<|"key" -> {"A", {lab[[a]], lab[[b]]}, "2pi-|m|"}, "rel" -> "mu", "cls" -> If[pr === {1, 9}, "(A) node pair 2pi side", "(A) 2pi side"], "sg" -> 1,
     "mg" -> {"Im", linSub[linConst2pi, linScal[sg, X]]}, "own" -> False|>];
   addC[<|"key" -> {"B0", {lab[[a]], lab[[b]]}}, "rel" -> "Re", "cls" -> Which[pr === {1, 9}, "(B0) C pair", MemberQ[{{5, 7}, {7, 8}, {5, 8}}, pr], "(B0) A1 corners", True, "(B0) levels"],
     "sg" -> If[vL[[a]] != vL[[b]], Sign[vL[[a]] - vL[[b]]], If[nodeH[[1, 1]] > 0, 1, Abort[]]], "mg" -> {"Re", linSub[posLin[{a, 0}], posLin[{b, 0}]]}, "own" -> False|>]], {pr, pairsAll}];
(* DIR and (S4) *)
Do[Module[{sd = strData[[i]], X, dir, rot},
   Do[Module[{a = sd["verts"][[e]], b = sd["verts"][[e + 1]]},
     addC[<|"key" -> {"DIR", sd["label"], e}, "rel" -> "Re", "cls" -> "DIR", "sg" -> cmpRe[reKey[b], reKey[a]], "mg" -> {"Re", linSub[posLin[b], posLin[a]]}, "own" -> False|>]], {e, Length[sd["verts"]] - 1}];
   X = linSub[posLin[sd["verts"][[2]]], posLin[sd["verts"][[1]]]]; dir = cmpRe[reKey[sd["verts"][[2]]], reKey[sd["verts"][[1]]]]; rot = Sign[X["py"]];
   If[rot == 0, Abort[]];
   addC[<|"key" -> {"S4", sd["label"], "dir", ""}, "rel" -> "Re", "cls" -> "(S4) dir", "sg" -> dir, "mg" -> {"Re", X}, "own" -> False|>];
   addC[<|"key" -> {"S4", sd["label"], "rot", ""}, "rel" -> "Im", "cls" -> "(S4) rot", "sg" -> rot, "mg" -> {"Im", X}, "own" -> False|>];
   addC[<|"key" -> {"S4", sd["label"], "vert", ""}, "rel" -> "V", "cls" -> "(S4) vert", "sg" -> 1, "mg" -> {"V", X, dir, rot}, "own" -> False|>]], {i, 9}];
Module[{a1 = strData[[1]]["verts"][[1]], a6 = strData[[9]]["verts"][[1]]},
  Do[addC[<|"key" -> {"S4", "1", "wedge", {"6", n}}, "rel" -> "RePA", "cls" -> "(S4) C-start partners", "sg" -> -1, "mg" -> {"Re", linSub[posLin[{9, n}], posLin[a1]]}, "own" -> False|>], {n, {-8, -7, -6}}];
  addC[<|"key" -> {"S4", "6", "wedge", {"1", 8}}, "rel" -> "RePA", "cls" -> "(S4) C-start partners", "sg" -> 1, "mg" -> {"Re", linSub[posLin[{1, 8}], posLin[a6]]}, "own" -> False|>];
  Do[addC[<|"key" -> {"S4", "6", "wedge", {"1", n}}, "rel" -> "ImPA", "cls" -> "(S4) C-start partners", "sg" -> 1, "mg" -> {"Im", linSub[posLin[{1, n}], posLin[a6]]}, "own" -> False|>], {n, {8, 9}}]];
info["   my conditions: ", Length[conds], " ", Tally[conds[[All, "cls"]]]];
chk["S5 my conditions are distinct (key, relation) pairs: 4897 B1 c/f/fa + 113 plateau foot relations + 221 turns + 72 (A) + 36 (B0) + 238 DIR + 27 (S4) + 6 C-start partner conditions = 5610",
  Length[conds] == 5610 && Length[Union[Map[{#["key"], #["rel"]} &, conds]]] == 5610];
chk["S5 my leading-order analysis: every crossing has C1 != 0, min |C1|/|L_B - L_A| = 23/660 (T[6] e1 at E5&E6); every turn has T1 != 0 with sign T1 = the canonical side, min |T1| = 1/5",
  Min[Abs[Select[conds, #["cls"] === "crossing" &][[All, "C1"]]]] == 23/660 && AllTrue[Select[conds, #["rel"] === "T" &], #["T1"] != 0 && Sign[#["T1"]] == #["sg"] &] &&
   Min[Abs[Select[conds, #["rel"] === "T" &][[All, "T1"]]]] == 1/5 &&
   SelectFirst[Select[conds, #["cls"] === "crossing" &], Abs[#["C1"]] == 23/660 &]["key"] === {"B1", "6", 1, {"6", 1}, {"2", 0}, {"4", 0}}];
(* comparison with c3-two: B1 c conditions against cSign, foot relations against expectedSign (relation fb/fa), others by key and relation name *)
cmpTwo[cd_] := Module[{rs = Lookup[twoByKey, Key[cd["key"]], {}]},
   If[rs === {}, Missing["no key"], Module[{r1 = rs[[1]]},
     Which[
      cd["key"][[1]] === "B1" && cd["rel"] === "c", r1["cSign"] === cd["sg"],
      cd["key"][[1]] === "B1", r1["relation"] === cd["rel"] && r1["expectedSign"] === cd["sg"],
      True, Module[{rr = SelectFirst[rs, #["relation"] === cd["rel"] &]}, If[MissingQ[rr], Missing["no relation"], rr["expectedSign"] === cd["sg"]]]]]]];
twoCmp = cmpTwo /@ conds;
info["   c3-two comparison: ", Tally[twoCmp]];
chk["S5 my expected signs = c3-two's on every condition c3-two has (B1: its certified constant c-sign cSign for my c relations, its expected sign for the foot relations; B2, (A), (B0), DIR, (S4) by key and relation)",
  Count[twoCmp, True] == Length[conds] - Count[twoCmp, _Missing] && FreeQ[twoCmp, False]];
info["   my conditions without a c3-two counterpart: ", Tally[Map[{#[[1]]["cls"], #[[2]]} &, Select[Transpose[{conds, twoCmp}], MissingQ[#[[2]]] &]]]];
oneRel[x_] := Switch[x["class"], "regular" | "same-level" | "plateau" | "last edge", "c", "far-behind" | "partner behind A", "fb", "far-beyond" | "partner beyond B", "fa", _, x["class"]];
oneIdx = GroupBy[Select[oneConds, MemberQ[{"B1", "S3"}, #["kind"]] &], {oneKeyOf[#], oneRel[#]} &];
oneB2 = Association[Map[{"B2", #["string"], #["bend"], keyOf[#["at"]]} -> #["expectedSign"] &, Select[oneConds, #["kind"] === "B2" &]]];
pairKey[pp_] := If[StringQ[pp[[1]]], pp, lab[[pp]]];
oneA = Association[Map[{"A", pairKey[#["pair"]], If[StringContainsQ[#["class"], "2pi"], "2pi-|m|", "m"]} -> #["expectedSign"] &, Select[oneConds, #["kind"] === "A" &]]];
oneB0 = Association[Map[{"B0", pairKey[#["pair"]]} -> #["expectedSign"] &, Select[oneConds, #["kind"] === "B0" &]]];
oneS4 = Association[Map[{#["string"], #["class"], If[#["obstacle"] === None, None, keyOf[#["obstacle"]]], #["margin"]} -> #["expectedSign"] &, Select[oneConds, #["kind"] === "S4" &]]];
cmpOne[cd_] := Switch[cd["key"][[1]],
   "B1", Module[{rs = Lookup[oneIdx, Key[{cd["key"], cd["rel"]}], {}]}, If[rs === {}, Missing["no key"], rs[[1]]["expectedSign"] === cd["sg"]]],
   "B2", If[KeyExistsQ[oneB2, cd["key"]], oneB2[cd["key"]] === cd["sg"], Missing["no key"]],
   "A", If[KeyExistsQ[oneA, cd["key"]], oneA[cd["key"]] === cd["sg"], Missing["no key"]],
   "B0", If[KeyExistsQ[oneB0, cd["key"]], oneB0[cd["key"]] === cd["sg"], Missing["no key"]],
   "S4", Module[{k = cd["key"], cl},
     cl = Switch[k[[3]], "dir", {k[[2]], "direction", None, "Re(B - A)"}, "rot", {k[[2]], "rotation", None, "Im(B - A)"},
       "vert", {k[[2]], "non-vertical", None, "|Re(B - A)| - |Im(B - A)| = Re((sR + i sI)(B - A))"},
       "wedge", {k[[2]], "C-start partner", k[[4]], If[cd["rel"] === "RePA", "Re(O - A)", "Im(O - A)"]}];
     If[KeyExistsQ[oneS4, cl], oneS4[cl] === cd["sg"], Missing["no key"]]],
   _, Missing["no key"]];
oneCmp = cmpOne /@ conds;
info["   c3-one comparison: ", Tally[oneCmp]];
chk["S5 my expected signs = c3-one's on every condition c3-one has (B1 and S3 by (string, edge, A, B, obstacle) and relation; B2 by bend; (A), (B0) by pair; (S4) by class)",
  FreeQ[oneCmp, False] && Count[oneCmp, True] == 5368];
info["   my conditions without a c3-one counterpart: ", Tally[Map[{#[[1]]["cls"], #[[2]]} &, Select[Transpose[{conds, oneCmp}], MissingQ[#[[2]]] &]]]];
chk["S5 every crossed label of every edge has, in the window, a lift below and a lift above the edge (signs of c switch exactly once, monotonically in n), so the crossing lift intervals are complete",
  Module[{cr = Select[conds, #["cls"] === "crossing" &], grp},
   grp = GroupBy[cr, {#["key"][[2]], #["key"][[3]], #["key"][[6, 1]]} &];
   AllTrue[Values[grp], Function[g, Module[{srt = SortBy[g, #["key"][[6, 2]] &], sgs}, sgs = srt[[All, "sg"]];
       Length[Split[sgs]] == 2 && Abs[Differences[srt[[All, "key", 6, 2]]]] === ConstantArray[1, Length[srt] - 1]]]]]];
info["   crossing lift intervals: ", Length[GroupBy[Select[conds, #["cls"] === "crossing" &], {#["key"][[2]], #["key"][[3]], #["key"][[6, 1]]} &]]];

(* ================================================================================================ *)
section["S6  THE CERTIFICATION on my cover of [5, infinity)"];
pieces = Join[Table[{5 + (k - 1)/8, 5 + k/8}, {k, 8}], Table[{6 + (k - 1)/4, 6 + k/4}, {k, 8}], Table[{8 + (k - 1)/2, 8 + k/2}, {k, 8}], Table[{11 + k, 12 + k}, {k, 4}]];
tailT = 16;
tilesQ[pc_, a_, b_] := pc[[1, 1]] == a && pc[[-1, 2]] == b && AllTrue[Range[Length[pc] - 1], pc[[#, 2]] == pc[[# + 1, 1]] &] && AllTrue[pc, #[[1]] < #[[2]] &];
chk["S6 the cover: 28 pieces tile [5, 16] exactly ([5, 6] by 1/8, [6, 8] by 1/4, [8, 12] by 1/2, [12, 16] by 1), and the tail box is all t >= 16",
  Length[pieces] == 28 && tilesQ[pieces, 5, tailT]];
tb0 = AbsoluteTime[];
boxes = Append[Map[vBox[#[[1]], #[[2]]] &, pieces], vBox[tailT, Infinity]];
info["   29 boxes built in ", Round[AbsoluteTime[] - tb0, 0.1], " s"];
(* the selection: the tightest classes, a random sample of the others, and (selection "all") the rest *)
tightQ[cd_] := Or[MemberQ[{"(A) node pair", "(A) node pair 2pi side", "(B0) C pair", "plateau c", "plateau foot (behind A)", "plateau foot (beyond B)",
     "(A) A1 corners", "(B0) A1 corners", "(S4) dir", "(S4) rot", "(S4) vert", "(S4) C-start partners", "turn (p1 pass)"}, cd["cls"]],
   cd["cls"] === "(A) 2pi side" && MemberQ[{{"3'", "4'"}, {"4'", "5"}, {"3'", "5"}}, cd["key"][[2]]],
   cd["key"][[1]] === "B1" && cd["key"][[2 ;; 3]] === {"6", 1} && cd["cls"] === "crossing", TrueQ[cd["own"]]];
tightIdx = Select[Range[Length[conds]], tightQ[conds[[#]]] &];
otherIdx = Complement[Range[Length[conds]], tightIdx];
SeedRandom[16102026];
sampleIdx = Sort[RandomSample[otherIdx, 300]];
selIdx = If[selMode === "all", Range[Length[conds]], Union[tightIdx, sampleIdx]];
info["   tightest classes: ", Length[tightIdx], " conditions ", Tally[conds[[tightIdx, "cls"]]]];
info["   random sample (seed 16102026): ", Length[sampleIdx], " of the other ", Length[otherIdx], " ", Tally[conds[[sampleIdx, "cls"]]]];
info["   selected for certification: ", Length[selIdx]];
tb0 = AbsoluteTime[];
lbTab = Table[Map[lowerBound[conds[[i]]["mg"], conds[[i]]["sg"], #] &, boxes], {i, selIdx}];
certTime = AbsoluteTime[] - tb0;
info["   certification: ", Length[selIdx], " conditions x 29 boxes in ", Round[certTime, 0.1], " s"];
okSel = Map[AllTrue[#, # > 0 &] &, lbTab];
lbOf = AssociationThread[selIdx -> lbTab];
chk["S6 the TIGHTEST CLASSES: every condition certified on every piece of [5, 16] and on the tail box t >= 16 (" <> ToString[Length[tightIdx]] <> " conditions)",
  AllTrue[tightIdx, AllTrue[lbOf[#], # > 0 &] &]];
chk["S6 the RANDOM SAMPLE of 300 other conditions: every one certified on every piece and on the tail", AllTrue[sampleIdx, AllTrue[lbOf[#], # > 0 &] &]];
If[selMode === "all", chk["S6 ALL " <> ToString[Length[conds]] <> " conditions of my enumeration certified on every piece and on the tail", AllTrue[okSel, TrueQ]]];
badSel = Pick[selIdx, okSel, False];
If[badSel =!= {}, info["   NOT certified: ", Take[Map[{conds[[#]]["key"], conds[[#]]["rel"], nf /@ Select[lbOf[#], # <= 0 &]} &, badSel], UpTo[30]]]];
(* class minima: min over the cover (pieces + tail), on [5, 6], and on the tail *)
clsMin[cl_] := Module[{ix = Select[selIdx, conds[[#]]["cls"] === cl &]}, If[ix === {}, {}, {Length[ix], Min[lbOf[#] & /@ ix], Min[lbOf[#][[1 ;; 8]] & /@ ix], Min[lbOf[#][[-1]] & /@ ix],
     conds[[First[MinimalBy[ix, Min[lbOf[#]] &]]]]["key"]}]];
classList = Union[conds[[selIdx, "cls"]]];
Print["  class: number, certified min of sg M/(t^p s^m) over t >= 5 / on [5, 6] / on t >= 16, binding key"];
Do[Module[{cm = clsMin[cl]}, Print["    ", StringPadRight[cl, 26], StringPadLeft[ToString[cm[[1]]], 5], "   ", nf[cm[[2]]], " / ", nf[cm[[3]]], " / ", nf[cm[[4]]], "   ", cm[[5]]]], {cl, classList}];
named = {{"(A) (4', 5) m", {"A", {"4'", "5"}, "m"}, "m"}, {"(A) (3', 4') m", {"A", {"3'", "4'"}, "m"}, "m"}, {"(A) (3', 5) m", {"A", {"3'", "5"}, "m"}, "m"},
   {"(A) node pair m/s", {"A", {"1", "6"}, "m"}, "m"}, {"(B0) C pair Re/s", {"B0", {"1", "6"}}, "Re"}, {"(S4) T[4'] rot", {"S4", "4'", "rot", ""}, "Im"},
   {"T[6] e1 / (4,0) c/t", {"B1", "6", 1, {"6", 1}, {"2", 0}, {"4", 0}}, "c"}, {"T[6] start partner (1,8) c/(t s)", {"B1", "6", 1, {"6", 1}, {"2", 0}, {"1", 8}}, "c"}};
Do[Module[{ix = SelectFirst[Range[Length[conds]], conds[[#]]["key"] === nm[[2]] && conds[[#]]["rel"] === nm[[3]] &]},
   If[MemberQ[selIdx, ix], info["   ", StringPadRight[nm[[1]], 34], " min ", nf[Min[lbOf[ix]], 7], " (on [5, 41/8]: ", nf[lbOf[ix][[1]], 7], ", tail: ", nf[lbOf[ix][[-1]], 7], ")",
      "   c3-two's certifiedMinMargin of the same key: ", Module[{rr = Lookup[twoByKey, Key[nm[[2]]], {}]}, If[rr === {}, "-", N[rr[[1]]["certifiedMinMargin"], 7]]]]]], {nm, named}];
(* the (S4) ratio |Re|/|Im| of the first edge of T[2]: certified > 7; a ratio 10 is refused (control) *)
x2 = linSub[posLin[strData[[2]]["verts"][[2]]], posLin[strData[[2]]["verts"][[1]]]];
ratioLB[k_] := Min[Map[lowerBound[{"V", x2, -1, k Sign[x2["py"]]}, 1, #] &, boxes]];
chk["S6 (S4) T[2] (inward start): |Re(B - A)| > 7 |Im(B - A)| for every t >= 5 (so | |theta| - pi/2 | > arctan 7 > 1.42 > pi/4)", ratioLB[7] > 0];

(* ================================================================================================ *)
section["S6b  the combinatorial type derived from MY certified signs, against the bookkeeping's skeletons (b1-geom.m, b2-geom.m)"];
If[selMode === "all" && AllTrue[okSel, TrueQ],
 Module[{b1g = Global`pkgGet[b1File], b2g = Global`pkgGet[b2File], dirOf, rotOf, crossBy, cBy, idxOfLab, lineOrd, derive, myT, cmpB1, cmpB2, vtx},
  idxOfLab = AssociationThread[lab -> Range[9]];
  dirOf = Association[Map[{#["key"][[2]], #["key"][[3]]} -> #["sg"] &, Select[conds, #["key"][[1]] === "DIR" &]]];
  rotOf = Association[Map[#["key"][[2]] -> #["sg"] &, Select[conds, #["cls"] === "(S4) rot" &]]];
  crossBy = GroupBy[Select[conds, #["cls"] === "crossing" &], {#["key"][[2]], #["key"][[3]]} &];
  cBy = GroupBy[Select[conds, #["key"][[1]] === "B1" && #["rel"] === "c" &], {#["key"][[2]], #["key"][[3]], #["key"][[6, 1]]} &];
  lineOrd[j_] := Which[j === 9, 0, j === 1, 1, True, vL[[j]]];   (* (B0), certified: Re ell_6 < Re ell_1 < every other level *)
  derive[i_] := Module[{sd = strData[[i]], lb, nv, edges, verts, start, v1},
    lb = sd["label"]; nv = Length[sd["verts"]]; v1 = sd["verts"][[1]];
    edges = Table[Module[{d = dirOf[{lb, e}], byJ, lst, clev, a = sd["verts"][[e]], b = sd["verts"][[e + 1]], oa, ob},
       byJ = GroupBy[Lookup[crossBy, Key[{lb, e}], {}], idxOfLab[#["key"][[6, 1]]] &];
       lst = Map[Function[j, Module[{nb = Max[Select[byJ[j], #["sg"] d == -1 &][[All, "key", 6, 2]]]},
           {j, cornerExp[[j]], nb + Nlift[[j]] + If[MemberQ[{"A1", "A3"}, bnd[[j]]["model"]], 1, 0], nb}]], Keys[byJ]];
       lst = SortBy[lst, d vL[[#[[1]]]] &];
       oa = If[a[[1]] === "far", 211, lineOrd[a[[1]]]]; ob = If[b[[1]] === "far", 211, lineOrd[b[[1]]]];
       clev = Map[Function[c, {c, Max[Select[cBy[{lb, e, lab[[c]]}], #["sg"] d == -1 &][[All, "key", 6, 2]]]}],
         Select[{1, 9}, Min[oa, ob] < lineOrd[#] < Max[oa, ob] &]];
       {d, lst, clev}], {e, nv - 1}];
    verts = Table[Module[{id = sd["verts"][[k + 1]], j, dI, dO}, j = id[[1]]; dI = dirOf[{lb, k}]; dO = dirOf[{lb, k + 1}];
       <|"id" -> id, "j" -> j, "corner" -> cornerExp[[j]], "k" -> id[[2]] + Nlift[[j]], "side" -> sd["sides"][[k]], "dIn" -> dI, "dOut" -> dO,
        "type" -> Which[MemberQ[{1, 9}, j], "Cturn", dI != dO, "Uturn", True, "pass"], "hairpin" -> hairQ[sd, k]|>], {k, nv - 2}];
    start = <|"id" -> v1, "j" -> v1[[1]], "corner" -> cornerExp[[v1[[1]]]], "k" -> v1[[2]] + Nlift[[v1[[1]]]], "dir" -> If[dirOf[{lb, 1}] == 1, "out", "in"], "rotSign" -> rotOf[lb]|>;
    <|"start" -> start, "edges" -> edges, "verts" -> verts|>];
  myT = AssociationMap[derive[First[Flatten[Position[strData[[All, "label"]], #]]]] &, lab];
  vtx[x_] := Lookup[x, {"id", "j", "corner", "k", "side", "dIn", "dOut", "type", "hairpin"}];
  cmpB1 = AllTrue[lab, Function[lb, Module[{m = myT[lb], g = b1g["skeleton"][lb]},
      Lookup[g["start"], {"id", "j", "corner", "k", "dir"}] === Lookup[m["start"], {"id", "j", "corner", "k", "dir"}] &&
       g["start"]["rot"] === If[m["start"]["dir"] === "out", "none", If[m["start"]["rotSign"] == -1, "clockwise", "counterclockwise"]] &&
       g["edges"] === m["edges"][[All, {1, 2}]] && (vtx /@ g["verts"]) === (vtx /@ m["verts"]) && g["ids"] === strData[[First[Flatten[Position[strData[[All, "label"]], lb]]]]]["verts"][[1 ;; -2]]]]];
  chk["S6b the type derived from my certified signs (vertex lifts k = n + N, edge directions from (B0)/DIR, the 582 crossing lift intervals {j, corner, gap, nBelow} in the order met, vertex types and hairpins, start data) = LR8/b1's b1-geom.m skeleton (sha256 0c0481a1...) field by field, all nine strings",
   cmpB1];
  cmpB2 = AllTrue[lab, Function[lb, Module[{m = myT[lb], g = b2g["skeleton"][lb]},
      Lookup[g["start"], {"id", "j", "corner", "k", "dir"}] === Lookup[m["start"], {"id", "j", "corner", "k", "dir"}] &&
       g["start"]["rot"] === If[m["start"]["rotSign"] == 1, "counterclockwise", "clockwise"] &&
       g["edges"] === m["edges"] && (vtx /@ g["verts"]) === (vtx /@ m["verts"])]]];
  chk["S6b the same derived type = LR8/b2's b2-geom.m skeleton (sha256 3b232e18...) including its C-level crossing lists (only T[6] e1: the C+ line between (1,7) and (1,8)) and its start rotations",
   cmpB2];
  info["   totals: crossing intervals ", Total[Length[#[[2]]] & /@ Flatten[Values[myT][[All, "edges"]], 1]], ", vertex types ", Tally[Flatten[Values[myT][[All, "verts"]], 1][[All, "type"]]],
   ", hairpins ", Count[Flatten[Values[myT][[All, "verts"]], 1][[All, "hairpin"]], True], ", C-level lists ", Select[Flatten[Values[myT][[All, "edges"]], 1][[All, 3]], # =!= {} &]];
  chk["S6b totals: 582 crossing lift intervals; 229 vertices = 56 C-turns + 54 U-turns + 119 passes; 8 hairpins; 874 = 9 + 582 + 2 x 54 + 119 + 56 events",
   Total[Length[#[[2]]] & /@ Flatten[Values[myT][[All, "edges"]], 1]] == 582 &&
    Sort[Tally[Flatten[Values[myT][[All, "verts"]], 1][[All, "type"]]]] === Sort[{{"Cturn", 56}, {"Uturn", 54}, {"pass", 119}}] &&
    Count[Flatten[Values[myT][[All, "verts"]], 1][[All, "hairpin"]], True] == 8 && 9 + 582 + 2 54 + 119 + 56 == 874];
  ctl["K12 the type comparison detects one changed nBelow (T[1] e1, E2&E1: -8 -> -7) in my derived type",
   Module[{me = myT["1"]["edges"], g = b1g["skeleton"]["1"], base},
     base = (g["edges"] === me[[All, {1, 2}]]); me[[1, 2, 1, 4]] = me[[1, 2, 1, 4]] + 1; me[[1, 2, 1, 3]] = me[[1, 2, 1, 3]] + 1;
     base && g["edges"] =!= me[[All, {1, 2}]]]];
  myTypeOut = myT]];

(* ================================================================================================ *)
section["S7  numerical sanity (NOT proof): my lower bounds against the admissible model theta = 0"];
psiN[j_, tt_] := psiN[j, tt] = N[If[vCsign[[j]] != 0, 2 Log[1 + vCsign[[j]] Exp[I Pi/20 - tt/2]], 0] + Log[1 + (bnd[[j]]["cAlongPathS"] /. symS -> Exp[-tt/2])], 50];
(* the model value of a margin from the condition record (an independent code path: direct complex arithmetic, theta = 0) *)
linVal[x_, tt_] := N[x["x1"] tt + x["lv"] . Log[{2, 3, 5}] + I Pi x["py"], 50] + Sum[x["dr"][[j]] Re[psiN[j, tt]] + I x["di"][[j]] Im[psiN[j, tt]], {j, 9}];
mgVal[{"Re", x_}, tt_] := Re[linVal[x, tt]]; mgVal[{"Im", x_}, tt_] := Im[linVal[x, tt]];
mgVal[{"ImP", x_, y_}, tt_] := Im[linVal[x, tt] Conjugate[linVal[y, tt]]]; mgVal[{"ReP", x_, y_}, tt_] := Re[linVal[x, tt] Conjugate[linVal[y, tt]]];
mgVal[{"V", x_, a_, b_}, tt_] := a Re[linVal[x, tt]] - b Im[linVal[x, tt]];
pmOf[i_] := pmOf[i] = coefs[conds[[i]]["mg"], boxes[[1]]][[{4, 5}]];
normOf[i_, tt_] := Module[{pm = pmOf[i]}, conds[[i]]["sg"] mgVal[conds[[i]]["mg"], tt]/(tt^pm[[1]] Exp[-tt/2]^pm[[2]])];
sanT = {5, 81/16, 11/2, 63/10, 9, 14, 20, 40};
boxOfT[tt_] := If[tt >= tailT, 29, First[Select[Range[28], pieces[[#, 1]] <= tt <= pieces[[#, 2]] &]]];
$MaxExtraPrecision = 500;
viol = 0; ncmp = 0; minGap = Infinity;
Do[Module[{bi = boxOfT[tt]}, Do[Module[{v = normOf[i, tt]}, ncmp++; If[v < lbOf[i][[bi]] - 10^-30, viol++]; minGap = Min[minGap, v - lbOf[i][[bi]]]], {i, selIdx}]], {tt, sanT}];
chk["S7 (NUM) at t = 5, 81/16, 11/2, 63/10, 9, 14, 20, 40 the model theta = 0 (an admissible position set) has every selected normalised margin >= my certified lower bound on the containing box",
  viol == 0];
info["   comparisons ", ncmp, ", violations ", viol, ", smallest gap model - bound ", ScientificForm[minGap, 3]];

(* ================================================================================================ *)
section["S8  controls (each must be refused)"];
firstBox = boxes[[1]]; tailBox = boxes[[-1]];
degIdx = Select[Range[Length[conds]], MemberQ[{"(A) node pair", "(B0) C pair", "plateau c", "plateau foot (behind A)", "plateau foot (beyond B)"}, conds[[#]]["cls"]] ||
     (conds[[#]]["cls"] === "(S4) C-start partners" && conds[[#]]["key"][[4]] =!= {"1", 9}) &];
info["   degenerate conditions (leading form 0; weight s): ", Length[degIdx]];
ctl["K1 every expected sign flipped: no selected condition certified on [5, 41/8] or on the tail",
  NoneTrue[selIdx, lowerBound[conds[[#]]["mg"], -conds[[#]]["sg"], firstBox] > 0 || lowerBound[conds[[#]]["mg"], -conds[[#]]["sg"], tailBox] > 0 &]];
bxPsi0 = vBox[5, 41/8, <|"psiOff" -> True|>];
ctl["K2 psi omitted (theta only): every one of the " <> ToString[Length[degIdx]] <> " degenerate conditions refused on [5, 41/8]",
  NoneTrue[degIdx, lowerBound[conds[[#]]["mg"], conds[[#]]["sg"], bxPsi0] > 0 &]];
bxConj = vBox[5, 41/8, <|"conjR" -> True|>];
plC = Select[Range[Length[conds]], conds[[#]]["cls"] === "plateau c" &];
ndI = SelectFirst[Range[Length[conds]], conds[[#]]["cls"] === "(A) node pair" &]; cpI = SelectFirst[Range[Length[conds]], conds[[#]]["cls"] === "(B0) C pair" &];
ctl["K3 the conjugate branch arg r = -pi/20: the node pair (A) and all 114 plateau c-sides refused on [5, 41/8] (specificity: the C pair (B0) is still certified)",
  lowerBound[conds[[ndI]]["mg"], conds[[ndI]]["sg"], bxConj] <= 0 && NoneTrue[plC, lowerBound[conds[[#]]["mg"], conds[[#]]["sg"], bxConj] > 0 &] &&
   lowerBound[conds[[cpI]]["mg"], conds[[cpI]]["sg"], bxConj] > 0];
bxE = vBox[5, 41/8, <|"Efac" -> 1000|>];
a45 = SelectFirst[Range[Length[conds]], conds[[#]]["key"] === {"A", {"4'", "5"}, "m"} &];
ctl["K5 every E_b x 1000: the pair (4', 5) refused on [5, 41/8] (the enclosure errors are really used)", lowerBound[conds[[a45]]["mg"], conds[[a45]]["sg"], bxE] <= 0];
(* K4: N_4 + 1 for label 4 = E5&E6 (tracker 6): positions rebuilt, my expected signs frozen *)
vYsave = vY; vY = ReplacePart[vY, 6 -> vY[[6]] + 2];
k4 = Module[{cr = Select[Range[Length[conds]], conds[[#]]["cls"] === "crossing" && conds[[#]]["key"][[6, 1]] === "4" &], mgN},
   Count[cr, i_ /; Module[{p = pairs[[First[Flatten[Position[myB1Keys, conds[[i]]["key"]]]]]]},
       lowerBound[{"ImP", linSub[posLin[p["O"]], posLin[p["A"]]], linSub[posLin[p["B"]], posLin[p["A"]]]}, conds[[i]]["sg"], firstBox] <= 0]]];
k4tight = Module[{p = pairs[[First[Flatten[Position[myB1Keys, {"B1", "6", 1, {"6", 1}, {"2", 0}, {"4", 0}}]]]]], ci},
   ci = SelectFirst[Range[Length[conds]], conds[[#]]["key"] === {"B1", "6", 1, {"6", 1}, {"2", 0}, {"4", 0}} &];
   lowerBound[{"ImP", linSub[posLin[p["O"]], posLin[p["A"]]], linSub[posLin[p["B"]], posLin[p["A"]]]}, conds[[ci]]["sg"], firstBox] <= 0];
vY = vYsave;
ctl["K4 N_4 + 1 (E5&E6; signs frozen): E5&E6 crossing conditions refused on [5, 41/8] (" <> ToString[k4] <> " of 117 lift-interval ends), the tightest one T[6] e1 / (4,0) among them", k4 >= 100 && k4tight];
(* K6: the far end at log(1/50) *)
farSave = DownValues[posLin];
posLin[{"far", k0_Integer}] := <|"x1" -> vL[[2]], "lv" -> vLv[[2]] - {1, 0, 2}, "py" -> k0, "dr" -> unitV[2], "di" -> ConstantArray[0, 9]|>;
k6 = Count[Select[Range[Length[conds]], conds[[#]]["key"][[1]] === "B1" && conds[[#]]["key"][[5, 1]] === "far" && conds[[#]]["cls"] === "same-level" &],
   i_ /; Module[{p = pairs[[First[Flatten[Position[myB1Keys, conds[[i]]["key"]]]]]]},
     lowerBound[{"ImP", linSub[posLin[p["O"]], posLin[p["A"]]], linSub[posLin[p["B"]], posLin[p["A"]]]}, conds[[i]]["sg"], firstBox] <= 0]];
DownValues[posLin] = farSave;
ctl["K6 the far end at log(1/50) + Re ell_2 + i pi k0 (signs frozen): the same-level pairs on the last edges refused (" <> ToString[k6] <> ")", k6 >= 30];
ctl["K7 the tiling test detects a removed piece ([6, 25/4] dropped)", ! tilesQ[DeleteCases[pieces, {6, 25/4}], 5, tailT]];
ctl["K8 a window of half-width 0: the exclusion inequality fails (exact minimum distance pi/60 < 2 sup|Im d|)", ! (minOut[0] vPi[[1]] > 2 imSup) && minOut[0] == 1/60];
ctl["K9 (S4) T[2]: |Re(B - A)| > 10 |Im(B - A)| is refused (the true ratio at t = 5 is about 7.25)", ratioLB[10] <= 0];
k10a = Table[Module[{nl = ReplacePart[Nlift, b -> Nlift[[b]] + d]}, ! linkTest[fx14["startBalls"], 5, nl]["lift"][[b]]], {b, 9}, {d, {-1, 1}}];
ctl["K10a the link: N_b + 1 and N_b - 1 for each label are refused by (lift) (18 of 18)", AllTrue[Flatten[k10a], TrueQ]];
k10b = Table[Module[{bl = fx14["startBalls"]}, bl[[{pr[[1]], pr[[2]]}]] = bl[[{pr[[2]], pr[[1]]}]];
    Module[{lt = linkTest[bl, 5, Nlift]}, ! (lt["others"][[pr[[1]]]] && lt["others"][[pr[[2]]]] && lt["lift"][[pr[[1]]]] && lt["lift"][[pr[[2]]]])]], {pr, pairsAll}];
ctl["K10b the link: all 36 exchanges of two tracker balls are refused ((others) or (lift)), the C pair and the A1 corners among them", AllTrue[k10b, TrueQ]];
bxT2 = vBox[2, Infinity];
k11 = Count[plC, i_ /; lowerBound[conds[[i]]["mg"], conds[[i]]["sg"], bxT2] <= 0];
k11e67 = AllTrue[Select[plC, MemberQ[{conds[[#]]["key"][[4, 1]], conds[[#]]["key"][[5, 1]]}, "3"] &], lowerBound[conds[[#]]["mg"], conds[[#]]["sg"], bxT2] <= 0 &];
ctl["K11 the tail argument depends on its lower end: a tail box of all t >= 2 refuses the plateau c-sides at the E6&E7 legs (their large-t form vanishes at t* = 2.116; " <> ToString[k11] <> " of 114 refused)",
  k11 >= 1 && k11e67];

(* ================================================================================================ *)
section["S9  data file"];
outFile = FileNameJoin[{here, "data", "vr8-b.m"}];
outD = <|"note" -> "agent v-rev3 (E8 lr8c23, C4), vr8-b.wls: the third certification of C3 with my own code (vr8-lib.wl): for every selected condition the certified lower bounds of sg M/(t^p s^m) on the 28 pieces of [5, 16] and on the tail box t >= 16 (lb, in the order of 'pieces' then the tail), rounded down to 1e-9; positive = certified.  Hypotheses: C1's enclosures (6afcd0bb) and N = (0, 8, 7, 7, 7, 8, 7, 7, 7).",
   "selection" -> selMode, "pieces" -> pieces, "tail" -> tailT, "N" -> Nlift, "y" -> vY, "dSup" -> nf /@ dSup, "minOut" -> mo,
   "tightIdxKeys" -> Map[{conds[[#]]["key"], conds[[#]]["rel"]} &, tightIdx], "sampleKeys" -> Map[{conds[[#]]["key"], conds[[#]]["rel"]} &, sampleIdx],
   "results" -> Map[<|"key" -> conds[[#]]["key"], "rel" -> conds[[#]]["rel"], "cls" -> conds[[#]]["cls"], "sg" -> conds[[#]]["sg"], "lb" -> (Floor[10^9 #]/10^9 & /@ lbOf[#]),
        "certified" -> AllTrue[lbOf[#], # > 0 &]|> &, selIdx],
   "inputs" -> Association[Map[#[[1]] -> #[[3]] &, pins]], "scripts" -> <|"vr8-b.wls" -> sha[FileNameJoin[{here, "vr8-b.wls"}]], "vr8-lib.wl" -> sha[FileNameJoin[{here, "vr8-lib.wl"}]]|>|>;
Global`pkgPut[outD, outFile];
chk["S9 data/vr8-b.m written and read back identical", Global`pkgGet[outFile] === outD];
info["   sha256 ", sha[outFile]];

Print["\n=== SUMMARY  checks ", nPass, " passed, ", nFail, " failed;  controls refused ", nCtlOk, " of ", nCtl, ";  ", Round[AbsoluteTime[] - t00, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/10.^6], " MB"];
If[nFail == 0 && nCtlOk == nCtl, Print["ALL CHECKS PASSED"]; Exit[0], Print["failed: ", failNames]; Print["SOME CHECKS FAILED"]; Exit[1]];
