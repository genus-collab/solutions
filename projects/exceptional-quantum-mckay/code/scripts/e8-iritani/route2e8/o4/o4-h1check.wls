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
Global`pkgDepth = 2;
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt"};
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> False, "allverb" -> False|>;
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
(* o4-h1check.wls dir=DIR [coll=FILE] [pairs=L:k:k2,...] [tsamples=t1,t2,...] [test=1]
   E8 Iritani form, Part A: the check O4 of e8-thim-trk (its REPORT, section 6), asked for by the user on 11 Oct 2026 ("yes, carry out the
   optional check of the translated class after copyback").  Desktop, seconds; reads class files only (no curve, no track, no library).

   WHAT IT CHECKS: hypothesis (H1) of e8-thim-trk's README (THE LEVEL RELATION) on the class files that e8-thim-classes wrote, for the seven
   classes that e8-thim-trk does NOT integrate and for the pair 1 L0 / 1 L26 that it does (its collection's C3):
       3' 10 = 3' 8 (D = 1)    3 18 = 3 10 (D = 4)    4' 18 = 4' 10 (D = 4)    5 18 = 5 8 (D = 5)
       3' 26 = 3' 8 (D = 9)    4 51 = 4 35 (D = 8)    2' 51 = 2' 17 (D = 17)   1 26 = 1 0 (D = 13)
   For each pair (L, k) -> (L, k + 2D), at EVERY requested time (the 19 times of tsamples.txt) and in the whole file:
     H1a  the ell-positions are translated by exactly 2 pi i D: ell_b, the far end ef, every polyline vertex ("verts"), every taut-string vertex
          ("taut") and every obstacle position ("obs", the obstacle j:n of (L, k) against j:(n + D) of (L, k + 2D), the key sets equal after the
          shift): |ell' - ell - 2 pi i D| <= 1e-15 (absolute; the positions carry about 20 digits and |ell| is at most a few thousand, so their
          rounding is near 1e-17; the smallest polyline clearance is 4.5e-5);
     H1b  the data on the curve are equal: x_b and Lb and Rmax to 1e-30 relative (they carry 40-190 digits); q_b, E and delta to 1e-14 relative
          (they carry 15-20 digits); per sample the root, m, the evolution row i and the working precision exactly; the branch index a, the
          root, m and <root, v> of the file exactly;
     H1c  the bends name the translated obstacles: the bends of every sample, the final bends, the whole bend history ("bendHist": the bends at
          t0 and after every step that changed them, so at EVERY track sample, not only the requested times) and the events (time, type,
          obstacle, side, in order) after the shift j:n -> j:(n + D); the start lift nb + D, the band nR + D, the last event equal.
   Every deviation is measured EXACTLY on the stored numbers (SetPrecision[x, Infinity], then 60 digits), so no comparison depends on
   Mathematica's significance arithmetic; the script also counts how many of the "equal" quantities are bit-identical (INFO).
   Files: test = False (unless test=1), every check of the run passed and every control detected (the file's "checks"), run 1's track
   (trackSHA256 9a6a63d4...), the same library versions in both files of a pair, "tSamples" = the requested times, a sample at each.
   With coll=FILE (the collection's data/e8thim-classes-collected.m): every class file read has the SHA-256 the collection recorded and the
   collection's state "done".
   CONTROLS (in-path: the same function pairCheck on a copy of a real pair, altered in memory, must FAIL, and fail on the targeted sub-check):
   one obstacle moved by 1e-12, one polyline vertex, one taut vertex, ell_b, ef moved by 1e-12; Lb, one coordinate of x_b, Rmax times
   (1 + 1e-25); q -> -q; E, delta times (1 + 1e-12); one bend relabelled to the next lift, one bend side flipped; one bend-history entry
   before the last event relabelled; one event dropped; one sample removed; m + 1; nb + 1; and for EVERY pair: the wrong D (D + 1); and
   the cross-label pair 3' 8 / 3 10 with D = 1 when both files are read.
   pairs=5:8:18,3p:8:10 (p for ') and tsamples=1/10000,1/1000 and test=1 (read .test.m files) are for the development tests only.
   ASCII only. *)
$HistoryLength = 0;
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; T0 = AbsoluteTime[];
chk[name_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
ctrl[name_, det_] := (nCtrl++; If[TrueQ[det], nCtrlSeen++; Print["PASS  CONTROL detected: ", name], nFail++; Print["FAIL  CONTROL NOT detected: ", name]]);
section[s_] := Print["\n==== ", s];
sf[x_] := Which[x === Infinity, "Infinity", ! NumericQ[x], ToString[x], N[x] == 0, "0",
   True, Module[{y = N[x], e}, e = Floor[Log10[Abs[y]]]; ToString[Round[y/10.^e, 0.01]] <> "e" <> ToString[e]]];
endRun[] := (Print["\nSUMMARY  o4-h1check: ", nPass, " PASS, ", nFail, " FAIL, controls ", nCtrlSeen, "/", nCtrl, " detected;  ",
    N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   Print[If[nFail == 0, "ALL CHECKS PASSED", "SOME CHECKS FAILED"]]; Exit[If[nFail == 0, 0, 1]]);

(* ---------------------------------------------------------------- arguments *)
argv = Rest[$ScriptCommandLine];
okArgs = AllTrue[argv, StringMatchQ[#, ("dir" | "coll" | "pairs" | "tsamples" | "test") ~~ "=" ~~ ___] &];
arg = Association[(Rule @@ StringSplit[#, "=", 2]) & /@ Select[argv, StringContainsQ[#, "="] &]];
If[! okArgs || ! KeyExistsQ[arg, "dir"],
  Print["FAIL  usage: o4-h1check.wls dir=DIR [coll=FILE] [pairs=L:k:k2,...] [tsamples=t1,t2,...] [test=1]   (got ", argv, ")"]; nFail++; endRun[]];
dir = StringReplace[arg["dir"], "\\" -> "/"];
testQ = Lookup[arg, "test", "0"] === "1";
tConf = {1/10000, 1/1000, 1/4, 1/2, 3/4, 1, 5/4, 3/2, 2, 3, 5, 10, 20, 233/1000, 12/25, 4/5, 11/10, 5/2, 4};   (* tsamples.txt, confirmed 11 Oct 2026 *)
tReq = Sort[If[KeyExistsQ[arg, "tsamples"], ToExpression /@ StringSplit[arg["tsamples"], ","], tConf]];
pairs0 = {{"3'", 8, 10}, {"3", 10, 18}, {"4'", 10, 18}, {"5", 8, 18}, {"3'", 8, 26}, {"4", 35, 51}, {"2'", 17, 51}, {"1", 0, 26}};
pairs = If[KeyExistsQ[arg, "pairs"],
   Module[{p = StringSplit[#, ":"]}, {StringReplace[p[[1]], "p" -> "'"], ToExpression[p[[2]]], ToExpression[p[[3]]]}] & /@ StringSplit[arg["pairs"], ","], pairs0];
stateSHA = "9a6a63d45fedee4a8649edbc9b934ab58800fa0b752f8c74888448cf7c21cc36";
tagOf[lab_, lev_] := "e8thim-class-" <> StringReplace[lab, "'" -> "p"] <> "-L" <> ToString[lev];
fileOf[lab_, lev_] := dir <> "/" <> tagOf[lab, lev] <> If[testQ, ".test.m", ".m"];
Print["o4-h1check.wls   ", DateString[], "   ", $Version, "   ", $MachineName];
Print["  dir = ", dir, If[testQ, "   TEST MODE (development test: .test.m files)", ""]];
Print["  pairs (label, k, k + 2D): ", pairs, ";  requested times: ", ToString[tReq, InputForm]];
If[KeyExistsQ[arg, "pairs"] || KeyExistsQ[arg, "tsamples"] || testQ, Print["  NOTE: pairs=, tsamples= or test= given: this is a development test, not the check O4 itself"]];

(* ---------------------------------------------------------------- the comparison (one function: the checks and the controls use it) *)
exQ[x_] := SetPrecision[x, Infinity];
shDev[x_, y_, dd_] := If[NumericQ[x] && NumericQ[y], Abs[N[exQ[y] - exQ[x], 60] - N[2 Pi I dd, 60]], Infinity];
relDev[x_, y_] := If[NumericQ[x] && NumericQ[y] && x != 0, Abs[N[exQ[y] - exQ[x], 60]]/Abs[N[exQ[x], 60]], Infinity];
vecRelDev[x_, y_] := If[VectorQ[x, NumericQ] && VectorQ[y, NumericQ] && Length[x] == Length[y] && Length[x] > 0,
   Max[Abs[N[exQ[y] - exQ[x], 60]]]/Max[Abs[N[exQ[x], 60]]], Infinity];
listShDev[x_, y_, dd_] := If[ListQ[x] && ListQ[y] && Length[x] == Length[y] && Length[x] > 0, Max[MapThread[shDev[#1, #2, dd] &, {x, y}]], Infinity];
shiftId[s_String, dd_] := Module[{p = StringSplit[s, ":"]}, p[[1]] <> ":" <> ToString[ToExpression[p[[2]]] + dd]];
shiftId[s_, dd_] := s;
shiftBends[b_List, dd_] := (ReplacePart[#, 1 -> shiftId[#[[1]], dd]] &) /@ b;
shiftBends[b_, dd_] := b;
shiftEvents[ev_List, dd_] := ({#[[1]], ReplacePart[#[[2]], 2 -> shiftId[#[[2, 2]], dd]]} &) /@ ev;
shiftEvents[ev_, dd_] := ev;
shiftHist[h_List, dd_] := ({#[[1]], shiftBends[#[[2]], dd]} &) /@ h;
shiftHist[h_, dd_] := h;
tolShift = 10^-15; tolHi = 10^-30; tolLo = 10^-14;
(* pairCheck: the sub-checks of one pair, {key, text, ok}, and the deviations; ts the requested times *)
pairCheck[lo_, up_, dd_, ts_] := Module[{res = {}, add, sLo, sUp, have, dv, mx, same, nObs = 0, nBends = 0, nVerts = 0, nSmp = 0, keyOK = True, idOK = True,
    bendsOK = True},
   add[key_, txt_, ok_] := AppendTo[res, {key, txt, TrueQ[ok]}];
   add["label", "same label", up["label"] === lo["label"]];
   add["level", "levels differ by 2D", up["level"] - lo["level"] === 2 dd];
   add["a", "same branch index a, root, m and <root, v>", up["a"] === lo["a"] && up["root"] === lo["root"] && up["m"] === lo["m"] && up["rootV"] === lo["rootV"]];
   add["nb", "start lift nb + D and band nR + D", up["nb"] === lo["nb"] + dd && up["nR"] === lo["nR"] + dd];
   add["events", "events (time, type, obstacle j:n -> j:(n + D), side, in order) and the last event", ListQ[lo["events"]] && up["events"] === shiftEvents[lo["events"], dd] && up["lastEvent"] === lo["lastEvent"]];
   add["finalBends", "final bends shifted", ListQ[lo["finalBends"]] && up["finalBends"] === shiftBends[lo["finalBends"], dd]];
   add["bendHist", "bend history shifted (every entry: the same time, the bends shifted)", ListQ[lo["bendHist"]] && Length[lo["bendHist"]] > 0 && up["bendHist"] === shiftHist[lo["bendHist"], dd]];
   sLo = Association[(#["t"] -> #) & /@ lo["samples"]]; sUp = Association[(#["t"] -> #) & /@ up["samples"]];
   have = SubsetQ[Keys[sLo], ts] && SubsetQ[Keys[sUp], ts];
   add["times", "both files hold a sample at every requested time", have];
   dv = <|"obs" -> {}, "ellb" -> {}, "ef" -> {}, "verts" -> {}, "taut" -> {}, "xb" -> {}, "Lb" -> {}, "Rmax" -> {}, "q" -> {}, "E" -> {}, "delta" -> {}|>;
   same = <|"xb" -> 0, "Lb" -> 0, "Rmax" -> 0, "q" -> 0, "E" -> 0, "delta" -> 0|>;
   Do[If[KeyExistsQ[sLo, t] && KeyExistsQ[sUp, t],
     Module[{a = sLo[t], b = sUp[t], kl, ku},
      nSmp++;
      If[! (a["root"] === b["root"] && a["m"] === b["m"] && a["i"] === b["i"] && a["prec"] === b["prec"]), idOK = False];
      If[b["bends"] =!= shiftBends[a["bends"], dd], bendsOK = False]; nBends += Length[a["bends"]];
      kl = Keys[a["obs"]]; ku = Keys[b["obs"]];
      If[Sort[ku] =!= Sort[shiftId[#, dd] & /@ kl], keyOK = False];
      AppendTo[dv["obs"], If[kl === {}, Infinity, Max[shDev[a["obs"][#], Lookup[b["obs"], shiftId[#, dd], Missing[]], dd] & /@ kl]]]; nObs += Length[kl];
      AppendTo[dv["ellb"], shDev[a["ellb"], b["ellb"], dd]]; AppendTo[dv["ef"], shDev[a["ef"], b["ef"], dd]];
      AppendTo[dv["verts"], listShDev[a["verts"], b["verts"], dd]]; AppendTo[dv["taut"], listShDev[a["taut"], b["taut"], dd]]; nVerts += Length[a["verts"]];
      AppendTo[dv["xb"], vecRelDev[a["xb"], b["xb"]]];
      Do[AppendTo[dv[k], relDev[a[k], b[k]]], {k, {"Lb", "Rmax", "q", "E", "delta"}}];
      Do[If[a[k] === b[k], same[k]++], {k, Keys[same]}]]], {t, ts}];
   mx = Association[KeyValueMap[#1 -> If[#2 === {} || ! have, Infinity, Max[#2]] &, dv]];
   add["ident", "per sample: the same root, m, evolution row i and working precision", idOK && have];
   add["bends", "per sample: the bends shifted", bendsOK && have];
   add["obsKeys", "per sample: the obstacle ids shifted (j:n -> j:(n + D)), the same set", keyOK && have];
   add["obs", "per sample: every obstacle position translated by 2 pi i D (<= 1e-15)", mx["obs"] <= tolShift];
   add["ellb", "per sample: ell_b translated by 2 pi i D", mx["ellb"] <= tolShift];
   add["ef", "per sample: the far end ef translated by 2 pi i D", mx["ef"] <= tolShift];
   add["verts", "per sample: every polyline vertex translated by 2 pi i D", mx["verts"] <= tolShift];
   add["taut", "per sample: every taut-string vertex translated by 2 pi i D", mx["taut"] <= tolShift];
   add["xb", "per sample: x_b equal (<= 1e-30 relative)", mx["xb"] <= tolHi];
   add["Lb", "per sample: Lb equal (<= 1e-30 relative)", mx["Lb"] <= tolHi];
   add["Rmax", "per sample: Rmax equal (<= 1e-30 relative)", mx["Rmax"] <= tolHi];
   add["q", "per sample: q_b equal (<= 1e-14 relative)", mx["q"] <= tolLo];
   add["E", "per sample: E equal (<= 1e-14 relative)", mx["E"] <= tolLo];
   add["delta", "per sample: delta equal (<= 1e-14 relative)", mx["delta"] <= tolLo];
   <|"res" -> res, "ok" -> AllTrue[res, #[[3]] &], "failed" -> Select[res, ! #[[3]] &][[All, 1]], "dev" -> mx, "same" -> same, "nSmp" -> nSmp, "nObs" -> nObs,
     "nBends" -> nBends, "nVerts" -> nVerts|>];

(* ---------------------------------------------------------------- the files *)
section["F  the class files"];
need = DeleteDuplicates[Flatten[{{#[[1]], #[[2]]}, {#[[1]], #[[3]]}} & /@ pairs, 1]];
cls = Association[Table[p -> If[Global`pkgFileExistsQ[fileOf @@ p], Global`pkgGet[fileOf @@ p], Missing["no file"]], {p, need}]];
fileState[c_, p_] := Which[! AssociationQ[c], "missing or unreadable",
   c["label"] =!= p[[1]] || c["level"] =!= p[[2]], "wrong label or level",
   TrueQ[c["test"]] =!= testQ, If[testQ, "not a TEST file", "a TEST file"],
   ! (ListQ[c["checks"]] && Length[c["checks"]] == 4 && c["checks"][[2]] === 0 && c["checks"][[1]] > 0 && c["checks"][[3]] === c["checks"][[4]] && c["checks"][[4]] > 0), "its run did not pass all checks and controls",
   c["trackSHA256"] =!= stateSHA, "not run 1's track",
   ! ListQ[c["tSamples"]] || Sort[c["tSamples"]] =!= tReq, "tSamples is not the requested list",
   ! ListQ[c["samples"]] || (#["t"] & /@ c["samples"]) =!= c["tSamples"], "the samples are not at tSamples",
   True, "ok"];
Do[Print["  ", tagOf @@ p, ":  ", fileState[cls[p], p], If[AssociationQ[cls[p]], "   (checks " <> ToString[cls[p]["checks"]] <> ", " <> ToString[Length[cls[p]["samples"]]] <>
     " samples, " <> ToString[Length[cls[p]["events"]]] <> " events, last " <> ToString[N[cls[p]["lastEvent"], 6]] <> ", nb " <> ToString[cls[p]["nb"]] <> ", " <>
     ToString[cls[p]["machine"]] <> ", " <> ToString[cls[p]["kernel"]] <> ")", ""]], {p, need}];
chk["every class file of the pairs is present, of the right label and level, " <> If[testQ, "a TEST file", "not a TEST file"] <>
   ", from a run that passed all its checks and controls, from run 1's track, with a sample at each of the " <> ToString[Length[tReq]] <> " requested times (" <>
   ToString[Length[need]] <> " files)", AllTrue[need, fileState[cls[#], #] === "ok" &]];
If[! AllTrue[need, AssociationQ[cls[#]] &], endRun[]];
chk["the two files of every pair were made with the same library versions (library, classLib)",
  AllTrue[pairs, cls[{#[[1]], #[[2]]}]["library"] === cls[{#[[1]], #[[3]]}]["library"] && cls[{#[[1]], #[[2]]}]["classLib"] === cls[{#[[1]], #[[3]]}]["classLib"] &]];
Print["  library: ", DeleteDuplicates[#["library"] & /@ Values[cls]], ";  classLib: ", DeleteDuplicates[#["classLib"] & /@ Values[cls]]];
Print["  SHA-256:"]; shaOf = Association[Table[p -> IntegerString[Global`pkgFileHash[fileOf @@ p, "SHA256"], 16, 64], {p, need}]];
Do[Print["    ", shaOf[p], "  ", FileNameTake[fileOf @@ p]], {p, need}];
If[KeyExistsQ[arg, "coll"],
  Module[{c = Quiet[Global`pkgGet[StringReplace[arg["coll"], "\\" -> "/"]]], inv, okS, okD},
   If[! AssociationQ[c], chk["the collection's file " <> arg["coll"] <> " is readable", False],
    inv = Association[(#["class"] -> #["sha256"]) & /@ c["inventory"]];
    collOK[iv_, stt_] := AllTrue[need, Lookup[iv, Key[#], ""] === shaOf[#] && Lookup[stt, Key[#], ""] === "done" &];
    Print["  the collection (", arg["coll"], "): ", Length[inv], " classes in its inventory, states ", Counts[Values[c["states"]]]];
    chk["every class file read is the file the collection accepted: its SHA-256 equals the collection's inventory entry, and its state there is done", collOK[inv, c["states"]]];
    (* control: the same predicate with the inventory entry of the last file read altered in its last hex digit *)
    ctrl["the inventory test fails when one inventory SHA-256 is altered", ! collOK[Append[inv, Last[need] -> StringDrop[shaOf[Last[need]], -1] <>
       If[StringTake[shaOf[Last[need]], -1] === "0", "1", "0"]], c["states"]]]]],
  Print["  INFO  no coll= given: the class files are not compared with the collection's inventory"]];

(* ---------------------------------------------------------------- the pairs *)
section["H1  the level relation's hypothesis (H1) on the class files: " <> ToString[Length[pairs]] <> " pairs, " <> ToString[Length[tReq]] <> " times each"];
results = Association[Table[Module[{lo = cls[{p[[1]], p[[2]]}], up = cls[{p[[1]], p[[3]]}], dd = (p[[3]] - p[[2]])/2, r},
     If[! IntegerQ[dd] || dd <= 0, Print["FAIL  pair ", p, ": (k2 - k)/2 is not a positive integer"]; nFail++; Nothing,
      r = pairCheck[lo, up, dd, tReq];
      Print["\n  ", p[[1]], " L", p[[2]], " -> ", p[[1]], " L", p[[3]], "  (D = ", dd, "):  ", r["nSmp"], " samples, ", r["nObs"], " obstacle positions, ", r["nVerts"], " polyline vertices, ",
       r["nBends"], " sample bends compared;  ", Length[lo["events"]], " events, ", Length[lo["bendHist"]], " bend-history entries, ", Length[lo["finalBends"]], " final bends"];
      Print["    largest deviations: ell-positions (|ell' - ell - 2 pi i D|) obs ", sf[r["dev"]["obs"]], ", ell_b ", sf[r["dev"]["ellb"]], ", ef ", sf[r["dev"]["ef"]],
       ", verts ", sf[r["dev"]["verts"]], ", taut ", sf[r["dev"]["taut"]], ";  relative: x_b ", sf[r["dev"]["xb"]], ", Lb ", sf[r["dev"]["Lb"]], ", Rmax ", sf[r["dev"]["Rmax"]],
       ", q ", sf[r["dev"]["q"]], ", E ", sf[r["dev"]["E"]], ", delta ", sf[r["dev"]["delta"]]];
      Print["    INFO  bit-identical (SameQ) of ", r["nSmp"], " samples: ", Normal[r["same"]]];
      Do[chk[p[[1]] <> " L" <> ToString[p[[2]]] <> " -> L" <> ToString[p[[3]]] <> " (D = " <> ToString[dd] <> "): " <> s[[2]], s[[3]]], {s, r["res"]}];
      p -> <|"r" -> r, "D" -> dd|>]], {p, pairs}]];
totB = Total[#["r"]["nBends"] & /@ Values[results]]; totH = Total[Length[cls[{#[[1]], #[[2]]}]["bendHist"]] & /@ pairs];
chk["the comparison is not empty: " <> ToString[Total[#["r"]["nSmp"] & /@ Values[results]]] <> " sample pairs, " <> ToString[Total[#["r"]["nObs"] & /@ Values[results]]] <>
   " obstacle positions, " <> ToString[totB] <> " sample bends, " <> ToString[totH] <> " bend-history entries compared",
  totB > 0 && Total[#["r"]["nObs"] & /@ Values[results]] > 0 && Length[results] == Length[pairs]];

(* ---------------------------------------------------------------- the controls *)
section["K  controls: pairCheck on a real pair altered in memory must fail, on the targeted sub-check"];
(* the control pair: the pair whose last requested time has the most bends *)
cp = First[MaximalBy[Keys[results], Length[SelectFirst[cls[{#[[1]], #[[3]]}]["samples"], Function[s, s["t"] === Max[tReq]]]["bends"]] &]];
{cLo, cUp, cD} = {cls[{cp[[1]], cp[[2]]}], cls[{cp[[1]], cp[[3]]}], (cp[[3]] - cp[[2]])/2};
tC = Max[tReq]; sC = SelectFirst[cUp["samples"], #["t"] === tC &];
Print["  control pair ", cp, " (D = ", cD, "), altered at t = ", tC, " (", Length[sC["bends"]], " bends, ", Length[sC["verts"]], " polyline vertices)"];
modS[c_, t_, f_] := Module[{u = c}, u["samples"] = (If[#["t"] === t, f[#], #] &) /@ u["samples"]; u];
setK[s_, k_, v_] := Module[{s2 = s}, s2[k] = v; s2];
kTry[name_, up2_, target_, dd_: Automatic, lo2_: Automatic] := Module[{r = pairCheck[If[lo2 === Automatic, cLo, lo2], up2, If[dd === Automatic, cD, dd], tReq]},
   Print["    ", name, ":  pair ok = ", r["ok"], ", failed sub-checks ", r["failed"]];
   ctrl[name <> " -- fails on " <> target, ! r["ok"] && MemberQ[r["failed"], target]]];
b1 = If[sC["bends"] === {}, None, sC["bends"][[1, 1]]];
If[b1 === None, Print["  INFO  the control sample has no bends: the three bend controls use a loop-free alteration instead"];
  kTry["one obstacle moved by 1e-12", modS[cUp, tC, setK[#, "obs", Module[{k1 = First[Keys[#["obs"]]]}, Append[#["obs"], k1 -> #["obs"][k1] + 10^-12]]] &], "obs"];
  kTry["a bend added to the sample", modS[cUp, tC, setK[#, "bends", {{First[Keys[#["obs"]]], 1}}] &], "bends"],
  kTry["one obstacle (" <> b1 <> ", a bend) moved by 1e-12", modS[cUp, tC, setK[#, "obs", Append[#["obs"], b1 -> #["obs"][b1] + 10^-12]] &], "obs"];
  kTry["one bend relabelled to the next lift", modS[cUp, tC, setK[#, "bends", ReplacePart[#["bends"], {1, 1} -> shiftId[#["bends"][[1, 1]], 1]]] &], "bends"];
  kTry["one bend side flipped", modS[cUp, tC, setK[#, "bends", ReplacePart[#["bends"], {1, 2} -> -#["bends"][[1, 2]]]] &], "bends"]];
kTry["one polyline vertex moved by 1e-12", modS[cUp, tC, setK[#, "verts", ReplacePart[#["verts"], -1 -> #["verts"][[-1]] + 10^-12]] &], "verts"];
kTry["one taut-string vertex moved by 1e-12", modS[cUp, tC, setK[#, "taut", ReplacePart[#["taut"], -1 -> #["taut"][[-1]] + 10^-12]] &], "taut"];
kTry["ell_b moved by 1e-12", modS[cUp, tC, setK[#, "ellb", #["ellb"] + 10^-12] &], "ellb"];
kTry["ef moved by 1e-12", modS[cUp, tC, setK[#, "ef", #["ef"] + 10^-12] &], "ef"];
kTry["Lb times (1 + 1e-25)", modS[cUp, tC, setK[#, "Lb", #["Lb"] (1 + 10^-25)] &], "Lb"];
kTry["one coordinate of x_b times (1 + 1e-25)", modS[cUp, tC, setK[#, "xb", ReplacePart[#["xb"], 1 -> #["xb"][[1]] (1 + 10^-25)]] &], "xb"];
kTry["Rmax times (1 + 1e-25)", modS[cUp, tC, setK[#, "Rmax", #["Rmax"] (1 + 10^-25)] &], "Rmax"];
kTry["q -> -q (the other branch)", modS[cUp, tC, setK[#, "q", -#["q"]] &], "q"];
kTry["E times (1 + 1e-12)", modS[cUp, tC, setK[#, "E", #["E"] (1 + 10^-12)] &], "E"];
kTry["delta times (1 + 1e-12)", modS[cUp, tC, setK[#, "delta", #["delta"] (1 + 10^-12)] &], "delta"];
Module[{h = cUp["bendHist"], le = cUp["lastEvent"], j},
  j = If[NumericQ[le], SelectFirst[Range[Length[h]], h[[#, 1]] < le && h[[#, 2]] =!= {} &, None], None];
  If[j === None, Print["  INFO  no bend-history entry with bends before the last event: the history control removes the last entry instead"];
   kTry["the last bend-history entry removed", Append[cUp, "bendHist" -> Most[h]], "bendHist"],
   kTry["the bend-history entry at t = " <> ToString[N[h[[j, 1]], 6]] <> " (before the last event, t = " <> ToString[N[le, 6]] <> ") relabelled",
    Append[cUp, "bendHist" -> ReplacePart[h, {j, 2, 1, 1} -> shiftId[h[[j, 2, 1, 1]], 1]]], "bendHist"]]];
If[cUp["events"] =!= {}, kTry["one event dropped", Append[cUp, "events" -> Rest[cUp["events"]]], "events"],
  kTry["an event added", Append[cUp, "events" -> {{1/2, {"insert", "1:0", 1}}}], "events"]];
kTry["the sample at t = " <> ToString[If[MemberQ[tReq, 1/2], 1/2, Min[tReq]], InputForm] <> " removed", Append[cUp, "samples" -> Select[cUp["samples"], #["t"] =!= If[MemberQ[tReq, 1/2], 1/2, Min[tReq]] &]], "times"];
kTry["m + 1", Append[cUp, "m" -> cUp["m"] + 1], "a"];
kTry["nb + 1", Append[cUp, "nb" -> cUp["nb"] + 1], "nb"];
Do[kTry["pair " <> p[[1]] <> " L" <> ToString[p[[2]]] <> " -> L" <> ToString[p[[3]]] <> " compared with the wrong D (D + 1)", cls[{p[[1]], p[[3]]}], "ellb", results[p]["D"] + 1, cls[{p[[1]], p[[2]]}]],
  {p, Keys[results]}];
If[KeyExistsQ[cls, {"3'", 8}] && KeyExistsQ[cls, {"3", 10}],
  kTry["the cross-label pair 3' L8 / 3 L10 with D = 1", cls[{"3", 10}], "label", 1, cls[{"3'", 8}]],
  Print["  INFO  the cross-label control 3' L8 / 3 L10 is not made: the files are not both read (pairs=)"]];
endRun[];
