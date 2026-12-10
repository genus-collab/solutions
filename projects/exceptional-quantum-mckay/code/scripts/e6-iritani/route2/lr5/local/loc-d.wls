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
(* loc-d.wls -- agent local, step D: the INTEGRATED local bounds.
   D1  against the actual global thimble pieces of agent corner (corner-d, t = 10 and 20, h = -1/50 - i and -3/10 + i/5): corner-d
       integrated the EXACT global integrand along Lambda = u_b s (s in [1,5] outward, [1/5,1] inward) and compared it with
       M = eps q^{2N} kappa^h m, m = the model integral along lambda = lambdaStar s.  The integrated lemma bounds |G - M| by
       |eps q^{2N} kappa^h| b with
         A1 (2'', 2', 2):  b = |h| E_h int |e^{h ell}| ThH(|lambda|) |1 + 4 lambda|^{-1/2} ds/s  +  |e^{h ell_e}| E_h (ThH(y_e) + ThH(ystar)) m_e^{-1/2};
         A2 (1'', 1'):     b = |h| E_h int |e^{h ell}| ThH |w_A2| ds/s + |e^{h ell_e}| E_h (ThH(y_e) + ThH(ystar)) |w_A2(lambda_e)| (1 + 1/10)
                              + E_h (|e^{h ell_e}| PhiBar(y_e) + |h| int |e^{h ell}| PhiBar ds/s)        [Phi = 0 at the critical point];
         C  (3, 1):        b = T1 + T2 + T3 + T4 (Z-chart):
                              T1 = |h| int |e^{h ell}| phi(dB/|lambda|) e^{|h| phi(dB/|lambda|)} 2 |dZ/ds|/|Z| ds,  dB = DeltaBar(|Z(s)|/2);
                              T2 = E_h (|e^{h ell_e}| LBar(2|Z_e|) + |e^{h ell_*}| LBar(|r|/2) + |h| int |e^{h ell}| LBar(2|Z(s)|) ds/s);
                              T3 = 2 |e^{h ell_*}| E_h dw/(1 - dw),  dw = d'/(2 (1 - d')^{3/2}),  d' = DeltaBar(eps/2)/(eps/2)  (critical-point shift in w);
                              T4 = 2 |e^{h ell_e}| E_h (5 |lambda_*| cB + DeltaBar(|Z_e|/2))/(|Z_e| |1 - Q/Z_e^2| - ...),  cB = DeltaBar(eps/2) (critical-value shift);
       ThH(y) = Theta_p(y) e^{2 ThMax}, E_h = e^{|h| ThMax} (e^{1/1000} for C), ell the canonical local log along the model path (lift 0).
       CHECK: corner-d's observed rel = |G - M|/|M| <= b/|m| for every (label, t, h); non-vacuity (fixed in advance): max rel/(b/|m|) >= 1/10.
   D2  the constants for general pieces: for each corner, the outward canonical start from lambdaStar to the upper edge of N_p (level offset
       D+/2) and the model's own tail beyond the edge (int_{y_e}^oo |e^{h ell}| |w - slope| dl), relative to |K_p(h)|, at four h and t = 10, 20;
       the gap-0 passage across N_p (A1: lambda = sigma > 0, sheet T_L; A2: lambda = -sigma, dlog(T_1/T_2)) normalised by the lower-edge scale.
       Rates: the bulk ratio at t = 10 and 20 gives the exponent log(b10/b20)/10 (predicted gamma_p). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
Print["loc-d.wls   ", DateString[]];
bd = Global`pkgGet[locDir <> "/data/loc-bounds.m"];
cnD = Global`pkgSP <> "/route2/lr/corner/data/";
(* run 3: the files are joined OLDEST FIRST (later files override); run 2 joined them in the wrong order, so an old eps_{1'} = -1 entry overrode
   the corrected one (logs/loc-d-run2-joinorder.log).  The two files written before corner-d's sign correction (12:44, 12:51) have eps_{1'} = -1; for
   their 1' entries the error with the corrected eps = +1 is the stored relSign = |G - (-M)|/|M| (a rule by FILE, fixed before the rerun). *)
preFix[r_] := Association[KeyValueMap[#1 -> If[MemberQ[{"1'", "1'@out"}, #1[[1]]], Append[#2, "rel" -> #2["relSign"]], #2] &, r]];
cdRes = Join[Global`pkgGet[cnD <> "corner-d-t20-21p2_out1p_out.m"]["res"] // preFix // KeyMap[Prepend[#, 20] &],
   Global`pkgGet[cnD <> "corner-d-t20-1p_out1pp.m"]["res"] // preFix // KeyMap[Prepend[#, 20] &],
   Global`pkgGet[cnD <> "corner-d-t20-2pp2p1pp21p31.m"]["res"] // KeyMap[Prepend[#, 20] &],
   Global`pkgGet[cnD <> "corner-d-t10-2pp2p1pp21p31.m"]["res"] // KeyMap[Prepend[#, 10] &]];
part = $ScriptCommandLine[[2]];
Print["  corner-d pieces loaded: ", Length[cdRes]];
cornerOf = <|"2''" -> "E12", "2'" -> "E45", "1''" -> "p1", "2" -> "p6", "1'" -> "p5", "3" -> "C-", "1" -> "C+"|>;
marks = {1, 2, 3, 2, 1, 2};
(* numeric bound functions at t *)
thE[p_, t_] := thE[p, t] = N[bd["Theta"][p] /. {ep -> Exp[-t/2], dl -> Exp[-t]}, 30];
thN[p_, t_][yv_?NumericQ] := N[thE[p, t] /. y -> yv];
phE[p_, t_] := phE[p, t] = N[bd["PhiBar"][p] /. {ep -> Exp[-t/2], dl -> Exp[-t]}, 30];
phN[p_, t_][yv_?NumericQ] := N[phE[p, t] /. y -> yv];
dBE[t_] := dBE[t] = N[bd["DeltaBar"] /. dl -> Exp[-t], 30];
dBN[t_][zm_?NumericQ] := N[dBE[t] /. YY -> 1/zm];
lBE[t_] := lBE[t] = N[bd["LBar"] /. dl -> Exp[-t], 30];
lBN[t_][zm_?NumericQ] := N[lBE[t] /. zz -> zm];
phiF[x_] := x/(1 - x);
nI[f_, {s_, a_, b_}] := NIntegrate[f, {s, a, b}, PrecisionGoal -> 8, AccuracyGoal -> Infinity, MaxRecursion -> 30];
SetAttributes[nI, HoldAll];
(* model integrands along rays: A1 |w| = |1 + 4 lambda|^{-1/2}; A2 w = sum (T-1)/(3T-2) over the pair, with sign *)
a2pair[lam_?NumericQ, dir_] := Module[{rts = Tv /. NSolve[Tv^3 - Tv^2 + N[lam] == 0, Tv], pr},
   pr = Which[dir === "out", SortBy[Select[rts, Abs[Im[#]] > 10^-25 &], -Im[#] &],
     dir === "pas", Join[Select[rts, Abs[Im[#]] < 10^-25 && Re[#] > 0 &], Select[rts, Im[#] > 10^-25 &]],
     True, SortBy[Select[Re[rts], # > 0 &], -# &]];
   If[Length[pr] < 2, pr = SortBy[Take[SortBy[rts, -Re[#] &], 2], -Im[#] &]];
   pr];
wA2[lam_?NumericQ, dir_] := Module[{p = a2pair[lam, dir]}, (p[[1]] - 1)/(3 p[[1]] - 2) - (p[[2]] - 1)/(3 p[[2]] - 2)];

(* ---------- D1: the bound for one corner-d piece ---------- *)
boundPiece[lab_, t_, h_, dir_] := Module[{p = cornerOf[lab], sg = If[dir === "in", -1, 1], s0 = 1, s1, x3, Q3, r3, bnd},
   s1 = If[sg == 1, 5, 1/5];
   Which[
    MemberQ[{"E12", "E45", "p6"}, p],
    Module[{ls = 1/4, ell0 = -Log[4] + I Pi, th = thN[p, t], thMax, thH, Eh, bulk, conn, ye, me},
     thMax = Max[th /@ (ls {1, 5/4, 3/2, 2, 3, 4, 5, 1/5, 2/5, 3/5, 4/5})];
     thH[yv_] := th[yv] Exp[2 thMax]; Eh = Exp[Abs[h] thMax];
     bulk = Abs[h] Eh If[sg == 1,
        nI[Abs[Exp[h (ell0 + Log[1 + u^2])]] thH[ls (1 + u^2)] (u^2)^(-1/2) 2 u/(1 + u^2), {u, 0, 2}],
        nI[Abs[Exp[h (ell0 + Log[1 - u^2])]] thH[ls (1 - u^2)] (u^2)^(-1/2) 2 u/(1 - u^2), {u, 0, Sqrt[4/5]}]];
     ye = ls s1; me = Abs[1 - s1] - 4 ye (Exp[2 thH[ye] + 2 thH[ls]] - 1);
     conn = Abs[Exp[h (ell0 + Log[s1])]] Eh (thH[ye] + thH[ls]) me^(-1/2);
     <|"b" -> bulk + conn, "bulk" -> bulk, "conn" -> conn|>],
    MemberQ[{"p1", "p5"}, p],
    Module[{ls = 4/27, ell0 = Log[4/27], th = thN[p, t], ph = phN[p, t], thMax, thH, Eh, bulk, conn, phiT, ye},
     thMax = Max[th /@ (ls {1, 5/4, 3/2, 2, 3, 4, 5, 1/5, 2/5, 3/5, 4/5})];
     thH[yv_] := th[yv] Exp[2 thMax]; Eh = Exp[Abs[h] thMax];
     bulk = Abs[h] Eh If[sg == 1,
        nI[Abs[Exp[h (ell0 + Log[1 + u^2])]] thH[ls (1 + u^2)] Abs[wA2[ls (1 + u^2), "out"]] 2 u/(1 + u^2), {u, 0, 2}],
        nI[Abs[Exp[h (ell0 + Log[1 - u^2])]] thH[ls (1 - u^2)] Abs[wA2[ls (1 - u^2), "in"]] 2 u/(1 - u^2), {u, 0, Sqrt[4/5]}]];
     ye = ls s1;
     conn = Abs[Exp[h (ell0 + Log[s1])]] Eh (thH[ye] + thH[ls]) Abs[wA2[ye, dir]] (1 + 1/10);
     phiT = Eh (Abs[Exp[h (ell0 + Log[s1])]] ph[ye] + Abs[h] If[sg == 1,
          nI[Abs[Exp[h (ell0 + Log[1 + u^2])]] ph[ls (1 + u^2)] 2 u/(1 + u^2), {u, 0, 2}],
          nI[Abs[Exp[h (ell0 + Log[1 - u^2])]] ph[ls (1 - u^2)] 2 u/(1 - u^2), {u, 0, Sqrt[4/5]}]]);
     <|"b" -> bulk + conn + phiT, "bulk" -> bulk, "conn" -> conn, "phi" -> phiT|>],
    True,
    Module[{sgn = If[p === "C-", -1, 1], x3v, Q, r, lamS, ell0, Zof, eps, T1, T2, T3, T4, dprime, dw, cB, Ze, Eh = Exp[1/1000]},
     x3v = -2 Pi I 3/24 + t; Q = N[Exp[-x3v], 40]; r = N[Exp[-x3v/2], 40]; eps = N[Exp[-t/2], 40];
     lamS = (1 + sgn r)^2; ell0 = 2 Log[1 + sgn r];
     Zof[s_?NumericQ] := Module[{b = 1 + Q - lamS s, d}, d = Sqrt[b^2 - 4 Q]; First[SortBy[{(b + d)/2, (b - d)/2}, -Abs[#] &]]];
     (* 2|dZ/ds|/|Z| = 2 |lamS|/|Z - Q/Z| *)
     T1 = Abs[h] nI[Module[{s = 1 + u^2, Z, lam, dB, ph1}, Z = Zof[s]; lam = lamS s; dB = dBN[t][Abs[Z]/2]; ph1 = phiF[dB/Abs[lam]];
         Abs[Exp[h (ell0 + Log[s])]] ph1 Exp[Abs[h] ph1] 2 Abs[lamS]/Abs[Z - Q/Z] 2 u], {u, 0, 2}];
     Ze = Zof[5];
     T2 = Eh (Abs[Exp[h (ell0 + Log[5])]] Max[lBN[t][2 Abs[Ze]], lBN[t][Abs[Ze]/2]] + Abs[Exp[h ell0]] lBN[t][Abs[r]/2] +
         Abs[h] nI[Module[{s = 1 + u^2}, Abs[Exp[h (ell0 + Log[s])]] Max[lBN[t][2 Abs[Zof[s]]], lBN[t][Abs[Zof[s]]/2]] 2 u/s], {u, 0, 2}]);
     dprime = dBN[t][eps/2]/(eps/2); dw = dprime/(2 (1 - dprime)^(3/2));
     T3 = 2 Abs[Exp[h ell0]] Eh dw/(1 - dw);
     cB = dBN[t][eps/2];
     T4 = 2 Abs[Exp[h (ell0 + Log[5])]] Eh (5 Abs[lamS] cB + dBN[t][Abs[Ze]/2])/(Abs[Ze] Abs[1 - Q/Ze^2] - 5 Abs[lamS] cB - dBN[t][Abs[Ze]/2]);
     <|"b" -> T1 + T2 + T3 + T4, "T1" -> T1, "T2" -> T2, "T3" -> T3, "T4" -> T4|>]]];

If[part === "D1",
section["D1  the integrated lemma against corner-d's global pieces"];
d1 = <||>;
Do[Module[{t = k[[1]], ls = k[[2]], h = k[[3]], lab, dir, r = cdRes[k], bp, brel},
   lab = First[StringSplit[ls, "@"]]; dir = If[StringContainsQ[ls, "@"], Last[StringSplit[ls, "@"]], If[MemberQ[{"2", "1'"}, lab], "in", "out"]];
   bp = boundPiece[lab, t, h, dir];
   brel = bp["b"]/Abs[r["m"]];
   d1[k] = <|"rel" -> N[r["rel"], 10], "bound" -> N[brel, 10], "parts" -> N[KeyDrop[bp, "b"]/Abs[r["m"]], 5]|>;
   Print["  t = ", t, "  ", StringPadRight[ls, 7], " (", cornerOf[lab], ", ", dir, ")  h = ", StringPadRight[ToString[h, InputForm], 12],
    ":  observed |G/M - 1| = ", sfE[r["rel"]], "   bound = ", sfE[brel], "   ratio ", sfE[r["rel"]/brel], "   parts ", N[KeyDrop[bp, "b"]/Abs[r["m"]], 3]]],
  {k, SortBy[Keys[cdRes], {#[[1]], #[[2]]} &]}];
chk["D1: every observed corner-d error is within the integrated bound (" <> ToString[Length[d1]] <> " pieces)", AllTrue[Values[d1], #["rel"] <= #["bound"] &]];
Module[{rat = Values[d1][[All, "rel"]]/Values[d1][[All, "bound"]]},
  Print["  ratio observed/bound: min ", sfE[Min[rat]], ", median ", sfE[Median[rat]], ", max ", sfE[Max[rat]]];
  chk["D1: non-vacuous (max observed/bound >= 1/10)", Max[rat] >= 1/10]];
(* per corner, the exponent of the bound between t = 10 and 20 (outward/canonical direction) *)
Do[Module[{k10 = {10, ls, -1/50 - I}, k20 = {20, ls, -1/50 - I}},
   If[KeyExistsQ[d1, k10] && KeyExistsQ[d1, k20],
    Print["  ", StringPadRight[ls, 5], ": exponent log(bound10/bound20)/10 = ", NumberForm[Log[d1[k10]["bound"]/d1[k20]["bound"]]/10, 4],
     ";  observed log(rel10/rel20)/10 = ", NumberForm[Log[d1[k10]["rel"]/d1[k20]["rel"]]/10, 4]]]], {ls, {"2''", "2'", "1''", "2", "1'", "3", "1"}}];
(* control: a bound built with the wrong rate (Theta delta^{-1/2}: i.e. claiming only gamma - 1/2) is still valid (weaker), so the meaningful
   control is the opposite: the bound built with the rate gamma + 1/2 (Theta e^{-t/2}) must be violated by the observed errors *)
Module[{nv = 0, ntot = 0},
  Do[Module[{t = k[[1]], lab = First[StringSplit[k[[2]], "@"]]},
     If[! StringStartsQ[cornerOf[lab], "C"], ntot++; If[d1[k]["rel"] > d1[k]["bound"] Exp[-t/2], nv++]]], {k, Keys[d1]}];
  ctrl["D1: a bound claiming the rate gamma_p + 1/2 (the lemma's bound times e^{-t/2}) is violated by the observed errors (" <> ToString[nv] <> " of " <> ToString[ntot] <> " arm pieces)", nv >= 1]];
Module[{nv = 0, ntot = 0},
  Do[Module[{t = k[[1]], lab = First[StringSplit[k[[2]], "@"]]},
     If[StringStartsQ[cornerOf[lab], "C"], ntot++; If[d1[k]["rel"] > d1[k]["bound"] Exp[-t/2], nv++]]], {k, Keys[d1]}];
  ctrl["D1: at C, a bound claiming the rate 3/2 (the lemma's bound times e^{-t/2}) is violated (" <> ToString[nv] <> " of " <> ToString[ntot] <> " C pieces)", nv >= 1]];

Global`pkgPut[<|"note" -> "agent local, loc-d D1: observed corner-d rel vs the lemma's bound (relative to |m|), keys {t, label, h}.", "D1" -> d1|>, locDir <> "/data/loc-d1.m"]];
If[part === "D2",
section["D2  constants for the general pieces"];
Kp[p_, h_] := Switch[p, "E12" | "E45" | "p6", (Exp[2 Pi I h] - 1) Gamma[h] Gamma[-2 h]/Gamma[-h], "p1" | "p5", (Exp[2 Pi I h] - Exp[-2 Pi I h]) Gamma[2 h] Gamma[-3 h]/Gamma[-h]];
Dplus = <|"E12" -> 1/2, "E45" -> 1/2, "p1" -> 1/2, "p6" -> 2, "p5" -> 6|>;
Dminus = <|"E12" -> 1/2, "E45" -> 1/2, "p1" -> 1/2, "p6" -> 1/2, "p5" -> 2|>;
rTop = <|"E12" -> 1/2, "E45" -> 1/2, "p6" -> 1/2, "p1" -> 1/3, "p5" -> 1/3|>;
hs = {-1/50 - I, -3/10 + I/5, -1/10 + I/2, -1/30 + I/20};
d2 = <||>;
Do[Module[{isA1 = MemberQ[{"E12", "E45", "p6"}, p], ls, ell0, th, thMax, thH, Eh, se, bulk, conn, tail, wAbs, ph, phiT, pas, ylo, yhi, pasN},
   {ls, ell0} = If[isA1, {1/4, -Log[4] + I Pi}, {4/27, Log[4/27]}];
   th = thN[p, t]; ph = If[isA1, 0 &, phN[p, t]];
   se = Exp[Dplus[p] t]/ls;                                  (* the upper edge of N_p on the canonical ray *)
   thMax = Max[th /@ Join[ls {1, 2, 5, 10, 100, se/10, se}, {Exp[-Dminus[p] t]}]]; thH[yv_] := th[yv] Exp[2 thMax]; Eh = Exp[Abs[h] thMax];
   wAbs[s_?NumericQ] := If[isA1, Abs[1 - s]^(-1/2), Abs[wA2[ls s, "out"]]];
   (* the start from lambda* to the edge: s = 1 + u^2 up to 2, then s = e^v *)
   bulk = Abs[h] Eh (nI[Abs[Exp[h (ell0 + Log[1 + u^2])]] thH[ls (1 + u^2)] wAbs[1 + u^2] 2 u/(1 + u^2), {u, 0, 1}] +
       nI[Abs[Exp[h (ell0 + v)]] thH[ls Exp[v]] wAbs[Exp[v]], {v, Log[2], Log[se]}]);
   conn = Abs[Exp[h (ell0 + Log[se])]] Eh (thH[ls se] + thH[ls]) wAbs[se] (1 + 1/10);
   phiT = If[isA1, 0, Eh (Abs[Exp[h (ell0 + Log[se])]] ph[ls se] + Abs[h] (nI[Abs[Exp[h (ell0 + Log[1 + u^2])]] ph[ls (1 + u^2)] 2 u/(1 + u^2), {u, 0, 1}] +
          nI[Abs[Exp[h (ell0 + v)]] ph[ls Exp[v]], {v, Log[2], Log[se]}]))];
   (* the model's own tail beyond the edge (slope 0 at the top): int_{se}^{oo} |e^{h ell}| |w| dl, with the Puiseux form |w| <= w(se) (se/s)^{rTop} *)
   tail = Abs[Exp[h (ell0 + Log[se])]] wAbs[se]/(rTop[p] - Re[h]);
   (* the gap-0 passage from the lower to the upper edge, normalised by the lower-edge scale *)
   ylo = Exp[-Dminus[p] t]; yhi = Exp[Dplus[p] t];
   pas = Abs[h] Eh nI[Abs[Exp[h (If[isA1, 0, I Pi] + v)]] th[Exp[v]] Exp[2 thMax] If[isA1, (1 + 4 Exp[v])^(-1/2), Abs[wA2[-Exp[v], "pas"]]], {v, Log[ylo], Log[yhi]}] +
     Sum[Abs[Exp[h (If[isA1, 0, I Pi] + Log[yy])]] Eh 2 thH[yy] If[isA1, (1 + 4 yy)^(-1/2), Abs[wA2[-yy, "pas"]]], {yy, {ylo, yhi}}];
   pasN = pas/Max[1, Abs[Exp[h Log[ylo]]]];
   d2[{p, t, h}] = <|"startRel" -> N[(bulk + conn + phiT)/Abs[Kp[p, h]], 6], "bulkRel" -> N[bulk/Abs[Kp[p, h]], 6], "tailRel" -> N[tail/Abs[Kp[p, h]], 6],
     "passageRelLowerScale" -> N[pasN/Abs[Kp[p, h]], 6]|>;
   Print["  ", StringPadRight[p, 4], " t = ", t, "  h = ", StringPadRight[ToString[h, InputForm], 12], ":  start-to-edge error/|K_p| <= ", sfE[(bulk + conn + phiT)/Abs[Kp[p, h]]],
    " (bulk ", sfE[bulk/Abs[Kp[p, h]]], ");  model tail beyond the edge/|K_p| <= ", sfE[tail/Abs[Kp[p, h]]], ";  passage error/(|K_p| x lower-edge scale) <= ", sfE[pasN/Abs[Kp[p, h]]]]],
  {p, {"E12", "E45", "p1", "p6", "p5"}}, {t, {10, 20}}, {h, hs}];
Do[Print["  ", StringPadRight[p, 4], " h = ", StringPadRight[ToString[h, InputForm], 12], ": exponent of the start bound between t = 10 and 20: ",
   NumberForm[Log[d2[{p, 10, h}]["startRel"]/d2[{p, 20, h}]["startRel"]]/10, 4], ";  of the bulk part: ", NumberForm[Log[d2[{p, 10, h}]["bulkRel"]/d2[{p, 20, h}]["bulkRel"]]/10, 4],
   ";  of the edge tail: ", NumberForm[Log[d2[{p, 10, h}]["tailRel"]/d2[{p, 20, h}]["tailRel"]]/10, 4]], {p, {"E12", "E45", "p1", "p6", "p5"}}, {h, hs}];
Global`pkgPut[<|"note" -> "agent local, loc-d D2: constants for the general pieces, keys {corner, t, h}.", "D2" -> d2|>, locDir <> "/data/loc-d2.m"]];
summaryExit[];
