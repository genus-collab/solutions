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
(* w8r-e.wls -- agent w5-rest (E8 workflow lr8d5, D4): CROSS-CHECKS of this agent's rest data (data/rest.m, data/tails.m and the slope formulas of
   w8r-b) against the records of the sibling agents of the same workflow: data/rep.m of w5-rep (the canonical representatives: pieces, roots carried,
   rest slopes, crossings) and data/band.m, data/band-coefficients.m of w5-band (the band).  Exact.  Not an input of the rest lemma: a consistency
   certificate across independent implementations (both sides derive from the corner table and the group data, by different code).
   E0  pins: the sibling records by full sha256; this agent's records CERTIFIED.
   E1  band.m: tD, the band and its certified interval (also in rest.m and rep.m), the rate rho = e^{-(L-203)t/3} + e^{-(206-L)t/3} <= 2 e^{-r t},
       r = the band rate of rest.m = r_quintic; band-coefficients.m: the per-root quintic coefficients and band slopes = this agent's.
   E2  the admissible set: rest.m's W* = rep.m's W* (ends and open/closed flags); the Tier S windows agree.
   E3  the corners: rep.m's level, arm, slots (I_p), W_p simple roots, Puiseux orders = e8-corners.m, w8r-b's corner data, tails.m.
   E4  the 820 pieces: the rest slope s_p(gamma) of every root carried (rep.m restSlopes) = this agent's (split form gamma_3/30 + slope tables +
       W_p-invariant projection; 0 on B_C); s_p well defined (equal below and above L_p) for all 240 roots; the W_C-invariant part has slope 0 on
       (199, 200); the quintic coefficients (rep.m quinticCoef) = coefQ; the roots in B_p1.
   E5  the 811 crossings: the stored tropical slope = this agent's, the stored Puiseux orders = tails.m; the final slopes = gamma_3/30.
   Controls (each must be detected): the E7 coefficient gamma_3/12; a wrong I_p at E6&E7; the quintic slope rows of (203, 206) and (206, 210) swapped;
   the earlier margin S5 <= 206 - 3/8; a wrong A3 bottom order; a wrong band rate. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w8r-lib.wl"];
lr8d5 = StringReplace[myDir, "w5-rest/" ~~ EndOfString -> ""];
Print["w8r-e.wls   ", DateString[], "   (cross-checks against w5-rep and w5-band; exact)   lib ", sha[myDir <> "w8r-lib.wl"], "   self ", sha[myDir <> "w8r-e.wls"]];

(* ================================================================================================= *)
section["E0  inputs"];
sib = <|"rep.m (w5-rep)" -> {lr8d5 <> "w5-rep/data/rep.m", "5e4485c1bf45a3cdd4583ee044d79bb3814d32c98fef37d015221c7dbd6ebb40"},
   "band.m (w5-band)" -> {lr8d5 <> "w5-band/data/band.m", "27c63c4ca9c636a57b5ec12a9dbd5b90290778c0a5030ea559d27e02ed146908"},
   "band-coefficients.m (w5-band)" -> {lr8d5 <> "w5-band/data/band-coefficients.m", "90e2068517323f01a3f4f105bf4e364e41b6e56f1a6671ba8242ee66cbdf875d"}|>;
sibOK = AllTrue[Keys[sib], Module[{h = sha[sib[#][[1]]]}, Print["  ", StringPadRight[#, 32], h, If[h === sib[#][[2]], "  ok", "  MISMATCH"]]; h === sib[#][[2]]] &];
chk["E0: the sibling records have their pinned sha256, and the corner table and the group data theirs (BRIEF-LR8D5 1.6)", sibOK && pinsOK[{"corners", "group"}]];
rep = Global`pkgGet[sib["rep.m (w5-rep)"][[1]]]; band = Global`pkgGet[sib["band.m (w5-band)"][[1]]]; bandCoef = Global`pkgGet[sib["band-coefficients.m (w5-band)"][[1]]];
restFile = myDir <> "data/rest.m"; tailsFile = myDir <> "data/tails.m";
Print["  data/rest.m ", sha[restFile], ";  data/tails.m ", sha[tailsFile]];
rest = Global`pkgGet[restFile]; tails = Global`pkgGet[tailsFile];
chk["E0: rest.m (w8r-b) and tails.m (w8r-a) have status CERTIFIED; rep.m and band.m declare status CERTIFIED",
  rest["status"] === "CERTIFIED" && tails["status"] === "CERTIFIED" && StringStartsQ[rep["status"], "CERTIFIED"] && band["status"] === "CERTIFIED"];

(* ================================================================================================= *)
section["E1  the band record of w5-band"];
bandRate[L_] := Min[(L - 203)/3, (206 - L)/3];
Print["  band.m: levels ", band["band"]["levels"], ", certified ", band["band"]["certifiedLevels"], ", tD ", band["tD"], ";  Kroots (K(gamma) over the 240 roots) ",
  N[band["constants"]["Kroots"], 7], ", KFroots ", N[band["constants"]["KFroots"], 7], ", C1 ", N[band["constants"]["C1"], 7], ", C2 ", N[band["constants"]["C2"], 7],
  ", C3 ", N[band["constants"]["C3"], 7]];
chk["E1: the band [203 + 1/2, 204 + 1/2], certified on [203 + 7/16, 204 + 9/16], tD = 8: identical in band.m (w5-band), rest.m (this agent) and rep.m (w5-rep; region 5 = B_p1)",
  band["tD"] == 8 && rest["tD"] == 8 && band["band"]["levels"] == {203 + 1/2, 204 + 1/2} && band["band"]["certifiedLevels"] == {203 + 7/16, 204 + 9/16} &&
   rest["band"]["range"] == {203 + 1/2, 204 + 1/2} && rest["band"]["certified"] == {203 + 7/16, 204 + 9/16} &&
   rep["band"]["Sa"] == 203 + 1/2 && rep["band"]["Sb"] == 204 + 1/2 && rep["band"]["certified"] == {203 + 7/16, 204 + 9/16} && rep["band"]["region"] == 5];
rhoBand = band["rate"]["rho"];
chk["E1: band.m's rho(L, t) = e^{-(L - 203) t/3} + e^{-(206 - L) t/3} (identity), so rho <= 2 e^{-r(L) t} with r(L) = min((L - 203)/3, (206 - L)/3) = rest.m's band rate = rest.m's r_quintic at every point of the certified band (grid of step 1/64 containing the break 204 + 1/2; all three piecewise linear)",
  Simplify[rhoBand[LL, tt] - (Exp[-(LL - 203) tt/3] + Exp[-(206 - LL) tt/3])] === 0 &&
   AllTrue[Range[203 + 7/16, 204 + 9/16, 1/64], rest["band"]["rate"][#] == bandRate[#] && rest["tailRates"]["quintic"][#] == bandRate[#] &&
      Min[(# - 203)/3, (206 - #)/3] == bandRate[#] &]];
chk["E1: the other band rates are faster than the band rate: f1 (210 - L) and f2 (206 - L) of band.m, >= 1/2 >= r on the certified band",
  Simplify[band["rate"]["f1"][LL, tt] - Exp[-(210 - LL) tt]] === 0 && Simplify[band["rate"]["f2"][LL, tt] - Exp[-(206 - LL) tt]] === 0 &&
   AllTrue[Range[203 + 7/16, 204 + 9/16, 1/64], (206 - #) >= 1/2 >= bandRate[#] &]];
ctrl["E1: a band rate with the A3 bottom order 1/4 on the upper side, e^{-(206 - L) t/4}, is NOT band.m's rho", Simplify[rhoBand[LL, tt] - (Exp[-(LL - 203) tt/3] + Exp[-(206 - LL) tt/4])] =!= 0];

(* ================================================================================================= *)
section["E2  the admissible set W*: rest.m = rep.m"];
symS = Table[Symbol["S" <> ToString[j]], {j, 0, 6}];     (* the split symbols of rep.m; unassigned here *)
flag[x_] := Switch[x, "closed", {False, False}, "left-open", {True, False}, "right-open", {False, True}, "open", {True, True}, _, $Failed];
eqW[wm_] := AllTrue[Range[0, 6], Module[{k = "S" <> ToString[#], s = symS[[# + 1]]},
     wm[k][[1 ;; 2]] == rep["bounds"]["Wstar"][s] && flag[wm[k][[3]]] === rep["bounds"]["WstarOpenEnds"][s]] &];
wMine = rest["admissibleSplits"]["admissible"];
Print["  rest.m W*: ", InputForm[wMine]];
Print["  rep.m  W*: ", InputForm[rep["bounds"]["Wstar"]], "  open ends ", InputForm[rep["bounds"]["WstarOpenEnds"]]];
chk["E2: rest.m's admissible set W* equals w5-rep's W* exactly (ends and open/closed flags): S0 [199 + 21/64, 199 + 7/12], S1 (200, 201 - 1/4], S2 (201, 201 + 43/64], S3 (202, 203 - 1/4], S4 (203, 203 + 17/32], S5 [204 + 1/16, 206 - 5/16], S6 (206, 207 + 7/16]",
  eqW[wMine] && wMine["S5"] == {204 + 1/16, 206 - 5/16, "closed"} && wMine["S1"] == {200, 201 - 1/4, "left-open"} && wMine["S3"] == {202, 203 - 1/4, "left-open"}];
chk["E2: the Tier S windows recorded by both agents agree (rest.m windowsTierS = rep.m bounds windowsTierS, both read from d8asm-a.m)",
  AllTrue[Range[0, 6], rest["admissibleSplits"]["windowsTierS"]["S" <> ToString[#]] == rep["bounds"]["windowsTierS"][symS[[# + 1]]] &]];
ctrl["E2: with the earlier margin S5 <= 206 - 3/8 (Cauchy discs for Phi avoiding the A3 critical value) W* would differ from w5-rep's", ! eqW[Append[wMine, "S5" -> {204 + 1/16, 206 - 3/8, "closed"}]]];

(* ================================================================================================= *)
section["E3  the corners"];
corners = loadPin["corners"]["corners"];
lev = Association[KeyValueMap[#1 -> #2["level"] &, corners]];
gd = loadPin["group"];
cartE8 = "Cart" /. gd; posRoots = "posRoots" /. gd;
allRoots = Join[posRoots, -posRoots];
al[k_] := UnitVector[8, k];
cornerData = <|"E2&E1" -> {"cubic", {2, 3}, {al[2]}}, "p1" -> {"cubic", {1, 2, 3}, {al[1], al[2]}}, "E4&E5" -> {"quintic", {4, 5}, {al[4]}},
   "E5&E6" -> {"quintic", {3, 4, 5}, {al[5], al[4]}}, "E6&E7" -> {"quintic", {2, 3, 4, 5}, {al[6], al[5], al[4]}}, "p7" -> {"quintic", {1, 2, 3, 4, 5}, {al[7], al[6], al[5], al[4]}},
   "p8" -> {"quadratic", {1, 2}, {al[8]}}|>;     (* = w8r-b B6 *)
armLetter = <|"cubic" -> "e", "quintic" -> "f", "quadratic" -> "g"|>;
cornerOK[p_] := Module[{rc = rep["corners"][p], cd = cornerData[p]},
   rc["level"] == lev[p] && rc["arm"] === cd[[1]] && (ToExpression[StringDrop[#, 1]] & /@ rc["slots"]) === cd[[2]] &&
    AllTrue[rc["slots"], StringTake[#, 1] === armLetter[cd[[1]]] &] && (al /@ rc["WpSimpleRootsSlotOrder"]) === cd[[3]] && rc["puiseuxBottomTop"] === tails["puiseux"][p]];
Print["  rep.m regions: ", rep["regionNames"], ";  rest.m order: ", InputForm[rest["regions"]["order"]]];
chk["E3: for the seven arm corners, rep.m's level, arm, slots (= I_p), W_p simple roots and Puiseux orders (bottom, top) equal e8-corners.m, w8r-b's corner data and tails.m; the node C at 199 with the orders (1, 1); the regions in the same order",
  AllTrue[Keys[cornerData], cornerOK] && rep["corners"]["C"]["level"] == 199 && rep["corners"]["C"]["puiseuxBottomTop"] === tails["puiseux"]["C+"] === tails["puiseux"]["C-"] === {1, 1} &&
   rep["regionNames"] === {"C", "E2&E1", "E4&E5", "p8", "E5&E6", "p1", "E6&E7", "p7"} && rest["regions"]["order"] === rep["regionNames"]];
ctrl["E3: a wrong A3 bottom order 1/4 at E6&E7 disagrees with rep.m", rep["corners"]["E6&E7"]["puiseuxBottomTop"] =!= {1/4, 1/4}];

(* ================================================================================================= *)
section["E4  the rest slopes on all pieces of the representatives"];
pr[g_, b_] := g . cartE8 . b;
cartA[n_] := SparseArray[{{i_, i_} -> 2, {i_, j_} /; Abs[i - j] == 1 -> -1}, {n, n}] // Normal;
phiA[roots_] := phiA[roots] = Inverse[cartA[Length[roots]]] . roots;
coefChain[g_, roots_] := Module[{ph = phiA[roots], n = Length[roots], c},
   c = Table[pr[g, ph[[k]]], {k, n}]; Join[{c[[1]]}, Table[c[[k]] - c[[k - 1]], {k, 2, n}], {-c[[n]]}]];
coefC[g_] := coefC[g] = coefChain[g, {al[1], al[2]}];
coefQ[g_] := coefQ[g] = coefChain[g, {al[7], al[6], al[5], al[4]}];
coefG[g_] := coefG[g] = coefChain[g, {al[8]}];
coefArm[arm_, g_] := Switch[arm, "cubic", coefC[g], "quintic", coefQ[g], "quadratic", coefG[g]];
slopeTab0 = <|"cubic" -> {{200, {0, 0, 1}}, {204, {0, 1/2, 1/2}}, {Infinity, {1/3, 1/3, 1/3}}},
   "quintic" -> {{201, {0, 0, 0, 0, 1}}, {203, {0, 0, 0, 1/2, 1/2}}, {206, {0, 0, 1/3, 1/3, 1/3}}, {210, {0, 1/4, 1/4, 1/4, 1/4}}, {Infinity, {1/5, 1/5, 1/5, 1/5, 1/5}}},
   "quadratic" -> {{202, {0, 1}}, {Infinity, {1/2, 1/2}}}|>;     (* = w8r-b B7, generated there from the corner table *)
armSl[tab_, arm_, L_] := SelectFirst[tab[arm], L < #[[1]] &][[2]];
(* the tropical slope of <gamma, dX'/d ell> at a level L > 199 that is not a corner level (split form of w8r-b B6); all velocities vanish below 199 *)
tropSlopeT[tab_, k_, g_, L_] := If[L < 199, 0, g[[3]]/k + Sum[coefArm[a, g] . armSl[tab, a, L], {a, {"cubic", "quintic", "quadratic"}}]];
tropSlope[g_, L_] := tropSlopeT[slopeTab0, 30, g, L];
(* the slope of the W_p-invariant part: the own arm's coefficients replaced by their mean on I_p *)
restSlopeT[tab_, k_, cd_, g_, L_] := Module[{arm = cd[[1]], I0 = cd[[2]], c, cbar},
   c = coefArm[arm, g]; cbar = Mean[c[[I0]]];
   g[[3]]/k + Total[Map[coefArm[#, g] . armSl[tab, #, L] &, Complement[{"cubic", "quintic", "quadratic"}, {arm}]]] + ReplacePart[c, Thread[I0 -> cbar]] . armSl[tab, arm, L]];
spMine[p_, g_] := restSlopeT[slopeTab0, 30, cornerData[p], g, lev[p] + 1/8];
piC[g_] := g - (pr[g, al[3]]/2) al[3];
chk["E4: s_p(gamma) is well defined: for all 240 roots and the 7 arm corners the slope of the W_p-invariant part is the same at L_p - 1/8 and L_p + 1/8 (only the roots of I_p change slope at L_p; no other corner level within 1/8)",
  AllTrue[Keys[cornerData], Function[p, AllTrue[allRoots, restSlopeT[slopeTab0, 30, cornerData[p], #, lev[p] - 1/8] == spMine[p, #] &]]]];
chk["E4: on B_C the W_C-invariant part pi_C(gamma) = gamma - (<gamma, alpha_3>/2) alpha_3 has slope 0 for all 240 roots: 0 below 199 (all velocities 0) and 0 on (199, 200) (only w3 moves); and the split-form slope on (199, 200) is <gamma, alpha_3>",
  AllTrue[allRoots, tropSlope[piC[#], 199 + 1/2] == 0 && tropSlope[piC[#], 198] == 0 && tropSlope[#, 199 + 1/2] == pr[#, al[3]] &]];
pieceRows = Flatten[KeyValueMap[Function[{lab, st}, Map[Function[pc, {lab, pc["index"], pc["region"], pc["corner"], pc["restSlopes"], pc["quinticCoef"]}], st["pieces"]]], rep["strings"]], 1];
regNames = rep["regionNames"];
spRef[r_, p_, g_] := If[r == 0, 0, spMine[p, g]];
cornerMis = Select[pieceRows, regNames[[#[[3]] + 1]] =!= #[[4]] &];
slopeMis = Select[pieceRows, Function[row, ! AllTrue[row[[5]], #[[2]] == spRef[row[[3]], row[[4]], #[[1]]] &]]];
nPairs = Total[Length /@ pieceRows[[All, 5]]];
Print["  pieces ", Length[pieceRows], " (", Tally[pieceRows[[All, 3]]], " by region);  root-slope pairs ", nPairs, ";  corner mismatches ", Length[cornerMis], ", slope mismatches ", Length[slopeMis]];
Print["  rest slopes by region (value: count): ", Table[r -> Sort[Tally[Flatten[Map[#[[5]][[All, 2]] &, Select[pieceRows, #[[3]] == r &]]]]], {r, 0, 7}]];
chk["E4: on every one of the 820 pieces of w5-rep's representatives the corner is that of its region, and the rest slope of EVERY root carried (rep.m restSlopes, " <> ToString[nPairs] <> " root-slope pairs) equals this agent's s_p(gamma) (0 on B_C)",
  Length[pieceRows] == 820 && cornerMis === {} && slopeMis === {} && nPairs > 820 && AllTrue[pieceRows, Length[#[[5]]] >= 1 &]];
quinMis = Select[pieceRows, Function[row, ! AllTrue[row[[6]], #[[2]] === coefQ[#[[1]]] &]]];
chk["E4: the quintic-arm coefficients of every root carried on every piece (rep.m quinticCoef) equal coefQ (A4 fundamental-weight coefficients of (alpha_7, alpha_6, alpha_5, alpha_4); traceless), and the same roots as restSlopes",
  quinMis === {} && AllTrue[pieceRows, #[[5]][[All, 1]] === #[[6]][[All, 1]] &]];
rootsR5 = Union[Flatten[Map[#[[5]][[All, 1]] &, Select[pieceRows, #[[3]] == 5 &]], 1]];
Print["  B_p1: roots carried on the pieces ", Length[rootsR5], ", rep.m rootsInBp1 ", Length[rep["facts"]["rootsInBp1"]], ", distinct ", Length[Union[rep["facts"]["rootsInBp1"]]],
  ";  only on pieces ", Complement[rootsR5, rep["facts"]["rootsInBp1"]], ";  only in rootsInBp1 ", Complement[rep["facts"]["rootsInBp1"], rootsR5]];
Print["  band-slope identity failures: ", Select[rootsR5, Module[{c = coefQ[#]}, ! (-(c[[1]] + c[[2]])/3 == (c[[3]] + c[[4]] + c[[5]])/3 == c . armSl[slopeTab0, "quintic", 204 + 1/2])] &]];
chk["E4: the roots carried on the B_p1 pieces are exactly rep.m's 77 rootsInBp1; for each the band slope -(c1 + c2)/3 = (c3 + c4 + c5)/3 (w5-band (iv)) is the quintic part of s_p1 (quintic slopes (0, 0, 1/3, 1/3, 1/3) on (203, 206))",
  Sort[rootsR5] === Sort[rep["facts"]["rootsInBp1"]] && Length[rootsR5] == 77 &&
   AllTrue[rootsR5, Module[{c = coefQ[#]}, -(c[[1]] + c[[2]])/3 == (c[[3]] + c[[4]] + c[[5]])/3 == c . armSl[slopeTab0, "quintic", 204 + 1/2]] &]];
bTab = bandCoef["table"];
chk["E4: band-coefficients.m (w5-band): the table of " <> ToString[Length[bTab]] <> " roots, every coefficient vector = coefQ and every band slope = -(c1 + c2)/3 = this agent's quintic slope on (203, 206); maxima c1Max, c2Max, NsMax = " <>
   ToString[{bandCoef["c1Max"], bandCoef["c2Max"], bandCoef["NsMax"]}] <> " = the maxima of |c1|, |c2|, |c3| + |c4| + |c5| over the 240 roots",
  Length[bTab] >= 120 && Complement[posRoots, bTab[[All, 1]]] === {} && AllTrue[bTab, #[[2]] === coefQ[#[[1]]] && #[[3]] == -(#[[2, 1]] + #[[2, 2]])/3 == coefQ[#[[1]]] . armSl[slopeTab0, "quintic", 204 + 1/2] &] &&
   Max[Abs[coefQ[#][[1]]] & /@ allRoots] == bandCoef["c1Max"] && Max[Abs[coefQ[#][[2]]] & /@ allRoots] == bandCoef["c2Max"] &&
   Max[(Abs[coefQ[#][[3]]] + Abs[coefQ[#][[4]]] + Abs[coefQ[#][[5]]]) & /@ allRoots] == bandCoef["NsMax"]];
ctrl["E4: with the E7 base coefficient gamma_3/12 the rest slopes disagree with rep.m on some piece",
  Length[Select[pieceRows, Function[row, row[[3]] > 0 && ! AllTrue[row[[5]], #[[2]] == restSlopeT[slopeTab0, 12, cornerData[row[[4]]], #[[1]], lev[row[[4]]] + 1/8] &]]]] > 0];
ctrl["E4: with I_p = {3, 4, 5} (that of E5&E6) at E6&E7 the slope of the would-be invariant part is NOT the same below and above 206 for some carried root (s_p ill defined: above 206 the roots 2..5 have equal slopes, so the error shows below), and below 206 it disagrees with rep.m on some B_E6&E7 piece",
  Length[Select[pieceRows, Function[row, row[[3]] == 6 && ! AllTrue[row[[5]], #[[2]] == restSlopeT[slopeTab0, 30, {"quintic", {3, 4, 5}, {}}, #[[1]], 206 - 1/8] &]]]] > 0 &&
   ! AllTrue[allRoots, restSlopeT[slopeTab0, 30, {"quintic", {3, 4, 5}, {}}, #, 206 - 1/8] == restSlopeT[slopeTab0, 30, {"quintic", {3, 4, 5}, {}}, #, 206 + 1/8] &]];

(* ================================================================================================= *)
section["E5  the crossings and the final slopes"];
crossRows = Flatten[KeyValueMap[Function[{lab, st}, Map[{lab, #} &, st["crossings"]]], rep["strings"]], 1];
regLev = {199, 200, 201, 202, 203, 204, 206, 210};
puisReg[r_] := tails["puiseux"][If[r == 0, "C+", regNames[[r + 1]]]];
crossOK[tab_, k_, pz_][c_] := c["upper"] == c["lower"] + 1 && c["lineIndex"] == c["lower"] &&
   c["slope"] == tropSlopeT[tab, k, c["root"], (regLev[[c["lower"] + 1]] + regLev[[c["upper"] + 1]])/2] &&
   c["puiseuxLowerTop"] == pz[c["lower"]][[2]] && c["puiseuxUpperBottom"] == pz[c["upper"]][[1]];
crossMis = Select[crossRows, ! crossOK[slopeTab0, 30, puisReg][#[[2]]] &];
Print["  crossings ", Length[crossRows], " (by line ", Sort[Tally[#[[2]]["lineIndex"] & /@ crossRows]], ");  mismatches ", Length[crossMis]];
chk["E5: at every one of the 811 crossings: the two regions are adjacent across the line (upper = lower + 1 = line index + 1); the stored slope s_sigma = this agent's tropical slope of <root, dX'> in the annulus between the two corner levels; the stored Puiseux orders (top of the lower corner, bottom of the upper corner) = tails.m",
  Length[crossRows] == 811 && crossMis === {}];
finalRoots = Association[KeyValueMap[#1 -> Last[#2["pieces"]]["rootOut"] &, rep["strings"]]];
chk["E5: the final slopes of rep.m (facts finalSlopes, nine strings) = gamma_3/30 of the final root = this agent's tropical slope above 210 = s_p7 of the final root",
  Length[rep["facts"]["finalSlopes"]] == 9 && AllTrue[rep["facts"]["finalSlopes"], Module[{g = finalRoots[#[[1]]]}, #[[2]] == g[[3]]/30 == tropSlope[g, 211] == spMine["p7", g]] &]];
Module[{tabX = slopeTab0},
  tabX["quintic"] = {{201, {0, 0, 0, 0, 1}}, {203, {0, 0, 0, 1/2, 1/2}}, {206, {0, 1/4, 1/4, 1/4, 1/4}}, {210, {0, 0, 1/3, 1/3, 1/3}}, {Infinity, {1/5, 1/5, 1/5, 1/5, 1/5}}};
  ctrl["E5: with the quintic slope rows of (203, 206) and (206, 210) swapped, some crossing slope disagrees with rep.m", Length[Select[crossRows, ! crossOK[tabX, 30, puisReg][#[[2]]] &]] > 0]];
ctrl["E5: with the A3 bottom order 1/4 at E6&E7 (in place of 1/3), some crossing's Puiseux order disagrees with rep.m",
  Length[Select[crossRows, ! crossOK[slopeTab0, 30, Function[r, If[r == 6, {1/4, 1/4}, puisReg[r]]]][#[[2]]] &]] > 0];

summaryExit[];
