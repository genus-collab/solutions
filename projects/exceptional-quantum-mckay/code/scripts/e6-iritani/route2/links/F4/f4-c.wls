(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* f4-c.wls -- agent F4, part C: re-verification (on the pinned files) of the two item-4 identities through which item 4's wall points
   become roots of D: (C1) the Levi form of the orbit sums, S_i(Q, z) = LeviForm_i(e, f, g, Z) as Laurent polynomials (item 4 solves its wall
   system in the Levi variables), and (C2) the frame monomials e^{<alpha_j, X'>} in the Levi variables, so that every wall item 4 imposes
   (a double root of the e-cubic, f-cubic or g-quadratic, or Z^2 = Q3 pe pf g1) is e^{<beta, X'>} = 1 for a ROOT beta, hence Delta(X') = 0.
   Exact symbolic identities; controls: a perturbed Levi term, a wrong frame monomial. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/links/F4/f4-lib.wl"];
Print["f4-c.wls   ", DateString[]];
f4LoadItem4[];
fsec["C1  the Levi form (item 4's data/trop-levi.m) is the orbit sum S_i(Q, z)"];
evz = {zv[1], Qv[1] zv[2]/zv[1], Qv[1] Qv[2] zv[3]/zv[2]};
fvz = {zv[5], Qv[5] zv[4]/zv[5], Qv[5] Qv[4] zv[3]/zv[4]};
gvz = {zv[6], Qv[6] zv[3]/zv[6]};
symR = {s1e -> Total[evz], s2e -> evz[[1]] evz[[2]] + evz[[1]] evz[[3]] + evz[[2]] evz[[3]], s1f -> Total[fvz],
   s2f -> fvz[[1]] fvz[[2]] + fvz[[1]] fvz[[3]] + fvz[[2]] fvz[[3]], s1g -> Total[gvz], Zv -> zv[3]};
fchk["C1: e1 e2 e3 = Q1^2 Q2 Z, f1 f2 f3 = Q5^2 Q4 Z, g1 g2 = Q6 Z (the products eliminated in the Levi form)",
  Together[Times @@ evz - Qv[1]^2 Qv[2] zv[3]] === 0 && Together[Times @@ fvz - Qv[5]^2 Qv[4] zv[3]] === 0 && Together[Times @@ gvz - Qv[6] zv[3]] === 0];
lev = Table[Expand[(leviRawA[[i]] /. gradeTag -> 1 /. symR) - SofQz[i]], {i, 6}];
fchk["C1: LeviForm_i = S_i(Q, z) exactly as Laurent polynomials in z and Q, i = 1..6", lev === {0, 0, 0, 0, 0, 0}];
fctl["C1: a perturbed Levi term (+ Q2 Q3/Z^2 in S_3) breaks it", Expand[((leviRawA[[3]] + Qv[2] Qv[3] gradeTag/Zv^2) /. gradeTag -> 1 /. symR) - SofQz[3]] =!= 0];
fsec["C2  the walls item 4 imposes are reflection walls"];
Module[{e1, e2, f1, f2, g1, Z, e3, f3, g2, zf, mon, claim, rts = Join[posRoots, -posRoots]},
  e3 = Qv[1]^2 Qv[2] Z/(e1 e2); f3 = Qv[5]^2 Qv[4] Z/(f1 f2); g2 = Qv[6] Z/g1;
  zf = {e1, e1 e2/Qv[1], Z, f1 f2/Qv[5], f1, g1};
  fchk["C2: trop-lib's zOfLevi is this frame (z_1..z_6 in the Levi variables)", zOfLevi[{e1, e2, f1, f2, g1, Z}] === zf];
  (* e^{<alpha_j, X'>} = e^{x_j} e^{<alpha_j, X'-X>} = (1/Q_j) prod_k z_k^Cart[j,k] *)
  mon = Table[(1/Qv[j]) Times @@ (zf^Cart[[j]]), {j, 6}];
  claim = {e1/e2, e2/e3, Z^2 Qv[1] Qv[5]/(Qv[3] e1 e2 f1 f2 g1), f2/f3, f1/f2, g1/g2};
  fchk["C2: e^{<alpha_j, X'>} = e1/e2, e2/e3, Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1), f2/f3, f1/f2, g1/g2 (j = 1..6), exact", Together[mon - claim] === {0, 0, 0, 0, 0, 0}];
  fctl["C2: the alpha_3 monomial without Q3 is wrong", Together[mon[[3]] - Z^2 Qv[1] Qv[5]/(e1 e2 f1 f2 g1)] =!= 0];
  fchk["C2: e1/e3 = e^{alpha_1 + alpha_2}, f1/f3 = e^{alpha_5 + alpha_4}, and alpha_1 + alpha_2, alpha_4 + alpha_5 are roots: any coincidence e_a = e_b, f_a = f_b, g_1 = g_2 is e^{beta(X')} = 1 for a root beta",
   Together[e1/e3 - mon[[1]] mon[[2]]] === 0 && Together[f1/f3 - mon[[5]] mon[[4]]] === 0 && MemberQ[rts, {1, 1, 0, 0, 0, 0}] && MemberQ[rts, {0, 0, 0, 1, 1, 0}] &&
    AllTrue[{{1, 0, 0, 0, 0, 0}, {0, 1, 0, 0, 0, 0}, {0, 0, 1, 0, 0, 0}, {0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, 1, 0}, {0, 0, 0, 0, 0, 1}}, MemberQ[rts, #] &]];
  fchk["C2: the C wall Z^2 = Q3 pe pf g1 with e1 e2 = Q1 pe, f1 f2 = Q5 pf is e^{alpha_3(X')} = 1",
   Together[(mon[[3]] /. {e2 -> Qv[1] pe/e1, f2 -> Qv[5] pf/f1}) - Z^2/(Qv[3] pe pf g1)] === 0]];
fSummary[];
