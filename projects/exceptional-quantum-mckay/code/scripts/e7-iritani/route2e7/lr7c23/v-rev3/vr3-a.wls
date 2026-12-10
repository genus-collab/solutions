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
(* vr3-a.wls -- agent v-rev3 (C4 review of C2/C3, E7 large radius, workflow 3): NUMERICAL CONSISTENCY of the certified lower bounds
   of BOTH stability implementations (NOT a proof; an adversarial test of the certificates).
   Logic: the certificates bound sign * M/(t^k s^m) from below over EVERY position set ell_b = ell1_b + 2 pi i N_b + theta_b with
   |theta_b| <= E_b(t).  theta = 0 is such a set.  So at every t of a piece, the explicit-model value (theta = 0) must be >= the certified
   lower bound of that piece (c3-one: per piece; c3-two: per condition, min over the pieces of [5, T1] and the tail value for t >= T1).
   A violation would falsify a certificate.  Inputs (read only): the agents' data files in E7C3/<role>/data and the project files.
   Sections: V0 inputs; V1 positions (exact identity checks of the leading data); V2 c3-one piece bounds; V3 c3-two bounds;
   V4 truth-root containment at the six truth times; V5 controls. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
e7c3 = ParentDirectory[myDir];
proj = Global`pkgVProj;
c1file = proj <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
deffile = proj <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
truthfile = proj <> "/work/route2e7/lr7c1/c1-asm/data/steps156-c-truth.m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nP = 0; nF = 0; nC = 0; nCok = 0; failL = {};
chk[nm_, ok_] := (If[TrueQ[ok], nP++; Print["PASS  ", nm], nF++; AppendTo[failL, nm]; Print["FAIL  ", nm]]; TrueQ[ok]);
ctl[nm_, det_] := (nC++; If[TrueQ[det], nCok++; Print["PASS  CONTROL detected: ", nm], nF++; AppendTo[failL, "CONTROL " <> nm]; Print["FAIL  CONTROL NOT detected: ", nm]]);
T00 = AbsoluteTime[];
Print["vr3-a.wls  ", DateString[], "  ", $Version];

Print["\n=== V0 inputs"];
chk["C1 file sha256 01c527bf...", sha[c1file] === "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e"];
chk["defdata sha256 371b13bb...", sha[deffile] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
chk["truth file sha256 625be662...", sha[truthfile] === "625be662ee0642bd25d74eeff40d0835aaf621d775946a8a1f808e13b021a7e6"];
agentHash = <|"c2-link/data/link.m" -> "74aff590292dc2f7f6682ed2b004a7cea7d0a4efd914e63a371703acf450e742",
   "c3-one/data/s1-conds.m" -> "985330d3353ee5a28e80aae68beb5ef3929391e82ae4721d4976fa807667693d",
   "c3-one/data/s1-cert-T20.m" -> "30a66c5622c7a2e2fadc73a6c81dfb80c275cebf64cfecfdc809fa6326bbb2bd",
   "c3-one/data/s1-cert-T12.m" -> "a94c91b2223e3a9354558057e1326e02de2518f490c8a37677ddaecd54797315",
   "c3-two/data/stab-two.m" -> "0870bdbd8add9a1fae063e1bff8cfcbacefb50a808259aa99262c88c6e971669"|>;
chk["the agents' data files have the hashes of their final runs (and of my re-runs)", AllTrue[Keys[agentHash], sha[e7c3 <> "/" <> #] === agentHash[#] &]];
enc = Global`pkgGet[c1file]; def = Global`pkgGet[deffile]; truth = Global`pkgGet[truthfile];
link = Global`pkgGet[e7c3 <> "/c2-link/data/link.m"];
conds1 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-conds.m"]["conds"];
cert20 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-cert-T20.m"]["conditions"];
cert12 = Global`pkgGet[e7c3 <> "/c3-one/data/s1-cert-T12.m"]["conditions"];
two = Global`pkgGet[e7c3 <> "/c3-two/data/stab-two.m"]["conditions"];
trk = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
jOf = AssociationThread[trk -> Range[8]];
Nl = link["Nlist"];
chk["link N = (5,4,4,0,4,4,4,4) in tracker order", Nl === {5, 4, 4, 0, 4, 4, 4, 4} && link["trackerOrder"] === trk];

Print["\n=== V1 positions"];
(* leading data computed here from the C1 file: L, l (exact real), y = Im(ell1 - L t)/pi at t -> infinity + 2 N *)
bnd[j_] := enc["bounds"][trk[[j]]];
Lv = Table[bnd[j]["level"], {j, 8}];
(* every Log whose argument depends on t tends to Log 1 = 0 (its argument is 1 + exponentially small terms): drop them *)
xT = Unique["xT"];
lead0 = Table[Module[{f = bnd[j]["ell1"], e},
    e = Expand[f[xT]] /. Log[a_] /; ! FreeQ[a, xT] :> 0;
    Expand[e - Lv[[j]] xT]], {j, 8}];
chk["the leading part ell1_b(t) - L_b t (t-dependent Logs dropped) is t-free for every label, and each dropped Log has an argument 1 + (terms -> 0)",
  AllTrue[lead0, FreeQ[#, xT] &] && AllTrue[Range[8], Function[j, AllTrue[Cases[Expand[bnd[j]["ell1"][xT]], Log[a_] /; ! FreeQ[a, xT] :> a, Infinity],
       Limit[#, xT -> Infinity] === 1 &]]]];
lv = Re[lead0]; yv = Table[Im[lead0[[j]]]/Pi + 2 Nl[[j]], {j, 8}];
Print["  L = ", Lv, "  l = ", lv, "  y = ", yv];
chk["y_b from the limit of ell1_b - L_b t (exact) + 2 N_b equals the link's y", yv === Table[link["y"][trk[[j]]], {j, 8}]];
chk["l_b from the same limit equals the link's l_p (exact)", AllTrue[Range[8], Simplify[lv[[#]] - link["lp"][trk[[#]]]] === 0 &]];
(* positions with theta = 0; working precision grows with t so that the exponentially small normalised margins are resolved *)
precOf[tv_] := 50 + Ceiling[1.3 tv];
ellAt[tv_] := ellAt[tv] = Module[{p = precOf[tv]}, Table[N[bnd[j]["ell1"][tv], p] + 2 Pi I Nl[[j]], {j, 8}]];
posAt[tv_, {j_Integer, n_Integer}] := ellAt[tv][[j]] + 2 Pi I n;
posAt[tv_, "far", k0_] := Log[50] + Re[ellAt[tv][[5]]] + I Pi k0;
strOf = Association[Map[#["label"] -> # &, def["strings"]]];
idsOf[lab_] := Join[{{strOf[lab]["jo"], strOf[lab]["nStart"]}}, strOf[lab]["canon"][[All, 1]], {"far"}];
P[tv_, id_, k0_] := If[id === "far", posAt[tv, "far", k0], posAt[tv, id]];
imc[x_, y_] := Im[x Conjugate[y]]; rec[x_, y_] := Re[x Conjugate[y]];

(* ---------- c3-one: the margin of a record ---------- *)
mSgnOne = Association[Map[#["pair"] -> #["sgn"] &, Select[conds1, #["kind"] === "A" && #["alt"] === "m" &]]];
margin1[c_, tv_] := Module[{k0, A, B, O, ids, pa, pb},
   Switch[c["kind"],
    "B1" | "S3", k0 = strOf[c["string"]]["k0"]; A = P[tv, c["A"], k0]; B = P[tv, c["B"], k0]; O = P[tv, c["O"], k0];
     Switch[c["alt"], "c", imc[O - A, B - A], "fb", rec[O - A, B - A], "fa", rec[O - B, B - A]],
    "B2", k0 = strOf[c["string"]]["k0"]; ids = idsOf[c["string"]];
     imc[P[tv, ids[[c["bend"] + 2]], k0] - P[tv, ids[[c["bend"] + 1]], k0], P[tv, ids[[c["bend"] + 1]], k0] - P[tv, ids[[c["bend"]]], k0]],
    "A", pa = ellAt[tv][[c["pair"][[1]]]]; pb = ellAt[tv][[c["pair"][[2]]]];
     If[c["alt"] === "m", Im[pa - pb] - 2 Pi c["n"], Module[{sg = mSgnOne[c["pair"]]}, 2 Pi - sg (Im[pa - pb] - 2 Pi c["n"])]],
    "B0", Re[ellAt[tv][[c["pair"][[1]]]] - ellAt[tv][[c["pair"][[2]]]]]]];
normF[mv_, tv_, w_] := mv/(tv^w[[1]] Exp[-tv/2]^w[[2]]);

(* sample times: dense on [5, 6], then on [6, 20], tail points *)
tGrid = Union[5 + Range[0, 100]/100, 6 + Range[0, 140]/10];
tTail = {20, 41/2, 21, 22, 25, 30, 40, 60, 100, 160};
tAll = Union[tGrid, tTail];
Print["  sample times: ", Length[tGrid], " in [5, 20], ", Length[tTail], " tail points up to ", Max[tTail]];
Do[ellAt[tv], {tv, tAll}];
Print["  positions computed  [", Round[AbsoluteTime[] - T00, 0.1], " s]"];

Print["\n=== V2 c3-one: every piece of both covers (T1 = 20, 12) and the tails"];
(* tolerance: the stored lower bounds are N[lb, 12] (12 significant digits) *)
tolRel = 10^-10;
viol1 = {}; minSlack1 = Infinity; nTests1 = 0;
Do[Module[{cert = certs[[2]], T1 = certs[[1]]},
   Do[Module[{c = conds1[[i]], cr = cert[[i]], w},
      If[cr["id"] =!= c["id"], Print["ID MISMATCH ", i]; Abort[]];
      w = cr["weight"];
      Do[Module[{sg = seg["sgn"]},
         Do[Module[{ta = pc[[1]], tb = pc[[2]], lb = pc[[4]], ts},
            ts = Select[tGrid, ta <= # <= tb &];
            Do[Module[{F = sg normF[margin1[c, tv], tv, w], sl},
               nTests1++; sl = F - lb;
               minSlack1 = Min[minSlack1, sl/Max[Abs[lb], 10^-30]];
               If[sl < -tolRel Abs[lb], AppendTo[viol1, {T1, c["id"], N[tv, 6], N[F, 12], lb}]]], {tv, ts}]], {pc, seg["pieces"]}];
         If[seg["tail"] =!= None,
          Do[Module[{F = sg normF[margin1[c, tv], tv, w]}, nTests1++;
             If[F - seg["tail"]["lb"] < -tolRel Abs[seg["tail"]["lb"]], AppendTo[viol1, {T1, c["id"], N[tv, 6], N[F, 12], seg["tail"]["lb"], "tail"}]]],
           {tv, Select[tAll, # >= T1 &]}]]], {seg, cr["segments"]}]], {i, Length[conds1]}]],
  {certs, {{20, cert20}, {12, cert12}}}];
Print["  tests ", nTests1, ";  violations ", Length[viol1], If[viol1 =!= {}, "  e.g. " <> ToString[Take[viol1, UpTo[6]]], ""],
  ";  smallest relative slack (F - lb)/|lb| ", N[minSlack1, 4], "  [", Round[AbsoluteTime[] - T00, 0.1], " s]"];
chk["c3-one: at every sample time of every piece (both covers) and of the tails, the explicit-model normalised margin >= the certified lower bound (" <> ToString[nTests1] <> " tests)", viol1 === {}];

Print["\n=== V3 c3-two: every condition, cover [5,12] + tail >= 12 and cover [5,20] + tail >= 20, and the [5,6] minimum"];
lab2id[{lab_String, n_Integer}] := {jOf[lab], n};
lab2id[{"far", k0_Integer}] := "far";
mSgnTwo = Association[Map[#["key"][[2]] -> #["expectedSign"] &, Select[two, #["kind"] === "A" && #["relation"] === "m" &]]];
yOfLab[lab_] := yv[[jOf[lab]]];
margin2[c_, tv_] := Module[{k = c["key"], k0, A, B, O, ids, i, pa, pb, n},
   Switch[k[[1]],
    "B1", k0 = strOf[k[[2]]]["k0"]; A = P[tv, lab2id[k[[4]]], k0]; B = P[tv, lab2id[k[[5]]], k0]; O = P[tv, lab2id[k[[6]]], k0];
     Switch[c["relation"], "c", imc[O - A, B - A], "fb", rec[O - A, B - A], "fa", rec[O - B, B - A]],
    "B2", k0 = strOf[k[[2]]]["k0"]; ids = idsOf[k[[2]]]; i = k[[3]];
     imc[P[tv, ids[[i + 2]], k0] - P[tv, ids[[i + 1]], k0], P[tv, ids[[i + 1]], k0] - P[tv, ids[[i]], k0]],
    "A", pa = ellAt[tv][[jOf[k[[2, 1]]]]]; pb = ellAt[tv][[jOf[k[[2, 2]]]]]; n = Round[(yOfLab[k[[2, 1]]] - yOfLab[k[[2, 2]]])/2];
     If[k[[3]] === "m", Im[pa - pb] - 2 Pi n, 2 Pi - mSgnTwo[k[[2]]] (Im[pa - pb] - 2 Pi n)],
    "B0", Re[ellAt[tv][[jOf[k[[2, 1]]]]] - ellAt[tv][[jOf[k[[2, 2]]]]]]]];
viol2 = {}; nTests2 = 0; minSlack2 = Infinity;
Do[Module[{w = c["weight"], es = c["expectedSign"], vals},
   vals = Association[Map[# -> es normF[margin2[c, #], #, w] &, tAll]];
   Do[Module[{lbP = cv[[2]]["piecesMin"], lbT = cv[[2]]["tailMin"], T1 = cv[[1]]},
      Do[nTests2++; Module[{lb = If[tv < T1, lbP, If[tv == T1, Min[lbP, lbT], lbT]]},
          minSlack2 = Min[minSlack2, (vals[tv] - lb)/Max[Abs[lb], 10^-30]];
          If[vals[tv] < lb, AppendTo[viol2, {c["key"], T1, N[tv, 6], N[vals[tv], 10], N[lb, 10]}]]], {tv, tAll}]], {cv, {{12, c["cover12"]}, {20, c["cover20"]}}}];
   Do[nTests2++; If[vals[tv] < c["minLB56"], AppendTo[viol2, {c["key"], "56", N[tv, 6], N[vals[tv], 10], N[c["minLB56"], 10]}]], {tv, Select[tAll, # <= 6 &]}]],
  {c, two}];
Print["  tests ", nTests2, ";  violations ", Length[viol2], If[viol2 =!= {}, "  e.g. " <> ToString[Take[viol2, UpTo[6]]], ""],
  ";  smallest relative slack ", N[minSlack2, 4], "  [", Round[AbsoluteTime[] - T00, 0.1], " s]"];
chk["c3-two: at every sample time the explicit-model normalised margin >= the certified per-condition lower bound (pieces of [5,T1], tails, [5,6]) (" <> ToString[nTests2] <> " tests)", viol2 === {}];
(* the smallest explicit-model normalised margins by class on the grid (information) *)
Module[{byCl = GroupBy[two, {#["kind"], #["class"]} &]},
  Print["  smallest explicit-model sign*F on [5, 20] by class (c3-two classes) and the certified minimum (certifiedMinMargin):"];
  KeyValueMap[Function[{kc, cs}, Module[{mn = Min[Flatten[Map[Function[c, Map[c["expectedSign"] normF[margin2[c, #], #, c["weight"]] &, tGrid]], cs]]],
       cm = Min[cs[[All, "certifiedMinMargin"]]]},
      Print["    ", StringPadRight[ToString[kc], 34], StringPadLeft[ToString[Length[cs]], 5], "   grid min ", N[mn, 6], "   certified min ", N[cm, 6]]]], byCl]];

Print["\n=== V4 truth-root containment (C1's 400-digit roots at t = 5, 6, 8, 10, 15, 20): |ell_true - ell1 - 2 pi i N| <= E_b(t)"];
Module[{bad = {}, worst = 0},
  Do[Module[{u = truth["u"][tv]},
     Do[Module[{e1 = N[bnd[j]["ell1"][tv], 300], th, Eb},
        th = Log[u[bnd[j]["corner"]] Exp[-e1]];   (* principal log of the ratio: the theta of the continued log once N is right *)
        Eb = bnd[j]["Epoly"] /. Global`s -> N[Exp[-tv/2], 60];
        worst = Max[worst, Abs[th]/Eb];
        If[! (Abs[th] <= Eb), AppendTo[bad, {tv, trk[[j]]}]]], {j, 8}]], {tv, {5, 6, 8, 10, 15, 20}}];
  Print["  largest |theta|/E: ", N[worst, 8]];
  chk["at the six truth times every root satisfies |Log(u_b e^{-ell1_b})| <= E_b(t) (numerical sanity of C1 and of the corner map)", bad === {}]];

Print["\n=== V5 controls (the test must be able to fail)"];
violQ[vals_List, lb_] := AnyTrue[vals, # < lb &];
(* (K1) resolution: c3-two's binding condition with its lower bound raised to (explicit-model minimum on the grid of [5,6]) x (1 + 10^-6)
   must be flagged by the same predicate as the main test *)
Module[{c = First[SortBy[two, #["certifiedMinMargin"] &]], vals},
  vals = Map[c["expectedSign"] normF[margin2[c, #], #, c["weight"]] &, Select[tAll, # <= 6 &]];
  Print["  binding condition ", c["key"], ": certified minLB56 ", N[c["minLB56"], 8], ", explicit-model min on the grid of [5,6] ", N[Min[vals], 8],
   " at t = ", N[Select[tAll, # <= 6 &][[First[Ordering[vals, 1]]]], 6]];
  ctl["(K1) the binding lower bound raised to (grid minimum)(1 + 10^-6) is flagged; the certified one is not",
   violQ[vals, Min[vals] (1 + 10^-6)] && ! violQ[vals, c["minLB56"]]]];
(* (K1b) one crossing condition of c3-two with its expected sign flipped is flagged *)
Module[{c = SelectFirst[two, #["class"] === "crossing" &], vals},
  vals = Map[-c["expectedSign"] normF[margin2[c, #], #, c["weight"]] &, tAll];
  ctl["(K1b) a crossing condition with its expected sign flipped violates its certified lower bound", violQ[vals, c["certifiedMinMargin"]]]];
(* (K2) a wrong lift N_2'' + 1 in the model: c3-two's crossing conditions involving 2'' violate their lower bounds *)
Module[{save = Nl, nv = 0},
  Nl = ReplacePart[Nl, 6 -> Nl[[6]] + 1]; Clear[ellAt];
  ellAt[tv_] := ellAt[tv] = Module[{p = precOf[tv]}, Table[N[bnd[j]["ell1"][tv], p] + 2 Pi I Nl[[j]], {j, 8}]];
  Do[Module[{w = c["weight"], es = c["expectedSign"]},
     If[es normF[margin2[c, 10], 10, w] < c["certifiedMinMargin"], nv++]], {c, Select[two, #["kind"] === "B1" && #["class"] === "crossing" &]}];
  Nl = save; Clear[ellAt];
  ellAt[tv_] := ellAt[tv] = Module[{p = precOf[tv]}, Table[N[bnd[j]["ell1"][tv], p] + 2 Pi I Nl[[j]], {j, 8}]];
  ctl["(K2) with N_2'' + 1 the explicit model violates the certified bounds of " <> ToString[nv] <> " crossing conditions at t = 10", nv > 0]];
(* (K3) psi omitted (positions L t + l + i pi y only): the degenerate conditions (C partners, exp-small (A), C pair) fall below their bounds *)
Module[{nv = 0, deg = Select[two, MemberQ[{"plateau@A", "plateau@B", "exp-small", "C pair"}, #["class"]] &]},
  Clear[ellAt];
  ellAt[tv_] := ellAt[tv] = Table[N[Lv[[j]] tv + lv[[j]] + I Pi yv[[j]], precOf[tv]], {j, 8}];
  Do[If[c["expectedSign"] normF[margin2[c, 10], 10, c["weight"]] < c["certifiedMinMargin"], nv++], {c, deg}];
  Clear[ellAt];
  ellAt[tv_] := ellAt[tv] = Module[{p = precOf[tv]}, Table[N[bnd[j]["ell1"][tv], p] + 2 Pi I Nl[[j]], {j, 8}]];
  ctl["(K3) with psi omitted all " <> ToString[Length[deg]] <> " degenerate conditions violate their certified bounds at t = 10 (" <> ToString[nv] <> ")", nv == Length[deg] && nv == 64]];

Print["\n=== SUMMARY   [", Round[AbsoluteTime[] - T00, 0.1], " s]"];
Print["  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCok, " of ", nC, " detected"];
If[nF == 0 && nCok == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["failed: ", failL]; Print["SOME CHECKS FAILED"]; Exit[1]];
