(* ---- TypeECRC scripts package, folder e7-iritani (the Iritani form of the CRC for E7, G = 2O: U_K = M_K, symplecticity).
   This block was inserted by the packer (tools/pack-e7i.pl); the script below it is the original one with the path rewrites listed in
   e7-iritani/PACKAGE.txt (tools/unpack-e7i.pl rebuilds the original byte for byte).  The package is located from this script's own
   path (the first element of $ScriptCommandLine, under "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth
   folders below scripts/e7-iritani.  <rel> below = a path relative to the work/ folder of the original runs (project files outside work/
   and scripts/data: project/<path>; files of the session scratchpad that were never copied into work/: scratchpad/<path>).
     pkgIRoot = scripts/e7-iritani        the packaged scripts and libraries, at <rel>
     pkgSP    = scripts/e7-iritani/data   verbatim: the inputs, the original outputs and a copy of every packaged script and library, at <rel>
     pkgData  = scripts/data              the shared data (e7/, e7lg/, e6/)
     pkgOut   = scripts/out/e7-iritani    everything the scripts write, at <rel> (scripts/data targets under pkgOut/scripts-data)
   The project folder and the session scratchpad of the original runs are replaced by two virtual folders that are never created,
   pkgVProj = pkgIRoot/@project and pkgVSP = pkgIRoot/@scratchpad (Global`TCProj = pkgVProj and Global`TCWork = pkgVProj/work replace the
   location block of the archived sources).  Every file operation of the scripts goes through a wrapper (pkgGet, pkgImport, pkgPut,
   pkgPutAppend, pkgExport, pkgDumpSave, pkgCreateDirectory, pkgFileHash, pkgFileExistsQ, pkgDirectoryQ, pkgFileByteCount, pkgFileNames,
   pkgReadString, pkgReadList, pkgOpenRead, pkgOpenWrite, pkgOpenAppend) that maps a path under pkgVProj/scripts/data to pkgData, and a
   path under pkgVProj/work, pkgVProj, pkgVSP (e7lr, e7lr2, ..., e7lr6 = route2e7/lr7, lr7c1, lr7c23, lr7d4, lr7d5, lr7m6), pkgIRoot (the
   self-located folders of the scripts), pkgSP or pkgOut to its <rel>; other paths are left alone.  Then
     WRITE  -> pkgOut/<rel>, printed once as "[pkg] write -> ..."; no shipped file is ever written.
     READ   (Get of a data file, Import, FileHash, FileByteCount, FileExistsQ, ReadString, ReadList, OpenRead), the first that applies:
            a file this run has written -> pkgOut/<rel>;  <rel> in pkgVerbatim -> the shipped copy;  the final log of a run-list entry
            (tools/origlogs.txt) -> the regenerated log scripts/logs/<tag>.log if it exists;  a file an earlier run wrote -> pkgOut/<rel>;
            else the shipped copy pkgSP/<rel> (a log: pkgIRoot/logs-original/<rel>).  Reads from pkgOut or scripts/logs are printed
            once as "[pkg] read <- ...".  A packaged script or library that is hashed or read as text is read from its verbatim copy.
     LOAD   (Get of a .wl or .wls) -> the packaged copy pkgIRoot/<rel> if there is one, else as READ.
     pkgFileNames lists the files of pkgOut/<rel> and pkgSP/<rel> together; pkgDirectoryQ is True if either folder exists.
   pkgVerbatim (set below by the packer for this script) = the <rel> and folder prefixes read from the shipped copies even when a
   regenerated copy exists: outputs that store machine paths or hashes of rewritten files or of logs, and the record trees that this
   script audits (PACKAGE.txt, README.txt).  ---- *)
Global`pkgDepth = 3;
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m"};
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e7-iritani";
Global`pkgVProj = Global`pkgIRoot <> "/@project";
Global`pkgVSP = Global`pkgIRoot <> "/@scratchpad";
Global`TCProj = Global`pkgVProj; Global`TCWork = Global`pkgVProj <> "/work";
(* private copies: the scripts may reassign the Global` names (e7lg-rays.wls sets pkgData), the wrappers use these *)
pkgE7`iroot = Global`pkgIRoot; pkgE7`root = Global`pkgRoot; pkgE7`pdata = Global`pkgData; pkgE7`sp = Global`pkgSP;
pkgE7`out = Global`pkgOut; pkgE7`lo = Global`pkgIRoot <> "/logs-original"; pkgE7`vproj = Global`pkgVProj; pkgE7`vsp = Global`pkgVSP;
pkgE7`verb = Global`pkgVerbatim; pkgE7`wrote = <||>; pkgE7`noted = <||>; pkgE7`win = StringStartsQ[$OperatingSystem, "Windows"];
If[! DirectoryQ[pkgE7`sp] || ! FileExistsQ[pkgE7`pdata <> "/e7/e7-group-data.m"],
  Print["FAIL  [pkg] package data not found (", pkgE7`sp, ", ", pkgE7`pdata, "/e7/e7-group-data.m)"]; Exit[2]];
If[! DirectoryQ[pkgE7`out], Quiet[CreateDirectory[pkgE7`out, CreateIntermediateDirectories -> True]]];
pkgE7`canon[pkP_String] := Module[{pkS = StringReplace[pkP, "\\" -> "/"], pkLead = "", pkAcc = {}},
   Which[StringStartsQ[pkS, "//"], pkLead = "//"; pkS = StringDrop[pkS, 2], StringStartsQ[pkS, "/"], pkLead = "/"; pkS = StringDrop[pkS, 1]];
   Do[Which[pkQ === ".", Null, pkQ === ".." && pkAcc =!= {} && Last[pkAcc] =!= "..", pkAcc = Most[pkAcc], True, AppendTo[pkAcc, pkQ]],
    {pkQ, StringSplit[pkS, "/"]}];
   pkLead <> StringRiffle[pkAcc, "/"]];
pkgE7`under[pkG_String, pkR_String] := StringStartsQ[pkG <> "/", pkR <> "/", IgnoreCase -> pkgE7`win];
pkgE7`rest[pkG_String, pkR_String] := If[StringLength[pkG] <= StringLength[pkR] + 1, "", StringDrop[pkG, StringLength[pkR] + 1]];
pkgE7`sprel[pkX_String] := Module[{pkF = If[pkX === "", "", First[StringSplit[pkX, "/"]]], pkT},
   pkT = StringDrop[pkX, StringLength[pkF]];
   Switch[pkF, "e7lr", "route2e7/lr7" <> pkT, "e7lr2", "route2e7/lr7c1" <> pkT, "e7lr3", "route2e7/lr7c23" <> pkT, "e7lr4", "route2e7/lr7d4" <> pkT,
    "e7lr5", "route2e7/lr7d5" <> pkT, "e7lr6", "route2e7/lr7m6" <> pkT, _, "scratchpad/" <> pkX]];
(* the class of a path: {"pdata", path below scripts/data} | {"w", <rel>} | {"none", path} *)
pkgE7`cls[pkF_String] := Module[{pkG = pkgE7`canon[pkF]},
   Which[
    pkgE7`under[pkG, pkgE7`vproj <> "/scripts/data"], {"pdata", pkgE7`rest[pkG, pkgE7`vproj <> "/scripts/data"]},
    pkgE7`under[pkG, pkgE7`vproj <> "/work"], {"w", pkgE7`rest[pkG, pkgE7`vproj <> "/work"]},
    pkgE7`under[pkG, pkgE7`vproj], {"w", "project/" <> pkgE7`rest[pkG, pkgE7`vproj]},
    pkgE7`under[pkG, pkgE7`vsp], {"w", pkgE7`sprel[pkgE7`rest[pkG, pkgE7`vsp]]},
    pkgE7`under[pkG, pkgE7`out], {"w", pkgE7`rest[pkG, pkgE7`out]},
    pkgE7`under[pkG, pkgE7`sp], {"w", pkgE7`rest[pkG, pkgE7`sp]},
    pkgE7`under[pkG, pkgE7`lo] || pkgE7`under[pkG, pkgE7`iroot <> "/tools"], {"none", pkF},
    pkgE7`under[pkG, pkgE7`iroot], {"w", pkgE7`rest[pkG, pkgE7`iroot]},
    True, {"none", pkF}]];
pkgE7`cls[pkF_] := {"none", pkF};
pkgE7`shipP[pkR_String] := pkgE7`sp <> "/" <> pkR; pkgE7`outP[pkR_String] := pkgE7`out <> "/" <> pkR;
pkgE7`codeP[pkR_String] := pkgE7`iroot <> "/" <> pkR; pkgE7`logP[pkR_String] := pkgE7`lo <> "/" <> pkR;
pkgE7`ship[pkR_String] := Which[FileExistsQ[pkgE7`shipP[pkR]], pkgE7`shipP[pkR], FileExistsQ[pkgE7`logP[pkR]], pkgE7`logP[pkR], True, pkgE7`shipP[pkR]];
pkgE7`verbQ[pkR_String] := AnyTrue[pkgE7`verb, (pkR === # || StringStartsQ[pkR, If[StringEndsQ[#, "/"], #, # <> "/"]]) &];
pkgE7`logmap := pkgE7`logmap = Module[{pkF = pkgE7`iroot <> "/tools/origlogs.txt", pkL},
   If[! FileExistsQ[pkF], <||>,
    pkL = Select[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"], StringLength[StringTrim[#]] > 0 && ! StringStartsQ[StringTrim[#], "#"] &];
    Association[Map[With[{pkW = StringSplit[StringTrim[#]]}, If[Length[pkW] >= 2, pkW[[2]] -> pkW[[1]], Nothing]] &, pkL]]]];
pkgE7`regen[pkR_String] := Module[{pkT = Lookup[pkgE7`logmap, pkR, None], pkP},
   If[pkT === None, None, pkP = pkgE7`root <> "/logs/" <> pkT <> ".log"; If[FileExistsQ[pkP], pkP, None]]];
pkgE7`note[pkM_String, pkP_String] := (If[! KeyExistsQ[pkgE7`noted, pkM <> pkP], pkgE7`noted[pkM <> pkP] = True; Print["[pkg] ", pkM, pkP]]; pkP);
pkgE7`rd[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkR, pkP},
   Switch[pkC[[1]],
    "pdata", If[KeyExistsQ[pkgE7`wrote, "pdata:" <> pkC[[2]]], pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", pkR = pkC[[2]];
     Which[
      KeyExistsQ[pkgE7`wrote, pkR], pkgE7`outP[pkR],
      pkgE7`verbQ[pkR], pkgE7`ship[pkR],
      (pkP = pkgE7`regen[pkR]) =!= None, pkgE7`note["read <- ", pkP],
      FileExistsQ[pkgE7`outP[pkR]], pkgE7`note["read <- ", pkgE7`outP[pkR]],
      True, pkgE7`ship[pkR]],
    _, pkF]];
pkgE7`rd[pkF_] := pkF;
pkgE7`ld[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   If[pkC[[1]] === "w" && StringEndsQ[pkC[[2]], {".wl", ".wls"}] && ! KeyExistsQ[pkgE7`wrote, pkC[[2]]] && FileExistsQ[pkgE7`codeP[pkC[[2]]]],
    pkgE7`codeP[pkC[[2]]], pkgE7`rd[pkF]]];
pkgE7`ld[pkF_] := pkF;
pkgE7`wp[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkG},
   pkG = Switch[pkC[[1]],
     "pdata", pkgE7`wrote["pdata:" <> pkC[[2]]] = True; pkgE7`out <> "/scripts-data/" <> pkC[[2]],
     "w", pkgE7`wrote[pkC[[2]]] = True; pkgE7`outP[pkC[[2]]],
     _, pkF];
   If[pkG =!= pkF, If[! DirectoryQ[DirectoryName[pkG]], Quiet[CreateDirectory[DirectoryName[pkG], CreateIntermediateDirectories -> True]]];
    pkgE7`note["write -> ", pkG]];
   pkG];
pkgE7`wp[pkF_] := pkF;
pkgE7`dq[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   Switch[pkC[[1]], "pdata", DirectoryQ[pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", DirectoryQ[pkgE7`outP[pkC[[2]]]] || DirectoryQ[pkgE7`shipP[pkC[[2]]]] || DirectoryQ[pkgE7`logP[pkC[[2]]]] || DirectoryQ[pkgE7`codeP[pkC[[2]]]],
    _, DirectoryQ[pkF]]];
pkgE7`fn[pkPat_, pkD_String, pkO___] := Module[{pkC = pkgE7`cls[pkD], pkDs, pkN},
   Switch[pkC[[1]],
    "pdata", FileNames[pkPat, pkgE7`pdata <> "/" <> pkC[[2]], pkO],
    "w", pkDs = Select[{pkgE7`outP[pkC[[2]]], pkgE7`shipP[pkC[[2]]], pkgE7`logP[pkC[[2]]]}, DirectoryQ];
     pkN = Union[Flatten[Map[FileNameTake, FileNames[pkPat, #, pkO] & /@ pkDs, {2}]]];
     (pkgE7`canon[pkD] <> "/" <> #) & /@ pkN,
    _, FileNames[pkPat, pkD, pkO]]];
pkgE7`fn[pkPat_, pkDs_List, pkO___] := Flatten[pkgE7`fn[pkPat, #, pkO] & /@ pkDs];
pkgE7`fn[pkX___] := FileNames[pkX];
Global`pkgGet[pkF_String, pkO___] := Get[pkgE7`ld[pkF], pkO];
Global`pkgGet[pkX___] := Get[pkX];
Global`pkgImport[pkF_String, pkO___] := Import[pkgE7`rd[pkF], pkO];
Global`pkgImport[pkX___] := Import[pkX];
Global`pkgFileHash[pkF_String, pkO___] := FileHash[pkgE7`rd[pkF], pkO];
Global`pkgFileHash[pkX___] := FileHash[pkX];
Global`pkgFileExistsQ[pkF_String] := FileExistsQ[pkgE7`rd[pkF]];
Global`pkgFileExistsQ[pkX___] := FileExistsQ[pkX];
Global`pkgFileByteCount[pkF_String] := FileByteCount[pkgE7`rd[pkF]];
Global`pkgFileByteCount[pkX___] := FileByteCount[pkX];
Global`pkgReadString[pkF_String, pkO___] := ReadString[pkgE7`rd[pkF], pkO];
Global`pkgReadString[pkX___] := ReadString[pkX];
Global`pkgReadList[pkF_String, pkO___] := ReadList[pkgE7`rd[pkF], pkO];
Global`pkgReadList[pkX___] := ReadList[pkX];
Global`pkgOpenRead[pkF_String, pkO___] := OpenRead[pkgE7`rd[pkF], pkO];
Global`pkgOpenRead[pkX___] := OpenRead[pkX];
Global`pkgDirectoryQ[pkF_String] := pkgE7`dq[pkF];
Global`pkgDirectoryQ[pkX___] := DirectoryQ[pkX];
Global`pkgFileNames[pkX___] := pkgE7`fn[pkX];
Global`pkgPut[pkX___, pkF_String] := Put[pkX, pkgE7`wp[pkF]];
Global`pkgPut[pkX___] := Put[pkX];
Global`pkgPutAppend[pkX___, pkF_String] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; PutAppend[pkX, pkG]];
Global`pkgPutAppend[pkX___] := PutAppend[pkX];
Global`pkgExport[pkF_String, pkX___] := Export[pkgE7`wp[pkF], pkX];
Global`pkgExport[pkX___] := Export[pkX];
Global`pkgDumpSave[pkF_String, pkX___] := DumpSave[pkgE7`wp[pkF], pkX];
Global`pkgDumpSave[pkX___] := DumpSave[pkX];
Global`pkgCreateDirectory[pkF_String, pkO___] := Module[{pkC = pkgE7`cls[pkF], pkG},
   If[pkC[[1]] === "none", CreateDirectory[pkF, pkO],
    pkG = If[pkC[[1]] === "pdata", pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`outP[pkC[[2]]]];
    If[! DirectoryQ[pkG], Quiet[CreateDirectory[pkG, CreateIntermediateDirectories -> True]]]; pkF]];
Global`pkgCreateDirectory[pkX___] := CreateDirectory[pkX];
Global`pkgOpenWrite[pkF_String, pkO___] := OpenWrite[pkgE7`wp[pkF], pkO];
Global`pkgOpenWrite[pkX___] := OpenWrite[pkX];
Global`pkgOpenAppend[pkF_String, pkO___] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; OpenAppend[pkG, pkO]];
Global`pkgOpenAppend[pkX___] := OpenAppend[pkX];
Print["[pkg] e7-iritani package: script ", Global`pkgScript, "; inputs ", pkgE7`sp, "; outputs ", pkgE7`out];
(* ---- end of the package block; the original script follows ---- *)
(* link-a.wls -- agent c2-link (E7 large radius, stage C2, workflow 3, 7 Oct 2026): THE CERTIFICATE OF THE LINK.
   The E7 analogue of lem:E6Iencl (c) and of E6's asym-match.wl: the link of the C1 enclosures (LR7C1, e7-enclosures-t5.m) with the
   validated-tracker certificate (cluster/e7-track-final, VERDICT CERTIFIED (0, 6]) at t1 = 5, with checks at 21/4, 11/2, 23/4, 6.
   Reads the project by absolute path (read only); writes only data/link.m in its own folder.
   Sections:
     A0  inputs: every file bound by sha256 (the certificate's CODE-SHA256SUMS, its VERDICT and assembly.m, the job results recorded in
         assembly.m, the defdata labels, the coefficient files, the C1 file, LR7/a1's corner table); the pinned vt-arith.wl is loaded from
         a byte-identical copy;
     A1  ball enclosures of ell1_b(t) at t = 5, 21/4, 11/2, 23/4, 6, twice (the C1 file's Function, and its components), consistent;
     A2  exact bounds of E_b(t);
     A3  THE LINK AT t1 = 5 (the PROOF conditions others and lift, and the consistency conditions own and inside) on fx-15's startBalls;
     A4  the same at 5 (fx-14 end), 21/4, 11/2, 23/4 (end and start balls) and 6 (fx-18 end): checks;
     A5  the positions: ell1_b + 2 pi i N_b = L t + l_p + i pi y_b + psi_b (exact identity), the y_b, the pairs with equal y mod 2;
     A6  controls (each must be refused);
     A7  data/link.m.
   Exact rational / outward-rounded ball arithmetic (the pinned vt-arith.wl) in every decision; floating point only for printing.     *)
t00 = AbsoluteTime[];
here = DirectoryName[First[$ScriptCommandLine]];
proj = Global`pkgVProj;
cert = proj <> "/cluster/e7-track-final";
c1file = proj <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
lr7corners = proj <> "/work/route2e7/lr7/a1/e7-corners.m";
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
npass = 0; nfail = 0; nctl = 0; nctlOK = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, accepted_, info_: ""] := (nctl++; If[! TrueQ[accepted], nctlOK++; Print["PASS  CONTROL refused: ", name, "  ", info],
     nfail++; Print["FAIL  CONTROL NOT refused: ", name, "  ", info]]);
stop[why_] := (Print["STOP  ", why]; Print["SOME CHECKS FAILED"]; Exit[1]);

(* ===================================== A0 inputs ===================================== *)
Print["=== A0 inputs ==="];
pinVTArith = "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086";
pinVTCore = "244e714fe8ea8af1e4c4462d5794e6bdd704f39b4d06c17cd1f4a0ec33911d1e";
pinDEF = "1e299a8582969399eb80dfc846536767fbf046405d2bb6f8b4f624869ee86c8e";
pinDefdata = "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0";
pinCoefBalls = "2e660f55a14f923347a37dd30f859b9fc7489b2b223e60638181ea8da4944734";
pinCoefExact = "359e04088bb6456ac0109c6397d6cb5222474eeb4d13b8dac06a65deeb5eb406";
pinC1 = "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e";
pinCorners = "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58";
pinAssembly = "4fe82fa117d3ee1502d49e7a16e36ecc6fd968f417d92e535275c9175512b871";
chk["A0 the copy lib/vt-arith.wl is the pinned vt-arith.wl of the certified run (sha256 06132762...), and so is the certificate's file",
  sha[here <> "lib/vt-arith.wl"] === pinVTArith && sha[cert <> "/work/route2e7/cert7/tracker/vt-arith.wl"] === pinVTArith] || stop["vt-arith"];
Global`pkgGet[here <> "lib/vt-arith.wl"];
Global`pkgGet[here <> "lib/link-lib.wl"];
VTArith`$VTBits = 400;
(* the certificate's pinned code and data *)
sumsLines = Select[StringSplit[Global`pkgImport[cert <> "/CODE-SHA256SUMS.txt", "Text"], "\n"], StringLength[StringTrim[#]] > 0 &];
sums = Map[Module[{p = StringSplit[StringTrim[#], " "]}, {p[[1]], StringReplace[p[[2]], StartOfString ~~ "*./" -> ""]}] &, sumsLines];
sumsBad = Select[sums, sha[cert <> "/" <> #[[2]]] =!= #[[1]] &];
chk["A0 CODE-SHA256SUMS.txt of the certificate: all " <> ToString[Length[sums]] <> " pinned files have their listed sha256", Length[sums] == 31 && sumsBad === {},
  ToString[sumsBad]];
pinOf[path_] := SelectFirst[sums, #[[2]] === path &, {None}][[1]];
chk["A0 the pinned hashes include vt-arith.wl 06132762, vt-core.wl 244e714f, e7-def.wl 1e299a85, defdata 371b13bb, balls 2e660f55, exact 359e0408",
  pinOf["work/route2e7/cert7/tracker/vt-arith.wl"] === pinVTArith && pinOf["work/route2e7/cert7/tracker/vt-core.wl"] === pinVTCore &&
   pinOf["work/route2e7/cert7/tracker/e7-def.wl"] === pinDEF && pinOf["work/route2e7/cert7/tracker/data/e7-defdata.m"] === pinDefdata &&
   pinOf["work/route2e7/cert7/tracker/data/e7-coef.m"] === pinCoefBalls && pinOf["work/route2e7/cert7/data/e7-coef.m"] === pinCoefExact];
verdict = Global`pkgImport[cert <> "/results/VERDICT.txt", "Text"];
chk["A0 results/VERDICT.txt reads 'VERDICT: CERTIFIED (0, 6]'", StringStartsQ[verdict, "VERDICT: CERTIFIED (0, 6] -- assembly.m certified -> True"]];
chk["A0 results/jobs/assembly.m has the sha256 recorded here (4fe82fa1...)", sha[cert <> "/results/jobs/assembly.m"] === pinAssembly];
asm = Global`pkgGet[cert <> "/results/jobs/assembly.m"];
chk["A0 assembly.m: certified -> True, range {0, 6}, link None, no failed check, all controls refused, version tracker-v3-e7r",
  asm["certified"] === True && asm["range"] === {0, 6} && asm["link"] === None && asm["checks"][[2]] === 0 && asm["checks"][[1]] > 0 &&
   asm["controls"][[1]] === asm["controls"][[2]] && asm["version"] === "tracker-v3-e7r", ToString[{asm["checks"], asm["controls"]}]];
chk["A0 assembly.m manifest: vt-arith, vt-core, DEF, coef (balls), defdata are the pinned files",
  asm["manifest"]["vt-arith.wl"] === pinVTArith && asm["manifest"]["vt-core.wl"] === pinVTCore && asm["manifest"]["DEF"] === pinDEF &&
   asm["manifest"]["coef"] === pinCoefBalls && asm["manifest"]["defdata"] === pinDefdata];
pcs = asm["pieces"];
chk["A0 assembly.m pieces tile (0, 6] exactly; [19/4, 5], [5, 21/4], [21/4, 11/2], [11/2, 23/4], [23/4, 6] are fixed pieces",
  pcs[[1, 1]] === 0 && pcs[[-1, 2]] === 6 && AllTrue[Range[Length[pcs] - 1], pcs[[#, 2]] === pcs[[# + 1, 1]] &] &&
   SubsetQ[pcs, {{19/4, 5, "fixed"}, {5, 21/4, "fixed"}, {21/4, 11/2, "fixed"}, {11/2, 23/4, "fixed"}, {23/4, 6, "fixed"}}], ToString[Length[pcs]] <> " pieces"];
(* the branch convention of the continued logarithms: the start regime (0, R/2] (vtrack-start.wls): ell_b = log|Lambda0| + i pi sigma_b + Log(1 + R s V_b/Lambda0),
   i.e. principal as t -> 0+; its labels identified rigorously by the start theory (labelsOK) *)
startRes = Global`pkgGet[cert <> "/results/start.m"]; startTh = Global`pkgGet[cert <> "/results/start-theory.m"];
chk["A0 the start regime and the start theory recorded in assembly.m are the files present; start: ok, R = 1/5000, tEnd = 1/10000, straight strings; theory: ok, labelsOK",
  sha[cert <> "/results/start.m"] === asm["inputs"]["start"] && sha[cert <> "/results/start-theory.m"] === asm["inputs"]["theory"] &&
   startRes["ok"] === True && startRes["R"] === 1/5000 && startRes["tEnd"] === 1/10000 && startRes["endBends"] === Table[{}, {8}] &&
   startTh["ok"] === True && startTh["labelsOK"] === True && startTh["startSha"] === sha[cert <> "/results/start.m"]];
sigmaStart = startRes["sigma"];
chk["A0 the start branches: sigma = (1, -1, -1, 0, 0, 0, 0, 0) in tracker order (ell_b -> log 2 + i pi sigma_b as t -> 0+: principal)", sigmaStart === {1, -1, -1, 0, 0, 0, 0, 0},
  ToString[sigmaStart]];
jobNames = {"fx-14", "fx-15", "fx-16", "fx-17", "fx-18"}; jobT = {{19/4, 5}, {5, 21/4}, {21/4, 11/2}, {11/2, 23/4}, {23/4, 6}};
asmJobs = Association[Rule @@@ asm["inputs"]["jobs"]];
jobs = Association[Table[Module[{f = cert <> "/results/jobs/" <> jn <> "/result.m"},
     chk["A0 " <> jn <> "/result.m: sha256 = the hash recorded in the certified assembly.m", KeyExistsQ[asmJobs, jn <> "/result.m"] && sha[f] === asmJobs[jn <> "/result.m"],
      StringTake[sha[f], 16]];
     jn -> Global`pkgGet[f]], {jn, jobNames}]];
manOKjob[j_] := AssociationQ[j["manifest"]] && j["manifest"]["vt-arith.wl"] === pinVTArith && j["manifest"]["vt-core.wl"] === pinVTCore &&
   j["manifest"]["DEF"] === pinDEF && j["manifest"]["coef"] === pinCoefBalls && j["manifest"]["defdata"] === pinDefdata &&
   j["manifest"]["vt-events.wl"] === pinOf["work/route2e7/cert7/tracker/vt-events.wl"] && j["manifest"]["vt-wall.wl"] === pinOf["work/route2e7/cert7/tracker/vt-wall.wl"] &&
   j["manifest"]["vtrack-job.wls"] === pinOf["work/route2e7/cert7/tracker/vtrack-job.wls"];
chainOK[j_] := Module[{sb = j["subs"]}, ListQ[sb] && sb =!= {} && sb[[1, "t"]] === j["T1"] && AllTrue[Range[Length[sb] - 1], sb[[#, "t"]] + sb[[#, "rho"]] === sb[[# + 1, "t"]] &] &&
    sb[[-1, "t"]] + sb[[-1, "rho"]] === j["T2"] && j["tReached"] === j["T2"]];
ballListQ[l_] := ListQ[l] && Length[l] == 8 && AllTrue[l, MatchQ[#, {c_, rr_} /; ExactNumberQ[c] && MatchQ[rr, _Integer | _Rational] && rr >= 0] &];
Do[Module[{jn = jobNames[[k]], j},
   j = jobs[jn];
   chk["A0 " <> jn <> ": status CERTIFIED, [T1, T2] = " <> ToString[InputForm[jobT[[k]]]] <> " = tReached, mode fixed, version tracker-v3-e7r, no events",
    j["status"] === "CERTIFIED" && {j["T1"], j["T2"]} === jobT[[k]] && j["tReached"] === j["T2"] && j["mode"] === "fixed" && j["version"] === "tracker-v3-e7r" && j["events"] === {}];
   chk["A0 " <> jn <> ": manifest = the pinned code and data (vt-arith, vt-core, vt-events, vt-wall, vtrack-job, DEF, balls, defdata)", manOKjob[j]];
   chk["A0 " <> jn <> ": the certified subintervals chain exactly from T1 to T2 (startBalls at T1, endBalls at T2)", chainOK[j], ToString[Length[j["subs"]]] <> " subintervals"];
   chk["A0 " <> jn <> ": startBalls and endBalls are 8 exact balls each", ballListQ[j["startBalls"]] && ballListQ[j["endBalls"]]]], {k, Length[jobNames]}];
defdataF = cert <> "/work/route2e7/cert7/tracker/data/e7-defdata.m";
trk = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
chk["A0 the tracker labels (data/e7-defdata.m, sha256 371b13bb...) are {2, 4, 2', 1, 1', 2'', 3', 3}", sha[defdataF] === pinDefdata && Global`pkgGet[defdataF]["labels"] === trk];
coefBallsF = cert <> "/work/route2e7/cert7/tracker/data/e7-coef.m";
chk["A0 the coefficient balls (sha256 2e660f55...) name the exact coefficient file (sourceHash 359e0408...); the exact file (both copies) has sha256 359e0408...",
  sha[coefBallsF] === pinCoefBalls && Quiet[Global`pkgGet[coefBallsF]["sourceHash"]] === pinCoefExact && sha[cert <> "/work/route2e7/cert7/data/e7-coef.m"] === pinCoefExact &&
   sha[proj <> "/work/route2e7/cert7/data/e7-coef.m"] === pinCoefExact];
chk["A0 the C1 bounds file e7-enclosures-t5.m has sha256 01c527bf...", sha[c1file] === pinC1] || stop["C1 file"];
enc = Global`pkgGet[c1file];
labs = enc["labels"];
corner = enc["cornerOfLabel"];
cornerClaim = <|"2" -> "p1", "4" -> "C-", "2'" -> "E5&E6", "1" -> "C+", "1'" -> "p6", "2''" -> "p7", "3'" -> "E4&E5", "3" -> "E2&E1"|>;
chk["A0 C1 file: t0 = 5, the eight labels, trackerOrder = the tracker labels, cornerOfLabel = the table of the task",
  enc["t0"] === 5 && Sort[labs] === Sort[trk] && enc["trackerOrder"] === trk && AllTrue[trk, corner[#] === cornerClaim[#] && enc["bounds"][#]["corner"] === cornerClaim[#] &]];
Do[Module[{bd = enc["bounds"][lab], ep, cr},
   ep = bd["Epoly"]; cr = CoefficientRules[ep, {Global`s}];
   chk["A0 C1 " <> lab <> " (" <> corner[lab] <> "): Epoly is a nonzero polynomial in s with exact non-negative rational coefficients; ell1 is a Function",
    PolynomialQ[ep, Global`s] && Variables[ep] === {Global`s} && cr =!= {} && AllTrue[cr[[All, 2]], MatchQ[#, _Integer | _Rational] && # >= 0 &] &&
     Head[bd["ell1"]] === Function, ToString[Length[cr]] <> " terms, lowest exponent " <> ToString[Min[cr[[All, 1, 1]]]]]], {lab, trk}];
chk["A0 C1 group data: marks (2,3,4,3,2,1,2) as in the pinned e7-group-data.m; dd = (1,1,1,2,3,4,5)",
  ("marks" /. Global`pkgGet[cert <> "/work/route2e7/cert7/tracker/data/e7-group-data.m"]) === lkMarks && lkDD === {1, 1, 1, 2, 3, 4, 5}];
chk["A0 LR7/a1/e7-corners.m has sha256 4c84fc01...", sha[lr7corners] === pinCorners];
cors = Global`pkgGet[lr7corners]["corners"];
Do[Module[{bd = enc["bounds"][lab], co = cors[corner[lab]]},
   chk["A0 C1 " <> lab <> " (" <> corner[lab] <> ") = LR7/a1 corner table: label, level, phaseOverPi, lambda*, log lambda*_can, c, g (exact)",
    co["label"] === lab && co["level"] === bd["level"] && co["phaseOverPi"] === bd["phaseOverPi"] && Expand[co["lamStar"] - bd["lamstar"]] === 0 &&
     Expand[co["logLamStarCan"] - bd["logLamStarCan"]] === 0 && Expand[co["c"] - bd["c"]] === 0 && co["g"] === bd["g"]]], {lab, trk}];

(* ===================================== A1 ell1 balls ===================================== *)
Print["=== A1 ball enclosures of ell1_b(t) ==="];
times = {5, 21/4, 11/2, 23/4, 6};
ell1B = <||>; ell1C = <||>;
Do[ell1B[tt] = Association[Table[lab -> lkEll1Fun[enc["bounds"][lab], tt], {lab, trk}]];
  ell1C[tt] = Association[Table[lab -> lkEll1Comp[enc["bounds"][lab], tt], {lab, trk}]], {tt, times}];
chk["A1 the two enclosures of ell1_b(t) (the C1 Function; its components level, phase, log lambda*_can, c with Q_k, r) overlap, 40 cases",
  AllTrue[Flatten[Table[! VTArith`bDisjoint[ell1B[tt][lab], ell1C[tt][lab]], {tt, times}, {lab, trk}]], TrueQ]];
maxRad = Max[Flatten[Table[{ell1B[tt][lab][[2]], ell1C[tt][lab][[2]]}, {tt, times}, {lab, trk}]]];
chk["A1 every enclosure of ell1_b(t) has radius < 2^-300", maxRad < 2^-300, "max radius " <> lkSci[maxRad]];
Print["  ell1_b(5) (centres, 20 digits): ", Table[lab -> N[ell1B[5][lab][[1]], 20], {lab, trk}]];

(* ===================================== A2 E bounds ===================================== *)
Print["=== A2 exact bounds of E_b(t) ==="];
Eup = <||>; Elow = <||>;
Do[Module[{eb = Association[Table[lab -> lkEBounds[enc["bounds"][lab]["Epoly"], tt], {lab, trk}]]},
   Elow[tt] = Map[First, eb]; Eup[tt] = Map[Last, eb]], {tt, times}];
chk["A2 0 < Elow <= Eup at the five times (exact; E_b non-decreasing in s, e^{-t/2} enclosed by the certified exp series)",
  AllTrue[Flatten[Table[0 < Elow[tt][lab] <= Eup[tt][lab], {tt, times}, {lab, trk}]], TrueQ]];
chk["A2 consistency with C1: E_b(5) <= Et0 = E_b(s0), E_b(6) <= Et6 = E_b(s0(6)), E_b(5) < 10^-4",
  AllTrue[trk, Eup[5][#] <= enc["bounds"][#]["Et0"] && Eup[6][#] <= enc["bounds"][#]["Et6"] && Eup[5][#] < 10^-4 &]];
Print["  E_b(5) <= ", Table[lab -> N[lkUp[Eup[5][lab], 6]], {lab, trk}]];
Print["  E_b(6) <= ", Table[lab -> N[lkUp[Eup[6][lab], 6]], {lab, trk}]];

(* ===================================== A3 the link at t1 = 5 ===================================== *)
Print["=== A3 THE LINK AT t1 = 5 (fx-15 startBalls) ==="];
Nclaim = <|"2" -> 5, "4" -> 4, "2'" -> 4, "1" -> 0, "1'" -> 4, "2''" -> 4, "3'" -> 4, "3" -> 4|>;
Print["  N_b (claim, tracker order): ", Table[lab -> Nclaim[lab], {lab, trk}]];
t1 = 5; balls1 = jobs["fx-15"]["startBalls"];
res1 = lkLink[balls1, trk, trk, ell1B[t1], Eup[t1], Elow[t1], Nclaim];
Do[Module[{rw = res1["rows"][[j]], lab = trk[[j]]},
   chk["A3 PROOF (others) t1 = 5, tracker label " <> lab <> ": the ball misses ell1_c + 2 pi i Z + D(0, E_c) for all 7 labels c != " <> lab <> " (real parts)",
    rw["others"], "min real gap >= " <> ToString[N[lkDown[rw["othersMargin"], 6]]] <> " (nearest " <> rw["nearest"] <> ")"];
   chk["A3 PROOF (lift)   t1 = 5, tracker label " <> lab <> ": |Im(z - z')| + rho + rho' + E < pi for the ball of ell1_" <> lab <> " + 2 pi i " <> ToString[Nclaim[lab]],
    rw["lift"], "margin >= " <> ToString[N[lkDown[rw["liftMargin"], 6]]]];
   chk["A3 CONSISTENCY (own, inside) t1 = 5, tracker label " <> lab <> ": the ball lies inside ell1_" <> lab <> "(5) + 2 pi i " <> ToString[Nclaim[lab]] <> " + D(0, E_" <> lab <> "(5))",
    rw["own"] && rw["inside"], "sup |theta|/E <= " <> ToString[N[lkUp[rw["thetaRatioUp"], 6]]] <> ", tracker radius " <> lkSci[rw["trkRadius"]] <> ", radius of the ell1 + 2 pi i N ball " <> lkSci[rw["ctrRadius"]]]],
  {j, 8}];
chk["A3 the label map is a bijection of the eight tracker labels onto the eight corners", Sort[Map[cornerClaim, trk]] === Sort[Values[corner]] && Length[Union[Map[cornerClaim, trk]]] == 8];
proofAt5 = res1["proof"] && res1["consistent"];
Print["  LINK AT t1 = 5: ", If[proofAt5, "the hypotheses of the link hold for all eight labels (and the consistency conditions)", "NOT ESTABLISHED"]];

(* ===================================== A4 checks at the other times ===================================== *)
Print["=== A4 checks at 5 (fx-14 end), 21/4, 11/2, 23/4 (end and start balls), 6 (fx-18 end) ==="];
ballSets = {{5, "fx-14", "endBalls"}, {21/4, "fx-15", "endBalls"}, {21/4, "fx-16", "startBalls"}, {11/2, "fx-16", "endBalls"},
   {11/2, "fx-17", "startBalls"}, {23/4, "fx-17", "endBalls"}, {23/4, "fx-18", "startBalls"}, {6, "fx-18", "endBalls"}};
resAll = <|{5, "fx-15", "startBalls"} -> res1|>;
Do[Module[{tt = bs[[1]], bl = jobs[bs[[2]]][bs[[3]]], rs},
   rs = lkLink[bl, trk, trk, ell1B[tt], Eup[tt], Elow[tt], Nclaim];
   resAll[bs] = rs;
   Do[Module[{rw = rs["rows"][[j]]},
     chk["A4 t = " <> ToString[InputForm[tt]] <> " (" <> bs[[2]] <> " " <> bs[[3]] <> "), label " <> trk[[j]] <> ": others, lift, own, inside",
      rw["others"] && rw["lift"] && rw["own"] && rw["inside"],
      "real gap >= " <> ToString[N[lkDown[rw["othersMargin"], 4]]] <> ", lift margin >= " <> ToString[N[lkDown[rw["liftMargin"], 4]]] <>
       ", |theta|/E <= " <> ToString[N[lkUp[rw["thetaRatioUp"], 6]]]]], {j, 8}]], {bs, ballSets}];
Print["  sup |theta_b|/E_b (upper bounds) by time:"];
Do[Print["    t = ", ToString[k[[1]], InputForm], " ", k[[2]], " ", k[[3]], ": ", Table[resAll[k]["rows"][[j]]["label"] -> N[lkUp[resAll[k]["rows"][[j]]["thetaRatioUp"], 6]], {j, 8}]], {k, Keys[resAll]}];
Print["  certified real-part gaps (lower bounds) of the C pair, labels 4 and 1, by time: ",
  Table[ToString[k[[1]], InputForm] <> " " <> k[[2]] <> " -> " <> ToString[N[lkDown[Min[resAll[k]["rows"][[2]]["othersMargin"], resAll[k]["rows"][[4]]["othersMargin"]], 6]]], {k, Keys[resAll]}]];

(* ===================================== A5 positions ===================================== *)
Print["=== A5 positions: ell1_b + 2 pi i N_b = L t + l_p + i pi y_b + psi_b(t) ==="];
tsym = Unique["tt"];
subsQ = Join[{Global`r -> E^(I Pi/12 - tsym/2)}, Table[Global`Qv[k] -> E^(I Pi lkMarks[[k]]/24 - lkDD[[k]] tsym), {k, 7}]];
canon[x_] := Expand[x /. Log[y_] :> Log[Expand[y]]];
yb = <||>; lp = <||>;
Do[Module[{bd = enc["bounds"][lab], lls0, argOverPi, l0, psi, lhs, rhs},
   lls0 = bd["logLamStarCan"] /. Global`r -> 0;
   argOverPi = Coefficient[Expand[lls0], Pi]/I; l0 = Expand[lls0] /. Pi -> 0;
   yb[lab] = bd["phaseOverPi"] + argOverPi + 2 Nclaim[lab]; lp[lab] = l0;
   psi = Log[1 + bd["c"]] + (bd["logLamStarCan"] - lls0);
   lhs = bd["ell1"][tsym] + 2 Pi I Nclaim[lab];
   rhs = bd["level"] tsym + l0 + I Pi yb[lab] + (psi /. subsQ);
   chk["A5 " <> lab <> " (" <> corner[lab] <> "): ell1 + 2 pi i N = L t + l_p + i pi y + psi exactly, l_p = " <> ToString[InputForm[l0]] <> ", y = " <> ToString[InputForm[yb[lab]]] <>
     ", psi = " <> ToString[InputForm[psi]],
    MatchQ[argOverPi, _Integer | _Rational] && FreeQ[l0, I] && canon[lhs - rhs] === 0]], {lab, trk}];
chk["A5 the C1 l_p: 0 at C+-, -log 4 at E2&E1, E4&E5, p7, -log(27/4) at p1, E5&E6, -log(256/27) at p6",
  lp["4"] === 0 && lp["1"] === 0 && lp["3"] === -Log[4] && lp["3'"] === -Log[4] && lp["2''"] === -Log[4] && lp["2"] === -Log[27/4] && lp["2'"] === -Log[27/4] && lp["1'"] === -Log[256/27]];
yClaim = <|"2" -> 33/8, "4" -> 29/12, "2'" -> 17/8, "1" -> -67/12, "1'" -> 3, "2''" -> 10/3, "3'" -> 79/24, "3" -> 79/24|>;
chk["A5 y_b = (phi_p + arg lambda*_p)/pi + 2 N_b = (33/8, 29/12, 17/8, -67/12, 3, 10/3, 79/24, 79/24) in tracker order", AllTrue[trk, yb[#] === yClaim[#] &],
  ToString[Table[lab -> yb[lab], {lab, trk}], InputForm]];
sameMod2 = Select[Subsets[trk, {2}], IntegerQ[(yb[#[[1]]] - yb[#[[2]]])/2] &];
chk["A5 the pairs with the same limiting argument modulo 2 pi (y_a - y_b in 2Z) are exactly (3, 3'), (2, 2'), (1, 4)",
  Sort[Map[Sort, sameMod2]] === Sort[Map[Sort, {{"3", "3'"}, {"2", "2'"}, {"1", "4"}}]], ToString[Table[{p, yb[p[[1]]] - yb[p[[2]]]}, {p, sameMod2}]]];
chk["A5 LR7/a1's numerical lifts (track7) and tracker indices agree with the certified N_b and the tracker order (consistency)",
  AllTrue[trk, cors[corner[#]]["N"] === Nclaim[#] && cors[corner[#]]["trackerIndex"] === First[FirstPosition[trk, #]] &]];

(* ===================================== A6 controls ===================================== *)
Print["=== A6 controls (each must be refused) ==="];
(* ctlP: refused iff the PROOF conditions (others and lift, all labels) fail; ctlC: refused iff the CONSISTENCY conditions (own and inside)
   fail; ctlL: refused iff the named condition of the named tracker position fails.  So every control states which test it exercises. *)
ctlP[name_, rs_] := ctl[name <> "  [proof conditions]", rs["proof"], "fails: " <> lkFailed[rs]];
ctlC[name_, rs_] := ctl[name <> "  [consistency conditions]", rs["consistent"], "fails: " <> lkFailed[rs]];
ctlL[name_, rs_, j_, what_] := ctl[name <> "  [" <> what <> " of " <> trk[[j]] <> "]", rs["rows"][[j]][what], "fails: " <> lkFailed[rs]];
(* (K1) wrong N_b: the lift condition of that label must fail *)
Do[Do[Module[{nb = Append[Nclaim, trk[[j]] -> Nclaim[trk[[j]]] + d], rs},
    rs = lkLink[balls1, trk, trk, ell1B[5], Eup[5], Elow[5], nb];
    ctlL["(K1) t1 = 5, N_" <> trk[[j]] <> " = " <> ToString[Nclaim[trk[[j]]] + d] <> " instead of " <> ToString[Nclaim[trk[[j]]]], rs, j, "lift"]], {d, {1, -1}}], {j, 8}];
(* (K2) two labels exchanged: the proof conditions must fail *)
Do[Module[{bl = Permute[balls1, Cycles[{pr}]], rs},
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlP["(K2) t1 = 5, the balls of tracker labels " <> trk[[pr[[1]]]] <> " and " <> trk[[pr[[2]]]] <> " exchanged", rs]],
  {pr, Subsets[Range[8], {2}]}];
(* (K3) perturbed balls *)
Do[Module[{lab = trk[[j]], bl, rs, nearest},
   bl = ReplacePart[balls1, j -> VTArith`bAdd[balls1[[j]], VTArith`bScale[VTArith`bPi[], 2 I]]];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3a) t1 = 5, the ball of " <> lab <> " moved by 2 pi i (another lift)", rs, j, "lift"];
   nearest = res1["rows"][[j]]["nearest"];
   bl = ReplacePart[balls1, j -> {Re[ell1B[5][nearest][[1]]] + I Im[balls1[[j, 1]]], balls1[[j, 2]]}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3b) t1 = 5, the real part of the ball of " <> lab <> " moved to Re ell1 of the nearest other set (" <> nearest <> ")", rs, j, "others"];
   bl = ReplacePart[balls1, j -> {balls1[[j, 1]], 315/100}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3c) t1 = 5, the radius of the ball of " <> lab <> " inflated to 3.15 (> pi)", rs, j, "lift"];
   bl = ReplacePart[balls1, j -> {balls1[[j, 1]] + 10 Eup[5][lab], balls1[[j, 2]]}];
   rs = lkLink[bl, trk, trk, ell1B[5], Eup[5], Elow[5], Nclaim];
   ctlL["(K3d) t1 = 5, the ball of " <> lab <> " moved by 10 E_" <> lab <> "(5) in the real direction (no longer an enclosure of a root)", rs, j, "own"]], {j, 8}];
(* (K4) wrong time: the balls at t = 5 against ell1 and E at 21/4 (not enclosures of roots of D(.; 21/4)) *)
ctlC["(K4) the balls at t = 5 tested against ell1, E at t = 21/4", lkLink[balls1, trk, trk, ell1B[21/4], Eup[21/4], Elow[21/4], Nclaim]];
(* (K5) the C1 radii too small: E_b/10 (the tracker resolves theta_b) *)
Do[Module[{lab = trk[[j]], eu, el, rs},
   eu = Append[Eup[5], lab -> Eup[5][lab]/10]; el = Append[Elow[5], lab -> Elow[5][lab]/10];
   rs = lkLink[balls1, trk, trk, ell1B[5], eu, el, Nclaim];
   ctlL["(K5) t1 = 5, E_" <> lab <> "(5) replaced by E_" <> lab <> "(5)/10", rs, j, "own"]], {j, 8}];
(* (K6) the C pair without its separation: the other label's others condition must fail *)
Do[Module[{lab = trk[[jj[[1]]]], eu, el, rs},
   eu = Append[Eup[5], lab -> 1/2]; el = Append[Elow[5], lab -> 1/2];
   rs = lkLink[balls1, trk, trk, ell1B[5], eu, el, Nclaim];
   ctlL["(K6) t1 = 5, E_" <> lab <> " replaced by 1/2 (larger than the C-pair gap 0.3185)", rs, jj[[2]], "others"]], {jj, {{2, 4}, {4, 2}}}];
(* (K7) wrong label maps *)
ctlP["(K7) t1 = 5, the label map shifted cyclically (tracker label j -> corner of label j+1)", lkLink[balls1, RotateLeft[trk], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 3 and 3' (equal y_b) exchanged", lkLink[balls1, ReplacePart[trk, {7 -> "3", 8 -> "3'"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 2 and 2' (y_b differ by 2) exchanged", lkLink[balls1, ReplacePart[trk, {1 -> "2'", 3 -> "2"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
ctlP["(K7) t1 = 5, the label map with 1 and 4 (the C pair) exchanged", lkLink[balls1, ReplacePart[trk, {2 -> "1", 4 -> "4"}], trk, ell1B[5], Eup[5], Elow[5], Nclaim]];
(* (K8) controls at t = 6 (the smallest C-pair gap of the five times) *)
ctlP["(K8) t = 6, the balls of the C pair (4, 1) exchanged", lkLink[Permute[jobs["fx-18"]["endBalls"], Cycles[{{2, 4}}]], trk, trk, ell1B[6], Eup[6], Elow[6], Nclaim]];
ctlL["(K8) t = 6, N_1' = 5 (the p6 root next to the negative real axis: the neighbouring lift)",
  lkLink[jobs["fx-18"]["endBalls"], trk, trk, ell1B[6], Eup[6], Elow[6], Append[Nclaim, "1'" -> 5]], 5, "lift"];
ctlL["(K8) t = 6, N_1' = 3", lkLink[jobs["fx-18"]["endBalls"], trk, trk, ell1B[6], Eup[6], Elow[6], Append[Nclaim, "1'" -> 3]], 5, "lift"];
(* (K9) input binding *)
ctl["(K9) the binding check with fx-15/result.m against the hash recorded for fx-16/result.m",
  sha[cert <> "/results/jobs/fx-15/result.m"] === asmJobs["fx-16/result.m"]];
ctl["(K9) a job manifest with vt-core.wl replaced by the pre-review version (23ebd083...)",
  manOKjob[Append[jobs["fx-15"], "manifest" -> Append[jobs["fx-15"]["manifest"], "vt-core.wl" -> "23ebd083"]]]];
ctl["(K9) a job with its first certified subinterval removed (the start balls would not be at T1)", chainOK[Append[jobs["fx-15"], "subs" -> Rest[jobs["fx-15"]["subs"]]]]];
ctl["(K9) the start theory checked against another start file (the theory file's own hash in place of start.m's)", startTh["startSha"] === sha[cert <> "/results/start-theory.m"]];
(* (K10) the position identity with a wrong lift (A5's exact identity must fail) *)
Module[{bd = enc["bounds"]["1'"], lls0, rhs},
  lls0 = bd["logLamStarCan"] /. Global`r -> 0;
  rhs = bd["level"] tsym + lp["1'"] + I Pi (yb["1'"] + 2) + (Log[1 + bd["c"]] /. subsQ);
  ctl["(K10) the exact position identity of 1' with y + 2 (the lift N + 1)", canon[bd["ell1"][tsym] + 2 Pi I Nclaim["1'"] - rhs] === 0]];

(* ===================================== A7 data/link.m ===================================== *)
Print["=== A7 data/link.m ==="];
marginsOf[rs_] := Association[Table[rw["label"] -> <|"othersMarginLow" -> lkDown[rw["othersMargin"], 10], "nearestOther" -> rw["nearest"],
      "liftMarginLow" -> lkDown[rw["liftMargin"], 10], "thetaOverEUp" -> lkUp[rw["thetaRatioUp"], 10], "trackerRadius" -> lkUp[rw["trkRadius"], 6],
      "ell1Radius" -> lkUp[rw["ctrRadius"], 6]|>, {rw, rs["rows"]}]];
linkData = <|"note" -> "agent c2-link (E7 large radius, stage C2, link-a.wls, 7 Oct 2026): the link of the C1 enclosures (e7-enclosures-t5.m, sha256 01c527bf...) \
with the validated-tracker certificate (cluster/e7-track-final, VERDICT CERTIFIED (0, 6]) at t1 = 5.  For every tracker label j (order 2, 4, 2', 1, 1', 2'', 3', 3) \
the certified ball of ell^trk_j(5) (fx-15 startBalls) misses ell1_c(5) + 2 pi i Z + closed disc(0, E_c(5)) for every C1 label c != j (real parts) and satisfies \
|Im(z_j - z'_j)| + rho_j + rho'_j + E_j(5) < pi for the ball {z'_j, rho'_j} of ell1_j(5) + 2 pi i N_j.  Hence (with the certificate, the coefficient certificate \
and the C1 lemma) exp ell^trk_j(t) is the root u_j(t) in D_j(t) for t in [5, 6], and the continued logarithm satisfies ell_j(t) = ell1_j(t) + 2 pi i N_j + theta_j(t), \
|theta_j(t)| <= E_j(t), for every t >= 5.  Margins: exact rational bounds rounded outward (lower bounds down, upper bounds up) to 10 digits.",
   "t1" -> 5, "trackerOrder" -> trk, "cornerOfTrackerLabel" -> Association[Table[lab -> cornerClaim[lab], {lab, trk}]],
   "convention" -> "ell^trk_b = the continued logarithm of the certified run: on (0, 1/10000] ell_b = log 2 + i pi sigma_b + Log(1 + R s V_b/Lambda0_b) \
(R = 1/5000, s = t/R; principal as t -> 0+), sigma = (1, -1, -1, 0, 0, 0, 0, 0) in tracker order, continued along (0, 6] by the certified pieces \
(continuity at every subinterval and piece boundary: overlapping balls, label-disjoint exponentials, distinct roots); startBalls/endBalls of a piece \
[T1, T2] enclose ell^trk(T1), ell^trk(T2).", "sigmaStart" -> sigmaStart,
   "N" -> Association[Table[lab -> Nclaim[lab], {lab, trk}]], "Nlist" -> Table[Nclaim[lab], {lab, trk}],
   "y" -> Association[Table[lab -> yb[lab], {lab, trk}]], "lp" -> Association[Table[lab -> lp[lab], {lab, trk}]],
   "positions" -> "ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t) = L_p t + l_p + i pi y_b + psi_b(t) + theta_b(t), psi_b = Log(1 + c_p) (+ 2 Log(1 -+ r) at C+-), \
|theta_b(t)| <= E_b(t), t >= 5 (exact identity checked in A5)",
   "sameArgumentPairs" -> {{"3", "3'"}, {"2", "2'"}, {"1", "4"}},
   "linkAt5" -> <|"balls" -> "fx-15 startBalls", "proof" -> res1["proof"], "consistent" -> res1["consistent"], "margins" -> marginsOf[res1]|>,
   "checks" -> Association[Table[ToString[InputForm[k[[1]]]] <> " " <> k[[2]] <> " " <> k[[3]] -> <|"ok" -> resAll[k]["ok"], "margins" -> marginsOf[resAll[k]]|>, {k, Keys[resAll]}]],
   "EUp" -> Association[Table[ToString[InputForm[tt]] -> Association[Table[lab -> lkUp[Eup[tt][lab], 10], {lab, trk}]], {tt, times}]],
   "inputs" -> <|"certificate" -> "cluster/e7-track-final: VERDICT CERTIFIED (0, 6]; assembly.m sha256 " <> pinAssembly <> "; CODE-SHA256SUMS.txt (31 files)",
     "jobs" -> Association[Table[jn -> sha[cert <> "/results/jobs/" <> jn <> "/result.m"], {jn, jobNames}]],
     "vt-arith.wl" -> pinVTArith, "vt-core.wl" -> pinVTCore, "e7-def.wl" -> pinDEF, "defdata" -> pinDefdata, "coefBalls" -> pinCoefBalls, "coefExact" -> pinCoefExact,
     "C1" -> pinC1, "LR7corners" -> pinCorners|>,
   "scripts" -> <|"link-a.wls" -> sha[First[$ScriptCommandLine]], "lib/link-lib.wl" -> sha[here <> "lib/link-lib.wl"], "lib/vt-arith.wl" -> pinVTArith|>|>;
If[nfail == 0,
  Global`pkgPut[linkData, here <> "data/link.m"];
  chk["A7 data/link.m written and read back identical", Global`pkgGet[here <> "data/link.m"] === linkData, "sha256 " <> sha[here <> "data/link.m"]],
  Print["NOTE  data/link.m NOT written: a check failed"]];

Print["\nSUMMARY  checks passed ", npass, ", failed ", nfail, ";  controls refused ", nctlOK, " of ", nctl, ";  ", Round[AbsoluteTime[] - t00], " s"];
If[nfail == 0 && nctlOK == nctl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
