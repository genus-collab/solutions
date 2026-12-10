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
(* stab-a.wls -- agent stab, step A: the inputs and the compiled conditions (no certificate yet).
   A1  asym's leading data P0_b = L_b t + a_b + i pi y_b (from ell1_b + 2 pi i N_b) equal comb's model constants EXACTLY; the strings are
       the tracker's VTDefStrings.
   A2  self-tests of the interval library against 100-digit values (numerical sanity: every enclosure contains the value).
   A3  the conditions: comb's table (comb-a.m: b1, turns, sameArg; signs from comb-c.m) + the level order; my own enumeration of the
       (edge, obstacle) pairs in the Im windows equals comb's; every margin decomposes EXACTLY as M00 + t A + B + Q (symbolic) with an
       admissible weight t^k s^m; comb's leading forms pi (C1 t + C0) are reproduced.
   A4  a first evaluation on the piece [5, 6] and on the tail box [20, infinity) (timing). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/stab/stab-lib.wl"];
Print["stab-a.wls  ", DateString[], "  ", $Version];

section["A1  leading data"];
(* comb's model constants (comb-lib.wl, copied literally): L, a (vectors of log 2, log 3, log 5), b/pi *)
combL = {42, 39, 40, 38, 46, 41, 38};
combA = {{-2, 0, 0}, {-2, 0, 0}, {-2, 0, 0}, {0, 0, 0}, {2, -3, 0}, {2, -3, 0}, {0, 0, 0}};
combY = {19/6, 7/6, 7/6, -11/3, 2, 2, 7/3};
Print["  from asym: L = ", levS /@ Range[7], ",  a = ", avecS /@ Range[7], ",  y = ", yS /@ Range[7], ",  o (s-order of psi) = ", oS /@ Range[7]];
chk["levels L_b of asym (<kv_b, d>) = comb's", (levS /@ Range[7]) === combL];
chk["a_b = log|lambda*_b| (arms), 0 (C) = comb's", (avecS /@ Range[7]) === combA];
chk["y_b = (phase_b + arg lambda*_b)/pi + 2 N_b = comb's b_b/pi", (yS /@ Range[7]) === combY];
chk["asym's log lambda* is the principal log of lambda* at the arm corners (-1/4 -> -log 4 + i pi, 4/27 -> log(4/27))",
  AllTrue[Select[Range[7], ! isC[#] &], Simplify[encS["logLambdaStar"][labS[[#]]] == Log[lamStarS[#]]] &]];
chk["C corners: log lambda* = 2 Log(1 + sigma r) with sigma = +1 (label 1, C+), -1 (label 3, C-)",
  encS["logLambdaStar"]["1"] === 2 Log[1 + rr] && encS["logLambdaStar"]["3"] === 2 Log[1 - rr] && sigC[4] == 1 && sigC[7] == -1];
chk["the s-orders of c_b (Q_k = s^{2 dd_k}, r = s): p6 8, E1^E2 2, E4^E5 4, C 3, p5 6, p1 2",
  (cOrd /@ Range[7]) === {8, 2, 4, 3, 6, 2, 3}];
chk["E polynomials: orders >= 4 for all labels (t0 = 5 and 8) and all coefficients rational >= 0",
  AllTrue[Flatten[Table[{Eord[t0, j] >= 4, AllTrue[Values[Epoly[t0, j]], Element[#, Rationals] && # >= 0 &]}, {t0, {5, 8}}, {j, 7}]], TrueQ]];
Print["  E orders (t0 = 5): ", Table[labS[[j]] -> Eord[5, j], {j, 7}]];
chk["the strings are the tracker's VTDefStrings (7 strings, labels in order)", Length[stringsS] == 7 && stringsS[[All, "label"]] === labS];

section["A2  library self-tests (numerical sanity: containment of 100-digit values)"];
inQ[{a_, b_}, x_] := a <= x <= b;
cInQ[{re_, im_}, z_] := inQ[re, Re[z]] && inQ[im, Im[z]];
chk["pi, log 2, log 3, log 5 enclosed, widths < 2^-240",
  inQ[ivPi, N[Pi, 120]] && inQ[ivLog2, N[Log[2], 120]] && inQ[ivLog3, N[Log[3], 120]] && inQ[ivLog5, N[Log[5], 120]] &&
   Max[ivPi[[2]] - ivPi[[1]], ivLog2[[2]] - ivLog2[[1]], ivLog3[[2]] - ivLog3[[1]], ivLog5[[2]] - ivLog5[[1]]] < 2^-240];
chk["e^{i pi q} enclosed for q in {0, 1/12, 1/8, 1/6, 1/4, 7/24, 1/3, 5/12, 1/2, 7/12, 3/4, 1, 23/12, -1/8}",
  AllTrue[{0, 1/12, 1/8, 1/6, 1/4, 7/24, 1/3, 5/12, 1/2, 7/12, 3/4, 1, 23/12, -1/8}, cInQ[cExpIPi[#], N[Exp[I Pi #], 120]] &]];
chk["e^{-x} enclosed for x in {0, 1/7, 5/2, 3, 10, 81/4, 40, 80}",
  AllTrue[{0, 1/7, 5/2, 3, 10, 81/4, 40, 80}, inQ[expNegBr[#], N[Exp[-#], 150]] &]];
chk["sqrtDn/sqrtUp bracket sqrt(q) for q in {2, 1/3, 10^-30, 7/5}", AllTrue[{2, 1/3, 10^-30, 7/5}, sqrtDn[#] <= N[Sqrt[#], 120] <= sqrtUp[#] &]];
chk["g(z) = Log(1+z)/z enclosed at z = 1/20 + 3i/100, -2/25 + i/30, 10^-9 i",
  AllTrue[{1/20 + 3 I/100, -2/25 + I/30, 10^-9 I}, cInQ[gFun[cP[#]], N[Log[1 + #]/#, 120]] &]];
(* H_j at a point s = e^{-t/2}: psi_j/s^o_j with psi_j = ell1_j + 2 pi i N_j - P0_j *)
Do[Module[{sI = {expNegLo[t/2], expNegUp[t/2]}, okAll},
   okAll = AllTrue[Range[7], Function[j, Module[{psi = ell1Num[j, t, 120] + 2 Pi I encS["liftN"][labS[[j]]] - (levS[j] t + avecS[j] . Log[{2, 3, 5}] + I Pi yS[j])},
       cInQ[Hfun[j, sI], psi/N[Exp[-t/2], 120]^oS[j]]]]];
   chk["t = " <> ToString[t] <> ": the interval H_j(s) contains psi_j/s^o_j for all seven labels (psi_j = ell1_j + 2 pi i N_j - P0_j)", okAll]], {t, {5, 10, 20}}];
Print["  widths of H_j at t = 5 (point s): ", Table[labS[[j]] -> sci[Module[{h = Hfun[j, {expNegLo[5/2], expNegUp[5/2]}]}, Max[h[[1, 2]] - h[[1, 1]], h[[2, 2]] - h[[2, 1]]]]], {j, 7}]];
Print["  H_j(0) (leading coefficients): ", Table[labS[[j]] -> N[Hfun[j, {0, 0}][[All, 1]], 8], {j, 7}]];

section["A3  the conditions"];
ca = Global`pkgGet[combDirS <> "/data/comb-a.m"]; cc = Global`pkgGet[combDirS <> "/data/comb-c.m"];
mine = enumB1[];
theirs = Map[{#["string"], #["edge"], #["A"], #["B"], #["O"]} &, ca["b1"]];
Print["  (edge, obstacle) pairs: mine ", Length[mine], ", comb's ", Length[theirs]];
chk["my enumeration of the (edge, obstacle) pairs in the Im windows equals comb's table exactly (as sets, no duplicates)",
  Sort[mine] === Sort[theirs] && DuplicateFreeQ[mine]];
chk["comb's table: 676 (B1) + 29 non-hairpin turns + 21 pairs; comb-c signs present for all rows",
  Length[ca["b1"]] == 676 && Count[ca["turns"], _?(KeyExistsQ[#, "T1"] &)] == 29 && Length[ca["sameArg"]] == 21 && Length[cc["rows"]] == 726 &&
   FreeQ[cc["rows"][[All, "sgn"]], 0 | None | Missing]];
tb = AbsoluteTime[];
conds = buildConditions[ca, cc["rows"]];
Print["  built ", Length[conds], " conditions (", Round[AbsoluteTime[] - tb, 0.1], " s): ", Tally[{#["kind"], #["class"]} & /@ conds]];
allAlts = Flatten[conds[[All, "alts"]]];
chk["every margin (" <> ToString[Length[allAlts]] <> " alternatives) decomposes EXACTLY as M00 + t A + B + Q with an admissible weight t^k s^m",
  AllTrue[allAlts, #["nm"]["ok"] &]];
If[! AllTrue[allAlts, #["nm"]["ok"] &], Print["  not ok: ", Take[Select[allAlts, ! #["nm"]["ok"] &][[All, "nm", "why"]], UpTo[5]]]];
(* comb's leading forms reproduced: c = pi (C1 t + C0vec . logs) for every (B1) pair, T = pi (T1 t + T0vec . logs) for every turn *)
Module[{okC, okT, byKey = Association[Map[{#["string"], #["edge"], #["O"]} -> # &, ca["b1"]]]},
  okC = AllTrue[Select[conds, #["kind"] === "B1" &], Function[c, Module[{r = byKey[{c["string"], c["edge"], c["O"]}], nm},
      nm = SelectFirst[c["alts"], #["name"] === "c" &]["nm"];
      Expand[PadRight[nm["M00"], 2] - {pp r["C0vec"] . {lg2, lg3, lg5}, pp r["C1"]}] === {0, 0}]]];
  chk["the leading c = pi (C1 t + C0) of all 676 (edge, obstacle) pairs equals comb-a's C1, C0 exactly", okC];
  okT = AllTrue[Select[conds, #["kind"] === "B2" &], Function[c, Module[{r = SelectFirst[ca["turns"], Function[x, x["string"] === c["string"] && x["bend"] == c["bend"]]]},
      Expand[PadRight[c["alts"][[1, "nm", "M00"]], 2] - {pp r["T0vec"] . {lg2, lg3, lg5}, pp r["T1"]}] === {0, 0}]]];
  chk["the leading turns T = pi (T1 t + T0) of all 29 non-hairpin bends equal comb-a's exactly", okT]];
Print["  weights (kind, class, alternative, k, m): ", Sort[Tally[Flatten[Table[{c["kind"], c["class"], a["name"], a["nm"]["k"], a["nm"]["m"]}, {c, conds}, {a, c["alts"]}], 1]]]];
chk["the degenerate classes have M00 = 0 and weights: plateau t s, all orders t s^2, exp-small same argument s^m (m = order of the pair), C pair level s",
  AllTrue[Select[conds, #["class"] === "plateau" &], #["alts"][[1, "nm", "k"]] == 1 && #["alts"][[1, "nm", "m"]] == 1 &] &&
   AllTrue[Select[conds, #["class"] === "all orders" &], #["alts"][[1, "nm", "k"]] == 1 && #["alts"][[1, "nm", "m"]] == 2 &] &&
   AllTrue[Select[conds, #["class"] === "exp-small" &], #["alts"][[1, "nm", "k"]] == 0 && #["alts"][[1, "nm", "m"]] == Min[oS /@ #["pair"]] &] &&
   AllTrue[Select[conds, #["class"] === "C pair" &], #["alts"][[1, "nm", "k"]] == 0 && #["alts"][[1, "nm", "m"]] == 1 &]];

section["A4  first evaluation: the piece [5, 6] and the tail [20, infinity)"];
tb = AbsoluteTime[]; bx56 = boxPiece[5, 6]; bxT = boxTail[20];
Print["  boxes built in ", Round[AbsoluteTime[] - tb, 0.01], " s;  tail box: u <= ", N[bxT["u"][[2]]], ", s <= ", sci[bxT["s"][[2]]], ", v <= ", sci[bxT["v"][[2]]]];
tb = AbsoluteTime[];
r56 = Table[certOnBox[c, bx56], {c, conds}];
Print["  [5, 6]: ", Count[r56, _?(#["ok"] &)], " of ", Length[conds], " certified on the single piece (", Round[AbsoluteTime[] - tb, 0.1], " s);  not: ",
  Tally[Pick[{#["kind"], #["class"]} & /@ conds, ! #["ok"] & /@ r56]]];
tb = AbsoluteTime[];
rT = Table[certOnBox[c, bxT], {c, conds}];
Print["  tail [20, oo): ", Count[rT, _?(#["ok"] &)], " of ", Length[conds], " certified (", Round[AbsoluteTime[] - tb, 0.1], " s);  not: ",
  Tally[Pick[{#["kind"], #["class"]} & /@ conds, ! #["ok"] & /@ rT]]];
Print["  smallest tail lower bounds by class: ", Table[kc -> sci[Min[Pick[rT[[All, "lb"]], ({#["kind"], #["class"]} & /@ conds), kc]]], {kc, Union[{#["kind"], #["class"]} & /@ conds]}]];
summaryExit[];
