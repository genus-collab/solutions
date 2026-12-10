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
(* w8r-a.wls -- agent w5-rest (E8 workflow 5, D4): THE TAILS OF THE LOCAL MODELS (the E8 lem:E6Itails = Lemma D3-T of LR8D4/d3-asm re-checked),
   certified in exact arithmetic.  Models (LR8/a1): A1 v^2 - v = lambda; A2 v^3 - v^2 + lambda = 0; A3 v^4 - v^3 - lambda = 0; A4 v^5 - v^4 + lambda = 0;
   C lambda = (1 - w)(1 - Q3/w), w the upper root.  Densities w.r.t. dlog lambda: A1 W(v) = (v - 1)/(2v - 1) (root v), v/(2v - 1) (root 1 - v), the form
   dlog(v/(1 - v)) has -1/(2v - 1); A2 (1 - v)/(2 - 3v); A3 (v - 1)/(4v - 3); A4 (1 - v)/(4 - 5v) = (v - 1)/(5v - 4); C w_C = 2 lambda/(-w + Q3/w).
   T0 constants.  T1 A1 (E6/E7 verbatim; WIDE bottom |lambda| <= 7/50).  T2 A2 (E6/E7 verbatim incl. the WIDE top and the WIDE bottoms 1/8, 7/50).
   T3 A3: top |lambda| > 1; NEW WIDE top for every |lambda| > 27/256; bottom |lambda| <= 1/64 (LR8D4/d3-a3 e67-c constants reproduced); NEW WIDE bottom
      |lambda| <= 1/12 (< 27/256), needed by the rest lemma at the split S5 <= 206 - 3/8.
   T4 A4: top |lambda| > 1 and y >= 32 (LR8D4/d3-a4 d3a4-c C1); NEW WIDE top for every |lambda| > 256/3125; bottom |lambda| <= 1/64 (d3a4-c C2 reproduced);
      the critical disc and the off-critical density (d3a4-e E5 reproduced from the model alone).
   T5 C (re-check of LR8D4/d3-node N6).  T6 the consequence along horizontal rays, the strip (from the corner table), the top decay for the last run's
   integration by parts (A4 top tail; p7's PhiTop of data/local-p7-top.m).  T7 re-check against the agents' data files and logs of record.
   T8 numerical sanity (NOT a proof).  T9 data/tails.m.
   Controls: wrong orders, too-small radii, too-large ranges, a wrong constant must fail. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w8r-lib.wl"];
Print["w8r-a.wls   ", DateString[], "   (tails of the E8 local models; exact)   lib ", sha[myDir <> "w8r-lib.wl"], "   self ", sha[myDir <> "w8r-a.wls"]];

section["T0  constants and inputs"];
chk["T0: eB = 18317/10^6 >= e^{-4} (partial sum of e^4 exceeds 1/eB, all terms positive); dB = eB^2 >= e^{-8} >= delta for t >= 8", eBcertQ];
ctrl["T0: 18315/10^6 is not certified as an upper bound of e^{-4}", ! (expPartial[4, 80] > 10^6/18315)];
chk["T0: the inputs read here have their pinned sha256 (corner table, p7 data files, node chart, d3-a3/d3-a4 logs and frozen scripts of record)",
  pinsOK[{"corners", "p7", "p7top", "C", "e67c.log", "e67c.wls", "d3a4c.wls", "d3a4e.wls", "d3a4c.log", "d3a4e.log"}]];

(* ================================================================================================= *)
section["T1  the A1 model v^2 - v = lambda"];
Module[{W1, W2, w},
  W1 = lam/(v (2 v - 1)) /. lam -> v^2 - v;
  W2 = -lam/((1 - v) (2 v - 1)) /. lam -> v^2 - v;
  w = -1/(2 v - 1);
  chk["T1: implicit differentiation: dlog v/dlog lambda = (v - 1)/(2v - 1), dlog(1 - v)/dlog lambda = v/(2v - 1), their sum is 1",
   zeroQ[W1 - (v - 1)/(2 v - 1)] && zeroQ[W2 - v/(2 v - 1)] && zeroQ[W1 + W2 - 1]];
  chk["T1: the form dlog(v/(1 - v)) has density w = -1/(2v - 1), (2v - 1)^2 = 1 + 4 lambda, and per root W1 = (1 + w)/2, W2 = (1 - w)/2",
   zeroQ[W1 - W2 - w] && Expand[(2 v - 1)^2 - (1 + 4 (v^2 - v))] === 0 && zeroQ[W1 - (1 + w)/2] && zeroQ[W2 - (1 - w)/2]]];
chk["T1: |binom(-1/2, k)| = C(2k, k)/4^k for k = 1..60, ratio (2k + 1)/(2k + 2) < 1, value 1/2 at k = 1: |binom(-1/2, k)| <= 1/2 for all k >= 1",
  AllTrue[Range[60], Abs[Binomial[-1/2, #]] == Binomial[2 #, #]/4^# &] &&
   zeroQ[FunctionExpand[Binomial[-1/2, kk + 1]/Binomial[-1/2, kk]] - (-1/2 - kk)/(kk + 1)] && Abs[Binomial[-1/2, 1]] == 1/2];
chk["T1: |(1 + x)^(-1/2) - 1| <= |x|/(2 (1 - |x|)); with x = 4 lambda: the form |w -+ 1| <= 2|lambda|/(1 - 4|lambda|), per root |W - s| <= |lambda|/(1 - 4|lambda|) (bottom, |lambda| < 1/4)",
  zeroQ[Sum[xx^k/2, {k, 1, Infinity}] - xx/(2 (1 - xx))] && zeroQ[(4 yy)/(2 (1 - 4 yy)) - 2 yy/(1 - 4 yy)]];
Print["  T1 top (hand): |1 + 4 lambda| >= 4|lambda| - 1, so |w| <= (4|lambda| - 1)^(-1/2) and |W - 1/2| = |w|/2 <= (1/2)(4|lambda| - 1)^(-1/2) per root, for |lambda| > 1/4"];
chk["T1: orders: bottom y^(-1) (y/(1 - 4y)) = 1/(1 - 4y) non-decreasing on [0, 1/4) (order 1); top y^(1/2) (4y - 1)^(-1/2) = (4 - 1/y)^(-1/2) non-increasing on (1/4, oo) (order 1/2)",
  zeroQ[D[1/(1 - 4 yy), yy] - 4/(1 - 4 yy)^2] && zeroQ[D[(4 - 1/yy)^(-1/2), yy] + (1/2) (4 - 1/yy)^(-3/2)/yy^2]];
A1w = 1/(1 - 4 (7/50));
chk["T1 WIDE bottom: for |lambda| <= 7/50 the per-root bound is <= (25/11)|lambda| (1/(1 - 28/50) = 25/11), the form <= (50/11)|lambda|", A1w == 25/11];
ctrl["T1: order 1 at the top is false: y (4y - 1)^(-1/2) increases (value at y = 4 exceeds the value at y = 1)", 4 (15)^(-1/2) > 1 (3)^(-1/2)];

(* ================================================================================================= *)
section["T2  the A2 model v^3 - v^2 + lambda = 0"];
Module[{W},
  W = -lam/(v (3 v^2 - 2 v)) /. lam -> v^2 - v^3;
  chk["T2: implicit differentiation: dlog v/dlog lambda = (1 - v)/(2 - 3v); w - 1/3 = 1/(3 (2 - 3v)); w - 1/2 = v/(2 (2 - 3v))",
   zeroQ[W - (1 - v)/(2 - 3 v)] && zeroQ[(1 - v)/(2 - 3 v) - 1/3 - 1/(3 (2 - 3 v))] && zeroQ[(1 - v)/(2 - 3 v) - 1/2 - v/(2 (2 - 3 v))]]];
chk["T2 top: (R + 1/3)^3 - R^2 (R + 1) = R/3 + 1/27 >= 0, so |v| >= |lambda|^(1/3) - 1/3 and |w - 1/3| <= 1/(9 (|lambda|^(1/3) - 1)) for |lambda| > 1; order 1/3",
  Expand[(RR + 1/3)^3 - RR^2 (RR + 1) - (RR/3 + 1/27)] === 0 && Expand[3 (YY - 1/3) - 2 - (3 YY - 3)] === 0 && zeroQ[D[YY/(9 (YY - 1)), YY] + 1/(9 (YY - 1)^2)]];
a2Bottom[lam0_, mu0_, k1_, k2_] := Module[{c21, c22},
   c21 = k1/(1 - 3 k1 lam0); c22 = k2/(2 (2 - 3 k2 mu0));
   <|"bigSelf" -> ((1 - k1 lam0)^2 >= 1/k1), "bigContr" -> (2 lam0/(1 - k1 lam0)^3 < 1), "smallSelf" -> (1 - k2 mu0 >= 1/k2^2),
     "smallContr" -> ((mu0/2)^2 < (1 - k2 mu0)^3), "sep" -> (k1 lam0 + k2 mu0 < 1 && k2 mu0 < 1 && 3 k1 lam0 < 1 && 3 k2 mu0 < 2), "mu0" -> (mu0^2 >= lam0),
     "C21" -> c21, "C22" -> c22|>];
okKeys = {"bigSelf", "bigContr", "smallSelf", "smallContr", "sep", "mu0"};
Module[{r = a2Bottom[1/16, 1/4, 1235/1000, 12248/10000]},
  chk["T2 bottom (|lambda| <= 1/16): radii 1.235 (root near 1), 1.2248 (small roots): self-maps, contractions, disjoint discs", AllTrue[KeyTake[r, okKeys], TrueQ]];
  chk["T2 bottom: |w_1| <= " <> fmtQ[r["C21"]] <> " |lambda| <= 1.7 |lambda|;  |w - 1/2| <= " <> fmtQ[r["C22"]] <> " |lambda|^(1/2) <= 0.57 |lambda|^(1/2) (the E6 constants)",
   r["C21"] <= 17/10 && r["C22"] <= 57/100];
  C21E6 = 17/10; C22E6 = 57/100];
mu8 = sqrtHi[1/8];
Module[{r = a2Bottom[1/8, mu8, 8/5, 3/2]},
  chk["T2 WIDE bottom (|lambda| <= 1/8): radii 8/5, 3/2: self-maps, contractions, disjoint discs", AllTrue[KeyTake[r, okKeys], TrueQ]];
  C21w = rndUp[r["C21"], 6]; C22w = rndUp[r["C22"], 6];
  chk["T2 WIDE bottom: |w_1| <= C21w |lambda|, |w - 1/2| <= C22w |lambda|^(1/2), C21w = " <> fmtQ[C21w] <> ", C22w = " <> fmtQ[C22w], C21w >= r["C21"] && C22w >= r["C22"]];
  ctrl["T2 WIDE bottom: the small-root radius 13/10 fails the self-map at |lambda| = 1/8", ! TrueQ[a2Bottom[1/8, mu8, 8/5, 13/10]["smallSelf"]]]];
mu750 = sqrtHi[7/50];
Module[{r = a2Bottom[7/50, mu750, 9/5, 17/10]},
  chk["T2 WIDE2 bottom (|lambda| <= 7/50 < 4/27): radii 9/5, 17/10: self-maps, contractions, disjoint discs", AllTrue[KeyTake[r, okKeys], TrueQ] && 7/50 < 4/27];
  C21w2 = rndUp[r["C21"], 6]; C22w2 = rndUp[r["C22"], 6];
  chk["T2 WIDE2 bottom: |w_1| <= C21w2 |lambda|, |w - 1/2| <= C22w2 |lambda|^(1/2), C21w2 = " <> fmtQ[C21w2] <> ", C22w2 = " <> fmtQ[C22w2], C21w2 >= r["C21"] && C22w2 >= r["C22"]];
  ctrl["T2 WIDE2 bottom: the big-root radius 17/10 fails the self-map at |lambda| = 7/50", ! TrueQ[a2Bottom[7/50, mu750, 17/10, 17/10]["bigSelf"]]]];
chk["T2 WIDE top: lambda - 4/27 = -(v - 2/3)^2 (v + 1/3) for lambda = v^2 - v^3; w - 1/3 = -1/(9 (v - 2/3)); (1 + Y)^2 Y - Y^3 = Y + 2Y^2 > 0: |w - 1/3| <= D2tw(y) := (1/9)((4/3 + y^(1/3))/(y - 4/27))^(1/2) for every root, |lambda| = y > 4/27",
  Expand[(v^2 - v^3) - 4/27 + (v - 2/3)^2 (v + 1/3)] === 0 && zeroQ[(1 - v)/(2 - 3 v) - 1/3 + 1/(9 (v - 2/3))] && Expand[(1 + YY)^2 YY - YY^3 - (YY + 2 YY^2)] === 0];
chk["T2 WIDE top: order 1/3: y^(1/3) D2tw(y) = (1/9) f(y)^(1/2), f = ((4/3) y^(2/3) + y)/(y - 4/27), f'(y) = -((4/9) y^(2/3) + (32/243) y^(-1/3) + 4/27)/(y - 4/27)^2 < 0; D2tw(1/2) = " <>
   ToString[N[(1/9) Sqrt[(4/3 + (1/2)^(1/3))/(1/2 - 4/27)], 6]],
  zeroQ[D[((4/3) yy^(2/3) + yy)/(yy - 4/27), yy] + ((4/9) yy^(2/3) + (32/243) yy^(-1/3) + 4/27)/(yy - 4/27)^2]];
ctrl["T2: the small-root radius 1.19 is too small at |lambda| = 1/16 (threshold about 1.198)", ! TrueQ[a2Bottom[1/16, 1/4, 1235/1000, 119/100]["smallSelf"]]];

(* ================================================================================================= *)
section["T3  the A3 model v^4 - v^3 - lambda = 0 (LR8D4/d3-a3 e67-c re-checked; WIDE ranges new)"];
Module[{W},
  W = lam/(v (4 v^3 - 3 v^2)) /. lam -> v^4 - v^3;
  chk["T3: implicit differentiation: dlog v/dlog lambda = (v - 1)/(4v - 3); w - 1/4 = -1/(4 (4v - 3)) = -1/(16 (v - 3/4)); w - 1/3 = -v/(3 (4v - 3))",
   zeroQ[W - (v - 1)/(4 v - 3)] && zeroQ[(v - 1)/(4 v - 3) - 1/4 + 1/(4 (4 v - 3))] && zeroQ[(v - 1)/(4 v - 3) - 1/4 + 1/(16 (v - 3/4))] &&
    zeroQ[(v - 1)/(4 v - 3) - 1/3 + v/(3 (4 v - 3))]]];
chk["T3 top: (R + 1/4)^4 - R^3 (R + 1) = (3/8) R^2 + R/16 + 1/256 >= 0, so |v| >= |lambda|^(1/4) - 1/4 and |w - 1/4| <= 1/(16 (|lambda|^(1/4) - 1)) for |lambda| > 1; order 1/4",
  Expand[(RR + 1/4)^4 - RR^3 (RR + 1) - ((3/8) RR^2 + RR/16 + 1/256)] === 0 && Expand[4 (YY - 1/4) - 3 - (4 YY - 4)] === 0 && zeroQ[D[YY/(16 (YY - 1)), YY] + 1/(16 (YY - 1)^2)]];
(* WIDE top (new): lambda + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16); |v| < 1 + |lambda|^(1/4); |w - 1/4| = 1/(16 |v - 3/4|) *)
D3tw[yv_] := (1/16) Sqrt[((1 + yv^(1/4))^2 + (1 + yv^(1/4))/2 + 3/16)/(yv - 27/256)];
chk["T3 WIDE top: lambda + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16) for lambda = v^4 - v^3; (1 + Y)^3 Y - Y^4 = Y + 3Y^2 + 3Y^3 > 0, so |v| < 1 + |lambda|^(1/4) =: R; hence |v - 3/4|^2 >= (y - 27/256)/(R^2 + R/2 + 3/16) and |w - 1/4| <= D3tw(y) := (1/16)((R^2 + R/2 + 3/16)/(y - 27/256))^(1/2) for every root, y = |lambda| > 27/256",
  Expand[(v^4 - v^3) + 27/256 - (v - 3/4)^2 (v^2 + v/2 + 3/16)] === 0 && Expand[(1 + YY)^3 YY - YY^4 - (YY + 3 YY^2 + 3 YY^3)] === 0];
chk["T3 WIDE top: order 1/4: y^(1/4) D3tw(y) = (1/16) g(Y)^(1/2), Y = y^(1/4), g = (Y^4 + (5/2) Y^3 + (27/16) Y^2)/(Y^4 - 27/256); the numerator of g' is -(5/2) Y^6 - (27/8) Y^5 - (27/256)(4 Y^3 + (15/2) Y^2 + (27/8) Y) < 0: non-increasing on Y > (27/256)^(1/4); D3tw(1/2) = " <>
   ToString[N[D3tw[1/2], 6]] <> ", D3tw(1) = " <> ToString[N[D3tw[1], 6]],
  Module[{nn = YY^4 + (5/2) YY^3 + (27/16) YY^2, de = YY^4 - 27/256},
   Expand[((1 + YY)^2 + (1 + YY)/2 + 3/16) YY^2 - nn] === 0 &&
    Expand[D[nn, YY] de - nn D[de, YY] - (-(5/2) YY^6 - (27/8) YY^5 - (27/256) (4 YY^3 + (15/2) YY^2 + (27/8) YY))] === 0]];
a3Bottom[lam0_, mu0_, r1_, r3_] := <|"bigSelf" -> ((1 - r1 lam0)^3 >= 1/r1), "bigContr" -> (3 lam0/(1 - r1 lam0)^4 < 1),
   "smallSelf" -> (r3^3 (1 - r3 mu0) >= 1), "smallContr" -> ((mu0/3)^3 < (1 - r3 mu0)^4), "sep" -> (r3 mu0 < 1 && r1 lam0 + r3 mu0 < 1 && 4 r1 lam0 < 1 && 4 r3 mu0 < 3),
   "mu0" -> (mu0^3 >= lam0), "C1" -> r1/(1 - 4 r1 lam0), "C3" -> r3/(3 (3 - 4 r3 mu0))|>;
Module[{r = a3Bottom[1/64, 1/4, 11/10, 6/5]},
  chk["T3 bottom (|lambda| <= 1/64): 1 + lambda/v^3 contracts |v - 1| <= (11/10)|lambda| into itself; for each cube root z of -lambda, z (1 - v)^(-1/3) contracts |v| <= (6/5)|lambda|^(1/3) into itself; the small roots lie in disjoint sectors |arg v - arg z| < pi/6 (|v| < 1 gives |arg(1 - v)| < pi/2)",
   AllTrue[KeyTake[r, okKeys], TrueQ]];
  chk["T3 bottom: |w_1| <= (11/10)|lambda|/(1 - (44/10)|lambda|) <= (176/149)|lambda|, |w_k - 1/3| <= (2/9)|lambda|^(1/3): the d3-a3 (e67-c) constants are reproduced EXACTLY",
   r["C1"] == 176/149 && r["C3"] == 2/9];
  ctrl["T3 bottom: the small-root radius 11/10 fails the self-map", ! TrueQ[a3Bottom[1/64, 1/4, 11/10, 11/10]["smallSelf"]]]];
mu12 = rootHi[1/12, 3];
Module[{r = a3Bottom[1/12, mu12, 3/2, 3/2]},
  chk["T3 WIDE bottom (|lambda| <= 1/12 < 27/256, mu0 = " <> fmtQ[mu12] <> " >= 12^(-1/3)): radii 3/2 (root near 1), 3/2 (small roots): self-maps, contractions, disjoint discs and sectors, |4v - 3| > 0",
   AllTrue[KeyTake[r, okKeys], TrueQ] && 1/12 < 27/256];
  C1w3 = rndUp[r["C1"], 6]; C3w3 = rndUp[r["C3"], 6];
  chk["T3 WIDE bottom: |w_1| <= C1w3 |lambda|, |w_k - 1/3| <= C3w3 |lambda|^(1/3) with C1w3 = " <> fmtQ[C1w3] <> ", C3w3 = " <> fmtQ[C3w3], C1w3 >= r["C1"] && C3w3 >= r["C3"]];
  ctrl["T3 WIDE bottom: the small-root radius 13/10 fails the self-map at |lambda| = 1/12", ! TrueQ[a3Bottom[1/12, mu12, 3/2, 13/10]["smallSelf"]]];
  ctrl["T3 WIDE bottom: |lambda| <= 1/10 is too large for the big-root radius 3/2", ! TrueQ[a3Bottom[1/10, rootHi[1/10, 3], 3/2, 3/2]["bigSelf"]]]];
chk["T3: a fixed point of v = z (1 - v)^(-1/3) (z^3 = -lambda) or of v = 1 + lambda/v^3 is a root of v^4 - v^3 = lambda",
  zeroQ[(zz (1 - v)^(-1/3))^3 (1 - v) - zz^3] && zeroQ[(1 + lam/v^3 - v) /. lam -> v^4 - v^3]];
chk["T3: slopes of the corner form sum_i kappa_i dlog u_i, sum kappa_i = 0: top (all w -> 1/4) 0; bottom (one w -> 0, three -> 1/3) -kappa_big/3",
  Module[{k1 = a4s, k2 = b4s - a4s, k3 = c4s - b4s, k4 = -c4s}, Expand[k1 + k2 + k3 + k4] === 0 && Expand[(k2 + k3 + k4)/3 + k1/3] === 0]];

(* ================================================================================================= *)
section["T4  the A4 model v^5 - v^4 + lambda = 0 (LR8D4/d3-a4 d3a4-c, d3a4-e re-checked; WIDE top new)"];
Module[{W},
  W = -lam/(v (5 v^4 - 4 v^3)) /. lam -> v^4 - v^5;      (* (5v^4 - 4v^3) v' = -1 *)
  chk["T4: implicit differentiation: dlog v/dlog lambda = (1 - v)/(4 - 5v); w - 1/5 = 1/(5 (4 - 5v)) = -1/(25 (v - 4/5)); w - 1/4 = -v/(4 (5v - 4))",
   zeroQ[W - (1 - v)/(4 - 5 v)] && zeroQ[(1 - v)/(4 - 5 v) - 1/5 + 1/(25 (v - 4/5))] && zeroQ[(1 - v)/(4 - 5 v) - 1/4 + v/(4 (5 v - 4))]]];
chk["T4 top: (R + 1/5)^5 - R^4 (R + 1) = (2/5) R^3 + (2/25) R^2 + R/125 + 1/3125 >= 0: |v| >= y^(1/5) - 1/5, |w - 1/5| <= Dtop(y) = 1/(25 (y^(1/5) - 1)) for y > 1; y^(1/5) Dtop non-increasing; Dtop <= 2/(25 y^(1/5)) for y >= 32 (X/(X - 1) <= 2 for X = y^(1/5) >= 2)",
  Expand[(RR + 1/5)^5 - RR^4 (RR + 1) - ((2/5) RR^3 + (2/25) RR^2 + RR/125 + 1/3125)] === 0 && Expand[5 (YY - 1/5) - 4 - (5 YY - 5)] === 0 &&
   zeroQ[D[YY/(25 (YY - 1)), YY] + 1/(25 (YY - 1)^2)] && 32^(1/5) == 2 && Simplify[2/(2 - 1) == 2]];
D4tw[yv_] := (1/25) Sqrt[((1 + yv^(1/5))^3 + (3/5) (1 + yv^(1/5))^2 + (8/25) (1 + yv^(1/5)) + 16/125)/(yv - 256/3125)];
chk["T4 WIDE top: 256/3125 - lambda = (v - 4/5)^2 (v^3 + (3/5) v^2 + (8/25) v + 16/125) for lambda = v^4 - v^5; (1 + Y)^4 Y - Y^5 > 0 (every term of the difference positive), so |v| < 1 + |lambda|^(1/5) =: R; hence |w - 1/5| = 1/(25 |v - 4/5|) <= D4tw(y) := (1/25)((R^3 + (3/5)R^2 + (8/25)R + 16/125)/(y - 256/3125))^(1/2) for every root, y > 256/3125",
  Expand[256/3125 - (v^4 - v^5) - (v - 4/5)^2 (v^3 + (3/5) v^2 + (8/25) v + 16/125)] === 0 &&
   AllTrue[CoefficientList[Expand[(1 + YY)^4 YY - YY^5], YY], # >= 0 &] && Expand[(1 + YY)^4 YY - YY^5] =!= 0];
chk["T4 WIDE top: order 1/5: y^(1/5) D4tw(y) = (1/25) g(Y)^(1/2), Y = y^(1/5), g = Y^2 (R^3 + (3/5) R^2 + (8/25) R + 16/125)/(Y^5 - 256/3125), R = 1 + Y; the numerator of g' has only negative coefficients: non-increasing on Y > (256/3125)^(1/5); D4tw(1/2) = " <>
   ToString[N[D4tw[1/2], 6]] <> ", D4tw(1) = " <> ToString[N[D4tw[1], 6]],
  Module[{nn = Expand[YY^2 ((1 + YY)^3 + (3/5) (1 + YY)^2 + (8/25) (1 + YY) + 16/125)], de = YY^5 - 256/3125, nm},
   nm = Expand[D[nn, YY] de - nn D[de, YY]];
   AllTrue[CoefficientList[nm, YY], # <= 0 &] && nm =!= 0 && AllTrue[CoefficientList[nn, YY], # >= 0 &]]];
(* bottom (d3a4-c C2): big root v -> 1 - lambda/v^4 on |v - 1| <= (11/10)|lambda|; small roots v -> omega L (1 - v)^(-1/4) on |v| <= (6/5)|lambda|^(1/4) *)
a4Bottom[lam0_, q0_, r1_, r4_] := <|"q0" -> (q0^4 >= lam0), "bigSelf" -> ((1 - r1 lam0)^4 >= 1/r1), "bigContr" -> (4 lam0/(1 - r1 lam0)^5 < 1),
   "smallSelf" -> (r4^4 (1 - r4 q0) >= 1), "smallContr" -> ((q0/4)^4 < (1 - r4 q0)^5), "sep" -> (r4 q0 < 1 && r1 lam0 + r4 q0 < 1 && 5 r1 lam0 < 1 && 5 r4 q0 < 4),
   "C1" -> r1/(1 - 5 r1 lam0), "C4" -> r4/(4 (4 - 5 r4 q0))|>;
Module[{r = a4Bottom[1/64, 9/25, 11/10, 6/5]},
  chk["T4 bottom (|lambda| <= 1/64, q0 = 9/25 >= (1/64)^(1/4)): 1 - lambda/v^4 contracts |v - 1| <= (11/10)|lambda| into itself; each omega L (1 - v)^(-1/4) (L^4 = lambda) contracts |v| <= (6/5)|lambda|^(1/4) into itself; four disjoint sectors |arg v - arg(omega L)| < pi/8; with the big root all five roots",
   AllTrue[KeyTake[r, {"q0", "bigSelf", "bigContr", "smallSelf", "smallContr", "sep"}], TrueQ]];
  chk["T4 bottom: |w_B| <= (11/10)|lambda|/(1 - (11/2)|lambda|) <= (1408/1170)|lambda| (order 1) and |w_k - 1/4| <= (6/5)|lambda|^(1/4)/(4 (4 - 6 q0)) = (15/92)|lambda|^(1/4) (order 1/4): the d3a4-c constants are reproduced EXACTLY",
   r["C1"] == 1408/1170 && r["C4"] == 15/92];
  ctrl["T4 bottom: the big-root radius 1 (= 10/10) fails the self-map", ! TrueQ[a4Bottom[1/64, 9/25, 1, 6/5]["bigSelf"]]];
  ctrl["T4 bottom: |lambda| <= 1/8 breaks the small-root self-map for radius 6/5", ! TrueQ[a4Bottom[1/8, rootHi[1/8, 4], 11/10, 6/5]["smallSelf"]]]];
chk["T4: fixed points of v = omega L (1 - v)^(-1/4) (L^4 = lambda) and of v = 1 - lambda/v^4 are roots of v^5 - v^4 + lambda = 0",
  zeroQ[(zz (1 - v)^(-1/4))^4 (1 - v) - zz^4] && zeroQ[(1 - lam/v^4 - v) /. lam -> v^4 - v^5]];
(* the critical value lambdaS = 256/3125 (d3a4-b B4, d3a4-e E5 re-derived from the model alone): with d = v - 4/5 and mu = lambda - lambdaS,
   v^5 - v^4 + lambda = hDev(d) + mu, hDev(d) = d^2 (32/25 + (16/5) d + 3 d^2 + d^3) *)
hDevE = dd^2 (32/25 + (16/5) dd + 3 dd^2 + dd^3);
gLo[r_] := (32/25) r^2 - (16/5) r^3 - 3 r^4 - r^5; gHi[r_] := (32/25) r^2 + (16/5) r^3 + 3 r^4 + r^5;
khi = 32/25 + (16/5)/20 + 3/400 + 1/8000;
chk["T4 critical: v^5 - v^4 + lambda = hDev(v - 4/5) + (lambda - 256/3125), hDev(d) = d^2 (32/25 + (16/5) d + 3d^2 + d^3); gLo(r) <= |hDev(d)| <= gHi(r) for |d| = r",
  Expand[(vv^5 - vv^4 + lam) - ((hDevE /. dd -> vv - 4/5) + lam - 256/3125)] === 0];
chk["T4 critical: for |mu| <= 1/400: Rouche on |d| = 3/50 (gLo(3/50) = " <> ToString[N[gLo[3/50], 6]] <> " > 1/400, and the cubic factor of hDev has no zero in |d| < 3/50) gives exactly two roots with |d| < 3/50, both with |d| < 1/20 (gLo(1/20) = " <> ToString[N[gLo[1/20], 6]] <> " > 1/400, gLo increasing on [0, 1/5]); Rouche on |d| = 1/10 (gLo(1/10) > 1/400): the other three have |d| >= 1/10",
  gLo[3/50] > 1/400 && gLo[1/20] > 1/400 && gLo[1/10] > 1/400 && (16/5) (1/10) + 3/100 + 1/1000 < 32/25];
chk["T4 critical: gLo'(r) = r (64/25 - (48/5) r - 12 r^2 - 5 r^3) (identity); the bracket has a derivative with only non-positive coefficients (decreasing for r >= 0) and equals 3/25 > 0 at r = 1/5: gLo is increasing on [0, 1/5]",
  Module[{b = 64/25 - (48/5) rr - 12 rr^2 - 5 rr^3}, zeroQ[D[gLo[rr], rr] - rr b] && (b /. rr -> 1/5) == 3/25 && AllTrue[CoefficientList[Expand[D[b, rr]], rr], # <= 0 &]]];
r1off = 419/10000;
chk["T4 off-critical: gHi(419/10000) <= 1/400 and gHi increasing: for |lambda - 256/3125| >= 1/400 every root has |v - 4/5| >= 419/10000, so |w - 1/5| = 1/(25 |v - 4/5|) <= 400/419 (d3a4-e E5)",
  gHi[r1off] <= 1/400 && 1/(25 r1off) == 400/419];
ctrl["T4 off-critical: the radius 420/10000 does not satisfy gHi <= 1/400", ! (gHi[420/10000] <= 1/400)];
pairCoef = rootHi[khi, 2]/25;
chk["T4 near-critical: for |mu| <= 1/400 the pair (|d| < 1/20) has |mu| = |hDev(d)| <= khi |d|^2, khi = 32/25 + (16/5)/20 + 3/400 + 1/8000, so |w - 1/5| = 1/(25|d|) <= (khi^(1/2)/25) |mu|^(-1/2) <= " <> fmtQ[pairCoef] <> " |mu|^(-1/2) (integrable along every ray); the other three have |d| >= 1/10: |w - 1/5| <= 2/5",
  pairCoef^2 >= khi/625 && 1/(25/10) == 2/5];

(* ================================================================================================= *)
section["T5  the C model, the upper root of lambda = (1 - w)(1 - Q3/w) (re-check of LR8D4/d3-node N6)"];
chk["T5: lambda = 1 + Q3 - w - Q3/w; roots w and Q3/w; w dlambda/dw = D = -w + Q3/w; lambda - D = 1 + Q3 - 2 Q3/w; w + lambda = 1 + Q3 - Q3/w",
  Module[{la = (1 - w) (1 - q3/w)}, zeroQ[la - (1 + q3 - w - q3/w)] && zeroQ[w D[la, w] - (-w + q3/w)] && zeroQ[la - (-w + q3/w) - (1 + q3 - 2 q3/w)] && zeroQ[w + la - (1 + q3 - q3/w)]]];
numC[d_] := 1 + d + 2 d/(3 - d);
fG[u_, d_, n_] := Module[{x = u - n}, 2 u (1 + d + 2 d/x)/(x - d/x)];
fC[u_, d_] := fG[u, d, numC[d]];
Module[{xS, aS, bS, num = numC[dB], kt},
  chk["T5: f(u, d)/2 = (1 + d) + (a x + b)/(x^2 - d), x = u - num, a = 2d + num(1 + d), b = 2 d num + d(1 + d); d/dx of (a x + b)/(x^2 - d) = -(a x^2 + a d + 2 b x)/(x^2 - d)^2 < 0: f non-increasing in u",
   zeroQ[fG[uu, dd, nn]/2 - ((1 + dd) + ((2 dd + nn (1 + dd)) (uu - nn) + 2 dd nn + dd (1 + dd))/((uu - nn)^2 - dd))] &&
    zeroQ[D[(aS xS + bS)/(xS^2 - dd), xS] + (aS xS^2 + aS dd + 2 bS xS)/(xS^2 - dd)^2]];
  chk["T5: f is non-decreasing in d on [0, 1] (num' = 1 + 6/(3 - d)^2 > 0, a', b' > 0): sup over |lambda| >= 4, |Q3| <= dB is f(4, dB)",
   zeroQ[D[numC[dd], dd] - (1 + 6/(3 - dd)^2)] && zeroQ[D[2 dd + numC[dd] (1 + dd), dd] - (2 + numC[dd] + (1 + dd) D[numC[dd], dd])] &&
    zeroQ[D[2 dd numC[dd] + dd (1 + dd), dd] - (2 numC[dd] + 2 dd D[numC[dd], dd] + 1 + 2 dd)]];
  kt = fC[4, dB];
  Print["  num = ", N[num, 10], ";  sup |lambda| |w_C - 2| <= f(4, dB) = ", N[kt, 10]];
  chk["T5: for |lambda| >= 4 and |Q3| <= e^{-8}: |w + lambda| <= " <> ToString[N[num, 8]] <> " and |w_C - 2| <= f(4, dB)/|lambda| <= (67/25)/|lambda| (d3-node N6: 2.66876)", kt <= 67/25 && 4 - num > 0];
  KtC = kt;
  Module[{ww = -3, q = 1/10^4, la, wc},
   la = (1 - ww) (1 - q/ww); wc = 2 la/(-ww + q/ww);
   ctrl["T5: the constant 13/5 is too small: at w = -3, Q3 = 10^-4, |lambda| |w_C - 2| = " <> ToString[N[Abs[la] Abs[wc - 2], 8]] <> " > 13/5", Abs[la] Abs[wc - 2] > 13/5 && Abs[la] >= 4]]];

(* ================================================================================================= *)
section["T6  the consequence along horizontal rays; the strip; the top decay used by the last run"];
chk["T6: y^r D(y) non-increasing => D(y e^x) <= D(y) e^{-r x} (x >= 0); y^(-r) D(y) non-decreasing => D(y e^x) <= D(y) e^{r x} (x <= 0); then int_0^oo e^{(a - r) x} dx = 1/(r - a) (a < r), int_{-oo}^0 e^{(a + r) x} dx = 1/(r + a) (a > -r), a = Re h",
  Integrate[Exp[(aa - rr) xx], {xx, 0, Infinity}, Assumptions -> aa < rr] === 1/(rr - aa) &&
   Simplify[Integrate[Exp[(aa + rr) xx], {xx, -Infinity, 0}, Assumptions -> aa > -rr] - 1/(rr + aa)] === 0];
corners = loadPin["corners"]["corners"];
parsePuis[s_String] := ToExpression[StringReplace[s, {"(" -> "{", ")" -> "}"}]];
puis = Association[KeyValueMap[#1 -> parsePuis[#2["Puiseux"]] &, corners]];
modelOf = Association[KeyValueMap[#1 -> #2["model"] &, corners]];
Print["  Puiseux orders (bottom, top) from LR8/a1 e8-corners.m: ", puis, ";  models ", modelOf];
chk["T6: the corner table gives the orders: C (1, 1); A1 (1, 1/2) at E2&E1, E4&E5, p8; A2 (1/2, 1/3) at E5&E6, p1; A3 (1/3, 1/4) at E6&E7; A4 (1/4, 1/5) at p7",
  puis["C-"] == {1, 1} && puis["C+"] == {1, 1} && puis["E2&E1"] == {1, 1/2} && puis["E4&E5"] == {1, 1/2} && puis["p8"] == {1, 1/2} &&
   puis["p1"] == {1/2, 1/3} && puis["E5&E6"] == {1/2, 1/3} && puis["E6&E7"] == {1/3, 1/4} && puis["p7"] == {1/4, 1/5} &&
   modelOf["E6&E7"] === "A3" && modelOf["p7"] === "A4" && modelOf["p1"] === "A2"];
chk["T6: the orders of T1-T5 match the table: A1 bottom 1 (both roots; the root near 1 at order 1, its partner 1), top 1/2; A2 bottom 1 (root near 1) and 1/2, top 1/3; A3 bottom 1 and 1/3, top 1/4; A4 bottom 1 and 1/4, top 1/5; C top 1",
  Min[{1, 1}] == puis["E2&E1"][[1]] && Min[{1, 1/2}] == puis["p1"][[1]] && Min[{1, 1/3}] == puis["E6&E7"][[1]] && Min[{1, 1/4}] == puis["p7"][[1]]];
rTop = Min[Values[puis][[All, 2]]]; rBot = Min[Values[puis][[All, 1]]];
Print["  min top order ", rTop, ", min bottom order ", rBot, ": every tail integral converges for ", -rBot, " < Re h < ", rTop];
chk["T6: the strip of convergence of all E8 tail integrals is -1/4 < Re h < 1/5 (min bottom order 1/4 and min top order 1/5, both from A4 at p7); the splitting strip is -1/4 < Re h < 0, and it lies in Omega (max P_J n {Re h < 0} = -1/4 is not in the open strip)",
  rBot == 1/4 && rTop == 1/5 && -1/4 < -1/5 < 0];
ctrl["T6: with the E7 orders (no A4 corner: A1, A2, A3, C) the strip would be -1/3 < Re h < 1/4, different from E8's", Min[{1, 1, 1/2, 1/3}] == 1/3 && Min[{1, 1/2, 1/3, 1/4}] == 1/4 && {1/3, 1/4} =!= {rBot, rTop}];
(* the last run of B_p7 (to Re ell = +oo): the A4 top tail and p7's PhiTop decay at the order 1/5 *)
p7top = loadPin["p7top"];
Module[{pt = p7top["PhiTop"], kt = p7top["Ktop"]},
  chk["T6 last run: data/local-p7-top.m (status " <> p7top["status"] <> ") stores PhiTop(y, delta) = Ktop delta y^(-1/5), Ktop = " <> fmtQ[kt] <> " <= 0.73810352, valid for y >= 32 (Y0 = " <> ToString[p7top["Y0"]] <> ")",
   p7top["status"] === "CERTIFIED-LOCAL" && zeroQ[pt[yy, dd] - kt dd yy^(-1/5)] && kt <= 73810352/10^8 && p7top["Y0"] == 32];
  chk["T6 last run: y >= 32 contains every level >= 210 + 1/2 for every t >= 8 (e^{t/2} >= e^4 > 32); on it the A4 top density deviation is <= 2/(25 y^(1/5)) (T4) and |Phi_gamma| <= N(gamma) Ktop delta y^(-1/5): both decay at the order 1/5, so int_0^oo e^{(Re h - 1/5) x} dx = 1/(1/5 - Re h) <= 5 for Re h <= 0 (no factor 1/|Re h| in the by-parts step)",
   expBounds[4][[1]] > 32 && 1/(1/5 - 0) == 5]];

(* ================================================================================================= *)
section["T7  re-check against the agents' data files and logs of record (LR8D4/d3-a3 e67-c; d3-a4 d3a4-c, d3a4-e; d3-node N6)"];
logOK[file_, nPassExp_, nCtrlExp_] := Module[{txt = Global`pkgImport[file, "Text"], pl},
   pl = Length[StringCases[txt, RegularExpression["(?m)^PASS  "]]];
   <|"all" -> StringContainsQ[txt, "ALL CHECKS PASSED"], "nofail" -> ! StringContainsQ[txt, RegularExpression["(?m)^FAIL  "]], "pass" -> pl,
    "ctrl" -> Length[StringCases[txt, RegularExpression["(?m)^PASS  CONTROL detected"]]], "txt" -> txt, "ok" -> (pl == nPassExp)|>];
Module[{l = logOK[pinsLog["e67c.log"][[1]], 18, 3]},
  Print["  e67-c.log: PASS lines ", l["pass"], ", controls ", l["ctrl"]];
  chk["T7 d3-a3: the e67-c log of record passes (ALL CHECKS PASSED, 18 PASS lines = 15 checks + 3 controls, no FAIL line) and states C1 = 176/149, C3 = 2/9 (bottom |lam| <= 1/64), the top bound 1/(16 (|lam|^(1/4) - 1)) and the strip -1/3 < Re hbar < 1/4 of the A3 corner alone: = T3",
   l["all"] && l["nofail"] && l["pass"] == 18 && l["ctrl"] == 3 && StringContainsQ[l["txt"], "C1 = 176/149"] && StringContainsQ[l["txt"], "C3 = 2/9"] &&
    StringContainsQ[l["txt"], "1/(16 (|lam|^(1/4) - 1))"] && StringContainsQ[l["txt"], "-1/3 < Re hbar < 1/4"]]];
Module[{l = logOK[pinsLog["d3a4c.log"][[1]], 16, 3]},
  Print["  d3a4-c.log: PASS lines ", l["pass"], ", controls ", l["ctrl"]];
  chk["T7 d3-a4: the d3a4-c log of record passes (16 PASS lines = 13 + 3 controls) and states 1408/1170, 15/92, Dtop = 1/(25 (y^{1/5} - 1)), 2/(25 y^{1/5}) for y >= 32 and the strip -1/4 < Re hbar < 1/5: = T4 and T6",
   l["all"] && l["nofail"] && l["pass"] == 16 && l["ctrl"] == 3 && StringContainsQ[l["txt"], "1408/1170"] && StringContainsQ[l["txt"], "15/92"] &&
    StringContainsQ[l["txt"], "1/(25 (y^{1/5} - 1))"] && StringContainsQ[l["txt"], "2/(25 y^{1/5}) for y >= 32"] && StringContainsQ[l["txt"], "-1/4 < Re hbar < 1/5"]]];
Module[{l = logOK[pinsLog["d3a4e.log"][[1]], 22, 7], dens = p7top["density"]},
  Print["  d3a4-e.log: PASS lines ", l["pass"], ", controls ", l["ctrl"]];
  chk["T7 d3-a4: the d3a4-e log of record passes (22 PASS lines = 15 + 7 controls) and prints the sha256 acc8a8b3... of data/local-p7-top.m, which is the pinned file",
   l["all"] && l["nofail"] && l["pass"] == 22 && l["ctrl"] == 7 && StringContainsQ[l["txt"], pins["p7top"][[2]]]];
  chk["T7 d3-a4: the stored densities of local-p7-top.m equal T4's: offCritical = 400/419 (region |lam - lamS| >= 1/400), nearCriticalOthers = 2/5, nearCriticalPairCoef = " <>
    fmtQ[dens["nearCriticalPairCoef"]] <> " >= khi^(1/2)/25",
   dens["offCritical"] == 400/419 && dens["nearCriticalOthers"] == 2/5 && dens["nearCriticalPairCoef"]^2 >= khi/625 && StringContainsQ[dens["offCriticalRegion"], "1/400"]]];
Module[{c = loadPin["C"]},
  chk["T7 d3-node: local-C.m (status " <> c["status"] <> ") states the C model tail |w_C - 2| <= (67/25)/|lambda| for |lambda| >= 4; its certified constant Kt = " <> ToString[N[c["tails"]["Kt"], 8]] <> " agrees with T5's f(4, dB) = " <> ToString[N[KtC, 8]] <> " to 10^-4 (both <= 67/25)",
   c["status"] === "CERTIFIED-LOCAL" && StringContainsQ[c["tails"]["C model top"], "(67/25)/|lambda|"] && c["tails"]["Kt"] <= 67/25 && Abs[c["tails"]["Kt"] - KtC] < 10^-4]];
Print["  (the frozen scripts of record behind these logs, e67-c.wls 5bcf866b, d3a4-c.wls 8efd9ef5, d3a4-e.wls d9759b67, are pinned in T0)"];
Module[{bad = logOK[pinsLog["e67c.log"][[1]], 18, 3]},
  ctrl["T7: a wrong constant is detected: the e67-c log does not state 176/150", ! StringContainsQ[bad["txt"], "176/150"]]];

(* ================================================================================================= *)
section["T8  numerical sanity (NOT part of the proof): the bounds at sample points"];
Module[{ok = True, worst = <||>, upd, phis = Range[0, 2 Pi - 1/10, Pi/7]},
  upd[k_, x_] := (worst[k] = Max[Lookup[worst, k, 0], x]);
  Do[Module[{lam = R0 Exp[I ph], rts, w},
     rts = vv /. NSolve[vv^2 - vv - lam == 0, vv, WorkingPrecision -> 40];
     If[R0 < 1/4,
      Module[{big = First[MaximalBy[rts, Abs]], b = R0/(1 - 4 R0)}, w = (big - 1)/(2 big - 1); upd["A1 bottom", Abs[w]/b]; ok = ok && Abs[w] <= b],
      Module[{b = (1/2) (4 R0 - 1)^(-1/2)}, Do[w = (x - 1)/(2 x - 1); upd["A1 top", Abs[w - 1/2]/b]; ok = ok && Abs[w - 1/2] <= b, {x, rts}]]]],
   {R0, {10^-6, 10^-3, 1/20, 7/50, 1/5, 3/10, 1, 10, 10^4}}, {ph, phis}];
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^3 - vv^2 + lam == 0, vv, WorkingPrecision -> 40]; ws = (1 - rts)/(2 - 3 rts);
     If[R0 > 1, Module[{b = 1/(9 (R0^(1/3) - 1))}, upd["A2 top", Max[Abs[ws - 1/3]]/b]; ok = ok && Max[Abs[ws - 1/3]] <= b]];
     If[R0 > 4/27, Module[{b = (1/9) Sqrt[(4/3 + R0^(1/3))/(R0 - 4/27)]}, upd["A2 top wide", Max[Abs[ws - 1/3]]/b]; ok = ok && Max[Abs[ws - 1/3]] <= b]];
     If[R0 <= 7/50, Module[{big = First[MinimalBy[rts, Abs[# - 1] &]], sm, c1, c2},
        sm = DeleteCases[rts, big]; {c1, c2} = Which[R0 <= 1/16, {C21E6, C22E6}, R0 <= 1/8, {C21w, C22w}, True, {C21w2, C22w2}];
        upd["A2 bottom big", Abs[(1 - big)/(2 - 3 big)]/(c1 R0)]; upd["A2 bottom small", Max[Abs[(1 - sm)/(2 - 3 sm) - 1/2]]/(c2 Sqrt[R0])];
        ok = ok && Abs[(1 - big)/(2 - 3 big)] <= c1 R0 && Max[Abs[(1 - sm)/(2 - 3 sm) - 1/2]] <= c2 Sqrt[R0]]]],
   {R0, {10^-8, 10^-4, 1/100, 1/16, 1/10, 1/8, 7/50, 1/5, 1/2, 1, 2, 10, 10^3, 10^6}}, {ph, phis}];
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^4 - vv^3 - lam == 0, vv, WorkingPrecision -> 40]; ws = (rts - 1)/(4 rts - 3);
     If[R0 > 1, Module[{b = 1/(16 (R0^(1/4) - 1))}, upd["A3 top", Max[Abs[ws - 1/4]]/b]; ok = ok && Max[Abs[ws - 1/4]] <= b]];
     If[R0 > 27/256, Module[{b = N[D3tw[R0], 40]}, upd["A3 top wide", Max[Abs[ws - 1/4]]/b]; ok = ok && Max[Abs[ws - 1/4]] <= b]];
     If[R0 <= 1/12, Module[{big = First[MinimalBy[rts, Abs[# - 1] &]], sm, c1, c3},
        sm = DeleteCases[rts, big]; {c1, c3} = If[R0 <= 1/64, {176/149, 2/9}, {C1w3, C3w3}];
        upd[If[R0 <= 1/64, "A3 bottom big", "A3 wide bottom big"], Abs[(big - 1)/(4 big - 3)]/(c1 R0)];
        upd[If[R0 <= 1/64, "A3 bottom small", "A3 wide bottom small"], Max[Abs[(sm - 1)/(4 sm - 3) - 1/3]]/(c3 R0^(1/3))];
        ok = ok && Abs[(big - 1)/(4 big - 3)] <= c1 R0 && Max[Abs[(sm - 1)/(4 sm - 3) - 1/3]] <= c3 R0^(1/3)]]],
   {R0, {10^-8, 10^-4, 1/100, 1/64, 1/30, 1/20, 1/12, 1/8, 1/2, 1, 2, 10, 10^3, 10^6}}, {ph, phis}];
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^5 - vv^4 + lam == 0, vv, WorkingPrecision -> 40]; ws = (1 - rts)/(4 - 5 rts);
     If[R0 > 1, Module[{b = 1/(25 (R0^(1/5) - 1))}, upd["A4 top", Max[Abs[ws - 1/5]]/b]; ok = ok && Max[Abs[ws - 1/5]] <= b]];
     If[R0 > 256/3125, Module[{b = N[D4tw[R0], 40]}, upd["A4 top wide", Max[Abs[ws - 1/5]]/b]; ok = ok && Max[Abs[ws - 1/5]] <= b]];
     If[Abs[lam - 256/3125] >= 1/400, Module[{b = 400/419}, upd["A4 off-critical", Max[Abs[ws - 1/5]]/b]; ok = ok && Max[Abs[ws - 1/5]] <= b]];
     If[R0 <= 1/64, Module[{big = First[MinimalBy[rts, Abs[# - 1] &]], sm},
        sm = DeleteCases[rts, big];
        upd["A4 bottom big", Abs[(1 - big)/(4 - 5 big)]/(1408/1170 R0)]; upd["A4 bottom small", Max[Abs[(1 - sm)/(4 - 5 sm) - 1/4]]/(15/92 R0^(1/4))];
        ok = ok && Abs[(1 - big)/(4 - 5 big)] <= 1408/1170 R0 && Max[Abs[(1 - sm)/(4 - 5 sm) - 1/4]] <= 15/92 R0^(1/4)]]],
   {R0, {10^-8, 10^-4, 1/100, 1/64, 1/20, 2/25, 1/10, 1/2, 1, 2, 32, 10^3, 10^6}}, {ph, phis}];
  Do[Module[{lam = 256/3125 + R0 Exp[I ph], rts, ws, pr},
     rts = vv /. NSolve[vv^5 - vv^4 + lam == 0, vv, WorkingPrecision -> 40]; ws = (1 - rts)/(4 - 5 rts);
     pr = TakeSmallestBy[rts, Abs[# - 4/5] &, 2];
     upd["A4 near-critical pair", Max[Abs[(1 - pr)/(4 - 5 pr) - 1/5]]/(pairCoef R0^(-1/2))];
     ok = ok && Max[Abs[(1 - pr)/(4 - 5 pr) - 1/5]] <= pairCoef R0^(-1/2) && Max[Abs[(1 - Complement[rts, pr])/(4 - 5 Complement[rts, pr]) - 1/5]] <= 2/5],
   {R0, {10^-6, 10^-4, 1/1000, 1/400}}, {ph, phis}];
  Do[Module[{q3 = N[Exp[-tq + I Pi/10], 40], lam = R0 Exp[I ph], rts, w, wc},
     rts = ww /. NSolve[(1 - ww) (1 - q3/ww) - lam == 0, ww, WorkingPrecision -> 40];
     w = First[MaximalBy[rts, Abs]]; wc = 2 lam/(-w + q3/w);
     upd["C top", Abs[wc - 2] R0/(67/25)]; ok = ok && Abs[wc - 2] <= (67/25)/R0],
   {R0, {4, 5, 10, 100, 10^5}}, {ph, phis}, {tq, {8, 12}}];
  Print["  max ratio observed/bound: ", N[worst, 4]];
  chk["T8 (sanity): every bound holds at every sample point", TrueQ[ok]];
  chk["T8 (sanity): non-vacuity: every bound is reached to within a factor 4 somewhere (max ratio >= 1/4 for each)", AllTrue[Values[worst], # >= 1/4 &]]];

(* ================================================================================================= *)
section["T9  data/tails.m (written only if every check so far passed; otherwise a file marked FAILED)"];
Module[{st = If[nFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED", "FAILED"], out},
  out = <|"status" -> st,
    "note" -> "agent w5-rest, w8r-a.wls (18 Oct 2026): the tails of the E8 local models (the E8 lem:E6Itails; LR8D4/d3-asm Lemma D3-T re-checked). D(y) bounds the deviation of a root density dlog v/dlog lambda from its tropical slope at |lambda| = y; consequence: |int over the horizontal ray from ell0 to the end of e^{h ell} N (density - slope) d ell| <= |e^{h ell0}| |N| D(|lambda(ell0)|)/(r - Re h) at the top, /(r + Re h) at the bottom (r the order). WIDE ranges: A1 bottom 7/50, A2 bottom 7/50 and top > 4/27, A3 bottom 1/12 and top > 27/256, A4 top > 256/3125.",
    "A1" -> <|"model" -> "v^2 - v = lambda (lambda* = -1/4)", "density" -> "(v - 1)/(2v - 1) for v, v/(2v - 1) for 1 - v; the form dlog(v/(1 - v)) has -1/(2v - 1)",
       "bottom" -> <|"range" -> "|lambda| < 1/4", "perRoot" -> Function[yy, yy/(1 - 4 yy)], "form" -> Function[yy, 2 yy/(1 - 4 yy)], "order" -> 1, "wide" -> "|lambda| <= 7/50: perRoot <= (25/11) y", "slopes" -> "0 (root near 1), 1 (partner)"|>,
       "top" -> <|"range" -> "|lambda| > 1/4", "perRoot" -> Function[yy, (1/2) (4 yy - 1)^(-1/2)], "form" -> Function[yy, (4 yy - 1)^(-1/2)], "order" -> 1/2, "slopes" -> "1/2, 1/2"|>|>,
    "A2" -> <|"model" -> "v^3 - v^2 + lambda = 0 (lambda* = 4/27)", "density" -> "(1 - v)/(2 - 3v)",
       "top" -> <|"range" -> "|lambda| > 1", "perRoot" -> Function[yy, 1/(9 (yy^(1/3) - 1))], "order" -> 1/3, "slopes" -> "1/3 each"|>,
       "topWide" -> <|"range" -> "|lambda| > 4/27", "perRoot" -> Function[yy, (1/9) ((4/3 + yy^(1/3))/(yy - 4/27))^(1/2)], "order" -> 1/3|>,
       "bottomE6" -> <|"range" -> "|lambda| <= 1/16", "bigRoot" -> Function[yy, Evaluate[C21E6 yy]], "smallRoots" -> Function[yy, Evaluate[C22E6 yy^(1/2)]], "orders" -> {1, 1/2}|>,
       "bottomWide" -> <|"range" -> "|lambda| <= 1/8", "bigRoot" -> Function[yy, Evaluate[C21w yy]], "smallRoots" -> Function[yy, Evaluate[C22w yy^(1/2)]], "orders" -> {1, 1/2}|>,
       "bottomWide2" -> <|"range" -> "|lambda| <= 7/50 (< 4/27)", "bigRoot" -> Function[yy, Evaluate[C21w2 yy]], "smallRoots" -> Function[yy, Evaluate[C22w2 yy^(1/2)]], "orders" -> {1, 1/2}|>|>,
    "A3" -> <|"model" -> "v^4 - v^3 - lambda = 0 (lambda* = -27/256)", "density" -> "(v - 1)/(4v - 3)",
       "top" -> <|"range" -> "|lambda| > 1", "perRoot" -> Function[yy, 1/(16 (yy^(1/4) - 1))], "order" -> 1/4|>,
       "topWide" -> <|"range" -> "|lambda| > 27/256", "perRoot" -> Function[yy, (1/16) Sqrt[((1 + yy^(1/4))^2 + (1 + yy^(1/4))/2 + 3/16)/(yy - 27/256)]], "order" -> 1/4|>,
       "bottom" -> <|"range" -> "|lambda| <= 1/64", "bigRoot" -> Function[yy, 176/149 yy], "smallRoots" -> Function[yy, 2/9 yy^(1/3)], "orders" -> {1, 1/3}|>,
       "bottomWide" -> <|"range" -> "|lambda| <= 1/12 (< 27/256)", "bigRoot" -> Function[yy, Evaluate[C1w3 yy]], "smallRoots" -> Function[yy, Evaluate[C3w3 yy^(1/3)]], "orders" -> {1, 1/3}|>,
       "cornerFormSlopes" -> "top 0; bottom -kappa_big/3"|>,
    "A4" -> <|"model" -> "v^5 - v^4 + lambda = 0 (lambdaS = 256/3125)", "density" -> "(1 - v)/(4 - 5v); w - 1/5 = -1/(25 (v - 4/5))",
       "top" -> <|"range" -> "|lambda| > 1", "perRoot" -> Function[yy, 1/(25 (yy^(1/5) - 1))], "order" -> 1/5, "y>=32" -> Function[yy, 2/(25 yy^(1/5))]|>,
       "topWide" -> <|"range" -> "|lambda| > 256/3125", "perRoot" -> Function[yy, (1/25) Sqrt[((1 + yy^(1/5))^3 + (3/5) (1 + yy^(1/5))^2 + (8/25) (1 + yy^(1/5)) + 16/125)/(yy - 256/3125)]], "order" -> 1/5|>,
       "bottom" -> <|"range" -> "|lambda| <= 1/64", "bigRoot" -> Function[yy, 1408/1170 yy], "smallRoots" -> Function[yy, 15/92 yy^(1/4)], "orders" -> {1, 1/4}|>,
       "critical" -> <|"offCritical" -> {"|lambda - 256/3125| >= 1/400", 400/419}, "pair" -> {"|mu| <= 1/400", pairCoef, "times |mu|^(-1/2)"}, "others" -> 2/5|>,
       "cornerFormSlopes" -> "top 0; bottom -c_B/4"|>,
    "C" -> <|"model" -> "lambda = (1 - w)(1 - Q3/w), w the upper root, |Q3| <= e^{-8}", "density" -> "w_C = dlog(w^2/Q3)/dlog lambda = 2 lambda/(-w + Q3/w)",
       "top" -> <|"range" -> "|lambda| >= 4", "D" -> Function[yy, (67/25)/yy], "certifiedConstant" -> KtC, "order" -> 1, "slope" -> 2|>|>,
    "strip" -> {-1/4, 1/5}, "splittingStrip" -> {-1/4, 0}, "puiseux" -> puis,
    "lastRun" -> <|"A4top" -> "|w - 1/5| <= 2/(25 y^(1/5)) for y >= 32", "PhiTop" -> p7top["PhiTop"], "Ktop" -> p7top["Ktop"], "region" -> "y >= 32 (every level >= 210 + 1/2, t >= 8)"|>,
    "scripts" -> <|"w8r-lib.wl" -> sha[myDir <> "w8r-lib.wl"], "w8r-a.wls" -> sha[myDir <> "w8r-a.wls"]|>,
    "inputs" -> Association[(# -> pins[#][[2]]) & /@ {"corners", "p7", "p7top", "C"}]|>;
  Global`pkgPut[out, myDir <> "data/tails.m"];
  Print["  written data/tails.m with status ", st, "   sha256 ", sha[myDir <> "data/tails.m"]];
  chk["T9: data/tails.m written and re-read (status CERTIFIED, strip {-1/4, 1/5})", Module[{b = Global`pkgGet[myDir <> "data/tails.m"]}, b["status"] === "CERTIFIED" && b["strip"] === {-1/4, 1/5}]]];

summaryExit[];
