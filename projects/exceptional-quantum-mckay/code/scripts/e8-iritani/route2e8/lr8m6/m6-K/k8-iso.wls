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
(* k8-iso.wls -- agent m6-K of workflow 6 (E8 = 2I, Iritani form, the main theorem): Part K, run 3 of 3 (K-FR, K-MCKAY, K-LAB, K0).
   S0, S1 (k8-setup.wl): inputs bound by sha256; the matrices.
   S7  K-FR: chi_Z by localisation and chi_X by the class sum recomputed; (Gamma ch)(-z)^T eta (Gamma ch)(z) = c(z) chi on Z and on X,
       c(z) = -4 pi^2/(z^2 q), reduced mechanically entry by entry (81 + 81) and compared exactly; controls (exact or numerical with sizes).
   S8  K-MCKAY: M_K(1/q)^T chi_Z M_K(q) = chi_X exactly (81 entries), with the stored and the recomputed pairings; controls (exact nonzeros).
   S9  K-LAB: self-duality, the automorphisms of the E8 Dynkin diagram and of the affine E8 McKay graph, the uniqueness of the node-to-character
       map, Ito-Nakamura consistency (K1X V(I)), the 240 roots, the Galois action; controls (A_7 subchain, the cyclic group Z/5, the positive roots).
   S10 K0: the restrictions i^* phi_k (e8lg-fix.m): GKM along the seven curves E1, E2, E4, ..., E8, the degrees on C = E3, the linearisation
       phi_k = -sum_j [E_j] (C^-1)_{jk} from the tangent weights, the volume, the intersection form; controls.
   Writes data/K-iso.m (fail-closed).  PASS/FAIL per check, exit code 1 on failure. *)
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/k8-lib.wl"];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]], {f, {dataDir <> "/K-iso.m", dataDir <> "/K-iso.FAILED.m"}}];      (* stale outputs *)
Print["k8-iso.wls   ", DateString[], "   E8 Part K (agent m6-K), run 3 of 3: K-FR, K-MCKAY, K-LAB, K0;  $Version ", $Version];
scriptHashes = {"k8-iso.wls" -> sha[First[$ScriptCommandLine]], "k8-lib.wl" -> sha[spDir <> "/k8-lib.wl"], "k8-setup.wl" -> sha[spDir <> "/k8-setup.wl"]};
Print["  scripts: ", scriptHashes];
Global`pkgGet[spDir <> "/k8-setup.wl"];

(* ============================== S7  framing isometries ============================== *)
section["S7  K-FR: the framing isometries, exactly: (Gamma ch)(-z)^T eta (Gamma ch)(z) = c(z) chi, c(z) = -4 pi^2/(z^2 q)"];
chiZloc = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, kk]])/((1 - q^-wts[[p, 1]]) (1 - q^-wts[[p, 2]])), {p, np}] +
      q^(kC[[l, 1]] - kC[[kk, 1]]) ((kC[[l, 2]] - kC[[kk, 2]] + 1)/(1 - q^-2) + 2 q^-2/(1 - q^-2)^2)], {kk, ncl}, {l, ncl}];
chk["chi_Z of e8lg-frame.m equals chi_{C*}(Z, V^v (x) W) by localisation (seven points and the curve C, N_C^v = O(2) with class q^-2), recomputed here (exact)",
  Map[Together, chiZloc - chiZd, {2}] === zero99];
chiXcls = Table[(1/120) Sum[clSize[[c]] chiY[[rr, c]] galY[chiY[[ss, c]], 59]/(1 - chiVy[[c]]/q + q^-2), {c, ncl}], {rr, ncl}, {ss, ncl}];
chk["chi_X of e8lg-frame.m equals the class sum (1/120) sum_g chi_rho(g) conj(chi_sigma(g))/det(1 - g/q), recomputed over Q(zeta_60) (exact)",
  andAll[Table[zeroY[chiXcls[[rr, ss]] - chiXd[[rr, ss]]], {rr, ncl}, {ss, ncl}]]];
chk["chi_X is symmetric and rational over Q; chi_Z and chi_X satisfy the equivariant Serre duality chi(W, V)(q) = q^2 chi(V, W)(1/q)",
  Map[Together, chiXd - Transpose[chiXd], {2}] === zero99 && FreeQ[{chiXd, chiZd}, y | w | _Complex] &&
   Map[Together, Transpose[chiZd] - q^2 (chiZd /. q -> 1/q), {2}] === zero99 && Map[Together, Transpose[chiXd] - q^2 (chiXd /. q -> 1/q), {2}] === zero99];
cz = -4 Pi^2/(z^2 qE);
isoRed[fm_, et_, cfac_] := Module[{lz = Transpose[flipZ[fm]] . (et /. nu -> z hh/2) . fm}, Table[reduceRatio[lz[[i, j]], cfac], {i, ncl}, {j, ncl}]];
cmpRed[rz_, target_] := Module[{nred = Count[Flatten[rz[[All, All, 1]]], True]},
   {nred, If[nred == 81, Count[Flatten[Table[zeroW[rz[[i, j, 2]] - (target[[i, j]] /. q -> v^2)], {i, ncl}, {j, ncl}]], True], 0],
    If[nred == 81, Count[Flatten[Table[nzAtV[rz[[i, j, 2]] - (target[[i, j]] /. q -> v^2), 2], {i, ncl}, {j, ncl}]], True], 0]}];
rZ = cmpRed[isoRed[GZsym . chZsym, etaZsym, cz], chiZd]; Print["  Z side {reduced, equal to chi_Z, certified different}: ", rZ, tm[]];
chk["(Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = c(z) chi_Z EXACTLY: every entry reduces (G1, G2, H1, H2) and equals chi_Z(q): 81 of 81", rZ[[1]] == 81 && rZ[[2]] == 81];
rX = cmpRed[isoRed[GXsym . chXw, etaXsym, cz], chiXd]; Print["  X side {reduced, equal to chi_X, certified different}: ", rX, tm[]];
chk["(Gamma_X ch_X)(-z)^T eta_X (Gamma_X ch_X)(z) = c(z) chi_X EXACTLY: every entry reduces (G1, G2) and equals chi_X(q): 81 of 81", rX[[1]] == 81 && rX[[2]] == 81];
rX2 = cmpRed[isoRed[Module[{gx2 = GXsym}, gx2[[6, 6]] = GXsym[[3, 3]]; gx2] . chXw, etaXsym, cz], chiXd];
ctrl["Gamma_X with the Gamma factors of the sector [5] replaced by those of [4] (ages 1/4, 3/4): the X isometry fails -- the entries reduce and " <> ToString[rX2[[3]]] <>
   " of 81 are certified different from c(z) chi_X (exact value at v = 2)", rX2[[1]] == 81 && rX2[[3]] > 0];
rX3 = cmpRed[isoRed[GXsym . chXw, Module[{et2 = etaXsym}, et2[[9, 9]] = 1/4; et2], cz], chiXd];
ctrl["eta_X with 1/|C(g)| of [10'] replaced by 1/4 (that of [4]): the X isometry fails -- " <> ToString[rX3[[3]]] <> " of 81 entries certified different (exact value at v = 2)",
  rX3[[1]] == 81 && rX3[[3]] > 0];
rZ4 = cmpRed[isoRed[GZsym . chZsym, etaZsym, -4 Pi^2/z^2], chiZd]; rX4 = cmpRed[isoRed[GXsym . chXw, etaXsym, -4 Pi^2/z^2], chiXd];
ctrl["c(z) without the factor 1/q: both isometries fail -- " <> ToString[rZ4[[3]]] <> " (Z) and " <> ToString[rX4[[3]]] <> " (X) of 81 entries certified different (exact value at v = 2)",
  rZ4[[1]] == 81 && rX4[[1]] == 81 && rZ4[[3]] > 0 && rX4[[3]] > 0];
(* the two Z controls whose modified pairing is not F-reducible (1/h terms survive) are certified NUMERICALLY, with the size stated *)
numFull[e_, h0_] := numAt[e /. {w -> Exp[2 Pi I/120], y -> Exp[2 Pi I/60], q -> ep[hh]}, h0, 60];
isoNum[gz_, et_, h0_] := Module[{fz = gz . chZsym, lz}, lz = Transpose[flipZ[fz]] . (et /. nu -> z hh/2) . fz;
   relErr[numFull[cz chiZd, h0], numFull[lz, h0]]];
hT = -3/10 + I/7;
vZ0 = isoNum[GZsym, etaZsym, hT]; Print["  [NUM] the Z isometry itself at h = ", hT, ": relative residual ", sf[vZ0]];
chk["[NUM, sanity] the Z isometry holds numerically to 1e-40 (relative) at h = -3/10 + i/7", vZ0 < 10^-40];
vZ1 = isoNum[Module[{gz2 = GZsym}, gz2[[np + 2, np + 1]] = 0; gz2], etaZsym, hT];
vZ2 = isoNum[GZsym, Module[{et2 = etaZsym}, et2[[np + 1, np + 2]] = 0; et2[[np + 2, np + 1]] = 0; et2], hT];
Print["  [NUM] violations (relative): Gamma_Z without its harmonic entry ", sf[vZ1], ";  eta_Z without 1/(2 nu) ", sf[vZ2]];
ctrl["[NUM] Gamma_Z without its harmonic-number entry: the Z isometry is violated at h = -3/10 + i/7 by more than 1e-3 (relative; size printed)", vZ1 > 10^-3];
ctrl["[NUM] eta_Z without its off-diagonal entries 1/(2 nu): the Z isometry is violated at h = -3/10 + i/7 by more than 1e-3 (relative; size printed)", vZ2 > 10^-3];

(* ============================== S8  McKay isometry ============================== *)
section["S8  K-MCKAY: M_K(1/q)^T chi_Z M_K(q) = chi_X, exactly, for the exact M_K"];
mckRes[m_] := Map[Together, Transpose[m /. q -> 1/q] . chiZd . m - chiXd, {2}];
nNZ[res_] := Count[Flatten[res], x_ /; x =!= 0];
chk["M_K(1/q)^T chi_Z M_K(q) = chi_X EXACTLY in all 81 entries (rational functions of q over Q)", mckRes[MK] === zero99];
chk["the same with chi_Z, chi_X recomputed in S7 (localisation, class sum)", andAll[Table[zeroY[(Transpose[MK /. q -> 1/q] . chiZloc . MK)[[i, j]] - chiXcls[[i, j]]], {i, ncl}, {j, ncl}]]];
r22 = mckRes[MK[[All, swap22]]];
ctrl["the columns of 2 and 2' of M_K exchanged: the McKay isometry fails in " <> ToString[nNZ[r22]] <> " of 81 entries (exact nonzero rational functions over Q); by K-FR the symplecticity of U' = Gamma_Z ch_Z M_K' (Gamma_X ch_X)^-1 fails with it",
  nNZ[r22] > 0];
rGal = mckRes[MK[[All, galIrr]]];
ctrl["the Galois-conjugate labelling (columns permuted by galoisIrrep): the McKay isometry fails in " <> ToString[nNZ[rGal]] <> " of 81 entries (exact)", nNZ[rGal] > 0];
rq = mckRes[Module[{m2 = MK}, m2[[7, 2]] = q^2; m2]];
ctrl["one entry of M_K multiplied by q ([R_2] = q^2 O(phi_7) + q^-1 O_Z): the isometry fails in " <> ToString[nNZ[rq]] <> " of 81 entries (exact)", nNZ[rq] > 0];
rT = Map[Together, Transpose[MK] . chiZd . MK - chiXd, {2}];
ctrl["M_K(q)^T in place of M_K(1/q)^T: the isometry fails in " <> ToString[nNZ[rT]] <> " of 81 entries (exact)", nNZ[rT] > 0];
symDefect = Module[{m2 = MK[[All, swap22]]}, Map[Together, Transpose[m2 /. q -> 1/q] . chiZd . m2 - chiXd, {2}]];
chk["(for the symplecticity control) with M_K' = M_K[2 <-> 2'], U'(-z)^T eta_Z U'(z) - eta_X = (F_X(-z)^-1)^T c(z) [M_K'(1/q)^T chi_Z M_K'(q) - chi_X] F_X(z)^-1 by K-FR, and the bracket is the nonzero matrix above",
  symDefect === r22 && nNZ[r22] > 0];

(* ============================== S9  the labelling ============================== *)
section["S9  K-LAB: the labelling (brief 2 (d)): no labelling choice for E8"];
dualPermY[ch_] := Table[First[Flatten[Position[Table[andAll[Table[zeroY[galY[ch[[rr, c]], 59] - ch[[ss, c]]], {c, Length[ch[[1]]]}]], {ss, Length[ch]}], True]]], {rr, Length[ch]}];
dP8 = dualPermY[chiY];
chk["every class of 2I is self-inverse and every irreducible character is real (fixed by zeta_60 -> zeta_60^59): rho^* = rho for all nine rho, so the matrix of O_rho -> [R_rho^*] IS the matrix of O_rho -> [R_rho] (labellings A and B coincide)",
  invClass === Range[9] && dP8 === Range[9]];
chiZ5 = Table[y^Mod[12 a b, 60], {a, 0, 4}, {b, 0, 4}];      (* the cyclic group Z/5: chi_a(g^b) = zeta_5^{ab}, zeta_5 = zeta_60^12 *)
dP5 = dualPermY[chiZ5];
ctrl["the same test on the cyclic group Z/5 finds the non-real pairs chi_1 <-> chi_4, chi_2 <-> chi_3 (the test is not vacuous)", dP5 === {1, 5, 4, 3, 2}];
autD[cm_] := Select[Permutations[Range[Length[cm]]], cm[[#, #]] === cm &];
aut8 = autD[Cart];
chk["the E8 Dynkin diagram has no automorphism other than the identity (all 8! = 40320 permutations tested)", aut8 === {Range[8]}];
aut7 = autD[Cart[[1 ;; 7, 1 ;; 7]]];
ctrl["the same search on the A_7 subchain E1 - ... - E7 finds its flip (two automorphisms)", Length[aut7] == 2 && MemberQ[aut7, Reverse[Range[7]]]];
adjV = Map[redY, Table[(1/120) Sum[clSize[[c]] chiVy[[c]] chiY[[rr, c]] galY[chiY[[ss, c]], 59], {c, ncl}], {rr, ncl}, {ss, ncl}], {2}];
chk["the McKay matrix a_{rho sigma} = mult(sigma, rho (x) V) has nonnegative integer entries, is symmetric, and is the affine E8 diagram: in the order (1, nodeChar) it is 2 Id - (affine Cartan matrix), the trivial character adjacent only to V = 2 = nodeChar(7)",
  FreeQ[adjV, y] && AllTrue[Flatten[adjV], IntegerQ[#] && # >= 0 &] && adjV === Transpose[adjV] &&
   adjV[[nodeChar, nodeChar]] === 2 IdentityMatrix[8] - Cart && adjV[[1]] === UnitVector[9, pos2] && nodeChar[[7]] == pos2];
autM = Select[Permutations[Range[9]], adjV[[#, #]] === adjV &];
chk["the McKay graph of V (affine E8) has no automorphism other than the identity (all 9! = 362880 permutations tested); in particular none fixing the trivial character moves anything",
  autM === {Range[9]}];
isoDM = Select[Permutations[Range[2, 9]], adjV[[#, #]] === 2 IdentityMatrix[8] - Cart &];
chk["the node-to-character map is forced: nodeChar is the ONLY bijection from the Dynkin nodes to the nontrivial irreducibles carrying the Dynkin graph onto the McKay graph minus the trivial vertex (all 8! tested)",
  isoDM === {nodeChar}];
adj5 = Table[If[Mod[a - b, 5] == 1 || Mod[b - a, 5] == 1, 1, 0], {a, 0, 4}, {b, 0, 4}];
aut5 = Select[Permutations[Range[5]], adj5[[#, #]] === adj5 && #[[1]] == 1 &];
ctrl["the McKay-graph search is not vacuous: for Z/5 with V = chi_1 + chi_4 (affine A_4, a 5-cycle) it finds two automorphisms fixing the trivial character (the identity and chi_a -> chi_{-a})",
  Length[aut5] == 2 && MemberQ[aut5, {1, 5, 4, 3, 2}]];
chk["Ito-Nakamura (K1X, exact clusters): at every isolated fixed point the summands of V(I) are exactly the characters nodeChar(k) of the curves E_k through it",
  And @@ Table[Sort[Vx[[p]][[All, 2]]] === Sort[nodeChar[[DeleteCases[ptsF[[p, 2]], 0]]]], {p, np}]];
(* the 240 roots: one W(E8)-orbit, closed under negation *)
reflect[b_, i_] := b - (b . Cart[[All, i]]) UnitVector[8, i];       (* s_i(beta) = beta - <beta, alpha_i^v> alpha_i in root coordinates *)
worbit[st_] := Module[{seen = {st}, front = {st}, nw},
   While[front =!= {}, nw = Union[Flatten[Table[reflect[f, ii], {f, front}, {ii, 8}], 1]]; nw = Complement[nw, seen]; seen = Union[seen, nw]; front = nw]; seen];
orb240 = worbit[UnitVector[8, 1]];
chk["the 240 roots of E8 form ONE W(E8)-orbit (that of a simple root), closed under negation (-1 lies in W(E8)), equal to +-posRoots of the group data and to the roots of e8-orbits.m: E6's alternative orbit (rmk:E6Ilabelling (d)) does not arise",
  Length[orb240] == 240 && Sort[-orb240] === Sort[orb240] && Sort[orb240] === Sort[Join[posRoots, -posRoots]] && Sort[orb240] === Sort[roots240]];
ctrl["the negation test is not vacuous: the 120 positive roots alone are not closed under negation", Sort[-posRoots] =!= Sort[posRoots]];
chk["the Galois automorphism zeta_60 -> zeta_60^13 (sqrt5 -> -sqrt5, the galoisK = 73 of the group data restricted to Q(zeta_60)) permutes the classes by galoisClass ([5] <-> [5'], [10] <-> [10']) and the irreducibles by galoisIrrep (2 <-> 2', 3 <-> 3'), and MOVES V = 2",
  andAll[Table[zeroY[galY[chiY[[rr, c]], 13] - chiY[[galIrr[[rr]], c]]] && zeroY[galY[chiY[[rr, c]], 13] - chiY[[rr, galCl[[c]]]]], {rr, ncl}, {c, ncl}]] &&
   galCl === {1, 2, 3, 4, 5, 7, 6, 9, 8} && galIrr === {1, 3, 2, 5, 4, 6, 7, 8, 9} && galIrr[[pos2]] =!= pos2];

(* ============================== S10  K0 ============================== *)
section["S10  K0: the restrictions i^* phi_k of e8lg-fix.m: GKM, linearisation, volume, intersection form"];
CinvC = Inverse[Cart];
chk["Cinv of e8lg-fix.m is the inverse of the Cartan matrix of the group data", CinvF === CinvC];
ptIdx[name_] := First[First[Position[ptsF[[All, 1]], name]]];
wAt[name_] := If[name === "C", -lamC, -lamP[[ptIdx[name]]]];
tanAt[name_, j_] := Module[{p = ptsF[[ptIdx[name]]]}, p[[3, First[First[Position[p[[2]], j]]]]]];
curveEnds = {{1, "E2&E1", "p1"}, {2, "E2&E1", "C"}, {4, "E4&E5", "C"}, {5, "E4&E5", "E5&E6"}, {6, "E5&E6", "E6&E7"}, {7, "E6&E7", "p7"}, {8, "p8", "C"}};
gkm = Table[With[{j = ce[[1]], a = ce[[2]], b = ce[[3]]}, wAt[a] - wAt[b] === tanAt[a, j] UnitVector[8, j]], {ce, curveEnds}];
Print["  GKM: weight(L_a) - weight(L_b) = deg_{E_j}(L) x (tangent weight of E_j at a), per curve E1, E2, E4, E5, E6, E7, E8: ", gkm];
chk["GKM along E1, E2, E4, E5, E6, E7, E8: the restrictions of the eight O(phi_k) to the two ends of E_j differ only in k = j, by the tangent weight of E_j (degree delta_jk)", And @@ gkm];
chk["on C = E_3: deg O(phi_k)|_C = delta_k3 and the weight of O(phi_k) along C is -2 nu (C^-1)_{3k} (lambda_C = 2 omega_3)", phiC[[All, 2]] === UnitVector[8, 3] && lamC === 2 CinvC[[3]] &&
  phiC[[All, 1]] === -nu lamC];
chk["tangent weights: they add up to 2 at every isolated point; along the curves between two isolated points (E1, E5, E6, E7) they are opposite at the two ends; at the isolated end of the curves meeting C (E2, E4, E8) the weight is -2",
  AllTrue[ptsF, Total[#[[3]]] == 2 &] && tanAt["E2&E1", 1] == -tanAt["p1", 1] && tanAt["E4&E5", 5] == -tanAt["E5&E6", 5] &&
   tanAt["E5&E6", 6] == -tanAt["E6&E7", 6] && tanAt["E6&E7", 7] == -tanAt["p7", 7] && tanAt["E2&E1", 2] == -2 && tanAt["E4&E5", 4] == -2 && tanAt["p8", 8] == -2];
psiDer = Table[Module[{p = ptsF[[pp]], v8 = ConstantArray[0, 8]}, v8[[p[[2, 1]]]] = p[[3, 2]] nu; If[p[[2, 2]] != 0, v8[[p[[2, 2]]]] = p[[3, 1]] nu]; v8], {pp, np}];
chk["the restrictions [E_i]|_p (psiAt) are the weights of the normal directions read off the tangent weights (the weight of the other branch at p, 0 if p is not on E_i)",
  psiDer === psiAt];
chk["the linearisation phi_k = -sum_j [E_j] (C^-1)_{jk}: phiAt = -psiAt C^-1 and lambda_p = -phiAt/nu at the seven points",
  Expand[phiAt + psiAt . CinvC] === ConstantArray[0, {np, 8}] && Expand[lamP + phiAt/nu] === ConstantArray[0, {np, 8}] && AllTrue[Flatten[lamP], IntegerQ]];
adj3 = Select[Range[8], Cart[[3, #]] == -1 &];
psiCder = Table[Which[i == 3, {2 nu, -2}, MemberQ[adj3, i], {0, 1}, True, {0, 0}], {i, 8}];
chk["on C: [E_3]|_C = c_1(N_C) = 2 nu 1_C - 2 omega_C, [E_j]|_C = omega_C for the neighbours j = 2, 4, 8 of E_3 and 0 otherwise (psiC); phi_k|_C = -sum_j [E_j]|_C (C^-1)_{jk} (phiC)",
  adj3 === {2, 4, 8} && psiCder === psiC && Expand[phiC + Transpose[CinvC] . psiC] === ConstantArray[0, {8, 2}]];
vol = Sum[1/(wts[[p, 1]] wts[[p, 2]]), {p, np}] + 1/2;
chk["the equivariant volume: sum_p 1/(a1 a2) + 1/2 = 1/120, i.e. int_Z 1 = 1/(120 nu^2) = int_{[C^2/2I]} 1", vol == 1/120];
intZ = Table[Sum[lamP[[p, k]] lamP[[p, l]]/(wts[[p, 1]] wts[[p, 2]]), {p, np}] + (lamC[[k]] lamC[[l]] - lamC[[k]] phiC[[l, 2]] - lamC[[l]] phiC[[k, 2]])/2, {k, 8}, {l, 8}];
chk["the intersection form by localisation: int_Z phi_k phi_l = -(C^-1)_{kl} (seven points and C, exact)", intZ === -CinvC];
ctrl["GKM is not vacuous: lamP with the rows of E4&E5 and E5&E6 exchanged violates it (an exact mismatch)",
  Module[{lp2 = lamP[[{1, 2, 4, 3, 5, 6, 7}]], w2},
   w2[name_] := If[name === "C", -lamC, -lp2[[ptIdx[name]]]];
   ! And @@ Table[With[{j = ce[[1]], a = ce[[2]], b = ce[[3]]}, w2[a] - w2[b] === tanAt[a, j] UnitVector[8, j]], {ce, curveEnds}]]];
ctrl["the volume test is not vacuous: with the arm weights (-(2j+1), 2j+3) in place of (-2j, 2j+2) the volume is not 1/120 (exact)",
  Module[{w2 = Table[{-(2 jj[[p]] + 1), 2 jj[[p]] + 3}, {p, np}]}, Sum[1/(w2[[p, 1]] w2[[p, 2]]), {p, np}] + 1/2 != 1/120]];

(* ============================== record ============================== *)
section["record data/K-iso.m"];
rec = {"status" -> If[allOK[], "DONE", "FAILED"], "scripts" -> scriptHashes, "inputs" -> Normal[inB],
   "note" -> "m6-K (workflow 6, 18 Oct 2026): E8 Part K, run 3 (K-FR, K-MCKAY, K-LAB, K0).  c(z) = -4 pi^2/(z^2 q).",
   "cz" -> -4 Pi^2/(z^2 q), "etaX" -> etaXd, "etaZ" -> etaZd, "chiX" -> chiXd, "chiZ" -> chiZd,
   "isometryZ" -> rZ, "isometryX" -> rX, "mckay" -> (mckRes[MK] === zero99),
   "labelling" -> {"selfDual" -> (dP8 === Range[9]), "dynkinAutomorphisms" -> Length[aut8], "mckayGraphAutomorphisms" -> Length[autM],
     "nodeCharUnique" -> (isoDM === {nodeChar}), "rootsOneOrbitClosedUnderNegation" -> (Length[orb240] == 240 && Sort[-orb240] === Sort[orb240]),
     "galoisMovesV" -> (galIrr[[pos2]] =!= pos2), "itoNakamura" -> True},
   "K0" -> {"GKM" -> gkm, "volume" -> vol, "intersectionForm" -> (intZ === -CinvC)},
   "checks" -> {"passed" -> nChk, "failed" -> nChkFail, "controls" -> nCtrl, "controlsDetected" -> nCtrlSeen}};
writeRecord[dataDir, "K-iso", rec];
finish[];
