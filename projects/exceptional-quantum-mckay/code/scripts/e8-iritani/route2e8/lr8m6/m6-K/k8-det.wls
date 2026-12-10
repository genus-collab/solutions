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
(* k8-det.wls -- agent m6-K of workflow 6 (E8 = 2I, Iritani form, the main theorem): Part K, run 2 of 3 (K-PRED, K-MK, numerical sanity).
   S0, S1 (k8-setup.wl): inputs bound by sha256; the matrices; the hand-formula matrices (proved equal to the Gamma-function reductions in k8-main.wls).
   S5  K-PRED and K-MK: exact determinants (det ch_X, det ch_Z = (2 pi i/z) PZ, det A^{-1}_K = (2 pi i/z) PA prod_p ..., det Xi), the cyclotomic
       factorisations of PZ and PA, the matrix factorisations of OP and LR, the determinant of K-ID; the exceptional sets S_X, S_X n Omega, Omega'
       (exact on [-6, 0), with the source of every point and a control); A^{-1}_K holomorphic and invertible on Omega; M_K in GL_9(Z[q, 1/q]).
   S6  [NUM] numerical sanity (not used in any proof): the identity with the Gamma functions, the hand reductions, U_K = M_K and symplecticity for
       U = (A^{-1}_K)^{-1} B; numerical controls (violation sizes printed).
   Writes data/K-det.m (fail-closed).  PASS/FAIL per check, exit code 1 on failure. *)
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/k8-lib.wl"];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]], {f, {dataDir <> "/K-det.m", dataDir <> "/K-det.FAILED.m"}}];      (* stale outputs *)
Print["k8-det.wls   ", DateString[], "   E8 Part K (agent m6-K), run 2 of 3: K-PRED, K-MK, numerical sanity;  $Version ", $Version];
scriptHashes = {"k8-det.wls" -> sha[First[$ScriptCommandLine]], "k8-lib.wl" -> sha[spDir <> "/k8-lib.wl"], "k8-setup.wl" -> sha[spDir <> "/k8-setup.wl"]};
Print["  scripts: ", scriptHashes];
Global`pkgGet[spDir <> "/k8-setup.wl"];

(* ============================== S5  determinants ============================== *)
section["S5  K-PRED: exact determinants and factorisations"];
dChX = redY[Det[chXy]];
sgnX = Which[zeroY[dChX - 144000], 1, zeroY[dChX + 144000], -1, True, 0];
Print["  det ch_X = ", sgnX, " x 144000"];
chk["det ch_X = 144000 = 2^7 3^2 5^3 (rational, positive in the class and irreducible orders of the group data), and (det ch_X)^2 = prod_c |C(g_c)| = 120^2 4 6^2 10^4 = 2^14 3^4 5^6 (column orthogonality of the real character table)",
  sgnX == 1 && Times @@ centOrd == 144000^2 && 144000 == 2^7 3^2 5^3];
chk["(det ch_X)^2 = prod |C(g_c)| also follows from ch_X^T diag(1/|C(g_c)|) ch_X = Id (row orthogonality), checked EXACTLY",
  Map[redY, Transpose[chXy] . DiagonalMatrix[1/centOrd] . chXy - IdentityMatrix[ncl], {2}] === zero99];
dChZ = Together[iToY[Det[chZq]]];
PZ = Together[redY[Numerator[dChZ] (-y^15)/2]/redY[Denominator[dChZ]]];
Print["  det ch_Z = (2 pi i/z) PZ(q), PZ = ", InputForm[Factor[PZ]]];
chk["det ch_Z = (2 pi i/z) PZ(q) with PZ a nonzero Laurent polynomial with integer coefficients", FreeQ[PZ, y] && PZ =!= 0 && laurentZ[PZ]];
LRWy = Table[Join[Table[LP[[p, i]], {p, np}], {iToY[LR[[i]]], LW[[i]]}], {i, nr}];
dLRW = Together[iToY[Det[LRWy]]];
PA = Together[redY[Numerator[dLRW] (-y^15)/2]/redY[Denominator[dLRW]]];
Print["  det[L | R | W] = 2 i PA(q), PA = ", InputForm[Factor[PA]]];
chk["det[L | R | W] = 2i PA(q) with PA a nonzero Laurent polynomial with integer coefficients", FreeQ[PA, y] && PA =!= 0 && laurentZ[PA]];
dAcore = Det[Table[Join[Table[LP[[p, i]], {p, np}], {(2 LW[[i]] HHs + Pi iToY[LR[[i]]])/z, LW[[i]]}], {i, nr}]];
chk["multilinearity: det[L | (2 W H + pi R)/z | W] = (pi/z) det[L | R | W] identically in H, so det A^{-1}_K = (2 pi i/z) PA(q) prod_p Gamma(-a1 h/2) Gamma(-a2 h/2)/(z^7 Gamma(-h)^7)",
  zeroY[dAcore - (Pi/z) Det[LRWy]]];
cycFac[pp_] := Module[{fl = FactorList[Together[pp q^400]], cyc = {}, okc = True, nn},
   Do[Which[FreeQ[f[[1]], q] || f[[1]] === q, Null,
     True, nn = SelectFirst[Range[1, 200], Expand[Cyclotomic[#, q] - f[[1]]] === 0 &];
     If[MissingQ[nn], okc = False, AppendTo[cyc, {nn, f[[2]]}]]], {f, fl}]; {okc, Sort[cyc]}];
cycProd[lst_] := Product[Cyclotomic[l[[1]], q]^l[[2]], {l, lst}];
fz = cycFac[PZ]; fa = cycFac[PA];
expoZ = Exponent[Numerator[Together[PZ]], q, Min] - Exponent[Denominator[Together[PZ]], q];
expoA = Exponent[Numerator[Together[PA]], q, Min] - Exponent[Denominator[Together[PA]], q];
cZ = Together[PZ/(q^expoZ cycProd[fz[[2]]])]; cA = Together[PA/(q^expoA cycProd[fa[[2]]])];
Print["  PZ = ", cZ, " q^", expoZ, " x prod Phi_n^e, {n, e} = ", fz[[2]], ";  PA = ", cA, " q^", expoA, " x prod Phi_n^e, {n, e} = ", fa[[2]]];
chk["PZ = q^-298 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8 and PA = 4 q^320 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8, recomposed EXACTLY (Phi_n the cyclotomic polynomials in q)",
  fz[[1]] && fa[[1]] && fz[[2]] === {{1, 7}, {2, 7}, {3, 1}, {4, 3}, {6, 1}, {8, 1}} && fa[[2]] === fz[[2]] && cZ === 1 && cA === 4 && expoZ == -298 && expoA == 320 &&
   Together[PZ - q^-298 cycProd[fz[[2]]]] === 0 && Together[PA - 4 q^320 cycProd[fa[[2]]]] === 0];
chk["PZ PA^-1 is a monomial: PA = 4 q^618 PZ (det ch_Z and det A^{-1}_K have the same zeros)", Together[PA - 4 q^618 PZ] === 0];
okN = {1, 2, 3, 4, 6, 8};       (* Phi_n(e^{i pi h}) = 0 iff h = 2k/n with gcd(k, n) = 1; these lie in Z/3 u Z/4 iff n | 6 or n | 8 *)
chk["every cyclotomic factor Phi_n of PZ and PA has n | 6 or n | 8 (n in {1, 2, 3, 4, 6, 8}), so their zeros h lie in Z/3 u Z/4 (P_J u {0})", SubsetQ[okN, fa[[2, All, 1]]] && SubsetQ[okN, fz[[2, All, 1]]]];
prodDen = Product[q^2 - chiVy[[c]] q + 1, {c, ncl}];
chk["prod_c (q^2 - chi_V(g_c) q + 1) = Phi_1^2 Phi_2^2 Phi_4 Phi_3 Phi_6 Phi_5 Phi_10 (the denominators of the orbifold side; [5], [5'] pair to Phi_5 and [10], [10'] to Phi_10)",
  zeroY[prodDen - Cyclotomic[1, q]^2 Cyclotomic[2, q]^2 Cyclotomic[4, q] Cyclotomic[3, q] Cyclotomic[6, q] Cyclotomic[5, q] Cyclotomic[10, q]]];
XiY = Table[If[c == 1, 1, -wY[[i, c]]], {i, nr}, {c, ncl}];
dXi = redY[Det[XiY]];
dXiS = Together[RootReduce[Det[Table[If[c == 1, 1, -wS[[i, c]]], {i, nr}, {c, ncl}]]]];
dW = redY[Det[wY]];
Print["  det Xi = ", InputForm[dXiS], " = ", FactorInteger[dXiS], ";  det w = ", InputForm[dW], "  (Xi = rows (1, -w^{[m]}), w = rows (1, w^{[m]}))"];
chk["(cross-check of Part B; m6-B owns it) det Xi = -279936000000 = -2^13 3^7 5^6, a certified nonzero RATIONAL number (equal to its radical form; det w = det Xi, eight columns negated); hence det B = q^214 det Xi det G/(60^9 Gamma(-h)^9) != 0 on all of Re h < 0",
  dXiS === -279936000000 && zeroY[dXi + 279936000000] && -279936000000 == -2^13 3^7 5^6 && Total[chosen] == 214 && zeroY[dW - dXi]];
(* the matrix factorisations of OP and LR, which give their determinants by multiplicativity *)
DLop = DiagonalMatrix[Table[-2 q^(chosen[[i]] + 1)/30, {i, nr}]]; DRop = DiagonalMatrix[Table[1/(q^2 - chiVy[[c]] q + 1), {c, ncl}]];
cp = Table[-4/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])), {p, np}];
Mfac = DiagonalMatrix[Join[cp, {0, 0}]];
Mfac[[np + 1, np + 1]] = -2 y^15 q/(q^2 - 1); Mfac[[np + 2, np + 1]] = 4 q (q^2 + 1)/(q^2 - 1)^2; Mfac[[np + 2, np + 2]] = -2 y^15 q/(q^2 - 1);
chk["OP = diag(-2q^{m+1}/30) w diag(1/(q^2 - chi_V(g_c) q + 1)) and LR = [L | R | W] M, M = diag(c_p) + the 2 x 2 block [[-2iq/(q^2-1), 0], [4q(q^2+1)/(q^2-1)^2, -2iq/(q^2-1)]] (EXACT, 81 + 81 entries)",
  andAll[Table[zeroY[OPq[[i, c]] - (DLop . wY . DRop)[[i, c]]] && zeroY[LRq[[i, c]] - (LRWy . Mfac)[[i, c]]], {i, nr}, {c, ncl}]]];
detOP = Product[-2 q^(chosen[[i]] + 1)/30, {i, nr}] dW/prodDen;
detLR = Product[cp[[p]], {p, np}] (-2 y^15 q/(q^2 - 1))^2 (2 y^15 PA);
chk["determinant of K-ID: det(OP) det(ch_X) = det(LR) det(chZ(q)) det(M_K) EXACTLY, i.e. q^223 (-1/15)^9 det(w) 144000/prod_c(q^2 - chi_V q + 1) = prod_p c_p (-2iq/(q^2-1))^2 (2i PA)(2i PZ) q^164",
  zeroY[detOP dChX - detLR (2 y^15 PZ) q^164]];
detOPq = (-1/15)^9 q^223 dXiS/(Cyclotomic[1, q]^2 Cyclotomic[2, q]^2 Cyclotomic[4, q] Cyclotomic[3, q] Cyclotomic[6, q] Cyclotomic[5, q] Cyclotomic[10, q]);
chk["det OP = (-1/15)^9 q^223 det(w)/(Phi_1^2 Phi_2^2 Phi_4 Phi_3 Phi_6 Phi_5 Phi_10), a rational function over Q (exact)", zeroY[detOP - detOPq]];
chk["det Gamma_X = Gamma(1+h/2)^2 prod_c Gamma(f1(c)+h/2) Gamma(f2(c)+h/2)/z^8 (diagonal) and det Gamma_Z = Gamma(1+h)^2 prod_p Gamma(1+a1(p)h/2) Gamma(1+a2(p)h/2) (lower triangular), as inert products",
  Together[Det[GXsym] - gam[1 + hh/2]^2 Product[gam[ages[[c, 1]] + hh/2] gam[ages[[c, 2]] + hh/2], {c, 2, ncl}]/z^8] === 0 &&
   Together[Det[GZsym] - gam[1 + hh]^2 Product[gam[1 + wts[[p, 1]] hh/2] gam[1 + wts[[p, 2]] hh/2], {p, np}]] === 0 &&
   Sort[Table[{wts[[p, 1]], wts[[p, 2]]}, {p, np}]] === Sort[{{-2, 4}, {-2, 4}, {-2, 4}, {-4, 6}, {-4, 6}, {-6, 8}, {-8, 10}}]];
(* K-PRED (iv) in the predicted form: A^{-1}_pred = B Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1} = F T M_K^{-1} chZq^{-1} D^{-1} Gamma_Z^{-1} and
   A^{-1}_K = F LR D^{-1} Gamma_Z^{-1} (K-RED), so A^{-1}_pred = A^{-1}_K on Omega' iff T M_K^{-1} chZq^{-1} = LR *)
TS = Map[Together, OPS . chXS, {2}];
predS = TS . Map[Together, Inverse[MK], {2}] . Inverse[chZS];
chk["K-PRED (iv), predicted form: T M_K^{-1} chZq^{-1} = LR EXACTLY in all 81 entries (radical route; T = OP ch_X), i.e. A^{-1}_pred = A^{-1}_K wherever Gamma_Z ch_Z and M_K are invertible",
  andAll[Table[zeroS[predS[[i, c]] - LRS[[i, c]]], {i, nr}, {c, ncl}]]];
ctrl["the predicted form is not vacuous: with M_K replaced by M_K[2 <-> 2'] the predicted matrix differs from LR (certified nonzero at q = 2 in Q(sqrt5, i))",
  Module[{p2 = TS . Map[Together, Inverse[MK[[All, swap22]]], {2}] . Inverse[chZS]}, AnyTrue[Flatten[Table[nzS[(p2[[i, c]] - LRS[[i, c]]) /. q -> 2], {i, 1}, {c, ncl}]], TrueQ]]];

(* ============================== S5b  M_K ============================== *)
section["S5b  K-MK: M_K in GL_9(Z[q, 1/q]), det M_K = q^164, the structure of its columns, the classical limit"];
chk["(K-MK) M_K has integer Laurent polynomial entries", andAll[Map[laurentZ, MK, {2}]]];
chk["(K-MK) det M_K = q^164", Together[Det[MK] - q^164] === 0];
MKinv = Map[Together, Inverse[MK], {2}];
chk["(K-MK) M_K^-1 has integer Laurent polynomial entries: M_K in GL_9(Z[q, q^-1])", andAll[Map[laurentZ, MKinv, {2}]] && Map[Together, MKinv . MK - IdentityMatrix[9], {2}] === zero99];
permMK = Table[Flatten[Position[MK[[i]], x_ /; x =!= 0, {1}, Heads -> False]], {i, 8}];
chk["(K-MK, by hand) rows O(phi_1..8): one nonzero entry each, a monomial, in the columns nodeChar = (2', 4', 6, 5, 4, 3, 2, 3'); row O_Z: 1 in the column 1; the permutation (1 3 9)(2 7)(4 8 5 6) is even and the exponents sum to 7+26+45+34+23+12+1+16 = 164",
  (Length /@ permMK) === ConstantArray[1, 8] && Flatten[permMK] === nodeChar && MK[[9, 1]] === 1 && Append[Flatten[permMK], 1] === {3, 7, 9, 8, 6, 4, 2, 5, 1} &&
   Signature[Append[Flatten[permMK], 1]] == 1 && Total[Table[Exponent[MK[[i, permMK[[i, 1]]]], q], {i, 8}]] == 164 &&
   Table[Exponent[MK[[i, permMK[[i, 1]]]], q], {i, 8}] === {7, 26, 45, 34, 23, 12, 1, 16} && And @@ Table[MatchQ[MK[[i, permMK[[i, 1]]]], q | q^_Integer], {i, 8}]];
kOf[rr_] := First[First[Position[nodeChar, rr]]];
dj = Association[degsC];
chk["(K-MK) the columns: [R_rho] = q^{s_rho} [O(phi_k(rho))] + sum_j q^{-d_j(rho)} [O_Z], s_rho = sum_j d_j(rho), with the dim(rho) - 1 covariant degrees d_j of e8lg-mkformula.m; [R_1] = [O_Z]",
  MK[[All, 1]] === UnitVector[9, 9] && And @@ Table[Module[{d = dj[irrNames[[rr]]]}, Length[d] == dims[[rr]] - 1 &&
       Together[MK[[All, rr]] - (q^Total[d] UnitVector[9, kOf[rr]] + Total[q^-d] UnitVector[9, 9])] === ConstantArray[0, 9]], {rr, 2, ncl}]];
Print["  the covariant degrees d_j(rho): ", degsC];
gsv = MK /. q -> 1;
chk["(K-MK) classical limit q = 1: column rho = e_{phi_k(rho)} + (dim rho - 1) e_{O_Z}; column 1 = e_{O_Z} (Gonzalez-Sprinberg - Verdier)",
  And @@ Table[gsv[[All, rr]] === If[rr == 1, UnitVector[9, 9], UnitVector[9, kOf[rr]] + (dims[[rr]] - 1) UnitVector[9, 9]], {rr, ncl}]];

(* ============================== S5c  the exceptional sets ============================== *)
section["S5c  K-PRED: the exceptional sets S_X, S_X n Omega, Omega' (exact on [-6, 0), with sources), A^{-1}_K on Omega"];
NN = 6;
polesG[a_, b_] := Select[Table[-(a + n)/b, {n, 0, Ceiling[Abs[b] NN + Abs[a]] + 2}], -NN <= # < 0 &];      (* Gamma(a + b h): poles at a + b h in Z_{<=0} *)
srcX = Join[{{"Gamma(1+h/2), sector 1_0", polesG[1, 1/2]}}, Flatten[Table[{{"Gamma(" <> ToString[ages[[c, i]], InputForm] <> "+h/2), sector " <> classNames[[c]],
       polesG[ages[[c, i]], 1/2]}}, {c, 2, ncl}, {i, 2}], 2]];
srcZ = Join[Flatten[Table[{{"Gamma(1+(" <> ToString[wts[[p, i]]] <> ")h/2), point " <> ptNames[[p]], polesG[1, wts[[p, i]]/2]}}, {p, np}, {i, 2}], 2],
   {{"Gamma(1+h), curve C", polesG[1, 1]}, {"H_h = psi(1+h) + gamma, curve C", polesG[1, 1]}}];
zerosCyc[lst_] := Union[Flatten[Table[Select[Table[2 k/l[[1]], {k, -NN l[[1]], -1}], CoprimeQ[Numerator[# l[[1]]/2], l[[1]]] && -NN <= # < 0 &], {l, lst}]]];
zPZ = zerosCyc[fz[[2]]]; zPA = zerosCyc[fa[[2]]];
SXenum = Union[Flatten[{srcX[[All, 2]], srcZ[[All, 2]], zPZ}]];
SXclaim = Select[Range[-60 NN, -1]/60, IntegerQ[4 #] || IntegerQ[3 #] || IntegerQ[5 #] &];
PJm = Select[Range[-60 NN, -1]/60, IntegerQ[4 #] || IntegerQ[3 #] &];
chk["the zeros of PZ (= those of PA) in Re h < 0 are exactly P_J^- = -((1/4)Z u (1/3)Z)_{>0} (on [-6, 0), exact)", zPZ === PJm && zPA === PJm];
chk["S_X := {Re h < 0 : Gamma_X or Gamma_Z has a pole, or det ch_Z = 0} equals -((1/4)Z_{>0} u (1/3)Z_{>0} u (1/5)Z_{>0}) on [-6, 0), point by point (exact)",
  SXenum === SXclaim];
chk["the poles of Gamma_X in Re h < 0 are -((1/2)Z u (1/3)Z u (1/5)Z)_{>0} and those of Gamma_Z are -((1/4)Z u (1/3)Z u (1/5)Z)_{>0} (on [-6, 0), exact)",
  Union[Flatten[srcX[[All, 2]]]] === Select[SXclaim, IntegerQ[2 #] || IntegerQ[3 #] || IntegerQ[5 #] &] && Union[Flatten[srcZ[[All, 2]]]] === SXclaim];
SXOm = Complement[SXclaim, PJm];
chk["S_X n Omega = {-k/5 : k >= 1, 5 not | k} (on [-6, 0), exact), where Omega = {Re h < 0} minus P_J, P_J = (Z/3 u Z/4) minus 0",
  SXOm === Select[Range[-5 NN, -1]/5, ! IntegerQ[#] &]];
srcOf[h0_] := Join[Select[srcX, MemberQ[#[[2]], h0] &][[All, 1]], Select[srcZ, MemberQ[#[[2]], h0] &][[All, 1]], If[MemberQ[zPZ, h0], {"zero of det ch_Z"}, {}]];
Do[Print["  source of h = ", InputForm[h0], ": ", srcOf[h0]], {h0, {-1/5, -2/5, -3/5, -4/5, -6/5, -7/5, -9/5, -1/4, -1/3, -1/2, -2/3, -3/4, -1}}];
expSec[k_] := Switch[Mod[k, 10], 2 | 8, "sector [5]", 4 | 6, "sector [5']", 1 | 9, "sector [10]", 3 | 7, "sector [10']", _, "none"];
chk["every point -k/5 (5 not | k) of S_X n Omega has exactly two sources: Gamma(1+5h) at p7 and ONE Gamma factor of the sector [5], [5'], [10] or [10'] (k = 2,8 / 4,6 / 1,9 / 3,7 mod 10)",
  And @@ Table[Module[{s = srcOf[h0], k = -5 h0}, Length[s] == 2 && MemberQ[s, "Gamma(1+(10)h/2), point p7"] && AnyTrue[s, StringEndsQ[#, expSec[k]] &]], {h0, SXOm}]];
ctrl["the S_X comparison is not vacuous: without the point p7 and the sectors [5], [5'], [10], [10'] the enumerated set misses -1/5 and differs from the claimed set (an exact missing point)",
  Module[{sx2 = Union[Flatten[{Select[srcX, ! StringContainsQ[#[[1]], "[5" | "[10"] &][[All, 2]], Select[srcZ, ! StringContainsQ[#[[1]], "p7"] &][[All, 2]], zPZ}]]},
   sx2 =!= SXclaim && ! MemberQ[sx2, -1/5] && MemberQ[SXclaim, -1/5]]];
ctrl["the S_X n Omega comparison is not vacuous: with P_J replaced by (1/2)Z the set S_X minus P_J acquires the odd quarters (-1/4 is then a point of it)",
  MemberQ[Complement[SXclaim, Select[Range[-60 NN, -1]/60, IntegerQ[2 #] &]], -1/4]];
polesAK = Union[Flatten[Table[{polesG[0, -wts[[p, 1]]/2], polesG[0, -wts[[p, 2]]/2]}, {p, np}]]];
chk["A^{-1}_K: in Re h < 0 its entries have poles only at the poles of Gamma(j h), j = 1, 2, 3, 4 (Gamma(-(j+1)h), H_{-1-h}, 1/Gamma(-h), 1/z are holomorphic there): exactly P_J^-; det A^{-1}_K vanishes there only at zeros of PA, also P_J^- (on [-6, 0)): A^{-1}_K is holomorphic and invertible on ALL of Omega",
  polesAK === PJm && zPA === PJm && SubsetQ[okN, fa[[2, All, 1]]]];
chk["the identification strip -17/621 < Re h < 0 meets neither S_X nor P_J (both real, max S_X = -1/5, max of the negative part of P_J = -1/4)",
  Max[SXclaim] == -1/5 && Max[PJm] == -1/4 && -17/621 > -1/5];

(* ============================== S6  numerical sanity ============================== *)
section["S6  [NUM] numerical sanity at 80 digits (NOT used in any proof; thresholds fixed in advance, relative)"];
numFull[e_, h0_] := numAt[e /. {w -> Exp[2 Pi I/120], y -> Exp[2 Pi I/60], q -> ep[hh]}, h0, 80];
h0s = {-1/50 - I/2, -3/10 + I/7};
resN = Table[Module[{fn = numFull[Fsym, h0]},
    {relErrRows[numFull[Bsym . GXsym . chXw, h0], numFull[AKsym . GZsym . chZsym . MK, h0]],
     relErrRows[numFull[Bsym . GXsym, h0], fn numFull[OPq, h0]], relErrRows[numFull[AKsym . GZsym . Dsym, h0], fn numFull[LRq, h0]],
     relErr[numFull[chZsym, h0], numFull[Dsym . chZq, h0]]}], {h0, h0s}];
Print["  {identity, OP reduction, LR reduction, ch_Z = D chZq} row-relative residuals at h = ", h0s, ": ", Map[sf, resN, {2}]];
chk["[NUM] the identity with the Gamma functions, both hand reductions and ch_Z = D chZq hold numerically to 1e-50 (row-relative) at two h", Max[resN] < 10^-50];
nd5 = Module[{gx2 = GXsym}, gx2[[6, 6]] = GXsym[[7, 7]]; gx2[[7, 7]] = GXsym[[6, 6]];
   relErrRows[numFull[Bsym . gx2 . chXw, h0s[[2]]], numFull[AKsym . GZsym . chZsym . MK, h0s[[2]]]]];
Print["  [NUM] with the Gamma factors of [5] and [5'] exchanged in Gamma_X the identity is violated, row-relative ", sf[nd5]];
ctrl["[NUM] Gamma_X with the Gamma factors of [5] and [5'] exchanged: the identity is violated numerically at h = -3/10 + i/7 by more than 1e-3 (row-relative; size printed)", nd5 > 10^-3];
gz0 = GZsym; gz0[[np + 2, np + 1]] = 0;
ndH = relErrRows[numFull[Bsym . GXsym . chXw, h0s[[2]]], numFull[AKsym . gz0 . chZsym . MK, h0s[[2]]]];
Print["  [NUM] with Gamma_Z without its harmonic entry the identity is violated, row-relative ", sf[ndH]];
ctrl["[NUM] Gamma_Z without its harmonic entry: the identity is violated numerically at h = -3/10 + i/7 by more than 1e-3 (row-relative; size printed)", ndH > 10^-3];
ndD = relErr[numFull[AKsym . GZsym, h0s[[2]]], numFull[Fsym, h0s[[2]]] numFull[LRq, h0s[[2]]]];
Print["  [NUM] the LR reduction without the factor D (pi/z on the omega_C column) is violated, relative ", sf[ndD]];
ctrl["[NUM] the Z-side reduction without the factor D: violated numerically at h = -3/10 + i/7 by more than 1e-3 (relative; size printed)", ndD > 10^-3];
resU = Table[Module[{uz, umz, uk, sy, mkn},
    uz = Inverse[numFull[AKsym, h0]] . numFull[Bsym, h0]; umz = Inverse[numFull[AKsym, -h0]] . numFull[Bsym, -h0];
    uk = Inverse[numFull[GZsym . chZsym, h0]] . uz . numFull[GXsym . chXw, h0]; mkn = numFull[MK, h0];
    sy = Transpose[umz] . numFull[etaZsym, h0] . uz;
    {relErr[mkn, uk], relErr[numFull[etaXsym, h0], sy]}], {h0, h0s}];
Print["  U = (A^{-1}_K)^-1 B at nu = 1, z = 2/h:  {|U_K - M_K|/max|M_K|, |U(-z)^T eta_Z U(z) - eta_X|/max|eta_X|} = ", Map[sf, resU, {2}]];
chk["[NUM] U_K = M_K (relative to max |M_K|) and U(-z)^T eta_Z U(z) = eta_X for U = (A^{-1}_K)^-1 B, to 1e-40 at two h", Max[resU] < 10^-40];
sym22 = Module[{h0 = h0s[[2]], u2, u2m, m2 = MK[[All, swap22]]},
   u2 = numFull[GZsym . chZsym, h0] . numFull[m2, h0] . Inverse[numFull[GXsym . chXw, h0]];
   u2m = numFull[GZsym . chZsym, -h0] . numFull[m2 /. q -> 1/q, h0] . Inverse[numFull[GXsym . chXw, -h0]];
   relErr[numFull[etaXsym, h0], Transpose[u2m] . numFull[etaZsym, h0] . u2]];
Print["  [NUM] with M_K' = M_K with the columns 2, 2' exchanged, U' := Gamma_Z ch_Z M_K' (Gamma_X ch_X)^-1 violates symplecticity by ", sf[sym22]];
ctrl["[NUM] the Galois-conjugate labelling breaks symplecticity: U' = Gamma_Z ch_Z M_K' (Gamma_X ch_X)^-1 with the columns 2, 2' exchanged has |U'(-z)^T eta_Z U'(z) - eta_X|/max|eta_X| > 1e-3 at h = -3/10 + i/7 (size printed)", sym22 > 10^-3];
symOK = Module[{h0 = h0s[[2]], u1, u1m},
   u1 = numFull[GZsym . chZsym, h0] . numFull[MK, h0] . Inverse[numFull[GXsym . chXw, h0]];
   u1m = numFull[GZsym . chZsym, -h0] . numFull[MK /. q -> 1/q, h0] . Inverse[numFull[GXsym . chXw, -h0]];
   relErr[numFull[etaXsym, h0], Transpose[u1m] . numFull[etaZsym, h0] . u1]];
chk["[NUM] with the true M_K the same U = Gamma_Z ch_Z M_K (Gamma_X ch_X)^-1 is symplectic to 1e-40 (relative) at h = -3/10 + i/7", symOK < 10^-40];

(* ============================== record ============================== *)
section["record data/K-det.m"];
rec = {"status" -> If[allOK[], "DONE", "FAILED"], "scripts" -> scriptHashes, "inputs" -> Normal[inB],
   "note" -> "m6-K (workflow 6, 18 Oct 2026): E8 Part K, run 2 (K-PRED, K-MK).  Exact determinants and exceptional sets; the sets on [-6, 0) are the exact enumerations behind the closed forms proved by hand in REPORT.txt.",
   "detChX" -> 144000, "PZ" -> PZ, "PZfactored" -> "q^-298 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8", "PA" -> PA, "PAfactored" -> "4 q^320 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8",
   "PZcyc" -> {cZ, expoZ, fz[[2]]}, "PAcyc" -> {cA, expoA, fa[[2]]}, "detXi" -> dXiS, "detW" -> -dXiS,
   "detChZ" -> "(2 pi i/z) PZ(q)", "detAK" -> "(2 pi i/z) PA(q) prod_p Gamma(-a1(p) h/2) Gamma(-a2(p) h/2)/(z^7 Gamma(-h)^7) = (2 pi i/z) PA(q) [Gamma(h) Gamma(-2h)]^3 [Gamma(2h) Gamma(-3h)]^2 Gamma(3h) Gamma(-4h) Gamma(4h) Gamma(-5h)/(z^7 Gamma(-h)^7)",
   "detGammaX" -> "Gamma(1+h/2)^2 prod_{c twisted} Gamma(f1(c)+h/2) Gamma(f2(c)+h/2)/z^8",
   "detGammaZ" -> "Gamma(1+h)^2 [Gamma(1-h) Gamma(1+2h)]^3 [Gamma(1-2h) Gamma(1+3h)]^2 Gamma(1-3h) Gamma(1+4h) Gamma(1-4h) Gamma(1+5h)",
   "MK" -> MK, "MKinv" -> MKinv, "detMK" -> q^164, "MKperm" -> Append[Flatten[permMK], 1], "MKdegs" -> degsC,
   "SXclaimOn6" -> SXclaim, "SXOmegaOn6" -> SXOm, "zerosPZOn6" -> zPZ, "zerosPAOn6" -> zPA, "polesAKOn6" -> polesAK, "PJminusOn6" -> PJm,
   "numerics" -> {"identityAndReductions" -> resN, "UKandSympl" -> resU, "violations" -> {"GammaX55prime" -> nd5, "GammaZnoH" -> ndH, "noD" -> ndD, "sympl22" -> sym22}},
   "checks" -> {"passed" -> nChk, "failed" -> nChkFail, "controls" -> nCtrl, "controlsDetected" -> nCtrlSeen}};
writeRecord[dataDir, "K-det", rec];
finish[];
