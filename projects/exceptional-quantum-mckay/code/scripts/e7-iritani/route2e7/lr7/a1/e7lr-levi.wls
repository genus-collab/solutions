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
(* e7lr-levi.wls -- agent a1, stage A part 1 (a): the Levi form S_i = s_i + R_i of the seven fundamental orbit sums of E7, EXACTLY.
   L0  validation of the generic code on E6: the Levi forms of S_1..S_6 recomputed with this script's code equal the stored E6 Levi forms
       (work/route2/lr/trop/data/trop-levi.m) identically; the published counts 4, 21, 63, 21, 4, 9, the w_3-exponents {0,-1,-2,-3} and the
       grade-one parts (eq:E6Igrade1 of sec16-05-local.tex) are reproduced.
   L1  E7: the orbits; the W_L-groups (W_L = W(A2) x W(A3) x W(A1), generated by s_j, j != 3) are complete orbits of the arm permutations.
   L2  E7: every weight's monomial Q^m w^lambda equals, after w -> Levi variables, its Levi monomial (exact Laurent monomial identity).
   L3  E7: every reduction of a monomial symmetric function to elementary symmetric functions has zero remainder and re-expands exactly.
   L4  E7: grade-0 parts s_i = (a1, a2, w3, b3, b2, b1, g); structure of R_i (Q3-exponent = grade, integer coefficients, non-negative
       Q-exponents, w3-exponents), the numbers of monomials, the grade-one parts.
   L5  E7: end-to-end exact check of S_i(Q, w) = s_i + R_i at random rational points (exact arithmetic), and Y_i(X') = E_i S_i(Q, w) at a random
       complex point; controls.
   Output: data/e7-levi.m. *)
Global`pkgGet[(Global`pkgVSP <> "/e7lr/a1/e7lr-lib.wl")];
Print["e7lr-levi.wls  ", DateString[]];
SeedRandom[20261006];

(* ---------- L0: E6 validation ---------- *)
section["L0  E6 validation of the generic Levi code"];
g6 = grp["E6"];
lf6 = Table[leviForm[g6, i], {i, 6}];
chk["E6: every W_L-group is a complete set of arm permutations and every reduction has zero remainder", AllTrue[lf6, #["bad"] === {} &]];
old6 = Global`pkgGet[projDir <> "/work/route2/lr/trop/data/trop-levi.m"];
map6 = {s1e -> aS[1], s2e -> Qv[1] aS[2], s1f -> bS[1], s2f -> Qv[5] bS[2], s1g -> gS, Zv -> W3};
diff6 = Table[Expand[lf6[[i]]["form"] - (old6["leviForm"][[i]] /. map6)], {i, 6}];
chk["E6: the recomputed Levi forms equal the stored E6 Levi forms (trop-levi.m) identically, gradeTag included", diff6 === {0, 0, 0, 0, 0, 0}];
grade0[f_] := Coefficient[f, gradeTag, 0];
remR[f_] := Expand[(f - grade0[f]) /. gradeTag -> 1];
nTerms[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];
R6 = Table[remR[lf6[[i]]["form"]], {i, 6}];
cnt6 = nTerms /@ R6;
Print["  E6: numbers of monomials of R_1..R_6: ", cnt6];
chk["E6: the numbers of monomials of R_1..R_6 are 4, 21, 63, 21, 4, 9 (lem:E6Ilevi (a))", cnt6 == {4, 21, 63, 21, 4, 9}];
w3exps[e_] := Union[Exponent[#, W3] & /@ (List @@ (e + zz0) /. zz0 -> Nothing)];
w3e6 = Union @@ (w3exps /@ R6);
chk["E6: the w3-exponents of the R_i lie in {0, -1, -2, -3} and all four occur", w3e6 == {-3, -2, -1, 0}];
g1pub6 = {Qv[1] Qv[2] Qv[3] bS[2] gS/W3, Qv[2] Qv[3] aS[1] bS[2] gS/W3, Qv[3] aS[2] bS[2] gS/W3, Qv[3] Qv[4] aS[2] bS[1] gS/W3,
   Qv[3] Qv[4] Qv[5] aS[2] gS/W3, Qv[3] Qv[6] aS[2] bS[2]/W3};
chk["E6: the grade-one parts equal eq:E6Igrade1", Table[Expand[Coefficient[lf6[[i]]["form"], gradeTag, 1] - g1pub6[[i]]], {i, 6}] === {0, 0, 0, 0, 0, 0}];
ctrl["E6: a wrong normalisation (b2 = e_2(f)/Q4 instead of /Q5) breaks the agreement with the stored forms",
  Expand[lf6[[4]]["form"] - (old6["leviForm"][[4]] /. (map6 /. (s2f -> Qv[5] bS[2]) -> (s2f -> Qv[4] bS[2])))] =!= 0];

(* ---------- L1: E7 groups ---------- *)
section["L1  E7: orbits and W_L-groups"];
g7 = grp["E7"];
chk["E7 orbits: sizes 126, 2016, 10080, 4032, 756, 56, 576; each contains omega_i and is closed under s_1..s_7",
  (Length /@ g7["orbits"]) == {126, 2016, 10080, 4032, 756, 56, 576} && AllTrue[Range[7], MemberQ[g7["orbits"][[#]], g7["fw"][[#]]] &] &&
   AllTrue[Range[7], Function[i, AllTrue[Range[7], Function[j, Sort[(# - (g7["Cart"] . #)[[j]] UnitVector[7, j]) & /@ g7["orbits"][[i]]] === g7["orbits"][[i]]]]]]];
chk["E7 data: fw = Inverse[Cart] agrees with Cinv of e7lg-fix.m; omega_3 = (4, 8, 12, 9, 6, 3, 6)",
  g7["fw"] == ("Cinv" /. Global`pkgGet[projDir <> "/work/eki/data/e7lg-fix.m"]) && g7["fw"][[3]] == {4, 8, 12, 9, 6, 3, 6}];
tm0 = AbsoluteTime[];
lf7 = Table[leviForm[g7, i], {i, 7}];
Print["  Levi forms computed in ", Round[AbsoluteTime[] - tm0, 0.1], " s;  W_L-groups per orbit: ", Table[lf7[[i]]["nGroups"], {i, 7}]];
chk["E7: every W_L-group is exactly the set of all arm permutations of its exponent vectors (one weight each) and every reduction has zero remainder",
  AllTrue[lf7, #["bad"] === {} &]];
chk["E7: the group sizes add up to the orbit sizes", Table[Total[lf7[[i]]["groupSizes"]], {i, 7}] == (Length /@ g7["orbits"])];
(* the groups are W_L-orbits: closed under s_j, j != 3 *)
levRefl[c_, j_] := c - (g7["Cart"] . c)[[j]] UnitVector[7, j];
grpClosed = AllTrue[Flatten[Table[Module[{ws = Sort[gg[[5]]]}, And @@ Table[Sort[levRefl[#, j] & /@ ws] === ws, {j, {1, 2, 4, 5, 6, 7}}]], {i, 7}, {gg, lf7[[i]]["groups"]}]], TrueQ];
chk["E7: each group is closed under the reflections s_1, s_2, s_4, s_5, s_6, s_7 (so the groups are the W_L-orbits)", grpClosed];

(* ---------- L2: monomial identities ---------- *)
section["L2  E7: the Levi monomial of every weight"];
wL = wOfLevi[g7]; lastR = lastVarRule[g7];
Print["  w in Levi variables: ", InputForm[wL]];
Print["  product relations: ", InputForm[lastR]];
monOK = Table[Module[{c = gg, lt, lhs, rhs},
     lt = leviTerm[g7, i, c];
     lhs = (Times @@ (QQ[g7]^(g7["fw"][[i]] - c))) (Times @@ (wL^(g7["Cart"] . c)));
     rhs = lt[[1]] W3^lt[[2]] Product[Times @@ (g7["armVars"][[a]]^lt[[3, a]]), {a, 3}] /. lastR;
     Together[lhs/rhs] === 1], {i, 7}, {gg, g7["orbits"][[i]]}];
chk["E7: for all 17642 weights, Q^m w^lambda (w in Levi variables) = Q-prefactor x w3^k x arm monomials (with x_last eliminated)", AllTrue[Flatten[monOK], TrueQ]];
Module[{c = g7["orbits"][[3, 17]], lt, lhs, rhs},
  lt = leviTerm[g7, 3, c];
  lhs = (Times @@ (QQ[g7]^(g7["fw"][[3]] - c))) (Times @@ (wL^(g7["Cart"] . c)));
  rhs = Qv[1] lt[[1]] W3^lt[[2]] Product[Times @@ (g7["armVars"][[a]]^lt[[3, a]]), {a, 3}] /. lastR;
  ctrl["L2: an extra factor Q1 in one prefactor is detected", Together[lhs/rhs] =!= 1]];

(* ---------- L3: reductions ---------- *)
section["L3  E7: the symmetric reductions re-expand exactly"];
redKeys = symRedKeys;
Print["  ", Length[redKeys], " distinct reductions (E6 and E7)"];
reexp = Table[Module[{n = k[[1]], l = k[[2]], xs, red, back},
     xs = Array[xx, n]; red = symRed[n, l];
     back = red[[1]] /. Table[el[j] -> SymmetricPolynomial[j, xs], {j, n}];
     Expand[back - monSym[l, xs]] === 0 && red[[2]] === 0], {k, redKeys}];
chk["every stored reduction m_lambda = poly(e_1..e_n) re-expands to m_lambda exactly (zero remainder)", AllTrue[reexp, TrueQ]];
Module[{xs = Array[xx, 4], red = symRed[4, {2, 1, 0, 0}]},
  ctrl["L3: the reduction of m_(2,1) with e_1 e_2 replaced by e_1^3 does not re-expand", Expand[((red[[1]] /. el[1] el[2] -> el[1]^3) /. Table[el[j] -> SymmetricPolynomial[j, xs], {j, 4}]) - monSym[{2, 1, 0, 0}, xs]] =!= 0]];

(* ---------- L4: structure ---------- *)
section["L4  E7: grade-0 parts, the remainders R_i, counts, grade-one parts"];
S7 = Table[lf7[[i]]["form"], {i, 7}];
s7 = Table[grade0[S7[[i]]], {i, 7}];
Print["  grade-0 parts: ", InputForm[s7]];
chk["E7: grade-0 parts (s_1..s_7) = (a1, a2, w3, b3, b2, b1, g)", Expand[s7 - {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS}] === {0, 0, 0, 0, 0, 0, 0}];
R7 = Table[remR[S7[[i]]], {i, 7}];
cnt7 = nTerms /@ R7;
Print["  numbers of monomials of R_1..R_7: ", cnt7];
termsOf[e_] := If[Head[e] === Plus, List @@ e, {e}];
levSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], gS};
qPart[term_] := Times @@ (QQ[g7]^(Exponent[term, #] & /@ QQ[g7]));
gradeTerms = Table[Flatten[Table[Module[{p = Coefficient[S7[[i]], gradeTag, gr]}, {gr, #} & /@ termsOf[Expand[p]]], {gr, 1, Exponent[S7[[i]], gradeTag]}], 1], {i, 7}];
gradeTerms = Map[DeleteCases[#, {_, 0}] &, gradeTerms];
chk["E7: every monomial of every R_i has Q3-exponent equal to its alpha_3-grade (>= 1)", AllTrue[Flatten[gradeTerms, 1], Exponent[#[[2]], Qv[3]] == #[[1]] && #[[1]] >= 1 &]];
chk["E7: every coefficient of every R_i is an integer times a monomial in Q_1..Q_7 with non-negative exponents (and the Levi symbols, w3 enter as monomials)",
  AllTrue[Flatten[gradeTerms, 1], Module[{tt = #[[2]], c, rest},
     c = tt /. Thread[Join[QQ[g7], levSyms, {W3}] -> 1];
     IntegerQ[c] && c != 0 && AllTrue[Exponent[tt, #] & /@ Join[QQ[g7], levSyms], # >= 0 &] &&
      PolynomialQ[tt W3^10, Join[QQ[g7], levSyms, {W3}]]] &]];
w3e7 = Table[w3exps[R7[[i]]], {i, 7}];
Print["  w3-exponents of R_1..R_7: ", w3e7];
chk["E7: the w3-exponents of all R_i lie in {0, -1, -2, -3, -4}", SubsetQ[{0, -1, -2, -3, -4}, Union @@ w3e7]];
(* the C-corner condition: grade j, w3-exponent -k with 2 j - k >= 1, so that at w3 ~ r every monomial is O(r) *)
cCond = Table[Min[(2 #[[1]] + Exponent[#[[2]], W3]) & /@ gradeTerms[[i]]], {i, 7}];
Print["  min over the monomials of R_i of (2 grade + w3-exponent): ", cCond];
chk["E7: every monomial of every R_i has 2 grade + (w3-exponent) >= 1 (each is O(r) at |w3| ~ |r|, r^2 = Q3)", Min[cCond] >= 1];
g1parts = Table[Factor[Coefficient[S7[[i]], gradeTag, 1]], {i, 7}];
Do[Print["  R_", i, "^(1) = ", InputForm[g1parts[[i]]]], {i, 7}];
g1pred = {Qv[1] Qv[2] Qv[3] bS[3] gS/W3, Qv[2] Qv[3] aS[1] bS[3] gS/W3, Qv[3] aS[2] bS[3] gS/W3, Qv[3] Qv[4] aS[2] bS[2] gS/W3,
   Qv[3] Qv[4] Qv[5] aS[2] bS[1] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] aS[2] gS/W3, Qv[3] Qv[7] aS[2] bS[3]/W3};
chk["E7: the grade-one parts are R_1^(1) = Q1Q2Q3 b3 g/w3, R_2^(1) = Q2Q3 a1 b3 g/w3, R_3^(1) = Q3 a2 b3 g/w3, R_4^(1) = Q3Q4 a2 b2 g/w3, R_5^(1) = Q3Q4Q5 a2 b1 g/w3, R_6^(1) = Q3Q4Q5Q6 a2 g/w3, R_7^(1) = Q3Q7 a2 b3/w3",
  Table[Expand[Coefficient[S7[[i]], gradeTag, 1] - g1pred[[i]]], {i, 7}] === {0, 0, 0, 0, 0, 0, 0}];
maxGr = Table[Exponent[S7[[i]], gradeTag], {i, 7}];
Print["  maximal alpha_3-grades: ", maxGr, " (= 2 (omega_i)_3: ", 2 g7["fw"][[All, 3]], ")"];
chk["E7: the maximal alpha_3-grade of S_i is 2 (omega_i)_3 (w_0 = -1)", maxGr == 2 g7["fw"][[All, 3]]];
Do[Print["  S_", i, ": monomials of R_i by grade: ", Table[nTerms[Expand[Coefficient[S7[[i]], gradeTag, gr]]], {gr, 1, maxGr[[i]]}],
   ";  w3-exponents by grade: ", Table[w3exps[Expand[Coefficient[S7[[i]], gradeTag, gr]]], {gr, 1, maxGr[[i]]}]], {i, 7}];

(* ---------- L5: end-to-end exact checks ---------- *)
section["L5  E7: S_i(Q, w) = s_i + R_i at random exact rational points; Y_i(X') = E_i S_i(Q, w) numerically"];
SofQw[i_, Qs_, ws_] := Total[(Times @@ (Qs^(g7["fw"][[i]] - #))) (Times @@ (ws^(g7["Cart"] . #))) & /@ g7["orbits"][[i]]];
symVals[Qs_, lv_] := Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2, w3 = lv[[7]], qr},
   {e1, e2, f1, f2, f3, g1} = lv[[1 ;; 6]];
   qr = Thread[QQ[g7] -> Qs];
   e3 = (Qv[1]^2 Qv[2] /. qr) w3/(e1 e2); f4 = (Qv[6]^3 Qv[5]^2 Qv[4] /. qr) w3/(f1 f2 f3); g2 = (Qv[7] /. qr) w3/g1;
   Join[qr, {aS[1] -> e1 + e2 + e3, aS[2] -> (e1 e2 + e1 e3 + e2 e3)/(Qv[1] /. qr),
     bS[1] -> f1 + f2 + f3 + f4, bS[2] -> (f1 f2 + f1 f3 + f1 f4 + f2 f3 + f2 f4 + f3 f4)/(Qv[6] /. qr),
     bS[3] -> (f1 f2 f3 + f1 f2 f4 + f1 f3 f4 + f2 f3 f4)/(Qv[6]^2 Qv[5] /. qr), gS -> g1 + g2, W3 -> w3, gradeTag -> 1}]];
wVals[Qs_, lv_] := Module[{qr = Thread[QQ[g7] -> Qs], e1, e2, f1, f2, f3, g1, w3 = lv[[7]]},
   {e1, e2, f1, f2, f3, g1} = lv[[1 ;; 6]];
   {e1, e1 e2/(Qv[1] /. qr), w3, f1 f2 f3/(Qv[6]^2 Qv[5] /. qr), f1 f2/(Qv[6] /. qr), f1, g1}];
ratPts = Table[{RandomInteger[{1, 9}, 7]/RandomInteger[{2, 13}, 7], RandomInteger[{1, 11}, 7]/RandomInteger[{2, 7}, 7]}, {3}];
e2e = Table[Module[{Qs = pt[[1]], lv = pt[[2]], sv, wv0},
     sv = symVals[Qs, lv]; wv0 = wVals[Qs, lv];
     Table[(S7[[i]] /. sv) - SofQw[i, Qs, wv0], {i, 7}]], {pt, ratPts}];
Print["  exact differences (3 points x 7 orbits): ", e2e];
chk["E7: at 3 random rational points S_i(Q, w) = (s_i + R_i) exactly for i = 1..7 (exact rational arithmetic)", AllTrue[Flatten[e2e], # === 0 &]];
Module[{Qs = ratPts[[1, 1]], lv = ratPts[[1, 2]], sv, wv0, bad},
  sv = symVals[Qs, lv]; wv0 = wVals[Qs, lv];
  (* run 1 (logs/e7lr-levi-run1.log): this control applied the shift to the form instead of to the substitution rules and so changed
     nothing (control not detected); the shift is now applied to the value of a2 in the substitution *)
  bad = S7[[3]] /. (sv /. (aS[2] -> v_) :> (aS[2] -> v + 1/1000));
  ctrl["L5: with a2 shifted by 1/1000 the Levi form of S_3 differs from S_3", bad - SofQw[3, Qs, wv0] =!= 0];
  bad = (Expand[S7[[4]] - gradeTag^2 Coefficient[S7[[4]], gradeTag, 2]]) /. sv;
  ctrl["L5: dropping the grade-2 part of S_4 is detected", bad - SofQw[4, Qs, wv0] =!= 0]];
(* the bookkeeping identity Y_i(X') = e^{<omega_i, X>} S_i(Q, w) at a random complex point *)
Module[{x = RandomComplex[{-1 - I, 1 + I}, 7, WorkingPrecision -> 40], xp, Qn, wn, lhs, rhs, err, errC},
  xp = x + RandomComplex[{-1/2 - I/2, 1/2 + I/2}, 7, WorkingPrecision -> 40];
  Qn = Exp[-x]; wn = Exp[g7["fw"] . (xp - x)];
  lhs = Table[Total[Exp[(# . xp) & /@ g7["orbits"][[i]]]], {i, 7}];
  rhs = Table[Exp[g7["fw"][[i]] . x] SofQw[i, Qn, wn], {i, 7}];
  err = Max[Abs[lhs/rhs - 1]]; errC = Abs[Total[Exp[(# . (xp + UnitVector[7, 3]/10)) & /@ g7["orbits"][[3]]]]/rhs[[3]] - 1];
  chk["E7: Y_i(X') = e^{<omega_i, X>} S_i(Q, w) at a random complex point, i = 1..7 (relative " <> sfE[err] <> ")", err < 10^-30];
  ctrl["L5: with X' shifted by 1/10 in x'_3 the identity fails (" <> sfE[errC] <> ")", errC > 10^-3]];

Global`pkgPut[<|"note" -> "agent a1 (e7lr-levi.wls): the exact Levi form of the seven fundamental orbit sums of E7 (project labelling, trivalent node 3, arms {2,1}, {4,5,6}, {7}). S_i = sum over grades g of gradeTag^g (grade-g part); s_i = grade-0 part; R_i = S_i - s_i (gradeTag -> 1). Symbols: Qv[k] = Q_k = e^{-<alpha_k, X>}; W3 = w_3 = e^{<omega_3, X' - X>}; aS[1] = a1 = e1+e2+e3, aS[2] = a2 = e_2(e)/Q1; bS[1] = b1 = f1+..+f4, bS[2] = b2 = e_2(f)/Q6, bS[3] = b3 = e_3(f)/(Q6^2 Q5); gS = g = g1+g2; arm variables e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; f1 = w6, f2 = Q6 w5/w6, f3 = Q6 Q5 w4/w5, f4 = Q6 Q5 Q4 w3/w4; g1 = w7, g2 = Q7 w3/w7 (e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3).",
   "S" -> S7, "s" -> s7, "R" -> R7, "counts" -> cnt7, "w3exps" -> w3e7, "grade1" -> g1parts, "maxGrade" -> maxGr,
   "wOfLevi" -> wL, "productRelations" -> lastR, "nGroups" -> Table[lf7[[i]]["nGroups"], {i, 7}]|>, a1Dir <> "/data/e7-levi.m"];
Print["  wrote data/e7-levi.m"];
summaryExit[];
