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
(* w8r-b.wls -- agent w5-rest (E8 workflow 5, D4): THE REST (the E8 lem:E6Irest), exact and structural part.
   B0  inputs (pinned).
   B1  the tail rates r_A(L), L >= 199, exact piecewise-linear with exact break points: base L - 199; cubic {2,1} (E2&E1 200 A1, p1 204 A2);
       quintic {4,5,6,7} (E4&E5 201 A1, E5&E6 203 A2, E6&E7 206 A3, p7 210 A4); quadratic {8} (p8 202 A1); an independent construction from the corner
       table (Puiseux order at the adjacent end x distance to the adjacent corner level) must agree on a grid containing every break point.
   B2  regions, the Tier S windows of LR8D4/d3-asm (data/d8asm-a.m), the MARGIN conditions under which the tails of w8r-a apply to the other arms at the
       region boundaries (certified exactly from the chart formulas and the certified chart constants, with controls), the admissible set W*.
   B3  coverage: in every region every other arm is read, at every level, in a Tier S usable chart or in the band (as functions of S); the corner
       chart of every region is usable on it; the base part by N2 (c).
   B4  the rest rate of every region; the extra (chart) terms of every chart used for an other arm and of the invariant roots of the corner arm; exact
       PL domination of every extra term by a tail rate of an other arm (or of the base) of the same region; controls (handovers moved too far).
   B5  B_C: on BOTH event files of LR8 (b1, b2): the starts at C carry alpha_3; every C-turn is preceded by a downward and followed by an upward passage
       of E2&E1 in the gap equal to its lift and maps gamma to s3 gamma (the two legs and the two connectors on S0 coincide); no other event at C.
   B6  symbolic identities: the split form (base coefficient gamma_3/30) for all 120 positive roots; the corner/rest decomposition at the seven isolated
       corners; the formula for eps; the per-root chart formulas (p8, p1, E2&E1, E4&E5, E5&E6, E6&E7) and their derivatives.
   B7  tropical slopes: per-root slope tables from the corner table; the rest slope is constant on every region.
   B8  E6&E7 as a rest chart on [204 + 1/2, S5]: the monomial rates of the stored tri-poly majorants (Theta, S - 1, c1, c2, mu - 1, vB - 1) dominate
       r_quintic (the Phi terms by implicit differentiation); the A3 WIDE bottom at the points (margin S5 <= 206 - 5/16).
   B9  the C-piece boundary term at S0 (E7 F5): rate 200 - S0.
   B10 data/rest.m.
   Controls: a wrong rate, margins moved past the certified thresholds, handovers moved too far, a corrupted C-turn, a wrong decomposition, a wrong split
   coefficient, a too-small band. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w8r-lib.wl"];
Print["w8r-b.wls   ", DateString[], "   (the E8 rest: rates, regions, margins, coverage, domination, B_C, identities; exact)   lib ", sha[myDir <> "w8r-lib.wl"], "   self ", sha[myDir <> "w8r-b.wls"]];

(* ================================================================================================= *)
section["B0  inputs"];
chk["B0: every input has its pinned sha256 (BRIEF-LR8D5 1.6)", pinsOK[{"corners", "asm", "E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7", "base", "C", "ev1", "ev2", "group"}]];
tailsFile = myDir <> "data/tails.m";
Print["  data/tails.m sha256 ", sha[tailsFile]];
tails = Global`pkgGet[tailsFile];
chk["B0: data/tails.m (w8r-a) has status CERTIFIED and the strip {-1/4, 1/5}", tails["status"] === "CERTIFIED" && tails["strip"] === {-1/4, 1/5}];
major2File = myDir <> "data/major2.m";
Print["  data/major2.m sha256 ", sha[major2File]];
major2 = Global`pkgGet[major2File];
chk["B0: data/major2.m (w8r-c, MAJOR-2) has status CERTIFIED (|zeta| >= 3/4 along every C piece)", major2["status"] === "CERTIFIED" && major2["rhoMin"] === 3/4];
(* the sibling records of the same workflow that discharge the two hypotheses (not inputs of the inequalities below; bound by sha256 and checked) *)
lr8d5 = StringReplace[myDir, "w5-rest/" ~~ EndOfString -> ""];
sibRep = {lr8d5 <> "w5-rep/data/rep.m", "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"};
sibBand = {lr8d5 <> "w5-band/data/band.m", "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"};
Print["  sibling records: rep.m ", sha[sibRep[[1]]], ";  band.m ", sha[sibBand[[1]]]];
chk["B0: the sibling records have their pinned sha256 (w5-rep data/rep.m, w5-band data/band.m)", sha[sibRep[[1]]] === sibRep[[2]] && sha[sibBand[[1]]] === sibBand[[2]]];
repRec = Global`pkgGet[sibRep[[1]]]; bandRec = Global`pkgGet[sibBand[[1]]];
chk["B0: H-sheet is discharged by w5-rep (rep.m status CERTIFIED; canonical-sheet conditions of its section 4.3 all True; |w3| >= (7/10) e^{-t/2} on the C pieces; above S0 the upper root by N2 (b)) and H-band by w5-band (band.m status CERTIFIED, tD = 8, band [203 + 1/2, 204 + 1/2] certified on [203 + 7/16, 204 + 9/16])",
  StringStartsQ[repRec["status"], "CERTIFIED"] && AllTrue[Values[repRec["bounds"]["canonicalSheet"]["conditions"]], TrueQ] && Length[repRec["bounds"]["canonicalSheet"]["conditions"]] == 13 &&
   repRec["bounds"]["canonicalSheet"]["w3Low"] === "(7/10) e^{-t/2}" && bandRec["status"] === "CERTIFIED" && bandRec["tD"] == 8 &&
   bandRec["band"]["levels"] == {203 + 1/2, 204 + 1/2} && bandRec["band"]["certifiedLevels"] == {203 + 7/16, 204 + 9/16}];
bandK = bandRec["constants"]["Kroots"];
Print["  band constant (w5-band): |eps_band| <= K(gamma) rho, K(gamma) <= Kroots = ", N[bandK, 7], " over the 240 roots, rho = e^{-(L - 203) t/3} + e^{-(206 - L) t/3}"];
dat = Association[(# -> loadPin[#]) & /@ {"corners", "asm", "E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7", "base", "C"}];
corners = dat["corners"]["corners"];
lev = Association[KeyValueMap[#1 -> #2["level"] &, corners]];
parsePuis[s_String] := ToExpression[StringReplace[s, {"(" -> "{", ")" -> "}"}]];
puis = Association[KeyValueMap[#1 -> parsePuis[#2["Puiseux"]] &, corners]];
Print["  levels ", lev];
chk["B0: levels C+- 199, E2&E1 200, E4&E5 201, p8 202, E5&E6 203, p1 204, E6&E7 206, p7 210 (LR8/a1); arms: {2,1} for E2&E1, p1; {4,5,6,7} for E4&E5, E5&E6, E6&E7, p7; {8} for p8",
  lev === <|"C-" -> 199, "C+" -> 199, "E2&E1" -> 200, "p1" -> 204, "E4&E5" -> 201, "E5&E6" -> 203, "E6&E7" -> 206, "p7" -> 210, "p8" -> 202|> &&
   corners["E2&E1"]["arm"] === {2, 1} && corners["E4&E5"]["arm"] === {4, 5, 6, 7} && corners["p8"]["arm"] === {8} &&
   AllTrue[{"p1"}, corners[#]["arm"] === {2, 1} &] && AllTrue[{"E5&E6", "E6&E7", "p7"}, corners[#]["arm"] === {4, 5, 6, 7} &]];
li = dat["asm"]["levelIntervals"];
Print["  Tier S usable level intervals (d8asm-a.m): E2&E1 ", li["E2E1Sus"], ", p1 ", li["p1Sus"], ", p8 ", li["p8Sus"], ", E4&E5 ", li["E4E5Sus"], ", E5&E6 ", li["E5E6Sus"],
  ", E6&E7 ", li["E6E7Sus"], ", p7 ", li["p7us"], ", node ", li["nodeus"], ", N2 (c) ", li["upperRootDer"]];

(* ================================================================================================= *)
section["B1  the tail rates"];
rBase[L_] := L - 199;
rCub[L_] := Piecewise[{{200 - L, L <= 200}, {Min[(L - 200)/2, (204 - L)/2], L <= 204}}, (L - 204)/3];
rQuin[L_] := Piecewise[{{201 - L, L <= 201}, {Min[(L - 201)/2, (203 - L)/2], L <= 203}, {Min[(L - 203)/3, (206 - L)/3], L <= 206}, {Min[(L - 206)/4, (210 - L)/4], L <= 210}}, (L - 210)/5];
rQuad[L_] := Piecewise[{{202 - L, L <= 202}}, (L - 202)/2];
rateFn = <|"base" -> rBase, "cubic" -> rCub, "quintic" -> rQuin, "quadratic" -> rQuad|>;
breaks = <|"base" -> {}, "cubic" -> {200, 202, 204}, "quintic" -> {201, 202, 203, 204 + 1/2, 206, 208, 210}, "quadratic" -> {202}|>;
armCorners = <|"base" -> {"C+"}, "cubic" -> {"E2&E1", "p1"}, "quintic" -> {"E4&E5", "E5&E6", "E6&E7", "p7"}, "quadratic" -> {"p8"}|>;
rGen[arm_, L_] := Module[{cs = SortBy[armCorners[arm], lev[#] &], lv, n},
   lv = lev /@ cs; n = Length[cs];
   If[arm === "base", Return[puis["C+"][[2]] (L - 199)]];
   Which[L <= lv[[1]], puis[cs[[1]]][[1]] (lv[[1]] - L), L >= lv[[n]], puis[cs[[n]]][[2]] (L - lv[[n]]),
    True, Module[{i = Max[Select[Range[n], lv[[#]] <= L &]]}, Min[puis[cs[[i]]][[2]] (L - lv[[i]]), puis[cs[[i + 1]]][[1]] (lv[[i + 1]] - L)]]]];
testPts = Union[Flatten[{Range[199, 230, 1/4], Values[breaks], 203 + 1/2, 203 + 7/16, 204 + 9/16}]];
chk["B1: the explicit tail rates equal the independent construction from e8-corners.m (Puiseux order x distance to the adjacent corner levels) at every point of a grid of step 1/4 on [199, 230] containing all break points (both are linear between grid points)",
  AllTrue[Keys[rateFn], Function[a, AllTrue[testPts, rateFn[a][#] == rGen[a, #] &]]]];
chk["B1: break points: the cubic rate changes slope exactly at 200, 202, 204; the quintic at 201, 202, 203, 204 + 1/2, 206, 208, 210; the quadratic at 202; the base nowhere (on the 1/4-grid)",
  AllTrue[Keys[rateFn], Function[a, Module[{pts = Range[199 + 1/4, 229 + 3/4, 1/4], sc},
      sc = Select[pts, ((rateFn[a][# + 1/4] - rateFn[a][#]) != (rateFn[a][#] - rateFn[a][# - 1/4])) &];
      Sort[sc] === Sort[Select[breaks[a], 199 < # < 230 &]]]]]];
Print["  values (base, cubic, quintic, quadratic):"];
Do[Print["    L = ", L, ":  ", {rBase[L], rCub[L], rQuin[L], rQuad[L]}], {L, {199, 200, 201, 202, 203, 203 + 1/2, 204, 204 + 1/2, 205, 206, 207, 208, 210, 212}}];
chk["B1: every rate is >= 0 on [199, 230] and vanishes exactly at the corner levels of its arm (base: at 199)",
  AllTrue[Keys[rateFn], Function[a, AllTrue[Range[199, 230, 1/8], rateFn[a][#] >= 0 && (rateFn[a][#] == 0) === MemberQ[lev /@ armCorners[a], #] &]]]];
bandRate[L_] := Min[(L - 203)/3, (206 - L)/3];
Sa = 203 + 1/2; Sb = 204 + 1/2; bandCert = {203 + 7/16, 204 + 9/16};
chk["B1: on the band [203 + 1/2, 204 + 1/2] the quintic rate is the band rate min((L - 203)/3, (206 - L)/3): 1/6 at 203 + 1/2, 1/3 at 204, 1/2 at 204 + 1/2; >= 7/48 on the certified [203 + 7/16, 204 + 9/16]",
  AllTrue[Range[bandCert[[1]], bandCert[[2]], 1/64], rQuin[#] == bandRate[#] &] && bandRate[Sa] == 1/6 && bandRate[204] == 1/3 && bandRate[Sb] == 1/2 &&
   Min[bandRate /@ Range[bandCert[[1]], bandCert[[2]], 1/64]] == 7/48];
ctrl["B1: a cubic rate with the top order 1/2 (in place of the A2 order 1/3) disagrees with the construction from the corner table", ! AllTrue[testPts, If[# >= 204, (# - 204)/2, rCub[#]] == rGen["cubic", #] &]];
ctrl["B1: a quintic rate with the A4 bottom order 1/5 (in place of 1/4) on [206, 210] disagrees with the construction", ! AllTrue[testPts, If[206 <= # <= 210, Min[(# - 206)/4, (210 - #)/5], rQuin[#]] == rGen["quintic", #] &]];

(* ================================================================================================= *)
section["B2  regions, windows, margins, admissible set"];
wS = dat["asm"]["windows"];
Print["  Tier S windows (d8asm-a.m; {lo, hi, loOpen, hiOpen}): S0 ", wS["S0"]["S"], ", S1 ", wS["S1"], ", S2 ", wS["S2"]["S"], ", S3 ", wS["S3"], ", S4 ", wS["S4"]["S"], ", S5 ", wS["S5"]["fixed"], ", S6 ", wS["S6"]["S"]];
chk["B2: the Tier S windows read from d8asm-a.m are those of the brief: S0 [199 + 21/64, 199 + 7/12], S1 (200, 201), S2 (201, 201 + 43/64], S3 (202, 203), S4 (203, 203 + 17/32], S5 [204 + 1/16, 206), S6 (206, 207 + 7/16]",
  wS["S0"]["S"] == {199 + 21/64, 199 + 7/12, False, False} && wS["S1"] == {200, 201, True, True} && wS["S2"]["S"] == {201, 201 + 43/64, True, False} &&
   wS["S3"] == {202, 203, True, True} && wS["S4"]["S"] == {203, 203 + 17/32, True, False} && wS["S5"]["fixed"] == {204 + 1/16, 206, False, True} &&
   wS["S6"]["S"] == {206, 207 + 7/16, True, False}];
rhoS = 3611/10^7; nuS = 1000682/10^6;
chk["B2: rhoS = 3611/10^7 >= the certified base self-map bound (N1, local-base.m: " <> ToString[N[dat["base"]["selfMapBound"], 8]] <> "), nuS = 1.000682 >= nu(2) (N2 (b): " <>
   ToString[N[dat["base"]["upperRoot"]["nuAtLam0"], 10]] <> "), Kw = 1.33537 (N2 (c), from offset 17/96 above 199); dB = eB^2 >= e^{-8} >= delta",
  dat["base"]["selfMapBound"] <= rhoS && dat["base"]["upperRoot"]["nuAtLam0"] <= nuS && dat["base"]["upperRoot"]["Kw"] == 133537/100000 &&
   dat["base"]["upperRoot"]["offsetFromDerivative"] == 17/96 && eBcertQ];
yUp[m_] := expBounds[-8 m][[2]];     (* >= e^{-8 m} >= e^{-m t} = |lambda_q| at a level m below L_q, every t >= 8 *)
yLo[m_] := expBounds[-8 m][[1]];
(* chart constants (Tier S certified maxima over the usable range, "auxMaxS" of d3-quint) *)
axE45 = dat["E4E5"]["auxMaxS"]; axE56 = dat["E5E6"]["auxMaxS"];
x2m = axE45["|X2 - 1|"]; x3m = axE45["|X3 - 1|"];
pm = axE56["|p - 1|"]; Pm = axE56["|P - 1| = |pq - 1|"]; qm = axE56["|q - 1|"]; t1m = axE56["|t1|"];
Print["  certified Tier S maxima used: E4&E5 |X2 - 1| <= ", sci[x2m], ", |X3 - 1| <= ", sci[x3m], ";  E5&E6 |p - 1| <= ", sci[pm], ", |P - 1| <= ", sci[Pm], ", |q - 1| <= ", sci[qm], ", |t1| <= ", sci[t1m]];
(* (m1) E4&E5 bottom on B_E2&E1 up to S1 <= 201 - 1/4: lamEx = -bt X3/W^2 (d3-quint 1 (b), exact), bt = Q4 w3 B3/B4^2, |W - 1| = |F_W - 1| = |X2 bt k5/X3| *)
m1Fn[m_] := Module[{btB, k5B, PW},
   btB = (yUp[m] + nuS dB^2) (1 + rhoS)/(1 - rhoS)^2; k5B = dB (1 + rhoS)^2/(1 - rhoS)^2; PW = (1 + x2m) btB k5B/(1 - x3m);
   {btB (1 + x3m)/(1 - PW)^2, PW, btB}];
m1B = m1Fn[1/4];
chk["B2 margin m1: S1 <= 201 - 1/4: on B_E2&E1, |lambda^ex_{E4&E5}| <= " <> ToString[N[m1B[[1]], 7]] <> " <= 7/50 (A1 bottom, per-root constant 25/11); locally |W - 1| <= " <> sci[m1B[[2]]], m1B[[1]] <= 7/50];
m1Lo[m_] := Module[{btL, PW = m1Fn[m][[2]]}, btL = (yLo[m] - nuS dB^2) (1 - rhoS)/(1 + rhoS)^2; btL (1 - x3m)/(1 + PW)^2];
ctrl["B2 margin m1 is sharp to 1/100: at S1 = 201 - 24/100 the certified LOWER bound of |lambda^ex_{E4&E5}| is " <> ToString[N[m1Lo[24/100], 6]] <> " > 7/50 at t = 8", m1Lo[24/100] > 7/50];
(* (m2) p8 bottom on B_E4&E5 up to S2 <= 201 + 43/64: lamEx = -Q8 w3/g^2 *)
m2B = (yUp[21/64] + nuS dB^3)/(1 - rhoS)^2;
chk["B2 margin m2: S2 <= 201 + 43/64: on B_E4&E5, |lambda^ex_{p8}| <= " <> ToString[N[m2B, 7]] <> " <= 7/50 (A1 bottom)", m2B <= 7/50];
(* (m3) E5&E6 bottom on B_p8 up to S3 <= 203 - 1/4: lamEx = (c'^2 (1 - 2c') - be')/s'^3, be' = bh p^2/P^3, bh = Q4 Q5^2 w3 B2^2/B3^3,
   al' = (k5 - (1 - t1) k6 bh/p)/(p q^2), |c'| <= |al'| (Re s' > 0), |s'|^3 >= (1 - 3|al'|)^2 *)
m3Fn[m_] := Module[{bhB, k5B, k6B, AL},
   bhB = (yUp[m] + nuS dB^4) (1 + rhoS)^2/(1 - rhoS)^3; k5B = dB (1 + rhoS)^2/(1 - rhoS)^2; k6B = dB (1 + rhoS)^2/(1 - rhoS)^2;
   AL = (k5B + (1 + t1m) k6B bhB/(1 - pm))/((1 - pm) (1 - qm)^2);
   {(AL^2 (1 + 2 AL) + bhB (1 + pm)^2/(1 - Pm)^3)/(1 - 3 AL)^2, AL, bhB}];
m3B = m3Fn[1/4];
chk["B2 margin m3: S3 <= 203 - 1/4: on B_p8, |lambda^ex_{E5&E6}| <= " <> ToString[N[m3B[[1]], 7]] <> " <= 7/50 (A2 WIDE2 bottom); locally |al'| <= " <> sci[m3B[[2]]], m3B[[1]] <= 7/50];
m3Lo[m_] := Module[{f = m3Fn[m], bhL}, bhL = (yLo[m] - nuS dB^4) (1 - rhoS)^2/(1 + rhoS)^3; (bhL (1 - pm)^2/(1 + Pm)^3 - f[[2]]^2 (1 + 2 f[[2]]))/(1 + 3 f[[2]])^2];
ctrl["B2 margin m3 is sharp to 1/100: at S3 = 203 - 24/100 the certified LOWER bound of |lambda^ex_{E5&E6}| is " <> ToString[N[m3Lo[24/100], 6]] <> " > 7/50 at t = 8", m3Lo[24/100] > 7/50];
(* (m4) p1 bottom on B_E5&E6 up to S4 <= 203 + 17/32: lamEx = (c^2 (1 - 2c) - be)/sA^3, |al| = |Q1 a2/a1^2| <= dB^2 (1 + rho)/(1 - rho)^2, |c| <= |al|,
   be = Q1^2 Q2 w3/a1^3 *)
Module[{Am = dB^2 (1 + rhoS)/(1 - rhoS)^2, beB},
  beB = (yUp[15/32] + nuS dB^5)/(1 - rhoS)^3;
  m4B = (Am^2 (1 + 2 Am) + beB)/(1 - 3 Am)^2;
  chk["B2 margin m4: S4 <= 203 + 17/32: on B_E5&E6, |lambda^ex_{p1}| <= " <> ToString[N[m4B, 7]] <> " <= 1/16 (A2 bottom, the E6 constants)", m4B <= 1/16]];
(* tops: |lambda^ex| >= |lambda| e^{-Theta} with |lambda| >= 1 above the corner level; Theta the certified Tier S bounds *)
thS = <|"E2&E1" -> dat["E2E1"]["thetaBoundCertifiedMax"], "E4&E5" -> dat["E4E5"]["thetaBoundS"], "p8" -> dat["p8"]["thetaBoundCertifiedMax"],
   "E5&E6" -> dat["E5E6"]["thetaBoundS"], "p1" -> dat["p1"]["thetaBoundCertifiedMax"], "E6&E7" -> dat["E6E7"]["thetaBoundS"]|>;
Print["  Tier S theta bounds: ", N[thS, 6]];
chk["B2 tops: above their corner levels |lambda^ex| >= e^{-Theta} >= 1/2 for E2&E1 (cubic in B_E4&E5), E4&E5 (quintic in B_p8), p8 (quadratic in B_E5&E6 and above), E5&E6 (quintic in B_p1, A2 WIDE top: > 4/27); p1 (cubic in B_E6&E7 and above, |lambda| >= e^{1/2}): |lambda^ex| >= e^{1/2 - Theta} > 1",
  AllTrue[{"E2&E1", "E4&E5", "p8", "E5&E6"}, expBounds[-thS[#]][[1]] >= 1/2 &] && expBounds[1/2 - thS["p1"]][[1]] > 1 && AllTrue[Values[thS], # <= 1/3 &]];
dS1 = 1/4; dS3 = 1/4; dS5 = 5/16;
admissible = <|"S0" -> {199 + 21/64, 199 + 7/12, "closed"}, "S1" -> {200, 201 - dS1, "left-open"}, "S2" -> {201, 201 + 43/64, "left-open"},
   "S3" -> {202, 203 - dS3, "left-open"}, "S4" -> {203, 203 + 17/32, "left-open"}, "S5" -> {204 + 1/16, 206 - dS5, "closed"}, "S6" -> {206, 207 + 7/16, "left-open"}|>;
chk["B2: the admissible set W* (Tier S windows with the margins S1 <= 201 - 1/4, S3 <= 203 - 1/4, S5 <= 206 - 5/16 = the windows of w5-rep) is non-empty in every coordinate and lies inside the Tier S windows; it contains the orientation optimum of d3-asm 7.6 in S0, S1, S2, S3, S5 (199.5, 200 + 2/3, 201 + 2/3, 202.5, 205)",
  AllTrue[Keys[admissible], admissible[#][[1]] < admissible[#][[2]] &] && admissible["S1"][[2]] < 201 && admissible["S3"][[2]] < 203 && admissible["S5"][[2]] < 206 &&
   199 + 21/64 <= 199 + 1/2 <= 199 + 7/12 && 200 < 200 + 2/3 <= 201 - dS1 && 201 < 201 + 2/3 <= 201 + 43/64 && 202 < 202 + 1/2 <= 203 - dS3 && 204 + 1/16 <= 205 <= 206 - dS5];
hC = 200 + 7/64; hQ = 201 + 5/32;
chk["B2: the chart handovers for the other arms are the lower ends of the Tier S usable ranges: cubic E2&E1 -> p1 at hC = 200 + 7/64 (p1 usable from " <> ToString[li["p1Sus"][[1]], InputForm] <>
   "), quintic E4&E5 -> E5&E6 at hQ = 201 + 5/32 (E5&E6 usable from " <> ToString[li["E5E6Sus"][[1]], InputForm] <> ")", li["p1Sus"][[1]] == hC && li["E5E6Sus"][[1]] == hQ];
regionNames = {"C", "E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"};
maxInt = <|"E2&E1" -> {199 + 21/64, 201 - dS1}, "E4&E5" -> {200, 201 + 43/64}, "p8" -> {201, 203 - dS3}, "E5&E6" -> {202, 203 + 17/32},
   "p1" -> {203, 206 - dS5}, "E6&E7" -> {204 + 1/16, 207 + 7/16}, "p7" -> {206, Infinity}|>;
cornerArm = <|"E2&E1" -> "cubic", "p1" -> "cubic", "E4&E5" -> "quintic", "E5&E6" -> "quintic", "E6&E7" -> "quintic", "p7" -> "quintic", "p8" -> "quadratic"|>;
chk["B2: each maximal interval (union over W* of the region) contains the level of its own corner and no other corner level of the same arm",
  AllTrue[Keys[maxInt], Function[p, maxInt[p][[1]] <= lev[p] && (maxInt[p][[2]] === Infinity || lev[p] <= maxInt[p][[2]]) &&
      AllTrue[DeleteCases[lev /@ armCorners[cornerArm[p]], lev[p]], ! (maxInt[p][[1]] < # && (maxInt[p][[2]] === Infinity || # < maxInt[p][[2]])) &]]]];

(* ================================================================================================= *)
section["B3  coverage: the chart serving every other arm at every level of every region (functions of S), all inside Tier S usable ranges"];
inQ[{a_, b_}, {c_, d_}] := c <= a && (d === Infinity || (b =!= Infinity && b <= d));
cov = <|"E2&E1" -> li["E2E1Sus"], "p1" -> li["p1Sus"], "p8" -> li["p8Sus"], "E4&E5" -> li["E4E5Sus"], "E5&E6" -> li["E5E6Sus"], "E6&E7" -> li["E6E7Sus"], "p7" -> li["p7us"],
   "base" -> {li["upperRootDer"][[1]], Infinity}, "band" -> bandCert|>;
(* pieces {arm, chart, sub-interval (the union over the admissible set)} per region; the sub-intervals as functions of S are stored in data/rest.m *)
serve = <|
   "E2&E1" -> {{"base", "base", maxInt["E2&E1"]}, {"quintic", "E4&E5", maxInt["E2&E1"]}, {"quadratic", "p8", maxInt["E2&E1"]}, {"cubic(invariant e1)", "E2&E1", maxInt["E2&E1"]}},
   "E4&E5" -> {{"base", "base", maxInt["E4&E5"]}, {"cubic", "E2&E1", {200, hC}}, {"cubic", "p1", {hC, 201 + 43/64}}, {"quadratic", "p8", maxInt["E4&E5"]},
     {"quintic(invariant f1, f2, f3)", "E4&E5", maxInt["E4&E5"]}},
   "p8" -> {{"base", "base", maxInt["p8"]}, {"cubic", "p1", maxInt["p8"]}, {"quintic", "E4&E5", {201, hQ}}, {"quintic", "E5&E6", {hQ, 203 - dS3}}},
   "E5&E6" -> {{"base", "base", maxInt["E5&E6"]}, {"cubic", "p1", maxInt["E5&E6"]}, {"quadratic", "p8", maxInt["E5&E6"]}, {"quintic(invariant f1, f2)", "E5&E6", maxInt["E5&E6"]}},
   "p1" -> {{"base", "base", maxInt["p1"]}, {"quintic", "E5&E6", {203, Sa}}, {"quintic", "band", {Sa, Sb}}, {"quintic", "E6&E7", {Sb, 206 - dS5}}, {"quadratic", "p8", maxInt["p1"]}},
   "E6&E7" -> {{"base", "base", maxInt["E6&E7"]}, {"cubic", "p1", maxInt["E6&E7"]}, {"quadratic", "p8", maxInt["E6&E7"]}, {"quintic(invariant f1)", "E6&E7", maxInt["E6&E7"]}},
   "p7" -> {{"base", "base", maxInt["p7"]}, {"cubic", "p1", maxInt["p7"]}, {"quadratic", "p8", maxInt["p7"]}}|>;
covRes = Flatten[KeyValueMap[Function[{p, lst}, Map[{p, #[[1]], #[[2]], #[[3]], inQ[#[[3]], cov[#[[2]]]]} &, lst]], serve], 1];
Do[If[! TrueQ[r[[5]]], Print["  NOT COVERED: ", r]], {r, covRes}];
chk["B3: every serving chart is usable (Tier S, Cauchy margins included) on its sub-interval for every S in W*; the band [Sa, Sb] = [203 + 1/2, 204 + 1/2] inside its certified [203 + 7/16, 204 + 9/16]; the base part by N2 (c) from 199 + 17/96 (" <>
   ToString[Length[covRes]] <> " pieces)", AllTrue[covRes, TrueQ[#[[5]]] &]];
chk["B3: the corner chart of every region is usable on the whole maximal interval of its region (E2&E1, E4&E5, p8, E5&E6, p1, E6&E7, p7), and the node chart on B_C (-oo, S0] (S0 <= 199 + 7/12 = the node chart's usable end " <> ToString[li["nodeus"][[2]], InputForm] <> ")",
  AllTrue[Keys[maxInt], inQ[maxInt[#], cov[#]] &] && li["nodeus"][[2]] == 199 + 7/12];
chk["B3: in B_p1 the quintic arm is read in E5&E6 on [S4, max(S4, Sa)], in the band on [max(S4, Sa), min(S5, Sb)], in E6&E7 on [min(S5, Sb), S5]: for every S in W* these three intervals tile [S4, S5] (checked at the corners of W*)",
  AllTrue[Tuples[{{203 + 1/64, 203 + 1/2, 203 + 17/32}, {204 + 1/16, 204 + 1/2, 205, 206 - dS5}}], Function[s, Module[{s4 = s[[1]], s5 = s[[2]]},
      Max[s4, Sa] <= Min[s5, Sb] && Min[s5, Sb] <= s5 && s4 <= Max[s4, Sa] && inQ[{s4, Max[s4, Sa]}, cov["E5&E6"]] && inQ[{Max[s4, Sa], Min[s5, Sb]}, cov["band"]] &&
       (Min[s5, Sb] == s5 || inQ[{Min[s5, Sb], s5}, cov["E6&E7"]])]]]];
ctrl["B3: without the band the quintic arm has no Tier S chart at level 204 (E5&E6 usable to " <> ToString[li["E5E6Sus"][[2]], InputForm] <> ", E6&E7 from " <> ToString[li["E6E7Sus"][[1]], InputForm] <> ")",
  ! (inQ[{204, 204}, cov["E5&E6"]] || inQ[{204, 204}, cov["E6&E7"]])];

(* ================================================================================================= *)
section["B4  the rates of the rest: the rest rate of each region, the extra terms, domination"];
others = <|"E2&E1" -> {"base", "quintic", "quadratic"}, "E4&E5" -> {"base", "cubic", "quadratic"}, "p8" -> {"base", "cubic", "quintic"},
   "E5&E6" -> {"base", "cubic", "quadratic"}, "p1" -> {"base", "quintic", "quadratic"}, "E6&E7" -> {"base", "cubic", "quadratic"}, "p7" -> {"base", "cubic", "quadratic"}|>;
chk["B4: others(p) = the base and the arms other than arm(p), for every isolated corner", AllTrue[Keys[others], Sort[others[#]] === Sort[Complement[{"base", "cubic", "quintic", "quadratic"}, {cornerArm[#]}]] &]];
restRate[p_][L_] := Min[rateFn[#][L] & /@ others[p]];
lin[e_] := Function[L, Evaluate[e /. LL -> L]];
extras = <|
   "E2&E1" -> {
     {"e1 = a1 vB (invariant root of the corner arm, E2&E1 chart): dvB ~ delta^4 y_E21", lin[204 - LL], maxInt["E2&E1"], "quintic"},
     {"quintic via E4&E5 (bottom): dW, dX2, dX3 ~ delta y_E45 (scaled-norm contraction), roots f4, f5", lin[202 - LL], maxInt["E2&E1"], "quintic"},
     {"quintic via E4&E5: f1 (root near 1 of C(v)): dA, dB, dGamma ~ delta^2 y_E45", lin[203 - LL], maxInt["E2&E1"], "quintic"},
     {"quintic via E4&E5: f2, f3 (roots of C(v)): ~ delta y_E45", lin[202 - LL], maxInt["E2&E1"], "quintic"},
     {"base data (Cauchy in u = 1/w3 on |u| < 4/ep): rate L - 199 + 1/2", lin[LL - 199 + 1/2], maxInt["E2&E1"], "base"}},
   "E4&E5" -> {
     {"f1 (invariant, E4&E5 chart)", lin[203 - LL], maxInt["E4&E5"], "quadratic"}, {"f2, f3 (invariant, E4&E5 chart)", lin[202 - LL], maxInt["E4&E5"], "quadratic"},
     {"cubic via E2&E1 (top) on (S1, hC]: dlog(1 - vB) ~ delta^2 y_E21", lin[202 - LL], {200, hC}, "cubic"},
     {"cubic via E2&E1: dlog vB ~ delta^4 y_E21", lin[204 - LL], {200, hC}, "cubic"},
     {"cubic via p1 (bottom) on [hC, S2]: rhoN = K/be ~ delta^4/y_p1", lin[LL - 200], {hC, 201 + 43/64}, "cubic"},
     {"cubic via p1: x_i = c/(sA v_i), small roots ~ delta^2 y_p1^(-1/2)", lin[(LL - 200)/2], {hC, 201 + 43/64}, "cubic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["E4&E5"], "base"}},
   "p8" -> {
     {"cubic via p1 (bottom): rhoN", lin[LL - 200], maxInt["p8"], "cubic"}, {"cubic via p1: x_i small roots", lin[(LL - 200)/2], maxInt["p8"], "cubic"},
     {"quintic via E4&E5 (top) on [S2, hQ]: dW, dX2, dX3; f2, f3", lin[202 - LL], {201, hQ}, "quintic"}, {"quintic via E4&E5: f1", lin[203 - LL], {201, hQ}, "quintic"},
     {"quintic via E5&E6 (bottom) on [hQ, S3]: rho' ~ delta^2/(4 y_E56)", lin[LL - 201], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: rho' ~ delta^2", lin[2 + 0 LL], {hQ, 203 - dS3}, "quintic"}, {"quintic via E5&E6: rho' ~ delta^2 y", lin[205 - LL], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: x_i small roots ~ delta y^(-1/2)", lin[(LL - 201)/2], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: x_i ~ delta y^(1/2)", lin[(205 - LL)/2], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: d al', dlog s', dc' ~ delta y", lin[204 - LL], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: dp, dP, dlog t1 ~ delta^2 y; f2 (quadratic factor)", lin[205 - LL], {hQ, 203 - dS3}, "quintic"},
     {"quintic via E5&E6: f1 (quadratic factor) ~ delta^3 y", lin[206 - LL], {hQ, 203 - dS3}, "quintic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["p8"], "base"}},
   "E5&E6" -> {
     {"cubic via p1 (bottom): rhoN", lin[LL - 200], maxInt["E5&E6"], "cubic"}, {"cubic via p1: x_i small roots", lin[(LL - 200)/2], maxInt["E5&E6"], "cubic"},
     {"f1 (invariant, E5&E6 quadratic factor) ~ delta^3 y", lin[206 - LL], maxInt["E5&E6"], "cubic"},
     {"f2 (invariant, E5&E6 quadratic factor) ~ delta^2 y", lin[205 - LL], maxInt["E5&E6"], "cubic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["E5&E6"], "base"}},
   "p1" -> {
     {"quintic via E5&E6 (top) on [S4, Sa]: rho' ~ delta^2/(4y)", lin[LL - 201], {203, Sa}, "quintic"}, {"quintic via E5&E6: rho' ~ delta^2", lin[2 + 0 LL], {203, Sa}, "quintic"},
     {"quintic via E5&E6: rho' ~ delta^2 y", lin[205 - LL], {203, Sa}, "quintic"},
     {"quintic via E5&E6: x_i top ~ delta y^(-1/3)", lin[(LL - 200)/3], {203, Sa}, "quintic"}, {"quintic via E5&E6: x_i top ~ delta y^(2/3)", lin[(409 - 2 LL)/3], {203, Sa}, "quintic"},
     {"quintic via E5&E6: d al', dlog s', dc' ~ delta y", lin[204 - LL], {203, Sa}, "quintic"}, {"quintic via E5&E6: dp, dP, f2", lin[205 - LL], {203, Sa}, "quintic"},
     {"quintic via E5&E6: f1", lin[206 - LL], {203, Sa}, "quintic"},
     {"quintic via E6&E7 (bottom) on [Sb, S5]: theta' and dlog S by Cauchy (B8), their delta^2/y terms (iota')", lin[LL - 204], {Sb, 206 - dS5}, "quintic"},
     {"quintic via E6&E7: dphi_k, the terms dc1/u_k and (c1/u_k) W_k Lam' ~ delta y^(-1/3) (implicit route, B8; = the PhiBar_S term)", lin[(LL - 203)/3], {Sb, 206 - dS5}, "quintic"},
     {"quintic via E6&E7: own-rate terms (delta) of the Cauchy bounds of theta, S, c2, mu, vB", lin[1 + 0 LL], {Sb, 206 - dS5}, "quintic"},
     {"quintic via E6&E7: dphi_k, the terms u_k dc2 and c2 u_k W_k Lam' ~ delta y^(1/4) (|u_k| <= 1 + |lamEx|^(1/4))", lin[(210 - LL)/4], {Sb, 206 - dS5}, "quintic"},
     {"quintic via E6&E7: delta^2 y terms (jota', Y)", lin[208 - LL], {Sb, 206 - dS5}, "quintic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["p1"], "base"}},
   "E6&E7" -> {
     {"cubic via p1 (top): rhoN", lin[LL - 200], maxInt["E6&E7"], "cubic"}, {"cubic via p1: x_i top ~ delta^2 y^(-1/3)", lin[(LL - 198)/3], maxInt["E6&E7"], "cubic"},
     {"f1 = b1 vB (invariant, E6&E7 deflation): dvB ~ al2^4 dBt ~ delta^4 y_E67", lin[210 - LL], maxInt["E6&E7"], "cubic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["E6&E7"], "base"}},
   "p7" -> {
     {"cubic via p1 (top, exterior domain): rhoN", lin[LL - 200], maxInt["p7"], "cubic"}, {"cubic via p1: x_i top", lin[(LL - 198)/3], maxInt["p7"], "cubic"},
     {"base data", lin[LL - 199 + 1/2], maxInt["p7"], "base"}}|>;
(* exact PL domination x(L) >= r_arm(L) on [a, b]: x - r_arm is piecewise linear, so its minimum is at a, b or a break point of r_arm in between;
   for b = oo also the slope of x - r_arm beyond the last break point must be >= 0 *)
domQ[x_, arm_, {a_, b_}] := Module[{pts, last},
   pts = Join[{a}, Select[breaks[arm], a < # && (b === Infinity || # < b) &], If[b === Infinity, {}, {b}]];
   AllTrue[pts, x[#] >= rateFn[arm][#] &] &&
    If[b === Infinity, last = Max[Join[{a}, breaks[arm]]]; (x[last + 1] - rateFn[arm][last + 1]) >= (x[last] - rateFn[arm][last]) && x[last + 1] >= rateFn[arm][last + 1], True]];
domRes = Flatten[KeyValueMap[Function[{p, xs}, Map[{p, #[[1]], domQ[#[[2]], #[[4]], #[[3]]], MemberQ[others[p], #[[4]]]} &, xs]], extras], 1];
Do[If[! TrueQ[r[[3]] && r[[4]]], Print["  NOT DOMINATED: ", r]], {r, domRes}];
Print["  ", Length[domRes], " extra terms checked"];
chk["B4: every extra term of every region is dominated, on its interval (maximal over W*), by the tail rate of an other arm (or of the base) of the same region: e^{-x t} <= e^{-r_A t}; so |eps| <= K sum_{A in others(p)} e^{-r_A(L) t} on every region",
  AllTrue[domRes, TrueQ[#[[3]] && #[[4]]] &]];
ctrl["B4: the E4&E5 chart term 202 - L used for the quintic arm up to 201 + 43/64 (instead of the handover hQ = 201 + 5/32) is NOT dominated by r_quintic (the handover must lie below 201 + 2/3)",
  ! domQ[lin[202 - LL], "quintic", {201, 201 + 43/64}]];
ctrl["B4: the E2&E1 chart term 202 - L used for the cubic arm up to 201 + 11/16 (instead of hC = 200 + 7/64) is NOT dominated by r_cubic (the handover must lie below 201 + 1/3)",
  ! domQ[lin[202 - LL], "cubic", {200, 201 + 11/16}]];
ctrl["B4: the E6&E7 chart term L - 204 used from 204 + 1/16 (a band ending at 204 + 1/16) is NOT dominated by r_quintic: the band must reach 204 + 1/2 (where L - 204 = (206 - L)/3)",
  ! domQ[lin[LL - 204], "quintic", {204 + 1/16, 206 - dS5}] && domQ[lin[LL - 204], "quintic", {Sb, 206 - dS5}]];
ctrl["B4: the E5&E6 chart term 204 - L used up to 203 + 15/16 (a band starting at 203 + 15/16) is NOT dominated by r_quintic (the band must start at or below 203 + 3/4)",
  ! domQ[lin[204 - LL], "quintic", {203, 203 + 15/16}] && domQ[lin[204 - LL], "quintic", {203, 203 + 3/4}]];
Print["  rest rate min_{A in others(p)} r_A(L) at sample levels:"];
Do[Module[{I0 = maxInt[p], pts}, pts = Select[{199 + 21/64, 199 + 1/2, 200, 200 + 1/2, 200 + 3/4, 201, 201 + 1/2, 201 + 43/64, 202, 202 + 1/2, 202 + 3/4, 203, 203 + 1/4, 203 + 1/2, 203 + 17/32, 204, 204 + 1/2, 205, 205 + 5/8, 206, 207, 207 + 7/16, 210, 220},
      I0[[1]] <= # && (I0[[2]] === Infinity || # <= I0[[2]]) &];
   Print["    ", StringPadRight[p, 6], ": ", Map[{#, restRate[p][#]} &, pts]]], {p, Keys[maxInt]}];
restRateExplicit = <|"E2&E1" -> Function[L, Min[L - 199, 201 - L]], "E4&E5" -> Function[L, Min[(L - 200)/2, 202 - L]], "p8" -> Function[L, Min[(L - 201)/2, (203 - L)/2]],
   "E5&E6" -> Function[L, Min[(204 - L)/2, (L - 202)/2]], "p1" -> Function[L, Min[(L - 203)/3, (206 - L)/3]], "E6&E7" -> Function[L, (L - 204)/3], "p7" -> Function[L, (L - 204)/3]|>;
chk["B4: the rest rate of each region is the explicit function: B_E2&E1 min(L - 199, 201 - L); B_E4&E5 min((L - 200)/2, 202 - L); B_p8 r_quintic = min((L - 201)/2, (203 - L)/2); B_E5&E6 min((204 - L)/2, (L - 202)/2); B_p1 r_quintic = min((L - 203)/3, (206 - L)/3) at every level (E5&E6, band, E6&E7); B_E6&E7 and B_p7 (L - 204)/3 (on the maximal interval, step 1/64)",
  AllTrue[Keys[maxInt], Function[p, AllTrue[Select[Range[199, 230, 1/64], maxInt[p][[1]] <= # && (maxInt[p][[2]] === Infinity || # <= maxInt[p][[2]]) &],
      restRate[p][#] == restRateExplicit[p][#] &]]]];
chk["B4: the rest rate is > 0 on each maximal interval except at an open end where an other arm has a corner level (B_E4&E5 at 200, B_p8 at 201, B_E5&E6 at 202, B_p1 at 203)",
  AllTrue[Keys[maxInt], Function[p, Module[{I0 = maxInt[p], pts}, pts = Select[Range[199, 230, 1/64], I0[[1]] < # && (I0[[2]] === Infinity || # <= I0[[2]]) &];
      AllTrue[pts, restRate[p][#] > 0 &] && (I0[[1]] == 199 + 21/64 || restRate[p][I0[[1]]] == 0 || I0[[1]] == 204 + 1/16 || I0[[1]] == 206)]]] && restRate["E2&E1"][199 + 21/64] > 0];

(* ================================================================================================= *)
section["B5  B_C: the rest contributes nothing on the C pieces (both event files of LR8)"];
gd = loadPin["group"];
cartE8 = "Cart" /. gd; posRoots = "posRoots" /. gd;
pairA3[g_] := g . cartE8 . UnitVector[8, 3];
s3[g_] := g - pairA3[g] UnitVector[8, 3];
piC[g_] := g - (pairA3[g]/2) UnitVector[8, 3];
parseB1[file_] := Module[{lines = Global`pkgImport[file, "Lines"], lab = None, out = <||>},
   Do[Which[
     StringStartsQ[ln, "label "], lab = First[StringCases[ln, RegularExpression["^label (\\S+)"] -> "$1"]]; out[lab] = {},
     lab =!= None && StringMatchQ[ln, RegularExpression["^\\s+\\d+\\s+\".*"]],
     Module[{m = First[StringCases[ln, RegularExpression["^\\s+(\\d+)\\s+\"([^\"]+)\"\\s+\"([^\"]+)\"\\s+(-?\\d+)\\s+\"([^\"]+)\"\\s+(.*)$"] -> {"$1", "$2", "$3", "$4", "$5", "$6"}]], br, rest},
      rest = StringTrim[m[[6]]]; br = StringCases[rest, RegularExpression["\\{[^}]*\\}"]];
      AppendTo[out[lab], <|"i" -> ToExpression[m[[1]]], "tag" -> m[[2]], "corner" -> m[[3]], "n" -> ToExpression[m[[4]]], "dir" -> m[[5]],
        "before" -> If[StringStartsQ[rest, "{"], ToExpression[First[br]], None], "after" -> ToExpression[Last[br]]|>]]], {ln, lines}];
   out];
parseB2[file_] := Module[{lines = Global`pkgImport[file, "Lines"], out = <||>},
   Do[Module[{m = StringCases[ln, RegularExpression["^(\\S+)\\s+(\\d+)\\s+(\\S+)\\s+(\\S+)\\s+[nk]=(-?\\d+)\\s*(.*)$"] -> {"$1", "$2", "$3", "$4", "$5", "$6"}]},
      If[m =!= {} && StringMatchQ[m[[1, 1]], RegularExpression["[0-9]'?"]],
       Module[{r = m[[1]], rest, pg, dir},
        rest = r[[6]]; dir = Which[StringStartsQ[rest, "up"], "up", StringStartsQ[rest, "down"], "down", True, None];
        pg = ToExpression[StringReplace[#, {"(" -> "{", ")" -> "}"}]] & /@ StringCases[rest, RegularExpression["\\(-?\\d+(,-?\\d+)+\\)"]];
        If[! KeyExistsQ[out, r[[1]]], out[r[[1]]] = {}];
        AppendTo[out[r[[1]]], <|"i" -> ToExpression[r[[2]]], "tag" -> r[[3]], "corner" -> r[[4]], "n" -> ToExpression[r[[5]]], "dir" -> dir,
          "before" -> If[Length[pg] >= 2, First[pg], None], "after" -> Last[pg]|>]]]], {ln, lines}];
   out];
ev1 = parseB1[pins["ev1"][[1]]]; ev2 = parseB2[pins["ev2"][[1]]];
labels = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
Print["  events per label (b1): ", Length /@ ev1, ";  (b2): ", Length /@ ev2];
chk["B5: both event files parse to 874 events in the nine labels (9 starts, 582 crossings, 108 U-turn passages, 119 passes, 56 C-turns)",
  Sort[Keys[ev1]] === Sort[labels] && Sort[Keys[ev2]] === Sort[labels] && Total[Length /@ Values[ev1]] == 874 && Total[Length /@ Values[ev2]] == 874 &&
   Count[Flatten[Values[ev1], 1], e_ /; StringStartsQ[e["tag"], "Cturn"]] == 56 && Count[Flatten[Values[ev1], 1], e_ /; StringStartsQ[e["tag"], "start"]] == 9 &&
   Count[Flatten[Values[ev1], 1], e_ /; e["tag"] === "cross"] == 582 && Count[Flatten[Values[ev1], 1], e_ /; e["tag"] === "Uturn"] == 108 &&
   Count[Flatten[Values[ev1], 1], e_ /; e["tag"] === "pass"] == 119];
normTag[s_] := Which[s === "cross" || s === "crossing", "cross", StringStartsQ[s, "Cturn"], "Cturn", True, s];
sameEv[a_, b_] := normTag[a["tag"]] === normTag[b["tag"]] && a["corner"] === b["corner"] && a["n"] == b["n"] && a["before"] === b["before"] && a["after"] === b["after"] &&
   (a["dir"] === b["dir"] || ! MemberQ[{"up", "down"}, a["dir"]] || ! MemberQ[{"up", "down"}, b["dir"]]);
chk["B5: the two independent engines (LR8 b1, b2) give the same 874 events: type, corner, gap/lift, direction, root before and after",
  AllTrue[labels, Length[ev1[#]] == Length[ev2[#]] && AllTrue[Transpose[{ev1[#], ev2[#]}], sameEv[#[[1]], #[[2]]] &] &]];
cStarts = Select[Flatten[Values[ev1], 1], StringStartsQ[#["tag"], "start"] && MemberQ[{"C+", "C-"}, #["corner"]] &];
chk["B5: the starts at C (label 1 at C+, label 6 at C-) carry the model root alpha_3, whose W_C-invariant part pi(alpha_3) = alpha_3 - (1/2)<alpha_3, alpha_3> alpha_3 is 0: the rest vanishes on the start pieces",
  Length[cStarts] == 2 && AllTrue[cStarts, #["after"] === UnitVector[8, 3] &] && piC[UnitVector[8, 3]] === ConstantArray[0, 8]];
afterStartOK[evs_] := Module[{e1 = evs[[1]], e2 = evs[[2]]},
   If[! MemberQ[{"C+", "C-"}, e1["corner"]], True, e2["tag"] === "cross" && e2["corner"] === "E2&E1" && e2["dir"] === "up" && e2["before"] === UnitVector[8, 3]]];
chk["B5: after each start at C the next event is an UPWARD passage of E2&E1 with root alpha_3 before it: the connector on S0 from the start height to its gap centre line carries alpha_3 (rest 0)",
  AllTrue[labels, afterStartOK[ev1[#]] &]];
cturnKind[evs_, i_] := Which[
   ! (evs[[i, "after"]] === s3[evs[[i, "before"]]] && i < Length[evs] && evs[[i + 1, "tag"]] === "cross" && evs[[i + 1, "corner"]] === "E2&E1" && evs[[i + 1, "dir"]] === "up" &&
      evs[[i + 1, "n"]] == evs[[i, "n"]]), "bad",
   i > 1 && evs[[i - 1, "tag"]] === "cross" && evs[[i - 1, "corner"]] === "E2&E1" && evs[[i - 1, "dir"]] === "down" && evs[[i - 1, "n"]] == evs[[i, "n"]], "paired",
   True, "unpaired"];
cturnIdx[evs_] := Flatten[Position[evs, e_ /; StringStartsQ[e["tag"], "Cturn"], {1}, Heads -> False]];
cturnKinds = Flatten[Map[Function[lab, Map[{lab, #, cturnKind[ev1[lab], #]} &, cturnIdx[ev1[lab]]]], labels], 1];
Print["  C-turns: ", Length[cturnKinds], ";  kinds: ", Tally[cturnKinds[[All, 3]]], ";  hairpins (b1): ", Count[Flatten[Values[ev1], 1], e_ /; e["tag"] === "Cturn(hairpin)"]];
chk["B5: all 56 C-turns (8 of them hairpins at the lift 1) map gamma to s3 gamma and are PAIRED: preceded by a DOWNWARD and followed by an UPWARD passage of E2&E1 in the gap equal to the lift k; so the two legs (one ray on the canonical sheet) and the two connectors on S0 coincide, carry the same pi(gamma) = pi(s3 gamma), and are traversed in opposite directions: the rest cancels exactly (no exception, unlike E7's label-3 connector)",
  Length[cturnKinds] == 56 && AllTrue[cturnKinds, #[[3]] === "paired" &] && AllTrue[posRoots, piC[#] === piC[s3[#]] &]];
chk["B5: no other event lies at the level of C (events at C, C+, C- are starts or C-turns only), and no event at E2&E1 is a U-turn or a pass (so no vertical segment of a representative lies on S0 other than these connectors)",
  AllTrue[Flatten[Values[ev1], 1], (! MemberQ[{"C", "C+", "C-"}, #["corner"]]) || StringStartsQ[#["tag"], "start"] || StringStartsQ[#["tag"], "Cturn"] &] &&
   AllTrue[Flatten[Values[ev1], 1], (#["corner"] =!= "E2&E1") || #["tag"] === "cross" || StringStartsQ[#["tag"], "start"] &]];
Module[{bad = ev1["2"], j},
  j = cturnIdx[bad][[1]];
  bad[[j + 1]] = Append[bad[[j + 1]], "n" -> 99];
  ctrl["B5: a corrupted C-turn (the following E2&E1 passage moved to another gap) is detected", cturnKind[bad, j] === "bad"]];
Module[{bad = ev1["3"], j},
  j = cturnIdx[bad][[2]];
  bad[[j - 1]] = Append[bad[[j - 1]], "dir" -> "up"];
  ctrl["B5: an unpaired C-turn (the preceding E2&E1 passage upward instead of downward) is detected", cturnKind[bad, j] === "unpaired"]];

(* ================================================================================================= *)
section["B6  symbolic identities"];
(* the arm roots as monomials in w (b1 REPORT section 2); dlog-vectors in the basis dlog w_1..w_8 *)
wv[j_] := UnitVector[8, j];
dE = {wv[1], wv[2] - wv[1], wv[3] - wv[2]};
dF = {wv[7], wv[6] - wv[7], wv[5] - wv[6], wv[4] - wv[5], wv[3] - wv[4]};
dG = {wv[8], wv[3] - wv[8]};
chk["B6: arm products: dlog(e1 e2 e3) = dlog(f1 .. f5) = dlog(g1 g2) = dlog w3 (e1 e2 e3 = Q1^2 Q2 w3, f1 .. f5 = Q7^4 Q6^3 Q5^2 Q4 w3, g1 g2 = Q8 w3), so the product of the roots of each arm has slope 1 on the canonical sheet",
  Total[dE] === wv[3] && Total[dF] === wv[3] && Total[dG] === wv[3] &&
   Module[{w1, w2, w3, w4, w5, w6, w7, w8, e, f, g},
    e = {w1, Qv[1] w2/w1, Qv[1] Qv[2] w3/w2}; f = {w7, Qv[7] w6/w7, Qv[7] Qv[6] w5/w6, Qv[7] Qv[6] Qv[5] w4/w5, Qv[7] Qv[6] Qv[5] Qv[4] w3/w4}; g = {w8, Qv[8] w3/w8};
    zeroQ[Times @@ e - Qv[1]^2 Qv[2] w3] && zeroQ[Times @@ f - Qv[7]^4 Qv[6]^3 Qv[5]^2 Qv[4] w3] && zeroQ[Times @@ g - Qv[8] w3]]];
pr[g_, b_] := g . cartE8 . b;
al[k_] := UnitVector[8, k];
cartA[n_] := SparseArray[{{i_, i_} -> 2, {i_, j_} /; Abs[i - j] == 1 -> -1}, {n, n}] // Normal;
phiA[roots_] := Inverse[cartA[Length[roots]]] . roots;     (* fundamental weights of the A_n chain, in its simple roots *)
coefChain[g_, roots_] := Module[{ph = phiA[roots], n = Length[roots], c},
   c = Table[pr[g, ph[[k]]], {k, n}]; Join[{c[[1]]}, Table[c[[k]] - c[[k - 1]], {k, 2, n}], {-c[[n]]}]];
coefC[g_] := coefChain[g, {al[1], al[2]}];
coefQ[g_] := coefChain[g, {al[7], al[6], al[5], al[4]}];
coefG[g_] := coefChain[g, {al[8]}];
splitVec[g_] := (g[[3]]/30) wv[3] + coefC[g] . dE + coefQ[g] . dF + coefG[g] . dG;
chk["B6: THE E8 SPLIT FORM: for all 120 positive roots, <gamma, dX'> = sum_j <gamma, alpha_j> dlog w_j equals (gamma_3/30) dlog w3 + sum over the arms of traceless per-root coefficients c_i(gamma) dlog(root i) (cubic from the A2 weights of (alpha_1, alpha_2), quintic from the A4 weights of (alpha_7, alpha_6, alpha_5, alpha_4), quadratic (alpha_8)); each arm's coefficients sum to 0",
  Length[posRoots] == 120 && AllTrue[posRoots, (# . cartE8 - splitVec[#]) === ConstantArray[0, 8] && Total[coefC[#]] == 0 && Total[coefQ[#]] == 0 && Total[coefG[#]] == 0 &]];
chk["B6: the per-root coefficients reproduce the simple roots: alpha_1 -> e1/e2, alpha_2 -> e2/e3, alpha_7 -> f1/f2, alpha_6 -> f2/f3, alpha_5 -> f3/f4, alpha_4 -> f4/f5, alpha_8 -> g1/g2; and Cart.(1/3, 2/3, 1, 4/5, 3/5, 2/5, 1/5, 1/2) = (0, 0, 1/30, 0, 0, 0, 0, 0) (the base coefficient, LR8/b1 4 (b))",
  coefC[al[1]] == {1, -1, 0} && coefC[al[2]] == {0, 1, -1} && coefQ[al[7]] == {1, -1, 0, 0, 0} && coefQ[al[6]] == {0, 1, -1, 0, 0} && coefQ[al[5]] == {0, 0, 1, -1, 0} &&
   coefQ[al[4]] == {0, 0, 0, 1, -1} && coefG[al[8]] == {1, -1} && coefC[al[4]] == {0, 0, 0} && coefQ[al[1]] == {0, 0, 0, 0, 0} &&
   cartE8 . {1/3, 2/3, 1, 4/5, 3/5, 2/5, 1/5, 1/2} == {0, 0, 1/30, 0, 0, 0, 0, 0}];
ctrl["B6: the E7 base coefficient gamma_3/12 does not reproduce <alpha_3, dX'> for E8", ((1/12) wv[3] + coefC[al[3]] . dE + coefQ[al[3]] . dF + coefG[al[3]] . dG) =!= al[3] . cartE8];
cornerData = <|"E2&E1" -> {"cubic", {2, 3}, {al[2]}}, "p1" -> {"cubic", {1, 2, 3}, {al[1], al[2]}}, "E4&E5" -> {"quintic", {4, 5}, {al[4]}},
   "E5&E6" -> {"quintic", {3, 4, 5}, {al[5], al[4]}}, "E6&E7" -> {"quintic", {2, 3, 4, 5}, {al[6], al[5], al[4]}}, "p7" -> {"quintic", {1, 2, 3, 4, 5}, {al[7], al[6], al[5], al[4]}},
   "p8" -> {"quadratic", {1, 2}, {al[8]}}|>;
coefArm[arm_, g_] := Switch[arm, "cubic", coefC[g], "quintic", coefQ[g], "quadratic", coefG[g]];
projPerp[g_, roots_] := Module[{G = Table[pr[a, b], {a, roots}, {b, roots}], v = pr[g, #] & /@ roots}, g - (LinearSolve[G, v] . roots)];
decompOK[cd_] := Module[{arm, I0, roots}, {arm, I0, roots} = cd;
   AllTrue[posRoots, Function[g, Module[{gi = projPerp[g, roots], ga, ca, ci, cbar},
       ga = g - gi; ca = coefArm[arm, ga]; ci = coefArm[arm, gi]; cbar = Mean[coefArm[arm, g][[I0]]];
       AllTrue[Complement[Range[Length[ca]], I0], ca[[#]] == 0 &] && Total[ca[[I0]]] == 0 && AllTrue[I0, ci[[#]] == cbar &] &&
        AllTrue[Complement[{"cubic", "quintic", "quadratic"}, {arm}], coefArm[#, ga] == ConstantArray[0, Length[coefArm[#, ga]]] &] && ga[[3]] == 0]]]];
chk["B6: for every isolated corner p (W_p generated by the corner's simple roots: E2&E1 <s2>, p1 <s1, s2>, E4&E5 <s4>, E5&E6 <s5, s4>, E6&E7 <s6, s5, s4>, p7 <s7, s6, s5, s4>, p8 <s8>) and all 120 positive roots: the corner part (the projection onto the span of the roots of W_p) has per-root coefficients supported on I_p with zero sum and none on the other arms or the base; the rest has coefficients equal to the mean cbar on I_p",
  AllTrue[Keys[cornerData], decompOK[cornerData[#]] &]];
ctrl["B6: a wrong decomposition (W_p generated by alpha_6, alpha_5 only at E6&E7) does not give a rest constant on I_p = {2, 3, 4, 5}", ! decompOK[{"quintic", {2, 3, 4, 5}, {al[6], al[5]}}]];
Module[{n = 5, I0 = {3, 4, 5}, c, nu, s, cbar, restDens, slope, epsF},
  c = Array[cc, n]; nu = Array[nn, n]; s = Array[ss, n]; cbar = Total[c[[I0]]]/Length[I0];
  restDens = g3/30 nu3 + cA . nA + Total[c[[Complement[Range[n], I0]]] nu[[Complement[Range[n], I0]]]] + cbar (nu3 - Total[nu[[Complement[Range[n], I0]]]]);
  slope = g3/30 + cA . sA + Total[c[[Complement[Range[n], I0]]] s[[Complement[Range[n], I0]]]] + cbar (1 - Total[s[[Complement[Range[n], I0]]]]);
  epsF = (g3/30 + cbar) (nu3 - 1) + cA . (nA - sA) + Total[(c[[#]] - cbar) (nu[[#]] - s[[#]]) & /@ Complement[Range[n], I0]];
  chk["B6: eps = (gamma_3/30 + cbar)(nu_3 - 1) + sum_{other arms} c (nu - s) + sum_{i not in I_p} (c_i - cbar)(nu_i - s_i), using prod_{i in I_p} mu_i = (Q-monomial) w3/prod_{i not in I_p} mu_i (identity; E5&E6, I = {3,4,5})",
   zeroQ[restDens - slope - epsF /. {cA -> {ca1, ca2, ca3}, nA -> {na1, na2, na3}, sA -> {sa1, sa2, sa3}}]]];
(* per-root chart formulas *)
Module[{v, lam},
  chk["B6 p8: g1 = g v, g2 = g (1 - v) with v^2 - v = lamEx = -Q8 w3/g^2: g1 + g2 = g, g1 g2 = Q8 w3; dlog lamEx = dlog w3 - 2 dlog g",
   zeroQ[(g v + g (1 - v)) - g] && zeroQ[(g v g (1 - v)) - q8 w3s /. v -> (1 + Sqrt[1 + 4 lam])/2 /. lam -> -q8 w3s/g^2] && zeroQ[D[Log[-q8 w3s/g^2], w3s] - 1/w3s]]];
Module[{sA0, c0, al0, lamE},
  al0 = (1 - sA0^2)/3; c0 = (1 - sA0)/3; lamE = (c0^2 (1 - 2 c0) - be0)/sA0^3;
  chk["B6 p1: with sA^2 = 1 - 3 al, c = (1 - sA)/3: (sA v + c)^3 - (sA v + c)^2 + al (sA v + c) - be = sA^3 (v^3 - v^2 + lamEx), lamEx = (c^2 (1 - 2c) - be)/sA^3; e_i = a1 (sA v_i + c)",
   zeroQ[(sA0 v + c0)^3 - (sA0 v + c0)^2 + al0 (sA0 v + c0) - be0 - sA0^3 (v^3 - v^2 + lamE)]]];
chk["B6 p1: dlog(K - be) = [dlog be - rhoN dlog K]/(1 - rhoN), rhoN = K/be; and for e = a1 (sA v + c): dlog e - s = dlog a1 + [(W - s) + W (Lam' - 1) + dlog sA + x (dlog c - s)]/(1 + x), x = c/(sA v), dlog v = W Lam' (identity in the derivatives)",
  zeroQ[D[Log[KK[x] - be[x]], x] - ((D[be[x], x]/be[x]) - (KK[x]/be[x]) (D[KK[x], x]/KK[x]))/(1 - KK[x]/be[x])] &&
   Module[{ee = a1f[x] (sAf[x] vf[x] + cf[x]), xx = cf[x]/(sAf[x] vf[x]), Wl},
    Wl = D[vf[x], x]/vf[x];   (* = W Lam' *)
    zeroQ[D[Log[ee], x] - s0 - (D[Log[a1f[x]], x] + ((WW - s0) + WW (Lp - 1) + D[Log[sAf[x]], x] + xx (D[Log[cf[x]], x] - s0))/(1 + xx)) /. {Lp -> Wl/WW}]]];
Module[{G},
  G = 1 - al0/v + be0/v^2;
  chk["B6 E2&E1: v^3 - v^2 + al v - be = v^2 (v - G(v)), G = 1 - al/v + be/v^2; at a fixed point (1 - G'(vB)) dvB = -dal/vB + dbe/vB^2; e2 = a1 (1 - vB) v, e3 = a1 (1 - vB)(1 - v), v^2 - v = -be/(vB (1 - vB)^2) give e1 e2 e3 = a1^3 be",
   zeroQ[v^3 - v^2 + al0 v - be0 - v^2 (v - G)] && zeroQ[(D[G, al0] /. v -> vB0) + 1/vB0] && zeroQ[(D[G, be0] /. v -> vB0) - 1/vB0^2] &&
    zeroQ[(a1 vB0) (a1 (1 - vB0) v) (a1 (1 - vB0) (1 - v)) - a1^3 be0 /. v -> (1 + Sqrt[1 + 4 lamX])/2 /. lamX -> -be0/(vB0 (1 - vB0)^2)]]];
(* E4&E5 (d3-quint 1 (b)): P(v) = v^5 - v^4 + a v^3 - b v^2 + c v - e, b = k6 a^2, c = k5 k6^2 a^3, e = bt k5^2 k6^3 a^4 *)
Module[{Pq, Cv, Qd, p1q, p2q, FX2, FX3, FW},
  Pq = vv^5 - vv^4 + aq vv^3 - k6q aq^2 vv^2 + k5q k6q^2 aq^3 vv - btq k5q^2 k6q^3 aq^4;
  p1q = k5q k6q aq Wq/X3q; p2q = btq k5q^2 k6q^2 aq^2/X3q;
  Cv = vv^3 - (1 - p1q) vv^2 + aq X2q vv - k6q aq^2 X3q; Qd = vv^2 - p1q vv + p2q;
  FX2 = 1 - (1 - p1q) k5q k6q Wq/X3q - btq k5q^2 k6q^2 aq/X3q; FX3 = 1 - X2q k5q Wq/X3q - (1 - p1q) btq k5q^2 k6q/X3q; FW = 1 - X2q btq k5q/X3q;
  chk["B6 E4&E5: the chart identity of d3-quint: P - C Qd = a (F_X2 - X2) v^3 - k6 a^2 (F_X3 - X3) v^2 + k5 k6^2 a^3 (F_W - W) v; so at the fixed point P = C(v) (v^2 - p1 v + p2), and lamEx = -p2/p1^2 = -bt X3/W^2",
   zeroQ[Pq - Cv Qd - (aq (FX2 - X2q) vv^3 - k6q aq^2 (FX3 - X3q) vv^2 + k5q k6q^2 aq^3 (FW - Wq) vv)] && zeroQ[-p2q/p1q^2 + btq X3q/Wq^2]];
  chk["B6 E4&E5: the small pair v4 = p1 u, v5 = p1 (1 - u), u^2 - u = lamEx, has v4 + v5 = p1, v4 v5 = p2; dlog v4 = dlog p1 + W(u) dlog lamEx with W(u) = (u - 1)/(2u - 1); dlog lamEx = dlog bt + dlog X3 - 2 dlog W; dF_W/dbt = -X2 k5/X3, dF_X3/dbt = -(1 - p1) k5^2 k6/X3, dF_X2/dbt = -k5^2 k6^2 a/X3",
   zeroQ[(p1q uu + p1q (1 - uu)) - p1q] && zeroQ[(p1q uu p1q (1 - uu)) - p2q /. uu -> (1 + Sqrt[1 + 4 lamX])/2 /. lamX -> -p2q/p1q^2] &&
    zeroQ[((uu - 1)/(2 uu - 1)) - (lamX/(uu (2 uu - 1)) /. lamX -> uu^2 - uu)] && zeroQ[D[FW, btq] + X2q k5q/X3q] && zeroQ[D[FX3, btq] + (1 - p1q) k5q^2 k6q/X3q] &&
    zeroQ[D[FX2, btq] + k5q^2 k6q^2 aq/X3q]]];
chk["B6 roots: for a simple root v of v^3 - A v^2 + B v - Gam (the factor C of E4&E5), dv = (v^2 dA - v dB + dGam)/C'(v); for a simple root of v^2 - S v + Pr (E5&E6's factor Qd), dv = (v dS - dPr)/(2v - S)",
  Module[{F3 = vf[x]^3 - Af[x] vf[x]^2 + Bf[x] vf[x] - Gf[x], F2 = vf[x]^2 - Sf[x] vf[x] + Prf[x], sol3, sol2},
   sol3 = Solve[D[F3, x] == 0, vf'[x]][[1, 1, 2]]; sol2 = Solve[D[F2, x] == 0, vf'[x]][[1, 1, 2]];
   zeroQ[sol3 - (vf[x]^2 Af'[x] - vf[x] Bf'[x] + Gf'[x])/(3 vf[x]^2 - 2 Af[x] vf[x] + Bf[x])] && zeroQ[sol2 - (vf[x] Sf'[x] - Prf'[x])/(2 vf[x] - Sf[x])]]];
(* E5&E6 (d3-quint 1 (b)): unknowns (p, P = p q) *)
Module[{Pq, bh, q, t1, alp, bep, Qd, Cu, Fp, FP},
  bh = btq k5q^2; q = PPq/pq; t1 = k6q aq q;
  alp = (k5q - (1 - t1) k6q bh/pq)/(pq q^2); bep = bh pq^2/PPq^3;
  Pq = vv^5 - vv^4 + aq vv^3 - k6q aq^2 vv^2 + k5q k6q^2 aq^3 vv - bh k6q^3 aq^4;
  Qd = vv^2 - (1 - t1) vv + aq pq; Cu = vv^3 - t1 vv^2 + t1^2 alp vv - t1^3 bep;
  Fp = 1 - (1 - t1) k6q q - k6q^2 aq q^2 alp; FP = 1 - (1 - t1) k6q q^2 alp - k6q^2 aq bh/pq;
  chk["B6 E5&E6: the chart identity of d3-quint: P - Qd Cu = a (F_p - p) v^3 + k6 a^2 (P - F_P) v^2 with Qd = v^2 - (1 - t1) v + a p, Cu(t1 y) = t1^3 (y^3 - y^2 + al' y - be'), al' = (k5 - (1 - t1) k6 bh/p)/(p q^2), be' = bh p^2/P^3",
   zeroQ[Pq - Qd Cu - (aq (Fp - pq) vv^3 + k6q aq^2 (PPq - FP) vv^2)] && zeroQ[(Cu /. vv -> t1 yv) - t1^3 (yv^3 - yv^2 + alp yv - bep)]];
  chk["B6 E5&E6: dal'/dbh = -(1 - t1) k6/(p^2 q^2) (so dal' ~ delta dbh ~ delta y), dF_P/dbh = -(1 - t1) k6 q^2 dal'/dbh - k6^2 a/p, dF_p/dbh = -k6^2 a q^2 dal'/dbh (the bh-derivatives of the chart maps)",
   zeroQ[D[alp, btq]/k5q^2 + (1 - t1) k6q/(pq^2 q^2)] && zeroQ[D[FP, btq]/k5q^2 - (-(1 - t1) k6q q^2 D[alp, btq]/k5q^2 - k6q^2 aq/pq)] &&
    zeroQ[D[Fp, btq]/k5q^2 + k6q^2 aq q^2 D[alp, btq]/k5q^2]]];
(* E6&E7 (d3-a3 0, A2): the deflation and the big-root map *)
Module[{Pq, al3, al4, bf, E1, E2, E3, E4, Gv},
  al3 = al2q^2 k6q; al4 = al2q^3 k5q; bf = al2q^4 Btq;
  Pq = vv^5 - vv^4 + al2q vv^3 - al3 vv^2 + al4 vv - bf;
  E4 = bf/vBq; E3 = (al4 - E4)/vBq; E2 = (al3 - E3)/vBq; E1 = (al2q - E2)/vBq;
  Gv = 1 - al2q/vv + al2q^2 k6q/vv^2 - al2q^3 k5q/vv^3 + al2q^4 Btq/vv^4;
  chk["B6 E6&E7: P(v) = v^4 (v - G(v)) with G = 1 - al2/v + al2^2 k6/v^2 - al2^3 k5/v^3 + al2^4 Bt/v^4; dG/dBt = al2^4/v^4 (so dvB ~ al2^4 dBt ~ delta^4 y); if P(vB) = 0 then P = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4) with E4 = bf/vB, E3 = (al4 - E4)/vB, E2 = (al3 - E3)/vB, E1 = (al2 - E2)/vB = 1 - vB",
   zeroQ[Pq - vv^4 (vv - Gv)] && zeroQ[D[Gv, Btq] - al2q^4/vv^4] &&
    zeroQ[Together[(Pq - (vv - vBq) (vv^4 - E1 vv^3 + E2 vv^2 - E3 vv + E4)) /. Btq -> (vBq^5 - vBq^4 + al2q vBq^3 - al3 vBq^2 + al4 vBq)/al2q^4]] &&
    zeroQ[Together[(E1 - (1 - vBq)) /. Btq -> (vBq^5 - vBq^4 + al2q vBq^3 - al3 vBq^2 + al4 vBq)/al2q^4]]];
  Module[{E2w = al3/vBq, E1w},
   E1w = (al2q - E2w)/vBq;
   ctrl["B6 E6&E7: with the E3-term dropped from E2 (E2 = al3/vB) the deflation identity fails", ! zeroQ[Together[(Pq - (vv - vBq) (vv^4 - E1w vv^3 + E2w vv^2 - E3 vv + E4)) /.
         Btq -> (vBq^5 - vBq^4 + al2q vBq^3 - al3 vBq^2 + al4 vBq)/al2q^4]]]]];
chk["B6 E6&E7: the Moebius chart f_{k+1} = b1 E1 S (u_k + c1)/(1 + c2 u_k) gives M(u) = S u (1 + c1/u)/(1 + c2 u), so dlog f_{k+1} = dlog b1 + dlog E1 + dlog S + dlog u_k + d phi_k, phi_k = log(1 + c1/u_k) - log(1 + c2 u_k) (identity of the factors and of the logarithmic derivatives)",
  zeroQ[(b1s E1s S0s (uk + c1s)/(1 + c2s uk)) - b1s E1s S0s uk (1 + c1s/uk)/(1 + c2s uk)] &&
   zeroQ[D[Log[Sf[x] (uf[x] + c1f[x])/(1 + c2f[x] uf[x])], x] - (D[Log[Sf[x]], x] + D[Log[uf[x]], x] + D[Log[1 + c1f[x]/uf[x]] - Log[1 + c2f[x] uf[x]], x])]];

(* ================================================================================================= *)
section["B7  the tropical slopes of the rest are constant on each region"];
slopeTab = <|"cubic" -> {{200, {0, 0, 1}}, {204, {0, 1/2, 1/2}}, {Infinity, {1/3, 1/3, 1/3}}},
   "quintic" -> {{201, {0, 0, 0, 0, 1}}, {203, {0, 0, 0, 1/2, 1/2}}, {206, {0, 0, 1/3, 1/3, 1/3}}, {210, {0, 1/4, 1/4, 1/4, 1/4}}, {Infinity, {1/5, 1/5, 1/5, 1/5, 1/5}}},
   "quadratic" -> {{202, {0, 1}}, {Infinity, {1/2, 1/2}}}|>;
genSlopes[arm_] := Module[{cs = SortBy[armCorners[arm], lev[#] &], n, m, out = {}, cur},
   m = Switch[arm, "cubic", 3, "quintic", 5, "quadratic", 2];
   cur = Append[ConstantArray[0, m - 1], 1];
   Do[Module[{k = Count[cur, x_ /; x =!= 0] + 1, top},
      AppendTo[out, {lev[c], cur}];
      cur = Join[ConstantArray[0, m - k], ConstantArray[1/k, k]]], {c, cs}];
   AppendTo[out, {Infinity, cur}]; out];
chk["B7: the per-root slope tables (roots by decreasing modulus) are generated by the corner table (at an A_k corner the k + 1 smallest roots pass from (0, 1/k, .., 1/k) to 1/(k + 1) each), and every row sums to 1 (the product of the roots of an arm is a Q-monomial times w3)",
  AllTrue[Keys[slopeTab], genSlopes[#] === slopeTab[#] &] && AllTrue[Values[slopeTab], AllTrue[#[[All, 2]], Total[#] == 1 &] &]];
chk["B7: no maximal interval contains in its interior a corner level of an other arm or the level 199 of the base: every other arm and the base have constant tropical slopes on every region, so the rest slope s_p(gamma) is constant on B_p",
  AllTrue[Keys[maxInt], Function[p, AllTrue[others[p], Function[A, AllTrue[If[A === "base", {199}, lev /@ armCorners[A]],
        ! (maxInt[p][[1]] < # && (maxInt[p][[2]] === Infinity || # < maxInt[p][[2]])) &]]]]]];
ctrl["B7: a wrong slope table (the quintic on 203..206 with slopes (0, 1/4, 1/4, 1/4, 1/4)) disagrees with the corner table", genSlopes["quintic"][[3, 2]] =!= {0, 1/4, 1/4, 1/4, 1/4}];

(* ================================================================================================= *)
section["B8  E6&E7 as a rest chart on [Sb, S5] = [204 + 1/2, 206 - 5/16]: rates of the stored tri-poly majorants (implicit route for the Phi terms)"];
(* Per-root formula (REPORT 3.5 (D-E67)): f_{k+1} = b1 E1 M(u_k), M(u) = S u (1 + c1/u)/(1 + c2 u), u_k the roots of u^4 - u^3 = lamEx, dlog u_k = W_k Lam',
   Lam' = 1 + theta'.  nu(f_{k+1}) - s_k = dlog b1 + dlog E1 + dlog S + (W_k - s_k) + W_k theta' + dphi_k, and IMPLICITLY
     dphi_k = [dc1 - c1 W_k Lam']/(u_k (1 + c1/u_k)) - [u_k dc2 + c2 u_k W_k Lam']/(1 + c2 u_k)          (identity, B6),
   with |c1/u_k| <= X1 <= 1/2, |c2 u_k| <= X2 <= 1/2 (Tier S validity), |u_k| <= 2 and 1/|u_k| <= (2 e^Theta/y)^(1/3) (e67-c C5), W_k bounded by the A3 WIDE bottom at
   the POINT (|lamEx| <= 1/12).  theta, S, c1, c2, mu, vB are holomorphic in lambda on the chart's range INCLUDING the A3 critical value (only the model roots branch
   there): their Cauchy bounds of radius 1/2 in log lambda hold on the usable range (d3-a3 6), with the stored tri-poly majorants. *)
e67 = dat["E6E7"];
triFns = <|"ThetaS" -> e67["ThetaS"], "c1" -> e67["chart"]["c1"], "c2" -> e67["chart"]["c2"], "Sminus1" -> e67["chart"]["Sminus1"],
   "muMinus1" -> e67["aux"]["muMinus1"], "vBminus1" -> e67["aux"]["vBminus1"], "PhiBarS" -> e67["PhiBarS"]|>;
monos = Map[monoList, triFns];
Print["  monomials: ", Map[If[# === $Failed, "FAILED", Length[#]] &, monos]];
chk["B8: every stored majorant is a sum of c delta^al y^be with rational c >= 0 (monotone tri-polys in ep, yh = delta^2/y, yu = delta^2 y)", AllTrue[Values[monos], # =!= $Failed &]];
oLo = Sb - 206; oHi = (206 - dS5) - 206;
rateOK[ms_, extra_ : 0] := AllTrue[ms, Function[m, Module[{r = Function[o, m[[2]] - m[[3]] o + extra o]}, r[oLo] >= -oLo/3 && r[oHi] >= -oHi/3]]];
minRate[ms_, o_] := Min[(#[[2]] - #[[3]] o) & /@ ms];
Print["  minimal monomial rates at o = -3/2 (L = 204.5) and o = -5/16 (L = 205.6875): ", Map[{minRate[#, oLo], minRate[#, oHi]} &, monos], ";  r_quintic there: ", {-oLo/3, -oHi/3}];
chk["B8: on [204 + 1/2, 206 - 5/16] every monomial delta^al y^be of Theta_S, S - 1, c2, mu - 1, vB - 1 has rate al - be o >= r_quintic(L) = (206 - L)/3 = -o/3 (linear in o: checked at both ends); so theta', dlog S, dc2, c2 u_k (|u_k| <= 2), dlog mu (hence dlog E1), dlog vB (the root f1) are dominated by e^{-r_quintic t} (Cauchy: factor e^{|be|/2} per monomial)",
  AllTrue[KeyTake[monos, {"ThetaS", "Sminus1", "c2", "muMinus1", "vBminus1"}], rateOK[#] &]];
chk["B8: every monomial of c1 times the factor 1/|u_k| <= (2 e^Theta)^(1/3) y^(-1/3) (rate o/3 < 0) still has rate al - be o + o/3 >= r_quintic on [204 + 1/2, 206 - 5/16]: the terms dc1/u_k and (c1/u_k) W_k Lam' are dominated (equality at 204 + 1/2, where the rate of the delta-term c1 ~ A2/3 is 1 + o/3 = 1/2)",
  rateOK[monos["c1"], 1/3]];
ctrl["B8: the same majorants on [204 + 1/16, 206 - 5/16] do NOT all dominate r_quintic (the E6&E7 chart error L - 204 is too slow below 204 + 1/2: the band is needed there)",
  ! AllTrue[KeyTake[monos, {"ThetaS", "Sminus1", "c2", "muMinus1", "vBminus1"}], Function[ms, AllTrue[ms, Function[m, Module[{r = Function[o, m[[2]] - m[[3]] o]}, r[1/16 - 2] >= -(1/16 - 2)/3]]]]]];
Print["  (information) PhiBar_S rates at the ends: ", {minRate[monos["PhiBarS"], oLo], minRate[monos["PhiBarS"], oHi]}, " (the alternative route by Cauchy bounds for Phi itself needs discs avoiding the critical value, i.e. S5 <= 206 - 3/8)"];
(* Theta_S at the point (t >= 8, offset in [oLo, oHi]): each monomial non-increasing in t at fixed offset (al - be o >= 0, checked) *)
valPt[ms_] := Total[Map[Function[m, Module[{rmin = Min[m[[2]] - m[[3]] oLo, m[[2]] - m[[3]] oHi]}, m[[1]] expBounds[-8 rmin][[2]]]], ms]];
chk["B8: every monomial of Theta_S has a non-negative rate al - be o at both ends of [204 + 1/2, 206 - 5/16] (non-increasing in t at fixed offset)",
  AllTrue[monos["ThetaS"], Min[#[[2]] - #[[3]] oLo, #[[2]] - #[[3]] oHi] >= 0 &]];
thPt = rndUp[valPt[monos["ThetaS"]], 12];
Print["  Theta_S at the points of [204 + 1/2, 206 - 5/16], t >= 8: <= ", sci[thPt]];
discLam = yUp[dS5] expBounds[thPt][[2]];
chk["B8 margin m5: S5 <= 206 - 5/16: at every point of [204 + 1/2, S5], |lambda^ex_{E6&E7}| <= e^{-5/2} e^{Theta} = " <> ToString[N[discLam, 7]] <>
   " <= 1/12 < 27/256: the A3 WIDE bottom bound (W_k bounded, |W_k - s_k| <= C3w3 |lamEx|^(1/3), C1w3 |lamEx|) and 1/|u_k| <= (2/|lamEx|)^(1/3) hold there", discLam <= 1/12 && 1/12 < 27/256];
ctrl["B8 margin m5 is needed: at S5 = 206 - 9/32 the point reaches |lambda^ex| >= e^{-9/4 - Theta} > 1/12 (the A3 WIDE bottom range is left; 27/256 is the critical value)",
  expBounds[-9/4 - thPt][[1]] > 1/12];
chk["B8: the offsets [-3/2, -5/16] of [204 + 1/2, 206 - 5/16] lie in the E6&E7 Tier S CAUCHY range " <> ToString[e67["rangeS"]["cauchy"], InputForm] <> " (d3-a3 6: the discs of radius 1/2 in log lambda about it stay in the certified region, where theta, A, c1, c2, S, vB, mu are holomorphic and bounded by their majorants; Phi only off lambda*)",
  e67["rangeS"]["cauchy"][[1]] <= Sb - 206 && 206 - dS5 - 206 <= e67["rangeS"]["cauchy"][[2]] && e67["rangeS"]["pointwise"] == {-2, 3/2} && e67["rangeS"]["cauchy"] == {-31/16, 23/16}];

(* ================================================================================================= *)
section["B9  the C-piece boundary term at S0 (corner part at C, by parts; E7 F5)"];
chk["B9: the L-term of the corner part at C (the term -(1/2)<gamma, alpha_3> dL, by parts) has its boundary values at S0 bounded by LBar ~ 1.10712 delta |w3|, |w3| <= e^{(S0 - 199) t} + nu: rate 200 - S0 >= 5/12 on W*, and 200 - S0 >= min(S0 - 199, 200 - S0) = the crossing rate at S0 (C top tail, E2&E1 A1 bottom tail): covered by rho_S(S0)",
  AllTrue[{199 + 21/64, 199 + 1/2, 199 + 7/12}, (200 - #) >= 5/12 && (200 - #) >= Min[# - 199, 200 - #] &] && StringContainsQ[ToString[dat["C"]["Theta"]["LBar"], InputForm], "ep"]];

(* ================================================================================================= *)
section["B11  the certified premises of the per-root derivations (Lemma DENS, REPORT 3.5) and the exterior-domain rates"];
vNum[x_] := If[NumericQ[x], x, Infinity];
(* d3-cub (association validity: threshold, maxOverRange) *)
cubOK[file_, keys_] := AllTrue[keys, Module[{v = dat[file]["validity"][#]}, NumericQ[v["maxOverRange"]] && v["maxOverRange"] <= v["threshold"]] &];
chk["B11: E2&E1 (Tier S): |vB - 1| <= tau <= 1/10, |G'| <= LipG <= 1/2, |be/(al vB)| <= beta <= 1/2, q <= 1/2, uniq <= 1, Theta <= 1/3 (maxima over the usable range; used: |1 - vB| >= c0 delta^2, (1 - G')^(-1) <= 2)",
  cubOK["E2E1", {"tau", "LipG", "beta", "q", "uniq", "Theta", "pairSmall"}]];
chk["B11: p1: xPhi <= 1/2 (so 1/|1 + x_i| <= 2), Xb <= 1/2 and q <= 1/2 (so |rhoN| = |K/be| <= (Xb + q)/(1 - q) <= ... < 1, 1/(1 - rhoN) bounded), w1 <= 1/2, 3A <= 1/2, Theta <= 1/3",
  cubOK["p1", {"xPhi", "Xb", "q", "w1", "threeA", "Theta", "pairLarge"}] && Module[{xb = dat["p1"]["validity"]["Xb"]["maxOverRange"], q = dat["p1"]["validity"]["q"]["maxOverRange"]}, (xb + q)/(1 - q) < 1/2]];
chk["B11: p8: q <= 1/2, uniq <= 1, Theta <= 1/3", cubOK["p8", {"q", "uniq", "Theta"}]];
quintRowsOK[lst_] := AllTrue[lst, NumericQ[#[[2]]] && NumericQ[#[[3]]] && #[[2]] <= #[[3]] &];
chk["B11: E4&E5 Tier S: every validity row <= its threshold (" <> ToString[Length[dat["E4E5"]["validityS"]]] <> " rows: base self-map and contraction, node, the (X2, X3, W) self-map and the scaled-norm contraction rows (<= 1/2, so ||(I - DF)^(-1)|| <= 2 in the scaled norm), the Rouche root separations |v1| > 4 delta > |v2| > 4 delta^2 > |v3| > 2 max(|v4|, |v5|), Theta <= 1/3)",
  quintRowsOK[dat["E4E5"]["validityS"]] && AllTrue[Select[dat["E4E5"]["validityS"], StringContainsQ[#[[1]], "contraction: "] &], #[[2]] <= 1/2 &]];
chk["B11: E5&E6 Tier S: every validity row <= its threshold (" <> ToString[Length[dat["E5E6"]["validityS"]]] <> " rows: the (p, P) contraction rows <= 1/2, 3|al'| <= 1/8 (|s'|^2 >= 7/8), |x| <= 1/8 (so |rho'| <= 1/2 with q), xPhi <= 1/2, |v2/v1| <= 1/2, max|triple|/|v2| <= 1/2, Theta <= 1/3)",
  quintRowsOK[dat["E5E6"]["validityS"]]];
chk["B11: E6&E7 Tier S: every validity quantity with a numerical threshold is <= it (|vB - 1| <= 1/50, |mu - 1|, |iota'|, |jota'| <= 1/8, the Moebius-chart conditions <= 1/2, X1, X2 <= 1/2, Theta <= 1/3)",
  AllTrue[Keys[e67["validityS"]], Module[{v = e67["validityS"][#]}, ! NumericQ[v["threshold"]] || v["max"] <= v["threshold"]] &]];
(* the base-data derivative: a_j analytic in u = 1/w3 on |u| < 4/ep with |a_j - 1| <= rhoStar (N1); for L >= 199 + 21/64 and t >= 8, |lambda_C| >= e^{21/8},
   |u| <= 1/(|lambda_C| - nu) <= 2/|lambda_C|; Cauchy on |u' - u| < 4/ep - |u|: |dlog a_j/d ell| <= rhoStar |u| |nu_3| / ((1 - rhoStar)(4/ep - |u|)) <= Ka ep e^{-(L - 199) t} *)
Module[{lamMin = expBounds[21/8][[1]], Ka},
  Ka = 2 rhoS (1 + (133537/100000)/lamMin)/((1 - rhoS) (4 - eB/(lamMin - nuS)));
  chk["B11: base data: |dlog a_j/d ell| <= Ka ep e^{-(L - 199) t} for L >= 199 + 21/64, t >= 8, with Ka = " <> sci[Ka] <> " (Cauchy in u = 1/w3 on |u| < 4/ep, N1; |nu_3| <= 1 + Kw/|lambda_C|, N2 (c)): rate L - 199 + 1/2 > r_base",
   Ka < 1/1000 && lamMin > 2 nuS]];
(* exterior domains (E6's power-series argument): theta_A bounded (<= Theta_A) and holomorphic on {|lambda| >= rho_A}, rho_A = e^{s_min t}, including lambda = oo
   (removable singularity), so theta_A = sum_n theta_n lambda^{-n}, |theta_n| <= Theta_A rho_A^n, |dtheta_A/d ell| <= Theta_A (rho_A/y)/(1 - rho_A/y)^2: rate L - L_A - s_min *)
Module[{sP1 = dat["p1"]["rangeWidened"][[1]], sP8 = dat["p8"]["rangeWidened"][[1]]},
  chk["B11 exterior domains: p1 (pointwise range [" <> ToString[sP1, InputForm] <> ", oo)) and p8 ([" <> ToString[sP8, InputForm] <> ", oo)) are certified up to lambda = oo with Theta <= 1/3; on B_p7 (and wherever they are read on their top side) the power-series bound gives |dtheta/d ell| at the rates L - 204 - s_min(p1) >= r_cubic and L - 202 - s_min(p8) >= r_quad on [206, oo) (and the per-root identities of B6 give the same rates directly)",
   dat["p1"]["rangeWidened"][[2]] === Infinity && dat["p8"]["rangeWidened"][[2]] === Infinity && sP1 < 0 && sP8 < 0 &&
    AllTrue[Range[206, 400, 1/4], ((# - 204 - sP1) >= rCub[#] && (# - 202 - sP8) >= rQuad[#]) &] &&
    dat["p1"]["validity"]["Theta"]["maxOverRange"] <= 1/3 && dat["p8"]["validity"]["Theta"]["maxOverRange"] <= 1/3]];
chk["B11 exterior domains: the rate of the power-series bound dominates for ALL L >= 206 (HAND: (L - 204 - s_min) - (L - 204)/3 = (2/3)(L - 204) - s_min > 0 and (L - 202 - s_min) - (L - 202)/2 = (L - 202)/2 - s_min > 0 since s_min < 0; the grid above confirms it)",
  dat["p1"]["rangeWidened"][[1]] < 0 && dat["p8"]["rangeWidened"][[1]] < 0 && Simplify[(LL - 204 - sm) - (LL - 204)/3 - ((2/3) (LL - 204) - sm)] === 0 && Simplify[(LL - 202 - sm) - (LL - 202)/2 - ((LL - 202)/2 - sm)] === 0];

(* ================================================================================================= *)
section["B10  data/rest.m (status CERTIFIED only if every check so far passed)"];
Module[{st = If[nFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED", "FAILED"], out},
  out = <|"status" -> st,
    "note" -> "agent w5-rest (E8 workflow 5, D4), 18 Oct 2026: the rest (the E8 lem:E6Irest) for t >= 8 and every split set S in W* (t_band = 8: w5-band certifies the band for all t >= 8). L = Re ell/t is the level. Proof: REPORT.txt section 3; tails: data/tails.m (w8r-a.wls); the true C pieces: data/major2.m (w8r-c.wls). Hypotheses: H-sheet (discharged by w5-rep, rep.m section 4), H-band (discharged by w5-band, band.m), the certified LR8D4 charts.",
    "tD" -> 8,
    "tailRates" -> <|"base" -> Function[L, L - 199], "cubic" -> Function[L, Piecewise[{{200 - L, L <= 200}, {Min[(L - 200)/2, (204 - L)/2], L <= 204}}, (L - 204)/3]],
      "quintic" -> Function[L, Piecewise[{{201 - L, L <= 201}, {Min[(L - 201)/2, (203 - L)/2], L <= 203}, {Min[(L - 203)/3, (206 - L)/3], L <= 206}, {Min[(L - 206)/4, (210 - L)/4], L <= 210}}, (L - 210)/5]],
      "quadratic" -> Function[L, Piecewise[{{202 - L, L <= 202}}, (L - 202)/2]]|>,
    "breakPoints" -> breaks,
    "pieces" -> <|"base" -> {{{199, Infinity}, L - 199}},
      "cubic" -> {{{-Infinity, 200}, 200 - L}, {{200, 202}, (L - 200)/2}, {{202, 204}, (204 - L)/2}, {{204, Infinity}, (L - 204)/3}},
      "quintic" -> {{{-Infinity, 201}, 201 - L}, {{201, 202}, (L - 201)/2}, {{202, 203}, (203 - L)/2}, {{203, 204 + 1/2}, (L - 203)/3}, {{204 + 1/2, 206}, (206 - L)/3},
        {{206, 208}, (L - 206)/4}, {{208, 210}, (210 - L)/4}, {{210, Infinity}, (L - 210)/5}},
      "quadratic" -> {{{-Infinity, 202}, 202 - L}, {{202, Infinity}, (L - 202)/2}}|>,
    "band" -> <|"range" -> {Sa, Sb}, "certified" -> bandCert, "rate" -> Function[L, Min[(L - 203)/3, (206 - L)/3]],
      "bandRecord" -> <|"file" -> "LR8D5/w5-band/data/band.m", "sha256" -> sibBand[[2]], "status" -> bandRec["status"], "tBand" -> bandRec["tD"], "Kroots" -> bandK|>,
      "hypothesis" -> "H-band (w5-band; DISCHARGED: band.m CERTIFIED, t_band = 8, K(gamma) <= Kroots = 2.85139): for t >= 8 on [203 + 7/16, 204 + 9/16] the quintic-arm part of every <gamma, dX'> of the canonical chart is its tropical slope times d ell plus eps d ell, |eps| <= K (e^{-(L - 203) t/3} + e^{-(206 - L) t/3}) (terms of the base rate L - 199 or faster allowed); |dlog f_i/d ell - 1/3| (i = 3, 4, 5), |dlog f_2/d ell| <= C e^{-(206 - L) t}, |dlog f_1/d ell| <= C e^{-(210 - L) t}"|>,
    "regions" -> <|"order" -> regionNames,
      "definition" -> "B_C = (-oo, S0], B_E2&E1 = [S0, S1], B_E4&E5 = [S1, S2], B_p8 = [S2, S3], B_E5&E6 = [S3, S4], B_p1 = [S4, S5], B_E6&E7 = [S5, S6], B_p7 = [S6, oo); a vertical segment on a split line belongs to the region below it",
      "otherArms" -> others, "maximalIntervals" -> maxInt,
      "restRate" -> restRateExplicit,
      "serving" -> <|
        "E2&E1" -> {{"base", "N2 (c)", "[S0, S1]"}, {"quintic", "E4&E5 (bottom side, A1 bottom tail)", "[S0, S1]"}, {"quadratic", "p8 (bottom side)", "[S0, S1]"},
          {"cubic invariant e1", "E2&E1 (corner chart)", "[S0, S1]"}},
        "E4&E5" -> {{"base", "N2 (c)", "[S1, S2]"}, {"cubic", "E2&E1 (top side, A1 top tail)", "[S1, max(S1, 200 + 7/64)]"}, {"cubic", "p1 (bottom side, A2 bottom tails)", "[max(S1, 200 + 7/64), S2]"},
          {"quadratic", "p8 (bottom side)", "[S1, S2]"}, {"quintic invariant f1, f2, f3", "E4&E5 (corner chart)", "[S1, S2]"}},
        "p8" -> {{"base", "N2 (c)", "[S2, S3]"}, {"cubic", "p1 (bottom side)", "[S2, S3]"}, {"quintic", "E4&E5 (top side, A1 top tail)", "[S2, max(S2, 201 + 5/32)]"},
          {"quintic", "E5&E6 (bottom side, A2 WIDE2 bottom)", "[max(S2, 201 + 5/32), S3]"}},
        "E5&E6" -> {{"base", "N2 (c)", "[S3, S4]"}, {"cubic", "p1 (bottom side)", "[S3, S4]"}, {"quadratic", "p8 (top side, A1 top tail)", "[S3, S4]"},
          {"quintic invariant f1, f2", "E5&E6 (corner chart)", "[S3, S4]"}},
        "p1" -> {{"base", "N2 (c)", "[S4, S5]"}, {"quintic", "E5&E6 (top side, A2 WIDE top)", "[S4, max(S4, 203 + 1/2)]"}, {"quintic", "the band (H-band)", "[max(S4, 203 + 1/2), min(S5, 204 + 1/2)]"},
          {"quintic", "E6&E7 (bottom side, A3 WIDE bottom; Cauchy bounds of its stored majorants)", "[min(S5, 204 + 1/2), S5]"}, {"quadratic", "p8 (top side)", "[S4, S5]"}},
        "E6&E7" -> {{"base", "N2 (c)", "[S5, S6]"}, {"cubic", "p1 (top side)", "[S5, S6]"}, {"quadratic", "p8 (top side)", "[S5, S6]"}, {"quintic invariant f1", "E6&E7 (deflation)", "[S5, S6]"}},
        "p7" -> {{"base", "N2 (c)", "[S6, oo)"}, {"cubic", "p1 (top side, exterior domain)", "[S6, oo)"}, {"quadratic", "p8 (top side, exterior domain)", "[S6, oo)"}},
        "C" -> {{"all", "node chart (d3-node N1-N5)", "(-oo, S0]: the rest vanishes on the start pieces and cancels on all 56 C-turns"}}|>,
      "extraTerms" -> Association[KeyValueMap[#1 -> ({#[[1]], #[[2]], #[[3]], "dominated by " <> #[[4]]} & /@ #2) &, extras]],
      "chartHandovers" -> <|"cubicAsOtherArm" -> hC, "quinticAsOtherArm" -> hQ, "quinticBand" -> {Sa, Sb}|>|>,
    "admissibleSplits" -> <|"windowsTierS" -> <|"S0" -> wS["S0"]["S"], "S1" -> wS["S1"], "S2" -> wS["S2"]["S"], "S3" -> wS["S3"], "S4" -> wS["S4"]["S"], "S5" -> wS["S5"]["fixed"], "S6" -> wS["S6"]["S"]|>,
      "admissible" -> admissible,
      "margins" -> <|"m1 (E4&E5 A1 bottom, S1 <= 201 - 1/4)" -> m1B[[1]], "m2 (p8 A1 bottom, S2 <= 201 + 43/64)" -> m2B, "m3 (E5&E6 A2 bottom, S3 <= 203 - 1/4)" -> m3B[[1]],
        "m4 (p1 A2 bottom, S4 <= 203 + 17/32)" -> m4B, "m5 (E6&E7 A3 WIDE bottom at the points, S5 <= 206 - 5/16)" -> discLam|>,
      "why" -> "the tails of w8r-a apply to the other arms up to the region boundaries: A1 bottom and A2 bottom (WIDE2) for |lambda^ex| <= 7/50, A3 bottom (WIDE) for |lambda^ex| <= 1/12 at the points; tops |lambda^ex| >= 1/2; |lambda^ex| bounded locally from the chart formulas"|>,
    "BC" -> "on B_C the rest contributes nothing: the starts at C carry alpha_3 (rest 0, also on their connectors); all 56 C-turns (8 hairpins) are paired: the two legs and the two connectors on S0 coincide and carry the same pi(gamma) (B5, both event files)",
    "constants" -> "|eps| <= K(gamma) K0 sum_{A in others(p)} e^{-r_A(L) t}, K(gamma) = |gamma_3|/30 + sum over the arms and roots of |c_i(gamma)|; K0 a finite sum of products of certified t-independent chart constants (base rho*, nu, Kw; contraction constants and polydisc radii of the charts; Rouche separations; the tail constants of data/tails.m at the margin ranges; the band constant K of H-band); not evaluated, independent of t >= 8 and of S in W*",
    "E6E7restChart" -> <|"interval" -> {Sb, 206 - dS5}, "majorantsUsed" -> {"ThetaS", "c1 (times 1/|u_k| <= (2 e^Theta/y)^(1/3))", "c2", "Sminus1", "muMinus1", "vBminus1"}, "route" -> "implicit differentiation of f_{k+1} = b1 E1 S (u_k + c1)/(1 + c2 u_k): Cauchy bounds only for theta, S, c1, c2, mu, vB (holomorphic through lambda*); PhiBarS recorded for information", "minRates" -> Map[{minRate[#, oLo], minRate[#, oHi]} &, monos], "ThetaAtPoints" -> thPt|>,
    "S0boundary" -> "the C-piece L-term at S0 has rate 200 - S0 >= 5/12, >= the crossing rate min(S0 - 199, 200 - S0)",
    "hypotheses" -> {"H-sheet (w5-rep, E7 MAJOR-1; DISCHARGED by w5-rep, rep.m sha256 " <> sibRep[[2]] <> ", REPORT section 4): along every representative the canonical chart point is the upper-sheet point (base data in the polydisc 1/100, w3 the upper node root; above S0 N2 (b); on the C pieces |w3| >= (7/10) e^{-t/2}, and >= (3/4) e^{-t/2} by data/major2.m)",
      "H-band (w5-band; DISCHARGED by w5-band, band.m sha256 " <> sibBand[[2]] <> "): see band", "the certified LR8D4 chart data (sha256 in inputs)"},
    "scripts" -> <|"w8r-lib.wl" -> sha[myDir <> "w8r-lib.wl"], "w8r-b.wls" -> sha[myDir <> "w8r-b.wls"], "w8r-a.wls" -> sha[myDir <> "w8r-a.wls"]|>,
    "inputs" -> Join[Association[(# -> pins[#][[2]]) & /@ {"corners", "asm", "E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7", "base", "C", "ev1", "ev2", "group"}], <|"data/tails.m" -> sha[tailsFile], "data/major2.m" -> sha[major2File], "LR8D5/w5-rep/data/rep.m" -> sibRep[[2]], "LR8D5/w5-band/data/band.m" -> sibBand[[2]]|>],
    "tails" -> tails, "major2" -> major2|>;
  Global`pkgPut[out, myDir <> "data/rest.m"];
  Print["  written data/rest.m with status ", st, "   sha256 ", sha[myDir <> "data/rest.m"]];
  Module[{back = Global`pkgGet[myDir <> "data/rest.m"]},
   chk["B10: data/rest.m written and re-read; its tail-rate functions and rest rates agree with this script on the grid", back["status"] === "CERTIFIED" &&
     AllTrue[Keys[rateFn], Function[a, AllTrue[testPts, back["tailRates"][a][#] == rateFn[a][#] &]]] && back["regions"]["restRate"]["p1"][204] == 1/3]]];

summaryExit[];
