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
(* g5-a.wls -- agent global5 (item 5 = G3), 29 Sep 2026: EXACT and combinatorial checks for the global lemma.
   1. The canonical paths of the seven strings (g5-lib pathOf, both split sets): rows reproduced, events at equal or adjacent levels, the final piece
      is an upward passage at 46, counts of pieces / crossings, the lift range; the REST coefficients (other arms and base) are invariant under
      every corner event (the rest is single-valued near the corner's obstacles: the basis of the Cauchy moves in the proof).
   2. Tube slopes: tropical velocity vectors of the canonical chart per annulus (global-lib R0); the top-annulus slope equals the tail
      coefficient gamma_3/6 = A0; at every passage the slope jump equals the corner part's end-slope difference (A1: |<g,beta>|/2; A2: |c_i|/2).
   3. The rate function rho(L) (exact rationals): minimum, the strip half-width a* = min rho(L)/(46 - L), the column rates by charging.
   4. M on the closed disc |h - h1| <= 1/100: no zero of any of the 49 coefficient functions (argument principle + grid), the cancellation
      factors sum|piece|/|M_bc| of the isolated-point columns.
   5. The explicit model inequalities (A1, A2 top/bottom, C top) at random complex lambda; controls with constants below the leading term.
   6. Validity of agent local's chart bounds (local L1, L2 majorants) on the EXTENDED level ranges used by the global bookkeeping, t = 8.
   No tolerance below was changed after a run. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/global5/g5-lib.wl"];
Print["g5-a.wls  ", DateString[], "  ", $Version];
out = <||>;

section["0. inputs"];
chk["labels in the order 1, 1', 1'', 3, 2, 2', 2''", labels === {"1", "1'", "1''", "3", "2", "2'", "2''"}];
chk["levels <kv_p, d> = 38, 39, 40, 41, 42, 46", Table[kvOf[L] . dd, {L, levList}] === levList];
Print["  phases phi_p = Im <kv_p, xi> / pi: ", Table[cName[L] -> phiOf[L]/Pi, {L, levList}]];
chk["phases: C -11/3, E12 -23/6, E45 -23/6, p1 -4, p6 -23/6, p5 -4 (conventions.md section 1)",
  Table[phiOf[L]/Pi, {L, levList}] === {-11/3, -23/6, -23/6, -4, -23/6, -4}];
chk["Mthimble = rowFromC(Ctarget) for all seven rows", Simplify[ML - Table[rowFromC[tg["Ctarget"][[b]]], {b, 7}]] === Table[0, {7}, {7}]];

section["1. canonical paths"];
paths = Association[Table[{s, l} -> pathOf[l, If[s === "opt", splitsOpt, splitsHalf]], {s, {"opt", "half"}}, {l, labels}]];
okParse = AllTrue[Values[paths], AssociationQ];
chk["every string parsed into a canonical path (consecutive events at equal or adjacent levels) for both split sets", okParse];
If[! okParse, Print[Select[Values[paths], ! AssociationQ[#] &]]; summaryExit[]];
chk["the rows from the path events equal Ctarget (both split sets)", AllTrue[Keys[paths], Expand[paths[#]["row"] - tg["Ctarget"][[First[Flatten[Position[labels, #[[2]]]]]]]] === Table[0, {7}] &]];
Do[Module[{p = paths[{"opt", l}], lv, ev = paths[{"opt", l}]["log"], yr},
   lv = evLevel /@ ev;
   yr = Table[(evY[e, l] - phiOf[38])/Pi, {e, ev}];
   Print["  T[", l, "]: ", Length[ev], " events (levels ", lv, "); runs ", Length[p["runs"]], ", verticals ", Length[p["verts"]], ", split crossings ",
    Length[p["cross"]], ", C pieces ", Length[p["cpieces"]], ";  heights (Im ell - phi_C)/pi in [", N[Min[yr], 4], ", ", N[Max[yr], 4], "]"]], {l, labels}];
chk["every string ends with an upward passage at level 46 (the final piece runs to +infinity in B_p5)",
  AllTrue[labels, Module[{ev = Last[paths[{"opt", #}]["log"]]}, evLevel[ev] == 46 && evDir[ev] == 1] &]];
(* rest invariance *)
restVec[L_, g_] := Table[If[A === armOf[L], Nothing, A -> If[A === "base", g[[3]], If[A === "6", pr[g, al[6]],
       {pr[g, #[[1]]], pr[g, #[[2]]]} &[If[A === "12", {al[1], al[2]}, {al[5], al[4]}]]]]], {A, {"base", "12", "45", "6"}}];
restOK = And @@ Flatten[Table[Module[{ev = paths[{"opt", l}]["log"]},
      Table[Module[{L = evLevel[e]},
        If[e[[1]] === "start", True,
         If[L == 38,
          (* hairpin: the rest gamma - (<gamma,alpha_3>/2) alpha_3 is s_3-invariant *)
          Module[{g1 = e[[5]], g2 = e[[7]]}, Expand[(g1 - pr[g1, al[3]]/2 al[3]) - (g2 - pr[g2, al[3]]/2 al[3])] === Table[0, {6}]],
          restVec[L, e[[5]]] === restVec[L, e[[7]]]]]], {e, ev}]], {l, labels}]];
chk["the rest coefficients (other arms: <gamma, alpha_i>; base: the alpha_3-coefficient) are unchanged by every passage, and the hairpin rest gamma - (<gamma,alpha_3>/2) alpha_3 by every hairpin", restOK];
(* heights: every vertical move stays within one lift range; the largest |Y2 - Y1| *)
Print["  largest vertical move |Delta Im ell|/pi over all strings: ", Max[Flatten[Table[Abs[(#["Y2"] - #["Y1"])/Pi] & /@ paths[{"opt", l}]["verts"], {l, labels}]]]];

section["2. tube slopes from the canonical chart (global-lib R0)"];
(* asymptotic d log / d ell of the canonical eigenvalues in the annulus above level L (L in 38..46; the annulus below 39 is 'above 38') *)
vAbove[L_] := Module[{e, f, gg, zz},
   e = Which[L < 39, {0, 0, 1}, L < 41, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
   f = Which[L < 40, {0, 0, 1}, L < 46, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
   gg = If[L < 42, {0, 1}, {1/2, 1/2}];
   {e[[1]], e[[1]] + e[[2]], 1, f[[1]] + f[[2]], f[[1]], gg[[1]]}];            (* d log z_j/d ell, z = (e1, e1 e2/Q1, Z, f1 f2/Q5, f1, g1) *)
slope[g_, L_] := g . Cart . vAbove[L];
chk["the velocity above 46 is omega_3^vee/6 = (2,4,6,4,2,3)/6", vAbove[46] === {2, 4, 6, 4, 2, 3}/6];
A0 = <|"1" -> 1/6, "1'" -> 1/6, "1''" -> 1/6, "3" -> 1/2, "2" -> 1/3, "2'" -> 1/3, "2''" -> 1/3|>;
chk["top-annulus slope of the final root = gamma_3/6 = production A0 for all seven strings",
  AllTrue[labels, slope[paths[{"opt", #}]["gEnd"], 46] == paths[{"opt", #}]["gEnd"][[3]]/6 == A0[#] &]];
jumpOK = And @@ Flatten[Table[Module[{ev = paths[{"opt", l}]["log"]},
      Table[Module[{L = evLevel[e], gi, go, below, above, jump, allowed},
        If[e[[1]] =!= "start" && L != 38,
         gi = e[[5]]; go = e[[7]];
         below = levList[[posL[L] - 1]];
         jump = If[e[[4]] === "up", slope[go, L] - slope[gi, below], slope[gi, L] - slope[go, below]];
         allowed = If[cornerType[L] === "A1", {Abs[pr[If[e[[4]] === "up", gi, go], beta1[L]]]/2},
            Abs[#]/2 & /@ cOf[If[e[[4]] === "up", gi, go], pairA2[L]]];
         MemberQ[allowed, Abs[jump]], True]], {e, ev}]], {l, labels}]];
chk["at every arm passage the tube-slope jump |s(above) - s(below)| is the corner part's end-slope difference (A1: |<gamma,beta>|/2, A2: |c_i|/2 for one i)", jumpOK];
crossSlopes = Table[l -> Table[{c["S"], slope[c["g"], c["below"]]}, {c, paths[{"opt", l}]["cross"]}], {l, labels}];
Print["  slopes s_sigma at the split crossings (optimised splits), T[1]: ", crossSlopes[[1, 2]]];
out["crossSlopes"] = crossSlopes;

section["3. the rate function rho(L), the strip, the column rates"];
gridL[spl_] := Union[Join[levList, spl, {119/3, 85/2, 43}, Table[38 + k/240, {k, 0, 8*240 - 1}]]];
Do[Module[{spl = If[s === "opt", splitsOpt, splitsHalf], pts, rh, aStar, argA, rmin, cr},
   pts = Select[gridL[spl], # < 46 &];
   rh = Table[{L, rhoFun[L, spl]}, {L, pts}];
   rmin = Min[rh[[All, 2]]];
   aStar = Min[Table[p[[2]]/(46 - p[[1]]), {p, rh}]];
   argA = Select[rh, #[[2]]/(46 - #[[1]]) == aStar &][[All, 1]];
   cr = Table[cName[L] -> Min[Table[rhoFun[x, spl], {x, Select[Join[pts, Range[46, 60, 1/12]], (L <= # && (L == 46 || # < levList[[posL[L] + 1]])) &]}]], {L, levList}];
   Print["  ", s, " splits ", spl, ":  min rho = ", rmin, " at ", Select[rh, #[[2]] == rmin &][[All, 1]], ";  a* = min rho(L)/(46 - L) = ", aStar, " = ", N[aStar, 5], " at L = ", argA];
   Print["     rho at the splits: ", Table[{S, rhoFun[S, spl]}, {S, spl}], ";  at the levels: ", Table[{L, rhoFun[L, spl]}, {L, levList}]];
   Print["     column rates (min rho over the levels charged to the column: [level, next level)): ", cr];
   out[s] = <|"splits" -> spl, "rhoMin" -> rmin, "aStar" -> aStar, "argA" -> argA, "colRates" -> cr, "rhoTable" -> Select[rh, MemberQ[Join[levList, spl], #[[1]]] &]|>], {s, {"opt", "half"}}];
chk["optimised splits: min rho = 1/4 and a* = 1/22 (binding at 81/2)", out["opt"]["rhoMin"] == 1/4 && out["opt"]["aStar"] == 1/22];
chk["halfway splits: min rho = 1/6 and a* = 1/27 (binding at 83/2)", out["half"]["rhoMin"] == 1/6 && out["half"]["aStar"] == 1/27];
chk["the disc U = {|h - h1| < 1/100} (|Re h| <= 3/100) lies inside both strips (3/100 < 1/27 < 1/22)", 3/100 < 1/27 < 1/22];
(* the single-remainder rate relative to kappa_C at a = -Re h: c(a) = min_L (rho(L) + a (L - 38)); condition c(a) > 8 a <=> a < a* *)
Do[Module[{spl = If[s === "opt", splitsOpt, splitsHalf], ca},
   ca[a_] := Min[Table[rhoFun[L, spl] + a (L - 38), {L, Select[gridL[spl], # < 46 &]}]];
   Print["  ", s, ": single-remainder rate c(a) at a = 1/100, 2/100, 3/100: ", N[{ca[1/100], ca[2/100], ca[3/100]}, 4], " versus 8a = 0.08, 0.16, 0.24"];
   chk[s <> ": c(a) > 8 a at a = 1/100, 2/100, 3/100 (Lemma I, (I3) with the h-dependent rate)", ca[1/100] > 8/100 && ca[2/100] > 16/100 && ca[3/100] > 24/100]], {s, {"opt", "half"}}];

section["4. M on the closed disc |h - h1| <= 1/100"];
h1 = -1/50 - I;
Mfun[b_, c_] := Function[hv, coefM[ML[[b]], c, hv, 30]];
circ = Table[h1 + (1/100) Exp[2 Pi I k/720], {k, 0, 720}];
wind[b_, c_] := Module[{vals = Mfun[b, c] /@ circ}, Round[Total[Table[Arg[vals[[k + 1]]/vals[[k]]], {k, 720}]]/(2 Pi)]];
windAll = Table[wind[b, c], {b, 7}, {c, 7}];
minAbs = Min[Flatten[Table[Abs[Mfun[b, c][h1 + r Exp[I th]]], {b, 7}, {c, 7}, {r, {0, 1/300, 2/300, 1/100}}, {th, Range[0, 2 Pi - Pi/24, Pi/24]}]]];
Print["  winding numbers of the 49 M_bc(h) around |h - h1| = 1/100: ", Union[Flatten[windAll]], ";  min |M_bc| on a polar grid of the disc: ", e2[minAbs]];
chk["no M_bc has a zero or a pole in the closed disc (all 49 winding numbers 0; Gamma factors analytic there)", Union[Flatten[windAll]] === {0}];
(* cancellation factors: pieces of the isolated-point columns *)
cancel = Table[Module[{p = paths[{"opt", l}], col},
    Table[Module[{vals = Select[p["runs"], #["kind"] === "passage" && colOfLev[#["reg"]] == c &][[All, "value"]], st, all},
      st = Select[p["runs"], StringStartsQ[#["kind"], "start"] && #["reg"] != 38 && colOfLev[#["reg"]] == c &];
      all = Join[vals, If[st === {}, {}, {tg["Ctarget"][[First[Flatten[Position[labels, l]]], c]] - Total[vals]}]];
      Max[Table[Total[Abs[all /. q -> Exp[I Pi hv]]]/Abs[Total[all] /. q -> Exp[I Pi hv]], {hv, Join[{h1}, circ[[1 ;; -1 ;; 60]]]}]]], {c, 5}]], {l, labels}];
Print["  cancellation factors max_U sum|piece|/|sum| for the columns E1^E2, p1, E4^E5, p5, p6: ", Table[labels[[b]] -> N[cancel[[b]], 3], {b, 7}]];
chk["every isolated-point column is a sum of pieces whose total is not cancelled on U (factor <= 10)", Max[cancel] <= 10];
out["cancel"] = cancel; out["windings"] = windAll;

section["5. the explicit model inequalities (random complex lambda)"];
SeedRandom[20260929];
rnd[n_] := RandomReal[{0, 2 Pi}, n, WorkingPrecision -> 30];
(* A1 *)
a1pts = Flatten[Table[y Exp[I th], {y, {10^-6, 10^-3, 1/100, 1/20, 1/10, 2/10}}, {th, rnd[24]}]];
a1top = Flatten[Table[y Exp[I th], {y, {3/10, 1/2, 1, 10, 10^3, 10^6}}, {th, rnd[24]}]];
ratA1b = Max[Table[Abs[(1 + 4 l)^(-1/2) - 1]/devA1bot[Abs[l]], {l, a1pts}]];
ratA1t = Max[Table[Abs[(1 + 4 l)^(-1/2)]/devA1top[Abs[l]], {l, a1top}]];
Print["  A1: max ratio actual/bound bottom ", N[ratA1b, 4], ", top ", N[ratA1t, 4]];
chk["A1 bottom |(1+4 lambda)^(-1/2) - 1| <= 2|lambda|/(1 - 4|lambda|) and top |1+4 lambda|^(-1/2) <= (4|lambda| - 1)^(-1/2)", ratA1b <= 1 && ratA1t <= 1];
ctrl["A1 bottom with the constant 1 instead of 2 is violated (the leading term is 2 lambda)", Max[Table[Abs[(1 + 4 l)^(-1/2) - 1]/(Abs[l]/(1 - 4 Abs[l])), {l, a1pts}]] > 1];
(* A2 *)
a2roots[l_] := T /. NSolve[T^3 - T^2 + l == 0, T, WorkingPrecision -> 30];
wA2[T_] := (T - 1)/(3 T - 2);
a2bot = Flatten[Table[y Exp[I th], {y, {10^-8, 10^-5, 10^-3, 1/100, 1/30, 1/16}}, {th, rnd[16]}]];
a2top = Flatten[Table[y Exp[I th], {y, {11/10, 2, 10, 10^3, 10^6}}, {th, rnd[16]}]];
ratA2b = Max[Table[Module[{rs = a2roots[l], r1, rest}, r1 = First[MinimalBy[rs, Abs[# - 1] &]]; rest = DeleteCases[rs, r1, 1, 1];
      Max[Abs[wA2[r1]]/(17/10 Abs[l]), Max[Abs[wA2[#] - 1/2] & /@ rest]/(57/100 Sqrt[Abs[l]])]], {l, a2bot}]];
ratA2t = Max[Table[Max[Abs[wA2[#] - 1/3] & /@ a2roots[l]]/devA2top[Abs[l]], {l, a2top}]];
Print["  A2: max ratio actual/bound bottom ", N[ratA2b, 4], ", top ", N[ratA2t, 4]];
chk["A2 bottom (|w_1| <= 1.7|lambda|, |w_{2,3} - 1/2| <= 0.57|lambda|^(1/2), |lambda| <= 1/16) and top (|w_i - 1/3| <= 1/(9(|lambda|^(1/3) - 1)))", ratA2b <= 1 && ratA2t <= 1];
ctrl["A2 bottom with 0.2 |lambda|^(1/2) instead of 0.57 is violated (the leading term is |lambda|^(1/2)/4)",
  Max[Table[Module[{rs = a2roots[l], r1}, r1 = First[MinimalBy[rs, Abs[# - 1] &]]; Max[Abs[wA2[#] - 1/2] & /@ DeleteCases[rs, r1, 1, 1]]/(1/5 Sqrt[Abs[l]])], {l, a2bot}]] > 1];
(* C: w = <alpha_3, dX'>/dlog lambda = 2 lambda Z/(Q - Z^2) on the upper root, |Q| = e^{-8}, e^{-20} *)
cRatio = Max[Flatten[Table[Module[{Qv = Exp[-tq] Exp[-I Pi/4], Zs, Z},
      Zs = Z /. NSolve[Z^2 - (1 + Qv - l) Z + Qv == 0, Z, WorkingPrecision -> 30]; Z = First[MaximalBy[Zs, Abs]];
      Abs[2 l Z/(Qv - Z^2) - 2]/devCtop[Abs[l]]], {tq, {8, 20}}, {l, Flatten[Table[y Exp[I th], {y, {4, 10, 100, 10^4, 10^8}}, {th, rnd[16]}]]}]]];
Print["  C: max ratio actual/bound ", N[cRatio, 4]];
chk["C top: |<alpha_3,dX'>/dell - 2| <= 2.68/|lambda_C| for |lambda_C| >= 4 (upper root, t >= 8)", cRatio <= 1];
ctrl["C top with 1.5/|lambda| instead of 2.68 is violated (leading term 2/|lambda|)", cRatio*268/150 > 1];

section["6. agent local's chart bounds on the extended level ranges (t = 8)"];
lb = Global`pkgGet[scr <> "/route2/lr5/local/data/loc-bounds.m"];
eJ = lb["emaj"]; nuHi = lb["nuHi"]; phi[x_] := x/(1 - x);
eH = eJ /. YY -> 2 ep /. dl -> ep^2; {e1H, e2H, e5H, e4H, e6H} = eH;
qOf[lamC_] := nuHi/lamC; tauOf[aa_, bb_] := (aa + bb) (10/9)^2;
(* local's w1 uses |sigma_1 - 1 - Q1| + M_1; the stored majorants are |sigma_j - 1| ("S", which includes the Q1 resp. Q5 term: conservative)
   and M_j ("Mmaj"), in the order A1, A2, B1, B2, G1 *)
SH = lb["S"] /. dl -> ep^2; MHl = lb["Mmaj"] /. YY -> 2 ep /. dl -> ep^2;
S1p = SH[[1]] + MHl[[1]]; S5p = SH[[3]] + MHl[[3]];
auxE12[y_] := Module[{q = qOf[y/ep^2], a, boa}, a = ep^2 (1 + e2H)/(1 - e1H)^2; boa = ep^4 (y/ep^2) (1 + q)/((1 - e1H) (1 - e2H)); {q, tauOf[a, a boa], boa}];
auxE45[y_] := Module[{q = qOf[y/ep^4], a, boa}, a = ep^6 (1 + e4H)/(1 - e5H)^2; boa = ep^10 (y/ep^4) (1 + q)/((1 - e5H) (1 - e4H)); {q, tauOf[a, a boa], boa}];
auxA2[p_, y_] := Module[{q, a, c, kc, w1, m},
   If[p === "p1", q = qOf[y/ep^6]; a = ep^2 (1 + e2H)/(1 - e1H)^2, q = qOf[y/ep^16]; a = ep^6 (1 + e4H)/(1 - e5H)^2];
   c = a/(2 - 3 a); kc = c^2 (1 + 2 c);
   w1 = If[p === "p1", ep^2 + 2 S1p + (ep^2 + S1p)^2 + 3 ep^2 e2H, ep^6 + 2 S5p + (ep^6 + S5p)^2 + 3 ep^6 e4H];
   m = Min[1/2, Sqrt[2 y/3] (1 - 1/10)];
   {q + kc (1 + If[p === "p1", e1H, e5H])^3/y, w1, c/(Sqrt[1 - 3 a] m)}];
at8 = {ep -> Exp[-4]};
ranges = <|"E12 (corner, [-1/2, 2/3])" -> {"E12", -1/2, 2/3}, "E45 (corner and other, [-3/2, 5/2])" -> {"E45", -3/2, 5/2},
   "p1 (corner and other, [-4/3, oo))" -> {"p1", -4/3, Infinity}, "p5 (corner and other, [-7/2, oo))" -> {"p5", -7/2, Infinity},
   "p6 (corner and other, [-7/2, oo))" -> {"p6", -7/2, Infinity}|>;
okVal = True;
Do[Module[{p = ranges[k][[1]], lo = ranges[k][[2]], hi = ranges[k][[3]], vals, cond},
   Switch[p,
    "E12" | "E45", Module[{fa = If[p === "E12", auxE12, auxE45], qL, tH, bH},
      qL = N[fa[Exp[lo 8]][[1]] /. at8, 5]; {tH, bH} = N[fa[Exp[hi 8]][[2 ;; 3]] /. at8, 5];
      cond = qL <= 1/8 && tH <= 1/10 && bH <= 1/8;
      Print["  ", k, ": q(lower edge) = ", qL, ", tau(upper) = ", tH, ", |b/a|(upper) = ", bH]],
    "p1" | "p5", Module[{xL, w1, ph},
      {xL, w1, ph} = N[auxA2[p, Exp[lo 8]] /. at8, 5];
      cond = xL <= 1/8 && w1 <= 1/8 && ph <= 1/2;
      Print["  ", k, ": X-argument (lower edge) = ", xL, ", w1 = ", w1, ", Phi argument (lower edge) = ", ph]],
    "p6", Module[{qL = N[qOf[Exp[lo 8]/ep^8] /. at8, 5]}, cond = qL <= 1/8; Print["  ", k, ": q(lower edge) = ", qL]]];
   okVal = okVal && TrueQ[cond]], {k, Keys[ranges]}];
chk["the validity conditions of local L2 (q <= 1/8, tau <= 1/10, |b/a| <= 1/8, w1 <= 1/8, Phi argument <= 1/2) hold on the extended ranges at t = 8 (monotone in t at fixed level offset)", okVal];
thEdge = Table[{p, N[lb["Theta"][p] /. y -> Exp[s 8] /. ep -> Exp[-4], 4]}, {p, {"E12", "E45", "p1", "p6", "p5"}},
   {s, Switch[p, "E12", {-1/2, 2/3}, "E45", {-3/2, 5/2}, "p1", {-4/3, 3}, "p6", {-7/2, 4}, "p5", {-7/2, 4}]}];
Print["  local Theta_p at the extended range edges (t = 8): ", thEdge];
chk["local Theta_p <= 1/4 at all extended range edges, t = 8 (so |e^{-h theta} - 1| <= |h| theta e^{|h| theta} is a small factor)", Max[Cases[thEdge, {_, v_?NumericQ} :> v, 2]] <= 1/4];

Global`pkgPut[out, g5Dir <> "/data/g5-a.m"];
summaryExit[];
