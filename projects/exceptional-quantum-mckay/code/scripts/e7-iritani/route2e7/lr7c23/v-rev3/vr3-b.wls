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
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m", "route2e7/lr7c23/c2-link/", "route2e7/lr7c23/c3-one/", "route2e7/lr7c23/c3-two/"};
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
(* vr3-b.wls -- agent v-rev3 (C4 review, E7 large radius, workflow 3): an INDEPENDENT THIRD CERTIFICATION of the stability conditions
   (A), (B0), (B1) (own starts included) and (B2) for every t >= 5, by a method that differs from both c3-one and c3-two:
     - my own enumeration of the (edge, obstacle) pairs and of the window distance;
     - my own constants: pi by Gauss's formula 48 atan(1/18) + 32 atan(1/57) - 20 atan(1/239); log 2 = 18 atanh(1/26) - 2 atanh(1/4801)
       + 8 atanh(1/8749); log 3 = 2 atanh(1/2); log 5 = 2 atanh(2/3); e^{i theta} by the complex exponential series at the midpoint of a
       theta-interval plus a Lipschitz term; e^{-x} = 1/e^{x} with halving and squaring; all rounded outward to 2^-160;
     - NON-DEGENERATE conditions (crossings, same-level, far pairs, turns): DIRECT evaluation (no normalisation on the pieces) of
       c = Im[X conj Y] = t kappa1 + kappa0 and f = Re[X conj Y] = A t^2 + kappa1 t + kappa0, where the t-structure is kept EXACT (A t^2 + B t
       is bounded over a piece by its exact extremes over B in kappa1 and t in [ta, tb]); the deviations d_b = psi_b + theta_b enter as
       rectangles psi_b(s-interval) + [-E_b, E_b]^2, Log(1 + z) = z - z^2/2 + z^3/3 + remainder; cover [5,6] by 1/16, [6,8] by 1/4,
       [8,20] by 1 (bisection <= 4 on failure) and the tail t >= 20 with u = 1/t in [0, 1/20];
     - DEGENERATE conditions ((A) all 28 pairs, (B0) all 28 pairs, the 60 C partners): explicit majorants in s that are non-decreasing
       on (0, s0], s0 >= e^{-5/2}, so ONE evaluation at s0 proves the inequality for every t >= 5 (no cover).
   Hypotheses as in C3: C1 (e7-enclosures-t5.m) and N = (5,4,4,0,4,4,4,4) (link, C2).  Expected relations and signs: c3-two's stab-two.m
   (the test is that they are CERTIFIED here by a different method).  Writes data/vr3-b.m. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
e7c3 = ParentDirectory[myDir];
proj = Global`pkgVProj;
c1file = proj <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
deffile = proj <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nP = 0; nF = 0; nC = 0; nCok = 0; failL = {};
chk[nm_, ok_] := (If[TrueQ[ok], nP++; Print["PASS  ", nm], nF++; AppendTo[failL, nm]; Print["FAIL  ", nm]]; TrueQ[ok]);
ctl[nm_, det_] := (nC++; If[TrueQ[det], nCok++; Print["PASS  CONTROL detected: ", nm], nF++; AppendTo[failL, "CONTROL " <> nm]; Print["FAIL  CONTROL NOT detected: ", nm]]);
T00 = AbsoluteTime[];
tm[] := "  [" <> ToString[Round[AbsoluteTime[] - T00, 0.1]] <> " s]";
Print["vr3-b.wls  ", DateString[], "  ", $Version];

(* ============================== R0 inputs ============================== *)
Print["\n=== R0 inputs"];
chk["C1 file sha256 01c527bf...", sha[c1file] === "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e"];
chk["defdata sha256 371b13bb...", sha[deffile] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
chk["link.m sha256 74aff590..., stab-two.m 0870bdbd..., s1-conds.m 985330d3...",
  sha[e7c3 <> "/c2-link/data/link.m"] === "74aff590292dc2f7f6682ed2b004a7cea7d0a4efd914e63a371703acf450e742" &&
   sha[e7c3 <> "/c3-two/data/stab-two.m"] === "0870bdbd8add9a1fae063e1bff8cfcbacefb50a808259aa99262c88c6e971669" &&
   sha[e7c3 <> "/c3-one/data/s1-conds.m"] === "985330d3353ee5a28e80aae68beb5ef3929391e82ae4721d4976fa807667693d"];
enc = Global`pkgGet[c1file]; def = Global`pkgGet[deffile]; link = Global`pkgGet[e7c3 <> "/c2-link/data/link.m"];
two = Global`pkgGet[e7c3 <> "/c3-two/data/stab-two.m"]["conditions"];
conds1 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-conds.m"]["conds"];
trk = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}; jOf = AssociationThread[trk -> Range[8]];
NN = link["Nlist"];
chk["N = (5,4,4,0,4,4,4,4) (the link's conclusion)", NN === {5, 4, 4, 0, 4, 4, 4, 4} && link["trackerOrder"] === trk];

(* ============================== R1 arithmetic and constants ============================== *)
Print["\n=== R1 arithmetic and constants"];
$Bt = 160; g2 = 2^$Bt;
dn[x_] := Floor[x g2]/g2; up[x_] := Ceiling[x g2]/g2;
ivR[{a_, b_}] := {dn[a], up[b]};
iAdd[{a_, b_}, {c_, d_}] := ivR[{a + c, b + d}];
iNeg[{a_, b_}] := {-b, -a};
iSub[x_, y_] := iAdd[x, iNeg[y]];
iMul[{a_, b_}, {c_, d_}] := With[{p = {a c, a d, b c, b d}}, ivR[{Min[p], Max[p]}]];
iSc[{a_, b_}, q_] := ivR[If[q >= 0, {q a, q b}, {q b, q a}]];
iWid[{a_, b_}, e_] := ivR[{a - e, b + e}];
iMax[{a_, b_}] := Max[Abs[a], Abs[b]];
isqrt[n_Integer] := Module[{x, y}, If[n < 2, Return[n]]; x = 2^(Quotient[BitLength[n], 2] + 1); y = Quotient[x + Quotient[n, x], 2];
   While[y < x, x = y; y = Quotient[x + Quotient[n, x], 2]]; If[! (x^2 <= n < (x + 1)^2), Abort[]]; x];
sqrtUp[q_] := (isqrt[Ceiling[q 4^$Bt]] + 1)/2^$Bt;
zAdd[{a_, b_}, {c_, d_}] := {iAdd[a, c], iAdd[b, d]};
zSub[{a_, b_}, {c_, d_}] := {iSub[a, c], iSub[b, d]};
zMul[{a_, b_}, {c_, d_}] := {iSub[iMul[a, c], iMul[b, d]], iAdd[iMul[a, d], iMul[b, c]]};
zSc[{a_, b_}, q_] := {iSc[a, q], iSc[b, q]};
zScI[{a_, b_}, x_] := {iMul[a, x], iMul[b, x]};
zWid[{a_, b_}, e_] := {iWid[a, e], iWid[b, e]};
zAbsUp[{a_, b_}] := sqrtUp[iMax[a]^2 + iMax[b]^2];
zZero = {{0, 0}, {0, 0}};
atanBr[x_, n_] := Module[{sm = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 n}]}, {sm - x^(4 n + 3)/(4 n + 3), sm}];
atanhBr[x_, n_] := Module[{sm = Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}]}, {sm, sm + x^(2 n + 3)/((2 n + 3) (1 - x^2))}];
Module[{a18 = atanBr[1/18, 30], a57 = atanBr[1/57, 25], a239 = atanBr[1/239, 15]},
  piI = ivR[{48 a18[[1]] + 32 a57[[1]] - 20 a239[[2]], 48 a18[[2]] + 32 a57[[2]] - 20 a239[[1]]}]];
Module[{h1 = atanhBr[1/26, 40], h2 = atanhBr[1/4801, 10], h3 = atanhBr[1/8749, 10]},
  lg2I = ivR[{18 h1[[1]] - 2 h2[[2]] + 8 h3[[1]], 18 h1[[2]] - 2 h2[[1]] + 8 h3[[2]]}]];
lg3I = iSc[atanhBr[1/2, 130], 2];
lg5I = iSc[atanhBr[2/3, 230], 2];
inQ[{a_, b_}, x_] := a <= x <= b;
chk["(sanity) pi, log 2, log 3, log 5 enclosures contain the 100-digit values and have widths < 2^-150",
  inQ[piI, N[Pi, 100]] && inQ[lg2I, N[Log[2], 100]] && inQ[lg3I, N[Log[3], 100]] && inQ[lg5I, N[Log[5], 100]] &&
   Max[#[[2]] - #[[1]] & /@ {piI, lg2I, lg3I, lg5I}] < 2^-150];
(* e^{i pi q}, q rational: q mod 2 = k/2 + qq, qq in [0, 1/2); theta = pi qq; series at the midpoint thm with |remainder| <= 2 thm^(K+1)/(K+1)!
   (ratio bound, K + 2 >= 2 thm), plus |e^{i theta} - e^{i thm}| <= |theta - thm| (Lipschitz); then k quarter turns *)
cisPi[q0_] := cisPi[q0] = Module[{q = Mod[q0, 2], k, qq, th, thm, hw, K = 70, S, rem, z},
   k = Floor[2 q]; qq = q - k/2; th = iSc[piI, qq]; thm = (th[[1]] + th[[2]])/2; hw = (th[[2]] - th[[1]])/2;
   S = 1 + Sum[(I thm)^jj/jj!, {jj, 1, K}]; rem = 2 thm^(K + 1)/(K + 1)!;
   z = {ivR[{Re[S] - rem - hw, Re[S] + rem + hw}], ivR[{Im[S] - rem - hw, Im[S] + rem + hw}]};
   Do[z = {iNeg[z[[2]]], z[[1]]}, {k}]; z];
chk["(sanity) e^{i pi q} rectangles contain the 100-digit values, q in (1/24) Z (48 values) and 1/8, widths < 2^-150",
  AllTrue[Append[Range[0, 47]/24, 1/8], Function[q, Module[{z = cisPi[q], v = N[Exp[I Pi q], 100]}, inQ[z[[1]], Re[v]] && inQ[z[[2]], Im[v]] &&
       z[[1, 2]] - z[[1, 1]] < 2^-150 && z[[2, 2]] - z[[2, 1]] < 2^-150]]]];
(* e^{-x}, x >= 0 rational: e^{x} by halving to y <= 1/2, S_K <= e^y <= S_K + 2 y^(K+1)/(K+1)!, squaring, inversion *)
expNegI[x_] := expNegI[x] = Module[{m = 0, y = x, K = 50, S, elo, ehi},
   While[y > 1/2, y = y/2; m++];
   S = 1 + Sum[y^jj/jj!, {jj, 1, K}]; elo = dn[S]; ehi = up[S + 2 y^(K + 1)/(K + 1)!];
   Do[elo = dn[elo^2]; ehi = up[ehi^2], {m}];
   {dn[1/ehi], up[1/elo]}];
chk["(sanity) e^{-x} enclosures contain the 100-digit values (x = 0, 5/2, 21/8, 3, 10, 40)",
  AllTrue[{0, 5/2, 21/8, 3, 10, 40}, inQ[expNegI[#], N[Exp[-#], 100]] &]];
s0 = expNegI[5/2][[2]];   (* s0 >= e^{-5/2}: every t >= 5 has s = e^{-t/2} in (0, s0] *)
chk["s0 (an upper bound of e^{-5/2}) <= C1's s0 = 41043/500000 (so C1's E_b bounds hold on (0, s0])", s0 <= 41043/500000];

(* ============================== R2 the positions ============================== *)
Print["\n=== R2 the positions (from the C1 file; theta = deviation of the continued logarithm from ell1 + 2 pi i N, |theta_b| <= E_b)"];
bnd[j_] := enc["bounds"][trk[[j]]];
Lv = Table[bnd[j]["level"], {j, 8}];
logVec[q_] := Module[{v = {0, 0, 0}}, Do[v[[Position[{2, 3, 5}, f[[1]]][[1, 1]]]] += f[[2]], {f, If[Numerator[q] > 1, FactorInteger[Numerator[q]], {}]}];
   Do[v[[Position[{2, 3, 5}, f[[1]]][[1, 1]]]] -= f[[2]], {f, If[Denominator[q] > 1, FactorInteger[Denominator[q]], {}]}]; v];
isCJ[j_] := MemberQ[{"C+", "C-"}, bnd[j]["corner"]];
sigC = Table[Which[! isCJ[j], 0, bnd[j]["logLamStarCan"] === 2 Log[1 + Global`r], 1, bnd[j]["logLamStarCan"] === 2 Log[1 - Global`r], -1, True, Abort[]], {j, 8}];
lamAt0 = Table[If[isCJ[j], 1, bnd[j]["lamstar"]], {j, 8}];
lvec = Table[logVec[Abs[lamAt0[[j]]]], {j, 8}];
yv = Table[bnd[j]["phaseOverPi"] + If[lamAt0[[j]] < 0, 1, 0] + 2 NN[[j]], {j, 8}];
chk["leading data: l_b = log|lambda*_b| (exp compared exactly) and y_b equal the link's; sigma(C+) = +1, sigma(C-) = -1",
  AllTrue[Range[8], Exp[link["lp"][trk[[#]]]] === 2^lvec[[#, 1]] 3^lvec[[#, 2]] 5^lvec[[#, 3]] && yv[[#]] === link["y"][trk[[#]]] &] &&
   sigC === {0, -1, 0, 1, 0, 0, 0, 0}];
(* c_b along the path as terms {modulus, q, e}: modulus e^{i pi q} s^e (q mod 2), from the C1 file's c (in Q_k and r), with
   Q_k = e^{i pi marks_k/24} s^(2 dd_k), r = e^{i pi/12} s; checked exactly against the C1 file's cAlongPathS *)
marks7 = {2, 3, 4, 3, 2, 1, 2}; dd7 = {1, 1, 1, 2, 3, 4, 5};
cTermsJ = Table[Map[Function[cr, Module[{ev = cr[[1]], cf = cr[[2]]},
      {Abs[cf], Mod[Take[ev, 7] . marks7/24 + ev[[8]]/12 + If[cf < 0, 1, 0], 2], Take[ev, 7] . (2 dd7) + ev[[8]]}]],
    CoefficientRules[Expand[bnd[j]["c"]], Join[Array[Global`Qv, 7], {Global`r}]]], {j, 8}];
chk["c_b decomposed exactly: rational coefficients of monomials in Q_k, r; the terms modulus e^{i pi q} s^e reproduce the C1 file's cAlongPathS exactly",
  AllTrue[Flatten[cTermsJ, 1], MatchQ[#[[1]], _Integer | _Rational] && #[[1]] > 0 && IntegerQ[24 #[[2]]] &] &&
   AllTrue[Range[8], Simplify[ComplexExpand[Expand[bnd[#]["cAlongPathS"] - Total[Map[Function[tt, tt[[1]] Exp[I Pi tt[[2]]] Global`s^tt[[3]]], cTermsJ[[#]]]]]]] === 0 &]];
chk["c_{C+} = -c_{C-} (exact), and c_{C-} has three unimodular terms of s-orders 3, 5, 11",
  Expand[bnd[2]["c"] + bnd[4]["c"]] === 0 && Sort[cTermsJ[[2]][[All, 3]]] === {3, 5, 11} && AllTrue[cTermsJ[[2]][[All, 1]], # == 1 &]];
ePoly = Table[CoefficientRules[bnd[j]["Epoly"], {Global`s}], {j, 8}];
chk["every E_b is a polynomial in s with non-negative rational coefficients (non-decreasing in s >= 0)",
  AllTrue[Flatten[ePoly, 1], MatchQ[#[[2]], _Integer | _Rational] && #[[2]] >= 0 && #[[1, 1]] >= 1 &]];
Eup[j_, sh_] := up[Total[Map[#[[2]] sh^#[[1, 1]] &, ePoly[[j]]]]];
Cb[j_, sv_] := Total[Map[#[[1]] sv^#[[3]] &, cTermsJ[[j]]]];   (* |c_b(s)| <= Cb(s) *)
noPsi = False;
(* the rectangle of psi_b over an s-interval sI (sI[[1]] >= 0) *)
log1pRect[z_] := Module[{rho = zAbsUp[z], z2, z3},
   If[! (rho < 1/2), Print["log1pRect: |z| = ", N[rho], " not < 1/2"]; Abort[]];
   z2 = zMul[z, z]; z3 = zMul[z2, z];
   zWid[zAdd[zSub[z, zSc[z2, 1/2]], zSc[z3, 1/3]], up[rho^4/(4 (1 - rho))]]];
psiRect[j_, sI_] := If[noPsi, zZero, Module[{z, res},
    z = Fold[zAdd, zZero, Map[zScI[zSc[cisPi[#[[2]]], #[[1]]], {dn[sI[[1]]^#[[3]]], up[sI[[2]]^#[[3]]]}] &, cTermsJ[[j]]]];
    res = log1pRect[z];
    If[isCJ[j], res = zAdd[res, zSc[log1pRect[zSc[zScI[cisPi[1/12], sI], sigC[[j]]]], 2]]];
    res]];
devRects[sI_] := Table[zWid[psiRect[j, sI], Eup[j, sI[[2]]]], {j, 8}];
chk["(sanity) at t = 5, 10, 20 the deviation rectangles contain psi_b(t) (theta = 0), 60 digits",
  AllTrue[{5, 10, 20}, Function[tv, Module[{D = devRects[{expNegI[tv/2][[1]], expNegI[tv/2][[2]]}]},
     AllTrue[Range[8], Function[j, Module[{v = N[bnd[j]["ell1"][tv] - (Lv[[j]] tv + lvec[[j]] . Log[{2, 3, 5}] + I Pi (yv[[j]] - 2 NN[[j]])), 60]},
        inQ[D[[j, 1]], Re[v]] && inQ[D[[j, 2]], Im[v]]]]]]]]];
(* sup over t >= 5 of |d_b| (upper bounds): |Log(1 + z)| <= |z|/(1 - |z|), |2 Log(1 +- r)| <= 2 s/(1 - s) *)
Dsup = Table[up[Cb[j, s0]/(1 - Cb[j, s0]) + If[isCJ[j], 2 s0/(1 - s0), 0] + Eup[j, s0]], {j, 8}];
Print["  sup_{t >= 5} |d_b| <= ", Thread[trk -> N[Dsup, 4]]];

(* ============================== R3 my enumeration and the window ============================== *)
Print["\n=== R3 enumeration of the (edge, obstacle) pairs in the imaginary windows, and the window lemma"];
strs = def["strings"];
idsOf[st_] := Join[{{st["jo"], st["nStart"]}}, st["canon"][[All, 1]], {"far"}];
yL[{j_Integer, n_Integer}, k0_] := yv[[j]] + 2 n; yL["far", k0_] := k0;
myPairs = Flatten[Table[Module[{ids = idsOf[st], k0 = st["k0"]}, Table[Module[{A = ids[[e]], B = ids[[e + 1]], ylo, yhi},
       {ylo, yhi} = MinMax[{yL[A, k0], yL[B, k0]}];
       Map[{st["label"], e, #} &, Select[Flatten[Table[{j, n}, {j, 8}, {n, Ceiling[(ylo - 2 - yv[[j]])/2], Floor[(yhi + 2 - yv[[j]])/2]}], 1], # =!= A && # =!= B &]]],
      {e, Length[ids] - 1}]], {st, strs}], 2];
toTrk[{"far", k0_Integer}] := "far"; toTrk[{lab_String /; lab =!= "far", n_Integer}] := {jOf[lab], n};
twoB1 = Select[two, #["kind"] === "B1" &];
setTwo = Sort[Map[{#["key"][[2]], #["key"][[3]], toTrk[#["key"][[6]]]} &, twoB1]];
setOne = Sort[Map[{#["string"], #["edge"], #["O"]} &, Select[conds1, #["kind"] === "B1" &]]];
ownSt = Select[myPairs, Function[p, p[[3]] === {SelectFirst[strs, #["label"] === p[[1]] &]["jo"], SelectFirst[strs, #["label"] === p[[1]] &]["nStart"]}]];
Print["  my enumeration: ", Length[myPairs], " pairs (", Length[ownSt], " own-start), edges ", Total[Length[idsOf[#]] - 1 & /@ strs]];
chk["my enumeration (window: leading height within 2 pi of the edge's leading height range, end points excluded, own start included) equals c3-two's 1600 and c3-one's 1600 (B1) pairs as sets, without duplicates",
  DuplicateFreeQ[myPairs] && Sort[myPairs] === setTwo && Sort[myPairs] === setOne && Length[myPairs] == 1600 && Length[ownSt] == 28];
minOut = Min[Flatten[Table[Module[{ids = idsOf[st], k0 = st["k0"]}, Table[Module[{ylo, yhi},
       {ylo, yhi} = MinMax[{yL[ids[[e]], k0], yL[ids[[e + 1]], k0]}];
       Table[Module[{nlo = Ceiling[(ylo - 2 - yv[[j]])/2], nhi = Floor[(yhi + 2 - yv[[j]])/2]}, Min[ylo - (yv[[j]] + 2 (nlo - 1)), (yv[[j]] + 2 (nhi + 1)) - yhi]], {j, 8}]],
      {e, Length[ids] - 1}]], {st, strs}]]];
chk["window lemma: every lift outside the windows is at least " <> ToString[minOut, InputForm] <> " pi from the edge's leading height range, and " <>
   ToString[minOut, InputForm] <> " pi - 2 max_b sup|d_b| > 0 with MY sup bounds (heights move by at most sup|d_b|, the far end not at all)",
  minOut == 49/24 && piI[[1]] minOut - 2 Max[Dsup] > 0];
ctl["(K7) with windows of width 0 the exclusion is not certified (pi/24 < 2 max sup|d|)",
  Module[{m0 = Min[Flatten[Table[Module[{ids = idsOf[st], k0 = st["k0"]}, Table[Module[{ylo, yhi},
          {ylo, yhi} = MinMax[{yL[ids[[e]], k0], yL[ids[[e + 1]], k0]}];
          Table[Module[{nlo = Ceiling[(ylo - yv[[j]])/2], nhi = Floor[(yhi - yv[[j]])/2]}, Min[ylo - (yv[[j]] + 2 (nlo - 1)), (yv[[j]] + 2 (nhi + 1)) - yhi]], {j, 8}]],
         {e, Length[ids] - 1}]], {st, strs}]]]}, ! (piI[[1]] m0 - 2 Max[Dsup] > 0)]];

(* ============================== R4 non-degenerate conditions: direct evaluation on a cover ============================== *)
Print["\n=== R4 the non-degenerate (B1) and (B2) conditions: direct evaluation with exact t-structure on a cover of [5, 20] and the tail t >= 20"];
leadOf[{j_Integer, n_Integer}, k0_] := {Lv[[j]], lvec[[j]], yv[[j]] + 2 n};
leadOf["far", k0_] := {Lv[[5]], lvec[[5]] + {1, 0, 2}, k0};
devOf[{j_Integer, n_Integer}, D_] := D[[j]];
devOf["far", D_] := {D[[5, 1]], {0, 0}};   (* the far end log 50 + Re ell_1' + i pi k0: only Re d_1' *)
lgI[v_] := iAdd[iAdd[iSc[lg2I, v[[1]]], iSc[lg3I, v[[2]]]], iSc[lg5I, v[[3]]]];
(* X = P1 - P2 as {dL, a interval (= dl + Re dev), b interval (= pi dy + Im dev)} *)
diffXY[P1_, P2_, k0_, D_] := Module[{l1 = leadOf[P1, k0], l2 = leadOf[P2, k0], dv},
   dv = zSub[devOf[P1, D], devOf[P2, D]];
   {l1[[1]] - l2[[1]], iAdd[lgI[l1[[2]] - l2[[2]]], dv[[1]]], iAdd[iSc[piI, l1[[3]] - l2[[3]]], dv[[2]]]}];
(* exact range of A t^2 + B t over t in [ta, tb], B in [B1, B2] (linear in B; quadratic in t: end points and vertex) *)
quadRange[A_, {B1_, B2_}, ta_, tb_] := Module[{pts = {}},
   Do[AppendTo[pts, A ta^2 + bb ta]; AppendTo[pts, A tb^2 + bb tb];
    If[A != 0 && ta < -bb/(2 A) < tb, AppendTo[pts, A (bb/(2 A))^2 - bb^2/(2 A)]], {bb, {B1, B2}}];
   {Min[pts], Max[pts]}];
(* the margin range of a condition on a piece [ta, tb] (tb finite) or on the tail [ta, infinity) (normalised by the t-power) *)
marginRange[cd_, ta_, tb_, D_] := Module[{X = cd["X"], Y = cd["Y"], k0 = cd["k0"], x, y, k1, k0v, A},
   x = diffXY[X[[1]], X[[2]], k0, D]; y = diffXY[Y[[1]], Y[[2]], k0, D];
   If[cd["type"] === "Im",
    k1 = iSub[iSc[x[[3]], y[[1]]], iSc[y[[3]], x[[1]]]];             (* dLY bX - dLX bY *)
    k0v = iSub[iMul[x[[3]], y[[2]]], iMul[x[[2]], y[[3]]]];          (* bX aY - aX bY *)
    If[tb =!= Infinity, iAdd[iMul[{ta, tb}, k1], k0v],
     If[x[[1]] == 0 && y[[1]] == 0, k0v, iAdd[k1, iMul[k0v, {0, 1/ta}]]]],
    A = x[[1]] y[[1]];
    k1 = iAdd[iSc[y[[2]], x[[1]]], iSc[x[[2]], y[[1]]]];             (* dLX aY + dLY aX *)
    k0v = iAdd[iMul[x[[2]], y[[2]]], iMul[x[[3]], y[[3]]]];          (* aX aY + bX bY *)
    If[tb =!= Infinity, iAdd[ivR[quadRange[A, k1, ta, tb]], k0v],
     Which[A != 0, iAdd[iAdd[{A, A}, iMul[k1, {0, 1/ta}]], iMul[k0v, {0, 1/ta^2}]],
      ! (k1 === {0, 0}), iAdd[k1, iMul[k0v, {0, 1/ta}]],
      True, k0v]]]];
lbOf[rg_, sg_] := If[sg == 1, rg[[1]], -rg[[2]]];
(* the conditions: c3-two's keys, relations and expected signs *)
strOf = Association[Map[#["label"] -> # &, strs]];
mkCond[c_] := Module[{k = c["key"], st, ids, A, B, O, P, V, W},
   Switch[k[[1]],
    "B1", st = strOf[k[[2]]]; A = toTrk[k[[4]]]; B = toTrk[k[[5]]]; O = toTrk[k[[6]]];
     If[! (idsOf[st][[k[[3]]]] === A && idsOf[st][[k[[3]] + 1]] === B), Print["edge mismatch ", k]; Abort[]];
     <|"key" -> k, "k0" -> st["k0"], "sg" -> c["expectedSign"], "class" -> c["class"],
       "type" -> If[c["relation"] === "c", "Im", "Re"], "X" -> If[c["relation"] === "fa", {O, B}, {O, A}], "Y" -> {B, A}|>,
    "B2", st = strOf[k[[2]]]; ids = idsOf[st]; P = ids[[k[[3]]]]; V = ids[[k[[3]] + 1]]; W = ids[[k[[3]] + 2]];
     If[! (toTrk[k[[4]]] === V && P =!= W), Print["bend mismatch ", k]; Abort[]];
     <|"key" -> k, "k0" -> st["k0"], "sg" -> c["expectedSign"], "class" -> c["class"], "type" -> "Im", "X" -> {W, V}, "Y" -> {V, P}|>]];
nonDeg = Select[two, (#["kind"] === "B1" && ! StringStartsQ[#["class"], "plateau"]) || #["kind"] === "B2" &];
chk["the non-degenerate set: 1540 (B1) pairs (all but the 60 C partners) and 62 turns; relations c for crossings/same-level, f for far pairs, T for turns",
  Length[nonDeg] == 1602 && Count[nonDeg, _?(#["kind"] === "B2" &)] == 62 &&
   AllTrue[nonDeg, Switch[#["class"], "crossing" | "same-level@A" | "same-level@B", #["relation"] === "c", "far-behind", #["relation"] === "fb",
       "far-beyond", #["relation"] === "fa", "turn", #["relation"] === "T", _, False] &]];
condsND = mkCond /@ nonDeg;
grid = Join[5 + Range[0, 16]/16, 6 + Range[1, 8]/4, Range[9, 20]];
chk["the grid tiles [5, 20] exactly (" <> ToString[Length[grid] - 1] <> " pieces)", grid[[1]] == 5 && grid[[-1]] == 20 && OrderedQ[grid] && DuplicateFreeQ[grid]];
pieceD = <||>;
getD[ta_, tb_] := If[KeyExistsQ[pieceD, {ta, tb}], pieceD[{ta, tb}],
   pieceD[{ta, tb}] = devRects[If[tb === Infinity, {0, expNegI[ta/2][[2]]}, {expNegI[tb/2][[1]], expNegI[ta/2][[2]]}]]];
certPiece[cd_, ta_, tb_, depth_] := Module[{lb = lbOf[marginRange[cd, ta, tb, getD[ta, tb]], cd["sg"]]},
   If[lb > 0, {{ta, tb, depth, lb}},
    If[depth >= 4 || tb === Infinity, {{ta, tb, depth, lb, "FAIL"}},
     Join[certPiece[cd, ta, (ta + tb)/2, depth + 1], certPiece[cd, (ta + tb)/2, tb, depth + 1]]]]];
certCond[cd_] := Join[Flatten[Table[certPiece[cd, grid[[i]], grid[[i + 1]], 0], {i, Length[grid] - 1}], 1], certPiece[cd, 20, Infinity, 0]];
resND = Map[certCond, condsND];
failsND = Select[Transpose[{condsND, resND}], AnyTrue[#[[2]], Length[#] == 5 &] &];
Print["  pieces evaluated ", Total[Length /@ resND], "; bisected conditions ", Count[resND, _?(Max[#[[All, 3]]] > 0 &)], "; failures ", Length[failsND], tm[]];
If[failsND =!= {}, Print["  FAILED: ", Take[Map[{#[[1, "key"]], Select[#[[2]], Length[#] == 5 &]} &, failsND], UpTo[10]]]];
chk["every non-degenerate condition is certified with c3-two's expected relation and sign on every piece of [5, 20] and on the tail t >= 20 (third method)",
  failsND === {}];
chk["for every condition the certified pieces tile [5, 20] exactly and the tail [20, infinity) is certified",
  AllTrue[resND, Function[rs, Module[{pc = Select[rs, #[[2]] =!= Infinity &]}, pc[[1, 1]] == 5 && pc[[-1, 2]] == 20 &&
       AllTrue[Range[Length[pc] - 1], pc[[#, 2]] == pc[[# + 1, 1]] &] && MemberQ[rs[[All, 2]], Infinity]]]]];
ctl["(K8) the tiling test detects a removed piece", Module[{pc = Select[resND[[1]], #[[2]] =!= Infinity &]},
   ! (AllTrue[Range[Length[pc] - 2], Delete[pc, 3][[#, 2]] == Delete[pc, 3][[# + 1, 1]] &])]];
(* minima by class (normalised as on the tail: lower bound of sign * margin; on the pieces un-normalised) *)
Print["  smallest certified lower bounds of sign * margin on the pieces of [5, 6] (un-normalised) and on the tail (normalised by t or t^2):"];
Do[Module[{idx = Flatten[Position[condsND[[All, "class"]], cl]], p56, tl},
   p56 = Min[Flatten[Map[Select[resND[[#]], #[[2]] =!= Infinity && #[[2]] <= 6 &][[All, 4]] &, idx]]];
   tl = Min[Map[Select[resND[[#]], #[[2]] === Infinity &][[1, 4]] &, idx]];
   Print["    ", StringPadRight[cl, 16], StringPadLeft[ToString[Length[idx]], 5], "   [5,6] ", N[p56, 6], "   tail ", N[tl, 6]]], {cl, Union[condsND[[All, "class"]]]}];
bindIdx = First[Flatten[Position[condsND[[All, "key"]], {"B1", "3", 1, {"3", 0}, {"1", 4}, {"3'", -1}}]]];
Print["  the binding pair T[3] e1 (3,0)->(1,4) / (3',-1): certified -f >= ", N[Min[Select[resND[[bindIdx]], #[[2]] =!= Infinity && #[[2]] <= 6 &][[All, 4]]], 6],
  " on [5,6] (pieces ", Length[Select[resND[[bindIdx]], #[[2]] =!= Infinity && #[[2]] <= 6 &]], "); at t = 5 the true value is about 0.31 (f/t^2 = -0.0124)"];
(* controls of the method *)
ctl["(K1) every expected sign flipped: no non-degenerate condition is certified on the first piece [5, 81/16] nor on the tail",
  Module[{D1 = getD[5, 81/16], DT = getD[20, Infinity]},
   ! AnyTrue[condsND, lbOf[marginRange[#, 5, 81/16, D1], -#["sg"]] > 0 || lbOf[marginRange[#, 20, Infinity, DT], -#["sg"]] > 0 &]]];
ctl["(K2) the binding pair on the piece [9/2, 5] (below the zero 4.906 of its leading form) is NOT certified",
  Module[{cd = condsND[[bindIdx]]}, ! (lbOf[marginRange[cd, 9/2, 5, devRects[{expNegI[5/2][[1]], expNegI[9/4][[2]]}]], cd["sg"]] > 0)]];
Module[{save = yv, nref},
  yv = ReplacePart[yv, 6 -> yv[[6]] + 2];   (* N_2'' + 1 *)
  nref = Count[condsND, _?(Function[cd, MemberQ[Flatten[{cd["X"], cd["Y"]}, 1], {6, _}] && ! (lbOf[marginRange[cd, 6, 25/4, getD[6, 25/4]], cd["sg"]] > 0)])];
  yv = save;
  ctl["(K6) with N_2'' + 1 (frozen expected signs) some non-degenerate conditions involving 2'' are refused on [6, 25/4] (" <> ToString[nref] <> ")", nref > 0]];

(* ============================== R5 degenerate conditions: majorants valid for all t >= 5 at once ============================== *)
Print["\n=== R5 (A), (B0) and the 60 C partners: explicit majorants, non-decreasing in s on (0, s0], evaluated once at s0"];
sinI[q_] := cisPi[q][[2]]; cosI[q_] := cisPi[q][[1]];
ret = <||>;
(* (A) bounded pairs (y_a - y_b not in 2Z): |m| >= pi |y_a - y_b - 2 n| - D_a - D_b > 0 and |m| <= pi + D_a + D_b < 2 pi, sign constant *)
aKeys = Select[two, #["kind"] === "A" && #["relation"] === "m" &];
aB = Select[aKeys, Module[{a = jOf[#["key"][[2, 1]]], b = jOf[#["key"][[2, 2]]]}, ! IntegerQ[(yv[[a]] - yv[[b]])/2]] &];
aRes = Map[Function[c, Module[{a = jOf[c["key"][[2, 1]]], b = jOf[c["key"][[2, 2]]], dy, n, mq, lo, hi},
     dy = yv[[a]] - yv[[b]]; n = Round[dy/2]; mq = dy - 2 n;
     lo = piI[[1]] Abs[mq] - Dsup[[a]] - Dsup[[b]]; hi = piI[[2]] Abs[mq] + Dsup[[a]] + Dsup[[b]];
     <|"key" -> c["key"], "sg" -> Sign[mq], "lo" -> lo, "ok" -> (Sign[mq] == c["expectedSign"] && lo > 0 && hi < 2 piI[[1]])|>]], aB];
chk["(A) the 25 pairs with y_a - y_b not in 2Z: sign(m) = c3-two's expected sign, 0 < |m| < 2 pi for all t >= 5 (smallest lower bound " <>
   ToString[N[Min[aRes[[All, "lo"]]], 6]] <> ", limit pi/24 = 0.1309)", Length[aB] == 25 && AllTrue[aRes, #["ok"] &]];
(* the three same-argument pairs *)
sP = s0;
ratio2[j_, sv_] := Cb[j, sv]^2/(2 (1 - Cb[j, sv]));   (* |Log(1+c) - c| <= |c|^2/(2(1 - |c|)) *)
abs1[j_, sv_] := Cb[j, sv]/(1 - Cb[j, sv]);           (* |Log(1+c)| <= |c|/(1 - |c|) *)
(* (2, 2'): m = Im d_2 - Im d_2', c_2 = -(3/2) e^{i pi/12} s^2: m/s^2 <= -(3/2) sin(pi/12) + [ratio2_2 + abs1_2' + E_2 + E_2']/s^2 *)
chk["c_2 = -(3/2) e^{i pi/12} s^2 and c_3 = -((1/2) e^{i pi/12} + 2 e^{i pi/8}) s^2 exactly (the first corrections used below; -e^{i a} = e^{i (a + pi)})",
  Sort[cTermsJ[[1]]] === {{3/2, 13/12, 2}} && Sort[cTermsJ[[8]]] === Sort[{{1/2, 13/12, 2}, {2, 9/8, 2}}]];
m22 = up[iSc[sinI[1/12], -3/2][[2]] + (ratio2[1, sP] + abs1[3, sP] + Eup[1, sP] + Eup[3, sP])/sP^2];
m33 = dn[iAdd[iSc[sinI[1/12], 1/2], iSc[sinI[1/8], 2]][[1]] - (ratio2[8, sP] + abs1[7, sP] + Eup[8, sP] + Eup[7, sP])/sP^2];
(* (4, 1) and the C pair: ell_4 - ell_1 - 8 pi i = -4 artanh r + 2 artanh c_4 + theta_4 - theta_1 = -4 r + w,
   |w| <= W(s) = 4 s^3/(3(1 - s^2)) + 2 Cb_4/(1 - Cb_4^2) + E_4 + E_1, W/s non-decreasing *)
Wf[sv_] := 4 sv^3/(3 (1 - sv^2)) + 2 Cb[2, sv]/(1 - Cb[2, sv]^2) + Eup[2, sv] + Eup[4, sv];
m41 = up[iSc[sinI[1/12], -4][[2]] + Wf[sP]/sP];
b041 = up[iSc[cosI[1/12], -4][[2]] + Wf[sP]/sP];
Print["  upper bounds: e^t m_{2,2'} <= ", N[m22, 6], ";  e^{t/2} m_{4,1} <= ", N[m41, 6], ";  e^{t/2} Re(ell_4 - ell_1) <= ", N[b041, 6], ";  lower bound e^t m_{3',3} >= ", N[m33, 6]];
expS[k_] := SelectFirst[two, #["key"] === k &]["expectedSign"];
chk["(A) the same-argument pairs, for every t >= 5: e^t m_{2,2'} <= " <> ToString[N[m22, 5]] <> " < 0, e^t m_{3',3} >= " <> ToString[N[m33, 5]] <> " > 0, e^{t/2} m_{4,1} <= " <>
   ToString[N[m41, 5]] <> " < 0 (signs = c3-two's), and 2 pi - |m| > 0 trivially (|m| <= 2 max sup|d| < 2 pi)",
  m22 < 0 && m33 > 0 && m41 < 0 && expS[{"A", {"2", "2'"}, "m"}] == -1 && expS[{"A", {"3'", "3"}, "m"}] == 1 && expS[{"A", {"4", "1"}, "m"}] == -1 &&
   2 (Max[Dsup] + Max[Dsup]) < 2 piI[[1]]];
(* (B0) *)
b0 = Select[two, #["kind"] === "B0" &];
b0Res = Map[Function[c, Module[{a = jOf[c["key"][[2, 1]]], b = jOf[c["key"][[2, 2]]], dL, lo},
     dL = Lv[[a]] - Lv[[b]];
     If[dL == 0, <|"key" -> c["key"], "ok" -> (c["expectedSign"] == -1 && {a, b} === {2, 4} && b041 < 0), "lo" -> -b041|>,
      lo = 5 Abs[dL] - iMax[lgI[lvec[[a]] - lvec[[b]]]] - Dsup[[a]] - Dsup[[b]];
      <|"key" -> c["key"], "ok" -> (Sign[dL] == c["expectedSign"] && lo > 0), "lo" -> lo|>]]], b0];
chk["(B0) the 27 different-level pairs: sign Re(ell_a - ell_b) = sign(L_a - L_b) for every t >= 5 (|dL| t - |dl| - D_a - D_b, increasing in t; smallest value at t = 5: " <>
   ToString[N[Min[Select[b0Res, #["key"] =!= {"B0", {"4", "1"}} &][[All, "lo"]]], 5]] <> "); the C pair Re(ell_4 - ell_1) < 0 (bound above)",
  Length[b0] == 28 && AllTrue[b0Res, #["ok"] &]];
(* the 60 C partners: O - V = -4 r (1 + eps) for the partner O = (4, k-4) of V = (1, k) (and O - A = 4 r (1 + eps') at the start of 4),
   |eps| <= delta0 = W(s0)/(4 s0) for all t >= 5 *)
delta0 = up[Wf[sP]/(4 sP)];
Print["  partner position: |eps| <= delta0 = ", N[delta0, 6]];
plat = Select[two, StringStartsQ[#["class"], "plateau"] &];
platRes = Map[Function[c, Module[{k = c["key"], st, A, B, O, k0, V, Y, dL, dl, dy, Dt, cs, sn, ok, val, rel = c["relation"]},
     st = strOf[k[[2]]]; k0 = st["k0"]; A = toTrk[k[[4]]]; B = toTrk[k[[5]]]; O = toTrk[k[[6]]];
     (* Y = B - A: leading dL t + dl + i pi dy, deviation within D_A + D_B in modulus *)
     dL = leadOf[B, k0][[1]] - leadOf[A, k0][[1]]; dl = lgI[leadOf[B, k0][[2]] - leadOf[A, k0][[2]]]; dy = leadOf[B, k0][[3]] - leadOf[A, k0][[3]];
     Dt = If[B === "far", Dsup[[5]], Dsup[[B[[1]]]]] + Dsup[[A[[1]]]];
     cs = cosI[1/12]; sn = sinI[1/12];
     Which[
      (* incoming leg, V = B = (1, k), O = (4, k - 4): f - l = -4 s [cos Re Y + sin Im Y + Re(e^{i pi/12} eps conj Y)] > 0;
         UB(t) = cos (dL t + dl + Dt) + sin (pi dy + Dt) + delta0 |Y|, dL < 0: decreasing in t, so UB(5) < 0 suffices *)
      rel === "fa" && B =!= "far" && B[[1]] == 4 && O === {2, B[[2]] - 4},
      val = Max[cs[[1]] (dL 5 + dl[[2]] + Dt), cs[[2]] (dL 5 + dl[[2]] + Dt)] + Max[sn[[1]] (piI[[1]] dy + Dt), sn[[2]] (piI[[2]] dy + Dt), sn[[1]] (piI[[2]] dy + Dt), sn[[2]] (piI[[1]] dy + Dt)] +
        delta0 (Abs[dL] 5 + iMax[dl] + piI[[2]] Abs[dy] + Dt);
      ok = dL < 0 && c["expectedSign"] == 1 && (cs[[1]] - delta0) > 0 && val < 0; <|"key" -> k, "ok" -> ok, "val" -> -val|>,
      (* outgoing leg or the start of 1, A = (1, k), O = (4, k - 4): f = -4 s [cos Re Y + sin Im Y + ...] < 0;
         LB(t) = cos (dL t + dl - Dt) + sin (pi dy - Dt) - delta0 |Y|, dL > 0: increasing in t, LB(5) > 0 suffices *)
      rel === "fb" && A[[1]] == 4 && O === {2, A[[2]] - 4},
      val = Min[cs[[1]] (dL 5 + dl[[1]] - Dt), cs[[2]] (dL 5 + dl[[1]] - Dt)] + Min[sn[[1]] (piI[[1]] dy - Dt), sn[[2]] (piI[[2]] dy - Dt), sn[[1]] (piI[[2]] dy - Dt), sn[[2]] (piI[[1]] dy - Dt)] -
        delta0 (Abs[dL] 5 + iMax[dl] + piI[[2]] Abs[dy] + Dt);
      ok = dL > 0 && c["expectedSign"] == -1 && (cs[[1]] - delta0) > 0 && val > 0; <|"key" -> k, "ok" -> ok, "val" -> val|>,
      (* the start of 4, A = (4, 1), O = (1, 5) = A + 4 r (1 + eps'): c = 4 s [sin Re Y - cos Im Y + Im(e^{i pi/12} eps' conj Y)] > 0;
         LB(t) = sin (dL t + dl - Dt) - cos (pi dy + Dt) - delta0 |Y|, dL > 0: increasing, LB(5) > 0 suffices *)
      rel === "c" && A === {2, 1} && O === {4, 5},
      val = Min[sn[[1]] (dL 5 + dl[[1]] - Dt), sn[[2]] (dL 5 + dl[[1]] - Dt)] - Max[cs[[1]] (piI[[1]] dy + Dt), cs[[2]] (piI[[2]] dy + Dt), cs[[1]] (piI[[2]] dy + Dt), cs[[2]] (piI[[1]] dy + Dt)] -
        delta0 (Abs[dL] 5 + iMax[dl] + piI[[2]] Abs[dy] + Dt);
      ok = dL > 0 && c["expectedSign"] == 1 && (sn[[1]] - delta0) > 0 && val > 0; <|"key" -> k, "ok" -> ok, "val" -> val|>,
      True, <|"key" -> k, "ok" -> False, "val" -> -1|>]]], plat];
Print["  C partners: ", Length[plat], " conditions; smallest normalised bound (divided by 4 s): ", N[Min[platRes[[All, "val"]]], 6]];
chk["the 60 C partners, for every t >= 5: the 29 incoming legs f - l > 0, the 29 outgoing legs and the start of 1 f < 0 (behind the vertex), the start of 4 c > 0 -- c3-two's relations and signs",
  Length[plat] == 60 && AllTrue[platRes, #["ok"] &] && Count[plat, _?(#["relation"] === "fa" &)] == 29 && Count[plat, _?(#["relation"] === "fb" &)] == 30];
chk["the partner position constant delta0 <= c3-asm's delta = 0.0057393... (my W bound is the same hand bound, recomputed)", delta0 < 574/100000];
(* controls of R5 *)
ctl["(K3) with c_p1 of the opposite sign the bound for (2, 2') no longer proves m < 0",
  ! (up[iSc[sinI[1/12], 3/2][[2]] + (ratio2[1, sP] + abs1[3, sP] + Eup[1, sP] + Eup[3, sP])/sP^2] < 0)];
ctl["(K4) the incoming-leg partner relation reversed (f < 0, behind A) is not certified for T[3] e1 / (4,0)",
  Module[{c = SelectFirst[plat, #["key"] === {"B1", "3", 1, {"3", 0}, {"1", 4}, {"4", 0}} &]}, c =!= Missing["NotFound"] &&
    Module[{k0 = 0, A = {8, 0}, B = {4, 4}, dL, dl, dy, Dt, cs = cosI[1/12], sn = sinI[1/12], val},
     dL = Lv[[4]] - Lv[[8]]; dl = lgI[lvec[[4]] - lvec[[8]]]; dy = yv[[4]] + 8 - yv[[8]]; Dt = Dsup[[4]] + Dsup[[8]];
     (* behind A would need f < 0, f = Re[(O - A) conj(B - A)] = l + Re[(O - B) conj(B - A)] >= l - |O - B||B - A| > 0: try to certify f < 0 by
        |B - A|^2 <= 4 s (1 + delta0) |B - A| ... i.e. |B - A| <= 4 s (1 + delta0): false since |B - A| >= |dL| 5 - |dl| - Dt *)
     ! (Abs[dL] 5 - iMax[dl] - Dt <= 4 sP (1 + delta0))]]];
ctl["(K5) with the partner on the other side of the vertex (O - V = +4 r (1 + eps), direction pi/12) none of the 29 incoming-leg relations f - l > 0 is certified",
  Module[{inc = Select[plat, #["relation"] === "fa" &]}, Length[inc] == 29 && AllTrue[inc, Function[c, Module[{k = c["key"], st, A, B, k0, dL, dl, dy, Dt, cs = cosI[1/12], sn = sinI[1/12], lbv},
        st = strOf[k[[2]]]; k0 = st["k0"]; A = toTrk[k[[4]]]; B = toTrk[k[[5]]];
        dL = leadOf[B, k0][[1]] - leadOf[A, k0][[1]]; dl = lgI[leadOf[B, k0][[2]] - leadOf[A, k0][[2]]]; dy = leadOf[B, k0][[3]] - leadOf[A, k0][[3]];
        Dt = Dsup[[B[[1]]]] + Dsup[[A[[1]]]];
        (* f - l = +4 s [cos Re Y + sin Im Y + ...] > 0 would need a positive lower bound of cos Re Y + sin Im Y - delta0 |Y| *)
        lbv = Min[cs[[1]] (dL 5 + dl[[1]] - Dt), cs[[2]] (dL 5 + dl[[1]] - Dt)] + Min[sn[[1]] (piI[[1]] dy - Dt), sn[[2]] (piI[[2]] dy - Dt), sn[[1]] (piI[[2]] dy - Dt), sn[[2]] (piI[[1]] dy - Dt)] -
          delta0 (Abs[dL] 5 + iMax[dl] + piI[[2]] Abs[dy] + Dt);
        ! (lbv > 0)]]]]];

(* ============================== R6 data ============================== *)
Print["\n=== R6 data"];
Global`pkgPut[<|"note" -> "agent v-rev3, vr3-b.wls: third certification of the E7 stability conditions for every t >= 5 (direct rectangle evaluation with exact t-structure for the 1602 non-degenerate conditions on [5,20] + tail t >= 20; explicit majorants at s0 for (A), (B0) and the 60 C partners), with c3-two's relations and expected signs.",
   "Dsup" -> Thread[trk -> Dsup], "minOut" -> minOut, "delta0" -> delta0, "m22" -> m22, "m33" -> m33, "m41" -> m41, "b041" -> b041,
   "nonDegenerate" -> Table[<|"key" -> condsND[[i, "key"]], "minLBpieces" -> Min[Select[resND[[i]], #[[2]] =!= Infinity &][[All, 4]]],
      "tailLB" -> Select[resND[[i]], #[[2]] === Infinity &][[1, 4]], "maxDepth" -> Max[resND[[i]][[All, 3]]]|>, {i, Length[condsND]}],
   "A" -> aRes, "B0" -> b0Res, "partners" -> platRes|>, FileNameJoin[{myDir, "data", "vr3-b.m"}]];
Print["  wrote data/vr3-b.m"];
Print["\n=== SUMMARY", tm[]];
Print["  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCok, " of ", nC, " detected"];
If[nF == 0 && nCok == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["failed: ", failL]; Print["SOME CHECKS FAILED"]; Exit[1]];
