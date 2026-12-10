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
(* trop-e.wls -- agent trop, step E (for conventions.md): the sheet correspondences of the local models for PASSAGES through a corner level.
   On the local log-plane ell_p = log lambda (obstacles: A1 at log(1/4) + i pi (2n+1); A2 at log(4/27) + 2 pi i n; C at log((1 -+ r)^2) + 2 pi i n),
   the roots are continued along the horizontal line Im ell_p = centre of gap n from Re ell_p = -25 (bottom) to +25 (top), and matched with the
   asymptotic labels:
     A1: bottom T_L ~ 1 + lambda, T_s ~ -lambda;              top T_{+} ~ 1/2 + e^{ell/2}, T_{-} ~ 1/2 - e^{ell/2}   (gap n: Im ell = 2 pi n)
     A2: bottom T_1 ~ 1 - lambda, T_2 ~ +e^{ell/2}, T_3 ~ -e^{ell/2};  top T^(k) ~ 1/3 + e^{(ell + i pi (2k+1))/3}, k = 0,1,2   (gap n: Im ell = pi (2n+1))
     C : bottom Z_X ~ 1 - lambda (X' near X), Z_s ~ Q (1 + lambda) (X' near s_3 X);  top Z_big ~ -lambda, Z_small ~ -Q/lambda   (gap n: Im ell = pi (2n+1),
         i.e. away from the plateau lambda ~ 1)
   The correspondences are integer data; they are checked for n = -2..2 against the predicted rules. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Print["trop-e.wls   ", DateString[]];
p = 60;
(* continuation of the roots of a polynomial in T along ell(s) = s + i y, s from -25 to 25 *)
contRoots[poly_, T_, y_, s0_, s1_, n_] := Module[{ss = Table[SetPrecision[s0 + (s1 - s0) k/n, p], {k, 0, n}], cur, nxt, lam, out},
   lam[s_] := Exp[s + I y];
   cur = T /. NSolve[(poly /. \[FormalL] -> lam[First[ss]]) == 0, T, WorkingPrecision -> p];
   out = {cur};
   Do[nxt = T /. NSolve[(poly /. \[FormalL] -> lam[ss[[k]]]) == 0, T, WorkingPrecision -> p];
    cur = Table[First[SortBy[nxt, Abs[# - c] &]], {c, cur}];
    If[Length[Union[cur, SameTest -> (Abs[#1 - #2] < 10^-20 &)]] < Length[cur], Print["  WARNING: root collision in continuation"]];
    AppendTo[out, cur], {k, 2, Length[ss]}];
   {First[out], Last[out]}];
match[vals_, labs_] := Table[First[Ordering[Abs[vals[[i]]/# - 1] & /@ labs, 1]], {i, Length[vals]}];

section["E1  A1: T^2 - T - lambda = 0"];
a1 = Table[Module[{y = 2 Pi n, be, bot, top, lb, lt},
    {bot, top} = contRoots[T^2 - T - \[FormalL], T, y, -25, 25, 4000];
    lb = Exp[-25 + I y]; lt = Exp[25 + I y];
    be = match[bot, {1 + lb, -lb}];                          (* 1 = T_L, 2 = T_s *)
    n -> Transpose[{be, match[top, {1/2 + Exp[(25 + I y)/2], 1/2 - Exp[(25 + I y)/2]}]}]], {n, -2, 2}];
Do[Print["  gap ", r[[1]], " (Im ell = 2 pi ", r[[1]], "): {bottom label (1 = T_L, 2 = T_s), top label (1 = +, 2 = -)}: ", r[[2]]], {r, a1}];
chk["A1: in gap n, T_L -> T_{(-1)^n}: T_L -> 1/2 + (-1)^n e^{ell/2}, T_s -> 1/2 - (-1)^n e^{ell/2}",
  AllTrue[a1, Sort[#[[2]]] == Sort[If[EvenQ[#[[1]]], {{1, 1}, {2, 2}}, {{1, 2}, {2, 1}}]] &]];

section["E2  A2: T^3 - T^2 + lambda = 0"];
a2 = Table[Module[{y = Pi (2 n + 1), bot, top, lb, be, te},
    {bot, top} = contRoots[T^3 - T^2 + \[FormalL], T, y, -25, 25, 6000];
    lb = Exp[-25 + I y];
    be = match[bot, {1 - lb, Exp[(-25 + I y)/2], -Exp[(-25 + I y)/2]}];
    te = match[top, Table[1/3 + Exp[(25 + I y + I Pi (2 k + 1))/3], {k, 0, 2}]] - 1;
    n -> Sort[Transpose[{be, te}]]], {n, -2, 2}];
Do[Print["  gap ", r[[1]], " (Im ell = pi (2 ", r[[1]], " + 1)): {bottom label (1: T_1, 2: +e^{ell/2}, 3: -e^{ell/2}), top k}: ", r[[2]]], {r, a2}];
(* predicted rule from gap 0: the gap-n line is the SAME lambda-path (lambda = e^ell is 2 pi i periodic), only the ell-defined labels change:
   bottom e^{(ell + 2 pi i n)/2} = (-1)^n e^{ell/2} (labels 2 <-> 3 swap for odd n); top e^{(ell + 2 pi i n + i pi (2k'+1))/3} = e^{(ell + i pi (2(k'+n)+1))/3},
   so the root with gap-0 top label k carries the gap-n label k' = k - n (mod 3) *)
gap0 = Association[Rule @@@ Last[SelectFirst[a2, #[[1]] == 0 &]]];
pred[n_] := Sort[Table[{If[OddQ[n] && b > 1, 5 - b, b], Mod[gap0[b] - n, 3]}, {b, 3}]];
chk["A2: the gap-n correspondence is the gap-0 one translated (bottom 2 <-> 3 for odd n, top k -> k - n mod 3, the same lambda-path relabelled)", AllTrue[a2, #[[2]] == pred[#[[1]]] &]];
ctrl["A2: the untranslated gap-0 rule fails in gap 1", Last[SelectFirst[a2, #[[1]] == 1 &]] =!= Sort[Normal[gap0] /. Rule -> List]];

section["E3  C: lambda = (1 - Z)(1 - Q/Z), Q = e^{-x_3} at t = 20 along d (away from the plateau)"];
Module[{x = xOf[20, p], Q, r, cz = <||>},
  Q = Exp[-x[[3]]]; r = Exp[-x[[3]]/2];
  Do[Module[{y = Pi (2 n + 1), bot, top, lb, lt, be, te},
     {bot, top} = contRoots[T^2 - (1 + Q - \[FormalL]) T + Q, T, y, -25, 25, 4000];
     lb = Exp[-25 + I y]; lt = Exp[25 + I y];
     be = match[bot, {1 - lb, Q (1 + lb)}]; te = match[top, {-lt, -Q/lt}];
     cz[n] = Sort[Transpose[{be, te}]]], {n, -2, 2}];
  Print["  gaps n = -2..2 (Im ell = pi (2n+1)): {bottom (1: Z ~ 1 (X' near X), 2: Z ~ Q (near s_3 X)), top (1: big Z, 2: small Z)}: ", Values[cz]];
  chk["C: away from the plateau (Im ell = pi (2n+1)) the sheet near X goes to big Z and the sheet near s_3 X to small Z, in every gap", AllTrue[Values[cz], # == {{1, 1}, {2, 2}} &]]];
summaryExit[];
