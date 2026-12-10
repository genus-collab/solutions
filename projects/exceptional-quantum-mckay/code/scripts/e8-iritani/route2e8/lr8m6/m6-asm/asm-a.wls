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
(* asm-a.wls -- agent m6-asm (E8 = 2I, Iritani form, workflow 6 = lr8m6: the assembly of the main theorem), 18 Oct 2026.
   EXACT machine check of the assembled E8 main theorem (the E8 analogue of thm:E6Imain / thm:E7Imain), from the exact objects of the chain,
   with this agent's own reducer and own presentation of the coefficient field (asm-lib.wl: Q(zeta_20) in et modulo Phi_20, the variable q):
     S0  every input bound by its full sha256 BEFORE it is read (fail-closed); the O2 consumer checks on e8-s215.m; the statuses of the records;
     S1  conventions: the ray order in every file; the sector, point and representation orders; the ages; R of O2 = R of d12.m, det R;
         M_K of K1X = M_K of K.m = the candidate; ch_X three ways; the framings of K0 rebuilt from the ages and the fixed-point data;
     S2  the large-radius output R(q) M(h) = A^{-1}_K (= A^{-1}_pred of d12.m) in all 81 entries;
     S3  the orbifold side: m6-B's closed B = Part B's Beta-integral recipe (e8lg-rays.m iotaB) in all 81 entries;
     S4  the Gamma-reflection reductions computed by this agent, (R M) Gamma_Z D = F LR (from R M, not from A^{-1}_K) and B Gamma_X = F OP,
         against the hand q-forms and m6-K's; THE ASSEMBLED IDENTITY (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X in 81/81 entries; the fields;
     S5  U_K COMPUTED: P := LR chZq, Q := OP ch_X in Q(q), det P != 0, V := the exact solution of P V = Q; V = M_K in 81/81;
     S6  V in GL_9(Z[q, 1/q]), det V = q^164, V^{-1} integral; the classical limit;
     S7  the two framing isometries, the McKay isometry for the computed V, and the symplecticity Y(-z)^T eta_Z Y(z) = Gamma_X(-z) eta_X Gamma_X(z),
         Y := Gamma_Z ch_Z V ch_X^{-1};
     S8  the determinant formulas of m6-B (det B) and m6-K (det A^{-1}_K, PZ, PA) against the reduced matrices; S_X, P_J, Omega' and the
         identification strip;
     S9  the labelling facts (self-inverse classes, no automorphism of the Dynkin diagram or of the McKay graph, nodeChar unique, the Galois
         action moves V, the 240 roots one W(E8)-orbit);
     S10 THE AUDIT: every final log of the E8 chain and of this workflow ends ALL CHECKS PASSED (F: its CERTIFIED line; SHEET: its LEMMA
         CERTIFIED line), has no line starting with a failure marker, and has the sha256 its folder's archive list records; development logs
         with documented failures are rejected by the same audit (controls).
   Every check prints one PASS or FAIL line; controls are false claims refuted by a CERTIFIED nonzero (or a certified pole, or an exact
   inequality); reducer refusals are checks of the reducer, reported separately.  Output: data/asm.m on ALL CHECKS PASSED, otherwise
   data/asm.FAILED.m (stale outputs deleted at the start).  Optional argument: the project folder. *)
asmDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{asmDir, "asm-lib.wl"}]];
scriptSha = asmHash[First[$ScriptCommandLine]]; libSha = asmHash[FileNameJoin[{asmDir, "asm-lib.wl"}]];
Print["asm-a.wls  ", DateString[], "   Mathematica ", $VersionNumber, "   script sha256 ", scriptSha, "   asm-lib.wl sha256 ", libSha];
outOK = FileNameJoin[{asmDir, "data", "asm.m"}]; outBad = FileNameJoin[{asmDir, "data", "asm.FAILED.m"}];
Do[If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]; Print["  deleted the stale output ", f]], {f, {outOK, outBad}}];
P = asmProj; R8 = asmRoute; LM = asmLR8M6;
short[f_] := StringReplace[StringReplace[f, "\\" -> "/"], {LM -> "LR8M6", R8 -> "ROUTE", P -> "P"}];

(* ======================================================================================================================== *)
section["S0  inputs: full sha256 checked BEFORE reading; the O2 consumer checks; the statuses of the records"];
inFiles = {
   {"B", "m6-B data/B.m (Prop. B: B, Xi, det B)", LM <> "/m6-B/data/B.m", "2f18d3adcd68f609d599e65e942b383e0b8889856dec534f88ddc1ab964c1066"},
   {"K", "m6-K data/K.m (Part K: K-RED, K-ID, K-PRED, K-MK, K-FR, K-MCKAY, K-LAB)", LM <> "/m6-K/data/K.m", "0cf64f7fe1bcac692d289e7b61779aec568c0f3a659294c67e570b24556c404e"},
   {"d12", "LR8D4/d12/data/d12.m (D1, D2, R, M, A^{-1}_pred, P_J)", R8 <> "/lr8d4/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   {"d12a", "LR8D4/d12/data/d12-a.m", R8 <> "/lr8d4/d12/data/d12-a.m", "5647335da5f2f020104bd851393e3f35a935fa9e5573aec46ad4ef8bd417efd9"},
   {"s215", "O2/s215/data/e8-s215.m (R_E8 from the certified run)", R8 <> "/o2/s215/data/e8-s215.m", "83a5311a94052cc4d750bbe153c7c63e7610e29f492ed44adfa67fcdb8a5836a"},
   {"orb", "O2/orb/data/e8-orb.m (orb's independent rebuild)", R8 <> "/o2/orb/data/e8-orb.m", "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"},
   {"Rproof", "O2/notes/R-E8-proof.txt (lem:E8Inorm, lem:E8IRcert, the human items)", R8 <> "/o2/notes/R-E8-proof.txt", "4257cd284a57d1a2036fd3cf96d95a959a12cca24f2b17ff13da22cec9f7a665"},
   {"Mb2", "LR8/b2/e8-M.m (M, second implementation)", R8 <> "/lr8/b2/e8-M.m", "6282605ed385acbe25048105485ce9f71a8b6a432c88f51b1e7a0100f35f753d"},
   {"Mb1", "LR8/b1/e8-M.m (M, table C8)", R8 <> "/lr8/b1/e8-M.m", "92263c062fa95090d1b9b5552f7025be02e15afa0bbec24badf92dfcc74c462d"},
   {"p1", "LR8/p1/REPORT.txt (Lemma P1)", R8 <> "/lr8/p1/REPORT.txt", "80328faeea59476ef7dbe99071a3a5c05086938224bb25e44d4786a28ecb619c"},
   {"p3", "LR8/p3/REPORT.txt (J^Z, Lemma P3.1, P3.2)", R8 <> "/lr8/p3/REPORT.txt", "323a9c93e3b119a4c6b1582a4ad42cc63a3d2b2dc5c6f428b714a271e5f169f6"},
   {"jzl", "LR8/p3/e8-JZ-leading.m", R8 <> "/lr8/p3/e8-JZ-leading.m", "3f1f791a3864972c77c4b57f8305c9cbc29526a623df06932ecd42219c52554a"},
   {"pl", "LR8/pl/PL-E8-notes.txt (PL(b) and the E8 PL lemmas)", R8 <> "/lr8/pl/PL-E8-notes.txt", "7448dfcc86b84e8f5e13830e540e68ed13509e04a6acb48bf037b109167645ea"},
   {"identR", "LR8D5/w5-ident/REPORT.txt (THEOREM E8-IDENT, sections 4, 5)", R8 <> "/lr8d5/w5-ident/REPORT.txt", "a215dfe6e1fa033e3b171de8480ef5d4a1470118058bebb34003f7c7e6e1fba4"},
   {"ident", "LR8D5/w5-ident/data/ident.m", R8 <> "/lr8d5/w5-ident/data/ident.m", "de9f53e5721ece3fad7390dc3e7de6efbe7f46fa7c2827ac16ab999e08af4ab3"},
   {"identb", "LR8D5/w5-ident/data/ident-b.m", R8 <> "/lr8d5/w5-ident/data/ident-b.m", "0c700c68239b45b2181618b9951437fcf8e7429e1557b5fe60ce72e04a1cdb9c"},
   {"identc", "LR8D5/w5-ident/data/ident-c.m", R8 <> "/lr8d5/w5-ident/data/ident-c.m", "725da49cee483bcab722afe77899635e1c4edfc007e5ba6f0835d838e07dd9fa"},
   {"d5readme", "LR8D5/README.txt", R8 <> "/lr8d5/README.txt", "c9a56f1dfd993fd860e5571cc835cfe943d05921ea791f1e2856541c211e0514"},
   {"lemA", "D0/LEMMA-A-E8.txt (the fixed locus)", R8 <> "/d0/LEMMA-A-E8.txt", "292e7d6682ec490bd77ea88b61e4c2f7c566cc9fbf57cef44c579dae342cb8ae"},
   {"k1x", "K1X e8k1x-result.m (the exact M_K, D-12)", P <> "/cluster/e8-pilots/e8-k1x/work/route2e8/k1x/data/e8k1x-result.m", "00f05639ee24fe523d21d14a54be79ce2fe1de81d8705d4b246da98410300100"},
   {"k1xlog", "K1X logs/analyse.log", P <> "/cluster/e8-pilots/e8-k1x/logs/analyse.log", "8a5cfbbc73edb35e953c5f35b98a70a20fd0dc3fd9213e1a1150cef920db01a6"},
   {"rays", "EKI data/e8lg-rays.m (Part B: rays, insertions, recipe)", P <> "/work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
   {"k2", "EKI data/e8lg-k2.m (A^{-1}_K: LP, LW, LR)", P <> "/work/eki/data/e8lg-k2.m", "75efd75d0c87c94edefad320f3075e7e16192d63ad1601a652b5b133e57e801f"},
   {"frame", "EKI data/e8lg-frame.m (K0: framings, pairings)", P <> "/work/eki/data/e8lg-frame.m", "70b9019197ea7c2ef2a6e9350ed7f3d9381c7cefeabcdbc322e1d6e120388928"},
   {"fix", "EKI data/e8lg-fix.m (K0: the fixed points, restrictions)", P <> "/work/eki/data/e8lg-fix.m", "e7a607f613e6d80d3f9bde170ac273e8daec4d2b699a2e4eb4629f6826bd6306"},
   {"mkf", "EKI data/e8lg-mkformula.m (the candidate M_K)", P <> "/work/eki/data/e8lg-mkformula.m", "addf19b77d4ea54a73c0559127bdc01f3156d56e9e40e6c938f4389e8e47e5b7"},
   {"wrays", "EKI e8lg-rays.wls", P <> "/work/eki/e8lg-rays.wls", "cab5ae097d3ab6a8b164620f71361c42dc080e02e37e319c54bfad65f9cf2911"},
   {"wtail", "EKI e8rays-tail3.wl", P <> "/work/eki/e8rays-tail3.wl", "eb216bfe7101a2f0fb1dc72d68580cb90302d6df119f52208d82b626f90390c8"},
   {"wk2", "EKI eklg-k2.wls", P <> "/work/eki/eklg-k2.wls", "fe021b9cc1b4c86afac189a252c86deeed06cc0c35780a3e0aaef315d13873b2"},
   {"wframe", "EKI eklg-frame.wls", P <> "/work/eki/eklg-frame.wls", "96359b2ca9424fe85cd35597fda4e1e6e80dd7812c9d620ff3fd3b9a4a83188f"},
   {"wmkf", "EKI eklg-mkformula.wls", P <> "/work/eki/eklg-mkformula.wls", "073eea7cac002ae2201e9e752f0681eb2ef1e101da9c06d1dbb21527cd591b6b"},
   {"sheet", "SHEET results/e8-sheet.m (the certified sheet lemma, D-12)", P <> "/cluster/e8-run1/e8-sheet/results/e8-sheet.m", "666a6ef0cc4619fc11eeae2f4c056a8d6b9fa7b13875546b50cf4bb9bc691fb4"},
   {"Flog", "F logs/assemble.log (the certified tracker run)", P <> "/cluster/e8-track-final/e8-track-survey/logs/assemble.log", "5f05c7ddb0102a44a4277369b48a4b33425506c31f905d5bb375fd7534907d05"},
   {"gd", "P/scripts/data/e8/e8-group-data.m (2I group data)", P <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"orbits", "P/scripts/data/e8/e8-orbits.m", P <> "/scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
   {"ins", "P/scripts/data/e8/e8lg-ins.m", P <> "/scripts/data/e8/e8lg-ins.m", "6ca0ff86a14d46743efb125bb191b7b6478d14fd4fb00a03cb2c147f7db061a1"},
   {"prep", "P/scripts/data/e8/e8-prep.m", P <> "/scripts/data/e8/e8-prep.m", "9cad2e38d74930de6fb8f613c01bdd96abeac48d9570ea429d3a04ec4bb76429"},
   {"curve", "P/scripts/data/e8/curveE8-op.m", P <> "/scripts/data/e8/curveE8-op.m", "e2a7413da3863472a890e6ae7506c9294edd2da6f81347989f6943fd57f94f93"}};
hashNow = asmHash /@ inFiles[[All, 3]];
Do[chk["S0: sha256 of " <> inFiles[[i, 2]] <> " = " <> StringTake[inFiles[[i, 4]], 8] <> "... (checked before the file is read)",
   hashNow[[i]] === inFiles[[i, 4]]], {i, Length[inFiles]}];
If[hashNow =!= inFiles[[All, 4]], Print["FAIL  S0: an input differs from its bound sha256: the script stops before reading any input (fail-closed)"];
  nChkF++; Global`pkgPut[<|"status" -> "FAILED (an input hash differs)"|>, outBad]; summaryExit[]];
wrongHash[h_] := StringDrop[h, -1] <> If[StringTake[h, -1] === "0", "1", "0"];
ctrl["S0: a wrong expected hash (the last hex digit of B.m's changed) is refused (exact string inequality)", hashNow[[1]] =!= wrongHash[inFiles[[1, 4]]]];
inP = Association[Table[inFiles[[i, 1]] -> inFiles[[i, 3]], {i, Length[inFiles]}]];
inH = Association[Table[inFiles[[i, 1]] -> inFiles[[i, 4]], {i, Length[inFiles]}]];
rrZeroQ[x_] := AllTrue[Flatten[{x}], Quiet[RootReduce[#]] === 0 &];      (* exact algebraic zero test, element by element *)
B6 = Global`pkgGet[inP["B"]]; K6 = Association[Global`pkgGet[inP["K"]]]; d12 = Global`pkgGet[inP["d12"]]; s215 = Global`pkgGet[inP["s215"]]; mB2 = Global`pkgGet[inP["Mb2"]]; mB1 = Global`pkgGet[inP["Mb1"]];
k2 = Association[Global`pkgGet[inP["k2"]]]; fr = Association[Global`pkgGet[inP["frame"]]]; fix = Association[Global`pkgGet[inP["fix"]]]; k1x = Association[Global`pkgGet[inP["k1x"]]];
rayData = Association[Global`pkgGet[inP["rays"]]]; mkf = Association[Global`pkgGet[inP["mkf"]]]; gd = Association[Global`pkgGet[inP["gd"]]]; ident = Global`pkgGet[inP["ident"]];
chk["S0: O2 consumer check: e8-s215.m verdict = ALL CHECKS PASSED (mode full, 47 of 47 checks, 0 failed, 77 of 77 controls, 0 kernel messages)",
  s215["verdict"]["result"] === "ALL CHECKS PASSED" && s215["mode"] === "full" && s215["verdict"]["checks"] === {47, 0} &&
   s215["verdict"]["checksExpected"] === 47 && s215["verdict"]["controls"] === {77, 77} && s215["verdict"]["kernelMessages"] === 0];
chk["S0: O2 consumer check: e8-s215.m script sha256 = 999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034",
  s215["script"]["sha256"] === "999da24dbbc6b1380ca66a1fa70baf83338b6bbd46ae50299115ae6ee5e37034"];
chk["S0: O2 consumer check: the orb sha256 b76d0fc5... recorded in e8-s215.m equals the sha256 of O2/orb/data/e8-orb.m checked above",
  StringContainsQ[s215["orb"], "b76d0fc5d471d2841ad869e4aae3459e375ef58d7a38401e17a3c5c273320280"] && inH["orb"] === hashNow[[6]] && inFiles[[6, 1]] === "orb"];
chk["S0: O2 consumer check: no e8-s215.FAILED.m beside e8-s215.m", ! Global`pkgFileExistsQ[R8 <> "/o2/s215/data/e8-s215.FAILED.m"]];
chk["S0: B.m: status CERTIFIED; producer m6B-exact.wls with the recorded sha256 260e32c1... (= the file now in m6-B); 106 PASS lines, 0 failed, 20 of 20 controls; no B.FAILED.m",
  StringStartsQ[B6["status"], "CERTIFIED"] && B6["scripts"]["m6B-exact.wls"] === "260e32c120405cf7918c9d71cb9402fdbe988098f47235843530a19ed5cd5b84" &&
   asmHash[LM <> "/m6-B/m6B-exact.wls"] === B6["scripts"]["m6B-exact.wls"] && B6["checks"]["failed"] === 0 && B6["checks"]["passed"] === 106 &&
   B6["checks"]["controlsDetected"] === B6["checks"]["controls"] === 20 && ! Global`pkgFileExistsQ[LM <> "/m6-B/data/B.FAILED.m"]];
chk["S0: K.m: status DONE; its six scripts have the recorded sha256 (= the files now in m6-K); its three records bound by sha256; no K.FAILED.m",
  K6["status"] === "DONE" && AllTrue[K6["scripts"], asmHash[LM <> "/m6-K/" <> #[[1]]] === #[[2]] &] &&
   AllTrue[K6["records"], asmHash[Global`pkgMapStored[StringReplace[#[[2, 1]], "\\" -> "/"]]] === #[[2, 2]] &] && ! Global`pkgFileExistsQ[LM <> "/m6-K/data/K.FAILED.m"]];   (* [pkg] pair m6-stored-paths: pkgMapStored maps the stored scratchpad path to the package *)
chk["S0: ident.m (THEOREM E8-IDENT): status CERTIFIED, tD = 8, identification strip E = (-17/621, 0), a* = 17/621, peeling strip (-1/11, 0), splitting strip (-1/4, 0), max of P_J in Re h < 0 = -1/4, 308 audited logs",
  ident["status"] === "CERTIFIED" && ident["tD"] === 8 && ident["identification"]["E"] === {-17/621, 0} && ident["identification"]["aStar"] === 17/621 &&
   ident["identification"]["peelingStrip"] === {-1/11, 0} && ident["identification"]["splittingStrip"] === {-1/4, 0} &&
   ident["identification"]["PJmaxNegative"] === -1/4 && ident["auditedLogs"] === 308];
k1xLines = asmLines[inP["k1xlog"]];
chk["S0: K1X (D-12): e8k1x-result.m has test -> False and 81 identity entries; analyse.log ends ALL CHECKS PASSED, has no line starting with a failure marker, reports 36 checks and 10 of 10 controls, and records writing e8k1x-result.m",
  k1x["test"] === False && k1x["identityEntries"] === 81 && asmLogTextOK[k1xLines, "std"] &&
   AnyTrue[k1xLines, StringContainsQ[#, "checks: 36 passed, 0 failed;  controls: 10 of 10 detected"] &] &&
   AnyTrue[k1xLines, StringContainsQ[#, "written"] && StringContainsQ[#, "e8k1x-result.m"] &]];
fLines = asmLines[inP["Flog"]];
chk["S0: F (the certified tracker run): assemble.log ends 'CERTIFIED: (0, 6] (partial assembly: False)' (its line 631) and has no line starting with a failure marker",
  asmLogTextOK[fLines, "F"] && Length[fLines] >= 631 && StringTrim[fLines[[631]]] === "CERTIFIED: (0, 6] (partial assembly: False)"];

(* ======================================================================================================================== *)
section["S1  conventions and the common symbols (z = 2 nu/hh, q = e^{i pi hh}, nu symbolic)"];
raysStd = {0, 8, 10, 17, 18, 26, 35, 49, 51};
chk["S1: the ray order m = 0, 8, 10, 17, 18, 26, 35, 49, 51 (on C_30) in B.m, K.m, d12.m, e8lg-k2.m, e8lg-rays.m (chosen) and e8-s215.m (the rows of R)",
  B6["rays"] === raysStd && K6["raysM"] === raysStd && d12["rayOrder"] === ({30, #} & /@ raysStd) && k2["rays"] === ({30, #} & /@ raysStd) &&
   rayData["chosen"] === raysStd && s215["rows"] === raysStd && K6["rays"] === ({30, #} & /@ raysStd)];
ctrl["S1: a permuted ray order (two rays exchanged) is told apart (exact list inequality)", raysStd[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]] =!= s215["rows"]];
secStd = {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
chk["S1: the sector order (1, [-1], [4], [3], [6], [5], [5'], [10], [10']) in B.m, K.m, e8lg-frame.m and the group data",
  B6["sectors"] === secStd && K6["classNames"] === secStd && fr["classNames"] === secStd && gd["classNames"] === secStd];
ptStd = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
chk["S1: the localised basis (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) in d12.m, both e8-M.m, e8lg-k2.m, e8lg-frame.m, e8lg-fix.m and K.m",
  d12["columnOrder"] === Join[ptStd, {"1_C", "omega_C"}] && mB2["columns"] === d12["columnOrder"] && mB1["columns"] === d12["columnOrder"] &&
   k2["ptNames"] === ptStd && fr["ptNames"] === ptStd && fix["pts"][[All, 1]] === ptStd && K6["ptNames"] === ptStd];
irrStd = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
chk["S1: the representations (1, 2, 2', 3, 3', 4, 4', 5, 6) in e8lg-frame.m, K.m and the group data; the thimble labels (columns of R, rows of M) in the same order",
  fr["irrNames"] === irrStd && K6["irrNames"] === irrStd && gd["irrNames"] === irrStd && s215["columns"] === irrStd && mB2["rows"] === irrStd &&
   mB1["labels"] === irrStd && d12["rowOrderLabels"] === irrStd];
wtStd = {{-2, 4}, {-4, 6}, {-2, 4}, {-4, 6}, {-6, 8}, {-8, 10}, {-2, 4}}; jStd = {1, 2, 1, 2, 3, 4, 1};
chk["S1: the tangent weights/nu (a1, a2) = (-2j, 2j+2), j = 1, 2, 1, 2, 3, 4, 1, at the seven points in e8lg-frame.m, e8lg-k2.m, e8lg-fix.m, K1X and K.m",
  fr["wts"] === wtStd && k2["wts"] === wtStd && fix["pts"][[All, 3]] === wtStd && k1x["tangent"] === wtStd && K6["weights"] === wtStd &&
   K6["jOfPoint"] === jStd && wtStd === ({-2 #, 2 # + 2} & /@ jStd)];
agesStd = gd["ages"];
chk["S1: the ages (f1, f2) of B.m and K.m are those of the group data; f1 + f2 = 1 and 0 < f1 <= f2 < 1 in the eight twisted sectors (every twisted sector has age 1)",
  B6["ages"] === agesStd && K6["ages"] === agesStd && agesStd[[1]] === {0, 0} && AllTrue[Rest[agesStd], Total[#] == 1 && 0 < #[[1]] <= #[[2]] < 1 &]];
Rm = s215["R"] /. qQ -> q;
chk["S1: R of e8-s215.m (O2, the certified run; qQ -> q) = R of d12.m (81 entries), and det R = -4 q^210",
  Expand[Rm - d12["R"]] === ConstantArray[0, {9, 9}] && Expand[Det[Rm]] === -4 q^210 && Expand[d12["detR"] + 4 q^210] === 0];
MK = k1x["MK"];
chk["S1: M_K of K1X e8k1x-result.m (exact clusters, D-12) = M_K of K.m = the candidate of e8lg-mkformula.m (81 entries)",
  Together[MK - K6["MK"]] === ConstantArray[0, {9, 9}] && Together[MK - mkf["MK"]] === ConstantArray[0, {9, 9}]];
chX = K6["chX"];
chk["S1: ch_X of K.m (in Sqrt[5]) = ch_X of e8lg-frame.m (in roots of unity) = the transposed character table of the group data (w = e^{2 pi i/120}), exactly (RootReduce, 81 + 81 entries)",
  rrZeroQ[fr["chX"] - chX] && rrZeroQ[(Transpose[gd["chi"]] /. w -> Exp[2 Pi I/120]) - chX]];
centOrd = gd["centOrd"];
chk["S1: the classes of 2I are self-inverse (invClass = identity), the class sizes are 120/|C(g)| = (1, 1, 30, 20, 20, 12, 12, 12, 12), V = 2 is the natural representation: chi_2(g_c) = 2 cos(2 pi f1(c)) at the nine classes (K.m chiV, exact)",
  gd["invClass"] === Range[9] && gd["clSize"] === 120/centOrd && gd["clSize"] === {1, 1, 30, 20, 20, 12, 12, 12, 12} &&
   rrZeroQ[Table[chX[[c, 2]] - 2 Cos[2 Pi agesStd[[c, 1]]], {c, 9}]] && rrZeroQ[K6["chiV"] - chX[[All, 2]]]];
ctrl["S1: the representation 2' is not the natural one: chi_2'([5]) differs from 2 cos(2 pi/5) (exact nonzero)", RootReduce[chX[[6, 3]] - 2 Cos[2 Pi/5]] =!= 0];
(* the framings of K0, converted, and REBUILT from the ages, the centralisers and the fixed-point data *)
GammaX = normG[cvF[fr["GammaX"]]]; GammaZ = normG[cvF[fr["GammaZ"]]]; chZ = cvF[fr["chZ"]];
etaX = fr["etaX"]; etaZ = fr["etaZ"]; chiX = fr["chiX"]; chiZ = fr["chiZ"];
gxRe = DiagonalMatrix[Join[{Gamma[1 + hh/2]^2}, Table[Gamma[agesStd[[c, 1]] + hh/2] Gamma[agesStd[[c, 2]] + hh/2] hh/(2 nu), {c, 2, 9}]]];
gzRe = Module[{m = ConstantArray[0, {9, 9}]},
   Do[m[[p, p]] = Gamma[1 + wtStd[[p, 1]] hh/2] Gamma[1 + wtStd[[p, 2]] hh/2], {p, 7}];
   m[[8, 8]] = Gamma[1 + hh]; m[[9, 9]] = Gamma[1 + hh]; m[[9, 8]] = -(hh/nu) HarmonicNumber[hh] Gamma[1 + hh]; normG[m]];
lamP = fix["lamP"]; lamC = fix["lamC"];
chZRe = Join[Table[Append[q^(-#) & /@ lamP[[p]], 1], {p, 7}], {Append[q^(-#) & /@ lamC, 1]},
   {Append[Table[If[k == 3, (Pi I hh/nu) q^(-lamC[[3]]), 0], {k, 8}], 0]}];
etaXRe = DiagonalMatrix[Join[{1/(120 nu^2)}, Table[1/centOrd[[c]], {c, 2, 9}]]];
etaZRe = ArrayFlatten[{{DiagonalMatrix[Table[1/(wtStd[[p, 1]] wtStd[[p, 2]] nu^2), {p, 7}]], 0}, {0, {{1/(2 nu^2), 1/(2 nu)}, {1/(2 nu), 0}}}}];
chk["S1: the framings of K0 rebuilt: Gamma_X = diag(Gamma(1 + nu/z)^2, Gamma(f1 + nu/z) Gamma(f2 + nu/z)/z) from the ages; Gamma_Z from the weights with the block Gamma(1+h) [[1, 0], [-(2/z) H_h, 1]] on (1_C, omega_C); ch_Z from lamP, lamC (omega_C row (2 pi i/z) delta_{k3} q^{-60}); eta_X, eta_Z: all equal to e8lg-frame.m (exact, 5 x 81 entries)",
  Expand[GammaX - gxRe] === ConstantArray[0, {9, 9}] && Expand[GammaZ - gzRe] === ConstantArray[0, {9, 9}] && Together[chZ - chZRe] === ConstantArray[0, {9, 9}] &&
   Together[etaX - etaXRe] === ConstantArray[0, {9, 9}] && Together[etaZ - etaZRe] === ConstantArray[0, {9, 9}] && lamC[[3]] === 60];
chk["S1: the restrictions of the fixed-point data are consistent: lamP = -phiAt/nu, lamC = -phiC/nu (degrees delta_{k3} on C), phi = -psi C^{-1} with C^{-1} = Cart^{-1} integral (E8 unimodular)",
  fix["lamP"] === Expand[-fix["phiAt"]/nu] && fix["lamC"] === Expand[-fix["phiC"][[All, 1]]/nu] && fix["phiC"][[All, 2]] === UnitVector[8, 3] &&
   fix["Cinv"] === Inverse[gd["Cart"]] && Expand[fix["phiAt"] + fix["psiAt"].fix["Cinv"]] === ConstantArray[0, {7, 8}]];
chXinv = Transpose[chX].DiagonalMatrix[1/centOrd];
chk["S1: the orthogonality relations ch_X^T diag(1/|C(g)|) ch_X = Id, so ch_X^{-1} = ch_X^T diag(1/|C(g)|) (exact)", rrZeroQ[chXinv.chX - IdentityMatrix[9]]];
chiXRe = Table[(1/120) Sum[gd["clSize"][[c]] chX[[c, r]] chX[[c, s]]/(1 - chX[[c, 2]]/q + 1/q^2), {c, 9}], {r, 9}, {s, 9}];
chk["S1: chi_X of e8lg-frame.m = the class sum (1/120) sum_g chi_rho(g) chi_sigma(g)/det(1 - g/q) (det(1 - g/q) = 1 - chi_V(g)/q + 1/q^2; exact over Q(zeta_20), 81 entries)",
  matZeroQ[chiX - chiXRe]];
Dm = DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, 1, Pi hh/(2 nu)}];      (* D = diag(1, ..., 1, pi/z) *)
chZq = Together[Inverse[Dm].chZ];
chk["S1: ch_Z = D chZq, D = diag(1, ..., 1, pi/z), with chZq = chZq of K.m, free of pi, hh, nu (entries in Q(i)[q, 1/q])",
  Together[chZq - K6["chZq"]] === ConstantArray[0, {9, 9}] && FreeQ[chZq, Pi | hh | nu | E]];
chk["S1: eta_X, eta_Z, chi_X, chi_Z of e8lg-frame.m = those of K.m (exact)",
  Together[etaX - K6["etaX"]] === ConstantArray[0, {9, 9}] && Together[etaZ - K6["etaZ"]] === ConstantArray[0, {9, 9}] &&
   Together[chiX - K6["chiX"]] === ConstantArray[0, {9, 9}] && Together[chiZ - K6["chiZ"]] === ConstantArray[0, {9, 9}]];
cz = -Pi^2 hh^2/(nu^2 q);       (* c(z) = -4 pi^2/(z^2 q) at z = 2 nu/hh *)
chk["S1: c(z) of K.m at z = 2 nu/hh is -pi^2 hh^2/(nu^2 q)", Together[cvF[K6["cz"]] - cz] === 0];
Fz = Pi^2 hh/(2 nu Gamma[-hh]); normF = 1/Fz;                  (* F = pi^2/(z Gamma(-h)) *)
chk["S1: the converted framing matrices contain only Gamma, HarmonicNumber, Pi, hh, nu, q (no z, no exponential)",
  FreeQ[{GammaX, GammaZ, chZ}, z | E] && Union[Cases[{GammaX, GammaZ, chZ}, _Symbol, Infinity]] === Sort[{hh, nu, q, Pi}]];

(* ======================================================================================================================== *)
section["S2  the large-radius output: R(q) M(h) = A^{-1}_K (the closed corner form of e8lg-k2.m), 81 entries"];
Mm = cvD[mB2["M"]];
chk["S2: M of LR8/b2 = M of LR8/b1 = M of d12.m (81 entries; the two event engines and the copy of record)",
  Expand[mB2["M"] - mB1["M"]] === ConstantArray[0, {9, 9}] && Expand[mB2["M"] - d12["M"]] === ConstantArray[0, {9, 9}]];
AinvK = cvD[k2["AinvClosed"]]; AinvD12 = cvD[d12["AinvPred"]];
RM = Expand[Rm.Mm];
chk["S2: R M = A^{-1}_K in all 81 entries (Gamma, HarmonicNumber, pi, nu, hh, q as independent symbols)", Count[Flatten[Expand[RM - AinvK]], 0] == 81];
chk["S2: A^{-1}_K of e8lg-k2.m = A^{-1}_pred of d12.m (81 entries)", Count[Flatten[Expand[AinvK - AinvD12]], 0] == 81];
chk["S2: the special functions of A^{-1}_K are Gamma(c h), c in {-5, -4, -3, -2, -1, 1, 2, 3, 4}, and H_{-1-h} only",
  Union[Cases[AinvK, Gamma[y_] :> Expand[y/hh], Infinity]] === {-5, -4, -3, -2, -1, 1, 2, 3, 4} && Union[Cases[AinvK, HarmonicNumber[y_] :> y, Infinity]] === {-1 - hh}];
gpE8[p_] := Gamma[jStd[[p]] hh] Gamma[-(jStd[[p]] + 1) hh]/((2 nu/hh) Gamma[-hh]);
chk["S2: the point columns of A^{-1}_K are L_mp(q) G_p(h)/z, G_p = Gamma(j h) Gamma(-(j+1) h)/Gamma(-h), with L = LP^T of e8lg-k2.m (63 Laurent identities)",
  AllTrue[Flatten[Table[Together[AinvK[[r, p]]/gpE8[p] - k2["LP"][[p, r]]] === 0, {r, 9}, {p, 7}]], TrueQ]];
(* a certified nonzero of a point-column difference: X/(G_p/z) is a Laurent polynomial in q, exactly nonzero *)
ptColNZ[x_, p_] := Module[{c = Together[x/gpE8[p]]}, FreeQ[c, Gamma | HarmonicNumber] && nonzeroQ[c]];
ctrl["S2: R with the rows of the rays 0 and 10 exchanged gives R M != A^{-1}_K: entry (ray 0, E2&E1) differs by a certified nonzero Laurent polynomial times G_p/z",
  ptColNZ[Expand[(Rm[[{3, 2, 1, 4, 5, 6, 7, 8, 9}]].Mm)[[1, 1]] - AinvK[[1, 1]]], 1]];
ctrl["S2: M with one Laurent coefficient changed (M[1,1] times q) gives R M != A^{-1}_K: entry (ray 0, E2&E1) differs by a certified nonzero",
  ptColNZ[Expand[(Rm.ReplacePart[Mm, {1, 1} -> q Mm[[1, 1]]])[[1, 1]] - AinvK[[1, 1]]], 1]];

(* ======================================================================================================================== *)
section["S3  the orbifold side: m6-B's closed B = Part B's Beta-integral recipe (e8lg-rays.m iotaB), 81 entries"];
Bmat = normG[cvF[B6["BofNuZ"]]]; BmatH = normG[cvB[B6["BofHbarZ"]]];
chk["S3: B.m's BofNuZ (nu, z) and BofHbarZ (hbar, z) agree at hbar = 2 nu/z (81 entries)", Count[Flatten[Expand[Bmat - BmatH]], 0] == 81];
iotaB = rayData["iotaB"];
chk["S3: Part B's insertions iotaB = m6-B's insertionsList (Lemma B1); iota_[-1] = 1; every other insertion is a_c (mu^{n_c} + mu^{-n_c}) with n_c = 30 (1 - 2 f1(c)) and 2 a_c = |C_c|",
  iotaB === B6["insertionsList"] && iotaB[[1]] === {{0, 1}} &&
   AllTrue[Range[2, 8], Function[c, Sort[iotaB[[c]]] === Sort[{{-30 (1 - 2 agesStd[[c + 1, 1]]), gd["clSize"][[c + 1]]/2}, {30 (1 - 2 agesStd[[c + 1, 1]]), gd["clSize"][[c + 1]]/2}}]]]];
chk["S3: Part B's recipe string in e8lg-rays.m is the one rebuilt below (row m: e^{i pi h m} G(-h,0)/(30 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30, TAU-columns)",
  StringContainsQ[rayData["recipe"], "e^{i pi h m} G(-h,0)/(30 z)"] && StringContainsQ[rayData["recipe"], "h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30"] &&
   StringContainsQ[rayData["recipe"], "TAU-columns"]];
gG[s_, b_] := Gamma[Expand[(s + b)/2]] Gamma[Expand[(s - b)/2]]/(2 Gamma[s]);       (* Euler's Beta integral G(s, b) *)
recipeRow[m_] := normG[(Join[{expToQ[Exp[I Pi hh m]] gG[-hh, 0]/(30 (2 nu/hh))},
      Table[hh expToQ[Exp[I Pi hh m]] Exp[-I Pi m] Sum[nk[[2]] Exp[I Pi nk[[1]] m/30] gG[1 - hh, nk[[1]]/30], {nk, iotaB[[c]]}]/30, {c, 1, 8}]]) /.
     Gamma[1 - hh] -> -hh Gamma[-hh]];
recipe = recipeRow /@ raysStd;
(* exact zero test with algebraic coefficients: the numerator as a polynomial in the Gamma symbols, q, hh, nu, pi; every coefficient an
   exact algebraic number (roots of unity of order dividing 60 and sqrt5) tested by RootReduce *)
algZeroEntry[x_] := Module[{t = Together[x], num, vars, cr},
   num = Expand[Numerator[t]];
   If[num === 0, Return[True, Module]];
   vars = Join[Union[Cases[num, Gamma[_], Infinity]], {q, hh, nu}];
   cr = CoefficientRules[num, vars];
   AllTrue[cr[[All, 2]], RootReduce[#] === 0 &]];
chk["S3: every insertion exponent n is an integer with |n|/30 <= 4/5 < 1 < Re(1 - h) (the Beta integrals G(1 - h, n/30) converge for Re h < 0)",
  AllTrue[Flatten[iotaB[[All, All, 1]]], IntegerQ[#] && Abs[#]/30 <= 4/5 &]];
dRec = recipe - Bmat;
chk["S3: recipe = the closed form of m6-B in all 81 entries (Gamma symbols independent; the algebraic coefficients tested exactly by RootReduce)",
  AllTrue[Flatten[dRec], algZeroEntry]];
chk["S3: non-vacuity: the numbers of nonzero entries per column of B are (9, 9, 5, 9, 9, 9, 9, 9, 9) (the column [4] vanishes exactly on the odd rays 17, 35, 49, 51)",
  Table[Count[Bmat[[All, c]], x_ /; x =!= 0], {c, 9}] === {9, 9, 5, 9, 9, 9, 9, 9, 9} && Flatten[Position[Bmat[[All, 3]], 0]] === {4, 7, 8, 9}];
t1rec = Factor[recipe[[1, 6]]]; t2sw = Bmat[[1, 7]];
note["control S3: the (ray 0, [5]) entry of the recipe has the pole order ", gammaPoleOrder[t1rec, 2/5], " at h0 = 2/5 (Gamma(1/5 - h/2)); the [5'] closed entry has ", gammaPoleOrder[t2sw, 2/5]];
ctrl["S3: the closed form with the columns [5] and [5'] exchanged differs from the recipe: at h0 = 2/5 the recipe entry (ray 0, [5]) has a certified simple pole and the swapped entry is finite (certified pole orders)",
  gammaPoleOrder[t1rec, 2/5] === 1 && gammaPoleOrder[t2sw, 2/5] === 0];
ctrl["S3: a sign flipped in Xi (ray 17, sector [3]) changes the entry by a certified nonzero (twice the entry: one Gamma monomial times a nonzero exact number)",
  Module[{dd = Factor[recipe[[4, 4]] - (-Bmat[[4, 4]])], cpart}, cpart = dd /. Gamma[_] -> 1; FreeQ[cpart, Gamma] && RootReduce[cpart /. {hh -> 1/3, nu -> 1, q -> 2}] =!= 0]];

(* ======================================================================================================================== *)
section["S4  the reductions (own reducer, Q(zeta_20)(q)) and the assembled identity (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X"];
chk["S4: the field: phi20 = Cyclotomic[20, et]; sqrt5 = -1 + 2 et^2 - 2 et^8 satisfies x^2 = 5 and is 4 cos(pi/5) - 1 > 0 at et = e^{i pi/10}; i = et^5",
  Expand[phi20 - Cyclotomic[20, et]] === 0 && redE[s5E^2 - 5] === 0 && RootReduce[(s5E /. et -> Exp[I Pi/10]) - Sqrt[5]] === 0 && redE[et^10 + 1] === 0];
ut1 = redFull[Gamma[-hh/2]^2 Gamma[1 + hh/2]^2, 1/Pi^2];
chk["S4: reducer unit test (by hand: Gamma(-h/2) Gamma(1 + h/2) = -pi/sin(pi h/2), sin^2(pi h/2) = -(q - 1)^2/(4q)): Gamma(-h/2)^2 Gamma(1 + h/2)^2/pi^2 = -4q/(q - 1)^2",
  ut1 =!= $Failed && zeroQ[ut1 + 4 q/(q - 1)^2]];
ctrl["S4: reducer unit test, the wrong value +4q/(q - 1)^2 is refuted (certified nonzero difference)", ut1 =!= $Failed && nonzeroQ[ut1 - 4 q/(q - 1)^2]];
ut2 = redFull[Gamma[-hh] Gamma[1 + hh] (HarmonicNumber[-1 - hh] - HarmonicNumber[hh]), 1/Pi^2];
chk["S4: reducer unit test (by hand: H_{-1-h} - H_h = pi cot(pi h)): Gamma(-h) Gamma(1 + h) (H_{-1-h} - H_h)/pi^2 = -cot(pi h)/sin(pi h) = 2q(q^2 + 1)/(q^2 - 1)^2",
  ut2 =!= $Failed && zeroQ[ut2 - 2 q (q^2 + 1)/(q^2 - 1)^2]];
ut3 = redFull[Gamma[1/5 - hh/2] Gamma[4/5 + hh/2] Gamma[4/5 - hh/2] Gamma[1/5 + hh/2], 1/Pi^2];
chk["S4: reducer unit test (by hand: 1/(sin pi(1/5 - h/2) sin pi(1/5 + h/2)) = 2/(cos(pi h) - cos(2 pi/5)) = 4q/(q^2 - (sqrt5 - 1) q/2 + 1)): the sector [5]",
  ut3 =!= $Failed && zeroQ[ut3 - 4 q/(q^2 - (Sqrt[5] - 1) q/2 + 1)]];
refusalChk["the pairing search refuses sin pi(1/4 - h/2) sin pi(1/6 - h/2) (cos(pi/12) and e^{5 pi i/12} are not in Q(zeta_20))", trigToQ[Csc[Pi (1/4 - hh/2)] Csc[Pi (1/6 - hh/2)]] === $Failed];
refusalChk["the Gamma pairing refuses Gamma(1/5 - h/2) Gamma(2/5 + h/2) (no reflection pair)", pairGammas[Gamma[1/5 - hh/2] Gamma[2/5 + hh/2]] === $Failed];
BG = Bmat.GammaX;
OPm = redMatrix[BG, normF];
chk["S4: every entry of B Gamma_X reduces: its Gamma factors pair off under (G), and B Gamma_X = F OP with OP rational in q", failedCount[OPm] == 0];
chk["S4: OP = (B Gamma_X)/F equals m6-K's OPside (81 entries; m6-K reduced over Q(zeta_120)(q^{1/2}), Q(zeta_60)(q) and Q[s5, ii](q), this route over Q(zeta_20)(q))",
  matZeroQ[OPm - K6["OPside"]]];
wMat = K6["wMatrix"]; chiV = K6["chiV"];
chk["S4: K.m's read-off matrix w is m6-B's: w = -Xi off the column 1_0 (rows (1, -w^[m])), w^[m]_c = |C_c| cos(2 pi m f1(c)) (exact)",
  rrZeroQ[wMat[[All, 2 ;; 9]] + B6["Xi"][[All, 2 ;; 9]]] && wMat[[All, 1]] === ConstantArray[1, 9] &&
   rrZeroQ[Table[wMat[[r, c]] - gd["clSize"][[c]] Cos[2 Pi raysStd[[r]] agesStd[[c, 1]]], {r, 9}, {c, 2, 9}]]];
opHand = Table[(-2 q^(raysStd[[r]] + 1)/30) wMat[[r, c]]/(q^2 - chiV[[c]] q + 1), {r, 9}, {c, 9}];
chk["S4: the E8 eq:E6IOPside in q-form: (B Gamma_X)_{m,c} = F (-2 q^{m+1}/30) w^[m]_c/(q^2 - chi_V(g_c) q + 1), 81 entries", matZeroQ[OPm - opHand]];
RMGD = RM.GammaZ.Dm;
LRm = redMatrix[RMGD, normF];
chk["S4: every entry of (R M) Gamma_Z D reduces (Gamma pairs; H_{-1-h} - H_h = pi cot(pi h): the harmonic numbers cancel): (R M) Gamma_Z D = F LR", failedCount[LRm] == 0];
chk["S4: LR = ((R M) Gamma_Z D)/F, computed here from R M, equals m6-K's LRside, computed there from A^{-1}_K (81 entries)", matZeroQ[LRm - K6["LRside"]]];
lrHand = Table[Which[c <= 7, 4 q^(2 jStd[[c]] + 1) k2["LP"][[c, r]]/((q^(2 jStd[[c]]) - 1) (q^(2 jStd[[c]] + 2) - 1)),
     c == 8, 4 q (q^2 + 1) k2["LW"][[r]]/(q^2 - 1)^2 - 2 I q k2["LR"][[r]]/(q^2 - 1),
     True, -2 I q k2["LW"][[r]]/(q^2 - 1)], {r, 9}, {c, 9}];
chk["S4: the E8 eq:E6ILRside in q-form: 4 q^{2j+1} L_mp/((q^{2j}-1)(q^{2j+2}-1)) at the points, 4q(q^2+1)W/(q^2-1)^2 - 2iqR/(q^2-1) in 1_C, -2iqW/(q^2-1) in omega_C (L, W, R of e8lg-k2.m), 81 entries",
  matZeroQ[LRm - lrHand]];
lhsId = LRm.chZq.MK; rhsId = OPm.chX;
idOK = Table[zeroQ[lhsId[[i, j]] - rhsId[[i, j]]], {i, 9}, {j, 9}];
chk["S4: THE ASSEMBLED IDENTITY (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X: LR chZq M_K = OP ch_X in all 81 entries", Count[Flatten[idOK], True] == 81];
nzRhs = Count[Flatten[Map[nonzeroQ, rhsId, {2}]], True];
chk["S4: non-vacuity: all 81 entries of OP ch_X are certified nonzero (" <> ToString[nzRhs] <> " of 81)", nzRhs == 81];
chk["S4: the common value equals m6-K's T (81 entries)", matZeroQ[rhsId - K6["T"]]];
chk["S4: fields: OP lies in Q(sqrt5)(q) (fixed by et -> et^9 and et^11, which generate Gal(Q(zeta_20)/Q(sqrt5))), LR in Q(i)(q) (fixed by et -> et^13, which generates Gal(Q(zeta_20)/Q(i))), both sides of the identity in Q(q) (fixed by et -> et^3 and et^11, which generate the whole Galois group)",
  AllTrue[Flatten[OPm], galFixQ[#, {9, 11}] &] && AllTrue[Flatten[LRm], galFixQ[#, {13}] &] && AllTrue[Flatten[rhsId], galFixQ[#, {3, 11}] &] &&
   AllTrue[Flatten[lhsId], galFixQ[#, {3, 11}] &]];
chk["S4: OP is not in Q(q) (an entry of the column [5] is moved by et -> et^3, sqrt5 -> -sqrt5: certified nonzero), LR is not in Q(q) (an entry of the column omega_C is moved by et -> et^3, i -> -i)",
  nonzeroQ[toE[OPm[[1, 6]]] - galE[OPm[[1, 6]], 3]] && nonzeroQ[toE[LRm[[1, 9]]] - galE[LRm[[1, 9]], 3]]];
(* controls, each refuted by a certified nonzero or a certified pole *)
gxSw = ReplacePart[GammaX, {{6, 6} -> GammaX[[7, 7]], {7, 7} -> GammaX[[6, 6]]}];
refusalChk["with the Gamma factors of [5] and [5'] exchanged in Gamma_X the reducer refuses the entries of the columns [5], [5'] (no reflection pairs)",
  failedCount[redMatrix[Bmat[[All, {6, 7}]].gxSw[[{6, 7}, {6, 7}]], normF]] == 18];
ctrl["S4: Gamma_X with the Gamma factors of [5] and [5'] exchanged breaks B Gamma_X = F OP: at h0 = -4/5 the entry (ray 0, [5]) has a certified simple pole (Gamma(2/5 + h/2)), while F OP_{0,[5]} is finite there (exact)",
  gammaPoleOrder[Bmat[[1, 6]] gxSw[[6, 6]], -4/5] === 1 && finiteAtQ[Fz OPm[[1, 6]], -4/5]];
gzNoH = ReplacePart[GammaZ, {9, 8} -> 0];
rgNoH = redGen[(RM.gzNoH.Dm)[[1, 8]], normF];
hcNoH = If[rgNoH === $Failed, {}, harmCoeffs[rgNoH]];
ctrl["S4: Gamma_Z without its harmonic entry: in the column 1_C (ray 0) the coefficient of the canonical H_h is a certified nonzero element of Q(zeta_20)(q, pi), and (chZq M_K)_{1_C, O_1} = 1, so the identity entry would contain c H_h, c != 0 (H_{h+2} - H_h != 0: not F times a function of q)",
  rgNoH =!= $Failed && Length[hcNoH] == 1 && hcNoH[[1, 1]] === HarmonicNumber[hh] && nonzeroQ[hcNoH[[1, 2]]] && (chZq.MK)[[8, 1]] === 1];
MKsw = MK[[All, {1, 3, 2, 4, 5, 6, 7, 8, 9}]];
ctrl["S4: M_K with the columns 2 and 2' exchanged breaks the identity (a certified nonzero entry of LR chZq M_K' - OP ch_X)",
  AnyTrue[Flatten[LRm.chZq.MKsw - rhsId], nonzeroQ]];
R1 = Rm /. q -> 1;
LR1 = redMatrix[R1.Mm.GammaZ.Dm, normF];
ctrl["S4: R(1) (the powers of q of R dropped) in place of R(q) breaks the identity (the reductions succeed; a certified nonzero entry)",
  failedCount[LR1] == 0 && AnyTrue[Flatten[LR1.chZq.MK - rhsId], nonzeroQ]];
ctrl["S4: chZq with its omega_C entry 2i q^-60 replaced by 2 q^-60 breaks the identity (a certified nonzero entry)",
  AnyTrue[Flatten[LRm.ReplacePart[chZq, {9, 3} -> chZq[[9, 3]]/I].MK - rhsId], nonzeroQ]];
note["example (ray 0, rho = 1): OP ch_X = ", InputForm[Factor[toQq[rhsId[[1, 1]]]]]];
chk["S4: example (ray 0, rho = 1), the Molien series: OP ch_X = -8q(q^30 + 1)/((q^12 - 1)(q^20 - 1))", zeroQ[rhsId[[1, 1]] + 8 q (q^30 + 1)/((q^12 - 1) (q^20 - 1))]];

(* ======================================================================================================================== *)
section["S5  U_K computed from the exact objects: V := ((R M) Gamma_Z ch_Z)^{-1} (B Gamma_X ch_X) = (LR chZq)^{-1} (OP ch_X)"];
Pq = Map[toQq, LRm.chZq, {2}]; Qq = Map[toQq, rhsId, {2}];
note["P, Q brought to Q(q)", tmA[]];
chk["S5: P := LR chZq and Q := OP ch_X lie in Q(q) entrywise (canonical forms by the product of the distinct conjugates of the denominators)",
  failedCount[Pq] == 0 && failedCount[Qq] == 0 && FreeQ[{Pq, Qq}, et | I | Pi | hh | nu]];
detP = Together[Det[Pq]];
chk["S5: det P != 0 (P invertible over Q(q))", detP =!= 0];
tLS = AbsoluteTime[];
Vm = Together[LinearSolve[Pq, Qq]];
note["LinearSolve over Q(q): ", Round[AbsoluteTime[] - tLS, 0.1], " s"];
chk["S5: U_K = V = M_K EXACTLY: the solution of P V = Q over Q(q) equals the McKay matrix in all 81 entries", Together[Vm - MK] === ConstantArray[0, {9, 9}]];
chk["S5: P M_K = Q over Q(q) (the identity once more, in the Q(q)-forms)", Together[Pq.MK - Qq] === ConstantArray[0, {9, 9}]];
Rp = ReplacePart[Rm, {2, 5} -> -q^4];
LRp = redMatrix[Rp.Mm.GammaZ.Dm, normF];
ctrl["S5: with one entry of R perturbed (R[ray 8, 3'] = -q^8 -> -q^4) the solution is not M_K (a certified nonzero entry of LR' chZq M_K - OP ch_X)",
  failedCount[LRp] == 0 && AnyTrue[Flatten[LRp.chZq.MK - rhsId], nonzeroQ]];

(* ======================================================================================================================== *)
section["S6  U_K in GL_9(Z[q, 1/q]), det U_K = q^164"];
chk["S6: every entry of V is a Laurent polynomial in q with integer coefficients", AllTrue[Flatten[Vm], lpQ]];
detV = Together[Det[Vm]];
chk["S6: det V = q^164", detV === q^164];
Vinv = Together[Inverse[Vm]];
chk["S6: V^{-1} has integer Laurent polynomial entries (= MKinv of K.m), so V lies in GL_9(Z[q, 1/q])", AllTrue[Flatten[Vinv], lpQ] && Together[Vinv - K6["MKinv"]] === ConstantArray[0, {9, 9}]];
chk["S6: det Q = det P det M_K (the determinant of the identity)", Together[Det[Qq] - detP Det[MK]] === 0];
dimsStd = gd["dims"]; nodeCh = gd["nodeChar"];
chk["S6: classical limit: V(1) sends O_rho to O(phi_{k(rho)}) + (dim rho - 1) O_Z (rho != 1, k(rho) the node with nodeChar = rho) and O_1 to O_Z (Gonzalez-Sprinberg-Verdier)",
  Module[{v1 = Vm /. q -> 1}, v1[[All, 1]] === UnitVector[9, 9] &&
    AllTrue[Range[2, 9], (v1[[All, #]] === (UnitVector[9, First[FirstPosition[nodeCh, #]]] + (dimsStd[[#]] - 1) UnitVector[9, 9])) &]]];
ctrl["S6: M_K with its entry (O_Z, O_1) changed from 1 to q has det q^165, not q^164 (exact)", Together[Det[ReplacePart[MK, {9, 1} -> q]]] =!= q^164];

(* ======================================================================================================================== *)
section["S7  symplecticity: the framing isometries, the McKay isometry for V, and U(-z)^T eta_Z U(z) = eta_X"];
flip[x_] := x /. {hh -> -hh, q -> 1/q};          (* z -> -z at fixed nu *)
(* Every special function sits in Gamma_X and Gamma_Z.  By the associativity of the matrix product,
     (Gamma_Z W)(-z)^T eta_Z (Gamma_Z W)(z) = W(-z)^T [Gamma_Z(-z)^T eta_Z Gamma_Z(z)] W(z)
   for any matrix W free of special functions (W = ch_Z, or ch_Z V ch_X^{-1}); the middle matrix GZm (block diagonal: the seven points and
   the 2 x 2 block of C) is reduced entry by entry by redGen (its C-block keeps the rational factor nu/(pi hh), which the omega_C row of ch_Z,
   (pi hh/nu) 2i q^-60, cancels), and the rest is exact rational arithmetic over Q(zeta_20)(q, hh, nu, pi); the results must be free of hh,
   nu, pi (zeroQ).  The same for Gamma_X (diagonal; ch_X is constant). *)
GZm = Transpose[flip[GammaZ]].etaZ.GammaZ;
GZmR = Map[redGen[#, 1/cz] &, GZm, {2}];
GXd = redMatrix[flip[GammaX].etaX.GammaX, 1/cz];
note["the middle matrices reduced", tmA[]];
chk["S7: Gamma_Z(-z)^T eta_Z Gamma_Z(z) = c(z) times a matrix of rational functions of q, hh, nu, pi (every entry reduces; no harmonic number remains: the H_h, H_{-h} of the C-block combine to pi h cot(pi h)); Gamma_X(-z) eta_X Gamma_X(z) = c(z) times a rational diagonal matrix",
  failedCount[GZmR] == 0 && FreeQ[GZmR, HarmonicNumber | Gamma] && failedCount[GXd] == 0];
IZ = Together[toE[Transpose[flip[chZ]].GZmR.chZ]];
chk["S7: (Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = c(z) chi_Z (81 entries, free of hh, nu, pi)", matZeroQ[IZ - chiZ]];
IX = Transpose[chX].GXd.chX;
chk["S7: (Gamma_X ch_X)(-z)^T eta_X (Gamma_X ch_X)(z) = c(z) chi_X (81 entries)", matZeroQ[IX - chiX]];
chk["S7: the McKay isometry for the computed V: V(1/q)^T chi_Z V(q) = chi_X (81 entries)", Together[Transpose[Vm /. q -> 1/q].chiZ.Vm - chiX] === ConstantArray[0, {9, 9}]];
note["the two isometries and the McKay isometry checked", tmA[]];
Wm = Expand[chZ.Vm.chXinv];                 (* U = Y Gamma_X^{-1}, Y := Gamma_Z ch_Z V ch_X^{-1} = Gamma_Z Wm *)
SY = Together[toE[Transpose[flip[Wm]].GZmR.Wm]];
note["Y(-z)^T eta_Z Y(z) computed", tmA[]];
chk["S7: U(-z)^T eta_Z U(z) = eta_X for U = Gamma_Z ch_Z V (Gamma_X ch_X)^{-1}: Y(-z)^T eta_Z Y(z) = Gamma_X(-z) eta_X Gamma_X(z), 81 entries (Y = Gamma_Z ch_Z V ch_X^{-1}, Gamma_X diagonal)",
  matZeroQ[SY - GXd]];
chk["S7: Gamma_X(-z) eta_X Gamma_X(z)/c(z) = diag(1/(120 (1 - 1/q)^2), 1/(|C(g_c)| det(1 - g_c/q))) (diagonal, the class weights)",
  matZeroQ[GXd - DiagonalMatrix[Join[{1/(120 (1 - 1/q)^2)}, Table[1/(centOrd[[c]] (1 - chiV[[c]]/q + 1/q^2)), {c, 2, 9}]]]]];
etaZnoOff = ReplacePart[etaZ, {{8, 9} -> 0, {9, 8} -> 0}];
GZmNo = Map[redGen[#, 1/cz] &, Transpose[flip[GammaZ]].etaZnoOff.GammaZ, {2}];
rgEta = If[failedCount[GZmNo] > 0, $Failed, Together[toE[(Transpose[flip[chZ]].GZmNo.chZ)[[9, 9]]]]];
ctrl["S7: eta_Z without its off-diagonal 1/(2 nu) breaks the isometry of Z: the reduced entry (O_Z, O_Z) minus chi_Z is a certified nonzero rational function of q, hh, pi",
  rgEta =!= $Failed && FreeQ[rgEta, HarmonicNumber | Gamma] && nonzeroQ[rgEta - chiZ[[9, 9]]]];
ctrl["S7: c(z) without its factor 1/q: the reduced pairing of Z is not chi_Z (a certified nonzero entry)", AnyTrue[Flatten[q IZ - chiZ], nonzeroQ]];
ctrl["S7: V(q)^T in place of V(1/q)^T breaks the McKay isometry (a certified nonzero entry)", AnyTrue[Flatten[Transpose[Vm].chiZ.Vm - chiX], nonzeroQ]];
Wsw = Expand[chZ.MKsw.chXinv];
SYsw = Together[toE[Transpose[flip[Wsw]].GZmR.Wsw]];
ctrl["S7: U built from M_K with the columns 2, 2' exchanged is not symplectic (a certified nonzero entry of Y'(-z)^T eta_Z Y'(z) - Gamma_X(-z) eta_X Gamma_X(z))",
  AnyTrue[Flatten[SYsw - GXd], nonzeroQ]];

(* ======================================================================================================================== *)
section["S8  determinants (m6-B's det B, m6-K's det A^{-1}_K, PZ, PA) against the reduced matrices; the exceptional sets of Step 2"];
detChZq = Together[Det[chZq]];
pzK = K6["PZ"]; paK = K6["PA"];
cyc[n_] := Cyclotomic[n, q];
chk["S8: det chZq = 2i PZ(q), PZ = q^-298 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8, so det ch_Z = (2 pi i/z) PZ",
  Together[detChZq - 2 I pzK] === 0 && Together[pzK - q^-298 cyc[1]^7 cyc[2]^7 cyc[4]^3 cyc[3] cyc[6] cyc[8]] === 0];
chk["S8: det ch_X = 144000 = 2^7 3^2 5^3 (rational), and its square is prod_c |C(g_c)| = 2^14 3^4 5^6",
  RootReduce[Det[chX] - 144000] === 0 && Times @@ centOrd === 144000^2 && FactorInteger[144000] === {{2, 7}, {3, 2}, {5, 3}}];
detBc = normG[cvB[B6["detB"]]];
detGX = Times @@ Diagonal[GammaX];
rB = redFull[detBc detGX 144000, 1/Fz^9];
note["det B reduced", tmA[]];
chk["S8: m6-B's closed det B: det(B) det(Gamma_X ch_X) = F^9 det Q (the reducer pairs all 36 Gamma factors; the 18 sines by backtracking)",
  rB =!= $Failed && zeroQ[rB - Together[Det[Qq]]]];
chk["S8: det B (m6-B) = -q^214 Gamma(rho)^2 prod_c Gamma(rho + f1) Gamma(rho + f2)/(36000 z Gamma(-h)^9), rho = -h/2 (the formula re-read; its q-part is the monomial q^214)",
  Together[detBc - (-q^214 Gamma[-hh/2]^2 Product[Gamma[agesStd[[c, 1]] - hh/2] Gamma[agesStd[[c, 2]] - hh/2], {c, 2, 9}]/(36000 (2 nu/hh) Gamma[-hh]^9))] === 0];
detAKc = (2 Pi I/(2 nu/hh)) paK Product[Gamma[-wtStd[[p, 1]] hh/2] Gamma[-wtStd[[p, 2]] hh/2], {p, 7}]/((2 nu/hh)^7 Gamma[-hh]^7);
detGZ = Times @@ Diagonal[GammaZ];
chk["S8: Gamma_Z is block lower-triangular, so det Gamma_Z is the product of its diagonal", UpperTriangularize[GammaZ, 1] === ConstantArray[0, {9, 9}]];
rA = redFull[detAKc detGZ (Pi hh/(2 nu)) detChZq, 1/Fz^9];
chk["S8: m6-K's det A^{-1}_K = (2 pi i/z) PA prod_p Gamma(-a1 h/2) Gamma(-a2 h/2)/(z^7 Gamma(-h)^7): det(A^{-1}_K) det(Gamma_Z ch_Z) = F^9 det P",
  rA =!= $Failed && zeroQ[rA - detP]];
chk["S8: PA = 4 q^320 Phi_1^7 Phi_2^7 Phi_4^3 Phi_3 Phi_6 Phi_8 = 4 q^618 PZ", Together[paK - 4 q^320 cyc[1]^7 cyc[2]^7 cyc[4]^3 cyc[3] cyc[6] cyc[8]] === 0 && Together[paK - 4 q^618 pzK] === 0];
rAw = redFull[(detAKc/cyc[8]) detGZ (Pi hh/(2 nu)) detChZq, 1/Fz^9];
ctrl["S8: a wrong PA (the factor Phi_8 dropped) fails the determinant identity (a certified nonzero)", rAw =!= $Failed && nonzeroQ[rAw - detP]];
(* the poles of the framing matrices and the zeros of det ch_Z in Re h < 0, on the window [-6, 0) of (1/60) Z, which contains every such point there *)
polesOfArg[y_, lo_] := Module[{a, b}, {a, b} = affAB[y];
   If[b == 0, {}, Select[Table[(-n - a)/b, {n, 0, Ceiling[Abs[6 b]] + Ceiling[Abs[a]] + 2}], lo <= # < 0 &]]];
gArgs[m_] := Union[Cases[m, Gamma[y_] :> Expand[y], Infinity]];
hPoles = Range[-6, -1];                                        (* H_h = psi(1 + h) + gamma: poles at the negative integers *)
win = Range[-360, -1]/60;
(* Phi_n(e^{i pi h}) = 0 iff e^{i pi h} has order n; for h = a/b in lowest terms the order is 2b/gcd(a, 2b) *)
ordQ[h_] := Module[{a = Numerator[h], b = Denominator[h]}, 2 b/GCD[a, 2 b]];
zerosChZ = Select[win, MemberQ[{1, 2, 3, 4, 6, 8}, ordQ[#]] &];
poleSet[gx_, gz_] := Union[Flatten[{polesOfArg[#, -6] & /@ gArgs[Diagonal[gx]], polesOfArg[#, -6] & /@ gArgs[Diagonal[gz]], hPoles}]];
SX6 = Union[poleSet[GammaX, GammaZ], zerosChZ];
SXclosed = Select[win, IntegerQ[4 #] || IntegerQ[3 #] || IntegerQ[5 #] &];
PJ6 = Select[win, IntegerQ[3 #] || IntegerQ[4 #] &];
fifths = Select[win, IntegerQ[5 #] && ! IntegerQ[#] &];
chk["S8: the poles of Gamma_X, Gamma_Z and the zeros of det ch_Z in [-6, 0) are exactly S_X = -((1/4)Z_{>0} u (1/3)Z_{>0} u (1/5)Z_{>0}) there (" <> ToString[Length[SXclosed]] <> " points)",
  SX6 === SXclosed];
chk["S8: the poles of Gamma_X in [-6, 0) are -((1/2)Z u (1/3)Z u (1/5)Z)_{>0}, those of Gamma_Z are -((1/4)Z u (1/3)Z u (1/5)Z)_{>0}, the zeros of det ch_Z are P_J^- (all on the window)",
  poleSet[GammaX, IdentityMatrix[9]] === Union[Select[win, IntegerQ[2 #] || IntegerQ[3 #] || IntegerQ[5 #] &], hPoles] &&
   Union[Flatten[polesOfArg[#, -6] & /@ gArgs[Diagonal[GammaX]]]] === Select[win, IntegerQ[2 #] || IntegerQ[3 #] || IntegerQ[5 #] &] &&
   Union[Flatten[{polesOfArg[#, -6] & /@ gArgs[Diagonal[GammaZ]], hPoles}]] === Select[win, IntegerQ[4 #] || IntegerQ[3 #] || IntegerQ[5 #] &] &&
   zerosChZ === PJ6];
chk["S8: P_J^- lies in S_X, and S_X minus P_J = S_X n Omega = the non-integral fifths {-k/5 : 5 not | k}; max S_X = -1/5, max P_J^- = -1/4",
  SubsetQ[SX6, PJ6] && Complement[SX6, PJ6] === fifths && Max[SX6] == -1/5 && Max[PJ6] == -1/4];
chk["S8: the identification strip E = {-17/621 < Re h < 0} meets neither S_X nor P_J (both are real with maxima -1/5 and -1/4 < -17/621)", -1/5 < -17/621 && -1/4 < -17/621];
gArgPole[y_, h0_] := Module[{v = Expand[y] /. hh -> h0}, IntegerQ[v] && v <= 0];
srcX[h0_] := Select[Range[2, 9], Function[c, AnyTrue[agesStd[[c]], gArgPole[# + hh/2, h0] &]]];
srcZ[h0_] := Select[Range[7], Function[p, AnyTrue[wtStd[[p]], gArgPole[1 + # hh/2, h0] &]]];
srcOK = AllTrue[fifths, Function[h0, Module[{sx = srcX[h0], sz = srcZ[h0], k = -5 h0},
      Length[sx] == 1 && sz === {6} && ! gArgPole[1 + hh/2, h0] && ! gArgPole[1 + hh, h0] && ! IntegerQ[h0] &&
       sx === {Which[MemberQ[{2, 8}, Mod[k, 10]], 6, MemberQ[{4, 6}, Mod[k, 10]], 7, MemberQ[{1, 9}, Mod[k, 10]], 8, True, 9]}]]];
chk["S8: every point -k/5 of S_X n Omega in [-6, 0) is a pole of BOTH framings, with exactly two sources: Gamma(1 + 5h) at p7 in Gamma_Z, and one Gamma factor of the sector [5] (k = 2, 8 mod 10), [5'] (4, 6), [10] (1, 9) or [10'] (3, 7) in Gamma_X",
  srcOK];
gxNo = ReplacePart[GammaX, Table[{c, c} -> GammaX[[3, 3]], {c, 6, 9}]];
gzNo = ReplacePart[GammaZ, {6, 6} -> GammaZ[[7, 7]]];
ctrl["S8: with the sectors [5], [5'], [10], [10'] given the ages of [4] and p7 the weights of p8, the pole set misses the non-integral fifths (e.g. -1/5): exact set inequality",
  ! MemberQ[poleSet[gxNo, gzNo], -1/5] && Union[poleSet[gxNo, gzNo], zerosChZ] =!= SX6];
chk["S8: either source alone produces all non-integral fifths: the sectors [5], [5'], [10], [10'] of Gamma_X, and p7 in Gamma_Z",
  SubsetQ[poleSet[GammaX, gzNo], fifths] && SubsetQ[poleSet[gxNo, GammaZ], fifths]];
chk["S8: A^{-1}_K and M have their poles in Re h < 0 only in P_J (their Gamma(c h), c = 1..4, in numerators; Gamma(-c h) poles in Re h >= 0; Gamma(-h) only in denominators; H_{-1-h} poles at Z_{>=0})",
  Module[{ga = Union[Cases[AinvK, Gamma[y_] :> Expand[y/hh], Infinity]], pl},
   pl = Union[Flatten[Table[If[c > 0, Select[Range[-6 c, -1]/c, -6 <= # < 0 &], {}], {c, ga}]]];
   SubsetQ[PJ6, pl] && AllTrue[Flatten[AinvK], FreeQ[Denominator[Together[#]], Gamma[y_] /; Coefficient[Expand[y], hh] > 0] &]]];

(* ======================================================================================================================== *)
section["S9  the labelling facts used (rmk:E8Ilabelling): self-inverse classes, no automorphisms, nodeChar unique, Galois moves V, the roots"];
chk["S9: every class of 2I is self-inverse (invClass = identity), so rho^* = rho for all nine rho, every character is real", gd["invClass"] === Range[9]];
cart = gd["Cart"];
dynAut = Select[Permutations[Range[8]], cart[[#, #]] === cart &];
chk["S9: the E8 Cartan matrix has no automorphism other than the identity (40320 permutations tested)", dynAut === {Range[8]}];
ctrl["S9: the A7 sub-diagram (nodes 1..7, a chain) does have its flip: 2 automorphisms (the search is not vacuous; exact count)",
  Length[Select[Permutations[Range[7]], cart[[Range[7], Range[7]]][[#, #]] === cart[[Range[7], Range[7]]] &]] == 2];
mck = Table[RootReduce[(1/120) Sum[gd["clSize"][[c]] chX[[c, 2]] chX[[c, r]] chX[[c, s]], {c, 9}]], {r, 9}, {s, 9}];
chk["S9: the McKay graph of V (the multiplicities of sigma in V (x) rho) is integral and symmetric, with the trivial character adjacent only to V = 2, and equals 2 Id minus the affine E8 Cartan matrix in the order (1, nodeChar)",
  AllTrue[Flatten[mck], IntegerQ] && mck === Transpose[mck] && mck[[1]] === UnitVector[9, 2] &&
   Module[{ord = Join[{1}, nodeCh], aff}, aff = ArrayFlatten[{{{{2}}, {-UnitVector[8, 7]}}, {Transpose[{-UnitVector[8, 7]}], cart}}];
    mck[[ord, ord]] === 2 IdentityMatrix[9] - aff]];
mckAut = Select[Permutations[Range[2, 9]], Function[pp, Module[{full = Join[{1}, pp]}, mck[[full, full]] === mck]]];
chk["S9: the McKay graph has no automorphism fixing the trivial character other than the identity (40320 permutations of the nontrivial irreducibles tested)", mckAut === {Range[2, 9]}];
adjD = 2 IdentityMatrix[8] - cart;
isoN = Select[Permutations[Range[2, 9]], Function[pp, mck[[pp, pp]] === adjD]];
chk["S9: nodeChar = (2', 4', 6, 5, 4, 3, 2, 3') is the ONLY bijection of the Dynkin nodes onto the nontrivial irreducibles carrying the Dynkin graph onto the McKay graph minus the trivial vertex (40320 tested)",
  isoN === {nodeCh} && irrStd[[nodeCh]] === {"2'", "4'", "6", "5", "4", "3", "2", "3'"}];
chk["S9: the Galois conjugation sqrt5 -> -sqrt5 (galoisClass, galoisIrrep of the group data) exchanges [5] <-> [5'], [10] <-> [10'], 2 <-> 2', 3 <-> 3', and MOVES V = 2 to 2' (so it is not a relabelling of the McKay correspondence)",
  gd["galoisClass"] === {1, 2, 3, 4, 5, 7, 6, 9, 8} && gd["galoisIrrep"] === {1, 3, 2, 5, 4, 6, 7, 8, 9} && gd["galoisIrrep"][[2]] =!= 2 &&
   rrZeroQ[Table[chX[[gd["galoisClass"][[c]], r]] - chX[[c, gd["galoisIrrep"][[r]]]], {c, 9}, {r, 9}]]];
(* the 240 roots: the orbit of alpha_1 under the simple reflections s_i(beta) = beta - (beta . Cart)_i e_i (root coordinates) *)
reflI[b_, i_] := b - (b.cart)[[i]] UnitVector[8, i];
orb = Module[{seen = {UnitVector[8, 1]}, frontier = {UnitVector[8, 1]}, new},
   While[frontier =!= {}, new = Complement[Union[Flatten[Table[reflI[b, i], {b, frontier}, {i, 8}], 1]], seen]; seen = Union[seen, new]; frontier = new]; seen];
chk["S9: the 240 roots of E8 are ONE W(E8)-orbit (the orbit of alpha_1 under the simple reflections) closed under negation, = +-posRoots of the group data: the alternative orbit of rmk:E6Ilabelling (d) does not arise",
  Length[orb] == 240 && Sort[orb] === Sort[Join[gd["posRoots"], -gd["posRoots"]]] && Sort[-orb] === Sort[orb]];
ctrl["S9: the 120 positive roots alone are not closed under negation (exact set inequality)", Sort[-gd["posRoots"]] =!= Sort[gd["posRoots"]]];

(* ======================================================================================================================== *)
section["S10  the audit: the final logs of the E8 chain and of workflow 6 (ALL CHECKS PASSED, no failure line, and the sha256 of the folder's archive list)"];
(* the archive lists *)
sumsOf = <||>;
getSums[key_, f_] := (sumsOf[key] = asmSums[f]; Print["    archive list ", short[f], ": ", Length[sumsOf[key]], " entries, sha256 ", StringTake[asmHash[f], 8]]);
Do[getSums[d, R8 <> "/" <> d <> "/SHA256SUMS.txt"], {d, {"o2", "lr8", "lr8c1", "lr8c23", "lr8d4", "lr8d5"}}];
getSums["e8-lr-c1", P <> "/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt"];
getSums["work", P <> "/work/MANIFEST.sha256"];
getSums["m6-B", LM <> "/m6-B/SHA256SUMS.txt"]; getSums["m6-K", LM <> "/m6-K/SHA256SUMS.txt"];
(* the SHEET log is bound in PL-E8-notes.txt (bound by sha256 in S0), the K1X and F logs in the brief (S0) *)
plLine = Select[asmLines[inP["pl"]], StringContainsQ[#, "P/cluster/e8-run1/e8-sheet/logs/asm.log"] && StringContainsQ[#, "0e701b87"] &];
sheetHash = If[plLine === {}, "none", First[StringCases[First[plLine], RegularExpression["[0-9a-f]{64}"]]]];
sumsOf["brief"] = <|"cluster/e8-pilots/e8-k1x/logs/analyse.log" -> inH["k1xlog"], "cluster/e8-track-final/e8-track-survey/logs/assemble.log" -> inH["Flog"],
   "cluster/e8-run1/e8-sheet/logs/asm.log" -> sheetHash|>;
(* an audit entry: {path, archive list key, path relative to that list, kind} *)
rel[f_, base_] := StringDrop[f, StringLength[base] + 1];
lr = R8 <> "/lr8"; c1 = R8 <> "/lr8c1"; c23 = R8 <> "/lr8c23"; d4 = R8 <> "/lr8d4"; w5 = R8 <> "/lr8d5"; o2 = R8 <> "/o2";
mk[list_, key_, base_] := ({#, key, rel[#, base], "std"} & /@ list);
logsA = Join[
   mk[(lr <> "/p1/logs/" <> # <> ".log") & /@ {"p1-mom-1", "p1-exact-a-1", "p1-exact-c-2", "p1-shift-2", "p1-shiftp-2", "p1-sheet-2", "p1-disc-2"}, "lr8", lr],
   mk[(lr <> "/p3/logs/" <> # <> ".log") & /@ {"e8-jz-a-3", "e8-jz-b-3-n4", "e8-jz-c-3"}, "lr8", lr],
   mk[(lr <> "/a1/logs/" <> # <> ".log") & /@ {"a1-levi", "a1-levi-B", "a1-series-A", "a1-series-B", "a1-charts", "a1-charts-E7", "a1-fibre-t10", "a1-fibre-t20",
      "a1-table", "a1-sym-norm-A", "a1-sym-norm-E45-403o2", "a1-sym-norm-E56-403o2", "a1-sym-norm-E56-203"}, "lr8", lr],
   mk[(lr <> "/a2/logs/" <> # <> ".log") & /@ {"e8a2-sym", "e8a2-quad-a12-set1", "e8a2-quad-a12-set2", "e8a2-quad-a3-set1", "e8a2-quad-a3-set2", "e8a2-quad-a3-set3",
      "e8a2-quad-a4-set1", "e8a2-quad-a4-set2", "e8a2-quad-a4-set3", "e8a2-gapn", "e8a2-plateau", "e8a2-out"}, "lr8", lr],
   mk[(lr <> "/b1/logs/" <> # <> ".log") & /@ {"b1-geom", "b1-book", "b1-chart", "b1-table", "b1-perm"}, "lr8", lr],
   mk[(lr <> "/b2/logs/" <> # <> ".log") & /@ {"b2-geom", "b2-book", "b2-chart", "b2-table"}, "lr8", lr],
   mk[(lr <> "/v-int/logs/" <> # <> ".log") & /@ {"v-a4", "v-plat", "v-tab", "v-cmp"}, "lr8", lr],
   mk[(lr <> "/v-book/logs/" <> # <> ".log") & /@ {"vb-geom", "vb-book", "vb-attack", "vb-search-famA3", "vb-search-famA4", "vb-search-ident", "vb-search-pairs"}, "lr8", lr],
   mk[{lr <> "/v-rev/logs/v-pl-chk.log", lr <> "/fix/logs/fix-cmp.log"}, "lr8", lr],
   mk[(lr <> "/fix-verify/logs/" <> # <> ".log") & /@ {"fv-K", "fv-b2", "fv-cmp"}, "lr8", lr],
   mk[(o2 <> "/" <> # <> ".log") & /@ {"s213/logs/e8-s213", "orb/logs/e8-orb", "s214/logs/e8-s214", "s214/logs/e8-s214b", "s212/logs/s212-compare", "s215/logs/e8-s215",
      "notes/chk/logs/e8-notes-k"}, "o2", o2],
   mk[(c1 <> "/post-s3/bind/logs/" <> # <> ".log") & /@ {"asm8-a-bundle-S3", "bind-s3", "check-c1-rerun", "cmp-asm"}, "lr8c1", c1],
   mk[{c1 <> "/post-s3/v-bind/logs/vbind.log"}, "lr8c1", c1],
   mk[(c1 <> "/post-s3/bind/asm/final/logs/" <> # <> ".log") & /@ {"c1-a3/a3-a", "c1-a3/a3-b-t5", "c1-a3/a3-d", "c1-a4/c1a4-a", "c1-a4/c1a4-b", "c1-cub/cub-a",
      "c1-cub/cub-b-t5", "c1-node/c8n-a", "c1-node/c8n-b", "c1-pre/steps156-a", "c1-pre/steps156-b", "c1-quint/c1qi-a", "c1-quint/c1qi-b-t5",
      "rerun-v-att/c1-a3/a3-b-rerun", "rerun-v-att/c1-a4/c1a4-b-rerun", "rerun-v-att/c1-cub/cub-b-rerun", "rerun-v-att/c1-node/c8n-b-rerun",
      "rerun-v-att/c1-quint/c1qi-b-rerun", "rerun-v-ver/c1-a3/a3-b-t5", "rerun-v-ver/c1-a4/c1a4-b", "rerun-v-ver/c1-cub/cub-b-t5", "rerun-v-ver/c1-node/c8n-b",
      "rerun-v-ver/c1-quint/c1qi-b-t5"}, "lr8c1", c1],
   mk[(c1 <> "/" <> # <> ".log") & /@ {"c1-asm/logs/asm8-a", "c1-asm/logs/asm8-c", "c1-asm/logs/steps156-c-final", "c1-asm/logs/steps156-d-final",
      "v-final/logs/vf-asm", "v-final/logs/vf-asm8-a-bundle", "v-final/logs/vf-asm8-a-local", "v-final/logs/vf-steps156-d", "v-att/logs/vatt-global",
      "v-att/logs/vatt-sample", "v-ver/logs/vv-asm", "v-ver/logs/vv-sample", "v-kraw/logs/kr8-h1", "v-kraw/logs/kr8-main", "v-kraw/logs/kr8-recheck",
      "v-kraw2/logs/kr2e8-main"}, "lr8c1", c1],
   mk[(P <> "/cluster/e8-lr-c1/logs/" <> # <> ".log") & /@ {"levi-S3", "levi-S4", "check-c1"}, "e8-lr-c1", P <> "/cluster/e8-lr-c1"],
   mk[(c23 <> "/" <> # <> ".log") & /@ {"c2-link/logs/link-a", "c2-link/logs/link-c", "c3-one/logs/s8-a", "c3-one/logs/s8-b-A-p1of3", "c3-one/logs/s8-b-A-p2of3",
      "c3-one/logs/s8-b-A-p3of3", "c3-one/logs/s8-b-B-p1of3", "c3-one/logs/s8-b-B-p2of3", "c3-one/logs/s8-b-B-p3of3", "c3-one/logs/s8-c-1", "c3-one/logs/s8-c-2",
      "c3-one/logs/s8-c-3", "c3-one/logs/s8-d", "c3-one/logs/s8-n", "c3-two/logs/st8-a-T12", "c3-two/logs/st8-a-T20", "c3-two/logs/st8-b", "c3-asm/logs/asm8",
      "v-ver/logs/vv-c", "v-ver/logs/vv-n", "v-rev3/logs/vr8-b", "v-rev3/logs/vr8-c", "v-att/logs/va-sets"}, "lr8c23", c23],
   mk[{d4 <> "/d3-asm/logs/d8asm-a.log", d4 <> "/d3-asm/logs/d8asm-b.log"}, "lr8d4", d4],
   mk[(d4 <> "/v-rev4/logs/" <> # <> ".log") & /@ {"rr-d12-a", "rr-d12-b", "rr-d12-c", "rr-d3-a", "rr-d3-b", "rr-d3a4-a", "rr-d3a4-b-info-t7", "rr-d3a4-b",
      "rr-d3a4-c", "rr-d3a4-e", "rr-d3qi-a", "rr-d3qi-b", "rr-d3qi-d", "rr-d8asm-a", "rr-d8asm-b", "rr-d8n-a", "rr-d8n-b-t8-c1o16", "rr-d8n-b-t8",
      "rr-d8n-inspect", "rr-e67-a", "rr-e67-b-pilot", "rr-e67-b", "rr-e67-c", "rr-e67-e", "rr-e67-info", "v8r-band-t8", "v8r-band-t12", "v8r-band-t16",
      "v8r-cov-r2", "v8r-pilot", "v8r-scan-a3-t8", "v8r-scan-a3-t12", "v8r-scan-a3-t16", "v8r-scan-a4-t8", "v8r-scan-a4-t12", "v8r-scan-a4-t16",
      "v8r-scan-cubA-t8", "v8r-scan-cubA-t12", "v8r-scan-cubA-t16", "v8r-scan-cubB-t8", "v8r-scan-cubB-t12", "v8r-scan-cubB-t16", "v8r-scan-quint-t8",
      "v8r-scan-quint-t12", "v8r-scan-quint-t16"}, "lr8d4", d4],
   mk[(w5 <> "/" <> # <> ".log") & /@ {"w5-band/logs/band-a", "w5-band/logs/band-b", "w5-band/logs/band-c", "w5-rep/logs/rep-a", "w5-rep/logs/rep-b", "w5-rep/logs/rep-c",
      "w5-rep/logs/rep-table", "w5-rest/logs/w8r-a", "w5-rest/logs/w8r-b", "w5-rest/logs/w8r-c", "w5-rest/logs/w8r-d", "w5-rest/logs/w8r-e", "w5-split/logs/split-a",
      "w5-split/logs/split-b", "w5-loc/logs/loc-a", "w5-loc/logs/loc-b", "w5-loc/logs/loc-c", "w5-loc/logs/loc-d", "w5-ident/logs/ident-b", "w5-ident/logs/ident-c",
      "w5-ident/logs/ident-d"}, "lr8d5", w5]];
logsB = Join[
   mk[{w5 <> "/w5-ident/logs/ident-a.log", w5 <> "/v-rev5/logs/vr5-rate8.log", w5 <> "/v-rev5/logs/vr5-num8.log"}, "lr8d5", w5],
   mk[(w5 <> "/v-rev5/rerun/" <> # <> ".log") & /@ {"w5-band/logs/band-a", "w5-band/logs/band-b", "w5-band/logs/band-c", "w5-rep/logs/rep-a", "w5-rep/logs/rep-b",
      "w5-rep/logs/rep-c", "w5-rep/logs/rep-table", "w5-rest/logs/w8r-a", "w5-rest/logs/w8r-b", "w5-rest/logs/w8r-c", "w5-rest/logs/w8r-d", "w5-rest/logs/w8r-e",
      "w5-split/logs/split-a", "w5-split/logs/split-b", "w5-loc/logs/loc-a", "w5-loc/logs/loc-b", "w5-loc/logs/loc-c", "w5-loc/logs/loc-d",
      "w5-ident/logs/ident-a", "w5-ident/logs/ident-b", "w5-ident/logs/ident-c", "w5-ident/logs/ident-d"}, "lr8d5", w5],
   {{P <> "/cluster/e8-pilots/e8-k1x/logs/analyse.log", "brief", "cluster/e8-pilots/e8-k1x/logs/analyse.log", "std"},
    {P <> "/cluster/e8-track-final/e8-track-survey/logs/assemble.log", "brief", "cluster/e8-track-final/e8-track-survey/logs/assemble.log", "F"},
    {P <> "/cluster/e8-run1/e8-sheet/logs/asm.log", "brief", "cluster/e8-run1/e8-sheet/logs/asm.log", "SHEET"}},
   mk[(P <> "/work/eki/logs/" <> # <> ".log") & /@ {"e8lg-frame", "e8lg-k2", "e8lg-mkformula", "e8lg-rays3-closed"}, "work", P <> "/work"],
   mk[(LM <> "/m6-B/logs/" <> # <> ".log") & /@ {"m6B-exact-2", "m6B-num-2"}, "m6-B", LM <> "/m6-B"],
   mk[(LM <> "/m6-K/logs/" <> # <> ".log") & /@ {"k8-main", "k8-det", "k8-iso", "k8-data"}, "m6-K", LM <> "/m6-K"]];
(* this workflow's m6-jet (numerical, not used): audited only if its folder is finished (its SHA256SUMS.txt exists) *)
jetSums = LM <> "/m6-jet/SHA256SUMS.txt";
jetFinal = If[Length[$ScriptCommandLine] >= 3, StringSplit[$ScriptCommandLine[[3]], ","], {}];
If[Global`pkgFileExistsQ[jetSums] && jetFinal =!= {}, getSums["m6-jet", jetSums];
  logsB = Join[logsB, mk[(LM <> "/m6-jet/logs/" <> # <> ".log") & /@ jetFinal, "m6-jet", LM <> "/m6-jet"]],
  Print["    m6-jet (numerical, not used): not audited here (", If[Global`pkgFileExistsQ[jetSums], "no final-log list given", "no SHA256SUMS.txt yet"], ")"]];
auditOne[e_] := Module[{ls = asmLines[e[[1]]], h = asmHash[e[[1]]], lst = Lookup[sumsOf, e[[2]], <||>], okT, okH},
   okT = Global`pkgFileExistsQ[e[[1]]] && asmLogTextOK[ls, e[[4]]]; okH = KeyExistsQ[lst, e[[3]]] && lst[e[[3]]] === h;
   {okT, okH}];
auditAll = Join[logsA, logsB];
res = auditOne /@ auditAll;
Do[Print["    ", If[And @@ res[[i]], "ok   ", "BAD  "], If[res[[i, 1]], "", "(text) "], If[res[[i, 2]], "", "(sha256 not as listed) "], short[auditAll[[i, 1]]], "   ",
   asmLogSummary[auditAll[[i, 1]]]], {i, Length[auditAll]}];
badA = Pick[auditAll[[All, 1]], And @@@ res, False];
chk["S10: all " <> ToString[Length[logsA]] <> " final logs of w5-ident's ident-a audit list (LR8, O2, LR8C1 with its Stanage run, LR8C23, LR8D4 assembly and review, workflow 5) end with ALL CHECKS PASSED, have no line starting with a failure marker, and have the sha256 of their folder's archive list" <>
   If[Intersection[badA, logsA[[All, 1]]] === {}, "", "  (bad: " <> ToString[short /@ Intersection[badA, logsA[[All, 1]]]] <> ")"], Intersection[badA, logsA[[All, 1]]] === {}];
chk["S10: the further " <> ToString[Length[logsB]] <> " final logs (w5-ident's ident-a, v-rev5's two and its 22 reruns; K1X analyse.log, F's assemble.log (CERTIFIED line), SHEET's asm.log (LEMMA CERTIFIED line); the four EKI provenance logs; m6-B's and m6-K's runs of record) pass the same audit against their lists (P/work/MANIFEST.sha256, the brief, PL-E8-notes.txt, the LR8M6 folders)" <>
   If[Intersection[badA, logsB[[All, 1]]] === {}, "", "  (bad: " <> ToString[short /@ Intersection[badA, logsB[[All, 1]]]] <> ")"], Intersection[badA, logsB[[All, 1]]] === {}];
asmD = Global`pkgGet[d4 <> "/d3-asm/data/d8asm-a.m"];
asmLogsD = asmD["logs"];
badD = Select[Keys[asmLogsD], ! (asmHash[d4 <> "/" <> #] === asmLogsD[#][[1]] && asmLogTextOK[asmLines[d4 <> "/" <> #], "std"] && Lookup[sumsOf["lr8d4"], #, "none"] === asmLogsD[#][[1]]) &];
chk["S10: d8asm-a.m (sha256 376c8f5d..., bound by ident-a) has the sha256 its archive list records, and its 103 logs of record have the recorded sha256, pass the audit and have the sha256 of LR8D4's archive list" <>
   If[badD === {}, "", "  (bad: " <> ToString[badD] <> ")"],
  asmHash[d4 <> "/d3-asm/data/d8asm-a.m"] === "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb" && sumsOf["lr8d4"]["d3-asm/data/d8asm-a.m"] === asmHash[d4 <> "/d3-asm/data/d8asm-a.m"] &&
   badD === {} && Length[asmLogsD] == 103];
verdictF = Global`pkgImport[P <> "/cluster/e8-track-final/e8-track-survey/results/VERDICT.txt", "Text"];
chk["S10: CERT's VERDICT.txt reads VERDICT: CERTIFIED (0, 6] and its code anchor CODE-SHA256SUMS.txt has sha256 0e43a0cc...",
  StringStartsQ[verdictF, "VERDICT: CERTIFIED (0, 6]"] && asmHash[P <> "/cluster/e8-track-final/e8-track-survey/CODE-SHA256SUMS.txt"] === "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"];
chk["S10: the e8-lr-c1 Stanage run reads VERIFIED (S_3 = w3 + R_3 by full expansion)", StringStartsQ[Global`pkgImport[P <> "/cluster/e8-lr-c1/results/VERDICT.txt", "Text"], "VERIFIED"]];
nAudited = Length[auditAll] + Length[asmLogsD];
note["audited: ", Length[logsA], " + ", Length[logsB], " final logs, and the 103 logs of record of d8asm-a.m: ", nAudited, " in all"];
(* the audit predicate on synthetic logs, and the development logs with documented failures *)
chk["S10: the audit accepts a passing log whose PASS lines quote a failure marker inside the line",
  asmLogTextOK[{"PASS  a", "PASS  CONTROL detected: a log whose last line is SOME CHECKS FAILED is refused", "", "ALL CHECKS PASSED"}, "std"]];
ctrl["S10: the audit refuses a synthetic log with a line starting FAIL", ! asmLogTextOK[{"PASS  a", "FAIL  b", "ALL CHECKS PASSED"}, "std"]];
ctrl["S10: the audit refuses a synthetic log with the launcher's time-limit line", ! asmLogTextOK[{"PASS  a", "[tc-launch] HARD TIME LIMIT of 540 s reached: evaluation aborted", "ALL CHECKS PASSED"}, "std"]];
ctrl["S10: the audit refuses a synthetic log whose last non-empty line is not ALL CHECKS PASSED", ! asmLogTextOK[{"PASS  a", "ALL CHECKS PASSED", "more"}, "std"]];
ctrl["S10: the audit refuses a passing log whose sha256 is not the one its archive list records (m6-B's m6B-exact-2.log checked against the entry of m6B-exact-1.log)",
  ! (sumsOf["m6-B"]["logs/m6B-exact-1.log"] === asmHash[LM <> "/m6-B/logs/m6B-exact-2.log"])];
devLogs = {LM <> "/m6-B/logs/m6B-num-1.log", LM <> "/m6-K/logs/k8-main-pilot1.log", w5 <> "/w5-ident/logs/dev/ident-a-run1.log",
   lr <> "/a1/logs/a1-sym-verbatim-E45-403o2.log", lr <> "/p3/logs/e8-jz-a-1.log", c1 <> "/v-kraw/logs/kr8-recheck-run1.log", d4 <> "/d12/logs/d12-b-1.log",
   w5 <> "/w5-split/logs/split-a-run1.log", P <> "/cluster/e8-lr-c1/logs/levi-S3-ctl.log"};
Do[ctrl["S10: the development or must-fail log " <> short[f] <> " (documented failures) is rejected by the same audit", Global`pkgFileExistsQ[f] && ! asmLogTextOK[asmLines[f], "std"]], {f, devLogs}];

(* ======================================================================================================================== *)
section["OUTPUT  data/asm.m (fail-closed)"];
theorem = "THEOREM E8-MAIN [thm:E8Imain] (the Iritani form of the crepant resolution conjecture for [C^2/2I]).  Let nu != 0, hbar = 2 nu/z, q = e^{i pi hbar}, " <>
   "P_J = (Z/3 u Z/4) \\ {0}, Omega = {Re hbar < 0} \\ P_J, U = A B the matrix of def:E8IU (holomorphic on Omega, Lemma E8-CONN) and U_K = ch_Z^-1 Gamma_Z^-1 U Gamma_X ch_X.  " <>
   "(i) U_K = M_K as meromorphic functions of hbar on Omega; hence U_K extends to an entire function of hbar equal to M_K, U continues meromorphically to hbar in C^x, " <>
   "U Gamma_X ch_X = Gamma_Z ch_Z M_K, every Gamma, digamma and trigonometric function of nu/z in A and B cancels in U_K, U_K in GL_9(Z[q, 1/q]) and det U_K = q^164.  " <>
   "(ii) U(-z)^T eta_Z U(z) = eta_X for U the meromorphic continuation of (i).  No labelling hypothesis enters (the identification of the curves with their labels is forced).";
out = <|"status" -> If[asmAllOK[], "CERTIFIED: written by asm-a.wls after ALL CHECKS PASSED (exact; see REPORT.txt)", "FAILED"],
   "agent" -> "m6-asm (E8, workflow 6 = lr8m6)", "date" -> "18 Oct 2026",
   "scripts" -> <|"asm-a.wls" -> scriptSha, "asm-lib.wl" -> libSha|>,
   "inputs" -> Association[Table[short[inFiles[[i, 3]]] -> hashNow[[i]], {i, Length[inFiles]}]],
   "checks" -> <|"passLines" -> nChkP + nCtrlSeen, "checks" -> nChkP, "controls" -> nCtrlSeen, "controlsTotal" -> nCtrl, "failed" -> nChkF, "reducerRefusalChecks" -> nRefChk|>,
   "theorem" -> theorem,
   "UKcomputed" -> Vm, "detUK" -> detV, "UKinv" -> Vinv, "MK" -> MK,
   "OPside" -> OPm, "LRsideFromRM" -> LRm, "chZq" -> chZq, "P" -> Pq, "Q" -> Qq,
   "field" -> "Q(zeta_20) presented as polynomials in et modulo Phi_20(et) = et^8 - et^6 + et^4 - et^2 + 1; i = et^5, sqrt5 = -1 + 2 et^2 - 2 et^8; reductions in q = e^{i pi hbar} itself",
   "fields" -> "OP in Q(sqrt5)(q) not in Q(q); LR in Q(i)(q) not in Q(q); P = LR chZq and Q = OP ch_X in Q(q)",
   "Omega" -> "{Re hbar < 0} \\ P_J, P_J = (Z/3 u Z/4) \\ {0}",
   "SX" -> "-((1/4)Z_{>0} u (1/3)Z_{>0} u (1/5)Z_{>0})", "SXcapOmega" -> "{-k/5 : k >= 1, 5 not | k} (sources: Gamma(1+5h) at p7 and one sector of [5], [5'], [10], [10'])",
   "OmegaPrime" -> "Omega \\ S_X = {Re hbar < 0} \\ S_X", "strip" -> {-17/621, 0}, "SXwindow" -> SX6,
   "detB" -> "-q^214 Gamma(rho)^2 prod_c Gamma(rho+f1(c)) Gamma(rho+f2(c))/(36000 z Gamma(-hbar)^9), rho = -hbar/2: no zero in Re hbar < 0",
   "auditedLogs" -> nAudited,
   "note" -> "E8 assembly (m6-asm): the exact identity (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X in 81/81 entries, U_K computed = M_K, det q^164, symplecticity, determinants, exceptional sets, labelling facts, the audit; the proofs are in REPORT.txt"|>;
If[asmAllOK[], Global`pkgPut[out, outOK]; Print["  written ", short[outOK], "  sha256 ", asmHash[outOK]], Global`pkgPut[out, outBad]; Print["  NOT written (a check failed): wrote ", short[outBad]]];
summaryExit[];
