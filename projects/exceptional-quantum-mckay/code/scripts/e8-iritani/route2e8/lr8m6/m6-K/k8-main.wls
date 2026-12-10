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
(* k8-main.wls -- agent m6-K of workflow 6 (E8 = 2I, Iritani form, the main theorem): Part K, run 1 of 3 (K-RED, K-ID).
   S0, S1 (k8-setup.wl): inputs bound by sha256; the matrices rebuilt and compared exactly with the stored data; the hand-formula matrices.
   S2  K-RED mechanically: the Gamma-function matrices B Gamma_X, A^{-1}_K Gamma_Z D and D^{-1} ch_Z reduced by the rules of k8-lib.wl to F times
       rational functions of v = e^{i pi h/2} over Q(zeta_120) (F = pi^2/(z Gamma(-h)), D = diag(1,..,1, pi/z)); B = Gamma(-h)^{-1} D_q D_k Xi G.
   S3  K-RED by the hand formulas in q = e^{i pi h} over Q(zeta_60) (route Q) and in radicals over Q(sqrt5, i) (route S); exact agreement with S2.
   S4  K-ID: B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K in all 81 entries, three routes (Q, V, S), with controls detected by CERTIFIED nonzeros
       (exact evaluation at q = 2 in Q(sqrt5, i)); the fields (Gal(Q(sqrt5, i)/Q) in the radical representation); the common value T in Q(q);
       the example (ray 0, rho = 1) by Molien's formula.
   Writes data/K-main.m (fail-closed: data/K-main.FAILED.m if a check fails).  PASS/FAIL per check, exit code 1 on failure. *)
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/k8-lib.wl"];
dataDir = spDir <> "/data"; If[! Global`pkgDirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]], {f, {dataDir <> "/K-main.m", dataDir <> "/K-main.FAILED.m"}}];      (* stale outputs *)
Print["k8-main.wls   ", DateString[], "   E8 Part K (agent m6-K), run 1 of 3: K-RED and K-ID;  $Version ", $Version];
scriptHashes = {"k8-main.wls" -> sha[First[$ScriptCommandLine]], "k8-lib.wl" -> sha[spDir <> "/k8-lib.wl"], "k8-setup.wl" -> sha[spDir <> "/k8-setup.wl"]};
Print["  scripts: ", scriptHashes];
Global`pkgGet[spDir <> "/k8-setup.wl"];

(* ============================== S2  mechanical reductions ============================== *)
section["S2  K-RED mechanically and exactly (rules G1, G2, H1, H2 of k8-lib.wl), F = pi^2/(z Gamma(-h)), D = diag(1,..,1, pi/z)"];
BGX = Bsym . GXsym;
redOP = Table[reduceRatio[BGX[[i, c]], Fsym], {i, nr}, {c, ncl}];
nOP = Count[Flatten[redOP[[All, All, 1]]], True];
chk["every entry of B Gamma_X is F times a rational function of v = e^{i pi h/2} over Q(zeta_120), free of pi, z, h: " <> ToString[nOP] <> " of 81", nOP == 81];
OPv = Map[If[TrueQ[#[[1]]], #[[2]], badEntry] &, redOP, {2}];
AGD = AKsym . GZsym . Dsym;
redLR = Table[reduceRatio[AGD[[i, c]], Fsym], {i, nr}, {c, ncl}];
nLR = Count[Flatten[redLR[[All, All, 1]]], True];
chk["every entry of A^{-1}_K Gamma_Z D is F times a rational function of v over Q(zeta_120) (the harmonic numbers cancel, certified): " <> ToString[nLR] <> " of 81", nLR == 81];
LRv = Map[If[TrueQ[#[[1]]], #[[2]], badEntry] &, redLR, {2}];
chZv = Map[Together[convWV[#]] &, Inverse[Dsym] . chZsym, {2}];
chk["ch_Z = D chZ(v): D^{-1} ch_Z is free of pi, z, h (its omega_C row is 2i delta_{k3} q^-60)", FreeQ[chZv, Pi | z | hh | ep | gam]];
redXi = Table[reduceRatio[Bsym[[i, c]], ep[hh chosen[[i]]] Gc[c]/(60 gam[-hh])], {i, nr}, {c, ncl}];
chk["B = Gamma(-h)^{-1} D_q D_k Xi G, D_q = diag(q^m), D_k = (1/60) Id, G = diag(Gamma(-h/2)^2/z, Gamma(f1 - h/2) Gamma(f2 - h/2)), Xi CONSTANT (free of v): 81 of 81",
  andAll[redXi[[All, All, 1]]] && FreeQ[redXi[[All, All, 2]], v]];
XiW = Map[If[TrueQ[#[[1]]], #[[2]], badEntry] &, redXi, {2}];
(* reducer behaviour (a REFUSAL, reported as such; NOT counted as a control -- the corresponding control is the numerical violation in k8-det.wls) *)
refus = Module[{gx2 = GXsym}, gx2[[6, 6]] = GXsym[[7, 7]]; gx2[[7, 7]] = GXsym[[6, 6]]; Table[reduceRatio[(Bsym . gx2)[[i, 6]], Fsym], {i, nr}]];
Print["  REFUSAL (reducer behaviour, not a control): Gamma_X with the Gamma factors of [5] and [5'] exchanged: column [5] of B Gamma_X refused in ",
  Count[refus[[All, 1]], False], " of 9 rows; reason: ", Union[refus[[All, 3]]]];
chk["(reducer behaviour) the reducer REFUSES the column [5] of B Gamma_X when the Gamma factors of [5] and [5'] are exchanged in Gamma_X (the Gamma factors do not pair): 9 of 9 rows refused",
  Count[refus[[All, 1]], False] == 9];

(* ============================== S3  the hand formulas ============================== *)
section["S3  K-RED by the hand formulas in q = e^{i pi h}: over Q(zeta_60) (route Q) and in radicals over Q(sqrt5, i) (route S); exact agreement with S2"];
chk["sqrt5 = 1 + 2 (zeta_5 + zeta_5^-1) in Q(zeta_60) and Q(zeta_120): (s5Y)^2 = 5 mod Phi_60, (s5W)^2 = 5 mod Phi_120, s5Y -> s5W under y -> w^2, and s5Y = +sqrt5 at zeta_60 = e^{2 pi i/60}",
  redY[s5Y^2 - 5] === 0 && redW[s5W^2 - 5] === 0 && redW[yToW[s5Y] - s5W] === 0 && Abs[N[s5Y /. y -> Exp[2 Pi I/60], 30] - Sqrt[5]] < 10^-25];
chk["the characters of 2I lie in Q(zeta_60) (even powers of zeta_120 only)", FreeQ[{chiY, chXy}, $Failed]];
chk["chi_V(g_c) = 2 cos(2 pi f1(c)) is the character of V = 2 (exactly), so q^2 - chi_V(g) q + 1 = q^2 det(1 - g/q)",
  andAll[Table[zeroY[chiVy[[c]] - chiY[[pos2, c]]], {c, ncl}]]];
chk["(K-RED a) (B Gamma_X)/F = (-2 q^{m+1}/30) w^{[m]}_c/(q^2 - chi_V(g_c) q + 1), w_0 = 1, w^{[m]}_c = (-1)^m iota_c(e^{i pi m/30}), equals the mechanical reduction EXACTLY: 81 of 81",
  andAll[Table[zeroW[OPv[[i, c]] - qToV[OPq[[i, c]]]], {i, nr}, {c, ncl}]]];
chk["Xi = rows (1, -w^{[m]}) (m6-B's convention) is the h-free constant matrix of S2, EXACTLY: 81 of 81",
  andAll[Table[zeroW[XiW[[i, c]] - qToV[If[c == 1, 1, -wY[[i, c]]]]], {i, nr}, {c, ncl}]]];
chk["(K-RED b) (A^{-1}_K Gamma_Z D)/F: isolated 4 q^{2j+1} L/((q^{2j}-1)(q^{2j+2}-1)); 1_C 4q(q^2+1)W/(q^2-1)^2 - 2iqR/(q^2-1); omega_C -2iqW/(q^2-1): equals the mechanical reduction EXACTLY: 81 of 81",
  andAll[Table[zeroW[LRv[[i, c]] - qToV[LRq[[i, c]]]], {i, nr}, {c, ncl}]]];
chk["the isolated columns in the closed form 4 q^{2j+1}/((q^{2j}-1)(q^{2j+2}-1)) for the weights (-2j, 2j+2), j = 1, 2, 1, 2, 3, 4, 1",
  jj === {1, 2, 1, 2, 3, 4, 1} && andAll[Table[Together[-4/((q^bb[[p, 1]] - q^-bb[[p, 1]]) (q^bb[[p, 2]] - q^-bb[[p, 2]])) - 4 q^(2 jj[[p]] + 1)/((q^(2 jj[[p]]) - 1) (q^(2 jj[[p]] + 2) - 1))] === 0, {p, np}]]];
chk["(K-RED c) ch_Z = D chZ(q), chZ(q) = ch_Z with 2 pi i/z -> 2 i in the omega_C row, equals the mechanical chZ(v) EXACTLY: 81 of 81",
  andAll[Table[zeroW[chZv[[c, j]] - qToV[chZq[[c, j]]]], {c, np + 2}, {j, ncl}]]];
ctrl["the comparison of S3 is not vacuous: the hand OP side with the denominators of [5] and [5'] exchanged differs from the mechanical reduction (certified nonzero, exact evaluation at v = 2)",
  Module[{cv = chiVy[[{1, 2, 3, 4, 5, 7, 6, 8, 9}]]}, AnyTrue[Flatten[Table[nzAtV[OPv[[i, 6]] - qToV[(-2 q^(chosen[[i]] + 1)/30) wY[[i, 6]]/(q^2 - cv[[6]] q + 1)], 2], {i, nr}]], TrueQ]]];
chk["the radical forms (sqrt5, i) of w^{[m]}, chi_V, ch_X, the OP side, the LR side and chZ(q) contain no other irrationality and equal the cyclotomic forms EXACTLY",
  FreeQ[{wS, chiVS, chXS, OPS, LRS, chZS}, Cos | Sin | Exp | Root | Power[_?(# =!= 5 &), _Rational]] &&
   andAll[Table[zeroY[toY[wS[[i, c]]] - wY[[i, c]]] && zeroY[toY[OPS[[i, c]]] - OPq[[i, c]]] && zeroY[toY[LRS[[i, c]]] - LRq[[i, c]]], {i, nr}, {c, ncl}]] &&
   andAll[Table[zeroY[toY[chiVS[[c]]] - chiVy[[c]]], {c, ncl}]] && andAll[Table[zeroY[toY[chXS[[c, r]]] - chXy[[c, r]]], {c, ncl}, {r, ncl}]] &&
   andAll[Table[zeroY[toY[chZS[[c, j]]] - chZq[[c, j]]], {c, np + 2}, {j, ncl}]]];
Print["  w^{[m]}_c (rows m = ", chosen, "; columns 1_0, [-1], [4], [3], [6], [5], [5'], [10], [10']): ", InputForm[wS]];
Print["  chi_V(g_c) = ", InputForm[chiVS]];
Print["  ch_X (rows classes, columns irreducibles) = ", InputForm[chXS]];
chk["w^{[0]} = the class sizes (1, 1, 30, 20, 20, 12, 12, 12, 12) (ray m = 0: iota_c(1) = |class c|)", Simplify[wS[[1]]] === clSize];

(* ============================== S4  the identity ============================== *)
section["S4  K-ID: B Gamma_X ch_X = A^{-1}_K Gamma_Z ch_Z M_K EXACTLY with the exact M_K of K1X (D-12), three routes"];
lhsQ = OPq . chXy; rhsQ = LRq . chZq . MK;
zq = Table[zeroY[lhsQ[[i, j]] - rhsQ[[i, j]]], {i, nr}, {j, ncl}];
Print["  route Q (hand formulas, Q(zeta_60)(q), numerators mod Phi_60): ", Count[Flatten[zq], True], " of 81 entries", tm[]];
chk["(route Q) the identity holds EXACTLY in all 81 entries as rational functions of q over Q(zeta_60)", andAll[zq]];
lhsV = OPv . chXw; rhsV = LRv . chZv . (MK /. q -> v^2);
zv = Table[zeroW[lhsV[[i, j]] - rhsV[[i, j]]], {i, nr}, {j, ncl}];
Print["  route V (mechanical reductions, Q(zeta_120)(v), numerators mod Phi_120): ", Count[Flatten[zv], True], " of 81 entries", tm[]];
chk["(route V) the identity holds EXACTLY in all 81 entries as rational functions of v over Q(zeta_120)", andAll[zv]];
lhsS = OPS . chXS; rhsS = LRS . chZS . MK;
zs = Table[zeroS[lhsS[[i, j]] - rhsS[[i, j]]], {i, nr}, {j, ncl}];
Print["  route S (radical forms, Q(sqrt5, i)(q) = Q[s5, ii](q)/(s5^2 - 5, ii^2 + 1)): ", Count[Flatten[zs], True], " of 81 entries", tm[]];
chk["(route S) the identity holds EXACTLY in all 81 entries as rational functions of q over Q(sqrt5, i), represented as Q[s5, ii]/(s5^2 - 5, ii^2 + 1)", andAll[zs]];
(* controls: certified nonzero = exact nonzero value of the difference at q = 2 in Q(sqrt5, i) (radical representation, numerator and
   denominator reduced modulo s5^2 - 5, ii^2 + 1), on the entries the change can affect *)
ctrlNZ[label_, lhs_, rhs_, ents_] := Module[{t0 = AbsoluteTime[], n},
   n = Count[Table[nzS[(lhs[[e[[1]], e[[2]]]] - rhs[[e[[1]], e[[2]]]]) /. q -> 2], {e, ents}], True];
   ctrl[label <> " -- certified nonzero (exact value at q = 2 in Q(sqrt5, i)) in " <> ToString[n] <> " of the " <> ToString[Length[ents]] <> " entries tested   [" <>
     ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s]", n > 0]];
entsCols[cols_] := Flatten[Table[{i, j}, {i, nr}, {j, cols}], 1];
entsRows[rows_] := Flatten[Table[{i, j}, {i, rows}, {j, ncl}], 1];
ctrlNZ["M_K with the columns 2 and 2' exchanged: the identity fails", lhsS, LRS . chZS . MK[[All, swap22]], entsCols[{2, 3}]];
ctrlNZ["M_K with the Galois-conjugate labelling (columns permuted by galoisIrrep: 2 <-> 2', 3 <-> 3'): the identity fails", lhsS, LRS . chZS . MK[[All, galIrr]], entsCols[{2, 3, 4, 5}]];
ctrlNZ["one exponent of M_K changed: [R_6] -> q^46 O(phi_3) instead of q^45: the identity fails", lhsS, Module[{m2 = MK}, m2[[3, 9]] = q^46; LRS . chZS . m2], entsCols[{9}]];
ctrlNZ["one exponent of M_K changed in the O_Z row: [R_3] with q^-10 + q^-4 instead of q^-10 + q^-2: the identity fails", lhsS, Module[{m2 = MK}, m2[[9, 4]] = q^-10 + q^-4; LRS . chZS . m2], entsCols[{4}]];
ctrlNZ["a perturbed entry of A^{-1}_K: L_{ray 0, E2&E1} = 2 + q^2 instead of 2: the identity fails", lhsS,
  Module[{lr2 = LRS}, lr2[[1, 1]] = -4 (2 + q^2)/((q^bb[[1, 1]] - q^-bb[[1, 1]]) (q^bb[[1, 2]] - q^-bb[[1, 2]])); lr2 . chZS . MK], entsRows[{1}]];
ctrlNZ["the omega_C entry of ch_Z altered: 2i q^-58 instead of 2i q^-60 (column O(phi_3)): the identity fails", lhsS, Module[{c2 = chZS}, c2[[np + 2, 3]] = 2 I q^-58; LRS . c2 . MK], entsCols[{9}]];
ctrlNZ["the omega_C entry of ch_Z altered: i q^-60 instead of 2i q^-60 (the factor 2 pi i/z replaced by pi i/z): the identity fails", lhsS, Module[{c2 = chZS}, c2[[np + 2, 3]] = I q^-60; LRS . c2 . MK], entsCols[{9}]];
ctrlNZ["a wrong framing on Z: the weight of O(phi_7) at p7 q^-18 instead of q^-20: the identity fails", lhsS, Module[{c2 = chZS}, c2[[6, 7]] = q^-18; LRS . c2 . MK], entsCols[{2}]];
ctrlNZ["ch_X transposed: the identity fails", OPS . Transpose[chXS], rhsS, entsRows[{1}]];
ctrlNZ["a wrong framing on X: the denominators of [5] and [5'] exchanged in the OP side: the identity fails",
  Module[{cv = chiVS[[{1, 2, 3, 4, 5, 7, 6, 8, 9}]]}, Table[(-2 q^(chosen[[i]] + 1)/30) wS[[i, c]]/(q^2 - cv[[c]] q + 1), {i, nr}, {c, ncl}] . chXS], rhsS, entsRows[{1}]];
(* Gamma_Z without its harmonic entry: the coefficient of the canonical harmonic number is a certified nonzero (pi treated as an independent
   variable, legitimate since pi is transcendental), hence -- H_{a+h} not being 4-periodic in h -- that entry is not F times a function of v *)
harmCoeff[expr_, fac_] := Catch[Module[{e, hs, e2}, e = canonAll[expr]/canonAll[fac]; hs = Union[Cases[e, harm[_], Infinity]];
     If[Length[hs] != 1, Throw[$Failed, "red"]]; e2 = e /. hs[[1]] -> HHsym; Together[convWV[D[e2, HHsym]]]], "red"];
gz0 = GZsym; gz0[[np + 2, np + 1]] = 0;
hcs = Table[harmCoeff[(AKsym . gz0 . Dsym)[[i, np + 1]], Fsym], {i, nr}];
goodH[x_] := ! ListQ[x] && x =!= $Failed && FreeQ[x, gam | harm | ep | z | hh | nu] && nzW[x];
nH = Count[goodH /@ hcs, True];
Print["  harmonic coefficient (row 1), Gamma_Z without its harmonic entry: ", InputForm[hcs[[1]]]];
ctrl["Gamma_Z without its entry -(2/z) H_h Gamma(1+h): in the column 1_C of A^{-1}_K Gamma_Z D the coefficient of the canonical harmonic number is a certified nonzero element of Q(zeta_120)(v, pi) in " <>
   ToString[nH] <> " of 9 rows (so that entry is not F times a function of v, H_{a+h} not being 4-periodic in h: the identity fails)", nH > 0];
(* the fields: Gal(Q(sqrt5, i)/Q) = {1, sigma, tau, sigma tau}, sigma: sqrt5 -> -sqrt5 (s5 -> -s5), tau: i -> -i (ii -> -ii), in the radical representation *)
sigS[e_] := toS[e] /. s5 -> -s5; tauS[e_] := toS[e] /. ii -> -ii;
t0f = AbsoluteTime[];
chk["(B Gamma_X)/F lies in Q(sqrt5)(q): its entries are rational functions of q with coefficients in Q(sqrt5) (no i), by K-RED (a)", FreeQ[toS[OPS], ii] && FreeQ[OPS, _Complex]];
chk["... and not in Q(q): sigma (sqrt5 -> -sqrt5) moves entries of the columns [5], [5'], [10], [10'] (certified nonzero at q = 2)",
  AnyTrue[Flatten[OPS[[All, 6 ;; 9]]], nzS[(toS[#] - sigS[#]) /. q -> 2] &]];
chk["(A^{-1}_K Gamma_Z D)/F and chZ(q) lie in Q(i)(q): no sqrt5, by K-RED (b), (c)", FreeQ[toS[{LRS, chZS}], s5]];
chk["... and not in Q(q): tau (complex conjugation) moves an entry of the omega_C column (certified nonzero at q = 2)", AnyTrue[Flatten[LRS[[All, np + 2]]], nzS[(toS[#] - tauS[#]) /. q -> 2] &]];
chk["both sides of the identity, divided by F, lie in Q(q): every entry of (B Gamma_X ch_X)/F is fixed by sigma (it has no i), every entry of (A^{-1}_K Gamma_Z ch_Z M_K)/F is fixed by tau (it has no sqrt5): EXACT, 81 + 81 entries",
  FreeQ[toS[lhsS], ii] && FreeQ[toS[rhsS], s5] && andAll[Table[zeroS[toS[lhsS[[i, j]]] - sigS[lhsS[[i, j]]]] && zeroS[toS[rhsS[[i, j]]] - tauS[rhsS[[i, j]]]], {i, nr}, {j, ncl}]]];
Tq = Map[Together, rhsS, {2}];
chk["the common value T = (B Gamma_X ch_X)/F = (A^{-1}_K Gamma_Z ch_Z M_K)/F has a representative in Q(q) (free of i and sqrt5), equal to both sides EXACTLY", FreeQ[Tq, _Complex | Power[5, _Rational]] &&
  andAll[Table[zeroS[Tq[[i, j]] - lhsS[[i, j]]], {i, nr}, {j, ncl}]] && andAll[Table[zeroY[Tq[[i, j]] - lhsQ[[i, j]]], {i, 1}, {j, ncl}]]];
Print["  fields and T done", tm[], "  (", Round[AbsoluteTime[] - t0f, 0.1], " s)"];
(* the example: ray m = 0, rho = 1 *)
exT = Factor[Tq[[1, 1]]];
Print["  example: T at (ray m = 0, rho = 1) = ", InputForm[exT]];
chk["example (ray m = 0, rho = 1): T = -(q/15) sum_c |class c|/(q^2 - chi_V(g_c) q + 1) = -(8/q) Molien(1/q) = -8q(q^30+1)/((q^12-1)(q^20-1)) (Molien series of 2I: (1+t^30)/((1-t^12)(1-t^20)))",
  Together[exT - (-8 q (q^30 + 1)/((q^12 - 1) (q^20 - 1)))] === 0 && zeroS[Sum[clSize[[c]]/(q^2 - chiVS[[c]] q + 1), {c, ncl}] - (120/q^2) (1 + q^-30)/((1 - q^-12) (1 - q^-20))]];
exR = Sum[LRq[[1, p]], {p, np}] + LRq[[1, np + 1]];
chk["example, large-radius side: sum_p 4q^{2j+1} L_{0p}/((q^{2j}-1)(q^{2j+2}-1)) + 4q(q^2+1)W_0/(q^2-1)^2 with L_{0p} = 2, W_0 = -2, R_0 = 0 equals T(0, 1) EXACTLY (the column of M_K at rho = 1 is e_{O_Z})",
  LP[[All, 1]] === ConstantArray[2, np] && LW[[1]] === -2 && LR[[1]] === 0 && MK[[All, 1]] === UnitVector[9, 9] && Together[exR - exT] === 0];
chk["example, sine form: -2[3/(s1 s2) + 2/(s2 s3) + 1/(s3 s4) + 1/(s4 s5)] + 4 cos(pi h)/s1^2 = 4 cos(15 pi h)/(sin(6 pi h) sin(10 pi h)), s_k = sin(k pi h), as rational functions of q",
  Module[{sn, cs}, sn[k_] := (q^k - q^-k)/(2 I); cs[k_] := (q^k + q^-k)/2;
   Together[-2 (3/(sn[1] sn[2]) + 2/(sn[2] sn[3]) + 1/(sn[3] sn[4]) + 1/(sn[4] sn[5])) + 4 cs[1]/sn[1]^2 - 4 cs[15]/(sn[6] sn[10])] === 0 &&
    Together[4 cs[15]/(sn[6] sn[10]) - exT] === 0]];

(* ============================== record ============================== *)
section["record data/K-main.m"];
rec = {"status" -> If[allOK[], "DONE", "FAILED"], "scripts" -> scriptHashes, "inputs" -> Normal[inB],
   "note" -> "m6-K (workflow 6, 18 Oct 2026): E8 Part K, run 1 (K-RED, K-ID).  h = 2 nu/z, q = e^{i pi h}, F = pi^2/(z Gamma(-h)), D = diag(1,..,1, pi/z).  Rows = the rays m on C_30 in 'raysM'; H(X) = (1_0, [-1], [4], [3], [6], [5], [5'], [10], [10']); K(X) = O_rho in 'irrNames'; H(Z) = (P_p in 'ptNames', 1_C, omega_C); K(Z) = (O(phi_1..8), O_Z).",
   "raysM" -> chosen, "rays" -> raysK2, "irrNames" -> irrNames, "classNames" -> classNames, "ptNames" -> ptNames, "weights" -> wts, "ages" -> ages, "jOfPoint" -> jj,
   "wMatrix" -> wS, "Xi" -> Table[If[c == 1, 1, -wS[[i, c]]], {i, nr}, {c, ncl}], "chiV" -> chiVS,
   "OPside" -> OPS, "LRside" -> LRS, "chZq" -> chZS, "chX" -> chXS, "T" -> Tq,
   "identity" -> {"routeQ" -> Count[Flatten[zq], True], "routeV" -> Count[Flatten[zv], True], "routeS" -> Count[Flatten[zs], True]},
   "checks" -> {"passed" -> nChk, "failed" -> nChkFail, "controls" -> nCtrl, "controlsDetected" -> nCtrlSeen}};
writeRecord[dataDir, "K-main", rec];
finish[];
