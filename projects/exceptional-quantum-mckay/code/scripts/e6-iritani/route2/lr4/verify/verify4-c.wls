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
(* verify4-c.wls -- agent verify4: a RIGOROUS POINTWISE check of agent asym's enclosure lemma, independent of the Levi reduction and of
   asym's wall maps: at t in {5, 11/2, 6, 7, 8} (t0 = 5 polynomials) and t in {8, 10} (t0 = 8 polynomials), for every label b,
     (i)  a Krawczyk test in the log coordinate l = log Lambda for f(l) = D(e^l) = sum_m a_m(t) e^{m l} proves a UNIQUE zero of f in a small
          square X_b around the numerical root (X_b = centre + [-rho, rho] (1 + i), rho = min(E_b/1000, (1 - q) E_b/10), q = the NUMERICAL |theta_b|/E_b (run 2 used rho = E_b/1000, too coarse where q > 0.998: logs/verify4-c-run2-rho-too-coarse.log);
     (ii) X_b is contained in W_b = ell1_b(t) + 2 pi i N_b + closed disc(E_b(t))  (so W_b contains a root of D(.; t)).
   Coefficients: the tracker's certified balls (e6-coef.m: a_m(t) = B_{m,0} + sum_M (B_{m,M} e^{Mt} + conj B_{m,M} e^{-Mt}), each B a ball
   {exact dyadic centre, radius}).  Arithmetic: exact rationals with OUTWARD rounding to 320 significant bits (relative), complex = rectangles;
   exp by halving + series + squaring; cos/sin by 2 pi reduction (pi from verify4-lib) + series with remainders.
   What this does NOT show: the lemma for all t (that is asym's proof); it tests it rigorously at these points, where the ratios |theta|/E
   are largest (label 2 at t = 5: 0.986). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/verify/verify4-lib.wl"];
Print["verify4-c.wls  ", DateString[], "  ", $Version];
cd = Global`pkgGet[v4Scr <> "/route2/vtrack/build/data/e6-coef.m"];

(* ---------- relative outward rounding ---------- *)
$RB = 320;
scaleOf[a_] := 2^(Floor[Log2[Abs[N[a, 30]]]] - $RB);
dnR[a_] := If[a == 0, 0, Module[{sc = scaleOf[a]}, Floor[a/sc] sc]];
upR[a_] := If[a == 0, 0, Module[{sc = scaleOf[a]}, Ceiling[a/sc] sc]];
rR[x_Interval] := Interval[{dnR[Min[x]], upR[Max[x]]}];
cRR[{a_, b_}] := {rR[a], rR[b]};
cT[{a_, b_}, {c_, d_}] := cRR[{a c - b d, a d + b c}];
cP[x_, y_] := cRR[cPlus[x, y]];
cWid[{a_, b_}, r_] := {a + Interval[{-r, r}], b + Interval[{-r, r}]};
cInv[{a_, b_}] := Module[{den = rR[a^2 + b^2]}, If[Min[den] <= 0, Print["cInv: 0"]; Abort[]]; cRR[{a/den, -b/den}]];
(* e^x, x real rational: y = x/2^k with |y| <= 1/2, series with remainder 2 |y|^(J+1)/(J+1)!, then k squarings *)
expR[x_] := expR[x] = Module[{k = Max[0, Ceiling[Log2[Abs[N[x]] + 1]] + 1], y, J = 110, S, e},
    If[x == 0, Return[Interval[{1, 1}], Module]]; y = x/2^k; S = 1 + Sum[y^j/j!, {j, 1, J}]; e = 2 Abs[y]^(J + 1)/(J + 1)!;
    Nest[rR[#^2] &, rR[Interval[{S - e, S + e}]], k]];
(* cos, sin of a real rational theta: theta - 2 pi k (k = nearest integer, numerically chosen), then Taylor with remainder *)
cosSin[theta_] := Module[{k = Round[N[theta/(2 Pi), 40]], th, J = 70, c, s, rem},
   th = rR[theta - 2 k piIv];
   If[Max[Abs[{Min[th], Max[th]}]] > 4, Print["cosSin: reduction failed"]; Abort[]];
   rem = 4^(2 J + 2)/(2 J + 2)!;
   c = rR[1 + Sum[(-1)^j th^(2 j)/(2 j)!, {j, 1, J}] + Interval[{-rem, rem}]];
   s = rR[th + Sum[(-1)^j th^(2 j + 1)/(2 j + 1)!, {j, 1, J}] + Interval[{-rem, rem}]];
   {c, s}];
cExpPoint[z_] := If[z == 0, cR[1], Module[{er = expR[Re[z]], cs = If[Im[z] == 0, {Interval[{1, 1}], Interval[{0, 0}]}, cosSin[Im[z]]]}, cRR[{er cs[[1]], er cs[[2]]}]]];
(* e^w for a small rectangle w (|w| <= 1/4): 1 + w + remainder |w|^2 e^{|w|}/2 <= |w|^2 (2/3) *)
cExpSmall[w_] := Module[{r = cAbsUp[w]}, If[r > 1/4, Abort[]]; cWid[cPlus[cR[1], w], up[r^2 2/3]]];

(* ---------- the coefficients a_m(t) as rectangles (centre sums + radii) ---------- *)
coefRect[t_] := Table[Module[{Km = cd["K"][[m + 1]], Bm = cd["B"][[m + 1]], cen, rad},
    cen = cR[Bm[[1, 1]]]; rad = Bm[[1, 2]];
    Do[Module[{ep = expR[M t], em = expR[-M t], b = Bm[[M + 1, 1]]},
       cen = cP[cen, cP[cRR[{Re[b] ep, Im[b] ep}], cRR[{Re[b] em, -Im[b] em}]]];
       rad = rad + Bm[[M + 1, 2]] (Max[ep] + Max[em])], {M, 1, Km}];
    cRR[cWid[cen, rad]]], {m, 0, 7}];
fAt[a_, l_] := Fold[cP, cR[0], Table[cT[a[[m + 1]], cExpPoint[m l]], {m, 0, 7}]];
fpAt[a_, l_] := Fold[cP, cR[0], Table[cScale[cT[a[[m + 1]], cExpPoint[m l]], m], {m, 1, 7}]];
fpOnX[a_, l_, rho_] := Module[{w = {Interval[{-rho, rho}], Interval[{-rho, rho}]}},
   Fold[cP, cR[0], Table[cScale[cT[cT[a[[m + 1]], cExpPoint[m l]], cExpSmall[cScale[w, m]]], m], {m, 1, 7}]]];
(* ell1_b + 2 pi i N_b at t as a rectangle: L t + a + i pi y + s^o H(s) at the point s = e^{-t/2} *)
ell1Rect[j_, t_] := Module[{S = expNegIv[t/2], H},
   H = Hfun[j, S];
   cRR[{rd[Lv[[j]] t + avec[[j]] . {lg2Iv, lg3Iv, lg5Iv}] + rd[Interval[{Min[S]^oo[[j]], Max[S]^oo[[j]]}] H[[1]]],
      rd[piIv yv[[j]]] + rd[Interval[{Min[S]^oo[[j]], Max[S]^oo[[j]]}] H[[2]]]}]];
Elow[t0E_, j_, t_] := Module[{sl = Min[expNegIv[t/2]]}, Total[KeyValueMap[#2 sl^#1 &, Epoly[t0E, j]]]];
Eup[t0E_, j_, t_] := Module[{sh = Max[expNegIv[t/2]]}, Total[KeyValueMap[#2 sh^#1 &, Epoly[t0E, j]]]];

runAt[t_, t0E_, shift_: 0] := Module[{a = coefRect[t], cnum, rts, lg, out = {}},
   cnum = Table[Module[{Km = cd["K"][[m + 1]], Bm = cd["B"][[m + 1, All, 1]]}, N[Bm[[1]] + Sum[Bm[[M + 1]] Exp[M t] + Conjugate[Bm[[M + 1]]] Exp[-M t], {M, 1, Km}], 2600]], {m, 0, 7}];
   rts = xx /. NSolve[cnum . xx^Range[0, 7] == 0, xx, WorkingPrecision -> 2400];
   lg = N[Log[rts], 400];
   Table[Module[{W = ell1Rect[j, t], wc, i0, lnum, xc, rho, fx, fpx, fpX, inv, K, inside, Xrect, dist, El, ok},
      wc = N[(Min[#] + Max[#])/2 & /@ W, 60]; wc = wc[[1]] + I wc[[2]];
      i0 = First[Ordering[Abs[Re[lg - wc]] + Abs[Im[lg - wc] - 2 Pi Round[Im[lg - wc]/(2 Pi)]], 1]];
      lnum = lg[[i0]] - 2 Pi I Round[Im[lg[[i0]] - wc]/(2 Pi)];                      (* the lift nearest to ell1_b + 2 pi i N_b *)
      xc = Rationalize[Re[lnum], 10^-80] + I Rationalize[Im[lnum], 10^-80];
      El = Elow[t0E, j, t]; Module[{q = N[Abs[lnum - wc]/El, 30]}, rho = Rationalize[N[Min[El/1000, If[q < 1, (1 - q) El/10, El/1000]], 20], 0]]; rho = Floor[rho 2^260]/2^260;
      xc = xc + shift rho;                                                           (* control only: a centre moved off the root *)
      fx = fAt[a, xc]; fpx = fpAt[a, xc]; fpX = fpOnX[a, xc, rho];
      inv = cInv[fpx];
      Xrect = {Interval[{Re[xc] - rho, Re[xc] + rho}], Interval[{Im[xc] - rho, Im[xc] + rho}]};
      (* K = xc - f(xc)/f'(xc) + (1 - f'(X)/f'(xc)) (X - xc) *)
      K = cP[cP[cR[xc], cScale[cT[fx, inv], -1]], cT[cP[cR[1], cScale[cT[fpX, inv], -1]], {Interval[{-rho, rho}], Interval[{-rho, rho}]}]];
      inside = Min[K[[1]]] > Min[Xrect[[1]]] && Max[K[[1]]] < Max[Xrect[[1]]] && Min[K[[2]]] > Min[Xrect[[2]]] && Max[K[[2]]] < Max[Xrect[[2]]];
      dist = cAbsUp[cPlus[Xrect, cScale[W, -1]]];                                     (* >= |l - c| for all l in X_b, c in the ell1 rectangle *)
      ok = inside && dist <= El;
      <|"label" -> labs[[j]], "krawczyk" -> inside, "inW" -> (dist <= El), "ratio" -> N[dist/El, 8], "Kwidth" -> N[Max[Max[K[[1]]] - Min[K[[1]]], Max[K[[2]]] - Min[K[[2]]]]/(2 rho), 3],
        "thetaNum" -> N[Abs[lnum - wc]/El, 8]|>], {j, 7}]];

section["D1  Krawczyk + containment at t = 5, 11/2, 6, 7, 8 (t0 = 5 polynomials) and t = 8, 10, 12, 15, 20 (t0 = 8 polynomials)"];
allRes = {};
Do[Module[{r = runAt[tp[[1]], tp[[2]]]},
   Print["  t = ", tp[[1]], " (t0 = ", tp[[2]], "): ", Map[{#["label"], If[#["krawczyk"], "K ok", "K FAIL"], If[#["inW"], "in W", "NOT in W"], "sup|l - c|/E = " <> ToString[#["ratio"]], "K/X = " <> ToString[#["Kwidth"]]} &, r]];
   AppendTo[allRes, {tp, r}]], {tp, {{5, 5}, {11/2, 5}, {6, 5}, {7, 5}, {8, 5}, {8, 8}, {10, 8}, {12, 8}, {15, 8}, {20, 8}}}];
chk["at every tested t and for every label the Krawczyk operator maps X_b strictly into itself (a unique root of D(.; t) in X_b; certified)",
  AllTrue[Flatten[allRes[[All, 2]]], #["krawczyk"] &]];
chk["at every tested t and for every label X_b lies in W_b = ell1_b + 2 pi i N_b + disc(E_b(t)) (certified): each enclosure disc contains a root",
  AllTrue[Flatten[allRes[[All, 2]]], #["inW"] &]];
Print["  largest sup|l - c|/E_b over all tests: ", Max[Flatten[allRes[[All, 2]]][[All, "ratio"]]]];

section["D2  controls"];
(* the enclosure with E_b replaced by 0.9 E_b must FAIL for label 2 at t = 5 (its true |theta|/E is 0.986): the test is not vacuous *)
Module[{r = runAt[5, 5], W, El},
  ctrl["label 2 at t = 5 is NOT contained in the disc of radius 0.97 E_2 (sup|l - c|/E = " <> ToString[r[[1, "ratio"]]] <> " > 0.97)", r[[1, "ratio"]] > 97/100]];
(* (a lift control is NOT possible here: the root's log is taken on the lift nearest W_b by construction; the lifts are tested against the
   continued logs in verify4-b2) *)
Module[{r = runAt[6, 5, 3]},
  ctrl["with every Krawczyk centre moved by 3 rho off the numerical root, the Krawczyk test fails for every label at t = 6 (" <> ToString[Count[r, _?(! #["krawczyk"] &)]] <> " of 7)",
   NoneTrue[r, #["krawczyk"] &]]];
chk["yv restored", yv == {19/6, 7/6, 7/6, -11/3, 2, 2, 7/3}];
summaryExit[];
