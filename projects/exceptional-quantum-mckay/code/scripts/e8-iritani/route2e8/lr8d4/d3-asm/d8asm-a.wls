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
Global`pkgVerbatim = {"route2e8/lr8/a1/data/e8-corner-series-E5nE6_E6nE7_p7_p8.m", "route2e8/lr8/a1/data/e8-corner-series-Cminus_Cplus_E2nE1_p1_E4nE5.m", "route2e8/lr8/p1/data/e8-xijets.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/v-kraw/data/kraw-squares.m", "route2e8/lr8c1/v-kraw2/data/kr2e8-containment.m", "route2e8/lr8d4/d12/data/d12-a.m", "route2e8/lr8d4/d12/data/d12.m", "route2e8/lr8d5/w5-rep/data/rep.m", "route2e8/lr8m6/m6-K/data/K.m", "route2e8/lr8m6/m6-K/data/K-main.m", "route2e8/lr8m6/m6-K/data/K-det.m", "route2e8/lr8m6/m6-K/data/K-iso.m", "project/cluster/e8-track-final/", "project/cluster/e8-lr-c1/results/check-c1.m", "project/cluster/e8-lr-c1/results/OUTPUT-SHA256SUMS.txt", "project/cluster/e8-lr-c1/results/levi-S3/", "project/cluster/e8-lr-c1/results/levi-S3-ctl/", "project/cluster/e8-lr-c1/results/levi-S4-ctl/", "route2e8/lr8/a1/data/a1-levi-7-1-6-8.m", "route2e8/lr8/a1/data/a1-levi-5-2-4.m", "project/cluster/e8-lr-c1/results/VERDICT.txt", "route2e8/lr8c23/c3-one/data/s8-cert-A-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-A-p3of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p1of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p2of3.m", "route2e8/lr8c23/c3-one/data/s8-cert-B-p3of3.m", "route2e8/lr8c23/c2-link/logs/verdict-recheck.txt", "route2e8/lr8c23/c2-link/logs/verdict-recheck-ctl.txt", "route2e8/s0/lr/data/e8-levi-1.m", "route2e8/s0/lr/data/e8-levi-2.m", "route2e8/s0/lr/data/e8-levi-3.m", "route2e8/s0/lr/data/e8-levi-4.m", "route2e8/s0/lr/data/e8-levi-5.m", "route2e8/s0/lr/data/e8-levi-6.m", "route2e8/s0/lr/data/e8-levi-7.m", "route2e8/s0/lr/data/e8-levi-8.m", "route2e8/lr8/a1/e8-corners.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m", "route2e8/lr8c1/c1-node/data/enc-Cminus.m", "route2e8/lr8c1/c1-node/data/enc-Cplus.m", "route2e8/lr8c1/c1-cub/data/enc-E2E1.m", "route2e8/lr8c1/c1-cub/data/enc-p1.m", "route2e8/lr8c1/c1-cub/data/enc-p8.m", "route2e8/lr8c1/c1-quint/data/enc-E4E5.m", "route2e8/lr8c1/c1-quint/data/enc-E5E6.m", "route2e8/lr8c1/c1-a3/data/enc-E6E7.m", "route2e8/lr8c1/c1-a4/data/enc-p7.m"};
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
(* d8asm-a.wls -- agent d3-asm (E8 large radius, stage 3, stage D part 1, workflow 4 = lr8d4): THE ASSEMBLY CERTIFICATE (exact).
   Reads the data files of record of d12, d3-node, d3-cub, d3-quint, d3-a3, d3-a4, the agents' sha256 lists and logs of record, the reruns of
   the reviewer v-ver (its byte copies and its rerun record) and the corner table LR8/a1/e8-corners.m, and checks in exact rational
   arithmetic (no floating-point number enters a decision):
     A0  the files of record: the pinned sha256 of every input on P (unchanged since before workflow 4), of every file in the agents' sha256
         lists, of the data files of record and of the scripts named in their "scripts" fields; no chart PENDING-STANAGE;
     A1  the binding of every data file of record to a passing run of its frozen script (v-att F1), and of the inputs of d8n-b, d3qi-b (F2);
     A2  the conventions (Q_k, x_3, r, arg r = pi/20) and the corner data (levels, labels, scales, offsets, own rates, first corrections,
         colliding pairs) against the corner table;
     A3  t_D = 8 and the constants standing for e^{-t_D/2};
     A4  the ranges in one normalised table (pointwise; usable = pointwise shrunk by 1/(2 t_D) = 1/16), the t-independent bounds, the
         certified validity maxima against their thresholds (the table of Lemma D3-L; v-att F10);
     A5  the absolute level intervals of all charts;
     A6  compatibility: the node chart, the upper root and the corner charts describe one sheet;
     A7  coverage of each arm from the region of C upwards, and the exact uncovered set of the quintic arm (the band 203 -> 206);
     A8  the threshold forms: t-uniform consequences at fixed levels (grid 1/64), and the t from which each region is non-empty (v-att F5);
     A9  the admissible windows of the split points S_0 .. S_6 and of the handovers (constraints on the split set S of workflow 5);
     A10 d12 (D1-D2) against the corner data;
     A11 the final logs of the six agents and of v-ver's reruns.
   Every check has a control that must fail.  Read only: P, the agent folders, v-ver's folder.  Writes only data/d8asm-a.m in this folder.
   If a chart's data file had a status other than CERTIFIED-LOCAL (e.g. PENDING-STANAGE), it would be dropped from the coverage and the
   windows (certQ below) and listed in A0; the script then runs unchanged on the returned files (their pins in A0 to be updated). *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
wf4 = StringReplace[Global`pkgParentDirectory[myDir], "\\" -> "/"] <> "/";
Global`pkgGet[myDir <> "d8asm-lib.wl"];
Print["d8asm-a.wls  ", DateString[], "   ", $Version, "   (exact assembly certificate; workflow 4 = lr8d4)"];
Print["  sha256 of this script ", sha[ExpandFileName[First[$ScriptCommandLine]]], ";  of d8asm-lib.wl ", sha[myDir <> "d8asm-lib.wl"]];
ddE8 = {2, 1, 1, 2, 1, 1, 1, 3}; levC = 199; tD = 8; cm = 1/(2 tD);
asmRec = <||>;

(* ======================================================================================================== *)
section["A0  the files of record and their sha256"];
pIn = <|
   "group" -> {"/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "levi1" -> {"/work/route2e8/s0/lr/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "levi2" -> {"/work/route2e8/s0/lr/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "levi3" -> {"/work/route2e8/s0/lr/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "levi4" -> {"/work/route2e8/s0/lr/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "levi5" -> {"/work/route2e8/s0/lr/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "levi6" -> {"/work/route2e8/s0/lr/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "levi7" -> {"/work/route2e8/s0/lr/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "levi8" -> {"/work/route2e8/s0/lr/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   "corners" -> {"/work/route2e8/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "c1record" -> {"/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m", "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d"},
   "c1compact" -> {"/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-compact-t5.m", "120d2e875323eeb9035d3cbdc3c3d5ba03edf321b32a76b819327764b1e82d62"},
   "encCminus" -> {"/work/route2e8/lr8c1/c1-node/data/enc-Cminus.m", "95fa41bf4938942bd1a2dc630a6ffeb13576943356c7bfda19950a472496095c"},
   "encCplus" -> {"/work/route2e8/lr8c1/c1-node/data/enc-Cplus.m", "630d44705df20a434e3b12950c8d0829390228bd1290c8f17d0258cadd23bd33"},
   "encE2E1" -> {"/work/route2e8/lr8c1/c1-cub/data/enc-E2E1.m", "a6d4df1e"},
   "encp1" -> {"/work/route2e8/lr8c1/c1-cub/data/enc-p1.m", "c4b69da7"},
   "encp8" -> {"/work/route2e8/lr8c1/c1-cub/data/enc-p8.m", "66daf3b8"},
   "encE4E5" -> {"/work/route2e8/lr8c1/c1-quint/data/enc-E4E5.m", "a9630c0b"},
   "encE5E6" -> {"/work/route2e8/lr8c1/c1-quint/data/enc-E5E6.m", "67e5e9d3"},
   "encE6E7" -> {"/work/route2e8/lr8c1/c1-a3/data/enc-E6E7.m", "71a3cd7a2dd8ced5c125f9fa1d9dabf086dea0bec3e0020a0cacc8473bd9e304"},
   "encp7" -> {"/work/route2e8/lr8c1/c1-a4/data/enc-p7.m", "01ea2293ec369ab64b7c0dcac001d1604afea655901af604ad2496fe74a946dc"}|>;
pInSha = Association[KeyValueMap[#1 -> sha[projDir <> #2[[1]]] &, pIn]];
Do[Print["  ", StringPadRight[k, 10], " ", StringPadRight[pIn[k][[1]], 66], " ", pInSha[k]], {k, Keys[pIn]}];
chk["A0: the 21 inputs on P read by the chart agents have their pinned sha256 (full hashes; for the five C1 files the agents quote by 8-digit prefix, the prefix)",
  AllTrue[Keys[pIn], StringStartsQ[pInSha[#], pIn[#][[2]]] &]];
ctrl["A0: the pin test rejects a pin with one hex digit changed (levi3 f28d8e18 -> f28d8e19)", ! StringStartsQ[pInSha["levi3"], "f28d8e19"]];
mtime[f_] := AbsoluteTime[Global`pkgFileDate[f, "Modification"]];
tWF4 = AbsoluteTime[{2026, 10, 16, 3, 50, 0}];
oldIn = Select[Keys[pIn], mtime[projDir <> pIn[#][[1]]] >= tWF4 &];
Print["  latest modification time among the P inputs: ", DateString[Max[mtime[projDir <> #[[1]]] & /@ Values[pIn]]], "  (workflow 4 launched 16 Oct 2026 03:55)"];
chk["A0: every P input was last modified before workflow 4 started (16 Oct 2026 03:50): the runs of 16-17 Oct read these bytes", oldIn === {}];

(* the data files of record *)
dataPins = <|
   "C" -> {"d3-node/data/local-C.m", "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a"},
   "base" -> {"d3-node/data/local-base.m", "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8"},
   "C16" -> {"d3-node/data/local-C-t8-c1o16-c2-1o16.m", "f97c11cb8be9e96e9149c5d0452152ca7e1c527ec2040179a08c5852fc6fb3e1"},
   "base16" -> {"d3-node/data/local-base-t8-c1o16-c2-1o16.m", "bffce45fbb4a1395383237f580d6532ef19156d8a09b215d9327792bd5eaf6dc"},
   "E2E1" -> {"d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   "p1" -> {"d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   "p8" -> {"d3-cub/data/local-p8.m", "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b"},
   "E4E5" -> {"d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   "E5E6" -> {"d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "E6E7" -> {"d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "E6E7supp" -> {"d3-a3/data/local-E6E7-supp.m", "eddddeb146bc1179abc08c4c1dac0f6e5041826ec7588373cb865f674c10d434"},
   "p7" -> {"d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "p7top" -> {"d3-a4/data/local-p7-top.m", "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"},
   "d12" -> {"d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   "d12a" -> {"d12/data/d12-a.m", "5647335da5f2f020104bd851393e3f35a935fa9e5573aec46ad4ef8bd417efd9"}|>;
dataSha = Association[KeyValueMap[#1 -> sha[wf4 <> #2[[1]]] &, dataPins]];
Do[Print["  ", StringPadRight[k, 9], " ", StringPadRight[dataPins[k][[1]], 44], " ", dataSha[k]], {k, Keys[dataPins]}];
chk["A0: the 15 data files of record have the sha256 recorded by their agents (REPORTs, SHA256SUMS) and by v-ver's reproduction",
  AllTrue[Keys[dataPins], dataSha[#] === dataPins[#][[2]] &]];
dat = Association[KeyValueMap[#1 -> Global`pkgGet[wf4 <> #2[[1]]] &, dataPins]];
ct = Global`pkgGet[projDir <> pIn["corners"][[1]]]; cornersT = ct["corners"]; convT = ct["conventions"];
gd = Global`pkgGet[projDir <> pIn["group"][[1]]]; marksG = "marks" /. gd; dimsG = "dims" /. gd; irrG = "irrNames" /. gd;
chk["A0: all 15 data files and the corner table load as Associations", AllTrue[Append[Values[dat], ct], AssociationQ]];

(* the agents' sha256 lists: every entry must verify *)
shaLists = {{"d3-cub/SHA256SUMS.txt", "d3-cub/"}, {"d3-cub/logs/FROZEN-before-final.sha256", "d3-cub/"}, {"d3-quint/SHA256SUMS.txt", "d3-quint/"},
   {"d3-a3/SHA256SUMS.txt", "d3-a3/"}, {"d3-a4/SHA256SUMS.txt", "d3-a4/"}, {"d3-a4/logs/FROZEN-SHA256.txt", "d3-a4/scripts/"},
   {"d3-a4/logs/FROZEN-SHA256-r2.txt", "d3-a4/scripts/"}, {"d12/logs/FROZEN-SHA256.txt", "d12/"}, {"v-ver/logs/FROZEN-v8.txt", "v-ver/scripts/"}};
listRes = Table[Module[{ents = readShaList[wf4 <> sl[[1]]], bad},
    bad = Select[ents, sha[wf4 <> sl[[2]] <> #[[2]]] =!= #[[1]] &];
    Print["  ", StringPadRight[sl[[1]], 42], " ", Length[ents], " entries, ", Length[bad], " mismatches", If[bad =!= {}, ": " <> ToString[bad[[All, 2]]], ""]];
    {sl[[1]], Length[ents], bad}], {sl, shaLists}];
chk["A0: every entry of the nine sha256 lists of the agents (d3-cub, d3-quint, d3-a3, d3-a4, d12 and v-ver's frozen list) verifies (" <>
   ToString[Total[listRes[[All, 2]]]] <> " entries)", AllTrue[listRes, #[[3]] === {} && #[[2]] > 0 &]];
ctrl["A0: a list entry with a changed hash is rejected (the d3-cub entry of d3-b.wls with its last hex digit changed)",
  Module[{e = SelectFirst[readShaList[wf4 <> "d3-cub/SHA256SUMS.txt"], #[[2]] === "d3-b.wls" &]}, sha[wf4 <> "d3-cub/" <> e[[2]]] =!= StringDrop[e[[1]], -1] <> "0"]];
(* d3-node has no sha256 list: the hashes of its REPORT section 8 *)
nodePins = {{"d3-node/d8n-lib.wl", "cff79d644e680e2baf691e7e4c563723821fc08a86cfcf75b5efdd4a0f716bb7"},
   {"d3-node/d8n-a.wls", "eb7f00da963657781baa17c55ed708d96b366ce44102c735b3a3c9e7fbabeda9"},
   {"d3-node/d8n-b.wls", "4e26cf3c54dba195e1a50a11cea5083a1cf61766e554fd533012b9cf5c976d3f"},
   {"d3-node/d8n-c.wls", "196ec02ccbe2157f5bdc9015593d3101571d8dea926bacf9e7227250c4751e66"}};
chk["A0: d3-node's four scripts have the sha256 of its REPORT (d8n-lib cff79d64, d8n-a eb7f00da, d8n-b 4e26cf3c, d8n-c 196ec02c)",
  AllTrue[nodePins, sha[wf4 <> #[[1]]] === #[[2]] &]];
(* the "scripts" fields of the data files name the frozen scripts *)
isHash[s_] := StringQ[s] && StringMatchQ[s, RegularExpression["[0-9a-f]{64}"]];
scriptPairs[s_] := Which[
   AssociationQ[s], Flatten[KeyValueMap[Function[{k, v}, Which[isHash[v], {{k, v}}, AssociationQ[v] || ListQ[v], scriptPairs[v], True, {}]], s], 1],
   ListQ[s] && s =!= {} && AllTrue[s, ListQ[#] && Length[#] >= 2 && StringQ[#[[1]]] &], Select[{#[[1]], Last[#]} & /@ s, isHash[#[[2]]] &],
   True, {}];
agentOf = <|"C" -> "d3-node/", "base" -> "d3-node/", "C16" -> "d3-node/", "base16" -> "d3-node/", "E2E1" -> "d3-cub/", "p1" -> "d3-cub/",
   "p8" -> "d3-cub/", "E4E5" -> "d3-quint/", "E5E6" -> "d3-quint/", "E6E7" -> "d3-a3/", "E6E7supp" -> "d3-a3/", "p7" -> "d3-a4/",
   "p7top" -> "d3-a4/", "d12" -> "d12/", "d12a" -> "d12/"|>;
locate[agent_, name_] := SelectFirst[{wf4 <> agent <> name, wf4 <> agent <> "scripts/" <> name}, FileExistsQ, "MISSING"];
fileNameQ[s_] := StringQ[s] && StringMatchQ[s, RegularExpression[".*\\.(wl|wls|m)"]];
scrRes = Table[Module[{pr = If[KeyExistsQ[dat[k], "scripts"], Select[scriptPairs[dat[k]["scripts"]], fileNameQ[#[[1]]] &], {}], bad},
    bad = Select[pr, sha[locate[agentOf[k], #[[1]]]] =!= #[[2]] &];
    {k, Length[pr], bad}], {k, Keys[dat]}];
Print["  scripts named in the data files (file: number verified, mismatches): ", {#[[1]], #[[2]], Length[#[[3]]]} & /@ scrRes];
chk["A0: every script (and input) named with its sha256 in the 'scripts' field of a data file of record has that sha256 now (" <>
   ToString[Total[scrRes[[All, 2]]]] <> " entries in 14 files)", AllTrue[scrRes, #[[3]] === {} &] && Total[scrRes[[All, 2]]] > 40 &&
   Count[scrRes, x_ /; x[[2]] == 0] <= 1];
chartKeys = {"C", "base", "C16", "base16", "E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7", "p7top"};
statusOf = Association[(# -> dat[#]["status"]) & /@ Append[chartKeys, "E6E7supp"]];
Print["  status: ", statusOf];
certQ[k_] := StringStartsQ[ToString[dat[k]["status"]], "CERTIFIED-LOCAL"];
pending = Select[Append[chartKeys, "E6E7supp"], ! certQ[#] &];
chk["A0: every chart data file has status CERTIFIED-LOCAL (the supplement: CERTIFIED-LOCAL (supplement)); PENDING-STANAGE: none", pending === {} &&
   statusOf["E6E7supp"] === "CERTIFIED-LOCAL (supplement)"];
ctrl["A0: the status test is not vacuous: a status string PENDING-STANAGE is not accepted as certified", ! StringStartsQ["PENDING-STANAGE", "CERTIFIED-LOCAL"]];
asmRec["inputsP"] = Association[KeyValueMap[#1 -> {#2[[1]], pInSha[#1]} &, pIn]];
asmRec["dataFiles"] = Association[KeyValueMap[#1 -> {#2[[1]], dataSha[#1]} &, dataPins]];

(* ======================================================================================================== *)
section["A1  binding of the data files of record to passing runs of their frozen scripts (v-att F1, F2)"];
rrTxt = Global`pkgImport[wf4 <> "v-ver/logs/RERUN-RECORD.txt", "Text"];
rrBlocks = Association[Map[Function[b, Module[{ls = StringSplit[b, {"\r\n", "\n"}]}, StringSplit[ls[[1]]][[1]] -> ls]],
    Select[StringSplit[rrTxt, "=== "], StringLength[StringTrim[#]] > 0 &]]];
dateOf[s_String, key_String] := Module[{m = StringCases[s, key ~~ " " ~~ d : (Repeated[DigitCharacter, {4}] ~~ "-" ~~ Repeated[DigitCharacter, {2}] ~~ "-" ~~
         Repeated[DigitCharacter, {2}] ~~ " " ~~ Repeated[DigitCharacter, {2}] ~~ ":" ~~ Repeated[DigitCharacter, {2}] ~~ ":" ~~ Repeated[DigitCharacter, {2}]) :> d]},
   If[m === {}, Missing[], AbsoluteTime[{ToExpression[StringTake[m[[1]], {1, 4}]], ToExpression[StringTake[m[[1]], {6, 7}]], ToExpression[StringTake[m[[1]], {9, 10}]],
      ToExpression[StringTake[m[[1]], {12, 13}]], ToExpression[StringTake[m[[1]], {15, 16}]], ToExpression[StringTake[m[[1]], {18, 19}]]}]]];
blockInfo[name_] := Module[{ls = Lookup[rrBlocks, name, {}], hd, bef, aft, lg, res},
   If[ls === {}, Return[<|"exists" -> False|>]];
   hd = ls[[1]];
   bef = Flatten[StringCases[ls, RegularExpression["^\\s*before:\\s+([0-9a-f]{64})\\s+(\\S+)"] :> {"$1", "$2"}], 1];
   aft = Flatten[StringCases[ls, RegularExpression["^\\s*after:\\s+([0-9a-f]{64})\\s+(\\S+)"] :> {"$1", "$2"}], 1];
   lg = Flatten[StringCases[ls, RegularExpression["^\\s*log:\\s+([0-9a-f]{64})\\s+(\\S+)"] :> {"$1", "$2"}], 1];
   res = Select[ls, StringContainsQ[#, "result:"] &];
   <|"exists" -> True, "start" -> dateOf[hd, "start"], "end" -> dateOf[StringRiffle[ls, "\n"], "end"], "before" -> bef, "after" -> aft, "log" -> lg,
     "passed" -> AnyTrue[res, StringContainsQ[#, "ALL CHECKS PASSED"] &]|>];
(* data key -> {the writing log of record, does it print the data hash, v-ver's rerun block, the frozen writing script} *)
binder = <|
   "C" -> {"d3-node/logs/d8n-b-t8.log", True, "d8n-b-t8", "d3-node/d8n-b.wls"},
   "base" -> {"d3-node/logs/d8n-b-t8.log", True, "d8n-b-t8", "d3-node/d8n-b.wls"},
   "C16" -> {"d3-node/logs/d8n-b-t8-c1o16.log", True, "d8n-b-t8-c1o16", "d3-node/d8n-b.wls"},
   "base16" -> {"d3-node/logs/d8n-b-t8-c1o16.log", True, "d8n-b-t8-c1o16", "d3-node/d8n-b.wls"},
   "E2E1" -> {"d3-cub/logs/d3-b.log", True, "d3-b", "d3-cub/d3-b.wls"},
   "p1" -> {"d3-cub/logs/d3-b.log", True, "d3-b", "d3-cub/d3-b.wls"},
   "p8" -> {"d3-cub/logs/d3-b.log", True, "d3-b", "d3-cub/d3-b.wls"},
   "E4E5" -> {"d3-quint/logs/d3qi-b.log", True, "d3qi-b", "d3-quint/d3qi-b.wls"},
   "E5E6" -> {"d3-quint/logs/d3qi-b.log", True, "d3qi-b", "d3-quint/d3qi-b.wls"},
   "E6E7" -> {"d3-a3/logs/e67-b.log", False, "e67-b", "d3-a3/scripts/e67-b.wls"},
   "E6E7supp" -> {"d3-a3/logs/e67-e.log", False, "e67-e", "d3-a3/scripts/e67-e.wls"},
   "p7" -> {"d3-a4/logs/d3a4-b.log", True, "d3a4-b", "d3-a4/scripts/d3a4-b.wls"},
   "p7top" -> {"d3-a4/logs/d3a4-e.log", True, "d3a4-e", "d3-a4/scripts/d3a4-e.wls"},
   "d12" -> {"d12/logs/d12-c-4.log", True, "d12-c", "d12/d12-c.wls"},
   "d12a" -> {"d12/logs/d12-a-3.log", True, "d12-a", "d12/d12-a.wls"}|>;
bindRes = Association[KeyValueMap[Function[{k, b}, k -> Module[{wlog = wf4 <> b[[1]], v, txt, bi, cp, cpSha, cpT, scrSha, okW, okP, okC, okB, rrLog},
      v = logVerdict[wlog]; txt = If[Global`pkgFileExistsQ[wlog], Global`pkgImport[wlog, "Text"], ""];
      okW = logOK[v]; okP = If[b[[2]], StringContainsQ[txt, dataSha[k]], True];
      bi = blockInfo[b[[3]]]; scrSha = sha[wf4 <> b[[4]]];
      cp = wf4 <> "v-ver/copies/" <> dataPins[k][[1]]; cpSha = sha[cp];
      cpT = If[Global`pkgFileExistsQ[cp], mtime[cp], Missing[]];
      rrLog = If[bi["exists"] && bi["log"] =!= {}, wf4 <> "v-ver/" <> bi["log"][[1, 2]], ""];
      okB = TrueQ[bi["exists"]] && bi["passed"] && bi["before"] =!= {} && Sort[bi["before"]] === Sort[bi["after"]] &&
        MemberQ[bi["before"][[All, 1]], scrSha] && bi["log"] =!= {} && sha[rrLog] === bi["log"][[1, 1]] && logOK[logVerdict[rrLog]];
      okC = cpSha === dataSha[k] && NumericQ[cpT] && NumericQ[bi["start"]] && NumericQ[bi["end"]] && bi["start"] - 2 <= cpT <= bi["end"] + 2;
      <|"writerLogPasses" -> okW, "writerLogPrintsHash" -> okP, "rerunBlockOK" -> okB, "copyRewrittenIdentical" -> okC|>]], binder]];
Do[Print["  ", StringPadRight[k, 9], " writer log ", StringPadRight[binder[k][[1]], 36], " passes ", bindRes[k]["writerLogPasses"], ", prints hash ",
   If[binder[k][[2]], bindRes[k]["writerLogPrintsHash"], "n/a"], ";  v-ver rerun ", StringPadRight[binder[k][[3]], 15], " block ", bindRes[k]["rerunBlockOK"],
   ", copy rewritten in that run, identical ", bindRes[k]["copyRewrittenIdentical"]], {k, Keys[binder]}];
chk["A1: every data file of record was written by a run of record that ends ALL CHECKS PASSED (0 failed, all controls detected), and that log prints the file's sha256 where the script prints it (" <>
   ToString[Count[Values[binder][[All, 2]], True]] <> " of " <> ToString[Length[binder]] <> "; e67-b and e67-e do not print it)",
  AllTrue[Values[bindRes], #["writerLogPasses"] && #["writerLogPrintsHash"] &]];
chk["A1: for every data file of record, v-ver's rerun of the FROZEN writing script from byte copies (script sha256 before = after = the frozen one; rerun log passes, its hash recorded) rewrote the copy byte-identically within the run's time window",
  AllTrue[Values[bindRes], #["rerunBlockOK"] && #["copyRewrittenIdentical"] &]];
chk["A1: the agents' own reruns agree: d3-a3/rerun-17oct/data/local-E6E7.m and d3-a4/rerun/data/local-p7.m are byte-identical to the files of record, and their rerun logs of e67-b, d3a4-b pass",
  sha[wf4 <> "d3-a3/rerun-17oct/data/local-E6E7.m"] === dataSha["E6E7"] && sha[wf4 <> "d3-a4/rerun/data/local-p7.m"] === dataSha["p7"] &&
   logOK[logVerdict[wf4 <> "d3-a3/rerun-17oct/logs/e67-b.log"]] && logOK[logVerdict[wf4 <> "d3-a4/rerun/logs/d3a4-b.log"]]];
chk["A1: the supplement local-E6E7-supp.m has the size the passing run e67-e reported (161406 bytes) and names the data file of record by its sha256",
  Global`pkgFileByteCount[wf4 <> dataPins["E6E7supp"][[1]]] == 161406 && dat["E6E7supp"]["supplementTo"]["sha256"] === dataSha["E6E7"]];
ctrl["A1: the binding is not vacuous: d3-b.log does not print the sha256 of local-E4E5.m, and v-ver's copy of local-E2E1.m was not rewritten in the time window of the d3qi-b rerun",
  ! StringContainsQ[Global`pkgImport[wf4 <> "d3-cub/logs/d3-b.log", "Text"], dataSha["E4E5"]] &&
   Module[{bi = blockInfo["d3qi-b"], cpT = mtime[wf4 <> "v-ver/copies/d3-cub/data/local-E2E1.m"]}, ! (bi["start"] - 2 <= cpT <= bi["end"] + 2)]];
(* F2: the inputs of d8n-b and d3qi-b: the -a runs check the pins on the same paths; the 17 Oct reruns read the pinned bytes and reproduced the data *)
chk["A1 (F2): the -a runs of record of d3-node and d3-quint check the sha256 of the same inputs (PASS lines in d8n-a.log, d3qi-a.log); with A0 (pins hold, inputs older than workflow 4) and the byte-identical regeneration by v-ver's reruns of d8n-b and d3qi-b, the data files of record are the outputs of the frozen certificates on the pinned inputs",
  StringContainsQ[Global`pkgImport[wf4 <> "d3-node/logs/d8n-a.log", "Text"], "PASS  A0: the ten input files have the expected sha256"] &&
   StringContainsQ[Global`pkgImport[wf4 <> "d3-quint/logs/d3qi-a.log", "Text"], "PASS  A0: the twelve inputs have the sha256 of record"] &&
   AllTrue[{"C", "base", "E4E5", "E5E6"}, bindRes[#]["rerunBlockOK"] && bindRes[#]["copyRewrittenIdentical"] &]];
asmRec["binding"] = bindRes;

(* ======================================================================================================== *)
section["A2  conventions and the corner data (LR8/a1 corner table 05571af1)"];
chk["A2: the corner table's conventions d = (2,1,1,2,1,1,1,3), marks = (2,4,6,5,4,3,2,3) equal the group data's marks; a_9 = -337500",
  convT["d"] === ddE8 && convT["marks"] === marksG && marksG === {2, 4, 6, 5, 4, 3, 2, 3} && convT["a9"] == -337500];
qPath = Table[Exp[2 Pi I marksG[[k]]/120 - ddE8[[k]] tS], {k, 8}];
x3P = dat["d12"]["x3Path"] /. tt -> tS;
chk["A2: |Q_k| = delta^{d_k} exactly along the path (Q_k = e^{pi i marks_k/60} e^{-d_k t}); x_3 = t - i pi/10 (d12's x3Path = <alpha_3, xi> + t d_3)",
  AllTrue[Range[8], FullSimplify[Abs[qPath[[#]]] == Exp[-ddE8[[#]] tS], tS > 0] &] && FullSimplify[x3P == ddE8[[3]] tS - 2 Pi I marksG[[3]]/120]];
rPath = Exp[-x3P/2];
chk["A2: r = e^{-x_3/2} = e^{i pi/20} e^{-t/2} (arg r = pi/20) and r^2 = Q_3 (the node normalisation of d3-node, LR8C1)",
  FullSimplify[rPath == Exp[I Pi/20] Exp[-tS/2], tS > 0] && FullSimplify[rPath^2 == qPath[[3]], tS > 0] && FullSimplify[Arg[rPath] == Pi/20, tS > 0]];
ctrl["A2: E7's x_3 = t - i pi/6 would give arg r = pi/12, not pi/20", ! FullSimplify[Arg[Exp[-(tS - I Pi/6)/2]] == Pi/20, tS > 0]];
dExp[mono_] := Total[Table[Exponent[mono, Qv[k]] ddE8[[k]], {k, 8}]];
isoC = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};
fileOf = <|"E2&E1" -> "E2E1", "p1" -> "p1", "E4&E5" -> "E4E5", "E5&E6" -> "E5E6", "E6&E7" -> "E6E7", "p7" -> "p7", "p8" -> "p8"|>;
Lp = Association[(# -> cornersT[#]["level"]) & /@ isoC];
Mp = Association[(# -> Together[1/cornersT[#]["kappaOverKappaC"]]) & /@ isoC];
Do[Print["  ", StringPadRight[nm, 6], " label ", StringPadRight[cornersT[nm]["label"], 3], " model ", cornersT[nm]["model"], "  level ", Lp[nm],
   "  M_p = kappa_C/kappa_p = ", InputForm[Mp[nm]], "  |M_p| = delta^", dExp[Mp[nm]], "  cornerArm ", cornersT[nm]["cornerArm"], "  own rate ", cornersT[nm]["ownRate"],
   "  c = ", InputForm[cornersT[nm]["c"]], "  Puiseux ", cornersT[nm]["Puiseux"]], {nm, isoC}];
chk["A2: for every isolated corner M_p = kappa_C/kappa_p is a monomial in the Q_k and L_p = 199 + (its delta-exponent): levels 200, 204, 201, 203, 206, 210, 202",
  AllTrue[isoC, (Lp[#] == levC + dExp[Mp[#]] && FreeQ[Mp[#], Plus]) &] && (Lp /@ isoC) === {200, 204, 201, 203, 206, 210, 202}];
chk["A2: the node corners C- (label 6) and C+ (label 1) have level 199 and kappa_C/kappa_p = 1",
  cornersT["C-"]["level"] == 199 && cornersT["C+"]["level"] == 199 && cornersT["C-"]["kappaOverKappaC"] == 1 && cornersT["C+"]["kappaOverKappaC"] == 1 &&
   cornersT["C-"]["label"] === "6" && cornersT["C+"]["label"] === "1"];
chk["A2: the scales of the agents are the table's: E2&E1 Q2, p1 Q1^2 Q2, p8 Q8 (d3-cub notes), E4&E5 Q4, E5&E6 Q4 Q5^2 (d3-quint symbols), E6&E7 Q4 Q5^2 Q6^3, p7 Q4 Q5^2 Q6^3 Q7^4 (d3-a3, d3-a4 REPORT section 0)",
  Mp["E2&E1"] === Qv[2] && Mp["p1"] === Qv[1]^2 Qv[2] && Mp["p8"] === Qv[8] && Mp["E4&E5"] === Qv[4] && Mp["E5&E6"] === Qv[4] Qv[5]^2 &&
   Mp["E6&E7"] === Qv[4] Qv[5]^2 Qv[6]^3 && Mp["p7"] === Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4 &&
   StringContainsQ[dat["E2E1"]["note"], "lambda = Lambda/kappa_p = Q2 lambda_C"] && StringContainsQ[dat["p1"]["note"], "lambda = Q1^2 Q2 lambda_C"] &&
   StringContainsQ[dat["p8"]["note"], "lambda = Q8 lambda_C"] && StringContainsQ[dat["E4E5"]["symbols"], "Q4 lambda_C; offset = log(y)/t = L - 201"] &&
   StringContainsQ[dat["E5E6"]["symbols"], "Q4 Q5^2 lambda_C; offset = log(y)/t = L - 203"] &&
   StringContainsQ[Global`pkgImport[wf4 <> "d3-a3/REPORT.txt", "Text"], "M_q = Q4 Q5^2 Q6^3"] && StringContainsQ[Global`pkgImport[wf4 <> "d3-a4/REPORT.txt", "Text"], "M_p = Q4 Q5^2 Q6^3 Q7^4"]];
ctrl["A2: a wrong scale (Q4 Q5 for E5&E6) gives the level 202, not 203", levC + dExp[Qv[4] Qv[5]] != Lp["E5&E6"]];
chk["A2: the levels and labels stored by the agents agree with the table (E2&E1 4'/200, p1 2'/204, p8 3'/202, E4&E5 5/201, E5&E6 4/203, E6&E7 3/206, p7 2 with levels {206, oo} = 210 + [-4, oo))",
  AllTrue[{"E2&E1", "p1", "p8", "E4&E5", "E5&E6", "E6&E7"}, dat[fileOf[#]]["level"] == Lp[#] && dat[fileOf[#]]["label"] === cornersT[#]["label"] &] &&
   dat["p7"]["label"] === cornersT["p7"]["label"] && dat["p7"]["range"]["levels"] === {206, Infinity} && StringContainsQ[dat["p7"]["range"]["meaning"], "o = L - 210"] &&
   StringContainsQ[dat["E6E7"]["range"]["meaning"], "o = L - 206"] && StringContainsQ[dat["C"]["range"]["offsetNote"], "s = L - 199"]];
chk["A2: the colliding pairs of the agents are the table's (E2&E1 e2 = e3, p1 e1 = e2, p8 g1 = g2, E4&E5 f4 = f5, E5&E6 f3 = f4, E6&E7 f2 = f3, p7 f1 = f2)",
  cornersT["E2&E1"]["cornerArm"] === "e2 = e3" && StringContainsQ[dat["E2E1"]["collision"], "e2 = e3"] &&
   cornersT["p1"]["cornerArm"] === "e1 = e2" && StringContainsQ[dat["p1"]["collision"], "e1 = e2"] &&
   cornersT["p8"]["cornerArm"] === "g1 = g2" && StringContainsQ[dat["p8"]["collision"], "g1 = g2"] &&
   cornersT["E4&E5"]["cornerArm"] === "f4 = f5" && StringContainsQ[dat["E4E5"]["model"], "f4 = f5"] &&
   cornersT["E5&E6"]["cornerArm"] === "f3 = f4" && StringContainsQ[dat["E5E6"]["model"], "f3 = f4"] &&
   cornersT["E6&E7"]["cornerArm"] === "f2 = f3" && StringContainsQ[Global`pkgImport[wf4 <> "d3-a3/REPORT.txt", "Text"], "the top pair of the four small roots, f2 = f3"] &&
   cornersT["p7"]["cornerArm"] === "f1 = f2" && StringContainsQ[dat["p7"]["model"], "(f1 = f2)"]];
(* first corrections: the leading forms of the agents at the model critical value give -c_p of the table *)
cT = Association[(# -> cornersT[#]["c"]) & /@ isoC];
fcE21 = Simplify[(dat["E2E1"]["thetaLead"] /. lambda -> -1/4) + cT["E2&E1"]];
fcP1 = Simplify[(dat["p1"]["thetaLead"] /. lambda -> 4/27) + cT["p1"]];
fcP8 = Simplify[(dat["p8"]["thetaLead"] /. lambda -> -1/4) + cT["p8"]];
fcE45 = Simplify[(2 Qv[4] + Qv[5]/2) + cT["E4&E5"]];                         (* d3-quint E4&E5: -c = 2 Q4 + Q5/2 (its ThetaLeading text) *)
fcE56 = Simplify[((3/2) Qv[5] + (9/2) Qv[6] lambda /. lambda -> 4/27) + cT["E5&E6"]];   (* d3-quint E5&E6: (3/2) Q5 + (9/2) Q6 lambda at 4/27 *)
fcE67 = Simplify[((4/3) Qv[6] + (3/4) Qv[7]) + cT["E6&E7"]];                 (* d3-a3: -c = (4/3) Q6 + (3/4) Q7 *)
fcP7 = Simplify[dat["p7"]["thetaFirstCorrection"] + cT["p7"]];
Print["  thetaLead(lambda*) + c_p: E2&E1 ", fcE21, ", p1 ", fcP1, ", p8 ", fcP8, ", E4&E5 ", fcE45, ", E5&E6 ", fcE56, ", E6&E7 ", fcE67, ", p7 ", fcP7];
chk["A2: the first corrections of the charts are the table's c_p: thetaLead(lambda*) = -c_p exactly at E2&E1, p8 and p7 (d3-cub thetaLead, d3-a4 thetaFirstCorrection), and at p1 up to (27/16) Q1^2 (order delta^4, above the own rate 2); E4&E5, E5&E6, E6&E7 as stated in the data/REPORT texts",
  fcE21 === 0 && fcP8 === 0 && fcP7 === 0 && fcP1 === (27/16) Qv[1]^2 && fcE45 === 0 && fcE56 === 0 && fcE67 === 0 &&
   StringContainsQ[dat["E4E5"]["ThetaLeading"], "c = -2 Q4 - Q5/2"] && StringContainsQ[dat["E5E6"]["ThetaLeading"], "(3/2) Q5 + (9/2) Q6 lambda"] &&
   StringContainsQ[dat["E6E7"]["ThetaSharpNote"], "-c = (4/3) Q6 + (3/4) Q7"]];
ctrl["A2: E7's first correction at the A3 corner, -(4/3) Q6 alone, is not the table's c(E6&E7)", Simplify[(4/3) Qv[6] + cT["E6&E7"]] =!= 0];
(* the node: c(C-+) = -+ r (Q2 + Q4 + Q8) is the first correction -Q3 (Q2 + Q4 + Q8)/w3 of d3-node at w3 = +- r, Q3 = r^2 *)
fcNode = {Simplify[(-Qv[3] (Qv[2] + Qv[4] + Qv[8])/w3n /. {w3n -> r} /. Qv[3] -> r^2) - cornersT["C-"]["c"]],
   Simplify[(-Qv[3] (Qv[2] + Qv[4] + Qv[8])/w3n /. {w3n -> -r} /. Qv[3] -> r^2) - cornersT["C+"]["c"]]};
chk["A2: at the node the first correction -Q3 (Q2 + Q4 + Q8)/w3 (d3-node, N3 (a')) at w3 = +r (C-) and -r (C+) is the table's c(C-) = -r (Q2 + Q4 + Q8), c(C+) = +r (Q2 + Q4 + Q8); the C rows have lambda* = (1 -+ r)^2",
  fcNode === {0, 0} && StringContainsQ[dat["C"]["Theta"]["firstCorrection"], "-Q3 (Q2 + Q4 + Q8)/w3"] && cornersT["C-"]["cornerArm"] === "w3 = +r" &&
   cornersT["C+"]["cornerArm"] === "w3 = -r" && Expand[cornersT["C-"]["lambdaStar"] - (1 - r)^2] === 0 && Expand[cornersT["C+"]["lambdaStar"] - (1 + r)^2] === 0];
chk["A2: own rates: the table's (C 3/2, E2&E1 1, p1 2, p8 3, E4&E5 1, E5&E6 1, E6&E7 1, p7 1) and the agents' (d3-cub ownRate fields; 'own rate 1' in the texts of d3-quint, d3-a3, d3-a4)",
  cornersT["C-"]["ownRate"] == 3/2 && (cornersT[#]["ownRate"] & /@ isoC) === {1, 2, 1, 1, 1, 1, 3} &&
   dat["E2E1"]["ownRate"] == 1 && dat["p1"]["ownRate"] == 2 && dat["p8"]["ownRate"] == 3 &&
   StringContainsQ[dat["E4E5"]["ThetaLeading"], "own rate 1"] && StringContainsQ[dat["E5E6"]["ThetaLeading"], "own rate 1"] &&
   StringContainsQ[dat["E6E7"]["rates"], "own rate 1"] && StringContainsQ[dat["p7"]["rates"], "own rate 1"]];
puiseuxT = Association[(# -> cornersT[#]["Puiseux"]) & /@ Join[{"C-"}, isoC]];
Print["  Puiseux orders (bottom, top) of the table: ", puiseuxT];
asmRec["corners"] = Association[(# -> <|"level" -> Lp[#], "label" -> cornersT[#]["label"], "Mp" -> Mp[#], "c" -> cT[#], "ownRate" -> cornersT[#]["ownRate"],
       "collision" -> cornersT[#]["cornerArm"], "Puiseux" -> cornersT[#]["Puiseux"]|>) & /@ isoC];

(* ======================================================================================================== *)
section["A3  t_D and the constants standing for e^{-t_D/2} = e^{-4}"];
chk["A3: tD = 8 in all 13 chart data files", AllTrue[Append[chartKeys, "E6E7supp"], dat[#]["tD"] == 8 &]];
e4 = expEncl[4];
chk["A3: the exact enclosure of e^4 is tight (width < 1e-30) and brackets 54.598150033", e4[[2]] - e4[[1]] < 10^-30 && e4[[1]] < 54598150034/10^9 && e4[[2]] > 54598150033/10^9];
ebs = <|"d3-node eB" -> dat["C"]["eB"], "d3-node base eB" -> dat["base"]["eB"], "d3-a3 epD" -> dat["E6E7"]["epD"], "d3-a4 sD" -> dat["p7"]["sD"], "d3-cub (1832/10^5)" -> 1832/10^5|>;
Print["  the constants: ", N[ebs, 8]];
chk["A3: each constant is >= e^{-4} (1/c <= a certified lower bound of e^4): majorants non-decreasing in e^{-t/2} evaluated there bound all t >= 8; d3-cub's is stated in its data (delta <= (1832/10^5)^2)",
  AllTrue[Values[ebs], (1/# <= e4[[1]]) &] && StringContainsQ[dat["E2E1"]["monotone"]["note"], "(1832/10^5)^2"]];
ctrl["A3: 1830/10^5 is NOT >= e^{-4}", 10^5/1830 > e4[[2]]];

(* ======================================================================================================== *)
section["A4  the ranges in one normalised table; t-independent bounds; validity maxima (Lemma D3-L)"];
(* chart-tier -> <|corner level, pointwise offsets, usable offsets (Cauchy radius 1/2), Theta bound, Phi bound, source fields|> *)
rng = <|
   "E2E1S" -> <|"L" -> 200, "pt" -> dat["E2E1"]["rangeWidened"], "us" -> dat["E2E1"]["range"], "Th" -> dat["E2E1"]["thetaBoundCertifiedMax"], "ThC" -> dat["E2E1"]["ThetaCMax"], "file" -> "E2E1"|>,
   "E2E1X" -> <|"L" -> 200, "pt" -> dat["E2E1"]["tierX"]["rangeWidened"], "us" -> dat["E2E1"]["tierX"]["range"], "Th" -> dat["E2E1"]["tierX"]["thetaBoundCertifiedMax"], "ThC" -> dat["E2E1"]["tierX"]["ThetaCMax"], "file" -> "E2E1"|>,
   "p1S" -> <|"L" -> 204, "pt" -> dat["p1"]["rangeWidened"], "us" -> dat["p1"]["range"], "Th" -> dat["p1"]["thetaBoundCertifiedMax"], "ThC" -> dat["p1"]["ThetaCMax"], "Ph" -> dat["p1"]["PhiBarMax"], "file" -> "p1"|>,
   "p8S" -> <|"L" -> 202, "pt" -> dat["p8"]["rangeWidened"], "us" -> dat["p8"]["range"], "Th" -> dat["p8"]["thetaBoundCertifiedMax"], "ThC" -> dat["p8"]["ThetaCMax"], "file" -> "p8"|>,
   "p8X" -> <|"L" -> 202, "pt" -> dat["p8"]["tierX"]["rangeWidened"], "us" -> dat["p8"]["tierX"]["range"], "Th" -> dat["p8"]["tierX"]["thetaBoundCertifiedMax"], "ThC" -> dat["p8"]["tierX"]["ThetaCMax"], "file" -> "p8"|>,
   "E4E5S" -> <|"L" -> 201, "pt" -> dat["E4E5"]["rangeSWidened"], "us" -> dat["E4E5"]["rangeS"], "Th" -> dat["E4E5"]["thetaBoundS"], "file" -> "E4E5"|>,
   "E4E5X" -> <|"L" -> 201, "pt" -> dat["E4E5"]["rangeWidened"], "us" -> dat["E4E5"]["range"], "Th" -> dat["E4E5"]["thetaBound"], "file" -> "E4E5"|>,
   "E5E6S" -> <|"L" -> 203, "pt" -> dat["E5E6"]["rangeSWidened"], "us" -> dat["E5E6"]["rangeS"], "Th" -> dat["E5E6"]["thetaBoundS"], "Ph" -> dat["E5E6"]["phiBoundS"], "file" -> "E5E6"|>,
   "E5E6X" -> <|"L" -> 203, "pt" -> dat["E5E6"]["rangeWidened"], "us" -> dat["E5E6"]["range"], "Th" -> dat["E5E6"]["thetaBound"], "Ph" -> dat["E5E6"]["phiBound"], "file" -> "E5E6"|>,
   "E6E7S" -> <|"L" -> 206, "pt" -> dat["E6E7"]["rangeS"]["pointwise"], "us" -> dat["E6E7"]["rangeS"]["cauchy"], "Th" -> dat["E6E7"]["thetaBoundS"], "Ph" -> dat["E6E7"]["phiBoundS"], "file" -> "E6E7"|>,
   "E6E7Sref" -> <|"L" -> 206, "pt" -> {-2, dat["E6E7supp"]["refined"]["tierS"]["end"]}, "us" -> shrink[{-2, dat["E6E7supp"]["refined"]["tierS"]["end"]}, cm],
     "Th" -> dat["E6E7supp"]["refined"]["tierS"]["thetaBound"], "Ph" -> dat["E6E7supp"]["refined"]["tierS"]["phiBound"], "file" -> "E6E7supp"|>,
   "E6E7X" -> <|"L" -> 206, "pt" -> dat["E6E7"]["range"]["pointwise"], "us" -> dat["E6E7"]["range"]["cauchy"], "Th" -> dat["E6E7"]["thetaBound"], "Ph" -> dat["E6E7"]["phiBound"], "file" -> "E6E7"|>,
   "p7" -> <|"L" -> 210, "pt" -> dat["p7"]["range"]["pointwise"], "us" -> dat["p7"]["range"]["cauchy"], "Th" -> dat["p7"]["thetaBound"], "Ph" -> dat["p7"]["phiBound"], "file" -> "p7"|>,
   "node" -> <|"L" -> 199, "pt" -> {-Infinity, dat["C"]["range"]["offsetMax"]}, "us" -> {-Infinity, dat["C"]["range"]["offsetMaxCauchy"]}, "Th" -> dat["C"]["thetaBound"]["LBarSup"], "file" -> "C"|>,
   "nodeWide" -> <|"L" -> 199, "pt" -> {-Infinity, dat["C"]["wide"]["offsetMax"]}, "us" -> {-Infinity, dat["C"]["wide"]["offsetMaxCauchy"]}, "Th" -> dat["C"]["wide"]["LBarSup"], "file" -> "C"|>,
   "node16" -> <|"L" -> 199, "pt" -> {-Infinity, dat["C16"]["range"]["offsetMax"]}, "us" -> {-Infinity, dat["C16"]["range"]["offsetMaxCauchy"]}, "Th" -> dat["C16"]["thetaBound"]["LBarSup"], "file" -> "C16"|>|>;
Do[Print["  ", StringPadRight[k, 9], " L_p ", rng[k]["L"], "  pointwise ", ivS[rng[k]["pt"]], "  usable ", ivS[rng[k]["us"]], "  Theta <= ", fmt[rng[k]["Th"]],
   If[KeyExistsQ[rng[k], "Ph"], "  Phi <= " <> fmt[rng[k]["Ph"]], ""]], {k, Keys[rng]}];
fin = Complement[Keys[rng], {"p7"}];
chk["A4: every usable range is its pointwise range shrunk by exactly 1/(2 t_D) = 1/16 at each finite end (15 chart-tiers incl. the node chart, its wide and wider-sheet variants)",
  AllTrue[fin, shrink[rng[#]["pt"], cm] == rng[#]["us"] &]];
ctrl["A4: with a margin of 1/32 the ranges do not match", ! (shrink[rng["E2E1S"]["pt"], 1/32] == rng["E2E1S"]["us"])];
chk["A4: p7: pointwise = usable = [-4, oo) (the certified set yh = delta^4/y <= e^{1/2} contains the e^{1/2}-neighbourhood in y of {o >= -4}, where yh <= 1); base [-5, oo)",
  rng["p7"]["pt"] === {-4, Infinity} && rng["p7"]["us"] === {-4, Infinity} && StringContainsQ[dat["p7"]["range"]["certifiedSet"], "yh = delta^4/y <= e^{1/2}"] &&
   dat["p7"]["range"]["base"] === {-5, Infinity}];
chk["A4: the stored level fields agree with L_p + offsets (d3-cub levels, d3-quint rangeLevels/rangeSLevels, d3-a4 levels)",
  dat["E2E1"]["levels"] == 200 + dat["E2E1"]["range"] && dat["E2E1"]["levelsWidened"] == 200 + dat["E2E1"]["rangeWidened"] &&
   dat["E2E1"]["tierX"]["levels"] == 200 + dat["E2E1"]["tierX"]["range"] && dat["p1"]["levels"] === {204 + dat["p1"]["range"][[1]], Infinity} &&
   dat["p8"]["levels"] === {202 + dat["p8"]["range"][[1]], Infinity} && dat["E4E5"]["rangeLevels"] == 201 + dat["E4E5"]["range"] &&
   dat["E4E5"]["rangeSLevels"] == 201 + dat["E4E5"]["rangeS"] && dat["E5E6"]["rangeLevels"] == 203 + dat["E5E6"]["range"] &&
   dat["E5E6"]["rangeSLevels"] == 203 + dat["E5E6"]["rangeS"] && dat["p7"]["range"]["levels"] === {206, Infinity}];
chk["A4: the supplement's refined Tier X end is the record's 115/64 (next 1841/1024 fails) and its refined Tier S end 1549/1024 lies beyond the record's 3/2 (next 775/512 fails)",
  dat["E6E7supp"]["refined"]["tierX"]["end"] == 115/64 == dat["E6E7"]["range"]["pointwise"][[2]] && dat["E6E7supp"]["refined"]["tierX"]["nextFails"] == 1841/1024 &&
   dat["E6E7supp"]["refined"]["tierS"]["end"] == 1549/1024 > 3/2 && dat["E6E7supp"]["refined"]["tierS"]["nextFails"] == 775/512];
tS3 = {"E2E1S", "p1S", "p8S", "E4E5S", "E5E6S", "E6E7S", "E6E7Sref", "p7"};
chk["A4: Tier S (E6's lem:E6IL bound): the certified t-independent bounds are <= 1/3: E2&E1 12567/40000, p1 41691/200000, p8 35991/125000, E4&E5, E5&E6, E6&E7, E6&E7 refined, p7; and the Cauchy majorants of d3-cub (ThetaCMax) <= 1/3",
  AllTrue[tS3, rng[#]["Th"] <= 1/3 &] && AllTrue[{"E2E1S", "p1S", "p8S"}, rng[#]["ThC"] <= 1/3 &]];
chk["A4: Tier X: finite t-independent bounds (E2&E1 963947/10^6 <= 1, p8 717383/10^6 <= 1, E4&E5 1.3179, E5&E6 0.93045, E6&E7 1.08862295); workflow 5 carries e^{|h| Theta} with them",
  rng["E2E1X"]["Th"] <= 1 && rng["p8X"]["Th"] <= 1 && rng["E2E1X"]["ThC"] <= 1 && rng["p8X"]["ThC"] <= 1 && rng["E4E5X"]["Th"] < 4/3 && rng["E5E6X"]["Th"] < 1 && rng["E6E7X"]["Th"] < 11/10];
chk["A4: the Phi bounds: p1 |Phi_gamma| <= N(gamma) PhiBar, PhiBar <= 96209/50000; E5&E6 |L_i| <= 0.597 (S) / 0.659 (X); E6&E7 |Phi_ij| <= 0.30969001 (S) / 1.39413941 (X); p7 max_i |phi_i| <= 0.45067 (whole certified set) and 0.39779 on o >= -4",
  rng["p1S"]["Ph"] < 2 && rng["E5E6S"]["Ph"] < 3/5 && rng["E5E6X"]["Ph"] < 2/3 && rng["E6E7S"]["Ph"] < 31/100 && rng["E6E7X"]["Ph"] < 7/5 && dat["p7"]["phiBound"] < 1/2 &&
   dat["p7"]["phiBoundAt206"] < 2/5];
chk["A4: Cauchy radius 1/2 in log lambda in every corner file; 1/2 in log w3 at the node",
  AllTrue[{"E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "p7"}, dat[#]["cauchyRadius"] == 1/2 &] && dat["C"]["cauchyRadius"] === "1/2 in log w3"];
chk["A4: the node chart: LBarSup = 371927/5000000 (0.0743854), KDelta = 4.32307, K1Delta = 17.5641; wide variant LBarSup 0.96051; c1 = 1/16 variant LBarSup 0.0744615",
  dat["C"]["thetaBound"]["LBarSup"] == 371927/5000000 && dat["C"]["thetaBound"]["KDelta"] == 432307/100000 && dat["C"]["thetaBound"]["K1Delta"] == 175641/10000 &&
   dat["C"]["wide"]["LBarSup"] == 96051/100000 && dat["C16"]["thetaBound"]["LBarSup"] == 148923/2000000];
(* the validity maxima against their thresholds, as stored *)
numQ[x_] := NumericQ[x] && Element[x, Reals];
vRows = {};
addV[chart_, name_, mx_, th_] := AppendTo[vRows, {chart, name, mx, th}];
KeyValueMap[addV["E2&E1 S", #1, #2["maxOverRange"], #2["threshold"]] &, dat["E2E1"]["validity"]];
KeyValueMap[addV["E2&E1 X", #1, #2, If[#1 === "Theta", 1, dat["E2E1"]["validity"][#1]["threshold"]]] &, dat["E2E1"]["tierX"]["validityMax"]];
KeyValueMap[addV["p1", #1, #2["maxOverRange"], #2["threshold"]] &, dat["p1"]["validity"]];
KeyValueMap[addV["p8 S", #1, #2["maxOverRange"], #2["threshold"]] &, dat["p8"]["validity"]];
KeyValueMap[addV["p8 X", #1, #2, If[#1 === "Theta", 1, dat["p8"]["validity"][#1]["threshold"]]] &, dat["p8"]["tierX"]["validityMax"]];
Do[addV["E4&E5 X", v[[1]], v[[2]], v[[3]]], {v, dat["E4E5"]["validity"]}];
Do[addV["E4&E5 S", v[[1]], v[[2]], v[[3]]], {v, dat["E4E5"]["validityS"]}];
Do[addV["E5&E6 X", v[[1]], v[[2]], v[[3]]], {v, dat["E5E6"]["validity"]}];
Do[addV["E5&E6 S", v[[1]], v[[2]], v[[3]]], {v, dat["E5E6"]["validityS"]}];
KeyValueMap[addV["E6&E7 X", #1, #2["max"], #2["threshold"]] &, dat["E6E7"]["validity"]];
KeyValueMap[addV["E6&E7 S", #1, #2["max"], #2["threshold"]] &, dat["E6E7"]["validityS"]];
KeyValueMap[addV["p7", #1, Max[#2["lowerEnd"], #2["upperEnd"]], #2["threshold"]] &, dat["p7"]["validity"]];
KeyValueMap[If[numQ[#2["threshold"]], addV["p7 top", #1, #2["value"], #2["threshold"]]] &, dat["p7top"]["validity"]];
KeyValueMap[If[ListQ[#2] && Length[#2] == 3 && numQ[#2[[1]]] && numQ[#2[[3]]], addV["base", #1, #2[[1]], #2[[3]]]] &, dat["base"]["validity"]];
vNum = Select[vRows, numQ[#[[3]]] && numQ[#[[4]]] &];
vInfo = Complement[vRows, vNum];
vBad = Select[vNum, ! (#[[3]] <= #[[4]]) &];
Print["  validity rows: ", Length[vRows], " (", Length[vNum], " with numerical thresholds, ", Length[vInfo], " information rows: ",
  DeleteDuplicates[{#[[1]], #[[2]]} & /@ vInfo][[All, 2]] // Union, ")"];
Do[Print["    ", StringPadRight[ch, 9], " largest validity quantity relative to its threshold: ",
   Module[{rs = Select[vNum, #[[1]] === ch && #[[4]] > 0 &], m}, m = First[MaximalBy[rs, #[[3]]/#[[4]] &]]; m[[2]] <> "  " <> fmt[m[[3]]] <> " <= " <> fmt[m[[4]]]]],
  {ch, DeleteDuplicates[vNum[[All, 1]]]}];
chk["A4 (Lemma D3-L): every stored certified validity maximum is <= its threshold (" <> ToString[Length[vNum]] <> " rows of " <> ToString[Length[DeleteDuplicates[vNum[[All, 1]]]]] <> " chart-tiers incl. the p7 top piece and the base; the node's arm-map rows below)",
  vBad === {} && Length[vNum] > 250];
ctrl["A4: the test is not vacuous: E5&E6 Tier X with the Tier S threshold 1/8 for 3|al'| would fail (0.4625 > 1/8)",
  Module[{row = SelectFirst[dat["E5E6"]["validity"], StringContainsQ[#[[1]], "3 |al'|"] &]}, ! (row[[2]] <= 1/8)]];
topPos = dat["p7top"]["validity"];
chk["A4: p7 top decay (d3a4-e): the Rouche margin Kc beta(k0, x0) - G(k0, x0, deltaD) > 0, beta(2 k0, x0) > 0 (disjoint discs), R0 = min |u| > 4/5 for y >= 32, as stored",
  topPos["Rouche: Kc beta(k0, x0) - G(k0, x0, deltaD)"]["value"] > 0 && topPos["beta(2 k0, x0) (disjoint discs)"]["value"] > 0 &&
   topPos["R0 (min |u| for y >= Y0)"]["value"] > 4/5 && dat["p7top"]["Y0"] == 32 && expEncl[4][[1]] > 32];
nodeArm = dat["C"]["validity"]["arm maps {name, radius, image/radius at the top end, Lipschitz, ok}"];
nodeUps = dat["C"]["validity"]["ups arguments at the range ends"];
chk["A4: the node chart's arm maps v2, v4, v8, v1, v5 are certified self-maps and contractions on the whole sheet (ok flags), every ups argument at the range ends is <= 0.0692 <= 1/2",
  AllTrue[nodeArm, Last[#] === True &] && Length[nodeArm] == 5 && AllTrue[nodeUps, # <= 7/100 &]];
asmRec["ranges"] = rng;

(* ======================================================================================================== *)
section["A5  absolute level intervals L = L_p + offset (usable = with Cauchy bounds of radius 1/2; pointwise = the bounds only)"];
lvl[k_, which_] := If[certQ[rng[k]["file"]], rng[k]["L"] + rng[k][which], {Infinity, Infinity}];
iv = Association[Flatten[Table[{k <> "pt" -> lvl[k, "pt"], k <> "us" -> lvl[k, "us"]}, {k, Keys[rng]}]]];
iv["upperRoot"] = {levC + dat["base"]["upperRoot"]["offsetFrom"], Infinity};
iv["upperRootDer"] = {levC + dat["base"]["upperRoot"]["offsetFromDerivative"], Infinity};
Do[Print["  ", StringPadRight[k, 13], " ", ivS[iv[k]]], {k, Keys[iv]}];
chk["A5: the usable level intervals: node (-oo, 199 + 7/12]; E2&E1 S [797/4, 3227/16], X [12747/64, 12915/64]; p1 [12807/64, oo); p8 S [797/4, oo), X [12747/64, oo); E4&E5 S [12757/64, 12907/64], X [6373/32, 6459/32]; E5&E6 S [6437/32, 6513/32], X [12873/64, 13037/64]; E6&E7 S [3265/16, 3319/16], X [3265/16, 13295/64]; p7 [206, oo)",
  iv["nodeus"] == {-Infinity, 199 + 7/12} && iv["E2E1Sus"] == {797/4, 3227/16} && iv["E2E1Xus"] == {12747/64, 12915/64} && iv["p1Sus"] == {12807/64, Infinity} &&
   iv["p8Sus"] == {797/4, Infinity} && iv["p8Xus"] == {12747/64, Infinity} && iv["E4E5Sus"] == {12757/64, 12907/64} && iv["E4E5Xus"] == {6373/32, 6459/32} &&
   iv["E5E6Sus"] == {6437/32, 6513/32} && iv["E5E6Xus"] == {12873/64, 13037/64} && iv["E6E7Sus"] == {3265/16, 3319/16} && iv["E6E7Xus"] == {3265/16, 13295/64} &&
   iv["p7us"] == {206, Infinity}];
chk["A5: the pointwise level intervals: node (-oo, 199 + 31/48]; E2&E1 S [3187/16, 807/4], X [12743/64, 12919/64]; p1 [12803/64, oo); p8 S [3187/16, oo), X [12743/64, oo); E4&E5 S [12753/64, 12911/64], X [6371/32, 6461/32]; E5&E6 X [12869/64, 13041/64]; E6&E7 S [204, 415/2], X [204, 13299/64]; p7 [206, oo)",
  iv["nodept"] == {-Infinity, 199 + 31/48} && iv["E2E1Spt"] == {3187/16, 807/4} && iv["E2E1Xpt"] == {12743/64, 12919/64} && iv["p1Spt"] == {12803/64, Infinity} &&
   iv["p8Spt"] == {3187/16, Infinity} && iv["p8Xpt"] == {12743/64, Infinity} && iv["E4E5Spt"] == {12753/64, 12911/64} && iv["E4E5Xpt"] == {6371/32, 6461/32} &&
   iv["E5E6Xpt"] == {12869/64, 13041/64} && iv["E6E7Spt"] == {204, 415/2} && iv["E6E7Xpt"] == {204, 13299/64} && iv["p7pt"] == {206, Infinity}];
asmRec["levelIntervals"] = iv;

(* ======================================================================================================== *)
section["A6  compatibility: the node chart, the upper root and the corner charts describe one sheet (the upper node root, base data in P_{1/100})"];
ovNU = capI[iv["nodeus"], iv["upperRoot"]]; ovNUD = capI[iv["nodeus"], iv["upperRootDer"]];
Print["  node chart (usable) and the upper-root statement N2(b) overlap on ", ivS[ovNU], ";  with the derivative bound N2(c) on ", ivS[ovNUD]];
chk["A6: the node chart (Cauchy margin) and the upper-root statement overlap: [199 + 3/32, 199 + 7/12]; with N2(c) [199 + 17/96, 199 + 7/12]",
  ovNU == {199 + 3/32, 199 + 7/12} && ovNUD == {199 + 17/96, 199 + 7/12}];
ptLows = Association[(# -> iv[# <> "pt"][[1]]) & /@ {"E2E1S", "E2E1X", "p1S", "p8S", "p8X", "E4E5S", "E4E5X", "E5E6S", "E5E6X", "E6E7S", "E6E7X", "p7"}];
Print["  lowest pointwise levels of the corner charts: ", N[ptLows, 9]];
chk["A6: every corner chart's pointwise range lies at levels >= 199 + 3/32 (|lambda_C| >= e^{3t/32} >= 2 for t >= 8: N2(b) gives exactly ONE root of the node equation with |w3| >= e^{-t/2}/4 there, the upper root); E4&E5 Tier X reaches 199 + 3/32 exactly",
  AllTrue[Values[ptLows], # >= iv["upperRoot"][[1]] &] && ptLows["E4E5X"] == 199 + 3/32 && expEncl[8 3/32][[1]] >= 2];
ctrl["A6: 3/32 - 1/96 would not give |lambda_C| >= 2 at t = 8 (d3-node's control)", expEncl[8 (3/32 - 1/96)][[2]] < 2];
nuOfF = dat["base"]["upperRoot"]["nuOf"];
nuSub = Together[(nuOfF - 1) /. LL -> 1001/1000 + 1/ii];
nuNum = Expand[Numerator[nuSub]]; nuDen = Expand[Denominator[nuSub]];
nuMono = PolynomialQ[nuNum, {ep, ii}] && AllTrue[CoefficientRules[nuNum, {ep, ii}][[All, 2]], # >= 0 &] && PolynomialQ[nuDen, {ep, ii}] &&
   Length[CoefficientRules[nuDen, {ep, ii}]] == 1 && AllTrue[CoefficientRules[nuDen, {ep, ii}][[All, 2]], # > 0 &];
chk["A6: nu(|lambda_C|) - 1 (d3-node, local-base.m nuOf) is a non-negative combination of ep^a (|lambda_C| - 1001/1000)^-k: non-increasing in |lambda_C|, non-decreasing in ep", nuMono];
nu2 = nuOfF /. {ep -> dat["base"]["eB"], LL -> 2};
Print["  nu(2) at eB = ", N[nu2, 12], ";  the node radii of the corner charts: d3-cub nu <= 1.00062 (its own bound), d3-quint nuBar ", dat["E4E5"]["parameters"]["nuBar"],
  ", d3-a3 KT ", dat["E6E7"]["base"]["KT"], ", d3-a4 KT ", dat["p7"]["base"]["KT"]];
chk["A6: nu(2) <= 1001/1000 <= every corner chart's node radius (d3-quint nuBar = 201/200, d3-a3 KT = 1001/1000, d3-a4 KT = 101/100; d3-cub uses the same upper root with |lambda_C| >= 2 nu1, its uniq condition): for |lambda_C| >= 2 their node roots are the upper root of N2(b)",
  nu2 <= 1001/1000 && dat["E4E5"]["parameters"]["nuBar"] == 201/200 && dat["E5E6"]["parameters"]["nuBar"] == 201/200 && dat["E6E7"]["base"]["KT"] == 1001/1000 &&
   dat["p7"]["base"]["KT"] == 101/100 && dat["E2E1"]["validity"]["uniq"]["threshold"] == 1];
ctrl["A6: nu(2) <= 1.0006 is false (the node bound is 1.000682)", ! (nu2 <= 10006/10000)];
sdevB = dat["base"]["sdev"]; eBv = dat["base"]["eB"];
radE67 = dat["E6E7"]["base"]["radii"]; radP7 = dat["p7"]["base"]["radii"];
inP[rad_, epMax_] := Table[(sdevB[[j]] /. ep -> eBv) + rad[[j, 1]] epMax^rad[[j, 2]], {j, 7}];
Print["  |sigma_j - 1| + K_j ep^n_j (j = a1, a2, b4, b3, b2, b1, g): d3-a3 ", N[inP[radE67, dat["E6E7"]["epD"]], 5], ";  d3-a4 ", N[inP[radP7, dat["p7"]["sD"]], 5]];
chk["A6: the base polydiscs of d3-a3 and d3-a4 ({|base_j - sigma_j| <= K_j ep^n_j}) lie inside d3-node's P_{1/100} for all t >= 8 (sdev_j polynomials in ep with non-negative coefficients, at eB; radii at epD = sD): the same base fixed point",
  Length[sdevB] == 7 && AllTrue[sdevB, PolynomialQ[#, ep] && AllTrue[CoefficientList[#, ep], NonNegative] &] && AllTrue[Join[inP[radE67, dat["E6E7"]["epD"]], inP[radP7, dat["p7"]["sD"]]], # <= 1/100 &]];
chk["A6: the base polydisc radius is 1/100 for d3-node (rho), d3-quint (rho) and d3-cub (its baseIn thresholds)",
  dat["base"]["rho"] == 1/100 && dat["E4E5"]["parameters"]["rho"] == 1/100 && dat["E5E6"]["parameters"]["rho"] == 1/100 &&
   AllTrue[Select[Keys[dat["E2E1"]["validity"]], StringStartsQ[#, "baseIn"] &], dat["E2E1"]["validity"][#]["threshold"] == 1/100 &]];
ovNC = Association[(# -> capI[iv["nodeus"], iv[# <> "us"]]) & /@ {"E2E1S", "E2E1X", "p8S", "p8X", "E4E5S", "E4E5X"}];
Print["  node chart (usable) against the corner charts of the three arms at the bottom (usable): ", ivS /@ ovNC];
chk["A6: every arm meets the node chart: the usable ranges of E2&E1 (cubic), p8 (quadratic) and E4&E5 (quintic) overlap the node chart's usable range (Tier S from 199.25 / 199.25 / 199.328125, Tier X from 199.171875 / 199.171875 / 199.15625, up to 199 + 7/12)",
  AllTrue[Values[ovNC], #[[1]] < #[[2]] &]];

(* ======================================================================================================== *)
section["A7  coverage of each arm from the region of C upwards (usable ranges, fixed offsets) and the band of the quintic arm"];
covCubS = gapsOf[{iv["E2E1Sus"], iv["p1Sus"]}, iv["E2E1Sus"][[1]]];
covCubX = gapsOf[{iv["E2E1Xus"], iv["p1Sus"]}, iv["E2E1Xus"][[1]]];
covQuadS = gapsOf[{iv["p8Sus"]}, iv["p8Sus"][[1]]];
covQuS = gapsOf[{iv["E4E5Sus"], iv["E5E6Sus"], iv["E6E7Sus"], iv["p7us"]}, iv["E4E5Sus"][[1]]];
covQuX = gapsOf[{iv["E4E5Xus"], iv["E5E6Xus"], iv["E6E7Xus"], iv["p7us"]}, iv["E4E5Xus"][[1]]];
covQuPt = gapsOf[{iv["E4E5Xpt"], iv["E5E6Xpt"], iv["E6E7Xpt"], iv["p7pt"]}, iv["E4E5Xpt"][[1]]];
Print["  cubic {2,1}:      E2&E1 u p1 from ", fmtQ[iv["E2E1Sus"][[1]]], " (S) / ", fmtQ[iv["E2E1Xus"][[1]]], " (X): uncovered ", covCubS, " / ", covCubX,
  ";  overlap E2&E1 -> p1 ", ivS[capI[iv["E2E1Sus"], iv["p1Sus"]]], " (S), ", ivS[capI[iv["E2E1Xus"], iv["p1Sus"]]], " (X)"];
Print["  quadratic {8}:    p8 from ", fmtQ[iv["p8Sus"][[1]]], ": uncovered ", covQuadS];
Print["  quintic {4..7}:   Tier S uncovered ", covQuS, " = ", N[covQuS, 9]];
Print["                    Tier X uncovered ", covQuX, " = ", N[covQuX, 9]];
Print["                    pointwise (Tier X) uncovered ", covQuPt, " = ", N[covQuPt, 9]];
Print["                    overlaps: E4&E5 -> E5&E6 ", ivS[capI[iv["E4E5Xus"], iv["E5E6Xus"]]], " (X), ", ivS[capI[iv["E4E5Sus"], iv["E5E6Sus"]]], " (S);  E6&E7 -> p7 ",
  ivS[capI[iv["E6E7Xus"], iv["p7us"]]], " (X), ", ivS[capI[iv["E6E7Sus"], iv["p7us"]]], " (S), pointwise ", ivS[capI[iv["E6E7Xpt"], iv["p7pt"]]]];
chk["A7: the cubic arm is covered without gap from 199.25 (Tier S) / 199.171875 (Tier X) to +oo (E2&E1 up to 201.6875 / 201.796875, p1 from 200.109375 = 204 - 249/64)",
  covCubS === {} && covCubX === {} && capI[iv["E2E1Sus"], iv["p1Sus"]] == {12807/64, 3227/16} && capI[iv["E2E1Xus"], iv["p1Sus"]] == {12807/64, 12915/64}];
chk["A7: the quadratic arm is covered from 199.25 (S) / 199.171875 (X) to +oo by p8 alone", covQuadS === {} && gapsOf[{iv["p8Xus"]}, iv["p8Xus"][[1]]] === {}];
chk["A7: the quintic overlaps: E4&E5 -> E5&E6 on [201.140625, 201.84375] (X) and [201.15625, 201.671875] (S); E6&E7 -> p7 on [206, 207.734375] (X usable), [206, 207.4375] (S usable), [206, 207.796875] (pointwise)",
  capI[iv["E4E5Xus"], iv["E5E6Xus"]] == {12873/64, 6459/32} && capI[iv["E4E5Sus"], iv["E5E6Sus"]] == {6437/32, 12907/64} &&
   capI[iv["E6E7Xus"], iv["p7us"]] == {206, 13295/64} && capI[iv["E6E7Sus"], iv["p7us"]] == {206, 3319/16} && capI[iv["E6E7Xpt"], iv["p7pt"]] == {206, 13299/64}];
chk["A7 (FINDING, the band): with fixed offsets the quintic arm has exactly ONE uncovered interval, between E5&E6 and E6&E7: (203 + 17/32, 204 + 1/16) = (203.53125, 204.0625) Tier S, (203 + 45/64, 204 + 1/16) = (203.703125, 204.0625) Tier X usable, (203 + 49/64, 204) = (203.765625, 204) pointwise",
  covQuS == {{6513/32, 3265/16}} && covQuX == {{13037/64, 3265/16}} && covQuPt == {{13041/64, 204}}];
ctrl["A7: with a fictitious E6&E7 chart usable from 203 + 1/2 the quintic arm would be covered (the gap check is not vacuous)",
  gapsOf[{iv["E4E5Xus"], iv["E5E6Xus"], {203 + 1/2, 13295/64}, iv["p7us"]}, iv["E4E5Xus"][[1]]] === {}];
(* the band in the variable X := delta |lambda_E5E6| = e^{(L - 204) t} = 1/yh(E6&E7) (lambda_E6E7 = Q6^3 lambda_E5E6 exactly) *)
chk["A7: X := delta |lambda_{E5&E6}| = e^{(L - 204) t} equals 1/yh(E6&E7) = |lambda_{E6&E7}|/delta^2 exactly (Mp(E6&E7) = Q6^3 Mp(E5&E6), |Q6^3| = delta^3)",
  Simplify[Mp["E6&E7"]/Mp["E5&E6"]] === Qv[6]^3 && 3 ddE8[[6]] == 3];
thE56 = dat["E5E6"]["thresholdEnds"];
e56top = Select[Values[thE56], StringStartsQ[#["side"], "upper"] &];
e56topTab = {#["K"], #["cauchyRadius"], #["thetaBound"], #["phiBound"]} & /@ e56top;
Print["  E5&E6 upper threshold forms {X <= K e^r} pointwise, {X <= K} usable (Cauchy radius r): {K, r, Theta, Phi}: ", N[e56topTab, 5]];
thE67 = dat["E6E7supp"]["refined"];
Kp67 = thE67["thresholdLower"]["end"]; Ku67 = thE67["thresholdUpper"]["end"];
Print["  E6&E7 lower threshold (refined): {delta^2/|lambda| <= K'}, K' = ", Kp67, " (Theta <= ", fmt[thE67["thresholdLower"]["thetaBound"]], ", Phi <= ",
  fmt[thE67["thresholdLower"]["phiBound"]], "); upper: {delta^2 |lambda| <= K}, K = ", Ku67, " (Theta <= ", fmt[thE67["thresholdUpper"]["thetaBound"]], ")"];
e56UsMax = Max[Select[e56topTab, #[[2]] == 1/2 &][[All, 1]]];                      (* usable with Cauchy radius 1/2 *)
e56PtMax = Max[(#[[1]] expEncl[#[[2]]][[2]]) & /@ e56topTab];                        (* pointwise: the largest K e^r (upper enclosure) *)
e67UsLowX = {expEncl[1/2][[1]]/Kp67, expEncl[1/2][[2]]/Kp67};                         (* usable: yh <= K' e^{-1/2}, i.e. X >= e^{1/2}/K' *)
e67PtLowX = 1/Kp67;                                                                  (* pointwise: yh <= K', X >= 1/K' *)
Print["  in X = e^{(L - 204) t}, for every t >= 8: E5&E6 usable (radius 1/2) for X <= ", e56UsMax, ", pointwise for X <= ", N[e56PtMax, 8],
  ";  E6&E7 usable (radius 1/2) for X >= e^{1/2}/K' in ", N[e67UsLowX, 8], ", pointwise for X >= 1/K' = ", e67PtLowX, " = ", N[e67PtLowX, 8]];
chk["A7 (FINDING, the band in the variable X, every t >= 8): no USABLE chart of the quintic arm for X in (199/1000, (64/249) e^{1/2}) = (0.199, 0.4238) (levels (204 - log(1000/199)/t, 204 - (log(249/64) - 1/2)/t)); pointwise both charts on X in [64/249, 0.3281] but with t-independent O(1) bounds (Theta <= 6.70 resp. 1.28) that do not decay: the band does not close as t grows",
  e56UsMax == 199/1000 && e67UsLowX[[1]] > e56UsMax && e67PtLowX == 64/249 && e67PtLowX < e56PtMax < 33/100 &&
   Max[Select[e56top, #["cauchyRadius"] == 1/2 &][[All, "thetaBound"]]] > 6 && thE67["thresholdLower"]["thetaBound"] > 1];
ctrl["A7: the gap test is not vacuous: had E6&E7's lower threshold reached K' = 9 (instead of 249/64), its usable region would start at X = e^{1/2}/9 < 199/1000 and close the usable gap",
  expEncl[1/2][[2]]/9 < 199/1000];
asmRec["coverage"] = <|"cubicGapsS" -> covCubS, "cubicGapsX" -> covCubX, "quadraticGaps" -> covQuadS, "quinticGapsS" -> covQuS, "quinticGapsX" -> covQuX,
   "quinticGapsPointwise" -> covQuPt, "bandX" -> <|"usableUncovered" -> {199/1000, "(64/249) e^(1/2)"}, "pointwiseOverlap" -> {64/249, "0.3281 (= (199/1000) e^(1/2))"}|>|>;

(* ======================================================================================================== *)
section["A8  the threshold forms: t-uniform consequences at fixed levels (exact, grid 1/64) and the t from which each region is non-empty"];
(* at a fixed level S the scaled quantity e^{(S - Sc) t} decreases with t when S < Sc (resp. e^{-(S - Sc) t} when S > Sc): the condition at t = 8 gives all t >= 8 *)
uniformEnd[sStar_, K_, sign_, grid_, from_, to_] := Module[{js = Range[from, to], ok},   (* sign +1: e^{(S - sStar) 8} <= K; -1: e^{-(S - sStar) 8} <= K *)
   ok = Select[js, expEncl[sign 8 (#/grid - sStar)][[2]] <= K &];
   ok];
(* E5&E6 upper, Cauchy radius 1/2: X = e^{(S - 204) t} <= 199/1000 *)
okE56 = uniformEnd[204 - 203, 199/1000, +1, 64, 40, 64];  (* S = 203 + j/64 *)
s4thr = 203 + Max[okE56]/64;
chk["A8: E5&E6 (upper threshold K = 199/1000, r = 1/2) is usable at every fixed level S <= 203 + 51/64 for every t >= 8 (e^{-13/8} <= 199/1000), and not at 203 + 52/64 for t = 8 (e^{-3/2} > 199/1000): S_4 can reach 203 + 51/64 (with Theta <= 6.70 there)",
  s4thr == 203 + 51/64 && expEncl[-3/2][[1]] > 199/1000 && 51/64 >= 49/64];
(* E6&E7 lower (refined K' = 249/64), Cauchy-valid on yh <= K' e^{-1/2}: at S >= 204, yh = e^{(204 - S) t} <= 1 <= K' e^{-1/2} *)
chk["A8: E6&E7 (lower threshold K' = 249/64, Tier X conditions) is usable at every fixed level S >= 204 for every t >= 8 (yh <= 1 <= K' e^{-1/2}): with the fixed range, E6&E7 is usable on [204, 207.734375] for all t >= 8 (Theta <= 1.2795 below 204.0625)",
  expEncl[1/2][[2]] <= Kp67 && Kp67 == 249/64];
(* E4&E5 upper: delta |lambda| = e^{(S - 202) t} <= K, S = 201 + j/64 *)
e45top = Select[Values[dat["E4E5"]["thresholdEnds"]], StringStartsQ[#["side"], "upper"] &];
e45uni = Table[{e["K"], e["rW"], e["thetaBound"], 201 + Max[uniformEnd[1, e["K"], +1, 64, 40, 64]]/64}, {e, e45top}];
Print["  E4&E5 upper threshold forms {K, rW, Theta, t-uniform usable end}: ", N[e45uni, 6], "  (ends at or below the fixed Tier X usable end 201 + 27/32 add nothing)"];
chk["A8: E4&E5 upper thresholds give t-uniform usable ends 201 + 27/32 (K = 37/125, rW = 1/2, Theta <= 1.38: the fixed Tier X end), 201 + 29/32 (K = 267/500, rW = 9/10, Theta <= 4.59) and 201 + 59/64 (K = 587/1000, rW = 99/100, Theta <= 8.96)",
  MemberQ[e45uni, {37/125, 1/2, _, 201 + 27/32}] && MemberQ[e45uni, {267/500, 9/10, _, 201 + 29/32}] && MemberQ[e45uni, {587/1000, 99/100, _, 201 + 59/64}]];
(* E6&E7 upper (refined K = 63/320): Cauchy-valid yu <= K e^{-1/2}; S = 207 + j/64, yu = e^{-(208 - S) t} *)
okE67u = Select[Range[30, 64], expEncl[-8 (208 - 207 - #/64)][[2]] <= Ku67 expEncl[-1/2][[1]] &];
Print["  E6&E7 upper threshold (refined K = 63/320), t-uniform usable end: ", 207 + Max[okE67u]/64, " (the fixed Tier X usable end is 207 + 47/64)"];
chk["A8: the refined upper threshold of E6&E7 does not extend the t-uniform usable range beyond the fixed Tier X end 207 + 47/64 (its t-uniform end is 207 + 46/64); it gives 208 - (log(320/63) + 1/2)/t for t > 8",
  207 + Max[okE67u]/64 == 207 + 46/64];
(* the t from which each region (as stored) is non-empty beyond the widened fixed range (v-att F5) *)
nonEmptyAt8[cOff_, sW_, K_, r_, kind_] := Module[{x = If[kind === "lower", -(cOff + sW) 8 - r, (sW - cOff) 8 - r]},   (* region non-empty at t = 8 iff e^x <= K *)
   Which[expEncl[x][[2]] <= K, True, expEncl[x][[1]] > K, False, True, Indeterminate]];
tStar[cOff_, sW_, K_, r_, kind_] := N[Max[0, -(Log[K] + r)/If[kind === "lower", cOff + sW, cOff - sW]], 6];
regs = Join[
   Table[{"E4&E5 " <> e["side"], e["K"], If[KeyExistsQ[e, "rW"], e["rW"], "-"], nonEmptyAt8[If[StringStartsQ[e["side"], "lower"], 2, 1],
      If[StringStartsQ[e["side"], "lower"], -61/32, 29/32], e["K"], 1/2, If[StringStartsQ[e["side"], "lower"], "lower", "upper"]],
     tStar[If[StringStartsQ[e["side"], "lower"], 2, 1], If[StringStartsQ[e["side"], "lower"], -61/32, 29/32], e["K"], 1/2, If[StringStartsQ[e["side"], "lower"], "lower", "upper"]]},
    {e, Values[dat["E4E5"]["thresholdEnds"]]}],
   Table[{"E5&E6 " <> e["side"], e["K"], e["cauchyRadius"], nonEmptyAt8[If[StringStartsQ[e["side"], "lower"], 2, 1],
      If[StringStartsQ[e["side"], "lower"], -123/64, 49/64], e["K"], If[StringStartsQ[e["side"], "lower"], 1/2, e["cauchyRadius"]], If[StringStartsQ[e["side"], "lower"], "lower", "upper"]],
     tStar[If[StringStartsQ[e["side"], "lower"], 2, 1], If[StringStartsQ[e["side"], "lower"], -123/64, 49/64], e["K"], If[StringStartsQ[e["side"], "lower"], 1/2, e["cauchyRadius"]],
      If[StringStartsQ[e["side"], "lower"], "lower", "upper"]]}, {e, Values[thE56]}]];
Do[Print["    ", StringPadRight[rr[[1]], 44], " K = ", StringPadRight[ToString[rr[[2]], InputForm], 9], " (rW or r = ", rr[[3]], "):  non-empty at t = 8: ", rr[[4]],
   ";  non-empty from t = ", rr[[5]]], {rr, regs}];
emptyAt8 = Select[regs, #[[4]] === False &];
chk["A8 (v-att F5): exactly six of the stored threshold regions are EMPTY at t = 8 (E4&E5 lower and upper with K = 1/8 and 1/4 (rW = 1/2); E5&E6 lower with K = 1/8 and 1/4); every largest K is non-empty at t = 8; none is undecided",
  Length[emptyAt8] == 6 && Sort[emptyAt8[[All, 2]]] === {1/8, 1/8, 1/8, 1/4, 1/4, 1/4} && FreeQ[regs[[All, 4]], Indeterminate] &&
   AllTrue[Select[regs, MemberQ[{543/1000, 281/500, 37/125, 267/500, 587/1000, 43/125, 199/1000, 51/200, 289/1000, 41/125}, #[[2]]] &], #[[4]] === True &]];
ctrl["A8: the emptiness test is not vacuous: the E5&E6 lower region with K = 1/8 is empty at t = 8 but non-empty at t = 21",
  nonEmptyAt8[2, -123/64, 1/8, 1/2, "lower"] === False && expEncl[-(2 - 123/64) 21 - 1/2][[2]] <= 1/8];
asmRec["thresholds"] = <|"S4uniform" -> s4thr, "E6E7lowerUniformFrom" -> 204, "E4E5upperUniform" -> e45uni, "E6E7upperUniform" -> 207 + Max[okE67u]/64,
   "regions" -> regs|>;

(* ======================================================================================================== *)
section["A9  the admissible windows of the split points S_0 .. S_6 and of the handovers (constraints on the split set S of workflow 5)"];
(* regions: B_C = (-oo, S_0], B_E2&E1 = [S_0, S_1], B_E4&E5 = [S_1, S_2], B_p8 = [S_2, S_3], B_E5&E6 = [S_3, S_4], B_p1 = [S_4, S_5], B_E6&E7 = [S_5, S_6],
   B_p7 = [S_6, oo), with 199 < S_0 < 200 < S_1 < 201 < S_2 < 202 < S_3 < 203 < S_4 < 204 < S_5 < 206 < S_6 < 210.  Constraints: the corner chart of p is
   usable on B_p (corner part, Cauchy bounds); every other arm is covered at every level of B_p by a usable chart (rest; Cauchy bounds of theta_A);
   the base part above S_0 by N2(c) (from 199 + 17/96); B_C by the node chart (usable). *)
w0X = capW[openW[199, 200], closedW[iv["nodeus"]], closedW[iv["upperRootDer"]], closedW[iv["E2E1Xus"]], closedW[iv["p8Xus"]], closedW[iv["E4E5Xus"]]];
w0S = capW[openW[199, 200], closedW[iv["nodeus"]], closedW[iv["upperRootDer"]], closedW[iv["E2E1Sus"]], closedW[iv["p8Sus"]], closedW[iv["E4E5Sus"]]];
w0W = capW[openW[199, 200], closedW[iv["nodeWideus"]], closedW[iv["upperRootDer"]], closedW[iv["E2E1Xus"]], closedW[iv["p8Xus"]], closedW[iv["E4E5Xus"]]];
w1 = capW[openW[200, 201], closedW[iv["E2E1Sus"]], closedW[iv["E4E5Sus"]]];
w2S = capW[openW[201, 202], closedW[iv["E4E5Sus"]], closedW[iv["p8Sus"]]];
w2X = capW[openW[201, 202], closedW[iv["E4E5Xus"]], closedW[iv["p8Xus"]]];
w3 = capW[openW[202, 203], closedW[iv["p8Sus"]], closedW[iv["E5E6Sus"]]];
w4S = capW[openW[203, 204], closedW[iv["E5E6Sus"]], closedW[iv["p1Sus"]]];
w4X = capW[openW[203, 204], closedW[iv["E5E6Xus"]], closedW[iv["p1Sus"]]];
w4T = capW[openW[203, 204], closedW[{iv["E5E6Xus"][[1]], s4thr}], closedW[iv["p1Sus"]]];
w5 = capW[openW[204, 206], closedW[iv["p1Sus"]], closedW[iv["E6E7Xus"]]];
w5T = capW[openW[204, 206], closedW[iv["p1Sus"]], closedW[{204, iv["E6E7Xus"][[2]]}]];
w6X = capW[openW[206, 210], closedW[iv["E6E7Xus"]], closedW[iv["p7us"]]];
w6S = capW[openW[206, 210], closedW[iv["E6E7Sus"]], closedW[iv["p7us"]]];
w6R = capW[openW[206, 210], closedW[iv["E6E7Srefus"]], closedW[iv["p7us"]]];
(* the other arms in each region (rest): covered by a usable chart at every level of the region for every admissible S *)
restOK = And[
   (* B_E2&E1: quadratic via p8, quintic via E4&E5 (or the node chart's N3 (d)), base via N2(c) *)
   iv["p8Xus"][[1]] <= w0X[[1]] && iv["E4E5Xus"][[1]] <= w0X[[1]] && iv["E4E5Xus"][[2]] >= 201,
   (* B_E4&E5, B_p8, B_E5&E6, B_E6&E7, B_p7: the cubic arm via E2&E1 u p1 (covers from 199.25), quadratic via p8 (from 199.25) *)
   gapsOf[{iv["E2E1Sus"], iv["p1Sus"]}, 200] === {} && iv["p8Sus"][[1]] < 200,
   (* B_p8 = [S_2, S_3] in (201, 203): the quintic arm via E4&E5 u E5&E6 = [199.33, 203.53] (Tier S) *)
   gapsOf[{iv["E4E5Sus"], iv["E5E6Sus"]}, 201] === {{iv["E5E6Sus"][[2]], Infinity}} && iv["E5E6Sus"][[2]] > 203];
chk["A9: in every region the other arms are covered by usable charts for every admissible split set (cubic E2&E1 u p1 from 199.25; quadratic p8 from 199.25; quintic E4&E5 in B_E2&E1, E4&E5 u E5&E6 in B_E4&E5, B_p8; E6&E7 u p7 in B_E6&E7, B_p7), EXCEPT the quintic arm in B_p1 (the band, below)",
  restOK];
Print["  S_0 (C | E2&E1)        Tier X: ", wS[w0X], ";  Tier S: ", wS[w0S], ";  wide node chart (Tier X): ", wS[w0W]];
Print["  S_1 (E2&E1 | E4&E5)    ", wS[w1]];
Print["  S_2 (E4&E5 | p8)       Tier X: ", wS[w2X], ";  Tier S: ", wS[w2S], ";  threshold forms: up to 201 + 29/32 (Theta <= 4.59), 201 + 59/64 (Theta <= 8.96)"];
Print["  S_3 (p8 | E5&E6)       ", wS[w3]];
Print["  S_4 (E5&E6 | p1)       Tier X: ", wS[w4X], ";  Tier S: ", wS[w4S], ";  threshold (K = 199/1000, r = 1/2, Theta <= 6.70): ", wS[w4T]];
Print["  S_5 (p1 | E6&E7)       fixed ranges: ", wS[w5], ";  with E6&E7's lower threshold: ", wS[w5T]];
Print["  S_6 (E6&E7 | p7)       Tier X: ", wS[w6X], ";  Tier S: ", wS[w6S], ";  Tier S refined: ", wS[w6R]];
chk["A9: S_0 window: [199 + 17/96, 199 + 7/12] with Tier X corner charts (the lower end is N2(c), the derivative bound of the base part above S_0); [199 + 21/64, 199 + 7/12] if Tier S is required (E4&E5); [199 + 17/96, 199 + 3/4] with the wide node chart",
  w0X == {199 + 17/96, 199 + 7/12, False, False} && w0S == {199 + 21/64, 199 + 7/12, False, False} && w0W == {199 + 17/96, 199 + 3/4, False, False}];
chk["A9: S_1 in (200, 201) and S_3 in (202, 203): unconstrained by the charts", w1 == {200, 201, True, True} && w3 == {202, 203, True, True}];
chk["A9: S_2 window: (201, 201 + 27/32] (Tier X), (201, 201 + 43/64] (Tier S): the E4&E5 chart must cover B_E4&E5", w2X == {201, 201 + 27/32, True, False} && w2S == {201, 201 + 43/64, True, False}];
chk["A9: S_4 window: (203, 203 + 45/64] (Tier X), (203, 203 + 17/32] (Tier S), (203, 203 + 51/64] with E5&E6's upper threshold form",
  w4X == {203, 203 + 45/64, True, False} && w4S == {203, 203 + 17/32, True, False} && w4T == {203, 203 + 51/64, True, False}];
chk["A9: S_5 window: [204 + 1/16, 206) with the fixed ranges, (204, 206) with E6&E7's lower threshold form (Theta <= 1.2795 below 204 + 1/16)",
  w5 == {204 + 1/16, 206, False, True} && w5T == {204, 206, True, True}];
chk["A9: S_6 window: (206, 207 + 47/64] (Tier X), (206, 207 + 7/16] (Tier S), (206, 206 + 1549/1024 - 1/16] (Tier S refined): the E6&E7 -> p7 handover is at S_6 itself (the quintic arm is the corner arm on both sides)",
  w6X == {206, 207 + 47/64, True, False} && w6S == {206, 207 + 7/16, True, False} && w6R == {206, 206 + 1549/1024 - 1/16, True, False}];
(* the handovers *)
hCubS = capI[iv["E2E1Sus"], iv["p1Sus"]]; hCubX = capI[iv["E2E1Xus"], iv["p1Sus"]];
hQ1X = capI[iv["E4E5Xus"], iv["E5E6Xus"]]; hQ1S = capI[iv["E4E5Sus"], iv["E5E6Sus"]];
hQ3X = capI[iv["E6E7Xus"], iv["p7us"]];
chk["A9: the cubic handover E2&E1 -> p1 (in a region where the cubic arm is a rest arm, or at S_1): any level of [200.109375, 201.6875] (Tier S; Tier X to 201.796875); it meets [S_1, S_4] for every admissible S",
  hCubS == {12807/64, 3227/16} && hCubX == {12807/64, 12915/64} && hCubS[[1]] < 201 < hCubS[[2]]];
chk["A9: the quintic handover E4&E5 -> E5&E6 (in B_p8, or at S_2): [201.140625, 201.84375] (Tier X), [201.15625, 201.671875] (Tier S); it meets [S_2, S_3] whenever S_2 lies in its window",
  hQ1X == {12873/64, 6459/32} && hQ1S == {6437/32, 12907/64} && hQ1X[[2]] == w2X[[2]] && hQ1S[[2]] == w2S[[2]]];
chk["A9: the quintic handover E6&E7 -> p7: the usable ranges overlap on [206, 207.734375] (Tier X), so S_6 in (206, 207 + 47/64]: the 206 -> 210 handover is CONFIRMED (no band); at 206 itself the p7 chart is usable but its rate is 0 (Vieta bound 0.108986)",
  hQ3X == {206, 13295/64} && w6X[[2]] == hQ3X[[2]] && dat["p7"]["lowerBounds"]["phiAt206"] > 1/10];
bandFix = covQuX[[1]];
chk["A9 (FINDING, the band): the uncovered usable set of the quintic arm, (203 + 45/64, 204 + 1/16) with fixed ranges and (203 + 51/64, 204) at fixed levels with the threshold forms, lies in the interior of B_p1 = [S_4, S_5] for EVERY admissible split set (S_4 <= 203 + 51/64 < 204 < S_5): the quintic arm is a REST arm there (p1, at level 204, is a corner of the cubic arm), so the band is needed only in the rest bound of B_p1, not as a region without corner",
  w4T[[2]] <= s4thr && s4thr < 204 && bandFix[[1]] >= w4X[[2]] && bandFix[[2]] == w5[[1]] && Lp["p1"] == 204];
ctrl["A9: with the E2&E1 chart usable only up to 200 + 1/2 the S_1 window would still be non-empty, but with it ending at 200 - 1/64 it would be empty",
  nonEmpty[capW[openW[200, 201], closedW[{iv["E2E1Sus"][[1]], 200 + 1/2}], closedW[iv["E4E5Sus"]]]] && ! nonEmpty[capW[openW[200, 201], closedW[{iv["E2E1Sus"][[1]], 200 - 1/64}], closedW[iv["E4E5Sus"]]]]];
ctrl["A9: with the node chart's usable end at 199 + 1/8 the S_0 window would be empty", ! nonEmpty[capW[openW[199, 200], closedW[{-Infinity, 199 + 1/8}], closedW[iv["upperRootDer"]], closedW[iv["E2E1Xus"]], closedW[iv["p8Xus"]], closedW[iv["E4E5Xus"]]]]];
ctrl["A9: with p7 usable only from 207 + 3/4 the S_6 window would be empty (the overlap check is not vacuous)", ! nonEmpty[capW[openW[206, 210], closedW[iv["E6E7Xus"]], closedW[{207 + 3/4, Infinity}]]]];
asmRec["windows"] = <|"S0" -> <|"X" -> w0X, "S" -> w0S, "wideNode" -> w0W|>, "S1" -> w1, "S2" -> <|"X" -> w2X, "S" -> w2S|>, "S3" -> w3,
   "S4" -> <|"X" -> w4X, "S" -> w4S, "threshold" -> w4T|>, "S5" -> <|"fixed" -> w5, "threshold" -> w5T|>, "S6" -> <|"X" -> w6X, "S" -> w6S, "Sref" -> w6R|>,
   "note" -> "{lo, hi, loOpen, hiOpen}; regions B_C = (-oo, S0], B_E2E1 = [S0, S1], B_E4E5 = [S1, S2], B_p8 = [S2, S3], B_E5E6 = [S3, S4], B_p1 = [S4, S5], B_E6E7 = [S5, S6], B_p7 = [S6, oo)"|>;
asmRec["handovers"] = <|"cubic E2E1->p1" -> <|"S" -> hCubS, "X" -> hCubX|>, "quintic E4E5->E5E6" -> <|"X" -> hQ1X, "S" -> hQ1S|>,
   "quintic E5E6->E6E7" -> <|"band" -> True, "fixedGapX" -> bandFix, "fixedGapS" -> covQuS[[1]], "pointwiseGap" -> covQuPt[[1]], "fixedLevelGapThreshold" -> {"204 - log(1000/199)/8", 204}|>,
   "quintic E6E7->p7" -> <|"X" -> hQ3X, "S" -> capI[iv["E6E7Sus"], iv["p7us"]], "pointwise" -> capI[iv["E6E7Xpt"], iv["p7pt"]]|>|>;

(* ======================================================================================================== *)
section["A10  d12 (D1-D2) against the corner data"];
d12 = dat["d12"];
colLev = Association[Thread[d12["columnOrder"] -> d12["levels"]]];
colPh = Association[Thread[d12["columnOrder"] -> d12["phasesOverPi"]]];
chk["A10: d12's column levels equal the table: E2&E1 200, p1 204, E4&E5 201, E5&E6 203, E6&E7 206, p7 210, p8 202, 1_C and omega_C 199",
  AllTrue[isoC, colLev[#] == Lp[#] &] && colLev["1_C"] == 199 && colLev["omega_C"] == 199];
chk["A10: d12's phases arg kappa_c/pi equal the table's phaseOverPi (the seven points and C)", AllTrue[isoC, colPh[#] == cornersT[#]["phaseOverPi"] &] &&
   colPh["1_C"] == cornersT["C-"]["phaseOverPi"] && colPh["omega_C"] == cornersT["C-"]["phaseOverPi"]];
chk["A10: d12's level gaps to C are levels - 199 = (1, 5, 2, 4, 7, 11, 3, 0, 0); the largest is 11 (p7, the top corner)",
  d12["levelGapsToC"] == d12["levels"] - 199 && Max[d12["levelGapsToC"]] == 11 && d12["levelGapsToC"][[6]] == 11];
pjw = d12["PJnegativeWindow"];
chk["A10: the largest element of P_J n {Re h < 0} is -1/4, so every strip -a* < Re h < 0 with a* <= 1/4 lies in Omega", ListQ[pjw] && Max[pjw] == -1/4];
ctrl["A10: -1/5 is not in P_J while -1/4 and -1/3 are", ! MemberQ[pjw, -1/5] && MemberQ[pjw, -1/4] && MemberQ[pjw, -1/3]];
chk["A10: the tail coefficients of the thimbles are dim(b)/30 (group data dims, labels 1, 2, 2', 3, 3', 4, 4', 5, 6)",
  irrG === d12["rowOrderLabels"] && AllTrue[Range[9], d12["tailCoefficients"][irrG[[#]]] == dimsG[[#]]/30 &]];
chk["A10: d12's runs of record recorded in d12.m: d12-a {84, 0, 23, 23}, d12-b {45, 0, 9, 9}; det R = -4 q^210",
  d12["checks"]["d12-a"] == {84, 0, 23, 23} && d12["checks"]["d12-b"] == {45, 0, 9, 9} && Expand[d12["detR"] + 4 q^210] === 0];
chk["A10: the corner labels of the columns are the table's (E2&E1 4', p1 2', E4&E5 5, E5&E6 4, E6&E7 3, p7 2, p8 3'; C 1 and 6)",
  (cornersT[#]["label"] & /@ isoC) === {"4'", "2'", "5", "4", "3", "2", "3'"}];

(* ======================================================================================================== *)
section["A11  the final logs of the six agents and of v-ver's reruns: ALL CHECKS PASSED, no FAIL line, 0 failed, all controls detected"];
finalLogs = <|
   "d12" -> {"d12/logs/d12-a-3.log", "d12/logs/d12-b-3.log", "d12/logs/d12-c-4.log"},
   "d3-node" -> {"d3-node/logs/d8n-a.log", "d3-node/logs/d8n-b-t8.log", "d3-node/logs/d8n-b-t8-c1o16.log", "d3-node/logs/d8n-c-t8.log", "d3-node/logs/d8n-c-t10.log",
     "d3-node/logs/d8n-c-t15.log", "d3-node/logs/d8n-c-t20.log", "d3-node/logs/d8n-inspect.log"},
   "d3-cub" -> {"d3-cub/logs/d3-a.log", "d3-cub/logs/d3-b.log", "d3-cub/logs/d3-c-E2E1-t8.log", "d3-cub/logs/d3-c-E2E1-t12-16.log", "d3-cub/logs/d3-c-p1-t8.log",
     "d3-cub/logs/d3-c-p1-t12-16.log", "d3-cub/logs/d3-c-p8-t8.log", "d3-cub/logs/d3-c-p8-t12-16.log"},
   "d3-quint" -> {"d3-quint/logs/d3qi-a.log", "d3-quint/logs/d3qi-b.log", "d3-quint/logs/d3qi-c.log", "d3-quint/logs/d3qi-d.log"},
   "d3-a3" -> {"d3-a3/logs/e67-a.log", "d3-a3/logs/e67-b-pilot.log", "d3-a3/logs/e67-b.log", "d3-a3/logs/e67-c.log", "d3-a3/logs/e67-d.log", "d3-a3/logs/e67-info.log",
     "d3-a3/logs/e67-e.log", "d3-a3/rerun-17oct/logs/e67-a.log", "d3-a3/rerun-17oct/logs/e67-b-pilot.log", "d3-a3/rerun-17oct/logs/e67-b.log",
     "d3-a3/rerun-17oct/logs/e67-c.log", "d3-a3/rerun-17oct/logs/e67-d.log", "d3-a3/rerun-17oct/logs/e67-info.log"},
   "d3-a4" -> {"d3-a4/logs/d3a4-a.log", "d3-a4/logs/d3a4-b.log", "d3-a4/logs/d3a4-b-info-t7-final.log", "d3-a4/logs/d3a4-c.log", "d3-a4/logs/d3a4-e.log",
     "d3-a4/logs/d3a4-d-t8.log", "d3-a4/rerun/logs/d3a4-d-t12.log", "d3-a4/rerun/logs/d3a4-d-t16.log", "d3-a4/logs/d3a4-f-t8.log", "d3-a4/logs/d3a4-f-t12.log",
     "d3-a4/logs/d3a4-f-t16.log", "d3-a4/rerun/logs/d3a4-a.log", "d3-a4/rerun/logs/d3a4-b.log", "d3-a4/rerun/logs/d3a4-b-info-t7.log", "d3-a4/rerun/logs/d3a4-c.log",
     "d3-a4/rerun/logs/d3a4-d-t8.log"},
   "v-ver" -> Join[("v-ver/logs/" <> FileNameTake[#]) & /@ Global`pkgFileNames["rr-*.log", wf4 <> "v-ver/logs"], ("v-ver/logs/" <> FileNameTake[#]) & /@ Global`pkgFileNames["v8-*.log", wf4 <> "v-ver/logs"]],
   "v-att" -> {"v-att/logs/vatt-wdvv.log", "v-att/logs/vatt-mono.log", "v-att/logs/vatt-a4cover.log", "v-att/logs/vatt-misc.log"}|>;
logRes = Association[Flatten[KeyValueMap[Function[{ag, fs}, (# -> logVerdict[wf4 <> #]) & /@ fs], finalLogs]]];
Do[Module[{fs = finalLogs[ag], ok, nc, nk},
   ok = Count[fs, f_ /; logOK[logRes[f]]]; nc = Total[(logRes[#]["checks"][[1]]) & /@ Select[fs, logOK[logRes[#]] &]];
   nk = Total[(logRes[#]["controls"][[2]]) & /@ Select[fs, logOK[logRes[#]] &]];
   Print["  ", StringPadRight[ag, 9], " ", Length[fs], " logs, ", ok, " pass;  PASS lines ", nc, ", controls ", nk, If[ok < Length[fs], "   NOT OK: " <> ToString[Select[fs, ! logOK[logRes[#]] &]], ""]]],
  {ag, Keys[finalLogs]}];
agentKeys = {"d12", "d3-node", "d3-cub", "d3-quint", "d3-a3", "d3-a4"};
totC = Total[(logRes[#]["checks"][[1]]) & /@ Flatten[finalLogs /@ agentKeys]]; totK = Total[(logRes[#]["controls"][[2]]) & /@ Flatten[finalLogs /@ agentKeys]];
chk["A11: every final log of record of the six agents (" <> ToString[Length[Flatten[finalLogs /@ agentKeys]]] <> " logs; " <> ToString[totC] <> " PASS lines, " <>
   ToString[totK] <> " controls) ends ALL CHECKS PASSED, has no FAIL line in column 0, 0 failed checks, all its controls detected and no time or memory limit",
  AllTrue[Flatten[finalLogs /@ agentKeys], logOK[logRes[#]] &]];
chk["A11: every rerun and stress-test log of v-ver (" <> ToString[Length[finalLogs["v-ver"]]] <> " logs) and the four independent-check logs of v-att pass the same test",
  Length[finalLogs["v-ver"]] >= 40 && AllTrue[Join[finalLogs["v-ver"], finalLogs["v-att"]], logOK[logRes[#]] &]];
ctrl["A11: development logs with a failure are rejected by the same test: d12/logs/d12-b-1.log (SOME CHECKS FAILED), d3-node/logs/d8n-b-pilot1.log (1 failed), d3-a4/logs/d3a4-a-run1.log (2 failed), d3-quint/logs/dev/d3qi-b-run1.log (1 failed)",
  AllTrue[{"d12/logs/d12-b-1.log", "d3-node/logs/d8n-b-pilot1.log", "d3-a4/logs/d3a4-a-run1.log", "d3-quint/logs/dev/d3qi-b-run1.log"}, Global`pkgFileExistsQ[wf4 <> #] && ! logOK[logVerdict[wf4 <> #]] &]];
ctrl["A11: a log that hit a time limit is rejected (d3-quint/logs/dev/d3qi-c-45-run1-timelimit.log)", ! logOK[logVerdict[wf4 <> "d3-quint/logs/dev/d3qi-c-45-run1-timelimit.log"]]];
asmRec["logs"] = Association[KeyValueMap[#1 -> {sha[wf4 <> #1], #2["checks"], #2["controls"]} &, logRes]];

(* ======================================================================================================== *)
section["the assembly record"];
asmRec["tD"] = 8;
asmRec["pending"] = pending;
asmRec["note"] = "agent d3-asm of lr8d4 (d8asm-a.wls): the assembly of workflow 4 for workflow 5. Offsets and levels exact; windows {lo, hi, loOpen, hiOpen}; usable = with Cauchy bounds of radius 1/2 in log lambda (pointwise ranges shrunk by 1/16); 'threshold' entries use the t-dependent threshold forms at fixed levels, certified for all t >= 8 from t = 8 (monotone in t). See REPORT.txt.";
asmFile = myDir <> "data/d8asm-a.m";
Global`pkgPut[asmRec, asmFile];
Print["  wrote ", asmFile, "  (", Global`pkgFileByteCount[asmFile], " bytes, sha256 ", sha[asmFile], ")"];
chk["the assembly record data/d8asm-a.m reads back with the windows and the band", Module[{back = Global`pkgGet[asmFile]}, AssociationQ[back] && back["windows"]["S4"]["X"] == w4X &&
    back["handovers"]["quintic E5E6->E6E7"]["band"] === True]];
summaryExit[];
