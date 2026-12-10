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
(* w8r-c.wls -- agent w5-rest (E8 workflow 5): E7's MAJOR-2 for E8, THE GEOMETRY OF THE TRUE C PIECES IN THE zeta-PLANE.  A perturbation certificate in
   exact rational arithmetic, for all t >= 8 (port of the E7 role's w5r-c.wls with the E8 node data: arg r = pi/20, DeltaBar of LR8D4/d3-node local-C.m).
   Notation (LR8D4/d3-node): ep = e^{-t/2} <= eB = 18317/10^6, r = e^{i pi/20} ep, zeta = w3/r.  On the node sheet |w3| >= ep/4 the true node map is
     F(zeta) := lambda_C(r zeta) = 1 + r^2 - r (zeta + 1/zeta) + Delta(zeta),   Delta(zeta) := Delta_C(r zeta)   (d3-node 2.1 (iii), exact),
   with Delta_C analytic on |w3| > ep/4 (base fixed point, N1) and |Delta_C(w3)| <= DeltaBar(|w3|) (N3 (a), exact majorant of local-C.m, a polynomial in
   (ep, 1/|w3|) with non-negative coefficients).  G(zeta) := (F - 1 - r^2)/(-r) = J(zeta) + eta(zeta), J = zeta + 1/zeta, eta = -Delta/r:
     |eta(zeta)| <= etaBar(rho) := DeltaBar(ep rho)/ep  for |zeta| >= rho;   |eta'(zeta)| <= etaBarP(rho) := 2 DeltaBar(20 ep rho/33)/(ep rho)  for |zeta| >= rho >= 33/80.
   THE C PIECES (LR8/b1 (S1)-(S4), LR8 b1/b2 events): the start of label 6 (C-, w3 = +r: zeta near +1), the start of label 1 (C+, w3 = -r: zeta near -1)
   and all 56 C-turns (lifts (1, k) of u_1 at C+: the same ray in the lambda_C-plane as the start of label 1; both legs lift to the same zeta-path) are the
   lifts on the canonical sheet of the rays lambda_C = lambda*_t e^x, x >= 0, from the true critical values lambda*_t = F(zeta_c) to the split line S0.
   With s := |lambda*_t| (e^x - 1)/ep:  G(zeta(s)) = M(s) := M_0 + s u,  M_0 = G(zeta_c),  u = e^{i 19 pi/20} lambda*_t/|lambda*_t|  (-1/r = e^{i 19 pi/20}/ep).
   STATEMENTS CERTIFIED (all t >= 8; rho_c = 1/4, rho_b = 3/4, s1 = 1/50, Kc = 2): M1 the critical points (Rouche for G'); M2 the local part; M3 the exterior
   lift (contraction onto the exterior Joukowski preimage); M4 matching, |zeta| >= 3/4 along every C piece, the upper root for |lambda_C| >= 2; M5 lengths.
   C6 numerical sanity at t = 8 (NOT a proof; w8r-num.wl).  Controls: Kc = 3/2, s1 = 1/10, s1 = 1/400, eta x 200, rho_c = 1/10 must fail. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w8r-lib.wl"];
doNum = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nonum");
Print["w8r-c.wls   ", DateString[], "   (MAJOR-2 for E8: the true C pieces in the zeta-plane; exact)   numerical sanity: ", doNum, "   lib ", sha[myDir <> "w8r-lib.wl"], "   self ", sha[myDir <> "w8r-c.wls"]];

rhoC = 1/4; rhoB = 3/4; s1 = 1/50; Kc = 2;

(* ================================================================================================= *)
section["C0  inputs: eB, sin/cos(pi/20), the node-chart majorant DeltaBar (LR8D4/d3-node/data/local-C.m)"];
chk["C0: eB = 18317/10^6 >= e^{-4} (= d3-node's eB)", eBcertQ];
chk["C0: local-C.m is the file certified by d3-node and re-run byte-identically by v-ver and v-rev4 (pinned sha256)", pinsOK[{"C", "base"}]];
datC = loadPin["C"];
chk["C0: d3-node's eB equals this script's eB (the majorants are capped at ep^40 with the cap valid for ep <= eB)", datC["eB"] == eB];
DB = datC["Theta"]["DeltaBar"];
chk["C0: DeltaBar is a function of (ep, zz = |w3|) only; as a function of (ep, YY = 1/zz) it is a polynomial with non-negative rational coefficients (non-decreasing in ep, non-increasing in |w3|)",
  Complement[Variables[DB], {ep, zz}] === {} && Module[{p = Expand[DB /. zz -> 1/YY]}, PolynomialQ[p, {ep, YY}] && AllTrue[CoefficientRules[p, {ep, YY}][[All, 2]], (# >= 0 && Element[#, Rationals]) &]]];
chk["C0: certified rational bounds of pi, sin(pi/20) and cos(pi/20) (alternating series): sin(pi/20) in [" <> ToString[N[sin20Lo, 12]] <> ", " <> ToString[N[sin20Hi, 12]] <> "], cos(pi/20) in [" <>
   ToString[N[cos20Lo, 12]] <> ", " <> ToString[N[cos20Hi, 12]] <> "]",
  piLo < Pi < piHi && sin20Lo <= Sin[Pi/20] <= sin20Hi && cos20Lo <= Cos[Pi/20] <= cos20Hi && sin20Lo > 0 && cos20Hi < 1 && piHi/20 < 1];
etaE[rho_] := Expand[(DB /. zz -> rho ep)/ep];
etaPE[rho_] := Expand[2 (DB /. zz -> 20 rho ep/33)/(ep rho)];
monoOK = AllTrue[Join[etaE /@ {1 - rhoC, rhoB}, etaPE /@ {1 - rhoC, rhoB}], monoEpQ];
chk["C0: etaBar(rho) and etaBarP(rho) (rho = 3/4) are polynomials in ep with non-negative coefficients and exponents (non-decreasing in ep): their values at eB bound all t >= 8", monoOK];
Print["  min ep-exponents: etaBar(3/4) ", minEpExp[etaE[3/4]], ", etaBarP(3/4) ", minEpExp[etaPE[3/4]]];
chk["C0: the Cauchy bound for eta' is used only at |zeta| >= 3/4 >= 33/80 (the disc of radius 1/2 in log w3 stays in |w3| >= ep/4), e^{1/2} <= 33/20", 3/4 >= 33/80 && expBounds[1/2][[2]] <= 33/20];
etaBc = rndUp[etaE[1 - rhoC] /. ep -> eB, 15];
etaBb = rndUp[etaE[rhoB] /. ep -> eB, 15];
etaPb = rndUp[etaPE[rhoB] /. ep -> eB, 15];
Print["  at t = 8: etaBar(3/4) <= ", sci[etaBb], ",  etaBarP(3/4) <= ", sci[etaPb]];

(* ================================================================================================= *)
section["C1 (M1)  the critical points of the node in the chart: Rouche for G' = 1 - 1/zeta^2 + eta'"];
lhsR[eps_] := eps (2 - eps)/(1 + eps)^2;
Module[{rhs = rndUp[etaPE[1 - rhoC] /. ep -> eB, 15]},
  chk["C1: on |zeta -+ 1| = 1/4: |1 - 1/zeta^2| >= " <> sci[lhsR[rhoC]] <> " > etaBarP(3/4) = " <> sci[rhs] <> ": G' has exactly one zero in each B(+-1, 1/4), all t >= 8", lhsR[rhoC] > rhs]];
critCheck[kc_] := Module[{e2 = Expand[etaPE[1 - kc eB^2]/ep^2]}, {monoEpQ[e2], kc (2 - kc eB^2)/(1 + kc eB^2)^2, rndUp[e2 /. ep -> eB, 15]}];
Module[{cc = critCheck[Kc]},
  Print["  Kc = ", Kc, ": lhs/ep^2 >= ", N[cc[[2]], 8], ", rhs/ep^2 <= ", N[cc[[3]], 8]];
  chk["C1: on |zeta -+ 1| = Kc e^{-t} (Kc = 2): lhs > rhs for all t >= 8 (lhs/ep^2 non-increasing, rhs/ep^2 non-decreasing in ep): the zero zeta_c of G' in B(+-1, 1/4) satisfies |zeta_c -+ 1| <= 2 e^{-t}",
   cc[[1]] && cc[[2]] > cc[[3]]]];
Module[{cc = critCheck[3/2]},
  ctrl["C1: Kc = 3/2 is too small for this Rouche argument (lhs/ep^2 = " <> ToString[N[cc[[2]], 6]] <> " < rhs/ep^2 = " <> ToString[N[cc[[3]], 6]] <> ")", ! (cc[[2]] > cc[[3]])]];
Module[{keta = datC["criticalPoints"]["Keta"]},
  chk["C1: consistent with d3-node N5 (the alpha_3-wall points, i.e. the C1 fixed points, lie within Keta e^{-t} of +-1, Keta = " <> ToString[N[keta, 6]] <> " <= Kc): the wall point is the zero of G' in B(+-1, 1/4) (cited identification, d3-node N5)",
   keta <= Kc]];
epsC = Kc eB^2;

(* ================================================================================================= *)
section["C2 (M2)  the local part D_c = B(+-1, 1/4)"];
chk["C2: algebra: J(zeta) - J(zeta_c) = (zeta - zeta_c)(zeta zeta_c - 1)/(zeta zeta_c); J(zeta) -+ 2 = (zeta -+ 1)^2/zeta; zeta zeta_c - 1 = zeta (zeta_c -+ 1) +- (zeta -+ 1)",
  zeroQ[(zz1 + 1/zz1) - (zc + 1/zc) - (zz1 - zc) (zz1 zc - 1)/(zz1 zc)] && zeroQ[(zz1 + 1/zz1) - 2 - (zz1 - 1)^2/zz1] && zeroQ[(zz1 + 1/zz1) + 2 - (zz1 + 1)^2/zz1] &&
   Expand[zz1 zc - 1 - (zz1 (zc - 1) + (zz1 - 1))] === 0 && Expand[zz1 zc - 1 - (zz1 (zc + 1) - (zz1 + 1))] === 0];
mC[rc_, ec_] := (rc - ec) (rc - (1 + rc) ec)/((1 + rc) (1 + ec));
Module[{mc = mC[rhoC, epsC]},
  hC = mc - 2 etaBc;
  Print["  m_c >= ", N[mc, 8], ",  2 etaBar(3/4) <= ", sci[2 etaBc], ",  h_c := m_c - 2 etaBar >= ", N[hC, 8]];
  chk["C2: m_c > 2 etaBar(3/4): Rouche gives exactly two zeros of H = G - G(zeta_c) in D_c (with multiplicity); H(zeta_c) = H'(zeta_c) = 0, so zeta_c is the only zero", mc > 2 etaBc && epsC/(1 - epsC) < rhoC];
  chk["C2: |H| >= h_c on the boundary of D_c and s_1 = 1/50 < h_c: for 0 < s <= s_1 the equation H = s u has exactly two solutions in D_c, both simple, and a solution path cannot reach the boundary", hC > s1];
  ctrl["C2: s_1 = 1/10 is not below h_c", ! (hC > 1/10)]];

(* ================================================================================================= *)
section["C3  the target M(s) = M_0 + s u: the small quantities (arg r = pi/20)"];
Module[{eEtaK = etaE[1 - Kc eB^2]},
  chk["C3: etaBar(1 - Kc eB^2) is a polynomial in ep with non-negative coefficients and exponents", monoEpQ[eEtaK]];
  m0 = rndUp[epsC^2/(1 - epsC) + (eEtaK /. ep -> eB), 15]];
kap0 = rndUp[2 eB + eB^2 + eB m0, 15];
kapU = rndUp[kap0/sqrtLo[1 - kap0^2], 15];
sigU = rndDn[sin20Lo (1 - kapU^2/2) - cos20Hi kapU, 15];
cu = rndUp[sqrtHi[1 - sigU^2], 15];
Print["  m0 <= ", sci[m0], ",  kap0 <= ", N[kap0, 8], ",  kapU <= ", N[kapU, 8], ",  Im u >= sigU = ", N[sigU, 8], ",  |Re u| <= cu = ", N[cu, 8]];
chk["C3: |M_0 -+ 2| <= m0, |lambda*_t - 1| <= kap0 = 2 ep + ep^2 + ep m0 (lambda*_t = (1 -+ r)^2 - r mu_0), |arg lambda*_t| <= kapU = kap0/sqrt(1 - kap0^2) < pi/20 (so 19 pi/20 + arg lambda* lies in (pi/2, pi)), sigU > 0, cu < 1",
  kapU < piLo/20 && sigU > 0 && cu < 1];
chk["C3: Im u = sin(19 pi/20 + arg lambda*) = sin(pi/20 - arg lambda*) >= sin(pi/20)(1 - kapU^2/2) - cos(pi/20) kapU (cos k >= 1 - k^2/2, sin k <= k): certified with sin(pi/20) >= sin20Lo, cos(pi/20) <= cos20Hi",
  zeroQ[TrigExpand[Sin[19 Pi/20 + xx]] - TrigExpand[Sin[Pi/20 - xx]]]];

(* ================================================================================================= *)
section["C4 (M3, M4)  the exterior lift for s >= s_1: the contraction T(zeta) = phi(M(s) - eta(zeta)) on D(s) = B(phi(M(s)), R(s))"];
chk["C4: algebra: phi' = phi/sqrt(m^2 - 4) for phi = (m + sqrt(m^2 - 4))/2; |phi| <= (|m| + |m^2 - 4|^(1/2))/2 gives |phi'| <= 1/2 + |m|/(2|m^2 - 4|^(1/2)); (phi -+ 1)^2 = (m -+ 2) phi",
  zeroQ[D[(mm + Sqrt[mm^2 - 4])/2, mm] - ((mm + Sqrt[mm^2 - 4])/2)/Sqrt[mm^2 - 4]] &&
   zeroQ[(((mm + Sqrt[mm^2 - 4])/2) - 1)^2 - (mm - 2) ((mm + Sqrt[mm^2 - 4])/2)] && zeroQ[(((mm + Sqrt[mm^2 - 4])/2) + 1)^2 - (mm + 2) ((mm + Sqrt[mm^2 - 4])/2)]];
mP = m0 + etaBb;
chk["C4 (b0): s_1 sigU > m0 + etaBar(3/4): Im(M(s) - eta) >= s sigU - m0 - etaBar > 0 for all s >= s_1 (M(s) - eta never meets the cut [-2, 2])", s1 sigU > mP];
ctrl["C4 (b0): s_1 = 1/400 is too small for the positivity of Im(M - eta)", ! (1/400 sigU > mP)];
boxes = Module[{b = {}, a = s1, nx}, While[a < 64, nx = a 5/4; AppendTo[b, {a, nx}]; a = nx]; b];
Send = Last[boxes][[2]];
boxRes[{a_, b_}, etB_, etP_, mp_] := Module[{dn, sst, qv, df, php, R},
   dn = a - mp; sst = Min[Max[4 cu, a], b]; qv = sst^2 - 8 cu sst + 16; df = sqrtLo[qv] - mp;
   If[dn <= 0 || df <= 0, Return[<|"ok" -> False|>]];
   php = 1/2 + (2 + mp + b)/(2 sqrtLo[dn df]); R = etB php;
   <|"ok" -> True, "php" -> php, "R" -> R, "b1" -> (1 - R >= rhoB), "b2" -> (php etP <= 1/2), "dn" -> dn, "df" -> df|>];
tailRes[S_, etB_, etP_, mp_] := Module[{php = 1/2 + (2 + mp + S)/(2 (S - 4 - mp)), R}, R = etB php;
   <|"ok" -> (S - 4 - mp > 0), "php" -> php, "R" -> R, "b1" -> (1 - R >= rhoB), "b2" -> (php etP <= 1/2)|>];
chk["C4: the near-end distance |m -+ 2| >= s - mP and the far-end distance |m +- 2| >= sqrt(s^2 - 8 cu s + 16) - mP for m in B(M(s), etaBar) (|4 +- s u|^2 >= 16 - 8 s |Re u| + s^2); s^2 - 8 cu s + 16 >= 16 (1 - cu^2) > 0 is minimal at s = 4 cu",
  zeroQ[Expand[(ss - 4 cuS)^2 + 16 (1 - cuS^2) - (ss^2 - 8 cuS ss + 16)]] && 16 (1 - cu^2) > 0];
res = boxRes[#, etaBb, etaPb, mP] & /@ boxes;
tres = tailRes[Send, etaBb, etaPb, mP];
Print["  ", Length[boxes], " boxes from s_1 = 1/50 to ", N[Send, 6], " (ratio 5/4), and the tail s >= ", N[Send, 6], ";  max Phi' = ", N[Max[Append[res[[All, "php"]], tres["php"]]], 6],
  ",  max R = ", sci[Max[Append[res[[All, "R"]], tres["R"]]]], ",  max contraction Phi' etaBarP = ", sci[Max[Append[res[[All, "php"]], tres["php"]]] etaPb], ",  min far distance ", N[Min[res[[All, "df"]]], 6]];
chk["C4 (b1, b2): on every box and on the tail: D(s) lies in |zeta| >= 1 - R(s) >= rho_b = 3/4, T maps D(s) into itself (|T(zeta) - phi(M)| <= etaBar(3/4) Phi'(s) = R(s)) and contracts (Phi' etaBarP(3/4) <= 1/2)",
  AllTrue[res, TrueQ[#["ok"]] && TrueQ[#["b1"]] && TrueQ[#["b2"]] &] && TrueQ[tres["ok"]] && TrueQ[tres["b1"]] && TrueQ[tres["b2"]]];
chk["C4: on the tail s >= S_end the bound 1/2 + (2 + mP + s)/(2 (s - 4 - mP)) is non-increasing in s, so its value at S_end bounds it",
  zeroQ[D[(2 + c + ss)/(2 (ss - 4 - c)), ss] + (6 + 2 c)/(2 (ss - 4 - c)^2)]];
R1 = Max[res[[All, "R"]]];
gUp[x_] := (x + sqrtHi[x^2 + 4 x])/2;
Module[{dist = gUp[m0 + s1] + res[[1]]["R"]},
  Print["  matching at s_1: |phi(M(s_1)) -+ 1| + R(s_1) <= ", N[dist, 8], " (against rho_c = 1/4)"];
  chk["C4 (M4): D(s_1) lies in D_c = B(+-1, 1/4): g(m0 + s_1) + R(s_1) < rho_c (|phi -+ 1|^2 <= |m -+ 2| (1 + |phi -+ 1|)); with s_1 < h_c the lift is matched", dist < rhoC];
  ctrl["C4 (M4): with rho_c = 1/10 the matching fails (the exterior preimage at s_1 is " <> ToString[N[gUp[m0 + s1], 4]] <> " from +-1)", ! (dist < 1/10)]];
Module[{bad = boxRes[#, 200 etaBb, 200 etaPb, m0 + 200 etaBb] & /@ boxes},
  ctrl["C4: an eta inflated by 200 (etaBar, etaBarP x 200) fails the certificate (b0, b1 or b2 on some box)",
   ! (200 etaBb + m0 < s1 sigU && AllTrue[bad, TrueQ[#["ok"]] && TrueQ[#["b1"]] && TrueQ[#["b2"]] &])]];
chk["C4: 3/4 e^{-1/2} >= 33/80: every Cauchy disc of radius 1/2 in log w3 about a C piece lies in |w3| >= (33/80) e^{-t/2} (> e^{-t/2}/4), where the d3-node bounds (DeltaBar, LBar and their Cauchy bounds) hold",
  (3/4)/expBounds[1/2][[2]] >= 33/80];
Module[{nu2 = loadPin["base"]["upperRoot"]["nuAtLam0"]},
  chk["C4 (M4): for |lambda_C| >= 2 (offset >= 3/32 above 199) the lift is the unique root of the node equation in the chart (d3-node N2 (b): nu(2) = " <> ToString[N[nu2, 8]] <> "), i.e. the upper root, continued analytically up to S0 <= 199 + 7/12 (node chart usable range)",
   nu2 <= 1001/1000 && loadPin["base"]["upperRoot"]["offsetFrom"] == 3/32 && datC["range"]["offsetMaxCauchy"] == 7/12]];

(* ================================================================================================= *)
section["C5 (M5)  the length of the lift in log zeta (for the C-piece estimates of the located bound)"];
Module[{Lbox, Kt, Rt = tres["R"]},
  Lbox = Total[MapThread[Function[{bx, rr}, (bx[[2]] - bx[[1]]) 2 rr["php"]/Max[rhoB, bx[[1]] - 3 - m0 - rr["R"]]], {boxes, res}]];
  Kt = 2 tres["php"] Send/(Send - 3 - m0 - Rt);
  Lbox = rndUp[Lbox, 10]; Kt = rndUp[Kt, 10];
  Print["  log-length of the lift on [s_1, S_end] <= ", N[Lbox, 8], ";  on [S_end, s]: <= Kt log(s/S_end), Kt = ", N[Kt, 8]];
  Print["  so up to s_2 = (2 - |lambda*|)/ep <= (1 + kap0)/ep (|lambda_C| = 2): log-length <= ", N[Lbox, 6], " + ", N[Kt, 6], " (t/2 + log((1 + kap0)/S_end)); beyond, the upper root has |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C|"];
  chk["C5: for s >= s_1, dzeta/ds (1 + phi' eta') = phi' u gives |dzeta/ds| <= 2 Phi'(s); |zeta| >= max(3/4, s - 3 - m0 - R): the log-length bounds are finite and Kt <= 5/2 (so a C piece has length <= 5t/4 + O(1) in log zeta below |lambda_C| = 2)",
   Lbox < 100 && Kt <= 5/2];
  lenBox = Lbox; lenKt = Kt];
Print["  In D_c (s <= s_1) the path may be replaced, for integrands analytic on D_c, by the segment from zeta_c to zeta(s_1) (Cauchy), of length <= rho_c + 2 e^{-t}."];

(* ================================================================================================= *)
If[doNum,
 section["C6  numerical sanity (NOT part of the proof): the true lift from the exact Levi form, t = 8 and 12 (w8r-num.wl, machine precision)"];
 Global`pkgGet[myDir <> "w8r-num.wl"];
 Module[{okAll = True, nPts = 0},
  Do[Module[{r0, Fz, dFz, zc, lamS, M0, uu, sGrid, zPrev, ok = True, hh = 10.^-6},
     numSetT[t0];
     r0 = Exp[I Pi/20.] Exp[-t0/2.];
     Fz[z_] := nodeLamC[r0 z];
     dFz[z_] := r0 nodeDLamC[r0 z];
     Do[Module[{z = N[sgn] + 0. I, it = 0, stp = 1., worst = Infinity, devJ = 0.},
        While[it < 40 && TrueQ[stp > 10^-14], Module[{f1 = dFz[z], f2}, f2 = (dFz[z + hh] - dFz[z - hh])/(2 hh); stp = Abs[f1/f2]; z = z - f1/f2; it++]];
        zc = z; lamS = Fz[zc]; M0 = (1 + r0^2 - lamS)/r0; uu = Exp[I 19 Pi/20.] lamS/Abs[lamS];
        ok = ok && TrueQ[Abs[zc - sgn] <= Kc Exp[-t0]] && TrueQ[Abs[dFz[zc]] < 10^-10];
        sGrid = Join[{10^-6, 10^-4, 10^-3, 10^-2, 1/50}, Table[1/50 (5/4)^k, {k, 1, 45}], {2000, 5000}];
        zPrev = zc;
        Do[Module[{lamT = lamS - r0 s uu, zz0, zn, k = 0, phiM, st = 1.},
           zz0 = If[s <= 10^-3, Module[{c2 = (dFz[zc + hh] - dFz[zc - hh])/(2 hh), dd, z1, z2},
               dd = Sqrt[2 (lamT - lamS)/c2]; z1 = zc + dd; z2 = zc - dd; If[TrueQ[Im[z1] > Im[z2]], z1, z2]], zPrev];
           zn = zz0;
           While[k < 40 && TrueQ[st > 10^-13 Max[1, Abs[zn]]], Module[{dz = (Fz[zn] - lamT)/dFz[zn]}, st = Abs[dz]; zn = zn - dz; k++]];
           ok = ok && TrueQ[Abs[Fz[zn] - lamT] < 10^-9 Max[1, Abs[lamT]]];
           worst = Min[worst, Abs[zn]];
           phiM = Module[{m = M0 + s uu, sq}, sq = Sqrt[m^2 - 4]; If[TrueQ[Abs[(m + sq)/2] >= 1], (m + sq)/2, (m - sq)/2]];
           If[s >= s1, devJ = Max[devJ, Abs[zn - phiM]]];
           If[s <= s1, ok = ok && TrueQ[Abs[zn - sgn] <= rhoC]];
           nPts++; zPrev = zn], {s, sGrid}];
        Print["  t = ", t0, ", zeta_c near ", sgn, ": |zeta_c -+ 1| e^t = ", N[Abs[zc - sgn] Exp[t0], 5], ", |dF(zeta_c)| = ", sci[Abs[dFz[zc]]],
         ";  along the lift (", Length[sGrid], " points) min |zeta| = ", N[worst, 8], ", max |zeta - phi(M(s))| (s >= s_1) = ", sci[devJ], " (bound R = ", sci[R1], ")"];
        ok = ok && NumericQ[worst] && NumericQ[devJ] && TrueQ[worst >= 3/4] && TrueQ[devJ <= N[R1]];
        okAll = okAll && ok], {sgn, {1, -1}}]],
   {t0, {8, 12}}];
  chk["C6 (sanity): at t = 8, 12 (" <> ToString[nPts] <> " lift points) the true critical points lie within 2 e^{-t} of +-1, the true lifts stay in |zeta| >= 3/4, inside D_c for s <= s_1, and within R of phi(M(s)) for s >= s_1",
   TrueQ[okAll] && nPts == 4 52]]];

(* ================================================================================================= *)
section["C7  data/major2.m (status CERTIFIED only if every check so far passed)"];
Module[{st = If[nFail == 0 && nCtrlSeen == nCtrl, "CERTIFIED", "FAILED"], out},
  out = <|"status" -> st,
    "note" -> "agent w5-rest, w8r-c.wls (18 Oct 2026): E7's MAJOR-2 for E8, the geometry of the true C pieces in the zeta-plane (zeta = w3/r, r = e^{i pi/20} e^{-t/2}), certified for all t >= 8 in exact rational arithmetic from LR8D4/d3-node (DeltaBar of local-C.m, N1, N2 (b), Cauchy bounds). Every C piece (the starts of labels 6 (C-) and 1 (C+) and all 56 C-turns, whose two legs lift to the same zeta-path as the start of label 1) is the lift of the ray lambda_C = lambda*_t e^x, x >= 0, from the true critical point zeta_c. Parameter s = |lambda*_t| (e^x - 1)/ep, u = e^{i 19 pi/20} lambda*_t/|lambda*_t|.",
    "criticalPoint" -> <|"uniqueIn" -> "B(+-1, 1/4)", "Kc" -> Kc, "statement" -> "|zeta_c -+ 1| <= 2 e^{-t} (Rouche; N5: 1.07974 e^{-t} for the alpha_3-wall points)"|>,
    "localPart" -> <|"rhoC" -> rhoC, "hC" -> hC, "s1" -> s1, "statement" -> "for s <= s_1 the lift stays in B(+-1, 1/4) (|zeta| >= 3/4)"|>,
    "exteriorPart" -> <|"rhoB" -> rhoB, "Rmax" -> R1, "statement" -> "for s >= s_1 the lift is the fixed point of a contraction on B(phi(M(s)), R(s)), R(s) <= Rmax; phi = the exterior Joukowski inverse; |zeta| >= 3/4"|>,
    "rhoMin" -> 3/4, "m0" -> m0, "kap0" -> kap0, "kapU" -> kapU, "sigU" -> sigU, "cu" -> cu, "etaBar34" -> etaBb, "etaBarP34" -> etaPb,
    "length" -> <|"boxes" -> lenBox, "Kt" -> lenKt, "Send" -> Send, "statement" -> "log-length of the lift on [s_1, S_end] <= boxes, on [S_end, s] <= Kt log(s/S_end); in B(+-1, 1/4) replace the path by a segment (Cauchy)"|>,
    "upperRoot" -> "for |lambda_C| >= 2 the lift is the upper root (N2 (b)), continued analytically up to S0 <= 199 + 7/12 (node chart)",
    "scripts" -> <|"w8r-lib.wl" -> sha[myDir <> "w8r-lib.wl"], "w8r-c.wls" -> sha[myDir <> "w8r-c.wls"], "w8r-num.wl" -> If[Global`pkgFileExistsQ[myDir <> "w8r-num.wl"], sha[myDir <> "w8r-num.wl"], "absent"]|>,
    "inputs" -> <|"local-C.m" -> pins["C"][[2]], "local-base.m" -> pins["base"][[2]]|>, "numericalSanity" -> doNum|>;
  Global`pkgPut[out, myDir <> "data/major2.m"];
  Print["  written data/major2.m with status ", st, "   sha256 ", sha[myDir <> "data/major2.m"]];
  chk["C7: data/major2.m written and re-read", Module[{b = Global`pkgGet[myDir <> "data/major2.m"]}, b["status"] === "CERTIFIED" && b["rhoMin"] === 3/4]]];

summaryExit[];
