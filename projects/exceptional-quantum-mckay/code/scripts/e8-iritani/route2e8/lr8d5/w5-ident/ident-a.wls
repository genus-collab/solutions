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
(* ident-a.wls -- agent w5-ident (E8 large radius, workflow lr8d5, task D6), 18 Oct 2026.
   The finite facts behind the E8 analogue of lem:E6Iident (peeling, identification, continuation), checked in exact arithmetic, the
   audit of the final logs of the whole chain (LR8, O2, CERT, LR8C1, LR8C23, LR8D4, workflow 5 including this agent's ident-b/c/d), and the
   record data/ident.m.
     A0  inputs and their sha256 (checked before reading);
     A1  audit of the final logs; development logs with documented failures are rejected by the same audit (controls);
     A2  the nine columns: order, levels, phases, the leading terms along the path, the level gaps, the peeling cases (part (a));
     A3  the exceptional set P_J, the strips (identification, peeling, splitting, tails), Omega;
     A4  the rate c_S(a) of the located bound against 11 a (part (b)), a* = 17/621;
     A5  R(q) M(h) = A^{-1}_pred(h) in all 81 entries, det R = -4 q^210, R^{-1}; the poles of M in Re h < 0 lie in P_J (part (c));
     A6  the algebraic identities of the proofs of (b) and (c);
     A7  the label identifications (I1)-(I4) (records data/ident-b.m, data/ident-c.m and w5-band's band.m);
     A8  the record data/ident.m (status CERTIFIED only if every check and control passes). *)
idDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{idDir, "ident-lib.wl"}]];
Print["ident-a.wls  ", DateString[], "   script sha256 ", idHash[First[$ScriptCommandLine]]];
d4 = idR8 <> "/lr8d4"; w5 = idLR8D5;

(* ======================================================================================================================== *)
inputsA = {
   {"d12.m (LR8D4/d12: D1, D2, R, R^{-1}, M, A^{-1}_pred, levels, phases, P_J)", d4 <> "/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   {"e8-JZ-leading.m (LR8/p3: J^Z, leading terms)", idR8 <> "/lr8/p3/e8-JZ-leading.m", "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"},
   {"e8-corners.m (LR8/a1: corner table)", idR8 <> "/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   {"b1/e8-M.m (LR8/b1: M, table C8, canonical chart)", idR8 <> "/lr8/b1/e8-M.m", "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d"},
   {"b2/e8-M.m (LR8/b2: M, second implementation)", idR8 <> "/lr8/b2/e8-M.m", "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d"},
   {"d8asm-a.m (LR8D4/d3-asm: the normalised table, logs of record)", d4 <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   {"loc.m (w5-loc: rho_S, a*, c_S, the box B*)", w5 <> "/w5-loc/data/loc.m", "747e73760648f9b3cdb854bb04fd9bfcde25aac6cd054b9b967e1fa39f72e548"},
   {"loc-b.m (w5-loc: the constants of the located bound)", w5 <> "/w5-loc/data/loc-b.m", "ec5ef1364ebb10bf93cca6e5963cecedfc585fffe3f97d3c216557970e6f0efc"},
   {"split.m (w5-split: the splitting)", w5 <> "/w5-split/data/split.m", "a0b7132365d86bced95b58198cbe59e1eb7743b7f90d627ea857e37f2492ee54"},
   {"rep.m (w5-rep: the representatives, the canonical sheet)", w5 <> "/w5-rep/data/rep.m", "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"},
   {"rest.m (w5-rest: Lemma REST)", w5 <> "/w5-rest/data/rest.m", "62f7f2376a64ecdd97d52e5a2df5d6dc7bea607f9dd5fa11f203687ec5afdc69"},
   {"tails.m (w5-rest: Lemma TAILS)", w5 <> "/w5-rest/data/tails.m", "607d479864fe32b4ae41b94af129cd42a342f100ff0b87db560bbf912ef3785e"},
   {"major2.m (w5-rest: MAJOR-2)", w5 <> "/w5-rest/data/major2.m", "da0e47f87ffe863f9d7813beea08b979f7eabe5a9bb318872eaad293bae2e3c5"},
   {"band.m (w5-band: the band, (I3))", w5 <> "/w5-band/data/band.m", "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"}};
hashOK = Table[idHash[in[[2]]] === in[[3]], {in, inputsA}];
If[! AllTrue[hashOK, TrueQ], Print["FAIL  A0: input hash mismatch BEFORE reading (fail-closed): ", Pick[inputsA[[All, 1]], hashOK, False]]; Print["SOME CHECKS FAILED"]; Exit[1]];
(* this agent's own records, written by the runs of record of ident-b.wls and ident-c.wls: bound by the hashes they have now and by their logs *)
ownRec = {{"data/ident-b.m", FileNameJoin[{idDir, "data", "ident-b.m"}], "logs/ident-b.log"}, {"data/ident-c.m", FileNameJoin[{idDir, "data", "ident-c.m"}], "logs/ident-c.log"}};

idSection["A0  inputs (sha256 checked before reading) and the statuses of the records of workflow 5"];
Do[check["A0: sha256 of " <> inputsA[[i, 1]] <> " = " <> StringTake[inputsA[[i, 3]], 8] <> "... (checked before the file was read)", hashOK[[i]]], {i, Length[inputsA]}];
control["A0: a wrong expected hash (last hex digit changed) is refused", idHash[inputsA[[1, 2]]] =!= StringDrop[inputsA[[1, 3]], -1] <> "0"];
d12 = Global`pkgGet[inputsA[[1, 2]]]; jz = Global`pkgGet[inputsA[[2, 2]]]; corners = Global`pkgGet[inputsA[[3, 2]]]; mB1 = Global`pkgGet[inputsA[[4, 2]]]; mB2 = Global`pkgGet[inputsA[[5, 2]]];
asm = Global`pkgGet[inputsA[[6, 2]]]; loc = Global`pkgGet[inputsA[[7, 2]]]; locb = Global`pkgGet[inputsA[[8, 2]]]; split = Global`pkgGet[inputsA[[9, 2]]]; rep = Global`pkgGet[inputsA[[10, 2]]];
rest = Global`pkgGet[inputsA[[11, 2]]]; tails = Global`pkgGet[inputsA[[12, 2]]]; major2 = Global`pkgGet[inputsA[[13, 2]]]; band = Global`pkgGet[inputsA[[14, 2]]];
(* a status counts as certified if it is exactly "CERTIFIED" or "CERTIFIED (...)" (rep.m and split.m name their passing runs);
   "CERTIFIED-LOCAL" and "FAILED" do not count *)
certQ[s_] := StringQ[s] && (s === "CERTIFIED" || StringStartsQ[s, "CERTIFIED ("]);
Print["    statuses: loc ", loc["status"], "; loc-b ", locb["status"], "; split ", split["status"], "; rep ", rep["status"], "; rest ", rest["status"],
  "; tails ", tails["status"], "; major2 ", major2["status"], "; band ", band["status"]];
check["A0: every workflow-5 record of the chain has a certified status (loc.m, loc-b.m, split.m, rep.m, rest.m, tails.m, major2.m, band.m)",
  AllTrue[{loc, locb, split, rep, rest, tails, major2, band}, certQ[#["status"]] &]];
control["A0: the status test refuses CERTIFIED-LOCAL and FAILED", ! certQ["CERTIFIED-LOCAL"] && ! certQ["FAILED"]];
check["A0: the workflow-5 records bind each other's sha256 consistently (loc.m binds split.m, rep.m, rest.m, tails.m, band.m, loc-b.m with the hashes checked here; split.m binds rep.m, rest.m, tails.m, band.m)",
  loc["inputs"]["split.m"] === inputsA[[9, 3]] && loc["inputs"]["rep.m"] === inputsA[[10, 3]] && loc["inputs"]["rest.m"] === inputsA[[11, 3]] &&
   loc["inputs"]["tails.m"] === inputsA[[12, 3]] && loc["inputs"]["loc-b.m"] === inputsA[[8, 3]] &&
   loc["inputs"]["band.m"] === inputsA[[14, 3]] && split["inputs"]["LR8D5/w5-rep/data/rep.m"] === inputsA[[10, 3]] &&
   split["inputs"]["LR8D5/w5-rest/data/rest.m"] === inputsA[[11, 3]] && split["inputs"]["LR8D5/w5-rest/data/tails.m"] === inputsA[[12, 3]] &&
   split["inputs"]["LR8D5/w5-band/data/band.m"] === inputsA[[14, 3]]];
ownOK = Table[Global`pkgFileExistsQ[r[[2]]] && Global`pkgGet[r[[2]]]["status"] === "CERTIFIED" && idLogOK[FileNameJoin[{idDir, r[[3]]}]] &&
    StringContainsQ[Global`pkgImport[FileNameJoin[{idDir, r[[3]]}], "Text"], idHash[r[[2]]]], {r, ownRec}];
Do[Print["    ", ownRec[[i, 1]], " sha256 ", idHash[ownRec[[i, 2]]], "  (", ownRec[[i, 3]], ": ", idLogSummary[FileNameJoin[{idDir, ownRec[[i, 3]]}]], ")"], {i, Length[ownRec]}];
check["A0: this agent's records data/ident-b.m, data/ident-c.m have status CERTIFIED, their runs of record (logs/ident-b.log, logs/ident-c.log) pass the audit and print their sha256",
  AllTrue[ownOK, TrueQ]];
check["A0: the two records were written by the code now in this folder: their scripts fields (ident-b.wls, ident-c.wls, ident-lib.wl, d3qi-lib.wl, d3qi-maj.wl) equal the current sha256",
  Module[{rb = Global`pkgGet[ownRec[[1, 2]]], rc = Global`pkgGet[ownRec[[2, 2]]], hf = idHash[FileNameJoin[{idDir, #}]] &},
   AssociationQ[rb["scripts"]] && AssociationQ[rc["scripts"]] && AllTrue[Keys[rb["scripts"]], rb["scripts"][#] === hf[#] &] &&
    AllTrue[Keys[rc["scripts"]], rc["scripts"][#] === hf[#] &] && SubsetQ[Keys[rb["scripts"]], {"ident-b.wls", "ident-lib.wl"}] &&
    SubsetQ[Keys[rc["scripts"]], {"ident-c.wls", "ident-lib.wl"}]]];

(* ======================================================================================================================== *)
idSection["A1  audit of the final logs of the chain"];
(* the audit predicate (ident-lib.wl idLogTextOK) on synthetic logs: the markers count only at the start of a line *)
check["A1: the audit accepts a passing log whose PASS lines quote the failure markers inside the line",
  idLogTextOK[{"PASS  a", "PASS  CONTROL detected: a log whose last line is SOME CHECKS FAILED is refused",
     "PASS  CONTROL detected: a log with the launcher's HARD TIME LIMIT line is refused", "", "ALL CHECKS PASSED"}]];
control["A1: the audit refuses a log with a line starting FAIL", ! idLogTextOK[{"PASS  a", "FAIL  b", "ALL CHECKS PASSED"}]];
control["A1: the audit refuses a log with a SOME CHECKS FAILED verdict line before the last line", ! idLogTextOK[{"PASS  a", "SOME CHECKS FAILED", "PASS  b", "ALL CHECKS PASSED"}]];
control["A1: the audit refuses a log with the launcher's time-limit line", ! idLogTextOK[{"PASS  a", "", "[tc-launch] HARD TIME LIMIT of 540 s reached: evaluation aborted", "ALL CHECKS PASSED"}]];
control["A1: the audit refuses a log with the launcher's memory-limit line", ! idLogTextOK[{"PASS  a", "[tc-launch] MEMORY LIMIT reached: evaluation aborted", "ALL CHECKS PASSED"}]];
control["A1: the audit refuses a log whose last non-empty line is not ALL CHECKS PASSED, and an empty log", ! idLogTextOK[{"PASS  a", "ALL CHECKS PASSED", "more"}] && ! idLogTextOK[{}]];
lr = idR8 <> "/lr8";
finalLogs = Join[
   (* LR8 (workflow 1) *)
   (lr <> "/p1/logs/" <> # <> ".log") & /@ {"p1-mom-1", "p1-exact-a-1", "p1-exact-c-2", "p1-shift-2", "p1-shiftp-2", "p1-sheet-2", "p1-disc-2"},
   (lr <> "/p3/logs/" <> # <> ".log") & /@ {"e8-jz-a-3", "e8-jz-b-3-n4", "e8-jz-c-3"},
   (lr <> "/a1/logs/" <> # <> ".log") & /@ {"a1-levi", "a1-levi-B", "a1-series-A", "a1-series-B", "a1-charts", "a1-charts-E7", "a1-fibre-t10", "a1-fibre-t20",
      "a1-table", "a1-sym-norm-A", "a1-sym-norm-E45-403o2", "a1-sym-norm-E56-403o2", "a1-sym-norm-E56-203"},
   (lr <> "/a2/logs/" <> # <> ".log") & /@ {"e8a2-sym", "e8a2-quad-a12-set1", "e8a2-quad-a12-set2", "e8a2-quad-a3-set1", "e8a2-quad-a3-set2", "e8a2-quad-a3-set3",
      "e8a2-quad-a4-set1", "e8a2-quad-a4-set2", "e8a2-quad-a4-set3", "e8a2-gapn", "e8a2-plateau", "e8a2-out"},
   (lr <> "/b1/logs/" <> # <> ".log") & /@ {"b1-geom", "b1-book", "b1-chart", "b1-table", "b1-perm"},
   (lr <> "/b2/logs/" <> # <> ".log") & /@ {"b2-geom", "b2-book", "b2-chart", "b2-table"},
   (lr <> "/v-int/logs/" <> # <> ".log") & /@ {"v-a4", "v-plat", "v-tab", "v-cmp"},
   (lr <> "/v-book/logs/" <> # <> ".log") & /@ {"vb-geom", "vb-book", "vb-attack", "vb-search-famA3", "vb-search-famA4", "vb-search-ident", "vb-search-pairs"},
   {lr <> "/v-rev/logs/v-pl-chk.log", lr <> "/fix/logs/fix-cmp.log"}, (lr <> "/fix-verify/logs/" <> # <> ".log") & /@ {"fv-K", "fv-b2", "fv-cmp"},
   (* O2: R_E8 and lem:E8Inorm *)
   (idR8 <> "/o2/" <> # <> ".log") & /@ {"s213/logs/e8-s213", "orb/logs/e8-orb", "s214/logs/e8-s214", "s214/logs/e8-s214b", "s212/logs/s212-compare", "s215/logs/e8-s215",
      "notes/chk/logs/e8-notes-k"},
   (* LR8C1 (workflow 2): the post-Stanage binding and its copies of the agents' final logs; the reviews *)
   (idR8 <> "/lr8c1/post-s3/bind/logs/" <> # <> ".log") & /@ {"asm8-a-bundle-S3", "bind-s3", "check-c1-rerun", "cmp-asm"},
   {idR8 <> "/lr8c1/post-s3/v-bind/logs/vbind.log"},
   (idR8 <> "/lr8c1/post-s3/bind/asm/final/logs/" <> # <> ".log") & /@ {"c1-a3/a3-a", "c1-a3/a3-b-t5", "c1-a3/a3-d", "c1-a4/c1a4-a", "c1-a4/c1a4-b", "c1-cub/cub-a",
      "c1-cub/cub-b-t5", "c1-node/c8n-a", "c1-node/c8n-b", "c1-pre/steps156-a", "c1-pre/steps156-b", "c1-quint/c1qi-a", "c1-quint/c1qi-b-t5",
      "rerun-v-att/c1-a3/a3-b-rerun", "rerun-v-att/c1-a4/c1a4-b-rerun", "rerun-v-att/c1-cub/cub-b-rerun", "rerun-v-att/c1-node/c8n-b-rerun",
      "rerun-v-att/c1-quint/c1qi-b-rerun", "rerun-v-ver/c1-a3/a3-b-t5", "rerun-v-ver/c1-a4/c1a4-b", "rerun-v-ver/c1-cub/cub-b-t5", "rerun-v-ver/c1-node/c8n-b",
      "rerun-v-ver/c1-quint/c1qi-b-t5"},
   (idR8 <> "/lr8c1/" <> # <> ".log") & /@ {"c1-asm/logs/asm8-a", "c1-asm/logs/asm8-c", "c1-asm/logs/steps156-c-final", "c1-asm/logs/steps156-d-final",
      "v-final/logs/vf-asm", "v-final/logs/vf-asm8-a-bundle", "v-final/logs/vf-asm8-a-local", "v-final/logs/vf-steps156-d", "v-att/logs/vatt-global",
      "v-att/logs/vatt-sample", "v-ver/logs/vv-asm", "v-ver/logs/vv-sample", "v-kraw/logs/kr8-h1", "v-kraw/logs/kr8-main", "v-kraw/logs/kr8-recheck",
      "v-kraw2/logs/kr2e8-main"},
   (* the Stanage run of the bundle e8-lr-c1 (copy-back P/cluster/e8-lr-c1): the S_3 Levi identity and the check job *)
   {idProj <> "/cluster/e8-lr-c1/logs/levi-S3.log", idProj <> "/cluster/e8-lr-c1/logs/levi-S4.log", idProj <> "/cluster/e8-lr-c1/logs/check-c1.log"},
   (* LR8C23 (workflow 3) *)
   (idR8 <> "/lr8c23/" <> # <> ".log") & /@ {"c2-link/logs/link-a", "c2-link/logs/link-c", "c3-one/logs/s8-a", "c3-one/logs/s8-b-A-p1of3", "c3-one/logs/s8-b-A-p2of3",
      "c3-one/logs/s8-b-A-p3of3", "c3-one/logs/s8-b-B-p1of3", "c3-one/logs/s8-b-B-p2of3", "c3-one/logs/s8-b-B-p3of3", "c3-one/logs/s8-c-1", "c3-one/logs/s8-c-2",
      "c3-one/logs/s8-c-3", "c3-one/logs/s8-d", "c3-one/logs/s8-n", "c3-two/logs/st8-a-T12", "c3-two/logs/st8-a-T20", "c3-two/logs/st8-b", "c3-asm/logs/asm8",
      "v-ver/logs/vv-c", "v-ver/logs/vv-n", "v-rev3/logs/vr8-b", "v-rev3/logs/vr8-c", "v-att/logs/va-sets"},
   (* LR8D4 (workflow 4): the assembly and the final review v-rev4 (the 103 logs of record bound in d8asm-a.m are audited separately below) *)
   {d4 <> "/d3-asm/logs/d8asm-a.log", d4 <> "/d3-asm/logs/d8asm-b.log"},
   (d4 <> "/v-rev4/logs/" <> # <> ".log") & /@ {"rr-d12-a", "rr-d12-b", "rr-d12-c", "rr-d3-a", "rr-d3-b", "rr-d3a4-a", "rr-d3a4-b-info-t7", "rr-d3a4-b",
      "rr-d3a4-c", "rr-d3a4-e", "rr-d3qi-a", "rr-d3qi-b", "rr-d3qi-d", "rr-d8asm-a", "rr-d8asm-b", "rr-d8n-a", "rr-d8n-b-t8-c1o16", "rr-d8n-b-t8",
      "rr-d8n-inspect", "rr-e67-a", "rr-e67-b-pilot", "rr-e67-b", "rr-e67-c", "rr-e67-e", "rr-e67-info", "v8r-band-t8", "v8r-band-t12", "v8r-band-t16",
      "v8r-cov-r2", "v8r-pilot", "v8r-scan-a3-t8", "v8r-scan-a3-t12", "v8r-scan-a3-t16", "v8r-scan-a4-t8", "v8r-scan-a4-t12", "v8r-scan-a4-t16",
      "v8r-scan-cubA-t8", "v8r-scan-cubA-t12", "v8r-scan-cubA-t16", "v8r-scan-cubB-t8", "v8r-scan-cubB-t12", "v8r-scan-cubB-t16", "v8r-scan-quint-t8",
      "v8r-scan-quint-t12", "v8r-scan-quint-t16"},
   (* workflow 5 *)
   (w5 <> "/" <> # <> ".log") & /@ {"w5-band/logs/band-a", "w5-band/logs/band-b", "w5-band/logs/band-c", "w5-rep/logs/rep-a", "w5-rep/logs/rep-b", "w5-rep/logs/rep-c",
      "w5-rep/logs/rep-table", "w5-rest/logs/w8r-a", "w5-rest/logs/w8r-b", "w5-rest/logs/w8r-c", "w5-rest/logs/w8r-d", "w5-rest/logs/w8r-e", "w5-split/logs/split-a",
      "w5-split/logs/split-b", "w5-loc/logs/loc-a", "w5-loc/logs/loc-b", "w5-loc/logs/loc-c", "w5-loc/logs/loc-d", "w5-ident/logs/ident-b", "w5-ident/logs/ident-c",
      "w5-ident/logs/ident-d"}];
badLogs = Select[finalLogs, ! idLogOK[#] &];
short[f_] := StringReplace[f, {idR8 -> "ROUTE", w5 -> "LR8D5", idProj -> "P"}];
Do[Print["    ", If[idLogOK[f], "ok   ", "BAD  "], short[f], "   ", idLogSummary[f]], {f, finalLogs}];
check["A1: all " <> ToString[Length[finalLogs]] <> " final logs of the chain (LR8, O2, LR8C1 with its Stanage run, LR8C23, LR8D4 assembly and review, workflow 5) end with ALL CHECKS PASSED and have no line starting with FAIL" <>
   If[badLogs === {}, "", "  (bad: " <> ToString[short /@ badLogs] <> ")"], badLogs === {}];
asmLogs = asm["logs"];
asmBad = Select[Keys[asmLogs], ! (idHash[d4 <> "/" <> #] === asmLogs[#][[1]] && idLogOK[d4 <> "/" <> #]) &];
check["A1: the " <> ToString[Length[asmLogs]] <> " logs of record of LR8D4 bound in d8asm-a.m (d12, the five chart agents, their reruns, v-ver, v-att) have the recorded sha256 and pass the audit" <>
   If[asmBad === {}, "", "  (bad: " <> ToString[asmBad] <> ")"], asmBad === {} && Length[asmLogs] == 103];
verdictF = Global`pkgImport[idProj <> "/cluster/e8-track-final/e8-track-survey/results/VERDICT.txt", "Text"];
check["A1: the certified tracker run (CERT = cluster/e8-track-final/e8-track-survey) has VERDICT: CERTIFIED (0, 6] and its code anchor 0e43a0cc (CODE-SHA256SUMS.txt)",
  StringStartsQ[verdictF, "VERDICT: CERTIFIED (0, 6]"] &&
   idHash[idProj <> "/cluster/e8-track-final/e8-track-survey/CODE-SHA256SUMS.txt"] === "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"];
verdictC1 = Global`pkgImport[idProj <> "/cluster/e8-lr-c1/results/VERDICT.txt", "Text"];
check["A1: the Stanage run of e8-lr-c1 (H1 (i = 3) of C1): VERDICT.txt says VERIFIED (S_3 = w3 + R_3 by full expansion), its log levi-S3.log has sha256 66eea9aa (as bound in LR8C1)",
  StringStartsQ[verdictC1, "VERIFIED  e8-lr-c1: S_3(Q, w) = w3 + R_3 PROVED by full expansion"] &&
   idHash[idProj <> "/cluster/e8-lr-c1/logs/levi-S3.log"] === "66eea9aa6321747fe4ec94113ea7e233e14309195da743b98ef026cdfbc126ac"];
devLogs = {lr <> "/a1/logs/a1-sym-verbatim-E45-403o2.log", lr <> "/a2/logs/e8a2-quad-a4-set3-run1-timelimit.log", lr <> "/p3/logs/e8-jz-a-1.log",
   idR8 <> "/lr8c1/v-kraw/logs/kr8-recheck-run1.log", idR8 <> "/lr8c23/c3-asm/logs/asm8-run1.log", d4 <> "/d12/logs/d12-b-1.log",
   w5 <> "/w5-split/logs/split-a-run1.log", w5 <> "/w5-loc/logs/dev/loc-b-run1.log", w5 <> "/w5-band/logs/dev/band-a-run1.log", w5 <> "/w5-rep/logs/rep-a-run1.log",
   w5 <> "/w5-rest/logs/w8r-e-run1.log", w5 <> "/w5-ident/logs/dev/ident-d-run1.log"};
Do[control["A1: the superseded development log " <> short[f] <> " (failed checks, a time limit or a syntax stop) is rejected by the same audit", Global`pkgFileExistsQ[f] && ! idLogOK[f]], {f, devLogs}];
control["A1: the must-fail control task of the Stanage bundle (cluster/e8-lr-c1/logs/levi-S3-ctl.log, a tampered S_3 by design) is rejected by the same audit",
  Global`pkgFileExistsQ[idProj <> "/cluster/e8-lr-c1/logs/levi-S3-ctl.log"] && ! idLogOK[idProj <> "/cluster/e8-lr-c1/logs/levi-S3-ctl.log"]];

(* ======================================================================================================================== *)
idSection["A2  the nine columns (LR8/p3, d12.m): order, levels, phases, leading terms, gaps"];
cols = d12["columnOrder"]; Ls = d12["levels"]; phs = d12["phasesOverPi"];
check["A2: column order (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) in d12.m, e8-JZ-leading.m and both e8-M.m",
  cols === {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8", "1_C", "omega_C"} && jz["columnOrder"] === cols && mB1["columns"] === cols && mB2["columns"] === cols];
check["A2: levels (200, 204, 201, 203, 206, 210, 202, 199, 199) and phases/pi (-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15, -113/12, -113/12), the same in d12.m and e8-JZ-leading.m",
  Ls === {200, 204, 201, 203, 206, 210, 202, 199, 199} && phs === {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15, -113/12, -113/12} &&
   jz["levels"] === Ls && jz["phasesOverPi"] === phs];
check["A2: the point levels and phases equal those of the corners of the same name in e8-corners.m (LR8/a1), and C+ has level 199, phase -113/12",
  AllTrue[Range[7], corners["corners"][cols[[#]]]["level"] == Ls[[#]] && corners["corners"][cols[[#]]]["phaseOverPi"] == phs[[#]] &] &&
   corners["corners"]["C+"]["level"] == 199 && corners["corners"]["C+"]["phaseOverPi"] == -113/12];
check["A2: the seven point levels are pairwise distinct integers > 199; the two columns of C share the level 199",
  DuplicateFreeQ[Ls[[1 ;; 7]]] && AllTrue[Ls[[1 ;; 7]], IntegerQ[#] && # > 199 &] && Ls[[8]] == Ls[[9]] == 199];
check["A2: the largest level gap to C is 11, attained only at p7 (column 6); d12.m's levelGapsToC = (1, 5, 2, 4, 7, 11, 3, 0, 0)",
  Max[Ls - 199] == 11 && Flatten[Position[Ls - 199, 11]] === {6} && d12["levelGapsToC"] === Ls - 199];
peelOK = Table[Module[{atL = Flatten[Position[Ls, Lst]], above = Select[Ls, # > Lst &]},
    If[Lst > 199, Length[atL] == 1 && AllTrue[above, # - Lst >= 1 &] && 210 - Lst >= 0, atL === {8, 9} && AllTrue[above, # - 199 >= 1 &]]], {Lst, Union[Ls]}];
check["A2: for every candidate least level L*: L* > 199 has exactly one column, L* = 199 exactly the two columns of C; every other column lies >= 1 level higher; 210 - L* >= 0",
  AllTrue[peelOK, TrueQ]];
control["A2: with E4&E5 moved to level 204 (a fictitious coincidence with p1) the uniqueness at L* = 204 fails", Module[{Lf = ReplacePart[Ls, 3 -> 204]}, Length[Flatten[Position[Lf, 204]]] != 1]];
(* exact comparison of exponential expressions: every exponent of E is expanded, then the difference is expanded (E^a E^b combines to E^(a+b)
   automatically, so equal expressions become identical) *)
normExp[e_] := Expand[e /. Power[E, x_] :> Power[E, Expand[x]]];
sameQ[a_, b_] := normExp[normExp[a] - normExp[b]] === 0;
Jexp = Join[Table[(2/hh) Exp[hh (Ls[[c]] tt + I Pi phs[[c]])], {c, 8}], {-(tt - I Pi/10) Exp[hh (199 tt + I Pi (-113/12))]}];
check["A2: the stored leading terms along the path are J_c = z kappa_c^h = (2/h) e^{h (L_c t + i pi phi_c)} and J_omega = -(t - i pi/10) kappa_C^h (exact, d12.m)",
  AllTrue[Range[9], sameQ[d12["leadingTermsPath"][[#]], Jexp[[#]]] &]];
check["A2: the same leading terms in e8-JZ-leading.m (leadingTermPath of all nine columns), and x_3 = t - i pi/10 on the path",
  AllTrue[Range[9], sameQ[jz["columns"][[#]]["leadingTermPath"], Jexp[[#]]] &] && sameQ[jz["path"]["x3OnPath"], tt - I Pi/10] && sameQ[d12["x3Path"], tt - I Pi/10]];
control["A2: the comparison is not vacuous: J_p7 with the phase -118/12 differs from the stored J_p7", ! sameQ[d12["leadingTermsPath"][[6]], (2/hh) Exp[hh (210 tt + I Pi (-118/12))]]];
kapC = Exp[hh (199 tt + I Pi (-113/12))];
check["A2: J_omega/kappa_C^h = -(t - i pi/10) and J_{1_C}/kappa_C^h = 2/h = z exactly", sameQ[Jexp[[9]]/kapC, -(tt - I Pi/10)] && sameQ[Jexp[[8]]/kapC, 2/hh]];
check["A2: J_p7/kappa_C^h = z e^{h (11 t - i pi/2)} (phi_p7 - phi_C = -1/2), hence |J_p7/kappa_C^h| = |z| e^{(pi/2) Im h} e^{-11 a t} (h = -a + i b)",
  sameQ[Jexp[[6]]/kapC, (2/hh) Exp[hh (11 tt - I Pi/2)]] && Simplify[ComplexExpand[Re[(-aa + I bb) (11 tt - I Pi/2)]] - (-11 aa tt + Pi bb/2)] === 0];
control["A2: the phase difference -1/2 is essential: with phi_p7 = -118/12 the ratio is not z e^{h (11 t - i pi/2)}",
  ! sameQ[(2/hh) Exp[hh (210 tt + I Pi (-118/12))]/kapC, (2/hh) Exp[hh (11 tt - I Pi/2)]]];
check["A2: for two columns c, c' other than omega_C, J_c/J_c' = e^{h ((L_c - L_c') t + i pi (phi_c - phi_c'))} (all 64 ordered pairs, exact)",
  AllTrue[Flatten[Table[sameQ[Jexp[[c]]/Jexp[[cs]], Exp[hh ((Ls[[c]] - Ls[[cs]]) tt + I Pi (phs[[c]] - phs[[cs]]))]], {c, 8}, {cs, 8}]], TrueQ]];
check["A2: for Re h < 0 the modulus |J_c/J_c'| = e^{-pi (phi_c - phi_c') Im h} e^{-a (L_c - L_c') t} tends to 0 as t -> oo iff L_c > L_c' (64 pairs; the real part of the exponent, h = -a + i b)",
  AllTrue[Flatten[Table[Simplify[ComplexExpand[Re[(-aa + I bb) ((Ls[[c]] - Ls[[cs]]) tt + I Pi (phs[[c]] - phs[[cs]]))]] -
        (-aa (Ls[[c]] - Ls[[cs]]) tt - Pi bb (phs[[c]] - phs[[cs]]))] === 0, {c, 8}, {cs, 8}]], TrueQ]];

(* ======================================================================================================================== *)
idSection["A3  P_J, the strips, Omega"];
pjNeg = d12["PJnegativeWindow"];
check["A3: the stored window P_J n [-6, 0) is (1/3 Z u 1/4 Z) n [-6, 0) (recomputed), all real rationals",
  Sort[pjNeg] === Sort[Union[Table[-k/3, {k, 1, 18}], Table[-k/4, {k, 1, 24}]]] && AllTrue[pjNeg, Element[#, Rationals] &]];
check["A3: max(P_J n {Re h < 0}) = -1/4: P_J is real, its negative elements in Z/4 are <= -1/4 and those in Z/3 are <= -1/3, and -1/4 is in the stored window",
  MemberQ[pjNeg, -1/4] && Max[pjNeg] == -1/4 && -1/3 < -1/4];
aStar = loc["aStar"];
check["A3: a* = 17/621 (loc.m) < 1/11 (the peeling strip), and the identification strip E = {-17/621 < Re h < 0} lies in Omega (-1/4 < -17/621: no point of P_J)",
  aStar === 17/621 && aStar < 1/11 && -1/4 < -aStar];
check["A3: the strips are nested: E = (-17/621, 0) in the peeling strip (-1/11, 0) in the splitting strip (-1/4, 0) (split.m, tails.m, loc-b.m) in the tail strip (-1/4, 1/5) (tails.m)",
  -1/4 <= -1/11 <= -aStar && split["strip"]["splitting"] === {-1/4, 0} && tails["splittingStrip"] === {-1/4, 0} && tails["strip"] === {-1/4, 1/5} &&
   locb["strip"]["splitting"] === {-1/4, 0}];
control["A3: a fictitious resonance at h = -1/100 would lie in E (so A3 is not vacuous)", -aStar < -1/100 < 0];

(* ======================================================================================================================== *)
idSection["A4  the located-bound rate c_S(a) against 11 a (w5-loc, loc.m)"];
cand = loc["candidates"]; linesC = loc["cS"]["lines"];
check["A4: the stored lines of c_S are the candidates {rho_S(L), L - 199} (18 candidates: 199, the seven splits, interior break points, 210)",
  Sort[linesC] === Sort[{#[[2]], #[[1]] - 199} & /@ cand] && Length[cand] == 18];
cS[a_] := Min[#[[1]] + a #[[2]] & /@ linesC];
check["A4: a* = min over the candidates with L < 210 of rho_S(L)/(210 - L) = 17/621, attained only at L = S4 = 203 + 17/32",
  Min[(#[[2]]/(210 - #[[1]])) & /@ Select[cand, #[[1]] < 210 &]] == 17/621 && Select[cand, #[[1]] < 210 && #[[2]]/(210 - #[[1]]) == 17/621 &][[All, 1]] === {6513/32}];
check["A4: c_S(a) > 11 a for every a in [0, 17/621): every line r + (g - 11) a has r > 0 and r + (g - 11) 17/621 >= 0 (linear in a)",
  AllTrue[linesC, (#[[1]] > 0 && #[[1]] + (#[[2]] - 11) 17/621 >= 0) &]];
check["A4: min(c_S(a), 1) > 11 a on [0, 17/621) (1 - 11 a > 0 for a < 1/11), i.e. the peeling condition of (b) holds on all of E", 1 - 11 aStar > 0];
check["A4: c_S(a) = 17/96 + 145 a/32 on [0, 3/55] (the stored PL form; [0, a*] lies inside): the S_4 line is one of the 18 lines and every line is >= it at a = 0 and at a = 3/55 (linear); c_S(17/621) = 187/621 = 11 a*",
  MemberQ[linesC, {17/96, 145/32}] && AllTrue[linesC, (#[[1]] >= 17/96 && #[[1]] + #[[2]] (3/55) >= 17/96 + (145/32) (3/55)) &] && cS[17/621] == 187/621 &&
   187/621 == 11 17/621 && cS[0] == 17/96 && 17/621 < 3/55 && loc["cS"]["PL"]["c"][[1]] === {17/96, 145/32} && loc["cS"]["PL"]["x"][[1 ;; 2]] === {0, 3/55}];
control["A4: at a = 17/621 the strict inequality c_S(a) > 11 a fails (equality: a* is sharp for this bound)", ! (cS[17/621] > 11 17/621)];
control["A4: at a = 1/11 the peeling condition min(c, 1) > 11 a fails", ! (Min[cS[1/11], 1] > 1)];
check["A4: S_opt = (399/2, 602/3, 605/3, 405/2, 6513/32, 205, 3319/16) lies in the box B* of loc.m (on which a*(S) = 17/621 and the located bound is proved)",
  Module[{b = loc["box"], s = loc["Sopt"]}, s === {399/2, 602/3, 605/3, 405/2, 6513/32, 205, 3319/16} && AllTrue[Range[7], b["lo"][[#]] <= s[[#]] <= b["hi"][[#]] &]]];

(* ======================================================================================================================== *)
idSection["A5  R(q) M(h) = A^{-1}_pred(h) (81 entries), det R, R^{-1}, the poles of M in Re h < 0"];
RR = d12["R"]; MM = d12["M"]; AP = d12["AinvPred"]; Ri = d12["Rinv"];
tsub = {Gamma[c_ hh] :> gG[c], Gamma[hh] :> gG[1], HarmonicNumber[-1 - hh] :> hH};
diffRM = Expand[Together[(RR . MM - AP) /. tsub]];
check["A5: R . M - A^{-1}_pred = 0 identically in all 81 entries, with Gamma(c h), H_{-1-h}, z, q, pi as independent symbols",
  Dimensions[RR] == {9, 9} && Dimensions[MM] == {9, 9} && Dimensions[AP] == {9, 9} && AllTrue[Flatten[diffRM], # === 0 &]];
check["A5: the matrix M of d12.m equals those of LR8/b1 and LR8/b2 (e8-M.m), entry by entry (symbolic)",
  AllTrue[Flatten[Expand[Together[((MM - mB1["M"]) /. tsub)]]], # === 0 &] && AllTrue[Flatten[Expand[Together[((MM - mB2["M"]) /. tsub)]]], # === 0 &]];
check["A5: the identity is not trivial: every row of A^{-1}_pred and of M has a non-zero entry", AllTrue[Join[AP, MM] /. tsub, AnyTrue[Expand[#], # =!= 0 &] &]];
check["A5: det R = -4 q^210 (exact; R is entire in h and invertible for every h)", Expand[Det[RR] + 4 q^210] === 0 && Expand[d12["detR"] + 4 q^210] === 0];
check["A5: R . R^{-1} = 1 with R^{-1} the stored Laurent-polynomial matrix (entire in h)", Expand[Together[RR . Ri]] === IdentityMatrix[9]];
control["A5: M with one entry changed (row 2, column p7 multiplied by q) violates R . M = A^{-1}_pred",
  Module[{Mf = MapAt[q # &, MM, {2, 6}]}, AnyTrue[Flatten[Expand[Together[(RR . Mf - AP) /. tsub]]], # =!= 0 &]]];
control["A5: two rows of R exchanged violate R . M = A^{-1}_pred", AnyTrue[Flatten[Expand[Together[(RR[[{2, 1, 3, 4, 5, 6, 7, 8, 9}]] . MM - AP) /. tsub]]], # =!= 0 &]];
(* the special functions of M: Gamma(c h) with c in {1, 2, 3, 4} only in numerators (poles at (1/c) Z_{<0}, inside P_J), Gamma(-c h) with c in
   {2, 3, 4, 5} in numerators (poles at (1/c) Z_{>=0}, outside Re h < 0), Gamma(-h) only in denominators (1/Gamma(-h) entire), H_{-1-h}
   (poles at h in Z_{>=0}); 1/z = h/2 and q are entire *)
gArgs = Union[Cases[MM, Gamma[x_] :> x, Infinity]];
numGam = Union[Flatten[Cases[Numerator[#], Gamma[x_] :> x, {0, Infinity}] & /@ Flatten[Together /@ Flatten[MM]]]];
denGam = Union[Flatten[Cases[Denominator[#], Gamma[x_] :> x, {0, Infinity}] & /@ Flatten[Together /@ Flatten[MM]]]];
check["A5: the Gamma arguments of M are c h with c in {-5, -4, -3, -2, -1, 1, 2, 3, 4}; Gamma(-h) occurs only in denominators, the others only in numerators",
  Sort[gArgs] === Sort[{-5 hh, -4 hh, -3 hh, -2 hh, -hh, hh, 2 hh, 3 hh, 4 hh}] && denGam === {-hh} && Complement[numGam, {-5 hh, -4 hh, -3 hh, -2 hh, hh, 2 hh, 3 hh, 4 hh}] === {}];
check["A5: hence the poles of M (and of A^{-1}_pred = R M, R entire) in Re h < 0 lie in (Z u Z/2 u Z/3 u Z/4)_{<0} = P_J n {Re h < 0}: for c = 1, 2, 4, 4/c is an integer, so -n/c = -(4/c) n/4 is in Z/4; for c = 3, -n/3 is in Z/3 (all n >= 1)",
  Module[{cs = Cases[numGam, c_. hh :> c], hArgs = Union[Cases[MM, HarmonicNumber[x_] :> x, Infinity]]},
   SubsetQ[{1, 2, 3, 4}, Select[cs, # > 0 &]] && AllTrue[{1, 2, 4}, IntegerQ[4/#] &] && Length[cs] == Length[numGam] && hArgs === {-1 - hh} &&
    AllTrue[Flatten[Together /@ Flatten[MM]], FreeQ[Numerator[#], zz] &]]];

(* ======================================================================================================================== *)
idSection["A6  the algebra of the proofs of (b) and (c)"];
nS = Array[nn, 9]; mS = Array[mm, 9]; jS = Array[jj, 9]; jzS = Array[jjz, 9];
RemDef = nS . jzS - mS . jS;
check["A6: (N - M) . J = Rem - N . (J^Z - J) identically (T = N . J^Z, Rem = T - M . J)", Expand[(nS - mS) . jS - (RemDef - nS . (jzS - jS))] === 0];
check["A6: with N = M: A^{-1} = R . N = R . M = A^{-1}_pred and Pi = R . M . J^Z = A^{-1}_pred . J^Z (exact, from A5)", AllTrue[Flatten[diffRM], # === 0 &]];
check["A6: the exponent min(c_S(a), 1) - 11 a: every linear piece (the 18 lines and 1 - 11 a) is > 0 at a = 0 and >= 0 at a = 17/621, so it is > 0 on [0, 17/621)",
  AllTrue[Append[linesC, {1, 0}], (#[[1]] > 0 && #[[1]] + (#[[2]] - 11) 17/621 >= 0) &] && Min[cS[17/621], 1] - 11 17/621 == 0];
check["A6: (the fact used by the E8 analogue of rmk:E7Isharp) the column omega_C of M is W_b = -(c+_b + c-_b), a non-zero Laurent polynomial in q in every row (LR8/b1 e8-M.m)",
  AllTrue[Range[9], (Expand[mB1["W"][[#]]] =!= 0 && Expand[mB1["W"][[#]] + mB1["cPlus"][[#]] + mB1["cMinus"][[#]]] === 0) &] &&
   Expand[MM[[All, 9]] - mB1["W"]] === ConstantArray[0, 9]];

(* ======================================================================================================================== *)
idSection["A7  the label identifications (I1)-(I4): the certified records"];
recB = Global`pkgGet[ownRec[[1, 2]]]; recC = Global`pkgGet[ownRec[[2, 2]]];
check["A7: (I1) cubic E2&E1/p1 and (I2) quintic E4&E5/E5&E6 certified for all t >= 8 (data/ident-b.m CERTIFIED): rA + rB < 2 with margins " <>
   sciI[recB["I1"]["margin"]] <> " and " <> sciI[recB["I2"]["margin"]] <> ", the larger roots excluded, on the strips [200 + 7/64, 201 + 11/16], [201 + 5/32, 201 + 43/64]",
  recB["status"] === "CERTIFIED" && recB["I1"]["rA"] + recB["I1"]["rB"] < 2 && recB["I2"]["rA"] + recB["I2"]["rB"] < 2 && recB["I1"]["bigRootMargin"] > 0 &&
   recB["I2"]["bigRootMargin"] > 0 && recB["I1"]["strip"] === {12807/64, 3227/16} && recB["I2"]["strip"] === {6437/32, 12907/64}];
check["A7: (I4) quintic E6&E7/p7 certified for all t >= 8 (data/ident-c.m CERTIFIED): rA + rB < sqrt 2 (margin " <> sciI[recC["I4"]["marginSqrt2"]] <>
   "), the p7 big root excluded, on the strip [206, 207 + 7/16]; (I3) = w5-band's end matching, checked there",
  recC["status"] === "CERTIFIED" && (recC["I4"]["rA"] + recC["I4"]["rB"])^2 < 2 && recC["I4"]["bigRootLowerBound"] > 1 + recC["I4"]["rA"] &&
   recC["I4"]["strip"] === {206, 3319/16} && recC["I3check"]["dqrB"]^2 < 3 && recC["I3check"]["dhirB"]^2 < 3];
check["A7: w5-band's band.m statement (v) states (I3) for all t >= 8 (labels t_k of E5&E6 = v_{k+2} of E6&E7)",
  StringContainsQ[band["statements"]["v"], "(I3) t_k of E5&E6 = v_{k+2} of E6&E7 for all t >= 8"]];
check["A7: the canonical chart of LR8/b1 (e8-M.m charts) encodes (I1)-(I4) in b1's uniform form: the top label of the lower corner at each canonical slot equals the bottom label of the upper corner (A1: v+ -> v2, v- -> v3; A2, A3: t_k -> v_{k+2})",
  Module[{ch = mB1["charts"]},
   ch["E2&E1"] === {{"L", "s"}, {"+", "-"}} && ch["p1"][[1]] === {1, 2, 3} && ch["E4&E5"] === {{"L", "s"}, {"+", "-"}} && ch["E5&E6"][[1]] === {1, 2, 3} &&
    AllTrue[Range[3], ch["E6&E7"][[1]][[# + 1]] == ch["E5&E6"][[2]][[#]] + 2 &] && AllTrue[Range[4], ch["p7"][[1]][[# + 1]] == ch["E6&E7"][[2]][[#]] + 2 &]]];
control["A7: the encoding test is not vacuous: with the naive p7 bottom chart v_i <-> f_i (denying (I4)) the (I4) relation fails",
  ! AllTrue[Range[4], {1, 2, 3, 4, 5}[[# + 1]] == mB1["charts"]["E6&E7"][[2]][[#]] + 2 &]];
control["A7: with the naive E6&E7 bottom chart v_i <-> f_{i+1} (denying (I3)) the (I3) relation fails",
  ! AllTrue[Range[3], {1, 2, 3, 4}[[# + 1]] == mB1["charts"]["E5&E6"][[2]][[#]] + 2 &]];

(* ======================================================================================================================== *)
idSection["A8  the record data/ident.m"];
theoremText = "THEOREM E8-IDENT (the E8 analogue of lem:E6Iident / lem:E7Iident and eq:E6Iident).  G = 2I (E8), Z -> C^2/G the minimal resolution, nu = 1, " <>
   "h = hbar = 2/z, q = e^{i pi h}; X(t) = xi + t d, <alpha_j, xi> = -2 pi i marks_j/120, d = (2,1,1,2,1,1,1,3); W the wall-free tube of D2; " <>
   "P_J = (Z/3 u Z/4) \\ {0}; Omega = {Re h < 0} \\ P_J (open, connected).  " <>
   "(a) Peeling: if Re h < 0, D in C^9 and t_n -> oo with |sum_c D_c J_c(X(t_n))| = o(|J_p7(X(t_n))|), then D = 0.  " <>
   "(b) Identification: if E is a subset of {-1/11 < Re h < 0} with an accumulation point there and, for every h in E and every row b, " <>
   "|Rem_b(t; h)| <= K t^m e^{-c t} |kappa_C^h(X(t))| along some t_n -> oo with K, m >= 0 and c > 11 |Re h|, then N = M on Omega.  " <>
   "(c) Conclusion: the hypothesis of (b) holds for E = {-17/621 < Re h < 0} with m = 1 and c = c_{S_opt}(a) = 17/96 + 145 a/32 (a = -Re h), for all t >= 8. " <>
   "Hence N = M and A^{-1}(h) = R(q) M(h) = A^{-1}_pred(h) on Omega; the right-hand side is meromorphic on C and is the meromorphic continuation of A^{-1}; " <>
   "T_b = sum_c M_bc J^Z_c and Pi_m = sum_c (R M)_mc J^Z_c exactly on W for h in Omega, and for fixed X = X(t), t > 0, the first identity holds for all " <>
   "h in C outside a closed discrete set (T_b continued meromorphically as in D2 (e)).  Strips: identification -17/621 < Re h < 0, peeling -1/11 < Re h < 0, " <>
   "splitting -1/4 < Re h < 0, all in Omega (the largest point of P_J with Re h < 0 is -1/4).  Inputs and dependency chain: REPORT.txt sections 6-7.";
rec = <|"agent" -> "w5-ident (E8 workflow lr8d5, stage D part 2, D6)", "date" -> "18 Oct 2026", "script" -> "ident-a.wls", "tD" -> 8,
   "status" -> "pending",
   "theorem" -> theoremText,
   "peeling" -> <|"columns" -> cols, "levels" -> Ls, "phasesOverPi" -> phs, "levelGapToC" -> 11, "gapColumn" -> "p7", "JpOverKappaC" -> "z e^{h (11 t - i pi/2)}",
     "statement" -> "for Re h < 0, D in C^9 and t_n -> oo with |sum_c D_c J_c(X(t_n))| = o(|J_p7(X(t_n))|): D = 0"|>,
   "identification" -> <|"E" -> {-17/621, 0}, "m" -> 1, "c" -> "c_S(a) = 17/96 + 145 a/32 (S = S_opt in B*)", "peelingStrip" -> {-1/11, 0}, "splittingStrip" -> {-1/4, 0},
     "aStar" -> aStar, "PJmaxNegative" -> -1/4, "statement" -> "if for every h in E (accumulating in {-1/11 < Re h < 0}) and every row b, |Rem_b| <= K t^m e^{-c t} |kappa_C^h| along t_n -> oo with c > 11 |Re h|, then N = M on Omega"|>,
   "continuation" -> <|"RM" -> "R(q) M(h) = A^{-1}_pred(h), 81/81", "detR" -> -4 q^210, "polesInLeftHalfPlane" -> "in P_J only"|>,
   "labels" -> <|"I1" -> recB["I1"], "I2" -> recB["I2"], "I3" -> recC["I3check"], "I4" -> recC["I4"]|>,
   "chain" -> {"(1) LR8 p1 (Lemma P1), LR8 p3 (J^Z, Lemma P3.2), LR8D4 d12 (D1, D2): Pi = A^{-1} J^Z and T = N J^Z on W, A^{-1} = R(q) N, A^{-1} and N holomorphic on Omega; 'R is the ray matrix' rests on O2 (lem:E8Inorm), PL(a), PL(b) (LR8/pl), INPUT H-C3 (D-11), CERT (F, (0, 6]) and LR8C23 (classes canonical for t >= 3/2)",
     "(2) LR8 a1, a2, b1, b2 with LR8C1 (C1, t >= 5) and LR8C23 (C2, C3, t >= 5): the bookkeeping along the canonical strings in the canonical chart, M; R(q) M = A^{-1}_pred exactly (81/81)",
     "(3) LR8D4 D3 (local bounds, t >= 8, Tier S) with w5-band (the band and (I3)), w5-rep (representatives, canonical sheet), w5-rest (rest, tails), w5-split (splitting, -1/4 < Re h < 0): Rem_b = T_b - sum_c M_bc J_c split into local pieces with certified bounds; the chart labels used there are b1's canonical chart by (I1)-(I4)",
     "(4) w5-loc: |Rem_b| <= K'_b t e^{-c_S(a) t} |kappa_C^h| for t >= 8, -1/4 < Re h < 0, S in B*; c_S(a) > 11 a iff a < 17/621",
     "(5) w5-ident: (I1), (I2), (I4) certified for t >= 8 (ident-b, ident-c), (I3) from w5-band; (a) peeling, (b) identification, (c) conclusion: N = M on Omega, A^{-1} = R M = A^{-1}_pred on Omega and its meromorphic continuation"},
   "inputs" -> Join[Association[(#[[1]] -> #[[3]]) & /@ inputsA], Association[(#[[1]] -> idHash[#[[2]]]) & /@ ownRec]],
   "scripts" -> <|"ident-lib.wl" -> idHash[FileNameJoin[{idDir, "ident-lib.wl"}]], "ident-a.wls" -> idHash[FileNameJoin[{idDir, "ident-a.wls"}]],
     "ident-b.wls" -> idHash[FileNameJoin[{idDir, "ident-b.wls"}]], "ident-c.wls" -> idHash[FileNameJoin[{idDir, "ident-c.wls"}]],
     "ident-d.wls" -> idHash[FileNameJoin[{idDir, "ident-d.wls"}]], "d3qi-lib.wl" -> idHash[FileNameJoin[{idDir, "d3qi-lib.wl"}]],
     "d3qi-maj.wl" -> idHash[FileNameJoin[{idDir, "d3qi-maj.wl"}]]|>,
   "auditedLogs" -> Length[finalLogs] + Length[asmLogs],
   "note" -> "data/ident.m (agent w5-ident): the E8 identification A^{-1} = R M = A^{-1}_pred on Omega (lem:E6Iident for E8) and the label identifications (I1)-(I4) for all t >= 8; the proofs are in REPORT.txt; the finite facts are the checks of ident-a.wls, ident-b.wls, ident-c.wls (ident-d.wls is numerical sanity only)"|>;
outA = FileNameJoin[{idDir, "data", "ident.m"}];
rec["status"] = If[idAllOK[], "CERTIFIED", "FAILED"];
Global`pkgPut[rec, outA];
check["A8: data/ident.m written and read back (status " <> rec["status"] <> ")", Module[{r = Global`pkgGet[outA]}, r["status"] === rec["status"] && r["identification"]["aStar"] === 17/621]];
If[! idAllOK[], rec["status"] = "FAILED"; Global`pkgPut[rec, outA]];
Print["  wrote ", outA, " (", Global`pkgFileByteCount[outA], " bytes), status ", rec["status"], ", sha256 ", idHash[outA]];
idSummaryExit[];
