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
pkgE8`flags = <|"tree" -> "", "vrel" -> "", "verblogs" -> False, "allverb" -> True|>;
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
(* check-c1.wls root=DIR -- THE CHECK JOB of the Stanage bundle e8-lr-c1 (workflow lr8c1, E8 Iritani form, stage 3, C1; agent c1-bundle,
   15 Oct 2026).  Run by check.sbatch after the array job (--dependency=afterany), through run-guarded.sh and tc-launch.wls; no kernel work
   beyond reading files.  No corner of C1 is PENDING-STANAGE, so the bundle has no assembly job: this script verifies the outputs of the
   tasks of tasks.tsv against their expected verdicts and pins, and writes the verdict.
   K0  the bundle's task code and inputs have their frozen sha256: tasks/levi-S3/levi-S3.wls cbd952ba (c1-pre), data/e8-levi-3.m f28d8e18
       and data/e8-levi-4.m f87586e3 (agent lr, = LR8/a1 REPORT section 1), data/e8-group-data.m 4a106673 (the project's); tasks.tsv is well
       formed (5 fields, unique ids and names, expect PASS or CONTROL, the orbit column = the orbit= argument, control=skip exactly in the
       CONTROL tasks) and holds the task levi-S3 (orbit 3, PASS).
   K1  SELF-TEST of the predicates (controls): for i = 3, 4 the expected record and log of a PASS task and of a CONTROL task are ACCEPTED,
       and every listed mutation of them is REJECTED (a predicate that accepted a wrong record would make K2 vacuous).
   K2  per task.  PASS (levi-S3 = THE TASK; levi-S4 = the regression on an identity LR8/a1 proved): results/<name>/out/levi-S<i>-result.m
       has identity -> True, control "none", the expected numbers of monomials (12134; 3855), orbit terms = expanded terms = |W omega_i|
       (483840; 241920), swell (59082082; 6829475), leviSha, groupSha and scriptSha; its log logs/<name>.log has ALL CHECKS PASSED, the two
       "PASS  L2:" lines, "difference: 0", the script's sha256, no FAIL line and no launcher-limit line.  CONTROL (block 2 deliberately
       skipped): ...-result-CONTROL.m with identity -> False and control "skip", its log SOME CHECKS FAILED, the tagged line "FAIL  L2: S_i
       ... [CONTROL RUN: one block skipped; this check MUST FAIL]", a nonzero difference, no FAIL line other than the L2 ones.
       The expected numbers are those of c1-pre's runs (S_3: the pilot log's monomial and swell counts; S_4: the full validation run) and the
       orbit sizes |W(E8)| / |W(Levi)| = 696729600/1440 and 696729600/2880.
   Writes OUT/VERDICT.txt (one line) and OUT/check-c1.m (per task: status, sha256 of the result and the log, time, memory, machine).
   Exit 0 = VERIFIED (every task as expected and every check and control passed), 1 = NOT VERIFIED or NOT COMPLETE.
   ARGUMENTS: root=DIR (the bundle directory; default the folder of this script); out=DIR (where the two files go; default DIR/results; a
   re-check of a copied-back run on the desktop passes out= so that the cluster's own verdict files are not overwritten).  None starts
   with "-". *)
$HistoryLength = 0;
T0 = AbsoluteTime[];
kv = Association[Map[Module[{p = StringSplit[#, "=", 2]}, If[Length[p] == 2, p[[1]] -> p[[2]], # -> "yes"]] &, Rest[$ScriptCommandLine]]];
scriptPath = ExpandFileName[First[$ScriptCommandLine]];
slash[s_String] := StringReplace[s, "\\" -> "/"];
root = slash[Lookup[kv, "root", DirectoryName[scriptPath]]];
While[StringLength[root] > 1 && StringEndsQ[root, "/"], root = StringDrop[root, -1]];
nPass = 0; nFail = 0; nCtl = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
(* a control: the predicate applied to a WRONG record or log must give False *)
ctl[l_, accepted_] := Module[{rej = (accepted === False)}, nCtl++; If[rej, nPass++, nFail++]; Print[If[rej, "PASS  control rejected: ", "FAIL  control NOT rejected: "], l]; rej];
sha[f_] := If[StringQ[f] && Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
readLines[f_] := If[StringQ[f] && Global`pkgFileExistsQ[f], StringSplit[StringReplace[Global`pkgImport[f, "Text"], "\r\n" -> "\n"], "\n"], Missing["NoFile"]];
rel[f_] := StringReplace[f, root <> "/" -> ""];
Print["check-c1.wls   ", DateString[], "   ", $Version, "   machine ", $MachineName];
Print["  script ", scriptPath, "   sha256 ", sha[scriptPath]];
Print["  bundle root ", root];

(* ---------------- the pins ---------------- *)
scriptShaX = "cbd952bac8a7c3544bf65908db654034787fbb5dc13df27138bc7374001ba13a";
groupShaX = "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550";
leviShaX = <|3 -> "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", 4 -> "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"|>;
expX = <|3 -> <|"monomials" -> 12134, "orbitSize" -> 483840, "swell" -> 59082082|>, 4 -> <|"monomials" -> 3855, "orbitSize" -> 241920, "swell" -> 6829475|>|>;
other[i_] := 7 - i;
taskDir = root <> "/tasks/levi-S3";

(* ---------------- K0: code, inputs, tasks.tsv ---------------- *)
chk["K0: the orbit sizes are |W(E8)|/|W(A2+A4+A1)| = 483840 (omega_3) and |W(E8)|/|W(A4+A3)| = 241920 (omega_4)",
  696729600/(6*120*2) == expX[3]["orbitSize"] && 696729600/(120*24) == expX[4]["orbitSize"]];
chk["K0: tasks/levi-S3/levi-S3.wls is the frozen task script (sha256 cbd952ba...)", sha[taskDir <> "/levi-S3.wls"] === scriptShaX];
chk["K0: tasks/levi-S3/data/e8-group-data.m is the project's file (sha256 4a106673...)", sha[taskDir <> "/data/e8-group-data.m"] === groupShaX];
Scan[chk["K0: tasks/levi-S3/data/e8-levi-" <> ToString[#] <> ".m is agent lr's file (sha256 " <> StringTake[leviShaX[#], 8] <> "...)",
    sha[taskDir <> "/data/e8-levi-" <> ToString[#] <> ".m"] === leviShaX[#]] &, {3, 4}];
tsv = readLines[root <> "/tasks.tsv"];
rows = If[ListQ[tsv], Select[tsv, StringLength[StringTrim[#]] > 0 && ! StringStartsQ[#, "#"] &], {}];
tasks = StringSplit[#, "\t"] & /@ rows;
okTsv = chk["K0: tasks.tsv has " <> ToString[Length[tasks]] <> " task line(s), each with 5 tab-separated fields", Length[tasks] >= 1 && AllTrue[tasks, Length[#] == 5 &]];
If[! okTsv, tasks = {}];
tIds = tasks[[All, 1]]; tNames = tasks[[All, 2]]; tOrb = Quiet[ToExpression /@ tasks[[All, 3]]]; tExp = tasks[[All, 4]];
tArgs = StringSplit[#, ","] & /@ tasks[[All, 5]];
chk["K0: the task ids and the task names are unique", DuplicateFreeQ[tIds] && DuplicateFreeQ[tNames]];
rowOK[k_] := MemberQ[{3, 4}, tOrb[[k]]] && MemberQ[{"PASS", "CONTROL"}, tExp[[k]]] && Count[tArgs[[k]], "orbit=" <> ToString[tOrb[[k]]]] == 1 &&
   Count[tArgs[[k]], s_String /; StringStartsQ[s, "orbit="]] == 1 &&
   If[tExp[[k]] === "CONTROL", Count[tArgs[[k]], "control=skip"] == 1, Count[tArgs[[k]], s_String /; StringStartsQ[s, "control="]] == 0] &&
   Count[tArgs[[k]], s_String /; StringStartsQ[s, "limit=" | "stopAfter=" | "datadir=" | "outdir=" | "ckptdir=" | "budget="]] == 0;
chk["K0: every task: orbit 3 or 4 (= its orbit= argument), expect PASS or CONTROL, control=skip exactly in the CONTROL tasks, no limit=, stopAfter= or path argument",
  Length[tasks] >= 1 && AllTrue[Range[Length[tasks]], rowOK]];
chk["K0: tasks.tsv holds THE TASK levi-S3 (orbit 3, PASS)", MemberQ[Transpose[{tNames, tOrb, tExp}], {"levi-S3", 3, "PASS"}]];

(* ---------------- the predicates ---------------- *)
l2a[i_] := "L2: S_" <> ToString[i] <> "(Q, w) = s_" <> ToString[i] <> " + R_" <> ToString[i] <> " EXACTLY as Laurent polynomials";
l2b[i_] := "L2: the expanded Levi form has exactly the orbit's terms (" <> ToString[expX[i]["orbitSize"]] <> ")";
ctlTag = "[CONTROL RUN: one block skipped; this check MUST FAIL]";
nStart[lines_, p_] := Count[lines, s_String /; StringStartsQ[s, p]];
isFail[s_String] := StringStartsQ[s, "FAIL  "];
limitLine[lines_] := AnyTrue[lines, StringStartsQ[#, "[tc-launch] HARD TIME LIMIT" | "[tc-launch] MEMORY LIMIT" | "[tc-launch] ABNORMAL END"] &];
recCommon[r_, i_] := AssociationQ[r] && r["orbit"] === i && r["monomials"] === expX[i]["monomials"] && r["orbitTerms"] === expX[i]["orbitSize"] &&
   r["swell"] === expX[i]["swell"] && r["leviSha"] === leviShaX[i] && r["groupSha"] === groupShaX && r["scriptSha"] === scriptShaX;
passRecOK[r_, i_] := TrueQ[recCommon[r, i] && r["identity"] === True && r["control"] === "none" && r["expandedTerms"] === expX[i]["orbitSize"]];
ctlRecOK[r_, i_] := TrueQ[recCommon[r, i] && r["identity"] === False && r["control"] === "skip" && IntegerQ[r["expandedTerms"]]];
logCommon[lines_] := ListQ[lines] && AnyTrue[lines, StringContainsQ[#, "sha256 " <> scriptShaX] &] && ! limitLine[lines];
passLogOK[lines_, i_] := TrueQ[logCommon[lines] && nStart[lines, "ALL CHECKS PASSED"] == 1 && nStart[lines, "SOME CHECKS FAILED"] == 0 &&
    Count[lines, s_String /; isFail[s]] == 0 && nStart[lines, "PASS  " <> l2a[i]] == 1 && Count[lines, "PASS  " <> l2b[i]] == 1 &&
    nStart[lines, "  difference: 0  ("] == 1];
ctlLogOK[lines_, i_] := TrueQ[logCommon[lines] && nStart[lines, "SOME CHECKS FAILED"] == 1 && nStart[lines, "ALL CHECKS PASSED"] == 0 &&
    Count[lines, s_String /; StringStartsQ[s, "FAIL  " <> l2a[i]] && StringEndsQ[s, ctlTag]] == 1 && nStart[lines, "PASS  " <> l2a[i]] == 0 &&
    Count[lines, s_String /; isFail[s] && ! StringStartsQ[s, "FAIL  L2: "]] == 0 &&
    nStart[lines, "  difference: "] == 1 && nStart[lines, "  difference: 0  ("] == 0];

(* ---------------- K1: self-test of the predicates (the expected record and log of each kind; mutations that must be rejected) ---------------- *)
idealRes[i_, kind_] := <|"orbit" -> i, "identity" -> (kind === "PASS"), "control" -> If[kind === "PASS", "none", "skip"],
   "monomials" -> expX[i]["monomials"], "orbitTerms" -> expX[i]["orbitSize"],
   "expandedTerms" -> If[kind === "PASS", expX[i]["orbitSize"], expX[i]["orbitSize"] + 11433], "swell" -> expX[i]["swell"],
   "leviSha" -> leviShaX[i], "groupSha" -> groupShaX, "scriptSha" -> scriptShaX|>;
idealLog[i_, "PASS"] := {"[tc-launch] running levi-S3.wls with args {orbit=" <> ToString[i] <> "} under a hard limit of 6000 s",
   "  script /b/tasks/levi-S3/levi-S3.wls   sha256 " <> scriptShaX, "PASS  input e8-levi-" <> ToString[i] <> ".m is agent lr's file",
   "  difference: 0  (2.1 s)",
   "PASS  " <> l2a[i] <> " in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all " <> ToString[expX[i]["monomials"]] <> " monomials)",
   "PASS  " <> l2b[i], "", "=== SUMMARY  checks: 7 passed, 0 failed", "ALL CHECKS PASSED"};
idealLog[i_, "CONTROL"] := {"[tc-launch] running levi-S3.wls with args {orbit=" <> ToString[i] <> ", control=skip} under a hard limit of 6000 s",
   "  script /b/tasks/levi-S3/levi-S3.wls   sha256 " <> scriptShaX, "  CONTROL: block 2 (monomials 276..434) deliberately SKIPPED",
   "  difference: 31453 terms, e.g. -480*Qv[1]^4*wv[1]  (2.8 s)",
   "FAIL  " <> l2a[i] <> " in w_1..w_8 over Z[Q_1..Q_8] (full expansion of all " <> ToString[expX[i]["monomials"]] <> " monomials)  " <> ctlTag,
   "FAIL  " <> l2b[i] <> "  [CONTROL RUN: MUST FAIL]", "", "=== SUMMARY  checks: 5 passed, 2 failed", "SOME CHECKS FAILED"};
otherSha = StringReplace[scriptShaX, "c" -> "d"];
Print["K1: self-test of the predicates"];
Do[Module[{R = idealRes[i, "PASS"], L = idealLog[i, "PASS"], RC = idealRes[i, "CONTROL"], LC = idealLog[i, "CONTROL"], si = ToString[i]},
   chk["K1: S_" <> si <> ": the expected PASS record and log are ACCEPTED", passRecOK[R, i] && passLogOK[L, i]];
   chk["K1: S_" <> si <> ": the expected CONTROL record and log are ACCEPTED", ctlRecOK[RC, i] && ctlLogOK[LC, i]];
   ctl["S_" <> si <> " PASS record with identity -> False", passRecOK[Append[R, "identity" -> False], i]];
   ctl["S_" <> si <> " PASS record with identity -> \"True\" (a string)", passRecOK[Append[R, "identity" -> "True"], i]];
   ctl["S_" <> si <> " PASS record of another script (scriptSha)", passRecOK[Append[R, "scriptSha" -> otherSha], i]];
   ctl["S_" <> si <> " PASS record with the other orbit's Levi file (leviSha)", passRecOK[Append[R, "leviSha" -> leviShaX[other[i]]], i]];
   ctl["S_" <> si <> " PASS record with another group file (groupSha)", passRecOK[Append[R, "groupSha" -> otherSha], i]];
   ctl["S_" <> si <> " PASS record with swell + 1", passRecOK[Append[R, "swell" -> R["swell"] + 1], i]];
   ctl["S_" <> si <> " PASS record with monomials - 1", passRecOK[Append[R, "monomials" -> R["monomials"] - 1], i]];
   ctl["S_" <> si <> " PASS record with expandedTerms - 1", passRecOK[Append[R, "expandedTerms" -> R["expandedTerms"] - 1], i]];
   ctl["S_" <> si <> " PASS record with orbitTerms + 1", passRecOK[Append[R, "orbitTerms" -> R["orbitTerms"] + 1], i]];
   ctl["S_" <> si <> " PASS record of the other orbit", passRecOK[Append[R, "orbit" -> other[i]], i]];
   ctl["S_" <> si <> " PASS record of a control run (control skip)", passRecOK[Append[R, "control" -> "skip"], i]];
   ctl["S_" <> si <> " PASS record without the identity field", passRecOK[KeyDrop[R, "identity"], i]];
   ctl["S_" <> si <> " PASS log without ALL CHECKS PASSED", passLogOK[DeleteCases[L, "ALL CHECKS PASSED"], i]];
   ctl["S_" <> si <> " PASS log with a FAIL line", passLogOK[Append[L, "FAIL  the orbit of omega_" <> si <> " has the orbit size"], i]];
   ctl["S_" <> si <> " PASS log with SOME CHECKS FAILED", passLogOK[Append[L, "SOME CHECKS FAILED"], i]];
   ctl["S_" <> si <> " PASS log without the identity PASS line", passLogOK[Select[L, ! StringStartsQ[#, "PASS  " <> l2a[i]] &], i]];
   ctl["S_" <> si <> " PASS log without the term-count PASS line", passLogOK[DeleteCases[L, "PASS  " <> l2b[i]], i]];
   ctl["S_" <> si <> " PASS log without 'difference: 0'", passLogOK[Select[L, ! StringStartsQ[#, "  difference: "] &], i]];
   ctl["S_" <> si <> " PASS log with a nonzero difference", passLogOK[StringReplace[L, "  difference: 0  (" -> "  difference: 12 terms, e.g. x  ("], i]];
   ctl["S_" <> si <> " PASS log of another script (sha256)", passLogOK[StringReplace[L, scriptShaX -> otherSha], i]];
   ctl["S_" <> si <> " PASS log with the launcher's HARD TIME LIMIT line", passLogOK[Append[L, "[tc-launch] HARD TIME LIMIT of 6000 s reached: evaluation aborted"], i]];
   ctl["S_" <> si <> " PASS log judged as the other orbit's", passLogOK[L, other[i]]];
   ctl["S_" <> si <> " PASS log that is missing", passLogOK[Missing["NoFile"], i]];
   ctl["S_" <> si <> " CONTROL record with identity -> True (the skipped block not detected)", ctlRecOK[Append[RC, "identity" -> True], i]];
   ctl["S_" <> si <> " CONTROL record of a normal run (control none)", ctlRecOK[Append[RC, "control" -> "none"], i]];
   ctl["S_" <> si <> " CONTROL record of another script", ctlRecOK[Append[RC, "scriptSha" -> otherSha], i]];
   ctl["S_" <> si <> " CONTROL log with ALL CHECKS PASSED", ctlLogOK[Append[DeleteCases[LC, "SOME CHECKS FAILED"], "ALL CHECKS PASSED"], i]];
   ctl["S_" <> si <> " CONTROL log whose identity line PASSED", ctlLogOK[StringReplace[LC, "FAIL  " <> l2a[i] -> "PASS  " <> l2a[i]], i]];
   ctl["S_" <> si <> " CONTROL log without the control tag", ctlLogOK[StringReplace[LC, "  " <> ctlTag -> ""], i]];
   ctl["S_" <> si <> " CONTROL log with another FAIL (an input sha256)", ctlLogOK[Append[LC, "FAIL  input e8-levi-" <> si <> ".m is agent lr's file"], i]];
   ctl["S_" <> si <> " CONTROL log with 'difference: 0'", ctlLogOK[StringReplace[LC, StartOfString ~~ "  difference: " ~~ __ -> "  difference: 0  (2.8 s)"], i]];
   ctl["S_" <> si <> " CONTROL log of the launcher's MEMORY LIMIT", ctlLogOK[Append[LC, "[tc-launch] MEMORY LIMIT reached: evaluation aborted"], i]]],
  {i, {3, 4}}];

(* ---------------- K2: the tasks' outputs ---------------- *)
lastState[lines_] := Which[! ListQ[lines], "no log", limitLine[lines], "stopped by the launcher (" <> First[Select[lines, StringStartsQ[#, "[tc-launch] "] &][[-1 ;;]]] <> ")",
   nStart[lines, "BUDGET REACHED"] > 0, "soft budget reached, checkpoint written: resume", nStart[lines, "PILOT DONE"] > 0, "a pilot run (limit=)",
   nStart[lines, "TEST STOP"] > 0, "a test stop (stopAfter=)", nStart[lines, "SOME CHECKS FAILED"] > 0, "SOME CHECKS FAILED",
   nStart[lines, "ALL CHECKS PASSED"] > 0, "ALL CHECKS PASSED", True, "no end line: running, or ended early"];
status = <||>; info = <||>;
Print["K2: the tasks' outputs"];
Do[Module[{nm = tNames[[k]], i = tOrb[[k]], ex = tExp[[k]], resF, logF, r, L, okR, okL, st, ok},
   resF = root <> "/results/" <> nm <> "/out/levi-S" <> ToString[i] <> "-result" <> If[ex === "CONTROL", "-CONTROL", ""] <> ".m";
   logF = root <> "/logs/" <> nm <> ".log";
   r = If[Global`pkgFileExistsQ[resF], Quiet[Global`pkgGet[resF]], Missing["NoFile"]];
   L = readLines[logF];
   If[ex === "PASS", okR = passRecOK[r, i]; okL = passLogOK[L, i], okR = ctlRecOK[r, i]; okL = ctlLogOK[L, i]];
   ok = okR && okL;
   st = Which[ok, If[ex === "PASS", "PASSED", "FAILED AS REQUIRED"], ! Global`pkgFileExistsQ[logF], "MISSING (no log: not run)",
     ! Global`pkgFileExistsQ[resF], "NOT COMPLETE (" <> lastState[L] <> ")", True,
     "UNEXPECTED (result " <> If[okR, "as expected", "NOT as expected"] <> ", log " <> If[okL, "as expected", "NOT as expected: " <> lastState[L]] <> ")"];
   status[nm] = st;
   chk["K2: task " <> nm <> " (S_" <> ToString[i] <> ", expect " <> ex <> "): " <> st <> If[ok, "", "  [result " <> rel[resF] <> ", log " <> rel[logF] <> "]"], ok];
   If[ok && ex === "PASS", ctl["the real record of " <> nm <> " with identity -> False", passRecOK[Append[r, "identity" -> False], i]];
     ctl["the real log of " <> nm <> " with a FAIL line added", passLogOK[Append[L, "FAIL  added"], i]]];
   If[ok && ex === "CONTROL", ctl["the real record of " <> nm <> " with identity -> True", ctlRecOK[Append[r, "identity" -> True], i]]];
   If[AssociationQ[r], Print["  INFO  ", nm, ": ", KeyTake[r, {"identity", "control", "monomials", "orbitTerms", "expandedTerms", "swell", "peakPartialTerms"}],
     ";  this run ", Round[r["secondsThisRun"], 0.1], " s (expansion ", Round[r["expansionSecondsThisRun"], 0.1], " s, orbit sum ", Round[r["orbitSumSeconds"], 0.1],
     " s, comparison ", Round[r["compareSeconds"], 0.1], " s), earlier runs ", Round[r["secondsEarlierRuns"], 0.1], " s, max memory ", r["maxMemMB"], " MB, ",
     Length[r["checkpoints"]], " checkpoint(s), ", r["version"], ", ", r["machine"], ", monHash ", StringTake[ToString[r["monHash"]], UpTo[16]], "..."]];
   info[nm] = <|"orbit" -> i, "expect" -> ex, "status" -> st, "ok" -> ok, "result" -> rel[resF], "resultSha" -> sha[resF], "log" -> rel[logF], "logSha" -> sha[logF],
     "seconds" -> If[AssociationQ[r], r["secondsThisRun"] + r["secondsEarlierRuns"], Missing[]], "maxMemMB" -> If[AssociationQ[r], r["maxMemMB"], Missing[]],
     "machine" -> If[AssociationQ[r], r["machine"], Missing[]], "version" -> If[AssociationQ[r], r["version"], Missing[]]|>],
  {k, Length[tasks]}];

(* ---------------- the verdict ---------------- *)
mainOK = TrueQ[Lookup[status, "levi-S3", ""] === "PASSED"];
allOK = Length[tasks] >= 1 && AllTrue[Values[info], TrueQ[#["ok"]] &] && nFail == 0;
complete = Length[tasks] >= 1 && ! AnyTrue[Values[status], StringStartsQ[#, "MISSING" | "NOT COMPLETE"] &];
taskList = StringRiffle[KeyValueMap[#1 <> " " <> #2 &, status], "; "];
verdict = Which[
   allOK, "VERIFIED  e8-lr-c1: S_3(Q, w) = w3 + R_3 PROVED by full expansion (task levi-S3: identity True, " <> ToString[expX[3]["monomials"]] <>
     " monomials, " <> ToString[expX[3]["orbitSize"]] <> " terms = the orbit's, swell " <> ToString[expX[3]["swell"]] <> "; script cbd952ba, Levi f28d8e18, group 4a106673; " <>
     "levi-S3-result.m sha256 " <> info["levi-S3"]["resultSha"] <> ", logs/levi-S3.log sha256 " <> info["levi-S3"]["logSha"] <> ").  Tasks: " <> taskList,
   ! complete, "NOT COMPLETE  e8-lr-c1: " <> If[mainOK, "levi-S3 PASSED (the S_3 identity is proved by that run), but not every task has run: ",
      "S_3 identity NOT yet established: "] <> taskList <> ".  Resume: bash resume.sh",
   True, "NOT VERIFIED  e8-lr-c1: " <> If[mainOK, "levi-S3 PASSED (the S_3 identity is proved by that run), but not everything is as expected: ",
      "S_3 identity NOT established: "] <> taskList <>
     If[nFail > 0, ";  " <> ToString[nFail] <> " FAIL line(s) in logs/check-c1.log", ""]];
Print[""]; Print["  VERDICT  ", verdict];
outDir = slash[Lookup[kv, "out", root <> "/results"]];
While[StringLength[outDir] > 1 && StringEndsQ[outDir, "/"], outDir = StringDrop[outDir, -1]];
If[! Global`pkgDirectoryQ[outDir], Global`pkgCreateDirectory[outDir, CreateIntermediateDirectories -> True]];
Global`pkgExport[outDir <> "/VERDICT.txt", verdict <> "\n", "Text"];
Global`pkgPut[<|"verdict" -> verdict, "verified" -> allOK, "s3IdentityProved" -> mainOK, "tasks" -> info, "checks" -> <|"passed" -> nPass, "failed" -> nFail, "controls" -> nCtl|>,
    "pins" -> <|"scriptSha" -> scriptShaX, "groupSha" -> groupShaX, "leviSha" -> leviShaX|>, "checkScriptSha" -> sha[scriptPath],
    "root" -> root, "date" -> DateString[], "version" -> $Version, "machine" -> $MachineName|>, outDir <> "/check-c1.m"];
Print["  wrote ", outDir, "/VERDICT.txt and ", outDir, "/check-c1.m"];
Print[""]; Print["=== SUMMARY  checks: ", nPass, " passed (", nCtl, " of them controls), ", nFail, " failed;  ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && allOK, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
