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
(* d12-c.wls -- E8 large radius (stage 3), stage D part 1 (lr8d4, agent d12), 16-17 Oct 2026.
   ASSEMBLY of data/d12.m (the data of D1 and D2 that the later stages need), with consistency and binding checks:
   C0  THE FROZEN SCRIPTS AND THE RUNS OF RECORD.  logs/FROZEN-SHA256.txt lists d12-a.wls, d12-b.wls, d12-c.wls with their sha256; the three
       files equal it (d12-c.wls is this script); the runs of record logs/d12-a-3.log and logs/d12-b-3.log print the frozen sha256 of their
       script; data/d12-a.m is the file the run of record wrote (the sha256 its log prints).  Controls: the earlier attempt's passing log
       logs/d12-a-2.log prints no script sha256 and is not accepted as a run of record; a frozen hash with its first hex digit altered is rejected.
   C1  the runs of record report ALL CHECKS PASSED, 0 failed, no FAIL line, no kernel message, no limit hit, and the counts recorded here; the
       development log logs/d12-b-1.log (3 failed checks) is rejected (control).
   C2  the leading terms of data/d12-a.m equal leadingTermPath of lr8/p3 e8-JZ-leading.m, column by column (exact); x_3 and the path data.
   C3  read back: R(q) M(h) = A^{-1}_pred(h) in all 81 entries (exact), det R = -4 q^210, R . R^{-1} = 1.
   C4  the pole structure in h at sample points (EXACT evaluation): M and A^{-1}_pred are finite at h = -1/5, -2/5, -1/7 (in Omega) and have
       poles (ComplexInfinity entries) at h = -1/4 and -1/3 (in P_J); NUMERICAL SANITY (not a proof): finite values at h = -1/50 - i, -3/10 + i/5.
   C5  THE CERTIFIED AND CITED INPUTS OF D1 AND D2, BOUND BY SHA256 (read only; text files as text, the two data files by Get after the hash):
       the certified tracker run F (VERDICT line 1, the anchor); C1's file of record (t0 = 5, nine simple roots, UNCONDITIONAL given I1-I4);
       C3's assembly (status) and report (the classes for every t >= 3/2); the PL notes (lem:E8Icover, PL(b), lem:E8Icont, prop:E8Idecomp) and
       their review (RIGOROUS); O2's notes (lem:E8Inorm); LR8/p1 (Lemma P1 (d)); LR8/p3 (P_J); lr8c1/c1-pre (the degree bound of D); the two
       certified coefficient files of F (exact 6d98e6c6, balls 28904148: the identification D_cert = D, with the INPUT H-C3).
       Controls: the VERDICT test with (0, 7] fails; a pin with one hex digit altered is rejected; the C1 statement test with "double" fails.
   Reads: data/d12-a.m, logs/{FROZEN-SHA256.txt, d12-a-3.log, d12-b-3.log, d12-a-2.log, d12-b-1.log} (this folder); the P files of C2 and C5.
   HISTORY.  The earlier version (r1/d12-c.wls 7df8db52, run logs/d12-c-2.log, 16 Oct) read logs/d12-a-1.log and logs/d12-b-2.log, which print no
   script hash; this version adds C0 and C5 and reads the runs of record d12-a-3, d12-b-3.  C1-C4 are unchanged.  Run 3 (logs/d12-c-3.log, 17 Oct,
   ALL CHECKS PASSED, frozen 6599fffd) stated in data/d12.m that D1 does not use H-C3; that is true of D1's general statement only: its thimble
   part uses the certified simple roots on (0, 6], which are the roots of D through D_cert = D (the coefficient certificate with the INPUT H-C3).
   Run 4 (the run of record) corrects the statements and binds the two coefficient files in C5; no check was changed or removed.
   PASS/FAIL; controls must be detected; exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allZero[lst_] := AllTrue[Flatten[{lst}], # === 0 &];
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
PJ = Global`pkgVProj;
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Print["d12-c.wls   ", DateString[], "   folder ", myDir];
Print["  script sha256 ", sha[First[$ScriptCommandLine]], "  (", First[$ScriptCommandLine], ")"];
lg[n_] := FileNameJoin[{myDir, "logs", n}];
fA = FileNameJoin[{myDir, "data", "d12-a.m"}]; fFrozen = lg["FROZEN-SHA256.txt"];
fLA = lg["d12-a-3.log"]; fLB = lg["d12-b-3.log"]; fLA2 = lg["d12-a-2.log"]; fLB1 = lg["d12-b-1.log"];
fJZ = PJ <> "/work/route2e8/lr8/p3/e8-JZ-leading.m";
Do[Print["  input ", f, "  sha256 ", sha[f]], {f, {fA, fFrozen, fLA, fLB, fLA2, fLB1, fJZ}}];
okJZ = chk["e8-JZ-leading.m has the pinned sha256 3f1f791a...", sha[fJZ] === "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"];
If[! okJZ, Print["SOME CHECKS FAILED"]; Exit[1]];

section["C0  the frozen scripts and the runs of record"];
scrNames = {"d12-a.wls", "d12-b.wls", "d12-c.wls"};
frozenLines = Select[StringTrim /@ StringSplit[Global`pkgImport[fFrozen, "Text"], "\n"], StringMatchQ[#, RegularExpression["[0-9a-f]{64}  d12-[abc]\\.wls"]] &];
frozen = Association[Map[(#[[2]] -> #[[1]]) &, StringSplit[#, "  "] & /@ frozenLines]];
chk["logs/FROZEN-SHA256.txt lists exactly d12-a.wls, d12-b.wls, d12-c.wls, each with a 64-hex sha256", Length[frozenLines] == 3 && Sort[Keys[frozen]] === scrNames];
curH = AssociationThread[scrNames, sha[FileNameJoin[{myDir, #}]] & /@ scrNames];
Do[Print["  ", s, "  frozen ", Lookup[frozen, s, "-"], "  now ", curH[s]], {s, scrNames}];
chk["the three scripts are the frozen ones (sha256 of the files now = FROZEN-SHA256.txt; d12-c.wls is this script)", AllTrue[scrNames, curH[#] === Lookup[frozen, #] &]];
logScriptHash[f_] := StringCases[Global`pkgImport[f, "Text"], "  script sha256 " ~~ h : Repeated[HexadecimalCharacter, {64}] :> h];
hA = logScriptHash[fLA]; hB = logScriptHash[fLB];
chk["the run of record logs/d12-a-3.log prints the frozen sha256 of d12-a.wls (once)", hA === {Lookup[frozen, "d12-a.wls"]}];
chk["the run of record logs/d12-b-3.log prints the frozen sha256 of d12-b.wls (once)", hB === {Lookup[frozen, "d12-b.wls"]}];
ctrl["the earlier attempt's passing log logs/d12-a-2.log prints no script sha256: it is not accepted as a run of record of the frozen d12-a.wls",
  logScriptHash[fLA2] =!= {Lookup[frozen, "d12-a.wls"]}];
Module[{hx = Lookup[frozen, "d12-a.wls"], alt},
  alt = If[StringTake[hx, 1] === "0", "1", "0"] <> StringDrop[hx, 1];
  ctrl["a frozen hash with its first hex digit altered is rejected by the comparison of C0", hA =!= {alt}]];
writtenA = StringCases[Global`pkgImport[fLA, "Text"], "d12-a.m  sha256 " ~~ h : Repeated[HexadecimalCharacter, {64}] :> h];
chk["data/d12-a.m is the file the run of record wrote (the sha256 printed in logs/d12-a-3.log)", writtenA === {sha[fA]}];
da = Global`pkgGet[fA];

section["C1  the runs of record"];
logOK[f_] := Module[{tx = Global`pkgImport[f, "Text"]},
   StringContainsQ[tx, "ALL CHECKS PASSED"] && ! StringContainsQ[tx, "SOME CHECKS FAILED"] && StringContainsQ[tx, " 0 failed;"] && ! StringContainsQ[tx, "\nFAIL "] &&
    ! StringContainsQ[tx, "::"] && ! StringContainsQ[tx, "HARD TIME LIMIT"] && ! StringContainsQ[tx, "MEMORY LIMIT"]];
counts[f_] := StringCases[Global`pkgImport[f, "Text"], "checks: " ~~ a : DigitCharacter .. ~~ " passed, " ~~ b : DigitCharacter .. ~~ " failed;  controls: " ~~
     c : DigitCharacter .. ~~ " of " ~~ d : DigitCharacter .. :> ToExpression /@ {a, b, c, d}];
chk["logs/d12-a-3.log: ALL CHECKS PASSED, 0 failed, no FAIL line, no kernel message, no time or memory limit", logOK[fLA]];
chk["logs/d12-b-3.log: ALL CHECKS PASSED, 0 failed, no FAIL line, no kernel message, no time or memory limit", logOK[fLB]];
ctrl["the development log logs/d12-b-1.log (three failed checks, Part::pkspec1 messages) is not accepted", ! logOK[fLB1]];
countsA = counts[fLA]; countsB = counts[fLB];
Print["  d12-a: ", countsA, ";  d12-b: ", countsB];
chk["the counts: d12-a 84 passed incl. 23/23 controls, d12-b 45 passed incl. 9/9 controls; d12-a's equal those stored in data/d12-a.m",
  countsA === {{84, 0, 23, 23}} && countsB === {{45, 0, 9, 9}} && countsA === {da["checks"]}];
chk["logs/d12-b-3.log ran the two seeds 8101, 20261016 and reached the order-4 identity at both points",
  Module[{tx = Global`pkgImport[fLB, "Text"]}, StringContainsQ[tx, "seeds: {8101, 20261016}"] && StringContainsQ[tx, "PASS  point 1, n = 4: "] && StringContainsQ[tx, "PASS  point 2, n = 4: "]]];

section["C2  the leading terms against lr8/p3"];
jz = Global`pkgGet[fJZ]; ltP3 = #["leadingTermPath"] & /@ jz["columns"];
chk["leadingTermsPath of data/d12-a.m equals leadingTermPath of e8-JZ-leading.m in all 9 columns (exact)",
  Length[ltP3] == 9 && allZero[Simplify[da["leadingTermsPath"] - ltP3]]];
ctrl["the columns E2&E1 and E4&E5 exchanged: the comparison fails", ! allZero[Simplify[da["leadingTermsPath"][[{3, 2, 1, 4, 5, 6, 7, 8, 9}]] - ltP3]]];
(* run 1 (logs/d12-c-1.log) read jz["x3OnPath"], a key that does not exist at the top level (it lies under "path"): a test artefact *)
chk["x_3 on the path: data/d12-a.m and e8-JZ-leading.m (key path -> x3OnPath) agree (t - i pi/10); the same path data marks, dd", Simplify[(da["x3Path"] /. tt -> tq) - (jz["path"]["x3OnPath"] /. tt -> tq)] === 0 &&
   jz["path"]["marks"] == {2, 4, 6, 5, 4, 3, 2, 3} && jz["path"]["dd"] == {2, 1, 1, 2, 1, 1, 1, 3}];

section["C3  read back: R M = A^{-1}_pred, det R, R^{-1}"];
Rq = da["R"]; Mq = da["M"]; Aq = da["AinvPred"];
chk["det R = -4 q^210", Expand[Det[Rq] + 4 q^210] === 0];
chk["R . R^{-1} = 1 exactly (R^{-1} as stored)", allZero[Together[Rq . da["Rinv"] - IdentityMatrix[9]]]];
chk["R(q) M(h) - A^{-1}_pred(h) = 0 in all 81 entries (as read back from data/d12-a.m)", allZero[Expand[Rq . Mq - Aq]]];
ctrl["M with the rows of the labels 4 and 4' exchanged: R M != A^{-1}_pred", ! allZero[Expand[Rq . Mq[[{1, 2, 3, 4, 5, 7, 6, 8, 9}]] - Aq]]];

section["C4  the pole structure in h at sample points (exact evaluation); numerical sanity"];
subH[hv_] := {q -> Exp[I Pi hv], zz -> 2/hv, hh -> hv};
finiteQ[ex_] := AllTrue[Flatten[{ex}], FreeQ[#, ComplexInfinity | Indeterminate | DirectedInfinity] &];
Do[chk["h = " <> ToString[hv, InputForm] <> " (in Omega): every entry of M(h) and A^{-1}_pred(h) is finite (exact Gamma values)",
   finiteQ[Mq /. subH[hv]] && finiteQ[Aq /. subH[hv]]], {hv, {-1/5, -2/5, -1/7}}];
Do[ctrl["h = " <> ToString[hv, InputForm] <> " (in P_J): A^{-1}_pred(h) has an infinite entry (a pole of a Gamma factor), so the finiteness test is sensitive",
   ! finiteQ[Quiet[Aq /. subH[hv]]]], {hv, {-1/4, -1/3}}];
Do[Module[{Mn = N[Mq /. subH[hv], 30], An = N[Aq /. subH[hv], 30], Ln = N[da["leadingTermsPath"] /. {hh -> hv, tt -> 10}, 30]},
   chk["NUMERICAL SANITY h = " <> ToString[hv, InputForm] <> ": M(h), A^{-1}_pred(h) and the leading terms at t = 10 are finite complex numbers",
     AllTrue[Flatten[{Mn, An, Ln}], NumericQ[#] && Abs[#] < 10^200 &]];
   Module[{m1 = Max[Abs[Flatten[Mn]]], m2 = Max[Abs[Flatten[N[(Rq /. subH[hv]) . Mn - An, 30]]]]},
     Print["  h = ", hv, ":  max |M_bc| = ", ToString[SetPrecision[m1, MachinePrecision], InputForm], ",  max |R M - A^{-1}_pred| = ",
       ToString[SetPrecision[m2, MachinePrecision], InputForm], " (accuracy ", Round[Accuracy[m2]], " digits; 30-digit arithmetic)"]]], {hv, {-1/50 - I, -3/10 + I/5}}];

section["C5  the certified and cited inputs of D1 and D2, bound by sha256 (read only)"];
(* {name, path, pinned sha256, text that must occur (text files only)} *)
cites = {
   {"F-VERDICT", PJ <> "/cluster/e8-track-final/e8-track-survey/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55",
    {"anchor: CODE-SHA256SUMS.txt sha256 0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557 = ANCHOR"}},
   {"F-ANCHOR", PJ <> "/cluster/e8-track-final/e8-track-survey/CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557", {}},
   {"C1-RECORD", PJ <> "/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d", {}},
   {"C3-ASM", PJ <> "/work/route2e8/lr8c23/c3-asm/data/asm8.m", "df918f192b544166d11f0eec3a6df17972d0c44c6c2c30c10a11c965e16c5661", {}},
   {"C3-REPORT", PJ <> "/work/route2e8/lr8c23/c3-asm/REPORT.txt", "4e1a56869fc011e709282ca3f6babb6f537114286e8f56ed38f036546dea05b2",
    {"Hence [S_b](t) = [sigma_b(t)] for every t >= 5, and with (a) for every t >= 3/2."}},
   {"PL-NOTES", PJ <> "/work/route2e8/lr8/pl/PL-E8-notes.txt", "7448dfcc86b84e8f5e13830e540e68ed13509e04a6acb48bf037b109167645ea",
    {"LEMMA 1.4 (lem:E8Icover", "(b) [PL(b)] Pi_m(X) = sum_{beta in Phi_*(k)^+} m_beta T^(m,k)_beta(X)", "LEMMA 6.1 (lem:E8Icont)", "PROPOSITION 6.2 (prop:E8Idecomp)"}},
   {"V-REV", PJ <> "/work/route2e8/lr8/v-rev/REPORT.txt", "9c84d3b1c116f4de6b37747250f8662adf5911f853c7f3d351e2cd6e053c8d1f", {"RIGOROUS for what the five reports claim"}},
   {"O2-NOTES", PJ <> "/work/route2e8/o2/notes/R-E8-proof.txt", "4257cd284a57d1a2036fd3cf96d95a959a12cca24f2b17ff13da22cec9f7a665", {"2. THE NORMALISATION LEMMA lem:E8Inorm (N-2)"}},
   {"P1-REPORT", PJ <> "/work/route2e8/lr8/p1/REPORT.txt", "80328faeea59476ef7dbe99071a3a5c05086938224bb25e44d4786a28ecb619c",
    {"LEMMA P1 (E8", "(d) [continuation] Pi_m continues uniquely to an element of V_W(h)"}},
   {"P3-REPORT", PJ <> "/work/route2e8/lr8/p3/REPORT.txt", "323a9c93e3b119a4c6b1582a4ad42cc63a3d2b2dc5c6f428b714a271e5f169f6", {"(d) [resonance set] P_J = (Z/3 u Z/4) \\ {0}"}},
   {"C1-PRE", PJ <> "/work/route2e8/lr8c1/c1-pre/REPORT.txt", "e485c597ab94ceffc19af3bf3dc88bd9b92b355c696ce87d3a85003ff60701fb",
    {"deg_Lambda D <= 9 and the coefficient of Lambda^9 is (-1)^9 c_{9 e_3}"}},
   {"COEF-EXACT", PJ <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/data/e8-coef.m", "6d98e6c668c6761d21fb77a3dff5fe8a29e399de6c943934b5247480f4ea7dd1", {}},
   {"COEF-BALLS", PJ <> "/cluster/e8-track-final/e8-track-survey/work/route2e8/cert8/tracker/data/e8-coef.m", "28904148a9ab99eb275b8da979e90cc535f95e17c3bbf702c2a4e0a3341d7738", {}}};
citeOK = Association[Table[Module[{h = sha[c[[2]]], tx},
     Print["  ", c[[1]], "  ", c[[2]], "  sha256 ", h];
     tx = If[h === c[[3]] && c[[4]] =!= {}, Global`pkgImport[c[[2]], "Text"], ""];
     c[[1]] -> (h === c[[3]] && AllTrue[c[[4]], StringContainsQ[tx, #] &])], {c, cites}]];
chk["all thirteen cited files have their pinned sha256, and the text files contain the cited statements", Length[cites] == 13 && AllTrue[Values[citeOK], TrueQ]];
If[! AllTrue[Values[citeOK], TrueQ], Print["  failing: ", Keys[Select[citeOK, ! TrueQ[#] &]]]];
verdictLine1 = If[TrueQ[citeOK["F-VERDICT"]], First[StringSplit[Global`pkgImport[cites[[1, 2]], "Text"], "\n"]], ""];
chk["F/results/VERDICT.txt, line 1: VERDICT: CERTIFIED (0, 6] (the nine roots simple on (0, 6]: the certified tracker run, anchor 0e43a0cc)",
  StringStartsQ[verdictLine1, "VERDICT: CERTIFIED (0, 6] -- assembly.m certified -> True, range {0, 6}"]];
ctrl["the same line-1 test with (0, 7] in place of (0, 6] fails", ! StringStartsQ[verdictLine1, "VERDICT: CERTIFIED (0, 7]"]];
c1d = If[TrueQ[citeOK["C1-RECORD"]], Global`pkgGet[cites[[3, 2]]], <||>];
c1test[word_] := AssociationQ[c1d] && c1d["t0"] === 5 && StringStartsQ[c1d["statementStatus"], "UNCONDITIONAL, given the cited inputs I1-I4"] &&
   StringContainsQ[c1d["statement"], "these nine roots are all the roots, they are " <> word] && StringContainsQ[c1d["statement"], "D(Lambda; t) = -337500 prod_b (Lambda - u_b(t))"];
chk["C1's file of record: t0 = 5; for every t >= 5 the nine roots of D(.; t) = Disc(u(X(t)) - Lambda e_3) are all the roots and simple, D = -337500 prod (Lambda - u_b); UNCONDITIONAL given I1-I4",
  c1test["simple"]];
ctrl["the same statement test with \"double\" in place of \"simple\" fails", ! c1test["double"]];
c3d = If[TrueQ[citeOK["C3-ASM"]], Global`pkgGet[cites[[4, 2]]], <||>];
chk["C3's assembly data asm8.m: status CERTIFIED-LOCAL (its report, bound above, states the classes canonical for every t >= 3/2)",
  AssociationQ[c3d] && c3d["status"] === "CERTIFIED-LOCAL"];
Module[{h = sha[cites[[6, 2]]], alt},
  alt = If[StringTake[cites[[6, 3]], 1] === "7", "8", "7"] <> StringDrop[cites[[6, 3]], 1];
  ctrl["a pin with its first hex digit altered (the PL notes) is rejected", h =!= alt]];

section["write data/d12.m"];
Module[{out, statD1, statD2, inputsList, fn = FileNameJoin[{myDir, "data", "d12.m"}]},
  statD1 = "LEMMA D1 (E8 analogue of lem:E6Iqde). Let X_0 be off the walls {Q_beta = 1} and Re h < 0. For X near X_0 let X' be a point of the fibre " <>
    "F_X = {X' in T : u_i(X') = u_i(X), i != 3} over Lambda = u_3(X) - u_3(X'), and ell = log Lambda. Let Gamma be a path in the ell-plane avoiding the points " <>
    "over the critical values of Lambda at X_0 (the ell with e^ell a root of D(.; X_0)), whose two ends run to Re ell = +infinity inside a horizontal strip; " <>
    "let mu_* be a weight (= an element of the root lattice, E8 being unimodular) and f a branch of <mu_*, X'> continued along Gamma. Then for X in a " <>
    "neighbourhood U of X_0 (independent of h) and Gamma fixed, I(X) = int_Gamma e^{h ell} d_ell f d ell converges absolutely, is holomorphic in (X, h) on " <>
    "U x {Re h < 0}, and satisfies eq:QDEtau (z d_g d_k I = C^0_gk I/z + sum_m C^m_gk d_m I, z = 2/h, C^0 = 120 eta, C^m of eq:E8cres) for all eight twisted " <>
    "sectors g, k of 2I. In particular every thimble T_b (tail coefficient dim(b)/30), as a function of X near any point X(t), t > 0, of the path, satisfies " <>
    "eq:QDEtau and is holomorphic in (X, h) there. Inputs: LR8/p1 Lemma P1 (c) Step 1 (the E8 sheet lemma; cited shift lemma, node 3, c = 2, i.e. the " <>
    "coefficients 1/4 = 1/c^2 and 1/2 = 1/c), lem:E8Icover (a), (b), (d) and lem:E8Ithimble (LR8/pl), deg D = 9 with the constant leading coefficient " <>
    "-337500; for the thimble part, simple nonzero roots along the path (CERT on (0, 6], whose polynomial is D by the coefficient certificate with the INPUT " <>
    "H-C3, D-11; C1 for t >= 5, for D itself). The general statement uses neither H-C3 nor the mu-parametrisation of lem:E6exact; H-C3 enters only the " <>
    "thimble part, through D_cert = D on (0, 5).";
  statD2 = "PROPOSITION D2 (E8 analogue of prop:E6Iexact). W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/120 for all 120 positive roots beta} (open, convex, " <>
    "wall-free, containing a neighbourhood of xi; LR8/p1 section 4). (a) For h != 0, V(h) := V_W(h) has dimension 9 and Phi -> v(Phi)(X) = (Phi/z, d_1 Phi, ..., " <>
    "d_8 Phi)(X) is an isomorphism onto C^9 for each X in W (flatness: potentiality, commutativity and associativity, the last cited AND PROVED exactly over " <>
    "the 1120 A2 planes in d12-a S2). (b) For h in Omega = {Re h < 0} \\ P_J, P_J = (Z/3 u Z/4) \\ {0}, the nine J^Z_c continued to W form a basis of V(h), and " <>
    "their restrictions to the path are linearly independent on every [t', infinity). (c) For Re h < 0 the nine ray periods Pi_m (rays {30, m}, m = 0, 8, " <>
    "10, 17, 18, 26, 35, 49, 51) lie in V(h) (LR8/p1 Lemma P1 (d)), and the nine thimbles T_b (continued classes of the straight strings S_b, = the canonical " <>
    "classes for every t >= 3/2; tail coefficient dim(b)/30), holomorphic on a connected neighbourhood W_(0,inf) of the path inside W (lem:E8Icont (a), " <>
    "J = (0, infinity): simple nonzero roots on (0, 6] by the certificate, whose polynomial is D by the coefficient certificate with the INPUT H-C3, and " <>
    "for t >= 5 by C1), extend to elements of V(h). (d) For h in Omega there are " <>
    "unique matrices A^{-1}(h), N(h), independent of X, with Pi = A^{-1} J^Z and T = N J^Z on W, and A^{-1} = R(q) N (from Pi = R(q) T near X(t), " <>
    "0 < t < t_PL, prop:E8Idecomp (i), continued by lem:E8Icont (b) with Lemma P1 (d); that R is the ray matrix rests on lem:E8Inorm (O2) and PL(b) " <>
    "(LR8/pl, HAND, reviewed RIGOROUS by LR8/v-rev), and through PL's Step 1 (lem:E8Icurve) on the INPUT H-C3); A^{-1} and N are holomorphic on Omega; " <>
    "since A^{-1}_pred = R(q) M(h) exactly (81/81) and " <>
    "det R = -4 q^210, A^{-1} = A^{-1}_pred if and only if N = M, for each h in Omega. (e) For fixed X = X(t), t > 0, T_b is holomorphic in h on " <>
    "Re h < 0 and extends meromorphically to C with simple poles at most at 0 and at j/n, j >= 1 (n the ramification order at the far end, a positive " <>
    "multiple of 30); J^Z_c is holomorphic in h on C \\ ({0} u P_J) for every X in W; M(h) and A^{-1}_pred(h) are meromorphic on C with their poles in " <>
    "Re h < 0 contained in (Z u Z/2 u Z/3 u Z/4)_{<0} = P_J n {Re h < 0}, so they are holomorphic on Omega; the exceptional set in Re h < 0 is " <>
    "(Z/3 u Z/4)_{<0} = {-1/4, -1/3, -1/2, -2/3, -3/4, -1, ...}, whose maximum is -1/4: every strip -a* < Re h < 0 with a* <= 1/4 lies in Omega.";
  inputsList = {
    "LR8/p1 Lemma P1 (REPORT r2, 80328fae): (c) Step 1 = the E8 sheet lemma (lem:E6sheet for E8; cited shift lemma, node 3, c = 2 at a clean point with its sign); (d): Pi_m in V_W(h)",
    "cited: Dubrovin-Zhang [MR1606165] for E8 with node 3; Dubrovin duality [brini2025dubrovin] for E8; shift of twisted periods [MR2070050]; Bryan-Gholampour [MR2411404, Thm 1]",
    "LR8/pl PL-E8-notes.txt (7448dfcc; HAND, reviewed RIGOROUS by LR8/v-rev 9c84d3b1): Lemma 1.4 = lem:E8Icover (a)-(d); Lemma 1.5 = lem:E8Icurve (INPUT H-C3); lem:E8Ithimble (rank-generic); lem:E8IPL (a), (b); Lemma 6.1 = lem:E8Icont; Prop. 6.2 = prop:E8Idecomp",
    "O2 (work/route2e8/o2): R(q) = op's R exactly, det R = -4 q^210 (e8-s215.m 83a5311a); lem:E8Inorm (notes/R-E8-proof.txt 4257cd28)",
    "lr8c1/c1-pre section 3 (REPORT e485c597): deg_Lambda D(.; X) <= 9 with constant Lambda^9 coefficient (HAND, re-checked in d12-a S10); a_9 = -337500 (crt.log f4720a28; = -1/prod lambda*)",
    "cluster/e8-track-final (CERT, anchor 0e43a0cc, VERDICT cbe5ce7e): nine simple nonzero roots of D_cert on (0, 6]; D_cert = D by the coefficient certificate (exact 6d98e6c6, balls 28904148; CRT bound on the user's T_k data) with the INPUT H-C3; lr8c1 (post-s3/bind e8-enclosures-t5.m 6afcd0bb, UNCONDITIONAL given I1-I4): nine simple roots of D for every t >= 5",
    "INPUT H-C3 (D-11): the E8 curve is the characteristic polynomial (P_0 = char. poly. of the 248 / (mu - 1)^8; lem:E8Icurve); enters D2 through Lemma P1 (c) Step 2, PL Step 1 (Pi = R T) and D_cert = D, and D1 only through D_cert = D (the thimble part on (0, 5))",
    "lr8c23 (c2-link, c3-asm REPORT 4e1a5686 section 4.1, asm8.m df918f19): the continued classes are the canonical classes for every t >= 3/2 (with O2's lem:E8IRcert (a) on [3/2, 6])",
    "LR8/p3 (REPORT 323a9c93, e8-JZ-leading.m 3f1f791a): Lemma P3.1, P3.2 (J^Z, leading terms, convergence along the path for every t > 0, P_J), Cor. P3.4",
    "LR8/b1, b2 (e8-M.m 92263c06, 6282605e): R(q) M(h) = A^{-1}_pred(h) exactly, 81/81 (rechecked in d12-a S6)"};
  out = <|"note" -> ("data/d12.m (agent d12, lr8d4 = E8 stage D part 1, 16-17 Oct 2026; written by d12-c.wls run 3): D1 = E8 analogue of lem:E6Iqde, D2 = E8 analogue of " <>
       "prop:E6Iexact; statements, inputs, and the exact data the later stages (workflow 5: def:E6Irep, lem:E6Itails, lem:E6Irest, lem:E6Isplit, lem:E6Ilocated, " <>
       "lem:E6Iident) need. Proofs and checks: d12/REPORT.txt. Symbols: hh = h = hbar (nu = 1), zz = z = 2/hh, q = e^{i pi hh}, tt = t; columns (E2&E1, p1, " <>
       "E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C); rows of M and of the thimble vector T: labels (1, 2, 2', 3, 3', 4, 4', 5, 6); rows of R and A^{-1}: rays " <>
       "{30, m}, m = 0, 8, 10, 17, 18, 26, 35, 49, 51. M_{b,p} = C_{b,p}(q) G_p(h)/z, M_{b,1C} = (2 W_b H_{-1-h} + pi R_b)/z, M_{b,omega} = W_b (lr8/b1 table C8). " <>
       "Remainder of row b: Rem_b = T_b - sum_c M_bc J_c."),
    "statementD1" -> statD1, "statementD2" -> statD2, "inputs" -> inputsList, "inputHashes" -> da["inputs"],
    "certifiedInputs" -> Table[{c[[1]], c[[2]], c[[3]]}, {c, cites}],
    "scripts" -> curH, "frozenList" -> <|"file" -> "logs/FROZEN-SHA256.txt", "sha256" -> sha[fFrozen]|>,
    "logs" -> <|"d12-a-3.log" -> sha[fLA], "d12-b-3.log" -> sha[fLB]|>,
    "columnOrder" -> da["columnOrder"], "rowOrderLabels" -> da["rowOrderLabels"], "rayOrder" -> da["rayOrder"],
    "levels" -> da["levels"], "phasesOverPi" -> da["phasesOverPi"], "levelGapsToC" -> (da["levels"] - 199),
    "x3Path" -> da["x3Path"], "leadingTermsPath" -> da["leadingTermsPath"],
    "kappaAbsPath" -> "|kappa_c^h(X(t))| = e^{-phi_c Im h} e^{(Re h) L_c t}, phi_c = pi phasesOverPi_c, L_c = levels_c; J_c = z kappa_c^h (c != omega_C), J_omega = -x_3 kappa_C^h",
    "instantonRates" -> (#["instantonRate"] & /@ jz["columns"]),
    "R" -> Rq, "detR" -> da["detR"], "Rinv" -> da["Rinv"], "M" -> Mq, "Mlaurent" -> da["Mlaurent"], "AinvPred" -> Aq, "GammaFactors" -> da["GammaFactors"],
    "relations" -> {"Pi = Ainv . JZ on W (definition of Ainv, h in Omega)", "T = N . JZ on W (definition of N, h in Omega)", "Ainv = R(q) . N",
       "AinvPred = R(q) . M exactly (81/81)", "Ainv = AinvPred on Omega <=> N = M on Omega"},
    "PJ" -> "(Z/3 u Z/4) \\ {0} = {h != 0 : 3h in Z or 4h in Z}", "PJnegativeWindow" -> Select[da["PJwindow"], # < 0 &],
    "Omega" -> "{Re h < 0} \\ P_J, open and connected; every strip -a* < Re h < 0 with a* <= 1/4 lies in Omega", "resonancePairs" -> da["resonancePairs"],
    "tube" -> da["tube"], "tailCoefficients" -> da["tailCoefficients"], "finalRoots" -> da["finalRoots"],
    "farEnd" -> "n = order of the monodromy at infinity of the covering F_X -> C (same for all lifts), a positive multiple of 30 (A_0(1) = 1/30 lies in (1/n) Z); T_b(X(t)) has simple poles at most at h = 0 and h = j/n, j >= 1",
    "polesLeftHalfPlane" -> "M(h), AinvPred(h): poles in Re h < 0 only from Gamma(h), Gamma(2h), Gamma(3h), Gamma(4h), i.e. in (Z u Z/2 u Z/3 u Z/4)_{<0} = P_J n {Re h < 0}",
    "discriminant" -> "D(Lambda; X) = Disc(u(X) - Lambda e_3): degree 9 in Lambda with the constant leading coefficient a_9 = -337500 for every X; D(0; X) = Delta(X) != 0 off the walls",
    "checks" -> <|"d12-a" -> First[countsA], "d12-b" -> First[countsB]|>|>;
  If[nFail == 0 && nCtrlSeen == nCtrl,
   Global`pkgPut[out, fn];
   Print["  written ", fn, "  sha256 ", sha[fn]];
   chk["data/d12.m reads back as an Association with the statements, R, M, A^{-1}_pred, the column data and the bound inputs", Module[{rb = Global`pkgGet[fn]},
      AssociationQ[rb] && rb["R"] === Rq && rb["M"] === Mq && StringQ[rb["statementD1"]] && Length[rb["levels"]] == 9 && rb["instantonRates"] == {1, 2, 1, 1, 1, 1, 3, 1, 1} &&
       rb["scripts"] === curH && Length[rb["certifiedInputs"]] == 13 && StringContainsQ[rb["statementD1"], "D_cert = D"]]],
   Print["  NOT written (failures before the output)"]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[], "   max memory used ", MaxMemoryUsed[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
