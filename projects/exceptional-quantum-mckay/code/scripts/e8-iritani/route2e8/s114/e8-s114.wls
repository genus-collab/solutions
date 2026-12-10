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
(* [pkg] location block b8169082, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] location block b8169082, line 2 of 2 was removed by the packer *)
(* e8-s114.wls [PROJ [CLASSES]] : E8 Iritani form, Part A, Route 2, stage 1, step S1.14 ("analysis + numerical R"): the agreed plan of
   13 Oct 2026 (user: "happy with all recommendations"), s114/BRIEF-S114.txt, steps S0-S5.  ASCII only.  One kernel; every input read in place,
   read only, and bound by its full SHA-256 before it is loaded.
   PROJ    = the project folder (default [PROJECT]): op's exact R (work/route2e8/s0/op/data/e8op-labels.m), Part B's E8 rays
             (work/eki/data/e8lg-rays.m), the basis and ray thimbles of the fix2 copy-back (cluster/e8-thim-fix2/e8-thim-basis), the tracked class
             thimbles (cluster/e8-thim-trk-v3/data/e8thim-trk-collected.m, per-task results cluster/e8-thim-trk-v2/.../trk).
   CLASSES = the unpack of PROJ/cluster/e8-thim-classes-back.tar.gz (sha256 cc74ed7c...) with --strip-components=1: the folder holding
             work/route2e8/thim/data/classes/ (the 17 class files) and data/e8thim-classes-inventory.txt (pinned by its SHA-256).  Default: the
             folder classes-back NEXT TO THIS SCRIPT; if the folder is absent the script prints a FAIL line saying how to unpack it, and stops.
   The library e8thimble.wl (with e8weights.wl, scripts/data/e8/*, e8thim-input.m) is loaded from this tree (Global`TCWork, Global`TCProj).
   Round 2 (fix round after the reviews verify-r1 and reattack-r1, approved by the user): F1 the S0 control runs the real hash detection on
   altered bytes (the S2 "-q^(2D)" control is now an uncounted self-test); F2 the trk task binding also compares h and d; F3 accuracy is not
   precision (INFO line, notes); F4 fine S3 controls (T'(0) of 3 and 3' exchanged; the 1-jet along M d); F5 the Pi assembly at all nine t
   against the second route (R(q) U(t))_m (bookkeeping); P1 the CLASSES default; P2 the "inputs" record by root-relative paths.
   Round 3 (fix round after the reviews verify-r2 and reattack-r2, approved by the user): M1 the output is fail-closed: data/e8-s114.m is
   written only when every check passed and every control was detected, after the last check and control, with the keys "verdict" and
   "script" (the SHA-256 of the script file that was run); any failing exit (SOME CHECKS FAILED, an S0 STOP) writes data/e8-s114.FAILED.m
   instead and never writes or overwrites e8-s114.m.  M2 all 90 trk task records (ten classes x nine t) are pinned, the trk folder holds
   exactly them and the bundle's selftest record, every record is bound to the collection (one predicate for the check and its control),
   and the accuracy record is given per t.
   h = -1/50 - i, q = e^{i pi h} (|q| = e^pi); X(t) = xi + t d, d = (2,1,1,2,1,1,1,3); columns (labels) 1, 2, 2', 3, 3', 4, 4', 5, 6; rows (rays)
   m = 0, 8, 10, 17, 18, 26, 35, 49, 51; R entry = m_beta sign<beta, v> q^(m - k0(b)), k0 = 0 for 1, 3, 3', 4', 5 and 1 for 2, 2', 4, 6.
   S0 INPUTS: the SHA-256 pins (a mismatch stops the script); op's R = Rcoef q^Rpow entry by entry; det R = -4 q^210 exactly; the 17 ray tasks at
      t = 1/1000 reproduce R's nonzero entries as mb sign(bv) q^(m - k0), (beta, bv, mb) from the ray files only.
   S1 SIGNS of the ten integrated classes: s = T_ray(m, L; 1/1000)/T_trk(L, m; 1/1000) = +-1 (1e-25); s = Sign[rootV] Sign[bv].
   S2 SIGNS of the seven translates: s = T_ray(m, L; 1/1000)/(q^(2D) T_trk(L, m - 2D; 1/1000)) (this FIXES the signs; not a test of the level
      relation, which follows from basis C2 and S1).
   S3 INTEGER SEARCH confirming R: per ray every n in {-3..3}^cluster, fac = q^(m - k0) imposed, residual |fac n.T(0)/Pi_m(0) - 1| +
      |fac n.T'(0)/Pi_m'(0) - 1|; T(0), T'(0) recomputed from the basis thimbles by the collector's rule; Pi_m(0), Pi_m'(0) = Part B's closed
      value and 1-jet along d (e8tPi0, e8tPiJet: they do not use R, checked on the loaded definitions).
   S4 PART B IDENTITY (E7 A2) at Part B's h_B: e8tPi0/z and e8tPiJet against Part B's stored Bclosed and BclosedX . Cinv d (1e-30); the sector
      rate LW^-1 J(xi) d = M Cinv d.
   S5 RAY PERIODS Pi_m(t) = sum over row m of mb s T(L, m; t) at the nine t of the tracked collection (translates by q^(2D)); at t = 1/1000 against
      the direct-ray sum; at all nine t against the second route (R(q) U(t))_m (bookkeeping: the same tracked values); t > 1/1000 printed as
      information only (no independent comparison).
   Writes work/route2e8/s114/data/e8-s114.m (no absolute paths in it: inputs by root and relative path) only if ALL CHECKS PASSED; otherwise
   work/route2e8/s114/data/e8-s114.FAILED.m (the verdict, the FAIL lines, the script record, the inputs as far as computed). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};                  (* failLabels: the labels of the FAIL lines (M1: e8-s114.FAILED.m) *)
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failLabels, ToString[l]]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> ToString[l]]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sfn[x_, n_] := StringReplace[ToString[N[x, n], InputForm], RegularExpression["`[0-9.]*"] -> ""];
sf[x_] := sfn[x, 6];
(* a deviation that is a zero with accuracy a (significance arithmetic: |x| < 10^-a) is printed as such; 13.0 compares it with a tolerance by its
   accuracy (0``25 < 10^-30 is False, 0``40 < 10^-30 is True: probe/probe2.wls), so a check of the form dev < tol passes only if a > -log10 tol *)
sfz[x_] := If[NumericQ[x] && x == 0, "0 (|.| < 10^-" <> ToString[Round[Accuracy[x], 0.1]] <> ")", sf[x]];
ifm[x_] := ToString[x, InputForm];
(* M1 (round 3): THE OUTPUT IS FAIL-CLOSED.  endRun[stage] is the only way the script ends: stage "S0" at an S0 STOP, "complete" after the last
   check and control.  It freezes the counts into the verdict, prints the SUMMARY, writes ONE file and exits at once, so no check or control
   runs after the write and the verdict recorded is final:
     - data/e8-s114.m (the results, with the keys "verdict" and "script") only when the run is complete, nFail == 0 and nCtrlSeen == nCtrl;
     - otherwise data/e8-s114.FAILED.m (the verdict "SOME CHECKS FAILED" or "STOPPED AT S0", the counts, the FAIL lines, the script record, the
       inputs as far as computed); e8-s114.m is then neither written nor overwritten (an earlier one is left as it was).
   A file is written to <file>.tmp and read back (its verdict must come back) before it is renamed onto <file>. *)
writeOut[data_, f_] := Module[{tmp = f <> ".tmp", back},
   If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir]];
   Global`pkgPut[data, tmp]; back = Quiet[Check[Global`pkgGet[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[Global`pkgFileExistsQ[f], Global`pkgDeleteFile[f]]; Global`pkgRenameFile[tmp, f]; Global`pkgFileExistsQ[f], False]];
inputsSoFar[] := If[ListQ[hashRes] && ListQ[pinSpec] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
prevInfo[f_] := Module[{d = Quiet[Check[Global`pkgGet[f], $Failed]], v, s},
   If[! AssociationQ[d], "present but not readable as an association",
    v = Lookup[d, "verdict", None]; s = Lookup[d, "script", None];
    "recorded verdict " <> If[AssociationQ[v], ToString[Lookup[v, "result", "none recorded"]] <> " (" <> ToString[Lookup[v, "nPass", "?"]] <> " passed, " <>
       ToString[Lookup[v, "nFail", "?"]] <> " failed, controls " <> ToString[Lookup[v, "nCtrlSeen", "?"]] <> " of " <> ToString[Lookup[v, "nCtrl", "?"]] <> ")", "none recorded"] <>
     ", script sha256 " <> If[AssociationQ[s], ToString[Lookup[s, "sha256", "none recorded"]], "none recorded"]]];
endRun[stage_] := Module[{pass = stage === "complete" && nFail == 0 && nCtrlSeen == nCtrl, verdict, ok},
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "S0", "STOPPED AT S0", True, "SOME CHECKS FAILED"], "nPass" -> nPass, "nFail" -> nFail,
     "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen|>;
   section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF];
    Print["  ", If[TrueQ[ok], "wrote " <> outF <> " (sha256 " <> sha[outF] <> "): verdict " <> verdict["result"] <> ", script sha256 " <> scriptSha,
      "FAIL  the output " <> outF <> " could not be written (the read-back of the .tmp file did not return its verdict)"]];
    If[Global`pkgFileExistsQ[failF], Print["  NOTE: a stale e8-s114.FAILED.m from an earlier failing run is present (", prevInfo[failF], "); this passing run does not delete it"]];
    If[TrueQ[ok], Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]],
    ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "script" -> scriptRec, "inputs" -> inputsSoFar[]|>, failF];
    Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> "): verdict " <> verdict["result"] <> ", " <> ToString[Length[failLabels]] <> " FAIL line(s)",
      "the failure record " <> failF <> " could not be written"], ";  data/e8-s114.m NOT written", If[Global`pkgFileExistsQ[outF], " (the e8-s114.m of an earlier run is left as it was)", ""]];
    Print["SOME CHECKS FAILED"]; Exit[1]]];
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
labTag[l_] := StringReplace[l, "'" -> "p"];

args = Rest[$ScriptCommandLine];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
scriptDir = slashes[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]]];     (* this script's folder (tc-launch passes the real path first) *)
classTarRel = "cluster/e8-thim-classes-back.tar.gz"; classTarSha = "cc74ed7cc4167e908f943069d2aaba06c911a05cfc74cf419b00c9f251c216c4";
projRoot = slashes[If[Length[args] >= 1, args[[1]], Global`pkgVProj]];
classRoot = slashes[If[Length[args] >= 2, args[[2]], scriptDir <> "/classes-back"]];
rootDir = <|"TCWork" -> Global`TCWork, "TCProj" -> Global`TCProj, "PROJ" -> projRoot, "CLASSES" -> classRoot|>;
basisRoot = projRoot <> "/cluster/e8-thim-fix2/e8-thim-basis";
rayDir = basisRoot <> "/work/route2e8/thim/data/rays";
trkDir = projRoot <> "/cluster/e8-thim-trk-v2/work/route2e8/thim/data/trk";
classDir = classRoot <> "/work/route2e8/thim/data/classes";
invFile = classRoot <> "/data/e8thim-classes-inventory.txt";
outDir = Global`TCWork <> "/route2e8/s114/data";
outF = outDir <> "/e8-s114.m"; failF = outDir <> "/e8-s114.FAILED.m";
(* M1: the script that is run.  tc-launch.wls evaluates a temporary copy (Get of a file in $TemporaryDirectory) with $ScriptCommandLine rebound
   to {the original script path, args...} (tc-launch.wls:24-28), so the SHA-256 recorded is that of First[$ScriptCommandLine], the original file;
   its path is recorded relative to TCProj (the parent of the work/ folder), e.g. work/route2e8/s114/e8-s114.wls. *)
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
Print["e8-s114.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ", the original file; the kernel evaluates ",
  If[StringQ[$InputFileName] && $InputFileName =!= "", "the temporary copy $InputFileName = " <> slashes[$InputFileName], "it directly"], ")"];
Print["  PROJ = ", projRoot, ";  CLASSES = ", classRoot, If[Length[args] >= 2, " (argument)", " (default: next to this script)"], ";  work tree (library) = ", Global`TCWork];
If[Global`pkgFileExistsQ[outF], Print["  an e8-s114.m from an earlier run is present: ", prevInfo[outF], ";  this run replaces it only if every check passes and every control is detected"]];
If[Global`pkgFileExistsQ[failF], Print["  an e8-s114.FAILED.m from an earlier run is present: ", prevInfo[failF], ";  a failing run replaces it, a passing run leaves it"]];

(* ====================================================================== S0 ====================================================================== *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script)"];
(* P1: the class files are an argument; the default folder sits next to this script.  If the folder is absent, say how to make it and stop. *)
If[! Global`pkgDirectoryQ[classRoot],
  chk["S0: the CLASSES folder " <> classRoot <> " exists (the class files and their inventory, unpacked from PROJ/" <> classTarRel <> ")", False];
  Print["  CLASSES is missing.  Unpack the 17 class files and the inventory there (Git Bash; tar needs --force-local for a path with a drive letter):"];
  Print["    sha256sum \"", projRoot, "/", classTarRel, "\"      # must print ", classTarSha];
  Print["    mkdir -p \"", classRoot, "\" && tar --force-local -xzf \"", projRoot, "/", classTarRel, "\" --strip-components=1 -C \"", classRoot,
   "\" e8-thim-classes/data/e8thim-classes-inventory.txt e8-thim-classes/work/route2e8/thim/data/classes"];
  Print["  or pass a folder holding work/route2e8/thim/data/classes/ and data/e8thim-classes-inventory.txt as the second argument:  e8-s114.wls PROJ CLASSES"];
  Print["  S0: STOP -- the class files are not there; nothing else is evaluated."];
  endRun["S0"]];
(* every input as {name, root, path relative to the root, pinned SHA-256}; the roots are rootDir above (P2: the output records root + relative path) *)
pinSpec = Join[{
    {"library e8thimble.wl", "TCWork", "route2e8/thim/e8thimble.wl", "a15ae28a072b93597bfce90bd8da7756f52777816962968720d966d8a6216d55"},
    {"e8weights.wl", "TCWork", "route2e8/coef/e8weights.wl", "516185a129a604e93259d0ad013dd7aabe3b5d9c60c08103bd42765d3b817fe1"},
    {"e8-group-data.m", "TCProj", "scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
    {"e8-orbits.m", "TCProj", "scripts/data/e8/e8-orbits.m", "f4eb6bb437bf7f28cd70171114f41edec105ac816b8ce8806771614e9588a285"},
    {"e8thim-input.m (Rcoef/Rpow, k0, iotaB)", "TCWork", "route2e8/thim/data/e8thim-input.m", "5d9ce9b91850d14a6134837147fee9e13c53e4d5c1ece53e3f23042061e52722"},
    {"op's exact R e8op-labels.m", "PROJ", "work/route2e8/s0/op/data/e8op-labels.m", "d06c07e4a814b2ffa228ff8a0917367785496e7bdd74078742e00154ec4fa4c6"},
    {"Part B e8lg-rays.m", "PROJ", "work/eki/data/e8lg-rays.m", "d7732b22b7a4d00181f129343b93798c59274ef15c965c15c4d3ecc7520238e8"},
    {"basis collection (fix2)", "PROJ", "cluster/e8-thim-fix2/e8-thim-basis/data/e8thim-basis-collected.m", "863e4808b8b874e2862f2b5807d55d9a780d96223918a8f0eb7a92c078fde220"},
    {"trk collection (v3)", "PROJ", "cluster/e8-thim-trk-v3/data/e8thim-trk-collected.m", "f47d04e58de4884789f965109e636a9bab569ccd6a8968d3026cb43672e5af0c"},
    {"class inventory", "CLASSES", "data/e8thim-classes-inventory.txt", "0174449cdff5f8ecebf84b204c39a36e24870341e5c4f1f47114970720ce0d43"}},
   Map[{"ray file " <> #[[1]], "PROJ", "cluster/e8-thim-fix2/e8-thim-basis/work/route2e8/thim/data/rays/" <> #[[1]], #[[2]]} &, {
    {"e8thim-ray-m0-1-p1_1000-task85.m", "1649a5cc85a5f4eff21b295e24b7b0e49681942ee86b61bb4b1e61d56fd77aa3"},
    {"e8thim-ray-m8-3p-p1_1000-task86.m", "41a44f3a3853dfd38e093c59eb7d17aab44663faf038e038801edb0083c5c55a"},
    {"e8thim-ray-m8-5-p1_1000-task87.m", "a4cee094bfec6674c9d7524e9287bc1c88be71776e40ce5664262e99e51111cb"},
    {"e8thim-ray-m10-3-p1_1000-task88.m", "6646d7cb10611ad9de8c280ee3ab748e38caa01e858263a80f8d22e70ee905bd"},
    {"e8thim-ray-m10-3p-p1_1000-task89.m", "48812bc095b45ee40e9cea6ae1656917b6f18c1983c6cd19e630b0f2d9ea23c9"},
    {"e8thim-ray-m10-4p-p1_1000-task90.m", "635ce1621a9a7c069b29d5a8c27d19227315099207a8d45a3c5ab93caa47fa83"},
    {"e8thim-ray-m17-2p-p1_1000-task91.m", "2052d63f9f54e6ceb6895280e3d5e12e066c99bd7b88630215794f5bc5f2a1eb"},
    {"e8thim-ray-m18-3-p1_1000-task92.m", "01e938ee59449bad30afc398917207b1bebc68b23a3071cd26773568caaaad40"},
    {"e8thim-ray-m18-5-p1_1000-task93.m", "658accb40672545ad0ef727229b0b08c501ea07e0327afcbef7a75699d5499fd"},
    {"e8thim-ray-m18-4p-p1_1000-task94.m", "f916cc077cd0c974323b09edece5f50ecb67790f6950cae4e5273186182e68a1"},
    {"e8thim-ray-m26-3p-p1_1000-task95.m", "95f10d4a4e7454ef729be455ef8b484164c7dfb385ac1495027c2dcb459d0037"},
    {"e8thim-ray-m26-1-p1_1000-task96.m", "12b32941f7ed8d4795b3680c0694d93b541a5d6285b75ba8eea0a0253b944878"},
    {"e8thim-ray-m35-4-p1_1000-task97.m", "c617090ffe69f4bb73f84e947f158594ae5233df1ae476831bd6b5ec9ab55071"},
    {"e8thim-ray-m35-6-p1_1000-task98.m", "fe6bf34b430d4b190ce67d27d0115c4fb45418c54df268344fd03280667b5935"},
    {"e8thim-ray-m49-2-p1_1000-task99.m", "78660a44f80333493263e433f7238950c7173e14b3a59faefaf9d15ccbc8b3e2"},
    {"e8thim-ray-m51-4-p1_1000-task100.m", "6afe26dc87e6b9cd2575993e9dfb95a6a3b83567833ad6883b0ab133dafcfe07"},
    {"e8thim-ray-m51-2p-p1_1000-task101.m", "6bea89a8f054d7f6ac8d454bd67253afa113a76d83d3c025eb2db9c6c60a1988"}}],
   Map[{"trk task " <> #[[1]], "PROJ", "cluster/e8-thim-trk-v2/work/route2e8/thim/data/trk/" <> #[[1]], #[[2]]} &, {
    {"e8thim-trk-1-L0-p1_1000.m", "f9a89ee8910b7a1ad109e4d229b719a01b26a9f096049a1c4d60252da1b70706"},
    {"e8thim-trk-3p-L8-p1_1000.m", "246d78c91d8ecf305818b2af6ee74ed3df4f2a221f9d440e8c959d389d1a1998"},
    {"e8thim-trk-5-L8-p1_1000.m", "1c0abcfa1a86469cb867d78c1ba9ca51024bef81954d59864ee6dba02e2a900b"},
    {"e8thim-trk-3-L10-p1_1000.m", "995cf16f78743b85d2289f52028fde0e3a729ca1600651280f6aa9f2c6afc66f"},
    {"e8thim-trk-4p-L10-p1_1000.m", "1ab5b7ad84b425c2c4512e6ef986d78fa25c3020904020c400fda1cc08c17ede"},
    {"e8thim-trk-2p-L17-p1_1000.m", "5d76bddfe5d4ff5cb0eda0a15f1a85ec6beb5c6b58cc74653d532e20d92a0714"},
    {"e8thim-trk-1-L26-p1_1000.m", "9bc68f3cc691496913118fd8812f035a833fcdab9f06f33c942eb2993c5a42de"},
    {"e8thim-trk-4-L35-p1_1000.m", "1142d6578225d6fbb11400c99f43fe0ed6eab6232abc8a41840d2e2acfe50115"},
    {"e8thim-trk-6-L35-p1_1000.m", "09c911dcf4e18e2d6767164b9e0a7c8c71fd84d0fd1858e54fff53c664647386"},
    {"e8thim-trk-2-L49-p1_1000.m", "af7a237e5a9c070712ca6624892189e0519828066abe1a1128590dccdbda9fd3"}}],
   Map[{"class file " <> #[[1]], "CLASSES", "work/route2e8/thim/data/classes/" <> #[[1]], #[[2]]} &, {
    {"e8thim-class-1-L0.m", "9f2d14766c703006d439d2c5ff76d2b10e5720e997fda94eb04934ad3d369604"},
    {"e8thim-class-1-L26.m", "42eaff4c4165eaa67ead6f89a7021531a6d3facc0716c6baf45eb9d8a7265576"},
    {"e8thim-class-2-L49.m", "983e60573933f91d854cd5b4c05003366a970d67f006341211616c5676a68fd9"},
    {"e8thim-class-2p-L17.m", "2dcabd4aa4f275c9c95c3af977daa2ac823b37f398d7491a0c9c48e4e0401e2b"},
    {"e8thim-class-2p-L51.m", "d3185280001adafc85c207ea66f881c87cd618683b01f2619e5b874cc25ba484"},
    {"e8thim-class-3-L10.m", "af93d40a61dda9d0bec26a4fb9877c7b154b80aa66a4b36003bfbb70d5a8084d"},
    {"e8thim-class-3-L18.m", "3e50ae8351193f4ac37cb00ebdae8d06b25ef8d7ea737797e7ce6040c3d3db52"},
    {"e8thim-class-3p-L10.m", "22ec76ff1d17b3c8d910e2087fdcf603345323cfcc344393445dfafe2b08fcfb"},
    {"e8thim-class-3p-L26.m", "6a303a80d2a1636010b5ae112f939fb310a56aaca0b20f568dfe27b8e4c8323b"},
    {"e8thim-class-3p-L8.m", "17108aca61364f542100f63e5932b867c19aa601f54ff5eed77950c1d09db1fa"},
    {"e8thim-class-4-L35.m", "acd31ba801638339c6a8d29601266e22192726384240c620e39de19159f6e0b7"},
    {"e8thim-class-4-L51.m", "8241cf88488af9b63ddb907c194b13e628098f6df64fc966f15ca7030352bae2"},
    {"e8thim-class-4p-L10.m", "7c0240b6369543b71281a7ae5a8b8964460d71c9b1934d73820e2d27afda7819"},
    {"e8thim-class-4p-L18.m", "1345d8aea8425e534348d173254050ebfc05e62334d82538b2037f69a7111920"},
    {"e8thim-class-5-L18.m", "82fb8d26e044050ca40bd4658710e40dd00454566e0a3848a4ea1db99f592808"},
    {"e8thim-class-5-L8.m", "7a60e46c775bfaa46cc935008dbf0a5d60e8eb5fa5f2c3031c76be4e51859304"},
    {"e8thim-class-6-L35.m", "ce71a4ec5cdc5d2804eb170fffd5006917232d0e2da3334a760bdbf6f982b398"}}],
   (* M2 (round 3): the 80 trk task records at t > 1/1000 (the ten classes x the eight t > 1/1000), each pinned; the ten at 1/1000 are pinned above *)
   Map[{"trk task " <> #[[1]], "PROJ", "cluster/e8-thim-trk-v2/work/route2e8/thim/data/trk/" <> #[[1]], #[[2]]} &, {
    {"e8thim-trk-1-L0-p233_1000.m", "4fd9f8964f186041a9c9d3a5526d9e66bdee18f1df6b14bc4121067cafc70b73"},
    {"e8thim-trk-1-L0-p12_25.m", "7413ef492719d97a7c4abea43c4faae29cef3104454de8d81d75e3dd871df758"},
    {"e8thim-trk-1-L0-p4_5.m", "4647c4df65a677ba2809276bd02e5d08fed93c5b1846c39a3e169d2494994c20"},
    {"e8thim-trk-1-L0-p11_10.m", "1b80a5c5c76de8d080fa6f513a6c0054599c98f15981c0f4f6d62feedc6ffa96"},
    {"e8thim-trk-1-L0-p3_2.m", "b68b43e9c5118b78089f2ce6c916300a3e2a7e600bf9b5995a6723bd549d7fff"},
    {"e8thim-trk-1-L0-p5_2.m", "62ad1106e4d177af958b6ff7d3844d7b178539776447594a4f09e00cfade759f"},
    {"e8thim-trk-1-L0-p3_1.m", "a0adffd684dea4686fb9440601ac6cf9db888d93a206cd240816370b56a45cd1"},
    {"e8thim-trk-1-L0-p4_1.m", "91d86de2f4a468956540855fb5aba478065a39682a1812521198e11e13b9c2c9"},
    {"e8thim-trk-3p-L8-p233_1000.m", "1084d4a14c5988b8d5eded0dfcab3e1d993aef75866a078870b7d0ae82818eff"},
    {"e8thim-trk-3p-L8-p12_25.m", "0f03c4ebfce3c8742ad648d3f747c6a10f6b72828712ef47a9d717a5763310a2"},
    {"e8thim-trk-3p-L8-p4_5.m", "a1821c266c25144d0ba8a21a6a860b6e8c02a1745c273a5ac3e56df636ba1bce"},
    {"e8thim-trk-3p-L8-p11_10.m", "4429dd3541b69077b9c38499c2fc653ad1bc4ca93e8f42a64af2cee8359b7c7c"},
    {"e8thim-trk-3p-L8-p3_2.m", "16224709e9d3a0735a8b977f4f9d2352c6b2e4fdd2152bef1da6d1251ef3e917"},
    {"e8thim-trk-3p-L8-p5_2.m", "aedcfa1946db50c424fd2b1056f99c046913ccd9828045b90eb7669e94782c8b"},
    {"e8thim-trk-3p-L8-p3_1.m", "ec9e7885ffdb18d07a6a0f3180a660241c7f05762a9b6e5e04dbda1edd2065e6"},
    {"e8thim-trk-3p-L8-p4_1.m", "5f07aa49de133b4db1900d6f1ad43417a0fb3d90888dce2d19c43e72b9ba6b31"},
    {"e8thim-trk-5-L8-p233_1000.m", "28c0188e79cbe58843bec705a03bdf4872e5cb568d20a79097e78c194cf02fa6"},
    {"e8thim-trk-5-L8-p12_25.m", "db2057d9546ad1e7ea2b49d563cadc3099da8f2e5a6aca87daeb1f5e18b9508d"},
    {"e8thim-trk-5-L8-p4_5.m", "4afad9de40bac3de2219b7a0ee16b87f70f851d68801581421b968b54cf16730"},
    {"e8thim-trk-5-L8-p11_10.m", "2bacf1a2b19cb277d3945d577067b8b611e35c9bf0321edd28c9cf7c71b19f30"},
    {"e8thim-trk-5-L8-p3_2.m", "f3b2fbe3ad41d208d972d2cdab9d48c90ab0ba60d24be09c1c9a09376f43079a"},
    {"e8thim-trk-5-L8-p5_2.m", "3cb24486f5460e5e5f54d034b87f6fae8e2177dc96d6d1067cc8a6b8c95c89c0"},
    {"e8thim-trk-5-L8-p3_1.m", "e1ac19f359a7f473eb2a03cc925b3176aa5352d182bcf8c93a7110b797dd25b7"},
    {"e8thim-trk-5-L8-p4_1.m", "5eecb5c4ea5dd0f2eb7c0322f77c0c23b27241b789ea620570dca8e009194135"},
    {"e8thim-trk-3-L10-p233_1000.m", "856161be996004455fbea7670a10a141e99ce7cb5d69c9580b166dde9589ade6"},
    {"e8thim-trk-3-L10-p12_25.m", "221dc2634995be5c861bfb3aa37e9e91c344255268a3fb87942564ce01f7522d"},
    {"e8thim-trk-3-L10-p4_5.m", "486c3e84b5284e16858e675ca93b88ebf898ce3084dfcb63484acf17d2135cc0"},
    {"e8thim-trk-3-L10-p11_10.m", "e90be9b317693ced24fa78d9d84c816b9a289a9c4af2eeb271f4616fa6e06376"},
    {"e8thim-trk-3-L10-p3_2.m", "ea15c71f39529d2b0de8d5ed9569035706c55b72b6a7f6387055e3b20a9ef466"},
    {"e8thim-trk-3-L10-p5_2.m", "d19827c85b100d650c6e5523a71c3920de1bac986c80e4f37d4cbddf8abc89eb"},
    {"e8thim-trk-3-L10-p3_1.m", "c45075ef7c1905a549dd77b046c4058fef8c7bed8bd3585f4f61fdf9227fc13c"},
    {"e8thim-trk-3-L10-p4_1.m", "109f53f770755833afcb1c7b69acdb4547e4d6117f02ba4faca4cce7475b8d66"},
    {"e8thim-trk-4p-L10-p233_1000.m", "da0faca1a4aae968503658bc714bc05728598f173dd6bca967469ec4528cc04a"},
    {"e8thim-trk-4p-L10-p12_25.m", "76760d0c6ed28c54104b0bc4bd5a678357e6acb946264402b09177101f7040d5"},
    {"e8thim-trk-4p-L10-p4_5.m", "327462f1321707809fd4d08ab77bfd91e2b723092a0116ff577b8bc5cae0a96f"},
    {"e8thim-trk-4p-L10-p11_10.m", "a49248e9e7a3368bf223c2129fc971361d25614d14b4b369b5c94f94000c5c93"},
    {"e8thim-trk-4p-L10-p3_2.m", "2ec360ddf135f4992e3ab01238730193dc593f6553027ead845b6a0f0f92c6e3"},
    {"e8thim-trk-4p-L10-p5_2.m", "99f03ab46f803dd5aaa108102943907626cbacf60f9f6219d8f914bf736e1a0c"},
    {"e8thim-trk-4p-L10-p3_1.m", "ee219f34320deefe094c16de9d36ae8c74c9c8a6d19b9007dd149ee01392e7b4"},
    {"e8thim-trk-4p-L10-p4_1.m", "b54ee8443b30a963fb6e327a201c26e4f274e66e9ef328770e0f3f8d06eb5384"},
    {"e8thim-trk-2p-L17-p233_1000.m", "e50edf19c695013aaef24ddcbad3e30f500b65ad8a4c878668379d45fd0857ed"},
    {"e8thim-trk-2p-L17-p12_25.m", "03df7c32ebb58aab79a6493c4e2e2b1d4e9afb9d87ec24f8223c650fc375b167"},
    {"e8thim-trk-2p-L17-p4_5.m", "6d6b6a3d8e544dd27a330034a36eeea51403a2bb780bde35ae3afd8e0bf29839"},
    {"e8thim-trk-2p-L17-p11_10.m", "6dc20f2351500c84161c3eb1af55430aebc42b15fa0b565ee8f7e9faf8ede5fb"},
    {"e8thim-trk-2p-L17-p3_2.m", "8f94b8ac2471f674ea290e14cad57e1db091d253d9abcbc3ecfc4602de67ec74"},
    {"e8thim-trk-2p-L17-p5_2.m", "69e418e9555a5fd57b1200b6c9096aa5527ff2ffbd845205803955033e532e0e"},
    {"e8thim-trk-2p-L17-p3_1.m", "0484ca5e975e9be88eb2ce87f7b5544cf841c39332f69aee7b22d0bfa6e7850d"},
    {"e8thim-trk-2p-L17-p4_1.m", "77586a028fe283a29a7b78508fff81cd4888d679f065dd61f1da40c8decb6ee7"},
    {"e8thim-trk-1-L26-p233_1000.m", "e672ffc943ba56d223e362e624921fd1e3a1999aaac2b75df66b8e08b786130e"},
    {"e8thim-trk-1-L26-p12_25.m", "342fd4ea51335682af42b9f40d5255225b5ef3345d0ad1f5b811143e630096f3"},
    {"e8thim-trk-1-L26-p4_5.m", "c709f814a89952e141f98883a5331c3c1c8c6ff8d87fdb1d445e62f8fd2d802c"},
    {"e8thim-trk-1-L26-p11_10.m", "df5dc90ef176c37a0ecc9e9f97de4f4c771eddc6551aea09f90850f5a80f90c3"},
    {"e8thim-trk-1-L26-p3_2.m", "73b5a1e15369d4a40d410835c76f3c08be6e317be73e71724b16d411103b957d"},
    {"e8thim-trk-1-L26-p5_2.m", "60e8854c60e3f1278de6da320006f9d4b9e37a9ea8e304408d82e02e8583e316"},
    {"e8thim-trk-1-L26-p3_1.m", "44bd4215b0ab22fcb7b7f0ba576fab4ac9f561e88cae488c5d0da423daefd91e"},
    {"e8thim-trk-1-L26-p4_1.m", "fd292bb2034a7d62cb42e3d180955165c17d6c4fd7c8e2ff08322a5888b8053e"},
    {"e8thim-trk-4-L35-p233_1000.m", "3775390e6a7cc28e0d4a41f58d2fdf68e165ac91b049fe032095ec60fb05ccaf"},
    {"e8thim-trk-4-L35-p12_25.m", "3e553f574f48dd0f5c35693f93056b951821d9478ced8031e3ca3c0fe4f6bd01"},
    {"e8thim-trk-4-L35-p4_5.m", "e5aee5cc3d6c3b14b98778508b6ceab5fff7b5b9f695c7c6851668fde9f3b161"},
    {"e8thim-trk-4-L35-p11_10.m", "d9062e465659cf4869b5d2b56e69165f8fcd5ea9b12c2453e52afb793715d4b6"},
    {"e8thim-trk-4-L35-p3_2.m", "ffad6c7be440b7f94eb131149e0536592566c60b1efab2c70a2c431e0d11c088"},
    {"e8thim-trk-4-L35-p5_2.m", "a43d894321c7348f2cf11384360943c93a71670473b1f20c3b2e75f1de2e5225"},
    {"e8thim-trk-4-L35-p3_1.m", "e4118249992c17d4abea6d8f8a0b07c9651d7b16163244cdd00623d929d336b1"},
    {"e8thim-trk-4-L35-p4_1.m", "b86388e221aa7e498710d6722111ba880cf1091032abbd0ce5daf00c277cfd9d"},
    {"e8thim-trk-6-L35-p233_1000.m", "aa50ff0ebb03b07877a83e48c25e9bcd779961c38cec36fd37164d4f9d7b4c38"},
    {"e8thim-trk-6-L35-p12_25.m", "6ca7f0a097a1983c7b187e02b1e220a361a730700aa8d0590a8df9f7430b1264"},
    {"e8thim-trk-6-L35-p4_5.m", "8315d87ea4851edaa551d5e06d0f88d9e8dd8b4ae631410cbca2b5684c981813"},
    {"e8thim-trk-6-L35-p11_10.m", "0ec50b6c9144153b2ffd0e0a302519116b4277eb3d082e1e651f78936248bad5"},
    {"e8thim-trk-6-L35-p3_2.m", "9a8004841fc8c09ab0714d7481b2c4986c50b3d67930bfc6b5552f2de419ad89"},
    {"e8thim-trk-6-L35-p5_2.m", "1a458f0afd57f366eec0a9138ed2d54b41753e379bf71950606d7092ce77ffe8"},
    {"e8thim-trk-6-L35-p3_1.m", "ea7d42f478a7446ed11a5c462100b51dae3fdc96cb1316b70d05f122cdb9d9e8"},
    {"e8thim-trk-6-L35-p4_1.m", "3bd5675899fa15f108ab0973cf88032cbda2781e316f210ffec98260f440f7fc"},
    {"e8thim-trk-2-L49-p233_1000.m", "436540c7a97a0d84ce5637c748f24f6cb6384760c5aa09a676acc2b0066598b6"},
    {"e8thim-trk-2-L49-p12_25.m", "24595e76bc29fda530dfda7634b998ea18b8ea3d6c09ac16db2f02e2bb1be46e"},
    {"e8thim-trk-2-L49-p4_5.m", "046c30182b9cae049177a1eeb4f994da84cfe536cf9df8e3e10af35c5a28471c"},
    {"e8thim-trk-2-L49-p11_10.m", "a7c1c0580f682df6c6d5164c82b728e8c5e12787d1b3710879670178691bb35e"},
    {"e8thim-trk-2-L49-p3_2.m", "0eb09af332b2b09b4814b61fa01eaa63e2f3b76ce79e1cfe14883d1dc507367d"},
    {"e8thim-trk-2-L49-p5_2.m", "66e31d707b66f3b1899c800d225c8e096ac535bf64483452196e8591fd4f5b43"},
    {"e8thim-trk-2-L49-p3_1.m", "23b135686b84d4cb07c258daa28bab936a5b8b5e727fff88339b3b5da7dfead3"},
    {"e8thim-trk-2-L49-p4_1.m", "80a1c3f003edc3cd75cfc3ae76a4d46042a4a9354e8efbdce783a7020b005f51"}}]];
pins = Map[{#[[1]], rootDir[#[[2]]] <> "/" <> #[[3]], #[[4]]} &, pinSpec];             (* {name, absolute path, pinned SHA-256} *)
hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];                                   (* {name, path, pin, found} *)
Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
(* THE DETECTION: the names of the inputs whose found SHA-256 differs from its pin (found = a list parallel to pins) *)
hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
badHash = hashFlags[hashRes[[All, 4]]];
chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256 (computed here with FileHash[f, \"SHA256\"])",
  Length[hashRes] == Length[pins] && badHash === {}];
(* F1 control: the same detection on altered CONTENT.  The bytes of op's e8op-labels.m are read, one byte (the middle one) is changed by xor 1,
   and the SHA-256 of the altered bytes replaces that file's found hash; the detection must flag exactly that file.  The SHA-256 of the
   unaltered bytes must equal FileHash's (so the byte route is the same hash), and the altered hash must differ from it. *)
Module[{j = 6, ba, lst, k, hOrig, hAlt, flagged},
  ba = Global`pkgReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  Print["  control input: ", pins[[j, 1]], ", ", Length[lst], " bytes; byte ", k, " changed ", lst[[k]], " -> ", BitXor[lst[[k]], 1], ";  SHA-256 of the unaltered bytes ", hOrig,
   " (= FileHash: ", hOrig === hashRes[[j, 4]], ");  of the altered bytes ", hAlt, ";  the detection flags: ", flagged];
  ctrl["S0: the detection (the comparison of found and pinned SHA-256 used by the check above) run on altered content -- the SHA-256 of op's e8op-labels.m with ONE byte changed, computed from its bytes (the unaltered bytes reproduce FileHash) -- flags exactly that file",
   StringQ[hOrig] && hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {pins[[j, 1]]}]];
rayFound = FileNameTake /@ Global`pkgFileNames["e8thim-ray-*-p1_1000-task*.m", rayDir];
chk["S0: the fix2 rays folder holds exactly the 17 pinned ray tasks at t = 1/1000 (no other p1_1000 ray file)",
  Sort[rayFound] === Sort[FileNameTake /@ Select[pins, StringStartsQ[#[[1]], "ray file"] &][[All, 2]]]];
(* M2 (round 3): the trk folder holds exactly the 90 pinned task records and ONE other file, e8thim-trk-5-L0-p1_10000.m: task 0 of the trk
   bundle's tasks.tsv (line 3), the SELFTEST (label 5, level 0, t = 1/10000 on the synthetic radial class e8thim-class-5-L0-synth.m; README.txt:48,
   compared with the straight basis thimble by the collection's C2).  It is not read here. *)
trkSelftest = "e8thim-trk-5-L0-p1_10000.m";
trkPinned = FileNameTake /@ Select[pins, StringStartsQ[#[[1]], "trk task "] &][[All, 2]];
trkFound = FileNameTake /@ Global`pkgFileNames["e8thim-trk-*.m", trkDir];
Print["  trk folder: ", Length[trkFound], " files e8thim-trk-*.m;  pinned task records ", Length[trkPinned], ";  not pinned: ", Complement[trkFound, trkPinned],
  ";  pinned but absent: ", Complement[trkPinned, trkFound]];
chk["S0: the trk folder holds exactly the 90 pinned task records (ten classes x nine t) and the bundle's selftest record " <> trkSelftest <>
   " (task 0 of its tasks.tsv: label 5, level 0, t = 1/10000 on the synthetic radial class; not read here): no other e8thim-trk-*.m file, none missing",
  Length[trkPinned] == 90 && DuplicateFreeQ[trkPinned] && ! MemberQ[trkPinned, trkSelftest] && Sort[trkFound] === Sort[Append[trkPinned, trkSelftest]]];
If[badHash =!= {}, Print["  S0: STOP -- a pinned input is missing or changed; nothing else is evaluated."]; endRun["S0"]];

Global`pkgGet[Global`TCWork <> "/route2e8/thim/e8thimble.wl"];
Do[chk[c[[1]], c[[2]]], {c, e8tLoadChecks}];
op = Global`pkgGet[pins[[6, 2]]]; pB = Global`pkgGet[pins[[7, 2]]]; bc = Global`pkgGet[pins[[8, 2]]]; tc = Global`pkgGet[pins[[9, 2]]];
hV = -1/50 - I; qN = N[Exp[I Pi hV], 120];
chosen = e8tIn["chosen"]; k0 = e8tIn["k0"];
rowOf = AssociationThread[chosen, Range[9]]; colOf = AssociationThread[e8tIrr, Range[9]];
Print["  h = ", hV, ";  q = e^{i pi h} = ", sf[qN], " (|q| = ", sf[Abs[qN]], " = e^pi);  d = ", e8tDD, ";  library ", e8tVersion];

(* op's R against Rcoef/Rpow; det R *)
Rop = op["R"] /. s_Symbol /; SymbolName[s] === "qQ" :> qX;
Rin = Table[e8tIn["Rcoef"][[i, j]] qX^e8tIn["Rpow"][[i, j]], {i, 9}, {j, 9}];
Print["  R(q) (rows m = ", chosen, ", columns ", e8tIrr, "):"];
Do[Print["    m = ", chosen[[i]], ": ", ifm[Rin[[i]] /. qX -> q]], {i, 9}];
chk["S0 (bookkeeping): op's columns and rows equal the library's labels and e8thim-input.m's rows {0, 8, 10, 17, 18, 26, 35, 49, 51}; k0 = 0 for 1, 3, 3', 4', 5 and 1 for 2, 2', 4, 6, as op's clusterOf (+2 / -2)",
  op["columns"] === e8tIrr && e8tIn["irr"] === e8tIrr && op["chosen"] === chosen && chosen === {0, 8, 10, 17, 18, 26, 35, 49, 51} &&
   k0 === <|"1" -> 0, "2" -> 1, "2'" -> 1, "3" -> 0, "3'" -> 0, "4" -> 1, "4'" -> 0, "5" -> 0, "6" -> 1|> &&
   AllTrue[op["clusterOf"], (#[[2]] == 2 && k0[#[[1]]] == 0) || (#[[2]] == -2 && k0[#[[1]]] == 1) &] && Length[op["clusterOf"]] == 9];
chk["S0: op's exact R(q) from e8op-labels.m equals Rcoef q^Rpow of e8thim-input.m entry by entry (81 entries, exact in q)",
  Dimensions[Rop] === {9, 9} && AllTrue[Flatten[Expand[Rop - Rin]], # === 0 &]];
detIn = Expand[Det[Rin]]; detOp = Expand[op["detR"] /. s_Symbol /; SymbolName[s] === "qQ" :> qX];
Print["  det R = ", ifm[detIn /. qX -> q], " (Det of Rcoef q^Rpow, expanded);  op's stored detR = ", ifm[detOp /. qX -> q]];
chk["S0: det R = -4 q^210 exactly (a polynomial identity in q), and op's stored detR is the same polynomial", detIn === -4 qX^210 && detOp === -4 qX^210];
ctrl["S0: with the m = 0 entry 2 replaced by 1 the determinant is not -4 q^210", Expand[Det[ReplacePart[Rin, {1, 1} -> 1]]] =!= -4 qX^210];

(* the 17 ray tasks at 1/1000: (beta, bv, mb) from the ray files only *)
rayFiles = Select[pins, StringStartsQ[#[[1]], "ray file"] &][[All, 2]];
rays1 = Table[Module[{r = Global`pkgGet[f]}, Join[r, <|"file" -> FileNameTake[f],
      "task" -> ToExpression[First[StringCases[FileNameTake[f], "task" ~~ n : DigitCharacter .. ~~ ".m" :> n]]]|>]], {f, rayFiles}];
nzPos = Position[e8tIn["Rcoef"], x_Integer /; x != 0, {2}];
nzPairs = {chosen[[#[[1]]]], e8tIrr[[#[[2]]]]} & /@ nzPos;                       (* {m, label} *)
rayPairs = {#["m"], #["label"]} & /@ rays1;
rayOf[m_, L_] := SelectFirst[rays1, #["m"] == m && #["label"] === L &];
Do[Print["  task ", r["task"], ": m = ", r["m"], ", label ", r["label"], ", beta = ", r["beta"], ", bv = ", r["bv"], ", mb = ", r["mb"], "  ->  mb sign(bv) q^(m - k0) = ",
   ifm[r["mb"] Sign[r["bv"]] q^(r["m"] - k0[r["label"]])], ";  R entry ", ifm[Rin[[rowOf[r["m"]], colOf[r["label"]]]] /. qX -> q]], {r, SortBy[rays1, #["task"] &]}];
chk["S0 (bookkeeping): every ray file is a ray task at t = 1/1000, h = -1/50 - i, d = (2,1,1,2,1,1,1,3), not a TEST result, with k = k0(label), bv = <beta, v> = beta . vx exactly and |bv| = dim(label)",
  Length[rays1] == 17 && AllTrue[rays1, #["kind"] === "ray" && #["t"] === 1/1000 && #["h"] === hV && #["d"] === e8tDD && #["test"] === False &&
     #["k"] === k0[#["label"]] && #["bv"] === #["beta"] . e8tVX && Abs[#["bv"]] === e8tDim[#["label"]] &]];
chk["S0: the (m, label) pairs of the 17 ray tasks are exactly the 17 nonzero entries of R (none missing, none twice)",
  Length[nzPairs] == 17 && Length[rays1] == 17 && DuplicateFreeQ[rayPairs] && Sort[rayPairs] === Sort[nzPairs]];
mism[Rx_] := Join[Select[rays1, Expand[Rx[[rowOf[#["m"]], colOf[#["label"]]]] - #["mb"] Sign[#["bv"]] qX^(#["m"] - k0[#["label"]])] =!= 0 &][[All, "file"]],
   If[Sort[{chosen[[#[[1]]]], e8tIrr[[#[[2]]]]} & /@ Position[Rx, x_ /; x =!= 0, {2}, Heads -> False]] === Sort[rayPairs], {}, {"the nonzero pattern"}]];
chk["S0: every nonzero entry of R equals mb sign(bv) q^(m - k0(label)) with (beta, bv, mb) of its ray task, and R has no other nonzero entry", mism[Rin] === {}];
ctrl["S0: R with the sign of any ONE of its 17 nonzero entries flipped is detected (all 17 alterations)",
  AllTrue[nzPos, mism[ReplacePart[Rin, # -> -Extract[Rin, #]]] =!= {} &]];
ctrl["S0: R with the power of one entry (m = 8, label 3') raised by one, and R with the entry (m = 0, label 1) removed, are detected",
  mism[ReplacePart[Rin, {2, 5} -> qX Rin[[2, 5]]]] =!= {} && mism[ReplacePart[Rin, {1, 1} -> 0]] =!= {}];
Module[{cr = Select[bc["rays"], #["t"] === 1/1000 &]},
  chk["S0 (bookkeeping): the basis collection's 17 ray records at t = 1/1000 are the ray files (m, label, beta, bv, mb, T identical)",
   Length[cr] == 17 && AllTrue[rays1, Function[r, Module[{c = Select[cr, #["m"] == r["m"] && #["label"] === r["label"] &]},
       Length[c] == 1 && AllTrue[{"beta", "bv", "mb", "T"}, c[[1, #]] === r[#] &]]]]]];

(* ====================================================================== S1 ====================================================================== *)
section["S1  SIGNS AT t = 1/1000: the ten integrated classes against the direct ray thimbles"];
trkT = tc["T"]; cls10 = Keys[trkT]; tList = Sort[Keys[trkT[First[cls10]]]];
exp10 = {{"1", 0}, {"3'", 8}, {"5", 8}, {"3", 10}, {"4'", 10}, {"2'", 17}, {"1", 26}, {"4", 35}, {"6", 35}, {"2", 49}};
allCls = Reverse /@ nzPairs;                                                         (* {label, level = m} *)
chk["S1 (bookkeeping): the tracked collection covers the whole bundle (scope bundle, every task done) with the ten classes 1 L0, 3' L8, 5 L8, 3 L10, 4' L10, 2' L17, 1 L26, 4 L35, 6 L35, 2 L49 (each a nonzero entry of R) at the nine t {1/1000, 233/1000, 12/25, 4/5, 11/10, 3/2, 5/2, 3, 4}",
  tc["scope"] === "bundle" && AllTrue[tc["status"], #[[2]] === "done" &] && Sort[cls10] === Sort[exp10] && SubsetQ[allCls, cls10] &&
   tList === {1/1000, 233/1000, 12/25, 4/5, 11/10, 3/2, 5/2, 3, 4} && AllTrue[cls10, Sort[Keys[trkT[#]]] === tList &]];
classFile[{L_, k_}] := classDir <> "/e8thim-class-" <> labTag[L] <> "-L" <> ToString[k] <> ".m";
trkFile[{L_, k_}] := trkDir <> "/e8thim-trk-" <> labTag[L] <> "-L" <> ToString[k] <> "-p1_1000.m";
pinOf[f_] := SelectFirst[hashRes, #[[2]] === f &, {None, f, None, None}][[4]];
inv = Association[Map[#[[1]] -> #[[2]] &, Select[StringSplit[#, "\t"] & /@ Select[StringSplit[Global`pkgImport[invFile, "Text"], "\n"],
       ! StringStartsQ[#, "#"] && StringLength[StringTrim[#]] > 0 &], Length[#] >= 2 &]]];
classData = Association[Table[c -> KeyTake[Global`pkgGet[classFile[c]], {"label", "level", "root", "rootV"}], {c, allCls}]];
trkTask = Association[Table[c -> Global`pkgGet[trkFile[c]], {c, cls10}]];
Do[Print["  class ", c[[1]], " L", c[[2]], ": class file sha256 ", pinOf[classFile[c]], If[MemberQ[cls10, c], " = classSHA256 of its trk task: " <> ToString[trkTask[c]["classSHA256"] === pinOf[classFile[c]]], ""],
   ";  = inventory: ", inv[FileNameTake[classFile[c]]] === pinOf[classFile[c]], ";  root ", classData[c]["root"], ", rootV ", classData[c]["rootV"]], {c, allCls}];
Print["  trk task records at 1/1000 (h, d): ", Table[c -> {ToString[trkTask[c]["h"], InputForm], trkTask[c]["d"]}, {c, cls10}]];
chk["S1 (bookkeeping): each of the ten class files is bound to its tracked values: its SHA-256 equals the classSHA256 recorded in the trk task at 1/1000, which is that class (label, level, t = 1/1000, h = -1/50 - i, d = (2,1,1,2,1,1,1,3), not TEST) and whose T is the collection's value; the class file names the same label and level",
  Length[cls10] == 10 && AllTrue[cls10, Function[c, Module[{tk = trkTask[c]}, tk["classSHA256"] === pinOf[classFile[c]] && tk["label"] === c[[1]] && tk["level"] === c[[2]] &&
       tk["t"] === 1/1000 && tk["h"] === hV && tk["d"] === e8tDD && tk["test"] === False && tk["T"] === trkT[c][1/1000] && classData[c]["label"] === c[[1]] && classData[c]["level"] === c[[2]]]]]];
chk["S1 (bookkeeping): all 17 class files (the ten and the seven translates) have the SHA-256 recorded in the classes inventory, and name their label and level",
  AllTrue[allCls, inv[FileNameTake[classFile[#]]] === pinOf[classFile[#]] && classData[#]["label"] === #[[1]] && classData[#]["level"] === #[[2]] &]];
(* M2 (round 3): ALL 90 trk task records (the ten classes at the nine t) bound to the collection.  ONE predicate, trkBindFlags[recs, coll], for the
   check and its control (the pattern of S2.11's jobsDataOK).  It returns the (class, t) pairs, out of the 90, whose record is NOT
     - that class at that t: kind "trk", the label and level of the class, t = the t of its file name, h = -1/50 - i, d = (2,1,1,2,1,1,1,3),
       test False, classSHA256 = the class file's pinned SHA-256 = the classes inventory's;
     - accepted by the trk acceptance of e8thim-trk.wls:92-94, errEst < 10^(3 - tolE) Max[1, scale] (errEst, scale from the record's info), with
       the record's tolE = 27 (the bundle's panel tolerance 1e-27, README.txt:32), i.e. errEst < 1e-24 max(1, scale);
     - of value T === the collection's T(class; t), exactly (so a collection that was wrong when it was pinned, reattack K15, is caught).
   The records are read from the pinned files (S0); an absent record or an absent collection value is flagged. *)
tTag[t_] := "p" <> ToString[Numerator[t]] <> "_" <> ToString[Denominator[t]];
trkFileT[{L_, k_}, t_] := trkDir <> "/e8thim-trk-" <> labTag[L] <> "-L" <> ToString[k] <> "-" <> tTag[t] <> ".m";
ctPairs = Flatten[Table[{c, t}, {c, cls10}, {t, tList}], 1];
pinnedOf[f_] := SelectFirst[pins, #[[2]] === f &, {None, f, None}][[3]];
trkRec = Association[Table[c -> Association[Table[t -> Global`pkgGet[trkFileT[c, t]], {t, tList}]], {c, cls10}]];
recAt[a_, c_, t_] := If[AssociationQ[a] && KeyExistsQ[a, c] && AssociationQ[a[c]] && KeyExistsQ[a[c], t], a[c][t], Missing["absent"]];
trkRecOK[c_, t_, r_, Tc_] := TrueQ[AssociationQ[r] && r["kind"] === "trk" && r["label"] === c[[1]] && r["level"] === c[[2]] && r["t"] === t &&
    r["h"] === hV && r["d"] === e8tDD && r["test"] === False && StringQ[r["classSHA256"]] && r["classSHA256"] === pinnedOf[classFile[c]] &&
    r["classSHA256"] === inv[FileNameTake[classFile[c]]] && r["tolE"] === 27 && AssociationQ[r["info"]] &&
    r["info"]["errEst"] < 10^(3 - r["tolE"]) Max[1, r["info"]["scale"]] && NumericQ[Tc] && r["T"] === Tc];
trkBindFlags[recs_, coll_] := Select[ctPairs, ! trkRecOK[#[[1]], #[[2]], recAt[recs, #[[1]], #[[2]]], recAt[coll, #[[1]], #[[2]]]] &];
trkFl = trkBindFlags[trkRec, trkT];
Print["  trk task records read: ", Length[ctPairs], " (", Length[cls10], " classes x ", Length[tList], " t);  their files are the 90 pinned: ",
  Sort[FileNameTake[trkFileT @@ #] & /@ ctPairs] === Sort[trkPinned], ";  flagged by the binding predicate: ", trkFl];
chk["S1 (bookkeeping): all 90 trk task records (the ten classes at the nine t, each file pinned) are bound to the collection: each is that class at the t of its file name (kind trk, label, level, t, h = -1/50 - i, d = (2,1,1,2,1,1,1,3), not TEST, classSHA256 = its class file's pinned SHA-256 = the inventory's), passes the trk acceptance errEst < 10^(3 - tolE) max(1, scale) with tolE = 27 (e8thim-trk.wls:92-94), and its T is the collection's T exactly",
  Length[ctPairs] == 90 && Length[trkRec] == 10 && Sort[FileNameTake[trkFileT @@ #] & /@ ctPairs] === Sort[trkPinned] && trkFl === {}];
Module[{cK = {"5", 8}, cH = {"6", 35}, cT = {"2'", 17}, collK, recsK, want, fl},
  collK = Append[trkT, cK -> Append[trkT[cK], 3 -> 6/5 trkT[cK][3]]];                                  (* reattack K15: the collection wrong when pinned *)
  recsK = Append[trkRec, cH -> Append[trkRec[cH], 4 -> Append[trkRec[cH][4], "h" -> -1/50 + I]]];       (* a record at t = 4 with a wrong h *)
  recsK = Append[recsK, cT -> Append[recsK[cT], 11/10 -> Append[recsK[cT][11/10], "t" -> 3/2]]];       (* a record at t = 11/10 with a wrong t *)
  want = {{cK, 3}, {cH, 4}, {cT, 11/10}};
  fl = trkBindFlags[recsK, collK];
  Print["  control input: the collection's T(5 L8; t = 3) times 6/5 (reattack K15), the record 6 L35 at t = 4 with h = -1/50 + i, the record 2' L17 at t = 11/10 with t = 3/2;  flagged: ", fl];
  ctrl["S1: the same binding predicate flags exactly the altered (class, t): the collection's T(5 L8; t = 3) times 6/5 (a collection wrong when pinned, reattack K15), the record 6 L35 at t = 4 with a wrong h, and the record 2' L17 at t = 11/10 with a wrong t",
   Length[ctPairs] == 90 && Length[fl] == 3 && Sort[fl] === Sort[want]]];
s1 = Table[Module[{ry = rayOf[c[[2]], c[[1]]], s},
    s = ry["T"]/trkT[c][1/1000];
    <|"class" -> c, "task" -> ry["task"], "s" -> s, "dev" -> Min[Abs[s - 1], Abs[s + 1]], "prec" -> Precision[s], "sign" -> Round[Re[s]],
     "rootV" -> classData[c]["rootV"], "bv" -> ry["bv"]|>], {c, cls10}];
Do[Print["  ", r["class"][[1]], " L", r["class"][[2]], " / ray task ", r["task"], ":  s = T_ray/T_trk = ", sf[r["s"]], ";  |s -+ 1| = ", sf[r["dev"]],
   " (working precision of the ratio ", sfn[r["prec"], 4], " digits; T_ray ", sfn[Precision[rayOf[r["class"][[2]], r["class"][[1]]]["T"]], 4], ", T_trk ", sfn[Precision[trkT[r["class"]][1/1000]], 4],
   ");  s := ", r["sign"], ";  rootV ", r["rootV"], ", bv ", r["bv"], " -> Sign[rootV] Sign[bv] = ", Sign[r["rootV"]] Sign[r["bv"]]], {r, s1}];
chk["S1: for each of the ten integrated classes s = T_ray(m, L; 1/1000)/T_trk(L, m; 1/1000) satisfies |s - 1| < 1e-25 or |s + 1| < 1e-25",
  Length[s1] == 10 && AllTrue[s1, #["dev"] < 10^-25 &]];
chk["S1: s = Sign[rootV] Sign[bv] for every one of the ten classes (rootV from the class file, bv from the ray file)",
  AllTrue[s1, #["sign"] === Sign[#["rootV"]] Sign[#["bv"]] &]];
ctrl["S1: each class against the ray thimble of the NEXT class (cyclically) misses +-1 by more than 1e-3",
  AllTrue[Range[10], Module[{nx = cls10[[Mod[#, 10] + 1]], r}, r = rayOf[nx[[2]], nx[[1]]]["T"]/trkT[cls10[[#]]][1/1000]; Min[Abs[r - 1], Abs[r + 1]] > 10^-3] &]];
ctrl["S1: the prediction with the factor Sign[rootV] dropped (s = Sign[bv] alone) fails for at least one class", AnyTrue[s1, #["sign"] =!= Sign[#["bv"]] &]];
ctrl["S1: the prediction with the factor Sign[bv] dropped (s = Sign[rootV] alone) fails for at least one class", AnyTrue[s1, #["sign"] =!= Sign[#["rootV"]] &]];

(* ====================================================================== S2 ====================================================================== *)
section["S2  SIGNS OF THE SEVEN TRANSLATES (the classes not integrated, from their label's lowest integrated level by q^(2D))"];
Print["  NOTE: S2 FIXES the signs of the seven translate entries.  It is NOT an independent test of the level relation T(L, k + 2D) = q^(2D) T(L, k): that follows from basis C2 (every ray thimble = sign(bv) q^(m - k0) T[L], 1.8e-59) and S1 (T_trk = s T_ray at the integrated level), given that bv has the same sign at both levels."];
trans = Select[allCls, ! MemberQ[cls10, #] &];
dTable = <|{"3'", 10} -> {8, 1}, {"3", 18} -> {10, 4}, {"4'", 18} -> {10, 4}, {"5", 18} -> {8, 5}, {"3'", 26} -> {8, 9}, {"4", 51} -> {35, 8}, {"2'", 51} -> {17, 17}|>;  (* classes.txt of e8-thim-trk, lines 19-20: base level, D *)
lowOf[L_] := Min[Select[cls10, #[[1]] === L &][[All, 2]]];
s2 = Table[Module[{L = c[[1]], m = c[[2]], kl, dD, ry, q2D, s},
    kl = lowOf[L]; dD = (m - kl)/2; ry = rayOf[m, L]; q2D = N[Exp[2 Pi I hV dD], 120];
    s = ry["T"]/(q2D trkT[{L, kl}][1/1000]);
    <|"class" -> c, "base" -> {L, kl}, "D" -> dD, "task" -> ry["task"], "s" -> s, "dev" -> Min[Abs[s - 1], Abs[s + 1]], "prec" -> Precision[s], "sign" -> Round[Re[s]],
     "rootV" -> classData[c]["rootV"], "rootVbase" -> classData[{L, kl}]["rootV"], "bv" -> ry["bv"], "bvBase" -> rayOf[kl, L]["bv"], "q2D" -> q2D|>], {c, trans}];
Do[Print["  ", r["class"][[1]], " L", r["class"][[2]], " = ", r["base"][[1]], " L", r["base"][[2]], " translated by D = ", r["D"], " / ray task ", r["task"], ":  s = T_ray/(q^(2D) T_trk) = ", sf[r["s"]],
   ";  |s -+ 1| = ", sf[r["dev"]], " (working precision ", sfn[r["prec"], 4], ");  s := ", r["sign"], ";  rootV ", r["rootV"], " (base ", r["rootVbase"], "), bv ", r["bv"], " (base ", r["bvBase"], ") -> ",
   Sign[r["rootV"]] Sign[r["bv"]]], {r, s2}];
chk["S2 (bookkeeping): the seven translates are R's nonzero entries without an integrated class; for each, m - 2D is the lowest integrated level of its label with D a positive integer, as classes.txt states (3' 10 = 3' 8 D 1, 3 18 = 3 10 D 4, 4' 18 = 4' 10 D 4, 5 18 = 5 8 D 5, 3' 26 = 3' 8 D 9, 4 51 = 4 35 D 8, 2' 51 = 2' 17 D 17)",
  Length[trans] == 7 && Sort[trans] === Sort[Keys[dTable]] && AllTrue[s2, IntegerQ[#["D"]] && #["D"] > 0 && dTable[#["class"]] === {#["base"][[2]], #["D"]} &]];
chk["S2 (bookkeeping): each translate's class file carries the rootV of its base class, and its ray task the sign of bv of the base level's ray task",
  AllTrue[s2, #["rootV"] === #["rootVbase"] && Sign[#["bv"]] === Sign[#["bvBase"]] &]];
chk["S2 (fixes the signs; not independent of S1 and basis C2): for each of the seven translates s = T_ray(m, L; 1/1000)/(q^(2D) T_trk(L, m - 2D; 1/1000)) satisfies |s - 1| < 1e-25 or |s + 1| < 1e-25",
  Length[s2] == 7 && AllTrue[s2, #["dev"] < 10^-25 &]];
chk["S2: s = Sign[rootV] Sign[bv] for every translate (rootV from the translate's own class file, bound by the inventory SHA-256; bv from its ray file)",
  AllTrue[s2, #["sign"] === Sign[#["rootV"]] Sign[#["bv"]] &]];
ctrl["S2: each translate against the ray thimble of the NEXT translate (cyclically) misses +-1 by more than 1e-3",
  AllTrue[Range[7], Module[{nx = s2[[Mod[#, 7] + 1]], r}, r = rayOf[nx["class"][[2]], nx["class"][[1]]]["T"]/(s2[[#, "q2D"]] trkT[s2[[#, "base"]]][1/1000]); Min[Abs[r - 1], Abs[r + 1]] > 10^-3] &]];
ctrl["S2: with D + 1 in place of D (the factor q^(2D + 2)) every translate misses +-1 by more than 1e-3",
  AllTrue[s2, Module[{r = #["s"]/qN^2}, Min[Abs[r - 1], Abs[r + 1]] > 10^-3] &]];
(* round 2 (F1): the former control "-q^(2D)" is the logical complement of the S2 sign check above (it holds exactly when that check holds), so it
   is no longer counted as a control; it is printed as a self-test for information only *)
Print["  SELF-TEST (not a control, not counted: the logical complement of the S2 sign check above): with the opposite sign of the level relation (-q^(2D)) the sign prediction Sign[rootV] Sign[bv] fails for every translate: ",
  TrueQ[AllTrue[s2, Round[Re[-#["s"]]] =!= Sign[#["rootV"]] Sign[#["bv"]] &]]];
signs = Association[Join[Table[r["class"] -> r["sign"], {r, s1}], Table[r["class"] -> r["sign"], {r, s2}]]];
Print["  signs s (label, level): ", Normal[KeySortBy[signs, {colOf[#[[1]]], #[[2]]} &]]];

(* ====================================================================== S3 ====================================================================== *)
section["S3  INTEGER SEARCH CONFIRMING R (a confirmation: R is exact already)"];
(* the Richardson limits per label, recomputed from the basis values with the collector's rule (e8thim-collect-basis.wls lines 64-71, copied):
   the four smallest |t| with both signs present, the even part E(t) = (T(t) + T(-t))/2 and the odd part O(t) = (T(t) - T(-t))/(2t)
   interpolated in t^2 (InterpolatingPolynomial, degree 3) and evaluated at 0 *)
basisT = Association[bc["basis"]];
richS = bc["richardson"]; jetsS = bc["jets"];
rich = Table[Module[{lab = e8tIrr[[bi]], ts, sel, ev, od, t2, E0, O0, O0b, E0b},
    ts = Union[Abs[Select[Keys[basisT], #[[1]] === lab &][[All, 2]]]];
    sel = Take[Select[ts, KeyExistsQ[basisT, {lab, #}] && KeyExistsQ[basisT, {lab, -#}] &], UpTo[4]];
    If[Length[sel] < 4, <|"label" -> lab, "ok" -> False, "pairs" -> sel|>,
     ev = Table[(basisT[{lab, t}] + basisT[{lab, -t}])/2, {t, sel}]; od = Table[(basisT[{lab, t}] - basisT[{lab, -t}])/(2 t), {t, sel}];
     t2 = sel^2;
     E0 = InterpolatingPolynomial[Transpose[{t2, ev}], 0]; O0 = InterpolatingPolynomial[Transpose[{t2, od}], 0];
     E0b = InterpolatingPolynomial[Transpose[{Most[t2], Most[ev]}], 0]; O0b = InterpolatingPolynomial[Transpose[{Most[t2], Most[od]}], 0];
     <|"label" -> lab, "ok" -> True, "pairs" -> sel, "T0" -> E0, "T1" -> O0, "convE" -> Abs[E0b/E0 - 1], "convO" -> Abs[O0b/O0 - 1],
      "closed" -> Abs[E0/N[e8tT0[lab, hV], 60] - 1], "storedE0" -> richS[[bi, 5]], "storedPairs" -> richS[[bi, 4]],
      "dE0" -> Abs[E0 - richS[[bi, 5]]]/Abs[richS[[bi, 5]]], "tolE0" -> 10^(1 - Precision[richS[[bi, 5]]]),
      "devO" -> Abs[O0/jetsS[[2, bi]] - 1], "storedDevO" -> richS[[bi, 3]]|>]], {bi, 9}];
Do[If[TrueQ[r["ok"]], Print["  label ", r["label"], ": pairs ", r["pairs"], ";  T(0) = ", sf[r["T0"]], ", T'(0) = ", sf[r["T1"]], ";  |T(0)/e8tT0 - 1| = ", sf[r["closed"]],
    ";  |E0 - stored E0|/|E0| = ", sfz[r["dE0"]], " (stored precision ", sfn[Precision[r["storedE0"]], 4], " digits);  devO recomputed ", sf[r["devO"]], " / stored ", sf[r["storedDevO"]],
    ";  INFO degree 2 (three smallest pairs) against degree 3: value ", sf[r["convE"]], ", derivative ", sf[r["convO"]]],
   Print["  label ", r["label"], ": FEWER THAN FOUR +-t PAIRS ", r["pairs"]]], {r, rich}];
chk["S3 (bookkeeping): the recomputed Richardson T(0) equals the collection's stored E0 for all nine labels to the stored precision (|dE0|/|E0| <= 10^(1 - Precision[E0])), with the same t-pairs",
  AllTrue[rich, TrueQ[#["ok"]] && #["pairs"] === #["storedPairs"] && #["dE0"] <= #["tolE0"] &]];
chk["S3 (bookkeeping): the recomputed T'(0) reproduces the collection's stored C3 deviation |O(0)/T'(0) - 1| (against its stored jets) to 1e-6 relative, all nine labels (the collector computed O(0) but did not store it)",
  AllTrue[rich, TrueQ[#["ok"]] && Abs[#["devO"]/#["storedDevO"] - 1] < 10^-6 &]];
chk["S3: the recomputed Richardson T(0) equals the closed form e8tT0 = dim e^{i pi h k0} G(-h,0)/60 to 1e-12 relative, all nine labels (as basis C3)",
  AllTrue[rich, TrueQ[#["ok"]] && #["closed"] < 10^-12 &]];
T0of = Association[Table[r["label"] -> r["T0"], {r, rich}]]; T1of = Association[Table[r["label"] -> r["T1"], {r, rich}]];

(* Part B's closed forms do not use R: the definitions reachable from e8tPi0 and e8tPiJet, as loaded *)
libSyms[ex_] := DeleteDuplicates[Cases[ex, s_Symbol /; StringStartsQ[SymbolName[Unevaluated[s]], "e8t"] :> SymbolName[Unevaluated[s]], {0, Infinity}, Heads -> True]];
defsOf[name_] := ToExpression[name, InputForm, Function[s, {OwnValues[s], DownValues[s], SubValues[s], UpValues[s]}, HoldAll]];
closure[name_] := FixedPoint[Union[#, Flatten[libSyms[defsOf[#]] & /@ #]] &, {name}];
rTouch[name_] := Module[{cl = closure[name]}, <|"closure" -> cl, "rSyms" -> Intersection[cl, {"e8tRmat", "e8tTJet", "e8tIn"}],
    "rStrings" -> DeleteDuplicates[Cases[defsOf /@ cl, "Rcoef" | "Rpow", Infinity]]|>];
rtPi = rTouch["e8tPiJet"]; rtPi0 = rTouch["e8tPi0"]; rtTJ = rTouch["e8tTJet"];
Print["  the library definitions reachable from e8tPiJet: ", rtPi["closure"], ";  from e8tPi0: ", rtPi0["closure"]];
libSrc = Global`pkgReadList[pins[[1, 2]], String, NullRecords -> True];
srcDefs = Select[Transpose[{Range[Length[libSrc]], libSrc}], StringMatchQ[#[[2]], ("e8tGf[" | "e8tIotaB =" | "e8tPi0[" | "e8tDPi[" | "e8tTauDot[" | "e8tPiJet[" | "e8tRmat[" | "e8tTJet[") ~~ ___] &];
Do[Print["  source e8thimble.wl:", s[[1]], ":  ", s[[2]]], {s, srcDefs}];
srcPiDefs = Select[srcDefs, StringMatchQ[#[[2]], ("e8tGf[" | "e8tIotaB =" | "e8tPi0[" | "e8tDPi[" | "e8tTauDot[" | "e8tPiJet[") ~~ ___] &];
chk["S3: in the library source the lines defining e8tGf, e8tIotaB, e8tPi0, e8tDPi, e8tTauDot, e8tPiJet (one each) mention none of Rmat, TJet, Rcoef, Rpow (R enters only e8tRmat and e8tTJet, which use it)",
  Sort[StringTake[#, 6] & /@ srcPiDefs[[All, 2]]] === Sort[{"e8tGf[", "e8tIot", "e8tPi0", "e8tDPi", "e8tTau", "e8tPiJ"}] &&
   NoneTrue[srcPiDefs[[All, 2]], StringContainsQ[#, "Rmat" | "TJet" | "Rcoef" | "Rpow"] &]];
ctrl["S3: the same textual test flags both lines defining e8tRmat and e8tTJet (they mention Rcoef / Rmat)",
  Module[{rl = Select[srcDefs, StringStartsQ[#[[2]], "e8tRmat[" | "e8tTJet["] &][[All, 2]]}, Length[rl] == 2 && AllTrue[rl, StringContainsQ[#, "Rmat" | "TJet" | "Rcoef" | "Rpow"] &]]];
chk["S3: Part B's closed value and 1-jet (e8tPi0, e8tPiJet) do not use R: no definition reachable from them refers to e8tRmat, e8tTJet or e8tIn, nor to the keys Rcoef/Rpow",
  rtPi["rSyms"] === {} && rtPi["rStrings"] === {} && rtPi0["rSyms"] === {} && rtPi0["rStrings"] === {} && MemberQ[rtPi["closure"], "e8tDPi"] && MemberQ[rtPi["closure"], "e8tTauDot"]];
ctrl["S3: the same reachability test applied to e8tTJet (which solves R T = Pi) finds R (e8tRmat and the key Rcoef)",
  MemberQ[rtTJ["rSyms"], "e8tRmat"] && MemberQ[rtTJ["rStrings"], "Rcoef"]];

pj = Association[Table[m -> e8tPiJet[m, hV, e8tDD, 50], {m, chosen}]];
Print["  NOTE: within a cluster all T_a(0) = dim_a e^{i pi h k0} G(-h,0)/60 share one phase, so the value equation alone is satisfied (to the Richardson accuracy) on the whole hyperplane sum_a n_a dim_a = 2; the separation rests on the 1-jet (one complex equation per ray)."];
clusterOfRow = Table[Module[{r = rowOf[m], nzL, ks},
    nzL = e8tIrr[[Flatten[Position[e8tIn["Rcoef"][[r]], x_ /; x != 0, {1}]]]];
    ks = DeleteDuplicates[k0 /@ nzL];
    m -> <|"nz" -> nzL, "k0" -> If[Length[ks] == 1, First[ks], Missing["mixed"]], "cluster" -> If[Length[ks] == 1, Select[e8tIrr, k0[#] == First[ks] &], {}]|>], {m, chosen}];
clusterOfRow = Association[clusterOfRow];
chk["S3 (bookkeeping): the cluster of each row, derived from R's nonzero pattern and k0, is {1, 3, 3', 4', 5} (k0 = 0, over +2) for m = 0, 8, 10, 18, 26 and {2, 2', 4, 6} (k0 = 1, over -2) for m = 17, 35, 49, 51; every nonzero exponent of the row is m - k0",
  AllTrue[chosen, Function[m, Module[{c = clusterOfRow[m]}, IntegerQ[c["k0"]] &&
       c["cluster"] === If[MemberQ[{0, 8, 10, 18, 26}, m], {"1", "3", "3'", "4'", "5"}, {"2", "2'", "4", "6"}] && c["k0"] === If[MemberQ[{0, 8, 10, 18, 26}, m], 0, 1] &&
       AllTrue[c["nz"], e8tIn["Rpow"][[rowOf[m], colOf[#]]] === m - c["k0"] &]]]]];
(* the search of one ray, as a function of the inputs (T(0), T'(0) per label; Pi_m(0), Pi_m'(0)), so that the F4 controls run the same code on
   altered inputs *)
rowSearch[m_, T0a_, T1a_, jet_] := Module[{c = clusterOfRow[m], cl, kk, fac, tup, v0, v1, r0, r1, res, ord},
   cl = c["cluster"]; kk = c["k0"]; fac = N[Exp[I Pi hV (m - kk)], 60];
   tup = Tuples[Range[-3, 3], Length[cl]];
   v0 = fac (T0a /@ cl)/jet[[1]]; v1 = fac (T1a /@ cl)/jet[[2]];
   r0 = Abs[tup . v0 - 1]; r1 = Abs[tup . v1 - 1]; res = r0 + r1;
   ord = Ordering[res, 2];
   <|"cl" -> cl, "kk" -> kk, "tup" -> tup, "v0" -> v0, "v1" -> v1, "r0" -> r0, "best" -> tup[[ord[[1]]]], "bestRes" -> res[[ord[[1]]]],
    "second" -> tup[[ord[[2]]]], "secondRes" -> res[[ord[[2]]]], "bestVal" -> r0[[ord[[1]]]], "bestJet" -> r1[[ord[[1]]]]|>];
opRow[m_] := e8tIn["Rcoef"][[rowOf[m], colOf /@ clusterOfRow[m]["cluster"]]];       (* op's row / fac: R entry = Rcoef q^(m - k0) *)
searchPass[s_, nOp_] := TrueQ[s["best"] === nOp && s["bestRes"] < 10^-7 && s["secondRes"] > 10^-3];
search = Table[Module[{s = rowSearch[m, T0of, T1of, pj[m]], resSh, nVal},
    resSh = Abs[s["tup"] . (qN s["v0"]) - 1] + Abs[s["tup"] . (qN s["v1"]) - 1];   (* control: the imposed power raised by one *)
    nVal = Count[s["r0"], x_ /; x < 10^-7];                                        (* control: the value equation alone *)
    <|"m" -> m, "cluster" -> s["cl"], "k0" -> s["kk"], "box" -> Length[s["tup"]], "op" -> opRow[m], "best" -> s["best"], "bestRes" -> s["bestRes"],
     "second" -> s["second"], "secondRes" -> s["secondRes"], "bestVal" -> s["bestVal"], "bestJet" -> s["bestJet"],
     "minShift" -> Min[resSh], "nValueOnly" -> nVal|>], {m, chosen}];
Do[Print["  ray m = ", s["m"], " (cluster ", s["cluster"], ", fac = q^", s["m"] - s["k0"], ", box 7^", Length[s["cluster"]], " = ", s["box"], "): op's row ", s["op"], ";  best ", s["best"],
   " residual ", sf[s["bestRes"]], " (value ", sf[s["bestVal"]], ", 1-jet ", sf[s["bestJet"]], ");  second best ", s["second"], " residual ", sf[s["secondRes"]],
   ";  [controls: power +1 min residual ", sf[s["minShift"]], ";  vectors with the value equation alone < 1e-7: ", s["nValueOnly"], "]"], {s, search}];
chk["S3: for every ray the unique best vector in {-3..3}^cluster is op's row (op's entry / q^(m - k0)), with best residual < 1e-7 and second best > 1e-3",
  Length[search] == 9 && AllTrue[search, searchPass[#, #["op"]] &]];
ctrl["S3: with the imposed power shifted by one (q^(m - k0 + 1)) no vector reaches residual < 1e-7 for any ray (the level power is imposed, not absorbed: no integer vector compensates the factor q, |q| = e^pi)",
  AllTrue[search, #["minShift"] > 10^-7 &]];
ctrl["S3: with the 1-jet equation dropped (value equation alone) every ray has at least two vectors below 1e-7 (the value equation does not separate; the 1-jet does)",
  AllTrue[search, #["nValueOnly"] >= 2 &]];
(* F4 (fine controls, round 2).  (a) T'(0) of labels 3 and 3' exchanged.  T(0) of 3 and 3' coincide (equal dim 3, one phase), so the exchange is a
   relabelling 3 <-> 3' of the box: the best vector of each row must become op's row with its 3 and 3' entries exchanged.  That differs from op's
   row exactly in the rows whose 3 and 3' entries differ: m = 8 (0, -1), 18 (1, 0), 26 (0, 1).  Row 10 (3 + 3' - 4', entries 1, 1) and row 0
   (entries 0, 0) are symmetric and stay as they are; the -2 rows contain neither label.  So the search must fail exactly for m = 8, 18, 26, each
   time because the exchanged row wins.  (b) The 1-jet along M d (x read as the x-coordinates; S4: M d is not the sector rate) in place of
   M Cinv d: no vector satisfies the 1-jet equation, so for every ray even the best residual exceeds 1e-7. *)
swap33[cl_, v_] := Module[{i3 = Position[cl, "3"], i3p = Position[cl, "3'"]}, If[i3 === {} || i3p === {}, v, ReplacePart[v, {i3[[1, 1]] -> v[[i3p[[1, 1]]]], i3p[[1, 1]] -> v[[i3[[1, 1]]]]}]]];
T1sw = Join[T1of, <|"3" -> T1of["3'"], "3'" -> T1of["3"]|>];
srchSw = Association[Table[m -> rowSearch[m, T0of, T1sw, pj[m]], {m, chosen}]];
Do[Module[{s = srchSw[m], op = opRow[m]}, Print["  control (a) T'(0) of 3, 3' exchanged, m = ", m, ": best ", s["best"], " residual ", sf[s["bestRes"]], " (op's row ", op,
    ", op's row with 3, 3' exchanged ", swap33[s["cl"], op], ");  second ", sf[s["secondRes"]], ";  the search ", If[searchPass[s, op], "still passes", "FAILS"]]], {m, chosen}];
Print["  (row 10 = 3 + 3' - 4' is symmetric in 3, 3' and is expected unchanged, as is row 0 (no 3, 3'); the -2 rows do not contain 3 or 3')"];
ctrl["S3: with T'(0) of labels 3 and 3' exchanged the search fails exactly for m = 8, 18, 26, each because op's row with its 3 and 3' entries exchanged becomes the best vector (row 10 = 3 + 3' - 4' is symmetric and unchanged)",
  Select[chosen, ! searchPass[srchSw[#], opRow[#]] &] === {8, 18, 26} && AllTrue[chosen, srchSw[#]["best"] === swap33[srchSw[#]["cl"], opRow[#]] &] &&
   AllTrue[{8, 18, 26}, swap33[srchSw[#]["cl"], opRow[#]] =!= opRow[#] &]];
pjMd = Association[Table[m -> {pj[m][[1]], N[Sum[(e8tMm . e8tDD)[[c]] e8tDPi[m, c, hV], {c, 8}], 50]}, {m, chosen}]];
srchMd = Association[Table[m -> rowSearch[m, T0of, T1of, pjMd[m]], {m, chosen}]];
Print["  control (b) 1-jet along M d instead of M Cinv d: best residual per ray ", Table[m -> sf[srchMd[m]["bestRes"]], {m, chosen}], ";  the search passes for ",
  Select[chosen, searchPass[srchMd[#], opRow[#]] &]];
ctrl["S3: with the 1-jet taken along M d (not the path's sector rate, S4) instead of M Cinv d, no vector reaches residual 1e-7 for any ray, so the search fails for every ray",
  AllTrue[chosen, srchMd[#]["bestRes"] > 10^-7 && ! searchPass[srchMd[#], opRow[#]] &]];

(* ====================================================================== S4 ====================================================================== *)
section["S4  PART B IDENTITY (E7 A2) at Part B's h_B"];
hB = "h" /. pB; zB = "z" /. pB; chB = "chosen" /. pB; Bc = "Bclosed" /. pB; BcX = "BclosedX" /. pB;
Print["  Part B: h_B = ", hB, ", z = ", zB, ", rows ", chB, ";  Bclosed ", Dimensions[Bc], " (precision ", sfn[Precision[Bc], 4], "), BclosedX ", Dimensions[BcX], " (precision ", sfn[Precision[BcX], 4], ");  recipe: ", "recipe" /. pB];
chk["S4 (bookkeeping): Part B's rows are R's rows, h_B = -140/101 - 14 i/101, Bclosed and BclosedX are 9 x 9 numeric, and the library's iotaB (e8thim-input.m) is Part B's iotaB exactly",
  chB === chosen && hB === -140/101 - 14 I/101 && Dimensions[Bc] === {9, 9} && Dimensions[BcX] === {9, 9} && MatrixQ[Bc, NumericQ] && MatrixQ[BcX, NumericQ] &&
   ("iotaB" /. pB) === e8tIn["iotaB"] && e8tIotaB === e8tIn["iotaB"]];
cdB = e8tCinv . e8tDD;
pjB = Table[e8tPiJet[chB[[r]], hB, e8tDD, 50], {r, 9}];
dVal = Table[Abs[pjB[[r, 1]]/zB - Bc[[r, 1]]]/Abs[Bc[[r, 1]]], {r, 9}];
dJet = Table[Abs[pjB[[r, 2]] - BcX[[r, 2 ;; 9]] . cdB]/Abs[BcX[[r, 2 ;; 9]] . cdB], {r, 9}];
jetMd = Table[N[Sum[(e8tMm . e8tDD)[[c]] e8tDPi[chB[[r]], c, hB], {c, 8}], 50], {r, 9}];
dJetMd = Table[Abs[jetMd[[r]] - BcX[[r, 2 ;; 9]] . cdB]/Abs[BcX[[r, 2 ;; 9]] . cdB], {r, 9}];
dValNx = Table[Abs[pjB[[Mod[r, 9] + 1, 1]]/zB - Bc[[r, 1]]]/Abs[Bc[[r, 1]]], {r, 9}];
Do[Print["  ray m = ", chB[[r]], ": |e8tPi0/z - Bclosed|/|Bclosed| = ", sfz[dVal[[r]]], ";  |e8tPiJet' - BclosedX . Cinv d|/|.| = ", sfz[dJet[[r]]],
   ";  [controls: with M d in place of M Cinv d ", sf[dJetMd[[r]]], ";  the next ray's value ", sf[dValNx[[r]]], "]"], {r, 9}];
Print["  (Part B computed Bclosed/BclosedX by the same closed formula from the same iotaB (its recipe above), so these two comparisons check the library's re-implementation and the direction convention, not an independent quantity.)"];
chk["S4: the library's closed value e8tPi0/z equals Part B's stored Bclosed (value column) for all nine rays (1e-30 relative)", Max[dVal] < 10^-30];
ctrl["S4: the closed value of the NEXT ray (cyclically) misses each row's stored Bclosed value by more than 1e-3", AllTrue[dValNx, # > 10^-3 &]];
chk["S4: the library's 1-jet along d (e8tPiJet, tau' = M Cinv d) equals Part B's stored BclosedX . Cinv d for all nine rays (1e-30 relative): Part B's x-columns are derivatives along the ROOT coordinates of X (the E7 convention)",
  Max[dJet] < 10^-30];
ctrl["S4: with M d (x read as the x-coordinates) in place of M Cinv d the 1-jet misses Part B's stored BclosedX . Cinv d by more than 1e-3 for every ray",
  AllTrue[dJetMd, # > 10^-3 &]];
Module[{pJ = 80, xx, Jd, rate, mcd, md},
  xx = SetPrecision[N[e8tXi, pJ + 40], pJ];                                   (* outside e8tWithP, whose $MaxPrecision = pJ refuses N[., pJ + 40] *)
  Jd = e8tWithP[pJ, e8tEval[xx, pJ]["J"] . e8tDD];
  rate = LinearSolve[N[e8tLW, pJ], Jd]; mcd = N[e8tMm . e8tCinv . e8tDD, pJ]; md = N[e8tMm . e8tDD, pJ];
  Print["  sector rate tau'(0) = LW^-1 J(xi) d = ", sf /@ rate, ";  M Cinv d = ", sf /@ mcd, ";  M d = ", sf /@ md, "  (J(xi) at ", pJ, " digits; LW^-1 J(xi) d has precision ", sfn[Precision[rate], 4], ")"];
  Print["  max |LW^-1 J(xi) d - M Cinv d| = ", sfz[Max[Abs[rate - mcd]]], " (relative to max |M Cinv d|: ", sfz[Max[Abs[rate - mcd]]/Max[Abs[mcd]]], ");  max |LW^-1 J(xi) d - M d| = ", sf[Max[Abs[rate - md]]]];
  chk["S4: the path's sector rate LW^-1 J(xi) d equals M Cinv d (1e-30 relative to max |M Cinv d|; J(xi) evaluated at 80 digits): Part B's tau = M x with x the root coordinates of X",
   Max[Abs[rate - mcd]]/Max[Abs[mcd]] < 10^-30];
  ctrl["S4: M d (x read as the x-coordinates <alpha_k, X>) is not the path's sector rate (relative difference > 1e-3)", Max[Abs[rate - md]]/Max[Abs[mcd]] > 10^-3]];

(* ====================================================================== S5 ====================================================================== *)
section["S5  RAY PERIODS Pi_m(t) = sum over row m of mb s T(L, m; t)"];
entries = Table[Module[{m = p[[1]], L = p[[2]], ry, base, fac},
    ry = rayOf[m, L];
    If[MemberQ[cls10, {L, m}], base = {L, m}; fac = 1, base = {L, lowOf[L]}; fac = N[Exp[2 Pi I hV (m - lowOf[L])/2], 120]];
    <|"m" -> m, "label" -> L, "mb" -> ry["mb"], "s" -> signs[{L, m}], "base" -> base, "fac" -> fac|>], {p, nzPairs}];
chk["S5 (bookkeeping): every one of the 17 entries has its sign s, its m_beta (ray file) and the tracked values of its class (or of its base class) at all nine t",
  Length[entries] == 17 && AllTrue[entries, MemberQ[{1, -1}, #["s"]] && MemberQ[{1, -1, 2, -2}, #["mb"]] && Sort[Keys[trkT[#["base"]]]] === tList &]];
Tof[e_, t_] := e["fac"] trkT[e["base"]][t];
piT[m_, t_, flip_: None] := Total[Table[If[e === flip, -1, 1] e["mb"] e["s"] Tof[e, t], {e, Select[entries, #["m"] == m &]}]];
piDirect[m_] := Total[#["mb"] #["T"] & /@ Select[rays1, #["m"] == m &]];
dev5 = Table[Abs[piT[m, 1/1000]/piDirect[m] - 1], {m, chosen}];
Do[Print["  ray m = ", chosen[[i]], ": Pi_m(1/1000) = ", sf[piT[chosen[[i]], 1/1000]], ";  Pi^direct = ", sf[piDirect[chosen[[i]]]], ";  |Pi/Pi^direct - 1| = ", sf[dev5[[i]]]], {i, 9}];
chk["S5 (the assembly; given S1 and S2 it holds by construction, since s is the rounded ratio T_ray/T_trk): at t = 1/1000 Pi_m (tracked classes with their signs s; translates by q^(2D)) equals the direct-ray sum Pi^direct_m = sum mb T_ray to 1e-25, every ray", Max[dev5] < 10^-25];
ctrl["S5: flipping the sign s of any ONE of the 17 entries makes its ray miss Pi^direct by more than 1e-3 (all 17 flips)",
  AllTrue[entries, Abs[piT[#["m"], 1/1000, #]/piDirect[#["m"]] - 1] > 10^-3 &]];
tLastClassEvent = 1.3350; tLastSameArg = 1.9704;   (* upper bounds of the certified intervals: last class (string) event t in [1.33490383601836583, ...] (G2, translateGroup), last same-argument event t in [1.97038155480476052, ...] (pair {4', 5}); assemble.log of cluster/e8-track-final/e8-track-survey, lines 299-306 and 237 *)
afterClass = Select[tList, # > tLastClassEvent &]; afterSame = Select[tList, # > tLastSameArg &];
Print["  INFO: no independent comparison exists in E8 for t > 1/1000: no mu-plane data, and the large-radius link O1 is OPEN.  The values below are computed, NOT checked."];
Print["  INFO: t after the last class (string) event (t ~ 1.33490): ", afterClass, ";  after the last same-argument event (t ~ 1.97038): ", afterSame, ";  (0, 1/1000] is free of events (first same-argument event 0.00204, first string event 0.00208)."];
piTab = Association[Table[m -> Association[Table[t -> piT[m, t], {t, tList}]], {m, chosen}]];
Do[Print["  INFO Pi_", m, "(t): ", StringRiffle[Table[ToString[t, InputForm] <> " -> " <> sfn[piTab[m][t], 10] <> If[MemberQ[afterSame, t], " [after the last class and the last same-argument event]", If[MemberQ[afterClass, t], " [after the last class event]", ""]], {t, tList}], ";  "]], {m, chosen}];
Print["  INFO: working precision of Pi_m(t) (digits), per ray at t = ", tList, ": ", Table[m -> Round[Precision /@ Values[piTab[m]], 0.1], {m, chosen}]];

(* F5 (round 2): the assembly at ALL nine t against a second route.  Pi2_m(t) = (R(q) U(t))_m with op's exact R(q) (e8op-labels.m, q at 120 digits)
   and U_L(t) = Sign[rootV] q^(k0 - k) T_trk(L, k; t), k = the lowest integrated level of L (its class file's rootV).  It does not use the ray
   files' m_beta, the rounded ratios s or the translate factors of the assembly above; given the sign rule (S1, S2) the two routes are the same sum
   (R entry = mb Sign[bv] q^(m - k0)).  BOOKKEEPING: both routes use the same tracked values.  For the entry (m = 26, label 1) the assembly uses
   the integrated class 1 L26 and the second route q^26 T_trk(1, 0): there the comparison also contains the trk collection's level relation of
   label 1 (its C3; the same floating-point computation shifted by 26 pi i, trk README (H1)).  Tolerance 1e-50 relative: the routes differ only by
   rounding (q-powers at 120 digits, tracked values at 95-110 digits) and by that level relation (measured below), so 1e-50 lies far above that
   noise; an assembly defect (wrong t, wrong level factor, wrong entry) changes Pi by O(1) (reattack J6: 0.65-3.19). *)
asmTol = 10^-50;
Rnum = Rop /. qX -> qN;
lowRootV = Association[Table[L -> classData[{L, lowOf[L]}]["rootV"], {L, e8tIrr}]];
Uof[L_, t_] := Sign[lowRootV[L]] qN^(k0[L] - lowOf[L]) trkT[{L, lowOf[L]}][t];
pi2Tab = Association[Table[m -> Association[Table[t -> Sum[Rnum[[rowOf[m], colOf[L]]] Uof[L, t], {L, e8tIrr}], {t, tList}]], {m, chosen}]];
mtPairs = Tuples[{chosen, tList}];
asmFlags[piF_] := Select[mtPairs, ! TrueQ[Abs[piF[#[[1]], #[[2]]]/pi2Tab[#[[1]]][#[[2]]] - 1] < asmTol] &];
asmDev = Table[Abs[piTab[m][t]/pi2Tab[m][t] - 1], {m, chosen}, {t, tList}];
lab1Rel = Table[Abs[trkT[{"1", 26}][t]/(qN^26 trkT[{"1", 0}][t]) - 1], {t, tList}];
Print["  second route: the lowest integrated level k and Sign[rootV] per label: ", Table[L -> {lowOf[L], Sign[lowRootV[L]]}, {L, e8tIrr}]];
Print["  max over t of |Pi_m(t)/(R(q) U(t))_m - 1| per ray: ", Table[chosen[[i]] -> sfz[Max[asmDev[[i]]]], {i, 9}], ";  overall max ", sfz[Max[Flatten[asmDev]]]];
Print["  (the entry m = 26, label 1: |T_trk(1, 26; t)/(q^26 T_trk(1, 0; t)) - 1| at the nine t = ", sfz /@ lab1Rel, ")"];
chk["S5 (bookkeeping: both routes use the same tracked values): at ALL nine t, Pi_m(t) of the assembly above equals the second route (R(q) U(t))_m with op's exact R(q) and U_L(t) = Sign[rootV] q^(k0 - k) T_trk(L, k; t), k the lowest integrated level of L, to 1e-50 relative, all 81 (m, t)",
  Length[mtPairs] == 81 && asmFlags[piTab[#1][#2] &] === {}];
transRows = Union[trans[[All, 2]]];
piJ6[m_, t_] := Total[Table[e["mb"] e["s"] e["fac"] trkT[e["base"]][If[! MemberQ[cls10, {e["label"], e["m"]}] && t > 1/1000, 4, t]], {e, Select[entries, #["m"] == m &]}]];
predJ6 = Select[mtPairs, MemberQ[transRows, #[[1]]] && 1/1000 < #[[2]] < 4 &];
Module[{fl = asmFlags[piJ6]},
  Print["  control J6 (the seven translates take their base class's value at t = 4 for every t > 1/1000): flagged ", Length[fl], " (m, t) pairs, rows ", Union[fl[[All, 1]]],
   ", times ", Union[fl[[All, 2]]], ";  smallest flagged deviation ", If[fl === {}, "-", sf[Min[Table[Abs[piJ6[p[[1]], p[[2]]]/pi2Tab[p[[1]]][p[[2]]] - 1], {p, fl}]]]]];
  ctrl["S5: an assembly defect after t = 1/1000 (reattack J6: the translates take their base class's t = 4 value at every t > 1/1000) is caught by the all-t comparison: it flags exactly the rows with a translate (m = " <>
     StringRiffle[ToString /@ transRows, ", "] <> ") at the seven t in (1/1000, 4) (at t = 4 the defect is void) and nothing at t = 1/1000",
   Length[predJ6] == 28 && transRows === {10, 18, 26, 51} && Sort[fl] === Sort[predJ6]]];

(* F3 (round 2): accuracy is not precision.  The facts from the task records read here and from the bundles' code and READMEs. *)
accOf[recs_] := <|"n" -> Length[recs], "tolE" -> Union[#["tolE"] & /@ recs], "prec" -> Union[#["prec"] & /@ recs],
    "maxErr" -> Max[Table[r["info"]["errEst"]/Abs[r["T"]], {r, recs}]], "accepted" -> AllTrue[recs, TrueQ[#["info"]["errEst"] < 10^(3 - #["tolE"]) Max[1, #["info"]["scale"]]] &]|>;
accRay = accOf[rays1]; accTrk = accOf[Values[trkTask]];
tolTxt[s_] := If[Length[s] == 1, "1e-" <> ToString[First[s]], "MIXED " <> ToString[s]];
piPrec = MinMax[Flatten[Table[Precision /@ Values[piTab[m]], {m, chosen}]]]; s1Dev = MinMax[s1[[All, "dev"]]];
trkPrec = MinMax[Flatten[Table[Precision /@ Values[trkT[c]], {c, cls10}]]];
sci[x_] := If[TrueQ[x == 0], "0", Module[{e = Floor[Log10[Abs[N[x]]]]}, ToString[NumberForm[N[x]/10.^e, {3, 2}]] <> "e" <> ToString[e]]];   (* 3 significant digits, for text *)
dig1[x_] := ToString[NumberForm[N[x], {5, 1}]];
clsTxt[c_] := c[[1]] <> " L" <> ToString[c[[2]]];
(* M2 (round 3): the accuracy record PER t, over the ten trk records at that t (all 90 are read and bound in S1): tolE, the smallest stored
   precision "prec", max errEst/|T|, the largest recorded precision loss maxLoss (the integrator's loss to cancellation in the curve evaluations,
   e8thimble.wl:159), the smallest working precision minus maxLoss, and, as INFORMATION for stage 3, max |Itail|/|T|.  Itail is the analytic tail
   of the thimble integral beyond the end of the polyline (e8thimble.wl:459), in the units of T, and T = the sum of the legs + Itail
   (e8thimble.wl:420-421; T = r["I"], trk e8thim-trk.wls:96), so about log10 |Itail|/|T| digits cancel in that sum at the fixed working
   precision; that loss is in neither errEst (e8thimble.wl:403) nor maxLoss (:159). *)
itRel[r_] := Abs[r["info"]["Itail"]]/Abs[r["T"]];
accPerT = Association[Table[t -> Module[{rs = Table[trkRec[c][t], {c, cls10}], im},
     im = Ordering[itRel /@ rs, -1][[1]];
     <|"n" -> Length[rs], "tolE" -> Union[#["tolE"] & /@ rs], "precMin" -> Min[#["prec"] & /@ rs], "maxErr" -> Max[Table[r["info"]["errEst"]/Abs[r["T"]], {r, rs}]],
      "maxLoss" -> Max[#["info"]["maxLoss"] & /@ rs], "precMinusLossMin" -> Min[#["prec"] - #["info"]["maxLoss"] & /@ rs],
      "maxItailRel" -> itRel[rs[[im]]], "maxItailClass" -> cls10[[im]], "log10MaxItailRel" -> N[Log10[itRel[rs[[im]]]]],
      "accepted" -> AllTrue[rs, TrueQ[#["info"]["errEst"] < 10^(3 - #["tolE"]) Max[1, #["info"]["scale"]]] &]|>], {t, tList}]];
erAll = Table[trkRec[p[[1]]][p[[2]]]["info"]["errEst"]/Abs[trkRec[p[[1]]][p[[2]]]["T"]], {p, ctPairs}]; imAll = Ordering[erAll, -1][[1]];
itAll = Table[itRel[trkRec[p[[1]]][p[[2]]]], {p, ctPairs}]; iiAll = Ordering[itAll, -1][[1]];
accAll = <|"n" -> Length[ctPairs], "tolE" -> Union[Flatten[Table[accPerT[t]["tolE"], {t, tList}]]], "prec" -> Union[Table[trkRec[p[[1]]][p[[2]]]["prec"], {p, ctPairs}]],
   "maxErr" -> erAll[[imAll]], "maxErrAt" -> ctPairs[[imAll]], "maxItailRel" -> itAll[[iiAll]], "maxItailAt" -> ctPairs[[iiAll]],
   "accepted" -> AllTrue[tList, TrueQ[accPerT[#]["accepted"]] &]|>;
Do[Module[{a = accPerT[t]}, Print["  INFO accuracy at t = ", ifm[t], " (its ten trk records): tolE ", a["tolE"], ";  stored precision (min) ", a["precMin"], ";  max errEst/|T| ", sci[a["maxErr"]],
    ";  max maxLoss ", dig1[a["maxLoss"]], " digits;  min (precision - maxLoss) ", dig1[a["precMinusLossMin"]], " digits;  max |Itail|/|T| ", sci[a["maxItailRel"]], " (", clsTxt[a["maxItailClass"]],
    "; log10 ", dig1[a["log10MaxItailRel"]], ": the digits that cancel in T = legs + Itail);  acceptance holds for all ten: ", a["accepted"]]], {t, tList}];
accLine = "the tracked and the ray thimbles were integrated with panel tolerance " <> tolTxt[Union[accRay["tolE"], accAll["tolE"]]] <>
   " (a panel is accepted when |I16 - I24| <= 10^-tolE x scale, scale = |I24| of the first panel; e8thimble.wl:400-401): tolE " <> ToString[accRay["tolE"]] <>
   " and working precision " <> ToString[accRay["prec"]] <> " in the " <> ToString[accRay["n"]] <> " ray-task records (t = 1/1000), tolE " <> ToString[accAll["tolE"]] <> " and precision " <>
   ToString[accAll["prec"]] <> " in the " <> ToString[accAll["n"]] <> " trk-task records (the ten classes at the nine t, all read here and bound to the collection in S1; the trk bundle README.txt:32 gives precision 60 + 5 ceil(t) + 30 digits and panel tolerance 1e-27 at every t); their recorded panel error sums errEst (sum over the accepted panels of |I16 - I24|, e8thimble.wl:403; the analytic tail Itail is not in it) are at most " <>
   sci[accRay["maxErr"]] <> " |T| (ray), " <> sci[accTrk["maxErr"]] <> " |T| (tracked, t = 1/1000) and " <> sci[accAll["maxErr"]] <> " |T| over all " <> ToString[accAll["n"]] <> " tracked records (" <>
   clsTxt[accAll["maxErrAt"][[1]]] <> " at t = " <> ifm[accAll["maxErrAt"][[2]]] <> "; per t in the INFO lines), and every result file required errEst < 1e-24 max(1, scale) (e8thim-drv.wl:40-41; trk e8thim-trk.wls:92-94; holds for all these records: " <>
   ToString[accRay["accepted"] && accAll["accepted"]] <> ").  The stored precision of T_trk (" <> dig1[trkPrec[[1]]] <> "-" <> dig1[trkPrec[[2]]] <> " digits) and of Pi_m(t) (" <>
   dig1[piPrec[[1]]] <> "-" <> dig1[piPrec[[2]]] <> " digits) is the working precision, NOT their accuracy (for example T = the legs + Itail, e8thimble.wl:420-421, with |Itail| up to " <> sci[accAll["maxItailRel"]] <>
   " |T| (" <> clsTxt[accAll["maxItailAt"][[1]]] <> " at t = " <> ifm[accAll["maxItailAt"][[2]]] <> "): about " <> dig1[Log10[accAll["maxItailRel"]]] <>
   " digits cancel in that sum, which neither errEst nor maxLoss contains); S1 measured tracked against ray thimbles at t = 1/1000 to " <> sci[s1Dev[[1]]] <> " .. " <> sci[s1Dev[[2]]] <>
   " (one library); nothing in S1.14 measures the accuracy at t > 1/1000 against an independent computation.";
Print["  INFO accuracy is not precision: ", accLine];
Print["  INFO: the mu-plane comparison is NOT DONE for E8 (user decision 13 Oct 2026: deferred; no E8 mu-plane data or code exists)."];

(* ====================================================================== OUTPUT ====================================================================== *)
(* M1 (round 3): the results are assembled here; endRun["complete"] (the last statement) writes them, with "verdict" and "script" in front, to
   data/e8-s114.m only if every check passed and every control was detected; otherwise it writes data/e8-s114.FAILED.m.  No check or control
   follows. *)
outData = <|"inputs" ->Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "signs" -> Normal[KeySortBy[signs, {colOf[#[[1]]], #[[2]]} &]],
   "signDetail" -> Join[Table[<|"class" -> r["class"], "task" -> r["task"], "dev" -> r["dev"], "prec" -> r["prec"], "s" -> r["sign"], "rootV" -> r["rootV"], "bv" -> r["bv"], "translate" -> False|>, {r, s1}],
     Table[<|"class" -> r["class"], "task" -> r["task"], "dev" -> r["dev"], "prec" -> r["prec"], "s" -> r["sign"], "rootV" -> r["rootV"], "bv" -> r["bv"], "translate" -> True, "base" -> r["base"], "D" -> r["D"]|>, {r, s2}]],
   "search" -> Association[Table[s["m"] -> <|"cluster" -> s["cluster"], "op" -> s["op"], "best" -> s["best"], "bestRes" -> s["bestRes"], "secondRes" -> s["secondRes"], "second" -> s["second"]|>, {s, search}]],
   "richardson" -> Association[Table[r["label"] -> {r["T0"], r["T1"]}, {r, rich}]],
   "partB" -> <|"dVal" -> dVal, "dJet" -> dJet|>,
   "Pi" -> piTab,
   "piSecondRoute" -> <|"tol" -> asmTol, "maxRelDev" -> Max[Flatten[asmDev]], "label1LevelRelation" -> Max[lab1Rel]|>,
   "accuracy" -> <|"ray" -> accRay, "trk" -> accTrk, "trkPerT" -> accPerT, "trkAll" -> accAll|>,
   "inputRoots" -> <|"TCWork" -> "the work/ folder (TCWORK-ROOT.txt) of the tree holding e8-s114.wls", "TCProj" -> "the parent of TCWork",
     "PROJ" -> "the project folder (argument 1)", "CLASSES" -> "the unpack of PROJ/" <> classTarRel <> " (sha256 " <> classTarSha <> ") with --strip-components=1 (argument 2)"|>,
   "notes" -> {"S1.14 (E8 Route 2, stage 1), e8-s114.wls; h = -1/50 - I; Pi_m(t) at t > 1/1000 are computed, not checked: no E8 mu-plane data, large-radius link O1 OPEN",
     "S2 fixes the translate signs; it is not an independent test of the level relation (follows from basis C2 and S1)",
     "S3 is a confirmation of op's exact R; the value equation is degenerate within a cluster, the separation rests on the 1-jet",
     "the mu-plane comparison is not done for E8 (user decision 13 Oct 2026: deferred)",
     "t after the last class event: " <> ToString[afterClass, InputForm] <> "; after the last same-argument event: " <> ToString[afterSame, InputForm],
     "accuracy vs precision: " <> accLine,
     "Pi_m(t) at all nine t equals the second route (R(q) U(t))_m with op's exact R(q) and U_L(t) = Sign[rootV] q^(k0 - k) T_trk(L, k; t) to 1e-50 relative: bookkeeping of the assembly (both routes use the same tracked values), not an independent check of the values",
     "inputs: root + path relative to it (roots in inputRoots), with the SHA-256 found at run time (equal to the pinned one, else the script stops)",
     "verdict and script (round 3): this file is written only when every check passed and every control was detected, after the last check and control (the verdict is final); a failing run writes data/e8-s114.FAILED.m instead and leaves this file as it was; script = the path relative to TCProj and the SHA-256 of the script file that was run (First[$ScriptCommandLine], the original file, not tc-launch's temporary copy)",
     "trk task records (round 3): all 90 (the ten classes at the nine t) are pinned and bound to the collection (kind, label, level, t, h, d, not TEST, classSHA256, T exactly, the acceptance errEst < 1e-24 max(1, scale)); the trk folder holds exactly them and the bundle's selftest record e8thim-trk-5-L0-p1_10000.m (task 0); accuracy per t in accuracy/trkPerT, over all 90 in accuracy/trkAll"}|>;
endRun["complete"];
